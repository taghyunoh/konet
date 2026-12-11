/* 견적서 작성 — 품목 표 «작업용 엑셀» 받기 · 올리기 시뮬 (2026-12-11)
   asset/js/quote-xlio.js 를 quoteEdit.jsp 에서 떼어 낸 함수들(calcOf 등)과 진짜 엑셀 라이브러리(xlsx-js-style)로 돌린다.
   · 받은 시트의 «수식»을 작은 계산기로 풀어 화면 계산(calcOf)과 같은지 본다
   · 시트 → 파일 바이트 → 다시 읽기 → 올리기 = 처음 줄과 같은지(왕복) 본다
   쓰는 법 : node docs/tools/sim/sim_quoteXlio.js */
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.resolve(__dirname, '../../..');
const rd = (p) => fs.readFileSync(path.join(ROOT, p), 'utf8').replace(/\r\n/g, '\n');
function fnOf(src, name){ const i = src.indexOf('\nfunction ' + name + '('); if (i < 0) throw new Error('함수 없음 ' + name); let d = 0, j = src.indexOf('{', i); for (let k = j; k < src.length; k++){ if (src[k] === '{') d++; else if (src[k] === '}'){ d--; if (!d) return src.slice(i + 1, k + 1); } } throw new Error('끝 없음 ' + name); }
let ok = 0, bad = 0;
function T(cond, name, info){ if (cond) ok++; else { bad++; console.log('✗ ' + name + (info !== undefined ? ' — ' + info : '')); } }
const near = (a, b, e) => Math.abs((+a || 0) - (+b || 0)) < (e || 1e-6);

const E = rd('src/main/webapp/WEB-INF/jsp/main/mangr/quoteEdit.jsp');
const LIB = rd('src/main/webapp/asset/js/quote-xlio.js');
const XL = fs.readFileSync(path.join(ROOT, 'src/main/webapp/assets/vendor/xlsx-js-style/xlsx.bundle.js'), 'utf8');

