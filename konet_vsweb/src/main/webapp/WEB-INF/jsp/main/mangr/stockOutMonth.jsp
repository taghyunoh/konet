<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>월별 출고현황</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창(_alertBox) — 브라우저 alert 대신 (2026-09-03 요청) --%>
<script src="${pageContext.request.contextPath}/asset/js/stock-chk-act.js?v=20261126b"></script>   <%-- [재고 미적용]/[재고 적용] 단추 — 품목별재고현황과 같이 쓰는 공용 (2026-11-26) --%>
<%-- 기간 = 납기현황표와 같은 우리 달력(ui-datenav.js) — 시작·종료가 달력 두 개로 한 번에 뜬다. 2026-09-03 「이런 형태로」 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<script src="${pageContext.request.contextPath}/asset/js/prod-photo-view.js?v=20261224b"></script>   <%-- 상품 사진 보기 — 품목 머리글 상품 정보 창에 (2026-12-24) --%>
<script src="${pageContext.request.contextPath}/asset/js/som-vendor.js?v=20261204"></script>   <%-- 🏭 매입처별 보기 — 겹 화면 (2026-12-03) --%>
<script src="${pageContext.request.contextPath}/asset/js/ui-gridgrip.js?v=20260910b"></script>   <%-- 표 높이 막대 — 판매·매입등록과 같은 공용 (2026-10-26) --%>
<!--
  월별 출고현황 (2026-09-03 신설, 처음 이름 「출고재고현황」→ 같은 날 「월별 출고현황」으로 바꿈) — 재고 관리 > 품목별재고현황 밑 메뉴. 사이드바 iframe(logiFrame) 화면.
  · 행 = 년월(최근월부터 내림차순) · 열 = 사업장 ▸ 품목 (납기현황표 가로표와 같은 2단 머리) · 값 = 그 달 출고량 · 맨 위 줄 = 품목 현재고
  · 원천 규칙(사용자 확정 2026-09-03) = <납기일자> 기준으로 그 날 정산서가 있으면 정산서, 없으면 발주현황표(라벨수량). 원장(품목별재고현황)과 같은 규칙.
    정산서엔 사업장이 없어 같은 발주라인의 사업장에 발주수량 비율로 «정수로» 나눈다(SQL selectStockOutByMonth — 2026-11-24, 나머지는 소수 몫이 큰 사업장부터 1개씩). 현재고 줄은 원장(TBL_STOCK_MST).
  · ★[2026-10-26] 원장이 세는 출고를 전부 센다 — 정산서 · 발주현황표(정산서 없는 날, DC 발주 포함) · 토더·대상 발주(정산서 날에도 늘) · 판매전표(판매일자 · 판매 줄 · 거래처가 사업장 자리, 이름 뒤 「(판매전표)」).
  · 사업장 이름 = 거래처관리 매칭명(MATCH_NM)이 있으면 그것, 없으면 원래 사업장명 (납기현황표 가로표와 같은 규칙, SQL에서 묶음)
  · 열 차례 = 출고 많은 사업장이 왼쪽, 사업장 안에서도 많이 나간 품목이 왼쪽. 출고장은 넣지 않는다(요청).
  · 현재고는 품목 잔량이라 사업장과 무관 — 같은 품목이 여러 사업장에 있으면 같은 값이 되풀이되고, 합계는 품목 하나당 한 번만 더한다.
