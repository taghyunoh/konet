/* 진행 현황(pipeline.jsp) 시뮬 — 진짜 JSP 의 본문·스크립트를 jsdom 에 태우고 fetch 를 흉내 낸다 */
const fs = require('fs');
const { JSDOM } = require('C:/Users/user/git/winn/wnn_medcost/docs/tools/sim/node_modules/jsdom');
const src = fs.readFileSync('C:/Users/user/git/konet/konet_vsweb/src/main/webapp/WEB-INF/jsp/main/mangr/pipeline.jsp', 'utf8').replace(/\r\n/g, '\n');
const body = src.slice(src.indexOf('<body>') + 6, src.indexOf('<script>\nvar CTX'));
const js = src.slice(src.indexOf('<script>\nvar CTX') + 8, src.lastIndexOf('</script>')).replace("${pageContext.request.contextPath}", '');

let ok = 0, bad = 0;
function t(name, cond, info) { if (cond) ok++; else { bad++; console.log('✗ ' + name + (info ? ' — ' + info : '')); } }

function make(stat, lists) {
  const dom = new JSDOM('<!doctype html><html><body>' + body + '</body></html>', { runScripts: 'dangerously' });
  const w = dom.window;
  w.__calls = [];
  w.fetch = function (url, opt) {
    w.__calls.push({ url: url, body: opt && opt.body });
    let data;
    if (url.indexOf('pipelineStat') >= 0) data = stat;
    else { const m = /stage=([A-Z]+)/.exec(opt.body || ''); data = { data: (lists && lists[m && m[1]]) || [] }; }
    return Promise.resolve({ ok: true, json: () => Promise.resolve(data) });
  };
  w._alertBox = function (m) { w.__alert = m; };
  // 부모 셸 흉내 — 메뉴 a.mi[data-key] 를 누르면 기록
  w.__menu = [];
  const parentDoc = new JSDOM('<a class="mi" data-key="poReg"></a><a class="mi" data-key="purchase"></a><a class="mi" data-key="salesreg"></a><a class="mi" data-key="quoteMng"></a>').window.document;
  parentDoc.querySelectorAll('a.mi').forEach(a => a.click = () => w.__menu.push(a.getAttribute('data-key')));
  Object.defineProperty(w, 'parent', { value: { document: parentDoc }, configurable: true });
  w.eval(js);
  return w;
}
const tick = () => new Promise(r => setTimeout(r, 15));