function make(opt){
  const env = { ids: (E.match(/id="[a-zA-Z0-9_]+"/g)||[]).map(function(x){ return x.slice(4,-1); }), alerts: [], toasts: [], confirms: [], renders: 0, vals: Object.assign({ docNo: 'Q-2026-1211-01', recvNm: '테스트상사', p1: '센터', p2: '택배' }, opt.vals || {}), use2: !!opt.use2, locked: false };
  const sandbox = { console, env, setTimeout, Uint8Array, ArrayBuffer, JSON, Math, Date, Number, String, Object, Array, RegExp, Error, isFinite, parseFloat, parseInt, isNaN };
  sandbox.window = sandbox; sandbox.self = sandbox; sandbox.globalThis = sandbox;
  sandbox.document = { body: { classList: { contains: (c) => c === 'qlock' && env.locked } }, getElementById: () => null, querySelector: () => null };
  const ctx = vm.createContext(sandbox);
  vm.runInContext(XL, ctx);
  vm.runInContext([
    fnOf(E, 'n'), fnOf(E, 'fmt'),
    'var COST=' + JSON.stringify(opt.cost || { centers: [{ nm: '평/용센터', rate: 10.5 }, { nm: '왜관센터', rate: 15.1 }], storeFee: 25000, storePlt: 3, storeMon: 3, dcRate: 11.5 }) + ';',
    'var _cs=' + JSON.stringify(opt.cs || { mode: 'center', center: '평/용센터', fee: 0 }) + '; var _lines=[];',
    'function gv(id){ if(env.ids.indexOf(id)<0) throw new Error("화면에 없는 칸 "+id); return String(env.vals[id]||""); } function use2(){ return env.use2; }',
    fnOf(E, 'csRate'), fnOf(E, 'csCents'), fnOf(E, 'csSplit'), fnOf(E, 'lgFeeMan'), fnOf(E, 'storeAuto'), fnOf(E, 'varParent'), fnOf(E, 'varInh'), fnOf(E, 'feeSrcOf'), fnOf(E, 'calcOf'),
    fnOf(E, 'newCalc'), fnOf(E, 'feeCalc'), fnOf(E, 'blank'), fnOf(E, 'calcHasVal'), fnOf(E, 'calcHasFee'), fnOf(E, 'calcLineSync'), fnOf(E, 'moqRmkSync'),
    'function renderLines(){ env.renders++; } function calc(){} function undoReset(){ env.undo=(env.undo||0)+1; }',
    'function _alertBox(m,o){ env.alerts.push(String(m)); } function _toast(m){ env.toasts.push(String(m)); } function _confirmBox(o){ env.confirms.push(o); }',
    'function FileReader(){ var me=this; this.readAsArrayBuffer=function(f){ me.result=f._buf; me.onload(); }; }',
    LIB
  ].join('\n'), ctx);
  env.ctx = ctx; env.run = (code) => vm.runInContext(code, ctx);
  return env;
}
/* 시트의 수식을 푸는 작은 계산기 — IF · AND · ROUND · 사칙 · 비교 · 칸 주소 */
function evalSheet(ws){
  const memo = {};
  const cell = (a) => {
    if (a in memo) return memo[a];
    const c = ws[a]; if (!c) return (memo[a] = 0);
    if (!c.f) return (memo[a] = (c.v == null ? 0 : c.v));
    memo[a] = 0;
    const js = String(c.f).replace(/"[^"]*"|<>|[A-Z]+[0-9]+|=/g, (m) => m[0] === '"' ? m : (m === '<>' ? '!=' : (m === '=' ? '==' : 'C("' + m + '")')));
    const v = new Function('C', 'IF', 'AND', 'ROUND', 'return (' + js + ');')(cell, (a1, b, c1) => a1 ? b : c1, (...x) => x.every(Boolean), (x, d) => { const p = Math.pow(10, d || 0); return Math.round(x * p) / p; });
    return (memo[a] = v);
  };
  return cell;
}
const fee = (use, q, p) => [{ nm: '동판비', qty: q == null ? 1 : q, price: p == null ? 160000 : p, use, hide: false }, { nm: '목형비', qty: 0, price: 0, use: 'off', hide: false }];
const line = (o, c) => Object.assign({ makerNm: '', prodNm: '', spec: '', boxQty: 1, qty: 0, unit: 'ea', unitPrice: 0, unitPrice2: 0, remark: '', prodCd: '' }, o,
  { calc: Object.assign({ open: true, moqQty: 0, buy: 0, buyMemo: '', feeOpen: false, box: 0, trans: 0, store: 0, storeManual: false, split: 0, pack: 0, target: 0, tgtAmt: 0, lgFee: '', fx: {}, extras: fee('off', 0, 0) }, c) });
const SAMPLE = () => [
  line({ makerNm: '대한제지', prodNm: '원형용기 500', spec: 'PP 500ml', qty: 2000, unitPrice: 32.18, unitPrice2: 35, remark: '', prodCd: '1000736038' },
       { moqQty: 50000, buy: 19.5, box: 2000, trans: 0.5, split: 0.2, pack: 0.3, target: 20, tgtAmt: 30, buyMemo: '11월 견적 기준', extras: fee('cost'), feeOpen: true }),
  line({ variant: true, makerNm: '대한제지', prodNm: '원형용기 500', spec: 'PP 500ml', qty: 2000, unitPrice: 30.5, prodCd: '1000736038' },
       { moqQty: 100000, buy: 18.5, box: 2000, target: 20, extras: [] }),
  line({ prodNm: '뚜껑 <투명>', spec: '160Ø', qty: 1000, unitPrice: 45, remark: '직접 적은 비고' },
       { moqQty: 30000, buy: 28, box: 1000, store: 1.25, storeManual: true, target: 15, extras: [{ nm: '목형비', qty: 2, price: 120000, use: 'sub', hide: false }], feeOpen: true }),
  line({ prodNm: '계산 없는 줄', spec: '', boxQty: 3, qty: 30, unit: 'box', unitPrice: 1000 }, {})
];
const book = (env, ws) => { const X = env.ctx.XLSX; const wb = X.utils.book_new(); X.utils.book_append_sheet(wb, ws, '견적 품목'); return X.read(X.write(wb, { type: 'array', bookType: 'xlsx' }), { type: 'array', cellFormula: true }); };
const keyCol = (b, k) => b.L.ix[k].L;

