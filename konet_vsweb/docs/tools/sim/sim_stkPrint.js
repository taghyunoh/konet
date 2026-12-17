/* 품목별재고현황 ① 엑셀·인쇄 + ② 수불 내역 엑셀·인쇄 (2026-12-17 「수정내용 (엑셀, 인쇄)도 적용」)
   logi-oh.js 의 _stkSheetData·stkExcel·stkPrint·_stkLedGrid·stkLedPrint·stkLedXls 를 jsdom 에 태운다.
   쓰는 법 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_stkPrint.js */
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const ROOT=path.resolve(__dirname,'../../..');
const J=fs.readFileSync(path.join(ROOT,'src/main/webapp/WEB-INF/jsp/main/admin/logistics_demo2.jsp'),'utf8').replace(/\r\n/g,'\n');
const O=fs.readFileSync(path.join(ROOT,'src/main/webapp/js/winct/logi-oh.js'),'utf8').replace(/\r\n/g,'\n');
const XB=fs.readFileSync(path.join(ROOT,'src/main/webapp/assets/vendor/xlsx-js-style/xlsx.bundle.js'),'utf8');
function fnOf(src,name){ const i=src.indexOf('\n  function '+name+'('); if(i<0) throw new Error('함수 없음 '+name); let d=0, j=src.indexOf('{',i); for(let k=j;k<src.length;k++){ if(src[k]==='{') d++; else if(src[k]==='}'){ d--; if(!d) return src.slice(i,k+1); } } }
function lineOf(src,head){ const i=src.indexOf(head); if(i<0) throw new Error('줄 없음 '+head); return src.slice(i, src.indexOf('\n',i)); }
let ok=0, bad=0; const t=(n,c,i)=>{ if(c) ok++; else { bad++; console.log('✗ '+n+(i!==undefined?' — '+i:'')); } };
const dom=new JSDOM('<div class="side-comp">🏢 (주)코네트</div><input id="stkAsOf" value=""><input id="stkSrch" value=""><select id="stkWh"><option value="">전 창고</option></select>'
  +'<div id="stkLedgerHead"><span>1000455370 아이스컵 <button>▲ 위로 펼치기</button> <span class="led-hq">본사 재고 12</span></span></div>'
  +'<div id="stkLedMonBox"><button class="btn-line">1개월</button><button class="btn-teal">전체</button></div>'
  +'<div id="stkLedgerBody"><table><thead><tr><th>일자</th><th>품목코드</th><th>구분</th><th>수량</th><th>단가</th><th>금액</th><th>매입처</th></tr></thead><tbody>'
  +'<tr class="led-mon"><td rowspan="2">▣ 2026-12 합계</td><td rowspan="2">총합계 -3</td><td>입고</td><td>5</td><td></td><td>50,000</td><td class="led-bal" rowspan="2">입고 5 출고 8 해당월재고 12 본사 12</td></tr>'
  +'<tr class="led-mon"><td>출고</td><td>8</td><td></td><td>0</td></tr>'
  +'<tr><td>2026-12-10</td><td>1000455370</td><td>입고 <span>본사 1A</span></td><td>5</td><td>10,000</td><td>50,000</td><td><a href="#">00272</a></td></tr>'
  +'<tr><td>2026-12-11</td><td>1000455370</td><td>출고</td><td>-8</td><td>0</td><td>0</td><td></td></tr>'
  +'</tbody></table></div>', { runScripts:'outside-only', url:'http://x/konet/' });
