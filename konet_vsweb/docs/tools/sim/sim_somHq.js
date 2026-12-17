// 월별 출고현황(mangr/stockOutMonth.jsp) — 현재고 밑 「└ 본사」 줄 시뮬 (2026-12-17 「여기에 본재고 보이게 좁혀서 효율적으로」)
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_somHq.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const src=fs.readFileSync(path.join(__dirname,'../../../src/main/webapp/WEB-INF/jsp/main/mangr/stockOutMonth.jsp'),'utf8').replace(/\r\n/g,'\n');
let ok=0, bad=0; const T=(c,m)=>{ if(c) ok++; else { bad++; console.log('✗ '+m); } };
const wait=(ms)=>new Promise(r=>setTimeout(r,ms||60));
let posts=[];
async function boot(opt){
  posts=[];
  const html=src.replace(/<%@[\s\S]*?%>/g,'').replace(/<%--[\s\S]*?--%>/g,'').replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet').replace(/<script[^>]*src=[^>]*><\/script>/g,'');
  const dom=new JSDOM(html,{ runScripts:'outside-only', url:'http://x/konet/prod/stockOutMonth.do', pretendToBeVisual:true }); const w=dom.window;
  w.performance=w.performance||{ now:()=>Date.now() };
  w.fetch=(u,o)=>{ posts.push(u+' '+(o&&o.body||'')); let j={}, okk=true;
    if(/stockOutMonthList/.test(u)) j={ months:[ {ym:'202611',bizKey:'B1',bizNm:'매장1',prodCd:'P1',prodNm:'품목1',prodSeq:11,outQty:5}, {ym:'202611',bizKey:'B1',bizNm:'매장1',prodCd:'P2',prodNm:'품목2',prodSeq:12,outQty:3} ],
         stock:[ {prodCd:'P1',curQty:20}, {prodCd:'P2',curQty:-4} ], stockAsOf:opt.asOf||'' };
    else if(/whStockList/.test(u)){ if(opt.whFail) okk=false; j={ wh:[ {whCd:'1A',whNm:'본사 1A',hqYn:'Y',defaultYn:'Y'}, {whCd:'2A',whNm:'어비리 2A',hqYn:'N'} ], data:[ {prodCd:'P1',whCd:'1A',curQty:12}, {prodCd:'P1',whCd:'2A',curQty:8}, {prodCd:'P2',whCd:'1A',curQty:-4} ] }; }
    else if(/stockOutDetail/.test(u)) j={ out:[ {dlvDt:'20261118', bizKey:'B1', bizNm:'매장1', prodCd:'P1', qty:5, src:'발주현황표'} ], ledger:[ {ledgerSeq:3, ioGb:'I', qty:20, trxDt:'20261110', whCd:'1A', refGb:'PURCH'} ] };
    else if(/stockList\.do/.test(u)) j={ data:[ {ledgerSeq:4, ioGb:'O', qty:5, trxDt:'20261118', whCd:'1A'}, {ledgerSeq:3, ioGb:'I', qty:20, trxDt:'20261110', whCd:'1A'}, {ledgerSeq:2, ioGb:'I', qty:8, trxDt:'20261105', whCd:'2A'} ] };
    else j={ data:[], noPoDays:[] };
    return Promise.resolve({ ok:okk, status:okk?200:500, json:()=>Promise.resolve(j) }); };
  w.localStorage.clear(); w._toast=()=>{}; w._alertBox=()=>{}; w.konetGridGrip=()=>{}; w.konetDateRange=()=>{}; w.Element.prototype.scrollIntoView=function(){};
  const scr=[...src.matchAll(/<script(?:\s+type="text\/javascript")?>([\s\S]*?)<\/script>/g)].map(m=>m[1].replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet')).join('\n');
  try{ w.eval(scr); }catch(e){ console.log('eval err '+e.message); }
  await wait(250); return w;
}
(async()=>{
  let w=await boot({}), d=w.document;
  const hq=d.querySelector('#card tr.stkhq'), stk=d.querySelector('#card tr.stk');
  T(!!hq && stk && stk.nextElementSibling===hq, '현재고 줄 바로 밑에 본사 줄 : '+(hq?'있음':'없음'));
  if(hq){ const txt=[...hq.children].filter(td=>!td.classList.contains('sp')).map(td=>td.textContent.trim());
    T(/└ 본사/.test(txt[0]) && /본사 1A/.test(txt[0]), '이름 칸 = └ 본사 (본사 1A) : '+txt[0]);
    T(txt[1]==='12', '합계 = 12 (P2 -4 마이너스 뺌 — 현재고 합계와 같은 규칙) : '+txt[1]);
    T(txt.slice(2).join('|')==='12|-4|12|-4', '품목 칸(품목 합계 묶음 + 매장1) = P1 12(어비리 8 제외) · P2 -4 : '+txt.join('|'));
    T([...hq.querySelectorAll('td.neg')].some(td=>td.textContent==='-4'), '본사 음수 빨강'); }
  T(posts.some(p=>/whStockList\.do findData=&asOfDt=$/.test(p)), '본사 재고는 현재고와 같은 기준(지금 = 빈 기준일) : '+posts.filter(p=>/whStock/.test(p)).join(' | '));
  /* 아래 내역 (2026-12-17 「본재고도 구현해줘」) — 셀을 누르면 머리에 「본사 재고 12」, 출고 줄 「본사 15」(그 날 끝), 입고 줄 「본사 20」(그 줄까지) */
  { const td=[...d.querySelectorAll('#card td.n')].find(x=>x.getAttribute('data-cd')==='P1' && x.getAttribute('data-ym')==='202611'); td.dispatchEvent(new w.MouseEvent('click',{bubbles:true})); await wait(150);
    const hd=d.getElementById('dtlHead').textContent.replace(/\s+/g,' '); T(/본사 재고 12/.test(hd), '내역 머리 = 본사 재고 12 : '+hd);
    const out=d.getElementById('dtlOut').textContent.replace(/\s+/g,' '); T(/본사 15/.test(out), '출고 줄 = 그 날(11-18) 끝 본사 15 : '+out.slice(0,200));
    const inn=d.getElementById('dtlIn').textContent.replace(/\s+/g,' '); T(/본사 20/.test(inn), '입고 줄 = 그 줄까지 본사 20(어비리 8 제외) : '+inn.slice(0,200));
    /* 전체 재고 (같은 날 「전체재고는 원래 없었나요 — 추가해줘요」) — 조정 없는 품목도 처음부터 센 「재고 n」 · 머리 「전체 재고」 */
    T(/전체 재고 20/.test(hd) && hd.indexOf('전체 재고')<hd.indexOf('본사 재고'), '머리 = 전체 재고 20 → 본사 재고 12 차례 : '+hd);
    T(/재고 23 ?본사 15/.test(out), '출고 줄 = 재고 23(20+8−5) · 본사 15 : '+out.slice(0,220));
    T(/재고 28 ?본사 20/.test(inn), '입고 줄 = 재고 28(어비리 8 + 본사 20) · 본사 20 : '+inn.slice(0,220)); }
  w=await boot({ asOf:'20261130' }); d=w.document;
  T(posts.some(p=>/whStockList\.do findData=&asOfDt=20261130$/.test(p)), '끝날짜 지난 날이면 그날까지(stockAsOf 20261130)');
  w=await boot({ whFail:true }); d=w.document;
  T(!d.querySelector('#card tr.stkhq') && !!d.querySelector('#card tr.stk'), '창고 재고 못 받으면 본사 줄 안 그림 · 현재고는 그대로');
  console.log((bad?'✗':'✓')+' sim_somHq '+ok+'/'+(ok+bad)); process.exit(bad?1:0);
})().catch(e=>{ console.log('✗ '+e.stack); process.exit(1); });
