<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>창고별 재고현황</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<script src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<script src="${pageContext.request.contextPath}/assets/vendor/xlsx-js-style/xlsx.bundle.js"></script>   <%-- 엑셀 쓰기(전역 XLSX, 서식 포함) — 재고내용분석과 같은 도구 (2026-12-16) --%>
<!--
  창고별 재고현황 (2026-09-16 신설, P3 창고별 재고 1단계) — 재고 관리 ▸ 창고별 재고현황. 셸 iframe(logiFrame).
  · 한 줄 = 품목, 창고마다 한 칸 + 합계. 원천 = 재고 원장(TBL_STOCK_LEDGER.WH_CD) 창고별 합(selectStockByWh) — 합계는 품목별재고현황과 같은 숫자다.
  · 기존 원장 행은 전부 기본창고(WH1)라, 처음엔 재고가 다 제1창고에 있다 — 창고 이동(창고 관리)으로 옮기면 여기서 갈린다.
  · 종전 「물품동선관리 ▸ 창고별 재고현황」(숫자를 박아 둔 데모)은 이 화면으로 바뀌었다.
  · ★적정재고 전체·본사 (2026-12-16) — 합계 뒤에 「전체 적정 · 본사 재고 · 본사 적정 · 추천」. 전체 = SAFE_STOCK(합계+입고예정과 견줌 → 발주),
    본사 = SAFE_STOCK_HQ(본사 창고 합과 견줌 → 지사 재고만큼 본사로 이동 / 지사에도 없으면 본사 부족). 두 적정 칸은 눌러서 고치고 [💾 적정재고 저장].
    본사 칸이 없는 DB(스크립트 전)면 /prod/safeHqMap.do 가 ok=N → 본사 적정·이동 추천만 감춘다.
