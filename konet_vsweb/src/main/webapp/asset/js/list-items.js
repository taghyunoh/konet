/* ============================================================================
   목록 「상품코드 같이보기」 (2026-12-11) — 매입등록 · 판매등록 · 발주서 관리의 아래 전표 목록
   · 사용자 「지금 하단 클릭하면서 상품코드가 무엇인지 조회하는데 … 체크 상품코드같이보기 로 하단내용에 상단내용 같이보는 조회」
     — 전표 줄을 하나씩 눌러 위 명세를 봐야 어떤 상품이 들었는지 알 수 있었다. 체크하면 전표 줄 바로 밑에 그 전표의 품목 줄
       (코드 · 품명 · 규격 · 구분 · 수량 · 단가 · 금액)이 같이 나온다.
   · 이 파일은 «모양»과 «켬/끔 기억»만 맡는다. 품목 줄을 받아 오는 것과 목록에 끼워 넣는 것은 화면마다 한다
     (매입·판매 = /mangr/trxStatLines.do · 발주 = /mangr/poLineList.do — 둘 다 원래 있던 조회, 읽기만).
   · 쓰는 법
       konetItl.on('pu')                       → 켜져 있나 (브라우저에 기억, 화면마다 따로)
       konetItl.save('pu', true)               → 기억
       konetItl.group(rows, 'seq', filterFn)   → { 전표번호: [줄…] }
       konetItl.row(colspan, items, opt)       → 전표 줄 밑에 붙일 <tr class="itl">…</tr> (줄이 없으면 '')
         opt.attr = 그 tr 에 붙일 속성 글자(onclick 등) · opt.amt = 금액으로 쓸 칸 이름(기본 totAmt) · opt.note(x) = 끝에 붙일 글(HTML)
   ⚠줄 안은 <표가 아니라 격자(div)> 다 — 목록 표의 td 규칙(테두리·가운데 정렬·hover 색)이 안쪽 칸에 번지지 않게.
   ⚠목록에서 줄 번호로 고르는 코드는 품목 줄을 빼고 세야 한다 — 선택자에 tr:not(.itl).
   ============================================================================ */
(function (w) {
  if (w.konetItl) return;
  var CSS = ''
    + 'tr.itl > td.itl-td{ padding:2px 10px 6px 78px !important; text-align:left !important; background:#f7fafc; border-top:0 !important; cursor:pointer; }'
    + 'tr.itl:hover > td.itl-td{ background:#f1f6fa; }'
    + '.itl-r{ display:grid; grid-template-columns:118px minmax(120px,430px) minmax(60px,200px) 62px 78px 92px 108px minmax(0,1fr); column-gap:10px; align-items:baseline;'
    + '        font-size:12.5px; line-height:1.55; color:#48606f; font-weight:400; white-space:nowrap; }'
    + '.itl-r > span{ min-width:0; overflow:hidden; text-overflow:ellipsis; }'
    + '.itl-r .c{ color:#0f6b5e; font-weight:700; font-variant-numeric:tabular-nums; }'
    + '.itl-r .n{ color:#26323d; }'
    + '.itl-r .s{ color:#7b8a98; }'
    + '.itl-r .g{ text-align:center; }'
    + '.itl-r .g b{ display:inline-block; padding:0 6px; border-radius:6px; background:#fdecec; color:#c0392b; font-size:11px; font-weight:800; }'
    + '.itl-r .q, .itl-r .p, .itl-r .a{ text-align:right; font-variant-numeric:tabular-nums; }'
    + '.itl-r .q{ color:#26323d; font-weight:700; }'
    + '.itl-r .p{ color:#7b8a98; }'
    + '.itl-r .a{ color:#26323d; }'
    + '.itl-r .x{ color:#a6241c; font-size:12px; }'
    + '.itl-r.hd{ font-size:11.5px; color:#8a97a4; line-height:1.4; border-bottom:1px dashed #d5dde5; margin-bottom:1px; }'
    + '.itl-r.hd > span{ color:#8a97a4 !important; font-weight:400 !important; }'
    + '.itl-none{ font-size:12px; color:#9aa6b2; }'
    /* 체크칸 */
    + '.itl-ck{ display:inline-flex; align-items:center; gap:5px; font-size:13px; font-weight:700; color:#37475a; cursor:pointer; user-select:none; white-space:nowrap; }'
    + '.itl-ck input{ width:15px; height:15px; accent-color:#0f6b5e; cursor:pointer; margin:0; }';
  function inject() {
    if (document.getElementById('konetItlCss')) return;
    var s = document.createElement('style'); s.id = 'konetItlCss'; s.textContent = CSS;
    (document.head || document.documentElement).appendChild(s);
  }
  function esc(v) { return String(v == null ? '' : v).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
  function num(v) { var x = Number(v); if (!isFinite(x)) return ''; return (Math.round(x * 100) / 100).toLocaleString('ko-KR'); }
  var K = 'konetItl.';
  var PLAIN = { '': 1, '매입': 1, '판매': 1, '매출': 1, '발주': 1 };   /* 이 구분은 표시하지 않는다(보통 줄) — 반품·불량반품·서비스 등만 빨간 알약 */

  w.konetItl = {
    on: function (key) { try { return localStorage.getItem(K + key) === 'Y'; } catch (e) { return false; } },
    save: function (key, v) { try { localStorage.setItem(K + key, v ? 'Y' : 'N'); } catch (e) { } },
    group: function (rows, seqKey, filter) {
      var m = {};
      (rows || []).forEach(function (x) { if (!x || (filter && !filter(x))) return; var k = String(x[seqKey]); (m[k] = m[k] || []).push(x); });
      return m;
    },
    row: function (colspan, items, opt) {
      opt = opt || {};
      if (!items || !items.length) return '';
      inject();
      var amtK = opt.amt || 'totAmt';
      var h = '<div class="itl-r hd"><span>상품코드</span><span>품명</span><span>규격</span><span class="g">구분</span><span class="q">수량</span><span class="p">단가</span><span class="a">' + esc(opt.amtNm || '금액') + '</span><span></span></div>';
      items.forEach(function (x) {
        var gb = String(x.trxGb == null ? '' : x.trxGb).trim();
        h += '<div class="itl-r">'
          + '<span class="c" title="' + esc(x.prodCd) + '">' + esc(x.prodCd) + '</span>'
          + '<span class="n" title="' + esc(x.prodNm) + '">' + esc(x.prodNm) + '</span>'
          + '<span class="s" title="' + esc(x.spec) + '">' + esc(x.spec) + '</span>'
          + '<span class="g">' + (PLAIN[gb] ? '' : '<b>' + esc(gb) + '</b>') + '</span>'
          + '<span class="q">' + num(x.qty) + '</span>'
          + '<span class="p">' + num(x.unitPrice) + '</span>'
          + '<span class="a">' + num(x[amtK]) + '</span>'
          + '<span class="x">' + (typeof opt.note === 'function' ? (opt.note(x) || '') : '') + '</span>'
          + '</div>';
      });
      return '<tr class="itl"' + (opt.attr ? ' ' + opt.attr : '') + '><td class="itl-td" colspan="' + colspan + '">' + h + '</td></tr>';
    },
    css: inject
  };
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', inject); else inject();
})(window);
