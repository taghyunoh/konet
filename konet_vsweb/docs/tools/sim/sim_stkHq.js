/* 품목별재고현황 ① 본사재고·본사적정 칸 (2026-12-17 「여기에도 1번 본사재고, 본사적정」)
   logi-oh.js 의 stkHq·stkHqQty·stkHqSafe·stkHqTot·_stkCells·stkVenHead 를 떼어 가짜 fetch 로 돌리고, JSP 의 머리줄·총합계 칸 수를 센다.
   쓰는 법 : node docs/tools/sim/sim_stkHq.js */
const fs=require('fs'), path=require('path'), vm=require('vm');
const ROOT=path.resolve(__dirname,'../../..');
const J=fs.readFileSync(path.join(ROOT,'src/main/webapp/WEB-INF/jsp/main/admin/logistics_demo2.jsp'),'utf8').replace(/\r\n/g,'\n');
const O=fs.readFileSync(path.join(ROOT,'src/main/webapp/js/winct/logi-oh.js'),'utf8').replace(/\r\n/g,'\n');
function fnOf(src,name){ const i=src.indexOf('\n  function '+name+'('); if(i<0) throw new Error('함수 없음 '+name); let d=0, j=src.indexOf('{',i); for(let k=j;k<src.length;k++){ if(src[k]==='{') d++; else if(src[k]==='}'){ d--; if(!d) return src.slice(i,k+1); } } }
function lineOf(src,head){ const i=src.indexOf(head); if(i<0) throw new Error('줄 없음 '+head); return src.slice(i, src.indexOf('\n',i)); }
let ok=0, bad=0; const t=(n,c,i)=>{ if(c) ok++; else { bad++; console.log('✗ '+n+(i!==undefined?' — '+i:'')); } };
let calls=[], whFail=false, repaint=0;
const ctx=vm.createContext({ console, Promise, setTimeout,
  fetch:(u,o)=>{ calls.push(u+' '+(o&&o.body||'')); let j={};
    if(/whStockList/.test(u)){ if(whFail) return Promise.resolve({ ok:false, status:500, json:()=>Promise.resolve({}) });
      j={ wh:[ {whCd:'1A',whNm:'본사 1A',hqYn:'Y',defaultYn:'Y'}, {whCd:'1B',whNm:'본사 1B',hqYn:'Y'}, {whCd:'2A',whNm:'어비리 2A',hqYn:'N'} ],
          data:[ {prodCd:'P1',whCd:'1A',curQty:5}, {prodCd:'P1',whCd:'1B',curQty:3}, {prodCd:'P1',whCd:'2A',curQty:40}, {prodCd:'P2',whCd:'1A',curQty:-7}, {prodCd:'P3',whCd:'2A',curQty:9} ] }; }
    else if(/safeHqMap/.test(u)) j={ ok:'Y', data:{ P1:30, P2:10 } };
    return Promise.resolve({ ok:true, status:200, json:()=>Promise.resolve(j) }); },
  KONET_CTX:'/konet', stkAsOfEff:()=>'2026-12-10', stkStatusRender:()=>{ repaint++; } });
ctx.window=ctx; ctx._stkRows=[ {prodCd:'P1'}, {prodCd:'P2'}, {prodCd:'P3'} ];
vm.runInContext([ fnOf(J,'_cnum'), fnOf(J,'_cesc'), 'function _fmtYmd(s){ return String(s||""); }',
  lineOf(O,'  var _stkHqS='), fnOf(O,'stkHq'), fnOf(O,'stkHqQty'), fnOf(O,'stkHqSafe'),
  lineOf(O,'  window.stkHq=stkHq;'), lineOf(O,'  window.stkHqTot='), fnOf(O,'_stkCells'), fnOf(O,'stkVenHead') ].join('\n'), ctx);
