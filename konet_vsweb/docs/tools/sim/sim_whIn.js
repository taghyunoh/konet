// 창고별 입고현황(prod/whIn.jsp) 시뮬 (2026-12-17 사용자 「창고별 입고현황 메뉴추가」)
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_whIn.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const W=path.join(__dirname,'../../../src/main/webapp/');
const src=fs.readFileSync(W+'WEB-INF/jsp/main/prod/whIn.jsp','utf8').replace(/\r\n/g,'\n');
let bad=0, ok=0; const T=(c,m)=>{ if(c){ ok++; } else { bad++; console.log('✗ '+m); } };
const WH=[
  { whCd:'1A', whNm:'본사 1A', defaultYn:'Y', useYn:'Y', siteNm:'본사', hqYn:'Y' },
  { whCd:'1B', whNm:'본사 1B', defaultYn:'N', useYn:'Y', siteNm:'본사', hqYn:'Y' },
  { whCd:'2A', whNm:'어비리 2A', defaultYn:'N', useYn:'Y', siteNm:'어비리', hqYn:'N' } ];
const L=(seq,dt,wh,io,gb,no,cd,nm,q,up,amt,vn,fr)=>({ seq, trxDt:dt, whCd:wh, ioGb:io, refGb:gb, refNo:no, prodCd:cd, prodNm:nm, spec:'', qty:q, unitPrice:up, amt, vendorNm:vn, fromWh:fr||'', remark:'' });
/* 12-17 : 본사 1A 매입 P1 40·P2 10 (전표 0002, 대영) / 어비리 2A 매입 P1 20 (0003) · 12-16 : 본사 1A 반품 P1 −5 · 12-15 : 어비리 2A → 본사 1B 이동 P2 12 */
const DATA=[ L(1,'20261217','1A','I','PURCH','20261217-0002','P1','품목1',40,1000,40000,'대영'), L(2,'20261217','1A','I','PURCH','20261217-0002','P2','품목2',10,500,5000,'대영'),
  L(3,'20261217','2A','I','PURCH','20261217-0003','P1','품목1',20,1000,20000,'더세경'), L(4,'20261216','1A','R','PURCH','20261216-0001','P1','품목1',-5,1000,-5000,'대영'),
  L(5,'20261215','1B','A','MOVE','MV001','P2','품목2',12,0,0,null,'2A') ];
