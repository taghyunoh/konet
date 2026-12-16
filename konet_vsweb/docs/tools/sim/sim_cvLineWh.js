// 발주서 매입전환 — 줄별 입고 창고 시뮬 (2026-12-16 사용자 「발주서 매입전환 창에서도 줄별 창고 나누게 해줘요」)
//   실행 : node docs/tools/sim/sim_cvLineWh.js
const fs=require('fs'), path=require('path');
const R=(p)=>fs.readFileSync(path.join(__dirname,'../../../',p),'utf8').replace(/\r\n/g,'\n');
const jsp=R('src/main/webapp/WEB-INF/jsp/main/mangr/poReg.jsp'), ctl=R('src/main/java/egovframework/konet/user/web/UserController.java');
let ok=0, bad=0; const t=(name,c,info)=>{ if(c) ok++; else { bad++; console.log('✗ '+name+(info!==undefined?' — '+info:'')); } };
const cut=(a,b)=>{ const i=jsp.indexOf(a), j=jsp.indexOf(b,i); if(i<0||j<0) throw new Error('못 찾음 '+a); return jsp.slice(i,j); };
const body=cut('var _cvLwOk=false, _cvLwIdx=-1;','/* ★발주서 «입고 창고»')+'\n'+cut('function cvSet(i,f,v){','function cvClose(){');
const WH=[ { whCd:'1A', whNm:'본사 1A', siteNm:'본사', hqYn:'Y', defaultYn:'Y' }, { whCd:'1B', whNm:'본사 1B', siteNm:'본사', hqYn:'Y' }, { whCd:'2A', whNm:'어비리 2A', siteNm:'어비리', hqYn:'N' }, { whCd:'3A', whNm:'장서리 3A', siteNm:'장서리', hqYn:'N' } ];
function mk(rows, opt){ opt=opt||{};
  const els={}; const el=(id)=>els[id]||(els[id]={ id, value:'', checked:false, innerHTML:'', style:{}, classList:{ _s:{}, add(c){ this._s[c]=1; }, remove(c){ delete this._s[c]; }, contains(c){ return !!this._s[c]; } } });
  const st={ head:opt.head||'1A', renders:0, toasts:[] };
  rows.forEach(r=>{ r.packQty=r.packQty||1; r.box=r.box||0; r.ea=r.ea||0; r.qty=r.box*r.packQty+r.ea; });
  const api=new Function('_cv','_cvWh','cvWhCd','cvWhOf','n','esc','fmtQ','document','cvRender','toast','window','_toast',
    body+'; return { on:cvLwOn, parts:cvLwParts, rest:cvLwRest, td:cvLwTd, open:cvLwOpen, read:cvLwRead, prev:cvLwPrev, apply:cvLwApply, clear:cvLwClear, items:cvLwItems, groups:cvLwGroups, set:cvSet, ok:function(v){ _cvLwOk=v; } };')(
    rows, opt.wh||WH, ()=>st.head, (cd)=>(opt.wh||WH).filter(w=>w.whCd===cd)[0]||null, v=>Number(String(v==null?'':v).replace(/,/g,''))||0, x=>String(x==null?'':x), v=>String(Math.round((Number(v)||0)*100)/100),
    { getElementById:el, querySelector:()=>null }, ()=>{ st.renders++; rows.forEach(r=>{ r.qty=r.box*r.packQty+r.ea; }); }, (m)=>st.toasts.push(m), { _toast:1 }, (m)=>st.toasts.push(m));
  api.ok(opt.ok!==false); return { api, el, st, rows }; }
/* 칸 조건 */
t('DB 에 줄 창고 칸이 없으면 안 쓴다 · 창고 하나면 안 쓴다', mk([], { ok:false }).api.on()===false && mk([], { wh:[WH[0]] }).api.on()===false && mk([]).api.on()===true);
/* 나눔 없음 = 종전과 같은 한 줄 */
{ const r=[ { poDtlSeq:1, prodCd:'A', box:24 }, { poDtlSeq:2, prodCd:'B', box:0 } ]; const m=mk(r);
  const it=m.api.items(); t('나눔이 없으면 종전과 같은 본문(줄마다 한 조각 · whCd 없음 · 0 인 줄 빠짐)', it.length===1 && it[0].poDtlSeq===1 && it[0].boxQty===24 && it[0].qty===24 && !('whCd' in it[0]), JSON.stringify(it));
  t('칸 — 흐린 글자 「본사 1A」 · 수량 0 인 줄은 —', /class="cvlw"/.test(m.api.td(r[0],0)) && />본사 1A</.test(m.api.td(r[0],0)) && /—/.test(m.api.td(r[1],1))); }