(async()=>{
  const cells=(cd)=>vm.runInContext('_stkCells({prodCd:"'+cd+'", inQty:1, outQty:0, curQty:1, safeStock:0, avgInPrice:0, stockAmt:0}, false, null)', ctx);
  let c=cells('P1'); t('읽는 중 = 숫자 칸 12개 · 본사 두 칸 비어 있음', c.length===12 && c[6].h==='' && c[7].h==='', c.length+' / '+c[6].h+' / '+c[7].h);
  await new Promise(r=>setTimeout(r,20));
  t('조회 2건만(창고 재고·본사 적정) — 기준일 함께', calls.length===2 && /whStockList\.do findData=&asOfDt=2026-12-10/.test(calls[0]) && /safeHqMap/.test(calls[1]), calls.join(' | '));
  t('도착하면 표를 다시 그린다', repaint===1, repaint);
  c=cells('P1'); t('P1 본사 재고 = 1A 5 + 1B 3 = 8 (어비리 40 제외) · 본사 적정 30', c[6].h==='8' && c[7].h==='30', c[6].h+' / '+c[7].h);
  t('P1 말풍선 = 본사 창고 이름', /본사 1A·본사 1B/.test(c[6].a), c[6].a);
  c=cells('P2'); t('P2 본사 -7 빨강 · 적정 10', c[6].h==='-7' && /#c0392b/.test(c[6].a) && c[7].h==='10', c[6].h+' '+c[6].a);
  c=cells('P3'); t('P3 지사에만 = 본사 0 · 적정 없음 빈 칸', c[6].h==='0' && c[7].h==='', c[6].h+' / '+c[7].h);
  t('같은 조회 안에서는 다시 안 읽는다', (cells('P1'), calls.length===2), calls.length);
  t('총합계 본사 = 8 − 7 + 0 = 1', vm.runInContext('stkHqTot(_stkRows)', ctx)==='1', vm.runInContext('stkHqTot(_stkRows)', ctx));
  ctx._stkRows=[ {prodCd:'P1'} ]; cells('P1');
  t('[조회]로 목록이 바뀌면 다시 읽는다', calls.length===4, calls.length);
  await new Promise(r=>setTimeout(r,20));
  whFail=true; ctx._stkRows=[ {prodCd:'P1'} ]; cells('P1'); await new Promise(r=>setTimeout(r,20));
  c=cells('P1'); t('창고 재고 못 받으면 본사 재고 빈 칸 · 본사 적정은 그대로', c[6].h==='' && c[7].h==='30', c[6].h+' / '+c[7].h);
  t('못 받으면 총합계 칸도 빈 칸', vm.runInContext('stkHqTot(_stkRows)', ctx)==='');
  // 칸 수 — JSP 머리줄 · 총합계 · 매입처 머리줄 · 매칭 줄
  const th=(lineOf(J,"    var thead='<thead><tr><th>품목코드</th><th>품목명</th><th style=\"text-align:right\">입고</th>").match(/<th[ >]/g)||[]).length;
  t('① 머리줄 = 14칸', th===14, th);
  const tl=lineOf(J,"    var totalRow='<tr class=\"close-total\"><td colspan=\"2\" style=\"text-align:left\">■ 총합계</td><td style=\"text-align:right\">'+_cnum(tI)");
  t('총합계 = 1(colspan 2) + 12 = 14칸', (tl.match(/<td[ >]/g)||[]).length===13, (tl.match(/<td[ >]/g)||[]).length);
  t('본사 칸이 적정 뒤 · 이동평균단가 앞', /적정<\/th><th[^>]*>본사재고<\/th><th[^>]*>본사적정<\/th><th style="text-align:right">이동평균단가/.test(lineOf(J,"    var thead='<thead><tr><th>품목코드</th><th>품목명</th><th style=\"text-align:right\">입고</th>")));
  t('매칭 줄 칸 수 = 14', /stkAliasRows\(r\.prodCd, r\.extQtys, 14, 0, 4,/.test(J));
  const vh=vm.runInContext('stkVenHead({ k:"V1", nm:"매입처", rows:[1], open:true, inQ:1, retQ:0, outQ:0, curQ:1, amt:5 })', ctx);
  t('매입처 머리줄 = 1(colspan 2) + 12 = 14칸', (vh.match(/<td[ >]/g)||[]).length===13, (vh.match(/<td[ >]/g)||[]).length);
  t('품목 줄 = 품목코드·품목명 2 + 숫자 12 = 머리 14', 2+cells('P1').length===th, 2+cells('P1').length);
  console.log((bad?'✗ ':'✓ ')+'sim_stkHq : 통과 '+ok+' · 실패 '+bad); process.exit(bad?1:0);
})().catch(e=>{ console.log('✗ '+e.stack); process.exit(1); });