-->
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 16px; }
  h2{ margin:0 0 4px; font-size:20px; }
  .sub{ color:#6b7a89; margin-bottom:12px; font-size:12.5px; }
  .sub b{ color:var(--teal); }
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; margin-bottom:12px; }
  .bar input[type=text], .bar input[type=date]{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; background:#fff; }
  .bar label.ck{ display:flex; align-items:center; gap:5px; font-size:13px; color:#37475a; cursor:pointer; white-space:nowrap; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 14px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; }
  .btn:hover{ border-color:var(--teal); }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .cnt{ margin-left:auto; color:#37475a; font-size:13.5px; font-weight:700; background:#eef4f2; border:1px solid #cfe0da; border-radius:14px; padding:5px 13px; white-space:nowrap; }
  .cnt b{ color:var(--teal); font-weight:800; }
  .kpis{ display:flex; gap:10px; flex-wrap:wrap; margin-bottom:12px; }
  .kpi{ background:#fff; border:1px solid var(--bd); border-radius:10px; padding:8px 14px; min-width:150px; }
  .kpi .l{ font-size:11.5px; color:#6b7a89; font-weight:700; }
  .kpi .v{ font-size:19px; font-weight:800; color:#1f2a37; font-variant-numeric:tabular-nums; }
  .kpi.def{ border-color:#9fcfc5; background:#f6fbfa; }
  .kpi.whk{ cursor:pointer; }                                   /* 창고 카드 = 눌러서 그 창고만 보기 (2026-12-16) */
  .kpi.whk:hover{ border-color:#7fa8d6; }
  .kpi.pick{ border:2px solid #1b4f86; background:#eef5fd; padding:7px 13px; }
  .kpi.dimk{ opacity:.5; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; overflow:auto; max-height:calc(100vh - 230px); }
  table.g{ border-collapse:collapse; width:100%; font-size:13.5px; }
  table.g th{ background:#cfe3dd; color:#0b4a40; font-weight:800; font-size:13px; border-bottom:1px solid #a5c7bd; border-right:1px solid #b9d4cc; padding:8px 9px; text-align:center; position:sticky; top:0; z-index:2; white-space:nowrap; }
  table.g th:last-child, table.g td:last-child{ border-right:none; }
  table.g td{ border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5; padding:6px 9px; vertical-align:middle; text-align:center; }
  table.g td.l{ text-align:left; }
  table.g td.r{ text-align:right; font-variant-numeric:tabular-nums; }
  table.g td.code{ font-weight:600; white-space:nowrap; }
  table.g tr:hover td{ background:#e3eefb; }   /* 마우스가 올라간 줄 — 종전 #f7faf9 는 흰 바탕과 거의 같아 안 보였다 (2026-12-16 「선택표시 잘안보임」) */
  /* ★누른 줄 = 고른 줄 (2026-12-16 「선택표시 잘안보임」) — 진한 파랑 바탕 + 남색 위아래 테 + 왼쪽 굵은 띠 + 굵은 글. 다시 누르면 풀림 */
  table.g tbody tr.rsel td{ background:#dceafa !important; color:#14324f !important; font-weight:700; border-top:1px solid #7fa3cc; border-bottom:1px solid #7fa3cc; }   /* 「조금만 흐르게」(2026-12-16) — 종전 #bcd8f5·2px 남색·800 에서 한 단계 옅게 */
  table.g tbody tr.rsel td:first-child{ box-shadow:inset 4px 0 0 #4a78ad; }
  table.g tbody tr[data-cd]{ cursor:pointer; }
  table.g tbody tr.mvsub td{ background:#f4f9fd; border-top:0; padding:3px 8px 5px; font-size:12.5px; color:#2c4a63; text-align:left; }
  table.g tbody tr.mvsub .mvc{ display:inline-block; margin:1px 8px 1px 0; padding:1px 8px; border:1px solid #b9d3ea; border-radius:10px; background:#fff; white-space:nowrap; }
  table.g tbody tr.mvsub .mvc b{ color:#0e5f8a; }
  table.g tr.tot td{ background:#eef4f2; font-weight:800; position:sticky; top:37px; z-index:1; }
  td.neg{ color:var(--red); font-weight:800; }
  /* 적정재고 전체·본사 (2026-12-16) — 칸을 눌러 고친다 · 추천 꼬리표 */
  td.ed{ cursor:pointer; color:#37475a; }
  td.ed:hover{ background:#fffbe6; outline:1px dashed #d9c98a; outline-offset:-2px; }
  td.ed.dirty{ background:#fff7d6; font-weight:800; color:#8a5a00; }
  td.ed .edu{ float:left; margin-left:2px; padding:0 5px; border-radius:8px; background:#fff; border:1px solid #e0c56a; color:#8a5a00; font-size:11.5px; font-weight:800; line-height:17px; cursor:pointer; }   /* 노란 칸의 ↩ = 이 칸만 원래 값으로 (2026-12-16) */
  td.ed .edu:hover{ background:#8a5a00; color:#fff; }
  td.ed input{ width:74px; height:26px; text-align:right; border:1px solid var(--teal); border-radius:5px; font-size:13.5px; padding:0 5px; }
  .rc{ display:inline-block; padding:0 7px; border-radius:9px; font-size:11.5px; font-weight:800; white-space:nowrap; margin:1px 2px; }
  .rc.po{ background:#fdecea; color:#c0392b; border:1px solid #f3c1bb; }
  .rc.mv{ background:#e8f1fb; color:#1b4f86; border:1px solid #b9d2ee; }
  .rc.lk{ background:#fff4e0; color:#8a5a00; border:1px solid #f0d49a; }
  th.hqc{ background:#cbdff5 !important; color:#143f6e !important; }
  /* 합계 · 전체 적정 · 본사 재고 · 본사 적정 네 칸 색 구분 (2026-12-18 사용자 「표시 네개는 색깔구분」) — 주황 · 노랑 · 파랑 · 연보라 */
  /* 묶음 경계선 둘 — 창고 칸 시작(규격 뒤) · 합계재고 앞 — 한 단계 진하게 (2026-12-19) */
  table.g thead th:nth-child(4), table.g tbody tr[data-cd] > td:nth-child(4), table.g tr.tot > td:nth-child(2), table.g th.k1, table.g td.k1{ border-left:1px solid #94a7b7 !important; box-shadow:inset 1px 0 0 #94a7b7; }
  table.g th.k1{ background:#fbe3c6 !important; color:#8a4c0d !important; }  table.g td.k1{ background:#fdf3e4; }
  table.g th.k2{ background:#fbf0b8 !important; color:#6b5600 !important; }  table.g td.k2{ background:#fefae3; }
  table.g th.k3{ background:#cfe2f7 !important; color:#1b4f86 !important; }  table.g td.k3{ background:#eaf2fc; }
  table.g th.k4{ background:#e3dbf6 !important; color:#4b3a8a !important; }  table.g td.k4{ background:#f4f0fc; }
  table.g tr.tot td.k1{ background:#f8dcb8; } table.g tr.tot td.k2{ background:#f6e9a6; } table.g tr.tot td.k3{ background:#c3daf3; } table.g tr.tot td.k4{ background:#dad0f1; }
  /* 옮길 창고 콤보 색 (2026-12-18 「표시부분은 구분되게」) — 고름 = 파랑 · 아직 안 고름 = 주황 */
  #mvBox select[data-to]{ font-weight:700; color:#1b4f86; background:#e3efff; border:1.5px solid #8fb6e8 !important; }
  #mvBox select[data-to].none{ color:#b85c00; background:#fff1dc; border-color:#f0b469 !important; }
  #mvBox select[data-to] option, #mvBox select[data-to] optgroup{ background:#fff; color:#1f2a37; font-weight:400; }
  #mvBox th.mvto{ background:#cfe2f7 !important; color:#1b4f86 !important; }
  table.g td.ed.dirty{ background:#fff7d6; }  table.g td.ed:hover{ background:#fffbe6; }
  .hqp{ font-size:11px; font-weight:700; color:#137a6c; }   /* 본사 재고 옆 「+입고예정」 (2026-12-16) */
  td.zero{ color:#b8c2cc; }
  .empty{ padding:40px; text-align:center; color:#8a98a8; }
  /* 찾기 표시 (2026-12-16 「검색시 선택표시 진하게」) — 지금 줄 = 진한 노랑 + 남색 테 + 굵게 / 같이 걸린 다른 줄 = 옅은 노랑 */
  /* 찾기 표시 = 노랑을 없애고 «고른 줄»(파랑 rsel)과 같게 (2026-12-16 사용자 「노란색 제거 노란색 밑있는것처럼 · 검색했는지 다른것 선택하면 선택되게」) —
     찾으면 그 줄이 고른 줄이 되고(아래 창고 이동 내역도 그 품목), 다른 줄을 누르면 그 줄로 옮겨 간다. 표시가 둘(노랑·파랑)이라 어느 것이 고른 것인지 헷갈렸다. qhit·qcur 꼬리는 ▲▼ 이동용으로만 남긴다 */
  /* ── 가운데 막대 + 아래 「일자별 입·출고」 (2026-12-16 사용자 「중간에 막대로 축소확대 · 상단 클릭시 일자별로 출고내역 · 어디에서 출고 몇개 어디로 몇개 입고」) ── */
  .vsp{ height:12px; margin:3px 0; cursor:row-resize; display:flex; align-items:center; justify-content:center; user-select:none; }
  .vsp span{ display:block; width:64px; height:5px; border-radius:3px; background:#c9d4df; }
  .vsp:hover span, .vsp.drag span{ background:#1b4f86; width:96px; }
  .hist{ background:#fff; border:1px solid var(--bd); border-radius:10px; }
  .hist .hh{ display:flex; align-items:center; gap:10px; flex-wrap:wrap; padding:8px 12px; border-bottom:1px solid #e6edf3; background:#f7fafc; border-radius:10px 10px 0 0; font-size:13px; }
  .hist .hh b{ font-size:14px; color:#1f2a37; }
  .htabs{ display:inline-flex; gap:4px; }
  .htab{ height:30px; padding:0 14px; border:1px solid #c5d3e0; background:#fff; border-radius:7px; font-size:13.5px; font-weight:700; color:#55667a; cursor:pointer; white-space:nowrap; }
  .htab.on{ background:#1b4f86; border-color:#1b4f86; color:#fff; }
  .hist .hh input[type=date]{ height:28px; border:1px solid var(--bd); border-radius:6px; font-size:12.5px; padding:0 6px; }
  .hist .hh select{ height:28px; border:1px solid var(--bd); border-radius:6px; font-size:12.5px; padding:0 6px; }
  .hist .hb{ overflow:auto; }
  .hist .hint{ padding:22px; text-align:center; color:#8a98a8; font-size:13px; }
  .hsum{ font-size:12px; color:#4a5a6b; }
  .hsum .hw{ display:inline-block; margin-right:10px; white-space:nowrap; }
  table.hg{ border-collapse:collapse; width:100%; font-size:13px; }
  table.hg th{ background:#d5e2ef; color:#16324f; font-weight:800; font-size:13.5px; padding:6px 8px; border-bottom:1px solid #a9bdd2; border-right:1px solid #c3d2e1; position:sticky; top:0; z-index:1; white-space:nowrap; }
  table.hg td{ padding:5px 8px; border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5; vertical-align:top; }
  table.hg th:last-child, table.hg td:last-child{ border-right:none; }
  table.hg td.d{ white-space:nowrap; font-weight:700; color:#2c3e50; }
  table.hg td.r{ text-align:right; font-variant-numeric:tabular-nums; white-space:nowrap; }
  table.hg tr:hover td{ background:#f5f9fd; }
  table.hg.hmv{ width:100%; table-layout:fixed; }
  table.hg.hall{ width:100%; }  table.hg.hall td{ vertical-align:middle; font-size:14px; }  table.hg.hall td.c{ text-align:center; }  table.hg.hall td.r{ text-align:right; }  table.hg.hall tbody tr{ cursor:pointer; }  table.hg.hall tbody tr:hover td{ background:#eef5fd; }
  table.hg.hmv2{ width:100%; table-layout:fixed; }  table.hg.hmv2 td{ vertical-align:middle; font-size:14px; }  table.hg.hmv2 td.c{ text-align:center; }  table.hg.hmv2 td.r{ text-align:right; }   /* 창고 이동 표 = 끝까지 채우고 일자 밖 세 칸(이동·재고·메모)을 똑같은 폭으로 (2026-12-16 「1번까지 채우고 3개 영역 균등하게」) */
  .hc{ display:inline-block; margin:1px 6px 1px 0; white-space:nowrap; }
  .hc em{ font-style:normal; display:inline-block; padding:0 6px; border-radius:8px; font-size:11.5px; font-weight:800; margin-right:3px; }
  .hc b{ font-variant-numeric:tabular-nums; }
  .hc small{ color:#7a8896; margin-left:3px; }
  .hc.in em{ background:#e3f4ee; color:#137a6c; border:1px solid #b5ddd0; }
  .hc.in b{ color:#137a6c; }
  .hc.out em{ background:#fdeeed; color:#b03a2e; border:1px solid #f1c4bf; }
  .hc.out b{ color:#b03a2e; }
  .hc.mv em{ background:#e8f1fb; color:#1b4f86; border:1px solid #b9d2ee; }
  .hc.pu em{ background:#e6f4ef; color:#137a6c; border:1px solid #a9d8c8; }   /* 지사 매입 입고 (2026-12-17) */
  .hc.adj em{ background:#fff4e0; color:#8a5a00; border:1px solid #f0d49a; }
  .hc.pd{ opacity:.75; border:1px dashed #c0392b; border-radius:6px; padding:0 4px; }
  .hbad{ display:inline-block; margin-left:5px; padding:0 6px; border-radius:8px; font-size:10.5px; font-weight:800; background:#fdecea; color:#c0392b; border:1px solid #f3c1bb; vertical-align:1px; }
  .neg{ color:#c0392b; }
</style>
</head>
<body>
<div class="wrap">
  <h2>🏬 창고별 재고현황</h2>
  <%-- 설명 세 줄 → 한 줄 (2026-12-17 사용자 그림 「간단하게 한줄로」) — 긴 설명은 마우스를 올리면(title) 보인다 --%>
  <div class="sub" style="white-space:nowrap; overflow:hidden; text-overflow:ellipsis"><span title="품목마다 창고별 재고와 합계. 합계는 품목별재고현황과 같은 숫자입니다. 창고 사이 이동은 창고별재고관리 ▸ 창고 관리에서.">합계 = 품목별재고현황 · 이동은 <b>품목 줄을 눌러 아래에서</b></span><span id="dcNote"></span><span id="hqNote"></span> <span style="color:#8a98a8; cursor:help" title="각 항목에 마우스를 올리면 자세한 설명이 나옵니다.">ⓘ</span></div>
  <div class="bar">
    <%-- 찾기 = 거르지 않고 «그 줄로 간다» (2026-12-16 사용자 「검색하면 그위치로 가게 선택표시되게」 · 「검색시 선택표시 진하게」) — Enter 다음 · Shift+Enter 이전 --%>
    <input type="text" id="q" placeholder="품목코드 · 품목명 찾기 (Enter)" title="품목코드나 품목명 일부를 넣고 Enter — 목록은 그대로 두고 그 품목 줄로 가서 진하게 표시합니다. Enter 를 또 누르면 다음, Shift+Enter 는 이전." style="width:220px">
    <span id="qNav" style="display:none; white-space:nowrap; font-size:12.5px; font-weight:800; color:#1b4f86"><span id="qCnt"></span>
      <button type="button" class="btn" style="padding:2px 7px; min-width:0" onclick="qFind(-1)" title="이전 (Shift+Enter)">▲</button><button type="button" class="btn" style="padding:2px 7px; min-width:0" onclick="qFind(1)" title="다음 (Enter)">▼</button></span>
    <input type="date" id="asOf" title="기준일 — 비우면 지금 현재고, 날짜를 넣으면 그날까지의 재고" onchange="load()">
    <button class="btn btn-teal" onclick="load()">🔍 조회</button>
    <%-- 창고 골라 보기 (2026-12-16 사용자 「각 창고별 선택해서 볼수있게」) — 전체 / 사업장 전체 / 창고 하나. 위 창고 카드를 눌러도 된다 --%>
    <select id="whSel" onchange="render()" title="볼 창고 — 고르면 그 창고 칸만 보이고, 그 창고에 재고가 있는 품목만 나옵니다. 위의 창고 카드를 눌러도 됩니다." style="height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; font-weight:700; color:#1b4f86"><option value="">전체 창고</option></select>
    <label class="ck"><input type="checkbox" id="hideZero" checked onchange="render()"> 재고 0 품목 숨김</label>
    <label class="ck" title="기본창고(본사 1A)가 아닌 창고에 재고가 있는 품목만 — 본사로 옮길 것을 찾을 때"><input type="checkbox" id="onlyOut" checked onchange="render()"> 본재고 이외 재고만</label>
    <label class="ck"><input type="checkbox" id="onlySplit" onchange="render()"> 두 창고 이상에 있는 품목만</label>
    <%-- 적정재고 미달 (2026-09-16 P1-c 후반) — 적정재고는 품목 단위라 창고별이 아니라 <b>합계</b> 로 본다 --%>
    <label class="ck" style="color:#c0392b;font-weight:700" title="「합계 + 입고예정」이 적정재고에 못 미치는 품목만. 적정재고는 품목 단위라 창고별로 나뉘지 않습니다."><input type="checkbox" id="onlyShort" onchange="render()"> 전체 미달만</label>
    <label class="ck" style="color:#1b4f86;font-weight:700" title="본사 적정재고를 넣은 품목 중 「본사 창고 재고 + 본사로 들어올 입고예정」이 본사 적정재고에 못 미치는 품목(업무 알림판 창고별재고의 「본사 적정재고 부족」과 같은 기준). 지사에 재고가 있으면 「본사로 이동」, 없으면 「본사 부족」으로 나옵니다."><input type="checkbox" id="onlyHqShort" onchange="render()"> 본사 미달만</label>
    <button class="btn btn-teal" id="safeSaveBtn" style="display:none" onclick="safeSave()">💾 적정재고 저장</button>
    <%-- 저장 전 되돌리기 (2026-12-16 사용자 「원위치기능도 저장전에」) — 고친 칸 전부를 원래 값으로. 한 칸만은 노란 칸의 ↩ --%>
    <button class="btn" id="safeUndoBtn" style="display:none" onclick="safeUndoAll()" title="아직 저장하지 않은 고침을 모두 원래 값으로 되돌립니다 (한 칸만 되돌리려면 노란 칸의 ↩)">↩ 원래대로</button>
    <label class="ck" style="color:#0e5f8a;font-weight:700" title="켜면 품목 줄 바로 밑에 그 품목의 창고 이동 내역(아래 칸 「최근 n일」 기간)을 같이 보여 줍니다"><input type="checkbox" id="mvAlso" checked onchange="mvAlsoTog()"> 창고이동 같이조회</label>
    <button class="btn" id="kpiTog" onclick="kpiFold()" title="창고별 수량 카드 줄을 펼치거나 접습니다 (이 PC 에 기억)">▾ 창고 카드</button>
    <button class="btn" onclick="excel()">📥 엑셀출력</button>
    <span class="cnt" id="cnt">—</span>
  </div>
  <div class="kpis" id="kpis" style="display:none"></div>
  <script>
  /* 창고 카드 줄 = 처음엔 접힘 (2026-12-19 「표시 기본은 접기」) — 펼친 것만 이 PC 에 기억 */
  function kpiFoldApply(){ var on=false; try{ on=(localStorage.getItem("konet.whStock.kpiOpen")==="Y"); }catch(e){} var k=document.getElementById("kpis"), b=document.getElementById("kpiTog"); if(k) k.style.display=on?"":"none"; if(b) b.textContent=(on?"▴ 창고 카드 접기":"▾ 창고 카드"); try{ window.dispatchEvent(new Event("resize")); }catch(e){} }
  function kpiFold(){ var on=false; try{ on=(localStorage.getItem("konet.whStock.kpiOpen")==="Y"); localStorage.setItem("konet.whStock.kpiOpen", on?"N":"Y"); }catch(e){} kpiFoldApply(); }
  kpiFoldApply();
  </script>
  <div class="card" id="gridCard"><table class="g" id="grid"><thead id="head"></thead><tbody id="body"><tr><td class="empty">조회 중…</td></tr></tbody></table></div>
  <div class="vsp" id="vsp" title="끌어서 위 표 · 아래 일자별 내역 크기 조절 — 두 번 누르면 처음 크기"><span></span></div>
  <div class="hist" id="hist">
    <div class="hh">
      <span class="htabs"><button type="button" class="htab on" id="htabProd" onclick="histTab('prod')" title="위 표에서 고른 품목의 창고 이동 등록 · 이동 내역 (기본창고가 아닌 창고로 바로 받은 매입도 함께)">🔁 품목별 창고이동</button><button type="button" class="htab" id="htabAll" onclick="histTab('all')" title="시작일 ~ 종료일 사이의 전체 품목 창고 이동 내역">📋 기간별 조회</button></span>
      <b id="histTitle"></b>
      <select id="histPrd" title="볼 기간 — 기준일(비면 오늘)부터 거꾸로"><option value="7">최근 7일</option><option value="30">최근 30일</option><option value="90" selected>최근 90일</option><option value="180">최근 180일</option><option value="365">최근 1년</option></select>
      <span id="histRange" style="display:none; align-items:center; gap:6px">이동일자 <input type="date" id="histFr" max="9999-12-31"> ~ <input type="date" id="histTo" max="9999-12-31"> <input type="text" id="histQ" placeholder="품목코드 · 품목명" autocomplete="off" style="height:28px; width:170px; border:1px solid var(--bd); border-radius:6px; font-size:12.5px; padding:0 8px" title="품목코드나 품목명 일부 — 치는 대로 걸러집니다 (띄어 쓰면 모두 들어간 것 · Enter = 다시 조회)" oninput="histAllPaint()" onkeydown="if(event.key==='Enter'){ histLoad(); }"> <button type="button" class="btn btn-teal" style="height:28px; padding:0 14px; font-size:12.5px" onclick="histLoad()">조회</button> <button type="button" class="btn" style="height:28px; padding:0 12px; font-size:12.5px" onclick="histAllExcel()" title="지금 조회한 기간의 전체 품목 창고 이동 내역을 엑셀로">📥 엑셀출력</button> <button type="button" class="btn" style="height:28px; padding:0 12px; font-size:12.5px" onclick="histAllPrint()" title="지금 조회한 기간의 전체 품목 창고 이동 내역을 인쇄 (새 창 · A4 가로)">🖨 인쇄</button></span>
      <span class="hsum" id="histSum"></span></div>
    <div id="mvBox" style="display:none; border-bottom:2px solid #d6e1ec"></div>
    <div class="hb" id="histBody"><div class="hint">위 표에서 품목 줄을 누르면 그 품목의 <b>창고 이동 등록</b>(창고마다 한 줄 — 옮길 창고·수량)과 <b>창고끼리 이동 내역</b>·<b>기본창고가 아닌 창고로 바로 받은 매입</b>이 여기 나옵니다. 매입·출고는 품목별재고현황 수불내역에서 봅니다.</div></div>
  </div>
</div>
<script>
var CTX='${pageContext.request.contextPath}';
var _pendWh=null;   /* 품목 × 입고 창고 별 입고예정 {코드:{창고:수량}} — 본사 재고에 더한다. null = 아직 못 받음/옛 서버 → 전부 «창고 정하지 않음»으로 (2026-12-16) */
var _wh=[], _rows=[], _grp=[], _gmap={}, _pend={}, _hq={}, _hqOk=false, _dirty={};   /* _hq = 품목별 본사 적정재고 · _dirty = 아직 저장 안 한 고침 {코드:{s 전체, h 본사}} (2026-12-16) */   /* _pend = 품목별 입고예정(발주 잔량) — 발주서·품목별재고현황과 같은 자료 (2026-09-16) */
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmt(v){ return Math.round(n(v)).toLocaleString(); }
function post(url, body){ return fetch(CTX+url,{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, body:body }); }
function load(){
  document.getElementById('body').innerHTML='<tr><td class="empty">조회 중…</td></tr>';
  post('/prod/whStockList.do','findData=&asOfDt='+encodeURIComponent(document.getElementById('asOf').value||''))
    .then(function(r){ return r.json(); })
    .then(function(j){ _wh=(j&&j.wh)||[]; _rows=(j&&j.data)||[]; group(); whSelFill(); render(); pendLoad(); hqLoad(); mvAlsoLoad(); histLoad();   /* 기준일이 바뀌면 아래 일자별도 */
      if(qText() && _qKey) qFind(0, true); })   /* 찾는 글자가 있으면 다시 조회한 뒤에도 그 줄로 */
    .catch(function(e){ document.getElementById('body').innerHTML='<tr><td class="empty" style="color:#c0392b">조회 오류 — '+esc(e.message)+'</td></tr>'; });
}
/* ★창고이동 같이조회 (2026-12-18 사용자 「창고이동같이조회 체크하면 상단 창고이동내역 같이보이게」)
     · 켜면 /prod/stockMoveList.do 를 한 번 읽어(기간 = 아래 칸 「최근 n일」, 기준일이 있으면 그날까지) 품목별로 묶고, 품목 줄 바로 밑에 이동 줄을 붙인다(최근 이동이 앞).
     · 저장된 목록·재고는 안 바꾼다(보기만). 이동 저장·취소 뒤 load() 가 다시 읽는다. 꺼 두면 묻지 않는다. */
var _mvAll=null, _mvSeq=0;
function mvAlsoOn(){ var e=document.getElementById('mvAlso'); return !!(e && e.checked); }
function mvAlsoTog(){ if(mvAlsoOn()){ _mvAll=null; mvAlsoLoad(); } render(); }
function mvAlsoLoad(){
  if(!mvAlsoOn()) return;
  var my=++_mvSeq, d=parseInt((document.getElementById('histPrd')||{}).value,10)||90, a=(document.getElementById('asOf')||{}).value||'';
  var base=a ? new Date(a.replace(/-/g,'/')) : new Date(); var fr=new Date(base.getTime()-(d-1)*86400000);
  var ymd=function(x){ return x.getFullYear()+'-'+('0'+(x.getMonth()+1)).slice(-2)+'-'+('0'+x.getDate()).slice(-2); };
  post('/prod/stockMoveList.do','fromDt='+ymd(fr)+'&toDt='+encodeURIComponent(a))
    .then(function(r){ return r.json(); })
    .then(function(j){ if(my!==_mvSeq) return; var m={}; ((j&&j.data)||[]).forEach(function(x){ (m[x.prodCd]=m[x.prodCd]||[]).push(x); }); _mvAll=m; render(); })
    .catch(function(){ if(my!==_mvSeq) return; _mvAll={}; render(); });
}
function mvAlsoRow(g, span){
  if(!mvAlsoOn()) return '';
  if(!_mvAll) return '<tr class="mvsub"><td></td><td colspan="'+span+'">🔁 창고 이동 불러오는 중…</td></tr>';
  var l=_mvAll[g.prodCd]; if(!l || !l.length) return '';
  return '<tr class="mvsub"><td></td><td colspan="'+span+'">🔁 '+l.map(function(x){ var dt=String(x.trxDt||''); dt=dt.length===8?dt.slice(0,4)+'-'+dt.slice(4,6)+'-'+dt.slice(6):dt;
      return '<span class="mvc" title="'+esc((x.remark?x.remark+' · ':'')+'등록 '+(x.regUser||'')+' '+String(x.regDttm||'').slice(0,16))+'">'+esc(dt)+' '+esc(whNmOf(x.fromWh))+' → <b>'+esc(whNmOf(x.toWh))+'</b> '+fmt(x.qty)+'</span>'; }).join('')+'</td></tr>';
}
/* 창고 열 = 사용 중인 창고 + 원장에 실제로 있는 창고(사용을 껐어도 재고가 남아 있으면 보여야 한다) */
function whCols(){
  var seen={}, cols=[];
  _wh.forEach(function(w){ if(w.useYn==='Y'){ cols.push(w); seen[w.whCd]=1; } });
  _rows.forEach(function(r){ if(!seen[r.whCd]){ var w=_wh.filter(function(x){ return x.whCd===r.whCd; })[0]; cols.push(w||{ whCd:r.whCd, whNm:r.whCd }); seen[r.whCd]=1; } });
  return cols;
}
/* ★창고 골라 보기 (2026-12-16 사용자 「각 창고별 선택해서 볼수있게」)
     · #whSel = 전체 창고 / 「본사 전체」처럼 사업장 묶음(S:사업장 — 창고가 둘 이상인 사업장만) / 창고 하나. 위의 창고 카드를 눌러도 고른다(다시 누르면 전체).
     · 고르면 : 표의 창고 칸은 고른 것만 · 「재고 0 품목 숨김」은 «고른 창고에 재고가 없는 품목»을 숨긴다 · 엑셀도 같은 칸.
     · 합계(→「전체 합계」)·적정·본사 재고·추천은 그대로 전 창고 기준이다 — 고르는 것은 «보는 범위»이지 계산이 아니다. */
function whSelFill(){
  var e=document.getElementById('whSel'); if(!e) return;
  var cols=whCols(), keep=e.value, g={}, ord=[], h='<option value="">전체 창고</option>';
  var one=function(w){ return '<option value="'+esc(w.whCd)+'">'+esc(w.whNm)+'</option>'; };
  if(cols.some(function(w){ return w.siteNm; })){
    cols.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
    h+=ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+(k && g[k].length>1 ? '<option value="S:'+esc(k)+'">'+esc(k)+' 전체 ('+g[k].length+'개 창고)</option>' : '')+g[k].map(one).join('')+'</optgroup>'; }).join('');
  } else h+=cols.map(one).join('');
  e.innerHTML=h; e.value=keep; if(e.value!==keep) e.value='';
}
/* 고른 창고 {코드:1} — 전체면 null */
function whSelSet(cols){
  var e=document.getElementById('whSel'), v=e ? e.value : ''; if(!v) return null;
  var set={}, cnt=0;
  cols.forEach(function(w){ if(v.indexOf('S:')===0 ? (w.siteNm||'')===v.slice(2) : w.whCd===v){ set[w.whCd]=1; cnt++; } });
  return cnt ? set : null;
}
function whPick(cd){ var e=document.getElementById('whSel'); if(!e) return; e.value=(e.value===cd) ? '' : cd; if(e.value!==cd && e.value!=='') e.value=''; render(); }
/* ★찾기 = 거르지 않고 그 줄로 간다 (2026-12-16 사용자 「검색하면 그위치로 가게 선택표시되게」 · 「검색시 선택표시 진하게」)
     · 종전에는 찾는 글자를 서버로 보내 «목록을 걸렀다» → 이제 목록은 그대로 두고, 걸린 줄들 중 하나로 굴려 가서 진하게 표시한다(Enter 다음 · Shift+Enter 이전 · ▲▼).
     · 대상 = 지금 표에 보이는 줄(_view). 품목은 있는데 체크·창고 선택에 가려 안 보이면 그렇다고 알려 준다.
     · 굴리기는 표 카드(.card)만 — scrollIntoView 는 바깥 셸까지 굴린다(이 화면은 iframe 안). 다시 그려도(render) 표시는 남는다(qMark). */
var _view=[], _qKey='', _qHits=[], _qIdx=-1, _rowSel='';   /* _rowSel = 눌러서 고른 줄의 품목코드 (2026-12-16) */
/* 찾기 칸 — Enter 다음 · Shift+Enter 이전 · 지우면 표시도 지움 (스크립트로 건다 — 인라인 속성보다 확실) */
(function(){ var e=document.getElementById('q'); if(!e) return;
  e.addEventListener('keydown', function(ev){ if(ev.key==='Enter'){ ev.preventDefault(); qFind(ev.shiftKey?-1:1); } });
  /* ★치는 대로 찾기 (2026-12-16 사용자 「치는데로 선택되게」) — 글자가 바뀌면 0.2초 뒤 첫 줄로(알림 없이). Enter 는 다음 줄 */
  var tm=null; e.addEventListener('input', function(){ qInput(); if(tm) clearTimeout(tm); tm=setTimeout(function(){ tm=null; if(qText()) qFind(1, true); }, 200); }); })();
function qText(){ return String((document.getElementById('q')||{}).value||'').trim().toLowerCase(); }
function qMatch(g, t){ return String(g.prodCd||'').toLowerCase().indexOf(t)>=0 || String(g.prodNm||'').toLowerCase().indexOf(t)>=0; }
function qInput(){ if(!qText()){ _qKey=''; _qHits=[]; _qIdx=-1; qMark(); } }
/* 고른 줄 표시 — 다시 그려도 남는다. 찾기로 간 줄도 «고른 줄»이 된다(찾은 뒤 옆 칸을 볼 때 줄을 놓치지 않게) */
function rowMark(){ Array.prototype.forEach.call(document.querySelectorAll('#body tr[data-cd]'), function(tr){ tr.classList.toggle('rsel', !!_rowSel && tr.getAttribute('data-cd')===_rowSel); }); histSync(); histFit(); }
function qMark(scroll){
  var body=document.getElementById('body'), nav=document.getElementById('qNav'), set={}, cur=(_qIdx>=0 ? _qHits[_qIdx] : null), curTr=null;
  _qHits.forEach(function(c){ set[c]=1; });
  Array.prototype.forEach.call(body.querySelectorAll('tr[data-cd]'), function(tr){ var c=tr.getAttribute('data-cd');
    tr.classList.toggle('qhit', !!set[c] && c!==cur); tr.classList.toggle('qcur', c===cur); if(c===cur) curTr=tr; });
  if(cur && scroll) _rowSel=cur; rowMark();   /* 찾기로 «옮겨 갈 때»만 고른 줄을 바꾼다 — 다시 그릴 때는 사람이 누른 줄을 지킨다 */
  if(nav){ var tq=qText(); nav.style.display=(_qHits.length || tq) ? '' : 'none';
    var qc=document.getElementById('qCnt'); qc.textContent=_qHits.length ? ((_qIdx+1)+' / '+_qHits.length+' ') : (tq ? '없음 ' : ''); qc.style.color=(!_qHits.length && tq) ? '#c0392b' : ''; }   /* 치는 중 못 찾으면 「없음」(빨강) */
  if(scroll && curTr){ var card=body.closest ? body.closest('.card') : null;
    if(card){ var hd=document.getElementById('head'), tot=body.querySelector('tr.tot'), top=(hd?hd.offsetHeight:0)+(tot?tot.offsetHeight:0);
      card.scrollTop=Math.max(0, curTr.offsetTop - top - Math.max(0, Math.round((card.clientHeight - top - curTr.offsetHeight)/3))); } }
}
/* dir = 1 다음 · -1 이전 · 0 처음(다시 조회 뒤). quiet = 못 찾아도 알림 없이 */
function qFind(dir, quiet){
  var t=qText(); if(!t){ qInput(); return; }
  var hits=_view.filter(function(g){ return qMatch(g,t); }).map(function(g){ return g.prodCd; });
  if(!hits.length){ _qKey=t; _qHits=[]; _qIdx=-1; qMark();
    if(!quiet && window._toast){ var hid=_grp.filter(function(g){ return qMatch(g,t); }).length;
      _toast(hid ? '「'+t+'」 품목 '+hid+'개가 있지만 지금 표에는 안 보입니다 — 「재고 0 품목 숨김」·미달 체크·창고 선택을 풀어 보세요.' : '「'+t+'」 에 맞는 품목이 없습니다.', 'warn'); }
    return; }
  var was=(_qIdx>=0 ? _qHits[_qIdx] : null), at=(was!=null ? hits.indexOf(was) : -1), same=(t===_qKey);
  _qKey=t; _qHits=hits;
  if(!same) _qIdx=0;                                   /* 새 글자 = 첫 줄부터 */
  else if(!dir) _qIdx=(at>=0 ? at : 0);                /* 다시 조회 = 보던 줄 그대로 */
  else _qIdx=((at<0 ? (dir>0 ? -1 : 0) : at) + dir + hits.length) % hits.length;
  qMark(true);
}
function ldTxt(d){ d=String(d||'').replace(/[^0-9]/g,''); return d.length===8 ? d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6) : '-'; }
function group(){
  var m={};
  _rows.forEach(function(r){ var k=String(r.prodCd||''); if(!k) return;
    var g=m[k]||(m[k]={ prodCd:k, prodNm:r.prodNm||'', spec:r.spec||'', q:{}, tot:0, safe:0, last:'' });
    var ld=String(r.lastDt||''); if(ld>g.last) g.last=ld;   /* 최근 발생일 (2026-12-18) — 창고 중 가장 늦은 원장 일자 */
    g.safe=Math.max(g.safe, n(r.safeStock));   /* 적정재고 — 품목 단위라 창고 줄마다 같은 값 (2026-09-16) */
    g.q[r.whCd]=n(g.q[r.whCd])+n(r.curQty); g.tot+=n(r.curQty); });
  _grp=Object.keys(m).sort().map(function(k){ return m[k]; }); _gmap=m;
}
/* ── 적정재고 미달 (2026-09-16 P1-c 후반) — 가용 = 창고 합계 + 입고예정. 품목별재고현황·발주서와 같은 셈 ── */
function shortOf(g){
  var safe=safeOf(g); if(safe<=0) return null;
  var avail=Math.round(n(g.tot)+n(_pend[g.prodCd]));
  return avail<safe ? { safe:safe, avail:avail, short:safe-avail } : null;
}
/* ★적정재고 전체·본사 (2026-12-16 사용자 「전체 적정재고, 본사 적정재고」 · 「적정재고 전체·본사 진행해줘요」)
     · 전체 적정재고 = 상품마스터 SAFE_STOCK — 「전 창고 합계 + 입고예정」과 견준다 → 모자라면 «발주»
     · 본사 적정재고 = SAFE_STOCK_HQ(새 칸) — «본사 창고 합계»와 견준다 → 모자라면 지사 재고만큼 «본사로 이동», 지사에도 없으면 «본사 부족»
     · 본사 창고 = 창고 관리에서 「본사 = 예」인 창고. 하나도 없으면(지금 쓰는 WH1~3 은 사업장이 비어 있다) 기본창고를 본사로 본다 — hqInfo().fb
     · 두 칸은 눌러서 고치고 [💾 적정재고 저장]으로 한 번에 — 전체는 종전 일괄 저장(/prod/safeStockBulk.do · 출처 M), 본사는 /prod/safeHqSave.do */
function safeOf(g){ var d=_dirty[g.prodCd]; return (d && d.s!=null) ? d.s : Math.round(n(g.safe)); }
function hqSafeOf(g){ var d=_dirty[g.prodCd]; return (d && d.h!=null) ? d.h : Math.round(n(_hq[g.prodCd])); }
function hqInfo(){
  var cols=whCols(), set={}, nm=[];
  cols.forEach(function(w){ if(w.hqYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm); } });
  if(nm.length) return { set:set, nm:nm, fb:false };
  cols.forEach(function(w){ if(w.defaultYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm); } });
  return { set:set, nm:nm, fb:true };
}
/* ★본사로 들어올 입고예정 (2026-12-16 사용자 「본사 재고에 입고예정도 반영해줘요」) — 전체 적정이 「합계 + 입고예정」과 견주는 것과 같은 결.
     · 발주서의 «입고 창고»가 본사 창고인 잔량 + 입고 창고를 정하지 않은 발주서의 잔량(기본창고로 들어오므로 — 기본창고가 본사일 때만).
     · 지사 창고로 들어올 발주는 본사 몫이 아니다. 창고별 자료를 못 받았으면(_pendWh=null) 전부 «정하지 않음»으로 본다. */
function hqPendOf(g, H){
  var m=_pendWh ? (_pendWh[g.prodCd]||{}) : { '':n(_pend[g.prodCd]) }, defHq=H.fb, q=0;
  if(!defHq) _wh.forEach(function(w){ if(w.defaultYn==='Y' && H.set[w.whCd]) defHq=true; });
  Object.keys(m).forEach(function(k){ if(k==='' ? defHq : H.set[k]) q+=n(m[k]); });
  return Math.round(q);
}
/* 본사 쪽 셈 — hq 본사 재고 · pend 본사 입고예정 · safe 본사 적정 · short 모자란 수량 · move 지사에서 옮길 수 있는 수량 · lack 옮겨도 모자란 수량 · plan 어느 지사 창고에서 얼마 */
function hqOf(g, H, cols){
  var hq=0, br=[];
  (cols||whCols()).forEach(function(w){ var q=Math.round(n(g.q[w.whCd])); if(H.set[w.whCd]) hq+=q; else if(q>0) br.push({ whCd:w.whCd, whNm:w.whNm, q:q }); });
  var pend=hqPendOf(g, H);
  var safe=hqSafeOf(g), r={ hq:hq, pend:pend, safe:safe, short:0, move:0, lack:0, plan:[], neg:(hq<0) };
  /* ★본사 재고가 마이너스면 그만큼 더 옮겨야 한다 (2026-12-16 「자동 출고가 빠지는 창고 진행해줘요」) — 자동 출고(발주현황표·정산서)는 본사(기본창고)에서 빠지므로
       «지사로 입고 → 본사에서 출고»면 본사가 마이너스 · 지사에 재고가 남는 것이 정상 흐름이다 ⇒ 본사 적정재고가 없어도 지사 재고만큼 「본사로 이동」을 추천한다.
       본사 적정도 없고 지사에도 재고가 없는 마이너스는 추천할 것이 없다(재고 오류 — 「본사 부족」으로 떠들지 않는다). */
  var sh=Math.max(safe,0)-(hq+pend); if(sh<=0) return r;   /* 가용 = 본사 재고 + 본사 입고예정 (2026-12-16) */
  if(safe<=0 && !br.length) return r;
  r.short=sh; br.sort(function(a,b){ return b.q-a.q; });
  var left=sh; br.forEach(function(b){ if(left<=0) return; var t=Math.min(left,b.q); r.plan.push({ whNm:b.whNm, q:t }); left-=t; });
  r.move=sh-left; r.lack=(safe>0) ? left : 0;
  return r;
}
/* ★본사 미달 = 본사 적정 > 0 이고 (본사 재고 + 본사 입고예정) < 본사 적정 일 때만 (2026-12-21 사용자 「창고별 재고현황도 같은 기준으로」 — 업무 알림판 창고별재고와 같은 기준).
     종전엔 본사 적정이 없어도 «본사 마이너스 + 지사 재고 있음»을 미달로 셌다 — 그 품목은 이제 미달이 아니라 추천 칸의 「본사로 이동」만 그대로 뜬다 */
function hqLackOf(x){ return (_hqOk && x.safe>0 && x.short>0) ? x.short : 0; }
function hqLoad(){
  post('/prod/safeHqMap.do','').then(function(r){ return r.json(); })
    .then(function(j){ _hqOk=!!(j && j.ok==='Y'); _hq=(j&&j.data)||{}; if(_grp.length) render(); })
    .catch(function(){ _hqOk=false; _hq={}; if(_grp.length) render(); });
}
/* 칸을 눌러 고치기 — Enter·칸 밖 = 반영(저장은 아직), Esc = 취소. 원래 값으로 되돌리면 「고침」에서 빠진다 */
function edSet(g, k, v){
  var base=(k==='s') ? Math.round(n(g.safe)) : Math.round(n(_hq[g.prodCd])), d=_dirty[g.prodCd]||{};
  if(v===base) delete d[k]; else d[k]=v;
  if(d.s==null && d.h==null) delete _dirty[g.prodCd]; else _dirty[g.prodCd]=d;
}
/* ★저장 전 되돌리기 (2026-12-16 사용자 「원위치기능도 저장전에」) — 노란 칸의 ↩ = 그 칸만 / [↩ 원래대로] = 고친 것 전부. 저장한 뒤에는 되돌릴 것이 없다(다시 고쳐 저장) */
function edBase(g, k){ return (k==='s') ? Math.round(n(g.safe)) : Math.round(n(_hq[g.prodCd])); }
function edUndo(td){
  var g=_gmap[td.getAttribute('data-cd')], k=td.getAttribute('data-k'); if(!g) return;
  edSet(g, k, edBase(g,k)); render();
}
function safeUndoAll(){
  var nd=Object.keys(_dirty).length; if(!nd) return;
  var go=function(){ _dirty={}; render(); if(window._toast) _toast('고친 '+nd+'품목을 원래 값으로 되돌렸습니다 (저장된 것은 없습니다)','ok'); };
  if(nd>1 && window._confirmBox) _confirmBox({ msg:'아직 저장하지 않은 <b>'+nd+'품목</b>의 적정재고 고침을<br>모두 원래 값으로 되돌릴까요?', icon:'↩️', okText:'원래대로', onOk:go });
  else go();
}
function edCell(td){
  if(td.querySelector('input')) return;
  var g=_gmap[td.getAttribute('data-cd')], k=td.getAttribute('data-k'); if(!g) return;
  var cur=(k==='s') ? safeOf(g) : hqSafeOf(g);
  td.innerHTML='<input type="text" inputmode="numeric" value="'+(cur>0?cur:'')+'">';
  var ip=td.firstChild, done=false;
  var commit=function(save){ if(done) return; done=true;
    if(save){ var raw=String(ip.value||'').replace(/,/g,'').trim(), v=(raw==='') ? 0 : Math.round(Number(raw));
      if(!isFinite(v) || v<0 || v>99999999){ if(window._toast) _toast('적정재고는 0 이상의 숫자로 넣어 주세요.','warn'); }
      else edSet(g, k, v); }
    render(); };
  ip.onkeydown=function(e){ if(e.key==='Enter'){ e.preventDefault(); commit(true); } else if(e.key==='Escape'){ commit(false); } };
  ip.onblur=function(){ commit(true); };
  ip.focus(); if(ip.select) ip.select();
}
function postJson(url, obj){
  return fetch(CTX+url,{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json; charset=UTF-8'}, body:JSON.stringify(obj) })
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t||('HTTP '+r.status)); try{ return JSON.parse(t); }catch(e){ return {}; } }); });
}
function safeSave(){
  var cds=Object.keys(_dirty); if(!cds.length) return;
  var rs=[], rh=[], over=[];
  cds.forEach(function(cd){ var d=_dirty[cd], g=_gmap[cd];
    if(d.s!=null) rs.push({ prodCd:cd, safeStock:d.s, src:'M' });
    if(d.h!=null) rh.push({ prodCd:cd, safeHq:d.h });
    if(g){ var s=safeOf(g), h=hqSafeOf(g); if(h>0 && s>0 && h>s) over.push(cd); } });
  var btn=document.getElementById('safeSaveBtn');
  var go=function(){
    btn.disabled=true;
    var p=Promise.resolve(), miss=[];
    if(rs.length) p=p.then(function(){ return postJson('/prod/safeStockBulk.do',{ rows:rs }); })
      .then(function(j){ miss=miss.concat((j&&j.missCds)||[]); rs.forEach(function(x){ var d=_dirty[x.prodCd]; if(d){ delete d.s; if(d.h==null) delete _dirty[x.prodCd]; } }); });
    if(rh.length) p=p.then(function(){ return postJson('/prod/safeHqSave.do',{ rows:rh }); })
      .then(function(j){ miss=miss.concat((j&&j.miss)||[]); rh.forEach(function(x){ var d=_dirty[x.prodCd]; if(d){ delete d.h; if(d.s==null) delete _dirty[x.prodCd]; } }); });
    p.then(function(){ btn.disabled=false;
        if(miss.length) _alertBox('저장했습니다. 다만 상품마스터에서 찾지 못한 코드 '+miss.length+'개는 빠졌습니다.<br><span style="font-size:13px;color:#3d4d5c">'+esc(miss.slice(0,10).join(' · '))+'</span>',{icon:'⚠️'});
        else if(window._toast) _toast('적정재고 저장 — 전체 '+rs.length+'품목 · 본사 '+rh.length+'품목','ok');
        load(); })
     .catch(function(e){ btn.disabled=false; render();
        _alertBox('적정재고를 저장하지 못했습니다.<br><span style="font-size:13px;color:#3d4d5c">'+esc(e.message)+'</span><br><span style="font-size:13px;color:#3d4d5c">저장 안 된 칸은 노란색으로 남아 있습니다.</span>',{icon:'⚠️'}); });
  };
  if(over.length) _confirmBox({ msg:'본사 적정재고가 전체 적정재고보다 큰 품목이 <b>'+over.length+'</b>개 있습니다.<br><span style="font-size:13px;color:#3d4d5c">'+esc(over.slice(0,8).join(' · '))+(over.length>8?' …':'')+'</span><br>그대로 저장할까요?', icon:'❓', okText:'그대로 저장', onOk:go });
  else go();
}
function pendLoad(){
  post('/mangr/poRemainByProd.do','').then(function(r){ return r.json(); })
    .then(function(j){ var m={}; ((j&&j.data)||[]).forEach(function(x){ if(x.prodCd!=null) m[String(x.prodCd)]=n(x.remainQty); }); _pend=m; if(_grp.length) render(); })
    .catch(function(){});
  /* 입고 창고별 (2026-12-16) — 본사 재고에 더할 몫. 못 받으면 _pendWh=null(전부 «정하지 않음») */
  post('/mangr/poRemainByProdWh.do','').then(function(r){ return r.json(); })
    .then(function(j){ if(!(j && j.ok==='Y')){ _pendWh=null; return; }
      var m={}; (j.data||[]).forEach(function(x){ if(x.prodCd==null) return; var k=String(x.prodCd), w=String(x.whCd==null?'':x.whCd); (m[k]||(m[k]={}))[w]=n((m[k]||{})[w])+n(x.remainQty); });
      _pendWh=m; if(_grp.length) render(); })
    .catch(function(){ _pendWh=null; });
}
function render(){
  var cols=whCols(), hz=document.getElementById('hideZero').checked, os=document.getElementById('onlySplit').checked;
  var vs=whSelSet(cols), vc=vs ? cols.filter(function(w){ return vs[w.whCd]; }) : cols;   /* vc = 보이는 창고 칸 (2026-12-16) — 계산은 늘 cols(전 창고)로 */
  var osh=(document.getElementById('onlyShort')||{}).checked;   /* 전체 미달만 (2026-09-16) */
  var oo=(document.getElementById('onlyOut')||{}).checked;
  var ohq=(document.getElementById('onlyHqShort')||{}).checked; /* 본사 미달만 (2026-12-16) */
  var H=hqInfo(), nS=0, nH=0, nMv=0;
  _grp.forEach(function(g){ if(shortOf(g)) nS++; var x=hqOf(g,H,cols); if(hqLackOf(x)>0){ nH++; if(x.move>0) nMv++; } });
  var l=_grp.filter(function(g){
    /* 「미달만」을 켜면 재고 0 품목도 보인다 — 재고가 하나도 없는 품목이 가장 모자란 품목이다 (2026-12-16) */
    if(hz && !osh && !ohq && vc.every(function(w){ return Math.round(n(g.q[w.whCd]))===0; })) return false;   /* 창고를 골랐으면 그 창고에 재고가 없는 품목 */
    if(os && cols.filter(function(w){ return Math.round(n(g.q[w.whCd]))!==0; }).length<2) return false;
    if(oo && !cols.some(function(w){ return w.defaultYn!=='Y' && Math.round(n(g.q[w.whCd]))!==0; })) return false;   /* 기본창고 밖 재고만 (2026-12-18) */
    if(osh && !shortOf(g)) return false;
    if(ohq && !(hqLackOf(hqOf(g,H,cols))>0)) return false;
    return true; });
  _view=l;   /* 찾기 대상 = 지금 표에 보이는 줄 */
  var sum={}, tot=0, hqSum=0; cols.forEach(function(w){ sum[w.whCd]=0; });
  l.forEach(function(g){ cols.forEach(function(w){ sum[w.whCd]+=n(g.q[w.whCd]); if(H.set[w.whCd]) hqSum+=n(g.q[w.whCd]); }); tot+=g.tot; });
  document.getElementById('kpis').innerHTML=cols.map(function(w){ return '<div class="kpi whk'+(w.defaultYn==='Y'?' def':'')+(vs ? (vs[w.whCd]?' pick':' dimk') : '')+'" onclick="whPick(\''+esc(w.whCd)+'\')" title="누르면 이 창고만 봅니다 (다시 누르면 전체)"><div class="l">'+esc(w.whNm)+(w.defaultYn==='Y'?' · 기본':'')+(H.set[w.whCd]?' · 본사':'')+'</div><div class="v">'+fmt(sum[w.whCd])+' <small style="font-size:12px;color:#6b7a89">EA</small></div></div>'; }).join('')
    +'<div class="kpi"><div class="l">합계</div><div class="v">'+fmt(tot)+' <small style="font-size:12px;color:#6b7a89">EA</small></div></div>'
    +'<div class="kpi" id="kpiShort" title="「합계 + 입고예정」이 전체 적정재고에 못 미치는 품목 — 발주가 필요합니다"><div class="l" style="color:#c0392b">전체 적정재고 미달</div><div class="v" style="color:'+(nS?'#c0392b':'#b8c2cc')+'">'+fmt(nS)+' <small style="font-size:12px;color:#6b7a89">품목</small></div></div>'
    +((_hqOk || nH) ? '<div class="kpi" id="kpiHq" title="「본사 창고 재고 + 본사 입고예정」이 본사 적정재고에 못 미치거나, 본사 재고가 마이너스인데 지사에 재고가 있는 품목 — 그중 지사 재고를 옮기면 되는 품목 수"><div class="l" style="color:#1b4f86">본사 적정재고 미달</div><div class="v" style="color:'+(nH?'#1b4f86':'#b8c2cc')+'">'+fmt(nH)+' <small style="font-size:12px;color:#6b7a89">품목 · 이동 가능 '+fmt(nMv)+'</small></div></div>' : '');
  document.getElementById('cnt').innerHTML='품목 <b>'+l.length+'</b>'+(l.length!==_grp.length?' / '+_grp.length:'')+' · 창고 <b>'+vc.length+'</b>'+(vs?' / '+cols.length:'');
  var hn=document.getElementById('hqNote');
  if(hn){ hn.innerHTML=' · 본사 창고 <b style="color:#1b4f86">'+(H.nm.length?esc(H.nm.join('·')):'없음')+'</b>'+(H.fb?' <span style="color:#b06a00">(기본창고로 대신)</span>':'')+(_hqOk?' · 적정 칸 눌러 고친 뒤 [💾 저장]':' <span style="color:#b06a00">· 본사 적정 DB 스크립트 필요</span>');
    hn.title='적정재고 : 전체는 「합계 + 입고예정」과, 본사는 「본사 창고 재고 + 본사 입고예정」과 견줍니다. 본사 창고 = '+(H.nm.length?H.nm.join(' · '):'없음')+(H.fb?' (본사로 지정된 창고가 없어 기본창고를 본사로 봅니다 — 창고 관리에서 「본사 = 예」)':'')+(_hqOk?' · 적정 칸을 눌러 고친 뒤 [💾 적정재고 저장]':' · 본사 적정재고 칸은 DB 스크립트(20261216_safe_stock_hq.sql) 실행 뒤 열립니다'); }
  var nd=Object.keys(_dirty).length, sb=document.getElementById('safeSaveBtn');
  if(sb){ sb.style.display=nd?'':'none'; sb.textContent='💾 적정재고 저장 ('+nd+'품목)'; }
  var ub=document.getElementById('safeUndoBtn'); if(ub) ub.style.display=nd?'':'none';
  var extra=(_hqOk?5:4);   /* + 최근 발생일 (2026-12-18) */   /* 합계 뒤 칸 수 : 전체 적정 · 본사 재고 [· 본사 적정] · 추천 (추천은 본사 칸이 없어도 「발주」를 보여야 하므로 늘 둔다) */
  document.getElementById('head').innerHTML='<tr><th style="width:120px">품목코드</th><th style="min-width:320px">품목명</th><th style="width:170px; min-width:170px">규격</th>'
    +vc.map(function(w){ return '<th style="width:84px"'+(H.set[w.whCd]?' class="hqc"':'')+' title="'+esc(w.whCd)+(H.set[w.whCd]?' · 본사 창고':'')+'">'+esc(w.whNm)+'</th>'; }).join('')
    +'<th class="k1" style="width:110px"'+(vs?' title="전 창고 합계 — 창고를 골라 봐도 합계·적정·추천은 전 창고 기준입니다"':'')+'>'+(vs?'전체 합계재고':'합계재고')+'</th>'
    +'<th class="k2" style="width:90px" title="전체 적정재고(상품마스터) — 「합계 + 입고예정」이 여기에 못 미치면 합계 칸이 빨강 · 추천에 「발주」. 칸을 누르면 고칩니다.">전체 적정</th>'
    +'<th style="width:100px" class="k3" title="본사 창고 재고 합 — '+esc(H.nm.join(' · '))+'. 옆의 「+숫자」 = 본사로 들어올 입고예정(발주서 입고 창고가 본사이거나 정하지 않은 발주의 잔량) — 본사 적정과 견줄 때 더합니다.">본사 재고</th>'
    +(_hqOk ? '<th style="width:90px" class="k4" title="본사 적정재고 — 「본사 창고 재고 + 본사 입고예정」이 여기에 못 미치면 본사 재고 칸이 파랑 · 추천에 「본사로 이동」. 칸을 누르면 고칩니다.">본사 적정</th>' : '')
    +'<th style="min-width:150px" title="발주 = 전체가 모자람(발주서 관리 [⚠ 추천 발주]) · 본사로 이동 = 본사가 모자라고 지사에 재고가 있음(창고 관리 ▸ 창고 이동) · 본사 부족 = 지사에도 없음">추천</th><th style="width:110px" title="그 품목의 마지막 입고·출고·이동·조정 일자(전 창고 중 가장 늦은 날 · 내일 납기로 이미 올라온 출고면 내일 날짜일 수 있습니다)">최근 발생일</th></tr>';
  if(!l.length){ document.getElementById('body').innerHTML='<tr><td colspan="'+(vc.length+4+extra)+'" class="empty">'+(_grp.length?(vs?'고른 창고에 재고가 있는 품목이 없습니다 — 「재고 0 품목 숨김」을 풀거나 창고를 「전체 창고」로 바꿔 보세요.':'조건에 맞는 품목이 없습니다 — 체크를 풀어 보세요.'):'재고 원장에 자료가 없습니다.')+'</td></tr>'; _qHits=[]; _qIdx=-1; qMark(); return; }
  var cell=function(v){ v=Math.round(n(v)); return '<td class="r'+(v<0?' neg':(v===0?' zero':''))+'">'+(v===0?'-':v.toLocaleString())+'</td>'; };
  var edc=function(g, k, v){ var d=_dirty[g.prodCd], dirty=!!(d && d[k]!=null);
    var b0=edBase(g,k), b0t=(b0>0?fmt(b0):'없음');
    return '<td class="r ed'+(dirty?' dirty':'')+'" data-cd="'+esc(g.prodCd)+'" data-k="'+k+'" title="눌러서 고치기'+(dirty?' — 아직 저장 전 (원래 '+b0t+')':'')+'">'
      +(dirty?'<span class="edu" title="이 칸만 원래 값('+b0t+')으로 되돌리기">↩</span>':'')+(v>0?fmt(v):'<span style="color:#c5ced6">＋</span>')+'</td>'; };
  document.getElementById('body').innerHTML='<tr class="tot"><td class="l" colspan="3">■ 합계 ('+l.length+'품목)</td>'+vc.map(function(w){ return cell(sum[w.whCd]); }).join('')+cell(tot).replace('class="r','class="k1 r')+'<td class="r k2"></td>'+cell(hqSum).replace('class="r','class="k3 r')+(_hqOk?'<td class="r k4"></td>':'')+'<td class="r"></td><td></td></tr>'
    +l.map(function(g){ var sh=shortOf(g), x=hqOf(g,H,cols), rc='';
      if(sh) rc+='<span class="rc po" title="전체 적정 '+fmt(sh.safe)+' · 가용 '+fmt(sh.avail)+'(합계+입고예정) — 발주서 관리 [⚠ 추천 발주] 에서 담을 수 있습니다">발주 '+fmt(sh.short)+'</span>';
      if(x.move>0 && (_hqOk || x.neg)) rc+='<span class="rc mv" title="'+(x.safe>0?'본사 적정 '+fmt(x.safe)+' · ':'')+'본사 재고 '+fmt(x.hq)+(x.neg?' (자동 출고가 본사에서 빠져 마이너스)':'')+(x.pend>0?' + 입고예정 '+fmt(x.pend):'')+' — '+esc(x.plan.map(function(p){ return p.whNm+' '+fmt(p.q); }).join(' · '))+' 을 본사로 (창고 관리 ▸ 창고 이동)">본사로 이동 '+fmt(x.move)+'</span>';
      if(_hqOk && x.lack>0) rc+='<span class="rc lk" title="본사 적정 '+fmt(x.safe)+' · 본사 재고 '+fmt(x.hq)+(x.pend>0?' + 입고예정 '+fmt(x.pend):'')+' — 지사에 옮길 재고가 '+(x.move>0?'모자랍니다':'없습니다')+'. 본사로 들어오는 발주가 필요합니다">본사 부족 '+fmt(x.lack)+'</span>';
      return '<tr data-cd="'+esc(g.prodCd)+'"><td class="code">'+esc(g.prodCd)+'</td><td class="l">'+esc(g.prodNm)+'</td><td class="l">'+esc(g.spec)+'</td>'+vc.map(function(w){ return cell(g.q[w.whCd]); }).join('')
        +'<td class="r k1"'+(sh?' style="color:#c0392b;font-weight:800;background:#fff5f5" title="전체 적정재고 미달 — 적정 '+fmt(sh.safe)+' · 가용 '+fmt(sh.avail)+'(합계+입고예정) · 부족 '+fmt(sh.short)+'"':'')+'><b>'+fmt(g.tot)+'</b>'+(sh?' <span style="font-size:11px">▼'+fmt(sh.short)+'</span>':'')+'</td>'
        +edc(g,'s',safeOf(g)).replace('class="r ed','class="k2 r ed')
        +'<td class="r hqq k3"'+(hqLackOf(x)>0?' style="color:'+(x.neg?'#c0392b':'#1b4f86')+';font-weight:800;background:'+(x.neg?'#fff5f5':'#f1f6fd')+'" title="'+(x.neg?'본사 재고가 마이너스 — 자동 출고는 본사에서 빠집니다. ':'본사 적정재고 미달 — ')+(x.safe>0?'적정 '+fmt(x.safe)+' · ':'')+'본사 재고 '+fmt(x.hq)+(x.pend>0?' + 입고예정 '+fmt(x.pend):'')+' · 부족 '+fmt(x.short)+'"':(x.neg?' style="color:#c0392b;font-weight:800"':(x.pend>0?' title="본사 재고 '+fmt(x.hq)+' + 본사로 들어올 입고예정 '+fmt(x.pend)+' = '+fmt(x.hq+x.pend)+'"':'')))+'>'+(x.hq===0?'<span style="color:#b8c2cc">-</span>':fmt(x.hq))+(x.pend>0?' <span class="hqp">+'+fmt(x.pend)+'</span>':'')+(hqLackOf(x)>0?' <span style="font-size:11px">▼'+fmt(x.short)+'</span>':'')+'</td>'
        +(_hqOk ? edc(g,'h',hqSafeOf(g)).replace('class="r ed','class="k4 r ed') : '')
        +'<td class="l rcs">'+rc+'</td><td class="c" style="white-space:nowrap;color:#3d4d5c">'+ldTxt(g.last)+'</td></tr>'+mvAlsoRow(g, vc.length+3+extra); }).join('');
  rowMark();
  if(_qHits.length){ var tq=qText(), was=_qHits[_qIdx]; _qHits=tq ? l.filter(function(g){ return qMatch(g,tq); }).map(function(g){ return g.prodCd; }) : []; _qIdx=_qHits.indexOf(was); if(_qIdx<0 && _qHits.length) _qIdx=0; qMark(); }   /* 다시 그려도 찾기 표시 유지 */
}
/* ★엑셀 = 기존 서식 (2026-12-16 사용자 「엑셀 기존스타일로」) — 재고내용분석·매출 반품내역(sheetOf)과 같은 꼴 :
     굴림 9 · 제목 17 굵게(두 줄 병합) · 조건 줄(밑줄) · 머리글 하늘(D9EDF7) · 본문 테두리 · 합계 크림(FCF8E3) · 숫자는 숫자(#,##0) · 마이너스·부족은 빨강.
     서식을 쓰려면 이 화면이 싣는 xlsx-js-style(전역 XLSX)이어야 한다 — 셸(parent)의 XLSX 는 서식이 없어 뒤로 미룬다.
     줄 고르는 규칙·칸 차례는 종전 그대로(창고를 골랐으면 그 창고 칸·그 창고 품목). 맨 끝에 합계 줄이 새로 붙는다. */
function xlWch(v){ var w=0; String(v==null?'':v).split('').forEach(function(ch){ w+=(ch.charCodeAt(0)>255?1.8:1); }); return w; }
function xlSheet(LIB, title, cond, head, body, tot, o){
  var N=head.length, E=function(k){ var a=[]; for(var i=0;i<k;i++) a.push(''); return a; };
  var bd={ style:'thin', color:{ rgb:'000000' } }, box={ top:bd, bottom:bd, left:bd, right:bd };
  var aoa=[ [title].concat(E(N-1)), E(N), [cond].concat(E(N-1)), head ], kinds=['t','t','p','h'], W=head.map(function(h){ return xlWch(h)+2; });
  body.forEach(function(r){ aoa.push(r); kinds.push('row'); r.forEach(function(v,i){ if(typeof v==='string') W[i]=Math.max(W[i], Math.min(48, xlWch(v)+2)); }); });
  if(tot){ aoa.push(tot); kinds.push('tot'); }
  var ws=LIB.utils.aoa_to_sheet(aoa);
  if(!LIB.utils.encode_cell) return ws;   /* 서식을 못 쓰는 도구면 값만 */
  for(var r=0;r<aoa.length;r++){ var k=kinds[r], reds=(k==='row' && o.red) ? o.red(aoa[r]) : [];
    for(var c=0;c<N;c++){ var ref=LIB.utils.encode_cell({ r:r, c:c }); if(!ws[ref]) ws[ref]={ t:'s', v:'' };
      var st={ font:{ name:'굴림', sz:9 }, alignment:{ vertical:'center', wrapText:true } };
      if(k==='t'){ st.font={ name:'굴림', sz:17, bold:true }; st.alignment.horizontal='center'; }
      else if(k==='p'){ st.alignment.horizontal='left'; st.border={ bottom:bd }; }
      else if(k==='h'){ st.font.bold=true; st.alignment.horizontal='center'; st.fill={ fgColor:{ rgb:((o.col && o.col[c]) ? o.col[c][0] : ((o.hq||[]).indexOf(c)>=0 ? 'CBDFF5' : 'CFE3DD')) } }; st.border=box; }
      else { st.border=box; st.fill={ fgColor:{ rgb:((o.col && o.col[c]) ? o.col[c][k==='tot'?2:1] : (k==='tot'?'FCF8E3':'FFFFFF')) } }; if(k==='tot') st.font.bold=true;
        st.alignment.horizontal=(o.num && o.num[c]) ? 'right' : ((o.left||[]).indexOf(c)>=0 ? 'left' : 'center');
        if(ws[ref].t==='n' && o.num && o.num[c]) ws[ref].z=o.num[c];
        if(reds.indexOf(c)>=0){ st.font.color={ rgb:'C0392B' }; st.font.bold=true; } }
      ws[ref].s=st; } }
  ws['!merges']=[ { s:{ r:0, c:0 }, e:{ r:1, c:N-1 } }, { s:{ r:2, c:0 }, e:{ r:2, c:N-1 } } ];
  ws['!cols']=W.map(function(w,i){ return { wch:(o.num && o.num[i] ? Math.max(w, 9) : w) }; });
  ws['!rows']=aoa.map(function(x,i){ return { hpt:(i<2?18.75:16.5) }; });
  return ws;
}
function excel(){
  var LIB=(window.XLSX && window.XLSX.utils) ? window.XLSX : (window.parent && window.parent.XLSX);
  if(!LIB){ _alertBox('엑셀 도구를 아직 못 불러왔습니다. 잠시 뒤 다시 눌러 보세요.',{icon:'⚠️'}); return; }
  var cols=whCols(), hz=document.getElementById('hideZero').checked, H=hqInfo();
  var vs=whSelSet(cols), vc=vs ? cols.filter(function(w){ return vs[w.whCd]; }) : cols;   /* 화면에서 고른 창고 칸 그대로 (2026-12-16) */
  var head=['품목코드','품목명','규격'].concat(vc.map(function(w){ return w.whNm; })).concat([vs?'전체 합계재고':'합계재고','전체 적정','발주 부족','본사 재고','본사 입고예정']).concat(_hqOk?['본사 적정','본사 부족','본사로 이동','이동 내역']:[]).concat(['최근 발생일']);
  var body=[], nW=vc.length, iTot=3+nW, T={ w:vc.map(function(){ return 0; }), tot:0, sh:0, hq:0, pend:0, hs:0, mv:0 };
  /* ★줄 = 화면에 보이는 줄 그대로(_view) — 「본재고 이외 재고만」·미달만·두 창고 이상 체크가 엑셀에도 걸린다 (2026-12-18 「엑셀도 변경사항 맞게」) */
  _view.forEach(function(g){ var sh=shortOf(g), x=hqOf(g,H,cols);
    /* 창고를 골랐으면 화면과 같게 — 그 창고에 재고가 없는 품목은 뺀다. 전체일 때는 종전대로(미달 품목은 재고 0 이어도 나온다) */
    if(hz && (vs || (!sh && !(hqLackOf(x)>0) && Math.round(g.tot)===0)) && vc.every(function(w){ return Math.round(n(g.q[w.whCd]))===0; })) return;
    vc.forEach(function(w,i){ T.w[i]+=Math.round(n(g.q[w.whCd])); }); T.tot+=Math.round(g.tot); T.sh+=(sh?sh.short:0); T.hq+=x.hq; T.pend+=x.pend; T.hs+=hqLackOf(x); T.mv+=x.move;
    body.push([g.prodCd,g.prodNm,g.spec].concat(vc.map(function(w){ return Math.round(n(g.q[w.whCd])); })).concat([Math.round(g.tot), safeOf(g)||'', sh?sh.short:'', x.hq, x.pend||''])
      .concat(_hqOk?[x.safe||'', hqLackOf(x)||'', x.move||'', x.plan.map(function(p){ return p.whNm+' '+p.q; }).join(' · ')]:[]).concat([ldTxt(g.last)])); });
  if(!body.length){ _alertBox('내보낼 품목이 없습니다.',{icon:'⚠️'}); return; }
  var tot=['합 계', body.length.toLocaleString()+'품목', ''].concat(T.w).concat([T.tot, '', (T.sh||''), T.hq, (T.pend||'')]).concat(_hqOk?['', (T.hs||''), (T.mv||''), '']:[]).concat(['']);
  var num={}, QF='#,##0', i; for(i=3;i<head.length;i++) num[i]=QF; delete num[head.length-1]; if(_hqOk) delete num[head.length-2];   /* 「이동 내역」은 글자 */
  var hqCols=[]; vc.forEach(function(w,i){ if(H.set[w.whCd]) hqCols.push(3+i); }); hqCols.push(iTot+3, iTot+4); if(_hqOk) hqCols.push(iTot+5, iTot+6, iTot+7, iTot+8);
  var asOf=document.getElementById('asOf').value||'';
  var cond='기준일자 : '+(asOf||'현재')+'   (창고 : '+(vs ? vc.map(function(w){ return w.whNm; }).join(' · ') : '전체 창고 '+cols.length+'곳')+(hz?' · 재고 0 품목 숨김':'')+((document.getElementById('onlyOut')||{}).checked?' · 본재고 이외 재고만':'')
    +' · 본사 창고 = '+(H.nm.join(' · ')||'없음')+' · 합계·적정·본사 재고는 전 창고 기준)';
  var ws=xlSheet(LIB, '[창고별 재고현황]', cond, head, body, tot, { num:num, left:[1,2].concat(_hqOk?[head.length-2]:[]), hq:hqCols,
    col:(function(){ var m={}; m[iTot]=['FBE3C6','FDF3E4','F8DCB8']; m[iTot+1]=['FBF0B8','FEFAE3','F6E9A6']; m[iTot+3]=['CFE2F7','EAF2FC','C3DAF3']; if(_hqOk) m[iTot+5]=['E3DBF6','F4F0FC','DAD0F1']; return m; })(),   /* 화면과 같은 네 칸 색 : 합계재고 주황 · 전체 적정 노랑 · 본사 재고 파랑 · 본사 적정 연보라 [머리, 줄, 합계] */
    red:function(a){ var c=[], j; for(j=3;j<=iTot;j++) if(typeof a[j]==='number' && a[j]<0) c.push(j);
      if(typeof a[iTot+2]==='number' && a[iTot+2]>0) c.push(iTot+2);            /* 발주 부족 */
      if(typeof a[iTot+3]==='number' && a[iTot+3]<0) c.push(iTot+3);            /* 본사 재고 마이너스 */
      if(_hqOk && typeof a[iTot+6]==='number' && a[iTot+6]>0) c.push(iTot+6);   /* 본사 부족 */
      return c; } });
  var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb, ws, '창고별재고');
  LIB.writeFile(wb, '창고별재고현황_'+(vs ? vc.map(function(w){ return w.whCd; }).join('+')+'_' : '')+((asOf||'현재').replace(/-/g,''))+'.xlsx');
}
/* 출고장 → 창고 매핑 안내(2단계 2026-09-16) — 어느 센터 출고가 어느 창고에서 빠지는지 한 줄 */
function dcNote(){
  post('/shipout/dcList.do','').then(function(r){ return r.json(); }).then(function(j){
    var rows=(j&&j.data)||[]; if(!rows.length) return;
    var by={}; rows.forEach(function(r){ var k=r.whCd||''; (by[k]=by[k]||[]).push(r.nm); });
    var nmOf=function(cd){ var w=_wh.filter(function(x){ return x.whCd===cd; })[0]; return w?w.whNm:cd; };
    var parts=Object.keys(by).map(function(k){ return by[k].join('·')+' → <b>'+(k?esc(nmOf(k)):'기본창고')+'</b>'; });
    var _dc=document.getElementById('dcNote'); var _w={}; Object.keys(by).forEach(function(k){ _w[k?nmOf(k):'기본창고']=1; });
    _dc.innerHTML=' · 출고 연동 → <b>'+esc(Object.keys(_w).join('·'))+'</b>';
    _dc.title='출고 자동연동(발주현황표·정산서)이 빠지는 창고 : '+Object.keys(by).map(function(k){ return by[k].join('·')+' → '+(k?nmOf(k):'기본창고'); }).join('  ·  ')+' (창고 관리 ▸ 출고장 → 창고)';
  }).catch(function(){});
}
/* 적정 칸 누르기 (2026-12-16) — 표가 다시 그려져도 살아 있게 tbody 에 한 번만 */
document.getElementById('body').addEventListener('click', function(e){ var td=e.target && e.target.closest ? e.target.closest('td.ed') : null;
  if(!td){ var tr=e.target && e.target.closest ? e.target.closest('tr[data-cd]') : null;   /* 줄 누르기 = 고르기 · 다시 누르면 풀기 (2026-12-16) */
    if(tr){ var cd=tr.getAttribute('data-cd'); _rowSel=(_rowSel===cd) ? '' : cd; rowMark(); }
    return; }
  if(e.target.closest('.edu')){ edUndo(td); return; }   /* ↩ = 이 칸만 되돌리기 (2026-12-16) */
  edCell(td); });
/* ══ 일자별 입·출고 (2026-12-16) — 고른 줄(_rowSel)이 바뀌면 그 품목의 원장 줄을 받아 날짜마다 «어느 창고로 들어오고 · 어느 창고에서 나갔는지». ══
   · 입고 = I·R(매입·반품) · 출고 = O(발주현황표·정산서·판매전표) · 창고 이동 = REF_GB MOVE(같은 REF_NO 의 − 쪽 → + 쪽) · 조정 = 그 밖의 A
   · 마감대기(ACTION_YN P — 판매전표 일마감 전)는 점선으로 따로, 재고·증감에는 안 넣는다(위 표와 같은 셈)
   · 그날 끝 재고 = 기간 앞날까지 창고별 재고(bal) + 그날까지의 증감. 위 표 합계와 같은 식이다 */
var _histCd='', _histSeq=0, _histTm=null, _hist=null;
function histSync(){ if((_rowSel||'')===_histCd) return; _histCd=_rowSel||''; if(_histCd) _histTab='prod'; clearTimeout(_histTm); _histTm=setTimeout(histLoad, 150); }
function ymd(d){ return d.getFullYear()+('0'+(d.getMonth()+1)).slice(-2)+('0'+d.getDate()).slice(-2); }
function dShow(d){ var dt=new Date(+d.slice(0,4), +d.slice(4,6)-1, +d.slice(6,8)); return d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8)+' ('+'일월화수목금토'.charAt(dt.getDay())+')'; }
/* 기본창고(본사 1A)인가 — 기본창고 매입은 수가 많아 아래 칸에 안 넣는다 */
function whIsDef(cd){ var w=_wh.filter(function(x){ return x.whCd===cd; })[0]; return !cd || (w ? w.defaultYn==='Y' : false); }
function whNmOf(cd){ var w=_wh.filter(function(x){ return x.whCd===cd; })[0]; return w ? w.whNm : (cd||'창고 없음'); }
/* ── 품목을 안 골랐을 때 = 기간별 «전체 품목» 창고 이동 목록 (2026-12-19 「창고별 재고현황에 기간별 전체 이동 목록」 — 창고 관리의 창고 이동 칸을 내린 자리)
   기간 = 옆 「최근 n일」(기준일이 있으면 그날까지) · 자료 = /prod/stockMoveList.do(창고이동 같이조회와 같은 조회) · 줄을 누르면 그 품목을 고른다 · [취소] = mvCancel ── */
/* 기간별 조회 — 품목코드·품목명 거르기 (2026-12-19 「품목코드, 품목명조회 추가」) : 받아 둔 목록(_histAllSrc)을 화면에서 거른다(다시 조회 안 함). 엑셀·인쇄는 거른 목록(_histAllRows) 그대로 */
var _histAllSrc=null;
/* 보낸 쪽 = 바로 앞(뒤 + 수량) → 바로 뒤 · 받은 쪽 = 바로 앞(뒤 − 수량) → 바로 뒤. 값이 없으면(옛 서버) 빈 값 */
function mvBalTxt(after, sign, qty){ if(after==null || after==='') return null; var z=n(after); return { a:z+sign*n(qty), z:z }; }
function mvBalTd(after, sign, qty){ var b=mvBalTxt(after, sign, qty); if(!b) return '<td class="c" style="color:#c5ced6">-</td>';
  return '<td class="r" style="white-space:nowrap"><span style="color:#6b7a89">'+fmt(b.a)+' → </span><b'+(b.z<0?' class="neg"':'')+'>'+fmt(b.z)+'</b></td>'; }
function histAllPaint(){
  if(_histTab!=='all' || !_histAllSrc) return;
  var box=document.getElementById('histBody'), all=_histAllSrc.rows, frS=_histAllSrc.fr, toS=_histAllSrc.to;
  var q=(document.getElementById('histQ').value||'').trim(), ws=q.toLowerCase().split(/\s+/).filter(function(x){ return x; });
  var rows=ws.length ? all.filter(function(r){ var t=(String(r.prodCd||'')+' '+String(r.prodNm||'')).toLowerCase(); return ws.every(function(w){ return t.indexOf(w)>=0; }); }) : all, tot=0;
  rows.forEach(function(r){ tot+=n(r.qty); });
  _histAllRows={ fr:frS, to:toS, rows:rows, q:q };
      document.getElementById('histSum').innerHTML='이동 <b>'+rows.length+'</b>건 · 수량 <b>'+fmt(tot)+'</b>'+(q ? ' <span style="color:#b45309">(전체 '+all.length+'건 중)</span>' : '')+' <span style="color:#8a98a8">· 줄을 누르면 그 품목의 이동 등록(첫 탭)으로</span>';
      if(!rows.length){ box.innerHTML='<div class="hint">'+(q && all.length ? '「'+esc(q)+'」에 맞는 품목의 창고 이동이 없습니다 (이 기간 전체 '+all.length+'건).' : '이 기간에 창고 이동이 없습니다.')+'</div>'; histFit(); return; }
      box.innerHTML='<table class="hg hall"><thead><tr><th style="width:104px">이동일자</th><th style="width:112px">품목코드</th><th>품목명</th><th style="width:140px">어디서 (보낸 곳)</th><th style="width:140px">어디로 (받은 곳)</th><th style="width:80px">수량</th><th style="width:130px" title="보낸 창고 재고 — 이 이동 바로 앞 → 바로 뒤">보낸 창고 재고</th><th style="width:130px" title="받은 창고 재고 — 이 이동 바로 앞 → 바로 뒤">받은 창고 재고</th><th style="width:18%">비고</th><th style="width:150px">등록</th><th style="width:64px">작업</th></tr></thead><tbody>'
        +rows.map(function(r){ var d=String(r.trxDt||''); d=d.length===8 ? d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8) : d;
          return '<tr data-p="'+esc(r.prodCd)+'" onclick="histPick(this.getAttribute(\'data-p\'))" title="눌러서 이 품목 고르기"><td class="c">'+esc(d)+'</td><td class="c"><b>'+esc(r.prodCd)+'</b></td><td>'+esc(r.prodNm||'')+'</td>'
            +'<td class="c">'+esc(whNmOf(r.fromWh))+'</td><td class="c"><b style="color:#1b4f86">'+esc(whNmOf(r.toWh))+'</b></td><td class="r"><b>'+fmt(r.qty)+'</b></td>'+mvBalTd(r.fromAfter, +1, r.qty)+mvBalTd(r.toAfter, -1, r.qty)+'<td>'+esc(r.remark||'')+'</td>'
            +'<td class="c" style="color:#6b7a8a;font-size:12.5px">'+esc(String(r.regDttm||'').slice(0,16))+' '+esc(r.regUser||'')+'</td>'
            +'<td class="c"><a href="javascript:void(0)" style="color:#c0392b;font-weight:700" data-ref="'+esc(r.refNo)+'" onclick="event.stopPropagation(); mvCancel(this.getAttribute(\'data-ref\'))">취소</a></td></tr>'; }).join('')
        +'</tbody></table>';
      histFit();
}
function histAll(seq){
  var box=document.getElementById('histBody'); _hist=null;
  var fe=document.getElementById('histFr'), te=document.getElementById('histTo');
  if(!fe.value && !te.value){ var d=new Date(), p=function(x){ return ('0'+x).slice(-2); }; te.value=d.getFullYear()+'-'+p(d.getMonth()+1)+'-'+p(d.getDate()); fe.value=d.getFullYear()+'-'+p(d.getMonth()+1)+'-01'; }   /* 처음 = 이번 달 1일 ~ 오늘 */
  if(fe.value && te.value && fe.value>te.value){ var x=fe.value; fe.value=te.value; te.value=x; }
  var frS=fe.value||'', toS=te.value||'';
  document.getElementById('histTitle').textContent='';
  document.getElementById('histSum').innerHTML='';
  box.innerHTML='<div class="hint">불러오는 중…</div>';
  /* 이동 + 그 이동 바로 뒤 보낸·받은 창고 재고 (2026-12-21 사용자 「보낸 곳 몇 개에서 몇 개로 · 받은 곳 몇 개에서 몇 개로」) — /prod/stockMoveBoard.do. 옛 서버(재시작 전)면 종전 조회로(재고 칸은 「-」) */
  var bd='fromDt='+encodeURIComponent(frS)+'&toDt='+encodeURIComponent(toS);
  post('/prod/stockMoveBoard.do', bd).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .catch(function(){ return post('/prod/stockMoveList.do', bd).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); }); })
    .then(function(j){ if(seq!==_histSeq) return;
      _histAllSrc={ fr:frS, to:toS, rows:(j&&j.data)||[] };
      histAllPaint(); })
    .catch(function(e){ if(seq!==_histSeq) return; box.innerHTML='<div class="hint" style="color:#c0392b">창고 이동 내역을 못 불러왔습니다 — '+esc(e.message)+'</div>'; histFit(); });
}
/* 기간별 조회 탭 엑셀 (2026-12-19 「기간별 조회 탭에도 엑셀출력」) — 마지막으로 조회한 목록 그대로 · 창고별 재고현황 엑셀과 같은 서식(xlSheet) */
var _histAllRows=null;
function histAllExcel(){
  var LIB=(window.XLSX && window.XLSX.utils) ? window.XLSX : (window.parent && window.parent.XLSX);
  if(!LIB){ _alertBox('엑셀 도구를 아직 못 불러왔습니다. 잠시 뒤 다시 눌러 보세요.',{icon:'⚠️'}); return; }
  var d=_histAllRows; if(!d || !d.rows.length){ _alertBox('엑셀로 낼 창고 이동 내역이 없습니다 — 기간을 넣고 [조회]를 먼저 하세요.',{icon:'⚠️'}); return; }
  var dt=function(x){ x=String(x||''); return x.length===8 ? x.slice(0,4)+'-'+x.slice(4,6)+'-'+x.slice(6,8) : x; };
  var head=['이동일자','품목코드','품목명','어디서 (보낸 곳)','어디로 (받은 곳)','수량','보낸 창고 재고','받은 창고 재고','비고','등록일시','등록자'], tot=0;
  var bt=function(after, sign, qty){ var b=mvBalTxt(after, sign, qty); return b ? b.a.toLocaleString()+' → '+b.z.toLocaleString() : ''; };
  var body=d.rows.map(function(r){ tot+=n(r.qty); return [dt(r.trxDt), String(r.prodCd||''), r.prodNm||'', whNmOf(r.fromWh), whNmOf(r.toWh), n(r.qty), bt(r.fromAfter, 1, r.qty), bt(r.toAfter, -1, r.qty), r.remark||'', String(r.regDttm||'').slice(0,16), r.regUser||'']; });
  var ws=xlSheet(LIB, '[창고 이동 내역]', '이동일자 '+(d.fr||'처음')+' ~ '+(d.to||'끝')+' · '+(d.q ? '품목 「'+d.q+'」' : '전체 품목')+' · '+d.rows.length+'건', head, body, ['합계 '+d.rows.length+'건','','','','',tot,'','','','',''], { num:{5:'#,##0'}, left:[2,8] });
  var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb, ws, '창고이동');
  LIB.writeFile(wb, '창고이동내역_'+(d.fr||'').replace(/-/g,'')+'-'+(d.to||'').replace(/-/g,'')+'.xlsx');
}
/* 기간별 조회 탭 인쇄 (2026-12-19 「기간별 조회 탭에 인쇄도」) — 엑셀과 같은 목록·같은 칸. 셸 iframe 이라 여기서 print() 하면 셸이 찍힌다 → 새 창에 표만 그려 그 창이 찍는다 */
function histAllPrint(){
  var d=_histAllRows; if(!d || !d.rows.length){ _alertBox('인쇄할 창고 이동 내역이 없습니다 — 기간을 넣고 [조회]를 먼저 하세요.',{icon:'⚠️'}); return; }
  var dt=function(x){ x=String(x||''); return x.length===8 ? x.slice(0,4)+'-'+x.slice(4,6)+'-'+x.slice(6,8) : x; };
  var tot=0, p2=function(x){ return ('0'+x).slice(-2); }, now=new Date();
  var body=d.rows.map(function(r,i){ tot+=n(r.qty);
    return '<tr><td class="c">'+(i+1)+'</td><td class="c">'+esc(dt(r.trxDt))+'</td><td class="c">'+esc(r.prodCd||'')+'</td><td>'+esc(r.prodNm||'')+'</td><td class="c">'+esc(whNmOf(r.fromWh))+'</td><td class="c">'+esc(whNmOf(r.toWh))+'</td><td class="r">'+fmt(r.qty)+'</td><td class="r">'+(function(b){ return b ? fmt(b.a)+' → '+fmt(b.z) : ''; })(mvBalTxt(r.fromAfter, 1, r.qty))+'</td><td class="r">'+(function(b){ return b ? fmt(b.a)+' → '+fmt(b.z) : ''; })(mvBalTxt(r.toAfter, -1, r.qty))+'</td><td>'+esc(r.remark||'')+'</td><td class="c">'+esc(String(r.regDttm||'').slice(0,16))+'</td><td class="c">'+esc(r.regUser||'')+'</td></tr>'; }).join('');
  var html='<!DOCTYPE html><html lang="ko"><head><meta charset="UTF-8"><title>창고 이동 내역</title><style>'
    + '@page{ size:A4 landscape; margin:0; } *{ box-sizing:border-box; } body{ margin:0; padding:10mm 9mm; font-family:"맑은 고딕","Malgun Gothic",sans-serif; font-size:11px; color:#000; }'
    + 'h1{ font-size:19px; text-align:center; margin:0 0 6px; } .cond{ display:flex; justify-content:space-between; font-size:11.5px; margin-bottom:5px; }'
    + 'table{ width:100%; border-collapse:collapse; } thead{ display:table-header-group; } th,td{ border:1px solid #333; padding:3px 5px; } th{ background:#cfe3dd; font-weight:700; text-align:center; } tr{ page-break-inside:avoid; }'
    + 'td.c{ text-align:center; white-space:nowrap; } td.r{ text-align:right; white-space:nowrap; } tr.tot td{ background:#fcf8e3; font-weight:700; }'
    + 'th,tr.tot td{ -webkit-print-color-adjust:exact; print-color-adjust:exact; } .bar{ margin-bottom:8px; text-align:right; } @media print{ .bar{ display:none; } }'
    + '</style></head><body><div class="bar"><button onclick="window.print()">🖨 인쇄</button> <button onclick="window.close()">닫기</button></div>'
    + '<h1>창고 이동 내역</h1><div class="cond"><span>이동일자 '+esc(d.fr||'처음')+' ~ '+esc(d.to||'끝')+' · '+(d.q ? '품목 「'+esc(d.q)+'」' : '전체 품목')+' · '+d.rows.length+'건</span><span>출력 '+now.getFullYear()+'-'+p2(now.getMonth()+1)+'-'+p2(now.getDate())+' '+p2(now.getHours())+':'+p2(now.getMinutes())+'</span></div>'
    + '<table><thead><tr><th>No</th><th>이동일자</th><th>품목코드</th><th>품목명</th><th>어디서 (보낸 곳)</th><th>어디로 (받은 곳)</th><th>수량</th><th>보낸 창고 재고</th><th>받은 창고 재고</th><th>비고</th><th>등록일시</th><th>등록자</th></tr></thead><tbody>'
    + body + '<tr class="tot"><td class="c" colspan="6">합계 '+d.rows.length+'건</td><td class="r">'+fmt(tot)+'</td><td colspan="5"></td></tr></tbody></table>'
    + '<scr'+'ipt>window.onload=function(){ setTimeout(function(){ window.print(); }, 300); };</scr'+'ipt></body></html>';
  var w=window.open('', '_blank');
  if(!w){ _alertBox('인쇄 창이 막혔습니다 — 브라우저의 팝업 차단을 풀고 다시 눌러 주세요.',{icon:'⚠️'}); return; }
  w.document.open(); w.document.write(html); w.document.close();
}
function histPick(cd){
  if(!_gmap[cd]){ if(window._toast) _toast(cd+' — 지금 재고 목록에 없는 품목입니다', 'warn'); return; }
  var same=(_histCd===cd); _histTab='prod'; _rowSel=cd; rowMark(); if(same) histLoad();
  if(!document.querySelector('#body tr.rsel') && window._toast) _toast('위 표에서는 조건(체크·창고 선택)에 가려 안 보이는 품목입니다 — 아래 칸에는 나옵니다', 'warn');
}
function histPickNone(){ _rowSel=''; rowMark(); }
/* 아래 칸 탭 둘 (2026-12-19 「탭 두개로 — 기존것 첫번째 · 두번째 기간별조회(시작일·종료일·조회)」) : prod = 고른 품목의 이동 등록·내역(기존) / all = 기간별 전체 품목 이동 목록 */
var _histTab='prod';
var HIST_HINT='<div class="hint">위 표에서 품목 줄을 누르면 그 품목의 <b>창고 이동 등록</b>(창고마다 한 줄 — 옮길 창고·수량)과 <b>창고끼리 이동 내역</b>·<b>기본창고가 아닌 창고로 바로 받은 매입</b>이 여기 나옵니다. 전체 품목의 이동은 <b>📋 기간별 조회</b> 탭에서 봅니다.</div>';
function histTab(t){ _histTab=(t==='all')?'all':'prod'; histLoad(); }
function histTabUi(){ var all=_histTab==='all';
  document.getElementById('htabProd').classList.toggle('on', !all); document.getElementById('htabAll').classList.toggle('on', all);
  document.getElementById('histPrd').style.display=all?'none':''; document.getElementById('histRange').style.display=all?'inline-flex':'none'; }
function histLoad(){
  var cd=_histCd, box=document.getElementById('histBody'), seq=++_histSeq;
  histTabUi();
  if(_histTab==='all'){ var mb=document.getElementById('mvBox'); mb.style.display='none'; mb.innerHTML=''; histAll(seq); return; }
  mvPaint();
  if(!cd){ _hist=null; document.getElementById('histTitle').textContent=''; document.getElementById('histSum').innerHTML=''; box.innerHTML=HIST_HINT; histFit(); return; }
  var g=_gmap[cd]||{}, days=+document.getElementById('histPrd').value||30, asOf=(document.getElementById('asOf').value||'').replace(/-/g,'');
  var base=asOf ? new Date(+asOf.slice(0,4), +asOf.slice(4,6)-1, +asOf.slice(6,8)) : new Date();
  var fr=new Date(base.getTime()); fr.setDate(fr.getDate()-(days-1));
  var frDt=ymd(fr), toDt=asOf||'99991231';   /* 기준일이 비면 끝 없음 — 원장 날짜(납기일자)가 오늘보다 뒤인 출고(내일 납기)도 보이게 */
  document.getElementById('histTitle').innerHTML='<span style="color:#1b4f86">'+esc(cd)+'</span> '+esc(g.prodNm||'');
  box.innerHTML='<div class="hint">불러오는 중…</div>';
  post('/prod/whStockHist.do','prodCd='+encodeURIComponent(cd)+'&frDt='+frDt+'&toDt='+toDt).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .then(function(j){ if(seq!==_histSeq) return; _hist={ cd:cd, frDt:frDt, rows:(j&&j.rows)||[], bal:(j&&j.bal)||[], closed:(j&&j.closed)||[] }; histRender(); })
    .catch(function(e){ if(seq!==_histSeq) return; box.innerHTML='<div class="hint" style="color:#c0392b">일자별 내역을 못 불러왔습니다 — '+esc(e.message)+'</div>'; histFit(); });
}
function histLabel(r){
  var g=r.refGb, io=r.ioGb, v=r.vendorNm||'';
  if(g==='PURCH') return io==='I' ? '매입'+(v?' · '+v:'') : '매입 반품'+(v?' · '+v:'');
  if(g==='SHIPOUT') return '발주현황표';
  if(g==='SALES') return io==='O' ? '정산서' : '정산서 반품';
  if(g==='SALE') return '판매전표'+(v?' · '+v:'');
  return (g||'')+(v?' · '+v:'');
}
/* 한 품목의 원장 줄 → 날짜별 묶음 (sim 이 그대로 부른다) */
function histBuild(h){
  var eff=function(r){ return (r.ioGb==='I'||r.ioGb==='R'||r.ioGb==='A') ? n(r.qty) : -n(r.qty); };
  var by={}, order=[], closed={}; (h.closed||[]).forEach(function(d){ closed[String(d)]=1; });
  h.rows.forEach(function(r){ var d=String(r.trxDt||''); if(!by[d]){ by[d]={ d:d, ins:{}, outs:{}, mv:{}, pu:[], adj:{}, pd:{}, net:0, delta:{}, rows:[] }; order.push(d); }
    var x=by[d], q=eff(r), w=r.whCd||'', pend=(r.actYn==='P');
    if(pend){ var kp=w+'|'+histLabel(r); x.pd[kp]=x.pd[kp]||{ wh:w, lb:histLabel(r), q:0 }; x.pd[kp].q+=n(r.qty); return; }
    x.net+=q; x.delta[w]=n(x.delta[w])+q; x.rows.push(r);
    if(r.refGb==='MOVE'){ var m=x.mv[r.refNo]=x.mv[r.refNo]||{ fr:'', to:'', q:0, rm:'', s:n(r.seq), rd:r.regDttm||'', ru:r.regUser||'' }; if(n(r.seq)<m.s) m.s=n(r.seq); if(!m.ru && r.regUser) m.ru=r.regUser; if(!m.rd && r.regDttm) m.rd=r.regDttm; if(r.remark && !m.rm) m.rm=r.remark; if(q<0) m.fr=w; else { m.to=w; m.q+=q; } return; }
    if(r.refGb==='PURCH' && !whIsDef(w)) x.pu.push({ wh:w, q:q, rtn:(r.ioGb==='R'), vn:r.vendorNm||'', no:r.refNo||'', s:n(r.seq), rd:r.regDttm||'', ru:r.regUser||'' });
    /* 입고·출고는 «재고가 늘었나 줄었나»로 가른다 — 매입 반품(PURCH R)은 수량이 음수로 저장돼 재고를 줄이므로 출고 쪽에 선다 */
    var bucket = r.ioGb==='A' ? x.adj : (q<0 ? x.outs : x.ins), lb = r.ioGb==='A' ? '재고조정' : histLabel(r), k=w+'|'+lb;
    bucket[k]=bucket[k]||{ wh:w, lb:lb, q:0 }; bucket[k].q += (r.ioGb==='A' ? q : Math.abs(q)); });
  /* 그날 끝 재고 — 옛날부터 차례로 쌓는다 */
  var run={}; (h.bal||[]).forEach(function(b){ run[b.whCd||'']=n(b.qty); });
  order.slice().sort().forEach(function(d){ var x=by[d]; Object.keys(x.delta).forEach(function(w){ run[w]=n(run[w])+x.delta[w]; });
    x.end={}; x.endTot=0; Object.keys(run).forEach(function(w){ x.end[w]=run[w]; x.endTot+=run[w]; }); });
  return order.sort().reverse().map(function(d){ var x=by[d]; x.open=(d>='20261214' && !closed[d]); return x; });
}
/* ★창고 이동만 (2026-12-16 사용자 「여기는 창고끼리 이동만 표시」 — 처음엔 매입·판매전표 출고까지 날짜마다 다 보였다).
   원장은 종전처럼 그 품목 전부를 받는다 — 「이동 뒤 재고」(창고별)를 그날까지의 모든 입·출고로 쌓아야 맞기 때문. 표에는 이동이 있는 날만 */
function histRender(){
  var h=_hist, box=document.getElementById('histBody');
  var days=histBuild(h).filter(function(x){ return Object.keys(x.mv).length || x.pu.length; });
  if(!days.length){ box.innerHTML='<div class="hint">이 기간('+dShow(h.frDt)+' ~ )에 이 품목의 <b>창고 이동</b>·<b>창고 지정 매입</b>이 없습니다. 위 「최근 …」에서 기간을 늘려 보세요. 위 줄에서 옮길 창고·수량을 넣고 [이동]을 누르면 됩니다.</div>';
    document.getElementById('histSum').innerHTML=''; histFit(); return; }
  var route={}, cnt=0, puCnt=0, puWh={};
  /* 칸을 왼쪽으로 모은다(표 폭 = 내용만큼) · 재고 = 「이동 전 → 이동 뒤」 (2026-12-16 사용자 「좌측으로 조금 이동하고 이동뒤재고는 몇개에서 몇개로」) */
  /* ★머리글 칸으로 나눔 (2026-12-18 사용자 「이것도 헤더 구분으로 보여줘요」) — 한 줄 = 이동 한 건 / 지사 매입 한 건.
     칸 = 일자 · 구분 · 보낸 창고 · 받은 창고 · 수량 · 보낸 창고 재고 · 받은 창고 재고 · 메모 · 작업. 재고는 그날 기준(이동 전 → 그날 끝) */
  var html='<table class="hg hmv2"><thead><tr><th style="width:136px">일자</th><th style="width:74px">구분</th><th style="width:220px">어디서 (보낸 곳)</th><th style="width:170px">어디로 (받은 곳)</th><th style="width:84px">수량</th>'
    +'<th style="width:150px" title="보낸 창고의 재고 — 이 일 바로 앞 → 바로 뒤">보낸 창고 재고</th><th style="width:150px" title="받은 창고의 재고 — 이 일 바로 앞 → 바로 뒤">받은 창고 재고</th><th>메모</th><th style="width:150px" title="이 이동·매입을 저장한 때와 사람">작업일시 · 작업자</th><th style="width:110px">작업</th></tr></thead><tbody>';
  days.forEach(function(x){
    var mvs=Object.keys(x.mv).map(function(k){ x.mv[k].no=k; return x.mv[k]; });
    mvs.forEach(function(m){ cnt++; var rk=whNmOf(m.fr)+' → '+whNmOf(m.to); route[rk]=n(route[rk])+m.q; });
    x.pu.forEach(function(p){ puCnt++; puWh[whNmOf(p.wh)]=n(puWh[whNmOf(p.wh)])+p.q; });
    /* ★줄마다 «그 일 바로 앞 → 바로 뒤» 재고 (2026-12-18 사용자 「상단은 100 → 75 · 매입은 받은 창고 재고 100」) — 그날 시작 재고에서 원장 줄을 차례(LEDGER_SEQ)대로 쌓는다.
       종전엔 «그날 시작 → 그날 끝»이라 같은 날 매입 100 · 이동 25 가 둘 다 0 → 75 로 보였다 */
    var cur={}, ev={}, effR=function(r){ return (r.ioGb==='I'||r.ioGb==='R'||r.ioGb==='A') ? n(r.qty) : -n(r.qty); };
    Object.keys(x.end).forEach(function(w){ cur[w]=n(x.end[w])-n(x.delta[w]); });
    /* 같은 날 줄의 차례 = 등록 시각 → 장부 번호 (2026-12-19) — 출고 줄은 재집계 때 다시 만들어져 장부 번호가 뒤로 가지만 등록 시각은 원래 올린 때 그대로다. 번호로만 세면 「이동 12 → 1」처럼 먼저 빠진 출고가 이동 뒤로 밀렸다 */
    x.rows.slice().sort(function(a,b){ var ta=String(a.regDttm||''), tb=String(b.regDttm||''); return (ta && tb && ta!==tb) ? (ta<tb?-1:1) : (n(a.seq)-n(b.seq)); }).forEach(function(r){ var w=r.whCd||'', b=n(cur[w]); cur[w]=b+effR(r);
      var key=r.refGb==='MOVE' ? 'M'+r.refNo : ((r.refGb==='PURCH' && !whIsDef(w)) ? 'P'+n(r.seq) : ''); if(key){ ev[key]=ev[key]||{}; ev[key][w]=[b,cur[w]]; } });
    var bal=function(w, key){ if(!w) return '<td class="c" style="color:#c5ced6">-</td>'; var e=(ev[key]||{})[w]; if(!e) return '<td class="c" style="color:#c5ced6">-</td>'; var b=e[0], q=e[1];
      return '<td class="r" title="'+esc(whNmOf(w))+' — 이 일 바로 앞 '+fmt(b)+' → 바로 뒤 '+fmt(q)+'"><span style="color:#6b7a89">'+fmt(b)+' → </span><b'+(q<0?' class="neg"':'')+'>'+fmt(q)+'</b></td>'; };
    var whTd=function(w){ return w ? '<td><b>'+esc(whNmOf(w))+'</b></td>' : '<td class="c" style="color:#c5ced6">-</td>'; };
    var venTd=function(v){ return '<td style="color:#37475a;font-size:14px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis" title="'+esc(v||'')+' (매입처)">'+(v?esc(v)+' <small style="color:#8a97a5">(매입처)</small>':'매입처')+'</td>'; };
    var regTd=function(o){ var d=String(o.rd||'').slice(0,16); return '<td class="c" style="color:#6b7a89;font-size:12.5px;white-space:nowrap">'+(d?esc(d):'')+(o.ru?' <b style="color:#37475a">'+esc(o.ru)+'</b>':'')+'</td>'; };   /* 작업일시 · 작업자 (2026-12-21 사용자 「표시 부분에 작업일시 작업자」 — 기간별 조회의 「등록」과 같은 값) */
    var first=true, dTd=function(){ var t='<td class="d">'+(first?dShow(x.d):'')+'</td>'; first=false; return t; };
    var out=[];   /* 줄 차례 = 나중에 일어난 것이 위(원장 LEDGER_SEQ 거꾸로 — 날짜도 최근이 위와 같은 규칙, 2026-12-18) */
    mvs.forEach(function(m){
      out.push({ s:n(m.s), h:'<tr>'+'@@D@@'+'<td class="c"><span class="hc mv"><em>이동</em></span></td>'+whTd(m.fr)+whTd(m.to)+'<td class="r"><b>'+fmt(m.q)+'</b></td>'+bal(m.fr,'M'+m.no)+bal(m.to,'M'+m.no)
        +'<td>'+esc(m.rm||'')+'</td>'+regTd(m)+'<td class="c"><a href="javascript:void(0)" onclick="mvCancel(\''+esc(m.no)+'\')" title="이 창고 이동을 취소합니다 — 두 창고 수량이 이동 전으로 돌아갑니다" style="font-size:12.5px;color:#c0392b;font-weight:700">취소</a></td></tr>' }); });
    x.pu.forEach(function(p){
      out.push({ s:n(p.s), h:'<tr>'+'@@D@@'+'<td class="c"><span class="hc pu" title="매입등록에서 이 창고로 바로 받은 것(창고 이동 아님)"><em>'+(p.rtn?'매입 반품':'매입')+'</em></span></td>'
        +(p.rtn ? whTd(p.wh)+venTd(p.vn) : venTd(p.vn)+whTd(p.wh))+'<td class="r"><b'+(p.q<0?' class="neg"':'')+'>'+fmt(p.q)+'</b></td>'+(p.rtn ? bal(p.wh,'P'+p.s)+bal('') : bal('')+bal(p.wh,'P'+p.s))
        +'<td>매입전표 '+esc(p.no)+(p.vn?' · '+esc(p.vn):'')+'</td>'+regTd(p)
        +'<td class="c">'+(/^\d{8}-/.test(p.no) ? '<button type="button" class="btn" onclick="goPurch(\''+esc(p.no)+'\')" title="매입 등록 화면에서 이 전표를 엽니다" style="padding:2px 9px;min-width:0;font-size:12px;white-space:nowrap">📝 매입등록</button>' : '')+'</td></tr>' }); });
    out.sort(function(a,b){ return b.s-a.s; }).forEach(function(o){ html+=o.h.replace('@@D@@', dTd()); }); });
  html+='</tbody></table>';
  box.innerHTML=html;
  document.getElementById('histSum').innerHTML=dShow(h.frDt)+' ~'+(cnt ? ' · 이동 <b>'+cnt+'</b>건' : '')+' &nbsp; '+Object.keys(route).map(function(k){ return '<span class="hw">'+esc(k)+' <b style="color:#1b4f86">'+fmt(route[k])+'</b></span>'; }).join('')
    +(puCnt ? ' &nbsp;· 창고 지정 매입 <b>'+puCnt+'</b>건 &nbsp; '+Object.keys(puWh).map(function(k){ return '<span class="hw">'+esc(k)+' <b style="color:#137a6c">'+fmt(puWh[k])+'</b></span>'; }).join('') : '');
  histFit();
}
/* 매입 줄의 [📝 매입등록] (2026-12-18 사용자 「표시에 버튼추가로 매입등록으로(해당자료로) 가게」) — 셸의 매입 등록을 열고, 그 화면이 준비되면
   근거번호(매입일자-번호)로 전표를 찾아 얹는다(trxStat openDoc 과 같은 기다림 · 그 화면의 post·puApply 를 그대로 쓴다) */
function goPurch(no){
  var P=window.parent, dt=String(no).slice(0,8), pn=String(no).slice(9), d10=dt.slice(0,4)+'-'+dt.slice(4,6)+'-'+dt.slice(6,8);
  if(!P || P===window || typeof P.logiFrame!=='function'){ _alertBox('물류관리 화면 안에서 열어 주세요.',{icon:'⚠️'}); return; }
  P.logiFrame('purchase', CTX+'/mangr/purchaseReg.do', P.document.querySelector('a.mi[data-key="purchase"]'));
  var t0=Date.now();
  (function wait(){
    var f=P.document.getElementById('if-purchase'), w=f&&f.contentWindow, ok=false;
    try{ ok=w && typeof w.puApply==='function' && typeof w.post==='function' && w.document.readyState==='complete' && w._prods && w._prods.length && w._vendors && w._vendors.length; }catch(e){ ok=false; }
    if(!ok && Date.now()-t0<12000){ setTimeout(wait, 200); return; }
    if(!(w && typeof w.puApply==='function')){ _alertBox('매입 등록 화면을 열지 못했습니다. 메뉴에서 연 뒤 다시 눌러 주세요.',{icon:'⚠️'}); return; }
    w.post('/mangr/purchaseList.do','fromDt='+d10+'&toDt='+d10+'&findData=').then(function(r){ return r.json(); }).then(function(j){
      var hit=((j&&j.data)||[]).filter(function(o){ return String(o.purchDt||'').replace(/[^0-9]/g,'')===dt && String(o.purchNo||'')===pn; })[0];
      if(!hit){ _alertBox('매입전표 '+esc(no)+' 을(를) 찾지 못했습니다(지워졌거나 번호가 바뀌었을 수 있습니다).',{icon:'⚠️'}); return; }
      return w.post('/mangr/purchaseDetail.do','purchSeq='+hit.purchSeq).then(function(r){ return r.json(); }).then(function(k){ if(k&&k.data) w.puApply(k.data); else _alertBox('전표를 불러오지 못했습니다.',{icon:'⚠️'}); });
    }).catch(function(){ _alertBox('전표를 불러오지 못했습니다.',{icon:'⚠️'}); });
  })();
}
/* ══ 창고 이동 등록 (2026-12-18 사용자 「창고이동관리 표시부분을 창고별재고현황 하단에 기능구현 · 창고이동관리는 제거」) ══
   위 표에서 품목 줄을 고르면 아래 칸 맨 위에 그 품목의 «재고가 있는 창고마다 한 줄»(현재 창고 고정 · 이동일자 · 옮길 창고 · 옮길 수량 · 비고 · 이동 뒤 · [이동]).
   수량은 그 창고 재고를 넘을 수 없다. 저장 = /prod/stockMoveSave.do(창고 관리의 이동과 같은 길) · 취소 = 아래 이동 내역의 [취소]. 기준일을 넣어 지난 재고를 볼 때는 못 옮긴다 */
var _mvBusy=false;
function mvToday(){ var d=new Date(); return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
function mvDefWh(){ var w=_wh.filter(function(x){ return x.defaultYn==='Y'; })[0]; return w ? w.whCd : ''; }
function mvToOpts(fr, sel){
  var use=_wh.filter(function(w){ return w.useYn==='Y' && w.whCd!==fr; }), one=function(w){ return '<option value="'+esc(w.whCd)+'"'+(w.whCd===sel?' selected':'')+'>'+esc(w.whNm)+'</option>'; };
  if(!use.some(function(w){ return w.siteNm; })) return use.map(one).join('');
  var sg={}, so=[]; use.forEach(function(w){ var k=w.siteNm||'사업장 없음'; if(!sg[k]){ sg[k]=[]; so.push(k); } sg[k].push(w); });
  return so.map(function(k){ return '<optgroup label="'+esc(k)+'">'+sg[k].map(one).join('')+'</optgroup>'; }).join('');
}
function mvPaint(){
  var box=document.getElementById('mvBox'); if(!box) return; var cd=_histCd, g=cd ? _gmap[cd] : null;
  if(!g){ box.style.display='none'; box.innerHTML=''; return; }
  box.style.display='';
  if((document.getElementById('asOf').value||'')){ box.innerHTML='<div class="hint" style="padding:10px">기준일을 넣어 지난 재고를 보는 중입니다 — 창고 이동은 기준일을 비우고(지금 재고) 하세요.</div>'; return; }
  var d=mvDefWh(), ks=Object.keys(g.q||{}).filter(function(k){ return Math.round(n(g.q[k]))!==0; }).sort(function(a,b){ return ((a===d)-(b===d)) || (a<b?-1:(a>b?1:0)); });
  if(!ks.length){ box.innerHTML='<div class="hint" style="padding:10px">재고가 있는 창고가 없습니다.</div>'; return; }
  var st='height:28px;border:1px solid var(--bd);border-radius:6px;';
  box.innerHTML='<table class="hg" style="table-layout:auto; width:auto"><thead><tr><th style="min-width:110px">현재 창고</th><th style="min-width:70px">재고</th><th>이동일자</th><th class="mvto">옮길 창고</th><th>옮길 수량</th><th>비고</th><th></th><th style="min-width:170px; text-align:left">이동 뒤</th></tr></thead><tbody id="mvBody">'
    +ks.map(function(k){ var q=Math.round(n(g.q[k])), w=_wh.filter(function(x){ return x.whCd===k; })[0], ok=(q>0 && w && w.useYn==='Y'), dw=_wh.filter(function(x){ return x.whCd===d; })[0];
      var to=(k!==d && dw && dw.useYn==='Y') ? d : '';
      return '<tr data-fr="'+esc(k)+'"><td style="vertical-align:middle;font-size:15px"><b>'+esc(whNmOf(k))+'</b></td><td class="r'+(q<0?' neg':'')+'" style="vertical-align:middle;font-size:15px"><b>'+fmt(q)+'</b></td>'
        +(ok ? '<td><input type="date" data-dt max="9999-12-31" value="'+mvToday()+'" style="'+st+'width:132px;padding:0 6px"></td><td><select data-to'+(to?'':' class="none"')+' style="'+st+'width:160px"><option value="">(옮길 창고 선택)</option>'+mvToOpts(k,to)+'</select></td>'
              +'<td style="white-space:nowrap"><input type="text" data-q autocomplete="off" placeholder="최대 '+fmt(q)+'" style="'+st+'width:90px;text-align:right;padding:0 8px"> <button type="button" class="btn" data-all style="padding:3px 8px;min-width:0;font-size:12px">전체</button></td>'
              +'<td><input type="text" data-rmk maxlength="100" autocomplete="off" style="'+st+'width:200px;padding:0 8px"></td>'
              +'<td><button type="button" class="btn btn-teal" data-go style="padding:4px 12px;min-width:0;white-space:nowrap">🔁 이동</button></td><td data-aft style="white-space:nowrap;font-size:12.5px;line-height:1.35;color:#5a6b7a"></td>'
            : '<td colspan="6" style="color:#8a98a8">'+(q<0?'재고가 마이너스라 옮길 수 없습니다 — 재고 일괄조정에서 먼저 맞추세요.':'사용하지 않는 창고입니다.')+'</td>')
        +'</tr>'; }).join('')+'</tbody></table>';
  histFit();
}
function mvQty(tr){ var i=tr.querySelector('input[data-q]'); return i ? Math.round(n(i.value)) : 0; }
function mvSync(tr, capMsg){
  var g=_gmap[_histCd]; if(!g || !tr) return;
  var fr=tr.getAttribute('data-fr'), have=Math.round(n(g.q[fr])), inp=tr.querySelector('input[data-q]'), to=(tr.querySelector('select[data-to]')||{}).value||'', a=tr.querySelector('[data-aft]');
  if(!inp || !a) return; var q=mvQty(tr);
  if(q>have){ q=have; inp.value=fmt(have); if(capMsg && window._toast) _toast(whNmOf(fr)+' 재고는 '+fmt(have)+' 입니다 — 그보다 많이는 옮길 수 없습니다.','warn'); }
  if(q<=0 || !to){ a.innerHTML=''; return; }
  a.innerHTML=esc(whNmOf(fr))+' '+fmt(have)+' → <b>'+fmt(have-q)+'</b><br>'+esc(whNmOf(to))+' '+fmt(n(g.q[to]))+' → <b style="color:#1f7a4d">'+fmt(n(g.q[to])+q)+'</b>';
}
function mvWarn(m){ if(window._alertBox) _alertBox(m,{icon:'⚠️'}); }
function mvSave(tr){
  if(_mvBusy || !_histCd || !tr) return;
  var g=_gmap[_histCd]||{ q:{} }, cd=_histCd, dt=(tr.querySelector('input[data-dt]')||{}).value||'', fr=tr.getAttribute('data-fr'), to=(tr.querySelector('select[data-to]')||{}).value||'', q=mvQty(tr), rmk=(tr.querySelector('input[data-rmk]')||{}).value||'';
  var have=Math.round(n(g.q[fr])), btn=tr.querySelector('[data-go]'), inp=tr.querySelector('input[data-q]');
  if(!dt){ mvWarn('이동일자를 고르세요.'); return; }
  if(!to){ mvWarn('옮길 창고를 고르세요.'); return; }
  if(q<=0){ mvWarn('옮길 수량을 넣으세요.'); if(inp) inp.focus(); return; }
  if(q>have){ mvWarn('<b>'+esc(whNmOf(fr))+'</b> 재고는 <b>'+fmt(have)+'</b> 입니다 — 그보다 많이는 옮길 수 없습니다.'); return; }
  _mvBusy=true; if(btn){ btn.disabled=true; btn.textContent='⏳'; }
  postJson('/prod/stockMoveSave.do', { trxDt:dt, fromWh:fr, toWh:to, prodCd:cd, qty:q, remark:rmk })
    .then(function(){ if(window._toast) _toast(cd+' '+fmt(q)+' : '+whNmOf(fr)+' → '+whNmOf(to),'ok'); load(); })
    .catch(function(e){ if(window._alertBox) _alertBox('이동하지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>',{icon:'❌', okColor:'red'}); if(btn){ btn.disabled=false; btn.textContent='🔁 이동'; } })
    .then(function(){ _mvBusy=false; });
}
function mvCancel(refNo){
  var go=function(){ postJson('/prod/stockMoveCancel.do', { refNo:refNo })
    .then(function(){ if(window._toast) _toast('이동을 취소했습니다','ok'); load(); })
    .catch(function(e){ if(window._alertBox) _alertBox('취소하지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>',{icon:'❌', okColor:'red'}); }); };
  if(window._confirmBox) _confirmBox({ msg:'이 창고 이동을 취소할까요?<br><span style="font-size:13px;color:#3d4d5c">두 창고의 수량이 이동 전으로 되돌아갑니다.</span>', icon:'❓', okText:'이동 취소', okColor:'red', onOk:go }); else go();
}
(function(){ var b=document.getElementById('mvBox'); if(!b) return;
  var rowOf=function(el){ return el && el.closest ? el.closest('tr[data-fr]') : null; };
  b.addEventListener('input', function(e){ var tr=rowOf(e.target); if(tr && e.target.matches('input[data-q]')) mvSync(tr, true); });
  b.addEventListener('change', function(e){ var tr=rowOf(e.target); if(tr && e.target.matches('select[data-to]')){ e.target.classList.toggle('none', !e.target.value); mvSync(tr); } });
  b.addEventListener('keydown', function(e){ if(e.key!=='Enter' || e.isComposing) return; var tr=rowOf(e.target); if(tr && e.target.matches('input[data-q], input[data-rmk]')){ e.preventDefault(); mvSave(tr); } });
  b.addEventListener('click', function(e){ var tr=rowOf(e.target); if(!tr) return;
    if(e.target.closest('[data-all]')){ var g=_gmap[_histCd], i=tr.querySelector('input[data-q]'); if(g && i){ i.value=fmt(Math.round(n(g.q[tr.getAttribute('data-fr')]))); mvSync(tr); } }
    else if(e.target.closest('[data-go]')) mvSave(tr); });
})();
/* ── 가운데 막대 — 위 표의 최대 높이를 끌어서 바꾼다. 아래 일자별 칸은 남는 높이를 쓴다. 높이는 이 PC 에 기억 ── */
var TOPK='konet.whStock.topH';
function topDef(){ return Math.max(200, Math.round((window.innerHeight-260)*0.58)); }
function topSet(h, save){ var c=document.getElementById('gridCard'), max=Math.max(160, window.innerHeight-220);
  h=Math.max(120, Math.min(Math.round(h), max)); c.style.maxHeight=h+'px'; if(save){ try{ localStorage.setItem(TOPK, String(h)); }catch(e){} } histFit(); return h; }
function histFit(){ var b=document.getElementById('histBody'); if(!b) return; var t=b.getBoundingClientRect().top; b.style.maxHeight=Math.max(160, window.innerHeight-t-14)+'px'; }
(function(){ var bar=document.getElementById('vsp'), c=document.getElementById('gridCard'), y0=0, h0=0, on=false;
  var saved=0; try{ saved=+localStorage.getItem(TOPK)||0; }catch(e){}
  topSet(saved||topDef(), false);
  bar.addEventListener('mousedown', function(e){ on=true; y0=e.clientY; h0=c.getBoundingClientRect().height; bar.classList.add('drag'); document.body.style.userSelect='none'; e.preventDefault(); });
  document.addEventListener('mousemove', function(e){ if(on) topSet(h0+(e.clientY-y0), false); });
  document.addEventListener('mouseup', function(){ if(!on) return; on=false; bar.classList.remove('drag'); document.body.style.userSelect=''; topSet(c.getBoundingClientRect().height, true); });
  bar.addEventListener('dblclick', function(){ try{ localStorage.removeItem(TOPK); }catch(e){} topSet(topDef(), false); });
  window.addEventListener('resize', function(){ var s=0; try{ s=+localStorage.getItem(TOPK)||0; }catch(e){} topSet(s||topDef(), false); });
  document.getElementById('histPrd').addEventListener('change', function(){ histLoad(); if(mvAlsoOn()){ _mvAll=null; mvAlsoLoad(); render(); } });
})();
/* 저장 안 한 고침이 있으면 다시 불러오지 않는다(탭을 다녀오면 고친 값이 사라지던 것을 막는다) */
window.konetShown=function(){ if(Object.keys(_dirty).length) return; load(); dcNote(); };
dcNote();
load();
</script>
</body>
</html>
