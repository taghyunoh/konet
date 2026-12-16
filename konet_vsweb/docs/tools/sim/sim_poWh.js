// 발주서 «입고 창고» (mangr/poReg.jsp #poWh) 시뮬 (2026-12-16 「외부거래처 발주 및 입고를 통해 어디로 입고인지 정해서」)
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_poWh.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const W=path.join(__dirname,'../../../src/main/webapp/');
const src=fs.readFileSync(W+'WEB-INF/jsp/main/mangr/poReg.jsp','utf8').replace(/\r\n/g,'\n');
const prt=fs.readFileSync(W+'WEB-INF/jsp/main/mangr/poPrint.jsp','utf8');
let bad=0, ok=0; const T=(c,m)=>{ if(c){ ok++; } else { bad++; console.log('✗ '+m); } };
const fn=(name)=>{ const i=src.indexOf('function '+name+'('); if(i<0) throw new Error('없음 '+name); let d=0, j=src.indexOf('{',i); for(let k=j;k<src.length;k++){ if(src[k]==='{') d++; else if(src[k]==='}'){ d--; if(!d) return src.slice(i,k+1); } } };
const dom=new JSDOM('<select id="poWh"><option value="">정하지 않음</option></select><select id="cvWh"></select>',{ runScripts:'outside-only' }); const w=dom.window, d=w.document;
w.eval('function esc(s){ return (""+(s==null?"":s)).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"); }\nvar _cvWh=[], _cvWhOk=false;\n'+fn('poWhFill')+'\n'+fn('poWhSet')+'\n'+fn('cvWhSet'));
const e=d.getElementById('poWh'), opts=()=>[...e.options].map(o=>o.value+'='+o.textContent);
// 사업장 없는 옛 목록 = 평평하게
w._cvWh=[{ whCd:'WH1', whNm:'제1창고', defaultYn:'Y' }, { whCd:'WH2', whNm:'제2창고', defaultYn:'N' }]; w.eval('_cvWh=window._cvWh; poWhFill()');
T(opts().join('|')==='=정하지 않음|WH1=제1창고|WH2=제2창고' && !e.querySelector('optgroup') && e.value==='', '사업장 없는 목록 = 정하지 않음 + 창고 · 처음 값 비어 있음 : '+opts().join('|'));
// 사업장 있는 목록 = 사업장별 묶음
w._cvWh=[{ whCd:'WH1', whNm:'제1창고', defaultYn:'Y', siteNm:'' }, { whCd:'1A', whNm:'본사 1A', siteNm:'본사', hqYn:'Y' }, { whCd:'1B', whNm:'본사 1B', siteNm:'본사', hqYn:'Y' }, { whCd:'2A', whNm:'어비리 2A', siteNm:'어비리', hqYn:'N' }];
w.eval('_cvWh=window._cvWh; poWhFill()');
T([...e.querySelectorAll('optgroup')].map(g=>g.label+':'+g.children.length).join(',')==='사업장 없음:1,본사:2,어비리:1' && e.options[0].value==='', '사업장별 묶음 : '+[...e.querySelectorAll('optgroup')].map(g=>g.label+':'+g.children.length).join(','));
w.eval("poWhSet('2A','어비리 2A')"); T(e.value==='2A', '저장된 창고로 맞춤');
w.eval('poWhFill()'); T(e.value==='2A', '목록을 다시 채워도 고른 값 유지');
w.eval("poWhSet('3C','장서리 3C')"); T(e.value==='3C' && /장서리 3C \(사용 안 함\)/.test(e.options[e.options.length-1].textContent), '지금은 안 쓰는 창고 = 줄을 덧붙여 값을 지킨다 : '+e.options[e.options.length-1].textContent);
w.eval('poWhFill()'); T(e.value==='3C' && [...e.options].filter(o=>o.value==='3C').length===1 && !/사용 안 함\) \(사용 안 함/.test(e.options[e.options.length-1].textContent), '다시 채워도 그 줄 하나 · 꼬리 글 안 겹침');
w.eval("poWhSet('','')"); T(e.value==='', '새 발주서 = 정하지 않음');
// 매입 전환 창 — 발주서 창고로 시작
d.getElementById('cvWh').innerHTML=w._cvWh.map(x=>'<option value="'+x.whCd+'">'+x.whNm+'</option>').join(''); w.eval("cvWhSet('1B','')"); T(d.getElementById('cvWh').value==='1B', '매입 전환 창고 = 발주서의 입고 창고');
// 소스 확인 — 저장·불러오기·목록 칸 수·인쇄
T(/if\(pw && _cvWhOk\) dto\.whCd=pw\.value\|\|''/.test(src) && /X-Po-Wh/.test(src), '저장 = 창고 목록을 받았을 때만 whCd 를 보냄 · 실패 머리(X-Po-Wh) 읽음');
T(/poWhSet\(m\.whCd\|\|'', m\.whNm\|\|''\)/.test(src) && /function poNew\(\)\{[^\n]*poWhSet\('',''\)/.test(src) && /if\(_cur\.whCd\) cvWhSet\(_cur\.whCd/.test(src), '불러오기·새로·매입 전환에 연결');
{ const hd=src.match(/<table class="lst" data-colrz="poReg-list"><thead><tr>([\s\S]*?)<\/tr><\/thead>/)[1], nTh=(hd.match(/<th/g)||[]).length;
  const row=src.match(/h\+='<tr data-seq="'\+o\.poSeq[^\n]*/)[0], nTd=(row.match(/<td/g)||[]).length + (row.match(/poCvCell\(o\)|dueCell\(o\)/g)||[]).length;
  T(nTh===15 && nTd===15 && /colspan="15" class="empty">발주서가 없습니다/.test(src) && /konetItl\.row\(15,/.test(src) && !/colspan="14" class="empty">(조회 중|발주서가 없습니다|기간을 고르고)/.test(src), '목록 = 머리 15칸 · 줄 15칸 · 빈 줄·품목 줄도 15 : th '+nTh+' / td '+nTd); }
T((prt.match(/입고 장소 : <c:out value="\$\{mst\.whNm\}"\/>/g)||[]).length===2, '인쇄 = 「입고 장소」 두 자리(비고 칸 두 갈래)');
console.log((bad?'✗':'✓')+' sim_poWh : 통과 '+ok+' · 실패 '+bad); process.exit(bad?1:0);