/* 일부만 다른 창고로 */
{ const r=[ { poDtlSeq:1, prodCd:'A', prodNm:'찜용기', box:24 } ]; const m=mk(r);
  m.api.open(0); t('창 — 입수 1 · BOX 로 적은 줄은 BOX 칸만 · 처음 고른 창고 = 다른 첫 창고(본사 1B) · 「전체」', m.el('cvLwBoxWrap').style.display==='' && m.el('cvLwEaWrap').style.display==='none' && m.el('cvLwWh').value==='1B' && m.el('cvLwAll').checked===true);
  m.el('cvLwWh').value='2A'; m.el('cvLwPart').checked=true; m.el('cvLwBox').value='10'; m.api.prev();
  t('미리보기 — 어비리 2A 로 10 · 본사 1A 에 14 남김', /어비리 2A/.test(m.el('cvLwPrev').innerHTML) && />10</.test(m.el('cvLwPrev').innerHTML) && />14</.test(m.el('cvLwPrev').innerHTML), m.el('cvLwPrev').innerHTML);
  m.api.apply(); const it=m.api.items();
  t('조각 둘 — 같은 발주 줄 : 14상자(전표 창고) + 10상자(2A)', it.length===2 && it[0].poDtlSeq===1 && it[0].boxQty===14 && !it[0].whCd && it[1].poDtlSeq===1 && it[1].boxQty===10 && it[1].whCd==='2A' && it[0].qty+it[1].qty===24, JSON.stringify(it));
  t('칸 — 「1A → 🏬 어비리 2A 10 · 본사 1A 14」', /1A →/.test(m.api.td(r[0],0)) && /🏬 어비리 2A 10/.test(m.api.td(r[0],0)) && /본사 1A 14/.test(m.api.td(r[0],0)), m.api.td(r[0],0));
  /* 세 번째 창고로 또 */
  m.api.open(0); m.el('cvLwWh').value='3A'; m.el('cvLwPart').checked=true; m.el('cvLwBox').value='20'; m.api.apply();
  t('남은 몫(14)보다 많이 보내면 막는다', m.st.toasts.some(x=>/보낼 수 있는 수량\(14\)보다/.test(x)) && m.api.items().length===2);
  m.api.open(0); m.el('cvLwWh').value='3A'; m.el('cvLwPart').checked=true; m.el('cvLwBox').value='4'; m.api.apply();
  const it3=m.api.items(); t('세 창고 — 10(전표) + 10(2A) + 4(3A)', it3.length===3 && it3[0].boxQty===10 && !it3[0].whCd && it3.filter(x=>x.whCd==='2A')[0].qty===10 && it3.filter(x=>x.whCd==='3A')[0].qty===4, JSON.stringify(it3));
  const g=m.api.groups(it3); t('확인창 묶음 — 전표 창고가 앞 · 창고별 줄·수량', g.length===3 && g[0].cd==='1A' && g[0].head && g[0].q===10 && g[1].q+g[2].q===14, JSON.stringify(g));
  /* 같은 창고를 다시 정하면 바꿔 쓴다 */
  m.api.open(0); m.el('cvLwWh').value='2A'; m.el('cvLwPart').checked=true; m.el('cvLwBox').value='5'; m.api.apply();
  t('같은 창고를 다시 적으면 바꿔 쓴다(2A 10 → 5)', m.api.items().filter(x=>x.whCd==='2A')[0].qty===5 && m.api.items().length===3);
  /* 수량을 줄이면 */
  m.api.set(0,'box',6);
  t('이번 입고 수량을 나눈 것보다 작게 줄이면 나눔을 지우고 알린다', !r[0].wh && m.st.toasts.some(x=>/창고 나눔을 지웠습니다/.test(x)) && m.api.items().length===1 && m.api.items()[0].boxQty===6, JSON.stringify(m.api.items())); }