/* ═══ 1. 센터배송(센터 2곳 = 센터별 칸) · 단가 두 묶음 ═══ */
{
  const env = make({ use2: true });
  env.run('_lines=' + JSON.stringify(SAMPLE()));
  const b = env.run('quoteXlBuild()'), ws = b.ws, C = evalSheet(ws), kc = (k) => keyCol(b, k);
  T(ws.A4 && ws.A4.v === '#no' && ws[kc('prodNm') + '4'].v === '#prodNm', '4행 = 칸 이름표');
  T(ws['!rows'][3] && ws['!rows'][3].hidden === true, '이름표 줄은 숨김');
  T(/Q-2026-1211-01/.test(ws.A1.v) && /테스트상사/.test(ws.A1.v) && /단가 두 묶음/.test(ws.A1.v) && /센터배송/.test(ws.A1.v), '1행 안내 — 문서번호·양식·물류비 갈래', ws.A1.v.slice(0, 80));
  T(ws.A2.v === 'No' && ws[kc('moqQty') + '2'].v === '배송' && ws[kc('moqQty') + '3'].v === 'MOQ수량' && ws[kc('unitPrice') + '3'].v === '센터 단가' && ws[kc('unitPrice2') + '3'].v === '택배 단가', '머리글 두 줄 = 화면과 같은 묶음·이름(단가 묶음 이름 포함)', ws[kc('unitPrice') + '3'].v);
  T(ws[kc('P0') + '3'].v === '평/용센터 10.5%' && ws[kc('P1') + '3'].v === '왜관센터 15.1%' && b.L.ix.lgFee == null, '센터별 칸 — 물류비·실판매·실마진·마진율이 센터마다');
  /* 줄 차례 : 5 품목1 · 6 동판비 · 7 ↳ · 8 품목2 · 9 목형비 · 10 품목3 */
  T(ws.A5.v === '1' && ws.A6.v === '▸' && ws.A7.v === '↳' && ws.A8.v === '2' && ws.A9.v === '▸' && ws.A10.v === '3' && !ws.A11, 'No 칸 — 1 · ▸ · ↳ · 2 · ▸ · 3', [5, 6, 7, 8, 9, 10, 11].map(r => ws['A' + r] && ws['A' + r].v).join(' '));
  T(ws[kc('spec') + '6'].v === '동판비' && ws[kc('moqQty') + '6'].v === 1 && ws[kc('buy') + '6'].v === 160000 && ws[kc('remark') + '6'].v === '원가 포함', '품명비 줄 — 규격=이름 · 수량 · 단가 · 비고=갈래');
  T(!Object.keys(ws).some(a => /^[A-Z]+6$/.test(a) && ws[a].v === '목형비'), '값 없는 목형비는 줄을 만들지 않는다');
  T(ws[kc('prodCd') + '5'].v === '1000736038' && ws[kc('buyMemo') + '5'].v === '11월 견적 기준', '상품코드 · 단가 메모 칸');
  /* 수식 = 화면 계산 */
  const co = (i) => env.run('calcOf(_lines[' + i + '])');
  [[5, 0], [7, 1], [8, 2], [10, 3]].forEach(([r, i]) => {
    const c = co(i), nm = (i + 1) + '번째 줄(' + r + '행)';
    T(near(C(kc('H') + r), c.H) && near(C(kc('I') + r), c.I), nm + ' 구단·계 수식 = 화면', C(kc('H') + r) + ' / ' + c.H);
    T(near(C(kc('O') + r), c.O) && near(C(kc('buyAmt') + r), c.buyTotal), nm + ' 판매 계·배송 금액');
    c.cents.forEach((cc, k) => T(near(C(kc('P' + k) + r), cc.P) && near(C(kc('Q' + k) + r), cc.Q) && near(C(kc('R' + k) + r), cc.R) && near(C(kc('S' + k) + r), cc.S), nm + ' ' + cc.nm + ' 물류비·실판매·실마진·마진율'));
    const tg = env.run('n(_lines[' + i + '].calc.target)'), bx = env.run('n(_lines[' + i + '].calc.box)');
    T(near(C(kc('need') + r), (tg > 0 && bx > 0) ? c.need : 0), nm + ' 필요 판매단가', C(kc('need') + r) + ' / ' + c.need);
    T(near(ws[kc('H') + r].v, c.H) && near(ws[kc('I') + r].v, c.I), nm + ' 계산 칸에 값도 같이 적혀 있다(엑셀이 계산하기 전에도 보이게)');
  });
  T(near(C(kc('H') + '7'), 18.5 + 25000 * 9 / 100000 + 160000 / 100000), '★↳ 줄 구단 = 단가 + 보관(자동) + 윗 품목의 «원가 포함» 동판비 ÷ 제 MOQ', C(kc('H') + '7'));
  T(near(C(kc('H') + '8'), 28 + 1.25), '별도 청구 품명비는 구단에 안 들어간다 · 직접 넣은 보관 1.25 는 들어간다', C(kc('H') + '8'));
  T(ws[kc('store') + '5'].f && near(ws[kc('store') + '5'].v, 25000 * 3 * 3 / 50000) && !ws[kc('store') + '8'].f && ws[kc('store') + '8'].v === 1.25, '보관 — 자동은 수식, 직접 입력은 숫자');
  T(near(C(kc('amt') + '5'), Math.round(2000 * 32.18)) && near(C(kc('amt2') + '5'), 70000) && near(C(kc('sell') + '5'), 32.18), '금액 · 둘째 금액 · 판매적용단가(= 견적 단가)');
  T(ws[kc('moqQty') + '10'].t === 'n' && ws[kc('moqQty') + '10'].v === 0 && /;$/.test(ws[kc('moqQty') + '10'].s.numFmt), '빈 숫자 칸 = 숫자 0 + 0 을 감추는 꼴(글자 빈칸이면 수식이 깨진다)', JSON.stringify(ws[kc('moqQty') + '10']));
  T(near(C(kc('H') + '10'), 0) && near(C(kc('I') + '10'), 0), '계산 없는 줄 — 수식이 오류 없이 0');

  /* 왕복 — 그대로 올리면 처음과 같다 */
  const wb = book(env, ws);
  const res = env.run('(function(wb){ return quoteXlParse(wb); })')(wb);
  const src = SAMPLE();
  T(res.lines.length === 4 && res.warn.length === 0, '왕복 — 4줄 · 경고 없음', res.lines.length + ' / ' + res.warn.join('|'));
  ['makerNm', 'prodNm', 'spec', 'unit', 'prodCd'].forEach(k => T(res.lines.every((l, i) => String(l[k] || '') === String(src[i][k] || '')), '왕복 — ' + k, res.lines.map(l => l[k]).join('|')));
  ['qty', 'unitPrice', 'unitPrice2'].forEach(k => T(res.lines.every((l, i) => near(l[k], src[i][k])), '왕복 — ' + k, res.lines.map(l => l[k]).join('|')));
  ['moqQty', 'buy', 'box', 'trans', 'split', 'pack', 'target', 'tgtAmt'].forEach(k => T(res.lines.every((l, i) => near(l.calc[k], src[i].calc[k])), '왕복 — 계산 ' + k, res.lines.map(l => l.calc[k]).join('|')));
  T(res.lines[0].calc.buyMemo === '11월 견적 기준', '왕복 — 단가 메모');
  T(res.lines[1].variant === true && !res.lines[0].variant && !res.lines[2].variant, '왕복 — ↳ 줄은 변형 줄로');
  T(res.lines[0].calc.extras.length === 1 && res.lines[0].calc.extras[0].nm === '동판비' && res.lines[0].calc.extras[0].use === 'cost' && res.lines[0].calc.extras[0].price === 160000, '왕복 — 동판비(원가 포함)', JSON.stringify(res.lines[0].calc.extras));
  T(res.lines[1].calc.extras.length === 0, '왕복 — ↳ 줄은 품명비 없음(윗 품목을 따른다)');
  T(res.lines[2].calc.extras.length === 1 && res.lines[2].calc.extras[0].use === 'sub' && res.lines[2].calc.extras[0].qty === 2, '왕복 — 목형비(별도 청구)');
  T(res.lines[3].calc.extras.length === 2, '품명비 줄이 없던 품목 = 기본 두 칸(동판·목형) 그대로', JSON.stringify(res.lines[3].calc.extras));
  T(res.lines[0].calc.storeManual === false && res.lines[2].calc.storeManual === true && res.lines[2].calc.store === 1.25, '왕복 — 보관 자동/직접');
  T(res.lines[2].remark === '직접 적은 비고', '왕복 — 직접 적은 비고');
  T(res.lines[0].boxQty === 1 && res.lines[0].qty === 2000 && res.lines[3].boxQty === 3 && res.lines[3].qty === 30, '박스 입수량이 있으면 Box 1 · 수량 = 입수량 / 없으면 적은 대로');
  T(res.lines[0].calc.feeOpen === true && res.lines[3].calc.feeOpen === false, '품명비가 있으면 그 줄을 펼친 채로');
  /* 올린 줄로 다시 계산해도 화면 계산이 같다 */
  env.run('_lines=' + JSON.stringify(res.lines));
  T([0, 1, 2].every(i => near(co(i).H, [19.5 + 0.5 + 25000 * 9 / 50000 + 0.2 + 0.3 + 160000 / 50000, 18.5 + 25000 * 9 / 100000 + 1.6, 29.25][i])), '올린 뒤 구단 = 처음과 같다', [0, 1, 2].map(i => co(i).H).join(' '));
}