let posts=[], xls=null;
async function boot(){
  posts=[];
  const html=src.replace(/<%@[\s\S]*?%>/g,'').replace(/<%--[\s\S]*?--%>/g,'').replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet').replace(/<script src=[^>]*><\/script>/g,'');
  const dom=new JSDOM(html,{ runScripts:'outside-only', url:'http://x/konet/prod/whIn.do', pretendToBeVisual:true });
  const w=dom.window;
  w.fetch=(u,o)=>{ posts.push({ u, body:o&&o.body });
    const mv=/inclMove=Y/.test(o.body), d=DATA.filter(r=>mv || r.refGb!=='MOVE');
    return Promise.resolve({ ok:true, status:200, json:()=>Promise.resolve({ result:'OK', wh:JSON.parse(JSON.stringify(WH)), data:JSON.parse(JSON.stringify(d)) }) }); };
  w._alertBox=(m)=>{ w.__alert=m; }; w._toast=(m)=>{ w.__toast=m; };
  /* 엑셀 도구 흉내 — aoa 를 그대로 잡는다 */
  w.XLSX={ utils:{ aoa_to_sheet:(a)=>{ xls=a; return {}; }, book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:(wb,nm)=>{ w.__xlsNm=nm; } };
  const scr=[...src.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1].replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet')).join('\n');
  w.eval(scr); await new Promise(r=>setTimeout(r,40));
  return w;
}
const wait=(ms)=>new Promise(r=>setTimeout(r,ms||30));
(async()=>{
  const w=await boot(), d=w.document, $$=s=>[...d.querySelectorAll(s)], txt=el=>el?el.textContent.replace(/\s+/g,' ').trim():'';
  /* (jsdom outside-only 는 인라인 onclick/onchange 속성을 안 태운다 — 화면 함수를 직접 부른다. 카드의 onclick="whPick(..)" 은 문자열로 따로 본다) */
  /* 첫 조회 = 이번 달 1일 ~ 오늘 · 이동 포함 */
  T(posts.length===1 && /frDt=\d{4}-\d\d-01/.test(posts[0].body) && /inclMove=Y/.test(posts[0].body), '첫 조회 = 이번 달 1일부터 · 이동 포함 : '+(posts[0]&&posts[0].body));
  const heads=$$('#head th').map(t=>t.textContent).join('|');
  T(heads==='입고일|창고|구분|전표번호|거래처 / 보낸 창고|품목코드|품목명|규격|수량|단가|금액|비고', '내역 머리 : '+heads);
  const rows=$$('#body tr[data-k]'); T(rows.length===5, '내역 5줄 : '+rows.length);
  const tot=txt(d.querySelector('#body tr.tot')); T(/합계 \(5줄\)/.test(tot) && /77/.test(tot) && /60,000/.test(tot), '합계 = 수량 77(40+10+20−5+12) · 금액 60,000(이동 0) : '+tot);
  T($$('#body tr.day').length===3, '날짜 머리줄 3(17·16·15) : '+$$('#body tr.day').length);
  T(/12-17 \(목\)/.test(txt($$('#body tr.day')[0])) && /수량 70 · 금액 65,000원/.test(txt($$('#body tr.day')[0])), '12-17 머리 = 수량 70 · 금액 65,000 : '+txt($$('#body tr.day')[0]));
  const rt=rows.find(t=>/반품/.test(t.textContent)); T(rt && rt.querySelector('td.neg') && /-5/.test(txt(rt)), '반품 줄 = 음수 빨강 : '+txt(rt));
  const mv=rows.find(t=>/이동 입고/.test(t.textContent)); T(mv && /← 어비리 2A/.test(txt(mv)) && /본사 1B/.test(txt(mv)), '이동 줄 = 본사 1B 로 ← 어비리 2A : '+txt(mv));
  /* 창고 카드 */
  const kp=$$('#kpis .kpi').map(txt); T(kp.length===4, '카드 = 창고 3 + 합계 : '+kp.length);
  T(/본사 1A.*45 EA.*40,000원 · 전표 2/.test(kp[0]), '본사 1A = 45(40+10−5) · 40,000원 · 전표 2 : '+kp[0]);
  T(/본사 1B.*12 EA.*0원 · 전표 1/.test(kp[1]), '본사 1B = 이동 12 : '+kp[1]);
  T(/어비리 2A.*20 EA.*20,000원/.test(kp[2]), '어비리 2A = 20 : '+kp[2]);
  T(/onclick="whPick\('2A'\)"/.test(d.getElementById('kpis').innerHTML), '카드에 whPick 연결');
  /* 창고 카드 누르기 = 그 창고만 */
  w.whPick('2A'); await wait();
  T($$('#body tr[data-k]').length===1 && d.getElementById('whSel').value==='2A', '어비리 카드 = 그 창고 1줄 : '+$$('#body tr[data-k]').length);
  T(/고른 창고 합계.*20 EA/.test(txt(d.querySelectorAll('#kpis .kpi')[3])), '합계 카드 = 고른 창고 20 : '+txt(d.querySelectorAll('#kpis .kpi')[3]));
  w.whPick('2A'); await wait();
  T(d.getElementById('whSel').value==='' && $$('#body tr[data-k]').length===5, '다시 누르면 전체');
  /* 사업장 묶음 */
  T([...d.getElementById('whSel').options].some(o=>o.value==='S:본사'), '창고 선택에 「본사 전체」');
  d.getElementById('whSel').value='S:본사'; w.render(); await wait();
  T($$('#body tr[data-k]').length===4, '본사 전체 = 1A·1B 4줄 : '+$$('#body tr[data-k]').length);
  d.getElementById('whSel').value=''; w.render(); await wait();
  /* 구분 체크 */
  d.getElementById('gbRt').checked=false; w.render(); await wait();
  T($$('#body tr[data-k]').length===4 && !/반품/.test(d.getElementById('body').textContent), '반품 끄면 4줄');
  d.getElementById('gbRt').checked=true; w.render(); await wait();
  d.getElementById('gbMv').checked=false; w.load(); await wait();
  T(/inclMove=N/.test(posts[posts.length-1].body) && $$('#body tr[data-k]').length===4, '이동 끄면 다시 조회(inclMove=N) · 4줄');
  d.getElementById('gbMv').checked=true; w.load(); await wait();
  /* 찾기 */
  d.getElementById('q').value='더세경'; w.render(); await wait();
  T($$('#body tr[data-k]').length===1, '찾기 「더세경」 = 1줄');
  d.getElementById('q').value=''; w.render(); await wait();
  /* 줄 고르기 */
  $$('#body tr[data-k]')[1].click(); T($$('#body tr.rsel').length===1, '줄 누르면 고른 줄');
  $$('#body tr[data-k]')[1].click(); T($$('#body tr.rsel').length===0, '다시 누르면 풀림');
  /* 품목별 합계 */
  w.viewSet('p'); await wait();
  const ph=$$('#head th').map(t=>t.textContent).join('|');
  T(ph==='품목코드|품목명|규격|본사 1A ★|본사 1B|어비리 2A|합계 수량|금액|입고 횟수', '품목별 머리 : '+ph);
  const p1=$$('#body tr[data-k]').find(t=>/P1/.test(t.textContent)), p2=$$('#body tr[data-k]').find(t=>/P2/.test(t.textContent));
  const ct=t=>[...t.querySelectorAll('td')].map(x=>x.textContent.trim()).join(' ');
  T(p1 && /35 - 20 55 55,000 3/.test(ct(p1)), 'P1 = 본사 1A 35(40−5) · 어비리 20 · 합 55 · 55,000 · 3회 : '+ct(p1));
  T(p2 && /10 12 - 22 5,000 2/.test(ct(p2)), 'P2 = 1A 10 · 1B 12 · 합 22 · 5,000 · 2회 : '+ct(p2));
  T(/합계 \(2품목\)/.test(txt(d.querySelector('#body tr.tot'))) && /품목 <b>2<\/b>/.test(d.getElementById('cnt').innerHTML), '품목별 합계 줄 · 품목 수 2');
  /* 엑셀 — 품목별 */
  w.excel(); T(xls && xls[0][0]==='[창고별 입고현황]' && xls[3].join('|')===ph.replace(' ★','') && /품목별/.test(w.__xlsNm), '엑셀(품목별) = 제목 · 화면과 같은 머리 : '+(w.__xlsNm));
  T(xls[xls.length-1][0]==='합 계' && xls[xls.length-1][6]===77, '엑셀 합계 줄 = 합계 수량 77 : '+JSON.stringify(xls[xls.length-1]));
  /* 엑셀 — 내역 */
  w.viewSet('d'); await wait(); w.excel();
  T(xls[3][0]==='입고일' && xls.length===4+5+1 && xls[xls.length-1][8]===77 && xls[xls.length-1][10]===60000, '엑셀(내역) = 5줄 + 합계(수량 77·금액 60,000) : '+JSON.stringify(xls[xls.length-1]));
  T(xls.slice(4,9).some(r=>r[2]==='이동 입고' && r[4]==='← 어비리 2A' && r[10]===''), '엑셀 이동 줄 = 보낸 창고 · 금액 빈칸');
  /* 기간 단추 */
  w.prdSet(-1); await wait(); T(/frDt=\d{4}-\d\d-01/.test(posts[posts.length-1].body), '지난 달 = 1일부터 : '+posts[posts.length-1].body);
  d.getElementById('inFrom').value='2026-12-20'; d.getElementById('inTo').value='2026-12-01'; w.load(); T(/시작일이 끝일보다 뒤/.test(w.__alert||''), '시작 > 끝 = 알림');
  console.log((bad?'✗':'✓')+' sim_whIn '+ok+'/'+(ok+bad));
  process.exit(bad?1:0);
})().catch(e=>{ console.error(e); process.exit(1); });
