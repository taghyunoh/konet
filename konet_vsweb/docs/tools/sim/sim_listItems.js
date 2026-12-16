/* 목록 「상품코드 같이보기」 시뮬 (2026-12-11) — 매입등록 · 판매등록 · 발주서 관리
   asset/js/list-items.js 와, 세 JSP 에서 꺼낸 목록 함수(줄 만들기 · 조회 · 켜고 끄기 · 줄 고르기)를 가짜 서버로 돌린다.
   쓰는 법 : node docs/tools/sim/sim_listItems.js   (jsdom 필요 — NODE_PATH 로 가리켜도 된다) */
const fs = require('fs'), path = require('path');
const { JSDOM } = require('jsdom');
const ROOT = path.resolve(__dirname, '../../..');
const rd = (p) => fs.readFileSync(path.join(ROOT, p), 'utf8').replace(/\r\n/g, '\n');
const LIB = rd('src/main/webapp/asset/js/list-items.js');
let ok = 0, bad = 0;
function T(cond, name, info){ if (cond) ok++; else { bad++; console.log('✗ ' + name + (info !== undefined ? ' — ' + info : '')); } }
const sleep = (ms) => new Promise(r => setTimeout(r, ms));
function cutOf(src, a, b){ const i = src.indexOf(a), j = src.indexOf(b, i + a.length); if (i < 0 || j < 0) { console.log('✗ 자리 못 찾음 ' + a.slice(0, 50) + ' ~ ' + b.slice(0, 40)); process.exit(1); } return src.slice(i, j); }

const HELP = `
  function esc(s){ return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
  function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
  function fmt(v){ return Math.round(n(v)).toLocaleString('en-US'); }
  function fmtQ(v){ return (Math.round(n(v)*100)/100).toLocaleString('en-US'); }
  function fmtDt(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6) : s; }
  function d8(s){ return fmtDt(s); }
  var CALLS=[]; window.CALLS=CALLS; window.SRV={};
  function post(url, body){ CALLS.push({url:url, body:body}); var v=window.SRV[url];
    if(v==='fail') return Promise.reject(new Error('net'));
    return Promise.resolve({ ok:true, json:function(){ return Promise.resolve(typeof v==='function' ? v(body) : v); } }); }
`;
function page(html, code){
  const dom = new JSDOM('<!doctype html><html><head></head><body>' + html + '</body></html>', { runScripts: 'outside-only', url: 'http://localhost:9071/' });
  const w = dom.window;
  w.eval(LIB);
  w.eval(HELP + code);
  return w;
}
const txt = (el) => (el ? el.textContent : '').replace(/\s+/g, ' ').trim();