/* ═══ 2. 엑셀에서 고쳐 올리기 ═══ */
{
  const env = make({ use2: true });
  env.run('_lines=' + JSON.stringify(SAMPLE()));
  const b = env.run('quoteXlBuild()'), ws = b.ws, kc = (k) => keyCol(b, k);
  ws[kc('buy') + '5'].v = 21;                                   /* 배송 단가 고침 */
  ws[kc('unitPrice') + '5'].v = 40;                             /* 견적 단가 고침 */
  ws[kc('store') + '5'] = { t: 'n', v: 2.5 };                   /* 보관 — 수식을 지우고 숫자 */
  ws[kc('store') + '8'] = { t: 'n', v: 0, f: 'IF(1>0,0,0)' };   /* 보관 — 직접 값 자리에 수식(= 자동으로) */
  ws[kc('remark') + '6'].v = '별도 청구';                       /* 동판비 갈래 */
  ws[kc('sell') + '5'].v = 999;                                 /* 회색 칸을 고쳐도 무시 */
  /* 새 줄 — No 없이 품명만 · 그 밑에 품명비 · 그 밑에 ↳ */
  const put = (r, k, v) => { ws[kc(k) + r] = (typeof v === 'number') ? { t: 'n', v } : { t: 's', v }; };
  put(11, 'prodNm', '새 품목'); put(11, 'spec', 'A4'); put(11, 'qty', 500); put(11, 'unitPrice', '1,200'); put(11, 'unit', '');
  put(12, 'no', '▸'); put(12, 'spec', '동판비'); put(12, 'moqQty', 1); put(12, 'buy', 90000); put(12, 'remark', '원가포함');
  put(13, 'no', '↳'); put(13, 'spec', 'A4 두꺼운'); put(13, 'moqQty', 20000); put(13, 'buy', 3);
  put(15, 'no', '▸'); put(15, 'spec', '');                      /* 이름 없는 품명비 = 건너뜀 */
  ws['!ref'] = 'A1:' + kc('buyMemo') + '15';
  const res = env.run('(function(wb){ return quoteXlParse(wb); })')(book(env, ws));
  T(res.lines.length === 6, '고친 뒤 6줄(4 + 새 품목 + ↳)', res.lines.length);
  T(res.lines[0].calc.buy === 21 && res.lines[0].unitPrice === 40, '고친 배송 단가·견적 단가', res.lines[0].calc.buy + ' ' + res.lines[0].unitPrice);
  T(res.lines[0].calc.storeManual === true && res.lines[0].calc.store === 2.5, '보관 — 숫자를 적으면 직접 입력');
  T(res.lines[2].calc.storeManual === false, '보관 — 수식이면 자동');
  T(res.lines[0].calc.extras[0].use === 'sub', '품명비 갈래 고침');
  T(res.lines[4].prodNm === '새 품목' && res.lines[4].unitPrice === 1200 && res.lines[4].unit === 'ea' && res.lines[4].boxQty === '', 'No 없이 적은 줄 = 품목 · 「1,200」 글자도 숫자로 · 단위 비면 ea');
  T(res.lines[4].calc.extras.length === 1 && res.lines[4].calc.extras[0].use === 'cost' && res.lines[4].calc.extras[0].price === 90000, '새 품목의 품명비(「원가포함」 붙여 써도)');
  T(res.lines[5].variant === true && res.lines[5].prodNm === '새 품목' && res.lines[5].spec === 'A4 두꺼운' && res.lines[5].calc.moqQty === 20000, '↳ 줄 = 윗 품목 품명 · 제 규격·MOQ');
}

