// 재고내용분석(prod/stockFlow.jsp) — 본사 재고 칸 시뮬 (2026-12-17 「본사재고 추가」)
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_stockFlowHq.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const W=path.join(__dirname,'../../../src/main/webapp/');
const src=fs.readFileSync(W+'WEB-INF/jsp/main/prod/stockFlow.jsp','utf8').replace(/\r\n/g,'\n');
let bad=0, ok=0; const T=(c,m)=>{ if(c){ ok++; } else { bad++; console.log('✗ '+m); } };
const FLOW=[
  { prodCd:'A1', prodNm:'음수 품목', inQty:0, outQty:100, curQty:-100, minBal:-100, negCalDays:30, firstNegDt:'20261101', lastNegDt:'20261216', lastOutDt:'20261216', firstDt:'20261101', trxCnt:3 },
  { prodCd:'B2', prodNm:'나눠 둔 품목', inQty:200, outQty:120, curQty:80, minBal:5, lastInDt:'20261210', lastOutDt:'20261216', firstDt:'20260301', trxCnt:9 },
  { prodCd:'C3', prodNm:'지사에만', inQty:40, outQty:0, curQty:40, minBal:0, lastInDt:'20261210', firstDt:'20261210', trxCnt:1 } ];
const WH=[ { whCd:'1A', whNm:'본사 1A', hqYn:'Y', defaultYn:'Y', useYn:'Y' }, { whCd:'1B', whNm:'본사 1B', hqYn:'Y', useYn:'Y' }, { whCd:'2A', whNm:'어비리 2A', hqYn:'N', useYn:'Y' } ];
const BYWH=[ { prodCd:'A1', whCd:'1A', curQty:-100 }, { prodCd:'B2', whCd:'1A', curQty:25 }, { prodCd:'B2', whCd:'1B', curQty:15 }, { prodCd:'B2', whCd:'2A', curQty:40 }, { prodCd:'C3', whCd:'2A', curQty:40 } ];
async function boot(opt){
  const html=src.replace(/<%@[\s\S]*?%>/g,'').replace(/<%--[\s\S]*?--%>/g,'').replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet').replace(/<script src=[^>]*><\/script>/g,'');
  const dom=new JSDOM(html,{ runScripts:'outside-only', url:'http://x/konet/prod/stockFlow.do', pretendToBeVisual:true });
  const w=dom.window;
  w.fetch=(u)=>{ let j={ result:'OK', data:[] }, okk=true;
    if(/stockFlowList/.test(u)) j={ result:'OK', asOfDt:'20261217', data:JSON.parse(JSON.stringify(FLOW)) };
    else if(/whStockList/.test(u)){ if(opt.whFail) okk=false; j={ wh:JSON.parse(JSON.stringify(opt.wh||WH)), data:JSON.parse(JSON.stringify(BYWH)) }; }
    return Promise.resolve({ ok:okk, status:okk?200:500, json:()=>Promise.resolve(j) }); };
  w._alertBox=()=>{}; w._toast=()=>{};
  const scr=[...src.matchAll(/<script(?:\s+type="text\/javascript")?>([\s\S]*?)<\/script>/g)].map(m=>m[1].replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet')).join('\n');
  try{ w.eval(scr); }catch(e){ console.log('eval err '+e.message); } await new Promise(r=>setTimeout(r,60));
  w.typeGo('all'); return w;
}
(async()=>{
  let w=await boot({}), d=w.document;
  const heads=[...d.querySelectorAll('#head th')].map(t=>t.textContent.replace(/[▲▼]/g,''));
  const hi=heads.indexOf('본사 재고');
  T(hi>=0 && heads[hi-1]==='현재고' && heads[hi+1]==='최저 잔고', '머리 = 현재고 · 본사 재고 · 최저 잔고 : '+heads.join('|'));
  const cell=(cd)=>{ const tr=[...d.querySelectorAll('#body tr')].find(t=>t.getAttribute('data-cd')===cd); return tr ? tr.children[hi] : null; };
  T(cell('A1') && cell('A1').textContent==='-100' && cell('A1').classList.contains('neg'), 'A1 본사 -100 빨강 : '+(cell('A1')&&cell('A1').outerHTML));
  T(cell('B2') && cell('B2').textContent==='40', 'B2 본사 = 1A 25 + 1B 15 = 40 (어비리 40 제외) : '+(cell('B2')&&cell('B2').textContent));
  T(cell('C3') && cell('C3').textContent==='0', 'C3 지사에만 → 본사 0 : '+(cell('C3')&&cell('C3').textContent));
  T(/본사 1A·본사 1B/.test(cell('B2').getAttribute('title')||''), '칸 말풍선 = 본사 창고 이름 : '+cell('B2').getAttribute('title'));
  const tds=[...d.querySelectorAll('#body tr')][0].children.length; T(tds===heads.length, '줄 칸 수 = 머리 칸 수 : '+tds+'/'+heads.length);
  // 정렬
  w.sortBy('hqQty'); const ord=[...d.querySelectorAll('#body tr')].map(t=>t.getAttribute('data-cd')).join(',');
  T(ord==='B2,C3,A1', '본사 재고 정렬(큰 순) : '+ord);
  // 본사 표시 없는 창고 → 기본창고로
  w=await boot({ wh:[ { whCd:'1A', whNm:'제1창고', defaultYn:'Y', useYn:'Y' }, { whCd:'1B', whNm:'제2창고', useYn:'Y' }, { whCd:'2A', whNm:'제3', useYn:'Y' } ] }); d=w.document;
  { const tr=[...d.querySelectorAll('#body tr')].find(t=>t.getAttribute('data-cd')==='B2'); T(tr.children[hi].textContent==='25', '본사 표시 없으면 기본창고 1A 만 = 25 : '+tr.children[hi].textContent); }
  // 창고 조회 실패 → 칸 비고 나머지 종전대로
  w=await boot({ whFail:true }); d=w.document;
  { const trs=[...d.querySelectorAll('#body tr')]; T(trs.length===3 && trs.every(t=>t.children[hi].textContent===''), '창고 조회 실패 → 본사 칸 빈 칸, 목록은 그대로 : '+trs.length); }
  // 엑셀 — 본사 재고 열이 현재고 다음 · 합계 줄 · 빨강
  w=await boot({}); d=w.document;
  w.eval(fs.readFileSync(W+'assets/vendor/xlsx-js-style/xlsx.bundle.js','utf8'));
  let wb=null; w.XLSX.writeFile=(x)=>{ wb=x; }; w.xls();
  if(!wb) T(false,'엑셀 안 만들어짐'); else { const ws=wb.Sheets[wb.SheetNames[0]], A=w.XLSX.utils.sheet_to_json(ws,{header:1,defval:''});
    const hr=A.findIndex(r=>r[0]==='품목코드'), H=A[hr], c=H.indexOf('본사 재고');
    T(c===9 && H[8]==='현재고' && H[10]==='최저 잔고' && H.length===22, '엑셀 머리 : '+H.join('|'));
    const rB=A.find(r=>r[0]==='B2'); T(rB && rB[9]===40 && rB[10]===5 && rB[21]==='', '엑셀 B2 본사 40 · 최저 5 : '+(rB||[]).join('|'));
    const tot=A.find(r=>r[0]==='합 계'); T(tot && tot[9]===-60 && tot[8]===20, '엑셀 합계 현재고 20 · 본사 -60 : '+(tot||[]).slice(0,12).join('|'));
    const ref=w.XLSX.utils.encode_cell({ r:A.findIndex(r=>r[0]==='A1'), c:9 }); T(ws[ref] && ws[ref].s && ws[ref].s.font && ws[ref].s.font.color && ws[ref].s.font.color.rgb==='C0392B', '엑셀 A1 본사 -100 빨강');
    const dref=w.XLSX.utils.encode_cell({ r:A.findIndex(r=>r[0]==='A1'), c:12 }); T(ws[dref] && ws[dref].z==='yyyy-mm-dd', '엑셀 첫 음수일 칸 날짜 서식 : '+(ws[dref]&&ws[dref].z)); }
  console.log((bad?'✗':'✓')+' sim_stockFlowHq '+ok+'/'+(ok+bad)); process.exit(bad?1:0);
})().catch(e=>{ console.log('✗ '+e.stack); process.exit(1); });
