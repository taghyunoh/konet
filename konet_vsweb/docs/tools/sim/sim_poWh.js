// 발주서 «입고 창고» (mangr/poReg.jsp #poWh) 시뮬 (2026-12-16 「외부거래처 발주 및 입고를 통해 어디로 입고인지 정해서」)
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_poWh.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const W=path.join(__dirname,'../../../src/main/webapp/');
const src=fs.readFileSync(W+'WEB-INF/jsp/main/mangr/poReg.jsp','utf8').replace(/\r\n/g,'\n');
const prt=fs.readFileSync(W+'WEB-INF/jsp/main/mangr/poPrint.jsp','utf8');
let bad=0, ok=0; const T=(c,m)=>{ if(c){ ok++; } else { bad++; console.log('✗ '+m); } };
const fn=(name)=>{ const i=src.indexOf('function '+name+'('); if(i<0) throw new Error('없음 '+name); let d=0, j=src.indexOf('{',i); for(let k=j;k<src.length;k++){ if(src[k]==='{') d++; else if(src[k]==='}'){ d--; if(!d) return src.slice(i,k+1); } } };
const dom=new JSDOM('<select id="poWh"><option value="">정하지 않음</option></select><select id="cvWh"></select>',{ runScripts:'outside-only' }); const w=dom.window, d=w.document;
w.eval('function esc(s){ return (""+(s==null?"":s)).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;"); }\nvar _cvWh=[], _cvWhOk=false;\n'+fn('poWhFill')+'\n'+fn('poWhColor')+'\n'+fn('poWhSet')+'\n'+fn('cvWhSet'));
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
// ★매입 전환 — 입고 창고를 눈에 띄게 + 만들기 전에 창고 확인 (2026-12-16 「여기 구분되게」 · 「창고가 맞는지 메세지 하고 진행하게」)
{ const dom2=new JSDOM('<span id="cvWhBox"><select id="cvWh"></select><span id="cvWhNote"></span></span><input id="cvDt" value="2026-12-16"><select id="cvPay"><option>외상</option></select><button id="cvGo"></button>',{ runScripts:'outside-only' }); const w2=dom2.window, d2=w2.document;
  w2.eval('function esc(s){ return (""+(s==null?"":s)).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;"); }\nfunction n(v){ var x=Number(v); return isFinite(x)?x:0; }\nfunction fmtQ(v){ return String(Math.round(n(v))); }\nfunction d8(v){ return String(v||""); }\nfunction cvLeft(r){ return 0; }\nfunction cvClose(){}\nvar __toast=""; function toast(m){ __toast=m; }\nvar __posts=[]; function post(u,b){ __posts.push({u:u,b:b}); return new Promise(function(){}); }\nfunction confirmBox(m,f){ window.__plain=m; }\n'
    +'var _cvWh=[{ whCd:"1A", whNm:"본사 1A", defaultYn:"Y", siteNm:"본사", hqYn:"Y" },{ whCd:"2A", whNm:"어비리 2A", siteNm:"어비리", hqYn:"N" }];\nvar _cur={ poSeq:7, poDt:"20261216", poNo:"0001", whCd:"2A", whNm:"어비리 2A" };\nvar _cv=[{ poDtlSeq:1, prodCd:"P1", prodNm:"용기", box:100, ea:0, qty:100, remain:100 }];\n'
    +fn('cvWhCd')+'\n'+fn('cvWhNmTxt')+'\n'+fn('cvWhOf')+'\n'+fn('cvWhNote')+'\n'+fn('cvWhSet')+'\n'
    /* 줄 창고 도우미(2026-12-16 — cvGo 가 조각을 만들 때 쓴다). 이 검사에서는 칸을 안 쓰는 상태(_cvLwOk=false) = 종전과 같은 본문 */
    +src.slice(src.indexOf('var _cvLwOk=false, _cvLwIdx=-1;'), src.indexOf('/* ★발주서 «입고 창고»'))+'\n'+fn('cvGo'));
  d2.getElementById('cvWh').innerHTML='<optgroup label="본사"><option value="1A">본사 1A ★</option></optgroup><optgroup label="어비리"><option value="2A">어비리 2A</option></optgroup>';
  const note=()=>d2.getElementById('cvWhNote').textContent, box=d2.getElementById('cvWhBox');
  w2.eval("cvWhSet('2A',''); cvWhNote()"); T(/발주서에 정한 창고/.test(note()) && box.style.borderColor!=='rgb(192, 57, 43)', '발주서 창고와 같으면 「✔ 발주서에 정한 창고」 : '+note());
  d2.getElementById('cvWh').value='1A'; w2.eval('cvWhNote()'); T(/발주서의 입고 창고\(어비리 2A\)와 다릅니다/.test(note()) && /192, 57, 43|c0392b/i.test(d2.getElementById('cvWh').style.borderColor), '다른 창고를 고르면 빨간 경고(칸 테두리) : '+note()+' / '+d2.getElementById('cvWh').style.borderColor);
  T(w2.eval('cvWhNmTxt()')==='본사 1A', '전표에 적히는 창고 이름에는 ★ 가 안 붙는다 : '+w2.eval('cvWhNmTxt()'));
  let cb=null; w2._confirmBox=(o)=>{ cb=o; };
  w2.eval('cvGo()');
  T(cb && /창고가 맞습니까/.test(cb.msg) && /본사 1A/.test(cb.msg) && /발주서의 입고 창고 : 어비리 2A/.test(cb.msg) && /수량 100/.test(cb.msg) && w2.eval('__posts.length')===0, '만들기 = 먼저 창고 확인창(창고 이름·발주서와 다름·수량) · 아직 전표 안 만듦');
  T(/이 창고로 만들기/.test(cb.okText), '확인 단추에 할 일을 적음 : '+cb.okText);
  cb.onOk(); T(w2.eval('__posts.length')===1 && w2.eval('__posts[0].u')==='/mangr/poToPurchase.do' && w2.eval('__posts[0].b.whCd')==='1A' && w2.eval('__posts[0].b.whNm')==='본사 1A', '확인하면 그 창고로 전표를 만든다 : '+JSON.stringify(w2.eval('__posts[0].b')).slice(0,90));
  w2.eval('__posts=[]; _cur.whCd=""; _cur.whNm=""; _cv[0].qty=150; _cv[0].box=150;'); cb=null; w2.eval('cvGo()');
  T(cb && !/발주서의 입고 창고 :/.test(cb.msg) && /초과 입고/.test(cb.msg) && /기본창고/.test(cb.msg), '발주서에 창고가 없으면 다름 경고 없음 · 초과 입고는 같은 창에 · 기본창고 표시');
  w2.eval('__posts=[]'); cb=null; w2.eval('cvGo()'); T(cb && w2.eval('__posts.length')===0, '확인창에서 취소(아무것도 안 누름) = 전표 안 만듦'); }