/* ═══ 3. DC(직송 아님) · 단가 하나 · 줄 물류비 직접 ═══ */
{
  const env = make({ use2: false, cs: { mode: 'direct', center: '', fee: 0 } });
  const L = SAMPLE(); L[0].calc.lgFee = 3500;
  env.run('_lines=' + JSON.stringify(L));
  const b = env.run('quoteXlBuild()'), ws = b.ws, C = evalSheet(ws), kc = (k) => keyCol(b, k), co = (i) => env.run('calcOf(_lines[' + i + '])');
  T(b.L.ix.unitPrice2 == null && b.L.ix.lgFee != null && b.L.ix.P0 == null && ws[kc('unitPrice') + '3'].v === '단가', '단가 하나 · 물류비 한 칸');
  T(!ws[kc('lgFee') + '5'].f && ws[kc('lgFee') + '5'].v === 3500 && !!ws[kc('lgFee') + '7'].f, '물류비 — 직접 넣은 줄은 숫자, 나머지는 수식');
  [[5, 0], [7, 1], [8, 2]].forEach(([r, i]) => { const c = co(i);
    T(near(C(kc('lgFee') + r), c.P) && near(C(kc('Q') + r), c.Q) && near(C(kc('R') + r), c.R) && near(C(kc('S') + r), c.S) && near(C(kc('need') + r), c.need), 'DC ' + r + '행 물류비·실판매·실마진·마진율·필요단가 = 화면', C(kc('need') + r) + ' / ' + c.need); });
  ws[kc('lgFee') + '7'] = { t: 'n', v: 4200 };
  const res = env.run('(function(wb){ return quoteXlParse(wb); })')(book(env, ws));
  T(res.lines[0].calc.lgFee === 3500 && res.lines[1].calc.lgFee === 4200 && res.lines[2].calc.lgFee === '', '왕복 — 줄 물류비(직접 3,500 · 새로 적은 4,200 · 자동은 비움)', res.lines.map(l => l.calc.lgFee).join('|'));
  T(res.warn.length === 0 && res.lines.every(l => l.unitPrice2 === 0), '단가 하나 — 둘째 단가 없음');
}
/* 직송(박스당) */
{
  const env = make({ use2: false, cs: { mode: 'parcel', center: '', fee: 3000 } });
  env.run('_lines=' + JSON.stringify(SAMPLE()));
  const b = env.run('quoteXlBuild()'), C = evalSheet(b.ws), kc = (k) => keyCol(b, k), c = env.run('calcOf(_lines[0])');
  T(near(C(kc('lgFee') + '5'), 3000) && near(C(kc('need') + '5'), c.need) && near(C(kc('R') + '5'), c.R), '직송 — 물류비 = 박스당 직송비 · 필요단가·실마진 = 화면', C(kc('need') + '5') + ' / ' + c.need);
}

