<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>발주서 관리</title>
<!--
  발주서 관리 (2026-09-03 신설) — 매입 관리 ▸ 발주서 관리. 사이드바 iframe(logiFrame) 화면.
  · 거래처에 보낼 발주서를 등록/수정/삭제 · 🖨 인쇄(poPrint.jsp) · 📥 엑셀 · 💬 카톡 공유 · 🔗 링크 복사
  · 카톡 공유 = 카카오 JavaScript SDK 「공유하기」 카드(제목·설명·[웹페이지로 보기]) → 공개 주소 /pub/po.do?t=토큰 (로그인 없이 읽기만)
      키 = src/main/resources/kakao.properties 의 kakao.js.key (Kakao Developers 앱의 JavaScript 키, 플랫폼 Web 에 이 사이트 도메인 등록 필요)
      키가 없거나 SDK 를 못 불러오면 「🔗 링크 복사」로 주소를 카톡에 붙여 넣는다(카드 미리보기는 og: 태그로 뜬다).
  · 매입전환은 예정(버튼만) — 매입 등록 화면과 연결 규칙을 정한 뒤 붙인다.
  · 표: TBL_PO_MST / TBL_PO_DTL — 매입전표와 별개. 재고에는 영향이 없다.
-->
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/comp-set.js?v=20260917"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/vendor-pick.js?v=20260911"></script>
<%-- 칸 폭 조절 — 머리글 오른쪽 경계를 끌면 그 칸이 늘고 준다(더블클릭 = 처음 폭으로).
     표에 data-colrz="이름" 만 주면 걸린다. 폭은 localStorage 에 남아 다음에도 그대로. --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-colresize.js?v=20260907"></script>
<%-- 팝업 창 끌어 옮기기 (2026-09-10 「발주서 팝업도 움직이게」) — 판매·매입등록과 같은 공용 파일.
     이 화면 팝업은 제목줄 이름이 .ph 라 둘째 인자로 알려 준다. 제목줄을 잡고 끈다 · 더블클릭 = 처음 자리 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-popdrag.js?v=20260910b"></script>
<%-- 명세 표 높이 막대 (2026-09-10 「발주서 표도 높이 조절 막대」) — 판매·매입등록과 같은 공용 파일.
     표 바로 밑 막대를 아래로 끌면 늘고 위로 끌면 준다 · [▲ 줄이기][▼ 늘리기] · 더블클릭 = 처음(38vh 까지 저절로) · 높이 기억.
     이 화면은 합계줄이 표 안(tfoot)이라 막대를 표 상자 바로 뒤에 붙인다(둘째 인자 = 표 상자 자신). --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-gridgrip.js?v=20261014"></script>
<%-- 아래 발주서 목록 표에도 같은 막대 (2026-09-10 「발주서 목록 표에도 높이 막대」) — 높이는 표마다 따로 기억한다(poReg / poRegList) --%>
<script type="text/javascript">konetPopDrag('.pop', '.ph'); konetGridGrip('poGridWrap', 'poGridWrap', 'poReg'); konetGridGrip('poListWrap', 'poListWrap', 'poRegList');</script>
<%-- 전송이력 — 발주서를 <누구에게 · 어떤 방법으로> 보냈는지 남기고 보여 준다 (2026-09-10).
     판매등록 거래명세표와 **같은 파일·같은 표**를 쓴다(docGb 로만 갈린다). --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/send-hist.js?v=20260910f"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/list-items.js?v=20261211"></script>   <%-- 목록 「상품코드 같이보기」 (2026-12-11) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/prod-photo-view.js?v=20261225a"></script>   <%-- 상품 사진 보기 — 명세 표·상품 선택 창 상품코드 앞 작은 사진, 누르면 크게 (2026-12-24) --%>
