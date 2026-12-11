/* ============================================================================
   견적서 작성 — 품목 표 «작업용 엑셀» 받기 · 올리기 (2026-12-11)
   · 사용자 「이 포맷으로 엑셀 작업하고 이 화면으로 업로드 기능 그리고 이 내용을 다운로드 하는 기능」 → 「이 형식으로 다운로드해서 작업하는 기능 그리고 업로드 기능을 이야기함」
     — 화면의 품목 표(머리글 두 줄 · 칸 차례 그대로)를 엑셀로 받아 엑셀에서 고친 뒤 다시 이 화면에 올린다.
   · [📥 엑셀](quoteExcel.do)과 다르다 — 그쪽은 «거래처에 보내는 견적서 양식», 이쪽은 «품목 표 작업용»(원가·마진 칸까지).
   · 서버 무변경 — 받기·올리기 모두 화면에서(전역 XLSX = assets/vendor/xlsx-js-style). 올린 내용은 화면에만 들어가고 [💾 저장]을 눌러야 저장된다.

   ■ 시트 모양
     1행 = 안내 글 · 2~3행 = 머리글(화면과 같은 두 줄) · 4행 = 칸 이름표(숨김 — 올릴 때 어느 칸인지 이걸로 안다) · 5행부터 = 줄
     No 칸 : 숫자 = 품목 줄 · ↳ = 윗 품목의 MOQ 변형 줄 · ▸ = 윗줄의 품명비(동판·목형) 줄
       품명비 줄 = 규격 칸에 이름(동판비·목형비) · MOQ수량 칸에 수량 · 단가 칸에 단가 · 비고 칸에 갈래(원가 포함 / 별도 청구 / 적용 안 함)
     회색 칸 = 자동 계산(엑셀 수식 — 화면의 calcOf 와 같은 식). 올릴 때 읽지 않는다 — 화면이 다시 계산한다.
     보관 · 물류비 칸 = 수식이 들어 있으면 «자동», 숫자를 직접 적으면 «직접 입력»(화면의 노란 칸)으로 올라간다.
   ■ 올리기 = 지금 품목을 바꾸거나(기본) 밑에 추가 — 물어본다. 빈 화면이면 묻지 않는다. 잠긴 견적서는 못 올린다.
   ⚠화면 칸에 적어 둔 수식(=25000*2*3/9000 · calc.fx)은 엑셀에 «값»으로 나가고, 올리면 그 줄의 식은 없어진다(값은 그대로).
   ⚠quoteEdit.jsp 의 전역을 쓴다 : _lines · _cs · COST · n · gv · use2 · csSplit · csCents · csRate · blank · newCalc · calcOf · calcHasVal · calcHasFee · calcLineSync
     · storeAuto · lgFeeMan · feeSrcOf · varInh · moqRmkSync · renderLines · calc · undoReset · _alertBox · _confirmBox · _toast.  고치면 quoteEdit.jsp 의 ?v= 를 올릴 것.
   ============================================================================ */
