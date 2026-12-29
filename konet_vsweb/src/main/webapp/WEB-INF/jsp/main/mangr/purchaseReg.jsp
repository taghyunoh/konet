<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%-- 메시지는 프로젝트 공통 컴포넌트를 쓴다 — 로그인 화면(base_login.jsp)과 같은 모양.
     SweetAlert 가 아니라 이 파일이 표준이다(_alertBox / _confirmBox / _toast). --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/prod-photo-view.js?v=20261225a"></script>   <%-- 상품 사진 보기 — 명세 표 상품코드 칸의 작은 사진 · 누르면 크게 (2026-12-24) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/trx-stmt.js?v=20261216"></script>   <%-- 거래처별 거래내역서 엑셀 (2026-12-10) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/list-items.js?v=20261211"></script>   <%-- 목록 「상품코드 같이보기」 (2026-12-11) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/trx-hist.js?v=20261217"></script>   <%-- 판매·매입 전표 수정이력 창 (2026-11-16) --%>
<%-- ★날짜 칸에 [◀][▶][오늘] 을 자동으로 붙인다 (2026-08-17 요청) — 화면 수정 0.
     브라우저 기본 달력의 ↑↓ 는 앞/뒤가 안 읽혀 엉뚱한 달로 넘어가는 일이 잦았다.
     빼려면 그 칸에 data-nonav="1" --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<%-- 거래처 입력검색 — 거래처 칸에 직접 쳐서 고른다(2026-08-01). [거래처] 팝업은 그대로 둔다. --%>
<%-- 회사 설정(기준정보관리 ▸ 회사 정보 수정의 「기능」) — window.konetSet (2026-09-11) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/comp-set.js?v=20260917"></script>
<%-- 거래명세서 양식 (2026-10-16 「매입등록에서 반품 등록에 대하여 거래명세서 인쇄」) — 판매등록과 같은 공용 파일. 매입용 라벨은 O.kind='purch' --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/stmt-sheet.js?v=20261027"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/vendor-pick.js?v=20260911"></script>
<%-- 팝업 창 끌어 옮기기 (2026-09-10) — 제목줄을 잡고 끈다 · 더블클릭 = 처음 자리 (asset/js/ui-popdrag.js 머리말) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-popdrag.js?v=20260910b"></script>
<%-- 상단 명세 표 높이 막대 (2026-09-10) — 합계줄 밑 막대를 아래로 끌면 늘고 위로 끌면 준다 (asset/js/ui-gridgrip.js 머리말) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-gridgrip.js?v=20261014"></script>
<%-- [2026-09-22] 아래 두 표(전표 목록·원장)에도 높이 막대 — 판매등록과 같게. 수금·지급등록과 같은 자리(합계 줄 밑)·같은 규칙 --%>
<script type="text/javascript">konetPopDrag('.pu-pop'); konetGridGrip('puGridWrap', 'puFootWrap', 'purchaseReg'); konetGridGrip('puListWrap', 'puSumBox', 'purchaseRegList'); konetGridGrip('lgWrap', 'lgFootWrap', 'purchaseRegLedger');</script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/vendor-quick.js?v=20260911"></script>
<!--
  매입등록 — 홀세일닥터 매입등록 이관 (2026-07-25 신설)
    · 상단 = 전표 입력(헤더 + 명세 그리드) / 하단 = 기간 전표 목록
    · 저장하면 TBL_PURCHASE_MST/DTL + 파생 TBL_STOCK_LEDGER + TBL_PROD_INPRICE_HST 가 함께 쌓인다
    · 설계 근거 : docs/매입등록_설계안.md
-->
<style>
  :root{ --pu-bd:#dbe2ea; --pu-teal:#137a6c; --pu-bg:#f5f7f9; }
  *{ box-sizing:border-box; }
  /* ★화면 시작 위치·글꼴 통일 (2026-08-03) — 셸(logistics_demo2.jsp)의 .panel 주석 참고 */
  html,body{ margin:0; padding:0; }
  /* 글자 크기 한 단계 키움(2026-07-25 요청) — 기준 13 → 14px. 이 14px 이 전 화면 공통 기준이 됐다(2026-08-03) */
  .pu-wrap{ padding:14px 11px 16px; font-family:'맑은 고딕','Malgun Gothic',sans-serif; font-size:14px; color:#1f2a37; }
  .pu-wrap h2{ margin:0 0 4px; font-size:20px; }
  .pu-sub{ color:#1f2a37; margin-bottom:12px; font-size:12.5px; font-weight:600; }
  .pu-card{ background:#fff; border:1px solid var(--pu-bd); border-radius:10px; padding:12px; margin-bottom:12px; }
  /* 검색·조건줄은 한 줄로 붙인다(2026-07-25 요청). 넘치면 이 줄만 가로 스크롤 */
  /* 전표 상태 꼬리표 (2026-12-24) — 신규(저장 전 새 전표)만 초록으로 보인다. 「기존 … 수정 중」 주황 꼬리표는 같은 날 뺐다
     (사용자 「입력시 표시 있으니 기존수정중 … 내용 제거」 — 새로 넣은 줄이 초록으로 보이므로) */
  .trx-st{ display:inline-block; flex:0 0 auto; margin-left:8px; padding:4px 12px; border-radius:14px; font-size:13px; font-weight:800; white-space:nowrap; line-height:1.35; }
  .trx-st:empty{ display:none; }
  .trx-st.new{ background:#e2f5e9; color:#14693b; border:1px solid #9bd3b0; }
  .pu-row{ display:flex; gap:8px; align-items:flex-end; flex-wrap:nowrap; overflow-x:auto; margin-bottom:8px; }
  #puDlvFld{ display:flex; align-items:center; gap:7px; flex:0 1 560px; min-width:260px; margin-left:10px; } #puDlvFld b{ font-size:12.5px; color:#b85c00; white-space:nowrap; }
  #puDlvFld input{ flex:1; min-width:0; height:30px; padding:0 9px; border:1px solid #f5d3a6; border-radius:6px; background:#fffaf2; color:#8f5a22; font-size:13px; font-weight:600; font-family:inherit; }
  .pu-fld{ display:flex; flex-direction:column; gap:3px; }
  .pu-fld label{ font-size:12px; font-weight:700; color:#1f2a37; white-space:nowrap; }
  .pu-fld input, .pu-fld select{ height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px; }
  /* 입고 창고 띠 (2026-12-16) — 노란 바탕 4px + 테두리 2px 를 box-shadow 로(자리 안 바꿈). 옆 칸과 안 붙게 좌우 여백만 */
  /* 위 글자(「🏬 입고 창고 · 본사」)는 뺐다(2026-12-16 사용자 「표시위에 텍스트 제거」) — 띠는 고르는 칸만 감싸고 옆 입력칸과 바닥을 맞춘다 */
  .pu-fld.pu-whfld{ margin:0 7px; }   /* 라벨 「최초입고」를 다시 달아 옆 칸과 같은 꼴 (2026-12-21) */   /* 노란 띠·테두리 제거 (2026-12-16 사용자 「노란 테두리는 제거」) — 칸 안 굵은 파란 글자만 남긴다 */
  .pu-fld.pu-whfld label{ color:#7a5200; font-weight:800; }
  .pu-fld.pu-whfld select{ font-weight:800; font-size:14px; color:#1b4f86; background:#e8f1fb; border-color:#9fbfe2; }   /* 바탕을 옅은 파랑으로 조금 표시 (2026-12-16 「바탕색 조금 표시나게」) */
  .pu-btn{ height:32px; border:1px solid var(--pu-bd); background:#fff; border-radius:7px; padding:0 12px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; }
  .pu-btn:hover{ border-color:var(--pu-teal); }
  .pu-btn.teal{ background:var(--pu-teal); color:#fff; border-color:var(--pu-teal); }
  /* 줄 창고 (2026-12-16) — 전표 창고를 따르는 줄은 흐린 글자, 다른 창고로 가는 줄은 주황 꼬리표 */
  .lwh{ display:inline-block; max-width:100%; overflow:hidden; text-overflow:ellipsis; padding:0 7px; border-radius:8px; font-size:13px; line-height:20px; cursor:pointer; color:#1b4f86; font-weight:700; background:#f4f8fc; border:1px solid #c3d3e4; white-space:nowrap; vertical-align:middle; }   /* 흐려서 안 보인다는 지적(2026-12-16 「사용자 희미하다고 함」) → 진한 파란 글 + 옅은 테두리(누를 수 있는 칸으로 보이게) */
  .lwh:not(.on)::after{ content:' ▾'; font-size:10px; color:#7f95ad; }
  .lwh:hover{ border-color:#1b4f86; background:#e8f1fb; }
  .lwh.on{ background:#fff1dc; color:#b45309; border:1px solid #f0cf9a; font-weight:800; }
  .lwh.on.hq{ background:#e3f3ee; color:#137a6c; border-color:#b5dccf; }
  .lwfrom{ font-size:12px; color:#4a5866; font-weight:600; white-space:nowrap; vertical-align:middle; }
  .lworg{ font-size:11.5px; color:#b45309; font-weight:700; cursor:default; }
  .pu-lwsum .org{ margin-top:3px; font-size:12.5px; color:#5b4a2a; }
  .pu-lwsum{ margin:6px 0 0; padding:6px 10px; border-radius:8px; background:#fff7e8; border:1px solid #f0cf9a; font-size:13px; color:#7a4a06; }
  .pu-lwsum b{ color:#b45309; }
  #puLwPop .box{ width:min(560px,96vw); }
  #puLwPop .lwrow{ display:flex; align-items:center; gap:8px; margin:9px 0; font-size:13.5px; }
  #puLwPop .lwrow > label{ flex:0 0 92px; color:#5b6875; font-weight:700; }
  #puLwPop select, #puLwPop input[type=text]{ border:1px solid var(--pu-bd); border-radius:6px; padding:5px 7px; font-size:14px; }
  #puLwPop input[type=text]{ width:74px; text-align:right; }
  #puLwPrev{ margin-top:8px; padding:8px 10px; border-radius:8px; background:#f3f7fb; border:1px solid #d9e3ee; font-size:13.5px; line-height:1.7; }
  .pu-btn.red{ color:#c0392b; border-color:#e3b4ae; }
  .pu-bal{ margin-left:auto; display:flex; gap:14px; align-items:center; font-size:12.5px; }
  .pu-bal b{ font-size:15px; color:#c0392b; }
  /* 명세 그리드 */
  /* 상단 명세 그리드 — 행수가 늘어도 화면이 안 흔들리게 높이 고정(2026-07-25 요청) */
  /* 기본 210px. 종전엔 아래 모서리(resize)로 늘리고 줄였다(2026-08-04 — 판매등록과 동일).
     ★[2026-09-10] 합계줄 밑 <높이 막대>로 바꿨다(ui-gridgrip.js — 모서리는 거기서 끈다) : 아래로 끌면 늘고 위로 끌면 준다 ·
       [▲ 줄이기][▼ 늘리기] · 더블클릭 = 이 210px · 고른 높이는 기억. 아래 max-height 도 막대가 풀어 창의 92% 까지. */
  .pu-grid{ height:210px; min-height:112px; max-height:70vh; resize:vertical;
            overflow:auto; scrollbar-gutter:stable; border:1px solid var(--pu-bd); border-radius:8px 8px 0 0; }
  /* 합계 — 그리드 바로 밑 고정. 가로 스크롤은 JS 가 그리드와 맞춘다 */
  .pu-foot{ overflow:hidden; scrollbar-gutter:stable; border:1px solid var(--pu-bd); border-top:0; border-radius:0 0 8px 8px; }
  /* ★그리드 표와 합계 표의 칸 맞춤(2026-08-04 — 판매등록과 동일한 방식):
       두 표 모두 table-layout:fixed + 같은 colgroup + 같은 min-width(colgroup 합 1764px — 2026-09-10 행 조작 칸 82→106, ✖ 삭제가 들어오며).
       화면이 그보다 넓으면 width:100% 로 우측 끝까지 늘어난다 — 남는 폭은 두 표가 같은 비율로
       나눠 갖고, scrollbar-gutter 로 세로 스크롤바 자리도 똑같이 예약해 어느 쪽도 밀리지 않는다. */
  .pu-foot table{ width:100%; min-width:1900px; table-layout:fixed; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .pu-foot td{ border:1px solid var(--pu-bd); padding:6px 4px; text-align:center; background:#137a6c; color:#fff; font-weight:800; }
  .pu-foot td.num{ text-align:right; }
  .pu-grid table{ width:100%; min-width:1900px; table-layout:fixed; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .pu-grid th{ background:#b9ded4; color:#0b4f43; font-weight:800; box-shadow:inset 0 -2px 0 #0e6657; border:1px solid var(--pu-bd); padding:7px 6px; position:sticky; top:0; z-index:2; }
  /* 컬럼 폭 조절 손잡이 — 머리글 오른쪽 경계를 끌면 그 칼럼이 늘고 줄어든다(bindColResize) */
  .pu-colrz{ position:absolute; top:0; right:-4px; width:8px; height:100%; cursor:col-resize; z-index:4; }
  .pu-colrz:hover{ background:rgba(19,122,108,.25); }
  /* 회사 설정으로 숨긴 칸(서비스·비고, 2026-09-11) — 폭 0 인 칸의 여백·선·글자를 걷는다(puFldApply) */
  .pu-grid .fh, .pu-foot .fh{ padding:0 !important; border-left:0 !important; border-right:0 !important; font-size:0 !important; overflow:hidden; }
  .pu-grid th.fh .pu-colrz{ display:none; }
  .pu-grid td{ border:1px solid var(--pu-bd); padding:2px 4px; text-align:center;
               overflow:hidden; text-overflow:ellipsis; }   /* 고정 폭이라 긴 품명은 …로 줄인다 */
  .pu-grid td.num{ text-align:right; }
  .pu-grid td.txt{ text-align:left; }
  .pu-grid input{ width:100%; border:0; background:transparent; font-size:13.5px; padding:4px 2px; text-align:right; }
  .pu-grid input:focus{ outline:2px solid #bfe3dc; border-radius:3px; }
  .pu-grid input.txt{ text-align:left; }
  .pu-grid tr.tot td{ background:#137a6c; color:#fff; font-weight:800; }
  .pu-grid .lnk{ color:#137a6c; text-decoration:underline; cursor:pointer; }
  .pu-grid .del{ color:#c0392b; cursor:pointer; font-weight:700; }
  /* 행 조작(삽입·위·아래) — 주문·발주 순서 그대로 입력하기 위한 열(2026-07-31, 판매등록과 같다) */
  /* 거래처 부가세 설정 표시 — 계산이 왜 그렇게 나왔는지 화면에서 바로 보이게(2026-08-03) */
  /* 거래처 목록의 거래유형 — 이 화면(매입)에는 그 유형 + '매입&매출' + 유형 미지정이 함께 보인다.
     섞여 있어도 한눈에 갈리게 색을 준다(2026-08-03 요청) */
  .vp-gb{ display:inline-block; white-space:nowrap; padding:1px 7px; border-radius:10px; font-size:11.5px; font-weight:800;
          background:#e9f4f1; color:#137a6c; border:1px solid #b9ded4; }
  .vp-gb.both{ background:#eef0ff; color:#3f43a8; border-color:#c9cdf3; }
  .vp-gb.none{ background:#f2f4f6; color:#8a97a4; border-color:#dde3e9; }
  .vat-tag{ display:inline-block; white-space:nowrap; margin-left:6px; padding:2px 8px; border-radius:10px; font-size:12.5px;
            font-weight:800; background:#eef3f2; color:#37475a; border:1px solid #cfd8e3; vertical-align:middle; }
  .vat-tag.inc { background:#eaf3ff; color:#1a56a8; border-color:#b9d3f2; }
  .vat-tag.free{ background:#fff1e8; color:#b45309; border-color:#f0c9a4; }
  .pu-grid td.no{ text-align:center; color:#8a97a4; font-weight:700; background:#fbfcfd; }
  /* 반품 줄 — 글자를 전부 빨강으로. 안쪽 input·select 까지 물려야 줄 전체가 빨갛게 보인다.
     배경까지 칠하면 입력칸이 묻혀 읽기 어려워, 아주 옅은 분홍만 깐다. */
  .pu-grid tr.ret td{ color:#c0392b; background:#fff5f4; }
  .pu-grid tr.ret td.no{ background:#ffe9e6; color:#c0392b; }
  /* 저장 전 새 줄 (2026-12-24 사용자 「기존것하고 저장전 자료구분이 안되서」) — 기존 전표를 열어 둔 채 새로 넣은 줄만 초록. 저장된 줄은 그대로(흰색) */
  .pu-grid tr.newln:not(.ret) td{ background:#ecf9f0; }
  .pu-grid tr.newln td.no{ background:#bfe8cd; color:#14693b; font-weight:800; box-shadow:inset 4px 0 0 #2e9e5b; }
  .pu-grid tr.ret input, .pu-grid tr.ret select, .pu-grid tr.ret .lnk{ color:#c0392b; font-weight:700; }
  .pu-grid td.ops{ white-space:nowrap; padding:2px 1px; }
  .pu-grid td.ops span{ display:inline-block; width:20px; height:20px; line-height:19px; margin:0 1px;
                        border:1px solid var(--pu-bd); border-radius:4px; cursor:pointer; font-size:11px; color:#37475a; background:#fff; }
  .pu-grid td.ops span:hover{ border-color:var(--pu-teal); color:var(--pu-teal); }
  /* 줄 삭제 ✖ — 맨 앞 번호 바로 뒤로 옮겼다(2026-09-10 요청, 종전엔 맨 끝 거래구분 칸). 빨강 + 옆 ＋ 와 조금 띄움 */
  .pu-grid td.ops span.del{ color:#c0392b; border-color:#e3b4ae; margin-right:5px; }
  .pu-grid td.ops span.del:hover{ color:#c0392b; border-color:#c0392b; background:#fdecea; }
  .pu-grid .hist{ cursor:pointer; font-size:13px; }
  .pu-grid .hist:hover{ filter:brightness(1.3); }
  /* ★이전 단가와 다른 줄 (2026-09-12 요청 · 09-12 원복 → 09-13 되살림) — 단가 칸 화살표 배지 + 그리드 밑 안내줄.
       ⚠값은 손대지 않는다. 「다르다」를 알리기만 한다 — 싸게 산 것도 비싸게 산 것도 정상 업무다. */
  .pu-grid td.prc{ padding:2px 2px; }
  .pu-grid td.prc .pwrap{ display:flex; align-items:center; gap:2px; }
  .pu-grid td.prc .pwrap input{ flex:1 1 auto; min-width:0; }
  .pu-grid .pchg{ flex:0 0 auto; font-size:11px; font-weight:800; line-height:1; padding:2px 3px; border-radius:4px; cursor:help; }
  .pu-grid .pchg.up{ color:#c0392b; background:#fdecea; border:1px solid #f3c4be; }
  .pu-grid .pchg.dn{ color:#1d4ed8; background:#eaf0ff; border:1px solid #c3d3f7; }
  /* 그리드 밑 안내줄 — 이전 단가와 다른 줄을 한 줄로 모아 준다(누르면 그 단가 칸으로) */
  .pu-prcwarn{ margin:6px 2px 0; padding:7px 10px; border:1px solid #f0c9a4; background:#fff8ef; border-radius:8px;
               font-size:12.5px; color:#8a4c0d; font-weight:700; line-height:1.6; }
  .pu-prcwarn .one{ display:inline-block; margin-right:12px; cursor:pointer; text-decoration:underline; }
  .pu-prcwarn .one:hover{ color:#c0392b; }
  .pu-mvmk{ display:inline-block; flex:0 0 auto; padding:0 4px; border-radius:6px; background:#fff1dc; border:1px solid #e0a04a; color:#b45309; font-size:11px; font-weight:800; white-space:nowrap; cursor:help; line-height:20px; }   /* 줄 창고 칸 — 최초입고에서 옮긴 수량 (2026-12-21) */
  #puHovTip{ position:fixed; z-index:400; display:none; max-width:460px; padding:8px 11px; background:#fff; border:2px solid #2a5298; border-radius:8px; box-shadow:0 6px 18px rgba(0,0,0,.22); font-size:12.5px; line-height:1.65; color:#1f2d3a; pointer-events:none; text-align:left; }
  #puHovTip .mv{ color:#b45309; font-weight:800; } #puHovTip .dim{ color:#6b7a89; }
  .pu-mvnote{ margin:6px 2px 0; padding:7px 10px; border:1px solid #e6b3ad; background:#fdf1ef; border-radius:8px; font-size:13px; color:#8a2d22; line-height:1.6; }
  .pu-mvnote b{ color:#c0392b; } .pu-mvnote a{ color:#1b4f86; font-weight:700; cursor:pointer; text-decoration:underline; margin-left:6px; }
  /* 입수가 마스터와 다른 줄 — 입수 칸 옆 ↻ (2026-10-31) */
  .packdiff{ display:inline-block; margin:0 4px 0 2px; padding:0 5px; border-radius:6px; background:#fdebd9; color:#b45309; font-weight:800; font-size:11px; cursor:pointer; }
  .packdiff:hover{ background:#f6cfa8; }
  /* 🔎 반품 대사 패널 (2026-10-16 사용자 「반품 처리하면 기존 게 없어져서 대사가 어려움 (예: 4개 중 2개)」)
       — 반품·원위치 전표 밑에 «원본 전표»의 전 줄을 읽기 전용으로 깔아 준다. 되돌린 줄은 붉게, 안 건드린 줄은 흐리게 */
  .pu-rtnref{ margin:6px 2px 0; border:1px solid #e3b0a9; background:#fff7f6; border-radius:8px; font-size:13.5px; color:#1f2a37; }
  .pu-rtnref .rh{ display:flex; align-items:center; gap:8px; padding:5px 10px; font-size:13px; font-weight:700; color:#8a2a22; border-bottom:1px solid #f1d4d0; }
  .pu-rtnref .rh.fold{ border-bottom:0; cursor:pointer; } .pu-rtnref .rh.fold:hover{ background:#fdecec; }
  .pu-rtnref .rh .x{ margin-left:auto; cursor:pointer; color:#8a98a8; font-size:15px; } .pu-rtnref .rh .x:hover{ color:#c0392b; }
  /* 표는 명세 그리드와 같은 글자·칸 (2026-10-16 사용자 「글자 폰트 2번을 1번처럼」) — 13.5px · 테두리 · 2px 4px */
  .pu-rtnref table{ width:100%; border-collapse:collapse; font-size:13.5px; white-space:nowrap; table-layout:fixed; }
  .pu-rtnref th, .pu-rtnref td{ padding:2px 4px; border:1px solid var(--pu-bd); text-align:center; overflow:hidden; text-overflow:ellipsis; }
  .pu-rtnref th{ background:#f3d9d6; color:#8a2a22; font-weight:800; padding:5px 4px; } .pu-rtnref td.num{ text-align:right; } .pu-rtnref td.txt{ text-align:left; }
  .pu-rtnref tr.hit td{ background:#fdecec; color:#8a2a22; font-weight:700; } .pu-rtnref tr.dim td{ color:#9aa6b2; background:#fff; }
  .pu-rtnref .cap{ padding:4px 10px 6px; font-size:12.5px; color:#5a6b7a; }
  /* 하단 목록 */
  /* 하단 목록 — 5행 고정 + 자동 스크롤(매출내역과 같은 방식) */
  .pu-list{ max-height:196px; overflow:auto; border:1px solid var(--pu-bd); border-radius:8px; }
  /* 🔎 품목 매입이력 (2026-11-05) — 품목 후보 · 거래처 묶음 줄 */
  #pphList{ position:absolute; left:0; right:0; top:100%; max-height:260px; overflow:auto; background:#fff; border:1px solid var(--pu-bd); border-radius:6px; box-shadow:0 8px 24px rgba(0,0,0,.15); z-index:60; display:none; min-width:360px; }
  #pphList div{ padding:5px 10px; cursor:pointer; font-size:13px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #pphList div:hover, #pphList div.sel{ background:#e3f2ee; }
  #puListBody tr.pphv td{ background:#dff0ee; border-top:2px solid #9fc9c0; font-weight:700; color:#125a4e; text-align:left; cursor:default; }
  #puListBody tr.pphi{ cursor:pointer; } #puListBody tr.pphi td.ret{ color:#a6241c; font-weight:700; }
  /* ★본문 목록만 max(…, vh) — 판매등록(salesReg #saListWrap)과 같은 이유·같은 날(2026-08-28) */
  #puListWrap{ max-height:max(196px, 30vh); }
  .pu-list table{ width:100%; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .pu-list th{ background:#b9ded4; color:#0b4f43; font-weight:800; box-shadow:inset 0 -2px 0 #0e6657; border:1px solid var(--pu-bd); padding:7px 8px; position:sticky; top:0; z-index:2; }
  .pu-list td{ border:1px solid var(--pu-bd); padding:6px 8px; text-align:center; }
  .pu-list td.num{ text-align:right; }
  .pu-list tr{ cursor:pointer; }
  .pu-list tr:hover td{ background:#f3f8f6; }
  .pu-list tr.on td{ background:#fdeef0; font-weight:700; }
  .pu-sum{ display:flex; gap:0; border:1px solid var(--pu-bd); border-top:0; border-radius:0 0 8px 8px; overflow:hidden; }
  .pu-sum div{ flex:1; padding:8px 10px; font-size:13.5px; }
  .pu-sum div.k{ background:#eef3f2; font-weight:700; flex:0 0 90px; text-align:center; }
  .pu-sum div.v{ text-align:right; font-weight:700; }
  /* 팝업 */
  .pu-pop{ display:none; position:fixed; inset:0; background:rgba(0,0,0,.35); z-index:200; }
  .pu-pop.on{ display:block; }
  .pu-origck{ display:inline-flex; align-items:center; gap:3px; margin-right:6px; padding:0 6px; border-radius:9px; background:#fff; border:1px solid #9fbfe2; color:#1b4f86; font-size:11.5px; font-weight:800; cursor:pointer; white-space:nowrap; vertical-align:1px; }
  .pu-origck input{ margin:0; width:13px; height:13px; }
  .pu-grid tr.orignote td{ background:#e8f1fb; color:#1b4f86; text-align:left; padding:5px 10px; font-size:12.5px; }
  .pu-grid tr.orig td{ background:#fbfdff; }   /* 📄 원본보기 체크 (2026-12-17) */
  .pu-pop .box{ background:#fff; width:min(940px,96vw); max-height:80vh; margin:6vh auto; border-radius:12px; display:flex; flex-direction:column; box-shadow:0 12px 40px rgba(0,0,0,.3); }
  .pu-pop .hd{ padding:12px 16px; border-bottom:1px solid var(--pu-bd); font-weight:800; display:flex; align-items:center; gap:8px; }
  /* ★padding-top 을 0 으로 (2026-08-03) — sticky 머리글은 이 영역의 '패딩 안쪽' 맨 위에 서기 때문에
     위쪽 여백 12px 구간으로 지나가는 줄이 머리글 위에 비쳐 보였다.
     표가 제목줄(.hd) 밑선에 딱 붙게 되는데, .hd 에 아래 테두리가 있어 그대로 깔끔하다. */
  .pu-pop .bd{ padding:0 16px 12px; overflow:auto; }
  .pu-pop .ft{ padding:10px 16px; border-top:1px solid var(--pu-bd); text-align:right; }
  .pu-pop table{ width:100%; border-collapse:collapse; font-size:12.5px; }
  /* ★머리글 고정 (2026-08-03 요청) — 목록을 내리면 어느 칸이 무엇인지 알 수 없었다.
     border-collapse 표에서는 sticky th 의 테두리가 같이 안 따라와 줄이 사라지므로
     box-shadow 로 아래·위 선을 그려 준다. */
  .pu-pop thead th{ background:#eef3f2; border:1px solid var(--pu-bd); padding:6px 8px;
                 position:sticky; top:0; z-index:5;
                 box-shadow:inset 0 1px 0 var(--pu-bd), inset 0 -1px 0 var(--pu-bd); }
  .pu-pop tbody td{ position:relative; z-index:1; }   /* 줄이 머리글을 덮지 않게 */
  .pu-pop td{ border:1px solid var(--pu-bd); padding:6px 8px; text-align:center; }
  .pu-pop td .vat-tag{ margin-left:0; }
  .pu-pop td.num{ text-align:right; }
  .pu-pop tr.pick{ cursor:pointer; }
  .pu-pop tr.pick:hover td{ background:#f3f8f6; }
  .pu-msg{ padding:10px; color:#5a6b7a; text-align:center; font-size:12.5px; }
  /* 원장 합계 — 스크롤 영역 밖에 고정 */
  .pu-lgfoot{ overflow:hidden; border:1px solid var(--pu-bd); border-top:0; border-radius:0 0 8px 8px; }
  .pu-lgfoot table{ width:100%; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .pu-lgfoot td{ border:1px solid var(--pu-bd); padding:7px 8px; text-align:right; background:#d9f0e0; font-weight:800; }
  .pu-lgfoot td:first-child{ text-align:center; }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「매입관리, 입고내역도」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 합계 줄 크림(#fcf8e3). 그 밖의 줄 색·배지·입력칸은 그대로 */
  .pu-grid th, .pu-list th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; border:1px solid #9fb6c3 !important; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
  .pu-grid td, .pu-list td{ border:1px solid #c9d3dc; }
  .pu-grid tr.tot td, .pu-foot td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:800; border:1px solid #c9d3dc; }   /* 합계 줄은 .pu-foot(별도 표) */
</style>

<div class="pu-wrap">
  <h2>🧾 매입등록</h2>
  <div class="pu-sub">거래처를 고르고 상품을 넣으면 전표가 생깁니다. 저장 시 <b>재고(수불원장)</b>와 <b>매입단가 이력</b>이 함께 기록됩니다.
    <span style="font-weight:600;color:#3d4d5c">상품을 담으면 그 거래처의 <b>지난 매입 단가·비고</b>를 물려받고, 단가가 이전과 다르면 <b>▲▼</b> 로 알려 줍니다.</span></div>

  <!-- ========== 전표 입력 ========== -->
  <div class="pu-card">
    <div class="pu-row">
      <%-- 날짜 옆 [◀][▶][오늘] 은 **공통 ui-datenav.js 가 자동으로** 붙인다(2026-08-17) — 여기서 만들지 않는다 --%>
      <div class="pu-fld" style="flex:0 0 232px"><label>매입일자</label><input type="date" id="puDt" onchange="puNextNo()"></div>
      <div class="pu-fld" style="flex:0 0 90px"><label>전표번호</label><input type="text" id="puNo" readonly style="background:#f5f7f9"></div>
      <%-- 거래처 = 직접 입력검색(거래처명·코드·별칭·대표·담당 부분일치). 목록을 훑어보려면 [거래처] 버튼. --%>
      <div class="pu-fld" style="flex:0 0 220px"><label>거래처</label><input type="text" id="puVenNm" placeholder="거래처명 입력 또는 [거래처]" title="거래처명·코드·별칭·대표자·담당자로 검색합니다. ↑↓ 로 고르고 Enter."><span id="puVatTag" class="vat-tag" style="display:none"></span></div>
      <%-- 거래처 코드 (2026-10-19 사용자 「여기도 추가해 줘」) — 같은 이름이 두 코드일 때 구분. 값은 puVenNm 의 data-cd 를 따라간다(puVenCdWatch) --%>
      <div class="pu-fld" style="flex:0 0 74px"><label>코드</label><input type="text" id="puVenCd" readonly tabindex="-1" style="background:#f5f7f9; color:#5a6b7a; text-align:center" title="거래처 코드 — 같은 이름이 두 코드로 있을 때 구분합니다"></div>
      <button class="pu-btn teal" onclick="puVenOpen()">거래처</button>
      <button class="pu-btn" onclick="puVenNew()" title="없는 거래처를 이 자리에서 바로 등록합니다">＋신규</button>
      <%-- 매입분 = 그 매입처에서 이미 사 온 품목(매입전표 + 매입단가이력)을 중복 없이.
           체크한 순서 그대로 명세에 담긴다 — 판매등록의 [납품분]과 같은 장치(2026-07-31). --%>
      <button class="pu-btn teal" onclick="puDlvOpen()" title="이 매입처에서 사 온 품목 목록에서 골라 담기">매입분</button>
      <%-- 발주분 (2026-09-16 P1-b 2단계) — 잔량이 남은 발주 줄을 골라 담는다. 담긴 줄은 발주 연결(poSeq/poDtlSeq)을 들고 가서 저장하면 발주서에 입고·잔량이 잡힌다 --%>
      <button class="pu-btn teal" onclick="puPoOpen()" title="발주했는데 아직 안 들어온 줄에서 골라 담기 — 저장하면 발주서에 입고·잔량이 잡힙니다">발주분</button>
      <%-- 매입분 반품 (2026-10-16) — 이 거래처에서 매입한 줄을 불러와 체크하고 반품 수량만 넣어 반품 줄로 담는다. 비고에 매입 일자-번호가 자동으로 적힌다 --%>
      <button class="pu-btn" style="color:#c0392b; border-color:#e3b0a9" onclick="puRtnOpen()" title="이 거래처에서 매입한 줄을 불러와 반품으로 담기 — 반품 수량만 넣으면 됩니다. 매입 전표는 그대로 두고 새 반품 전표가 열립니다. 저장하면 재고에서 빠집니다">↩ 매입분 반품</button>
      <%-- 반품 원위치 버튼은 «반품 줄이 든 저장 전표»를 불러왔을 때만 보인다 (2026-10-16 사용자 「표시는 선택 후 반품 자료가 있을 때만」) — puApply/puNew 가 켜고 끈다 --%>
      <button class="pu-btn" id="puUndoBtn" style="display:none; color:#1b5e9e; border-color:#a9c4e3" onclick="puRtnUndoOpen()" title="반품했던 줄을 다시 매입으로 되돌리기(원위치) — 반품 전표는 그대로 두고 새 전표(매입)가 열립니다. 저장하면 재고가 다시 늘고 매입액이 돌아옵니다">↪ 반품 원위치</button>
      <div class="pu-fld" style="flex:0 0 120px"><label>담당자</label><input type="text" id="puMgrNm" readonly style="background:#f5f7f9"></div>
      <%-- ★입고 창고를 눈에 띄게 (2026-12-16 사용자 「매입등록 화면 창고 칸도 구분되게 해줘요」) — 발주서 매입전환 창과 같은 모양 : 노란 띠 + 굵은 파란 글 · 사업장별 묶음 · 기본창고 ★.
           라벨 옆에 고른 창고의 사업장(본사 = 초록 · 지사 = 주황)이 붙는다(puWhMark). 띠는 box-shadow 라 줄 높이·옆 칸 자리를 안 바꾼다. --%>
      <div class="pu-fld pu-whfld" id="puWhFld" style="flex:0 0 150px"><label title="이 전표 상품이 처음 들어온 창고 — 그 뒤 다른 창고로 옮긴 것은 줄 끝 창고 칸에 마우스를 올리면 보입니다">최초입고<span id="puDpNote" style="color:#6b3fa0"></span></label><select id="puWhNm" title="이 전표 상품이 처음 들어온 창고(최초입고) — 재고가 여기로 들어옵니다" onchange="puDpChange(); puWhMark(); puLwSync()"></select></div>
      <%-- 일괄등록 (2026-08-06 요청) — 거래처는 그대로 두고 일자만 바꿔 여러 상품을 한 번에 전표로 저장 --%>
      <button class="pu-btn teal" onclick="puBatchOpen()" title="거래처가 선택된 상태에서 일자만 바꿔 여러 상품을 한 번에 전표로 저장합니다">일괄등록</button>
      <%-- 발주서 (2026-10-30 사용자 「매입등록에서 해당 자료에 대하여 발주서 정보 보여줘요, 일괄등록 옆에」) — 이 전표의 줄이 들고 있는 발주 연결(poSeq)로 발주서를 읽어 보여 준다.
           [발주분]으로 담았거나 발주서관리 [매입전환]으로 만든 전표만 발주서가 있다. 서버는 그대로(/mangr/poDetail.do). --%>
      <button class="pu-btn" id="puPoiBtn" onclick="puPoiOpen()" title="이 전표에 연결된 발주서 보기 — 발주 수량 · 기입고 · 잔량 · 이 전표 수량 · 🖨 발주서 인쇄">📋 발주서</button>
      <%-- ☑ 사진보기 (2026-12-24 사용자 「매입,판매,발주서 사진 내용 사진보기 체크하면 보이게로 변경」) — 꺼 두면(처음) 상품 사진이 안 보인다. 동작은 prod-photo-view.js(.ppv-ck).
           자리 = [📋 발주서] 단추 옆(같은 날 사용자 캡처 「발주서 옆으로」 — 처음엔 작업 단추 줄의 「거래내역서 엑셀」 뒤였다). --%>
      <label class="ppv-ckl" style="margin:0 0 7px 4px" title="체크하면 상품코드 앞에 상품 사진이 보입니다(명세 표 · 상품 선택 창). 사진을 누르면 크게 봅니다 — 사진은 상품코드 등록에서 넣습니다"><input type="checkbox" class="ppv-ck" data-ppk="pu"> 사진보기</label>
      <div class="pu-bal">
        <span>현잔고 <b id="puBalNow">0</b></span>
        <span>거래후잔고 <b id="puBalAfter">0</b></span>
      </div>
    </div>

    <%-- 합계는 스크롤 영역 밖(그리드 바로 밑)에 둔다 — 안에 두면 행이 적을 때 빈 공간 위에 떠서
         그리드 중간에 걸린 것처럼 보인다(2026-07-25 요청). 두 표의 열 너비는 같은 colgroup 으로 맞추고
         가로 스크롤은 JS 로 동기화한다. --%>
    <div class="pu-grid" id="puGridWrap">
      <table>
        <colgroup><col style="width:38px"><col style="width:106px"><col style="width:126px"><col style="width:320px"><col style="width:140px"><col style="width:70px"><col style="width:70px"><col style="width:80px"><col style="width:85px"><col style="width:95px"><col style="width:70px"><col style="width:95px"><col style="width:85px"><col style="width:100px"><col style="width:60px"><col style="width:110px"><col style="width:40px"><col style="width:80px"><col style="width:136px"></colgroup>
        <thead><tr>
          <th>No</th><th title="✖ 이 줄 삭제 · ＋ 이 줄 위에 삽입 · ▲▼ 순서 바꾸기">행(✖/＋/▲▼)</th><th>상품코드</th><th><label class="pu-origck" style="display:none" title="체크하면 위 표 자체가 «원본 매입전표» 보기로 바뀝니다 — 창고 때문에 나뉜 줄을 품목당 한 줄로 합치고 줄 끝 창고 칸에 창고별 수량. 보기 전용이라 고치려면 체크를 푸세요"><input type="checkbox" id="puOrigCk" onchange="puOrigToggle(this.checked)">원본보기</label> 품명(단가이력조회)</th>
          <th>[입수량]규격</th><th>BOX수량</th><th>EA수량</th>
          <th>합계수량</th><th>단가</th><th>금액</th>
          <th>DC</th><th>공급가</th><th>부가세</th>
          <th>매입금액</th><th>서비스</th><th>비고</th>
          <th>행사</th><th>거래구분</th><th id="puLwTh" title="이 줄 상품이 처음 들어온 창고(최초입고). 칸에 마우스를 올리면 그 뒤 창고 이동 경로·수량이 보입니다. 🔁숫자 = 최초입고에서 옮긴 수량">최초입고</th>
        </tr></thead>
        <tbody id="puBody"></tbody>
      </table>
    </div>
    <div id="puGridPager" style="padding:5px 2px 0; text-align:center; min-height:22px"></div>
    <div class="pu-foot" id="puFootWrap">
      <table>
        <colgroup><col style="width:38px"><col style="width:106px"><col style="width:126px"><col style="width:320px"><col style="width:140px"><col style="width:70px"><col style="width:70px"><col style="width:80px"><col style="width:85px"><col style="width:95px"><col style="width:70px"><col style="width:95px"><col style="width:85px"><col style="width:100px"><col style="width:60px"><col style="width:110px"><col style="width:40px"><col style="width:80px"><col style="width:136px"></colgroup>
        <tbody><tr class="tot">
          <td colspan="5">■ 합계</td>
          <td class="num" id="tBox">0</td><td class="num" id="tEa">0</td><td class="num" id="tQty">0</td>
          <td></td><td class="num" id="tAmt">0</td><td class="num" id="tDc">0</td>
          <td class="num" id="tSup">0</td><td class="num" id="tVat">0</td><td class="num" id="tTot">0</td>
          <td class="num" id="tSvc">0</td><td colspan="3"></td><td id="tLw"></td>
        </tr></tbody>
      </table>
    </div>

    <%-- ★이전 단가와 다른 줄 안내 (2026-09-12 요청 「이전 단가와 다를 경우 메세지나 이전 단가를 표시」)
         — 줄이 없으면 자리째 숨는다(puPrcWarnRender). 저장을 막지 않는다. --%>
    <div id="puLwSum" class="pu-lwsum" style="display:none"></div>
    <div id="puPrcWarn" class="pu-prcwarn" style="display:none"></div>
    <div id="puMvNote" class="pu-mvnote" style="display:none"></div>
    <%-- 입수가 상품마스터와 다른 줄 안내 (2026-10-31 사용자 「입수수량 수정하고 이 내용 수정하는데 합계수량이 변경 안 되네요」) —
         전표 줄은 저장 때 입수를 따로 들고 있어 마스터를 고쳐도 옛 전표는 그대로다. [마스터 입수로 맞추기]를 누르면 BOX × 새 입수 + EA 로 합계수량·금액이 다시 계산된다(저장은 사람이). --%>
    <div id="puPackWarn" class="pu-prcwarn" style="display:none"></div>
    <%-- 🔎 반품 대사 — 이 전표의 반품·원위치 줄이 가리키는 «원본 전표»를 통째로 보여 준다(읽기 전용). 비고의 「매입 일자-번호」「반품 일자-번호 원위치」로 찾는다 --%>
    <div id="puRtnRef" class="pu-rtnref" style="display:none"></div>

    <div class="pu-row" style="margin-top:10px">
      <div class="pu-fld" style="flex:1 1 320px"><label>매입메모</label><input type="text" id="puRemark" style="width:100%"></div>
      <div class="pu-fld" style="flex:0 0 110px"><label>지급구분</label>
        <select id="puPayGb"><option>현금</option><option>카드</option><option selected>외상</option><option>계좌이체</option></select>
      </div>
      <div class="pu-fld" style="flex:0 0 120px"><label>지급액</label><input type="text" id="puPayAmt" value="0" style="text-align:right" oninput="puCalc()"></div>
      <button class="pu-btn" onclick="puPayFill()">매입액</button>
      <div class="pu-fld" style="flex:0 0 120px"><label>할인액</label><input type="text" id="puDcAmt" value="0" style="text-align:right" oninput="puCalc()"></div>
      <button class="pu-btn" onclick="puDcFill()">털기</button>
    </div>

    <div class="pu-row" style="margin-top:4px">
      <button class="pu-btn teal" onclick="puNew()">＋ 신규등록</button>
      <button class="pu-btn" onclick="puSave()">💾 저장</button>
      <button class="pu-btn" onclick="puReload()">🔄 새로고침</button>
      <button class="pu-btn red" onclick="puDelete()">✖ 삭제하기</button>
      <button class="pu-btn" onclick="puPrtOpen()" title="이 전표의 거래명세서 — 판매등록과 같은 양식(공급자 = 거래처 · 공급받는자 = 우리 회사). 반품 전표도 됩니다">🖨 거래명세서</button>
      <button class="pu-btn" id="puMvBtn" onclick="puMvOpen()" title="이 전표 품목의 창고 이동 내역(어느 창고에서 → 어느 창고로 몇 개)을 봅니다. 옮기는 곳은 창고별재고관리 ▸ 창고별 재고현황입니다.">🔁 창고이동</button>
      <%-- 📥 거래내역서 엑셀 (2026-12-10 사용자 「매입등록하고, 판매등록에서 특정거래처별 거래내역서 각각 엑셀출력」) — 아래 목록의 검색기간 · 거래처 칸 그대로. 자리 = 작업 단추 줄 끝(같은 날 사용자 캡처 「위치 표시로 이동」 — 처음엔 [리스트조회] 옆). 거래처마다 시트 한 장(asset/js/trx-stmt.js) --%>
      <button class="pu-btn" onclick="konetTrxStmt({gb:'P', from:'puFrom', to:'puTo', find:'puFindNm', comp:this.getAttribute('data-comp'), btn:this})" data-comp="<c:out value='${sessionScope.s_comp_nm}'/>" title="업체에 주는 거래내역서를 엑셀로 받습니다 — 아래 목록의 검색기간 · 거래처 칸으로 — 매입 전표 상품 줄(일자 · 번호 · 상품명 · 규격 · 수량 · 단가 · 공급가액 · 부가세 · 합계, 날마다 일계 · 끝에 합계).&#10;거래처 칸에 이름을 넣으면 그 거래처만(여러 곳이 걸리면 거래처마다 시트 한 장), 비워 두면 한 번 묻고 모든 거래처를 시트 하나씩으로 냅니다.&#10;담당 · 내부 비고 · 거래처 코드는 싣지 않습니다.">📥 거래내역서 엑셀</button>
      <span id="puState" class="trx-st new"></span><span id="puNewLn" class="trx-st new" style="margin-left:6px"></span>
      <%-- 입고처 (2026-12-29 「매입전환하면 여기도 보여야」 → 「메모가 길어서 아래 표시에」) — 연결된 발주서에 적은 «판매처로 바로 가는 곳». 보기만 — 발주서에 적었을 때만 나타난다(puDlvSync). 고치는 곳은 발주서 관리 --%>
      <span id="puDlvFld" style="display:none"><b>📍 입고처</b><input type="text" id="puDlvTo" readonly tabindex="-1"></span>
      <span style="margin-left:auto; color:#8a97a4; font-size:11.5px"
            title="상품칸에 바로 입력해 ↑↓·Enter 로 고르고, Enter 로 다음 칸/다음 줄, ↑↓ 로 줄을 오갑니다">⌨ 상품칸 입력검색 · Enter 다음칸 · ↑↓ 줄이동 · Ctrl+S 저장 · Alt+N 신규</span>
    </div>
  </div>

  <!-- ========== 하단 : 좌 전표목록 / 우 거래처 원장 ========== -->
  <div style="display:flex; gap:12px; align-items:flex-start">
  <div class="pu-card" style="flex:1 1 auto; min-width:0">
    <div class="pu-row">
      <span style="font-weight:700">Total : <span id="puTotal">0</span></span>
      <div class="pu-fld" style="flex:0 0 140px"><label>검색기간</label><input type="date" id="puFrom"></div>
      <div class="pu-fld" style="flex:0 0 140px"><label>&nbsp;</label><input type="date" id="puTo"></div>
      <div class="pu-fld" style="flex:0 0 200px"><label>거래처</label><input type="text" id="puFindNm" placeholder="거래처명" title="검색기간 안에서 이 거래처 전표만 찾습니다 (2026-11-09)"></div>
      <%-- 🔎 품목 매입이력 (2026-11-05 「매입등록도 같은 식으로」) — 코드·상품명을 치면 아래 목록이 「거래처 줄 → 그 거래처 전표 줄」로(날짜 무관). 지우고 [리스트조회]면 보통 목록 --%>
      <div class="pu-fld" style="flex:0 0 230px; position:relative"><label title="품목 매입이력 — 코드·상품명을 치고 고르면 아래 목록이 그 품목의 매입 내역(거래처별)로 바뀝니다. 코드는 끝까지 치면 바로 조회">품목</label><input type="text" id="pphQ" placeholder="품목 매입이력 — 코드·상품명" autocomplete="off" oninput="pphSuggest()" onkeydown="pphKey(event)" onblur="setTimeout(pphHide,150)"><div id="pphList"></div></div>

      <button class="pu-btn teal" onclick="puLoad()">리스트조회</button>
      <%-- ☑ 상품코드 같이보기 (2026-12-11 사용자 「하단 클릭하면서 상품코드가 무엇인지 조회하는데 … 체크 상품코드같이보기 로 하단내용에 상단내용 같이보는 조회」)
           — 켜면 전표 줄 밑에 그 전표의 품목 줄(코드·품명·규격·구분·수량·단가·금액). 모양 = asset/js/list-items.js · 줄 자료 = /mangr/trxStatLines.do(원래 있던 조회) --%>
      <label class="itl-ck" style="height:32px; flex:0 0 auto" title="켜면 아래 목록의 전표 줄 밑에 그 전표의 상품(코드·품명·수량·단가·금액)이 같이 보입니다 — 전표를 하나씩 눌러 보지 않아도 됩니다"><input type="checkbox" id="puItl" onchange="puItlToggle()"> 상품코드 같이보기</label><label class="itl-ck" style="display:none" title="켜면 아래 목록의 품목 줄을 품목당 한 줄로 합쳐 봅니다 — 창고 때문에 나뉜 줄(같은 상품·구분·단가)을 더해 «원본 매입전표» 모양으로. 「상품코드 같이보기」도 함께 켜집니다"><input type="checkbox" id="puItlOrig" onchange="puItlOrigToggle()"> 원본보기</label>
      <%-- 🕘 수정이력 (2026-11-16 「매입등록도 같이」) — 판매등록과 같은 창(asset/js/trx-hist.js) --%>
      <button class="pu-btn" style="margin-left:auto" onclick="konetTrxHist({kind:'purch', title:'매입', single:true, seq:(_cur&&_cur.purchSeq)||null, open:function(s){ pphOpen(s, null); }})" title="아래 목록에서 고른(위에 불러온) 매입전표의 수정이력 — 누가 언제 등록·수정·삭제했는지, 저장한 판마다 품목·금액 (2026-11-17)">🕘 수정이력</button>
      <%-- 🗑 삭제 전표 (2026-11-25 「여기에 삭제전표 어디서 보나요」) — 검색기간의 지운 매입전표 목록 + 되살리기 --%>
      <button class="pu-btn" onclick="pdlOpen()" title="지운 매입전표 — 왼쪽 검색기간에 매입일자가 있거나 그 기간에 지운 전표를 모아 봅니다. 그 자리에서 되살릴 수 있습니다.">🗑 삭제 전표</button>
    </div>
    <%-- 🔎 품목 매입이력 요약 줄 (도구줄 아래, 표 위) --%>
    <div id="pphHead" style="display:none; margin:2px 0 6px; font-size:13px; color:#37475a"></div>
    <div class="pu-list" id="puListWrap">
      <table>
        <thead><tr>
          <th style="width:70px">복사저장</th><th style="width:110px">매입일시</th><th style="width:64px">번호</th>
          <%-- 거래처명은 폭을 지정해 줄인다(2026-08-04 — 판매등록과 동일) --%>
          <th style="width:70px" title="거래처 코드 — 같은 이름이 두 코드로 있을 때 구분합니다 (2026-10-19)">코드</th><th style="width:220px">거래처명</th><th style="width:84px">담당사원</th><th style="width:64px">상품수</th>
          <th style="width:110px">금액</th><th style="width:104px" title="전표 상품이 처음 들어온 창고 — 마우스를 올리면 그 뒤 창고 이동 경로·수량">최초입고</th><th style="width:84px">등록자</th>
        </tr></thead>
        <tbody id="puListBody"><tr><td colspan="10" class="pu-msg">[리스트조회]를 누르세요.</td></tr></tbody>
      </table>
    </div>
    <div id="puPager" style="padding:6px 2px; text-align:center; min-height:26px"></div>
    <div class="pu-sum" id="puSumBox">
      <div class="k">매입계</div><div class="v" id="sPurch">0</div>
      <div class="k">반품계</div><div class="v" id="sRet">0</div>
      <div class="k">지급계</div><div class="v" id="sPay">0</div>
      <div class="k">할인계</div><div class="v" id="sDc">0</div>
      <div class="k">미지급</div><div class="v" id="sUnpaid">0</div>
    </div>
  </div>

  <!-- 거래처 원장(분개장) — 거래처를 고르면 그 거래처의 일자별 매입·지급·잔고 -->
  <%-- 460→680px (2026-08-04 — 판매등록과 동일) — 왼쪽 목록은 그만큼 자동으로 줄어든다 --%>
  <div class="pu-card" style="flex:0 0 680px">
    <div style="display:flex; align-items:center; gap:8px; margin-bottom:8px">
      <b>원장</b>
      <span style="margin-left:auto; font-size:11.5px; color:#5a6b7a">* 일자를 클릭하면 그 날 매입품목이 보입니다.</span>
    </div>
    <div style="border:1px solid var(--pu-bd); border-radius:6px; padding:6px 8px; margin-bottom:6px; font-size:12.5px">
      <b>거래처명</b> <span id="lgVen" style="margin-left:8px">—</span>
    </div>
    <%-- 원장 스크롤 : 머리글 고정 + 합계는 스크롤 영역 밖(항상 보임). 지급등록 화면과 같은 규격 --%>
    <div class="pu-list" id="lgWrap" style="max-height:max(300px, 38vh); border-radius:8px 8px 0 0">
      <table>
        <%-- 균형 배분(2026-08-04 — 판매등록과 동일) --%>
        <colgroup><col style="width:96px"><col><col style="width:88px"><col style="width:112px"><col style="width:88px"><col style="width:122px"></colgroup>
        <thead><tr><th>일자</th><th>매입</th><th>DC</th><th>지급</th><th>할인</th><th>잔고</th></tr></thead>
        <tbody id="lgBody"><tr><td colspan="6" class="pu-msg">거래처를 선택하세요.</td></tr></tbody>
      </table>
    </div>
    <div class="pu-lgfoot" id="lgFootWrap">
      <table>
        <%-- 균형 배분(2026-08-04 — 판매등록과 동일) --%>
        <colgroup><col style="width:96px"><col><col style="width:88px"><col style="width:112px"><col style="width:88px"><col style="width:122px"></colgroup>
        <tbody id="lgFoot"></tbody>
      </table>
    </div>
  </div>
  </div>
</div>

<!-- 거래처 선택 팝업 -->
<div class="pu-pop" id="puVenPop">
  <div class="box" style="width:min(1140px,96vw)"><%-- 총판매·총매입 칼럼이 늘어 기본(940)보다 넓게 --%>
    <div class="hd">거래처 선택
      <input type="text" id="puVenQ" placeholder="거래처명·코드·별칭·대표자" style="flex:1; height:30px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px" oninput="puVenRender()">
    </div>
    <%-- 총매입·총판매 표시(2026-08-04) — 정렬(총매입 순)의 근거가 화면에 보이게. 매입 화면이라 매입을 앞에 --%>
    <div class="bd"><table><thead><tr><th style="width:78px">코드</th><th>거래처명</th><th style="width:96px">거래유형</th><th style="width:74px">부가세</th><th style="width:108px">총매입</th><th style="width:108px" title="정산서 매출 + 판매전표를 모두 더한 금액입니다. 숫자에 마우스를 올리면 내역이 보입니다.">총판매</th><th style="width:110px">별칭</th><th style="width:92px">대표자</th><th style="width:88px">담당사원</th></tr></thead>
      <tbody id="puVenBody"></tbody></table></div>
    <div class="ft" style="justify-content:space-between"><span style="display:flex;gap:6px"><button class="pu-btn" id="puVenAllBtn" onclick="puVenAll(!_venAll)" title="끄면 매입 거래처(+유형 미지정)만 보입니다">전체</button><button class="pu-btn teal" onclick="puVenNew()">＋ 신규 거래처</button></span><button class="pu-btn" onclick="puVenClose()">닫기</button></div>
  </div>
</div>

<!-- 상품 선택 팝업 — ✔칸으로 여러 상품을 체크해 한꺼번에 담을 수 있다(2026-08-06 요청, 매입분 팝업과 같은 방식).
     줄 클릭 = 종전 그대로 그 상품 한 건 즉시 담기. -->
<div class="pu-pop" id="puProdPop">
  <div class="box">
    <div class="hd">상품 선택
      <input type="text" id="puProdQ" placeholder="상품코드·상품명" style="flex:1; height:30px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px" oninput="puProdRender()">
      <label class="ppv-ckl" title="체크하면 상품코드 앞에 상품 사진이 보입니다(명세 표 · 상품 선택 창). 사진을 누르면 크게 봅니다 — 사진은 상품코드 등록에서 넣습니다"><input type="checkbox" class="ppv-ck" data-ppk="pu"> 사진보기</label>
    </div>
    <div class="bd"><table><thead><tr><th style="width:44px" title="체크한 순서대로 한꺼번에 담습니다">✔</th><th style="width:110px">상품코드</th><th>상품명</th><th style="width:110px">규격</th><th style="width:60px">입수</th><th style="width:90px">매입가</th></tr></thead>
      <tbody id="puProdBody"></tbody></table></div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span id="puPickInfo" style="font-size:12.5px; color:#137a6c; font-weight:700"></span>
      <span style="margin-left:auto"></span>
      <button class="pu-btn teal" onclick="puProdMultiApply()" title="체크한 상품을 순서대로 명세에 담습니다. BOX수량은 1로 채워집니다">확인 — 선택 담기</button>
      <button class="pu-btn" onclick="puProdClose()">닫기</button>
    </div>
  </div>
</div>

<!-- 일괄등록 팝업 (2026-08-06 요청) —————————————————————————————
     거래처는 '선택된 상태' 그대로 두고, 위의 매입일자만 바꿔 여러 상품을 한 번에 전표로 만든다.
       · [상품코드] 탭   = 상품마스터를 코드순으로 — ✔ 체크한 순서대로 담긴다. BOX수량 1.
       · [최근 매입내역] 탭 = 이 거래처에서 사 온 내역을 최근 일자부터 일자별로 —
         일자 머리줄의 ✔ 가 그 날 전체선택. 수량·단가는 그때 그대로.
       · [명세에 담기] = 화면에 올려 확인 후 저장 / [일괄저장] = 그 자리에서 바로 전표 저장. -->
<div class="pu-pop" id="puBatchPop">
  <div class="box" style="width:min(1600px,97vw)">
<%-- 머리줄 글자·버튼 높이 30px 통일 — 한 선상 정렬(2026-08-06 요청) --%>
    <div class="hd" style="align-items:center">일괄등록 — <span id="btVen" style="color:#137a6c">—</span>
      <span class="pu-btn" style="pointer-events:none; background:#f1f5f4; height:30px; line-height:28px; padding:0 10px">매입일자</span>
      <input type="date" id="btDt" style="height:30px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13px" onchange="puBatchDtHint();puBatchRender()">
      <span id="btDtHint" style="font-size:12px; font-weight:700; color:#c0392b; line-height:30px"></span>
      <%-- 담을 내용 비우기 (2026-08-06) — [전체 초기화]만 여기에. 일자별 삭제는 왼쪽 일자 머리줄의 ✖ 로 --%>
      <button class="pu-btn red" style="height:30px; line-height:1; padding:0 10px" onclick="puBatchDelAll()" title="담을 내용을 모두 비웁니다">전체 초기화</button>
      <%-- [일괄저장]은 상단 우측(✕ 옆) 배치 (2026-08-06 확정 — 판매·매입 동일). 누르면 확인창이 먼저 뜬다 --%>
      <span style="margin-left:auto; display:flex; align-items:center; gap:8px">
        <%-- 버튼 너비(112px)만큼 왼쪽으로 — ✕ 와 붙어 잘못 누르는 것 방지(2026-08-06 요청) --%>
        <button class="pu-btn teal" style="min-width:112px; height:30px; line-height:1; margin-right:112px" onclick="puBatchApply()" title="담을 내용을 일자별 전표로 한 장씩 바로 저장합니다 (확인창이 먼저 뜹니다)">💾 일괄저장</button>
        <span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puBatchClose()">✕</span>
      </span>
    </div>
    <div class="bd">
      <%-- 좌 = 담을 내용(전표 미리보기, 넓게) / 우 = 상품 목록 (2026-08-06 요청 — 입력 내용이 많이 보이게 2단).
           오른쪽에서 체크하면 왼쪽에 순서대로 쌓이고, [일괄저장]이 일자별 전표로 저장한다. --%>
      <div style="display:flex; gap:12px; align-items:flex-start; margin-top:10px">
        <div style="flex:1 1 58%; min-width:0">
          <div style="font-size:12.5px; font-weight:800; color:#37475a; margin:0 0 4px">⤒ 담을 내용
            <span style="font-weight:600; color:#8a97a4">— 오른쪽 목록에서 체크한 상품이 순서대로 쌓입니다. 확인 후 [일괄저장]</span></div>
          <div style="height:60vh; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px">
            <table>
              <%-- 세부 줄의 일자 칸 없음 (2026-08-06) — 저장 일자는 📅 머리줄(매입일자)이 전부인데,
                   원천일자 칸이 저장 일자처럼 읽혀 혼동을 줬다 --%>
              <%-- 순서(▲▼)는 코드 앞 (2026-08-06 요청 — 명세 그리드의 행 조작 열과 같은 자리) --%>
              <thead><tr><th style="width:36px">#</th><th style="width:52px" title="▲▼ 순서 조정(같은 일자 안)">순서</th><th style="width:106px">상품코드</th><th>상품명</th>
                <th style="width:104px">[입수량]규격</th><th style="width:58px">BOX</th><th style="width:58px">EA</th><th style="width:64px">합계</th><th style="width:82px">단가</th><th style="width:92px">금액</th><th style="width:34px"></th></tr></thead>
              <tbody id="btSelBody"><tr><td colspan="11" class="pu-msg">오른쪽 목록에서 체크하면 여기에 순서대로 담깁니다.</td></tr></tbody>
            </table>
          </div>
        </div>
        <div style="flex:1 1 42%; min-width:0">
          <div style="display:flex; gap:6px; margin:0 0 6px">
            <button class="pu-btn" id="btTab1" onclick="puBatchTab(1)">상품코드</button>
            <button class="pu-btn" id="btTab2" onclick="puBatchTab(2)">최근 매입내역</button>
            <input type="text" id="btQ" placeholder="상품코드·상품명" style="flex:1; height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px" oninput="puBatchRender()">
          </div>
          <div style="height:56vh; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px">
            <table>
              <thead id="btHead"></thead>
              <tbody id="btBody"></tbody>
            </table>
          </div>
          <div style="margin-top:6px; font-size:12px; color:#3d4d5c">
            체크하면 위 <b>매입일자</b>로 담깁니다 — <b>일자를 바꿔 체크하면 일자별 전표로 나뉘고</b>, [일괄저장]이 전표를 일자마다 한 장씩 저장합니다.
            상품코드 탭은 BOX수량 1, 최근 매입내역 탭은 그때의 수량·단가 그대로. 담긴 줄은 왼쪽에서 고치거나 ✖ 로 뺍니다.
          </div>
        </div>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="font-size:12.5px; color:#137a6c; font-weight:700" id="btCnt"></span>
      <span style="margin-left:auto"></span>
      <button class="pu-btn" style="min-width:112px" onclick="puBatchClose()">닫기</button>
    </div>
  </div>
</div>

<!-- 매입분 검색 팝업 (2026-07-31) —————————————————————————————
     그 매입처에서 이미 사 온 품목을 중복 없이 모아 보여준다(매입전표 + 매입단가이력).
       · 체크한 '순서'가 곧 명세 줄 순서다. 체크 칸에 1,2,3… 이 찍혀 순서를 눈으로 확인한다.
       · [매입분제외] = 앞으로 이 목록에 안 나오게 한다(거래처별). 매입 이력은 그대로 둔다.
       · 판매등록의 [납품분]과 같은 표를 쓰되 GB='P' 로 갈린다 — 매출에서 뺀 게 매입에 영향 없다. -->
<!-- 발주서 보기 팝업 (2026-10-30) — 이 전표에 연결된 발주서(여러 장이면 차례로). 읽기 전용 · 🖨 인쇄는 poPrint.jsp 새 창 -->
<%-- 줄 창고 — 이 줄(전체 또는 일부 수량)을 다른 창고로 (2026-12-16) --%>
<div class="pu-pop" id="puLwPop">
  <div class="box">
    <div class="hd">🏬 이 줄 입고 창고
      <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puLwClose()">✕</span></span>
    </div>
    <div class="bd" style="padding-top:10px">
      <div class="lwrow"><label>품목</label><div id="lwProd" style="text-align:left"></div></div>
      <div class="lwrow"><label>이 줄 수량</label><div id="lwQty" style="text-align:left"></div></div>
      <div class="lwrow"><label>보낼 창고</label><select id="lwWh" onchange="puLwPrev()" style="min-width:200px;font-weight:800;color:#1b4f86"></select></div>
      <div class="lwrow" style="display:none"><label>수량</label> <%-- 2026-12-17 「낱개 창고도 지정하게 수량은 무시하고」 — 줄 창고는 «줄 전체»만. 전체/일부 고르기는 감춘다(늘 전체) — 수량을 나누는 것은 「창고 이동」 화면 --%>
        <label style="flex:0 0 auto;font-weight:600;color:#1f2d3a;cursor:pointer"><input type="radio" name="lwMode" id="lwAll" checked onchange="puLwPrev()"> 전체</label>
        <label style="flex:0 0 auto;font-weight:600;color:#1f2d3a;cursor:pointer"><input type="radio" name="lwMode" id="lwPart" onchange="puLwPrev()"> 일부만</label>
      </div>
      <div class="lwrow" id="lwPartRow" style="display:none"><label>보낼 수량</label>
        <span id="lwBoxWrap">BOX <input type="text" id="lwBox" inputmode="decimal" oninput="puLwPrev()"></span>
        <span id="lwEaWrap">EA <input type="text" id="lwEa" inputmode="decimal" oninput="puLwPrev()"></span>
      </div>
      <div id="puLwPrev"></div>
    </div>
    <div class="ft"><button class="pu-btn teal" onclick="puLwApply()">적용</button> <button class="pu-btn" onclick="puLwClose()">닫기</button></div>
  </div>
</div>
<!-- 🔁 창고이동 팝업 (2026-12-18 사용자 「매입등록에서도 창고이동만 별도 볼 수 있게 팝업으로」) — 이 전표 품목의 창고 이동(REF_GB MOVE)만, 보기 전용 -->
<div class="pu-pop" id="puMvPop">
  <div class="box" style="width:min(980px,97vw)">
    <div class="hd">🔁 창고 이동 — <span id="mvTitle" style="font-weight:600;color:#137a6c"></span>
      <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puMvClose()">✕</span></span>
    </div>
    <div class="bd" id="mvBody" style="max-height:70vh"><div class="pu-msg">불러오는 중…</div></div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="font-size:12.5px; color:#5a6b7a">이 전표 품목의 매입일자 이후 창고 이동만 보입니다(보기 전용). 옮기거나 취소하는 곳은 창고별 재고현황입니다.</span>
      <span style="margin-left:auto"></span>
      <button class="pu-btn" onclick="puMvGoStock()">🏬 창고별 재고현황으로</button>
      <button class="pu-btn" onclick="puMvClose()">닫기</button>
    </div>
  </div>
</div>
<div class="pu-pop" id="puPoiPop">
  <div class="box" style="width:min(1120px,97vw)">
    <div class="hd">📋 발주서 — <span id="poiTitle" style="font-weight:600;color:#137a6c">이 전표에 연결된 발주서</span>
      <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puPoiClose()">✕</span></span>
    </div>
    <div class="bd" id="poiBody" style="max-height:72vh"><div class="pu-msg">불러오는 중…</div></div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="font-size:12.5px; color:#5a6b7a">「이 전표」 = 지금 명세에서 그 발주 줄에 연결된 수량(반품은 −). 기입고는 저장된 전표 기준이라 저장 전 줄은 안 들어 있습니다.</span>
      <span style="margin-left:auto"></span>
      <button class="pu-btn" onclick="puPoiClose()">닫기</button>
    </div>
  </div>
</div>
<!-- 발주분 팝업 (2026-09-16 P1-b 2단계) — 잔량이 남은 발주 줄. 매입분 팝업과 같은 뼈대. 이번 입고 기본값 = 잔량 -->
<div class="pu-pop" id="puPoPop">
  <div class="box" style="width:min(1360px,97vw)"><%-- 1180 → 1360 : 「남는 수량 · 입고예정일」 칸만큼 (2026-12-09) --%>
    <div class="hd">발주분 — 아직 안 들어온 발주 줄에서 골라 담기
      <label style="font-size:12.5px; font-weight:400; margin-left:12px; cursor:pointer; display:flex; align-items:center; gap:4px"><input type="checkbox" id="poAllVen" onchange="puPoLoad()"> 다른 거래처 발주도 보기</label>
      <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puPoClose()">✕</span></span>
    </div>
    <div class="bd">
      <div style="display:flex; gap:6px; margin-bottom:8px">
        <input type="text" id="poQ" placeholder="발주번호·거래처·상품코드·상품명·규격" style="flex:1; height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px" oninput="puPoRender()">
        <button class="pu-btn" onclick="puPoRender()">🔍</button>
      </div>
      <div style="max-height:420px; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px">
        <table>
          <thead><tr>
            <th style="width:46px"><input type="checkbox" id="poAll" onchange="puPoAll(this.checked)"></th>
            <th style="width:106px; white-space:nowrap">발주</th><th style="width:130px">거래처</th><th style="width:100px">상품코드</th><th>상품명</th><th style="width:100px">규격</th>
            <th style="width:48px">입수</th><th style="width:84px">단가</th><th style="width:70px">발주</th><th style="width:70px">기입고</th><th style="width:70px">잔량</th>
            <th style="width:96px" title="이번에 들어온 수량 — 잔량으로 채워 둡니다. 실제 들어온 만큼 고치세요">이번 입고</th>
            <th style="width:176px" title="이번에 다 안 들어오는 줄 — 남는 수량이 들어올 날. 고치면 전표를 저장할 때 그 발주 줄의 입고예정일로 적습니다(로그인 알림·공지사항이 그 날로 뜹니다)">남는 수량 · 입고예정일</th>
          </tr></thead>
          <tbody id="poBody"><tr><td colspan="13" class="pu-msg">불러오는 중…</td></tr></tbody>
        </table>
      </div>
      <div style="margin-top:8px; font-size:12.5px; color:#3d4d5c">
        체크한 <b>순서대로</b> 명세에 담깁니다. 이번 입고는 <b>잔량</b>으로 채워 둡니다 — 실제 들어온 만큼 고치세요. 저장하면 발주서에 입고·잔량이 잡힙니다.<br>일부만 들어온 줄은 끝 칸에 <b>남는 수량</b>이 보입니다 — 그 수량이 들어올 날을 <b>입고예정일</b>에 적어 두면 전표를 <b>저장할 때</b> 발주서에 같이 적힙니다(발주서 관리 [매입전환] 창과 같습니다). <span id="poPickInfo" style="color:#137a6c; font-weight:700"></span>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="font-size:12.5px; color:#5a6b7a" id="poCnt">0줄</span>
      <span style="margin-left:auto"></span>
      <button class="pu-btn teal" id="poOk" onclick="puPoApply()">확인 — 순서대로 담기</button>
    </div>
  </div>
</div>
<%-- ↩ 매입분 반품 (2026-10-16 사용자 「매입등록에서 매입한 내역을 불러와서 해당 제품만 클릭하고 반품 수량만 입력한 후 날짜를 반품하는 날짜로 등록」)
     그 거래처에서 기간 안에 매입한 줄(/mangr/purchaseRtnSrc.do)을 보여 주고, 체크한 줄을 «반품» 줄로 담는다. 반품 수량은 매입 수량으로 채워 두고 일부 반품이면 고친다.
     비고에 「매입 일자-번호」가 자동으로 적혀 어느 매입을 되돌린 것인지 남는다(사용자 「메모 기능을 많이 이용」). 발주분 창(puPoPop)과 같은 장치. --%>
<div class="pu-pop" id="puRtnPop">
  <div class="box" style="width:min(1180px,97vw)">
    <div class="hd"><span id="rtHd">↩ 매입분 반품 — <span id="rtVen" style="color:#137a6c"></span> 의 매입·반품 줄을 불러와 반대로 담기 <small style="font-weight:400; color:#5a6b7a; margin-left:6px">매입 줄 → 반품 · 반품 줄 → 매입(원위치)</small></span>
      <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puRtnClose()">✕</span></span>
    </div>
    <div class="bd">
      <div style="display:flex; gap:6px; margin-bottom:8px; align-items:center; flex-wrap:wrap">
        <%-- 반품 일자 (2026-10-16 사용자 「반품하면 일단 시스템 날짜를 보여주고 변경할 수 있게 … 반품 전표 별도 발행」) — 새 반품 전표의 일자. 열 때마다 오늘로 채운다 --%>
        <label style="font-size:12.5px; font-weight:700; color:#c0392b" id="rtDtLab">반품 일자</label>
        <input type="date" id="rtDt" style="height:32px; border:2px solid #c0392b; border-radius:6px; padding:0 6px; font-weight:700" title="새 반품 전표에 들어갈 일자 — 오늘(시스템 날짜)로 채워 둡니다. 실제 반품한 날짜로 바꾸세요">
        <span style="width:1px; height:24px; background:var(--pu-bd); margin:0 4px"></span>
        <label style="font-size:12.5px; font-weight:700">매입일자</label>
        <input type="date" id="rtFr" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 6px"> <span>~</span>
        <input type="date" id="rtTo" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 6px">
        <button class="pu-btn" onclick="puRtnLoad()">🔍 조회</button>
        <label style="font-size:12.5px; font-weight:700; margin-left:8px">구분</label>
        <select id="rtGb" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px" title="담길 줄의 거래구분 — 둘 다 재고에서 빠지고 매입액이 줍니다"></select>
        <%-- 매입 전표로 좁히기 (2026-10-16 사용자 「반품을 설정하고 해당 일자에 선택 내용 품목만 보이게」) — 일자-번호 하나를 고르면 그 전표의 줄만. 목록의 매입 칸을 눌러도 된다 --%>
        <label style="font-size:12.5px; font-weight:700; margin-left:8px">보기</label>
        <select id="rtKind" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px" onchange="puRtnRender()" title="매입 줄만 또는 반품 줄만 걸러 봅니다 (2026-10-16)"><option value="">전체</option><option value="P">매입 줄만</option><option value="R">반품 줄만</option></select>
        <label style="font-size:12.5px; font-weight:700; margin-left:8px">매입 전표</label>
        <select id="rtSlip" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px; max-width:220px" onchange="puRtnRender()" title="매입 일자-번호 하나를 고르면 그 전표의 줄만 보입니다"><option value="">전체</option></select>
        <label style="font-size:12.5px; cursor:pointer; display:flex; align-items:center; gap:4px; margin-left:4px" title="체크한 줄만 남겨 확인합니다"><input type="checkbox" id="rtOnlyPick" onchange="puRtnRender()"> 체크한 줄만</label>
        <input type="text" id="rtQ" placeholder="상품코드·상품명·규격·매입번호" style="flex:1; min-width:200px; height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px" oninput="puRtnRender()">
      </div>
      <div style="max-height:420px; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px">
        <table>
          <thead><tr>
            <th style="width:46px"><input type="checkbox" id="rtAll" onchange="puRtnAll(this.checked)"></th>
            <th style="width:118px; white-space:nowrap">전표</th><th style="width:56px">구분</th><th style="width:100px">상품코드</th><th>상품명</th><th style="width:100px">규격</th>
            <th style="width:48px">입수</th><th style="width:84px">단가</th><th style="width:70px">수량</th><th style="width:60px" title="매입 줄 : 이 창으로 이미 반품한 수량(원위치한 만큼은 뺀다) · 반품 줄 : 이미 원위치한 수량 — 비고의 일자-번호로 셈">기반품</th><th style="width:110px">비고</th>
            <th style="width:96px" title="담을 수량 — 매입 줄은 «남은 수량»(매입 − 기반품), 반품 줄은 반품 수량으로 채워 둡니다. 일부면 고치세요">담을 수량</th>
          </tr></thead>
          <tbody id="rtBody"><tr><td colspan="12" class="pu-msg">불러오는 중…</td></tr></tbody>
        </table>
      </div>
      <div style="margin-top:8px; font-size:12.5px; color:#3d4d5c">
        체크한 <b>순서대로</b> 담깁니다 — 매입 줄은 <b>반품</b>으로, 반품 줄은 <b>매입(원위치)</b>으로. 담을 수량은 매입 줄이면 <b>남은 수량</b>(매입 − 기반품 + 원위치), 반품 줄이면 <b>아직 원위치 안 한 수량</b>으로 채워 둡니다 — 일부면 고치세요.
        비고에 <b>「매입 일자-번호」</b>가 자동으로 적힙니다. 확인을 누르면 <b>매입 전표는 그대로 두고</b> 같은 거래처의 <b>새 반품 전표</b>(일자 = 위 반품 일자)가 열립니다 — 저장하면 재고에서 빠집니다. <span id="rtPickInfo" style="color:#137a6c; font-weight:700"></span>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="font-size:12.5px; color:#5a6b7a" id="rtCnt">0줄</span>
      <span style="margin-left:auto"></span>
      <button class="pu-btn teal" id="rtOk" onclick="puRtnApply()">확인 — 반품 전표로 담기</button>
    </div>
  </div>
</div>
<%-- 🖨 거래명세서 (2026-10-16 「매입등록에서 반품 등록에 대하여 거래명세서 인쇄 — 판매등록 거래명세서와 동일, 안 내용만 조금 다름」)
     양식은 판매등록과 같은 공용 파일(asset/js/stmt-sheet.js)이고 O.kind='purch' 로 라벨만 바뀐다(매입액·지급·순매입액). 공급자 = 거래처, 공급받는자 = 우리 회사. --%>
<div class="pu-pop" id="puPrtPop">
  <div class="box" style="width:min(520px,96vw)">
    <div class="hd">🖨 거래명세서 (매입)
      <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puPrtClose()">✕</span></span>
    </div>
    <div class="bd" style="display:flex; flex-direction:column; gap:10px; font-size:13.5px">
      <label style="display:flex; align-items:center; gap:8px"><span style="width:90px; font-weight:700">출력 형태</span>
        <select id="prtMode" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px; flex:1">
          <option value="both">공급받는자 보관용 + 공급자 보관용 (한 장에 두 부)</option>
          <option value="two">두 부 따로</option>
          <option value="b1">공급받는자 보관용 한 부</option>
          <option value="r1">공급자 보관용 한 부</option>
        </select></label>
      <label style="display:flex; align-items:center; gap:8px; cursor:pointer" title="매입 줄과 반품 줄이 섞인 전표에서 반품 줄만 명세서로 — 합계도 반품 줄만으로 냅니다"><input type="checkbox" id="prtOnlyRtn"> <b>반품 줄만 찍기</b> (매입 줄은 뺌)</label>
      <label style="display:flex; align-items:center; gap:8px; cursor:pointer"><input type="checkbox" id="prtRtn"> 반품액·순매입액 줄 찍기 (메모 줄 옆)</label>
      <label style="display:flex; align-items:center; gap:8px; cursor:pointer"><input type="checkbox" id="prtVat"> 부가세 칸 따로 (공급가 · 부가세)</label>
      <label style="display:flex; align-items:center; gap:8px; cursor:pointer"><input type="checkbox" id="prtBal"> 전잔고 · 잔고 찍기</label>
      <div style="font-size:12px; color:#5a6b7a">공급자 = 이 전표의 거래처(거래처관리의 사업자·주소·계좌) · 공급받는자 = 우리 회사(회사 정보 수정) · 메모 = 이 전표의 메모 칸. 저장 여부와 무관하게 지금 화면 그대로 찍습니다.</div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="margin-left:auto"></span>
      <button class="pu-btn" onclick="puPrtGo(false)">👁 미리보기</button>
      <button class="pu-btn teal" onclick="puPrtGo(true)">🖨 인쇄</button>
    </div>
  </div>
</div>
<div class="pu-pop" id="puDlvPop">
  <%-- 매입횟수 칸이 늘어 980 으로는 최근거래·원천이 두 줄로 접혔다 ⇒ 1120 (2026-08-17) --%>
  <div class="box" style="width:min(1120px,97vw)">
    <div class="hd">매입분 검색
      <select id="dvPeriod" style="height:30px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 6px; font-size:12.5px" onchange="puDlvLoad()">
        <option value="1">최근 1년</option><option value="3">최근 3년</option><option value="">전체</option>
      </select>
      <select id="dvSrc" style="height:30px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 6px; font-size:12.5px" onchange="puDlvLoad()">
        <option value="">전체(전표+단가이력)</option><option value="TRX">매입전표만</option><option value="HST">매입단가이력만</option>
      </select>
      <button class="pu-btn" id="dvExclBtn" onclick="puDlvToggleExcl()">📋 제외이력보기</button>
      <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puDlvClose()">✕</span></span>
    </div>
    <div class="bd">
      <div style="display:flex; gap:6px; margin-bottom:8px">
        <input type="text" id="dvQ" placeholder="상품코드·상품명·규격·제조사" style="flex:1; height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px" oninput="puDlvRender()">
        <button class="pu-btn" onclick="puDlvRender()">🔍</button>
      </div>
      <div style="max-height:420px; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px">
        <table>
          <thead><tr>
            <th style="width:46px"><input type="checkbox" id="dvAll" onchange="puDlvAll(this.checked)"></th>
            <th style="width:110px">상품코드</th><th>상품명</th><th style="width:110px">규격</th>
            <th style="width:110px">제조사</th><th style="width:90px">단가</th><th style="width:90px">현재고</th>
            <%-- ★자주 매입한 순으로 나오므로 그 근거(횟수)를 보여 준다 (2026-08-17) — 안 보이면 왜 이 차례인지 모른다 --%>
            <th style="width:64px" title="이 기간에 매입한 횟수 — 이 순서로 정렬됩니다">매입<br>횟수</th>
            <%-- 날짜(2026-07-16)·'단가이력'이 접히지 않을 만큼 준다 — 접히면 줄 높이가 들쭉날쭉해 읽기 나쁘다 --%>
            <th style="width:104px; white-space:nowrap">최근거래</th>
            <th style="width:86px; white-space:nowrap">원천</th>
          </tr></thead>
          <tbody id="dvBody"><tr><td colspan="10" class="pu-msg">거래처를 먼저 선택하세요.</td></tr></tbody>
        </table>
      </div>
      <div style="margin-top:8px; font-size:12.5px; color:#3d4d5c">
        체크한 <b>순서대로</b> 명세에 담깁니다. <span id="dvPickInfo" style="color:#137a6c; font-weight:700"></span>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="font-size:12.5px; color:#5a6b7a" id="dvCnt">0건</span>
      <span style="margin-left:auto"></span>
      <button class="pu-btn red" id="dvExclSave" onclick="puDlvExclSave()">🚫 매입분제외</button>
      <button class="pu-btn teal" id="dvOk" onclick="puDlvApply()">확인 — 순서대로 담기</button>
    </div>
  </div>
</div>

<!-- 원장 일자 클릭 → 그 날 매입품목 (2026-07-31) —————————————
     원장 금액과 같은 원천(selectCustDayDetail)에서 그 날 매입전표 줄만 골라 보여준다.
     [불러오기] 는 '새 전표'로 올린다 — 그 날 전표를 여는 게 아니다.
     그대로 저장하면 매입이 한 번 더 잡히므로 미리 알린다. -->
<div class="pu-pop" id="puDayPop">
  <div class="box" style="width:min(900px,96vw)">
    <div class="hd">원장 — <span id="dyTitle">일자별 매입품목</span>
      <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puDayClose()">✕</span></span>
    </div>
    <div class="bd">
      <div style="max-height:380px; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px">
        <table>
          <thead><tr>
            <th style="width:90px">구분</th><th style="width:130px">전표</th><th style="width:110px">품목코드</th>
            <th>품목명</th><th style="width:80px">수량</th><th style="width:90px">단가</th><th style="width:100px">금액</th>
          </tr></thead>
          <tbody id="dyBody"><tr><td colspan="7" class="pu-msg">불러오는 중…</td></tr></tbody>
        </table>
      </div>
      <div style="margin-top:8px; font-size:12.5px; color:#3d4d5c">
        <b>합계</b> <span id="dySum" style="color:#c0392b; font-weight:700">0</span>
        <span style="margin-left:12px">* [불러오기] 는 이 품목들을 <b>새 전표</b>로 올립니다. 그대로 저장하면 매입이 한 번 더 잡힙니다.</span>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="margin-left:auto"></span>
      <button class="pu-btn teal" onclick="puDayApply()">⤓ 불러오기</button>
      <button class="pu-btn" onclick="puDayClose()">닫기</button>
    </div>
  </div>
</div>

<!-- 복사저장 설정 팝업 — 지난 전표의 명세를 '다른 일자·다른 거래처'로 복제할 때 쓴다 -->
<%-- 🗑 삭제 전표 (2026-11-25) — 지운 매입전표 목록 + [↩ 되살리기] --%>
<div class="pu-pop" id="puDelPop">
  <div class="box" style="width:min(1120px,96vw)">
    <div class="hd">🗑 삭제 전표 <span id="pdlHead" style="font-weight:400;font-size:12.5px;color:#5a6b7a"></span><span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="pdlClose()">✕</span></span></div>
    <div class="bd">
      <%-- 창 안 검색 (2026-11-25 「검색도 가능하게」) — 기간(매입일자 또는 지운 날) + 거래처·품목코드·품목명 --%>
      <div style="display:flex; align-items:center; gap:6px; margin-top:10px; flex-wrap:wrap">
        <input type="date" id="pdlFr" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px">
        <span style="color:#8a97a4">~</span>
        <input type="date" id="pdlTo" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px">
        <input type="text" id="pdlQ" placeholder="거래처 · 품목코드 · 품목명" title="거래처명·거래처코드, 또는 그 전표에 든 품목의 코드·이름으로 찾습니다 (Enter = 조회)" style="flex:1; min-width:200px; height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px" onkeydown="if(event.key==='Enter'){ pdlLoad(); }">
        <button class="pu-btn teal" onclick="pdlLoad()">조회</button>
      </div>
      <div style="max-height:56vh; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px; margin-top:8px">
        <table><thead><tr><th style="width:92px">매입일자</th><th style="width:52px">번호</th><th>거래처</th><th>품목</th><th style="width:70px" title="그 전표 전 품목의 수량 합 — 줄을 누르면 품목마다 펼쳐집니다">수량(합)</th><th style="width:104px">합계</th><th style="width:128px">지운 때</th><th style="width:76px">지운 사람</th></tr></thead>
          <tbody id="pdlBody"></tbody></table>
      </div>
      <div style="margin-top:8px; color:#3d4d5c; font-size:12.5px">지운 전표는 재고·매입액에 들어 있지 않습니다. <b>줄을 누르면 그 전표의 품목</b>이 펼쳐지고, 거기서 <b>되살릴 품목만 체크</b>할 수 있습니다(전체 선택 · 개별 선택 — 목록의 수량은 전 품목 합). 되살리기는 전표 한 건씩입니다 — 펼친 칸의 <b>[↩ 체크한 품목 되살리기]</b>를 누르면 체크한 품목과 전표·입고가 되살아납니다 — 중복 전표였는지는 확인창에서 알려 줍니다.</div>
    </div>
    <div class="ft"><button class="pu-btn" onclick="pdlClose()">닫기</button></div>
  </div>
</div>
<div class="pu-pop" id="puCopyPop">
  <div class="box" style="width:min(620px,94vw)">
    <div class="hd">복사저장 설정 <span style="margin-left:auto"><span class="pu-btn" style="border:0;background:transparent;font-size:18px" onclick="puCopyClose()">✕</span></span></div>
    <div class="bd">
      <div style="display:flex; align-items:center; gap:10px; margin-bottom:12px">
        <span class="pu-btn" style="pointer-events:none; background:#f1f5f4">매입일자선택</span>
        <input type="date" id="cpDt" style="height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px">
      </div>
      <div style="font-weight:700; margin-bottom:6px">거래처선택</div>
      <div style="display:flex; gap:6px; margin-bottom:8px">
        <input type="text" id="cpQ" placeholder="거래처명·코드·별칭·대표자" style="flex:1; height:32px; border:1px solid var(--pu-bd); border-radius:6px; padding:0 8px; font-size:13.5px" oninput="puCopyRender()">
        <button class="pu-btn" onclick="puCopyRender()">🔍</button>
      </div>
      <div style="max-height:280px; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px">
        <table><thead><tr><th style="width:90px">거래처코드</th><th>거래처명</th><th style="width:120px">별칭</th><th style="width:100px">대표자</th><th style="width:90px">담당사원</th></tr></thead>
          <tbody id="cpBody"></tbody></table>
      </div>
      <div style="margin-top:8px; color:#3d4d5c; font-size:12.5px">거래처를 클릭하면 그 거래처·일자로 <b>새 전표</b>가 만들어집니다. 내용을 확인한 뒤 [저장]을 누르세요.</div>
    </div>
    <div class="ft"><button class="pu-btn" onclick="puCopyClose()">닫기</button></div>
  </div>
</div>

<!-- 매입단가 이력 팝업 -->
<div class="pu-pop" id="puHistPop">
  <div class="box">
    <div class="hd">거래처 상품 매입 단가 이력</div>
    <div class="bd">
      <%-- 상단 정보는 상품마스터에서 그대로 보여준다(서버 왕복 없음) --%>
      <table style="margin-bottom:10px">
        <tr><th style="width:110px">거래처</th><td class="txt" style="text-align:left" colspan="3" id="hvVen">—</td></tr>
        <tr><th>상품명</th><td class="txt" style="text-align:left" colspan="3" id="hvNm">—</td></tr>
        <tr><th>바코드</th><td id="hvBc">—</td><th style="width:110px">박스 바코드</th><td id="hvBox">—</td></tr>
        <tr><th>매입 단가</th><td class="num" id="hvIn">0</td><th>판매 단가</th><td class="num" id="hvSale">0</td></tr>
        <tr><th>도매 단가</th><td class="num" id="hvWhole">0</td><th></th><td></td></tr>
      </table>
      <div style="display:flex; align-items:center; margin:8px 0 6px; font-size:12.5px">
        <span id="hvCnt" style="font-weight:700">[ 조회 건 수: 0/0 ]</span>
        <span style="margin-left:auto; color:#3d4d5c">최대 3년 전 단가 이력까지 볼 수 있습니다.</span>
      </div>
      <div style="max-height:300px; overflow:auto; border:1px solid var(--pu-bd); border-radius:6px">
        <table><thead><tr>
          <th style="width:34px">#</th><th style="width:100px">거래 일자</th><th>거래처</th>
          <th style="width:80px">단가</th><th style="width:70px">Box 수량</th><th style="width:70px">낱개 수량</th>
          <th style="width:80px">전체 수량</th><th style="width:100px">금액</th><th style="width:50px">행사</th><th style="width:50px">반품</th>
        </tr></thead><tbody id="puHistBody"></tbody></table>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center">
      <label style="font-size:12.5px; cursor:pointer"><input type="checkbox" id="hvEvtOnly" onchange="puHistRender()"> 행사만 보기</label>
      <span style="margin-left:auto"><button class="pu-btn" onclick="puHistClose()">✕ 닫기</button></span>
    </div>
  </div>
</div>

<script>
var CTX = '${pageContext.request.contextPath}';
/* 명세 그리드 페이징 상태 — ★선언이 init() 아래에 있으면 첫 렌더 때 undefined 가 된다.
     init() → puNew()/saNew() → 렌더가 '동기'로 돌아 이 줄보다 먼저 실행되기 때문.
     실제로 합계 아래 표시가 'undefined / 5행' 으로 나왔다(2026-07-25 수정). */
var PU_ROWS = 8, _pShown = 0, _pBound = false;
var _rows = [];        // 명세 행
var _list = [];        // 전표 목록
var _vendors = [];     // 거래처 마스터
var _venSum = {};      // 거래처별 총판매·총매입 {s,p} — 팝업에 표시하고 총매입 순으로 정렬(2026-08-04)
/* ── 회사 설정 (기준정보관리 ▸ 회사 정보 수정 「기능」, 2026-09-11 — asset/js/comp-set.js) ──
     기본값 = 종전 동작 그대로 · 판매등록과 같은 규칙이다(한쪽만 고치면 두 화면이 달라진다). */
var KS = window.konetSet || { f:function(){ return null; } };
var VAT_DEF   = KS.f('venVat') || '별도';
var PRICE_DEC = KS.f('priceDec') !== 'N';
var QTY_DEC   = KS.f('qtyDec') === 'Y';
var SVC_FLD   = KS.f('svcFld') !== 'N';
var RMK_FLD   = KS.f('rmkFld') !== 'N';
var BAD_RTN   = KS.f('badRtn') === 'Y';   // 매입 「불량반품」 = 반품과 같이 재고에서 빠지고 매입액이 준다
/* 설정 다시 반영 (2026-09-17) — 판매등록 saApplySet 과 같은 규칙. 셸이 다시 보여 줄 때 konetShown 에서 부른다 */
function puApplySet(){ VAT_DEF=KS.f('venVat')||'별도'; PRICE_DEC=KS.f('priceDec')!=='N'; QTY_DEC=KS.f('qtyDec')==='Y'; SVC_FLD=KS.f('svcFld')!=='N'; RMK_FLD=KS.f('rmkFld')!=='N'; BAD_RTN=KS.f('badRtn')==='Y'; }
function isRtn(g){ return g === '반품' || g === '불량반품'; }
/* 고른 거래처의 부가세 설정 '별도'|'포함'|'면세' (TBL_VENDOR_MST.VAT_GB).
   비어 있으면 회사 기본값(VAT_DEF)으로 본다 — 예전 자료는 이 칸이 비어 있는데, 지금까지의 동작이 별도였다. */
var _venVat = VAT_DEF;
var _venDc = 0;        // 고른 거래처의 DC율(%) — DC 사용 = 예 인 거래처만 (2026-09-11)
var _prods = [];       // 상품 마스터
var _pph={ cd:'', list:[], idx:-1, mode:false, thead0:null, tm:null };   /* 🔎 품목 매입이력 상태 — puLoad 보다 먼저 있어야 한다(초기화가 puLoad 를 먼저 부른다) (2026-11-05) */
/* ★거래처 통보품목(TBL_EXT_ITEM_MST) = ***서브코드*** (2026-08-17)
   판매등록 상품검색이 🔖 줄로 보여 주는 바로 그 자료다. 매입등록도 **같은 화면**으로 맞춘다
   (사용자 요청 — "똑같은 화면, 조건만 매입").
   ⚠판매와 다른 점 : 판매는 🔖 줄을 누르면 **그 거래처 코드로** 넣지만,
     매입은 ***마스터코드로 넣는다.*** 서브코드로 매입이 잡히면 재고가 갈라지기 때문이다. */
var _extItems = [];
/* 서브코드 → {prodCd(마스터), prodNm} 빠른 조회용. 목록의 「서브」 표시와 저장 전 검사에 쓴다.
   실제로 막는 것은 언제나 서버(purchaseSave)다 — 이 지도가 비어 있어도 막힌다. */
var _subMap = {};
var _cur = null;       // 선택된 전표(수정 모드)
/* 수정 중인 전표가 '저장된 상태로' 현잔고에 이미 반영해 놓은 금액(매입금액 − 지급액 − 할인액).
   현잔고는 그 전표를 포함해 계산되므로, 거래후잔고를 낼 때 이 값을 빼지 않으면 이중으로 더해진다.
   신규 전표는 0. (2026-07-25 수정 — 전표를 고르면 거래후잔고가 두 배로 뜨던 문제) */
var _curNet = 0;
var _prodTargetRow = -1;

function n(v){ var x = Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x) ? x : 0; }
function fmt(v){ return Math.round(n(v)).toLocaleString(); }
/* 단가 표시용 — 소수점을 살린다(소수 2자리, 2026-08-05 요청). fmt 는 반올림이라 230.5 가 231 로 보였다.
   금액(합계)은 종전대로 정수 반올림(fmt) — DB 도 DECIMAL(18,2)라 소수 2자리까지 저장된다. */
function fmtP(v){ if (!PRICE_DEC) return fmt(v);   // 회사 설정 「단가 소수점 = 아니오」 (2026-09-11)
  v = Math.round(n(v)*100)/100; return v.toLocaleString(undefined, {maximumFractionDigits:2}); }
function fmtQ(v){ if (!QTY_DEC) return fmt(v);      // 회사 설정 「수량 소수점 = 예」면 소수 3자리까지
  v = Math.round(n(v)*1000)/1000; return v.toLocaleString(undefined, {maximumFractionDigits:3}); }
function esc(s){ return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function today(){ var d=new Date(); return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
/* 메시지 — 프로젝트 공통 컴포넌트(asset/js/ui-message.js). 로그인 화면이 쓰는 그것과 같다.
     _alertBox(msg, {icon, okColor:'red', onOk})  ·  _confirmBox({msg, icon, okText, onOk, onCancel})
   SweetAlert 로 흉내 내려다 아이콘이 깨졌었다 — 표준 컴포넌트를 그대로 쓴다(2026-07-25). */
function swOk(msg){
  if (window._alertBox) return _alertBox(msg, { icon:'✅' });
  alert(String(msg).replace(/<br\s*\/?>/gi,'\n'));
}
function swErr(msg){
  if (window._alertBox) return _alertBox(msg, { icon:'❌', okColor:'red' });
  alert(String(msg).replace(/<br\s*\/?>/gi,'\n'));
}
function swAlert(msg){
  if (window._alertBox) return _alertBox(msg, { icon:'ℹ️' });
  alert(String(msg).replace(/<br\s*\/?>/gi,'\n'));
}
function swConfirm(msg, title, okText){
  return new Promise(function(resolve){
    if (!window._confirmBox) { resolve(confirm(String(msg).replace(/<br\s*\/?>/gi,'\n'))); return; }
    _confirmBox({ msg:msg, icon:'❓', okText:okText||'확인',
                  onOk:function(){ resolve(true); }, onCancel:function(){ resolve(false); } });
  });
}
/* 전표 상태 꼬리표 — kind : 'new'(저장하면 새로 등록) · 'edit'(저장하면 그 전표가 바뀐다). txt = 뒤에 붙일 말(일자 / 번호 등) */
function puStateSet(kind, txt){ var el=document.getElementById('puState'); if(!el) return; var ed=(kind==='edit');
  /* 'edit' = 아무것도 안 보인다 (2026-12-24 사용자 「기존수정중 … 내용 제거」) — 어느 전표인지는 위 전표번호 칸·아래 목록의 선택 줄이 말한다 */
  if(ed){ el.className='trx-st'; el.textContent=''; el.title=''; return; }
  el.className='trx-st new'; el.textContent='🆕 신규 전표'+(txt?' — '+txt:''); el.title='새 전표입니다 — [저장]하면 새로 등록됩니다'; }
function post(url, body, isJson){
  return fetch(CTX+url, { method:'POST', credentials:'same-origin',
    headers:{'Content-Type': isJson?'application/json':'application/x-www-form-urlencoded'},
    body: isJson ? JSON.stringify(body) : body });
}

/* ── 초기화 ───────────────────────────────────────────── */
(function init(){
  document.getElementById('puDt').value = today();
  var d = new Date(); d.setMonth(d.getMonth()-1);
  document.getElementById('puFrom').value = d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-01';
  document.getElementById('puTo').value = today();
  puNew();
  puLoadMasters();
  (function(){ var c=document.getElementById('puItl'); if(c) c.checked = false;   /* 같이보기는 열 때마다 꺼진 채 (2026-12-17 사용자 「같이보기 기본 체크 안되게」 — 종전엔 지난번 상태를 기억했다) */ var o=document.getElementById('puItlOrig'); if(o){ var v=null; try{ v=localStorage.getItem('konetItl.puOrig'); }catch(e){} o.checked=(v===null) ? true : v==='Y'; } })();   /* 목록 원본보기 = 처음엔 켬(사용자 「하단은 기본이 체크되게」 · 「원본보기만 체크로 기본」 — 상품코드 같이보기는 지난번 상태 그대로, 같이 켜지 않는다) · 끄면 그 뒤로 기억 (2026-12-17) */   /* 상품코드 같이보기 — 지난번에 켜 두었으면 켠 채로 첫 조회 (2026-12-11) */
  puLoad();
  /* 거래처 칸 입력검색 — 고르는 동작은 팝업과 같은 puVenPick() 을 그대로 탄다(잔고·원장·담당자 갱신 포함).
     _vendors 는 puLoadMasters() 가 나중에 채우므로 배열이 아니라 '함수'로 넘긴다. */
  _vendorPick(document.getElementById('puVenNm'), {
    list   : function(){ return _vendors.filter(puVenFit); },   // 거래유형 필터(＋신규/전체 버튼과 같은 기준)
    rank   : function(o){ return (_venSum[o.vendorCd]||{}).p||0; },   // 총매입 많은 순 — [거래처] 팝업과 같은 기준(2026-08-05)
    onPick : function(o){ puVenPick(o.vendorCd); },
    onClear: function(){ puVenVat(null); puMgrMe(); puVenBal(''); }
  });
})();

/* 합계 표는 그리드 밖에 있으므로 가로 스크롤을 따라가게 맞춘다 */
(function bindFootScroll(){
  var g = document.getElementById('puGridWrap'), f = document.getElementById('puFootWrap');
  if (g && f) g.addEventListener('scroll', function(){ f.scrollLeft = g.scrollLeft; });
})();

/* 컬럼 폭 조절(2026-08-04 — 판매등록과 동일) — 머리글 오른쪽 경계를 끌면 그 칼럼이 늘고 준다.
   ★그리드와 합계 표의 colgroup 을 <같이> 바꾼다 — 한쪽만 바꾸면 칸 맞춤이 깨진다.
   ★끌고 나면 두 표의 min-width 를 칼럼 합으로 다시 잡는다 — 안 잡으면 넓힌 만큼
     다른 칼럼이 눌려 전체 폭이 그대로가 된다(table-layout:fixed 의 배분 규칙). */
(function bindColResize(){
  var gw = document.getElementById('puGridWrap'), fw = document.getElementById('puFootWrap');
  if (!gw || !fw) return;
  var gc = gw.querySelectorAll('colgroup col'), fc = fw.querySelectorAll('colgroup col');
  var gt = gw.querySelector('table'), ft = fw.querySelector('table');
  var ths = gw.querySelectorAll('thead th');

  function applyMin(){
    var sum = 0;
    for (var i = 0; i < gc.length; i++) sum += parseInt(gc[i].style.width, 10) || 0;
    gt.style.minWidth = sum + 'px';
    ft.style.minWidth = sum + 'px';
  }
  ths.forEach(function(th, i){
    if (i >= gc.length) return;
    var h = document.createElement('span');
    h.className = 'pu-colrz';
    h.title = '끌어서 칼럼 폭 조절';
    th.appendChild(h);
    h.addEventListener('mousedown', function(e){
      e.preventDefault(); e.stopPropagation();
      var sx = e.clientX, w0 = th.offsetWidth;
      function mv(ev){
        var w = Math.max(36, w0 + (ev.clientX - sx));
        gc[i].style.width = w + 'px';
        fc[i].style.width = w + 'px';
        applyMin();
      }
      function up(){
        document.removeEventListener('mousemove', mv);
        document.removeEventListener('mouseup', up);
        document.body.style.cursor = '';
      }
      document.body.style.cursor = 'col-resize';
      document.addEventListener('mousemove', mv);
      document.addEventListener('mouseup', up);
    });
    /* 더블클릭 = 처음 폭으로 */
    var w0px = gc[i].style.width;
    h.addEventListener('dblclick', function(){
      gc[i].style.width = w0px; fc[i].style.width = w0px; applyMin();
    });
  });
})();

/* 회사 설정 「서비스 칸·비고 칸 = 아니오」 (2026-09-11) — 판매등록 saFldApply 와 같다. 칸을 지우지 않고 폭만 0 */
(function puFldApply(){
  var hide = [];
  if (!SVC_FLD) hide.push(14);     // 14:서비스 15:비고 (0:No 부터 센다 — 그리드 머리글 순서)
  if (!RMK_FLD) hide.push(15);
  if (!hide.length) return;
  ['puGridWrap','puFootWrap'].forEach(function(id){
    var w = document.getElementById(id); if (!w) return;
    var cs = w.querySelectorAll('colgroup col'), sum = 0;
    hide.forEach(function(i){ if (cs[i]) cs[i].style.width = '0px'; });
    for (var k = 0; k < cs.length; k++) sum += parseInt(cs[k].style.width, 10) || 0;
    var t = w.querySelector('table'); if (t) t.style.minWidth = sum + 'px';
  });
  var ths = document.querySelectorAll('#puGridWrap thead th');
  hide.forEach(function(i){ if (ths[i]) ths[i].classList.add('fh'); });
  if (!SVC_FLD) { var ts = document.getElementById('tSvc'); if (ts) ts.classList.add('fh'); }
})();

/* 줄 창고 칸 (2026-12-16) — 답(/mangr/purchaseLineWhOk.do · 창고 목록)이 오기 전엔 숨긴다. ★칸 폭 조절(bindColResize)이 처음 폭을 잡은 «뒤»여야 한다 — 먼저 0 으로 만들면 더블클릭 «처음 폭으로»가 칸을 없앤다 */
(function(){ puLwColApply(); })();

/* 등록내용 새로고침 — 지금 보고 있는 전표를 서버에서 다시 읽는다.
   목록·원장·잔고도 같이 갱신한다. 신규 작성 중이면 목록만 새로 읽는다(입력분은 보존). */
function puReload(){
  var seq = _cur ? _cur.purchSeq : null;
  puLoadMasters();   // ★기준자료도 새로 (2026-09-13) — 다른 화면·다른 PC 에서 고친 상품·거래처·매칭코드를 반영
  puLoad();
  if (seq) {
    post('/mangr/purchaseDetail.do','purchSeq='+seq).then(function(r){return r.json();}).then(function(j){
      var d = j&&j.data; if(!d){ puNew(); return; }
      puApply(d);
    }).catch(function(){});
  } else {
    var cd = document.getElementById('puVenNm').dataset.cd||'';
    if (cd) puVenBal(cd);
  }
}

/* ★창고 셀렉트 (2026-09-16 P3) — 값 = 창고코드, 글자 = 이름. 목록은 /prod/whList.do(사용 중인 창고), 처음엔 기본창고.
     전표를 불러오면 puWhSet(저장된 코드·이름) 으로 맞춘다(옛 전표는 코드가 비어 이름 '물류창고' 만 있다 → 기본창고). */
var _puWh=[];
/* ★기타입고처 (2026-12-29 「판매등록·매입등록에도」) — 창고 관리에서 등록한 받는 곳(TBL_DLV_PLACE). 창고가 아니다 : 콤보 값 'D:코드'.
     · puWhCd()·puWhNmTxt() 는 늘 «진짜 창고»를 준다(열어 둔 전표의 창고 _puDpWh, 새로 골랐으면 기본창고) — 재고·줄 창고·인쇄는 종전 그대로
     · 전표에는 글(이름, 주소)이 DLV_TO 로 남는다. puDpVal() : 글 = 저장 · '' = 비움 · undefined = 안 보냄(목록에 없는 옛 글은 콤보를 바꾸기 전엔 지킨다) */
var _puDp=[], _puDpWh='', _puDpChg=false;
function puDpIs(){ var e=document.getElementById('puWhNm'); return !!e && String(e.value||'').indexOf('D:')===0; }
function puDpTxt(d){ return d.dlvNm+(d.dlvAddr?', '+d.dlvAddr:''); }
function puDpOf(){ var v=document.getElementById('puWhNm').value; return _puDp.filter(function(d){ return 'D:'+d.dlvCd===v; })[0]||null; }
function puDpOpts(){ return _puDp.length ? '<optgroup label="기타입고처">'+_puDp.map(function(d){ return '<option value="D:'+esc(d.dlvCd)+'" title="'+esc(puDpTxt(d))+'">'+esc(d.dlvNm)+'</option>'; }).join('')+'</optgroup>' : ''; }
function puDpHit(t){ t=String(t||'').trim(); if(!t) return null; var nm=t.split(',')[0].trim();
  return _puDp.filter(function(d){ return puDpTxt(d)===t; })[0] || _puDp.filter(function(d){ return d.dlvNm===nm; })[0] || null; }
function puDpVal(){ if(puDpIs()){ var d=puDpOf(); return d ? puDpTxt(d) : undefined; } return (_cur && _cur.dlvTo && !_puDpChg) ? undefined : ''; }
function puDpReal(){ return _puWh.filter(function(w){ return _puDpWh && w.whCd===_puDpWh; })[0] || _puWh.filter(function(w){ return w.defaultYn==='Y'; })[0] || _puWh[0] || null; }
function puDpMark(){
  var e=document.getElementById('puWhNm'), h=document.getElementById('puDpNote'); if(!e) return; var on=puDpIs(), d=on?puDpOf():null, w=on?puDpReal():null;
  e.style.background=on?'#f3ecff':''; e.style.color=on?'#6b3fa0':''; e.style.borderColor=on?'#c9b3ea':'';
  Array.prototype.forEach.call(e.querySelectorAll('option, optgroup'), function(o){ o.style.background=on?'#fff':''; o.style.color=on?'#1f2a37':''; });
  if(h){ h.textContent=on?' · 재고 '+((w||{}).whNm||'기본창고'):''; h.title=d?puDpTxt(d):''; } }
function puDpChange(){ _puDpChg=true; _puDpWh=''; puDpMark(); }
function puDpOff(){ if(puDpIs()){ var w=puDpReal(); puWhSet(w?w.whCd:'', ''); } _puDpChg=false; }   /* 새 전표·복사 — 앞 전표의 기타입고처가 따라가지 않게 */
function puDpCell(o){ var t=String(o.dlvTo||'').trim(); return t ? '<span style="color:#6b3fa0;font-weight:700" title="'+esc('기타입고처 : '+t+'\n재고 : '+(o.whNm||''))+'">📍 '+esc(t.split(',')[0])+'</span>' : esc(o.whNm); }
function puDpBad(t){ var j={}; try{ j=JSON.parse(t); }catch(e){} return j.dlvFail===true; }
var puDPBAD='<br><span style="font-size:12.5px;color:#c0392b">⚠ 기타입고처는 저장되지 않았습니다(전표는 저장됨)</span>';
function puWhLoad(){
  post('/prod/dlvPlaceList.do','useOnly=Y').then(function(r){ return r.json(); }).then(function(j){ if(j&&j.ok==='Y') _puDp=j.data||[]; }).catch(function(){}).then(puWhLoad2); }
function puWhLoad2(){
  fetch(CTX+'/prod/whList.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'useOnly=Y' })
    .then(function(r){ return r.json(); }).then(function(j){
      _puWh=(j&&j.data)||[]; var e=document.getElementById('puWhNm'); if(!e) return;
      var cur=e.value;
      /* 사업장이 있으면 사업장별로 묶는다 (2026-12-16) — 본사 / 어비리 / 장서리. 기본창고에는 ★ */
      var one=function(w){ return '<option value="'+esc(w.whCd)+'"'+(w.defaultYn==='Y'?' data-def="1"':'')+'>'+esc(w.whNm)+'</option>'; };
      if(_puWh.some(function(w){ return w.siteNm; })){ var g={}, ord=[]; _puWh.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
        e.innerHTML=ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+g[k].map(one).join('')+'</optgroup>'; }).join(''); }
      else e.innerHTML=_puWh.map(one).join('');
      e.insertAdjacentHTML('beforeend', puDpOpts());
      if(cur && Array.prototype.some.call(e.options, function(o){ return o.value===cur; })){ e.value=cur; puWhMark(); puDpMark(); } else if(_cur) puWhSet(_cur.whCd, _cur.whNm, _cur.dlvTo); else puWhSet('','');
      puLwColApply(); puLwSync();   /* 줄 창고 칸 — 창고가 둘 이상일 때만 (2026-12-16) */
    }).catch(function(){});
}
function puWhCd(){ var e=document.getElementById('puWhNm'); if(puDpIs()) return (puDpReal()||{}).whCd||''; return e ? (e.value||'') : ''; }
function puWhNmTxt(){ var e=document.getElementById('puWhNm'); if(puDpIs()) return (puDpReal()||{}).whNm||''; return (e && e.selectedIndex>=0) ? String(e.options[e.selectedIndex].text||'').replace(/ ★$/,'') : ''; }   /* ★(기본창고 표시)는 이름이 아니다 — 전표·인쇄에 안 적히게 뗀다 (2026-12-16) */
/* 라벨 옆 사업장 한마디 (2026-12-16) — 본사 창고 = 초록 「본사」, 지사 = 주황 「어비리」. 사업장이 없는 창고는 비운다 */
/* ★매입 때는 창고를 고르지 않는다 (2026-12-17 사용자 「매입때 창고고르는 것도 없애고 창고이동시 지정하게」) — 매입은 늘 기본창고로 잡히고, 실제 어느 창고에 넣었는지는 「창고 이동」 화면에서 정한다.
     그래서 창고 칸은 감춘다. 이미 기본창고가 아닌 창고로 저장된 옛 전표를 열었을 때만 보인다(무엇인지 보이고 기본창고로 되돌릴 수 있게). */
function puWhVis(){ var f=document.getElementById('puWhFld'); if(f) f.style.display=''; }   /* 같은 날 되돌림 「창고선택기능유지하고 수량조정만 없애죠」 — 창고 칸은 늘 보인다 */
function puWhMark(){
  puWhVis();
  var el=document.getElementById('puWhSite'); if(!el) return;
  var cd=puWhCd(), w=_puWh.filter(function(x){ return x.whCd===cd; })[0];
  if(!w || !w.siteNm){ el.textContent=''; return; }
  el.textContent='· '+w.siteNm; el.style.color=(w.hqYn==='Y') ? '#137a6c' : '#c0590a';
}
/* ★★줄별 입고 창고 (2026-12-16 사용자 「전체 혹은 일부 인지 · 각각 수량도 전체 일부」 → 「본사로 왔는데 몇 개는 지사로 입고(전체이든 일부이든)」 「반대일 수도 있고 지사 → 본사」)
     전표 한 장이 한 창고로만 들어가던 것을, 줄마다 다른 창고로 넣을 수 있게 한다.
     · 줄의 whCd = 그 줄만의 창고. 없으면(대부분) 전표 머리의 창고. 전표 창고와 같은 값은 «없음»으로 본다(서버도 같다).
     · 그리드 맨 끝 「창고」 칸 — 흐린 글자 = 전표 창고를 따름 / 주황 꼬리표 = 다른 창고로 감(본사 창고면 초록). 누르면 창(puLwOpen).
     · 창 : 보낼 창고 + «전체 / 일부 수량». 일부면 줄을 둘로 나눈다(나눈 줄 = 그 수량·그 창고, 원래 줄 = 남은 수량·원래 창고). 발주 연결·단가·비고는 둘 다 물려받는다.
     · 칸은 ①DB 에 TBL_PURCHASE_DTL.WH_CD 가 있고(docs/sql/20261216_purch_dtl_wh.sql) ②쓰는 창고가 둘 이상일 때만 보인다. 아니면 폭 0(종전 화면).
     · 저장 : 줄에 실린 whCd 를 그대로 보낸다 → 서버가 그 줄의 재고 원장을 그 창고로 적는다. 저장 확인창(puWhGuard)이 창고별 줄·수량을 보여 준다. */
var _lineWhOk=false, _lwIdx=-1;
function puLwOn(){ return _lineWhOk && _puWh.length > 1; }
function puLwW(cd){ return _puWh.filter(function(w){ return w.whCd===cd; })[0] || null; }
function puLwLab(cd){ var w=puLwW(cd); if(!w) return cd||''; var nm=String(w.whNm||cd); return (w.siteNm && nm.indexOf(w.siteNm)<0) ? w.siteNm+' '+nm : nm; }
/* 그 줄이 실제로 들어갈 창고 코드 — 줄 창고(전표 창고와 다를 때) → 전표 창고 */
function puLwOf(o){ var h=puWhCd(), c=o && o.whCd ? String(o.whCd) : ''; return (c && c!==h && puLwW(c)) ? c : ''; }
/* ★줄 창고 = 콤보 (2026-12-17 사용자 「1번처럼 2번도 콤보로 (수량조정은 없으니)」) — 줄 전체가 고른 창고로. 전표 창고와 같으면 «따로 지정 없음»(whCd 비움) */
function puLwOpts(sel){
  var one=function(w){ return '<option value="'+esc(w.whCd)+'"'+(w.whCd===sel?' selected':'')+'>'+esc(w.whNm)+'</option>'; };
  if(!_puWh.some(function(w){ return w.siteNm; })) return _puWh.map(one).join('');
  var g={}, ord=[]; _puWh.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
  return ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+g[k].map(one).join('')+'</optgroup>'; }).join('');
}
function puLwSel(i, v){ var o=_rows[i]; if(!o) return; o.whCd=(!v || v===puWhCd()) ? null : v; puRender(); }
function puLwCell(o,i){
  if(!o.prodCd) return '';
  var c=puLwOf(o), h=puWhCd();
  if(true){ var cur=c||h, dif=!!c, mo=(typeof puMvOutQty==='function') ? puMvOutQty(o, cur) : 0;   /* 🔁 = 최초입고에서 옮긴 수량 · 칸에 마우스 = 이동 경로 (2026-12-21) */
    return '<div style="display:flex;align-items:center;gap:3px" onmouseenter="puTipLine('+i+',this)" onmouseleave="puTipHide()"><select tabindex="-1" onchange="puLwSel('+i+',this.value)" onclick="event.stopPropagation()" style="flex:1 1 auto;min-width:0;width:100%;height:26px;font-size:12.5px;font-weight:500;border-radius:6px;padding:0 4px;'+(dif?'color:#b45309;background:#fff1dd;border:1px solid #e0a04a':'color:#1b4f86;background:#e8f1fb;border:1px solid #9fbfe2')+'">'+puLwOpts(cur)+'</select>'+(mo ? '<span class="pu-mvmk">🔁'+fmt(mo)+'</span>' : '')+'</div>'; }
  /* ★«어디서 → 어디로» 를 같이 적는다 (2026-12-16 사용자 「전부 이동하면 기존 것이 대체되어서 근거가 없네요」) — 꼬리표만 바뀌면 원래 어느 창고 몫이었는지가 안 남는다. 앞의 흐린 글자 = 전표 창고(원래 들어갈 곳) */
  /* 「2C →」 화살표는 창고 이동으로 읽혀 뺐다 (2026-12-17 사용자 「2B로 입고로 바꿔줘」) — 칸 = 「어비리 2B로 입고」, 전표 창고(원래 들어갈 곳)는 마우스를 올리면 */
  if(c){ var w=puLwW(c); return '<span class="lwh on'+(w && w.hqYn==='Y'?' hq':'')+'" onclick="puLwOpen('+i+')" title="이 줄은 전표 창고('+esc(puLwLab(h))+') 대신 '+esc(puLwLab(c))+' 로 바로 입고됩니다(창고 이동 아님) — 누르면 바꾸기">🏬 '+esc(puLwLab(c))+'로 입고</span>'; }
  return '<span class="lwh" onclick="puLwOpen('+i+')" title="전표 창고('+esc(puLwLab(h))+')로 들어갑니다 — 누르면 이 줄만 다른 창고로(전체 또는 일부 수량)">'+esc(puLwLab(h)||'창고')+'</span>';
}
/* 칸 보이기/숨기기 — 폭 0 과 .fh (회사 설정 칸 숨김 puFldApply 와 같은 방식). 두 표의 min-width 를 칸 합으로 다시 잡는다 */
function puLwColApply(){
  var on=puLwOn();
  ['puGridWrap','puFootWrap'].forEach(function(id){
    var w=document.getElementById(id); if(!w) return;
    var cs=w.querySelectorAll('colgroup col'), sum=0, c=cs[cs.length-1]; if(!c) return;
    if(on){ if((parseInt(c.style.width,10)||0)===0) c.style.width='136px';   /* 최초입고 칸 넓힘 · 행사 50→40 (2026-12-21 「행사 헤더 조금 축소 최초입고 조금 확대」) */ } else c.style.width='0px';
    for(var k=0;k<cs.length;k++) sum+=parseInt(cs[k].style.width,10)||0;
    var t=w.querySelector('table'); if(t) t.style.minWidth=sum+'px';
  });
  var th=document.getElementById('puLwTh'); if(th) th.classList.toggle('fh', !on);
  var tf=document.getElementById('tLw'); if(tf) tf.classList.toggle('fh', !on);
}
function puLwSync(){ if(document.getElementById('puBody') && typeof _rows!=='undefined') puRender(); }
/* 창고별 줄·수량 — [{cd, lab, hq, head, n, q}] (전표 창고가 맨 앞). 반품 줄은 수량을 빼서 센다 */
function puLwGroups(items){
  var h=puWhCd(), m={}, ord=[];
  (items||[]).forEach(function(o){ if(!o || !o.prodCd) return; var c=puLwOf(o)||h; if(!m[c]){ var w=puLwW(c); m[c]={ cd:c, lab:puLwLab(c)||'기본창고', hq:!!(w && w.hqYn==='Y'), head:c===h, n:0, q:0 }; ord.push(c); }
    m[c].n++; m[c].q += (isRtn(o.trxGb) ? -1 : 1) * Math.abs(n(o.qty)); });
  ord.sort(function(a,b){ return (m[b].head?1:0)-(m[a].head?1:0); });
  return ord.map(function(c){ return m[c]; });
}
/* ★창고로 나뉜 줄 묶음 — «원래 몇 개였는지» (2026-12-16 사용자 「원래 몇개 이었는지 보여줘」)
     묶음 = 상품·거래구분·단가·입수·발주 연결·비고·행사·규격이 같고 들어가는 창고가 서로 다른 줄들(거래명세서가 한 줄로 합치는 것과 같은 기준 — puPrtMerge).
     돌려주는 것 : byIdx[줄 번호] = { total(묶음 합계수량), tip } (묶음이 아닌 줄은 없음) · groups = [{ cd, nm, total, parts:[{lab, q}] }] (창고별로 모은 수량, 전표 창고가 앞) */
function puLwSplit(rows){
  var h=puWhCd(), g={}, ord=[], byIdx=[], groups=[];
  (rows||[]).forEach(function(o,i){ if(!o || !o.prodCd) return;
    var k=[o.prodCd, o.trxGb||'', n(o.unitPrice), n(o.packQty)||1, o.poDtlSeq||'', o.remark||'', o.eventYn||'N', o.spec||''].join('\u0001');
    if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(i); });
  ord.forEach(function(k){ var l=g[k]; if(l.length < 2) return;
    var m={}, wo=[], tot=0;
    l.forEach(function(i){ var o=rows[i], c=puLwOf(o)||h; if(m[c]==null){ m[c]=0; wo.push(c); } m[c]+=n(o.qty); tot+=n(o.qty); });
    if(wo.length < 2) return;                                   /* 창고가 안 갈린 묶음(일부러 두 줄) — 표시 없음 */
    wo.sort(function(a,b){ return (b===h?1:0)-(a===h?1:0); });
    tot=Math.round(tot*1000)/1000;
    var parts=wo.map(function(c){ return { lab:puLwLab(c)||'기본창고', q:Math.round(m[c]*1000)/1000 }; });
    var tip='나누기 전 '+fmtQ(tot)+' = '+parts.map(function(p){ return p.lab+' '+fmtQ(p.q); }).join(' + ');
    l.forEach(function(i){ byIdx[i]={ total:tot, tip:tip }; });
    groups.push({ cd:rows[l[0]].prodCd, nm:rows[l[0]].prodNm||'', rtn:isRtn(rows[l[0]].trxGb), total:tot, parts:parts });
  });
  /* 나누지 않고 «통째로» 다른 창고로 보낸 줄 (2026-12-16 「전부 이동하면 … 근거가 없네요」) — full = [{ cd, nm, q, from, to }] · byIdx[i].full */
  var full=[];
  (rows||[]).forEach(function(o,i){ if(!o || !o.prodCd || byIdx[i]) return; var c=puLwOf(o); if(!c) return;
    var q=Math.round(n(o.qty)*1000)/1000;
    byIdx[i]={ full:true, total:q, tip:'이 줄 전체 '+fmtQ(q)+' — 전표 창고 '+(puLwLab(h)||'기본창고')+' → '+puLwLab(c) };
    full.push({ cd:o.prodCd, nm:o.prodNm||'', rtn:isRtn(o.trxGb), q:q, from:puLwLab(h)||'기본창고', to:puLwLab(c) }); });
  return { byIdx:byIdx, groups:groups, full:full };
}
function puLwSumRender(){
  var el=document.getElementById('puLwSum'); if(!el) return;
  if(true){ el.style.display='none'; el.innerHTML=''; return; }   /* 2026-12-17 사용자 「이것도 제거」 — 그리드 밑 「창고가 나뉜 전표 …」 띠는 안 보인다(줄마다 창고 콤보가 있어 겹친다). 아래 코드는 남겨 둠 */
  var g=puLwOn() ? puLwGroups(_rows) : [];
  if(!g.some(function(x){ return !x.head; })){ el.style.display='none'; el.innerHTML=''; return; }   /* 전표 창고가 아닌 곳으로 가는 줄이 하나라도 있으면 보인다 (2026-12-16 — 전부 한 창고로 보낸 전표도) */
  el.style.display='';
  el.innerHTML='🏬 <b>'+(g.length > 1 ? '창고가 나뉜 전표' : '전표 창고('+esc(puLwLab(puWhCd()))+')가 아닌 창고로 들어가는 전표')+'</b> — '+g.map(function(x){ return esc(x.lab)+(x.head?'(전표 창고)':'')+' <b>'+x.n+'줄 · '+fmtQ(x.q)+'</b>'; }).join(' &nbsp;/&nbsp; ')
    +' <span style="color:#8a6a2a;font-size:12.5px">— 줄 끝 「창고」 칸에서 바꿉니다</span>'
    /* 나뉜 품목마다 «원래 수량 = 창고별 수량» (2026-12-16) — 여섯 품목까지, 넘으면 「외 n품목」 */
    + (function(S){ var sp=S.groups, fu=S.full, h='';
        if(sp.length) h+='<div class="org">↳ 나누기 전 수량 : '+sp.slice(0,6).map(function(x){ return esc(x.nm||x.cd)+(x.rtn?'(반품)':'')+' <b>'+fmtQ(x.total)+'</b> = '+x.parts.map(function(p){ return esc(p.lab)+' '+fmtQ(p.q); }).join(' + '); }).join(' &nbsp;·&nbsp; ')
          +(sp.length>6 ? ' &nbsp;외 '+(sp.length-6)+'품목' : '')+'</div>';
        /* 통째로 옮긴 줄 — 「품명 전체 30 : 본사 1A → 어비리 2A」 (2026-12-16) */
        if(fu.length) h+='<div class="org">↳ 다른 창고로 바로 입고(창고 이동 아님) : '+fu.slice(0,6).map(function(x){ return esc(x.nm||x.cd)+(x.rtn?'(반품)':'')+' <b>'+fmtQ(x.q)+'</b> → '+esc(x.to)+' <span style="color:#8a6a2a">(전표 창고 '+esc(x.from)+' 대신)</span>'; }).join(' &nbsp;·&nbsp; ')
          +(fu.length>6 ? ' &nbsp;외 '+(fu.length-6)+'품목' : '')+'</div>';
        return h; })(puLwSplit(_rows));
}
function puLwOpen(i){
  var o=_rows[i]; if(!o || !o.prodCd) return; _lwIdx=i;
  var cur=puLwOf(o)||puWhCd(), pack=n(o.packQty)||1;
  document.getElementById('lwProd').innerHTML='<b>'+esc(o.prodCd)+'</b> '+esc(o.prodNm||'')+(isRtn(o.trxGb)?' <span style="color:#c0392b;font-weight:700">('+esc(o.trxGb)+')</span>':'');
  document.getElementById('lwQty').innerHTML=(pack>1 ? 'BOX '+fmtQ(o.boxQty)+' × 입수 '+fmtQ(pack)+' + EA '+fmtQ(o.eaQty)+' = ' : '')+'<b>'+fmtQ(o.qty)+'</b>'
    +' <span style="color:#6b7a89">· 지금 '+esc(puLwLab(cur))+(cur===puWhCd()?' (전표 창고)':'')+'</span>';
  var one=function(w){ return '<option value="'+esc(w.whCd)+'">'+esc(w.whNm)+(w.whCd===puWhCd()?' (전표 창고)':'')+'</option>'; }, sel=document.getElementById('lwWh');
  if(_puWh.some(function(w){ return w.siteNm; })){ var g={}, ord=[]; _puWh.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
    sel.innerHTML=ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+g[k].map(one).join('')+'</optgroup>'; }).join(''); }
  else sel.innerHTML=_puWh.map(one).join('');
  /* 처음 고른 값 = 지금 창고가 아닌 첫 창고(바꾸려고 연 창이다) */
  var other=_puWh.filter(function(w){ return w.whCd!==cur; })[0]; sel.value=other ? other.whCd : cur;
  document.getElementById('lwAll').checked=true;
  /* ★보낼 수량 칸은 «그 줄이 적힌 단위» 그대로 (2026-12-16 사용자 「BOX 수량은 상관 없나요」 — 입수 1 인 줄을 BOX 30 으로 적었는데 나눈 줄이 EA 10 으로 나와 BOX 합계가 55 → 45 로 달라졌다)
       입수가 2 이상이면 BOX·EA 둘 다. 입수 1 이면 줄에 수량이 적힌 칸만(BOX 로 적은 줄은 BOX 로, EA 로 적은 줄은 EA 로, 둘 다 적혔으면 둘 다). */
  var u=puLwUnits(o);
  document.getElementById('lwBoxWrap').style.display=u.box ? '' : 'none';
  document.getElementById('lwEaWrap').style.display=u.ea ? '' : 'none';
  document.getElementById('lwBox').value=u.box ? fmtQ(o.boxQty) : '0'; document.getElementById('lwEa').value=u.ea ? fmtQ(o.eaQty) : '0';
  puLwPrev(); document.getElementById('puLwPop').classList.add('on');
}
function puLwUnits(o){ var pack=n(o.packQty)||1, b=n(o.boxQty)>0, e=n(o.eaQty)>0; return { box:pack>1 || b, ea:pack>1 || e || !b }; }
function puLwClose(){ document.getElementById('puLwPop').classList.remove('on'); _lwIdx=-1; }
/* 창의 입력 → { t(보낼 창고), part, mb, me, mq, rem, err } */
function puLwRead(){
  var o=_rows[_lwIdx]; if(!o) return { err:'줄을 찾지 못했습니다.' };
  var pack=n(o.packQty)||1, t=document.getElementById('lwWh').value, cur=puLwOf(o)||puWhCd(), part=document.getElementById('lwPart').checked;
  var r={ t:t, cur:cur, part:part, pack:pack, total:n(o.qty) };
  if(!part){ r.mq=r.total; r.rem=0; if(t===cur) r.err='지금과 같은 창고입니다.'; return r; }
  var u=puLwUnits(o);
  r.mb=u.box ? Math.abs(n(document.getElementById('lwBox').value)) : 0; r.me=u.ea ? Math.abs(n(document.getElementById('lwEa').value)) : 0;
  if(!QTY_DEC){ r.mb=Math.round(r.mb); r.me=Math.round(r.me); }
  r.mq=Math.round((r.mb*pack+r.me)*1000)/1000; r.rem=Math.round((r.total-r.mq)*1000)/1000;
  if(t===cur) r.err='지금과 같은 창고입니다 — 다른 창고를 고르세요.';
  else if(!(r.mq>0)) r.err='보낼 수량을 적어 주세요.';
  else if(r.mq>r.total) r.err='줄 수량('+fmtQ(r.total)+')보다 많습니다.';
  else if(r.rem===0) r.part=false;                    // 전부 적었으면 «전체»와 같다
  return r;
}
function puLwPrev(){
  var el=document.getElementById('puLwPrev'), r=puLwRead(), part=document.getElementById('lwPart').checked;
  document.getElementById('lwPartRow').style.display=part ? '' : 'none';
  if(r.err){ el.innerHTML='<span style="color:#c0392b;font-weight:700">'+esc(r.err)+'</span>'; return; }
  el.innerHTML = r.part
    ? '➜ <b style="color:#b45309">'+esc(puLwLab(r.t))+'</b> 로 <b>'+fmtQ(r.mq)+'</b> &nbsp;·&nbsp; <b>'+esc(puLwLab(r.cur))+'</b> 에 <b>'+fmtQ(r.rem)+'</b> 남김<br><span style="color:#6b7a89;font-size:12.5px">줄이 둘로 나뉩니다(단가·비고·발주 연결은 그대로). 금액은 줄마다 다시 계산됩니다.</span>'
    : '➜ 이 줄 <b>전체 '+fmtQ(r.total)+'</b> 를 <b style="color:#b45309">'+esc(puLwLab(r.t))+'</b>'+(r.t===puWhCd()?' (전표 창고)':'')+' 로';
}
function puLwApply(){
  var i=_lwIdx, o=_rows[i], r=puLwRead(); if(!o) return;
  if(r.err){ swErr(r.err); return; }
  var h=puWhCd(), tv=(r.t===h) ? null : r.t;
  if(!r.part){ o.whCd=tv; puLwClose(); puRender(); if(window._toast) _toast(esc(o.prodCd)+' → '+puLwLab(r.t)+' (전체 '+fmtQ(r.total)+')'); return; }
  /* 일부 — 줄을 둘로. 남는 쪽 BOX·EA : 그대로 빼지면 그대로, 아니면 남은 합계를 입수로 다시 가른다 */
  var c={}; Object.keys(o).forEach(function(k){ c[k]=o[k]; });
  var rb=n(o.boxQty)-r.mb, re=Math.round((n(o.eaQty)-r.me)*1000)/1000;
  if(rb<0 || re<0){ rb=Math.floor(r.rem/r.pack); re=Math.round((r.rem-rb*r.pack)*1000)/1000; }
  var dc=n(o.dcAmt), cdc=(dc && o._dcAuto===false) ? Math.round(dc*r.mq/r.total) : 0;   // 손으로 넣은 DC 는 수량 비율로 나눈다(자동 DC 는 puCalcRow 가 줄마다 다시 센다)
  c.boxQty=r.mb; c.eaQty=r.me; c.whCd=tv; c.serviceQty=0; c.dtlSeq=null; c.ledgerSeq=null; c.rowNo=null;
  if(dc && o._dcAuto===false){ c.dcAmt=cdc; o.dcAmt=dc-cdc; }
  o.boxQty=rb; o.eaQty=re;
  puCalcRow(o); puCalcRow(c);
  _rows.splice(i+1, 0, c); if(_pShown<_rows.length) _pShown=_rows.length;
  puLwClose(); puRender();
  if(window._toast) _toast(o.prodCd+' — '+puLwLab(r.t)+' '+fmtQ(r.mq)+' · '+puLwLab(r.cur)+' '+fmtQ(r.rem)+' 로 나눴습니다');
}
function puWhSet(cd, nm, dlv){
  var e=document.getElementById('puWhNm'); if(!e) return;
  var dp=puDpHit(dlv); _puDpChg=false; _puDpWh=dp?(cd||''):'';
  if(dp){ e.value='D:'+dp.dlvCd; puWhMark(); puDpMark(); return; }   /* 기타입고처가 적힌 전표 (2026-12-29) */
  var hit=_puWh.filter(function(w){ return cd && w.whCd===cd; })[0] || _puWh.filter(function(w){ return nm && w.whNm===nm; })[0]
        || _puWh.filter(function(w){ return w.defaultYn==='Y'; })[0] || _puWh[0];
  if(hit) e.value=hit.whCd;
  puWhMark(); puDpMark();
}
function puLoadMasters(){
  puWhLoad();                                                     // 창고 목록(2026-09-16 P3)
  post('/mangr/purchaseLineWhOk.do','').then(function(r){ return r.json(); }).then(function(j){ _lineWhOk=!!(j && j.ok==='Y'); puLwColApply(); puLwSync(); }).catch(function(){});
  post('/vendor/selectVendorMst.do','').then(function(r){return r.json();}).then(function(j){ _vendors=(j&&j.data)||[]; }).catch(function(){});
  /* 거래처 팝업용 — 거래처별 총판매·총매입(2026-08-04). 표시 + 총매입 순 정렬에 쓴다.
     못 받아와도 팝업은 이름순·금액 0 으로 그대로 뜬다. */
  post('/vendor/vendorTrxSum.do','').then(function(r){return r.json();}).then(function(j){
    _venSum = {};
    ((j&&j.data)||[]).forEach(function(o){
      /* 총판매 = 정산서(settleAmt) + 판매전표(trxAmt) — 내역은 칸에 마우스를 올리면 보인다 */
      _venSum[o.vendorCd] = { s:n(o.saleAmt), p:n(o.purchAmt), st:n(o.settleAmt), tx:n(o.trxAmt) };
    });
  }).catch(function(){});
  post('/prod/prodList.do','findData=').then(function(r){return r.json();}).then(function(j){
    /* ★거래중지된 코드 — **빼지 않고 표시한다** (2026-08-17 지시 "중지일 표시").
       종전에는 목록에서 뺐는데, 그러면 ***왜 안 보이는지 알 수 없다***("있는 코드인데 검색이 안 된다").
       ⇒ 보여 주고 「중지」와 중지일을 적어 **고를 수 없게** 만든다(줄 클릭도 막는다).
       실제 차단은 언제나 서버(저장 관문)가 전표일자로 판정한다. */
    _prods=(j&&j.data)||[];
    puProdRefreshed();
  }).catch(function(){});
  /* ★거래처 통보품목(=서브코드) — 판매등록과 **같은 원천**을 쓴다(2026-08-17).
     이걸 받아야 상품검색에 🔖 줄이 나오고, 서브코드를 골랐을 때 마스터를 알려 줄 수 있다. */
  post('/prod/extItemList.do','').then(function(r){return r.json();}).then(function(j){
    _extItems=(j&&j.data)||[];
    _subMap = {};
    _extItems.forEach(function(e){
      /* 우리 상품에 연결된 통보만 지도에 담는다 — 연결이 없으면 알려 줄 마스터가 없다.
         자기 자신(서브코드=마스터코드)도 뺀다. 막을 것이 없다. */
      if (e.prodCd && String(e.extItemCd) !== String(e.prodCd)) _subMap[String(e.extItemCd)] = e;
    });
    puProdRefreshed();
  }).catch(function(){});
}

/* ★다시 보일 때 기준자료를 새로 읽는다 (2026-09-13 「기존 정보 바꿔도 적용 안 돼 로그아웃했다 들어가야」)
     매입등록은 기준자료(상품·거래처·매칭코드)를 **화면을 처음 열 때 한 번만** 읽었다. 셸 안 iframe 이라
     로그아웃 전까지 다시 안 떠서, 다른 화면에서 상품·거래처를 고쳐도 옛 목록 그대로였다.
     셸(logiFrame)이 이 화면을 다시 보여 줄 때 부른다 — 판매등록과 같은 규칙.
   ★이미 담은 명세 줄은 건드리지 않는다 — 새로 담는 줄부터 새 정보.
   ★연달아 불려도 3초 안에는 한 번만 읽는다. */
var _puMastersAt=0;
window.konetShown=function(){
  if(Date.now()-_puMastersAt<3000) return;
  _puMastersAt=Date.now();
  puApplySet();      // 회사 설정 — 2026-09-17
  puLoadMasters();
};

/* ── 전표 입력 ────────────────────────────────────────── */
function puNew(){
  puDpOff();
  _origOn=false; (function(c){ if(c) c.checked=false; })(document.getElementById('puOrigCk'));   // 새 전표는 편집 표로 (원본보기 2026-12-17)
  _cur = null; _curNet = 0; _rows = []; _rtRefClosed=''; _poDuePend={};
  var ub=document.getElementById('puUndoBtn'); if(ub) ub.style.display='none';   /* 신규 전표엔 원위치할 반품이 없다 */
  document.getElementById('puVenNm').value=''; document.getElementById('puVenNm').dataset.cd='';
  puMgrMe();
  document.getElementById('puRemark').value=''; document.getElementById('puPayAmt').value='0'; document.getElementById('puDcAmt').value='0';
  puStateSet('new', '');
  for (var i=0;i<5;i++) _rows.push(emptyRow());
  puRender(); puNextNo();
  Array.prototype.forEach.call(document.querySelectorAll('#puListBody tr'), function(tr){ tr.classList.remove('on'); });
  puFocusFirstProd();                    // 진입 즉시 첫 상품칸에 커서(2026-08-04)
}
function emptyRow(){ return { prodCd:'', prodNm:'', spec:'', packQty:1, boxQty:0, eaQty:0, qty:0, unitPrice:0, amt:0, dcAmt:0,
                              supplyAmt:0, vatAmt:0, totAmt:0, serviceQty:0, remark:'', eventYn:'N', trxGb:'매입', taxGb:'과세',
                              poSeq:null, poDtlSeq:null }; }   /* 발주 연결(2026-09-16 P1-b) — 전표를 열면 서버 줄에 실려 오고, 저장 때 그대로 되돌려 보낸다. 손으로 담은 줄은 null */
/* ── 이전 단가와 다르면 알리기 (2026-09-12 요청 · 같은 날 「협의 후 진행」으로 원복 → 2026-09-13 되살림) ──
   「매입등록 시 이전 단가와 다를 경우 메세지나 이전 단가를 표시해주는 기능」
     → 담을 때 그 거래처의 지난 매입단가를 줄에 들고 있다가(o._lastPrice/_lastDt) 사람이 단가를 고치면
       ⓐ토스트(puSet) ⓑ단가 칸 ▲▼ 배지(puRender) ⓒ그리드 밑 안내줄(puPrcWarnRender)로 알린다.
     ★값은 안 바꾸고 저장도 막지 않는다 — 싸게 산 것도 비싸게 산 것도 정상 업무다.
   지난 매입단가는 종전 purchaseLastPrice.do 가 준다(data = 단가 · purchDt = 그 날 · remark = 이전 비고).
   ⚠담는 길마다 puKeepLast 를 불러야 한다 — 한 건 담기(puProdPick) · ✔다중담기(puProdMultiApply) · 매입분(puDlvApply).
     한 길만 빠지면 그 길로 담은 줄에서만 안 뜬다.
   ⚠불러온 전표(puApply)에는 안 붙인다 — 그 전표 자신이 「지난 매입」이라 제 단가와 비교하게 된다. */
function puKeepLast(o, j){
  if (!o) return;
  var lp = n(j && j.data);
  if (lp) { o._lastPrice = lp; o._lastDt = String((j && j.purchDt) || ''); o._lastSrc = ''; return; }
  /* ★지난 매입이 없으면 상품 매입가와 비교한다 (2026-09-13 「단가변경해도 메세지 안뜸」) —
       처음 사는 상품은 비교할 것이 없어 단가를 고쳐도 아무 표시가 없었다. 상품 매입가도 없으면 비교하지 않는다. */
  var p = o.prodCd ? _prods.filter(function(x){ return String(x.prodCd)===String(o.prodCd); })[0] : null;
  var mp = p ? n(p.inPrice) : 0;
  o._lastPrice = mp ? mp : null;
  o._lastDt    = '';
  o._lastSrc   = mp ? 'mst' : '';
}
/* 이 줄이 이전 단가와 다른가 — 다르면 {diff, last, dt, src}. 소수 오차는 다르다고 하지 않는다 */
function puPrcDiff(o){
  if (!o || !o.prodCd || o._lastPrice == null) return null;
  var d = Math.round((n(o.unitPrice) - n(o._lastPrice)) * 100) / 100;
  return d ? { diff:d, last:n(o._lastPrice), dt:o._lastDt || '', src:o._lastSrc || '' } : null;
}
/* 비교 기준 글자 — 「이전 매입단가 35,000 (2026-06-01)」 / 지난 매입이 없으면 「상품 매입가 67,500」 */
function puPrcLab(c){
  return c.src === 'mst' ? ('상품 매입가 ' + fmtP(c.last))
                         : ('이전 매입단가 ' + fmtP(c.last) + (c.dt ? (' (' + fmtDt(c.dt) + ')') : ''));
}
/* ★지금 작업 중인 줄 — 안내줄은 이 줄 하나만 보여 준다 (2026-09-13 「누적이 아니고 작업하는 내용만 메세지」).
     줄을 고치면(puSet)·상품을 담으면(puProdPick) 그 줄로 바뀐다. 그 줄이 지워지거나 단가가 같아지면 안내줄이 숨는다.
     다른 줄의 차이는 각 단가 칸 ▲▼ 배지로만 남는다. */
var _prcRow = null;
/* 그리드 밑 안내줄 — 지금 작업한 줄이 이전 단가와 다르면 보여 준다(누르면 그 줄 단가 칸으로 간다) */
/* ── 입수 ↔ 상품마스터 대조 (2026-10-31 사용자 「입수수량 수정하고 이 내용 수정하는데 합계수량이 변경 안 되네요」) ──
   전표 줄은 저장 때의 입수(TBL_PURCHASE_DTL.PACK_QTY)를 그대로 불러오므로, 상품마스터 입수를 1 → 1,000 으로 고쳐도 옛 전표의 [1]·합계 95 는 그대로다.
   ⇒ 마스터와 다른 줄에 입수 칸 옆 ↻마스터값 배지 + 그리드 밑 안내줄 [📦 마스터 입수로 맞추기]. 누르면 그 줄(또는 전부)의 입수를 마스터값으로 바꾸고
      합계수량 = BOX × 새 입수 + EA · 금액 = 합계 × 단가 로 다시 계산한다(puCalcRow). ★자동으로 바꾸지 않는다 — 옛 전표를 단가만 보려고 열었을 때 수량이 몰래 바뀌면 안 된다.
      단가는 손대지 않는다(상자값이면 사람이 개당값으로 고친다 — 안내줄에 적음). 저장은 [💾 저장]. */
function puMstPack(o){ if(!o || !o.prodCd) return 0; for (var i=0;i<_prods.length;i++){ if (String(_prods[i].prodCd)===String(o.prodCd)) return n(_prods[i].packQty)||0; } return 0; }
function puPackDiff(o){ var m=puMstPack(o); return (m>0 && m!==(n(o.packQty)||1)) ? m : 0; }
function puPackSync(i){
  var o=_rows[i]; if(!o) return; var m=puPackDiff(o); if(!m) return;
  var old=n(o.packQty)||1; o.packQty=m; puCalcRow(o); puRender();
  if(window._toast) _toast((i+1)+'. '+(o.prodNm||o.prodCd)+' 입수 '+fmt(old)+' → '+fmt(m)+' · 합계수량 '+fmt(o.qty)+' (단가는 그대로 — 상자값이면 개당값으로 고치세요)','ok');
}
function puPackSyncAll(){
  var k=0; _rows.forEach(function(o){ var m=puPackDiff(o); if(m){ o.packQty=m; puCalcRow(o); k++; } });
  puRender(); if(window._toast) _toast(k+'줄의 입수를 마스터값으로 맞췄습니다 — 합계수량·금액을 확인하고 단가가 상자값이면 개당값으로 고친 뒤 [💾 저장]','ok');
}
function puPackWarnRender(){
  var box=document.getElementById('puPackWarn'); if(!box) return;
  var list=[]; _rows.forEach(function(o,i){ var m=puPackDiff(o); if(m) list.push({ i:i, o:o, m:m }); });
  if(!list.length){ box.style.display='none'; box.innerHTML=''; return; }
  box.style.display='';
  box.innerHTML='📦 입수가 상품마스터와 다른 줄 <b>'+list.length+'</b> — '
    + list.slice(0,6).map(function(x){ return '<span class="one" title="누르면 이 줄만 마스터 입수로" onclick="puPackSync('+x.i+')">'+(x.i+1)+'. '+esc(x.o.prodNm||x.o.prodCd)+' ['+fmt(x.o.packQty||1)+' → '+fmt(x.m)+']</span>'; }).join('')
    + (list.length>6 ? '<span style="color:#8a97a4">외 '+(list.length-6)+'줄 </span>' : '')
    + '<button class="pu-btn" style="height:26px;padding:0 9px;font-size:12px;margin-left:6px" onclick="puPackSyncAll()">📦 마스터 입수로 맞추기(전부)</button>'
    + ' <span style="font-weight:600;color:#8a97a4">※ 합계수량 = BOX × 입수 + EA 로 다시 계산됩니다. 단가가 상자값이면 개당값으로 고치고 [💾 저장].</span>';
}
function puPrcWarnRender(){
  var box = document.getElementById('puPrcWarn'); if (!box) return;
  var i = _prcRow ? _rows.indexOf(_prcRow) : -1;
  var c = i >= 0 ? puPrcDiff(_prcRow) : null;
  if (!c) { box.style.display = 'none'; box.innerHTML = ''; return; }
  var o = _prcRow, up = c.diff > 0;
  box.style.display = '';
  box.innerHTML = '⚠ 이전 단가와 다릅니다 — '
    + '<span class="one" title="누르면 그 줄 단가 칸으로 갑니다" onclick="puPrcGo('+i+')">'
    +   (i+1) + '. ' + esc(o.prodNm || o.prodCd) + ' '
    +   fmtP(c.last) + (c.src === 'mst' ? ' (상품 매입가)' : (c.dt ? (' (' + esc(fmtDt(c.dt)) + ')') : ''))
    +   ' → ' + fmtP(o.unitPrice) + ' ' + (up ? '▲' : '▼') + fmtP(Math.abs(c.diff)) + '</span>'
    + '<span style="font-weight:600;color:#8a97a4">※ 알리기만 합니다 — 친 값 그대로 저장됩니다.</span>';
}
function puPrcGo(i){
  var el = document.querySelector('#puBody input[data-r="'+i+'"][data-f="unitPrice"]');
  if (el) { el.focus(); if (el.select) el.select(); }
}
function puNextNo(){
  var dt = document.getElementById('puDt').value;
  if (!dt || _cur) return;
  post('/mangr/purchaseNextNo.do','purchDt='+encodeURIComponent(dt))
    .then(function(r){return r.json();}).then(function(j){ document.getElementById('puNo').value = (j&&j.data)||'0001'; })
    .catch(function(){ document.getElementById('puNo').value='0001'; });
}
/* 명세 그리드도 매출내역과 같은 방식 — 8행씩 보여주고 스크롤하면 이어붙인다(2026-07-25 요청).
     · 화면에 안 그려진 행도 _rows 에 그대로 있어 저장에는 전부 들어간다(입력값 보존).
     · 편집으로 다시 그릴 때 이미 펼친 만큼(_pShown)은 유지한다 — 안 그러면 보던 줄이 접힌다. */
// (PU_ROWS·_pShown·_pBound 선언은 파일 위 전역 블록으로 옮겼다 — init() 보다 먼저 값이 있어야 한다)
function puGridMore(cnt){
  if (_pShown >= _rows.length) return;
  _pShown = Math.min(_pShown + (cnt||PU_ROWS), _rows.length);
  puRender();
}
function puGridBind(){
  var g = document.getElementById('puGridWrap');
  if (!g || _pBound) return; _pBound = true;
  g.addEventListener('scroll', function(){
    if (_pShown >= _rows.length) return;
    if (g.scrollTop + g.clientHeight >= g.scrollHeight - 30) puGridMore();
  });
}
function puGridPager(){
  /* 안내 줄·[모두 표시] 없음 (2026-09-10) — 명세를 전부 그리므로 알릴 것이 없다. 자리(div)는 남겨 두되 숨긴다 */
  var el = document.getElementById('puGridPager');
  if (el) { el.innerHTML = ''; el.style.display = 'none'; }
}
/* 저장 전 새 줄 — 기존 전표(_cur)를 연 채 새로 넣은 줄. 저장된 줄은 서버가 dtlSeq 를 실어 보낸다(가져오기·복사로 만든 줄은 emptyRow() 라 없다).
   새 전표(_cur 없음)는 모든 줄이 저장 전이라 따로 칠하지 않는다 — 위 꼬리표가 «신규»다 */
function puIsNewLn(o){ return !!(_cur && o && o.prodCd && !o.dtlSeq); }
function puNewLnPaint(){ var el=document.getElementById('puNewLn'); if(!el) return; var c=0; if(_cur) _rows.forEach(function(o){ if(puIsNewLn(o)) c++; });
  el.textContent = c ? '🟩 새로 넣은 줄 '+c+' · 저장 전' : ''; el.title = c ? '초록 줄은 아직 저장되지 않았습니다 — [저장]해야 이 전표에 들어갑니다' : ''; }
function puRender(){
  puNewLnPaint();
  if (_origOn && puOrigGridRender()) return;   // 📄 원본보기 체크 중이면 위 표 = 합친 보기(보기 전용) (2026-12-17)
  puPoiBtnSync();                         // [📋 발주서] 색 — 연결 발주 있으면 초록(일괄등록과 같은 색), 없으면 흰 단추 (2026-10-30)
  var _keep = puCaptureFocus();          // 다시 그려도 커서가 있던 칸을 유지(2026-08-04 키보드 입력)
  var h = '';
  /* ★명세는 <전부> 그린다 (2026-09-10 요청 「모두표시 제거, 스크롤 되게」) — 8행씩 이어붙이던 규칙과 [모두 표시] 단추를 걷고 표 안 스크롤만 남긴다.
       _pShown 은 다른 코드(줄 끼우기 등)가 아직 보므로 늘 전체로 맞춰 둔다. */
  _pShown = _rows.length;
  puLwColApply();
  var lwOn = puLwOn();                    // 줄 창고 칸을 쓰는지 (2026-12-16)
  var lwSp = lwOn ? puLwSplit(_rows).byIdx : null;   // 창고로 나뉜 줄의 «원래 수량» (2026-12-16)
  _rows.slice(0, _pShown).forEach(function(o,i){
    /* 반품 줄은 **줄 전체를 빨간색**으로 (2026-08-03 요청) — 거래구분 칸만 봐서는
         여러 줄 중 어느 것이 반품인지 눈에 안 들어온다. 글자색은 CSS(tr.ret)에서 준다. */
    var sg = isRtn(o.trxGb) ? -1 : 1;   // 표시 부호 — 반품(불량반품 포함) 줄은 −로 보인다(값은 양수)
    var pc = puPrcDiff(o);              // 이전 단가와 다르면 {diff,last,dt} — 단가 칸 배지 (2026-09-13 되살림)
    h += '<tr class="'+(isRtn(o.trxGb) ? 'ret' : '')+(puIsNewLn(o) ? ' newln" title="저장 전 — 이 전표에 새로 넣은 줄입니다. [저장]해야 반영됩니다' : '')+'">'
      /* 맨 앞 순번 — 화면에 보이는 줄 번호(1부터). 저장 자료가 아니라 표시용이라
         줄을 지우거나 순서를 바꾸면 자동으로 다시 매겨진다. */
      + '<td class="no">'+(i+1)+'</td>'
      /* 행 조작 — 발주·주문 순서 그대로 넣기 위한 열(2026-07-31).
           ＋ = 이 줄 '위'에 빈 줄 삽입 / ▲▼ = 순서 바꾸기.
         (예전 ＋ 는 상품선택이었다. 상품선택은 아래 상품코드 칸을 눌러 그대로 쓴다) */
      + '<td class="ops">'
      +   '<span class="del" title="이 줄 삭제" onclick="puDelRow('+i+')">✖</span>'   // 번호 바로 뒤 (2026-09-10 — 종전 맨 끝)
      +   '<span title="이 줄 위에 새 줄 삽입" onclick="puInsRow('+i+')">＋</span>'
      +   '<span title="한 줄 위로" onclick="puMoveRow('+i+',-1)">▲</span>'
      +   '<span title="한 줄 아래로" onclick="puMoveRow('+i+',1)">▼</span>'
      + '</td>'
      /* ★빈 줄은 '상품코드 칸에 직접 입력검색'(2026-08-04) — 칸에 쳐서 ↑↓·Enter 로 고른다(puPin*).
           고르면 그 행에 담기고 커서가 BOX수량 칸으로 넘어간다(매입 합계=BOX×입수+EA). [🔍]는 종전 팝업. */
      + (o.prodCd
          ? '<td data-ppc="'+esc(o.prodCd)+'">'+(window.ppvThumb?window.ppvThumb(o.prodCd):'')+'<span class="lnk" title="클릭 → 다른 상품으로 바꾸기" onclick="puProdOpen('+i+')">'+esc(o.prodCd)+'</span>'+(o.poDtlSeq?'<span title="발주서에서 온 줄 — 발주 연결이 살아 있습니다(발주서의 입고·잔량을 이 줄로 셉니다)" style="font-size:10px;margin-left:3px">📋</span>':'')+'</td>'
          : '<td class="txt" style="padding:2px 3px"><div style="display:flex;align-items:center;gap:2px">'
              + '<input class="puPin" data-r="'+i+'" data-f="prod" placeholder="상품검색" autocomplete="off"'
              +   ' oninput="puPinInput(this)" onkeydown="puPinKey(this,event)" onblur="puPinBlur()"'
              +   ' style="width:100%;border:0;background:transparent;font-size:13.5px;text-align:left;padding:4px 2px">'
              + '<span class="lnk" title="상품 선택 팝업으로 찾기" style="font-size:12px" onclick="puProdOpen('+i+')">🔍</span>'
              + '</div></td>')
      /* 품명 클릭 = 그 거래처의 매입단가 이력. 찾기 쉽게 📈 아이콘을 붙였다(2026-07-25) */
      + '<td class="txt">'+ (o.prodNm
          ? '<span class="lnk" onclick="puHistOpen('+i+')" title="클릭 → 이 거래처의 매입단가 이력(최대 3년)">'+esc(o.prodNm)+'</span>'
            + ' <span class="hist" onclick="puHistOpen('+i+')" title="매입단가 이력 보기">📈</span>'
          : '') +'</td>'
      + '<td class="txt">'+ (o.packQty?('['+fmt(o.packQty)+']'):'') + (function(pd){ return pd ? '<span class="packdiff" title="상품마스터 입수는 '+fmt(pd)+' — 누르면 이 줄에 적용(합계수량 = BOX × '+fmt(pd)+' + EA 로 다시 계산)" onclick="puPackSync('+i+')">↻'+fmt(pd)+'</span>' : ''; })(puPackDiff(o)) + esc(o.spec) +'</td>'
      /* ★반품 줄은 수량·금액을 「−」로 **보여 준다** (2026-09-05 「상단은 − 그대로」) — 저장값은 양수(규칙), 표시만 부호를 붙인다.
           BOX·EA 칸에 −32 가 보이는 상태에서 다시 −20 을 쳐도 puSet 이 「반품 + 20」으로 받으므로 어긋나지 않는다. */
      + '<td><input inputmode="'+(QTY_DEC?'decimal':'numeric')+'" data-r="'+i+'" data-f="boxQty" value="'+(n(o.boxQty)*sg)+'" onchange="puSet('+i+',\'boxQty\',this.value)"></td>'
      + '<td><input inputmode="'+(QTY_DEC?'decimal':'numeric')+'" data-r="'+i+'" data-f="eaQty" value="'+(n(o.eaQty)*sg)+'" onchange="puSet('+i+',\'eaQty\',this.value)"></td>'
      /* 창고로 나뉜 줄 — 합계수량 앞에 «원래 수량» (2026-12-16 사용자 「원래 몇 개였는지 보여줘」) : 「12 중 2」 */
      + '<td class="num">'+(false && lwSp && lwSp[i] ? '<span class="lworg" title="'+esc(lwSp[i].tip)+'">'+(lwSp[i].full ? '전체' : fmtQ(lwSp[i].total*sg)+' 중')+'</span> ' : '')+fmtQ(n(o.qty)*sg)+'</td>'
      /* 단가·DC 는 천단위 콤마로 보여 준다(2026-08-04 — 판매등록과 동일). n() 이 콤마를 지우므로 계산은 그대로다.
         단가는 소수점 입력 가능(fmtP — 2026-08-05 요청) */
      /* ★이전 단가와 다르면 칸 앞에 화살표 배지 — ▲오름(빨강)·▼내림(파랑). 툴팁에 이전 단가·그 날짜 (2026-09-12 요청).
           배지는 <알림>일 뿐이라 값·계산에는 전혀 손대지 않는다. */
      + '<td class="prc"><div class="pwrap">'
      +   (pc ? '<span class="pchg '+(pc.diff>0?'up':'dn')+'" title="'+esc(puPrcLab(pc)) + ' → 지금 '+fmtP(o.unitPrice)
                + ' ('+(pc.diff>0?'▲':'▼')+fmtP(Math.abs(pc.diff))+')&#10;친 값 그대로 저장됩니다.">'
                + (pc.diff>0?'▲':'▼') + '</span>' : '')
      +   '<input inputmode="'+(PRICE_DEC?'decimal':'numeric')+'" data-r="'+i+'" data-f="unitPrice" value="'+fmtP(o.unitPrice)+'" onchange="puSet('+i+',\'unitPrice\',this.value)">'
      + '</div></td>'
      + '<td class="num">'+fmt(n(o.amt)*sg)+'</td>'
      /* ★DC 는 소수점 입력 가능 (2026-08-17 요청) — 단가와 같은 방식(decimal·fmtP).
         종전 numeric+fmt 는 ***찍어도 정수로 잘렸다*** — 화면에도 저장에도 소수가 안 남았다.
         거래처 DC율로 자동 계산된 값이면 파랑 + 툴팁 (2026-09-11) */
      + '<td><input inputmode="decimal" data-r="'+i+'" data-f="dcAmt" value="'+fmtP(o.dcAmt)+'"'
      +   (o._dcByAuto ? ' style="color:#1d4ed8" title="거래처 DC율 '+_venDc+'% 로 자동 계산 — 손으로 고치면 이 줄은 자동 계산을 멈춥니다"' : '')
      +   ' onchange="puSet('+i+',\'dcAmt\',this.value)"></td>'
      + '<td class="num">'+fmt(n(o.supplyAmt)*sg)+'</td>'
      + '<td class="num">'+fmt(n(o.vatAmt)*sg)+'</td>'
      + '<td class="num">'+fmt(n(o.totAmt)*sg)+'</td>'
      /* 서비스·비고 칸 — 회사 설정으로 숨기면 빈 칸(폭 0)만 남긴다. 값은 _rows 에 그대로 있어 저장된다 (2026-09-11) */
      + (SVC_FLD ? '<td><input inputmode="numeric" data-r="'+i+'" data-f="serviceQty" value="'+n(o.serviceQty)+'" onchange="puSet('+i+',\'serviceQty\',this.value)"></td>' : '<td class="fh"></td>')
      + (RMK_FLD ? '<td><input class="txt" data-r="'+i+'" data-f="remark" value="'+esc(o.remark)+'" onchange="puSet('+i+',\'remark\',this.value)"></td>' : '<td class="fh"></td>')
      + '<td><input type="checkbox" '+(o.eventYn==='Y'?'checked':'')+' onchange="puSet('+i+',\'eventYn\',this.checked?\'Y\':\'N\')"></td>'
      + '<td><select onchange="puSet('+i+',\'trxGb\',this.value)" style="border:0;background:transparent;font-size:12.5px">'
      +   '<option '+(o.trxGb==='매입'?'selected':'')+'>매입</option><option '+(o.trxGb==='반품'?'selected':'')+'>반품</option>'
      +   ((BAD_RTN || o.trxGb==='불량반품') ? '<option '+(o.trxGb==='불량반품'?'selected':'')+' title="반품과 같이 재고에서 빠지고 매입액이 줄어듭니다">불량반품</option>' : '')
      +   '</select></td>'
      + (lwOn ? '<td style="padding:1px 3px">'+puLwCell(o,i)+'</td>' : '<td class="fh"></td>')   /* 줄 창고 (2026-12-16) */
      + '</tr>';
  });
  document.getElementById('puBody').innerHTML = h;
  puLwSumRender();                       // 창고가 나뉜 전표면 그리드 밑에 한 줄 (2026-12-16)
  puGridBind(); puGridPager();
  puCalc();
  puPrcWarnRender();                     // 이전 단가와 다른 줄 안내 (2026-09-13 되살림)
  try{ puMvNoteRender(); }catch(e){}     // 반품·수량 축소 + 창고 이동 있는 품목 안내 (2026-12-18)
  puPackWarnRender();                    // 입수가 마스터와 다른 줄 안내 (2026-10-31)
  puRtnRefSoon();                        // 🔎 반품 대사 패널 (2026-10-16)
  puRestoreFocus(_keep);                 // _focusNext 가 있으면 그 칸으로, 없으면 있던 칸 그대로
}
function puSet(i, k, v){
  var o = _rows[i]; if(!o) return;
  if (o.prodCd) _prcRow = o;             // 안내줄 = 지금 고치는 줄 (2026-09-13 「작업하는 내용만」)
  o[k] = (k==='remark'||k==='eventYn'||k==='trxGb') ? v : n(v);
  /* 회사 설정(2026-09-11) — 단가·수량 소수점을 안 쓰면 친 값을 반올림 · DC 를 손으로 고치면 그 줄은 자동 DC 를 멈춘다 */
  if (k==='unitPrice' && !PRICE_DEC) o[k] = Math.round(o[k]);
  if ((k==='boxQty'||k==='eaQty') && !QTY_DEC) o[k] = Math.round(o[k]);
  if (k==='dcAmt') { o._dcAuto = false; o._dcByAuto = false; }
  /* ★단가를 고쳤는데 이전 매입단가와 다르면 그 자리에서 알린다 (2026-09-12 요청 · 09-13 되살림).
       값은 그대로 둔다 — 되돌리는 것이 아니라 「달라졌다」를 놓치지 않게 하는 것이 요구다.
       배지·안내줄은 puRender 가 그리므로 여기서는 토스트(한 번 뜨고 사라짐)만 띄운다. */
  if (k==='unitPrice') {
    var _pc = puPrcDiff(o);
    if (_pc && window._toast)
      _toast(puPrcLab(_pc) + ' → 지금 ' + fmtP(o.unitPrice) + ' ' + (_pc.diff > 0 ? '▲' : '▼') + fmtP(Math.abs(_pc.diff)), 'warn');
  }
  /* ★수량에 음수를 치면 「반품 + 양수」로 바꾼다 (2026-09-05 — 2026-07-29/0005 부호 이중반전 사고)
       규칙 : 줄의 수량·금액은 늘 양수, 반품은 거래구분으로만. 합계(puCalc)·저장 머리·SQL·재고원장이 모두
       「반품이면 −」를 각자 붙이므로, 줄 자체가 음수면 두 번 뒤집혀 반품이 +매입·+재고로 들어간다. */
  if ((k==='boxQty'||k==='eaQty') && o[k] < 0) { o[k] = Math.abs(o[k]); if (!isRtn(o.trxGb)) o.trxGb = '반품'; }
  puCalcRow(o);
  if (i === _rows.length-1 && o.prodCd) puEnsureTail();   // 마지막 줄을 쓰면 새 줄 자동 추가(그 줄이 보이게)
  puRender();
}
/* 담당자 = 저장하는 로그인 사용자 (2026-11-11 사용자 「로그인 사용자로 바꿔줘요」) — 거래처 담당자는 더 이상 안 옮긴다. 서버(save 관문)가 새 전표엔 로그인 사용자를, 고친 전표엔 원래 담당자를 지킨다 */
function puMgrMe(){ var m=document.getElementById('puMgrNm'); m.value='${sessionScope.s_user_nm}'; m.dataset.cd='${sessionScope.s_user_id}'; }
function puCalcRow(o){
  o.boxQty = Math.abs(n(o.boxQty)); o.eaQty = Math.abs(n(o.eaQty));   // 어느 길로 들어와도 수량은 양수 — 반품은 trxGb 로만 (2026-09-05)
  o.qty = n(o.boxQty) * (n(o.packQty)||1) + n(o.eaQty);
  if (QTY_DEC) o.qty = Math.round(o.qty * 1000) / 1000;
  /* 거래처 DC율 자동 (2026-09-11) — 판매등록 saCalcRow 와 같은 규칙.
       저장된 전표를 불러온 줄(_dcAuto=false)·손으로 DC 를 고친 줄은 건드리지 않는다. */
  if (o._dcAuto !== false && o.prodCd) {
    if (_venDc > 0) { o.dcAmt = Math.round(o.qty * n(o.unitPrice) * _venDc / 100); o._dcByAuto = true; }
    else if (o._dcByAuto) { o.dcAmt = 0; o._dcByAuto = false; }
  }
  /* ★DC 를 **빼고 나서** 반올림한다 (2026-08-17) — 먼저 반올림하면 DC 소수점이 버려진다.
     예) 49,990.5 − 10.5 = 49,980 / 종전 : 49,991 − 10 = 49,981 (DC 소수가 사라졌다) */
  o.amt = Math.round(o.qty * n(o.unitPrice) - n(o.dcAmt));
  /* 부가세 = ① 거래처 설정(TBL_VENDOR_MST.VAT_GB) × ② 품목 과세여부 (2026-08-03 요청)
       · 별도(기본) : 공급가 = 금액,        부가세 = 금액의 10%   → 합계 = 금액 + 부가세
       · 포함       : 공급가 = 금액 ÷ 1.1,  부가세 = 금액 − 공급가 → 합계 = 금액 (그대로)
       · 면세       : 부가세 0
     ★품목이 면세면 거래처가 무엇이든 면세다(면세 품목에 세금을 붙일 수는 없다).
     ★거래처를 바꾸면 담긴 줄을 전부 다시 계산한다(puVenVat 참고). */
  var vg = _venVat || VAT_DEF;
  var tax = (o.taxGb !== '면세') && (vg !== '면세');
  if (!tax)                 { o.supplyAmt = o.amt;                        o.vatAmt = 0; }
  else if (vg === '포함')   { o.supplyAmt = Math.round(o.amt / 1.1);      o.vatAmt = o.amt - o.supplyAmt; }
  else                      { o.supplyAmt = o.amt;                        o.vatAmt = Math.round(o.amt * 0.1); }
  o.totAmt = o.supplyAmt + o.vatAmt;
}
/* 거래처의 부가세 설정을 화면에 반영 — 담긴 줄 전부 재계산 + 거래처 칸 옆 표시 */
function puVenVat(o){
  _venVat = (o && o.vatGb) || VAT_DEF;
  _venDc  = (o && o.dcYn === 'Y') ? Math.max(0, n(o.dcRate)) : 0;   // 거래처 DC율 (2026-09-11)
  var b = document.getElementById('puVatTag');
  if (b) {
    b.textContent = '부가세 ' + _venVat;
    b.style.display = '';
    b.className = 'vat-tag' + (_venVat === '면세' ? ' free' : (_venVat === '포함' ? ' inc' : ''));
  }
  /* 담긴 줄을 다시 계산하고 화면·합계까지 갱신 — 거래처를 바꾸면 부가세가 그 자리에서 달라져야 한다 */
  _rows.forEach(puCalcRow); puRender();
}
function puDelRow(i){ _rows.splice(i,1); puTail(); puRender(); }
/* ── 행 순서 (2026-07-31) ───────────────────────────────
     발주한 순서 그대로 명세가 서야 한다. 저장할 때 화면 순서가 그대로 ROW_NO 1,2,3… 이 되므로
     여기서 줄을 옮기면 전표에도 그 순서로 남는다. 판매등록과 같은 동작이다.
     맨 아래 빈 줄은 항상 하나 있어야 한다 — '마지막 줄을 쓰면 새 줄이 붙는' 규칙(puSet)이 거기 걸려 있다. */
/* 마지막 줄에 상품이 들어오면 그 뒤에 빈 줄('선택')을 하나 남겨 둔다 (2026-08-03 요청).
   ★_pShown 까지 같이 늘려야 한다 — 줄을 배열에 넣기만 하고 '보여 줄 줄 수'를 안 늘리면
     줄은 생겼는데 화면에는 안 나온다(상품을 골라 담을 때 실제로 그랬다). */
function puEnsureTail(){
  var last = _rows[_rows.length-1];
  if (!last || last.prodCd) { _rows.push(emptyRow()); }
  if (_pShown < _rows.length) _pShown = _rows.length;
  puScrollTail();
}
/* 새로 생긴 빈 줄이 화면에 보이게 그리드를 끝까지 내린다 (2026-08-03 요청).
   그리드는 높이가 고정(210px)이라 줄이 늘면 아래로 밀려 나가는데, 지금까지는
   오른쪽 스크롤막대를 손으로 내려야 그 줄이 보였다.
   ★다시 그린 뒤라야 높이가 반영되므로 setTimeout 으로 한 박자 늦춘다. */
function puScrollTail(){
  setTimeout(function(){
    var w = document.getElementById('puGridWrap');
    if (!w) return;
    /* 사용자가 위쪽 줄을 보려고 일부러 올려 둔 경우까지 끌어내리지는 않는다 —
       마지막 줄 근처(두 줄 높이 안)에 있을 때만 따라 내린다. */
    var gap = w.scrollHeight - w.scrollTop - w.clientHeight;
    if (gap <= 74) w.scrollTop = w.scrollHeight;
  }, 0);
}
function puTail(){
  if (!_rows.length) { _rows.push(emptyRow()); return; }
  if (_rows[_rows.length-1].prodCd) _rows.push(emptyRow());
}
function puInsRow(i){
  _rows.splice(i, 0, emptyRow());
  puTail();
  _pShown = Math.min(_rows.length, Math.max(_pShown + 1, i + 2));   // 끼운 줄이 화면에 보이게
  puRender();
}
function puMoveRow(i, d){
  var j = i + d;
  if (j < 0 || j >= _rows.length) return;
  if (!_rows[i].prodCd && !_rows[j].prodCd) return;                 // 빈 줄끼리는 의미 없음
  var t = _rows[i]; _rows[i] = _rows[j]; _rows[j] = t;
  puTail();
  if (_pShown < j + 1) _pShown = Math.min(j + 1, _rows.length);
  puRender();
}
function puCalc(){
  var t = {box:0, ea:0, qty:0, amt:0, dc:0, sup:0, vat:0, tot:0, svc:0};
  _rows.forEach(function(o){
    if(!o.prodCd) return;
    var sign = isRtn(o.trxGb) ? -1 : 1;
    t.box += n(o.boxQty)*sign; t.ea += n(o.eaQty)*sign; t.qty += n(o.qty)*sign;
    t.amt += n(o.amt)*sign; t.dc += n(o.dcAmt); t.sup += n(o.supplyAmt)*sign;
    t.vat += n(o.vatAmt)*sign; t.tot += n(o.totAmt)*sign; t.svc += n(o.serviceQty);
  });
  document.getElementById('tBox').textContent=fmtQ(t.box); document.getElementById('tEa').textContent=fmtQ(t.ea);
  document.getElementById('tQty').textContent=fmtQ(t.qty); document.getElementById('tAmt').textContent=fmt(t.amt);
  /* ★DC 합계도 소수로 (2026-08-17) — 행은 10.5 인데 합계가 11 로 보이면 어긋난 것처럼 읽힌다 */
  document.getElementById('tDc').textContent=fmtP(t.dc);   document.getElementById('tSup').textContent=fmt(t.sup);
  document.getElementById('tVat').textContent=fmt(t.vat); document.getElementById('tTot').textContent=fmt(t.tot);
  document.getElementById('tSvc').textContent=fmt(t.svc);
  /* 거래후잔고 = 현잔고 − (이 전표가 이미 반영해 둔 금액) + (지금 화면 금액)
       · 신규     : _curNet = 0 → 현잔고 + 이번 전표
       · 수정 중  : 고친 만큼만 움직인다. 아무것도 안 고치면 현잔고와 같다
       · 삭제     : 저장 후 목록·잔고를 다시 읽으므로 그만큼 빠진다 */
  var now = n(document.getElementById('puBalNow').textContent);
  var net = t.tot - n(document.getElementById('puPayAmt').value) - n(document.getElementById('puDcAmt').value);
  document.getElementById('puBalAfter').textContent = fmt(now - _curNet + net);
  return t;
}
function puPayFill(){ document.getElementById('puPayAmt').value = n(document.getElementById('tTot').textContent); puCalc(); }
function puDcFill(){   // 털기 — 매입금액에서 지급액을 뺀 잔돈을 할인으로
  var rest = n(document.getElementById('tTot').textContent) - n(document.getElementById('puPayAmt').value);
  document.getElementById('puDcAmt').value = rest > 0 ? rest : 0; puCalc();
}

/* ── 저장 / 삭제 ──────────────────────────────────────── */
/* ★★서브코드로 매입을 잡는 것을 막는다 (2026-08-17 요청) ─────────────────────────────
   서브코드(거래처 매칭코드)는 '남의 코드'일 뿐 **재고의 주인이 아니다.**
   그 코드로 매입이 잡히면 ***같은 물건의 재고가 마스터코드와 서브코드로 갈라진다.***

   ★막는 곳은 **서버(purchaseSave)** 다 — 담기는 길이 여럿이라(상품선택·일괄담기·최근매입·전표복사)
     화면에서만 막으면 반드시 새는 길이 생긴다. 여기 있는 것은 **먼저 알려 주고 고쳐 주는** 편의다.
   ★[마스터코드로 바꾸기] 를 권한다 — 사용자가 목록을 다시 뒤지지 않아도 되게(2026-08-17 B안).
   ⚠서브코드의 등록·수정은 **막지 않는다.** 막는 것은 '매입자료로 잡는 것' 하나다.
   반환 : true = 저장 계속 / false = 저장 중단(사용자가 취소했거나 직접 고치겠다고 함) */
function puSubCodeGuard(items){
  var codes = items.map(function(o){ return o.prodCd; }).filter(Boolean);
  if (!codes.length) return Promise.resolve(true);
  return post('/prod/subCodeCheck.do', { codes: codes }, true)
    .then(function(r){ return r.json(); })
    .then(function(j){
      var subs = (j && j.data) || [];
      if (!subs.length) return true;                       // 서브코드 없음 — 그냥 저장
      var map = {};
      subs.forEach(function(s){ map[String(s.extItemCd)] = s; });
      var lines = subs.map(function(s){
        return '<div style="margin:4px 0"><b style="color:#c0392b">' + esc(s.extItemCd) + '</b> (서브)'
             + ' &nbsp;→&nbsp; 마스터 <b style="color:#1f7a4d">' + esc(s.prodCd) + '</b>'
             + (s.prodNm ? ' <span style="color:#5b6b7a;font-size:12.5px">' + esc(s.prodNm) + '</span>' : '')
             + '</div>';
      }).join('');
      return swConfirm(
          '<div style="text-align:left">서브코드로는 <b>매입을 잡을 수 없습니다.</b>'
        + '<div style="margin:8px 0;font-size:12.5px;color:#5b6b7a">서브코드로 매입하면 같은 물건의 재고가 두 코드로 갈라집니다.</div>'
        + lines
        + '<div style="margin-top:8px;font-size:12.5px;color:#5b6b7a">마스터코드로 바꿔 드릴까요? '
        + '[취소] 를 누르면 저장하지 않고 그대로 두니 직접 고치셔도 됩니다.</div></div>',
          null, '마스터코드로 바꾸기')
        .then(function(ok){
          if (!ok) return false;                            // 저장 중단 — 줄은 그대로 둔다
          _rows.forEach(function(o){
            var s = map[String(o.prodCd)];
            if (!s) return;
            /* 마스터 줄의 실제 값(규격·입수·매입가)은 이미 화면에 있는 상품마스터에서 가져온다 —
               서브 줄의 값을 그대로 물려주면 규격이 어긋난 채 저장된다. */
            var m = null;
            for (var i=0;i<_prods.length;i++){ if (String(_prods[i].prodCd) === String(s.prodCd)) { m = _prods[i]; break; } }
            o.prodCd = s.prodCd;
            o.prodSeq = (m && m.prodSeq) || s.prodSeq || null;
            o.prodNm = (m && m.prodNm) || s.prodNm || o.prodNm;
            if (m) { o.spec = m.spec || ''; if (m.packQty) o.packQty = m.packQty; }
          });
          puRender();
          return true;                                      // 바꿨으니 이어서 저장
        });
    })
    .catch(function(){ return true; });   // ★조회가 안 되면 저장을 막지 않는다 — 서버가 어차피 다시 막는다
}

/* ★저장 전에 «창고가 맞는지» 묻는다 (2026-12-16 사용자 「매입등록 저장 때도 창고 확인창 넣어줘요」) — 발주서 매입전환 창과 같은 확인창. 저장 관문의 맨 끝(다른 경고를 다 지난 뒤).
     · 새 전표·수정 모두 늘 한 번. 수정인데 창고가 달라졌으면 「본사 1A → 어비리 2A」 빨간 줄(재고가 그 창고로 옮겨 잡힌다).
     · 줄이 전부 반품이면 「빠져나갈 창고」로 말을 바꾼다. 창고 목록을 못 받았을 때는 묻지 않는다(서버가 기본창고 — 종전 동작).
     · 일괄등록 [일괄저장]은 이 관문을 안 지난다(제 저장 길). 취소 = 저장 안 함. */
function puWhGuard(items){
  if (!_puWh.length || !window._confirmBox) return Promise.resolve(true);
  var cd = puWhCd(), nm = puWhNmTxt() || '기본창고', w = _puWh.filter(function(x){ return x.whCd === cd; })[0];
  var edit = !!(_cur && _cur.purchSeq), old = edit ? String(_cur.whCd||'') : '', chg = !!(old && cd && old !== cd);
  var oldW = chg ? _puWh.filter(function(x){ return x.whCd === old; })[0] : null, oldNm = chg ? ((oldW && oldW.whNm) || _cur.whNm || old) : '';
  var its = (items||[]).filter(function(o){ return o && o.prodCd; }), allRtn = its.length > 0 && its.every(function(o){ return isRtn(o.trxGb); });
  /* 기본창고로 들어가고 창고가 안 바뀌는 저장은 묻지 않는다 (2026-12-17 — 매입 때 창고를 안 고른다). 옛 전표처럼 다른 창고가 걸려 있을 때만 종전 확인창 */
  var tq = 0; its.forEach(function(o){ tq += Math.abs(n(o.qty)); });
  var lg = puLwOn() ? puLwGroups(its) : [], split = lg.length > 1;   /* 줄 창고가 섞인 전표 (2026-12-16) */
  /* ★모든 줄을 «전표 창고가 아닌 한 창고»로 보낸 전표 (2026-12-16 사용자 그림 「맞나요」 — 12개 전부 어비리 2A 로 보냈는데 확인창이 「본사 1A」를 물었다) → 실제로 들어갈 창고를 크게 보여 준다 */
  var solo = (lg.length === 1 && !lg[0].head) ? lg[0] : null, headNone = split && !lg.some(function(x){ return x.head; });
  var msg = '<div style="font-size:13px;color:#3d4d5c;margin-bottom:6px">'+(allRtn ? '이 반품이 빠져나갈 창고' : '이 매입이 들어갈 창고')+(split ? ' <b style="color:#b45309">(전표 창고)</b>' : '')+'</div>'
    + '<div style="display:inline-block;padding:7px 16px;border-radius:10px;background:#fff7d6;border:2px solid #e0b93a;font-size:19px;font-weight:800;color:#1b4f86">🏬 '+esc(solo ? solo.lab : nm)+'</div>'
    + (solo ? '<div style="margin-top:8px;color:#c0392b;font-weight:700">⚠ 전표 창고는 '+esc(nm)+' 인데<br>모든 줄('+solo.n+'줄 · 수량 '+fmtQ(solo.q)+')을 '+esc(solo.lab)+' 로 보냅니다</div>' : '')
    + (headNone ? '<div style="margin-top:4px;font-size:12.5px;color:#c0392b;font-weight:700">전표 창고('+esc(nm)+')로 들어가는 줄은 없습니다</div>' : '')
    + (puDpIs() ? '<div style="margin-top:6px;font-size:13px;color:#6b3fa0;font-weight:700">📍 기타입고처 : '+esc((puDpOf()||{}).dlvNm||'')+' <span style="font-weight:400">(재고는 위 창고로)</span></div>' : '')
    + (!solo && w && w.siteNm ? '<div style="font-size:12.5px;color:#6b7a89;margin-top:4px">'+esc(w.siteNm)+(w.hqYn==='Y' && w.siteNm!=='본사'?' (본사)':'')+(w.defaultYn==='Y'?' · 기본창고':'')+'</div>' : '')
    + (chg ? '<div style="margin-top:8px;color:#c0392b;font-weight:700;white-space:nowrap">⚠ 창고가 바뀝니다 : '+esc(oldNm)+' → '+esc(nm)+'</div><div style="font-size:12.5px;color:#c0392b">재고가 '+esc(nm)+' 쪽으로 옮겨 잡힙니다</div>' : '')
    + (split ? '<div style="margin:10px auto 0;display:inline-block;text-align:left;padding:8px 14px;border-radius:10px;background:#fff7e8;border:1px solid #f0cf9a;font-size:13.5px;line-height:1.8">'
          + '<div style="font-weight:800;color:#b45309">⚠ 창고가 나뉘어 들어갑니다</div>'
          + lg.map(function(x){ return '<div style="white-space:nowrap">🏬 <b>'+esc(x.lab)+'</b>'+(x.head?' <span style="color:#6b7a89">(전표 창고)</span>':'')+' — '+x.n+'줄 · 수량 <b>'+fmtQ(x.q)+'</b></div>'; }).join('')
          + '</div>' : '')
    + '<div style="margin-top:10px;font-size:13px;color:#3d4d5c">매입일자 '+esc(document.getElementById('puDt').value||'')+' · 품목 '+its.length+'줄 · 수량 '+fmtQ(tq)+'</div>'
    + '<div style="margin-top:10px;font-weight:700">'+(split ? '창고별 수량이 맞습니까?' : '창고가 맞습니까?')+'</div>';
  return new Promise(function(resolve){
    _confirmBox({ msg:msg, icon:'🏬', okText:split ? '이대로 저장' : '이 창고로 저장', okColor:'blue', onOk:function(){ resolve(true); }, onCancel:function(){ resolve(false); } });
  });
}
function puSave(){
  var venCd = document.getElementById('puVenNm').dataset.cd || '';
  if (!venCd) { swErr('거래처를 선택하세요.'); return; }
  var items = _rows.filter(function(o){ return o.prodCd; });
  if (!items.length) { swErr('상품을 한 줄 이상 입력하세요.'); return; }
  return puSubCodeGuard(items).then(function(go){
    if (!go) return false;
    return puAdjGuard(items).then(function(go2){ return go2 ? puFixGuard(items).then(function(go3){ return go3 ? puMvGuard(items) : false; }).then(function(go3){ return go3 ? puWhGuard(items).then(function(go4){ return go4 ? puSaveGo() : false; }) : false; }) : false; });   /* 맨 끝 = 창고 확인 (2026-12-16) */
  });
}
/* ★전표 뒤에 재고조정을 한 품목 경고 (2026-11-25 사용자 「경고 넣어줘」).
     재고조정은 «그때 재고에 얼마를 더했다»로 저장된다 — 실물에 맞춰 조정한 뒤 그 전 날짜의 입고 전표를 지우거나 수량을 고치면 현재고가 그만큼 달라진다
     (2026-11-22 중복 매입전표 삭제로 두 품목 재고가 250 · 105 낮아진 일). 삭제·수정 저장 전에 서버에 물어 확인창에 알린다. ★막지 않는다.
     서버가 옛 판이거나 조회가 실패하면 빈 목록 = 경고 없이 종전 흐름. */
function puAdjAfter(purchSeq){
  if (!purchSeq) return Promise.resolve([]);
  return post('/mangr/purchaseAdjAfter.do', { purchSeq:purchSeq }, true)
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } } return (j && j.data) || []; })
    .catch(function(){ return []; });
}
/* list 의 delta = 저장(삭제) 뒤 현재고가 달라지는 양(삭제 = −수량 · 수정 = 새 수량 − 옛 수량) */
function puAdjWarnHtml(list, mode){
  if (!list || !list.length) return '';
  var md = function(d){ d = String(d||''); return d.length === 8 ? d.slice(4,6)+'-'+d.slice(6,8) : d; };
  var h = '<div class="pu-adjwarn" style="margin-top:9px;padding:8px 10px;border:1px solid #f0c36d;background:#fff8e1;border-radius:8px;text-align:left;font-size:12.5px;line-height:1.5;color:#5a4a1a">'
        + '<b>⚠ '+(mode === 'res' ? '이 전표를 지운 뒤에' : '이 전표 뒤에')+' 재고조정을 한 품목이 있습니다</b><br>'
        + (mode === 'del' ? '삭제하면' : mode === 'res' ? '되살리면' : '수량을 바꾸면') + ' 그때 맞춘 재고가 그만큼 달라집니다.';
  list.slice(0, 5).forEach(function(x){
    var cur = n(x.curQty), aft = cur + n(x.delta), nm = String(x.prodNm||'');
    h += '<div style="margin-top:4px">· <b>'+esc(x.prodCd)+'</b> <span title="'+esc(nm)+'">'+esc(nm.length > 16 ? nm.slice(0,16)+'…' : nm)+'</span><br>'
       + '<span style="padding-left:9px">현재고 '+fmtQ(cur)+' → <b style="color:#c0392b">'+fmtQ(aft)+'</b>'
       + ' <span style="color:#8a7a4a">('+esc(md(x.lastAdjDt))+' 조정 · 수정재고 '+fmtQ(x.lastAftQty)+(n(x.adjCnt) > 1 ? ' · 조정 '+n(x.adjCnt)+'회' : '')+')</span></span></div>';
  });
  if (list.length > 5) h += '<div style="margin-top:4px">· 외 '+(list.length-5)+'품목</div>';
  h += '<div style="margin-top:6px">실물에 맞춰 두었던 재고라면, '+(mode === 'del' ? '삭제' : mode === 'res' ? '되살린' : '저장')+' 뒤 <b>재고 일괄조정</b>으로 다시 맞추세요.</div></div>';
  return h;
}
/* 수정 저장 — 조정 뒤 품목의 «수량이 달라졌을 때만» 묻는다(단가·비고만 고친 저장은 그대로 지나간다). 새 전표는 해당 없음. */
function puAdjGuard(items){
  if (!_cur || !_cur.purchSeq) return Promise.resolve(true);
  return puAdjAfter(_cur.purchSeq).then(function(adj){
    if (!adj.length) return true;
    var now = {};
    (items||[]).forEach(function(o){ var c = String(o.prodCd||'').trim(); now[c] = (now[c]||0) + Math.abs(n(o.qty)) * (isRtn(o.trxGb) ? -1 : 1); });
    var ch = adj.filter(function(x){ x.delta = (now[String(x.prodCd||'').trim()]||0) - n(x.qty); return Math.abs(x.delta) > 0.0001; });
    if (!ch.length) return true;
    return swConfirm('수량이 바뀐 품목이 있습니다. 그대로 저장할까요?'+puAdjWarnHtml(ch, 'mod'), null, '저장');
  });
}
/* ★수정재고가 고정된 품목 안내 (2026-11-25 사용자 「앞 날짜 전표 넣을 때 안내도 넣어줘」).
     재고조정으로 맞춘 재고는 기준으로 고정된다(현재고 = 수정재고 + 맞춘 날짜부터의 입고·출고) — 맞춘 날짜보다 «앞 날짜»의 전표는 새로 넣거나 수량을 고쳐도 현재고가 안 달라진다.
     실사 뒤에 실제로 들어온 물건을 앞 날짜로 적으면 재고에 안 잡히므로 저장 직전에 한 번 알린다. ★막지 않는다.
     새 전표 = 품목 전부 · 수정 = 날짜를 옮겼거나 재고에 닿는 수량이 달라진 품목만(단가·비고만 고친 저장은 그대로 지나간다).
     서버가 옛 판이거나 조회가 실패하면 안내 없이 종전 흐름. */
function puFixHtml(list){
  var md = function(d){ d = String(d||''); return d.length === 8 ? d.slice(4,6)+'-'+d.slice(6,8) : d; };
  var h = '<div class="pu-fixwarn" style="margin-top:9px;padding:8px 10px;border:1px solid #9cc9bf;background:#eef7f4;border-radius:8px;text-align:left;font-size:12.5px;line-height:1.5;color:#1f4d44">'
        + '<b>🔒 재고를 맞춘 날짜보다 앞 날짜의 전표입니다</b><br>아래 품목은 저장해도 <b>현재고가 달라지지 않습니다</b>(맞춘 재고가 기준).';
  list.slice(0, 5).forEach(function(x){ var nm = String(x.prodNm||'');
    h += '<div style="margin-top:4px">· <b>'+esc(x.prodCd)+'</b> <span title="'+esc(nm)+'">'+esc(nm.length > 16 ? nm.slice(0,16)+'…' : nm)+'</span>'
       + ' <span style="color:#4f7a70">— '+esc(md(x.adjDt))+' 에 재고 '+fmtQ(n(x.aftQty))+' (으)로 맞춤</span></div>'; });
  if (list.length > 5) h += '<div style="margin-top:4px">· 외 '+(list.length-5)+'품목</div>';
  h += '<div style="margin-top:6px">재고를 맞춘 <b>뒤에</b> 실제로 들어온 것이라면, 전표 날짜를 맞춘 날짜 이후로 바꿔 저장하세요.</div></div>';
  return h;
}
/* 재고에 닿는 수량(품목별) — 반품은 − */
/* ══ 창고 이동 (2026-12-18 사용자 「매입등록에서도 창고이동만 별도 볼 수 있게 팝업으로」 · 「반품 및 수량조정 등 변경 시 창고이동 있으면 확인하라는 메시지」) ══
   · 자료 = /prod/stockMoveList.do(기간 안의 창고 이동 전부 — 서버 변경 없음)를 받아 이 전표 품목만 고른다. 실패하면 빈 목록(막지 않는다)
   · [🔁 창고이동] 팝업 = 보기 전용 · puMvGuard = 저장 관문(수량이 달라진 품목·뺀 품목·반품 줄에 이동이 있으면 한 번 묻는다) · 삭제 확인창에도 같은 줄 */
function puMvWhNm(cd){ var w=(_puWh||[]).filter(function(x){ return x.whCd===cd; })[0]; return w ? w.whNm : (cd||''); }
function puMvFor(cds, fromDt){
  cds=(cds||[]).filter(Boolean); if(!cds.length) return Promise.resolve([]);
  var set={}; cds.forEach(function(c){ set[c]=1; });
  return post('/prod/stockMoveList.do','fromDt='+encodeURIComponent(fromDt||'')+'&toDt=').then(function(r){ return r.ok ? r.json() : null; })
    .then(function(j){ return ((j&&j.data)||[]).filter(function(m){ return set[m.prodCd]; }); }).catch(function(){ return []; });
}
function puMvTable(list){
  return '<table class="pu-list" style="width:100%"><thead><tr><th style="width:96px">이동일자</th><th style="width:110px">상품코드</th><th>상품명</th><th style="width:210px">어느 창고에서 → 어느 창고로</th><th style="width:70px">수량</th><th>비고</th><th style="width:130px">등록</th></tr></thead><tbody>'
    +list.map(function(m){ return '<tr><td>'+esc(fmtDt(m.trxDt))+'</td><td>'+esc(m.prodCd)+'</td><td style="text-align:left">'+esc(m.prodNm||'')+'</td><td><b style="color:#1b4f86">'+esc(puMvWhNm(m.fromWh))+' → '+esc(puMvWhNm(m.toWh))+'</b></td><td style="text-align:right"><b>'+fmt(m.qty)+'</b></td><td style="text-align:left">'+esc(m.remark||'')+'</td><td style="font-size:12px;color:#5a6b7a">'+esc(String(m.regDttm||'').slice(5,16))+' '+esc(m.regUser||'')+'</td></tr>'; }).join('')+'</tbody></table>';
}
function puMvOpen(){
  var cds=_rows.filter(function(o){ return o.prodCd; }).map(function(o){ return o.prodCd; }).filter(function(c,i,a){ return a.indexOf(c)===i; });
  if(!cds.length){ swErr('전표를 먼저 고르거나 상품을 넣으세요.'); return; }
  var dt=document.getElementById('puDt').value||'';
  document.getElementById('mvTitle').textContent=(_cur&&_cur.purchSeq ? '전표 '+fmtDt(_cur.purchDt)+'-'+_cur.purchNo : '작성 중인 전표')+' · 품목 '+cds.length+'종';
  document.getElementById('mvBody').innerHTML='<div class="pu-msg">불러오는 중…</div>';
  document.getElementById('puMvPop').classList.add('on');
  puMvFor(cds, dt).then(function(list){
    document.getElementById('mvBody').innerHTML = list.length ? puMvTable(list)
      : '<div class="pu-msg">이 전표 품목은 '+esc(dt)+' 이후 창고 이동이 없습니다.<br><span style="font-size:12.5px;color:#5a6b7a">매입한 창고에 그대로 있습니다.</span></div>'; });
}
function puMvClose(){ document.getElementById('puMvPop').classList.remove('on'); }
/* [🔁 창고이동] 단추 색 (2026-12-18 사용자 「창고이동이 있으면 구분되게」) — 불러온 전표의 품목에 매입일자 이후 창고 이동이 있으면 주황 + 건수, 없으면 흰 단추.
   전표를 불러올 때(puApply)·새 전표(puNew)마다 다시 본다. 늦게 온 옛 응답은 버린다 */
var _puMvSeq=0;
function puMvBtnSync(){
  var b=document.getElementById('puMvBtn'); if(!b) return; var my=++_puMvSeq;
  var paint=function(k){ b.innerHTML='🔁 창고이동'+(k?' <b>'+k+'</b>':''); b.style.background=k?'#fff1dc':''; b.style.borderColor=k?'#e0a04a':''; b.style.color=k?'#b45309':''; b.style.fontWeight=k?'800':''; };
  var saved=!!(_cur && _cur.purchSeq), cds=saved ? _rows.filter(function(o){ return o.prodCd; }).map(function(o){ return o.prodCd; }).filter(function(c,i,a){ return a.indexOf(c)===i; }) : [];
  if(!cds.length){ paint(0); _puMvList=[]; puMvNoteRender(); return; }
  puMvFor(cds, fmtDt(String(_cur.purchDt||'').replace(/[^0-9]/g,''))).then(function(list){ if(my===_puMvSeq){ paint(list.length); _puMvList=list; puMvNoteRender(); if(list.length && !_origOn) try{ puRender(); }catch(e){} } });
}
/* 그리드 밑 안내 (2026-12-18 사용자 「반품·수량 축소일 때 창고 이동 있으면 메시지 밑에 — 간결하게」)
   저장된 전표에서 수량이 줄었거나(반품 줄 포함) 뺀 품목 가운데 창고 이동이 있는 것만 한 줄씩 */
var _puMvList=[];
function puMvNoteRender(){
  var box=document.getElementById('puMvNote'); if(!box) return;
  var hide=function(){ box.style.display='none'; box.innerHTML=''; };
  if(!(_cur && _cur.purchSeq) || !_puMvList.length) return hide();
  var old=_cur._fixQ||{}, now=puFixSum(_rows), mv={};
  _puMvList.forEach(function(m){ (mv[m.prodCd]=mv[m.prodCd]||[]).push(m); });
  var lines=Object.keys(mv).filter(function(c){ return old[c]!=null && (now[c]||0) < old[c]-0.0001; }).map(function(c){
    var m=mv[c], nm=String(m[0].prodNm||c).slice(0,24), a=old[c], b=now[c]||0;
    return '<b>'+esc(nm)+'</b> '+fmt(a)+' → '+fmt(b)+(b<=0?' (빠짐)':'')+' · 이동 '+m.map(function(x){ return esc(puMvWhNm(x.fromWh))+'→'+esc(puMvWhNm(x.toWh))+' '+fmt(x.qty); }).join(', ');
  });
  if(!lines.length) return hide();
  box.style.display='';
  box.innerHTML='🔁 창고 이동이 있는 품목입니다 — 저장 뒤 이동 수량을 맞추세요<a onclick="puMvGoStock()">창고별 재고현황</a><br>'+lines.join('<br>');
}
(function(){ var a0=puApply, n0=puNew;
  puApply=function(){ var r=a0.apply(this, arguments); try{ puMvBtnSync(); }catch(e){} return r; };
  puNew=function(){ var r=n0.apply(this, arguments); try{ puMvBtnSync(); }catch(e){} return r; }; })();
/* ══ 최초입고 · 이동 경로 말풍선 (2026-12-21 사용자 「최초입고 표시하고 상단도 최초입고 하고 마우스대면 이동 경로 표시 몇개 이동했는지도」) ══
   · 창고 칸(위 표 줄 · 아래 목록)은 늘 «처음 들어온 창고»(매입 때의 창고)다 — 이동은 전표를 고치지 않는다.
   · 이동 경로 = 매입일자 이후 그 품목의 창고 이동을 날짜순으로 보며, 최초입고에서 나간 것과 거기서 다시 옮긴 것을 잇는다(다른 창고끼리의 이동은 안 잇는다).
   · 🔁숫자 = 최초입고에서 나간 수량 합. 같은 품목을 다른 매입으로도 받았으면 그 몫이 섞일 수 있다(이동 기록에 전표 번호가 없다) */
function d8x(v){ return String(v||'').replace(/[^0-9]/g,''); }
function puMvChain(cd, initWh, fromDt, list){
  var fr=d8x(fromDt), reach={}; reach[initWh||'']=1;
  return (list||[]).filter(function(m){ return m.prodCd===cd && (!fr || d8x(m.trxDt)>=fr); })
    .sort(function(a,b){ var x=d8x(a.trxDt), y=d8x(b.trxDt); return x<y?-1:(x>y?1:0); })
    .filter(function(m){ if(!reach[m.fromWh||'']) return false; reach[m.toWh||'']=1; return true; });
}
function puMvOutQty(o, initWh){
  if(!(_cur && _cur.purchSeq) || !o || !o.prodCd || !_puMvList.length) return 0;
  return puMvChain(o.prodCd, initWh, _cur.purchDt, _puMvList).filter(function(m){ return m.fromWh===initWh; }).reduce(function(a,m){ return a+n(m.qty); }, 0);
}
function puMvTipHtml(nm, initWh, inQty, chain){
  var h=(nm?'<b>'+esc(nm)+'</b><br>':'')+'최초입고 <b style="color:#1b4f86">'+esc(puMvWhNm(initWh))+'</b>'+(inQty!=null?' · 입고 <b>'+fmt(inQty)+'</b>':'');
  if(!chain.length) return h+'<br><span class="dim">창고 이동 없음 — 처음 들어온 창고에 그대로입니다</span>';
  var out=chain.filter(function(m){ return m.fromWh===initWh; }).reduce(function(a,m){ return a+n(m.qty); }, 0);
  return h+'<br><span class="mv">🔁 이동 '+chain.length+'건 · 최초입고에서 '+fmt(out)+' 옮김</span><br>'
    +chain.map(function(m){ return esc(fmtDt(m.trxDt))+' &nbsp;'+esc(puMvWhNm(m.fromWh))+' → '+esc(puMvWhNm(m.toWh))+' <b>'+fmt(m.qty)+'</b>'+(m.remark?' <span class="dim">'+esc(m.remark)+'</span>':''); }).join('<br>');
}
var _tipEl=null;
function puTipShow(el, html){
  var t=document.getElementById('puHovTip'); if(!t){ t=document.createElement('div'); t.id='puHovTip'; document.body.appendChild(t); }
  t.innerHTML=html; t.style.display='block';
  var r=el.getBoundingClientRect(), w=t.offsetWidth, hh=t.offsetHeight;
  var x=Math.max(6, Math.min(r.right-w, window.innerWidth-w-6)), y=r.bottom+4; if(y+hh>window.innerHeight-6) y=Math.max(6, r.top-hh-4);
  t.style.left=x+'px'; t.style.top=y+'px';
}
function puTipHide(){ _tipEl=null; var t=document.getElementById('puHovTip'); if(t) t.style.display='none'; }
function puTipLine(i, el){
  var o=_rows[i]; if(!o || !o.prodCd) return; _tipEl=el;
  var init=puLwOf(o)||puWhCd(), saved=!!(_cur && _cur.purchSeq);
  var chain=saved ? puMvChain(o.prodCd, init, _cur.purchDt, _puMvList) : [];
  puTipShow(el, puMvTipHtml(String(o.prodNm||o.prodCd).slice(0,40), init, n(o.qty), chain)+(saved?'':'<br><span class="dim">저장 전 전표 — 저장하면 이 창고로 들어갑니다</span>'));
}
/* 아래 목록 — 그 전표의 품목(purchaseDetail)과 매입일자 이후 이동(stockMoveList)을 처음 올릴 때 한 번 받아 둔다 */
var _tipCache={};
function puTipList(i, el){
  var o=_list[i]; if(!o || !o.purchSeq) return; _tipEl=el; var seq=String(o.purchSeq);
  var draw=function(c){ if(_tipEl!==el) return;
    var byWh={}, rows=[];
    (c.items||[]).forEach(function(x){ if(!x.prodCd) return; var w=x.whCd||c.whCd||o.whCd||''; var ch=puMvChain(x.prodCd, w, c.purchDt, c.moves);
      byWh[w]=1; if(ch.length) rows.push({ nm:String(x.prodNm||x.prodCd).slice(0,24), w:w, ch:ch }); });
    var h='전표 '+esc(fmtDt(o.purchDt))+'-'+esc(o.purchNo)+' · '+esc(o.vendorNm||'')+'<br>최초입고 <b style="color:#1b4f86">'+Object.keys(byWh).map(function(w){ return esc(puMvWhNm(w)); }).join(' · ')+'</b> · 품목 '+n(o.prodCnt)+'종';
    if(!rows.length) h+='<br><span class="dim">창고 이동 없음 — 처음 들어온 창고에 그대로입니다</span>';
    else { var cnt=rows.reduce(function(a,x){ return a+x.ch.length; }, 0);
      h+='<br><span class="mv">🔁 이동 '+cnt+'건 (품목 '+rows.length+'종)</span><br>'+rows.slice(0,8).map(function(x){
        return '<b>'+esc(x.nm)+'</b> '+x.ch.map(function(m){ return esc(fmtDt(m.trxDt).slice(5))+' '+esc(puMvWhNm(m.fromWh))+'→'+esc(puMvWhNm(m.toWh))+' <b>'+fmt(m.qty)+'</b>'; }).join(', '); }).join('<br>')
        +(rows.length>8 ? '<br><span class="dim">외 '+(rows.length-8)+'종</span>' : ''); }
    puTipShow(el, h); };
  if(_tipCache[seq]) return draw(_tipCache[seq]);
  puTipShow(el, '<span class="dim">이동 내역을 불러오는 중…</span>');
  post('/mangr/purchaseDetail.do','purchSeq='+seq).then(function(r){ return r.json(); }).then(function(j){
    var d=(j&&j.data)||{}, items=d.items||[], cds=items.map(function(x){ return x.prodCd; }).filter(function(c,k,a){ return c && a.indexOf(c)===k; });
    return puMvFor(cds, fmtDt(d8x(d.purchDt||o.purchDt))).then(function(mv){ _tipCache[seq]={ items:items, whCd:d.whCd||o.whCd, purchDt:d.purchDt||o.purchDt, moves:mv }; draw(_tipCache[seq]); });
  }).catch(function(){ if(_tipEl===el) puTipShow(el, '<span class="dim">이동 내역을 못 불러왔습니다</span>'); });
}
function puMvGoStock(){ var P=window.parent; if(!P || P===window || typeof P.logiFrame!=='function'){ swErr('물류관리 화면 안에서 열어 주세요.'); return; }
  puMvClose(); P.logiFrame('whStock', CTX+'/prod/whStock.do', P.document.querySelector('a.mi[data-key="whStock"]')); }
function puMvWarnHtml(list){
  if(!list || !list.length) return '';
  return '<div style="margin-top:10px;padding:8px 10px;border:1px solid #e6b3ad;background:#fdf1ef;border-radius:8px;text-align:left;font-size:13px;line-height:1.6">'
    +'<b style="color:#c0392b">🔁 창고 이동이 있습니다</b><br>'
    +list.slice(0,4).map(function(m){ return esc(String(m.prodNm||m.prodCd).slice(0,20))+' · '+esc(puMvWhNm(m.fromWh))+'→'+esc(puMvWhNm(m.toWh))+' <b>'+fmt(m.qty)+'</b>'; }).join('<br>')
    +(list.length>4 ? '<br>외 '+(list.length-4)+'건' : '')
    +'<br><span style="color:#5a6b7a">이동은 자동으로 안 바뀝니다 — 창고별 재고현황에서 맞추세요.</span></div>';
}
/* 저장 관문 — 저장된 전표에서 수량이 달라졌거나 뺀 품목, 그리고 반품 줄의 품목에 창고 이동이 있으면 한 번 묻는다(막지 않는다) */
function puMvGuard(items){
  var edit=!!(_cur && _cur.purchSeq), old=(edit && _cur._fixQ) || {}, now=puFixSum(items), set={};
  if(edit) Object.keys(now).concat(Object.keys(old)).forEach(function(c){ if(Math.abs((now[c]||0)-(old[c]||0))>0.0001) set[c]=1; });
  (items||[]).forEach(function(o){ if(o && o.prodCd && (isRtn(o.trxGb) || n(o.qty)<0) && !(edit && !set[o.prodCd] && old[o.prodCd]!=null)) set[o.prodCd]=1; });
  var cds=Object.keys(set); if(!cds.length) return Promise.resolve(true);
  var from=edit ? fmtDt(String(_cur._fixDt||_cur.purchDt||'').replace(/[^0-9]/g,'')) : '';
  return puMvFor(cds, from).then(function(list){ if(!list.length) return true; return swConfirm('그대로 저장할까요?'+puMvWarnHtml(list), null, '저장'); }).catch(function(){ return true; });
}
function puFixSum(items){
  var m = {}; (items||[]).forEach(function(o){ var c = String((o && o.prodCd) || '').trim(); if (!c) return;
    var q = Math.abs(n(o.qty)); m[c] = (m[c]||0) + ((isRtn(o.trxGb) || n(o.qty) < 0) ? -q : q); });
  return m;
}
function puFixGuard(items){
  var dt = String(document.getElementById('puDt').value||'').replace(/[^0-9]/g,''), now = puFixSum(items);
  var edit = !!(_cur && _cur.purchSeq), old = (edit && _cur._fixQ) || {}, same = edit && String(_cur._fixDt||'').replace(/[^0-9]/g,'') === dt;
  var cds = Object.keys(now).concat(Object.keys(old)).filter(function(c, i, a){ return a.indexOf(c) === i; })
              .filter(function(c){ return !same || Math.abs((now[c]||0) - (old[c]||0)) > 0.0001; });
  if (dt.length !== 8 || !cds.length) return Promise.resolve(true);
  return post('/prod/adjFixCheck.do', { dt:dt, prodCds:cds }, true)
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } }
      var list = (j && j.data) || []; if (!list.length) return true;
      return swConfirm('그대로 저장할까요?'+puFixHtml(list), null, '저장'); })
    .catch(function(){ return true; });
}
function puSaveGo(){
  var venCd = document.getElementById('puVenNm').dataset.cd || '';
  var items = _rows.filter(function(o){ return o.prodCd; });
  var t = puCalc();
  var dto = {
    purchSeq: _cur ? _cur.purchSeq : null,
    poSeq: (items.filter(function(o){ return o.poSeq; })[0]||{}).poSeq||null,   // 대표 발주(표시용, 2026-09-16) — 없으면 null → 수정 저장 때 기존 값 유지(ISNULL)
    purchDt: document.getElementById('puDt').value,
    purchNo: document.getElementById('puNo').value,
    vendorCd: venCd, vendorNm: document.getElementById('puVenNm').value,
    mgrCd: document.getElementById('puMgrNm').dataset.cd||'', mgrNm: document.getElementById('puMgrNm').value,
    whCd: puWhCd(), whNm: puWhNmTxt(), dlvTo: puDpVal(),
    totBoxQty:t.box, totEaQty:t.ea, totQty:t.qty,
    supplyAmt:t.sup, vatAmt:t.vat, totAmt:t.tot, dcAmt:n(document.getElementById('puDcAmt').value),
    payGb: document.getElementById('puPayGb').value, payAmt:n(document.getElementById('puPayAmt').value),
    remark: document.getElementById('puRemark').value,
    items: items
  };
  /* 성공 여부를 promise 로 돌려준다 — 일괄등록이 '저장 후 팝업 유지' 흐름에서 결과를 봐야 한다(2026-08-06) */
  return post('/mangr/purchaseSave.do', dto, true).then(function(r){
    return r.text().then(function(t2){ if(!r.ok) throw new Error(t2); return t2; });
  }).then(function(t2){ var bad=puDpBad(t2); return puPoDueFlush(items).then(function(dm){ return (dm||'')+(bad?puDPBAD:''); }); })   /* 발주분 창에서 고친 「남는 수량 입고예정일」 (2026-12-09) */
    .then(function(dm){ swOk('저장했습니다.'+(dm||'')); puNew(); puLoad(); return true; })
    .catch(function(e){ swErr('저장에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); return false; });
}
function puDelete(){
  if (!_cur) { swErr('목록에서 전표를 먼저 선택하세요.'); return; }
  var delSeq = _cur.purchSeq;
  /* 삭제 전 — 이 전표 뒤에 재고조정을 한 품목이 있으면 확인창에 같이 알린다 (2026-11-25 puAdjAfter) */
  puAdjAfter(delSeq).then(function(adj){
    adj.forEach(function(x){ x.delta = -n(x.qty); });
    /* 창고 이동이 있는 품목도 같이 알린다 (2026-12-18) */
    var mcds=Object.keys((_cur && _cur._fixQ) || {});
    return puMvFor(mcds, fmtDt(String(_cur.purchDt||'').replace(/[^0-9]/g,''))).then(function(mv){
      return swConfirm('이 전표를 삭제할까요?<br><span style="font-size:13px;color:#3d4d5c">재고(수불원장)에 기록된 입고도 함께 취소됩니다.</span>'+puAdjWarnHtml(adj, 'del')+puMvWarnHtml(mv), null, '삭제'); });
  })
    .then(function(ok){
      if(!ok) return;
      if(!_cur || _cur.purchSeq !== delSeq) return;   // 묻는 사이 다른 전표를 골랐으면 지우지 않는다
      post('/mangr/purchaseDelete.do', { purchSeq:_cur.purchSeq, purchDt:_cur.purchDt, purchNo:_cur.purchNo }, true)
        .then(function(r){ if(!r.ok) return r.text().then(function(t){ throw new Error(t); }); swOk('삭제했습니다.'); puNew(); puLoad(); })
        .catch(function(e){ swErr('삭제에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
    });
}

/* ── 전표 목록 ────────────────────────────────────────── */
function puLoad(){
  if(window.ppvLoad) window.ppvLoad();   /* 상품 사진 정보 — 조회할 때마다 다시(그 사이 상품코드 등록에서 넣은 사진이 보이게) */
  /* 품목 매입이력 (2026-11-05) — 품목 칸에 코드가 남아 있으면 그 품목으로, 비어 있으면 보통 목록(품목 모드 해제) */
  var pphq=(document.getElementById('pphQ').value||'').trim().split(' ')[0];
  if(pphq){ _pph.cd=pphq; pphLoad(); return; }
  pphExit();
  /* ★검색기간은 늘 건다 — 거래처명은 그 기간 안에서 거르는 조건 (2026-11-09 사용자 「매입등록도 마찬가지로」 — 판매등록 saLoad 와 같다).
       2026-10-31 에는 「거래처 입력 시에는 일자 상관없이 검색」으로 거래처명이 있으면 기간을 비워 보냈는데, 사용자가 되돌렸다.
       전체 기간이 필요하면 기간 칸을 넓히면 된다. */
  var nm = (document.getElementById('puFindNm').value||'').trim();
  var b = 'fromDt='+encodeURIComponent(document.getElementById('puFrom').value)
        + '&toDt='+encodeURIComponent(document.getElementById('puTo').value)
        + '&findData='+encodeURIComponent(nm);
  document.getElementById('puListBody').innerHTML = '<tr><td colspan="10" class="pu-msg">조회 중…</td></tr>';
  _tipCache={};   /* 목록을 다시 받으면 이동 말풍선도 새로 (2026-12-21) */
  post('/mangr/purchaseList.do', b).then(function(r){return r.json();}).then(function(j){
    _list = (j&&j.data)||[];
    if(puItlOn()) puItlLoad().then(puListRender); else puListRender();   /* 상품코드 같이보기 — 품목 줄을 받은 뒤 그린다(못 받아도 목록은 그린다) */
  }).catch(function(e){ document.getElementById('puListBody').innerHTML='<tr><td colspan="10" class="pu-msg" style="color:#c0392b">조회 오류 : '+esc(e.message)+'</td></tr>'; });
}
/* 하단 목록 — 5행만 보여주고 스크롤이 바닥에 닿으면 다음 5행을 이어붙인다(매출내역과 같은 방식).
     행수에 따라 화면 높이가 들쑥날쑥하던 것을 막는다(2026-07-25 요청).
     페이지 버튼 대신 아래에 '몇 건까지 나왔는지'와 [모두 표시]를 둔다. */
var LIST_ROWS = 5, _lShown = 0, _lBound = false;
/* 「반품 발생 n줄」 말풍선 — 어느 전표가 반품인지 (2026-11-27 사용자 「원본에도 반품 메세지는 있는데 어느 것이 반품인지 팁으로」).
   서버 rtnFromInfo = 줄마다 \n, 칸은 \t (반품 전표 일자-번호 · 품목코드 · 품명 · 거래구분 · 수량). 옛 서버(값 없음)면 종전 글 한 줄. */
function puRtnFromTip(o){
  var head='이 매입 전표를 원본으로 반품한 줄 '+n(o.rtnFromCnt)+'개';
  var ls=String(o.rtnFromInfo||'').split('\n').filter(function(x){ return x; });
  if(!ls.length) return esc(head+' — 비고의 「매입 일자-번호」로 셈');
  var out=[head+' — 반품 전표 :'];
  ls.forEach(function(x){ var c=x.split('\t'), s=String(c[0]||''), nm=String(c[2]||'');
    if(nm.length>34) nm=nm.slice(0,34)+'…';
    out.push('· '+s.slice(0,10)+' / '+s.slice(11)+'  '+(c[1]||'')+' '+nm+'  '+(c[3]||'반품')+' '+fmt(Number(c[4])||0)); });
  out.push('(이 목록에서 그 일자 · 번호의 빨간 「반품 n줄」 전표입니다)');
  return out.map(esc).join('&#10;');
}
function puRowHtml(o, i){
  return '<tr onclick="puPick('+i+')">'
    + '<td><button class="pu-btn" style="height:24px;padding:0 8px;font-size:12px" onclick="event.stopPropagation();puCopy('+i+')">복사저장</button></td>'
    + '<td>'+esc(fmtDt(o.purchDt))+'</td><td>'+esc(o.purchNo)+'</td>'
    + '<td style="color:#5a6b7a; font-size:12.5px">'+esc(o.vendorCd)+'</td>'   /* 매입처 코드 (2026-10-19) */
    /* 반품 줄이 든 전표는 거래처명 옆에 빨간 「반품 n줄」 (2026-10-16 사용자 「선택 전 반품이 있는지 표시」 — 종전엔 눌러서 위 명세를 봐야 알았다) */
    + '<td class="txt" style="text-align:left">'+esc(o.vendorNm)+(n(o.rtnCnt)?' <span style="display:inline-block;font-size:11px;font-weight:800;color:#c0392b;background:#fdecec;border-radius:6px;padding:1px 6px;margin-left:4px" title="반품(불량반품) 줄 '+n(o.rtnCnt)+'개가 든 전표">반품 '+n(o.rtnCnt)+'줄</span>':'')
    /* 원본 전표 표시 (2026-10-16 사용자 「원본에 대하여 반품 발생 표시」) — 이 전표에서 반품해 간 줄 수(주황) · 그 반품을 원위치한 줄 수(파랑) */
    + (n(o.rtnFromCnt)?' <span style="display:inline-block;font-size:11px;font-weight:800;color:#9a4b00;background:#fff1e0;border:1px solid #f0c9a4;border-radius:6px;padding:0 6px;margin-left:4px;cursor:help" title="'+puRtnFromTip(o)+'">반품 발생 '+n(o.rtnFromCnt)+'줄</span>':'')
    + (n(o.undoFromCnt)?' <span style="display:inline-block;font-size:11px;font-weight:800;color:#1b5e9e;background:#eaf2fb;border:1px solid #a9c4e3;border-radius:6px;padding:0 6px;margin-left:4px" title="그 반품을 원위치(재매입)한 줄 '+n(o.undoFromCnt)+'개">원위치 '+n(o.undoFromCnt)+'줄</span>':'')
    +'</td><td>'+esc(o.mgrNm)+'</td>'
    + '<td>'+n(o.prodCnt)+'</td><td class="num">'+fmt(o.totAmt)+'</td>'
    + '<td onmouseenter="puTipList('+i+',this)" onmouseleave="puTipHide()" style="cursor:help">'+puDpCell(o)+'</td><td>'+esc(o.regUser)+'</td></tr>'
    + puItlRow(o, i);
}
/* ── ☑ 상품코드 같이보기 (2026-12-11) ── 전표 줄 밑에 그 전표의 품목 줄. 줄 자료는 기간의 매입·판매 명세 조회(/mangr/trxStatLines.do)에서 매입(gb P)만 골라 전표번호로 묶는다.
   ⚠그 조회는 3년을 넘는 기간이면 끝에서 3년만 준다 — 그보다 오래된 전표는 품목 줄 없이 전표 줄만 보인다.
   ⚠품목 줄(tr.itl)이 끼므로 «줄 번호로 고르는» 코드는 tr:not(.itl) 로 센다(puPick). */
var _itl = { key:'', map:null };
function puItlOn(){ var c=document.getElementById('puItl'); return !!(c && c.checked && window.konetItl); }
/* 품목 줄을 물을 기간 = «목록에 실제로 나온 전표»의 가장 이른 날 ~ 가장 늦은 날 (화면 기간 칸이 비어 있어도 목록과 어긋나지 않게) */
function puItlRange(){
  var a='', z='';
  _list.forEach(function(o){ var d=String(o.purchDt||'').replace(/[^0-9]/g,''); if(d.length!==8) return; if(!a||d<a) a=d; if(!z||d>z) z=d; });
  return a ? [a, z] : null;
}
function puItlLoad(){
  var rg=puItlRange(); if(!rg){ _itl={ key:'', map:{} }; return Promise.resolve(); }
  var fr=rg[0], to=rg[1], k=fr+'|'+to;
  return post('/mangr/trxStatLines.do','frDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)).then(function(r){return r.json();}).then(function(j){
    _itl = { key:k, map: konetItl.group((j&&j.data)||[], 'seq', function(x){ return x.gb==='P'; }) };
  }).catch(function(){ _itl = { key:k, map:null }; });   /* 못 받으면 전표 줄만 */
}
function puItlRow(o, i){
  if(!puItlOn() || !_itl.map) return '';
  var items=_itl.map[String(o.purchSeq)];
  if(puItlOrigOn()) return konetItl.row(10, puItlMerge(items), { attr:'onclick="puPick('+i+')"', amt:'totAmt', note:function(x){ return x._n>1 ? '<span style="color:#7a8896;font-size:11px">'+x._n+'줄 합침</span>' : ''; } });
  return konetItl.row(10, items, { attr:'onclick="puPick('+i+')"', amt:'totAmt' });
}
/* ★목록 원본보기 (2026-12-17 사용자 「하단도 원본보기」 — 위 표의 「원본보기」와 같은 뜻) — 품목 줄을 품목당 한 줄로.
     합치는 키 = 상품·구분·단가·규격(위 표 puOrigRows 와 같은 결 — 목록 줄 자료에는 창고·입수·발주 연결이 없어 이 넷으로 본다). 수량·금액은 더한 값.
     품목 줄은 「상품코드 같이보기」를 켜야 나온다 — 같이보기는 사람이 켠다(원본보기가 대신 켜지 않음). 켠 상태는 브라우저에 기억(konetItl.save). */
function puItlOrigOn(){ return false; }   /* 2026-12-17 removed with line-warehouse split (see CLAUDE.md) */
function puItlMerge(items){
  var g={}, ord=[];
  (items||[]).forEach(function(x){ var k=[x.prodCd, x.trxGb||'', n(x.unitPrice), x.spec||''].join('\u0001');
    if(!g[k]){ g[k]={}; Object.keys(x).forEach(function(p){ g[k][p]=x[p]; }); g[k].qty=0; g[k].supplyAmt=0; g[k].vatAmt=0; g[k].totAmt=0; g[k]._n=0; ord.push(k); }
    var m=g[k]; m.qty+=n(x.qty); m.supplyAmt+=n(x.supplyAmt); m.vatAmt+=n(x.vatAmt); m.totAmt+=n(x.totAmt); m._n++; });
  return ord.map(function(k){ var m=g[k]; m.qty=Math.round(m.qty*1000)/1000; return m; });
}
function puItlOrigToggle(){
  var on=puItlOrigOn(); if(window.konetItl) konetItl.save('puOrig', on);
  /* 같이보기는 사람이 켠다 (2026-12-17 사용자 「같이보기는 체크하게」) — 원본보기를 켜도 같이보기를 대신 켜지 않는다. 같이보기가 꺼져 있으면 품목 줄이 없으니 켜 둔 원본보기는 같이보기를 켤 때 적용된다 */
  if(_pph.mode) return;
  puListRender(); puItlMark();
}
function puItlToggle(){
  var on=document.getElementById('puItl').checked; if(window.konetItl) konetItl.save('pu', on);
  if(_pph.mode) return;                                  /* 품목 매입이력이 목록 자리를 쓰는 동안은 그대로 — 다음 [리스트조회] 때 적용 */
  var rg=puItlRange(), k=rg?rg.join('|'):'';
  var draw=function(){ puListRender(); puItlMark(); };
  if(on && (!_itl.map || _itl.key!==k)) puItlLoad().then(draw); else draw();
}
/* 다시 그린 뒤 위에 불러 둔 전표의 줄을 다시 칠한다(보이는 범위 안에 있을 때) */
function puItlMark(){
  if(!_cur || !_cur.purchSeq) return;
  var trs=document.querySelectorAll('#puListBody tr:not(.itl)');
  for(var i=0;i<_list.length && i<trs.length;i++) if(String(_list[i].purchSeq)===String(_cur.purchSeq)){ trs[i].classList.add('on'); break; }
}
function puListRender(){
  if(_pph.mode) return;   /* 품목 매입이력이 목록 자리를 쓰는 동안은 안 덮는다 (2026-11-05) */
  document.getElementById('puTotal').textContent = _list.length;
  var tb = document.getElementById('puListBody');
  if (!_list.length) { tb.innerHTML='<tr><td colspan="10" class="pu-msg">전표가 없습니다.</td></tr>'; _lShown=0; puPagerRender(); puSumRender(); return; }
  _lShown = Math.min(LIST_ROWS, _list.length);
  tb.innerHTML = _list.slice(0,_lShown).map(function(o,i){ return puRowHtml(o,i); }).join('');
  puListBind();
  puPagerRender(); puSumRender();
  puListFill();
}
function puListMore(cnt){
  if (_lShown >= _list.length) return;
  var to = Math.min(_lShown + (cnt||LIST_ROWS), _list.length), h='';
  for (var i=_lShown; i<to; i++) h += puRowHtml(_list[i], i);
  document.getElementById('puListBody').insertAdjacentHTML('beforeend', h);
  _lShown = to; puPagerRender();
}
/* ★★스크롤이 «생길 때까지» 먼저 채운다 (2026-09-10 — [모두 표시]를 걷으면서 같이 넣었다).
     한 묶음이 5줄인데 목록 상자는 그보다 높을 수 있다. 그러면 내용이 상자를 못 채워
     **스크롤바가 아예 안 생기고**, 스크롤로만 다음 묶음을 부르는 지금 구조에서는
     <나머지 44건을 볼 길이 없어진다>. (종전에는 [모두 표시] 단추가 그 탈출구였다.)
   ⇒ 상자보다 내용이 길어질 때까지 묶음을 더 붙인다. 그 뒤부터는 스크롤이 이어서 부른다.
   ⚠guard 는 무한루프 방지 — 줄 높이가 0 으로 잡히는 순간(숨겨진 탭 등)에도 멈춘다. */
function puListFill(){
  var w = document.getElementById('puListWrap');
  if (!w) return;
  var guard = 0;
  while (_lShown < _list.length && w.scrollHeight <= w.clientHeight + 4 && guard++ < 200) puListMore();
}
function puListBind(){
  var w = document.getElementById('puListWrap');
  if (!w || _lBound) return; _lBound = true;
  w.addEventListener('scroll', function(){
    if (_lShown >= _list.length) return;
    if (w.scrollTop + w.clientHeight >= w.scrollHeight - 30) puListMore();   // 바닥 30px 전에 미리
  });
}
/* ★목록 아래 안내 줄을 없앴다 (2026-09-10 요청 「해당 표시 없애고 스크롤」) —
     「n / m건 — 아래로 스크롤하면 이어서 나옵니다」 와 [모두 표시] 단추를 걷고 <스크롤만> 남긴다.
   ⚠걷은 것은 «표시»뿐이다 — 바닥에 닿으면 다음 묶음을 붙이는 규칙(puListBind → puListMore)은 그대로다.
     총 건수는 목록 위 [Total : n] 에 이미 있어 여기서 또 말할 필요가 없다.
   ⚠부르는 자리는 그대로 두었다(세 곳) — 함수만 비워야 「어디선가 다시 그려서 되살아나는」 일이 없다. */
function puPagerRender(){
  var el = document.getElementById('puPager');
  if (!el) return;
  el.innerHTML = '';
  el.style.display = 'none';          // 빈 칸(min-height 26px)이 남지 않게 자리째 접는다
}
function fmtDt(s){ s=String(s||''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; }
function puSumRender(){
  var p=0, r=0, pay=0, dc=0;
  _list.forEach(function(o){ var a=n(o.totAmt); if(a<0) r+=a; else p+=a; pay+=n(o.payAmt); dc+=n(o.dcAmt); });
  document.getElementById('sPurch').textContent=fmt(p);
  document.getElementById('sRet').textContent=fmt(r);
  document.getElementById('sPay').textContent=fmt(pay);
  document.getElementById('sDc').textContent=fmt(dc);
  document.getElementById('sUnpaid').textContent=fmt(p+r-pay-dc);
}
/* ══════════════ 🔎 품목 매입이력 (2026-11-05 — 판매등록·발주서 관리와 같은 꼴) ══════════════
   「품목」 칸에 코드·상품명 → /mangr/purchaseHistByProd.do 로 그 품목이 든 매입전표 줄 전부(날짜 무관, 최근 500줄)를 받아
   목록을 「거래처 줄(위) → 그 거래처 전표 줄(아래, 날짜 역순)」로 바꿔 그린다. 줄 클릭 = 그 전표 열기(puApply).
   코드를 끝까지 치면 0.4초 뒤 자동 조회 · 후보에 없는 코드도 Enter 로 조회. 지우기만 해서는 안 바뀌고 지우고 [리스트조회]면 보통 목록. */
function pphHide(){ var l=document.getElementById('pphList'); l.style.display='none'; _pph.idx=-1; }
function pphProd(cd){ cd=String(cd||''); for(var i=0;i<_prods.length;i++){ if(String(_prods[i].prodCd)===cd) return _prods[i]; } return null; }
function pphSuggest(){
  var q=(document.getElementById('pphQ').value||'').trim().toLowerCase(), l=document.getElementById('pphList'); _pph.cd=''; _pph.list=[];
  if(!q){ pphHide(); return; }
  for(var i=0;i<_prods.length && _pph.list.length<40;i++){ var p=_prods[i]; var hay=(String(p.prodCd)+' '+(p.prodNm||'')+' '+(p.spec||'')).toLowerCase(); if(hay.indexOf(q)>=0) _pph.list.push(p); }
  var exact=pphProd(document.getElementById('pphQ').value.trim());
  if(exact){ _pph.cd=String(exact.prodCd); clearTimeout(_pph.tm); _pph.tm=setTimeout(function(){ if(_pph.cd===String(exact.prodCd)){ pphHide(); pphLoad(); } }, 400); }
  if(!_pph.list.length){ l.innerHTML='<div style="color:#8a97a4;cursor:default">후보 없음 — Enter 를 누르면 친 코드로 조회합니다</div>'; l.style.display='block'; return; }
  l.innerHTML=_pph.list.map(function(p,i){ return '<div data-i="'+i+'" onmousedown="pphPick('+i+')"><b>'+esc(p.prodCd)+'</b> '+esc(p.prodNm||'')+(p.spec?' <span style="color:#8a97a4">'+esc(p.spec)+'</span>':'')+'</div>'; }).join('');
  l.style.display='block'; _pph.idx=-1;
}
function pphKey(e){
  var l=document.getElementById('pphList'), on=l.style.display==='block';
  if(e.key==='ArrowDown'||e.key==='ArrowUp'){ if(!on) return; e.preventDefault(); var nI=_pph.idx+(e.key==='ArrowDown'?1:-1); if(nI<0) nI=_pph.list.length-1; if(nI>=_pph.list.length) nI=0; _pph.idx=nI;
    Array.prototype.forEach.call(l.children, function(d,i){ d.classList.toggle('sel', i===nI); }); var sel=l.children[nI]; if(sel&&sel.scrollIntoView) sel.scrollIntoView({block:'nearest'}); return; }
  if(e.key==='Enter'){ e.preventDefault(); if(on && _pph.list.length) pphPick(_pph.idx>=0?_pph.idx:0); else { var q=(document.getElementById('pphQ').value||'').trim().split(' ')[0]; if(q.length>=4){ _pph.cd=q; pphHide(); pphLoad(); } } return; }
  if(e.key==='Escape'){ pphHide(); }
}
function pphPick(i){ var p=_pph.list[i]; if(!p) return; _pph.cd=String(p.prodCd); document.getElementById('pphQ').value=p.prodCd+' '+(p.prodNm||''); pphHide(); pphLoad(); }
function pphHead(on){ var tb=document.getElementById('puListBody').parentNode, th=tb.tHead; if(!th) return; if(_pph.thead0==null) _pph.thead0=th.innerHTML;
  if(on) th.innerHTML='<tr><th style="width:92px">매입일자</th><th style="width:56px">번호</th><th style="width:70px">코드</th><th>거래처 / 상품명(전표에 적힌 것)</th><th style="width:84px">담당</th><th style="width:60px">BOX</th><th style="width:60px">EA</th><th style="width:78px">수량</th><th style="width:84px">단가</th><th style="width:100px">공급가</th></tr>';
  else th.innerHTML=_pph.thead0; }
function pphExit(){ if(!_pph.mode) return; _pph.mode=false; _pph.cd=''; document.getElementById('pphQ').value=''; pphHead(false); var hd=document.getElementById('pphHead'); if(hd) hd.style.display='none'; }
function pphLoad(){
  var b=document.getElementById('puListBody');
  if(!_pph.cd){ swAlert('품목을 고르세요 — 코드나 상품명을 치면 후보가 뜹니다.'); return; }
  var p=pphProd(_pph.cd)||{}; _pph.mode=true; pphHead(true); _list=[]; _lShown=0;
  b.innerHTML='<tr><td colspan="10" class="pu-msg">조회 중…</td></tr>';
  /* 지운 전표도 함께 읽는다(2026-11-25) — 실패·옛 서버면 빈 목록이라 종전 화면 그대로 */
  Promise.all([ post('/mangr/purchaseHistByProd.do','prodCd='+encodeURIComponent(_pph.cd)).then(function(r){ return r.json(); }), pphDelLoad(_pph.cd) ]).then(function(pa){
    var j=pa[0], del=pa[1]||[];
    if(!_pph.mode) return;
    var rows=(j&&j.data)||[], h='', tq=0, ta=0, groups=[], gmap={};
    rows.forEach(function(o){ var k=String(o.vendorCd||'')+'|'+(o.vendorNm||''); var g=gmap[k]; if(!g){ g=gmap[k]={ nm:o.vendorNm||'(거래처 없음)', cd:o.vendorCd||'', rows:[], qty:0, amt:0, last:'' }; groups.push(g); } g.rows.push(o); var sg=(String(o.trxGb||'').indexOf('반품')>=0)?-1:1; g.qty+=sg*n(o.qty); g.amt+=sg*n(o.supplyAmt); if(String(o.purchDt||'')>g.last) g.last=String(o.purchDt||''); tq+=sg*n(o.qty); ta+=sg*n(o.supplyAmt); });
    groups.forEach(function(g){
      h+='<tr class="pphv"><td colspan="10">🏢 '+esc(g.nm)+(g.cd?' <span style="font-weight:400;color:#5a6b7a">['+esc(g.cd)+']</span>':'')+' <span style="font-weight:400;color:#37475a;margin-left:10px">전표 '+g.rows.length+'건 · 수량 '+fmt(g.qty)+' · 공급가 '+fmt(g.amt)+' · 최근 '+esc(fmtDt(g.last))+'</span></td></tr>';
      g.rows.forEach(function(o){ var ret=String(o.trxGb||'').indexOf('반품')>=0;
        h+='<tr class="pphi" onclick="pphOpen('+o.purchSeq+', this)" title="누르면 이 전표를 엽니다"><td>'+esc(fmtDt(o.purchDt))+'</td><td>'+esc(o.purchNo)+'</td><td style="color:#5a6b7a;font-size:12.5px">'+esc(o.vendorCd||'')+'</td>'
          +'<td class="txt" style="text-align:left;white-space:normal;color:#37475a">'+esc(o.prodNm||'')+(o.poSeq?' <span style="font-size:11px;color:#274b8f" title="발주서에서 전환된 줄">📋</span>':'')+(ret?' <span class="ret" style="color:#a6241c;font-weight:700">['+esc(o.trxGb)+']</span>':'')+'</td>'
          +'<td>'+esc(o.mgrNm||'')+'</td><td class="num">'+n(o.boxQty)+'</td><td class="num">'+n(o.eaQty)+'</td><td class="num'+(ret?' ret':'')+'"><b>'+fmt(o.qty)+'</b></td><td class="num">'+fmt(o.unitPrice)+'</td><td class="num">'+fmt(o.supplyAmt)+'</td></tr>'; });
    });
    if(!rows.length) h='<tr><td colspan="10" class="pu-msg">이 품목이 든 매입전표가 없습니다.</td></tr>';
    h+=pphDelHtml(del);
    b.innerHTML=h;
    document.getElementById('puTotal').textContent=rows.length;
    var hd=document.getElementById('pphHead'); hd.style.display=''; hd.innerHTML='🔎 <b>'+esc(_pph.cd)+'</b> '+esc(p.prodNm||'')+(p.spec?' <span style="color:#8a97a4">'+esc(p.spec)+'</span>':'')+' · 거래처 <b>'+groups.length+'곳</b> · 전표 '+rows.length+'건 · 수량 '+fmt(tq)+' · 공급가 '+fmt(ta)+(rows.length>=500?' <span style="color:#a6241c">(최근 500줄까지만)</span>':'')+' <span style="color:#8a97a4">— 날짜 무관 · 지우고 [리스트조회]로 돌아갑니다</span>';
  }).catch(function(e){ b.innerHTML='<tr><td colspan="10" class="pu-msg" style="color:#c0392b">조회 오류 : '+esc(e.message)+'</td></tr>'; });
}
/* ★품목 매입이력 맨 아래 «지운 전표» (2026-11-25 사용자 「삭제전표 여기서 확인해야 하나요」).
     이 목록은 살아 있는 전표만 보여 줘, 지운 매입전표는 어느 화면에서도 찾을 수 없었다(2026-11-22 중복 전표 09-16-0002 삭제 건).
     자료 = 품목별재고현황 「삭제된 입고」 줄과 같은 /prod/prodDelPurchList.do (그 품목이 든 지운 전표 · 지운 때 최근 순 20).
     ★보기만 — 누를 수 없다(지운 전표는 열 수 없다). 합계·건수에도 안 넣는다. */
function pphDelLoad(cd){
  return post('/prod/prodDelPurchList.do','prodCd='+encodeURIComponent(cd))
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } } return (j && j.result === 'OK' && j.data) || []; })
    .catch(function(){ return []; });
}
function pphDelHtml(list){
  if (!list || !list.length) return '';
  var h = '<tr class="pphv pphdel"><td colspan="10" style="background:#f1f2f4;color:#55606c">🗑 지운 전표 '+list.length+'건'
        + ' <span style="font-weight:400;margin-left:10px">삭제된 전표라 재고·매입액·위 합계에 들어 있지 않습니다 (보기만 — 되살리기는 목록 오른쪽 [🗑 삭제 전표]에서)</span></td></tr>';
  list.forEach(function(o){
    var del = String(o.delDttm||''), who = o.delUserNm || o.delUser || '';
    h += '<tr class="pphdel" style="color:#8a97a4;cursor:default" title="'+esc(fmtDt(o.purchDt)+'-'+(o.purchNo||'')+' 전표 — '+del+' '+who+' 삭제')+'">'
       + '<td>'+esc(fmtDt(o.purchDt))+'</td><td>'+esc(o.purchNo||'')+'</td><td></td>'
       + '<td class="txt" style="text-align:left;white-space:normal">'+esc(o.vendorNm||'')
       +   ' <span style="color:#c0392b;font-weight:700;white-space:nowrap">[삭제 '+esc(del.slice(0,16))+(who ? ' · '+esc(who) : '')+']</span></td>'
       + '<td></td>'   /* [↩ 되살리기] 단추는 뺐다 (2026-11-25 「품목 이력의 지운 전표 되살리기도 빼줘」) — 되살리기는 [🗑 삭제 전표] 창에서. 칸은 남겨 10칸 그대로 */
       + '<td class="num"></td><td class="num"></td><td class="num"><b>'+fmt(o.qty)+'</b></td><td class="num">'+fmt(o.unitPrice)+'</td><td class="num">'+fmt(o.amt)+'</td></tr>';
  });
  return h;
}
/* ★[🗑 삭제 전표] 창 (2026-11-25 사용자 그림 — 기간 목록 화면 「여기에 삭제전표 어디서 보나요」).
     품목을 몰라도 지운 전표를 찾게 — 목록의 검색기간(매입일자 또는 지운 날)·거래처명 그대로 /mangr/purchaseDelList.do 에 묻는다(지운 때 최근 순 300장).
     되살리기는 펼친 칸의 [↩ 체크한 품목 되살리기] → pphRestore(seq, 품목들). 옛 서버면 「읽지 못했습니다」 한 줄. */
function pdlOpen(){
  /* 처음 값 = 목록의 검색기간·거래처 — 창 안에서 따로 바꿔 찾을 수 있다 (2026-11-25 「검색도 가능하게」) */
  document.getElementById('pdlFr').value = document.getElementById('puFrom').value;
  document.getElementById('pdlTo').value = document.getElementById('puTo').value;
  document.getElementById('pdlQ').value = (document.getElementById('puFindNm').value||'').trim();
  document.getElementById('puDelPop').classList.add('on'); pdlLoad();
}
function pdlHit(o){   /* 검색어에 걸린 품목 — 「🔎 코드 품명 — 이 품목 250」(여럿이면 종 수와 합) */
  var c = n(o.hitCnt); if (!c) return '';
  return '<div class="dl-hit" style="margin-top:2px;font-size:12px;color:#0f6b5e;font-weight:700">🔎 '
       + (c === 1 ? esc(o.hitCd||'')+' '+esc(String(o.hitNm||'').slice(0,26))+' — 이 품목 '+fmt(o.hitQty) : '검색에 걸린 품목 '+c+'종 · 합 '+fmt(o.hitQty))+'</div>';
}
function pdlClose(){ document.getElementById('puDelPop').classList.remove('on'); }
function pdlLoad(){
  var b = document.getElementById('pdlBody'), fr = document.getElementById('pdlFr').value, to = document.getElementById('pdlTo').value, nm = (document.getElementById('pdlQ').value||'').trim();
  document.getElementById('pdlHead').textContent = '— '+fr+' ~ '+to+' (매입일자 또는 지운 날)'+(nm ? ' · 검색 「'+nm+'」' : '');
  b.innerHTML = '<tr><td colspan="8" class="pu-msg">조회 중…</td></tr>';
  post('/mangr/purchaseDelList.do', 'fromDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)+'&findData='+encodeURIComponent(nm))
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .then(function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } }
      if (!j || j.result !== 'OK') throw new Error((j && j.message) || '지운 전표를 읽지 못했습니다.');
      b.innerHTML = pdlHtml(j.data || []);
      document.getElementById('pdlHead').textContent += ' · '+(j.data||[]).length+'장'; })
    .catch(function(e){ b.innerHTML = '<tr><td colspan="8" class="pu-msg" style="color:#c0392b">'+esc(e.message||'지운 전표를 읽지 못했습니다.')+'</td></tr>'; });
}
function pdlHtml(list){
  if (!list || !list.length) return '<tr><td colspan="8" class="pu-msg">이 조건에 맞는 지운 매입전표가 없습니다.</td></tr>';
  var h = '';
  list.forEach(function(o){
    var cnt = n(o.lineCnt), nm = String(o.firstNm||'');
    h += '<tr style="cursor:pointer" onclick="pdlToggle('+Number(o.purchSeq)+', this, event)" title="누르면 이 전표의 품목별 수량이 펼쳐집니다"><td>'+esc(fmtDt(o.purchDt))+'</td><td>'+esc(o.purchNo||'')+'</td>'
       + '<td class="txt" style="text-align:left">'+esc(o.vendorNm||'')+(o.vendorCd ? ' <span style="color:#8a97a4;font-size:12px">['+esc(o.vendorCd)+']</span>' : '')+'</td>'
       + '<td class="txt" style="text-align:left;white-space:normal;color:#37475a" title="'+esc(nm)+'">'+esc(nm.length > 30 ? nm.slice(0,30)+'…' : nm)+(cnt > 1 ? ' <span style="color:#5a6b7a">외 '+(cnt-1)+'</span>' : '')+pdlHit(o)+'</td>'
       + '<td class="num">'+fmt(o.qty)+'</td><td class="num">'+fmt(o.totAmt)+'</td>'
       + '<td style="color:#c0392b;white-space:nowrap">'+esc(String(o.delDttm||'').slice(0,16))+'</td><td>'+esc(o.delUserNm||o.delUser||'')+'</td>'
       + '</tr>';   /* 줄의 「되살리기」 칸은 뺐다 (2026-11-25) — 줄을 눌러 펼친 칸에서 품목을 체크하고 되살린다 */
  });
  return h;
}
/* 줄을 누르면 그 전표의 품목별 수량을 밑에 편다 (2026-11-25 사용자 그림 — 9-16 전표 「수량 954」에 동그라미 「250개인데 확인해줘요」).
     목록의 수량은 전표 «전 품목 합»이다(250 + 105 + 599 = 954) — 품목마다 얼마였는지는 줄을 눌러 본다. 자료 = 되살리기 확인과 같은 조회(/mangr/purchaseRestoreInfo.do).
     다시 누르면 접힌다 · [↩ 되살리기] 단추 위를 누른 것은 무시한다. */
function pdlToggle(seq, tr, ev){
  if (ev && ev.target && ev.target.closest && ev.target.closest('button,input')) return;   /* 단추·체크 칸을 누른 것은 펼치지 않는다 */
  var nx = tr && tr.nextElementSibling;
  if (nx && nx.className === 'pdl-sub') { nx.parentNode.removeChild(nx); return; }
  var sub = document.createElement('tr'); sub.className = 'pdl-sub';
  sub.innerHTML = '<td colspan="8" style="background:#f7f9fb;text-align:left;padding:6px 12px;color:#5a6b7a">품목을 읽는 중…</td>';
  tr.parentNode.insertBefore(sub, tr.nextSibling);
  post('/mangr/purchaseRestoreInfo.do', { purchSeq:seq }, true).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); }).then(function(j){
    if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } }
    if (!j || j.result !== 'OK') throw new Error((j && j.message) || '품목을 읽지 못했습니다.');
    sub.innerHTML = '<td colspan="8" style="background:#f7f9fb;text-align:left;padding:6px 12px">'+pdlSubHtml(j.lines || [], seq)+'</td>';
  }).catch(function(e){ sub.innerHTML = '<td colspan="8" style="background:#f7f9fb;text-align:left;padding:6px 12px;color:#c0392b">'+esc(e.message||'품목을 읽지 못했습니다.')+'</td>'; });
}
/* ★펼친 품목에 전체 선택 · 개별 선택 (2026-11-25 사용자 그림 — 펼친 품목 줄에 동그라미 「펼쳐진 내용 전체선택 개별선택 살리기 · 되살리기는 전표 한 건씩으로」).
     ★처음엔 체크가 없다(같은 날 「처음엔 체크 안 된 상태로 해줘」 — 처음 판은 전부 체크였다). 하나도 안 고르고 누르면 안내만 하고 안 되살린다(통째는 [전체 선택]).
     ★되살리기 단추는 «펼친 칸 안의 [↩ 체크한 품목 되살리기]» 하나다 — 목록 줄의 「되살리기」 칸은 없다(같은 날 그림 「매입,판매 표시 되살리기 제거」 = 줄 단추에 동그라미).
       이 자리의 왕복 : 줄 단추 + 칸 단추 → 「체크 되살리기는 제거」를 칸 단추를 빼라는 뜻으로 읽어 줄 단추만 남김(잘못 읽음) → 줄 단추를 빼고 칸 단추를 되살림(지금).
     되살릴 품목만 체크하고 누르면 «그 전표에서 고른 품목만» 되살아난다 —
     전표 합계는 되살린 품목만으로 다시 계산되고, 나머지 품목은 지운 채로 남는다(그 전표는 살아나므로 남은 품목을 이 창에서 따로 되살릴 수는 없다).
     전부 체크돼 있으면 종전처럼 전표 통째. 전표 여러 장을 한꺼번에 되살리는 것은 없다(같은 날 잠깐 넣었다가 사용자 지시로 뺐다). */
function pdlSubHtml(lines, seq){
  if (!lines.length) return '<span style="color:#8a97a4">품목 줄이 없습니다.</span>';
  var h = '<div class="pdl-items" data-seq="'+Number(seq)+'" style="font-size:12.5px;color:#37475a;line-height:1.8">'
        + '<label style="cursor:pointer;font-weight:700"><input type="checkbox" class="pdl-ia" onclick="pdlItAll(this)"> 전체 선택</label>'
        + ' <span style="color:#8a97a4">— 이 전표의 품목 '+lines.length+'종 · 되살릴 품목을 체크 — 전부면 [전체 선택] (목록의 수량은 전 품목 합)</span>'
        + ' <button type="button" class="pu-btn" style="height:auto;padding:1px 8px;font-size:11.5px;margin-left:8px" onclick="pdlItRestore(this)">↩ 체크한 품목 되살리기</button>';
  lines.forEach(function(x){
    h += '<div><label style="cursor:pointer"><input type="checkbox" class="pdl-ic" value="'+esc(x.prodCd||'')+'" onclick="pdlItSync(this)"> <b>'+esc(x.prodCd||'')+'</b> '+esc(x.prodNm||'')
       + ' — <b style="color:#0f6b5e">입고 '+fmt(Math.abs(n(x.qty)))+'</b>'+(n(x.qty) < 0 ? ' <span style="color:#a6241c">(반품)</span>' : '')
       + ' <span style="color:#8a97a4">· 지금 현재고 '+fmt(x.curQty)+'</span></label></div>';
  });
  return h + '</div>';
}
function pdlItBox(el){ var q = el; while (q && !(q.className && String(q.className).indexOf('pdl-items') >= 0)) q = q.parentNode; return q || null; }
function pdlItCks(box){ return (box && box.querySelectorAll) ? Array.prototype.slice.call(box.querySelectorAll('input.pdl-ic')) : []; }
function pdlItAll(cb){ pdlItCks(pdlItBox(cb)).forEach(function(c){ c.checked = !!cb.checked; }); }
function pdlItSync(cb){ var box = pdlItBox(cb), all = pdlItCks(box), ia = (box && box.querySelector) ? box.querySelector('input.pdl-ia') : null;
  if (ia) ia.checked = all.length > 0 && all.every(function(c){ return c.checked; }); }
function pdlItPick(box){ var all = pdlItCks(box); return { all:all.length, sel:all.filter(function(c){ return c.checked; }).map(function(c){ return String(c.value); }) }; }
function pdlItGo(seq, box){
  var pk = pdlItPick(box);
  if (!pk.sel.length) { swErr('되살릴 품목을 체크하세요.<br><span style="font-size:12.5px;color:#3d4d5c">체크가 하나도 없습니다 — 전표를 통째로 되살리려면 [전체 선택]을 체크합니다.</span>'); return; }
  pphRestore(seq, pk.sel.length === pk.all ? null : pk.sel);
}
function pdlItRestore(btn){ var box = pdlItBox(btn); if (box) pdlItGo(Number(box.getAttribute('data-seq')), box); }
/* ★지운 전표 되살리기 (2026-11-25 사용자 「지운 전표 되살리기도 넣어줘」).
     ①서버에 그 전표를 물어(purchaseRestoreInfo) 확인창을 만든다 — 일자·번호·거래처·합계·품목 수 +
        · 같은 날 그 번호가 그새 쓰였으면 「n 번으로 되살립니다」
        · 같은 거래처·같은 합계의 살아 있는 전표가 31일 안에 있으면 빨간 「중복이면 되살리지 마세요」(지운 까닭이 대개 중복 입력이다)
        · 지운 «뒤에» 재고조정을 한 품목이 있으면 노란 상자 「현재고 681 → 1,280」(그때 맞춘 재고가 그만큼 는다)
     ②[되살리기] → purchaseRestore(머리·줄·재고 원장) → 목록을 다시 읽는다. 매입단가 이력·마스터 매입가는 그대로다. */
var _pphResBusy = false;
function pphRestore(seq, cds){   /* cds = 되살릴 품목코드(없으면 전표의 품목 전부) */
  if (_pphResBusy || !seq) return;
  _pphResBusy = true;
  var unwrap = function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } } return j; };
  var fail = function(m){ _pphResBusy = false; swErr('되살리지 못했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(m||'')+'</span>'); };
  post('/mangr/purchaseRestoreInfo.do', { purchSeq:seq }, true).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); }).then(function(j){
    j = unwrap(j);
    if (!j || j.result !== 'OK' || !j.head) throw new Error((j && j.message) || '전표를 읽지 못했습니다.');
    var hd = j.head, lines = j.lines || [], dup = hd.dupYn === 'Y', allN = lines.length, part = !!(cds && cds.length);
    if (part) {   /* 고른 품목만 (2026-11-25) — 전부 골랐으면 종전처럼 전표 통째 */
      lines = lines.filter(function(x){ return cds.indexOf(String(x.prodCd||'')) >= 0; });
      if (!lines.length) throw new Error('고른 품목이 이 전표에 없습니다.');
      if (lines.length === allN) { part = false; cds = null; }
    }
    var m = '이 전표를 되살릴까요?<br><b>'+esc(fmtDt(hd.purchDt))+' / '+esc(hd.purchNo||'')+'</b> '+esc(hd.vendorNm||'')
          + (part
              ? '<br><span style="font-size:13px;color:#3d4d5c">품목 '+allN+'종 중 <b style="color:#0f6b5e">'+lines.length+'종만</b> 되살립니다 — 재고(수불원장)에 입고가 다시 들어갑니다.</span>'
                + '<div class="pu-part" style="margin-top:6px;text-align:left;font-size:12.5px;line-height:1.5;color:#37475a">'
                + lines.slice(0, 6).map(function(x){ return '<div>· <b>'+esc(x.prodCd||'')+'</b> '+esc(String(x.prodNm||'').slice(0,22))+' — 입고 '+fmt(Math.abs(n(x.qty)))+'</div>'; }).join('')
                + (lines.length > 6 ? '<div>· 외 '+(lines.length-6)+'종</div>' : '')
                + '<div style="margin-top:4px;color:#8a5a00">전표 합계는 이 품목만으로 다시 계산됩니다. 나머지 '+(allN-lines.length)+'종은 지운 채로 남고, 이 창에서 따로 되살릴 수 없습니다(필요하면 전표를 열어 직접 넣습니다).</div></div>'
              : '<br><span style="font-size:13px;color:#3d4d5c">합계 '+fmt(hd.totAmt)+'원 · 품목 '+lines.length+'종 — 재고(수불원장)에 입고가 다시 들어갑니다.</span>');
    if (dup) m += '<div style="margin-top:7px;font-size:12.5px;color:#274b8f">같은 날 '+esc(hd.purchNo||'')+' 번이 그새 다른 전표에 쓰여, <b>'+esc(hd.nextNo||'')+'</b> 번으로 되살립니다.</div>';
    if (hd.twinNo) { var tw = String(hd.twinNo).split('-');
      m += '<div class="pu-twin" style="margin-top:9px;padding:8px 10px;border:1px solid #e6a9a3;background:#fdecea;border-radius:8px;text-align:left;font-size:12.5px;line-height:1.5;color:#8a2a22">'
         + '<b>⚠ 같은 거래처 · 같은 금액의 전표가 이미 있습니다</b><br>'+esc(fmtDt(tw[0]))+' / '+esc(tw[1]||'')+' — 같은 매입을 두 번 넣었던 것이면 <b>되살리지 마세요</b>(재고·매입액이 두 번 잡힙니다).</div>'; }
    var adj = lines.filter(function(x){ return x.lastAdjDt && Math.abs(n(x.qty)) > 0.0001; });
    adj.forEach(function(x){ x.delta = n(x.qty); });
    m += puAdjWarnHtml(adj, 'res');
    return swConfirm(m, null, '되살리기').then(function(ok){
      if (!ok) { _pphResBusy = false; return; }
      return post('/mangr/purchaseRestore.do', { purchSeq:seq, prodCds:(part ? cds : null) }, true).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); }).then(function(k){
        k = unwrap(k);
        if (!k || k.result !== 'OK') throw new Error((k && k.message) || '서버가 답하지 않았습니다.');
        _pphResBusy = false;
        swOk('되살렸습니다 — '+esc(fmtDt(k.purchDt))+' / '+esc(k.purchNo)+(k.oldNo && k.oldNo !== k.purchNo ? ' (번호 '+esc(k.oldNo)+' → '+esc(k.purchNo)+')' : ''));
        if (_pph.mode) pphLoad(); else puLoad();
        if (document.getElementById('puDelPop').classList.contains('on')) pdlLoad();   /* 삭제 전표 창에서 되살렸으면 그 목록도 다시 */
      });
    });
  }).catch(function(e){ fail(e && e.message); });
}
function pphOpen(seq, tr){
  post('/mangr/purchaseDetail.do','purchSeq='+seq).then(function(r){return r.json();}).then(function(j){ var d=j&&j.data; if(!d) return; puApply(d);
    Array.prototype.forEach.call(document.querySelectorAll('#puListBody tr'), function(x){ x.classList.toggle('on', x===tr); }); });
}
function puPick(i){
  var o = _list[i]; if(!o) return;
  if(window.ppvLoad) window.ppvLoad();
  post('/mangr/purchaseDetail.do','purchSeq='+o.purchSeq).then(function(r){return r.json();}).then(function(j){
    var d = j&&j.data; if(!d) return;
    puApply(d);
    Array.prototype.forEach.call(document.querySelectorAll('#puListBody tr.on'), function(tr){ tr.classList.remove('on'); });
    Array.prototype.forEach.call(document.querySelectorAll('#puListBody tr:not(.itl)'), function(tr,k){ tr.classList.toggle('on', k===i); });   /* 품목 줄(tr.itl)은 세지 않는다 (2026-12-11) */
  });
}
/* 서버에서 읽은 전표 1건을 상단 입력 영역에 그대로 얹는다 (선택·새로고침 공용) */
function puApply(d){
  _cur = d; _poDuePend={}; _puDlvKey='?';   /* 입고처를 다시 읽게 (puDlvSync) */
  d._fixQ = puFixSum(d.items); d._fixDt = d.purchDt;   /* 불러온 순간의 품목별 수량·날짜 — 수정 저장 때 «달라진 품목»만 안내하려고 (2026-11-25 puFixGuard) */
  _curNet = n(d.totAmt) - n(d.payAmt) - n(d.dcAmt);   // 이 전표가 현잔고에 이미 반영해 둔 금액
  document.getElementById('puDt').value = fmtDt(d.purchDt);
  document.getElementById('puNo').value = d.purchNo;
  var v = document.getElementById('puVenNm'); v.value = d.vendorNm||''; v.dataset.cd = d.vendorCd||'';
  var m = document.getElementById('puMgrNm'); m.value = d.mgrNm||''; m.dataset.cd = d.mgrCd||'';
  /* 저장된 전표를 열 때도 그 거래처의 부가세 설정을 적용한다 —
     안 하면 직전에 보던 거래처의 설정이 남아 금액이 달리 보인다. */
  puVenVat(_vendors.filter(function(x){ return String(x.vendorCd)===String(d.vendorCd||''); })[0]);
  puWhSet(d.whCd, d.whNm, d.dlvTo);
  document.getElementById('puRemark').value = d.remark||'';
  document.getElementById('puPayGb').value = d.payGb||'외상';
  document.getElementById('puPayAmt').value = n(d.payAmt);
  document.getElementById('puDcAmt').value = n(d.dcAmt);
  _rows = (d.items||[]).map(function(x){ x.taxGb='과세';
    x._dcAuto = false;   /* 저장된 전표의 DC 는 그 전표의 사실 — 거래처 DC율로 다시 계산하지 않는다 (2026-09-11) */
    /* 옛 전표 보정 (2026-09-05) : 음수 수량으로 저장된 줄은 「반품 + 양수」로 바꿔 보여 준다.
       그대로 [저장]하면 머리 합계·재고원장이 바른 부호로 다시 만들어진다(2026-07-29/0005 가 이 경우). */
    if (n(x.qty) < 0 || n(x.boxQty) < 0 || n(x.eaQty) < 0) {
      if (!isRtn(x.trxGb)) x.trxGb = '반품';
      ['boxQty','eaQty','qty','amt','supplyAmt','vatAmt','totAmt'].forEach(function(k){ x[k] = Math.abs(n(x[k])); });
    }
    return x; });
  _rows.push(emptyRow());
  puStateSet('edit', fmtDt(d.purchDt)+' / '+d.purchNo);
  /* ↪ 반품 원위치 — 이 전표에 반품(불량반품) 줄이 있을 때만 보인다 (2026-10-16) */
  var ub=document.getElementById('puUndoBtn'); if(ub) ub.style.display = _rows.some(function(o){ return o.prodCd && isRtn(o.trxGb); }) ? '' : 'none';
  puRender(); puVenBal(d.vendorCd);
}
/* ── 복사저장 ─────────────────────────────────────────
     지난 전표의 명세를 그대로 두고 '매입일자'와 '거래처'만 바꿔 새 전표로 만든다.
     같은 물건을 다른 거래처에서도 사거나, 같은 거래처에 반복 매입할 때 쓴다.
     팝업에서 일자·거래처를 고르면 그 조건으로 상단에 복사본이 올라온다(저장은 아직 안 함). */
var _cpSrc = -1;
function puCopy(i){
  _cpSrc = i;
  var o = _list[i];
  document.getElementById('cpDt').value = o ? fmtDt(o.purchDt) : today();
  document.getElementById('cpQ').value = '';
  puCopyRender();
  document.getElementById('puCopyPop').classList.add('on');
}
function puCopyClose(){ document.getElementById('puCopyPop').classList.remove('on'); }
function puCopyRender(){
  var q = (document.getElementById('cpQ').value||'').toLowerCase();
  var l = _vendors.filter(function(o){
    if(!puVenFit(o)) return false;
    if(!q) return true;
    return [o.vendorCd,o.vendorNm,o.alias,o.ceoNm,o.mgrNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
  }).slice(0,200);
  document.getElementById('cpBody').innerHTML = l.length ? l.map(function(o){
    return '<tr class="pick" onclick="puCopyPick(\''+esc(o.vendorCd)+'\')"><td>'+esc(o.vendorCd)+'</td>'
         + '<td class="txt" style="text-align:left">'+esc(o.vendorNm)+'</td><td>'+esc(o.alias)+'</td>'
         + '<td>'+esc(o.ceoNm)+'</td><td>'+esc(o.mgrNm)+'</td></tr>';
  }).join('') : '<tr><td colspan="7" class="pu-msg">검색 결과가 없습니다.</td></tr>';
}
function puCopyPick(cd){
  var src = _list[_cpSrc]; if(!src) { puCopyClose(); return; }
  var ven = _vendors.filter(function(x){ return String(x.vendorCd)===String(cd); })[0];
  var dt  = document.getElementById('cpDt').value || today();
  puCopyClose();
  post('/mangr/purchaseDetail.do','purchSeq='+src.purchSeq).then(function(r){return r.json();}).then(function(j){
    var d = j&&j.data; if(!d) return;
    puApply(d);                       // 명세를 그대로 올린 뒤
    _cur = null; _curNet = 0;         // 새 전표로 돌린다 — 현잔고에 반영된 게 없다
    puDpOff();
    document.getElementById('puDt').value = dt;
    if (ven) {
      var v = document.getElementById('puVenNm'); v.value = ven.vendorNm||''; v.dataset.cd = ven.vendorCd||'';
      puVenBal(ven.vendorCd);         // 바뀐 거래처의 현잔고·원장으로 갱신
    }
    puStateSet('new', '복사본 · ' + dt + ' / ' + (ven?ven.vendorNm:'') + ' · 내용 확인 후 [저장]');
    puNextNo();
    Array.prototype.forEach.call(document.querySelectorAll('#puListBody tr'), function(tr){ tr.classList.remove('on'); });
  }).catch(function(e){ swErr('복사에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
}

/* ── 거래처 / 상품 / 단가이력 팝업 ───────────────────── */
/* ── 거래처 거래유형 필터 (2026-08-03 요청) ─────────────────────────
     이 화면은 '매입' 화면이라 매입 거래처만 보여 주는 게 맞다(거래처가 400여 종이라
     반대편 거래처가 섞이면 고르기 어렵다). 다만 —
     · '매입&매출' 은 양쪽 다 보인다.
     · **거래유형이 안 적힌 예전 거래처는 그대로 보여 준다** — 안 그러면 분류를 안 해 둔
       거래처가 화면에서 통째로 사라져 "거래처가 없어졌다" 가 된다.
     · [전체] 로 끄면 모두 보인다(오분류를 찾을 때 필요). */
  var _venAll = false;
  function puVenFit(o){
    if (_venAll) return true;
    var g = String((o && o.vendorGb) || '');
    return !g || g.indexOf('매입') >= 0;
  }
  function puVenAll(on){
    _venAll = !!on;
    var b = document.getElementById('puVenAllBtn');
    if (b) { b.textContent = _venAll ? '전체 ✔' : '전체'; b.classList.toggle('teal', _venAll); }
    puVenRender();
  }
  /* 없는 거래처를 이 자리에서 등록 — 저장되면 목록에 넣고 곧바로 고른 상태로 만든다 */
  function puVenNew(){
    var box = document.getElementById('puVenNm');
    var typed = (box && box.value || '').trim();
    /* 팝업 검색칸에 친 글자가 있으면 그걸 우선 쓴다(대개 거기서 못 찾아 누른다) */
    var q = document.getElementById('puVenQ');
    if (q && document.getElementById('puVenPop').classList.contains('on') && (q.value||'').trim()) typed = q.value.trim();
    _vendorQuickOpen({
      gb: '매입', ctx: CTX, name: typed,
      list: function(){ return _vendors; },
      onDone: function(o){
        _vendors.push(o);
        puVenClose();
        if (box) { box.value = o.vendorNm; box.dataset.cd = o.vendorCd; }
        puVenPick(o.vendorCd);
        swOk('거래처를 등록했습니다 — '+o.vendorNm+' ('+o.vendorCd+')');
      }
    });
  }
  function puVenOpen(){ document.getElementById('puVenPop').classList.add('on'); document.getElementById('puVenQ').value=''; puVenRender(); }
function puVenClose(){ document.getElementById('puVenPop').classList.remove('on'); }
function puVenRender(){
  var q = (document.getElementById('puVenQ').value||'').toLowerCase();
  var l = _vendors.filter(function(o){
    if(!puVenFit(o)) return false;
    if(!q) return true;
    return [o.vendorCd,o.vendorNm,o.alias,o.ceoNm,o.mgrNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
  });
  /* 총매입금액 많은 순 — 같거나 없으면 이름순(2026-08-04 요청) */
  l.sort(function(a,b){
    var d = ((_venSum[b.vendorCd]||{}).p||0) - ((_venSum[a.vendorCd]||{}).p||0);
    return d || String(a.vendorNm||'').localeCompare(String(b.vendorNm||''), 'ko');
  });
  l = l.slice(0,200);
  /* 같은 이름이 둘 이상이면 ⚠ (2026-10-19 — 제이투팩(주)가 매출·매입 두 코드로 있어 엉뚱한 쪽을 골랐었다) */
  var _venDupCnt={}; _vendors.forEach(function(o){ var k=String(o.vendorNm||'').trim(); _venDupCnt[k]=(_venDupCnt[k]||0)+1; });
  document.getElementById('puVenBody').innerHTML = l.length ? l.map(function(o){
    var gb = String(o.vendorGb||''), vt = String(o.vatGb||'') || VAT_DEF;
    var sum = _venSum[o.vendorCd] || {};
    return '<tr class="pick" onclick="puVenPick(\''+esc(o.vendorCd)+'\')"><td>'+esc(o.vendorCd)+'</td><td class="txt" style="text-align:left">'+esc(o.vendorNm)+((_venDupCnt[String(o.vendorNm||'').trim()]||0)>1?' <span style="font-size:11px; font-weight:800; color:#9a4b00; background:#fff1e0; border:1px solid #f0c9a4; border-radius:6px; padding:0 5px" title="같은 이름의 거래처가 '+_venDupCnt[String(o.vendorNm||'').trim()]+'개 있습니다 — 코드·거래유형을 보고 고르세요">⚠ 같은 이름 '+_venDupCnt[String(o.vendorNm||'').trim()]+'개</span>':'')+'</td>'
         /* 거래유형·부가세도 같이 보여 준다 (2026-08-03 요청) — 고르기 전에 성격을 알 수 있게.
            부가세가 비어 있는 예전 거래처는 '별도*' 로 — 계산도 별도로 하고 있음을 별표로 알린다. */
         + '<td>'+(gb ? '<span class="vp-gb'+(gb.indexOf('&')>=0?' both':'')+'">'+esc(gb)+'</span>'
                      : '<span class="vp-gb none">미지정</span>')+'</td>'
         + '<td><span class="vat-tag'+(vt==='면세'?' free':(vt==='포함'?' inc':''))+'">'+esc(vt)+(o.vatGb?'':'*')+'</span></td>'
         /* 총매입·총판매 — 0 이면 빈칸(숫자 소음을 줄인다). 이 목록의 정렬 기준이 총매입이다.
            ★총판매에는 <정산서 매출과 판매전표가 모두> 들어간다 — hover 로 내역을 보여 준다(2026-08-04). */
         + '<td class="num">'+(sum.p ? fmt(sum.p) : '')+'</td>'
         + '<td class="num"'+(sum.s ? ' title="정산서 '+fmt(sum.st)+' + 판매전표 '+fmt(sum.tx)+' = '+fmt(sum.s)+'"' : '')+'>'
         +   (sum.s ? fmt(sum.s) : '')+'</td>'
         + '<td>'+esc(o.alias)+'</td><td>'+esc(o.ceoNm)+'</td><td>'+esc(o.mgrNm)+'</td></tr>';
  }).join('') : '<tr><td colspan="9" class="pu-msg">검색 결과가 없습니다.</td></tr>';
}
function puVenPick(cd){
  var o = _vendors.filter(function(x){ return String(x.vendorCd)===String(cd); })[0]; if(!o) return;
  var v = document.getElementById('puVenNm'); v.value = o.vendorNm||''; v.dataset.cd = o.vendorCd||'';
  puVenVat(o);
  puVenClose(); puVenBal(o.vendorCd);
}
/* 현잔고 = 그 거래처 전표의 미지급 누계 */
function puVenBal(cd){
  if(!cd){ document.getElementById('puBalNow').textContent='0'; puCalc(); puLedger(''); return; }
  post('/mangr/purchaseList.do','vendorCd='+encodeURIComponent(cd)).then(function(r){return r.json();}).then(function(j){
    var l=(j&&j.data)||[], bal=0;
    l.forEach(function(o){ bal += n(o.totAmt) - n(o.payAmt) - n(o.dcAmt); });
    document.getElementById('puBalNow').textContent = fmt(bal); puCalc();
  }).catch(function(){});
  puLedger(cd);
}

/* ── 거래처 원장(분개장) ──────────────────────────────
     서버는 일자별 매입·DC·지급·할인만 준다. 잔고 누계와 [월 계]·[합 계] 는 여기서 만든다
     (원본 화면과 같은 형태 — 월이 바뀌는 자리에 월계 줄을 끼워 넣는다). */
/* ★ 원장을 그린 거래처를 따로 들고 있는다 (2026-07-31).
     저장 후 puNew() 는 상단 거래처를 비우지만 원장은 그대로 남는다. 그 상태에서
     원장 일자를 눌렀을 때 상단 거래처(빈 값)를 보면 아무 일도 안 일어난 것처럼 죽는다. */
var _lgCd = '', _lgSeq = 0;
function puLedger(cd){
  _lgCd = cd || '';
  var tb = document.getElementById('lgBody'), wrap = document.getElementById('lgWrap');
  var seq = ++_lgSeq;                     /* 행을 연달아 눌러도 <마지막 요청>만 화면에 남는다 */
  document.getElementById('lgVen').textContent = cd ? (document.getElementById('puVenNm').value||cd) : '—';
  if(!cd){ tb.innerHTML='<tr><td colspan="6" class="pu-msg">거래처를 선택하세요.</td></tr>'; document.getElementById('lgFoot').innerHTML=''; return; }
  /* ★깜박임 방지(2026-08-04 — 판매등록과 동일) — 표를 지우지 않고 살짝 흐리게만 두었다가
       새 자료가 오면 통째로 갈아끼운다. '불러오는 중…' 으로 비우면 행을 누를 때마다 번쩍인다. */
  wrap.style.transition = 'opacity .15s'; wrap.style.opacity = '.55';
  post('/mangr/purchaseLedger.do','vendorCd='+encodeURIComponent(cd)).then(function(r){return r.json();}).then(function(j){
    if (seq !== _lgSeq) return;           /* 더 새 요청이 이미 나갔다 — 이 응답은 버린다 */
    wrap.style.opacity = '';
    var l = (j&&j.data)||[];
    if(!l.length){ tb.innerHTML='<tr><td colspan="6" class="pu-msg">거래 내역이 없습니다.</td></tr>'; document.getElementById('lgFoot').innerHTML=''; return; }
    var h='', bal=0, mm=null, m={p:0,d:0,y:0,c:0}, t={p:0,d:0,y:0,c:0};
    function monthRow(){
      if(mm===null) return '';
      return '<tr style="background:#e8f6ec"><td>[월 계]</td><td class="num">'+fmt(m.p)+'</td><td class="num">'+fmt(m.d)
           + '</td><td class="num">'+fmt(m.y)+'</td><td class="num">'+fmt(m.c)+'</td><td></td></tr>';
    }
    l.forEach(function(o){
      var dt = String(o.dt||''), ym = dt.slice(0,6);
      var p=n(o.purchAmt), d=n(o.dcAmt), y=n(o.payAmt), c=n(o.discAmt);
      if(mm!==null && ym!==mm){ h+=monthRow(); m={p:0,d:0,y:0,c:0}; }
      mm = ym;
      bal += p - d - y - c;
      m.p+=p; m.d+=d; m.y+=y; m.c+=c;
      t.p+=p; t.d+=d; t.y+=y; t.c+=c;
      /* 일자 줄 클릭 → 그 날 매입품목 팝업(2026-07-31). [월 계]·[합 계] 줄은 클릭 대상이 아니다 */
      h += '<tr onclick="puDayOpen(\''+dt+'\')" title="클릭 → 이 날 매입품목 보기">'
         + '<td>'+esc(fmtDt(dt))+'</td><td class="num">'+fmt(p)+'</td><td class="num">'+fmt(d)
         + '</td><td class="num">'+fmt(y)+'</td><td class="num">'+fmt(c)+'</td><td class="num"><b>'+fmt(bal)+'</b></td></tr>';
    });
    h += monthRow();
    tb.innerHTML = h;
    /* 합계는 스크롤 영역 밖에 — 아무리 내려도 항상 보인다 */
    document.getElementById('lgFoot').innerHTML =
      '<tr><td>합 계</td><td>'+fmt(t.p)+'</td><td>'+fmt(t.d)+'</td><td>'+fmt(t.y)+'</td><td>'+fmt(t.c)+'</td><td>'+fmt(bal)+'</td></tr>';
  }).catch(function(e){
    if (seq !== _lgSeq) return;
    wrap.style.opacity = '';
    tb.innerHTML='<tr><td colspan="6" class="pu-msg" style="color:#c0392b">원장 조회 오류</td></tr>';
  });
}

function puProdOpen(i){
  if(window.ppvLoad) window.ppvLoad();   /* 상품 사진 정보 — 창을 열 때마다 다시 */
  _prodTargetRow=i; document.getElementById('puProdPop').classList.add('on');
  var q=document.getElementById('puProdQ'); q.value='';
  _ppPick = [];                          // 다중선택은 열 때마다 새로 시작
  puProdRender();
  puLoadMasters();                       // ★열 때마다 새로 읽는다(2026-09-13 · 판매등록과 같게) — 도착하면 puProdRefreshed 가 다시 그린다
  /* 열리면 바로 검색칸에 커서 — 마우스로 칸을 다시 누를 필요 없이 즉시 친다(2026-08-05 요청) */
  setTimeout(function(){ q.focus(); }, 0);
}
function puProdClose(){ document.getElementById('puProdPop').classList.remove('on'); }
/* 새로 읽은 목록이 도착했을 때 — 팝업이 열려 있으면 그 자리에서 다시 그린다(닫혀 있으면 아무 일 없음) */
function puProdRefreshed(){
  var p=document.getElementById('puProdPop');
  if(p && p.classList.contains('on')) puProdRender();
}
function puProdRender(){
  var q = (document.getElementById('puProdQ').value||'').toLowerCase();
  /* 코드로 검색하면 장부 넘겨 보듯 — 걸린 상품(코드순)을 앞에 두고, 그 뒤에 **찾은 코드 다음
     코드의 상품들을 이어서** 보여 준다(2026-08-05 요청 — 걸린 것만 나오면 이웃 상품을 못 고른다).
     걸린 상품은 코드를 굵은 초록으로 표시해 이어붙은 이웃과 구분한다. 이름·규격 매치는 맨 뒤. */
  /* ★검색은 서브코드까지 훑는다 (2026-08-17 · 판매등록과 같은 규칙) — 거래처가 부르는 코드·품명으로
     쳐도 **우리 상품이 나와야** 한다. 그 코드로 걸린 상품코드 집합을 먼저 만든다. */
  var byExt={};
  if(q) _extItems.forEach(function(e){
    if(!e.prodCd) return;
    if([e.extItemCd,e.extItemNm,e.extSpec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; }))
      byExt[String(e.prodCd)]=1;
  });
  var l, hit = {};
  if(!q){ l = _prods.slice(0,200); }
  else{
    var byCd=[], byNm=[];
    _prods.forEach(function(o){
      if(String(o.prodCd||'').toLowerCase().indexOf(q)>=0 || byExt[String(o.prodCd)]) byCd.push(o);
      else if([o.prodNm,o.spec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; })) byNm.push(o);
    });
    var byCode = function(a,b){ return String(a.prodCd||'').localeCompare(String(b.prodCd||'')); };
    byCd.sort(byCode);
    if(byCd.length){
      byCd.forEach(function(o){ hit[String(o.prodCd)]=1; });
      var first = String(byCd[0].prodCd||'');
      var after = _prods.filter(function(o){ return !hit[String(o.prodCd)] && String(o.prodCd||'') > first; }).sort(byCode);
      l = byCd.concat(after).concat(byNm).slice(0,200);
    }else l = byNm.slice(0,200);
  }
  document.getElementById('puProdBody').innerHTML = l.length ? l.map(function(o){
    var cd = hit[String(o.prodCd)] ? '<b style="color:#137a6c">'+esc(o.prodCd)+'</b>' : esc(o.prodCd);
    /* 상품 사진 (2026-12-24 「상품 선택 창에도 사진 있으면」) — 이 줄 자신의 코드에 넣은 사진을 코드 앞에. 주·서브 두 줄짜리 칸은 «서브» 줄에 붙인다(사진은 그 코드의 것).
       누르면 크게 보기만 열리고 줄은 담기지 않는다(prod-photo-view.js 가 먼저 잡는다). 사진 정보가 늦게 오면 data-ppc 자리에 끼워 넣는다 */
    var ppA=' data-ppc="'+esc(o.prodCd)+'"', ppI=(window.ppvThumb?window.ppvThumb(o.prodCd):''), tdA=ppA+' style="white-space:nowrap"', tdI=ppI;
    /* ★이 상품코드 자체가 서브코드인 경우 — 상품마스터에 서브코드로도 한 줄이 등록돼 있다(실측 124건).
       고르기 **전에** 알아채게 표시한다. 골라도 마스터로 바뀌므로 막지는 않는다.
       ★★「서브」라고만 하면 **어느 마스터인지 모른다**(2026-08-17 지적) ⇒ 마스터 코드·품명을 같이 적는다. */
    var sb = _subMap[String(o.prodCd)];
    var mstNm = '';
    if (sb) {
      /* ★마스터코드를 **직접 누를 수 있게** 한다 (2026-08-17 요청 "주코드도 선택 가능하게").
         줄 전체를 눌러도 마스터로 담기지만, 마스터코드 글자를 바로 누르는 길도 둔다. */
      /* ★위치 변경 (2026-10-02 사용자 「매입등록 상품조회 주코드·서브코드 위치 변경」) — 상품코드 등록·재고 일괄조정과 같은 차례 :
           위 = [주] 주코드(누르면 주코드로 담는다) · 아래 = [서브] 이 줄 자신의 코드. 종전엔 제 코드가 위, 「서브 → 주코드」가 아래였다.
           상품명도 같은 차례(위 = 마스터 이름 · 아래 = 이 줄 이름)로 맞췄다. 줄을 누르면 종전대로 주코드로 담긴다. */
      var ownCd = cd;
      cd = '<div><span style="display:inline-block;padding:0 5px;border-radius:8px;'
          + 'background:#e3f2ee;color:#0f6b5e;font-size:11px;font-weight:700">주</span>'
          + ' <a href="javascript:;" style="font-size:11.5px;color:#1f7a4d;font-weight:700;text-decoration:underline"'
          + ' onclick="event.stopPropagation();puProdPick(\'' + esc(sb.prodCd) + '\');"'
          + ' title="마스터코드로 담습니다">' + esc(sb.prodCd) + '</a></div>'
          + '<div style="margin-top:2px"'+ppA+'>'+ppI+'<span style="display:inline-block;padding:0 5px;border-radius:8px;'
          + 'background:#fdecea;color:#c0392b;font-size:11px;font-weight:700">서브</span> ' + ownCd + '</div>';
      tdA=''; tdI='';   /* 사진은 위 «서브» 줄에 붙였다 */
      /* 마스터 품명은 상품마스터에서 다시 찾는다 — 조인으로 온 이름이 비어 있는 통보도 있다. */
      var mp = null;
      for (var mi=0; mi<_prods.length; mi++){ if (String(_prods[mi].prodCd)===String(sb.prodCd)) { mp=_prods[mi]; break; } }
      var nm = (mp && mp.prodNm) || sb.prodNm || '';
      if (nm) mstNm = '<div style="font-size:11.5px;color:#8a97a3;margin-bottom:2px">마스터 : ' + esc(nm) + '</div>';
    }
    /* ✔칸 — 체크하면 순번(1,2,3…)이 찍히고 그 순서대로 담긴다. 체크박스 클릭이 줄 클릭(한 건 담기)으로
       번지지 않게 td 에서 끊는다. 체크박스 자체 클릭도 td 로 흘러 한 번만 토글된다(pointer-events 없음). */
    var k = _ppPick.indexOf(String(o.prodCd));
    /* ★거래중지된 코드 — 「중지」와 중지일을 적고 **고를 수 없게** 한다 (2026-08-17 지시).
       숨기지 않는 이유 : 안 보이면 「있는 코드인데 검색이 안 된다」가 된다. 보여 주고 이유를 말한다. */
    if(o.stopYn==='Y'){
      var sd=String(o.stopFrDt||'');
      if(sd.length===8) sd=sd.slice(0,4)+'-'+sd.slice(4,6)+'-'+sd.slice(6,8);
      /* ★한 줄로 (2026-08-17 지시) — 코드 칸이 좁아 배지·날짜를 아래로 내리면 세 줄이 된다.
         ⇒ 코드 칸엔 **배지만**(줄바꿈 금지), 날짜는 **상품명 뒤에** 붙인다. */
      return '<tr style="background:#f5f6f7;color:#9aa7b3" title="거래중지된 코드입니다 — 쓸 수 없습니다">'
           + '<td></td>'
           + '<td style="white-space:nowrap"'+ppA+'>'+ppI+esc(o.prodCd)
           +   ' <span style="display:inline-block;padding:0 5px;border-radius:8px;background:#eceff1;'
           +   'color:#546e7a;font-size:11px;font-weight:700">중지</span></td>'
           + '<td class="txt" style="text-align:left">'+esc(o.prodNm)
           +   (sd?' <span style="font-size:11.5px">('+esc(sd)+' 부터 중지)</span>':'')+'</td>'
           + '<td>'+esc(o.spec)+'</td><td class="num">'+n(o.packQty)+'</td><td class="num">'+fmt(o.inPrice)+'</td></tr>';
    }
    /* ★이 줄 자체가 서브코드면 **줄을 눌러도 마스터로 담고 메시지를 띄운다** (2026-08-17 요청).
       종전에는 🔖 줄에서만 안내가 떠서, 상품마스터에 서브코드로 등록된 줄을 그냥 고르면 조용히 들어갔다. */
    var pickCd = sb ? sb.prodCd : o.prodCd;
    var pickArg = sb ? ("'"+esc(sb.prodCd)+"','"+esc(o.prodCd)+"'") : ("'"+esc(o.prodCd)+"'");
    var h = '<tr class="pick" onclick="puProdPick('+pickArg+')">'
         + '<td style="cursor:pointer" onclick="event.stopPropagation();puProdToggle(\''+esc(o.prodCd)+'\')">'
         +   (k>=0 ? '<b style="color:#137a6c">'+(k+1)+'</b>' : '<input type="checkbox" style="pointer-events:none">')
         + '</td>'
         + '<td'+tdA+'>'+tdI+cd+'</td><td class="txt" style="text-align:left">'+mstNm+esc(o.prodNm)+'</td>'   /* 마스터(주) 이름이 위 · 이 줄 이름이 아래 — 코드 칸과 같은 차례 */
         + '<td>'+esc(o.spec)+'</td><td class="num">'+n(o.packQty)+'</td><td class="num">'+fmt(o.inPrice)+'</td></tr>';
    /* 🔖 서브코드 줄 — 판매등록과 **같은 모양**(코드는 코드 칸, 품명은 품명 칸)으로 붙인다.
       ★다만 누르면 ***마스터코드로*** 담긴다 — 매입을 서브코드로 잡으면 재고가 갈라지기 때문이다.
         (판매는 그 거래처 코드로 담는 것이 정상이라 거기서는 다르게 동작한다.) */
    h += puExtListFor(o.prodCd).map(function(e){
      return '<tr class="pick" style="background:#fbfdff" onclick="puProdPick(\''+esc(o.prodCd)+'\',\''+esc(e.extItemCd)+'\')"'
        + ' title="서브코드입니다 — 누르면 마스터 '+esc(o.prodCd)+' 로 담깁니다'
        +   (e.vendorNm?(' · '+esc(e.vendorNm)):'')+'">'
        + '<td></td>'
        + '<td style="color:#c0392b">🔖 '+esc(e.extItemCd)+'</td>'
        + '<td class="txt" style="text-align:left;color:#5b6b7a">'+esc(e.extItemNm||'')
        +   (e.vendorNm?(' <span style="color:#8a97a3">('+esc(e.vendorNm)+')</span>'):'')+'</td>'
        + '<td>'+esc(e.extSpec||'')+'</td><td class="num"></td>'
        + '<td class="num">'+(e.extPrice!=null?fmt(e.extPrice):'')+'</td></tr>';
    }).join('');
    return h;
  }).join('') : '<tr><td colspan="6" class="pu-msg">검색 결과가 없습니다.</td></tr>';
  puPickInfo();
}
/* ── 상품 다중선택 담기 (2026-08-06 요청) ─────────────────
     ✔를 체크한 순서대로 명세에 한꺼번에 담는다(매입분 팝업과 같은 방식).
     담긴 줄의 BOX수량은 기본 1 — 수량이 다른 줄만 고치면 된다.
     줄 클릭(한 건 즉시 담기)은 종전 그대로다. 검색어를 바꿔도 체크는 유지된다(팝업을 열 때 초기화). */
var _ppPick = [];
function puProdToggle(cd){
  cd = String(cd);
  var k = _ppPick.indexOf(cd);
  if (k >= 0) _ppPick.splice(k,1); else _ppPick.push(cd);   // 뺀 자리는 뒤 번호가 당겨진다
  puProdRender();
}
function puPickInfo(){
  var el = document.getElementById('puPickInfo');
  if (el) el.textContent = _ppPick.length ? ('선택 '+_ppPick.length+'건 — 체크한 순서대로 담깁니다 (BOX수량 1)') : '';
}
function puProdMultiApply(){
  if (!_ppPick.length) { swErr('담을 상품을 체크하세요.<br><span style="font-size:12.5px;color:#3d4d5c">한 건만 담을 때는 줄을 바로 클릭하면 됩니다.</span>'); return; }
  var ven = document.getElementById('puVenNm').dataset.cd || '';
  var rows = _rows.filter(function(o){ return o.prodCd; });
  var added = [], dup = [], swapped = [];
  _ppPick.forEach(function(cd){
    /* ★체크로 담을 때도 서브코드는 **마스터로 바꿔** 담는다 (2026-08-17).
       한 건 담기만 막아 두면 ✔다중담기로 서브코드가 그대로 들어간다. */
    var sb = _subMap[String(cd)];
    if (sb && sb.prodCd) { swapped.push(cd + ' → ' + sb.prodCd); cd = String(sb.prodCd); }
    var p = _prods.filter(function(x){ return String(x.prodCd)===String(cd); })[0]; if(!p) return;
    if (rows.some(function(o){ return String(o.prodCd)===String(cd); })) { dup.push(cd); return; }
    var o = emptyRow();
    o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=p.prodNm; o.spec=p.spec||'';
    o.packQty=n(p.packQty)||1; o.taxGb=p.taxGb||'과세';
    o.unitPrice=n(p.inPrice);
    o.boxQty=1; puKeepLast(o, null);              // BOX수량 기본 1 (2026-08-06 요청) · 비교 기준은 우선 상품 매입가 — 지난 매입이 오면 그걸로 바뀐다
    puCalcRow(o);
    rows.push(o); added.push(o);
  });
  rows.push(emptyRow());
  _rows = rows; _pShown = _rows.length;
  puRender(); puProdClose();
  /* 그 거래처의 최근 매입단가가 있으면 그 값으로 덮는다 — 한 건 담기(puProdPick)와 같은 규칙.
     ★이전 비고도 따라온다(2026-09-13 「이전 비고란 안 따라옴」) — 줄 비고가 비어 있을 때만 채운다. */
  added.forEach(function(o){
    post('/mangr/purchaseLastPrice.do','prodCd='+encodeURIComponent(o.prodCd)+'&remark='+encodeURIComponent(ven))
      .then(function(r){return r.json();}).then(function(j){
        if(!j) return;
        var ch=false;
        puKeepLast(o, j); if(j.data){ o.unitPrice=n(j.data); ch=true; }   // 이전단가 ▲▼ 비교값 — 지난 매입이 없으면 상품 매입가 (2026-09-13)
        if(j.remark && !o.remark){ o.remark=j.remark; ch=true; }
        if(ch){ puCalcRow(o); puRender(); }
      })
      .catch(function(){});
  });
  /* 서브코드를 바꿔 담았으면 **반드시 알려 준다** — 말없이 바꾸면 잘못 담은 줄 안다(2026-08-17) */
  if (swapped.length || dup.length) {
    var m = added.length+'건을 담았습니다.';
    if (swapped.length) m += '<br><span style="font-size:12.5px;color:#c0392b">서브코드 '+swapped.length
        + '건은 마스터코드로 바꿔 담았습니다 — '+esc(swapped.join(', '))+'</span>';
    if (dup.length) m += '<br><span style="font-size:12.5px;color:#3d4d5c">이미 명세에 있는 '+dup.length
        + '건은 건너뛰었습니다 — '+esc(dup.join(', '))+'</span>';
    swAlert(m);
  }
}
/* 그 상품에 붙어 있는 서브코드 전부 — 지금 고른 거래처 것을 앞에, 거래처를 안 가린 것을 뒤에
   (판매등록 saExtListFor 와 같은 규칙 · 2026-08-17) */
function puExtListFor(prodCd){
  if(!prodCd || !_extItems.length) return [];
  var ven=document.getElementById('puVenNm').dataset.cd||'';
  var l=_extItems.filter(function(o){ return String(o.prodCd||'')===String(prodCd); });
  l.sort(function(a,b){
    var av=(ven&&a.vendorCd===ven)?0:(a.vendorCd?2:1), bv=(ven&&b.vendorCd===ven)?0:(b.vendorCd?2:1);
    return av-bv;
  });
  return l;
}
/**
 * 상품 한 건 담기.
 * @param cd     담을 **마스터** 상품코드
 * @param viaSub 서브코드 줄(🔖)을 눌러 들어온 경우 그 서브코드 — 있으면 안내만 띄운다.
 *   ★서브 줄을 눌러도 ***담기는 것은 언제나 마스터*** 다 (2026-08-17).
 *     매입을 서브코드로 잡으면 같은 물건의 재고가 두 코드로 갈라지기 때문이다.
 */
function puProdPick(cd, viaSub){
  var p = _prods.filter(function(x){ return String(x.prodCd)===String(cd); })[0]; if(!p) return;
  var o = _rows[_prodTargetRow]; if(!o) return;
  if (viaSub) {
    /* 왜 다른 코드가 들어갔는지 **그 자리에서** 알려 준다 — 말없이 바꾸면 잘못 담은 줄 안다.
       (사용자 요청 2026-08-17 : "서브코드 입력 시 마스터코드가 무엇인지 알려주는 메시지") */
    swAlert('<div style="text-align:left">🔖 <b style="color:#c0392b">' + esc(viaSub) + '</b> 는 <b>서브코드</b>입니다.'
          + '<div style="margin-top:6px">매입은 마스터코드로 잡아야 해서 '
          + '<b style="color:#1f7a4d">' + esc(p.prodCd) + '</b> 로 담았습니다.</div>'
          + '<div style="margin-top:6px;font-size:12.5px;color:#5b6b7a">'
          + esc(p.prodNm||'') + '</div>'
          + '<div style="margin-top:6px;font-size:12px;color:#8a97a3">'
          + '서브코드로 매입하면 같은 물건의 재고가 두 코드로 갈라집니다.</div></div>');
  }
  o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=p.prodNm; o.spec=p.spec||'';
  o.packQty=n(p.packQty)||1; o.taxGb=p.taxGb||'과세';
  o.unitPrice=n(p.inPrice);
  /* 수량이 빈 줄이면 BOX수량 기본 1 (2026-08-06 요청 — 인라인 검색·팝업 한 건 담기 포함).
     이미 수량이 있는 줄(다른 상품으로 바꾸기)은 건드리지 않는다. */
  if (!n(o.boxQty) && !n(o.eaQty)) o.boxQty = 1;
  puProdClose();
  // 그 거래처의 최근 매입단가가 있으면 그 값으로 덮는다 · 이전 비고는 줄 비고가 비었을 때만 (2026-09-13)
  var ven = document.getElementById('puVenNm').dataset.cd||'';
  puKeepLast(o, null); _prcRow = o;   // 다른 상품으로 바꾸는 줄이면 앞 상품의 비교값을 버린다 · 안내줄은 이 줄로 (2026-09-13)
  post('/mangr/purchaseLastPrice.do','prodCd='+encodeURIComponent(p.prodCd)+'&remark='+encodeURIComponent(ven))
    .then(function(r){return r.json();}).then(function(j){
      if(j&&j.data) o.unitPrice=n(j.data);
      puKeepLast(o, j);  // 이전단가 ▲▼ 비교값 (2026-09-13 되살림)
      if(j&&j.remark&&!o.remark) o.remark=j.remark;
    })
    .catch(function(){}).then(function(){
      puCalcRow(o);
      if (_prodTargetRow === _rows.length-1) puEnsureTail();
      puRender();
    });
}

/* ── 일괄등록 (2026-08-06 요청) ────────────────────────────
     거래처는 '선택된 상태' 그대로, 팝업의 매입일자만 바꿔 여러 상품을 한 번에 전표로 만든다.
       · 탭1 [상품코드]      : 상품마스터를 코드순으로 — ✔ 체크한 순서대로 담긴다. BOX수량 1.
       · 탭2 [최근 매입내역] : 원장에서 매입이 있던 일자(최근 15일치)를 최근 것부터 —
         selectCustDayDetail 로 그 날 매입 줄을 읽어 일자별로 묶는다. 일자 머리줄 ✔ = 그 날 전체선택.
         수량·단가는 그때 그대로(원장 [불러오기]와 같은 셈법 — 총수량을 입수로 박스/낱개 분해).
       · [명세에 담기] = 그리드에 올려 확인 후 저장 / [일괄저장] = 전표번호를 새 일자로 받아 그 자리에서 puSave().
     ★지금 입력 중인 명세는 지워진다 — 확인창에서 미리 알린다(원장 불러오기와 동일).
     탭별 체크는 따로 들고 있으며, [담기]/[저장]은 지금 보고 있는 탭의 체크만 쓴다. */
var _btTab = 1, _btDays = null;
/* 체크한 순서 그대로 쌓이는 '담을 내용' — {t:1, cd:상품코드, dt:등록일자} | {t:2, di, ii, dt}.
   ★dt = '체크하는 순간'의 위 매입일자 (2026-08-06 요청) —
     일자를 바꿔 가며 체크하면 일자별로 나뉘어 쌓이고, [일괄저장]이 일자마다 전표 한 장씩 만든다.
     일자를 바꾸면 아래 목록의 체크 표시는 새로 시작된다(먼저 담은 일자 것은 위 미리보기에 그대로). */
var _btSel = [];
function btDtVal(){ return document.getElementById('btDt').value || today(); }
function btSelIdx1(cd){ var d=btDtVal(); for (var i=0;i<_btSel.length;i++){ var s=_btSel[i]; if (s.t===1 && String(s.cd)===String(cd) && s.dt===d) return i; } return -1; }
function btSelIdx2(di,ii){ var d=btDtVal(); for (var i=0;i<_btSel.length;i++){ var s=_btSel[i]; if (s.t===2 && s.di===di && s.ii===ii && s.dt===d) return i; } return -1; }
/* 순번은 일자(전표)마다 1부터 다시 센다 (2026-08-06 요청) — k번째 체크의 '그 일자 안' 순서 */
function btOrderOf(k){ if (k<0) return 0; var d=_btSel[k].dt, c=0; for (var i=0;i<=k;i++){ if (_btSel[i].dt===d) c++; } return c; }

function puBatchOpen(){
  var cd = document.getElementById('puVenNm').dataset.cd || '';
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  _btTab = 1; _btSel = []; _btDays = null;
  document.getElementById('btVen').textContent = document.getElementById('puVenNm').value || cd;
  document.getElementById('btDt').value = document.getElementById('puDt').value || today();
  document.getElementById('btQ').value = '';
  document.getElementById('puBatchPop').classList.add('on');
  puBatchTab(1);
  puBatchSelRender();
  puBatchDtHint();
}
function puBatchClose(){ document.getElementById('puBatchPop').classList.remove('on'); }
/* 매입일자를 바꾸면 그 날 이 거래처 전표가 이미 있는지 일자 옆에 바로 알려 준다(저장은 막지 않는다).
   확정 알림은 [담기]/[일괄저장] 확인창에서 한 번 더 나온다. */
var _btDtSeq = 0;
function puBatchDtHint(){
  var el = document.getElementById('btDtHint');
  var venCd = document.getElementById('puVenNm').dataset.cd || '';
  var dt = document.getElementById('btDt').value;
  if (!el) return;
  el.textContent = '';
  if (!venCd || !dt) return;
  var seq = ++_btDtSeq;                     /* 연달아 바꿔도 마지막 요청만 표시 */
  post('/mangr/purchaseList.do','vendorCd='+encodeURIComponent(venCd)).then(function(r){return r.json();}).then(function(j){
    if (seq !== _btDtSeq) return;
    var d8 = dt.replace(/-/g,'');
    var ex = ((j&&j.data)||[]).filter(function(o){ return String(o.purchDt||'')===d8; });
    el.textContent = ex.length ? ('⚠ 이 일자에 전표 '+ex.length+'건 있음') : '';
  }).catch(function(){});
}
function puBatchTab(t){
  _btTab = t;
  document.getElementById('btTab1').classList.toggle('teal', t===1);
  document.getElementById('btTab2').classList.toggle('teal', t===2);
  if (t===2 && _btDays === null) { puBatchLoad2(); return; }
  puBatchRender();
}
/* 탭2 자료 — 원장에서 매입이 있던 일자를 최근 것부터 15일치 골라, 날짜별 매입 줄을 병렬로 읽는다 */
function puBatchLoad2(){
  var cd = document.getElementById('puVenNm').dataset.cd || '';
  document.getElementById('btHead').innerHTML = '';
  document.getElementById('btBody').innerHTML = '<tr><td class="pu-msg">최근 매입내역을 불러오는 중…</td></tr>';
  post('/mangr/purchaseLedger.do','vendorCd='+encodeURIComponent(cd)).then(function(r){return r.json();}).then(function(j){
    var dts = [];
    ((j&&j.data)||[]).forEach(function(o){ if (n(o.purchAmt)) dts.push(String(o.dt||'')); });
    dts = dts.filter(function(d,i){ return d && dts.indexOf(d)===i; }).sort().reverse().slice(0,15);
    if (!dts.length) { _btDays = []; puBatchRender(); return; }
    return Promise.all(dts.map(function(dt){
      return post('/mangr/selectCustDayDetail.do','custCd='+encodeURIComponent(cd)+'&trxDt='+encodeURIComponent(dt))
        .then(function(r){return r.json();})
        .then(function(j2){ return { dt:dt, items:((j2&&j2.data)||[]).filter(function(o){ return o.gb==='PURCH'; }) }; })
        .catch(function(){ return { dt:dt, items:[] }; });
    })).then(function(gs){ _btDays = gs.filter(function(g){ return g.items.length; }); puBatchRender(); });
  }).catch(function(){
    _btDays = [];
    document.getElementById('btBody').innerHTML = '<tr><td class="pu-msg" style="color:#c0392b">최근 매입내역 조회 오류</td></tr>';
  });
}
function puBatchRender(){ if (_btTab===1) puBatchRender1(); else puBatchRender2(); }
function puBatchRender1(){
  var q = (document.getElementById('btQ').value||'').toLowerCase();
  document.getElementById('btHead').innerHTML =
    '<tr><th style="width:44px" title="체크한 순서대로 담깁니다">✔</th><th style="width:110px">상품코드</th><th>상품명</th>'
    + '<th style="width:110px">규격</th><th style="width:60px">입수</th><th style="width:90px">매입가</th></tr>';
  /* 코드로 검색하면 장부 넘겨 보듯 — 상품선택 팝업(puProdRender)과 같은 규칙(2026-08-06 요청).
       걸린 상품(코드순)을 앞에 두고, 그 뒤에 찾은 코드 '다음 코드'의 상품들을 이어서 보여 준다.
       걸린 상품은 코드를 굵은 초록으로 구분. 이름·규격 매치는 맨 뒤. */
  var byCode = function(a,b){ return String(a.prodCd||'').localeCompare(String(b.prodCd||'')); };
  var l, hit = {};
  if(!q){ l = _prods.slice().sort(byCode).slice(0,300); }
  else{
    var byCd=[], byNm=[];
    _prods.forEach(function(o){
      if(String(o.prodCd||'').toLowerCase().indexOf(q)>=0) byCd.push(o);
      else if([o.prodNm,o.spec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; })) byNm.push(o);
    });
    byCd.sort(byCode);
    if(byCd.length){
      byCd.forEach(function(o){ hit[String(o.prodCd)]=1; });
      var first = String(byCd[0].prodCd||'');
      var after = _prods.filter(function(o){ return !hit[String(o.prodCd)] && String(o.prodCd||'') > first; }).sort(byCode);
      l = byCd.concat(after).concat(byNm).slice(0,300);
    }else l = byNm.slice(0,300);
  }
  document.getElementById('btBody').innerHTML = l.length ? l.map(function(o){
    var k = btSelIdx1(o.prodCd);
    var cd = hit[String(o.prodCd)] ? '<b style="color:#137a6c">'+esc(o.prodCd)+'</b>' : esc(o.prodCd);
    /* 상품명은 좁게 — 긴 이름은 …로 줄이고 전체는 툴팁으로(2026-08-06 요청, 우측 칸이 좁아졌다) */
    return '<tr class="pick" onclick="puBatchTgl1(\''+esc(o.prodCd)+'\')">'
      + '<td>'+(k>=0 ? '<b style="color:#137a6c">'+btOrderOf(k)+'</b>' : '<input type="checkbox" style="pointer-events:none">')+'</td>'
      + '<td>'+cd+'</td><td class="txt" style="text-align:left;max-width:210px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="'+esc(o.prodNm)+'">'+esc(o.prodNm)+'</td>'
      + '<td>'+esc(o.spec)+'</td><td class="num">'+n(o.packQty)+'</td><td class="num">'+fmt(o.inPrice)+'</td></tr>';
  }).join('') : '<tr><td colspan="6" class="pu-msg">검색 결과가 없습니다.</td></tr>';
  puBatchInfo();
}
function puBatchRender2(){
  /* 세부 줄의 일자 칸은 없다 (2026-08-06 요청) — 일자 머리줄(대표일자)이 이미 있어 중복이고,
     좁은 우측 칸에서 날짜가 두 줄로 꺾여 지저분했다. */
  document.getElementById('btHead').innerHTML =
    '<tr><th style="width:44px">✔</th><th style="width:106px">상품코드</th><th>상품명</th>'
    + '<th style="width:66px">수량</th><th style="width:84px">단가</th><th style="width:96px">금액</th></tr>';
  if (_btDays === null) return;                       // 아직 읽는 중
  var q = (document.getElementById('btQ').value||'').toLowerCase();
  var h = '';
  _btDays.forEach(function(g, di){
    var idx = [];                                     // 검색에 걸린 줄만 (일자 전체선택도 이 줄들만)
    g.items.forEach(function(o, ii){
      if (!q || [o.itemCd,o.itemNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; })) idx.push(ii);
    });
    if (!idx.length) return;
    var all = idx.every(function(ii){ return btSelIdx2(di,ii) >= 0; });
    /* 그 날 원천 전표번호도 같이 표시 (2026-08-06 요청 '양쪽 전표표시') — 어느 전표에서 온 내역인지 보이게 */
    var sum = 0, dns = [];
    idx.forEach(function(ii){ sum += n(g.items[ii].amt);
      var dn = String(g.items[ii].docNo||''); if (dn && dns.indexOf(dn)<0) dns.push(dn); });
    h += '<tr style="background:#e8f6ec; cursor:pointer" onclick="puBatchDayAll('+di+','+(all?'false':'true')+')" title="클릭 → 이 날 전체선택/해제">'
      + '<td><input type="checkbox" style="pointer-events:none"'+(all?' checked':'')+'></td>'
      + '<td colspan="2" class="txt" style="text-align:left"><b>'+esc(fmtDt(g.dt))+'</b> — '+idx.length+'건'
      +   (dns.length ? ' <span style="color:#137a6c;font-weight:700">전표 '+esc(dns.join(', '))+'</span>' : '')
      +   ' <span style="color:#5a6b7a">(일자별 전체선택)</span></td>'
      + '<td></td><td></td><td class="num"><b>'+fmt(sum)+'</b></td></tr>';
    idx.forEach(function(ii){
      var o = g.items[ii], on = btSelIdx2(di,ii) >= 0;
      /* 세부 줄의 일자 칸 없음 — 위 일자 머리줄(대표일자)로 충분(2026-08-06 요청) */
      h += '<tr class="pick" onclick="puBatchTgl2('+di+','+ii+')">'
        + '<td><input type="checkbox" style="pointer-events:none"'+(on?' checked':'')+'></td>'
        + '<td>'+esc(o.itemCd)+'</td>'
        + '<td class="txt" style="text-align:left;max-width:210px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="'+esc(o.itemNm)+'">'+esc(o.itemNm)+'</td>'
        + '<td class="num">'+fmt(o.qty)+'</td><td class="num">'+fmtP(o.price)+'</td><td class="num">'+fmt(o.amt)+'</td></tr>';
    });
  });
  document.getElementById('btBody').innerHTML = h || '<tr><td colspan="6" class="pu-msg">'
    + (q ? '검색 결과가 없습니다.' : '이 거래처의 최근 매입내역이 없습니다.') + '</td></tr>';
  puBatchInfo();
}
function puBatchTgl1(cd){
  var k = btSelIdx1(cd);
  if (k>=0) _btSel.splice(k,1); else _btSel.push({ t:1, cd:String(cd), dt:btDtVal() });
  puBatchRender1(); puBatchSelRender();
}
function puBatchTgl2(di, ii){
  var k = btSelIdx2(di, ii);
  if (k>=0) _btSel.splice(k,1); else _btSel.push({ t:2, di:di, ii:ii, dt:btDtVal() });
  puBatchRender2(); puBatchSelRender();
}
function puBatchDayAll(di, on){
  var q = (document.getElementById('btQ').value||'').toLowerCase();
  var g = _btDays[di]; if(!g) return;
  g.items.forEach(function(o, ii){
    if (q && ![o.itemCd,o.itemNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; })) return;
    var k = btSelIdx2(di, ii);
    if (on) { if (k<0) _btSel.push({ t:2, di:di, ii:ii, dt:btDtVal() }); }
    else if (k>=0) _btSel.splice(k,1);
  });
  puBatchRender2(); puBatchSelRender();
}
function puBatchInfo(){
  document.getElementById('btCnt').textContent = _btSel.length ? ('담을 내용 '+_btSel.length+'건') : '';
}
/* 체크 하나를 명세 행 하나로 — 상단 미리보기와 [담기]/[저장]이 같은 계산을 쓴다 */
function puBatchRowFor(s){
  if (s.t===1){
    var p = _prods.filter(function(x){ return String(x.prodCd)===String(s.cd); })[0]; if(!p) return null;
    var o = emptyRow();
    o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=p.prodNm; o.spec=p.spec||'';
    o.packQty=n(p.packQty)||1; o.taxGb=p.taxGb||'과세';
    o.unitPrice=n(p.inPrice);
    o.boxQty=1;                                       // BOX수량 기본 1
    puCalcRow(o);
    return btSelOverride(s, o);                       // 미리보기에서 고친 BOX·EA·단가 반영
  }
  var g = (_btDays||[])[s.di], it = g && g.items[s.ii]; if(!it) return null;
  var p2 = _prods.filter(function(x){ return String(x.prodCd)===String(it.itemCd); })[0] || {};
  var r = emptyRow();
  r.prodSeq = p2.prodSeq; r.prodCd = it.itemCd; r.prodNm = it.itemNm || p2.prodNm || '';
  r.spec = p2.spec || ''; r.packQty = n(p2.packQty)||1; r.taxGb = p2.taxGb || '과세';
  r.unitPrice = n(it.price);
  /* 수량은 총수량으로 온다 — 입수가 있으면 박스/낱개로 쪼갠다(원장 [불러오기]와 같은 셈법) */
  var qv = n(it.qty), pk = n(r.packQty)||1;
  if (pk > 1) { r.boxQty = Math.floor(Math.abs(qv)/pk) * (qv<0?-1:1); r.eaQty = qv - r.boxQty*pk; }
  else { r.boxQty = 0; r.eaQty = qv; }
  if (qv < 0) { r.trxGb = '반품'; r.boxQty = Math.abs(r.boxQty); r.eaQty = Math.abs(r.eaQty); }
  puCalcRow(r);
  return btSelOverride(s, r);
}
/* 미리보기에서 고친 값(BOX·EA·단가)은 체크 항목(s)에 남겨 두었다가 매번 덮어씌운다 —
   행은 렌더 때마다 새로 만들어지므로(puBatchRowFor) 여기 안 두면 고친 값이 사라진다(2026-08-06 요청). */
function btSelOverride(s, o){
  if (s.boxQty    != null) o.boxQty    = n(s.boxQty);
  if (s.eaQty     != null) o.eaQty     = n(s.eaQty);
  if (s.unitPrice != null) o.unitPrice = n(s.unitPrice);
  if (s.boxQty != null || s.eaQty != null || s.unitPrice != null) puCalcRow(o);
  return o;
}
function puBatchSelSet(i, k, v){
  var s = _btSel[i]; if(!s) return;
  s[k] = n(v);
  puBatchSelRender();
}
/* 상단 '담을 내용' 미리보기 — 체크한 순서 그대로, 등록일자(dt)가 바뀌는 자리에 일자 머리줄을 끼운다.
   [일괄저장]이 이 일자 단위로 전표를 한 장씩 만든다. ✖ 로 한 줄씩 뺄 수 있다 */
function puBatchSelRender(){
  var tb = document.getElementById('btSelBody');
  if (!_btSel.length){
    tb.innerHTML = '<tr><td colspan="11" class="pu-msg">오른쪽 목록에서 체크하면 여기에 담깁니다. 일자를 바꿔 체크하면 일자별 전표로 나뉩니다.</td></tr>';
    puBatchInfo(); return;
  }
  var perDt = {};
  _btSel.forEach(function(s){ perDt[s.dt] = (perDt[s.dt]||0) + 1; });
  /* BOX·EA·단가는 본 명세 그리드처럼 입력칸 — 고치면 합계·금액이 그 자리에서 다시 계산된다(2026-08-06 요청) */
  var inp = 'style="width:100%;border:0;background:transparent;font-size:13px;text-align:right;padding:2px"';
  var h = '', tot = 0, cnt = 0, num = 0, lastDt = null;
  _btSel.forEach(function(s, i){
    var o = puBatchRowFor(s); if(!o) return;
    if (s.dt !== lastDt){
      lastDt = s.dt; num = 0;                          /* 일자(전표)가 바뀌면 순번 1부터 다시 */
      /* 일자별 삭제는 그 일자 머리줄에서 (2026-08-06 요청) — 이 전표(일자)로 담은 줄을 통째로 뺀다 */
      h += '<tr style="background:#e8f6ec"><td colspan="10" class="txt" style="text-align:left"><b>📅 '+esc(s.dt)+'</b> 전표 — '+perDt[s.dt]+'건 <span style="color:#5a6b7a">— 이 일자로 저장됩니다</span></td>'
        + '<td><span style="color:#c0392b;cursor:pointer;font-weight:700;white-space:nowrap" title="'+esc(s.dt)+' 전표로 담은 줄 모두 빼기" onclick="puBatchDelDtOf(\''+esc(s.dt)+'\')">✖</span></td></tr>';
    }
    num++; cnt++; tot += n(o.totAmt) * (isRtn(o.trxGb) ? -1 : 1);
    h += '<tr'+(isRtn(o.trxGb) ? ' style="color:#c0392b"' : '')+'><td>'+num+'</td>'
      /* ▲▼ 순서 조정 — 코드 앞 (2026-08-06 요청). 같은 일자(전표) 안에서만 움직인다 */
      + '<td style="white-space:nowrap">'
      +   '<span style="cursor:pointer;color:#37475a" title="한 줄 위로" onclick="puBatchSelMove('+i+',-1)">▲</span>'
      +   '<span style="cursor:pointer;color:#37475a" title="한 줄 아래로" onclick="puBatchSelMove('+i+',1)">▼</span></td>'
      + '<td>'+esc(o.prodCd)+'</td><td class="txt" style="text-align:left">'+esc(o.prodNm)+'</td>'
      + '<td class="txt">'+ (o.packQty?('['+fmt(o.packQty)+']'):'') + esc(o.spec||'') +'</td>'
      + '<td><input inputmode="numeric" '+inp+' value="'+n(o.boxQty)+'" onchange="puBatchSelSet('+i+',\'boxQty\',this.value)"></td>'
      + '<td><input inputmode="numeric" '+inp+' value="'+n(o.eaQty)+'" onchange="puBatchSelSet('+i+',\'eaQty\',this.value)"></td>'
      + '<td class="num">'+fmt(o.qty)+'</td>'
      + '<td><input inputmode="decimal" '+inp+' value="'+fmtP(o.unitPrice)+'" onchange="puBatchSelSet('+i+',\'unitPrice\',this.value)"></td>'
      + '<td class="num">'+fmt(o.totAmt)+'</td>'
      + '<td><span style="color:#c0392b;cursor:pointer;font-weight:700" title="빼기" onclick="puBatchSelDel('+i+')">✖</span></td></tr>';
  });
  h += '<tr style="background:#137a6c;color:#fff;font-weight:800"><td colspan="9">■ 합계 '+cnt+'건 · 전표 '+Object.keys(perDt).length+'장</td><td class="num">'+fmt(tot)+'</td><td></td></tr>';
  tb.innerHTML = h;
  puBatchInfo();
}
function puBatchSelDel(i){
  _btSel.splice(i,1);
  puBatchRender(); puBatchSelRender();
}
/* ▲▼ 순서 조정 — 같은 일자(전표) 안에서만 옮긴다(일자가 다르면 전표가 달라 의미 없음) */
function puBatchSelMove(i, d){
  var j = i + d;
  if (j < 0 || j >= _btSel.length) return;
  if (_btSel[i].dt !== _btSel[j].dt) return;
  var t = _btSel[i]; _btSel[i] = _btSel[j]; _btSel[j] = t;
  puBatchRender(); puBatchSelRender();
}
/* 담을 내용 비우기 (2026-08-06 요청) — 일자별 삭제는 그 일자 머리줄의 ✖ 에서, [전체삭제]=모두(확인창) */
function puBatchDelDtOf(d){
  _btSel = _btSel.filter(function(s){ return s.dt!==d; });
  puBatchRender(); puBatchSelRender();
}
function puBatchDelAll(){
  if (!_btSel.length) { swAlert('담은 내용이 없습니다.'); return; }
  swConfirm('담을 내용 '+_btSel.length+'건을 모두 비울까요?', null, '전체 초기화').then(function(ok){
    if(!ok) return;
    _btSel = [];
    puBatchRender(); puBatchSelRender();
  });
}
/* '담을 내용' 전체를 명세 행 배열로 */
function puBatchRows(){ return _btSel.map(puBatchRowFor).filter(Boolean); }
/* [일괄저장] — '담을 내용'을 등록일자(dt)별로 묶어 일자마다 전표 한 장씩 바로 저장한다 (2026-08-06 확정).
     · 화면의 명세 그리드는 건드리지 않는다(입력 중이던 내용 보존). [명세에 담기]는 사용자 요청으로 제거.
     · 이미 전표가 있는 일자는 확인창에서 '있다'고 알리고 진행한다(별도 전표로 추가, 막지 않음).
     · 상품코드 탭 줄은 저장 직전 그 거래처 최근 매입단가로 덮는다. 최근 매입내역 줄은 그때 단가 그대로.
     · 저장 후 팝업 유지 — 담을 내용만 비우고 최근 매입내역·'전표 있음' 힌트를 다시 읽어 다음 회차 준비. */
function puBatchApply(){
  var venCd = document.getElementById('puVenNm').dataset.cd || '';
  if (!venCd) { swErr('거래처를 먼저 선택하세요.'); return; }
  var venNm = document.getElementById('puVenNm').value || '';
  var entries = _btSel.map(function(s){ var r = puBatchRowFor(s); return r ? { s:s, row:r } : null; }).filter(Boolean);
  if (!entries.length) { swErr('담을 상품을 체크하세요.'); return; }
  /* 등록일자별 그룹 — 먼저 체크한 일자부터 */
  var dts = [], byDt = {};
  entries.forEach(function(e){
    if (dts.indexOf(e.s.dt) < 0) dts.push(e.s.dt);
    (byDt[e.s.dt] = byDt[e.s.dt] || []).push(e);
  });
  /* [같은 일자 전표에 합치기]는 2026-08-06 사용자 요청으로 제거 — 항상 별도 전표로 추가한다.
     (같은 일괄저장 안의 같은 일자 체크분은 어차피 한 전표로 묶인다) */
  post('/mangr/purchaseList.do','vendorCd='+encodeURIComponent(venCd))
    .then(function(r){ return r.json(); })
    .then(function(j){
      var list = (j&&j.data)||[], tx = '';
      dts.forEach(function(d){
        var d8 = d.replace(/-/g,'');
        var ex = list.filter(function(o){ return String(o.purchDt||'')===d8; });
        if (!ex.length) return;
        var sum = 0; ex.forEach(function(o){ sum += n(o.totAmt); });
        tx += '<br><span style="font-size:13px;color:#c0392b">⚠ '+d+' 에 이미 전표 '+ex.length+'건 ('+fmt(sum)+'원) — 별도 전표로 추가됩니다.</span>';
      });
      return tx;
    })
    .catch(function(){ return ''; })
    .then(function(exMsg){
      var brk = dts.map(function(d){ return d+' '+byDt[d].length+'건'; }).join(' · ');
      var msg = '총 '+entries.length+'건을 <b>일자별 전표 '+dts.length+'장</b>으로 바로 저장할까요?'
        + '<br><span style="font-size:13px;color:#3d4d5c">'+esc(brk)+'</span>' + exMsg;
      return swConfirm(msg, null, '일괄저장');
    })
    .then(function(ok){
      if(!ok) return;
      /* ① 상품코드 탭 줄 최근단가 덮기 → ② 일자 순서대로 nextNo 받아 전표 저장 */
      var jobs = [];
      entries.forEach(function(e){
        if (e.s.t !== 1) return;
        var keepP = (e.s.unitPrice != null);   /* 미리보기에서 단가를 직접 고친 줄은 그 값 그대로(최근단가로 안 덮음) — 비고는 받는다(2026-09-13) */
        jobs.push(post('/mangr/purchaseLastPrice.do','prodCd='+encodeURIComponent(e.row.prodCd)+'&remark='+encodeURIComponent(venCd))
          .then(function(r){return r.json();}).then(function(j){
            if(j&&j.data&&!keepP){ e.row.unitPrice=n(j.data); puCalcRow(e.row); }
            if(j&&j.remark&&!e.row.remark) e.row.remark=j.remark;
          })
          .catch(function(){}));
      });
      var made = [];                       /* 저장된 전표 [일자 · 번호] — 완료 알림에 보여 준다 */
      function saveOne(k){
        if (k >= dts.length) return Promise.resolve();
        var d = dts[k], grp = byDt[d].map(function(e){ return e.row; });
        return post('/mangr/purchaseNextNo.do','purchDt='+encodeURIComponent(d))
          .then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||'0001'; })
          .catch(function(){ return '0001'; })
          .then(function(no){
            var t = {box:0, ea:0, qty:0, sup:0, vat:0, tot:0, svc:0};
            grp.forEach(function(o){
              var sg = isRtn(o.trxGb) ? -1 : 1;
              t.box+=n(o.boxQty)*sg; t.ea+=n(o.eaQty)*sg; t.qty+=n(o.qty)*sg;
              t.sup+=n(o.supplyAmt)*sg; t.vat+=n(o.vatAmt)*sg; t.tot+=n(o.totAmt)*sg; t.svc+=n(o.serviceQty);
            });
            var dto = {
              purchSeq:null, purchDt:d, purchNo:no,
              vendorCd:venCd, vendorNm:venNm,
              mgrCd: document.getElementById('puMgrNm').dataset.cd||'', mgrNm: document.getElementById('puMgrNm').value||'',
              whCd: puWhCd(), whNm: puWhNmTxt(), dlvTo: puDpVal()||'',
              totBoxQty:t.box, totEaQty:t.ea, totQty:t.qty,
              supplyAmt:t.sup, vatAmt:t.vat, totAmt:t.tot, dcAmt:0,
              payGb: document.getElementById('puPayGb').value||'외상', payAmt:0,
              remark:'', items: grp
            };
            return post('/mangr/purchaseSave.do', dto, true)
              .then(function(r){ return r.text().then(function(t2){ if(!r.ok) throw new Error(d+' — '+t2); made.push(d+' · 전표 '+no+' ('+grp.length+'건)'); }); });
          })
          .then(function(){ return saveOne(k+1); });
      }
      Promise.all(jobs).then(function(){ return saveOne(0); }).then(function(){
        swOk('일자별 전표 '+dts.length+'장, 총 '+entries.length+'건을 저장했습니다.'
          + '<br><span style="font-size:12.5px;color:#3d4d5c">'+made.join('<br>')+'</span>');
        _btSel = []; _btDays = null;
        if (_btTab === 2) puBatchLoad2(); else puBatchRender();
        puBatchSelRender(); puBatchDtHint();
        puLoad(); puVenBal(venCd);            /* 하단 목록·현잔고·원장 갱신 — 명세 그리드는 건드리지 않는다 */
      }).catch(function(e){
        swErr('저장 중 오류가 났습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)
          + '<br>이미 저장된 일자 전표는 하단 목록에서 확인하세요.</span>');
        puLoad();
      });
    });
}

/* 거래처 상품 매입 단가 이력 — 품명을 클릭하면 뜬다.
     상단(거래처·상품·바코드·단가)은 이미 받아둔 상품마스터에서 채우고,
     아래 이력만 서버에서 읽는다(그 거래처 × 그 상품, 최대 3년). */
var _hist = [];
function puHistOpen(i){
  var o=_rows[i]; if(!o||!o.prodCd) return;
  var ven = document.getElementById('puVenNm').dataset.cd||'';
  var p = _prods.filter(function(x){ return String(x.prodCd)===String(o.prodCd); })[0] || {};
  document.getElementById('hvVen').textContent   = document.getElementById('puVenNm').value || '(전체 거래처)';
  document.getElementById('hvNm').textContent    = o.prodNm || p.prodNm || '';
  document.getElementById('hvBc').textContent    = p.unitBarcode || '—';
  document.getElementById('hvBox').textContent   = p.boxBarcode || '—';
  document.getElementById('hvIn').textContent    = fmt(p.inPrice);
  document.getElementById('hvSale').textContent  = fmt(p.salePrice);
  document.getElementById('hvWhole').textContent = fmt(p.wholePrice);
  document.getElementById('hvEvtOnly').checked   = false;
  _hist = [];
  document.getElementById('puHistBody').innerHTML = '<tr><td colspan="10" class="pu-msg">불러오는 중…</td></tr>';
  document.getElementById('puHistPop').classList.add('on');
  post('/mangr/purchasePriceHist.do','prodCd='+encodeURIComponent(o.prodCd)+'&remark='+encodeURIComponent(ven))
    .then(function(r){return r.json();}).then(function(j){ _hist=(j&&j.data)||[]; puHistRender(); })
    .catch(function(){ document.getElementById('puHistBody').innerHTML='<tr><td colspan="10" class="pu-msg">조회 오류</td></tr>'; });
}
function puHistRender(){
  var only = document.getElementById('hvEvtOnly').checked;
  var l = only ? _hist.filter(function(x){ return x.eventYn==='Y'; }) : _hist;
  document.getElementById('hvCnt').textContent = '[ 조회 건 수: '+l.length+'/'+_hist.length+' ]';
  document.getElementById('puHistBody').innerHTML = l.length ? l.map(function(x,k){
    return '<tr><td>'+(k+1)+'</td><td>'+esc(fmtDt(x.spec))+'</td><td class="txt" style="text-align:left">'+esc(x.prodNm)+'</td>'
         + '<td class="num">'+fmtP(x.unitPrice)+'</td><td class="num">'+n(x.boxQty)+'</td><td class="num">'+n(x.eaQty)+'</td>'
         + '<td class="num">'+n(x.qty)+'</td><td class="num">'+fmt(x.amt)+'</td>'
         + '<td>'+(x.eventYn==='Y'?'●':'')+'</td><td>'+(isRtn(x.trxGb)?'●':'')+'</td></tr>';
  }).join('') : '<tr><td colspan="10" class="pu-msg">'+(only?'행사 매입 이력이 없습니다.':'이 상품의 매입 이력이 아직 없습니다.')+'</td></tr>';
}
function puHistClose(){ document.getElementById('puHistPop').classList.remove('on'); }

/* ── 매입분 (2026-07-31) ────────────────────────────────
     [매입분] = 그 매입처에서 이미 사 온 품목을 중복 없이 모은 목록.
       원천 ① 매입전표 명세  ② 매입단가이력(상품관리에서 매입처별 단가를 등록해 둔 품목)
     상품마스터 전체에서 찾지 않고 '이 매입처에서 늘 사는 것' 중에서 고른다.

     ★ 핵심은 '순서' — 발주한 순서대로 체크하면 그 순서 그대로 명세에 담긴다.
       체크 순서를 _dvPick 에 쌓고 체크 칸에 1,2,3… 을 찍어 눈으로 확인한다.
     ★ [매입분제외] 는 판매등록의 [납품분제외]와 같은 표를 쓰되 GB='P' 로 갈린다.
       매출에서 뺀 품목이 매입에서 사라지는 사고가 없다. */
var _dlv = [], _dvPick = [], _dvExclMode = false;

/* ── 발주분 (2026-09-16 P1-b 2단계) — 잔량이 남은 발주 줄을 골라 담는다(설계 docs/설계_발주잔량_부분입고_2026-09-16.md).
     담긴 줄은 poSeq/poDtlSeq 를 들고 가서 저장하면 발주서에 입고·잔량이 잡힌다. 한 전표에 발주 여러 장을 섞어도 된다(줄마다 연결이 따로).
     거래처가 비어 있으면 전 거래처 발주를 보여 주고, 담을 때 첫 줄의 거래처로 맞춘다. 다른 거래처 줄이 섞이면 확인창 한 번(막지 않는다). */
var _po=[], _poPick=[];   // 열린 발주 줄 · 고른 poDtlSeq(문자열) 차례
/* ── 발주서 보기 (2026-10-30) ──────────────────────────────
   연결된 발주서 = 명세 줄의 poSeq(중복 없이, 나온 차례). 발주서마다 /mangr/poDetail.do(머리 + 줄 · 기입고·잔량은 서버가 센다).
   「이 전표」 칸 = 명세에서 그 발주 줄(poDtlSeq)에 연결된 수량 합(반품·불량반품은 −) — 저장 전이어도 보인다. 연결 없는 전표는 안내만. */
function puPoiSeqs(){ var out=[]; _rows.forEach(function(o){ if(o.prodCd && o.poSeq && out.indexOf(String(o.poSeq))<0) out.push(String(o.poSeq)); }); return out; }
function puPoiOpen(){
  var seqs=puPoiSeqs();
  if(!seqs.length){ _alertBox('이 전표에 연결된 발주서가 없습니다.<br><span style="font-size:13px;color:#5a6b7a">[발주분]으로 담은 줄이나 발주서관리 ▸ [📦 매입전환]으로 만든 전표만 발주서가 있습니다.</span>'); return; }
  document.getElementById('poiTitle').textContent=(_cur&&_cur.purchSeq ? '전표 '+fmtDt(_cur.purchDt)+'-'+_cur.purchNo : '작성 중인 전표')+' · 발주서 '+seqs.length+'장';
  document.getElementById('poiBody').innerHTML='<div class="pu-msg">불러오는 중…</div>';
  document.getElementById('puPoiPop').classList.add('on');
  Promise.all(seqs.map(function(sq){ return post('/mangr/poDetail.do','poSeq='+encodeURIComponent(sq)).then(function(r){ return r.json(); }).then(function(j){ return { seq:sq, mst:(j&&j.mst)||null, items:(j&&j.items)||[] }; }).catch(function(e){ return { seq:sq, err:e.message }; }); }))
    .then(function(list){ document.getElementById('poiBody').innerHTML=list.map(puPoiHtml).join(''); });
}
/* 단추 색 = 연결 여부 (사용자 「일괄등록처럼 색깔 동일하게 — 있을 때·없을 때 색깔 구분」). 명세를 그릴 때마다 다시 본다 */
/* 입고처 (2026-12-29) — 명세 줄이 연결된 발주서들의 dlvTo. 명세를 그릴 때마다 불리므로 «연결 발주가 바뀌었을 때만» 읽는다(전표를 새로 열면 puApply 가 _puDlvKey 를 비워 다시 읽는다).
     늦게 온 옛 답은 버린다. 못 읽으면 조용히 숨긴다(전표 입력을 막지 않는다) */
var _puDlvKey='';
function puDlvSync(){
  var seqs=puPoiSeqs(), key=seqs.join(','); if(key===_puDlvKey) return; _puDlvKey=key;
  var fld=document.getElementById('puDlvFld'), inp=document.getElementById('puDlvTo'); if(!fld||!inp) return;
  fld.style.display='none'; inp.value=''; if(!seqs.length) return;
  Promise.all(seqs.map(function(sq){ return post('/mangr/poDetail.do','poSeq='+encodeURIComponent(sq)).then(function(r){ return r.json(); }).then(function(j){ return String((j&&j.mst&&j.mst.dlvTo)||'').trim(); }).catch(function(){ return ''; }); }))
    .then(function(L){ if(key!==_puDlvKey) return; var t=L.filter(function(x,i){ return x && L.indexOf(x)===i; }).join(' / '); if(!t) return;
      inp.value=t; inp.title='입고처(판매처로 바로) : '+t+'\n발주서에 적은 내용입니다 — 고치려면 발주서 관리에서'; fld.style.display=''; });
}
function puPoiBtnSync(){ puDlvSync(); var b=document.getElementById('puPoiBtn'); if(!b) return; var k=puPoiSeqs().length;
  b.classList.toggle('teal', k>0); b.style.color=k?'':'#8a94a0'; b.textContent=k?'📋 발주서'+(k>1?' '+k+'장':''):'📋 발주서';
  b.title=k?'이 전표에 연결된 발주서 '+k+'장 — 발주 수량 · 기입고 · 잔량 · 이 전표 수량 · 🖨 발주서 인쇄':'이 전표에 연결된 발주서가 없습니다([발주분]으로 담거나 발주서관리 [매입전환]으로 만든 전표만)'; }
function puPoiClose(){ document.getElementById('puPoiPop').classList.remove('on'); }
function puPoiThis(dtlSeq){ var q=0; _rows.forEach(function(o){ if(String(o.poDtlSeq||'')===String(dtlSeq)) q+=(/반품/.test(o.trxGb||'')?-1:1)*n(o.qty); }); return q; }
function puPoiPrint(seq){ window.open(CTX+'/mangr/poPrint.do?poSeq='+encodeURIComponent(seq), 'poPrint', 'width=900,height=1000'); }
function puPoiHtml(d){
  if(d.err || !d.mst) return '<div class="pu-msg" style="color:#c0392b">발주서 #'+esc(d.seq)+' 를 읽지 못했습니다'+(d.err?' — '+esc(d.err):'(지워졌거나 권한 밖)')+'</div>';
  var m=d.mst, h='';
  h+='<div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin:10px 0 6px;font-size:13px">'
    +'<b style="font-size:14.5px;color:#1b5e9e">발주 '+esc(fmtDt(m.poDt))+'-'+esc(m.poNo)+'</b>'
    +'<span>'+esc(m.vendorNm||'')+'</span>'+(m.mgrNm?'<span style="color:#5a6b7a">담당 '+esc(m.mgrNm)+'</span>':'')
    +'<span>합계 <b>'+fmt(m.totAmt)+'</b>원 <span style="color:#5a6b7a">(공급가 '+fmt(m.supplyAmt)+' · 부가세 '+fmt(m.vatAmt)+(n(m.dcAmt)?' · DC '+fmt(m.dcAmt):'')+')</span></span>'
    +(m.purchSeq?'<span style="color:#5a6b7a" title="발주서관리 [매입전환]으로 만든 전표">매입전환 '+esc(fmtDt(m.purchDt||''))+(m.purchNo?'-'+esc(m.purchNo):'')+'</span>':'')
    +'<button class="pu-btn" style="margin-left:auto" onclick="puPoiPrint('+esc(m.poSeq)+')">🖨 발주서 인쇄</button></div>'
    +(m.remark?'<div style="font-size:12.5px;color:#3d4d5c;margin-bottom:6px;white-space:pre-wrap">메모 : '+esc(m.remark)+'</div>':'');
  h+='<div style="max-height:300px;overflow:auto;border:1px solid var(--pu-bd);border-radius:6px"><table><thead><tr>'
    +'<th style="width:40px">No</th><th style="width:100px">상품코드</th><th>상품명</th><th style="width:110px">규격</th><th style="width:48px">입수</th>'
    +'<th style="width:70px">발주</th><th style="width:84px">단가</th><th style="width:90px">금액</th><th style="width:70px" title="저장된 매입전표의 연결 수량 합(반품 −)">기입고</th><th style="width:70px">잔량</th>'
    +'<th style="width:70px" title="지금 명세에서 이 발주 줄에 연결된 수량">이 전표</th><th style="width:60px">상태</th></tr></thead><tbody>';
  var tq=0, ta=0, ti=0, tr=0, tt=0;
  d.items.forEach(function(it, i){ var th=puPoiThis(it.poDtlSeq), rem=n(it.remainQty), link=_rows.some(function(o){ return String(o.poDtlSeq||'')===String(it.poDtlSeq); });
    tq+=n(it.qty); ta+=n(it.totAmt); ti+=n(it.inQty); tr+=rem; tt+=th;
    h+='<tr'+(link?' style="background:#f3faf7"':'')+'><td>'+(i+1)+'</td><td>'+esc(it.prodCd)+(link?' <span title="이 전표에 연결된 줄" style="font-size:10px">📋</span>':'')+'</td><td style="text-align:left">'+esc(it.prodNm)+'</td><td style="text-align:left">'+esc(it.spec||'')+'</td>'
      +'<td style="text-align:right">'+fmt(it.packQty)+'</td><td style="text-align:right"><b>'+fmt(it.qty)+'</b></td><td style="text-align:right">'+fmt(it.unitPrice)+'</td><td style="text-align:right">'+fmt(it.totAmt)+'</td>'
      +'<td style="text-align:right">'+fmt(it.inQty)+'</td><td style="text-align:right'+(rem<0?';color:#c0392b':'')+'">'+fmt(rem)+'</td><td style="text-align:right'+(th?';color:#137a6c;font-weight:700':'')+'">'+(th?fmt(th):'')+'</td>'
      +'<td>'+(it.closeYn==='Y'?'<span title="'+esc(it.closeRmk||'')+'" style="color:#8a94a0">마감</span>':(rem<=0?'<span style="color:#137a6c">완료</span>':'<span style="color:#b45309">미입고</span>'))+'</td></tr>'; });
  h+='<tr style="background:#fcf8e3;font-weight:700"><td colspan="5">합계</td><td style="text-align:right">'+fmt(tq)+'</td><td></td><td style="text-align:right">'+fmt(ta)+'</td><td style="text-align:right">'+fmt(ti)+'</td><td style="text-align:right">'+fmt(tr)+'</td><td style="text-align:right">'+(tt?fmt(tt):'')+'</td><td></td></tr>';
  h+='</tbody></table></div>';
  return h;
}
function puPoOpen(){ _poPick=[]; document.getElementById('poQ').value=''; document.getElementById('poAll').checked=false;
  var cd=document.getElementById('puVenNm').dataset.cd||''; document.getElementById('poAllVen').checked=!cd;
  document.getElementById('puPoPop').classList.add('on'); puPoLoad(); }
function puPoClose(){ document.getElementById('puPoPop').classList.remove('on'); }
function puPoLoad(){ var cd=document.getElementById('puVenNm').dataset.cd||'', all=document.getElementById('poAllVen').checked;
  document.getElementById('poBody').innerHTML='<tr><td colspan="13" class="pu-msg">불러오는 중…</td></tr>';
  post('/mangr/poOpenLines.do','vendorCd='+encodeURIComponent(all?'':cd)).then(function(r){return r.json();})
    .then(function(j){ _po=((j&&j.data)||[]).map(function(o){ o.inThis=Math.max(0,n(o.remainQty)); o.due=o.due0=fmtDt(String(o.dueDt||'').replace(/[^0-9]/g,'')); return o; }); puPoRender(); })   /* due = 남는 수량의 입고예정일(서버가 준 지금 값 due0 와 다를 때만 적는다, 2026-12-09) */
    .catch(function(e){ document.getElementById('poBody').innerHTML='<tr><td colspan="13" class="pu-msg" style="color:#c0392b">조회 오류 — '+esc(e.message)+'</td></tr>'; }); }
function puPoFiltered(){ var q=(document.getElementById('poQ').value||'').toLowerCase();
  return _po.filter(function(o){ if(!q) return true; return [fmtDt(o.poDt)+'-'+o.poNo, o.poNo, o.prodCd, o.prodNm, o.spec, o.vendorNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; }); }); }
function puPoInRows(){ return _rows.filter(function(o){ return o.poDtlSeq; }).map(function(o){ return String(o.poDtlSeq); }); }
function puPoRender(){ var l=puPoFiltered(), inRows=puPoInRows();
  document.getElementById('poCnt').textContent=l.length+'줄'+(l.length!==_po.length?' (전체 '+_po.length+'줄 중)':'');
  document.getElementById('poBody').innerHTML = l.length ? l.map(function(o){ var id=String(o.poDtlSeq), k=_poPick.indexOf(id), has=inRows.indexOf(id)>=0;
    return '<tr class="pick"'+(has?' style="opacity:.5" title="이미 명세에 담긴 줄"':'')+' onclick="puPoPick(\''+id+'\')">'
      +'<td>'+(has?'<span style="color:#8a98a8">담김</span>':(k>=0?'<b style="color:#137a6c">'+(k+1)+'</b>':'<input type="checkbox" onclick="event.stopPropagation();puPoPick(\''+id+'\')">'))+'</td>'
      +'<td style="white-space:nowrap">'+esc(fmtDt(o.poDt))+'-'+esc(o.poNo)+'</td><td class="txt" style="text-align:left">'+esc(o.vendorNm)+'</td>'
      +'<td>'+esc(o.prodCd)+'</td><td class="txt" style="text-align:left">'+esc(o.prodNm)+'</td><td>'+esc(o.spec)+'</td>'
      +'<td class="num">'+fmt(o.packQty||1)+'</td><td class="num">'+fmtP(o.unitPrice)+'</td><td class="num">'+fmt(o.qty)+'</td><td class="num">'+fmt(o.inQty)+'</td><td class="num" style="color:#c0392b;font-weight:700">'+fmt(o.remainQty)+'</td>'
      +'<td><input value="'+fmt(o.inThis)+'" style="width:80px;text-align:right" onclick="event.stopPropagation()" onchange="puPoQty(\''+id+'\',this.value)"'+(has?' disabled':'')+'></td>'+puPoDueTd(o,id,has)+'</tr>'; }).join('')
    : '<tr><td colspan="13" class="pu-msg">잔량이 남은 발주 줄이 없습니다.'+(document.getElementById('poAllVen').checked?'':' (다른 거래처 발주도 보려면 위 체크)')+'</td></tr>';
  puPoInfo(); }
function puPoQty(id,v){ var o=_po.filter(function(x){ return String(x.poDtlSeq)===id; })[0]; if(!o) return;
  o.inThis=Math.max(0,n(v)); if(o.inThis>0 && _poPick.indexOf(id)<0 && puPoInRows().indexOf(id)<0) _poPick.push(id);   // 수량을 치면 고른 것으로 본다
  puPoRender(); }
/* ── 남는 수량 · 입고예정일 (2026-12-09 사용자 「매입 등록 발주분 창에도 입고예정일 칸 넣어줘」) ──
   · 이번 입고가 잔량보다 적은 줄에만 날짜 칸이 뜬다(다 들어오는 줄은 —). 처음 값 = 그 발주 줄의 지금 예정일(줄에 따로 적은 날, 없으면 발주서 머리 예정일).
   · 고친 줄만, 그 줄을 담아 **전표를 저장했을 때** 발주서에 적는다(/mangr/poLineDue.do — 발주서 관리 [매입전환] 창과 같은 길).
     담기만 하고 저장하지 않으면 아무 것도 안 바뀐다. 기다리는 값은 _poDuePend(poDtlSeq → {poSeq, due}) — 줄 객체에 넣지 않는다(저장 본문에 실려 가지 않게).
   · ★날짜 칸 change 에서 창을 다시 그리지 않는다 — 크롬은 날짜를 치는 도중에도 change 를 쏜다(다시 그리면 치던 칸이 사라진다). 값은 _po 에 둔다 */
var _poDuePend={};
function puPoLeft(o){ return Math.max(0, n(o.remainQty)-n(o.inThis)); }
function puPoDueTd(o,id,has){ var left=puPoLeft(o); if(has || left<=0) return '<td style="text-align:center;color:#a9b4bf">—</td>';
  return '<td onclick="event.stopPropagation()"><div style="display:flex;align-items:center;gap:6px"><b style="min-width:34px;text-align:right;color:#c0392b;white-space:nowrap" title="이번 입고 뒤에도 남는 수량">'+fmt(left)+'</b>'
    +'<input type="date" data-nonav="1" max="9999-12-31" value="'+esc(o.due||'')+'" style="width:126px;height:26px;font-size:12.5px;'+(o.due!==o.due0?'color:#173f75;font-weight:800':'color:#8a97a4')+'" title="남는 '+fmt(left)+' 이(가) 들어올 날 — 고치면 전표를 저장할 때 이 발주 줄의 입고예정일로 적습니다. 비우면 발주서의 입고예정일을 따릅니다" onchange="puPoDue(\''+id+'\',this)"></div></td>'; }
function puPoDue(id,el){ var o=_po.filter(function(x){ return String(x.poDtlSeq)===id; })[0]; if(!o) return;
  var v=el.value||''; o.due=(v.replace(/[^0-9]/g,'').length===8)?v:''; var ch=(o.due!==o.due0); el.style.color=ch?'#173f75':'#8a97a4'; el.style.fontWeight=ch?'800':'400'; }
/* 전표 저장이 끝난 뒤 — 저장한 줄 가운데 날짜를 고쳐 둔 발주 줄만 발주서에 적는다. 돌려주는 값 = 저장 알림 뒤에 붙일 글 */
function puPoDueFlush(items){ var by={}, cnt=0;
  (items||[]).forEach(function(o){ var k=String(o.poDtlSeq||''), p=k&&_poDuePend[k]; if(!p) return; (by[p.poSeq]=by[p.poSeq]||[]).push({ poDtlSeq:o.poDtlSeq, dueDt:p.due }); cnt++; });
  _poDuePend={};
  if(!cnt) return Promise.resolve('');
  var bad='';
  return Promise.all(Object.keys(by).map(function(sq){
    return post('/mangr/poLineDue.do', { poSeq:sq, items:by[sq] }, true).then(function(r){ return r.json(); })
      .then(function(d){ if(!d || d.result!=='OK') bad=(d&&d.msg)||'저장 실패'; }, function(){ bad='저장 실패'; }); }))
    .then(function(){ return bad ? '<br><span style="font-size:12.5px;color:#c0392b">⚠ 남는 수량의 입고예정일은 저장되지 않았습니다 — '+esc(bad)+'</span>'
                                 : '<br><span style="font-size:12.5px;color:#1d4f91">발주서에 남는 수량의 입고예정일 <b>'+cnt+'줄</b>을 적었습니다.</span>'; }); }
function puPoPick(id){ if(puPoInRows().indexOf(id)>=0) return; var k=_poPick.indexOf(id); if(k>=0) _poPick.splice(k,1); else _poPick.push(id); puPoRender(); }
function puPoAll(on){ var inRows=puPoInRows(); _poPick = on ? puPoFiltered().map(function(o){ return String(o.poDtlSeq); }).filter(function(id){ return inRows.indexOf(id)<0; }) : []; puPoRender(); }
function puPoInfo(){ var el=document.getElementById('poPickInfo'); el.textContent=_poPick.length?('선택 '+_poPick.length+'줄'):''; }
function puPoApply(){ if(!_poPick.length){ swErr('담을 발주 줄을 체크하세요.'); return; }
  var picked=_poPick.map(function(id){ return _po.filter(function(x){ return String(x.poDtlSeq)===id; })[0]; }).filter(Boolean);
  var zero=picked.filter(function(o){ return !(o.inThis>0); });
  if(zero.length){ swErr('이번 입고가 0 인 줄이 '+zero.length+'개 있습니다 — 수량을 넣거나 체크를 푸세요.'); return; }
  /* 남는 수량의 입고예정일 — 발주일자보다 빠르면 담기 전에 돌려보낸다(전표만 저장되고 날짜는 못 적는 일이 없게, 2026-12-09) */
  var badDue=picked.filter(function(o){ return puPoLeft(o)>0 && o.due && o.due!==o.due0 && o.due<fmtDt(o.poDt); })[0];
  if(badDue){ swErr('입고예정일이 발주일자보다 빠른 줄이 있습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(badDue.prodNm||badDue.prodCd)+' · 입고예정 '+esc(badDue.due)+' · 발주일자 '+esc(fmtDt(badDue.poDt))+'</span>'); return; }
  var venEl=document.getElementById('puVenNm'), cd=venEl.dataset.cd||'';
  var run=function(){
    if(!cd){ venEl.dataset.cd=picked[0].vendorCd||''; venEl.value=picked[0].vendorNm||''; if(window._toast) _toast('거래처를 발주서의 「'+(picked[0].vendorNm||'')+'」 로 맞췄습니다.','ok'); }
    var rows=_rows.filter(function(o){ return o.prodCd; }), added=0;
    picked.forEach(function(s){ var o=emptyRow();
      o.prodSeq=s.prodSeq; o.prodCd=s.prodCd; o.prodNm=s.prodNm; o.spec=s.spec||''; o.packQty=n(s.packQty)||1; o.taxGb=s.taxGb||'과세'; o.unitPrice=n(s.unitPrice);
      o.poSeq=s.poSeq; o.poDtlSeq=s.poDtlSeq;                                   // ★발주 연결 — 저장이 그대로 되돌려 보낸다
      if(puPoLeft(s)>0 && s.due!==s.due0) _poDuePend[String(s.poDtlSeq)]={ poSeq:s.poSeq, due:s.due };   // 남는 수량의 입고예정일 — 전표를 저장할 때 적는다(puPoDueFlush)
      var pk=o.packQty, q=n(s.inThis); o.boxQty=Math.floor(q/pk); o.eaQty=q-o.boxQty*pk;
      if(!String(o.remark||'').trim()) o.remark='발주 '+fmtDt(s.poDt)+'-'+s.poNo;
      puCalcRow(o); rows.push(o); added++; });
    rows.push(emptyRow()); _rows=rows; _pShown=_rows.length; puRender(); puPoClose();
    if(window._toast) _toast(added+'줄을 발주서에서 담았습니다 — 저장하면 발주서에 입고·잔량이 잡힙니다.','ok'); };
  var other = cd ? picked.filter(function(o){ return String(o.vendorCd||'')!==cd; }).length : 0;
  if(other && window._confirmBox) _confirmBox({ msg:'지금 거래처와 <b>다른 거래처</b>의 발주 줄이 '+other+'개 있습니다. 그대로 담을까요?<br><span style="font-size:12.5px;color:#3d4d5c">전표 거래처는 그대로 둡니다 — 발주 연결은 그 줄에만 붙습니다.</span>', icon:'❓', okText:'담기', okColor:'blue', onOk:run });
  else run(); }

function puDlvOpen(){
  var cd = document.getElementById('puVenNm').dataset.cd || '';
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  _dvPick = []; _dvExclMode = false;
  document.getElementById('dvQ').value = '';
  document.getElementById('dvAll').checked = false;
  document.getElementById('puDlvPop').classList.add('on');
  puDlvLoad();
}
function puDlvClose(){ document.getElementById('puDlvPop').classList.remove('on'); }
function puDlvToggleExcl(){ _dvExclMode = !_dvExclMode; _dvPick = []; puDlvLoad(); }
function puDlvLoad(){
  var cd = document.getElementById('puVenNm').dataset.cd || '';
  if (!cd) return;
  var yrs = document.getElementById('dvPeriod').value;
  var from = '';
  if (yrs) { var d = new Date(); d.setFullYear(d.getFullYear() - Number(yrs)); from = d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
  var url = _dvExclMode ? '/mangr/salesDlvExclList.do' : '/mangr/purchDlvList.do';
  var body = 'custCd='+encodeURIComponent(cd) + '&gb=P'
           + '&fromDt='+encodeURIComponent(_dvExclMode ? '' : from)
           + '&srcFilter='+encodeURIComponent(_dvExclMode ? '' : document.getElementById('dvSrc').value);
  document.getElementById('dvBody').innerHTML = '<tr><td colspan="10" class="pu-msg">불러오는 중…</td></tr>';
  document.getElementById('dvExclBtn').textContent = _dvExclMode ? '↩ 매입분으로' : '📋 제외이력보기';
  document.getElementById('dvExclSave').textContent = _dvExclMode ? '↩ 제외해제' : '🚫 매입분제외';
  document.getElementById('dvOk').style.display = _dvExclMode ? 'none' : '';
  document.getElementById('dvPeriod').disabled = _dvExclMode;
  document.getElementById('dvSrc').disabled = _dvExclMode;
  post(url, body).then(function(r){return r.json();}).then(function(j){
    _dlv = (j&&j.data)||[]; puDlvRender();
  }).catch(function(e){
    document.getElementById('dvBody').innerHTML =
      '<tr><td colspan="10" class="pu-msg" style="color:#c0392b">조회 오류 — 제외표(TBL_SALES_DLV_EXCL)가 없거나 GB 칸이 없으면 sql/sales_dlv_excl_ddl.sql · sales_dlv_excl_gb_alter.sql 을 먼저 실행하세요.</td></tr>';
  });
}
function puDlvFiltered(){
  var q = (document.getElementById('dvQ').value||'').toLowerCase();
  return _dlv.filter(function(o){
    if(!q) return true;
    return [o.prodCd,o.prodNm,o.spec,o.makerNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
  });
}
function puDlvRender(){
  var l = puDlvFiltered();
  document.getElementById('dvCnt').textContent = l.length + '건'
    + (l.length !== _dlv.length ? ' (전체 '+_dlv.length+'건 중)' : '');
  document.getElementById('dvBody').innerHTML = l.length ? l.map(function(o){
    var cd = String(o.prodCd||'');
    var k  = _dvPick.indexOf(cd);
    var st = n(o.curQty);
    return '<tr class="pick" onclick="puDlvPick(\''+esc(cd)+'\')">'
      + '<td>' + (k>=0
          ? '<b style="color:#137a6c">'+(k+1)+'</b>'
          : '<input type="checkbox" onclick="event.stopPropagation();puDlvPick(\''+esc(cd)+'\')">') + '</td>'
      + '<td>'+esc(cd)+'</td>'
      + '<td class="txt" style="text-align:left">'+esc(o.prodNm)+'</td>'
      + '<td>'+esc(o.spec)+'</td><td>'+esc(o.makerNm)+'</td>'
      + '<td class="num">'+fmtP(o.unitPrice)+'</td>'
      + '<td class="num"'+(st<0?' style="color:#c0392b;font-weight:700"':'')+'>'+fmt(st)+'</td>'
      /* 매입횟수 — 정렬 근거. 제외이력 모드에는 뜻이 없으므로 비워 둔다 */
      + '<td class="num">'+(_dvExclMode ? '' : (n(o.cnt)||''))+'</td>'
      /* ★날짜·원천은 접히면 줄 높이가 들쭉날쭉해진다 — 머리글과 본문 **둘 다** 막아야 실제로 안 접힌다 */
      + '<td style="white-space:nowrap">'+esc(_dvExclMode ? String(o.regDttm||'').slice(0,10) : fmtDt(o.lastDt))+'</td>'
      + '<td style="white-space:nowrap">'+esc(_dvExclMode ? '제외' : (o.srcGb||''))+'</td></tr>';
  }).join('') : '<tr><td colspan="10" class="pu-msg">'
      + (_dvExclMode ? '제외해 둔 품목이 없습니다.' : '이 매입처에서 사 온 품목이 아직 없습니다.') + '</td></tr>';
  puDlvInfo();
}
function puDlvPick(cd){
  var k = _dvPick.indexOf(cd);
  if (k >= 0) _dvPick.splice(k,1); else _dvPick.push(cd);   // 뺀 자리는 뒤 번호가 당겨진다
  puDlvRender();
}
function puDlvAll(on){
  _dvPick = on ? puDlvFiltered().map(function(o){ return String(o.prodCd||''); }) : [];
  puDlvRender();
}
function puDlvInfo(){
  var el = document.getElementById('dvPickInfo');
  el.textContent = _dvPick.length ? ('선택 '+_dvPick.length+'건 — '+_dvPick.join(' → ')) : '';
}
/* [확인] — 체크한 순서대로 명세에 담는다 */
function puDlvApply(){
  if (!_dvPick.length) { swErr('담을 품목을 체크하세요.'); return; }
  var rows = _rows.filter(function(o){ return o.prodCd; });
  var added = 0, dup = [], addedRows = [];
  _dvPick.forEach(function(cd){
    var s = _dlv.filter(function(x){ return String(x.prodCd)===String(cd); })[0]; if(!s) return;
    if (rows.some(function(o){ return String(o.prodCd)===String(cd); })) { dup.push(cd); return; }
    var o = emptyRow();
    o.prodSeq  = s.prodSeq;  o.prodCd = s.prodCd; o.prodNm = s.prodNm; o.spec = s.spec||'';
    o.packQty  = n(s.packQty)||1;
    o.taxGb    = s.taxGb || '과세';
    o.unitPrice= n(s.unitPrice);      // 그 매입처의 최근 매입단가
    puCalcRow(o);
    rows.push(o); added++; addedRows.push(o);
  });
  rows.push(emptyRow());
  _rows = rows; _pShown = _rows.length;
  puRender();
  puDlvClose();
  /* ★이전 매입단가를 들고 있고 이전 비고를 물려받는다 (2026-09-13) — ⚠단가는 **덮지 않는다**.
       이 목록에서 눈으로 보고 고른 값이라 말없이 바꾸면 안 된다. 다르면 그 자리에서 ▲▼ 로 알린다.
       ★비고는 한 건·다중 담기와 같이 **빈 칸일 때만** 채운다 — 「단가 바뀔 때 이전 비고란 적용 안 됨」(2026-09-13 신고) :
         단가가 달라 ▲▼ 가 바로 뜨는 길이 바로 이 매입분인데, 여기만 비고가 안 따라왔다. */
  var _dvVen = document.getElementById('puVenNm').dataset.cd || '';
  addedRows.forEach(function(o){
    post('/mangr/purchaseLastPrice.do','prodCd='+encodeURIComponent(o.prodCd)+'&remark='+encodeURIComponent(_dvVen))
      .then(function(r){ return r.json(); })
      .then(function(j){
        puKeepLast(o, j);
        var ch = (o._lastPrice != null);
        if (j && j.remark && !String(o.remark || '').trim()) { o.remark = j.remark; ch = true; }
        if (ch) puRender();
      })
      .catch(function(){});
  });
  if (dup.length) swAlert(added+'건을 담았습니다.<br><span style="font-size:12.5px;color:#3d4d5c">이미 명세에 있는 '+dup.length+'건은 건너뛰었습니다 — '+esc(dup.join(', '))+'</span>');
}
/* [매입분제외] / [제외해제] — 체크한 품목을 거래처별로 넣거나 뺀다(GB='P') */
function puDlvExclSave(){
  var cd = document.getElementById('puVenNm').dataset.cd || '';
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  if (!_dvPick.length) { swErr('품목을 체크하세요.'); return; }
  var on = !_dvExclMode;
  var msg = on
    ? '체크한 '+_dvPick.length+'건을 <b>매입분에서 제외</b>할까요?<br><span style="font-size:13px;color:#3d4d5c">'
      + document.getElementById('puVenNm').value + ' 거래처의 매입분 목록에만 안 나옵니다. 지난 매입 자료는 그대로입니다.</span>'
    : '체크한 '+_dvPick.length+'건의 <b>제외를 해제</b>할까요?<br><span style="font-size:13px;color:#3d4d5c">다시 매입분 목록에 나옵니다.</span>';
  swConfirm(msg, null, on?'제외':'해제').then(function(ok){
    if(!ok) return;
    var one = (_dvPick.length===1) ? (_dlv.filter(function(x){ return String(x.prodCd)===String(_dvPick[0]); })[0]||{}) : {};
    var body = 'custCd='+encodeURIComponent(cd) + '&gb=P'
             + '&actionYn='+(on?'Y':'N')
             + '&prodNm='+encodeURIComponent(one.prodNm||'')
             + '&prodCds='+encodeURIComponent(_dvPick.join(','));
    post('/mangr/salesDlvExclSave.do', body).then(function(r){
      return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; });
    }).then(function(){
      _dvPick = [];
      document.getElementById('dvAll').checked = false;
      puDlvLoad();
      swOk(on ? '매입분에서 제외했습니다.' : '제외를 해제했습니다.');
    }).catch(function(e){ swErr('처리에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
  });
}

/* ── 원장 일자 클릭 → 그 날 매입품목 (2026-07-31) ────────
     원장 금액과 같은 원천(selectCustDayDetail)에서 그 날 매입전표(PURCH) 줄만 골라 보여준다.
     [불러오기] 는 그 품목들을 '새 전표'로 올린다 — 그 날 전표를 여는 게 아니다. */
var _day = [], _dayDt = '';
function puDayOpen(dt){
  var cd = _lgCd || document.getElementById('puVenNm').dataset.cd || '';
  if (!dt) return;
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  _dayDt = dt; _day = [];
  var nm = (_lgCd && _lgCd === (document.getElementById('puVenNm').dataset.cd||''))
             ? document.getElementById('puVenNm').value
             : (document.getElementById('lgVen').textContent||cd);
  document.getElementById('dyTitle').textContent = fmtDt(dt) + ' · ' + (nm||cd);
  document.getElementById('dyBody').innerHTML = '<tr><td colspan="7" class="pu-msg">불러오는 중…</td></tr>';
  document.getElementById('dySum').textContent = '0';
  document.getElementById('puDayPop').classList.add('on');
  post('/mangr/selectCustDayDetail.do','custCd='+encodeURIComponent(cd)+'&trxDt='+encodeURIComponent(dt))
    .then(function(r){return r.json();}).then(function(j){
      _day = ((j&&j.data)||[]).filter(function(o){ return o.gb==='PURCH'; });
      puDayRender();
    }).catch(function(e){
      document.getElementById('dyBody').innerHTML = '<tr><td colspan="7" class="pu-msg" style="color:#c0392b">조회 오류</td></tr>';
    });
}
function puDayClose(){ document.getElementById('puDayPop').classList.remove('on'); }
function puDayRender(){
  var sum = 0;
  document.getElementById('dyBody').innerHTML = _day.length ? _day.map(function(o){
    sum += n(o.amt);
    return '<tr><td>'+esc(o.gbNm)+'</td><td>'+esc(o.docNo)+'</td><td>'+esc(o.itemCd)+'</td>'
      + '<td class="txt" style="text-align:left">'+esc(o.itemNm)+'</td>'
      + '<td class="num">'+fmt(o.qty)+'</td><td class="num">'+fmt(o.price)+'</td><td class="num">'+fmt(o.amt)+'</td></tr>';
  }).join('') : '<tr><td colspan="7" class="pu-msg">이 날 매입품목이 없습니다.</td></tr>';
  document.getElementById('dySum').textContent = fmt(sum);
}
function puDayApply(){
  if (!_day.length) { swErr('불러올 품목이 없습니다.'); return; }
  swConfirm(fmtDt(_dayDt)+' 매입품목 '+_day.length+'건을 <b>새 전표</b>로 올릴까요?'
    + '<br><span style="font-size:13px;color:#c0392b">이 날 이미 저장된 매입전표입니다. 그대로 저장하면 매입이 한 번 더 잡힙니다.</span>'
    + '<br><span style="font-size:13px;color:#3d4d5c">지금 입력 중인 명세는 지워집니다.</span>', null, '불러오기')
  .then(function(ok){
    if(!ok) return;
    /* 거래처는 원장 기준(_lgCd). 상단이 비어 있거나 다른 거래처면 거래처마스터에서 채운다 */
    var cur = document.getElementById('puVenNm').dataset.cd||'';
    var ven;
    if (_lgCd && _lgCd !== cur) {
      var v0 = _vendors.filter(function(x){ return String(x.vendorCd)===String(_lgCd); })[0] || {};
      ven = { cd:_lgCd, nm: v0.vendorNm || document.getElementById('lgVen').textContent || _lgCd,
              mgrCd: v0.mgrCd||'', mgrNm: v0.mgrNm||'' };
    } else {
      ven = { cd: cur, nm: document.getElementById('puVenNm').value||'',
              mgrCd: document.getElementById('puMgrNm').dataset.cd||'', mgrNm: document.getElementById('puMgrNm').value||'' };
    }
    puNew();
    var v = document.getElementById('puVenNm'); v.value = ven.nm; v.dataset.cd = ven.cd;
    document.getElementById('puDt').value = fmtDt(_dayDt);
    var rows = [];
    _day.forEach(function(o){
      var p = _prods.filter(function(x){ return String(x.prodCd)===String(o.itemCd); })[0] || {};
      var r = emptyRow();
      r.prodSeq = p.prodSeq; r.prodCd = o.itemCd; r.prodNm = o.itemNm || p.prodNm || '';
      r.spec = p.spec || ''; r.packQty = n(p.packQty)||1; r.taxGb = p.taxGb || '과세';
      r.unitPrice = n(o.price);
      /* 수량은 총수량으로 온다 — 입수가 있으면 박스/낱개로 쪼갠다 */
      var q = n(o.qty), pk = n(r.packQty)||1;
      if (pk > 1) { r.boxQty = Math.floor(Math.abs(q)/pk) * (q<0?-1:1); r.eaQty = q - r.boxQty*pk; }
      else { r.boxQty = 0; r.eaQty = q; }
      if (q < 0) { r.trxGb = '반품'; r.boxQty = Math.abs(r.boxQty); r.eaQty = Math.abs(r.eaQty); }
      puCalcRow(r);
      rows.push(r);
    });
    rows.push(emptyRow());
    _rows = rows; _pShown = _rows.length;
    puStateSet('new', '원장에서 불러옴 · '+fmtDt(_dayDt)+' · 내용 확인 후 [저장]');
    puRender(); puNextNo(); puVenBal(ven.cd);
    puDayClose();
  });
}

/* ══════════════════════════════════════════════════════════════════════
   명세 그리드 키보드 입력 (2026-08-04) — 판매등록과 같은 방식을 이식.
     ① 빈 줄 '상품코드' 칸에 직접 쳐서 ↑↓·Enter 로 상품을 고른다(puPin*) — 팝업을 안 열어도 된다.
     ② 칸에서 Enter = 다음 칸, 줄 끝이면 다음 줄로. ↑↓ = 같은 칸으로 윗줄/아랫줄.
     ③ 진입하면 첫 상품칸에 커서. Ctrl+S = 저장, Alt+N = 신규.
   ★판매와 다른 점 두 가지:
     · 매입 합계수량 = BOX×입수 + EA 라, 상품을 담으면 커서를 'BOX수량' 으로 보낸다(판매는 EA수량).
       Enter 경로도 상품 → BOX수량 → 단가 → 다음 줄.
     · ★매입도 **서브코드(거래처 통보품목)로 검색된다** (2026-08-17 변경 — 판매등록과 같은 화면으로).
       종전에는 '매입은 우리 코드 기준' 이라며 아예 안 훑었는데, ***서브코드가 상품마스터에도
       124건 등록돼 있어*** 검색에 안 띄워도 사용자가 그 코드를 직접 찾아 고를 수 있었다(구멍).
       ⇒ **보여 주되 담길 때는 마스터코드로** 바꾼다. '매입은 우리 코드 기준'이라는 원칙은 그대로다.
   ★그리드는 값이 바뀔 때마다 통째로 다시 그리므로(puRender) 커서가 튀지 않게 위치를 잡아 두었다 되돌린다.
   기존 동작(최근 매입단가 자동채움·부가세·반품·매입분·복사저장)은 그대로다. */
var _focusNext = null;                     // 다음에 커서를 둘 칸 {r,f,sel} — puRender 가 소비하고 비운다

function puCaptureFocus(){
  var a = document.activeElement;
  if (!a || !a.dataset || a.dataset.r == null) return null;
  if (!a.closest || !a.closest('#puBody')) return null;
  var s = null, e = null;
  try { s = a.selectionStart; e = a.selectionEnd; } catch(_){}
  return { r:a.dataset.r, f:a.dataset.f, s:s, e:e };
}
function puRestoreFocus(keep){
  var t = _focusNext; _focusNext = null;
  if (t) { puFocusCell(t); return; }
  if (keep) puFocusCell(keep);
}
function puFocusCell(t){
  if (!t) return false;
  var el = document.querySelector('#puBody [data-r="'+t.r+'"][data-f="'+t.f+'"]');
  if (!el && t.f === 'prod') el = document.querySelector('#puBody [data-r="'+t.r+'"][data-f="boxQty"]');
  if (!el) return false;
  try {
    el.focus();
    if (t.sel === 'all' || t.s == null) { if (el.select) el.select(); }
    else el.setSelectionRange(t.s, t.e);
  } catch(_){}
  return true;
}
function puFocusFirstProd(){
  setTimeout(function(){
    var el = document.querySelector('#puBody input.puPin[data-f="prod"]');
    if (el) el.focus();
  }, 0);
}

/* 칸 사이 이동 — Enter 는 '상품 → BOX수량 → 단가 → (다음 줄)'. 그 밖의 칸은 다음 줄로 넘어간다. */
function puNextEnter(r, f){
  if (f === 'prod') return { r:r, f:'boxQty' };
  if (f === 'boxQty' || f === 'eaQty') return { r:r, f:'unitPrice' };
  var nr = r + 1;
  if (_rows[nr] && _rows[nr].prodCd) return { r:nr, f:'boxQty' };
  return { r:nr, f:'prod' };
}
function puGridKey(e){
  var t = e.target;
  if (!t || !t.dataset || t.dataset.r == null) return;
  if (t.classList && t.classList.contains('puPin')) return;   // 상품 입력칸은 자체 처리
  var r = +t.dataset.r, f = t.dataset.f;
  if (e.key === 'Enter') {
    e.preventDefault();
    var nx = puNextEnter(r, f);
    _focusNext = nx ? { r:nx.r, f:nx.f, sel:'all' } : null;
    t.blur();                              // 값 확정(onchange→puSet→puRender→_focusNext 로 이동)
    if (_focusNext) {                      // 값이 안 바뀌어 재렌더가 없었던 경우
      if (!puFocusCell(_focusNext)) {      // 갈 줄이 아직 없으면 꼬리 빈 줄을 만들어 그린다
        puTail(); if (_pShown < _rows.length) _pShown = _rows.length; puRender();
      } else { _focusNext = null; }
    }
  } else if (e.key === 'ArrowDown') { e.preventDefault(); puStepRow(t, 1); }
  else if (e.key === 'ArrowUp')     { e.preventDefault(); puStepRow(t, -1); }
}
function puStepRow(t, dr){
  var r = +t.dataset.r, f = t.dataset.f, nr = r + dr;
  if (nr < 0 || nr >= _rows.length) return;
  _focusNext = { r:nr, f:f, sel:'all' };
  t.blur();
  if (_focusNext) { puFocusCell(_focusNext); _focusNext = null; }
}

/* 상품코드 칸 입력검색 — 이미 들고 있는 상품마스터(_prods)만 훑어 서버를 부르지 않는다.
     · 우리 코드/품명/규격 + **서브코드·서브품명**으로 찾는다(2026-08-17).
     · 고르면 그 행에 담기고(puProdPick 재사용) 커서가 BOX수량으로 넘어간다.
   드롭다운은 그리드가 overflow 라 잘리므로 body 에 position:fixed 로 띄운다. */
var _pinInp = null, _pinRow = -1, _pinList = [], _pinIdx = -1, _pinDrop = null;
function _pinHit(q){ return function(x){ return String(x==null?'':x).toLowerCase().indexOf(q) >= 0; }; }
/* 칸 안 후보 목록 — **서브코드도 찾는다**(2026-08-17 요청).
     [증상] 서브코드(예: 65857)를 칸에 그대로 치면 후보가 하나도 안 뜨고, 그대로 저장을 눌러야
            비로소 「이건 서브코드다」라는 안내가 나왔다 — ***주코드를 한참 뒤에 알게 된다.***
     [원인] 여기서 **상품마스터(_prods)만** 훑았다. 서브코드는 `_extItems`(거래처 통보 코드)에 있다.
     [고침] 서브코드가 걸리면 **그 주코드를 담는 후보**로 먼저 보여 준다 —
            줄을 누르면 주코드로 담기고(puProdPick 의 viaSub 안내가 그대로 뜬다) 바로 이어 적을 수 있다.
   ★서브 줄을 **맨 위에** 둔다 — 사용자가 방금 친 그 코드가 정확히 걸린 것이라 가장 알고 싶은 줄이다.
   ★상품검색 팝업이 이미 🔖 줄로 같은 일을 한다 — **같은 모양**으로 맞춘 것이다(화면마다 다르면 헷갈린다). */
function puPinCands(q){
  var out = [], seen = {};
  /* ⓐ 서브코드(거래처가 부르는 코드) — 코드·품목명 어느 쪽이 걸려도 잡는다 */
  for (var j=0; j<_extItems.length && out.length<12; j++){
    var e = _extItems[j];
    if (!e || !e.prodCd || !e.extItemCd) continue;
    if (String(e.extItemCd) === String(e.prodCd)) continue;          // 자기 자신은 서브가 아니다
    if (![e.extItemCd, e.extItemNm].some(_pinHit(q))) continue;
    var mp = _prods.filter(function(x){ return String(x.prodCd)===String(e.prodCd); })[0];
    if (!mp) continue;                                              // 주코드가 마스터에 없으면 담을 수 없다
    var key = 'S'+e.extItemCd+'>'+mp.prodCd;
    if (seen[key]) continue; seen[key]=1;
    out.push({ code:mp.prodCd, nm:mp.prodNm, spec:mp.spec, price:mp.inPrice, prodCd:mp.prodCd,
               viaSub:String(e.extItemCd), subNm:e.extItemNm||'' });
  }
  /* ⓑ 상품마스터 — 종전 그대로 */
  for (var i=0; i<_prods.length && out.length<12; i++){
    var p = _prods[i]; if (!p.prodCd) continue;
    if (![p.prodCd,p.prodNm,p.spec].some(_pinHit(q))) continue;
    if (seen['M'+p.prodCd]) continue; seen['M'+p.prodCd]=1;
    out.push({ code:p.prodCd, nm:p.prodNm, spec:p.spec, price:p.inPrice, prodCd:p.prodCd });   // 매입가 표시
  }
  return out;
}
function puPinInput(inp){
  _pinInp = inp; _pinRow = +inp.dataset.r;
  var q = String(inp.value||'').trim().toLowerCase();
  if (!q) { puPinClose(); return; }
  _pinList = puPinCands(q); _pinIdx = _pinList.length ? 0 : -1;
  puPinDraw(inp);
}
function puPinDraw(inp){
  if (!_pinDrop) {
    _pinDrop = document.createElement('div');
    _pinDrop.id = 'puPinDrop';
    _pinDrop.style.cssText = 'position:fixed;z-index:400;background:#fff;border:1px solid #cfd8e3;border-radius:8px;box-shadow:0 10px 30px rgba(0,0,0,.18);font-size:12.5px;max-height:260px;overflow:auto';
    document.body.appendChild(_pinDrop);
  }
  if (!_pinList.length) { puPinClose(); return; }
  var rc = inp.getBoundingClientRect();
  _pinDrop.style.left = rc.left + 'px';
  _pinDrop.style.top = (rc.bottom + 2) + 'px';
  _pinDrop.style.minWidth = Math.max(380, rc.width) + 'px';
  _pinDrop.innerHTML = _pinList.map(function(it,k){
    var on = (k === _pinIdx);
    /* ★서브코드로 걸린 줄은 **「서브 → 주코드」를 그 줄에서** 보여 준다(2026-08-17) —
         누르면 주코드로 담기므로, 무엇이 담길지 누르기 전에 알 수 있어야 한다. */
    var badge = it.viaSub
      ? ('<span style="flex:0 0 auto;padding:0 5px;border-radius:8px;background:#fdecea;color:#c0392b;'
        + 'font-size:11px;font-weight:800">서브 '+esc(it.viaSub)+' →</span>')
      : '';
    return '<div data-k="'+k+'" onmousedown="puPinPickMd(event,'+k+')"'
      + ' style="display:flex;gap:8px;padding:6px 10px;cursor:pointer;white-space:nowrap;'
      +   (on?'background:#e9f4f1;':(it.viaSub?'background:#fffaf9;':''))+'">'
      + badge
      + '<b style="min-width:100px;color:#137a6c">'+esc(it.code)+'</b>'
      + '<span style="flex:1;text-align:left;color:#1f2a37">'+esc(it.nm)+'</span>'
      + '<span style="min-width:96px;color:#8a97a4">'+esc(it.spec||'')+'</span>'
      + '<span style="min-width:66px;text-align:right;color:#37475a">'+(it.price!=null&&it.price!==''?fmt(it.price):'')+'</span>'
      + '</div>';
  }).join('');
  _pinDrop.style.display = 'block';
}
function puPinKey(inp, e){
  if (e.key === 'ArrowDown') { e.preventDefault(); if (_pinList.length){ _pinIdx = Math.min(_pinList.length-1, _pinIdx+1); puPinDraw(inp); } }
  else if (e.key === 'ArrowUp') { e.preventDefault(); if (_pinList.length){ _pinIdx = Math.max(0, _pinIdx-1); puPinDraw(inp); } }
  else if (e.key === 'Enter') {
    e.preventDefault();
    if (_pinList.length && _pinIdx >= 0) puPinPick(_pinIdx);
    else puProdOpen(+inp.dataset.r);       // 후보가 없으면 상품 선택 팝업으로
  }
  else if (e.key === 'Escape') { puPinClose(); }
}
function puPinPickMd(e, k){ e.preventDefault(); puPinPick(k); }
function puPinPick(k){
  var it = _pinList[k]; if (!it) { puPinClose(); return; }
  var row = _pinRow;
  puPinClose();
  _prodTargetRow = row;
  _focusNext = { r:row, f:'boxQty', sel:'all' };   // 담긴 뒤 커서는 BOX수량으로
  /* ★viaSub 를 그대로 넘긴다 — puProdPick 이 「그 코드는 서브라서 주코드로 담았다」를 알려 준다
       (팝업에서 🔖 줄을 고른 것과 **같은 안내**가 뜬다). */
  puProdPick(it.prodCd, it.viaSub || null);
}
function puPinClose(){ if (_pinDrop) _pinDrop.style.display = 'none'; _pinList = []; _pinIdx = -1; }
function puPinBlur(){ setTimeout(puPinClose, 150); }

/* 거래처 코드 칸 — puVenNm 의 data-cd 가 바뀔 때마다(고르기·불러오기·신규·복사저장 어느 길이든) 따라 적는다 (2026-10-19) */
(function puVenCdWatch(){
  var v=document.getElementById('puVenNm'), c=document.getElementById('puVenCd'); if(!v||!c) return;
  var sync=function(){ c.value=v.dataset.cd||''; };
  if(window.MutationObserver) new MutationObserver(sync).observe(v, { attributes:true, attributeFilter:['data-cd'] });
  v.addEventListener('input', function(){ setTimeout(sync, 0); }); sync();
})();
(function puKbdBind(){
  var b = document.getElementById('puBody');
  if (b) b.addEventListener('keydown', puGridKey);
  var g = document.getElementById('puGridWrap');
  if (g) g.addEventListener('scroll', puPinClose);
  window.addEventListener('resize', puPinClose);
  document.addEventListener('keydown', function(e){
    if ((e.ctrlKey || e.metaKey) && (e.key === 's' || e.key === 'S')) { e.preventDefault(); puSave(); }
    else if (e.altKey && (e.key === 'n' || e.key === 'N')) { e.preventDefault(); puNew(); }
    /* ESC = 상품 선택 팝업 닫기(2026-08-05 요청) — 한글 조합 중 ESC 는 IME 취소라 건드리지 않는다 */
    else if (e.key === 'Escape' && !e.isComposing){
      var p = document.getElementById('puProdPop');
      if (p && p.classList.contains('on')) { e.preventDefault(); puProdClose(); }
      var b = document.getElementById('puBatchPop');
      if (b && b.classList.contains('on')) { e.preventDefault(); puBatchClose(); }
    }
  });
})();

/* ══════════════════════════════════════════════════════════════════════════
   🔎 반품 대사 패널 (2026-10-16 사용자 「반품 처리하면 기존 게 없어져서 대사가 어려움 (예: 4개 중 2개 할 경우)」)
     · 반품·원위치는 «별도 전표»라 원본 매입 전표가 화면에서 사라진다 → 그리드 밑에 원본 전표의 전 줄을 읽기 전용으로 깔아 준다.
     · 어느 전표인지는 이 전표 줄 비고의 「매입 yyyy-mm-dd-번호 반품」 / 「반품 yyyy-mm-dd-번호 원위치」 글귀로 찾는다(저장 전·후 모두 같다).
     · 원본 줄은 /mangr/purchaseRtnSrc.do(거래처·기간)로 읽어 전표별로 거른다. 거래처+기간이 같으면 다시 안 읽는다(_rtRefCache).
     · 「이번」= 이 전표에서 그 원본 줄(같은 상품코드)을 되돌린 수량 · 「기반품/원위치」= DB 에 이미 저장된 수량(이 전표가 저장돼 있으면 이번 것도 포함) · 「남은」= 수량 − 기반품 − (저장 전이면 이번).
     · ✕ 로 닫으면 같은 원본 전표 조합인 동안 안 뜬다. 신규 전표(puNew)면 숨는다.
   ══════════════════════════════════════════════════════════════════════════ */
var _rtRefTimer=null, _rtRefReq=0, _rtRefCache={}, _rtRefClosed='';
function puRtnRefSoon(){ clearTimeout(_rtRefTimer); _rtRefTimer=setTimeout(puRtnRefRender, 350); }
function puRtnRefClose(){ _rtRefClosed=puRtnRefKeys().join('|'); puRtnRefRender(); }   /* 접기 — 한 줄 머리만 남는다 */
function puRtnRefOpen(){ _rtRefClosed=''; puRtnRefRender(); }                              /* 펼치기 */
function puRtnRefRefs(){ var refs={}, re=/^(매입|반품) ([0-9]{4}-[0-9]{2}-[0-9]{2})(?:-([0-9]{4}))?/;   /* 「매입 yyyy-mm-dd-번호」 · 「반품 yyyy-mm-dd-번호 원위치」 (번호 없는 꼴도 읽는다) */
  _rows.forEach(function(o){ if(!o.prodCd) return; var m=re.exec(String(o.remark||'').trim()); if(!m) return; var undo=(m[1]==='반품'); var k=m[1]+' '+m[2]+(m[3]?'-'+m[3]:'');
    if(!refs[k]) refs[k]={ key:k, dt:m[2], no:m[3]||'', undo:undo, lines:[] }; refs[k].lines.push(o); });
  return refs; }
function puRtnRefKeys(){ return Object.keys(puRtnRefRefs()).sort(); }
function puRtnRefRender(){
  var box=document.getElementById('puRtnRef'); if(!box) return;
  var refs=puRtnRefRefs(), keys=Object.keys(refs).sort();
  var cd=document.getElementById('puVenNm').dataset.cd||'';
  if(!keys.length || !cd){ box.style.display='none'; box.innerHTML=''; return; }
  if(_rtRefClosed===keys.join('|')){   /* 접힌 상태 — 한 줄 머리만, 누르면 펼친다 */
    box.innerHTML='<div class="rh fold" onclick="puRtnRefOpen()" title="눌러서 원본 전표 줄을 다시 봅니다">🔎 반품 대사 — '+keys.map(function(k){ return (refs[k].undo?'반품 ':'매입 ')+esc(refs[k].dt+(refs[k].no?'-'+refs[k].no:'')); }).join(' · ')+' <span style="margin-left:auto; color:#137a6c">▼ 펼치기</span></div>'; box.style.display=''; return; }
  var dts=keys.map(function(k){ return refs[k].dt; }).sort(), ck=cd+'|'+dts[0]+'|'+dts[dts.length-1], req=++_rtRefReq;
  var go=function(src){ if(req!==_rtRefReq) return; puRtnRefDraw(box, refs, keys, src); };
  if(_rtRefCache[ck]){ go(_rtRefCache[ck]); return; }
  post('/mangr/purchaseRtnSrc.do','vendorCd='+encodeURIComponent(cd)+'&fromDt='+encodeURIComponent(dts[0])+'&toDt='+encodeURIComponent(dts[dts.length-1]))
    .then(function(r){ return r.json(); }).then(function(j){ var src=(j&&j.data)||[]; _rtRefCache[ck]=src; go(src); }).catch(function(){});
}
function puRtnRefDraw(box, refs, keys, src){
  var saved=!!(_cur && _cur.purchSeq), h='';
  /* 원본 = 그 일자(번호가 있으면 그 전표)의 줄. 매입 참조면 매입 줄, 원위치 참조면 반품 줄. 같은 날 전표가 여럿이면 전표마다 표 하나 */
  var slips=[];
  keys.forEach(function(k){ var R=refs[k];
    var pool=src.filter(function(s){ return fmtDt(s.purchDt)===R.dt && (R.no ? String(s.purchNo)===R.no : true) && (R.undo ? isRtn(s.trxGb) : !isRtn(s.trxGb)); });
    var seen={}; pool.forEach(function(s){ var sk=fmtDt(s.purchDt)+'-'+s.purchNo; if(!seen[sk]){ seen[sk]=1; slips.push({ k:sk, R:R, lines:pool.filter(function(z){ return fmtDt(z.purchDt)+'-'+z.purchNo===sk; }) }); } }); });
  slips.forEach(function(S,si){ var R=S.R, k=S.k, lines=S.lines;
    var hit=0, body=lines.map(function(s,i){
      var mine=R.lines.filter(function(o){ return o.prodCd===s.prodCd; }), q=mine.reduce(function(a,o){ return a+n(o.qty); },0);
      var prior=n(R.undo ? s.undoQty : s.rtnQty), left=Math.max(0, n(s.qty)-prior-(saved?0:q)); if(q>0) hit++;
      return '<tr class="'+(q>0?'hit':'dim')+'"><td>'+(i+1)+'</td><td>'+esc(s.prodCd)+'</td><td class="txt" title="'+esc(s.prodNm)+'">'+esc(s.prodNm)+'</td><td>'+esc(s.spec)+'</td>'
        +'<td class="num">'+fmt(s.qty)+'</td><td class="num" style="color:#c0392b">'+(q>0?fmt(q):'')+'</td><td class="num">'+(prior?fmt(prior):'')+'</td><td class="num">'+fmt(left)+'</td><td class="txt" style="color:#5a6b7a">'+esc(s.remark)+'</td></tr>'; }).join('');
    h+='<div class="rh">🔎 '+(R.undo?'원위치 대사 — 반품 전표':'반품 대사 — 매입 전표')+' <span style="color:#137a6c">'+esc(k)+'</span> <span style="font-weight:400; color:#5a6b7a">'+lines.length+'줄 중 '+hit+'줄 '+(R.undo?'원위치':'반품')+'</span>'
      +(si===0?'<span class="x" title="접기 — 한 줄로 줄입니다. 다시 누르면 펼칩니다" onclick="puRtnRefClose()">▲ 접기</span>':'')+'</div>'
      +'<table><thead><tr><th style="width:36px">No</th><th style="width:100px">상품코드</th><th>품명</th><th style="width:110px">규격</th><th style="width:70px">'+(R.undo?'반품수량':'매입수량')+'</th><th style="width:70px" title="이 전표에서 되돌린 수량">이번</th><th style="width:70px" title="DB 에 이미 저장된 '+(R.undo?'원위치':'반품')+' 수량'+(saved?'(이 전표 포함)':'')+'">'+(R.undo?'기원위치':'기반품')+'</th><th style="width:70px" title="아직 되돌리지 않은 수량">남은</th><th style="width:220px">원본 비고</th></tr></thead><tbody>'+body+'</tbody></table>'; });
  if(!h){ box.style.display='none'; box.innerHTML=''; return; }
  box.innerHTML=h+'<div class="cap">원본 전표는 그대로 있습니다(읽기 전용) — 붉은 줄이 이 전표로 되돌린 줄, 흐린 줄은 안 건드린 줄입니다.</div>'; box.style.display='';
}

/* ══════════════════════════════════════════════════════════════════════════
   ↩ 매입분 반품 (2026-10-16 사용자 「매입한 내역을 불러와서 해당 제품만 클릭하고 반품 수량만 입력한 후 날짜를 반품하는 날짜로 등록」)
     · 원천 = /mangr/purchaseRtnSrc.do — 이 전표 거래처에서 기간(매입일자) 안에 «매입»한 줄. 반품·불량반품 줄은 안 나온다.
     · 담기 = 발주분(puPoApply)과 같은 길 : emptyRow → 값 채움 → puCalcRow → _rows. 수량은 양수, 반품은 trxGb 로만(화면 규칙).
     · 반품 수량 = 매입 수량으로 채워 두고 고친다(일부 반품). 0 이면 못 담는다.
     · 비고 = 「매입 2026-10-15-0001 반품」(+ 그때 비고). 전표 메모가 비어 있으면 「매입 2026-10-15 분 반품」을 넣는다 — 어느 매입을 되돌린 것인지 남긴다.
     · 구분 = 반품 / (회사 설정 badRtn 이면) 불량반품. 둘 다 재고에서 빠지고 매입액이 준다(저장 서비스가 같게 다룬다).
     · 담으면 «별도 반품 전표» : 매입 전표는 그대로 두고 같은 거래처의 새 전표(일자 = 창의 반품 일자, 기본 오늘)에 담는다
       (2026-10-16 저녁 사용자 「기본 매입은 그대로 두고 반품으로 선택한 내용 반품으로 별도 처리 … 반품 전표 별도 발행」 — 낮의 「아래에 이어 담기」를 뒤집은 것).
   ══════════════════════════════════════════════════════════════════════════ */
var _rt=[], _rtPick=[], _rtCur=null, _rtUndo=false;   /* _rtUndo = 「↪ 반품 원위치」로 연 창 — 반품 줄만 보이고 전부 체크해 둔다 */   /* _rtCur = 창을 열 때 불러와 있던 저장 전표 {purchSeq, slip:'yyyy-mm-dd-번호', dt:'yyyy-mm-dd'} — 그 전표 줄만 기본으로 보이고, 담을 때 새 반품 전표를 만든다 */
function rtYmd(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
/* ↪ 반품 원위치 (2026-10-16 사용자 「반품했다가 원위치도 구현해줘」) — 같은 창을 «반품 줄만» 모드로 연다.
     불러온 전표가 반품 전표면 그 전표의 반품 줄이 전부 체크된 채 열린다. 확인하면 반품 전표는 그대로 두고 새 전표(매입, 비고 「반품 일자-번호 원위치」)가 열린다 —
     저장하면 재고가 다시 늘고 매입액이 돌아온다. 원위치한 만큼은 다시 반품할 수 있다(기반품에서 뺀다). */
function puRtnUndoOpen(){ _rtUndo=true; puRtnOpen(); }
function puRtnOpen(){
  var cd=document.getElementById('puVenNm').dataset.cd||'';
  if(!cd){ _rtUndo=false; swErr('먼저 <b>거래처</b>를 고르세요 — 그 거래처에서 산 줄을 불러옵니다.'); return; }
  document.getElementById('rtHd').innerHTML = _rtUndo
    ? '↪ 반품 원위치 — <span id="rtVen" style="color:#1b5e9e"></span> 에 반품했던 줄을 다시 <b>매입</b>으로 되돌리기 <small style="font-weight:400; color:#5a6b7a; margin-left:6px">반품 전표는 그대로 두고 새 전표(매입)로 담깁니다</small>'
    : '↩ 매입분 반품 — <span id="rtVen" style="color:#137a6c"></span> 의 매입·반품 줄을 불러와 반대로 담기 <small style="font-weight:400; color:#5a6b7a; margin-left:6px">매입 줄 → 반품 · 반품 줄 → 매입(원위치)</small>';
  _rtPick=[]; document.getElementById('rtQ').value=''; document.getElementById('rtAll').checked=false;
  document.getElementById('rtDt').value=rtYmd(new Date());   /* 반품 일자 = 시스템 날짜 — 바꿀 수 있다 */
  document.getElementById('rtDtLab').textContent=_rtUndo?'원위치 일자':'반품 일자'; document.getElementById('rtDtLab').style.color=_rtUndo?'#1b5e9e':'#c0392b'; document.getElementById('rtDt').style.borderColor=_rtUndo?'#1b5e9e':'#c0392b';
  document.getElementById('rtOk').textContent=_rtUndo?'확인 — 원위치 전표로 담기':'확인 — 반품 전표로 담기';
  document.getElementById('rtSlip').innerHTML='<option value="">전체</option>'; document.getElementById('rtOnlyPick').checked=false; document.getElementById('rtKind').value=_rtUndo?'R':'';
  /* 아래 목록에서 눌러 불러온 전표가 있으면 «그 전표» (2026-10-16 사용자 「일단 선택한 건만」) — 기간이 그 날짜를 품게 넓힌다 */
  _rtCur = (_cur && _cur.purchSeq) ? { purchSeq:_cur.purchSeq, slip:fmtDt(_cur.purchDt)+'-'+_cur.purchNo, dt:fmtDt(_cur.purchDt) } : null;
  if(!document.getElementById('rtFr').value){ var t=new Date(), a=new Date(t.getFullYear(), t.getMonth()-3, t.getDate());
    document.getElementById('rtFr').value=rtYmd(a); document.getElementById('rtTo').value=rtYmd(t); }
  if(_rtCur && _rtCur.dt){ if(_rtCur.dt<document.getElementById('rtFr').value) document.getElementById('rtFr').value=_rtCur.dt; if(_rtCur.dt>document.getElementById('rtTo').value) document.getElementById('rtTo').value=_rtCur.dt; }
  var gb=document.getElementById('rtGb');
  gb.innerHTML='<option selected>반품</option>'+(BAD_RTN?'<option>불량반품</option>':'');   /* 기본 = 반품 (2026-10-16 사용자 「기본은 … 구분 반품으로」). 불량반품은 쓰는 회사에만 보인다 */
  document.getElementById('rtVen').textContent=document.getElementById('puVenNm').value||'';
  document.getElementById('puRtnPop').classList.add('on'); puRtnLoad();
}
function puRtnClose(){ document.getElementById('puRtnPop').classList.remove('on'); _rtUndo=false; }
function puRtnLoad(){
  var cd=document.getElementById('puVenNm').dataset.cd||'', fr=document.getElementById('rtFr').value, to=document.getElementById('rtTo').value;
  if(!fr||!to){ swErr('매입일자 기간을 넣으세요.'); return; }
  if(fr>to){ swErr('시작일이 끝일보다 늦습니다.'); return; }
  document.getElementById('rtBody').innerHTML='<tr><td colspan="12" class="pu-msg">불러오는 중…</td></tr>';
  post('/mangr/purchaseRtnSrc.do','vendorCd='+encodeURIComponent(cd)+'&fromDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)).then(function(r){ return r.json(); })
    .then(function(j){ if(j&&j.error) throw new Error(j.error);
      _rt=((j&&j.data)||[]).map(function(o){ o.id=String(o.dtlSeq); o.isR=isRtn(o.trxGb); o.left=Math.max(0, n(o.qty)-n(o.isR ? o.undoQty : o.rtnQty)); o.rtQty=o.left; o.slip=fmtDt(o.purchDt)+'-'+o.purchNo; return o; }); _rtPick=[];
      /* 매입 전표 목록 — 최근 전표부터(조회 순서 그대로), 줄 수 표시 */
      var seen={}, opts='<option value="">전체 ('+_rt.length+'줄)</option>';
      _rt.forEach(function(o){ if(seen[o.slip]) { seen[o.slip]++; return; } seen[o.slip]=1; });
      Object.keys(seen).forEach(function(k){ opts+='<option value="'+esc(k)+'">'+esc(k)+' ('+seen[k]+'줄)</option>'; });
      document.getElementById('rtSlip').innerHTML=opts;
      /* 기본 = 가장 최근 전표 하나만 (2026-10-16 사용자 「기본은 선택한 건만」) — 전체를 보려면 「전체」를 고른다 */
      var firstSlip=(_rtCur && seen[_rtCur.slip]) ? _rtCur.slip : (Object.keys(seen)[0]||'');
      if(_rtUndo){ /* 원위치 모드 : 불러온 전표에 반품 줄이 없으면 가장 최근 «반품 줄이 있는» 전표 */
        var hasR=function(k){ return _rt.some(function(o){ return o.slip===k && o.isR && o.left>0; }); };
        if(!hasR(firstSlip)) firstSlip=Object.keys(seen).filter(hasR)[0]||'';
        /* 없으면 토스트 없이 목록의 빈 줄 안내로 (2026-10-16 메시지 지양) */ }
      document.getElementById('rtSlip').value=firstSlip;
      if(_rtUndo) puRtnAll(true); else puRtnRender(); })
    .catch(function(e){ document.getElementById('rtBody').innerHTML='<tr><td colspan="12" class="pu-msg" style="color:#c0392b">조회 오류 — '+esc(e.message)+'</td></tr>'; });
}
function puRtnFiltered(){ var q=(document.getElementById('rtQ').value||'').toLowerCase(), slip=document.getElementById('rtSlip').value||'', only=document.getElementById('rtOnlyPick').checked;
  var kind=document.getElementById('rtKind').value||'';
  return _rt.filter(function(o){ if(kind==='P' && o.isR) return false; if(kind==='R' && !o.isR) return false; if(slip && o.slip!==slip) return false; if(only && _rtPick.indexOf(o.id)<0) return false; if(!q) return true; return [fmtDt(o.purchDt)+'-'+o.purchNo, o.purchNo, o.prodCd, o.prodNm, o.spec, o.remark].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; }); }); }
function puRtnRender(){ var l=puRtnFiltered();
  document.getElementById('rtCnt').textContent=l.length+'줄'+(l.length!==_rt.length?' (전체 '+_rt.length+'줄 중)':'');
  document.getElementById('rtBody').innerHTML = l.length ? l.map(function(o){ var id=o.id, k=_rtPick.indexOf(id), done=(o.left<=0);
    return '<tr class="pick"'+(done?' style="opacity:.5" title="'+(o.isR?'이미 전량 원위치한 반품 줄':'이 창으로 이미 전량 반품한 줄')+'"':(o.isR?' style="color:#c0392b"':''))+' onclick="'+(done?'':'puRtnPick(\''+id+'\')')+'">'
      +'<td>'+(done?'<span style="color:#8a98a8;font-size:12px">'+(o.isR?'원위치 완료':'반품 완료')+'</span>':(k>=0?'<b style="color:#137a6c">'+(k+1)+'</b>':'<input type="checkbox" onclick="event.stopPropagation();puRtnPick(\''+id+'\')">'))+'</td>'
      +'<td style="white-space:nowrap; color:#137a6c; text-decoration:underline; cursor:pointer" title="이 전표의 줄만 보기" onclick="event.stopPropagation(); puRtnSlip(\''+esc(o.slip)+'\')">'+esc(o.slip)+'</td>'
      +'<td>'+(o.isR?'<b style="color:#c0392b">'+esc(o.trxGb)+'</b>':'매입')+'</td>'
      +'<td>'+esc(o.prodCd)+'</td><td class="txt" style="text-align:left">'+esc(o.prodNm)+'</td><td>'+esc(o.spec)+'</td>'
      +'<td class="num">'+fmt(o.packQty||1)+'</td><td class="num">'+fmtP(o.unitPrice)+'</td>'
      +'<td class="num" title="BOX '+fmt(o.boxQty)+' · EA '+fmt(o.eaQty)+'">'+fmt(o.qty)+'</td>'
      +'<td class="num" style="color:#c0392b">'+(o.isR?(n(o.undoQty)?'<span style="color:#1b5e9e" title="이미 원위치한 수량">원위치 '+fmt(o.undoQty)+'</span>':''):(n(o.rtnQty)?fmt(o.rtnQty):''))+'</td>'
      +'<td class="txt" style="text-align:left; font-size:12px; color:#5a6b7a">'+esc(o.remark)+'</td>'
      +'<td><input value="'+fmt(o.rtQty)+'" style="width:80px;text-align:right'+(o.rtQty>n(o.left)?'; color:#c0392b; border-color:#e3b0a9; font-weight:700':'')+'"'+(o.rtQty>n(o.left)?' title="'+(o.isR?'반품 수량':'남은 수량')+' '+fmt(o.left)+' 보다 많습니다"':'')+' onclick="event.stopPropagation()" onchange="puRtnQty(\''+id+'\',this.value)"'+(done?' disabled':'')+' title="'+(o.isR?'매입(원위치)으로 담을 수량':'반품으로 담을 수량')+'"></td></tr>'; }).join('')
    : '<tr><td colspan="12" class="pu-msg">'+(_rt.length?'조건에 맞는 줄이 없습니다 — 매입 전표를 「전체」로 하거나 「체크한 줄만」을 끄세요.':(_rtUndo?'이 기간에 원위치할 반품 줄이 없습니다 — 매입일자 기간을 넓혀 보세요.':'이 기간에 이 거래처에서 매입한 줄이 없습니다 — 매입일자 기간을 넓혀 보세요.'))+'</td></tr>';
  var el=document.getElementById('rtPickInfo'); el.textContent=_rtPick.length?('선택 '+_rtPick.length+'줄'):''; }
/* 매입 칸 클릭 — 그 전표로 좁히기. 같은 전표를 다시 누르면 전체로 */
function puRtnSlip(k){ var s=document.getElementById('rtSlip'); s.value=(s.value===k?'':k); puRtnRender(); }
function puRtnQty(id,v){ var o=_rt.filter(function(x){ return x.id===id; })[0]; if(!o) return;
  o.rtQty=Math.abs(n(v)); if(o.rtQty>0 && _rtPick.indexOf(id)<0) _rtPick.push(id);   // 수량을 치면 고른 것으로 본다
  /* 남은 수량보다 많아도 토스트는 띄우지 않는다 (2026-10-16 사용자 「아직 저장이 아니라 메시지 될 수 있으면 지양」) — 수량 칸을 붉게만 (puRtnRender) */
  puRtnRender(); }
function puRtnPick(id){ var k=_rtPick.indexOf(id); if(k>=0) _rtPick.splice(k,1); else _rtPick.push(id); puRtnRender(); }
function puRtnAll(on){ _rtPick = on ? puRtnFiltered().filter(function(o){ return o.left>0; }).map(function(o){ return o.id; }) : []; document.getElementById('rtAll').checked=!!on; puRtnRender(); }
function puRtnApply(){
  if(!_rtPick.length){ swErr('담을 줄을 체크하세요.'); return; }
  var picked=_rtPick.map(function(id){ return _rt.filter(function(x){ return x.id===id; })[0]; }).filter(Boolean);
  var zero=picked.filter(function(o){ return !(o.rtQty>0); });
  if(zero.length){ swErr('담을 수량이 0 인 줄이 '+zero.length+'개 있습니다 — 수량을 넣거나 체크를 푸세요.'); return; }
  var gb=document.getElementById('rtGb').value||'반품', rtDt=document.getElementById('rtDt').value;
  if(!rtDt){ swErr('<b>반품 일자</b>를 넣으세요.'); return; }
  var early=picked.filter(function(o){ return fmtDt(o.purchDt)>rtDt; });
  if(early.length){ swErr('반품 일자('+rtDt+')가 매입 일자('+fmtDt(early[0].purchDt)+')보다 앞섭니다 — 반품 일자를 확인하세요.'); return; }
  /* 지금 화면에 «저장 안 한» 입력 줄이 있으면 새 전표로 바꾸기 전에 묻는다(사라지므로). 불러온 저장 전표는 그대로 남으니 안 묻는다 */
  var unsaved=(!_cur) ? _rows.filter(function(o){ return o.prodCd; }).length : 0;
  if(unsaved){ swConfirm('지금 입력 중인 줄이 <b>'+unsaved+'개</b> 있습니다(저장 안 됨).<br>새 반품 전표로 바꾸면 그 줄은 사라집니다 — 계속할까요?', '', '새 반품 전표로').then(function(ok){ if(ok) puRtnApplyGo(picked, gb, rtDt); }); return; }
  puRtnApplyGo(picked, gb, rtDt);
}
/* 실제 담기 — «별도 반품 전표» (2026-10-16 사용자 「기본 매입은 그대로 두고 반품으로 선택한 내용 반품으로 별도 처리 … 반품 전표 별도 발행」)
     불러와 있던 매입 전표는 손대지 않는다. 같은 거래처로 새 전표를 열고(일자 = 창의 반품 일자) 거기에 담는다. 저장하면 그 반품 전표가 따로 생긴다. */
function puRtnApplyGo(picked, gb, rtDt){
  var fromCur=(_cur && _cur.purchSeq) ? fmtDt(_cur.purchDt)+'-'+_cur.purchNo : '';
  var cd=document.getElementById('puVenNm').dataset.cd||'';
  puNew(); if(cd) puVenPick(cd); _rtRefClosed='';
  document.getElementById('puDt').value=rtDt; puNextNo();
  var rows=[], added=0, dts={}, nR=0, nP=0;
  picked.forEach(function(s){ var o=emptyRow();
    o.prodSeq=s.prodSeq; o.prodCd=s.prodCd; o.prodNm=s.prodNm; o.spec=s.spec||''; o.packQty=n(s.packQty)||1; o.taxGb=s.taxGb||'과세'; o.unitPrice=n(s.unitPrice);
    /* 반대로 : 매입 줄 → 반품(구분 선택값) · 반품 줄 → 매입(원위치) (2026-10-16) — 비고 꼴은 매퍼 selectPurchaseRtnSrc 가 기반품·원위치 수량을 세는 데 쓴다. 바꾸면 거기도 같이 */
    o.trxGb = s.isR ? '매입' : gb; if(s.isR) nP++; else nR++;
    var pk=o.packQty, q=n(s.rtQty); o.boxQty=Math.floor(q/pk); o.eaQty=q-o.boxQty*pk;
    /* 비고 = 「매입 2026-10-15-0006」 / 「반품 2026-10-16-0003 원위치」 — 일자-번호만 (2026-10-16 사용자 「'매입 2026-10-16' 표시만」 → 「전표 번호가 적어줘」).
         「반품」 글자·원래 비고는 안 붙인다 — 원래 비고는 대사 패널의 «원본 비고»로 본다. 이 꼴을 매퍼(selectPurchaseRtnSrc·selectPurchaseList)가 읽으니 바꾸면 거기도 */
    o.remark=(s.isR ? '반품 '+fmtDt(s.purchDt)+'-'+s.purchNo+' 원위치' : '매입 '+fmtDt(s.purchDt)+'-'+s.purchNo);
    dts[fmtDt(s.purchDt)+'-'+s.purchNo]=1;
    puCalcRow(o); rows.push(o); added++; });
  rows.push(emptyRow()); _rows=rows; _pShown=_rows.length; puRender(); puRtnClose();
  var memo=document.getElementById('puRemark');
  if(memo && !String(memo.value||'').trim()) memo.value=(nR&&!nP ? '매입 '+Object.keys(dts).sort().join(', ')+' 분 반품' : (nP&&!nR ? '반품 '+Object.keys(dts).sort().join(', ')+' 분 원위치(재매입)' : '매입 '+Object.keys(dts).sort().join(', ')+' 분 반품·반품 원위치'));
  /* 담은 뒤 안내 토스트는 없앴다 (2026-10-16 사용자 「매입분 반품 시 메시지 제거」) — 대사 패널과 전표 머리(일자·신규 전표)가 이미 보여 준다 */
}

/* ══════════════════════════════════════════════════════════════════════════
   🖨 거래명세서 (2026-10-16 「매입등록에서 반품 등록에 대하여 거래명세서 인쇄 — 판매등록 거래명세서와 동일, 안 내용만 조금 다름」)
     · 양식 = 판매등록과 같은 공용 파일 asset/js/stmt-sheet.js (konetStmt.doc). O.kind='purch' 로 라벨만 바뀐다 : 매입액 · 지급 · 순매입액 · (공급받는자 보관용).
     · 자리 바꿈은 여기서 : D.ven·D.venNm = «우리 회사»(공급받는자, 회사 정보 수정 /user/compInfoGet.do) · S = «거래처»(공급자, 거래처 마스터 _vendors).
       계좌 = 거래처 계좌(S.bank) — D.ven 에 bankAcct 를 안 넣어 우리 계좌가 끼어들지 않게 한다.
     · 메모 = 전표 메모(puRemark) · 반품 줄은 양식이 알아서 빨간 [반품]·음수로 찍는다 · 저장 여부와 무관하게 화면 그대로.
   ══════════════════════════════════════════════════════════════════════════ */
var _supMst=null;
function puPrtSupLoad(){ if(_supMst) return Promise.resolve(_supMst);
  return post('/user/compInfoGet.do','').then(function(r){ return r.json(); }).then(function(j){ _supMst=(j&&j.info)||{}; return _supMst; }).catch(function(){ _supMst={}; return _supMst; }); }
function puPrtOpen(){
  if(!_rows.filter(function(o){ return o.prodCd; }).length){ swErr('인쇄할 명세 줄이 없습니다.'); return; }
  if(!(document.getElementById('puVenNm').dataset.cd||'')){ swErr('거래처를 고르세요.'); return; }
  var P=(window.konetSet && konetSet.prt)||{};
  document.getElementById('prtMode').value=P.mode||'both';
  document.getElementById('prtVat').checked=(P.vat==='Y'); document.getElementById('prtBal').checked=(P.bal==='Y');
  var hasRtn=_rows.some(function(o){ return o.prodCd && isRtn(o.trxGb); });
  document.getElementById('prtRtn').checked=hasRtn;   /* 반품 줄이 있으면 반품액 줄 */
  document.getElementById('prtOnlyRtn').checked=hasRtn;   /* 사용자 「반품 목록만 찍을 수 있어야」(2026-10-16) — 반품 줄이 있으면 반품만 찍는 것이 기본 */
  document.getElementById('puPrtPop').classList.add('on'); puPrtSupLoad();
}
function puPrtClose(){ document.getElementById('puPrtPop').classList.remove('on'); }
/* ══ 📄 원본보기 (2026-12-17 사용자 「창고 이동하다보면 원 매입전표 보기가 복잡함 — 원본보기 기능 추가」) ══
     · 화면 줄(_rows)을 품목당 한 줄로 합쳐 «창고를 나누기 전 매입전표» 모양으로 보여 준다 — 합치는 기준은 거래명세서(puPrtMerge)와 같다
       (상품·거래구분·단가·입수·발주 연결·비고·행사·규격이 같고 들어가는 창고만 다른 줄). 수량·금액은 더한 값(다시 계산 안 함 — 전표 합계와 1원도 안 어긋나게).
     · 줄 끝 「창고」 = 그 품목이 들어간 창고별 수량(전표 창고가 앞). 나뉜 줄이면 「(n줄 합침)」.
     · 보기 전용 — 전표·줄은 그대로다(저장 안 한 고침도 지금 화면 그대로 보인다). 인쇄는 새 창(셸 iframe 이라). */
function puOrigRows(){
  var h=puWhCd(), rows=_rows.filter(function(o){ return o && o.prodCd; });
  var key=function(o){ return [o.prodCd, o.trxGb||'', n(o.unitPrice), n(o.packQty)||1, o.poDtlSeq||'', o.remark||'', o.eventYn||'N', o.spec||''].join('\u0001'); };
  var g={}, ord=[]; rows.forEach(function(o){ var k=key(o); if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(o); });
  return ord.map(function(k){ var l=g[k], o=l[0], m={}; Object.keys(o).forEach(function(p){ m[p]=o[p]; });
    var wq={}, wo=[];
    l.forEach(function(x){ var c=(x.whCd ? String(x.whCd) : '')||h; if(wq[c]==null){ wq[c]=0; wo.push(c); } wq[c]+=n(x.qty); });
    if(l.length > 1){
      ['boxQty','eaQty','qty','amt','dcAmt','supplyAmt','vatAmt','totAmt','serviceQty'].forEach(function(p){ var v=0; l.forEach(function(x){ v+=n(x[p]); }); m[p]=Math.round(v*1000)/1000; });
      var pk=n(m.packQty)||1; if(pk>1 && m.eaQty>=pk){ var up=Math.floor(m.eaQty/pk); m.boxQty+=up; m.eaQty=Math.round((m.eaQty-up*pk)*1000)/1000; } }
    wo.sort(function(a,b){ return (b===h?1:0)-(a===h?1:0); });
    m._lines=l.length; m._parts=wo.map(function(c){ return { lab:puLwLab(c)||'기본창고', q:Math.round(wq[c]*1000)/1000, head:c===h }; });
    return m; });
}
function puOrigTable(rows, forPrint){
  var t=puPrtCalc(rows), th='<tr><th>No</th><th>상품코드</th><th>품명</th><th>규격</th><th>거래구분</th><th>BOX</th><th>EA</th><th>합계수량</th><th>단가</th><th>금액</th><th>DC</th><th>공급가</th><th>부가세</th><th>매입금액</th><th>서비스</th><th>창고</th></tr>';
  var td=function(v, cls){ return '<td class="r'+(cls?' '+cls:'')+'">'+v+'</td>'; };
  var body=rows.map(function(o,i){ var sg=isRtn(o.trxGb)?-1:1, neg=sg<0?' style="color:#c0392b"':'';
    var wh=o._parts.map(function(p){ return '<span style="white-space:nowrap;'+(p.head?'':'color:#8a5a00;font-weight:700')+'">'+esc(p.lab)+' '+fmtQ(p.q)+'</span>'; }).join(' · ')
      +(o._lines>1 ? ' <span style="color:#7a8896;font-size:11px">('+o._lines+'줄 합침)</span>' : '');
    return '<tr'+neg+'><td style="text-align:center">'+(i+1)+'</td><td>'+esc(o.prodCd)+'</td><td style="text-align:left">'+esc(o.prodNm||'')+'</td><td style="text-align:left">'+esc(o.spec||'')+'</td><td style="text-align:center">'+esc(o.trxGb||'')+'</td>'
      +td(fmtQ(o.boxQty))+td(fmtQ(o.eaQty))+td(fmtQ(o.qty),'b')+td(fmt(o.unitPrice))+td(fmt(o.amt))+td(fmt(o.dcAmt))+td(fmt(o.supplyAmt))+td(fmt(o.vatAmt))+td(fmt(o.totAmt),'b')+td(fmtQ(o.serviceQty))
      +'<td style="text-align:left">'+wh+'</td></tr>'; }).join('');
  var tot='<tr class="tot"><td colspan="5" style="text-align:center">합 계 ('+rows.length+'품목)</td>'+td(fmtQ(t.box))+td(fmtQ(t.ea))+td(fmtQ(t.qty))+'<td></td>'+td(fmt(t.amt))+td(fmt(t.dc))+td(fmt(t.sup))+td(fmt(t.vat))+td(fmt(t.tot))+td(fmtQ(t.svc))+'<td></td></tr>';
  return '<table class="pu-orig"><thead>'+th+'</thead><tbody>'+body+'</tbody><tfoot>'+tot+'</tfoot></table>';
}
function puOrigHeadTxt(){ return document.getElementById('puDt').value+' · 전표 '+(document.getElementById('puNo').value||'(새 전표)')+' · '+(document.getElementById('puVenNm').value||'거래처 없음')+' · 담당 '+(document.getElementById('puMgrNm').value||'-')+' · 전표 창고 '+(puWhNmTxt()||'-'); }
/* ★원본보기 = 위 표 자체를 바꾼다 (같은 날 사용자 「상단자체를 원본보기 체크로 보기하면 안될까요」 — 처음엔 따로 뜨는 창이었다)
     · [입수량]규격 머리의 「원본보기」 체크 → _origOn · puRender 가 첫머리에서 puOrigGridRender 로 넘어간다.
     · 칸은 편집 표와 같은 19칸(머리·합계 줄 그대로) — 다만 입력칸·행 단추가 없는 글자뿐. 줄 끝 「창고」 = 창고별 수량.
     · 상품이 하나도 없으면(신규 전표 등) 저절로 풀고 편집 표로 — 빈 표에서 입력할 길이 없어지면 안 된다. */
var _origOn=false;
function puOrigToggle(on){ _origOn=!!on; var c=document.getElementById('puOrigCk'); if(c) c.checked=_origOn; puRender(); }
function puOrigGridRender(){
  var rows=puOrigRows();
  if(!rows.length){ _origOn=false; var c=document.getElementById('puOrigCk'); if(c) c.checked=false; return false; }
  var lines=_rows.filter(function(o){ return o && o.prodCd; }).length, merged=rows.filter(function(o){ return o._lines>1; }).length;
  var h='<tr class="orignote"><td colspan="19">📄 <b>원본보기</b> — 화면 '+lines+'줄 → <b>'+rows.length+'품목</b>'+(merged ? ' (창고로 나뉜 '+merged+'품목을 한 줄로 합침)' : ' (나뉜 줄 없음)')
    +' · 보기 전용입니다 — 고치려면 <span class="lnk" onclick="puOrigToggle(false)">원본보기 끄기</span> · <span class="lnk" onclick="puOrigPrint()">🖨 인쇄</span></td></tr>';
  rows.forEach(function(o,i){ var sg=isRtn(o.trxGb)?-1:1;
    var wh=o._parts.map(function(p){ return '<span style="white-space:nowrap;'+(p.head?'':'color:#8a5a00;font-weight:700')+'">'+esc(p.lab)+' '+fmtQ(p.q*sg)+'</span>'; }).join(' · ');
    h+='<tr class="orig'+(sg<0?' ret':'')+'"><td class="no">'+(i+1)+'</td><td class="txt" style="color:#7a8896;font-size:11.5px;text-align:center">'+(o._lines>1 ? o._lines+'줄 합침' : '')+'</td>'
      +'<td class="txt" data-ppc="'+esc(o.prodCd)+'">'+(window.ppvThumb?window.ppvThumb(o.prodCd):'')+esc(o.prodCd)+'</td><td class="txt">'+esc(o.prodNm||'')+'</td><td class="txt">'+(o.packQty?'['+fmt(o.packQty)+']':'')+esc(o.spec||'')+'</td>'
      +'<td class="num">'+fmtQ(n(o.boxQty)*sg)+'</td><td class="num">'+fmtQ(n(o.eaQty)*sg)+'</td><td class="num" style="font-weight:800">'+fmtQ(n(o.qty)*sg)+'</td>'
      +'<td class="num">'+fmtP(o.unitPrice)+'</td><td class="num">'+fmt(n(o.amt)*sg)+'</td><td class="num">'+fmtP(o.dcAmt)+'</td>'
      +'<td class="num">'+fmt(n(o.supplyAmt)*sg)+'</td><td class="num">'+fmt(n(o.vatAmt)*sg)+'</td><td class="num" style="font-weight:800">'+fmt(n(o.totAmt)*sg)+'</td><td class="num">'+fmtQ(n(o.serviceQty)*sg)+'</td>'
      +'<td class="txt">'+esc(o.remark||'')+'</td><td style="text-align:center">'+(o.eventYn==='Y'?'✔':'')+'</td><td style="text-align:center">'+esc(o.trxGb||'')+'</td><td class="txt">'+wh+'</td></tr>'; });
  document.getElementById('puBody').innerHTML=h;
  var pg=document.getElementById('puGridPager'); if(pg) pg.innerHTML='';
  puLwSumRender(); puCalc();
  return true;
}
function puOrigPrint(){
  var rows=puOrigRows(); if(!rows.length) return;
  var w=window.open('', '_blank'); if(!w){ _alertBox('팝업이 막혀 있습니다 — 이 사이트의 팝업을 허용해 주세요.',{icon:'⚠️'}); return; }
  w.document.open(); w.document.write('<!DOCTYPE html><html><head><meta charset="UTF-8"><title>원본 매입전표</title><style>'
    +'@page{ size:A4 landscape; margin:10mm; } body{ font-family:"맑은 고딕","Malgun Gothic",sans-serif; font-size:11px; color:#111; }'
    +'h2{ margin:0 0 4px; font-size:17px; } .hd{ margin-bottom:8px; color:#333; } table{ width:100%; border-collapse:collapse; }'
    +'th,td{ border:1px solid #444; padding:3px 5px; } th{ background:#d9edf7; } td.r{ text-align:right; } td.b{ font-weight:700; } tfoot td{ background:#fcf8e3; font-weight:700; }'
    +'</style></head><body><h2>원본 매입전표</h2><div class="hd">'+esc(puOrigHeadTxt())+'</div>'+puOrigTable(rows, true)
    +(document.getElementById('puRemark').value ? '<div style="margin-top:6px">메모 : '+esc(document.getElementById('puRemark').value)+'</div>' : '')
    +'</body></html>');
  w.document.close(); setTimeout(function(){ try{ w.focus(); w.print(); }catch(e){} }, 300);
}
/* 찍을 줄 — 「반품 줄만」이면 반품·불량반품 줄만. 합계는 그 줄들로 다시 센다(puCalc 는 전표 전체라서) */
function puPrtRows(){ var only=document.getElementById('prtOnlyRtn').checked;
  return puPrtMerge(_rows.filter(function(o){ return o.prodCd && (!only || isRtn(o.trxGb)); })); }
/* ★창고 때문에 나뉜 줄은 거래명세서에서 «한 줄로 합친다» (2026-12-16 사용자 「거래명세서 표는 합쳐서 나와야 함」) — 창고 나눔은 우리 안의 일이고, 거래처와 주고받는 종이는 품목당 한 줄이어야 한다.
     · 합치는 줄 = 상품·거래구분·단가·입수·발주 연결·비고·행사가 모두 같고 «들어가는 창고가 서로 다른» 줄들(=줄 창고로 나눈 줄). 창고가 같은 줄끼리는 안 합친다(일부러 두 줄로 적은 전표는 종전대로).
     · 합친 줄 = 첫 줄 자리에, 수량·금액·DC·공급가·부가세·매입금액·서비스는 «더한 값»(다시 계산하지 않는다 — 전표 합계와 1원도 안 어긋나게). 낱개가 입수를 넘으면 상자로 올린다(4상자 5개 + 7개 → 5상자).
     · 화면의 줄(_rows)은 안 건드린다(복사본). 줄 창고 칸을 안 쓰는 회사·전표는 그대로 통과. */
function puPrtMerge(rows){
  if(!puLwOn() || rows.length < 2) return rows;
  var h=puWhCd(), key=function(o){ return [o.prodCd, o.trxGb||'', n(o.unitPrice), n(o.packQty)||1, o.poDtlSeq||'', o.remark||'', o.eventYn||'N', o.spec||''].join('\u0001'); };
  var g={}; rows.forEach(function(o){ var k=key(o); (g[k]=g[k]||[]).push(o); });
  var out=[], done={};
  rows.forEach(function(o){ var k=key(o), l=g[k];
    if(done[k]) return;
    var whs={}; l.forEach(function(x){ whs[puLwOf(x)||h]=1; });
    if(l.length < 2 || Object.keys(whs).length < 2){ out.push(o); return; }   /* 창고가 안 갈린 묶음 — 줄 그대로(뒤 줄도 제 자리에서 그대로 나간다) */
    done[k]=1;
    var m={}; Object.keys(o).forEach(function(p){ m[p]=o[p]; }); m.whCd=null;
    ['boxQty','eaQty','qty','amt','dcAmt','supplyAmt','vatAmt','totAmt','serviceQty'].forEach(function(p){ var v=0; l.forEach(function(x){ v+=n(x[p]); }); m[p]=Math.round(v*1000)/1000; });
    var pk=n(m.packQty)||1; if(pk>1 && m.eaQty>=pk){ var up=Math.floor(m.eaQty/pk); m.boxQty+=up; m.eaQty=Math.round((m.eaQty-up*pk)*1000)/1000; }
    out.push(m);
  });
  return out;
}
function puPrtCalc(rows){ var t={ box:0, ea:0, qty:0, amt:0, dc:0, sup:0, vat:0, tot:0, svc:0 };
  rows.forEach(function(o){ var sg=isRtn(o.trxGb)?-1:1;
    t.box+=sg*n(o.boxQty); t.ea+=sg*n(o.eaQty); t.qty+=sg*n(o.qty); t.amt+=sg*n(o.amt); t.dc+=sg*n(o.dcAmt);
    t.sup+=sg*n(o.supplyAmt); t.vat+=sg*n(o.vatAmt); t.tot+=sg*n(o.totAmt); t.svc+=sg*n(o.serviceQty); });
  return t; }
function puPrtData(){
  var rows=puPrtRows(), t=puPrtCalc(rows), c=_supMst||{};
  var pay=n(document.getElementById('puPayAmt').value), dc=n(document.getElementById('puDcAmt').value);
  var before=n(document.getElementById('puBalNow').textContent)-_curNet;   /* 전잔고 = 현잔고 − 이 전표가 이미 반영해 둔 금액(판매등록과 같은 셈) */
  return { dt:document.getElementById('puDt').value, no:document.getElementById('puNo').value, dlvDt:'',
           venCd:document.getElementById('puVenNm').dataset.cd||'',
           ven:{ bizno:c.busiNum||'', addr:((c.compAddr||'')+' '+(c.compExtradr||'')).trim(), addr2:'', email:c.compEmail||'', hp:c.compHp||'', tel:c.compTel||'' },
           venNm:c.compNm||'', mgrNm:document.getElementById('puMgrNm').value, whNm:puWhNmTxt(),
           remark:document.getElementById('puRemark').value, payGb:document.getElementById('puPayGb').value,
           pay:pay, dc:dc, t:t, rows:rows,
           balBefore:before, balAfter:before+t.tot-pay-dc };
}
function puPrtSup(){
  var cd=document.getElementById('puVenNm').dataset.cd||'', v=_vendors.filter(function(x){ return String(x.vendorCd)===String(cd); })[0]||{};
  return { nm:v.vendorNm||document.getElementById('puVenNm').value||'', biz:v.bizno||'', ceo:v.ceoNm||'', cond:v.bizCond||'', item:v.bizItem||'',
           addr:((v.addr||'')+' '+(v.addr2||'')).trim(), bank:v.bankAcct||'', tel:v.tel||v.hp||'', notice:'', notice2:'', stamp:'' };
}
function puPrtGo(doPrint){
  if(!puPrtRows().length){ swErr('찍을 줄이 없습니다 — 「반품 줄만 찍기」를 끄거나 반품 줄을 담으세요.'); return; }
  if(!window.konetStmt){ swErr('명세서 양식 파일을 불러오지 못했습니다 — 화면을 새로 고친 뒤 다시 해 보세요.'); return; }
  var P=(window.konetSet && konetSet.prt)||{}, O={}, k;
  for(k in (konetStmt.DEF||{})) O[k]=konetStmt.DEF[k];
  for(k in P) O[k]=P[k];
  O.kind='purch'; O.amt='Y'; O.price='Y';
  O.mode=document.getElementById('prtMode').value||'both';
  O.vat=document.getElementById('prtVat').checked?'Y':'N'; O.rtn=document.getElementById('prtRtn').checked?'Y':'N'; O.bal=document.getElementById('prtBal').checked?'Y':'N';
  puPrtSupLoad().then(function(){
    var D=puPrtData(), S=puPrtSup();
    D.sortMap={}; D.bcMap={};
    (_prods||[]).forEach(function(p){ if(p.sortOrd!=null && D.sortMap[p.prodCd]==null) D.sortMap[p.prodCd]=p.sortOrd; var b=p.unitBarcode||p.boxBarcode; if(b && D.bcMap[p.prodCd]==null) D.bcMap[p.prodCd]=b; });
    var w=window.open('','_blank'); if(!w){ swErr('새 창이 막혔습니다 — 브라우저의 팝업 차단을 풀어 주세요.'); return; }
    w.document.open(); w.document.write(konetStmt.doc(D,O,S,!doPrint,{ autoPrint:!!doPrint })); w.document.close();
    puPrtClose();
  });
}
</script>

<%-- 노트북(1366×768·1440×900) 대응 공통 CSS — 2026-08-02 추가.
     ★이 화면은 <head> 가 없는 조각 JSP 라 문서 맨 끝에 둔다 — 위 <style> 보다 뒤에 와야 값이 덮인다. --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-notebook.css">
<%-- ★공통 UI 보정 (2026-08-21) — 단추 글자 두 줄 접힘 방지 + [글자 축소/확대] 단추 모양.
     화면 크기와 무관하게 늘 적용된다(위 konet-notebook.css 는 노트북 전용 @media 라 큰 화면에서는 안 걸린다). --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css?v=20260821i">
