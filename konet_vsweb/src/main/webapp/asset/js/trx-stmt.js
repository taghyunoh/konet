/* ─────────────────────────────────────────────────────────────────────────
   거래처별 거래내역서 엑셀 (2026-12-10 사용자 「매입등록하고, 판매등록에서 특정거래처별 거래내역서 각각 엑셀출력 구성해줘」)

   거는 법 : <script src=".../asset/js/trx-stmt.js?v=20261210"> + 단추 onclick="konetTrxStmt({...})"
     gb    : 'P'(매입등록) | 'S'(판매등록)
     from/to/find : 목록의 검색기간 · 거래처 입력칸 id (목록과 같은 조건으로 낸다)
     comp  : 우리 회사 이름(문서 머리 오른쪽)
     btn   : 누른 단추(받는 동안 잠근다)

   무엇이 나가나 : 그 기간의 전표 «상품 줄» — 거래처마다 시트 한 장.
     · 거래처 칸에 글이 있으면 이름(또는 코드)에 그 글이 들어간 거래처만. 한 곳이면 시트 한 장짜리 파일.
     · 거래처 칸이 비면 한 번 묻고, 그 기간에 전표가 있는 모든 거래처를 시트 하나씩으로.
     · 칸 = 일자 · 번호 · 상품명 · 규격 · 수량 · 단가 · 공급가액 · 부가세 · 합계 · 비고(반품) · 날마다 일계 · 맨 끝 합계
     · 업체에 주는 문서라 담당 · 내부 비고 · 거래처 코드 · 수금/지급은 싣지 않는다.

   ★자료 = /mangr/trxStatLines.do (매입/판매 등록현황의 「상품별 원장」과 같은 구문 selectTrxStatLine) — 서버를 새로 만들지 않았다.
     그 주소는 기간의 판매 · 매입 줄을 다 주고, 여기서 구분 · 거래처로 거른다. 반품 줄은 서버가 이미 음수로 준다.
     기간이 비거나 3년을 넘으면 서버가 고쳐서 돌려준다 — 문서의 기간은 «서버가 돌려준 기간»을 적는다.
   ★엑셀 = xlsx-js-style(색 · 병합 · 테두리). 화면이 쓰는 window.XLSX 를 건드리지 않게 그때 읽고 되돌린다(판매등록 ktLoadXlsx 와 같은 방식).
   알림은 ui-message(_alertBox · _confirmBox) — 없으면 alert/confirm.
   ───────────────────────────────────────────────────────────────────────── */