const w=dom.window; let opened=[], saved=null;
w.open=()=>{ const doc={ html:'', write(h){ this.html+=h; }, close(){} }; const win={ document:doc, focus(){}, print(){ win.printed=true; } }; opened.push(win); return win; };
w._toast=()=>{}; w._alertBox=(m)=>{ w.__alert=m; };
w.eval(XB); const X=w.XLSX; X.writeFile=(wb, fn)=>{ saved={ wb, fn }; };
w._stkRows=[]; w._stkAliasRev=null; w._stkVen=false; w.KONET_CTX='';
w._stkView=[ { prodCd:'P1', prodNm:'품목1', vendorNm:'매입처A', inQty:10, retQty:0, outQty:2, curQty:8, poRemainQty:0, safeStock:30, avgInPrice:100, stockAmt:800 },
             { prodCd:'P2', prodNm:'품목2', vendorNm:'매입처A', inQty:0, retQty:0, outQty:7, curQty:-7, poRemainQty:0, safeStock:0, avgInPrice:0, stockAmt:0 } ];
w.eval([ fnOf(J,'_cnum'), fnOf(J,'_cesc'), fnOf(J,'stkShortOf'), fnOf(O,'stkSubMains'), fnOf(O,'stkAsOfEff'),
  'function stkHq(){ return { q:{ P1:5, P2:-7 }, safe:{ P1:20 }, nm:"본사 1A", set:{"1A":1} }; }', fnOf(O,'stkHqQty'), fnOf(O,'stkHqSafe'),
  'function ssLoadStyleXlsx(cb){ cb(window.XLSX); }',
  fnOf(O,'_stkSheetData'), fnOf(O,'stkExcel'), fnOf(O,'_stkPrintWin'), fnOf(O,'stkPrint'), fnOf(O,'_stkLedGrid'), fnOf(O,'stkLedPrint'), fnOf(O,'stkLedXls') ].join('\n'));
// ① 엑셀
w.stkExcel();
t('① 엑셀 저장됨', !!saved, saved && saved.fn);
if(saved){ const ws=saved.wb.Sheets[saved.wb.SheetNames[0]], A=X.utils.sheet_to_json(ws,{header:1,defval:''}); const H=A[4];
  t('① 엑셀 머리 = 본사 재고·본사 적정이 미달 뒤 · 18칸', H.length===18 && H[11]==='미달' && H[12]==='본사 재고' && H[13]==='본사 적정' && H[14]==='이동평균단가', H.join('|'));
  const p1=A.find(r=>r[3]==='P1'), p2=A.find(r=>r[3]==='P2'), tot=A.find(r=>r[0]==='총합계');
  t('① 엑셀 P1 본사 5 · 본사 적정 20', p1 && p1[12]===5 && p1[13]===20, p1 && p1.join('|'));
  t('① 엑셀 P2 본사 -7 · 적정 빈 칸', p2 && p2[12]===-7 && p2[13]==='', p2 && p2.join('|'));
  t('① 엑셀 총합계 본사 -2', tot && tot[12]===-2, tot && tot.join('|'));
  const ref=X.utils.encode_cell({ r:A.indexOf(p2), c:12 }); t('① 엑셀 본사 음수 빨강', ws[ref].s && ws[ref].s.font.color && ws[ref].s.font.color.rgb==='C0392B'); }
// ① 인쇄
w.stkPrint(); const P=opened[0];
t('① 인쇄 창 열림·인쇄 호출', P && /<h1>품목별재고현황<\/h1>/.test(P.document.html));
if(P){ const d2=new JSDOM(P.document.html).window.document; const th=[...d2.querySelectorAll('thead th')].map(x=>x.textContent);
  t('① 인쇄 머리 = 엑셀 머리와 같다(본사 두 칸)', th.length===18 && th[12]==='본사 재고' && th[13]==='본사 적정', th.join('|'));
  const trs=[...d2.querySelectorAll('tbody tr')]; const c2=(cd)=>trs.find(r=>r.children[3].textContent===cd);
  t('① 인쇄 P2 본사 -7 빨강 · hq 바탕', c2('P2') && c2('P2').children[12].textContent==='-7' && /red/.test(c2('P2').children[12].className) && /hq/.test(c2('P2').children[12].className));
  t('① 인쇄 총합계 줄 = tot · 본사 -2', trs[trs.length-1].className==='tot' && trs[trs.length-1].children[12].textContent==='-2');
  t('① 인쇄 조회조건·회사 이름', /조회조건 : 기준일 현재 · 창고 전 창고/.test(P.document.html) && /\(주\)코네트/.test(P.document.html)); }
