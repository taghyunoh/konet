// 매입등록 — 줄별 입고 창고 시뮬 (2026-12-16 사용자 「본사로 왔는데 몇 개는 지사로 입고(전체이든 일부이든) · 반대일 수도 있고 지사 → 본사」)
//   실행 : node docs/tools/sim/sim_puLineWh.js
const fs=require('fs'), path=require('path');
const jsp=fs.readFileSync(path.join(__dirname,'../../../src/main/webapp/WEB-INF/jsp/main/mangr/purchaseReg.jsp'),'utf8').replace(/\r\n/g,'\n');
const xml=fs.readFileSync(path.join(__dirname,'../../../src/main/resources/egovframework/sqlmap/mapper/User_SQL.xml'),'utf8');
const impl=fs.readFileSync(path.join(__dirname,'../../../src/main/java/egovframework/konet/user/service/impl/UserServiceImpl.java'),'utf8');
let ok=0, bad=0; const t=(name,c,info)=>{ if(c) ok++; else { bad++; console.log('✗ '+name+(info!==undefined?' — '+info:'')); } };
const cut=(a,b)=>{ const i=jsp.indexOf(a), j=jsp.indexOf(b,i); if(i<0||j<0) throw new Error('못 찾음 '+a); return jsp.slice(i,j); };
const body=cut('var _lineWhOk=false, _lwIdx=-1;','function puWhSet(cd, nm){');
const WH=[ { whCd:'1A', whNm:'1A', siteNm:'본사', hqYn:'Y', defaultYn:'Y' }, { whCd:'1B', whNm:'1B', siteNm:'본사', hqYn:'Y' }, { whCd:'2A', whNm:'어비리 2A', siteNm:'어비리', hqYn:'N' } ];
function mk(rows, opt){ opt=opt||{};
  const els={}; const el=(id)=>els[id]||(els[id]={ id, value:'', checked:false, innerHTML:'', style:{}, classList:{ _s:{}, add(c){ this._s[c]=1; }, remove(c){ delete this._s[c]; }, toggle(c,f){ if(f) this._s[c]=1; else delete this._s[c]; } } });
  const st={ head:opt.head||'1A', renders:0, err:null, toasts:[] };
  const calc=(o)=>{ o.qty=Math.round(((Number(o.boxQty)||0)*(Number(o.packQty)||1)+(Number(o.eaQty)||0))*1000)/1000; o.amt=Math.round(o.qty*(Number(o.unitPrice)||0)-(Number(o.dcAmt)||0)); };
  rows.forEach(calc);
  const api=new Function('_rows','_puWh','puWhCd','isRtn','n','esc','fmtQ','QTY_DEC','document','puRender','puCalcRow','swErr','window','_toast','_pShown',
    body+'; return { on:puLwOn, of:puLwOf, lab:puLwLab, cell:puLwCell, groups:puLwGroups, open:puLwOpen, read:puLwRead, prev:puLwPrev, apply:puLwApply, sum:puLwSumRender, split:puLwSplit, ok:function(v){ _lineWhOk=v; } };')(
    rows, opt.wh||WH, ()=>st.head, g=>/반품/.test(g||''), v=>Number(String(v==null?'':v).replace(/,/g,''))||0, x=>String(x==null?'':x), v=>String(Math.round((Number(v)||0)*1000)/1000), !!opt.dec,
    { getElementById:el }, ()=>{ st.renders++; }, calc, (m)=>{ st.err=m; }, { _toast:(m)=>st.toasts.push(m) }, (m)=>st.toasts.push(m), rows.length);
  api.ok(opt.ok!==false);
  return { api, el, st, rows }; }