// 소스 확인 — 저장·불러오기·목록 칸 수·인쇄
T(/if\(pw && _cvWhOk\) dto\.whCd=pw\.value\|\|''/.test(src) && /X-Po-Wh/.test(src), '저장 = 창고 목록을 받았을 때만 whCd 를 보냄 · 실패 머리(X-Po-Wh) 읽음');
T(/poWhSet\(m\.whCd\|\|'', m\.whNm\|\|''\)/.test(src) && /function poNew\(\)\{[^\n]*poWhSet\('',''\)/.test(src) && /if\(_cur\.whCd\) cvWhSet\(_cur\.whCd/.test(src), '불러오기·새로·매입 전환에 연결');
{ const hd=src.match(/<table class="lst" data-colrz="poReg-list"><thead><tr>([\s\S]*?)<\/tr><\/thead>/)[1], nTh=(hd.match(/<th/g)||[]).length;
  const row=src.match(/h\+='<tr data-seq="'\+o\.poSeq[^\n]*/)[0], nTd=(row.match(/<td/g)||[]).length + (row.match(/poCvCell\(o\)|dueCell\(o\)/g)||[]).length;
  T(nTh===15 && nTd===15 && /colspan="15" class="empty">발주서가 없습니다/.test(src) && /konetItl\.row\(15,/.test(src) && !/colspan="14" class="empty">(조회 중|발주서가 없습니다|기간을 고르고)/.test(src), '목록 = 머리 15칸 · 줄 15칸 · 빈 줄·품목 줄도 15 : th '+nTh+' / td '+nTd); }
T((prt.match(/입고 장소 : <c:out value="\$\{mst\.whNm\}"\/>/g)||[]).length===2, '인쇄 = 「입고 장소」 두 자리(비고 칸 두 갈래)');
console.log((bad?'✗':'✓')+' sim_poWh : 통과 '+ok+' · 실패 '+bad); process.exit(bad?1:0);