/* ═══ 4. 올리기 단추 — 바꾸기 / 밑에 추가 / 잠금 / 틀린 파일 ═══ */
{
  const env = make({ use2: true });
  env.run('_lines=' + JSON.stringify(SAMPLE()));
  const X = env.ctx.XLSX, b = env.run('quoteXlBuild()');
  const wb = X.utils.book_new(); X.utils.book_append_sheet(wb, b.ws, 's'); const buf = X.write(wb, { type: 'array', bookType: 'xlsx' });
  const up = () => env.run('(function(buf){ quoteXlUp({ files:[{ _buf: buf }], value:"x" }); })')(buf);
  /* 빈 화면 = 묻지 않고 넣는다 */
  env.run('_lines=[blank()]'); up();
  T(env.confirms.length === 0 && env.run('_lines.length') === 4 && env.renders === 1, '빈 화면 — 묻지 않고 4줄', env.run('_lines.length'));
  T(/품목 3개 · 4줄/.test(env.toasts[0] || '') && /저장/.test(env.toasts[0] || ''), '알림 — 몇 줄 올렸는지 · 저장을 눌러야 한다', env.toasts[0]);
  T(env.run('_lines[0].remark') === 'MOQ 50,000개' && env.run('_lines[2].remark') === '직접 적은 비고', '빈 비고 = 「MOQ n개」 자동 · 적은 비고는 그대로');
  T(env.run('_lines.every(function(l){ return l._org==="A"; })') && env.undo === 1, '올린 줄에 「추가」 꼬리표 · 되살리기 목록 비움');
  /* 품목이 있으면 묻는다 — 기본 = 바꾸기 */
  up();
  T(env.confirms.length === 1 && /4줄/.test(env.confirms[0].msg) && /바꾸기/.test(env.confirms[0].msg) && /밑에 추가/.test(env.confirms[0].msg), '품목이 있으면 묻는다(바꾸기 / 밑에 추가)');
  T(env.run('_lines.length') === 4, '확인 전에는 그대로');
  env.confirms[0].onOk();
  T(env.run('_lines.length') === 4, '바꾸기 — 4줄 그대로(겹쳐 쌓이지 않음)');
  /* 밑에 추가 */
  up(); env.run('window._qxlMode="add"'); env.confirms[1].onOk();
  T(env.run('_lines.length') === 8 && env.run('_lines[4].prodNm') === '원형용기 500', '밑에 추가 — 8줄');
  /* 잠긴 견적서 */
  env.locked = true; const a0 = env.alerts.length; up();
  T(env.alerts.length === a0 + 1 && /잠긴/.test(env.alerts[a0]) && env.run('_lines.length') === 8, '잠긴 견적서 — 못 올린다');
  env.locked = false;
  /* 틀린 파일(이름표 줄 없음) */
  const wb2 = X.utils.book_new(); X.utils.book_append_sheet(wb2, X.utils.aoa_to_sheet([['품명', '수량'], ['가', 1]]), 's');
  const buf2 = X.write(wb2, { type: 'array', bookType: 'xlsx' }), a1 = env.alerts.length;
  env.run('(function(buf){ quoteXlUp({ files:[{ _buf: buf }] }); })')(buf2);
  T(env.alerts.length === a1 + 1 && /작업용 엑셀 양식이 아닙니다/.test(env.alerts[a1]) && env.run('_lines.length') === 8, '다른 엑셀 — 양식이 아니라고 알리고 아무것도 안 바꾼다', env.alerts[a1]);
  /* 양식이 다를 때(둘째 단가 칸) 경고 */
  env.use2 = false; env.run('_lines=[blank()]'); const a2 = env.alerts.length; up();
  T(env.alerts.length === a2 + 1 && /둘째 단가는 읽지 않았습니다/.test(env.alerts[a2]) && env.run('_lines[0].unitPrice2') === 0, '엑셀은 단가 둘 · 화면은 단가 하나 — 알리고 둘째 단가는 버린다', env.alerts[a2]);
}

/* ═══ 5. 화면에 단추가 있는가 ═══ */
T(/onclick="if\(window\.quoteXlDown\) quoteXlDown\(\)/.test(E) && /⬇ 작업용 엑셀<\/button>/.test(E), '[⬇ 작업용 엑셀] 단추');
T(/id="qxlFile"[^>]*onchange="if\(window\.quoteXlUp\) quoteXlUp\(this\)"/.test(E) && /class="btn lockable"[^>]*>⬆ 엑셀 올리기<\/button>/.test(E), '[⬆ 엑셀 올리기] 단추(잠기면 못 누름) + 파일 칸');
T(/asset\/js\/quote-xlio\.js\?v=/.test(E), 'quote-xlio.js 를 싣는다');

console.log((bad ? '✗ ' : '✓ ') + 'sim_quoteXlio : ' + ok + ' 통과' + (bad ? ' · ' + bad + ' 실패' : ''));
process.exit(bad ? 1 : 0);