(function (w) {
  'use strict';
  var USE_NM = { cost: '원가 포함', sub: '별도 청구', off: '적용 안 함' };
  function useOf(t) { t = String(t == null ? '' : t); return /원가/.test(t) ? 'cost' : (/별도/.test(t) ? 'sub' : 'off'); }
  function col(i) { var s = ''; i++; while (i > 0) { var m = (i - 1) % 26; s = String.fromCharCode(65 + m) + s; i = (i - m - 1) / 26; } return s; }
  function num(v) { if (typeof v === 'number') return isFinite(v) ? v : 0; var x = Number(String(v == null ? '' : v).replace(/[,\s원%]/g, '')); return isFinite(x) ? x : 0; }
  function str(v) { return String(v == null ? '' : v).trim(); }

  /* ── 칸 정의 : k = 이름표(올릴 때 쓰는 열쇠) · g = 윗줄 머리글(묶음) · t = 아랫줄 머리글 · w = 폭 · z = 숫자 꼴 · calc = 자동 계산 칸 ── */
  function layout() {
    var h2 = use2(), cs = csSplit() ? csCents() : null, p1 = (gv('p1') || '단가1'), p2 = (gv('p2') || '단가2');
    var c = [];
    var add = function (k, g, t, w0, z, calc) { c.push({ k: k, g: g, t: t, w: w0, z: z || '', calc: !!calc }); };
    add('no', 'No', '', 6); add('makerNm', '제조사', '', 12); add('prodNm', '품명', '', 30); add('spec', '규격', '', 24);
    add('moqQty', '배송', 'MOQ수량', 11, '#,##0'); add('buy', '배송', '단가', 11, '#,##0.00'); add('buyAmt', '배송', '금액', 13, '#,##0', true);
    add('boxQty', '견적서 줄', 'Box', 7, '#,##0'); add('qty', '견적서 줄', '수량', 10, '#,##0'); add('unit', '견적서 줄', '단위', 6);
    add('unitPrice', '견적서 줄', (h2 ? p1 + ' ' : '') + '단가', 11, '#,##0.00'); add('amt', '견적서 줄', '금액', 13, '#,##0', true);
    if (h2) { add('unitPrice2', '견적서 줄', p2 + ' 단가', 11, '#,##0.00'); add('amt2', '견적서 줄', '금액', 13, '#,##0', true); }
    add('box', '박스 입수량', '', 9, '#,##0');
    add('H', '구매', '구단(계산)', 11, '#,##0.00', true); add('I', '구매', '계', 12, '#,##0', true);
    add('trans', '구매', '운송', 9, '#,##0.00'); add('store', '구매', '보관', 9, '#,##0.00'); add('split', '구매', '소분', 9, '#,##0.00'); add('pack', '구매', '박스', 9, '#,##0.00');
    add('tgtAmt', '타겟 금액', '', 11, '#,##0'); add('target', '목표 마진율(%)', '', 9, '0.0');
    add('sell', '판매', '판매적용단가', 12, '#,##0.00', true); add('O', '판매', '계', 12, '#,##0', true);
    if (cs) {
      cs.forEach(function (cc, i) { add('P' + i, '물류비', cc.nm + ' ' + num(cc.rate) + '%', 11, '#,##0', true); });
      cs.forEach(function (cc, i) { add('Q' + i, '실 판매금액', cc.nm, 12, '#,##0', true); });
      cs.forEach(function (cc, i) { add('R' + i, '실 마진금액', cc.nm, 12, '#,##0', true); });
      cs.forEach(function (cc, i) { add('S' + i, '실 마진율', cc.nm, 9, '0.00%', true); });
    } else {
      add('lgFee', '물류비', '', 11, '#,##0'); add('Q', '실 판매금액', '', 12, '#,##0', true); add('R', '실 마진금액', '', 12, '#,##0', true); add('S', '실 마진율', '', 9, '0.00%', true);
    }
    add('need', '필요 판매단가', '', 11, '#,##0.00', true);
    add('remark', h2 ? '비고 (MOQ)' : '비고', '', 22);
    add('prodCd', '상품코드', '', 13); add('buyMemo', '단가 메모', '', 24);
    var ix = {}; c.forEach(function (x, i) { x.i = i; x.L = col(i); ix[x.k] = x; });
    return { cols: c, ix: ix, cs: cs, h2: h2 };
  }

  /* ── 받기 ── */
  var ST = {
    info: { font: { sz: 10, color: { rgb: '37475A' } }, alignment: { vertical: 'center', wrapText: true } },
    head: { font: { bold: true, sz: 10 }, fill: { fgColor: { rgb: 'FFF2CC' } }, alignment: { horizontal: 'center', vertical: 'center', wrapText: true }, border: bd('8A97A4') },
    headC: { font: { bold: true, sz: 10, color: { rgb: '5A6B7A' } }, fill: { fgColor: { rgb: 'E4E8EC' } }, alignment: { horizontal: 'center', vertical: 'center', wrapText: true }, border: bd('8A97A4') },
    cell: { font: { sz: 10 }, alignment: { vertical: 'center' }, border: bd('C9D3DC') },
    calc: { font: { sz: 10, color: { rgb: '5A6B7A' } }, fill: { fgColor: { rgb: 'F1F3F5' } }, alignment: { vertical: 'center' }, border: bd('C9D3DC') },
    auto: { font: { sz: 10, italic: true, color: { rgb: '7B8A98' } }, alignment: { vertical: 'center' }, border: bd('C9D3DC') },
    man: { font: { sz: 10 }, fill: { fgColor: { rgb: 'FFF9C4' } }, alignment: { vertical: 'center' }, border: bd('C9D3DC') },
    fee: { font: { sz: 10, color: { rgb: '0F6B5E' } }, fill: { fgColor: { rgb: 'EEF7F4' } }, alignment: { vertical: 'center' }, border: bd('C9D3DC') },
    key: { font: { sz: 8, color: { rgb: '9AA6B2' } } }
  };
  function bd(rgb) { var s = { style: 'thin', color: { rgb: rgb } }; return { top: s, bottom: s, left: s, right: s }; }
  /* ★숫자 꼴 = 0 은 안 보이게(셋째 칸을 비운다). 빈 숫자 칸을 글자 ''로 두면 엑셀 수식이 깨진다(''*3 = #VALUE! · ''>0 = 참) —
     그래서 빈 숫자 칸은 «숫자 0»을 적고 꼴로 감춘다. 올릴 때 0 은 빈 칸과 같게 읽는다. */
  function zf(z) { return z ? (z + ';-' + z + ';') : ''; }
  function sty(base, z, al) { var o = JSON.parse(JSON.stringify(base)); if (z) o.numFmt = zf(z); if (al) o.alignment.horizontal = al; return o; }

  /* 한 줄의 계산 칸 수식 — 화면 calcOf 와 같은 식. r = 엑셀 행 번호(1부터), feeRefs = 이 줄이 따르는 품명비 줄의 행 번호들 */
  function formulas(L, r, c, feeRefs) {
    var X = function (k) { return L.ix[k].L + r; };
    var f = {};
    var mode = _cs.mode, rate = (mode === 'center') ? num(csRate()) : (mode === 'direct' ? num(COST.dcRate) : 0);
    f.buyAmt = X('moqQty') + '*' + X('buy');
    f.amt = 'ROUND(' + X('qty') + '*' + X('unitPrice') + ',0)';
    if (L.h2) f.amt2 = 'ROUND(' + X('qty') + '*' + X('unitPrice2') + ',0)';
    var storeK = num(COST.storeFee) * num(COST.storePlt) * num(COST.storeMon);
    f.storeAuto = 'IF(AND(' + X('moqQty') + '>0,' + X('buy') + '>0),' + storeK + '/' + X('moqQty') + ',0)';
    var ex = (feeRefs || []).map(function (fr) { return 'IF(' + L.ix.remark.L + fr + '="' + USE_NM.cost + '",' + L.ix.buyAmt.L + fr + ',0)'; });
    var exPer = ex.length ? 'IF(' + X('moqQty') + '>0,(' + ex.join('+') + ')/' + X('moqQty') + ',0)' : '0';
    f.H = X('buy') + '+' + X('trans') + '+' + X('store') + '+' + X('split') + '+' + X('pack') + (ex.length ? '+' + exPer : '');
    f.I = X('H') + '*' + X('box');
    f.sell = X('unitPrice');
    f.O = X('sell') + '*' + X('box');
    var t = '(1+' + X('target') + '/100)';
    if (L.cs) {
      L.cs.forEach(function (cc, i) {
        f['P' + i] = X('O') + '*' + num(cc.rate) + '/100';
        f['Q' + i] = X('O') + '-' + X('P' + i);
        f['R' + i] = X('Q' + i) + '-' + X('I');
        f['S' + i] = 'IF(' + X('I') + '<>0,' + X('Q' + i) + '/' + X('I') + '-1,0)';
      });
      f.need = 'IF(AND(' + X('box') + '>0,' + X('target') + '>0),' + X('I') + '*' + t + '/(' + X('box') + '*(1-' + rate + '/100)),0)';
    } else {
      f.lgAuto = (mode === 'parcel') ? String(num(_cs.fee)) : (X('O') + '*' + rate + '/100');
      f.Q = X('O') + '-' + X('lgFee');
      f.R = X('Q') + '-' + X('I');
      f.S = 'IF(' + X('I') + '<>0,' + X('Q') + '/' + X('I') + '-1,0)';
      f.need = (lgFeeMan(c) || mode === 'parcel')
        ? 'IF(AND(' + X('box') + '>0,' + X('target') + '>0),(' + X('I') + '*' + t + '+' + X('lgFee') + ')/' + X('box') + ',0)'
        : 'IF(AND(' + X('box') + '>0,' + X('target') + '>0),' + X('I') + '*' + t + '/(' + X('box') + '*(1-' + rate + '/100)),0)';
    }
    return f;
  }

  function build() {
    var L = layout(), NC = L.cols.length, ws = {}, merges = [], rows = [];
    var put = function (r, ci, cell) { ws[col(ci) + r] = cell; };
    var modeNm = _cs.mode === 'center' ? ('센터배송 ' + (_cs.center || '') + ' ' + num(csRate()) + '%') : (_cs.mode === 'direct' ? ('DC ' + num(COST.dcRate) + '%') : ('직송 ' + num(_cs.fee) + '원/박스'));
    /* 1행 안내 */
    put(1, 0, { t: 's', s: ST.info, v: '견적서 품목 작업표 — ' + (gv('docNo') || '새 견적서') + (gv('recvNm') ? ' · ' + gv('recvNm') : '') + ' · ' + (L.h2 ? '단가 두 묶음' : '단가 하나') + ' · 물류비 ' + modeNm
      + '   |   No 칸 : 숫자 = 품목 · ↳ = 윗 품목의 MOQ 변형 줄 · ▸ = 윗줄의 품명비(규격 칸 = 이름 · MOQ수량 = 수량 · 단가 = 단가 · 비고 = 원가 포함/별도 청구/적용 안 함)'
      + '   |   회색 칸 = 자동 계산(올릴 때 읽지 않음) · 보관·물류비는 숫자를 직접 적으면 «직접 입력» · 4행(숨김)은 지우지 마세요' });
    merges.push({ s: { r: 0, c: 0 }, e: { r: 0, c: NC - 1 } }); rows[0] = { hpt: 44 };
    /* 2~3행 머리글 */
    for (var i = 0; i < NC; i++) {
      var x = L.cols[i], st = x.calc ? ST.headC : ST.head;
      if (!x.t) { put(2, i, { t: 's', v: x.g, s: st }); put(3, i, { t: 's', v: '', s: st }); merges.push({ s: { r: 1, c: i }, e: { r: 2, c: i } }); }
      else {
        var j = i; while (j + 1 < NC && L.cols[j + 1].g === x.g && L.cols[j + 1].t) j++;
        for (var k = i; k <= j; k++) { put(2, k, { t: 's', v: k === i ? x.g : '', s: ST.head }); put(3, k, { t: 's', v: L.cols[k].t, s: L.cols[k].calc ? ST.headC : ST.head }); }
        if (j > i) merges.push({ s: { r: 1, c: i }, e: { r: 1, c: j } });
        i = j;
      }
    }
    rows[1] = { hpt: 20 }; rows[2] = { hpt: 30 };
    /* 4행 이름표(숨김) */
    L.cols.forEach(function (x, i2) { put(4, i2, { t: 's', v: '#' + x.k, s: ST.key }); });
    rows[3] = { hpt: 12, hidden: true };

    /* 5행부터 — 먼저 줄마다 엑셀 행 번호를 정한다(수식이 품명비 줄을 가리켜야 해서) */
    var plan = [], r = 5, no = 0;
    _lines.forEach(function (l, li) {
      var c = l.calc || newCalc();
      var own = varInh(l) ? [] : (c.extras || []);
      var show = own.filter(function (x) { return str(x.nm) && (num(x.qty) > 0 || num(x.price) > 0 || (x.use && x.use !== 'off')); });
      if (!show.length && c.feeOpen && !varInh(l)) show = own.filter(function (x) { return str(x.nm); });   /* 화면에서 펼쳐 둔 빈 품명비 줄도 같이 — 엑셀에서 바로 적게 */
      var p = { l: l, c: c, row: r++, fees: show.map(function (x) { return { x: x, row: r++ }; }), no: l.variant ? '↳' : String(++no) };
      plan.push(p);
    });
    var parentPlan = null;
    plan.forEach(function (p) {
      var l = p.l, c = p.c, rr = p.row;
      if (!l.variant) parentPlan = p;
      var src = (varInh(l) && parentPlan) ? parentPlan : p;   /* 변형 줄이 제 품명비가 없으면 윗 품목 것을 따른다(화면 feeSrcOf 와 같다) */
      var f = formulas(L, rr, c, src.fees.map(function (q) { return q.row; }));
      var res = calcOf(l) || {};
      var val = {
        no: p.no, makerNm: l.makerNm || '', prodNm: l.prodNm || '', spec: l.spec || '',
        moqQty: num(c.moqQty), buy: num(c.buy), boxQty: (l.boxQty === '' || l.boxQty == null) ? '' : num(l.boxQty), qty: num(l.qty), unit: l.unit || '',
        unitPrice: num(l.unitPrice), unitPrice2: num(l.unitPrice2), box: num(c.box), trans: num(c.trans), split: num(c.split), pack: num(c.pack),
        tgtAmt: num(c.tgtAmt), target: num(c.target), remark: l.remark || '', prodCd: l.prodCd || '', buyMemo: c.buyMemo || ''
      };
      var cv = {   /* 계산 칸에 같이 적어 두는 값(엑셀이 다시 계산하기 전에도 보이게) */
        buyAmt: num(res.buyTotal), amt: Math.round(num(l.qty) * num(l.unitPrice)), amt2: Math.round(num(l.qty) * num(l.unitPrice2)),
        H: num(res.H), I: num(res.I), sell: num(l.unitPrice), O: num(res.O), Q: num(res.Q), R: num(res.R), S: num(res.S), need: (num(c.box) > 0 && num(c.target) > 0) ? num(res.need) : 0
      };
      (res.cents || []).forEach(function (cc, i3) { cv['P' + i3] = num(cc.P); cv['Q' + i3] = num(cc.Q); cv['R' + i3] = num(cc.R); cv['S' + i3] = num(cc.S); });
      L.cols.forEach(function (x, ci) {
        var k = x.k, cell;
        if (k === 'store') {
          cell = c.storeManual ? { t: 'n', v: num(c.store), s: sty(ST.man, x.z) } : { t: 'n', v: num(res.store), f: f.storeAuto, s: sty(ST.auto, x.z) };
        } else if (k === 'lgFee') {
          cell = lgFeeMan(c) ? { t: 'n', v: num(c.lgFee), s: sty(ST.man, x.z) } : { t: 'n', v: num(res.P), f: f.lgAuto, s: sty(ST.auto, x.z) };
        } else if (x.calc) {
          cell = { t: 'n', v: num(cv[k]), f: f[k], s: sty(ST.calc, x.z) };
        } else if (x.z) {
          var v = val[k];
          cell = { t: 'n', v: num(v), s: sty(ST.cell, x.z) };
        } else {
          cell = { t: 's', v: String(val[k] == null ? '' : val[k]), s: sty(ST.cell, '', (k === 'no' || k === 'unit' || k === 'makerNm') ? 'center' : '') };
        }
        put(rr, ci, cell);
      });
      /* 품명비 줄 */
      p.fees.forEach(function (q) {
        var x = q.x, fr = q.row;
        L.cols.forEach(function (cx, ci) {
          var k = cx.k, cell = cx.z ? { t: 'n', v: 0, s: sty(ST.fee, cx.z) } : { t: 's', v: '', s: sty(ST.fee) };
          if (k === 'no') cell = { t: 's', v: '▸', s: sty(ST.fee, '', 'center') };
          else if (k === 'prodNm') cell = { t: 's', v: '(품명비)', s: sty(ST.fee) };
          else if (k === 'spec') cell = { t: 's', v: String(x.nm || ''), s: sty(ST.fee) };
          else if (k === 'moqQty') cell = { t: 'n', v: num(x.qty), s: sty(ST.fee, '#,##0') };
          else if (k === 'buy') cell = { t: 'n', v: num(x.price), s: sty(ST.fee, '#,##0') };
          else if (k === 'buyAmt') cell = { t: 'n', v: num(x.qty) * num(x.price), f: L.ix.moqQty.L + fr + '*' + L.ix.buy.L + fr, s: sty(ST.fee, '#,##0') };
          else if (k === 'remark') cell = { t: 's', v: USE_NM[x.use] || USE_NM.off, s: sty(ST.fee) };
          put(fr, ci, cell);
        });
      });
    });
    var last = Math.max(4, r - 1);
    ws['!ref'] = 'A1:' + col(NC - 1) + last;
    ws['!merges'] = merges;
    ws['!cols'] = L.cols.map(function (x) { return { wch: x.w }; });
    ws['!rows'] = rows;
    return { ws: ws, L: L, plan: plan, last: last };
  }

  w.quoteXlDown = function () {
    if (!w.XLSX) { _alertBox('엑셀 기능을 불러오지 못했습니다 — 화면을 새로고침(Ctrl+F5)해 주세요.', { icon: '⚠️' }); return; }
    var b = build();
    var wb = XLSX.utils.book_new(); XLSX.utils.book_append_sheet(wb, b.ws, '견적 품목');
    var d = new Date(), z = function (v) { return (v < 10 ? '0' : '') + v; };
    var nm = '견적품목_' + (str(gv('docNo')).replace(/[\\/:*?"<>|]/g, '_') || '새견적서') + '_' + d.getFullYear() + z(d.getMonth() + 1) + z(d.getDate()) + '.xlsx';
    XLSX.writeFile(wb, nm);
    if (w._toast) _toast('📥 작업용 엑셀을 받았습니다 — 고친 뒤 [⬆ 엑셀 올리기]로 올리세요.', 'ok');
  };

  /* ── 올리기 ── */
  /* 시트 → { lines, warn[] } — 화면을 건드리지 않는다(시험하기 쉽게 따로) */
  function parse(wb) {
    var ws = wb.Sheets[wb.SheetNames[0]]; if (!ws || !ws['!ref']) throw new Error('빈 파일입니다.');
    var rg = XLSX.utils.decode_range(ws['!ref']), keyRow = -1, keys = {};
    var at = function (r, c) { return ws[XLSX.utils.encode_cell({ r: r, c: c })]; };
    for (var r = rg.s.r; r <= Math.min(rg.e.r, rg.s.r + 30) && keyRow < 0; r++) { var a = at(r, 0); if (a && str(a.v) === '#no') keyRow = r; }
    if (keyRow < 0) throw new Error('작업용 엑셀 양식이 아닙니다 — [⬇ 작업용 엑셀]로 받은 파일에서 고쳐 올려 주세요.<br><span style="font-size:12.5px;color:#3d4d5c">(4행의 숨은 이름표 줄이 있어야 어느 칸인지 알 수 있습니다)</span>');
    for (var c = rg.s.c; c <= rg.e.c; c++) { var kc = at(keyRow, c); if (kc && /^#/.test(str(kc.v))) keys[str(kc.v).slice(1)] = c; }
    if (keys.prodNm == null) throw new Error('작업용 엑셀 양식이 아닙니다 — 품명 칸을 찾을 수 없습니다.');
    var V = function (r2, k) { if (keys[k] == null) return undefined; var x = at(r2, keys[k]); return x ? x.v : undefined; };
    var C = function (r2, k) { return keys[k] == null ? null : (at(r2, keys[k]) || null); };
    var lines = [], warn = [], cur = null, parent = null, h2 = use2(), sheetH2 = keys.unitPrice2 != null;
    if (sheetH2 && !h2) warn.push('엑셀에는 둘째 단가 칸이 있지만 지금 양식은 「단가 하나」입니다 — 둘째 단가는 읽지 않았습니다.');
    if (!sheetH2 && h2) warn.push('지금 양식은 「단가 두 묶음」인데 엑셀에는 둘째 단가 칸이 없습니다 — 둘째 단가는 비워 두었습니다.');
    for (var rr = keyRow + 1; rr <= rg.e.r; rr++) {
      var no = str(V(rr, 'no')), nm = str(V(rr, 'prodNm')), spec = str(V(rr, 'spec'));
      var any = ['makerNm', 'prodNm', 'spec', 'moqQty', 'buy', 'qty', 'unitPrice', 'box', 'remark'].some(function (k) { var v = V(rr, k); return v != null && str(v) !== '' && v !== 0; });
      if (!no && !any) continue;   /* 빈 줄 */
      if (/^[▸▶>]/.test(no) || (!no && nm === '(품명비)')) {   /* 품명비 줄 */
        if (!cur) { warn.push((rr + 1) + '행 : 품명비 줄 위에 품목 줄이 없어 건너뛰었습니다.'); continue; }
        if (!spec) continue;
        if (!cur._feeSeen) { cur.calc.extras = []; cur._feeSeen = true; }
        cur.calc.extras.push({ nm: spec, qty: num(V(rr, 'moqQty')), price: num(V(rr, 'buy')), use: useOf(V(rr, 'remark')), hide: false });
        continue;
      }
      var isVar = /^[↳└ㄴ]/.test(no);
      if (isVar && !parent) { warn.push((rr + 1) + '행 : ↳ 줄 위에 품목 줄이 없어 보통 품목 줄로 넣었습니다.'); isVar = false; }
      var l = blank(); delete l._org;
      var c2 = newCalc();
      l.makerNm = str(V(rr, 'makerNm')); l.prodNm = nm; l.spec = spec; l.prodCd = str(V(rr, 'prodCd'));
      var bq = V(rr, 'boxQty'); l.boxQty = num(bq) ? num(bq) : '';   /* 빈 칸·0 = 비움(화면의 빈 Box 칸과 같다) */
      l.qty = num(V(rr, 'qty')); l.unit = str(V(rr, 'unit')) || 'ea';
      l.unitPrice = num(V(rr, 'unitPrice')); l.unitPrice2 = (h2 && sheetH2) ? num(V(rr, 'unitPrice2')) : 0;
      l.remark = str(V(rr, 'remark'));
      c2.moqQty = num(V(rr, 'moqQty')); c2.buy = num(V(rr, 'buy')); c2.box = num(V(rr, 'box'));
      c2.trans = num(V(rr, 'trans')); c2.split = num(V(rr, 'split')); c2.pack = num(V(rr, 'pack'));
      c2.tgtAmt = num(V(rr, 'tgtAmt')); c2.target = num(V(rr, 'target')); c2.buyMemo = str(V(rr, 'buyMemo'));
      /* 보관 · 물류비 — 수식이 들어 있으면 자동, 숫자를 직접 적었으면 직접 입력 */
      var sc = C(rr, 'store');
      if (sc && !sc.f && sc.v != null && str(sc.v) !== '') { c2.storeManual = true; c2.store = num(sc.v); }
      var lc = C(rr, 'lgFee');
      if (lc && !lc.f && lc.v != null && str(lc.v) !== '' && _cs.mode !== 'center') c2.lgFee = num(lc.v);
      if (isVar) { l.variant = true; l.makerNm = parent.makerNm || ''; l.prodNm = parent.prodNm; l.prodCd = parent.prodCd || ''; c2.extras = []; }   /* 변형 줄 = 품명·제조사·상품코드는 윗 품목과 같다 · 품명비 줄이 밑에 없으면 윗 품목 것을 따른다 */
      c2.open = true;
      l.calc = c2;
      lines.push(l); cur = l; if (!isVar) parent = l;
    }
    lines.forEach(function (l2) {
      delete l2._feeSeen;
      l2.calc.feeOpen = calcHasFee(l2.calc);
      l2.calc.open = calcHasVal(l2.calc) || l2.calc.feeOpen;
      calcLineSync(l2);   /* 박스 입수량이 있으면 Box 1 · 수량 = 입수량 (화면 규칙 그대로) */
    });
    return { lines: lines, warn: warn };
  }
  w.quoteXlParse = parse;   /* 시험용 */
  w.quoteXlBuild = build;   /* 시험용 */

  function pristine(l) { return !str(l.prodNm) && !str(l.spec) && !num(l.qty) && !num(l.unitPrice) && !num(l.unitPrice2) && !(l.calc && (calcHasVal(l.calc) || calcHasFee(l.calc))); }

  function apply(res, mode) {
    var add = res.lines;
    var keep = (mode === 'add') ? _lines.filter(function (l) { return !pristine(l); }) : [];
    var first = keep.length;
    add.forEach(function (l) { l._org = 'A'; });
    _lines = keep.concat(add);
    if (typeof undoReset === 'function') undoReset();
    for (var i = first; i < _lines.length; i++) moqRmkSync(i);   /* 비고가 비어 있으면 「MOQ n개」 자동 기재 — 손으로 적은 줄과 같은 규칙 */
    renderLines(); calc();
    var prods = add.filter(function (l) { return !l.variant; }).length;
    var msg = '⬆ 엑셀에서 품목 ' + prods + '개 · ' + add.length + '줄을 ' + (first ? '기존 ' + first + '줄 밑에 ' : '') + '올렸습니다 — [💾 저장]을 눌러야 저장됩니다.';
    if (res.warn.length) _alertBox(msg + '<br><br><div style="text-align:left;font-size:12.5px;color:#8a5200">' + res.warn.map(function (x) { return '· ' + x; }).join('<br>') + '</div>', { icon: 'ℹ️' });
    else if (w._toast) _toast(msg, 'ok');
  }

  w.quoteXlUp = function (inp) {
    var f = inp && inp.files && inp.files[0]; if (inp) { /* 같은 파일을 다시 골라도 change 가 나게 */ setTimeout(function () { try { inp.value = ''; } catch (e) { } }, 0); }
    if (!f) return;
    if (document.body.classList.contains('qlock')) { _alertBox('잠긴 견적서입니다 — 잠금을 푼 뒤에 올리세요.', { icon: '🔒' }); return; }
    if (!w.XLSX) { _alertBox('엑셀 기능을 불러오지 못했습니다 — 화면을 새로고침(Ctrl+F5)해 주세요.', { icon: '⚠️' }); return; }
    var rd = new FileReader();
    rd.onerror = function () { _alertBox('파일을 읽지 못했습니다.', { icon: '❌', okColor: 'red' }); };
    rd.onload = function () {
      var res;
      try { res = parse(XLSX.read(new Uint8Array(rd.result), { type: 'array', cellFormula: true })); }
      catch (e) { _alertBox('엑셀을 올리지 못했습니다.<br><span style="font-size:13px;color:#c0392b">' + (e && e.message || e) + '</span>', { icon: '❌', okColor: 'red' }); return; }
      if (!res.lines.length) { _alertBox('올릴 품목 줄이 없습니다 — 5행부터 품목을 적어 주세요.', { icon: 'ℹ️' }); return; }
      var cur = _lines.filter(function (l) { return !pristine(l); }).length;
      if (!cur) { apply(res, 'rep'); return; }
      var prods = res.lines.filter(function (l) { return !l.variant; }).length;
      w._qxlMode = 'rep';
      _confirmBox({
        icon: '❓', okText: '올리기',
        msg: '엑셀의 품목 <b>' + prods + '개 · ' + res.lines.length + '줄</b>을 올립니다.<br><span style="font-size:12.5px;color:#3d4d5c">지금 화면에 품목 <b>' + cur + '줄</b>이 있습니다.</span>'
          + '<div style="text-align:left;margin:10px auto 0;display:inline-block;font-size:13.5px;line-height:1.9">'
          + '<label style="display:block;cursor:pointer"><input type="radio" name="qxlMode" value="rep" checked onchange="window._qxlMode=this.value"> 지금 품목을 <b>엑셀 내용으로 바꾸기</b></label>'
          + '<label style="display:block;cursor:pointer"><input type="radio" name="qxlMode" value="add" onchange="window._qxlMode=this.value"> 지금 품목 <b>밑에 추가</b></label></div>',
        onOk: function () { apply(res, w._qxlMode === 'add' ? 'add' : 'rep'); }
      });
    };
    rd.readAsArrayBuffer(f);
  };
})(window);
