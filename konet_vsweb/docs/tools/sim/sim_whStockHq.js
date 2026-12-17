// 창고별 재고현황(prod/whStock.jsp) — 적정재고 전체·본사 시뮬 (2026-12-16 「전체 적정재고, 본사 적정재고」 · 「적정재고 전체·본사 진행해줘요」)
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_whStockHq.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const W=path.join(__dirname,'../../../src/main/webapp/');
const src=fs.readFileSync(W+'WEB-INF/jsp/main/prod/whStock.jsp','utf8').replace(/\r\n/g,'\n');
let bad=0, ok=0; const T=(c,m)=>{ if(c){ ok++; } else { bad++; console.log('✗ '+m); } };
const WH_SITE=[
  { whCd:'1A', whNm:'본사 1A', defaultYn:'Y', useYn:'Y', siteNm:'본사', hqYn:'Y' },
  { whCd:'1B', whNm:'본사 1B', defaultYn:'N', useYn:'Y', siteNm:'본사', hqYn:'Y' },
  { whCd:'2A', whNm:'어비리 2A', defaultYn:'N', useYn:'Y', siteNm:'어비리', hqYn:'N' },
  { whCd:'3A', whNm:'장서리 3A', defaultYn:'N', useYn:'Y', siteNm:'장서리', hqYn:'N' } ];
const WH_OLD=[ { whCd:'WH1', whNm:'제1창고', defaultYn:'Y', useYn:'Y' }, { whCd:'WH2', whNm:'제2창고', defaultYn:'N', useYn:'Y' } ];
const R=(cd,nm,wh,q,safe)=>({ prodCd:cd, prodNm:nm, spec:'', whCd:wh, curQty:q, safeStock:safe });
/* P1 본사 5+3 · 어비리 40 · 장서리 10 / 전체 적정 100 · 본사 적정 30  → 발주 100−(58+20)=22 · 본사 부족 22 = 어비리 22 이동
   P2 본사 0 · 어비리 4 / 본사 적정 10 → 이동 4 · 본사 부족 6
   P3 본사 50 / 본사 적정 20 → 넉넉
   P4 재고 0(본사 0 한 줄) / 전체 적정 5 → 발주 5 */
const ROWS=[ R('P1','품목1','1A',5,100), R('P1','품목1','1B',3,100), R('P1','품목1','2A',40,100), R('P1','품목1','3A',10,100),
  R('P2','품목2','1A',0,0), R('P2','품목2','2A',4,0), R('P3','품목3','1A',50,0), R('P4','품목4','1A',0,5) ];