/* 전체를 다른 창고로 */
{ const r=[ { poDtlSeq:1, prodCd:'A', box:0, ea:12 }, { poDtlSeq:2, prodCd:'B', box:3 } ]; const m=mk(r);
  m.api.open(0); m.el('cvLwWh').value='2A'; m.api.apply();
  let it=m.api.items(); t('전체 → 조각 하나(2A · 12) · 전표 창고 몫 없음', it.filter(x=>x.poDtlSeq===1).length===1 && it[0].whCd==='2A' && it[0].eaQty===12 && it[0].boxQty===0, JSON.stringify(it));
  t('칸 — 「1A → 🏬 어비리 2A 12 (전체)」', /🏬 어비리 2A 12/.test(m.api.td(r[0],0)) && /\(전체\)/.test(m.api.td(r[0],0)));
  m.api.set(0,'ea',20); it=m.api.items(); t('전체로 보낸 줄은 수량을 바꾸면 따라간다(20)', it[0].whCd==='2A' && it[0].qty===20 && r[0].wh && r[0].wh[0].all===true);
  m.api.open(1); m.el('cvLwWh').value='2A'; m.api.apply();
  const g=m.api.groups(m.api.items()); t('모든 줄을 한 창고로 = 묶음 하나(전표 창고 아님) → 확인창이 그 창고를 크게', g.length===1 && g[0].cd==='2A' && !g[0].head && g[0].n===2);
  m.api.open(0); m.el('cvLwWh').value='1A'; m.el('cvLwAll').checked=true; m.el('cvLwPart').checked=false; m.api.apply();
  t('전체 + 위에서 고른 창고 = 나눔 지움', !r[0].wh && !m.api.items()[0].whCd);
  m.api.open(1); m.api.clear(); t('[나눔 지우기]', !r[1].wh);
  m.api.open(0); m.el('cvLwWh').value='1A'; m.el('cvLwPart').checked=true; m.el('cvLwEa').value='3'; m.api.apply();
  t('일부 + 위에서 고른 창고 = 막는다', m.st.toasts.some(x=>/위에서 고른 창고입니다/.test(x))); }
/* 상자·낱개 */
{ const r=[ { poDtlSeq:1, prodCd:'A', packQty:12, box:5, ea:0 } ]; const m=mk(r);
  m.api.open(0); t('입수 12 = BOX·EA 둘 다', m.el('cvLwBoxWrap').style.display==='' && m.el('cvLwEaWrap').style.display==='');
  m.el('cvLwWh').value='2A'; m.el('cvLwPart').checked=true; m.el('cvLwBox').value='0'; m.el('cvLwEa').value='7'; m.api.apply();
  const it=m.api.items(); t('5상자(60) 중 낱개 7 → 전표 창고 4상자+5개(53) · 2A 낱개 7', it[0].boxQty===4 && it[0].eaQty===5 && it[0].qty===53 && it[1].boxQty===0 && it[1].eaQty===7 && it[1].whCd==='2A', JSON.stringify(it)); }
/* 전표 창고를 바꾸면 */
{ const r=[ { poDtlSeq:1, prodCd:'A', box:10, wh:[{ cd:'2A', box:4, ea:0 }] } ]; const m=mk(r);
  m.st.head='2A'; t('위 창고를 2A 로 바꾸면 2A 조각은 «전표 창고 몫»이 된다(나눔 없음)', m.api.parts(r[0]).length===0 && m.api.items().length===1 && !m.api.items()[0].whCd);
  m.st.head='1A'; const off=mk(r, { ok:false }); t('칸을 안 쓰는 DB 면 조각을 안 보낸다', off.api.items().length===1 && !off.api.items()[0].whCd); }
/* 연결 */
t('JSP — 표 맨 끝 「창고」 칸 · 줄에 cvLwTd · 만들 때 조각 · 확인창 창고별', /<th id="cvLwTh"/.test(jsp) && /\(lwOn \? cvLwTd\(r,i\) : ''\)/.test(jsp) && /var items=cvLwItems\(\);/.test(jsp) && /창고가 나뉘어 들어갑니다/.test(jsp) && /이대로 만들기/.test(jsp));
t('JSP — 위 창고를 바꾸면 다시 그림 · DB 칸 확인 · 창', /onchange="cvWhNote\(\); cvLwSync\(\)"/.test(jsp) && /purchaseLineWhOk\.do/.test(jsp) && /id="cvLwPop"/.test(jsp));
t('서버 — 같은 발주 줄을 여러 조각으로 받는다 · 조각마다 줄 창고 · 없는 창고 코드는 400', /Map<Long, java\.util\.List<Map<String,Object>>> want/.test(ctl) && /d\.setWhCd\(partWh\.get\(pi\)\.isEmpty\(\) \? null : partWh\.get\(pi\)\);/.test(ctl) && /for \(int pi = 0; pi < parts\.size\(\); pi\+\+\)/.test(ctl));
t('서버 — 서비스 수량은 첫 조각에만 · 「(일부)」는 발주 줄 기준', /pi == 0 && lineQty >= poQty - 0\.0001/.test(ctl) && /usedLines < items\.size\(\)/.test(ctl));
console.log((bad?'✗':'✓')+' sim_cvLineWh : 통과 '+ok+' · 실패 '+bad); process.exit(bad?1:0);