setTimeout(()=>{
  t('인쇄 창에서 print() 를 부른다', P && P.printed===true);
  // ② 격자
  const G=w._stkLedGrid();
  t('② 격자 = 머리 1 + 5줄 · 7칸', G && G.grid.length===5 && G.nc===7, G && G.grid.length+'/'+G.nc);
  t('② rowspan 편 자리 = 빈 칸 · 달 이름은 첫 줄에만', G.grid[1][0]==='▣ 2026-12 합계' && G.grid[2][0]==='' && G.grid[2][2]==='출고' && G.grid[2][3]===8, JSON.stringify(G.grid[2]));
  t('② 숫자는 숫자로 (50,000 → 50000 · -8)', G.grid[1][5]===50000 && G.grid[4][3]===-8);
  t('② 달 합계 칸에 해당월재고·본사', /해당월재고 12 본사 12/.test(G.grid[1][6]));
  t('② 병합 = rowspan 3곳', G.merges.length===3, JSON.stringify(G.merges));
  t('② 머리 글 = 단추 빼고 본사 재고 포함 · 기간 = 전체', G.head==='1000455370 아이스컵 본사 재고 12' && G.per==='전체', G.head+' / '+G.per);
  // ② 엑셀
  saved=null; w.stkLedXls();
  t('② 엑셀 저장 · 파일 이름에 품목코드', saved && /^수불내역_1000455370_\d{8}\.xlsx$/.test(saved.fn), saved && saved.fn);
  if(saved){ const ws=saved.wb.Sheets['수불내역'], A=X.utils.sheet_to_json(ws,{header:1,defval:''});
    t('② 엑셀 제목·조건 줄', A[0][0]==='선택 품목 수불 내역' && /본사 재고 12 · 기간 전체 · 출력일자/.test(A[2][0]), A[2][0]);
    t('② 엑셀 머리줄 = 4행', A[3].join('|')==='일자|품목코드|구분|수량|단가|금액|매입처', A[3].join('|'));
    t('② 엑셀 병합 옮김(+3행)', ws['!merges'].some(m=>m.s.r===4 && m.e.r===5 && m.s.c===0));
    const mref=X.utils.encode_cell({ r:4, c:2 }); t('② 엑셀 달 합계 줄 크림', ws[mref].s && ws[mref].s.fill && ws[mref].s.fill.fgColor.rgb==='FCF8E3');
    const nref=X.utils.encode_cell({ r:7, c:3 }); t('② 엑셀 음수 빨강 · 천 단위', ws[nref].v===-8 && ws[nref].z==='#,##0' && ws[nref].s.font.color.rgb==='C0392B'); }
  // ② 인쇄
  w.stkLedPrint(); const Q=opened[1];
  t('② 인쇄 창 = 표 복제 · 링크는 글자로 · 단추 없음', Q && /<table>/.test(Q.document.html) && !/<a /.test(Q.document.html) && /00272/.test(Q.document.html) && !/<button/.test(Q.document.html));
  t('② 인쇄 머리 글', Q && /1000455370 아이스컵 본사 재고 12 · 기간 전체/.test(Q.document.html));
  // 고른 품목 없음
  w.document.getElementById('stkLedgerBody').innerHTML=''; w.__alert=''; const n0=opened.length; w.stkLedPrint();
  t('② 품목 안 고르면 안내만', /품목을 먼저 고르세요/.test(w.__alert) && opened.length===n0);
  console.log((bad?'✗ ':'✓ ')+'sim_stkPrint : 통과 '+ok+' · 실패 '+bad); process.exit(bad?1:0);
}, 400);
