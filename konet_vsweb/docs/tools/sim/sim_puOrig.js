// 매입등록 📄 원본보기 시뮬 (2026-12-17 사용자 「창고 이동하다보면 원 매입전표 보기가 복잡함 — 원본보기 기능 추가」)
//   실행 : node docs/tools/sim/sim_puOrig.js
const fs=require('fs'), path=require('path');
const jsp=fs.readFileSync(path.join(__dirname,'../../../src/main/webapp/WEB-INF/jsp/main/mangr/purchaseReg.jsp'),'utf8').replace(/\r\n/g,'\n');
let ok=0, bad=0; const t=(name,c,info)=>{ if(c) ok++; else { bad++; console.log('✗ '+name+(info!==undefined?' — '+info:'')); } };
const cut=(a,b)=>{ const i=jsp.indexOf(a), j=jsp.indexOf(b,i); if(i<0||j<0) throw new Error('못 찾음 '+a); return jsp.slice(i,j); };
const body=cut('function puOrigRows(){','function puOrigPrint(){')+cut('function puPrtCalc(rows){','function puPrtData(){');
const LAB={ '1A':'본사 1A', '2A':'어비리 2A', '3A':'장서리 3A' };
function mk(rows, remark){
  const els={}; const el=(id)=>els[id]||(els[id]={ id, value:'', textContent:'', innerHTML:'', classList:{ _s:{}, add(c){ this._s[c]=1; }, remove(c){ delete this._s[c]; } } });
  el('puDt').value='2026-12-17'; el('puNo').value='0002'; el('puVenNm').value='대영전산'; el('puMgrNm').value='설재우'; el('puRemark').value=remark||'';
  const st={ alert:null }; let A=null; const api0=()=>A;
  const api=new Function('_rows','puWhCd','n','puLwLab','isRtn','esc','fmt','fmtQ','fmtP','document','_alertBox','puWhNmTxt','window','puLwSumRender','puCalc','puRender',
    body+'; return { rows:puOrigRows, table:puOrigTable, toggle:puOrigToggle, grid:puOrigGridRender, on:function(){ return _origOn; }, calc:puPrtCalc };')(
    rows, ()=>'1A', v=>Number(String(v==null?'':v).replace(/,/g,''))||0, c=>LAB[c]||c, g=>/반품/.test(g||''),
    x=>String(x==null?'':x).replace(/</g,'&lt;'), v=>Math.round(Number(v)||0).toLocaleString(), v=>String(Math.round((Number(v)||0)*1000)/1000), v=>String(Math.round(Number(v)||0)),
    { getElementById:el }, (m)=>{ st.alert=m; }, ()=>'본사 1A', {}, ()=>{ st.sum=(st.sum||0)+1; }, ()=>{ st.calc=(st.calc||0)+1; }, ()=>{ st.render=(st.render||0)+1; api0().grid(); });
  A=api; return { api, el, st }; }