/* ───────── 매입등록 / 판매등록 (같은 꼴) ───────── */
function trxCase(o){
  const jsp = rd('src/main/webapp/WEB-INF/jsp/main/mangr/' + o.file);
  const p = o.p, B = '#' + p + 'ListBody';
  const code =
    'var _list=[], _cur=null, _' + o.ph + '={mode:false}, APPLIED=[];\n'
    + 'function ' + p + 'Apply(d){ APPLIED.push(d); _cur=d; }\n'
    + 'function ' + p + 'ListRender(){ document.getElementById("' + p + 'ListBody").innerHTML=_list.map(function(x,i){ return ' + p + 'RowHtml(x,i); }).join(""); }\n'
    + (o.extra || '')
    + cutOf(jsp, 'function ' + p + 'RowHtml(o, i){', 'function ' + p + 'ListRender(){')
    + cutOf(jsp, 'function ' + p + 'Pick(i){', '/* 서버에서 읽은 전표 1건')
    + '\nwindow.API={ row:' + p + 'RowHtml, load:' + p + 'ItlLoad, toggle:' + p + 'ItlToggle, pick:' + p + 'Pick, render:' + p + 'ListRender, range:' + p + 'ItlRange,'
    + ' set:function(l){ _list=l; }, cur:function(c){ _cur=c; }, ph:function(v){ _' + o.ph + '.mode=v; }, itl:function(){ return _itl; } };';
  const w = page('<label><input type="checkbox" id="' + p + 'Itl"></label><input id="' + p + 'From" value=""><input id="' + p + 'To" value="">'
    + '<table><tbody id="' + p + 'ListBody"></tbody></table>', code);
  const SEQ = o.seq, DT = o.dt, GB = o.gb;
  const list = [
    { [SEQ]: 11, [DT]: '20261210', [o.no]: '0002', vendorCd: 'V1', vendorNm: '가상사', custCd: 'V1', custNm: '가상사', mgrNm: '김', prodCnt: 2, totAmt: 33000, whNm: '본사', regUser: '마스터' },
    { [SEQ]: 12, [DT]: '20261203', [o.no]: '0001', vendorCd: 'V2', vendorNm: '나상사', custCd: 'V2', custNm: '나상사', mgrNm: '이', prodCnt: 1, totAmt: 11000, whNm: '본사', regUser: '마스터' },
    { [SEQ]: 13, [DT]: '20261125', [o.no]: '0004', vendorCd: 'V3', vendorNm: '다상사', custCd: 'V3', custNm: '다상사', mgrNm: '박', prodCnt: 0, totAmt: 0, whNm: '본사', regUser: '마스터' }
  ];
  const lines = [
    { gb: GB, seq: 11, prodCd: 'P-100', prodNm: '원형용기 <大>', spec: '500ml', trxGb: o.plain, qty: 10, unitPrice: 2000, totAmt: 22000 },
    { gb: GB, seq: 11, prodCd: 'P-200', prodNm: '뚜껑', spec: '', trxGb: '반품', qty: -5, unitPrice: 2000, totAmt: -11000 },
    { gb: GB, seq: 12, prodCd: 'P-300', prodNm: '비닐', spec: '10매', trxGb: '', qty: 1, unitPrice: 10000, totAmt: 11000 },
    { gb: (GB === 'P' ? 'S' : 'P'), seq: 11, prodCd: 'X-999', prodNm: '반대편 전표', spec: '', trxGb: '', qty: 1, unitPrice: 1, totAmt: 1 }   /* 번호가 같은 반대편(판매↔매입) 전표 줄 — 섞이면 안 된다 */
  ];
  w.SRV['/mangr/trxStatLines.do'] = { data: lines };
  w.SRV[o.detail] = (b) => ({ data: { [SEQ]: Number(String(b).split('=')[1]) } });
  return { w, list, B, p, o };
}
async function runTrx(o){
  const { w, list, B, p } = trxCase(o);
  const $ = (s) => w.document.querySelector(s), $$ = (s) => Array.from(w.document.querySelectorAll(s));
  const L = o.label;
  w.API.set(list);
  /* 꺼짐 */
  w.API.render();
  T($$(B + ' tr').length === 3 && !$(B + ' tr.itl'), L + ' 꺼짐 — 전표 줄만 3줄', $$(B + ' tr').length);
  T(w.CALLS.length === 0, L + ' 꺼짐 — 품목 줄을 묻지 않는다');
  /* 켬 */
  $('#' + p + 'Itl').checked = true; w.API.toggle(); await sleep(5);
  T(w.localStorage.getItem('konetItl.' + p) === 'Y', L + ' 켬 — 기억', w.localStorage.getItem('konetItl.' + p));
  const c = w.CALLS[0] || {};
  T(c.url === '/mangr/trxStatLines.do' && /frDt=20261125/.test(c.body) && /toDt=20261210/.test(c.body), L + ' 켬 — 기간 = 목록 전표의 가장 이른 날~늦은 날', JSON.stringify(c));
  const trs = $$(B + ' > tr');
  T(trs.length === 5 && trs[1].classList.contains('itl') && trs[3].classList.contains('itl') && !trs[4].classList.contains('itl'), L + ' 켬 — 전표 줄 밑에 품목 줄(품목 없는 전표는 전표 줄만)', trs.map(t => t.className || '-').join(','));
  const r1 = Array.from(trs[1].querySelectorAll('.itl-r:not(.hd)'));
  T(r1.length === 2 && txt(r1[0].querySelector('.c')) === 'P-100' && txt(r1[1].querySelector('.c')) === 'P-200', L + ' 첫 전표 품목 2줄 · 코드', r1.map(x => txt(x.querySelector('.c'))).join(','));
  T(!/X-999/.test(trs[1].innerHTML), L + ' 반대편(' + (o.gb === 'P' ? '판매' : '매입') + ') 전표 줄은 안 섞인다');
  T(txt(r1[0].querySelector('.n')) === '원형용기 <大>' && /&lt;大&gt;/.test(r1[0].innerHTML), L + ' 품명 글자 그대로(태그로 안 풀림)');
  T(txt(r1[0].querySelector('.q')) === '10' && txt(r1[0].querySelector('.p')) === '2,000' && txt(r1[0].querySelector('.a')) === '22,000', L + ' 수량·단가·금액', txt(r1[0]));
  T(txt(r1[0].querySelector('.g')) === '' && txt(r1[1].querySelector('.g')) === '반품', L + ' 구분 — 보통 줄은 비우고 반품만 표시', txt(r1[0].querySelector('.g')) + '|' + txt(r1[1].querySelector('.g')));
  T(txt(r1[1].querySelector('.q')) === '-5' && txt(r1[1].querySelector('.a')) === '-11,000', L + ' 반품 줄 = 음수', txt(r1[1]));
  T(trs[1].querySelector('td').getAttribute('colspan') === '10', L + ' 품목 줄 = 10칸을 가로지른다');
  T(/상품코드/.test(txt(trs[1].querySelector('.itl-r.hd'))), L + ' 품목 줄 머리글');
  /* 고르기 — 품목 줄이 끼어도 «둘째 전표»가 칠해진다 */
  w.API.pick(1); await sleep(5);
  const on = $$(B + ' > tr.on');
  T(on.length === 1 && on[0] === trs[2], L + ' 둘째 전표를 고르면 둘째 전표 줄이 칠해진다(품목 줄 아님)', on.map(t => trs.indexOf(t)).join(','));
  T(w.CALLS.some(x => x.url === o.detail && /=12$/.test(x.body)), L + ' 고른 전표 = 12번', JSON.stringify(w.CALLS.slice(-1)));
  /* 품목 줄을 눌러도 그 전표가 열린다 */
  T((trs[1].getAttribute('onclick') || '') === p + 'Pick(0)' && (trs[3].getAttribute('onclick') || '') === p + 'Pick(1)', L + ' 품목 줄을 눌러도 그 전표', trs[1].getAttribute('onclick'));
  /* 같은 기간이면 다시 안 묻는다 */
  const before = w.CALLS.filter(x => x.url === '/mangr/trxStatLines.do').length;
  $('#' + p + 'Itl').checked = false; w.API.toggle(); await sleep(5);
  T(!$(B + ' tr.itl') && $$(B + ' > tr').length === 3, L + ' 끔 — 품목 줄 사라짐');
  T(w.localStorage.getItem('konetItl.' + p) === 'N', L + ' 끔 — 기억');
  T($$(B + ' > tr.on').length === 1 && /나상사/.test(txt($(B + ' > tr.on'))), L + ' 끔 — 불러 둔 전표 줄은 다시 칠한다', txt($(B + ' > tr.on')));
  $('#' + p + 'Itl').checked = true; w.API.toggle(); await sleep(5);
  T(w.CALLS.filter(x => x.url === '/mangr/trxStatLines.do').length === before, L + ' 다시 켬 — 같은 기간이면 서버에 다시 안 묻는다');
  T($$(B + ' > tr.itl').length === 2, L + ' 다시 켬 — 품목 줄 다시');
  /* 못 받아도 목록은 그린다 */
  w.SRV['/mangr/trxStatLines.do'] = 'fail';
  await w.API.load(); w.API.render();
  T($$(B + ' > tr').length === 3 && !$(B + ' tr.itl'), L + ' 품목 줄을 못 받아도 전표 줄은 그대로');
  /* 품목 이력 모드에서는 목록을 안 건드린다 */
  w.API.ph(true); $(B).innerHTML = '<tr class="keep"><td>이력</td></tr>';
  w.API.toggle();
  T(!!$(B + ' tr.keep'), L + ' 품목 이력이 목록 자리를 쓰는 동안은 안 덮는다');
  /* 빈 목록 */
  w.API.ph(false); w.API.set([]);
  const nb = w.CALLS.length; await w.API.load();
  T(w.CALLS.length === nb && w.API.range() === null, L + ' 빈 목록 — 묻지 않는다');
}

