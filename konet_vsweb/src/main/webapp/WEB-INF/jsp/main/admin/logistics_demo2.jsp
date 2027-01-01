<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html>
<head>
<%-- http 로 들어오면 https 로 (2026-10-06) — 운영 nginx 가 http(80)도 그대로 받아 주어, 로그아웃 뒤 http 화면에 머무르는 일이 있었다.
     allcare24.kr 에서만 동작(로컬·IP 접속은 그대로). 근본 해결은 nginx 에서 80 → 443 301. --%>
<script>(function(l){if(l.protocol==='http:'&&/(^|\.)(allcare24\.kr|kotline\.co\.kr)$/i.test(l.hostname)){l.replace('https://'+l.host+l.pathname+l.search+l.hash);}})(location);</script>
  
<meta charset="UTF-8">
<%-- defer(2026-07-31 속도): CDN 스크립트가 head 에서 첫 렌더를 막지 않게. swAlert/swConfirm 은 window.Swal 가드가 있어 안전 --%>
<script defer src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<%-- 공통 알림/확인 표준(_alertBox/_confirmBox/_toast — 로그인 화면과 동일 스타일). 새 알림·확인은 이걸 쓸 것 --%>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<%-- 출고장(삼성 센터) 표 — 셸·logi-oh·대시보드1 이 같은 객체를 본다(2026-09-16 통합). 상수를 쓰는 스크립트보다 먼저 --%>
<script src="${pageContext.request.contextPath}/asset/js/dc-map.js?v=20260916"></script>
<%-- ★날짜 칸에 [◀][▶][오늘] 을 자동으로 붙인다 (2026-08-17 요청) — 화면 수정 0.
     브라우저 기본 달력의 ↑↓ 는 앞/뒤가 안 읽혀 엉뚱한 달로 넘어가는 일이 잦았다.
     빼려면 그 칸에 data-nonav="1" --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<style>
  /* SWAL 확인/알림 모달 축소 (토스트 제외) */
  .swal2-popup:not(.swal2-toast){ width:440px!important; padding:1.1em 1em 1.2em!important; font-size:14px; }
  /* ★아이콘 크기를 줄이지 않는다 (2026-08-07 수정) —
     SweetAlert 의 X·느낌표 선은 기본 5em 아이콘에 맞춰 em 값으로 박혀 있어,
     3em 으로 줄이면 선이 엉뷱한 데 놓여 ✖ 가 깨져 보인다(사용자 지적).
     여백만 좀 줄이고 크기는 기본값을 그대로 둔다. */
  .swal2-popup:not(.swal2-toast) .swal2-icon{ margin:.6em auto .3em; }
  /* ★오류 아이콘 — 동그라미 테두리를 없애고 ✖ 만 굵게 (2026-08-07, 로그인 화면 스타일에 맞춤).
     SweetAlert 기본은 '원 안에 X' 인데, 앱의 다른 메시지는 테두리 없는 굵은 X 다. */
  .swal2-popup:not(.swal2-toast) .swal2-icon.swal2-error{ border:0; }
  .swal2-popup:not(.swal2-toast) .swal2-icon.swal2-error [class^='swal2-x-mark-line']{ height:.42em; border-radius:.21em; }
  .swal2-popup:not(.swal2-toast) .swal2-title{ font-size:1.2em; padding:.2em 1em 0; }
  .swal2-popup:not(.swal2-toast) .swal2-html-container{ font-size:.95em; margin:.5em 1em 0; }
  .swal2-popup:not(.swal2-toast) .swal2-actions{ margin-top:1em; }
  /* 확인 버튼은 앱의 다른 메시지처럼 넓게 — 좀았던 버튼이 한눈에 달라 보였다 */
  .swal2-popup:not(.swal2-toast) .swal2-styled{ padding:.62em 2em; font-size:1em; min-width:210px; border-radius:.4em; }
</style>
<style>
  
  :root { --logi-teal:#1f9b8e; --logi-teal-dark:#178074; --logi-border:#dfe6e3; --logi-bg:#f4f8f7; }
  /* 흐린 회색 글자를 진한 색으로 (또렷하게) */
  .logi-wrap .sub, .logi-wrap .wh-meta, .logi-wrap .note,
  .logi-wrap .form-row label, .logi-wrap .kpi .k-lbl,
  .logi-wrap .loc-legend, .logi-wrap table.logi-tb thead th,
  .logi-wrap .grp, .logi-wrap .flow .step, .logi-wrap .lc-st { color:#1f2a37 !important; }
  /* 본문 기본 글자색을 거의 검정으로 */
  .logi-wrap, .logi-wrap a.mi, .logi-wrap table.logi-tb td,
  .logi-wrap input, .logi-wrap select, .logi-wrap .chip { color:#10161d; }
  /* 입력값 placeholder 도 또렷하게 */
  .logi-wrap ::placeholder { color:#5b6775; opacity:1; }

  /* ★화면 글꼴 통일 (2026-08-03) — 셸·모든 iframe 화면이 같은 글꼴/기본 크기를 쓴다.
     기준: '맑은 고딕' 13.5px. 표·버튼 등 자체 크기를 지정한 곳은 그대로 유지된다. */
  .logi-wrap { font-family:'맑은 고딕','Malgun Gothic',sans-serif; font-size:14px; }
  .logi-wrap input, .logi-wrap select, .logi-wrap button, .logi-wrap textarea { font-family:inherit; }

  
  /* 전체 셸: 좌측 사이드바 + 우측 콘텐츠 */
  .logi-wrap { display:flex; min-height:100vh; background:#fff; font-weight:700; }
  /* 전역 글자 진하게: 기본 700, 강조 800~900 */
  .logi-wrap, .logi-wrap input, .logi-wrap select, .logi-wrap button, .logi-wrap table,
  .logi-wrap a.mi, .logi-wrap td, .logi-wrap .sub, .logi-wrap .wh-meta,
  .logi-wrap .note, .logi-wrap label, .logi-wrap .chip { font-weight:700; }
  .logi-wrap b, .logi-wrap strong, .logi-wrap th, .logi-wrap .wh-nm, .logi-wrap .loc,
  .logi-wrap .lc-code, .logi-wrap h2, .logi-wrap h3, .logi-wrap .k-val,
  .logi-wrap a.mi.on, .logi-wrap .side-tit { font-weight:900; }

  /* ★셸을 <화면 높이에 고정>한다 (2026-08-05 요청) — 스크롤은 <좌측 메뉴 안>과 <본문 안>에서만 일어난다.
       종전 : 문서(body)가 통째로 스크롤됐다. .logi-main 은 overflow:auto 라 sticky 의 기준 상자가
              되지만, 높이가 내용을 따라 늘어나 <자기 안에서는 스크롤이 없었다> → 상단
              <자주 쓰는 메뉴> 줄의 sticky 가 걸리지 않고 목록이 긴 화면에서 위로 밀려 사라졌다.
              (iframe 화면은 안쪽에서만 스크롤돼 안 밀리니 '화면마다 다르게' 보였다)
              좌측 메뉴도 같이 밀려 올라가 로그아웃까지 내리려면 본문이 함께 움직였다.
       이제 : .logi-wrap 을 100vh 로 잘라 문서는 아예 스크롤되지 않는다.
              좌측 메뉴는 자기 안에서(overflow-y:auto), 본문은 .logi-main 안에서 스크롤한다.
       ※ body 기본 여백 8px 을 없앤다 — 남겨 두면 그만큼 문서가 또 스크롤돼 위 두 개가 다시 밀린다.
       ※ box-sizing 이 없으면 .logi-side 의 아래 여백 30px 이 100vh 밖으로 나가 [로그아웃]이 잘린다.
       ※ logiGo 의 `.logi-main.scrollTop=0`(화면 바꾸면 맨 위로)도 이제야 실제로 동작한다. */
  html, body { margin:0; padding:0; }
  .logi-wrap { height:100vh; overflow:hidden; }
  .logi-side, .logi-main { box-sizing:border-box; }

  /* 좌측 사이드바 */
  .logi-side { width:236px; flex:0 0 236px; background:#1f2a37; color:#cdd6e0; padding:0 0 30px;
               height:100vh; position:sticky; top:0; overflow-y:auto; overflow-x:hidden; }
  /* 사이드메뉴 스크롤바 (화면 확장/항목 많을 때) */
  .logi-side::-webkit-scrollbar { width:8px; }
  .logi-side::-webkit-scrollbar-thumb { background:#3a4a5c; border-radius:4px; }
  .logi-side::-webkit-scrollbar-track { background:#1f2a37; }
  /* 주메뉴(접기/펼치기) + 서브메뉴 */
  .logi-side a.mi.has-sub { justify-content:flex-start; }
  .logi-side a.mi.has-sub .caret { margin-left:auto; font-size:10px; transition:transform .15s; }
  .logi-side a.mi.has-sub.open .caret { transform:rotate(90deg); }
  .logi-side .sub-menu { display:none; background:#1a232e; }
  .logi-side .sub-menu.open { display:block; }
  .logi-side .sub-menu a.mi { padding-left:34px; font-size:12.5px; padding-top:5px; padding-bottom:5px; }
  .logi-side .side-tit { padding:18px 20px; font-size:17px; font-weight:700; color:#fff; border-bottom:1px solid #2c3a4a; }
  .logi-side .side-tit small { display:block; font-size:11px; font-weight:400; color:#8a98a8; margin-top:3px; }
  /* 로그인 회사명 — 대시보드 메뉴 위, 물류관리 제목과 같은 17px (2026-07-31 요청) */
  .logi-side .side-comp { padding:12px 20px 6px; font-size:17px; font-weight:700; color:#ffd98a; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .logi-side .side-user { padding:0 20px 10px; font-size:13px; color:#cdd6e0; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }   /* 로그인 사용자 (2026-09-22) */
  .logi-side .side-user b { color:#fff; font-weight:800; }
  .logi-side .side-user small { color:#8a98a8; font-size:11px; margin-left:6px; }
  /* ★[2026-08-21] 제목+회사명 고정(「스크롤해도 코네트까지 고정」) — .logi-side 가 스크롤 상자라
     그 안 sticky 로 충분하다. 배경을 사이드 색으로 깔아야 메뉴 글자가 밑으로 비쳐도 안 겹쳐 보인다. */
  .logi-side .side-fix { position:sticky; top:0; z-index:3; background:#1f2a37;
                         box-shadow:0 6px 10px -6px rgba(0,0,0,.45); }
  /* 메뉴 간격 — 그룹이 6개로 늘어 세로가 길어져 촘촘하게 줄였다(2026-07-25 요청) */
  .logi-side .grp { padding:9px 20px 3px; font-size:11px; letter-spacing:.5px; color:#7d8b9c; }
  /* 묶음 제목 줄(.grp) = 글자는 위 42번 줄 규칙이 바탕색으로 칠해 안 보이고 자리(약 27px)만 차지했다 —
     서브메뉴 묶음마다 간격이 크게 벌어진 원인(2026-09-22 「서브메뉴 있는 곳은 메뉴 간격이 커서 조금 축소」).
     ⇒ 제목 글자를 접고 묶음 사이 6px 틈만 남긴다. konet-notebook.css 의 화면폭별 .grp 여백보다 이겨야 해서 !important. */
  .logi-wrap .logi-side .grp { padding:0 !important; height:6px; font-size:0 !important; line-height:0; overflow:hidden; border-top:1px solid #2c3a4a; margin-top:4px; }
  /* 주메뉴 ↔ 서브메뉴 구분 (2026-09-22 「주메뉴 서브메뉴 구분이 잘 안 됨」) — 여백은 konet-notebook.css 가 화면폭마다 다시 잡으므로
     색·굵기·바탕·안내선으로 가른다. 고른 메뉴(.on 청록)·마우스 올림은 그대로. */
  .logi-side a.mi { font-weight:600; }
  .logi-side a.mi.has-sub.open { background:#28333f; color:#fff; font-weight:700; }
  .logi-side .sub-menu { background:#151c24; box-shadow:inset 3px 0 0 #2e8a7e; padding:2px 0; }
  .logi-side .sub-menu a.mi:not(.on):not(:hover) { color:#a9b6c4; font-weight:400; }
  .logi-side .sub-menu a.mi .ic { opacity:.8; }
  .logi-side a.mi { display:flex; align-items:center; gap:8px; padding:6px 20px; color:#cdd6e0; text-decoration:none; font-size:13.5px; border-left:3px solid transparent; cursor:pointer; }
  .logi-side a.mi:hover { background:#28333f; color:#fff; }
  .logi-side a.mi.on { background:var(--logi-teal); color:#fff; border-left:5px solid #0b5a52; padding-left:16px; font-weight:800; box-shadow:inset -3px 0 0 rgba(255,255,255,.18); }
  .logi-side a.mi.on .ic, .logi-side a.mi.on .caret { color:#fff; }
  .logi-side .sub-menu a.mi.on { padding-left:30px; }
  /* 2단 하위 메뉴 (2026-11-13 「거래처 발주 등록」) — 1단 항목보다 한 단 더 들여쓰고 안내선을 하나 더 */
  .logi-side .sub-menu .sub-menu { background:#10161d; box-shadow:inset 3px 0 0 #2e8a7e, inset 6px 0 0 #151c24, inset 9px 0 0 #3aa392; }
  .logi-side .sub-menu .sub-menu a.mi { padding-left:52px; font-size:12px; }
  .logi-side .sub-menu .sub-menu a.mi.on { padding-left:48px; }
  .logi-side .sub-menu a.mi.has-sub.open { background:#1f2a36; }
  /* ★★[2026-12-08] 메뉴 글자 = 「주 · 서브」 두 단 — 가비아(www.gabia.com) 메뉴에서 잰 값을 옮긴 것
     (사용자 캡처 「메뉴글자폰트를 이미지처럼 (주,서브로 구성해줘)」 → 「가비아 참조」)
     · 가비아 실측 : 묶음 제목 = Pretendard 16px · 700 · #0F0F16 · 자간 -0.01em / 항목 = 15px · 500 · #3E4552 · 자간 -0.01em.
       ⇒ 두 단의 차이는 크기(1px)보다 **굵기(700 ↔ 500)와 진하기**다. 처음 판(14px 700 / 12.5px 400)은 서브가 너무 작고 가늘었다.
     · 여기 메뉴는 어두운 바탕이라 색은 뒤집어 옮겼다 : 제목 = 거의 흰색(#F4F6F9) · 항목 = 한 톤 내린 회청색(#B9C4D1).
     · 크기 = 넓은 화면(메뉴 폭 236px) 주 15px · 서브 14px · 2단 13px / 1500px 이하(메뉴 폭 208px — konet-notebook.css) 주 14px · 서브 13px · 2단 12.5px.
       가비아 값(16/15)을 그대로 쓰면 208px 메뉴에서 긴 이름이 넘친다 — 한 단계 줄이고 비율·굵기만 지켰다.
     · 서브 안의 묶음 머리(거래처 발주 등록 · 실적그래프) = 서브 크기 그대로 700. 마우스를 올려도 굵기는 그대로(굵어지면 글자 폭이 바뀌어 줄이 흔들린다) — 색만 밝아진다.
     · ★같은 날 사용자 「주메뉴를 조금 진하지 않게」 → 주 메뉴 굵기 700 → **600** · 색 #F4F6F9 → #E7ECF2(한 톤 내림). 서브 안 묶음 머리도 700 → 600. 서브(500)와의 차이는 남는다. 고른 메뉴(.on)만 700.
       더 옅게 = 굵기 500(서브와 같아지므로 색으로만 갈린다) · 도로 진하게 = 700 / #F4F6F9.
     · ★[2026-12-09] 사용자(하위 메뉴 동그라미 캡처) 「글자 폰트를 이 스타일로」 → 「큰 메뉴를 하위처럼」 — 주 메뉴도 **굵기 500 · 색 #B9C4D1**(서브와 같다). 크기(15 ↔ 14px)만 남겨 단을 가른다.
       납기 묶음(.core)의 옅은 청록 글자색과 고른 메뉴(.on 700 흰색)는 그대로. 마우스를 올리면 흰색. 되돌리려면 아래 두 줄의 500/#b9c4d1 → 600/#e7ecf2.
     · 고른 메뉴(.on 청록 바탕)·별표·배지·여백·아이콘은 그대로. 종전 규칙(위 600/400 · konet-notebook.css 의 13/12px)보다 이기려고 .logi-side 를 두 번 적어 특이성을 올렸다(!important 없이).
     · 1100px 이하(모바일 서랍)는 konet-notebook.css 의 큰 글자를 그대로 둔다. 되돌리려면 이 블록만 지운다. */
  @media screen and (min-width:1101px){
    .logi-wrap .logi-side.logi-side a.mi{ font-family:'Pretendard Variable',Pretendard,'맑은 고딕','Malgun Gothic',sans-serif; font-size:15px; font-weight:500; color:#b9c4d1; letter-spacing:-.01em; }
    .logi-wrap .logi-side.logi-side a.mi:hover{ color:#fff; }
    .logi-wrap .logi-side.logi-side a.mi.core{ color:#aef0e7; }
    .logi-wrap .logi-side.logi-side a.mi.has-sub.open{ font-weight:500; color:#fff; }
    .logi-wrap .logi-side.logi-side .sub-menu a.mi,
    .logi-wrap .logi-side.logi-side .sub-menu a.mi:hover{ font-size:14px; font-weight:500; color:#b9c4d1; }
    .logi-wrap .logi-side.logi-side .sub-menu a.mi:hover{ color:#fff; }
    .logi-wrap .logi-side.logi-side .sub-menu a.mi.has-sub{ font-weight:600; color:#d9e0e8; }
    .logi-wrap .logi-side.logi-side .sub-menu a.mi.has-sub.open{ color:#fff; }
    .logi-wrap .logi-side.logi-side .sub-menu .sub-menu a.mi,
    .logi-wrap .logi-side.logi-side .sub-menu .sub-menu a.mi:hover{ font-size:13px; font-weight:500; color:#a7b4c3; }
    .logi-wrap .logi-side.logi-side .sub-menu .sub-menu a.mi:hover{ color:#fff; }
    .logi-wrap .logi-side.logi-side a.mi.on,
    .logi-wrap .logi-side.logi-side .sub-menu a.mi.on,
    .logi-wrap .logi-side.logi-side .sub-menu .sub-menu a.mi.on{ color:#fff; font-weight:700; }
  }
  @media screen and (min-width:1101px) and (max-width:1500px){
    .logi-wrap .logi-side.logi-side a.mi{ font-size:14px; }
    .logi-wrap .logi-side.logi-side .sub-menu a.mi, .logi-wrap .logi-side.logi-side .sub-menu a.mi:hover{ font-size:13px; }
    .logi-wrap .logi-side.logi-side .sub-menu .sub-menu a.mi, .logi-wrap .logi-side.logi-side .sub-menu .sub-menu a.mi:hover{ font-size:12.5px; }
  }
  /* 직원 공지 흐름 띠 (2026-09-22 「하단에 공지사항 흐르게도 추가」) — 화면 맨 아래 고정. 채우기·동작은 asset/js/emp-badge.js(empTicker*).
     출고장 변경 알림 바(#konetAsqBar, 36px)가 켜지면 그 위에 얹힌다. [✕] 로 접으면 왼쪽 아래 작은 알약(#empTickerPill)만 남는다. 공지가 없으면 안 보인다.
     띠가 켜지면 body.emp-ticker-on — 아래 규칙이 iframe·패널 높이를 그만큼 줄여 마지막 줄이 안 가려진다. */
  #empTickerBar { position:fixed; bottom:0; left:0; width:100%; height:32px; display:none; align-items:center; z-index:9990; overflow:hidden;
    font-size:13px; font-weight:700; color:#fff; box-shadow:0 -2px 8px rgba(0,0,0,.15); background:linear-gradient(135deg,#0f5f54 0%,#1f9b8e 100%); }
  body.konet-asqbar-on #empTickerBar { bottom:36px; }
  #empTickerBar .et-lbl { flex-shrink:0; height:100%; display:flex; align-items:center; gap:6px; padding:0 14px; background:#b06a00; white-space:nowrap; }
  #empTickerBar .et-view { flex:1; height:100%; overflow:hidden; display:flex; align-items:center; }
  #empTickerBar .et-track { display:flex; align-items:center; white-space:nowrap; animation:kaMarquee 60s linear infinite; }
  #empTickerBar .et-track:hover { animation-play-state:paused; }
  #empTickerBar .et-spacer { display:inline-block; flex-shrink:0; width:100vw; }
  #empTickerBar .et-item { display:inline-block; padding:0 6px; cursor:pointer; }
  #empTickerBar .et-item:hover { text-decoration:underline; }
  #empTickerBar .et-item .pin { color:#ffd700; }
  #empTickerBar .et-item .new { background:#e74c3c; color:#fff; font-size:10px; border-radius:8px; padding:0 6px; margin-right:5px; vertical-align:1px; }
  #empTickerBar .et-item small { color:#cfe9e4; font-weight:400; margin-left:6px; font-size:11.5px; }
  #empTickerBar .et-sep { color:#7fd3c6; margin:0 14px; }
  #empTickerBar .et-btn { flex-shrink:0; margin:0 4px; padding:3px 10px; border-radius:4px; cursor:pointer; font-size:11px; color:#fff; white-space:nowrap;
    background:rgba(255,255,255,.15); border:1px solid rgba(255,255,255,.3); }
  #empTickerBar .et-btn:hover { background:rgba(255,255,255,.28); }
  #empTickerBar .et-btn.x { margin-right:10px; }
  #empTickerPill { position:fixed; left:12px; bottom:10px; z-index:9990; display:none; padding:5px 12px; border-radius:16px; cursor:pointer; font-size:12px; font-weight:800;
    color:#fff; background:#137a6c; box-shadow:0 4px 14px rgba(0,0,0,.25); }
  body.konet-asqbar-on #empTickerPill { bottom:46px; }
  #empTickerPill:hover { background:#1f9b8e; }
  body.emp-ticker-on .logi-main .panel > iframe { height:calc(100vh - 70px - 32px) !important; }
  body.emp-ticker-on #if-shipstatus2 { height:calc(100vh - 44px - 32px) !important; }
  body.emp-ticker-on.konet-asqbar-on #if-shipstatus2 { height:calc(100vh - 44px - 36px - 32px) !important; }
  body.emp-ticker-on .logi-main { padding-bottom:40px; }
  /* 직원 소통 우측 패널(도크) (2026-09-22 「로그인 뒤 우측 패널」) — 어느 메뉴를 보고 있든 오른쪽에 최근 공지 5건 + 내 대화방이 늘 보인다.
     채우기·동작은 asset/js/emp-badge.js(empDock*). 열려 있으면 body.emp-dock-on → .logi-main 을 그만큼 밀어 업무 화면(iframe)이 안 가려진다.
     접으면 오른쪽 가장자리 세로 탭(#empDockTab, 안 읽은 수)만 남는다. 폭 ≤1100px(태블릿)에서는 밀지 않고 덮는다. localStorage konetEmpDockOpen */
  #empDock { position:fixed; top:0; right:0; width:284px; bottom:0; z-index:9980; display:none; flex-direction:column; background:#fff;
    border-left:1px solid #d5dee9; box-shadow:-4px 0 16px rgba(15,43,58,.12); font-family:'맑은 고딕','Malgun Gothic',sans-serif; font-size:13px; color:#1f2a37; }
  body.emp-dock-on #empDock { display:flex; }
  body.emp-dock-on .logi-main { margin-right:284px; }
  body.emp-ticker-on #empDock { bottom:32px; }
  body.emp-ticker-on.konet-asqbar-on #empDock { bottom:68px; }
  body.konet-asqbar-on:not(.emp-ticker-on) #empDock { bottom:36px; }
  @media (max-width:1100px){ body.emp-dock-on .logi-main { margin-right:0; } }
  #empDock .ed-hd { flex:none; display:flex; align-items:center; gap:8px; padding:9px 12px; background:#1f2a37; color:#fff; font-weight:800; font-size:13.5px; }
  #empDock .ed-hd .x { margin-left:auto; cursor:pointer; color:#cdd6e0; font-size:16px; line-height:1; padding:0 4px; }
  #empDock .ed-hd .x:hover { color:#fff; }
  #empDock .ed-body { flex:1; overflow:auto; }
  #empDock .ed-sec { border-bottom:1px solid #e6ebf0; }
  #empDock .ed-tit { display:flex; align-items:center; gap:6px; padding:8px 12px 5px; font-weight:800; color:#125a4e; font-size:12.5px; background:#f3f8f6; }
  #empDock .ed-tit .n { background:#e74c3c; color:#fff; font-size:10.5px; font-weight:800; border-radius:9px; padding:1px 6px; min-width:16px; text-align:center; }
  #empDock .ed-tit .more { margin-left:auto; font-weight:700; color:#137a6c; cursor:pointer; font-size:12px; }
  #empDock .ed-tit .more:hover { text-decoration:underline; }
  #empDock .ed-it { padding:7px 12px; border-top:1px solid #f0f3f6; cursor:pointer; }
  #empDock .ed-it:hover { background:#f7faf9; }
  #empDock .ed-it .t { font-weight:700; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #empDock .ed-it.unread .t { font-weight:900; color:#0f2b3a; }
  #empDock .ed-it .s { color:#6b7a89; font-size:11.5px; margin-top:2px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #empDock .ed-it .new { background:#e74c3c; color:#fff; font-size:10px; border-radius:8px; padding:0 5px; margin-right:4px; vertical-align:1px; }
  #empDock .ed-it .pin { color:#b06a00; }
  #empDock .ed-it .un { float:right; background:#e74c3c; color:#fff; font-size:10.5px; font-weight:800; border-radius:9px; padding:1px 6px; min-width:16px; text-align:center; margin-left:6px; }
  #empDock .ed-empty { padding:12px; color:#8a98a8; font-size:12px; text-align:center; }
  #empDock .ed-ft { flex:none; padding:8px 12px; border-top:1px solid #e6ebf0; display:flex; gap:6px; }
  #empDock .ed-ft button { flex:1; height:30px; border:1px solid #d5dee9; border-radius:6px; background:#fff; cursor:pointer; font-size:12px; font-weight:700; color:#37475a; }
  #empDock .ed-ft button:hover { border-color:#137a6c; color:#137a6c; }
  /* 접힌 탭 — 오른쪽 가장자리 세로 */
  #empDockTab { position:fixed; top:50%; right:0; transform:translateY(-50%); z-index:9980; display:none; flex-direction:column; align-items:center; gap:6px;
    padding:10px 6px; background:#1f2a37; color:#fff; border-radius:10px 0 0 10px; cursor:pointer; box-shadow:-3px 0 12px rgba(0,0,0,.25); font-size:15px; }
  body:not(.emp-dock-on) #empDockTab { display:flex; }
  #empDockTab:hover { background:#28333f; }
  #empDockTab .b { position:relative; }
  #empDockTab .b .n { position:absolute; top:-7px; right:-9px; background:#e74c3c; color:#fff; font-size:10px; font-weight:800; border-radius:8px; padding:0 4px; min-width:14px; text-align:center; display:none; }
  #empDockTab .lbl { writing-mode:vertical-rl; font-size:11px; font-weight:800; letter-spacing:2px; color:#cdd6e0; }
  /* 직원 소통 메뉴의 안 읽음 배지 (2026-09-22) — 수는 asset/js/emp-badge.js 가 채운다. 0 이면 display:none */
  .logi-side a.mi .emp-badge { margin-left:auto; background:#e74c3c; color:#fff; font-size:11px; font-weight:800; border-radius:10px; padding:1px 7px; min-width:18px; text-align:center; line-height:16px; }
  .logi-side a.mi .ic { width:18px; text-align:center; }
  .logi-side a.mi.core { color:#aef0e7; }
  /* ── 자주 쓰는 메뉴(최대 5개) ─────────────────────
       메뉴에 마우스를 올리면 오른쪽 끝에 ☆ 가 나온다. 담긴 메뉴는 ★(노랑)로 항상 보인다. */
  /* ☆ 는 평소 아주 흐리게라도 보여 둔다 — 완전히 감춰 두면 기능이 있는 줄 모른다(2026-08-04) */
  .logi-side a.mi .fav { margin-left:auto; padding:0 2px; font-size:12px; color:#5d6b7c; opacity:.35; transition:opacity .12s, color .12s; }
  .logi-side a.mi:hover .fav { opacity:1; }
  .logi-side a.mi .fav.on { opacity:1; color:#ffd15c; }
  .logi-side a.mi .fav:hover { color:#ffd15c; }
  .logi-side a.mi.has-sub .fav { display:none; }        /* 펼침 메뉴는 화살표 자리라 제외 */
  /* ── 상단 공통 영역 : 자주 쓰는 메뉴 줄 ─────────────────────
       우측 본문 맨 위에 고정. 어느 화면을 열어도 같은 자리에 있고, 내려도 따라온다. */
  #favBar { position:sticky; top:0; z-index:60; display:flex; align-items:center; gap:6px; flex-wrap:wrap;
            margin:-22px 0 12px; padding:8px 14px; background:#fff; border-bottom:1px solid #e2e8e6;
            box-shadow:0 1px 4px rgba(31,42,55,.06); }
  #favBar .ft { font-size:13.5px; font-weight:800; color:#8a7526; white-space:nowrap; }
  #favBar #favCnt { color:#a9b3bd; font-weight:600; }
  #favBar #favList { display:flex; align-items:center; gap:6px; flex-wrap:wrap; }
  /* 글자 12.5 → 14px (2026-08-04 요청) — 10개까지 늘어 한 줄을 넘길 수 있으므로 위 flex-wrap 으로 접힌다 */
  #favBar a.favmi { display:inline-flex; align-items:center; gap:6px; padding:5px 14px; border-radius:18px;
                    border:1px solid #e6d29a; background:#fffbef; color:#5a4b13; font-size:14px; font-weight:700;
                    text-decoration:none; cursor:pointer; white-space:nowrap; }
  #favBar a.favmi:hover { background:#fff3d0; border-color:#e0be6a; }
  #favBar a.favmi.on { background:var(--logi-teal); border-color:var(--logi-teal); color:#fff; }
  #favBar a.favmi .pin { font-size:11px; opacity:.85; }
  #favBar a.favmi .x { color:#b9a45f; font-weight:800; padding-left:3px; font-size:13px; }
  #favBar a.favmi .x:hover { color:#c0392b; }
  #favBar a.favmi.on .x { color:#cfeee8; }
  #favBar #favHint { font-size:13px; color:#9aa7b3; }
  #favBar #favHint b { color:#d8a92a; }
  #favBar #favClearBtn { margin-left:auto; font-size:12px; color:#9aa7b3; cursor:pointer; white-space:nowrap; }
  #favBar #favClearBtn:hover { color:#c0392b; }
  /* 사용자 전환 = 줄 맨 오른쪽 끝(글자 크기 [가－][100%][가＋] 뒤)의 계정 칩 「👤 이름 ▾」 (2026-12-08 「합리적인 위치」 → 오른쪽 위 계정 자리) — userSwMount 가 끝으로 옮긴다 */
  #favBar #userSwBtn { display:inline-flex; align-items:center; gap:5px; margin-left:10px; padding:4px 10px; max-width:180px; font-size:12.5px; font-weight:700; color:#1f3b4d;
    background:#fff; border:1px solid #cfd9df; border-radius:16px; cursor:pointer; white-space:nowrap; }
  #favBar #userSwBtn .nm { overflow:hidden; text-overflow:ellipsis; } #favBar #userSwBtn .dn { font-size:10px; color:#7a8a96; }
  #favBar #userSwBtn:hover { background:#eaf5f3; border-color:#7fcabb; color:#137a6c; }
  .logi-side .side-user.sw { cursor:pointer; } .logi-side .side-user.sw:hover b { text-decoration:underline; text-underline-offset:3px; }
  #userSwMask { position:fixed; inset:0; background:rgba(15,30,40,.38); z-index:13000; display:none; align-items:center; justify-content:center; }
  #userSwMask.on { display:flex; }
  #userSwCard { width:360px; max-width:92vw; background:#fff; border-radius:16px; box-shadow:0 18px 50px rgba(0,0,0,.25); padding:22px 24px 18px; font-size:14px; color:#22313c; }
  #userSwCard h4 { margin:0 0 4px; font-size:17px; font-weight:800; } #userSwCard .now { color:#6b7c88; font-size:12.5px; margin-bottom:14px; }
  #userSwCard label { display:block; font-size:12.5px; color:#5a6b7a; margin:8px 0 3px; }
  #userSwCard input { width:100%; box-sizing:border-box; height:36px; padding:0 10px; border:1px solid #cfd9df; border-radius:8px; font-size:14px; }
  #userSwCard input::-webkit-calendar-picker-indicator { display:none !important; }   /* 추천 목록(datalist) 화살표 숨김 — 글자를 치거나 칸을 두 번 누르면 목록은 그대로 뜬다 (2026-12-08 「화살표 제거」) */
  /* ★아이디 칸 = 직접 그린 화살표(▾) + 직접 만든 목록 (2026-12-08 사용자 「화살표가 흐리게 보여요 직접 그려 넣어주세요」) — 브라우저 기본 datalist 화살표는 마우스를 올려야 진해져서 뺐다 */
  #userSwCard .idw { position:relative; } #userSwCard .idw input { padding-right:38px; }
  #userSwCard .idw .arr { position:absolute; right:1px; top:1px; width:34px; height:34px; display:flex; align-items:center; justify-content:center; cursor:pointer;
    color:#3d4f5c; font-size:13px; border-left:1px solid #e3e9ed; border-radius:0 7px 7px 0; background:#f6f9fa; user-select:none; }
  #userSwCard .idw .arr:hover, #userSwCard .idw.open .arr { background:#e6f3f0; color:#137a6c; }
  #userSwPop { display:none; position:absolute; left:0; right:0; top:38px; z-index:5; max-height:200px; overflow:auto; background:#fff; border:1px solid #cfd9df; border-radius:8px; box-shadow:0 10px 26px rgba(0,0,0,.16); }
  #userSwCard .idw.open #userSwPop { display:block; }
  #userSwPop .it { display:flex; align-items:center; gap:8px; padding:7px 10px; font-size:13.5px; cursor:pointer; white-space:nowrap; }
  #userSwPop .it b { font-weight:700; color:#1f3b4d; min-width:64px; } #userSwPop .it span { color:#6b7c88; overflow:hidden; text-overflow:ellipsis; } #userSwPop .it em { margin-left:auto; font-style:normal; font-size:11px; color:#137a6c; background:#eaf5f3; border-radius:8px; padding:1px 7px; }
  #userSwPop .it:hover, #userSwPop .it.cur { background:#eef7f4; } #userSwPop .none { padding:9px 10px; font-size:12.5px; color:#8a98a8; }
  #userSwCard input:focus { outline:none; border-color:#2a9d8f; box-shadow:0 0 0 3px rgba(42,157,143,.15); }
  #userSwCard .err { color:#c0392b; font-size:12.5px; min-height:18px; margin-top:8px; }
  #userSwCard .btns { display:flex; gap:8px; margin-top:10px; } #userSwCard .btns button { flex:1; height:40px; border-radius:10px; font-size:14px; font-weight:700; cursor:pointer; border:0; }
  #userSwCard .ok { background:#2a9d8f; color:#fff; } #userSwCard .ok:disabled { opacity:.6; cursor:default; } #userSwCard .no { background:#eef2f4; color:#4a5a66; }

  /* ★그 줄을 화면 맨 위에 <딱> 붙인다 (2026-08-05 요청) —
       sticky 는 스크롤 상자의 <안쪽 위 여백(padding-top)> 아래에서 멈춘다. 본문 위 여백이 남아 있으면
       그 틈(12~22px)으로 스크롤되는 내용이 줄 위를 비쳐 지나간다. 그래서 본문의 <위> 여백을 0 으로 두고
       그 자리를 favBar 가 직접 갖는다 — 종전 '패딩 22 + 마진 -22' 상쇄와 화면 결과는 같다.
       ※ 태블릿(≤1100px)은 제외 : 거기 위 여백 46px 은 ☰ 버튼 자리다.
       ※ konet-notebook.css 가 뒤에 로드되며 padding 을 다시 넣으므로 특이성을 한 단계 올렸다(body …). */
  @media screen and (min-width:1101px){
    body .logi-wrap .logi-main { padding-top:0; }
    body #favBar { margin-top:0; }
  }

  /* ── 좌측 메뉴 접기 · 펼치기 (2026-08-05 요청) ─────────────────────
       왜 : 위 <자주 쓰는 메뉴> 줄로 자주 보는 화면은 메뉴 없이도 갈 수 있게 되어,
            236px 짜리 좌측 메뉴를 접고 본문을 넓게 쓸 수 있다(표가 한 화면에 더 들어온다).
       버튼 : <자주 쓰는 메뉴> 줄 맨 앞 <하나>뿐이다 — 접으나 펴나 같은 자리라 잃어버리지 않는다.
       ★태블릿(폭 ≤1100px)에는 걸지 않는다 — 거기서는 이미 메뉴가 화면 밖에 서 있고
         ☰(konet-notebook.css / konetSideToggle)로 꺼내 쓴다. 두 벌이 겹치면 메뉴가 아예 안 나온다. */
  #favBar #sideFoldBtn { display:inline-flex; align-items:center; gap:5px; margin-right:4px; padding:5px 10px;
                         border:1px solid #cfd8dd; border-radius:8px; background:#f3f6f8; color:#3d4b59;
                         font-family:inherit; font-size:12.5px; font-weight:700; cursor:pointer; white-space:nowrap; }
  #favBar #sideFoldBtn:hover { background:#e7eef2; border-color:#9fb0bd; color:#1f2a37; }
  #favBar #sideFoldBtn .fi { font-size:13px; }
  /* ── 상단 조회조건 접기 (2026-08-28 요청 「우측접기 상단으로」) ─────────────────────
       왜 여기냐 : 화면(제목줄) 안에 두었더니 폭이 좁은 창에서 오른쪽으로 잘려 못 눌렀다.
                   출고현황표는 iframe 이라 제 폭을 못 넓힌다 → 늘 자리가 남는 이 줄로 올렸다.
       언제 보이나 : 접을 것이 있는 화면(출고현황표·출고세부조회·데시보드1)에서만 — konetTbFoldBtnUpd.
       모양은 [메뉴 접기]와 한 벌, 색만 초록 계열로 구분한다. */
  #favBar #konetTbFoldBtn { display:inline-flex; align-items:center; gap:5px; margin-left:10px; padding:5px 10px;
                            border:1px solid #b9e6dd; border-radius:8px; background:#eaf5f3; color:#137a6c;
                            font-family:inherit; font-size:12.5px; font-weight:700; cursor:pointer; white-space:nowrap; }
  #favBar #konetTbFoldBtn:hover { background:#d7ede8; border-color:#7fcabb; }
  @media screen and (min-width:1101px){
    /* 폭만 줄인다 — 메뉴는 DOM 에 그대로 있어야 한다(자주 쓰는 메뉴 칩이 원래 메뉴의 onclick 을 부른다) */
    .logi-wrap .logi-side { transition:width .16s ease-out, flex-basis .16s ease-out; }
    body.logi-side-fold .logi-wrap .logi-side { width:0; flex-basis:0; padding:0; overflow:hidden; }
  }
  @media screen and (max-width:1100px){ #favBar #sideFoldBtn { display:none; } }


  /* 우측 콘텐츠
     ★좌우 여백은 셸이 갖지 않는다 (2026-08-03) — iframe 화면은 여기 좌우 여백 위에 자기 여백을 또
       얹어 화면마다 좌우가 달라졌다. 좌우 0.3cm(11px)은 각 화면(.panel / iframe 안 wrap)이 가진다. */
  .logi-main { flex:1; padding:22px 0; background:var(--logi-bg); overflow:auto; }
  .logi-head { display:flex; align-items:center; justify-content:space-between; margin-bottom:16px; }
  .logi-head h2 { margin:0; font-size:20px; font-weight:700; color:#1f2a37; }
  .logi-head .sub { font-size:13px; color:#6b7a89; margin-top:4px; }
  .logi-head .actions { display:flex; gap:8px; }
  .btn-teal { background:var(--logi-teal); color:#fff; border:none; border-radius:6px; padding:8px 14px; font-size:13px; cursor:pointer; }
  .btn-teal:hover { background:var(--logi-teal-dark); }
  .btn-line { background:#fff; color:#37475a; border:1px solid var(--logi-border); border-radius:6px; padding:8px 14px; font-size:13px; cursor:pointer; }
  .btn-line:hover { background:#eef3f2; }
  /* [📥 엑셀출력] 초록 (2026-12-07 「다른 화면 엑셀 버튼도 초록으로」) — 정산실적·매출내역·입고내역·품목별재고현황 공용.
     색은 다른 화면 엑셀 단추(.btn-xls)와 같다. btn-line 과 함께 붙인다(모양은 btn-line, 색만 덮음). */
  .btn-line.logi-xls { background:#e8f5ec; color:#1d6f42; border-color:#a9d6b8; font-weight:700; }
  .btn-line.logi-xls:hover { background:#d5eddd; border-color:#6fba88; }
  .btn-teal:disabled, .btn-line:disabled { opacity:.42; cursor:not-allowed; }
  /* 재고현황 ① 선택행 — 클래스 하나로 표시한다(2026-08-06).
     행마다 인라인 style 을 지우고 다시 넣으면 그때마다 화면이 다시 계산돼 껌벅인다. */
  /* 선택행 — 옅은 색이라 어느 줄을 골랐는지 눈에 안 들어왔다(2026-08-07 지적).
     배경을 진하게 하고 왼쪽에 굵은 세로선을 둬 한눈에 잡히게 한다. */
  #stkStatusWrap tbody tr.stk-on td { background:#cfeae3 !important; font-weight:700; }
  #stkStatusWrap tbody tr.stk-on td:first-child { box-shadow: inset 4px 0 0 #137a6c; }
  #stkStatusWrap tbody tr { cursor:pointer; }
  #stkLedgerBody { will-change:opacity; }
  /* ★입·출고 나누어보기 — 표 머리줄 고정 (2026-08-07 요청).
     출고는 수백 줄이라 내리다 보면 어느 칸이 무엇인지 알 수 없게 된다.
     border-collapse 표는 sticky th 의 테두리가 같이 안 따라와 줄이 사라지므로
     box-shadow 로 위·아래 선을 그려 준다(거래처 목록에서 쓴 것과 같은 수법). */
  #stkSplitBody table thead th{
    position:sticky; top:0; z-index:3; background:#eef3f2;
    box-shadow:inset 0 1px 0 var(--logi-border), inset 0 -1px 0 var(--logi-border);
  }
  #stkSplitBody table tbody td{ position:relative; z-index:1; }
  /* ★표 머리줄 색 구분 (2026-08-07 요청)
       머리줄이 세 표 모두 같은 회색이라, 스크롤하면 지금 보는 게 입고인지 출고인지
       제목을 다시 올려다봐야 알 수 있었다. 제목에 이미 쓰는 색(입고 청록 / 출고 주황)을
       머리줄에도 그대로 입혀 색만 보고 구분되게 한다.
     ※ #stkSplitBody 쪽은 위 sticky 규칙이 background 를 이미 잡고 있어 더 구체적으로 덮어쓴다.
     ※ 처음엔 색을 옅게 뒀는데 머리줄과 자료가 구분이 안 됐다(2026-08-07 재지적) →
        배경을 한 단계 진하게, 글자는 굵게, 아래에 굵은 밑줄을 둬 경계를 분명히 한다. */
  #stkSplitBody table.sp-top thead th,
  #stkSplitBody table.sp-in  thead th,
  #stkSplitBody table.sp-out thead th,
  #stkLedgerBody table thead th,
  #stkStatusWrap table thead th{ font-weight:800; }
  /* 팝업 맨 위 '◆ 선택 품목' 요약표 — 입고/출고 어느 쪽도 아닌 머리말이라
     상단 ①현재고와 같은 회청색으로 둔다(2026-08-07 지적으로 추가). */
  #stkSplitBody table.sp-top thead th{ background:#c8d5e2; color:#1f2a37; border-color:#a8bacb;
                                       box-shadow:inset 0 -2px 0 #5a7a9a; }
  #stkSplitBody table.sp-in  thead th{ background:#b9ded4; color:#0b4f43; border-color:#93c7b9;
                                       box-shadow:inset 0 -2px 0 #0e6657; }
  #stkSplitBody table.sp-out thead th{ background:#f4dcbc; color:#6f4200; border-color:#dfbe8e;
                                       box-shadow:inset 0 -2px 0 #b06a00; }
  /* ②수불 내역(하단) = 입·출고가 섞인 표. 상단 ①과 헷갈리지 않게 청록 계열 */
  #stkLedgerBody table thead th{ background:#b9ded4; color:#0b4f43; border-color:#93c7b9;
                                 box-shadow:inset 0 -2px 0 #0e6657; }
  /* ①품목별 현재고(상단) — 아래 표들과 구분되게 회청색 */
  #stkStatusWrap table thead th{ background:#c8d5e2; color:#1f2a37; border-color:#a8bacb;
                                 box-shadow:inset 0 -2px 0 #5a7a9a; }
  /* 품목코드(매핑) 점검표 머리글 (2026-08-07 요청) — 글자를 한 단계 키우고 색을 진하게.
     자료 줄이 12.5px 라 머리글이 같은 크기·연한 색이면 어디까지가 머리인지 안 갈린다.
     색은 ①품목별 현재고와 같은 회청색 계열로 맞춰 화면끼리 따로 놀지 않게 한다. */
  /* 줄 높이도 한 단계 — 머리글이 자료 줄과 같은 높이면 표 위에 얹힌 띠처럼 안 보인다(2026-08-07) */
  #xaWrap table thead th{ background:#c8d5e2; color:#1f2a37; font-size:14.5px; font-weight:800;
                          padding:10px 8px; line-height:1.35;
                          box-shadow:inset 0 -2px 0 #5a7a9a; }
  /* 고른 줄 표시 (2026-08-07 요청) — 재고현황 ②수불 내역의 선택행과 같은 초록으로 맞춘다.
     ★!important — ① 미매핑 줄은 인라인으로 분홍(#fff6f6)이 칠해져 있어 그냥은 안 덮인다. */
  #xaBody tr{ cursor:pointer; }
  #xaBody tr.xa-on td{ background:#cfeae3 !important; font-weight:700; }
  #xaBody tr.xa-on td:first-child{ box-shadow: inset 4px 0 0 #137a6c; }
  .btn-teal:disabled:hover { background:var(--logi-teal); }
  .btn-line:disabled:hover { background:#fff; }

  /* 핵심 업무 흐름 띠 */
  .flow { display:flex; align-items:center; gap:8px; background:#fff; border:1px solid var(--logi-border); border-radius:10px; padding:12px 16px; margin-bottom:16px; font-size:13px; }
  .flow .step { display:flex; align-items:center; gap:6px; color:#37475a; }
  .flow .step b { color:var(--logi-teal-dark); }
  .flow .arr { color:#b9c5c1; font-size:16px; }

  .card { background:#fff; border:1px solid var(--logi-border); border-radius:10px; padding:18px 20px; margin-bottom:16px; }
  .card h3 { margin:0 0 12px; font-size:15px; color:#1f2a37; }

  /* 창고 3개 카드 */
  .wh-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:14px; }
  .wh-card { border:2px solid var(--logi-border); border-radius:10px; padding:18px; text-align:center; cursor:pointer; transition:.15s; background:#fff; }
  .wh-card:hover { border-color:var(--logi-teal); box-shadow:0 4px 14px rgba(31,155,142,.15); }
  .wh-card.sel { border-color:var(--logi-teal); background:var(--logi-bg); }
  .wh-card .wh-ic { font-size:34px; }
  .wh-card .wh-nm { font-size:16px; font-weight:700; color:#1f2a37; margin:8px 0 4px; }
  .wh-card .wh-meta { font-size:12px; color:#6b7a89; }
  .wh-card .wh-rate { margin-top:8px; height:6px; border-radius:3px; background:#e7edeb; overflow:hidden; }
  .wh-card .wh-rate > i { display:block; height:100%; background:var(--logi-teal); }

  /* 세부 로케이션 맵 / 창고 상태 / 위치 안내 */
  .wh-detail { margin-top:18px; border-top:1px dashed var(--logi-border); padding-top:16px; }
  .wh-status { display:flex; gap:10px; flex-wrap:wrap; margin-bottom:12px; }
  .wh-status .chip { background:var(--logi-bg); border:1px solid var(--logi-border); border-radius:8px; padding:8px 14px; font-size:13px; color:#37475a; }
  .wh-status .chip b { color:#1f2a37; }
  .guide { display:flex; align-items:center; gap:10px; background:#eafaf6; border:1px solid #b9e6dd; color:#137a6c; border-radius:8px; padding:11px 14px; font-size:13.5px; margin-bottom:14px; }
  .guide .g-ic { font-size:18px; }
  .guide b { color:#0e6657; }
  .guide.warn { background:#fff4e0; border-color:#f0d9a8; color:#b3760f; }
  .loc-legend { display:flex; gap:16px; font-size:12px; color:#6b7a89; margin-bottom:10px; }
  .loc-legend span { display:flex; align-items:center; gap:5px; }
  .loc-legend i { width:13px; height:13px; border-radius:3px; display:inline-block; }
  .loc-map { display:grid; grid-template-columns:repeat(4,1fr); gap:9px; }
  .loc-cell { border:1px solid var(--logi-border); border-radius:8px; padding:11px 6px; text-align:center; font-size:12.5px; cursor:pointer; background:#fff; position:relative; transition:.12s; }
  .loc-cell .lc-code { font-weight:700; color:#1f2a37; }
  .loc-cell .lc-st { font-size:11px; margin-top:3px; }
  .loc-cell.st-empty { background:#eafaf3; border-color:#8fd6c2; }
  .loc-cell.st-empty .lc-st { color:var(--logi-teal-dark); }
  .loc-cell.st-use .lc-st { color:#c47f17; }
  .loc-cell.st-full { background:#f1f3f4; border-color:#e0e3e5; color:#aab2b8; cursor:not-allowed; }
  .loc-cell.st-full .lc-st { color:#b6bdc2; }
  .loc-cell:not(.st-full):hover { border-color:var(--logi-teal); }
  .loc-cell.sel { outline:2px solid var(--logi-teal); outline-offset:-1px; box-shadow:0 0 0 3px rgba(31,155,142,.15); }
  .loc-cell.rec { border-color:var(--logi-teal); }
  .loc-cell .rec-badge { position:absolute; top:-9px; right:-6px; background:var(--logi-teal); color:#fff; font-size:10px; padding:1px 7px; border-radius:9px; }

  /* 더미 테이블 */
  table.logi-tb { width:100%; border-collapse:collapse; font-size:13px; }
  table.logi-tb th, table.logi-tb td { border:1px solid var(--logi-border); padding:9px 10px; text-align:center; }
  /* 이 화면의 <기본> 머리글 (2026-08-07) — 매출내역·마감현황처럼 따로 색을 안 준 표들이 쓴다.
     재고현황·나누어보기처럼 id/클래스로 색을 지정한 표는 그쪽이 이긴다(특이도가 높다). */
  table.logi-tb thead th { background:#b9ded4; color:#0b4f43; font-weight:800; font-size:14px;
                           box-shadow:inset 0 -2px 0 #0e6657; }
  table.logi-tb .loc { font-weight:700; color:var(--logi-teal); }
  table.logi-tb .txt-l { text-align:left; }

  .form-row { display:flex; gap:14px; flex-wrap:wrap; margin-bottom:12px; }
  .form-row .fld { flex:1; min-width:150px; }
  .form-row label { display:block; font-size:12px; color:#6b7a89; margin-bottom:5px; }
  .form-row input, .form-row select { width:100%; height:36px; border:1px solid var(--logi-border); border-radius:6px; padding:0 10px; font-size:13px; box-sizing:border-box; }

  /* 요약 카드 */
  .kpi-row { display:grid; grid-template-columns:repeat(4,1fr); gap:14px; margin-bottom:16px; }
  .kpi { background:#fff; border:1px solid var(--logi-border); border-radius:10px; padding:16px 18px; }
  .kpi .k-lbl { font-size:12px; color:#6b7a89; }
  .kpi .k-val { font-size:24px; font-weight:800; color:#1f2a37; margin-top:6px; }
  .kpi .k-val small { font-size:13px; font-weight:600; color:#6b7a89; }

  .badge { display:inline-block; padding:2px 9px; border-radius:11px; font-size:11px; font-weight:600; }
  .b-wait { background:#fff4e0; color:#c47f17; }
  .b-done { background:#e3f4ef; color:var(--logi-teal-dark); }
  .b-ship { background:#e8effc; color:#3b6fd1; }
  .b-due  { background:#fde8e8; color:#c0392b; }
  .note { font-size:12px; color:#9aa7b3; margin-top:6px; }
  /* ★화면 여백 통일 (2026-08-03) — 좌측 메뉴를 눌러 바뀌는 모든 화면이 같은 자리에서 시작한다.
       · 위   : 제목줄이 우측 영역 위에서 36px(약 1cm)  = .logi-main 22px + 화면 14px
       · 좌우 : 11px(약 0.3cm)                        = .logi-main 0    + 화면 11px
       · 셸 자체 화면(inline panel) 은 아래 .panel 이, iframe 화면은 각 화면 JSP 의 wrap 이 그 값을 가진다.
     iframe 패널은 style="padding:0" 이라 이 padding 이 안 먹는다 — 그래서 값이 화면 쪽에 있다.
     ※ 값을 바꾸려면 여기(14px/11px)와 각 iframe 화면의 wrap padding 을 함께 고칠 것. */
  .panel { display:none; padding:14px 11px 0; }
  .panel.show { display:block; }
  /* 제목줄(.logi-head)은 패널 맨 위에 붙는다 — 위 여백은 .panel 이 갖는다 */
  .panel > .logi-head:first-child { margin-top:0; }
  /* 대시보드(출고현황표) iframe 최초 로딩 안내 — 로그인 직후 흰 화면이 잠깐 보이는 것을 덮는다.
     iframe 의 load 이벤트에서 해제(해제 후에는 iframe 안 자체 '조회 중' 안내가 이어서 표시됨) */
  #panel-shipstatus2 { position:relative; }
  #d2FrameLoading { position:absolute; inset:0; background:#fff; z-index:50; display:flex; align-items:center; justify-content:center; }
  #d2FrameLoading.off { display:none; }
  #d2FrameLoading .box { display:flex; align-items:center; gap:12px; font-size:14px; font-weight:800; color:#137a6c; }
  #d2FrameLoading .sp { width:20px; height:20px; border:3px solid #d7ece7; border-top-color:#137a6c; border-radius:50%; animation:konetFrmSpin .8s linear infinite; flex:0 0 auto; }
  @keyframes konetFrmSpin { to { transform:rotate(360deg); } }

  /* ===== 출고현황표 전용 ===== */
  .ss-upload { display:flex; align-items:center; gap:12px; background:#eafaf6; border:1px dashed #8fd6c2; border-radius:10px; padding:14px 16px; margin-bottom:16px; }
  .ss-upload .u-ic { font-size:26px; }
  .ss-upload .u-txt { flex:1; font-size:13px; color:#137a6c; }
  .ss-upload .u-txt b { color:#0e6657; }
  .ss-upload .u-txt small { display:block; color:#3a8f81; margin-top:2px; }
  .ss-file { display:none; }

  .ss-topbar { display:flex; align-items:center; justify-content:space-between; gap:14px; flex-wrap:wrap;
               background:#fff; border:1px solid var(--logi-border); border-left:4px solid var(--logi-teal); border-radius:9px; padding:9px 16px; margin-bottom:6px; }
  .ss-topbar .tb-left { display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
  .ss-topbar .db-ic { font-size:20px; }
  .ss-topbar label { font-size:13px; color:#37475a; font-weight:600; }
  .ss-topbar input[type=date] { height:34px; border:1px solid var(--logi-border); border-radius:6px; padding:0 10px; font-size:13px; cursor:pointer; background:#fff; }
  .ss-topbar input[type=date]:hover { border-color:var(--logi-teal); }
  .ss-topbar input[type=date]::-webkit-calendar-picker-indicator { cursor:pointer; opacity:.75; }
  .ss-topbar input[type=date]:hover::-webkit-calendar-picker-indicator { opacity:1; }
  .ss-topbar .tb-stats { display:flex; gap:8px; flex-wrap:wrap; }
  .ss-topbar .st { background:var(--logi-bg); border:1px solid var(--logi-border); border-radius:8px; padding:5px 14px; text-align:center; min-width:92px; }
  .ss-topbar .st-l { display:block; font-size:11px; color:#6b7a89; }
  .ss-topbar .st-v { display:block; font-size:18px; font-weight:800; color:#1f2a37; line-height:1.25; }
  .ss-dateinfo { font-size:12px; color:#6b7a89; margin:0; flex:1 1 220px; min-width:180px; line-height:1.4; }
  .ss-dateinfo b { color:#137a6c; }
  .ss-srcbadge { display:inline-block; background:#eef3f2; color:#37475a; border:1px solid var(--logi-border); border-radius:11px; padding:1px 10px; font-size:11.5px; font-weight:700; margin-right:6px; }
  .ss-srcbadge.up { background:#e3f4ef; color:#137a6c; border-color:#b9e6dd; }
  .tb-stats.ss-flash { animation:ssKpiFlash 1.2s ease; }
  @keyframes ssKpiFlash { 0%{ box-shadow:0 0 0 3px rgba(31,155,142,.55); } 60%{ box-shadow:0 0 0 3px rgba(31,155,142,.25); } 100%{ box-shadow:0 0 0 0 rgba(31,155,142,0); } }

  table.ss-tb { width:100%; border-collapse:collapse; font-size:12.5px; }
  table.ss-tb th, table.ss-tb td { border:1px solid var(--logi-border); padding:7px 8px; text-align:center; white-space:nowrap; }
  <%-- ★[2026-08-20] 대시보드(출고현황표) 머리글을 화면 콘셉에 맞춘다 —
       **연한 청록 바탕 + 진한 청록 글자**(다른 화면·공통 CSS 와 같은 색).
       종전에는 **진한 청록을 꽉 채우고 흰 글자**라 머리글이 자료보다 먼저 눈에 들어왔다.
       두 줄 머리글의 아랫줄(.sub)은 한 톤 더 옅게 해 위아래를 구분한다.
       ⚠세로 구분선·가운데 정렬은 이미 콘셉과 같아 그대로 둔다. --%>
  table.ss-tb thead th { background:#eaf2f0; color:#125a4e; font-weight:600; letter-spacing:.02em;
                         border-bottom:1px solid #cfe0da; position:sticky; top:0; z-index:1; }
  table.ss-tb thead th.sub { background:#f2f7f5; color:#2c6b60; font-weight:500; }
  /* 숫자 칸은 자릿수 고정 — 세로로 자릿수가 맞아 눈으로 검산된다(콘셉 규칙 2) */
  table.ss-tb td.num, table.ss-tb td.qty{ font-variant-numeric:tabular-nums; }
  table.ss-tb td.itnm { text-align:left; max-width:380px; white-space:normal; word-break:break-all; }
  table.ss-tb tr.grp td { background:#eef3f2; text-align:left; font-weight:700; color:#178074; cursor:pointer; user-select:none; }
  table.ss-tb tr.grp:hover td { background:#e3efec; }
  table.ss-tb tr.grp td .cnt { float:right; font-weight:400; color:#6b7a89; font-size:11px; }
  table.ss-tb tr.grp td .caret { display:inline-block; width:14px; color:#1f9b8e; font-size:10px; }
  table.ss-tb td.code { font-family:Consolas,monospace; font-size:11.5px; color:#6b7a89; }
  table.ss-tb td.itnm .ic { display:block; font-family:Consolas,monospace; font-size:11px; color:#9aa7b3; margin-top:2px; }
  table.ss-tb td.num { text-align:right; font-variant-numeric:tabular-nums; }
  table.ss-tb td.zero { color:#cdd6e0; }
  table.ss-tb td.sum { font-weight:700; background:#f4f8f7; color:#1f2a37; }
  table.ss-tb tr.subtot td { background:#fbfdfc; font-weight:600; color:#37475a; }
  table.ss-tb tr.gtot td { background:#1f2a37; color:#fff; font-weight:700; }
  table.ss-tb tr.gtot td.zero { color:#8a98a8; }
  /* ★인라인 패널의 vh 높이는 전부 `/ var(--kz,1)` 로 나눈다 (2026-08-28 「글자 축소시 하단 빈공간」) —
       --kz = 글자 축소·확대(ui-fontsize.js)가 패널에 건 zoom 배율. vh 는 실제 화면 기준으로 계산된 뒤
       zoom 배로 <줄어들기> 때문에, 축소하면 표가 짧아지고 아래가 통째로 빈다. 배율로 나눠 주면
       렌더 높이가 원래대로 화면을 채운다(빼기 px 값은 배율을 함께 받으므로 나누지 말 것 — vh 항만).
       ⚠새 인라인 패널에 vh 높이를 쓰면 같은 나눗셈을 함께 걸 것. iframe 화면은 해당 없음(상자 역보정). */
  .ss-scroll { max-height:calc(74vh / var(--kz,1)); overflow:auto; border:1px solid var(--logi-border); border-radius:8px; }
  /* ★[2026-08-21] 대시보드 툴바 — 화면 배율(가－/가＋)로 유효 폭이 줄면 우측 덩어리(출고장 접기~사업장 보기)가
     아랫줄로 밀렸다(90% 실측 신고 「표시부분 밑으로 밀림」, 출고세부조회(logistics_demo1)와 같은 원인).
     ⚠flex-shrink 로는 못 막는다 — flex-wrap 컨테이너는 줄이기 전에 줄바꿈부터 한다(실측).
     ⇒ 컨테이너 쿼리로 카드 폭이 좁아지면 검색칸·간격을 명시적으로 좁혀 한 줄을 지킨다.
       (검색칸 width 는 inline 이라 !important 로만 덮인다. 더 좁으면 종전대로 줄바꿈 — 110%↑ 배율.) */
  #ssCard{ container-type:inline-size; }
  @container (max-width:1700px){
    #ssCard #ssBizFind{ width:104px !important; }
  }
  @container (max-width:1540px){
    #ssCard > div:first-child{ gap:6px !important; }
    #ssCard > div:first-child > div{ gap:4px !important; }
    #ssCard #ssBizFind{ width:80px !important; }
    #ssCard #ssBizSel{ max-width:112px; }
    #ssCard > div:first-child .btn-line, #ssCard > div:first-child .btn-teal{ padding:5px 8px !important; }
    #ssCard #ssBtnZoneToggle{ min-width:0 !important; }
  }
  /* 상단 접기 — 2026-08-21 도구줄만 → 2026-08-28 '조회바+도구줄 통째로'
       → ★같은 날 최종 「조회조건접기에서 해당라인의 제외」(출고현황표 iframe 과 같은 규칙) :
         조회바(.ss-topbar: 출고일자·조회·당일/당월·요약숫자)는 <접지 않는다> — 접으면 조회 단추까지
         사라져 매번 펼쳤다 접어야 했다. 접는 것은 도구줄(#ssCard 첫 줄)만 = 2026-08-21 동작으로 복귀.
         (한때 body.tb-fold .ss-topbar{display:none} 이 여기 있었다 — 되살리자는 얘기가 나오면 이 이력 확인.)
     ★단추는 이 화면 안에 없다 — 맨 위 <자주 쓰는 메뉴> 줄의 [조회조건 접기](#konetTbFoldBtn).
       2026-08-28: 제목줄에 두었더니 폭이 좁은 창에서 화면 밖으로 잘려 못 눌렀다. */
  #ssCard.tb-fold > div:first-child{ display:none !important; }
  /* 현재 선택(활성) 버튼 표시 */
  .btn-line.seg-on { background:#178074 !important; color:#fff !important; border-color:#178074 !important; font-weight:700; }
  /* 확대 — 출고현황표 카드가 전체 화면을 덮음 */
  #ssCard.ss-fullscreen { position:fixed; inset:0; z-index:9999; margin:0; border-radius:0; background:#fff; padding:14px 18px; overflow:auto; box-shadow:none; }
  #ssCard.ss-fullscreen .ss-scroll { max-height:calc(100vh / var(--kz,1) - 130px); }

  /* 전치형(품목=열, 출고장=행) 와이드 표 */
  table.sswide { width:auto; min-width:100%; }
  table.sswide th, table.sswide td { border:1px solid var(--logi-border); padding:6px 7px; text-align:center; white-space:nowrap; font-size:13px; }
  table.sswide thead th { background:#1f9b8e; color:#fff; position:sticky; top:0; z-index:3; }
  table.sswide thead th.bizh { background:#137a6c; border-bottom:1px solid #0e6657; cursor:pointer; user-select:none; }
  table.sswide thead th.bizh:hover { background:#0e6657; }
  table.sswide thead th.bizh .bx { opacity:.55; font-size:10px; }
  table.sswide thead th.bizh:hover .bx { opacity:1; }
  table.sswide thead th.bizh .bizcode { display:inline-block; margin-left:5px; font-size:10px; font-weight:600; color:#cdeee8; font-family:Consolas,monospace; letter-spacing:.2px; }
  /* 사업장 찾기 — 선택(찾은) 사업장 강조 */
  table.sswide thead th.bizh.ss-find-hit { background:#f59e0b !important; color:#3a2600 !important; box-shadow: inset 0 0 0 3px #b45309; }
  table.sswide thead th.bizh.ss-find-hit .bizcode { color:#3a2600; }
  @keyframes ssFindPulse { 0%{ box-shadow: inset 0 0 0 3px #b45309, 0 0 0 0 rgba(245,158,11,.7);} 100%{ box-shadow: inset 0 0 0 3px #b45309, 0 0 0 12px rgba(245,158,11,0);} }
  table.sswide thead th.bizh.ss-find-hit.ss-find-pulse { animation: ssFindPulse .7s ease-out 2; }
  .ss-hidden-bar { display:flex; align-items:center; flex-wrap:wrap; gap:6px; margin-bottom:8px; font-size:12.5px; }
  .ss-hidden-bar .hb-lbl { color:#6b7a89; font-weight:600; }
  .ss-hidden-bar .hb-chip { background:#eef3f2; border:1px solid var(--logi-border); color:#37475a; border-radius:13px; padding:3px 11px; cursor:pointer; font-weight:600; }
  .ss-hidden-bar .hb-chip:hover { background:#e3efec; border-color:var(--logi-teal); color:#137a6c; }
  table.sswide thead th.prodh { background:#34a99d; font-weight:600; white-space:normal; word-break:break-all; min-width:84px; max-width:96px; font-size:10.5px; line-height:1.25; vertical-align:bottom; top:31px; }
  table.sswide thead th.prodh .pc { display:block; font-family:Consolas,monospace; font-size:9.5px; color:#dff5f1; margin-top:2px; }
  /* 좌측 고정 열(출고장) */
  table.sswide .stick { position:sticky; left:0; z-index:2; min-width:118px; text-align:left; }
  table.sswide thead th.stick { z-index:5; background:#178074; }
  table.sswide tbody td.stick { background:#f4f8f7; font-weight:600; color:#178074; }
  table.sswide tbody td.stick .sub2 { font-weight:400; color:#9aa7b3; font-size:10.5px; }
  table.sswide td.num { text-align:right; font-variant-numeric:tabular-nums; }
  /* 추가 항목 삭제 ✕ */
  table.sswide .delx { display:inline-block; margin-left:4px; color:#ffd9d9; cursor:pointer; font-size:11px; font-weight:700; }
  table.sswide .delx:hover { color:#fff; background:#c0392b; border-radius:8px; padding:0 4px; }
  table.sswide tbody .delx { color:#c0392b; }
  /* 직접 수정 칸 */
  table.sswide td.edit { cursor:text; background:#fffdf0; }
  table.sswide td.edit:hover { background:#fff8d8; }
  table.sswide td.edit:focus { outline:2px solid #1f9b8e; background:#fff; color:#1f2a37; }
  /* 사업장(브랜드) 그룹 구분선 — 헤더부터 끝까지 진하게 이어짐 */
  table.sswide td.gstart, table.sswide th.gstart { border-left:2px solid #0e6657; }
  table.sswide thead th.bizh.gstart, table.sswide thead th.prodh.gstart { border-left:2px solid #0e6657; }
  table.sswide tr.sec td.gstart { border-left:2px solid #5fae9f; }
  table.sswide td.zero { color:#cdd6e0; }
  table.sswide td.colsum, table.sswide th.colsum { background:#eef3f2; font-weight:700; color:#1f2a37; min-width:60px; max-width:80px; width:70px; }
  table.sswide thead th.colsum .sumcnt { display:block; font-size:9px; font-weight:600; color:#dff5f1; margin-top:2px; white-space:normal; line-height:1.15; }
  /* 합계 맨뒤(끝)일 때는 고정 안 함 — 표와 함께 스크롤 */
  /* 합계 맨앞: 출고장 바로 옆에 좌측 고정 */
  table.sswide.sumfront td.colsum, table.sswide.sumfront th.colsum { position:sticky; left:var(--stickw,120px); z-index:2; }
  table.sswide.sumfront thead th.colsum { z-index:4; }
  table.sswide tr.ztot td.colsum { background:#1f2a37; }
  table.sswide tr.sec td.colsum { background:#1f2a37; }
  table.sswide tr.r-now td.colsum { background:#fffaf0; }
  table.sswide tr.r-sel td.colsum { background:#e3f4ef; }
  table.sswide tr.unrow td.colsum { background:#ffe0b0; }
  table.sswide tr.lgrp { cursor:pointer; }
  table.sswide tr.lgrp td { background:#eef3f2; color:#178074; font-weight:700; font-size:12.5px; }
  table.sswide tr.lgrp td.stick { background:#e3efec; }
  table.sswide tr.lgrp:hover td { background:#dcefe9; }
  table.sswide tr.lgrp .zcaret { display:inline-block; width:12px; color:#1f9b8e; font-size:10px; }
  /* ★낱알(출고장) 수량 — 이름 바로 옆(2026-09-02 「낱개에도 숫자」). demo1 td.zone .z-qty 와 같은 규칙 */
  table.sswide td.stick .z-qty { margin-left:7px; font-weight:800; font-size:14.5px; }
  /* ★묶음 합계(lsub) = 합계 3단의 맨 위 — 주황 계열·16px (2026-09-02 「한단계 크게 주황색으로」, demo1 gsub 와 동일) */
  table.sswide tr.lsub td { background:#fbe3c6; font-weight:800; color:#8a4c0d; font-size:16px; }
  table.sswide tr.lsub td.stick { background:#f7d0a0; }
  /* 센터 소계(csub) — 오산센터 묶음 안 물류센터 단위 합계 (2026-08-30). ★색·글자 = 묶음 합계(lsub)와 동일(사용자 요청) */
  /* ★합계 두 줄(센터·입고장) — 같은 자리에서 시작 + 글자 키움 (2026-09-02, 표 기본 13px → 14.5px) */
  table.sswide tr.csub td { background:#c3e2d8; font-weight:800; color:#0b5246; font-size:14.5px; }
  table.sswide tr.csub td.stick { background:#aed8ca; }
  /* 입고장 소계(isub) — 센터 아래 한 단계(2026-09-02 「오산 5 (배송 7 · 직송 1)」). 자리·크기는 csub 와 같고 바탕색만 옅게 */
  table.sswide tr.isub td { background:#dcefe7; font-weight:800; color:#12695a; font-size:14.5px; }
  table.sswide tr.isub td.stick { background:#cbe6dc; }
  /* 「직송」 단어만 빨간 글씨 (2026-08-30 최종 「직송 글자만 빨간색으로」 — 줄 전체 빨강에서 축소) */
  table.sswide .jkw { color:#c0392b; font-weight:800; }
  table.sswide tr.ztot td { background:#1f2a37; font-weight:700; color:#fff; }
  table.sswide tr.ztot td.stick { background:#11161d; color:#fff; }
  table.sswide tr.ztot td.zero { color:#8a98a8; }
  table.sswide tr.unrow td { background:#fff1d6; color:#b3760f; font-weight:600; }
  table.sswide tr.unrow td.stick { background:#ffd9a8; color:#a85700; cursor:help; border-left:3px solid #e8941f; white-space:nowrap; }
  table.sswide tr.unrow td.uhl { background:#ffe0e0; color:#c0392b; font-weight:800; }
  table.sswide tr.unrow td.colsum { background:#ffe0b0; color:#a85700; }
  table.sswide tr.sec td { background:#1f2a37; color:#fff; text-align:left; font-weight:700; }
  table.sswide tr.sec td.stick { position:sticky; left:0; background:#1f2a37; }
  table.sswide tr.r-stock td.num { color:#178074; }
  table.sswide tr.r-month td.num { color:#6b7a89; }
  table.sswide tr.r-now td { background:#fffaf0; }
  table.sswide tr.r-now td.num { color:#c47f17; font-weight:700; }
  table.sswide tr.r-sel td { background:#e3f4ef; }
  table.sswide tr.r-sel td.num { color:#137a6c; font-weight:800; }
  table.sswide tr.r-sel td.stick { background:#cdebe2; color:#137a6c; font-weight:800; border-left:3px solid #1f9b8e; }
  /* 매출액(납품매출액) 행 — 출고량 바로 아래 */
  table.sswide tr.r-sales td { background:#fff7e8; }
  table.sswide tr.r-sales td.num { color:#b3760f; font-weight:700; }
  table.sswide tr.r-sales td.stick { background:#ffeccb; color:#a85700; font-weight:800; border-left:3px solid #e8941f; }
  table.sswide tr.r-sales td.colsum { background:#a85700; color:#fff; }
  /* 매입액 행 */
  table.sswide tr.r-cost td { background:#f0f4f8; }
  table.sswide tr.r-cost td.num { color:#37475a; font-weight:700; }
  table.sswide tr.r-cost td.stick { background:#e4ebf2; color:#37475a; font-weight:800; border-left:3px solid #8a98a8; }
  table.sswide tr.r-cost td.colsum { background:#5b6775; color:#fff; }
  /* 마진 행 (매출−매입) */
  table.sswide tr.r-margin td { background:#eafaf3; }
  table.sswide tr.r-margin td.num { color:#137a6c; font-weight:800; }
  table.sswide tr.r-margin td.num.neg { color:#c0392b; }
  table.sswide tr.r-margin td.stick { background:#d6f0e7; color:#0e6657; font-weight:800; border-left:3px solid #1f9b8e; }
  table.sswide tr.r-margin td.colsum { background:#137a6c; color:#fff; }
  table.sswide tr.r-margin td.colsum.neg { background:#c0392b; }
  table.sswide td.neg { color:#c0392b; font-weight:700; }

  /* 사업장 회전 캐러셀(원통) — 활성 사업장만 또렷+앞으로 돌출, 나머지는 흐리게 뒤로 물러남 */
  table.sswide.ssc-on td:not(.stick):not(.colsum),
  table.sswide.ssc-on thead th.bizh,
  table.sswide.ssc-on thead th.prodh {
    opacity:.34; filter:saturate(.55) blur(.4px);
    transform-origin:center center;
    transition:opacity .7s cubic-bezier(.34,1.56,.64,1), filter .7s ease, box-shadow .7s ease, color .7s ease, transform .7s cubic-bezier(.34,1.56,.64,1);
  }
  /* 초점 사업장: 또렷 + 살짝 크게 앞으로 돌출 */
  table.sswide.ssc-on .ssc-focus {
    opacity:1 !important; filter:none !important;
    position:relative; z-index:6;
    transform:scale(1.06);
    box-shadow:0 6px 16px rgba(20,122,108,.30);
  }
  /* 헤더는 더 크게 돌출시켜 '표시'가 앞으로 튀어나오는 느낌 */
  table.sswide.ssc-on thead th.bizh.ssc-focus {
    background:#0e6657 !important; color:#fff !important; z-index:8;
    transform:translateY(-4px) scale(1.12);
    box-shadow:inset 0 0 0 2px #aef0e7, 0 12px 26px rgba(20,122,108,.5);
  }
  table.sswide.ssc-on thead th.prodh.ssc-focus {
    background:#1f9b8e !important; color:#fff !important; z-index:7;
    transform:translateY(-2px) scale(1.08);
    box-shadow:0 8px 18px rgba(20,122,108,.4);
  }

  /* 존(출고장)별 막대 */
  .zone-grid { display:grid; grid-template-columns:repeat(auto-fill, minmax(150px,1fr)); gap:9px; }
  .zone-bar { border:1px solid var(--logi-border); border-radius:8px; padding:9px 11px; background:#fff; }
  .zone-bar .zb-top { display:flex; justify-content:space-between; font-size:12.5px; margin-bottom:6px; }
  .zone-bar .zb-code { font-weight:700; color:var(--logi-teal-dark); }
  .zone-bar .zb-qty { font-weight:700; color:#1f2a37; }
  .zone-bar .zb-track { height:7px; border-radius:4px; background:#e7edeb; overflow:hidden; }
  .zone-bar .zb-track > i { display:block; height:100%; background:linear-gradient(90deg,#34a99d,#1f9b8e); }
  .zone-bar .zb-inb { font-size:10.5px; color:#9aa7b3; margin-top:4px; }

  /* 재고량/출고량 상태 */
  table.ss-tb td.st-ok { color:var(--logi-teal-dark); }
  table.ss-tb td.st-low { color:#c47f17; font-weight:700; }
  table.ss-tb td.st-neg { color:#c0392b; font-weight:700; }
  .ss-toast { position:fixed; left:50%; top:50%; background:#1f2a37; color:#fff; padding:15px 22px; border-radius:9px; font-size:14px; text-align:center; box-shadow:0 8px 30px rgba(0,0,0,.3); opacity:0; transform:translate(-50%,-50%) scale(.96); transition:.2s; z-index:9999; pointer-events:none; max-width:80vw; }
  .ss-toast.on { opacity:1; transform:translate(-50%,-50%) scale(1); }
  .ss-toast b { color:#aef0e7; }

  /* 출고장 그룹(물류센터) 순서 설정 팝업 */
  .ss-gord-wrap { position:relative; display:inline-flex; }
  .ss-gord-pop { display:none; position:absolute; top:36px; right:0; z-index:60; background:#fff; border:1px solid var(--logi-border);
                 border-radius:8px; box-shadow:0 6px 18px rgba(31,42,55,.18); padding:8px 6px; min-width:260px; max-height:340px; overflow-y:auto; }
  .ss-gord-pop.open { display:block; }
  .ss-gord-pop .go-row { display:flex; align-items:center; justify-content:space-between; gap:8px; padding:6px 10px; font-size:12.5px; color:#37475a; border-radius:6px; }
  .ss-gord-pop .go-row:hover { background:#eef3f2; }
  .ss-gord-pop .go-row .go-btns { display:inline-flex; gap:3px; }
  .ss-gord-pop .go-foot { border-top:1px dashed var(--logi-border); margin-top:4px; padding-top:6px; text-align:center; }

  /* 발주현황표 미리보기 모달 */
  .ss-modal { display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:9998; }
  .ss-modal.on { display:flex; align-items:flex-start; justify-content:center; }
  .ss-modal .box { background:#fff; width:min(1120px,95vw); margin-top:4vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); max-height:90vh; display:flex; flex-direction:column; }
  /* 발주현황표 미리보기: 좌측 목록 + 우측 일자컬럼까지 보이도록 넓게.
     ★위로 조금 올리고 세로도 늘린다(2026-08-01 요청) — 품목코드 연결 표가 생기면서
       모달이 길어져 아래쪽 [작성] 줄이 화면 밖으로 밀리기 쉬웠다. */
  #ssPvOverlay .box { width:min(1600px,96vw); margin-top:1.5vh; max-height:96vh; }
  /* 반영 확인(ssConfirm) — 화면 정중앙 + 다른 오버레이(미리보기·저장·패널·풀스크린)보다 항상 위 (2026-07-24 요청) */
  #ssConfirmOv.on { align-items:center; }
  #ssConfirmOv .box { margin-top:0; width:min(440px,92vw); }
  #ssConfirmOv { z-index:100000; }
  /* 품목 연결 팝업 — 미리보기 모달 '위'에 뜨므로 z-index 를 더 높인다.
     ★공용 알림(_alertBox, 340px 컴팩트)을 쓰지 않는다 — 코드·품명·규격을 나란히 봐야 고를 수 있는데
       좁으면 품명이 세 줄로 접히고 가로 스크롤이 생긴다(2026-08-01 지적). 여기만 넓게. */
  #ssXrefPop { z-index:100001; }
  #ssXrefPop.on { align-items:center; }
  #ssXrefPop .box { margin-top:0; width:min(980px,96vw); }
  #ssXrefPop .xr-row { display:flex; gap:10px; align-items:center; padding:6px 4px; border-top:1px solid #eef2f1; }
  #ssXrefPop .xr-cd  { flex:0 0 110px; color:#137a6c; font-weight:700; }
  #ssXrefPop .xr-nm  { flex:1 1 auto; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  #ssXrefPop .xr-sp  { flex:0 0 160px; color:#6b7a89; font-size:12px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  /* 단가·현재고·최근출고 — 비슷한 후보를 가르는 실제 판단 근거라 숫자는 오른쪽 정렬 */
  #ssXrefPop .xr-n   { flex:0 0 70px; text-align:right; color:#37475a; font-size:12px; white-space:nowrap; }
  #ssXrefPop .xr-wy  { flex:0 0 100px; color:#b3760f; font-size:12px; font-weight:600; }
  /* [연결] 버튼 — 열이 늘면서 눌려 '연/결' 로 두 줄이 됐다(2026-08-01).
     ★button 은 브라우저 기본이 border-box 라 52px 로는 좌우 padding(20px)·테두리를 빼면
       글자 자리가 30px 남짓이라 아슬아슬했다. 넉넉히 잡고 줄바꿈을 막는다. */
  #ssXrefPop .xr-row .ss-btn { flex:0 0 64px; white-space:nowrap; word-break:keep-all; text-align:center; }
  .ss-modal .mh { background:linear-gradient(135deg,#1f9b8e,#137a6c); color:#fff; padding:14px 20px; border-radius:12px 12px 0 0; display:flex; justify-content:space-between; align-items:center; }
  .ss-modal .mh h4 { margin:0; font-size:16px; font-weight:600; }
  .ss-modal .mh .x { cursor:pointer; font-size:22px; line-height:1; color:#fff; opacity:.9; background:none; border:none; }
  .ss-modal .mbar { padding:11px 20px; border-bottom:1px solid var(--logi-border); display:flex; gap:14px; align-items:center; flex-wrap:wrap; font-size:13px; }
  .ss-modal .mbar b { color:#1f2a37; }
  .ss-modal .mbar select { height:32px; border:1px solid var(--logi-border); border-radius:6px; padding:0 8px; font-size:12.5px; }
  .ss-modal .mbody { padding:14px 20px; overflow:auto; }
  .ss-modal .mfoot { padding:12px 20px; border-top:1px solid var(--logi-border); display:flex; justify-content:flex-end; gap:8px; }
  .ss-pvinfo { font-size:12.5px; color:#137a6c; background:#eafaf6; border:1px solid #b9e6dd; border-radius:7px; padding:7px 12px; margin-bottom:10px; }
  .ss-pvinfo.warn { color:#b3760f; background:#fff4e0; border-color:#f0d9a8; }
  .ss-pvinfo .tag { display:inline-block; background:#fff7cc; border:1px solid #e8d894; border-radius:4px; padding:1px 6px; margin:0 2px; font-size:11px; color:#7a6310; }
  /* ★[초기화] — 올린 엑셀을 화면에서 내린다 (2026-08-01 요청). [작성] 하지 않고 닫으면 다음에
     열 때 그 파일이 그대로 남아 있는데, 그건 '이어서 보려고' 일부러 남기는 것이라 지우는 길이
     따로 있어야 한다. 인식결과 줄 오른쪽 끝 — '지금 무슨 파일이 올라와 있나' 를 말하는 자리다. */
  .ss-pvinfo .ss-pvrst { float:right; margin-left:10px; font-size:12px; font-weight:700; color:#8a6b6b;
                         background:#fff; border:1px solid #e0cfcb; border-radius:5px;
                         padding:1px 8px; cursor:pointer; }
  .ss-pvinfo .ss-pvrst:hover { color:#c0392b; border-color:#c0392b; }
  table.ss-pv { border-collapse:collapse; font-size:11.5px; }
  table.ss-pv td, table.ss-pv th { border:1px solid #e3e9e7; padding:3px 7px; white-space:nowrap; max-width:170px; overflow:hidden; text-overflow:ellipsis; }
  table.ss-pv tr.hdr td { background:#eef3f2; font-weight:700; color:#178074; position:sticky; top:0; }
  table.ss-pv td.hl { background:#fff7cc; }
  table.ss-pv td.dlv { background:#e1efff; font-weight:700; color:#1257a8; }   /* 납기일자 컬럼 구분 */
  table.ss-pv td.rn { background:#f4f8f7; color:#9aa7b3; text-align:right; position:sticky; left:0; }
  table.ss-pv tr.badrow td { background:#fdecea; }                                  /* 값이 빠진 행 — 오류내역과 같이 본다 */
  table.ss-pv tr.badrow td.rn { background:#f8d7d3; color:#c0392b; font-weight:700; }
  /* ★품목코드 칸에서 바로 연결 (2026-08-01) — 별도 목록 상자를 없애고 이 표 안에서 끝낸다.
     미연결이면 빨강+밑줄(누를 수 있다는 신호), 연결 예정이면 초록. */
  table.ss-pv td.xrbad { background:#fdecea; color:#c0392b; font-weight:700; cursor:pointer;
                         text-decoration:underline; text-underline-offset:2px; }
  table.ss-pv td.xrbad:hover { background:#fbd9d4; }
  table.ss-pv td.xrpend { background:#e6f7f0; color:#137a6c; font-weight:700; cursor:pointer; }
  table.ss-pv td.xrlnk { color:#137a6c; cursor:pointer; }                          /* 이미 연결된 코드 — 수정·해제하러 들어갈 수 있다 */
  /* 거래처 매칭코드로 풀리는 코드 — 여기서는 못 고친다(상품코드등록 화면이 주인) → 커서·밑줄 없이 색만 */
  table.ss-pv td.xrext { color:#274b8f; }
  /* ★품목코드 앞의 상태 딱지 (2026-08-01 요청) — 색만으로는 "연결이 된 건지" 를 말해 주지 못한다.
     빨강/초록을 못 가르는 눈에도, 흑백으로 뽑아도 읽힌다. */
  table.ss-pv .xrchip { display:inline-block; font-size:10px; font-weight:700; line-height:14px;
                        padding:0 4px; border-radius:3px; margin-right:4px; vertical-align:1px;
                        border:1px solid currentColor; text-decoration:none; }
  /* 딱지가 붙는 만큼 칸이 좁으면 코드가 잘린다 — 이 칸만 폭 제한을 푼다 */
  table.ss-pv td.xrbad, table.ss-pv td.xrpend, table.ss-pv td.xrlnk { max-width:none; }
  /* ★펼친 후보 줄은 원본 자료보다 진하게 (2026-08-01 지적) — 흰 바탕에 가까우면 엑셀 행과
       구분이 안 돼 어디까지가 후보인지 눈에 안 들어온다. 바탕을 한 단계 낮추고 왼쪽에 굵은
       띠를 둘러 '이 묶음은 원본이 아니라 후보' 임을 보이게 한다. */
  table.ss-pv tr.xrsub td { background:#dff0ee !important; white-space:nowrap; max-width:none;
                            text-align:left; padding:5px 10px; color:#2b4a46;
                            border-color:#c2ddd9; border-left:3px solid #4fa295; }
  table.ss-pv tr.xrsub td.rn { border-left:0; background:#cfe6e2 !important; }
  table.ss-pv tr.xrsub .sx-c { display:inline-block; overflow:hidden; text-overflow:ellipsis;
                               white-space:nowrap; vertical-align:bottom; }
  table.ss-pv tr.xrsub .xr-b { display:inline-block; height:21px; line-height:19px; padding:0 8px;
                               font-size:11.5px; border:1px solid var(--logi-border); border-radius:5px;
                               background:#fff; cursor:pointer; }
  table.ss-pv tr.xrsub .xr-b:hover { border-color:#137a6c; }
  /* 업로드 오류내역 — 양식이 다르거나 값이 빠졌을 때 '무엇이 어떻게 다른지'를 목록으로 (2026-07-26) */
  .ss-pverr { font-size:12.5px; background:#fff6f5; border:1px solid #f3c9c3; border-radius:7px; padding:8px 12px; margin-bottom:10px; color:#7a3b34; }
  .ss-pverr .eh { font-weight:700; color:#c0392b; margin-bottom:5px; }
  .ss-pverr ol, .ss-pverr ul { margin:0; padding-left:18px; }
  .ss-pverr li { line-height:1.65; }
  .ss-pverr .bad { color:#c0392b; }
  .ss-pverr .ok  { color:#137a6c; }
  .ss-pverr .dim { color:#8a9199; }
  .ss-pverr .ln  { color:#6b7a89; font-size:11.5px; }
  .ss-pverr.warn { background:#fff9ec; border-color:#f0dcae; color:#7a6310; }
  .ss-pverr.warn .eh { color:#b3760f; }
  /* 이상 없음(초록) — 기본형이 빨간 오류상자라 '문제 없음' 을 그대로 쓰면 경고로 읽힌다.
     품목코드 매핑 점검처럼 '검사했고 괜찮다' 를 알릴 때 쓴다(2026-08-01) */
  .ss-pverr.good { background:#f2faf7; border-color:#cfe8de; color:#1f6f5c; }
  /* 거래처 코드 점검 툴바 — 셀렉트·입력·버튼 높이를 맞춘다(2026-08-01 지적).
     각자 기본 높이가 달라 들쭉날쭉했다. 이 패널에만 적용해 다른 화면은 건드리지 않는다. */
  #panel-xrefAudit .actions { display:flex; align-items:center; gap:6px; }
  #panel-xrefAudit .actions select,
  #panel-xrefAudit .actions input,
  #panel-xrefAudit .actions button { height:30px; line-height:28px; font-size:12.5px;
     box-sizing:border-box; padding:0 12px; margin:0; }
  #panel-xrefAudit .actions select { padding:0 6px; }
  /* 거래처 코드 점검 — 행마다 바로 처리하는 작은 버튼 */
  .xa-b { display:inline-block; height:21px; line-height:19px; padding:0 8px; font-size:11.5px;
          border:1px solid var(--logi-border); border-radius:5px; background:#fff; cursor:pointer;
          white-space:nowrap; color:#37475a; }
  .xa-b:hover { border-color:#137a6c; background:#f3faf8; }
  /* ※ 업로드 프리뷰의 '품목코드 연결' 전용 그리드(.xr-tb/.xr-wrap)는 없앴다 (2026-08-01 요청) —
       같은 품목코드를 위·아래 두 표에서 두 번 보게 되어 번거로웠다. 이제 미리보기 표의
       품목코드 칸에서 바로 연결한다(.ss-pv td.xrbad/.xrpend/.xrlnk, tr.xrsub 참조).
       .xr-b(작은 버튼)는 펼침 줄에서 계속 쓰므로 남긴다. */
  /* '이전 자료' 알림 — 살짝 깜박(2026-07-27 사용자 요청). 10회(약 10초) 뒤엔 빨강 그대로 남는다(계속 깜박이면 눈에 거슬림) */
  @keyframes ssBlink { 0%,100%{ opacity:1 } 50%{ opacity:.28 } }
  .ss-blink { animation: ssBlink 1s ease-in-out 0s 10 both; }

  /* 출고장 변경 알림 — 화면 하단 독립 고정 바 (데시보드2 iframe에서 postMessage 수신, 위너넷 알림바 스타일) */
  #konetAsqBar { position:fixed; bottom:0; left:0; width:100%; height:36px; color:#fff; display:none; align-items:center;
    z-index:10000; overflow:hidden; font-size:13px; font-weight:700; box-shadow:0 -2px 8px rgba(0,0,0,.15);
    background:linear-gradient(135deg,#1e3a5f 0%,#2c5282 100%); }
  body.konet-asqbar-on #if-shipstatus2 { height:calc(100vh - 44px - 36px) !important; }   /* 바 높이만큼 iframe 축소(가림 방지) */
  #konetAsqBar .ka-lbl { flex-shrink:0; height:100%; display:flex; align-items:center; gap:6px; padding:0 14px; background:#e67e22; white-space:nowrap; }
  #konetAsqBar .ka-view { flex:1; height:100%; overflow:hidden; display:flex; align-items:center; }
  #konetAsqBar .ka-track { display:flex; align-items:center; white-space:nowrap; animation:kaMarquee 60s linear infinite; }
  #konetAsqBar .ka-track:hover { animation-play-state:paused; }
  #konetAsqBar .tk-spacer { display:inline-block; flex-shrink:0; width:100vw; }
  @keyframes kaMarquee { 0%{ transform:translateX(0); } 100%{ transform:translateX(-100%); } }
  #konetAsqBar .tk-item { display:inline-block; padding:0 6px; }
  #konetAsqBar .tk-item .z { color:#ffd700; font-weight:800; }
  #konetAsqBar .tk-sep { color:#4a7ab5; margin:0 14px; }
  #konetAsqBar .tk-new{ color:#68d391; } #konetAsqBar .tk-up{ color:#9ae6b4; } #konetAsqBar .tk-dn{ color:#fbd38d; } #konetAsqBar .tk-del{ color:#feb2b2; } #konetAsqBar .tk-mv{ color:#ff7b7b; font-weight:800; }   /* 이동·전환 = 오배송 위험 (2026-09-16, 대시보드2 티커와 같은 색) */
  #konetAsqBar .ka-toggle { flex-shrink:0; margin:0 8px; padding:3px 10px; border-radius:4px; cursor:pointer; font-size:11px; color:#fff;
    white-space:nowrap; background:rgba(255,255,255,.15); border:1px solid rgba(255,255,255,.3); transition:background .2s; }
  #konetAsqBar .ka-toggle:hover { background:rgba(255,255,255,.25); }
  #konetAsqBar .ka-refresh { flex-shrink:0; height:22px; margin-left:8px; border-radius:4px; cursor:pointer; font-size:11px;
    color:#fff; background:rgba(255,255,255,.12); border:1px solid rgba(255,255,255,.3); }
  #konetAsqBar .ka-refresh option { color:#1a202c; }
  #konetAsqBar .ka-refresh-btn { flex-shrink:0; margin-left:6px; padding:2px 8px; border-radius:4px; cursor:pointer; font-size:12px;
    color:#fff; background:rgba(255,255,255,.15); border:1px solid rgba(255,255,255,.3); }
  #konetAsqBar .ka-refresh-btn:hover { background:rgba(255,255,255,.25); }
  #konetAsqBar.clickable .tk-item[data-zone] { cursor:pointer; }   /* 클릭 이동은 대시보드2에서만 */
  #konetAsqBar.clickable .tk-item[data-zone]:hover { text-decoration:underline; text-underline-offset:2px; }
</style>

<script type="text/javascript">
  // 사이드바 메뉴 → 우측 패널 전환 (시연용, 데이터/테이블은 추후)
  function logiGo(key, el){
    document.querySelectorAll('.logi-side a.mi').forEach(function(a){ a.classList.remove('on'); });
    if (el) el.classList.add('on');
    /* ★메뉴를 열 때마다 사용 횟수를 센다 — 상단 <자주 쓰는 메뉴>가 저절로 쌓이는 근거다.
         logiFrame·logiShipView 도 결국 여기를 지나므로 이 한 곳이면 전부 잡힌다.
         (상단 줄에서 눌러 들어온 경우도 같은 메뉴를 세는 것이라 그대로 둔다) */
    if (typeof favUseBump==='function' && el) favUseBump(favLabel(el));
    if (typeof favRender==='function') favRender();
    document.querySelectorAll('.logi-main .panel').forEach(function(p){ p.classList.remove('show'); });
    var t = document.getElementById('panel-'+key);
    if (t) t.classList.add('show');
    var m = document.querySelector('.logi-main'); if (m) m.scrollTop = 0;
    // 출고장 변경 알림 바: 활성 화면(대시보드1/2)에 맞춰 갱신 (그 외 화면은 자동 숨김)
    if (typeof konetAsqRender === 'function') konetAsqRender();
    // 상단 [조회조건 접기] 단추: 이 화면에 접을 것이 있으면 보이고, 없으면 숨는다 (2026-08-28)
    if (typeof konetTbFoldBtnUpd === 'function') konetTbFoldBtnUpd();
    if (typeof closePeriodInit === 'function') closePeriodInit();   // 마감 패널 진입 시 마감월 기본값
  }
  /* ══ 자주 쓰는 메뉴 (최대 5개 · 한 번 담기면 고정) — 2026-08-04 요청 ═══════════════
       · 담는 법 : 메뉴를 열면 <빈 자리에> 저절로 담긴다. 손으로 담으려면 사이드바 메뉴 오른쪽 끝 ☆.
       · 내리는 법 : 상단 칩의 ✕ <하나뿐이다>. 자동으로 밀려나는 일은 없다(2026-08-05).
       · 보관   : localStorage (브라우저별). 서버·세션이 아니라 로그인 없이도 남는다.
       · 실행   : 원래 메뉴의 onclick 을 <그대로> 부른다 — 화면 여는 방법이 두 벌이 되면
                  나중에 한쪽만 고쳐져 어긋난다(logiGo/logiFrame/logiShipView 가 제각각이다).
       · 식별   : data-key 는 겹치는 것이 있어(출고현황표·출고세부조회 모두 shipstatus2)
                  <메뉴 이름>으로 찾는다. 이름이 바뀌면 그 즐겨찾기는 조용히 사라진다(무해). */
  /* [이력] v2 (2026-08-04) — 처음 판에서 담긴 이름에 아이콘이 섞여 있어("📤매출내역") 키를 갈았다.
       그때 두었던 '손댔음' 표시(FAV_TOUCH)는 기본값 자동주입 여부를 가리는 용도였는데,
       아래에서 자동주입 자체를 없앴으므로 지금은 <고정 목록을 저장한 적이 있는가>만 뜻한다. */
  /* ★보관 키 판을 한 번 더 올린다 (2026-08-05) —
       쓰던 브라우저에는 <옛 기본 7개>(매출내역·판매 등록…)가 이미 저장돼 있다. 아래 새 규칙에서는
       자리를 자동으로 갈아치우지 않으므로, 그 7개가 자리를 다 차지한 채 <영영 안 빠진다>.
       키를 갈아 옛 값을 무시한다 — 다들 빈 줄에서 자기 메뉴로 새로 채우게 된다. */
  var FAV_KEY='konetLogiFav3', FAV_TOUCH='konetLogiFav3Set', FAV_USE='konetLogiFavUse',
      /* ★7 → 5 (2026-08-07 요청). 줄이면 이미 7개를 담아 둔 브라우저는 다음 저장 때
           뒤 2개가 조용히 잘려 나간다(favLoad·favSave 가 다 slice 로 자른다) — 그대로 둔다.
           지금 당장 5개로 보이게 하려면 칩의 ✕ 로 내리면 된다. */
      FAV_ORDER='konetLogiFavOrder2', FAV_MAX=5;
  /* ★★초기 자동셋팅은 하지 않는다 (2026-08-05 요청 "초기 시작은 자동셋팅 무시").
       종전에는 첫 진입에 기본 7개(매출내역·판매 등록…)를 미리 담아 두었다. 그러면 정작 내가 쓰는
       메뉴가 들어올 자리가 <처음부터 다 차 있어> 한 칸도 남지 않는다 — 아래 '자리는 대체하지 않는다'
       규칙과 겹치면 기본값이 영영 안 빠지는 셈이 된다. 그래서 <빈 줄>로 시작하고,
       쓰는 메뉴가 순서대로 5칸을 채우게 둔다. 안내문(#favHint)이 빈 줄의 뜻을 알려 준다. */
  var FAV_DEFAULT=[];
  /* ── 사용 횟수 ────────────────────────────
       메뉴를 열 때마다 센다. 담기는 <쓰면 저절로> 이지만(2026-08-04 "추가 업무가 뒤에 안 붙네요"),
       ★2026-08-05 부터 이 숫자는 <누구를 들이고 뺄지>를 정하지 않는다 — 칩 툴팁 표시용일 뿐. */
  function favUseLoad(){ try{ var v=JSON.parse(localStorage.getItem(FAV_USE)||'{}'); return (v&&typeof v==='object')?v:{}; }catch(e){ return {}; } }
  function favUseSave(u){ try{ localStorage.setItem(FAV_USE, JSON.stringify(u)); }catch(e){} }

  /* ── 화면에 보이는 <자리>는 고정이다 (2026-08-04 "다른 게 선택되는 것처럼") ──────
       ★쓸 때마다 많이 쓴 순으로 다시 줄 세우면, 누르는 순간 칩들이 자리를 바꿔 버린다.
         내가 누른 자리에 다른 메뉴가 와서 <엉뚱한 게 선택된 것처럼> 보인다.
       그래서 <표시 순서(FAV_ORDER)>를 따로 저장하고 한 번 잡힌 자리는 움직이지 않는다.
       ★이 목록이 화면에 보이는 그 자체다 — 7칸을 채우고 나면 ✕ 로 내리기 전까지 그대로다. */
  function favOrderLoad(){
    try{ var v=JSON.parse(localStorage.getItem(FAV_ORDER)||'null'); return Array.isArray(v)?v:null; }
    catch(e){ return null; }
  }
  function favOrderSave(l){ try{ localStorage.setItem(FAV_ORDER, JSON.stringify(l.slice(0,FAV_MAX))); }catch(e){} }

  function favLoad(){
    var o=favOrderLoad();
    if(o===null){ o=FAV_DEFAULT.filter(favFind).slice(0,FAV_MAX); favOrderSave(o); }   // 첫 진입 = 빈 줄(자동셋팅 없음)
    return o.filter(favFind).slice(0,FAV_MAX);          // 사라진 메뉴는 조용히 걸러 낸다
  }
  /* ★★자리는 <대체하지 않는다> (2026-08-05 요청 "삭제 하지 않으면 7개 고정 · 다른 내용이 대체가 아니구").
       메뉴를 열 때 — 횟수를 세고, 목록에 없으면 <빈 자리에만> 새로 넣는다.
       7칸이 다 차면 그것으로 끝이다. 아무리 많이 써도 남의 자리를 밀어내지 않는다.
       자리를 바꾸려면 사용자가 칩의 ✕(favDrop)로 <직접 내려야> 한다.
       왜 : 종전에는 가장 적게 쓴 자리를 자동으로 갈아치웠다. 그러면 잠깐 다른 화면을 몇 번 들락거린 것만으로
            늘 쓰던 메뉴가 소리 없이 사라져, 있던 자리에 손이 갔다가 엉뚱한 화면이 열린다.
            사용 횟수(FAV_USE)는 이제 <몇 번 썼는지 보여 주는 용도>로만 남는다. */
  function favUseBump(nm){
    if(!nm) return;
    var u=favUseLoad();
    u[nm]=(u[nm]||0)+1;
    favUseSave(u);

    var o=favOrderLoad(); if(o===null){ favLoad(); o=favOrderLoad()||[]; }
    if(o.indexOf(nm)>=0) return;                        // 이미 있다 — 자리 그대로
    if(o.length>=FAV_MAX) return;                       // ★다 찼으면 그대로 둔다(대체 없음)
    o.push(nm); favOrderSave(o);
  }
  /* 손으로 고정한 목록(★) — 종전의 저장 구조를 그대로 쓴다 */
  function favPins(){
    try{
      if(localStorage.getItem(FAV_TOUCH)!=='1') return [];
      var v=JSON.parse(localStorage.getItem(FAV_KEY)||'[]');
      return Array.isArray(v)?v.slice(0,FAV_MAX):[];
    }catch(e){ return []; }
  }
  function favSave(l){
    try{
      localStorage.setItem(FAV_KEY, JSON.stringify(l.slice(0,FAV_MAX)));
      localStorage.setItem(FAV_TOUCH, '1');                                // 이제부터는 사용자 목록
    }catch(e){}
  }
  /* ★메뉴 이름은 <글자 노드만> 모아 만든다 (2026-08-04 수정).
       종전엔 textContent 를 썼는데, 그러면 아이콘(<span class="ic">📤</span>)과
       뒤에 붙인 ☆ 까지 이름에 섞여 "📤매출내역☆" 가 된다. 담을 때 붙인 이름과
       나중에 찾을 때 만든 이름이 서로 달라 <아무 일도 안 일어난 것처럼> 보였다. */
  function favLabel(a){
    var f=a.getAttribute ? a.getAttribute('data-favnm') : '';   /* 이름이 겹치는 메뉴(실적그래프 ▸ 정산실적)는 구분용 이름을 쓴다 (2026-12-08) */
    if(f) return f;
    var s='';
    for(var i=0;i<a.childNodes.length;i++){
      var c=a.childNodes[i];
      if(c.nodeType===3) s+=c.nodeValue;           // 글자 노드만 — 아이콘·☆·캐럿 제외
    }
    return s.replace(/\s+/g,' ').trim();
  }
  /* 사이드바의 <실제 메뉴> 중 이름이 같은 것 (즐겨찾기 목록 자신은 뺀다) */
  function favFind(nm){
    var hit=null;
    document.querySelectorAll('.logi-side a.mi').forEach(function(a){
      if(hit) return;
      if(favLabel(a)===nm) hit=a;
    });
    return hit;
  }
  /* ☆ = 담기/빼기. (자리 대체가 없어진 뒤로 '고정'은 📌 표시 + 담는 통로 구실만 한다)
       ★고정해도 <자리는 그대로>다 — 앞으로 끌어올리면 그것도 화면이 출렁이는 원인이 된다.
       ★★7칸이 다 차 있으면 <넣지 않고 알린다> (2026-08-05) — 여기서 남의 자리를 갈아치우면
         'favUseBump 는 대체 안 하는데 ☆ 는 대체한다' 가 되어 규칙이 두 벌이 된다.
         내리는 길은 오직 하나, 칩의 ✕ 다. */
  function favToggle(ev, nm){
    ev.preventDefault(); ev.stopPropagation();        // 메뉴 자체가 열리지 않게
    var l=favPins(), i=l.indexOf(nm);
    if(i>=0) l.splice(i,1);
    else{
      var o=favLoad().slice();
      if(o.indexOf(nm)<0){
        if(o.length>=FAV_MAX){
          var msg='⭐ 자주 쓰는 메뉴는 '+FAV_MAX+'개까지입니다. 위 줄에서 ✕ 로 하나를 내린 뒤 담아 주세요.';
          if(typeof ssToast==='function') ssToast(msg); else alert(msg);
          return;
        }
        o.push(nm); favOrderSave(o);                  // 빈 자리에만 들어간다
      }
      l.push(nm);
    }
    favSave(l); favRender();
  }
  /* 상단 줄의 ✕ = 그 메뉴만 자리에서 내린다 — 고정을 풀고 사용 횟수도 0 으로 되돌린다.
     ★자리를 비우는 길은 이것 하나뿐이다(자동 대체 없음). 비운 칸은 <다음에 여는 메뉴>가 채운다 —
       내리자마자 저절로 다른 게 들어오지는 않는다(그 메뉴를 실제로 열어야 들어온다). */
  function favDrop(ev, nm){
    if(ev){ ev.preventDefault(); ev.stopPropagation(); }
    favSave(favPins().filter(function(x){ return x!==nm; }));
    favOrderSave(favLoad().filter(function(x){ return x!==nm; }));
    var u=favUseLoad(); delete u[nm]; favUseSave(u);
    favRender();
  }
  /* 비우기 = 7칸을 통째로 비운다(고정·사용횟수까지). 다시 쓰는 메뉴부터 순서대로 채워진다 */
  function favClear(){
    favSave([]); favOrderSave([]); favUseSave({});
    favRender();
  }
  function favRun(nm){
    var a=favFind(nm); if(!a) { favOrderSave(favLoad().filter(function(x){return x!==nm;})); favRender(); return; }
    /* 접혀 있는 펼침메뉴 안에 있으면 그 묶음을 펼쳐 준다(어디서 왔는지 보이게) */
    /* 2단(거래처 발주 등록 안)이면 바깥 묶음(매출 관리)도 함께 — 그래서 while 로 거슬러 올라간다 (2026-11-13) */
    var sub=a.closest('.sub-menu');
    while(sub){
      if(!sub.classList.contains('open')){
        sub.classList.add('open');
        var head=sub.previousElementSibling;
        if(head && head.classList.contains('has-sub')) head.classList.add('open');
      }
      sub=sub.parentElement ? sub.parentElement.closest('.sub-menu') : null;
    }
    a.click();
  }
  function favRender(){
    var l=favLoad(), list=document.getElementById('favList');
    if(!list) return;
    /* 비어 있어도 줄은 남긴다 — 담긴 게 생기면 안내를 감춘다 */
    var hint=document.getElementById('favHint'), clr=document.getElementById('favClearBtn');
    if(hint) hint.style.display = l.length ? 'none' : '';
    if(clr)  clr.style.display  = l.length ? '' : 'none';
    /* ★가득 찼으면 그렇다고 적어 둔다 — 자동 대체가 없어졌으므로, 새 메뉴가 안 올라오는 것이
         고장이 아니라 <자리가 없어서>임을 이 한 마디로 알 수 있어야 한다 */
    var cnt=document.getElementById('favCnt');
    cnt.textContent = l.length ? '('+l.length+'/'+FAV_MAX+(l.length>=FAV_MAX?' · 가득 참':'')+')' : '';
    cnt.title = l.length>=FAV_MAX ? '자리가 다 찼습니다 — ✕ 로 하나를 내리면 그 자리에 다음에 여는 메뉴가 들어옵니다' : '';
    /* 지금 열려 있는 화면과 같은 이름이면 켜 준다 */
    var curNm=''; var onMi=document.querySelector('.logi-side a.mi.on'); if(onMi) curNm=favLabel(onMi);
    var pin=favPins(), u=favUseLoad();
    list.innerHTML = l.map(function(nm){
      var a=favFind(nm), ic='⭐';
      if(a){ var s=a.querySelector('.ic'); if(s) ic=s.textContent; }
      var q=String(nm).replace(/'/g,"\\'"), isPin=pin.indexOf(nm)>=0;
      return '<a class="favmi'+(nm===curNm?' on':'')+'" onclick="favRun(\''+q+'\')"'
           +   ' title="'+nm+(isPin?' — 고정됨':(u[nm]?' — '+u[nm]+'번 사용':''))+'">'
           +   (isPin?'<span class="pin" title="고정됨">📌</span>':'')
           +   '<span>'+ic+'</span>'+nm
           +   '<span class="x" title="이 메뉴 내리기" onclick="favDrop(event,\''+q+'\')">✕</span>'
           + '</a>';
    }).join('');
    /* 사이드바 메뉴의 ☆/★ = <고정 여부>를 나타낸다(목록에 있는지가 아니라) */
    var full = l.length>=FAV_MAX;
    document.querySelectorAll('.logi-side a.mi').forEach(function(a){
      var st=a.querySelector('.fav'); if(!st) return;
      var on = pin.indexOf(favLabel(a))>=0;
      st.textContent = on ? '★' : '☆';
      st.classList.toggle('on', on);
      st.title = on ? '고정 해제'
                    : (full ? '자주 쓰는 메뉴가 '+FAV_MAX+'개로 가득 찼습니다 — 위 줄에서 ✕ 로 하나를 내려 주세요'
                            : '자주 쓰는 메뉴에 담기 (최대 '+FAV_MAX+'개)');
    });
  }
  /* 메뉴마다 ☆ 를 달아 둔다 — 펼침메뉴(has-sub)는 화살표 자리라 뺀다 */
  function favInit(){
    document.querySelectorAll('.logi-side a.mi').forEach(function(a){
      if(a.classList.contains('has-sub') || a.querySelector('.fav')) return;
      var nm=favLabel(a); if(!nm) return;
      var s=document.createElement('span');
      s.className='fav'; s.textContent='☆';
      s.setAttribute('onclick', "favToggle(event,'"+nm.replace(/'/g,"\\'")+"')");
      a.appendChild(s);
    });
    favRender();
  }
  if(document.readyState==='loading') document.addEventListener('DOMContentLoaded', favInit);
  else favInit();

  // 자체완결 화면(회사/사용자·공통코드)을 우측 iframe 패널에 로드 (사이드메뉴 종속)
  function logiFrame(key, url, el){
    logiGo(key, el);
    var f = document.getElementById('if-'+key);
    if (f) {
      var cur = f.getAttribute('src') || '';
      if (!cur || cur === 'about:blank') { f.src = url; }   // 비어있으면(최초/재진입) 로드 — 이미 로드됐으면 상태 유지
      /* ★세션이 끊긴 채 눌러 '로그인 화면'이 들어가 있으면 다시 부른다 (2026-08-06).
           컨트롤러가 세션 없을 때 로그인 뷰를 돌려주는데, 위 규칙(이미 로드면 유지) 때문에
           재로그인 뒤 메뉴를 다시 눌러도 그 빈 화면이 그대로 남아 "화면이 안 뜬다"가 된다.
           같은 출처라 안쪽 문서를 볼 수 있다 — 로그인 입력칸이 보이면 새로 로드. */
      else {
        try {
          var d = f.contentDocument;
          if (d && d.getElementById('userId')) { f.src = url; }
          /* ★다시 보일 때 그 화면에 알려 준다 (2026-09-13 「기존 정보 바꿔도 매입·판매등록에 적용 안 돼 로그아웃했다 들어가야」)
               iframe 은 한 번 뜨면 로그아웃 전까지 그대로라, 기준자료(상품·거래처·매칭코드)를 처음 한 번 읽은 화면은
               다른 화면에서 고친 내용을 모른다. 화면이 window.konetShown() 을 두면 다시 보일 때마다 부른다(없으면 아무 일 없음).
             ★자주 쓰는 메뉴 칩도 메뉴의 click 을 그대로 부르므로 이 길을 탄다. */
          else if (f.contentWindow) {
            /* 회사 설정을 먼저 다시 읽는다 (2026-09-17 「데이터 수정 후 연관 조회 바로 안 됨」) — comp-set.js 를 쓰는 화면만 이 함수가 있다 */
            try { if (typeof f.contentWindow.konetSetReload === 'function') f.contentWindow.konetSetReload(); } catch(e2) {}
            if (typeof f.contentWindow.konetShown === 'function') f.contentWindow.konetShown();
          }
        } catch(e) {}
      }
      f.setAttribute('data-loaded','1');
    }
  }
  // 출고업무관리 서브메뉴 → 대시보드2 패널 표시 + 보기모드(출고장별/사업장별/품목별) 전환 요청
  function logiShipView(view, el){
    logiFrame('shipstatus2','${pageContext.request.contextPath}/admin/logistics_demo1.do', el);   // 패널 표시·로드·메뉴 활성
    var f = document.getElementById('if-shipstatus2');
    var send = function(){ try{ if (f && f.contentWindow) f.contentWindow.postMessage({type:'d2view', view:view}, '*'); }catch(e){} };
    send(); setTimeout(send, 350);   // 방금 로드된 경우 대비 재전송
  }
  /* 태블릿 메뉴 열고 닫기 (2026-08-02) — 폭 ≤1100px 에서만 CSS 가 사이드바를 화면 밖에 세워 둔다.
     여기서는 body 클래스만 켜고 끈다(위치·애니메이션은 전부 konet-notebook.css). */
  function konetSideToggle(force){
    var on = (force===undefined) ? !document.body.classList.contains('konet-side-open') : !!force;
    document.body.classList.toggle('konet-side-open', on);
  }
  /* 메뉴를 고르면 닫는다 — 안 닫으면 고른 화면이 오버레이에 가려 안 보인다.
     ★서브메뉴 펼치기(has-sub)는 예외 — 그건 하위 항목을 보려고 누른 것이라 닫으면 안 된다. */
  document.addEventListener('click', function(e){
    if(!document.body.classList.contains('konet-side-open')) return;
    var t = e.target, a = null;
    while(t && t !== document){ if(t.classList && t.classList.contains('mi')){ a = t; break; } t = t.parentNode; }
    if(a && !a.classList.contains('has-sub')) konetSideToggle(false);
  });
  // 주메뉴(기준정보관리 등) 접기/펼치기 토글
  function logiToggleSub(sub, el){
    var box = document.getElementById('sub-'+sub);
    if (!box) return;
    var open = box.classList.toggle('open');
    if (el) el.classList.toggle('open', open);
  }
  // 로그아웃 — 사이드바 맨 하단 메뉴 (2026-07-31). 확인 후 세션 종료(/user/loginOutAct.do → 로그인 화면)
  //  ★확인창은 공통 표준 _confirmBox(ui-message.js) — ssConfirm(발주 반영 확인 전용 teal 모달)을 쓰지 말 것(제목 '반영 확인'이 어긋남).
  function logiLogout(){
    _confirmBox({
      msg: '로그아웃 하시겠습니까?', icon: '🚪', okText: '로그아웃', okColor: 'blue',
      onOk: function(){ location.href='${pageContext.request.contextPath}/user/loginOutAct.do'; }
    });
  }
  // 사용자 전환 (2026-12-08) — 상단 줄 [👤 사용자 전환] → 아이디·비밀번호 → /user/loginChk.do(로그인 화면과 같은 길) 성공하면 메인을 다시 연다.
  //  ★loginChk 가 세션 값(s_user_id·s_user_nm·s_main_gu…)을 새 사람으로 덮어쓴다 — 로그아웃을 거치지 않아도 된다.
  //  ★비밀번호는 저장하지 않는다. 회사코드+아이디만 최근 목록(localStorage konetUserSwRecent2, 8개)에 남긴다 · 회사코드 칸(기본 = 지금 회사, 다른 기관이면 고친다). 직원 목록은 /emp/users.do 로 추천(datalist).
  var USW_COMP='<%= session.getAttribute("s_comp_cd")==null ? "" : String.valueOf(session.getAttribute("s_comp_cd")).trim().replace("\\","").replace("'","") %>';
  var USW_COMPNM='<%= session.getAttribute("s_comp_nm")==null ? "" : String.valueOf(session.getAttribute("s_comp_nm")).trim().replace("\\","").replace("'","") %>';
  var USW_ME='<%= session.getAttribute("s_user_id")==null ? "" : String.valueOf(session.getAttribute("s_user_id")).trim().replace("\\","").replace("'","") %>';
  function userSwEsc(v){ return String(v==null?'':v).replace(/[&<>"']/g,function(c){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); }
  /* 최근 전환 = [{c:회사코드, i:아이디}] 최대 8개 — 회사코드 칸에 맞는 아이디만 추천한다(다른 기관 계정과 섞이지 않게) */
  function userSwRecent(){ try{ var a=JSON.parse(localStorage.getItem('konetUserSwRecent2')||'[]'); return Array.isArray(a)?a.filter(function(x){ return x && x.c && x.i; }):[]; }catch(e){ return []; } }
  var USW_USERS=[];   /* 지금 회사 직원(/emp/users.do) — 회사코드 칸이 지금 회사일 때만 추천에 쓴다 */
  function userSwBuild(){
    var m=document.getElementById('userSwMask'); if(m) return m;
    m=document.createElement('div'); m.id='userSwMask';
    var nowNm=(document.querySelector('.side-user b')||{}).textContent||USW_ME;
    m.innerHTML='<div id="userSwCard" role="dialog" aria-modal="true">'
      +'<h4>👤 사용자 전환</h4><div class="now">지금 : <b>'+userSwEsc(nowNm)+'</b> ('+userSwEsc(USW_ME)+')'+(USW_COMPNM ? ' · '+userSwEsc(USW_COMPNM) : '')+'<br>로그아웃 없이 바로 바꿉니다 — 다른 기관이면 회사코드를 바꾸세요</div>'
      +'<label for="userSwComp">회사코드</label><input id="userSwComp" list="userSwCompList" autocomplete="off" spellcheck="false" placeholder="회사코드">'
      +'<datalist id="userSwCompList"></datalist>'
      +'<label for="userSwId">아이디</label><div class="idw" id="userSwIdw"><input id="userSwId" autocomplete="off" spellcheck="false" placeholder="바꿀 직원 아이디">'
      +'<span class="arr" id="userSwArr" title="직원 목록 펼치기">▼</span><div id="userSwPop"></div></div>'
      +'<label for="userSwPw">비밀번호</label><input id="userSwPw" type="password" autocomplete="off" placeholder="그 직원의 비밀번호">'
      +'<div class="err" id="userSwErr"></div>'
      +'<div class="btns"><button type="button" class="no" onclick="userSwClose()">취소</button><button type="button" class="ok" id="userSwGo" onclick="userSwGo()">전환</button></div></div>';
    document.body.appendChild(m);
    m.addEventListener('mousedown',function(e){ if(e.target===m) userSwClose(); });
    m.addEventListener('keydown',function(e){
      if(e.isComposing||e.keyCode===229) return;
      if(e.key==='Escape') userSwClose();
      else if(e.key==='Enter'){ e.preventDefault();
        if(e.target.id==='userSwComp') document.getElementById('userSwId').focus();
        else if(e.target.id==='userSwId' && !document.getElementById('userSwPw').value) document.getElementById('userSwPw').focus();
        else userSwGo(); }
    });
    document.getElementById('userSwComp').addEventListener('input', userSwFill);   /* 회사코드를 바꾸면 그 회사 아이디만 추천 */
    /* 아이디 목록 — 화살표 = 전부 펼치기/접기 · 글자를 치면 맞는 것만 · ↓↑ 로 고르고 Enter · 줄을 누르면 넣고 비밀번호 칸으로 */
    var idi=document.getElementById('userSwId'), pop=document.getElementById('userSwPop');
    document.getElementById('userSwArr').addEventListener('mousedown',function(e){ e.preventDefault(); if(userSwPopOn()) userSwPopClose(); else { userSwPopShow(true); idi.focus(); } });
    idi.addEventListener('input',function(){ userSwPopShow(false); });
    idi.addEventListener('keydown',function(e){
      if(e.isComposing||e.keyCode===229) return;
      if(e.key==='ArrowDown' || e.key==='ArrowUp'){ e.preventDefault(); if(!userSwPopOn()){ userSwPopShow(true); return; }
        var n=USW_SHOWN.length; if(!n) return; USW_CUR = e.key==='ArrowDown' ? (USW_CUR+1)%n : (USW_CUR<=0 ? n : USW_CUR)-1; userSwPopPaint(); }
      else if(e.key==='Enter' && userSwPopOn() && USW_CUR>=0){ e.preventDefault(); e.stopPropagation(); userSwPick(USW_CUR); }
      else if(e.key==='Escape' && userSwPopOn()){ e.stopPropagation(); userSwPopClose(); }
      else if(e.key==='Tab') userSwPopClose();
    });
    pop.addEventListener('mousedown',function(e){ var it=e.target.closest && e.target.closest('.it'); if(!it) return; e.preventDefault(); userSwPick(parseInt(it.getAttribute('data-i'),10)); });
    m.addEventListener('mousedown',function(e){ var w=document.getElementById('userSwIdw'); if(w && !w.contains(e.target)) userSwPopClose(); });
    return m;
  }
  var USW_OPTS=[], USW_SHOWN=[], USW_CUR=-1;   /* 아이디 목록 = [{id,nm,rec}] · 지금 보이는 것 · 고른 줄 */
  function userSwPopOn(){ var w=document.getElementById('userSwIdw'); return !!w && w.classList.contains('open'); }
  function userSwPopClose(){ var w=document.getElementById('userSwIdw'); if(w) w.classList.remove('open'); USW_CUR=-1; }
  function userSwPopShow(all){
    var w=document.getElementById('userSwIdw'), pop=document.getElementById('userSwPop'), q=(document.getElementById('userSwId').value||'').trim().toLowerCase();
    USW_SHOWN = (all || !q) ? USW_OPTS.slice() : USW_OPTS.filter(function(o){ return o.id.toLowerCase().indexOf(q)>=0 || (o.nm||'').toLowerCase().indexOf(q)>=0; });
    USW_CUR=-1;
    if(!all && !USW_SHOWN.length){ userSwPopClose(); return; }   /* 치는 중에 맞는 것이 없으면 접는다(화살표로 열었을 때만 「없음」 안내) */
    pop.innerHTML = USW_SHOWN.length ? USW_SHOWN.map(function(o,i){ return '<div class="it" data-i="'+i+'"><b>'+userSwEsc(o.id)+'</b><span>'+userSwEsc(o.nm)+'</span>'+(o.rec ? '<em>최근</em>' : '')+'</div>'; }).join('')
      : '<div class="none">추천할 아이디가 없습니다 — 아이디를 직접 적으세요</div>';
    w.classList.add('open'); pop.scrollTop=0;
  }
  function userSwPopPaint(){ var its=document.querySelectorAll('#userSwPop .it'); for(var i=0;i<its.length;i++){ its[i].classList.toggle('cur', i===USW_CUR); if(i===USW_CUR && its[i].scrollIntoView) its[i].scrollIntoView({ block:'nearest' }); } }
  function userSwPick(i){ var o=USW_SHOWN[i]; if(!o) return; document.getElementById('userSwId').value=o.id; userSwPopClose(); document.getElementById('userSwErr').textContent=''; document.getElementById('userSwPw').focus(); }
  function userSwFill(){
    var cl=document.getElementById('userSwCompList'); if(!document.getElementById('userSwPop')) return;
    var comp=(document.getElementById('userSwComp').value||'').trim(), rec=userSwRecent(), seen={}, ch='', cs={}, nmOf={}, opts=[];
    if(comp===USW_COMP) USW_USERS.forEach(function(u){ nmOf[String(u.userId||'').trim()]=u.userNm||''; });
    var okIds=null; if(comp===USW_COMP && USW_USERS.length){ okIds={}; USW_USERS.forEach(function(u){ okIds[String(u.userId||'').trim()]=1; }); }   /* 지금 회사면 쓰는 계정(사용여부 'N' 빠짐)만 — 2026-12-08 */
    rec.forEach(function(x){ if(x.c===comp && !(comp===USW_COMP && x.i===USW_ME) && !(okIds && !okIds[x.i]) && !seen[x.i]){ seen[x.i]=1; opts.push({ id:x.i, nm:nmOf[x.i]||'', rec:true }); } });
    if(comp===USW_COMP) USW_USERS.forEach(function(u){ var id=String(u.userId||'').trim(); if(id && id!==USW_ME && !seen[id]){ seen[id]=1; opts.push({ id:id, nm:u.userNm||'', rec:false }); } });
    USW_OPTS=opts; if(userSwPopOn()) userSwPopShow(true);
    if(cl){ [USW_COMP].concat(rec.map(function(x){ return x.c; })).forEach(function(c){ if(c && !cs[c]){ cs[c]=1; ch+='<option value="'+userSwEsc(c)+'">'+(c===USW_COMP ? '지금 회사' : '최근 전환')+'</option>'; } }); cl.innerHTML=ch; }
  }
  /* ★전환해도 보던 화면 그대로 (2026-12-08 사용자 「사용자전환하면 해당화면은 변동없게」) — 켜져 있던 메뉴(.mi.on)의 data-key + 글자를 sessionStorage 에 적고,
       새로 열린 메인이 그 메뉴를 다시 누른다(userSwRestore). 새 사람에게 그 메뉴가 없으면(권한) 기본 화면 그대로. 화면 안 입력·조회 조건은 남지 않는다. */
  function userSwKeep(){
    try{ var a=document.querySelector('.logi-side a.mi.on'); if(!a) return;
      sessionStorage.setItem('konetUserSwKeep', JSON.stringify({ k:a.getAttribute('data-key')||'', t:(a.textContent||'').replace(/\s+/g,' ').trim() })); }catch(e){}
  }
  function userSwRestore(){
    var v=null; try{ v=JSON.parse(sessionStorage.getItem('konetUserSwKeep')||'null'); sessionStorage.removeItem('konetUserSwKeep'); }catch(e){}
    if(!v || !v.t) return;
    var a=null; document.querySelectorAll('.logi-side a.mi').forEach(function(x){ if(!a && (x.getAttribute('data-key')||'')===v.k && (x.textContent||'').replace(/\s+/g,' ').trim()===v.t) a=x; });
    if(!a || a.classList.contains('on') || a.style.display==='none') return;   /* 새 사람에게 없는(권한 — 서버가 안 그림)·숨긴 메뉴면 기본 화면 그대로 */
    var sub=a.closest('.sub-menu');
    while(sub){ if(!sub.classList.contains('open')){ sub.classList.add('open'); var h=sub.previousElementSibling; if(h && h.classList.contains('has-sub')) h.classList.add('open'); }
      sub = sub.parentElement ? sub.parentElement.closest('.sub-menu') : null; }
    a.click();
  }
  (function(){ var go=function(){ setTimeout(userSwRestore, 400); };
    if(document.readyState==='loading') document.addEventListener('DOMContentLoaded', go); else go(); })();
  /* 단추를 줄 맨 끝으로 — 글자 크기 단추(#favZoom)는 ui-fontsize.js 가 나중에 맨 끝에 붙이므로, 붙은 뒤 그 뒤로 다시 옮긴다(최대 6초) */
  function userSwMount(){
    var btn=document.getElementById('userSwBtn'); if(!btn) return;
    var nm=((document.querySelector('.side-user b')||{}).textContent||USW_ME||'').trim();
    btn.querySelector('.nm').textContent = nm || '사용자 전환';
    var n=0, t=setInterval(function(){
      n++; var bar=btn.parentNode, zoom=document.getElementById('favZoom');
      if(bar && bar.lastElementChild!==btn) bar.appendChild(btn);
      if(zoom || n>40) clearInterval(t);
    }, 150);
  }
  if(document.readyState==='loading') document.addEventListener('DOMContentLoaded', userSwMount); else userSwMount();
  function userSwOpen(){
    var m=userSwBuild(); m.classList.add('on');
    var id=document.getElementById('userSwId'), pw=document.getElementById('userSwPw');
    document.getElementById('userSwComp').value=USW_COMP;   /* 기본 = 지금 회사 — 다른 기관이면 고친다 */
    id.value=''; pw.value=''; document.getElementById('userSwErr').textContent=''; document.getElementById('userSwGo').disabled=false;
    userSwFill();
    try{ fetch('${pageContext.request.contextPath}/emp/users.do',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'',credentials:'same-origin'})
      .then(function(r){ return r.json(); }).then(function(d){ if(d && d.result==='OK'){ USW_USERS=d.list||[]; userSwFill(); } }).catch(function(){}); }catch(e){}
    setTimeout(function(){ id.focus(); },30);
  }
  function userSwClose(){ userSwPopClose(); var m=document.getElementById('userSwMask'); if(m) m.classList.remove('on'); var pw=document.getElementById('userSwPw'); if(pw) pw.value=''; }
  function userSwGo(){
    var comp=(document.getElementById('userSwComp').value||'').trim(), id=(document.getElementById('userSwId').value||'').trim(), pw=document.getElementById('userSwPw').value||'', err=document.getElementById('userSwErr'), go=document.getElementById('userSwGo');
    if(!comp){ err.textContent='회사코드를 입력하세요.'; document.getElementById('userSwComp').focus(); return; }
    if(!id){ err.textContent='아이디를 입력하세요.'; document.getElementById('userSwId').focus(); return; }
    if(!pw){ err.textContent='비밀번호를 입력하세요.'; document.getElementById('userSwPw').focus(); return; }
    err.textContent=''; go.disabled=true; go.textContent='전환 중…';
    var body='compCd='+encodeURIComponent(comp)+'&userId='+encodeURIComponent(id)+'&passWd='+encodeURIComponent(pw);
    fetch('${pageContext.request.contextPath}/user/loginChk.do',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'},body:body,credentials:'same-origin'})
      .then(function(r){ return r.json(); })
      .then(function(d){
        if(!d || d.error_code!=='00000'){ go.disabled=false; go.textContent='전환'; document.getElementById('userSwPw').value=''; err.textContent=(d && d.error_mess) || '전환하지 못했습니다.'; document.getElementById('userSwPw').focus(); return; }
        try{ var a=userSwRecent().filter(function(x){ return !(x.c===comp && x.i===id); }); a.unshift({c:comp, i:id}); localStorage.setItem('konetUserSwRecent2', JSON.stringify(a.slice(0,8))); }catch(e){}
        /* 로그인 화면 「아이디 저장」(base_login.jsp 의 sejong_saved_*)을 켜 둔 PC 면 바꾼 회사·아이디로 맞춘다 — 안 그러면 다음 로그인 화면에 옛 기관이 뜬다. 꺼 둔 PC 는 손대지 않는다 */
        try{ if(localStorage.getItem('sejong_saved_user_id')!==null || localStorage.getItem('sejong_saved_comp_cd')!==null){ localStorage.setItem('sejong_saved_comp_cd', comp); localStorage.setItem('sejong_saved_user_id', id); } }catch(e){}
        userSwKeep();
        location.href='${pageContext.request.contextPath}/main.do';
      })
      .catch(function(){ go.disabled=false; go.textContent='전환'; err.textContent='전환 요청 중 오류가 발생했습니다.'; });
  }
  // 마감관리 기간(년월) 기본값 = 현재월. 각 마감 패널 진입 시 표시용
  function closePeriodInit(){
    try{
      var d=new Date(), ym=d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2);
      ['closeSalesYm','closeCostYm','closeStockYm','closeStatusYm'].forEach(function(id){ var e=document.getElementById(id); if(e && !e.value) e.value=ym; });
      var sf=document.getElementById('closeSalesFrom'); if(sf && !sf.value) salesYmSync();   // 매출마감 시작/종료 = 마감월 전체
      var cf=document.getElementById('closeCostFrom'); if(cf && !cf.value) costYmSync();     // 매입마감 시작/종료 = 마감월 전체
      var kf=document.getElementById('closeStockFrom'); if(kf && !kf.value) stockYmSync();   // 재고마감 시작/종료 = 마감월 전체
    }catch(e){}
  }
  // 마감월 → 시작일자(1일)·종료일자(말일) 자동 세팅
  function salesYmSync(){
    var ym=(document.getElementById('closeSalesYm')||{}).value||''; if(!ym) return;
    var y=+ym.slice(0,4), m=+ym.slice(5,7);
    var last=new Date(y, m, 0).getDate();
    var f=document.getElementById('closeSalesFrom'), t=document.getElementById('closeSalesTo');
    if(f) f.value=ym+'-01';
    if(t) t.value=ym+'-'+('0'+last).slice(-2);
  }
  /* 그리드 한 페이지 행수 — 공통(2026-07-22 요청).
     25행이면 표가 화면 아래로 넘어가 페이지를 스크롤해야 했다. 18행이 한 화면 기준(2026-07-22 사용자 확정).
     쓰는 곳 : 매출내역 4탭(OH_ROWS) · 입고내역(INB_PAGE)
              ※ 재고현황 STK_PAGE 는 10으로 빠졌다 — 아래 ②수불 내역과 한 화면에 같이 놔야 해서(2026-07-25)
              · 마감관리 — 매출마감 품목탭(SALES_PAGE)·출고장탭(행단위) / 매입마감(COST_ROWS)
                / 재고마감(STOCK_ROWS) / 마감현황(STAT_ROWS)
     ※ 2026-07-25: 매출마감 사업장탭의 SALES_PAGE_G(그룹 12개 단위) 예외는 없앴다 — 전부 '행 18개' 단위로 통일.
       (표들이 페이지 버튼 대신 lzMount 자동 스크롤로 바뀌면서 그룹 단위로 자를 이유가 사라졌다) */
  var KONET_GRID_ROWS = 18;

  // ── 마감 집계: 출고(TBL_SHIPOUT_MST) × 단가이력/마스터 → 화면별 재집계 ──
  function _cnum(v){ return (v==null||v==='')?'0':(Math.round(Number(v))||0).toLocaleString(); }   /* ||0 : -0 이 「-0」으로 찍히지 않게 (2026-10-21 재고마감 재고금액) */
  function _cesc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
  /* 금액 근거 배지 — 매출액이 어디서 왔는지.
       정산 / 정산안분 = 정산서(출고장이 준 실제 청구금액). 안분은 그 키에 사업장이 여러 곳이라 수량비율로 나눈 것.
       이력 / 마스터   = 정산서가 아직 안 와서 판매단가로 계산한 추정치. */
  function _srcBadge(map){
    var keys=Object.keys(map||{}); if(!keys.length) return '';
    var txt=(keys.indexOf('마스터')>=0 && keys.indexOf('이력')>=0) ? '이력+마스터' : keys[0];
    var col= (txt==='출고미상' || txt==='매입가없음') ? '#c0392b'
           : (txt.indexOf('정산')===0) ? '#1a73c7'
           : (txt==='전표' || txt==='토더' || txt==='대상' || txt==='동원') ? '#1a73c7'
           : txt==='이력' ? '#137a6c' : (txt==='마스터' ? '#a85700' : '#7f8c9a');
    var tip= (txt==='정산')     ? '정산서 금액 그대로'
           : (txt==='정산안분') ? '정산서 금액을 사업장별 출고수량 비율로 안분'
           : (txt==='출고미상') ? '정산서에는 있는데 출고 자료가 없는 건 — 수량·매입액은 정산서 기준 추정입니다. 발주현황표를 올리면 정상 줄로 흡수됩니다.'
           : (txt==='전표')     ? '판매등록으로 직접 입력한 매출(정산서 밖 직접판매)' : (txt==='대상') ? '대상 발주(옛 줄) — 2026-10-26 부터 대상은 판매전표가 매출·재고의 주인이라 새 줄은 여기 안 잡힌다' : (txt==='토더') ? '토더 발주 = 매출(2026-09-22) — 수량 × 토더 판매가(엑셀 매입가, 부가세 포함) · 거래처 「토더」' : (txt==='동원') ? '동원홈푸드 등록 = 매출(2026-10-29) — 수량 × 판매가(부가세 별도) · 거래처 「동원홈푸드」'
           /* 매입단가를 어디서도 못 찾은 건 — 종전엔 '마스터'로 뭉뚱그려져 값을 찾은 것처럼 보였다.
              매입액이 0으로 잡혀 마진율이 100%로 뜨므로 반드시 눈에 띄어야 한다(2026-07-25). */
           : (txt==='매입가없음') ? '이 품목의 매입단가가 상품마스터에도 이력에도 없습니다.\n매입액이 0으로 잡혀 순마진·마진율이 실제보다 크게 나옵니다. 매입등록을 하거나 상품마스터 매입가를 채워 주세요.'
           : (txt==='추정')     ? '출고 자료가 없어 정산수량 × 매입단가로 추정한 매입액'
           : '정산서 미도착 — 판매단가로 계산한 추정치';
    return ' <span style="font-size:11px;font-weight:700;color:'+col+'" title="'+tip+'">('+txt+')</span>';
  }
  function _closeAgg(rows, keyFn){
    var m={}, order=[];
    rows.forEach(function(r){
      var k=keyFn(r);
      if(!m[k]){ m[k]={ s:r, outQty:0, salesAmt:0, costAmt:0, marginAmt:0, saleSrc:{}, inSrc:{} }; order.push(k); }
      var o=m[k];
      o.outQty+=(+r.outQty||0); o.salesAmt+=(+r.salesAmt||0); o.costAmt+=(+r.costAmt||0); o.marginAmt+=(+r.marginAmt||0);
      if(r.saleSrc) o.saleSrc[r.saleSrc]=1; if(r.inSrc) o.inSrc[r.inSrc]=1;
    });
    return order.map(function(k){ return m[k]; });
  }
  /* 조회 진행바 — 표 자리에 띄운다. 응답이 오면 렌더가 통째로 덮으므로 따로 지울 필요가 없다.
       wrap 안에 그리므로 화면 마크업은 손대지 않는다. 진행률을 알 수 없어 무한 바(퍼센트 없음). */
  function qBusy(wrapId, pagerId, msg){
    var w=document.getElementById(wrapId);
    if(w){ w._lz=null; w.style.maxHeight=''; w.innerHTML='<div class="qbox"><div class="qprog"><i></i></div><div class="qmsg">'+(msg||'조회 중…')+'<small></small></div></div>';
      /* 가는 줄 대신 상자 안 굵은 바 + 걸린 시간(초) (2026-12-31 「줄로 진행표시 말고」). 표가 그려져 상자가 사라지면 시계도 멈춘다 */
      var s=w.querySelector('small'), t0=Date.now(), iv=setInterval(function(){ if(!s.isConnected){ clearInterval(iv); return; } s.textContent=' ('+Math.round((Date.now()-t0)/1000)+'초)'; }, 1000); }
    var p=pagerId&&document.getElementById(pagerId); if(p) p.innerHTML='';
  }
  function qFail(wrapId, msg){
    var w=document.getElementById(wrapId);
    if(w) w.innerHTML='<div class="qmsg" style="color:#c0392b">'+(msg||'조회에 실패했습니다.')+'</div>';
  }
  var CLOSE_UI={ sales:['closeSalesWrap','closeSalesPager'], cost:['closeCostWrap','closeCostPager'],
                 stock:['closeStockWrap','closeStockPager'], status:['closeStatusWrap','closeStatusPager'] };
  function closeLoad(kind){
    var ymId={sales:'closeSalesYm',cost:'closeCostYm',stock:'closeStockYm',status:'closeStatusYm'}[kind];
    var ymEl=document.getElementById(ymId);
    var ym=ymEl?ymEl.value:''; if(!ym){ swAlert('마감월을 선택하세요.','warning'); return; }
    var ctx='${pageContext.request.contextPath}';
    var url = kind==='stock' ? '/shipout/selectStockClosing.do'
            : kind==='cost'  ? '/shipout/selectInboundClosing.do'
            : '/shipout/selectClosing.do';
    var body='ym='+encodeURIComponent(ym);
    if(kind==='sales'){   // 매출마감 = 기간(시작~종료일자) 우선
      var f=(document.getElementById('closeSalesFrom')||{}).value||'', to=(document.getElementById('closeSalesTo')||{}).value||'';
      if(f && to) body+='&fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(to);
    }
    if(kind==='cost'){    // 매입마감 = 기간(시작~종료일자) 우선
      var cf=(document.getElementById('closeCostFrom')||{}).value||'', ct=(document.getElementById('closeCostTo')||{}).value||'';
      if(cf && ct) body+='&fromDt='+encodeURIComponent(cf)+'&toDt='+encodeURIComponent(ct);
    }
    if(kind==='stock'){   // 재고마감 = 기간(시작~종료일자) 우선
      var kf=(document.getElementById('closeStockFrom')||{}).value||'', kt=(document.getElementById('closeStockTo')||{}).value||'';
      if(kf && kt) body+='&fromDt='+encodeURIComponent(kf)+'&toDt='+encodeURIComponent(kt);
    }
    var ui=CLOSE_UI[kind]||[];
    qBusy(ui[0], ui[1], '집계 중입니다… (정산서 대사 포함이라 자료가 많으면 몇 초 걸립니다)');
    fetch(ctx+url, { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:body })
      .then(function(r){ return r.text(); })
      .then(function(t){ var j; try{ j=JSON.parse(t); }catch(e){ qFail(ui[0],'마감 응답 오류'); swAlert('마감 응답 오류','error'); return; }
        var rows=(j&&j.data)||[];
        if(kind==='sales'){ _salesRows=rows; _salesCollapsed={}; _salesAllCollapsed=false; _salesUpdAllBtn(); salesRenderTab(); salesLoadUnmatched(body); }
        else if(kind==='cost'){ _costRows=rows; _costCollapsed={}; _costAllCollapsed=false; costUpdAllBtn(); costRender(); }
        else if(kind==='stock') closeRenderStock(rows);
        else closeRenderStatus(rows);
        if(kind==='sales'||kind==='cost'||kind==='stock') closeStatusScreen(kind);   // 화면별 확정상태 버튼 반영
      })
      .catch(function(e){ qFail(ui[0], '통신오류 — '+_cesc(e.message)); swAlert('통신오류: '+e.message,'error'); });
  }
  // ── 재고마감: 2탭(매입처별/품목) + 소계·접기펼치기 + 행 페이징 ──
  var _stockRows=[], _stockTab='vendor', STOCK_ROWS=KONET_GRID_ROWS, _stockCollapsed={}, _stockAllCollapsed=false;
  function stockYmSync(){
    var ym=(document.getElementById('closeStockYm')||{}).value||''; if(!ym) return;
    var y=+ym.slice(0,4), m=+ym.slice(5,7), last=new Date(y,m,0).getDate();
    var f=document.getElementById('closeStockFrom'), t=document.getElementById('closeStockTo');
    if(f) f.value=ym+'-01'; if(t) t.value=ym+'-'+('0'+last).slice(-2);
  }
  function stockTab(t){
    _stockTab=t;
    Array.prototype.forEach.call(document.querySelectorAll('#stockTabs .ctab'), function(b){ b.classList.toggle('on', b.getAttribute('data-t')===t); });
    document.getElementById('stockAllBtn').style.display = (t==='vendor')?'':'none';
    stockRender();
  }
  function stockToggleKey(k, tr){ _lzKeep('closeStockWrap', k, tr, function(){ _stockCollapsed[k]=!_stockCollapsed[k]; stockRender(); }); }   /* 보던 자리 그대로(2026-11-18) */
  function stockUpdAllBtn(){ var b=document.getElementById('stockAllBtn'); if(b) b.innerHTML=_stockAllCollapsed?'⊞ 전체 펼치기':'⊟ 전체 접기'; }
  function stockToggleAll(){
    if(_stockAllCollapsed){ _stockCollapsed={}; _stockAllCollapsed=false; }
    else { var seen={}, gi=0; _stockView().forEach(function(r){ var gk=r.vendorCd||'(미지정)'; if(!(gk in seen)){ seen[gk]=gi; _stockCollapsed['k#'+gi]=true; gi++; } }); _stockAllCollapsed=true; }
    stockUpdAllBtn(); stockRender();
  }
  function closeRenderStock(rows){ _stockRows=rows; _stockCollapsed={}; _stockAllCollapsed=false; stockUpdAllBtn(); stockRender(); }
  // 재고 숫자셀 7개(기초·입고·출고·조정·기말·평균·재고금액) — showAvg=false면 평균 공란
  // ★이름을 _stkCells → _closeStkCells 로 (2026-10-21 「재고마감 이 내용 무엇인지」 — 품목코드 탭에 [object Object] 가 찍히고 숫자 칸이 비었다).
  //   js/winct/logi-oh.js(2026-09-30 재고현황 분리)가 같은 이름 _stkCells(x,neg,sh) 를 전역으로 정의해 이 함수를 덮어썼다 — 재고현황용은 칸 정의 배열을 돌려줘 글자로 찍히면 [object Object],… 가 된다
  function _closeStkCells(beg,inq,out,adj,end,avg,amt,showAvg){
    return '<td style="text-align:right">'+_cnum(beg)+'</td><td style="text-align:right">'+_cnum(inq)+'</td>'
      +'<td style="text-align:right">'+_cnum(out)+'</td><td style="text-align:right">'+_cnum(adj)+'</td>'
      +'<td style="text-align:right;font-weight:700">'+_cnum(end)+'</td>'
      +'<td style="text-align:right">'+(showAvg?_cnum(avg):'')+'</td><td style="text-align:right">'+_cnum(amt)+'</td>';
  }
  var _stockQ='';
  function _stockView(){ if(!_stockQ) return _stockRows; return _stockRows.filter(function(r){ return (''+(r.prodCd||'')).toLowerCase().indexOf(_stockQ)>=0 || (''+(r.prodNm||'')).toLowerCase().indexOf(_stockQ)>=0
      || (''+(r.vendorNm||'')).toLowerCase().indexOf(_stockQ)>=0 || (''+(r.vendorCd||'')).toLowerCase().indexOf(_stockQ)>=0; }); }   /* 매입처 이름·코드도 (2026-11-19 사용자 「매입처 검색도 가능하게」) — 매입처로 걸리면 그 매입처의 품목이 전부 나온다 */   /* 품목코드/품목명 검색 — 두 탭 공통 · 합계·소계·건수도 거른 것만 (2026-10-31, 매출마감 _salesView 와 같은 꼴) */
  function _stockQNote(){ return _stockQ ? ' · <span style="color:#137a6c">🔎 \''+_cesc(_stockQ)+'\' 검색중</span>' : ''; }
  function stockSearch(){ var el=document.getElementById('stockQ'); _stockQ=((el&&el.value)||'').trim().toLowerCase(); stockRender(); }
  function stockRender(){
    var wrap=document.getElementById('closeStockWrap'), sum=document.getElementById('closeStockSum'), pg=document.getElementById('closeStockPager');
    var thead='<thead><tr><th>품목코드</th><th>품목명</th><th style="text-align:right">기초</th><th style="text-align:right">입고</th><th style="text-align:right">출고</th><th style="text-align:right">조정</th><th style="text-align:right">기말</th><th style="text-align:right">이동평균단가</th><th style="text-align:right">재고금액</th></tr></thead>';
    var rows=_stockView(), g={b:0,i:0,o:0,a:0,e:0,amt:0};
    rows.forEach(function(r){ g.b+=(+r.beginQty||0); g.i+=(+r.inQty||0); g.o+=(+r.outQty||0); g.a+=(+r.adjQty||0); g.e+=(+r.endQty||0); g.amt+=((+r.endQty||0)*(+r.avgInPrice||0)); });
    if(!rows.length){ sum.textContent=(_stockRows.length&&_stockQ)?('\''+_stockQ+'\' 검색 결과가 없습니다. (품목코드/품목명/매입처)'):'해당 기간 재고 수불 내역이 없습니다.'; wrap.innerHTML=''; wrap._lz=null; pg.innerHTML=''; return; }
    var totalRow='<tr class="close-total"><td colspan="2" style="text-align:left">■ 총합계</td>'+_closeStkCells(g.b,g.i,g.o,g.a,g.e,0,g.amt,false)+'</tr>';
    var _iRow=function(r){ var amt=(+r.endQty||0)*(+r.avgInPrice||0);
      return '<tr><td>'+_cesc(r.prodCd)+'</td><td class="txt-l">'+_cesc(r.prodNm)+'</td>'+_closeStkCells(+r.beginQty||0,+r.inQty||0,+r.outQty||0,+r.adjQty||0,+r.endQty||0,+r.avgInPrice||0,amt,true)+'</tr>'; };

    var head='<table class="logi-tb">'+thead+'<tbody>'+totalRow;
    if(_stockTab==='item'){
      sum.innerHTML='총 <b>'+rows.length.toLocaleString()+'</b>품목 · 기말 <b>'+_cnum(g.e)+'</b> · 재고금액 <b>'+_cnum(g.amt)+'</b>'+_stockQNote();
      /* fill — 화면 바닥까지 채운다 (2026-08-28 「100% 인데 빈공간이 있어서 조금 확대」).
         pad 84 = 아래 행수 안내줄 + ※ 설명줄 자리 — 46(기본)이면 설명줄이 화면 밖으로 밀린다. */
      lzMount({ wrap:wrap, pager:'closeStockPager', head:head, list:rows, rowFn:_iRow, rows:STOCK_ROWS, capTop:320, fill:true, pad:84 });
      return;
    }
    // 매입처별
    var groups=[], gmap={};
    rows.forEach(function(r){ var gk=r.vendorCd||'(미지정)'; var gg=gmap[gk]; if(!gg){ gg=gmap[gk]={label:gk, nm:'', items:[], b:0,i:0,o:0,a:0,e:0,amt:0}; groups.push(gg); } if(!gg.nm && r.vendorNm) gg.nm=r.vendorNm;   /* 매입처 이름(2026-11-18 「재고마감도」) — 안 오면 코드만 */ gg.items.push(r); gg.b+=(+r.beginQty||0); gg.i+=(+r.inQty||0); gg.o+=(+r.outQty||0); gg.a+=(+r.adjQty||0); gg.e+=(+r.endQty||0); gg.amt+=((+r.endQty||0)*(+r.avgInPrice||0)); });
    sum.innerHTML='총 <b>'+groups.length+'</b>매입처 · 기말 <b>'+_cnum(g.e)+'</b> · 재고금액 <b>'+_cnum(g.amt)+'</b>'+_stockQNote();
    var _gRow=function(gi){ var gg=groups[gi], c=!!_stockCollapsed['k#'+gi], car=c?'▶':'▼';
      return '<tr class="close-grp" data-k="k#'+gi+'" onclick="stockToggleKey(\'k#'+gi+'\', this)"><td colspan="2" style="text-align:left"><span class="ccar">'+car+'</span><b>'+_cesc(gg.nm||gg.label)+'</b>'+(gg.nm?' <span class="bizcd" title="매입처 코드">'+_cesc(gg.label)+'</span>':'')+' <span style="color:#5b6b7a;font-weight:600">(품목 '+gg.items.length+'종)</span></td>'+_closeStkCells(gg.b,gg.i,gg.o,gg.a,gg.e,0,gg.amt,false)+'</tr>'; };
    var rowsD=[];
    groups.forEach(function(gg,gi){ rowsD.push({t:'g',gi:gi}); if(!_stockCollapsed['k#'+gi]) gg.items.forEach(function(o){ rowsD.push({t:'i',gi:gi,o:o}); }); });
    lzMount({ wrap:wrap, pager:'closeStockPager', head:head, list:rowsD, rows:STOCK_ROWS, capTop:320, fill:true, pad:84,
              rowFn:function(r){ return (r.t==='g')?_gRow(r.gi):_iRow(r.o); } });
  }
  // ── 매출마감: 3탭(출고장별/사업장별/품목) + 총합계·소계·접기펼치기·페이징 ──
  var _salesRows=[], _salesTab='zone', SALES_PAGE=KONET_GRID_ROWS, _salesCollapsed={};
  var CLOSE_DCGROUP=window.konetDc.GROUP;   // ★단일 원천 asset/js/dc-map.js(TBL_DC_MST) — 2026-09-16 통합
  function _zoneGroup(r){   // 출고장(대표) = 물류센터 그룹 (대시보드1 참조)
    var dcCd=(''+(r.dcCd||'')).trim(), dcNm=(''+(r.dcNm||'')).trim();
    return CLOSE_DCGROUP[dcCd] || (/제주/.test(dcNm) ? '오산센터' : (dcNm||'(출고장 미지정)'));
  }
  var _salesQ='';
  function _salesView(){   // 품목코드/품목명 검색 필터 (3탭 공통 — 집계 전 원천 행에 적용)
    var base=window.slcDcView ? slcDcView(_salesRows) : _salesRows;   /* 🏬 출고장 콤보(2026-11-18 · logi-oh.js) — 세 탭 공통 */
    if(!_salesQ) return base;
    var biz=true;   /* 사업장 이름·코드도 찾는다 — 세 탭 모두 (2026-12-25 「사업장 검색되게」 · 종전엔 사업장별 탭만, 2026-11-18) */
    return base.filter(function(r){
      return (''+(r.itemCd||'')).toLowerCase().indexOf(_salesQ)>=0 || (''+(r.itemNm||'')).toLowerCase().indexOf(_salesQ)>=0
          || (biz && ((''+(r.bizNm||'')).toLowerCase().indexOf(_salesQ)>=0 || (''+(r.bizCd||'')).toLowerCase().indexOf(_salesQ)>=0))
          /* 직접판매 묶음 이름(대상·동원홈푸드·토더·직접판매(전표))으로도 — 그 묶음 줄이 모두 나온다. 매출내역과 같은 규칙 (2026-12-31 「여기도 검색조건 동일하게」) */
          || ((/^(DAESANG|DONGWON|TODER|TRX)$/.test(''+(r.dcCd||'')) || /^직접판매/.test(''+(r.dcNm||''))) && (''+(r.dcNm||'')).toLowerCase().indexOf(_salesQ)>=0);
    });
  }
  /* 검색어가 «사업장 이름·코드»로 걸린 줄 — 품목명 뒤에 그 사업장을 붙여 왜 나왔는지 보이게 (2026-12-31 「우리는 검색이유」 → 「품목명 뒤에 사업장 이름 붙여줘」).
     출고장별·품목코드 탭에는 사업장 칸이 없어 이유가 안 보였다. 품목코드·품목명으로 걸린 줄에는 붙이지 않는다. 표시만 — 금액·줄 수는 그대로. */
  function _salesWhyMark(rows, agg, keyFn){
    if(!_salesQ) return;
    var has=function(v){ return (''+(v||'')).toLowerCase().indexOf(_salesQ)>=0; }, m={};
    rows.forEach(function(r){
      /* 묶음 이름(토더·대상·동원홈푸드·직접판매)으로 걸린 줄에도 그 줄의 사업장을 붙인다 (2026-12-31 「여기에도 사업장 표시 품목명 뒤에」) */
      var grp=(/^(DAESANG|DONGWON|TODER|TRX)$/.test(''+(r.dcCd||'')) || /^직접판매/.test(''+(r.dcNm||''))) && has(r.dcNm);
      if(has(r.itemCd) || has(r.itemNm) || !(has(r.bizNm) || has(r.bizCd) || grp)) return;
      var k=keyFn(r), nm=(''+(r.bizNm||r.bizCd||'')).trim(); if(!nm) return;
      (m[k]=m[k]||{})[nm]=1;
    });
    agg.forEach(function(o){ var w=m[keyFn(o.s)]; o.why=w?Object.keys(w):null; });
  }
  function _salesWhyTag(o){
    if(!o.why || !o.why.length) return '';
    var all=o.why.join(', '), txt=o.why.slice(0,2).join(', ')+(o.why.length>2 ? ' 외 '+(o.why.length-2)+'곳' : '');
    return ' <span style="color:#b26a00;font-size:11.5px;font-weight:500" title="이 줄이 나간 사업장 (검색어가 사업장·묶음 이름에 걸렸습니다) — '+_cesc(all).replace(/"/g,'&quot;')+'">🏢 '+_cesc(txt)+'</span>';
  }
  function _salesQNote(){ return (window.slcDcNote?slcDcNote():'')+(_salesQ ? ' · <span style="color:#137a6c">🔎 \''+_cesc(_salesQ)+'\' 검색중</span>' : ''); }
  /* 출고미상 경고 — 정산서에는 있는데 출고 자료에 짝이 없어 이 마감에서 통째로 빠진 금액.
       마감은 출고 테이블에서 출발하므로 구조상 못 잡는다. 확정 전에 눈에 띄게 띄운다(2026-07-25).
       실측 2026-07: 113건 16,640,146원 — 금액의 2/3가 '품목 자체가 출고에 없는' 발주현황표 누락 의심분. */
  var _salesUnmatched=[];
  function salesLoadUnmatched(body){
    _salesUnmatched=[];
    fetch('${pageContext.request.contextPath}/shipout/selectClosingUnmatched.do', { method:'POST',
      headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:body })
      .then(function(r){ return r.json(); })
      .then(function(j){ _salesUnmatched=(j&&j.data)||[]; salesRenderTab(); })
      .catch(function(){});   // 경고 표시용 부가 조회 — 실패해도 마감 화면은 그대로 쓴다
  }
  function _salesUnNote(){
    if(!_salesUnmatched.length) return '';
    var n=_salesUnmatched.length, amt=0; _salesUnmatched.forEach(function(r){ amt+=(+r.salesAmt||0); });
    var tip='정산서에는 있는데 출고 자료가 없는 건입니다. 매출에는 포함했지만(매출내역과 같은 기준)\n출고 자료가 비어 있으니 발주현황표를 확인해 주세요.\n대사키 = 납품일자 + 출고장 + 품목코드\n\n금액 큰 순:\n';
    _salesUnmatched.slice(0,5).forEach(function(r){
      tip += '· '+_ohDateFmt(r.dlvDt)+' '+(r.dcNm||'')+' '+(r.itemNm||r.itemCd||'')+' — '+_cnum(r.salesAmt)+'원\n';
    });
    if(n>5) tip += '… 외 '+(n-5)+'건';
    return ' · <span style="color:#c0392b;font-weight:800;cursor:pointer;text-decoration:underline" onclick="salesUnmatchedGo()"'
      + ' title="'+_cesc(tip)+'">⚠ 출고미상 '+n.toLocaleString()+'건 · '+_cnum(amt)+'원 포함</span>';
  }
  function _salesNote(){ return _salesQNote()+_salesUnNote()+(window.closeNoCostNote?closeNoCostNote(_salesRows,'sales'):''); }   /* 매입가 없는 품목 경고(2026-09-16 P2-f) — 함수는 logi-oh.js */
  // 경고 클릭 → 매출내역 ④ 정산서 원본 탭으로. 기간은 마감 조회기간 그대로 넘긴다
  function salesUnmatchedGo(){
    var f=(document.getElementById('closeSalesFrom')||{}).value||'', t=(document.getElementById('closeSalesTo')||{}).value||'';
    var mi=document.querySelector('.mi[data-key="outHist"]');
    if(typeof logiGo==='function') logiGo('outHist', mi);
    var sf=document.getElementById('slsFrom'), stt=document.getElementById('slsTo');
    if(sf&&f) sf.value=f; if(stt&&t) stt.value=t;
    ohTab('settle');
    ohQuery();
  }
  function salesSearch(){
    var el=document.getElementById('salesQ');
    _salesQ=((el&&el.value)||'').trim().toLowerCase();
    _salesCollapsed={}; _salesAllCollapsed=false; _salesUpdAllBtn();
    salesRenderTab();
  }
  function salesTab(t){
    _salesTab=t; _salesAllCollapsed=false; _salesUpdAllBtn();
    Array.prototype.forEach.call(document.querySelectorAll('#salesTabs .ctab'), function(b){ b.classList.toggle('on', b.getAttribute('data-t')===t); });
    var fw=document.getElementById('bizFrWrap'), fc=document.getElementById('bizFrChk'), sq=document.getElementById('salesQ');
    if(fw) fw.style.display=(t==='biz')?'inline-flex':'none'; if(fc) fc.checked=_bizFrOn;
    salesRenderTab();
  }
  var _salesAllCollapsed=false;
  function _salesUpdAllBtn(){ var b=document.getElementById('salesAllBtn'); if(b) b.innerHTML=_salesAllCollapsed?'⊞ 전체 펼치기':'⊟ 전체 접기'; }
  function salesToggleAll(){
    if(_salesAllCollapsed){ salesExpandAll(); _salesAllCollapsed=false; }
    else { salesCollapseAll(); _salesAllCollapsed=true; }
    _salesUpdAllBtn();
  }
  function salesExpandAll(){ _salesCollapsed={}; salesRenderTab(); }
  function salesCollapseAll(){   // 현재 탭 전체 그룹 접기 (렌더와 동일 순서로 키 재계산)
    var tab=_salesTab; if(tab==='item') return;
    if(tab==='zone'){
      var az=_closeAgg(_salesView(), function(r){ return _zoneGroup(r)+'~'+(r.dcCd||'')+'~'+r.itemCd; });
      var L1=[], l1m={};
      az.forEach(function(o){ var k1=_zoneGroup(o.s); var g1=l1m[k1]; if(!g1){ g1=l1m[k1]={l2:[],l2m:{}}; L1.push(g1); } var k2=(o.s.dcCd||'')+'|'+(o.s.dcNm||''); if(!g1.l2m[k2]){ g1.l2m[k2]=1; g1.l2.push(k2); } });
      L1.forEach(function(g1,i1){ _salesCollapsed['z1#'+i1]=true; g1.l2.forEach(function(_,i2){ _salesCollapsed['z2#'+i1+'.'+i2]=true; }); });
    } else {
      /* 사업장별 — 프랜차이즈 줄과 매장 줄을 다 접는다(프랜차이즈 합계 · 단독 매장만 남는다) */
      var bt=_bizTree(_salesView());
      bt.L1.forEach(function(e){ if(e.fr) _salesCollapsed['bf#'+e.label]=true; });
      bt.stores.forEach(function(g){ _salesCollapsed['bs#'+g.key]=true; });
    }
    salesRenderTab();
  }
  /* ★접기·펼치기 뒤에도 보던 자리 그대로 (2026-11-18 사용자 「표시 접기하면 다른 곳으로 이동함」 → 「매입마감 재고마감 마감현황도 같이」) —
     마감 표들은 18줄씩 이어 붙이는 방식(lzMount)이라 다시 그리면 앞 18줄만 남고 스크롤이 맨 위로 돌아갔다(아래쪽 묶음을 접으면 화면이 딴 데로 갔다).
     _lzKeep(표 id, 열쇠, 누른 줄, 다시 그리기) : ① 누르기 전에 「몇 줄까지 붙어 있었나」와 「누른 줄이 표 안에서 어느 높이에 있었나」를 적어 두고
     ② 다시 그린 뒤 그만큼 다시 붙이고 ③ 누른 줄(data-k 가 같은 줄)이 같은 높이에 오게 스크롤을 맞춘다. 줄을 못 찾으면 전 스크롤 값으로.
     쓰는 곳 = 매출마감(salesToggleKey) · 재고마감(stockToggleKey) · 매입마감(costToggleKey) · 마감현황(statToggleKey) · 입고 목록(inbToggle) — 묶음 줄에는 data-k 와 this 를 단다. */
  function _lzKeep(wrapId, k, tr, redraw){
    var w=document.getElementById(wrapId), z=w&&w._lz, from0=z?z.from:0, st=w?w.scrollTop:0, off=null;
    try{ if(w && tr && tr.getBoundingClientRect) off=tr.getBoundingClientRect().top - w.getBoundingClientRect().top; }catch(e){}
    redraw();
    if(!w) return;
    try{
      var z2=w._lz;
      if(z2){ var want=Math.min(from0, z2.list.length); for(var g=0; z2.from<want && g<3000; g++) lzFill(w); }
      var row=null, rs=w.querySelectorAll('tr[data-k]');
      for(var i=0;i<rs.length;i++) if(rs[i].getAttribute('data-k')===k){ row=rs[i]; break; }
      if(row && off!=null){
        var kz=(typeof kzF==='function')?kzF():1;
        w.scrollTop += ((row.getBoundingClientRect().top - w.getBoundingClientRect().top) - off)/kz;
      } else w.scrollTop=st;
    }catch(e){}
  }
  function salesToggleKey(k, tr){ _lzKeep('closeSalesWrap', k, tr, function(){ _salesCollapsed[k]=!_salesCollapsed[k]; salesRenderTab(); }); }
  function salesToggle(idx){ var k=_salesTab+'#'+idx; _salesCollapsed[k]=!_salesCollapsed[k]; salesRenderTab(); }
  function _salesItemRow(o, indent){   // 품목 상세행 — indent 만큼 앞 빈칸(들여쓰기)
    var inU=o.outQty?o.costAmt/o.outQty:0, saU=o.outQty?o.salesAmt/o.outQty:0, pad='';
    for(var i=0;i<indent;i++) pad+='<td></td>';
    return '<tr>'+pad+'<td>'+_cesc(o.s.itemCd)+'</td><td class="txt-l">'+_cesc(o.s.itemNm)+_salesWhyTag(o)+'</td>'
      +'<td style="text-align:right">'+_cnum(o.outQty)+'</td>'
      +'<td style="text-align:right">'+_cnum(inU)+_srcBadge(o.inSrc)+'</td>'
      +'<td style="text-align:right">'+_cnum(saU)+_srcBadge(o.saleSrc)+'</td>'
      +'<td style="text-align:right">'+_cnum(o.salesAmt)+'</td><td style="text-align:right">'+_cnum(o.costAmt)+'</td>'
      +'<td style="text-align:right;font-weight:700;color:'+(o.marginAmt<0?'#c0392b':'#137a6c')+'">'+_cnum(o.marginAmt)+'</td></tr>';
  }
  // 숫자셀 6개(수량·매입단가·출고단가·매출·매입·순마진) — showUnit=false면 단가 2칸 공란(합계/소계용)
  function _salesNumCells(q,inAmt,saAmt,sAmt,cAmt,mAmt,showUnit){
    var inU=q?cAmt/q:0, saU=q?sAmt/q:0;
    return '<td style="text-align:right">'+_cnum(q)+'</td>'
      +'<td style="text-align:right">'+(showUnit?_cnum(inU):'')+'</td>'
      +'<td style="text-align:right">'+(showUnit?_cnum(saU):'')+'</td>'
      +'<td style="text-align:right">'+_cnum(sAmt)+'</td>'
      +'<td style="text-align:right">'+_cnum(cAmt)+'</td>'
      +'<td style="text-align:right;color:'+(mAmt<0?'#c0392b':'#137a6c')+'">'+_cnum(mAmt)+'</td>';
  }
  /* ══ 사업장별 품목코드 — 매장코드 표시 + 프랜차이즈 합계 (2026-11-18 사용자 「매출마감 사업장별 품목코드 요청 — 프랜차이즈 합계는 코드는 없고 명칭으로」) ══
     요청 원문 : 「매장별로 나오는 것도 좋은데 매장코드를 보여주면 좋겠고, 꾸아(강남역삼성타운점) · 꾸아(교대점) … 꾸아 프랜차이즈 합계를 보여줄 수 있으면. 꾸아 코드는 없어 → 한글로 잡아줘야 해. 다른 프랜차이즈도 같아」
     · 프랜차이즈 코드가 없으므로 **사업장 이름에서 브랜드를 뽑는다**(bizBrand) :
         「꾸아(교대점)」·「꾸아(구월로데오점)(신)」 → 꾸아 (첫 괄호 앞) / 「(온정돈까스)부산광안점」·「(101번지 남산) 대치점(N)」 → 괄호 안 이름
         앞 꼬리표는 뗀다 — 「[OZ]」「[인터]」 같은 대괄호, 「(신)」「(임시)」「(선입금)」 같은 표시(BIZ_TAGS). 「(DM)」「(GT)」 같은 짧은 영문은 브랜드로 본다(2026-11-18 「(DM) (GT)도 묶어줘」). 괄호가 없는 이름은 브랜드를 알 수 없어 단독 매장.
     · 같은 브랜드의 매장이 **2곳 이상일 때만** 프랜차이즈로 묶는다(1곳뿐이면 종전처럼 매장 줄만). 묶음 = 프랜차이즈 합계 줄 → 매장 줄(코드) → 품목 줄.
     · 서버는 그대로다 — selectClosing 이 사업장코드(bizCd)를 이미 준다. 매장 묶음 열쇠도 이름만 → 코드+이름(같은 이름 · 다른 코드를 한 매장으로 합치지 않게).
     · [프랜차이즈로 묶기] 체크(사업장별 탭에서만 보임 · 브라우저에 기억)를 끄면 종전처럼 매장만 나열한다. 검색 칸은 이 탭에서 사업장 이름·코드도 찾는다(「꾸아」). */
  var BIZ_TAGS={ '신':1,'구':1,'신규':1,'임시':1,'선입금':1,'폐점':1,'주':1,'유':1,'직':1,'가':1,'N':1,'J':1 };
  var _bizFrOn=(function(){ try{ return localStorage.getItem('konetCloseBizFr')!=='0'; }catch(e){ return true; } })();
  function bizBrand(nm){
    var s=(''+(nm==null?'':nm)).trim().replace(/^(\[[^\]]*\]\s*)+/,''), m;
    while((m=s.match(/^\(([^)]*)\)\s*/))){ var tag=m[1].trim(); if(!tag || BIZ_TAGS[tag]) s=s.slice(m[0].length); else return tag; }   /* 「(DM)동민수산」·「(GT)남문 한식당」 같은 짧은 영문도 브랜드로 묶는다(사용자 2026-11-18 「(DM) (GT)도 묶어줘」 — 한때 표시로 보고 뺐었다). 한 글자 표시 (N)·(J) 는 BIZ_TAGS 가 뗀다 */
    var p=s.indexOf('(');
    return p>0 ? s.slice(0,p).trim() : '';
  }
  function bizFrToggle(on){
    _bizFrOn=!!on; try{ localStorage.setItem('konetCloseBizFr', on?'1':'0'); }catch(e){}
    _salesCollapsed={}; _salesAllCollapsed=false; _salesUpdAllBtn(); salesRenderTab();
    /* 마감현황 「사업장별」 탭도 같은 설정을 쓴다 — 체크 칸 둘을 맞추고, 그 탭을 보고 있으면 다시 그린다 */
    try{ ['bizFrChk','statFrChk'].forEach(function(id){ var c=document.getElementById(id); if(c) c.checked=_bizFrOn; });
         if(typeof _statTab!=='undefined' && _statTab==='biz' && _statRows.length){ _statCollapsed={}; _statAllCollapsed=false; statUpdAllBtn(); statRenderTab(); } }catch(e){}
  }
  /* 사업장별 탭의 나무 — L1 = 프랜차이즈 묶음({fr:true, label, stores}) 또는 단독 매장({fr:false, store}). 그리기·전체 접기가 같이 쓴다 */
  function _bizTree(rows){
    var agg=_closeAgg(rows, function(r){ return (r.bizCd||'')+'|'+(r.bizNm||'(미지정)')+'~'+r.itemCd; });
    var stores=[], sm={};
    agg.forEach(function(o){
      var k=(o.s.bizCd||'')+'|'+(o.s.bizNm||'(미지정)'), g=sm[k];
      if(!g){ g=sm[k]={ key:k, cd:o.s.bizCd||'', nm:o.s.bizNm||'(미지정)', brand:'', items:[], q:0,s:0,c:0,m:0 }; g.brand=bizBrand(g.nm); stores.push(g); }
      g.items.push(o); g.q+=o.outQty; g.s+=o.salesAmt; g.c+=o.costAmt; g.m+=o.marginAmt;
    });
    var cnt={}; stores.forEach(function(g){ if(g.brand) cnt[g.brand]=(cnt[g.brand]||0)+1; });
    var L1=[], fm={}, frCnt=0;
    stores.forEach(function(g){
      if(_bizFrOn && g.brand && cnt[g.brand]>=2){
        var f=fm[g.brand]; if(!f){ f=fm[g.brand]={ fr:true, label:g.brand, stores:[], q:0,s:0,c:0,m:0 }; L1.push(f); frCnt++; }
        f.stores.push(g); f.q+=g.q; f.s+=g.s; f.c+=g.c; f.m+=g.m;
      } else L1.push({ fr:false, store:g });
    });
    return { L1:L1, stores:stores, frCnt:frCnt };
  }
  function _bizAttr(s){ return _cesc(s).replace(/"/g,'&quot;'); }
  function salesRenderTab(){
    if(window.slcDcSync) slcDcSync();   /* 출고장 콤보 목록·라벨 — 거르기(_salesView)보다 먼저(사라진 선택 정리) */
    var wrap=document.getElementById('closeSalesWrap'), sum=document.getElementById('closeSalesSum'), pg=document.getElementById('closeSalesPager');
    var tab=_salesTab;
    var headCols = tab==='zone' ? ['출고장','품목코드','품목명'] : (tab==='biz' ? ['사업장','품목코드','품목명'] : ['품목코드','품목명']);
    var lead0=headCols.length;
    var priceCols='<th style="text-align:right">출고수량</th><th style="text-align:right">매입단가</th><th style="text-align:right">출고단가</th><th style="text-align:right">매출액</th><th style="text-align:right">매입액</th><th style="text-align:right">매출총이익</th>';
    var thead='<thead><tr>'+headCols.map(function(h){ return '<th>'+h+'</th>'; }).join('')+priceCols+'</tr></thead>';
    var rows=_salesView();   // 검색 적용 행 — 합계·소계·페이징 모두 이 기준
    // 전체 합계 (원천 finest 행 기준)
    var gQ=0,gS=0,gC=0,gM=0; rows.forEach(function(r){ gQ+=(+r.outQty||0); gS+=(+r.salesAmt||0); gC+=(+r.costAmt||0); gM+=(+r.marginAmt||0); });
    if(!rows.length){ sum.textContent=(_salesRows.length&&_salesQ)?('\''+_salesQ+'\' 검색 결과가 없습니다. (품목코드/품목명/사업장/직접판매 묶음)'):'해당 기간 출고 자료가 없습니다.';
      /* 이 달엔 없음 → 어느 달에 있는지 안내 (2026-12-31 · logi-oh.js konetFindHint). 출고장 콤보로 좁힌 때는 띄우지 않는다 */
      var _hf=(document.getElementById('closeSalesFrom')||{}).value||'', _ht=(document.getElementById('closeSalesTo')||{}).value||'';
      wrap.innerHTML=(_salesRows.length && _salesQ && _hf && _ht && window.konetFindHint && !(window.slcDcNote && slcDcNote()))
        ? konetFindHint({ id:'cs', scr:'close', month:true, wait:700, ic:_salesQ, f:_hf, t:_ht, put:function(){ salesRenderTab(); } }) : ''; wrap._lz=null; pg.innerHTML=''; return; }
    var totalRow='<tr class="close-total"><td colspan="'+lead0+'" style="text-align:left">■ 총합계</td>'+_salesNumCells(gQ,0,0,gS,gC,gM,false)+'</tr>';

    var head='<table class="logi-tb">'+thead+'<tbody>'+totalRow;
    if(tab==='item'){
      // 품목 탭 = 평면 (총합계 상단) + 18행씩 자동 스크롤
      var agg=_closeAgg(rows, function(r){ return r.itemCd; });
      _salesWhyMark(rows, agg, function(r){ return r.itemCd; });
      sum.innerHTML='총 <b>'+agg.length.toLocaleString()+'</b>품목 · 매출 <b>'+_cnum(gS)+'</b> · 매입 <b>'+_cnum(gC)+'</b> · 매출총이익 <b style="color:'+(gM<0?'#c0392b':'#137a6c')+'">'+_cnum(gM)+'</b>'+_salesNote();
      /* fill·pad — 재고마감과 동일(화면 바닥까지, 2026-08-28 「매출마감 매입마감 마감현황도 동일하게」) */
      lzMount({ wrap:wrap, pager:'closeSalesPager', head:head, list:agg, rows:SALES_PAGE, capTop:320, fill:true, pad:84,
                rowFn:function(o){ return _salesItemRow(o,0); } });
      return;
    }

    if(tab==='zone'){   // 출고장별 = 2단 트리(대표 오산센터 묶음 → 개별 물류센터 출고장 → 품목)
      var itemAggZ=_closeAgg(rows, function(r){ return _zoneGroup(r)+'~'+(r.dcCd||'')+'~'+r.itemCd; });
      _salesWhyMark(rows, itemAggZ, function(r){ return _zoneGroup(r)+'~'+(r.dcCd||'')+'~'+r.itemCd; });
      var L1=[], l1m={};
      itemAggZ.forEach(function(o){
        var k1=_zoneGroup(o.s);
        var g1=l1m[k1]; if(!g1){ g1=l1m[k1]={ label:k1, l2:[], l2m:{}, q:0,s:0,c:0,m:0 }; L1.push(g1); }
        g1.q+=o.outQty; g1.s+=o.salesAmt; g1.c+=o.costAmt; g1.m+=o.marginAmt;
        var k2=(o.s.dcCd||'')+'|'+(o.s.dcNm||'');
        var g2=g1.l2m[k2]; if(!g2){ g2=g1.l2m[k2]={ label:(o.s.dcNm||'(미지정)')+(o.s.dcCd?(' ('+o.s.dcCd+')'):''), items:[], q:0,s:0,c:0,m:0 }; g1.l2.push(g2); }
        g2.q+=o.outQty; g2.s+=o.salesAmt; g2.c+=o.costAmt; g2.m+=o.marginAmt; g2.items.push(o);
      });
      sum.innerHTML='총 <b>'+L1.length+'</b>대표출고장 · 매출 <b>'+_cnum(gS)+'</b> · 매입 <b>'+_cnum(gC)+'</b> · 매출총이익 <b style="color:'+(gM<0?'#c0392b':'#137a6c')+'">'+_cnum(gM)+'</b>'+_salesNote();
      // 표시행(rows) = 대표헤더 + 개별출고장헤더 + 품목행 (접힘 반영). 품목행 포함 '행 단위'로 18행씩
      var rowsZ=[];
      L1.forEach(function(g1,i1){
        rowsZ.push({t:'l1',i1:i1});
        if(_salesCollapsed['z1#'+i1]) return;
        g1.l2.forEach(function(g2,i2){
          rowsZ.push({t:'l2',i1:i1,i2:i2});
          if(_salesCollapsed['z2#'+i1+'.'+i2]) return;
          g2.items.forEach(function(o){ rowsZ.push({t:'it',i1:i1,i2:i2,o:o}); });
        });
      });
      var _l1Row=function(i1){ var g1=L1[i1], c1=!!_salesCollapsed['z1#'+i1], car=c1?'▶':'▼';
        return '<tr class="close-grp" data-k="z1#'+i1+'" onclick="salesToggleKey(\'z1#'+i1+'\', this)"><td colspan="'+lead0+'"><span class="ccar">'+car+'</span><b>'+_cesc(g1.label)+'</b> <span style="color:#5b6b7a;font-weight:600">('+g1.l2.length+'개 출고장)</span></td>'+_salesNumCells(g1.q,0,0,g1.s,g1.c,g1.m,false)+'</tr>'; };
      var _l2Row=function(i1,i2){ var g2=L1[i1].l2[i2], c2=!!_salesCollapsed['z2#'+i1+'.'+i2], car=c2?'▶':'▼';
        return '<tr class="close-sub" data-k="z2#'+i1+'.'+i2+'" onclick="salesToggleKey(\'z2#'+i1+'.'+i2+'\', this)" style="cursor:pointer"><td colspan="'+lead0+'" style="padding-left:24px"><span class="ccar">'+car+'</span>'+_cesc(g2.label)+' <span style="color:#5b6b7a;font-weight:600">(품목 '+g2.items.length+'종)</span></td>'+_salesNumCells(g2.q,0,0,g2.s,g2.c,g2.m,false)+'</tr>'; };
      lzMount({ wrap:wrap, pager:'closeSalesPager', head:head, list:rowsZ, rows:SALES_PAGE, capTop:320, fill:true, pad:84,
                rowFn:function(r){ return (r.t==='l1') ? _l1Row(r.i1)
                                        : (r.t==='l2') ? _l2Row(r.i1,r.i2)
                                        : _salesItemRow(r.o,1); } });
      return;
    }

    /* 사업장별 = 프랜차이즈 합계(이름으로 묶음) → 매장(코드) → 품목. 접기 열쇠는 이름 기반(bf#브랜드 · bs#코드|이름) — 묶기를 켜고 꺼도 같은 매장은 같은 열쇠다.
       표시는 다른 표와 같이 「행 18개」 단위(2026-07-25). 묶는 규칙은 위 bizBrand / _bizTree (2026-11-18). */
    var T=_bizTree(rows);
    sum.innerHTML='총 <b>'+T.stores.length.toLocaleString()+'</b>사업장'+(T.frCnt?(' · 프랜차이즈 <b>'+T.frCnt.toLocaleString()+'</b>개'):'')
      +' · 매출 <b>'+_cnum(gS)+'</b> · 매입 <b>'+_cnum(gC)+'</b> · 매출총이익 <b style="color:'+(gM<0?'#c0392b':'#137a6c')+'">'+_cnum(gM)+'</b>'+_salesNote();
    var rowsB=[];
    var _pushStore=function(g, sub){
      var k2='bs#'+g.key; rowsB.push({t:'s', g:g, k:k2, sub:sub});
      if(!_salesCollapsed[k2]) g.items.forEach(function(o){ rowsB.push({t:'it', o:o, sub:sub}); });
    };
    T.L1.forEach(function(e){
      if(!e.fr){ _pushStore(e.store, false); return; }
      var k1='bf#'+e.label; rowsB.push({t:'f', e:e, k:k1});
      if(_salesCollapsed[k1]) return;
      e.stores.forEach(function(g){ _pushStore(g, true); });
    });
    var _tog=function(k){ return ' data-k="'+_bizAttr(k)+'" onclick="salesToggleKey(this.getAttribute(\'data-k\'), this)"'; };
    var _frRow=function(r){
      var e=r.e, c=!!_salesCollapsed[r.k];
      return '<tr class="close-grp close-fr"'+_tog(r.k)+' title="프랜차이즈 합계 — 사업장 이름의 브랜드(「'+_bizAttr(e.label)+'」)가 같은 매장 '+e.stores.length+'곳을 더한 값입니다. 누르면 매장을 접거나 폅니다">'
        +'<td colspan="'+lead0+'"><span class="ccar">'+(c?'▶':'▼')+'</span>🏷 <b>'+_cesc(e.label)+'</b> <span style="color:#8a5a00;font-weight:700">프랜차이즈 합계 · 매장 '+e.stores.length+'곳</span></td>'
        +_salesNumCells(e.q,0,0,e.s,e.c,e.m,false)+'</tr>';
    };
    var _stRow=function(r){
      var g=r.g, c=!!_salesCollapsed[r.k];
      return '<tr class="'+(r.sub?'close-sub':'close-grp')+'"'+_tog(r.k)+' style="cursor:pointer"><td colspan="'+lead0+'"'+(r.sub?' style="padding-left:24px"':'')+'>'
        +'<span class="ccar">'+(c?'▶':'▼')+'</span>'+_cesc(g.nm)+(g.cd?' <span class="bizcd" title="매장(사업장) 코드">'+_cesc(g.cd)+'</span>':'')
        +' <span style="color:#5b6b7a;font-weight:600">(품목 '+g.items.length+'종)</span></td>'
        +_salesNumCells(g.q,0,0,g.s,g.c,g.m,false)+'</tr>';
    };
    lzMount({ wrap:wrap, pager:'closeSalesPager', head:head, list:rowsB, rows:SALES_PAGE, capTop:320, fill:true, pad:84,
              rowFn:function(r){ return (r.t==='f') ? _frRow(r) : (r.t==='s') ? _stRow(r) : _salesItemRow(r.o,1); } });
  }
  // ── 매입(입고)마감: 매입처 그룹 + 소계·접기펼치기 + 행 페이징 ──
  var _costRows=[], COST_ROWS=KONET_GRID_ROWS, _costCollapsed={}, _costAllCollapsed=false;
  function costYmSync(){
    var ym=(document.getElementById('closeCostYm')||{}).value||''; if(!ym) return;
    var y=+ym.slice(0,4), m=+ym.slice(5,7), last=new Date(y,m,0).getDate();
    var f=document.getElementById('closeCostFrom'), t=document.getElementById('closeCostTo');
    if(f) f.value=ym+'-01'; if(t) t.value=ym+'-'+('0'+last).slice(-2);
  }
  function costToggleKey(k, tr){ _lzKeep('closeCostWrap', k, tr, function(){ _costCollapsed[k]=!_costCollapsed[k]; costRender(); }); }   /* 보던 자리 그대로(2026-11-18) */
  function costUpdAllBtn(){ var b=document.getElementById('costAllBtn'); if(b) b.innerHTML=_costAllCollapsed?'⊞ 전체 펼치기':'⊟ 전체 접기'; }
  function costToggleAll(){
    if(_costAllCollapsed){ _costCollapsed={}; _costAllCollapsed=false; }
    else { var seen={}, gi=0; _costView().forEach(function(r){ var gk=r.vendorCd||'(미지정)'; if(!(gk in seen)){ seen[gk]=gi; _costCollapsed['c#'+gi]=true; gi++; } }); _costAllCollapsed=true; }
    costUpdAllBtn(); costRender();
  }
  function closeRenderCost(rows){ _costRows=rows; _costCollapsed={}; _costAllCollapsed=false; costUpdAllBtn(); costRender(); }
  var _costQ='';
  function _costView(){ if(!_costQ) return _costRows; return _costRows.filter(function(r){ return (''+(r.prodCd||'')).toLowerCase().indexOf(_costQ)>=0 || (''+(r.prodNm||'')).toLowerCase().indexOf(_costQ)>=0
      || (''+(r.vendorNm||'')).toLowerCase().indexOf(_costQ)>=0 || (''+(r.vendorCd||'')).toLowerCase().indexOf(_costQ)>=0; }); }   /* 매입처 이름·코드도 (2026-11-19 사용자 「매입마감도 매입처 검색」 — 재고마감 _stockView 와 같은 규칙) */   /* 품목코드/품목명 검색 — 묶음·합계·건수도 거른 것만 (2026-10-31, 재고마감 _stockView 와 같은 꼴) */
  function _costQNote(){ return _costQ ? ' · <span style="color:#137a6c">🔎 \''+_cesc(_costQ)+'\' 검색중</span>' : ''; }
  function costSearch(){ var el=document.getElementById('costQ'); _costQ=((el&&el.value)||'').trim().toLowerCase(); costRender(); }
  function costRender(){
    var wrap=document.getElementById('closeCostWrap'), sum=document.getElementById('closeCostSum'), pg=document.getElementById('closeCostPager');
    var rows=_costView(), gQ=0,gA=0; rows.forEach(function(r){ gQ+=(+r.inQty||0); gA+=(+r.inAmt||0); });
    if(!rows.length){ sum.textContent=(_costRows.length&&_costQ)?('\''+_costQ+'\' 검색 결과가 없습니다. (품목코드/품목명/매입처)'):'해당 기간 입고(수불) 내역이 없습니다.'; wrap.innerHTML=''; wrap._lz=null; pg.innerHTML=''; return; }
    // 매입처 그룹
    var groups=[], gmap={};
    rows.forEach(function(r){ var gk=r.vendorCd||'(미지정)'; var g=gmap[gk]; if(!g){ g=gmap[gk]={label:gk, nm:'', items:[], q:0, amt:0}; groups.push(g); } if(!g.nm && r.vendorNm) g.nm=r.vendorNm; g.items.push(r); g.q+=(+r.inQty||0); g.amt+=(+r.inAmt||0); });   /* nm = 매입처 이름(2026-11-18 「코드만 있는 것 명칭도」) — 서버가 안 주면(옛 서버·마스터에 없는 코드) 코드만 */
    sum.innerHTML='총 <b>'+groups.length+'</b>매입처 · 입고 <b>'+_cnum(gQ)+'</b> · 매입액 <b>'+_cnum(gA)+'</b>'+_costQNote();
    var thead='<thead><tr><th>매입처</th><th>품목코드</th><th>품목명</th><th style="text-align:right">입고수량</th><th style="text-align:right">매입단가</th><th style="text-align:right">매입액</th></tr></thead>';
    var totalRow='<tr class="close-total"><td colspan="3" style="text-align:left">■ 총합계</td><td style="text-align:right">'+_cnum(gQ)+'</td><td></td><td style="text-align:right">'+_cnum(gA)+'</td></tr>';
    var _gRow=function(gi){ var g=groups[gi], c=!!_costCollapsed['c#'+gi], car=c?'▶':'▼';
      return '<tr class="close-grp" data-k="c#'+gi+'" onclick="costToggleKey(\'c#'+gi+'\', this)"><td colspan="3" style="text-align:left"><span class="ccar">'+car+'</span><b>'+_cesc(g.nm||g.label)+'</b>'+(g.nm?' <span class="bizcd" title="매입처 코드">'+_cesc(g.label)+'</span>':'')+' <span style="color:#5b6b7a;font-weight:600">(품목 '+g.items.length+'종)</span></td><td style="text-align:right">'+_cnum(g.q)+'</td><td></td><td style="text-align:right">'+_cnum(g.amt)+'</td></tr>'; };
    var _iRow=function(o){
      return '<tr><td></td><td>'+_cesc(o.prodCd)+'</td><td class="txt-l">'+_cesc(o.prodNm)+'</td><td style="text-align:right">'+_cnum(o.inQty)+'</td><td style="text-align:right">'+_cnum(o.avgInPrice)+'</td><td style="text-align:right">'+_cnum(o.inAmt)+'</td></tr>'; };
    // 표시행(접힘 반영) → 18행씩 자동 스크롤
    var rowsD=[];
    groups.forEach(function(g,gi){ rowsD.push({t:'g',gi:gi}); if(!_costCollapsed['c#'+gi]) g.items.forEach(function(o){ rowsD.push({t:'i',gi:gi,o:o}); }); });
    lzMount({ wrap:wrap, pager:'closeCostPager', head:'<table class="logi-tb">'+thead+'<tbody>'+totalRow,
              list:rowsD, rows:COST_ROWS, capTop:320, fill:true, pad:84,
              rowFn:function(r){ return (r.t==='g') ? _gRow(r.gi) : _iRow(r.o); } });
  }
  // ── 마감현황(월계표): 3탭(출고장별 2단트리/사업장별/품목별) + 접기·페이징 ──
  var _statRows=[], _statTab='zone', STAT_ROWS=KONET_GRID_ROWS, _statCollapsed={}, _statAllCollapsed=false;
  function _statCells(q,s,c,m){ var rate=s?(m/s*100):0;
    return '<td style="text-align:right">'+_cnum(q)+'</td><td style="text-align:right">'+_cnum(s)+'</td><td style="text-align:right">'+_cnum(c)+'</td>'
      +'<td style="text-align:right;font-weight:700;color:'+(m<0?'#c0392b':'#137a6c')+'">'+_cnum(m)+'</td><td style="text-align:right">'+rate.toFixed(1)+'%</td>'; }
  function _statItemRow(o,pad){ var p=''; for(var i=0;i<pad;i++)p+='<td></td>';
    return '<tr>'+p+'<td>'+_cesc(o.s.itemCd)+'</td><td class="txt-l">'+_cesc(o.s.itemNm)+'</td>'+_statCells(o.outQty,o.salesAmt,o.costAmt,o.marginAmt)+'</tr>'; }
  function statTab(t){
    _statTab=t;
    Array.prototype.forEach.call(document.querySelectorAll('#statTabs .ctab'), function(b){ b.classList.toggle('on', b.getAttribute('data-t')===t); });
    document.getElementById('statAllBtn').style.display=(t==='item')?'none':'';
    var sw=document.getElementById('statFrWrap'), sc=document.getElementById('statFrChk');
    if(sw) sw.style.display=(t==='biz')?'inline-flex':'none'; if(sc) sc.checked=_bizFrOn;
    statRenderTab();
  }
  function statToggleKey(k, tr){ _lzKeep('closeStatusWrap', k, tr, function(){ _statCollapsed[k]=!_statCollapsed[k]; statRenderTab(); }); }   /* 보던 자리 그대로(2026-11-18) */
  function statUpdAllBtn(){ var b=document.getElementById('statAllBtn'); if(b) b.innerHTML=_statAllCollapsed?'⊞ 전체 펼치기':'⊟ 전체 접기'; }
  function statToggleAll(){
    if(_statAllCollapsed){ _statCollapsed={}; _statAllCollapsed=false; }
    else if(_statTab==='zone'){
      var az=_closeAgg(_statView(), function(r){ return _zoneGroup(r)+'~'+(r.dcCd||'')+'~'+r.itemCd; }), L1=[],l1m={};
      az.forEach(function(o){ var k1=_zoneGroup(o.s); var g1=l1m[k1]; if(!g1){g1=l1m[k1]={l2:[],l2m:{}};L1.push(g1);} var k2=(o.s.dcCd||'')+'|'+(o.s.dcNm||''); if(!g1.l2m[k2]){g1.l2m[k2]=1;g1.l2.push(k2);} });
      L1.forEach(function(g1,i1){ _statCollapsed['z1#'+i1]=true; g1.l2.forEach(function(_,i2){ _statCollapsed['z2#'+i1+'.'+i2]=true; }); });
      _statAllCollapsed=true;
    } else {
      var bt=_bizTree(_statView());   /* 프랜차이즈 줄과 매장 줄을 다 접는다 — 프랜차이즈 합계 · 단독 매장만 남는다 */
      bt.L1.forEach(function(e){ if(e.fr) _statCollapsed['bf#'+e.label]=true; });
      bt.stores.forEach(function(g){ _statCollapsed['bs#'+g.key]=true; });
      _statAllCollapsed=true;
    }
    statUpdAllBtn(); statRenderTab();
  }
  function closeRenderStatus(rows){
    _statRows=rows||[]; _statCollapsed={}; _statAllCollapsed=false; statUpdAllBtn();
    var s=0,c=0,m=0; _statRows.forEach(function(r){ s+=(+r.salesAmt||0); c+=(+r.costAmt||0); m+=(+r.marginAmt||0); });
    document.getElementById('stKpiSales').innerHTML=_cnum(s)+' <small>원</small>';
    document.getElementById('stKpiCost').innerHTML=_cnum(c)+' <small>원</small>';
    document.getElementById('stKpiMargin').innerHTML=_cnum(m)+' <small>원</small>';
    document.getElementById('stKpiRate').textContent=(s?(m/s*100).toFixed(1):'0.0')+'%';
    stExpLoad(s, m);                                   // 비용·순마진 카드(2026-09-16 P2-e)
    statRenderTab();
    closeStatusChk();
  }
  var _statQ='';
  /* 품목코드/품목명 검색 — 세 탭 공통(접기 전 원천 행에 적용 · 매출마감 _salesView 와 같은 꼴, 2026-11-01 「탭별 검색」).
     품목코드·품목명은 어느 탭이든 · 출고장별 탭은 출고장 이름(dcNm·대표 묶음)으로도 · 사업장별 탭은 사업장 이름으로도. 위 KPI 카드(월 전체)는 거르지 않는다. */
  function _statView(){
    var base=window.stcDcView ? stcDcView(_statRows) : _statRows;   /* 🏬 출고장 콤보(2026-11-18 · logi-oh.js) — 세 탭 공통 · KPI 카드는 그대로 */
    if(!_statQ) return base;
    var q=_statQ, tab=_statTab;
    return base.filter(function(r){
      if((''+(r.itemCd||'')).toLowerCase().indexOf(q)>=0 || (''+(r.itemNm||'')).toLowerCase().indexOf(q)>=0) return true;
      if((''+(r.bizNm||'')).toLowerCase().indexOf(q)>=0 || (''+(r.bizCd||'')).toLowerCase().indexOf(q)>=0) return true;   /* 사업장 이름·코드 — 세 탭 모두 (2026-12-25 「여기도 사업장 검색되게」 · 종전엔 사업장별 탭만) */
      if(tab==='zone') return (''+(r.dcNm||'')).toLowerCase().indexOf(q)>=0 || (''+_zoneGroup(r)).toLowerCase().indexOf(q)>=0;
      return false;
    });
  }
  function _statQNote(){ return (window.stcDcNote?stcDcNote():'')+(_statQ ? ' · <span style="color:#137a6c">🔎 \''+_cesc(_statQ)+'\' 검색중</span>' : ''); }
  function statSearch(){ var el=document.getElementById('statQ'); _statQ=((el&&el.value)||'').trim().toLowerCase(); statRenderTab(); }
  function statRenderTab(){
    if(window.stcDcSync) stcDcSync();   /* 출고장 콤보 목록·라벨 — 거르기(_statView)보다 먼저 */
    var wrap=document.getElementById('closeStatusWrap'), sum=document.getElementById('closeStatusSum'), pg=document.getElementById('closeStatusPager');
    var tab=_statTab;
    var headCols = tab==='zone'?['출고장','품목코드','품목명']:(tab==='biz'?['사업장','품목코드','품목명']:['품목코드','품목명']);
    var lead0=headCols.length;
    var priceCols='<th style="text-align:right">출고수량</th><th style="text-align:right">매출액</th><th style="text-align:right">매입액</th><th style="text-align:right">매출총이익</th><th style="text-align:right">마진율</th>';
    var thead='<thead><tr>'+headCols.map(function(h){return '<th>'+h+'</th>';}).join('')+priceCols+'</tr></thead>';
    var rows=_statView(), gQ=0,gS=0,gC=0,gM=0; rows.forEach(function(r){ gQ+=+r.outQty||0; gS+=+r.salesAmt||0; gC+=+r.costAmt||0; gM+=+r.marginAmt||0; });
    if(!rows.length){ sum.textContent=(_statRows.length&&_statQ)?('\''+_statQ+'\' 검색 결과가 없습니다. (품목코드/품목명 · 출고장 · 사업장)'):'해당 기간 출고 자료가 없습니다.'; wrap.innerHTML=''; wrap._lz=null; pg.innerHTML=''; return; }
    var totalRow='<tr class="close-total"><td colspan="'+lead0+'" style="text-align:left">■ 총합계</td>'+_statCells(gQ,gS,gC,gM)+'</tr>';

    var head='<table class="logi-tb">'+thead+'<tbody>'+totalRow;
    if(tab==='item'){
      var agg=_closeAgg(rows, function(r){ return r.itemCd; });
      sum.innerHTML='총 <b>'+agg.length.toLocaleString()+'</b>품목 · 매출 <b>'+_cnum(gS)+'</b> · 매출총이익 <b>'+_cnum(gM)+'</b>'+(window.closeNoCostNote?closeNoCostNote(rows,'stat'):'')+_statQNote();   /* 매입가 없음 경고(2026-09-16) — logi-oh.js */
      lzMount({ wrap:wrap, pager:'closeStatusPager', head:head, list:agg, rows:STAT_ROWS, capTop:320, fill:true, pad:84,
                rowFn:function(o){ return _statItemRow(o,0); } });
      return;
    }

    var rowsD=[], _hdr;
    if(tab==='zone'){
      var az=_closeAgg(rows, function(r){ return _zoneGroup(r)+'~'+(r.dcCd||'')+'~'+r.itemCd; }), L1=[],l1m={};
      az.forEach(function(o){ var k1=_zoneGroup(o.s); var g1=l1m[k1]; if(!g1){g1=l1m[k1]={label:k1,l2:[],l2m:{},q:0,s:0,c:0,m:0};L1.push(g1);} g1.q+=o.outQty;g1.s+=o.salesAmt;g1.c+=o.costAmt;g1.m+=o.marginAmt;
        var k2=(o.s.dcCd||'')+'|'+(o.s.dcNm||''); var g2=g1.l2m[k2]; if(!g2){g2=g1.l2m[k2]={label:(o.s.dcNm||'(미지정)')+(o.s.dcCd?(' ('+o.s.dcCd+')'):''),items:[],q:0,s:0,c:0,m:0};g1.l2.push(g2);} g2.q+=o.outQty;g2.s+=o.salesAmt;g2.c+=o.costAmt;g2.m+=o.marginAmt;g2.items.push(o); });
      sum.innerHTML='총 <b>'+L1.length+'</b>대표출고장 · 매출 <b>'+_cnum(gS)+'</b> · 매출총이익 <b>'+_cnum(gM)+'</b>'+(window.closeNoCostNote?closeNoCostNote(rows,'stat'):'')+_statQNote();
      L1.forEach(function(g1,i1){ rowsD.push({t:'l1',g:g1,i1:i1}); if(!_statCollapsed['z1#'+i1]) g1.l2.forEach(function(g2,i2){ rowsD.push({t:'l2',g:g2,i1:i1,i2:i2}); if(!_statCollapsed['z2#'+i1+'.'+i2]) g2.items.forEach(function(o){ rowsD.push({t:'it',o:o}); }); }); });
      _hdr=function(r){
        if(r.t==='l1'){ var c1=!!_statCollapsed['z1#'+r.i1]; return '<tr class="close-grp" data-k="z1#'+r.i1+'" onclick="statToggleKey(\'z1#'+r.i1+'\', this)"><td colspan="'+lead0+'" style="text-align:left"><span class="ccar">'+(c1?'▶':'▼')+'</span><b>'+_cesc(r.g.label)+'</b> <span style="color:#5b6b7a;font-weight:600">('+r.g.l2.length+'개 출고장)</span></td>'+_statCells(r.g.q,r.g.s,r.g.c,r.g.m)+'</tr>'; }
        var c2=!!_statCollapsed['z2#'+r.i1+'.'+r.i2]; return '<tr class="close-sub" data-k="z2#'+r.i1+'.'+r.i2+'" onclick="statToggleKey(\'z2#'+r.i1+'.'+r.i2+'\', this)" style="cursor:pointer"><td colspan="'+lead0+'" style="text-align:left;padding-left:24px"><span class="ccar">'+(c2?'▶':'▼')+'</span>'+_cesc(r.g.label)+' <span style="color:#5b6b7a;font-weight:600">(품목 '+r.g.items.length+'종)</span></td>'+_statCells(r.g.q,r.g.s,r.g.c,r.g.m)+'</tr>';
      };
    } else {
      /* 사업장별 = 프랜차이즈 합계(이름으로 묶음) → 매장(코드) → 품목 — 매출마감 「사업장별 품목코드」와 같은 규칙(bizBrand · _bizTree)을 같이 쓴다
         (2026-11-18 사용자 「마감현황 되어 있는 것 아닌가요」 — 매출마감에만 넣어 이 탭은 매장만 나열됐다). 접기 열쇠 = bf#브랜드 · bs#코드|이름 */
      var T=_bizTree(rows);
      sum.innerHTML='총 <b>'+T.stores.length.toLocaleString()+'</b>사업장'+(T.frCnt?(' · 프랜차이즈 <b>'+T.frCnt.toLocaleString()+'</b>개'):'')
        +' · 매출 <b>'+_cnum(gS)+'</b> · 매출총이익 <b>'+_cnum(gM)+'</b>'+(window.closeNoCostNote?closeNoCostNote(rows,'stat'):'')+_statQNote();
      var _pushSt=function(g, sub){ var k2='bs#'+g.key; rowsD.push({t:'s', g:g, k:k2, sub:sub}); if(!_statCollapsed[k2]) g.items.forEach(function(o){ rowsD.push({t:'it', o:o}); }); };
      T.L1.forEach(function(e){
        if(!e.fr){ _pushSt(e.store, false); return; }
        var k1='bf#'+e.label; rowsD.push({t:'f', e:e, k:k1});
        if(_statCollapsed[k1]) return;
        e.stores.forEach(function(g){ _pushSt(g, true); });
      });
      var _togS=function(k){ return ' data-k="'+_bizAttr(k)+'" onclick="statToggleKey(this.getAttribute(\'data-k\'), this)"'; };
      _hdr=function(r){
        var c=!!_statCollapsed[r.k];
        if(r.t==='f'){ var e=r.e;
          return '<tr class="close-grp close-fr"'+_togS(r.k)+' title="프랜차이즈 합계 — 사업장 이름의 브랜드(「'+_bizAttr(e.label)+'」)가 같은 매장 '+e.stores.length+'곳을 더한 값입니다. 누르면 매장을 접거나 폅니다">'
            +'<td colspan="'+lead0+'" style="text-align:left"><span class="ccar">'+(c?'▶':'▼')+'</span>🏷 <b>'+_cesc(e.label)+'</b> <span style="color:#8a5a00;font-weight:700">프랜차이즈 합계 · 매장 '+e.stores.length+'곳</span></td>'
            +_statCells(e.q,e.s,e.c,e.m)+'</tr>'; }
        var g=r.g;
        return '<tr class="'+(r.sub?'close-sub':'close-grp')+'"'+_togS(r.k)+' style="cursor:pointer"><td colspan="'+lead0+'" style="text-align:left'+(r.sub?';padding-left:24px':'')+'">'
          +'<span class="ccar">'+(c?'▶':'▼')+'</span>'+(r.sub?'':'<b>')+_cesc(g.nm)+(r.sub?'':'</b>')+(g.cd?' <span class="bizcd" title="매장(사업장) 코드">'+_cesc(g.cd)+'</span>':'')
          +' <span style="color:#5b6b7a;font-weight:600">(품목 '+g.items.length+'종)</span></td>'+_statCells(g.q,g.s,g.c,g.m)+'</tr>';
      };
    }
    lzMount({ wrap:wrap, pager:'closeStatusPager', head:head, list:rowsD, rows:STAT_ROWS, capTop:320, fill:true, pad:84,
              rowFn:function(r){ return (r.t==='it') ? _statItemRow(r.o,1) : _hdr(r); } });
  }
  // ── SWAL 공용 → ★[2026-08-21] ui-message 위임으로 교체 ──
  /* 사용자 지시 「(재집계 확인창) 메세지 두번째 스타일로」 + Swal 버튼이 세로로 쌓이던 문제.
     demo2 에 남아 있던 Swal 창(swAlert 27곳 · swConfirm 3곳)을 ***호출부 수정 없이 한 번에***
     표준(ui-message 흰 카드 — 이 파일 머리의 알림·확인 표준)으로 바꾼다 — 정의만 위임으로 교체.
     반환 규약 유지 : swConfirm 은 Promise<boolean>, swAlert 는 Promise.
     ⚠새 코드는 swAlert/swConfirm 을 쓰지 말 것 — _alertBox/_confirmBox 를 바로 쓴다(표준 그대로). */
  function swAlert(msg, icon){
    if (typeof window._alertBox === 'function') {
      var ic = icon==='success' ? '✅' : icon==='error' ? '❌' : icon==='warning' ? '⚠️' : 'ℹ️';
      window._alertBox(msg, { icon:ic, okColor:(icon==='error'||icon==='warning') ? 'red' : 'blue' });
      return Promise.resolve();
    }
    if(window.Swal){
      var o = {html:msg, icon:icon||'info', confirmButtonText:'확인'};
      o.confirmButtonColor = (icon==='error' || icon==='warning') ? '#e0342c' : '#137a6c';
      return Swal.fire(o);
    }
    alert((''+msg).replace(/<br\s*\/?>/gi,'\n'));
    return Promise.resolve();
  }
  function swConfirm(msg, title){
    if (typeof window._confirmBox === 'function') {
      return new Promise(function(res){
        window._confirmBox({
          msg:(title ? '<b style="font-size:16.5px">'+title+'</b><br><br>' : '') + msg,
          icon:'❓', okText:'확인', okColor:'blue',
          onOk:function(){ res(true); }, onCancel:function(){ res(false); }
        });
      });
    }
    if(window.Swal) return Swal.fire({title:title||'확인', html:msg, icon:'question', showCancelButton:true, confirmButtonText:'확인', cancelButtonText:'취소', confirmButtonColor:'#137a6c', cancelButtonColor:'#94a3b8'}).then(function(r){ return r.isConfirmed; });
    return Promise.resolve(confirm((''+msg).replace(/<br\s*\/?>/gi,'\n')));
  }
  // ── 마감 확정/해제/상태 ──
  function _closeAction(mode, ym, after){   // mode='confirm'|'cancel'
    var isC = mode==='confirm';
    swConfirm(ym+(isC?' 월을 마감 확정하시겠습니까?<br>확정 후 해당 월 재고 수불(입/출고)이 잠깁니다.':' 월 마감 확정을 해제하시겠습니까?<br>(재고 수불 잠금이 풀립니다)'), isC?'🔒 마감 확정':'🔓 확정 해제').then(function(ok){
      if(!ok) return;
      var ctx='${pageContext.request.contextPath}';
      fetch(ctx+'/shipout/'+(isC?'confirmClosing':'cancelClosing')+'.do', { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin', body:JSON.stringify({ym:ym}) })
        .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, t:t}; }); })
        .then(function(r){ if(!r.ok){ swAlert((isC?'확정':'해제')+' 실패: '+((r.t||'').trim()),'error'); return; } swAlert(isC?('🔒 '+ym+' 마감 확정 완료'):('🔓 '+ym+' 확정 해제 완료'),'success'); if(after) after(); });
    });
  }
  /* ★비용·순마진 KPI (2026-09-16 P2-e) — 비용 등록(직송 택배 운임 자동 + 수기 항목)을 읽어 순마진 = 매출총이익 − 비용.
       마감 확정 때는 서비스가 같은 합계(expenseSumOf)를 TBL_CLOSING_MST 에 굳힌다 — 화면과 확정값의 규칙이 같다. */
  function _expTotal(j){
    var t=0, on={};
    ((j&&j.items)||[]).forEach(function(i){ if(i.useYn!=='Y') return; if(i.autoSrc==='PARCEL') t+=(+((j.auto||{}).amt)||0); else on[i.itemCd]=1; });
    ((j&&j.trx)||[]).forEach(function(r){ if(on[r.itemCd]) t+=(+r.amt||0); });
    return Math.round(t);
  }
  function stExpLoad(sales, gross){
    var ym=(document.getElementById('closeStatusYm')||{}).value||'';
    var e1=document.getElementById('stKpiExp'), e2=document.getElementById('stKpiNet'); if(!e1||!e2) return;
    e1.innerHTML='… <small>원</small>'; e2.innerHTML='… <small>원</small>';
    var ctx='${pageContext.request.contextPath}';
    fetch(ctx+'/mangr/expenseMonth.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'ym='+encodeURIComponent(ym) })
      .then(function(r){ return r.json(); })
      .then(function(j){
        if(((document.getElementById('closeStatusYm')||{}).value||'')!==ym) return;
        var exp=_expTotal(j), net=gross-exp;
        e1.innerHTML=_cnum(exp)+' <small>원</small>';
        e2.innerHTML='<span style="color:'+(net<0?'#c0392b':'#137a6c')+'">'+_cnum(net)+'</span> <small>원'+(sales?' · '+(net/sales*100).toFixed(1)+'%':'')+'</small>';
      })
      .catch(function(){ e1.innerHTML='- <small>원</small>'; e2.innerHTML='- <small>원</small>'; });   // 옛 서버(엔드포인트 없음)면 비워 둔다
  }
  function closeStatusChk(){
    var ym=(document.getElementById('closeStatusYm')||{}).value||''; if(!ym) return;
    var ctx='${pageContext.request.contextPath}';
    fetch(ctx+'/shipout/selectClosingStatus.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'ym='+encodeURIComponent(ym) })
      .then(function(r){ return r.text(); }).then(function(t){ var j; try{ j=JSON.parse(t); }catch(e){ j=null; }
        var d=(j&&j.data)||null, bar=document.getElementById('stStatusBar');
        var confirmed = d && d.status==='C';
        if(confirmed){ bar.innerHTML='🔒 <span style="color:#137a6c">마감 확정됨</span> — 확정일시 '+(d.confirmDttm||'')+' / 확정자 '+(d.confirmUser||'')+' · 기말재고금액 '+_cnum(d.stockAmt); }
        else { bar.innerHTML='마감 상태: <span style="color:#a85700">미확정</span>'; }
        document.getElementById('stConfirmBtn').style.display = confirmed?'none':'';
        document.getElementById('stCancelBtn').style.display  = confirmed?'':'none';
      });
  }
  function closeConfirm(){ var ym=(document.getElementById('closeStatusYm')||{}).value||''; if(!ym){ swAlert('마감월을 선택하세요.','warning'); return; } _closeAction('confirm', ym, closeStatusChk); }
  function closeCancel(){  var ym=(document.getElementById('closeStatusYm')||{}).value||''; if(!ym){ swAlert('마감월을 선택하세요.','warning'); return; } _closeAction('cancel',  ym, closeStatusChk); }
  // ── 화면별(매출/매입/재고) 마감 확정/해제 — 각 화면의 마감월 기준 ──
  var CLOSE_YMID={sales:'closeSalesYm',cost:'closeCostYm',stock:'closeStockYm'};
  function _closeYmOf(kind){ var e=document.getElementById(CLOSE_YMID[kind]); return e?e.value:''; }
  function closeConfirmScreen(kind){ var ym=_closeYmOf(kind); if(!ym){ swAlert('마감월을 선택하세요.','warning'); return; } _closeAction('confirm', ym, function(){ closeStatusScreen(kind); }); }
  function closeCancelScreen(kind){  var ym=_closeYmOf(kind); if(!ym){ swAlert('마감월을 선택하세요.','warning'); return; } _closeAction('cancel',  ym, function(){ closeStatusScreen(kind); }); }
  function closeStatusScreen(kind){
    var ym=_closeYmOf(kind), cb=document.getElementById('confBtn_'+kind), xb=document.getElementById('canBtn_'+kind);
    if(!ym){ if(cb)cb.style.display=''; if(xb)xb.style.display='none'; return; }
    var ctx='${pageContext.request.contextPath}';
    fetch(ctx+'/shipout/selectClosingStatus.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'ym='+encodeURIComponent(ym) })
      .then(function(r){ return r.text(); }).then(function(t){ var j; try{ j=JSON.parse(t); }catch(e){ j=null; }
        var confirmed=!!(j&&j.data&&j.data.status==='C');
        if(cb) cb.style.display=confirmed?'none':''; if(xb) xb.style.display=confirmed?'':'none'; });
  }
  // ── 월별 마감이력 ──
  var _histRows=[];
  function closeHistLoad(){
    var ctx='${pageContext.request.contextPath}';
    fetch(ctx+'/shipout/selectClosingList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'' })
      .then(function(r){ return r.text(); }).then(function(t){ var j; try{ j=JSON.parse(t); }catch(e){ swAlert('마감이력 응답 오류','error'); return; }
        _histRows=(j&&j.data)||[];
        var yrs={}; _histRows.forEach(function(r){ yrs[(''+(r.closeYm||'')).slice(0,4)]=1; });
        var sel=document.getElementById('closeHistYear'), cur=sel.value;
        sel.innerHTML='<option value="">전체</option>'+Object.keys(yrs).sort().reverse().map(function(y){ return '<option value="'+y+'">'+y+'년</option>'; }).join('');
        sel.value=cur||'';
        closeHistRender();
      }).catch(function(e){ swAlert('통신오류: '+e.message,'error'); });
  }
  function _histYm(s){ s=(''+(s||'')); return s.length===6? s.slice(0,4)+'-'+s.slice(4,6):s; }
  function closeHistRender(){
    var wrap=document.getElementById('closeHistWrap'), sum=document.getElementById('closeHistSum');
    var yr=(document.getElementById('closeHistYear')||{}).value||'';
    var rows=yr? _histRows.filter(function(r){ return (''+(r.closeYm||'')).slice(0,4)===yr; }) : _histRows;
    /* 2026-09-16 P2-e : 「순마진」 열은 매출총이익으로 이름을 바로잡고, 비용·순마진(총이익−비용) 열을 더했다(확정 때 굳힌 EXPENSE_AMT·NET_MARGIN_AMT).
         옛 확정분(칸이 없던 때)은 비용 0·순마진 = 총이익으로 보인다 — 그 달을 다시 확정하면 채워진다. */
    var thead='<thead><tr><th>마감월</th><th style="text-align:right">매출액</th><th style="text-align:right">매출원가</th><th style="text-align:right">매출총이익</th><th style="text-align:right">마진율</th><th style="text-align:right">비용</th><th style="text-align:right">순마진</th><th style="text-align:right">매입액</th><th style="text-align:right">기말재고금액</th><th>확정일시</th></tr></thead>';
    if(!rows.length){ sum.textContent='확정된 마감 이력이 없습니다.'; wrap.innerHTML='<table class="logi-tb">'+thead+'<tbody><tr><td colspan="10" style="text-align:center;color:#9aa7b3;padding:22px">확정된 달이 없습니다. (마감현황에서 🔒 마감 확정 시 여기에 쌓입니다)</td></tr></tbody></table>'; return; }
    var tS=0,tG=0,tM=0,tP=0,tK=0,tE=0,tN=0;
    var body=rows.map(function(r){
      var s=+r.salesAmt||0, g=+r.cogsAmt||0, m=+r.marginAmt||0, p=+r.purchaseAmt||0, k=+r.stockAmt||0, rate=s?(m/s*100):0;
      var e=+r.expenseAmt||0, nt=(r.netMarginAmt==null ? m-e : (+r.netMarginAmt||0));
      tS+=s;tG+=g;tM+=m;tP+=p;tK+=k;tE+=e;tN+=nt;
      return '<tr class="prow" style="cursor:pointer" onclick="closeHistGo(\''+_histYm(r.closeYm)+'\')"><td><b>'+_histYm(r.closeYm)+'</b></td>'
        +'<td style="text-align:right">'+_cnum(s)+'</td><td style="text-align:right">'+_cnum(g)+'</td>'
        +'<td style="text-align:right;font-weight:700;color:'+(m<0?'#c0392b':'#137a6c')+'">'+_cnum(m)+'</td>'
        +'<td style="text-align:right">'+rate.toFixed(1)+'%</td>'
        +'<td style="text-align:right">'+_cnum(e)+'</td><td style="text-align:right;font-weight:700;color:'+(nt<0?'#c0392b':'#137a6c')+'">'+_cnum(nt)+'</td>'
        +'<td style="text-align:right">'+_cnum(p)+'</td>'
        +'<td style="text-align:right">'+_cnum(k)+'</td><td>'+_cesc(r.confirmDttm)+'</td></tr>';
    }).join('');
    var total='<tr class="close-total"><td style="text-align:left">■ 합계('+rows.length+'개월)</td><td style="text-align:right">'+_cnum(tS)+'</td><td style="text-align:right">'+_cnum(tG)+'</td><td style="text-align:right">'+_cnum(tM)+'</td><td style="text-align:right">'+(tS?(tM/tS*100).toFixed(1):'0.0')+'%</td><td style="text-align:right">'+_cnum(tE)+'</td><td style="text-align:right">'+_cnum(tN)+'</td><td style="text-align:right">'+_cnum(tP)+'</td><td style="text-align:right">'+_cnum(tK)+'</td><td></td></tr>';
    sum.innerHTML='총 <b>'+rows.length+'</b>개월 · 매출 <b>'+_cnum(tS)+'</b> · 매출총이익 <b>'+_cnum(tM)+'</b> · 비용 <b>'+_cnum(tE)+'</b> · 순마진 <b>'+_cnum(tN)+'</b>';
    wrap.innerHTML='<table class="logi-tb">'+thead+'<tbody>'+total+body+'</tbody></table>';
  }
  function closeHistGo(ym){   // 행 클릭 → 마감현황 그 달로
    var menu=document.querySelector('.logi-side a.mi[data-key="closeStatus"]'); if(menu) logiGo('closeStatus', menu);
    var e=document.getElementById('closeStatusYm'); if(e) e.value=ym;
    if(typeof closeLoad==='function') closeLoad('status');
  }
  // ── 입고내역 (전체 입고 거래) ──
  var _inbRows=[], _inbPage=1, INB_PAGE=KONET_GRID_ROWS;
  function inbInit(){   // 진입 시 기본 기간 = 이번 달 1일 ~ 오늘 (비어있을 때만)
    var f=document.getElementById('inbFrom'), t=document.getElementById('inbTo'), d=new Date();
    var ym=d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2);
    if(f && !f.value) f.value=ym+'-01';
    if(t && !t.value) t.value=ym+'-'+('0'+d.getDate()).slice(-2);
  }
  function inboundListLoad(){
    var f=(document.getElementById('inbFrom')||{}).value||'', t=(document.getElementById('inbTo')||{}).value||'', q=(document.getElementById('inbSrch')||{}).value||'';
    var ctx='${pageContext.request.contextPath}', body='findData='+encodeURIComponent(q);
    if(f&&t) body+='&fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t);
    fetch(ctx+'/prod/inboundList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:body })
      .then(function(r){ return r.text(); }).then(function(t2){ var j; try{ j=JSON.parse(t2); }catch(e){ swAlert('입고내역 응답 오류','error'); return; } _inbRows=(j&&j.data)||[]; _inbPage=1; inboundListRender(); })
      .catch(function(e){ swAlert('통신오류: '+e.message,'error'); });
  }
  /* ── 입고내역 = 2단 묶음(소계) + 접기/펼치기 + 스크롤 이어보기 (2026-08-04 요청)
       · 묶음 : [일자 ▸ 매입처] 또는 [매입처 ▸ 일자] — 위 버튼으로 바꾼다.
       · 각 묶음 줄에 <수량·금액 소계>를 달고, 줄을 누르면 접힌다(매출내역 출고장별 합계와 같은 규칙).
       · 표는 화면 바닥까지 채우고(lzMount fill), 아래로 내리면 다음 행이 이어 붙는다. */
  var _inbGrpBy='dt';                 // 'dt' = 일자▸매입처 / 'ven' = 매입처▸일자
  var _inbCollapsed={};               // 접힌 묶음 키
  var _inbFolded=false;               // 지금 '모두 접힘' 상태인지
  /* ★묶음 기준은 <버튼 2개 그대로> (2026-08-04 확정) — 지금 무엇으로 묶였는지 두 기준을
       나란히 놓고 봐야 알기 쉽다. 접기/펼치기만 <토글 하나>로 둔다. */
  function inbGrpBy(v){ _inbGrpBy=v; _inbCollapsed={}; _inbFolded=false; inboundListRender(); }
  function inbToggle(k, tr){ _lzKeep('inbWrap', k, tr, function(){ _inbCollapsed[k]=!_inbCollapsed[k]; inboundListRender(); }); }   /* 보던 자리 그대로(2026-11-18 「입고 목록도 같이」) */
  function inbFoldToggle(){
    _inbFolded=!_inbFolded;
    _inbCollapsed={};
    if(_inbFolded) inbBuild().L1.forEach(function(g1,i1){ _inbCollapsed['1#'+i1]=true; });   // 1단만 남긴다
    inboundListRender();
  }
  /* 자료 → 2단 묶음 구조 */
  function inbBuild(){
    var L1=[], m1={};
    _inbRows.forEach(function(r){
      var k1 = (_inbGrpBy==='dt') ? _fmtYmd(r.trxDt) : (r.vendorNm||'(미지정)');
      var k2 = (_inbGrpBy==='dt') ? (r.vendorNm||'(미지정)') : _fmtYmd(r.trxDt);
      var g1=m1[k1]; if(!g1){ g1=m1[k1]={ label:k1, l2:[], m2:{}, q:0, a:0, v:0, t:0, cnt:0 }; L1.push(g1); }
      g1.q+=(+r.qty||0); g1.a+=(+r.amt||0); g1.v+=(+r.vatAmt||0); g1.t+=(+r.totAmt||0); g1.cnt++;
      var g2=g1.m2[k2]; if(!g2){ g2=g1.m2[k2]={ label:k2, items:[], q:0, a:0, v:0, t:0 }; g1.l2.push(g2); }
      g2.q+=(+r.qty||0); g2.a+=(+r.amt||0); g2.v+=(+r.vatAmt||0); g2.t+=(+r.totAmt||0); g2.items.push(r);
    });
    return { L1:L1 };
  }
  function inboundListRender(){
    var wrap=document.getElementById('inbWrap'), sum=document.getElementById('inbSum'), pg=document.getElementById('inbPager');
    // 매입처는 코드 + 이름 두 칸 (2026-08-01 요청) — 총합계 colspan 은 아래에서 같이 5로 맞춰 둔다
    /* 부가세·합계 칸 (2026-11-11 사용자 「매입이든 매출이든 부가세 있으면 표시」) — 금액 = 공급가(원장), 부가세·합계 = 매입전표 줄(없으면 과세 10% 환산). 매퍼 selectInboundList 주석 */
    var thead='<thead><tr><th>입고일</th><th>매입처</th><th>매입처명</th><th>품목코드</th><th>품목명</th><th style="text-align:right">수량</th><th style="text-align:right">단가</th><th style="text-align:right">금액</th><th style="text-align:right">부가세</th><th style="text-align:right">합계</th><th>비고</th></tr></thead>';
    var tQ=0,tA=0,tV=0,tT=0; _inbRows.forEach(function(r){ tQ+=(+r.qty||0); tA+=(+r.amt||0); tV+=(+r.vatAmt||0); tT+=(+r.totAmt||0); });
    if(!_inbRows.length){ sum.textContent='입고 내역이 없습니다. (상품관리 ▸ 재고 탭에서 입고 등록 시 표시)'; wrap.innerHTML=''; pg.innerHTML=''; return; }
    var b=inbBuild(), L1=b.L1;
    sum.innerHTML='총 <b>'+_inbRows.length.toLocaleString()+'</b>건 · 수량합 <b>'+_cnum(tQ)+'</b> · 금액합 <b>'+_cnum(tA)+'</b> · 부가세 <b>'+_cnum(tV)+'</b> · 합계 <b>'+_cnum(tT)+'</b>'
      +' <span style="margin-left:10px;color:#5a6b7a">묶음</span>'
      +' <button type="button" class="'+(_inbGrpBy==='dt'?'on':'')+'" onclick="inbGrpBy(\'dt\')">일자 ▸ 매입처</button>'
      +' <button type="button" class="'+(_inbGrpBy==='ven'?'on':'')+'" onclick="inbGrpBy(\'ven\')">매입처 ▸ 일자</button>'
      +' <button type="button" style="margin-left:6px" onclick="inbFoldToggle()"'
      +   ' title="누르면 접기 ↔ 펼치기가 바뀝니다 (접으면 1단 묶음만 남습니다)">'
      +   (_inbFolded ? '⊞ 모두 펼치기' : '⊟ 모두 접기')+'</button>';
    var totalRow='<tr class="close-total"><td colspan="5" style="text-align:left">■ 총합계 ('+L1.length.toLocaleString()+(_inbGrpBy==='dt'?'일':'개 매입처')+')</td><td style="text-align:right">'+_cnum(tQ)+'</td><td></td><td style="text-align:right">'+_cnum(tA)+'</td><td style="text-align:right">'+_cnum(tV)+'</td><td style="text-align:right">'+_cnum(tT)+'</td><td></td></tr>';

    /* 표시행 목록 — 접힘을 반영해 <행 단위>로 만든다(스크롤 이어보기가 행 수로 자른다) */
    var list=[];
    L1.forEach(function(g1,i1){
      list.push({t:'1',i1:i1});
      if(_inbCollapsed['1#'+i1]) return;
      g1.l2.forEach(function(g2,i2){
        list.push({t:'2',i1:i1,i2:i2});
        if(_inbCollapsed['2#'+i1+'.'+i2]) return;
        g2.items.forEach(function(r){ list.push({t:'d',r:r}); });
      });
    });

    var g1Row=function(i1){
      var g=L1[i1], c=!!_inbCollapsed['1#'+i1];
      return '<tr class="close-grp" data-k="1#'+i1+'" onclick="inbToggle(\'1#'+i1+'\', this)" style="cursor:pointer">'
        +'<td colspan="5" style="text-align:left"><span class="ccar">'+(c?'▶':'▼')+'</span><b>'+_cesc(g.label)+'</b>'
        +' <span style="color:#5b6b7a;font-weight:600">('+g.l2.length+(_inbGrpBy==='dt'?'개 매입처':'일')+' · '+g.cnt+'건)</span></td>'
        +'<td style="text-align:right">'+_cnum(g.q)+'</td><td></td><td style="text-align:right">'+_cnum(g.a)+'</td><td style="text-align:right">'+_cnum(g.v)+'</td><td style="text-align:right">'+_cnum(g.t)+'</td><td></td></tr>';
    };
    var g2Row=function(i1,i2){
      var g=L1[i1].l2[i2], c=!!_inbCollapsed['2#'+i1+'.'+i2];
      return '<tr class="close-sub" data-k="2#'+i1+'.'+i2+'" onclick="inbToggle(\'2#'+i1+'.'+i2+'\', this)" style="cursor:pointer">'
        +'<td colspan="5" style="text-align:left; padding-left:26px"><span class="ccar">'+(c?'▶':'▼')+'</span>'+_cesc(g.label)
        +' <span style="color:#5b6b7a;font-weight:600">(품목 '+g.items.length+'건)</span></td>'
        +'<td style="text-align:right">'+_cnum(g.q)+'</td><td></td><td style="text-align:right">'+_cnum(g.a)+'</td><td style="text-align:right">'+_cnum(g.v)+'</td><td style="text-align:right">'+_cnum(g.t)+'</td><td></td></tr>';
    };
    var dRow=function(r){
      return '<tr><td>'+_fmtYmd(r.trxDt)+'</td><td>'+_cesc(r.vendorCd||'-')+'</td><td class="txt-l">'+_cesc(r.vendorNm||'-')+'</td><td>'+_cesc(r.prodCd)+'</td><td class="txt-l">'+_cesc(r.prodNm)+'</td>'
        +'<td style="text-align:right">'+_cnum(r.qty)+'</td><td style="text-align:right">'+_cnum(r.unitPrice)+'</td>'
        +'<td style="text-align:right">'+_cnum(r.amt)+'</td><td style="text-align:right">'+_cnum(r.vatAmt)+'</td><td style="text-align:right">'+_cnum(r.totAmt)+'</td><td>'+_cesc(r.remark)+'</td></tr>';
    };
    lzMount({ wrap:wrap, pager:'inbPager', head:'<table class="logi-tb">'+thead+'<tbody>'+totalRow,
              list:list, rows:INB_PAGE, capTop:214, fill:true,
              rowFn:function(x){ return (x.t==='1') ? g1Row(x.i1) : (x.t==='2') ? g2Row(x.i1,x.i2) : dRow(x.r); } });
    _stkStickyFit('inbWrap');   // 총합계 줄이 머리줄과 겹치지 않게 실제 높이로 맞춘다(2026-08-31)
    wrap.scrollTop=0;
  }
  // ── 재고현황 (전체 품목 현재고) ──
  // 한 번에 보여줄 행수 10 — 이 표만 예외다(공통 18 아님). 아래 ②수불 내역까지 한 화면에 들어와야 해서(2026-07-25 요청).
  /* 상단 재고 그리드 행수 — 10 → 7 (2026-08-07 요청).
     10 → 7 로 줄였다가, 조회줄 라벨을 빼 자리가 남아 11 로 늘렸다(2026-08-07 요청).
     하단 ②는 남은 화면 높이를 자동으로 채우므로(_stkLedFit) 이 값만 바꾸면 된다. */
  /* ── 적정재고 자동 산출 (2026-09-17, 설계 docs/설계_적정재고_자동산출_2026-09-17.md) ──
       서버(/prod/safeStockSuggest.do)가 기간 출고·현재고·입고예정·제안값을 주고, 화면은 거르고 고르기만. 적용 = 기존 /prod/safeStockBulk.do 에 src='A'.
       수기(M) 품목은 [수기 입력값도 덮어쓰기]를 켜야 체크된다. 적용 뒤 재고현황·미달 목록을 다시 읽는다. */
  function _ssgEsc(v){ return String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }   /* 이 화면엔 공용 esc 가 없다 — 표를 그리다 멈췄던 원인(2026-09-17) */
  var _ssg=[], _ssgP=null, _ssgS=null;
  function ssgOpen(){ document.getElementById('ssgPop').classList.add('on'); if(!_ssgP) ssgLoad(true); else ssgRender(); }
  function ssgClose(){ document.getElementById('ssgPop').classList.remove('on'); }
  function _ssgV(id){ var v=Number((document.getElementById(id)||{}).value); return isFinite(v)?Math.round(v):''; }
  function ssgLoad(first){
    var body = first ? '' : ('window='+_ssgV('ssgWin')+'&lead='+_ssgV('ssgLead')+'&buf='+_ssgV('ssgBuf')+'&minDays='+_ssgV('ssgMin'));
    document.getElementById('ssgBody').innerHTML='<div style="padding:36px;text-align:center;color:#8a98a8">최근 출고를 모아 계산하는 중…</div>';
    fetch('${pageContext.request.contextPath}/prod/safeStockSuggest.do',{method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:body})
      .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t||('HTTP '+r.status)); return JSON.parse(t); }); })
      .then(function(j){
        if(j && j.error){ throw new Error(j.error); }
        _ssg=(j&&j.data)||[]; _ssgP=(j&&j.params)||{}; _ssgS=(j&&j.summary)||{};
        ['ssgWin','ssgLead','ssgBuf','ssgMin'].forEach(function(id,i){ var k=['window','lead','buf','minDays'][i]; var el=document.getElementById(id); if(el && _ssgP[k]!=null) el.value=_ssgP[k]; });
        /* 처음엔 아무것도 체크하지 않는다 (2026-09-17 「체크는 사람이 하게」) — 줄마다 직접 고르거나 머리글 체크로 보이는 줄을 한꺼번에 */
        _ssg.forEach(function(x){ x._on = false; });
        ssgRender();
      })
      .catch(function(e){ document.getElementById('ssgBody').innerHTML='<div style="padding:24px;color:#c0392b">계산하지 못했습니다 — '+_ssgEsc(String(e&&e.message||e))+'</div>'; });
  }
  function _ssgRows(){
    var overM=document.getElementById('ssgOverM').checked, onlyChg=document.getElementById('ssgOnlyChg').checked, incSp=document.getElementById('ssgIncSp').checked, onlyShort=document.getElementById('ssgOnlyShort').checked;
    return _ssg.filter(function(x){
      if(onlyShort && x.afterShort!=='Y') return false;   /* 미달만(2026-09-17) — 간헐(제안 없음)도 함께 숨긴다 */
      if(x.suggestQty==null && !incSp) return false;
      if(onlyChg && x.suggestQty!=null && Number(x.diffQty)===0) return false;
      return true;
    }).map(function(x){ x._lock = (x.safeStockSrc==='M' && !overM); if(x._lock) x._on=false; return x; });
  }
  function ssgRender(){
    var rows=_ssgRows(), P=_ssgP||{}, S=_ssgS||{};
    var sel=0, selShort=0; _ssg.forEach(function(x){ if(x._on && x.suggestQty!=null){ sel++; if(x.afterShort==='Y') selShort++; } });
    document.getElementById('ssgSum').innerHTML='후보 <b>'+_cnum(S.cand)+'</b> · 바뀜 <b>'+_cnum(S.chg)+'</b> · 적용 후 미달 <b style="color:#c0392b">'+_cnum(S.newShort)+'</b> · 수기 보호 '+_cnum(S.protectM)+' · 간헐 '+_cnum(S.sporadic)+' · 음수 재고 '+_cnum(S.neg)
      +' &nbsp;|&nbsp; 선택 <b style="color:#137a6c">'+sel+'</b>'+(selShort?(' (미달 '+selShort+')'):'');
    var allOn = rows.length && rows.every(function(x){ return x._lock || x._on; });
    var h='<table class="logi-tb" style="width:100%"><thead><tr>'
      +'<th style="width:34px"><input type="checkbox" '+(allOn?'checked':'')+' onchange="ssgAll(this.checked)" title="보이는 줄 모두"></th>'
      +'<th>품목코드</th><th>품목명</th><th>규격</th><th style="text-align:right">입수</th><th style="text-align:right" title="기간 안 출고가 있었던 날수">출고일수</th>'
      +'<th style="text-align:right">'+_cnum(P.window)+'일 출고</th><th style="text-align:right">일평균</th><th style="text-align:right">현재 적정</th><th style="text-align:right">제안 적정</th><th style="text-align:right">차이</th>'
      +'<th style="text-align:right">현재고</th><th style="text-align:right">입고예정</th><th>적용 후</th></tr></thead><tbody>';
    if(!rows.length) h+='<tr><td colspan="14" style="padding:26px;text-align:center;color:#8a98a8">조건에 맞는 품목이 없습니다.</td></tr>';
    rows.forEach(function(x){
      var i=_ssg.indexOf(x), neg=Number(x.curQty)<0, sug=x.suggestQty, diff=Number(x.diffQty||0);
      var src = x.safeStockSrc==='M' ? '<span title="손으로 넣은 값" style="font-size:11px;color:#b45309;font-weight:800"> 수기</span>' : (x.safeStockSrc==='A' ? '<span title="지난 자동 산출값" style="font-size:11px;color:#137a6c;font-weight:800"> 자동</span>' : '');
      h+='<tr style="'+(x._lock?'opacity:.55;':'')+(x.afterShort==='Y'?'background:#fff6f6;':'')+'">'
        +'<td style="text-align:center">'+(sug==null?'':('<input type="checkbox" '+(x._on?'checked':'')+(x._lock?' disabled':'')+' onchange="_ssg['+i+']._on=this.checked; ssgRender()">'))+'</td>'
        +'<td><b>'+_ssgEsc(x.prodCd)+'</b></td><td>'+_ssgEsc(x.prodNm)+'</td><td style="color:#6b7a89">'+_ssgEsc(x.spec)+'</td>'
        +'<td style="text-align:right">'+_cnum(x.packQty)+'</td><td style="text-align:right">'+_cnum(x.outDays)+'</td>'
        +'<td style="text-align:right">'+_cnum(x.outQty)+'</td><td style="text-align:right">'+(Number(x.perDay)||0).toLocaleString(undefined,{maximumFractionDigits:2})+'</td>'
        +'<td style="text-align:right">'+(Number(x.safeStock)>0?_cnum(x.safeStock):'<span style="color:#b8c2cc">—</span>')+src+'</td>'
        +'<td style="text-align:right;font-weight:800;color:#137a6c">'+(sug==null?('<span style="color:#b45309;font-weight:600">'+_ssgEsc(x.flag||'')+'</span>'):_cnum(sug))+'</td>'
        +'<td style="text-align:right;'+(diff>0?'color:#c0392b':(diff<0?'color:#1f5fbf':''))+'">'+(sug==null?'':((diff>0?'+':'')+_cnum(diff)))+'</td>'
        +'<td style="text-align:right;'+(neg?'color:#c0392b;font-weight:800':'')+'" title="'+(neg?'음수 재고 — 매입 등록 확인. 가용 계산에서는 0 으로 봅니다':'')+'">'+_cnum(x.curQty)+(neg?' ⚠':'')+'</td>'
        +'<td style="text-align:right">'+_cnum(x.poRemainQty)+'</td>'
        +'<td style="text-align:center">'+(sug==null?'':(x.afterShort==='Y'?'<span style="color:#c0392b;font-weight:800">미달</span>':'<span style="color:#137a6c">충분</span>'))+'</td></tr>';
    });
    document.getElementById('ssgBody').innerHTML=h+'</tbody></table>';
  }
  function ssgAll(on){ _ssgRows().forEach(function(x){ if(!x._lock && x.suggestQty!=null) x._on=on; }); ssgRender(); }
  function ssgApply(){
    var rows=_ssg.filter(function(x){ return x._on && !x._lock && x.suggestQty!=null; }).map(function(x){ return { prodCd:x.prodCd, safeStock:Number(x.suggestQty), src:'A' }; });
    if(!rows.length){ swAlert('적용할 줄을 체크하세요.','info'); return; }
    var go=function(){
      var b=document.getElementById('ssgApplyBtn'); b.disabled=true;
      fetch('${pageContext.request.contextPath}/prod/safeStockBulk.do',{method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/json'},body:JSON.stringify({rows:rows})})
        .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t||('HTTP '+r.status)); return JSON.parse(t); }); })
        .then(function(j){
          swAlert('적정재고 <b>'+_cnum(j.done)+'</b>품목을 자동 산출값으로 적용했습니다'+(j.miss?('<br><span style="color:#c0392b">못 넣은 것 '+j.miss+'</span>'):''),'success');
          _ssgP=null; _stkShortAll=null; ssgClose(); stkStatusLoad();
        })
        .catch(function(e){ swAlert('적용하지 못했습니다 — '+_ssgEsc(String(e&&e.message||e)),'error'); })
        .then(function(){ b.disabled=false; });
    };
    if(typeof window._confirmBox==='function') window._confirmBox({ msg:'<b>'+rows.length+'</b>품목의 적정재고를 제안값으로 바꿉니다.<br><span style="font-size:13px;color:#3d4d5c">상품코드관리의 적정재고가 바뀌고, 발주서 [⚠ 추천 발주]가 이 값으로 셉니다.</span>', icon:'❓', okText:'적용', onOk:go });
    else go();
  }
  var _stkRows=[], STK_PAGE=11;
  /* 매칭코드 하위 행 접기 상태 (2026-08-07 요청)
       _stkExpAll = 전체 기본값(true=펼침) · _stkExp[코드] = 그 줄만 뒤집기
     토글하면 stkStatusRender() 로 다시 그린다 — DOM 을 뒤지는 것보다 단순하고,
     스크롤로 행이 이어붙어도 상태가 어긋나지 않는다. */
  var _stkExpAll = true, _stkExp = {};
  function stkExpOn(cd){ var v=_stkExp[cd]; return (v===undefined) ? _stkExpAll : v; }
  function stkExpToggle(cd, ev){ if(ev) ev.stopPropagation(); _stkExp[cd] = !stkExpOn(cd); stkStatusRender(); }
  /* 접기·펼치기 버튼의 모양을 상태에 맞춰 칠한다 (2026-08-07).
       on=기본(펼침) 이면 수수하게, off=접은 상태면 주황으로 채워 '지금 접어 놨다' 를 알린다.
     같은 규칙을 ①표·②수불 내역이 함께 쓰므로 한 군데에 둔다. */
  function _stkExpBtnPaint(b, on, onTxt, offTxt){
    if(!b) return;
    b.innerHTML = on ? onTxt : offTxt;
    /* ②의 [아래로 펼치기]와 같은 규칙 — 두 쪽 다 칠하되 색을 갈라 둔다(2026-08-07).
       접기(펼쳐져 있는 상태) = 초록 / 펼치기(접혀 있는 상태) = 주황. */
    b.style.color='#fff'; b.style.fontWeight='800';
    b.style.background = on ? '#137a6c' : '#b06a00';
    b.style.borderColor = on ? '#137a6c' : '#b06a00';
  }
  function stkExpToggleAll(){
    _stkExpAll = !_stkExpAll; _stkExp = {};   /* 개별 설정은 초기화 — 안 그러면 버튼과 화면이 어긋난다 */
    /* ★펼친 상태와 접은 상태를 색으로 갈라 둔다 (2026-08-07 요청 "펼치기 접기 구분되게") —
         글자만 바뀌면 ▼/▶ 를 읽어야 지금 어느 쪽인지 알 수 있었다.
       펼침(기본) = 흐린 테두리 / 접힘(손댄 상태) = 주황 채움. 매칭줄 색과 같은 계열이다. */
    var b=document.getElementById("stkExpBtn");
    if(b) _stkExpBtnPaint(b, _stkExpAll, "▼ 매칭 접기", "▶ 매칭 펼치기");
    stkStatusRender();
  }
  function _fmtYmd(s){ s=(''+(s||'')); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; }
  /* 매칭코드로 찾아 대표코드로 바꾸었을 때, 원래 친 매칭코드를 기억해 요약줄에 알린다 */
  var _stkSrchVia = '';
  function stkStatusLoad(){
    stkSrchTog();
    _stkLedCache={};   // 새로 조회하면 수불내역 캐시도 버린다(출고 반영분을 놓치지 않게)
    var q=(document.getElementById('stkSrch')||{}).value||'', ctx='${pageContext.request.contextPath}';
    /* ★매칭코드로 찾으면 대표코드로 바꿔 찾는다 (2026-08-07 — "검색이 안됨").
         재고표(TBL_STOCK_MST)는 대표코드로만 쌓인다. 매칭코드는 그 밑에 달린 이름일 뿐이라
         그대로 서버에 보내면 언제나 '자료가 없습니다' 가 된다(↳ 줄의 돋보기를 눌러도 마찬가지).
       역방향 표(_stkAliasRev)가 이미 화면에 있으므로 보내기 전에 바꿔 준다.
       ★검색어 칸은 그대로 둔다 — 친 글자가 임의로 바뀌면 "내가 친 게 아닌데?" 가 된다.
         대신 아래 요약줄에 "…의 대표코드로 찾았습니다" 를 적어 둔다. */
    _stkSrchVia = '';
    var _qq=String(q).trim();
    if(_qq && _stkAliasRev && (_stkAliasRev[_qq]||[]).length){
      _stkSrchVia = _qq;                       // 사용자가 넣은 매칭코드
      q = _stkAliasRev[_qq][0].cd;             // 실제로 찾을 대표코드
    }
    var asIn=(document.getElementById('stkAsOf')||{}).value||'', asOf=(typeof stkAsOfEff==='function') ? stkAsOfEff(asIn) : asIn;   // ★기준일이 오늘 이후면 지금 재고(원장 전체) — 2026-11-25, logi-oh.js stkAsOfEff
    var lbl=document.getElementById('stkAsOfLbl'); if(lbl) lbl.textContent = asOf ? ('기준일 '+asOf+' 까지 (기말)') : (asIn ? ('기준일 '+asIn+' (오늘 이후) = 지금 재고') : '전체 (현재고)');
    stkWhLoad();                                        // 창고 셀렉트(한 번만) — 2026-09-16 P3
    var whCd=(document.getElementById('stkWh')||{}).value||'';
    fetch(ctx+'/prod/stockStatusList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'findData='+encodeURIComponent(q)+'&asOfDt='+encodeURIComponent(asOf)+'&whCd='+encodeURIComponent(whCd) })
      .then(function(r){ return r.text(); }).then(function(t){ var j; try{ j=JSON.parse(t); }catch(e){ swAlert('재고현황 응답 오류','error'); return; } _stkRows=(j&&j.data)||[]; stkStatusRender();
        /* 거래처코드 칸 — 조회할 때마다 다시 읽는다(재고 조회를 기다리게 하지 않고, 도착하면 표만 다시 그린다).
           ★한 번만 읽고 캐시하면 방금 등록한 매칭코드가 재로그인 전까지 안 보인다(2026-08-01 지적). */
        stkAliasLoad(function(){ stkStatusRender(); });
        var st=document.getElementById('stkStamp'); if(st) st.textContent=_now2(); })
      .catch(function(e){ swAlert('통신오류: '+e.message,'error'); });
  }
  function _now2(){ var d=new Date(), p=function(n){return ('0'+n).slice(-2);}; return d.getFullYear()+'-'+p(d.getMonth()+1)+'-'+p(d.getDate())+' '+p(d.getHours())+':'+p(d.getMinutes())+':'+p(d.getSeconds()); }
  /* 창고 셀렉트 채우기 (2026-09-16 P3) — 사용 중인 창고. 한 번 채우면 그대로(창고를 새로 만들면 새로고침) */
  var _stkWhLoaded=false;
  function stkWhLoad(){
    if(_stkWhLoaded) return; _stkWhLoaded=true;
    var ctx='${pageContext.request.contextPath}', e=document.getElementById('stkWh'); if(!e) return;
    fetch(ctx+'/prod/whList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'useOnly=Y' })
      .then(function(r){ return r.json(); })
      .then(function(j){ var cur=e.value; e.innerHTML='<option value="">전 창고</option>'+((j&&j.data)||[]).map(function(w){ return '<option value="'+_cesc(w.whCd)+'">'+_cesc(w.whNm)+'</option>'; }).join(''); e.value=cur; })
      .catch(function(){ _stkWhLoaded=false; });
  }
  function stkAsOfClear(){ var el=document.getElementById('stkAsOf'); if(el) el.value=''; stkStatusLoad(); }
  /* 기준일 빠른 선택 — 0=오늘, -1=전월 말일(new Date(y,m,0) 이 전달 마지막 날이다) */
  function stkAsOfSet(kind){
    var el=document.getElementById('stkAsOf'); if(!el) return;
    var d=new Date();
    if(kind===-1) d=new Date(d.getFullYear(), d.getMonth(), 0);
    el.value = d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2);
    stkStatusLoad();
  }
  // (A) 출고반영 재집계 — 전체 SHIPOUT을 원장 O행으로 재동기화 + 현재고 재계산
  function _fmtYm6(m){ m=(''+(m||'')); return m.length===6 ? m.slice(0,4)+'-'+m.slice(4,6) : m; }
  function stkRebuild(){
    var ctx='${pageContext.request.contextPath}';
    // 1) 마감 확정월 조회 → 팝업에 '제외되는 마감월' 명시
    fetch(ctx+'/prod/closedMonths.do', { method:'POST', credentials:'same-origin' })
      .then(function(r){ return r.json(); }).catch(function(){ return {months:[]}; })
      .then(function(j){
        var ms=(j&&j.months)||[];
        /* 문구 간결화(2026-08-21 지시) — 마감 확정월이 있을 때만 제외 안내를 붙인다.
           뺀 세부(전체 기간 반영·여러 번 안전)는 버튼 tooltip·업무설명서에 남아 있다. */
        var excl = ms.length ? ('<br>제외 : <b style="color:#c0392b">마감 확정월 '+ms.map(_fmtYm6).join(', ')+'</b>') : '';
        swConfirm('전체 출고를 재고 원장에 반영하고 <b>현재고를 다시 계산</b>합니다.'+excl
                 +'<br><span style="font-size:12px;color:#b45309">출고장→창고 매핑이 있으면 <b>과거 출고까지</b> 그 창고로 다시 갈립니다 — 창고 이동으로 맞춰 둔 것과 겹칠 수 있습니다(2026-09-16).</span>'
                 +'<br>진행할까요?','🔄 출고반영 재집계').then(function(ok){ if(!ok) return;
          /* ★진행바 = 서버가 알려주는 '실제' 진행률 (2026-08-01).
               재집계는 출고일자 수만큼 원장을 다시 만들어 자료가 쌓이면 수십 초가 걸리는데,
               요청이 POST 하나라 화면이 멈춘 것처럼 보였다.
               서버(RebuildProgress)가 '몇 개 중 몇 개'를 적어 두고 여기서 짧게 물어본다 —
               시간으로 늘어나는 가짜 막대를 쓰지 않는 이유다. */
          shpProgShow('시작하는 중…', '🔄 출고반영 재집계');
          _shpProgIndet('시작하는 중…');                 // 총량을 받기 전 — 꽉 찬 줄무늬로 '살아있음'을 보인다
          var _t0 = Date.now();
          function _tick(){
            fetch(ctx+'/prod/stockRebuildProgress.do', { method:'POST', credentials:'same-origin' })
              .then(function(r){ return r.json(); })
              .then(function(p){
                var el = Math.round((Date.now()-_t0)/1000) + '초';
                if(!p || !p.running){                   // 시작 전이거나 이미 끝남 — POST 응답이 마무리한다
                  _shpProgIndet('진행 중… (경과 '+el+')'); return;
                }
                if(p.total > 0){
                  /* 마지막 '현재고 집계' 단계가 남아 있으므로 95% 에서 멈춰 둔다 */
                  _shpProgWidth(Math.min(95, p.done * 95 / p.total), false);
                  _shpProgLab(p.phase + '  ('+p.done+' / '+p.total+' · 경과 '+el+')');
                } else {
                  _shpProgIndet((p.phase||'준비 중…')+'  (경과 '+el+')');
                }
              })
              .catch(function(){                        // 폴링 실패해도 멈춘 것처럼 보이지 않게
                _shpProgIndet('진행 중… (경과 '+Math.round((Date.now()-_t0)/1000)+'초)');
              });
          }
          _tick();                                      // 첫 조회를 기다리지 않는다(첫 단계가 길 수 있다)
          var poll = setInterval(_tick, 500);
          function stop(){ clearInterval(poll); shpProgHide(); }
          fetch(ctx+'/prod/stockRebuild.do', { method:'POST', credentials:'same-origin' })
            .then(function(res){ return res.text().then(function(t){ return {ok:res.ok,t:t}; }); })
            .then(function(r){
              clearInterval(poll);
              if(!r.ok){ shpProgHide(); swAlert('재집계 실패: '+((r.t||'').trim()),'error'); return; }
              shpProgDone();
              setTimeout(function(){ shpProgHide();
                swAlert('출고반영 재집계 완료 · 출고일자 <b>'+(r.t||'0')+'</b>건 반영','success'); stkStatusLoad();
              }, 350);
            })
            .catch(function(e){ stop(); swAlert('통신오류: '+e.message,'error'); });
        });
      });
  }
  // 재고현황 행 클릭 → 그 품목의 수불 내역(근거)을 하단 ② 그리드에 표시
  var _IOGB={I:'입고',O:'출고',R:'반품',A:'조정'};
  /* ★반품 판별 (2026-11-13 요청 「반품처리 되는 것 반품 표시」) — 매입 반품은 원장에 IO_GB='I' 에 음수 수량으로,
       판매 반품은 'O' 음수(또는 'R')로 남는다. 종전엔 '입고 -100' 으로 보여 입고인지 반품인지 헷갈렸다.
       표시만 바꾼다 — 재고 계산(부호 그대로 합산)은 그대로. */
  function _ioRet(l){ var q=+(l&&l.qty)||0; return l && ((l.ioGb==='I'&&q<0)||(l.ioGb==='O'&&q<0)||l.ioGb==='R'); }
  function _ioLbl(l){ if(!_ioRet(l)) return _IOGB[l.ioGb]||l.ioGb; return l.ioGb==='I' ? '반품' : (l.ioGb==='O' ? '반품(매출)' : '반품'); }
  function _ioTip(l){ return l.ioGb==='I' ? '매입 반품 — 매입처로 되돌려 보낸 수량(재고에서 빠짐)' : '판매 반품 — 거래처에서 되돌아온 수량(재고에 더해짐)'; }
  // 사업장 셀: 여러 곳이면 첫 곳 + [＋N] 만 표시 — 클릭하면 전체 펼침/접기
  /* 대체출고 표시 — 품목코드 칸 아래에 '실제로 나간 매칭코드(수량)' 를 한 줄에 하나씩 붙인다.
       재고는 대표코드(주코드) 하나로 떨어지지만 실제 출고는 거래처 매칭코드다.
       서버(selectStockLedgerList.extCds)가 '코드(수량), 코드(수량)' 으로 주고,
       대체가 없는 줄은 빈 값이라 평소 화면은 대표코드 한 줄만 보인다.
     ★한 줄에 하나씩 : 콤마로 이어 붙이면 두 개만 돼도 줄이 접혀 읽기 어렵다(2026-08-07 요청).
     수불 내역·입출고 나누어보기 세 곳이 같이 쓰므로 함수로 뺐다. */
  /* ②수불 내역 표 높이를 '화면에 남은 만큼' 으로 맞춘다 (2026-08-07).
       종전엔 max-height 가 210px 로 박혀 있어, 검색으로 상단 그리드가 짧아지면
       아래에 큰 빈 공간이 남고 정작 수불 내역은 좁은 칸에서 스크롤해야 했다.
     · 상단 그리드 행수(STK_PAGE)가 바뀌어도 알아서 따라온다.
     · 창 크기가 바뀔 때도 다시 잡는다(아래 resize). 최소 180px 는 지켜 너무 납작해지지 않게. */
  function _stkLedFit(){
    /* ★①현재고 그리드 + ②수불 내역의 세로 배분을 <한 곳에서> 잡는다 (2026-08-28 재작성 —
         「글자 축소시 빈공간」 3차 신고가 이 화면. 종전엔 ①이 46vh 고정이라 ② 자료가 적으면
         그 아래가 통째로 비었다). ② 가 실제로 쓰는 만큼(상한 380 CSS px)만 남기고 나머지를 ① 에 준다.
       ★/kz = 글자 축소·확대 역보정 — innerHeight·rect 는 실제 화면 px, maxHeight 는 패널 zoom 을
         받는 CSS px 라 나눠야 한다(.ss-scroll 의 --kz 주석 참고).
       ①은 lzMount noFit 이라 여기가 유일한 높이 결정자다 — 높이를 키운 뒤 모자란 행을 이어 붙인다. */
    var kz=parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--kz'))||1;
    var w=document.getElementById('stkStatusWrap'), b=document.getElementById('stkLedgerBody');
    /* ⚠나누어보기 확대(_stkTopFitSel)가 ①을 선택줄만 남게 줄여 둔 동안(_savedMax 보관 중)은
       ① 높이를 건드리면 안 된다 — 되돌리기(2026-08-07 「원위치 하면 원복」)가 깨진다. */
    if(w && w._savedMax!=null) w=null;
    if(w && w.getBoundingClientRect().top){
      var t1=w.getBoundingClientRect().top;
      var need=(b && b.scrollHeight>40) ? Math.min(b.scrollHeight, 380)+130 : 310;   // ②내용+제목·머리줄 (미선택 시 예약 310)
      w.style.maxHeight=stkTopH(w, Math.max(240, Math.floor((window.innerHeight - t1)/kz - need)), (window.innerHeight - t1)/kz)+'px';   /* 막대로 고른 높이가 있으면 그 값(logi-oh.js, 2026-09-30) */
      if(window.lzFill && w._lz){   // 커진 높이만큼 행을 이어 붙인다(안 붙이면 표 안이 빈다)
        for(var g=0; w._lz.from<w._lz.list.length && w.scrollHeight<=w.clientHeight+2 && g<200; g++) lzFill(w);
      }
    }
    if(!b) return;
    var top=b.getBoundingClientRect().top;
    if(!top) return;                       // 아직 안 그려졌으면 건너뛴다
    b.style.maxHeight=Math.max(180, Math.floor((window.innerHeight - top)/kz - 20))+'px';
  }
  window.addEventListener('resize', function(){ _stkLedFit(); });

  /* 서버 형식 '코드(수량)~사업장들|코드(수량)~사업장들' → [{cd,qty,biz}, …] */
  function _extParse(v){
    if(!v) return [];
    return String(v).split('|').map(function(seg){
      var t=seg.split('~'), head=t[0]||'', biz=t.slice(1).join('~')||'';
      var m=head.match(/^(.*)\((\-?[\d.]+)\)$/);
      return m ? { cd:m[1], qty:m[2], biz:biz } : { cd:head, qty:'', biz:biz };
    });
  }
  /* ★매칭코드를 고르면 그 코드분만 남긴 '가짜 원장 줄' 을 만든다 (2026-08-07 수정)
       종전에는 날짜 줄을 통째로 남겨서
         · 수량은 대표 전체(그 날 나간 모든 코드 합)로 잡히고
         · 하위 행에는 고르지 않은 코드까지 그대로 나왔다
       그래서 "매칭 1000455376 만" 인데 총계·하위가 안 맞았다(사용자 지적).
     → 수량·사업장·extCds 를 그 코드 것으로 갈아 끼운 사본을 돌려준다.
       그 코드가 없는 날짜 줄은 null → 걸러진다. 금액은 원장이 코드별로 안 나뉘어 0. */
  function _extPick(l, cd){
    /* ★매칭이 '섞인 날'만 서버가 extCds 를 채운다(그 날만 코드별로 갈라야 하니까).
         매칭이 하나도 없는 날은 빈 값이고, 그 날 출고는 전부 대표코드 몫이다.
         그 줄까지 버리면 대표코드를 골랐을 때 수량이 확 줄어 ①표와 안 맞는다
         (실측 1000455376 : ①55 인데 ②6 만 — 55 = 혼재일 6 + 매칭없는날 49, 2026-08-07).
       그래서 '대표코드를 고른 경우' 에 한해 빈 줄은 통째로 살린다. */
    if(!l.extCds && cd===l.prodCd) return l;
    var e=_extParse(l.extCds).filter(function(x){ return x.cd===cd; })[0];
    if(!e) return null;
    var o={}; for(var k in l) o[k]=l[k];
    /* ★품목코드 칸도 고른 코드로 바꾼다 (2026-08-07 요청 "매칭선택시에는 자기것만 나와야 합니다").
         재고가 빠지는 건 대표코드지만, 이 표는 지금 그 매칭코드로 나간 내역만 보고 있다.
         칸에 대표코드가 남아 있으면 줄마다 고른 코드와 다른 코드가 적혀 있어 딴 걸 보는 듯하다. */
    o.prodCd = cd;
    /* 품명도 그 코드의 거래처 품명으로 맞춘다(등록이 없으면 대표 품명 그대로 둔다). */
    o.prodNm = _extNmOf(l.prodCd, cd) || l.prodNm;
    o.qty = +e.qty || 0;
    o.amt = 0; o.unitPrice = 0;
    o.bizCd = e.biz || '';
    o.extCds = cd+'('+e.qty+')~'+(e.biz||'');
    return o;
  }
  /* 매칭코드의 '거래처 품명' — 대체출고 줄의 품명 칸에 쓴다(2026-08-07 요청).
     매칭표(_stkAlias)는 주코드로 걸려 있고 그 안에 {cd, nm} 이 들어 있다.
     대표코드 자신이거나 이름이 없으면 빈 문자열 — 억지로 대표 품명을 넣지 않는다.
     (같은 코드인데 이름만 다르면 "다른 물건인가" 하고 헷갈린다) */
  function _extNmOf(prodCd, extCd){
    if(!_stkAlias || !extCd) return '';
    var l=_stkAlias[String(prodCd||'').trim()]||[];
    for(var i=0;i<l.length;i++) if(l[i].cd===extCd) return l[i].nm||'';
    return '';
  }
  function _bizCell(v){
    v=(''+(v||'')).trim(); if(!v) return '';
    var a=v.split(', ');
    if(a.length<2) return _cesc(v);
    return '<span class="bizshort">'+_cesc(a[0])
      +' <a href="javascript:void(0)" style="color:#137a6c;font-weight:800;text-decoration:none;white-space:nowrap" onclick="_bizToggle(this,event)" title="사업장 '+a.length+'곳 모두 보기">＋'+(a.length-1)+'</a></span>'
      +'<span class="bizfull" style="display:none">'+_cesc(v)
      +' <a href="javascript:void(0)" style="color:#9aa7b3;font-weight:800;text-decoration:none;white-space:nowrap" onclick="_bizToggle(this,event)" title="접기">－</a></span>';
  }
  function _bizToggle(el, e){
    if(e){ e.stopPropagation(); }
    var td=el.parentNode; while(td && td.tagName!=='TD') td=td.parentNode; if(!td) return;
    var s=td.querySelector('.bizshort'), f=td.querySelector('.bizfull'); if(!s||!f) return;
    var open=(f.style.display==='none');
    f.style.display=open?'':'none'; s.style.display=open?'none':'';
  }
  /* 하단 ②수불내역을 부를 때마다 1 씩 올린다 — 늦게 도착한 옛 응답이 새 선택을
     덮어써서 '엉뚱한 품목이 잠깐 보이는' 현상을 막는다. */
  var _stkLedSeq = 0;
  /* extCd 를 주면 그 매칭코드로 나간 줄만 아래 ②에 보여 준다 (2026-08-07 요청).
     ①표의 ↳ 매칭코드 줄을 눌렀을 때 쓴다. 서버는 그대로 두고 화면에서 거른다 —
     원장은 대표코드 하루 한 줄이고, 매칭코드별 내역은 extCds 안에 이미 들어 있다. */
  /* ★고른 품목을 ①그리드 맨 위로 올리고, ②를 화면 끝까지 펴 준다 (2026-08-07 요청).
       종전에는 목록 한가운데를 누르면 그 줄이 중간에 걸리고, ②는 화면 밖으로 밀려
       한 뼘밖에 안 보였다. 둘은 늘 같이 움직여야 뜻이 산다 — 위에서 고른 것을 아래에서 보니까.
     1) ①안쪽 스크롤 : 고른 줄이 얼어 있는 머리(머리줄+총합계) 바로 밑에 서게 한다.
        ↳ 매칭 줄을 눌렀어도 <대표코드 줄>을 올린다 — 대표가 위, 매칭이 그 아래여야 순서가 맞다.
     2) 바깥(.logi-main) 스크롤 : ②가 화면 아래로 잘려 있으면 그만큼 끌어올린다.
     3) _stkLedFit : 남은 높이를 ②가 다 쓰게 한다.
     ※ 줄이 스크롤에 따라 이어 붙는 목록(lzMount)이라, 다음 프레임에 한 번 더 잡는다. */
  /* ★얼어 있는 머리줄(thead) 높이를 <재서> CSS 변수 --thh 로 넣는다 (2026-08-31).
       총합계 줄은 top:var(--thh) 로 그 바로 밑에 붙는다.
     ⚠종전엔 CSS 에 34px/37px 로 박아 뒀다 — 화면 배율(가+/가-)을 올리면 머리줄이 더 높아져
       총합계 줄이 머리줄 위로 겹쳐 보였다("1번 선택하고 2번 하면 상단 구분이 겹침").
     ★배율·창크기·표 다시그리기 어느 쪽이든 값이 달라지므로 그때마다 다시 잰다. */
  function _stkStickyFit(id){
    var ids = id ? [id] : ['stkStatusWrap','inbWrap'];
    ids.forEach(function(k){
      var w=document.getElementById(k); if(!w) return;
      var th=w.querySelector('table thead');
      if(th && th.offsetHeight>0) w.style.setProperty('--thh', th.offsetHeight+'px');
    });
  }
  window.addEventListener('resize', function(){ _stkStickyFit(); });
  function _stkScrollTop(wrap, el){
    var run=function(){
      var top=el;
      while(top && !top.getAttribute('data-main')) top=top.previousElementSibling;
      if(!top) top=el;
      _stkStickyFit(wrap.id);        // 총합계 줄이 붙을 자리를 먼저 실제 높이로 맞춘다
      var frozen=0;
      var _th=wrap.querySelector('table thead');          if(_th) frozen+=_th.offsetHeight;
      var _tt=wrap.querySelector('tbody tr.close-total'); if(_tt) frozen+=_tt.offsetHeight;
      wrap.scrollTop += top.getBoundingClientRect().top - wrap.getBoundingClientRect().top - frozen;
      /* ②를 화면 끝까지 — 카드가 아래로 잘려 있으면 바깥 스크롤을 그만큼 내린다 */
      var main=document.querySelector('.logi-main'), bd=document.getElementById('stkLedgerBody');
      if(main && bd){
        var need = bd.getBoundingClientRect().top + 180 + 20 - window.innerHeight;
        if(need > 0) main.scrollTop += need;
      }
      _stkLedFit();
    };
    run();
    if(window.requestAnimationFrame) requestAnimationFrame(run);
  }
  var _stkSelSeq = 0;   /* 지금 고른 품목 — 표를 다시 그려도 선택을 되살리는 데 쓴다(2026-08-07) */
  function stkLedgerDetail(prodSeq, el, extCd){
    _stkLedExt = extCd || "";   /* ①의 ↳ 매칭 줄을 눌렀으면 그 코드, 대표 줄이면 빈 값 */
    _stkSelSeq = prodSeq || 0;
    /* 선택행 하이라이트 — 전 행을 돌며 인라인 style 을 지우면 그때마다 화면이 다시 계산돼
       행이 많을수록 눈에 띄게 껌벅인다. 직전 선택 하나만 벗긴다(2026-08-06 지적). */
    var wrap=document.getElementById('stkStatusWrap');
    /* ★querySelector 는 첫 줄 하나만 반환한다 — 선택 표시가 둘 이상일 때
       하나만 벗겨져 이전 것이 남았다(2026-08-07 지적: 대표 줄 + ↳ 줄이 동시에 초록).
       표시는 .stk-on 이 붙은 줄뿐이라 전부 벗겨도 부담이 없다(대개 1~2개). */
    if(wrap){
      var _prevs=wrap.querySelectorAll('tbody tr.stk-on');
      for(var _p=0;_p<_prevs.length;_p++){ _prevs[_p].classList.remove('stk-on'); _prevs[_p].style.background=''; }
    }
    /* 배경은 위 CSS(.stk-on)가 준다 — 인라인으로 또 칠하면 CSS 를 고쳐도 안 바뀐다(2026-08-07) */
    if(el){ el.classList.add('stk-on'); }
    /* ★고른 품목을 그리드 맨 위로 올린다 (2026-08-07 요청).
         목록 한가운데를 누르면 그 줄과 딸린 ↳ 매칭 줄이 화면 중간에 걸려,
         아래 ②와 견주려면 눈이 위아래로 왔다 갔다 해야 했다.
       · ↳ 줄을 눌렀어도 <대표코드 줄>을 올린다 — 대표가 위, 매칭이 그 아래로 서야 순서가 맞다.
       · 얼어 있는 머리(표 머리줄 + 총합계 줄) 높이만큼 빼야 그 바로 밑에 붙는다. */
    /* ★줄을 눌렀다고 목록을 움직이지 않는다 (2026-08-07 "상단 클릭시 무조건 상단으로 가는데").
         맨 위로 올리는 건 [▲ 아래로 펼치기] 를 눌렀을 때뿐이고, [▼ 접기] 면 있던 자리로 돌아온다.
         펼쳐 놓은 채로 다른 줄을 고르면 그 줄에 맞춰 다시 잡아 준다. */
    if(_stkLedMax && el && wrap){ _stkTopFitSel(true); _stkScrollTop(wrap, el); }
    if(!prodSeq){ document.getElementById('stkLedgerHead').innerHTML='<span style="color:#c0392b">이 품목은 수불원장 키가 없어 내역을 조회할 수 없습니다.</span>'; document.getElementById('stkLedgerBody').innerHTML=''; return; }
    var ctx='${pageContext.request.contextPath}', row=null;
    for(var i=0;i<_stkRows.length;i++){ if((_stkRows[i].prodSeq||0)==prodSeq){ row=_stkRows[i]; break; } }
    var myTurn = ++_stkLedSeq;
    /* ★껌벅임 해결 (2026-08-06 지적) —
       종전엔 머리줄을 '불러오는 중…' 한 줄로 갈아치웠다. 그래서 누를 때마다 제목이
       사라졌다 나타나고, 응답이 오면 표가 훌쩍 뛰었다.
       이제 : ① 제목·품명은 이미 손에 있는 상단 행 자료로 **즉시** 그린다(기다릴 이유가 없다)
              ② 본문은 지우지 않고 살짝 흐리게만 — 자리가 그대로라 표가 안 뛴다
              ③ 응답이 오면 흐림만 풀고 본문을 바꾼다 */
    var hd=document.getElementById('stkLedgerHead'), bd=document.getElementById('stkLedgerBody');
    hd.innerHTML='<div style="font-weight:800;font-size:14px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">'+_cesc(row?row.prodCd:'')+' <span style="font-weight:400;color:#37475a">'+_cesc(row?row.prodNm:'')+'</span></div>'
      + '<div style="color:#9aa7b3;font-size:13px;white-space:nowrap;margin-left:14px">불러오는 중…</div>';
    /* ★한 번 본 품목은 다시 부르지 않는다 (2026-08-06 속도 확인) —
         ↑↓ 로 목록을 훑을 때 같은 줄을 오가는 일이 잦은데, 그때마다 서버를 부르면
         50~200ms 씩 기다린다. 캐시가 있으면 그리기만 하므로 눈에 띄게 빨라진다.
       ★캐시는 [조회]·[새로고침] 때 비운다(stkStatusLoad) — 출고가 반영되면 옛 값이 남으면 안 된다. */
    if(_stkLedCache[prodSeq]){
      _stkLedRaw=_stkLedCache[prodSeq]; _stkLedRow=row;
      if(bd) bd.style.opacity='1';
      var _t0=(window.performance&&performance.now)?performance.now():0;
      _stkLedPaint();
      _stkLedLog(prodSeq, -1, _t0);
      return;
    }
    if(bd){ bd.style.transition='opacity .12s'; bd.style.opacity='.45'; }
    var _tReq=(window.performance&&performance.now)?performance.now():0;
    fetch(ctx+'/prod/stockList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'prodSeq='+encodeURIComponent(prodSeq) })
      .then(function(r){ return r.text(); }).then(function(t){
        if(myTurn!==_stkLedSeq) return;                 // 그새 다른 행을 눌렀다 — 이 응답은 버린다
        var _tGot=(window.performance&&performance.now)?performance.now():0;
        if(bd) bd.style.opacity='1';
        var j; try{ j=JSON.parse(t); }catch(e){ swAlert('수불 내역 응답 오류','error'); return; }
        /* 서버는 전 기간을 한 번에 준다. 받은 것을 그대로 들고 있다가 화면에서 기간만 잘라 쓴다
           — 기간 버튼(1/2/3/6개월·전체)을 눌러도 다시 조회하지 않아 즉시 바뀐다(2026-08-06 요청). */
        _stkLedRaw = (typeof stkLedTimeSort==='function') ? stkLedTimeSort((j&&j.data)||[]) : ((j&&j.data)||[]);   /* 같은 날은 올린 시각순 (2026-12-19) */
        _stkLedCache[prodSeq] = _stkLedRaw;
        _stkLedRow = row;
        _stkLedPaint();
        _stkLedLog(prodSeq, _tGot-_tReq, _tGot);
      }).catch(function(e){
        if(myTurn!==_stkLedSeq) return;
        if(bd) bd.style.opacity='1';
        swAlert('통신오류: '+e.message,'error');
      });
  }

  /* ── ②수불내역 기간 (2026-08-06 요청) ────────────────────────────────
       기본 1개월. 오래된 품목은 수백 건이 한꺼번에 나와 최근 흐름이 안 보였다.
       ★서버 재조회 없이 화면에서만 자른다 — 버튼을 눌러도 기다림이 없다. */
  /* _stkLedMon : 몇 개월치를 보여 줄지. **0 = 전체**
       기본값 변경 이력(2026-08-06) : 1개월 → 2개월 → 12개월 → **전체**(최종).
       인덱스 추가로 서버가 100ms 안쪽으로 빨라져 전체를 봐도 느리지 않다. */
  var _stkLedRaw=[], _stkLedRow=null, _stkLedMon=0;
  /* ②수불 내역 대체출고 하위 행 펼침 상태 (2026-08-07 요청) */
  var _ledExpAll = true;
  /* ①에서 고른 매칭코드 — 빈 문자열이면 그 품목 전체(2026-08-07) */
  var _stkLedExt = "";
  function ledExpToggle(){ _ledExpAll = !_ledExpAll; _stkLedPaint(); }

  /* ★②를 화면 위까지 끌어올리기 (2026-08-07 요청 — "하단 내용을 위까지 올리는 것").
       종전에 넣은 [매칭 접기] 는 하위 줄을 접는 것이라 뜻이 달랐다.
       여기서는 ①카드를 통째로 접어, 남는 자리를 ②가 다 쓰게 한다(높이는 _stkLedFit 이 알아서).
     · 조회 조건·상단 그리드는 접힐 뿐 지워지지 않는다 — 다시 누르면 그대로 돌아온다.
     · ESC 로도 풀 수 있게 해 둔다(넓혀 놓고 버튼을 못 찾는 일을 막는다). */
  var _stkLedMax = false;
  /* ★①은 그대로 두고 ②만 아래로 편다 (2026-08-07 "상단내용 밑으로 펼쳐져야 함").
       처음에는 ①카드를 감춰 ②를 끌어올렸는데, 그러면 위에서 무엇을 골랐는지가 안 보이고
       되돌릴 때 화면이 튀었다("접기하면 반대로"). 위는 자리를 지키고, 아래가 길어지는 게 맞다.
     펼침 = ②의 높이 제한을 풀어 <모든 줄>을 그대로 늘어놓는다(스크롤은 바깥 화면이 맡는다).
     접힘 = 종전처럼 남은 화면 높이에 맞춘 상자 안에서 스크롤(_stkLedFit). */
  /* 펼칠 때 ①을 <고른 줄과 그 매칭 줄들> 높이로만 줄인다 (2026-08-07 "매칭코드있으면 그밑으로 까지").
       ①을 통째로 감추면 무엇을 고른 건지 안 보이고, 그대로 두면 ②가 커질 자리가 없다.
       고른 줄 묶음만 남기면 위는 뜻을 잃지 않고 아래는 화면 끝까지 쓴다.
     접을 때는 lzFit 이 잡아 둔 높이를 도로 넣는다(직접 계산하지 않는다 — 규칙이 두 벌이 되면 어긋난다). */
  function _stkTopFitSel(on){
    var w=document.getElementById('stkStatusWrap'); if(!w) return;
    var main=document.querySelector('.logi-main');
    if(!on){
      /* ★접으면 <있던 자리로> 되돌린다 (2026-08-07 요청 "원위치 하면 원복") —
           높이만 되돌리고 스크롤을 그대로 두면, 보던 줄이 아닌 엉뚱한 데서 다시 시작한다. */
      if(w._savedMax!=null){ w.style.maxHeight=w._savedMax; w._savedMax=null; }
      if(w._savedTop!=null){ w.scrollTop=w._savedTop;       w._savedTop=null; }
      if(main && w._savedMainTop!=null){ main.scrollTop=w._savedMainTop; w._savedMainTop=null; }
      return;
    }
    var sel=_stkSelSeq ? w.querySelector('tbody tr[data-seq="'+_stkSelSeq+'"]') : null;
    if(!sel) return;
    if(w._savedMax==null){
      w._savedMax=w.style.maxHeight;
      w._savedTop=w.scrollTop;
      if(main) w._savedMainTop=main.scrollTop;
    }
    _stkStickyFit('stkStatusWrap');  // 높이를 잡기 전에 고정 자리부터 맞춘다
    var h=0;
    var th=w.querySelector('table thead');          if(th) h+=th.offsetHeight;
    var tt=w.querySelector('tbody tr.close-total'); if(tt) h+=tt.offsetHeight;
    h+=sel.offsetHeight;
    /* 다음 품목 줄(data-main) 이 나오기 전까지가 이 줄에 딸린 ↳ 매칭 줄들이다 */
    var n=sel.nextElementSibling;
    while(n && !n.getAttribute('data-main')){ h+=n.offsetHeight; n=n.nextElementSibling; }
    w.style.maxHeight=(h+2)+'px';
  }
  function stkLedMaxToggle(){
    _stkLedMax = !_stkLedMax;
    _stkLedPaint();          // 버튼 글자를 바꾸기 위해 머리를 다시 그린다
    _stkTopFitSel(_stkLedMax);
    if(_stkLedMax){
      /* 펼칠 때<만> 고른 묶음을 맨 위로 올린다 — 줄만 눌렀을 땐 목록이 움직이지 않는다
         (2026-08-07 "펼치기 할때 가게, 원위치 하면 원위치로"). */
      var w=document.getElementById('stkStatusWrap');
      var sel = (w && _stkSelSeq) ? w.querySelector('tbody tr[data-seq="'+_stkSelSeq+'"]') : null;
      if(w && sel) _stkScrollTop(w, sel);
      else _stkLedFit();
    }else{
      _stkLedFit();   // 자리는 _stkTopFitSel 이 이미 되돌렸다
    }
  }
  document.addEventListener('keydown', function(e){
    if(e.keyCode===27 && _stkLedMax) stkLedMaxToggle();
  });
  /* 매칭코드 선택 해제 — 그 품목 전체 내역으로 되돌린다 */
  function stkLedExtClear(){ _stkLedExt=""; _stkLedPaint(); }
  /* 품목별 수불내역 캐시 — [조회]·[새로고침] 때 비운다(stkStatusLoad) */
  var _stkLedCache={};
  /* 속도 확인용 로그 (2026-08-06) — F12 콘솔에 찍힌다.
       서버 : 응답까지 걸린 시간 (캐시면 '캐시')
       그리기 : 받은 뒤 화면에 뿌리는 데 걸린 시간
     둘 중 어느 쪽이 느린지 이걸로 가른다 — 느리다는 느낌만으로는 고칠 곳을 몸른다. */
  function _stkLedLog(prodSeq, ms, t0){
    if(!window.console||!console.log) return;
    var t1=(window.performance&&performance.now)?performance.now():0;
    var draw=(t0&&t1)?Math.round(t1-t0):0;
    console.log('[수불내역] prodSeq='+prodSeq
      +' · 서버 '+(ms<0?'캐시(0ms)':Math.round(ms)+'ms')
      +' · 그리기 '+draw+'ms'
      +' · 전체 '+_stkLedRaw.length+'건');
  }
  function stkLedMon(m){
    _stkLedMon = m;
    var box=document.getElementById('stkLedMonBox');
    if(box){ var b=box.querySelectorAll('button');
      for(var i=0;i<b.length;i++) b[i].className = (String(b[i].getAttribute('data-m'))===String(m)) ? 'btn-teal' : 'btn-line'; }
    _stkLedPaint();
  }
  /* 기준일 = 오늘에서 m개월 전 (YYYYMMDD 문자열로 비교 — trxDt 가 그 형식이다) */
  function _stkLedCut(){
    if(!_stkLedMon) return '';
    var d=new Date(); d.setMonth(d.getMonth()-_stkLedMon);
    return d.getFullYear()+('0'+(d.getMonth()+1)).slice(-2)+('0'+d.getDate()).slice(-2);
  }
  function _stkLedPaint(){
    var row=_stkLedRow, hd=document.getElementById('stkLedgerHead'), bd=document.getElementById('stkLedgerBody');
    if(!hd||!bd) return;
    var cut=_stkLedCut();
    var rows = cut ? _stkLedRaw.filter(function(l){ return String(l.trxDt||'').replace(/-/g,'') >= cut; }) : _stkLedRaw;
    /* ①에서 ↳ 매칭 줄을 눌러 들어온 경우 — 그 코드가 섞인 날짜 줄만 남긴다(2026-08-07). */
    if(_stkLedExt) rows = rows.map(function(l){ return (l.ioGb==='O') ? _extPick(l, _stkLedExt) : null; }).filter(Boolean);
    /* 걸러 보는 중에는 '출고'만 남는다 — 매칭코드는 출고에만 붙기 때문(입고는 주코드로 들어온다).
       그래서 입고·조정 줄이 통째로 빠지고 수량도 그 코드 몫만 남아, 표만 보면 값이 틀린 줄 안다
       (2026-08-07 "표시 주는 값이 이상함" 지적). 무엇을 보고 있는지 머리말에 숫자로 밝혀 둔다. */
    var _extSum=0, _extDays=0;
    if(_stkLedExt){ rows.forEach(function(l){ _extSum += (+l.qty||0); _extDays++; }); }
    {
        /* ★요약(입고계·출고계·현재고…)은 뺐다 (2026-08-07 요청) —
             같은 수치가 위 ①표의 그 품목 줄에 이미 있고,
             [입·출고 나누어보기] 창 상단 그리드에도 또 있다. 세 군데는 과하다.
           ★머리는 바깥 div 없이 한 조각만 넣는다 — stkLedgerHead 자체가 이미
             제목과 같은 줄에 서 있는 flex 줄이다(2026-08-06 한 줄 통합). */
        /* 대체출고 하위 행 접기/펼치기 (2026-08-07 요청) — ①표와 같은 방식.
           매칭이 섞인 날은 한 날짜가 여러 줄이 되어 훑기 어렵다. 여기서 한꺼번에 접는다. */
        var head=  '<div style="display:flex;align-items:center;gap:8px;min-width:0">'
                 + '<span style="font-weight:800;font-size:14px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">'+_cesc(row?row.prodCd:'')+' <span style="font-weight:400;color:#37475a">'+_cesc(row?row.prodNm:'')+'</span></span>'
                 /* ★[위로 넓히기] — ①카드를 접어 이 표가 화면 위까지 올라오게 한다(2026-08-07 요청).
                      종전 자리에 있던 [매칭 접기] 는 뜻이 달라 뺐다("이 기능 제외하고" 지적). */
                 /* ★두 상태 다 채움색으로 두되 색을 갈라 둔다 (2026-08-07 "접기처럼 색깔") —
                      한쪽만 칠해 두면 안 칠해진 쪽이 눌리지 않는 글자처럼 보였다.
                    펼치기 = 주황(매칭줄 계열) / 접기 = 초록(이 화면의 기본색). 화살표도 뒤집었다. */
                 + '<button class="btn-line" onclick="stkLedMaxToggle()" style="height:22px;padding:0 8px;font-size:11.5px;white-space:nowrap;flex:0 0 auto'
                 + ';color:#fff;font-weight:800'
                 + (_stkLedMax ? ';background:#137a6c;border-color:#137a6c' : ';background:#b06a00;border-color:#b06a00')+'"'
                 + ' title="'+(_stkLedMax?'위 ① 목록을 원래 높이로 되돌립니다. (ESC 로도 됩니다)'
                                        :'위 ①은 고른 줄과 그 매칭 줄만 남기고, 이 표를 위로 끌어올려 화면 끝까지 폅니다.')+'">'
                 /* 글자와 화살표를 맞춘다 — ①이 줄면서 이 표가 <위로> 올라오는 동작이다(2026-08-07) */
                 + (_stkLedMax?'▼ 접기':'▲ 위로 펼치기')+'</button>'
                 + (_stkLedExt ? '' : stkLedWhBal(_stkLedRaw))   /* 창고별 현재고 · 처음 입고 창고 (2026-12-16) */
                 /* 매칭코드로 걸러 보는 중이면 그 사실과 푸는 길을 함께 보여 준다(2026-08-07) */
                 + (_stkLedExt ? ' <span style="color:#b06a00;font-weight:800;font-size:12px;white-space:nowrap"'
                               + ' title="매칭코드는 출고에만 붙습니다(입고는 대표코드로 들어옴). 그래서 이 상태에서는 출고 줄만 보이고, 수량도 이 코드로 나간 몫만 나옵니다.">'
                               + '· '+_cesc(_stkLedExt)+' 출고만 &nbsp;<span style="color:#137a6c">'+_cnum(_extSum)+'</span>'
                               + ' <span style="font-weight:400;color:#5a6b7a">('+_extDays+'일)</span></span>'
                               + ' <a href="javascript:void(0)" onclick="stkLedExtClear()" style="font-size:11.5px;color:#137a6c;font-weight:800;text-decoration:none;white-space:nowrap" title="이 품목 전체로 되돌립니다">✕ 전체</a>' : '')
                 + '</div>';
        var _ledWhOn=(!_stkLedExt) && (typeof stkLedTagOn==='function' ? stkLedTagOn(_stkLedRaw) : stkLedWhOn(_stkLedRaw));   /* 창고 꼬리표를 보일지 (2026-12-16) — 전부 기본창고면 종전 모양 */
        var thead='<thead><tr><th>일자</th><th>품목코드</th><th>구분</th><th style="text-align:right;width:1%;min-width:96px;white-space:nowrap;padding-left:14px">수량</th><th style="text-align:right">단가</th><th style="text-align:right">금액</th><th>매입처</th><th>사업장</th><th>근거구분</th><th>근거번호</th><th>비고</th><th title="출고 줄 = 발주현황표·정산서를 처음 올린 시간 · 뒤의 ↻ = 그 재고 줄이 다시 만들어진 때(정산서 도착·재집계)">등록일시</th><th>등록자</th></tr></thead>';
        var body= rows.length ? stkLedMon(rows, function(l){   /* 달마다 구분별 합계 줄을 끼운다 (2026-11-18 · logi-oh.js) */
            var io=stkLedIo(l), isOut=(l.ioGb==='O'), isRet=_ioRet(l), mv=stkLedMove(l);   /* 창고 이동 = 이동출고·이동입고 (2026-12-16 · logi-oh.js) */
            return '<tr><td>'+_fmtYmd(l.trxDt)+'</td>'
              /* 품목코드 = 재고가 떨어진 '대표코드(주코드)'. 대체출고분은 아래에 하위 행으로 편다. */
              +'<td style="color:#37475a">'+_cesc(l.prodCd||'')+'</td>'
              +'<td style="font-weight:700;white-space:nowrap;color:'+(mv?'#1b4f86':(isRet?'#c0392b':(isOut?'#b06a00':'#137a6c')))+'"'+(isRet?' title="'+_ioTip(l)+'"':'')+'>'+io+(_ledWhOn?stkLedWhTag(l, _stkLedRaw):'')+'</td>'   /* 창고 꼬리표 — 창고가 둘 이상 걸친 품목만 (2026-12-16) */
              +'<td style="text-align:right">'+stkLedQty(l, 1)+'</td>'
              +'<td style="text-align:right">'+_cnum(l.unitPrice)+'</td>'
              +'<td style="text-align:right">'+_cnum(l.amt)+'</td>'
              /* 매입처는 '코드', 사업장은 '이름' — 둘 다 이름으로 두면 같은 값이 두 번 나온다(2026-08-01 지적).
                 코드 칸에는 이름을 hover 로 붙여 둔다. */
              +'<td title="'+_cesc(l.vendorNm||'')+'">'+_cesc(l.vendorCd||'')+'</td>'
              /* 사업장 — 출고(SHIPOUT)만 원장에 사업장이 남는다. 전표(SALE·PURCH)는 사업장 대신
                 거래처로 관리하므로, 비어 있으면 그 거래처명을 대신 보여 준다(빈칸으로 두면 '누락'처럼 보인다). */
              +'<td>'+(l.bizCd ? _bizCell(l.bizCd)
                               : (l.vendorNm ? '<span style="color:#5a6b7a">'+_cesc(l.vendorNm)+'</span>' : ''))+'</td>'
              +'<td>'+stkLedRefGb(l)+'</td>'
              +'<td>'+stkLedRefNo(l)+'</td>'
              +'<td>'+stkLedRmk(l)+stkLedAct(l)+'</td>'
              +'<td style="color:#9aa7b3">'+stkLedReg(l)+'</td>'
              +'<td style="color:#9aa7b3" title="'+_cesc(l.regUser||'')+'">'+stkLedUser(l)+'</td></tr>'   /* 등록자 이름(없으면 아이디) · 말풍선에 아이디 (2026-11-05) */
              /* ★대체출고 하위 행 (2026-08-07 요청) — 대표 줄 아래에 매칭코드마다 한 줄.
                   품목코드·수량·사업장을 대표 줄과 '같은 칸' 에 세워 바로 견줄 수 있게 한다.
                   대체가 없는 날은 서버가 빈 값을 줘 하위 행이 아예 안 생긴다.
                   수량의 합 = 대표 줄 수량. 사업장도 코드별로 갈라 담아 온다. */
              /* ★쪼갤 게 없으면 안 그린다 (2026-08-07 지적) — ①표의 split 규칙과 같다.
                   · 코드를 골라 보는 중(_stkLedExt) 이면 표 전체가 이미 그 코드분이다.
                     줄마다 ↳ 를 또 달면 바로 위 줄과 수량·사업장이 똑같은 줄이 하나씩 더 생긴다.
                     '어느 코드를 보고 있나' 는 머리말 배지에 이미 적혀 있다.
                   · 안 걸렀더라도 그 날이 '대표코드 하나' 뿐이면 마찬가지로 되풀이다.
                     (단, 대표와 다른 코드 하나뿐인 날은 남긴다 — 대표코드 줄만 봐서는
                      실제로 어떤 코드로 나갔는지 알 수 없으니 그건 뜻이 있다.) */
              + ((_ledExpAll && !_stkLedExt) ? _extParse(l.extCds) : []).filter(function(e, i, a){
                  return !(a.length===1 && e.cd===l.prodCd);
                }).map(function(e){
                  return '<tr style="background:#fffaf3">'
                    +'<td></td>'
                    +'<td style="text-align:right;padding-right:14px;color:#b06a00;font-weight:700;white-space:nowrap" title="대체출고 — 재고는 대표코드로 빠지고 실제로는 이 매칭코드로 나갔습니다.">↳ '+_cesc(e.cd)+'</td>'
                    +'<td></td>'
                    +'<td style="text-align:right;color:#b06a00;font-weight:700">'+_cnum(e.qty)+'</td>'
                    +'<td></td><td></td><td></td>'
                    +'<td>'+(e.biz ? _bizCell(e.biz) : '')+'</td>'
                    +'<td></td><td></td><td></td><td></td><td></td></tr>';
                }).join('');
          })
          /* 기간을 좁혀 비었을 때와, 원장 자체가 없을 때를 구분해 안내한다 —
             똑같이 '없습니다' 라고만 하면 기간 탓인 줄 모르고 자료가 없다고 오해한다. */
          : (_stkLedRaw.length
              ? '<tr><td colspan="13" style="text-align:center;color:#9aa7b3;padding:20px">최근 <b>'+_stkLedMon+'개월</b> 안에는 수불 내역이 없습니다. (전체 <b>'+_stkLedRaw.length+'</b>건 — 위 기간 버튼을 넓혀 보세요)</td></tr>'
              : '<tr><td colspan="13" style="text-align:center;color:#9aa7b3;padding:20px">수불 내역이 없습니다. (이 품목은 입고/출고 원장 기록이 없음)</td></tr>');
        hd.innerHTML=head;
        bd.innerHTML='<table class="logi-tb">'+thead+'<tbody>'+stkLedPend(row)+stkLedDel(row)+body+'</tbody></table>';
        _stkLedFit();   // 남은 화면 높이만큼 표를 늘린다(아래 여백 방지)
    }
  }
  /* ①품목별 현재고 — 10행씩 + 자동 스크롤(2026-07-25 요청).
       아래에 ②수불 내역 패널이 붙어 있어 이 표는 10행이면 한 화면에 둘 다 들어온다.
       페이지 버튼(1 2 3 … 20)은 없앴다 — 스크롤이 바닥에 닿으면 다음 10행이 저절로 붙는다(lzMount). */
  /* ── 우리 코드 → 거래처 코드들 (재고현황 '거래처코드' 칸) ─────────────────────────
       재고는 우리 코드 하나로 합산된다. 그러면 "이 수량이 어느 거래처 코드로 들어온 건지" 를 볼 수 없어
       두 표를 우리 코드 기준으로 모아 둔다(2026-08-01 요청).
         · 매칭코드 = 상품코드등록 화면에서 붙인 것 (TBL_EXT_ITEM_MST)
         · 연결     = 업로드 미리보기·품목코드(매핑)에서 이은 것 (TBL_PROD_XREF)
       ★코드 직결(거래처 코드 = 우리 코드)은 여기 안 나온다 — 별칭이 아니라 같은 코드라 보여 줄 것이 없다. */
  var _stkAlias=null;      // { 우리코드 : [{cd, nm, via:'매칭'|'연결'}] }
  /* ★역방향 (2026-08-02 요청) — { 거래처코드 : [{cd:주코드, nm:주코드 품목명, via}] }
       매칭·연결 전에 들어온 출고는 거래처 코드 그대로 재고가 잡혀 있어서, 그 행의 '품목코드'가
       사실은 매칭코드다(예: 1000800225 · 현재고 -18). 그때 "이건 어느 주코드에 붙는 코드인지"를
       같은 칸에 보여 주지 않으면, 조회한 사람이 상품코드등록 화면까지 가서 찾아봐야 한다. */
  var _stkAliasRev=null;
  function stkAliasLoad(cb){
    var ctx='${pageContext.request.contextPath}', m={}, rv={}, left=2;
    function put(prodCd, prodNm, cd, nm, via){
      var k=String(prodCd||'').trim(), c=String(cd||'').trim(); if(!k||!c) return;
      (m[k]=m[k]||[]).push({cd:c, nm:nm||'', via:via});
      (rv[c]=rv[c]||[]).push({cd:k, nm:prodNm||'', via:via});
    }
    function done(){ if(--left===0){ _stkAlias=m; _stkAliasRev=rv; if(cb) cb(); } }
    fetch(ctx+'/prod/extItemList.do', { method:'POST', credentials:'same-origin',
             headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ ((j&&j.data)||[]).forEach(function(o){ put(o.prodCd, o.prodNm, o.extItemCd, o.extItemNm, '매칭'); }); done(); })
      .catch(function(){ done(); });
    fetch(ctx+'/prod/xrefList.do', { method:'POST', credentials:'same-origin',
             headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ ((j&&j.data)||[]).forEach(function(o){ put(o.prodCd, o.prodNm, o.extItemCd, o.extItemNm, '연결'); }); done(); })
      .catch(function(){ done(); });
  }
  /* 주코드를 눌러 그 코드로 바로 다시 조회 — 행 클릭(②수불내역)과 겹치므로 stopPropagation 필수 */
  /* 검색어 유무에 따라 지우개를 켜고 끈다 (2026-08-07) */
  function stkSrchTog(){
    var i=document.getElementById('stkSrch'), b=document.getElementById('stkSrchClr');
    if(i&&b) b.style.display = (i.value||'').trim() ? '' : 'none';
  }
  function stkSrchClear(){
    var i=document.getElementById('stkSrch'); if(i) i.value='';
    stkSrchTog(); stkStatusLoad();
  }
  function stkSrchGo(cd, e){
    if(e){ e.stopPropagation(); }
    var el=document.getElementById('stkSrch'); if(el) el.value=cd||'';
    stkSrchTog();
    stkStatusLoad();
  }
  /* ── 키보드로 목록 넘기기 (2026-08-06 요청) ─────────────────────────
       마우스 휠로만 움직이던 두 표를 키보드로도 다룰 수 있게 한다.
       · ①재고현황 : ↑↓ = 한 줄씩 **선택** 이동(아래 ②수불내역도 따라 바뀐다)
                     PageUp/PageDown/Home/End = 화면 단위 스크롤
       · ②수불내역 : 방향키·Page·Home/End 모두 브라우저 기본 스크롤
       ★div 는 tabindex 가 없으면 키를 못 받는다 — 위 마크업에 tabindex=0 을 넣은 이유.
       ★행을 눌렀을 때 그 표에 초점을 줘야 곧바로 방향키가 먹는다(안 그러면 한 번 더 눌러야 한다). */
  function _stkKeyBind(){
    var w=document.getElementById('stkStatusWrap');
    if(!w || w._keyBound) return;
    w._keyBound=true;

    /* 행을 누르면 그 표에 초점 — 클릭 직후 바로 ↑↓ 로 이어 갈 수 있게 */
    w.addEventListener('click', function(){ try{ w.focus({preventScroll:true}); }catch(e){ w.focus(); } });

    w.addEventListener('keydown', function(e){
      var k=e.key;
      if(k!=='ArrowDown' && k!=='ArrowUp' && k!=='Enter') return;   // Page/Home/End 는 브라우저에 맡긴다
      var rows=w.querySelectorAll('tbody tr[onclick]');
      if(!rows.length) return;
      var cur=-1;
      for(var i=0;i<rows.length;i++){ if(rows[i].classList.contains('stk-on')){ cur=i; break; } }
      if(k==='Enter'){ if(cur>=0) rows[cur].click(); return; }
      e.preventDefault();                       // 표 안에서 움직일 때 페이지가 같이 스크롤되지 않게
      var next = (cur<0) ? 0 : cur + (k==='ArrowDown' ? 1 : -1);
      if(next<0) next=0;
      if(next>rows.length-1){
        /* 마지막 줄에서 더 내리면 — 아직 안 그린 다음 묶음이 있으면 스크롤을 바닥으로 밀어
           lzMount 가 이어 그리게 하고, 이번 키는 흘려보낸다(다음 키부터 새 줄로 간다). */
        w.scrollTop = w.scrollHeight;
        next = rows.length-1;
      }
      var tr=rows[next]; if(!tr) return;
      tr.click();                                // 선택 표시 + ②수불내역 갱신은 기존 경로 그대로
      if(tr.scrollIntoView) tr.scrollIntoView({block:'nearest'});
    });

    /* ②수불내역도 키보드로 — 여기는 선택 개념이 없어 브라우저 기본 스크롤이면 충분하다.
       클릭하면 초점만 준다. */
    var b=document.getElementById('stkLedgerBody');
    if(b && !b._keyBound){ b._keyBound=true;
      b.addEventListener('click', function(){ try{ b.focus({preventScroll:true}); }catch(e){ b.focus(); } });
    }
  }
  /* 이 품목에 매칭코드가 붙어 있나 (2026-08-06 요청 — 상단 [매칭코드 있는 것만] 체크용).
       두 방향을 다 본다 : 이 코드에 매칭코드가 달린 경우(정방향) + 이 코드 자체가
       남의 매칭코드인 경우(역방향, 화면에 '주코드 …' 로 뜨는 행). 화면에서 매칭코드 칸이
       '-' 가 아닌 행 = 여기서 true 인 행이라, 눈에 보이는 것과 결과가 어긋나지 않는다. */
  function _stkHasAlias(prodCd){
    var k=String(prodCd||'').trim();
    if(_stkAlias && (_stkAlias[k]||[]).length) return true;
    if(_stkAliasRev && (_stkAliasRev[k]||[]).length) return true;
    return false;
  }
  /* ── 입·출고 나눠보기 (2026-08-07 요청) ──────────────────────────────
       ② 수불내역과 **같은 자료·같은 기간**을 쓰되 방향으로만 갈라 그린다.
       ★서버를 다시 부르지 않는다 — _stkLedRaw 를 그대로 쓴다(즉시 열림).
       ★'기타(반품·조정)' 칸을 따로 두는 이유 : 원장에는 I·O 말고 R(반품)·A(조정)도 올 수 있다.
         입고·출고 둘로만 나누면 그런 줄이 **조용히 사라져** 합이 안 맞는다. 있을 때만 보여 준다. */
  /* 팝업에서 고른 매칭코드 — 빈 문자열이면 그 품목 전체(2026-08-07 요청) */
  var _splitExt = '';
  function stkSplitExt(cd){ _splitExt = (_splitExt===cd) ? '' : cd; stkSplitOpen(); }   // 같은 줄을 다시 누르면 해제
  function stkSplitExtClear(){ _splitExt=''; stkSplitOpen(); }
  function stkSplitOpen(){
    /* 메시지는 앱 공통 스타일(빨간 아이콘 + 빨간 확인버튼)로 — 2026-08-07 지정.
       순서 안내라 'warning' 이 맞고, 버튼 색은 swAlert 가 공통 스타일로 맞춰 준다. */
    if(!_stkLedRow || !_stkLedRaw.length){ swAlert('위 ① <b>품목별 현재고</b> 표에서 품목을 먼저 고르세요.','error'); return; }
    var cut=_stkLedCut();
    var rows = cut ? _stkLedRaw.filter(function(l){ return String(l.trxDt||'').replace(/-/g,'') >= cut; }) : _stkLedRaw;
    /* 요약표의 ↳ 매칭코드 줄을 누르면 그 코드가 섞인 날짜만 남긴다(2026-08-07 요청).
       입고는 언제나 대표코드라 매칭을 고르면 입고내역은 자연히 비게 된다 — 맞는 동작이다. */
    /* ★위 [선택 품목] 요약표는 '거르기 전' 값으로 둔다 (2026-08-07 지적).
         종전에는 코드를 고르면 요약표의 하위 줄까지 그 코드 하나만 남아,
         다른 코드로 갈아타려면 매번 '전체보기' 로 되돌아가야 했다.
       요약표 = 이 품목의 전체 그림이자 코드를 갈아 끼우는 스위치,
       아래 입고·출고 내역 = 고른 코드분. 이렇게 역할을 갈라 둔다. */
    var rowsAll=rows;
    if(_splitExt){
      /* 그 코드분만 남긴 사본으로 갈아 끼운다 — 수량·사업장·하위 행이 모두 그 코드 기준이 된다.
         입고는 대표코드로만 들어오므로 자연히 0건이 된다(맞는 결과). */
      rows = rows.map(function(l){ return (l.ioGb==='O') ? _extPick(l, _splitExt) : null; }).filter(Boolean);
    }
    var inA=[], outA=[];
    rowsAll.forEach(function(l){ if(l.ioGb==='O') outA.push(l); else if(l.ioGb==='I') inA.push(l); });
    var inR=[], outR=[], etcR=[];
    rows.forEach(function(l){ if(l.ioGb==='O') outR.push(l); else if(l.ioGb==='I') inR.push(l); else etcR.push(l); });

    var r=_stkLedRow;
    document.getElementById('stkSplitTit').innerHTML =
      '<b>'+_cesc(r.prodCd||'')+'</b> <span style="color:#37475a">'+_cesc(r.prodNm||'')+'</span>'
      + ' <span style="color:#9aa7b3;font-size:12.5px">('+(_stkLedMon?('최근 '+_stkLedMon+'개월'):'전체 기간')+')</span>'
      /* 매칭코드로 걸러 보는 중이면 그 사실과 푸는 길을 함께 보여 준다 */
      + (_splitExt ? ' <span style="color:#b06a00;font-weight:800;font-size:12.5px"'
                   + ' title="매칭코드는 출고에만 붙습니다(입고는 대표코드로 들어옴). 그래서 입고는 0건이 되고, 출고 수량도 이 코드 몫만 나옵니다.">'
                   + '· 매칭코드 '+_cesc(_splitExt)+' 출고만 &nbsp;<span style="color:#137a6c">'
                   + _cnum(outR.reduce(function(a,l){ return a+(+l.qty||0); },0))+'</span></span>'
                   + ' <a href="javascript:void(0)" onclick="stkSplitExtClear()" style="font-size:12px;color:#137a6c;font-weight:800;text-decoration:none" title="이 품목 전체로 되돌립니다">✕ 전체보기</a>' : '');
    var sum=function(a){ var q=0,m=0,r=0; a.forEach(function(l){ var x=(+l.qty||0); if(l.ioGb==='I' && x<0) r+=-x; else q+=x; m+=(+l.amt||0); }); return {q:q,m:m,r:r}; };   /* r = 매입 반품(음수 입고) 양수 (2026-11-13) */
    /* 오른쪽 위 요약도 '거르기 전' 값이다 — 아래 요약표와 같은 뜻이어야 한다.
       코드를 골랐을 때 여기만 걸러진 값이면 입고 0 · 차 -55 처럼 읽혀 장부가 깨진 듯 보인다.
       고른 코드분은 아래 '출고내역' 머리에 따로 적힌다(2026-08-07). */
    var si=sum(inA), so=sum(outA);
    document.getElementById('stkSplitSum').innerHTML =
        '입고 <b style="color:#137a6c">'+_cnum(si.q)+'</b>'
      + (si.r ? ' · 반품 <b style="color:#c0392b">'+_cnum(si.r)+'</b>' : '')
      + ' · 출고 <b style="color:#b06a00">'+_cnum(so.q)+'</b>'
      + ' · 차 <b style="color:'+((si.q-si.r-so.q)<0?'#c0392b':'#137a6c')+'">'+_cnum(si.q-si.r-so.q)+'</b>'
      + ' <span style="color:#9aa7b3">|</span> 현재고 <b>'+_cnum(r.curQty)+'</b>';

    /* 상단도 그리드로 (2026-08-07 확정) — 그리드 3개 : 선택품목 / 입고 / 출고 */
    document.getElementById('stkSplitBody').innerHTML =
        _stkSplitTop(r, si, so) + stkSplitPend(r)   /* 승인 대기 묶음(있을 때만 · logi-oh.js) */
      /* ★표별 높이를 따로 준다 (2026-08-07 요청) — 입고는 보통 몇 줄이고
         출고는 수십~수백 줄이라, 둘을 같은 높이로 두면 출고만 답답해진다. */
      /* ★입고는 대개 몇 줄이라 '줄 수만큼'만 차지하게 하고(최대 18vh),
         남는 자리를 출고에 몰아준다(2026-08-07 '출고 좀 더 많이'). */
      + _stkSplitTb('⬇️ 입고내역', inR,  '#137a6c', true,  '18vh')
      /* 한 줄 ≈ 31px — 두 줄만큼 줄인다(2026-08-07 요청). 다시 늘리려면 62px 를 빼면 된다. */
      + _stkSplitTb('⬆️ 출고내역', outR, '#b06a00', false, 'calc(58vh - 62px)')
      + (etcR.length ? _stkSplitTb('◇ 기타(반품·조정)', etcR, '#5a6b7a', true, '16vh') : '');
    document.getElementById('stkSplitPop').classList.add('on'); stkSplitGrips();   /* 표마다 높이 막대(logi-oh.js) */
  }
  function stkSplitClose(){ document.getElementById('stkSplitPop').classList.remove('on'); }

  /* 상단 — 고른 품목 한 줄을 ①재고현황과 같은 칸으로 보여 준다.
     ★입고·출고 칸은 '이 창에서 보고 있는 기간' 합계다(아래 두 표의 합과 같다).
       현재고·이동평균단가·재고금액은 기간과 무관한 전체 기준이라 칸 바탕을 달리 둔다 —
       섞여 있으면 "기간을 줄였는데 현재고가 왜 그대로지?" 가 된다. */
  function _stkSplitTop(r, si, so){
    var neg=(+r.curQty||0)<0;
    return '<div style="display:flex;align-items:baseline;gap:10px;margin:2px 0 5px">'
         +   '<b style="font-size:16.5px;color:#1f2a37">◆ 선택 품목</b>'
         +   '<span style="color:#9aa7b3;font-size:12.5px">입고·출고 = 이 창에서 보는 기간 합계 · 현재고부터는 전체 기준</span></div>'
         + '<div style="border:1px solid var(--logi-border);border-radius:8px;overflow:auto">'
         + '<table class="logi-tb sp-top"><thead><tr>'
         /* 매칭코드 열을 없애고 품목코드 밑에 붙인다 (2026-08-07 요청) —
            ①표·②수불 내역과 같은 모양으로 통일. 세 표가 제각각이면 같은 값인데도 다르게 읽힌다. */
         +   '<th>품목코드</th><th>품목명</th>'
         +   '<th style="text-align:right">입고</th><th style="text-align:right;color:#c0392b" title="매입 반품(음수 수량 입고) — 이 창에서 보는 기간 합계">반품</th><th style="text-align:right">출고</th>'
         +   '<th style="text-align:right">현재고</th><th style="text-align:right">이동평균단가</th>'
         +   '<th style="text-align:right">재고금액</th>'
         + '</tr></thead><tbody><tr>'
         +   '<td>'+_cesc(r.prodCd||'')+'</td><td class="txt-l">'+_cesc(r.prodNm||'')+'</td>'
         +   '<td style="text-align:right;color:#137a6c;font-weight:700">'+_cnum(si.q)+'</td>'
         +   '<td style="text-align:right;color:#c0392b;font-weight:700">'+(si.r?_cnum(si.r):'')+'</td>'   /* 반품 (2026-11-13) */
         +   '<td style="text-align:right;color:#b06a00;font-weight:700">'+_cnum(so.q)+'</td>'
         +   '<td style="text-align:right;font-weight:800;background:#f7fafc;color:'+(neg?'#c0392b':'#137a6c')+'">'+_cnum(r.curQty)+'</td>'
         +   '<td style="text-align:right;background:#f7fafc">'+_cnum(r.avgInPrice)+'</td>'
         +   '<td style="text-align:right;background:#f7fafc">'+_cnum(r.stockAmt)+'</td>'
         + '</tr>'
         /* 매칭코드 하위 행 — 7열, 품목코드=0번 칸, 출고=3번 칸.
            ★코드를 골라도 줄은 다 남긴다 — 고른 줄에만 표시를 넣는다(2026-08-07 지적).
              줄이 하나만 남으면 다른 코드로 갈아타는 길이 막혀 '전체보기' 를 거쳐야 했다.
              위 출고 칸도 거르기 전 값이라 하위 합과 그대로 맞는다. */
         + stkAliasRows(r.prodCd, r.extQtys, 8, 0, 4,   /* 반품 열이 끼어 7→8열, 출고 3→4 (2026-11-13) */
                        function(cd){ return "stkSplitExt('"+cd+"')"; }, _splitExt)
         + '</tbody></table></div>';
  }

  /* 한 방향짜리 표 하나. 입고는 매입처·단가가 뜻이 있고, 출고는 사업장이 뜻이 있어
     칸 구성을 조금 다르게 둔다(빈 칸을 늘어놓으면 읽기만 나빠진다). */
  function _stkSplitTb(title, rows, color, isIn, maxH){
    var q=0,m=0; rows.forEach(function(l){ q+=(+l.qty||0); m+=(+l.amt||0); });
    /* 글자 확대 (2026-08-07 요청) — 이 줄이 각 표의 '결론'이라
       본문보다 크게 두어야 훑을 때 눈에 먼저 들어온다. */
    var head = '<div style="display:flex;align-items:baseline;gap:10px;margin:12px 0 6px">'
             +   '<b style="font-size:16.5px;color:'+color+'">'+title+'</b>'
             +   '<span style="color:#37475a;font-size:14px;font-weight:600">수량 <b>'+_cnum(q)+'</b>'
             +   ' · 금액 <b>'+_cnum(m)+'</b>'
             +   ' · <b>'+rows.length+'</b>건</span></div>';
    if(!rows.length) return head + '<div style="padding:14px;text-align:center;color:#9aa7b3;border:1px solid var(--logi-border);border-radius:8px">내역이 없습니다.</div>';
    /* 품목코드·품목명 추가 (2026-08-07 요청) — 한 품목짜리 창이라 값은 다 같지만,
         표를 긁거나 내려받았을 때 무슨 품목인지 알 수 있어야 한다.
       ★원장에 품목명이 비어 있는 줄이 있어(서버가 prodNm 을 안 채운다)
         고른 품목의 이름(_stkLedRow.prodNm)을 대신 쓴다. */
    /* 맨 앞 순번 (2026-08-07 요청) — "몇 번째 줄까지 봤는지" 를 잡기 위해.
       저장 자료가 아니라 보이는 순서만 매긴다(기간을 바꾸면 다시 1부터). */
    var th = isIn
      ? '<thead><tr><th style="width:44px">No</th><th>일자</th><th>품목코드</th><th>품목명</th><th style="text-align:right">수량</th><th style="text-align:right">단가</th><th style="text-align:right">금액</th><th>매입처</th><th>근거구분</th><th>근거번호</th><th>비고</th><th title="등록한 사람 — 출고 줄은 발주현황표·정산서를 처음 올린 사람, 뒤의 ↻ = 그 재고 줄을 다시 만든 사람">등록자</th></tr></thead>'
      : '<thead><tr><th style="width:44px">No</th><th>일자</th><th>품목코드</th><th>품목명</th><th style="text-align:right">수량</th><th style="text-align:right">단가</th><th style="text-align:right">금액</th><th>사업장</th><th>근거구분</th><th>근거번호</th><th>비고</th><th title="등록한 사람 — 출고 줄은 발주현황표·정산서를 처음 올린 사람, 뒤의 ↻ = 그 재고 줄을 다시 만든 사람">등록자</th></tr></thead>';
    /* 매칭코드를 골라 보는 중이면 품명도 그 코드의 거래처 품명으로 — 코드는 매칭인데
       품명만 대표 것이면 짝이 안 맞는다(2026-08-07). 등록된 품명이 없으면 대표 품명 그대로. */
    var _nm = (_splitExt && _stkLedRow ? _extNmOf(_stkLedRow.prodCd, _splitExt) : '')
              || (_stkLedRow && _stkLedRow.prodNm) || '';
    /* 대체출고 하위 행 — 수불 내역과 같은 규격(2026-08-07 요청).
       이 표는 열이 12개(2026-11-22 맨 뒤 등록자 칸)라 앞 4칸(No·일자·품목코드·품목명) 뒤에 수량, 그 다음이 사업장이다. */
    var _sub = function(l){
      /* 안 갈린 날은 하위 줄을 안 그린다 — 위 ②수불 내역과 같은 규칙(2026-08-07).
         코드를 골라 보는 중이면 목록 전체가 그 코드분이라 ↳ 줄은 전부 되풀이다. */
      return (_splitExt ? [] : _extParse(l.extCds)).filter(function(e, i, a){
        return !(a.length===1 && e.cd===l.prodCd);
      }).map(function(e){
        return '<tr style="background:#fffaf3">'
          +'<td></td><td></td>'
          +'<td style="text-align:right;padding-right:14px;color:#b06a00;font-weight:700;white-space:nowrap" title="대체출고 — 재고는 대표코드로 빠지고 실제로는 이 매칭코드로 나갔습니다.">↳ '+_cesc(e.cd)+'</td>'
          /* 품명 — 그 매칭코드의 거래처 품명(2026-08-07 요청). 비어 있으면 그냥 빈 칸으로 둔다. */
          +'<td class="txt-l" style="color:#8a5200" title="거래처 품명">'+_cesc(_extNmOf(l.prodCd, e.cd))+'</td>'
          +'<td style="text-align:right;color:#b06a00;font-weight:700">'+_cnum(e.qty)+'</td>'
          +'<td></td><td></td>'
          +'<td>'+(e.biz ? _bizCell(e.biz) : '')+'</td>'
          +'<td></td><td></td><td></td><td></td></tr>';
      }).join('');
    };
    var body = rows.map(function(l, _i){
      var no='<td style="text-align:center;color:#8a97a4;font-weight:700;background:#fbfcfd">'+(_i+1)+'</td>';
      return isIn
        ? '<tr>'+no+'<td>'+_fmtYmd(l.trxDt)+'</td>'
          +'<td>'+_cesc(l.prodCd||'')+'</td>'
          +'<td class="txt-l">'+_cesc(l.prodNm||_nm)+'</td>'
          +(_ioRet(l) ? '<td style="text-align:right;font-weight:700;color:#c0392b" title="'+_ioTip(l)+'"><span style="font-size:11px;background:#fdecea;border:1px solid #f5b7b1;border-radius:4px;padding:0 4px;margin-right:4px">반품</span>'+_cnum(l.qty)+'</td>'
                      : '<td style="text-align:right;font-weight:700;color:#137a6c">'+stkLedQty(l)+'</td>')   /* 조정 줄은 「전 → 후 (증감)」(2026-11-22) · 반품(음수 입고)은 붉게 + 「반품」 표 (2026-11-13) */
          +'<td style="text-align:right">'+_cnum(l.unitPrice)+'</td><td style="text-align:right">'+_cnum(l.amt)+'</td>'
          +'<td title="'+_cesc(l.vendorNm||'')+'">'+_cesc(l.vendorCd||'')+(l.vendorNm?(' <span style="color:#5a6b7a">'+_cesc(l.vendorNm)+'</span>'):'')+'</td>'
          +'<td>'+stkLedRefGb(l)+'</td><td>'+stkLedRefNo(l)+'</td><td>'+stkLedRmk(l)+'</td><td style="color:#9aa7b3;white-space:nowrap" title="'+_cesc(l.regUser||'')+'">'+stkLedUser(l)+'</td></tr>'+_sub(l)
        : '<tr>'+no+'<td>'+_fmtYmd(l.trxDt)+'</td>'
          +'<td>'+_cesc(l.prodCd||'')+'</td>'
          +'<td class="txt-l">'+_cesc(l.prodNm||_nm)+'</td>'
          +(_ioRet(l) ? '<td style="text-align:right;font-weight:700;color:#c0392b" title="'+_ioTip(l)+'"><span style="font-size:11px;background:#fdecea;border:1px solid #f5b7b1;border-radius:4px;padding:0 4px;margin-right:4px">반품</span>'+_cnum(l.qty)+'</td>'
                      : '<td style="text-align:right;font-weight:700;color:#b06a00">'+stkLedQty(l)+'</td>')   /* 「수정재고에 포함」 표(2026-11-22) */
          /* ★출고의 단가·금액은 대부분 0 이다 (2026-08-07 요청으로 칸을 넣음) —
             출고(SHIPOUT) 자동연동 줄은 수량만 남기고 금액은 정산서·판매전표 쪽에서 잡히기 때문.
             0 을 그대로 보이면 '빠졌나?' 가 되므로 흐리게 둔다. */
          +'<td style="text-align:right'+((+l.unitPrice||0)?'':';color:#c8ced4')+'">'+_cnum(l.unitPrice)+'</td>'
          +'<td style="text-align:right'+((+l.amt||0)?'':';color:#c8ced4')+'">'+_cnum(l.amt)+'</td>'
          +'<td>'+(l.bizCd ? _bizCell(l.bizCd) : (l.vendorNm ? '<span style="color:#5a6b7a">'+_cesc(l.vendorNm)+'</span>' : ''))+'</td>'
          +'<td>'+stkLedRefGb(l)+'</td><td>'+stkLedRefNo(l)+'</td><td>'+stkLedRmk(l)+'</td><td style="color:#9aa7b3;white-space:nowrap" title="'+_cesc(l.regUser||'')+'">'+stkLedUser(l)+'</td></tr>'+_sub(l);
    }).join('');
    /* 표가 길어도 창이 무한정 늘어나지 않게 각 표에 높이 상한을 둔다 */
    return head + '<div style="max-height:'+(maxH||'34vh')+';overflow:auto;border:1px solid var(--logi-border);border-radius:8px">'
                + '<table class="logi-tb '+(isIn?'sp-in':'sp-out')+'">'+th+'<tbody>'+body+'</tbody></table></div>';
  }
  /* ①표 품목코드 칸 아래에 붙일 매칭코드 — 한 줄에 하나씩 (2026-08-07 요청).
       종전에는 '매칭코드' 열을 따로 뒀는데, ②수불 내역이 이미 품목코드 밑에 ↳ 로
       보여주고 있어 두 표의 모양이 달랐다. 열을 없애고 아래 규칙으로 통일한다.
     · 이 행에 붙은 매칭코드가 있으면  ↳ 코드
     · 반대로 이 행의 코드가 남의 매칭코드이면  🔖 주코드 xxxx
     · 아무것도 없으면 빈 값 — '없음' 을 줄마다 찍으면 표가 시끄럽다.
     자세한 내용(거래처 품명·출처)은 종전처럼 hover 툴팁에 담는다. */
  /* 매칭코드를 '하위 행' 으로 편다 — ②수불 내역과 같은 모양(2026-08-07 요청).
       칸 안에 (수량) 을 괄호로 붙이면 대표 줄의 숫자와 세로로 안 맞아 견주기 어렵다.
       행을 따로 세우면 출고 칸이 정확히 대표 줄 출고 아래에 선다.
     · nCol = 그 표의 전체 열 수, iCd/iOut = 품목코드·출고 칸의 자리(0부터).
       ①표(9열: 코드·품명·입고·출고·현재고·단가·금액·최근입고·최근출고)와
       팝업 요약표(7열: 코드·품명·입고·출고·현재고·단가·금액)가 자리가 달라 인자로 받는다.
     · ★입고 칸은 비워 둔다 — 매입은 언제나 '대표코드로' 들어오기 때문이다(2026-08-07 확인).
       매칭코드는 거래처가 주문서에 쓰는 코드라 출고에만 나타난다. 그래서 하위 행에는
       출고수량만 붙고 입고·현재고·단가·금액은 대표 줄의 합산 하나만 있는 게 맞다.
       출고수량은 서버가 '코드:수량|코드:수량' 으로 준다. */
  /* selCd = 지금 골라 놓은 매칭코드(없으면 빈 값). 그 줄만 배경·왼쪽 띠로 표시한다.
     ①표는 _stkLedExt, 팝업은 _splitExt 를 넘긴다 — 어느 줄을 보고 있는지 표에서 바로 알게. */
  /* withSrch : ↳ 코드 옆에 돋보기를 붙일지 (2026-08-07 요청).
       ①표에서만 켜다 — [입·출고 나누어보기] 창은 이미 한 품목만 보는 자리라 검색할 일이 없다. */
  function stkAliasRows(prodCd, extQtys, nCol, iCd, iOut, mkClick, selCd, withSrch){
    /* 돋보기 한 개 — 줄 클릭(②를 그 코드로 거르기)과 섞이지 않게
       stopPropagation 은 stkSrchGo 안에서 한다. 간격을 넓게 두어 잘못 누르는 일을 줄인다. */
    var _sIcon=function(cd){
      if(!withSrch) return '';
      var a=String(cd).replace(/'/g,'');
      return ' <a href="javascript:void(0)" onclick="stkSrchGo(\''+a+'\', event)"'
           + ' title="이 코드로 ① 목록을 다시 조회합니다"'
           + ' style="margin-left:10px;padding:0 4px;color:#137a6c;text-decoration:none;font-size:12.5px">🔍</a>';
    };
    if(!_stkAlias) return '';
    var key=String(prodCd||'').trim();
    var qm={};
    String(extQtys||'').split('|').forEach(function(s){
      var t=s.split(':'); if(t.length===2 && t[0]) qm[t[0]]=t[1];
    });
    /* ★두 줄은 뜻이 반대라 배경까지 갈라 둔다 (2026-08-07 요청)
         ↳ 매칭코드  = 이 품목(대표)에 딸린 거래처 코드      → 주황 계열
         🔖 주코드   = 반대로 이 품목이 남의 매칭코드일 때   → 파랑 계열
       색이 같으면 "내 아래 딸린 것" 과 "나를 거느린 것" 이 뒤집혀 읽힌다. */
    /* 하위 행도 '눌러서 고를 수 있게' 한다 (2026-08-07 요청) —
         매칭코드 줄을 누르면 아래 ②수불 내역이 그 코드분만 걸러서 나온다.
         품목(prodSeq)은 대표와 같고, extCd 만 넘겨 화면에서 거른다.
       ※ 경계선은 넣었다가 도로 뺐다(같은 날) — 배경색만으로도 묶음이 읽힌다. */
    var mk=function(cells, bg, onclick, on){
      /* 고른 줄은 ②수불 내역의 선택행(.stk-on)과 같은 초록으로 맞춘다 —
         위아래가 다른 색이면 같은 걸 골랐는데도 딴 줄처럼 보인다(2026-08-07). */
      var h='<tr style="background:'+(on?'#cfeae3':(bg||'#fffaf3'))+(onclick?';cursor:pointer':'')+'"'
          + (onclick?(' onclick="'+onclick+'" title="'+(on?'다시 누르면 전체로 되돌립니다':'이 매칭코드로 나간 내역만 아래에 봅니다')+'"'):'')+'>';
      for(var i=0;i<nCol;i++){
        var c=(cells[i]!=null ? cells[i] : '<td></td>');
        /* 첫 칸에 왼쪽 띠 — 어느 줄이 골라져 있는지 한눈에.
           이미 style 이 있으면 그 앞에 끼워 넣고, 없으면 새로 단다(속성이 두 번 붙으면 뒤엣것이 죽는다). */
        if(on && i===0){
          c = /<td[^>]*\sstyle="/.test(c)
                ? c.replace(/(<td[^>]*\sstyle=")/, '$1box-shadow:inset 4px 0 0 #137a6c;')
                : c.replace(/^<td/, '<td style="box-shadow:inset 4px 0 0 #137a6c"');
        }
        h += c;
      }
      return h+'</tr>';
    };
    /* ★하위 행은 '등록된 매칭코드' 가 아니라 '실제로 출고된 코드' 로 그린다 (2026-08-07 수정)
         종전에는 _stkAlias(등록표)만 돌아서, 대표코드 자신으로 나간 분이 빠졌다.
         실측 1000778869 : 출고 172 = 매칭 1000772461(161) + 대표 1000778869(11)
         인데 161 만 보여 11 이 사라진 것처럼 됐다(사용자 지적).
       → 서버가 준 출고분(qm)을 기준으로 돌면 하위 합이 언제나 대표 줄 출고와 맞는다.
         등록만 되고 아직 출고가 없는 매칭코드는 뒤에 수량 없이 덧붙인다. */
    var nmOf={}; (_stkAlias[key]||[]).forEach(function(o){ nmOf[o.cd]=o.nm||''; });
    var ship=Object.keys(qm).sort(function(a,b){ return (+qm[b]||0)-(+qm[a]||0); });
    var restAlias=(_stkAlias[key]||[]).filter(function(o){ return qm[o.cd]==null; });
    /* ★하위 행은 '출고가 실제로 갈렸을 때' 만 편다 (2026-08-07 요청)
         하위 행의 존재 이유는 "대표코드 출고가 어떤 코드로 나갔는지" 를 쪼개 보여주는 것뿐이다.
         · 출고가 없는 줄(입고만 있는 품목) — 입고는 언제나 대표코드로 들어오므로 쪼갤 게 없다.
           그런데도 🔖 주코드 줄이 떠서 "입고인데 매칭이 보인다" 가 됐다(사용자 지적).
         · 출고가 대표코드 하나뿐인 줄 — '↳ 1000455368 (대표) 14' 처럼 바로 위 줄과
           같은 코드·같은 수량을 되풀이할 뿐이라 군더더기다.
       두 경우 모두 아무것도 그리지 않는다. */
    var split = ship.length > 1 || (ship.length === 1 && ship[0] !== key);
    if(!split) return '';
    if(ship.length || restAlias.length){
      var rows=[];
      var out=ship.map(function(cd){
        var self=(cd===key);       // 대표코드 자신으로 나간 분
        var nm=self?'':(nmOf[cd]||'');
        var tip=(self ? '대표코드로 바로 나간 출고입니다(매칭코드 없이 주문된 건).'
                      : (cd+(nm?(' · '+nm):'')+'\n이 코드로 나간 출고 '+qm[cd])).replace(/"/g,'&quot;').replace(/\n/g,'&#10;');
        var c={};
        c[iCd]='<td style="'+stkSubAl(withSrch)+' color:'+(self?'#5a6b7a':'#b06a00')+';font-weight:700;white-space:nowrap" title="'+tip+'">'
             + stkBdg(self)+'↳ '+_cesc(cd)+_sIcon(cd)+'</td>';
        /* '(대표)' 는 코드 뒤가 아니라 품명 칸 앞에 붙인다 (2026-08-07 요청) —
           코드 옆에 두면 그 줄만 길어져 다른 매칭코드 줄과 세로로 안 맞는다.
           코드는 코드끼리 같은 자리에 서야 견주기 쉽다. */
        c[iCd+1]='<td class="txt-l" style="color:#8a5200" title="'+(self?'대표코드로 바로 나간 출고':'거래처 품명')+'">'
               + (self?'<span style="color:#5a6b7a;font-weight:700">(대표코드 직접출고)</span>':_cesc(nm))+'</td>';
        c[iOut]='<td style="text-align:right;color:'+(self?'#5a6b7a':'#b06a00')+';font-weight:700">'+_cnum(qm[cd])+'</td>';
        return { c:c, bg:(self?"#f6f8fa":"#fff6ea"), cd:cd };
      });
      // 등록은 됐는데 아직 그 코드로 나간 적이 없는 매칭코드
      out=out.concat(restAlias.map(function(o){
        var tip=(o.cd+(o.nm?(' · '+o.nm):'')+' ('+o.via+')\n아직 이 코드로 나간 출고가 없습니다.').replace(/"/g,'&quot;').replace(/\n/g,'&#10;');
        var c={};
        c[iCd]='<td style="'+stkSubAl(withSrch)+' color:#b06a00;font-weight:700;white-space:nowrap;opacity:.65" title="'+tip+'">'+stkBdg(0)+'↳ '+_cesc(o.cd)+_sIcon(o.cd)+'</td>';
        if(o.nm) c[iCd+1]='<td class="txt-l" style="color:#8a5200;opacity:.65" title="거래처 품명">'+_cesc(o.nm)+'</td>';
        return { c:c, bg:'#fff6ea', cd:o.cd };
      }));
      return out.map(function(o){
        /* onclick 은 부르는 쪽이 정한다 — ①표는 안 걸고(접기/펼치기로 정리),
           [입·출고 나누어보기] 팝업은 그 코드만 보도록 건다(2026-08-07 요청). */
        return mk(o.c, o.bg, mkClick ? mkClick(o.cd) : null, !!selCd && o.cd===selCd);
      }).join('');
    }
    var rl=(_stkAliasRev&&_stkAliasRev[key])||[];
    if(rl.length){
      return rl.map(function(o){
        var tip=('이 코드는 '+o.cd+(o.nm?(' · '+o.nm):'')+' 의 매칭코드로 등록되어 있습니다.').replace(/"/g,'&quot;');
        var c={};
        c[iCd]='<td style="text-align:right;padding-right:14px; color:#274b8f;font-weight:800;white-space:nowrap" title="'+tip+'">🔖 주코드 '+_cesc(o.cd)+'</td>';
        if(o.nm) c[iCd+1]='<td class="txt-l" style="color:#274b8f">'+_cesc(o.nm)+'</td>';
        return { c:c, bg:'#eef3fb' };
      }).map(function(o){ return mk(o.c, o.bg, null); }).join('');
    }
    return '';
  }
  function stkAliasCell(prodCd){
    var BSQ="\\'";   // onclick 안 따옴표 이스케이프용(역슬래시+홈따옴표)
    if(!_stkAlias) return '<span style="color:#8a97a4">…</span>';   // 아직 매칭표를 못 읽음
    var key=String(prodCd||'').trim();
    var l=_stkAlias[key]||[];
    if(l.length){
      // 두 개까지만 칸에 쓰고 나머지는 +N — 툴팁에는 전부(코드 · 거래처 품명 · 출처)
      var tip=l.map(function(o){ return o.cd+(o.nm?(' · '+o.nm):'')+' ('+o.via+')'; }).join('&#10;');
      /* 매칭코드마다 돋보기를 붙인다 — 그 코드로 목록을 다시 조회한다(2026-08-06 요청).
           ★코드 글자 자체는 링크가 아니다 — 칸이 넓어 행을 고르려다 눈릀 검색되는 일을 막기 위해,
             주코드 칸과 같은 규칙으로 '돋보기만' 누르게 했다. */
      /* ★돋보기(이 코드로 재조회)를 뻐다 (2026-08-07, 두 번째 지적) —
           글자 바로 옆이라 행을 고르려고 누를 때 번번이 걸려,
           검색어 칸에 코드가 박히고 목록이 한 줄로 줄어들었다.
           코드로 찾을 때는 왼쪽 [검색어] 칸에 직접 넣으면 된다(바로 위에 있다).
         되살리려면 아래 map 에서 stkSrchGo 링크를 다시 붙이면 된다(함수는 남겨 둔다). */
      var show=l.slice(0,2).map(function(o){ return _cesc(o.cd); }).join(', ');
      return '<span title="'+tip.replace(/"/g,'&quot;')+'" style="cursor:help">'+show
        + (l.length>2 ? (' <b style="color:#274b8f">+'+(l.length-2)+'</b>') : '') + '</span>';
    }
    /* 매칭코드가 아예 없는 행 — 이 행의 품목코드 자체가 남의 '매칭코드'인지 되짚어 본다(역방향).
       ★같은 코드가 여러 주코드에 붙어 있을 수 있어 첫 건만 칸에 쓰고 나머지는 +N(툴팁에 전부). */
    var rl=(_stkAliasRev&&_stkAliasRev[key])||[];
    if(rl.length){
      var tipR='이 코드는 아래 주코드의 매칭코드로 등록되어 있습니다.&#10;'
             + rl.map(function(o){ return '　' + o.cd + (o.nm?(' · '+o.nm):'') + ' ('+o.via+')'; }).join('&#10;');
      var one=rl[0];
      var arg=_cesc(one.cd).replace(/'/g,"\\'").replace(/"/g,'&quot;');
      /* ★글자는 '표시'일 뿐 — 누르면 다른 칸과 똑같이 그 행이 선택된다(②수불내역 표시). (2026-08-06 지적)
           종전에는 '주코드 9900112233' 글자 전체가 재조회 링크였다. 칸이 넓어서 행을 고르려고
           누를 때 번번이 걸려, 검색어 칸에 코드가 박히고 목록이 통째로 바뀌어
           '내가 검색한 적 없는데 검색된' 상태가 됐다. 재조회는 뒤의 돋보기 아이콘만 한다. */
      return '<span title="'+tipR.replace(/"/g,'&quot;')+'"'
        +    ' style="color:#274b8f;font-weight:800">🔖 주코드 '+_cesc(one.cd)+'</span>'
        + (rl.length>1 ? (' <b style="color:#274b8f">+'+(rl.length-1)+'</b>') : '');
    }
    /* 매칭코드가 없는 품목 — 종전 색(#c8ced4)이 너무 옅어 '칸이 비었다' 로 보였다(2026-08-07 지적) */
    return '<span style="color:#8a97a4" title="이 품목에 등록된 매칭코드가 없습니다.">없음</span>';
  }

  /* 바깥을 누르거나 Esc 로도 닫히게 — 닫기 버튼만 두면 창에 갇힌 느낌이 든다 */
  (function(){
    document.addEventListener('click', function(e){
      var p=document.getElementById('stkSplitPop');
      if(p && p.classList.contains('on') && e.target===p) stkSplitClose();
    });
    document.addEventListener('keydown', function(e){
      if(e.key!=='Escape') return;
      var p=document.getElementById('stkSplitPop');
      if(p && p.classList.contains('on')) stkSplitClose();
    });
  })();
  /* ── 적정재고 미달 (2026-09-16 P1-c 후반, 프로그램 목적 ①의 반대쪽 「떨어졌는데 발주를 안 하는」) ──
       가용 = 현재고 + 입고예정. 미달 = 적정 > 0 이고 가용이 적정에 못 미침. 부족 = 적정 − 가용.
       ★입고예정을 더하는 까닭 : 이미 발주해 둔 것을 또 「부족」이라 하면 그게 곧 중복 발주다(발주서 [⚠ 추천 발주]와 같은 셈). */
  function stkShortSumTxt(){
    var nShort=0, nNoSafe=0;
    _stkRows.forEach(function(r){ if(stkShortOf(r)) nShort++; if(!(Math.round(Number(r.safeStock)||0)>0)) nNoSafe++; });
    var t='';
    if(nShort) t+=' · <b style="color:#c0392b">⚠ 적정재고 미달 '+nShort.toLocaleString()+'품목</b>';
    if(_stkShortAll && _stkShortAll.length){
      var seen={}; _stkRows.forEach(function(r){ seen[String(r.prodCd)]=1; });
      var off=_stkShortAll.filter(function(x){ return !seen[String(x.prodCd)]; }).length;
      if(off) t+=' <span style="color:#b06a00">(원장에 기록이 없어 이 표에 안 나오는 미달 '+off.toLocaleString()+'품목은 발주서 관리 ▸ [⚠ 추천 발주] 에서)</span>';
    }
    if(nNoSafe) t+=' <span style="color:#9aa7b3">· 적정 미설정 '+nNoSafe.toLocaleString()+'품목</span>';
    return t;
  }
  function stkShortOf(r){
    var safe=Math.round(Number(r.safeStock)||0); if(safe<=0) return null;
    var avail=Math.round((Number(r.curQty)||0)+(Number(r.poRemainQty)||0));
    return avail<safe ? { safe:safe, avail:avail, short:safe-avail } : null;
  }
  /* 원장에 기록이 없는 미달 품목 — 이 표는 원장 GROUP BY 라 아예 안 나온다. 몇 개인지만 요약줄에 알린다(담기는 발주서에서). */
  var _stkShortAll=null;
  function stkShortLoad(){
    if(_stkShortAll) return;
    fetch('${pageContext.request.contextPath}/prod/safeStockShort.do',{method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:''})
      .then(function(r){ return r.json(); })
      .then(function(j){ _stkShortAll=(j&&j.data)||[]; stkStatusRender(); })
      .catch(function(){ _stkShortAll=[]; });
  }
  function stkStatusRender(){
    _stkKeyBind();   // 표를 그릴 때마다 확인(내부에서 한 번만 건다)
    var wrap=document.getElementById('stkStatusWrap'), sum=document.getElementById('stkStatusSum'), pg=document.getElementById('stkStatusPager');
    /* '거래처코드' 칸 = 이 재고가 어떤 거래처 코드들로 합쳐진 것인지 (2026-08-01 요청).
       재고는 언제나 우리 코드 하나로 합산되는데, 그러면 "이 수량이 어느 코드로 들어온 건지" 를 볼 수가 없다.
       매칭코드(TBL_EXT_ITEM_MST)와 연결(TBL_PROD_XREF)을 우리 코드 기준으로 모아 보여 준다. */
    /* ★칸 이름은 '매칭코드' — '거래처코드' 라고 하면 아래 수불내역의 매입처(00272 같은 거래처 코드)와 헷갈린다(2026-08-01 지적) */
    /* ★칸 폭 160px — '🔖 주코드 9904013265' 가 한 줄에 들어가야 한다(2026-08-02) */
    var thead='<thead><tr><th>품목코드</th><th>품목명</th><th style="text-align:right">입고</th><th style="text-align:right;color:#c0392b" title="매입 반품 — 매입등록에서 음수 수량으로 넣은 것(매입처로 되돌려 보낸 수량). 입고 열에는 안 들어가고 여기 따로. 현재고 = 입고 − 반품 − 출고 (2026-11-13)">반품</th><th style="text-align:right">출고</th><th style="text-align:right">현재고</th><th style="text-align:right" title="발주했는데 아직 안 들어온 수량(마감 안 된 발주 줄의 잔량 합) — 곧 들어올 예정. 발주서 관리 [매입전환]으로 들어온 만큼 줄어든다 (2026-09-16)">입고예정</th><th style="text-align:right" title="상품마스터의 적정재고. 「현재고 + 입고예정」이 여기에 못 미치면 현재고 칸이 빨강 — 발주서 관리 [⚠ 추천 발주] 에서 한 번에 담을 수 있습니다 (2026-09-16)">적정</th><th style="text-align:right;background:#e3eefb" title="본사 창고(창고 관리에서 본사로 표시) 재고 — 위 창고 칸과 상관없이 본사 몫 (2026-12-17)">본사재고</th><th style="text-align:right;background:#e3eefb" title="본사 적정재고 — 창고별재고관리 ▸ 창고별 재고현황에서 넣습니다 (2026-12-17)">본사적정</th><th style="text-align:right">이동평균단가</th><th style="text-align:right">재고금액</th><th>최근입고</th><th>최근출고</th></tr></thead>';
    /* [매칭코드 있는 것만] 체크 (2026-08-06 요청) — 합계·건수도 걸러 낸 것만 센다.
       ★매칭코드 자료(_stkAlias)는 목록보다 늦게 도착한다. 아직 없으면 거르지 않는다 —
         안 그러면 화면이 잠깐 텅 비어 '자료가 없다'로 오해하게 된다. */
    var _onlyA = (function(){ var c=document.getElementById('stkOnlyAlias'); return !!(c && c.checked); })();
    var _onlyS = (function(){ var c=document.getElementById('stkOnlyShort'); return !!(c && c.checked); })();   /* [적정재고 미달만] (2026-09-16) — 다시 조회하지 않고 화면에서만 거른다 */
    stkShortLoad(); stkMainize();   /* 서브코드 줄 → 주코드 줄 (logi-oh.js, 2026-09-30) */
    var _aliasReady = !!_stkAlias;
    var _base = (_onlyA && _aliasReady) ? _stkRows.filter(function(r){ return _stkHasAlias(r.prodCd); }) : _stkRows;
    if(_onlyS) _base = _base.filter(function(r){ return !!stkShortOf(r); });   /* 적정재고 미달만 (2026-09-16) */
    var view = (window.stkVenFilter ? stkVenFilter : function(v){ return v; })(_base);   /* 매입처 검색(2026-09-13) — logi-oh.js */
    window._stkView = view;   /* [📥 엑셀](stkExcel — logi-oh.js)이 <지금 보는 목록 전부>를 내보낸다 (2026-10-13) */
    var tI=0,tO=0,tQ=0,tA=0,tP=0,tR=0; view.forEach(function(r){ tI+=(+r.inQty||0); tR+=(+r.retQty||0); tO+=(+r.outQty||0); tQ+=(+r.curQty||0); tA+=(+r.stockAmt||0); tP+=(+r.poRemainQty||0); });   /* tR = 반품합 (2026-11-13) */   // tP = 입고예정 합 (2026-09-16)
    if(_onlyA && _aliasReady && !view.length){
      sum.innerHTML='<b style="color:#b06a00">매칭코드가 등록된 품목이 없습니다.</b> (체크를 풀면 전체가 보입니다)';
      wrap.innerHTML=''; if(pg) pg.innerHTML=''; return;
    }
    if(!_stkRows.length && _stkSrchVia){
      sum.innerHTML='<b style="color:#b06a00">'+_cesc(_stkSrchVia)+'</b> 는 매칭코드입니다. 대표코드로 바꿔 찾았으나 재고가 없습니다.';
      wrap.innerHTML=''; if(pg) pg.innerHTML=''; return;
    }
    /* 입출고 기록이 아직 없는 상품(검색했을 때만 0 줄로 온다 — selectStockMstList 의 UNION, 2026-09-30) — 품목명 옆에 작은 표시 */
    window.stkNoIoTag = window.stkNoIoTag || function(r){ return (!(+r.inQty) && !(+r.retQty) && !(+r.outQty) && !r.lastInDt && !r.lastOutDt) ? ' <span style="color:#9aa3ad;font-size:11px;border:1px solid #d5dae0;border-radius:8px;padding:0 6px;white-space:nowrap" title="상품코드는 등록돼 있지만 입고·출고 기록이 아직 없습니다">입출고 없음</span>' : ''; };
    if(!_stkRows.length){ sum.textContent='현재고 데이터가 없습니다. (입고 수불 등록 또는 출고(SHIPOUT) 발생 시 표시)'; wrap.innerHTML=''; wrap._lz=null; pg.innerHTML=''; return; }
    sum.innerHTML=(_onlyA ? (_aliasReady ? '<b style="color:#b06a00">매칭코드 있는 것만</b> · '
                                        : '<span style="color:#9aa7b3">매칭코드 불러오는 중…</span> · ') : '')
      +(_stkSrchVia ? ('<b style="color:#b06a00">'+_cesc(_stkSrchVia)+'</b><span style="color:#9aa7b3">는 매칭코드 — 대표코드로 찾았습니다</span> · ') : '')
      +'총 <b>'+view.length.toLocaleString()+'</b>품목 · 입고합 <b>'+_cnum(tI)+'</b>'+(tR?' · 반품합 <b style="color:#c0392b">'+_cnum(tR)+'</b>':'')+' · 출고합 <b>'+_cnum(tO)+'</b> · 현재고합 <b>'+_cnum(tQ)+'</b> · 재고금액합 <b>'+_cnum(tA)+'</b>'+(window.stkVenSumTxt?stkVenSumTxt(view):'')+stkShortSumTxt();
    var totalRow='<tr class="close-total"><td colspan="2" style="text-align:left">■ 총합계</td><td style="text-align:right">'+_cnum(tI)+'</td><td style="text-align:right;color:#c0392b">'+(tR?_cnum(tR):'')+'</td><td style="text-align:right">'+_cnum(tO)+'</td><td style="text-align:right">'+_cnum(tQ)+'</td><td style="text-align:right;color:#b06a00">'+(tP>0?_cnum(tP):'')+'</td><td></td><td style="text-align:right;color:#1b4f86">'+(window.stkHqTot?stkHqTot(view):'')+'</td><td></td><td></td><td style="text-align:right">'+_cnum(tA)+'</td><td></td><td></td></tr>';
    var stkRow=function(r){ var neg=(+r.curQty||0)<0, sh=stkShortOf(r);   /* sh = 적정재고 미달(2026-09-16) */
      /* 하위 행이 붙는 줄은 대표 줄 위에도 선을 그어 '한 덩어리' 로 보이게 한다(2026-08-07 요청).
         하위가 없으면 선도 없어 평소 표는 그대로다. */
      /* ↳ 매칭 줄도 눌러서 고를 수 있다 — 아래 ②가 그 코드로 나간 날짜만 보여 준다(2026-08-07 요청).
         품목(prodSeq)은 대표와 같고 세 번째 인자로 코드를 넘긴다. */
      var _ps=(r.prodSeq||0);
      var sub=stkAliasRows(r.prodCd, r.extQtys, 14, 0, 4, function(cd){   /* 9→10열 : 입고예정 · 10→11열 : 적정 (2026-09-16) · 11→12열 : 반품, 출고 칸 3→4 (2026-11-13) */
        return 'stkLedgerDetail('+_ps+", this, '"+String(cd).replace(/'/g,'')+"')";
      /* 지금 ②에서 걸러 보고 있는 코드가 이 품목의 것일 때만 표시한다 —
         다른 품목 줄까지 초록이 되면 어느 줄을 보고 있는지 되레 헷갈린다. */
      }, (_stkLedRow && _stkLedRow.prodCd===r.prodCd) ? _stkLedExt : '', true);   /* true = ↳ 옆 돋보기 켜기 */
      /* 접혀 있으면 하위 행을 아예 안 그린다. 대신 품목코드 앞에 ▼/▶ 를 붙여
         "펼칠 게 있다" 는 것과 몇 개인지를 알린다(2026-08-07 요청). */
      var open=stkExpOn(r.prodCd), nSub=sub ? (sub.match(/<tr/g)||[]).length : 0;
      var caret = sub
        ? '<a href="javascript:void(0)" onclick="stkExpToggle(\''+_cesc(r.prodCd)+'\',event)"'
          + ' style="color:#b06a00;font-weight:800;text-decoration:none;margin-right:4px" title="매칭코드 '+nSub+'줄 접기/펼치기">'
          + (open?'▼':'▶')+'</a>' : '';
      if(!open) sub='';
      /* data-main : 이 줄이 '품목 줄' 이라는 표시. 하위 ↳ 줄을 눌렀을 때 그 줄이 딸린
         품목 줄을 거슬러 찾아 맨 위로 올리는 데 쓴다(2026-08-07 요청). */
      return '<tr class="'+(nSub?'stk-grp':'')+'" data-main="1" data-seq="'+(r.prodSeq||0)+'" style="cursor:pointer" onclick="stkLedgerDetail('+(r.prodSeq||0)+', this)" title="클릭 → 아래 ② 수불 내역(근거) 표시">'+stkCdTd(r,_stkAliasRev,caret,nSub,open)
        +stkNumTds(r,neg,sh)+'</tr>'   /* 숫자 칸 9개 — logi-oh.js (서브코드 줄은 주코드 재고를 윗줄에 함께) */
        /* 매칭코드 하위 행 — 9열, 품목코드=0번 칸, 출고=3번 칸.
           lzMount 는 rowFn 이 돌려준 문자열을 그대로 이어 붙이므로 <tr> 을 여러 개 줘도 된다. */
        + sub;
    };
    /* noFit — ① 높이는 lzFit 이 아니라 _stkLedFit(아래 ②와 함께 잡는 오케스트레이터)가 정한다 (2026-08-28) */
    lzMount({ wrap:wrap, pager:'stkStatusPager', rows:STK_PAGE, capTop:300, noFit:true,
              head:'<table class="logi-tb">'+thead+'<tbody>'+totalRow,
              list:(window.stkVenList?stkVenList(view):view), rowFn:function(x){ return (x&&x.__vg) ? stkVenHead(x) : stkRow(x); } });   /* [🏷 매입처별] 묶음(2026-09-13) — 함수는 logi-oh.js */
    /* ★표를 새로 그린 직후 머리줄 높이를 다시 잰다 — 배율·글꼴이 달라지면 높이가 바뀌고,
         그 값이 총합계 줄이 붙을 자리(top)다. 안 재면 둘이 겹친다(2026-08-31). */
    _stkStickyFit('stkStatusWrap');
    /* (①·② 높이는 아래쪽 _stkLedFit() 호출 한 번이 함께 잡는다) */
    /* ★다시 그려도 고른 줄을 그대로 둔다 (2026-08-07).
         lzMount 는 innerHTML 을 통째로 갈아 끼운다 — 그래서 매칭 접기/펼치기나 조회를 하면
         선택 표시(.stk-on)가 사라지고 스크롤도 맨 위로 튀었다. 같은 줄을 찾아 도로 표시하고
         맨 위로 올린다. 아직 안 붙은(스크롤로 이어 붙는) 줄이면 조용히 건너뛴다. */
    /* 버튼 색은 처음 그릴 때부터 상태를 따르게 한다 — 눌러야 색이 붙으면 첫 화면만 딴판이 된다 */
    _stkExpBtnPaint(document.getElementById('stkExpBtn'), _stkExpAll, '▼ 매칭 접기', '▶ 매칭 펼치기');
    if(_stkSelSeq){
      var _sel=wrap.querySelector('tbody tr[data-seq="'+_stkSelSeq+'"]');
      /* 표시는 언제나 되살리고, 자리를 옮기는 건 펼쳐 놓았을 때만 */
      if(_sel){ _sel.classList.add('stk-on'); if(_stkLedMax){ _stkTopFitSel(true); _stkScrollTop(wrap, _sel); } }
    }
    _stkLedFit();   // 상단 그리드 높이가 바뀌면 아래 수불 표도 다시 맞춘다(검색으로 행수가 줄 때)
  }
  // 창고별 세부 로케이션 더미 데이터 (s: empty=빈자리, use=사용중, full=만재)
  var WH_DATA = {
    WH1:{nm:'제1창고',type:'상온',zone:'A구역',rate:62,locs:[
      {c:'A-01-01',s:'use'}, {c:'A-01-02',s:'use'}, {c:'A-01-03',s:'empty'},{c:'A-01-04',s:'full'},
      {c:'A-02-01',s:'use'}, {c:'A-02-02',s:'use'}, {c:'A-02-03',s:'empty'},{c:'A-02-04',s:'empty'},
      {c:'B-01-01',s:'full'},{c:'B-01-02',s:'use'}, {c:'B-01-03',s:'empty'},{c:'B-01-04',s:'use'} ]},
    WH2:{nm:'제2창고',type:'냉장',zone:'B구역',rate:38,locs:[
      {c:'R-01-01',s:'empty'},{c:'R-01-02',s:'use'}, {c:'R-01-03',s:'empty'},{c:'R-01-04',s:'empty'},
      {c:'R-02-01',s:'use'}, {c:'R-02-02',s:'empty'},{c:'R-02-03',s:'empty'},{c:'R-02-04',s:'empty'},
      {c:'R-03-01',s:'use'}, {c:'R-03-02',s:'empty'},{c:'R-03-03',s:'empty'},{c:'R-03-04',s:'empty'} ]},
    WH3:{nm:'제3창고',type:'외부',zone:'C구역',rate:85,locs:[
      {c:'C-01-01',s:'full'},{c:'C-01-02',s:'full'},{c:'C-01-03',s:'use'}, {c:'C-01-04',s:'full'},
      {c:'C-02-01',s:'full'},{c:'C-02-02',s:'use'}, {c:'C-02-03',s:'full'},{c:'C-02-04',s:'empty'},
      {c:'C-03-01',s:'full'},{c:'C-03-02',s:'full'},{c:'C-03-03',s:'use'}, {c:'C-03-04',s:'full'} ]}
  };
  var ST_LBL = { empty:'빈자리', use:'사용중', full:'만재' };

  // 상품별 현재고 위치 (입고 동일위치 알림 + 발주리스트 위치 자동선별 공용)
  //  · loc 값은 위 WH_DATA 의 '사용중' 칸과 일치시킴
  var ITEM_STOCK = {
    'ITM-1001':[ {whc:'WH1',wh:'제1창고',loc:'A-02-01',qty:120}, {whc:'WH3',wh:'제3창고',loc:'C-02-02',qty:40} ],
    'ITM-1042':[ {whc:'WH2',wh:'제2창고',loc:'R-01-02',qty:50} ],
    'ITM-1108':[ {whc:'WH3',wh:'제3창고',loc:'C-01-03',qty:300} ]
  };
  var WH_ORDER = ['WH1','WH2','WH3'];

  // 창고 선택 → 세부 로케이션/상태/위치추천 렌더 (입고등록)
  function whSelect(el, code){
    document.querySelectorAll('.wh-card').forEach(function(c){ c.classList.remove('sel'); });
    el.classList.add('sel');
    renderWhDetail(code);
  }

  function renderWhDetail(code){
    var w = WH_DATA[code]; if(!w) return;
    var empties = w.locs.filter(function(l){ return l.s==='empty'; });
    var uses    = w.locs.filter(function(l){ return l.s==='use'; });
    var rec = empties.length ? empties[0] : (uses.length ? uses[0] : null);

    // ① 창고 상태 요약
    var sh = '';
    sh += '<div class="chip">유형 <b>'+w.type+' · '+w.zone+'</b></div>';
    sh += '<div class="chip">적재율 <b>'+w.rate+'%</b></div>';
    sh += '<div class="chip">빈자리 <b>'+empties.length+'</b> / 전체 '+w.locs.length+'</div>';
    document.getElementById('whStatus').innerHTML = sh;

    // ② 위치선정 안내
    var g = document.getElementById('whGuide');
    if(rec){
      g.className = 'guide';
      var lbl = (rec.s==='empty') ? '빈 자리' : '여유 있는 자리';
      g.innerHTML = '<span class="g-ic">📍</span><div>이번 입고 물품은 <b>'+w.nm+' '+rec.c+'</b> ('+lbl+') 에 적재 추천합니다.'
                  + ' <span style="color:#6b7a89">— 빈자리 우선, 적재율 낮은 위치</span></div>';
    } else {
      g.className = 'guide warn';
      g.innerHTML = '<span class="g-ic">⚠️</span><div><b>'+w.nm+'</b> 는 빈 자리가 없습니다(적재율 '+w.rate+'%). 다른 창고를 선택하세요.</div>';
    }

    // ③ 로케이션 맵
    var html='';
    w.locs.forEach(function(l){
      var cls = 'loc-cell st-'+l.s;
      var isRec = rec && (l.c===rec.c);
      if(isRec) cls += ' rec sel';
      var click = (l.s==='full') ? '' : 'onclick="pickLoc(\''+l.c+'\',this)"';
      html += '<div class="'+cls+'" data-code="'+l.c+'" '+click+'>'
            + (isRec ? '<span class="rec-badge">추천</span>' : '')
            + '<div class="lc-code">'+l.c+'</div><div class="lc-st">'+ST_LBL[l.s]+'</div></div>';
    });
    document.getElementById('locMap').innerHTML = html;

    // ④ 선택 로케이션 input (추천값 기본 입력)
    document.getElementById('locInput').value = rec ? rec.c : '';
    document.getElementById('whDetail').style.display = 'block';
  }

  // 맵에서 위치 클릭 → 선택 변경
  function pickLoc(loc, el){
    document.querySelectorAll('#locMap .loc-cell').forEach(function(c){ c.classList.remove('sel'); });
    el.classList.add('sel');
    document.getElementById('locInput').value = loc;
  }

  // [입고] 상품코드 입력 → 기존 재고 위치 있으면 동일위치 알림
  function checkExistingStock(code){
    var box = document.getElementById('inStockAlert'); if(!box) return;
    code = (code||'').trim().toUpperCase();
    var stk = ITEM_STOCK[code];
    if(code && stk && stk.length){
      var parts = stk.map(function(s){ return '<b>'+s.wh+' '+s.loc+'</b>('+s.qty+')'; }).join(', ');
      var f = stk[0];
      box.className = 'guide'; box.style.display = 'flex';
      box.innerHTML = '<span class="g-ic">🔔</span><div>이 상품은 이미 '+parts+' 에 재고가 있습니다. <b>동일 위치 적재 권장</b>'
        + ' <button class="btn-teal" style="padding:4px 11px;margin-left:8px;font-size:12px" '
        + 'onclick="selectSameLoc(\''+f.whc+'\',\''+f.loc+'\')">동일위치로 선택</button></div>';
    } else if(code){
      box.className = 'guide warn'; box.style.display = 'flex';
      box.innerHTML = '<span class="g-ic">🆕</span><div>신규 상품입니다. 빈 자리 기준으로 위치를 추천합니다.</div>';
    } else {
      box.style.display = 'none';
    }
  }

  // [입고] 동일위치로 선택 → 해당 창고 카드 선택 + 맵에서 그 위치 지정
  function selectSameLoc(whc, loc){
    var idx = WH_ORDER.indexOf(whc);
    var cards = document.querySelectorAll('#panel-inbound .wh-card');
    if(idx>=0 && cards[idx]) whSelect(cards[idx], whc);
    var cell = document.querySelector('#locMap .loc-cell[data-code="'+loc+'"]');
    if(cell){
      document.querySelectorAll('#locMap .loc-cell').forEach(function(c){ c.classList.remove('sel'); });
      cell.classList.add('sel');
    }
    document.getElementById('locInput').value = loc;
    var g = document.getElementById('whGuide');
    if(g) g.innerHTML = '<span class="g-ic">📍</span><div>기존 재고와 <b>동일 위치 '+loc+'</b> 에 합산 적재합니다.</div>';
  }

  // [발주리스트] 발주 상품을 재고와 매칭 → 창고위치 자동선별
  function autoLocateOrders(){
    var rows = document.querySelectorAll('#orderBody tr'); var matched=0;
    rows.forEach(function(r){
      var item = r.getAttribute('data-item');
      var cell = r.querySelector('.oloc');
      var stk = ITEM_STOCK[item];
      if(stk && stk.length){
        var best = stk.slice().sort(function(a,b){ return b.qty-a.qty; })[0];
        var extra = stk.length>1 ? ' <span style="color:#6b7a89;font-weight:400">(외 '+(stk.length-1)+'곳)</span>' : '';
        cell.innerHTML = best.wh+' '+best.loc+extra; cell.className='loc oloc'; matched++;
      } else {
        cell.innerHTML = '<span style="color:#c0392b">재고없음</span>'; cell.className='oloc';
      }
    });
    var n = document.getElementById('orderMatchNote');
    if(n) n.innerHTML = '✔ '+matched+'건 위치 자동선별 완료 — 재고 보유량이 많은 창고 우선 배정.';
  }

  // [발주리스트] 엑셀(CSV) 다운로드 — 위치 자동선별 후 내보내기
  function downloadOrderExcel(){
    autoLocateOrders();
    var rows = document.querySelectorAll('#orderBody tr');
    var lines = ['발주일,발주처,상품코드,상품명,수량,적재위치,상태'];
    rows.forEach(function(r){
      var cols = [];
      r.querySelectorAll('td').forEach(function(td){ cols.push('"'+td.textContent.trim().replace(/"/g,'""')+'"'); });
      lines.push(cols.join(','));
    });
    var blob = new Blob(['﻿'+lines.join('\r\n')], {type:'text/csv;charset=utf-8;'});
    var url = URL.createObjectURL(blob);
    var a = document.createElement('a'); a.href=url; a.download='발주리스트_위치포함.csv';
    document.body.appendChild(a); a.click(); a.remove(); URL.revokeObjectURL(url);
  }

  // 최초 진입(기본 선택=제1창고) 상세 렌더
  //  · AJAX 주입 시: 아래 즉시실행이 동작(요소 이미 삽입됨)
  //  · 직접 접근 시: DOMContentLoaded 로 처리
  function _logiInit(){ var t=document.getElementById('whDetail'); if(t) renderWhDetail('WH1'); }
  document.addEventListener('DOMContentLoaded', _logiInit);
  (function(){ _logiInit(); })();
</script>

<!-- 로컬(폐쇄망) 우선 로드 → 로컬 파일 누락 시에만 CDN 폴백. defer 로 화면 먼저 렌더 -->
<script>
  // 로컬 스크립트 로드 실패 시 지정 CDN 으로 폴백 (인터넷 있을 때만 의미)
  function ssCdnFallback(el, url){ el.onerror=null; var s=document.createElement('script'); s.defer=true; s.src=url; (document.head||document.documentElement).appendChild(s); }
</script>
<!-- 엑셀 파서 (xlsx) -->
<script defer src="${pageContext.request.contextPath}/assets/vendor/sheetjs/xlsx.full.min.js"
        onerror="ssCdnFallback(this,'https://cdn.sheetjs.com/xlsx-0.20.3/package/dist/xlsx.full.min.js')"></script>
<!-- ZIP 처리 (일부 ERP가 생성한 비표준 xlsx의 sharedStrings 보정용) -->
<script defer src="${pageContext.request.contextPath}/assets/vendor/jszip/jszip.min.js"
        onerror="ssCdnFallback(this,'https://cdnjs.cloudflare.com/ajax/libs/jszip/3.10.1/jszip.min.js')"></script>
<!-- PDF 출력 (jsPDF + html2canvas, 한글 안전 이미지 캡처) -->
<script defer src="${pageContext.request.contextPath}/assets/vendor/html2canvas/html2canvas.min.js"
        onerror="ssCdnFallback(this,'https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js')"></script>
<script defer src="${pageContext.request.contextPath}/assets/vendor/jspdf/jspdf.umd.min.js"
        onerror="ssCdnFallback(this,'https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js')"></script>
<%-- ══════════════════════════════════════════════════════════════════════════
     ★2026-08-02 : 여기 있던 화면 스크립트(38만 자)를 /js/winct/logi-oh.js 로 옮겼다.

     왜  : JSP 는 정적 텍스트가 전부 _jspService() **한 메서드**로 들어간다.
           자바 메서드 상한이 65,535 바이트라, 이 JS 가 여기 있는 동안 상한을 넘겨
           "The code of method _jspService(...) is exceeding the 65535 bytes limit" 로
           JSP 컴파일이 통째로 실패했다 — 증상은 **로그인 후 빈 화면**(HTTP 500)이었다.
     주의 : ★여기에 JS 를 다시 붙이지 말 것. 몇 KB만 늘어도 같은 오류가 재발한다.
            새 스크립트는 logi-oh.js 에 넣는다.
            ★src 로 부르는 자리는 원래 인라인 블록이 있던 그 자리다 — defer/async 를 붙이면
              실행 순서가 바뀌어 앞 블록에서 만든 전역을 못 찾는다. 붙이지 말 것.
     ══════════════════════════════════════════════════════════════════════════ --%>
<%-- ★캐시 무효화는 **파일 수정시각**으로 한다 (2026-08-02).
       고정 문자열(?v=20260802)을 쓰면 JS 를 고쳐도 브라우저가 옛 파일을 그대로 써서
       "화면에 반영이 안 된다"가 된다 — 실제로 겪었다(칸 순서를 바꿨는데 옛 순서가 계속 보임).
       lastModified 를 붙이면 파일이 바뀔 때만 주소가 바뀌므로, 안 바뀐 동안은 캐시가 그대로 살아 빠르다. --%>
<%
  long _ohJsVer = 0L;
  try { _ohJsVer = new java.io.File(application.getRealPath("/js/winct/logi-oh.js")).lastModified(); } catch (Exception _e) { }
%>
<script>var KONET_CTX = '${pageContext.request.contextPath}';</script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winct/logi-oh.js?v=<%=_ohJsVer%>"></script>
<%-- 노트북(1366×768·1440×900) 대응 — 2026-08-02 추가.
     viewport 는 이 화면이 tiles 를 안 거치는 .raw 페이지라 여기에 직접 둔다(셸 = 최상위 문서).
     CSS 는 이 한 줄만 빼면 종전 데스크탑 화면 그대로다. --%>
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-notebook.css">
<%-- ★공통 UI 보정 (2026-08-21) — 단추 글자 두 줄 접힘 방지 + [글자 축소/확대] 단추 모양.
     화면 크기와 무관하게 늘 적용된다(위 konet-notebook.css 는 노트북 전용 @media 라 큰 화면에서는 안 걸린다). --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css?v=20260821i">
<%-- ★[2026-08-20] 화면 콘셉 공통 — 표 형식 입력 · 세로선 격자 · Pretendard.
     반드시 이 화면의 <style>·다른 CSS **뒤에** 걸어야 옛 규칙을 덮는다.
     이 두 줄만 빼면 이 화면만 예전 모습으로 돌아간다. 규칙 설명은 CSS 파일 머리말. --%>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/ui-concept.css?v=20260820">
<%-- ★글자 축소·확대 (2026-08-21 요청) — 상단 <자주 쓰는 메뉴> 줄 맨 오른쪽에 [가－][100%][가＋].
     셸에만 걸면 된다 — iframe 업무화면은 이 스크립트가 알아서 같은 배율로 맞춘다.
     빼려면 이 한 줄만 지우면 종전 크기로 돌아간다. --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-fontsize.js?v=20260904a"></script>
<%-- 직원 소통 안 읽음 배지 (2026-09-22) — 사이드바 「직원 공지사항 / 직원 메신저」 옆 수. 30초마다 /emp/badge.do. 캐시버스터는 파일 mtime --%>
<%
  long _ebJsVer = 0L;
  try { _ebJsVer = new java.io.File(application.getRealPath("/asset/js/emp-badge.js")).lastModified(); } catch (Exception _e) { }
%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ceo-lines.js?v=20261203"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/emp-badge.js?v=<%=_ebJsVer%>"></script>
<%-- 메뉴 검색 (2026-11-19 「상단에 검색 기능 — 메뉴 내용·간단한 설명 보여 주고 클릭하면 들어가게」) — 상단 줄 오른쪽 검색 칸. 마크업·스타일·동작 전부 이 파일 안(JSP 크기 한도 때문). 고치면 v= 를 올린다 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/menu-search.js?v=20261230b"></script>
</head>
<body>
<%-- 좌측 메뉴 접힘 상태를 <그리기 전에> 입힌다 (2026-08-05) —
     DOMContentLoaded 까지 기다리면 메뉴가 폈다가 접히는 게 한 번 보인다(깜빡임).
     실제 접기/펼치기 동작은 logi-oh.js 의 logiSideFold* 가 맡는다. --%>
<script>try{ if(localStorage.getItem('konetLogiSideFold')==='1') document.body.classList.add('logi-side-fold'); }catch(e){}</script>
<%-- 태블릿(폭 ≤1100px) 메뉴 열기 버튼 + 뒷막 — 2026-08-02.
     데스크탑·노트북에서는 konet-notebook.css 가 display:none 으로 숨겨 없는 것과 같다.
     ★버튼을 .logi-wrap 안(사이드바 앞)에 두는 이유 = position:fixed 라 위치는 무관하지만,
       메뉴와 한 덩어리로 읽히게 두는 편이 다음 사람이 찾기 쉽다. --%>
<button id="konetSideBtn" type="button" onclick="konetSideToggle()" title="메뉴 열기/닫기" aria-label="메뉴 열기">☰</button>
<div id="konetSideBack" onclick="konetSideToggle(false)"></div>

<div class="logi-wrap">

  <!-- ───────────── 좌측 사이드바 ───────────── -->
  <!-- ───── 개발자용 테이블 정보 오버레이 (Ctrl+Alt+T 토글) · 익숙해지면 안 켜면 됨 ───── -->
  <style>
    #tblinfoPanel{ display:none; position:fixed; top:0; right:0; width:min(460px,96vw); height:100vh; z-index:9999;
      background:#0f2b3a; color:#cdeae3; box-shadow:-8px 0 30px rgba(0,0,0,.4); overflow-y:auto; font-size:12.5px; line-height:1.55; }
    #tblinfoPanel.on{ display:block; }
    #tblinfoPanel .tih{ position:sticky; top:0; background:#0b2230; padding:12px 16px; display:flex; justify-content:space-between; align-items:center; border-bottom:1px solid #214a44; }
    #tblinfoPanel .tih b{ font-size:14px; color:#8fe0d2; } #tblinfoPanel .tih small{ color:#7fa49c; }
    #tblinfoPanel .tih button{ background:none; border:none; color:#cdeae3; font-size:20px; cursor:pointer; }
    #tblinfoPanel .grp{ margin:14px 16px 4px; color:#5fd0bd; font-weight:800; font-size:11.5px; letter-spacing:.5px; text-transform:uppercase; }
    #tblinfoPanel .row{ margin:0 16px 8px; padding:8px 10px; background:#123a34; border-radius:7px; }
    #tblinfoPanel .row .nm{ font-weight:800; color:#e7fbf5; margin-bottom:2px; }
    #tblinfoPanel code{ background:#0b2a25; padding:1px 5px; border-radius:4px; color:#9fe8da; font-size:11.5px; }
    #tblinfoTip{ display:none; position:fixed; right:14px; bottom:14px; z-index:9998; background:#137a6c; color:#fff; padding:6px 11px; border-radius:8px; font-size:11.5px; box-shadow:0 6px 18px rgba(0,0,0,.25); }
  </style>
  <div id="tblinfoTip">🛈 <b>Ctrl+Alt+T</b> : 테이블 정보</div>
  <div id="tblinfoPanel">
    <div class="tih"><span><b>🛈 화면 ↔ DB 테이블 맵</b> <small>개발자 참조</small></span><button onclick="document.getElementById('tblinfoPanel').classList.remove('on')">&times;</button></div>

    <div class="grp">조회·대시보드관리</div>
    <div class="row"><div class="nm">출고현황표 1·2 / 출고세부조회</div>출고 원천 <code>TBL_SHIPOUT_MST</code>. 배치키=납품<code>DLV_DT</code>+출고장<code>DC_CD</code>, 버전 <code>JOB_SEQ</code>·활성 <code>ACTION_YN='Y'</code>(재업로드 시 이전 배치 'N'). <b>출고일<code>SHPOUT_DT</code>은 배치키가 아니다</b>(2026-07-27 — 출고일을 바꿔 다시 올려도 같은 납품일자·출고장이면 대체된다. 조회 기준으로는 계속 사용). 품목=<code>ITEM_CD</code>, <b>출고수량=라벨수량<code>LABEL_QTY</code></b>(2026-09-01 — 종전 '수량'<code>CUR_QTY</code> 에서 변경, 두 칸 모두 저장은 유지).</div>

    <div class="grp">매입·재고관리</div>
    <div class="row"><div class="nm">입고내역</div><code>TBL_STOCK_LEDGER</code> 중 <code>IO_GB='I'</code>(입고). 매입처=<code>VENDOR_CD</code>.</div>
    <div class="row"><div class="nm">매출내역</div>정산서 <code>TBL_SALES_MST</code>(출고장 제공 엑셀, 배치키=<code>DLV_DT</code>+<code>DC_NM</code>·<code>JOB_SEQ</code>·<code>ACTION_YN</code>) × 출고 <code>TBL_SHIPOUT_MST</code>(출고수량 = 라벨수량 <code>LABEL_QTY</code>, 2026-09-01 변경). <b>대사키=<code>DLV_DT</code>+<code>DC_CD</code>(없으면 DC_NM)+<code>ITEM_CD</code></b> — 합계 대 합계. 기간=<code>DLV_DT</code>. 저장 시 <code>TBL_PROD_SALEPRICE_HST</code> MERGE(<code>APPLY_DT=DLV_DT</code>).<br>
      ⚠ 실측: <code>ORD_NO</code>는 출고 쪽 <b>절반이 빈값</b>이라 <b>키로 쓰지 않음</b>(참고 표시만). <code>DC_NM</code> 표기가 다름(<code>평택</code> vs <code>평택물류센터</code>) → 코드 우선, 없으면 접미사 제거 후 매칭. 정산서 105행→103키 / 출고 1145행→888키(사업장 합산).</div>
    <div class="row"><div class="nm">재고현황</div>수불원장 <code>TBL_STOCK_LEDGER</code> 집계 + 현재고 캐시 <code>TBL_STOCK_MST</code>. 현재고=입고(I·R·A)−출고(O). 출고는 <code>TBL_SHIPOUT_MST</code>→원장 <code>O</code>행 자동연동(<code>REF_GB='SHIPOUT'</code>). 행 클릭=그 품목 수불 내역.</div>
    <div class="row"><div class="nm">상품(품목)관리</div>마스터 <code>TBL_PROD_MST</code>. 이력=<code>TBL_PROD_INPRICE_HST</code>/<code>TBL_PROD_SALEPRICE_HST</code>. 재고=<code>TBL_STOCK_LEDGER</code>/<code>TBL_STOCK_MST</code>.</div>

    <div class="grp">마감관리</div>
    <div class="row"><div class="nm">매출마감</div><code>TBL_SHIPOUT_MST</code> × 유효단가(<code>SALEPRICE_HST</code>/<code>INPRICE_HST</code>, 없으면 <code>TBL_PROD_MST</code>).</div>
    <div class="row"><div class="nm">매입마감</div><code>TBL_STOCK_LEDGER</code> 입고(<code>IO_GB='I'</code>) × 매입처(<code>VENDOR_CD</code>).</div>
    <div class="row"><div class="nm">재고마감</div><code>TBL_STOCK_LEDGER</code> 기간집계(기초+입−출±조정=기말) + 이월 스냅샷 <code>TBL_CLOSING_STOCK</code>.</div>
    <div class="row"><div class="nm">마감현황 / 월별 마감이력</div>확정 헤더 <code>TBL_CLOSING_MST</code>(+<code>TBL_CLOSING_STOCK</code>). 잠금=<code>STATUS='C'</code>.</div>
    <div class="row"><div class="nm">비용 등록</div><code>TBL_EXPENSE_ITEM</code>(항목) · <code>TBL_EXPENSE_TRX</code>(달×항목 수기). 직송 택배 운임은 <code>selectParcelFeeAuto</code>(직송 총수량 × 기본 운임 4,500 — 택배납기관리 택배비와 같은 규칙) 자동. 확정 때 <code>TBL_CLOSING_MST.EXPENSE_AMT / NET_MARGIN_AMT</code>(순마진 = 매출총이익 − 비용).</div>
    <div class="row"><div class="nm">매출 그래프(월별/일자별)</div>집계 전용 조회 <code>selectSalesChart</code>/<code>selectSalesChartDaily</code> — 정산서 <code>TBL_SALES_MST</code> + 출고 <code>TBL_SHIPOUT_MST</code> + 전표 <code>TBL_SALES_TRX_MST/DTL</code>. 매입액=출고수량×<code>TBL_PROD_INPRICE_HST</code>(APPLY_DT≤<code>DLV_DT</code> 최신, 없으면 <code>TBL_PROD_MST.IN_PRICE</code>), 순마진=매출−매입. <b>금액 정의는 <code>selectClosing</code>과 동일</b>.</div>

    <div class="grp">정산관리</div>
    <div class="row"><div class="nm">거래처별 채권·채무</div>조회 전용 <code>selectCustBalance</code> — 정산서 <code>TBL_SALES_MST</code>(거래처마스터 <code>DC_CD</code>로 연결) + 판매전표 <code>TBL_SALES_TRX_MST</code> + 매입전표 <code>TBL_PURCHASE_MST</code> + 수금·지급 <code>TBL_SETTLE_TRX</code>. 거래처명·구분은 <code>TBL_VENDOR_MST</code>. <b>전 거래처 × 월</b>을 한 번에 내려 화면에서 누계·이력으로 접음(기간 파라미터 없음 — 잔액이 누계라서).</div>
    <div class="row"><div class="nm">일계장</div>조회 전용 <code>selectDayBook</code> — 원천은 <code>selectCustBalance</code>와 동일(정산서·판매전표·매입전표·<code>TBL_SETTLE_TRX</code>), 낟알만 <b>일자</b>. 한 쿼리로 <b>당일 발생 + 전일까지 누계</b>(<code>dt='00000000'</code> 행)를 함께 반환.</div>
    <div class="row"><div class="nm">수금 / 미수금</div><code>TBL_RECEIVE_MST</code>(거래처×귀속월). 월마감 <code>TBL_SETTLE_CLOSE_MST</code>(<code>SETTLE_GB='RCV'</code>). <b style="color:#c0392b">※ 메뉴 내림(2026-07-25)</b> — 실제 잔액은 위 전표 원장 기준.</div>
    <div class="row"><div class="nm">출금 / 미지급</div><code>TBL_PAYMENT_MST</code>(매입처×귀속월). 월마감 <code>TBL_SETTLE_CLOSE_MST</code>(<code>SETTLE_GB='PAY'</code>).</div>

    <div class="grp">시스템관리</div>
    <div class="row"><div class="nm">거래처관리</div><code>TBL_BIZI_MST</code>(사업장/거래처).</div>
    <div class="row"><div class="nm">회사·사용자 / 공통코드</div>회사·사용자 관리, 공통코드 관리 테이블.</div>

    <div class="grp">부가·예정 (미구현)</div>
    <div class="row"><div class="nm">물품동선·견적서·카카오톡문자</div>데모/예정 — 실제 테이블 없음(협의 후 신설). 견적서관리의 '매출 엑셀 업로드'는 <b>매입·재고관리 ▸ 출고내역</b>으로 이동.</div>
  </div>
  <script>
    (function(){ document.addEventListener('keydown', function(e){
      if(e.ctrlKey && e.altKey && e.code==='KeyT'){ e.preventDefault();
        document.getElementById('tblinfoPanel').classList.toggle('on'); }
    }); })();
  </script>

  <nav class="logi-side">
    <%-- ★[2026-08-21] 제목·회사명(코네트)을 고정 — 메뉴가 길어 스크롤하면 머리가 딸려 올라갔다
         (「스크롤해도 코네트까지 고정」). 래퍼 하나에 sticky — 메뉴만 그 밑에서 스크롤된다. --%>
    <div class="side-fix">
    <div class="side-tit">📦 물류관리<small>도매유통 · 입고/재고/발주/출고</small></div>
    <%-- 로그인 회사명 — compLogin 이 세션에 심는 s_comp_nm (다중회사: 어느 회사로 들어왔는지 상시 표시).
         대시보드 메뉴 위, 물류관리 제목과 같은 폰트크기 (2026-07-31 요청) --%>
    <% String _compNm = (String)session.getAttribute("s_comp_nm");
       if (_compNm != null && !_compNm.trim().isEmpty()) { %>
    <div class="side-comp" title="로그인 회사">🏢 <%= _compNm.trim() %></div>
    <% } %>
    <%-- 누구로 로그인했나 (2026-09-22 사용자 「누구로 로그인했는지도 사이드바에 보이게」) — 이름 · 아이디 · 역할(MAIN_GU 1 총괄관리자 · 2 부관리자 · 3 담당자). 회사명 바로 밑 --%>
    <% String _uNm = (String)session.getAttribute("s_user_nm"), _uId = (String)session.getAttribute("s_user_id");
       String _gu = session.getAttribute("s_main_gu") == null ? "" : String.valueOf(session.getAttribute("s_main_gu")).trim();
       String _guNm = "1".equals(_gu) ? "총괄관리자" : "2".equals(_gu) ? "부관리자" : "3".equals(_gu) ? "담당자" : "";
       if (_uId != null && !_uId.trim().isEmpty()) { %>
    <div class="side-user sw" title="눌러서 사용자 전환 — 로그아웃 없이 다른 직원 계정으로" onclick="userSwOpen()">👤 <b><%= (_uNm == null || _uNm.trim().isEmpty()) ? _uId.trim() : _uNm.trim() %></b><small><%= _uId.trim() %><%= _guNm.isEmpty() ? "" : " · " + _guNm %></small></div>
    <% } %>
    </div><%-- /side-fix --%>

    <div class="grp">조회·대시보드관리 ★</div>
    <%-- 공지사항 (2026-12-09 사용자 「납기출고현황표 위에 공지사항 메뉴 추가하고 입고예정 보여주게 · 로그인 최초 뜨게」) — iframe 화면(mangr/homeNotice.jsp) · 아래 panel-homeNotice 가 짝.
         로그인 직후 emp-badge.js 가 data-url 로 이 화면을 연다(메뉴 click 이 아니라 — 자주 쓰는 메뉴 칩이 로그인마다 저절로 담기지 않게) --%>
    <%-- ★첫 화면 = 공지사항 (같은 날 사용자 「최초 납기출고현황표에서 공지사항으로 이동하는게 포함 최초 공지사항으로」) — 납기출고현황표가 먼저 그려졌다가 로그인 스크립트가 넘기면서 깜빡였다.
         이제 처음부터 이 메뉴가 켜짐(on) · panel-homeNotice 가 show · iframe src 가 처음부터 박혀 있다. 납기출고현황표는 하단 알림 요약 때문에 종전대로 뒤에서 미리 읽힌다(아래 「알림 데이터 준비」).
         새로고침(F5)도 공지사항으로 뜬다. 되돌리려면 이 on · 아래 두 패널의 show · if-homeNotice 의 src 를 납기출고현황표 쪽으로 되돌린다 --%>
    <a class="mi on" data-key="homeNotice" data-url="${pageContext.request.contextPath}/mangr/homeNotice.do" onclick="logiFrame('homeNotice','${pageContext.request.contextPath}/mangr/homeNotice.do', this)"><span class="ic">📋</span>업무 알림판</a>
    <a class="mi core" data-key="shipstatus2" onclick="logiShipView('zone', this)"><span class="ic">🗂️</span>납기출고현황표</a>
     <%-- 출고세부조회: 출고장별 품목·사업장별·품목별을 한 화면 3탭으로 통합(2026-07-24).
          서브메뉴 3개 → 단일 메뉴. 탭 전환은 iframe(logistics_demo1) 상단 뷰버튼(zoneitem/biz/item). --%>
     <a class="mi" data-key="shipstatus2" onclick="logiShipView('zoneitem', this)"><span class="ic">🚚</span>납기세부조회</a>
     <%-- 출고현황이력조회(2026-07-25 요청) — 발주현황표 엑셀을 언제·누가·몇 차로 올렸는지와 그 발생내역.
          업로드가 배치(출고일자+출고장+차수)로 남으므로 그 흐름을 일자별로 보여준다. --%>
     <a class="mi" data-key="shipouthist" onclick="logiFrame('shipouthist','${pageContext.request.contextPath}/shipout/shipoutHist.do', this)"><span class="ic">🗂️</span>납기현황이력조회</a>
     <%-- 택배출고관리(2026-08-06 신설) — 출고일자의 직송(ZONE='직송')을 택배 발송 엑셀로.
          주소·운임은 사업장(TBL_BIZI_MST)의 택배 정보를 쓰고, 그 화면에서 바로 채워 저장할 수 있다. --%>
     <a class="mi" data-key="parcelout" onclick="logiFrame('parcelout','${pageContext.request.contextPath}/shipout/parcelOut.do', this)"><span class="ic">🚛</span>택배납기관리</a>
     <%-- 출고 일마감 (2026-12-14 사용자 「출고를 바로 반영하지 말고 해당일자 마감을 통해서 적용 · 어제까지는 기존대로 · 마감취소 기능도」) —
          시작일부터는 날짜를 [마감]해야 그 날 출고(발주현황표·DC·토더·대상·동원·판매 등록·정산서)가 재고에서 빠진다. iframe 화면(mangr/dayClose.jsp) · 아래 panel-dayClose 가 짝 --%>

    <%-- 메뉴 배열 = 홀세일닥터 구조에 맞춤(2026-07-25 요청).
         업무 단위(매출/매입/재고)로 묶고 그 안에 등록·정산·마감을 함께 둔다.
         대시보드는 기존대로 맨 위 고정. 화면(패널)과 동작은 그대로이고 배치만 바꿨다. --%>

    <div class="grp">매출 관리</div>
    <a class="mi has-sub" data-sub="salesmng" onclick="logiToggleSub('salesmng', this)"><span class="ic">💰</span>매출 관리<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-salesmng">
      <a class="mi" data-key="outHist" onclick="logiGo('outHist', this); ohEnter();"><span class="ic">📤</span>매출내역</a>
      <%-- 정산실적 (2026-08-02 요청) — 매출내역 바로 아래. 정산서 원본을 일자별·품목별로 편다. --%>
      <a class="mi" data-key="settlePerf" onclick="logiGo('settlePerf', this); spEnter();"><span class="ic">🧾</span>정산실적</a>
      <%-- 정산서 누락 조회 (2026-11-24 사용자 「발주현황표 대비 정산서 누락 조회화면 구성해줘」) — 발주현황표 ↔ 정산서 짝 안 맞는 줄. iframe 화면(mangr/settleGap.jsp) · 아래 panel-settleGap 이 짝 --%>
      <%-- [2026-11-24] 별도 메뉴(사용자 「정산서누락조회 별도 메뉴로 추가」) · 자리 = 정산실적 바로 아래(사용자 「정산실적 밑으로」) --%>
      <a class="mi" data-key="settleGap" onclick="logiFrame('settleGap','${pageContext.request.contextPath}/mangr/settleGap.do', this)"><span class="ic">🔎</span>정산서 누락 조회</a>
      <%-- 매출 반품내역 (2026-11-18 「매출관리에서 반품내역 조회기능 구성」 · 같은 날 이름 「반품내역」 → 「매출 반품내역」 — 매입 반품내역과 짝) — 정산서 반품 줄 · 판매전표 반품 · 거래처 발주 반품을 한 목록으로(조회 전용). iframe 화면(mangr/salesReturn.jsp) — ★메뉴와 아래 panel-salesReturn 은 짝이다 --%>
      <a class="mi" data-key="salesReturn" onclick="logiFrame('salesReturn','${pageContext.request.contextPath}/mangr/salesReturn.do', this)"><span class="ic">↩️</span>매출 반품내역</a>
      <%-- DC 발주 등록 (2026-09-17) — SRM 발주현황조회의 상품종류 DC(입고예약서 PDF·발주서 엑셀). 재고·정산서 대사에는 들어가고 납기현황관리에서만 빠진다.
           ★메뉴와 아래 panel-dcPo 는 짝이다. iframe 화면(mangr/dcPo.jsp) --%>
      <a class="mi" data-key="dcPo" onclick="logiFrame('dcPo','${pageContext.request.contextPath}/shipout/dcPo.do', this)"><span class="ic">🏷</span>DC 발주 등록</a>
      <%-- 거래처 발주 등록 (2026-11-13 요청 「매출관리 → 거래처발주등록 → 3개 내용 서브메뉴로」) — 토더·대상·동원홈푸드 셋을 2단 하위 메뉴로 묶는다.
           DC 발주는 정산서 대사에 들어가는 삼성 DC 몫이라 그대로 바깥에 둔다. 여닫기는 1단과 같은 logiToggleSub, 들여쓰기만 .sub-menu .sub-menu 로 한 단 더. --%>
      <a class="mi has-sub" data-sub="custPo" onclick="logiToggleSub('custPo', this)"><span class="ic">🧾</span>거래처 발주 등록<span class="caret">▶</span></a>
      <div class="sub-menu" id="sub-custPo">
      <%-- 토더 발주 등록 (2026-09-21) — 토더(가맹점 발주 플랫폼) 「상품별 발주 목록」 엑셀 → 출고(PROD_KIND='TD'). DC 발주와 같은 자리. iframe 화면(mangr/toderPo.jsp, panel-toderPo) --%>
      <a class="mi" data-key="toderPo" onclick="logiFrame('toderPo','${pageContext.request.contextPath}/shipout/toderPo.do', this)"><span class="ic">🛒</span>토더 발주 등록</a>
      <%-- 대상 발주 등록 (2026-10-02) — 대상주식회사가 메일로 보내는 배송요청 표 → 배송 처리용(매출·재고는 판매등록 전표가 주인 — 2026-10-26). 저장은 토더와 같은 종류(출고장 「대상」)지만 매퍼가 뺀다. 납기현황관리(대시보드)와는 무관. iframe 화면(mangr/daesangPo.jsp, panel-daesangPo) --%>
      <a class="mi" data-key="daesangPo" onclick="logiFrame('daesangPo','${pageContext.request.contextPath}/shipout/daesangPo.do', this)"><span class="ic">📦</span>대상 발주 등록</a>
      <%-- 동원홈푸드 등록 (2026-10-29) — 동원홈푸드 「직송발주정보_주문내역」 엑셀 → 출고·매출(PROD_KIND='TD', 출고장 DONGWON). 토더 등록과 같은 틀 · 매출장부 엑셀. iframe 화면(mangr/dongwonPo.jsp, panel-dongwonPo) --%>
      <a class="mi" data-key="dongwonPo" onclick="logiFrame('dongwonPo','${pageContext.request.contextPath}/shipout/dongwonPo.do', this)"><span class="ic">🧃</span>동원홈푸드 등록</a>
      </div><%-- /sub-custPo --%>
      <a class="mi" data-key="salesreg" onclick="logiFrame('salesreg','${pageContext.request.contextPath}/mangr/salesReg.do', this)"><span class="ic">🧾</span>판매 등록</a>
      <a class="mi" data-key="rcvreg" onclick="logiFrame('rcvreg','${pageContext.request.contextPath}/mangr/rcvReg.do', this)"><span class="ic">🧾</span>수금 등록</a>
      <%-- 거래처 매출장·마감 (2026-10-07) — 판매전표를 거래처별 매출장(표본 「샐러드플러스 0821」)과 마감 유형별 매출원장(표본 「우리푸드 샐러드플러스 7월 마감」)으로.
           마감 유형(거래처 묶음)은 화면에서 늘린다(회사 설정 ledger). 수금 등록 바로 아래(같은 날 「정산실적 밑」 → 「판매등록 밑」 → 「수금등록 밑으로 한번만」). iframe 화면(mangr/salesLedger.jsp) — ★메뉴와 아래 panel-salesLedger 는 짝이다 --%>
      <a class="mi" data-key="salesLedger" onclick="logiFrame('salesLedger','${pageContext.request.contextPath}/mangr/salesLedger.do', this)"><span class="ic">📗</span>거래처 매출장·마감</a>
      <%-- 수금 / 미수금(월 단위, TBL_RECEIVE_MST) 메뉴 내림 : 2026-07-25.
           '수금 등록'(건별 전표)이 같은 일을 하고 원장의 [월 계] 로 월 합계까지 나온다.
           두 군데 입력하면 잔고가 갈라져서 뺐다. 실사용 0건이라 잃는 데이터 없음.
           ★2026-09-16 (P2-g) 화면·컨트롤러·SQL·DTO·패널까지 **전부 삭제**했다 — 되살릴 수 없다(git 이력에만 남음).
           수금/미수 관리는 [거래처별 채권·채무]의 「미수 경과」·[🔒 이 달 마감 확정]이 맡는다(docs/설계_수금미수_연동_2026-09-16.md).
           (EL 표기는 JSP 주석 안에서도 파서를 건드릴 수 있어 일부러 풀어 적었다) --%>
      <a class="mi" data-key="closeSales" onclick="logiGo('closeSales', this)"><span class="ic">📒</span>매출마감</a>
      <%-- 실적그래프 (2026-12-08 사용자 「두개를 주메뉴 실적그래프 서브메뉴로 매출실적 / 정산실적으로」 → 같은 날 「매출관리에 넣어서 해주세요」) —
           매출 관리에 낱개로 있던 「매출 그래프」「정산 그래프」를 **매출 관리 안의 2단 묶음 「실적그래프」**로 묶고 이름을 매출실적 / 정산실적으로 바꿨다(거래처 발주 등록과 같은 2단 접이식 · 자리는 원래 두 메뉴가 있던 매출마감 아래).
           처음엔 따로 주메뉴(재고 관리 뒤)로 냈다가 바로 이 자리로 옮겼다. data-key·패널(panel-salesChartTab · panel-settleChart)·함수(scTabEnter · sgEnter)는 그대로 — 화면 안 제목(「매출 그래프」「정산 그래프」)도 손대지 않았다.
           ★「정산실적」은 바로 위에 같은 이름의 메뉴(settlePerf · 정산서 원본 조회)가 이미 있다 — 자주 쓰는 메뉴·메뉴 검색은 «이름»으로 메뉴를 찾으므로
             여기 것은 data-favnm="정산실적(그래프)" 로 따로 구분한다(favLabel · menu-search.js 가 이 값을 먼저 본다). 보이는 글자는 「정산실적」 그대로.
           매출 그래프 탭 통합 내력(2026-08-02 — 월별/일자별 화면 2개를 iframe 탭으로) · 정산 그래프 JS 는 전부 logi-oh.js(sg*) — 이 JSP 에 스크립트 금지(65535). --%>
      <a class="mi has-sub" data-sub="perfchart" onclick="logiToggleSub('perfchart', this)"><span class="ic">📈</span>실적그래프<span class="caret">▶</span></a>
      <div class="sub-menu" id="sub-perfchart">
      <a class="mi" data-key="salesChartTab" onclick="logiGo('salesChartTab', this); scTabEnter();"><span class="ic">📈</span>매출실적</a>
      <a class="mi" data-key="settleChart" data-favnm="정산실적(그래프)" onclick="logiGo('settleChart', this); sgEnter();"><span class="ic">📊</span>정산실적</a>
      </div><%-- /sub-perfchart --%>
    </div>

    <div class="grp">매입 관리</div>
    <a class="mi has-sub" data-sub="purchmng" onclick="logiToggleSub('purchmng', this)"><span class="ic">🛒</span>매입 관리<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-purchmng">
      <a class="mi" data-key="purchase" onclick="logiFrame('purchase','${pageContext.request.contextPath}/mangr/purchaseReg.do', this)"><span class="ic">🧾</span>매입 등록</a>
      <%-- 발주서 관리 (2026-09-03 신설) — 거래처에 보낼 발주서: 등록·인쇄·엑셀·카톡 공유. iframe 화면(poReg.jsp) --%>
      <a class="mi" data-key="poReg" onclick="logiFrame('poReg','${pageContext.request.contextPath}/mangr/poReg.do', this)"><span class="ic">📋</span>발주서 관리</a>
      <%-- 거래처별 매입가 비교 (2026-09-16 신설, 프로그램 목적 ③) — 같은 품목을 어느 거래처에서 얼마에 샀는지 나란히. iframe 화면(vendorPriceCmp.jsp) --%>
      <a class="mi" data-key="vendorPriceCmp" onclick="logiFrame('vendorPriceCmp','${pageContext.request.contextPath}/mangr/vendorPriceCmp.do', this)"><span class="ic">💰</span>거래처별 매입가 비교</a>
      <a class="mi" data-key="payreg" onclick="logiFrame('payreg','${pageContext.request.contextPath}/mangr/payReg.do', this)"><span class="ic">💸</span>지급 등록</a>
      <%-- 출금 / 미지급(월 단위, TBL_PAYMENT_MST) 메뉴 내림 : 2026-07-25. 위 '수금 / 미수금' 과 같은 이유.
           '지급 등록'(건별 전표)이 대신하고, 월 합계는 원장의 [월 계] 로 나온다. 실사용 0건.
           ★2026-09-16 (P2-g) 화면·컨트롤러·SQL·DTO·패널까지 전부 삭제(위 수금/미수금과 같이) — 되살릴 수 없다. --%>
      <a class="mi" data-key="inboundList" onclick="logiGo('inboundList', this); inbInit(); inboundListLoad();"><span class="ic">📄</span>입고내역</a>
      <%-- 매입 반품내역 (2026-11-18 「매입에 대한 반품내용조회도 구성해줘」) — 매입전표의 반품 줄(조회 전용). 화면은 반품내역과 같은 JSP(mangr/salesReturn.jsp, 서버가 kind=P) — ★메뉴와 아래 panel-purchReturn 은 짝이다 --%>
      <a class="mi" data-key="purchReturn" onclick="logiFrame('purchReturn','${pageContext.request.contextPath}/mangr/purchReturn.do', this)"><span class="ic">↩️</span>매입 반품내역</a>
      <a class="mi" data-key="closeCost" onclick="logiGo('closeCost', this)"><span class="ic">📒</span>매입마감</a>
    </div>

    <div class="grp">재고 관리</div>
    <a class="mi has-sub" data-sub="stockmng" onclick="logiToggleSub('stockmng', this)"><span class="ic">📦</span>재고 관리<span class="emp-badge" id="adjReqGrpBadge" style="display:none"></span><span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-stockmng">
      <a class="mi" data-key="stockStatus" onclick="logiGo('stockStatus', this); stkStatusLoad();"><span class="ic">📊</span>품목별재고현황</a>
      <%-- 창고별 재고현황 — 2026-09-16 사용자 지시로 이 메뉴에서 뺐다(화면·자료·패널은 그대로).
           입구는 「부가·예정관리 ▸ 물품동선관리 ▸ 창고별 재고현황」 하나만 남는다.
           되살리려면 아래 한 줄의 주석을 풀면 된다(panel-whStock 은 그대로 있다) :
           <a class="mi" data-key="whStock" onclick="logiFrame('whStock','${pageContext.request.contextPath}/prod/whStock.do', this)"><span class="ic">🏬</span>창고별 재고현황</a> --%>
      <%-- 출고재고현황 (2026-09-03 신설) — 년월×품목 출고량 + 현재고. iframe 화면(stockOutMonth.jsp).
           ★메뉴와 아래 panel-stockOutMonth 는 짝이다 — 하나만 넣으면 눌러도 아무 일이 없다. --%>
      <a class="mi" data-key="stockOutMonth" onclick="logiFrame('stockOutMonth','${pageContext.request.contextPath}/prod/stockOutMonth.do', this)"><span class="ic">📦</span>월별 출고현황</a>
      <%-- 출고 일마감 — 맨 위(납기 묶음)에 있다가 월별 출고현황 밑으로 (2026-12-14 사용자 「출고일마감을 월별출고현황 밑으로」) --%>
      <a class="mi" data-key="dayClose" onclick="logiFrame('dayClose','${pageContext.request.contextPath}/mangr/dayClose.do', this)"><span class="ic">🔒</span>출고 일마감</a>
      <%-- 재고내용분석 (옛 이름 재고흐름조회 — 같은 날 사용자 「재고흐름조회 --> 재고내용분석 으로」) (2026-11-19 사용자 「재고관리에서 재고흐름이 이상한 것 확인해서 조회할 수 있게 재고흐름조회 메뉴 추가로」) — 현재고 음수·입고 없이 출고·과거 음수·조정 잦음·장기 무출고를 찾는다. 조회 전용. iframe 화면(prod/stockFlow.jsp, panel-stockFlow) --%>
      <a class="mi" data-key="stockFlow" onclick="logiFrame('stockFlow','${pageContext.request.contextPath}/prod/stockFlow.do', this)"><span class="ic">🔎</span>재고내용분석</a>
      <%-- 비용 등록 (2026-09-16 P2-e) — 달마다 비용(직송 택배 운임 자동 + 수기 항목). 마감현황·이력의 순마진 = 매출총이익 − 비용. iframe 화면(expenseReg.jsp) --%>
      <%-- ★총괄관리자(TBL_USER_MST.MAIN_GU='1', 세션 s_main_gu)만 (2026-09-17 「로그인 정보 총괄 아니면 비용등록·회사/사용자관리 안 보이게」).
           서버도 /mangr/expenseReg.do·expenseSave·expenseDtlSave·expenseItemSave 에서 같은 조건으로 막는다(직접 URL 차단). --%>
      <% if ("1".equals(String.valueOf(session.getAttribute("s_main_gu")).trim())) { %>
      <%-- 비용 등록은 「경영자관리」 주메뉴로 옮겼다 (2026-11-20) — 아래 sub-ceomng. 원가 관리는 여기 그대로(총괄관리자만) --%>
      <%-- 원가 관리 (2026-09-21 「비용 등록까지 해서 … 전체 원가관리」) — 회사 전체 달별 매출·매입원가·비용·순이익. 비용 등록과 같이 총괄관리자만. iframe 화면(mangr/costMng.jsp, panel-costMng) --%>
      <a class="mi" data-key="costMng" onclick="logiFrame('costMng','${pageContext.request.contextPath}/mangr/costMng.do', this)"><span class="ic">📊</span>원가 관리</a>
      <% } %>
      <%-- 재고 일괄조정 — 2026-08-20 잠깐 내렸다가 사용자 요청으로 되살림(입구는 여기 하나) --%>
      <%-- 재고 변동 확인 (2026-11-26) — 손으로 넣은 매입·판매 전표를 재고 담당자가 확인·재고에서 제외. iframe 화면(prod/stockChk.jsp, panel-stockChk) · 배지 = 미확인 건수(emp-badge.js) --%><a class="mi" data-key="stockChk" onclick="logiFrame('stockChk','${pageContext.request.contextPath}/prod/stockChk.do', this)"><span class="ic">🔎</span>재고 변동 확인<span class="emp-badge" id="stkChkBadge" style="display:none"></span></a><a class="mi" data-key="stockAdj" onclick="logiFrame('stockAdj','${pageContext.request.contextPath}/prod/stockAdj.do', this)"><span class="ic">🧮</span>재고 일괄조정<span class="emp-badge" id="adjReqBadge" style="display:none"></span></a><a class="mi" data-key="subStockFix" onclick="logiFrame('subStockFix','${pageContext.request.contextPath}/prod/subStockFix.do', this)" title="주코드에 매칭된 서브코드에 남은 재고 정리 — 서브코드로 잡힌 매입은 매입등록으로, 남은 재고는 0으로(2026-09-13)"><span class="ic">🧹</span>서브코드 재고 정리</a>
      <%-- 품목코드(매핑) — 기준정보에 있다가 재고 관리 맨 아래로 옮김(2026-08-01 요청).
           매핑이 안 되면 그 품목이 재고에서 빠지므로, 재고를 보다가 바로 갈 수 있는 자리가 맞다. --%>
      <a class="mi" data-key="xrefAudit" onclick="logiGo('xrefAudit', this); xaLoad();"><span class="ic">🔗</span>품목코드(매핑)</a>
      <%-- 재고마감 — 재고 관리 맨 밑으로 (2026-12-14 사용자 「재고마감을 재고관리에서 제일 밑으로」) --%>
      <a class="mi" data-key="closeStock" onclick="logiGo('closeStock', this)"><span class="ic">📒</span>재고마감</a>
    </div>

    <%-- ★창고별재고관리 (옛 「부가·예정관리 ▸ 물품동선관리」) — 2026-12-16 사용자 「물품동선관리를 창고별재고관리로 하고 재고관리·직원관리 중간에 메뉴이동」.
         업무 설명서 밑(맨 뒤)에 있던 것을 재고 관리 바로 밑으로. data-sub(goods)·메뉴 줄·패널은 그대로 — 이름과 자리만. --%>
    <div class="grp">창고별재고관리</div>
    <a class="mi has-sub" data-sub="goods" onclick="logiToggleSub('goods', this)"><span class="ic">🏬</span>창고별재고관리<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-goods">
      <%-- ★데모 메뉴 넷을 뺐다 (2026-12-16 사용자 「창고별 재고관리 하고 작업내용외는 제거」) — 「창고 / 로케이션」(base) · 「입고등록 (창고선정)」(inbound) ·
           「재고 / 위치 조회」(locate) · 「출고지시 (위치→출고)」(outbound). 숫자를 박아 둔 예시 화면이라 실제 창고(본사 1A …)와 어긋난다.
           패널(panel-base·inbound·locate·outbound)과 스크립트는 그대로 두었다 — 되살리려면 메뉴 줄만 다시 넣으면 된다(git 이력).
           남은 것 = 실제로 쓰는 「창고 관리」·「창고별 재고현황」 둘 → 머리 이름의 「(예정·데모)」 꼬리표도 뗐다. --%>
      <%-- 창고 관리는 「기준정보관리」 묶음으로 옮겼다 (2026-12-16 사용자 「창고관리는 기준 정보로 이동」) — 여기 있던 자리 --%>
      <%-- 2026-09-16 : 데모(제1·2·3창고 숫자 박아 둔 panel-stock)가 아니라 진짜 화면(whStock)으로 — 재고 관리 메뉴와 같은 곳 --%>
      <a class="mi" data-key="whStock"  onclick="logiFrame('whStock','${pageContext.request.contextPath}/prod/whStock.do', this)"><span class="ic">📊</span>창고별 재고현황</a><%-- 창고별 입고현황 메뉴 내림(2026-12-18) : <a class="mi" data-key="whIn" onclick="logiFrame('whIn','${pageContext.request.contextPath}/prod/whIn.do', this)"><span class="ic">📥</span>창고별 입고현황</a> --%><%-- 창고이동관리 메뉴는 내렸다(2026-12-18 「창고별재고현황 하단에 기능구현 · 창고이동관리는 제거」) — 화면(whMove.do)·패널은 남아 있다 --%><%-- 창고별 입고현황 (2026-12-17 사용자 「창고별 입고현황 메뉴추가」) — 줄 수를 늘리지 않으려고 같은 줄에 --%>
    </div>

    <%-- 직원 소통 (2026-09-22 신설) — 직원 공지사항(관리자 작성·전원 읽기) · 직원 메신저(1:1 + 그룹, 글만).
         iframe 화면(mangr/empNotice.jsp · empMsg.jsp) — 아래 panel-empNotice · panel-empMsg 와 짝.
         메뉴 옆 빨간 배지(.emp-badge) = 안 읽은 수 — asset/js/emp-badge.js 가 30초마다 /emp/badge.do 에 묻는다(이 JSP 엔 스크립트를 넣지 않는다 — 65535 한도).
         화면(iframe)이 읽음 처리한 뒤 parent.konetEmpBadge() 로 바로 갱신한다. 모바일 앱(9072)은 아직 없다(웹 먼저). --%>
    <div class="grp">직원관리</div>
    <%-- 직원관리 주메뉴 + 서브메뉴 (2026-10-21 사용자 「직원관리 주메뉴에 서브메뉴로 처리해줘」) — 매출 관리·매입 관리와 같은 접이식.
         주메뉴 옆 배지(empGrpBadge) = 공지 + 메신저 안 읽은 수 합 — 접혀 있어도 보이게(asset/js/emp-badge.js 가 같이 칠한다) --%>
    <a class="mi has-sub" data-sub="emp" onclick="logiToggleSub('emp', this)"><span class="ic">🙋</span>직원관리<span class="emp-badge" id="empGrpBadge" style="display:none"></span><span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-emp">
      <a class="mi" data-key="empNotice" onclick="logiFrame('empNotice','${pageContext.request.contextPath}/emp/notice.do', this)"><span class="ic">📢</span>직원 공지사항<span class="emp-badge" id="empNoticeBadge" style="display:none"></span></a>
      <a class="mi" data-key="empMsg" onclick="logiFrame('empMsg','${pageContext.request.contextPath}/emp/msg.do', this)"><span class="ic">💬</span>직원 메신저<span class="emp-badge" id="empMsgBadge" style="display:none"></span></a>
      <a class="mi" data-key="empWorkLog" onclick="logiFrame('empWorkLog','${pageContext.request.contextPath}/emp/workLog.do', this)" title="메신저에 올린 업무일지(「11/6」 날짜 줄 + 번호 줄)를 직원 × 날짜 격자로 — 읽기 전용(2026-11-08)"><span class="ic">📋</span>직원 업무일지</a>
      <%-- 직원 휴가 관리 (2026-10-21 사용자 「연차·월차·반차·병가 구분으로 직원별 휴가 관리, 달력·현황·엑셀」) — iframe 화면(mangr/leaveMng.jsp, panel-leaveMng). 표 = docs/sql/20261021_leave.sql --%>
      <a class="mi" data-key="leaveMng" onclick="logiFrame('leaveMng','${pageContext.request.contextPath}/mangr/leaveMng.do', this)"><span class="ic">🏖</span>직원 휴가 관리<span class="emp-badge" id="empLeaveBadge" style="display:none" title="오늘 휴가자"></span></a>
      <%-- (2026-12-09 사용자 「하단 공지도 제거 (공지띠켜기/끄기메뉴도 제거)」) 「📢 공지 띠 켜기/끄기」 메뉴를 뺐다 — 띠 자체가 없어졌다. 공지는 「공지사항」 화면의 공지사항 탭 · 우측 직원 소통 패널에서 본다 --%>
    </div>

    <%-- 경영자관리 (2026-11-20 사용자 「경영자관리 주메뉴에 서브메뉴로 대표자일정, 비용등록, 종합실적을 분리해서 구성 — 총괄관리자만 보는 메뉴」) —
         ★총괄관리자(s_main_gu 1)만 — 묶음 이름·주메뉴·서브메뉴를 통째로 가린다. 서버도 화면마다 같은 조건으로 막는다
         (/mangr/ceoSched*.do = leaveAdmin · expenseReg.do·expenseSave 등 · perfSummary.do·perfInit.do·perfData.do = isChief).
         옮겨 온 곳 : 대표자 일정 = 따로 있던 묶음(2026-11-19) · 비용 등록 = 재고 관리(2026-09-16) · 종합 실적 = 정보 현황(2026-11-11). data-key·패널(panel-ceoSched·expenseReg·perfSummary)은 그대로.
         주메뉴 옆 배지(ceoGrpBadge) = 날짜 지난 미완료 일정 수 — 접혀 있어도 보이게(asset/js/emp-badge.js 가 ceoLateBadge 와 같이 칠한다).
         원가 관리(costMng)는 요청에 없어 재고 관리에 그대로 둔다. --%>
    <% if ("1".equals(String.valueOf(session.getAttribute("s_main_gu")).trim())) { %>
    <div class="grp">경영자관리</div>
    <a class="mi has-sub" data-sub="ceomng" onclick="logiToggleSub('ceomng', this)" title="총괄관리자만 보이는 메뉴"><span class="ic">👔</span>경영자관리<span class="emp-badge" id="ceoGrpBadge" style="display:none"></span><span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-ceomng">
      <a class="mi" data-key="ceoSched" onclick="logiFrame('ceoSched','${pageContext.request.contextPath}/mangr/ceoSched.do', this)" title="대표자 일정 등록 · 완료 체크 — 총괄관리자만 보입니다"><span class="ic">🗓</span>대표자 일정<span class="emp-badge" id="ceoLateBadge" style="display:none"></span></a>
      <a class="mi" data-key="expenseReg" onclick="logiFrame('expenseReg','${pageContext.request.contextPath}/mangr/expenseReg.do', this)"><span class="ic">💸</span>비용 등록</a>
      <a class="mi" data-key="perfSummary" onclick="logiFrame('perfSummary','${pageContext.request.contextPath}/mangr/perfSummary.do', this)"><span class="ic">📊</span>종합 실적</a>
    </div>
    <% } %>

    <div class="grp">정보 현황</div>
    <a class="mi has-sub" data-sub="infomng" onclick="logiToggleSub('infomng', this)"><span class="ic">📈</span>정보 현황<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-infomng">
      <%-- 진행 현황 (2026-10-06 사용자 「발주리스트등록·발주서등록·매입전환 / 견적 등록·제출·채택·판매등록 진행 상황」 → 「정보현황 메뉴에 추가」). iframe 화면(mangr/pipeline.jsp) — 아래 panel-pipeline 이 짝.
           [2026-12-08] 하루 사이 왕복 : 「메뉴 상단 대시보드 위치에 · 이미지 컨셉으로」로 사이드바 맨 위 「대시보드」가 됐다가, 같은 날 「정보현황에 진행상황으로 원위치 · 수정사항은 그대로」로 «자리와 이름만» 돌아왔다.
           ★화면 내용(요약 카드·그래프·오늘 처리할 업무·줄을 누르면 아래 목록)은 그대로다. 다시 맨 위로 올리자는 얘기가 나오면 이 왕복부터 볼 것.
           ★처음 뜨는 화면은 «모두 납기출고현황표» — 그날 낮 「마스터는 대시보드가 먼저 뜨게」로 총괄관리자만 이 화면이 먼저 뜨게 했다가(data-home + 셸 「첫 화면」 스크립트),
             원위치 뒤 「첫 화면도 예전처럼 납기출고현황표로 되돌려줘」로 둘 다 지웠다. 커밋된 적 없는 코드라 git 이력에는 없다 — 되살리는 법은 CLAUDE.md 2026-12-08 「원위치」 절 --%>
      <a class="mi" data-key="pipeline" onclick="logiFrame('pipeline','${pageContext.request.contextPath}/mangr/pipeline.do', this)"><span class="ic">🔄</span>진행 현황</a>
      <%-- 매입/판매 등록현황 (2026-11-24 사용자 「매입등록·판매등록을 통한 내용 — 거래처별·일자별 판매·매입 내역」) — iframe 화면(mangr/trxStat.jsp) · 아래 panel-trxStat 이 짝 --%>
      <a class="mi" data-key="trxStat" onclick="logiFrame('trxStat','${pageContext.request.contextPath}/mangr/trxStat.do', this)"><span class="ic">🧮</span>매입/판매 등록현황</a>
      <%-- 종합 실적은 「경영자관리」 주메뉴로 옮겼다 (2026-11-20 사용자 「경영자관리 주메뉴에 서브메뉴로 대표자일정·비용등록·종합실적」) — 위 sub-ceomng --%>
      <a class="mi" data-key="closeStatus" onclick="logiGo('closeStatus', this)"><span class="ic">📊</span>마감현황(월계표)</a>
      <a class="mi" data-key="closeHist"   onclick="logiGo('closeHist', this); closeHistLoad();"><span class="ic">📅</span>월별 마감이력</a>
      <%-- 이익현황 (2026-09-28 고객 요청) — ★탭이 아니라 <메뉴 3개>(사용자 「탭으로 하지 말고 메뉴로 추가」).
           화면은 profitStat.jsp 하나이고 gb 로 어느 표인지 정한다(셈이 한 곳에 있어야 세 화면 합계가 어긋나지 않는다).
           ⚠logiFrame 은 이미 뜬 iframe 의 src 를 유지하므로 <메뉴마다 제 패널>이 있어야 한다(키를 공유하면 처음 연 표만 계속 보인다). --%>
      <%-- ★주메뉴 3 · 서브메뉴 2씩 (2026-12-15 사용자 「거래처별 이익(기간별이익, 월별이익) · 상품별 이익(기간별이익, 월별이익) · 거래처별 상품별 이익(기간별이익, 월별이익) 주메뉴, 서브메뉴로」)
           — 같은 날 월별 메뉴 셋이 생겨 한 줄로 늘어놓으니 여섯 줄이 됐다. 2단 묶음은 「거래처 발주 등록」과 같은 방식(.sub-menu 안의 .sub-menu).
           ★서브 이름(기간별이익·월별이익)이 셋 다 같으므로 **data-favnm 에 종전의 긴 이름**을 둔다 — 자주 쓰는 메뉴 칩·사용 횟수·메뉴 검색 설명(DESC)이 이 값으로 가른다(favLabel · menu-search.js).
           키(profitVen·VM·Prod·PM·VP·VPM)·패널·gb(1·4·2·5·3·6)는 그대로. --%>
      <a class="mi has-sub" data-sub="pfVen" onclick="logiToggleSub('pfVen', this)"><span class="ic">💹</span>거래처별 이익<span class="caret">▶</span></a>
      <div class="sub-menu" id="sub-pfVen">
        <a class="mi" data-key="profitVen" data-favnm="거래처별 기간이익" onclick="logiFrame('profitVen','${pageContext.request.contextPath}/mangr/profitStat.do?gb=1', this)"><span class="ic">📆</span>기간별이익</a>
        <a class="mi" data-key="profitVM" data-favnm="거래처별 월별 이익" onclick="logiFrame('profitVM','${pageContext.request.contextPath}/mangr/profitStat.do?gb=4', this)"><span class="ic">🗓️</span>월별이익</a>
      </div><%-- /sub-pfVen --%>
      <a class="mi has-sub" data-sub="pfProd" onclick="logiToggleSub('pfProd', this)"><span class="ic">📦</span>상품별 이익<span class="caret">▶</span></a>
      <div class="sub-menu" id="sub-pfProd">
        <a class="mi" data-key="profitProd" data-favnm="상품별 이익" onclick="logiFrame('profitProd','${pageContext.request.contextPath}/mangr/profitStat.do?gb=2', this)"><span class="ic">📆</span>기간별이익</a>
        <a class="mi" data-key="profitPM" data-favnm="상품별 월별 이익" onclick="logiFrame('profitPM','${pageContext.request.contextPath}/mangr/profitStat.do?gb=5', this)"><span class="ic">🗓️</span>월별이익</a>
      </div><%-- /sub-pfProd --%>
      <a class="mi has-sub" data-sub="pfVP" onclick="logiToggleSub('pfVP', this)"><span class="ic">🧾</span>거래처별 상품별 이익<span class="caret">▶</span></a>
      <div class="sub-menu" id="sub-pfVP">
        <a class="mi" data-key="profitVP" data-favnm="거래처별 상품별 이익" onclick="logiFrame('profitVP','${pageContext.request.contextPath}/mangr/profitStat.do?gb=3', this)"><span class="ic">📆</span>기간별이익</a>
        <a class="mi" data-key="profitVPM" data-favnm="거래처별 상품별 월별 이익" onclick="logiFrame('profitVPM','${pageContext.request.contextPath}/mangr/profitStat.do?gb=6', this)"><span class="ic">🗓️</span>월별이익</a>
      </div><%-- /sub-pfVP --%>
      <%-- 사진함 (2026-11-26 사용자 「모바일에서 찍은 사진을 한꺼번에 PC 에서」 → 같은 날 「정보현황 제일 밑에」 — 처음엔 직원관리) — 모바일 앱(📷 사진)이 올린 사진을 날짜별로 · iframe 화면(mangr/photoBox.jsp) · 아래 panel-photoBox 와 짝. 표 = docs/sql/20261126_photo.sql · 1개월 보관 --%>
      <a class="mi" data-key="photoBox" onclick="logiFrame('photoBox','${pageContext.request.contextPath}/photo/photoBox.do', this)" title="모바일 앱 📷 사진에서 올린 사진 — 날짜별 모음 · 크게 보기 · 여러 장 ZIP (1개월 보관)"><span class="ic">🖼</span>사진함</a>
    </div>

    <%-- 원장관리 (2026-07-26 요청) — 정보 현황 안에 있던 두 화면을 별도 그룹으로 분리.
         둘 다 '전표(TBL_SETTLE_TRX·매입/판매 전표) + 정산서' 라는 같은 원천을 보는 짝이라 묶어 둔다.
         거래처별 채권·채무 = 잔액(누계) / 일계장 = 하루치 발생 + 전일잔액.
         ※ 이름은 처음 '채권·채무 관리' → 사용자 제안으로 '원장관리'. 재고의 수불원장(TBL_STOCK_LEDGER)과는 다른 뜻이니
           이 그룹에 재고 관련 화면을 넣지 말 것(여기는 거래처 금액 장부). --%>
    <div class="grp">원장관리</div>
    <a class="mi has-sub" data-sub="ledgermng" onclick="logiToggleSub('ledgermng', this)"><span class="ic">📚</span>원장관리<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-ledgermng">
      <a class="mi" data-key="daybook" onclick="logiFrame('daybook','${pageContext.request.contextPath}/mangr/dayBook.do', this)"><span class="ic">📒</span>일계장</a>
      <a class="mi" data-key="custbal" onclick="logiFrame('custbal','${pageContext.request.contextPath}/mangr/custBalance.do', this)"><span class="ic">💳</span>거래처별 채권·채무</a>
    </div>

    <%-- 세금계산서 (2026-11-27 사용자 「홀세일처럼 매출계산서, 매입계산서 (전자세금계산서 연동)」 → 「화면부터 먼저」) — 메뉴 이름·순서는 홀세일과 같게.
         화면 둘을 메뉴마다 다른 첫 값으로 연다 : 생성 = /tax/billMake.do?gb=S|P(mangr/taxBillMake.jsp) · 확정·발행·내역 = /tax/billList.do?mode=…&gb=…(mangr/taxBillList.jsp).
         ⚠logiFrame 은 이미 뜬 iframe 을 유지하므로 메뉴마다 제 패널(아래 panel-tax*)이 있어야 한다. 표 = docs/sql/20261127_taxbill.sql.
         국세청 전송(전자 발행)은 중계업체 계약 뒤 — 「전자세금계산서 발행」 화면의 [전자 발행] 은 지금 안내만 띄운다.
         ★[2026-11-27] 메뉴 숨김 — 사용자 「다음주 협의 후 오픈, 일단 메뉴 히든」. 열 때는 아래 TAX_MENU_OPEN 을 true 로(화면·서버·패널은 그대로 있다). --%>
    <% boolean TAX_MENU_OPEN = false; if (TAX_MENU_OPEN) { %>
    <div class="grp">세금계산서</div>
    <a class="mi has-sub" data-sub="taxsale" onclick="logiToggleSub('taxsale', this)"><span class="ic">🧾</span>매출 계산서<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-taxsale">
      <a class="mi" data-key="taxMakeS"  onclick="logiFrame('taxMakeS','${pageContext.request.contextPath}/tax/billMake.do?gb=S', this)"><span class="ic">📝</span>매출 계산서 생성</a>
      <a class="mi" data-key="taxCfmS"   onclick="logiFrame('taxCfmS','${pageContext.request.contextPath}/tax/billList.do?mode=cfm&gb=S', this)"><span class="ic">✔</span>매출 계산서 확정</a>
      <a class="mi" data-key="taxIssueS" onclick="logiFrame('taxIssueS','${pageContext.request.contextPath}/tax/billList.do?mode=issue&gb=S', this)"><span class="ic">📨</span>전자세금계산서 발행</a>
      <a class="mi" data-key="taxHistS"  onclick="logiFrame('taxHistS','${pageContext.request.contextPath}/tax/billList.do?mode=hist&gb=S', this)"><span class="ic">📜</span>전자세금계산서 발행 내역</a>
    </div>
    <a class="mi has-sub" data-sub="taxpurch" onclick="logiToggleSub('taxpurch', this)"><span class="ic">📥</span>매입 계산서<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-taxpurch">
      <a class="mi" data-key="taxMakeP"  onclick="logiFrame('taxMakeP','${pageContext.request.contextPath}/tax/billMake.do?gb=P', this)"><span class="ic">📝</span>매입 계산서 생성</a>
      <a class="mi" data-key="taxCfmP"   onclick="logiFrame('taxCfmP','${pageContext.request.contextPath}/tax/billList.do?mode=cfm&gb=P', this)"><span class="ic">✔</span>매입 계산서 확정</a>
      <a class="mi" data-key="taxHistA"  onclick="logiFrame('taxHistA','${pageContext.request.contextPath}/tax/billList.do?mode=hist&gb=A', this)"><span class="ic">🔎</span>매출&amp;매입 계산서 발행 조회</a>
    </div>
    <% } %>

    <div class="grp">기준정보</div>
    <%-- 상품코드등록 (2026-08-01 요청) — 상품(품목)관리와 같은 마스터(TBL_PROD_MST)를 보는 등록 전용 화면.
         이력/재고 패널 없이 목록+등록만. 서식은 매입/매출 거래처 관리와 동일(버튼 상단 공통 · 그리드에 수정/삭제 없음).
         ★2026-08-02 사용자 요청으로 상품(품목)관리보다 위로 — 코드 등록·정리가 먼저 들어가는 화면이다. --%>
    <a class="mi" data-key="prodcd" onclick="logiFrame('prodcd','${pageContext.request.contextPath}/prod/prodcd.do', this)"><span class="ic">🏷️</span>상품코드등록</a>
    <%-- 상품(품목)관리는 아래 「기준정보관리」 서브메뉴 맨 위로 옮겼다 (2026-12-08 사용자 「상품(품목)관리는 기준정보관리에 넣어줘요」) — 여기 있던 자리. 상품코드등록은 그대로 바깥 --%>
    <%-- 거래처 매칭코드는 별도 메뉴로 두지 않는다(2026-08-01 확정) — 상품코드등록 화면 하단에 붙였다.
         자료가 구두·문서로 오고 진입이 언제나 '우리 상품이 먼저' 라, 상품을 고른 자리에서 바로 붙이는 게 맞다. --%>
    <%-- 품목코드(매핑)은 재고 관리 그룹으로 옮겼다(2026-08-01) — 여기 있던 자리 --%>
    <a class="mi has-sub" data-sub="baseinfo" onclick="logiToggleSub('baseinfo', this)"><span class="ic">📂</span>기준정보관리<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-baseinfo">
      <%-- 상품(품목)관리 (2026-12-08 바깥 줄에서 옮겨 옴) — data-key·화면·패널은 그대로라 자주 쓰는 메뉴·메뉴 검색·메뉴 이름으로 찾는 것(자주 쓰는 메뉴·메뉴 검색)이 그대로 먹는다. 자주 쓰는 메뉴로 열면 이 묶음이 저절로 펼쳐진다(favRun) --%>
      <a class="mi" data-key="prodmst" onclick="logiFrame('prodmst','${pageContext.request.contextPath}/prod/prodmst.do', this)"><span class="ic">📦</span>상품(품목)관리</a>
      <a class="mi" data-key="vendor"  onclick="logiFrame('vendor','${pageContext.request.contextPath}/mangr/vendorMng.do', this)"><span class="ic">🧾</span>매입/매출 거래처</a>
      <a class="mi" data-key="client"  onclick="logiFrame('client','${pageContext.request.contextPath}/mangr/clientMng.do', this)"><span class="ic">🤝</span>거래처관리(사업장)</a>
      <%-- 거래처 통합(수금 묶음) (2026-11-05 사용자 「우리푸드·샐러드 플러스 입금은 통합 — 기준정보 설정으로」) — 회사 설정 custGrp. 수금등록 미수 현황·현잔고가 통합으로 --%>
      <a class="mi" data-key="custGrp" onclick="logiFrame('custGrp','${pageContext.request.contextPath}/mangr/custGrp.do', this)"><span class="ic">🔗</span>거래처 통합(수금 묶음)</a>
      <%-- 회사 정보 수정 (2026-09-11) = <모든 회사>가 자기 회사 정보·도장·기능·거래명세서 인쇄 옵션을 고친다.
           관리자 전용 「회사/사용자 관리」와 별개 — 서버는 세션 회사코드로만 읽고 쓴다. --%>
      <a class="mi" data-key="compinfo" onclick="logiFrame('compinfo','${pageContext.request.contextPath}/mangr/compInfo.do', this)"><span class="ic">🏷</span>회사 정보 수정</a>
      <%-- 창고 관리 — 창고 마스터(TBL_WH_MST: 이름·기본창고·차례·사용) + 창고 이동 + 출고장 → 창고 매핑(2단계). ★매핑을 저장하는 자리라 이 줄이 없으면 2단계를 손볼 길이 없다.
           iframe 화면(prod/whMng.jsp · panel-whMng). 2026-09-16 에 이 묶음에서 빼 「창고별재고관리」(옛 물품동선관리)에 두었다가
           2026-12-16 사용자 「창고관리는 기준 정보로 이동」으로 되돌렸다 — data-key·주소·패널은 그대로, 자리만 --%>
      <a class="mi" data-key="whMng" onclick="logiFrame('whMng','${pageContext.request.contextPath}/prod/whMng.do', this)"><span class="ic">🏬</span>창고 관리</a>
      <%-- 회사/사용자 관리 + 공통코드 관리 = 관리자 회사(TBL_COMP_MST.COMMST_YN='Y')만 노출 (2026-07-31).
           서버측도 /mangr/compcd.do · /base/commcd.do 에서 s_admin_yn 가드로 직접 URL 접근 차단. --%>
      <%-- ★회사/사용자 관리는 관리자 회사 + 총괄관리자(s_main_gu='1') 둘 다여야 (2026-09-17). 공통코드 관리는 종전대로 관리자 회사 --%>
      <% if ("Y".equals(session.getAttribute("s_admin_yn")) && "1".equals(String.valueOf(session.getAttribute("s_main_gu")).trim())) { %>
      <a class="mi" data-key="compcd" onclick="logiFrame('compcd','${pageContext.request.contextPath}/mangr/compcd.do', this)"><span class="ic">🏢</span>회사/사용자 관리</a><%-- 로그인 이력 메뉴 내림(2026-12-28 사용자 요청) — 기록(TBL_LOGIN_HIS)·화면(/mangr/loginLog.do)은 그대로 --%>
      <% } %>
      <%-- ★공통코드 관리도 관리자 회사 + 총괄관리자 둘 다여야 (2026-09-21 「공통코드도 총괄관리자만 보이게」). 서버도 /base/commcd.do 와 저장·삭제 6개에서 막는다 --%>
      <% if ("Y".equals(session.getAttribute("s_admin_yn")) && "1".equals(String.valueOf(session.getAttribute("s_main_gu")).trim())) { %>
      <a class="mi" data-key="codecd" onclick="logiFrame('codecd','${pageContext.request.contextPath}/base/commcd.do', this)"><span class="ic">🧩</span>공통코드 관리</a>
      <% } %>
    </div>

    <%-- 물품동선관리(부가·예정관리)는 업무 설명서 밑으로 옮겼다(2026-09-22 사용자 요청) — 아래 「도움말」 묶음 뒤 --%>
    <%-- 카톡 업무 (2026-12-03) — 카톡 내보내기 파일을 올려 주문·문의·문제 건으로 관리. iframe 화면(mangr/talkBoard.jsp, panel-talkBoard). 표 = docs/sql/20261203_talk.sql · 배지 = 접수+처리중 건수(emp-badge.js).
         처음엔 「직원관리」 서브메뉴였다 → 같은 날 사용자 「카톡업무는 별도메뉴로 견적서관리 위에」 → 따로 묶음으로 견적서 바로 위. data-key·패널은 그대로 --%>
    <div class="grp">카톡 업무</div>
    <a class="mi" data-key="talkBoard" onclick="logiFrame('talkBoard','${pageContext.request.contextPath}/talk/board.do', this)" title="카톡 대화 내보내기 파일을 올려 주문·문의·문제 건으로 관리합니다"><span class="ic">🗂</span>카톡 업무 대장<span class="emp-badge" id="talkBadge" style="display:none"></span></a>
    <%-- 회사 메일 (2026-12-30 사용자 「물류에 회사 메일 메뉴 추가」) — 가비아 하이웍스 웹메일(konet@kotline.co.kr)을 새 탭으로. 로그인은 하이웍스에서 따로(안 돼 있으면 로그인 화면 → 메일함). ★코네트 전용 로그인 주소(login…/kotline.co.kr?loginUrl=)로 열면 로그인돼 있어도 암호를 또 물어 메일함 주소로 바로 연다.
         우리 화면(panel)이 아니라 바깥 사이트라 logiFrame 을 쓰지 않는다. 여는 함수 konetMailOpen = menu-search.js (이미 연 메일함 탭이 있으면 그 탭으로) --%>
    <a class="mi" data-key="coMail" onclick="konetMailOpen()" title="회사 메일(하이웍스)을 새 창으로 엽니다 — 로그인은 하이웍스에서 따로 합니다"><span class="ic">📧</span>회사 메일</a>
    <div class="grp">견적서</div>
    <%-- 견적서관리 (2026-09-17 — 사용자 「메뉴 원래 견적서관리로 이동」) : 「견적서 목록」이 실제 화면(mangr/quoteMng.jsp, panel-quoteMng). 작성·출력은 아직 예정. --%>
    <a class="mi has-sub" data-sub="quote" onclick="logiToggleSub('quote', this)"><span class="ic">📝</span>견적서관리<span class="caret">▶</span></a>
    <div class="sub-menu" id="sub-quote">
      <a class="mi" data-key="quoteMng" onclick="logiFrame('quoteMng','${pageContext.request.contextPath}/mangr/quoteMng.do', this)"><span class="ic">📄</span>견적서 목록</a>
      <%-- 견적서 작성 (2026-09-17) — 새로 쓰거나(수정은 목록 [✏]) 저장 · 출력. iframe 화면(mangr/quoteEdit.jsp, panel-quoteEdit) --%>
      <a class="mi" data-key="quoteEdit" onclick="logiFrame('quoteEdit','${pageContext.request.contextPath}/mangr/quoteEdit.do', this)"><span class="ic">🧾</span>견적서 작성</a><a class="mi" data-key="boxInfo" onclick="logiFrame('boxInfo','${pageContext.request.contextPath}/mangr/boxInfo.do', this)" title="품목별 박스 기본 정보(이미지·입수·중량·체적) — 견적서 엑셀로 거래처 양식(소모품 기본 정보) 만들기 (2027-01-01)"><span class="ic">📦</span>박스 기본 정보</a>
      <%-- 원가·마진 계산 — 메뉴 내림 (2026-09-17 「견적서 작성에서 품명 연관으로 · 메뉴에서는 없애고」). 계산은 견적서 작성 품목 줄의 [🧮] 로.
           화면(costCalc.jsp)·엔드포인트(costCalc.do)·panel-costCalc 는 그대로 — 되살리려면 아래 주석만 풀 것. 자주쓰는메뉴 칩은 favRun 실패 분기가 스스로 내린다.
      <a class="mi" data-key="costCalc" onclick="logiFrame('costCalc','${pageContext.request.contextPath}/mangr/costCalc.do', this)"><span class="ic">🧮</span>원가·마진 계산</a> --%>
      <%-- 견적서 출력 메뉴는 뺐다(2026-09-17 「메뉴 중복 정리」) — 목록 화면과 같은 화면이었다. 인쇄·엑셀은 목록 줄의 [🖨]·[📥 엑셀], 작성 화면의 [🖨 출력]·[📥 엑셀] --%>
    </div>
    <%-- ★[2026-09-09 사용자 요청] 「💬 카카오톡관리」(메시지 발송·발송 이력·문자 템플릿 관리) 메뉴 삭제.
         메뉴만 뺀 것 — 업무설명서(panel-guide)의 '예정 기능' 문구는 그대로 둔다. --%>

    <div class="grp">도움말</div>
    <a class="mi" data-key="guide" onclick="logiGo('guide', this)"><span class="ic">📖</span>업무 설명서</a>


    <%-- 로그아웃 — 메뉴 맨 하단 (2026-07-31 요청, 같은 날 "조금 아래로" 요청으로 위 여백 추가).
         확인 후 /user/loginOutAct.do(세션 invalidate → 로그인 화면) --%>
    <a class="mi" style="margin-top:26px" onclick="logiLogout()"><span class="ic">🚪</span>로그아웃</a>
  </nav>

  <!-- ───────────── 우측 콘텐츠 ───────────── -->
  <main class="logi-main">

    <%-- ══ 상단 공통 영역 — 자주 쓰는 메뉴 (2026-08-04 요청) ═══════════════════
         · 어느 화면을 열어도 항상 같은 자리(맨 위)에 있다. 화면을 내려도 따라온다(sticky).
         · 쌓이는 법 : 메뉴를 여는 대로 <빈 자리에> 차곡차곡 담긴다. 최대 7개.
         · ★7개가 차면 그대로 고정 — 새 메뉴가 옛 메뉴를 밀어내지 않는다(2026-08-05 요청).
                       바꾸려면 칩의 ✕ 로 <직접> 내려야 한다. 첫 진입 기본값(자동셋팅)도 없다 — 빈 줄로 시작.
         · 실행      : 원래 메뉴의 onclick 을 그대로 부른다 — 화면 여는 방법이 두 벌이 되지 않게. --%>
    <div id="favBar">
      <%-- 좌측 메뉴 접기·펼치기 (2026-08-05 요청) — 글자·아이콘은 logiSideFoldSet 이 상태에 맞춰 바꾼다.
           이 줄에 두는 이유 : 어느 화면에서도 늘 같은 자리(맨 위·맨 앞)에 있어 접어 둔 뒤에도 찾기 쉽다. --%>
      <button id="sideFoldBtn" type="button" onclick="logiSideFoldToggle()"
              title="좌측 메뉴를 접어 본문을 넓게 씁니다"><span class="fi">◀</span>메뉴 접기</button>
      <span class="ft">⭐ 자주 쓰는 메뉴 <span id="favCnt"></span></span>
      <div id="favList"></div>
      <span id="favHint">메뉴를 쓰시면 여기에 <b>쓴 순서대로</b> 쌓입니다 — 최대 7개 (한 번 담기면 <b>✕ 로 내리기 전까지 고정</b>)</span>
      <span id="favClearBtn" title="전부 비웁니다" onclick="favClear()">✕ 비우기</span>
      <%-- 사용자 전환 (2026-12-08 사용자 「로그아웃 했다가 들어가서 작업하는 번거로움」) — 아이디·비밀번호만 넣으면 그 사람으로 바로 다시 로그인(/user/loginChk.do 그대로).
           ★비밀번호는 반드시 받는다(남의 계정으로 비밀번호 없이 넘어가는 길은 만들지 않는다) · 아이디만 브라우저에 기억(비밀번호는 저장 안 함). --%>
      <%-- 위쪽 계정 칩은 뺐다 (2026-12-26 「이 표시 제거」) — 사용자 전환은 왼쪽 메뉴 위의 이름(.side-user)을 누르면 된다 --%>
      <%-- 상단 조회조건 접기 (2026-08-28 요청) — 출고현황표·출고세부조회(iframe)와 데시보드1의
           검색 도구줄을 접는다. ★조회조건 줄(출고일자·조회·요약숫자·엑셀 업로드)은 접지 않는다
           (2026-08-28 「해당라인의 제외」). 대상이 아닌 화면에서는 konetTbFoldBtnUpd 가 숨긴다.
           실제 접기는 각 화면의 d2TbFold/ssTbFold 가 하고, 여기서는 그것을 부르기만 한다.
           단추 글자·툴팁은 konetTbFoldSync(logi-oh.js)가 다시 쓴다 — 고칠 때 거기도 같이. --%>
      <button id="konetTbFoldBtn" type="button" style="display:none" onclick="konetTbFold()"
              title="검색 도구줄을 접습니다 — 출고일자·조회·요약숫자 줄은 그대로 남습니다 (표가 그만큼 넓게 보입니다)">▴ 조회조건 접기</button>
    </div>


    <style>
      .close-tabs{ display:flex; gap:4px; margin:6px 0 10px; border-bottom:2px solid #e2e8e6; }
      .close-tabs .ctab{ height:34px; padding:0 14px; border:1px solid #dfe6e3; border-bottom:none; background:#f1f5f4; border-radius:8px 8px 0 0; cursor:pointer; font-size:13px; font-weight:700; color:#5a6b7a; }
      .close-tabs .ctab.on{ background:#137a6c; color:#fff; border-color:#137a6c; }
      /* 긴 안내문 대신 쓰는 툴팁 칩 — 자세한 내용은 title(hover)로 */
      .tipx{ display:inline-flex; align-items:center; gap:5px; padding:3px 10px; border:1px solid #dfe6e3; border-radius:999px;
             background:#f1f5f4; color:#5a6b7a; font-weight:700; font-size:12px; cursor:help; white-space:nowrap; }
      .tipx:hover{ border-color:#137a6c; color:#137a6c; background:#eaf5f3; }
      /* 목록 그리드 — 헤더 고정 + 화면 높이에 맞춰 스크롤(위쪽 카드가 커져도 그리드가 안 밀림).
         실제 높이는 렌더 때 _ohFit 이 인라인으로 다시 잡는다(18행 ↔ 뷰포트 중 작은 쪽). 여기 값은 그 전/빈 표일 때의 기본. */
      #ohWrap{ max-height:calc(100vh / var(--kz,1) - 214px); min-height:240px; overflow:auto; }  /* /--kz = 글자축소 역보정(.ss-scroll 주석) */
      /* 표를 위로 끌어올리려고 탭·요약줄을 최소 높이로(2026-07-22 요청) — 이 화면에만 적용.
         단 탭 바의 2px 경계선에 요약줄 글자가 붙어 겹쳐 보이므로, 여백은 '탭 아래쪽'에 준다
         (요약줄 위 여백으로 주면 칩 배경이 경계선에 닿아 여전히 붙어 보인다) */
      #ohTabs{ margin:4px 0 12px !important; }
      #ohSum{ margin:0 0 6px !important; padding-top:2px; font-size:12.5px; line-height:1.35; }
      #ohTabs .ctab{ height:30px; padding:0 12px; font-size:12.5px; }
      /* ⑤ 수량차이 품목 탭만 빨간색 — 눈에 먼저 걸리게(2026-07-27 요청) */
      #ohTabs .ctab.ctab-red{ color:#c0392b; border-color:#f0c9c2; background:#fff7f6; }
      #ohTabs .ctab.ctab-red:hover{ background:#ffeeec; }
      #ohTabs .ctab.ctab-red.on{ background:#c0392b; color:#fff; border-color:#c0392b; }
      #ohTabs .btn-line{ height:26px !important; margin-bottom:2px; }
      #ohWrap table.logi-tb thead th{ position:sticky; top:0; z-index:2; box-shadow:inset 0 -1px 0 var(--logi-border); }
      /* 적정재고 산출 창 — 스크롤해도 머리글 고정(2026-09-17 「스크롤 시 헤더는 고정」). 출고내역 대사 표와 같은 방식 */
      #ssgBody table.logi-tb thead th{ position:sticky; top:0; z-index:2; box-shadow:inset 0 -1px 0 var(--logi-border); }
      /* ①출고장별 합계 — 출고장 이름이 잘려 보인다는 지적(2026-07-27). 머리글은 그대로, 자료칸만 넓힌다.
         auto layout 이라 자료칸 최소폭이 곧 그 열의 폭이 된다(머리글도 따라 넓어지지만 th 규격은 손대지 않음). */
      table.logi-tb.oh-dc tbody td:first-child{ min-width:320px; }
      /* 정산 엑셀 저장 팝업의 파일 목록 — 칸이 줄바꿈되면 읽기 나쁘므로 한 줄로 고정, 넘치면 가로 스크롤 */
      #slsUpWrap .sls-ftb th, #slsUpWrap .sls-ftb td{ white-space:nowrap; }
      #slsUpWrap{ overflow:auto; }
      /* 출고장 다중선택 드롭다운 — 대시보드(데시보드1 .dc-pop)와 같은 형태 */
      .ohdc-wrap{ position:relative; display:block; }
      <%-- ★id 선택자라 새 화면 버튼(#spDcBtn)에는 안 먹어서 아이콘과 글자가 겹쳤다 — 같이 걸어 준다(2026-08-02) --%>
      #ohDcBtn, #spDcBtn, #slcDcBtn, #stcDcBtn{ width:100%; height:34px; display:flex; align-items:center; justify-content:space-between; gap:6px; text-align:left; }
      #ohDcBtn .arr, #spDcBtn .arr, #slcDcBtn .arr, #stcDcBtn .arr{ margin-left:auto; flex:0 0 auto; color:#178074; }
      /* ★width:230px 을 min-width 로 주면 부모(.fld 190px)에 눌려 글자가 세로로 접힌다 — 고정폭 + nowrap 필수 */
      .ohdc-pop{ display:none; position:absolute; top:38px; left:0; z-index:60; background:#fff; border:1px solid var(--logi-border);
                 border-radius:8px; box-shadow:0 6px 18px rgba(31,42,55,.18); padding:8px 6px;
                 width:250px; max-height:340px; overflow-y:auto; overflow-x:hidden; box-sizing:border-box; }
      .ohdc-pop.open{ display:block; }
      .ohdc-pop label{ display:flex; align-items:center; gap:8px; padding:6px 10px; font-size:12.5px; color:#37475a;
                       cursor:pointer; border-radius:6px; white-space:nowrap; }
      .ohdc-pop label:hover{ background:#eef3f2; }
      /* 체크박스가 flex 아이템이라 늘어나는 것을 막는다(캡처의 거대 체크박스 원인) */
      .ohdc-pop label input[type=checkbox]{ flex:0 0 auto; width:14px; height:14px; margin:0; }
      .ohdc-pop label > span{ flex:1 1 auto; overflow:hidden; text-overflow:ellipsis; }
      .ohdc-pop label.all{ color:#178074; font-weight:700; border-bottom:1px dashed var(--logi-border); border-radius:6px 6px 0 0; margin-bottom:4px; }
      .ohdc-pop label.on{ color:#0e6657; background:#e3f4ef; }
      .ohdc-pop label.kid{ padding-left:28px; font-size:12px; }        /* 묶음 하위 개별 출고장 */
      /* ①탭 상태 칸 — 여기만 눌러야 ②탭으로 넘어간다(줄 전체 클릭 금지). 눌리는 칸임을 배경·커서로 알린다 */
      .oh-st{ cursor:pointer; }
      .oh-st:hover{ background:#eaf3f1; box-shadow:inset 0 0 0 1px #b9d9d1; }
      .oh-st .badge{ cursor:pointer; }
      /* 대사(합계) 열 — 정산이 없는 출고, 출고가 없는 정산을 눈에 띄게 */
      .oh-gap{ color:#c0392b; font-weight:800; }
      .oh-ok{ color:#137a6c; font-weight:800; }
      .close-tabs .cq{ height:30px; width:210px; margin-bottom:2px; padding:0 10px; border:1px solid #dfe6e3; border-radius:6px; font-size:12.5px; color:#37475a; background:#fff; }
      .close-tabs .cq:focus{ outline:none; border-color:#137a6c; box-shadow:0 0 0 2px rgba(19,122,108,.15); }
      .close-summary{ margin:6px 0; font-size:13px; color:#37475a; font-weight:600; }
      /* ①표와 ②수불내역 사이가 넓어 보여 여백을 줄였다(2026-08-07 요청) — 12/4 → 5/2 */
      .close-pager{ display:flex; gap:4px; justify-content:center; align-items:center; margin:5px 0 2px; flex-wrap:wrap; }
      .close-pager button{ min-width:30px; height:30px; border:1px solid #dfe6e3; background:#fff; border-radius:6px; cursor:pointer; font-size:12.5px; font-weight:700; color:#37475a; padding:0 8px; }
      .close-pager button.on{ background:#137a6c; color:#fff; border-color:#137a6c; }
      .close-pager button:disabled{ opacity:.45; cursor:default; }
      table.logi-tb tr.close-total td{ background:#137a6c; color:#fff !important; font-weight:800; }
      table.logi-tb tr.close-grp td{ background:#eaf3f1; color:#137a6c; font-weight:800; cursor:pointer; }
      table.logi-tb tr.close-grp:hover td{ background:#dcefe9; }
      table.logi-tb tr.close-grp .ccar{ display:inline-block; width:13px; color:#1f9b8e; }
      table.logi-tb tr.close-sub td{ background:#f1f5f4; font-weight:800; }
      /* 프랜차이즈 합계 줄 · 매장코드 (2026-11-18 매출마감 사업장별) */
      table.logi-tb tr.close-grp.close-fr td{ background:#fff3d6; color:#7a4a00; border-top:2px solid #e5b84d; }
      table.logi-tb tr.close-grp.close-fr:hover td{ background:#ffe9b8; }
      table.logi-tb tr.close-grp.close-fr .ccar{ color:#b9770e; }
      table.logi-tb .bizcd{ display:inline-block; margin-left:4px; padding:0 6px; border-radius:8px; background:#e3ecf3; color:#37506a; font-size:11px; font-weight:700; font-variant-numeric:tabular-nums; }
      table.logi-tb tr.close-total td:first-child, table.logi-tb tr.close-grp td:first-child, table.logi-tb tr.close-sub td:first-child{ text-align:left; }
      /* 재고현황 ① 그리드: 스크롤해도 헤더 + 총합계 행 고정 */
      #stkStatusWrap table.logi-tb thead th{ position:sticky; top:0; z-index:4; box-shadow:inset 0 -1px 0 var(--logi-border); }
      /* 입고내역 — 스크롤 목록(lzMount)이 되면서 필요해진 규칙(2026-08-04)
           ★overflow 가 없으면 스크롤 자체가 안 생겨 '이어서 나옴'이 동작하지 않는다(정산서 원본 탭에서 겪은 것과 같음).
             실제 높이는 lzFit(fill)이 인라인 maxHeight 로 화면 바닥까지 잡는다. */
      #inbWrap{ overflow:auto; min-height:240px; }
      #inbWrap table.logi-tb thead th{ position:sticky; top:0; z-index:4; box-shadow:inset 0 -1px 0 var(--logi-border); }
      /* ★머리줄 높이를 <재서> 넣는다 — 종전엔 37px 로 박아 뒀다.
           화면 배율(가+/가-)이나 글꼴이 바뀌면 실제 머리줄이 더 높아져 총합계 줄이 그 위로 겹쳤다.
           값은 _stkStickyFit() 이 --thh 로 넣어 준다(못 넣었을 때만 37px). */
      #inbWrap table.logi-tb tr.close-total td{ position:sticky; top:var(--thh, 37px); z-index:3; }
      /* 묶음 토글 — 매출내역(출고장별 합계)과 같은 색. 조회줄을 가리지 않게 작게 */
      #inbSum button{ flex:0 0 auto; border:1px solid var(--logi-border); background:#fff; border-radius:14px;
                      padding:3px 11px; font-size:12px; font-weight:700; color:#37475a; cursor:pointer; white-space:nowrap; }
      #inbSum button:hover{ border-color:#137a6c; color:#137a6c; }
      #inbSum button.on{ background:#137a6c; color:#fff; border-color:#137a6c; }
      #inbSum button.on:hover{ background:#0f6b5c; color:#fff; }
      /* ★재고현황 ①의 총합계 줄 — 머리줄 바로 밑에 붙어야 한다.
           종전 top:34px 고정이 화면 배율 110% 에서 어긋나 <머리줄과 겹쳤다>(2026-08-31 지적).
           실제 thead 높이를 재서 --thh 로 넣는다(_stkStickyFit). */
      #stkStatusWrap table.logi-tb tbody tr.close-total td{ position:sticky; top:var(--thh, 34px); z-index:3; box-shadow:inset 0 -1px 0 rgba(255,255,255,.3); }
      /* ★품목별재고현황 표를 「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「첫 번째 거래처 매출장·마감 그리드처럼 품목별재고현황 변경」)
           = salesLedger.jsp table.lg : 글자 12.5px · 머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc, 여백 4px 6px · 합계 줄 크림(#fcf8e3) 굵게.
           머리줄 고정·총합계 줄 고정(sticky)·선택 줄 강조는 그대로. 뒤에 두어 위 회청 머리줄 규칙을 덮는다 */
      #stkStatusWrap table.logi-tb{ font-size:12.5px; }
      #stkStatusWrap table.logi-tb thead th{ background:#d9edf7; color:#1f2a37; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3; }
      #stkStatusWrap table.logi-tb tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #stkStatusWrap table.logi-tb tbody tr.close-total td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; border:1px solid #c9d3dc; box-shadow:inset 0 -1px 0 #c9d3dc; }
      #stkStatusWrap table.logi-tb tbody tr.close-total td *{ color:#1f2a37 !important; }
      /* ② 선택 품목 수불 내역(하단)도 같은 모양 (2026-10-21 「하단도 수정해줘」) — 머리줄 하늘·칸 테두리·합계 크림 */
      #stkLedgerBody table{ font-size:12.5px; }
      #stkLedgerBody table thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #stkLedgerBody table tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #stkLedgerBody table tbody tr.close-total td, #stkLedgerBody table tbody tr.close-sub td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
      #stkLedgerBody table tbody tr.close-total td *, #stkLedgerBody table tbody tr.close-sub td *{ color:#1f2a37 !important; }
      /* 매출내역(일자별/품목별 납품실적 조회) 표도 같은 모양 (2026-10-21 「이 내용도 수정해줘」) — 머리줄 하늘·칸 테두리·총합계 크림. 센터 묶음·소계 줄 색은 기존 그대로 */
      #ohWrap table.logi-tb{ font-size:12.5px; }
      #ohWrap table.logi-tb thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #ohWrap table.logi-tb tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #ohWrap table.logi-tb tbody tr.close-total td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
      #ohWrap table.logi-tb tbody tr.close-total td *{ color:#1f2a37 !important; }
      /* 정산실적(발주번호) 표도 같은 모양 (2026-10-21 「정산실적도」) — 품목별재고현황과 같게. 센터·출고장 묶음 줄 색은 기존 그대로 */
      #spWrap table.logi-tb{ font-size:12.5px; }
      #spWrap table.logi-tb thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #spWrap table.logi-tb tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #spWrap table.logi-tb tbody tr.close-total td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
      #spWrap table.logi-tb tbody tr.close-total td *{ color:#1f2a37 !important; }
      /* 매출마감 표도 같은 모양 (2026-10-21 「매출마감도」) — 품목별재고현황과 같게. 묶음·소계 줄 색은 기존 그대로 */
      #closeSalesWrap table.logi-tb{ font-size:12.5px; }
      #closeSalesWrap table.logi-tb thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #closeSalesWrap table.logi-tb tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #closeSalesWrap table.logi-tb tbody tr.close-total td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
      #closeSalesWrap table.logi-tb tbody tr.close-total td *{ color:#1f2a37 !important; }
      /* 매입마감·재고마감 표도 같은 모양 (2026-10-21 「매입마감, 재고마감도 같은 모양으로」) — 품목별재고현황과 같게. 묶음·소계 줄 색은 기존 그대로. 머리줄·총합계 고정(sticky)은 그대로 */
      /* 품목코드(매핑) 점검표도 같은 모양 (2026-10-21 「메뉴 3개 내용도 수정해줘」) — 머리줄 하늘·칸 테두리. 미매핑 분홍·고른 줄 초록은 그대로 */
      #xaWrap table thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-size:12.5px; font-weight:700; padding:6px 6px; border:1px solid #9fb6c3; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #xaWrap table tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #closeCostWrap table.logi-tb, #closeStockWrap table.logi-tb{ font-size:12.5px; }
      #closeCostWrap table.logi-tb thead th, #closeStockWrap table.logi-tb thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #closeCostWrap table.logi-tb tbody td, #closeStockWrap table.logi-tb tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #closeCostWrap table.logi-tb tbody tr.close-total td, #closeStockWrap table.logi-tb tbody tr.close-total td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
      #closeCostWrap table.logi-tb tbody tr.close-total td *, #closeStockWrap table.logi-tb tbody tr.close-total td *{ color:#1f2a37 !important; }
      /* 마감현황(월계표) 표도 같은 모양 (2026-10-21 「마감현황도」) — 품목별재고현황과 같게. 센터·출고장 묶음 줄 색, 마진 빨강·초록 글자는 그대로 */
      #closeStatusWrap table.logi-tb{ font-size:12.5px; }
      #closeStatusWrap table.logi-tb thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #closeStatusWrap table.logi-tb tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #closeStatusWrap table.logi-tb tbody tr.close-total td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
      #closeStatusWrap table.logi-tb tbody tr.close-total td *{ color:#1f2a37 !important; }
      /* 월별 마감이력 표도 같은 모양 (2026-10-21 「월별 마감이력도」) — 머리줄 하늘·칸 테두리·합계 크림 */
      #closeHistWrap table{ font-size:12.5px; }
      #closeHistWrap table thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #closeHistWrap table tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #closeHistWrap table tbody tr.close-total td, #closeHistWrap table tbody tr.close-sub td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
      #closeHistWrap table tbody tr.close-total td *, #closeHistWrap table tbody tr.close-sub td *{ color:#1f2a37 !important; }
      /* 입고내역 표도 같은 모양 (2026-10-21 「매입관리, 입고내역도」) — 머리줄 하늘·칸 테두리·총합계 크림. 묶음(일자/매입처) 줄 색·머리줄 고정은 그대로 */
      #inbWrap table.logi-tb{ font-size:12.5px; }
      #inbWrap table.logi-tb thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
      #inbWrap table.logi-tb tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
      #inbWrap table.logi-tb tbody tr.close-total td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
      #inbWrap table.logi-tb tbody tr.close-total td *{ color:#1f2a37 !important; }

      #stkStatusWrap table.logi-tb tbody tr.close-total td:first-child{ text-align:center; }
      /* 조회 진행바 — 정산서 대사가 붙으면서 마감·매출내역 조회가 무거워졌다(2026-07-25).
         응답이 올 때까지 표 자리에 띄운다. 진행률을 알 수 없는 조회라 좌우로 흐르는 무한 바. */
      .qbox{ margin:28px auto; max-width:480px; padding:20px 24px 16px; border:1px solid #d5e4e0; border-radius:10px; background:#f7fbfa; text-align:center; }
      .qbox .qmsg{ padding:0; color:#37475a; font-size:13.5px; font-weight:600; } .qbox .qmsg small{ color:#7a8794; font-weight:400; }
      .qprog{ height:14px; background:#dfeae7; border-radius:7px; overflow:hidden; margin:0 0 12px; }
      .qprog > i{ display:block; height:100%; width:34%; border-radius:7px;
                  background:linear-gradient(90deg,#0f6b5f,#3fbfae); animation:qslide 1.05s infinite ease-in-out; }
      @keyframes qslide{ 0%{ margin-left:-34%; } 100%{ margin-left:100%; } }
      .qmsg{ padding:10px 2px 4px; color:#5a6b7a; font-size:12.5px; }
      /* 재고현황 ② 수불내역: 5행 초과 스크롤 + 헤더 고정 */
      #stkLedgerBody table.logi-tb thead th{ position:sticky; top:0; z-index:2; box-shadow:inset 0 -1px 0 var(--logi-border); }
      /* 마감관리 4그리드(매출·매입·재고마감·마감현황) — 매출내역과 같이 18행씩 + 자동 스크롤(2026-07-25).
         높이는 렌더 때 lzFit 이 인라인으로 잡는다. 여기서는 스크롤 상자로 만들고 머리글·총합계만 고정한다. */
      #closeSalesWrap, #closeCostWrap, #closeStockWrap, #closeStatusWrap{ overflow:auto; }
      #closeSalesWrap table.logi-tb thead th, #closeCostWrap table.logi-tb thead th,
      #closeStockWrap table.logi-tb thead th, #closeStatusWrap table.logi-tb thead th{
        position:sticky; top:0; z-index:4; box-shadow:inset 0 -1px 0 var(--logi-border); }
      /* ★머리줄 바로 밑에 <틈 없이> 붙인다 — top 을 34px 로 박아 두면 배율에 따라 어긋나
           그 틈으로 자료 줄이 지나가 보인다(2026-08-31 마감현황 지적). 높이는 lzStickyFit 이 --thh 로 넣는다.
         ★총합계 줄은 조금 두껍게 — 머리줄과 자료 줄 사이에서 경계 노릇을 하는 줄이라 얇으면 묻힌다. */
      #closeSalesWrap table.logi-tb tbody tr.close-total td, #closeCostWrap table.logi-tb tbody tr.close-total td,
      #closeStockWrap table.logi-tb tbody tr.close-total td, #closeStatusWrap table.logi-tb tbody tr.close-total td{
        position:sticky; top:var(--thh, 34px); z-index:3; padding-top:9px; padding-bottom:9px; font-size:13.5px;
        box-shadow:inset 0 -1px 0 rgba(255,255,255,.3); }
    </style>
    <!-- ===== 출고내역 (출고장 정산 엑셀 TBL_SALES_MST + 발주현황표 출고 TBL_SHIPOUT_MST 통합) ===== -->
    <section id="panel-outHist" class="panel">
      <!-- 상단은 한 줄로 — 제목줄 + 조회줄 + 탭줄만. 설명은 전부 hover(title)로 뺐다 -->
      <div class="logi-head" style="margin-bottom:8px">
        <%-- 화면 제목 = 일자별/품목별 납품실적 조회 (2026-08-02 요청).
             좌측 메뉴 라벨은 '매출내역' 그대로 둔다 — 메뉴 폭과 익숙한 이름을 건드리지 않기 위해서다. --%>
        <div><h2 style="margin:0">일자별/품목별 납품실적 조회 <span class="badge b-done">정산</span>
          <span style="font-size:12px;font-weight:400;color:#9aa7b3;margin-left:6px">정산서(받을 금액) × 발주현황표 출고내역</span></h2></div>
        <%-- [📥 정산 엑셀] 버튼은 판매등록 화면으로 옮겼다(2026-08-01 요청) — 매출을 넣는 자리에서 같이 올리도록.
             파일 input(#slsFile)과 확인·저장 팝업은 여기 그대로 두고, 판매등록이 konetSlsExcelPick() 로 부른다.
             저장 대기 칩은 남긴다 — 저장 안 하고 닫은 파일을 이 화면에서 이어서 처리할 수 있어야 한다. --%>
        <div class="actions">
          <button class="btn-line" id="slsUpChip" onclick="slsUpOpen()" style="display:none" title="저장 대기 중인 파일이 있습니다. 눌러서 확인·저장하세요."></button>
          <span style="font-size:12px;color:#9aa7b3">정산서 가져오기는 <b>매출 관리 ▸ 판매 등록</b> 화면에 있습니다</span>
        </div>
      </div>
      <div class="card" style="padding-top:10px; padding-bottom:10px">
        <input type="file" id="slsFile" accept=".xlsx,.xls" multiple style="display:none" onchange="slsUpload(this)">
        <div class="form-row" style="margin-bottom:0; align-items:flex-end">
          <div class="fld" style="flex:0 0 150px"><label>납품일자(시작)</label><input type="date" id="slsFrom" onchange="ohRangeSync()"></div>
          <div class="fld" style="flex:0 0 150px"><label>납품일자(종료)</label><input type="date" id="slsTo" onchange="ohRangeSync()"></div>
          <%-- 기간 빠른 선택 (2026-07-27) — 당일 / 1주일 / 해당월(1일~오늘).
               ★'직접 입력' 버튼은 제거했다(2026-07-27 요청) — 날짜칸을 마우스로 고르면 되고,
                 고치는 순간 ohRangeSync 가 자동으로 직접입력 모드('c')로 내려 버튼 강조를 푼다. --%>
          <div class="fld" style="flex:0 0 auto"><label>기간</label>
            <div style="display:flex; gap:4px">
              <button type="button" class="btn-line" id="ohRgD" style="height:36px; padding:0 12px" onclick="ohRange('d')" title="오늘 하루만 (납품일자 = 오늘). 진입 시 기본값입니다. 누르면 바로 조회합니다.">당일</button>
              <button type="button" class="btn-line" id="ohRgW" style="height:36px; padding:0 12px" onclick="ohRange('w')" title="오늘 포함 최근 7일 (오늘−6일 ~ 오늘). 누르면 바로 조회합니다.">1주일</button>
              <button type="button" class="btn-line" id="ohRgM" style="height:36px; padding:0 12px" onclick="ohRange('m')" title="이번 달 1일 ~ 오늘 (말일까지가 아니라 오늘까지). 누르면 바로 조회합니다.">해당월</button>
            </div>
          </div>
          <div class="fld" style="flex:0 0 190px"><label>출고장</label>
            <!-- 대시보드(데시보드1)와 같은 드롭다운 체크박스 다중선택. 묶음(오산센터)·개별 둘 다 고를 수 있다 -->
            <div class="ohdc-wrap" id="ohDcWrap">
              <button type="button" class="btn-line" id="ohDcBtn" onclick="ohDcOpen(event)" title="출고장을 하나 이상 선택하여 조회합니다. 아무것도 안 고르면 전체입니다.">
                <span>🏬</span><span class="arr"><b id="ohDcLbl">전체</b> ▾</span></button>
              <div class="ohdc-pop" id="ohDcPop"></div>
            </div>
          </div>
          <div class="fld" style="flex:0 0 200px"><label>품목·사업장 (코드/명)</label><input type="text" id="slsItemCd" placeholder="전체 (부분검색)" title="품목코드·품목명 또는 사업장코드·사업장명으로 찾습니다(부분일치). 사업장은 발주현황표(출고내역)에만 있어 사업장으로 찾으면 출고내역만 나옵니다. 직접판매는 묶음 이름(대상·동원·토더)이나 거래처로 찾습니다." onkeydown="if(event.keyCode===13)ohQuery()"></div>
          <div class="fld" style="flex:0 0 90px"><button class="btn-teal" style="width:100%" onclick="ohQuery()">조회</button></div>
          <div class="fld" style="flex:0 0 auto; margin-left:auto">
            <span class="tipx" title="[관점 환산] 엑셀은 출고장 기준이라 우리 기준으로 뒤집어 담습니다.&#10;  입고량→우리 출고량 · 단가→우리 판매단가 · 매입금액→우리 매출액 · 입고일자→우리 출고일자&#10;  ※ 엑셀의 '매입금액'은 우리 매입이 아닙니다(우리 매입가는 상품관리가 담당).&#10;&#10;[읽는 규칙] 품목코드 없는 행(합계행)은 제외 · 발주번호 병합셀은 위 값 승계 · 수량은 소수/음수 보존 · 납품일자는 엑셀 값, 출고장만 파일명에서 인식.&#10;&#10;[저장 단위] (납품일자+출고장) 1배치. 같은 배치를 다시 올리면 기존 자료를 이력마감한 뒤 새로 적재(이전 자료는 이력으로 남음).&#10;&#10;[판매단가 이력] 저장 시 판매가 이력에도 반영(적용일자=납품일자=납기일자) → 매출마감 출고단가가 (마스터) 대신 (이력) 확정가로 잡힘. 같은 품목·같은 날 단가가 다르면 건너뜀.&#10;&#10;[조회기간] 진입 시=당일(오늘 하루) / 엑셀 업로드 시=납품일자가 속한 달 전체.&#10;  · 기간 버튼 — 당일 / 1주일(오늘 포함 최근 7일) / 해당월(1일~오늘, 말일 아님)&#10;  · 누르는 즉시 조회합니다. 그 밖의 기간은 날짜칸을 직접 고른 뒤 [조회]를 누르세요(버튼 강조가 자동으로 풀립니다).&#10;&#10;[기간 기준] 납품일자(=납기일자)로 양쪽을 맞춥니다. 출고내역은 출고일자로만 조회되는데 먼 지역이 하루 당겨 출고하므로, 앞뒤 한 달을 넉넉히 읽어 납기일자로 다시 걸러 정산과 같은 기간으로 맞춥니다.&#10;&#10;[대사 규칙] ★납기일자 + 출고장 + 품목코드 로 짝을 맞춥니다(합계 대 합계).&#10;  · 출고는 사업장이 여럿이면 자동으로 합쳐집니다(정산서에 사업장 칸이 없음).&#10;  · 짝 없는 출고 = 미정산(보냈는데 청구 안 됨) / 짝 없는 정산 = 출고미상(보낸 적 없는데 청구됨).&#10;  · 발주번호는 키로 쓰지 않습니다(참고 표시만) — 발주현황표에 비어 있는 행이 있고(2026-07 실측 4,184행 중 424행),&#10;    발주번호로 대사하면 매칭률이 88%→82%로 오히려 떨어집니다. 발주번호로만 짝이 맞는 금액은 0원이었습니다.">ℹ️ 도움말</span>
          </div>
        </div>
        <div class="close-tabs" id="ohTabs" style="margin:6px 0 0">
          <button type="button" class="ctab on" data-t="dc"     onclick="ohTab('dc')" title="원천: 정산서 ∪ 출고내역(합집합) — 한쪽만 있어도 줄이 생깁니다.&#10;한 줄 = 출고장 1곳. 왼쪽 「출고건수·출고수량」=발주현황표 / 오른쪽 「정산행수·정산수량·평균단가·정산금액」=정산서.&#10;&#10;★출고장 줄을 클릭하면 「출고장 ▸ 품목」 탭으로 넘어가 그 출고장만 펼쳐 보여줍니다 — 차이가 난 품목을 바로 찾을 때.">🏭 출고장별 합계액</button>
          <button type="button" class="ctab"    data-t="ship"   onclick="ohTab('ship')" title="원천: 출고내역(발주현황표) · 사업장축 · 출고수량 전용&#10;어느 점포로 얼마나 나갔나. 사업장 줄을 누르면 출고 원본행이 펼쳐집니다.&#10;&#10;※ 사업장별 정산금액은 만들지 않습니다.&#10;   정산서에 사업장 칸이 없어 쪼개면 추정이 되기 때문입니다.&#10;   금액은 ①출고장별 합계액 · ②출고장▸품목 에서 보세요.&#10;&#10;맨 오른쪽 「정산 대사」는 배분이 아니라 사실입니다 —&#10;   대사됨: 이 행의 납기일자·출고장·품목코드가 정산서에 있음&#10;   미정산: 보냈는데 정산서에 없음(청구 누락 후보)">🏢 출고장 ▸ 사업장</button>
          <button type="button" class="ctab"    data-t="item"   onclick="ohTab('item')" title="원천: 정산서 ∪ 출고내역(합집합) · 품목축&#10;①에서 난 차이가 어느 품목 때문인지 찾습니다. 출고장 머리행을 눌러 접기/펼치기.">🧾 출고장 ▸ 품목</button>
          <button type="button" class="ctab ctab-red" data-t="gap" onclick="ohTab('gap')" title="정산서가 왔는데 출고수량과 정산수량이 다른 품목만 모아 봅니다(2026-07-27 요청).&#10;· 정산서가 아직 안 온 건은 '차이'가 아니라 미정산이라 여기 안 나옵니다 — ①탭 상태 칸에서 보세요.&#10;· 차이가 큰 것부터 정렬되고, 출고장 소계(통합)도 함께 나옵니다.&#10;· 수량차이 = <b>정산수량 − 출고수량</b>  ( + 정산이 많음 = 과청구·출고기록 누락 후보 / − 출고가 많음 = 청구 누락 후보 )&#10;  ※ ①②③탭의 수량차이는 반대 방향(출고−정산)입니다.&#10;· 품목코드 앞 화살표(▶)를 누르면 <b>정산서 원본행 + 출고 원본행</b>이 펼쳐집니다.&#10;★대사는 <b>납품일자</b>만 비교합니다. 출고일자는 정산서와 출고장이 다를 수 있어 비교하지 않습니다&#10;   — 코네트에서 <b>김해·제주는 멀어서 미리 출고</b>하기 때문입니다(정상). 화면에서도 참고용(회색 괄호)으로만 보여 줍니다.">⚠️ 수량차이 품목</button>
          <button type="button" class="ctab"    data-t="settle" onclick="ohTab('settle')" title="원천: 정산서(TBL_SALES_MST) 단독&#10;출고장이 보낸 엑셀 원본 행 그대로. 「출고수량」 한 열만 대사로 붙였습니다.">📋 정산서 원본(엑셀)</button>
          <button type="button" class="btn-line logi-xls" style="height:30px;margin-bottom:2px;margin-left:8px" onclick="ohExcel()" title="지금 켜져 있는 탭의 표를 그대로 엑셀로 저장합니다 — 묶음 · 소계 · 총합계 그대로. 접어 둔 묶음은 합계 줄만 나옵니다(화면에 아직 안 나온 줄까지 전부)">📥 엑셀출력</button>
          <span style="margin-left:auto"></span>
          <button type="button" class="btn-line" id="ohAllBtn" style="height:30px;margin-bottom:2px" onclick="ohToggleAll()">⊟ 전체 접기</button>
        </div>
        <div class="close-summary" id="ohSum" style="margin:3px 0 2px; line-height:1.35">기간·출고장을 지정하고 [조회]를 누르세요. (비우면 전체)</div>
        <div id="ohWrap"></div>
        <div class="close-pager" id="ohPager"></div>
      </div>
    </section>


    <%-- ===== 정산실적 (2026-08-02 요청) =====================================
         출고장이 준 정산서 원본(TBL_SALES_MST)을 일자별·품목별로 그대로 펴서 보는 화면.
         ★JS 는 전부 /js/winct/logi-oh.js 에 있다 — 이 JSP 에 스크립트를 넣지 말 것.
           이 파일은 _jspService() 65,535 바이트 한계에 걸려 한 번 죽은 적이 있다(2026-08-02).
         ★조회는 selectSalesMst 하나만 쓴다(발주량·입고량·정산수량·납품유형이 이미 그 안에 있다). --%>
    <section id="panel-settlePerf" class="panel">
      <div class="logi-head" style="margin-bottom:8px">
        <%-- 제목은 거래처(웰스토리) 화면과 같은 문구로 맞춘다(2026-08-02 요청) — 담당자끼리 같은 이름으로 부르게. --%>
        <div><h2 style="margin:0">일자별/품목별 납품실적조회(발주번호) <span class="badge b-done">정산서 원본</span>
          <span style="font-size:12px;font-weight:400;color:#9aa7b3;margin-left:6px">발주량 · 입고량 · 정산수량 · 납품유형 · 매입금액</span></h2></div>
      </div>
      <div class="card" style="padding-top:10px; padding-bottom:10px">
        <div class="form-row" style="margin-bottom:0; align-items:flex-end">
          <div class="fld" style="flex:0 0 150px"><label>납품일자(시작)</label><input type="date" id="spFrom"></div>
          <div class="fld" style="flex:0 0 150px"><label>납품일자(종료)</label><input type="date" id="spTo"></div>
          <div class="fld" style="flex:0 0 auto"><label>기간</label>
            <div style="display:flex; gap:4px">
              <button type="button" class="btn-line" style="height:36px; padding:0 12px" onclick="spRange('d')">당일</button>
              <button type="button" class="btn-line" style="height:36px; padding:0 12px" onclick="spRange('w')">1주일</button>
              <button type="button" class="btn-line" style="height:36px; padding:0 12px" onclick="spRange('m')">해당월</button>
            </div>
          </div>
          <%-- 출고장 다중선택 — 대시보드·매출내역과 같은 드롭다운 체크박스(묶음/개별 둘 다 선택).
               ★스타일(.ohdc-wrap/.ohdc-pop)은 매출내역 것을 그대로 쓰고, 동작만 이 화면 전용(spDc*)이다.
                 상태를 공유하면 한 화면의 선택이 다른 화면 조회까지 바꾼다. --%>
          <div class="fld" style="flex:0 0 205px"><label>출고장</label>
            <div class="ohdc-wrap" id="spDcWrap">
              <button type="button" class="btn-line" id="spDcBtn" onclick="spDcOpen(event)" title="출고장을 하나 이상 골라 거릅니다. 아무것도 안 고르면 전체입니다.">
                <span>🏬</span><span class="arr"><b id="spDcLbl">전체</b> ▾</span></button>
              <div class="ohdc-pop" id="spDcPop"></div>
            </div>
          </div>
          <div class="fld" style="flex:0 0 200px"><label>품목·사업장 (코드/명)</label>
            <input type="text" id="spItem" placeholder="전체 (부분검색)" title="품목코드·품목명 또는 사업장(거래처)코드·이름으로 찾습니다(부분일치). 정산서에는 사업장 칸이 없어, 사업장으로 찾으면 그 사업장으로 나간 품목의 정산서 줄(발주 전체 수량·금액)이 나옵니다." onkeydown="if(event.keyCode===13)spLoad()"></div>
          <div class="fld" style="flex:0 0 130px"><label>납품유형</label>
            <select id="spType" onchange="spRender()">
              <option value="">전체</option><option value="납품">납품</option><option value="반품">반품</option>
            </select></div>
          <div class="fld" style="flex:0 0 90px"><button class="btn-teal" style="width:100%" onclick="spLoad()">조회</button></div>
          <%-- [📥 엑셀출력] (2026-12-07 요청) — 입고내역과 같은 자리·모양([조회] 옆), 같은 공통 함수(lzExcel). 동작은 logi-oh.js spExcel.
               ★요약줄 오른쪽 끝([전체 접기] 옆)에 두지 않는다 — 창이 좁으면 「직원 소통」 띠가 그 자리를 덮는다(실측). --%>
          <div class="fld" style="flex:0 0 auto"><button type="button" class="btn-line logi-xls" style="height:36px; padding:0 12px" onclick="spExcel()" title="지금 표를 그대로 엑셀로 저장합니다 — 출고장 묶음 · 소계 · 총합계와 17칸이 보이는 대로 나옵니다.&#10;접어 둔 묶음은 합계 줄만 나오고, 화면에 아직 안 나온 줄까지 전부 담깁니다.&#10;거르개(기간 · 출고장 · 납품유형 · 품목)는 엑셀 맨 위 조회조건 줄에 적힙니다.">📥 엑셀출력</button></div>
        </div>
      </div>
      <%-- 머리글이 두 줄로 접히지 않게 — 칸이 17개라 규격·품목명이 길면 헤더가 밀려 두 줄이 된다.
           긴 값은 말줄임(…)으로 자르고 전체 내용은 hover 로 본다(2026-08-02 요청). --%>
      <style>
        /* ★스크롤 컨테이너 — 이게 없으면 lzMount 의 '스크롤하면 이어서 나옴'이 동작하지 않는다.
             lzMount 는 wrap 에 scroll 이벤트를 걸고 wrap.scrollTop 으로 판단하는데,
             overflow 가 없으면 스크롤이 아예 안 생겨 안내만 뜨고 다음 행이 영영 안 붙는다(2026-08-02 지적).
             값은 매출내역 #ohWrap 과 같게 맞춘다. */
        #spWrap{ max-height:calc(100vh / var(--kz,1) - 214px); min-height:240px; overflow:auto; }  /* /--kz = 글자축소 역보정(.ss-scroll 주석) */
        /* 스크롤해도 머리글은 남아야 한다 — 매출내역 #ohWrap 과 같은 규칙 */
        #spWrap table.logi-tb thead th{ white-space:nowrap; position:sticky; top:0; z-index:2;
                                        box-shadow:inset 0 -1px 0 var(--logi-border); }
        /* 자료줄도 한 줄로 — 날짜(2026-07-30)·출고장(광주)이 칸이 좁아 두 줄로 접히던 것을 막는다(2026-08-02).
           품목명·규격만 아래에서 폭을 제한하고 말줄임 처리한다. */
        #spWrap table.logi-tb tbody td{ white-space:nowrap; }
        #spWrap table.logi-tb td.sp-spec{ max-width:120px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        #spWrap table.logi-tb td.sp-nm{ max-width:240px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
      </style>
      <div class="card">
        <%-- [전체 접기/펼치기] 는 매출내역(#ohAllBtn)과 **같은 자리** — 요약줄 오른쪽 끝(2026-08-02 요청).
             종전에는 총합계 줄 안에 넣었는데, 화면마다 위치가 다르면 찾느라 헤맨다. --%>
        <div style="display:flex; align-items:center; gap:10px">
          <span class="close-summary" id="spSum" style="margin:0">[조회]를 누르세요.</span>
          <span style="margin-left:auto"></span>
          <button type="button" class="btn-line" id="spAllBtn" style="height:30px" onclick="spAllToggle()">⊟ 전체 접기</button>
        </div>
        <div id="spWrap" style="margin-top:6px"></div>
        <div class="close-pager" id="spPager"></div>
      </div>
    </section>
    <!-- ===== 마감관리 : 매출마감 ===== -->
    <section id="panel-closeSales" class="panel">
      <div class="logi-head">
        <div><h2>매출마감 <span class="badge b-done">마감관리</span></h2>
          <div class="sub">출고(매출) 자료 기준 월 매출을 품목·사업장별로 집계·확정합니다.</div></div>
        <div class="actions">
          <button class="btn-teal" onclick="closeLoad('sales')">🧮 매출 집계(조회)</button>
          <button class="btn-line" id="confBtn_sales" onclick="closeConfirmScreen('sales')">🔒 마감 확정</button>
          <button class="btn-line" id="canBtn_sales" onclick="closeCancelScreen('sales')" style="display:none">🔓 확정 해제</button>
        </div>
      </div>
      <div class="card">
        <div class="form-row">
          <div class="fld" style="flex:0 0 150px"><label>마감월</label><input type="month" id="closeSalesYm" onchange="salesYmSync()"></div>
          <div class="fld" style="flex:0 0 160px"><label>시작일자</label><input type="date" id="closeSalesFrom"></div>
          <div class="fld" style="flex:0 0 160px"><label>종료일자</label><input type="date" id="closeSalesTo"></div>
          <div class="fld" style="flex:0 0 230px"><label>품목·사업장 (코드/명)</label><input type="search" id="salesQ" placeholder="전체 (부분검색)" title="품목코드·품목명 또는 사업장(거래처)코드·이름으로 찾습니다. 세 탭(출고장별·사업장별·품목코드) 모두에 적용되고, 직접판매는 묶음 이름(대상·동원·토더)으로도 찾습니다. 치는 대로 걸러집니다. Esc = 검색 해제" oninput="salesSearch()" onkeydown="if(event.key==='Escape'){ this.value=''; salesSearch(); }"></div>
          <div class="fld" style="flex:0 0 76px; min-width:76px; align-self:flex-end"><button class="btn-teal" style="width:100%" onclick="closeLoad('sales')">조회</button></div>
          <div class="fld" style="align-self:flex-end; margin-left:auto">
            <span class="tipx" title="[매출액 계산] 정산서(출고장이 준 청구금액) 우선 → 정산서가 아직 안 온 건만 판매단가로 계산합니다.&#10;총 매출액이 매출내역 화면과 항상 일치합니다(같은 기간으로 조회했을 때).&#10;&#10;[근거 배지 — 매출액이 어디서 왔나]&#10;  · 정산      = 정산서 금액이 이 줄 하나로 통째로 들어감. 표시 단가는 매출액÷출고수량 역산값&#10;                (정산수량과 출고수량이 다르면 정산서 단가와 달라 보입니다)  ★★★ 확정&#10;  · 정산안분  = 그 키의 출고가 여러 줄로 나뉘어(주로 사업장이 여러 곳) 정산금액을 출고수량 비율로 배분.&#10;                정산서엔 사업장 칸이 없어(발주 단위) 불가피합니다. 출고장별 탭에서는 합쳐져 정산서 금액과 일치.&#10;                출고수량 합이 0인 키(반품 상쇄)는 행수로 균등 배분.  ★★☆ 확정(배분)&#10;  · 이력      = 정산서 미도착. 판매단가 이력(적용일 ≤ 납품일자 중 최신, 공통가만)으로 계산한 추정  ★☆☆&#10;  · 마스터    = 정산서도 단가 이력도 없음 → 상품마스터 판매가. 마스터에도 없으면 0원  ☆☆☆ 가장 약함&#10;  · 출고미상  = 정산서엔 있는데 출고 자료가 없는 건. 매출액은 정산서 확정, 수량은 정산서 OUT_QTY,&#10;                매입액만 추정(정산수량×매입단가). 발주현황표를 올리면 정상 줄로 흡수됩니다&#10;&#10;[매입단가 배지] 대상이 매입가라 별개입니다 — 이력 / 마스터 / 추정(출고미상 줄). 매입엔 '정산'이 없습니다.&#10;&#10;[기간 귀속] 납품일자(DLV_DT) 기준 — 매출내역과 동일합니다. 정산서에는 출고일자가 없어 출고일자로 귀속하면 월 경계에서 어긋납니다.&#10;&#10;[출고장] 대시보드1 물류센터 그룹(왜관·김해·광주·제주·오산 → 오산센터).&#10;&#10;[검색] 품목코드/품목명 검색은 3탭 공통이며 합계·소계도 검색 결과 기준으로 다시 집계됩니다.">ℹ️ 도움말</span>
          </div>
        </div>
        <div class="close-tabs" id="salesTabs">
          <button type="button" class="ctab on" data-t="zone" onclick="salesTab('zone')">🗂️ 출고장별 품목코드</button>
          <button type="button" class="ctab"    data-t="biz"  onclick="salesTab('biz')">🏢 사업장별 품목코드</button>
          <button type="button" class="ctab"    data-t="item" onclick="salesTab('item')">📦 품목코드</button>
          <div class="ohdc-wrap" id="slcDcWrap" style="flex:0 0 190px;margin-left:6px;margin-bottom:2px"><button type="button" class="btn-line" id="slcDcBtn" style="height:30px;padding:0 10px;font-size:12.5px" onclick="slcDcOpen(event)" title="출고장을 골라 봅니다 — 전체 · 하나만 · 여러 곳(체크). 세 탭(출고장별·사업장별·품목코드)의 합계가 함께 바뀝니다. 아무것도 안 고르면 전체입니다."><span>🏬 출고장</span><span class="arr"><b id="slcDcLbl">전체</b> ▾</span></button><div class="ohdc-pop" id="slcDcPop" style="top:33px"></div></div><%-- 출고장 다중선택(2026-11-18) — 동작은 logi-oh.js slcDc* --%>
          <label id="bizFrWrap" style="display:none;align-items:center;gap:5px;margin-left:10px;margin-bottom:2px;font-size:12.5px;font-weight:700;color:#8a5a00;cursor:pointer" title="사업장 이름의 브랜드가 같은 매장(2곳 이상)을 프랜차이즈로 묶어 합계 줄을 보여 줍니다 — 「꾸아(교대점)」 → 꾸아 · 「(온정돈까스)부산광안점」 → 온정돈까스. 끄면 매장만 나열합니다"><input type="checkbox" id="bizFrChk" onchange="bizFrToggle(this.checked)"> 🏷 프랜차이즈로 묶기</label>
          <span style="margin-left:auto"></span>
          <button type="button" class="btn-line" id="salesAllBtn" style="height:30px;margin-bottom:2px" onclick="salesToggleAll()">⊟ 전체 접기</button>
        </div>
        <div class="close-summary" id="closeSalesSum">마감월/기간을 선택하고 [조회]를 누르세요.</div>
        <div id="closeSalesWrap"></div>
        <div class="close-pager" id="closeSalesPager"></div>
        <div class="note">※ <b>매출액 = 정산서 금액</b>이 기준이고, 정산서가 아직 안 온 건은 <b>판매단가로 추정</b>합니다(줄마다 근거 배지 : <b>정산</b> 확정 · <b>정산안분</b> 사업장별로 나눈 값 · <b>이력</b>/<b>마스터</b> 추정). 달은 <b>납기일자</b>로 가르며, 총 매출액은 매출내역 화면과 같습니다. 자세한 셈은 위 <b>ⓘ 도움말</b>.</div>
      </div>
    </section>

    <!-- ===== 마감관리 : 매입마감 ===== -->
    <section id="panel-closeCost" class="panel">
      <div class="logi-head">
        <div><h2>매입마감 <span class="badge b-done">마감관리</span></h2>
          <div class="sub">입고(수불) 자료 기준 당월 입고를 품목별로 집계·확정합니다. (상품관리 ▸ 재고 탭 입고 등록분)</div></div>
        <div class="actions">
          <button class="btn-teal" onclick="closeLoad('cost')">🧮 입고 집계(조회)</button>
          <button class="btn-line" id="confBtn_cost" onclick="closeConfirmScreen('cost')">🔒 마감 확정</button>
          <button class="btn-line" id="canBtn_cost" onclick="closeCancelScreen('cost')" style="display:none">🔓 확정 해제</button>
        </div>
      </div>
      <div class="card">
        <div class="form-row">
          <div class="fld" style="flex:0 0 150px"><label>마감월</label><input type="month" id="closeCostYm" onchange="costYmSync()"></div>
          <div class="fld" style="flex:0 0 160px"><label>시작일자</label><input type="date" id="closeCostFrom"></div>
          <div class="fld" style="flex:0 0 160px"><label>종료일자</label><input type="date" id="closeCostTo"></div>
          <div class="fld" style="flex:0 0 110px; align-self:flex-end"><button class="btn-teal" style="width:100%" onclick="closeLoad('cost')">조회</button></div>
          <div class="fld" style="align-self:flex-end"><input type="search" class="cq" id="costQ" style="height:34px;min-width:250px" placeholder="🔎 품목코드 / 품목명 / 매입처 검색" title="매입처 이름·코드로 찾으면 그 매입처의 품목이 전부 나옵니다. 매입처 묶음·총합계·건수도 거른 것만 셉니다. Esc = 검색 해제" oninput="costSearch()" onkeydown="if(event.key==='Escape'){ this.value=''; costSearch(); }"></div>
          <div class="fld" style="margin-left:auto; align-self:flex-end"><button class="btn-line" id="costAllBtn" style="height:34px" onclick="costToggleAll()">⊟ 전체 접기</button></div>
        </div>
        <div class="close-summary" id="closeCostSum">마감월/기간을 선택하고 [조회]를 누르세요.</div>
        <div id="closeCostWrap"></div>
        <div class="close-pager" id="closeCostPager"></div>
        <div class="note">※ 매입(입고)마감: 입고 수불원장(TBL_STOCK_LEDGER, 입고)을 매입처·품목별로 집계. 매입단가=매입액÷입고수량(가중평균).</div>
      </div>
    </section>

    <!-- ===== 마감관리 : 재고마감 ===== -->
    <section id="panel-closeStock" class="panel">
      <div class="logi-head">
        <div><h2>재고마감 <span class="badge b-done">마감관리</span></h2>
          <div class="sub">재고 수불원장(TBL_STOCK_LEDGER) 기준 기초+입고−출고±조정=기말 및 이동평균 재고금액.</div></div>
        <div class="actions">
          <button class="btn-teal" onclick="closeLoad('stock')">🧮 재고 집계(조회)</button>
          <button class="btn-line" id="confBtn_stock" onclick="closeConfirmScreen('stock')">🔒 마감 확정</button>
          <button class="btn-line" id="canBtn_stock" onclick="closeCancelScreen('stock')" style="display:none">🔓 확정 해제</button>
        </div>
      </div>
      <div class="card">
        <div class="form-row">
          <div class="fld" style="flex:0 0 150px"><label>마감월</label><input type="month" id="closeStockYm" onchange="stockYmSync()"></div>
          <div class="fld" style="flex:0 0 160px"><label>시작일자</label><input type="date" id="closeStockFrom"></div>
          <div class="fld" style="flex:0 0 160px"><label>종료일자</label><input type="date" id="closeStockTo"></div>
          <div class="fld" style="flex:0 0 110px; align-self:flex-end"><button class="btn-teal" style="width:100%" onclick="closeLoad('stock')">조회</button></div>
        </div>
        <div class="close-tabs" id="stockTabs">
          <button type="button" class="ctab on" data-t="vendor" onclick="stockTab('vendor')">🧾 매입처별 품목코드</button>
          <button type="button" class="ctab"    data-t="item"   onclick="stockTab('item')">📦 품목코드</button>
          <input type="search" class="cq" id="stockQ" style="min-width:250px" placeholder="🔎 품목코드 / 품목명 / 매입처 검색" title="두 탭(매입처별·품목코드) 모두에 적용됩니다. 매입처 이름·코드로 찾으면 그 매입처의 품목이 전부 나옵니다. Esc = 검색 해제" oninput="stockSearch()" onkeydown="if(event.key==='Escape'){ this.value=''; stockSearch(); }">
          <span style="margin-left:auto"></span>
          <button type="button" class="btn-line" id="stockAllBtn" style="height:30px;margin-bottom:2px" onclick="stockToggleAll()">⊟ 전체 접기</button>
        </div>
        <div class="close-summary" id="closeStockSum">마감월/기간을 선택하고 [조회]를 누르세요.</div>
        <div id="closeStockWrap"></div>
        <div class="close-pager" id="closeStockPager"></div>
        <div class="note">※ 재고마감: 기말 = 기초 + 입고(+반품) − 출고 + 조정. <b>기초 = 직전 확정월 기말 이월</b>(직전월 미확정 시 원장 재계산). 재고금액 = 기말 × 이동평균 매입단가. 매입처=해당 기간 최근 입고처.</div>
      </div>
    </section>

    <!-- ===== 마감관리 : 마감현황(월계표) ===== -->
    <section id="panel-closeStatus" class="panel">
      <div class="logi-head">
        <div><h2>마감현황 <span class="badge b-done">월계표</span></h2>
          <div class="sub">월별 매출·매입·마진 요약 + 월 마감 확정/해제(확정 시 해당 월 재고 수불 잠금·기말재고 이월).</div></div>
        <div class="actions">
          <button class="btn-teal" onclick="closeLoad('status')">🧮 집계(조회)</button>
          <button class="btn-line" id="stConfirmBtn" onclick="closeConfirm()">🔒 마감 확정</button>
          <button class="btn-line" id="stCancelBtn" onclick="closeCancel()" style="display:none">🔓 확정 해제</button>
        </div>
      </div>
      <div class="card">
        <div class="form-row">
          <div class="fld" style="flex:0 0 180px"><label>조회월</label><input type="month" id="closeStatusYm" onchange="closeStatusChk()"></div>
          <div class="fld" style="flex:0 0 120px; align-self:flex-end"><button class="btn-teal" style="width:100%" onclick="closeLoad('status')">조회</button></div>
        </div>
        <div id="stStatusBar" style="margin:2px 0 12px;font-size:13px;font-weight:700;color:#6b7a89">마감 상태: 미확정</div>
        <div class="kpi-row" style="grid-template-columns:repeat(6,1fr)">
          <div class="kpi"><div class="k-lbl">매출액</div><div class="k-val" id="stKpiSales">- <small>원</small></div></div>
          <div class="kpi"><div class="k-lbl">매입액</div><div class="k-val" id="stKpiCost">- <small>원</small></div></div>
          <%-- 2026-09-16 P2-e : 「순마진(매출-매입)」은 사실 매출총이익이었다 → 이름을 바로잡고 비용·순마진(총이익−비용) 카드를 더했다(stExpLoad) --%>
          <div class="kpi"><div class="k-lbl">매출총이익(매출-매입)</div><div class="k-val" id="stKpiMargin">- <small>원</small></div></div>
          <div class="kpi"><div class="k-lbl">마진율</div><div class="k-val" id="stKpiRate" style="font-size:20px">-</div></div>
          <div class="kpi"><div class="k-lbl">비용(운임+경비)</div><div class="k-val" id="stKpiExp">- <small>원</small></div></div>
          <div class="kpi"><div class="k-lbl">순마진(총이익-비용)</div><div class="k-val" id="stKpiNet">- <small>원</small></div></div>
        </div>
        <div class="close-tabs" id="statTabs">
          <button type="button" class="ctab on" data-t="zone" onclick="statTab('zone')">🗂️ 출고장별</button>
          <button type="button" class="ctab"    data-t="biz"  onclick="statTab('biz')">🏢 사업장별</button>
          <button type="button" class="ctab"    data-t="item" onclick="statTab('item')">📦 품목별</button>
          <input type="search" class="cq" id="statQ" placeholder="🔎 품목 · 사업장 (코드/명) · 출고장" title="세 탭(출고장별·사업장별·품목별) 모두에 적용됩니다 — 품목코드·품목명과 사업장(거래처)코드·이름은 어느 탭에서든, 출고장 이름은 출고장별 탭에서 찾습니다. 위 KPI 카드는 거르지 않습니다(월 전체). Esc = 검색 해제" oninput="statSearch()" onkeydown="if(event.key==='Escape'){ this.value=''; statSearch(); }">
          <div class="ohdc-wrap" id="stcDcWrap" style="flex:0 0 190px;margin-left:6px;margin-bottom:2px"><button type="button" class="btn-line" id="stcDcBtn" style="height:30px;padding:0 10px;font-size:12.5px" onclick="stcDcOpen(event)" title="출고장을 골라 봅니다 — 전체 · 하나만 · 여러 곳(체크). 세 탭(출고장별·사업장별·품목별)의 합계가 함께 바뀝니다. 위 KPI 카드는 그 달 전체 그대로입니다."><span>🏬 출고장</span><span class="arr"><b id="stcDcLbl">전체</b> ▾</span></button><div class="ohdc-pop" id="stcDcPop" style="top:33px"></div></div><%-- 출고장 다중선택(2026-11-18) — 매출마감과 같은 콤보 · 동작은 logi-oh.js stcDc* --%>
          <label id="statFrWrap" style="display:none;align-items:center;gap:5px;margin-left:10px;margin-bottom:2px;font-size:12.5px;font-weight:700;color:#8a5a00;cursor:pointer" title="사업장 이름의 브랜드가 같은 매장(2곳 이상)을 프랜차이즈로 묶어 합계 줄을 보여 줍니다 — 매출마감 「사업장별 품목코드」와 같은 설정입니다. 끄면 매장만 나열합니다"><input type="checkbox" id="statFrChk" onchange="bizFrToggle(this.checked)"> 🏷 프랜차이즈로 묶기</label>
          <span style="margin-left:auto"></span>
          <button type="button" class="btn-line" id="statAllBtn" style="height:30px;margin-bottom:2px" onclick="statToggleAll()">⊟ 전체 접기</button>
        </div>
        <div class="close-summary" id="closeStatusSum">조회월을 선택하고 [조회]를 누르세요.</div>
        <div id="closeStatusWrap"></div>
        <div class="close-pager" id="closeStatusPager"></div>
        <div class="note">※ 마감현황: 선택 월 출고 자료 기준 매출·매입·매출총이익·마진율 + 비용·순마진(비용 등록에서 넣은 달 비용, 2026-09-16). 출고장별=물류센터 그룹(오산센터 등) 2단, 사업장별=사업장 그룹. 접기/펼치기·페이징 지원.</div>
      </div>
    </section>

    <!-- ===== 업무 설명서 ===== -->
    <section id="panel-guide" class="panel">
      <div class="logi-head"><div><h2>📖 업무 설명서 <span class="badge b-done">도움말</span></h2>
        <div class="sub">좌측 메뉴 순서대로 한 줄씩. 화면별 자세한 규칙은 각 화면의 <b>ℹ️ 도움말</b>에 있습니다. 줄 끝의 <b>[▸ 자세히]</b>를 누르면 세부 설명이 펼쳐집니다. <a href="javascript:void(0)" class="gxall" onclick="[].forEach.call(document.querySelectorAll('#panel-guide details.gx'),function(d){d.open=true;})">모두 펼치기</a> <a href="javascript:void(0)" class="gxall" onclick="[].forEach.call(document.querySelectorAll('#panel-guide details.gx'),function(d){d.open=false;})">모두 접기</a></div></div></div>

      <style>
        #panel-guide .g-sec{ background:#fff; border:1px solid var(--logi-border,#dfe6e3); border-radius:10px; padding:14px 18px; margin-bottom:14px; }
        #panel-guide .g-sec h3{ margin:0 0 4px; font-size:15px; color:#137a6c; }
        #panel-guide .g-sec .gd{ color:#5b6b7a; font-size:12.5px; margin-bottom:10px; }
        #panel-guide table{ width:100%; border-collapse:collapse; font-size:12.5px; }
        /* 업무 설명서 표도 「거래처 매출장·마감」 그리드 모양 (2026-10-21 「업무 설명서도」) — 머리줄 하늘·칸 테두리. 글은 왼쪽 맞춤 그대로 */
        #panel-guide th{ background:#d9edf7; text-align:left; padding:6px 10px; color:#1f2a37; font-weight:700; border:1px solid #9fb6c3; white-space:nowrap; }
        #panel-guide td{ border:1px solid #c9d3dc; padding:6px 10px; vertical-align:top; }
        #panel-guide td.m{ font-weight:700; color:#1f2a37; white-space:nowrap; } #panel-guide details.gx{ margin-top:3px; } #panel-guide details.gx > summary{ display:inline-block; cursor:pointer; list-style:none; user-select:none; color:#137a6c; font-size:11.5px; font-weight:700; padding:0 8px; line-height:18px; border:1px solid #b9dcd3; border-radius:10px; background:#f1f9f6; } #panel-guide details.gx > summary::-webkit-details-marker{ display:none; } #panel-guide details.gx > summary::before{ content:"▸ 자세히"; } #panel-guide details.gx[open] > summary::before{ content:"▾ 접기"; } #panel-guide details.gx[open] > summary{ background:#dff0ea; margin-bottom:5px; } #panel-guide details.gx .gxb{ color:#3d4d5c; line-height:1.75; padding:6px 10px; background:#fafcfb; border-left:3px solid #cfe5de; border-radius:4px; } #panel-guide a.gxall{ display:inline-block; margin-left:6px; padding:0 9px; line-height:20px; font-size:11.5px; font-weight:700; color:#137a6c; border:1px solid #b9dcd3; border-radius:10px; background:#fff; text-decoration:none; }
        /* ★display:block 필수 — 전역 .flow 는 flex(가로 배치)라 여기서 쓰면
           <br> 이 먹지 않고 각 단계가 좌우로 늘어서며 글자가 세로로 접힌다(2026-07-22 수정) */
        #panel-guide .flow{ display:block !important; background:#eef7f4; border-left:4px solid #1f9b8e; border-radius:6px;
                            padding:12px 16px; font-size:12.5px; color:#1f2a37; margin-bottom:14px; line-height:2.1; }
        #panel-guide .flow .fl{ display:block; padding:2px 0; }
        #panel-guide .flow .fl .n{ display:inline-block; min-width:26px; font-weight:800; color:#137a6c; }
      </style>

      <div class="flow"><b>기본 흐름</b> &nbsp;①상품·거래처 등록 → ②입고 등록 → ③발주현황표 업로드(출고) → ④정산서 업로드·대사 → ⑤월말 마감 → ⑥마감 확정(잠금)</div>

      <div class="g-sec">
        <h3>0. 자료가 흐르는 길</h3>
        <div class="gd">입고·출고가 <b>수불원장</b>에 모이고, 재고현황·재고마감은 그 원장 하나만 읽습니다. 마감 확정 때만 그 달 값이 스냅샷으로 굳습니다.</div>
        <div class="flow">
          <span class="fl"><span class="n">[1]</span> <b>입고</b>(상품관리▸재고탭) → 수불원장(입) → <b>현재고▲ · 이동평균단가</b></span>
          <span class="fl"><span class="n">[2]</span> <b>출고</b>(발주현황표 업로드) → 출고자료 → 수불원장(출) → <b>현재고▼</b></span>
          <span class="fl"><span class="n">[3]</span> <b>정산서</b>(출고장이 준 엑셀) → 매출·판매단가 이력 → <b>매출내역에서 [2]와 대사</b></span>
          <span class="fl"><span class="n">[4]</span> <b>재고현황 · 재고마감</b> ← 같은 원장 <span style="color:#5a6b7a">(재고현황 기준일 = 마감월 말일이면 재고마감 기말과 일치)</span></span>
          <span class="fl"><span class="n">[5]</span> 🔒 <b>마감 확정</b> → 기말재고 스냅샷 저장 + 그 달 수불 잠금 <span style="color:#5a6b7a">(다음 달 기초로 이월)</span></span>
        </div>
      </div>

      <%-- ★모든 화면 맨 위에 늘 있는 줄이라 설명서에도 맨 앞에 둔다.
             규칙(7개·대체 없음·자동셋팅 없음)을 고치면 이 칸도 같이 고칠 것. --%>
      <div class="g-sec">
        <h3>0-1. 화면 맨 위 공통 줄</h3>
        <table><tbody>
          <tr><td class="m">⭐ 자주 쓰는 메뉴</td><td>어느 화면에서든 <b>맨 위에 따라다니는</b> 바로가기 줄. 메뉴를 열면 <b>빈 자리에 저절로 담깁니다</b>(최대 <b>7개</b>).
            <details class="gx"><summary></summary><div class="gxb"><div style="margin-top:4px;color:#5a6b7a"><b>· 한 번 담기면 그대로</b> — 7개가 차면 <b style="color:#c0392b">새 메뉴가 옛 메뉴를 밀어내지 않습니다.</b> 바꾸려면 칩의 <b>✕</b>로 직접 내리고, 그 빈자리는 다음에 여는 메뉴가 채웁니다.<br>
            <b>· 처음에는 비어 있습니다</b> — 기본값을 미리 넣어 두지 않습니다(자리가 처음부터 차 있으면 내 메뉴가 들어갈 곳이 없어서).<br>
            <b>· ☆</b> 사이드바 메뉴 오른쪽 끝 별표로 직접 담을 수도 있습니다(담긴 것은 📌). <b>✕ 비우기</b>는 7칸을 통째로 비웁니다.<br>
            <b>· 브라우저에 저장</b>됩니다 — PC·브라우저마다 따로이고, 로그인 계정과는 무관합니다.</div></div></details></td></tr>
          <tr><td class="m">◀ 메뉴 접기</td><td>왼쪽 메뉴를 접어 <b>본문을 넓게</b> 씁니다(표가 한 화면에 더 들어옵니다). 접어도 위 <b>자주 쓰는 메뉴</b>로 이동할 수 있습니다. 버튼은 접으나 펴나 <b>같은 자리</b>.</td></tr>
          <tr><td class="m">⏰ 자동 로그아웃</td><td><b>30분 동안 조작이 없으면 자동 로그아웃</b>됩니다(29분에 예고). 서버가 다시 올라오면 로그인 화면으로 보냅니다.<details class="gx"><summary></summary><div class="gxb"><b>30분 동안 아무 조작이 없으면 저절로 로그아웃</b>됩니다(29분에 빨간 예고줄 — 마우스나 키보드를 움직이면 유지). 또 <b>서버가 재배포·재기동되면</b> 그 자리에서 로그인 화면으로 보냅니다 — 옛 화면·끊긴 세션으로 계속 쓰다 저장·조회가 이상해지는 것을 막는 장치입니다. 로그인만 다시 하면 됩니다.</div></details></td></tr>
        </tbody></table>
      </div>

      <div class="g-sec">
        <h3>1. 조회·대시보드</h3>
        <table><tbody>
          <tr><td class="m">출고현황표(대시보드)</td><td>발주현황표 엑셀을 올려 <b>출고장·사업장·품목별 출고량</b>을 작성합니다. 매출마감·재고차감의 원천.
            <details class="gx"><summary></summary><div class="gxb"><div style="margin-top:4px;color:#5a6b7a"><b>· 창고별 재고</b> 현재고·본사재고 칸에 마우스를 올리면 창고별 수량이 보입니다. <b>[🏬 창고별 재고 엑셀]</b>(합계 출력 옆) = 조회한 발주현황표 품목마다 납기수량 · 창고별 재고 · 본사재고 · 전체재고 · 출고 뒤 재고 · 부족(매칭코드는 주코드 한 줄로 합침).</div><div style="margin-top:4px;color:#5a6b7a"><b>· 대체 규칙</b> <b style="color:#c0392b">출고장 + 납품일자</b>가 같으면 기존 자료를 대체(출고일자는 보지 않음). 예전 것은 이력으로 내려가니 <b>잘못 올렸으면 다시 올리면</b> 됩니다.<br>
            <b>· [📤 …보기 / 업로드]</b> = 탐색기가 아니라 <b>미리보기</b>가 열려 지정 폴더 파일을 최신순으로 보여줍니다(최근 파일 자동 펼침). 상단에 📂폴더 지정 · 📄파일 선택 · ↻새로고침 · ℹ️도움말.<br>
            <b>· 출고일자</b>는 <b>엑셀의 납기일자</b> 그대로 — <b>출고장(김해·제주 포함) 구분 없이</b> 전 행이 같은 날짜로 저장됩니다(작성 전 화면에서 수정 가능).<br>
            <b>· 김해·제주 알림</b> 파일에 김해·제주 출고장이 있으면 반영 확인창에서 <b>출고일자 변경 여부</b>를 물어봅니다(자동 변경은 안 함 — 필요 시 확인창에서 직접 수정).<br>
            <b>· 이전 자료 알림</b> 마지막에 올린 것보다 출고일자가 앞서면 알려만 주고 <b>막지 않습니다</b>.<br>
            <b>· 가마감 vs 현 발주</b> 엑셀 헤더에 <b>입고장·존·버스번호·RT순번·수량·배송구분·특기사항</b> 이 두 번 나옵니다 — 
            <b style="color:#c0392b">현 발주를 쓰고</b>, 그 칸이 비어 있으면 가마감 칸을 씁니다. 가마감을 안 탄 직송 행은 가마감 칸이 통째로 비어 있어
            종전에는 <b>수량 0·배송구분 빈값</b>으로 들어갔습니다(2026-08-30 수정).<br>
            <b>· 입고장이 비면</b> 그 행은 번호 없이 <b>물류센터 자체</b>를 출고장으로 잡습니다(예: 평택물류센터1~4 → <b>평택물류센터</b>).<br>
            <b>· 배송/직송 구분</b> 직송 행(존·배송구분='직송')은 배송 입고장 줄에 안 섞고 <b>「○○물류센터 직송」</b> 줄로 따로 묶입니다(센터 블록 맨 아래 · 두 대시보드·엑셀출력 공통). 
            오산센터 묶음 안에서도 물류센터마다 <b>센터 합계 줄</b>을 따로 보여줍니다(2026-08-30).</div></div></details></td></tr>
          <tr><td class="m">출고세부조회</td><td>저장된 출고를 <b>3탭</b>(출고장▸품목 · 사업장별 · 품목별)으로 전환하며 조회.</td></tr>
          <tr><td class="m">출고현황이력조회</td><td>발주현황표를 <b>언제·몇 차로</b> 올렸는지와 그 발생내역을 일자별로.</td></tr>
          <tr><td class="m">택배출고관리</td><td>직송 출고를 <b>택배 발송 엑셀</b>로. 뽑은 줄은 「출력됨」으로 다음 조회에서 빠지고, 다시 뽑으려면 <b>[↺ 전체 포함]</b>.<details class="gx"><summary></summary><div class="gxb">출고일자의 <b>직송</b> 출고를 택배 발송 엑셀로. 주소·운임은 사업장의 택배정보(행에서 저장 가능). <b>엑셀로 뽑은 줄은 「출력됨」으로 기록</b>되어 다음 조회부터 자동 제외 — 발주현황표를 다시 올려도 새 줄만 나갑니다. 전부 다시 뽑으려면 <b>[↺ 전체 포함]</b>.</div></details></td></tr>
        </tbody></table>
      </div>

      <div class="g-sec">
        <h3>2. 매출 관리</h3>
        <table><tbody>
          <tr><td class="m">매출내역</td><td>출고장이 준 <b>정산서(엑셀) = 우리가 받을 금액</b>. 올려서 우리 출고와 <b>대사</b>합니다(납기일자 + 출고장 + 품목코드).<details class="gx"><summary></summary><div class="gxb"><b>출고장이 준 정산서(엑셀)</b> = 우리가 <b>받을 금액</b>. 우리 출고와 나란히 놓고 <b>빠진 게 없는지 대사</b>합니다. 엑셀은 출고장 기준이라 뒤집어 담습니다(<b>입고량→출고량 · 단가→판매단가 · 매입금액→매출액</b>). 저장하면 판매가 이력에도 들어가 매출마감 단가가 <b>실제 확정가</b>가 됩니다.
            <div style="margin-top:4px;color:#5a6b7a"><b>· 4탭</b> ①출고장별 합계액(받을 금액·차이·상태) ②출고장▸품목 ③출고장▸사업장(수량만) ④정산서 원본. 모두 물류센터로 묶고 펼치면 개별 출고장.<br>
            <b>· 기간 버튼</b> 당일(기본)·1주일(최근 7일)·해당월(1일~오늘) 은 누르면 바로 조회, 그 밖은 날짜를 고르고 [조회].<br>
            <b>· 짝 맞추기</b> 납기일자+출고장+품목코드(합계 대 합계). 짝 없는 출고=<b style="color:#c0392b">미정산</b>(청구 누락 후보), 짝 없는 정산=<b style="color:#c0392b">출고미상</b>.</div></div></details></td></tr>
          <tr><td class="m">매출 반품내역</td><td>정산서 · 판매 등록 · 거래처 발주의 <b>반품 줄을 한 목록</b>으로(조회 전용 · 품목별 / 출고장·거래처별 / 월별 · 반품율).<details class="gx"><summary></summary><div class="gxb">반품을 <b>한 목록</b>으로 봅니다(조회 전용) — <b>정산서</b>의 반품 줄(출고장까지만 · 사업장은 정산서에 없음) · <b>판매 등록</b>의 반품·불량반품 줄 · <b>거래처 발주</b>(토더·대상·동원홈푸드)의 반품 줄. 기간·원천·출고장/거래처·검색으로 거르고, <b>품목별 · 출고장·거래처별 · 월별</b> 탭에서 줄을 누르면 내역이 펼쳐집니다. 엑셀은 지금 보는 탭 그대로.</div></details></td></tr>
          <tr><td class="m">판매 등록 / 수금 등록</td><td>정산서 밖의 <b>직접 판매</b> 전표와 <b>수금</b> 전표(오른쪽에 거래처 원장). 💬 카톡 주문 가져오기 · 📥 엑셀 업로드 · 🖨 거래명세표 · 카톡·이메일 보내기 · 📨 전송이력 · 💰 미수 현황.<details class="gx"><summary></summary><div class="gxb">정산서 밖의 <b>직접 판매</b> 전표와 <b>수금</b> 전표. 오른쪽에 그 거래처 원장이 함께 뜹니다. <b>[💬 카톡 주문 가져오기]</b> — 카톡 주문 글을 오른쪽 서랍에 붙여넣으면 거래처 ▸ 품목 ▸ 수량으로 갈라 보여 주고, 체크한 줄을 <b>[→ 판매등록으로]</b> 넘겨 명세에서 확인한 뒤 <b>기존 [저장]</b>으로 저장합니다(서랍에서 직접 저장하지 않음). 카톡 원문은 판매메모·줄 비고에 남습니다. 수금 등록 오른쪽 <b>[💰 미수 현황]</b> 탭 = 판매는 있는데 수금이 덜 된 거래처를 미수 큰 순으로(검색 · 「미수 있는 곳만」 · 경과 일수) — 줄을 누르면 그 거래처가 왼쪽 전표에 올라갑니다(거래처별 채권·채무와 같은 식). 판매 등록 위쪽 <b>[📥 판매자료 엑셀업로드]</b>(카톡 주문 가져오기 앞) = 구전산(옛 전산) 매출 엑셀(첫 줄 머리글 : 판매일자·거래처코드/거래처명·상품코드·BOX/EA·단가 — 공급가·부가세·판매금액이 있으면 그 값 그대로)을 올리면 <b>판매일자 + 거래처</b>별 전표로 묶어 미리 보여 주고(거래처·상품이 안 맞는 빨간 칸은 눌러서 고름 · 매칭코드는 주코드로 · 이미 있는 전표는 체크가 꺼짐), <b>올린 내용을 표에 다 보여 준 뒤</b> <b>[선택 전표 저장]</b>을 눌러야 전표마다 기존 저장과 같은 길로 저장됩니다(자동 저장 없음) — 전표 메모에 「[엑셀 업로드 파일명]」. 판매 전표를 <b>삭제</b>하거나 <b>수량을 고쳐 저장</b>할 때도, 그 전표 뒤에 <b>재고조정</b>을 한 품목이 있으면 확인창에 「현재고 70 → 83」처럼 알려 줍니다(막지는 않습니다 — 매입 등록과 같은 경고). <b>지운 판매전표</b>는 목록의 「품목」 칸에 품목을 넣고 조회하면 맨 아래 회색 「🗑 지운 전표」 묶음에 나오고(보기만), 품목을 몰라도 목록 오른쪽 <b>[🗑 삭제 전표]</b>에서 봅니다(검색기간에 판매일자가 있거나 그 기간에 지운 전표) — 줄의 <b>[↩ 되살리기]</b>로 전표와 출고를 되살릴 수 있고, 같은 거래처·같은 금액의 전표가 이미 있으면(중복 의심) 빨간 경고가, 지운 뒤 재고조정을 한 품목이 있으면 「현재고 128 → 83」 경고가 확인창에 뜹니다.
            <br><b>💬 카톡 주문 가져오기</b>(2026-09-04) — 카톡으로 온 주문 글을 그대로 붙여넣으면 <b>거래처 ▸ 품목 ▸ 수량</b>으로 갈라 표로 보여 줍니다(여러 날·여러 업체 한 번에).
            「*우리푸드」 같은 줄이 거래처, 「숫자+박스/개」 줄이 품목(<b>「복숭아자두--2」처럼 단위 없이 오면 박스</b> — 한 줄에 「*세진유퉁  복숭아자두--2 레드자몽--1 …」로 이어 와도 품목마다 갈라 줍니다), 「~보다 ~ 많게」 문장은 수량으로 넣지 않고 노란 줄로만. 우리 상품은 그 거래처 매칭코드로 <b>추정</b>만 하므로
            초록(매칭)·노랑(추정)·빨강(미연결)을 보고 고친 뒤, 거래처 줄의 <b>[→ 담기]</b>(명세로 가져가 검토 후 저장) 또는 <b>[💾 저장]</b>(거래처별 전표 바로 저장). <b>[📥 엑셀 출력]</b>은 분류 결과 전 줄.
            <br><b>🖨 거래명세표</b>(2026-09-09) — 지금 화면의 전표를 <b>A4 거래명세서</b>로. 누르면 조건 창이 뜹니다 —
            ① <b>정렬</b>(입력순서/조회번호) · <b>금액</b> · <b>단가</b> · <b>잔고</b> · <b>반전</b> · <b>박스단가</b> · <b>단가변동</b> · <b>부가세</b> 출력 여부,
            ② <b>한 장에 품목 몇 줄</b> · <b>공급자용·공급받는자용을 한 장에 모두</b> 인지 <b>두 장</b>인지(한 부만 찍기도 가능). <b>바코드는 찍지 않습니다.</b>
            품목이 넘치면 장이 늘고(1/2·2/2) 합계·이하여백은 마지막 장에만. 새 창에 그린 뒤 브라우저 인쇄로 나갑니다 — <b>저장 전 전표도</b> 그대로 찍힙니다.
            <b>공급받는자</b> 칸(상호·사업자번호·주소·<b>이메일</b>)은 <b>거래처 정보</b>에서, <b>공급자</b> 칸은 <b>회사 정보</b>에서 옵니다.
            <b>주소·품명·규격이 칸을 넘치면 글자를 한 단계 줄여 두 줄</b>로 접힙니다(줄 높이는 그대로라 장수는 안 바뀜 · 발주서 인쇄도 같음, 2026-09-10).
            <b>업태·종목·계좌·공지사항</b>은 조건 창에서 적고 <b>[💾 저장]</b>을 누르면 서버에 남아 <b>다른 PC에서도, 거래처에 보낸 명세서에도</b> 같게 찍힙니다(2026-09-09).
            <br><b>💬 카톡 · ✉ 이메일 · 🔗 링크로 보내기</b>(2026-09-09) — <b>발주서와 같은 방식</b>입니다.
            거래처가 <b>로그인 없이</b> 그 전표 하나만 보는 주소를 만들어 보냅니다(받는 쪽 화면에서 인쇄·PDF 저장 가능).
            <b>저장된 전표만</b> 보낼 수 있고, 주소는 <b>처음 보낼 때 한 번</b> 만들어져 다시 보내도 같습니다.
            <b>★위 ①②에서 고른 조건 그대로 보입니다</b>(2026-09-10) — 인쇄 방식(한 장에 모두·두 장·한 부만)·줄 수·금액·단가·부가세·반전·박스단가·정렬은 물론
            <b>잔고·단가변동</b>까지 <b>[👁 미리보기]로 본 그 모양</b>으로 나갑니다. <span style="color:#b45309">그전에 보낸 링크는 종전 모양(공급받는자용 한 부)대로 그대로 열립니다.</span>
            잔고는 <b>보낼 때의 금액</b>이 그대로 찍힙니다(나중에 열어도 안 변합니다).
            <b>[✉ 이메일]</b> 은 수신자 주소를 고르거나 넣고 <b>[저장]</b> 을 체크하면 그 주소가 <b>거래처 정보</b>에 남아 다음에 자동으로 채워집니다.
            메일 계정을 넣기 전에는 <b>이 PC 의 메일 프로그램</b>이 열립니다(웹메일만 쓰면 [Gmail 로 열기]·[📋 내용 복사]).
            서버 발송은 몇 초 걸립니다 — 누르면 단추가 <b>「⏳ 보내는 중…」</b>으로 잠기니 <b>한 번만</b> 누르세요(다시 누르면 그만큼 또 나갑니다 · 2026-09-10).
            <span style="color:#b45309">잘못 보냈으면 그 전표의 링크를 내려 달라고 하세요 — 주소를 지우면 즉시 안 열립니다.</span>
            <br><b>📨 전송이력</b>(2026-09-10, 작업 단추 줄 맨 끝 · ✖ 삭제하기 뒤) — <b>언제 · 누구에게 · 어떤 방법으로</b> 보냈는지 남습니다.
            <b>[이 전표]</b> 탭은 지금 명세서의 이력, <b>[전체 이력]</b> 탭은 기간·거래처로 훑어봅니다(최근 500건).
            <span style="color:#b45309"><b>실제로 나간 것만</b> 남습니다 — 💬 카톡 공유 · ✉ 이메일(서버 발송).</span> 🔗 링크 복사 · 📋 내용 복사 · 메일 프로그램 · Gmail 은 주소를 쥐거나 창을 연 것뿐이라 남기지 않습니다.
            메일이 <b>실패</b>하면 그 사유까지 함께 남습니다(「보냈는데 안 왔다」를 가릴 수 있는 유일한 기록).
            <br><b>읽음 · 열람</b> — <b>✉ 읽음</b> = 받는 쪽이 메일을 열었음(메일 프로그램이 그림을 막으면 안 잡힘 — <b>표시 없음 ≠ 안 읽음</b>) ·
            <b>👁 열람</b> = 보낸 주소로 명세서를 실제로 열어 봤음(이쪽이 더 확실). 줄마다 <b>[↻ 재전송]</b> = 같은 수단·같은 받는 곳으로 다시(이메일은 창에 채워 열고 사람이 [발송]).
            다른 전표 줄은 <b>[📂 전표 열기]</b>로 그 전표부터 엽니다. 창의 <b>[🔄 새로고침]</b>으로 읽음 상태를 다시 읽어 옵니다.</div></details></td></tr>
          <tr><td class="m">매출마감</td><td>출고 × <b>납기일자 시점 단가</b>로 매출·매입·매출총이익을 냅니다. 출고장별·사업장별·품목별 3탭 · 검색 · <b>[🏬 출고장]</b> 고르기.<details class="gx"><summary></summary><div class="gxb">출고 × <b>납기일자 시점 단가</b> → 매출·매입·매출총이익(순마진은 마감현황에서 비용을 뺀 값). 출고장별(오산센터 등 2단)·사업장별·품목별 3탭, 품목 검색 공통. <b>토더 발주</b>는 정산서 없이 저장하면 곧 매출 — 수량 × 토더 판매가(엑셀 매입가, 부가세 포함), 근거 「토더」 · 받을 곳 = 거래처 「토더」(채권·채무·일계장에도). 반품은 토더 발주 등록의 저장 목록에서 수량을 고친다. 검색칸 옆 <b>[🏬 출고장 ▾]</b> 콤보로 출고장을 전체·하나·여러 곳(체크) 골라 볼 수 있다 — 세 탭의 합계가 함께 바뀐다(2026-11-18).</div></details></td></tr>
          <tr><td class="m">토더 · 대상 · 동원홈푸드 등록</td><td>정산서 없이 <b>발주가 곧 출고·매출</b>인 거래처 셋. 엑셀을 올려 사업장·품목코드를 맞추고 저장하면 그 날짜 재고가 빠지고 매출이 섭니다.<details class="gx"><summary></summary><div class="gxb">정산서 없이 <b>발주가 곧 출고·매출</b>인 거래처 셋 — 엑셀(토더 「상품별 발주 목록」 · 대상 배송요청 표 · <b>동원홈푸드 「직송발주정보_주문내역」</b>)을 올려 사업장코드·품목코드를 넣고 저장하면 그 날짜 재고가 빠지고 매출(수량 × 판매가)이 선다. 동원홈푸드는 엑셀에 단가가 없어 <b>지난 저장 → 계약단가 → 상품 판매가</b> 차례로 채우고 고친다(부가세 별도 · 수량 = 출고단위 BOX 그대로). 코드 짝은 한 번 저장하면 다음부터 자동(동원 상품코드를 매칭코드에 걸어 두면 처음부터 자동). 저장 뒤 목록에서 코드·수량(반품 = 줄이기, 0 = 전량)·단가를 고친다. <b>[📒 동원홈푸드 매출장부]</b> = 배송처·배송일자별 일계·소계·합계·공급가액·부가세 엑셀(송부용). 거래처 「동원홈푸드」(DONGWON) — 채권·채무·일계장·마감(근거 「동원」)에도 같은 식. 저장 목록 조회줄의 <b>품목코드</b> 칸(DC 발주 등록도 같다) — 치는 대로 기간 안 목록을 품목코드·우리 품목·품목명으로 거른다(Esc = 지우기).</div></details></td></tr>
          <tr><td class="m">매출 관리 ▸ 실적그래프 ▸ 매출실적(월별/일자별)</td><td>매출액·매입액·순마진 그래프+표. <b>금액 기준은 마감현황과 동일</b>(매출 = 정산서 + 정산서 없는 출고의 추정 + 직접판매). <b>최근이 왼쪽</b>. <span style="color:#b45309">매입가 미등록 품목은 매입액 0이라 마진이 커 보입니다.</span></td></tr>
        </tbody></table>
      </div>

      <div class="g-sec">
        <h3>3. 매입 · 재고 관리</h3>
        <table><tbody>
          <tr><td class="m">매입 등록 / 지급 등록</td><td>매입 전표와 <b>지급</b> 전표(오른쪽에 거래처 원장). 단가가 지난 매입과 다르면 <b>▲▼</b>로 알립니다 · 💰 미지급 현황 탭.<details class="gx"><summary></summary><div class="gxb">매입 전표와 <b>지급</b> 전표. 오른쪽에 그 거래처 원장이 함께 뜹니다. 지급 등록 오른쪽 <b>[💰 미지급 현황]</b> 탭 = 매입은 있는데 지급이 덜 된 매입처를 미지급 큰 순으로(검색 · 「미지급 있는 곳만」 · 마지막 지급 달 · 경과 일수) — 줄을 누르면 그 매입처가 왼쪽 전표에 올라갑니다(수금 등록 미수 현황과 같은 식). 매입 전표를 <b>삭제</b>하거나 <b>수량을 고쳐 저장</b>할 때, 그 전표 뒤에 <b>재고조정</b>을 한 품목이 있으면 확인창에 「현재고 320 → 70」처럼 알려 줍니다(조정으로 맞춘 재고가 그만큼 달라지므로 — 막지는 않습니다. 삭제·저장 뒤 재고 일괄조정으로 다시 맞추세요). <b>지운 매입전표</b>는 목록의 「품목」 칸에 품목을 넣고 조회하면 맨 아래 회색 <b>「🗑 지운 전표」</b> 묶음에 보입니다(매입일자 · 번호 · 거래처 · 수량 · 지운 때 · 지운 사람). 그 줄의 <b>[↩ 되살리기]</b>를 누르면 전표와 입고가 되살아납니다 — 같은 거래처·같은 금액의 전표가 이미 있으면(중복 의심) 빨간 경고가, 지운 뒤에 재고조정을 한 품목이 있으면 「현재고 681 → 1,280」 경고가 확인창에 함께 뜹니다. 같은 날 그 번호가 그새 쓰였으면 다음 번호로 되살립니다. 품목을 몰라도 목록 오른쪽 <b>[🗑 삭제 전표]</b>를 누르면 검색기간에 매입일자가 있거나 그 기간에 지운 전표가 모두 나오고, 거기서도 되살릴 수 있습니다. 창 안에서 기간을 바꾸거나 <b>거래처·품목코드·품목명</b>으로 찾을 수 있고(품목으로 찾으면 줄에 「🔎 그 품목 250」), 줄을 누르면 그 전표의 품목별 수량이 펼쳐집니다(목록의 수량은 전 품목 합). 펼친 품목에는 체크가 있어(전체 선택 · 개별 선택) <b>되살릴 품목만 골라</b> 그 전표를 되살릴 수 있습니다 — 일부만 되살리면 전표 합계는 그 품목만으로 다시 계산되고 나머지 품목은 지운 채로 남습니다. 되살리기는 전표 한 건씩입니다. 판매 등록의 [🗑 삭제 전표]도 같습니다. 같은 내용이 품목별재고현황 수불 내역의 「🗑 삭제된 입고」 줄에도 나옵니다.
            <div style="margin-top:4px;color:#5a6b7a"><b>· 이전 단가와 다르면 알려 줍니다</b>(2026-09-13) 상품을 담으면 그 거래처의 <b>지난 매입 단가</b>가 들어오고, 단가를 고쳐 지난 매입과 달라지면 단가 칸에 <b style="color:#c0392b">▲</b>(오름)·<b style="color:#1d4ed8">▼</b>(내림) 표시가 붙고(마우스를 올리면 이전 단가·그 날짜), 명세 밑에 <b>지금 작업한 줄</b>의 안내줄이 뜹니다(누르면 그 줄로 갑니다 — 다른 줄은 ▲▼ 표시로만 남습니다). 지난 매입이 없으면 <b>상품 매입가</b>와 비교합니다. <b>매입분</b>으로 담은 줄은 목록 단가를 그대로 두고 다르면 표시만 합니다(<b>이전 비고</b>는 비고 칸이 비어 있으면 함께 들어옵니다). <b>값은 바뀌지 않고 저장도 막지 않습니다</b> — 알리기만 합니다.</div></div></details></td></tr>
          <tr><td class="m">발주서 관리</td><td>거래처에 보낼 <b>발주서</b>를 만듭니다 — 저장 후 <b>🖨 인쇄 · 📥 엑셀 · 💬 카톡 공유</b>(받는 쪽은 로그인 없이 발주서만 봅니다) · <b>📦 매입전환</b>(실제 들어온 날로 매입전표 생성). 매입전표·재고와는 별개입니다. <b>입고예정일</b>(2026-12-08, 담당자 옆 칸)을 적어 두면 예정일 <b>3일 전부터 로그인할 때</b> 「📦 입고 예정 발주」 창에 뜹니다 — 다 들어오거나 남은 줄을 마감하면 빠지고, 예정일이 지나도 안 들어왔으면 「n일 지남」으로 계속 뜹니다(30일까지). 목록 「입고예정」 칸에 D-n 표시.
            <details class="gx"><summary></summary><div class="gxb"><div style="margin-top:4px;color:#5a6b7a"><b>· 상품 넣기</b>(2026-09-07) 팝업에서 <b>줄을 누르면 한 개</b>가 그 자리에 들어가고 닫힙니다. <b>여러 개</b>는 왼쪽 <b>☑</b> 를 체크한 뒤 <b>[선택한 N개 담기]</b> — <b>체크한 차례대로</b> 줄이 생깁니다(검색어를 바꿔도 체크는 남으므로 나눠 찾아 한 번에 담을 수 있습니다). 머리글 ☑ = 지금 목록 전체.</div>
            <div style="margin-top:4px;color:#5a6b7a"><b>· [📋 발주서]</b>(2026-10-30, 일괄등록 옆) 이 전표에 연결된 발주서를 보여 줍니다 — 발주 수량 · 기입고 · 잔량 · <b>이 전표</b>(지금 명세에서 그 발주 줄에 연결된 수량) · 🖨 발주서 인쇄. [발주분]으로 담았거나 발주서관리 [📦 매입전환]으로 만든 전표만 발주서가 있고, 연결이 없으면 안내만 뜹니다.</div>
            <div style="margin-top:4px;color:#5a6b7a"><b>· 칸 폭 조절</b>(2026-09-07) 명세·발주서 목록의 <b>머리글 오른쪽 경계를 끌면</b> 그 칸이 넓어지고 좁아집니다(<b>더블클릭</b> = 처음 폭으로). 조절한 폭은 <b>이 컴퓨터에 남아</b> 다음에 들어와도 그대로입니다.</div>
            <div style="margin-top:4px;color:#5a6b7a"><b>· 📨 전송이력</b>(2026-09-10) <b>언제 · 누구에게 · 어떤 방법으로</b> 보냈는지 봅니다 — 거래명세표와 <b>같은 목록·같은 규칙</b>입니다. <b>[이 전표]</b> = 지금 발주서, <b>[전체 이력]</b> = 기간·거래처로 훑어보기. <span style="color:#b45309">💬 카톡 공유만 남고, 🔗 링크 복사는 보낸 것이 아니라 남기지 않습니다.</span> <b>👁 열람</b> = 받는 쪽이 그 주소로 발주서를 열어 봤음 · 줄마다 <b>[↻ 재전송]</b>(같은 수단으로 다시) · 다른 발주서 줄은 <b>[📂 전표 열기]</b>.</div>
            <div style="margin-top:4px;color:#5a6b7a"><b>· 🗂 삭제 이력 · 복구</b>(2026-10-26) 목록 조회줄 오른쪽 단추 — 위 조회기간(발주일자)·거래처 조건으로 <b>지운 발주서</b>를 보여 줍니다. 골라서 <b>[↩ 선택 복구]</b> 하면 <b>지울 때 모습(마지막 저장분)</b> 그대로 돌아오고 매입전표와의 입고·잔량 연결도 다시 잡힙니다. <span style="color:#b45309">같은 날 같은 번호를 그 사이 다른 발주서가 받았으면 그 날의 다음 번호로 바뀌어 살아납니다(⚠ 표시).</span> 대시보드 발주목록의 「등록」 표시는 되살아나지 않습니다.</div></div></details></td></tr>
          <tr><td class="m">매입 반품내역</td><td>매입 등록의 <b>반품·불량반품 줄</b>을 모아 봅니다(조회 전용 · 매입처·품목·월별 · 반품율).<details class="gx"><summary></summary><div class="gxb"><b>매입 등록</b>의 반품·불량반품 줄을 모아 봅니다(조회 전용). 매입처·품목·월별 묶음과 <b>반품율</b>(반품액 ÷ 같은 기간 매입액). 수량이 음수인 반품 줄은 「반품 취소」(반품을 되돌린 줄), 거래구분 매입에 음수 수량으로 넣은 옛 줄은 「매입(음수)」로 함께 나옵니다.</div></details></td></tr>
          <tr><td class="m">입고내역</td><td>전체 품목 <b>입고 거래 목록</b> — 기간·검색·페이징·합계.</td></tr>
          <tr><td class="m">매입마감</td><td><b>입고 기준</b> 당월 매입을 매입처·품목별로 집계(매입단가 = 가중평균). 조회줄 <b>🔎 품목코드/품목명 검색</b>(묶음·합계·건수도 거른 것만 · Esc = 해제).</td></tr>
          <tr><td class="m">재고현황</td><td><b>지금 재고 = 입고 − 출고 ± 조정</b>. 품목 줄을 누르면 아래 <b>수불 내역</b>(근거)이 나옵니다 · 음수면 입고 누락 신호 · <b>재고 일괄조정은 관리자 승인 뒤</b> 반영됩니다.<details class="gx"><summary></summary><div class="gxb">실시간 현재고 = <b>입고 − 출고</b>(수불원장 하나만 봄). <b>기준일</b> 비움=현재고 / 날짜=그날까지 기말 → 마감월 말일로 맞추면 재고마감과 대사. <b>음수</b>면 입고 누락 신호. 품목 행 클릭 → 아래 <b>수불내역</b>(근거). <b>🏷 매입처별</b> = 품목을 대표 매입처(가장 최근 입고 매입처 → 없으면 상품마스터 거래처)로 묶어 소계와 함께(매입처 줄 클릭 = 접기). <b>🔄 출고반영 재집계</b>는 과거 보정용으로만. <b>🧹 서브코드 재고 정리</b>(재고 관리 메뉴) = 주코드에 매칭된 서브코드에 남은 재고를 찾아, 서브코드로 잡힌 매입은 [매입등록에서 열기]로 주코드로 바꾸고 남은 재고는 0으로 조정(기본 주코드에 합침 · 재고 일괄조정 [조정 이력]에서 되돌리기). <b>② 수불 내역</b>은 달마다 맨 위에 <b>「▣ 2026-10 합계」</b> 줄(입고·출고·조정 구분별 수량·금액 합 · 건수 · 달 이름 옆 <b>총합계</b> = 그 달 재고 증감 = 입고 − 출고 ± 조정 · 줄 오른쪽에 그 달의 <b>입고 · 출고 · 해당월재고</b>(그 달 말까지의 재고 — 기간 단추와 무관) · 조정이 있는 달은 「조정 +58 (전 -53 → 수정재고 5)」처럼 맞춘 재고도 — 월별 출고현황 입고내역 머리에도 같은 글자)이 붙는다(2026-11-18). <b>재고 일괄조정 = 승인 뒤 반영</b>(2026-11-18) : 총괄관리자·부관리자가 아닌 직원이 [승인 요청]을 누르면 재고는 그대로 두고 요청만 쌓인다 → 관리자가 재고 일괄조정 화면 위 <b>「승인 요청」</b> 목록에서 [승인](그때 재고 반영 · 조정 이력에 남음) 또는 [반려](사유 필수). 요청한 사람은 대기 중인 제 요청을 [요청 취소]할 수 있다. 관리자가 직접 저장하면 종전대로 바로 반영. 상품코드등록 수정 창의 재고수량 칸도 같은 규칙. 목록 표 밑 <b>높이 막대</b>(끌기 · [▲ 줄이기][▼ 늘리기] · 더블클릭 = 처음 높이)로 목록과 조정 이력의 높이를 나눈다. 승인 대기 건수는 관리자에게 왼쪽 메뉴 「재고 관리 ▸ 재고 일괄조정」 옆 <b>빨간 배지</b>로 보인다(30초마다 갱신 · 새 요청이 오면 아래 알림 한 번). <b>요청한 직원에게도 결과가 온다</b> — 승인·반려되면 같은 메뉴 배지와 알림(반려는 사유까지), 재고 일괄조정 화면 위 「📬 내 요청 결과」 띠에서 보고 [확인했습니다]를 누르면 사라진다. 띠는 <b>표</b>로 — 요청마다 어떤 상품이 전 → 후 · 증감 얼마로 승인·반려됐는지 한 줄씩, 많으면 표 안에서 스크롤. 승인하는 쪽의 「승인 요청」 표도 같은 꼴(요청마다 상품별 전 → 후 · 증감이 바로 보이고 [승인][반려] 단추는 오른쪽에 늘 붙어 있다). ② 수불 내역의 <b>조정</b> 줄은 수량 칸에 「전 30 → 수정재고 31 (증감 +1)」처럼 조정 전 → 후 재고와 증감을 함께 보인다(조정 줄의 수량은 입력한 수량이 아니라 증감이다 — 월별 출고현황 하단 입고내역·[입·출고 나누어보기] 창의 조정 줄도 같다(그 창에도 승인 대기 묶음이 요약표 밑에 선다) · 가장 최근 조정 줄에는 청록 「최근재고」 표가 붙는다(= 최근에 수정한 현재고 · 그 줄 위의 출고 가운데 조정할 때 이미 올라와 있던 것은 회색 「수정재고에 포함」 표 — 최근재고에서 다시 빼지 않는다 · 월별 출고현황 하단 출고내역에도 줄 맨 뒤에 「올린 시간」, 수량 앞에 같은 표가 붙는다 · ② 수불 내역의 등록일시 칸도 출고 줄은 처음 올린 시간을 앞에 보이고 재고 줄이 다시 만들어진 때(정산서 도착·재집계)는 뒤에 작게 「↻ 09-21 11:13」 — 월별 출고현황 「올린 시간」 칸도 같은 모양) · 나누어보기 창의 표마다 밑의 막대로 높이를 늘리고 줄인다). 승인을 기다리는 조정 요청은 ② 수불 내역 맨 위에 노란 <b>「⏳ 승인 대기」</b> 줄로 미리 보인다(아직 재고·합계에는 안 들어간다 — 승인되면 진짜 조정 줄로 바뀐다 · 월별 출고현황 하단 입고내역 맨 위에도 같은 줄). 재고 일괄조정·상품코드등록의 <b>수정EA 칸은 입수수량이 1 이면 잠긴다</b> — 센 수량은 수정BOX 칸에 넣는다(입수수량을 2 이상으로 고치면 열린다). 재고 일괄조정의 위 목록에서 <b>줄을 누르면 아래 [조정 이력]이 그 상품 것만</b> 보인다(「고른 코드」 표의 ✕ = 전체 이력). ② 수불 내역의 <b>등록자</b> 칸도 출고 줄은 등록일시 칸과 같은 모양 — 앞 = 발주현황표·정산서를 <b>처음 올린 사람</b>, 뒤의 작은 「↻ 이름」 = 그 재고 줄을 다시 만든 사람(정산서를 올렸거나 재집계를 돌린 사람). 두 사람이 같으면 이름 하나만 보입니다. [입·출고 나누어보기] 창의 세 표에도 맨 뒤에 같은 <b>등록자</b> 칸이 있습니다. ② 수불 내역 맨 위의 회색 <b>「🗑 삭제된 입고」</b> 줄 = 지운 매입전표의 입고(매입일자 · 수량 · 매입처 · 전표번호 · 지운 때 · 지운 사람) — 이미 재고에서 빠진 수량이라 현재고·달 합계에는 안 들어갑니다. 최근 재고조정 <b>뒤에</b> 지운 것이면 빨간 글씨로 「조정 뒤 삭제 — 그때 맞춘 재고가 n 줄었습니다」가 붙습니다(재고 일괄조정으로 다시 맞추세요). <b>지운 판매전표</b>도 같은 자리에 <b>「🗑 삭제된 출고」</b> 줄로 나옵니다 — 판매전표를 지우면 그 출고가 재고로 되돌아와 현재고가 그만큼 <b>늘어납니다</b>(조정 뒤에 지웠으면 빨간 글씨 「그때 맞춘 재고가 n 늘었습니다」). ② 수불 내역에서 <b>최근재고(조정) 줄 위의 줄</b>에는 수량 앞에 <b>「재고 n」</b>(그 줄까지 반영한 재고)이 붙어 손으로 세지 않아도 됩니다 — 맨 윗줄의 숫자가 지금 현재고·해당월재고입니다. 조정한 뒤에 그 앞 날짜의 전표를 지우거나 고쳤으면 조정 줄에 빨간 「변동 ±d → n」(수정재고가 아니라 n 에서부터 셈 — 지운 전표는 맨 위 삭제된 입고·출고 줄에, 그 줄이 없으면 정산서 도착·재집계로 앞 출고가 다시 잡힌 것). <b>수정재고 고정(2026-11-25)</b> : 이 날부터 저장한 재고조정은 그 수정재고가 기준으로 고정된다 — 현재고 = 수정재고 + 조정한 날짜부터의 입고·출고. 조정한 날짜보다 앞 날짜의 전표를 지우거나 고치거나 뒤늦게 넣어도 현재고는 달라지지 않는다(조정 줄에 🔒 · 「변동」 없음). 그 전에 한 조정은 종전대로이고, 다시 조정하면 그때부터 고정된다. 매입·판매 등록은 고정된 품목을 맞춘 날짜보다 앞 날짜로 저장할 때 「🔒 저장해도 현재고가 달라지지 않습니다」를 한 번 알린다(막지 않음). <b>기준일</b>은 지난 날짜면 그날까지의 재고, <b>오늘이나 그 뒤 날짜면 지금 재고</b>입니다 — 내일 납기로 오늘 이미 올라온 출고도 빠진 수량이라 월별 출고현황 「현재고 (지금)」·재고 일괄조정과 같은 숫자가 나옵니다. <b>재고 일괄조정</b>에서도 위 목록의 줄을 고르면, 그 상품의 최근 조정이 어긋나 있을 때 「🔎 해당코드 조정이력」 탭 이름 옆과 그 탭의 최근 조정 줄에 같은 빨간 「변동 ±d → n」이 붙습니다(재고조정은 재고를 그 숫자로 고정하는 것이 아니라 차이만큼 더해 주는 것이라, 조정한 뒤에 그 앞 날짜의 입고·출고가 바뀌면 맞춰 둔 재고도 달라집니다 — 실물을 세어 다르면 다시 조정). 목록에서도 어긋난 상품은 <b>상품명 옆에 빨간 「변동」</b>이 붙고, 조회줄 <b>[변동만]</b>으로 그 상품만 볼 수 있습니다(옆 숫자 = 어긋난 상품 수).</div></details></td></tr><tr><td class="m">코드 상태와 재고</td><td>출고가 올라올 때 그 코드가 <b>삭제되지 않은 상품</b>이어야 재고에서 빠집니다. <b>① 거래중지</b> — 출고는 그대로 빠지고, 풀어도 재고 그대로 · <b>② 삭제</b> — 지운 뒤 올라온 출고는 안 빠지다가 <b>되살리면 한꺼번에</b> 빠짐 · <b>③ 나중 등록</b>(출고가 먼저 올라온 코드) — <b>등록하면 한꺼번에</b> 빠져 재고가 <b>마이너스</b>로 시작.<details class="gx"><summary></summary><div class="gxb">출고가 올라온 순간 그 코드가 <b>삭제되지 않은 상품</b>으로 등록돼 있어야 재고에서 빠집니다(거래중지 여부는 상관없습니다). <br>① <b>거래중지 코드</b> = 상품을 거래중지해도 그 뒤에 올라오는 출고는 <b>그대로 재고에서 빠집니다</b>(거래중지는 새 전표(매입·판매)에 못 쓰게 막는 표시일 뿐입니다). 나중에 <b>중지를 풀어도 재고는 달라지지 않습니다</b>(예 : 재고 10 → 중지한 뒤 출고 2개가 올라옴 → 재고 8 → 중지를 풀어도 8 · 알림 없음. 드물게 안 붙어 있던 출고가 있으면 풀 때 붙이고 알립니다). <br>② <b>삭제 코드</b> = 상품을 지우면 그 뒤에 올라오는 출고는 <b>재고에서 빠지지 않습니다</b>(프로그램이 그 상품을 못 찾습니다). 나중에 <b>되살리면 그동안의 출고가 한꺼번에 빠집니다</b>(예 : 지운 뒤 출고 2개가 올라옴 → 되살리면 재고가 2 줄어듦 · 알림이 뜹니다). <br>③ <b>나중에 등록한 코드</b> = 상품을 등록하기 <b>전에 출고가 먼저 올라온</b> 경우입니다. 그 출고는 재고에서 빠지지 않고 있다가, <b>상품을 등록하면 한꺼번에 빠집니다</b> — 그래서 새로 등록한 상품인데 재고가 0 이 아니라 <b>마이너스</b>로 보입니다(예 : 등록 전에 출고 3개 → 등록하면 재고 −3 · 창고에 실제로 7개 있으면 재고를 7로 맞추면 됩니다 · 알림이 뜹니다). <br>※ ②·③ 모두 마감 확정한 달의 재고는 그대로 둡니다.</div></details></td></tr>
          <tr><td class="m">월별 출고현황</td><td>사업장 ▸ 품목별 <b>월 출고량</b> + 맨 윗줄 현재고. 칸을 누르면 아래 <b>출고내역·입고내역</b>.<details class="gx"><summary></summary><div class="gxb"><b>사업장 ▸ 품목</b>별 월 출고량 + 맨 윗줄 현재고(끝날짜가 <b>오늘이거나 그 뒤면 지금 재고</b> = 품목별재고현황과 같은 숫자 · 지난 날짜면 그날까지). 출고량은 <b>납기일자</b> 기준으로 그 날 <b>정산서가 있으면 정산서</b>, 없으면 발주현황표(라벨수량) + <b>토더·대상 발주</b>(정산서 날에도) + <b>판매전표</b>(거래처가 사업장 자리, 「(판매전표)」) — 품목별재고현황(재고 원장)과 같은 규칙(2026-10-26). 셀을 누르면 아래 <b>출고내역·입고내역</b>. <b>기본 기간 = 올해 1월 1일 ~ 오늘</b>(기간이 곧 표의 열 수라 넓히면 그만큼 느려집니다). 거르기 칸은 <b>치던 손을 멈추면</b> 걸립니다(Enter 는 바로). 하단 출고내역은 옆으로 밀어도 <b>납기일자·사업장 칸이 왼쪽에 고정</b>됩니다. 출고내역 맨 뒤 <b>등록자</b> 칸 = 발주현황표·정산서를 처음 올린 사람, 뒤의 작은 「↻ 이름」 = 그 재고 줄을 다시 만든 사람(품목별재고현황 수불 내역과 같은 모양). 입고내역 맨 위의 회색 <b>「🗑 삭제된 입고」</b> 줄 = 지운 매입전표의 입고(그 달에 매입일자가 있거나 그 달에 지운 것) — 이미 재고에서 빠진 수량이라 합계·현재고에는 안 들어가고, 최근 재고조정 뒤에 지운 것이면 빨간 글씨로 「조정 뒤 삭제 — 그때 맞춘 재고가 n 줄었습니다」가 붙습니다. 지운 판매전표는 왼쪽 <b>출고내역</b> 맨 위에 「🗑 삭제된 출고」 줄로 나옵니다(품목 합계 열이나 그 거래처의 판매전표 열에서). 최근 재고조정 뒤의 줄에는 품목별재고현황과 같은 <b>「재고 n」</b>이 붙습니다 — 출고내역은 그 납기일자의 첫 줄에(그 날까지 반영한 품목 재고), 입고내역은 줄마다. 조정한 뒤에 그 앞 자료가 달라졌으면 조정 줄에 빨간 「변동 ±d → n」(마우스를 대면 설명).</div></details></td></tr>
          <tr><td class="m">재고마감</td><td>기초+입고−출고±조정=<b>기말</b>, 재고금액=기말×이동평균. 기초는 <b>직전 확정월 기말에서 이월</b>. 탭줄 <b>🔎 품목코드/품목명 검색</b> = 두 탭 공통(합계·건수도 거른 것만 · Esc = 해제).</td></tr><tr><td class="m">창고별재고관리</td><td>창고는 <b>본사 A1(기본창고)·A2·A3 · 어비리 B1·B2·B3 · 장서리 C1</b>. 매입·발주서에서는 <b>들어갈 창고만 고르고</b>, 창고 사이 수량 이동은 <b>창고별 재고현황</b> 아래 칸에서 품목별로 합니다.<details class="gx"><summary></summary><div class="gxb"><b>창고별 재고현황</b> = 품목 × 창고 재고 · 합계재고·전체 적정·본사 재고·본사 적정 칸 색 구분 · 「본재고 이외 재고만」(처음부터 체크 = 본사 A1 밖에 재고가 있는 품목만) · 창고 고르기·찾기 · 엑셀은 화면에 보이는 줄 그대로.<br><b>창고 이동</b> = 아래 칸 탭 둘 — <b>🔁 품목별 창고이동</b>(처음 탭) : 품목 줄을 누르면 재고 있는 창고마다 한 줄(현재 창고 고정 · 이동일자 · 옮길 창고 · 옮길 수량[전체] · 비고 · [이동]). 수량은 그 창고 재고를 못 넘습니다. 그 밑 내역에 날짜별 이동·창고 지정 매입(기본창고가 아닌 창고로 바로 받은 매입 — 어디서 → 어디로 · 수량 · 보낸/받은 창고 재고 이동 전→뒤)과 [취소]·[📝 매입등록]. <b>📋 기간별 조회</b> : 이동일자 시작일 ~ 종료일(처음 = 이번 달 1일 ~ 오늘) + [조회] → 전체 품목의 창고 이동 목록(건수·수량 합 · [취소]) · 품목코드·품목명 칸에 치면 그 품목만(엑셀·인쇄도 거른 대로) · <b>[📥 엑셀]</b> = 조회한 목록 그대로(제목 · 기간 · 합계 줄, 창고별 재고현황 엑셀과 같은 서식 · 파일 「창고이동내역_시작-끝」) · <b>[🖨 인쇄]</b> = 같은 목록을 새 창에서 A4 가로로, 줄을 누르면 그 품목을 골라 첫 탭으로.<br><b>매입 등록</b> = 전표 입고 창고(처음 값 본사 A1) + 줄마다 창고 콤보(줄 전체만 — 수량을 나눠 넣지 않습니다 · 원본보기 없음). [🔁 창고이동] = 이 전표 품목의 창고 이동만 보기(있으면 주황 + 건수).<br><b>발주서 관리</b> = 위 「입고 창고」(전체) + 줄마다 「입고창고」(낱개) · [↓ 전체 적용]. <b>입고 창고를 정하지 않으면 저장되지 않습니다</b>(줄마다 다 정한 경우는 저장됨). 매입전환 창의 창고는 발주서 창고로 시작합니다.<br><b>출고 순서</b> = 자동 출고(발주현황표·정산서)는 본사 A1 → A2 → A3 차례로 빠집니다(12-18 출고분부터). A1 재고가 모자라면 모자란 만큼 다음 창고에서 뺍니다. <b>본사 창고가 다 모자라 남는 마이너스</b>는 그 품목이 <b>마지막으로 정상 출고된 창고</b>에서 빼고(예 : A3 에 두는 품목 → A3 마이너스), 그 창고가 A1 이거나 출고 기록이 없을 때만 A1 마이너스로 남습니다. 판매 등록은 전표에서 고른 창고 그대로입니다. 다음 창고에서 빠진 출고는 수불 내역에 주황 「본사 A3 ↪」로 표시됩니다([🔄 출고반영 재집계]·업로드·일마감 때 다시 계산).<br><b>어느 창고에서 빠졌나</b> = 품목별재고현황 수불 내역의 모든 줄에 창고 표시(이동 줄은 「본사 A1 → 본사 A3」) · 월별 출고현황 출고내역은 날짜 첫 줄에 「🏬 본사 A1」(여러 창고면 창고마다 수량), 입고내역의 이동 줄은 「이동입고·이동출고」 + 창고. 같은 날 줄은 <b>올린 시각순</b>으로 세어 「재고 n」이 세 화면(품목별재고현황·월별 출고현황·창고별 재고현황)에서 같습니다.<br><b>원칙</b> = 매입전표 수량을 줄이거나 반품·삭제해도 <b>창고 이동은 자동으로 안 바뀝니다</b>. 매입 등록 표 밑과 저장·삭제 확인창에 「창고 이동이 있습니다」가 뜨면, 저장 뒤 창고별 재고현황에서 이동을 취소하거나 다시 옮겨 맞춥니다.<br><b>재고 일괄조정 · 상품코드등록</b> = 「전체재고」(모든 창고 합 · 보기만)와 고른 창고 재고를 나란히 — 수정은 창고별로 합니다. 창고 콤보의 <b>본사재고(A1·A2·A3) · 어비리재고 · 장서리재고</b> 묶음을 고르고 수정 칸을 누르면 창고마다 실사 BOX·EA 를 넣는 창이 뜹니다(EA 가 입수수량 이상이면 BOX 로 올림 · 입수 1 은 BOX 칸만). 다른 묶음(어비리·장서리) 칸도 눌러 고칩니다. 저장은 바뀐 창고마다 따로 — 직원은 창고마다 승인 요청. 승인 표·조정 이력에 창고 칸과 BOX·EA 표시, 엑셀도 같은 칸. 재고 칸에 마우스를 올리면 창고별 수량.<br><b>적정재고</b> = 상품코드등록 수정 창에 「적정재고(전체)」와 「본사 적정재고」 두 칸(창고별 재고현황의 본사 적정과 같은 값). 발주서 관리의 현재고·본사재고 칸에 마우스를 올리면 창고별 수량.<br><b>이력</b> = 매입 [🕘 수정이력] 맨 위에 그 전표의 창고 변경 기록. 창고 관리 ▸ 사업장·본사 여부·사용·기본창고 · 출고장 → 창고 설정(기준정보 — 창고 이동 등록·내역은 창고별 재고현황 아래 칸에서만).</div></details></td></tr>
        </tbody></table>
      </div>

      <div class="g-sec">
        <h3>4. 정보 현황 · 원장관리</h3>
        <table><tbody>
          <tr><td class="m">마감현황(월계표)</td><td>고른 달의 <b>매출·매입·매출총이익·비용·순마진</b> 요약 + <b>🔒 확정 / 🔓 해제</b>. 확정하면 그 달 재고가 굳고 수불이 잠깁니다.<details class="gx"><summary></summary><div class="gxb">탭줄 <b>🔎 검색</b>(세 탭 공통 — 품목코드·품목명 늘, 출고장별 탭은 출고장 이름, 사업장별 탭은 사업장 이름으로도 · 합계·건수는 거른 것만 · 위 KPI 카드는 월 전체 · Esc = 해제). 선택 월 매출·매입·매출총이익·비용·순마진 요약(KPI) + <b>🔒 확정 / 🔓 해제</b>. 확정 = 3종 통합 저장 + 기말재고 스냅샷 + 그 달 수불 잠금. 검색칸 옆 <b>[🏬 출고장 ▾]</b> 콤보(매출마감과 같은 것)로 출고장을 전체·하나·여러 곳 골라 볼 수 있다 — 아래 세 탭만 거르고 위 KPI 카드는 그 달 전체 그대로(2026-11-18).</div></details></td></tr>
          <tr><td class="m">매입/판매 등록현황</td><td><b>매입등록·판매등록</b>으로 넣은 전표를 <b>거래처별 · 일자별 · 거래처×일자 · 전표별</b>로 봅니다(조회 전용 · 엑셀 · 인쇄). 거래처·날짜 줄을 누르면 그 전표들, 전표를 누르면 매입등록/판매등록에 그 전표가 열립니다. 금액은 전표의 공급가·부가세·합계(반품을 뺀 순액) — 정산서·발주현황표 출고는 넣지 않습니다(회사 전체 매출은 마감현황·이익현황).</td></tr>
          <tr><td class="m">월별 마감이력</td><td>확정한 달들의 매출·원가·마진·매입·기말재고금액. 행 클릭 → 그 달 마감현황.</td></tr>
          <tr><td class="m">거래처별 이익<br>상품별 이익<br>거래처별 상품별 이익<br><span style="font-weight:400">(각각 기간별이익 · 월별이익)</span></td><td>거래처별 · 상품별 · 거래처×상품별 <b>이익</b>(조회 전용 · 인쇄 · 엑셀). 여섯 화면은 같은 자료라 합계가 늘 같습니다. <b>거래처별 월별 이익 · 상품별 월별 이익 · 거래처별 상품별 월별 이익</b>은 거래처(상품)마다 달별 이익금을 옆으로 늘어놓습니다(202612 · 202611 … 기본 최근 6개월 · 최대 24개월).<details class="gx"><summary></summary><div class="gxb">세 화면 모두 위에 <b>[회사전체이익]</b> 요약 + <b>🖨 인쇄</b>(새 창)·<b>📥 엑셀</b>·머리글 정렬·이름 거르기·<b>사업장 고르기</b>. <b>실판매액 = 판매−반품 · 이익금 = 실판매−입고 · 이익율 = 이익÷실판매.</b> 금액 기준은 <b>마감현황·매출 그래프와 같고</b>, 세 화면은 같은 자료를 접은 것이라 합계가 늘 같습니다. 사업장을 고르면 판매전표(사업장 칸 없음)는 빠집니다. <b>조회 전용.</b></div></details></td></tr>
          <tr><td class="m">거래처별 채권·채무</td><td>거래처마다 <b>받을금액 · 지급할금액</b>(전 기간 누계 — <b>기준월</b>로 봅니다). 줄을 누르면 월별 이력과 건별 내역.<details class="gx"><summary></summary><div class="gxb">거래처마다 <b>받을금액</b>[(매출−할인)−수금]과 <b>지급할금액</b>[(매입−할인)−지급]. <b>이월 + 당월매출 − 당월수금 = 남은금액</b>, 오른쪽 끝에 <b>특정일자 발생</b> 4칸(그 하루의 매출·수금·매입·지급). 줄 클릭 → 월별 이력 + 아래 <b>건별 내역</b> 4탭.
            <div style="margin-top:4px;color:#5a6b7a">잔액은 <b>전 기간 누계</b>라 기간이 아니라 <b>기준월</b>로 봅니다. <b>특정일자</b>는 발생 4칸과 아래 건별 내역 전용이라 위 잔액을 바꾸지 않습니다 — 누계와 하루를 나란히 두는 것이라 숫자가 다른 게 정상. <b>구분(매입·매출)은 실제 거래로 판정</b>해 등록값과 다르면 별표가 붙습니다(수정은 거래처관리에서). <b>조회 전용.</b></div></div></details></td></tr>
          <tr><td class="m">일계장</td><td>고른 <b>하루</b>의 매출·매입·수금·지급을 거래처별로. <b>전일잔액 + 당일매출 − 당일수금 = 잔액</b>. 기본은 그날 움직인 곳만. 인쇄는 화면의 <b>🖨 인쇄</b> 버튼(A4 세로).</td></tr>
        </tbody></table>
      </div>

      <div class="g-sec">
        <h3>5. 기준정보 · 예정 기능</h3>
        <table><tbody>
          <tr><td class="m">상품코드등록 · <br>상품(품목)관리</td><td><b>상품코드등록</b> = 목록 + 등록(하단 매칭코드) · <b>상품(품목)관리</b> = 가격 이력·재고 수불. 새 코드는 <b>9로 시작</b>합니다.<details class="gx"><summary></summary><div class="gxb"><b>상품코드등록</b>=목록+등록 전용(하단 거래처 매칭코드) · <b>상품(품목)관리</b>=행 클릭 → 아래 <b>이력/재고</b> 4탭에서 <b>매입가·판매가 이력</b>과 <b>재고 수불(입·출고·조정·반품)</b> 등록. 둘 다 같은 마스터(TBL_PROD_MST).
            <span style="color:#5a6b7a">두 화면의 <b>추가</b> 창에는 코드 칸 아래에 <b>최근 등록 상품코드·상품명</b>과 <b>9번대 마지막 코드 → 새 코드</b>가 나옵니다. ★<b>새로 만드는 상품코드는 9로 시작</b>합니다(원천 코드 <b>1000…</b> 번대와 부딪히지 않게) — 창을 열면 새 코드가 <b>미리 들어가 있고</b>, 그대로 저장하거나 직접 쳐서 바꿀 수 있습니다(원천 코드 직접 등록도 막지 않습니다). ★<b>출고가 먼저 올라와 있던 코드를 새로 등록하면</b>(계약 엑셀의 신규 코드 · <b>삭제한 상품 되살리기</b> 포함) 그 <b>지난 출고를 바로 이 상품에 붙여 재고에서 뺍니다</b> — 「지난 출고 n일치를 붙였습니다」 알림이 뜨면 재고가 그만큼 빠진 채로 시작하니, 품목별재고현황에서 확인한 뒤 재고를 맞추세요.</span><div style="margin-top:4px;color:#5a6b7a"><b>· 코드 상태와 재고</b> 거래중지·삭제·나중 등록 코드의 재고는 위 <b>「3. 매입 · 재고 관리 ▸ 코드 상태와 재고」</b> 행에 있습니다.</div>
            <div style="margin-top:4px;color:#5a6b7a"><b>· 추가 매칭코드</b>(2026-09-13) 하단 매칭코드 줄마다 <b>추가 매칭코드</b> 칸이 있습니다. 싸게 대체 구매한 품목을 매칭코드로 붙였는데 삼성이 새 코드를 몰라 <b>옛 코드로 발주</b>할 때, 그 옛 코드를 적고 <b>Enter</b> 하면 그 코드로 들어온 발주·정산(과거분 포함)도 <b>주코드로</b> 잡힙니다 — 재고는 주코드 하나로. 기존 매칭이 먼저 걸립니다(이미 매칭코드로 등록된 코드도 적을 수 있고, 그때는 기존 매칭이 이깁니다 — 추가 매칭코드끼리만 겹칠 수 없습니다). 매입·재고조정에 그 코드를 넣으면 주코드로 바꾸라고 막습니다.</div>
            <div style="margin-top:4px;color:#5a6b7a"><b>· 칸 폭 조절</b>(2026-09-07) 상품코드등록 목록은 <b>머리글 오른쪽 경계를 끌면</b> 그 칸이 넓어지고 좁아집니다(<b>더블클릭</b> = 처음 폭으로). 상품명·규격을 넓혀 보고, 안 보는 칸은 줄이면 됩니다. 조절한 폭은 <b>이 컴퓨터에 남습니다</b>.</div></div></details></td></tr>
          <tr><td class="m">기준정보관리</td><td><b>매입/매출 거래처</b>(회계 거래처 · 거래처리스트.xls 재업로드 · <b>DC 사용·DC율·여신한도</b>) · <b>거래처관리(사업장)</b>(배송 점포, 발주 업로드 시 자동등록) · 회사/사용자 · 공통코드.
            <details class="gx"><summary></summary><div class="gxb"><br><b>회사 정보 수정</b>(2026-09-11, <b>모든 회사</b>) — 탭 <b>① 회사정보</b>(필수·기본 정보 · 결제계좌 · 공지사항1·2) · <b>② 도장·기능</b> · <b>③ 거래명세서 인쇄 옵션</b> · 전체. 위 [🏦 은행계좌 관리]·[💳 카드 관리](카드는 번호 뒤 4자리만).
            <span style="color:#5a6b7a">도장은 <b>거래명세서</b>(인쇄·보낸 링크) 공급자 「성명」 칸 · <b>발주서</b>(인쇄·카톡 링크) 「성명」 칸 · <b>견적서</b>(인쇄·엑셀) 「대표이사」 칸에 찍힙니다(도장을 지우면 세 문서 모두 빠집니다). <b>기능</b>은 새 거래처·새 상품의 첫 값(부가세·DC율·과세), 판매·매입 명세의 단가·수량 소수점·서비스·비고 칸·불량반품, 판매 저장 때 재고 부족·여신 초과 제한, 수금 기본 유형, 매입 저장 때 상품 매입단가 자동 갱신(평균단가·0원 포함 여부)을 정합니다 — 기본값은 모두 종전 동작. <b>인쇄 옵션</b>은 판매등록 [🖨 거래명세표] 조건 창의 첫 값이며 어느 PC에서나 같습니다(조건 창의 [⚙ 회사 기본값으로]로도 저장).</span> <span style="color:#5a6b7a">회사/사용자·공통코드 관리는 <b>관리자 회사</b>(코네트)에만 보입니다. 매입/매출 거래처의 [＋ 거래처 추가] 창에도 <b>최근 등록 거래처코드·거래처명</b>과 다음 코드가 나옵니다.</span>
            <br>회사 수정 창에 <b>업태 · 종목 · 계좌 · 공지사항</b> 칸이 있습니다(2026-09-09 신설) — <b>거래명세표의 공급자 칸</b>에 그대로 찍히는 값이고, 판매등록 [🖨 거래명세표] 조건 창에서도 같은 자리를 고칩니다.</div></details></td></tr>
          <tr><td class="m">견적서관리</td><td><b>견적서 목록</b>(올리기·조회·비교·이력) · <b>견적서 작성</b>(🧮 원가·마진 계산 · ⚡ 자동연계 작성 · 인쇄·엑셀·카톡 공유). 관리자 <b>승인 뒤</b>에 제출·공유할 수 있습니다.<details class="gx"><summary></summary><div class="gxb">견적서 목록(엑셀 업로드는 도구줄 [📥 견적서 올리기] — 파일을 고르면 미리보기 칸이 펼쳐짐·조회·비교 · 조회줄 <b>수신</b> 고르기 = 수신별 건수·금액으로 거름) · 견적서 작성(문서번호 자동, 단가 묶음 1~2, 인쇄·엑셀은 양식 그대로 — 안 쓴 묶음·하단 합계는 안 나감).
            품목 줄 [🧮] = 그 품명의 원가·마진 계산(구매원가+운송·보관·소분·박스 → 실 마진율, 목표 마진율 → 필요 판매단가 [→ 적용] = 판매적용단가.
            계산 줄은 Box 1 · 수량 = 박스 입수량 자동, 품명비 = 품명+동판+목형 세트 — 동판·목형은 적용 여부만 고름(적용 안 함/서브 줄로(별도 청구·마진 0)/원가 포함)). 계산 내용은 견적서마다 근거자료로 저장 —
            목록 줄의 [🧮]로 저장된 계산(구매계·물류비·실마진·마진율, 저장 때 비율 스냅샷)을 조회. 작성 화면 오른쪽 위 [ℹ️ 도움말] = 1) 견적서 작성 · 2) 원가·마진 계산 두 탭 설명.
            <b>제조사</b> 칸(품명 앞 · 🔍 상품에서 자동, 한 줄도 없으면 인쇄에 칸이 안 생김) · <b>센터배송이면 물류비·실 판매금액·실 마진금액·실 마진율이 센터별(평/용·왜관·광주·김해·제주)로 갈라져 함께</b> 보이고(드롭다운은 「필요 판매단가」를 내는 기준 센터), DC·직송은 한 칸씩.
            <b>원가 포함</b> 동판비·목형비는 견적서(인쇄·엑셀)에 줄로 안 나감 — 단가에 이미 반영, 근거는 비고에. <b>관리자 승인</b>(목록 「승인」 칸 · 총괄관리자) 전에는 카톡 공유·링크 복사가 안 되고, 진행 상태도 <b>제출완료·채택·거절</b>로 못 바꿈(작성 중·보류만) · <b>승인을 취소하면 제출완료·채택·거절이던 견적서는 작성 중으로 되돌아감</b>(그 일자 지움, 옛 상태는 메모에 · 보류는 그대로). <b>문서번호 = 담당자별·그 날짜 번호</b>(Konet261001-01, 담당자가 다르면 -01 부터) · 작성 중은 같은 번호에 덮어쓰고, <b>제출완료·채택·거절·보류 뒤 고쳐 저장하면 새 판</b>(-02, -03 …, 변경 사유 기록 · 채택은 사유 필수) · 앞 판은 목록에서 빠지고 도구줄 [📜 이력](체크한 줄 하나, 체크가 없으면 눌러서 고른 줄 — 팝업으로 뜨고 제목줄을 끌어 옮기며 표 밑 막대로 높이 조절)·「이전 판 포함」으로 조회(보기·인쇄만). 목록 밑 막대로 목록 높이 조절. 작성 중에 같은 번호에 덮어쓴 것도 [📜 이력]에 「↳ 덮어씀」 줄로 남는다(저장 때·사람·금액 — 인쇄·수정은 안 됨). 이력 줄을 누르면 그때 저장한 품목 줄이 펼쳐지고 앞 줄 대비 변경(노랑 · 옛 값 → 새 값)·추가(초록)·삭제(빨강)가 표시된다. <b>[⚡ 자동연계 작성]</b>(견적서 작성 · 2026-11-18) = 품목(지난 견적 품목·상품코드·직접 입력) · 배송 MOQ수량 · 배송 단가 · 동판·목형 · 목표 마진율만 정하면 지난 견적·상품마스터 값(운송·보관·소분·박스·입수량·매입가)을 끌어와 구단·필요 판매단가·판매적용단가·실 마진율을 계산하고, [견적서에 넣기]로 지금 줄 밑에 붙인다(기존 줄·저장 방식은 그대로).</div></details></td></tr>
          <tr><td class="m">직원 업무일지</td><td>직원 메신저에 올린 업무일지 글을 <b>직원 × 날짜 격자</b>로 한눈에(읽기 전용). 작성은 메신저에서 하던 대로.<details class="gx"><summary></summary><div class="gxb">직원 메신저(그룹방)에 올린 업무일지 글(「11/6」 날짜 줄 + 「1. …」 번호 줄, 한 글에 날짜 여럿)을 <b>직원 × 날짜 격자</b>로 한눈에(읽기 전용 · 내가 든 방의 글만). 기간·방·직원·글자로 거르고, 칸을 누르면 원문. <b>[👤 직원별]</b> 탭 = 한 명의 일지를 최근 날짜부터 · 전날 미리 적어 둔 예정은 그날 글이 올라오면 격자에서 빠진다(원문은 상세에) · 🖨 인쇄 · 📥 엑셀. 작성은 <b>직원 메신저</b>에서 하던 대로(이 화면의 작성 탭은 2026-11-08 숨김). 날짜 줄이 없는 글은 보낸 날짜로 묶입니다.</div></details></td></tr>
          <tr><td class="m">경영자관리<br><span style="color:#9aa7b3;font-size:11px">(총괄관리자만)</span></td><td><b>총괄관리자에게만</b> 보이는 메뉴 — 대표자 일정 · 비용 등록 · 종합 실적.<details class="gx"><summary></summary><div class="gxb"><b>총괄관리자에게만 보이는 주메뉴</b>(다른 직원은 메뉴가 없고 주소로 들어가도 막힙니다). 서브메뉴 셋 — <b>대표자 일정</b>(날짜 칸에 일정을 적고 줄마다 완료·취소 · 지난 미완료는 메뉴 옆 빨간 숫자 · 화면에는 달력만 — 목록(미완료 · 전체 · 삭제함)은 위 [📋 일정이력조회] 단추로 여는 창(끌어 옮기기 · 모서리로 크기 조절 · 검색어를 치면 저절로 열림) · 요일 머리 칸의 오른쪽 경계를 끌면 그 요일 칸 폭(두 번 누르면 자동)) · <b>비용 등록</b>(달마다 비용 — 직송 택배 운임 자동 + 수기 항목 → 마감현황의 순마진 = 매출총이익 − 비용) · <b>종합 실적</b>(기간계·일계 · 사원별 현황 · 상세보기). 종전 자리 : 대표자 일정 = 따로 묶음 · 비용 등록 = 재고 관리 · 종합 실적 = 정보 현황.</div></details></td></tr>
          <tr><td class="m">예정 기능 <span style="color:#9aa7b3;font-size:11px">(데모)</span></td><td>카카오톡관리 — 향후 추진. (창고는 3. 매입 · 재고 관리 ▸ 창고별재고관리)</td></tr>
        </tbody></table>
      </div>

      <div class="g-sec" style="background:#fff8ee;border-color:#f0d9b5">
        <h3 style="color:#b45309">💡 헷갈리기 쉬운 것</h3>
        <table><tbody>
          <tr><td class="m">출고 자료 대체</td><td><b>출고장 + 납품일자</b>만 같으면 대체됩니다 — <b>출고일자는 기준이 아닙니다.</b></td></tr>
          <tr><td class="m">현재고 vs 기말재고</td><td>재고현황 = 지금 잔량(실시간) / 재고마감 기말 = 그 달 말 시점.</td></tr>
          <tr><td class="m">단가 근거</td><td>단가 <b>이력</b> 우선, 없으면 상품마스터 단가. 각 행에 (이력/마스터) 표시.</td></tr>
          <tr><td class="m">매출 금액이 화면마다 다름</td><td>매출 그래프·마감현황은 <b>정산서 미도착 출고분(추정)</b>까지 포함, <b>채권·채무는 청구 확정분만</b>. 그래서 더 작은 게 정상입니다.</td></tr>
          <tr><td class="m">마감 잠금</td><td>확정된 달은 수불 등록·삭제 차단. 고치려면 <b>확정 해제</b> 먼저.</td></tr>
        </tbody></table>
      </div>
    </section>

    <!-- ===== 마감관리 : 월별 마감이력 ===== -->
    <section id="panel-closeHist" class="panel">
      <div class="logi-head">
        <div><h2>월별 마감이력 <span class="badge b-done">마감관리</span></h2>
          <div class="sub">확정된 월들의 매출·매출원가·매출총이익·비용·순마진·매입·기말재고금액 목록(TBL_CLOSING_MST). 행 클릭 시 그 달 마감현황으로 이동.</div></div>
        <div class="actions"><button class="btn-teal" onclick="closeHistLoad()">↻ 새로고침</button></div>
      </div>
      <div class="card">
        <div class="form-row">
          <div class="fld" style="flex:0 0 140px"><label>년도</label><select id="closeHistYear" onchange="closeHistRender()"><option value="">전체</option></select></div>
        </div>
        <div class="close-summary" id="closeHistSum">[새로고침]을 누르세요.</div>
        <div id="closeHistWrap"></div>
        <div class="note">※ 월별 마감이력: 확정한 달만 나옵니다. 확정 해제한 달은 목록에서 제외됩니다.</div>
      </div>
    </section>

    <!-- ===== 재고현황 (전체 품목 현재고) ===== -->
    <%-- ===== 거래처 코드 점검 (2026-08-01) =====================================================
         코네트 품목은 하나, 거래처 요청 표기는 TBL_PROD_XREF 에 N건. 매핑이 틀리면 반드시 티가 난다 —
         그 신호 네 가지를 한 화면에 모은다. 이 화면은 '보여주기' 전용이고, 고치는 것은
         상품관리 ▸ [🔗 거래처 코드] 탭 또는 업로드 프리뷰의 [연결] 이다. ===================== --%>
    <section id="panel-xrefAudit" class="panel">
      <div class="logi-head" style="margin-bottom:8px">
        <div><h2 style="margin:0">품목코드(매핑) <span class="badge b-done">점검</span>
          <span style="font-size:12px;font-weight:400;color:#9aa7b3;margin-left:6px">거래처가 다른 코드·다른 품명으로 보낸 것이 우리 품목에 제대로 붙었는지</span></h2></div>
        <div class="actions">
          <%-- 구분별 조회 — 한 번에 수백 건이라 '무엇부터 볼지' 를 고를 수 있어야 한다(2026-08-01 요청).
               서버를 다시 부르지 않고 받아 둔 자료에서 거른다. --%>
          <select id="xaGb" onchange="xaDraw()" style="border:1px solid var(--logi-border);border-radius:6px">
            <option value="">구분 전체</option>
            <option value="① 미매핑">① 미매핑 (상품마스터에 없음)</option><option value="① 재집계">① 재집계 대기 (코드는 있음)</option><option value="②">② 단가 이탈</option>
            <option value="③">③ 연결 처리됨</option><option value="④">④ 재고 음수</option>
          </select>
          <input id="xaFind" placeholder="코드·품명 검색" oninput="xaDraw()" autocomplete="off"
                 style="width:170px;border:1px solid var(--logi-border);border-radius:6px">
          <select id="xaDays" onchange="xaLoad()" style="border:1px solid var(--logi-border);border-radius:6px">
            <option value="7">최근 7일</option><option value="30" selected>최근 30일</option><option value="90">최근 90일</option><option value="3650">전체</option>
          </select>
          <button class="btn-line" onclick="xaCollapseAll()" title="펼쳐 놓은 후보 목록을 모두 접습니다">⌃ 모두 접기</button>
          <button class="btn-line" id="xaHelpBtn" onclick="xaHelp()">ℹ️ 도움말</button>
          <button class="btn-teal" onclick="xaLoad()">↻ 새로고침</button>
        </div>
      </div>
      <div class="card" style="padding-top:12px">
        <%-- 긴 설명은 도움말로 접어 둔다(2026-08-01) — 본문에 문단이 쌓이면 오히려 헷갈린다는 지적.
             화면에는 한 줄만 두고, 자세한 것은 ℹ️ 도움말. --%>
        <div style="font-size:12.5px;color:#5a6b7a;margin-bottom:6px">
          <b style="color:#c0392b">① 미매핑</b> → <b>[연결 ▾]</b> →
          <b style="color:#137a6c">③ 연결 처리됨</b> <span style="color:#9aa7b3">(재고 정상)</span> → <b>[확인]</b> → 목록에서 빠짐
          <span style="color:#9aa7b3;margin-left:10px">자세한 설명은 <b>ℹ️ 도움말</b></span>
        </div>
        <div id="xaHelp" style="display:none; margin-bottom:8px; padding:11px 14px; background:#f4f8f7;
             border:1px solid #d5e6e2; border-radius:8px; font-size:12.5px; line-height:1.75; color:#37475a">
          <div style="font-weight:700; color:#137a6c; margin-bottom:3px">🔗 품목코드 매핑은 어디서 하나 — 세 군데</div>
          <table style="width:100%; border-collapse:collapse; font-size:12.5px; margin-bottom:9px">
            <thead><tr style="color:#6b7a89">
              <th style="text-align:left; padding:3px 6px; border-bottom:1px solid #d5e6e2; width:230px">화면</th>
              <th style="text-align:left; padding:3px 6px; border-bottom:1px solid #d5e6e2">할 수 있는 일</th>
              <th style="text-align:left; padding:3px 6px; border-bottom:1px solid #d5e6e2; width:150px">저장 시점</th>
            </tr></thead>
            <tbody>
              <tr><td style="padding:3px 6px"><b>여기</b> (품목코드 매핑)</td>
                  <td style="padding:3px 6px">연결 · 확인 · 수정 · 해제 — 행 밑에 후보가 펼쳐집니다</td>
                  <td style="padding:3px 6px"><b>즉시</b></td></tr>
              <tr><td style="padding:3px 6px">상품(품목)관리 ▸ [🔗 거래처 코드]</td>
                  <td style="padding:3px 6px">그 상품에 붙은 표기 관리 · [📥 미매핑에서 고르기]</td>
                  <td style="padding:3px 6px"><b>즉시</b></td></tr>
              <tr><td style="padding:3px 6px">발주현황표 업로드 미리보기</td>
                  <td style="padding:3px 6px">그 파일에서 처음 보는 코드를 그 자리에서 연결</td>
                  <td style="padding:3px 6px"><b>[작성] 누를 때</b><br><span style="color:#9aa7b3">([취소]면 사라짐)</span></td></tr>
            </tbody>
          </table>
          <div style="font-weight:700; color:#137a6c; margin-bottom:3px">구분이 뜻하는 것</div>
          <div><b style="color:#c0392b">① 미매핑</b> 우리 품목을 못 찾음 → <b style="color:#c0392b">재고에서 빠져 있습니다</b>. 가장 급합니다.</div>
          <div><b style="color:#137a6c">③ 연결 처리됨</b> ①을 <b>연결한 결과</b>입니다. 재고도 정상이고, 규격·단가 대조만 남았습니다 — 급하지 않습니다.</div>
          <div><b>② 단가 이탈</b> 정산 단가가 우리 판매가와 10% 이상 차이 — <b>다른 품목에 걸었을 가능성</b>이 있으니 [수정]으로 확인하세요.</div>
          <div><b>④ 재고 음수</b> 매핑 탓일 수도, <b>입고 자료가 없어서</b>일 수도 있습니다. 그래서 여기서는 버튼을 주지 않습니다.</div>
          <div style="margin-top:8px; padding-top:7px; border-top:1px solid #d5e6e2; color:#5a6b7a">
            ⚠️ 거래처는 <b>품명도 자기 식으로</b> 보냅니다 — 후보를 고를 때 이름이 아니라 <b>단가·규격·현재고</b>로 확인하세요.
            재고도 거래도 없는 후보는 흐리게 표시됩니다(예전에 만든 가상코드일 가능성).
          </div>
        </div>
        <div id="xaSum" style="font-size:13px;font-weight:700;margin-bottom:6px">-</div>
        <%-- 화면 아래까지 쓴다 — 종전 56vh 는 표가 짧고 그 아래가 통째로 비었다(2026-08-01 요청).
             머리글은 sticky, 바닥에 닿으면 다음 묶음을 이어붙인다(수백 건을 한 번에 그리면 느리다). --%>
        <%-- 표와 '더 보기' 줄을 한 상자로 묶는다(2026-08-01 요청) — 상자 밖에 떠 있으면
             표와 별개인 것처럼 보이고, 그 사이 여백만큼 화면도 낭비된다. --%>
        <div style="border:1px solid var(--logi-border); border-radius:7px; overflow:hidden">
          <div id="xaWrap" style="height:calc(100vh / var(--kz,1) - 246px); min-height:300px; overflow:auto">
            <table class="tbl" style="width:100%;border-collapse:collapse;font-size:12.5px;white-space:nowrap">
              <%-- 머리글 색·크기는 위 CSS(#xaWrap table thead th)가 준다 — 여기 인라인으로 또 칠하면 안 먹는다 --%>
              <thead><tr style="position:sticky;top:0;z-index:1">
                <th style="width:110px">구분</th><th style="width:120px">거래처 코드</th><th>거래처 품명</th>
                <th style="width:100px">우리 코드</th><th>우리 품명</th>
                <th style="width:100px">출고장</th><th style="width:90px">최근</th><th style="width:70px">건수</th><th>메모</th><th style="width:132px">작업</th>
              </tr></thead>
              <tbody id="xaBody"><tr><td colspan="10" style="text-align:center;color:#8a97a3;padding:14px">[새로고침]을 누르세요.</td></tr></tbody>
            </table>
          </div>
          <div id="xaPager" style="padding:6px 8px; text-align:center; min-height:22px; font-size:12.5px; color:#5a6b7a; background:#fafcfd; border-top:1px solid var(--logi-border)"></div>
        </div>
      </div>
    </section>

    <section id="panel-stockStatus" class="panel">
      <!-- 상단은 제목줄 + 조회줄 2줄만. 설명·경고는 전부 hover(title)로 뺐다 -->
      <div class="logi-head" style="margin-bottom:8px">
        <div><h2 style="margin:0">품목별재고현황 <span class="badge b-done">현재고</span>
          <span style="font-size:12px;font-weight:400;color:#9aa7b3;margin-left:6px">입고(수불원장) − 출고(SHIPOUT) · 실시간 자동갱신</span></h2></div>
        <div class="actions">
          <button class="btn-line logi-xls" onclick="stkExcel()" title="지금 표의 품목 전부를 엑셀로 저장합니다 — 검색어·창고·기준일·체크 조건이 그대로 걸립니다(화면에 아직 안 나온 줄까지 전부)">📥 엑셀출력</button><button class="btn-line" onclick="stkPrint()" title="지금 표의 품목 전부를 인쇄합니다 — 엑셀과 같은 칸(본사 재고·본사 적정 포함) · A4 가로 (2026-12-17)">🖨 인쇄</button>
          <button class="btn-line" onclick="stkRebuild()" title="※ 평소에는 누를 필요가 없습니다.&#10;수불/출고 등록 시 실시간으로 자동집계되기 때문입니다.&#10;&#10;과거 SHIPOUT 최초 반영·보정 등 부득이한 경우에만 실행하세요.&#10;(마감 확정된 달은 제외됩니다)">🔄 출고반영 재집계</button>
          <button class="btn-teal" onclick="stkStatusLoad()">↻ 새로고침</button>
        </div>
      </div>
      <%-- ★조회줄 라벨을 뺐다 (2026-08-07 요청) — 칸마다 무슨 값인지는 placeholder·툴팁으로 알 수 있고,
             라벨 한 줄이 사라진 만큼 아래 ①표가 위로 올라와 자료가 더 보인다.
             라벨이 없어져도 뜻이 흐려지지 않게 placeholder 를 '검색어' → '품목코드/품목명 검색' 으로 늘렸다. --%>
      <%-- id 는 ②의 [위로 넓히기] 가 이 카드를 통째로 접기 위해 쓴다 (2026-08-07) --%>
      <div class="card" id="stkTopCard" style="padding-top:8px">
        <div class="form-row" style="margin-bottom:0; align-items:center">
          <div class="fld" style="flex:0 0 300px"><div style="position:relative">
              <input id="stkSrch" placeholder="품목코드/품목명 검색" title="품목코드 또는 품목명으로 찾습니다. Enter 로 조회." onkeyup="if(event.keyCode===13)stkStatusLoad()" oninput="stkSrchTog()" style="width:100%;padding-right:30px">
              <%-- 검색어가 걸려 있을 때만 뜨는 지우개. "일부만 보이는 상태"에서 전체로 돌아오는 길을
                   한 번에 만들어 준다 — 칸을 손으로 비우고 다시 [조회]를 누르는 건 두 단계다. --%>
              <button type="button" id="stkSrchClr" onclick="stkSrchClear()" title="검색어를 지우고 전체를 다시 봅니다"
                      style="display:none;position:absolute;right:5px;top:50%;transform:translateY(-50%);
                             width:22px;height:22px;line-height:20px;padding:0;border:1px solid #cfd8e3;border-radius:11px;
                             background:#fff;color:#8a97a4;cursor:pointer;font-size:13px;font-weight:800">✕</button>
            </div></div>
          <div class="fld" style="flex:0 0 170px"><input type="date" id="stkAsOf" onchange="stkStatusLoad()" title="기준일 — 비우면 지금 현재고, 지난 날짜를 넣으면 그날까지의 기말 재고 · 오늘이나 그 뒤 날짜는 지금 현재고(내일 납기로 이미 올라온 출고까지 빠진 수량)"></div>
          <%-- 창고 필터 (2026-09-16 P3) — 비우면 전 창고 합계(종전 숫자). 창고별 나란히 보기는 [창고별 재고현황] --%>
          <div class="fld" style="flex:0 0 150px"><select id="stkWh" onchange="stkStatusLoad()" title="창고 — 비우면 전 창고 합계"><option value="">전 창고</option></select></div>
          <%-- 날짜를 매번 달력에서 고르는 게 번거로워 빠른 선택을 붙였다(2026-08-01).
               [전체]=비움(지금 현재고) · [오늘]·[전월말]=그 시점 재고 --%>
          <%-- ★버튼 폭을 flex:1 로 나눠 주면 '전월말' 이 세 글자라 칸이 모자라 글자가 세로로 쪼개진다(2026-08-01 지적).
                 내용만큼만 차지하게 두고 white-space:nowrap 으로 줄바꿈을 막는다. --%>
          <div class="fld" style="flex:0 0 auto">
            <%-- ★체크와 버튼을 같은 flex 줄에 둔다 (2026-08-06 지적) — 따로 .fld 로 두면
                   글자 높이가 달라 체크만 살짝 위로 떠 보인다. 같은 줄이면 어긋날 수가 없다.
                 매칭코드 체크는 다시 조회하지 않는다 — 받아 둔 목록을 화면에서 거를 뿐이라 즉시 바뀐다. --%>
            <div style="display:flex; gap:4px; align-items:center">
              <label style="display:flex;align-items:center;gap:5px;height:34px;margin-right:8px;white-space:nowrap;cursor:pointer;font-size:13px;font-weight:700;color:#37475a"
                     title="매칭코드(또는 주코드)가 등록된 품목만 보여 줍니다. 조회를 다시 하지 않고 화면에서만 거릅니다.">
                <input type="checkbox" id="stkOnlyAlias" onchange="stkStatusRender()" style="width:15px;height:15px;cursor:pointer">
                매칭코드 있는 것만
              </label>
              <%-- 적정재고 미달만 (2026-09-16 P1-c 후반) — 매칭코드 체크와 같은 규칙(다시 조회하지 않고 화면에서만 거른다) --%>
              <label style="display:flex;align-items:center;gap:5px;height:34px;margin-right:8px;white-space:nowrap;cursor:pointer;font-size:13px;font-weight:700;color:#c0392b"
                     title="「현재고 + 입고예정」이 적정재고에 못 미치는 품목만 봅니다. 적정재고를 넣지 않은 품목은 대상이 아닙니다(상품코드관리에서 넣습니다).">
                <input type="checkbox" id="stkOnlyShort" onchange="stkStatusRender()" style="width:15px;height:15px;cursor:pointer">
                적정재고 미달만
              </label>
              <%-- 적정재고 자동 산출 (2026-09-17, 설계 docs/설계_적정재고_자동산출_2026-09-17.md) — 최근 출고로 제안값을 만들어 확인 후 일괄 적용 --%>
              <button class="btn-line" style="white-space:nowrap; padding:0 12px; margin-right:8px; border-color:#137a6c; color:#137a6c; font-weight:800" onclick="ssgOpen()"
                      title="최근 출고(기본 90일)로 품목마다 적정재고를 제안합니다 — 적정 = 일평균 출고 × (리드타임 + 안전일수), 입수 배수 올림. 확인하고 체크한 것만 적용합니다.">🧮 적정재고 산출</button>
              <button class="btn-line" style="white-space:nowrap; padding:0 12px" onclick="stkAsOfClear()" title="기준일을 비웁니다 — 지금 이 순간의 재고">전체</button>
              <button class="btn-line" style="white-space:nowrap; padding:0 12px" onclick="stkAsOfSet(0)" title="오늘 기준 = 지금 재고 — 내일 납기로 이미 올라온 출고도 빠진 수량(창고 실물 기준)">오늘</button>
              <button class="btn-line" style="white-space:nowrap; padding:0 12px" onclick="stkAsOfSet(-1)" title="지난달 말일 기준 재고 — 월말 재고 확인용">전월말</button>
            </div>
          </div>
          <div class="fld" style="flex:0 0 90px"><button class="btn-teal" style="width:100%" onclick="stkStatusLoad()">조회</button></div>
          <div class="fld" style="flex:0 0 auto; margin-left:auto">
            <span class="tipx" title="[현재고] = 입고(I·R·A) − 출고(O). 수불원장(TBL_STOCK_LEDGER) 단일 소스라 재고마감과 같은 값입니다.&#10;출고는 발주현황표 저장 시 원장에 자동 기록되므로 따로 넣지 않아도 됩니다.&#10;&#10;[기준일] 비우면 전체(=지금 현재고) / 날짜를 넣으면 그날까지의 기말.&#10;  → 마감월 말일로 맞추면 재고마감 기말과 대사됩니다.&#10;&#10;[음수 현재고] 입고 없이 출고만 있다는 뜻 = 입고 누락 신호입니다(오류가 아니라 알림).&#10;&#10;[② 수불 내역] ① 표에서 품목 행을 클릭하면 그 품목을 이루는 개별 입·출고 거래가 아래에 나옵니다.">ℹ️ 도움말</span>
          </div>
        </div>
        <!-- ① 제목 · 요약 · 상태를 한 줄에. stkStatusSum 은 JS가 통째로 덮어쓰므로 형제로 분리해 둔다 -->
        <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin:10px 0 4px">
          <span style="font-weight:800;font-size:13.5px;color:#1f2a37;border-left:4px solid var(--logi-teal);padding-left:9px;white-space:nowrap">① 품목별 현재고</span>
          <%-- ★기준일 표시를 제목 바로 옆으로 (2026-08-01 지적) — 오른쪽 끝에 두니 화면이 좁을 때
               잘려서, 지금 보고 있는 게 '현재고'인지 '과거 어느 시점'인지 알 수 없었다. --%>
          <b id="stkAsOfLbl" style="font-size:12.5px;color:#178074;white-space:nowrap">전체 (현재고)</b>
          <span class="close-summary" id="stkStatusSum" style="margin:0">[조회] 또는 [새로고침]을 누르세요.</span>
          <%-- 매칭코드 하위 행 일괄 접기/펼치기 (2026-08-07 요청) — 매칭이 여럿인 품목은
               한 줄이 다섯 줄까지 늘어나 목록을 훑기 어렵다. 줄마다 ▼ 로도 접을 수 있다. --%>
          <button class="btn-line" id="stkExpBtn" onclick="stkExpToggleAll()" style="height:24px;padding:0 9px;font-size:12px;white-space:nowrap"
                  title="매칭코드 하위 줄을 한꺼번에 접거나 펼칩니다. 줄마다 있는 ▼ 로 하나씩도 됩니다.">▼ 매칭 접기</button><button class="btn-line" id="stkVenBtn" onclick="stkVenToggle()" style="height:24px;padding:0 9px;font-size:12px;white-space:nowrap;background:#e3f2ee;color:#0f6b5e;font-weight:800" title="품목을 대표 매입처(가장 최근에 입고한 매입처 → 없으면 상품마스터 거래처)로 묶어 소계와 함께 봅니다. 매입처 줄을 누르면 접힙니다.">🏷 매입처별</button><button class="btn-line" id="stkVenFoldBtn" onclick="stkVenFoldAll()" style="height:24px;padding:0 9px;font-size:12px;white-space:nowrap;display:none" title="매입처 묶음을 한꺼번에 접거나 펼칩니다.">⊟ 매입처 접기</button><input type="text" id="stkVenQ" placeholder="🔍 매입처 검색" oninput="stkVenQIn(this)" onkeydown="stkVenQIn(this, event)" autocomplete="off" style="display:none;height:24px;width:150px;font-size:12px;padding:0 8px;border:1px solid #b9dccf;border-radius:6px" title="매입처 이름·코드 일부로 거릅니다(한/영 안 바꿔도 됨). 「없음」 = 매입처 없는 품목. Esc = 지우기">
          <span style="margin-left:auto;font-size:11.5px;color:#9aa7b3;white-space:nowrap">
            집계 <b id="stkStamp" style="color:#178074">—</b> · 행 클릭 → ② 수불내역
          </span>
        </div>
        <%-- ★여기 inline 값은 <첫 그리기 전> 임시값일 뿐이다 (2026-08-28) — 조회 후에는
               _stkLedFit 이 ②수불내역이 실제로 쓰는 만큼만 남기고 나머지를 ① 에 주도록
               style.maxHeight 를 덮어쓴다(「글자 축소시 하단 빈공간」의 이 화면 해법).
               [이력] 2026-08-06 「두 줄만큼 축소」= 46vh−68px → 2026-08-28 동적 배분으로 대체. --%>
        <div id="stkStatusWrap" tabindex="0" style="max-height:calc(46vh / var(--kz,1) - 68px); overflow:auto; outline:none"></div>
        <div class="close-pager" id="stkStatusPager"></div>
      </div>
      <%-- ★머리를 한 줄로 (2026-08-06 요청) — 종전에는 [제목] / [품목명] / [요약] 이
           서로 다른 줄에 있어 세 줄을 잡아먹고 그만큼 표가 아래로 밀렸다.
           한 줄에 모아 그만큼 표를 위로 올린다(카드 여백도 10→6px). --%>
      <div class="card" style="margin-top:2px">
        <div style="display:flex; align-items:baseline; gap:10px; flex-wrap:wrap; margin:0 0 6px">
          <div style="font-weight:800;font-size:13.5px;color:#1f2a37;border-left:4px solid #b06a00;padding-left:9px;white-space:nowrap">② 선택 품목 수불 내역 <span class="badge b-done" style="margin-left:4px">근거</span></div>
          <%-- 제목과 같은 줄에 서야 하므로 flex 로 둘을 양 끝으로 밀어 놓는다 --%>
          <div id="stkLedgerHead" style="flex:1 1 auto; min-width:0; display:flex; justify-content:space-between; align-items:baseline; gap:12px; color:#6b7a89"><%-- ★반드시 한 덩어리(span)로 감싼다 — 이 div 는 justify-content:space-between 인
              flex 줄이라, 글자와 <b> 를 낱개로 두면 조각들이 좌우 끝으로 밀려 버린다(2026-08-07 목격). --%><span>위 ① 표에서 <b>품목을 클릭</b>하면 그 품목의 수불 내역이 여기에 표시됩니다.</span></div>
          <%-- 기간 (2026-08-06 요청) — 기본 1개월. 오래된 품목은 수백 건이 한꺼번에 나와
                 최근 흐름이 안 보였다. ★서버 재조회 없이 화면에서만 자르므로 즉시 바뀐다. --%>
          <%-- 입고와 출고를 갈라 보는 별도 창 (2026-08-07 요청) —
                 ② 표는 입·출고가 한 줄로 섞여 있어 "얼마 들어와서 얼마 나갔나" 를 눈으로 세야 했다. --%>
          <%-- 큰 버튼·색 입힌다 (2026-08-07 요청) — 기간 버튼 틈에 섮여 안 보였다.
               기간 버튼은 '보기 설정'이고 이건 '다른 화면을 여는' 일이라 가중치가 다르다. --%>
          <button class="btn-teal" onclick="stkSplitExtClear()"
                  style="padding:0 14px;height:31px;font-size:13.5px;font-weight:800;white-space:nowrap;margin-right:10px;
                         background:#b06a00;border-color:#b06a00;box-shadow:0 1px 4px rgba(176,106,0,.35)"
                  title="선택한 품목의 입고내역과 출고내역을 따로 나눠 봅니다">⬇️⬆️ 입·출고 나누어보기</button>
          <div id="stkLedMonBox" style="display:flex; gap:3px; white-space:nowrap">
            <%-- ★처음 누렸던 상태(btn-teal)는 위 _stkLedMon 기본값과 반드시 같아야 한다 —
                   어긋나면 다른 버튼이 눌린 듯 보이는데 실제로는 다른 기간이 나온다 --%>
            <button class="btn-line" data-m="1"  style="padding:0 9px;height:26px;font-size:12px" onclick="stkLedMon(1)">1개월</button>
            <button class="btn-line" data-m="2"  style="padding:0 9px;height:26px;font-size:12px" onclick="stkLedMon(2)">2개월</button>
            <button class="btn-line" data-m="3"  style="padding:0 9px;height:26px;font-size:12px" onclick="stkLedMon(3)">3개월</button>
            <button class="btn-line" data-m="6"  style="padding:0 9px;height:26px;font-size:12px" onclick="stkLedMon(6)">6개월</button>
            <button class="btn-line" data-m="12" style="padding:0 9px;height:26px;font-size:12px" onclick="stkLedMon(12)">12개월</button>
            <button class="btn-teal" data-m="0"  style="padding:0 9px;height:26px;font-size:12px" onclick="stkLedMon(0)" title="이 품목의 전 기간 수불 내역">전체</button><button class="btn-line logi-xls" style="padding:0 9px;height:26px;font-size:12px;margin-left:8px" onclick="stkLedXls()" title="지금 보이는 수불 내역(기간·달 합계·해당월재고·본사 재고 포함)을 엑셀로 (2026-12-17)">📥 엑셀출력</button><button class="btn-line" style="padding:0 9px;height:26px;font-size:12px" onclick="stkLedPrint()" title="지금 보이는 수불 내역을 인쇄합니다 — A4 가로 (2026-12-17)">🖨 인쇄</button>
          </div>
        </div>
        <div id="stkLedgerBody" tabindex="0" style="max-height:210px; overflow:auto; outline:none"></div>
      </div>

      <%-- 입·출고 나눠보기 창 — 서버를 다시 부르지 않는다. ② 가 이미 받아 둔
           _stkLedRaw 를 그대로 갈라 그리므로 즉시 열린다. --%>
      <%-- 적정재고 자동 산출 창 (2026-09-17) — 조건을 바꿔 다시 계산 · 제안 표 · 체크한 것만 [선택 적용](safeStockBulk src='A') --%>
      <div class="ss-modal" id="ssgPop">
        <div class="box" style="width:min(1500px,96vw); margin-top:1.5vh; max-height:97vh">
          <div style="padding:10px 16px; border-bottom:1px solid var(--logi-border); display:flex; align-items:center; gap:10px; flex-wrap:wrap">
            <b style="font-size:15px; white-space:nowrap">🧮 적정재고 자동 산출</b>
            <span style="font-size:12.5px;color:#37475a;white-space:nowrap">최근 <input type="number" id="ssgWin" min="7" max="365" step="1" title="7~365일. 짧게 잡으면 최근 흐름이 바로 반영되고, 길게 잡으면 완만해집니다" style="width:62px;height:28px;text-align:right"> 일 출고 ·
              리드타임 <input type="number" id="ssgLead" min="0" max="90" style="width:50px;height:28px;text-align:right"> 일 + 안전 <input type="number" id="ssgBuf" min="0" max="90" style="width:50px;height:28px;text-align:right"> 일 ·
              최소 출고일수 <input type="number" id="ssgMin" min="1" max="90" style="width:50px;height:28px;text-align:right"></span>
            <button class="btn-teal" style="height:30px;padding:0 14px;white-space:nowrap;font-weight:800" onclick="ssgLoad(false)">🔍 조회</button>
            <label style="font-size:12.5px;display:flex;align-items:center;gap:4px;cursor:pointer;white-space:nowrap" title="상품코드관리에서 손으로 넣은 값(수기)도 제안값으로 바꿉니다. 끄면 수기 품목은 체크할 수 없습니다."><input type="checkbox" id="ssgOverM" onchange="ssgRender()"> 수기 입력값도 덮어쓰기</label>
            <label style="font-size:12.5px;display:flex;align-items:center;gap:4px;cursor:pointer;white-space:nowrap;color:#c0392b;font-weight:700" title="적용하면 미달이 되는 품목만(충분한 품목은 숨김). 2026-09-17 「충분은 상관없고」"><input type="checkbox" id="ssgOnlyShort" checked onchange="ssgRender()"> 미달만</label>
            <label style="font-size:12.5px;display:flex;align-items:center;gap:4px;cursor:pointer;white-space:nowrap"><input type="checkbox" id="ssgOnlyChg" checked onchange="ssgRender()"> 바뀌는 것만</label>
            <label style="font-size:12.5px;display:flex;align-items:center;gap:4px;cursor:pointer;white-space:nowrap"><input type="checkbox" id="ssgIncSp" onchange="ssgRender()"> 간헐 포함</label>
            <span id="ssgSum" style="margin-left:auto;font-size:13px;color:#37475a;white-space:nowrap"></span>
            <button class="btn-teal" id="ssgApplyBtn" style="height:34px;padding:0 14px;font-weight:800;white-space:nowrap" onclick="ssgApply()">💾 선택 적용</button>
            <button class="btn-line" onclick="ssgClose()" style="padding:0 18px;height:34px;font-size:14px;font-weight:800;white-space:nowrap;border-width:2px;border-color:#b06a00;color:#b06a00">닫기 ✕</button>
          </div>
          <div style="padding:6px 16px 0;font-size:12.5px;color:#5a6b7a">적정 = 일평균 출고 × (리드타임 + 안전일수) → 입수 배수로 올림 · 상한 = 기간 출고량 · 출고 일수가 최소 출고일수보다 적으면 「간헐」(제안 없음) · 음수 재고는 0 으로 보고 가용을 셉니다.</div>
          <div id="ssgBody" style="padding:8px 16px 12px; overflow:auto; font-size:13px; max-height:calc(97vh - 110px)"></div>
        </div>
      </div>
      <div class="ss-modal" id="stkSplitPop">
        <div class="box" style="width:min(1500px,96vw); margin-top:1.5vh; max-height:97vh">
          <div style="padding:11px 16px; border-bottom:1px solid var(--logi-border); display:flex; align-items:baseline; gap:12px; flex-wrap:wrap">
            <b style="font-size:15px; white-space:nowrap">⬇️⬆️ 입·출고 나누어보기</b>
            <span id="stkSplitTit" style="color:#37475a; overflow:hidden; text-overflow:ellipsis; white-space:nowrap"></span>
            <span id="stkSplitSum" style="margin-left:auto; color:#37475a; font-size:13.5px; white-space:nowrap"></span>
            <%-- 닫기를 크게 (2026-08-07 요청) — 화면을 거의 다 덮는 창이라
                   빠져나오는 길이 한눈에 보여야 한다. --%>
            <button class="btn-line" onclick="stkSplitClose()"
                    style="padding:0 18px;height:36px;font-size:14.5px;font-weight:800;white-space:nowrap;
                           border-width:2px;border-color:#b06a00;color:#b06a00">닫기 ✕</button>
          </div>
          <%-- 창 안 표는 목록 화면보다 한 단계 크게 — 보려고 여는 창이라 여백이 있다 --%>
          <div id="stkSplitBody" style="padding:12px 16px; overflow:auto; font-size:13.5px"></div>
        </div>
      </div>
    </section>

    <!-- ===== ★ 출고현황표 (엑셀 업로드 → 출고량 자동작성) ===== -->
    <section id="panel-shipstatus" class="panel">
      <div class="logi-head">
        <div><h2>출고현황표 <span class="badge b-done">핵심</span></h2>
          <div class="sub">발주현황표(엑셀)를 업로드하면 <b>사업장·품목별 출고량</b> 과 <b>출고장별 수량</b> 이 자동 작성됩니다. 기준일자 <b id="ssDate">2026.06.19</b></div></div>
        <div class="actions">
          <%-- 2026-07-26 사용자: 탐색기(파일 선택창)를 먼저 띄우지 않는다 → 미리보기 모달을 열어
               지정 폴더의 자료를 최신순으로 보여주고, 최신 파일 내용을 바로 펼친다. --%>
          <%-- 표시는 「발주현황표 업로드」 (2026-08-28 요청, 출고현황표 iframe 과 동일) --%>
          <button class="btn-teal" id="ssBtnUpload" onclick="ssPvOpen(true)" title="지정한 자료 폴더의 발주현황표를 최신순으로 보여줍니다 (탐색기는 모달 안 [📄 파일 선택])">📤 발주현황표 업로드</button>
          <%-- [삭제 2026-07-05] 매출금액/매입금액 업로드·출고데이타저장 버튼 제거 → 좌측 '마감관리' 전용 메뉴(매출마감/매입마감/마감현황)로 대체 --%>
          <%-- [제외 2026-07-02] 출고현황표 다운로드 버튼 — 재노출 시 주석 해제 (ssDownload 함수는 유지)
          <button class="btn-line" id="ssBtnDownload" onclick="ssDownload()">📥 출고현황표 다운로드</button>
          --%>
          <button class="btn-line" id="ssBtnDownloadZone" onclick="ssDownloadByZone()" title="한 장(시트 1개)에 출고장을 위→아래로 색·테두리로 구분해 출력합니다. 각 출고장에는 실제 출고된 품목만 표시(상품 없는 품목·물건 없는 출고장 제외). 현장에서 출고장별 물건 확인·인쇄용">🏷️ 출고장별 출력</button>
          <%-- [제외 2026-07-02] PDF 출력 버튼 — 재노출 시 주석 해제 (ssPdf 함수는 유지)
          <button class="btn-line" id="ssBtnPdf" onclick="ssPdf()">📄 PDF 출력</button>
          --%>
        </div>
      </div>
      <%-- multiple : 발주현황표가 <김해·제주 뺀 것>과 <김해·제주>로 나뉘어 오는 날이 있어
           한꺼번에 고를 수 있게 했다 (2026-08-28 요청). 담은 파일은 모달의 '담은 파일' 표에 쌓인다. --%>
      <%-- ★onclick 에서 value 를 비운다 (2026-08-28 「초기화하고 파일선택 한번은 안 됨, 두번째 됨」).
           <input type=file> 은 <같은 파일을 다시 고르면 change 가 안 뜬다> — value 가 그대로라서.
           [비우기]로 목록만 비우고 방금 그 파일을 다시 고르면 아무 일도 안 일어나던 것이 이 때문이다.
           고르기 <직전에> 비워 두면 같은 파일이라도 늘 change 가 뜬다. --%>
      <input type="file" id="ssFile" class="ss-file" accept=".xlsx,.xls" multiple onclick="this.value=''" onchange="ssUpload(this)">
      <input type="file" id="ssSalesFile" class="ss-file" accept=".xlsx,.xls" onchange="ssSalesUpload(this)">
      <input type="file" id="ssCostFile" class="ss-file" accept=".xlsx,.xls" onchange="ssCostUpload(this)">

      <!-- 발주현황표 미리보기 모달 (파일선택 → 내용확인 → 시트선택 → 작성) -->
      <div class="ss-modal" id="ssPvOverlay">
        <div class="box">
          <div class="mh">
            <h4>📋 발주현황표 미리보기 — 내용 확인 후 작성</h4>
            <button class="x" onclick="ssPvOpen(false)">&times;</button>
          </div>
          <%-- 2026-07-26 사용자: [폴더 지정]·[파일 선택]·[도움말]을 좌측 목록 머리에서 <b>모달 상단</b>으로 올림.
               자료를 여는 두 가지 방법이 화면 맨 위에 나란히 보이게 하고, 긴 설명은 도움말 카드로 접어 둔다. --%>
          <div class="mbar">
            <%-- [제외 2026-08-28 요청] 📂 폴더 지정 · ↻ 새로고침 · 좌측 패널(폴더의 엑셀 / 오늘 올린 이력)
                 — 파일을 [파일 선택]으로 여러 개 담고 '담은 파일' 표에서 다루게 되면서 자리만 차지했다.
                 ★요소는 지우지 않고 감추기만 한다 — ssDirList·ssHistRenderList·ssUpHistRender 가
                   이 안의 id 로 값을 쓰기 때문에 지우면 그 함수들이 깨진다. 되살리려면 display:none 만 빼면 된다. --%>
            <button class="btn-teal" style="display:none; padding:4px 12px; font-size:12.5px" onclick="ssPickDir()"
                    title="자료가 있는 폴더를 지정하면 그 안의 발주현황표가 좌측에 최신순으로 나열됩니다(다음부터 기억).&#10;※ 다운로드 폴더 자체는 브라우저가 막습니다 — 그 안에 전용 하위폴더를 만들어 지정하세요.">📂 폴더 지정</button>
            <button class="btn-line" style="padding:4px 12px; font-size:12.5px" onclick="document.getElementById('ssFile').click()"
                    title="탐색기에서 엑셀 파일을 엽니다(폴더 밖 파일용).&#10;여러 개를 한꺼번에 고를 수 있습니다 — Ctrl 또는 Shift 로 다중선택.&#10;고른 파일은 아래 '담은 파일' 목록에 쌓이고 [작성] 때 한 번에 반영됩니다.">📄 파일 선택 <span style="font-weight:400;color:#9aa7b3">(여러 개 가능)</span></button>
            <button class="btn-line" style="display:none; padding:4px 10px; font-size:12.5px" onclick="ssDirList()" title="지정한 폴더의 목록을 다시 읽습니다">↻ 새로고침</button>
            <span style="flex:0 0 1px; width:1px; height:20px; background:var(--logi-border)"></span>
            <span>파일 <b id="ssPvFile">-</b></span>
            <span id="ssPvSheetWrap" style="display:none">시트
              <select id="ssPvSheet" onchange="ssPvSheetChg()"></select>
            </span>
            <button class="btn-line" id="ssPvHelpBtn" style="margin-left:auto; padding:4px 12px; font-size:12.5px" onclick="ssPvHelp()"
                    title="이 화면 사용법 — 데이터 연계(출고장+납품일자가 같으면 대체) / 폴더 지정 / 파일 선택 / 출고일자">ℹ️ 도움말</button>
          </div>
          <%-- 도움말: 기본 접힘(화면이 빽빽해 상시 노출하면 미리보기 표가 밀림 — 매출 그래프 도움말과 같은 방식).
               ★2026-07-27 사용자: "도움말이 너무 방대" → 한 줄 요약형으로 줄임. 세부 설명은 각 버튼·아이콘의 hover 툴팁에 있다.
                 다시 늘리자는 얘기가 나오면 이 이력부터 확인할 것. --%>
          <div id="ssPvHelpBox" style="display:none; flex:0 0 auto; margin:12px 20px 0; padding:11px 14px; background:#f4f8f7; border:1px solid #d5e6e2; border-radius:8px; font-size:12.5px; line-height:1.7; color:#37475a">
            <%-- ① 데이터 연계 = 기존자료가 있을 때 어떻게 되나 (2026-07-27 요청) — 이 화면에서 가장 헷갈리는 규칙이라 맨 위·단독 카드.
                 구현: UserController.saveShipoutMst(그룹키) · User_SQL markShipoutHistory / getShipoutNextJobSeq.
                 ★규칙을 고치면 이 카드도 같이 고칠 것. --%>
            <div style="padding:9px 12px; background:#fff; border:1px solid #bcd6d0; border-left:4px solid #1f9b8e; border-radius:7px; margin-bottom:10px">
              <div style="font-weight:700; color:#137a6c; margin-bottom:3px">🔗 데이터 연계 <span style="font-weight:400; color:#9aa7b3; font-size:11.5px">— 이미 올린 자료가 있을 때</span></div>
              <div><b style="color:#c0392b">출고장 + 납품일자</b> 가 같으면 <b>기존 자료를 대체</b>합니다. <b>출고일자는 보지 않습니다.</b><br>
                기존 자료는 지워지지 않고 <b>이력으로 내려가고</b> 새로 올린 것이 활성이 됩니다 — <b>잘못 올렸으면 바른 파일을 그냥 다시 올리면</b> 됩니다.<br>
                <span style="color:#6b7a89">다른 출고장·다른 납품일자 자료는 그대로 남습니다(한 파일에 물류센터가 여러 곳이면 조합마다 따로 판정). 화면은 이 파일로 <b>통째 교체</b>되고, 재고는 출고일자별로 다시 계산됩니다.</span></div>
            </div>
            <div style="display:flex; gap:16px; flex-wrap:wrap">
              <div style="flex:1 1 300px; min-width:270px">
                <b style="color:#137a6c">📂 폴더 지정</b> — 자료 폴더를 <b>한 번만</b> 지정하면 그 안의 파일이 좌측에 최신순으로 나열되고 최근 파일이 자동으로 펼쳐집니다.<br>
                <span style="color:#8a6414">⚠️ 다운로드 폴더 <b>자체</b>는 안 됩니다 — 그 안에 하위폴더를 만들어 지정하세요(Chrome·Edge 전용).</span><br>
                <b style="color:#137a6c">📄 파일 선택</b> — 폴더 밖 파일 하나를 직접 엽니다.
              </div>
              <div style="flex:1 1 300px; min-width:270px">
                <b style="color:#137a6c">파일 목록</b> — <code>2026.07.11_13.25.10</code> 처럼 <b>날짜로 시작하는 xlsx</b>만 나옵니다. <b>🗑</b>=「_삭제됨」, <b>작성 후</b>=「_반영됨」 하위폴더로 이동(복구 가능).<br>
                <b style="color:#137a6c">🕘 올린 이력</b> — 좌측 아래, <b>서버에 실제 반영한</b> 것이 최신순. <b style="color:#137a6c">초록 줄</b>=지금 펼친 파일(이미 올린 자료).
              </div>
              <div style="flex:1 1 300px; min-width:270px">
                <b style="color:#137a6c">✔ 작성 전에</b> — 내용을 확인하고 아래 <b>출고일자</b>를 확인·수정한 뒤 누르세요. 미리보기의 <b>노란 칸</b>이 반영되는 컬럼입니다.<br>
                <span style="color:#137a6c">※ <b>출고일자</b>는 <b>엑셀의 납기일자</b>가 그대로 들어옵니다 — <b>출고장(김해·제주 포함) 구분 없이</b> 전 행이 이 날짜로 저장됩니다.</span><br>
                <span style="color:#6b7a89">오류가 있어도 저장은 진행됩니다(알림만). 새 사업장은 자동 등록됩니다.</span>
              </div>
            </div>
            <%-- 브라우저 다운로드 위치를 전용 폴더로 바꿔 두면 '받기 → 옮기기'가 사라진다.
                 ★chrome:// 주소는 링크 클릭으로 못 연다(브라우저가 막음) → 복사해서 주소창에 붙여넣게 안내 + [복사] 버튼. --%>
            <div style="margin-top:10px; padding:8px 12px; background:#fff; border:1px dashed #bcd6d0; border-radius:7px">
              <div style="font-weight:700; color:#137a6c; margin-bottom:3px">⚙️ 받은 파일이 바로 그 폴더에 쌓이게 하기 <span style="font-weight:400; color:#9aa7b3; font-size:11.5px">— 크롬 다운로드 위치 바꾸기(한 번만)</span></div>
              <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap">
                <span><b>①</b> 주소창에 붙여넣고 Enter</span>
                <code id="ssPvChromeUrl" style="background:#eef4f3; border:1px solid #d5e6e2; border-radius:4px; padding:2px 7px; font-size:12.5px; color:#1f2a37">chrome://settings/downloads</code>
                <button class="btn-line" style="padding:2px 9px; font-size:11.5px" onclick="ssCopyTxt('chrome://settings/downloads', this)" title="주소를 복사합니다. 크롬 주소창에 붙여넣고 Enter 를 누르세요.&#10;※ 눌러서는 안 열립니다 — 브라우저가 설정 페이지로의 링크 이동을 막습니다.">📋 복사</button>
                <span style="color:#9aa7b3; font-size:11.5px">(엣지 <code style="background:#eef4f3;border:1px solid #d5e6e2;border-radius:4px;padding:1px 5px">edge://settings/downloads</code>
                  <button class="btn-line" style="padding:1px 7px; font-size:11px" onclick="ssCopyTxt('edge://settings/downloads', this)">📋</button>)</span>
              </div>
              <div style="margin-top:3px"><b>②</b> <b>「다운로드 위치」 → [변경]</b> → 새 하위폴더 지정 &nbsp;<b>③</b> 이 화면 <b>📂 폴더 지정</b> 에서 <b>같은 폴더</b> 선택
                <span style="color:#8a6414; font-size:11.5px">— 위 주소는 눌러도 안 열립니다. 꼭 <b>복사해서 주소창에</b> 붙여넣으세요.</span></div>
            </div>
          </div>
          <div class="mbody" style="display:flex; gap:12px; align-items:flex-start">
            <!-- 좌측: 지정한 자료 폴더의 파일 목록. 클릭하면 우측 미리보기에 표시 -->
            <%-- ★좌우 높이를 같은 값으로 '고정'한다 (2026-08-01 요청)
                 종전에는 우측이 내용만큼 늘어나서, 품목코드 연결 표가 생기면 모달이 통째로 커지고
                 파일을 고를 때마다 화면이 출렁였다. 이제 파일 선택 전·후 높이가 같고,
                 연결 표가 생기면 아래 미리보기 표 영역만 그만큼 줄어든다.
                 기본 높이도 60vh → 72vh 로 키웠다(처음부터 넓게 보이게). --%>
            <div id="ssPvSide" style="display:none; width:400px; flex:0 0 400px; border:1px solid var(--logi-border); border-radius:7px; flex-direction:column; height:72vh">
              <%-- 폴더 지정·파일 선택·새로고침 버튼은 모달 상단(mbar)으로 이동(2026-07-26). 여기는 제목만. --%>
              <div style="padding:7px 9px; border-bottom:1px solid var(--logi-border); background:#f4f8f7; flex:0 0 auto">
                <div style="display:flex; align-items:center; gap:6px">
                  <%-- 2026-07-27: 아래 '업로드 이력'과 이름이 겹쳐 헷갈린다 → 위는 '폴더의 엑셀'로 명시 --%>
                  <span style="flex:1; font-weight:700; color:#37475a; font-size:14px">📁 폴더의 엑셀 <span style="font-weight:400;font-size:12px;color:#9aa7b3" title="지정한 폴더에 있는 발주현황표 파일입니다(아직 서버에 올린 것과는 무관).&#10;파일 수정시각 기준 내림차순 — 맨 위가 가장 최근 자료이고, 모달을 열면 그 파일이 자동으로 펼쳐집니다">(최신순)</span></span>
                </div>
              </div>
              <div id="ssPvDirName" style="padding:4px 9px; font-size:12px; color:#137a6c; border-bottom:1px solid #eef3f1; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; flex:0 0 auto"></div>
              <%-- ★위/아래를 반반으로 고정(2026-07-27) — flex:1 1 0 이라 한쪽 내용이 많아도 다른 쪽이 찌그러지지 않는다.
                   종전 flex:0 1 auto 는 아래 이력이 수백 건이면 위 파일 목록이 0으로 밀렸다. --%>
              <div id="ssPvHist" style="overflow-y:auto; flex:1 1 0; min-height:96px"></div>
              <%-- 좌측 하단: 서버에 실제 반영된 업로드 이력 (기본 = 오늘 올린 것) — 2026-07-27 사용자 요청 --%>
              <div style="display:flex; align-items:center; gap:6px; padding:6px 9px; background:#f4f8f7; border-top:2px solid var(--logi-border); border-bottom:1px solid var(--logi-border); flex:0 0 auto">
                <span style="flex:1; min-width:0; font-weight:700; color:#37475a; font-size:14px">🕘 <span id="ssPvUpHistTit">오늘</span> 올린 이력
                  <span style="font-weight:400; font-size:12px; color:#9aa7b3"
                        title="서버(TBL_SHIPOUT_MST)에 실제로 반영된 배치입니다. 업로드한 시각 기준 최신이 맨 위에 옵니다.&#10;· 초록 줄 = 지금 펼쳐 둔 파일 (이미 올린 자료)&#10;· 이력 = 뒤에 올린 자료로 덮인 예전 배치&#10;· 줄을 누르면 그 파일을 다시 펼칩니다(지정 폴더에 있을 때)">(최신순)</span>
                  <b id="ssPvUpHistCnt" style="font-weight:700; font-size:12px; color:#137a6c; margin-left:2px"></b>
                </span>
                <%-- 기본은 '오늘'. 지난 자료 확인용으로 '3일' 전환 링크만 둔다(2026-07-27: 7일→3일) --%>
                <span id="ssPvUpHistTab" style="flex:0 0 auto; font-size:12px; color:#9aa7b3"></span>
                <span onclick="ssUpHistLoad()" title="업로드 이력 다시 읽기" style="flex:0 0 auto; cursor:pointer; color:#137a6c; font-size:14px">↻</span>
              </div>
              <div id="ssPvUpHist" style="overflow-y:auto; flex:1 1 0; min-height:96px"></div>
            </div>
            <!-- 우측: 기존 미리보기 표. 좌측과 같은 고정 높이(72vh)의 세로 flex —
                 위쪽(인식결과·오류·연결표)이 늘어나면 아래 표가 그만큼 줄고, 바깥 높이는 안 변한다. -->
            <div style="flex:1; min-width:0; height:72vh; display:flex; flex-direction:column">
              <%-- 담은 파일 목록 (2026-08-28 요청) — 파일을 여러 개 담아 [작성] 한 번으로 반영한다.
                   줄을 누르면 그 파일이 아래 미리보기에 뜨고, [제거]로 뺄 수 있다. 내용은 logi-oh.js ssPvListRender. --%>
              <div id="ssPvFiles" style="flex:0 0 auto; display:none"></div>
              <div id="ssPvInfo" style="flex:0 0 auto"></div>
              <%-- 오류내역 — 양식이 다르거나 값이 빠진 행이 있을 때만 채워진다(ssPvRender) --%>
              <div id="ssPvErr" style="flex:0 0 auto"></div>
              <%-- 미매핑 — 우리 품목으로 해석되지 않는 품목코드가 있을 때만 나온다(ssXrefRender, 2026-08-01).
                   ★저장을 막지 않는다. 원본은 그대로 저장되고 그 행만 재고 반영이 보류된다.
                     여기서 연결하면 서버가 과거분까지 소급으로 채운다. --%>
              <div id="ssPvXref" style="flex:0 0 auto"></div>
              <%-- ★max-height 가 아니라 flex 로 남는 높이를 차지한다. min-height:0 이 없으면
                   flex 항목이 내용만큼 부풀어 스크롤이 안 생긴다(세로 flex 의 고전적 함정). --%>
              <div id="ssPvWrap" style="flex:1 1 auto; min-height:0; overflow:auto; border:1px solid var(--logi-border); border-radius:7px">
                <table class="ss-pv" id="ssPvTbl"></table>
              </div>
            </div>
          </div>
          <div class="mfoot" style="align-items:center">
            <%-- 좌측 알림: 역순 업로드(마지막에 올린 자료보다 이전)
                 ※ 조기출고(김해·제주) 알림줄은 2026-07-29 규칙 폐지로 제거 --%>
            <span style="margin-right:auto;min-width:0;display:flex;flex-direction:column;gap:2px">
              <%-- 이전 자료 알림 — 빨강 + 살짝 깜박(.ss-blink, ssBackMsgUpd 가 붙였다 뗀다) --%>
              <span id="ssPvBackMsg" style="font-size:12.5px;font-weight:700;color:#c0392b;display:none"></span>
            </span>
            <%-- 파일별 납품일자 모드 (2026-08-28 요청) — 한 달치를 한꺼번에 올릴 때 쓴다.
                 체크하면 아래 출고일자 칸을 쓰지 않고, <행마다 그 엑셀의 납품일자>를 출고일자로 저장한다. --%>
            <label id="ssPvPerFileWrap" style="display:inline-flex;align-items:center;gap:5px;margin-right:12px;font-size:13px;font-weight:700;color:#37475a;cursor:pointer"
                   title="체크하면 출고일자를 하나로 통일하지 않고, <행마다 그 엑셀의 납품일자>를 출고일자로 저장합니다.&#10;한 달치처럼 날짜가 여러 개인 파일을 한꺼번에 올릴 때 쓰세요.">
              <input type="checkbox" id="ssPvPerFile" onchange="ssPvPerFileChg()" style="width:16px;height:16px;cursor:pointer"> 파일별 납품일자로
              <%-- 납품일자가 3개 이상일 때만 뜬다(ssPvPerFileHint) — 그때는 이 체크가 사실상 필수다 --%>
              <span id="ssPvPerFileTip" style="display:none;font-size:11.5px;font-weight:700;color:#8a6414;white-space:nowrap"></span>
            </label>
            <span style="font-size:16px;font-weight:700;color:#37475a;margin-right:10px">출고일자
              <input type="date" id="ssPvShpoutDt" oninput="this.setAttribute('data-touched','1');ssBackMsgUpd()"
                     style="height:38px;border:1px solid var(--logi-border);border-radius:6px;padding:0 10px;font-size:16px;font-weight:700;margin:0 4px"
                     title="엑셀의 납기일자가 그대로 들어옵니다 — 수정 가능.&#10;출고장(김해·제주 포함) 구분 없이 이 날짜로 전체 행이 저장되고 조회됩니다">
            </span>
            <button class="btn-line" onclick="ssPvOpen(false)">취소</button>
            <button class="btn-teal" id="ssPvApplyBtn" onclick="ssPvApply()">✔ 작성 (대시보드 반영)</button>
          </div>
        </div>
      </div>

      <!-- 매출금액(매입단가) 미리보기 모달 — 발주현황표 미리보기와 동일 스타일 -->
      <div class="ss-modal" id="ssSalesPvOverlay">
        <div class="box">
          <div class="mh">
            <h4>💰 매출금액(매입단가) 미리보기 — 내용 확인 후 작성</h4>
            <button class="x" onclick="ssSalesPvOpen(false)">&times;</button>
          </div>
          <div class="mbar">
            <span>파일 <b id="ssSalesPvFile">-</b></span>
            <span id="ssSalesPvSheetWrap" style="display:none">시트
              <select id="ssSalesPvSheet" onchange="ssSalesPvRender()"></select>
            </span>
            <span style="margin-left:auto; color:#6b7a89">품목코드별 <b>매출액(매입금액)</b> 으로 반영됩니다</span>
          </div>
          <div class="mbody">
            <div id="ssSalesPvInfo"></div>
            <div style="max-height:56vh; overflow:auto; border:1px solid var(--logi-border); border-radius:7px">
              <table class="ss-pv" id="ssSalesPvTbl"></table>
            </div>
          </div>
          <div class="mfoot">
            <button class="btn-line" onclick="ssSalesPvOpen(false)">취소</button>
            <button class="btn-teal" id="ssSalesPvApplyBtn" onclick="ssSalesPvApply()">✔ 작성 (매출액 반영)</button>
          </div>
        </div>
      </div>

      <!-- 매입금액 미리보기 모달 — 매출금액 미리보기와 동일 스타일 -->
      <div class="ss-modal" id="ssCostPvOverlay">
        <div class="box">
          <div class="mh">
            <h4>🧾 매입금액 미리보기 — 내용 확인 후 작성</h4>
            <button class="x" onclick="ssCostPvOpen(false)">&times;</button>
          </div>
          <div class="mbar">
            <span>파일 <b id="ssCostPvFile">-</b></span>
            <span id="ssCostPvSheetWrap" style="display:none">시트
              <select id="ssCostPvSheet" onchange="ssCostPvRender()"></select>
            </span>
            <span style="margin-left:auto; color:#6b7a89">품목코드별 <b>매입액</b> 으로 반영 · 마진(매출−매입) 자동계산</span>
          </div>
          <div class="mbody">
            <div id="ssCostPvInfo"></div>
            <div style="max-height:56vh; overflow:auto; border:1px solid var(--logi-border); border-radius:7px">
              <table class="ss-pv" id="ssCostPvTbl"></table>
            </div>
          </div>
          <div class="mfoot">
            <button class="btn-line" onclick="ssCostPvOpen(false)">취소</button>
            <button class="btn-teal" id="ssCostPvApplyBtn" onclick="ssCostPvApply()">✔ 작성 (매입액 반영)</button>
          </div>
        </div>
      </div>

      <!-- 출고일자 기간 + 요약(KPI) 한 줄 컴팩트 바 -->
      <div class="ss-topbar">
        <div class="tb-left">
          <span class="db-ic">📅</span>
          <label>출고일자</label>
          <input type="date" id="ssDateFrom" class="ss-datepick" onchange="ssLoadShipoutFromDB()" onclick="ssOpenCal(this)" onfocus="ssOpenCal(this)" title="클릭하여 달력 선택">
          <span style="color:#9aa7b3; font-weight:600">~</span>
          <input type="date" id="ssDateTo" class="ss-datepick" onchange="ssLoadShipoutFromDB()" onclick="ssOpenCal(this)" onfocus="ssOpenCal(this)" title="클릭하여 달력 선택">
          <button class="btn-teal" id="ssBtnSearch" style="padding:5px 14px" onclick="ssLoadShipoutFromDB()" title="선택한 출고일자의 데이터를 DB에서 다시 조회합니다">🔍 조회</button>
          <button class="btn-line" style="padding:5px 10px" onclick="ssOpenCal(document.getElementById('ssDateFrom'))" title="시작일 달력">📅</button>
          <button class="btn-line" id="ssBtnToday" style="padding:5px 14px" onclick="ssToday()">당일</button>
          <button class="btn-line" id="ssBtnMonth" style="padding:5px 12px" onclick="ssThisMonth()">당월</button>
        </div>
        <span id="ssDateInfo" class="ss-dateinfo"></span>
        <div class="tb-stats">
          <div class="st"><span class="st-l"><span id="ssKpiPrefix">당일</span> 출고품목</span><span class="st-v" id="ssKpiItem">0</span></div>
          <div class="st"><span class="st-l">출고수량(BOX)</span><span class="st-v" id="ssKpiQty">0</span></div>
          <div class="st"><span class="st-l">출고장 수</span><span class="st-v" id="ssKpiZone">0</span></div>
          <div class="st"><span class="st-l">사업장</span><span class="st-v" id="ssKpiBiz">0</span></div>
        </div>
      </div>

      <!-- 메인 출고현황표 (상단: 사업장·품목명 / 좌측: 출고장 행 / 하단: 출고내역·재고) -->
      <div class="card" id="ssCard">
        <div style="display:flex; align-items:center; justify-content:flex-start; margin-bottom:12px; flex-wrap:wrap; gap:8px">
          <div style="display:flex; gap:6px; align-items:center; flex-wrap:wrap">
            <label style="font-size:12px; color:#37475a; font-weight:700">🔎 사업장 찾기</label>
            <input id="ssBizFind" type="text" list="ssBizFindList" placeholder="사업장명 입력" oninput="ssBizFind(this.value, true)" onkeydown="if(event.keyCode===13){ssBizFind(this.value, false);}" style="height:32px; border:1px solid var(--logi-border); border-radius:6px; padding:0 8px; font-size:12.5px; width:160px">
            <datalist id="ssBizFindList"></datalist>
            <button class="btn-line" style="padding:5px 9px" onclick="ssBizFindClear()" title="찾기 해제(전체 보기)">전체</button>
            <span style="display:inline-flex; gap:4px; align-items:center; margin-left:6px; padding-left:8px; border-left:1px solid var(--logi-border)">
              <button class="btn-line" style="padding:5px 9px" onclick="ssZoomOut()" title="축소">🔍－</button>
              <span id="ssZoomLbl" style="min-width:42px; text-align:center; font-size:12px; font-weight:700; color:#178074">100%</span>
              <button class="btn-line" style="padding:5px 9px" onclick="ssZoomIn()" title="확대">🔍＋</button>
              <button class="btn-line" id="ssBtnFull" style="padding:5px 11px" onclick="ssFullExpand()" title="출고현황표를 화면 전체로 덮기">⛶ 전체화면</button>
              <button class="btn-line seg-on" id="ssBtnBasic" style="padding:5px 11px" onclick="ssFullExit()" title="기본 화면 + 원래 크기로">⟲ 기본화면</button>
            </span>
          </div>
          <div style="display:flex; gap:6px; align-items:center; flex-wrap:wrap">
            <button class="btn-line" id="ssBtnZoneToggle" style="padding:5px 11px; min-width:112px; text-align:center" onclick="ssToggleAllZones()">－ 출고장 접기</button>
            <span class="ss-gord-wrap" id="ssGordWrap">
              <button class="btn-line" style="padding:5px 11px" onclick="ssGordOpen(event)" title="출고장 그룹(물류센터) 표시 순서를 지정합니다. 브라우저에 저장되어 수정하지 않는 한 유지됩니다">⚙ 그룹순서</button>
              <div class="ss-gord-pop" id="ssGordPop"></div>
            </span>
            <button class="btn-teal" style="padding:5px 11px" onclick="ssAddItem()">＋ 품목 추가</button>
            <button class="btn-line" style="padding:5px 11px" onclick="ssAddZone()">＋ 출고장 추가</button>
            <%-- [제외 2026-07-02] 출고장 초기화 버튼 — 재노출 시 주석 해제 (ssClearAll 함수는 유지)
            <button class="btn-line" style="padding:5px 11px; color:#c0392b; border-color:#e3b4ae" onclick="ssClearAll()" title="모든 출고장 데이터를 비웁니다(샘플 포함). 이후 엑셀 업로드로 새로 채울 수 있습니다.">🔄 출고장 초기화</button>
            --%>
            <label style="font-size:12px; color:#37475a; margin-left:6px; cursor:pointer"><input type="checkbox" id="ssSumFront" onchange="ssRender()" style="vertical-align:-1px" checked> 합계 맨앞</label>
            <%-- [제외 2026-07-02] 사업장 회전 체크박스 — 재노출 시 주석 해제 (ssToggleBizAnim 함수는 유지)
            <label style="font-size:12px; color:#178074; margin-left:6px; cursor:pointer" title="사업장을 가운데로 두고 우측→좌측으로 5초마다 회전(원통 캐러셀). 활성 사업장만 또렷, 끝나면 반복"><input type="checkbox" id="ssBizAnim" onchange="ssToggleBizAnim()" style="vertical-align:-1px"> 사업장 회전</label>
            --%>
            <label style="font-size:12px; color:#6b7a89; margin-left:6px">사업장 보기</label>
            <select id="ssBizSel" onchange="ssRender()" style="height:32px; border:1px solid var(--logi-border); border-radius:6px; padding:0 8px; font-size:12.5px"></select>
          </div>
        </div>
        <div id="ssHiddenBar" class="ss-hidden-bar" style="display:none"></div>
        <div class="ss-scroll">
          <table class="ss-tb sswide" id="ssWideTbl"></table>
        </div>
        <%-- [제외 2026-07-02] 하단 안내문 숨김 — 재노출 시 주석 해제
        <div class="note">※ <b>당일</b> 모드에서 출고장 행의 노란 칸을 클릭해 수량을 직접 입력하면(엔터/포커스아웃) <b>합계가 자동 재계산</b>됩니다. 사업장 헤더(뜨돈 등) 클릭 시 그 열 숨김(위 바에서 펼치기). 품목 많으면 가로 스크롤. 하단 월별/재고량은 데모용 가정값.</div>
        --%>
      </div>

    </section>

    <!-- ===== 기준정보 : 거래처(사업장) ===== -->
    <section id="panel-client" class="panel" style="padding:0;">
      <iframe id="if-client" src="" title="거래처관리(사업장)" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <!-- ===== 기준정보 : 매입/매출 거래처 (TBL_VENDOR_MST) ===== -->
    <section id="panel-vendor" class="panel" style="padding:0;">
      <iframe id="if-vendor" src="" title="매입/매출 거래처" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <!-- ===== 기준정보 : 상품 ===== -->
    <section id="panel-item" class="panel">
      <div class="logi-head"><div><h2>상품(품목)관리</h2><div class="sub">상품 마스터 · 바코드 · 단가</div></div>
        <div class="actions"><button class="btn-line">엑셀 업로드</button><button class="btn-teal">상품 등록</button></div></div>
      <div class="card">
        <table class="logi-tb">
          <thead><tr><th>상품코드</th><th>상품명</th><th>바코드</th><th>규격/단위</th><th>매입가</th><th>판매가</th><th>현재고</th></tr></thead>
          <tbody>
            <tr><td>ITM-1001</td><td class="txt-l">샘플 품목 A</td><td>8801234500011</td><td>500ml / EA</td><td>800</td><td>1,200</td><td>160</td></tr>
            <tr><td>ITM-1042</td><td class="txt-l">샘플 품목 B</td><td>8801234500042</td><td>1L / BOX</td><td>5,000</td><td>7,500</td><td>50</td></tr>
            <tr><td>ITM-1108</td><td class="txt-l">샘플 품목 C</td><td>8801234501108</td><td>2kg / EA</td><td>3,200</td><td>4,800</td><td>320</td></tr>
          </tbody>
        </table>
      </div>
    </section>

    <!-- ===== 기준정보 : 창고/로케이션 ===== -->
    <section id="panel-base" class="panel">
      <div class="logi-head"><div><h2>창고 / 로케이션</h2><div class="sub">창고 3개 + 로케이션(랙-단-칸) 마스터</div></div>
        <div class="actions"><button class="btn-teal">로케이션 등록</button></div></div>
      <div class="card">
        <h3>창고 (3)</h3>
        <table class="logi-tb">
          <thead><tr><th>창고코드</th><th>창고명</th><th>유형</th><th>구역</th><th>적재율</th></tr></thead>
          <tbody>
            <tr><td>WH1</td><td class="txt-l">제1창고</td><td>상온</td><td>A구역</td><td>62%</td></tr>
            <tr><td>WH2</td><td class="txt-l">제2창고</td><td>냉장</td><td>B구역</td><td>38%</td></tr>
            <tr><td>WH3</td><td class="txt-l">제3창고</td><td>외부</td><td>C구역</td><td>85%</td></tr>
          </tbody>
        </table>
        <div class="note">※ 로케이션 코드 체계: [창고]-[랙]-[단]-[칸] 예) WH1-A-02-03</div>
      </div>
    </section>

    <!-- ===== ① 입고등록 : 3개 창고 위치선정 (핵심) ===== -->
    <section id="panel-inbound" class="panel">
      <div class="logi-head">
        <div><h2>입고등록 <span class="badge b-done">핵심</span></h2>
          <div class="sub">입고 물품을 어느 창고에 적재할지 위치를 선정합니다. (창고 3개)</div></div>
        <div class="actions"><button class="btn-line">초기화</button><button class="btn-teal">입고 확정</button></div>
      </div>
      <div class="card">
        <h3>① 매입처 / 품목 / 수량</h3>
        <div class="form-row">
          <div class="fld"><label>매입처</label><select><option>광동(매입)</option><option>제주삼다수</option></select></div>
          <div class="fld"><label>상품코드 <span style="color:#9aa7b3">(ITM-1001 입력 시 동일위치 알림)</span></label>
            <input id="inItemCode" list="itemList" placeholder="예) ITM-1001" onchange="checkExistingStock(this.value)" onkeyup="if(event.keyCode==13)checkExistingStock(this.value)">
            <datalist id="itemList"><option value="ITM-1001"><option value="ITM-1042"><option value="ITM-1108"><option value="ITM-2001"></datalist>
          </div>
          <div class="fld"><label>상품명</label><input placeholder="상품명"></div>
          <div class="fld"><label>입고수량</label><input type="number" placeholder="0"></div>
          <div class="fld"><label>입고일자</label><input type="date"></div>
        </div>
        <div class="guide" id="inStockAlert" style="display:none"></div>
      </div>
      <div class="card">
        <h3>② 적재 창고 선정 <span class="note">(클릭하여 선택)</span></h3>
        <div class="wh-grid">
          <div class="wh-card sel" onclick="whSelect(this,'WH1')">
            <div class="wh-ic">🏬</div><div class="wh-nm">제1창고</div>
            <div class="wh-meta">상온 · A구역</div>
            <div class="wh-rate"><i style="width:62%"></i></div>
            <div class="wh-meta" style="margin-top:5px">적재율 62%</div>
          </div>
          <div class="wh-card" onclick="whSelect(this,'WH2')">
            <div class="wh-ic">🏬</div><div class="wh-nm">제2창고</div>
            <div class="wh-meta">냉장 · B구역</div>
            <div class="wh-rate"><i style="width:38%"></i></div>
            <div class="wh-meta" style="margin-top:5px">적재율 38%</div>
          </div>
          <div class="wh-card" onclick="whSelect(this,'WH3')">
            <div class="wh-ic">🏬</div><div class="wh-nm">제3창고</div>
            <div class="wh-meta">외부 · C구역</div>
            <div class="wh-rate"><i style="width:85%"></i></div>
            <div class="wh-meta" style="margin-top:5px">적재율 85%</div>
          </div>
        </div>

        <!-- 선택 창고의 세부 로케이션 맵 + 상태 + 위치선정 안내 (창고 클릭 시 표시) -->
        <div class="wh-detail" id="whDetail" style="display:none">
          <div class="wh-status" id="whStatus"></div>
          <div class="guide" id="whGuide"></div>
          <div class="loc-legend">
            <span><i style="background:#eafaf3;border:1px solid #8fd6c2"></i>빈자리</span>
            <span><i style="background:#fff;border:1px solid #dfe6e3"></i>사용중(여유)</span>
            <span><i style="background:#f1f3f4;border:1px solid #e0e3e5"></i>만재</span>
          </div>
          <div class="loc-map" id="locMap"></div>
          <div class="form-row" style="margin-top:16px">
            <div class="fld"><label>선택된 세부 로케이션</label><input id="locInput" placeholder="맵에서 위치를 클릭하세요"></div>
            <div class="fld"><label>비고</label><input placeholder="메모"></div>
          </div>
        </div>
      </div>
    </section>

    <!-- ===== 입고내역 ===== -->
    <section id="panel-inboundList" class="panel">
      <!-- 상단은 제목줄 + 조회줄 2줄만. 설명은 hover(title)로 뺐다 -->
      <div class="logi-head" style="margin-bottom:8px">
        <div><h2 style="margin:0">입고내역 <span class="badge b-done">수불</span>
          <span style="font-size:12px;font-weight:400;color:#9aa7b3;margin-left:6px">전체 품목 입고(수불) 거래 · 최신순</span></h2></div>
        <div class="actions"><button class="btn-teal" onclick="inboundListLoad()">↻ 새로고침</button></div>
      </div>
      <div class="card" style="padding-top:12px">
        <div class="form-row" style="margin-bottom:0; align-items:flex-end">
          <div class="fld" style="flex:0 0 150px"><label>시작일자</label><input type="date" id="inbFrom"></div>
          <div class="fld" style="flex:0 0 150px"><label>종료일자</label><input type="date" id="inbTo"></div>
          <div class="fld" style="flex:0 0 250px"><label>검색(품목/매입처)</label><input id="inbSrch" placeholder="검색어" onkeyup="if(event.keyCode===13)inboundListLoad()"></div>
          <div class="fld" style="flex:0 0 90px"><button class="btn-teal" style="width:100%" onclick="inboundListLoad()">조회</button></div>
          <div class="fld" style="flex:0 0 auto"><button type="button" class="btn-line logi-xls" style="height:36px; padding:0 12px" onclick="inbExcel()" title="지금 표를 그대로 엑셀로 저장합니다 — 고른 묶음(일자 ▸ 매입처 / 매입처 ▸ 일자)과 소계 · 총합계가 그대로 나옵니다. 접어 둔 묶음은 합계 줄만 나옵니다(화면에 아직 안 나온 줄까지 전부)">📥 엑셀출력</button></div>
          <div class="fld" style="flex:0 0 auto; margin-left:auto">
            <span class="tipx" title="[원천] 재고 수불원장(TBL_STOCK_LEDGER) 중 입고(IO_GB='I') 거래만 최신순으로.&#10;&#10;[등록하는 곳] 상품(품목)관리 ▸ 품목 행 클릭 ▸ 하단 재고 탭에서 입고를 등록하면 여기에 나옵니다.&#10;  (이 화면은 조회 전용입니다)&#10;&#10;[기간] 비우면 전체입니다.&#10;&#10;[출고는 안 나옵니다] 출고는 발주현황표에서 자동 기록되며 재고현황·매출내역에서 봅니다.">ℹ️ 도움말</span>
          </div>
        </div>
        <%-- 요약 + 묶음 토글. 위 조회줄과 겹치지 않게 한 줄로 흐르되 넘치면 자연스럽게 접힌다 --%>
        <div class="close-summary" id="inbSum" style="margin:10px 0 4px; display:flex; align-items:center; flex-wrap:wrap; gap:6px">[조회] 또는 [새로고침]을 누르세요.</div>
        <div id="inbWrap"></div>
        <div class="close-pager" id="inbPager"></div>
      </div>
    </section>

    <!-- ===== 창고별 재고현황 ===== -->
    <section id="panel-stock" class="panel">
      <div class="logi-head"><div><h2>창고별 재고현황</h2><div class="sub">3개 창고의 상품별 재고 수량</div></div></div>
      <div class="kpi-row">
        <div class="kpi"><div class="k-lbl">총 재고품목</div><div class="k-val">3 <small>종</small></div></div>
        <div class="kpi"><div class="k-lbl">제1창고</div><div class="k-val">140 <small>EA</small></div></div>
        <div class="kpi"><div class="k-lbl">제2창고</div><div class="k-val">50 <small>EA</small></div></div>
        <div class="kpi"><div class="k-lbl">제3창고</div><div class="k-val">340 <small>EA</small></div></div>
      </div>
      <div class="card">
        <table class="logi-tb">
          <thead><tr><th>상품코드</th><th>상품명</th><th>제1창고</th><th>제2창고</th><th>제3창고</th><th>합계</th></tr></thead>
          <tbody>
            <tr><td>ITM-1001</td><td class="txt-l">샘플 품목 A</td><td>120</td><td>0</td><td>40</td><td><b>160</b></td></tr>
            <tr><td>ITM-1042</td><td class="txt-l">샘플 품목 B</td><td>0</td><td>50</td><td>0</td><td><b>50</b></td></tr>
            <tr><td>ITM-1108</td><td class="txt-l">샘플 품목 C</td><td>20</td><td>0</td><td>300</td><td><b>320</b></td></tr>
          </tbody>
        </table>
      </div>
    </section>

    <!-- ===== 재고/위치 조회 (어디있는지 찾기) ===== -->
    <section id="panel-locate" class="panel">
      <div class="logi-head"><div><h2>재고 / 위치 조회</h2><div class="sub">상품이 어느 창고 · 어느 로케이션에 있는지 검색</div></div></div>
      <div class="card">
        <div class="form-row">
          <div class="fld"><label>상품코드/상품명/바코드</label><input placeholder="검색어 입력 또는 바코드 스캔"></div>
          <div class="fld" style="flex:0 0 120px; align-self:flex-end"><button class="btn-teal" style="width:100%">조회</button></div>
        </div>
        <table class="logi-tb">
          <thead><tr><th>상품코드</th><th>상품명</th><th>창고</th><th>로케이션</th><th>재고수량</th></tr></thead>
          <tbody>
            <tr><td>ITM-1001</td><td class="txt-l">샘플 품목 A</td><td>제1창고</td><td class="loc">A-02-03</td><td>120</td></tr>
            <tr><td>ITM-1001</td><td class="txt-l">샘플 품목 A</td><td>제3창고</td><td class="loc">C-04-01</td><td>40</td></tr>
          </tbody>
        </table>
        <div class="note">※ 동일 상품이 여러 창고/로케이션에 분산된 경우 모두 표시 → 출고 시 위치 확인.</div>
      </div>
    </section>

    <!-- ===== 주문(발주)등록 ===== -->
    <section id="panel-order" class="panel">
      <div class="logi-head"><div><h2>주문(발주)등록</h2><div class="sub">매출처로부터 받은 주문(발주) 등록</div></div>
        <div class="actions"><button class="btn-teal">발주 추가</button></div></div>
      <div class="card">
        <div class="form-row">
          <div class="fld"><label>매출처(발주처)</label><select><option>OO마트</option><option>△△유통</option></select></div>
          <div class="fld"><label>상품코드</label><input placeholder="ITM-"></div>
          <div class="fld"><label>발주수량</label><input type="number" placeholder="0"></div>
          <div class="fld"><label>희망납기</label><input type="date"></div>
        </div>
        <table class="logi-tb">
          <thead><tr><th>발주처</th><th>상품코드</th><th>상품명</th><th>수량</th><th>납기</th><th>상태</th></tr></thead>
          <tbody>
            <tr><td>OO마트</td><td>ITM-1001</td><td class="txt-l">샘플 품목 A</td><td>80</td><td>2026-06-20</td><td><span class="badge b-wait">대기</span></td></tr>
            <tr><td>△△유통</td><td>ITM-1108</td><td class="txt-l">샘플 품목 C</td><td>150</td><td>2026-06-21</td><td><span class="badge b-wait">대기</span></td></tr>
          </tbody>
        </table>
      </div>
    </section>

    <!-- ===== ② 발주리스트 (엑셀 다운로드) ===== -->
    <section id="panel-orderList" class="panel">
      <div class="logi-head"><div><h2>발주리스트 <span class="badge b-done">핵심</span></h2>
        <div class="sub">발주 상품을 재고와 매칭해 창고위치 자동선별 → 엑셀 다운로드</div></div>
        <div class="actions">
          <button class="btn-line" onclick="autoLocateOrders()">📍 창고위치 자동선별</button>
          <button class="btn-teal" onclick="downloadOrderExcel()">⬇ 엑셀 다운로드</button>
        </div></div>
      <div class="card">
        <div class="form-row">
          <div class="fld"><label>발주기간(시작)</label><input type="date"></div>
          <div class="fld"><label>발주기간(종료)</label><input type="date"></div>
          <div class="fld"><label>상태</label><select><option>전체</option><option>대기</option><option>출고완료</option></select></div>
          <div class="fld" style="flex:0 0 100px; align-self:flex-end"><button class="btn-line" style="width:100%">조회</button></div>
        </div>
        <table class="logi-tb">
          <thead><tr><th>발주일</th><th>발주처</th><th>상품코드</th><th>상품명</th><th>수량</th><th>적재위치 (자동선별)</th><th>상태</th></tr></thead>
          <tbody id="orderBody">
            <tr data-item="ITM-1001"><td>2026-06-18</td><td>OO마트</td><td>ITM-1001</td><td class="txt-l">샘플 품목 A</td><td>80</td><td class="oloc" style="color:#9aa7b3">미매칭</td><td><span class="badge b-wait">대기</span></td></tr>
            <tr data-item="ITM-1108"><td>2026-06-18</td><td>△△유통</td><td>ITM-1108</td><td class="txt-l">샘플 품목 C</td><td>150</td><td class="oloc" style="color:#9aa7b3">미매칭</td><td><span class="badge b-wait">대기</span></td></tr>
            <tr data-item="ITM-1042"><td>2026-06-18</td><td>□□상사</td><td>ITM-1042</td><td class="txt-l">샘플 품목 B</td><td>30</td><td class="oloc" style="color:#9aa7b3">미매칭</td><td><span class="badge b-wait">대기</span></td></tr>
          </tbody>
        </table>
        <div class="note" id="orderMatchNote">※ "창고위치 자동선별" 을 누르면 발주 상품의 현재고 위치를 찾아 적재위치를 채웁니다. (엑셀 다운로드 시 자동 매칭 후 위치 포함)</div>
      </div>
    </section>

    <!-- ===== ③ 출고지시 (발주내용 → 위치 찾아 출고) ===== -->
    <section id="panel-outbound" class="panel">
      <div class="logi-head"><div><h2>출고지시 <span class="badge b-done">핵심</span></h2>
        <div class="sub">발주건을 선택하면 적재위치를 찾아 정확히 출고를 처리합니다.</div></div>
        <div class="actions"><button class="btn-teal">출고 확정</button></div></div>
      <div class="card">
        <h3>출고 대상 발주</h3>
        <table class="logi-tb">
          <thead><tr><th>선택</th><th>발주처</th><th>상품</th><th>수량</th><th>찾을 위치 (피킹)</th><th>상태</th></tr></thead>
          <tbody>
            <tr><td><input type="checkbox"></td><td>OO마트</td><td class="txt-l">샘플 품목 A</td><td>80</td><td class="loc">제1창고 A-02-03</td><td><span class="badge b-wait">대기</span></td></tr>
            <tr><td><input type="checkbox"></td><td>△△유통</td><td class="txt-l">샘플 품목 C</td><td>150</td><td class="loc">제3창고 C-04-01</td><td><span class="badge b-ship">피킹중</span></td></tr>
          </tbody>
        </table>
        <div class="note">※ "찾을 위치" 를 보고 창고에서 정확히 피킹 → 출고 확정 → 재고 차감 + 거래명세서 발행.</div>
      </div>
    </section>

    <!-- ===== 출고내역 / 거래명세서 ===== -->
    <section id="panel-outboundList" class="panel">
      <div class="logi-head"><div><h2>출고내역 / 거래명세서</h2><div class="sub">출고 완료 내역 및 거래명세서</div></div>
        <div class="actions"><button class="btn-line">거래명세서 출력</button><button class="btn-line">엑셀</button></div></div>
      <div class="card">
        <table class="logi-tb">
          <thead><tr><th>출고일</th><th>발주처</th><th>상품</th><th>수량</th><th>출고위치</th><th>금액</th><th>상태</th></tr></thead>
          <tbody>
            <tr><td>2026-06-17</td><td>□□상사</td><td class="txt-l">샘플 품목 B</td><td>30</td><td class="loc">제2창고 B-01-05</td><td>225,000</td><td><span class="badge b-done">출고완료</span></td></tr>
          </tbody>
        </table>
      </div>
    </section>

    <!-- ===== 매출현황 ===== -->
    <section id="panel-sales" class="panel">
      <div class="logi-head"><div><h2>매출현황</h2><div class="sub">기간별 · 거래처별 매출 집계</div></div>
        <div class="actions"><button class="btn-line">엑셀</button></div></div>
      <div class="kpi-row">
        <div class="kpi"><div class="k-lbl">당월 매출</div><div class="k-val">12,450,000 <small>원</small></div></div>
        <div class="kpi"><div class="k-lbl">출고 건수</div><div class="k-val">38 <small>건</small></div></div>
        <div class="kpi"><div class="k-lbl">미수금</div><div class="k-val" style="color:#c0392b">1,200,000 <small>원</small></div></div>
        <div class="kpi"><div class="k-lbl">거래처</div><div class="k-val">12 <small>곳</small></div></div>
      </div>
      <div class="card">
        <table class="logi-tb">
          <thead><tr><th>거래처</th><th>출고건수</th><th>매출액</th><th>수금액</th><th>미수금</th></tr></thead>
          <tbody>
            <tr><td class="txt-l">OO마트</td><td>15</td><td>5,200,000</td><td>4,000,000</td><td>1,200,000</td></tr>
            <tr><td class="txt-l">△△유통</td><td>23</td><td>7,250,000</td><td>7,250,000</td><td>0</td></tr>
          </tbody>
        </table>
      </div>
    </section>

    <%-- 출금/미지급 · 수금/미수금 패널(panel-payment · panel-receive)은 2026-09-16 에 삭제 — 화면·컨트롤러·SQL 까지 걷어냈다(P2-g).
         월 마감 확정은 이제 거래처별 채권·채무(custBalance) 안의 [🔒 이 달 마감 확정]이 맡는다. --%>

    <!-- ===== 매입등록 (2026-07-25) — logiGo 는 #panel-<key>, logiFrame 은 #if-<key> 를 찾는다.
             메뉴만 추가하고 이 두 요소를 안 만들면 화면이 빈 채로 뜬다. ===== -->
    <section id="panel-purchase" class="panel" style="padding:0;">
      <iframe id="if-purchase" src="" title="매입등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <!-- ===== 지급등록 (2026-07-25) ===== -->
    <section id="panel-payreg" class="panel" style="padding:0;">
      <iframe id="if-payreg" src="" title="지급등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <!-- ===== 수금등록 (2026-07-25) ===== -->
    <section id="panel-rcvreg" class="panel" style="padding:0;">
      <iframe id="if-rcvreg" src="" title="수금등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <!-- ===== 판매등록 (2026-07-25) ===== -->
    <section id="panel-salesreg" class="panel" style="padding:0;">
      <iframe id="if-salesreg" src="" title="판매등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <!-- ===== 출고현황이력조회 (2026-07-25) ===== -->
    <section id="panel-shipouthist" class="panel" style="padding:0;">
      <iframe id="if-shipouthist" src="" title="납기현황이력조회" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <%-- ===== 택배출고관리 (2026-08-06) — 출고일자의 직송(ZONE='직송')을 택배 발송 엑셀로.
         ★메뉴(logiFrame('parcelout',…))만 넣고 이 패널을 빠뜨리면 눌러도 아무 일이 없다
           (if-<key> iframe 이 없어 src 를 넣을 곳이 없다). 새 iframe 화면은 메뉴+패널을 짝으로 넣을 것. --%>
    <%-- ===== 출고재고현황 (2026-09-03) — 년월×품목 출고량 + 현재고 (메뉴 logiFrame('stockOutMonth',…) 의 짝) ===== --%>
    <section id="panel-stockOutMonth" class="panel" style="padding:0;">
      <iframe id="if-stockOutMonth" src="" title="월별 출고현황" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 거래처별 매입가 비교 (2026-09-16) — 메뉴 logiFrame('vendorPriceCmp',…) 의 짝 --%>
    <section id="panel-vendorPriceCmp" class="panel" style="padding:0;">
      <iframe id="if-vendorPriceCmp" src="" title="거래처별 매입가 비교" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 비용 등록 (2026-09-16 P2-e) — 메뉴 logiFrame('expenseReg',…) 의 짝 --%>
    <%-- 원가 관리 (2026-09-21) — 메뉴 logiFrame('costMng',…) 의 짝 --%>
    <section id="panel-costMng" class="panel" style="padding:0;">
      <iframe id="if-costMng" src="" title="원가 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-expenseReg" class="panel" style="padding:0;">
      <iframe id="if-expenseReg" src="" title="비용 등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 창고 (2026-09-16 P3) — 메뉴 logiFrame('whStock'/'whMng',…) 의 짝 --%>
    <section id="panel-whStock" class="panel" style="padding:0;">
      <iframe id="if-whStock" src="" title="창고별 재고현황" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section><section id="panel-whIn" class="panel" style="padding:0;"><iframe id="if-whIn" src="" title="창고별 입고현황" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section><section id="panel-whMove" class="panel" style="padding:0;"><iframe id="if-whMove" src="" title="창고이동관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-whMng" class="panel" style="padding:0;">
      <iframe id="if-whMng" src="" title="창고 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 발주서 관리 (2026-09-03) — 메뉴 logiFrame('poReg',…) 의 짝 --%>
    <%-- DC 발주 등록 (2026-09-17) — 메뉴 logiFrame('dcPo',…) 의 짝 --%>
    <%-- 견적서 관리 (2026-09-17) — 메뉴 logiFrame('quoteMng',…) 의 짝 --%>
    <%-- 견적서 작성 (2026-09-17) — 메뉴 logiFrame('quoteEdit',…) 의 짝 --%>
    <section id="panel-quoteEdit" class="panel" style="padding:0;">
      <iframe id="if-quoteEdit" src="" title="견적서 작성" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 원가·마진 계산 (2026-09-17) — 메뉴 logiFrame('costCalc',…) 의 짝 --%>
    <section id="panel-costCalc" class="panel" style="padding:0;">
      <iframe id="if-costCalc" src="" title="원가·마진 계산" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 진행 현황 (2026-10-06) — 메뉴 logiFrame('pipeline',…) 의 짝. ★메뉴와 패널은 짝이다 — 하나만 넣으면 눌러도 아무 일이 없다 --%>
    <section id="panel-pipeline" class="panel" style="padding:0;">
      <iframe id="if-pipeline" src="" title="진행 현황" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <!-- ===== 종합실적 (2026-11-11) — 경영자관리 ▸ 종합 실적 (2026-11-20 옮김 · 처음엔 정보 현황) ===== -->
    <section id="panel-perfSummary" class="panel" style="padding:0;">
      <iframe id="if-perfSummary" src="" title="종합 실적" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-quoteMng" class="panel" style="padding:0;">
      <iframe id="if-quoteMng" src="" title="견적서 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section><section id="panel-boxInfo" class="panel" style="padding:0;"><iframe id="if-boxInfo" src="" title="박스 기본 정보" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 토더 발주 등록 (2026-09-21) — 메뉴 logiFrame('toderPo',…) 의 짝 --%>
    <%-- 매입 반품내역 (2026-11-18) — 메뉴 logiFrame('purchReturn',…) 의 짝 --%>
    <section id="panel-purchReturn" class="panel" style="padding:0;">
      <iframe id="if-purchReturn" src="" title="매입 반품내역" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 매출 반품내역 (2026-11-18) — 메뉴 logiFrame('salesReturn',…) 의 짝 --%>
    <section id="panel-salesReturn" class="panel" style="padding:0;">
      <iframe id="if-salesReturn" src="" title="매출 반품내역" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 거래처 매출장·마감 (2026-10-07) — 메뉴 logiFrame('salesLedger',…) 의 짝 --%>
    <section id="panel-salesLedger" class="panel" style="padding:0;">
      <iframe id="if-salesLedger" src="" title="거래처 매출장·마감" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 대상 발주 등록 (2026-10-02) — 메뉴 logiFrame('daesangPo',…) 의 짝 --%>
    <section id="panel-daesangPo" class="panel" style="padding:0;">
      <iframe id="if-daesangPo" src="" title="대상 발주 등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 동원홈푸드 등록 (2026-10-29) — 메뉴 logiFrame('dongwonPo',…) 의 짝 --%>
    <section id="panel-dongwonPo" class="panel" style="padding:0;">
      <iframe id="if-dongwonPo" src="" title="동원홈푸드 등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-toderPo" class="panel" style="padding:0;">
      <iframe id="if-toderPo" src="" title="토더 발주 등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-dcPo" class="panel" style="padding:0;">
      <iframe id="if-dcPo" src="" title="DC 발주 등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-poReg" class="panel" style="padding:0;">
      <iframe id="if-poReg" src="" title="발주서 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-parcelout" class="panel" style="padding:0;">
      <iframe id="if-parcelout" src="" title="택배납기관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-dayClose" class="panel" style="padding:0;">   <%-- 출고 일마감 (2026-12-14) --%>
      <iframe id="if-dayClose" src="" title="출고 일마감" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <%-- ===== 정산 그래프 (2026-08-02) — 정산서 금액을 일자별/월별로. JS=logi-oh.js sg* ===== --%>
    <%-- 좌우 11px = 매출 그래프 iframe 안(.sd-wrap/.sc-wrap)과 같은 안쪽 여백 —
         탭을 오갈 때 두 화면의 좌우 시작선이 같아야 한다(2026-08-02 요청, 2026-08-03 공통값 0.3cm 로) --%>
    <section id="panel-settleChart" class="panel" style="padding:14px 11px 16px">
      <div class="logi-head" style="margin-bottom:8px">
        <div><h2 style="margin:0">정산 그래프 <span class="badge b-done">정산서+직접판매</span>
          <span style="font-size:12px;font-weight:400;color:#9aa7b3;margin-left:6px">정산서 금액(매입금액) + 직접판매(전표) · 매입원가 · 마진 · 추정 미포함</span></h2></div>
      </div>
      <div class="card" style="padding-top:10px; padding-bottom:10px">
        <div class="form-row" style="margin-bottom:0; align-items:flex-end">
          <div class="fld" style="flex:0 0 auto"><label>보기</label>
            <div style="display:flex; gap:4px">
              <button type="button" class="btn-line" id="sgTabD" style="height:36px; padding:0 14px" onclick="sgTab('d')">일자별</button>
              <button type="button" class="btn-line" id="sgTabM" style="height:36px; padding:0 14px" onclick="sgTab('m')">월별</button>
            </div>
          </div>
          <div class="fld" style="flex:0 0 150px" id="sgFromWrap"><label>납품일자(시작)</label><input type="date" id="sgFrom"></div>
          <div class="fld" style="flex:0 0 150px" id="sgToWrap"><label>납품일자(종료)</label><input type="date" id="sgTo"></div>
          <%-- [조회]는 종료일자 옆(2026-08-02 요청). 탭마다 조건 묶음이 달라 일자별/월별 각자 버튼을 두고 같이 숨긴다 --%>
          <div class="fld" style="flex:0 0 auto; min-width:0" id="sgBtnDWrap"><label>&nbsp;</label><button class="btn-teal" style="padding:0 18px; height:36px" onclick="sgLoad()">조회</button></div>
          <%-- 기간 빠른 선택 — 매출 그래프(일자별)와 같은 구성(2026-08-02 요청). 다만 여기는 누르면 바로 조회한다. --%>
          <div class="fld" style="flex:0 0 auto; min-width:0" id="sgQuickWrap"><label>&nbsp;</label>
            <div style="display:flex; gap:4px">
              <button type="button" class="btn-line" style="height:36px; padding:0 11px" onclick="sgQuick(7)">최근 1주</button>
              <button type="button" class="btn-line" style="height:36px; padding:0 11px" onclick="sgQuick(14)">최근 2주</button>
              <button type="button" class="btn-line" style="height:36px; padding:0 11px" onclick="sgQuick(30)">최근 30일</button>
              <button type="button" class="btn-line" style="height:36px; padding:0 11px" onclick="sgMonth()">이번 달</button>
            </div>
          </div>
          <%-- 월별 탭 조건 — 매출 그래프(월별)와 같은 구성(2026-08-02 요청): 시작월~종료월 + 올해/최근6·12개월/전체 --%>
          <div class="fld" style="flex:0 0 140px; display:none" id="sgMFromWrap"><label>기간(시작월)</label><input type="month" id="sgMFrom"></div>
          <div class="fld" style="flex:0 0 140px; display:none" id="sgMToWrap"><label>기간(종료월)</label><input type="month" id="sgMTo"></div>
          <div class="fld" style="flex:0 0 auto; min-width:0; display:none" id="sgBtnMWrap"><label>&nbsp;</label><button class="btn-teal" style="padding:0 18px; height:36px" onclick="sgLoad()">조회</button></div>
          <div class="fld" style="flex:0 0 auto; min-width:0; display:none" id="sgMQuickWrap"><label>&nbsp;</label>
            <div style="display:flex; gap:4px">
              <button type="button" class="btn-line" style="height:36px; padding:0 11px" onclick="sgMYear()">올해</button>
              <button type="button" class="btn-line" style="height:36px; padding:0 11px" onclick="sgMQuick(6)">최근 6개월</button>
              <button type="button" class="btn-line" style="height:36px; padding:0 11px" onclick="sgMQuick(12)">최근 12개월</button>
              <button type="button" class="btn-line" style="height:36px; padding:0 11px" onclick="sgMQuick(0)">전체</button>
            </div>
          </div>
        </div>
      </div>
      <%-- KPI 카드 — 매출 그래프(일자별)의 카드 줄을 정산 용어로 맞춘 것(2026-08-02 요청). 값은 sgRender 가 채운다. --%>
      <style>
        /* 카드 10개를 **한 줄**에 (2026-08-02 요청) — wrap 을 끄고 카드가 폭을 나눠 갖는다.
             좁은 화면에서 넘치면 카드가 줄어들다가, 그래도 모자라면 이 줄만 좌우 스크롤(줄바꿈보다 낫다). */
        #sgKpi{ display:flex; gap:8px; flex-wrap:nowrap; overflow-x:auto; margin-bottom:10px; padding-bottom:2px; }
        #sgKpi .k{ flex:1 1 0; min-width:96px; border:1px solid var(--logi-border); border-radius:8px; padding:7px 10px; background:#fbfdfc; }
        #sgKpi .k span{ display:block; font-size:11.5px; color:#1f2a37; font-weight:700; white-space:nowrap; }
        #sgKpi .k b{ display:block; font-size:16px; color:#137a6c; margin-top:2px; white-space:nowrap; }
        #sgKpi .k b.warn{ color:#c0392b; }
        #sgKpi .k b.amber{ color:#a85700; }
        /* 하단 표 — 매출 그래프(일자별)처럼 안에서 스크롤 + 머리글 고정 (2026-08-02 요청) */
        #sgTbl table.logi-tb thead th, #sgDcTbl table.logi-tb thead th{ position:sticky; top:0; z-index:2; box-shadow:inset 0 -1px 0 var(--logi-border); }
        #sgTbl tr.sg-we td{ background:#fdf4ea; }                 /* 주말 줄 배경 */
        /* 정산 그래프 하단 표도 「거래처 매출장·마감」 그리드 모양 (2026-10-21 「매출·정산 그래프(하단 그리드)도」) — 머리줄 하늘·칸 테두리·합계 크림. 주말 줄 색은 그대로 */
        #sgTbl table.logi-tb, #sgDcTbl table.logi-tb{ font-size:12.5px; }
        #sgTbl table.logi-tb thead th, #sgDcTbl table.logi-tb thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
        #sgTbl table.logi-tb tbody td, #sgDcTbl table.logi-tb tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
        #sgTbl table.logi-tb tbody tr.close-total td, #sgDcTbl table.logi-tb tbody tr.close-total td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:700; }
        #sgTbl table.logi-tb tbody tr.close-total td *, #sgDcTbl table.logi-tb tbody tr.close-total td *{ color:#1f2a37 !important; }
      </style>
      <div class="card">
        <div id="sgKpi"></div>
        <span class="close-summary" id="sgSum">[조회]를 누르세요.</span>
      </div>
      <%-- 월별 탭 = 매출 그래프(월별)처럼 [출고장별 | 월별] 두 블록 나란히(2026-08-02 요청).
           일자별 탭에서는 출고장별 카드를 숨겨 본 카드가 전폭을 쓴다(sgTab 이 토글). --%>
      <div style="display:flex; gap:12px; flex-wrap:wrap; align-items:stretch">
        <div class="card" id="sgDcCard" style="flex:1 1 480px; min-width:420px; display:none">
          <div style="font-weight:800; font-size:13.5px; color:#1f2a37; margin-bottom:4px">📊 출고장별 매입원가·마진 <span style="font-weight:400; color:#9aa7b3">(합=매출) · 선택 기간 합계</span></div>
          <div style="position:relative; height:calc(34vh / var(--kz,1)); min-height:260px"><canvas id="sgDcCanvas"></canvas></div>
          <div id="sgDcTbl" style="margin-top:10px; max-height:calc(30vh / var(--kz,1)); overflow:auto"></div>
        </div>
        <div class="card" style="flex:1 1 480px; min-width:420px">
          <div id="sgMainTit" style="font-weight:800; font-size:13.5px; color:#1f2a37; margin-bottom:4px">🗓️ 일자별 매입원가·마진 <span style="font-weight:400; color:#9aa7b3">(합=매출)</span></div>
          <div style="position:relative; height:calc(34vh / var(--kz,1)); min-height:260px"><canvas id="sgCanvas"></canvas></div>
          <div id="sgTbl" style="margin-top:10px; max-height:calc(30vh / var(--kz,1)); overflow:auto"></div>
        </div>
      </div>
    </section>

    <%-- ===== 매출 그래프 — 일자별/월별 탭 통합 (2026-08-02, 종전 화면 2개는 그대로 iframe 재사용) ===== --%>
    <%-- 탭 버튼은 셸이 아니라 **각 화면의 조회줄 맨 앞**에 있다(2026-08-02, 정산 그래프와 같은 자리).
         셸은 iframe 갈아끼우기(scTabGo)만 맡는다 — 화면 안 버튼이 parent.scTabGo 를 부른다. --%>
    <section id="panel-salesChartTab" class="panel" style="padding:0;">
      <iframe id="if-saleschartday" src="" title="매출 그래프(일자별)" style="width:100%; height:calc(100vh - 70px); border:0; display:none;"></iframe>
      <iframe id="if-saleschart" src="" title="매출 그래프(월별)" style="width:100%; height:calc(100vh - 70px); border:0; display:none;"></iframe>
    </section>

    <!-- ===== 거래처별 받을금액·지급할금액 (2026-07-26) — logiFrame 은 #panel-<key> + #if-<key> 를 함께 찾는다 ===== -->
    <%-- ★2026-08-03: 이 패널만 위로 끌어올리던 margin-top:-14px 해제 — 화면 시작 위치를 전 화면 공통(36px)으로
           맞추기 위해서다(위 .panel 주석 참고). 대신 custBalance.jsp 의 .cb-wrap padding-top 을 14px 로 통일. --%>
    <section id="panel-profitVen" class="panel" style="padding:0;">
      <iframe id="if-profitVen" src="" title="거래처별 기간이익" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-profitVM" class="panel" style="padding:0;">
      <iframe id="if-profitVM" src="" title="거래처별 월별 이익" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-profitProd" class="panel" style="padding:0;">
      <iframe id="if-profitProd" src="" title="상품별 이익" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-profitPM" class="panel" style="padding:0;">
      <iframe id="if-profitPM" src="" title="상품별 월별 이익" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-profitVPM" class="panel" style="padding:0;">
      <iframe id="if-profitVPM" src="" title="거래처별 상품별 월별 이익" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-profitVP" class="panel" style="padding:0;">
      <iframe id="if-profitVP" src="" title="거래처별 상품별 이익" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-homeNotice" class="panel show" style="padding:0;">   <%-- 공지사항 (2026-12-09) — 첫 화면 --%>
      <iframe id="if-homeNotice" src="${pageContext.request.contextPath}/mangr/homeNotice.do" data-loaded="1" title="업무 알림판" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-settleGap" class="panel" style="padding:0;">   <%-- 정산서 누락 조회 (2026-11-24) --%>
      <iframe id="if-settleGap" src="" title="정산서 누락 조회" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-trxStat" class="panel" style="padding:0;">   <%-- 매입/판매 등록현황 (2026-11-24) --%>
      <iframe id="if-trxStat" src="" title="매입/판매 등록현황" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-custbal" class="panel" style="padding:0;">
      <iframe id="if-custbal" src="" title="거래처별 채권·채무 현황" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <!-- ===== 일계장 (2026-07-26) ===== -->
    <section id="panel-daybook" class="panel" style="padding:0;">
      <iframe id="if-daybook" src="" title="일계장" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 세금계산서 7화면 (2026-11-27) — 위 「세금계산서」 메뉴와 짝. 화면 파일은 둘(taxBillMake.jsp · taxBillList.jsp), 패널은 메뉴마다 --%>
    <section id="panel-taxMakeS" class="panel" style="padding:0;"><iframe id="if-taxMakeS" src="" title="매출 계산서 생성" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-taxCfmS" class="panel" style="padding:0;"><iframe id="if-taxCfmS" src="" title="매출 계산서 확정" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-taxIssueS" class="panel" style="padding:0;"><iframe id="if-taxIssueS" src="" title="전자세금계산서 발행" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-taxHistS" class="panel" style="padding:0;"><iframe id="if-taxHistS" src="" title="전자세금계산서 발행 내역" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-taxMakeP" class="panel" style="padding:0;"><iframe id="if-taxMakeP" src="" title="매입 계산서 생성" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-taxCfmP" class="panel" style="padding:0;"><iframe id="if-taxCfmP" src="" title="매입 계산서 확정" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-taxHistA" class="panel" style="padding:0;"><iframe id="if-taxHistA" src="" title="매출&매입 계산서 발행 조회" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>

    <!-- 시스템관리 — 자체완결 화면을 iframe으로 사이드메뉴 우측에 종속 -->
    <!-- 출고현황표(데시보드2) — 별도 JSP(logistics_demo1.jsp)를 /admin/logistics_demo1.do 로 iframe 로드 (사이드바 종속)
         iframe 높이를 main 상하패딩(44px)만 뺀 값으로 잡아 세로를 거의 꽉 채움 -->
    <section id="panel-shipstatus2" class="panel" style="padding:0;">   <%-- 2026-12-09 첫 화면을 공지사항으로 넘겨 show 를 뗐다 --%>
      <iframe id="if-shipstatus2" src="" title="출고현황표(데시보드2)" style="width:100%; height:calc(100vh - 44px); border:0; display:block;"></iframe>
      <%-- iframe 이 뜰 때까지의 흰 화면 대체 안내 (아래 스크립트에서 load 시 해제) --%>
      <div id="d2FrameLoading"><div class="box"><span class="sp"></span><span>납기출고현황표를 불러오는 중입니다…</span></div></div>
    </section>

    <%-- 직원 소통 (2026-09-22) — 메뉴 logiFrame('empNotice'|'empMsg',…) 의 짝 --%>
    <section id="panel-empNotice" class="panel" style="padding:0;">
      <iframe id="if-empNotice" src="" title="직원 공지사항" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 거래처 통합(수금 묶음) (2026-11-05) — 메뉴 logiFrame('custGrp',…) 의 짝 --%>
    <section id="panel-custGrp" class="panel" style="padding:0;">
      <iframe id="if-custGrp" src="" title="거래처 통합(수금 묶음)" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 직원 휴가 관리 (2026-10-21) — 메뉴 logiFrame('leaveMng',…) 의 짝 --%>
    <section id="panel-leaveMng" class="panel" style="padding:0;">
      <iframe id="if-leaveMng" src="" title="직원 휴가 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-empMsg" class="panel" style="padding:0;">
      <iframe id="if-empMsg" src="" title="직원 메신저" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-talkBoard" class="panel" style="padding:0;"><iframe id="if-talkBoard" src="" title="카톡 업무 대장" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-empWorkLog" class="panel" style="padding:0;">
      <iframe id="if-empWorkLog" src="" title="직원 업무일지" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <%-- 사진함 (2026-11-26) — 메뉴 logiFrame('photoBox',…) 의 짝 --%>
    <section id="panel-photoBox" class="panel" style="padding:0;">
      <iframe id="if-photoBox" src="" title="사진함" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-loginLog" class="panel" style="padding:0;"><iframe id="if-loginLog" src="" title="로그인 이력" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section><section id="panel-compcd" class="panel" style="padding:0;">
      <iframe id="if-compcd" src="" title="회사/사용자 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-compinfo" class="panel" style="padding:0;">
      <iframe id="if-compinfo" src="" title="회사 정보 수정" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-codecd" class="panel" style="padding:0;">
      <iframe id="if-codecd" src="" title="공통코드 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>
    <section id="panel-bizimst" class="panel" style="padding:0;">
      <iframe id="if-bizimst" src="" title="사업장 분류 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <section id="panel-prodmst" class="panel" style="padding:0;">
      <iframe id="if-prodmst" src="" title="상품(품목) 관리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <section id="panel-prodcd" class="panel" style="padding:0;">
      <iframe id="if-prodcd" src="" title="상품코드 등록" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section>

    <%-- 재고 일괄조정 (2026-08-19 신설) — logiFrame 이 여는 아이프레임.
         id 규칙 : if-<메뉴키>. 이게 없으면 메뉴만 켜지고 화면이 비어 보인다. --%>
    <section id="panel-ceoSched" class="panel" style="padding:0;"><iframe id="if-ceoSched" src="" title="대표자 일정" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-stockFlow" class="panel" style="padding:0;"><iframe id="if-stockFlow" src="" title="재고내용분석" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>
    <section id="panel-stockChk" class="panel" style="padding:0;"><iframe id="if-stockChk" src="" title="재고 변동 확인" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section><section id="panel-stockAdj" class="panel" style="padding:0;">
      <iframe id="if-stockAdj" src="" title="재고 일괄조정" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe>
    </section><section id="panel-subStockFix" class="panel" style="padding:0;"><iframe id="if-subStockFix" src="" title="서브코드 재고 정리" style="width:100%; height:calc(100vh - 70px); border:0; display:block;"></iframe></section>


  </main>
</div>

<!-- 직원 소통 우측 패널(도크) (2026-09-22) — 채우기·동작은 asset/js/emp-badge.js(empDock*). 접힌 탭(#empDockTab)은 도크가 닫혔을 때만 보인다(CSS) -->
<div id="empDock">
  <div class="ed-hd">💼 직원 소통<span class="x" onclick="empDockOpen(false)" title="접기">✕</span></div>
  <div class="ed-body">
    <div class="ed-sec">
      <div class="ed-tit">📢 공지 <span class="n" id="empDockNoticeN" style="display:none"></span><span class="more" onclick="empDockGo('empNotice')">전체 보기 →</span></div>
      <div id="empDockNotice"><div class="ed-empty">읽는 중…</div></div>
    </div>
    <div class="ed-sec">
      <div class="ed-tit">💬 메신저 <span class="n" id="empDockMsgN" style="display:none"></span><span class="more" onclick="empDockGo('empMsg')">전체 보기 →</span></div>
      <div id="empDockRooms"><div class="ed-empty">읽는 중…</div></div>
    </div>
  </div>
  <div class="ed-ft"><button onclick="empDockGo('empMsg','new')">✚ 새 대화</button><button onclick="empDockRefresh()">⟳ 새로고침</button></div>
</div>
<div id="empDockTab" onclick="empDockOpen(true)" title="직원 소통 패널 펼치기">
  <span class="b">📢<span class="n" id="empDockTabN1"></span></span>
  <span class="b">💬<span class="n" id="empDockTabN2"></span></span>
  <span class="lbl">직원소통</span>
</div>

<%-- 직원 공지 흐름 띠(#empTickerBar)·접힌 알약(#empTickerPill) — 2026-12-09 사용자 「하단 공지도 제거」로 뺐다. 공지는 「공지사항」 화면 · 우측 직원 소통 패널.
     emp-badge.js 는 띠가 없으면 그리지 않고, 공지 목록은 우측 패널을 위해 종전대로 읽는다. 위 #empTickerBar CSS 는 남아 있지만 쓰는 요소가 없다(되살리면 이 두 줄만 되넣는다) --%>

<!-- 출고장 변경 알림 — 화면 하단 독립 고정 바 (데시보드2 iframe이 postMessage로 요약을 올림) -->
<div id="konetAsqBar">
  <div class="ka-lbl">🔔 알림</div>
  <div class="ka-view"><div class="ka-track" id="konetAsqTrack"></div></div>
  <select class="ka-refresh" id="konetAsqRefresh" onchange="konetAsqSetRefresh(this.value)" title="자동 새로고침 주기">
    <option value="0">수동</option>
    <option value="30">30초</option>
    <option value="60">1분</option>
    <option value="120">2분</option>
    <option value="180">3분</option>
    <option value="300">5분</option>
  </select>
  <button class="ka-refresh-btn" onclick="konetAsqDoRefresh()" title="지금 새로고침">⟳</button>
  <button class="ka-toggle" id="konetAsqToggle" onclick="konetAsqToggle()" title="알림 멈춤/재생">끄기</button>
</div>
<script type="text/javascript">
  /* ── 대시보드(출고현황표) iframe 로딩 안내 해제 ──
     src 는 ssInit()/logiFrame() 이 나중에 넣는다. src 가 빈 상태(about:blank)로 뜨는 최초 load 는 무시.
     load 가 끝내 오지 않는 경우 대비 15초 후 강제 해제 */
  (function(){
    var f=document.getElementById('if-shipstatus2'), o=document.getElementById('d2FrameLoading');
    if(!f || !o) return;
    var hide=function(){ o.classList.add('off'); };
    f.addEventListener('load', function(){ var s=f.getAttribute('src')||''; if(s && s!=='about:blank') hide(); });
    setTimeout(hide, 15000);
  })();

  // ── 하단 알림 바 — 대시보드1(자체 데이터)·대시보드2(iframe) 요약을 활성 화면에 맞춰 표시 ──
  window._konetAsqDash1=null;   // {hide, html} — 대시보드1이 직접 생성
  window._konetAsqDash2=null;   // {hide, html} — 대시보드2 iframe postMessage
  function konetAsqRender(){
    var bar=document.getElementById('konetAsqBar'), track=document.getElementById('konetAsqTrack');
    if(!bar||!track) return;
    var onD2=!!document.querySelector('#panel-shipstatus2.show');
    var onD1=!!document.querySelector('#panel-shipstatus.show');
    var d1=window._konetAsqDash1, d2=window._konetAsqDash2;
    function _kaOk(x){ return x && !x.hide && x.html; }   // 실제 표시할 내용이 있는(숨김 아님) 요약
    // 현재 화면 요약을 우선 쓰되, 없거나 숨김이면 반드시 상대 화면(대시보드1↔2) 요약으로 폴백.
    //  → 한쪽이 hide:true(예: 대시보드2를 그룹뷰로 봤다 온 경우)여도 다른 쪽 요약으로 바를 유지.
    var src = onD2 ? (_kaOk(d2) ? d2 : (_kaOk(d1) ? d1 : null))
                   : (onD1 ? (_kaOk(d1) ? d1 : (_kaOk(d2) ? d2 : null)) : null);
    if(!src){ bar.style.display='none'; track.innerHTML=''; document.body.classList.remove('konet-asqbar-on'); bar.classList.remove('clickable'); return; }
    track.innerHTML=src.html||'';
    bar.style.display='flex'; document.body.classList.add('konet-asqbar-on');
    var dur=Math.max(35, Math.round(track.scrollWidth/45));   // 천천히 흐르게(초당 ~45px, 최소 35s)
    track.style.animationDuration=dur+'s';
    track.style.animationPlayState = window._konetAsqOff ? 'paused' : 'running';
    track.style.opacity = window._konetAsqOff ? '0.35' : '1';
    bar.classList.add('clickable');   // 대시보드1/2 모두 클릭 가능(대시보드1은 클릭 시 대시보드2로 전환 후 이동)
  }
  // 대시보드1(같은 문서)이 자체 요약을 넘김
  window.konetAsqSetDash1=function(payload){ window._konetAsqDash1=payload||{hide:true}; konetAsqRender(); };
  // 대시보드2 iframe 요약 수신
  window.addEventListener('message', function(e){
    var d=e.data; if(!d || d.type!=='konetAsq') return;
    window._konetAsqDash2=d; konetAsqRender();
  });
  // 멈춤/재생(위너넷 끄기와 동일 — 정지+흐림, 라벨 토글)
  function konetAsqToggle(){
    var track=document.getElementById('konetAsqTrack'), btn=document.getElementById('konetAsqToggle');
    if(!track) return;
    window._konetAsqOff = !window._konetAsqOff;
    track.style.animationPlayState = window._konetAsqOff ? 'paused' : 'running';
    track.style.opacity = window._konetAsqOff ? '0.35' : '1';
    if(btn) btn.textContent = window._konetAsqOff ? '켜기' : '끄기';
  }
  // 알림 항목 클릭 → 데시보드2 iframe에 해당 출고장 이동 요청 (대시보드2 활성일 때만)
  (function(){
    var bar=document.getElementById('konetAsqBar');
    if(!bar) return;
    bar.addEventListener('click', function(e){
      var it=e.target.closest ? e.target.closest('.tk-item[data-zone]') : null;
      if(!it) return;
      var zone=it.getAttribute('data-zone');
      var d2=document.getElementById('panel-shipstatus2');
      var onD2=!!(d2 && d2.classList.contains('show'));
      if(!onD2){   // 대시보드1 등에서 클릭 → 대시보드2 메뉴로 전환
        var menu=document.querySelector('.logi-side a.mi[data-key="shipstatus2"]');
        if(menu) menu.click();
      }
      var send=function(){ var f=document.getElementById('if-shipstatus2'); if(f && f.contentWindow) f.contentWindow.postMessage({type:'konetAsqGoto', zone:zone}, '*'); };
      if(onD2) send(); else setTimeout(send, 300);   // 전환 후 iframe 반영 여유
    });
  })();
  // 알림 데이터 준비 — 대시보드2 iframe을 백그라운드로 미리 로드(숨김 상태로 변경요약만 수집 → 대시보드1에서도 바 노출)
  (function(){
    var f=document.getElementById('if-shipstatus2');
    if(f){ var _c=f.getAttribute('src')||''; if(!_c || _c==='about:blank'){ f.src='${pageContext.request.contextPath}/admin/logistics_demo1.do'; } f.setAttribute('data-loaded','1'); }
  })();

  // ── 자동 새로고침 주기 설정(수동/1·5·10·30분) — 대시보드2 iframe에 재조회 요청 ──
  window._konetAsqTimer=null;
  function konetAsqDoRefresh(){   // 지금 새로고침 — 대시보드1(자체)·대시보드2(iframe) 모두 재조회
    if(typeof ssLoadAsqBar==='function') ssLoadAsqBar();                                       // 대시보드1
    var f=document.getElementById('if-shipstatus2');
    if(f && f.contentWindow) f.contentWindow.postMessage({type:'konetAsqRefresh'}, '*');       // 대시보드2
  }
  function konetAsqSetRefresh(sec){   // 값 = 초 단위(0=수동)
    sec=parseInt(sec,10)||0;
    try{ localStorage.setItem('konet_asq_refresh_sec', String(sec)); }catch(e){}
    if(window._konetAsqTimer){ clearInterval(window._konetAsqTimer); window._konetAsqTimer=null; }
    if(sec>0){ window._konetAsqTimer=setInterval(konetAsqDoRefresh, sec*1000); }
  }
  (function(){   // 저장된 주기 복원 + select 반영
    var sec=0; try{ sec=parseInt(localStorage.getItem('konet_asq_refresh_sec')||'0',10)||0; }catch(e){}
    var sel=document.getElementById('konetAsqRefresh'); if(sel) sel.value=String(sec);
    konetAsqSetRefresh(sec);
  })();
  
</script>
</body>
</html>