const L=(cd,nm,box,ea,pk,up,wh,extra)=>Object.assign({ prodCd:cd, prodNm:nm, spec:'', trxGb:'매입', packQty:pk, boxQty:box, eaQty:ea, qty:box*pk+ea, unitPrice:up, amt:(box*pk+ea)*up, dcAmt:0, supplyAmt:(box*pk+ea)*up, vatAmt:Math.round((box*pk+ea)*up/10), totAmt:Math.round((box*pk+ea)*up*1.1), serviceQty:0, whCd:wh||'' }, extra||{});
/* A 40 를 본사 1A 30 · 어비리 2A 10 으로 나눔 / B 10 통째로 장서리 / C 25 그대로 / 빈 줄 */
const rows=[ L('A','먹는법스티커',3,0,10,19800,'1A'), L('B','원형스티커',0,10,1,15400,'3A'), L('C','노루지',0,25,1,48000,''), L('A','먹는법스티커',0,10,10,19800,'2A'), { prodCd:'' } ];
{ const m=mk(rows,'발주서 전환'), R=m.api.rows();
  t('원본 = 3품목(나뉜 A 를 한 줄로 · 빈 줄 뺌)', R.length===3, R.length);
  const a=R[0]; t('A 합침 = 수량 40 · 상자 4(3상자+10개 → 입수 10 이라 올림) · 금액 792,000', a.qty===40 && a.boxQty===4 && a.eaQty===0 && a.amt===792000, JSON.stringify([a.qty,a.boxQty,a.eaQty,a.amt]));
  t('A 창고 = 본사 1A 30 → 어비리 2A 10 (전표 창고 앞) · 2줄 합침', a._lines===2 && a._parts.map(p=>p.lab+' '+p.q).join('|')==='본사 1A 30|어비리 2A 10' && a._parts[0].head, JSON.stringify(a._parts));
  t('B = 통째로 장서리 3A 10 (전표 창고 아님)', R[1]._lines===1 && R[1]._parts.length===1 && R[1]._parts[0].lab==='장서리 3A' && !R[1]._parts[0].head);
  t('C = 창고 비면 전표 창고(본사 1A)', R[2]._parts[0].lab==='본사 1A' && R[2]._parts[0].head);
  t('화면 줄은 안 바뀜(_rows 그대로 5줄 · A 첫 줄 수량 30)', rows.length===5 && rows[0].qty===30);
  const T=m.api.calc(R); t('합계 = 수량 75 · 매입금액 = 줄 합(1원도 안 어긋남)', T.qty===75 && T.tot===rows.filter(o=>o.prodCd).reduce((s,o)=>s+o.totAmt,0), JSON.stringify(T));
  m.el('puOrigCk').checked=false; m.api.toggle(true); const html=m.el('puBody').innerHTML;
  t('체크 = 위 표가 합친 보기 · 체크칸도 켜짐', m.api.on() && m.el('puOrigCk').checked && /class="orignote"/.test(html) && (html.match(/class="orig/g)||[]).length===4, (html.match(/class="orig/g)||[]).length);
  t('안내 줄 = 화면 4줄 → 3품목 · 나뉜 1품목 · 끄기·인쇄', /화면 4줄 → <b>3품목<\/b>/.test(html) && /나뉜 1품목/.test(html) && /puOrigToggle\(false\)/.test(html) && /puOrigPrint\(\)/.test(html));
  t('19칸 · A 줄 = 「2줄 합침」 · 창고 「본사 1A 30 · 어비리 2A 10」(다른 창고 주황) · 입력칸 없음', (html.split('<tr class="orig">')[1].match(/<td/g)||[]).length===19 && /2줄 합침/.test(html) && /본사 1A 30<\/span> · <span style="white-space:nowrap;color:#8a5a00;font-weight:700">어비리 2A 10/.test(html) && !/<input/.test(html));
  t('합계 줄 다시 셈(puCalc) · 창고 요약(puLwSumRender)', m.st.calc>=1 && m.st.sum>=1);
  m.api.toggle(false); t('끄기 = 편집 표(puRender 가 합친 보기로 안 감)', !m.api.on() && !m.el('puOrigCk').checked); }
/* 같은 창고 두 줄(일부러 두 줄)도 원본에서는 한 품목 — 「몇 줄 합침」으로 보인다 */
{ const m=mk([ L('X','상자',0,5,1,100,''), L('X','상자',0,7,1,100,'') ]), R=m.api.rows();
  t('같은 창고 두 줄 = 한 품목 12 · 창고 하나 · 2줄 합침', R.length===1 && R[0].qty===12 && R[0]._parts.length===1 && R[0]._lines===2); }