/* 칸을 쓰는 조건 */
{ const m=mk([], { ok:false }); t('DB 에 칸이 없으면 줄 창고 칸을 안 쓴다', m.api.on()===false); }
{ const m=mk([], { wh:[WH[0]] }); t('창고가 하나뿐이면 안 쓴다', m.api.on()===false); }
{ const m=mk([]); t('칸이 있고 창고가 둘 이상이면 쓴다', m.api.on()===true); }
/* 표시 */
{ const r=[ { prodCd:'A', packQty:10, boxQty:3, eaQty:0, trxGb:'매입' }, { prodCd:'B', packQty:1, boxQty:0, eaQty:5, trxGb:'매입', whCd:'2A' }, { prodCd:'C', packQty:1, eaQty:1, trxGb:'매입', whCd:'1A' }, { prodCd:'', packQty:1 }, { prodCd:'D', packQty:1, eaQty:1, trxGb:'매입', whCd:'ZZ' } ];
  const m=mk(r);
  t('줄 창고 없음 = 전표 창고를 따름(흐린 글자 「본사 1A」)', /class="lwh"/.test(m.api.cell(r[0],0)) && />본사 1A</.test(m.api.cell(r[0],0)), m.api.cell(r[0],0));
  t('지사 창고 줄 = 주황 꼬리표 「어비리 2A」', /class="lwh on"/.test(m.api.cell(r[1],1)) && /어비리 2A/.test(m.api.cell(r[1],1)) && !/어비리 어비리/.test(m.api.cell(r[1],1)), m.api.cell(r[1],1));
  t('전표 창고와 같은 줄 창고·없는 창고 코드 = 없음으로 본다', m.api.of(r[2])==='' && m.api.of(r[4])==='' && /class="lwh"/.test(m.api.cell(r[2],2)));
  t('빈 줄 = 칸 비움', m.api.cell(r[3],3)==='');
  const g=m.api.groups(r); t('창고별 묶음 — 전표 창고가 앞 · 줄·수량', g.length===2 && g[0].cd==='1A' && g[0].head && g[0].n===3 && g[0].q===32 && g[1].cd==='2A' && g[1].n===1 && g[1].q===5, JSON.stringify(g));
  m.api.sum(); t('그리드 밑 한 줄 — 창고가 나뉜 전표', /창고가 나뉜 전표/.test(m.el('puLwSum').innerHTML) && /어비리 2A/.test(m.el('puLwSum').innerHTML) && m.el('puLwSum').style.display==='');
  m.st.head='2A'; t('전표 창고를 2A(지사)로 바꾸면 그 줄은 전표 창고 줄 · 본사 줄이 «다른 창고»가 된다(지사 → 본사)', m.api.of(r[1])==='' && m.api.of(r[2])==='1A' && /class="lwh on hq"/.test(m.api.cell(r[2],2)), m.api.cell(r[2],2)); }
{ const r=[ { prodCd:'A', packQty:1, eaQty:3, trxGb:'매입' } ]; const m=mk(r); m.api.sum(); t('안 나뉜 전표 = 한 줄 숨김', m.el('puLwSum').style.display==='none'); }
/* 전체를 다른 창고로 */
{ const r=[ { prodCd:'A', prodNm:'가', packQty:10, boxQty:3, eaQty:0, unitPrice:100, trxGb:'매입' } ]; const m=mk(r);
  m.api.open(0); t('창을 열면 처음 고른 창고 = 지금 창고가 아닌 첫 창고 · 「전체」', m.el('lwWh').value==='1B' && m.el('lwAll').checked===true && /전표 창고/.test(m.el('lwWh').innerHTML));
  m.el('lwWh').value='2A'; m.api.apply();
  t('전체 → 줄 창고만 바뀌고 줄은 그대로', r.length===1 && r[0].whCd==='2A' && r[0].qty===30 && m.st.renders===1, JSON.stringify(r));
  m.api.open(0); m.el('lwWh').value='1A'; m.api.apply(); t('전표 창고로 되돌리면 줄 창고를 비운다', r[0].whCd===null); }
{ const r=[ { prodCd:'A', packQty:1, eaQty:3, trxGb:'매입' } ]; const m=mk(r); m.api.open(0); m.el('lwWh').value='1A'; m.api.apply();
  t('지금과 같은 창고 = 막고 알린다', /같은 창고/.test(m.st.err||'') && m.st.renders===0); }