/* ───────── 발주서 관리 ───────── */
async function runPo(){
  const jsp = rd('src/main/webapp/WEB-INF/jsp/main/mangr/poReg.jsp');
  const L = '발주';
  const code =
    'var _list=[], _cur=null, _ph={mode:false}, OPENED=[];\n'
    + 'function poOpen(s){ OPENED.push(s); }\n'
    + 'function phLoad(){} function phExit(){}\n'
    + 'function poCvDone(o){ return !!o.purchSeq; } function poCvCell(o){ return "<td></td>"; } function dueCell(o){ return "<td></td>"; } function poRcvLbl(o){ return ""; }\n'
    + cutOf(jsp, 'function poLoad(selSeq){', '/* ── 🗂 삭제 이력')
    + '\nwindow.API={ load:poLoad, toggle:poItlToggle, render:listRender, mark:markList, set:function(l){ _list=l; }, cur:function(c){ _cur=c; }, ph:function(v){ _ph.mode=v; } };';
  const w = page('<input type="date" id="frDt" value="2026-12-01"><input type="date" id="toDt" value="2026-12-11"><input id="findNm" value="더세경"><input id="phQ" value="">'
    + '<select id="cvFilt"><option value="">전체</option><option value="N">미전환만</option><option value="Y">전환됨만</option></select><span id="cnt"></span>'
    + '<label><input type="checkbox" id="poItl"></label><table><tbody id="lbody"></tbody></table>', code);
  const $ = (s) => w.document.querySelector(s), $$ = (s) => Array.from(w.document.querySelectorAll(s));
  const list = [
    { poSeq: 149, poDt: '20261209', poNo: '0003', vendorNm: '더세경', mgrNm: '마스터', prodCnt: 2, totQty: 495, supplyAmt: 9679500, vatAmt: 967950, totAmt: 10647450, regUser: '마스터' },
    { poSeq: 148, poDt: '20261208', poNo: '0001', vendorNm: '대영전산', mgrNm: '마스터', prodCnt: 1, totQty: 10, supplyAmt: 100000, vatAmt: 10000, totAmt: 110000, regUser: '마스터', purchSeq: 9 }
  ];
  const lines = [
    { poSeq: 149, prodCd: '1000100', prodNm: '160Ø PP 뚜껑 타공', spec: '1000ea', qty: 270, unitPrice: 17100, totAmt: 5078700, remainQty: 270, closeYn: 'N' },
    { poSeq: 149, prodCd: '1000200', prodNm: '원형종이용기뚜껑', spec: '', qty: 225, unitPrice: 22500, totAmt: 5568750, remainQty: 100, closeYn: 'N' },
    { poSeq: 148, prodCd: '2000100', prodNm: '라벨지', spec: 'A4', qty: 10, unitPrice: 10000, totAmt: 110000, remainQty: 3, closeYn: 'Y' }
  ];
  w.SRV['/mangr/poList.do'] = { data: list };
  w.SRV['/mangr/poLineList.do'] = { data: lines };
  /* 꺼짐 */
  w.API.load(); await sleep(5);
  T($$('#lbody > tr').length === 2 && !$('#lbody tr.itl'), L + ' 꺼짐 — 발주서 줄만', $$('#lbody > tr').length);
  T(!w.CALLS.some(x => x.url === '/mangr/poLineList.do'), L + ' 꺼짐 — 품목 줄을 묻지 않는다');
  T(/2<\/b>건/.test($('#cnt').innerHTML), L + ' 요약 글 그대로', $('#cnt').innerHTML);
  /* 켬 */
  $('#poItl').checked = true; w.API.toggle(); await sleep(5);
  const c = w.CALLS.filter(x => x.url === '/mangr/poLineList.do')[0] || {}, lc = w.CALLS.filter(x => x.url === '/mangr/poList.do')[0] || {};
  T(c.body === lc.body && /fromDt=2026-12-01/.test(c.body) && /findData=/.test(c.body), L + ' 켬 — 목록과 같은 조건으로 묻는다', c.body);
  const trs = $$('#lbody > tr');
  T(trs.length === 4 && trs[1].classList.contains('itl') && trs[3].classList.contains('itl'), L + ' 켬 — 발주서 줄 밑에 품목 줄', trs.map(t => t.className || '-').join(','));
  const r1 = Array.from(trs[1].querySelectorAll('.itl-r:not(.hd)'));
  T(r1.length === 2 && txt(r1[0].querySelector('.c')) === '1000100' && txt(r1[0].querySelector('.q')) === '270' && txt(r1[0].querySelector('.a')) === '5,078,700', L + ' 품목 줄 값', txt(r1[0]));
  T(txt(r1[0].querySelector('.x')) === '' && txt(r1[1].querySelector('.x')) === '남음 100', L + ' 부분 입고 줄만 「남음 n」(전량 미입고는 비움)', txt(r1[0].querySelector('.x')) + '|' + txt(r1[1].querySelector('.x')));
  T(txt(trs[3].querySelector('.itl-r:not(.hd) .x')) === '마감', L + ' 마감 줄 = 「마감」');
  T(trs[1].querySelector('td').getAttribute('colspan') === '15' && trs[1].getAttribute('onclick') === 'poOpen(149)', L + ' 15칸(입고창고 칸 추가 2026-12-16) · 눌러도 그 발주서', trs[1].getAttribute('onclick'));
  T(/합계/.test(txt(trs[1].querySelector('.itl-r.hd'))), L + ' 머리글 금액 칸 = 합계');
  /* 칠하기 — 발주서 줄만 */
  w.API.mark(148);
  T($$('#lbody > tr.on').length === 1 && $('#lbody > tr.on') === trs[2], L + ' 고른 발주서 줄만 칠한다');
  /* 매입전환 거르기와 같이 */
  $('#cvFilt').value = 'Y'; w.API.render();
  T($$('#lbody > tr').length === 2 && /라벨지/.test($('#lbody').textContent) && !/PP 뚜껑/.test($('#lbody').textContent), L + ' 「전환됨만」으로 거르면 그 발주서와 그 품목 줄만');
  $('#cvFilt').value = '';
  /* 켠 채 다시 조회 — 품목 줄도 다시 묻는다 */
  const nb = w.CALLS.filter(x => x.url === '/mangr/poLineList.do').length;
  w.API.load(149); await sleep(5);
  T(w.CALLS.filter(x => x.url === '/mangr/poLineList.do').length === nb + 1 && $$('#lbody > tr.itl').length === 2, L + ' 켠 채 [리스트 조회] — 품목 줄도 새로');
  T($$('#lbody > tr.on').length === 1 && $('#lbody > tr.on').getAttribute('data-seq') === '149', L + ' 저장 뒤 조회 — 그 발주서 줄을 칠한다');
  /* 못 받아도 */
  w.SRV['/mangr/poLineList.do'] = 'fail'; w.API.load(); await sleep(5);
  T($$('#lbody > tr').length === 2 && !$('#lbody tr.itl'), L + ' 품목 줄을 못 받아도 발주서 줄은 그대로');
  /* 끔 */
  w.SRV['/mangr/poLineList.do'] = { data: lines };
  $('#poItl').checked = false; w.API.toggle();
  T(w.localStorage.getItem('konetItl.po') === 'N' && !$('#lbody tr.itl'), L + ' 끔 — 기억 · 품목 줄 사라짐');
}