/* 단가가 다르면 따로 */
{ const m=mk([ L('X','상자',0,5,1,100,''), L('X','상자',0,7,1,120,'2A') ]); t('단가가 다르면 따로 두 품목', m.api.rows().length===2); }
/* 반품 줄은 합계에서 뺀다 · 빨강 */
{ const m=mk([ L('A','스티커',0,10,1,100,''), L('A','스티커',0,2,1,100,'',{ trxGb:'반품' }) ]), R=m.api.rows();
  t('반품은 거래구분이 달라 따로 · 합계 = 10 − 2', R.length===2 && m.api.calc(R).qty===8 && /color:#c0392b/.test(m.api.table(R))); }
/* 빈 전표(신규) — 체크해도 저절로 풀리고 편집 표로 */
{ const m=mk([ { prodCd:'' } ]); const r=m.api.grid(); t('상품 없으면 합친 보기 안 함(false) · 체크 풀림', r===false && !m.api.on() && !m.el('puOrigCk').checked); }
/* 화면 연결 */
t('JSP — 품명 머리 앞에 「원본보기」 체크(사용자 「품명앞으로」)', /<th><label class="pu-origck"[^>]*><input type="checkbox" id="puOrigCk" onchange="puOrigToggle\(this.checked\)">원본보기<\/label> 품명\(단가이력조회\)<\/th>/.test(jsp) && /<th>\[입수량\]규격<\/th>/.test(jsp));
t('JSP — puRender 첫머리에서 원본보기로 넘어감 · 신규 전표는 풀기 · 따로 뜨는 창·아래 단추는 걷음', /function puRender\(\)\{\n  if \(_origOn && puOrigGridRender\(\)\) return;/.test(jsp) && /function puNew\(\)\{\n  _origOn=false;/.test(jsp) && !/puOrigPop|puOrigOpen/.test(jsp));
/* ── 목록 원본보기 (같은 날 「하단도 원본보기」) — 품목 줄 합치기 ── */
{ const mb=cut('function puItlMerge(items){','function puItlOrigToggle(){');
  const merge=new Function('n', mb+'; return puItlMerge;')(v=>Number(v)||0);
  const it=[ { prodCd:'A', prodNm:'스티커', spec:'', trxGb:'매입', qty:30, unitPrice:100, supplyAmt:3000, vatAmt:300, totAmt:3300 }, { prodCd:'B', trxGb:'매입', qty:5, unitPrice:50, totAmt:275 },
    { prodCd:'A', prodNm:'스티커', spec:'', trxGb:'매입', qty:10, unitPrice:100, supplyAmt:1000, vatAmt:100, totAmt:1100 }, { prodCd:'A', trxGb:'반품', qty:-2, unitPrice:100, totAmt:-220 } ];
  const M=merge(it);
  t('목록 합치기 = A 매입 40(2줄) · B · A 반품 따로 = 3줄', M.length===3 && M[0].qty===40 && M[0].totAmt===4400 && M[0]._n===2 && M[2].trxGb==='반품' && M[2]._n===1, JSON.stringify(M.map(x=>[x.prodCd,x.qty,x._n])));
  t('원래 줄은 안 바뀜', it[0].qty===30 && it.length===4);
  t('JSP — 목록 「원본보기」 체크(같이보기 옆) · 같이보기는 사람이 켬(대신 안 켬) · 처음엔 원본보기만 켬(같이보기는 그대로)', /id="puItlOrig" onchange="puItlOrigToggle\(\)"> 원본보기<\/label>/.test(jsp) && !/c.checked=true; puItlToggle/.test(jsp) && /localStorage.getItem\('konetItl.puOrig'\)/.test(jsp) && /o.checked=\(v===null\) \? true : v==='Y'; \} \}\)\(\);/.test(jsp) && !/if\(o.checked && c\) c.checked=true/.test(jsp));
  t('JSP — 원본보기면 합친 줄 + 「n줄 합침」', /if\(puItlOrigOn\(\)\) return konetItl.row\(10, puItlMerge\(items\)/.test(jsp)); }
console.log((bad?'✗':'✓')+' sim_puOrig '+ok+'/'+(ok+bad));
process.exit(bad?1:0);