<script src="https://t1.kakaocdn.net/kakao_js_sdk/2.7.4/kakao.min.js" crossorigin="anonymous"></script>
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 16px; }
  h2{ margin:0 0 4px; font-size:20px; }
  .sub{ color:#6b7a89; margin-bottom:10px; font-size:12.5px; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; padding:10px 12px; margin-bottom:12px; }
  .hd{ display:flex; gap:10px; align-items:center; flex-wrap:wrap; }
  .hd label{ font-weight:700; color:#37475a; }
  .hd input[type=date], .hd input[type=text], .hd select{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; }
  .hd input[readonly]{ background:#f4f6f8; }
  /* 입고예정일 — 눈에 띄게 (2026-12-08 사용자 「입고예정일 색깔표시」) : 라벨 파랑 · 칸 파란 테두리 + 옅은 파랑 바탕 · 날짜가 들어 있으면(.has) 글자 굵게·바탕 한 톤 진하게 */
  /* 라벨을 파란 딱지로 (같은 날 사용자 「표시구분 표시」 — 라벨에 밑줄 친 캡처) : 파란 글자만으로는 옆 라벨(발주일자·담당자)과 구분이 안 됐다 */
  .hd label.due-lb{ display:inline-flex; align-items:center; height:26px; padding:0 10px; border-radius:6px; background:#1d4f91; color:#fff; font-weight:800; white-space:nowrap; }
  .hd input#dueDt{ border:1.5px solid #2f6fd6; background:#f1f6ff; color:#173f75; }
  .hd input#dueDt.has{ background:#dfeaff; font-weight:800; }
  /* 줄별 입고예정일 (2026-12-09) — 머리 예정일을 따르는 줄(.inh)은 흐리게 · 따로 적은 줄은 파랑 굵게 · 덜 들어왔는데 날이 지난 줄(.late)은 빨강 · 다 들어온(마감한) 줄(.done)은 옅게 */
  table.g input.ldue{ text-align:center; font-size:12.5px; padding:3px 0; color:#173f75; font-weight:800; font-family:inherit; }
  table.g input.ldue.inh{ color:#8a97a4; font-weight:400; }
  table.g input.ldue.late{ color:#c0392b; }
  table.g input.ldue.done{ opacity:.55; }
  /* 줄별 입고예정일 [✕] — 그 줄 날짜를 통째로 지운다(날짜 칸의 Delete 는 커서 자리만 지운다). 2026-12-09 사용자 「일자초기화도 해줘 개별」 */
  .ldbox{ display:flex; align-items:center; gap:2px; }
  .ldbox input.ldue{ flex:1 1 auto; min-width:0; width:auto; }
  .ldx{ flex:none; border:0; background:transparent; color:#7b8794; cursor:pointer; font-size:13px; font-weight:700; line-height:1; padding:2px 3px; border-radius:4px; font-family:inherit; }
  .ldx:hover{ color:#fff; background:#c0392b; }
  /* 매입전환 창 표 — 칸 너비를 고정하고 상품명만 줄바꿈한다(창이 좁아도 맨 끝 「남는 수량 · 입고예정일」이 안 잘리게) */
  table.g.cvt{ table-layout:fixed; }
  /* 줄 창고 (2026-12-16) — 흐린 글자 = 위에서 고른 창고 그대로 / 주황 꼬리표 = 다른 창고로 */
  .cvlw{ display:inline-block; padding:0 7px; border-radius:8px; font-size:13px; line-height:20px; cursor:pointer; color:#1b4f86; font-weight:700; background:#f4f8fc; border:1px solid #c3d3e4; white-space:nowrap; }   /* 흐려서 안 보인다는 지적(2026-12-16 「사용자 희미하다고 함」) → 진한 파란 글 + 옅은 테두리 */
  .cvlw:not(.on)::after{ content:' ▾'; font-size:10px; color:#7f95ad; }
  .cvlw:hover{ border-color:#1b4f86; background:#e8f1fb; }
  .cvlw.on{ background:#fff1dc; color:#b45309; border:1px solid #f0cf9a; font-weight:800; }
  .cvlw.on.hq{ background:#e3f3ee; color:#137a6c; border-color:#b5dccf; }
  table.g.cvt td.cvlwtd{ white-space:normal; line-height:1.6; padding:2px 4px; text-align:left; font-size:12.5px; }
  table.g.cvt td.cvlwtd .dim{ color:#4a5866; font-weight:600; }
  #cvLwPop{ z-index:260; }
  #cvLwPop .box{ width:min(560px,96vw); }
  #cvLwPop .lwrow{ display:flex; align-items:center; gap:8px; margin:9px 0; font-size:13.5px; text-align:left; }
  #cvLwPop .lwrow > label{ flex:0 0 92px; color:#5b6875; font-weight:700; }
  #cvLwPop select, #cvLwPop input[type=text]{ border:1px solid var(--bd); border-radius:6px; padding:5px 7px; font-size:14px; height:auto; }
  #cvLwPop input[type=text]{ width:74px; text-align:right; flex:0 0 auto; }
  #cvLwPrev{ margin-top:8px; padding:8px 10px; border-radius:8px; background:#f3f7fb; border:1px solid #d9e3ee; font-size:13.5px; line-height:1.7; text-align:left; }
  table.g.cvt th{ padding:6px 2px; }
  /* «넣는 칸»(이번 BOX · EA) — 연노랑 바탕 + 굵은 파랑 글자. 나머지 칸은 보기만 하는 칸이다 (2026-12-10 사용자 캡처 「표시부분 색깔구분해줘요」) */
  table.g.cvt th.cvin{ background:#ffe08a !important; color:#5c4300 !important; }   /* 머리줄 공통 색(아래 table.g th … !important)을 이긴다 */
  table.g.cvt td.cvin{ background:#fff7cf; }
  table.g.cvt td.cvin input{ color:#173f75; }   /* 굵게는 안 한다(같은 날 사용자 「굵은 숫자는 제거」) */
  table.g.cvt td.cvin input:focus{ background:#fff; outline:2px solid #e0a800; outline-offset:-2px; }
  table.g.cvt td.cvnm{ white-space:normal; word-break:break-all; line-height:1.3; font-size:12.5px; padding:3px 5px; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 13px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; white-space:nowrap; }
  .btn:hover{ border-color:var(--teal); }
  .btn.teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .btn.red{ background:#c0392b; color:#fff; border-color:#c0392b; }
  .btn.blue{ background:#1f6fb3; color:#fff; border-color:#1f6fb3; }
  .btn.kakao{ background:#fee500; color:#191919; border-color:#f2d900; }
  .btn:disabled{ opacity:.45; cursor:default; }
  .gridwrap{ overflow:auto; border:1px solid var(--bd); border-radius:8px; max-height:38vh; }
  /* ↑ 기본은 줄 수만큼 자라다 38vh 에서 멈춘다. 높이 막대(ui-gridgrip.js, 2026-09-10)로 고르면 그 높이로 고정되고
       이 max-height 도 풀린다(창의 92% 까지) · 막대 더블클릭 = 이 기본 모양으로 */
  table.g{ border-collapse:collapse; width:100%; font-size:13.5px; white-space:nowrap; }
  table.g th{ background:#dfeaf5; color:#1f2a37; border:1px solid var(--bd); padding:6px 6px; position:sticky; top:0; z-index:2; font-weight:800; }
  table.g td{ border:1px solid var(--bd); padding:2px 4px; text-align:right; height:30px; }
  table.g td.c{ text-align:center; } table.g td.l{ text-align:left; }
  table.g input{ width:100%; border:0; background:transparent; font-size:13.5px; padding:4px 2px; text-align:right; }
  table.g input.l{ text-align:left; }
  table.g input:focus{ outline:2px solid #bfe3dc; border-radius:3px; }
  table.g td.ro{ background:#fafbfc; color:#37475a; }
  /* 저장 전 새 줄 (2026-12-24 사용자 「기존것하고 저장전 자료구분이 안되서」 · 「판매 ,매입 , 발주서 모두」) — 저장된 발주서에 새로 넣은 줄만 초록 */
  table.g tr.newln td{ background:#ecf9f0; }
  table.g tr.newln td:first-child{ background:#bfe8cd; color:#14693b; font-weight:800; box-shadow:inset 4px 0 0 #2e9e5b; }
  .po-inwh{ margin-top:2px; font-size:11px; line-height:1.2; color:#1b4f86; font-weight:700; white-space:nowrap; }   /* 입고 칸 — 들어온 창고 (2026-12-17) */
  /* 현재고·적정·최근발주 칸 (2026-09-16) — 빨강 = 적정재고 미달·0 이하 / 14일 안 발주(아직 매입 안 됨). 팝업의 현재고 칸도 같은 색 */
  table.g td.rcnt{ font-size:12px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:190px; }
  table.g td.rcv{ font-size:12px; white-space:nowrap; }
  table.g td.stk, table.g td.hqs{ cursor:help; }   /* 마우스를 올리면 창고별 수량 (2026-12-19) */
  table.g td.stk.low, table.g td.rcnt.warn, table.g td.pend.warn, .pb td.low{ color:#c0392b; font-weight:800; background:#fff5f5; }
  table.g td .low, .pb td .low{ color:#c0392b; font-weight:800; }
  table.g td .dim, .pb td .dim{ color:#8a98a8; font-weight:400; }
  table.g td input.vpc{ background:#fff8dc; }   /* 단가 — 이 거래처보다 싼 곳이 있다(P2-b, 툴팁에 어디·얼마) */
  table.g tr.tot td{ background:#e2efda; font-weight:800; color:#375623; }
  table.g .lnk{ color:var(--teal); text-decoration:underline; cursor:pointer; }
  table.g .del{ color:#c0392b; cursor:pointer; font-weight:800; }
  table.g input.pin::placeholder{ color:#9aa7b3; font-weight:400; }   /* 빈 줄 코드 칸 입력검색 (2026-09-10) */
  /* 전표 상태 꼬리표 (2026-12-24) — 신규(저장 전 새 전표)만 초록으로 보인다. 「기존 … 수정 중」 주황 꼬리표는 같은 날 뺐다
     (사용자 「입력시 표시 있으니 기존수정중 … 내용 제거」 — 새로 넣은 줄이 초록으로 보이므로) */
  .trx-st{ display:inline-block; flex:0 0 auto; margin-left:8px; padding:4px 12px; border-radius:14px; font-size:13px; font-weight:800; white-space:nowrap; line-height:1.35; }
  .trx-st:empty{ display:none; }
  .trx-st.new{ background:#e2f5e9; color:#14693b; border:1px solid #9bd3b0; }
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; margin-top:10px; }
  .bar .cnt{ color:#37475a; font-size:13.5px; font-weight:700; background:#eef4f2; border:1px solid #cfe0da; border-radius:14px; padding:5px 13px; }
  .bar .cnt b{ color:var(--teal); }
  .listwrap{ overflow:auto; border:1px solid var(--bd); border-radius:8px; max-height:max(200px,30vh); }
  /* ↑ 발주서 목록도 높이 막대(ui-gridgrip.js, 2026-09-10) — 고르면 그 높이로 고정되고 이 max-height 가 풀린다 · 더블클릭 = 이 기본 모양 */
  table.lst{ border-collapse:collapse; width:100%; font-size:13.5px; white-space:nowrap; }
  table.lst th{ background:#b9ded4; color:#0b4f43; border:1px solid var(--bd); padding:7px 8px; position:sticky; top:0; font-weight:800; }
  table.lst td{ border:1px solid var(--bd); padding:6px 8px; text-align:center; }
  table.lst td.r{ text-align:right; } table.lst td.l{ text-align:left; }
  table.lst tr{ cursor:pointer; } table.lst tr:hover td{ background:#f3f8f6; } table.lst tr.on td{ background:#fdeef0; font-weight:700; }
  .empty{ padding:22px; text-align:center; color:#9aa7b3; }
  /* 팝업(거래처·상품) */
  .pop{ display:none; position:fixed; inset:0; background:rgba(0,0,0,.35); z-index:200; }
  .pop.on{ display:block; }
  .pop .box{ background:#fff; width:min(900px,96vw); max-height:80vh; margin:6vh auto; border-radius:12px; display:flex; flex-direction:column; box-shadow:0 12px 40px rgba(0,0,0,.25); }
  .pop .ph{ padding:12px 16px; border-bottom:1px solid var(--bd); font-weight:800; display:flex; gap:8px; align-items:center; }
  .pop .ph input{ flex:1; height:32px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; }
  .pop .pb{ padding:0 16px 12px; overflow:auto; }
  .pop table{ width:100%; border-collapse:collapse; font-size:13px; }
  .pop th{ background:#eef3f2; border:1px solid var(--bd); padding:6px 8px; position:sticky; top:0; }
  .pop td{ border:1px solid var(--bd); padding:6px 8px; text-align:center; }
  .pop td.l{ text-align:left; } .pop td.r{ text-align:right; }
  .pop tr.pick{ cursor:pointer; } .pop tr.pick:hover td{ background:#f3f8f6; }
  .pop tr.sel td{ background:#eaf5f1; }
  .pop td.ck, .pop th.ck{ padding:4px; }
  .pop td.ck input, .pop th.ck input{ width:16px; height:16px; cursor:pointer; vertical-align:middle; }
  .pop .pf{ padding:10px 16px; border-top:1px solid var(--bd); text-align:right; }
  /* 🔎 품목 발주이력 (2026-11-05) — 목록 도구줄의 품목 후보 · 거래처 묶음 줄 */
  #phList{ position:absolute; left:0; right:0; top:34px; max-height:260px; overflow:auto; background:#fff; border:1px solid var(--bd); border-radius:6px; box-shadow:0 8px 24px rgba(0,0,0,.15); z-index:50; display:none; min-width:360px; }
  #phList div{ padding:5px 10px; cursor:pointer; font-size:13px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #phList div:hover, #phList div.sel{ background:#e3f2ee; }
  table.lst tr.phv td{ background:#dff0ee; border-top:2px solid #9fc9c0; font-weight:700; color:#125a4e; text-align:left; cursor:default; }
  table.lst tr.phi td.rem{ color:#a6241c; font-weight:700; }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「매입관리, 입고내역도」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 합계 줄 크림(#fcf8e3). 그 밖의 줄 색·배지·입력칸은 그대로 */
  table.g th, table.lst th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; border:1px solid #9fb6c3 !important; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3; }
  table.g td, table.lst td{ border:1px solid #c9d3dc; }
  table.g tr.tot td{ background:#fcf8e3 !important; color:#1f2a37; font-weight:800; }
/* 입고처 칸 색 구분 (2026-12-29 「색깔구분」) — 발주서 화면·매입전환 창 둘 다 옅은 주황. 적은 글은 진하게, 안내 글은 흐리게 */
</style>
</head>
<body>
<div class="wrap">
  <h2>📋 발주서 관리</h2>
  <div class="sub">거래처에 보낼 <b>발주서</b>를 만듭니다 — 저장 후 <b>🖨 인쇄</b>·<b>📥 엑셀</b>·<b>💬 카톡 공유</b>(받는 쪽은 로그인 없이 발주서만 봅니다). 매입전표·재고와는 별개입니다.</div>

  <div class="card">
    <div class="hd">
      <label>발주일자</label><%-- max : 연도 4자리 뒤 저절로 월 칸으로 — 숫자 8자리(20261208)를 이어 칠 수 있게 (2026-12-08 사용자 「발주일자·조회기간도 숫자 8자리로 입력되게」 · 입고예정일 칸과 같은 수법). 이 화면의 날짜 칸 넷(poDt · frDt · toDt · cvDt) 모두 --%><input type="date" id="poDt" max="9999-12-31" onchange="poDtChanged()">
      <label>번호</label><input type="text" id="poNo" readonly style="width:64px; text-align:center">
      <label>거래처</label><input type="text" id="venNm" placeholder="거래처명 입력·선택" style="width:220px" autocomplete="off"><span id="poVatTag" style="display:none;margin-left:4px;padding:2px 8px;border-radius:10px;font-size:12px;font-weight:700;white-space:nowrap" title="거래처 관리의 부가세 설정 — 포함이면 단가에 부가세가 들어 있어 매입금액 = 금액"></span>
      <button class="btn" onclick="venOpen()">거래처</button>
      <label>담당자</label><input type="text" id="mgrNm" value="${sessionScope.s_user_nm}" readonly style="width:110px">
      <%-- ★입고예정일 (2026-12-08 사용자 「발주서관리에서 입고예정일 등록하게 하고 로그인하면 입고예정일 3일전부터 팝업으로 발주정보 뜨게」)
           · 비워 두면 예정일 없음(로그인 알림에 안 뜬다). 발주일자보다 빠른 날은 저장이 안 된다.
           · 적어 두면 예정일 3일 전부터 **로그인할 때** 「입고 예정 발주」 창에 뜬다 — 다 들어오거나(매입전환) 남은 줄을 마감하면 빠진다. 창 = asset/js/emp-badge.js(poDueShow)
           · 칸 = TBL_PO_MST.DUE_DT (docs/sql/20261208_po_due_dt.sql). 옆 꼬리표(#dueTag) = 오늘 기준 D-n · 오늘 · n일 지남 --%>
      <label title="이 발주가 들어올 창고(본사 1A · 어비리 2A …).&#10;발주서 인쇄에 「입고 장소」로 찍히고, [매입 전환] 창의 창고가 이 값으로 시작합니다 — 매입 전표의 창고가 재고 기록의 «처음 들어온 창고»로 남습니다.&#10;비워 두면 「미지정」(종전과 같음).">입고 창고</label><select id="poWh" style="width:170px; margin-right:10px" title="이 발주가 들어올 창고 — 창고 목록은 기준정보 ▸ 창고 관리에서 「사용 = 예」인 것"><option value="">미지정</option></select><button type="button" class="btn" id="poWhAll" onclick="lineWhAll()" style="height:28px; padding:0 8px; font-size:12px; margin-left:-6px; margin-right:10px" title="줄마다 따로 고른 입고 창고를 지워 모든 줄이 이 창고를 따르게 합니다">↓ 전체 적용</button><%-- 입고 창고 (2026-12-16 「외부거래처 발주 및 입고를 통해 어디로 입고인지 정해서」) — TBL_PO_MST.WH_CD --%><label title="이 발주가 들어오기로 한 날.&#10;적어 두면 예정일 3일 전부터 로그인할 때 「입고 예정 발주」 창에 뜹니다 — 다 들어오거나 남은 줄을 마감하면 빠집니다.&#10;비워 두면 알림에 안 뜹니다." class="due-lb">입고예정일</label><%-- max : 연도를 4자리로 묶는다 — 없으면 크롬이 연도를 6자리까지 받아 「20261223」을 이어 치면 202612년이 된다(실측). 있으면 2026 뒤 저절로 월 칸으로 넘어간다 --%><input type="date" id="dueDt" max="9999-12-31" onchange="dueTagPaint()" title="이 발주가 들어오기로 한 날 — 예정일 3일 전부터 로그인할 때 알림 창에 뜹니다. 비워 두면 안 뜹니다.&#10;입력 : 달력 그림을 눌러 고르거나, 칸을 누르고 숫자 8자리(예 20261223)를 이어서 칩니다. 지우기 = 옆 [✕ 비우기]"><button type="button" class="btn" id="dueClr" onclick="dueClear()" style="padding:0 9px" title="입고예정일을 비웁니다(연·월·일 한 번에) — [발주서 저장]을 눌러야 반영됩니다.&#10;칸에서 Delete 를 누르면 커서가 있는 자리(연도·월·일 중 하나)만 지워집니다">✕ 비우기</button><%-- [↓ 전체 적용] (2026-12-09 사용자 「입고예정일 전체적용하기도 하고 개별 입고예정일 입력할 수도 있게」) — 줄에 따로 적은 날짜를 지워 모든 줄을 이 날짜에 맞춘다. 줄은 아래 표의 「입고예정」 칸에서 따로 적는다 --%><button type="button" class="btn" id="dueAllBtn" onclick="dueAll()" style="padding:0 9px" title="아래 모든 줄의 입고예정일을 이 날짜로 맞춥니다(줄에 따로 적어 둔 날짜는 지워집니다) — [발주서 저장]을 눌러야 반영됩니다.&#10;줄마다 다른 날이면 표의 「입고예정」 칸에 그 줄만 따로 적으세요. 안 적은 줄은 늘 이 날짜를 따릅니다.">↓ 전체 적용</button><span id="dueTag" style="display:none;margin-left:4px;padding:2px 8px;border-radius:10px;font-size:12px;font-weight:700;white-space:nowrap"></span>
      <%-- 📋 발주목록 리스트 (2026-10-02 「표시 부분에 버튼 추가」) — 대시보드 [📋 발주목록 실행]이 만든 적정재고 미달 품목을 골라 담는다. 거래처를 골라야 담긴다 --%>
      <button class="btn" id="btnReq" onclick="rqOpen()" title="대시보드(납기현황표)의 [📋 발주목록 실행]으로 만든 발주목록을 봅니다.">📋 발주목록 리스트</button>
      <%-- 💬 카톡 주문 (2026-11-05 「판매등록 카톡글 올리기처럼 발주서관리에서」) — 카톡 글을 붙여넣어 품목·수량으로 갈라 명세에 담는다 --%>
      <button class="btn kakao" id="btnKt" onclick="ktOpen()" title="카톡 주문 창이 열립니다.&#10;「복숭아자두--2 레드자몽--1 …」 같은 글을 붙여넣고 [분류]하면 품목·수량으로 갈라 보여 주고,&#10;체크한 줄을 [→ 발주서로] 넘겨 이 화면에서 확인 후 [발주서 저장]합니다.">💬 카톡 주문 가져오기</button>
      <%-- ☑ 사진보기 (2026-12-24 사용자 「매입,판매,발주서 사진 내용 사진보기 체크하면 보이게로 변경」) — 꺼 두면(처음) 상품 사진이 안 보인다. 동작은 prod-photo-view.js(.ppv-ck) --%>
      <label class="ppv-ckl" title="체크하면 상품코드 앞에 상품 사진이 보입니다(명세 표 · 상품 선택 창). 사진을 누르면 크게 봅니다 — 사진은 상품코드 등록에서 넣습니다"><input type="checkbox" class="ppv-ck" data-ppk="po"> 사진보기</label>
      <span id="stat" class="trx-st new" style="margin-left:auto"></span><span id="poNewLn" class="trx-st new" style="margin-left:auto"></span>
    </div>
    <div class="gridwrap" id="poGridWrap" style="margin-top:10px">
      <%-- ★[2026-09-10] 삭제 칸을 맨 끝 → # 바로 뒤로 옮기면서 칸 폭 보관 이름을 poReg-grid → poReg-grid2 로 바꿨다.
           칸 수(17)는 그대로라 옛 이름을 두면 저장된 폭이 한 칸씩 밀려 엉뚱한 칸에 걸린다(ui-colresize 는 칸 수만 본다). --%>
      <table class="g" id="grid" data-colrz="poReg-grid7"><%-- grid3→grid4 : 「입고예정」 칸이 늘었다(2026-12-09) --%><%-- grid2→grid3 : 칸이 3개 늘어 저장된 칸 폭이 어긋나므로 키를 올렸다(2026-09-16) --%>
        <thead><tr>
          <th style="width:36px">#</th><th style="width:40px" title="이 줄 삭제">삭제</th><th style="width:112px" title="빈 줄은 코드·상품명을 직접 쳐서 고릅니다 (↑↓·Enter) — 🔍 = 상품 선택 팝업">코드</th><th style="min-width:230px">상품명</th><th style="width:130px">규격</th>
          <%-- 현재고·적정·최근발주 (2026-09-16 「재고 파악이 안 돼 중복 발주」) — 발주하는 순간 보이게. 빨강 = 적정 미달 / 14일 안 발주(아직 매입 안 됨) --%>
          <th style="width:70px" title="재고 원장 합(품목별재고현황과 같은 숫자). 적정재고 미달·0 이하면 빨강">현재고</th><th style="width:56px" title="상품마스터의 적정재고(SAFE_STOCK). 없으면 —">적정</th><th style="width:70px" id="thHq" title="본사 창고의 재고 합(창고별 재고현황의 본사 재고와 같은 숫자)">본사재고</th><th style="width:56px" title="본사 적정재고(창고별 재고현황에서 넣는 값). 없으면 — · 본사재고가 못 미치면 빨강">적정</th><th style="width:170px" title="이 품목의 가장 최근 다른 발주서 — 며칠 전 · 수량 · 거래처. 14일 안이고 아직 매입전환이 안 됐으면 ⚠ 빨강(중복 발주 확인)">최근발주</th>
          <%-- 미입고·입고 (2026-09-16 P1-b) — 미입고 = 다른 발주서에서 아직 안 들어온 수량(입고예정) · 입고 = 이 줄의 기입고/잔량 + [마감] --%>
          <th style="width:60px" title="이 품목을 다른 발주서에서 발주했는데 아직 안 들어온 수량(입고예정). 있으면 빨강 — 또 발주하기 전에 확인">미입고</th><th style="width:110px" title="이 줄의 기입고 · 잔량(저장된 발주서만). [마감] = 더 안 들어온다 — 잔량을 미입고에서 뺍니다">입고</th><th style="width:122px" title="이 줄이 들어오기로 한 날 — 덜 들어온 줄이면 «남은 수량»이 들어올 날.&#10;흐린 날짜 = 위 입고예정일을 따르는 줄 · 파랑 굵은 날짜 = 이 줄만 따로 적은 날 · 빨강 = 덜 들어왔는데 날이 지남.&#10;칸을 비우면 다시 위 입고예정일을 따릅니다. [발주서 저장]을 눌러야 반영됩니다.">입고예정</th>
          <th style="width:56px">입수</th><th style="width:70px">BOX</th><th style="width:70px">EA</th><th style="width:78px">합계수량</th>
          <th style="width:90px; min-width:84px">단가</th><th style="width:100px">금액</th><th style="width:76px">DC</th><th style="width:100px" id="thSup">공급가</th>
          <th style="width:86px" id="thVat">부가세</th><th style="width:104px">매입금액</th><th style="width:60px">서비스</th><th style="width:130px; min-width:130px">비고</th><th style="width:100px" title="이 줄(품목)이 들어올 창고.&#10;비워 두면(위 창고) 위 「입고 창고」를 따릅니다 — 줄마다 다른 창고로 받을 때만 고릅니다.&#10;[발주서 저장]을 눌러야 저장됩니다.">입고창고</th>
        </tr></thead>
        <tbody id="gbody"></tbody>
        <tfoot><tr class="tot" id="trow"></tr></tfoot>
      </table>
    </div>
    <div class="hd" style="margin-top:8px">
      <%-- 입고처 (2026-12-29 사용자 「기존프로세스는 그대로 발주서 등록시 입고처만 등록할수있게」) — 판매처로 바로 가는 발주의 실제 받는 곳. 재고·매입전환은 위 「입고 창고」만 본다. 칸 = TBL_PO_MST.DLV_TO --%>
      <input type="hidden" id="dlvTo"><%-- 입고처 글 = 「입고 창고」 콤보에서 고른 기타입고처(2026-12-29 「기존 작성한 입고처는 제거」 — 직접 적던 칸은 없앴다) --%>
      <label>비고</label><input type="text" id="remark" style="flex:1; min-width:300px" placeholder="발주서에 찍히는 비고">
    </div>
    <div class="bar">
      <button class="btn teal" onclick="poSave()">💾 발주서 저장</button>
      <button class="btn red" id="btnDel" onclick="poDelete()" disabled>🗑 삭제</button>
      <button class="btn" onclick="poNew()">＋ 새 발주서</button>
      <%-- 추천 발주 (2026-09-16 P1-c 후반) — 적정재고에 못 미치는 품목을 한 번에 담는다.
           ★막지 않는다 : 추천일 뿐이고 수량은 담은 뒤 얼마든 고친다(사용자 원칙 「메시지 처리」). --%>
      <button class="btn" id="btnShort" onclick="shOpen()" title="「현재고 + 입고예정」이 적정재고에 못 미치는 품목을 보여 줍니다. 골라서 담으면 부족한 만큼 수량이 채워집니다.">⚠ 추천 발주</button>
      <span style="width:8px"></span>
      <button class="btn" id="btnPrint" onclick="poPrint()" disabled>🖨 발주서 인쇄</button>
      <button class="btn" id="btnXls" onclick="poExcel()" disabled>📥 엑셀</button>
      <button class="btn kakao" id="btnKakao" onclick="poKakao()" disabled>💬 카톡 공유</button>
      <button class="btn" id="btnLink" onclick="poCopyLink()" disabled>🔗 링크 복사</button>
      <%-- 전송이력 (2026-09-10) — 저장 전에도 열린다(그때는 「전체 이력」 탭만) --%>
      <button class="btn" id="btnHist" onclick="poSendHist()" title="이 발주서를 언제·누구에게·어떤 방법으로 보냈는지 봅니다.&#10;[전체 이력] 탭에서는 기간으로 모든 발주서의 전송을 훑어볼 수 있습니다.">📨 전송이력</button>
      <%-- 📥 발주내역서 엑셀 (2026-12-10 사용자 캡처 「여기에 발주내역서엑셀출력 조건에 맞게 기간별 거래처 일자에 발주번호에 품목내용그대로 출력하게」)
           아래 목록의 조건(조회기간 · 거래처 · 매입전환)에 맞는 발주서를 «품목 줄까지» 한 시트로. 발주서를 열지 않아도 된다(위 [📥 엑셀]은 열어 둔 한 장) --%>
      <span style="width:8px"></span>
      <button class="btn" id="btnXlsAll" onclick="poExcelAll()" title="아래 목록의 조건(조회기간 · 거래처 · 매입전환)에 맞는 발주서를 품목 줄까지 엑셀 한 시트로 받습니다.&#10;발주서 한 줄(아래 목록과 같은 줄) 밑에 그 발주서의 품목 줄이 묶여 나옵니다. 발주서를 열지 않아도 됩니다.">📥 발주내역서 엑셀</button>
      <span id="cvStat" style="margin-left:auto;font-size:13px"></span>
      <button class="btn blue" id="btnCv" onclick="cvOpen()" disabled>📦 매입전환</button>
    </div>
  </div>

  <div class="card">
    <div class="hd">
      <label>조회기간</label><input type="date" id="frDt" max="9999-12-31" data-range-to="toDt"> <span style="color:#8a98a8">~</span> <input type="date" id="toDt" max="9999-12-31">
      <label>거래처</label><input type="text" id="findNm" placeholder="거래처명" style="width:180px" onkeydown="if(event.key==='Enter') poLoad()">
      <%-- 🔎 품목 발주이력 (2026-11-05 3판) — 품목을 고르면 아래 목록이 「거래처 줄 → 그 거래처에 낸 발주 줄」로 바뀐다(날짜 무관). 비우거나 [리스트 조회]면 보통 목록 --%>
      <label title="품목 발주이력 — 코드·상품명을 치고 고르면 아래 목록이 그 품목의 발주 내역(거래처별)로 바뀝니다">품목</label><span style="position:relative"><input type="text" id="phQ" placeholder="품목 발주이력 — 코드·상품명" style="width:220px" autocomplete="off" oninput="phSuggest()" onkeydown="phKey(event)" onblur="setTimeout(phHide,150)"><div id="phList"></div></span>
      <label>매입전환</label><select id="cvFilt" onchange="listRender()" title="매입전환 여부로 목록을 거릅니다(화면에서 — 다시 조회하지 않음)"><option value="">전체</option><option value="N">미전환만</option><option value="Y">전환됨만</option></select>
      <button class="btn teal" onclick="poLoad()">🔍 리스트 조회</button>
      <span class="cnt" id="cnt">-</span>
      <%-- ☑ 상품코드 같이보기 (2026-12-11 사용자 「발주서관리는 1번 체크에」) — 켜면 발주서 줄 밑에 그 발주서의 품목 줄(코드·품명·규격·수량·단가·금액·남음).
           모양 = asset/js/list-items.js · 줄 자료 = /mangr/poLineList.do(발주내역서 엑셀이 쓰는 조회 — 목록과 같은 조건) --%>
      <label class="itl-ck" style="margin-left:10px" title="켜면 아래 목록의 발주서 줄 밑에 그 발주서의 상품(코드·품명·수량·단가·금액)이 같이 보입니다 — 발주서를 하나씩 눌러 보지 않아도 됩니다"><input type="checkbox" id="poItl" onchange="poItlToggle()"> 상품코드 같이보기</label>
      <%-- 삭제 이력 · 복구 (2026-10-26 「발주서관리에서 삭제이력 보여주고 복구기능」) — 목록과 같은 조회기간(발주일자)·거래처 조건으로 지운 발주서를 보여 준다 --%>
      <button class="btn" style="margin-left:auto" onclick="delHist()" title="지운 발주서를 봅니다 — 위 조회기간(발주일자)·거래처 조건 그대로.&#10;골라서 [↩ 선택 복구]를 누르면 지울 때 모습(마지막 저장분) 그대로 되살아납니다.">🗂 삭제 이력</button>
    </div>
    <div class="listwrap" id="poListWrap" style="margin-top:8px">
      <table class="lst" data-colrz="poReg-list"><thead><tr><th>발주일자</th><th>번호</th><th>거래처명</th><th>담당</th><th>품목</th><th>수량</th><th>공급가액</th><th>부가세</th><th>합계</th><th title="[💬 카톡 공유] 단추로 이 발주서를 보낸 횟수 — 링크 복사는 세지 않습니다. 언제·누구에게는 [📨 전송이력]">카톡 공유</th><th title="매입전환 여부(2026-09-23) — ✔ 전환 = 이 발주서로 만든 매입전표가 있음(마지막 전표는 마우스를 올리면). 미전환 = 아직 없음">매입전환</th><th title="입고예정일(2026-12-08) — 발주서 위 「입고예정일」 칸에 적은 날. 아직 덜 들어온 발주서는 D-n · 오늘 · n일 지남 을 같이 보인다(3일 안쪽 주황 · 오늘·지남 빨강). 다 들어온 발주서는 날짜만">입고예정</th><th title="입고 창고(2026-12-16) — 발주서 위 「입고 창고」 칸에 정한 창고. 비어 있으면 미지정 발주서">입고창고</th><th title="입고 현황(2026-09-16) — 미입고 / 부분 입고수량/발주수량 / ✔ 완료 / 마감. 줄마다 연결된 매입 명세로 센다">입고</th><th>등록자</th></tr></thead>
      <tbody id="lbody"><tr><td colspan="15" class="empty">기간을 고르고 [리스트 조회]를 누르세요.</td></tr></tbody></table>
    </div>
  </div>
</div>

<!-- 🗂 삭제 이력 · 복구 (2026-10-26) — 지운 발주서. 골라서 되살린다(지울 때 살아 있던 줄 = 마지막 저장분). 같은 날 같은 번호가 이미 있으면 그 날 다음 번호로 -->
<%-- ═══ 💬 카톡 주문 가져오기 (2026-11-05 — 판매등록 saKtPop 을 발주서에 맞춰 줄인 것) ═══
     떠 있는 창(배경 안 덮음) : 오른쪽 절반에 뜨고 머리줄을 끌어 옮긴다. 저장 단추는 없다 — 담은 뒤 발주서 [💾 발주서 저장] 한 곳. --%>
<style>
  #poKtPop{ display:none; position:fixed; left:46vw; top:3vh; width:53vw; height:92vh; min-width:520px; min-height:360px; resize:both; overflow:hidden; z-index:190;
            background:#fff; border:1px solid #9fc9c0; border-radius:8px; box-shadow:0 14px 40px rgba(15,23,32,.28); font-size:14px; color:#1f2a37; }
  #poKtPop.on{ display:flex; flex-direction:column; }
  #poKtPop > .hd2{ display:flex; align-items:center; gap:8px; padding:9px 14px; border-bottom:1px solid var(--bd); background:#e6f1ee; font-weight:800; font-size:15px; color:#125a4e; border-radius:8px 8px 0 0; cursor:move; user-select:none; flex:0 0 auto; }
  #poKtPop > .bd2{ flex:1 1 auto; min-height:0; display:flex; flex-direction:column; gap:8px; padding:10px 12px 6px; }
  #poKtPop > .ft2{ flex:0 0 auto; padding:6px 12px; border-top:1px solid var(--bd); background:#fafcfb; display:flex; align-items:center; gap:8px; font-size:12.5px; color:#5a6b7a; border-radius:0 0 8px 8px; }
  #poKtPop textarea{ height:150px; border:1px solid var(--bd); border-radius:6px; padding:9px; font-size:13.5px; line-height:1.5; resize:vertical; font-family:inherit; width:100%; box-sizing:border-box; }
  .kt-tbwrap{ flex:1 1 auto; min-height:120px; overflow:auto; border:1px solid var(--bd); border-radius:6px; }
  table.kt{ width:100%; border-collapse:collapse; font-size:12.5px; }
  table.kt th{ position:sticky; top:0; background:#eaf2f0; color:#125a4e; font-weight:600; padding:5px 6px; border-bottom:1px solid var(--bd); white-space:nowrap; z-index:1; }
  table.kt td{ padding:3px 6px; border-bottom:1px solid #eef1f4; vertical-align:middle; white-space:nowrap; }
  table.kt tr.ke td{ background:#f7f8fa; color:#6b7a89; white-space:normal; }
  table.kt input[type=text], table.kt input[type=number]{ height:24px; border:1px solid var(--bd); border-radius:4px; padding:0 5px; font-size:12.5px; }
  table.kt .raw{ color:#5a6b7a; max-width:150px; overflow:hidden; text-overflow:ellipsis; }
  .kt-st{ display:inline-block; padding:1px 7px; border-radius:10px; font-size:11px; font-weight:700; white-space:nowrap; }
  .kt-st.ok{ background:#d5efe9; color:#0b5349; } .kt-st.gs{ background:#fdf0cf; color:#7a5a12; } .kt-st.no{ background:#fde1de; color:#a6241c; } .kt-st.pk{ background:#dbe7f7; color:#274b8f; }
  .kt-prod{ cursor:pointer; border-bottom:1px dashed #9fb6cc; } .kt-prod:hover{ color:#137a6c; }
  .kt-bar{ display:flex; align-items:center; gap:8px 10px; flex-wrap:wrap; font-size:12.5px; }
</style>
<div id="poKtPop">
  <div class="hd2" id="ktHd" title="잡아서 끌면 창이 옮겨집니다">💬 카톡 주문 <span id="ktCnt" style="font-size:12.5px;font-weight:600;color:#137a6c"></span>
    <span style="margin-left:auto;cursor:pointer;font-size:18px;line-height:1" onclick="ktClose()" title="닫기">✕</span></div>
  <div class="bd2">
    <div style="font-size:12.5px;font-weight:800;color:#37475a">① 카톡 글 붙여넣기 <span style="font-weight:600;color:#8a97a4">— 「복숭아자두--2 레드자몽--1 …」 · 「레몬 2박스」 · 「체리 2」 전부 읽습니다</span></div>
    <textarea id="ktText" oninput="ktKeep()" placeholder="카톡 글을 그대로 복사해 붙여넣으세요."></textarea>
    <div style="display:flex;gap:6px"><button class="btn teal" style="flex:1" onclick="ktParseGo()" title="붙여넣은 글 전체를 분류합니다">🔍 분류</button><button class="btn" onclick="ktReset()">비우기</button></div>
    <div class="kt-bar" id="ktBar"></div>
    <div class="kt-tbwrap"><table class="kt"><thead><tr>
      <th style="width:28px"><input type="checkbox" id="ktChkAll" onchange="ktChkAll(this.checked)" title="전체 선택/해제"></th>
      <th style="width:30px">#</th><th style="width:150px">카톡 원문</th><th style="width:120px">읽은 품목</th>
      <th style="min-width:220px">우리 상품 <span style="font-weight:400">(눌러서 바꾸기)</span></th><th style="width:60px">상태</th>
      <th style="width:50px" title="상품마스터 입수수량">입수</th><th style="width:56px">BOX</th><th style="width:56px">EA</th>
      <th style="width:78px" title="상품마스터 매입가 — 담은 뒤 명세에서 고칠 수 있습니다">단가</th><th style="width:88px">금액</th><th>비고</th><th style="width:26px"></th>
    </tr></thead><tbody id="ktBody"><tr><td colspan="13" style="color:#8a97a4;padding:14px;text-align:center">위에 카톡 글을 붙여넣고 [🔍 분류]를 누르세요.</td></tr></tbody></table></div>
  </div>
  <div class="ft2">담기는 [→ 발주서로], 저장은 발주서의 [💾 발주서 저장]에서.</div>
</div>
<div class="pop" id="dlPop"><div class="box" style="width:min(1240px,97vw)">
  <div class="ph">🗂 삭제 이력 <span id="dlSub" style="font-weight:600;font-size:12.5px;color:#6b7a89"></span>
    <span style="margin-left:auto"></span><button class="btn" onclick="delClose()">닫기</button></div>
  <div class="pb"><table><thead><tr>
    <th class="ck" style="width:36px"><input type="checkbox" id="dlAll" onclick="delAllChk(this.checked)" title="이 목록 전체 선택"></th>
    <th style="width:96px">발주일자</th><th style="width:60px">번호</th><th>거래처명</th><th style="width:70px">담당</th>
    <th style="width:44px" title="지울 때 살아 있던 줄 수 — 복구하면 이 줄들이 그대로 돌아옵니다">줄</th>
    <th style="width:70px">수량</th><th style="width:100px">합계</th>
    <th style="width:84px" title="이 발주 줄에 연결된 매입 명세가 있는 줄 수 — 복구하면 입고·잔량이 다시 잡힙니다">매입 연결</th>
    <th style="width:120px">등록</th><th style="width:150px">지운 때 · 사람</th>
    <th style="width:120px" title="같은 날 같은 번호의 발주서가 이미 있으면 복구할 때 그 날의 다음 번호로 바뀝니다">비고</th></tr></thead>
    <tbody id="dlBody"></tbody></table></div>
  <div class="pf" style="display:flex; align-items:center; gap:8px; text-align:left">
    <span id="dlInfo" style="margin-right:auto; color:#6b7a89; font-size:12.5px"></span>
    <button class="btn teal" id="dlGo" onclick="delRestore()" disabled>↩ 선택 복구</button>
  </div>
</div></div>
<!-- 거래처 선택 팝업 -->
<div class="pop" id="venPop"><div class="box">
  <div class="ph">거래처 선택 <input type="text" id="venQ" placeholder="거래처명·코드·사업자번호" oninput="venRender()"><button class="btn" onclick="venClose()">닫기</button></div>
  <div class="pb"><table><thead><tr><th style="width:90px">코드</th><th>거래처명</th><th style="width:110px">대표</th><th style="width:120px">전화</th><th style="width:130px">사업자번호</th></tr></thead><tbody id="venBody"></tbody></table></div>
</div></div>
<!-- 상품 선택 팝업 — ☑ 로 여러 개를 한 번에 담는다(2026-09-07). 줄을 그냥 누르면 종전대로 한 개만 담고 닫힌다. -->
<div class="pop" id="prodPop"><div class="box">
  <div class="ph">상품 선택 <input type="text" id="prodQ" placeholder="코드·상품명·규격" oninput="prodRender()"><label class="ppv-ckl" title="체크하면 상품코드 앞에 상품 사진이 보입니다(명세 표 · 상품 선택 창). 사진을 누르면 크게 봅니다 — 사진은 상품코드 등록에서 넣습니다"><input type="checkbox" class="ppv-ck" data-ppk="po"> 사진보기</label><button class="btn" onclick="prodClose()">닫기</button></div>
  <div class="pb"><table><thead><tr><th class="ck" style="width:38px"><input type="checkbox" id="prodAll" onclick="prodAllToggle(this.checked)" title="이 목록 전체 선택"></th><th style="width:100px">코드</th><th>상품명</th><th style="width:150px">규격</th><th style="width:56px">입수</th><th style="width:70px" title="재고 원장 합 — 적정재고 미달·0 이하면 빨강 (2026-09-16)">현재고</th><th style="width:90px" title="상품마스터 매입가 — 담을 때 단가로 들어갑니다">매입단가</th><th style="width:150px" title="최근 6개월 매입 단가 이력에서 가장 싼 거래처 (P2-b 2026-09-16). 마스터 매입가보다 싸면 빨강 — 발주하기 전에 어디서 살지 보라고">최저 거래처</th><th style="width:60px">과세</th></tr></thead><tbody id="prodBody"></tbody></table></div>
  <div class="pf" style="display:flex; align-items:center; gap:8px; text-align:left">
    <span id="prodSelInfo" style="margin-right:auto; color:#6b7a89; font-size:12.5px">여러 개는 왼쪽 <b>☑</b> 로 고른 뒤 [담기] — 줄을 누르면 한 개만 담고 닫힙니다.</span>
    <button class="btn" id="prodSelClr" onclick="prodSelClear()" disabled>선택 해제</button>
    <button class="btn teal" id="prodSelAdd" onclick="prodAddSel()" disabled>선택한 0개 담기</button>
  </div>
</div></div>

<!-- 추천 발주 (2026-09-16 P1-c 후반) — 적정재고 미달 품목. 상품 선택 팝업과 같은 틀·같은 담기 경로(prodFill) -->
<div class="pop" id="shPop"><div class="box" style="width:min(1180px,97vw)">
  <div class="ph">⚠ 추천 발주 <span id="shSub" style="font-weight:600;font-size:12.5px;color:#6b7a89"></span>
    <input type="text" id="shQ" placeholder="코드·상품명·규격" oninput="shRender()">
    <label style="display:flex;align-items:center;gap:5px;white-space:nowrap;font-size:12.5px;font-weight:700;cursor:pointer" title="끄면 이 발주서에 고른 거래처에서 사던 품목만 보여 줍니다(발주서 한 장 = 거래처 한 곳).">
      <input type="checkbox" id="shAllVen" onchange="shRender()" style="width:14px;height:14px"> 전체 품목
    </label>
    <button class="btn" onclick="shClose()">닫기</button>
  </div>
  <div class="pb"><table><thead><tr>
    <th class="ck" style="width:36px"><input type="checkbox" id="shAll" onclick="shAllToggle(this.checked)" title="이 목록 전체 선택"></th>
    <th style="width:100px">코드</th><th>상품명</th><th style="width:120px">규격</th>
    <th style="width:64px" title="재고 원장 합">현재고</th><th style="width:64px" title="발주했는데 아직 안 들어온 수량">입고예정</th>
    <th style="width:56px">적정</th><th style="width:62px" title="적정 − (현재고 + 입고예정)">부족</th>
    <th style="width:76px" title="부족을 입수 배수로 올린 수량 — 담으면 이 수량이 들어갑니다">추천</th>
    <th style="width:120px" title="가장 최근 입고한 매입처(없으면 상품마스터 거래처)">대표 매입처</th>
    <th style="width:150px" title="최근 6개월 최저가 거래처 — 대표 매입처보다 싸면 빨강">최저 거래처</th>
    <th style="width:78px">단가</th></tr></thead><tbody id="shBody"></tbody></table></div>
  <div class="pf" style="display:flex; align-items:center; gap:8px; text-align:left">
    <span id="shInfo" style="margin-right:auto; color:#6b7a89; font-size:12.5px"></span>
    <button class="btn" id="shClr" onclick="shClear()" disabled>선택 해제</button>
    <button class="btn teal" id="shAdd" onclick="shAddSel()" disabled>선택한 0개 담기</button>
  </div>
</div></div>

<!-- 발주목록 리스트 (2026-10-02) — 대시보드 [📋 발주목록 실행]이 만든 적정재고 미달 품목. 추천 발주 팝업과 같은 틀·같은 담기 경로(prodFill). 거래처를 골라야 담긴다 -->
<div class="pop" id="rqPop"><div class="box" style="width:min(1300px,97vw)">
  <div class="ph">📋 발주목록 리스트 <span id="rqSub" style="font-weight:600;font-size:12.5px;color:#6b7a89"></span>
    <label style="white-space:nowrap;font-size:12.5px;font-weight:700">구분</label>
    <select id="rqGb" onchange="rqLoad()" style="flex:0 0 auto;height:32px;border:1px solid var(--bd);border-radius:7px;padding:0 8px;font-weight:700" title="미등록 = 아직 발주서에 안 담은 것 · 등록 = 발주서에 담아 저장한 것">
      <option value="N">미등록</option><option value="Y">등록</option><option value="">전체</option>
    </select>
    <input type="text" id="rqQ" placeholder="코드·상품명·규격·매입처" oninput="rqRender()">
    <button class="btn" onclick="rqClose()">닫기</button>
  </div>
  <div class="pb"><table><thead><tr>
    <th class="ck" style="width:36px"><input type="checkbox" id="rqAll" onclick="rqAllToggle(this.checked)" title="이 목록의 미등록 전체 선택"></th>
    <th style="width:64px">구분</th><th style="width:92px" title="대시보드에서 [📋 발주목록 실행]을 누른 날">실행일</th>
    <th style="width:100px">코드</th><th>상품명</th><th style="width:120px">규격</th>
    <th style="width:64px" title="실행할 때의 현재고">현재고</th><th style="width:64px" title="실행할 때 이미 발주해 아직 안 들어온 수량">입고예정</th>
    <th style="width:56px">적정</th><th style="width:62px" title="적정 − (현재고 + 입고예정)">부족</th>
    <th style="width:84px" title="부족을 입수 배수로 올린 수량 — 담으면 이 수량이 들어갑니다">발주수량</th>
    <th style="width:130px" title="실행할 때의 대표 매입처(가장 최근 입고한 매입처, 없으면 상품코드의 거래처)">매입처</th>
    <th style="width:78px">단가</th><th style="width:210px" title="등록된 줄 — 담아 저장한 발주서">발주서</th></tr></thead><tbody id="rqBody"></tbody></table></div>
  <div class="pf" style="display:flex; align-items:center; gap:8px; text-align:left">
    <%-- 선택 삭제는 맨 왼쪽에 따로 둔다 (2026-10-02 사용자 「선택삭제는 좌측으로 이동 분리」) — 담기·해제 옆에 있으면 잘못 누르기 쉽다 --%>
    <button class="btn red" id="rqDel" onclick="rqDelSel()" disabled title="고른 미등록 줄을 발주목록에서 지웁니다" style="margin-right:14px">선택 삭제</button>
    <span id="rqInfo" style="margin-right:auto; color:#6b7a89; font-size:12.5px"></span>
    <button class="btn" id="rqClr" onclick="rqClear()" disabled>선택 해제</button>
    <button class="btn teal" id="rqAdd" onclick="rqAddSel()" disabled>선택한 0개 담기</button>
  </div>
</div></div>

<!-- 매입전환 (2026-09-03) — 발주서를 그대로 매입전표로 넣는다. 매입일자 = 실제 들어온 날. 매입 등록과 같은 저장 경로(재고·단가이력 함께) -->
<%-- 매입전환 — 이 줄(전체 또는 일부 수량)을 다른 창고로 (2026-12-16) --%>
<div class="pop" id="cvLwPop"><div class="box" style="margin:14vh auto">
  <div class="ph">🏬 이 줄 입고 창고 <span style="margin-left:auto;cursor:pointer;font-size:18px;font-weight:400" onclick="cvLwClose()">✕</span></div>
  <div class="pb" style="padding:10px 16px 12px">
    <div class="lwrow"><label>품목</label><div id="cvLwProd"></div></div>
    <div class="lwrow"><label>이번 입고</label><div id="cvLwQty"></div></div>
    <div class="lwrow"><label>보낼 창고</label><select id="cvLwWh" onchange="cvLwPrev()" style="min-width:210px;font-weight:800;color:#1b4f86"></select></div>
    <div class="lwrow" style="display:none"><label>수량</label> <%-- 2026-12-17 「낱개 창고도 지정하게 수량은 무시하고」 — 줄 창고는 «줄 전체»만. 전체/일부 고르기는 감춘다(늘 전체) — 수량을 나누는 것은 「창고 이동」 화면 --%>
      <label style="flex:0 0 auto;font-weight:600;color:#1f2d3a;cursor:pointer"><input type="radio" name="cvLwMode" id="cvLwAll" checked onchange="cvLwPrev()" style="flex:0 0 auto;height:auto"> 전체</label>
      <label style="flex:0 0 auto;font-weight:600;color:#1f2d3a;cursor:pointer"><input type="radio" name="cvLwMode" id="cvLwPart" onchange="cvLwPrev()" style="flex:0 0 auto;height:auto"> 일부만</label>
    </div>
    <div class="lwrow" id="cvLwPartRow" style="display:none"><label>보낼 수량</label>
      <span id="cvLwBoxWrap">BOX <input type="text" id="cvLwBox" inputmode="decimal" oninput="cvLwPrev()"></span>
      <span id="cvLwEaWrap">EA <input type="text" id="cvLwEa" inputmode="decimal" oninput="cvLwPrev()"></span>
    </div>
    <div id="cvLwPrev"></div>
  </div>
  <div class="pf" style="display:flex; gap:8px; align-items:center"><button class="btn" id="cvLwClr" onclick="cvLwClear()" title="이 줄의 창고 나눔을 지우고 전부 위에서 고른 창고로" style="margin-right:auto">나눔 지우기</button> <button class="btn" onclick="cvLwClose()">닫기</button> <button class="btn blue" onclick="cvLwApply()">적용</button></div>
</div></div>
<div class="pop" id="cvPop"><div class="box" style="width:min(1120px,98vw); max-height:94vh; margin:3vh auto">
  <div class="ph">📦 매입전환 — 들어온 수량만큼 매입전표로</div>
  <div class="pb" style="padding:14px 16px">
    <div id="cvInfo" style="margin-bottom:8px; color:#37475a; font-size:13.5px"></div>
    <div class="hd" style="gap:8px 10px"><label>매입일자</label><input type="date" id="cvDt" max="9999-12-31" data-nonav="1" title="실제 들어온 날(입고일)"> <span style="color:#6b7a89; font-size:12px; margin-right:14px">← 실제 들어온 날(입고일)</span>
      <%-- ★입고 창고를 눈에 띄게 (2026-12-16 사용자 그림 「여기 구분되게」) — 창고가 7곳이 되어 잘못 고르면 엉뚱한 창고 재고가 늘어난다.
           노란 띠 + 굵은 글 · 사업장별 묶음 · 옆에 「발주서에 정한 창고」/「발주서(어비리 2A)와 다릅니다」(cvWhNote) --%>
      <span id="cvWhBox" style="display:inline-flex; align-items:center; gap:7px; margin-right:14px">
        <label style="white-space:nowrap">입고 창고</label>
        <select id="cvWh" style="width:170px; height:32px; font-weight:800; font-size:14px; color:#1b4f86; background:#e8f1fb; border:1px solid #9fbfe2; border-radius:6px" title="이 매입이 들어갈 창고 — 여기서 고른 창고의 재고가 늘어납니다" onchange="cvDlvSync(); cvWhNote(); cvLwSync()"></select>
        <span id="cvWhNote" style="font-size:12px; white-space:nowrap"></span>
      </span>
      <label>지급구분</label><select id="cvPay"><option>현금</option><option>카드</option><option selected>외상</option><option>계좌이체</option></select></div>
    <%-- 줄별 이번 입고 (2026-09-16 P1-b 부분 입고) — cvRender() 가 채운다 --%>
    <div style="margin-top:10px; max-height:max(160px, calc(94vh - 300px)); overflow:auto; border:1px solid var(--bd)">
      <table class="g cvt" style="width:100%; min-width:640px"><thead><tr><th style="width:26px">#</th><th style="width:86px">코드</th><th>상품명</th><th style="width:36px">입수</th><th style="width:44px">발주</th><th style="width:48px">기입고</th><th style="width:44px">잔량</th><th class="cvin" style="width:62px" title="이번에 들어온 BOX 수 — 여기에 넣습니다">이번 BOX</th><th class="cvin" style="width:40px" title="이번에 들어온 낱개(EA) 수 — 여기에 넣습니다">EA</th><th style="width:48px">합계</th><th style="width:172px" title="[✕] = 그 줄 날짜 지우기. 이번에 다 안 들어오는 줄 — 남는 수량이 들어올 날. 고치면 매입전표를 만들 때 그 줄의 입고예정일로 적습니다(알림이 그 날로 뜹니다)">남는 수량 · 입고예정일</th><th id="cvLwTh" style="width:240px; display:none" title="줄 창고 — 이 줄만 위에서 고른 창고가 아닌 다른 창고로 넣을 때. 누르면 전체 또는 일부 수량을 다른 창고로 보냅니다">창고</th></tr></thead><tbody id="cvBody"></tbody></table>
    </div>
    <div id="cvSum" style="font-size:13px; color:#37475a; margin-top:8px"></div>
    <input type="hidden" id="cvDlv"><%-- 기타입고처 글 — 위 「입고 창고」 콤보가 채운다 (2026-12-29) --%>
    <div id="cvWarn" style="margin-top:12px; color:#c0392b; font-size:12.5px; display:none"></div>
  </div>
  <div class="pf"><button class="btn" onclick="cvClose()">취소</button> <button class="btn blue" id="cvGo" onclick="cvGo()">매입전표 만들기</button></div>
</div></div>
<script>
var CTX='${pageContext.request.contextPath}';
/* ★창고 셀렉트 (2026-09-16 P3) — 값 = 창고코드, 글자 = 이름. 목록은 /prod/whList.do(사용 중인 창고), 처음엔 기본창고.
     전표를 불러오면 cvWhSet(저장된 코드·이름) 으로 맞춘다(옛 전표는 코드가 비어 이름 '물류창고' 만 있다 → 기본창고). */
var _cvWh=[];
/* ★기타입고처 (2026-12-29 「입고창고에 콤보로 뜨길」) — 창고 관리에서 등록한 «판매처로 바로 가는 받는 곳». 창고가 아니다(TBL_DLV_PLACE).
     · 두 콤보(#poWh · #cvWh)의 맨 아래 묶음. 값 = 'D:코드', data-dlv = 「이름, 주소」 글 → 숨은 칸(#dlvTo · #cvDlv) → TBL_PO_MST.DLV_TO
     · 재고가 들어갈 창고는 따로 있다 : hdWh()·cvWhCd() 가 기본창고(또는 그 발주에 저장된 창고 _poDlvWh·_cvDlvWh)를 돌려준다
     · 콤보에는 «창고 관리에 등록된 것만» 나온다(2026-12-29 「창고관리에서 등록된것만」). 저장된 글은 글 전체 → 이름(첫 쉼표 앞) 차례로 맞춰 보고,
       없으면 콤보는 그 발주의 창고로 보이고 저장할 때 글이 빠진다. 목록을 못 받았을 때(_dlvOk=false)만 글을 그대로 지킨다 */
var _dlvOk=false, _dlvP=[], _poDlvWh='', _cvDlvWh='';
function isDlv(v){ return String(v||'').indexOf('D:')===0; }
function dlvTxt(d){ return d.dlvNm+(d.dlvAddr?', '+d.dlvAddr:''); }
function dlvOpts(){ return _dlvP.length ? '<optgroup label="기타입고처">'+_dlvP.map(function(d){ return '<option value="D:'+esc(d.dlvCd)+'" data-dlv="'+esc(dlvTxt(d))+'" title="'+esc(dlvTxt(d))+'">'+esc(d.dlvNm)+'</option>'; }).join('')+'</optgroup>' : ''; }
function dlvDefWh(){ var w=_cvWh.filter(function(x){ return x.defaultYn==='Y'; })[0]||_cvWh[0]; return w ? w.whCd : ''; }
function dlvOptTxt(e){ var o=e && e.selectedIndex>=0 ? e.options[e.selectedIndex] : null; return o && isDlv(o.value) ? (o.getAttribute('data-dlv')||'') : ''; }
/* 글 칸(hid)에 맞는 등록된 입고처를 콤보에서 고른다 — 맞는 게 있으면 true */
function dlvPick(e, hid){
  var h=document.getElementById(hid), t=h.value; if(!t) return false;
  var ds=Array.prototype.filter.call(e.options, function(o){ return isDlv(o.value); }), nm=t.split(',')[0].trim();
  var hit=ds.filter(function(o){ return o.getAttribute('data-dlv')===t; })[0] || ds.filter(function(o){ return o.textContent.trim()===nm; })[0];
  if(hit){ e.value=hit.value; h.value=hit.getAttribute('data-dlv'); return true; }
  if(_dlvOk) h.value=''; return false; }
function cvDlvSync(){ document.getElementById('cvDlv').value=dlvOptTxt(document.getElementById('cvWh')); _cvDlvWh=''; }
function cvWhLoad(){
  post('/prod/dlvPlaceList.do','useOnly=Y').then(function(r){ return r.json(); }).then(function(j){ _dlvP=(j&&j.data)||[]; _dlvOk=!!(j&&j.ok==='Y'); }).catch(function(){}).then(cvWhLoad2); }
function cvWhLoad2(){
  fetch(CTX+'/prod/whList.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'useOnly=Y' })
    .then(function(r){ return r.json(); }).then(function(j){
      _cvWh=(j&&j.data)||[]; var e=document.getElementById('cvWh'); if(!e) return;
      var cur=e.value; if(isDlv(cur)) cur='';
      /* 사업장이 있으면 사업장별로 묶는다 (2026-12-16 「여기 구분되게」) — 본사 / 어비리 / 장서리. 기본창고에는 ★ */
      var one=function(w){ return '<option value="'+esc(w.whCd)+'"'+(w.defaultYn==='Y'?' data-def="1"':'')+'>'+esc(w.whNm)+'</option>'; };
      if(_cvWh.some(function(w){ return w.siteNm; })){ var g={}, ord=[]; _cvWh.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
        e.innerHTML=ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+g[k].map(one).join('')+'</optgroup>'; }).join(''); }
      else e.innerHTML=_cvWh.map(one).join('');
      e.insertAdjacentHTML('beforeend', dlvOpts());
      if(cur && _cvWh.some(function(w){ return w.whCd===cur; })) e.value=cur; else cvWhSet('','');
      _cvWhOk=true; poWhFill(); cvWhNote(); cvLwSync();
    }).catch(function(){});
  /* 줄 창고 칸을 쓸 수 있는 DB 인지 (2026-12-16) — TBL_PURCHASE_DTL.WH_CD */
  post('/mangr/purchaseLineWhOk.do','').then(function(r){ return r.json(); }).then(function(j){ _cvLwOk=!!(j && j.ok==='Y'); cvLwSync(); }).catch(function(){});
}
/* ★★매입전환 — 줄별 입고 창고 (2026-12-16 사용자 「발주서 매입전환 창에서도 줄별 창고 나누게 해줘요」) — 매입등록의 줄 창고(puLw*)와 같은 뜻.
     · 줄의 「이번 입고」 수량 중 «일부 또는 전체»를 위에서 고른 창고(전표 창고)가 아닌 다른 창고로 보낸다. r.wh = [{ cd, all } | { cd, box, ea }] (여러 창고로도).
     · 표 맨 끝 「창고」 칸 : 흐린 글자 = 전표 창고 그대로 / 「1A → 🏬 어비리 2A 10 · 본사 1A 14」. 누르면 창(cvLwOpen).
     · 만들 때 : 같은 발주 줄(poDtlSeq)을 창고마다 조각으로 보낸다 → 서버가 조각마다 매입 명세 한 줄(줄 창고)을 만든다. 발주서의 기입고·잔량은 조각을 더한 값.
     · 칸은 DB 에 줄 창고 칸이 있고 쓰는 창고가 둘 이상일 때만 보인다. 수량을 줄여 나눔이 안 맞으면 나눔을 지우고 알린다(cvSet). */
var _cvLwOk=false, _cvLwIdx=-1;
function cvLwOn(){ return _cvLwOk && _cvWh.length>1; }
function cvLwLab(cd){ var w=cvWhOf(cd); return w ? String(w.whNm||cd) : (cd||''); }
function cvLwSync(){ var p=document.getElementById('cvPop'); if(p && p.classList.contains('on')) cvRender(); }
/* 그 줄에서 다른 창고로 가는 조각 [{cd, box, ea, qty}] — 전표 창고와 같은 것·없는 창고·수량 0·넘치는 것은 뺀다 */
function cvLwParts(r){
  var h=cvWhCd(), out=[], left=n(r.qty);
  (r.wh||[]).forEach(function(p){ if(!p || !p.cd || p.cd===h || !cvWhOf(p.cd)) return;
    var b=p.all?n(r.box):n(p.box), e=p.all?n(r.ea):n(p.ea), q=Math.round((b*r.packQty+e)*1000)/1000;
    if(!(q>0) || q>left+1e-9) return; out.push({ cd:p.cd, box:b, ea:e, qty:q }); left=Math.round((left-q)*1000)/1000; });
  return out;
}
/* 전표 창고에 남는 몫 {box, ea, qty} — 그대로 빼지면 그대로, 아니면 남은 합계를 입수로 다시 가른다 */
function cvLwRest(r, parts){
  var sb=0, se=0, sq=0; parts.forEach(function(p){ sb+=p.box; se+=p.ea; sq+=p.qty; });
  var q=Math.round((n(r.qty)-sq)*1000)/1000; if(!(q>0)) return { box:0, ea:0, qty:0 };
  var b=n(r.box)-sb, e=Math.round((n(r.ea)-se)*1000)/1000;
  if(b<0 || e<0){ b=Math.floor(q/r.packQty); e=Math.round((q-b*r.packQty)*1000)/1000; }
  return { box:b, ea:e, qty:q };
}
/* ★줄 창고 = 콤보 (2026-12-17 사용자 「1번처럼 2번도 콤보로 (수량조정은 없으니)」) — 줄 전체가 고른 창고로. 위 입고 창고와 같으면 «따로 지정 없음». 예전에 일부 수량으로 나눠 둔 줄만 종전 꼬리표(누르면 창) */
function cvLwOpts(sel){
  var one=function(w){ return '<option value="'+esc(w.whCd)+'"'+(w.whCd===sel?' selected':'')+'>'+esc(w.whNm)+'</option>'; };
  if(!_cvWh.some(function(w){ return w.siteNm; })) return _cvWh.map(one).join('');
  var g={}, ord=[]; _cvWh.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
  return ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+g[k].map(one).join('')+'</optgroup>'; }).join('');
}
function cvLwSel(i, v){ var r=_cv[i]; if(!r) return; r.wh=(!v || v===cvWhCd()) ? null : [{ cd:v, all:true }]; cvRender(); }
function cvLwTd(r,i){
  if(!(r.qty>0)) return '<td class="c"><span class="dim">—</span></td>';
  var h=cvWhCd(), parts=cvLwParts(r);
  if(parts.length<=1 && !(parts.length && cvLwRest(r, parts).qty>0)){ var cur=parts.length ? parts[0].cd : h, dif=cur!==h;
    return '<td class="c" style="padding:2px 4px">'+'<select tabindex="-1" onchange="cvLwSel('+i+',this.value)" onclick="event.stopPropagation()" title="이 품목이 들어갈 창고 — 줄 전체가 이 창고로 들어갑니다" style="width:128px;height:26px;font-size:12.5px;font-weight:500;border-radius:6px;padding:0 4px;'+(dif?'color:#b45309;background:#fff1dd;border:1px solid #e0a04a':'color:#1b4f86;background:#e8f1fb;border:1px solid #9fbfe2')+'">'+cvLwOpts(cur)+'</select>'+'</td>'; }
  if(!parts.length) return '<td class="c"><span class="cvlw" onclick="cvLwOpen('+i+')" title="위에서 고른 창고('+esc(cvLwLab(h))+')로 들어갑니다 — 누르면 이 줄만 다른 창고로(전체 또는 일부 수량)">'+esc(cvLwLab(h)||'창고')+'</span></td>';
  var rest=cvLwRest(r, parts);
  return '<td class="cvlwtd" onclick="cvLwOpen('+i+')" style="cursor:pointer" title="누르면 바꾸기"><span class="dim">'+esc(h)+' →</span> '
    + parts.map(function(p){ var w=cvWhOf(p.cd); return '<span class="cvlw on'+(w && w.hqYn==='Y'?' hq':'')+'">🏬 '+esc(cvLwLab(p.cd))+' '+fmtQ(p.qty)+'</span>'; }).join(' ')
    + (rest.qty>0 ? ' <span class="dim">· '+esc(cvLwLab(h))+' '+fmtQ(rest.qty)+'</span>' : ' <span class="dim">(전체)</span>')+'</td>';
}
function cvLwUnits(r){ var b=n(r.box)>0, e=n(r.ea)>0; return { box:r.packQty>1 || b, ea:r.packQty>1 || e || !b }; }
function cvLwOpen(i){
  var r=_cv[i]; if(!r || !(r.qty>0)) return; _cvLwIdx=i;
  var h=cvWhCd(), parts=cvLwParts(r), u=cvLwUnits(r);
  document.getElementById('cvLwProd').innerHTML='<b>'+esc(r.prodCd)+'</b> '+esc(r.prodNm||'');
  document.getElementById('cvLwQty').innerHTML=(r.packQty>1 ? 'BOX '+fmtQ(r.box)+' × 입수 '+fmtQ(r.packQty)+' + EA '+fmtQ(r.ea)+' = ' : '')+'<b>'+fmtQ(r.qty)+'</b>'
    +(parts.length ? ' <span style="color:#b45309">· 지금 '+parts.map(function(p){ return esc(cvLwLab(p.cd))+' '+fmtQ(p.qty); }).join(' · ')+'</span>' : ' <span style="color:#6b7a89">· 지금 전부 '+esc(cvLwLab(h))+'</span>');
  var one=function(w){ return '<option value="'+esc(w.whCd)+'">'+esc(w.whNm)+(w.whCd===h?' (위에서 고른 창고)':'')+'</option>'; }, sel=document.getElementById('cvLwWh');
  if(_cvWh.some(function(w){ return w.siteNm; })){ var g={}, ord=[]; _cvWh.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
    sel.innerHTML=ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+g[k].map(one).join('')+'</optgroup>'; }).join(''); }
  else sel.innerHTML=_cvWh.map(one).join('');
  var other=_cvWh.filter(function(w){ return w.whCd!==h; })[0]; sel.value=parts.length ? parts[0].cd : (other ? other.whCd : h);
  document.getElementById('cvLwAll').checked=true; document.getElementById('cvLwPart').checked=false;
  document.getElementById('cvLwBoxWrap').style.display=u.box ? '' : 'none'; document.getElementById('cvLwEaWrap').style.display=u.ea ? '' : 'none';
  document.getElementById('cvLwBox').value=u.box ? fmtQ(r.box) : '0'; document.getElementById('cvLwEa').value=u.ea ? fmtQ(r.ea) : '0';
  document.getElementById('cvLwClr').style.display=parts.length ? '' : 'none';
  cvLwPrev(); document.getElementById('cvLwPop').classList.add('on');
}
function cvLwClose(){ document.getElementById('cvLwPop').classList.remove('on'); _cvLwIdx=-1; }
/* 창의 입력 → { t, part, mb, me, mq, others(다른 창고로 이미 보낸 조각), room(보낼 수 있는 최대), err } */
function cvLwRead(){
  var r=_cv[_cvLwIdx]; if(!r) return { err:'줄을 찾지 못했습니다.' };
  var h=cvWhCd(), t=document.getElementById('cvLwWh').value, part=document.getElementById('cvLwPart').checked, u=cvLwUnits(r);
  var o={ t:t, part:part, total:n(r.qty) };
  if(!part){ o.mq=o.total; return o; }                     // 전체 — 전표 창고를 고르면 «나눔 지우기»와 같다
  o.others=cvLwParts(r).filter(function(p){ return p.cd!==t; }); var used=0; o.others.forEach(function(p){ used+=p.qty; });
  o.room=Math.round((o.total-used)*1000)/1000;
  o.mb=u.box ? Math.abs(n(document.getElementById('cvLwBox').value)) : 0; o.me=u.ea ? Math.abs(n(document.getElementById('cvLwEa').value)) : 0;
  o.mq=Math.round((o.mb*r.packQty+o.me)*1000)/1000;
  if(t===h) o.err='위에서 고른 창고입니다 — 다른 창고를 고르세요. (전부 되돌리려면 「전체」를 고르세요)';
  else if(!(o.mq>0)) o.err='보낼 수량을 적어 주세요.';
  else if(o.mq>o.room+1e-9) o.err='보낼 수 있는 수량('+fmtQ(o.room)+')보다 많습니다.';
  else if(o.mq===o.total) o.part=false;                    // 전부 적었으면 «전체»와 같다
  return o;
}
function cvLwPrev(){
  var el=document.getElementById('cvLwPrev'), o=cvLwRead(), part=document.getElementById('cvLwPart').checked, h=cvWhCd();
  document.getElementById('cvLwPartRow').style.display=part ? '' : 'none';
  if(o.err){ el.innerHTML='<span style="color:#c0392b;font-weight:700">'+esc(o.err)+'</span>'; return; }
  if(!o.part){ el.innerHTML = o.t===h ? '➜ 이 줄 <b>전체 '+fmtQ(o.total)+'</b> 를 위에서 고른 창고 <b>'+esc(cvLwLab(h))+'</b> 로 (나눔 없음)'
                                      : '➜ 이 줄 <b>전체 '+fmtQ(o.total)+'</b> 를 <b style="color:#b45309">'+esc(cvLwLab(o.t))+'</b> 로'; return; }
  var used=0; o.others.forEach(function(p){ used+=p.qty; }); var rest=Math.round((o.total-used-o.mq)*1000)/1000;
  el.innerHTML='➜ <b style="color:#b45309">'+esc(cvLwLab(o.t))+'</b> 로 <b>'+fmtQ(o.mq)+'</b>'
    + o.others.map(function(p){ return ' &nbsp;·&nbsp; '+esc(cvLwLab(p.cd))+' '+fmtQ(p.qty); }).join('')
    + ' &nbsp;·&nbsp; <b>'+esc(cvLwLab(h))+'</b> 에 <b>'+fmtQ(rest)+'</b> 남김<br><span style="color:#6b7a89;font-size:12.5px">매입전표에서는 창고마다 한 줄씩 생깁니다(발주서의 기입고·잔량은 더한 값).</span>';
}
function cvLwApply(){
  var r=_cv[_cvLwIdx], o=cvLwRead(); if(!r) return;
  if(o.err){ toast(esc(o.err),'⚠️'); return; }
  var h=cvWhCd();
  if(!o.part) r.wh=(o.t===h) ? null : [{ cd:o.t, all:true }];
  else { var keep=(r.wh||[]).filter(function(p){ return p && !p.all && p.cd!==o.t && p.cd!==h; }); keep.push({ cd:o.t, box:o.mb, ea:o.me }); r.wh=keep; }
  cvLwClose(); cvRender();
}
function cvLwClear(){ var r=_cv[_cvLwIdx]; if(r) r.wh=null; cvLwClose(); cvRender(); }
/* 만들 때 보낼 조각 — 줄마다 [전표 창고 몫(whCd 없음)] + [다른 창고 조각들] */
function cvLwItems(){
  var out=[], on=cvLwOn();
  _cv.forEach(function(r){ if(!(r.qty>0)) return;
    var parts=on ? cvLwParts(r) : [];
    if(!parts.length){ out.push({ poDtlSeq:r.poDtlSeq, boxQty:n(r.box), eaQty:n(r.ea), qty:r.qty }); return; }
    var rest=cvLwRest(r, parts);
    if(rest.qty>0) out.push({ poDtlSeq:r.poDtlSeq, boxQty:rest.box, eaQty:rest.ea, qty:rest.qty });
    parts.forEach(function(p){ out.push({ poDtlSeq:r.poDtlSeq, boxQty:p.box, eaQty:p.ea, qty:p.qty, whCd:p.cd }); }); });
  return out;
}
/* 창고별 묶음 [{cd, lab, head, n, q}] — 전표 창고가 앞 (확인창용) */
function cvLwGroups(items){
  var h=cvWhCd(), m={}, ord=[];
  items.forEach(function(x){ var c=x.whCd||h; if(!m[c]){ m[c]={ cd:c, lab:cvLwLab(c)||'기본창고', head:c===h, n:0, q:0 }; ord.push(c); } m[c].n++; m[c].q+=n(x.qty); });
  ord.sort(function(a,b){ return (m[b].head?1:0)-(m[a].head?1:0); });
  return ord.map(function(c){ return m[c]; });
}
/* ★발주서 «입고 창고» (2026-12-16 사용자 「외부거래처 발주 및 입고를 통해 어디로 입고인지 정해서」) — 머리 칸 #poWh. 값 = 창고코드(빈 값 = 정하지 않음).
     목록 = 매입 전환 창과 같은 것(_cvWh — 사용 중인 창고), 사업장이 있으면 사업장별로 묶는다. 저장된 창고가 지금은 「사용 안 함」이면 그 줄을 덧붙여 값을 지킨다.
     _cvWhOk = 목록을 받았는지 — 못 받았으면 저장 때 whCd 를 안 보낸다(서버가 있던 값을 지킨다). */
var _cvWhOk=false;
function poWhFill(){
  var e=document.getElementById('poWh'); if(!e) return; var isD=isDlv(e.value), cur=isD?_poDlvWh:e.value, curNm=(!isD && e.selectedIndex>=0 ? e.options[e.selectedIndex].text : '');
  var one=function(w){ return '<option value="'+esc(w.whCd)+'">'+esc(w.whNm)+'</option>'; }, g={}, ord=[];
  _cvWh.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
  e.innerHTML='<option value="">미지정</option>'+(_cvWh.some(function(w){ return w.siteNm; })
     ? ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+g[k].map(one).join('')+'</optgroup>'; }).join('') : _cvWh.map(one).join(''))+dlvOpts();
  poWhSet(cur, curNm); lineWhPaint();
}
function poWhSet(cd, nm){
  var e=document.getElementById('poWh'); if(!e) return; cd=cd||'';
  _poDlvWh=''; if(dlvPick(e, 'dlvTo')){ _poDlvWh=cd; poWhColor(); return; }   /* 기타입고처가 적힌 발주 (2026-12-29) */
  if(cd && !Array.prototype.some.call(e.options, function(o){ return o.value===cd; })){ var o=document.createElement('option'); o.value=cd; o.textContent=String(nm||cd).replace(/ \(사용 안 함\)$/,'')+' (사용 안 함)'; e.appendChild(o); }
  e.value=cd; poWhColor();
}
/* ★입고 창고 색 구분 (2026-12-17 사용자 그림 「표시 색깔구분」) — 정하지 않음 = 주황(아직 안 정함) · 본사 창고 = 파랑 · 그 밖(지사) = 초록. 고를 때(change)와 값이 들어올 때(poWhSet) 칠한다 */
function poWhColor(){
  var e=document.getElementById('poWh'); if(!e) return; var cd=e.value||'', w=null;
  if(cd) (_cvWh||[]).forEach(function(x){ if(x.whCd===cd) w=x; });
  var hq=!!(w && (w.hqYn==='Y' || w.siteNm==='본사')), c=isDlv(cd) ? ['#f3ecff','#6b3fa0','#c9b3ea'] : !cd ? ['#fff1dc','#b85c00','#f0b469'] : (hq ? ['#e3efff','#1b4f86','#8fb6e8'] : ['#e2f5ea','#17693c','#8fcfa8']);
  e.style.background=c[0]; e.style.color=c[1]; e.style.borderColor=c[2]; e.style.fontWeight='800';
  Array.prototype.forEach.call(e.querySelectorAll('option, optgroup'), function(o){ o.style.background='#fff'; o.style.color='#1f2a37'; o.style.fontWeight='400'; });
}
document.addEventListener('change', function(ev){ if(ev.target && ev.target.id==='poWh'){ document.getElementById('dlvTo').value=dlvOptTxt(ev.target); _poDlvWh=''; poWhColor(); } });
function cvWhCd(){ var e=document.getElementById('cvWh'); return e ? (isDlv(e.value) ? (cvWhOf(_cvDlvWh)?_cvDlvWh:dlvDefWh()) : (e.value||'')) : ''; }
function cvWhNmTxt(){ var e=document.getElementById('cvWh'); if(e && isDlv(e.value)) return (cvWhOf(cvWhCd())||{}).whNm||''; return (e && e.selectedIndex>=0) ? String(e.options[e.selectedIndex].text||'').replace(/ ★$/,'') : ''; }   /* ★(기본창고 표시)는 이름이 아니다 — 전표에 적히지 않게 뗀다 (2026-12-16) */
/* 창고 옆 한마디 (2026-12-16) — 발주서에 입고 창고를 정해 두었으면 같은지/다른지, 아니면 기본창고인지 */
function cvWhOf(cd){ return _cvWh.filter(function(w){ return w.whCd===cd; })[0] || null; }
function cvWhNote(){
  var el=document.getElementById('cvWhNote'), bx=document.getElementById('cvWhBox'); if(!el) return;
  var cd=cvWhCd(), w=cvWhOf(cd), po=(typeof _cur!=='undefined' && _cur && _cur.whCd) ? _cur.whCd : '', diff=!!(po && cd && po!==cd);
  if(isDlv((document.getElementById('cvWh')||{}).value)){ el.innerHTML='<span style="color:#6b3fa0;font-weight:700">재고는 '+esc((w||{}).whNm||'기본창고')+' 로 잡힙니다</span>'; var sd=document.getElementById('cvWh'); sd.style.borderColor='#c9b3ea'; sd.style.background='#f3ecff'; return; }
  el.innerHTML = diff ? '<b style="color:#c0392b">⚠ 발주서의 입고 창고('+esc((_cur.whNm||po))+')와 다릅니다</b>'
               : (po && cd===po) ? '<span style="color:#137a6c;font-weight:700">✔ 발주서에 정한 창고</span>'
               : (w && w.defaultYn==='Y') ? '<span style="color:#6b7a89">기본창고'+(w.siteNm?' · '+esc(w.siteNm):'')+'</span>'
               : (w && w.siteNm) ? '<span style="color:#6b7a89">'+esc(w.siteNm)+'</span>' : '';
  /* 노란 띠는 뺐다 — 매입등록과 같은 모양(옅은 파랑 칸) (2026-12-16 사용자 그림 「여기도 같은 스타일」). 발주서와 다르면 칸만 빨갛게 */
  var sl=document.getElementById('cvWh'); if(sl){ sl.style.borderColor = diff ? '#c0392b' : '#9fbfe2'; sl.style.background = diff ? '#fdecea' : '#e8f1fb'; }
}
function cvWhSet(cd, nm){
  var e=document.getElementById('cvWh'); if(!e) return;
  _cvDlvWh=''; if(dlvPick(e, 'cvDlv')){ _cvDlvWh=cd||''; return; }   /* 기타입고처 (2026-12-29) */
  var hit=_cvWh.filter(function(w){ return cd && w.whCd===cd; })[0] || _cvWh.filter(function(w){ return nm && w.whNm===nm; })[0]
        || _cvWh.filter(function(w){ return w.defaultYn==='Y'; })[0] || _cvWh[0];
  if(hit) e.value=hit.whCd;
}
cvWhLoad();                                                      // 매입 전환 창고 목록(2026-09-16 P3)
var KAKAO_KEY='${kakaoJsKey}', SHARE_BASE='${shareBase}';
var _vendors=[], _prods=[], _rows=[], _cur=null, _list=[], _prodRow=-1;
var _prodSel=[], _prodShown=[];   /* 상품팝업 ☑ 선택(_prods 첨자, 고른 차례) / 지금 목록에 보이는 첨자 */
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmt(v){ return Math.round(n(v)).toLocaleString(); }
function fmtQ(v){ v=Math.round(n(v)*100)/100; return v.toLocaleString(undefined,{maximumFractionDigits:2}); }
function today(){ var d=new Date(); return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
function d8(d){ d=''+(d||''); return /^\d{8}$/.test(d)?(d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8)):d; }
function toast(s, icon){ if(window._alertBox) return _alertBox(s,{icon:icon||'ℹ️'}); alert(s.replace(/<[^>]*>/g,'')); }
function confirmBox(msg, onOk){ if(window._confirmBox) return _confirmBox({msg:msg, icon:'❓', okText:'확인', okColor:'blue', onOk:onOk}); if(confirm(msg.replace(/<[^>]*>/g,''))) onOk(); }
function post(url, body, isJson){ return fetch(CTX+url,{ method:'POST', credentials:'same-origin', headers:{'Content-Type': isJson?'application/json; charset=UTF-8':'application/x-www-form-urlencoded; charset=UTF-8'}, body: isJson?JSON.stringify(body):body }); }

/* ── 마스터 ── */
function loadMasters(){
  post('/vendor/selectVendorMst.do','').then(function(r){return r.json();}).then(function(j){ _vendors=(j&&j.data)||[]; poPopRefreshed(); poVatPaint(); if(_rows&&_rows.length) render(); }).catch(function(){});
  post('/prod/prodList.do','findData=').then(function(r){return r.json();}).then(function(j){ _prods=((j&&j.data)||[]).filter(function(p){ return (''+(p.stopYn||'')).toUpperCase()!=='Y'; });
    _prodByCd={}; _prods.forEach(function(p){ if(p.prodCd!=null) _prodByCd[String(p.prodCd)]=p; });   // 코드 → 상품(적정재고 safeStock 을 여기서 읽는다)
    poPopRefreshed(); stkPaint(); }).catch(function(){});
  /* 서브코드(거래처 통보 코드) — 코드 칸 입력검색이 서브코드로 쳐도 주코드를 찾게 (2026-09-10, 매입등록과 같은 목록) */
  post('/prod/extItemList.do','').then(function(r){return r.json();}).then(function(j){ _extItems=(j&&j.data)||[]; poPopRefreshed(); }).catch(function(){});
  loadStockInfo();   // 현재고·최근 발주도 기준자료와 함께(창을 다시 볼 때도 새로 읽힌다)
}

/* ── 현재고 · 적정재고 · 최근 발주 (2026-09-16, 프로그램 목적 ①「재고 파악이 안 돼 중복 발주」) ──
   발주서를 만드는 순간 그 품목의 현재고·적정재고·직전 발주가 줄마다 보인다(종전엔 아무것도 없어 같은 것을 또 발주했다).
   · 현재고 = 재고 원장 합(/prod/stockQtyMap.do — 대시보드·품목별재고현황과 같은 SQL) · 적정 = 상품마스터 SAFE_STOCK(_prods 에 이미 온다)
   · 최근 발주 = 품목마다 가장 최근 발주서 한 줄(/mangr/poRecentByProd.do). 지금 열어 둔 발주서 자신은 뺀다.
   · DUP_DAYS(14)일 안 발주가 있고 아직 매입전환이 안 됐으면 ⚠ 빨강 + 담을 때 알림 한 번. ★막지는 않는다 — 의도한 재발주일 수 있다.
   · 칸은 render() 가 빈 채로 만들고 stkPaint() 가 채운다 — 자료가 나중에 와도 표를 다시 그리지 않아(입력 중인 칸이 안 튄다).
   ★미입고(발주 잔량)는 아직 개념이 없어 못 보여 준다 — TBL_PO_DTL 에 입고수량이 생기면 여기에 붙인다(분석 문서 P1-b). */
var _stock={}, _poRecent={}, _prodByCd={}, _dupQ=[], DUP_DAYS=14;
/* 본사재고 (2026-12-17 사용자 「현재고 뒤에 본사재고」) — /prod/whStockList.do(창고별 재고현황과 같은 자료)에서 본사 창고(HQ_YN — 없으면 기본창고) 것만 더한다. null = 아직 못 받음 */
var _hqStock=null, _hqNm='', _hqSafe=null;   /* _hqSafe = 품목 → 본사 적정재고(/prod/safeHqMap.do) — 칸 순서 = 현재고 · 적정 · 본사재고 · (본사)적정 (2026-12-17 「현재고 적정, 본사재고, 적정 으로」) */
function loadHqStock(){
  post('/prod/safeHqMap.do','').then(function(r){return r.json();}).then(function(j){ if(j && j.ok==='Y'){ _hqSafe=j.data||{}; stkPaint(); } }).catch(function(){});
  post('/prod/whStockList.do','findData=&asOfDt=').then(function(r){return r.json();}).then(function(j){ var wh=(j&&j.wh)||[], set={}, nm=[];
    wh.forEach(function(w){ if(w.hqYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm||w.whCd); } });
    if(!nm.length) wh.forEach(function(w){ if(w.defaultYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm||w.whCd); } });
    var m={}, by={}, ord={}; wh.forEach(function(w,i){ ord[w.whCd]=i; });
    ((j&&j.data)||[]).forEach(function(s){ if(s.prodCd==null) return; var k=String(s.prodCd), q=n(s.curQty);
      if(q){ (by[k]=by[k]||[]).push({cd:s.whCd, nm:s.whNm||s.whCd, q:q, hq:!!set[s.whCd]}); }   /* 창고별 수량 — 말풍선용 (2026-12-19) */
      if(!set[s.whCd]) return; m[k]=(m[k]||0)+q; });
    Object.keys(by).forEach(function(k){ by[k].sort(function(a,b){ return (ord[a.cd]==null?999:ord[a.cd])-(ord[b.cd]==null?999:ord[b.cd]); }); }); _whBy=by;
    _hqStock=m; _hqNm=nm.join(' · '); var th=document.getElementById('thHq'); if(th) th.title='본사 창고의 재고 합 — '+(_hqNm||'본사 창고 없음')+' (창고별 재고현황의 본사 재고와 같은 숫자)'; stkPaint(); }).catch(function(){});
}
var _whBy=null;   // 품목별 창고별 재고 {prodCd:[{nm,q,hq}]} — 현재고·본사재고 말풍선 (2026-12-19)
function whTip(cd, hqOnly){ if(!_whBy) return ''; var L=(_whBy[String(cd)]||[]).filter(function(x){ return !hqOnly || x.hq; }); if(!L.length) return '\n창고별 : 재고 있는 창고 없음'; return '\n창고별'+L.map(function(x){ return '\n · '+x.nm+' : '+fmtQ(x.q); }).join(''); }
var _poRemain={};   // 품목별 미입고(다른 발주서 잔량 합) — {prodCd:{remainQty,lineCnt,oldestDt}} (2026-09-16 P1-b)
function loadStockInfo(){
  loadHqStock();
  post('/prod/stockQtyMap.do','').then(function(r){return r.json();}).then(function(j){ var m={}; ((j&&j.data)||[]).forEach(function(s){ if(s.prodCd!=null) m[String(s.prodCd)]=n(s.curQty); }); _stock=m; stkPaint(); }).catch(function(){});
  post('/mangr/poRecentByProd.do','').then(function(r){return r.json();}).then(function(j){ var m={}; ((j&&j.data)||[]).forEach(function(x){ if(x.prodCd!=null) m[String(x.prodCd)]=x; }); _poRecent=m; stkPaint(); }).catch(function(){});
  post('/mangr/poRemainByProd.do','').then(function(r){return r.json();}).then(function(j){ var m={}; ((j&&j.data)||[]).forEach(function(x){ if(x.prodCd!=null) m[String(x.prodCd)]=x; }); _poRemain=m; stkPaint(); }).catch(function(){});
  shLoad();   // 추천 발주(적정재고 미달) — 단추 배지에 품목 수 (2026-09-16)
  rqBadge();  // 발주목록 리스트(미등록 건수) — 2026-10-02
  /* 거래처별 매입가 (P2-b 2026-09-16) — 최근 6개월, 품목마다 최근가 싼 차례. 상품 팝업 「최저 거래처」 칸 + 명세 단가 칸 툴팁·노란 바탕 */
  post('/mangr/vendorPriceCmpList.do','months=6').then(function(r){return r.json();}).then(function(j){ var m={};
    ((j&&j.data)||[]).forEach(function(x){ var k=String(x.prodCd||''); if(!k) return; (m[k]||(m[k]=[])).push({ vendorCd:String(x.vendorCd||''), vendorNm:x.vendorNm||'', lastPrice:n(x.lastPrice), lastDt:x.lastDt||'', cnt:n(x.cnt) }); });
    Object.keys(m).forEach(function(k){ m[k].sort(function(a,b){ return a.lastPrice-b.lastPrice || b.cnt-a.cnt; }); });
    _vpc=m; stkPaint(); }).catch(function(){});
}
var _vpc={};   // prodCd → [{vendorCd,vendorNm,lastPrice,lastDt,cnt}] 최근가 싼 차례

/* ── 추천 발주 (2026-09-16 P1-c 후반, 프로그램 목적 ①의 반대쪽 「떨어졌는데 발주를 안 하는」) ───────────
     서버(/prod/safeStockShort.do)가 **상품마스터 기준**으로 미달 품목을 준다 — 원장에 기록이 없는 품목도 나온다
     (품목별재고현황은 원장 GROUP BY 라 그런 품목이 아예 안 보인다. 그래서 담는 자리는 여기다).
     가용 = 현재고 + 입고예정, 부족 = 적정 − 가용, 추천 = 부족을 입수 배수로 올림.
     ★목록은 이 발주서에 고른 거래처 것 먼저 — 발주서 한 장이 거래처 한 곳이라 전체를 섞으면 「이건 다른 데서 사는 건데」가 된다. */
var _short=[], _shSel=[], _shShown=[];
function shLoad(){
  post('/prod/safeStockShort.do','').then(function(r){return r.json();}).then(function(j){ _short=(j&&j.data)||[]; shBadge(); })
    .catch(function(){ _short=[]; shBadge(); });
}
function shBadge(){
  var b=document.getElementById('btnShort'); if(!b) return;
  var k=_short.length;
  b.innerHTML = k ? ('⚠ 추천 발주 <b>'+k+'</b>') : '⚠ 추천 발주';
  b.style.color = k ? '#c0392b' : '';
  b.style.borderColor = k ? '#f0b4b0' : '';
  b.title = k ? ('적정재고에 못 미치는 품목 '+k+'개 — 눌러서 담습니다(수량은 담은 뒤 고칠 수 있습니다).')
              : '적정재고에 못 미치는 품목이 없습니다. (적정재고는 상품코드관리에서 넣습니다)';
}
function shRecoQty(o){ var pk=n(o.packQty)||1, sh=Math.max(0, Math.round(n(o.shortQty))); if(pk<=1) return sh; return Math.ceil(sh/pk)*pk; }
/* ★주코드·서브코드 (2026-10-02 사용자 「추천발주도 주코드 서브코드로」) — 추천 발주·발주목록 리스트의 품목이 서브코드(상품코드로도 등록된 매칭코드)이면
     상품 선택 창과 같이 위 = [주] 주코드 · 아래 = [서브] 그 코드로 보여 주고(subCdHtml), 담을 때는 주코드 상품으로 바꿔 담는다(subMainMap — 상품 선택 창과 같은 지도).
     「담김」 판정도 그 주코드가 이미 발주서에 있으면 담긴 것으로 본다 — 안 그러면 같은 주코드가 두 줄 들어간다. */
/* 주코드 → 그 서브코드(매칭코드·추가코드) 목록. 같은 코드는 한 번만. 매칭 목록을 새로 읽으면(배열이 바뀌면) 다시 만든다
     (2026-10-02 사용자 「여기도 서브·주코드 보여주게」 — 발주목록 리스트는 주코드로 쌓이므로 그 주코드에 딸린 서브코드를 아래에 적는다) */
var _mainSubs=null, _mainSubsSrc=null;
function mainSubs(cd){
  if(!_mainSubs || _mainSubsSrc!==_extItems){ var m={}, seen={};
    (_extItems||[]).forEach(function(e){ if(!e || !e.prodCd || !e.extItemCd) return; var sc=String(e.extItemCd), mc=String(e.prodCd);
      if(sc===mc || seen[mc+'|'+sc]) return; seen[mc+'|'+sc]=1; (m[mc]||(m[mc]=[])).push({ cd:sc, nm:(e.extItemNm||''), ven:(e.vendorNm||'') }); });
    _mainSubs=m; _mainSubsSrc=_extItems; }
  return _mainSubs[String(cd)] || [];
}
function subCdHtml(cd, subCd){
  /* 주코드 줄(발주목록 리스트 · 추천 발주) — 위 = [주] 주코드 · 아래 = [서브] 그 주코드에 딸린 서브코드 전부.
     subCd = 서버가 알려 준 «적정재고가 들어 있던 서브코드»(추천 발주) — 매칭 목록에 없더라도 맨 앞에 적는다. 서브코드가 하나도 없으면 종전대로 코드만. */
  var subs=mainSubs(cd).slice();
  if(subCd && !subs.some(function(x){ return x.cd===String(subCd); })) subs.unshift({ cd:String(subCd), nm:'', ven:'' });
  if(subs.length){ return { cd:'<div><span style="display:inline-block;padding:0 5px;border-radius:8px;background:#e3f2ee;color:#0f6b5e;font-size:11px;font-weight:700">주</span> '
              +'<span style="font-size:11.5px;color:#1f7a4d;font-weight:700" title="담으면 이 주코드로 들어갑니다">'+esc(cd)+'</span></div>'
              +subs.map(function(x){ var own=(subCd && x.cd===String(subCd));
                  return '<div style="margin-top:2px;white-space:nowrap" title="'+esc((x.nm||'서브코드')+(x.ven?' ('+x.ven+')':'')+(own?' — 적정재고가 이 서브코드 쪽 상품에 들어 있습니다(재고는 주코드로 계산)':''))+'">'
                    +'<span style="display:inline-block;padding:0 5px;border-radius:8px;background:#fdecea;color:#c0392b;font-size:11px;font-weight:700">서브</span> '+esc(x.cd)+'</div>'; }).join(''), nm:'' }; }
  var mi=subMainMap()[String(cd)]; if(mi==null) return null; var mp=_prods[mi]||{};
  return { cd:'<div><span style="display:inline-block;padding:0 5px;border-radius:8px;background:#e3f2ee;color:#0f6b5e;font-size:11px;font-weight:700">주</span> '
              +'<span style="font-size:11.5px;color:#1f7a4d;font-weight:700" title="담으면 이 주코드로 들어갑니다">'+esc(mp.prodCd)+'</span></div>'
              +'<div style="margin-top:2px"><span style="display:inline-block;padding:0 5px;border-radius:8px;background:#fdecea;color:#c0392b;font-size:11px;font-weight:700">서브</span> '+esc(cd)+'</div>',
           nm:(mp.prodNm?'<div style="font-size:11.5px;color:#8a97a3;margin-bottom:2px">마스터 : '+esc(mp.prodNm)+'</div>':'') }; }
function shHasRow(cd){ var mi=subMainMap()[String(cd)], mc=(mi!=null && _prods[mi])?String(_prods[mi].prodCd):null;
  return _rows.some(function(o){ return o.prodCd && (String(o.prodCd)===String(cd) || (mc && String(o.prodCd)===mc)); }); }
function shOpen(){
  if(!_short.length){ toast('적정재고에 못 미치는 품목이 없습니다.<br><span style="font-size:12.5px;color:#3d4d5c">적정재고는 <b>기준정보관리 ▸ 상품코드관리</b> 에서 품목마다 넣습니다. 넣어 두면 「현재고 + 입고예정」이 그 아래로 내려갈 때 여기에 모입니다.</span>','ℹ️'); return; }
  _shSel=[]; document.getElementById('shPop').classList.add('on'); document.getElementById('shQ').value=''; shRender();
  setTimeout(function(){ var q=document.getElementById('shQ'); if(q) q.focus(); },30);
}
function shClose(){ document.getElementById('shPop').classList.remove('on'); }
function shVenCd(){ return (document.getElementById('venNm').dataset.cd||''); }
function shList(){
  var q=(document.getElementById('shQ').value||'').trim().toLowerCase();
  var all=(document.getElementById('shAllVen')||{}).checked, ven=shVenCd();
  return _short.filter(function(o){
    if(!all && ven && String(o.vendorCd||'')!==String(ven)) return false;
    if(q){ var hay=(o.prodCd+' '+(o.subCd||'')+' '+(o.prodNm||'')+' '+(o.spec||'')+' '+mainSubs(o.prodCd).map(function(x){ return x.cd; }).join(' ')).toLowerCase(); if(hay.indexOf(q)<0) return false; }   /* 서브코드로도 찾는다 */
    return true; });
}
function shRender(){
  var l=shList(), h='', ven=shVenCd(), all=(document.getElementById('shAllVen')||{}).checked;
  _shShown=[];
  l.forEach(function(o){
    var i=_short.indexOf(o); _shShown.push(i);
    var on=_shSel.indexOf(i)>=0, has=shHasRow(o.prodCd), reco=shRecoQty(o);
    h+='<tr class="pick'+(on?' sel':'')+'"'+(has?' style="opacity:.55"':' onclick="shToggle('+i+',event)"')+'>'
      +'<td class="ck" onclick="event.stopPropagation()">'+(has?'<span class="dim" title="이미 이 발주서에 담겨 있습니다">담김</span>':'<input type="checkbox"'+(on?' checked':'')+' onclick="shToggle('+i+',event)">')+'</td>'
      +(function(){ var sc=subCdHtml(o.prodCd, o.subCd); return '<td>'+(sc?sc.cd:esc(o.prodCd))+'</td><td class="l">'+(sc?sc.nm:'')+esc(o.prodNm)+'</td>'; })()+'<td class="l">'+esc(o.spec)+'</td>'   /* 주코드·서브코드 표시 (2026-10-02) */
      +'<td class="r">'+fmtQ(o.curQty)+'</td>'
      +'<td class="r" style="color:#b06a00">'+(n(o.poRemainQty)>0?fmtQ(o.poRemainQty):'')+'</td>'
      +'<td class="r">'+fmtQ(o.safeStock)+'</td>'
      +'<td class="r low">'+fmtQ(o.shortQty)+'</td>'
      +'<td class="r"><b>'+fmtQ(reco)+'</b>'+((n(o.packQty)||1)>1?'<span class="dim" style="font-size:11px"> ('+fmtQ(n(o.packQty))+'입)</span>':'')+'</td>'
      +'<td class="l" style="font-size:12px">'+(o.vendorNm?esc(o.vendorNm):'<span class="dim">—</span>')+(!all&&!ven&&o.vendorNm?'':'')+'</td>'
      +vpcCell(String(o.prodCd), n(o.inPrice))
      +'<td class="r">'+fmt(o.inPrice)+'</td></tr>';
  });
  document.getElementById('shBody').innerHTML = h || '<tr><td colspan="12" class="empty" style="padding:22px;text-align:center;color:#8a98a8">'
    + (ven && !all ? '이 거래처에서 사던 미달 품목이 없습니다 — 위 <b>[전체 품목]</b> 을 켜면 다른 거래처 것도 보입니다.' : '조건에 맞는 품목이 없습니다.') + '</td></tr>';
  document.getElementById('shSub').textContent = '적정재고에 못 미치는 품목 ' + _short.length + '개' + ((ven && !all) ? ' · 이 거래처 ' + l.length + '개' : '');
  shSelUpd();
}
function shToggle(i, ev){ if(ev&&ev.stopPropagation) ev.stopPropagation();
  var o=_short[i]; if(!o || shHasRow(o.prodCd)) return;
  var k=_shSel.indexOf(i); if(k<0) _shSel.push(i); else _shSel.splice(k,1); shRender(); }
function shAllToggle(on){ _shShown.forEach(function(i){ var o=_short[i]; if(!o||shHasRow(o.prodCd)) return;
  var k=_shSel.indexOf(i); if(on&&k<0) _shSel.push(i); else if(!on&&k>=0) _shSel.splice(k,1); }); shRender(); }
function shClear(){ _shSel=[]; shRender(); }
function shSelUpd(){ var c=_shSel.length;
  document.getElementById('shAdd').disabled = !c; document.getElementById('shClr').disabled = !c;
  document.getElementById('shAdd').textContent = '선택한 '+c+'개 담기';
  document.getElementById('shInfo').innerHTML = c ? ('고른 '+c+'개를 담으면 <b>추천 수량</b>이 채워집니다 — 담은 뒤 고칠 수 있습니다.')
    : '왼쪽 <b>☑</b> 로 고른 뒤 [담기]. 추천 수량 = 부족을 <b>입수 배수</b>로 올린 값입니다.'; }
/* 담기 — 상품 팝업과 같은 길(prodFill)로 줄을 만들고 추천 수량을 채운다.
   입수 배수면 BOX 로, 아니면 EA 로 넣는다(발주서 수량 칸이 BOX·EA 둘이라). */
function shAddSel(){
  if(!_shSel.length) return;
  var base=_prodRow; if(!_rows[base] || _rows[base].prodCd){ ensureTail(); base=_rows.length-1; }
  var at=base, cnt=0, conv=0;
  _shSel.forEach(function(i){ var o=_short[i]; if(!o || shHasRow(o.prodCd)) return;
    var row; if(!cnt){ row=_rows[base]; } else { row=emptyRow(); _rows.splice(++at,0,row); }
    var smi=subMainMap()[String(o.prodCd)];
    if(smi!=null && _prods[smi]){ prodFill(row, _prods[smi]); conv++; }      /* 서브코드 → 주코드 상품으로 담는다 (2026-10-02) */
    else prodFill(row, { prodSeq:o.prodSeq, prodCd:o.prodCd, prodNm:o.prodNm, spec:o.spec, packQty:o.packQty, inPrice:o.inPrice, taxGb:o.taxGb });
    var pk=n(row.packQty)||1, reco=shRecoQty(o);   /* 입수는 담긴 줄(주코드) 것으로 */
    if(pk>1 && reco%pk===0){ row.boxQty=reco/pk; row.eaQty=0; } else { row.boxQty=0; row.eaQty=reco; }
    calcRow(row); cnt++; });
  _shSel=[]; shClose(); render(); prodFocusRow(base);
  if(window._toast) _toast(cnt+'개 품목을 담았습니다'+(conv?' (서브코드 '+conv+'개는 주코드로 바꿔 담음)':'')+' — 추천 수량이 채워져 있습니다. 필요하면 고치세요.','ok');
}
/* ── 📋 발주목록 리스트 (2026-10-02 사용자 「대시보드에서 실행하면 발주서등록을 위해 데이터 발생 · 발주서등록에서 조회해서 선택 등록 ·
     조회조건 미등록/등록 구분 · 버튼 제목은 발주목록 리스트 · 거래처 선택 못하면 등록 못하게」) ───────────
   납기현황표(대시보드)의 [📋 발주목록 실행]이 TBL_PO_REQ 에 쌓아 둔 «적정재고 미달 품목»을 읽어 골라 담는다(/mangr/poReqList.do).
     · 구분 : 미등록(아직 발주서에 안 담음 — 기본) · 등록(발주서에 담아 저장함 — 어느 발주서인지 보인다) · 전체.
     · 담기는 추천 발주와 같은 길(prodFill) — 발주수량이 채워지고 담은 뒤 고칠 수 있다.
     · ★거래처를 고르지 않으면 못 담는다 — 발주서 한 장 = 거래처 한 곳이다.
     · 발주서를 [저장]하면 그때 담았던 줄이 「등록」으로 바뀐다(_reqPend → /mangr/poReqMark.do). 저장 전에 줄을 지웠으면 그 줄은 미등록 그대로.
       발주서를 지우면 서버가 그 발주서로 등록됐던 줄을 다시 미등록으로 돌린다.
     · 추천 발주(⚠)와의 차이 : 추천 발주는 «지금» 계산한 미달 전부, 발주목록은 대시보드에서 «실행해 둔 것»만(미등록·등록 이력이 남는다). */
var _req=[], _rqSel=[], _rqShown=[], _reqPend=[], _rqErr='';
function rqBadge(){
  post('/mangr/poReqList.do','regYn=N').then(function(r){return r.json();}).then(function(j){
      var b=document.getElementById('btnReq'); if(!b) return; var k=((j&&j.data)||[]).length;
      b.innerHTML = k ? ('📋 발주목록 리스트 <b>'+k+'</b>') : '📋 발주목록 리스트';
      b.style.color = k ? '#1d4ed8' : ''; b.style.borderColor = k ? '#b9c8ee' : '';
      b.title = k ? ('아직 발주서에 안 담은 발주목록 '+k+'건 — 눌러서 골라 담습니다.') : '대시보드(납기현황표)의 [📋 발주목록 실행]으로 만든 발주목록을 봅니다. 지금 미등록은 없습니다.';
    }).catch(function(){});
}
function rqLoad(){
  var gb=(document.getElementById('rqGb')||{}).value; if(gb==null) gb='N';
  document.getElementById('rqBody').innerHTML='<tr><td colspan="14" class="empty" style="padding:22px;text-align:center;color:#8a98a8">불러오는 중…</td></tr>';
  post('/mangr/poReqList.do','regYn='+encodeURIComponent(gb)).then(function(r){return r.json();})
    .then(function(j){ _req=(j&&j.data)||[]; _rqErr=(j&&j.error)||''; _rqSel=[]; rqRender(); })
    .catch(function(){ _req=[]; _rqErr='발주목록을 불러오지 못했습니다.'; _rqSel=[]; rqRender(); });
}
function rqOpen(){ document.getElementById('rqPop').classList.add('on'); document.getElementById('rqQ').value=''; document.getElementById('rqGb').value='N'; rqLoad(); }
function rqClose(){ document.getElementById('rqPop').classList.remove('on'); }
function rqList(){
  var q=(document.getElementById('rqQ').value||'').trim().toLowerCase();
  return _req.filter(function(o){ if(!q) return true;
    return (o.prodCd+' '+(o.prodNm||'')+' '+(o.spec||'')+' '+(o.vendorNm||'')+' '+mainSubs(o.prodCd).map(function(x){ return x.cd; }).join(' ')).toLowerCase().indexOf(q)>=0; });   /* 서브코드로도 찾는다 */
}
function rqCan(o){ return o && o.regYn==='N' && !shHasRow(o.prodCd); }
function rqRender(){
  var l=rqList(), h='', ven=shVenCd(); _rqShown=[];
  l.forEach(function(o){
    var i=_req.indexOf(o); _rqShown.push(i);
    var on=_rqSel.indexOf(i)>=0, reg=(o.regYn==='Y'), has=shHasRow(o.prodCd), can=rqCan(o);
    var other=(ven && o.vendorCd && String(o.vendorCd)!==String(ven));
    h+='<tr class="pick'+(on?' sel':'')+'"'+(can?' onclick="rqToggle('+i+',event)"':' style="opacity:.6"')+'>'
      +'<td class="ck" onclick="event.stopPropagation()">'+(reg?'':(has?'<span class="dim" title="이미 이 발주서에 담겨 있습니다">담김</span>':'<input type="checkbox"'+(on?' checked':'')+' onclick="rqToggle('+i+',event)">'))+'</td>'
      +'<td>'+(reg?'<span style="color:#137a6c;font-weight:700">등록</span>':'<span style="color:#c0392b;font-weight:700">미등록</span>')+'</td>'
      +'<td>'+esc(d8(o.reqDt))+'</td>'
      +(function(){ var sc=subCdHtml(o.prodCd, o.subCd); return '<td>'+(sc?sc.cd:esc(o.prodCd))+'</td><td class="l">'+(sc?sc.nm:'')+esc(o.prodNm)+'</td>'; })()+'<td class="l">'+esc(o.spec)+'</td>'   /* 주코드·서브코드 표시 (2026-10-02) */
      +'<td class="r">'+fmtQ(o.curQty)+'</td>'
      +'<td class="r" style="color:#b06a00">'+(n(o.poRemainQty)>0?fmtQ(o.poRemainQty):'')+'</td>'
      +'<td class="r">'+fmtQ(o.safeStock)+'</td>'
      +'<td class="r low">'+fmtQ(o.shortQty)+'</td>'
      +'<td class="r"><b>'+fmtQ(o.reqQty)+'</b>'+((n(o.packQty)||1)>1?'<span class="dim" style="font-size:11px"> ('+fmtQ(n(o.packQty))+'입)</span>':'')+'</td>'
      +'<td class="l" style="font-size:12px'+(other?';color:#b06a00':'')+'"'+(other?' title="이 발주서에 고른 거래처와 다른 매입처입니다"':'')+'>'+(o.vendorNm?esc(o.vendorNm):'<span class="dim">— (매입처 없음)</span>')+'</td>'
      +'<td class="r">'+fmt(o.inPrice)+'</td>'
      +'<td class="l" style="font-size:12px">'+(reg?(o.poNo?esc(d8(o.poDt))+' - '+esc(o.poNo)+' '+esc(o.poVendorNm):'<span class="dim">(발주서 삭제됨)</span>'):'')+'</td></tr>';
  });
  document.getElementById('rqBody').innerHTML = h || '<tr><td colspan="14" class="empty" style="padding:22px;text-align:center;color:#8a98a8">'
    + (_rqErr ? '<span style="color:#c0392b;font-weight:700">'+esc(_rqErr)+'</span>'
              : '발주목록이 없습니다 — 납기현황표(대시보드)의 <b>[📋 발주목록 실행]</b>으로 만듭니다.') + '</td></tr>';
  document.getElementById('rqSub').textContent = _req.length+'건'+(l.length!==_req.length?' · 검색 '+l.length+'건':'');
  rqSelUpd();
}
function rqToggle(i, ev){ if(ev&&ev.stopPropagation) ev.stopPropagation();
  if(!rqCan(_req[i])) return; var k=_rqSel.indexOf(i); if(k<0) _rqSel.push(i); else _rqSel.splice(k,1); rqRender(); }
function rqAllToggle(on){ _rqShown.forEach(function(i){ if(!rqCan(_req[i])) return;
  var k=_rqSel.indexOf(i); if(on&&k<0) _rqSel.push(i); else if(!on&&k>=0) _rqSel.splice(k,1); }); rqRender(); }
function rqClear(){ _rqSel=[]; rqRender(); }
function rqSelUpd(){ var c=_rqSel.length, ven=shVenCd();
  document.getElementById('rqAdd').disabled=!c; document.getElementById('rqClr').disabled=!c; document.getElementById('rqDel').disabled=!c;
  document.getElementById('rqAdd').textContent='선택한 '+c+'개 담기';
  var a=document.getElementById('rqAll'); if(a) a.checked=false;
  document.getElementById('rqInfo').innerHTML = !ven ? '<span style="color:#c0392b;font-weight:700">⚠ 발주서의 거래처를 먼저 고르세요 — 거래처가 없으면 담을 수 없습니다.</span>'
    : (c ? ('고른 '+c+'개를 담으면 <b>발주수량</b>이 채워집니다 — 담은 뒤 고칠 수 있고, 발주서를 [저장]하면 「등록」으로 바뀝니다.')
         : '<b>미등록</b> 줄을 ☑ 로 고른 뒤 [담기]. 발주서를 [저장]하면 「등록」으로 바뀝니다.'); }
/* 담기 — ★거래처를 고르지 않았으면 못 담는다(사용자 「거래처 선택 못하면 등록 못하게」) */
function rqAddSel(){
  if(!_rqSel.length) return;
  if(!shVenCd()){ toast('발주서의 <b>거래처</b>를 먼저 고르세요.<br><span style="font-size:12.5px;color:#3d4d5c">발주서 한 장은 거래처 한 곳에 보내는 것이라, 거래처를 고른 뒤에 담을 수 있습니다.</span>','⚠️'); return; }
  var base=_prodRow; if(!_rows[base] || _rows[base].prodCd){ ensureTail(); base=_rows.length-1; }
  var at=base, cnt=0, conv=0;
  _rqSel.forEach(function(i){ var o=_req[i]; if(!rqCan(o)) return;
    var row; if(!cnt){ row=_rows[base]; } else { row=emptyRow(); _rows.splice(++at,0,row); }
    var smi=subMainMap()[String(o.prodCd)];
    if(smi!=null && _prods[smi]){ prodFill(row, _prods[smi]); conv++; }      /* 서브코드 → 주코드 상품으로 담는다 (2026-10-02) */
    else prodFill(row, { prodSeq:o.prodSeq, prodCd:o.prodCd, prodNm:o.prodNm, spec:o.spec, packQty:o.packQty, inPrice:o.inPrice, taxGb:o.taxGb });
    var pk=n(row.packQty)||1, q=n(o.reqQty);   /* 입수는 담긴 줄(주코드) 것으로 */
    if(pk>1 && q%pk===0){ row.boxQty=q/pk; row.eaQty=0; } else { row.boxQty=0; row.eaQty=q; }
    calcRow(row); cnt++;
    _reqPend.push({ reqSeq:o.reqSeq, prodCd:String(row.prodCd) }); });   /* 담긴 코드(주코드)로 기억한다 — 저장 뒤 「등록」 표시가 이 코드로 짝을 찾는다 */
  _rqSel=[]; rqClose(); render(); prodFocusRow(base);
  if(window._toast) _toast(cnt+'개 품목을 담았습니다'+(conv?' (서브코드 '+conv+'개는 주코드로 바꿔 담음)':'')+' — 발주서를 [저장]하면 발주목록에서 「등록」으로 바뀝니다.','ok');
}
/* 미등록 줄 지우기 — 발주하지 않기로 한 것 정리(등록된 줄은 못 지운다 — 서버도 막는다) */
function rqDelSel(){
  var seqs=_rqSel.map(function(i){ return _req[i] && _req[i].regYn==='N' ? _req[i].reqSeq : null; }).filter(function(x){ return x!=null; });
  if(!seqs.length) return;
  confirmBox('고른 발주목록 <b>'+seqs.length+'</b>건을 지울까요?<br><span style="font-size:12.5px;color:#3d4d5c">미등록 줄만 지워집니다. 다시 필요하면 대시보드에서 [📋 발주목록 실행]을 누르면 만들어집니다.</span>', function(){
    post('/mangr/poReqDelete.do',{ reqSeqs:seqs },true).then(function(r){return r.json();}).then(function(j){
        if(j&&j.error){ toast(esc(j.error),'⚠️'); return; }
        if(window._toast) _toast('발주목록 '+((j&&j.cnt)||0)+'건을 지웠습니다.','ok'); rqLoad(); rqBadge(); })
      .catch(function(e){ toast('지우지 못했습니다: '+esc(e.message),'⚠️'); }); });
}
/* 발주서 저장 뒤 — 이번에 발주목록에서 담은 줄(아직 발주서에 남아 있는 것만)을 「등록」으로 */
function rqMarkSaved(poSeq, items){
  var seqs=_reqPend.filter(function(p){ return (items||[]).some(function(o){ return String(o.prodCd)===p.prodCd; }); }).map(function(p){ return p.reqSeq; });
  _reqPend=[];
  if(!seqs.length || !(+poSeq>0)){ rqBadge(); return; }
  post('/mangr/poReqMark.do',{ poSeq:+poSeq, reqSeqs:seqs },true).then(function(r){return r.json();}).then(function(){ rqBadge(); }).catch(function(){ rqBadge(); });
}
/* 상품 팝업 「최저 거래처」 칸 — 마스터 매입가(inPrice)보다 싸면 빨강 */
function vpcCell(cd, inPrice){ var l=_vpc[cd]||[]; if(!l.length) return '<td><span class="dim">—</span></td>';
  var b=l[0], cheaper=(inPrice>0 && b.lastPrice<inPrice);
  var tip=l.slice(0,6).map(function(v){ return v.vendorNm+' '+fmtQ(v.lastPrice)+'('+d8(v.lastDt).slice(5)+')'; }).join(' · ')+(l.length>6?' 외 '+(l.length-6):'');
  return '<td class="l'+(cheaper?' low':'')+'" style="font-size:12px;white-space:nowrap" title="'+esc(tip)+(cheaper?'\n마스터 매입가보다 '+fmtQ(inPrice-b.lastPrice)+' 쌉니다':'')+'">'+esc(b.vendorNm)+' <b>'+fmtQ(b.lastPrice)+'</b>'+(l.length>1?' <span class="dim">외 '+(l.length-1)+'</span>':'')+'</td>'; }
function daysAgo(s){ s=''+(s||''); if(!/^\d{8}$/.test(s)) return null; var a=new Date(+s.slice(0,4), +s.slice(4,6)-1, +s.slice(6,8)), b=new Date(); b.setHours(0,0,0,0); return Math.round((b-a)/86400000); }
function stkInfo(cd){ var p=_prodByCd[cd]||{}, cur=_stock[cd], safe=n(p.safeStock);
  return { cur:(cur==null?null:cur), safe:safe, low:(cur!=null && (cur<=0 || (safe>0 && cur<safe))) }; }
function rcntInfo(cd){ var r=_poRecent[cd]; if(!r) return null; if(_cur && _cur.poSeq!=null && String(r.poSeq)===String(_cur.poSeq)) return null;
  /* 경고 기준 = 잔량이 남았고 마감 안 됨 (2026-09-16 P1-b — 종전엔 「매입전환 됐나」로만 봤다). 잔량 정보가 없는 옛 서버면 종전 기준 */
  var d=daysAgo(r.poDt), open=(r.remainQty!=null) ? (n(r.remainQty)>0 && r.closeYn!=='Y') : !r.purchSeq;
  return { r:r, days:d, open:open, warn:(d!=null && d<=DUP_DAYS && open) }; }
function whenTxt(d, dt){ return d==null ? d8(dt) : (d===0 ? '오늘' : d+'일 전'); }
function stkPaint(){
  var tb=document.getElementById('gbody'); if(!tb) return;
  _rows.forEach(function(o,i){ var tr=tb.rows[i]; if(!tr) return;
    var a=tr.querySelector('td.stk'), b=tr.querySelector('td.safe'), c=tr.querySelector('td.rcnt'), pd=tr.querySelector('td.pend'), rv=tr.querySelector('td.rcv');
    if(!a||!b||!c||!pd||!rv) return;
    if(!o.prodCd){ [a,b,c,pd,rv].forEach(function(x){ x.innerHTML=''; x.title=''; }); ['td.hqs','td.hqsafe'].forEach(function(q){ var h0=tr.querySelector(q); if(h0){ h0.innerHTML=''; h0.title=''; } }); a.className='ro c stk'; c.className='l rcnt'; pd.className='ro c pend'; return; }
    var s=stkInfo(o.prodCd);
    a.innerHTML = (s.cur==null) ? '<span class="dim">—</span>' : fmtQ(s.cur);
    a.className = 'ro c stk'+(s.low?' low':'');
    a.title = (s.cur==null) ? '재고 원장에 기록이 없는 품목' : ('현재고 '+fmtQ(s.cur)+(s.safe?' · 적정 '+fmtQ(s.safe):'')+(s.low?' — 적정재고 미달':'')+whTip(o.prodCd,false));
    var hq=tr.querySelector('td.hqs'); if(hq){ var hv=(_hqStock && _hqStock[String(o.prodCd)]!=null) ? _hqStock[String(o.prodCd)] : null;   /* 본사재고 — 원장에 본사 창고 줄이 없으면 0(자료는 받았을 때) */
      if(_hqStock && hv==null && s.cur!=null) hv=0;
      hq.innerHTML=(hv==null) ? '<span class="dim">—</span>' : fmtQ(hv); hq.style.color=(hv!=null && hv<0)?'#c0392b':''; hq.title=(hv==null)?'':('본사재고 '+fmtQ(hv)+(_hqNm?' ('+_hqNm+')':'')+(s.cur!=null?' · 전체 '+fmtQ(s.cur):'')+whTip(o.prodCd,true));
      var hs=tr.querySelector('td.hqsafe'); if(hs){ var sv=_hqSafe ? n(_hqSafe[String(o.prodCd)]) : 0, lowH=(sv>0 && hv!=null && hv<sv);
        hs.innerHTML = sv>0 ? fmtQ(sv) : '<span class="dim">—</span>'; hs.title = sv>0 ? ('본사 적정 '+fmtQ(sv)+(hv!=null?' · 본사재고 '+fmtQ(hv):'')+(lowH?' — 본사 적정 미달':'')) : '';
        if(lowH){ hq.style.color='#c0392b'; hq.style.fontWeight='800'; } else hq.style.fontWeight=''; } }
    b.innerHTML = s.safe ? fmtQ(s.safe) : '<span class="dim">—</span>';
    var k=rcntInfo(o.prodCd);
    var phBtn='<span style="cursor:pointer;margin-left:4px" title="이 품목의 발주이력 전부 보기" onclick="event.stopPropagation(); phOpen(\''+esc(o.prodCd)+'\')">🔎</span>';   /* 품목 발주이력 (2026-11-05) */
    if(!k){ c.innerHTML='<span class="dim">없음</span>'+phBtn; c.className='l rcnt'; c.title='이 품목의 다른 발주서가 없습니다'; }
    else { var r=k.r, hasRem=(r.remainQty!=null);
      var tail = hasRem ? (k.open ? ' · <b>잔 '+fmtQ(r.remainQty)+'</b>' : (r.closeYn==='Y' ? ' <span class="dim">(마감)</span>' : ' <span class="dim">(입고됨)</span>'))
                        : (r.purchSeq ? ' <span class="dim">(매입됨)</span>' : '');
      c.innerHTML=(k.warn?'⚠ ':'')+esc(whenTxt(k.days,r.poDt))+' · '+fmtQ(r.qty)+' · '+esc(r.vendorNm||'')+tail+phBtn;
      c.className='l rcnt'+(k.warn?' warn':'');
      c.title='최근 발주서 '+d8(r.poDt)+' - '+(r.poNo||'')+' · '+(r.vendorNm||'')+' · 수량 '+fmtQ(r.qty)
        +(hasRem ? ' · 잔량 '+fmtQ(r.remainQty)+(r.closeYn==='Y'?'(마감)':'') : (r.purchSeq?' · 매입전환 됨':' · 아직 매입전환 안 됨'))
        +(n(r.cnt30)>1?' · 최근 30일 발주 '+r.cnt30+'줄':'')+(k.warn?'\n'+DUP_DAYS+'일 안에 발주했고 아직 안 들어온 품목입니다 — 중복 발주가 아닌지 확인하세요':''); }
    /* 미입고 = 이 품목의 다른 발주서 잔량 합 (이 발주서 자신의 줄은 뺀다 — 자기 잔량은 「입고」 칸에 있다) */
    var pr=_poRemain[o.prodCd], pq=pr?n(pr.remainQty):0;
    if(_cur && o.poDtlSeq && o.closeYn!=='Y' && o.remainQty!=null && n(o.remainQty)>0) pq-=n(o.remainQty);
    if(pq<0) pq=0;
    pd.innerHTML = pq>0 ? fmtQ(pq) : '<span class="dim">—</span>'; pd.className='ro c pend'+(pq>0?' warn':'');
    pd.title = pq>0 ? ('다른 발주서에서 아직 안 들어온 수량 '+fmtQ(pq)+(pr&&pr.oldestDt?' · 가장 오래된 발주 '+d8(pr.oldestDt):'')+' — 곧 들어올 예정이니 또 발주하기 전에 확인') : '다른 발주서의 미입고 없음';
    /* 이 줄의 입고 · 잔량 · [마감] — 저장된 발주서만 */
    if(!_cur || !o.poDtlSeq){ rv.innerHTML='<span class="dim">—</span>'; rv.title='저장하고 매입전환하면 이 줄의 입고·잔량이 여기 보입니다'; }
    else { var inq=n(o.inQty), rem=(o.remainQty!=null?n(o.remainQty):n(o.qty)-inq), cl=(o.closeYn==='Y');
      var st = cl ? '<span class="dim">마감</span>'
             : rem<0 ? '<span class="low" title="발주보다 많이 들어왔습니다(초과 입고)">초과 +'+fmtQ(-rem)+'</span>'
             : rem===0 ? '<span style="color:#137a6c;font-weight:700">✔ 완료</span>'
             : (inq>0 ? '<span class="low">잔 '+fmtQ(rem)+'</span>' : '<span class="dim">미입고</span>');
      /* [마감] = 입고 칸 안 둘째 줄 (2026-10-14 — 한 줄이면 칸을 넘쳐 「마감」 글자가 옆 BOX 칸 숫자 앞으로 밀려 보였다) */
      var ck = (rem>0) ? '<div style="margin-top:2px;line-height:1"><label title="더 안 들어온다 — 이 줄의 잔량을 미입고에서 뺍니다(다시 누르면 풉니다)" style="font-size:11px;white-space:nowrap;cursor:pointer;display:inline-flex;align-items:center;gap:3px"><input type="checkbox" style="margin:0"'+(cl?' checked':'')+' onchange="poLineClose('+i+',this.checked)">마감</label></div>' : '';
      /* 덜 들어온 줄 = 「입고 50 · 남음 80」 (2026-12-10 사용자 캡처 「입고 남음 표시」 — 공지사항과 같은 말·같은 색. 종전 「50 잔 80」). 그 밖(미입고 · 완료 · 초과 · 마감)은 종전대로 */
      var part = (!cl && rem>0 && inq>0);
      rv.innerHTML=(part ? '<span style="font-size:12px;white-space:nowrap">입고 <b style="color:#137a6c">'+fmtQ(inq)+'</b> · 남음 <b style="color:#c0392b">'+fmtQ(rem)+'</b></span>'
                         : '<span style="font-size:12px">'+fmtQ(inq)+'</span> '+st)+poInWhHtml(o.inWh, inq)+ck;
      rv.title='발주 '+fmtQ(o.qty)+' · 기입고 '+fmtQ(inq)+' · 잔량 '+fmtQ(rem)+(cl?' · 마감(더 안 온다)':'')+(o.inWh?' · 입고 창고 '+String(o.inWh).split(';').map(function(t){ var k=t.lastIndexOf('='); return t.slice(0,k)+' '+fmtQ(n(t.slice(k+1))); }).join(' · '):''); }
    /* 단가 칸 툴팁 (P2-b) — 이 품목의 거래처별 최근가. 이 발주서 거래처보다 싼 곳이 있으면 노란 바탕(알림뿐, 막지 않는다) */
    var pi=tr.querySelector('input[data-f="unitPrice"]'), l=_vpc[o.prodCd]||[];
    if(pi){ if(!l.length){ pi.title=''; pi.classList.remove('vpc'); }
      else { var vc=(document.getElementById('venNm')||{}).dataset ? (document.getElementById('venNm').dataset.cd||'') : '';
        var mine=l.filter(function(v){ return v.vendorCd===vc; })[0], best=l[0], cheaper=!!(vc && best.vendorCd!==vc && (mine ? best.lastPrice<mine.lastPrice : best.lastPrice<n(o.unitPrice)));
        pi.title='거래처별 최근 매입가 (6개월) : '+l.slice(0,6).map(function(v){ return v.vendorNm+' '+fmtQ(v.lastPrice)+'('+d8(v.lastDt).slice(5)+')'; }).join(' · ')+(l.length>6?' 외 '+(l.length-6):'')
          +(cheaper?'\n▼ '+best.vendorNm+' 이(가) 더 쌉니다 — '+fmtQ((mine?mine.lastPrice:n(o.unitPrice))-best.lastPrice)+' 차이':'');
        pi.classList[cheaper?'add':'remove']('vpc'); } }
  });
}
/* 발주 줄 마감/해제 — 저장하는 상태는 이것뿐. 저장 뒤 미입고·목록을 다시 읽는다 */
/* 입고 칸 둘째 줄 — 어느 창고로 들어왔나 (2026-12-17 사용자 「여기도 표시가 없어서」). inWh = 「창고이름=수량;…」(selectPoDtl). 한 창고에 다 들어왔으면 이름만, 여럿이면 이름+수량 */
function poInWhHtml(v, inq){ if(!v) return ''; var a=String(v).split(';').filter(Boolean).map(function(t){ var k=t.lastIndexOf('='); return { nm:t.slice(0,k), q:n(t.slice(k+1)) }; }); if(!a.length) return '';
  var one=(a.length===1 && a[0].q===n(inq));
  return '<div class="po-inwh">🏬 '+a.map(function(x){ return esc(x.nm)+(one?'':' '+fmtQ(x.q)); }).join(' · ')+'</div>'; }
function poLineClose(i,on){ var o=_rows[i]; if(!o||!o.poDtlSeq) return;
  post('/mangr/poLineClose.do','poDtlSeq='+o.poDtlSeq+'&closeYn='+(on?'Y':'N')).then(function(r){ if(!r.ok) return r.text().then(function(x){ throw new Error(x); });
      o.closeYn=on?'Y':'N'; stkPaint(); loadStockInfo(); if(_cur) poLoad(_cur.poSeq);
      if(window._toast) _toast(on?'이 줄을 마감했습니다 — 잔량이 미입고에서 빠집니다.':'마감을 풀었습니다.','ok'); })
    .catch(function(e){ toast('마감 저장 실패: '+esc(e.message),'⚠️'); stkPaint(); }); }
/* 이 발주서를 보고 있는 매입전표들 — 삭제 확인창에 보여 준다 */
function poLinked(seq, cb){ post('/mangr/poLinkedPurch.do','poSeq='+seq).then(function(r){return r.json();}).then(function(j){ cb((j&&j.data)||[]); }).catch(function(){ cb([]); }); }
/* ★매입전환 여부 (2026-09-23 「매입전환 했는지 확인할 수 있게」) — 이 발주서 줄에 연결된 매입 명세가 있거나(inSum) 대표 매입전표(살아 있는 것)가 있으면 전환됨.
   ⚠반품으로 입고 합이 0 이 된 드문 경우는 대표 전표(purchNo)로 잡는다. 서버 무변경 — 목록 자료(poList)만 본다 */
function poCvDone(o){ return n(o.inSum)>0 || !!o.purchNo; }
function poCvCell(o){ if(!poCvDone(o)) return '<td><span class="dim">미전환</span></td>';
  return '<td title="'+(o.purchNo?('마지막 매입전표 '+d8(o.purchDt)+'-'+esc(o.purchNo)):'매입 명세가 연결됨')+'"><span style="color:#137a6c;font-weight:700">✔ 전환</span></td>'; }
/* 편집 화면 상태 배지 — 열린 발주서에 연결된 매입전표(poLinkedPurch) */
function poCvStat(){ var e=document.getElementById('cvStat'); if(!e) return; if(!_cur||!_cur.poSeq){ e.innerHTML=''; e.title=''; return; } var seq=_cur.poSeq;
  poLinked(seq, function(lk){ if(!_cur||_cur.poSeq!==seq) return;
    if(!lk.length){ e.innerHTML='<span style="color:#8a98a8;font-weight:700">⏳ 미전환</span>'; e.title='아직 이 발주서로 만든 매입전표가 없습니다'; return; }
    var nm=lk.map(function(x){ return d8(x.purchDt)+'-'+(x.purchNo||''); });
    e.innerHTML='<span style="color:#137a6c;font-weight:800">✔ 매입전환 됨</span> <span style="color:#3d4d5c">'+esc(nm[nm.length-1])+(lk.length>1?(' 외 '+(lk.length-1)+'장'):'')+'</span>';
    e.title='연결된 매입전표 '+lk.length+'장 : '+nm.join(', '); }); }
/* 목록 「입고」 열 — 줄마다 센 잔량을 넷으로 가른다 */
function poRcvLbl(o){ var ln=n(o.lineCnt); if(!ln) return '';
  var rem=n(o.remainSum), ins=n(o.inSum), cl=n(o.closeCnt), tot=n(o.totQty);
  if(ins<=0 && cl===0) return '<span class="dim">미입고</span>';
  if(ins<=0 && cl>0) return '<span class="dim">마감 '+cl+'/'+ln+'</span>';
  if(rem<=0) return '<span style="color:#137a6c;font-weight:700">✔ 완료</span>'+(cl?' <span class="dim">(마감 '+cl+')</span>':'');
  /* 덜 들어온 발주서 = 「입고 50 · 남음 140」 (2026-12-10 사용자 캡처 「입고 남음 표시」 — 종전 「부분 50/190」) */
  return '<span style="white-space:nowrap" title="발주 '+fmtQ(tot)+' 중 '+fmtQ(ins)+' 입고 · '+fmtQ(rem)+' 남음">입고 <b style="color:#137a6c">'+fmtQ(ins)+'</b> · 남음 <b style="color:#c0392b">'+fmtQ(rem)+'</b></span>'+(cl?' <span class="dim">(마감 '+cl+')</span>':''); }
/* 담을 때 모아 두었다가 render() 끝에서 한 번만 알린다(여러 개 담아도 알림 하나) */
function poDupNote(cd){ if(cd && _dupQ.indexOf(cd)<0) _dupQ.push(cd); }
function poDupFlush(){ if(!_dupQ.length) return; var q=_dupQ; _dupQ=[]; var hits=[];
  q.forEach(function(cd){ var k=rcntInfo(cd); if(!k||!k.warn) return; var p=_prodByCd[cd]||{};
    hits.push((p.prodNm||cd)+'('+whenTxt(k.days,k.r.poDt)+' · '+(k.r.vendorNm||'')+' '+fmtQ(k.r.qty)+')'); });
  if(!hits.length) return;
  var msg='⚠ 최근 '+DUP_DAYS+'일 안에 발주한 품목 — 중복 발주가 아닌지 확인 : '+hits.slice(0,3).join(' · ')+(hits.length>3?' 외 '+(hits.length-3)+'건':'');
  if(window._toast) _toast(msg,'error'); else toast(esc(msg),'⚠️'); }
/* 거래처 칸에 직접 쳐서 고른다(공통 vendor-pick) — 못 불러오면 팝업만 */
try{ if(window._vendorPick) _vendorPick(document.getElementById('venNm'), { list:function(){ return _vendors; }, onPick:function(o){ venPick(o.vendorCd, o.vendorNm); }, onClear:function(){ venPick('',''); } }); }catch(e){}
function venPick(cd, nm){ var el=document.getElementById('venNm'); el.dataset.cd=cd||''; if(nm!=null) el.value=nm;
  poVatPaint(); if(typeof render==='function' && _rows) render(); }   /* 거래처가 바뀌면 부가세 규칙도 바뀐다 (2026-11-16) */
/* ★기준자료를 «다시 보일 때»·창을 열 때 새로 읽는다 (2026-09-13 「수금·지급·발주서 등록도 같게」 — 매입·판매등록과 같은 규칙)
     셸 iframe 은 로그아웃 전까지 그대로라, 화면을 열 때 한 번만 읽으면 다른 화면에서 고친 상품·거래처가 안 보였다.
     셸(logiFrame)이 이 화면을 다시 보여 줄 때 konetShown 을 부른다(3초 안 중복은 한 번만).
     도착하면 열려 있는 거래처·상품 창을 그 자리에서 다시 그린다. 이미 담은 명세 줄은 건드리지 않는다. */
function poPopRefreshed(){
  var v=document.getElementById('venPop'), p=document.getElementById('prodPop');
  if(v && v.classList.contains('on')) venRender();
  if(p && p.classList.contains('on')) prodRender();
}
var _poMastersAt=0;
window.konetShown=function(){
  if(Date.now()-_poMastersAt<3000) return;
  _poMastersAt=Date.now();
  loadMasters();
};
function venOpen(){ document.getElementById('venPop').classList.add('on'); document.getElementById('venQ').value=''; venRender(); loadMasters();setTimeout(function(){ document.getElementById('venQ').focus(); },50); }
function venClose(){ document.getElementById('venPop').classList.remove('on'); }
function venRender(){ var q=(document.getElementById('venQ').value||'').trim().toLowerCase(), h='';
  _vendors.forEach(function(v){ var hay=(v.vendorCd+' '+(v.vendorNm||'')+' '+(v.fullNm||'')+' '+(v.bizno||'')+' '+(v.ceoNm||'')).toLowerCase(); if(q && hay.indexOf(q)<0) return;
    h+='<tr class="pick" onclick="venPick(\''+esc(v.vendorCd)+'\',\''+esc(v.vendorNm)+'\');venClose()"><td>'+esc(v.vendorCd)+'</td><td class="l">'+esc(v.vendorNm)+'</td><td>'+esc(v.ceoNm)+'</td><td>'+esc(v.tel||v.hp)+'</td><td>'+esc(v.bizno)+'</td></tr>'; });
  document.getElementById('venBody').innerHTML=h||'<tr><td colspan="5" class="empty">거래처가 없습니다.</td></tr>'; }

/* ── 품목 줄 ── */
function emptyRow(){ return { prodSeq:null, prodCd:'', prodNm:'', spec:'', packQty:1, boxQty:0, eaQty:0, qty:0, unitPrice:0, amt:0, dcAmt:0, supplyAmt:0, vatAmt:0, totAmt:0, serviceQty:0, taxGb:'', remark:'',
  poDtlSeq:null, inQty:0, remainQty:null, closeYn:'N', closeRmk:'', dueDt:'', whCd:'' }; }   /* whCd = 줄 입고 창고(빈 값 = 위 입고 창고를 따른다, 2026-12-18) */   /* dueDt = 줄 입고예정일 'YYYY-MM-DD'(빈 값 = 머리 예정일을 따른다, 2026-12-09) */   /* 입고·잔량·마감 (2026-09-16 P1-b) — poDetail 이 줄마다 준다. poDtlSeq 는 저장 때 되돌려 보내 매입 연결을 지킨다(savePo 가 새 번호로 옮긴다) */
function taxFree(o){ var t=(''+(o.taxGb||'')).toUpperCase(); return t==='F' || t==='N' || t.indexOf('면세')>=0 || t.indexOf('FREE')>=0; }
/* ★부가세 = 거래처 설정(TBL_VENDOR_MST.VAT_GB) × 품목 과세여부 — 매입등록 puCalcRow 와 같은 규칙 (2026-11-16 사용자 「그리푸드메이커(웰파인)는 부가세 포함가인데
     발주서가 단가에 10% 를 또 얹는다」). 종전엔 거래처와 무관하게 늘 별도(+10%)였다.
     · 별도(기본) : 공급가 = 금액 − DC, 부가세 = 공급가의 10% → 매입금액 = 공급가 + 부가세
     · 포함       : 매입금액 = 금액 − DC 그대로, 공급가 = 그 ÷ 1.1, 부가세 = 나머지
     · 면세(거래처 또는 품목) : 부가세 0 */
function poVatGb(){ var cd=(document.getElementById('venNm')||{dataset:{}}).dataset.cd||'';
  var v=cd ? (_vendors||[]).filter(function(x){ return String(x.vendorCd)===String(cd); })[0] : null;
  return (v && v.vatGb) || ((window.KS&&KS.f)?(KS.f('venVat')||'별도'):'별도'); }
function calcRow(o){ var pk=n(o.packQty)||1; o.qty=n(o.boxQty)*pk+n(o.eaQty); o.amt=Math.round(o.qty*n(o.unitPrice));
  var base=o.amt-n(o.dcAmt), vg=poVatGb(), tax=!taxFree(o) && vg!=='면세';
  if(!tax){ o.supplyAmt=base; o.vatAmt=0; }
  else if(vg==='포함'){ o.supplyAmt=Math.round(base/1.1); o.vatAmt=base-o.supplyAmt; }
  else { o.supplyAmt=base; o.vatAmt=Math.round(base*0.1); }
  o.totAmt=o.supplyAmt+o.vatAmt; }
/* 거래처 옆 부가세 표시 — 고르면 「부가세 포함」 처럼 보이고, 담긴 줄을 다시 계산한다 */
function poVatPaint(){ var b=document.getElementById('poVatTag'); if(!b) return; var cd=(document.getElementById('venNm').dataset.cd||''), vg=poVatGb();
  b.textContent='부가세 '+vg; b.style.display=cd?'':'none';
  b.style.background = vg==='포함' ? '#fff3c4' : (vg==='면세' ? '#e8eef4' : '#eef6f3'); b.style.color = vg==='포함' ? '#8a5a00' : '#37475a'; }
function ensureTail(){ if(!_rows.length || _rows[_rows.length-1].prodCd) _rows.push(emptyRow()); }
/* ★부가세 포함 거래처 = 양식은 다른 발주서와 같고 «부가세만 표시하지 않는다» (2026-11-16 사용자 「내용은 다른 것하고 동일하게 양식은 하고 부가세 표시만 하지 말고」
     — 같은 날 공급가·부가세 칸을 통째로 숨겼다가 되돌렸다). 공급가 칸 = 금액 − DC(= 매입금액) · 부가세 칸 = 빈 칸.
     값(공급가 ÷1.1 · 부가세)은 그대로 계산·저장한다 — 매입 전환·발주 목록 합계가 쓴다. 화면·인쇄·엑셀만 이렇게 보인다. */
var _poInc=false;
function poIncSync(){ _poInc=(poVatGb()==='포함'); return _poInc; }
function poSupShow(sup, tot){ return _poInc ? tot : sup; }   /* 공급가 칸에 보일 값 */
function poVatShow(v){ return _poInc ? '' : fmt(v); }         /* 부가세 칸에 보일 글 */
/* 저장 전 새 줄 — 기존 전표(_cur)를 연 채 새로 넣은 줄. 저장된 줄은 서버가 poDtlSeq 를 실어 보낸다(가져오기·복사로 만든 줄은 emptyRow() 라 없다).
   새 전표(_cur 없음)는 모든 줄이 저장 전이라 따로 칠하지 않는다 — 위 꼬리표가 «신규»다 */
function poIsNewLn(o){ return !!(_cur && o && o.prodCd && !o.poDtlSeq); }
function poNewLnPaint(){ var el=document.getElementById('poNewLn'); if(!el) return; var c=0; if(_cur) _rows.forEach(function(o){ if(poIsNewLn(o)) c++; });
  el.textContent = c ? '🟩 새로 넣은 줄 '+c+' · 저장 전' : ''; el.title = c ? '초록 줄은 아직 저장되지 않았습니다 — [저장]해야 이 전표에 들어갑니다' : ''; }
function render(){
  poIncSync();
  ensureTail(); var h=''; poNewLnPaint();
  _rows.forEach(function(o,i){ calcRow(o);
    h+='<tr'+(poIsNewLn(o) ? ' class="newln" title="저장 전 — 이 발주서에 새로 넣은 줄입니다. [저장]해야 반영됩니다"' : '')+'><td class="c ro">'+(i+1)+'</td>'
      /* 줄 삭제 ✕ — 맨 앞 번호 바로 뒤 (2026-09-10 요청 — 판매·매입등록과 같은 자리. 종전엔 맨 끝 칸) */
      +'<td class="c"><span class="del" title="이 줄 삭제" onclick="delRow('+i+')">✕</span></td>'
      /* 코드 칸 — 빈 줄은 직접 쳐서 고른다(pin*, 2026-09-10 「매입등록하는 것처럼」). 담긴 줄은 코드를 눌러 다른 상품으로 바꾼다 */
      +(o.prodCd
        ? '<td class="c" data-ppc="'+esc(o.prodCd)+'">'+(window.ppvThumb?window.ppvThumb(o.prodCd):'')+'<span class="lnk" title="클릭 → 다른 상품으로 바꾸기" onclick="prodOpen('+i+')">'+esc(o.prodCd)+'</span></td>'   /* 상품 사진(2026-12-24) — 누르면 크게 보기만(상품 바꾸기 창은 코드 글자를 눌러야) */
        : '<td class="l" style="padding:2px 3px"><div style="display:flex;align-items:center;gap:2px">'
          +'<input class="l pin" data-r="'+i+'" placeholder="코드·상품명" autocomplete="off" oninput="pinInput(this)" onkeydown="pinKey(this,event)" onblur="pinBlur()">'
          +'<span class="lnk" title="상품 선택 팝업으로 찾기" style="font-size:12px;text-decoration:none" onclick="prodOpen('+i+')">🔍</span></div></td>')
      +'<td class="l"><input class="l" value="'+esc(o.prodNm)+'" onchange="setv('+i+',\'prodNm\',this.value)" onclick="if(!_rows['+i+'].prodCd) prodOpen('+i+')"></td>'
      +'<td class="l"><input class="l" value="'+esc(o.spec)+'" onchange="setv('+i+',\'spec\',this.value)"></td>'
      +'<td class="ro c stk"></td><td class="ro c safe"></td><td class="ro c hqs"></td><td class="ro c hqsafe"></td><td class="l rcnt"></td><td class="ro c pend"></td><td class="c rcv"></td>'+lineDueTd(o,i)   // 현재고·적정·최근발주·미입고·입고 — stkPaint() 가 채운다
      +'<td><input value="'+fmtQ(o.packQty)+'" onchange="setv('+i+',\'packQty\',this.value)"></td>'
      +'<td><input data-f="boxQty" value="'+fmtQ(o.boxQty)+'" onchange="setv('+i+',\'boxQty\',this.value)"></td>'
      +'<td><input value="'+fmtQ(o.eaQty)+'" onchange="setv('+i+',\'eaQty\',this.value)"></td>'
      +'<td class="ro">'+fmtQ(o.qty)+'</td>'
      +'<td><input data-f="unitPrice" value="'+fmtQ(o.unitPrice)+'" onchange="setv('+i+',\'unitPrice\',this.value)"></td>'   // data-f : stkPaint 가 거래처별 단가 툴팁을 단다(P2-b)
      +'<td class="ro">'+fmt(o.amt)+'</td>'
      +'<td><input value="'+fmt(o.dcAmt)+'" onchange="setv('+i+',\'dcAmt\',this.value)"></td>'
      +'<td class="ro">'+fmt(poSupShow(o.supplyAmt,o.totAmt))+'</td><td class="ro">'+poVatShow(o.vatAmt)+'</td><td class="ro">'+fmt(o.totAmt)+'</td>'
      +'<td><input value="'+fmtQ(o.serviceQty)+'" onchange="setv('+i+',\'serviceQty\',this.value)"></td>'
      +'<td class="l"><input class="l" value="'+esc(o.remark)+'" onchange="setv('+i+',\'remark\',this.value)"></td>'
      +'<td class="c lwh" style="padding:1px 3px">'+lineWhIn(o,i)+'</td>'
      +'</tr>'; });
  document.getElementById('gbody').innerHTML=h;
  var t=calcAll();
  document.getElementById('trow').innerHTML='<td colspan="14" class="c">합계 · 품목 '+t.cnt+'</td><td>'+fmtQ(t.box)+'</td><td>'+fmtQ(t.ea)+'</td><td>'+fmtQ(t.qty)+'</td><td></td><td>'+fmt(t.amt)+'</td><td>'+fmt(t.dc)+'</td><td>'+fmt(poSupShow(t.sup,t.tot))+'</td><td>'+poVatShow(t.vat)+'</td><td>'+fmt(t.tot)+'</td><td>'+fmtQ(t.svc)+'</td><td></td><td></td>';   // 합계줄 = 11(#·삭제·코드·상품명·규격·현재고·적정·최근발주·미입고·입고·입수) + … + 비고 1 = 22칸 (2026-09-16 재고 3 + 입고 2 추가)
  lineWhPaint();   // 줄 입고 창고 콤보·[전체 적용] 단추 (2026-12-18)
  stkPaint(); poDupFlush();   // 재고·최근발주 칸 채우기 + 방금 담은 품목의 중복 발주 알림
}
function setv(i,k,v){ var o=_rows[i]; if(!o) return; o[k]=(k==='prodNm'||k==='spec'||k==='remark')?v:n(v); render(); }
function delRow(i){ _rows.splice(i,1); render(); }
function calcAll(){ var t={cnt:0,box:0,ea:0,qty:0,amt:0,dc:0,sup:0,vat:0,tot:0,svc:0}; _rows.forEach(function(o){ if(!o.prodCd) return; calcRow(o); t.cnt++; t.box+=n(o.boxQty); t.ea+=n(o.eaQty); t.qty+=o.qty; t.amt+=o.amt; t.dc+=n(o.dcAmt); t.sup+=o.supplyAmt; t.vat+=o.vatAmt; t.tot+=o.totAmt; t.svc+=n(o.serviceQty); }); return t; }
function prodOpen(i){ _prodRow=i; _prodSel=[]; if(window.ppvLoad) window.ppvLoad();   /* 상품 사진 정보 — 창을 열 때마다 다시 */
  document.getElementById('prodPop').classList.add('on'); document.getElementById('prodQ').value=''; prodRender(); loadMasters();setTimeout(function(){ document.getElementById('prodQ').focus(); },50); }
function prodClose(){ document.getElementById('prodPop').classList.remove('on'); }
/* ★주코드·서브코드 표시 (2026-10-02 사용자 「발주관리에 상품코드도 표시 부탁」) — 매입 등록의 상품 선택 창과 같은 표시 :
     · 이 줄의 코드가 다른 주코드의 서브(매칭코드)이면 위 = [주] 주코드(누르면 주코드로 담는다) · 아래 = [서브] 이 줄의 코드, 상품명도 위 = 마스터 이름.
     · 🔖 줄 = 상품코드로는 등록돼 있지 않고 매칭코드로만 붙어 있는 거래처 코드. 주코드 줄 바로 밑에 딸려 나오고, 누르면 주코드로 담긴다.
     · 검색은 서브코드·거래처 품명으로 쳐도 그 주코드 줄이 나온다.
   ★[서브] 줄을 눌러도 «주코드로» 담는다 (같은 날 사용자 확인 「네」) — 매입 등록과 같다. 서브코드로 발주하면 매입전환 때 그 코드로 재고가 들어가
     같은 물건의 재고가 주코드와 갈라진다. 줄 클릭(prodPick)·☑ 여러 개 담기(prodAddSel)·코드 칸 입력검색(pinCands) 세 길 모두 prodMain 을 거친다.
     주코드가 상품 목록에 없으면(거래중지 등) 바꾸지 않고 그 줄 코드 그대로 담는다. */
var _subMainMap=null, _subMainSrc=[null,null];
/* 서브코드(상품코드로도 등록된 매칭코드) → 주코드 상품의 첨자. 상품·매칭 목록을 새로 읽으면(배열이 바뀌면) 다시 만든다 */
function subMainMap(){
  if(_subMainMap && _subMainSrc[0]===_prods && _subMainSrc[1]===_extItems) return _subMainMap;
  var idx={}, m={};
  for(var a=0;a<_prods.length;a++){ if(_prods[a].prodCd!=null) idx[String(_prods[a].prodCd)]=a; }
  (_extItems||[]).forEach(function(e){ if(!e || !e.prodCd || !e.extItemCd) return; var sc=String(e.extItemCd), mc=String(e.prodCd);
    if(sc===mc || idx[sc]==null || idx[mc]==null) return; m[sc]=idx[mc]; });
  _subMainMap=m; _subMainSrc=[_prods,_extItems]; return m;
}
/* 담을 상품 — 서브코드 상품이면 주코드 상품으로 바꾼다. viaSub = 바꾸기 전 서브코드(안내용) */
function prodMain(pi){ var p=_prods[pi]; if(!p) return { pi:pi };
  var mi=subMainMap()[String(p.prodCd)];
  return (mi==null || mi===pi) ? { pi:pi } : { pi:mi, viaSub:String(p.prodCd) }; }
function prodRender(){ var q=(document.getElementById('prodQ').value||'').trim().toLowerCase(), h='', k=0; _prodShown=[];
  var idx={}, sub={}, extBy={};
  for(var a=0;a<_prods.length;a++){ if(_prods[a].prodCd!=null) idx[String(_prods[a].prodCd)]=a; }
  (_extItems||[]).forEach(function(e){ if(!e || !e.prodCd || !e.extItemCd || String(e.extItemCd)===String(e.prodCd)) return;
    sub[String(e.extItemCd)]=e; (extBy[String(e.prodCd)]||(extBy[String(e.prodCd)]=[])).push(e); });
  for(var i=0;i<_prods.length && k<300;i++){ var p=_prods[i], cdS=String(p.prodCd);
    /* 🔖 로 보일 것 = 이 상품의 매칭코드 중 상품코드로 따로 등록되지 않은 것(등록된 것은 제 줄에 [서브]로 나온다) — 같은 코드는 한 번만 */
    var seenE={}, exts=(extBy[cdS]||[]).filter(function(e){ var c=String(e.extItemCd); if(idx[c]!=null || seenE[c]) return false; seenE[c]=1; return true; });
    var hay=(p.prodCd+' '+(p.prodNm||'')+' '+(p.spec||'')+' '+exts.map(function(e){ return e.extItemCd+' '+(e.extItemNm||''); }).join(' ')).toLowerCase();
    if(q && hay.indexOf(q)<0) continue; k++; _prodShown.push(i);
    var on=_prodSel.indexOf(i)>=0, sb=sub[cdS], cdCell=esc(p.prodCd), mst='';
    /* 상품 사진 (2026-12-24 「발주서 관리에도 사진 있으면」) — 매입·판매등록 상품 선택 창과 같다 : 이 줄 자신의 코드에 넣은 사진을 코드 앞에, 주·서브 두 줄짜리 칸은 «서브» 줄에.
       누르면 크게 보기만 열리고 줄은 담기지 않는다(prod-photo-view.js 가 먼저 잡는다). 사진 정보가 늦게 오면 data-ppc 자리에 끼워 넣는다 */
    var ppA=' data-ppc="'+esc(p.prodCd)+'"', ppI=(window.ppvThumb?window.ppvThumb(p.prodCd):''), tdA=ppA+' style="white-space:nowrap"', tdI=ppI;
    if(sb){ var mi=idx[String(sb.prodCd)], mp=(mi!=null)?_prods[mi]:null;
      cdCell='<div><span style="display:inline-block;padding:0 5px;border-radius:8px;background:#e3f2ee;color:#0f6b5e;font-size:11px;font-weight:700">주</span> '
        +(mi!=null ? '<a href="javascript:;" style="font-size:11.5px;color:#1f7a4d;font-weight:700;text-decoration:underline" onclick="event.stopPropagation();prodPick('+mi+')" title="주코드로 담습니다">'+esc(sb.prodCd)+'</a>'
                   : '<span style="font-size:11.5px;color:#1f7a4d;font-weight:700" title="주코드가 상품 목록에 없습니다(거래중지 등)">'+esc(sb.prodCd)+'</span>')+'</div>'
        +'<div style="margin-top:2px;white-space:nowrap"'+ppA+'>'+ppI+'<span style="display:inline-block;padding:0 5px;border-radius:8px;background:#fdecea;color:#c0392b;font-size:11px;font-weight:700">서브</span> '+esc(p.prodCd)+'</div>';
      tdA=''; tdI='';
      var mnm=(mp&&mp.prodNm)||sb.prodNm||'';
      if(mnm) mst='<div style="font-size:11.5px;color:#8a97a3;margin-bottom:2px">마스터 : '+esc(mnm)+'</div>'; }
    h+='<tr class="pick'+(on?' sel':'')+'" onclick="prodPick('+i+')"'+(sb?' title="서브코드입니다 — 누르면 주코드 '+esc(sb.prodCd)+' 로 담깁니다"':'')+'>'
      +'<td class="ck" onclick="event.stopPropagation()"><input type="checkbox"'+(on?' checked':'')+' onclick="prodToggle('+i+',event)"></td>'
      +'<td'+tdA+'>'+tdI+cdCell+'</td><td class="l">'+mst+esc(p.prodNm)+'</td><td class="l">'+esc(p.spec)+'</td><td>'+fmtQ(p.packQty||1)+'</td>'
      +(function(){ var s=stkInfo(String(p.prodCd)); return '<td class="r stk'+(s.low?' low':'')+'" title="'+(s.cur==null?'재고 원장에 기록이 없는 품목':('현재고 '+fmtQ(s.cur)+(s.safe?' · 적정 '+fmtQ(s.safe):'')))+'">'+(s.cur==null?'—':fmtQ(s.cur))+'</td>'; })()   // 현재고 (2026-09-16)
      +'<td class="r">'+fmt(p.inPrice)+'</td>'
      +vpcCell(String(p.prodCd), n(p.inPrice))   // 최저 거래처 (P2-b)
      +'<td>'+esc(p.taxGb)+'</td></tr>';
    exts.forEach(function(e){
      h+='<tr class="pick" style="background:#fbfdff" onclick="prodPick('+i+')" title="서브코드(거래처 매칭코드)입니다 — 누르면 주코드 '+esc(p.prodCd)+' 로 담깁니다'+(e.vendorNm?(' · '+esc(e.vendorNm)):'')+'">'
        +'<td class="ck"></td><td style="color:#c0392b;white-space:nowrap">🔖 '+esc(e.extItemCd)+'</td>'
        +'<td class="l" style="color:#5b6b7a">'+esc(e.extItemNm||'')+(e.vendorNm?(' <span style="color:#8a97a3">('+esc(e.vendorNm)+')</span>'):'')+'</td>'
        +'<td class="l" style="color:#5b6b7a">'+esc(e.extSpec||'')+'</td><td></td><td></td><td></td><td></td><td></td></tr>'; });
  }
  document.getElementById('prodBody').innerHTML=h||'<tr><td colspan="9" class="empty">상품이 없습니다.</td></tr>';
  prodSelUpd(); }

/* ☑ 여러 개 담기 — _prodSel 은 <고른 차례>대로 담는다(그 순서로 줄이 생긴다). 검색어를 바꿔도 선택은 남는다. */
function prodToggle(pi, ev){ if(ev&&ev.stopPropagation) ev.stopPropagation();
  var k=_prodSel.indexOf(pi); if(k<0) _prodSel.push(pi); else _prodSel.splice(k,1);
  var tr=ev&&ev.target?ev.target.parentNode.parentNode:null; if(tr&&tr.classList) tr.classList[k<0?'add':'remove']('sel');
  prodSelUpd(); }
function prodAllToggle(on){ _prodShown.forEach(function(i){ var k=_prodSel.indexOf(i); if(on&&k<0) _prodSel.push(i); else if(!on&&k>=0) _prodSel.splice(k,1); }); prodRender(); }
function prodSelClear(){ _prodSel=[]; prodRender(); }
function prodSelUpd(){ var c=_prodSel.length;
  var b=document.getElementById('prodSelAdd'); if(b){ b.textContent='선택한 '+c+'개 담기'; b.disabled=!c; }
  var x=document.getElementById('prodSelClr'); if(x) x.disabled=!c;
  var a=document.getElementById('prodAll'); if(a) a.checked=!!(_prodShown.length && _prodShown.every(function(i){ return _prodSel.indexOf(i)>=0; }));
  var s=document.getElementById('prodSelInfo');
  if(s) s.innerHTML = c ? ('<b style="color:#137a6c">'+c+'개</b> 선택 — [담기]를 누르면 줄이 '+c+'개 생깁니다.')
                       : '여러 개는 왼쪽 <b>☑</b> 로 고른 뒤 [담기] — 줄을 누르면 한 개만 담고 닫힙니다.'; }
function prodFill(o,p){ o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=p.prodNm||''; o.spec=p.spec||''; o.packQty=n(p.packQty)||1; o.unitPrice=n(p.inPrice); o.taxGb=p.taxGb||''; if(!n(o.boxQty)&&!n(o.eaQty)) o.boxQty=1;
  poDupNote(String(p.prodCd)); }   // 담는 길 셋(팝업 한 개·팝업 여러 개·코드 칸 입력검색)이 전부 여기를 지나므로 중복 발주 알림은 여기 한 곳
function prodFocusRow(i){ var tr=document.getElementById('gbody').rows[i]; if(tr){ var inp=tr.querySelector('input[data-f="boxQty"]');   /* 몇 번째 input 으로 찾지 않는다 — 빈 줄은 코드 칸에도 input 이 있다(2026-09-10) */ if(inp){ inp.focus(); inp.select(); } } }
function prodPick(pi){ var m=prodMain(pi), p=_prods[m.pi];
  if(_kt.prodTarget!=null){ var kr=ktRowById(_kt.prodTarget); _kt.prodTarget=null; prodClose(); if(kr&&p){ ktSetProd(kr, p, '선택'); ktRender(); } return; }   /* 💬 카톡 주문 줄의 상품 바꾸기 (2026-11-05) */
  var o=_rows[_prodRow]; if(!p||!o) return;
  prodFill(o,p);
  prodClose(); render(); prodFocusRow(_prodRow);
  if(m.viaSub && window._toast) _toast('서브코드 '+m.viaSub+' → 주코드 '+p.prodCd+' 로 담았습니다.','ok'); }
/* 고른 것 중 첫 줄은 팝업을 연 그 줄에 넣고, 나머지는 바로 밑에 줄을 만들어 이어 넣는다. */
function prodAddSel(){
  if(!_prodSel.length) return;
  var base=_prodRow; if(!_rows[base]){ ensureTail(); base=_rows.length-1; }
  var at=base, cnt=0, conv=0, seenPi={};
  _prodSel.forEach(function(pi0){ var m=prodMain(pi0), p=_prods[m.pi]; if(!p || seenPi[m.pi]) return; seenPi[m.pi]=1;   // 서브코드 → 주코드 · 같은 주코드는 한 번만
    if(m.viaSub) conv++;
    var o; if(!cnt){ o=_rows[base]; } else { o=emptyRow(); _rows.splice(++at,0,o); }
    prodFill(o,p); cnt++; });
  _prodSel=[]; prodClose(); render(); prodFocusRow(base);
  if(window._toast) _toast(cnt+'개 상품을 담았습니다'+(conv?' (서브코드 '+conv+'개는 주코드로 바꿔 담음)':'')+'. 수량을 입력하세요.','ok'); }

/* ── 코드 칸 입력검색 (2026-09-10 「코드 직접입력 가능하게 — 매입등록하는 것처럼」) ──
   매입등록 puPin* 과 같은 동작 : 빈 줄의 코드 칸에 치면 후보가 뜨고 ↑↓·Enter(또는 마우스)로 고른다 → 커서는 BOX 로.
   · 찾는 곳 = 이미 들고 있는 상품마스터(_prods)의 코드·상품명·규격 + 서브코드(_extItems) — 서버를 부르지 않는다.
     서브코드가 걸리면 **주코드로** 담고 알려 준다(매입등록과 같다 — 서브코드로 발주하면 매입전환 때 재고가 갈라진다).
   · 후보가 없는데 Enter = 상품 선택 팝업(친 글자가 검색어로 들어간다).
   · 드롭다운은 표 상자(.gridwrap)가 overflow 라 잘리므로 body 에 position:fixed 로 띄운다. */
var _extItems=[], _pinRow=-1, _pinList=[], _pinIdx=-1, _pinDrop=null;
function _pinHit(q){ return function(x){ return String(x==null?'':x).toLowerCase().indexOf(q)>=0; }; }
function pinCands(q){
  var out=[], seen={}, idx={};
  for(var a=0;a<_prods.length;a++){ if(_prods[a].prodCd!=null) idx[String(_prods[a].prodCd)]=a; }
  /* ⓐ 서브코드 — 사용자가 친 그 코드가 정확히 걸린 줄이라 맨 위에 둔다 */
  for(var j=0;j<_extItems.length && out.length<12;j++){ var e=_extItems[j];
    if(!e || !e.prodCd || !e.extItemCd || String(e.extItemCd)===String(e.prodCd)) continue;
    if(![e.extItemCd, e.extItemNm].some(_pinHit(q))) continue;
    var pi=idx[String(e.prodCd)]; if(pi==null) continue;                  // 주코드가 마스터에 없으면 담을 수 없다
    var key='S'+e.extItemCd+'>'+e.prodCd; if(seen[key]) continue; seen[key]=1;
    out.push({ pi:pi, viaSub:String(e.extItemCd) }); }
  /* ⓑ 상품마스터 */
  for(var i=0;i<_prods.length && out.length<12;i++){ var p=_prods[i]; if(!p.prodCd) continue;
    if(![p.prodCd, p.prodNm, p.spec].some(_pinHit(q))) continue;
    if(seen['M'+p.prodCd]) continue; seen['M'+p.prodCd]=1;
    var pm=prodMain(i);                                                    // 서브코드 상품이면 주코드로 (2026-10-02)
    if(pm.viaSub){ var mk='S'+pm.viaSub+'>'+_prods[pm.pi].prodCd; if(seen[mk]) continue; seen[mk]=1; out.push({ pi:pm.pi, viaSub:pm.viaSub }); }
    else out.push({ pi:i }); }
  return out; }
function pinInput(inp){ _pinRow=+inp.dataset.r; var q=String(inp.value||'').trim().toLowerCase();
  if(!q){ pinClose(); return; }
  _pinList=pinCands(q); _pinIdx=_pinList.length?0:-1; pinDraw(inp); }
function pinDraw(inp){
  if(!_pinDrop){ _pinDrop=document.createElement('div');
    _pinDrop.style.cssText='position:fixed;z-index:400;background:#fff;border:1px solid #cfd8e3;border-radius:8px;box-shadow:0 10px 30px rgba(0,0,0,.18);font-size:12.5px;max-height:260px;overflow:auto';
    document.body.appendChild(_pinDrop); }
  if(!_pinList.length){ pinClose(); return; }
  var rc=inp.getBoundingClientRect();
  _pinDrop.style.left=rc.left+'px'; _pinDrop.style.top=(rc.bottom+2)+'px'; _pinDrop.style.minWidth=Math.max(420, rc.width)+'px';
  _pinDrop.innerHTML=_pinList.map(function(it,k){ var p=_prods[it.pi]||{}, on=(k===_pinIdx);
    var badge=it.viaSub ? '<span style="flex:0 0 auto;padding:0 5px;border-radius:8px;background:#fdecea;color:#c0392b;font-size:11px;font-weight:800">서브 '+esc(it.viaSub)+' →</span>' : '';
    return '<div onmousedown="pinPickMd(event,'+k+')" style="display:flex;gap:8px;padding:6px 10px;cursor:pointer;white-space:nowrap;'+(on?'background:#e9f4f1;':(it.viaSub?'background:#fffaf9;':''))+'">'
      + badge
      + '<b style="min-width:100px;color:#137a6c">'+esc(p.prodCd)+'</b>'
      + '<span style="flex:1;text-align:left;color:#1f2a37">'+esc(p.prodNm)+'</span>'
      + '<span style="min-width:96px;color:#8a97a4">'+esc(p.spec||'')+'</span>'
      + '<span style="min-width:40px;text-align:right;color:#8a97a4">['+fmtQ(p.packQty||1)+']</span>'
      + '<span style="min-width:66px;text-align:right;color:#37475a">'+(p.inPrice!=null&&p.inPrice!==''?fmt(p.inPrice):'')+'</span>'
      + '</div>'; }).join('');
  _pinDrop.style.display='block'; }
function pinKey(inp, e){
  if(e.key==='ArrowDown'){ e.preventDefault(); if(_pinList.length){ _pinIdx=Math.min(_pinList.length-1,_pinIdx+1); pinDraw(inp); } }
  else if(e.key==='ArrowUp'){ e.preventDefault(); if(_pinList.length){ _pinIdx=Math.max(0,_pinIdx-1); pinDraw(inp); } }
  else if(e.key==='Enter'){ e.preventDefault();
    if(_pinList.length && _pinIdx>=0) pinPick(_pinIdx);
    else { var q=inp.value||''; pinClose(); prodOpen(+inp.dataset.r); if(q){ document.getElementById('prodQ').value=q; prodRender(); } } }   // 후보가 없으면 팝업으로
  else if(e.key==='Escape'){ pinClose(); } }
function pinPickMd(e, k){ e.preventDefault(); pinPick(k); }
function pinPick(k){ var it=_pinList[k], row=_pinRow; pinClose(); if(!it) return;
  var o=_rows[row], p=_prods[it.pi]; if(!o || !p) return;
  prodFill(o,p); render(); prodFocusRow(row);                              // 담은 뒤 커서는 BOX
  if(it.viaSub && window._toast) _toast('서브코드 '+it.viaSub+' → 주코드 '+p.prodCd+' 로 담았습니다.','ok'); }
function pinClose(){ if(_pinDrop) _pinDrop.style.display='none'; _pinList=[]; _pinIdx=-1; }
function pinBlur(){ setTimeout(pinClose, 150); }

/* ── 머리 ── */
/* ══════════════ 💬 카톡 주문 가져오기 (2026-11-05 — 판매등록 ktParse 의 축소판) ══════════════
   · 「이름--수량」·「이름~~2」·「이름:2」(단위 없으면 박스), 「이름 2박스」·「이름 10개」, 「이름 2」(줄 끝 숫자 = 박스) 를 읽는다. 한 줄에 여러 품목이 이어 와도 가른다.
   · 첫 품목 앞 머리말(두 칸 이상 띄움 · 매입처 마스터에 있는 이름 · 줄머리 *·• 기호)은 거래처로 본다 → 발주서 머리 거래처가 비어 있으면 넣는다.
   · 우리 상품 추정 : 매칭코드(_extItems 의 거래처 품명·코드) → 상품마스터 상품명·규격·코드. 확정이 아니라 추정 — 상태색으로 알린다.
   · 담기 = prodFill(단가 = 상품마스터 매입가) + BOX·EA 그대로. 원문은 비고에 「카톡 …」 로 남긴다. 저장은 [💾 발주서 저장]. */
var _kt={ rows:[], seq:0, prodTarget:null, ven:null };
var KT_UNIT_SRC='(\\d[\\d,]*(?:\\.\\d+)?)\\s*(박스|BOX|Box|box|개|EA|Ea|ea|세트|병|팩|장|롤|봉|매|묶음|캔)(?![가-힣A-Za-z])';
var KT_QTY_RE=new RegExp(KT_UNIT_SRC), KT_QTY_ALL=new RegExp(KT_UNIT_SRC,'g');
var KT_DASH_ALL=/([-‐‑–—―~〜=:：]+)\s*(\d+(?:\.\d+)?)\s*(박스|BOX|Box|box|개|EA|Ea|ea|세트|병|팩|장|롤|봉|매|묶음|캔)?(?![\d가-힣A-Za-z])/g;
var KT_TIME_RE=/^(오전|오후)\s*\d{1,2}:\d{2}$/, KT_PC_RE=/^\[(.+?)\]\s*\[(오전|오후)\s*\d{1,2}:\d{2}\]\s*(.*)$/, KT_MOB_RE=/^(\d{4})\.\s*(\d{1,2})\.\s*(\d{1,2})\.\s*(오전|오후)\s*\d{1,2}:\d{2},\s*(.+?)\s*:\s*(.*)$/;
var KT_SKIP_RE=/^(네|넵|예|ㅇㅇ|응|알겠습니다|알겠어요|감사합니다|감사해요|고마워|고맙습니다|ok|OK|확인|확인했습니다|수고하세요|수고|넹|ㄳ|ㄱㅅ)[.!~ ]*$/;
var KT_VERB_RE=/(합니다|습니다|해주세요|해 주세요|하세요|주세요|드립니다|입니다|부탁|발주|주문)/, KT_PHONE_RE=/01[016789]-?\d{3,4}-?\d{4}/;
function ktNorm(s){ return String(s==null?'':s).toLowerCase().replace(/\(주\)|㈜|주식회사/g,'').replace(/[\s\-_·.,()\[\]\/]/g,''); }
function ktUnit(u){ u=String(u||''); if(/^box$/i.test(u)) return '박스'; if(/^ea$/i.test(u)) return '개'; return u||'개'; }
function ktRowById(id){ for(var i=0;i<_kt.rows.length;i++){ if(_kt.rows[i].id===id) return _kt.rows[i]; } return null; }
function ktFindVen(nm){ var k=ktNorm(nm); if(!k) return null; var best=null;
  _vendors.forEach(function(v){ [v.vendorNm, v.fullNm, v.alias].forEach(function(c){ c=ktNorm(c); if(!c) return; var sc=(c===k)?3:((k.length>2&&(c.indexOf(k)>=0||k.indexOf(c)>=0))?2:0); if(sc&&(!best||sc>best.sc)) best={v:v,sc:sc}; }); });
  return best?best.v:null; }
function ktDashHits(bare){ var out=[], m; KT_DASH_ALL.lastIndex=0;
  while((m=KT_DASH_ALL.exec(bare))){ if(m[1].length<2){ var prev=bare.slice(0,m.index).replace(/\s+$/,'').slice(-1); if(!/[가-힣)\]]/.test(prev)||m[2].length>3) continue; } out.push({at:m.index,end:m.index+m[0].length,q:m[2],u:(m[3]||'박스'),tok:m[0].trim()}); }
  if(!out.length && !KT_PHONE_RE.test(bare) && !KT_VERB_RE.test(bare)){ var t=/\s(\d{1,3}(?:\.\d+)?)\s*$/.exec(bare); if(t && /[가-힣A-Za-z)\]]/.test(bare.slice(0,t.index))) out.push({at:t.index,end:bare.length,q:t[1],u:'박스',tok:' '+t[1]}); }
  return out; }
function ktOpen(){ var pop=document.getElementById('poKtPop'); pop.classList.add('on'); loadMasters(); try{ var p=JSON.parse(localStorage.getItem('konetPoKtPos')||'null'); if(p&&p.l){ pop.style.left=p.l; pop.style.top=p.t; } var r=pop.getBoundingClientRect(); if(r.left>window.innerWidth-200||r.top>window.innerHeight-100){ pop.style.left='46vw'; pop.style.top='3vh'; } }catch(e){} setTimeout(function(){ document.getElementById('ktText').focus(); },0); }
function ktClose(){ document.getElementById('poKtPop').classList.remove('on'); _kt.prodTarget=null; }
function ktKeep(){ try{ localStorage.setItem('konetPoKtText', document.getElementById('ktText').value); }catch(e){} }
function ktReset(){ _kt.rows=[]; _kt.seq=0; _kt.ven=null; document.getElementById('ktText').value=''; ktKeep(); ktRender(); }
(function ktDrag(){ var hd=document.getElementById('ktHd'), pop=document.getElementById('poKtPop'); if(!hd||!pop) return; var sx=0,sy=0,ox=0,oy=0,on=false;
  hd.addEventListener('mousedown', function(e){ if(e.button!==0||e.target.closest('button,input,select,span[onclick]')) return; var r=pop.getBoundingClientRect(); sx=e.clientX; sy=e.clientY; ox=r.left; oy=r.top; on=true; e.preventDefault(); });
  document.addEventListener('mousemove', function(e){ if(!on) return; pop.style.left=Math.max(0,Math.min(window.innerWidth-120,ox+e.clientX-sx))+'px'; pop.style.top=Math.max(0,Math.min(window.innerHeight-60,oy+e.clientY-sy))+'px'; });
  document.addEventListener('mouseup', function(){ if(!on) return; on=false; try{ localStorage.setItem('konetPoKtPos', JSON.stringify({l:pop.style.left,t:pop.style.top})); }catch(e){} });
  try{ var t=localStorage.getItem('konetPoKtText'); if(t) document.getElementById('ktText').value=t; }catch(e){} })();
function ktParseGo(){ var t=document.getElementById('ktText'), all=t.value; if(!all.trim()){ toast('카톡 글을 붙여넣고 [분류]를 누르세요.','⚠️'); t.focus(); return; }
  var add=ktParse(all), have={}; var key=function(r){ return (r.raw||'')+'|'+(r.name||''); };
  _kt.rows.forEach(function(r){ have[key(r)]=1; }); add=add.filter(function(r){ var k=key(r); if(have[k]) return false; have[k]=1; return true; });
  _kt.rows=_kt.rows.concat(add); ktRender();
  if(!add.length && _kt.rows.length) toast('이 글은 이미 분류되어 있습니다.'); if(!_kt.rows.length) toast('읽을 내용이 없습니다. 카톡 글을 붙여넣고 다시 눌러 주세요.','⚠️'); }
function ktParse(text){
  var lines=String(text||'').replace(/\r/g,'').split(/\n|\s\/\s|\s\|\s/), rows=[];
  function push(r){ r.id=++_kt.seq; rows.push(r); return r; }
  function item(raw, name, qtyS, unit, tail){ var set=/세트/.test(tail||'')||/세트$/.test(name||''); name=String(name||'').replace(/세트$/,'').replace(/[\-:：x×*]+$/,'').trim(); if(!name) return;
    var r=push({ t:'item', raw:raw, name:name, qty:n(qtyS), unit:ktUnit(unit), set:set, note:String(tail||'').replace(/세트/g,'').replace(/^[\s\-,·]+/,'').trim(), chk:true, prodCd:'', prodNm:'', prodSeq:null, st:'none', box:0, ea:0, alt:0 });
    r.box=(r.unit==='박스')?r.qty:0; r.ea=(r.unit==='박스')?0:r.qty; ktSuggest(r); }
  function head(raw, nm){ var v=ktFindVen(nm); if(v && !_kt.ven) _kt.ven=v; push({ t:'biz', raw:raw, name:nm, venCd:v?v.vendorCd:'', venNm:v?v.vendorNm:'' }); }
  lines.forEach(function(rawLine){ var s=rawLine.replace(/ /g,' ').trim(), m; if(!s) return;
    if((m=KT_MOB_RE.exec(s))){ s=m[6].trim(); if(!s) return; } else if((m=KT_PC_RE.exec(s))){ s=m[3].trim(); if(!s) return; }
    if(KT_TIME_RE.test(s)||KT_SKIP_RE.test(s)) return;
    var mk=(/^[*•·\-▪■●◆○◇※#>]/.exec(s)||[''])[0], bare=s.replace(/^[\s*•·\-▪■●◆○◇※#>]+/,'').trim(); if(!bare) return;
    var hasQty=KT_QTY_RE.test(bare), dh=ktDashHits(bare);
    if(dh.length>=2 || (dh.length===1 && !hasQty)){ var pos=0;
      dh.forEach(function(h,i){ var nm=bare.slice(pos,h.at).replace(/[,，·\s]+$/,'').replace(/^[,，·\s]+/,''); pos=h.end;
        if(i===0){ var hd='', gap=/^(\S.*?)\s{2,}(\S.*)$/.exec(nm); if(gap){ hd=gap[1]; nm=gap[2]; }
          else if(/\s/.test(nm)){ var sp=nm.lastIndexOf(' '), h1=nm.slice(0,sp).trim(); if(ktFindVen(h1)||(dh.length>=2&&mk)){ hd=h1; nm=nm.slice(sp+1); } }
          if(hd) head(mk+hd, hd); }
        if(nm) item(nm+h.tok, nm, h.q, h.u, ''); });
      return; }
    if(hasQty){ var all=bare.match(KT_QTY_ALL), last=all[all.length-1], at=bare.lastIndexOf(last), q=KT_QTY_RE.exec(last); item(s, bare.slice(0,at), q[1], q[2], bare.slice(at+last.length)); return; }
    var v=ktFindVen(bare), bizLike=bare.length<=22 && !/\d{2,}/.test(bare) && !KT_VERB_RE.test(bare) && !KT_PHONE_RE.test(bare);
    if(v || bizLike){ head(s, bare); return; }
    push({ t:'etc', raw:s }); });
  return rows; }
function ktSuggest(r){ var k=ktNorm(r.name); if(!k) return; var best=null;
  (_extItems||[]).forEach(function(e){ if(!e.prodCd) return; var c1=ktNorm(e.extItemNm), c2=ktNorm(e.extItemCd); var h=(c1===k||c2===k)?2:((k.length>1&&((c1&&c1.indexOf(k)>=0)||(c2&&c2.indexOf(k)>=0)||(c1&&c1.length>1&&k.indexOf(c1)>=0)))?1:0); if(h&&(!best||h>best.h)) best={e:e,h:h}; });
  if(best){ var p=_prodByCd[String(best.e.prodCd)]; if(p){ ktSetProd(r, p, best.h===2?'매칭':'추정'); r.extCd=best.e.extItemCd; return; } }
  var hits=_prods.filter(function(p){ return ktNorm(p.prodCd)===k || (k.length>1 && (ktNorm(p.prodNm).indexOf(k)>=0 || ktNorm(p.spec).indexOf(k)>=0)); });
  if(!hits.length && /\(/.test(r.name||'')){ var hd=ktNorm(String(r.name).split('(')[0]); if(hd&&hd!==k) hits=_prods.filter(function(p){ return ktNorm(p.prodNm).indexOf(hd)>=0; }); }
  if(hits.length){ ktSetProd(r, hits[0], '추정'); r.alt=hits.length-1; } }
function ktSetProd(r, p, st){ r.prodCd=p.prodCd; r.prodNm=p.prodNm||''; r.prodSeq=p.prodSeq; r.spec=p.spec||''; r.packQty=n(p.packQty)||1; r.unitPrice=n(p.inPrice); r.st=st||'선택'; r.alt=0; r.extCd=null; }
function ktAmt(r){ return Math.round((n(r.box)*(n(r.packQty)||1)+n(r.ea))*n(r.unitPrice)); }
function ktProdOpen(id){ var r=ktRowById(id); if(!r) return; _kt.prodTarget=id; _prodRow=-1; _prodSel=[]; document.getElementById('prodPop').classList.add('on'); var q=document.getElementById('prodQ'); q.value=r.name||''; prodRender(); setTimeout(function(){ q.focus(); q.select(); },0); }
function ktEdit(id,k,v){ var r=ktRowById(id); if(!r) return; if(k==='chk'){ r.chk=!!v; ktCnt(); return; } if(k==='box'||k==='ea'){ r[k]=n(v); var a=document.getElementById('ktA'+id); if(a) a.textContent=fmt(ktAmt(r)); return; } r[k]=v; }
function ktDel(id){ _kt.rows=_kt.rows.filter(function(r){ return r.id!==id; }); ktRender(); }
function ktChkAll(on){ _kt.rows.forEach(function(r){ if(r.t==='item') r.chk=!!on; }); ktRender(); }
function ktStBadge(r){ if(!r.prodCd) return '<span class="kt-st no">미연결</span>'; if(r.st==='매칭') return '<span class="kt-st ok" title="매칭코드와 정확히 같음">매칭</span>'; if(r.st==='선택') return '<span class="kt-st pk">선택</span>'; return '<span class="kt-st gs" title="이름이 비슷해 추정만 했습니다 — 맞는지 확인'+(r.alt?' (다른 후보 '+r.alt+')':'')+'">추정'+(r.alt?'+'+r.alt:'')+'</span>'; }
function ktRender(){ var b=document.getElementById('ktBody'), bar=document.getElementById('ktBar'), h='', no=0;
  var items=_kt.rows.filter(function(r){ return r.t==='item'; });
  if(!_kt.rows.length){ b.innerHTML='<tr><td colspan="13" style="color:#8a97a4;padding:14px;text-align:center">위에 카톡 글을 붙여넣고 [🔍 분류]를 누르세요.</td></tr>'; bar.innerHTML=''; ktCnt(); return; }
  var headVen=document.getElementById('venNm').dataset.cd||'', headNm=document.getElementById('venNm').value||'';
  bar.innerHTML='<span>🏢 거래처 : <b>'+(_kt.ven?esc(_kt.ven.vendorNm)+' <span style="font-weight:400;color:#5a6b7a">[카톡 글에서 읽음]</span>':(headVen?esc(headNm)+' <span style="font-weight:400;color:#5a6b7a">[발주서 머리]</span>':'<span style="color:#a6241c">없음 — 발주서 머리에서 [거래처]를 고르세요</span>'))+'</b></span>'
    +'<span style="color:#37475a">품목 '+items.length+'줄</span>'
    +'<span style="margin-left:auto"><button class="btn teal" style="height:26px;padding:0 10px;font-size:12.5px" onclick="ktApply()" title="체크된 품목을 발주서 명세에 담습니다 — 거기서 확인·수정한 뒤 [💾 발주서 저장]">→ 발주서로</button></span>';
  _kt.rows.forEach(function(r){
    if(r.t==='biz'){ h+='<tr class="ke"><td></td><td></td><td colspan="11">🏢 '+esc(r.raw)+(r.venCd?' <span style="color:#0b5349">→ 매입처 '+esc(r.venNm)+' ['+esc(r.venCd)+']</span>':' <span style="color:#a6241c">— 매입처 마스터에 없는 이름(발주서 머리 거래처로 담깁니다)</span>')+'</td></tr>'; return; }
    if(r.t==='etc'){ h+='<tr class="ke"><td></td><td></td><td colspan="10">'+esc(r.raw)+'</td><td><span style="cursor:pointer;color:#c0392b" onclick="ktDel('+r.id+')">✖</span></td></tr>'; return; }
    h+='<tr><td><input type="checkbox" '+(r.chk?'checked':'')+' onchange="ktEdit('+r.id+',\'chk\',this.checked)"></td><td style="color:#8a97a4">'+(++no)+'</td>'
      +'<td class="raw" title="'+esc(r.raw)+'">'+esc(r.raw)+'</td><td title="'+esc(r.name)+'">'+esc(r.name)+'</td>'
      +'<td><span class="kt-prod" onclick="ktProdOpen('+r.id+')" title="눌러서 상품 선택 팝업 — 읽은 품목명이 검색어로 들어갑니다">'+(r.prodCd?('<b>'+esc(r.prodCd)+'</b> '+esc(r.prodNm)):'<span style="color:#a6241c">상품 고르기…</span>')+'</span>'+(r.extCd?' <span style="font-size:11px;color:#274b8f" title="매칭코드">🔖'+esc(r.extCd)+'</span>':'')+'</td>'
      +'<td>'+ktStBadge(r)+'</td><td style="text-align:right;color:#5a6b7a">'+(r.prodCd?n(r.packQty||1):'')+'</td>'
      +'<td><input type="number" style="width:50px;text-align:right" value="'+n(r.box)+'" oninput="ktEdit('+r.id+',\'box\',this.value)" title="원문 : '+n(r.qty)+' '+esc(r.unit)+'"></td>'
      +'<td><input type="number" style="width:50px;text-align:right" value="'+n(r.ea)+'" oninput="ktEdit('+r.id+',\'ea\',this.value)"></td>'
      +'<td style="text-align:right">'+(r.prodCd?fmt(r.unitPrice):'')+'</td><td id="ktA'+r.id+'" style="text-align:right;font-weight:700">'+(r.prodCd?fmt(ktAmt(r)):'')+'</td>'
      +'<td><input type="text" style="width:100%;min-width:120px" value="'+esc(r.note||'')+'" oninput="ktEdit('+r.id+',\'note\',this.value)"></td>'
      +'<td><span style="cursor:pointer;color:#c0392b" onclick="ktDel('+r.id+')">✖</span></td></tr>'; });
  b.innerHTML=h; ktCnt(); }
function ktCnt(){ var it=_kt.rows.filter(function(r){ return r.t==='item'; }), chk=it.filter(function(r){ return r.chk; }), ok=chk.filter(function(r){ return r.prodCd; });
  document.getElementById('ktCnt').textContent=_kt.rows.length?('품목 '+it.length+'줄 · 체크 '+chk.length+' (연결 '+ok.length+' / 미연결 '+(chk.length-ok.length)+')'):'';
  var all=document.getElementById('ktChkAll'); if(all) all.checked=it.length>0&&chk.length===it.length; }
function ktApply(){ var items=_kt.rows.filter(function(r){ return r.t==='item'&&r.chk; });
  if(!items.length){ toast('담을 줄을 체크하세요.','⚠️'); return; }
  var miss=items.filter(function(r){ return !r.prodCd; }); if(miss.length){ toast('<b>상품이 연결되지 않은 줄 '+miss.length+'개</b>가 있습니다.<br>상품 칸을 눌러 고르거나 체크를 해제하세요.','⚠️'); return; }
  var vn=document.getElementById('venNm'); if(_kt.ven && !(vn.dataset.cd||'')) venPick(_kt.ven.vendorCd, _kt.ven.vendorNm);
  _rows=_rows.filter(function(o){ return o.prodCd; }); var cnt=0;
  items.forEach(function(r){ var p=_prodByCd[String(r.prodCd)]; if(!p) return; var o=emptyRow(); o.boxQty=n(r.box); o.eaQty=n(r.ea); prodFill(o,p); if(!n(o.boxQty)&&!n(o.eaQty)) o.eaQty=1;
    o.remark=('카톡 '+(r.raw||'')+(r.set?' [세트]':'')+(r.note?' · '+r.note:'')).slice(0,200); calcRow(o); _rows.push(o); cnt++; });
  ensureTail(); render(); poDupFlush();
  _kt.rows=_kt.rows.filter(function(r){ return !(r.t==='item'&&r.chk&&r.prodCd); }); ktRender();
  toast('품목 <b>'+cnt+'줄</b>을 발주서 명세에 담았습니다.<br><span style="font-size:12.5px;color:#3d4d5c">수량·단가를 확인한 뒤 [💾 발주서 저장]을 누르세요.</span>','✅');
  var gw=document.getElementById('poGridWrap'); if(gw&&gw.scrollIntoView) gw.scrollIntoView({behavior:'smooth',block:'nearest'}); }
/* ══════════════ 🔎 품목 발주이력 (2026-11-05 · 3판 = 별도 창 없이 하단 목록 자리에) ══════════════
   목록 도구줄 「품목」 칸에 코드·상품명을 치고 고르면 /mangr/poHistByProd.do 로 그 품목이 든 발주서 줄 전부(날짜 무관, 최근 500줄)를 받아
   하단 목록을 「거래처 줄(위) → 그 거래처에 낸 발주 줄(아래, 날짜 역순)」로 바꿔 그린다. 줄 클릭 = 그 발주서 열기. [리스트 조회]·칸 비우기 = 보통 목록으로.
   품목 후보는 상품마스터(_prods)에서 코드·상품명·규격으로(서버 안 부름). 명세 줄의 「최근발주」 칸 🔎 로도 바로 연다 */
var _ph={ cd:'', list:[], idx:-1, mode:false, thead0:null };
function phOpen(cd){
  var q=document.getElementById('phQ');
  if(cd){ var p=_prodByCd[String(cd)]; _ph.cd=String(cd); q.value=p?(p.prodCd+' '+(p.prodNm||'')):String(cd); phLoad(); return; }
  var lw=document.getElementById('poListWrap'); if(lw&&lw.scrollIntoView) lw.scrollIntoView({behavior:'smooth',block:'center'});
  setTimeout(function(){ q.focus(); q.select(); },150);
}
function phHide(){ var l=document.getElementById('phList'); l.style.display='none'; _ph.idx=-1; }
function phSuggest(){
  var q=(document.getElementById('phQ').value||'').trim().toLowerCase(), l=document.getElementById('phList'); _ph.cd=''; _ph.list=[];
  if(!q){ phHide(); return; }   /* 비워도 목록은 그대로 — [리스트 조회]를 눌러야 보통 목록으로 (2026-11-05) */
  for(var i=0;i<_prods.length && _ph.list.length<40;i++){ var p=_prods[i]; var hay=(String(p.prodCd)+' '+(p.prodNm||'')+' '+(p.spec||'')).toLowerCase(); if(hay.indexOf(q)>=0) _ph.list.push(p); }
  /* 코드를 그대로 쳤으면 고르지 않아도 바로 조회 (2026-11-05 「품목코드만 쳐도 나오게」) — 0.4초 뒤. 중지 품목처럼 후보에 없는 코드도 Enter 로 조회된다 */
  var exact=_prodByCd[document.getElementById('phQ').value.trim()];
  if(exact){ _ph.cd=String(exact.prodCd); clearTimeout(_ph.tm); _ph.tm=setTimeout(function(){ if(_ph.cd===String(exact.prodCd)){ phHide(); phLoad(); } }, 400); }
  if(!_ph.list.length){ l.innerHTML='<div style="color:#8a97a4;cursor:default">후보 없음 — Enter 를 누르면 친 코드로 조회합니다</div>'; l.style.display='block'; return; }
  l.innerHTML=_ph.list.map(function(p,i){ return '<div data-i="'+i+'" onmousedown="phPick('+i+')"><b>'+esc(p.prodCd)+'</b> '+esc(p.prodNm||'')+(p.spec?' <span class="dim">'+esc(p.spec)+'</span>':'')+'</div>'; }).join('');
  l.style.display='block'; _ph.idx=-1;
}
function phKey(e){
  var l=document.getElementById('phList'), on=l.style.display==='block';
  if(e.key==='ArrowDown'||e.key==='ArrowUp'){ if(!on) return; e.preventDefault(); var nI=_ph.idx+(e.key==='ArrowDown'?1:-1); if(nI<0) nI=_ph.list.length-1; if(nI>=_ph.list.length) nI=0; _ph.idx=nI;
    Array.prototype.forEach.call(l.children, function(d,i){ d.classList.toggle('sel', i===nI); }); var sel=l.children[nI]; if(sel&&sel.scrollIntoView) sel.scrollIntoView({block:'nearest'}); return; }
  if(e.key==='Enter'){ e.preventDefault(); if(on && _ph.list.length) phPick(_ph.idx>=0?_ph.idx:0); else if(_ph.cd) phLoad(); else { var q=(document.getElementById('phQ').value||'').trim().split(' ')[0]; if(q.length>=4){ _ph.cd=q; phHide(); phLoad(); } } return; }
  if(e.key==='Escape'){ phHide(); }
}
function phPick(i){ var p=_ph.list[i]; if(!p) return; _ph.cd=String(p.prodCd); document.getElementById('phQ').value=p.prodCd+' '+(p.prodNm||''); phHide(); phLoad(); }
/* 목록 머리글 바꾸기·되돌리기 — 처음 머리글을 기억해 두고 품목 모드에서만 바꾼다 */
function phHead(on){ var tb=document.getElementById('lbody').parentNode, th=tb.tHead; if(!th) return; if(_ph.thead0==null) _ph.thead0=th.innerHTML;
  if(on) th.innerHTML='<tr><th>발주일자</th><th>번호</th><th>거래처 / 상품명(발주서에 적힌 것)</th><th>담당</th><th>입수</th><th>BOX</th><th>EA</th><th>수량</th><th>단가</th><th>공급가</th><th title="입고된 수량 / 잔량 (마감 표시)">입고/잔량</th><th>매입전환</th><th>비고</th></tr>';
  else th.innerHTML=_ph.thead0; }
function phExit(){ if(!_ph.mode) return; _ph.mode=false; _ph.cd=''; document.getElementById('phQ').value=''; phHead(false); }
function phLoad(){
  var b=document.getElementById('lbody'), cnt=document.getElementById('cnt');
  if(!_ph.cd){ toast('품목을 고르세요 — 코드나 상품명을 치면 후보가 뜹니다.','⚠️'); return; }
  var p=_prodByCd[_ph.cd]||{}; _ph.mode=true; phHead(true);
  cnt.innerHTML='<b>'+esc(_ph.cd)+'</b> '+esc(p.prodNm||'')+' <span class="dim">조회 중…</span>';
  b.innerHTML='<tr><td colspan="13" class="empty">조회 중…</td></tr>';
  post('/mangr/poHistByProd.do','prodCd='+encodeURIComponent(_ph.cd)+'&frDt=&toDt=').then(function(r){ return r.json(); }).then(function(j){
    if(!_ph.mode) return;
    var rows=(j&&j.data)||[], h='', tq=0, ta=0, groups=[], gmap={};
    rows.forEach(function(o){ var k=String(o.vendorCd||'')+'|'+(o.vendorNm||''); var g=gmap[k]; if(!g){ g=gmap[k]={ nm:o.vendorNm||'(거래처 없음)', cd:o.vendorCd||'', rows:[], qty:0, amt:0, last:'' }; groups.push(g); } g.rows.push(o); g.qty+=n(o.qty); g.amt+=n(o.supplyAmt); if(String(o.poDt||'')>g.last) g.last=String(o.poDt||''); tq+=n(o.qty); ta+=n(o.supplyAmt); });
    groups.forEach(function(g){
      h+='<tr class="phv"><td colspan="13">🏢 '+esc(g.nm)+(g.cd?' <span style="font-weight:400;color:#5a6b7a">['+esc(g.cd)+']</span>':'')+' <span style="font-weight:400;color:#37475a;margin-left:10px">발주 '+g.rows.length+'건 · 수량 '+fmtQ(g.qty)+' · 공급가 '+fmt(g.amt)+' · 최근 '+d8(g.last)+'</span></td></tr>';
      g.rows.forEach(function(o){ var rem=n(o.remainQty), open=(rem>0 && o.closeYn!=='Y');
        h+='<tr class="phi" data-seq="'+o.poSeq+'" onclick="poOpen('+o.poSeq+')" title="누르면 이 발주서를 엽니다"><td>'+d8(o.poDt)+'</td><td>'+esc(o.poNo)+'</td><td class="l" style="white-space:normal;color:#37475a">'+esc(o.prodNm||'')+'</td><td>'+esc(o.mgrNm||'')+'</td>'
          +'<td class="r">'+fmtQ(o.packQty)+'</td><td class="r">'+fmtQ(o.boxQty)+'</td><td class="r">'+fmtQ(o.eaQty)+'</td><td class="r"><b>'+fmtQ(o.qty)+'</b></td><td class="r">'+fmt(o.unitPrice)+'</td><td class="r">'+fmt(o.supplyAmt)+'</td>'
          +'<td class="r'+(open?' rem':'')+'">'+fmtQ(o.inQty)+' / '+fmtQ(rem)+(o.closeYn==='Y'?' <span class="dim">(마감)</span>':'')+'</td><td>'+(o.purchSeq?'전환':'<span class="dim">미전환</span>')+'</td><td class="l" style="color:#5a6b7a">'+esc(o.remark||'')+'</td></tr>'; });
    });
    if(!rows.length) h='<tr><td colspan="13" class="empty">이 품목이 든 발주서가 없습니다.</td></tr>';
    b.innerHTML=h;
    cnt.innerHTML='🔎 <b>'+esc(_ph.cd)+'</b> '+esc(p.prodNm||'')+' · 거래처 <b>'+groups.length+'곳</b> · 발주 '+rows.length+'건 · 수량 '+fmtQ(tq)+' · 공급가 '+fmt(ta)+(rows.length>=500?' <span style="color:#a6241c">(최근 500줄까지만)</span>':'')+' <span class="dim">— 날짜 무관 · [리스트 조회]로 돌아갑니다</span>';
    var lw=document.getElementById('poListWrap'); if(lw&&lw.scrollIntoView) lw.scrollIntoView({behavior:'smooth',block:'nearest'});
  }).catch(function(e){ b.innerHTML='<tr><td colspan="13" class="empty" style="color:#c0392b">조회 실패 — '+esc(e.message)+'</td></tr>'; });
}
/* 전표 상태 꼬리표 — kind : 'new'(저장하면 새로 등록) · 'edit'(저장하면 그 전표가 바뀐다). txt = 뒤에 붙일 말(일자 / 번호 등) */
function poStatSet(kind, txt){ var el=document.getElementById('stat'); if(!el) return; var ed=(kind==='edit');
  /* 'edit' = 아무것도 안 보인다 (2026-12-24 사용자 「기존수정중 … 내용 제거」 → 「발주서 회색 글도 제거」) — 어느 발주서인지는 위 번호 칸·아래 목록의 선택 줄이 말한다 */
  if(ed){ el.className='trx-st'; el.textContent=''; el.title=''; return; }   /* 회색 글(발주서 일자 - 번호 · 공유 N회 …)도 뺐다 — 사용자 「발주서 회색 글도 제거」(2026-12-24). 공유 횟수는 아래 목록 「카톡 공유」 칸·[전송이력]에 있다 */
  el.className='trx-st new'; el.textContent='🆕 신규 발주서'+(txt?' — '+txt:''); el.title='새 발주서입니다 — [저장]하면 새로 등록됩니다'; }
function poNew(){ _cur=null; _rows=[]; _reqPend=[]; document.getElementById('dlvTo').value=''; poWhSet('',''); document.getElementById('poDt').value=today(); document.getElementById('mgrNm').value='${sessionScope.s_user_nm}'; venPick('',''); document.getElementById('remark').value=''; document.getElementById('poNo').value=''; document.getElementById('dueDt').value=''; dueTagPaint(); poDtChanged(); render(); setButtons(); poCvStat(); poStatSet('new', ''); }
/* ── 입고예정일 (2026-12-08) ──
   dueDiff  = 오늘부터 예정일까지 날수(음수 = 지남) · 날짜가 아니면 null
   dueBadge = D-n 꼬리표 글 — 3일 안쪽 주황 · 오늘·지남 빨강 · 그보다 멀면 회색
   dueCell  = 목록 「입고예정」 칸 : 덜 들어온 발주서만 꼬리표를 붙인다(다 들어왔으면 날짜만 흐리게) */
function dueDiff(d){ d=String(d||'').replace(/[^0-9]/g,''); if(d.length!==8) return null;
  var a=new Date(+d.slice(0,4), +d.slice(4,6)-1, +d.slice(6,8)), t=new Date(); t=new Date(t.getFullYear(), t.getMonth(), t.getDate()); return Math.round((a-t)/86400000); }
function dueBadge(df){ if(df==null) return '';
  var txt=(df<0)?(Math.abs(df)+'일 지남'):(df===0?'오늘':('D-'+df)), st=(df<=0)?'background:#fde8e8;color:#a12b2b':(df<=3?'background:#fff1dc;color:#9a4b00':'background:#eef1f4;color:#5a6b7a');
  return '<span style="display:inline-block;padding:0 7px;border-radius:9px;font-size:11.5px;font-weight:800;'+st+'">'+txt+'</span>'; }
function dueOpen(o){ var ln=n(o.lineCnt); return !ln || n(o.remainSum)>0; }   /* 아직 덜 들어옴(줄 수를 모르면 열린 것으로) */
function dueCell(o){ var hd=String(o.dueDt||'').replace(/[^0-9]/g,''), nx=String(o.dueNext||'').replace(/[^0-9]/g,''), kinds=n(o.dueKinds);
  /* 줄에 예정일을 따로 적은 발주서(2026-12-09) — 서버가 dueNext(덜 들어온 줄의 가장 빠른 예정일)·dueKinds(가짓수)를 준다. 없으면 종전대로 머리 예정일 */
  var d=(nx.length===8)?nx:hd; if(d.length!==8) return '<td></td>';
  var md=d8(d), open=dueOpen(o);   /* 연도까지 (2026-12-08 사용자 「년도표시도」) — 처음엔 MM-DD 만 보였다 */
  var more=(open && kinds>1) ? ' <small style="color:#6b7a89">외 '+(kinds-1)+'</small>' : '';
  var tip='입고예정일 '+md+(open ? (kinds>1 ? ' — 줄마다 예정일이 다릅니다('+kinds+'가지). 덜 들어온 줄 가운데 가장 빠른 날입니다' : (nx.length===8 && nx!==hd ? ' — 덜 들어온 줄의 예정일(줄에 따로 적은 날)' : '')) : ' · 다 들어왔거나 남은 줄을 마감함');
  return '<td title="'+tip+'" style="white-space:nowrap">'+(open?(esc(md)+' '+dueBadge(dueDiff(d))+more):('<span class="dim">'+esc(md)+'</span>'))+'</td>'; }
/* ── 줄별 입고예정일 (2026-12-09 사용자 「입고예정일 전체적용하기도 하고 개별 입고예정일 입력할 수도 있게, 24개 박스 중에서 10개만 들어오면 14개는 입고예정일을 추가로 입력해서 관리하게」) ──
   · 줄의 dueDt('YYYY-MM-DD') 가 비어 있으면 위 입고예정일(머리)을 따른다 — 머리 날짜 하나만 적으면 곧 「전체 적용」이다.
     줄에 다른 날을 적으면 그 줄만 그 날. 머리와 같은 날은 따로 적은 것으로 치지 않는다(저장할 때 비운다).
   · 일부만 들어온 줄(24 중 10) = 그 줄의 날짜가 곧 «남은 14» 의 입고예정일. 다시 일부만 들어오면 또 고쳐 적는다 — 몇 번이든.
     입고·잔량은 저장하지 않고 연결된 매입 명세를 그때그때 세므로(selectPoDtl) 나눠 들어오는 횟수에 제한이 없다.
   · ★칸에서 값이 바뀔 때 표를 다시 그리지 않는다 — 크롬은 날짜를 치는 도중에도(일 자리 첫 숫자) change 를 쏜다. 다시 그리면 치던 칸이 사라진다.
     그래서 lineDueSet 은 값·색만 고치고, 칸을 떠날 때(lineDueBlur) 보이는 날짜를 맞춘다(비웠으면 머리 날짜가 흐리게 다시 보인다).
   · DB 칸 = TBL_PO_DTL.DUE_DT (docs/sql/20261209_po_dtl_due_dt.sql). 저장 = [발주서 저장] 또는 매입전환 창의 「남는 수량 · 입고예정일」 */
/* ★줄별 입고 창고 (2026-12-18 사용자 「발주서등록에서 창고예정지 전체 및 낱개 변경 가능 · 저장 가능하게」)
   · 줄의 whCd 가 비어 있으면 위 「입고 창고」(머리)를 따른다 — 위 창고 하나만 고르면 곧 전체 적용. 줄마다 다른 창고로 받을 때만 그 줄 콤보를 바꾼다.
   · 위 창고와 같은 값은 따로 적지 않는다(빈 값) · [↓ 전체 적용] = 줄마다 따로 고른 것을 지운다 · 저장은 [발주서 저장](TBL_PO_DTL.WH_CD) */
function hdWh(){ var e=document.getElementById('poWh'); return e ? (isDlv(e.value) ? (_poDlvWh||dlvDefWh()) : (e.value||'')) : ''; }
function hdWhNm(){ var e=document.getElementById('poWh'); return (e && e.value && e.selectedIndex>=0) ? e.options[e.selectedIndex].text : '미지정'; }
function lineWhOwn(o){ var h=hdWh(); return (o && o.whCd && o.whCd!==h) ? o.whCd : ''; }
function lineWhIn(o,i){ if(!o.prodCd || !_cvWh.length) return '';
  var own=lineWhOwn(o), opt='<option value="">'+esc(hdWhNm())+'</option>'+cvLwOpts(own||'\u0000');
  if(own && !cvWhOf(own)) opt+='<option value="'+esc(own)+'" selected>'+esc(o.whNm||own)+' (사용 안 함)</option>';
  return '<select tabindex="-1" onchange="lineWhSet('+i+',this.value)" title="'+(own?'이 줄만 따로 고른 창고 — 맨 위 항목을 고르면 위 입고 창고를 따릅니다':'위 입고 창고를 따릅니다 — 이 줄만 다른 창고로 받으려면 고르세요')+'" style="width:92px;height:26px;font-size:12.5px;border-radius:6px;padding:0 2px;'+(own?'color:#b45309;background:#fff1dd;border:1px solid #e0a04a;font-weight:700':'color:#5a6b7a;background:#f7f9fb;border:1px solid #d5dde5')+'">'+opt+'</select>'; }
function lineWhSet(i,v){ var o=_rows[i]; if(!o) return; o.whCd=(v && v!==hdWh()) ? v : ''; lineWhPaint(); }
function lineWhPaint(){ var tb=document.getElementById('gbody'); if(!tb) return;
  Array.prototype.forEach.call(tb.rows, function(tr,i){ var td=tr.querySelector('td.lwh'), o=_rows[i]; if(td && o) td.innerHTML=lineWhIn(o,i); });
  var b=document.getElementById('poWhAll'); if(b) b.style.display=_rows.some(function(o){ return o.prodCd && lineWhOwn(o); }) ? '' : 'none'; }
function lineWhAll(){ var own=_rows.filter(function(o){ return o.prodCd && lineWhOwn(o); }); if(!own.length) return;
  var go=function(){ _rows.forEach(function(o){ o.whCd=''; }); lineWhPaint(); if(window._toast) _toast('모든 줄이 위 입고 창고('+hdWhNm()+')를 따릅니다 — [발주서 저장]을 눌러야 저장됩니다','ok'); };
  if(window._confirmBox) _confirmBox({ msg:'줄마다 따로 고른 입고 창고 <b>'+own.length+'줄</b>을 지우고<br>모든 줄을 <b>'+esc(hdWhNm())+'</b>(으)로 맞출까요?', icon:'🏬', okText:'전체 적용', onOk:go }); else go(); }
document.addEventListener('change', function(ev){ if(ev.target && ev.target.id==='poWh') lineWhPaint(); });
function hdDue(){ var v=document.getElementById('dueDt').value||''; return dueDiff(v)!=null ? v : ''; }
function lineDueOwn(o){ var h=hdDue(); return (o && o.dueDt && o.dueDt!==h) ? o.dueDt : ''; }
function lineRem(o){ return (o.remainQty!=null) ? n(o.remainQty) : n(o.qty)-n(o.inQty); }
function lineDueCls(o){ var own=lineDueOwn(o), eff=own||hdDue(), c='ldue'+(own?'':' inh');
  if(_cur && o.poDtlSeq){ if(o.closeYn==='Y' || lineRem(o)<=0) c+=' done'; else if(eff && dueDiff(eff)<0) c+=' late'; }
  return c; }
function lineDueTip(o){ var own=lineDueOwn(o), h=hdDue(), saved=!!(_cur && o.poDtlSeq), inq=n(o.inQty), rem=lineRem(o), t='';
  if(saved && (o.closeYn==='Y' || rem<=0)) t='다 들어왔거나 마감한 줄입니다 — 알림에 안 뜹니다.\n';
  else if(saved && inq>0) t='남은 수량 '+fmtQ(rem)+' 의 입고예정일 (발주 '+fmtQ(o.qty)+' · 기입고 '+fmtQ(inq)+')\n';
  t += own ? ('이 줄만 따로 적은 날 '+own+(h?' (위 입고예정일 '+h+')':'')+' — 칸을 비우면 위 입고예정일을 따릅니다')
           : (h ? '위 입고예정일 '+h+' 을 따르는 줄 — 이 줄만 다른 날이면 여기에 적으세요' : '입고예정일 없음 — 이 줄만 적어도 됩니다(알림에 그 날로 뜹니다)');
  return t+'\n[발주서 저장]을 눌러야 반영됩니다.'; }
function lineDueTd(o,i){ if(!o.prodCd) return '<td class="c"></td>';
  return '<td class="c" style="padding:1px 2px"><div class="ldbox"><input type="date" class="'+lineDueCls(o)+'" max="9999-12-31" value="'+esc(lineDueOwn(o)||hdDue())+'" title="'+esc(lineDueTip(o))+'" onchange="lineDueSet('+i+',this)" onblur="lineDueBlur('+i+',this)">'
    +'<button type="button" class="ldx" tabindex="-1"'+(lineDueOwn(o)?'':' style="visibility:hidden"')+' title="이 줄만 따로 적은 날짜 지우기 — 위 입고예정일을 따릅니다. [발주서 저장]을 눌러야 반영됩니다" onclick="lineDueClr('+i+',this)">✕</button></div></td>'; }
/* [✕] — 이 줄만 따로 적은 날짜를 지운다(따로 적은 줄에만 보인다). 2026-12-09 사용자 「일자초기화도 해줘 개별」 */
function lineDueClr(i,btn){ var o=_rows[i]; if(!o) return; o.dueDt=''; var el=btn.parentNode.querySelector('input.ldue'); if(!el) return; el.value=hdDue(); lineDueMark(el,o); }
/* 색·툴팁만 고친다 — class 를 통째로 갈면 공통 달력(ui-datenav)이 붙인 udn-on 이 떨어져 브라우저 달력 그림이 다시 나온다 */
function lineDueMark(el,o){ var c=' '+lineDueCls(o)+' '; ['inh','late','done'].forEach(function(k){ el.classList.toggle(k, c.indexOf(' '+k+' ')>=0); }); el.title=lineDueTip(o);
  var x=el.parentNode && el.parentNode.querySelector('.ldx'); if(x) x.style.visibility=lineDueOwn(o)?'':'hidden'; }
function lineDueSet(i,el){ var o=_rows[i]; if(!o) return; var v=el.value||''; o.dueDt=(dueDiff(v)!=null)?v:''; lineDueMark(el,o); }
function lineDueBlur(i,el){ var o=_rows[i]; if(!o) return; var eff=lineDueOwn(o)||hdDue(); if(el.value!==eff) el.value=eff; lineDueMark(el,o); }
/* 머리 날짜가 바뀌면 그 날짜를 따르는 줄을 다시 칠한다(치고 있는 칸은 건드리지 않는다) */
function lineDuePaint(){ var tb=document.getElementById('gbody'); if(!tb) return;
  _rows.forEach(function(o,i){ var tr=tb.rows[i], el=tr&&tr.querySelector('input.ldue'); if(!el || el===document.activeElement) return;
    var eff=lineDueOwn(o)||hdDue(); if(el.value!==eff) el.value=eff; lineDueMark(el,o); }); }
/* [↓ 전체 적용] — 줄에 따로 적은 날짜를 지워 모든 줄이 위 입고예정일을 따르게 한다. 따로 적은 줄이 있을 때만 한 번 묻는다 */
function dueAll(){ var h=hdDue(); if(!h){ toast('입고예정일을 먼저 넣으세요.<br><span style="font-size:12.5px;color:#3d4d5c">위 날짜를 모든 줄에 맞추는 단추입니다.</span>','⚠️'); return; }
  var own=_rows.filter(function(o){ return o.prodCd && lineDueOwn(o); });
  if(!own.length){ toast('모든 줄이 이미 입고예정일 <b>'+esc(h)+'</b> 을 따르고 있습니다.<br><span style="font-size:12.5px;color:#3d4d5c">따로 적은 줄이 없습니다. 줄마다 다른 날이면 표의 「입고예정」 칸에 적으세요.</span>','ℹ️'); return; }
  confirmBox('따로 적은 줄 <b>'+own.length+'개</b>의 날짜를 지우고,<br>모든 줄을 입고예정일 <b>'+esc(h)+'</b> 로 맞출까요?', function(){
    _rows.forEach(function(o){ o.dueDt=''; }); lineDuePaint();
    toast('모든 줄을 입고예정일 <b>'+esc(h)+'</b> 로 맞췄습니다.<br><span style="font-size:12.5px;color:#3d4d5c">[발주서 저장]을 눌러야 반영됩니다.</span>','✅'); }); }
/* 매입전환 창 — 이번에 다 안 들어오는 줄의 「남는 수량 · 입고예정일」. 수량 칸을 고치면 창이 다시 그려지므로 값은 _cv 에 둔다 */
function cvLeft(r){ return (r.closeYn!=='Y' && r.remain>0) ? r.remain-n(r.qty) : 0; }
function cvDueTd(r,i){ var left=cvLeft(r); if(left<=0) return '<td class="c"><span class="dim">—</span></td>';
  return '<td style="padding:1px 3px"><div class="ldbox"><b style="min-width:30px;margin-right:3px;text-align:right;font-size:12.5px;color:#c0392b;white-space:nowrap" title="이번 입고 뒤에도 남는 수량">'+fmtQ(left)+'</b>'
    +'<input type="date" class="ldue'+(r.due!==r.due0?'':' inh')+'" data-nonav="1" max="9999-12-31" value="'+esc(r.due)+'" title="남는 '+fmtQ(left)+' 이(가) 들어올 날 — 고치면 매입전표를 만들 때 이 줄의 입고예정일로 적습니다. 비우면 발주서의 입고예정일을 따릅니다" onchange="cvDue('+i+',this)">'
    +'<button type="button" class="ldx" title="이 줄 날짜 지우기 — 지우면 발주서의 입고예정일을 따릅니다(없으면 날짜 없음)" onclick="cvDueClr('+i+')">✕</button></div></td>'; }
function cvDue(i,el){ var r=_cv[i]; if(!r) return; var v=el.value||''; r.due=(dueDiff(v)!=null)?v:''; el.classList.toggle('inh', r.due===r.due0); }
/* [✕] — 그 줄 날짜를 통째로 지운다(치다 만 자리도 같이). 다시 그려도 수량 칸 값은 _cv 에 있어 그대로다 */
function cvDueClr(i){ var r=_cv[i]; if(!r) return; r.due=''; cvRender(); }
/* [✕ 비우기] (2026-12-08 사용자 「일자 비우기 버튼 — Delete 하면 연도만 지워짐」) — 날짜 칸의 Delete 는 커서가 있는 자리만 지운다. 값을 통째로 비운다(치다 만 자리도 같이). 저장해야 반영 */
function dueClear(){ var d=document.getElementById('dueDt'); d.value=''; dueTagPaint(); }
function dueTagPaint(){ var e=document.getElementById('dueTag'), v=document.getElementById('dueDt').value, df=dueDiff(v); document.getElementById('dueDt').classList.toggle('has', df!=null); lineDuePaint(); if(!e) return;
  if(df==null){ e.style.display='none'; e.innerHTML=''; return; }
  e.style.display=''; e.style.padding='0'; e.innerHTML=dueBadge(df); e.title=(df<=3)?'로그인할 때 「입고 예정 발주」 창에 뜨는 범위입니다(다 들어오면 빠집니다)':'예정일 3일 전부터 로그인할 때 알림 창에 뜹니다'; }
function poDtChanged(){ if(_cur) return; var d=document.getElementById('poDt').value; if(!d) return; post('/mangr/poNextNo.do','poDt='+encodeURIComponent(d)).then(function(r){return r.json();}).then(function(j){ document.getElementById('poNo').value=(j&&j.data)||'0001'; }).catch(function(){}); }
function setButtons(){ var on=!!(_cur&&_cur.poSeq); ['btnDel','btnPrint','btnXls','btnKakao','btnLink','btnCv'].forEach(function(id){ document.getElementById(id).disabled=!on; }); }
function poSave(){
  var venCd=document.getElementById('venNm').dataset.cd||'', venNm=document.getElementById('venNm').value||'';
  if(!document.getElementById('poDt').value){ toast('발주일자를 선택하세요.','⚠️'); return; }
  if(!venCd){ toast('거래처를 선택하세요.','⚠️'); return; }
  var items=_rows.filter(function(o){ return o.prodCd; }); if(!items.length){ toast('상품을 한 줄 이상 넣으세요.','⚠️'); return; }
  /* 입고 창고 필수 (2026-12-18) — 위 입고 창고가 비어 있으면, 줄마다 창고를 정한 경우가 아니면 저장하지 않는다 */
  var pwE=document.getElementById('poWh');
  if(pwE && _cvWhOk && !pwE.value){
    var noWh=items.filter(function(o){ return !lineWhOwn(o); });
    if(noWh.length){ toast('입고 창고를 정하세요.<br><span style="font-size:12.5px;color:#3d4d5c">위 「입고 창고」를 고르거나 줄마다 입고창고를 고른 뒤 저장할 수 있습니다'+(noWh.length<items.length?' · 창고가 빈 줄 '+noWh.length+'개':'')+'.</span>','⚠️'); try{ pwE.focus(); }catch(e){} return; }
  }
  var dueV=document.getElementById('dueDt').value||'';   /* 입고예정일 (2026-12-08) — 비워도 된다 */
  if(dueV && dueV<document.getElementById('poDt').value){ toast('입고예정일이 발주일자보다 빠릅니다.<br><span style="font-size:12.5px;color:#3d4d5c">발주일자 '+esc(document.getElementById('poDt').value)+' · 입고예정일 '+esc(dueV)+'</span>','⚠️'); return; }
  /* 줄별 입고예정일 (2026-12-09) — 머리와 같은 날은 따로 안 적는다(빈 값 = 머리를 따른다). 발주일자보다 빠른 줄은 저장이 안 된다(머리와 같은 규칙) */
  var poDv=document.getElementById('poDt').value, badDue=null;
  items.forEach(function(o){ if(o.dueDt===dueV) o.dueDt=''; if(!badDue && o.dueDt && o.dueDt<poDv) badDue=o; });
  if(badDue){ toast('입고예정일이 발주일자보다 빠른 줄이 있습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(badDue.prodNm||badDue.prodCd)+' · 입고예정 '+esc(badDue.dueDt)+' · 발주일자 '+esc(poDv)+'</span>','⚠️'); return; }
  var t=calcAll(), dueFail=false, lineFail=false;
  var dto={ poSeq:_cur?_cur.poSeq:null, dueDt:dueV, poDt:document.getElementById('poDt').value, poNo:document.getElementById('poNo').value, vendorCd:venCd, vendorNm:venNm,
    /* 담당자 = 발주서를 처음 쓴 로그인 사용자(아이디·이름 한 쌍). 남의 발주서를 고쳐 저장해도 담당자는 안 바뀐다 — 종전엔 코드만 편집자 아이디로 바뀌어 「K002 마스터」 같은 어긋난 쌍이 생겼다(2026-11-11) */
    mgrCd:(_cur&&_cur.mgrCd)?_cur.mgrCd:'${sessionScope.s_user_id}', mgrNm:(_cur&&_cur.mgrCd)?(_cur.mgrNm||document.getElementById('mgrNm').value):'${sessionScope.s_user_nm}', totBoxQty:t.box, totEaQty:t.ea, totQty:t.qty, supplyAmt:t.sup, vatAmt:t.vat, totAmt:t.tot, dcAmt:t.dc,
    remark:document.getElementById('remark').value, dlvTo:document.getElementById('dlvTo').value.trim(), items:items }, dlvFail=false;
  var whFail=false, lineWhFail=false, pw=document.getElementById('poWh'); if(pw && _cvWhOk) dto.whCd=hdWh();
  /* 줄별 입고 창고 (2026-12-18) — 창고 목록을 받았을 때만 보낸다(못 받았으면 whCd 를 빼 서버가 있던 값을 지킨다). 위 창고와 같은 값은 빈 값 */
  dto.items=items.map(function(o){ var c={}; for(var k in o) c[k]=o[k]; if(pw && _cvWhOk) c.whCd=lineWhOwn(o); else delete c.whCd; delete c.whNm; return c; });   /* 입고 창고 (2026-12-16) — 창고 목록을 받았을 때만 보낸다 */
  post('/mangr/poSave.do', dto, true).then(function(r){ try{ dueFail=(r.headers.get('X-Po-Due')==='FAIL'); lineFail=(r.headers.get('X-Po-LineDue')==='FAIL'); whFail=(r.headers.get('X-Po-Wh')==='FAIL'); lineWhFail=(r.headers.get('X-Po-LineWh')==='FAIL'); dlvFail=(r.headers.get('X-Po-Dlv')==='FAIL'); }catch(e){} return r.text().then(function(x){ if(!r.ok) throw new Error(x); return x; }); })
    .then(function(seq){ seq=String(seq||'').replace(/[^0-9]/g,'');   /* 응답이 감싸여 와도 숫자만 */
      shLoad();   /* 저장하면 잔량(입고예정)이 늘어 미달이 풀린다 — 배지를 다시 센다 (2026-09-16) */
      rqMarkSaved(seq, items);   /* 발주목록에서 담은 줄 → 「등록」 (2026-10-02) */
      toast('발주서를 저장했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">번호 '+esc(document.getElementById('poDt').value)+' - '+esc(document.getElementById('poNo').value)+'</span>'
        +(dueFail?'<br><span style="font-size:12.5px;color:#c0392b">⚠ 입고예정일은 저장되지 않았습니다 — DB 에 칸이 아직 없습니다(20261208_po_due_dt.sql 실행 필요).</span>':'')
        +(whFail?'<br><span style="font-size:12.5px;color:#c0392b">⚠ 입고 창고는 저장되지 않았습니다 — DB 에 칸이 아직 없습니다(20261216_po_wh.sql 실행 필요).</span>':'')
        +(dlvFail?'<br><span style="font-size:12.5px;color:#c0392b">⚠ 입고처는 저장되지 않았습니다 — DB 에 칸이 아직 없습니다(20261229_po_dlv_to.sql 실행 필요).</span>':'')
        +(lineWhFail?'<br><span style="font-size:12.5px;color:#c0392b">⚠ 줄별 입고 창고는 저장되지 않았습니다 — DB 에 칸이 아직 없습니다(20261218_po_dtl_wh.sql 실행 필요).</span>':'')
        +(lineFail?'<br><span style="font-size:12.5px;color:#c0392b">⚠ 줄별 입고예정일은 저장되지 않았습니다 — DB 에 칸이 아직 없습니다(20261209_po_dtl_due_dt.sql 실행 필요).</span>':''),'✅'); poLoad(seq); poOpen(seq); loadStockInfo(); })   // 저장한 발주가 곧 「최근 발주」가 되므로 다시 읽는다
    .catch(function(e){ toast('저장에 실패했습니다.<br><span style="font-size:12.5px;color:#c0392b">'+esc(e.message)+'</span>','⚠️'); });
}
/* 삭제 — 연결된 매입전표가 있어도 막지 않는다(사용자 확정 「메시지 처리」). 무엇이 끊기는지만 확인창에 적는다 (2026-09-16 P1-b) */
function poDelete(){ if(!_cur) return; poLinked(_cur.poSeq, function(lk){
  var extra = lk.length ? '<br><span style="font-size:12.5px;color:#c0392b">⚠ 매입전표 <b>'+lk.length+'장</b>('+lk.map(function(x){ return d8(x.purchDt)+'-'+(x.purchNo||''); }).join(', ')+')이 이 발주를 보고 있습니다.<br>지워도 전표와 재고는 그대로이고, 이 발주와의 입고·잔량 연결만 끊깁니다.</span>' : '';
  confirmBox('이 발주서를 삭제할까요?<br><span style="font-size:13px;color:#3d4d5c">'+esc(d8(_cur.poDt))+' - '+esc(_cur.poNo)+' '+esc(_cur.vendorNm)+'</span>'+extra, function(){
  post('/mangr/poDelete.do','poSeq='+_cur.poSeq).then(function(r){ if(!r.ok) return r.text().then(function(x){ throw new Error(x); }); toast('삭제했습니다.','✅'); poNew(); poLoad(); loadStockInfo(); }).catch(function(e){ toast('삭제 실패: '+esc(e.message),'⚠️'); }); }); }); }
/* cb = 다 올린 뒤 부를 함수(선택) — 전송이력 [📂 전표 열기]가 연 뒤 이력 창을 다시 띄우는 데 쓴다 (2026-09-10) */
function poOpen(seq, cb){ post('/mangr/poDetail.do','poSeq='+seq).then(function(r){return r.json();}).then(function(j){ var m=j&&j.mst; if(!m){ toast('발주서를 찾을 수 없습니다.','⚠️'); return; }
  _cur=m; _reqPend=[]; document.getElementById('poDt').value=d8(m.poDt); document.getElementById('poNo').value=m.poNo||''; venPick(m.vendorCd||'', m.vendorNm||''); document.getElementById('remark').value=m.remark||''; document.getElementById('dlvTo').value=m.dlvTo||'';
  document.getElementById('dueDt').value=d8(String(m.dueDt||'').replace(/[^0-9]/g,'')); dueTagPaint();   /* 입고예정일 (2026-12-08) */
  poWhSet(m.whCd||'', m.whNm||'');   /* 입고 창고 (2026-12-16) */
  if(m.mgrNm) document.getElementById('mgrNm').value=m.mgrNm;
  _rows=(j.items||[]).map(function(d){ var o=emptyRow(); for(var k in o) if(d[k]!=null) o[k]=d[k]; o.dueDt=d8(String(o.dueDt||'').replace(/[^0-9]/g,'')); return o; }); render(); setButtons(); poCvStat();
  poStatSet('edit', d8(m.poDt)+' - '+m.poNo+' · 공유 '+(m.shareCnt||0)+'회'+(m.lastShareDttm?(' (마지막 '+m.lastShareDttm+')'):'')+(m.purchNo?(' · 📦 매입전표 '+d8(m.purchDt)+'-'+m.purchNo):''));
  markList(); if(typeof cb==='function') cb(); }).catch(function(e){ toast('불러오기 실패: '+esc(e.message),'⚠️'); }); }

/* ── 목록 ── */
function poLoad(selSeq){
  if(window.ppvLoad) window.ppvLoad();   /* 상품 사진 정보 — 조회할 때마다 다시(그 사이 상품코드 등록에서 넣은 사진이 보이게) */
  /* [리스트 조회] — 품목 칸에 코드가 남아 있으면 그 품목의 발주이력을 다시, 비어 있으면 보통 목록 (2026-11-05 「지우고 조회해야 정상 조회로」) */
  var phq=(document.getElementById('phQ').value||'').trim().split(' ')[0];
  if(phq && selSeq==null){ _ph.cd=phq; phLoad(); return; }
  phExit();
  var b='fromDt='+encodeURIComponent(document.getElementById('frDt').value)+'&toDt='+encodeURIComponent(document.getElementById('toDt').value)+'&findData='+encodeURIComponent(document.getElementById('findNm').value);
  document.getElementById('lbody').innerHTML='<tr><td colspan="15" class="empty">조회 중…</td></tr>';
  post('/mangr/poList.do', b).then(function(r){return r.json();}).then(function(j){ _list=(j&&j.data)||[];
    var draw=function(){ listRender(); markList(selSeq||null); };
    if(poItlOn()) poItlLoad(b).then(draw); else draw(); })   /* 상품코드 같이보기 — 품목 줄을 받은 뒤 그린다(못 받아도 목록은 그린다) (2026-12-11) */.catch(function(e){ document.getElementById('lbody').innerHTML='<tr><td colspan="14" class="empty" style="color:#c0392b">조회 오류: '+esc(e.message)+'</td></tr>'; }); }
function listRender(){ if(_ph.mode) return;   /* 품목 발주이력이 목록 자리를 쓰는 동안은 안 덮는다 (2026-11-05) */
  var h='', ts=0, tv=0, tt=0, fv=(document.getElementById('cvFilt')||{}).value||'', shown=0;
  _list.forEach(function(o,i){ if(fv && (poCvDone(o)?'Y':'N')!==fv) return; shown++; ts+=n(o.supplyAmt); tv+=n(o.vatAmt); tt+=n(o.totAmt);
    h+='<tr data-seq="'+o.poSeq+'" onclick="poOpen('+o.poSeq+')"><td>'+d8(o.poDt)+'</td><td>'+esc(o.poNo)+'</td><td class="l">'+esc(o.vendorNm)+'</td><td>'+esc(o.mgrNm)+'</td><td>'+n(o.prodCnt)+'</td><td class="r">'+fmtQ(o.totQty)+'</td><td class="r">'+fmt(o.supplyAmt)+'</td><td class="r">'+fmt(o.vatAmt)+'</td><td class="r">'+fmt(o.totAmt)+'</td><td>'+(n(o.shareCnt)?('💬 '+n(o.shareCnt)):'')+'</td>'+poCvCell(o)+dueCell(o)+'<td'+(o.dlvTo?(' title="입고처 : '+esc(o.dlvTo)+'"'):'')+'>'+(o.dlvTo?'<span style="color:#b85c00;font-weight:700">📍 '+esc(String(o.dlvTo).split(',')[0].slice(0,14))+'</span>':esc(o.whNm||''))+'</td><td title="'+(o.purchNo?('마지막 매입전표 '+d8(o.purchDt)+'-'+esc(o.purchNo)):'')+'">'+poRcvLbl(o)+'</td><td>'+esc(o.regUser)+'</td></tr>'+poItlRow(o); });
  document.getElementById('lbody').innerHTML=h||'<tr><td colspan="15" class="empty">발주서가 없습니다.</td></tr>';
  document.getElementById('cnt').innerHTML='<b>'+shown+'</b>건'+(fv?(' / 전체 '+_list.length):'')+' · 공급가 <b>'+fmt(ts)+'</b> · 부가세 <b>'+fmt(tv)+'</b> · 합계 <b>'+fmt(tt)+'</b>'; }
/* ── ☑ 상품코드 같이보기 (2026-12-11) ── 발주서 줄 밑에 그 발주서의 품목 줄. 줄 자료 = /mangr/poLineList.do(목록과 같은 조건 — 기간 · 거래처명)를 발주서 번호로 묶는다.
   남은 수량이 있으면 끝에 「남음 n」, 마감한 줄은 「마감」. 품목 줄(tr.itl)에는 data-seq 가 없어 markList 가 칠하지 않는다(발주서 줄만 칠한다). */
var _itl = { key:'', map:null };
function poItlOn(){ var c=document.getElementById('poItl'); return !!(c && c.checked && window.konetItl); }
function poItlBody(){ return 'fromDt='+encodeURIComponent(document.getElementById('frDt').value)+'&toDt='+encodeURIComponent(document.getElementById('toDt').value)+'&findData='+encodeURIComponent(document.getElementById('findNm').value); }
function poItlLoad(b){ b=b||poItlBody();
  return post('/mangr/poLineList.do', b).then(function(r){return r.json();}).then(function(j){ _itl={ key:b, map: konetItl.group((j&&j.data)||[], 'poSeq') }; })
    .catch(function(){ _itl={ key:b, map:null }; }); }   /* 못 받으면 발주서 줄만 */
function poItlRow(o){
  if(!poItlOn() || !_itl.map) return '';
  return konetItl.row(15, _itl.map[String(o.poSeq)], { attr:'onclick="poOpen('+o.poSeq+')"', amt:'totAmt', amtNm:'합계',
    note:function(x){ if(String(x.closeYn||'N')==='Y') return '마감'; var r=n(x.remainQty); return (r>0 && r<n(x.qty)) ? ('남음 '+fmtQ(r)) : ''; } });
}
function poItlToggle(){
  var on=document.getElementById('poItl').checked; if(window.konetItl) konetItl.save('po', on);
  if(_ph.mode) return;                                   /* 품목 발주이력이 목록 자리를 쓰는 동안은 그대로 — 다음 [리스트 조회] 때 적용 */
  var draw=function(){ listRender(); markList(); };
  if(on && _list.length && (!_itl.map || _itl.key!==poItlBody())) poItlLoad().then(draw); else draw();
}
(function(){ var c=document.getElementById('poItl'); if(c && window.konetItl) c.checked = konetItl.on('po'); })();   /* 지난번에 켜 두었으면 켠 채로 */
function markList(seq){ var s=seq||(_cur&&_cur.poSeq); document.querySelectorAll('#lbody tr').forEach(function(tr){ tr.classList.toggle('on', String(tr.getAttribute('data-seq'))===String(s)); }); }

/* ── 🗂 삭제 이력 · 복구 (2026-10-26 「발주서관리에서 삭제이력 보여주고 복구기능」) ──
   조건 = 목록과 같은 조회기간(발주일자)·거래처. 복구 = 지울 때 모습(마지막 저장분) 그대로 · 매입 연결도 다시 잡힌다.
   같은 날 같은 번호가 그 사이 다른 발주서에 쓰였으면(번호는 살아 있는 것만 세어 다시 준다) 서버가 그 날 다음 번호로 바꿔 살린다.
   발주목록(대시보드)의 「등록」 표시는 지울 때 풀렸고 되살리지 않는다. */
var _delL=[], _delChk={};
function delHist(){ _delChk={}; var a=document.getElementById('dlAll'); if(a) a.checked=false; document.getElementById('dlPop').classList.add('on'); delLoad(); }
function delClose(){ document.getElementById('dlPop').classList.remove('on'); }
function delLoad(){ var fr=document.getElementById('frDt').value, to=document.getElementById('toDt').value, nm=document.getElementById('findNm').value;
  document.getElementById('dlSub').textContent='발주일자 '+(fr||'처음')+' ~ '+(to||'끝')+(nm?(' · 거래처 「'+nm+'」'):'');
  document.getElementById('dlBody').innerHTML='<tr><td colspan="12" class="empty">조회 중…</td></tr>';
  post('/mangr/poDelList.do','fromDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)+'&findData='+encodeURIComponent(nm))
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .then(function(j){ if(j&&j.error) throw new Error(j.error); _delL=(j&&j.data)||[]; delRender(); })
    .catch(function(e){ _delL=[]; document.getElementById('dlBody').innerHTML='<tr><td colspan="12" class="empty" style="color:#c0392b">조회 오류: '+esc(e.message)+'</td></tr>'; delPickInfo(); }); }
function delRender(){ var h='';
  _delL.forEach(function(o){ var ck=!!_delChk[o.poSeq];
    h+='<tr><td class="ck"><input type="checkbox" '+(ck?'checked ':'')+'onchange="delPick('+o.poSeq+',this.checked)"></td>'
      +'<td>'+d8(o.poDt)+'</td><td>'+esc(o.poNo)+'</td><td class="l">'+esc(o.vendorNm)+'</td><td>'+esc(o.mgrNm)+'</td>'
      +'<td>'+n(o.lineCnt)+'</td><td class="r">'+fmtQ(o.totQty)+'</td><td class="r">'+fmt(o.totAmt)+'</td>'
      +'<td>'+(n(o.linkCnt)?('📦 '+n(o.linkCnt)+'줄'):'<span style="color:#9aa7b3">—</span>')+'</td>'
      +'<td style="font-size:12px">'+esc(o.regUser)+'<br><span style="color:#8a98a8">'+esc((o.regDttm||'').slice(0,16))+'</span></td>'
      +'<td style="font-size:12px"><b style="color:#c0392b">'+esc((o.delDttm||'').slice(0,16))+'</b><br><span style="color:#8a98a8">'+esc(o.delUser)+'</span></td>'
      +'<td style="font-size:12px">'+(o.dupYn==='Y'?'<span style="color:#9a4b00;font-weight:700" title="같은 날 '+esc(o.poNo)+'번을 다른 발주서가 쓰고 있습니다 — 복구하면 그 날의 다음 번호로 바뀝니다">⚠ 번호 바뀜</span>':'')+'</td></tr>'; });
  document.getElementById('dlBody').innerHTML=h||'<tr><td colspan="12" class="empty">이 기간에 지운 발주서가 없습니다.</td></tr>';
  delPickInfo(); }
function delPick(seq,on){ if(on) _delChk[seq]=1; else delete _delChk[seq]; delPickInfo(); }
function delAllChk(on){ _delChk={}; if(on) _delL.forEach(function(o){ _delChk[o.poSeq]=1; }); delRender(); }
function delPicked(){ return _delL.filter(function(o){ return _delChk[o.poSeq]; }); }
function delPickInfo(){ var k=delPicked().length, b=document.getElementById('dlGo');
  if(b){ b.disabled=!k; b.textContent='↩ 선택 '+(k||'')+(k?'장 ':'')+'복구'; }
  document.getElementById('dlInfo').innerHTML='지운 발주서 <b>'+_delL.length+'</b>장'+(k?(' · 고름 <b>'+k+'</b>장'):'')+' — 복구하면 지울 때 모습(마지막 저장분) 그대로 돌아오고, 매입 연결도 다시 잡힙니다.'; }
function delRestore(){ var ps=delPicked(); if(!ps.length){ toast('복구할 발주서를 고르세요.','ℹ️'); return; }
  var dup=ps.filter(function(o){ return o.dupYn==='Y'; }), lk=ps.filter(function(o){ return n(o.linkCnt)>0; });
  var li=ps.slice(0,6).map(function(o){ return '· '+esc(d8(o.poDt))+' - '+esc(o.poNo)+' '+esc(o.vendorNm)+' ('+n(o.lineCnt)+'줄)'; }).join('<br>')+(ps.length>6?('<br>· 외 '+(ps.length-6)+'장'):'');
  var msg='발주서 <b>'+ps.length+'장</b>을 되살릴까요?<br><span style="font-size:12.5px;color:#3d4d5c">'+li+'</span>'
    +(dup.length?('<br><span style="font-size:12.5px;color:#9a4b00">⚠ '+dup.length+'장은 같은 날 같은 번호가 이미 있어 그 날의 다음 번호로 바뀝니다.</span>'):'')
    +(lk.length?('<br><span style="font-size:12.5px;color:#137a6c">📦 '+lk.length+'장은 매입 연결이 있어 입고·잔량이 다시 잡힙니다.</span>'):'')
    +'<br><span style="font-size:12px;color:#8a98a8">발주목록(대시보드)의 「등록」 표시는 되살아나지 않습니다.</span>';
  confirmBox(msg, function(){
    post('/mangr/poRestore.do',{ seqs: ps.map(function(o){ return o.poSeq; }) }, true)
      .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
      .then(function(j){ if(j&&j.error) throw new Error(j.error); var d=(j&&j.data)||[];
        var ch=d.filter(function(x){ return String(x.oldNo)!==String(x.poNo); });
        toast('발주서 <b>'+d.length+'장</b>을 복구했습니다.'+(d.length<ps.length?('<br><span style="font-size:12.5px;color:#9a4b00">'+(ps.length-d.length)+'장은 이미 복구됐거나 찾지 못했습니다.</span>'):'')
          +(ch.length?('<br><span style="font-size:12.5px;color:#9a4b00">번호가 바뀐 발주서 : '+ch.map(function(x){ return esc(d8(x.poDt))+' '+esc(x.oldNo)+' → <b>'+esc(x.poNo)+'</b>'; }).join(', ')+'</span>'):''),'✅');
        _delChk={}; delLoad(); poLoad(d.length===1?d[0].poSeq:null); loadStockInfo(); })
      .catch(function(e){ toast('복구 실패: '+esc(e.message),'⚠️'); }); }); }

/* ── 인쇄 · 엑셀 · 공유 ── */
function poPrint(){ if(!_cur) return; window.open(CTX+'/mangr/poPrint.do?poSeq='+_cur.poSeq, 'poPrint', 'width=900,height=1000'); }
function shareUrl(){ return _cur&&_cur.shareToken ? (SHARE_BASE+'/pub/po.do?t='+encodeURIComponent(_cur.shareToken)) : ''; }
/* ── 📨 전송이력 (2026-09-10) — 공용 [asset/js/send-hist.js] · 판매등록 거래명세표와 같은 표(TBL_SEND_HIST) ──
   ★기록과 조회가 **같은 함수**(poHistDoc)로 «지금 발주서»를 만든다 — 두 곳이 어긋나면
     보낸 줄을 그 발주서 이력에서 못 찾는다.
   ★poShared.do(공유 횟수 +1)는 그대로 둔다 — 그건 «몇 번」, 이력은 «언제·어떻게». */
function poHistDoc(){ var t=calcAll();
  return { docGb:'PO', docSeq:(_cur&&_cur.poSeq)||0,
           docDt:document.getElementById('poDt').value, docNo:document.getElementById('poNo').value,
           vendorCd:document.getElementById('venNm').dataset.cd||'', vendorNm:document.getElementById('venNm').value||'',
           totAmt:t.tot }; }
function poHistLog(gb, extra){ if(!window.konetSendHist) return;
  var o=poHistDoc(); o.sendGb=gb; if(extra) for(var k in extra) o[k]=extra[k];
  konetSendHist.log(o); }
/* 읽음·열람 열쇠 — 보낼 때마다 새 열쇠를 주소 뒤 &s= 로 붙인다(공개 주소·토큰은 그대로). 받는 쪽이 열면 그 전송 줄의 열람이 올라간다 */
function poHistTag(u){ var k=window.konetSendHist?konetSendHist.key():''; return { k:k, u:(k?konetSendHist.tag(u,k):u) }; }
/* 📨 전송이력 창 — [↻ 재전송]은 같은 수단으로 이 화면 함수를 다시 부르고, 다른 발주서 줄은 그 발주서를 먼저 연다 (2026-09-10) */
function poSendHist(){ if(!window.konetSendHist){ toast('전송이력을 불러오지 못했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">새로고침 뒤 다시 눌러 보세요.</span>','⚠️'); return; }
  var o=poHistDoc();
  o.onResend=function(row){ if(String(row.sendGb)==='KAKAO') poKakao(); else poCopyLink(); };
  o.onOpenDoc=function(seq){ poOpen(seq, function(){ poSendHist(); }); };
  konetSendHist.open(o); }
/* ★링크 복사는 <전송>이 아니라 전송이력에 남기지 않는다 (2026-09-10 「링크복사는 전송내역이 아니지 않나요」) — 꼬리표도 안 붙인다 */
function poCopyLink(){ var u=shareUrl(); if(!u){ toast('먼저 저장하세요.','⚠️'); return; }
  var done=function(){
    toast('발주서 링크를 복사했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">카톡 대화창에 붙여 넣으면 거래처가 로그인 없이 봅니다.</span><br><span style="font-size:11.5px;color:#6b7a89;word-break:break-all">'+esc(u)+'</span>','🔗'); };
  if(navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(u).then(done, function(){ prompt('아래 주소를 복사하세요', u); });
  else prompt('아래 주소를 복사하세요', u); }
function poKakao(){ var u0=shareUrl(); if(!u0){ toast('먼저 저장하세요.','⚠️'); return; }
  var tg=poHistTag(u0), u=tg.u;      /* 읽음·열람 열쇠가 붙은 주소로 카드를 만든다 */
  if(!window.Kakao || !KAKAO_KEY){ toast('카카오 공유 설정이 없어 <b>링크 복사</b>로 보냅니다.<br><span style="font-size:12px;color:#6b7a89">kakao.properties 의 kakao.js.key 를 채우고 Kakao Developers 에 이 사이트 도메인을 등록하면 카드로 보내집니다.</span>','💬'); poCopyLink(); return; }
  try{ if(!Kakao.isInitialized()) Kakao.init(KAKAO_KEY); }catch(e){ toast('카카오 초기화 실패: '+esc(e.message),'⚠️'); poCopyLink(); return; }
  var t=calcAll(), dt=d8(_cur.poDt);
  try{
    /* 텍스트형 카드 — 그림(썸네일) 없이 글만 (2026-09-03 「앞에 표시는 제거」). feed 형은 이미지가 필수라 text 형으로 */
    Kakao.Share.sendDefault({ objectType:'text',
      text:'📋 발주서 — '+(_cur.vendorNm||'')+'\n'+dt+' · 품목 '+t.cnt+'종 · 합계 '+fmt(t.tot)+'원'+(poVatGb()==='포함'?'(부가세 포함)':'')+' · '+(document.getElementById('mgrNm').value||''),
      link:{ mobileWebUrl:u, webUrl:u },
      buttons:[ { title:'웹페이지로 보기', link:{ mobileWebUrl:u, webUrl:u } } ] });
    poHistLog('KAKAO',{shareUrl:u,trackKey:tg.k});
    post('/mangr/poShared.do','poSeq='+_cur.poSeq).then(function(){ if(_cur){ _cur.shareCnt=n(_cur.shareCnt)+1; poStatSet('edit', dt+' - '+_cur.poNo+' · 공유 '+_cur.shareCnt+'회'); } poLoad(_cur.poSeq); }).catch(function(){});
  }catch(e){ poHistLog('KAKAO',{shareUrl:u,trackKey:tg.k,resultGb:'FAIL',errMsg:e.message});
    toast('카카오 공유 실패: '+esc(e.message)+'<br><span style="font-size:12px">링크 복사로 보내세요.</span>','⚠️'); }
}
function poExcel(){ if(!_cur) return; var t=calcAll(), aoa=[];
  aoa.push(['발주서']); aoa.push(['발주일자', d8(_cur.poDt), '번호', _cur.poNo, '거래처', _cur.vendorNm||'', '담당', document.getElementById('mgrNm').value||'']); aoa.push([]);
  var inc=poIncSync(), cut=function(a){ if(inc && a.length>13){ a[11]=a[13]; a[12]=''; } return a; };   /* 부가세 포함 거래처 = 열은 그대로, 공급가 = 매입금액 · 부가세 빈 칸 (2026-11-16) */
  aoa.push(['번호','코드','품명','규격','입수','BOX','EA','합계수량','단가','금액','DC','공급가','부가세','매입금액','서비스','비고','입고예정일']);   /* 끝 칸 = 줄 입고예정일 (2026-12-09) */
  var k=0; _rows.forEach(function(o){ if(!o.prodCd) return; k++; aoa.push(cut([k,o.prodCd,o.prodNm,o.spec,n(o.packQty),n(o.boxQty),n(o.eaQty),o.qty,n(o.unitPrice),o.amt,n(o.dcAmt),o.supplyAmt,o.vatAmt,o.totAmt,n(o.serviceQty),o.remark||'',lineDueOwn(o)||hdDue()])); });
  aoa.push(cut(['합계','','','','',t.box,t.ea,t.qty,'',t.amt,t.dc,t.sup,t.vat,t.tot,t.svc,'',''])); aoa.push([]);
  /* 입고예정일 (2026-12-08 사용자 「엑셀에도 입고예정일 나오게」) — 인쇄와 같은 자리 : 비고 바로 위 한 줄. 예정일이 없으면 줄을 안 넣는다. 화면 칸 값(비고와 같은 기준) */
  var dueX=document.getElementById('dueDt').value||''; if(dueDiff(dueX)!=null){ var dxd=new Date(+dueX.slice(0,4), +dueX.slice(5,7)-1, +dueX.slice(8,10)); aoa.push(['입고예정일', dueX+' ('+['일','월','화','수','목','금','토'][dxd.getDay()]+')']); }
  var dlvX=document.getElementById('dlvTo').value.trim(); if(dlvX) aoa.push(['입고처', dlvX]);   /* 적었을 때만 (2026-12-29) */
  aoa.push(['비고', document.getElementById('remark').value||'']);
  var P=window.parent, fn='발주서_'+(_cur.vendorNm||'')+'_'+(_cur.poDt||'')+'-'+(_cur.poNo||'')+'.xlsx';
  function byLib(LIB){ var ws=LIB.utils.aoa_to_sheet(aoa); ws['!cols']=[{wch:6},{wch:12},{wch:36},{wch:18},{wch:6},{wch:8},{wch:8},{wch:10},{wch:10},{wch:12},{wch:8},{wch:12},{wch:10},{wch:12},{wch:8},{wch:20},{wch:12}]; var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb,ws,'발주서'); LIB.writeFile(wb,fn); }
  try{ if(P && P.ssLoadStyleXlsx){ P.ssLoadStyleXlsx(function(XS){ var LIB=XS||P.XLSX; if(LIB) byLib(LIB); else toast('엑셀 모듈을 못 불러왔습니다.','⚠️'); }); return; } }catch(e){}
  if(P && P.XLSX){ byLib(P.XLSX); return; } toast('엑셀 모듈은 물류관리 메인 안에서만 씁니다.','⚠️'); }

/* ── 📥 발주내역서 엑셀 (2026-12-10 사용자 캡처 「여기에 발주내역서엑셀출력 조건에 맞게 기간별 거래처 일자에 발주번호에 품목내용그대로 출력하게」) ──
   ★묶음 출력 (같은 날 사용자 캡처 「1번 해당 출력하고 아래 2번 내역 출력으로」 → 「묶음출력으로」) — ① 아래 목록의 발주서 한 줄 → 바로 밑에 ② 그 발주서의 품목 줄(위 표 내용), 발주서마다 되풀이.
     처음 판은 줄마다 거래처·일자·번호를 되풀이하는 «평평한 표»(필터용)였다 — 다시 그렇게 하자는 얘기가 나오면 이 이력 확인.
   조건 = 아래 목록 칸 그대로 : 조회기간(발주일자) · 거래처(이름 일부) · 매입전환(전체/미전환만/전환됨만 — 목록과 같은 판정 poCvDone). «품목 발주이력» 칸은 보지 않는다(날짜와 무관한 다른 보기).
   자료 = ① /mangr/poList.do(목록과 같은 문장 — 차례·금액·입고 현황이 화면 목록 그대로) + ② /mangr/poLineList.do(그 발주서들의 품목 줄 전부, 한 번). 발주서를 한 장씩 묻지 않는다.
   칸은 한 벌 : 발주일자·번호·거래처·담당(①만) | No·코드·품명·규격·입수(②만) | BOX·EA·합계수량 | 단가·금액·DC | 공급가·부가세·매입금액 | 서비스·비고·입고예정일·입고·남음·입고상태 | 매입전환(①만).
     ① 줄의 수량·공급가·부가세·매입금액·입고·남음 = 목록 값(발주서 머리) · 금액·DC·서비스 = 그 발주서 줄 합. ①은 굵게+바탕, ②는 엑셀 묶음(윤곽 1단계 — 왼쪽 [−]/[1] 로 접으면 목록만 남는다).
   입고예정일 = ① 목록과 같은 날(덜 들어온 줄의 가장 빠른 날, 없으면 발주서 예정일) · ② 그 줄에 따로 적은 날, 없으면 발주서 예정일. 남음 = 마감한 줄은 0. 금액은 저장된 값 그대로 */
function poExcelAll(){
  var fr=document.getElementById('frDt').value||'', to=document.getElementById('toDt').value||'', vn=(document.getElementById('findNm').value||'').trim(), fv=(document.getElementById('cvFilt')||{}).value||'';
  var btn=document.getElementById('btnXlsAll'); if(btn) btn.disabled=true;
  var done=function(){ if(btn) btn.disabled=false; };
  var body='fromDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)+'&findData='+encodeURIComponent(vn);
  var get=function(u){ return post(u, body).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); }); };
  Promise.all([ get('/mangr/poList.do'), get('/mangr/poLineList.do') ]).then(function(rs){ done();
    var pos=((rs[0]&&rs[0].data)||[]).filter(function(o){ return !fv || (poCvDone(o)?'Y':'N')===fv; }), by={};
    ((rs[1]&&rs[1].data)||[]).forEach(function(o){ var k=String(o.poSeq); (by[k]=by[k]||[]).push(o); });
    if(!pos.length){ toast('조건에 맞는 발주서가 없습니다.<br><span style="font-size:13px;color:#5a6b7a">'+esc(fr)+' ~ '+esc(to)+(vn?' · 거래처 「'+esc(vn)+'」':'')+(fv?' · '+(fv==='N'?'미전환만':'전환됨만'):'')+'</span>','ℹ️'); return; }
    var HD=['발주일자','번호','거래처','담당','No','코드','품명','규격','입수','BOX','EA','합계수량','단가','금액','DC','공급가','부가세','매입금액','서비스','비고','입고예정일','입고','남음','입고상태','매입전환'];
    /* 조건 줄 = 한 칸에 한 줄로 (2026-12-10 사용자 캡처 「표시 확인해줘」 — 칸마다 나눠 적었더니 좁은 칸(번호·No)에 걸려 「2026-12」「매입전」처럼 잘렸다). 오른쪽 칸이 비어 있어 글이 넘쳐 다 보인다 */
    var aoa=[['발주 내역서'],['조회기간 : '+fr+' ~ '+to+'    거래처 : '+(vn||'전체')+'    매입전환 : '+(fv==='N'?'미전환만':(fv==='Y'?'전환됨만':'전체'))+'    출력일 : '+today()],[],HD];
    var t={ box:0, ea:0, qty:0, amt:0, dc:0, sup:0, vat:0, tot:0, svc:0, inq:0, rem:0 }, ln=0, mstRows=[], dtlRows=[];
    pos.forEach(function(po){ var ls=by[String(po.poSeq)]||[], a=0, dc=0, sv=0;
      ls.forEach(function(o){ a+=n(o.amt); dc+=n(o.dcAmt); sv+=n(o.serviceQty); });
      var lnC=n(po.lineCnt), rem=n(po.remainSum), ins=n(po.inSum), cl=n(po.closeCnt);
      var st=!lnC?'':((ins<=0&&cl===0)?'미입고':((ins<=0&&cl>0)?'마감 '+cl+'/'+lnC:((rem<=0?'완료':'부분 입고')+(cl?' (마감 '+cl+')':''))));
      var hd=String(po.dueDt||'').replace(/[^0-9]/g,''), nx=String(po.dueNext||'').replace(/[^0-9]/g,''), due=(nx.length===8)?nx:(hd.length===8?hd:'');
      var cv=poCvDone(po)?('전환'+(po.purchNo?' '+d8(po.purchDt)+'-'+po.purchNo:'')):'미전환';
      t.box+=n(po.totBoxQty); t.ea+=n(po.totEaQty); t.qty+=n(po.totQty); t.amt+=a; t.dc+=dc; t.sup+=n(po.supplyAmt); t.vat+=n(po.vatAmt); t.tot+=n(po.totAmt); t.svc+=sv; t.inq+=ins; t.rem+=rem;
      mstRows.push(aoa.length);
      aoa.push([d8(po.poDt), po.poNo||'', po.vendorNm||'', po.mgrNm||'', '', '', '품목 '+(n(po.prodCnt)||ls.length)+'종', '', '', n(po.totBoxQty), n(po.totEaQty), n(po.totQty), '', a, dc, n(po.supplyAmt), n(po.vatAmt), n(po.totAmt), sv, po.remark||'', d8(due), ins, rem, st, cv]);
      var k=0; ls.forEach(function(o){ k++; ln++;
        var inq=n(o.inQty), lc=(o.closeYn==='Y'), lr=lc?0:Math.max(0, n(o.remainQty));
        dtlRows.push(aoa.length);
        aoa.push(['', '', '', '', k, o.prodCd||'', o.prodNm||'', o.spec||'', n(o.packQty), n(o.boxQty), n(o.eaQty), n(o.qty), n(o.unitPrice), n(o.amt), n(o.dcAmt), n(o.supplyAmt), n(o.vatAmt), n(o.totAmt), n(o.serviceQty), o.remark||'', d8(String(o.lineDueDt||o.dueDt||'').trim()), inq, lr, (lc?'마감':(n(o.remainQty)<=0?'완료':(inq>0?'부분 입고':'미입고'))), '']); }); });
    aoa.push(['합계', '', '발주서 '+pos.length+'건', '', '', '', '품목 '+ln+'줄', '', '', t.box, t.ea, t.qty, '', t.amt, t.dc, t.sup, t.vat, t.tot, t.svc, '', '', t.inq, t.rem, '', '']);
    var P=window.parent, fnm='발주내역서_'+fr.replace(/-/g,'')+'-'+to.replace(/-/g,'')+(vn?'_'+vn.replace(/[\\\/:*?"<>|]/g,''):'')+'.xlsx';
    function byLib(LIB){ var ws=LIB.utils.aoa_to_sheet(aoa), last=aoa.length, NC=HD.length, r, c, ad, cell;
      ws['!cols']=[{wch:11},{wch:6},{wch:18},{wch:8},{wch:5},{wch:12},{wch:36},{wch:18},{wch:6},{wch:8},{wch:8},{wch:10},{wch:10},{wch:12},{wch:8},{wch:12},{wch:10},{wch:12},{wch:8},{wch:20},{wch:11},{wch:8},{wch:8},{wch:12},{wch:20}];
      for(r=4;r<last;r++) for(c=8;c<NC;c++){ ad=LIB.utils.encode_cell({r:r,c:c}); cell=ws[ad]; if(cell && cell.t==='n') cell.z=(Math.round(cell.v)===cell.v ? '#,##0' : '#,##0.##'); }   /* 정수에 '#,##0.##' 를 주면 「195.」처럼 점이 남는다(같은 날 캡처) — 소수가 있을 때만 소수 자리 */
      var paint=function(r, st){ for(var c2=0;c2<NC;c2++){ var a2=LIB.utils.encode_cell({r:r,c:c2}); if(!ws[a2]) ws[a2]={ t:'s', v:'' }; ws[a2].s=st; } };
      paint(3, { font:{bold:true}, fill:{fgColor:{rgb:'D9EDF7'}}, alignment:{horizontal:'center'} });
      mstRows.forEach(function(r2){ paint(r2, { font:{bold:true}, fill:{fgColor:{rgb:'EAF2FB'}}, border:{ top:{style:'thin', color:{rgb:'7F9CC4'}} } }); });   /* ① 발주서 줄 = 굵게 + 옅은 파랑 + 윗선 */
      paint(last-1, { font:{bold:true}, fill:{fgColor:{rgb:'FFF3CD'}} });
      if(ws['A1']) ws['A1'].s={ font:{bold:true, sz:14} };
      var rw=[]; dtlRows.forEach(function(r3){ rw[r3]={ level:1 }; }); ws['!rows']=rw; ws['!outline']={ above:true };   /* ② 품목 줄 = 묶음(접기) — 요약(①)이 위 */
      var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb,ws,'발주내역서'); LIB.writeFile(wb,fnm); }
    try{ if(P && P.ssLoadStyleXlsx){ P.ssLoadStyleXlsx(function(XS){ var LIB=XS||P.XLSX; if(LIB) byLib(LIB); else toast('엑셀 모듈을 못 불러왔습니다.','⚠️'); }); return; } }catch(e){}
    if(P && P.XLSX){ byLib(P.XLSX); return; } toast('엑셀 모듈은 물류관리 메인 안에서만 씁니다.','⚠️'); })
   .catch(function(e){ done(); toast('발주내역서를 불러오지 못했습니다 — '+esc(e.message)+'<br><span style="font-size:13px;color:#5a6b7a">서버에 새 기능이 아직 안 올라갔으면(404) WAR 를 올린 뒤 됩니다.</span>','⚠️'); });
}
/* ── 매입전환 ── 발주서 → 매입전표(TBL_PURCHASE_*). 서버가 매입 등록과 같은 저장 경로를 타므로 재고 입고·단가 이력도 같이 생긴다 */
/* ── 매입전환 = 부분 입고 (2026-09-16 P1-b, 설계 docs/설계_발주잔량_부분입고_2026-09-16.md) ──
   줄마다 「발주 · 기입고 · 잔량 · 이번 입고」. 이번 입고는 잔량으로 채워 둔다 — 두 번째 전환은 저절로 나머지만.
   0 인 줄은 전표에서 빠진다. 잔량보다 많이 넣으면 초과 입고로 <표시만>(확인창 한 번, 막지 않는다 — 사용자 확정). */
var _cv=[];   // {poDtlSeq, prodCd, prodNm, packQty, poQty, inQty, remain, closeYn, box, ea, qty}
function cvOpen(){ if(!_cur){ toast('먼저 발주서를 저장하세요.','⚠️'); return; }
  _cv=_rows.filter(function(o){ return o.prodCd; }).map(function(o){ var pack=n(o.packQty)||1, inq=n(o.inQty), rem=(o.remainQty!=null?n(o.remainQty):n(o.qty)-inq);
    var q=(rem>0 && o.closeYn!=='Y')?rem:0, box=Math.floor(q/pack), ea=q-box*pack;
    return { poDtlSeq:o.poDtlSeq, prodCd:o.prodCd, prodNm:o.prodNm, packQty:pack, poQty:n(o.qty), inQty:inq, remain:rem, closeYn:o.closeYn||'N', box:box, ea:ea, qty:q, due:(lineDueOwn(o)||hdDue()), due0:(lineDueOwn(o)||hdDue()), lw:(o.whCd||'') }; });   /* due = 남는 수량의 입고예정일(고친 줄만 보낸다, 2026-12-09) */
  document.getElementById('cvInfo').innerHTML='<b>'+esc(_cur.vendorNm)+'</b> · 발주 '+d8(_cur.poDt)+'-'+esc(_cur.poNo)+' · 품목 '+_cv.length+'종';
  document.getElementById('cvDlv').value=document.getElementById('dlvTo').value.trim();   /* 발주서 화면에서 고른 기타입고처가 따라온다(아직 저장 안 한 것도) — cvWhSet 이 콤보를 맞춘다 */
  document.getElementById('cvDt').value=today();
  cvWhSet(document.getElementById('cvDlv').value ? hdWh() : (_cur.whCd||''), _cur.whNm||'');   /* 발주서에 정한 입고 창고로, 없으면 «기본창고»로 시작 (2026-12-17 「기본으로 보여주고 창고이동해서 진행하게」 — 종전엔 없으면 앞에 고르던 창고가 남았다) */   /* 발주서에 정한 입고 창고로 시작(2026-12-16) — 없으면 고르던 대로 */
  /* 발주서에서 줄마다 정한 입고 창고로 시작 (2026-12-18) — 전표 창고와 다를 때만 */
  if(cvLwOn()) _cv.forEach(function(r){ if(r.lw && r.lw!==cvWhCd() && cvWhOf(r.lw)) r.wh=[{ cd:r.lw, all:true }]; });
  cvWhNote();
  cvRender(); document.getElementById('cvPop').classList.add('on'); }
function cvRender(){ var h='', tq=0, cnt=0, lwOn=cvLwOn();
  _cv.forEach(function(r,i){ r.qty=n(r.box)*r.packQty+n(r.ea); if(r.qty>0){ tq+=r.qty; cnt++; }
    var over=(r.qty>0 && r.remain>=0 && r.qty>r.remain) ? r.qty-r.remain : 0;
    h+='<tr'+(r.closeYn==='Y'?' style="opacity:.55"':'')+'><td class="c ro">'+(i+1)+'</td><td class="c">'+esc(r.prodCd)+'</td><td class="l cvnm">'+esc(r.prodNm)+(r.closeYn==='Y'?' <span class="dim">(마감)</span>':'')+'</td>'
      +'<td class="ro">'+fmtQ(r.packQty)+'</td><td class="ro">'+fmtQ(r.poQty)+'</td><td class="ro">'+fmtQ(r.inQty)+'</td><td class="ro'+(r.remain<0?' low':'')+'">'+fmtQ(r.remain)+'</td>'
      +'<td class="cvin"><input value="'+fmtQ(r.box)+'" onchange="cvSet('+i+',\'box\',this.value)"></td><td class="cvin"><input value="'+fmtQ(r.ea)+'" onchange="cvSet('+i+',\'ea\',this.value)"></td>'
      +'<td class="ro'+(over?' low':'')+'" title="'+(over?('잔량보다 '+fmtQ(over)+' 많습니다 — 초과 입고(막지 않습니다)'):'')+'">'+fmtQ(r.qty)+(over?' ⚠':'')+'</td>'+cvDueTd(r,i)+(lwOn ? cvLwTd(r,i) : '')+'</tr>'; });
  document.getElementById('cvBody').innerHTML=h||'<tr><td colspan="'+(lwOn?12:11)+'" class="empty">품목이 없습니다.</td></tr>';
  var lth=document.getElementById('cvLwTh'); if(lth) lth.style.display=lwOn ? '' : 'none';
  var ltb=document.querySelector('#cvPop table.cvt'); if(ltb) ltb.style.minWidth=lwOn ? '880px' : '640px';
  var w=document.getElementById('cvWarn'), allDone=!!_cv.length && _cv.every(function(r){ return r.remain<=0 || r.closeYn==='Y'; });
  w.style.display=allDone?'block':'none';
  w.innerHTML=allDone?'잔량이 없습니다 — <b>이미 전부 입고(또는 마감)된 발주서</b>입니다. 추가로 들어온 것이 있으면 「이번 입고」에 수량을 넣으세요.':'';
  document.getElementById('cvSum').innerHTML='이번 입고 <b>'+fmtQ(tq)+'</b> · 전표에 들어갈 줄 <b>'+cnt+'</b>'+(cnt<_cv.length?' <span class="dim">(0 인 줄 '+(_cv.length-cnt)+'개는 빠집니다)</span>':''); }
function cvSet(i,f,v){ var r=_cv[i]; if(!r) return; r[f]=n(v);
  /* 이번 입고 수량을 줄여 «창고로 나눠 둔 수량»보다 작아지면 나눔을 지우고 알린다 (2026-12-16) — 조용히 딴 수량이 가지 않게 */
  r.qty=n(r.box)*r.packQty+n(r.ea);
  if(r.wh && r.wh.length){ var sq=0; r.wh.forEach(function(p){ if(!p.all) sq+=n(p.box)*r.packQty+n(p.ea); });
    if(sq>r.qty+1e-9){ r.wh=null; if(window._toast) _toast((r.prodNm||r.prodCd)+' — 수량이 줄어 창고 나눔을 지웠습니다. 다시 나누세요', 'warn'); } }
  cvRender(); }
function cvClose(){ document.getElementById('cvPop').classList.remove('on'); }
function cvGo(){ if(!_cur) return; var dt=document.getElementById('cvDt').value; if(!dt){ toast('매입일자를 고르세요.','⚠️'); return; }
  var items=cvLwItems();   /* 줄마다 창고별 조각 (2026-12-16) — 나눔이 없으면 종전과 같은 한 줄 */
  if(!items.length){ toast('이번에 들어온 수량이 없습니다.<br><span style="font-size:12.5px;color:#3d4d5c">「이번 입고」에 수량을 넣으세요.</span>','⚠️'); return; }
  /* 남는 수량의 입고예정일 (2026-12-09) — 고친 줄만 보낸다. 발주일자보다 빠르면 전표를 만들기 전에 돌려보낸다(전표만 생기고 날짜는 못 적는 일이 없게) */
  var dues=_cv.filter(function(r){ return cvLeft(r)>0 && r.poDtlSeq && r.due!==r.due0; }), poDv=d8(_cur.poDt), badDue=dues.filter(function(r){ return r.due && r.due<poDv; })[0];
  if(badDue){ toast('입고예정일이 발주일자보다 빠른 줄이 있습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(badDue.prodNm||badDue.prodCd)+' · 입고예정 '+esc(badDue.due)+' · 발주일자 '+esc(poDv)+'</span>','⚠️'); return; }
  var over=_cv.filter(function(r){ return r.qty>0 && r.remain>=0 && r.qty>r.remain; }).length;
  var dlv=document.getElementById('cvDlv').value.trim(), dlvChg=dlv!==String(_cur.dlvTo||'').trim();   /* 입고처 — 바뀌었을 때만 발주서에 저장 */
  var run=function(){
    var b={ poSeq:_cur.poSeq, purchDt:dt, whCd:cvWhCd(), whNm:cvWhNmTxt()||'물류창고', payGb:document.getElementById('cvPay').value, dlvTo:dlv, items:items };
    document.getElementById('cvGo').disabled=true;
    post('/mangr/poToPurchase.do', b, true).then(function(r){ return r.text().then(function(x){ if(!r.ok) throw new Error(x); return x; }); })
      .then(function(x){ var j={}; try{ j=JSON.parse(x); }catch(e){}
        var fin=function(dm){ cvClose();
          toast('매입전표를 만들었습니다.<br><span style="font-size:13px;color:#3d4d5c">매입일자 '+esc(dt)+' · 전표번호 <b>'+esc(j.purchNo||'')+'</b> · 품목 '+esc(j.rows||'')+'줄 · 수량 '+fmtQ(j.qty||0)+'</span><br><span style="font-size:12px;color:#6b7a89">매입 등록 화면에서 확인·수정할 수 있습니다. 발주서의 입고·잔량은 바로 반영됩니다.</span>'+dm,'✅');
          poLoad(_cur.poSeq); poOpen(_cur.poSeq); loadStockInfo(); };
        /* 전표는 이미 만들어졌다 — 입고처 저장이 안 돼도 전표는 그대로 두고 알려만 준다. 끝날 때까지 [매입전표 만들기]는 잠겨 있게 약속(promise)을 돌려준다 */
        var done=function(dm){ if(!dlvChg){ fin(dm); return; }
          var bad=function(m){ fin(dm+'<br><span style="font-size:12.5px;color:#c0392b">⚠ 입고처는 저장되지 않았습니다'+(m?' — '+esc(m):'')+'</span>'); };
          return post('/mangr/poDlvSet.do', { poSeq:_cur.poSeq, dlvTo:dlv }, true).then(function(r){ return r.json(); })
            .then(function(d){ if(d && d.result==='OK'){ fin(dm+'<br><span style="font-size:12.5px;color:#b85c00">📍 입고처를 발주서에 '+(dlv?'저장했습니다':'비웠습니다')+'.</span>'); } else bad(d&&d.msg); }, function(){ bad(''); }); };
        if(!dues.length) return done('');
        var dueBad=function(m){ return done('<br><span style="font-size:12.5px;color:#c0392b">⚠ 남는 수량의 입고예정일은 저장되지 않았습니다'+(m?' — '+esc(m):'')+'</span>'); };
        return post('/mangr/poLineDue.do', { poSeq:_cur.poSeq, items:dues.map(function(r){ return { poDtlSeq:r.poDtlSeq, dueDt:r.due }; }) }, true).then(function(r){ return r.json(); })
          .then(function(d){ if(d && d.result==='OK') return done('<br><span style="font-size:12.5px;color:#1d4f91">남는 수량의 입고예정일 <b>'+dues.length+'줄</b>을 적었습니다.</span>'); return dueBad(d&&d.msg); }, function(){ return dueBad(''); }); })
      .catch(function(e){ toast('매입전환 실패<br><span style="font-size:12.5px;color:#c0392b;white-space:pre-line">'+esc(e.message)+'</span>','⚠️'); })
      .finally(function(){ document.getElementById('cvGo').disabled=false; }); };
  /* ★만들기 전에 «창고가 맞는지» 묻는다 (2026-12-16 사용자 「창고가 맞는지 메세지 하고 진행하게」) — 늘 한 번. 초과 입고 경고도 이 창에 같이(확인창 두 번 안 뜨게).
       발주서에 정한 입고 창고와 다르면 빨간 줄. 취소하면 아무것도 안 만든다. */
  var whCd=cvWhCd(), whW=cvWhOf(whCd), whNm=cvWhNmTxt(), tq=0; items.forEach(function(x){ tq+=n(x.qty); });
  if(!whCd && _cvWh.length){ toast('입고 창고를 고르세요.','⚠️'); return; }   /* 창고 목록을 못 받았을 때는 막지 않는다(서버가 기본창고로 넣는다 — 종전 동작) */
  if(!whNm) whNm='기본창고';
  var poWhCd=_cur.whCd||'', whDiff=!!(poWhCd && poWhCd!==whCd);
  /* 줄 창고가 섞였으면 창고별로 (2026-12-16) — 전부 다른 한 창고로 보냈으면 그 창고를 크게(매입등록 저장 확인창과 같은 규칙) */
  var lg=cvLwOn() ? cvLwGroups(items) : [], split=lg.length>1, solo=(lg.length===1 && !lg[0].head) ? lg[0] : null, headNone=split && !lg.some(function(x){ return x.head; });
  var msg='<div style="font-size:13px;color:#3d4d5c;margin-bottom:6px">이 매입이 들어갈 창고'+(split ? ' <b style="color:#b45309">(전표 창고)</b>' : '')+'</div>'
    +'<div style="display:inline-block;padding:7px 16px;border-radius:10px;background:#fff7d6;border:2px solid #e0b93a;font-size:19px;font-weight:800;color:#1b4f86">🏬 '+esc(solo ? solo.lab : whNm)+'</div>'
    +(solo ? '<div style="margin-top:8px;color:#c0392b;font-weight:700">⚠ 위에서 고른 창고는 '+esc(whNm)+' 인데<br>모든 줄('+solo.n+'줄 · 수량 '+fmtQ(solo.q)+')을 '+esc(solo.lab)+' 로 보냅니다</div>' : '')
    +(headNone ? '<div style="margin-top:4px;font-size:12.5px;color:#c0392b;font-weight:700">위에서 고른 창고('+esc(whNm)+')로 들어가는 줄은 없습니다</div>' : '')
    +(split ? '<div style="margin:10px auto 0;display:inline-block;text-align:left;padding:8px 14px;border-radius:10px;background:#fff7e8;border:1px solid #f0cf9a;font-size:13.5px;line-height:1.8">'
        +'<div style="font-weight:800;color:#b45309">⚠ 창고가 나뉘어 들어갑니다</div>'
        +lg.map(function(x){ return '<div style="white-space:nowrap">🏬 <b>'+esc(x.lab)+'</b>'+(x.head?' <span style="color:#6b7a89">(전표 창고)</span>':'')+' — '+x.n+'줄 · 수량 <b>'+fmtQ(x.q)+'</b></div>'; }).join('')+'</div>' : '')
    +(!solo && !split && whW && whW.siteNm ? '<div style="font-size:12.5px;color:#6b7a89;margin-top:4px">'+esc(whW.siteNm)+(whW.hqYn==='Y' && whW.siteNm!=='본사'?' (본사)':'')+(whW.defaultYn==='Y'?' · 기본창고':'')+'</div>' : '')
    +(whDiff ? '<div style="margin-top:8px;color:#c0392b;font-weight:700;white-space:nowrap">⚠ 발주서의 입고 창고 : '+esc(_cur.whNm||poWhCd)+'</div>' : '')
    +(dlv ? '<div style="margin-top:8px;font-size:13px;color:#b85c00;font-weight:700;word-break:break-all">📍 입고처 : '+esc(dlv)+'</div>' : '')
    +'<div style="margin-top:10px;font-size:13px;color:#3d4d5c">매입일자 '+esc(dt)+' · 품목 '+_cv.filter(function(r){ return r.qty>0; }).length+'종'+(items.length>_cv.filter(function(r){ return r.qty>0; }).length ? ' (전표 '+items.length+'줄)' : '')+' · 수량 '+fmtQ(tq)+'</div>'
    +(over ? '<div style="margin-top:6px;color:#c0392b;font-size:13px">잔량보다 많이 넣은 줄이 <b>'+over+'개</b> 있습니다(초과 입고)</div>' : '')
    +'<div style="margin-top:10px;font-weight:700">'+(split ? '창고별 수량이 맞습니까?' : '창고가 맞습니까?')+'</div>';
  /* 2026-12-17 창고를 안 고르므로 «창고가 맞습니까» 는 묻지 않는다 — 잔량보다 많이 넣었을 때만 한 번 */
  if(false){ if(!over){ run(); return; }   /* 같은 날 되돌림 — 창고 확인창은 종전대로 늘 묻는다 */
    var om='잔량보다 많이 넣은 줄이 <b>'+over+'개</b> 있습니다(초과 입고).<br><span style="font-size:13px;color:#3d4d5c">매입일자 '+esc(dt)+' · 수량 '+fmtQ(tq)+'</span><br>그대로 만들까요?';
    if(window._confirmBox) _confirmBox({ msg:om, icon:'⚠️', okText:'그대로 만들기', okColor:'red', onOk:run }); else confirmBox(om, run); return; }
  if(window._confirmBox) _confirmBox({ msg:msg, icon:'🏬', okText:split ? '이대로 만들기' : '이 창고로 만들기', okColor:'blue', onOk:run });
  else confirmBox(msg, run); }
/* ── 시작 ── */
(function(){ var d=new Date(); document.getElementById('toDt').value=today(); d.setDate(1); d.setMonth(d.getMonth()-1); /* 지난달 1일부터 — 매입등록과 같게 (2027-01-01 「발주서관리도 기간 기본으로」 · 종전 = 이달 1일이라 1일에는 하루치만 보였다) */ document.getElementById('frDt').value=d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-01'; })();
loadMasters(); poNew(); poLoad();
/* 코드 칸 후보 목록은 fixed 로 떠 있으므로 표를 굴리거나 창 크기가 바뀌면 닫는다 (2026-09-10) */
(function(){ var g=document.querySelector('.gridwrap'); if(g) g.addEventListener('scroll', pinClose); window.addEventListener('resize', pinClose); })();
</script>
</body>
</html>