-->
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 16px; }
  h2{ margin:0 0 4px; font-size:20px; }
  .sub{ color:#6b7a89; margin-bottom:12px; font-size:12.5px; }
  /* 탭 · 도움말 (2026-12-04) — .wrap.vtab = 매입처별조회 탭 : 조건 줄에서 mo 를 숨기고 vo 를 보이며, 표 · 알림 · 아래 내역(.wrap 의 나머지 자식)을 통째로 감춘다 */
  .tabs{ display:flex; align-items:flex-end; gap:4px; margin:6px 0 12px; border-bottom:2px solid var(--teal); }
  .tabs .tab{ height:36px; padding:0 18px; border:1px solid var(--bd); border-bottom:0; border-radius:9px 9px 0 0; background:#eef1f4; color:#566575; font-size:14px; font-weight:700; cursor:pointer; }
  .tabs .tab:hover{ background:#e3f1ee; color:#0e6657; }
  .tabs .tab.on{ background:var(--teal); border-color:var(--teal); color:#fff; }
  .tabs .sp{ flex:1 1 auto; }
  .tabs .hp{ height:30px; margin-bottom:5px; padding:0 12px; }
  .wrap.vtab .bar > .mo{ display:none !important; }
  .wrap:not(.vtab) .bar > .vo{ display:none !important; }
  .wrap.vtab > :not(h2):not(.tabs):not(.bar):not(#sovLay):not(.rb):not(.hlp){ display:none !important; }
  #sovLay{ display:none; }
  .hlp{ display:none; position:fixed; left:0; top:0; right:0; bottom:0; z-index:950; background:rgba(20,30,40,.38); align-items:flex-start; justify-content:center; padding:40px 16px; overflow:auto; }
  .hlp.on{ display:flex; }
  .hlp .hb{ width:min(760px, 96vw); background:#fff; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.25); overflow:hidden; }
  .hlp .ht{ display:flex; align-items:center; justify-content:space-between; padding:12px 16px; background:#eef6f4; border-bottom:1px solid #cfe0da; font-size:16px; font-weight:700; }
  .hlp .ht button{ height:30px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 12px; cursor:pointer; font-weight:700; color:#37475a; }
  .hlp .hc{ padding:6px 20px 18px; font-size:13.5px; line-height:1.7; color:#2a3745; max-height:calc(100vh - 170px); overflow:auto; }
  .hlp .hc h4{ margin:14px 0 4px; font-size:14px; color:#0e6657; }
  .hlp .hc ul{ margin:0; padding-left:20px; } .hlp .hc li{ margin:3px 0; } .hlp .hc b{ color:#10161d; }
  .sub b{ color:var(--teal); }
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; margin-bottom:12px; }
  .bar input[type=date], .bar input[type=text]{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 14px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; }
  .btn:hover{ border-color:var(--teal); }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .cnt{ margin-left:10px; color:#37475a; font-size:13.5px; font-weight:700; background:#eef4f2; border:1px solid #cfe0da; border-radius:14px; padding:5px 13px; white-space:nowrap; }
  .cnt b{ color:var(--teal); font-weight:800; }
  /* 재집계는 툴바 맨 오른쪽 (2026-09-03 「재집계 위치 이동」) — 조회·거르기·엑셀과 떨어뜨려 실수로 누르지 않게 */
  .bar .rb-btn{ margin-left:auto; border-color:#cfe0da; color:#137a6c; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; overflow:auto; }
  /* 가로표(납기현황표)와 같은 감각 — 첫 두 칸·머리 2줄 고정, 값 없는 칸 회색, 사업장 경계는 굵은 세로선 */
  /* ★table-layout:fixed (2026-09-04 속도) — 자동 레이아웃은 2,415열×3만 셀의 내용 폭을 여러 번 재서
       레이아웃만 884ms 걸렸다. 열 폭을 colgroup 으로 못 박으면 한 번에 계산한다(품목 열은 112px 균일). */
  table.mx{ border-collapse:separate; border-spacing:0; font-size:14px; --h1:40px; table-layout:fixed; }
  table.mx th, table.mx td{ border:1px solid var(--bd); padding:6px 9px; white-space:nowrap; text-align:center; background:#fff; }
  table.mx .gs{ border-left:2px solid #9fb6cc; }
  table.mx .cn{ position:sticky; left:0; z-index:2; text-align:left; font-weight:700; width:150px; min-width:150px; max-width:150px; background:#fff; }
  table.mx td.cn small.src{ display:block; font-size:11px; font-weight:400; color:#6b7a89; line-height:1.2; }
  table.mx .rt{ position:sticky; left:150px; z-index:2; width:90px; min-width:90px; max-width:90px; background:#fff2cc; font-weight:800; }
  /* ★머리 고정은 <thead 한 덩어리>로 (2026-09-04 속도) — 종전 `thead th{position:sticky}` 는 머리 칸 2,415개가 저마다 sticky 라
       브라우저가 칸마다 합성 레이어를 만들어(스크롤 상자 안 sticky 는 레이어로 승격) 그리기·스크롤·화면 전환이 통째로 무거웠다.
       thead 하나를 sticky 로 두면 두 줄이 함께 붙고 레이어는 1개다. 2단 머리의 top(--h1) 계산도 필요 없다. */
  table.mx thead{ position:sticky; top:0; z-index:3; }
  table.mx thead th{ background:#dfeaf5; color:#1f2a37; font-size:14px; }
  table.mx thead th.cn, table.mx thead th.rt{ z-index:4; }
  /* 1단 = 사업장(매칭명) · 2단 = 품목. 2단은 1단 높이(--h1, 그릴 때 잰다)만큼 내려 붙인다 */
  table.mx thead th.gh{ background:#cfe0f3; font-size:14px; font-weight:800; color:#123c63; white-space:nowrap; line-height:1.3; min-width:96px; text-align:left; overflow:clip; }
  /* 사업장 이름은 칸 안에서 sticky — 40품목짜리 사업장은 칸이 수천 px 라 가운데 두면 이름이 화면 밖에 간다. 고정칸(150+90) 바로 뒤에 붙인다
     ★[2026-09-13 「겹쳐나옴」] 1~2품목 사업장은 칸이 좁아 긴 이름이 옆 칸 위로 넘쳤다 → 칸 폭에서 끊고 「…」(전체 이름은 th 의 title 툴팁).
     ⚠th 에 overflow:hidden 을 쓰면 th 가 스크롤 상자가 되어 이름 sticky 가 풀린다 — 그래서 th 는 clip, 끊기는 .gl 이 한다. */
  table.mx thead th.gh .gl{ position:sticky; left:250px; display:inline-block; max-width:100%; overflow:hidden; text-overflow:ellipsis; vertical-align:top; }
  table.mx thead th.gh small{ display:block; font-size:11.5px; font-weight:600; color:#4c6a8a; overflow:hidden; text-overflow:ellipsis; }
  /* ★[2026-09-13 「헤더 확장 가능하게」] [↕ 머리글 펼치기] = #card.hx — 사업장 이름을 칸 안에서 여러 줄로 다 보인다(「…」로 안 끊음).
       표를 다시 그리지 않고 #card 의 class 만 바꾼다(표는 #card 안에서 innerHTML 로 갈아 끼워지므로 class 는 그대로 남는다). 기억 = localStorage konetSomHx */
  #card.hx table.mx thead th.gh{ white-space:normal; vertical-align:top; }
  #card.hx table.mx thead th.gh .gl, #card.hx table.mx thead th.gh small{ white-space:normal; overflow:visible; text-overflow:clip; word-break:keep-all; overflow-wrap:anywhere; }
  table.mx thead th.it{ background:#eef4fa; white-space:normal; min-width:96px; max-width:128px; line-height:1.35; font-size:12px; font-weight:600; padding:6px 6px; word-break:break-all; }   /* 2026-09-03 「품목명 조금 좁게」 118→96px */
  table.mx thead th.it .cd{ display:block; font-weight:800; color:#1f2a37; }
  table.mx thead th.it .nm{ color:#5a6b7a; font-weight:400; }
  table.mx td.none{ background:#f1f3f5; }
  table.mx th.sp, table.mx td.sp{ background:#f1f3f5; border-left:0; border-right:0; padding:0; }   /* 가상화 빈 칸(안 그린 열들의 자리) */
  table.mx td.n{ font-weight:700; }
  /* ■ 품목 합계 묶음 (2026-11-16) — 사업장과 상관없이 품목마다 기간 출고를 모은 맨 앞 열들 */
  table.mx th.al{ background:#e3f2ee !important; color:#0f6b5e !important; }
  table.mx td.al{ background:#f2f9f7; }
  table.mx td.al.n{ color:#0f6b5e; }
  table.mx tr.stk td{ background:#fff4e6; font-weight:800; color:#137a6c; }
  table.mx tr.stk td.cn, table.mx tr.stk td.rt{ background:#fde9cc; }
  table.mx tr.stk td.neg{ color:#c0392b; }
  /* 본사 재고 줄 (2026-12-17 「본재고 보이게 좁혀서 효율적으로」) — 현재고 바로 밑 얇은 한 줄. 높이 30→20 · 글자 11.5 · 옅은 파랑 */
  table.mx tbody tr.stkhq td{ height:25px; padding-top:1px; padding-bottom:1px; font-size:13px; font-weight:700; background:#f3f8fe; color:#1b4f86; }   /* 「조금 크게」(2026-12-17) 20px·11.5 → 25px·13 */
  table.mx tr.stkhq td.cn, table.mx tr.stkhq td.rt{ background:#e3eefb; } table.mx tr.stkhq td.cn{ padding-left:14px; } table.mx tr.stkhq td.neg{ color:#c0392b; } table.mx tr.stkhq td.z{ color:#a9b7c6; font-weight:400; }
  table.mx tr.sum td{ background:#e2efda; font-weight:800; color:#375623; }
  table.mx tr.sum td.cn, table.mx tr.sum td.rt{ background:#d5e8c6; }
  table.mx tbody td{ height:30px; }
  .empty{ padding:30px; text-align:center; color:#9aa7b3; }
  /* 재집계 진행 창 — 서버(RebuildProgress)가 알려주는 실제 진행률. 총량을 모르는 단계는 흐르는 바(qprog) */
  .rb{ position:fixed; inset:0; background:rgba(15,23,32,.35); z-index:9998; display:none; align-items:center; justify-content:center; }
  .rb.on{ display:flex; }
  .rb .bx{ background:#fff; width:min(440px,92vw); border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); padding:18px 22px 16px; }
  .rb .tt{ font-weight:800; font-size:15px; color:#137a6c; margin-bottom:12px; }
  .rb .bar{ height:10px; background:#e8efed; border-radius:6px; overflow:hidden; }
  .rb .bar > i{ display:block; height:100%; width:0; background:linear-gradient(90deg,#0f6b5f,#3fbfae); border-radius:6px; transition:width .3s; }
  .rb .bar.ind > i{ width:34%; animation:qslide 1.05s infinite ease-in-out; }
  .rb .lb{ margin-top:10px; font-size:13px; color:#5a6b7a; min-height:18px; }
  /* 조회 진행바 — 물류관리 다른 화면(마감·매출내역·재고현황)의 .qprog 와 같은 것 (2026-09-03 「불러오는 중을 진행바로」).
     진행률을 알 수 없는 조회라 좌우로 흐르는 무한 바 + 한 줄 안내 */
  .qprog{ height:3px; background:#e8efed; border-radius:2px; overflow:hidden; margin:2px 0 8px; }
  .qprog > i{ display:block; height:100%; width:34%; border-radius:2px; background:linear-gradient(90deg,#0f6b5f,#3fbfae); animation:qslide 1.05s infinite ease-in-out; }
  @keyframes qslide{ 0%{ margin-left:-34%; } 100%{ margin-left:100%; } }
  /* 진행률 바 (2026-11-26 사용자 「속도 확인 · 진행바」) — 지난 조회에 걸린 시간으로 어림한 %를 채운다(응답 전 90%까지 · 그리기 95% · 끝 100%) */
  .qprog.det{ height:8px; border-radius:5px; }
  .qprog.det > i{ width:0; animation:none; margin-left:0; border-radius:5px; transition:width .25s linear; }
  .qpct{ font-weight:800; color:#0f6b5f; margin-left:6px; }
  /* 기간을 바꿨는데 아직 조회 안 함 — [조회] 단추가 숨 쉬듯 깜박인다 */
  #somBtn.due{ animation:somDue 1.1s infinite ease-in-out; box-shadow:0 0 0 0 rgba(15,107,95,.55); }
  @keyframes somDue{ 0%{ box-shadow:0 0 0 0 rgba(15,107,95,.55); } 70%{ box-shadow:0 0 0 8px rgba(15,107,95,0); } 100%{ box-shadow:0 0 0 0 rgba(15,107,95,0); } }
  .due-msg{ color:#b5590f; font-weight:800; }
  /* 조회 중 진행 상자 — 표 위에 겹쳐 가운데(somOv) */
  .som-ov{ position:fixed; z-index:60; display:flex; align-items:center; justify-content:center; background:rgba(244,247,249,.35); }
  .som-ov[hidden]{ display:none; }
  .som-ov .bx{ width:490px; max-width:92%; background:#fff; border:1px solid #c9d8d4; border-radius:12px; box-shadow:0 10px 30px rgba(15,60,55,.18); padding:16px 18px 10px; }
  .som-ov .tt{ font-weight:800; color:#0f6b5f; font-size:14px; margin-bottom:8px; }
  .som-ov .qwrap{ padding:0; }
  .som-ov .qmsg{ white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }   /* 안내 글은 한 줄로 (2026-12-04 사용자 「두 줄 한 줄로」) — 상자를 420 → 490 으로 넓혔다(540 은 오른쪽이 남아 「우측 조금만 축소」) */
  .qmsg{ padding:10px 2px 4px; color:#5a6b7a; font-size:12.5px; }
  .qwrap{ padding:14px 16px 10px; }
  /* 셀을 누르면 하단에 그 (년월·사업장·품목)의 출고내역·입고내역 (2026-09-03 요청) */
  table.mx td[data-cd]{ cursor:pointer; }
  table.mx td[data-cd]:hover{ outline:2px solid #137a6c; outline-offset:-2px; }
  table.mx td.pick{ outline:2px solid #e0871a; outline-offset:-2px; background:#fff7e6 !important; }
  .dtl{ margin-top:12px; background:#fff; border:1px solid var(--bd); border-radius:10px; display:none; }
  .dtl .dh{ display:flex; align-items:center; gap:10px; padding:9px 12px; border-bottom:1px solid var(--bd); background:#f4f8f7; font-size:14px; flex-wrap:wrap; }
  .dtl .dh b{ color:var(--teal); }
  .dtl .dh .x{ margin-left:auto; cursor:pointer; border:1px solid var(--bd); background:#fff; border-radius:6px; padding:3px 9px; font-size:12.5px; }
  .dtl .cols{ display:flex; gap:0; }
  .dtl .col{ flex:1 1 50%; min-width:0; border-right:1px solid var(--bd); }
  .dtl .col:last-child{ border-right:0; }
  /* 출고내역 | 입고내역 사이 좌우 조절 막대 (2026-11-24 사용자 「좌우 조정가능하게」) — 끌면 왼쪽 폭이 바뀌고 브라우저에 기억 · 두 번 누르면 반반 */
  .dtl .vsp{ flex:0 0 8px; cursor:col-resize; background:#eef2f5; border-left:1px solid var(--bd); border-right:1px solid var(--bd); position:relative; user-select:none; }
  .dtl .vsp:hover, .dtl .vsp.on{ background:#cfe6e1; }
  .dtl .vsp::after{ content:''; position:absolute; left:2px; top:50%; width:2px; height:34px; margin-top:-17px; border-radius:2px; background:#9fb3c2; }
  .dtl .cols.dragging{ user-select:none; cursor:col-resize; }
  .dtl .col.lft{ border-right:0; }
  .dtl .ct{ padding:7px 12px; font-weight:800; font-size:13.5px; background:#fafcfb; border-bottom:1px solid var(--bd); }
  .dtl .ct span{ font-weight:600; color:#6b7a89; margin-left:6px; }
  .dtl .tb{ max-height:40vh; overflow:auto; }
  .dtl table{ border-collapse:collapse; width:100%; font-size:13px; }
  .dtl th, .dtl td{ border-bottom:1px solid #eef1f4; padding:5px 9px; white-space:nowrap; text-align:center; }
  .dtl th{ position:sticky; top:0; background:#eef4fa; font-weight:700; z-index:2; }
  /* ★출고내역 표(table.fx) — 옆으로 밀 때 납기일자·사업장 두 칸은 왼쪽에 고정 (2026-11-22 사용자 그림 「우측스크롤시 사업장까지 고정이고 스크롤되게」).
       둘째 칸의 left = 첫 칸 폭(--c1w — 그린 뒤 재서 넣는다, somDetailRender). 고정 칸은 배경을 칠해야 밑으로 지나가는 칸이 안 비친다.
       collapse 표의 테두리는 고정 칸을 안 따라오므로 밑줄·오른쪽 경계는 box-shadow 로 그린다. 머리글 두 칸은 위·왼쪽 둘 다 고정이라 z-index 가 가장 높다.
       사업장 이름이 아주 길면 280px 에서 …(전체 이름은 말풍선) — 고정 칸이 화면 절반을 먹지 않게 */
  .dtl table.fx th:nth-child(-n+2), .dtl table.fx td:nth-child(-n+2){ position:sticky; left:0; }
  .dtl table.fx th:nth-child(2), .dtl table.fx td:nth-child(2){ left:var(--c1w, 94px); max-width:280px; overflow:hidden; text-overflow:ellipsis; }
  .dtl table.fx td:nth-child(-n+2){ background:#fff; z-index:1; box-shadow:inset 0 -1px 0 #eef1f4; }
  .dtl table.fx td:nth-child(2){ box-shadow:inset 0 -1px 0 #eef1f4, inset -2px 0 0 #d5dee6; }
  .dtl table.fx th:nth-child(-n+2){ z-index:3; }
  .dtl table.fx th:nth-child(2){ box-shadow:inset -2px 0 0 #c3d0db; }
  .dtl td.l{ text-align:left; } .dtl td.r{ text-align:right; font-weight:700; }
  .dtl tr.dcr td{ background:#f4f1fd; } .dcb{ display:inline-block; padding:0 6px; border-radius:9px; background:#e4dcfb; color:#4b2f9a; border:1px solid #c9bbf3; font-size:10.5px; font-weight:700; white-space:nowrap; vertical-align:1px; }   /* 합쳐 보인 DC 입고 줄 (2026-12-03) */
  .dtl td.src-s{ color:#1f6fb3; } .dtl td.src-o{ color:#6b7a89; } .dtl td.src-t{ color:#8a4c0d; font-weight:600; } .dtl td.src-d{ color:#6b3fa0; font-weight:600; }
  /* 출고코드(거래처 매칭코드) — 품목별재고현황의 ↳ 줄과 같은 주황 */
  .dtl td .xc{ color:#c8741a; font-weight:700; } .dtl td .xn{ color:#a06a2c; font-size:12px; }
  .dtl .none{ padding:18px; text-align:center; color:#9aa7b3; }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「월별 출고현황도」 — 품목별재고현황·매출내역·마감 표와 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 합계 줄 크림(#fcf8e3). 사업장 묶음 머리(gh)·품목 머리(it)·현재고 줄(stk)·고정칸 동작은 그대로 */
  table.mx th, table.mx td{ border:1px solid #c9d3dc; }
  table.mx thead th{ background:#d9edf7; border:1px solid #9fb6c3; }
  table.mx thead th.cn, table.mx thead th.rt{ background:#d9edf7; }
  table.mx tr.sum td{ background:#fcf8e3; color:#1f2a37; font-weight:800; }
  table.mx tr.sum td.cn, table.mx tr.sum td.rt{ background:#fcf8e3; }
  /* 품목 머리글 클릭 → 상품 정보 창 (2026-11-05) */
  table.mx th.it[data-pcd]{ cursor:pointer; } table.mx th.it[data-pcd]:hover .cd{ text-decoration:underline; }
  #somProdPop{ position:fixed; z-index:9000; width:400px; background:#fff; border:1px solid #9fc9c0; border-radius:8px; box-shadow:0 12px 32px rgba(15,23,32,.28); font-size:13px; color:#1f2a37; display:none; }
  #somProdPop .spi-hd{ display:flex; align-items:center; gap:8px; padding:9px 12px; background:#e6f1ee; color:#125a4e; font-weight:800; border-radius:8px 8px 0 0; font-size:13.5px; }
  #somProdPop .spi-x{ margin-left:auto; cursor:pointer; font-size:16px; line-height:1; color:#5a6b7a; } #somProdPop .spi-x:hover{ color:#c0392b; }
  /* 상품 사진 (2026-12-24 사용자 캡처 「여기에 구성해줘」) — 사진이 있는 상품만 제목 밑에 한 칸. 누르면 크게 보기(prod-photo-view.js). 없으면 칸 자체가 없다 */
  #somProdPop .spi-ph{ display:none; height:150px; align-items:center; justify-content:center; background:#f6f8fa; border-bottom:1px solid #e3e9ee; overflow:hidden; }
  #somProdPop .spi-ph:has(> .ppv-th){ display:flex; }
  #ppvOv{ z-index:9100 !important; }   /* 크게 보기는 상품 정보 창(9000) 위로 */
  #somProdPop table.spi{ width:100%; border-collapse:collapse; } #somProdPop table.spi th{ width:118px; text-align:left; padding:4px 10px; background:#f6f9f8; color:#37475a; font-weight:700; border-bottom:1px solid #eef1f4; white-space:nowrap; }
  #somProdPop table.spi td{ padding:4px 10px; border-bottom:1px solid #eef1f4; word-break:break-all; } #somProdPop table.spi td.r{ font-variant-numeric:tabular-nums; }
  #somProdPop .spi-ft{ display:flex; align-items:center; gap:10px; padding:8px 12px; white-space:nowrap; } #somProdPop .spi-ft .btn{ white-space:nowrap; flex:0 0 auto; height:30px; padding:0 12px; } #somProdPop .dim{ color:#8a97a4; }   /* 단추 한 줄로 (2026-11-05) */
  /* 정산서만 오고 발주현황표가 없는 날 (2026-11-24) — 표 위 알림 줄. 통째로 빠진 날 = 노랑(굵게) · 품목만 빠진 날 = 연한 회색 요약(누르면 펼침) */
  /* 한 줄 띠 (2026-11-24 사용자 「이 공간 너무 차지함」) — 평소엔 한 줄 요약, [자세히]를 누르면 날짜·센터 목록과 설명을 펼친다 */
  .npo{ background:#fff8e1; border:1px solid #f0d98a; color:#6b4510; border-radius:7px; padding:3px 10px; margin:0 0 6px; font-size:12.5px; line-height:1.5; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .npo.open{ white-space:normal; }
  .npo b.d{ color:#b03a2e; }
  .npo .lk{ color:#1d6fb8; cursor:pointer; text-decoration:underline; font-weight:700; margin-left:6px; }
  .npo .more{ margin-top:4px; color:#7b6a4a; font-size:12px; }
  .npo .lst{ margin-top:4px; max-height:120px; overflow:auto; background:#fff; border:1px solid #efe2b8; border-radius:6px; padding:3px 8px; font-size:12px; color:#4a5866; }
  .npo.lite{ background:#f6f8fa; border-color:#dbe2ea; color:#4a5866; }
</style>
</head>
<body>
<div class="wrap">
  <h2>📦 월별 출고현황</h2>
  <%-- ★탭 + 도움말 (2026-12-04 사용자 「(월별출고현황, 매입처별조회) 두개 탭으로 구분 · 설명은 도움말 버튼으로」) — 종전엔 제목 밑에 설명 글이 두 줄로 늘 떠 있었고 매입처별은 표 위 단추로 여는 겹 화면이었다.
       탭 = somTab('M'|'V') — .wrap 에 vtab 을 붙였다 뗀다(아래 CSS 가 탭마다 보일 것을 가른다). 기간 · [조회]는 두 탭이 같이 쓴다.
       설명 글은 맨 아래 #somHelpM · #somHelpV 에 있고 [❔ 도움말]이 지금 탭의 것을 창으로 띄운다 --%>
  <div class="tabs" id="somTabs">
    <button type="button" class="tab on" data-tab="M" onclick="somTab('M')" title="사업장 ▸ 품목별 월 출고량과 현재고">📦 월별출고현황</button>
    <button type="button" class="tab" data-tab="V" onclick="somTab('V')" title="같은 기간의 출고를 매입처 ▸ 품목으로 — 달마다 출고와 그 매입처에서 들어온 수량">🏭 매입처별조회</button>
    <span class="sp"></span>
    <button type="button" class="btn hp" onclick="somHelp()" title="지금 보고 있는 탭의 숫자가 어떻게 세어지는지 설명합니다">❔ 도움말</button>
  </div>
  <div class="bar">
    <label style="font-weight:700">기간</label>
    <input type="date" id="frDt" data-range-to="toDt" onchange="somDirty()" onkeydown="if(event.key==='Enter'){ somLoad(); }" title="클릭하여 달력 선택 — 시작·종료를 한 번에 고릅니다. 고른 뒤 [조회]를 누르세요(Enter 도 됨)"> <span style="color:#8a98a8">~</span> <input type="date" id="toDt" onchange="somDirty()" onkeydown="if(event.key==='Enter'){ somLoad(); }" title="클릭하여 달력 선택 — 시작·종료를 한 번에 고릅니다. 고른 뒤 [조회]를 누르세요(Enter 도 됨)">
    <button class="btn btn-teal" id="somBtn" onclick="somLoad()">🔍 조회</button>
    <input type="text" id="q" class="mo" placeholder="사업장/품목코드/품목명 거르기" oninput="somFindLater()" onkeydown="if(event.key==='Enter'){ somFindNow(); }" title="치는 동안 기다렸다가 멈추면 거릅니다 — Enter 를 누르면 바로" style="width:220px">
    <button class="btn mo" onclick="somExcel()">📥 엑셀 출력</button>
    <%-- 사업장 엑셀 (2026-12-04 사용자 「사업장 검색해서 사업장 재고 제출하는데 사업장 엑셀 출력 추가」) — 사업장 이름으로 거른 뒤에 누른다. 그 사업장만 · 시트 둘 --%>
    <button class="btn mo" onclick="somExcel(true)" title="사업장 이름으로 거른 뒤 누르면 «그 사업장 것만» 엑셀로 냅니다 — 시트 둘 : 「사업장 재고」(품목코드 · 품목명 · 현재고) · 「월별 출고현황」(그 사업장 칸만, 화면 표 그대로)">🏢 사업장 엑셀</button>
    <%-- 매입처별조회 탭의 단추들 (2026-12-04 — 종전 [🏭 매입처별] 단추 자리. 이벤트는 /asset/js/som-vendor.js init 이 건다) --%>
    <input type="text" id="sovQ" class="vo" placeholder="매입처/품목코드/품목명 거르기" title="치는 동안 기다렸다가 멈추면 거릅니다(Enter 는 바로) — 매입처 이름에 걸리면 그 매입처 품목 전부, 품목에 걸리면 그 품목이 있는 매입처만 펼쳐서 보입니다" style="width:230px">
    <button type="button" class="btn vo" id="sovFoldBtn" title="매입처 줄을 모두 펴거나 접습니다 — 매입처 줄을 누르면 그 매입처만 펴집니다">모두 펴기</button>
    <label class="vo" style="display:inline-flex;align-items:center;gap:4px;font-weight:700;color:#37475a;cursor:pointer;white-space:nowrap" title="달 칸의 파란 「입」 = 그 달에 그 매입처에서 들어온 수량(매입 − 매입 반품). 끄면 출고만 보입니다(엑셀도 같이)"><input type="checkbox" id="sovIn" checked> 매입 수량도</label>
    <button type="button" class="btn vo" id="sovXls">📥 엑셀 출력</button>
    <button class="btn mo" id="hxBtn" onclick="somHx()" title="사업장 이름이 길어 「…」로 잘릴 때 — 누르면 머리글을 여러 줄로 펼쳐 전체 이름을 봅니다. 다시 누르면 한 줄로 줄입니다(다음에 들어와도 기억).">↕ 머리글 펼치기</button>
    <span class="cnt mo" id="cnt">-</span>
    <button class="btn rb-btn mo" onclick="somRebuild()" title="전체 출고를 재고 원장에 다시 반영하고 현재고를 다시 계산합니다 (품목별재고현황의 재집계와 같은 것).&#10;정산서가 있는 납기일자는 정산서, 없는 날은 발주현황표 기준. 마감 확정월은 제외.">🔄 출고반영 재집계</button>
  </div>
  <div id="sovLay"><div class="sm" id="sovSm"></div><div class="bx" id="sovBx"><div class="emp" style="padding:40px;text-align:center;color:#8a98a8">불러오는 중…</div></div></div>   <%-- 매입처별조회 탭 (2026-12-04) — 채우는 것은 som-vendor.js --%>
  <div class="npo" id="npo" hidden></div>   <%-- 정산서만 오고 발주현황표가 없는 날 (2026-11-24) --%>
  <div class="card" id="card"><div class="empty">기간을 고르고 [조회]를 누르세요.</div></div>
  <div class="dtl" id="dtl">
    <div class="dh" id="dtlHead"></div>
    <div class="cols">
      <div class="col"><div class="ct">📤 출고내역 <span id="dtlOutSum"></span></div><div class="tb" id="dtlOut"></div></div>
      <div class="vsp" id="dtlSplit" title="끌어서 출고내역 · 입고내역 폭 조절 — 두 번 누르면 반반"></div>
      <div class="col"><div class="ct">📥 입고내역 <span id="dtlInSum"></span></div><div class="tb" id="dtlIn"></div></div>
    </div>
  </div>
  <%-- 도움말 창 (2026-12-04) — 글은 아래 두 묶음. 숫자 세는 규칙이 바뀌면 여기 글도 같이 고칠 것 --%>
  <div class="hlp" id="somHelpPop" onclick="if(event.target===this) somHelpClose()"><div class="hb"><div class="ht"><span id="somHelpTt"></span><button type="button" onclick="somHelpClose()" title="Esc">✕ 닫기</button></div><div class="hc" id="somHelpBody"></div></div></div>
  <div id="somHelpM" hidden>
    <p><b>사업장 ▸ 품목</b>별 <b>월 출고량</b>과 <b>현재고</b>를 한 표로 봅니다. 행은 년월(최근월부터), 맨 위 줄이 품목 현재고(사업장과 무관한 품목 잔량)입니다. 품목별재고현황(재고 원장)과 같은 규칙으로 셉니다.</p>
    <h4>출고량은 무엇으로 세나 — 날짜는 납기일자</h4>
    <ul>
      <li><b>삼성 출고(발주현황표 · 정산서)</b> — 그 날 <b>그 물류센터의 정산서가 있으면 정산서</b>, 없으면 발주현황표(라벨수량)를 읽습니다. 정산서에는 사업장이 없어 발주 비율로 사업장에 나눕니다.</li>
      <li><b>DC 발주</b> — 삼성 출고와 같습니다(정산서가 오면 정산서). 매장이 아니라 물류센터로 가는 출고라 사업장 자리에 「DC 입고(물류센터)」로 보입니다.</li>
      <li><b>토더 · 대상 · 동원홈푸드 발주</b> — <b>삼성 정산서와 상관없습니다.</b> 삼성 정산서에는 이 출고가 들어 있지 않으므로, 정산서가 있는 날이든 없는 날이든 각 발주 등록에 올린 수량을 그대로 셉니다(대상 택배비 줄 · 반품 줄은 뺍니다).</li>
      <li><b>판매전표(판매등록)</b> — 판매일자 기준. 거래처가 사업장 자리에 「(판매전표)」로 보입니다.</li>
    </ul>
    <h4>사업장 칸</h4>
    <ul>
      <li>사업장은 거래처관리의 <b>매칭코드(매칭명)</b>로 묶습니다. 매칭 이름이 없는 매칭코드(공용)는 「공용 · 여러 사업장」으로 보입니다.</li>
      <li>정산서는 왔는데 발주현황표에서 짝을 못 찾은 수량은 「(정산서·발주없음)」으로 보입니다.</li>
    </ul>
    <h4>거르기</h4>
    <ul>
      <li><b>사업장 이름</b>으로 거르면 그 사업장이 맨 앞, ■ 품목 합계는 맨 뒤에 옵니다. 그 사업장 품목의 <b>DC 입고는 그 사업장 칸에 합쳐</b> 보이고(칸 머리에 「DC 입고 n 포함」), 칸을 누르면 아래 출고내역에서 <b>「DC」 표</b>로 구분됩니다.</li>
      <li><b>품목코드 · 품목명</b>으로 거르면 ■ 품목 합계가 맨 앞입니다. 거래처 매칭코드(서브코드)로 쳐도 주코드로 찾습니다.</li>
      <li><b>[🏢 사업장 엑셀]</b> — 사업장 이름으로 거른 뒤 누르면 <b>그 사업장 것만</b> 엑셀로 냅니다. 시트 둘 : 「사업장 재고」(품목코드 · 품목명 · 현재고) · 「월별 출고현황」(그 사업장 칸만, 화면 표 그대로). 기간 안에 그 사업장으로 나간 품목만 나오니, 빠진 품목이 있으면 기간을 넓혀 조회하세요.</li>
    </ul>
    <h4>아래 내역</h4>
    <ul><li>표의 칸을 누르면 그 달 · 그 사업장 · 그 품목의 <b>출고내역</b>과 <b>입고내역</b>이 아래에 나옵니다. 품목코드를 누르면 상품 정보.</li></ul>
  </div>
  <div id="somHelpV" hidden>
    <p>월별출고현황과 <b>같은 기간 · 같은 출고</b>를 <b>매입처 ▸ 품목</b>으로 봅니다. 매입처 줄을 누르면 품목이 펼쳐지고, 품목코드를 누르면 월별출고현황 탭에서 그 품목을 봅니다.</p>
    <h4>칸 읽는 법</h4>
    <ul>
      <li>달 칸의 <b>굵은 숫자 = 그 품목의 출고</b>(사업장 전체), 파란 <b style="color:#1d5fbf">입</b> = 그 달 <b>그 매입처에서 들어온 수량</b>(재고 원장의 매입 − 매입 반품 · 아래 입고내역과 같은 숫자).</li>
      <li>출고가 있는 품목만 나옵니다(용차비용 · 동판비용처럼 매입만 있는 줄은 나오지 않습니다).</li>
    </ul>
    <h4>품목의 매입처는 이렇게 정합니다</h4>
    <ul>
      <li>① <b>조회 기간 안에 매입한 곳</b></li>
      <li>② 기간 안에 매입이 없으면 그 앞의 <b>마지막 매입처</b> — 「기간 내 매입 없음 · 마지막 날짜」</li>
      <li>③ 매입 기록이 아예 없으면 <b>품목 등록의 매입처</b> — 「품목 등록 매입처」</li>
      <li>④ 그것도 없으면 맨 아래 「(매입 기록 없음)」 묶음</li>
      <li>기간 앞에 다른 곳에서 산 적이 있으면 「전 매입처 ○○」 꼬리표가 붙습니다.</li>
    </ul>
    <h4><span style="color:#9a4d00">※</span> 표시 — 한 품목을 여러 매입처에서 샀을 때</h4>
    <ul>
      <li>매입처마다 줄이 생깁니다(「매입처 n곳」 — 마우스를 올리면 매입처별 매입 수량).</li>
      <li>출고 기록에는 매입처가 적히지 않아 <b>어느 매입처 물건이 나갔는지 나눌 수 없습니다.</b> 그래서 출고는 <b>품목 전체 수량을 그대로</b> 보이고 <span style="color:#9a4d00;font-weight:700">※ 주황</span>으로 표시합니다 — 그 매입처들 줄에 같은 수량이 보입니다.</li>
      <li>매입처 줄의 「※ n 포함」 = 그 매입처 출고 합계 중 이렇게 겹치는 품목의 출고. <b>맨 위 합계는 품목을 한 번만</b> 셉니다.</li>
    </ul>
  </div>
  <div class="rb" id="rb"><div class="bx"><div class="tt">🔄 출고반영 재집계</div><div class="bar ind" id="rbBar"><i></i></div><div class="lb" id="rbLb">시작하는 중…</div></div></div>
</div>
<script>
var CTX='${pageContext.request.contextPath}';
var RAW=null;   // {months:[{ym,bizKey,bizNm,prodCd,prodNm,outQty}], stock:[{prodCd,curQty}], srcDays:[{ym,days,sDays}]}
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
/* [↕ 머리글 펼치기] (2026-09-13 「헤더 확장 가능하게」) — 1~2품목 사업장은 칸이 좁아 이름이 「…」로 잘린다. 켜면 여러 줄로 다 보인다.
   #card 의 class(hx) 만 바꾼다 — 표를 다시 그리지 않으므로 즉시 바뀌고, 다시 조회해도 그대로다. */
var _somHx=(function(){ try{ return localStorage.getItem('konetSomHx')==='1'; }catch(e){ return false; } })();
function somHxPaint(){
  var c=document.getElementById('card'), b=document.getElementById('hxBtn');
  if(c) c.classList.toggle('hx', _somHx);
  if(b){ b.innerHTML=_somHx?'↕ 머리글 줄이기':'↕ 머리글 펼치기';
         b.style.background=_somHx?'#c3e2d8':''; b.style.color=_somHx?'#0b5246':''; b.style.fontWeight=_somHx?'800':''; }
}
function somHx(){
  _somHx=!_somHx;
  try{ localStorage.setItem('konetSomHx', _somHx?'1':'0'); }catch(e){}
  somHxPaint();
  if(typeof somFit==='function' && typeof _somM!=='undefined' && _somM) somFit();   // 머리글 높이가 바뀌므로 표 높이를 다시 맞춘다
}
somHxPaint();
function num(v){ return Math.round(Number(v)||0).toLocaleString(); }   // 정산서 배분은 정수(2026-11-24) — 정산수량 자체가 소수인 줄만 소수가 남는다 → 표시는 반올림
/* 조회 진행바(다른 화면 .qprog 와 같은 모양) */
function qprog(msg, id){ return '<div class="qwrap"><div class="qprog"><i></i></div><div class="qmsg"'+(id?' id="'+id+'"':'')+'>'+esc(msg||'조회 중…')+'</div></div>'; }
/* ★조회 중 표시 다듬기 (2026-11-24 사용자 「월별 출고현황도 진행바 확인해줘」 — 정산서 누락 조회와 같게)
     ① 걸린 초를 0.5초마다 ② [조회] 단추 잠금 ③ 서버 응답 뒤 «표를 그리는 중»으로 글을 바꾸고 한 박자 쉰 뒤 그린다 —
        그리기(3만 칸 · 1~2초)는 화면을 멈추게 해서, 바꾸지 않으면 진행바가 «조회 중»에서 굳은 듯 보였다 ④ 늦게 온 옛 응답은 버린다(_somSeq). */
var _somSeq=0, _somBusyT=null, _somPh='', _somNpo=null;
/* ★진행률 바 (2026-11-26 사용자 「날짜 변경하면 조회 누르게 · 속도 확인 · 진행바」) — 서버는 진행률을 알려 주지 않으므로 «지난 조회에 걸린 시간»(localStorage konetSomMs)으로 어림한다 :
     응답 전 = 그 시간까지 85% · 넘으면 90% 쪽으로 천천히 · 응답 뒤 그리는 중 95% · 끝나면 표가 바를 덮는다. 걸린 초도 함께. */
var _somEst=(function(){ try{ var v=+localStorage.getItem('konetSomMs'); return (v>200 && v<120000) ? v : 2000; }catch(e){ return 2000; } })();
function qprogDet(msg){ return '<div class="qwrap"><div class="qprog det"><i id="somQbar"></i></div><div class="qmsg"><span id="somQmsg">'+esc(msg||'조회 중…')+'</span><span class="qpct" id="somQpct">0%</span><span id="somQsec" style="color:#8a98a8"></span></div></div>'; }
/* ★진행 상자를 표 «위에» 띄운다 (2026-11-26 사용자 「들어가서 조회 눌러도 진행바 뜨게」 — 표 자리를 비우고 맨 위에 가는 바를 두면 눈에 안 띄었다).
     표(또는 빈 안내)는 그대로 흐리게 두고, 그 한가운데에 흰 상자(제목 · 바 · % · 초). 들어올 때 첫 조회도 같다. 끝나면 거둔다. */
function somOv(msg){
  var ov=document.getElementById('somOv');
  if(!ov){ ov=document.createElement('div'); ov.id='somOv'; ov.className='som-ov'; document.body.appendChild(ov); }
  ov.innerHTML='<div class="bx"><div class="tt">📦 월별 출고현황 조회 중</div>'+qprogDet(msg)+'</div>';
  ov.hidden=false; somOvPos();
}
/* 자리 = 표 칸(#card) 위. 들어올 때는 탭이 아직 숨어 있어 크기가 0 일 수 있어 진행 중 0.2초마다 다시 맞춘다(somBusy) */
function somOvPos(){
  var ov=document.getElementById('somOv'); if(!ov || ov.hidden) return;
  var c=document.getElementById('card'), r=c ? c.getBoundingClientRect() : null;
  if(!r || r.width<10){ r={ left:0, top:0, width:window.innerWidth, height:window.innerHeight }; }
  ov.style.left=Math.max(0,r.left)+'px'; ov.style.top=Math.max(0,r.top)+'px';
  ov.style.width=Math.max(320,r.width)+'px'; ov.style.height=Math.max(240,Math.min(r.height, window.innerHeight-Math.max(0,r.top)))+'px';
}
function somOvOff(){ var ov=document.getElementById('somOv'); if(ov){ ov.hidden=true; ov.innerHTML=''; } var c=document.getElementById('card'); if(c) c.style.opacity=''; }
function somProg(pct, msg){
  var b=document.getElementById('somQbar'), p=document.getElementById('somQpct'), m=document.getElementById('somQmsg');
  if(b) b.style.width=pct.toFixed(1)+'%'; if(p) p.textContent=Math.floor(pct)+'%'; if(msg!=null && m) m.textContent=msg;
}
function somBusy(on){
  if(_somBusyT){ clearInterval(_somBusyT); _somBusyT=null; }
  var b=document.getElementById('somBtn'); if(b){ b.disabled=!!on; b.style.opacity=on?'.6':''; }
  if(!on){ somOvOff(); return; }
  var t0=Date.now(); _somPh='fetch'; somProg(0);
  _somBusyT=setInterval(function(){ if(!document.getElementById('somQbar')){ clearInterval(_somBusyT); _somBusyT=null; return; }
    var el=Date.now()-t0, s=document.getElementById('somQsec'); somOvPos();
    if(_somPh==='fetch') somProg(el<_somEst ? 85*el/_somEst : 85+5*(1-Math.exp(-(el-_somEst)/_somEst)));
    if(s) s.textContent=el>=1000 ? ' · '+Math.floor(el/1000)+'초' : ''; }, 200);
}
/* 기간을 바꾸면 바로 조회하지 않는다 (2026-11-26 사용자 「날짜 변경하면 조회 누르게」 — 범위 달력은 시작·끝을 한 번에 넣어 change 가 두 번 나 조회가 두 번 돌았다(한 번 2초)).
     [조회] 단추가 깜박이고, 지금 표는 옛 기간이라 흐리게 둔다. [조회]·Enter 로 조회. */
function somDirty(){
  var b=document.getElementById('somBtn'); if(b) b.classList.add('due');
  var card=document.getElementById('card'); if(card && RAW) card.style.opacity='.5';
  var c=document.getElementById('cnt'); if(c) c.innerHTML='<span class="due-msg">기간이 바뀌었습니다 — [🔍 조회]를 누르세요</span>';
}
function ymLabel(ym){ ym=''+ym; return ym.length===6 ? (ym.slice(0,4)+'-'+ym.slice(4,6)) : ym; }
/* 알림 = 프로젝트 공통 _alertBox(ui-message.js, 재집계 확인창과 같은 모양). 없으면 브라우저 alert 폴백 (2026-09-03 요청) */
function toast(s, icon){ if(window._alertBox) return _alertBox(s, {icon:icon||'ℹ️'}); alert(s.replace(/<[^>]*>/g,'')); }
/* 기본 기간 = <해당년도 1월 1일> ~ 오늘 (2026-09-03 사용자 확정. 종전 「12개월 전 1일」)
   ★기간이 곧 표의 열 수다 — 지금은 자료가 2026-01 부터라 12개월 기본과 결과가 같지만
     (열 2,415 · DOM 셀 29,811 · 렌더 실측 1.5초), 해가 바뀌면 12개월 기본은 지난해까지 끌어와
     열이 배로 늘어난다. 올해분으로 끊으면 그 일이 없다. 더 보려면 시작일만 내리면 된다. */
(function(){
  function d10(x){ return x.getFullYear()+'-'+('0'+(x.getMonth()+1)).slice(-2)+'-'+('0'+x.getDate()).slice(-2); }
  var d=new Date(), to=d10(d);
  var fr=d.getFullYear()+'-01-01';
  document.getElementById('frDt').value=fr; document.getElementById('toDt').value=to;

})();
function somLoad(){
  _somAlias=null;   /* 매칭코드 표도 조회마다 새로(2026-09-17 「다른 화면에서 고친 것이 로그아웃 전엔 안 보임」 점검) — 아래 somAliasLoad 가 다시 받는다 */
  var fr=document.getElementById('frDt').value, to=document.getElementById('toDt').value;
  if(!fr||!to){ toast('기간을 고르세요.'); return; }
  if(fr>to){ var t=fr; fr=to; to=t; document.getElementById('frDt').value=fr; document.getElementById('toDt').value=to; }
  var my=++_somSeq;
  var sb=document.getElementById('somBtn'); if(sb) sb.classList.remove('due');
  var card0=document.getElementById('card'); card0.style.opacity='.35';   /* 옛 표는 지우지 않고 흐리게 — 그 위에 진행 상자 */
  somOv('월별 출고량을 집계하는 중… (기간 '+fr+' ~ '+to+')');
  somBusy(true);
  /* 걸린 시간을 조회 결과 줄에 같이 적는다(2026-09-04 「조회 자체 느림」 — 서버·그리기 어느 쪽인지 사용자가 바로 보게) */
  somAliasLoad();          /* 매칭코드 → 주코드 표 (한 번만 · 조회를 기다리게 하지 않는다) */
  var t0=performance.now(), tFetch=0, body='frDt='+encodeURIComponent(fr.replace(/-/g,''))+'&toDt='+encodeURIComponent(to.replace(/-/g,''));
  _dtlCache={};   /* 새로 조회하면 셀별 내역 보관도 비운다 (2026-11-05) */
  /* 「발주현황표 없는 날」 알림은 따로 나란히 받는다 (2026-11-26 — 표 조회에서 0.55초를 덜어 표가 먼저 뜬다). 옛 서버면 404 → 무시(표 응답에 같이 온다) */
  _somNpo=null;
  fetch(CTX+'/prod/stockOutNoPoDays.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:body })
    .then(function(r){ return r.json(); })
    .then(function(j){ if(my!==_somSeq || !j || !j.noPoDays) return; _somNpo=j.noPoDays; if(RAW){ RAW.noPoDays=_somNpo; if(_somM) npoPaint(_somNpo); } })
    .catch(function(){});
  fetch(CTX+'/prod/stockOutMonthList.do', { method:'POST', credentials:'same-origin',
         headers:{'Content-Type':'application/x-www-form-urlencoded'},
         body:body+'&noPo=N' })
    .then(function(r){ return r.json(); })
    .then(function(j){ if(my!==_somSeq) return; tFetch=performance.now()-t0; RAW=j||{months:[],stock:[]};
      if(_somNpo) RAW.noPoDays=_somNpo;
      somHqLoad(my);   /* 본사 재고 — 같은 기준일로 따로 받아 도착하면 그 줄만 채운다 (2026-12-17) */
      try{ localStorage.setItem('konetSomMs', String(Math.round(tFetch))); }catch(e){}
      _somEst=Math.max(300, tFetch);
      /* 그리기 전에 글을 바꾸고 한 박자 쉰다 — 그리는 동안 화면이 멈춰도 무엇을 하는 중인지 보이게 */
      _somPh='draw'; somProg(95, '표를 그리는 중… (자료 '+((RAW.months||[]).length).toLocaleString()+'줄)');
      setTimeout(function(){ if(my!==_somSeq) return;
        var t1=performance.now(); somRender(); void document.body.offsetHeight; somBusy(false);
        if(typeof window.somVendorRefresh==='function') window.somVendorRefresh();   /* 매입처별조회 탭 — 새 기간으로 다시 (2026-12-04) */
        var tm=RAW.tm||null, part=tm ? ' (출고 집계 '+((+tm.out||0)/1000).toFixed(1)+' · 현재고 '+((+tm.stk||0)/1000).toFixed(1)+')' : '';
        _somTiming='  ⏱ 서버 '+(tFetch/1000).toFixed(1)+'초'+part+' · 그리기 '+((performance.now()-t1)/1000).toFixed(1)+'초';
        var c=document.getElementById('cnt'); if(c && c.innerHTML.indexOf('⏱')<0) c.innerHTML+='<span style="color:#8a98a8;font-weight:600">'+_somTiming+'</span>'; }, 30); })
    .catch(function(e){ if(my!==_somSeq) return; somBusy(false); document.getElementById('card').innerHTML='<div class="empty">조회 실패: '+esc(e.message)+'</div>'; if(typeof window.somVendorFail==='function') window.somVendorFail(e.message); });
}
/* ★본사 재고 (2026-12-17 사용자 그림 「여기에 본재고 보이게 좁혀서 효율적으로 구성해줘」)
     · 현재고 줄 바로 밑에 «얇은» 「└ 본사」 한 줄 — 칸을 늘리지 않고 줄 하나(높이 20)만 더한다.
     · 값 = 창고별 재고현황과 같은 조회(/prod/whStockList.do)를 현재고와 «같은 기준일»(서버가 알려 준 stockAsOf — 빈 값 = 지금)로 받아 본사 창고(창고 관리 hqYn Y — 없으면 기본창고)만 더한 값.
     · 현재고가 있는 칸에만 쓴다(0 은 옅게). 합계 = 현재고 합계와 같은 규칙(마이너스 품목 뺌). 못 받으면 줄을 안 그린다. 엑셀(somExcel)에도 같은 줄. */
var _somHq=null, _somHqNm='', _somHqSet=null;
function somHqLoad(my){
  _somHq=null; _somHqNm=''; _somHqSet=null;
  var as=(RAW && RAW.stockAsOf!==undefined) ? String(RAW.stockAsOf||'') : ((document.getElementById('toDt')||{}).value||'').replace(/-/g,'');
  fetch(CTX+'/prod/whStockList.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'findData=&asOfDt='+encodeURIComponent(as) })
    .then(function(x){ if(!x.ok) throw new Error('HTTP '+x.status); return x.json(); })   /* 이 조회는 result 칸이 없다 */
    .then(function(j){ if(my!==_somSeq) return; var wh=(j&&j.wh)||[], set={}, nm=[];
      wh.forEach(function(w){ if(w.hqYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm); } });
      if(!nm.length) wh.forEach(function(w){ if(w.defaultYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm); } });
      var hq={}; ((j&&j.data)||[]).forEach(function(d){ if(set[d.whCd]){ var k=''+(d.prodCd||''); if(k) hq[k]=(hq[k]||0)+(Number(d.curQty)||0); } });
      _somHq=hq; _somHqNm=nm.join('·'); _somHqSet=set; if(_somM && _somM.cols && _somM.cols.length) somPaint(true);
      var a=_somDtlArgs; if(a && DTL_LAST===a.sel){ try{ somDetail(a.sel); }catch(e){} } })   /* 아래 내역도 본사 재고로 (2026-12-17) */
    .catch(function(){});
}
/* 본사 재고 줄 합계 — 현재고 합계와 같은 규칙(보이는 품목 하나당 한 번 · 마이너스 뺌) */
function somHqTot(m){ var t=0, seen={}; (m.cols||[]).forEach(function(c){ if(seen[c.cd] || m.stock[c.cd]==null) return; seen[c.cd]=1; var v=Math.round(_somHq[c.cd]||0); if(v>0) t+=v; }); return t; }
/* 품목명 앞의 (브랜드) 가 사업장 이름과 겹치면 뺀다 — 납기현황표 엑셀과 같은 규칙(공백 무시 · 2자 이상 · 서로 포함) */
function shortNm(nm, biz){
  var m=/^\s*\(([^)]*)\)\s*(.*)$/.exec(nm||''); if(!m) return nm||'';
  var a=m[1].replace(/\s+/g,''), b=(biz||'').replace(/\s+/g,'');
  if(a.length>=2 && b.length>=2 && (a.indexOf(b)>=0 || b.indexOf(a)>=0)) return m[2]||nm;
  return nm||'';
}
/* ★★서브코드(매칭코드)로 쳐도 «주코드»로 찾는다 (2026-09-10 요청 「대시보드처럼 1000791735 → 9904013072 로만 검색」)
     출고·재고는 **주코드로만** 쌓인다. 서브코드는 거래처가 쓰는 «남의 코드»라 그대로 거르면
     열이 하나도 안 걸려 「검색이 안 된다」가 된다(재고현황에서 2026-08-07 에 똑같이 겪었고, 거기서는 이미 이렇게 고쳤다).
   ★친 글자는 그대로 둔다 — 내가 친 것이 임의로 바뀌면 「내가 친 게 아닌데?」가 된다.
     대신 아래 요약줄에 「…의 주코드로 찾았습니다」를 적는다.
   ★표는 한 번만 읽어 둔다(_somAlias). 늦게 도착해도 그때 한 번 다시 그린다. */
var _somAlias=null, _somAliasBusy=false, _somVia='';
function somAliasLoad(){
  if(_somAlias || _somAliasBusy) return;
  _somAliasBusy=true;
  var m={}, left=2, ok=true;
  var done=function(bad){ if(bad) ok=false; if(--left) return; _somAliasBusy=false;
    if(!ok){ _somAlias=null; return; }            /* 실패하면 굳히지 않는다 — 다음 조회에서 다시 */
    _somAlias=m;
    if((document.getElementById('q').value||'').trim()) somRender();   /* 이미 친 글자가 있으면 다시 걸러 준다 */
  };
  ['/prod/extItemList.do','/prod/xrefList.do'].forEach(function(u){
    fetch(CTX+u, { method:'POST', credentials:'same-origin',
            headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ ((j&&j.data)||[]).forEach(function(o){
              var e=(''+(o.extItemCd||'')).trim(), p=(''+(o.prodCd||'')).trim();
              if(e && p && e!==p && !m[e]) m[e]=p; }); done(); })
      .catch(function(){ done(true); });
  });
}
/* 친 글자가 «서브코드 그 자체»면 주코드로 바꾼다. 이름·부분검색은 건드리지 않는다(코드 한 개일 때만). */
function somQuery(){
  var raw=(document.getElementById('q').value||'').trim();
  _somVia='';
  if(!raw || !_somAlias) return raw.toLowerCase();
  var main=_somAlias[raw];
  if(main){ _somVia=raw+' → 주코드 '+main; return main.toLowerCase(); }
  return raw.toLowerCase();
}
/* 자료를 년월 × (사업장 ▸ 품목) 격자로 편다 */
function somBuild(){
  var q=somQuery();
  var stock={}; (RAW.stock||[]).forEach(function(s){ stock[''+s.prodCd]=Number(s.curQty)||0; });
  var grp={}, gord=[], yms={}, yord=[], cell={}, pset={};
  /* ★사업장으로 걸러도 «DC 입고»는 그 품목의 것을 함께 (2026-12-03 사용자 「dc 가 안 들어왔다고 해서」 — 「호호솥밥」으로 거른 화면에서 9904013324·9904013323 이 8월부터 빈 칸이었다) —
       DC 발주(DC 발주 등록 → 그 날 정산서)는 매장이 아니라 물류센터로 가는 출고라 사업장 코드가 없고 이름이 「DC 입고(평택물류센터)」다.
       사업장 이름으로 거르면 이름이 안 맞아 통째로 빠졌다 — 8월부터 그 품목이 매장 발주 대신 DC 로만 나가 «현재고는 있는데 출고가 없는» 칸이 됐다.
       ⇒ 거르기에 안 걸린 DC 입고 줄은 따로 두었다가(held), 걸러진 품목(pset)의 것만 「DC 입고(…)」 묶음으로 넣는다(via — 머리에 「걸러진 품목의 DC」). ■ 품목 합계·합계 칸·엑셀에도 든다.
       품목 코드·이름으로 거를 때는 종전에도 같이 걸렸다(같은 품목이라) — 그때는 held 가 비어 달라지는 것이 없다. 토더·대상·동원홈푸드는 사업장(매장) 이름이 있어 종전대로 이름으로 걸린다 */
  var held=[], allNm={};
  function put(r, via){
    var cd=''+(r.prodCd||''), ym=''+(r.ym||''), q0=Number(r.outQty)||0;
    var gn=(''+(r.bizNm||'')).trim()||'(사업장없음)', gk=''+(r.bizKey||''); if(!gk) gk='~'+gn;
    if(!cd||!ym) return;
    if(!via){ var gm=allNm[gk]||(allNm[gk]={n:0, m:{}}); if(!gm.m[gn]){ gm.m[gn]=1; gm.n++; } }   /* 거르기 전 전체 줄로 센 이름 가짓수 — 아래 «여러 사업장 묶음» 판정 */
    if(!via && q && (gn+' '+cd+' '+(r.prodNm||'')).toLowerCase().indexOf(q)<0){ if(!r.bizKey && /^DC\s*입고/.test(gn)) held.push(r); return; }
    var g=grp[gk]; if(!g){ g=grp[gk]={key:gk, nm:gn, tot:0, newTot:0, items:{}, iord:[], via:!!via, nms:{}, nmn:0}; gord.push(gk); }
    if(!g.nms[gn]){ g.nms[gn]=1; g.nmn++; }
    if(q && !via && gn.toLowerCase().indexOf(q)>=0) g.hit=true;   /* 친 글자가 «사업장 이름»에 걸린 묶음 — 아래에서 맨 앞으로 */
    var it=g.items[cd]; if(!it){ it=g.items[cd]={cd:cd, nm:(r.prodNm||''), seq:(r.prodSeq||''), tot:0}; g.iord.push(cd); }
    it.tot+=q0; g.tot+=q0; g.newTot+=(Number(r.newQty)||0); pset[cd]=1;
    if(!(ym in yms)){ yms[ym]=0; yord.push(ym); }   /* «있나»는 in 으로 (2026-11-24) — 합계가 0 인 달 첫 줄에서 같은 달이 다시 들어가지 않게 */
    yms[ym]+=q0;
    var k=ym+'|'+gk+'|'+cd; cell[k]=(cell[k]||0)+q0;
  }
  (RAW.months||[]).forEach(function(r){ put(r, false); });
  /* ★DC 입고는 «따로 두지 않고» 걸러진 사업장 칸에 합친다 (2026-12-03 사용자 「dc 도 출고장, 정산서 개념이라서 dc 분리하지말고 통합하고 하단출고내역만 구분해서 보여줘」) —
       같은 날 앞서는 「DC 입고(…) · 걸러진 품목의 DC」 묶음을 옆에 따로 세웠는데, DC 도 매장 출고와 같은 출고(출고장 · 정산서)라 한 칸에서 보는 것이 맞다.
       합칠 곳 = 친 글자가 «사업장 이름»에 걸린 묶음(hit) 중 그 품목이 있는 곳(여럿이면 그 품목 출고가 가장 많은 곳). 그 칸 · 품목 합계 · 달 합계에 그대로 더하고,
       묶음에 g.dc[품목]={ names, tot } 를 적어 둔다 — 칸 머리 「DC 입고 n 포함」 · 하단 출고내역이 DC 줄을 함께 받아 «DC» 표로 구분한다(somDetail).
       이름에 걸린 사업장에 그 품목이 없으면(다른 사업장이 품목명으로만 걸린 경우) 합칠 곳을 알 수 없어 종전처럼 「DC 입고」 묶음으로 둔다(via).
       ⚠거르기가 없거나 품목 코드 · 이름으로 걸렀을 때는 합칠 사업장을 알 수 없다 — DC 입고는 종전대로 제 칸에 있다 */
  var hitOf={};
  gord.forEach(function(gk){ var g=grp[gk]; if(!g.hit) return; g.iord.forEach(function(cd){ var t=g.items[cd].tot, h0=hitOf[cd]; if(!h0 || t>h0.t) hitOf[cd]={ gk:gk, t:t }; }); });
  held.forEach(function(r){
    var cd=''+(r.prodCd||''), ym=''+(r.ym||''), q0=Number(r.outQty)||0; if(!pset[cd]) return;
    var h0=hitOf[cd]; if(!h0 || !ym){ put(r, true); return; }
    var g=grp[h0.gk], it=g.items[cd], dn=(''+(r.bizNm||'')).trim();
    it.tot+=q0; g.tot+=q0;
    if(!(ym in yms)){ yms[ym]=0; yord.push(ym); } yms[ym]+=q0;
    var k=ym+'|'+h0.gk+'|'+cd; cell[k]=(cell[k]||0)+q0;
    var d=(g.dc||(g.dc={}))[cd]||(g.dc[cd]={ names:{}, tot:0 }); d.names[dn]=1; d.tot+=q0; g.dcTot=(g.dcTot||0)+q0;
  });
  /* ★매칭 이름이 없는 매칭코드 묶음은 «코드»를 칸 이름으로 (2026-12-03 사용자 「다른것도 확인부탁」 — 대상 발주가 어디 있는지 찾다가) —
       매칭코드 「공용」은 매칭 이름이 비어 있고 사업장 1,400여 곳이 쓴다. 서버가 주는 이름은 품목마다 «그 안의 아무 사업장 이름»(MAX)이라
       칸 머리가 「(데블다이스) 서면1호점」처럼 첫 줄 사업장 이름으로 떴다 — 그 한 칸에 대상주식회사(급식) 월 3만~10만 개가 들어 있는데 이름만 보고는 알 수 없었다.
       ⇒ 한 묶음에 사업장 이름이 셋 넘게 섞여 있으면(거르기 전 전체 줄로 센다 — allNm) «여러 사업장 묶음»(g.mix) : 이름 대신 매칭코드를 적고 「여러 사업장」을 붙인다.
         사업장 이름이 바뀌어 둘인 것은 건드리지 않는다. 글자로 걸러 이름이 하나만 남으면(「대상」) 그 이름을 그대로 두고 「매칭코드 공용」만 붙인다.
         거르기는 줄의 원래 이름(gn)으로 하므로 걸리는 줄은 달라지지 않는다 — 바뀌는 것은 칸 머리 글자뿐 */
  gord.forEach(function(gk){ var g=grp[gk], gm=allNm[gk]; if(gm && gm.n>=3 && gk.charAt(0)!=='~' && gk.indexOf('STRX:')!==0){ g.mix=true; if(g.nmn>=2) g.nm=gk; } });
  /* ★열 차례 (2026-10-26 「기존 것 유지하고 발생내역을 맨 뒤로」) — 종전 원천(정산서·발주현황표) 사업장은 종전처럼 «종전 원천 출고량» 큰 순으로 왼쪽,
     토더·대상·판매전표만으로 생긴 사업장(거래처)은 그 뒤에 따로(그 안에서는 출고량 큰 순). newQty 가 없는 옛 서버 응답이면 종전 정렬 그대로. */
  function _old(g){ return g.tot-(g.newTot||0); } function _isNew(g){ return (g.newTot||0)>0 && _old(g)<=0; }
  gord.sort(function(a,b){ var A=grp[a], B=grp[b], na=_isNew(A)?1:0, nb=_isNew(B)?1:0; if(na!==nb) return na-nb;
    var ta=na?A.tot:_old(A), tb=nb?B.tot:_old(B); return tb-ta || A.nm.localeCompare(B.nm); });   // 많이 나간 사업장이 왼쪽
  gord.forEach(function(gk){ var g=grp[gk]; g.iord.sort(function(a,b){ return g.items[b].tot-g.items[a].tot || a.localeCompare(b); }); });
  yord.sort(function(a,b){ return b.localeCompare(a); });                                              // 최근월부터
  /* ★■ 품목 합계 묶음 (2026-11-16 사용자 「품목별 합계 열 추가」) — 같은 품목이 사업장 묶음(거래처관리 매칭코드)마다 다른 열에 나뉘어
       「11-02~11-16 출고 31개인데 23개」로 읽혔다(공용 23 · 레이어드 3 · 아티스트 5). 사업장과 상관없이 품목마다 모은 열을 맨 앞에 둔다.
       열쇠 '#ALL' — 셀을 누르면 사업장 조건 없이 그 품목 전체 내역(somDetail). 사업장 수·엑셀 기간 합계에는 넣지 않는다. */
  if(gord.length){
    var ALL={key:'#ALL', nm:'■ 품목 합계 (사업장 전체)', tot:0, newTot:0, items:{}, iord:[], all:true};
    gord.forEach(function(gk){ var g=grp[gk]; g.iord.forEach(function(cd){ var s=g.items[cd], a=ALL.items[cd];
      if(!a){ a=ALL.items[cd]={cd:cd, nm:s.nm, seq:s.seq, tot:0}; ALL.iord.push(cd); }
      a.tot+=s.tot; ALL.tot+=s.tot; }); });
    yord.forEach(function(ym){ gord.forEach(function(gk){ grp[gk].iord.forEach(function(cd){ var v=cell[ym+'|'+gk+'|'+cd]; if(v){ var kk=ym+'|#ALL|'+cd; cell[kk]=(cell[kk]||0)+v; } }); }); });
    ALL.iord.sort(function(a,b){ return ALL.items[b].tot-ALL.items[a].tot || a.localeCompare(b); });
    grp['#ALL']=ALL;
    /* ★사업장 이름으로 걸렀으면 «그 사업장»이 맨 앞, ■ 품목 합계는 맨 뒤 (2026-12-03 사용자 「사업장치고 검색하면 해당사업장이 제일 앞에 나오고 품목합계는 맨뒤」) —
         종전엔 ■ 품목 합계 · DC 입고 … 뒤에 찾던 사업장이 나와 옆으로 밀어야 보였다.
         이름에 걸린 묶음(hit)을 앞으로(그 안의 차례는 그대로 — 출고량 큰 순) → 품목으로만 걸린 다른 사업장 · 걸러진 품목의 DC 입고 → ■ 품목 합계.
         친 글자가 사업장 이름에는 안 걸리고 품목 코드 · 이름에만 걸렸거나 거르기가 없으면 종전대로 ■ 품목 합계가 맨 앞 */
    var hits=gord.filter(function(gk){ return grp[gk].hit; });
    if(q && hits.length){ var rest=gord.filter(function(gk){ return !grp[gk].hit; }); gord.length=0; hits.concat(rest).forEach(function(gk){ gord.push(gk); }); gord.push('#ALL'); }
    else gord.unshift('#ALL');
  }
  var cols=[]; gord.forEach(function(gk){ grp[gk].iord.forEach(function(cd,i){ cols.push({g:gk, cd:cd, first:i===0}); }); });
  return { stock:stock, grp:grp, gord:gord, cols:cols, yms:yms, yord:yord, cell:cell, nprod:Object.keys(pset).length };
}
/* 년월 칸 밑줄 — 그 달 납기일자 중 정산서로 읽은 날수 / 발주현황표로 읽은 날수 */
/* (2026-09-03 「표시 빼줘」) 년월 칸의 정산/발주 일수 표시는 뺐다 — 함수는 남겨 두고 호출만 안 한다 */
function srcBadge(ym){
  var d=null; (RAW.srcDays||[]).forEach(function(r){ if((''+r.ym)===(''+ym)) d=r; });
  if(!d) return ''; var s=Number(d.sDays)||0, o=(Number(d.days)||0)-s;
  return '<small class="src">'+(s?('📄 정산 '+s+'일'+(o?' · ':'')):'')+(o?('발주 '+o+'일'):'')+'</small>';
}
/* ★거르기 칸은 <치는 동안> 다시 그리지 않는다 (2026-09-03 속도점검)
     종전 oninput="somRender()" 는 글자 하나마다 표를 통째로 다시 만들었다 —
     12개월(열 2,415 · DOM 셀 29,811) 기준 실측 1,496ms(레이아웃만 884ms)라
     한 글자에 1.5초씩 멈췄고, 한글은 조합 중에도 event 가 떠서 더 잦았다.
     ⇒ 마지막 입력 뒤 300ms 조용할 때 한 번만 그린다. Enter 는 즉시. */
var _somFindT=null;
function somFindLater(){ if(_somFindT) clearTimeout(_somFindT); _somFindT=setTimeout(function(){ _somFindT=null; somRender(); }, 300); }
function somFindNow(){ if(_somFindT){ clearTimeout(_somFindT); _somFindT=null; } somRender(); }
/* 화면에 그려진 격자 — 셀 클릭·엑셀이 다시 만들지 않고 이걸 쓴다(실측 somBuild 84ms).
   지금 표에 보이는 것과 같은 격자라 오히려 어긋날 일이 없다. */
var _somM=null, _somTiming='', _somPick='';
/* ★★열 가상화 (2026-09-04 「그린 다음에도 한참 있다가 클릭됨」) —
     열 2,415 × 줄 11 = 셀 26,000 을 한꺼번에 DOM 에 두면 그리기(1.2초)보다 <그 뒤>가 문제였다 : 브라우저가 접근성 트리·
     확장 프로그램 스캔·합성 레이어를 3만 셀에 대해 마저 처리하는 동안 화면이 몇 초씩 안 눌렸다(사용자 크롬 실측 — 내장 브라우저엔 없음).
     ⇒ DOM 에는 <보이는 열 + 좌우 여유 BUF 열>만 두고, 나머지 폭은 빈 칸(spacer) 하나로 채운다. 표 전체 폭·스크롤바는 종전과 같고
       옆으로 밀면 scroll 이벤트에서 창을 옮겨 다시 그린다(셀 ~700개라 수 ms). 고정칸(년월·합계)·2단 머리·클릭·엑셀 동작은 그대로. */
var COLW=112, BUF=20, _somRS=-1, _somRE=-1;
/* ── 정산서만 오고 발주현황표가 없는 날 (2026-11-24 사용자 「정산서만 오고 발주현황표 누락이네요」 → 「메시지 처리」) ──
     서버 selectSettleNoPoDays = 정산서 줄 중 같은 납기일자·같은 품목의 발주현황표 줄(같은 발주번호 또는 같은 출고장)이 없는 것 — 이 표의 「(정산서·발주없음)」 줄과 같은 규칙.
     · dayMissing='Y' = 그날 그 물류센터 발주현황표가 «통째로» 없다 → 굵게, 날짜별로 센터를 모아 적는다(2026-09-21 평택·용인·오산…). 발주현황표를 올리면 점포로 나뉜다.
     · 'N' = 발주현황표는 있는데 그 품목만 없다(거의 날마다 한두 줄) → 건수만 요약하고 [펼치기]로 목록.
     옛 서버(noPoDays 없음)면 아무것도 안 띄운다. 검색어가 있으면 표에 보이는 품목만(같은 날 이어서). */
var _npoOpen=false;
/* ★「그 품목만 없는」 줄·목록은 뺐다 (2026-11-24 사용자 「발주현황표 대비 정산서 누락 조회화면 구성 · 이미지 화면처럼은 제거」) —
     대부분 같은 삼성 품목이 두 자료에서 다른 상품코드로 저장된 것이라(올해 432줄 중 407) 여기서 날짜만 늘어놓아서는 쓸모가 없었다.
     그 일은 새 화면 「정산서 누락 조회」(매출 관리)가 원인별로 맡는다. 여기는 «발주현황표가 통째로 없는 날» 한 줄만 + 그 화면으로 가는 링크. */
function npoPaint(list){
  var box=document.getElementById('npo'); if(!box) return;
  list=list||[];
  var q=((document.getElementById('q')||{}).value||'').trim(), byQ=!!q;
  if(byQ){ var vis={}; ((_somM&&_somM.cols)||[]).forEach(function(c){ vis[String(c.cd)]=1; }); list=list.filter(function(r){ return vis[String(r.prodCd)]; }); }
  var agg={}, Y=[]; list.forEach(function(r){ if(r.dayMissing!=='Y') return; var k=r.dlvDt+'|'+r.dcCd; var x=agg[k]; if(!x){ x=agg[k]={ dlvDt:r.dlvDt, dcCd:r.dcCd, dcNm:r.dcNm, lineCnt:0, qty:0 }; Y.push(x); } x.lineCnt+=Number(r.lineCnt)||0; x.qty+=Number(r.qty)||0; });
  if(!Y.length){ box.hidden=true; box.innerHTML=''; return; }
  var d10=function(v){ v=String(v||''); return v.length===8 ? v.slice(0,4)+'-'+v.slice(4,6)+'-'+v.slice(6,8) : v; };
  var md=function(v){ v=String(v||''); return v.length===8 ? (+v.slice(4,6))+'/'+(+v.slice(6,8)) : v; };
  var nf=function(v){ var x=Number(v)||0; return (Math.round(x*10)/10).toLocaleString(); };
  var sum=function(a,k){ return a.reduce(function(t,r){ return t+(Number(r[k])||0); },0); };
  var by={}, ord=[]; Y.forEach(function(r){ var k=String(r.dlvDt); if(!by[k]){ by[k]=[]; ord.push(k); } by[k].push(r.dcNm||r.dcCd); });
  var h='⚠️ <b>발주현황표가 없는 날 '+Y.length+'곳</b> ('+esc(md(Y[0].dlvDt)+' '+(Y[0].dcNm||Y[0].dcCd))+(Y.length>1?' 외':'')+') — 그날 정산서는 점포를 몰라 「(정산서·발주없음)」';
  if(byQ) h+=' <span style="color:#8a7a5a">(검색 품목 기준)</span>';
  /* [자세히]·[정산서 누락 조회 →] 링크는 뺐다 (2026-11-24 사용자 「여기에서는 제거」 — 정산서 누락 조회가 매출 관리의 별도 메뉴가 됐다).
     날짜·센터 목록은 마우스를 올리면(title) 보인다. npoGo 는 쓰는 곳이 없지만 링크를 되살릴 때를 위해 남겨 둔다. */
  box.className='npo'; box.innerHTML=h; box.hidden=false;
  box.title=ord.map(function(k){ return d10(k)+' '+by[k].join('·'); }).join(String.fromCharCode(10))+String.fromCharCode(10)+'— 정산서 '+sum(Y,'lineCnt').toLocaleString()+'줄 · 수량 '+nf(sum(Y,'qty'))+'. 그날 그 센터 발주현황표를 올리면 점포로 나뉩니다(재고 수량은 이미 맞음).';
}
/* 「정산서 누락 조회 →」 — 셸의 그 메뉴를 누르고, 이 화면의 기간을 넘긴다(그 화면이 열리며 받아 간다) */
function npoGo(){
  var P=window.parent; if(!P || P===window){ return; }
  try{ P.konetSettleGapRange={ fr:((document.getElementById('frDt')||{}).value||'').replace(/-/g,''), to:((document.getElementById('toDt')||{}).value||'').replace(/-/g,''), tab:'S' }; }catch(e){}
  var a=P.document.querySelector('a.mi[data-key="settleGap"]'); if(a) a.click();
  try{ var f=P.document.getElementById('if-settleGap'); if(f && f.contentWindow && typeof f.contentWindow.konetShown==='function') f.contentWindow.konetShown(); }catch(e){}
}
function somRender(){
  if(!RAW) return;
  var m=_somM=somBuild(), card=document.getElementById('card');
  _somRS=-1; _somRE=-1;
  if(!m.cols.length){ card.innerHTML='<div class="empty">해당 기간에 출고가 없습니다.</div>'; document.getElementById('cnt').textContent='-'; npoPaint(RAW.noPoDays); return; }
  var grand=0; m.yord.forEach(function(ym){ grand+=m.yms[ym]; }); m.grand=grand;
  /* 현재고 합계는 «마이너스 품목을 빼고» 더한다 (2026-11-26 사용자 「현재고 합계에 마이너스는 계산하지 말게」 — 마이너스는 오류 재고라 남은 재고를 깎아 보이게 했다).
       칸마다의 마이너스 숫자(빨강)는 그대로 보인다. 뺀 품목 수·합은 stkNeg·stkNegSum 으로 — 합계 칸 툴팁에 적는다. 엑셀(somExcel)도 같은 규칙. */
  var stkTot=0, stkNeg=0, stkNegSum=0, seen={}; m.cols.forEach(function(c){ var v=m.stock[c.cd]; if(v!=null && !seen[c.cd]){ seen[c.cd]=1; if(v>0) stkTot+=v; else if(v<0){ stkNeg++; stkNegSum+=v; } } });
  m.stkTot=stkTot; m.stkNeg=stkNeg; m.stkNegSum=stkNegSum; m.stkAny=Object.keys(seen).length>0;
  somPaint(true);
  document.getElementById('cnt').innerHTML='사업장 <b>'+num(m.gord.filter(function(k){ return k!=='#ALL'; }).length)+'</b>곳 · 품목 <b>'+num(m.nprod)+'</b>종 · <b>'+num(m.yord.length)+'</b>개월 · 기간 출고 <b>'+num(grand)+'</b>'
    /* 서브코드로 쳤을 때 «무엇으로 찾았는지» 밝힌다 — 친 글자는 그대로 두므로 이 줄이 없으면 사람이 알 길이 없다 */
    + (_somVia ? ' · <span style="color:#0e6657;font-weight:700">'+esc(_somVia)+'</span> <span style="color:#8a98a8">로 찾았습니다(매칭코드)</span>' : '');
  somFit();
  npoPaint(RAW.noPoDays);   /* 알림 줄도 표와 같은 품목으로 (2026-11-24 「검색한 품목에 해당하는 날만」) */
}
/* 지금 보이는 열 범위 [vs,ve) — 고정칸 240px 뒤부터 */
function somVis(){
  var card=document.getElementById('card'), n=_somM.cols.length;
  var sl=card.scrollLeft, w=card.clientWidth||1200;
  var vs=Math.max(0, Math.floor((sl-240)/COLW)), ve=Math.min(n, Math.ceil((sl+w-240)/COLW)+1);
  return {vs:vs, ve:Math.max(ve, Math.min(n, vs+1))};
}
/* 창 [rs,re) 를 그린다 — force 가 아니면 보이는 범위가 그려진 창 안에 있을 때 건너뛴다 */
function somPaint(force){
  var m=_somM; if(!m || !m.cols.length) return;
  var card=document.getElementById('card'), n=m.cols.length, v=somVis();
  if(!force && v.vs>=_somRS && v.ve<=_somRE) return;
  var rs=Math.max(0, v.vs-BUF), re=Math.min(n, v.ve+BUF);
  _somRS=rs; _somRE=re;
  var cols=m.cols.slice(rs, re), lw=rs*COLW, rw=(n-re)*COLW;
  var spL = lw>0, spR = rw>0;
  /* ★표 폭을 명시해야 table-layout:fixed 가 살아 colgroup 폭(빈 칸 포함)이 그대로 먹는다 — width:auto 면 자동 레이아웃으로 돌아가 빈 칸이 0 이 된다 */
  var h='<table class="mx" style="width:'+(240+n*COLW)+'px"><colgroup><col style="width:150px"><col style="width:90px">'+(spL?'<col style="width:'+lw+'px">':'')
       +new Array(cols.length+1).join('<col style="width:'+COLW+'px">')+(spR?'<col style="width:'+rw+'px">':'')+'</colgroup>';
  /* 머리 1단 = 사업장(창 안에 든 열 수만큼 colspan) */
  h+='<thead><tr class="r1"><th class="cn">년월 / 사업장</th><th class="rt">합계</th>'+(spL?'<th class="sp"></th>':'');
  var i=0; while(i<cols.length){ var gk=cols[i].g, j=i; while(j<cols.length && cols[j].g===gk) j++; var g=m.grp[gk];
    h+='<th class="gh'+(cols[i].first?' gs':'')+(gk==='#ALL'?' al':'')+'" colspan="'+(j-i)+'" title="'+esc(g.nm)+(g.via?' — 사업장이 없는 출고(DC 입고)라, 사업장 이름으로 걸러도 걸러진 품목의 것은 함께 보여 줍니다':'')+(g.mix?' — 매칭 이름이 없는 매칭코드라 여러 사업장이 이 한 칸에 모여 있습니다. 칸을 누르면 아래에 사업장별 내역이 나옵니다':'')+(g.dcTot?' — 이 사업장 품목의 DC 입고(물류센터로 나간 출고) '+num(g.dcTot)+'개가 같은 칸에 들어 있습니다. 칸을 누르면 아래 출고내역에 DC 줄이 따로 표시됩니다':'')+'"><span class="gl">'+esc(g.nm)+'<small>'+num(g.iord.length)+'품목 · '+num(g.tot)+(g.via?' · 걸러진 품목의 DC':'')+(g.dcTot?' · DC 입고 '+num(g.dcTot)+' 포함':'')+(g.mix?(g.nm===g.key?' · 여러 사업장':' · 매칭코드 '+esc(g.key)):'')+'</small></span></th>'; i=j; }
  h+=(spR?'<th class="sp"></th>':'')+'</tr><tr class="r2"><th class="cn">품목</th><th class="rt"></th>'+(spL?'<th class="sp"></th>':'');
  cols.forEach(function(c){ var it=m.grp[c.g].items[c.cd];
    h+='<th class="it'+(c.first?' gs':'')+(c.g==='#ALL'?' al':'')+'" data-pcd="'+esc(c.cd)+'" title="'+esc(c.cd+' '+it.nm)+((m.grp[c.g].dc && m.grp[c.g].dc[c.cd])?' — DC 입고 '+num(m.grp[c.g].dc[c.cd].tot)+' 포함':'')+' — 누르면 상품 정보"><span class="cd">'+esc(c.cd)+'</span><span class="nm">'+esc(shortNm(it.nm, m.grp[c.g].nm))+'</span></th>'; });   /* data-pcd = 상품 정보 창 (2026-11-05) */
  h+=(spR?'<th class="sp"></th>':'')+'</tr></thead><tbody>';
  var L=spL?'<td class="sp"></td>':'', R=spR?'<td class="sp"></td>':'';
  function cell(cls, ym, c, txt){ var k=ym+'|'+c.g+'|'+c.cd; return '<td class="'+cls+(c.first?' gs':'')+(c.g==='#ALL'?' al':'')+(_somPick===k?' pick':'')+'" data-ym="'+esc(ym)+'" data-g="'+esc(c.g)+'" data-cd="'+esc(c.cd)+'">'+txt+'</td>'; }
  /* ① 현재고 */
  /* 현재고 = 끝날짜가 지난 날짜면 그날까지(2026-11-04 — 이름에 그 날짜를 붙인다) · 오늘이거나 그 뒤면 «지금 재고»(원장 전체, 2026-11-22 「재고가 없는데 1로 나옴」
       — 내일 납기분이 이미 올라와 재고에서 빠져 있는데 «오늘까지»로 세면 품목별재고현황과 숫자가 달랐다). 어느 쪽인지는 서버가 stockAsOf 로 알려 준다
       (그날까지면 yyyymmdd · 지금 재고면 빈 글자 · 옛 서버면 칸이 없다 = 종전 이름표) */
  var _stkTo=((document.getElementById('toDt')||{}).value||'').slice(5);   // mm-dd
  var _stkAs=(RAW && RAW.stockAsOf!==undefined) ? String(RAW.stockAsOf||'') : null;
  if(_stkAs!==null) _stkTo=_stkAs ? (_stkAs.slice(4,6)+'-'+_stkAs.slice(6,8)) : '';
  var _stkLab=(_stkAs==='') ? '지금' : (_stkTo ? (_stkTo+' 기준') : '품목');
  var _stkTip=(_stkAs==='') ? '지금 재고 — 원장 전체(품목별재고현황과 같은 숫자). 내일 이후 납기분도 이미 올라와 있으면 빠져 있습니다. 끝날짜를 지난 날짜로 고르면 그날까지의 재고'
                            : '기간 끝날짜(납기일자)까지 반영한 품목 재고 — 그 뒤 날짜의 출고는 빼지 않습니다. 끝날짜가 오늘이거나 그 뒤면 지금 재고';
  h+='<tr class="stk"><td class="cn" title="'+_stkTip+'">현재고 <small style="font-weight:400;color:#6b7a89">('+_stkLab+')</small></td><td class="rt"'+(m.stkNeg?' title="마이너스 재고 '+num(m.stkNeg)+'품목('+num(m.stkNegSum)+')은 합계에서 뺐습니다 — 칸마다의 빨간 숫자는 그대로"':'')+'>'+(m.stkAny?num(m.stkTot):'')+'</td>'+L;
  cols.forEach(function(c){ var v=m.stock[c.cd]; h+= (v==null) ? '<td class="none'+(c.first?' gs':'')+'"></td>' : cell(v<0?'neg':'', '', c, num(v)); });
  h+=R+'</tr>';
  if(_somHq){   /* 본사 재고 줄 (2026-12-17) — 얇게 */
    h+='<tr class="stkhq"><td class="cn" title="본사 창고('+esc(_somHqNm)+') 재고 — 현재고와 같은 기준일. 현재고는 전 창고 합">└ 본사 <small style="font-weight:400;color:#6b7a89">('+esc(_somHqNm||'본사')+')</small></td><td class="rt">'+num(somHqTot(m))+'</td>'+L;
    cols.forEach(function(c){ if(m.stock[c.cd]==null){ h+='<td class="none'+(c.first?' gs':'')+'"></td>'; return; } var v=Math.round(_somHq[c.cd]||0); h+='<td class="'+(v<0?'neg':(v===0?'z':''))+(c.first?' gs':'')+(c.g==='#ALL'?' al':'')+'">'+num(v)+'</td>'; });
    h+=R+'</tr>';
  }
  /* ② 년월 줄 */
  m.yord.forEach(function(ym){
    h+='<tr><td class="cn">'+ymLabel(ym)+'</td><td class="rt">'+num(m.yms[ym])+'</td>'+L;
    cols.forEach(function(c){ var v=m.cell[ym+'|'+c.g+'|'+c.cd]; h+= (v>0) ? cell('n', ym, c, num(v)) : '<td class="none'+(c.first?' gs':'')+'"></td>'; });
    h+=R+'</tr>';
  });
  /* ③ 기간 합계 */
  h+='<tr class="sum"><td class="cn">기간 합계</td><td class="rt">'+num(m.grand)+'</td>'+L;
  cols.forEach(function(c){ h+=cell('', '', c, num(m.grp[c.g].items[c.cd].tot)); });
  h+=R+'</tr></tbody></table>';
  var sl=card.scrollLeft, st=card.scrollTop;
  card.innerHTML=h;
  if(card.scrollLeft!==sl) card.scrollLeft=sl; if(card.scrollTop!==st) card.scrollTop=st;   /* innerHTML 교체로 스크롤이 튀지 않게 */
}
/* 옆으로 밀면 창을 옮긴다 — 한 프레임에 한 번 */
(function(){ var card=document.getElementById('card'), t=null;
  card.addEventListener('scroll', function(){ if(t) return; t=requestAnimationFrame(function(){ t=null; somPaint(false); }); });
  window.addEventListener('resize', function(){ if(_somM) somPaint(false); });
})();
/* ── 셀 클릭 → 하단 출고내역·입고내역 (2026-09-03 요청) ──
   · 월 셀 = 그 달, 현재고·기간합계 셀 = 조회 기간 전체. 사업장은 그 열의 사업장(매칭명) 하나.
   · 출고내역 = /prod/stockOutDetail.do (통합 원천: 정산서 있는 날은 정산서, 없으면 발주현황표(DC 발주 포함) + 토더·대상 발주(늘) + 판매전표 — 표와 같은 규칙, 2026-10-26)
   · 입고내역 = 같은 응답의 수불원장(ledger)에서 출고(O)가 아닌 행(입고 I·반품 R·조정 A)을 년월로 걸러 보여 준다 */
/* ── 품목 머리글 클릭 → 상품 정보 창 (2026-11-05) ──
   상품코드등록으로 건너가지 않고 여기서 본다 : 코드·상품명·규격·제조사·유형·과세·입수·입고가·판매가·도매가·적정재고·거래처·바코드·거래중지·매칭코드·현재고.
   자료 = /prod/prodList.do (findData=코드, 정확히 같은 코드만) — 한 번 받은 코드는 보관. 매칭코드 = 이 화면의 별칭표(_somAlias)를 거꾸로 */
var _spiCache={}, _spiCd='';
/* 상품 사진 칸 — 작은 그림(300px)을 칸 높이에 맞춰 보여 준다. 사진 정보가 늦게 오면 prod-photo-view.js 의 paint 가 data-ppc 칸에 끼워 넣는다 */
var SPI_PH_ST='width:auto;height:auto;max-width:100%;max-height:100%;margin:0;object-fit:contain;border:0;border-radius:0';
function spiPhHtml(cd){ return '<div class="spi-ph" data-ppc="'+esc(cd)+'" data-pps="'+SPI_PH_ST+'">'+(window.ppvThumb?window.ppvThumb(cd, SPI_PH_ST):'')+'</div>'; }
/* 사진 칸만큼 창이 길어져 화면 아래로 넘치면 위로 올린다 */
function spiFit(){ var pop=document.getElementById('somProdPop'); if(!pop||pop.style.display!=='block') return; var hh=pop.offsetHeight, t=parseFloat(pop.style.top)||0; if(t+hh>window.innerHeight-8) pop.style.top=Math.max(8, window.innerHeight-hh-8)+'px'; }
function spiN(v){ return Number(String(v==null?'':v).replace(/,/g,''))||0; }
function spiD8(d){ d=''+(d||''); return /^\d{8}$/.test(d)?(d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8)):d; }
function somProdInfo(cd, anchor){
  cd=String(cd||''); if(!cd) return;
  var pop=document.getElementById('somProdPop'); if(!pop){ pop=document.createElement('div'); pop.id='somProdPop'; document.body.appendChild(pop); }
  var r=anchor?anchor.getBoundingClientRect():{left:200,bottom:120,right:300};
  var left=Math.min(Math.max(8, r.left), window.innerWidth-420), top=Math.min(r.bottom+6, window.innerHeight-320);
  pop.style.left=left+'px'; pop.style.top=top+'px'; pop.style.display='block'; _spiCd=cd;
  var paint=function(p){
    if(_spiCd!==cd) return;
    var stk=null; ((RAW&&RAW.stock)||[]).forEach(function(s){ if(String(s.prodCd)===cd) stk=s.curQty; });
    var exts=[]; if(_somAlias){ for(var k in _somAlias){ if(String(_somAlias[k])===cd) exts.push(k); } }
    var row=function(l,v,cls){ return '<tr><th>'+l+'</th><td'+(cls?' class="'+cls+'"':'')+'>'+(v==null||v===''?'<span class="dim">—</span>':v)+'</td></tr>'; };
    var h='<div class="spi-hd"><b>'+esc(cd)+'</b> '+(p?esc(p.prodNm||''):'<span style="color:#a6241c">상품마스터에 없는 코드</span>')+'<span class="spi-x" onclick="somProdClose()" title="닫기">✕</span></div>';
    h+=spiPhHtml(cd);
    if(p){
      h+='<table class="spi">'
        +row('규격', esc(p.spec||''))+row('제조사', esc(p.makerNm||''))+row('유형', esc(p.typeNm||''))+row('과세', esc(p.taxGb||''))
        +row('입수', spiN(p.packQty)?num(p.packQty):'')+row('입고가 / 판매가 / 도매가', (spiN(p.inPrice)?num(p.inPrice):'—')+' / '+(spiN(p.salePrice)?num(p.salePrice):'—')+' / '+(spiN(p.wholePrice)?num(p.wholePrice):'—'),'r')
        +row('현재고 / 적정', (stk==null?'—':num(stk))+' / '+(spiN(p.safeStock)?num(p.safeStock):'—')+(stk!=null&&spiN(p.safeStock)&&spiN(stk)<spiN(p.safeStock)?' <b style="color:#a6241c">적정 미달</b>':''),'r')
        +row('거래처', esc(p.vendorNm||''))+row('바코드', esc([p.unitBarcode,p.boxBarcode].filter(Boolean).join(' / ')))
        +row('거래중지', p.stopYn==='Y'?('<b style="color:#a6241c">중지</b> '+esc(spiD8(p.stopFrDt)||'')+(p.stopMemo?' · '+esc(p.stopMemo):'')):'정상')
        +row('매칭코드 '+(exts.length?exts.length+'개':''), exts.length?exts.map(esc).join(', '):'')
        +'</table>';
    }
    h+='<div class="spi-ft"><button class="btn" onclick="somProdGo(\''+esc(cd)+'\')" title="상품코드등록 화면을 엽니다(코드는 복사해 둡니다)">상품코드등록 열기</button><span class="dim" style="font-size:11.5px">다른 머리글 누르면 바뀜 · ESC 닫기</span></div>';
    pop.innerHTML=h; spiFit();
  };
  if(window.ppvLoad){ try{ window.ppvLoad().then(function(){ if(_spiCd===cd) spiFit(); }); }catch(e){} }   /* 사진 정보 — 3초 안에 또 부르면 그대로 쓴다 */
  if(_spiCache[cd]!==undefined){ paint(_spiCache[cd]); return; }
  pop.innerHTML='<div class="spi-hd"><b>'+esc(cd)+'</b> <span class="dim">상품 정보 조회 중…</span><span class="spi-x" onclick="somProdClose()">✕</span></div>';
  fetch(CTX+'/prod/prodList.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'findData='+encodeURIComponent(cd) })
    .then(function(r){ return r.json(); })
    .then(function(j){ var p=null; ((j&&j.data)||[]).forEach(function(o){ if(String(o.prodCd)===cd) p=o; }); _spiCache[cd]=p; paint(p); })
    .catch(function(e){ pop.innerHTML='<div class="spi-hd"><b>'+esc(cd)+'</b> <span style="color:#a6241c">조회 실패 : '+esc(e.message)+'</span><span class="spi-x" onclick="somProdClose()">✕</span></div>'; });
}
function somProdClose(){ var pop=document.getElementById('somProdPop'); if(pop) pop.style.display='none'; _spiCd=''; }
/* [상품코드등록 열기] — 그 코드로 검색된 채 연다 (2026-11-05 「해당 코드 자동 가져가서 검색되게」) :
   처음 뜨는 화면은 localStorage(konetProdcdQ)로, 이미 떠 있는 화면은 postMessage(konetProdcdFind)로 넘긴다(prodcd.jsp pcTakeQ) */
function somProdGo(cd){ somProdClose();
  try{ localStorage.setItem('konetProdcdQ', cd); }catch(e){}
  try{ var a=parent.document.querySelector('.logi-side a.mi[data-key="prodcd"]'); if(a){ a.click();
      var f=parent.document.getElementById('if-prodcd'); if(f&&f.contentWindow){ var send=function(){ try{ f.contentWindow.postMessage({type:'konetProdcdFind', q:cd}, '*'); }catch(e){} }; send(); setTimeout(send, 800); }
      return; } }catch(e){}
  window.open(CTX+'/prod/prodcd.do','_blank'); }
document.addEventListener('keydown', function(e){ if(e.key==='Escape') somProdClose(); });
document.addEventListener('mousedown', function(e){ var pop=document.getElementById('somProdPop'); if(!pop||pop.style.display!=='block') return; if(pop.contains(e.target)) return; if(e.target.closest&&(e.target.closest('th.it[data-pcd]')||e.target.closest('#ppvOv'))) return; somProdClose(); });
var DTL_LAST=null, _dtlCache={};   /* 셀별 출고·입고내역 응답 보관 (2026-11-05 속도) */
document.getElementById('card').addEventListener('click', function(ev){
  var th=ev.target.closest ? ev.target.closest('th.it[data-pcd]') : null; if(th){ somProdInfo(th.getAttribute('data-pcd'), th); return; }   /* 품목 머리글 → 상품 정보 창 (2026-11-05) */
  var td=ev.target.closest ? ev.target.closest('td[data-cd]') : null; if(!td || !RAW) return;
  var m=_somM||somBuild(), g=m.grp[td.getAttribute('data-g')]; if(!g) return;
  var it=g.items[td.getAttribute('data-cd')]; if(!it) return;
  var prev=document.querySelector('table.mx td.pick'); if(prev) prev.classList.remove('pick'); td.classList.add('pick');
  _somPick=(td.getAttribute('data-ym')||'')+'|'+td.getAttribute('data-g')+'|'+td.getAttribute('data-cd');
  somDetail({ ym:td.getAttribute('data-ym')||'', g:g, it:it });
});
function somDetail(sel){
  DTL_LAST=sel;
  var fr=document.getElementById('frDt').value.replace(/-/g,''), to=document.getElementById('toDt').value.replace(/-/g,'');
  var box=document.getElementById('dtl'); box.style.display='block';
  document.getElementById('dtlHead').innerHTML='② <b>'+(sel.ym?ymLabel(sel.ym):(dt8(fr)+' ~ '+dt8(to)))+'</b> · 사업장 <b>'+esc(sel.g.nm)+'</b>'+(sel.g.key.charAt(0)==='~'?'':' <span style="color:#6b7a89;font-weight:600">'+(sel.g.key.indexOf('STRX:')===0?'[판매전표 거래처 '+esc(sel.g.key.slice(5))+']':'[매칭코드 '+esc(sel.g.key)+']')+'</span>')+((sel.g.dc && sel.g.dc[sel.it.cd])?' <span class="dcb" title="이 칸에는 DC 입고(물류센터로 나간 출고)가 합쳐져 있습니다 — 아래 출고내역에서 DC 줄을 따로 표시합니다">+ '+esc(Object.keys(sel.g.dc[sel.it.cd].names).join(' · '))+'</span>':'')
    +' · 품목 <b>'+esc(sel.it.cd)+'</b> '+esc(sel.it.nm)
    +(function(){ var v=(_somM && _somM.stock) ? _somM.stock[sel.it.cd] : null; if(v==null) return ''; v=Math.round(v); return ' <span class="led-tot" style="display:inline-block;margin-left:8px;padding:0 8px;border-radius:10px;background:#fff6dd;border:1px solid #e3c26a;color:#7a5200;font-size:12px;font-weight:700;white-space:nowrap" title="전체 재고(모든 창고) — 위 표 「현재고」 줄과 같은 값">전체 재고 <b style="color:'+(v<0?'#c0392b':'#7a5200')+'">'+num(v)+'</b></span>'; })()   /* (2026-12-17) */
    +(_somHq ? ' <span class="led-hq" style="display:inline-block;margin-left:4px;padding:0 8px;border-radius:10px;background:#e8f1fb;border:1px solid #b9d2ee;color:#1b4f86;font-size:12px;font-weight:700;white-space:nowrap" title="본사 창고('+esc(_somHqNm)+') 재고 — 위 표 「└ 본사」 줄과 같은 값">본사 재고 <b style="color:'+(Math.round(_somHq[sel.it.cd]||0)<0?'#c0392b':'#1b4f86')+'">'+num(Math.round(_somHq[sel.it.cd]||0))+'</b></span>' : '')   /* (2026-12-17) */
    +'<button class="x" onclick="somDetailClose()">✕ 닫기</button>';
  document.getElementById('dtlOut').innerHTML=qprog('출고내역을 조회하는 중…'); document.getElementById('dtlIn').innerHTML=qprog('입고내역을 조회하는 중…');
  document.getElementById('dtlOutSum').textContent=''; document.getElementById('dtlInSum').textContent='';
  var gk=sel.g.key, body='ym='+encodeURIComponent(sel.ym)+'&frDt='+fr+'&toDt='+to+'&prodCd='+encodeURIComponent(sel.it.cd)+'&prodSeq='+encodeURIComponent(sel.it.seq||'')
    +(gk==='#ALL' ? '' : (gk.charAt(0)==='~' ? '&bizNm='+encodeURIComponent(sel.g.nm) : '&bizKey='+encodeURIComponent(gk)));   /* ■ 품목 합계 = 사업장 조건 없이 (2026-11-16) */
  /* ★같은 셀을 다시 누르면 서버에 안 묻고 바로 (2026-11-05 속도) — 조회 버튼을 누르면 비운다(somDetailCache). 응답은 그대로 두고 그리기만 다시 */
  /* ★이 칸에 DC 입고가 합쳐져 있으면(somBuild g.dc) 그 줄도 함께 받는다 (2026-12-03 「하단출고내역만 구분해서」) — DC 줄은 사업장 코드가 없어 매칭코드 조건으로는 안 온다.
       같은 주소를 «사업장 이름 = DC 입고(…)»로 한 번 더 불러 출고 줄에 붙이고(_dc), 납기일자 내림차순으로 다시 세운다. 입고내역 등 나머지는 첫 응답 그대로 */
  var dcN=(gk!=='#ALL' && gk.charAt(0)!=='~' && sel.g.dc && sel.g.dc[sel.it.cd]) ? Object.keys(sel.g.dc[sel.it.cd].names) : [];
  var base0='ym='+encodeURIComponent(sel.ym)+'&frDt='+fr+'&toDt='+to+'&prodCd='+encodeURIComponent(sel.it.cd)+'&prodSeq='+encodeURIComponent(sel.it.seq||'');
  if(dcN.length){
    var ckd=body+'|dc:'+dcN.join('|');
    if(_dtlCache[ckd]){ somDetailRender(sel, _dtlCache[ckd], fr, to); somFit(); box.scrollIntoView({behavior:'smooth', block:'nearest'}); return; }
    var post=function(b){ return fetch(CTX+'/prod/stockOutDetail.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:b }).then(function(r){ return r.json(); }); };
    Promise.all([post(body)].concat(dcN.map(function(nm){ return post(base0+'&bizNm='+encodeURIComponent(nm)); })))
      .then(function(a){ var j0=a[0]||{}, o=(j0.out||[]).slice(), i, jm={}, kk;
        for(i=1;i<a.length;i++) ((a[i]&&a[i].out)||[]).forEach(function(r){ r._dc=1; o.push(r); });
        o.sort(function(x,y){ return (''+(y.dlvDt||'')).localeCompare(''+(x.dlvDt||'')); });
        for(kk in j0) jm[kk]=j0[kk]; jm.out=o; _dtlCache[ckd]=jm;
        if(DTL_LAST!==sel) return; somDetailRender(sel, jm, fr, to); somFit(); box.scrollIntoView({behavior:'smooth', block:'nearest'}); })
      .catch(function(e){ document.getElementById('dtlOut').innerHTML='<div class="none">조회 실패: '+esc(e.message)+'</div>'; });
    return;
  }
  var ck=body; if(_dtlCache[ck]){ var jc=_dtlCache[ck]; somDetailRender(sel, jc, fr, to); somFit(); box.scrollIntoView({behavior:'smooth', block:'nearest'}); return; }
  fetch(CTX+'/prod/stockOutDetail.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:body })
    .then(function(r){ return r.json(); })
    .then(function(j){ _dtlCache[ck]=j||{}; if(DTL_LAST!==sel) return; somDetailRender(sel, j||{}, fr, to); somFit(); box.scrollIntoView({behavior:'smooth', block:'nearest'}); })
    .catch(function(e){ document.getElementById('dtlOut').innerHTML='<div class="none">조회 실패: '+esc(e.message)+'</div>'; });
}
function somDetailClose(){ DTL_LAST=null; _somPick=''; document.getElementById('dtl').style.display='none'; var p=document.querySelector('table.mx td.pick'); if(p) p.classList.remove('pick'); somFit(); }
function dt8(d){ d=''+(d||''); return /^\d{8}$/.test(d) ? (d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8)) : d; }
/* 원천 칸 색·표 (2026-10-26) — 정산서 📄 파랑 · 판매전표 🧾 갈색 · 토더·대상 발주 🏷 보라 · 발주현황표/DC 발주 회색 */
function srcCls(s){ return s==='정산서'?'src-s':((''+s).indexOf('판매전표')===0?'src-t':((s==='토더 발주'||s==='대상 발주'||s==='동원홈푸드 발주')?'src-d':'src-o')); }   // 「판매전표(대상)」도 판매전표 색
function srcIco(s){ return s==='정산서'?'📄 ':((''+s).indexOf('판매전표')===0?'🧾 ':((s==='토더 발주'||s==='대상 발주'||s==='동원홈푸드 발주')?'🏷 ':'')); }
/* ★입고내역 맨 위 «승인 대기» 줄 (2026-11-22 사용자 「월별 출고현황 입고내역에도 승인 대기 줄 보이게 해줘」 — 품목별재고현황 ② 수불 내역(logi-oh.js stkLedPend)과 같은 규칙).
     직원이 재고 일괄조정에서 저장한 것은 관리자가 승인해야 원장에 조정 줄이 생긴다 — 그 사이 대기 중인 요청(/prod/stockAdjReqList.do pendOnly=Y)에서
     이 품목의 줄을 꺼내 입고내역 표 맨 위에 보인다. 요청의 조정 줄(payload JSON)은 화면이 푼다 · 품목 = prodSeq 또는 품목코드 · 증감 0 은 뺀다.
     · 30초 동안은 받아 둔 것을 쓰고, 내용이 달라졌을 때만 열려 있는 내역을 다시 그린다. 못 읽으면(옛 서버·로그인 끊김) 줄 없이 종전 화면 — 60초 뒤 다시.
     · ★원장 줄이 아니다 — 머리의 「n건 · 합」과 위 표의 현재고에 안 들어간다(머리에 「승인 대기 n건」만 덧붙인다). 고른 달과 상관없이 보인다(지금 걸려 있는 요청이라서). */
var _somPend={ t:0, list:null, busy:false, sig:'[]' }, _somDtlArgs=null;
function somPendLoad(){
  if(_somPend.busy) return;
  if(_somPend.list && (Date.now()-_somPend.t) < 30000) return;
  _somPend.busy=true;
  var done=function(list, wait){
    var sig=JSON.stringify(list.map(function(q){ return [q.reqSeq, q.payload]; })), chg=(sig!==_somPend.sig);
    _somPend.list=list; _somPend.sig=sig; _somPend.busy=false; _somPend.t=Date.now()+(wait ? 30000 : 0);
    var a=_somDtlArgs; if(chg && a && DTL_LAST===a.sel){ try{ somDetailRender(a.sel, a.j, a.fr, a.to); somFit(); }catch(e){} }
  };
  try{
    fetch(CTX+'/prod/stockAdjReqList.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'pendOnly=Y' })
      .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
      .then(function(d){ if(!d || d.result!=='OK') throw new Error('x'); done((d.data||[]).filter(function(q){ return q && q.statGb==='P'; }), false); })
      .catch(function(){ done([], true); });
  }catch(e){ done([], true); }
}
function somPendRows(it){
  var o={ h:'', n:0 }; if(!it) return o;
  somPendLoad();
  (_somPend.list||[]).forEach(function(q){
    var its=[]; try{ its=JSON.parse(q.payload||'[]')||[]; }catch(e){ its=[]; }
    its.forEach(function(x){
      if(!x) return;
      var same=(it.seq && x.prodSeq!=null && String(x.prodSeq)===String(it.seq)) || (it.cd && String(x.prodCd||'')===String(it.cd));
      if(!same) return;
      var pk=(+x.packQty||0) < 1 ? 1 : (+x.packQty), bef=Math.round(+x.befQty||0), aft=Math.round((+x.aftBox||0)*pk+(+x.aftEa||0)), d=aft-bef;
      if(!d) return;
      var bg='background:#fff8e6;border-top:1px dashed #e0b24a;border-bottom:1px dashed #e0b24a';
      o.n++;
      o.h+='<tr class="pend" data-req="'+esc(q.reqSeq)+'" title="승인 대기 중인 재고 조정 요청 #'+esc(q.reqSeq)+' — 총괄관리자·부관리자가 승인하면 재고에 반영됩니다. 지금 현재고와 합계에는 들어 있지 않습니다.">'
        +'<td style="'+bg+'">'+dt8(String(q.baseDt||'').replace(/[^0-9]/g,''))+'</td>'
        +'<td style="'+bg+'"><span style="display:inline-block;padding:0 7px;border-radius:9px;background:#f6c453;color:#5c3d00;font-size:11.5px;font-weight:800;white-space:nowrap">⏳ 승인 대기</span></td>'
        +'<td class="r" style="'+bg+';color:#8a5a00;white-space:nowrap"><span style="display:inline-block;margin-right:8px;padding:0 7px;border-radius:9px;background:#fdecc4;color:#8a5a00;font-size:11.5px;font-weight:700;white-space:nowrap">전 '+num(bef)+' → 후 '+num(aft)+'</span>'
        +  '<span style="white-space:nowrap">(증감 '+(d>0?'+':'')+num(d)+')</span></td>'
        +'<td class="l" style="'+bg+'">'+esc(q.reqUserNm||q.reqUser||'')+'</td>'
        +'<td style="'+bg+'">요청 #'+esc(q.reqSeq)+'</td>'
        +'<td class="l" style="'+bg+'">'+esc(q.remark||'')+' <span style="color:#b06a00;font-weight:700;white-space:nowrap">· 아직 재고에 반영 안 됨</span></td></tr>';
    });
  });
  return o;
}
/* ★입고내역의 «삭제된 입고» 줄 — 지운 매입전표의 입고 (2026-11-25 사용자 그림 「여기도 삭제 표현해줘」 · 품목별재고현황 stkLedDel 과 같은 자료·같은 뜻).
     지운 전표의 입고는 원장에서 흔적 없이 빠진다 — 「조정으로 맞춘 재고가 왜 줄었나」를 이 화면으로는 알 수 없었다(1000736038 : 11-18 수정재고 412 뒤 11-22 에 250 입고 전표 삭제).
     자료 = /prod/prodDelPurchList.do (품목 하나 · 60초 캐시 · 내용이 달라졌을 때만 열려 있는 내역을 다시 그림 · 실패·옛 서버면 줄 없음).
     보이는 조건 = 고른 달(없으면 조회 기간)에 «매입일자» 또는 «지운 날»이 드는 것 — 11월 칸에서 11-22 에 지운 9월 전표가 보인다.
     ★원장 줄이 아니다 — 머리의 「n건 · 합」·현재고에 안 든다(머리에 「삭제된 입고 n건」만 덧붙인다). 승인 대기 줄 바로 밑에 그린다(6칸).
     최근 조정 «뒤에» 지운 것(삭제 시각 > 조정 저장 시각 · 매입일자 ≤ 조정 일자)은 빨간 「조정 뒤 삭제 — 그때 맞춘 재고가 n 줄었습니다」. 규칙을 바꾸면 logi-oh.js stkLedDel 과 같이. */
var _somDel={};   /* 품목코드 → { t, list, busy, sig } */
function somDelLoad(cd){
  var c=_somDel[cd] || (_somDel[cd]={ t:0, list:null, busy:false, sig:'[]' });
  if(c.busy) return;
  if(c.list && (Date.now()-c.t) < 60000) return;
  c.busy=true;
  var done=function(list, wait, sales, off){
    sales=sales||[];   /* 지운 판매전표의 출고 줄 (2026-11-25) — 같은 응답의 sales */
    off=off||[];       /* 살아 있는 전표인데 «재고 미적용»한 줄 (2026-11-26) — 같은 응답의 off */
    var sig=JSON.stringify(list.map(function(x){ return [x.purchSeq, x.qty, x.delDttm, x.keepYn]; }).concat(sales.map(function(x){ return ['S', x.saleSeq, x.qty, x.delDttm, x.keepYn]; })).concat(off.map(function(x){ return ['X', x.ledgerSeq, x.qty]; }))), chg=(sig!==c.sig) || !!c.cfChg; c.cfChg=false;   /* cfChg = 단추를 보일지(관리자) · 전표 전체 미적용 목록이 달라졌다 */
    c.list=list; c.sales=sales; c.off=off; c.sig=sig; c.busy=false; c.t=Date.now()+(wait ? 60000 : 0);
    var a=_somDtlArgs; if(chg && a && DTL_LAST===a.sel){ try{ somDetailRender(a.sel, a.j, a.fr, a.to); somFit(); }catch(e){} }
  };
  try{
    fetch(CTX+'/prod/prodDelPurchList.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'prodCd='+encodeURIComponent(cd) })
      .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
      .then(function(d){ if(typeof d==='string'){ d=JSON.parse(d); } if(!d || d.result!=='OK') throw new Error('x'); c.cfChg=somChkCfgSet(d); done(d.data||[], false, d.sales||[], d.off||[]); })
      .catch(function(){ done([], true); });
  }catch(e){ done([], true); }
}
/* ★이 화면에서 바로 [재고 미적용]/[재고 적용] (2026-11-26 사용자 「여기에서 품목별재고현황/월별출고현황 재고 적용, 재고미적용 기능 추가해줘(여기서하면 직관적 일듯」 — 품목별재고현황(logi-oh.js stkLedAct)과 같은 규칙).
     단추·사유 창·처리 = 공용 /asset/js/stock-chk-act.js · 처리 = 재고 변동 확인과 같은 /prod/stockChkAct.do · 관리자에게만 보인다(prodDelPurchList 응답의 admin — 서버도 막는다).
     · 맨 위 「🗑 삭제된 입고·판매전표」 줄 = [재고 미적용] ↔ [재고 적용] · 회색 「재고 미적용」 줄(살아 있는 전표) = [재고 적용]
     · 입고내역의 손으로 넣은 전표 줄(PURCH · 판매 반품 SALE) · 출고내역의 판매전표 줄 = [재고 미적용] · 지운 전표를 되살려 둔 줄 = [재고 적용]
     · 그 품목만. 전표 전체를 미적용해 둔 전표는 [재고 적용] 도 전표 전체로. 끝나면 받아 둔 것을 버리고 표와 열려 있는 내역을 다시 조회한다. */
function somChkCfgSet(d){
  if(typeof window==='undefined') return false;
  var cf=window.stkChkCfg || (window.stkChkCfg={ ctx:'', admin:false, after:null });
  var was=(cf.admin ? 'A' : '')+JSON.stringify(cf.whole||[]);
  cf.admin=!!(d && d.admin==='Y'); cf.whole=(d && d.whole) || [];
  return was!==((cf.admin ? 'A' : '')+JSON.stringify(cf.whole));
}
function somChkB(o){ return (typeof window!=='undefined' && typeof window.stkChkBtn==='function') ? window.stkChkBtn(o) : ''; }
function somChkW(gb, seq){ return (typeof window!=='undefined' && typeof window.stkChkWhole==='function') ? window.stkChkWhole(gb, seq) : false; }
function somInAct(r, cd){   /* 입고내역의 원장 줄 */
  var g=''+(r.refGb||''), n=''+(r.refNo||''), q=(r.ioGb==='O') ? -(Number(r.qty)||0) : (Number(r.qty)||0);
  if(g==='PURCH' || g==='SALE') return somChkB({ act:'X', gb:g, no:n, cd:cd, q:q, nm:n });
  if(somKeepRow(r)){ var b=g.slice(0,g.length-1), i=n.indexOf('#'), sq=(i>0) ? n.slice(i+1) : '';
    return somChkB({ act:'U', gb:b, no:n, cd:(somChkW(b, sq) ? '' : cd), del:1, q:q, nm:(i>0 ? n.slice(0,i) : n) }); }
  return '';
}
function somOutAct(r, cd){  /* 출고내역의 판매전표 줄 — 근거번호는 ordNo(「일자-번호」) */
  var s=''+(r.src||''); if(s.indexOf('판매전표')!==0) return '';
  var n=''+(r.ordNo||''), q=-(Number(r.qty)||0); if(!n) return '';
  if(s.indexOf('삭제')<0) return somChkB({ act:'X', gb:'SALE', no:n, cd:cd, q:q, nm:n });
  var hit=null; ((_somDel[cd] && _somDel[cd].sales) || []).forEach(function(x){ if(!hit && x.keepYn==='Y' && (String(x.saleDt||'').replace(/[^0-9]/g,'').slice(0,8)+'-'+(x.saleNo||''))===n) hit=x; });
  return hit ? somChkB({ act:'U', gb:'SALE', seq:hit.saleSeq, cd:(somChkW('SALE', hit.saleSeq) ? '' : cd), del:1, q:q, nm:n }) : '';
}
(function(){ if(typeof window==='undefined') return; var cf=window.stkChkCfg || (window.stkChkCfg={ ctx:'', admin:false, after:null }); cf.ctx=CTX;
  cf.after=function(){ _somDel={}; _somRun={}; var s=DTL_LAST; try{ somLoad(); }catch(e){} if(s){ try{ somDetail(s); }catch(e){} } }; })();
function somDelRows(sel, fr, to, ledger){
  var o={ h:'', n:0 }, it=sel && sel.it; if(!it || !it.cd) return o;
  var cd=String(it.cd).trim(); somDelLoad(cd);
  var L=(_somDel[cd] && _somDel[cd].list) || []; if(!L.length) return o;
  var lastA=null; (ledger||[]).some(function(x){ if(x && x.ioGb==='A' && x.adjBef!=null && x.adjAft!=null){ lastA=x; return true; } return false; });
  var adjAt=(lastA && lastA.regDttm) ? String(lastA.regDttm) : '', adjDt=lastA ? String(lastA.trxDt||'').replace(/[^0-9]/g,'').slice(0,8) : '', fx=!!(lastA && lastA.adjFixYn==='Y');   /* fx = 최근 조정이 고정(🔒 · 2026-11-25) — 그 앞 날짜 전표를 지워도 현재고는 그대로 */
  var ym=String((sel && sel.ym)||''), inP=function(d8){ return !!d8 && (ym ? d8.slice(0,6)===ym : (d8>=fr && d8<=to)); };
  var bg='background:#f4f5f7;border-top:1px dashed #b9c0c9;border-bottom:1px dashed #b9c0c9;color:#6b7683';
  L.forEach(function(x){
    var q=Number(x.qty)||0; if(!q) return;
    var pd8=String(x.purchDt||'').replace(/[^0-9]/g,'').slice(0,8), del=String(x.delDttm||''), del8=del.replace(/[^0-9]/g,'').slice(0,8);
    if(!(inP(pd8) || inP(del8))) return;
    /* 재고 미적용(삭제를 재고에 적용 안 함 — 재고 변동 확인)이면 이 수량은 재고에 그대로 있다 : 파란 표 + 「재고에 그대로」 · 빨간 꼬리 없음 (2026-11-26 「재고미적용이면 표시도 틀려야함 월별재고도 마찬가지」) */
    var keep=(x.keepYn==='Y');
    var after=!keep && !!(adjAt && del && del > adjAt && adjDt && pd8 && pd8 <= adjDt && !(fx && pd8 < adjDt)), who=x.delUserNm || x.delUser || '';
    o.n++;
    o.h+='<tr class="del" data-purch="'+esc(x.purchSeq)+'" title="지운 매입전표 '+esc(dt8(pd8))+'-'+esc(x.purchNo||'')+' 의 입고 '+num(q)+' — '+esc(del.slice(0,16))+(keep ? ' 에 삭제됐지만 «재고 미적용»이라 재고에 그대로 있습니다(아래 그 날짜 입고 줄). 바꾸려면 재고 관리 ▸ 재고 변동 확인.' : ' 에 삭제돼 재고에서 빠졌습니다. 지금 현재고와 합계에는 들어 있지 않습니다.')
      +(after ? ' 최근 재고조정('+esc(adjAt.slice(0,16))+') 뒤에 지워, 그때 맞춘 재고가 '+num(q)+' 줄었습니다 — 재고 일괄조정으로 다시 맞추세요.' : '')+'">'
      +'<td style="'+bg+';white-space:nowrap">'+dt8(pd8)+'</td>'
      +'<td style="'+bg+'"><span style="display:inline-block;padding:0 7px;border-radius:9px;background:#e3e6ea;color:#55606c;font-size:11.5px;font-weight:800;white-space:nowrap">🗑 삭제된 입고</span>'+(keep ? '<span class="led-keep" style="display:inline-block;margin-left:3px;margin-right:4px;padding:0 6px;border-radius:9px;background:#e8f1fb;color:#1b4f86;border:1px solid #b9d2ee;font-size:11px;font-weight:800;white-space:nowrap">재고 미적용</span>' : '')+'</td>'
      +'<td class="r" style="'+bg+';white-space:nowrap">'+num(q)+'</td>'
      +'<td class="l" style="'+bg+'">'+esc(x.vendorNm||'')+'</td>'
      +'<td style="'+bg+'">PURCH '+esc(pd8+'-'+(x.purchNo||''))+'</td>'
      +'<td class="l" style="'+bg+'">'+esc(del.slice(5,16))+(who ? ' '+esc(who) : '')+(keep ? ' 삭제 — <b style="color:#1b4f86">재고 미적용 · 재고에 그대로</b>' : ' 삭제 — 재고에서 빠짐')
      +  (after ? ' <span class="led-delw" style="color:#c0392b;font-weight:700;white-space:nowrap">· 조정 뒤 삭제 — 그때 맞춘 재고가 '+num(q)+' 줄었습니다</span>' : '')
      +  somChkB({ act:(keep ? 'U' : 'X'), gb:'PURCH', seq:x.purchSeq, cd:((keep && somChkW('PURCH', x.purchSeq)) ? '' : cd), del:1, q:q, nm:pd8+'-'+(x.purchNo||'') })+'</td></tr>';
  });
  return o;
}
/* ★출고내역의 «삭제된 판매전표» 줄 (2026-11-25 사용자 「품목별재고, 월별재고에 판매등록 삭제는 상관없나요」 — logi-oh.js stkLedDel 의 판매 줄과 같은 자료·같은 뜻).
     판매전표를 지우면 그 출고가 원장에서 빠져 재고가 그만큼 «는다». 자료는 somDelLoad 가 받아 둔 같은 응답의 sales(품목 하나).
     보이는 조건 = 고른 달(없으면 조회 기간)에 «판매일자» 또는 «지운 날»이 드는 것 + 고른 사업장이 「품목 합계」이거나 그 거래처의 판매전표 열(STRX:거래처코드)일 때.
     ★원장 줄이 아니다 — 머리 합계·현재고에 안 든다(머리에 「삭제된 판매전표 n건」만). 출고내역 표 맨 위 8칸. */
function somDelSalesRows(sel, fr, to, ledger){
  var o={ h:'', n:0 }, it=sel && sel.it; if(!it || !it.cd) return o;
  var cd=String(it.cd).trim(); somDelLoad(cd);
  var L=(_somDel[cd] && _somDel[cd].sales) || []; if(!L.length) return o;
  var gk=String((sel.g && sel.g.key)||'#ALL');
  var lastA=null; (ledger||[]).some(function(x){ if(x && x.ioGb==='A' && x.adjBef!=null && x.adjAft!=null){ lastA=x; return true; } return false; });
  var adjAt=(lastA && lastA.regDttm) ? String(lastA.regDttm) : '', adjDt=lastA ? String(lastA.trxDt||'').replace(/[^0-9]/g,'').slice(0,8) : '', fx=!!(lastA && lastA.adjFixYn==='Y');   /* fx = 최근 조정이 고정(🔒 · 2026-11-25) — 그 앞 날짜 전표를 지워도 현재고는 그대로 */
  var ym=String((sel && sel.ym)||''), inP=function(d8){ return !!d8 && (ym ? d8.slice(0,6)===ym : (d8>=fr && d8<=to)); };
  var bg='background:#f4f5f7;border-top:1px dashed #b9c0c9;border-bottom:1px dashed #b9c0c9;color:#6b7683';
  L.forEach(function(x){
    var q=Number(x.qty)||0; if(!q) return;
    if(gk!=='#ALL' && gk!==('STRX:'+String(x.custCd||''))) return;
    var sd=String(x.saleDt||'').replace(/[^0-9]/g,'').slice(0,8), del=String(x.delDttm||''), del8=del.replace(/[^0-9]/g,'').slice(0,8);
    if(!(inP(sd) || inP(del8))) return;
    var keep=(x.keepYn==='Y');   /* 재고 미적용 — 지웠지만 출고(반품)가 재고에 그대로 (2026-11-26) */
    var back=q>0, aq=Math.abs(q), after=!keep && !!(adjAt && del && del > adjAt && adjDt && sd && sd <= adjDt && !(fx && sd < adjDt)), who=x.delUserNm || x.delUser || '';
    var eff=back ? '재고로 되돌아옴' : '재고에서 다시 빠짐', effN=back ? '늘었습니다' : '줄었습니다';
    o.n++;
    o.h+='<tr class="del" data-sale="'+esc(x.saleSeq)+'" title="지운 판매전표 '+esc(dt8(sd))+'-'+esc(x.saleNo||'')+' 의 '+(back?'출고 ':'반품 ')+num(aq)+' — '+esc(del.slice(0,16))+' 에 삭제돼 '+eff+'. 지금 현재고와 합계에는 들어 있지 않습니다.'
      +(after ? ' 최근 재고조정('+esc(adjAt.slice(0,16))+') 뒤에 지워, 그때 맞춘 재고가 '+num(aq)+' '+effN+' — 재고 일괄조정으로 다시 맞추세요.' : '')+'">'
      +'<td style="'+bg+';white-space:nowrap">'+dt8(sd)+'</td>'
      +'<td class="l" style="'+bg+'">'+esc(x.custNm||'')+' (판매전표)</td>'
      +'<td style="'+bg+'"></td>'
      +'<td class="l" style="'+bg+'">판매전표 '+esc(sd+'-'+(x.saleNo||''))+(keep ? (' 삭제 — <b style="color:#1b4f86">재고 미적용 · '+(back?'출고 그대로':'반품 그대로')+'</b>') : (' 삭제 — '+eff))
      +  (after ? ' <span class="led-delw" style="color:#c0392b;font-weight:700;white-space:nowrap">· 조정 뒤 삭제 — 그때 맞춘 재고가 '+num(aq)+' '+effN+'</span>' : '')
      +  somChkB({ act:(keep ? 'U' : 'X'), gb:'SALE', seq:x.saleSeq, cd:((keep && somChkW('SALE', x.saleSeq)) ? '' : cd), del:1, q:-q, nm:sd+'-'+(x.saleNo||'') })+'</td>'
      +'<td style="'+bg+'"><span style="display:inline-block;padding:0 7px;border-radius:9px;background:#e3e6ea;color:#55606c;font-size:11.5px;font-weight:800;white-space:nowrap">🗑 삭제된 '+(back?'출고':'반품')+'</span>'+(keep ? '<span class="led-keep" style="display:inline-block;margin-left:3px;margin-right:4px;padding:0 6px;border-radius:9px;background:#e8f1fb;color:#1b4f86;border:1px solid #b9d2ee;font-size:11px;font-weight:800;white-space:nowrap">재고 미적용</span>' : '')+'</td>'
      +'<td class="r" style="'+bg+';white-space:nowrap">'+num(aq)+'</td>'
      +'<td style="'+bg+';white-space:nowrap">'+esc(del.slice(0,19))+'</td>'
      +'<td style="'+bg+';white-space:nowrap">'+esc(who)+'</td></tr>';
  });
  return o;
}
/* ★살아 있는 전표인데 «재고 미적용»한 줄 (2026-11-26 사용자 「재고미적용이면 표시도 틀려야함 월별재고도 마찬가지 적용미적용에 따라」 — logi-oh.js stkLedDel 의 off 줄과 같은 자료).
     재고 변동 확인에서 재고 미적용한 전표의 줄은 원장에서 빠져(X) 아래 내역에 안 나온다 — 「전표는 있는데 재고엔 안 들어간」 줄임을 회색 줄로 보인다(합계·현재고에 안 든다).
     매입전표 줄 → 입고내역 맨 위(6칸) · 판매전표 줄 → 출고내역 맨 위(8칸 · 「품목 합계」 열일 때만). 고른 달(없으면 조회 기간)의 전표 일자 것만. 자료는 somDelLoad 가 받아 둔 off */
function somOffRows(sel, fr, to){
  var o={ inH:'', outH:'', nIn:0, nOut:0 }, it=sel && sel.it; if(!it || !it.cd) return o;
  var cd=String(it.cd).trim(); somDelLoad(cd);
  var L=(_somDel[cd] && _somDel[cd].off) || []; if(!L.length) return o;
  var ym=String((sel && sel.ym)||''), inP=function(d8){ return !!d8 && (ym ? d8.slice(0,6)===ym : (d8>=fr && d8<=to)); };
  var gk=String((sel.g && sel.g.key)||'#ALL');
  var bg='background:#f4f5f7;border-top:1px dashed #b9c0c9;border-bottom:1px dashed #b9c0c9;color:#6b7683';
  var tag='<span class="led-keep" style="display:inline-block;margin-left:3px;margin-right:4px;padding:0 6px;border-radius:9px;background:#e8f1fb;color:#1b4f86;border:1px solid #b9d2ee;font-size:11px;font-weight:800;white-space:nowrap">재고 미적용</span>';
  L.forEach(function(x){
    var d8=String(x.trxDt||'').replace(/[^0-9]/g,'').slice(0,8); if(!inP(d8)) return;
    var q=Math.abs(Number(x.qty)||0), io=String(x.ioGb||''), who=x.chkUserNm || x.chkUser || '', memo=x.memo ? esc(x.memo) : '재고에 들어 있지 않음';
    var onB=somChkB({ act:'U', gb:String(x.refGb||''), seq:(x.refSeq==null ? '' : x.refSeq), no:String(x.refNo||''), cd:(somChkW(String(x.refGb||''), x.refSeq) ? '' : cd), q:((io==='O') ? -(Number(x.qty)||0) : (Number(x.qty)||0)), nm:String(x.refNo||'') });   /* [재고 적용] — 확인 글의 재고 영향은 부호 그대로(매입 반품은 음수) */
    if(String(x.refGb||'')==='SALE'){
      if(gk!=='#ALL') return;
      o.nOut++;
      o.outH+='<tr class="del off" data-led="'+esc(x.ledgerSeq)+'" title="판매전표 '+esc(x.refNo||'')+' — 전표는 살아 있지만 재고 미적용이라 출고·합계에 들어 있지 않습니다. 바꾸려면 재고 관리 ▸ 재고 변동 확인.">'
        +'<td style="'+bg+';white-space:nowrap">'+dt8(d8)+'</td><td class="l" style="'+bg+'">'+esc(x.custNm||'')+' (판매전표)</td><td style="'+bg+'"></td>'
        +'<td class="l" style="'+bg+'">판매전표 '+esc(x.refNo||'')+' — <b style="color:#1b4f86">'+memo+'</b>'+onB+'</td>'
        +'<td style="'+bg+'">'+(io==='R'?'반품':'출고')+tag+'</td>'
        +'<td class="r" style="'+bg+';white-space:nowrap;text-decoration:line-through">'+num(q)+'</td>'
        +'<td style="'+bg+';white-space:nowrap">'+esc(String(x.chkDttm||'').slice(0,19))+'</td><td style="'+bg+';white-space:nowrap">'+esc(who)+'</td></tr>';
    } else {
      o.nIn++;
      o.inH+='<tr class="del off" data-led="'+esc(x.ledgerSeq)+'" title="매입전표 '+esc(x.refNo||'')+' — 전표는 살아 있지만 재고 미적용이라 입고·합계에 들어 있지 않습니다. 바꾸려면 재고 관리 ▸ 재고 변동 확인.">'
        +'<td style="'+bg+';white-space:nowrap">'+dt8(d8)+'</td><td style="'+bg+'">'+(io==='R'?'반품':'입고')+tag+'</td>'
        +'<td class="r" style="'+bg+';white-space:nowrap;text-decoration:line-through">'+num(q)+'</td>'
        +'<td class="l" style="'+bg+'">'+esc(x.custNm||'')+'</td><td style="'+bg+'">'+esc(x.refGb||'')+' '+esc(x.refNo||'')+'</td>'
        +'<td class="l" style="'+bg+'"><b style="color:#1b4f86">'+memo+'</b>'+(who ? ' · '+esc(String(x.chkDttm||'').slice(5,16))+' '+esc(who) : '')+onB+'</td></tr>';
    }
  });
  return o;
}
/* 입고내역 줄의 근거·비고 — 지운 전표인데 «재고 미적용»이라 되살려 둔 원장 줄(근거구분 PURCHK·SALEK · 번호 뒤 #전표키)을 사람 말로 (2026-11-26) */
function somKeepRow(r){ var g=''+((r && r.refGb)||''); return g==='PURCHK' || g==='SALEK'; }
function somRef(r){ var g=''+(r.refGb||''), n=''+(r.refNo||''); if(somKeepRow(r)){ g=g.slice(0,g.length-1); var i=n.indexOf('#'); if(i>0) n=n.slice(0,i); } return esc(g)+(n?(' '+esc(n)):''); }
function somKeepTag(r){ return somKeepRow(r) ? '<span class="led-keep" style="display:inline-block;margin-right:4px;padding:0 6px;border-radius:9px;background:#e8f1fb;color:#1b4f86;border:1px solid #b9d2ee;font-size:11px;font-weight:800;white-space:nowrap" title="지운 전표의 줄입니다 — «재고 미적용»(삭제를 재고에 적용하지 않음)이라 재고에 그대로 들어 있습니다. 바꾸려면 재고 관리 ▸ 재고 변동 확인">삭제 전표 · 재고 미적용</span>' : ''; }
/* ★최근 조정 뒤 «그때 재고» + 조정 줄 「변동 ±d → n」 (2026-11-25 사용자 「월별 출고현황에도 같은 방식으로 해줘」 — 품목별재고현황 ② 수불 내역(logi-oh.js stkLedRunMap·stkLedRun)과 같은 셈).
     이 화면의 내역은 «고른 달 · 고른 사업장»뿐이라 그것만으로는 재고를 셀 수 없다 ⇒ 품목별재고현황과 같은 주소(/prod/stockList.do · 그 품목의 원장 전체)를 한 번 더 읽어 센다
     (품목마다 60초 캐시 · 내용이 달라졌을 때만 열려 있는 내역을 다시 그림 · 못 읽으면 표시 없이 종전 화면).
     · 최근 조정 = 원장 전체에서 전·후 값이 있는 첫 조정 줄(최근 일자부터). 그 위 줄 가운데 「수정재고에 포함」(처음 올린 때 가 조정 저장 전)이 아닌 것만 센다.
     · base = 원장 전체 합 − 조정 뒤 새로 반영된 입출고 합 = 지금 원장 기준 «조정 직후 재고». 수정재고와 다르면 조정 줄에 빨간 「변동 ±d → n」.
     · 입고내역 = 원장 줄이라 줄마다(ledgerSeq) 「재고 n」. 출고내역 = 사업장마다 줄이 나뉘어 있어 **그 납기일자의 첫 줄에 «그 날까지 반영한 재고»** 하나(품목 전체 — 사업장을 골라 봐도 같은 숫자).
     · 조정 줄 아래(옛 줄) · 조정이 없는 품목 · 최근 조정이 고른 달보다 뒤인 경우에는 표시가 없다. 맨 위(가장 최근) 값 = 지금 현재고.
     규칙을 바꾸면 logi-oh.js 의 두 함수와 같이(두 벌 — 이 화면은 iframe 이라 logi-oh.js 를 안 싣는다). */
var _somRun={};   /* 품목번호 → { t, m, busy, sig } */
function somRunCalc(raw){
  raw=raw||[]; var L=-1, i;
  for(i=0;i<raw.length;i++){ var a=raw[i]; if(a && a.ioGb==='A' && a.adjBef!=null && a.adjAft!=null){ L=i; break; } }
  if(L<0) return null;
  var A=raw[L], sg=function(x){ return x ? ((x.ioGb==='O') ? -(Number(x.qty)||0) : (Number(x.qty)||0)) : 0; }, d8=function(v){ return (''+(v||'')).replace(/[^0-9]/g,'').slice(0,8); };
  var pre=[], tot=0, post=0; raw.forEach(function(x){ tot+=sg(x); });
  for(i=0;i<L;i++){ var x=raw[i]; pre[i]=!!(x && x.ioGb==='O' && x.srcDttm && A.regDttm && (''+x.srcDttm) < (''+A.regDttm)); if(!pre[i]) post+=sg(x); }
  var m={ base:Math.round(tot-post), tot:Math.round(tot), aft:Math.round(Number(A.adjAft)||0), bef:Math.round(Number(A.adjBef)||0), adjSeq:(A.ledgerSeq!=null ? String(A.ledgerSeq) : ''), seq:{}, day:{} }, acc=tot-post;
  for(i=L-1;i>=0;i--){ var y=raw[i]; if(!y || pre[i]) continue; acc+=sg(y); if(y.ledgerSeq!=null) m.seq[String(y.ledgerSeq)]=Math.round(acc); m.day[d8(y.trxDt)]=Math.round(acc); }   /* 옛 줄부터 올라오므로 day 에는 그 날의 마지막(맨 위) 값이 남는다 */
  return m;
}
/* 같은 날 줄의 차례 = 올린 시각(처음 올린 때 → 없으면 등록 시각) → 장부 번호, 최근이 앞 (2026-12-19 「월별도 시간순으로」).
   출고 줄은 재집계 때 다시 만들어져 장부 번호가 뒤로 가므로, 번호로만 세면 먼저 빠진 출고가 같은 날 창고 이동·조정 뒤로 밀려 「재고 n」·「본사 n」이 어긋났다. 날짜 차례는 그대로 */
function somTimeSort(arr){
  var d8=function(v){ return (''+(v||'')).replace(/[^0-9]/g,'').slice(0,8); }, tk=function(x){ return ''+(x.srcDttm||x.regDttm||''); };
  return (arr||[]).map(function(x,i){ return { x:x, i:i }; }).sort(function(a,b){
    var da=d8(a.x&&a.x.trxDt), db=d8(b.x&&b.x.trxDt); if(da!==db) return a.i-b.i;
    var ta=tk(a.x||{}), tb=tk(b.x||{}); if(ta && tb && ta!==tb) return ta<tb ? 1 : -1;
    var sa=Number(a.x&&a.x.ledgerSeq)||0, sb=Number(b.x&&b.x.ledgerSeq)||0; if(sa!==sb) return sb-sa;
    return a.i-b.i; }).map(function(o){ return o.x; });
}
function somRunMap(it){
  var seq=it && it.seq ? String(it.seq) : ''; if(!seq) return null;
  var c=_somRun[seq] || (_somRun[seq]={ t:0, m:null, busy:false, sig:'' });
  if(!c.busy && !(c.t && (Date.now()-c.t) < 60000)){
    c.busy=true;
    var done=function(m, wait){
      var sig=(m ? JSON.stringify([m.base, m.tot, m.aft, m.adjSeq, Object.keys(m.seq).length, Object.keys(m.day).length]) : '')+((c.raw && c.raw.length) ? '|led'+c.raw.length : ''), chg=(sig!==c.sig);   /* 본사 창고를 알고 원장 줄이 있을 때만 줄 수도 — 조정 없는 품목도 본사 재고 알약 때문에 다시 그린다(그 밖엔 종전 그대로) (2026-12-17) */
      c.m=m; c.sig=sig; c.busy=false; c.t=Date.now()+(wait ? 60000 : 0);
      var a=_somDtlArgs; if(chg && a && DTL_LAST===a.sel){ try{ somDetailRender(a.sel, a.j, a.fr, a.to); somFit(); }catch(e){} }
    };
    try{
      fetch(CTX+'/prod/stockList.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'prodSeq='+encodeURIComponent(seq) })
        .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
        .then(function(d){ if(typeof d==='string'){ d=JSON.parse(d); } c.raw=somTimeSort((d && d.data) || []); c.hq=null; done(somRunCalc(c.raw), false); })
        .catch(function(){ done(null, true); });
    }catch(e){ done(null, true); }
  }
  return c.m;
}
/* ⚠줄 자체에 붙이던 빨간 「조정 뒤 등록」 표와 말풍선의 「바뀐 줄(추정)」 한 줄은 둘 다 뺐다 (2026-11-25 「그럼 빨간 표는 빼줘」 → 「말풍선의 바뀐 줄(추정)도 빼줘」) — 품목별재고현황과 같은 까닭(그때 수량이 달랐다는 뜻으로 읽혔다). */
/* 「재고 n」 알약 — day=true 면 출고내역(그 날까지 반영한 재고), 아니면 입고내역(그 줄까지) */
function somRunPill(m, v, day){
  if(!m || v==null) return '';
  return '<span class="led-run" style="display:inline-block;cursor:help;margin-right:6px;padding:0 6px;border-radius:9px;background:'+(v<0 ? '#fdecea' : '#fff6dd')+';color:'+(v<0 ? '#a6241c' : '#7a5200')+';border:1px solid '+(v<0 ? '#e7a9a3' : '#e3c26a')+';font-size:11px;font-weight:700;white-space:nowrap"'
       +' title="'+(day ? '이 날까지 반영한 재고입니다 (품목 전체).' : '이 줄까지 반영한 재고입니다.')+'&#10;'
       +'최근 조정(수정재고 '+num(m.aft)+(m.base!==m.aft ? ' · 지금 기준 '+num(m.base) : '')+')에서 그 뒤 입고·출고를 차례로 더하고 뺀 값 — 가장 최근 날짜가 지금 현재고('+num(m.tot)+')입니다">재고 '+num(v)+'</span>';
}
/* ★본사 재고 알약 (2026-12-17 사용자 그림 「본재고도 구현해줘」 — 아래 출고내역·입고내역의 「재고 n」 옆)
     · 같은 원장(/prod/stockList.do — somRunMap 이 이미 읽는 것)에서 «본사 창고 줄만»(창고 관리 hqYn Y — somHqLoad 가 받은 _somHqSet) 처음부터 차례로 더한 값.
       입고내역 = 그 줄까지 · 출고내역 = 그 날 끝까지(그 납기일자의 첫 줄에 하나). 맨 위(가장 최근) 값 = 지금 본사 재고.
     · 「재고 n」은 최근 조정에서부터 센 값이고 이것은 처음부터 센 값이라 셈이 다르다(본사 창고만 보려는 것). 조정이 없는 품목도 보인다.
     · 본사 창고를 아직 모르거나 원장을 못 읽었으면 안 붙는다(종전 화면). */
function somHqRun(it){
  var seq=it && it.seq ? String(it.seq) : '', c=seq ? _somRun[seq] : null; if(!c || !c.raw || !c.raw.length) return null;
  var set=(typeof _somHqSet!=='undefined' && _somHqSet) ? _somHqSet : null;
  if(c.hq && c.hq.set===set) return c.hq;
  /* on = 본사 창고를 알 때만 본사 값 · tseq/tday = 전체 재고(모든 창고) 누계 — 최근 조정이 없는 품목의 「재고 n」 자리 (2026-12-17 「전체재고는 원래 없었나요 — 추가해줘요」) */
  var H={ set:set, on:!!set, seq:{}, day:{}, tseq:{}, tday:{}, wday:{} }, acc=0, tot=0, d8=function(v){ return (''+(v||'')).replace(/[^0-9]/g,'').slice(0,8); };
  for(var i=c.raw.length-1;i>=0;i--){ var x=c.raw[i]; if(!x) continue; var q=(x.ioGb==='O') ? -(Number(x.qty)||0) : (Number(x.qty)||0);
    tot+=q; if(set && set[''+(x.whCd||'')]) acc+=q;
    var dk=d8(x.trxDt);
    /* wday = 그 날짜의 출고가 빠진 창고별 수량 (2026-12-19 「출고내역에도 창고 보이게」) — sp = 본사 재고 순서(A1 부족)로 다음 창고에서 뺀 줄 */
    if(x.ioGb==='O' && (Number(x.qty)||0)>0 && x.whCd){ var wd=H.wday[dk]||(H.wday[dk]={ ks:[], m:{} }), wk=''+x.whCd; if(!wd.m[wk]){ wd.m[wk]={ nm:(x.whNm||wk), q:0, sp:false }; wd.ks.push(wk); } wd.m[wk].q+=(Number(x.qty)||0); if(/본사 재고 순서/.test(''+(x.remark||''))) wd.m[wk].sp=true; }
    if(x.ledgerSeq!=null){ H.tseq[String(x.ledgerSeq)]=Math.round(tot); if(set) H.seq[String(x.ledgerSeq)]=Math.round(acc); } H.tday[dk]=Math.round(tot); if(set) H.day[dk]=Math.round(acc); }
  c.hq=H; return H;
}
/* 출고가 빠진 창고 (2026-12-19) — 그 납기일자 첫 줄에 하나. 한 창고면 이름만, 여럿이면 창고마다 수량. 주황 ↪ = 본사 A1 이 모자라 다음 본사 창고에서 뺀 것 */
function somWhPill(wd){
  if(!wd || !wd.ks.length) return '';
  var ks=wd.ks.slice().sort(), one=ks.length===1, sp=ks.some(function(k){ return wd.m[k].sp; });
  var txt=ks.map(function(k){ var o=wd.m[k]; return esc(o.nm)+(one?'':' '+num(o.q))+(o.sp?' ↪':''); }).join(' · ');
  return '<span class="led-wh" style="display:inline-block;cursor:help;margin-right:6px;padding:0 6px;border-radius:9px;background:'+(sp?'#fff1dc':'#eef4f2')+';color:'+(sp?'#a85a00':'#27554c')+';border:1px solid '+(sp?'#f0c88a':'#cfe0da')+';font-size:11px;font-weight:700;white-space:nowrap"'
       +' title="이 날 출고가 빠진 창고(품목 전체 · 재고 장부 기준)'+(sp?'&#10;↪ = 본사 A1 재고가 모자라 본사 창고 순서(A1 → A2 → A3)대로 다음 창고에서 뺀 것':'')+'">🏬 '+txt+'</span>';
}
function somHqPill(v, day){
  if(v==null) return '';
  return '<span class="led-hq" style="display:inline-block;cursor:help;margin-right:6px;padding:0 6px;border-radius:9px;background:'+(v<0 ? '#fdecea' : '#e8f1fb')+';color:'+(v<0 ? '#a6241c' : '#1b4f86')+';border:1px solid '+(v<0 ? '#e7a9a3' : '#b9d2ee')+';font-size:11px;font-weight:700;white-space:nowrap"'
       +' title="본사 창고('+esc(_somHqNm)+') 재고 — '+(day ? '이 날까지' : '이 줄까지')+' 본사 창고 줄만 처음부터 더한 값">본사 '+num(v)+'</span>';
}
/* 「재고 n」(전체) — 최근 조정이 없는 품목은 somRunPill 이 안 붙는다(조정부터 세는 셈이라) ⇒ 원장 전체를 처음부터 더한 값으로 같은 노란 알약 (2026-12-17) */
function somTotPill(v, day){
  if(v==null) return '';
  return '<span class="led-run" style="display:inline-block;cursor:help;margin-right:6px;padding:0 6px;border-radius:9px;background:'+(v<0 ? '#fdecea' : '#fff6dd')+';color:'+(v<0 ? '#a6241c' : '#7a5200')+';border:1px solid '+(v<0 ? '#e7a9a3' : '#e3c26a')+';font-size:11px;font-weight:700;white-space:nowrap"'
       +' title="'+(day ? '이 날까지 반영한 재고입니다 (품목 전체 · 모든 창고).' : '이 줄까지 반영한 재고입니다 (모든 창고).')+'&#10;최근 조정이 없는 품목이라 원장 전체를 처음부터 더한 값입니다">재고 '+num(v)+'</span>';
}
function somDetailRender(sel, j, fr, to){
  _somDtlArgs={ sel:sel, j:j, fr:fr, to:to };
  var RM=somRunMap(sel.it), HR=somHqRun(sel.it), runDay={};   /* HR = 본사 재고 (2026-12-17) */   /* 최근 조정 뒤 재고 (2026-11-25) — 아직 못 읽었으면 null, 오면 다시 그린다 */   /* 승인 대기 목록이 늦게 오면 이 값으로 다시 그린다 */
  /* 출고내역 — 납기일자별·원래 사업장별. 거래처 매칭코드 칸은 주코드와 다를 때만(재고현황 ↳ 줄과 같은 규칙, 2026-09-03 「주코드이면 보여주지 마세요」) */
  /* ★출고 줄마다 «올라온 때» + 「수정재고에 포함」 (2026-11-22 사용자 그림 「여기도 마찬가지로 시간표시」 — 품목별재고현황 수불 내역(logi-oh.js stkLedPre)과 같은 규칙).
       올라온 때(srcDttm) = 그 납기일자의 발주현황표(지나간 차수 포함)·정산서가 처음 등록된 시각(서버 #SOD_F). 원장 일자는 납기일자라, 납기 하루 전에 올라온 출고는
       조정한 날보다 뒤 일자여도 조정할 때 이미 재고에서 빠져 있다 — 올라온 때 < 최근 조정을 저장한 때(LA.regDttm) 이고 납기일자 ≥ 조정 일자면 회색 「수정재고에 포함」.
       최근 조정 = 받아 온 입고내역(j.ledger)의 첫 조정 줄(전·후 값 있음) — 고른 달에 조정이 없으면 표는 안 붙고 시각만 보인다. 판매전표 줄은 근거가 없어 빈 칸. */
  var LA=null; (j.ledger||[]).some(function(x){ if(x && x.ioGb==='A' && x.adjBef!=null && x.adjAft!=null){ LA=x; return true; } return false; });
  var LAd=LA ? (''+(LA.trxDt||'')).replace(/-/g,'') : '';
  /* ★자리 = 품목별재고현황 수불 내역과 같게 (2026-11-22 사용자 그림 「뒤에 올린시간표시 품목별재고현황처럼」) — 「올린 시간」은 줄 맨 뒤 칸(그 화면의 등록일시 자리 · 회색 · 연-월-일 시:분:초),
       「수정재고에 포함」 표는 수량 앞(그 화면 stkLedPre 와 같은 자리). 처음 판은 원천과 수량 사이 한 칸에 「월-일 시:분 + 표」를 같이 두었다. */
  /* 맨 뒤 칸 — 처음 올린 시간 + 「↻ 다시 만든 때」 (2026-11-22 사용자 「월별재고현황에도」 — 품목별재고현황 ② 등록일시 칸(logi-oh.js stkLedReg)과 같은 모양·같은 값).
       ledDttm = 그 납기일자의 재고 줄(원장 출고)이 다시 만들어진 때(정산서 도착 · 출고반영 재집계 — 서버 #SOD_L). 올린 시간보다 늦을 때만(분 단위) 뒤에 작게 붙인다.
       올린 시간이 없고 다시 만든 때만 있으면 그것만(품목별재고현황의 종전 글자와 같다). */
  var tmOf=function(r){
    var t=''+(r.srcDttm||''), g=''+(r.ledDttm||'');
    if(!t) return g ? '<span style="color:#9aa7b3;white-space:nowrap">'+esc(g.slice(0,19))+'</span>' : '';
    var h='<span class="led-src" style="color:#48606f;font-weight:600;white-space:nowrap" title="이 출고의 발주현황표·정산서를 처음 올린 시간 '+esc(t)+' — 재고에서는 이때부터 빠져 있었습니다">'+esc(t.slice(0,19))+'</span>';
    if(g && t.slice(0,16) < g.slice(0,16)) h+=' <span class="led-re" style="color:#9aa7b3;font-size:11px;white-space:nowrap" title="이 재고 줄이 다시 만들어진 때 '+esc(g)+' (정산서 도착 · 출고반영 재집계) — 출고가 이때 나간 것이 아닙니다">↻ '+esc(g.slice(5,16))+'</span>';
    return h;
  };
  /* 맨 뒤 「등록자」 칸 — 처음 올린 사람 + 「↻ 재고 줄을 다시 만든 사람」 (2026-11-22 사용자 「월별재고현황도 같은 스타일로」 — 품목별재고현황 ② 등록자 칸(logi-oh.js stkLedUser)과 같은 모양·같은 값).
       두 사람이 같거나 한쪽만 알면 이름 하나 · 둘 다 모르면(옛 서버 · 판매전표 줄) 빈 칸. 규칙을 바꾸면 그 함수와 같이 */
  var userOf=function(r){
    var su=(''+(r.srcUser||'')).trim(), lu=(''+(r.ledUser||'')).trim(), sn=r.srcUserNm||su, ln=r.ledUserNm||lu;
    if(!su && !lu) return '';
    if(!su || !lu || su===lu) return '<span style="color:#9aa7b3;white-space:nowrap" title="'+esc(su||lu)+'">'+esc(su?sn:ln)+'</span>';
    return '<span class="led-src" style="color:#48606f;font-weight:600;white-space:nowrap" title="이 출고의 발주현황표·정산서를 처음 올린 사람 ('+esc(su)+')">'+esc(sn)+'</span>'
         +' <span class="led-re" style="color:#9aa7b3;font-size:11px;white-space:nowrap" title="이 재고 줄을 다시 만든 사람 ('+esc(lu)+') — 정산서를 올렸거나 출고반영 재집계를 돌린 사람">↻ '+esc(ln)+'</span>';
  };
  var preOf=function(r){  /* 수량 앞 — 조정할 때 이미 올라와 있던 출고 */
    var t=''+(r.srcDttm||''); if(!t) return '';
    if(!(LA && LA.regDttm && t < (''+LA.regDttm) && (''+(r.dlvDt||'')).replace(/-/g,'') >= LAd)) return '';
    return '<span class="led-pre" style="display:inline-block;margin-right:5px;padding:0 5px;border-radius:9px;background:#eef1f4;color:#5a6b7a;border:1px solid #cfd8e3;font-size:10.5px;font-weight:700;white-space:nowrap"'
         +' title="이 출고는 '+esc(t.slice(0,16))+' 에 이미 올라와 있었습니다 — 최근 조정('+esc((''+LA.regDttm).slice(0,16))+') 전이라, 그때 맞춘 수정재고에 이미 들어 있습니다. 재고를 셀 때 다시 빼지 않습니다.">수정재고에 포함</span>';
  };
  /* 부분출고 설명 (2026-11-24 사용자 「홍대 0 으로 나오면 사용자 물어볼텐데」) — 정산서 줄인데 그 발주가 다 안 나간 경우만 수량 앞에 붙인다.
       예) 발주 성수 4 · 강남 3 · 홍대 1 = 8 인데 정산서 출고 2 → 성수 1 · 강남 1 · 홍대 0 — 각 줄에 「발주 n → k (전체 8 → 2)」(같은 날 「문구 조금 더 짧게」·「좀더 간단하게」로 두 번 줄임 — 풀이는 말풍선).
       정산서엔 사업장이 없어 수량은 발주 비율로 «정수로» 나눈 값이다(서버 selectStockOutDetail). 서버가 세 칸(ordQty·lineOrdQty·lineOutQty)을 안 주면(옛 서버) 아무것도 안 붙인다 */
  var partOf=function(r){
    if((''+(r.src||''))!=='정산서' || r.lineOrdQty==null || r.lineOutQty==null || r.ordQty==null) return '';
    var lo=Number(r.lineOrdQty)||0, lv=Number(r.lineOutQty)||0, oq=Number(r.ordQty)||0, q=Number(r.qty)||0;
    if(!(lo>0) || !(lv<lo) || lv<0) return '';
    return '<span class="led-part" style="display:inline-block;margin-right:5px;padding:0 5px;border-radius:9px;background:#fff4e5;color:#9a5a00;border:1px solid #f0cf9a;font-size:10.5px;font-weight:700;white-space:nowrap"'
         +' title="정산서에 이 발주는 '+num(lo)+'개 중 '+num(lv)+'개만 출고된 것으로 왔습니다. 정산서에는 사업장별 수량이 없어, 출고된 '+num(lv)+'개를 발주 비율로 나눈 값입니다(이 사업장 발주 '+num(oq)+' → '+num(q)+'). 실제로 어느 사업장이 받았는지는 정산서로는 알 수 없습니다.">발주 '+num(oq)+' → '+num(q)+' (전체 '+num(lo)+' → '+num(lv)+')</span>';   /* 글자 = 문장으로 (2026-11-24 사용자 「이렇게 하면 사용자는 무슨말인지 잘모름」 — 종전 「발주 4 · 8개 중 2개 출고」는 매장 발주와 전체 발주가 한 줄에 섞여 읽히지 않았다) */
  };
  var dcCnt=0, dcQty=0;   /* 합쳐 보인 DC 입고 줄(r._dc) — 머리에 따로 적는다 */
  var out=j.out||[], os=0, h='', ds=somDelSalesRows(sel, fr, to, j.ledger), of=somOffRows(sel, fr, to);   /* ds = 삭제된 판매전표 줄 · of = 재고 미적용 줄(둘 다 맨 위 · 합계에는 안 든다) */
  if(!out.length && !ds.n && !of.nOut) h='<div class="none">출고가 없습니다.</div>';
  else { h='<table class="fx"><thead><tr><th>납기일자</th><th>사업장 [사업장코드]</th><th>물류센터</th><th>거래처 매칭코드 · 품목명</th><th>원천</th><th>수량</th><th title="그 납기일자의 발주현황표·정산서를 처음 올린 시간 · 뒤의 ↻ = 그 재고 줄이 다시 만들어진 때(정산서 도착·재집계) — 최근 조정보다 먼저 올린 출고는 수량 앞에 「수정재고에 포함」">올린 시간</th><th title="앞 = 그 납기일자의 발주현황표·정산서를 처음 올린 사람 · 뒤의 ↻ = 그 재고 줄을 다시 만든 사람(정산서를 올렸거나 재집계를 돌린 사람)">등록자</th></tr></thead><tbody>'+of.outH+ds.h;
    out.forEach(function(r){ var q=Number(r.qty)||0; os+=q; var s=(''+(r.src||'')); if(r._dc){ dcCnt++; dcQty+=q; }
      h+='<tr'+(r._dc?' class="dcr"':'')+'><td>'+dt8(r.dlvDt)+'</td><td class="l" title="'+esc(r.bizNm||r.mtNm)+((r.mtNm && r.bizNm && (''+r.mtNm)!==(''+r.bizNm))?(' · '+esc(r.mtNm)):'')+'">'+(r._dc?'<span class="dcb" title="DC 입고 — 매장이 아니라 물류센터로 나간 출고(DC 발주 · 그 날 정산서)">DC</span> ':'')+esc(r.bizNm||r.mtNm)+'</td><td>'+esc(r.dcNm)+'</td><td class="l">'+((r.itemCd && (''+r.itemCd)!==(''+sel.it.cd))?('<span class="xc">↳ '+esc(r.itemCd)+'</span> <span class="xn">'+esc(r.itemNm||'')+'</span>'):'')+'</td><td class="'+srcCls(s)+'">'+srcIco(s)+esc(s)+somOutAct(r, String(sel.it.cd).trim())+'</td><td class="r" style="white-space:nowrap">'+preOf(r)+(function(){ var k=(''+(r.dlvDt||'')).replace(/[^0-9]/g,'').slice(0,8); var a=(RM && RM.day[k]!=null) ? somRunPill(RM, RM.day[k], true) : ((!RM && HR && HR.tday[k]!=null) ? somTotPill(HR.tday[k], true) : ''), b=(HR && HR.on && HR.day[k]!=null) ? somHqPill(HR.day[k], true) : '', w=(HR && HR.wday && HR.wday[k]) ? somWhPill(HR.wday[k]) : ''; if(!(a||b||w) || runDay[k]) return ''; runDay[k]=1; return w+a+b; })()+partOf(r)+num(q)+'</td><td style="white-space:nowrap">'+tmOf(r)+'</td><td style="white-space:nowrap">'+userOf(r)+'</td></tr>'; });
    h+='</tbody></table>'; }
  document.getElementById('dtlOut').innerHTML=h; document.getElementById('dtlOutSum').textContent=(out.length?(out.length+'건 · '+num(os)):'')+(dcCnt?(' (매장 '+(out.length-dcCnt)+'건 · '+num(os-dcQty)+' + DC 입고 '+dcCnt+'건 · '+num(dcQty)+')'):'')+(ds.n?((out.length?' · ':'')+'삭제된 판매전표 '+ds.n+'건'):'')+(of.nOut?(((out.length||ds.n)?' · ':'')+'재고 미적용 '+of.nOut+'건'):'');
  /* 고정 칸 — 둘째 칸(사업장)이 설 자리 = 첫 칸(납기일자)의 실제 폭. 못 재면(숨은 화면·시뮬) CSS 기본값 94px */
  try{ var fxT=document.getElementById('dtlOut').querySelector('table.fx'), fxW=fxT && fxT.rows[0] && fxT.rows[0].cells[0].offsetWidth; if(fxW>0) fxT.style.setProperty('--c1w', fxW+'px'); }catch(e){}
  /* 입고내역 — 원장에서 출고(O) 뺀 행, 년월로 거른다 */
  var led=somTimeSort(j.ledger||[]).filter(function(r){ var d=''+(r.trxDt||''), y6=d.replace(/-/g,'').slice(0,6);
    if((''+(r.ioGb||''))==='O') return false; var d8=d.replace(/-/g,'').slice(0,8); return (d8>=fr && d8<=to) && (!sel.ym || y6===sel.ym); });
  var gb={I:'입고',R:'반품입고',A:'조정'}, is=0, h2='', pd=somPendRows(sel.it), dl=somDelRows(sel, fr, to, j.ledger);   /* pd = 승인 대기 줄 · dl = 삭제된 입고 줄(둘 다 맨 위 · 합계에는 안 든다) */
  if(!led.length && !pd.n && !dl.n && !of.nIn) h2='<div class="none">입고가 없습니다.</div>';
  else { h2='<table><thead><tr><th>일자</th><th>구분</th><th style="width:1%;min-width:96px;white-space:nowrap;padding-left:14px">수량</th><th>매입처/사업장</th><th>근거</th><th>비고</th></tr></thead><tbody>'+pd.h+of.inH+dl.h;
    /* 조정 줄은 수량 앞에 «전 → 후» (2026-11-22 「여기도 조정내역 보여줘」) — 조정 줄의 수량은 입력한 수량이 아니라 증감이다(30 을 31 로 맞추면 1).
       서버가 조정 이력의 전·후 재고(adjBef·adjAft)를 줄 때만 「30 → 31」 알약 + 부호 붙은 증감, 없으면(옛 서버·다른 구분) 종전 숫자 그대로 */
    /* 가장 최근 조정 줄에는 「최근 재고」 표 (2026-11-22 「조정에서 최근 것을 최근재고 표시」 — 품목별재고현황 stkLedQty 와 같은 규칙).
       최근 = 받아 온 원장(j.ledger · 최근 일자부터)에서 전·후 값이 있는 첫 조정 줄 — 고른 달로 걸러 그 줄이 안 보이면 표도 없다 */
    var lastA=null; (j.ledger||[]).some(function(x){ if(x && x.ioGb==='A' && x.adjBef!=null && x.adjAft!=null){ lastA=x; return true; } return false; });
    var adjQ=function(r, q){ if(r.ioGb!=='A' || r.adjBef==null || r.adjAft==null){ var rv=(RM && r.ledgerSeq!=null) ? RM.seq[String(r.ledgerSeq)] : null, tv=(!RM && HR && r.ledgerSeq!=null) ? HR.tseq[String(r.ledgerSeq)] : null, hv=(HR && HR.on && r.ledgerSeq!=null) ? HR.seq[String(r.ledgerSeq)] : null; return (rv!=null || tv!=null || hv!=null) ? ('<span style="white-space:nowrap">'+somRunPill(RM, rv, false)+somTotPill(tv, false)+somHqPill(hv, false)+num(q)+'</span>') : num(q); }
      var top=(r===lastA);
      return '<span style="white-space:nowrap;padding-left:10px">'+(top ? '<span class="led-last" style="display:inline-block;margin-right:3px;padding:0 5px;border-radius:9px;background:#137a6c;color:#fff;font-size:10.5px;font-weight:800;white-space:nowrap" title="최근에 수정한 현재고 '+num(r.adjAft)+' — 이 조정 뒤에 «등록된» 입고·출고를 더하고 빼면 지금 현재고입니다 (일자가 조정일보다 뒤여도 조정할 때 이미 올라와 있던 출고는 「전」 재고에 들어 있습니다)">최근재고</span>' : '')
           +'<span style="display:inline-block;margin-right:4px;padding:0 5px;border-radius:9px;'+(top ? 'background:#d9efe9;color:#0f6b5e;border:1px solid #137a6c' : 'background:#eef4fb;color:#2f5f9e')+';font-size:11.5px;font-weight:700;white-space:nowrap"'
           +' title="조정 전 재고 '+num(r.adjBef)+' → 수정재고(조정 후 재고) '+num(r.adjAft)+' (화면에 넣은 수량 = '+num(r.adjAft)+' · 오른쪽 숫자는 그 차이)">전 '+num(r.adjBef)+' → 수정재고 '+num(r.adjAft)+'</span>'+(r.adjFixYn==='Y' ? '<span class="led-fix" style="cursor:help;margin-right:3px" title="이 수정재고는 기준으로 고정됩니다.&#10;현재고 = 수정재고 + 조정한 날짜부터의 입고·출고.&#10;조정한 날짜보다 앞 날짜의 전표를 지우거나 고쳐도 현재고는 그대로입니다.">🔒</span>' : '')+'<span style="white-space:nowrap">(증감 '+(q>0?'+':'')+num(q)+')</span>'
           +(function(){   /* 조정 뒤에 그 앞 자료가 달라졌으면 「변동 ±d → n」 — 품목별재고현황과 같은 글자·같은 말풍선 (2026-11-25) */
               if(!RM || RM.base===RM.aft || r.adjFixYn==='Y' || r.ledgerSeq==null || String(r.ledgerSeq)!==RM.adjSeq) return '';
               var df=RM.base-RM.aft;
               return ' <span class="led-now" style="display:inline-block;cursor:help;margin-left:3px;padding:0 5px;border-radius:9px;background:#fdecea;color:#a6241c;border:1px solid #e7a9a3;font-size:11px;font-weight:800;white-space:nowrap"'
                    +' title="재고조정으로 '+num(r.adjAft)+' 에 맞췄는데, 지금은 '+num(RM.base)+' 입니다 (재고가 '+num(Math.abs(df))+(df<0 ? ' 줄었습니다' : ' 늘었습니다')+').&#10;'
                    +'조정한 뒤에 그 앞 날짜의 입고·출고가 바뀐 것입니다.&#10;'
                    +'실물과 다르면 재고 일괄조정으로 다시 맞추세요.">변동 '+(df>0?'+':'')+num(df)+' → '+num(RM.base)+'</span>'; })()
           +'</span>'; };
    /* 창고 이동 줄 = 「이동입고 / 이동출고」 + 「본사 A3 ← 본사 A1」, 다른 줄은 그 줄의 창고 (2026-12-19 「여기도 이동 표시」).
       이 표의 자료(j.ledger)에는 창고가 없어, 「재고 n」용으로 이미 받아 둔 원장 전체(_somRun 의 raw — 줄 번호로 찾음)에서 가져온다. 아직 못 받았으면 글자만 */
    var whRaw=(function(){ var c=_somRun[String((sel.it&&sel.it.seq)||'')]; return (c && c.raw) || []; })(), whBy={}, mvBy={};
    whRaw.forEach(function(x){ if(!x) return; if(x.ledgerSeq!=null) whBy[String(x.ledgerSeq)]=x; if((''+(x.refGb||''))==='MOVE'){ var k=''+(x.refNo||''); (mvBy[k]||(mvBy[k]=[])).push(x); } });
    var whTag=function(txt, mv, tip){ return ' <span class="led-wh" title="'+tip+'" style="display:inline-block;margin-left:4px;padding:0 6px;border-radius:8px;background:'+(mv?'#e8f1fb':'#eef4f2')+';color:'+(mv?'#1b4f86':'#27554c')+';border:1px solid '+(mv?'#b9d2ee':'#cfe0da')+';font-size:11px;font-weight:700;white-space:nowrap">'+txt+'</span>'; };
    var gbCell=function(r, q){
      var me=(r.ledgerSeq!=null) ? whBy[String(r.ledgerSeq)] : null, nm=me ? (me.whNm||me.whCd||'') : '';
      if((''+(r.refGb||''))==='MOVE'){ var out=(q<0), other=null; (mvBy[''+(r.refNo||'')]||[]).forEach(function(x){ if(!other && x!==me && ((Number(x.qty)||0)<0)!==out) other=x; });
        var on=other ? (other.whNm||other.whCd||'') : '';
        return '<span style="color:#1b4f86;font-weight:700;white-space:nowrap">'+(out?'이동출고':'이동입고')+'</span>'+(nm ? whTag(esc(nm)+(on ? ((out?' → ':' ← ')+esc(on)) : ''), true, out ? '창고 이동 — 이 창고에서 나가 다른 창고로 옮겨졌습니다(전체 재고는 그대로)' : '창고 이동 — 다른 창고에서 이 창고로 들어왔습니다(전체 재고는 그대로)') : ''); }
      return ((r.ioGb==='I'&&q<0)?'<span style="color:#c0392b;font-weight:700" title="매입 반품 — 음수 수량 입고">반품</span>':esc(gb[r.ioGb]||r.ioGb))+(nm ? whTag(esc(nm), false, '이 줄의 창고') : ''); };
    led.forEach(function(r){ var q=Number(r.qty)||0; is+=q;
      var rt=(r.ioGb==='A' && r.regDttm) ? (''+r.regDttm) : '';   /* 조정을 저장한 때 — 일자(기준일자)와 날이 다르면 날짜까지 */
      var rtx=rt ? (' <span style="color:#7b8b97;font-size:12px;white-space:nowrap" title="이 조정을 저장한 때 '+esc(rt)+'">'+esc(rt.slice(0,10).replace(/-/g,'')===(''+r.trxDt).replace(/-/g,'') ? rt.slice(11,16) : rt.slice(5,16))+'</span>') : '';
      h2+='<tr><td style="white-space:nowrap">'+dt8(r.trxDt)+rtx+'</td><td style="white-space:nowrap">'+gbCell(r, q)+'</td><td class="r">'+adjQ(r, q)+'</td><td class="l">'+esc(r.vendorNm||r.bizCd||'')+'</td><td>'+somRef(r)+'</td><td class="l">'+somKeepTag(r)+esc(r.remark||'')+somInAct(r, String(sel.it.cd).trim())+'</td></tr>'; });
    h2+='</tbody></table>'; }
  /* ★머리 합계 뒤에 «수정재고» (2026-11-22 사용자 「월별 출고현황에도 수정재고 표시해줘」 — 품목별재고현황 달 합계 줄(logi-oh.js stkLedMonHead adjOf)과 같은 글자).
       「1건 · 58」만 있으면 58 이 재고처럼 읽힌다 ⇒ 보이는 조정 줄(전·후 값 있는 것)의 증감 합 + 「(전 -53 → 수정재고 5)」, 여럿이면 「(n회 · 마지막 수정재고 b)」.
       led 는 최근 일자부터라 [0] 이 마지막 조정. 수정재고 = 그 조정을 저장한 순간의 재고. 전·후 값이 안 오면(옛 서버) 종전 글자 그대로 */
  var aj=led.filter(function(r){ return r.ioGb==='A' && r.adjBef!=null && r.adjAft!=null; }), ajs=0; aj.forEach(function(r){ ajs+=Number(r.qty)||0; });
  var ajT=aj.length ? (' · 조정 '+(ajs>0?'+':'')+num(ajs)+' ('+(aj.length>1 ? (aj.length+'회 · 마지막 수정재고 '+num(aj[0].adjAft)) : ('전 '+num(aj[0].adjBef)+' → 수정재고 '+num(aj[0].adjAft)))+')') : '';
  document.getElementById('dtlIn').innerHTML=h2; document.getElementById('dtlInSum').textContent=(led.length?(led.length+'건 · '+num(is)+ajT):'')+(pd.n?((led.length?' · ':'')+'승인 대기 '+pd.n+'건'):'')+(dl.n?(((led.length||pd.n)?' · ':'')+'삭제된 입고 '+dl.n+'건'):'');
}
/* ── 🔄 출고반영 재집계 — 품목별재고현황의 stkRebuild 와 같은 동작(같은 서버 API) (2026-09-03 요청) ──
   확인창(공통 _confirmBox) → /prod/stockRebuild.do POST, 그동안 /prod/stockRebuildProgress.do 를 0.5초마다 물어 실제 진행률을 그린다.
   끝나면 표를 다시 조회한다. 규칙: 정산서 있는 납기일자는 정산서, 없는 날은 발주현황표 · 마감 확정월 제외 */
function somRebuild(){
  fetch(CTX+'/prod/closedMonths.do', { method:'POST', credentials:'same-origin' })
    .then(function(r){ return r.json(); }).catch(function(){ return {months:[]}; })
    .then(function(j){
      var ms=(j&&j.months)||[], excl = ms.length ? ('<br>제외 : <b style="color:#c0392b">마감 확정월 '+ms.map(function(m){ m=''+m; return m.length===6?(m.slice(0,4)+'-'+m.slice(4)):m; }).join(', ')+'</b>') : '';
      var msg='<div style="font-weight:800;color:#137a6c;margin-bottom:6px">🔄 출고반영 재집계</div>전체 출고를 재고 원장에 반영하고 <b>현재고를 다시 계산</b>합니다.'+excl+'<br>진행할까요?';
      if(!window._confirmBox){ if(!confirm(msg.replace(/<[^>]*>/g,''))) return; return somRebuildRun(); }
      _confirmBox({ msg:msg, icon:'❓', okText:'확인', okColor:'blue', onOk:somRebuildRun });
    });
}
function somRebuildRun(){
  var rb=document.getElementById('rb'), bar=document.getElementById('rbBar'), lb=document.getElementById('rbLb');
  function ind(t){ bar.classList.add('ind'); bar.firstChild.style.width=''; lb.textContent=t; }
  function det(p,t){ bar.classList.remove('ind'); bar.firstChild.style.width=p+'%'; lb.textContent=t; }
  rb.classList.add('on'); ind('시작하는 중…');
  var t0=Date.now();
  function tick(){
    fetch(CTX+'/prod/stockRebuildProgress.do', { method:'POST', credentials:'same-origin' })
      .then(function(r){ return r.json(); })
      .then(function(p){ var el=Math.round((Date.now()-t0)/1000)+'초';
        if(!p || !p.running){ ind('진행 중… (경과 '+el+')'); return; }
        if(p.total>0) det(Math.min(95, p.done*95/p.total), p.phase+'  ('+p.done+' / '+p.total+' · 경과 '+el+')');   /* 마지막 현재고 집계가 남아 95% 에서 멈춘다 */
        else ind((p.phase||'준비 중…')+'  (경과 '+el+')'); })
      .catch(function(){ ind('진행 중… (경과 '+Math.round((Date.now()-t0)/1000)+'초)'); });
  }
  tick(); var poll=setInterval(tick, 500);
  fetch(CTX+'/prod/stockRebuild.do', { method:'POST', credentials:'same-origin' })
    .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, t:t}; }); })
    .then(function(r){ clearInterval(poll);
      if(!r.ok){ rb.classList.remove('on'); toast('재집계 실패: '+esc((r.t||'').trim()), '⚠️'); return; }
      det(100, '완료'); setTimeout(function(){ rb.classList.remove('on'); toast('출고반영 재집계 완료 · 납기일자 <b>'+esc(r.t||'0')+'</b>건 반영', '✅'); somLoad(); }, 400); })
    .catch(function(e){ clearInterval(poll); rb.classList.remove('on'); toast('통신오류: '+esc(e.message), '⚠️'); });
}
/* ★★다른 메뉴로 가면 표를 <비운다> — 돌아오면 다시 그린다 (2026-09-04 「월별 출고현황 이후 다른 메뉴 이동 시 엄청 느림·잔상」)
     셸(logistics_demo2)은 메뉴를 바꿔도 이 iframe 을 display:none 으로 <살려 둔다>(상태 유지 설계). 그래서 3만 셀짜리 표가
     숨은 채로 문서에 남아 셸의 스타일 계산·GC 를 매번 끌었고, 메뉴를 누르면 옛 화면이 잔상으로 남았다.
     · 판정 = 부모의 <iframe> 요소 크기(window.frameElement.getBoundingClientRect) 가 0 — 아래 hidden() 참고.
       ⚠IntersectionObserver·requestAnimationFrame 은 못 쓴다 — display:none 문서는 「그려지지 않는 문서」라 그 콜백이 아예 안 온다
         (처음 IO 로 만들었다가 안 깨어나 1초 타이머로 바꿈). setTimeout 은 숨어도 돈다.
     · 숨은 지 2초(0.5초 간격 네 번 연속 0)가 되면 표 DOM 만 지운다(RAW·조건·스크롤 위치는 남긴다). 그 안에 돌아오면 아무 일도 없다.
     · 다시 보이면 RAW 로 그대로 다시 그린다(서버 조회 없음, fixed 레이아웃이라 예전보다 빠르다). 스크롤 자리도 되돌린다. */
var _somSleptScroll=null, _somHidN=0;
(function(){
  var card=document.getElementById('card');
  function sleep(){
    if(!RAW || !card.querySelector('table.mx')) return;
    _somSleptScroll={ l:card.scrollLeft, t:card.scrollTop };
    card.innerHTML='<div class="empty">다른 화면을 보는 동안 표를 접어 두었습니다 — 돌아오면 다시 그립니다.</div>'; }
  function wake(){
    if(!_somSleptScroll || !RAW) return;
    var sc=_somSleptScroll; _somSleptScroll=null;
    somRender();
    card.scrollLeft=sc.l; card.scrollTop=sc.t; }
  /* ⚠innerWidth 는 못 쓴다 — display:none 이 되어도 Chrome 은 마지막 폭(1177 등)을 그대로 돌려준다(2026-09-04 하네스 실측).
       같은 출처라 부모의 <iframe> 요소를 직접 본다 : 숨은 상자는 폭·높이 0. */
  function hidden(){ try{ var fe=window.frameElement; if(!fe) return false; var r=fe.getBoundingClientRect(); return !(r.width>0 && r.height>0); }catch(e){ return false; } }
  setInterval(function(){
    var hid = hidden();
    if(hid){ _somHidN++; if(_somHidN===4) sleep(); }      /* 0.5초 × 4 = 숨은 지 2초 */
    else { _somHidN=0; if(_somSleptScroll) wake(); }        /* 돌아오면 0.5초 안에 다시 그린다 */
  }, 500);
})();
/* ★막대로 고른 높이(ui-gridgrip, localStorage konetGridH.stockOutMonth)가 있으면 그 높이가 이긴다 — 자동 맞춤(아래)은 건너뛴다.
     막대 더블클릭(= 처음 높이)이 저장값을 지우고 inline 높이를 되살리므로 그때 다시 자동으로 맞춘다(아래 dblclick 리스너). 2026-10-26 「표시부분도 막대로 줄였다 늘렸다」 */
function somGripH(){ try{ var v=parseFloat(localStorage.getItem('konetGridH.stockOutMonth')); return v>0?v:0; }catch(e){ return 0; } }
function somFit(){ var c=document.getElementById('card'); if(!c) return;
  if(somGripH()>0) return;   // 사람이 막대로 정한 높이 — 하단 내역이 열려도 안 줄인다
  /* 하단 내역 패널이 열려 있으면 표는 화면 절반만 쓴다 */
  var d=document.getElementById('dtl'), open=!!(d && d.style.display==='block');
  var top=c.getBoundingClientRect().top+(window.pageYOffset||0);
  c.style.maxHeight=Math.max(220, Math.round((window.innerHeight-top-16)*(open?0.5:1)))+'px'; }
window.addEventListener('resize', somFit);
/* ── 출고내역 | 입고내역 좌우 조절 (2026-11-24 「좌우 조정가능하게」) — 왼쪽 칸 폭을 %로(20~85) · localStorage konetSomDtlSplit · 두 번 누르면 반반 ── */
(function(){
  var sp=document.getElementById('dtlSplit'); if(!sp) return;
  var cols=sp.parentNode, lft=sp.previousElementSibling, rgt=sp.nextElementSibling; if(!lft || !rgt) return;
  lft.classList.add('lft');
  function apply(p){ p=Math.max(20, Math.min(85, +p||50)); lft.style.flex='0 0 calc('+p+'% - 4px)'; rgt.style.flex='1 1 0'; return p; }
  window.somDtlSplit=apply;
  var saved=50; try{ var v=parseFloat(localStorage.getItem('konetSomDtlSplit')); if(v>0) saved=v; }catch(e){}
  apply(saved);
  var drag=false, cur=saved;
  function move(x){ var r=cols.getBoundingClientRect(); if(!(r.width>0)) return; cur=apply((x-r.left)/r.width*100); }
  function end(){ if(!drag) return; drag=false; sp.classList.remove('on'); cols.classList.remove('dragging'); try{ localStorage.setItem('konetSomDtlSplit', String(Math.round(cur*10)/10)); }catch(e){} }
  sp.addEventListener('mousedown', function(e){ drag=true; sp.classList.add('on'); cols.classList.add('dragging'); e.preventDefault(); });
  document.addEventListener('mousemove', function(e){ if(drag) move(e.clientX); });
  document.addEventListener('mouseup', end);
  window.addEventListener('blur', end);
  sp.addEventListener('touchstart', function(e){ drag=true; sp.classList.add('on'); e.preventDefault(); }, { passive:false });
  document.addEventListener('touchmove', function(e){ if(drag && e.touches[0]) move(e.touches[0].clientX); }, { passive:true });
  document.addEventListener('touchend', end);
  sp.addEventListener('dblclick', function(){ cur=apply(50); try{ localStorage.removeItem('konetSomDtlSplit'); }catch(e){} });
})();
konetGridGrip('card', 'card', 'stockOutMonth');   // 표 상자 바로 밑에 막대(합계줄이 표 안이라 발주서와 같은 꼴) · 보관 konetGridH.stockOutMonth
document.addEventListener('dblclick', function(e){ if(e.target && e.target.closest && e.target.closest('.kgg')) setTimeout(somFit, 0); });   // 처음 높이로 = 자동 맞춤 복귀
/* 엑셀 — 화면 표 그대로(머리 2줄: 사업장 병합 + 품목, 현재고 줄 포함). 부모의 xlsx 라이브러리를 빌려 쓴다(택배납기관리와 같은 방식) */
function somExcel(biz){
  if(!RAW){ toast('먼저 조회하세요.'); return; }
  var m=_somM||somBuild(); if(!m.cols.length){ toast('출력할 자료가 없습니다.'); return; }
  /* ★사업장 엑셀 (biz — 2026-12-04 사용자 「사업장 검색해서 사업장 재고 제출하는데 사업장 엑셀 출력 추가 · 코드에 명칭 현재고 및 해당 사업장 월별 출고현황 시트 분리」 · 「엑셀 출력 형식은 기존 스타일로」) —
       거르기에 친 글자가 «사업장 이름»에 걸린 묶음(g.hit — 화면에서 맨 앞에 오는 칸)만 낸다. 품목으로만 걸린 다른 사업장 · ■ 품목 합계는 뺀다.
       시트 둘 : ① 「사업장 재고」(somBizStockSheet — 품목코드 · 품목명 · 현재고) ② 「월별 출고현황」 = 아래 종전 서식 그대로, 칸만 그 사업장 것(G · C · YT).
       DC 입고는 화면처럼 그 사업장 칸에 합쳐진 수 그대로. 사업장 이름에 안 걸렸으면(거르기 없음 · 품목으로 거름) 안 내고 알린다 */
  var G=m.gord, C=m.cols, YT=m.yms, hs=null, bizHead='', bizTot=0, bizN=0;
  if(biz){
    hs=m.gord.filter(function(gk){ return gk!=='#ALL' && m.grp[gk].hit; });
    if(!hs.length){ toast('🏢 사업장 엑셀은 <b>사업장 이름으로 거른 뒤</b>에 냅니다.<br>거르기 칸에 사업장 이름을 치고 Enter 하세요.'); var qe=document.getElementById('q'); if(qe) qe.focus(); return; }
    G=hs; C=m.cols.filter(function(c){ return hs.indexOf(c.g)>=0; });
    YT={}; m.yord.forEach(function(ym){ var t=0; C.forEach(function(c){ t+=(m.cell[ym+'|'+c.g+'|'+c.cd]||0); }); YT[ym]=t; });
    var seenP={}; hs.forEach(function(gk){ var g=m.grp[gk]; bizTot+=g.tot; g.iord.forEach(function(cd){ if(!seenP[cd]){ seenP[cd]=1; bizN++; } }); });
    bizHead=m.grp[hs[0]].nm+(hs.length>1 ? (' 외 '+(hs.length-1)+'곳') : '');
  }
  /* ★서식 = 납기현황표 「출고장x품목」 엑셀(logistics_demo1 d2 가로표)과 같은 꼴 (2026-11-26 사용자 「엑셀출력도 기존출력 스타일로」) :
       맨 위 조건 줄 · 머리 2줄(사업장 하늘 BDD7EE · 품목 DEEAF6, 줄바꿈) · 현재고 줄(살구 FFF4E6 · 마이너스 빨강) · 합계 칸 노랑 · 값 칸 굵은 숫자 / 빈 칸 옅은 회색 ·
       기간 합계 회색 · 사업장 경계 굵은 세로선(파랑). 스타일본(xlsx-js-style)이 없으면 서식 없이 값만 나간다(종전과 같다). */
  var fr=document.getElementById('frDt').value, to=document.getElementById('toDt').value;
  var aoa=[], meta=[], h1=['년월 / 사업장','합계'], h2=['품목',''], gsCol={};
  var gm=[], ci=2;
  G.forEach(function(gk){ var g=m.grp[gk], n=g.iord.length;
    gsCol[ci]=1;
    h1.push(g.nm+'  ('+num(g.iord.length)+'품목 · '+num(g.tot)+')'); for(var i=1;i<n;i++) h1.push('');
    if(n>1) gm.push({s:{r:1,c:ci},e:{r:1,c:ci+n-1}});
    g.iord.forEach(function(cd){ h2.push(cd+'\n'+shortNm(g.items[cd].nm, g.nm)); }); ci+=n; });
  var W=h1.length;
  var merges=[{s:{r:0,c:0},e:{r:0,c:Math.min(W-1,9)}}, {s:{r:1,c:1},e:{r:2,c:1}}].concat(gm);   /* 조건 줄 · 합계 칸(머리 2줄) · 사업장 묶음 */
  aoa.push([biz ? ('월별 출고현황   「'+bizHead+'」   기간 '+fr+' ~ '+to+'   ·   품목 '+num(bizN)+'종 · 기간 출고 '+num(bizTot))
                : ('월별 출고현황   기간 '+fr+' ~ '+to+'   ·   사업장 '+num(m.gord.filter(function(k){ return k!=='#ALL'; }).length)+'곳 · 품목 '+num(m.nprod)+'종 · 기간 출고 '+num(m.grand||0))]); meta.push('date');
  aoa.push(h1); meta.push('bizhdr');
  aoa.push(h2); meta.push('colhdr');
  var stLab=(RAW && RAW.stockAsOf) ? ('현재고 ('+RAW.stockAsOf.slice(4,6)+'-'+RAW.stockAsOf.slice(6,8)+' 기준)') : '현재고 (지금)';
  var sr=[stLab,''], st=0, any=false, seen={};
  C.forEach(function(c){ var v=m.stock[c.cd]; if(v==null){ sr.push(''); return; } any=true; if(!seen[c.cd]){ seen[c.cd]=1; if(v>0) st+=v; } sr.push(v); });   /* 합계는 마이너스 품목 빼고 (2026-11-26 — 화면과 같게) */
  sr[1]=any?st:''; aoa.push(sr); meta.push('stk');
  if(_somHq){ var hr=['└ 본사 ('+(_somHqNm||'본사')+')', somHqTot({ cols:C, stock:m.stock })]; C.forEach(function(c){ hr.push(m.stock[c.cd]==null ? '' : Math.round(_somHq[c.cd]||0)); }); aoa.push(hr); meta.push('stkhq'); }   /* 본사 재고 줄 (2026-12-17) */
  m.yord.forEach(function(ym){ var r=[ymLabel(ym), (biz && !YT[ym]) ? '' : YT[ym]]; C.forEach(function(c){ var v=m.cell[ym+'|'+c.g+'|'+c.cd]; r.push(v>0?v:''); }); aoa.push(r); meta.push('body'); });
  var tr=['기간 합계',0], g0=0; C.forEach(function(c){ var t=m.grp[c.g].items[c.cd].tot; tr.push(t); if(c.g!=='#ALL') g0+=t; });   /* 품목 합계 열은 두 번 더하지 않는다 */ tr[1]=g0; aoa.push(tr); meta.push('sum');
  var P=window.parent, fn=(biz ? ('사업장재고_'+somFileNm(bizHead)+'_') : '월별출고현황_')+fr.replace(/-/g,'')+'-'+to.replace(/-/g,'')+'.xlsx';
  function byLib(LIB, styled){ var ws=LIB.utils.aoa_to_sheet(aoa);
    ws['!cols']=[{wch:16},{wch:12}].concat(C.map(function(){ return {wch:14}; }));
    ws['!merges']=merges;
    ws['!freeze']={xSplit:2, ySplit:4, topLeftCell:'C5', activePane:'bottomRight', state:'frozen'};
    ws['!pageSetup']={ orientation:'landscape', paperSize:9 };
    if(styled){
      var enc=LIB.utils.encode_cell, LINE={style:'thin', color:{rgb:'9BA7B4'}}, box={top:LINE,bottom:LINE,left:LINE,right:LINE}, NF='#,##0';
      var S={
        dateL:{ font:{bold:true,sz:12,color:{rgb:'1F2A37'}}, alignment:{horizontal:'left',vertical:'center'} },
        bizhdr:{ fill:{fgColor:{rgb:'BDD7EE'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:10}, alignment:{horizontal:'center',vertical:'center',wrapText:true}, border:box },
        colhdr:{ fill:{fgColor:{rgb:'DEEAF6'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:10}, alignment:{horizontal:'center',vertical:'center',wrapText:true}, border:box },
        ymL:{ font:{bold:true,color:{rgb:'10161D'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
        num:{ font:{bold:true,color:{rgb:'1F2A37'},sz:12}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF },
        none:{ fill:{fgColor:{rgb:'F1F3F5'}}, alignment:{horizontal:'center',vertical:'center'}, border:box },
        rtot:{ fill:{fgColor:{rgb:'FFF2CC'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:12}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF },
        sumL:{ fill:{fgColor:{rgb:'F2F2F2'}}, font:{bold:true,color:{rgb:'1F2A37'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
        sumN:{ fill:{fgColor:{rgb:'F2F2F2'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:12}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF },
        stkL:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'8A5B14'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
        stkN:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'137A6C'},sz:12}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF },
        stkNeg:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'C0392B'},sz:12}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF },
        hqL:{ fill:{fgColor:{rgb:'E3EEFB'}}, font:{bold:true,color:{rgb:'1B4F86'},sz:11}, alignment:{horizontal:'left',vertical:'center'}, border:box },
        hqN:{ fill:{fgColor:{rgb:'F3F8FE'}}, font:{bold:true,color:{rgb:'1B4F86'},sz:11}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF },
        hqNeg:{ fill:{fgColor:{rgb:'F3F8FE'}}, font:{bold:true,color:{rgb:'C0392B'},sz:11}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF }
      };
      function put(r,c,s){ var ref=enc({r:r,c:c}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=s; }
      var rowsH=[];
      meta.forEach(function(ty,r){ var c, h=null, row=aoa[r]||[];
        if(ty==='date'){ put(r,0,S.dateL); h=24; }
        else if(ty==='bizhdr'){ for(c=0;c<W;c++) put(r,c,S.bizhdr); h=34; }
        else if(ty==='colhdr'){ for(c=0;c<W;c++) put(r,c,S.colhdr);
          var ln=3; row.forEach(function(v){ var t=''+(v==null?'':v); if(t) ln=Math.max(ln, Math.min(10, Math.ceil(t.length/7))); }); h=Math.max(48, 13*ln+8); }
        else if(ty==='stk'){ put(r,0,S.stkL); put(r,1,S.stkN); for(c=2;c<W;c++){ var sv=row[c]; put(r,c, (sv===''||sv==null) ? S.none : (+sv<0 ? S.stkNeg : S.stkN)); } h=24; }
        else if(ty==='stkhq'){ put(r,0,S.hqL); put(r,1,S.hqN); for(c=2;c<W;c++){ var hv=row[c]; put(r,c, (hv===''||hv==null) ? S.none : (+hv<0 ? S.hqNeg : S.hqN)); } h=21; }
        else if(ty==='body'){ put(r,0,S.ymL); put(r,1,S.rtot); for(c=2;c<W;c++){ var bv=row[c]; put(r,c, (bv===''||bv==null) ? S.none : S.num); } h=22; }
        else if(ty==='sum'){ put(r,0,S.sumL); for(c=1;c<W;c++) put(r,c,S.sumN); h=24; }
        rowsH.push(h?{hpx:h}:{}); });
      /* 사업장 경계 굵은 세로선 — 머리줄부터 기간 합계까지 같은 열에(가로표와 같은 규칙). 서식 객체는 칸끼리 공유하므로 그 칸만 복사본에 얹는다 */
      var GSB={style:'medium', color:{rgb:'2F5597'}};
      meta.forEach(function(ty,r){ if(ty==='date') return;
        Object.keys(gsCol).forEach(function(k){ var cell=ws[enc({r:r,c:+k})]; if(!cell) return; var s=JSON.parse(JSON.stringify(cell.s||{})); s.border=s.border||{}; s.border.left=GSB; cell.s=s; }); });
      ws['!rows']=rowsH;
    }
    var wb=LIB.utils.book_new(); if(biz) LIB.utils.book_append_sheet(wb, somBizStockSheet(LIB, styled, m, hs, bizHead), '사업장 재고');
    LIB.utils.book_append_sheet(wb,ws,'월별 출고현황'); LIB.writeFile(wb,fn); toast('<b>'+esc(fn)+'</b><br>엑셀 파일을 내려받았습니다.', '📥'); }
  try{ if(P && P.ssLoadStyleXlsx){ P.ssLoadStyleXlsx(function(XS){ var LIB=XS||P.XLSX; if(LIB) byLib(LIB, !!XS); else toast('엑셀 모듈을 못 불러왔습니다.'); }); return; } }catch(e){}
  if(P && P.XLSX){ byLib(P.XLSX, false); return; }
  toast('엑셀 모듈은 물류관리 메인 안에서만 씁니다.');
}
/* 파일 이름에 못 쓰는 글자를 뺀다(사업장 이름에 / 나 : 가 있을 수 있다) */
function somFileNm(t){ var bad='/:*?"<>|'+String.fromCharCode(92), o='', i, ch; t=''+(t||''); for(i=0;i<t.length;i++){ ch=t.charAt(i); o+=(bad.indexOf(ch)>=0 || ch.charCodeAt(0)<32) ? ' ' : ch; } o=o.split(' ').filter(function(x){ return x; }).join(' '); return (o.length>40 ? o.slice(0,40) : o) || '사업장'; }
/* ★사업장 엑셀의 첫 시트 「사업장 재고」 (2026-12-04 사용자 「사업장 검색해서 사업장 재고 제출하는데 사업장 엑셀 출력 추가 · 코드에 명칭 현재고 및 해당 사업장 월별 출고현황 시트 분리」 · 「엑셀 출력 형식은 기존 스타일로」) —
     줄 = 그 사업장 칸의 품목(화면 · 둘째 시트와 같은 차례), 칸 = 품목코드 · 품목명 · 현재고. 사업장이 둘 넘게 걸렸으면 맨 앞에 「사업장」 칸.
     현재고는 화면 「현재고」 줄과 같은 수(사업장과 무관한 품목 잔량 · 마이너스도 그대로 빨강). 색은 월별 출고현황 엑셀과 같다(머리 하늘 BDD7EE · 현재고 살구 FFF4E6).
     ⚠기간 안에 그 사업장으로 나간 적이 있는 품목만 나온다(화면이 그렇다) — 재고는 있는데 기간에 출고가 없던 품목은 기간을 넓혀야 든다 */
function somBizStockSheet(LIB, styled, m, hs, head){
  var multi=hs.length>1, o=multi?2:1, W=3+o, as=(RAW && RAW.stockAsOf) ? String(RAW.stockAsOf) : '', d=new Date();
  var asL=(as.length===8) ? (as.slice(0,4)+'-'+as.slice(4,6)+'-'+as.slice(6,8)) : (d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2));
  /* 맨 앞 「번호」 칸 (2026-12-04 사용자 「사업장 현재재고 출력 앞에 번호 표시」) — 1 부터 이어 센다(사업장이 여럿이어도 끊지 않는다). o = 품목코드 칸 자리 */
  var aoa=[[''], ['번호'].concat(multi?['사업장']:[]).concat(['품목코드','품목명','현재고'])], n=0;
  hs.forEach(function(gk){ var g=m.grp[gk]; g.iord.forEach(function(cd){ var v=m.stock[cd]; n++; aoa.push([n].concat(multi?[g.nm]:[]).concat([cd, g.items[cd].nm, v==null?'':v])); }); });
  aoa[0][0]='사업장 재고   「'+head+'」   ·   품목 '+num(n)+'종   ·   현재고 '+asL+' 기준';
  var ws=LIB.utils.aoa_to_sheet(aoa);
  ws['!cols']=[{wch:6}].concat(multi?[{wch:28}]:[]).concat([{wch:16},{wch:52},{wch:13}]);
  ws['!merges']=[{s:{r:0,c:0},e:{r:0,c:W-1}}];
  ws['!freeze']={xSplit:0, ySplit:2, topLeftCell:'A3', activePane:'bottomLeft', state:'frozen'};
  ws['!pageSetup']={ orientation:'portrait', paperSize:9 };
  if(styled){
    var enc=LIB.utils.encode_cell, LINE={style:'thin', color:{rgb:'9BA7B4'}}, box={top:LINE,bottom:LINE,left:LINE,right:LINE}, NF='#,##0';
    var S={
      dateL:{ font:{bold:true,sz:12,color:{rgb:'1F2A37'}}, alignment:{horizontal:'left',vertical:'center'} },
      hdr:{ fill:{fgColor:{rgb:'BDD7EE'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:10}, alignment:{horizontal:'center',vertical:'center',wrapText:true}, border:box },
      biz:{ fill:{fgColor:{rgb:'DEEAF6'}}, font:{bold:true,color:{rgb:'1F2A37'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
      cd:{ font:{bold:true,color:{rgb:'10161D'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
      nm:{ font:{color:{rgb:'1F2A37'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
      no:{ font:{color:{rgb:'4A5866'}}, alignment:{horizontal:'center',vertical:'center'}, border:box },
      stkN:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'137A6C'},sz:12}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF },
      stkNeg:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'C0392B'},sz:12}, alignment:{horizontal:'center',vertical:'center'}, border:box, numFmt:NF },
      none:{ fill:{fgColor:{rgb:'F1F3F5'}}, alignment:{horizontal:'center',vertical:'center'}, border:box }
    };
    var put=function(r,c,s){ var ref=enc({r:r,c:c}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=s; }, rowsH=[{hpx:24},{hpx:26}], r, c;
    put(0,0,S.dateL); for(c=0;c<W;c++) put(1,c,S.hdr);
    for(r=2;r<aoa.length;r++){ var sv=aoa[r][o+2];
      put(r,0,S.no); if(multi) put(r,1,S.biz);
      put(r,o,S.cd); put(r,o+1,S.nm); put(r,o+2, (sv===''||sv==null) ? S.none : (+sv<0 ? S.stkNeg : S.stkN)); rowsH.push({hpx:22}); }
    ws['!rows']=rowsH;
  }
  return ws;
}
/* ★탭 (2026-12-04) — 'M' 월별출고현황 · 'V' 매입처별조회. 기간 · [조회]는 같이 쓰고, 표와 조건 줄 단추는 CSS(.wrap.vtab)가 가른다.
     V 로 가면 som-vendor.js 가 그 자리를 채운다(받아 둔 것이 같은 기간이면 다시 묻지 않는다). M 으로 돌아오면 표 높이를 다시 맞춘다 */
function somTab(t){
  var w=document.querySelector('.wrap'); if(!w) return;
  var v=(t==='V'); w.classList.toggle('vtab', v);
  var bs=document.querySelectorAll('#somTabs .tab'), i; for(i=0;i<bs.length;i++) bs[i].classList.toggle('on', bs[i].getAttribute('data-tab')===(v?'V':'M'));
  if(v){ if(typeof window.somVendorShow==='function') window.somVendorShow(); else toast('매입처별조회 모듈을 못 불러왔습니다 — Ctrl+F5 로 새로고침해 보세요.'); }
  else { somOvPos(); somFit(); }
}
/* 도움말 — 지금 탭의 글(#somHelpM · #somHelpV)을 창에 옮겨 보인다 (2026-12-04 「설명은 도움말 버튼으로」) */
function somHelp(){
  var w=document.querySelector('.wrap'), v=!!(w && w.classList.contains('vtab')), src=document.getElementById(v?'somHelpV':'somHelpM'), p=document.getElementById('somHelpPop');
  if(!src || !p) return;
  document.getElementById('somHelpTt').textContent=v ? '🏭 매입처별조회 도움말' : '📦 월별출고현황 도움말';
  document.getElementById('somHelpBody').innerHTML=src.innerHTML; p.classList.add('on');
}
function somHelpClose(){ var p=document.getElementById('somHelpPop'); if(p) p.classList.remove('on'); }
document.addEventListener('keydown', function(ev){ var p=document.getElementById('somHelpPop'); if(ev.key==='Escape' && p && p.classList.contains('on')){ ev.stopPropagation(); ev.preventDefault(); somHelpClose(); } }, true);
somLoad();
/* 셸 메뉴로 다시 들어올 때 — 품목코드(매핑)에서 바꾼 매칭코드를 다음 검색에 쓰게 표만 비운다(목록은 [조회]로) */
window.konetShown=function(){ _somAlias=null; };
</script>
</body>
</html>
