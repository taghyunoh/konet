/* =============================================================================
   ui-date8.js — 날짜 칸에 숫자 8자리를 이어서 칠 수 있게 (2026-12-08 사용자 「다른 화면 날짜 칸도 전부 8자리로 입력되게 해줘」)

   ★왜 필요한가
     크롬의 `<input type="date">` 는 **연도를 6자리까지** 받는다. 그래서 「20261125」를 이어 치면
     연도가 202611 이 되고 나머지 「25」가 월·일로 들어가 `202611-02-05` 가 된다(발주서 관리에서 실측).
     칸에 max 가 있으면 크롬이 연도를 그 자릿수(4자리)로 묶어, 2026 을 치는 순간 월 칸으로 넘어간다
       → 20261125 = 2026-11-25.
     ⇒ max 가 없는 날짜 칸에 `max="9999-12-31"` 을 넣어 준다(월 칸 type=month 은 `9999-12` — 202612 를 이어 친다).

   · 화면이 이미 max 를 준 칸은 건드리지 않는다. 나중에 만들어지는 칸(팝업·그리드·전송이력 창)도 붙인다.
   · 값·모양·달력은 그대로다 — 9999년을 넘는 날짜를 넣을 일이 없으므로 막히는 입력도 없다.
   · 읽기 전용·data-nonav 칸에도 넣는다(달력만 안 붙이는 칸이지 숫자는 친다).

   쓰는 법 : **우리 달력(ui-datenav.js)을 싣지 않는 화면**에 이 파일 한 줄.
             ui-datenav.js 를 싣는 화면은 그 파일이 같은 일을 한다(아래 konetDate8 과 같은 글 — 고치면 둘 다).
   ============================================================================= */
(function () {
  'use strict';
  if (window.__uiDate8) return;
  window.__uiDate8 = true;

  function fix(el) {
    if (!el || el.tagName !== 'INPUT') return;
    var t = el.getAttribute('type');
    if (t !== 'date' && t !== 'month') return;
    if (el.getAttribute('max')) return;                       // 화면이 준 값은 그대로
    el.setAttribute('max', t === 'date' ? '9999-12-31' : '9999-12');
  }
  function scan(root) {
    var l = (root || document).querySelectorAll('input[type=date],input[type=month]');
    for (var i = 0; i < l.length; i++) fix(l[i]);
  }
  function boot() {
    scan(document);
    if (window.MutationObserver) {
      new MutationObserver(function (ms) {
        for (var i = 0; i < ms.length; i++) {
          var a = ms[i].addedNodes;
          for (var j = 0; j < a.length; j++) {
            var nd = a[j];
            if (nd.nodeType !== 1) continue;
            if (nd.tagName === 'INPUT') fix(nd); else scan(nd);
          }
        }
      }).observe(document.documentElement, { childList: true, subtree: true });
    }
  }
  window.konetDate8 = scan;     // 화면이 직접 다시 훑게 할 때(보통은 필요 없다)
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot);
  else boot();
})();