(function () {
  if (window.konetTrxStmt) return;
  var XL = null, BUSY = false;
  var NM = { P: '매입', S: '판매' };

  function ctx() { return window.CTX || ''; }
  function plain(h) { return String(h).replace(/<br\s*\/?>/gi, '\n').replace(/<[^>]+>/g, ''); }
  function say(h, icon) { if (window._alertBox) window._alertBox(h, { icon: icon || 'ℹ️' }); else alert(plain(h)); }
  function ask(h, ok) {
    if (window._confirmBox) window._confirmBox({ msg: h, icon: '❓', okText: '엑셀 받기', onOk: ok, onCancel: function () {} });
    else if (confirm(plain(h))) ok();
  }
  function esc(s) { return String(s == null ? '' : s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
  function n(v) { var x = Number(String(v == null ? '' : v).replace(/,/g, '')); return isFinite(x) ? x : 0; }
  function d8(s) { return String(s || '').replace(/[^0-9]/g, '').slice(0, 8); }
  function d10(s) { s = d8(s); return s.length === 8 ? s.slice(0, 4) + '-' + s.slice(4, 6) + '-' + s.slice(6, 8) : ''; }
  function today() { var d = new Date(); return d.getFullYear() + '-' + ('0' + (d.getMonth() + 1)).slice(-2) + '-' + ('0' + d.getDate()).slice(-2); }
  function val(id) { var e = document.getElementById(id); return e ? String(e.value || '').trim() : ''; }
  function noOf(s) { var t = String(s == null ? '' : s).trim(); return /^\d+$/.test(t) ? Number(t) : t; }
  function custKey(r) { return (r.custCd || '') + '|' + (r.custCd ? '' : (r.custNm || '')); }   /* 코드가 없는 전표는 이름으로 묶는다(등록현황과 같다) */
  /* 파일 · 시트 이름에 못 쓰는 글자를 뺀다 */
  function safe(s, max) {
    var t = String(s || '');
    '\\/:*?"<>|[]'.split('').forEach(function (ch) { t = t.split(ch).join(' '); });
    t = t.split(' ').filter(function (x) { return x; }).join(' ');
    return max ? t.slice(0, max) : t;
  }

  function loadXlsx(cb) {
    if (XL) { cb(XL); return; }
    var srcs = [ctx() + '/assets/vendor/xlsx-js-style/xlsx.bundle.js', 'https://cdn.jsdelivr.net/npm/xlsx-js-style@1.2.0/dist/xlsx.bundle.js'], prev = window.XLSX, i = 0;
    (function next() {
      if (i >= srcs.length) { window.XLSX = prev; cb(null); return; }
      var s = document.createElement('script'); s.src = srcs[i++];
      s.onload = function () { XL = window.XLSX; window.XLSX = prev; cb(XL); };
      s.onerror = function () { window.XLSX = prev; next(); };
      document.head.appendChild(s);
    })();
  }

  /* ★매입 — 같은 전표의 «같은 상품 · 같은 단가» 줄은 한 줄로 합친다 (2026-12-16 사용자 「거래명세서 표는 합쳐서 나와야 함」 「두 개 다 적용한 거죠」)
       매입 전표는 한 품목을 창고별로 줄을 나눠 저장할 수 있다(줄별 입고 창고). 그건 우리 안의 일이라 업체에 주는 문서에는 품목당 한 줄이어야 한다.
       · 합치는 줄 = 같은 전표(seq) + 상품코드 · 품명 · 규격 · 단가 · 거래구분이 모두 같은 줄. 이 문서에는 줄 비고·창고가 안 실리므로 그런 줄은 서로 구별되지 않는다.
       · 합친 줄 = 첫 줄 자리, 수량 · 공급가액 · 부가세 · 합계는 더한 값(일계 · 합계가 그대로다). 판매(S)는 손대지 않는다. */
  function mergeP(L) {
    var idx = {}, out = [];
    L.forEach(function (r) {
      var k = [r.seq, r.prodCd || '', r.prodNm || '', r.spec || '', n(r.unitPrice), r.trxGb || ''].join('\u0001'), m = idx[k];
      if (!m) { m = {}; for (var p in r) m[p] = r[p]; m.qty = n(r.qty); m.supplyAmt = n(r.supplyAmt); m.vatAmt = n(r.vatAmt); m.totAmt = n(r.totAmt); idx[k] = m; out.push(m); return; }
      m.qty += n(r.qty); m.supplyAmt += n(r.supplyAmt); m.vatAmt += n(r.vatAmt); m.totAmt += n(r.totAmt);
    });
    return out;
  }
  /* 한 거래처의 줄 — { k:'line'|'day'|'tot', c:[10칸] } */
  function rowsOf(list, gb) {
    var L = list.slice().sort(function (a, b) {
      return String(a.dt).localeCompare(String(b.dt)) || String(a.docNo).localeCompare(String(b.docNo)) || n(a.seq) - n(b.seq) || n(a.rowNo) - n(b.rowNo);
    });
    if (gb === 'P') L = mergeP(L);
    var out = [], dd = null, ds = 0, dv = 0, dt = 0, TS = 0, TV = 0, TT = 0;
    var flush = function () { if (dd === null) return; out.push({ k: 'day', c: ['', '일계', '', '', '', '', ds, dv, dt, ''] }); ds = 0; dv = 0; dt = 0; };
    L.forEach(function (r) {
      if (dd !== null && String(r.dt) !== dd) flush();
      dd = String(r.dt);
      var sup = n(r.supplyAmt), vat = n(r.vatAmt), tot = n(r.totAmt);
      ds += sup; dv += vat; dt += tot; TS += sup; TV += vat; TT += tot;
      out.push({ k: 'line', c: [d10(r.dt), noOf(r.docNo), r.prodNm || '', r.spec || '', n(r.qty), n(r.unitPrice), sup, vat, tot, (r.trxGb === '반품' ? '반품' : '')] });
    });
    flush();
    out.push({ k: 'tot', c: ['합계', '', '', '', '', '', TS, TV, TT, ''] });
    return { rows: out, lines: L.length, tot: TT };
  }

  var COLS = ['일자', '번호', '상품명', '규격', '수량', '단가', '공급가액', '부가세', '합계', '비고'];
  var AL = 'cclcrrrrrc', W = [11, 7, 44, 18, 9, 11, 13, 11, 13, 8], FILL = { hd: 'DDEBF7', day: 'F3F9C4', tot: 'FFE699' };

  function sheetOf(X, o) {   /* o = { name, rows, fr, to, gb, comp } */
    var N = COLS.length, comp = o.comp || '';
    var dir = o.gb === 'S' ? ((comp || '당사') + ' → 귀사 공급분') : ('귀사 → ' + (comp || '당사') + ' 공급분');
    var aoa = [['거래 내역서'], [], ['거래기간 : ' + d10(o.fr) + ' ~ ' + d10(o.to) + '   ·   ' + dir]];
    var band = [{ t: d10(o.fr) + ' ~ ' + d10(o.to), s: 2 }, { t: '수신', s: 1 }, { t: o.name + ' 귀하', s: 2 }, { t: '출력일자 : ' + today(), s: 3 }, { t: comp, s: 2 }];
    var merges = [{ s: { r: 0, c: 0 }, e: { r: 0, c: N - 1 } }, { s: { r: 2, c: 0 }, e: { r: 2, c: N - 1 } }];
    var bandRow = [], col = 0;
    band.forEach(function (b) { bandRow[col] = b.t; for (var i = 1; i < b.s; i++) bandRow[col + i] = ''; if (b.s > 1) merges.push({ s: { r: 3, c: col }, e: { r: 3, c: col + b.s - 1 } }); col += b.s; });
    aoa.push(bandRow); aoa.push(COLS);
    var top = aoa.length;
    o.rows.forEach(function (r) { aoa.push(r.c); });
    var ws = X.utils.aoa_to_sheet(aoa);
    ws['!merges'] = merges; ws['!cols'] = W.map(function (x) { return { wch: x }; }); ws['!rows'] = [{ hpt: 30 }, { hpt: 6 }];
    var line = { style: 'thin', color: { rgb: '9AA5B1' } }, B = { top: line, bottom: line, left: line, right: line };
    var put = function (r, c, st) { var a = X.utils.encode_cell({ r: r, c: c }); if (!ws[a]) ws[a] = { t: 's', v: '' }; ws[a].s = st; };
    put(0, 0, { font: { bold: true, sz: 16 }, alignment: { horizontal: 'center', vertical: 'center' } });
    put(2, 0, { font: { sz: 10 }, alignment: { horizontal: 'left' } });
    [3, 4].forEach(function (R) { for (var c = 0; c < N; c++) put(R, c, { font: { bold: true }, fill: { patternType: 'solid', fgColor: { rgb: FILL.hd } }, border: B, alignment: { horizontal: 'center', vertical: 'center', wrapText: true } }); });
    var H = { l: 'left', c: 'center', r: 'right' };
    o.rows.forEach(function (row, i) {
      var R = top + i, fill = FILL[row.k];
      for (var c = 0; c < N; c++) {
        var v = row.c[c], a = AL.charAt(c), st = { border: B, alignment: { vertical: 'center', horizontal: H[a] || 'right', wrapText: a === 'l' } };
        if (fill) st.fill = { patternType: 'solid', fgColor: { rgb: fill } };
        if (row.k !== 'line') { st.font = { bold: true }; if (typeof v === 'string' && v) st.alignment.horizontal = 'center'; }
        if (typeof v === 'number') st.numFmt = (c === 4 && Math.round(v) !== v) ? '#,##0.##' : '#,##0';   /* 수량만 소수가 있을 때 소수로 */
        put(R, c, st);
      }
    });
    return ws;
  }

  function build(X, o, groups) {
    var wb = X.utils.book_new(), used = {}, lines = 0, tot = 0;
    groups.forEach(function (g) {
      var r = rowsOf(g.list, o.gb), nm = safe(g.name, 28) || '거래처', k = nm, i = 2;
      while (used[k]) { k = nm.slice(0, 25) + '(' + (i++) + ')'; }
      used[k] = 1; lines += r.lines; tot += r.tot;
      X.utils.book_append_sheet(wb, sheetOf(X, { name: g.name, rows: r.rows, fr: o.fr, to: o.to, gb: o.gb, comp: o.comp }), k);
    });
    var who = groups.length === 1 ? safe(groups[0].name) : ((safe(o.q) || '전체') + '_' + groups.length + '곳');
    var file = '거래내역서_' + who.split(' ').join('_') + '_' + NM[o.gb] + '_' + o.fr + '-' + o.to + '.xlsx';
    X.writeFile(wb, file);
    say('<b>' + esc(file) + '</b><br>내려받았습니다.<br><span style="font-size:12.5px;color:#3d4d5c">거래처 ' + groups.length + '곳(시트 ' + groups.length + '장) · 상품 줄 ' + lines.toLocaleString()
      + ' · 합계 ' + Math.round(tot).toLocaleString() + '원</span>', '✅');
  }

  window.konetTrxStmt_rowsOf = rowsOf;   /* 시뮬용 (docs/tools/sim/sim_puLineWh.js) */
  window.konetTrxStmt = function (opt) {
    opt = opt || {};
    var gb = opt.gb === 'S' ? 'S' : 'P', fr = val(opt.from), to = val(opt.to), q = val(opt.find);
    if (!fr || !to) { say('검색기간(시작 · 끝)을 먼저 넣어 주세요.', '⚠️'); return; }
    if (BUSY) return; BUSY = true;
    var btn = opt.btn, done = function () { BUSY = false; if (btn) btn.disabled = false; };
    if (btn) btn.disabled = true;
    fetch(ctx() + '/mangr/trxStatLines.do', { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: 'frDt=' + encodeURIComponent(fr) + '&toDt=' + encodeURIComponent(to) })
      .then(function (r) { return r.json(); })
      .then(function (j) {
        if (!j || j.result !== 'OK') { done(); say((j && j.login === 'N') ? '로그인이 끊겼습니다. 다시 로그인해 주세요.' : '거래내역을 불러오지 못했습니다.', '⚠️'); return; }
        var ql = q.toLowerCase(), map = {}, groups = [];
        (j.data || []).forEach(function (r) {
          if (r.gb !== gb) return;
          if (ql && ((r.custNm || '') + ' ' + (r.custCd || '')).toLowerCase().indexOf(ql) < 0) return;
          var k = custKey(r);
          if (!map[k]) { map[k] = { name: r.custNm || '(거래처 없음)', list: [] }; groups.push(map[k]); }
          map[k].list.push(r);
        });
        var o = { gb: gb, q: q, comp: opt.comp || '', fr: d8(j.frDt) || d8(fr), to: d8(j.toDt) || d8(to) };
        var per = d10(o.fr) + ' ~ ' + d10(o.to);
        if (!groups.length) { done(); say('이 기간에 ' + (q ? '「' + esc(q) + '」 거래처의 ' : '') + NM[gb] + ' 전표가 없습니다.<br><span style="font-size:12.5px;color:#3d4d5c">' + per + '</span>'); return; }
        groups.sort(function (a, b) { return a.name.localeCompare(b.name); });
        var go = function () {
          loadXlsx(function (X) {
            done();
            if (!X || !X.utils) { say('엑셀 모듈을 불러오지 못했습니다. 새로고침 뒤 다시 눌러 주세요.', '⚠️'); return; }
            try { build(X, o, groups); } catch (e) { say('엑셀을 만들지 못했습니다 — ' + esc(e.message), '⚠️'); }
          });
        };
        if (q) { go(); return; }
        /* 거래처 칸이 비었다 — 모든 거래처를 낼지 한 번 묻는다(취소하면 아무것도 안 한다) */
        done();
        ask('거래처 칸이 비어 있습니다.<br>' + per + ' 에 ' + NM[gb] + ' 전표가 있는 <b>거래처 ' + groups.length + '곳</b>을<br>시트 하나씩으로 받을까요?'
          + '<br><span style="font-size:12.5px;color:#3d4d5c">한 거래처만 받으려면 [취소] 뒤 거래처 칸에 이름을 넣고 다시 누르세요.</span>', function () { BUSY = true; if (btn) btn.disabled = true; go(); });
      })
      .catch(function (e) { done(); say('거래내역을 불러오지 못했습니다 — ' + esc(e && e.message), '⚠️'); });
  };
})();
