<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>진행 현황</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<script src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<!--
  진행 현황 (2026-10-06 신설 — 사용자 「①발주리스트등록·발주서등록·매입전환 ②견적 등록·제출·채택·판매등록, 두 가지 진행 상황 볼 수 있게」
             → 「정보현황 메뉴에 추가해서 구현」) — 정보 현황 ▸ 진행 현황. 셸 iframe(logiFrame).
  · 두 흐름을 단계 띠로 나란히 보여 주고, 단계를 누르면 아래에 그 단계의 목록이 뜬다. 줄을 누르면 그 일을 하는 화면으로 간다.
      ① 발주 : 발주목록 등록(대시보드 [📋 발주목록 실행] → TBL_PO_REQ) → 발주서 등록(발주서 관리) → 매입전환(발주서 [📦 매입전환])
      ② 견적 : 작성 중 → 제출완료 → 채택 → 판매등록(판매 등록 [📄 견적서] 로 이어진 판매전표)
  · 발주는 기간을 걸지 않는다 — 미등록·미입고는 «밀린 일»이라 기간으로 가리면 안 보인다. 견적은 견적일 기간(기본 최근 3개월).
  · 세는 식은 다른 화면과 같다(서버 selectPipeline* 주석) — 발주 잔량 = 재고현황 「입고예정」 · 견적 = 마지막 판만.
  · 0 건인 단계도 숨기지 않는다 — 「밀린 일이 없다」와 「안 쓰고 있다」가 둘 다 0 으로 보여야 가를 수 있다.
  · [2026-10-14] 맨 위 「📌 업무 진행 상황」(사용자 「경영자가 보아야 할 내용 위주로」 → 「업무 진행 상황 위주로」) — 출고·매출정산·수금·월 마감·영업 후속의
    밀린 일·확인할 일. 늘 오늘 기준(견적 기간과 무관). 자료 /mangr/pipelineWork.do · 셈은 서비스 selectPipelineWork 머리말.
  자료 /mangr/pipelineStat.do(집계 둘) · /mangr/pipelineList.do?stage=…(단계 목록)
  · [2026-12-08] 대시보드 모양으로 다시 짰다 (사용자 「첫번째 이미지처럼 … 진행상황을 메뉴 상단에 대시보드 위치에서 구성」 「이미지 컨셉으로」 — InventMgr 대시보드 캡처) :
      ① 요약 카드 6 (이전·당일 출고 · 받을 돈 · 미수 경과 · 미입고 발주서 · 답 기다리는 견적)
      ② 월별 매출·매입 막대(최근 6개월) + 출고장별 매출 도넛 — 자료 /shipout/selectSalesChart.do(매출실적 그래프와 같은 조회 · 같은 금액)
      ③ 왼쪽 발주·견적 진행(종전 그대로) · 오른쪽 「오늘 처리할 업무」(종전 「업무 진행 상황」 칸들을 한 줄씩의 목록으로) ④ 단계 목록
    새 서버 조회는 없다 — 종전 넷 + 매출 그래프 조회 하나. 숫자의 셈·누르면 가는 화면은 바뀌지 않았다. 그래프는 캔버스가 아니라 div·SVG 로 직접 그린다(외부 라이브러리 없음).
    메뉴 자리·이름 = 정보 현황 ▸ 「진행 현황」 — 같은 날 사이드바 맨 위 「대시보드」가 됐다가 「정보현황에 진행상황으로 원위치 · 수정사항은 그대로」로 자리와 이름만 돌아왔다(화면 내용은 그대로).
    ⚠이 파일 주석의 「대시보드(납기현황표)」는 옛말로 납기출고현황표를 가리킨다 — 화면에 보이는 글은 「납기출고현황표」로 고쳤다.