/* 일부만 */
{ const r=[ { prodCd:'A', prodNm:'가', packQty:10, boxQty:10, eaQty:0, unitPrice:1000, remark:'비고', poSeq:9, poDtlSeq:91, serviceQty:2, dtlSeq:555, trxGb:'매입' }, { prodCd:'', packQty:1 } ]; const m=mk(r);
  m.api.open(0); m.el('lwWh').value='2A'; m.el('lwPart').checked=true; m.el('lwAll').checked=false; m.el('lwBox').value='3'; m.el('lwEa').value='0';
  m.api.prev(); t('미리보기 — 어비리 2A 로 30 · 본사 1A 에 70 남김', /어비리 2A/.test(m.el('puLwPrev').innerHTML) && />30</.test(m.el('puLwPrev').innerHTML) && />70</.test(m.el('puLwPrev').innerHTML), m.el('puLwPrev').innerHTML);
  m.api.apply();
  t('일부 → 줄이 둘 : 원래 줄 7상자(70)·전표 창고 / 새 줄 3상자(30)·2A', r.length===3 && r[0].boxQty===7 && r[0].qty===70 && !r[0].whCd && r[1].boxQty===3 && r[1].qty===30 && r[1].whCd==='2A', JSON.stringify(r.slice(0,2).map(x=>[x.boxQty,x.eaQty,x.qty,x.whCd])));
  t('새 줄은 원래 줄 바로 아래 · 단가·비고·발주 연결을 물려받고 서비스·줄번호는 안 가져간다', r[1].prodCd==='A' && r[1].unitPrice===1000 && r[1].remark==='비고' && r[1].poSeq===9 && r[1].poDtlSeq===91 && r[1].serviceQty===0 && r[1].dtlSeq===null && r[0].serviceQty===2 && r[2].prodCd==='');
  t('금액 = 줄마다 다시 (70,000 + 30,000 = 원래 100,000)', r[0].amt===70000 && r[1].amt===30000); }
{ /* 상자·낱개가 섞인 줄에서 낱개로만 보내기 — 그대로 못 빼면 남은 합계를 입수로 다시 가른다 */
  const r=[ { prodCd:'A', packQty:12, boxQty:5, eaQty:0, unitPrice:10, trxGb:'매입' } ]; const m=mk(r);
  m.api.open(0); m.el('lwWh').value='2A'; m.el('lwPart').checked=true; m.el('lwBox').value='0'; m.el('lwEa').value='7'; m.api.apply();
  t('5상자(60) 중 낱개 7 → 남는 쪽 4상자 + 5개(53) · 보낸 쪽 7', r[0].boxQty===4 && r[0].eaQty===5 && r[0].qty===53 && r[1].boxQty===0 && r[1].eaQty===7 && r[1].qty===7, JSON.stringify(r.map(x=>[x.boxQty,x.eaQty,x.qty]))); }
{ const r=[ { prodCd:'A', packQty:1, boxQty:0, eaQty:10, unitPrice:10, trxGb:'매입' } ]; const m=mk(r);
  m.api.open(0); t('입수 1 · EA 로 적은 줄은 BOX 칸을 숨긴다', m.el('lwBoxWrap').style.display==='none' && m.el('lwEaWrap').style.display==='');
  m.el('lwWh').value='2A'; m.el('lwPart').checked=true; m.el('lwEa').value='0'; m.api.apply(); t('일부인데 수량 0 = 막는다', /수량/.test(m.st.err||'') && r.length===1);
  m.st.err=null; m.el('lwEa').value='11'; m.api.apply(); t('줄 수량보다 많이 = 막는다', /많습니다/.test(m.st.err||'') && r.length===1);
  m.st.err=null; m.el('lwEa').value='10'; m.api.apply(); t('일부에 전부를 적으면 «전체»로 처리(줄 안 나눔)', !m.st.err && r.length===1 && r[0].whCd==='2A'); }
{ /* 입수 1 인데 BOX 칸에 적은 줄 (2026-12-16 사용자 「BOX 수량은 상관 없나요」) — 나눈 줄도 BOX 로 */
  const r=[ { prodCd:'A', packQty:1, boxQty:30, eaQty:0, unitPrice:38000, trxGb:'매입' } ]; const m=mk(r);
  m.api.open(0); t('입수 1 · BOX 로 적은 줄 = BOX 칸만 보인다(EA 숨김) · 처음 값 30', m.el('lwBoxWrap').style.display==='' && m.el('lwEaWrap').style.display==='none' && m.el('lwBox').value==='30' && m.el('lwEa').value==='0');
  m.el('lwWh').value='1B'; m.el('lwPart').checked=true; m.el('lwBox').value='10'; m.api.apply();
  t('30상자 중 10상자 → 20상자(전표 창고) + 10상자(1B) — EA 로 안 바뀐다', r.length===2 && r[0].boxQty===20 && r[0].eaQty===0 && r[1].boxQty===10 && r[1].eaQty===0 && r[1].whCd==='1B' && r[0].qty===20 && r[1].qty===10, JSON.stringify(r.map(x=>[x.boxQty,x.eaQty,x.qty,x.whCd])));
  t('BOX 합계가 나누기 전과 같다(30)', r[0].boxQty+r[1].boxQty===30); }
{ const r=[ { prodCd:'A', packQty:1, boxQty:3, eaQty:2, unitPrice:10, trxGb:'매입' } ]; const m=mk(r); m.api.open(0);
  t('입수 1 · BOX·EA 둘 다 적힌 줄 = 둘 다 보인다', m.el('lwBoxWrap').style.display==='' && m.el('lwEaWrap').style.display===''); }
{ /* 손으로 넣은 DC 는 수량 비율로 */
  const r=[ { prodCd:'A', packQty:1, eaQty:10, unitPrice:100, dcAmt:100, _dcAuto:false, trxGb:'매입' } ]; const m=mk(r);
  m.api.open(0); m.el('lwWh').value='2A'; m.el('lwPart').checked=true; m.el('lwEa').value='3'; m.api.apply();
  t('손으로 넣은 DC 100 → 보낸 쪽 30 · 남는 쪽 70 (합 그대로)', r[1].dcAmt===30 && r[0].dcAmt===70 && r[0].amt+r[1].amt===900, JSON.stringify(r.map(x=>[x.qty,x.dcAmt,x.amt]))); }
{ /* 이미 지사로 가는 줄의 일부를 본사로 (반대 방향) + 반품 줄 */
  const r=[ { prodCd:'A', packQty:1, eaQty:10, unitPrice:10, trxGb:'매입', whCd:'2A' }, { prodCd:'B', packQty:1, eaQty:4, unitPrice:10, trxGb:'반품' } ]; const m=mk(r);
  m.api.open(0); t('지사 줄을 열면 처음 고른 창고 = 본사(전표 창고)', m.el('lwWh').value==='1A');
  m.el('lwPart').checked=true; m.el('lwEa').value='4'; m.api.apply();
  t('지사 줄 10 중 4 를 전표 창고로 → 원래 줄 6·2A / 새 줄 4·창고 비움', r[0].qty===6 && r[0].whCd==='2A' && r[1].qty===4 && r[1].whCd===null, JSON.stringify(r.map(x=>[x.qty,x.whCd])));
  m.api.open(2); m.el('lwWh').value='2A'; m.el('lwAll').checked=true; m.el('lwPart').checked=false; m.api.apply();
  const g=m.api.groups(r); t('반품 줄도 창고를 정한다 — 묶음 수량은 반품을 빼서(2A : 6 − 4 = 2)', r[2].whCd==='2A' && g.filter(x=>x.cd==='2A')[0].q===2 && g.filter(x=>x.cd==='1A')[0].q===4, JSON.stringify(g)); }