let posts=[], hqOk=true, hqFail=false, gotAll=null, wsX=null;
/* 입고 창고별 입고예정(2026-12-16 「본사 재고에 입고예정도 반영해줘요」) — 기본 = P1 의 20 은 어비리(지사)로 들어온다(본사 몫 0 → 종전 기대값 그대로). null = 옛 서버(ok 'N') */
let pendWh=[ { prodCd:'P1', whCd:'2A', remainQty:20 } ];
let histJ={ rows:[], bal:[], closed:[] };   /* 일자별 입·출고 (2026-12-16) */
async function boot(wh, rows, hq){
  posts=[];
  const html=src.replace(/<%@[\s\S]*?%>/g,'').replace(/<%--[\s\S]*?--%>/g,'').replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet').replace(/<script src=[^>]*><\/script>/g,'');
  const dom=new JSDOM(html,{ runScripts:'outside-only', url:'http://x/konet/prod/whStock.do', pretendToBeVisual:true });
  const w=dom.window;
  w.fetch=(u,o)=>{ const body=o&&o.body; posts.push({ u, body });
    let j={ data:[] }, okk=true, txt='';
    if(/whStockHist/.test(u)) j=JSON.parse(JSON.stringify(histJ));
    else if(/whStockList/.test(u)) j={ wh:JSON.parse(JSON.stringify(wh)), data:JSON.parse(JSON.stringify(rows)) };
    else if(/poRemainByProdWh/.test(u)) j=pendWh ? { ok:'Y', data:JSON.parse(JSON.stringify(pendWh)) } : { ok:'N', data:[] };
    else if(/poRemainByProd/.test(u)) j={ data:[ { prodCd:'P1', remainQty:20 } ] };
    else if(/safeHqMap/.test(u)) j=hqOk ? { ok:'Y', data:JSON.parse(JSON.stringify(hq)) } : { ok:'N', data:{} };
    else if(/safeStockBulk/.test(u)){ txt=JSON.stringify({ done:1, miss:0, missCds:[] }); }
    else if(/safeHqSave/.test(u)){ if(hqFail){ okk=false; txt='본사 적정재고를 저장하지 못했습니다'; } else txt=JSON.stringify({ done:1, miss:[] }); }
    return Promise.resolve({ ok:okk, status:okk?200:500, json:()=>Promise.resolve(j), text:()=>Promise.resolve(txt) }); };
  w._alertBox=(m)=>{ w.__alert=m; }; w._toast=(m)=>{ w.__toast=m; }; w._confirmBox=(o)=>{ w.__confirm=o.msg; o.onOk&&o.onOk(); };
  const scr=[...src.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1].replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet')).join('\n');
  w.eval(scr); await new Promise(r=>setTimeout(r,40));
  return w;
}
const wait=(ms)=>new Promise(r=>setTimeout(r,ms||30));
(async()=>{
  let w=await boot(WH_SITE, ROWS, { P1:30, P2:10, P3:20 }), d=w.document; const $$=s=>[...d.querySelectorAll(s)];
  const row=(cd)=>$$('#body tr').find(t=>t.querySelector('td.code') && t.querySelector('td.code').textContent===cd);
  const txt=(el)=>el ? el.textContent.replace(/\s+/g,' ').trim() : '';
  const heads=$$('#head th').map(t=>t.textContent);
  T(heads.join('|')==='품목코드|품목명|규격|본사 1A ★|본사 1B|어비리 2A|장서리 3A|합계|전체 적정|본사 재고|본사 적정|추천', '머리 = 창고 4 + 합계·전체 적정·본사 재고·본사 적정·추천 : '+heads.join('|'));
  T($$('#head th.hqc').length===4, '본사 창고 2 + 본사 재고·본사 적정 머리가 파랑 : '+$$('#head th.hqc').length);
  T(/본사 창고 = 본사 1A · 본사 1B/.test(txt(d.getElementById('hqNote'))) && !/기본창고를 본사로/.test(txt(d.getElementById('hqNote'))), '안내 = 본사 창고 이름 · 기본창고 대체 문구 없음 : '+txt(d.getElementById('hqNote')));
  // P1 — 재고 0 숨김이 켜져 있어도 보이고, 발주 22 + 본사로 이동 22
  { const t=row('P1'), tds=[...t.children].map(txt);
    T(tds[7]==='58 ▼22' && tds[8]==='100' && tds[9]==='8 ▼22' && tds[10]==='30', 'P1 합계 58▼22 · 전체 적정 100 · 본사 재고 8▼22 · 본사 적정 30 : '+tds.slice(7,11).join(' | '));
    T(tds[11]==='발주 22본사로 이동 22', 'P1 추천 = 발주 22 · 본사로 이동 22 : '+tds[11]);
    T(/어비리 2A 22/.test(t.querySelector('.rc.mv').getAttribute('title')) && !/장서리/.test(t.querySelector('.rc.mv').getAttribute('title')), 'P1 이동 = 재고 많은 어비리에서 22 : '+t.querySelector('.rc.mv').getAttribute('title')); }
  { const tds=[...row('P2').children].map(txt); T(tds[11]==='본사로 이동 4본사 부족 6' && tds[9]==='- ▼10', 'P2 = 이동 4 + 본사 부족 6 : '+tds[9]+' / '+tds[11]); }
  { const tds=[...row('P3').children].map(txt); T(tds[11]==='' && tds[9]==='50' && tds[10]==='20', 'P3 넉넉 = 추천 없음 : '+tds.slice(9).join(' | ')); }
  T(!row('P4'), '재고 0 품목은 기본으로 숨김(P4)');
  T(/4 품목/.test(txt(d.getElementById('kpiShort')).replace('전체 적정재고 미달','')) === false && /2 품목/.test(txt(d.getElementById('kpiShort'))), '전체 미달 = 2품목(P1·P4 — 숨긴 품목도 센다) : '+txt(d.getElementById('kpiShort')));
  T(/2 품목 · 이동 가능 2/.test(txt(d.getElementById('kpiHq'))), '본사 미달 = 2품목 · 이동 가능 2 : '+txt(d.getElementById('kpiHq')));
  // 전체 미달만 — 재고 0 인 P4 도 나온다
  d.getElementById('onlyShort').checked=true; w.eval('render()');
  T(!!row('P1') && !!row('P4') && !row('P2') && !row('P3'), '전체 미달만 = P1·P4 (재고 0 품목도) : '+$$('#body td.code').map(t=>t.textContent).join(','));
  T(txt(row('P4').children[11])==='발주 5', 'P4 추천 = 발주 5 : '+txt(row('P4').children[11]));
  d.getElementById('onlyShort').checked=false; d.getElementById('onlyHqShort').checked=true; w.eval('render()');
  T($$('#body td.code').map(t=>t.textContent).join(',')==='P1,P2', '본사 미달만 = P1·P2 : '+$$('#body td.code').map(t=>t.textContent).join(','));
  d.getElementById('onlyHqShort').checked=false; w.eval('render()');
  // 칸 눌러 고치기 — 본사 적정 30 → 8 : 본사 미달이 풀리고 저장 단추가 뜬다
  const edit=async (cd,k,val,key)=>{ const td=row(cd).querySelector('td.ed[data-k="'+k+'"]'); td.dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); const ip=td.querySelector('input'); if(!ip) return false; ip.value=val;
    ip.dispatchEvent(new w.KeyboardEvent('keydown',{ key:key||'Enter', bubbles:true })); await wait(5); return true; };
  T(d.getElementById('safeSaveBtn').style.display==='none', '고친 것이 없으면 저장 단추 숨김');
  T(await edit('P1','h','8'), '본사 적정 칸을 누르면 입력칸');
  { const tds=[...row('P1').children].map(txt); T(tds[10]==='↩8' && tds[9]==='8' && tds[11]==='발주 22' && row('P1').querySelector('td.ed[data-k="h"]').classList.contains('dirty'), '본사 적정 8 로 고치면 본사 미달 풀림 · 노란 칸(↩) : '+tds.slice(9).join(' | '));
    // ★저장 전 되돌리기 (2026-12-16 「원위치기능도 저장전에」)
    const ub=d.getElementById('safeUndoBtn'), hc=()=>row('P1').querySelector('td.ed[data-k="h"]');
    T(ub.style.display==='' && /원래 30/.test(hc().getAttribute('title')) && /원래 값\(30\)/.test(hc().querySelector('.edu').getAttribute('title')), '고친 칸이 있으면 [↩ 원래대로] 가 보이고 · 칸에 원래 값(30)이 적힌다');
    hc().querySelector('.edu').dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); await wait(10);
    T(txt(hc())==='30' && !hc().classList.contains('dirty') && !hc().querySelector('input') && ub.style.display==='none' && d.getElementById('safeSaveBtn').style.display==='none', '칸의 ↩ = 그 칸만 원래 값으로(입력칸이 열리지 않는다) · 고친 것이 없으면 두 단추가 숨는다 : '+txt(hc()));
    await edit('P1','h','8'); await edit('P1','s','70'); await edit('P2','h','3');
    T(/2품목/.test(d.getElementById('safeSaveBtn').textContent) && ub.style.display==='', '다시 두 품목 세 칸 고침');
    row('P1').querySelector('td.ed[data-k="s"] .edu').dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); await wait(10);
    T(txt(row('P1').querySelector('td.ed[data-k="s"]'))==='100' && hc().classList.contains('dirty') && /2품목/.test(d.getElementById('safeSaveBtn').textContent), '한 칸만 되돌려도 같은 품목의 다른 칸 고침은 남는다');
    const np=posts.length; w.__confirm=null; w.eval('safeUndoAll()'); await wait(10);
    T(/2품목/.test(w.__confirm||'') && !d.querySelector('#body td.ed.dirty') && ub.style.display==='none' && posts.length===np && /되돌렸습니다/.test(w.__toast||''), '[↩ 원래대로] = 물어보고 전부 원래 값으로 · 서버로 아무것도 안 보낸다 : '+(w.__confirm||'').replace(/<[^>]+>/g,''));
    T(txt(hc())==='30' && txt(row('P2').querySelector('td.ed[data-k="h"]'))==='10', '되돌린 값 = 본사 적정 30 · 10');
    await edit('P1','h','8'); }
  T(d.getElementById('safeSaveBtn').style.display!=='none' && /1품목/.test(d.getElementById('safeSaveBtn').textContent), '저장 단추 = 1품목 : '+d.getElementById('safeSaveBtn').textContent);
  await edit('P1','h','30'); T(d.getElementById('safeSaveBtn').style.display==='none' && !row('P1').querySelector('td.ed.dirty'), '원래 값으로 되돌리면 고침에서 빠진다');
  await edit('P1','h','77','Escape'); T(txt(row('P1').children[10])==='30', 'Esc = 취소');
  await edit('P1','s','abc'); T(txt(row('P1').children[8])==='100' && /숫자/.test(w.__toast||''), '숫자가 아니면 안 바뀌고 알림 : '+w.__toast);
  // 저장 — 전체·본사가 각자 엔드포인트로
  await edit('P1','s','60'); await edit('P2','h','4'); await edit('P3','s','0');
  T(/2품목/.test(d.getElementById('safeSaveBtn').textContent), '두 품목 고침(P3 은 원래 0 → 0 이라 고침이 아님) : '+d.getElementById('safeSaveBtn').textContent);
  posts=[]; w.__confirm=''; w.eval('safeSave()'); await wait(40);
  { const a=posts.find(x=>/safeStockBulk/.test(x.u)), b=posts.find(x=>/safeHqSave/.test(x.u)), ja=a&&JSON.parse(a.body), jb=b&&JSON.parse(b.body);
    T(ja && ja.rows.length===1 && ja.rows[0].prodCd==='P1' && ja.rows[0].safeStock===60 && ja.rows[0].src==='M', '전체 적정 저장 = P1 60 · 출처 M (P3 은 원래 0 이라 안 감) : '+(a&&a.body));
    T(jb && jb.rows.length===1 && jb.rows[0].prodCd==='P2' && jb.rows[0].safeHq===4, '본사 적정 저장 = P2 4 : '+(b&&b.body));
    T(posts.some(x=>/whStockList/.test(x.u)) && d.getElementById('safeSaveBtn').style.display==='none' && /전체 1품목 · 본사 1품목/.test(w.__toast||''), '저장 뒤 다시 불러오고 단추 숨김 : '+w.__toast); }
  // 본사 > 전체 = 확인창
  await edit('P1','h','500'); posts=[]; w.__confirm=''; w.eval('safeSave()'); await wait(40);
  T(/전체 적정재고보다 큰 품목이 <b>1<\/b>개/.test(w.__confirm||'') && posts.some(x=>/safeHqSave/.test(x.u)), '본사 적정 > 전체 적정 = 확인창 뒤 저장');
  // 본사 저장 실패 — 고친 칸이 남는다
  hqFail=true; await edit('P2','h','9'); await edit('P1','s','70'); posts=[]; w.__alert=''; w.eval('safeSave()'); await wait(40);
  T(/저장하지 못했습니다/.test(w.__alert||'') && !!row('P2').querySelector('td.ed[data-k="h"].dirty') && !row('P1').querySelector('td.ed[data-k="s"].dirty'), '본사 저장 실패 = 본사 칸만 노랗게 남고(전체는 저장됨) 알림');
  { w.eval('window.konetShown()'); await wait(20); T(!!row('P2').querySelector('td.ed.dirty'), '저장 안 한 고침이 있으면 탭 복귀 때 다시 안 불러온다'); }
  hqFail=false;
  // 엑셀 — 새 칸
  { let got=null; w.XLSX={ utils:{ aoa_to_sheet:(a)=>{ gotAll=a; got=a.slice(3); wsX={}; return wsX; }, encode_cell:(o)=>'R'+o.r+'C'+o.c, book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:()=>{} };
    w = await boot(WH_SITE, ROWS, { P1:30, P2:10, P3:20 }); d=w.document;
    w.XLSX={ utils:{ aoa_to_sheet:(a)=>{ gotAll=a; got=a.slice(3); wsX={}; return wsX; }, encode_cell:(o)=>'R'+o.r+'C'+o.c, book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:()=>{} }; w.eval('excel()');
    T(got && got[0].slice(7).join('|')==='합계|전체 적정|발주 부족|본사 재고|본사 입고예정|본사 적정|본사 부족|본사로 이동|이동 내역', '엑셀 머리 : '+(got&&got[0].slice(7).join('|')));
    const p1=got.find(r=>r[0]==='P1'), p4=got.find(r=>r[0]==='P4');
    T(p1 && p1.slice(7).join('|')==='58|100|22|8||30|22|22|어비리 2A 22' && !!p4, '엑셀 P1 줄 · 재고 0 이어도 미달이면 나옴(P4) : '+(p1&&p1.slice(7).join('|'))); }
  // 본사로 지정된 창고가 없으면(지금 쓰는 WH1~3) 기본창고를 본사로
  { w=await boot(WH_OLD, [ R('P1','품목1','WH1',5,0), R('P1','품목1','WH2',40,0) ], { P1:30 }); d=w.document;
    const t=[...d.querySelectorAll('#body tr')].find(x=>x.querySelector('td.code'));
    T(/기본창고를 본사로 봅니다/.test(d.getElementById('hqNote').textContent) && /본사 창고 = 제1창고/.test(d.getElementById('hqNote').textContent.replace(/\s+/g,' ')), '본사 창고 없음 = 기본창고를 본사로 · 안내');
    T(/본사로 이동 25/.test(t.textContent) && /제2창고 25/.test(t.querySelector('.rc.mv').getAttribute('title')), '기본창고 5 · 본사 적정 30 → 제2창고에서 25 이동 추천 : '+t.textContent.replace(/\s+/g,' ').slice(-40)); }
  // 자동 출고는 본사에서 빠진다 → 본사 재고 마이너스 + 지사 재고 = 본사 적정이 없어도 이동 추천 (2026-12-16 「자동 출고가 빠지는 창고 진행해줘요」)
  { w=await boot(WH_SITE, [ R('N1','지사입고 본사출고','1A',-5,0), R('N1','지사입고 본사출고','2A',40,0), R('N2','마이너스뿐','1A',-7,0), R('N3','마이너스+적정','1A',-5,0), R('N3','마이너스+적정','3A',100,0) ], { N3:30 }); d=w.document;
    const rw=(cd)=>[...d.querySelectorAll('#body tr')].find(t=>t.querySelector('td.code') && t.querySelector('td.code').textContent===cd), tx=(el)=>el.textContent.replace(/\s+/g,' ').trim();
    T(tx(rw('N1').children[11])==='본사로 이동 5' && tx(rw('N1').children[9])==='-5 ▼5' && /마이너스/.test(rw('N1').querySelector('.rc.mv').getAttribute('title')), '본사 −5 · 어비리 40 · 본사 적정 없음 = 본사로 이동 5 : '+tx(rw('N1').children[9])+' / '+tx(rw('N1').children[11]));
    T(tx(rw('N2').children[11])==='' && tx(rw('N2').children[9])==='-7', '본사 −7 뿐(지사 재고·적정 없음) = 추천 없음(재고 오류일 뿐) : '+tx(rw('N2').children[9])+' / '+tx(rw('N2').children[11]));
    T(tx(rw('N3').children[11])==='본사로 이동 35', '본사 −5 · 본사 적정 30 · 장서리 100 = 이동 35(마이너스 5 + 적정 30) : '+tx(rw('N3').children[11]));
    T(/2 품목 · 이동 가능 2/.test(tx(d.getElementById('kpiHq'))), '본사 미달 2품목(N1·N3) · 이동 가능 2 : '+tx(d.getElementById('kpiHq'))); }
  { hqOk=false; w=await boot(WH_SITE, [ R('N1','지사입고 본사출고','1A',-5,0), R('N1','지사입고 본사출고','2A',40,0) ], {}); d=w.document; hqOk=true;
    const t=[...d.querySelectorAll('#body tr')].find(x=>x.querySelector('td.code'));
    T(/본사로 이동 5/.test(t.textContent) && !!d.getElementById('kpiHq'), '본사 적정 칸이 없는 DB 에서도 마이너스 → 이동 추천은 나온다'); }
  // 본사 칸이 없는 DB(스크립트 전) — 본사 적정·이동 추천만 감춘다
  { hqOk=false; w=await boot(WH_SITE, ROWS, {}); d=w.document; hqOk=true;
    const heads2=[...d.querySelectorAll('#head th')].map(t=>t.textContent);
    T(heads2.slice(7).join('|')==='합계|전체 적정|본사 재고|추천' && !d.getElementById('kpiHq') && /스크립트/.test(d.getElementById('hqNote').textContent), '스크립트 전 = 본사 적정 칸 없음 · 안내 : '+heads2.slice(7).join('|'));
    const t=[...d.querySelectorAll('#body tr')].find(x=>x.querySelector('td.code') && x.querySelector('td.code').textContent==='P1');
    T(t.children.length===11 && /발주 22/.test(t.textContent) && !t.querySelector('.rc.mv') && !t.querySelector('td.ed[data-k="h"]'), '스크립트 전 = 발주 추천은 그대로 · 이동 추천·본사 적정 칸 없음');
    T(d.querySelector('#body tr.tot').children.length===1+4+1+3, '합계 줄 칸 수가 머리와 맞음'); }
  // ★본사 재고에 입고예정 반영 (2026-12-16 「본사 재고에 입고예정도 반영해줘요」) — 가용 = 본사 재고 + 본사로 들어올 입고예정
  { const tx=(el)=>el.textContent.replace(/\s+/g,' ').trim(), rw=(cd)=>[...d.querySelectorAll('#body tr')].find(t=>t.querySelector('td.code') && t.querySelector('td.code').textContent===cd);
    // 입고 창고 = 본사 1B 로 15 + 어비리로 5 → 본사 몫 15 : 8+15=23 < 30 → 부족 7 (어비리에서 7 이동)
    pendWh=[ { prodCd:'P1', whCd:'1B', remainQty:15 }, { prodCd:'P1', whCd:'2A', remainQty:5 } ];
    w=await boot(WH_SITE, ROWS, { P1:30, P2:10, P3:20 }); d=w.document;
    T(tx(rw('P1').children[9])==='8 +15 ▼7' && /본사로 이동 7/.test(tx(rw('P1').children[11])) && /입고예정 15/.test(rw('P1').children[9].getAttribute('title')), '본사 창고로 올 발주 15 = 본사 재고 「8 +15 ▼7」 · 이동 7 (지사로 올 5 는 안 센다) : '+tx(rw('P1').children[9])+' / '+tx(rw('P1').children[11]));
    T(/발주 22/.test(tx(rw('P1').children[11])), '전체 쪽 「발주 22」는 그대로(전체 입고예정 20)');
    // 입고 창고를 정하지 않은 발주 = 기본창고(본사 1A)로 들어온다 → 본사 몫
    pendWh=[ { prodCd:'P1', whCd:'', remainQty:20 }, { prodCd:'P2', whCd:'', remainQty:6 } ];
    w=await boot(WH_SITE, ROWS, { P1:30, P2:10, P3:20 }); d=w.document;
    T(tx(rw('P1').children[9])==='8 +20 ▼2' && /본사로 이동 2/.test(tx(rw('P1').children[11])), '창고 정하지 않은 발주 20 = 기본창고(본사)로 → 「8 +20 ▼2」 : '+tx(rw('P1').children[9]));
    T(tx(rw('P2').children[9])==='- +6 ▼4' && /본사로 이동 4/.test(tx(rw('P2').children[11])) && !/본사 부족/.test(tx(rw('P2').children[11])), 'P2 본사 0 · 입고예정 6 · 적정 10 → 부족 4 = 어비리 4 이동 · 「본사 부족」 없음 : '+tx(rw('P2').children[9])+' / '+tx(rw('P2').children[11]));
    T(/1 품목|2 품목/.test(tx(d.getElementById('kpiHq'))) && /본사 입고예정/.test(tx(d.getElementById('hqNote'))), '안내 글에 「본사 재고 + 본사 입고예정」 : '+tx(d.getElementById('kpiHq')));
    // 입고예정이 적정을 채우면 미달 아님
    pendWh=[ { prodCd:'P1', whCd:'1A', remainQty:30 } ];
    w=await boot(WH_SITE, ROWS, { P1:30, P2:10, P3:20 }); d=w.document;
    T(tx(rw('P1').children[9])==='8 +30' && !rw('P1').querySelector('.rc.mv') && /= 38/.test(rw('P1').children[9].getAttribute('title')), '본사로 올 30 이 적정을 채우면 미달·이동 추천 없음 · 칸은 「8 +30」 : '+tx(rw('P1').children[9]));
    { let got=null; w.XLSX={ utils:{ aoa_to_sheet:(a)=>{ gotAll=a; got=a.slice(3); wsX={}; return wsX; }, encode_cell:(o)=>'R'+o.r+'C'+o.c, book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:()=>{} }; w.eval('excel()');
      const p1=got.find(x=>x[0]==='P1'); T(p1 && p1[10]===8 && p1[11]===30, '엑셀 — 본사 재고 8 · 본사 입고예정 30 : '+(p1&&p1.slice(10,12).join('|'))); }
    // 옛 서버(창고별 자료 없음) = 전부 «정하지 않음» → 품목별 입고예정(20)을 본사 몫으로
    pendWh=null; w=await boot(WH_SITE, ROWS, { P1:30, P2:10, P3:20 }); d=w.document;
    T(tx(rw('P1').children[9])==='8 +20 ▼2', '창고별 자료를 못 받으면 품목별 입고예정을 기본창고(본사) 몫으로 : '+tx(rw('P1').children[9]));
    // 기본창고가 본사가 아니면 «정하지 않음» 은 본사 몫이 아니다
    pendWh=[ { prodCd:'P1', whCd:'', remainQty:20 } ];
    const WH_X=JSON.parse(JSON.stringify(WH_SITE)); WH_X[0].defaultYn='N'; WH_X[2].defaultYn='Y';
    w=await boot(WH_X, ROWS, { P1:30 }); d=w.document;
    T(tx(rw('P1').children[9])==='8 ▼22', '기본창고가 지사(어비리)면 창고 안 정한 발주는 본사 몫이 아님 : '+tx(rw('P1').children[9]));
    // 본사로 지정된 창고가 없는 옛 구성 = 기본창고가 본사 → 정하지 않은 발주도 본사 몫
    pendWh=[ { prodCd:'P1', whCd:'', remainQty:10 } ];
    w=await boot(WH_OLD, [ R('P1','품목1','WH1',5,0), R('P1','품목1','WH2',40,0) ], { P1:30 }); d=w.document;
    T(/본사로 이동 15/.test(d.querySelector('#body').textContent), '옛 구성(기본창고=본사) : 5 + 입고예정 10 → 이동 15');
    pendWh=[ { prodCd:'P1', whCd:'2A', remainQty:20 } ]; }
  // ★찾기 = 거르지 않고 그 줄로 (2026-12-16 「검색하면 그위치로 가게 선택표시되게」 · 「검색시 선택표시 진하게」)
  { const RW=[ R('A100','종이컵 6.5oz','1A',5,0), R('A200','물티슈','1A',7,0), R('B100','종이컵 8oz','1A',9,0), R('B200','종이빨대','2A',3,0), R('C900','재고없는 종이컵','1A',0,0) ];
    w=await boot(WH_SITE, RW, {}); d=w.document;
    const q=d.getElementById('q'), codes=()=>[...d.querySelectorAll('#body td.code')].map(t=>t.textContent), cur=()=>[...d.querySelectorAll('#body tr.qcur')].map(t=>t.getAttribute('data-cd')).join(','), hit=()=>[...d.querySelectorAll('#body tr.qhit')].map(t=>t.getAttribute('data-cd')).join(',');
    const enter=(shift)=>q.dispatchEvent(new w.KeyboardEvent('keydown',{ key:'Enter', shiftKey:!!shift, bubbles:true, cancelable:true }));
    const np=posts.length; q.value='종이컵'; enter();
    T(posts.length===np && codes().join(',')==='A100,A200,B100,B200' && cur()==='A100' && hit()==='B100' && /1 \/ 2/.test(d.getElementById('qCnt').textContent) && d.getElementById('qNav').style.display==='', 'Enter = 목록은 그대로(서버 조회 없음) · 첫 줄 진하게(A100) · 같이 걸린 줄 옅게(B100) · 「1 / 2」 : '+cur()+' / '+hit());
    enter(); T(cur()==='B100' && hit()==='A100' && /2 \/ 2/.test(d.getElementById('qCnt').textContent), 'Enter 또 = 다음(B100)');
    enter(); T(cur()==='A100', '끝에서 Enter = 처음으로 돌아온다');
    enter(true); T(cur()==='B100', 'Shift+Enter = 이전(끝으로)');
    q.value='a200'; enter(); T(cur()==='A200' && hit()==='' && /1 \/ 1/.test(d.getElementById('qCnt').textContent), '코드로도 찾는다(대소문자 무시) · 글자가 바뀌면 첫 줄부터');
    d.getElementById('onlySplit').checked=false; w.eval('render()'); T(cur()==='A200', '다시 그려도 표시가 남는다');
    w.__toast=''; q.value='재고없는'; enter(); T(cur()==='' && /지금 표에는 안 보입니다/.test(w.__toast||'') && /없음/.test(d.getElementById('qCnt').textContent), '가려진 품목 = 「있지만 안 보입니다」 알림 : '+w.__toast);
    d.getElementById('hideZero').checked=false; w.eval('render()'); enter(); T(cur()==='C900', '「재고 0 품목 숨김」을 풀고 다시 찾으면 그 줄');
    w.__toast=''; q.value='없는품목zz'; enter(); T(cur()==='' && /맞는 품목이 없습니다/.test(w.__toast||''), '없는 글자 = 알림');
    q.value='종이'; enter(); enter(); const c2=cur(); w.eval('load()'); await wait(40);
    T(/findData=&/.test(posts[posts.length-4].body+posts[posts.length-3].body+posts[posts.length-2].body+posts[posts.length-1].body+posts.filter(p=>/whStockList/.test(p.u)).pop().body) && cur()===c2 && codes().length===5, '[조회] = 찾는 글자를 서버로 안 보낸다(거르지 않음) · 보던 줄 그대로 : '+c2+' → '+cur());
    // 줄 누르기 = 고르기(진하게) · 다시 그려도 남음 · 다시 누르면 풀림 · 적정 칸 누르기는 고르기가 아님 (2026-12-16 「선택표시 잘안보임」)
    { const rs=()=>[...d.querySelectorAll('#body tr.rsel')].map(t=>t.getAttribute('data-cd')).join(','), tr=(c)=>d.querySelector('#body tr[data-cd="'+c+'"]');
      T(rs()===cur() && rs()!=='', '찾기로 간 줄 = 고른 줄 : '+rs());
      tr('A200').children[1].dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); T(rs()==='A200', '줄을 누르면 그 줄만 고른 표시 : '+rs());
      w.eval('render()'); T(rs()==='A200', '다시 그려도 남는다');
      tr('A200').children[1].dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); T(rs()==='', '같은 줄을 다시 누르면 풀린다');
      const ed=tr('B100').querySelector('td.ed'); if(ed){ ed.dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); T(rs()==='' && !!ed.querySelector('input'), '적정 칸을 누르면 입력칸(고르기 아님)'); ed.querySelector('input').dispatchEvent(new w.KeyboardEvent('keydown',{ key:'Escape', bubbles:true })); } }
    // ★치는 대로 찾기 (2026-12-16 「치는데로 선택되게」) — Enter 없이 0.2초 뒤 첫 줄 · 못 찾으면 「없음」 · 알림 없음
    { const typ=async (v)=>{ q.value=v; q.dispatchEvent(new w.Event('input',{ bubbles:true })); await wait(260); };
      await typ('b2'); T(cur()==='B200' && /1 \/ 1/.test(d.getElementById('qCnt').textContent), '「b2」 치기만 해도 B200 으로 : '+cur());
      await typ('b'); T(cur()==='B100' && /1 \/ 2/.test(d.getElementById('qCnt').textContent), '한 글자 지워 「b」 = 처음 걸린 줄(B100) · 1 / 2 : '+cur());
      w.__toast=''; await typ('bzz'); T(cur()==='' && /없음/.test(d.getElementById('qCnt').textContent) && !w.__toast, '못 찾으면 「없음」 · 치는 중엔 알림 없음');
      await typ('a'); enter(); T(cur()==='A200' || cur()==='C900', '치고 나서 Enter = 다음 줄 : '+cur()); }
    q.value=''; q.dispatchEvent(new w.Event('input',{ bubbles:true })); T(cur()==='' && hit()==='' && d.getElementById('qNav').style.display==='none', '글자를 지우면 표시도 지워진다'); }
  // ★엑셀 = 기존 서식 (2026-12-16 「엑셀 기존스타일로」) — 제목(두 줄 병합) · 조건 줄 · 하늘색 머리글 · 테두리 · 합계 줄
  { w=await boot(WH_SITE, ROWS, { P1:30, P2:10, P3:20 }); d=w.document; let got=null;
    w.XLSX={ utils:{ aoa_to_sheet:(a)=>{ gotAll=a; got=a.slice(3); wsX={}; return wsX; }, encode_cell:(o)=>'R'+o.r+'C'+o.c, book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:()=>{} }; w.eval('excel()');
    const N=gotAll[3].length;
    T(gotAll[0][0]==='[창고별 재고현황]' && /^기준일자 : 현재/.test(gotAll[2][0]) && /전체 창고 4곳/.test(gotAll[2][0]) && /본사 창고 = 본사 1A · 본사 1B/.test(gotAll[2][0]), '제목 · 조건 줄(기준일·창고·본사 창고) : '+gotAll[2][0]);
    T(wsX['!merges'].length===2 && wsX['!merges'][0].e.c===N-1 && wsX['!merges'][0].e.r===1 && wsX['!cols'].length===N, '제목 두 줄 병합 · 칸 폭');
    T(wsX.R0C0.s.font.sz===17 && wsX.R0C0.s.font.bold && wsX.R3C0.s.fill.fgColor.rgb==='D9EDF7' && wsX.R3C3.s.fill.fgColor.rgb==='D6E6F7' && wsX.R3C0.s.border.top.style==='thin' && wsX.R3C0.s.font.name==='굴림', '제목 17 굵게 · 머리글 하늘색 · 본사 칸 머리는 조금 진하게 · 테두리 · 굴림');
    const tot=gotAll[gotAll.length-1], ti=gotAll.length-1;
    T(tot[0]==='합 계' && tot[1]==='4품목' && tot.slice(3,8).join('|')==='55|3|44|10|112' && tot[9]===27 && tot[10]===58 && wsX['R'+ti+'C0'].s.fill.fgColor.rgb==='FCF8E3' && wsX['R'+ti+'C0'].s.font.bold, '합계 줄 = 창고별 합 · 합계 112 · 발주 부족 27 · 본사 재고 58 · 크림색 굵게 : '+tot.slice(0,11).join('|'));
    const pi=gotAll.findIndex(x=>x[0]==='P1');
    T(wsX['R'+pi+'C9'].s.font.color.rgb==='C0392B' && wsX['R'+pi+'C13'].s.font.color.rgb==='C0392B' && !wsX['R'+pi+'C7'].s.font.color && wsX['R'+pi+'C7'].s.alignment.horizontal==='right' && wsX['R'+pi+'C1'].s.alignment.horizontal==='left', 'P1 발주 부족·본사 부족 칸은 빨강 · 숫자 오른쪽 · 품목명 왼쪽');
    // 마이너스 재고 = 빨강 · 서식 못 쓰는 도구(셸의 옛 XLSX)면 값만
    w=await boot(WH_SITE, [ R('N1','마이너스','1A',-5,0), R('N1','마이너스','2A',40,0) ], {}); d=w.document;
    w.XLSX={ utils:{ aoa_to_sheet:(a)=>{ gotAll=a; wsX={}; return wsX; }, encode_cell:(o)=>'R'+o.r+'C'+o.c, book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:()=>{} }; w.eval('excel()');
    T(wsX.R4C3.s.font.color.rgb==='C0392B' && !wsX.R4C5.s.font.color, '마이너스 재고 칸(본사 1A −5)은 빨강 · 어비리 40 은 그대로');
    w.XLSX={ utils:{ aoa_to_sheet:(a)=>{ gotAll=a; wsX={}; return wsX; }, book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:()=>{ w.__wrote=1; } }; w.__wrote=0; w.eval('excel()');
    T(w.__wrote===1 && !wsX['!merges'], '서식을 못 쓰는 도구여도 값은 내려받는다');
    w=await boot(WH_SITE, [], {}); w.XLSX={ utils:{ aoa_to_sheet:()=>({}), encode_cell:()=>'x', book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:()=>{ w.__wrote=1; } }; w.__wrote=0; w.__alert=''; w.eval('excel()');
    T(w.__wrote===0 && /내보낼 품목이 없습니다/.test(w.__alert||''), '품목이 없으면 파일을 안 만들고 알림'); }
  // ★창고 골라 보기 (2026-12-16 「각 창고별 선택해서 볼수있게」)
  { const tx=(el)=>el.textContent.replace(/\s+/g,' ').trim();
    w=await boot(WH_SITE, ROWS, { P1:30, P2:10, P3:20 }); d=w.document;
    const sel=d.getElementById('whSel'), hd=()=>[...d.querySelectorAll('#head th')].map(t=>t.textContent), codes=()=>[...d.querySelectorAll('#body td.code')].map(t=>t.textContent);
    T([...sel.options].map(o=>o.value).join(',')===',S:본사,1A,1B,2A,3A' && sel.querySelectorAll('optgroup').length===3 && /본사 전체 \(2개 창고\)/.test(sel.textContent), '선택 칸 = 전체 · 본사 전체 · 창고 4 (사업장별 묶음, 창고 하나뿐인 사업장엔 「전체」 없음) : '+[...sel.options].map(o=>o.value).join(','));
    sel.value='2A'; w.eval('render()');
    T(hd().join('|')==='품목코드|품목명|규격|어비리 2A|전체 합계|전체 적정|본사 재고|본사 적정|추천' && codes().join(',')==='P1,P2', '어비리 2A = 그 칸만 · 그 창고에 재고가 있는 품목만(P1 40 · P2 4) : '+hd().slice(3).join('|')+' / '+codes().join(','));
    { const p1=[...d.querySelectorAll('#body tr')].find(t=>t.querySelector('td.code') && t.querySelector('td.code').textContent==='P1'), c=[...p1.children].map(tx);
      T(c[3]==='40' && c[4]==='58 ▼22' && c[6]==='8 ▼22' && /본사로 이동 22/.test(c[8]), '고른 창고 40 · 합계·본사 재고·추천은 전 창고 기준 그대로 : '+c.slice(3).join(' | '));
      T(d.querySelector('#body tr.tot').children.length===p1.children.length-2 && tx(d.querySelector('#body tr.tot').children[1])==='44', '합계 줄 = 어비리 2A 합 44 · 칸 수 맞음'); }
    T(d.querySelectorAll('#kpis .kpi.pick').length===1 && d.querySelectorAll('#kpis .kpi.dimk').length===3 && /창고 1 \/ 4/.test(tx(d.getElementById('cnt'))), '위 카드 = 고른 창고 강조 · 나머지 흐림 · 「창고 1 / 4」 : '+tx(d.getElementById('cnt')));
    sel.value='S:본사'; w.eval('render()');
    T(hd().slice(3,5).join('|')==='본사 1A ★|본사 1B' && codes().join(',')==='P1,P3', '본사 전체 = 본사 창고 2칸 · 본사에 재고 있는 품목(P1·P3) : '+codes().join(','));
    d.getElementById('hideZero').checked=false; w.eval('render()');
    T(codes().join(',')==='P1,P2,P3,P4', '「재고 0 품목 숨김」을 풀면 전 품목');
    d.getElementById('hideZero').checked=true; sel.value='3A'; w.eval('render()');
    { let got=null; w.XLSX={ utils:{ aoa_to_sheet:(a)=>{ gotAll=a; got=a.slice(3); wsX={}; return wsX; }, encode_cell:(o)=>'R'+o.r+'C'+o.c, book_new:()=>({}), book_append_sheet:()=>{} }, writeFile:(b,nm)=>{ w.__xl=nm; } }; w.eval('excel()');
      T(got[0].slice(3,5).join('|')==='장서리 3A|전체 합계' && got.length===3 && got[1][0]==='P1' && got[1][3]===10 && got[2][0]==='합 계' && got[2][3]===10 && /3A_/.test(w.__xl), '엑셀도 고른 창고 칸 · 그 창고 품목만 · 파일 이름에 창고 : '+got[0].slice(3,5).join('|')+' / '+w.__xl); }
    // 카드를 눌러 고르기 · 다시 누르면 전체
    d.querySelectorAll('#kpis .kpi.whk')[1].dispatchEvent(new w.MouseEvent('click',{ bubbles:true }));
    w.eval("whPick('1B')"); T(sel.value==='1B' && hd()[3]==='본사 1B' && codes().join(',')==='P1', '카드(본사 1B) = 그 창고만 : '+codes().join(','));
    w.eval("whPick('1B')"); T(sel.value==='' && hd().length===12, '같은 카드를 다시 누르면 전체 창고');
    // 다시 조회해도 고른 창고 유지 · 「미달만」과 같이 쓰면 재고 0 도 보인다
    sel.value='2A'; w.eval('load()'); await wait(40);
    T(d.getElementById('whSel').value==='2A' && hd()[3]==='어비리 2A', '다시 조회해도 고른 창고가 남는다');
    d.getElementById('onlyShort').checked=true; w.eval('render()');
    T(codes().join(',')==='P1,P4', '「전체 미달만」과 같이 = 미달 품목은 그 창고에 재고가 없어도(P4) 나온다 : '+codes().join(','));
    // ── 일자별 입·출고 (2026-12-16 「상단 클릭시 일자별로 출고내역 · 어디에서 출고 몇개 어디로 몇개 입고」) ──
    histJ={ bal:[ { whCd:'1A', qty:100 }, { whCd:'2A', qty:10 } ], closed:['20261215'], rows:[
      { trxDt:'20261216', ioGb:'O', qty:30, whCd:'1A', refGb:'SHIPOUT', refNo:'20261216', actYn:'Y' },
      { trxDt:'20261216', ioGb:'O', qty:5, whCd:'1A', refGb:'SALE', refNo:'S1', actYn:'P', vendorNm:'우리식당' },
      { trxDt:'20261215', ioGb:'A', qty:-12, whCd:'2A', refGb:'MOVE', refNo:'MV1', actYn:'Y' },
      { trxDt:'20261215', ioGb:'A', qty:12, whCd:'1A', refGb:'MOVE', refNo:'MV1', actYn:'Y' },
      { trxDt:'20261215', ioGb:'I', qty:40, whCd:'2A', refGb:'PURCH', refNo:'P-1', actYn:'Y', vendorNm:'더세경' },
      { trxDt:'20261215', ioGb:'R', qty:-3, whCd:'1A', refGb:'PURCH', refNo:'P-2', actYn:'Y', vendorNm:'더세경' },
      { trxDt:'20261214', ioGb:'A', qty:-2, whCd:'1A', refGb:'', refNo:'', actYn:'Y' } ] };
    d.getElementById('onlyShort').checked=false; sel.value=''; w.eval('render()');
    const trP1=()=>[...d.querySelectorAll('#body tr[data-cd]')].find(t=>t.getAttribute('data-cd')==='P1');
    trP1().children[1].dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); await wait(260);
    const hp=posts.filter(p=>/whStockHist/.test(p.u)).pop();
    T(hp && /prodCd=P1/.test(hp.body) && /toDt=99991231/.test(hp.body) && /frDt=\d{8}/.test(hp.body), '줄을 누르면 그 품목 일자별 조회(기준일 비면 끝 없음) : '+(hp&&hp.body));
    const hrows=()=>[...d.querySelectorAll('#histBody table.hg tbody tr')].map(t=>[...t.children].map(tx));
    { const R2=hrows();
      T(R2.length===1 && /^12-15/.test(R2[0][0]), '창고 이동이 있는 날만(12-15) — 매입·출고만 있는 날은 안 나온다 : '+R2.map(x=>x[0]).join(' / '));
      T(/어비리 2A → 본사 1A12/.test(R2[0][1]) && /매입 → 어비리 2A40/.test(R2[0][1]) && !/판매전표|발주현황표|매입 → 본사/.test(tx(d.getElementById('histBody'))), '이동 = 어비리 2A → 본사 1A 12 + 지사 매입 → 어비리 2A 40 · 판매전표·발주현황표·본사 매입은 안 보임 : '+R2[0][1]);
      T(/본사 1A95 → 107\(\+12\)/.test(R2[0][2]) && /어비리 2A10 → 38\(\+28\)/.test(R2[0][2]), '재고 이동 전 → 뒤 · 이동 뒤 = 그날까지 모든 입·출고로 쌓은 창고별(본사 100-2+12-3=107 · 어비리 10+40-12=38) : '+R2[0][2]);
      T(/이동 1건/.test(tx(d.getElementById('histSum'))) && /어비리 2A → 본사 1A 12/.test(tx(d.getElementById('histSum'))), '요약 = 이동 건수 · 경로별 합 : '+tx(d.getElementById('histSum')));
      T(/최근 90일/.test(d.getElementById('histPrd').selectedOptions[0].textContent), '기간 기본 = 최근 90일(이동은 드물다)'); }
    histJ={ bal:[], closed:[], rows:[ { trxDt:'20261216', ioGb:'O', qty:3, whCd:'1A', refGb:'SALE', refNo:'S9', actYn:'Y', vendorNm:'풍풍플라워' } ] };
    w.eval('histLoad()'); await wait(40);
    T(!d.querySelector('#histBody table') && /창고 이동·지사 매입 입고가 없습니다/.test(d.getElementById('histBody').innerHTML.replace(/<b>|<\/b>/g,'')), '이동 없는 품목 = 「창고 이동이 없습니다」 안내');
    trP1().children[1].dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); await wait(260);
    T(!d.querySelector('#histBody table') && /품목 줄을 누르면/.test(tx(d.getElementById('histBody'))), '같은 줄을 다시 눌러 풀면 안내문으로');
    // 찾으면 그 줄이 «고른 줄»(파랑) + 아래 이동 내역도 그 품목 · 다른 줄을 누르면 그 줄로 (2026-12-16 「노란색 제거 · 검색했는지 다른것 선택하면 선택되게」)
    { const q=d.getElementById('q'); q.value='P3'; q.dispatchEvent(new w.Event('input',{ bubbles:true })); await wait(500);
      const sel=()=>[...d.querySelectorAll('#body tr.rsel')].map(t=>t.getAttribute('data-cd'));
      const hp=posts.filter(p=>/whStockHist/.test(p.u)).pop();
      T(sel().join()==='P3' && /prodCd=P3/.test(hp.body), '찾은 줄 = 고른 줄(파랑) · 아래 이동 내역도 P3 : '+sel().join()+' | '+hp.body);
      trP1().children[1].dispatchEvent(new w.MouseEvent('click',{ bubbles:true })); await wait(260);
      T(sel().join()==='P1' && /prodCd=P1/.test(posts.filter(p=>/whStockHist/.test(p.u)).pop().body), '찾은 뒤 다른 줄을 누르면 그 줄이 고른 줄 · 아래도 그 품목 : '+sel().join());
      q.value=''; q.dispatchEvent(new w.Event('input',{ bubbles:true })); await wait(300); }
    // 막대 = 위 표 최대 높이 끌기 · 두 번 누르면 처음 크기
    { const c=d.getElementById('gridCard'), bar=d.getElementById('vsp'); w.eval('topSet(300,true)');
      T(c.style.maxHeight==='300px' && w.localStorage.getItem('konet.whStock.topH')==='300', '막대로 정한 높이 = 표 최대 높이 · 이 PC 에 기억');
      bar.dispatchEvent(new w.MouseEvent('dblclick',{ bubbles:true }));
      T(w.localStorage.getItem('konet.whStock.topH')===null && c.style.maxHeight!=='300px', '두 번 누르면 기억을 지우고 처음 크기'); }
    // 사업장 없는 옛 구성 = 평평한 목록
    w=await boot(WH_OLD, [ R('P1','품목1','WH1',5,0), R('P1','품목1','WH2',40,0) ], {}); d=w.document;
    T([...d.getElementById('whSel').options].map(o=>o.value).join(',')===',WH1,WH2' && !d.getElementById('whSel').querySelector('optgroup'), '사업장 없는 구성 = 묶음 없이 창고만'); }
  console.log((bad?'✗ ':'✓ ')+'sim_whStockHq : 통과 '+ok+' · 실패 '+bad); process.exit(bad?1:0);
})();