-->
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; --amb:#b06a00; --ink:#1f2a37; --sub:#6b7a89; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:var(--ink); background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 16px; }
  .top{ display:flex; align-items:baseline; gap:12px; flex-wrap:wrap; margin-bottom:10px; }
  h2{ margin:0; font-size:20px; }
  .top .tsub{ color:var(--sub); font-size:12.5px; }
  .sub{ color:var(--sub); margin-bottom:12px; font-size:12.5px; line-height:1.6; }
  .bar{ display:flex; gap:6px; align-items:center; flex-wrap:wrap; margin-left:auto; }
  .bar input[type=date]{ height:30px; border:1px solid var(--bd); border-radius:7px; padding:0 6px; font-size:12.5px; background:#fff; }
  .bar .lbl{ font-size:12px; color:#37475a; font-weight:700; }
  .btn{ height:30px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 11px; cursor:pointer; font-size:12.5px; font-weight:700; color:#37475a; }
  .btn:hover{ border-color:var(--teal); }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .stamp{ margin-left:auto; color:#8a98a8; font-size:12px; }

  /* ① 요약 카드 (2026-12-08 대시보드 모양) — 왼쪽 글·오른쪽 위 동그란 아이콘. 누르면 그 일을 하는 화면(또는 아래 단계 목록) */
  .kpis{ display:grid; grid-template-columns:repeat(6, minmax(0,1fr)); gap:12px; margin-bottom:12px; }
  .kp{ position:relative; background:#fff; border:1px solid var(--bd); border-radius:12px; padding:13px 14px 12px; cursor:pointer; min-height:92px; }
  .kp:hover{ border-color:var(--teal); box-shadow:0 2px 10px rgba(19,122,108,.10); }
  .kp .kt{ font-size:12.5px; color:#5a6b7a; font-weight:700; padding-right:44px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .kp .kv{ font-size:24px; font-weight:800; font-variant-numeric:tabular-nums; line-height:1.3; margin-top:4px; white-space:nowrap; }
  .kp .kv small{ font-size:12.5px; color:var(--sub); font-weight:700; margin-left:3px; }
  .kp .ks{ font-size:12px; color:var(--sub); margin-top:3px; min-height:16px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .kp .ki{ position:absolute; right:12px; top:12px; width:36px; height:36px; border-radius:50%; display:flex; align-items:center; justify-content:center; font-size:17px; background:#eef4f2; }
  .kp.c1 .ki{ background:#e6effd; } .kp.c2 .ki{ background:#efe9fb; } .kp.c3 .ki{ background:#e3f5ea; } .kp.c4 .ki{ background:#fde9e7; } .kp.c5 .ki{ background:#fff1d6; } .kp.c6 .ki{ background:#e1f4f6; }
  .kp.bad .kv, .kp.bad .ks{ color:var(--red); } .kp.warn .kv{ color:var(--amb); } .kp.off .kv{ color:#9aa7b3; font-size:19px; }
  @media (max-width:1500px){ .kpis{ grid-template-columns:repeat(3, minmax(0,1fr)); } }
  @media (max-width:760px){ .kpis{ grid-template-columns:repeat(2, minmax(0,1fr)); } }

  /* ② 그래프 줄 — 왼쪽 막대(넓게) · 오른쪽 도넛 */
  .row2{ display:grid; grid-template-columns:minmax(0,2fr) minmax(0,1fr); gap:12px; margin-bottom:12px; }
  .row3{ display:grid; grid-template-columns:minmax(0,2fr) minmax(0,1fr); gap:12px; margin-bottom:12px; align-items:start; }
  @media (max-width:1100px){ .row2, .row3{ grid-template-columns:minmax(0,1fr); } }
  .pn{ background:#fff; border:1px solid var(--bd); border-radius:12px; padding:13px 15px 14px; min-width:0; }
  .pn .ph{ display:flex; align-items:center; gap:10px; flex-wrap:wrap; margin-bottom:6px; }
  .pn .ph b{ font-size:14.5px; }
  .pn .ph .note{ font-size:12px; color:var(--sub); }
  .pn .ph .lg{ margin-left:auto; font-size:12px; color:#5a6b7a; display:flex; gap:12px; }
  .pn .ph .lg i{ display:inline-block; width:9px; height:9px; border-radius:50%; margin-right:5px; }
  .pn .ph .more{ margin-left:auto; font-size:12px; color:var(--teal); cursor:pointer; font-weight:700; }
  .pn .ph .lg + .more{ margin-left:0; }
  .cmsg{ height:250px; display:flex; align-items:center; justify-content:center; color:#8a98a8; font-size:13px; }
  /* 막대 — 세로축 글자 칸 + 그림 칸(눈금선 위에 달마다 막대 둘) */
  .bc{ display:flex; height:250px; padding-top:8px; box-sizing:border-box; }   /* 위 8px = 맨 위 눈금 글자가 잘리지 않게 */
  .bc .by{ flex:0 0 46px; position:relative; margin-bottom:22px; }
  .bc .by span{ position:absolute; right:8px; transform:translateY(50%); font-size:11.5px; color:#8a98a8; font-variant-numeric:tabular-nums; }
  .bc .bp{ flex:1 1 0; position:relative; display:flex; align-items:stretch; margin-bottom:22px; border-bottom:1px solid #d5dde5; }
  .bc .gl{ position:absolute; left:0; right:0; height:0; border-top:1px solid #eef1f5; }
  .bc .bg{ flex:1 1 0; position:relative; display:flex; align-items:flex-end; justify-content:center; gap:4px; min-width:0; }
  .bc .bg i{ display:block; width:26%; max-width:30px; min-height:0; border-radius:4px 4px 0 0; }
  .bc .bg i.b1{ background:#137a6c; } .bc .bg i.b2{ background:#f0a63a; }
  .bc .bg:hover{ background:rgba(19,122,108,.05); }
  .bc .bg .bl{ position:absolute; left:0; right:0; bottom:-21px; text-align:center; font-size:12px; color:#5a6b7a; }
  .unit{ font-size:11.5px; color:#8a98a8; margin:0 0 4px 2px; }
  /* 도넛 — SVG 고리 + 오른쪽 범례 */
  .dn{ display:flex; align-items:center; gap:16px; min-height:250px; flex-wrap:wrap; justify-content:center; }
  .dn svg{ flex:0 0 auto; width:190px; height:190px; }
  .dn .dl{ flex:1 1 150px; min-width:0; font-size:12.5px; }
  .dn .dl div{ display:flex; align-items:center; gap:7px; padding:3px 0; }
  .dn .dl i{ flex:0 0 9px; width:9px; height:9px; border-radius:50%; }
  .dn .dl span{ flex:1 1 0; min-width:0; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .dn .dl b{ font-variant-numeric:tabular-nums; font-weight:700; color:#37475a; }

  /* 흐름 카드 — 한 줄 = 한 흐름. 단계는 화살표로 이어진 칸 */
  .flow{ background:#fff; border:1px solid var(--bd); border-radius:12px; padding:12px 14px; margin-bottom:12px; }
  .row3 .lhd{ margin-top:2px; }
  .flow .hd{ display:flex; align-items:baseline; gap:10px; margin-bottom:10px; flex-wrap:wrap; }
  .flow .hd b{ font-size:15.5px; }
  .flow .hd .note{ font-size:12px; color:var(--sub); }
  .steps{ display:flex; align-items:stretch; gap:0; flex-wrap:wrap; }
  .step{ flex:1 1 130px; min-width:120px; border:1px solid var(--bd); border-radius:9px; padding:10px 12px; cursor:pointer; background:#fbfcfd; position:relative; }
  .step:hover{ border-color:var(--teal); background:#f4faf8; }
  .step.on{ border-color:var(--teal); box-shadow:0 0 0 2px rgba(19,122,108,.18) inset; background:#eef7f4; }
  .step .no{ font-size:11.5px; color:var(--sub); font-weight:700; }
  .step .nm{ font-size:13.5px; font-weight:800; margin:2px 0 4px; }
  .step .v{ font-size:24px; font-weight:800; font-variant-numeric:tabular-nums; line-height:1.15; }
  .step .v small{ font-size:12px; color:var(--sub); font-weight:700; margin-left:2px; }
  .step .x{ font-size:12px; color:var(--sub); margin-top:3px; min-height:16px; }
  .step.zero .v{ color:#b8c2cc; }
  .step.wait .v{ color:var(--amb); }
  .step.done .v{ color:var(--teal); }
  .step.bad  .v{ color:var(--red); }
  .arrow{ flex:0 0 22px; display:flex; align-items:center; justify-content:center; color:#b8c2cc; font-size:18px; }
  .side{ display:flex; gap:8px; margin-top:8px; flex-wrap:wrap; }
  .side .chip{ border:1px solid var(--bd); border-radius:14px; padding:3px 11px; font-size:12.5px; background:#fff; cursor:pointer; color:#37475a; }
  .side .chip:hover{ border-color:var(--teal); }
  .side .chip.on{ border-color:var(--teal); background:#eef7f4; }
  .side .chip b{ margin-left:3px; }
  .err{ color:var(--red); font-size:12.5px; margin-top:6px; }

  /* 오늘 처리할 업무 (2026-12-08 대시보드 모양 — 종전 「업무 진행 상황」(2026-10-14)의 칸들을 한 줄씩의 목록으로) — 묶음 넷(출고·매출정산·수금·영업 후속 — 월 마감은 같은 날 뺐다), 줄을 누르면 그 일을 하는 화면 */
  .wgrid{ display:flex; flex-direction:column; gap:2px; }
  .wgrp{ display:flex; flex-direction:column; gap:5px; }
  .wgrp .gt{ font-size:11.5px; font-weight:800; color:#8a98a8; padding:7px 2px 0; letter-spacing:.02em; }
  .wgrp:first-child .gt{ padding-top:0; }
  .wt{ display:flex; align-items:center; gap:10px; border-radius:9px; background:#f7f9fb; padding:7px 10px; cursor:pointer; border:1px solid transparent; }
  .wt:hover{ border-color:var(--teal); background:#f4faf8; }
  .wt.sel{ border-color:var(--teal); box-shadow:0 0 0 2px rgba(19,122,108,.16); }   /* 이 줄의 내용이 아래 목록에 떠 있다 (2026-12-08) */
  .wt .wi{ flex:0 0 30px; width:30px; height:30px; border-radius:50%; display:flex; align-items:center; justify-content:center; font-size:14px; background:#e9eef3; }
  .wt .wl{ flex:1 1 0; min-width:0; }
  .wt .lb{ font-size:13px; color:#2b3a48; font-weight:700; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .wt .sb{ font-size:11.5px; color:var(--sub); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .wt .sb:empty{ display:none; }
  .wt .vv{ flex:0 0 auto; font-size:16px; font-weight:800; font-variant-numeric:tabular-nums; white-space:nowrap; }
  .wt .vv small{ font-size:12px; font-weight:700; margin-left:1px; }
  .wt.ok .wi{ background:#e3f5ea; } .wt.ok .vv{ color:#1f7a5a; font-size:13px; }
  .wt.info .wi{ background:#e6effd; } .wt.info .vv{ color:#2f4f9a; }
  .wt.warn{ background:#fffaf0; } .wt.warn .wi{ background:#fff1d6; } .wt.warn .vv{ color:var(--amb); }
  .wt.bad{ background:#fff6f5; } .wt.bad .wi{ background:#fde9e7; } .wt.bad .vv{ color:var(--red); }
  .wt.off .vv{ color:#9aa7b3; font-size:13px; }
  .wt.err .vv{ color:#9aa7b3; font-size:12.5px; }

  /* 단계 목록 */
  .card{ background:#fff; border:1px solid var(--bd); border-radius:12px; overflow:auto; max-height:460px; min-height:140px; }   /* 화면이 길어져(대시보드 모양) 창 높이 기준 대신 고정 상한 */
  .lhd{ display:flex; align-items:center; gap:10px; margin:2px 2px 8px; flex-wrap:wrap; }
  .lhd b{ font-size:14.5px; }
  .lhd .cnt{ margin-left:auto; color:#37475a; font-size:13px; font-weight:700; background:#eef4f2; border:1px solid #cfe0da; border-radius:14px; padding:4px 12px; }
  table.g{ border-collapse:collapse; width:100%; font-size:13px; }
  table.g th{ background:#eaf2f0; color:#125a4e; font-weight:600; font-size:12.5px; border-bottom:1px solid #cfe0da; border-right:1px solid #d8e6e1; padding:8px 9px; text-align:center; position:sticky; top:0; z-index:1; white-space:nowrap; }
  table.g td{ border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5; padding:6px 9px; text-align:center; vertical-align:middle; }
  table.g th:last-child, table.g td:last-child{ border-right:none; }
  table.g td.l{ text-align:left; }
  table.g td.r{ text-align:right; font-variant-numeric:tabular-nums; }
  table.g tr.go{ cursor:pointer; }
  table.g tr.go:hover td{ background:#f4faf8; }
  .tag{ display:inline-block; font-size:11.5px; font-weight:800; border-radius:6px; padding:2px 8px; white-space:nowrap; }
  .tag.W{ background:#eef2f5; color:#5b6b7b; } .tag.S{ background:#e8eefb; color:#2f4f9a; } .tag.A{ background:#e3f7df; color:#1f7a34; }
  .tag.R{ background:#fdecec; color:#c0392b; } .tag.H{ background:#fff3c4; color:#8a5a00; } .tag.SALE{ background:#e3f4ef; color:#0e6657; }
  .empty{ padding:36px; text-align:center; color:#8a98a8; line-height:1.7; }
  /* 조회 진행 상자 — 화면 한가운데 (2026-12-15 사용자 「진행 현황 화면도 가운데 진행바로 바꿔줘요」 — 이익현황(profitStat .ps-ov)과 같은 모양).
     종전에는 그래프·업무 칸마다 「불러오는 중…」 글자가 따로 떴다. 조회 넷(업무 · 출고 · 그래프 · 단계 집계)이 다 올 때까지 한 상자로 보여 준다.
     ★눌림은 막지 않는다(pointer-events:none) — 먼저 온 칸은 먼저 그려지고, 그 칸은 기다리지 않고 누를 수 있다. */
  .pl-ov{ position:fixed; left:0; top:0; right:0; bottom:0; z-index:60; display:flex; align-items:center; justify-content:center; pointer-events:none; }
  .pl-ov[hidden]{ display:none; }
  .pl-ov .bx{ width:460px; max-width:92%; background:#fff; border:1px solid #c9d8d4; border-radius:12px; box-shadow:0 10px 30px rgba(15,60,55,.18); padding:16px 18px 12px; }
  .pl-ov .tt{ font-weight:800; color:#0f6b5f; font-size:14px; margin-bottom:10px; }
  .pl-ov .bar{ height:8px; background:#e8efed; border-radius:5px; overflow:hidden; }
  .pl-ov .bar > i{ display:block; height:100%; width:0; border-radius:5px; background:linear-gradient(90deg,#0f6b5f,#3fbfae); transition:width .25s linear; }
  .pl-ov .msg{ padding:10px 2px 0; color:#5a6b7a; font-size:12.5px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .pl-ov .pct{ font-weight:800; color:#0f6b5f; margin-left:6px; }
  .pl-ov .sec{ color:#8a98a8; }
</style>
</head>
<body>
<div class="wrap">
  <%-- 제목 — 설명은 제목 옆 한 줄로(2026-10-14 「설명 제거 공간 확보를 위해」 뒤로 줄을 따로 쓰지 않는다) --%>
  <div class="top">
    <h2 title="발주 = 발주목록 등록 → 발주서 등록 → 매입전환 · 견적 = 작성 → 제출 → 채택 → 판매등록.&#10;단계를 누르면 아래에 그 목록이 뜨고, 줄을 누르면 그 일을 하는 화면으로 갑니다.&#10;발주는 기간 없이 지금 열린 일 전부(밀린 일이 기간에 가려지지 않게) · 견적은 견적일 기간으로 셉니다.">🔄 진행 현황</h2>
    <span class="tsub" id="wNote">업무 진행 상황과 오늘 처리할 일을 한눈에 봅니다</span>
    <span class="stamp" id="stamp"></span>
  </div>

  <%-- ① 요약 카드 — kpiRender() 가 채운다 --%>
  <div class="kpis" id="kpis"></div>

  <%-- ② 그래프 — chartRender() 가 채운다. 자료 /shipout/selectSalesChart.do (매출실적 그래프와 같은 조회) --%>
  <div class="row2">
    <div class="pn">
      <div class="ph"><b>월별 매출 · 매입 금액 (최근 6개월)</b>
        <span class="lg"><span><i style="background:#137a6c"></i>매출</span><span><i style="background:#f0a63a"></i>매입</span></span>
        <span class="more" onclick="openMenu('salesChartTab')" title="매출 관리 ▸ 실적그래프 ▸ 매출실적 화면으로">자세히 ▸</span></div>
      <div class="unit">단위: 만원 · 금액 기준은 매출실적 그래프·마감현황과 같습니다</div>
      <div id="mBars"><div class="cmsg"></div></div>
    </div>
    <div class="pn">
      <div class="ph"><b>출고장별 매출</b><span class="note">최근 6개월</span></div>
      <div id="dcDonut"><div class="cmsg"></div></div>
    </div>
  </div>

  <%-- ③ 왼쪽 = 발주·견적 진행(단계를 누르면 맨 아래 목록) · 오른쪽 = 오늘 처리할 업무 --%>
  <div class="row3">
    <div>
      <div class="flow">
        <div class="hd"><b>📋 발주</b><span class="note" id="poNote">발주목록 등록 → 발주서 등록 → 매입전환</span></div>
        <div class="steps" id="poSteps"></div>
        <div class="err" id="poErr"></div>
      </div>
      <div class="flow">
        <div class="hd"><b>📄 견적</b><span class="note" id="qtNote">작성 → 제출 → 채택 → 판매등록</span>
          <%-- 견적 기간 — 견적 카드 안으로 옮겼다(이 기간은 견적 집계에만 걸린다). 단추 차례(1개월·3개월·1년·조회)는 그대로 --%>
          <div class="bar">
            <span class="lbl">견적 기간</span>
            <input type="date" id="fr"> <span style="color:#8a98a8">~</span> <input type="date" id="to">
            <button class="btn" onclick="setRange(1)">1개월</button>
            <button class="btn" onclick="setRange(3)">3개월</button>
            <button class="btn" onclick="setRange(12)">1년</button>
            <button class="btn btn-teal" onclick="load()">🔍 조회</button>
          </div></div>
        <div class="steps" id="qtSteps"></div>
        <div class="side" id="qtSide"></div>
        <div class="err" id="qtErr"></div>
      </div>
      <%-- 단계 목록 — 발주·견적 카드 바로 아래(왼쪽 칸)에 둔다. 오른쪽 「오늘 처리할 업무」가 길어 맨 아래에 두면 한참 내려가야 보였다 --%>
      <div class="lhd"><b id="lTitle">단계를 누르면 그 목록이 여기에 뜹니다</b><span class="cnt" id="lCnt">—</span></div>
      <div class="card"><table class="g"><thead id="lHead"></thead><tbody id="lBody"><tr><td class="empty">위의 단계 하나를 눌러 보세요.</td></tr></tbody></table></div>
    </div>
    <%-- 오늘 처리할 업무 (종전 「업무 진행 상황」 2026-10-14) — 자료 /mangr/pipelineWork.do · pipelineWorkShip.do (서비스 selectPipelineWork) --%>
    <div class="pn" id="work">
      <div class="ph"><b>📌 오늘 처리할 업무</b><span class="note">줄을 누르면 그 내용이 아래 목록에</span></div>
      <div class="wgrid" id="wGrid"><div class="wgrp"><div class="gt">&nbsp;</div></div></div>
    </div>
  </div>
</div>
<script>
var CTX='${pageContext.request.contextPath}';
var _stat=null, _stage='';
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmt(v){ return Math.round(n(v)).toLocaleString(); }
function d10(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length>=8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : ''; }
function post(url, body){ return fetch(CTX+url,{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, body:body||'' }); }
function ymd(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
function setRange(m){ var t=new Date(), f=new Date(t.getFullYear(), t.getMonth()-m, t.getDate()); document.getElementById('fr').value=ymd(f); document.getElementById('to').value=ymd(t); load(); }

/* ── 단계 정의 — 이름·뜻·색 규칙. kind : wait(밀린 일, 주황) / done(끝난 일, 초록) / mid(가운데) ── */
var PO_STEPS=[
  { key:'REQ',   no:'①', nm:'발주목록 등록',  kind:'wait', tip:'납기출고현황표 [📋 발주목록 실행]이 쌓은 적정재고 미달 품목 중, 아직 발주서에 안 담은 것' },
  { key:'PO',    no:'②', nm:'발주서 등록',    kind:'wait', tip:'발주서에 담아 보냈는데 아직 다 안 들어온 것(잔량이 남은 발주서) — 재고현황 「입고예정」과 같은 셈' },
  { key:'PURCH', no:'③', nm:'매입전환',       kind:'done', tip:'발주서 [📦 매입전환]으로 매입전표가 만들어진 발주서(부분입고면 ②에도 함께 셉니다)' }
];
var QT_STEPS=[
  { key:'W',    no:'①', nm:'작성 중',   kind:'mid',  tip:'견적서 관리에 올렸지만 아직 제출하지 않은 견적' },
  { key:'S',    no:'②', nm:'제출완료',  kind:'wait', tip:'고객에게 냈고 답을 기다리는 견적' },
  { key:'A',    no:'③', nm:'채택',      kind:'wait', tip:'채택됐지만 아직 판매로 이어지지 않은 것도 여기 셉니다 — 판매까지 간 것은 ④에도 셉니다' },
  { key:'SALE', no:'④', nm:'판매등록',  kind:'done', tip:'판매 등록 [📄 견적서]로 이 견적에서 나온 판매전표가 있는 것' }
];
var QT_SIDE=[ { key:'R', nm:'거절' }, { key:'H', nm:'보류' } ];

/* ── 업무 진행 상황 (2026-10-14 사용자 「이 화면에 경영자가 보아야 할 내용 위주로 추가」 → 「업무 진행 상황 위주로」) ──
     밀린 일·확인할 일을 묶음 다섯으로 : 🚚 납기 · 🧾 매출·정산 · 💰 수금 · 🗓 월 마감 · 📄 영업 후속.
     숫자는 그 일을 하는 화면과 같은 셈(서버 selectPipelineWork 머리말). 칸을 누르면 그 화면 메뉴를 그대로 누른다(openMenu).
     색 : 빨강 = 늦었거나 마감을 막는 일 · 주황 = 손봐야 할 일 · 파랑 = 오늘 할 양(문제 아님) · 초록 = 밀린 것 없음.
     기간 칸(견적 기간)과는 무관하다 — 늘 «오늘» 기준. */
var _work=null, _workShip=null, _workSeq=0;
/* 두 요청을 «동시에» 보낸다 (같은 날 「속도가 너무 느립니다」) — 출고 칸(대시보드 조회, 약 1초)은 /mangr/pipelineWorkShip.do 로 따로.
   먼저 온 쪽부터 그린다. 늦게 온 옛 응답(그사이 다시 조회)은 버린다. */
/* ★다시 조회할 때 옛 숫자를 비우지 않는다 (2026-12-15 가운데 진행 상자) — 종전에는 _work 를 비워 칸이 「불러오는 중…」으로 깜박였다. 새 응답이 오면 그 칸만 바뀐다.
   done = 한 요청이 끝날 때마다(성공·실패 모두) 부른다 — 진행 상자가 센다. */
function workLoad(done){
  var my=++_workSeq; done=done||function(){}; if(!_work && !_workShip) workRender();
  post('/mangr/pipelineWork.do','').then(function(r){ return r.json(); })
    .then(function(j){ if(my!==_workSeq) return; _work=j||{}; workRender(); done(); })
    .catch(function(e){ if(my!==_workSeq) return; _work={ error:'조회 오류 — '+e.message }; workRender(); done(); });
  post('/mangr/pipelineWorkShip.do','').then(function(r){ return r.json(); })
    .then(function(j){ if(my!==_workSeq) return; _workShip=j||{}; workRender(); done(); })
    .catch(function(e){ if(my!==_workSeq) return; _workShip={ shipErr:e.message }; workRender(); done(); });
}
function ymLbl(ym, base){ ym=String(ym||''); if(ym.length<6) return ym; return (base && ym.slice(0,4)===String(base).slice(0,4)) ? (+ym.slice(4,6))+'월' : ym.slice(0,4)+'-'+ym.slice(4,6); }
/* 이어진 달은 「2~9월」처럼 묶는다 */
function ymRanges(list, base){
  var out=[], i=0, nx=function(y){ var a=+y.slice(0,4), m=+y.slice(4,6)+1; if(m>12){ a++; m=1; } return a+('0'+m).slice(-2); };
  while(i<list.length){ var s=list[i], e=s; while(i+1<list.length && list[i+1]===nx(e)){ i++; e=list[i]; } i++;
    out.push(s===e ? ymLbl(s,base) : (s.slice(0,4)===e.slice(0,4) && s.slice(0,4)===String(base).slice(0,4) ? (+s.slice(4,6))+'~'+(+e.slice(4,6))+'월' : ymLbl(s,base)+' ~ '+ymLbl(e,base))); }
  return out.join(', ');
}
/* 칸 하나 — o = { lv:'ok'|'info'|'warn'|'bad'|'off'|'err', lb, v, unit, sb, go(메뉴 key), tip, on(누르면 할 일 — 없으면 go 메뉴를 연다), wk(아래 목록 열쇠) } */
var _wic='•';   /* 지금 그리는 묶음의 아이콘 — 줄마다 앞 동그라미에 넣는다(2026-12-08 목록 모양) */
function wt(o){
  return '<div class="wt '+o.lv+'"'+(o.wk?' data-wk="'+o.wk+'"':'')+' onclick="'+(o.on||('openMenu(\''+o.go+'\')'))+'" title="'+esc(o.tip||'')+'">'
    +'<span class="wi">'+_wic+'</span><div class="wl"><div class="lb">'+esc(o.lb)+'</div><div class="sb">'+(o.sb||'')+'</div></div>'
    +'<div class="vv">'+o.v+(o.unit?'<small>'+o.unit+'</small>':'')+'</div></div>';
}
function qFmt(x){ return Math.round(x)===x ? fmt(x) : x.toLocaleString(undefined,{ maximumFractionDigits:1 }); }   /* 납기수량 — 정산 배분이면 소수 1자리 */
function wErr(lb, go){ return wt({ lv:'err', lb:lb, v:'읽지 못했습니다', go:go, tip:'잠시 뒤 [🔍 조회]를 다시 눌러 보세요' }); }
function workRender(){
  kpiRender();   /* 요약 카드도 같은 자료로 */
  var g=document.getElementById('wGrid'), W=_work||{}, WS=_workShip;
  if(!_work && !WS){ g.innerHTML='<div class="wgrp"><div class="gt">&nbsp;</div></div>'; return; }   /* 조회 중 글자는 가운데 진행 상자(plBusy)가 맡는다 (2026-12-15) */
  if(W.error){ g.innerHTML='<div class="wgrp"><div class="gt" style="color:var(--red)">'+esc(W.error)+'</div></div>'; return; }
  var today=String(W.today||(WS&&WS.today)||''), lastYm=String(W.lastYm||''), thisYm=String(W.thisYm||'');
  document.getElementById('wNote').textContent='오늘 '+d10(today)+' 기준 · 업무 진행 상황과 오늘 처리할 일을 한눈에 봅니다';
  var ship={}; ((WS&&WS.ship)||[]).forEach(function(r){ ship[String(r.dt)]=r; });
  var h='';
  /* 🚚 납기 — 대시보드(납기현황표) 「납기수량(BOX)」과 같은 셈(서버 selectPipelineWork 머리말).
       (같은 날 사용자 「택배 미출력 표시 제외하고 출고 줄이 아닌 대시보드에 있는 납기수량으로」 — 종전 「n줄 · 사업장 · 박스」와 택배 칸을 바꿨다) */
  /* 이름 (같은 날 사용자 「오늘 출고를 이전 출고로, 내일을 당일로」 · 「당일 출고」) — 대시보드가 내일 출고일자를 «당일»로 연다 */
  _wic='🚚'; h+='<div class="wgrp"><div class="gt">출고</div>';
  if(!WS) h+=wt({ lv:'off', lb:'이전 출고 · 당일 출고', v:'…', go:'shipstatus2' });
  else if(WS.shipErr || WS.error) h+=wErr('이전·당일 출고','shipstatus2');
  /* 이전 출고 = 당일 전 마지막으로 출고가 있는 날(같은 날 「당일 이전 중 출고일자 있는 것 기준으로」) — 서버 prevDt. 주말·공휴일 뒤면 오늘이 아니다 */
  else [['이전 출고', String(WS.prevDt||WS.today||'')], ['당일 출고', String(WS.tomorrow||'')]].forEach(function(a){
    var r=ship[a[1]]||{}, q=n(r.qty);
    h+=wt({ lv:q?'info':'off', lb:a[0]+' ('+d10(a[1]).slice(5)+')', v:q?qFmt(q):'없음', unit:q?'BOX':'', go:'shipstatus2', wk:'SH|'+a[1], on:"workList('SH','"+a[1]+"')",
            sb:q?'품목 '+fmt(r.items)+' · 출고장 '+fmt(r.zones):'', tip:'눌러서 아래 목록에서 바로 봅니다 — '+(a[0]==='이전 출고'?'당일 전 마지막으로 출고가 있는 날 · ':'납기출고현황표가 «당일»로 여는 내일 출고일자 · ')+'납기출고현황표의 「납기수량(BOX)」과 같은 셈(라벨수량)' }); });
  h+='</div>';
  if(!_work){ g.innerHTML=h; return; }
  /* 🧾 매출·정산 */
  _wic='🧾'; h+='<div class="wgrp"><div class="gt">매출 · 정산</div>';
  if(W.unmatchedErr) h+=wErr('출고미상','closeSales');
  else { var um=W.unmatched||{};
    [['last', lastYm], ['this', thisYm]].forEach(function(a){
      var x=um[a[0]]||{}, c=n(x.cnt);
      h+=wt({ lv:c?(a[0]==='last'?'bad':'warn'):'ok', lb:'정산서 출고미상 · '+ymLbl(a[1], today), v:c?fmt(c):'없음', unit:c?'건':'', go:'closeSales',
              wk:'UM|'+a[1], on:"workList('UM','"+a[1]+"')",
              sb:c?fmt(x.amt)+'원이 매출마감에서 빠집니다':'정산서가 모두 출고와 맞음',
              tip:'눌러서 그 줄들을 아래 목록에서 바로 봅니다 — 정산서에는 있는데 출고 자료에 짝이 없는 줄(매출마감 경고와 같은 셈)' }); }); }
  if(W.miscErr) h+=wErr('품목코드 미매핑','xrefAudit');
  else { var um2=n((W.misc||{}).unmapped);
    h+=wt({ lv:um2?'warn':'ok', lb:'품목코드 미매핑 (최근 30일 출고)', v:um2?fmt(um2):'없음', unit:um2?'품목':'', go:'xrefAudit', wk:'XR|', on:"workList('XR','')",
            sb:um2?'재고·매출에 안 잡힙니다':'', tip:'눌러서 그 품목들을 아래 목록에서 바로 봅니다 — 출고 자료의 품목코드가 우리 상품에 연결되지 않은 것(품목코드(매핑) 점검 ①)' }); }
  h+='</div>';
  /* 💰 수금 */
  _wic='💰'; h+='<div class="wgrp"><div class="gt">수금</div>';
  if(W.recvErr) h+=wErr('미수 경과','custbal');
  else { var rv=W.recv||{}, bc=n(rv.badCnt), wc=n(rv.warnCnt);
    h+=wt({ lv:bc?'bad':'ok', lb:'미수 '+n(rv.bad)+'일 넘음', v:bc?fmt(bc):'없음', unit:bc?'곳':'', go:'custbal', wk:'RC|bad', on:"workList('RC','bad')",
            sb:bc?fmt(rv.badAmt)+'원':'', tip:'눌러서 아래 목록에서 바로 봅니다 — 마지막 수금일(없으면 마지막 매출일)부터 '+n(rv.bad)+'일 넘게 지난 받을 돈(거래처별 채권·채무 「미수 경과」와 같은 셈, 기준은 회사 설정)' });
    h+=wt({ lv:wc>bc?'warn':'ok', lb:'미수 '+n(rv.warn)+'일 넘음 (위 포함)', v:wc?fmt(wc):'없음', unit:wc?'곳':'', go:'custbal', wk:'RC|warn', on:"workList('RC','warn')",
            sb:wc?fmt(rv.warnAmt)+'원 — 독촉 목록':'', tip:'눌러서 아래 목록에서 바로 봅니다 — 거래처별 채권·채무 ▸ 「'+n(rv.warn)+'일 넘긴 것만」과 같은 목록' });
    h+=wt({ lv:n(rv.recvCnt)?'info':'off', lb:'받을 돈 있는 거래처', v:n(rv.recvCnt)?fmt(rv.recvCnt):'없음', unit:n(rv.recvCnt)?'곳':'', go:'custbal', wk:'RC|all', on:"workList('RC','all')",
            sb:n(rv.recvCnt)?'합계 '+fmt(rv.recvAmt)+'원':'', tip:'눌러서 아래 목록에서 바로 봅니다 — 거래처별 채권·채무의 받을금액 합(오늘까지)' }); }
  h+='</div>';
  /* 🗓 월 마감 묶음(지난달 매출 마감 · 그전 미확정 달 · 수금 마감)은 뺐다 (2026-12-08 사용자 「월마감은 하지 않음으로 제거」) — 이 회사는 월 마감 확정을 쓰지 않아 늘 「미확정」 빨강으로만 떴다.
     서버(selectPipelineWork)는 closing 을 계속 보내지만 화면이 안 쓴다. 되살리려면 git 이력의 이 자리 블록을 되넣는다 */
  /* 📄 영업 후속 */
  _wic='📄'; h+='<div class="wgrp"><div class="gt">영업 후속</div>';
  if(W.miscErr) h+=wErr('견적 후속','quoteMng');
  else { var ms=W.misc||{}, qo=n(ms.qtOld), qa=n(ms.qtAdoptWait);
    h+=wt({ lv:qo?'warn':'ok', lb:'제출 후 14일 넘게 답 없는 견적', v:qo?fmt(qo):'없음', unit:qo?'건':'', go:'quoteMng', wk:'QO|', on:"workList('QO','')",
            sb:qo?'채택·거절·보류를 받아 적으세요':'', tip:'눌러서 아래 목록에서 바로 봅니다 — 제출완료 상태로 제출일부터 14일이 넘은 견적(기간과 무관, 마지막 판만)' });
    h+=wt({ lv:qa?'warn':'ok', lb:'채택됐는데 판매 전', v:qa?fmt(qa):'없음', unit:qa?'건':'', go:'salesreg', wk:'QA|', on:"workList('QA','')",
            sb:qa?'판매 등록 ▸ [📄 견적서]로 가져오세요':'', tip:'눌러서 아래 목록에서 바로 봅니다 — 채택된 견적 중 아직 판매전표로 이어지지 않은 것(기간과 무관)' }); }
  h+='</div>';
  g.innerHTML=h;
  wkMark();
}

/* ── ① 요약 카드 (2026-12-08) — 자료는 아래 목록·단계와 같은 것(_workShip · _work · _stat). 아직 안 온 칸은 「…」 ──
     카드 : 이전 출고 · 당일 출고(대시보드 납기수량과 같은 셈) · 받을 돈 · 미수 경과 · 미입고 발주서 · 답 기다리는 견적
     ★여섯 장 모두 누르면 «아래 목록» (같은 날 사용자 「맨 위 요약 카드도 같은 방식으로」) — 출고 둘·수금 둘은 오늘 처리할 업무의 같은 줄과 같은 목록(workList SH · RC all · RC bad → 그 줄에 sel 표시도 같이),
       발주·견적은 단계 목록(list). 아직 못 읽었거나 읽기 실패인 카드만 종전처럼 그 화면으로 간다(목록을 만들 값이 없다) */
function kp(o){
  return '<div class="kp '+o.c+(o.lv?' '+o.lv:'')+'" onclick="'+o.on+'" title="'+esc(o.tip||'')+'">'
    +'<div class="kt">'+esc(o.t)+'</div><div class="kv">'+o.v+(o.u?'<small>'+o.u+'</small>':'')+'</div><div class="ks">'+(o.s||'')+'</div><span class="ki">'+o.i+'</span></div>';
}
function toList(){ try{ document.getElementById('lTitle').scrollIntoView({ behavior:'smooth', block:'start' }); }catch(e){} }   /* 요약 카드에서 눌렀을 때 — 목록이 화면 아래라 그리로 내려 준다 */
function kpiRender(){
  var box=document.getElementById('kpis'); if(!box) return;
  var WS=_workShip, W=_work, h='', wait='<span style="color:#b8c2cc">…</span>';
  var ship={}; ((WS&&WS.ship)||[]).forEach(function(r){ ship[String(r.dt)]=r; });
  var shipBad=!!(WS && (WS.shipErr||WS.error));
  [['이전 출고', WS?String(WS.prevDt||WS.today||''):'', 'c1', '🚚'], ['당일 출고', WS?String(WS.tomorrow||''):'', 'c2', '📦']].forEach(function(a){
    var r=ship[a[1]]||{}, q=n(r.qty), dt=d10(a[1]).slice(5);
    h+=kp({ c:a[2], i:a[3], t:a[0]+(dt?' ('+dt+')':''), on:(/^[0-9]{8}$/.test(a[1]) && !shipBad) ? "workList('SH','"+a[1]+"')" : "openMenu('shipstatus2')", lv:(WS&&!shipBad&&!q)?'off':'',
            v:!WS?wait:(shipBad?'—':(q?qFmt(q):'없음')), u:(WS&&!shipBad&&q)?'BOX':'', s:(WS&&!shipBad&&q)?'품목 '+fmt(r.items)+' · 출고장 '+fmt(r.zones):(shipBad?'읽지 못했습니다':''),
            tip:'납기출고현황표의 「납기수량(BOX)」과 같은 셈 — 누르면 아래에 그 날 품목별 목록이 뜹니다' }); });
  var rv=(W&&W.recv)||null, rvBad=!!(W && (W.error||W.recvErr));
  h+=kp({ c:'c3', i:'💰', t:'받을 돈 (미수 합계)', on:(rv&&!rvBad) ? "workList('RC','all')" : "openMenu('custbal')", v:!W?wait:(rvBad||!rv?'—':fmt(rv.recvAmt)), u:(rv&&!rvBad)?'원':'',
          s:(rv&&!rvBad)?'거래처 '+fmt(rv.recvCnt)+'곳':(rvBad?'읽지 못했습니다':''), tip:'거래처별 채권·채무의 받을금액 합(오늘까지) — 누르면 아래에 거래처별 목록이 뜹니다' });
  var bc=rv?n(rv.badCnt):0;
  h+=kp({ c:'c4', i:'⚠️', t:'미수 '+(rv?n(rv.bad):'')+'일 넘음', on:(rv&&!rvBad) ? "workList('RC','bad')" : "openMenu('custbal')", lv:(rv&&!rvBad)?(bc?'bad':'off'):'',
          v:!W?wait:(rvBad||!rv?'—':(bc?fmt(bc):'없음')), u:bc?'곳':'', s:bc?fmt(rv.badAmt)+'원':'', tip:'마지막 수금일(없으면 마지막 매출일)부터 기준 일수를 넘긴 받을 돈(거래처별 채권·채무 「미수 경과」와 같은 셈) — 누르면 아래에 그 거래처 목록이 뜹니다' });
  var po=(_stat&&_stat.po)||null, pc=po?n(po.poCnt):0;
  h+=kp({ c:'c5', i:'📋', t:'미입고 발주서', on:"list('PO');toList()", lv:po?(pc?'warn':'off'):'',
          v:!_stat?wait:(!po?'—':(pc?fmt(pc):'없음')), u:pc?'장':'', s:po?(n(po.poRemainQty)>0?'미입고 수량 '+fmt(po.poRemainQty):''):(_stat?'읽지 못했습니다':''),
          tip:'발주서에 담아 보냈는데 아직 다 안 들어온 것 — 누르면 아래에 그 목록이 뜹니다' });
  var qs=_stat?(qtMap().S||{}):null, sc=qs?n(qs.cnt):0, qBad=!!(_stat&&_stat.quoteErr);
  h+=kp({ c:'c6', i:'📄', t:'답 기다리는 견적', on:"list('S');toList()", lv:(qs&&!qBad)?(sc?'':'off'):'',
          v:!_stat?wait:(qBad?'—':(sc?fmt(sc):'없음')), u:sc?'건':'', s:qBad?'읽지 못했습니다':(sc&&n(qs.amt)?'공급가 '+fmt(qs.amt):''),
          tip:'제출했고 답을 기다리는 견적(아래 견적 기간 안) — 누르면 아래에 그 목록이 뜹니다' });
  box.innerHTML=h;
}

/* ── ② 그래프 (2026-12-08) — 최근 6개월 월별 매출·매입 막대 + 출고장별 매출 도넛 ──
     자료 = /shipout/selectSalesChart.do (매출실적 그래프와 같은 조회 : 월 × 출고장 한 줄, saleAmt·costAmt) — 금액 기준이 같다.
     캔버스(Chart.js)를 쓰지 않고 div·SVG 로 그린다 — 가볍고 글자가 또렷하다. 견적 기간과 무관하게 늘 오늘 기준 6개월. */
var _chart=null, _chartSeq=0, DN_COL=['#137a6c','#2f6fed','#f0a63a','#8b5cf6','#06b6d4','#ef4444','#94a3b8'];
function ym6(){ var t=new Date(), out=[]; for(var k=5;k>=0;k--){ var d=new Date(t.getFullYear(), t.getMonth()-k, 1); out.push(d.getFullYear()+('0'+(d.getMonth()+1)).slice(-2)); } return out; }
function chartLoad(done){
  done=done||function(){};
  var my=++_chartSeq, ms=ym6(), f=ms[0].slice(0,4)+'-'+ms[0].slice(4), t=ms[5].slice(0,4)+'-'+ms[5].slice(4);
  post('/shipout/selectSalesChart.do','fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t))
    .then(function(r){ return r.json(); })
    .then(function(j){ if(my!==_chartSeq) return; _chart={ rows:(j&&j.data)||[] }; chartRender(); done(); })
    .catch(function(e){ if(my!==_chartSeq) return; _chart={ err:e.message }; chartRender(); done(); });
}
function manTxt(v){ v=n(v); return Math.abs(v)>=100000000 ? (Math.round(v/10000000)/10).toLocaleString()+'억' : fmt(v/10000)+'만'; }
/* 세로축 맨 위 값 — 1·2·2.5·5 × 10ⁿ 가운데 최댓값을 넘는 가장 작은 것(눈금 4칸이 딱 떨어지게) */
function niceTop(v){ if(!(v>0)) return 4; var p=Math.pow(10, Math.floor(Math.log(v)/Math.LN10)), c=[1,2,2.5,5,10]; for(var i=0;i<c.length;i++) if(c[i]*p>=v) return c[i]*p; return 10*p; }
function chartRender(){
  var bx=document.getElementById('mBars'), dx=document.getElementById('dcDonut'); if(!bx||!dx) return;
  if(!_chart){ bx.innerHTML=dx.innerHTML='<div class="cmsg"></div>'; return; }
  if(_chart.err){ bx.innerHTML=dx.innerHTML='<div class="cmsg">그래프 자료를 읽지 못했습니다 — 잠시 뒤 [🔍 조회]를 다시 눌러 보세요</div>'; return; }
  var ms=ym6(), by={}, dc={}, tot=0; ms.forEach(function(k){ by[k]={ s:0, c:0 }; });
  _chart.rows.forEach(function(r){ var k=String(r.ym||''), s=n(r.saleAmt), c=n(r.costAmt); if(!by[k]) return;
    by[k].s+=s; by[k].c+=c; var d=String(r.dcNm||'(미지정)'); dc[d]=(dc[d]||0)+s; tot+=s; });
  /* 막대 */
  var mx=0; ms.forEach(function(k){ mx=Math.max(mx, by[k].s, by[k].c); });
  if(!(mx>0)){ bx.innerHTML='<div class="cmsg">최근 6개월 매출·매입 자료가 없습니다</div>'; }
  else { var top=niceTop(mx/10000), yh='', gh='';
    for(var i=0;i<=4;i++){ var pc=i*25; yh+='<span style="bottom:'+pc+'%">'+fmt(top*i/4)+'</span>'; if(i) gh+='<div class="gl" style="bottom:'+pc+'%"></div>'; }
    var bh=ms.map(function(k){ var o=by[k], a=Math.max(0,o.s)/10000/top*100, b=Math.max(0,o.c)/10000/top*100;
      return '<div class="bg" title="'+k.slice(0,4)+'-'+k.slice(4)+'&#10;매출 '+fmt(o.s)+'원&#10;매입 '+fmt(o.c)+'원&#10;순마진 '+fmt(o.s-o.c)+'원">'
        +'<i class="b1" style="height:'+a.toFixed(2)+'%"></i><i class="b2" style="height:'+b.toFixed(2)+'%"></i><span class="bl">'+(+k.slice(4))+'월</span></div>'; }).join('');
    bx.innerHTML='<div class="bc"><div class="by">'+yh+'</div><div class="bp">'+gh+bh+'</div></div>'; }
  /* 도넛 — 큰 순 6곳 + 기타. 음수(반품만 있는 출고장)는 비중에서 뺀다 */
  var L=Object.keys(dc).map(function(k){ return { nm:k, v:dc[k] }; }).filter(function(x){ return x.v>0; }).sort(function(a,b){ return b.v-a.v; });
  if(L.length>7){ var rest=L.slice(6).reduce(function(a,x){ return a+x.v; },0); L=L.slice(0,6); L.push({ nm:'기타', v:rest }); }
  var sum=L.reduce(function(a,x){ return a+x.v; },0);
  if(!(sum>0)){ dx.innerHTML='<div class="cmsg">최근 6개월 매출 자료가 없습니다</div>'; return; }
  var R=46, C=2*Math.PI*R, off=0, seg='', lg='';
  L.forEach(function(x,i){ var p=x.v/sum, len=p*C, col=DN_COL[i%DN_COL.length];
    seg+='<circle cx="60" cy="60" r="'+R+'" fill="none" stroke="'+col+'" stroke-width="19" stroke-dasharray="'+Math.max(0,len-0.8).toFixed(2)+' '+(C-Math.max(0,len-0.8)).toFixed(2)+'" stroke-dashoffset="'+(-off).toFixed(2)+'"><title>'+esc(x.nm)+' '+fmt(x.v)+'원</title></circle>';
    off+=len;
    lg+='<div title="'+esc(x.nm)+' '+fmt(x.v)+'원"><i style="background:'+col+'"></i><span>'+esc(x.nm)+'</span><b>'+(p*100).toFixed(1)+'%</b></div>'; });
  dx.innerHTML='<div class="dn"><svg viewBox="0 0 120 120"><g transform="rotate(-90 60 60)">'+seg+'</g>'
    +'<text x="60" y="55" text-anchor="middle" font-size="7.5" fill="#8a98a8">매출</text><text x="60" y="69" text-anchor="middle" font-size="12.5" font-weight="800" fill="#1f2a37">'+manTxt(tot)+'</text></svg>'
    +'<div class="dl">'+lg+'</div></div>';
}

/* ── 조회 진행 상자 (2026-12-15 「진행 현황 화면도 가운데 진행바로」) — 조회 넷(업무 · 출고 · 그래프 · 단계 집계)을 한 상자로.
     % = «지난 조회에 걸린 시간»(localStorage konetPipeMs) 어림과 «끝난 조회 수 ÷ 4» 가운데 큰 쪽(응답 전 최대 90%) · 넷이 다 오면 거둔다. 걸린 초도 함께.
     늦게 온 옛 조회의 끝남은 세지 않는다(_plSeq). ── */
var _plSeq=0, _plT=null, _plDone=0, PL_N=4, _plEst=(function(){ try{ var v=+localStorage.getItem('konetPipeMs'); return (v>200 && v<120000) ? v : 1500; }catch(e){ return 1500; } })();
function plBusy(on){
  if(_plT){ clearInterval(_plT); _plT=null; }
  var ov=document.getElementById('plOv');
  if(!on){ if(ov){ ov.hidden=true; ov.innerHTML=''; } return; }
  if(!ov){ ov=document.createElement('div'); ov.id='plOv'; ov.className='pl-ov'; document.body.appendChild(ov); }
  ov.innerHTML='<div class="bx"><div class="tt">📊 진행 현황 조회 중</div><div class="bar"><i id="plBar"></i></div>'
    +'<div class="msg"><span id="plMsg">자료를 불러오는 중…</span><span class="pct" id="plPct">0%</span><span class="sec" id="plSec"></span></div></div>';
  ov.hidden=false;
  var t0=Date.now();
  _plT=setInterval(function(){ var b=document.getElementById('plBar'); if(!b){ clearInterval(_plT); _plT=null; return; }
    var el=Date.now()-t0, pct=Math.max(el<_plEst ? 85*el/_plEst : 85+5*(1-Math.exp(-(el-_plEst)/_plEst)), 90*_plDone/PL_N);
    b.style.width=pct.toFixed(1)+'%'; document.getElementById('plPct').textContent=Math.floor(pct)+'%';
    document.getElementById('plMsg').textContent='자료를 불러오는 중… ('+_plDone+'/'+PL_N+')';
    document.getElementById('plSec').textContent=el>=1000 ? ' · '+Math.floor(el/1000)+'초' : ''; }, 200);
}
function load(){
  var my=++_plSeq, t0=Date.now(); _plDone=0; plBusy(true);
  function done(){ if(my!==_plSeq) return; _plDone++; if(_plDone<PL_N) return;
    try{ var ms=Date.now()-t0; if(ms>100 && ms<120000){ _plEst=ms; localStorage.setItem('konetPipeMs', String(ms)); } }catch(e){}
    plBusy(false); }
  workLoad(done);   /* 오늘 처리할 업무·요약 카드도 같이 — 기간과 무관하게 오늘 기준 (요청 둘) */
  chartLoad(done);  /* 그래프(최근 6개월) */
  var fr=document.getElementById('fr').value, to=document.getElementById('to').value;
  post('/mangr/pipelineStat.do','frDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to))
    .then(function(r){ return r.json(); })
    .then(function(j){ done(); _stat=j||{}; render(); if(_wk) workList(_wk.kind, _wk.arg, true); else if(_stage) list(_stage); adoptLoad();
      var d=new Date(); document.getElementById('stamp').textContent='집계 '+ymd(d)+' '+('0'+d.getHours()).slice(-2)+':'+('0'+d.getMinutes()).slice(-2); })
    .catch(function(e){ done(); document.getElementById('poErr').textContent='조회 오류 — '+e.message; });
}
function qtMap(){ var m={}; ((_stat&&_stat.quote)||[]).forEach(function(r){ m[r.statGb]=r; }); return m; }
/* ── 제출 → 채택 걸린 기간 (2026-10-13 「채택한 경우 제출해서 채택까지 걸리는 기간 체크 그리고 평균」) ──
     한 건 = 채택일 − 제출일(날짜 차, 같은 날이면 0일 = 당일). 두 일자가 다 있어야 센다 —
     제출을 건너뛰고 바로 채택한 견적(제출일 없음)은 평균에서 빼고 따로 센다(지어 넣지 않는다).
     ★카드의 평균은 ③ 채택 목록(pipelineList stage=A)을 그대로 받아 센다 — 목록과 카드가 같은 줄을 본다. 서버 무변경. */
var _adopt=null, _adoptSeq=0;
function dUtc(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length>=8 ? Date.UTC(+s.slice(0,4), +s.slice(4,6)-1, +s.slice(6,8)) : null; }
function adoptDays(r){
  var a=dUtc(r&&r.submitDt), b=dUtc(r&&r.adoptDt);
  if(a==null||b==null) return null;
  var d=Math.round((b-a)/86400000);
  return d<0 ? null : d;          // 채택일이 제출일보다 앞이면 잘못 적힌 것 — 평균에서 뺀다
}
function adoptStat(rows){
  var s={ cnt:0, sum:0, min:null, max:null, noSub:0, bad:0 };
  (rows||[]).forEach(function(r){
    if(!dUtc(r.adoptDt)) return;
    if(!dUtc(r.submitDt)){ s.noSub++; return; }
    var d=adoptDays(r); if(d==null){ s.bad++; return; }
    s.cnt++; s.sum+=d; s.min=(s.min==null?d:Math.min(s.min,d)); s.max=(s.max==null?d:Math.max(s.max,d));
  });
  s.avg = s.cnt ? Math.round(s.sum/s.cnt*10)/10 : null;
  return s;
}
function daysTxt(d){ return d===0 ? '당일' : d+'일'; }
function adoptLine(s){
  if(!s) return '';
  if(!s.cnt) return s.noSub ? '<span style="color:#8a98a8" title="제출일 없이 바로 채택한 견적은 기간을 셀 수 없습니다 — 견적서 관리에서 제출일을 넣으면 셉니다">제출→채택 — (제출일 없음 '+s.noSub+'건)</span>' : '';
  return '<span title="채택일 − 제출일 · '+s.cnt+'건 기준'+(s.cnt>1?' · 가장 짧게 '+daysTxt(s.min)+' · 가장 길게 '+daysTxt(s.max):'')
    +(s.noSub?' · 제출일 없는 '+s.noSub+'건은 뺐습니다':'')+'">제출→채택 평균 <b>'+s.avg+'일</b>'
    +' <span style="color:#8a98a8">('+s.cnt+'건'+(s.noSub?' · 제출일 없음 '+s.noSub:'')+')</span></span>';
}
/* 목록 칸 — 채택된 줄만. 제출일이 없으면 「제출일 없음」(누르면 견적서 관리로 가서 넣는다 — 줄 클릭이 이미 그 화면이다) */
function adoptCell(r){
  if(!dUtc(r.adoptDt)) return '<span style="color:#b8c2cc">—</span>';
  if(!dUtc(r.submitDt)) return '<span style="color:#8a98a8;font-size:12px" title="제출일 없이 바로 채택 — 견적서 관리 ▸ 상태에서 제출일을 넣으면 셉니다">제출일 없음</span>';
  var d=adoptDays(r);
  if(d==null) return '<span style="color:var(--red)" title="채택일이 제출일보다 앞입니다 — 일자를 확인하세요">확인</span>';
  return '<b>'+daysTxt(d)+'</b>';
}
function adoptLoad(){
  var my=++_adoptSeq, q=qtMap();
  if(!n((q.A||{}).cnt)){ _adopt=null; render(); return; }
  var fr=document.getElementById('fr').value, to=document.getElementById('to').value;
  post('/mangr/pipelineList.do','stage=A&frDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to))
    .then(function(r){ return r.json(); })
    .then(function(j){ if(my!==_adoptSeq) return; _adopt=adoptStat((j&&j.data)||[]); render(); })
    .catch(function(){ if(my===_adoptSeq){ _adopt=null; render(); } });
}
function stepHtml(s, val, unit, sub, extraCls){
  var cls='step '+(val>0 ? s.kind : 'zero')+(_stage===s.key?' on':'')+(extraCls||'');
  return '<div class="'+cls+'" onclick="list(\''+s.key+'\')" title="'+esc(s.tip)+'">'
    +'<div class="no">'+s.no+'</div><div class="nm">'+esc(s.nm)+'</div>'
    +'<div class="v">'+fmt(val)+'<small>'+unit+'</small></div><div class="x">'+(sub||'')+'</div></div>';
}
function render(){
  kpiRender();   /* 요약 카드의 발주·견적 칸 */
  var po=(_stat&&_stat.po)||null;
  /* 발주 */
  var h='';
  if(po){
    h+=stepHtml(PO_STEPS[0], n(po.reqCnt), '건', n(po.reqQty)>0 ? '발주할 수량 '+fmt(po.reqQty) : '');
    h+='<div class="arrow">▸</div>';
    h+=stepHtml(PO_STEPS[1], n(po.poCnt), '장', n(po.poRemainQty)>0 ? '미입고 '+fmt(po.poRemainQty) : '');
    h+='<div class="arrow">▸</div>';
    h+=stepHtml(PO_STEPS[2], n(po.purchCnt), '장', '발주서 전체 '+fmt(po.poAllCnt)+'장');
  }
  document.getElementById('poSteps').innerHTML=h;
  document.getElementById('poErr').textContent = (_stat&&_stat.poErr)
    ? '발주 집계를 못 읽었습니다 — 발주목록 표(TBL_PO_REQ)가 아직 없을 수 있습니다(docs/sql/20261002_po_req.sql).' : '';
  /* 견적 — ③ 채택의 아래 줄에 「판매 전 n건」 = 채택됐는데 아직 판매로 안 이어진 것 */
  var q=qtMap(), cnt=function(k){ return n((q[k]||{}).cnt); }, amt=function(k){ return n((q[k]||{}).amt); };
  var saleCnt=0, saleAmt=0; Object.keys(q).forEach(function(k){ saleCnt+=n(q[k].saleCnt); saleAmt+=n(q[k].saleAmt); });
  var aSold=n((q.A||{}).saleCnt), aWait=Math.max(0, cnt('A')-aSold);
  var g='';
  g+=stepHtml(QT_STEPS[0], cnt('W'), '건', amt('W') ? '공급가 '+fmt(amt('W')) : '');
  g+='<div class="arrow">▸</div>';
  g+=stepHtml(QT_STEPS[1], cnt('S'), '건', amt('S') ? '공급가 '+fmt(amt('S')) : '');
  g+='<div class="arrow">▸</div>';
  var aLine=adoptLine(_adopt);
  g+=stepHtml(QT_STEPS[2], cnt('A'), '건', cnt('A') ? (aWait ? '<span style="color:var(--amb);font-weight:700">판매 전 '+aWait+'건</span>' : '전부 판매로 이어짐')+(aLine?'<br>'+aLine:'') : '');
  g+='<div class="arrow">▸</div>';
  g+=stepHtml(QT_STEPS[3], saleCnt, '건', saleAmt ? '판매 '+fmt(saleAmt)+'원' : '');
  document.getElementById('qtSteps').innerHTML=g;
  document.getElementById('qtSide').innerHTML = QT_SIDE.map(function(s){
    return '<span class="chip'+(_stage===s.key?' on':'')+'" onclick="list(\''+s.key+'\')">'+s.nm+'<b>'+fmt(cnt(s.key))+'</b></span>'; }).join('');
  document.getElementById('qtErr').textContent = (_stat&&_stat.quoteErr)
    ? '견적 집계를 못 읽었습니다 — 판매 연결 칸이 아직 없을 수 있습니다(docs/sql/20261006_quote_sale_link.sql 을 먼저 실행).' : '';
}

/* ── 단계 목록 ── */
var PO_KEYS={ REQ:1, PO:1, PURCH:1 };
function stageName(k){ var all=PO_STEPS.concat(QT_STEPS).concat(QT_SIDE); for(var i=0;i<all.length;i++) if(all[i].key===k) return all[i].nm; return k; }
function list(k){
  _wk=null; wkMark();
  _stage=k; render();
  var isPo=!!PO_KEYS[k];
  document.getElementById('lTitle').innerHTML=(isPo?'📋 발주 ▸ ':'📄 견적 ▸ ')+esc(stageName(k));
  document.getElementById('lCnt').textContent='조회 중…';
  var fr=document.getElementById('fr').value, to=document.getElementById('to').value;
  post('/mangr/pipelineList.do','stage='+encodeURIComponent(k)+'&frDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to))
    .then(function(r){ return r.json(); })
    .then(function(j){ var rows=(j&&j.data)||[]; if(_stage!==k) return;   // 그사이 다른 단계를 눌렀으면 옛 응답은 버린다
      if(isPo) drawPo(k, rows); else drawQt(k, rows); })
    .catch(function(e){ document.getElementById('lBody').innerHTML='<tr><td class="empty" style="color:var(--red)">조회 오류 — '+esc(e.message)+'</td></tr>'; document.getElementById('lCnt').textContent='—'; });
}
function emptyMsg(k){
  return { REQ:'미등록 발주목록이 없습니다.<br><span style="font-size:12px">납기출고현황표 [📋 발주목록 실행]이 적정재고 미달 품목을 여기에 쌓습니다.</span>',
           PO:'다 안 들어온 발주서가 없습니다.',
           PURCH:'아직 매입전환된 발주서가 없습니다.<br><span style="font-size:12px">발주서 관리에서 발주서를 고르고 [📦 매입전환]을 누르면 여기에 쌓입니다.</span>',
           SALE:'견적에서 이어진 판매가 없습니다.<br><span style="font-size:12px">판매 등록 ▸ [📄 견적서]로 채택된 견적을 가져와 저장하면 여기에 셉니다.</span>' }[k]
      || '이 단계의 견적이 없습니다.';
}
function drawPo(k, rows){
  var unitNm={ REQ:'발주할 수량', PO:'미입고(잔량)', PURCH:'매입수량' }[k], q2Nm={ REQ:'부족', PO:'발주수량', PURCH:'발주수량' }[k];
  document.getElementById('lHead').innerHTML='<tr><th style="width:96px">일자</th><th style="width:110px">상품코드</th><th>상품명</th><th style="width:130px">규격</th>'
    +'<th style="width:150px">거래처</th><th style="width:96px">'+unitNm+'</th><th style="width:86px">'+q2Nm+'</th><th style="width:90px">발주번호</th><th style="width:120px">비고</th></tr>';
  document.getElementById('lCnt').innerHTML='<b>'+rows.length+'</b>줄'+(rows.length>=500?' (500줄까지)':'');
  if(!rows.length){ document.getElementById('lBody').innerHTML='<tr><td colspan="9" class="empty">'+emptyMsg(k)+'</td></tr>'; return; }
  var go={ REQ:'poReg', PO:'poReg', PURCH:'purchase' }[k];
  document.getElementById('lBody').innerHTML=rows.map(function(r){
    return '<tr class="go" onclick="openMenu(\''+go+'\')" title="눌러서 '+(go==='poReg'?'발주서 관리':'매입 등록')+' 화면으로 갑니다">'
      +'<td>'+d10(r.dt)+'</td><td>'+esc(r.prodCd)+'</td><td class="l">'+esc(r.prodNm)+'</td><td class="l">'+esc(r.spec)+'</td>'
      +'<td class="l">'+(r.partyNm?esc(r.partyNm):'<span style="color:#8a98a8">미정</span>')+'</td>'
      +'<td class="r"><b>'+fmt(r.qty)+'</b></td><td class="r">'+fmt(r.qty2)+'</td><td>'+esc(r.docNo)+'</td><td class="l">'+esc(r.note)+'</td></tr>';
  }).join('');
}
var ST_NM={ W:'작성 중', S:'제출완료', A:'채택', R:'거절', H:'보류' };
function drawQt(k, rows){
  document.getElementById('lHead').innerHTML='<tr><th style="width:96px">견적일</th><th style="width:140px">문서번호</th><th>수신</th><th style="width:110px">담당</th>'
    +'<th style="width:110px">공급가</th><th style="width:120px">상태</th><th style="width:96px">제출</th><th style="width:96px">채택</th>'
    +'<th style="width:96px" title="채택일 − 제출일 (같은 날이면 당일)">제출→채택</th><th style="width:150px">판매</th></tr>';
  var as=adoptStat(rows), aTxt=adoptLine(as);
  document.getElementById('lCnt').innerHTML='<b>'+rows.length+'</b>건'+(rows.length>=500?' (500건까지)':'')+(aTxt?' · '+aTxt:'');
  if(!rows.length){ document.getElementById('lBody').innerHTML='<tr><td colspan="10" class="empty">'+emptyMsg(k)+'</td></tr>'; return; }
  document.getElementById('lBody').innerHTML=rows.map(function(r){
    var g=r.statGb||'W', sold=n(r.saleCnt);
    var sale = sold ? '<span class="tag SALE" title="마지막 판매 '+d10(r.saleLastDt)+'">💰 '+sold+'건 · '+fmt(r.saleAmt)+'</span>'
                    : (g==='A' ? '<span style="color:var(--amb);font-weight:700">판매 전</span>' : '<span style="color:#b8c2cc">—</span>');
    var memo=r.statMemo ? ' title="'+esc(r.statMemo)+'"' : '';
    return '<tr class="go" onclick="openMenu(\''+(k==='A'&&!sold?'salesreg':'quoteMng')+'\')" title="'+(k==='A'&&!sold?'눌러서 판매 등록 화면으로 갑니다 — [📄 견적서]에서 이 견적을 가져오세요':'눌러서 견적서 관리 화면으로 갑니다')+'">'
      +'<td>'+d10(r.quoteDt)+'</td><td><b>'+esc(r.docNo)+'</b></td><td class="l">'+esc(r.recvNm)+'</td><td>'+esc(r.mgrNm)+'</td>'
      +'<td class="r">'+fmt(r.amt)+'</td><td><span class="tag '+g+'"'+memo+'>'+ST_NM[g]+'</span></td>'
      +'<td>'+d10(r.submitDt)+'</td><td>'+d10(r.adoptDt)+'</td><td>'+adoptCell(r)+'</td><td>'+sale+'</td></tr>';
  }).join('');
}
/* ── 「오늘 처리할 업무」 줄을 누르면 그 내용을 아래 목록에 바로 (2026-12-08 사용자 「클릭하면 해당내용 바로 보이게」) ──
     종전엔 매출마감·품목코드(매핑) 화면으로만 넘어가 거기서 달을 고르고 [조회]를 눌러야 무엇인지 보였다.
     · UM|yyyymm = 그 달 정산서 출고미상 줄 — /shipout/selectClosingUnmatched.do (매출마감 경고와 같은 조회 → 줄 수가 위 숫자와 같다)
     · XR|       = 최근 30일 출고의 품목코드 미매핑 — /prod/xrefAudit.do 의 ① 줄(품목코드(매핑) 점검 화면과 같은 조회)
     · SH|yyyymmdd = 그 날 납기수량 품목별 · RC|bad·warn·all = 미수 경과·받을 돈 거래처 · QO| QA| = 답 없는 견적 · 판매 전 채택 (같은 날 「나머지 줄도 같은 방식으로」 — 갈래마다 머리말)
       ★셋 다 «서버가 위 숫자를 세는 식»을 화면에서 그대로 따라 한다(selectPipelineWorkShip · selectPipelineWork ⑤ · selectWorkMisc). 서버 식을 바꾸면 여기도 같이
     목록의 줄을 누르면 고치는 화면으로 간다(출고미상 = 매출내역 ▸ 정산서 원본, 그 달 기간으로 조회까지 · 미매핑 = 품목코드(매핑)).
     새 서버 조회 없음. _wk 가 있으면 단계 목록(_stage)은 비운다 — 둘이 같은 표를 쓴다 */
var _wk=null;
function wkMark(){ var k=_wk?(_wk.kind+'|'+_wk.arg):''; Array.prototype.forEach.call(document.querySelectorAll('#wGrid .wt'), function(e){ e.classList.toggle('sel', !!k && e.getAttribute('data-wk')===k); }); }
function workList(kind, arg, keep){
  arg=String(arg||''); _wk={ kind:kind, arg:arg }; _stage=''; if(!keep) render(); wkMark();
  var key=kind+'|'+arg, cur=function(){ return _wk && (_wk.kind+'|'+_wk.arg)===key; };   /* 그사이 다른 것을 눌렀으면 옛 응답은 버린다 */
  var T=document.getElementById('lTitle'), C=document.getElementById('lCnt'), H=document.getElementById('lHead'), B=document.getElementById('lBody');
  C.textContent='조회 중…';
  var fail=function(e){ if(!cur()) return; B.innerHTML='<tr><td class="empty" style="color:var(--red)">조회 오류 — '+esc(e&&e.message||'')+'</td></tr>'; C.textContent='—'; };
  if(kind==='UM'){
    var ymTxt=arg.slice(0,4)+'년 '+(+arg.slice(4,6))+'월';
    T.innerHTML='🧾 정산서 출고미상 ▸ '+esc(ymTxt);
    H.innerHTML='<tr><th style="width:96px">납품일자</th><th style="width:150px">출고장</th><th style="width:120px">품목코드</th><th>품목명</th>'
      +'<th style="width:96px">정산수량</th><th style="width:120px">정산금액</th><th style="width:150px">상태</th></tr>';
    if(!keep) B.innerHTML='<tr><td colspan="7" class="empty">조회 중…</td></tr>';
    post('/shipout/selectClosingUnmatched.do','ym='+encodeURIComponent(arg.slice(0,4)+'-'+arg.slice(4,6)))
      .then(function(r){ return r.json(); })
      .then(function(j){ if(!cur()) return; var rows=(j&&j.data)||[], amt=0; rows.forEach(function(r){ amt+=n(r.salesAmt); });
        C.innerHTML='<b>'+rows.length+'</b>줄'+(rows.length?' · 합계 '+fmt(amt)+'원':'');
        if(!rows.length){ B.innerHTML='<tr><td colspan="7" class="empty">'+esc(ymTxt)+' 정산서는 모두 출고와 맞습니다.</td></tr>'; return; }
        B.innerHTML=rows.map(function(r){
          return '<tr class="go" onclick="goSettle(\''+arg+'\')" title="눌러서 매출내역 ▸ 정산서 원본('+esc(ymTxt)+')으로 갑니다 — 납품일자 + 출고장 + 품목코드로 출고 짝을 찾습니다">'
            +'<td>'+d10(r.dlvDt)+'</td><td class="l">'+esc(r.dcNm)+'</td><td>'+esc(r.itemCd)+'</td><td class="l">'+esc(r.itemNm)+'</td>'
            +'<td class="r">'+qFmt(n(r.settleQty))+'</td><td class="r"><b>'+fmt(r.salesAmt)+'</b></td>'
            +'<td><span style="color:var(--red);font-weight:700">출고 자료 없음</span></td></tr>'; }).join(''); })
      .catch(fail);
  } else if(kind==='XR'){
    T.innerHTML='🧾 품목코드 미매핑 ▸ 최근 30일 출고';
    H.innerHTML='<tr><th style="width:110px">구분</th><th style="width:120px">품목코드</th><th>품목명</th><th style="width:150px">출고장</th>'
      +'<th style="width:96px">마지막 출고</th><th style="width:80px">출고 줄</th><th style="width:300px">할 일</th></tr>';
    if(!keep) B.innerHTML='<tr><td colspan="7" class="empty">조회 중…</td></tr>';
    post('/prod/xrefAudit.do','matchScore=30')
      .then(function(r){ return r.json(); })
      .then(function(j){ if(!cur()) return;
        var rows=((j&&j.data)||[]).filter(function(r){ return String(r.matchWhy||'').indexOf('①')===0; });
        C.innerHTML='<b>'+rows.length+'</b>품목';
        if(!rows.length){ B.innerHTML='<tr><td colspan="7" class="empty">최근 30일 출고에 미매핑 품목코드가 없습니다.</td></tr>'; return; }
        B.innerHTML=rows.map(function(r){
          var wait=String(r.matchWhy||'').indexOf('재집계')>=0;
          return '<tr class="go" onclick="openMenu(\'xrefAudit\')" title="눌러서 품목코드(매핑) 화면으로 갑니다">'
            +'<td><span style="font-weight:700;color:'+(wait?'#1f6fb3':'var(--red)')+'">'+esc(String(r.matchWhy||'').replace(/^①\s*/,''))+'</span></td>'
            +'<td><b>'+esc(r.extItemCd)+'</b></td><td class="l">'+esc(r.extItemNm)+'</td><td class="l">'+esc(r.vendorNm)+'</td>'
            +'<td>'+d10(r.lastDt)+'</td><td class="r">'+esc(r.useQty)+'</td><td class="l" style="color:var(--sub)">'+esc(r.remark)+'</td></tr>'; }).join(''); })
      .catch(fail);
  } else if(kind==='SH'){
    /* 🚚 출고 — 그 날 납기수량을 품목별로. 셈은 위 숫자(서버 selectPipelineWorkShip)와 같다 : 납기출고현황표 조회 selectShipoutMst 를 그 하루로 부르고
       줄 수량 = 라벨수량(없는 옛 줄만 수량), 0 이하 줄은 뺀다 · 품목 = 품목코드(없으면 품목명) · 출고장 = 물류센터명+입고장(+ 직송) */
    T.innerHTML='🚚 출고 ▸ '+esc(d10(arg))+' 납기수량';
    H.innerHTML='<tr><th style="width:44px">#</th><th style="width:120px">품목코드</th><th>품목명</th><th style="width:300px">출고장</th><th style="width:120px">납기수량(BOX)</th></tr>';
    if(!/^[0-9]{8}$/.test(arg)){ C.textContent='—'; B.innerHTML='<tr><td colspan="5" class="empty">출고일자를 알 수 없습니다.</td></tr>'; if(!keep) toList(); return; }   /* ★빈 기간으로 물으면 서버가 «전체»를 준다 */
    if(!keep) B.innerHTML='<tr><td colspan="5" class="empty">조회 중…</td></tr>';
    post('/shipout/selectShipoutMst.do','shpoutDtFrom='+encodeURIComponent(arg)+'&shpoutDtTo='+encodeURIComponent(arg))
      .then(function(r){ return r.json(); })
      .then(function(j){ if(!cur()) return; var m={}, L=[], tot=0, r1=function(x){ return Math.round(x*10)/10; }, tx=function(v){ return String(v==null?'':v).trim(); };
        ((j&&j.data)||[]).forEach(function(r){
          if(tx(r.shpoutDt).replace(/[^0-9]/g,'')!==arg) return;
          var v=(r.labelQty!=null && r.labelQty!=='') ? n(r.labelQty) : n(r.curQty); if(v<=0) return;
          var cd=tx(r.itemCd), k=cd||('NM:'+tx(r.itemNm)), g=m[k]; if(!g){ g=m[k]={ cd:cd, nm:tx(r.itemNm), q:0, z:{}, zn:[] }; L.push(g); }
          g.q+=v; tot+=v;
          var dc=tx(r.dcNm), rz=tx(r.zone), jk=(rz==='직송' || tx(r.dlvGb)==='직송'), zn=(dc ? dc+tx(r.inwh)+(jk?' 직송':'') : rz)||'미배정';
          if(!g.z[zn]){ g.z[zn]=1; g.zn.push(zn); } });
        L.sort(function(a,b){ return b.q-a.q || String(a.cd).localeCompare(String(b.cd)); });
        C.innerHTML='<b>'+L.length+'</b>품목'+(L.length?' · 합계 '+qFmt(r1(tot))+' BOX':'');
        if(!L.length){ B.innerHTML='<tr><td colspan="5" class="empty">'+esc(d10(arg))+' 출고가 없습니다.</td></tr>'; return; }
        B.innerHTML=L.map(function(g,i){
          var zs=g.zn.slice(0,3).join(', ')+(g.zn.length>3?' 외 '+(g.zn.length-3)+'곳':'');
          return '<tr class="go" onclick="openMenu(\'shipstatus2\')" title="눌러서 납기출고현황표로 갑니다&#10;출고장 : '+esc(g.zn.join(', '))+'">'
            +'<td>'+(i+1)+'</td><td>'+esc(g.cd)+'</td><td class="l">'+esc(g.nm)+'</td><td class="l" style="color:var(--sub)">'+esc(zs)+'</td>'
            +'<td class="r"><b>'+qFmt(r1(g.q))+'</b></td></tr>'; }).join(''); })
      .catch(fail);
  } else if(kind==='RC'){
    /* 💰 수금 — 거래처별 받을 돈. 셈은 위 숫자(서버 selectPipelineWork ⑤)·거래처별 채권·채무와 같다 :
       받을금액 = Σ(매출 − 매출할인 − 수금)(이번 달까지) > 0 · 경과 = 오늘 − 마지막 수금일(없으면 마지막 매출일) · arg = bad | warn | all */
    var W0=_work||{}, rv0=W0.recv||{}, warnD=n(rv0.warn)||30, badD=Math.max(n(rv0.bad)||60, warnD);
    var td=String(W0.today||''), tYm=String(W0.thisYm||td.slice(0,6));
    var dOf=function(x){ x=String(x||'').replace(/[^0-9]/g,''); return x.length>=8 ? new Date(+x.slice(0,4), +x.slice(4,6)-1, +x.slice(6,8)) : null; };
    var now=dOf(td)||new Date(), lim=arg==='bad'?badD:(arg==='warn'?warnD:0);
    T.innerHTML='💰 수금 ▸ '+(arg==='all'?'받을 돈 있는 거래처':'미수 '+lim+'일 넘음');
    H.innerHTML='<tr><th style="width:44px">#</th><th>거래처</th><th style="width:140px">받을금액</th><th style="width:110px">마지막 매출</th><th style="width:110px">마지막 수금</th>'
      +'<th style="width:100px" title="오늘 − 마지막 수금일(없으면 마지막 매출일)">경과</th></tr>';
    if(!keep) B.innerHTML='<tr><td colspan="6" class="empty">조회 중…</td></tr>';
    post('/mangr/selectCustBalance.do','')
      .then(function(r){ return r.json(); })
      .then(function(j){ if(!cur()) return; var m={}, L=[], dg=function(x){ return String(x||'').replace(/[^0-9]/g,''); };
        ((j&&j.data)||[]).forEach(function(r){
          var k=String(r.custCd==null?'':r.custCd).trim(); if(!k) return;
          var ym=String(r.ym||''); if(ym && tYm && ym>tYm) return;
          var g=m[k]; if(!g){ g=m[k]={ cd:k, nm:r.custNm||k, v:0, ls:'', lr:'' }; L.push(g); }
          g.v+=n(r.saleAmt)-n(r.saleDcAmt)-n(r.rcvAmt);
          var ls=dg(r.lastSaleDt), lr=dg(r.lastRcvDt); if(ls>g.ls) g.ls=ls; if(lr>g.lr) g.lr=lr; });
        L=L.filter(function(g){ if(Math.round(g.v)<=0) return false;
          var b=dOf(g.lr.length>=8?g.lr:g.ls); g.days=b ? Math.max(0, Math.round((now-b)/86400000)) : null;
          return arg==='all' ? true : (g.days!=null && g.days>=lim); });
        L.sort(arg==='all' ? function(a,b){ return b.v-a.v; } : function(a,b){ return b.days-a.days || b.v-a.v; });
        var tot=0; L.forEach(function(g){ tot+=g.v; });
        C.innerHTML='<b>'+L.length+'</b>곳'+(L.length?' · 합계 '+fmt(tot)+'원':'');
        if(!L.length){ B.innerHTML='<tr><td colspan="6" class="empty">'+(arg==='all'?'받을 돈이 있는 거래처가 없습니다.':'미수가 '+lim+'일을 넘긴 거래처가 없습니다.')+'</td></tr>'; return; }
        B.innerHTML=L.map(function(g,i){
          var col=g.days==null?'#8a98a8':(g.days>=badD?'var(--red)':(g.days>=warnD?'var(--amb)':'#2b3a48'));
          return '<tr class="go" onclick="openMenu(\'custbal\')" title="눌러서 거래처별 채권·채무 화면으로 갑니다">'
            +'<td>'+(i+1)+'</td><td class="l"><b>'+esc(g.nm)+'</b></td><td class="r"><b>'+fmt(g.v)+'</b></td><td>'+d10(g.ls)+'</td><td>'+(d10(g.lr)||'<span style="color:#8a98a8">없음</span>')+'</td>'
            +'<td><span style="font-weight:700;color:'+col+'">'+(g.days==null?'—':fmt(g.days)+'일')+'</span></td></tr>'; }).join(''); })
      .catch(fail);
  } else {
    /* 📄 영업 후속 — 견적 단계 목록(pipelineList)을 «기간 없이» 받아 위 숫자와 같은 조건으로 거른다 :
       QO = 제출완료인데 제출일이 14일 전 이전(오래된 것부터) · QA = 채택인데 이어진 판매전표가 없는 것. 서버가 최근 500건까지만 준다 */
    var isO=(kind==='QO'), a14='';
    if(isO){ var t0=String((_work||{}).today||'').replace(/[^0-9]/g,''), b0=t0.length>=8 ? new Date(+t0.slice(0,4), +t0.slice(4,6)-1, +t0.slice(6,8)) : new Date();
      b0.setDate(b0.getDate()-14); a14=b0.getFullYear()+('0'+(b0.getMonth()+1)).slice(-2)+('0'+b0.getDate()).slice(-2); }
    T.innerHTML='📄 영업 후속 ▸ '+(isO?'제출 후 14일 넘게 답 없는 견적':'채택됐는데 판매 전');
    if(!keep){ H.innerHTML=''; B.innerHTML='<tr><td class="empty">조회 중…</td></tr>'; }
    post('/mangr/pipelineList.do','stage='+(isO?'S':'A'))
      .then(function(r){ return r.json(); })
      .then(function(j){ if(!cur()) return; var all=(j&&j.data)||[];
        var rows=all.filter(function(r){ if(isO){ var sd=String(r.submitDt||'').replace(/[^0-9]/g,''); return sd.length>=8 && sd.slice(0,8)<=a14; } return n(r.saleCnt)===0; });
        if(isO){ var sdOf=function(r){ return String(r.submitDt||'').replace(/[^0-9]/g,''); }; rows.sort(function(a,b){ return sdOf(a)<sdOf(b)?-1:(sdOf(a)>sdOf(b)?1:0); }); }   /* 제출일 표기(2026-11-24 · 20261124)가 섞여도 숫자만으로 */
        drawQt(isO?'S':'A', rows);
        if(all.length>=500) C.innerHTML+=' <span style="color:var(--sub)">(최근 견적 500건 안에서)</span>';
        if(!rows.length) B.innerHTML='<tr><td colspan="10" class="empty">'+(isO?'제출 후 14일 넘게 답이 없는 견적이 없습니다.':'채택된 견적은 모두 판매로 이어졌습니다.')+'</td></tr>'; })
      .catch(fail);
  }
  if(!keep) toList();
}
/* 출고미상 줄 → 매출내역 ▸ ④ 정산서 원본을 그 달 기간으로 열고 조회까지 (셸의 매출마감 경고 salesUnmatchedGo 와 같은 길). 그 메뉴가 없으면 매출마감으로 */
function goSettle(ym){
  try{
    var P=window.parent, d=P.document, mi=d.querySelector('a.mi[data-key="outHist"]');
    if(mi && typeof P.logiGo==='function' && typeof P.ohTab==='function' && typeof P.ohQuery==='function'){
      var y=ym.slice(0,4), m=ym.slice(4,6), last=new Date(+y, +m, 0).getDate();
      P.logiGo('outHist', mi);
      var f=d.getElementById('slsFrom'), t=d.getElementById('slsTo');
      if(f) f.value=y+'-'+m+'-01'; if(t) t.value=y+'-'+m+'-'+('0'+last).slice(-2);
      if(typeof P.ohRangeSync==='function') P.ohRangeSync();
      P.ohTab('settle'); P.ohQuery(); return;
    }
  }catch(e){}
  openMenu('closeSales');
}
/* 그 일을 하는 화면으로 — 셸(부모)의 메뉴를 그대로 누른다(메뉴 강조·iframe 로드·다시 보일 때 알림이 메뉴와 똑같이 돈다) */
function openMenu(key){
  try{
    var a=window.parent && window.parent.document.querySelector('a.mi[data-key="'+key+'"]');
    if(a){ a.click(); return; }
  }catch(e){}
  _alertBox('그 화면을 메뉴에서 찾지 못했습니다. 왼쪽 메뉴에서 직접 열어 주세요.',{icon:'ℹ️'});
}
/* 셸이 이 화면을 다시 보여 줄 때(메뉴를 다시 눌렀을 때) 숫자를 새로 센다 — 다른 화면에서 발주·판매를 했을 수 있다 */
window.konetShown=function(){ load(); };
setRange(3);
</script>
</body>
</html>