/* ───────── 화면에 체크칸이 제자리에 있는가 ───────── */
function place(){
  const pu = rd('src/main/webapp/WEB-INF/jsp/main/mangr/purchaseReg.jsp'), sa = rd('src/main/webapp/WEB-INF/jsp/main/mangr/salesReg.jsp'), po = rd('src/main/webapp/WEB-INF/jsp/main/mangr/poReg.jsp');
  const after = (s, a, b, c) => { const i = s.indexOf(a), j = s.indexOf(b), k = s.indexOf(c); return i >= 0 && j > i && k > j; };
  T(after(pu, 'onclick="puLoad()">리스트조회</button>', 'id="puItl"', 'konetTrxHist({kind:\'purch\''), '매입등록 — [리스트조회] 바로 뒤 · 수정이력 앞');
  T(after(sa, 'onclick="saLoad()">리스트조회</button>', 'id="saItl"', 'konetTrxHist({kind:\'sales\''), '판매등록 — [리스트조회] 바로 뒤 · 수정이력 앞');
  T(after(po, '<span class="cnt" id="cnt">-</span>', 'id="poItl"', 'onclick="delHist()"'), '발주서 관리 — 요약 글 뒤 · [삭제 이력] 앞(1번 자리)');
  [pu, sa, po].forEach((s, i) => T(/asset\/js\/list-items\.js\?v=/.test(s), ['매입', '판매', '발주'][i] + ' — list-items.js 를 싣는다'));
  [pu, sa, po].forEach((s, i) => T((s.match(/상품코드 같이보기<\/label>/g) || []).length === 1, ['매입', '판매', '발주'][i] + ' — 체크칸 이름 「상품코드 같이보기」 하나'));
}

(async () => {
  await runTrx({ label: '매입', file: 'purchaseReg.jsp', p: 'pu', ph: 'pph', seq: 'purchSeq', dt: 'purchDt', no: 'purchNo', gb: 'P', plain: '매입', detail: '/mangr/purchaseDetail.do',
    extra: 'function puRtnTip(){ return ""; }\n' });
  await runTrx({ label: '판매', file: 'salesReg.jsp', p: 'sa', ph: 'sph', seq: 'saleSeq', dt: 'saleDt', no: 'saleNo', gb: 'S', plain: '판매', detail: '/mangr/salesTrxDetail.do' });
  await runPo();
  place();
  console.log((bad ? '✗ ' : '✓ ') + 'sim_listItems : ' + ok + ' 통과' + (bad ? ' · ' + bad + ' 실패' : ''));
  process.exit(bad ? 1 : 0);
})().catch(e => { console.log('✗ 예외 ' + (e && e.stack || e)); process.exit(1); });