(async () => {
  // ── 실측 숫자(2026-10-06 운영 DB) 그대로
  const STAT = { po: { reqCnt: 0, reqQty: 0, poCnt: 4, poRemainQty: 60242, purchCnt: 0, poAllCnt: 4 },
                 quote: [ { statGb: 'A', cnt: 2, amt: 101750, saleCnt: 0, saleAmt: 0 },
                          { statGb: 'S', cnt: 10, amt: 6302550, saleCnt: 0, saleAmt: 0 },
                          { statGb: 'W', cnt: 1, amt: 2090992, saleCnt: 0, saleAmt: 0 } ] };
  let w = make(STAT);
  await tick();
  const d = w.document;
  t('처음 열면 3개월 기간이 들어간다', d.getElementById('fr').value && d.getElementById('to').value);
  t('집계를 한 번 묻는다', w.__calls.filter(c => c.url.indexOf('pipelineStat') >= 0).length === 1);
  const po = d.querySelectorAll('#poSteps .step');
  t('발주 단계 3칸', po.length === 3, po.length);
  t('발주 화살표 2개', d.querySelectorAll('#poSteps .arrow').length === 2);
  t('① 미등록 0 → 회색(zero)', po[0].classList.contains('zero'));
  t('② 발주서 4장 → 주황(wait)', po[1].classList.contains('wait') && /4/.test(po[1].querySelector('.v').textContent));
  t('② 미입고 60,242', /60,242/.test(po[1].querySelector('.x').textContent), po[1].querySelector('.x').textContent);
  t('③ 매입전환 0 → 회색, 발주서 전체 4장', po[2].classList.contains('zero') && /전체 4장/.test(po[2].textContent));
  const qt = d.querySelectorAll('#qtSteps .step');
  t('견적 단계 4칸', qt.length === 4, qt.length);
  t('견적 화살표 3개', d.querySelectorAll('#qtSteps .arrow').length === 3);
  t('① 작성 중 1', /^1/.test(qt[0].querySelector('.v').textContent));
  t('② 제출 10', /^10/.test(qt[1].querySelector('.v').textContent));
  t('③ 채택 2 · 판매 전 2건', /^2/.test(qt[2].querySelector('.v').textContent) && /판매 전 2건/.test(qt[2].textContent), qt[2].textContent);
  t('④ 판매등록 0 → 회색', qt[3].classList.contains('zero'));
  t('거절·보류 칩 둘(0건이어도 보인다)', d.querySelectorAll('#qtSide .chip').length === 2);
  t('오류 줄 비어 있음', !d.getElementById('poErr').textContent && !d.getElementById('qtErr').textContent);

  // ── 단계를 누르면 목록 + 그 단계가 켜짐
  const LISTS = {
    PO: [ { dt: '20260922', prodCd: '1000719149', prodNm: '하이웨스트 베이글박스', spec: '130*100*115mm', partyNm: '선피앤피', qty: 50, qty2: 50, docNo: '0004', note: '미입고' },
          { dt: '20260922', prodCd: '1000764840', prodNm: '칵테일 냅킨', spec: '흰색', partyNm: '', qty: 32, qty2: 32, docNo: '0002', note: '미입고' } ],
    A: [ { quoteDt: '20260928', docNo: 'Konet260928-02', recvNm: '삼성웰스토리', mgrNm: '이성열', amt: 44750, statGb: 'A', submitDt: '', adoptDt: '20260929', saleCnt: 0 },
         { quoteDt: '20260918', docNo: 'Konet260918-01', recvNm: '삼성웰스토리', mgrNm: '최동준', amt: 57000, statGb: 'A', submitDt: '', adoptDt: '20260929', saleCnt: 1, saleAmt: 62700, saleLastDt: '20261003' } ],
    SALE: []
  };
  w = make(STAT, LISTS); await tick();
  const d2 = w.document;
  d2.querySelectorAll('#poSteps .step')[1].click(); await tick();
  t('② 누르면 그 칸이 켜진다', d2.querySelectorAll('#poSteps .step')[1].classList.contains('on'));
  t('목록 제목 「발주 ▸ 발주서 등록」', /발주 ▸ 발주서 등록/.test(d2.getElementById('lTitle').textContent), d2.getElementById('lTitle').textContent);
  t('목록 2줄', d2.querySelectorAll('#lBody tr').length === 2);
  t('거래처 빈 줄은 「미정」', /미정/.test(d2.querySelectorAll('#lBody tr')[1].textContent));
  t('머리 열 = 미입고(잔량)', /미입고\(잔량\)/.test(d2.getElementById('lHead').textContent));
  d2.querySelectorAll('#lBody tr')[0].click();
  t('발주 줄을 누르면 발주서 관리', w.__menu[w.__menu.length - 1] === 'poReg', w.__menu.join(','));

  d2.querySelectorAll('#qtSteps .step')[2].click(); await tick();
  const ar = d2.querySelectorAll('#lBody tr');
  t('채택 목록 2줄', ar.length === 2);
  t('판매 전 줄은 「판매 전」', /판매 전/.test(ar[0].textContent));
  t('판매된 줄은 💰 1건', /💰 1건/.test(ar[1].textContent), ar[1].textContent);
  ar[0].click();
  t('판매 전 채택 줄 → 판매 등록 화면', w.__menu[w.__menu.length - 1] === 'salesreg', w.__menu.join(','));
  ar[1].click();
  t('판매된 채택 줄 → 견적서 관리', w.__menu[w.__menu.length - 1] === 'quoteMng', w.__menu.join(','));
  t('견적 쪽을 누르면 발주 칸은 꺼진다', !d2.querySelector('#poSteps .step.on'));

  d2.querySelectorAll('#qtSteps .step')[3].click(); await tick();
  t('판매등록 0건 안내문', /판매 등록 ▸ \[📄 견적서\]/.test(d2.getElementById('lBody').textContent));

  // ── 빠르게 두 단계를 눌러 옛 응답이 늦게 와도 덮지 않는다
  let w3 = make(STAT, LISTS); await tick();
  let release; const slow = new Promise(r => release = r);
  const orig = w3.fetch;
  w3.fetch = function (url, opt) {
    if (/stage=PO\b/.test(opt.body || '')) return slow.then(() => orig(url, opt));
    return orig(url, opt);
  };
  w3.document.querySelectorAll('#poSteps .step')[1].click();     // PO — 늦게 온다
  w3.document.querySelectorAll('#qtSteps .step')[2].click();     // A — 먼저 온다
  await tick(); release(); await tick(); await tick();
  t('늦게 온 옛 응답이 새 목록을 덮지 않는다', /견적 ▸ 채택/.test(w3.document.getElementById('lTitle').textContent) && /Konet260928-02/.test(w3.document.getElementById('lBody').textContent),
    w3.document.getElementById('lTitle').textContent);

  // ── 한쪽 집계가 실패해도 다른 쪽은 보인다
  let w4 = make({ poErr: 'Invalid object name TBL_PO_REQ', quote: STAT.quote }); await tick();
  t('발주 실패 → 안내문 + 발주 칸 없음', /TBL_PO_REQ/.test(w4.document.getElementById('poErr').textContent) && w4.document.querySelectorAll('#poSteps .step').length === 0);
  t('발주 실패해도 견적 4칸은 그대로', w4.document.querySelectorAll('#qtSteps .step').length === 4);
  let w5 = make({ po: STAT.po, quoteErr: 'Invalid column name QUOTE_SEQ' }); await tick();
  t('견적 실패 → DDL 안내', /20261006_quote_sale_link/.test(w5.document.getElementById('qtErr').textContent));

  // ── 기간 단추
  let w6 = make(STAT); await tick();
  w6.document.querySelectorAll('.bar .btn')[2].click(); await tick();   // 1년
  const fr = w6.document.getElementById('fr').value, to = w6.document.getElementById('to').value;
  t('[1년] = 12개월 범위', (+to.slice(0, 4)) - (+fr.slice(0, 4)) === 1 && to.slice(5) === fr.slice(5), fr + '~' + to);
  t('[1년] 누르면 다시 센다', w6.__calls.filter(c => c.url.indexOf('pipelineStat') >= 0).length === 2);

  // ── 메뉴를 못 찾으면 알림
  let w7 = make(STAT); await tick();
  Object.defineProperty(w7, 'parent', { value: { document: { querySelector: () => null } } });
  w7.eval('openMenu("nothing")');
  t('메뉴를 못 찾으면 ui-message 알림', /메뉴에서 찾지 못했습니다/.test(w7.__alert || ''));

  // ── [2026-12-08] 대시보드 모양 — 요약 카드 6 · 그래프 · 오늘 처리할 업무 목록
  let w8 = make(STAT, LISTS);
  const t8 = new Date(), ms8 = [];
  for (let k = 5; k >= 0; k--) { const d = new Date(t8.getFullYear(), t8.getMonth() - k, 1); ms8.push(d.getFullYear() + ('0' + (d.getMonth() + 1)).slice(-2)); }
  const CH = { data: [ { ym: ms8[5], dcNm: '오산센터', saleAmt: 300000000, costAmt: 210000000 }, { ym: ms8[5], dcNm: '광주', saleAmt: 100000000, costAmt: 70000000 },
                       { ym: ms8[4], dcNm: '오산센터', saleAmt: 200000000, costAmt: 150000000 }, { ym: ms8[4], dcNm: '반품만', saleAmt: -5000000, costAmt: 0 },
                       { ym: '200001', dcNm: '옛날', saleAmt: 999, costAmt: 1 } ] };
  const WK = { today: '20261208', lastYm: '202611', thisYm: '202612', unmatched: { last: { cnt: 2, amt: 174800 }, this: { cnt: 0 } }, misc: { unmapped: 0, qtOld: 43, qtAdoptWait: 10 },
               recv: { bad: 60, badCnt: 4, badAmt: 2641540, warn: 30, warnCnt: 13, warnAmt: 18108880, recvCnt: 33, recvAmt: 3399444981 }, closing: { lastClosed: false, open: ['202610', '202611'], rcvUsed: false } };
  const WSH = { today: '20261208', prevDt: '20261208', tomorrow: '20261209', ship: [ { dt: '20261208', qty: 238, items: 96, zones: 20 } ] };
  const orig8 = w8.fetch;
  w8.fetch = function (url, opt) {
    const j = url.indexOf('selectSalesChart') >= 0 ? CH : url.indexOf('pipelineWorkShip') >= 0 ? WSH : url.indexOf('pipelineWork.do') >= 0 ? WK : null;
    if (j) { w8.__calls.push({ url: url, body: opt && opt.body }); return Promise.resolve({ ok: true, json: () => Promise.resolve(j) }); }
    return orig8(url, opt);
  };
  w8.eval('load()'); await tick(); await tick();
  const d8 = w8.document, kp8 = d8.querySelectorAll('#kpis .kp'), kv = i => kp8[i].querySelector('.kv').textContent, ks = i => kp8[i].querySelector('.ks').textContent;
  t('요약 카드 6칸', kp8.length === 6, kp8.length);
  t('이전 출고 238 BOX · 품목 96', /^238BOX/.test(kv(0)) && /품목 96/.test(ks(0)), kv(0));
  t('당일 출고 자료 없으면 「없음」', /없음/.test(kv(1)) && kp8[1].classList.contains('off'), kv(1));
  t('받을 돈 합계 · 거래처 33곳', /3,399,444,981/.test(kv(2)) && /33곳/.test(ks(2)));
  t('미수 60일 넘음 4곳 — 빨강', /^4곳/.test(kv(3)) && kp8[3].classList.contains('bad') && /60일/.test(kp8[3].querySelector('.kt').textContent));
  t('미입고 발주서 4장 · 미입고 수량', /^4장/.test(kv(4)) && /60,242/.test(ks(4)), kv(4) + ' / ' + ks(4));
  t('답 기다리는 견적 10건', /^10건/.test(kv(5)), kv(5));
  kp8[4].click(); await tick();
  t('미입고 발주서 카드 → 아래 목록(발주서 등록)', /발주 ▸ 발주서 등록/.test(d8.getElementById('lTitle').textContent));
  const bg = d8.querySelectorAll('#mBars .bg');
  t('막대 6달', bg.length === 6, bg.length);
  t('마지막 달 매출 4억 = 80%(맨 위 눈금 5억)', parseFloat(bg[5].querySelector('.b1').style.height) === 80, bg[5].querySelector('.b1').style.height);
  t('마지막 달 매입 2.8억 = 56%', parseFloat(bg[5].querySelector('.b2').style.height) === 56, bg[5].querySelector('.b2').style.height);
  t('자료 없는 달은 높이 0', parseFloat(bg[0].querySelector('.b1').style.height) === 0);
  t('세로축 눈금 5개 · 맨 위 50,000(만원)', d8.querySelectorAll('#mBars .by span').length === 5 && /50,000/.test(d8.querySelector('#mBars .by').textContent), d8.querySelector('#mBars .by').textContent);
  t('기간 밖 달은 안 센다', !/옛날/.test(d8.getElementById('dcDonut').textContent));
  const dl = d8.querySelectorAll('#dcDonut .dl div');
  t('도넛 범례 2곳(음수 출고장 제외) · 큰 순', dl.length === 2 && /오산센터/.test(dl[0].textContent) && /83.3%/.test(dl[0].textContent), d8.getElementById('dcDonut').textContent);
  t('도넛 가운데 = 매출 합(반품 포함) 6.0억', /6억|5.9억|6.0억/.test(d8.querySelector('#dcDonut svg').textContent), d8.querySelector('#dcDonut svg').textContent);
  t('그래프는 최근 6개월로 묻는다', w8.__calls.some(c => c.url.indexOf('selectSalesChart') >= 0 && c.body.indexOf('fromDt=' + ms8[0].slice(0, 4) + '-' + ms8[0].slice(4)) >= 0));
  const wt8 = d8.querySelectorAll('#wGrid .wt');
  t('오늘 처리할 업무 10줄(월 마감 묶음 없음) · 줄마다 아이콘', wt8.length === 10 && d8.querySelectorAll('#wGrid .wt .wi').length === 10 && !/마감 확정|미확정/.test(d8.getElementById('wGrid').textContent), wt8.length);
  t('업무 줄 색 — 출고미상(지난달) 빨강 · 미매핑 없음 초록', wt8[2].classList.contains('bad') && wt8[4].classList.contains('ok'));
  t('접기 단추는 없다', !d8.getElementById('wFold'));
  // ── 업무 줄을 누르면 그 내용이 아래 목록에 (2026-12-08) — 출고미상 두 달 · 품목코드 미매핑
  {
    const UM = { data: [{ dlvDt: '20261112', dcNm: '오산센터', itemCd: '1000719149', itemNm: '하이웨스트 베이글박스', settleQty: 10, salesAmt: 120000 },
                        { dlvDt: '20261120', dcNm: '평택물류센터', itemCd: '1000764840', itemNm: '칵테일 "냅킨"', settleQty: 2.5, salesAmt: 54800 }] };
    const XA = { data: [{ matchWhy: '① 미매핑', extItemCd: 'X001', extItemNm: '새 품목', vendorNm: '광주', lastDt: '20261205', useQty: '3', remark: '상품마스터에 없는 코드입니다 — 우리 품목에 연결하세요' },
                        { matchWhy: '① 재집계 대기', extItemCd: 'X002', extItemNm: '있는 품목', vendorNm: '용인', lastDt: '20261201', useQty: '1', remark: '재집계만' },
                        { matchWhy: '② 단가 이탈', extItemCd: 'X003', extItemNm: '다른 것' }] };
    const w11 = make(STAT, { S: [] }); const o11 = w11.fetch; let umHold = null;
    w11.fetch = function (url, opt) {
      const j = url.indexOf('selectClosingUnmatched') >= 0 ? ((opt.body || '').indexOf('2026-11') >= 0 ? UM : { data: [] })
              : url.indexOf('xrefAudit') >= 0 ? XA : url.indexOf('selectSalesChart') >= 0 ? CH : url.indexOf('pipelineWorkShip') >= 0 ? WSH : url.indexOf('pipelineWork.do') >= 0 ? WK : null;
      if (!j) return o11(url, opt);
      w11.__calls.push({ url: url, body: opt && opt.body });
      if (umHold && url.indexOf('selectClosingUnmatched') >= 0) return new Promise(res => umHold.push(() => res({ ok: true, json: () => Promise.resolve(j) })));
      return Promise.resolve({ ok: true, json: () => Promise.resolve(j) });
    };
    // 부모 셸 — 매출내역 메뉴·기간 칸·함수
    const pd = new JSDOM('<a class="mi" data-key="outHist"></a><a class="mi" data-key="xrefAudit"></a><a class="mi" data-key="closeSales"></a><input id="slsFrom"><input id="slsTo">').window.document;
    const plog = [];
    pd.querySelectorAll('a.mi').forEach(a => a.click = () => w11.__menu.push(a.getAttribute('data-key')));
    Object.defineProperty(w11, 'parent', { value: { document: pd, logiGo: (k) => plog.push('go:' + k), ohTab: (t0) => plog.push('tab:' + t0), ohQuery: () => plog.push('query:' + pd.getElementById('slsFrom').value + '~' + pd.getElementById('slsTo').value), ohRangeSync: () => plog.push('sync') }, configurable: true });
    w11.eval('load()'); await tick(); await tick();
    const d11 = w11.document, wts = () => d11.querySelectorAll('#wGrid .wt');
    t('출고미상 두 줄 · 미매핑 줄에 목록 열쇠', wts()[2].getAttribute('data-wk') === 'UM|' + WK.lastYm && wts()[3].getAttribute('data-wk') === 'UM|' + WK.thisYm && wts()[4].getAttribute('data-wk') === 'XR|', wts()[2].getAttribute('data-wk'));
    w11.__menu.length = 0; wts()[2].click(); await tick();
    t('출고미상(지난달) 줄 → 화면을 옮기지 않고 아래 목록', w11.__menu.length === 0 && /정산서 출고미상 ▸ 2026년 11월/.test(d11.getElementById('lTitle').textContent), d11.getElementById('lTitle').textContent);
    t('그 달로 묻는다(ym=2026-11)', w11.__calls.some(c => c.url.indexOf('selectClosingUnmatched') >= 0 && c.body === 'ym=2026-11'));
    const r11 = d11.querySelectorAll('#lBody tr');
    t('출고미상 2줄 · 합계 174,800원', r11.length === 2 && /2줄/.test(d11.getElementById('lCnt').textContent) && /174,800원/.test(d11.getElementById('lCnt').textContent), d11.getElementById('lCnt').textContent);
    t('줄 = 납품일자·출고장·품목·정산수량·금액', /2026-11-12/.test(r11[0].textContent) && /오산센터/.test(r11[0].textContent) && /120,000/.test(r11[0].textContent) && /2\.5/.test(r11[1].textContent), r11[1].textContent);
    t('품목명의 따옴표는 글자로', r11[1].innerHTML.indexOf('&quot;냅킨&quot;') >= 0 || /"냅킨"/.test(r11[1].textContent));
    t('누른 줄에 표시(sel) 하나', d11.querySelectorAll('#wGrid .wt.sel').length === 1 && wts()[2].classList.contains('sel'));
    t('단계 칸 강조는 풀린다', d11.querySelectorAll('.step.on, .chip.on').length === 0);
    r11[0].click();
    t('목록 줄 → 매출내역 ④ 정산서 원본, 그 달 기간으로 조회', plog.join(' ') === 'go:outHist sync tab:settle query:2026-11-01~2026-11-30', plog.join(' '));
    wts()[3].click(); await tick();
    t('이번 달(없음) 줄 → 「모두 출고와 맞습니다」', /2026년 12월/.test(d11.getElementById('lTitle').textContent) && /모두 출고와 맞습니다/.test(d11.getElementById('lBody').textContent) && /0줄/.test(d11.getElementById('lCnt').textContent));
    wts()[4].click(); await tick();
    const x11 = d11.querySelectorAll('#lBody tr');
    t('미매핑 줄 → ① 줄만 2품목(단가 이탈은 빼고)', /품목코드 미매핑/.test(d11.getElementById('lTitle').textContent) && x11.length === 2 && /2품목/.test(d11.getElementById('lCnt').textContent) && !/X003/.test(d11.getElementById('lBody').textContent), x11.length);
    t('미매핑 줄 = 구분·코드·출고장·마지막 출고', /미매핑/.test(x11[0].textContent) && /X001/.test(x11[0].textContent) && /광주/.test(x11[0].textContent) && /2026-12-05/.test(x11[0].textContent) && /재집계 대기/.test(x11[1].textContent));
    w11.__menu.length = 0; x11[0].click();
    t('미매핑 목록 줄 → 품목코드(매핑) 화면', w11.__menu.join() === 'xrefAudit', w11.__menu.join());
    // 새로 세면(다시 보일 때) 떠 있던 업무 목록도 다시 읽는다 · 표시는 남는다
    const before = w11.__calls.filter(c => c.url.indexOf('xrefAudit') >= 0).length;
    w11.eval('load()'); await tick(); await tick();
    t('새로 세면 떠 있던 목록을 다시 읽는다', w11.__calls.filter(c => c.url.indexOf('xrefAudit') >= 0).length === before + 1 && d11.querySelectorAll('#lBody tr').length === 2);
    t('다시 그려도 표시(sel)는 미매핑 줄에', d11.querySelectorAll('#wGrid .wt.sel').length === 1 && wts()[4].classList.contains('sel'));
    // 늦게 온 옛 응답은 버린다 — 출고미상을 누르고 답이 오기 전에 미매핑을 누름
    umHold = []; wts()[2].click(); wts()[4].click(); await tick();
    umHold.forEach(f => f()); umHold = null; await tick();
    t('늦게 온 출고미상 응답이 미매핑 목록을 덮지 않는다', /품목코드 미매핑/.test(d11.getElementById('lTitle').textContent) && /X001/.test(d11.getElementById('lBody').textContent) && !/오산센터/.test(d11.getElementById('lBody').textContent));
    // 단계 목록을 누르면 업무 표시는 풀린다
    w11.eval("list('S')"); await tick();
    t('단계를 누르면 업무 줄 표시가 풀린다', d11.querySelectorAll('#wGrid .wt.sel').length === 0 && /견적 ▸/.test(d11.getElementById('lTitle').textContent));
    // 매출내역 메뉴가 없는 사용자 — 매출마감으로
    Object.defineProperty(w11, 'parent', { value: { document: new JSDOM('<a class="mi" data-key="closeSales"></a>').window.document }, configurable: true });
    w11.parent.document.querySelector('a.mi').click = () => w11.__menu.push('closeSales');
    w11.__menu.length = 0; w11.eval("goSettle('202611')");
    t('매출내역 메뉴가 없으면 매출마감으로', w11.__menu.join() === 'closeSales', w11.__menu.join());
    // 조회 실패
    w11.fetch = function (url, opt) { return url.indexOf('selectClosingUnmatched') >= 0 ? Promise.reject(new Error('끊김')) : o11(url, opt); };
    w11.eval("workList('UM','202611')"); await tick();
    t('조회 실패 → 빨간 안내', /조회 오류 — 끊김/.test(d11.getElementById('lBody').textContent));
  }
  // ── 나머지 업무 줄(출고·수금·영업 후속)도 누르면 아래 목록에 (2026-12-08)
  {
    const SHIP = { data: [
      { shpoutDt: '20261208', itemCd: 'A1', itemNm: '종이컵', labelQty: 100, curQty: 90, dcNm: '오산', inwh: '1입고장', zone: 'Z1', dlvGb: '' },
      { shpoutDt: '2026-12-08', itemCd: 'A1', itemNm: '종이컵', labelQty: 38.5, curQty: 0, dcNm: '평택', inwh: '', zone: '직송', dlvGb: '' },
      { shpoutDt: '20261208', itemCd: '', itemNm: '코드 없는 것', labelQty: null, curQty: 99.5, dcNm: '', inwh: '', zone: '', dlvGb: '' },
      { shpoutDt: '20261208', itemCd: 'A9', itemNm: '반품', labelQty: -5, curQty: 5, dcNm: '오산', inwh: '', zone: '', dlvGb: '' },
      { shpoutDt: '20261209', itemCd: 'B1', itemNm: '내일 것', labelQty: 74, curQty: 74, dcNm: '광주', inwh: '', zone: '', dlvGb: '' } ] };
    const BAL = { data: [
      { custCd: 'C1', custNm: '가나상사', ym: '202609', saleAmt: 1000000, saleDcAmt: 0, rcvAmt: 0, lastSaleDt: '20260910', lastRcvDt: '' },          // 89일 — bad
      { custCd: 'C1', custNm: '가나상사', ym: '202610', saleAmt: 500000, saleDcAmt: 50000, rcvAmt: 0, lastSaleDt: '20260905', lastRcvDt: '' },
      { custCd: 'C2', custNm: '다라유통', ym: '202611', saleAmt: 3000000, saleDcAmt: 0, rcvAmt: 1000000, lastSaleDt: '20261125', lastRcvDt: '2026-11-01' }, // 37일 — warn
      { custCd: 'C3', custNm: '마바식품', ym: '202612', saleAmt: 700000, saleDcAmt: 0, rcvAmt: 0, lastSaleDt: '20261203', lastRcvDt: '' },           // 5일
      { custCd: 'C4', custNm: '다 받은 곳', ym: '202611', saleAmt: 100, saleDcAmt: 0, rcvAmt: 100, lastSaleDt: '20260101', lastRcvDt: '20260102' },
      { custCd: 'C3', custNm: '마바식품', ym: '202701', saleAmt: 9999999, saleDcAmt: 0, rcvAmt: 0, lastSaleDt: '20270105', lastRcvDt: '' },           // 기준월 뒤 — 뺀다
      { custCd: '', custNm: '코드 없음', ym: '202611', saleAmt: 5, saleDcAmt: 0, rcvAmt: 0, lastSaleDt: '20261101', lastRcvDt: '' } ] };
    const QS = [ { quoteSeq: 1, docNo: 'Q-NEW', quoteDt: '20261201', recvNm: '새 견적', amt: 100, statGb: 'S', submitDt: '20261201', saleCnt: 0 },
                 { quoteSeq: 2, docNo: 'Q-OLD2', quoteDt: '20261101', recvNm: '오래된 것 2', amt: 200, statGb: 'S', submitDt: '2026-11-24', saleCnt: 0 },   // 딱 14일 전 — 든다
                 { quoteSeq: 3, docNo: 'Q-OLD1', quoteDt: '20261001', recvNm: '오래된 것 1', amt: 300, statGb: 'S', submitDt: '20261005', saleCnt: 0 },
                 { quoteSeq: 4, docNo: 'Q-NOSUB', quoteDt: '20260901', recvNm: '제출일 없음', amt: 1, statGb: 'S', submitDt: '', saleCnt: 0 } ];
    const QA = [ { quoteSeq: 5, docNo: 'A-WAIT', quoteDt: '20261110', recvNm: '판매 전', amt: 500, statGb: 'A', submitDt: '20261110', adoptDt: '20261112', saleCnt: 0 },
                 { quoteSeq: 6, docNo: 'A-SOLD', quoteDt: '20261111', recvNm: '판매됨', amt: 600, statGb: 'A', submitDt: '20261111', adoptDt: '20261112', saleCnt: 1, saleAmt: 600, saleLastDt: '20261120' } ];
    const WK2 = JSON.parse(JSON.stringify(WK)); WK2.recv = { bad: 60, badCnt: 1, badAmt: 1450000, warn: 30, warnCnt: 2, warnAmt: 3450000, recvCnt: 3, recvAmt: 4150000 };
    const WSH2 = { today: '20261208', prevDt: '20261208', tomorrow: '20261209', ship: [{ dt: '20261208', qty: 238, items: 2, zones: 3 }, { dt: '20261209', qty: 74, items: 1, zones: 1 }] };
    const w12 = make(STAT, { S: QS, A: QA }); const o12 = w12.fetch;
    w12.fetch = function (url, opt) {
      const j = url.indexOf('selectShipoutMst') >= 0 ? SHIP : url.indexOf('selectCustBalance') >= 0 ? BAL
              : url.indexOf('selectSalesChart') >= 0 ? CH : url.indexOf('pipelineWorkShip') >= 0 ? WSH2 : url.indexOf('pipelineWork.do') >= 0 ? WK2 : null;
      if (!j) return o12(url, opt);
      w12.__calls.push({ url: url, body: opt && opt.body });
      return Promise.resolve({ ok: true, json: () => Promise.resolve(j) });
    };
    const pd12 = new JSDOM(['shipstatus2', 'custbal', 'quoteMng', 'salesreg'].map(k => '<a class="mi" data-key="' + k + '"></a>').join('')).window.document;
    pd12.querySelectorAll('a.mi').forEach(a => a.click = () => w12.__menu.push(a.getAttribute('data-key')));
    Object.defineProperty(w12, 'parent', { value: { document: pd12 }, configurable: true });
    w12.eval('load()'); await tick(); await tick();
    const d12 = w12.document, W12 = () => d12.querySelectorAll('#wGrid .wt'), LB = () => d12.getElementById('lBody'), LT = () => d12.getElementById('lTitle').textContent, LC = () => d12.getElementById('lCnt').textContent;
    t('업무 10줄 모두 목록 열쇠가 있다', d12.querySelectorAll('#wGrid .wt[data-wk]').length === 10, d12.querySelectorAll('#wGrid .wt[data-wk]').length);
    const keys12 = Array.prototype.map.call(W12(), e => e.getAttribute('data-wk')).join(' ');
    t('열쇠 = 출고 2 · 매출정산 3 · 수금 3 · 영업 2', keys12 === 'SH|20261208 SH|20261209 UM|202611 UM|202612 XR| RC|bad RC|warn RC|all QO| QA|', keys12);
    // 출고
    w12.__menu.length = 0; W12()[0].click(); await tick();
    t('이전 출고 줄 → 화면을 옮기지 않고 그 날 납기수량 목록', w12.__menu.length === 0 && /출고 ▸ 2026-12-08 납기수량/.test(LT()), LT());
    t('그 하루로 묻는다', w12.__calls.some(c => c.url.indexOf('selectShipoutMst') >= 0 && c.body === 'shpoutDtFrom=20261208&shpoutDtTo=20261208'));
    let r12 = LB().querySelectorAll('tr');
    t('품목 2줄(같은 코드는 합침 · 0 이하·다른 날은 뺌) · 합계 238 BOX', r12.length === 2 && /2품목/.test(LC()) && /합계 238 BOX/.test(LC()), LC() + ' / ' + r12.length);
    t('큰 순 — 종이컵 138.5(라벨수량) · 출고장 둘(직송 표시)', /A1/.test(r12[0].textContent) && /138\.5/.test(r12[0].textContent) && /오산1입고장, 평택 직송/.test(r12[0].textContent), r12[0].textContent);
    t('라벨수량 없는 옛 줄은 수량 · 코드 없으면 품목명 · 출고장 미배정', /코드 없는 것/.test(r12[1].textContent) && /99\.5/.test(r12[1].textContent) && /미배정/.test(r12[1].textContent), r12[1].textContent);
    r12[0].click(); t('출고 목록 줄 → 납기출고현황표', w12.__menu.join() === 'shipstatus2', w12.__menu.join());
    W12()[1].click(); await tick();
    t('당일 출고 줄 → 내일 날짜 것만', /2026-12-09/.test(LT()) && LB().querySelectorAll('tr').length === 1 && /B1/.test(LB().textContent) && /합계 74 BOX/.test(LC()), LC());
    const nShip = w12.__calls.filter(c => c.url.indexOf('selectShipoutMst') >= 0).length;
    w12.eval("workList('SH','')"); await tick();
    t('날짜 없는 출고 줄은 서버에 묻지 않는다(빈 기간 = 전체)', w12.__calls.filter(c => c.url.indexOf('selectShipoutMst') >= 0).length === nShip && /출고일자를 알 수 없습니다/.test(LB().textContent));
    // 수금
    w12.__menu.length = 0; W12()[5].click(); await tick();
    r12 = LB().querySelectorAll('tr');
    t('미수 60일 넘음 → 1곳 · 합계 1,450,000원(달 누계 · 할인 뺌)', w12.__menu.length === 0 && /미수 60일 넘음/.test(LT()) && r12.length === 1 && /1곳/.test(LC()) && /1,450,000원/.test(LC()), LT() + ' / ' + LC());
    t('경과 = 오늘 − 마지막 매출일(수금 없음) 89일', /가나상사/.test(r12[0].textContent) && /89일/.test(r12[0].textContent) && /없음/.test(r12[0].textContent), r12[0].textContent);
    W12()[6].click(); await tick(); r12 = LB().querySelectorAll('tr');
    t('미수 30일 넘음 → 2곳 · 오래된 순 · 수금일이 있으면 수금일부터(37일)', r12.length === 2 && /가나상사/.test(r12[0].textContent) && /다라유통/.test(r12[1].textContent) && /37일/.test(r12[1].textContent) && /3,450,000원/.test(LC()), LC() + ' / ' + (r12[1] && r12[1].textContent));
    W12()[7].click(); await tick(); r12 = LB().querySelectorAll('tr');
    t('받을 돈 있는 거래처 → 3곳 · 금액 큰 순 · 기준월 뒤·코드 없는 줄·다 받은 곳은 뺌', r12.length === 3 && /다라유통/.test(r12[0].textContent) && /마바식품/.test(r12[2].textContent) && /700,000/.test(r12[2].textContent) && /4,150,000원/.test(LC()) && !/다 받은 곳|코드 없음/.test(LB().textContent), LC());
    t('수금 숫자가 위 줄 값과 같다(1 · 2 · 3곳)', /^1곳/.test(W12()[5].querySelector('.vv').textContent) && /^2곳/.test(W12()[6].querySelector('.vv').textContent) && /^3곳/.test(W12()[7].querySelector('.vv').textContent));
    w12.__menu.length = 0; r12[0].click(); t('수금 목록 줄 → 거래처별 채권·채무', w12.__menu.join() === 'custbal', w12.__menu.join());
    // 영업 후속
    w12.__menu.length = 0; W12()[8].click(); await tick(); r12 = LB().querySelectorAll('tr');
    t('답 없는 견적 → 기간 없이 제출완료만 묻는다', w12.__menu.length === 0 && w12.__calls.some(c => c.url.indexOf('pipelineList') >= 0 && c.body === 'stage=S'));
    t('제출일이 14일 전 이전인 것만 2건 · 오래된 것부터(제출일 없는 것·새 것은 뺌)', /제출 후 14일 넘게 답 없는 견적/.test(LT()) && r12.length === 2 && /Q-OLD1/.test(r12[0].textContent) && /Q-OLD2/.test(r12[1].textContent) && /2건/.test(LC()), LC() + ' / ' + LB().textContent.slice(0, 80));
    r12[0].click(); t('견적 목록 줄 → 견적서 관리', w12.__menu.join() === 'quoteMng', w12.__menu.join());
    w12.__menu.length = 0; W12()[9].click(); await tick(); r12 = LB().querySelectorAll('tr');
    t('채택됐는데 판매 전 → 판매 없는 채택만 1건', /채택됐는데 판매 전/.test(LT()) && w12.__calls.some(c => c.body === 'stage=A') && r12.length === 1 && /A-WAIT/.test(r12[0].textContent) && /판매 전/.test(r12[0].textContent));
    r12[0].click(); t('판매 전 목록 줄 → 판매 등록', w12.__menu.join() === 'salesreg', w12.__menu.join());
    t('누른 줄 표시는 마지막 줄 하나', d12.querySelectorAll('#wGrid .wt.sel').length === 1 && W12()[9].classList.contains('sel'));
    // 맨 위 요약 카드 넷도 같은 목록으로 (2026-12-08 「맨 위 요약 카드도 같은 방식으로」)
    const KP = () => d12.querySelectorAll('#kpis .kp');
    w12.__menu.length = 0; KP()[0].click(); await tick();
    t('이전 출고 카드 → 화면을 옮기지 않고 그 날 품목 목록 · 같은 줄에 표시', w12.__menu.length === 0 && /출고 ▸ 2026-12-08 납기수량/.test(LT()) && /합계 238 BOX/.test(LC()) && W12()[0].classList.contains('sel'), LT() + ' / ' + LC());
    KP()[1].click(); await tick();
    t('당일 출고 카드 → 내일 날짜 목록', /2026-12-09/.test(LT()) && /합계 74 BOX/.test(LC()) && W12()[1].classList.contains('sel'), LT());
    KP()[2].click(); await tick();
    t('받을 돈 카드 → 받을 돈 있는 거래처 3곳', w12.__menu.length === 0 && /받을 돈 있는 거래처/.test(LT()) && /3곳/.test(LC()) && W12()[7].classList.contains('sel'), LT() + ' / ' + LC());
    KP()[3].click(); await tick();
    t('미수 경과 카드 → 미수 60일 넘음 1곳', /미수 60일 넘음/.test(LT()) && /1곳/.test(LC()) && W12()[5].classList.contains('sel'), LT() + ' / ' + LC());
    KP()[4].click(); await tick();
    t('발주 카드는 종전대로 단계 목록 · 업무 줄 표시는 풀린다', /발주 ▸ 발주서 등록/.test(LT()) && d12.querySelectorAll('#wGrid .wt.sel').length === 0, LT());
    t('카드를 눌러도 메뉴는 한 번도 안 열렸다', w12.__menu.length === 0, w12.__menu.join());
    // 못 읽은 카드는 종전처럼 그 화면으로
    { const w14 = make(STAT); const o14 = w14.fetch;
      w14.fetch = function (url, opt) { const j = url.indexOf('pipelineWorkShip') >= 0 ? { today: '20261208', shipErr: 'x' } : url.indexOf('pipelineWork.do') >= 0 ? { today: '20261208', recvErr: 'x' } : null; return j ? Promise.resolve({ ok: true, json: () => Promise.resolve(j) }) : o14(url, opt); };
      const pd14 = new JSDOM('<a class="mi" data-key="shipstatus2"></a><a class="mi" data-key="custbal"></a>').window.document;
      pd14.querySelectorAll('a.mi').forEach(a => a.click = () => w14.__menu.push(a.getAttribute('data-key')));
      Object.defineProperty(w14, 'parent', { value: { document: pd14 }, configurable: true });
      w14.eval('load()'); await tick(); await tick();
      const k14 = w14.document.querySelectorAll('#kpis .kp'); k14[0].click(); k14[2].click(); k14[3].click();
      t('읽기 실패한 카드는 그 화면으로(출고 · 수금 둘)', w14.__menu.join() === 'shipstatus2,custbal,custbal', w14.__menu.join()); }
    // 빈 결과 안내
    const w13 = make(STAT, { S: [QS[0]], A: [QA[1]] }); const o13 = w13.fetch;
    w13.fetch = function (url, opt) { const j = url.indexOf('selectShipoutMst') >= 0 ? { data: [] } : url.indexOf('selectCustBalance') >= 0 ? { data: [] } : url.indexOf('pipelineWork.do') >= 0 ? WK2 : null; return j ? Promise.resolve({ ok: true, json: () => Promise.resolve(j) }) : o13(url, opt); };
    const b13 = () => w13.document.getElementById('lBody').textContent;
    w13.eval('load()'); await tick(); await tick();
    w13.eval("workList('SH','20261208')"); await tick(); t('출고 없는 날 안내', /2026-12-08 출고가 없습니다/.test(b13()), b13());
    w13.eval("workList('RC','bad')"); await tick(); t('미수 넘긴 곳 없음 안내', /60일을 넘긴 거래처가 없습니다/.test(b13()), b13());
    w13.eval("workList('RC','all')"); await tick(); t('받을 돈 없음 안내', /받을 돈이 있는 거래처가 없습니다/.test(b13()), b13());
    w13.eval("workList('QO','')"); await tick(); t('답 없는 견적 없음 안내', /14일 넘게 답이 없는 견적이 없습니다/.test(b13()), b13());
    w13.eval("workList('QA','')"); await tick(); t('판매 전 채택 없음 안내', /모두 판매로 이어졌습니다/.test(b13()), b13());
  }
  // 그래프 조회 실패 — 나머지는 그대로
  let w9 = make(STAT); const orig9 = w9.fetch;
  w9.fetch = function (url, opt) { return url.indexOf('selectSalesChart') >= 0 ? Promise.reject(new Error('x')) : orig9(url, opt); };
  w9.eval('load()'); await tick(); await tick();
  t('그래프 실패 → 안내문, 단계 칸은 그대로', /읽지 못했습니다/.test(w9.document.getElementById('mBars').textContent) && w9.document.querySelectorAll('#poSteps .step').length === 3);
  let w10 = make(STAT); await tick(); await tick();
  t('그래프 자료 0줄 → 「자료가 없습니다」', /자료가 없습니다/.test(w10.document.getElementById('mBars').textContent) && /자료가 없습니다/.test(w10.document.getElementById('dcDonut').textContent));

  console.log('진행 현황 시뮬 ' + ok + '/' + (ok + bad));
  process.exit(bad ? 1 : 0);
})();