/* 원래 몇 개였는지 (2026-12-16 사용자 「원래 몇개 이었는지 보여줘」) */
{ const r=[ { prodCd:'A', prodNm:'자두베이스', packQty:1, eaQty:2, unitPrice:15600, trxGb:'매입' }, { prodCd:'A', prodNm:'자두베이스', packQty:1, eaQty:10, unitPrice:15600, trxGb:'매입', whCd:'1B' },
            { prodCd:'B', prodNm:'나', packQty:1, eaQty:5, unitPrice:10, trxGb:'매입', whCd:'2A' }, { prodCd:'C', packQty:1, eaQty:1, unitPrice:10, trxGb:'매입' }, { prodCd:'C', packQty:1, eaQty:1, unitPrice:10, trxGb:'매입' }, { prodCd:'', packQty:1 } ];
  const m=mk(r); const sp=m.api.split(r);
  t('나뉜 두 줄(2 + 10) — 둘 다 «원래 12» · 말풍선에 창고별 수량', sp.byIdx[0] && sp.byIdx[0].total===12 && sp.byIdx[1].total===12 && /나누기 전 12 = 본사 1A 2 \+ 본사 1B 10/.test(sp.byIdx[0].tip), JSON.stringify(sp.byIdx));
  t('창고가 같은 두 줄 · 빈 줄 = 표시 없음', !sp.byIdx[3] && !sp.byIdx[4] && !sp.byIdx[5] && sp.groups.length===1);
  t('통째로 다른 창고로 간 줄 = 「전체」 + 어디서 → 어디로 (2026-12-16 「전부 이동하면 근거가 없네요」)', sp.byIdx[2] && sp.byIdx[2].full===true && sp.byIdx[2].total===5 && /전표 창고 본사 1A → 어비리 2A/.test(sp.byIdx[2].tip) && sp.full.length===1 && sp.full[0].from==='본사 1A' && sp.full[0].to==='어비리 2A' && sp.full[0].q===5, JSON.stringify(sp.full));
  t('창고 칸 — 「🏬 어비리 2A로 입고」(화살표 없음 · 전표 창고는 title)', !/lwfrom|→/.test(m.api.cell(r[2],2).replace(/title="[^"]*"/g,'')) && /🏬 어비리 2A로 입고/.test(m.api.cell(r[2],2)) && /전표 창고\(본사 1A\) 대신/.test(m.api.cell(r[2],2)) && !/lwfrom/.test(m.api.cell(r[0],0)), m.api.cell(r[2],2));
  m.api.sum(); t('그리드 밑 줄 — 「다른 창고로 바로 입고(창고 이동 아님) : 나 5 → 어비리 2A (전표 창고 본사 1A 대신)」', /다른 창고로 바로 입고\(창고 이동 아님\)/.test(m.el('puLwSum').innerHTML) && /나 <b>5<\/b> → 어비리 2A <span[^>]*>\(전표 창고 본사 1A 대신\)/.test(m.el('puLwSum').innerHTML), m.el('puLwSum').innerHTML);
  t('JSP — 합계수량 칸 「전체」', /lwSp\[i\]\.full \? '전체'/.test(jsp));
  m.api.sum(); t('그리드 밑 줄 — 「나누기 전 수량 : 자두베이스 12 = 본사 1A 2 + 본사 1B 10」', /나누기 전 수량/.test(m.el('puLwSum').innerHTML) && /자두베이스 <b>12<\/b> = 본사 1A 2 \+ 본사 1B 10/.test(m.el('puLwSum').innerHTML), m.el('puLwSum').innerHTML);
  const r3=[ { prodCd:'A', packQty:1, eaQty:4, unitPrice:1, trxGb:'매입' }, { prodCd:'A', packQty:1, eaQty:3, unitPrice:1, trxGb:'매입', whCd:'2A' }, { prodCd:'A', packQty:1, eaQty:2, unitPrice:1, trxGb:'매입', whCd:'2A' } ];
  const s3=mk(r3).api.split(r3); t('세 줄로 나뉜 것 — 원래 9 · 같은 창고는 모아서(본사 1A 4 + 어비리 2A 5)', s3.byIdx[2].total===9 && s3.groups[0].parts.length===2 && s3.groups[0].parts[1].q===5 && s3.groups[0].parts[0].lab==='본사 1A', JSON.stringify(s3.groups));
  t('JSP — 합계수량 칸에 「12 중」', /lwSp && lwSp\[i\] \? '<span class="lworg"/.test(jsp) && /var lwSp = lwOn \? puLwSplit\(_rows\)\.byIdx : null;/.test(jsp)); }
/* 저장 확인창 — 전부 한 창고로 보낸 전표 (2026-12-16 사용자 그림 「맞나요」 : 12개 전부 어비리 2A 인데 확인창이 「본사 1A」를 물었다) */
{ const gbody=cut('var _lineWhOk=false, _lwIdx=-1;','function puLwCell(o,i){')+cut('function puLwGroups(items){','function puLwSplit(rows){')+cut('function puWhGuard(items){','function puSave(){');
  const run=(items, head, cur)=>{ let got=null; const g=new Function('_puWh','_cur','puWhCd','puWhNmTxt','isRtn','n','esc','fmtQ','document','window','_confirmBox', gbody+'; _lineWhOk=true; return puWhGuard;')(
      WH, cur||null, ()=>head, ()=>(WH.filter(x=>x.whCd===head)[0]||{}).whNm||'', g2=>/반품/.test(g2||''), v=>Number(v)||0, x=>String(x==null?'':x), v=>String(Math.round(v)), { getElementById:()=>({ value:'2026-12-15' }) }, { _confirmBox:1 }, (o)=>{ got=o; });
    g(items); return got; };
  const all2A=run([ { prodCd:'A', qty:12, trxGb:'매입', whCd:'2A' } ], '1A');
  t('확인창 — 전부 어비리 2A 로 보낸 전표 = 큰 글씨가 「어비리 2A」 · 「전표 창고는 1A 인데 모든 줄(1줄 · 수량 12)을 어비리 2A 로」', /🏬 어비리 2A<\/div>/.test(all2A.msg) && /전표 창고는 1A 인데/.test(all2A.msg) && /모든 줄\(1줄 · 수량 12\)을 어비리 2A 로 보냅니다/.test(all2A.msg) && !/🏬 1A<\/div>/.test(all2A.msg), all2A.msg.replace(/<[^>]+>/g,' '));
  t('확인창 — 그때 묻는 말 = 창고가 맞습니까 · 단추 = 이 창고로 저장', /창고가 맞습니까\?/.test(all2A.msg) && all2A.okText==='이 창고로 저장');
  const none=run([ { prodCd:'A', qty:12, trxGb:'매입' } ], '1A');
  t('확인창 — 줄 창고가 없으면 종전대로 전표 창고', /🏬 1A<\/div>/.test(none.msg) && !/인데/.test(none.msg));
  const two=run([ { prodCd:'A', qty:2, trxGb:'매입', whCd:'2A' }, { prodCd:'B', qty:3, trxGb:'매입', whCd:'1B' } ], '1A');
  t('확인창 — 두 창고로 다 보내 전표 창고 몫이 없으면 「전표 창고(1A)로 들어가는 줄은 없습니다」 + 창고별', /전표 창고\(1A\)로 들어가는 줄은 없습니다/.test(two.msg) && /창고가 나뉘어 들어갑니다/.test(two.msg) && two.okText==='이대로 저장', two.msg.replace(/<[^>]+>/g,' '));
  const mix=run([ { prodCd:'A', qty:2, trxGb:'매입' }, { prodCd:'A', qty:10, trxGb:'매입', whCd:'1B' } ], '1A');
  t('확인창 — 일부만 보낸 전표는 종전대로 창고별(전표 창고 몫 있음)', /창고가 나뉘어 들어갑니다/.test(mix.msg) && !/들어가는 줄은 없습니다/.test(mix.msg) && !/인데/.test(mix.msg)); }
{ const r=[ { prodCd:'A', prodNm:'가', packQty:1, eaQty:12, unitPrice:1, trxGb:'매입', whCd:'2A' } ]; const m=mk(r); m.api.sum();
  t('그리드 밑 띠 — 전부 한 창고로 보낸 전표에도 뜬다(「전표 창고(본사 1A)가 아닌 창고로 들어가는 전표」)', m.el('puLwSum').style.display==='' && /전표 창고\(본사 1A\)가 아닌 창고로 들어가는 전표/.test(m.el('puLwSum').innerHTML) && /다른 창고로 바로 입고/.test(m.el('puLwSum').innerHTML), m.el('puLwSum').innerHTML); }
/* 거래명세서 — 창고 때문에 나뉜 줄은 한 줄로 (2026-12-16 사용자 「거래명세서 표는 합쳐서 나와야 함」) */
{ const mbody=cut('var _lineWhOk=false, _lwIdx=-1;','function puLwCell(o,i){')+cut('function puPrtMerge(rows){','function puPrtCalc(rows){');
  const mkM=(on,head)=>new Function('_puWh','puWhCd','n', mbody+'; _lineWhOk='+on+'; return puPrtMerge;')(WH, ()=>head||'1A', v=>Number(v)||0);
  const L=(x)=>Object.assign({ prodCd:'A', trxGb:'매입', unitPrice:100, packQty:1, boxQty:0, eaQty:0, qty:0, amt:0, dcAmt:0, supplyAmt:0, vatAmt:0, totAmt:0, serviceQty:0, remark:'', eventYn:'N', spec:'' }, x);
  const rows=[ L({ eaQty:14, qty:14, amt:1400, supplyAmt:1400, vatAmt:140, totAmt:1540, serviceQty:2 }), L({ eaQty:10, qty:10, amt:1000, supplyAmt:1000, vatAmt:100, totAmt:1100, whCd:'2A' }),
               L({ prodCd:'B', eaQty:30, qty:30, amt:3000, supplyAmt:3000, vatAmt:300, totAmt:3300, whCd:'3A' }), L({ prodCd:'C', eaQty:1, qty:1, amt:100, totAmt:110 }) ];
  const snap=JSON.stringify(rows), out=mkM(true)(rows);
  t('명세서 — 나뉜 두 줄(14·본사 / 10·어비리)이 한 줄 24 로, 첫 줄 자리에', out.length===3 && out[0].prodCd==='A' && out[0].qty===24 && out[0].eaQty===24 && out[1].prodCd==='B' && out[2].prodCd==='C', JSON.stringify(out.map(x=>[x.prodCd,x.qty])));
  t('명세서 — 금액은 더한 값(다시 계산 안 함) · 서비스도 · 줄 창고는 지움', out[0].amt===2400 && out[0].supplyAmt===2400 && out[0].vatAmt===240 && out[0].totAmt===2640 && out[0].serviceQty===2 && out[0].whCd===null);
  t('명세서 — 합계는 합치기 전과 같다 · 화면 줄은 안 건드린다', out.reduce((a,x)=>a+x.totAmt,0)===rows.reduce((a,x)=>a+x.totAmt,0) && JSON.stringify(rows)===snap);
  t('명세서 — 통째로 다른 창고로 간 줄(B)은 그대로 한 줄', out[1].qty===30 && out[1].whCd==='3A');
  const same=[ L({ eaQty:5, qty:5, totAmt:550 }), L({ eaQty:7, qty:7, totAmt:770 }) ];
  t('명세서 — 창고가 같은 두 줄(일부러 두 줄)은 안 합친다', mkM(true)(same).length===2);
  t('명세서 — 줄 창고 칸을 안 쓰면 그대로', mkM(false)(rows).length===4);
  const diff=[ L({ eaQty:5, qty:5 }), L({ eaQty:7, qty:7, whCd:'2A', unitPrice:90 }), L({ eaQty:1, qty:1, whCd:'2A', trxGb:'반품' }), L({ eaQty:2, qty:2, whCd:'2A', remark:'파손' }) ];
  t('명세서 — 단가·거래구분·비고가 다르면 안 합친다', mkM(true)(diff).length===4);
  const three=[ L({ eaQty:4, qty:4, totAmt:4 }), L({ prodCd:'Z', eaQty:1, qty:1 }), L({ eaQty:3, qty:3, totAmt:3, whCd:'2A' }), L({ eaQty:2, qty:2, totAmt:2, whCd:'2A' }) ];
  const o3=mkM(true)(three); t('명세서 — 떨어져 있는 세 줄도 한 줄(9) · 사이 줄 차례 그대로', o3.length===2 && o3[0].qty===9 && o3[0].totAmt===9 && o3[1].prodCd==='Z', JSON.stringify(o3.map(x=>[x.prodCd,x.qty])));
  const box=[ L({ packQty:12, boxQty:4, eaQty:5, qty:53 }), L({ packQty:12, boxQty:0, eaQty:7, qty:7, whCd:'2A' }) ];
  const ob=mkM(true)(box); t('명세서 — 낱개가 입수를 넘으면 상자로 올린다(4상자 5개 + 7개 → 5상자 0개 · 60)', ob.length===1 && ob[0].boxQty===5 && ob[0].eaQty===0 && ob[0].qty===60, JSON.stringify(ob.map(x=>[x.boxQty,x.eaQty,x.qty])));
  t('명세서 — 전표 창고가 지사(2A)여도 같다(지사 → 본사 나눔)', mkM(true,'2A')([ L({ eaQty:6, qty:6 }), L({ eaQty:4, qty:4, whCd:'1A' }) ]).length===1);
  t('JSP — 찍을 줄은 합친 줄', /return puPrtMerge\(_rows\.filter/.test(jsp)); }
/* 거래내역서 엑셀(trx-stmt.js) — 매입은 같은 전표의 같은 상품·단가 줄을 한 줄로 (2026-12-16 「두 개 다 적용한 거죠」) */
{ const src=fs.readFileSync(path.join(__dirname,'../../../src/main/webapp/asset/js/trx-stmt.js'),'utf8');
  const win={}; new Function('window','document', src)(win, { getElementById:()=>null });
  const rowsOf=win.konetTrxStmt_rowsOf;
  const R=(x)=>Object.assign({ gb:'P', seq:748, dt:'20261215', docNo:'0002', prodCd:'A', prodNm:'가', spec:'', trxGb:'매입', unitPrice:100, qty:0, supplyAmt:0, vatAmt:0, totAmt:0 }, x);
  const list=[ R({ rowNo:1, qty:14, supplyAmt:1400, vatAmt:140, totAmt:1540 }), R({ rowNo:2, qty:10, supplyAmt:1000, vatAmt:100, totAmt:1100 }), R({ rowNo:3, prodCd:'B', prodNm:'나', qty:30, supplyAmt:3000, vatAmt:300, totAmt:3300 }),
               R({ rowNo:1, seq:750, dt:'20261217', docNo:'0001', qty:5, supplyAmt:500, vatAmt:50, totAmt:550 }) ];
  const p=rowsOf(list,'P'), ln=p.rows.filter(x=>x.k==='line'), tot=p.rows.filter(x=>x.k==='tot')[0];
  t('거래내역서(매입) — 같은 전표의 나뉜 두 줄이 한 줄(24) · 다른 전표의 같은 상품은 따로', ln.length===3 && ln[0].c[4]===24 && ln[0].c[6]===2400 && ln[0].c[8]===2640 && ln[1].c[4]===30 && ln[2].c[4]===5, JSON.stringify(ln.map(x=>x.c[4])));
  t('거래내역서(매입) — 합계는 그대로 · 줄 수는 합친 뒤', tot.c[8]===6490 && p.tot===6490 && p.lines===3);
  const sdup=rowsOf(list.map(x=>Object.assign({},x,{gb:'S'})),'S'); t('거래내역서(판매) — 손대지 않는다(4줄 그대로)', sdup.rows.filter(x=>x.k==='line').length===4 && sdup.tot===6490);
  const diff=rowsOf([ R({ rowNo:1, qty:1, totAmt:110 }), R({ rowNo:2, qty:1, totAmt:99, unitPrice:90 }), R({ rowNo:3, qty:-1, totAmt:-110, trxGb:'반품' }) ],'P');
  t('거래내역서(매입) — 단가·거래구분이 다르면 안 합친다', diff.rows.filter(x=>x.k==='line').length===3);
  t('원본 줄은 안 바뀐다', list[0].qty===14); }
/* 연결 */
t('JSP — 맨 끝 「창고」 칸 · 두 표 colgroup 19칸 · 합계 표 칸', (jsp.match(/<col style="width:136px"><\/colgroup>/g)||[]).length===2 && /<th id="puLwTh"/.test(jsp) && /<td id="tLw"><\/td>/.test(jsp) && /lwOn \? '<td style="padding:1px 3px">'\+puLwCell\(o,i\)/.test(jsp));
t('JSP — 전표 창고를 바꾸면 줄 표시도 다시 · 처음에 DB 칸 확인 · 저장 확인창 창고별', /onchange="puWhMark\(\); puLwSync\(\)"/.test(jsp) && /purchaseLineWhOk\.do/.test(jsp) && /창고가 나뉘어 들어갑니다/.test(jsp) && /창고별 수량이 맞습니까/.test(jsp));
t('JSP — 처음 숨김은 칸 폭 조절이 묶인 뒤', jsp.indexOf('(function(){ puLwColApply(); })();') > jsp.indexOf('(function puFldApply(){'));
t('매퍼 — 줄 창고는 따로 읽고 따로 쓴다(명세 조회·넣기에는 안 섞음)', /id="selectPurchaseDtlWh"/.test(xml) && /id="updatePurchaseDtlWh"/.test(xml) && !/d\.WH_CD[^\n]*\n[^<]*id="insertPurchaseDtl"/.test(xml) && !/PO_DTL_SEQ, WH_CD/.test(xml));
t('서비스 — 칸이 없으면 줄 창고 무시 · 전표 창고와 같으면 비움 · 원장은 줄 창고 → 전표 창고 · 되살리기도', /boolean lineWhOk = purchLineWhCol;/.test(impl) && /if \(lineWh\.equals\(headWh\)\) lineWh = "";/.test(impl) && /led\.setWhCd\(lineWh\.isEmpty\(\) \? dto\.getWhCd\(\) : lineWh\);/.test(impl) && /fillPurchLineWh\(rsItems, purchSeq\);/.test(impl));
console.log((bad?'✗':'✓')+' sim_puLineWh : 통과 '+ok+' · 실패 '+bad); process.exit(bad?1:0);
