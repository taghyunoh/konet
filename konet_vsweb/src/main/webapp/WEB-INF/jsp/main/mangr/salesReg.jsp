<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%-- 메시지는 프로젝트 공통 컴포넌트를 쓴다 — 로그인 화면(base_login.jsp)과 같은 모양.
     SweetAlert 가 아니라 이 파일이 표준이다(_alertBox / _confirmBox / _toast). --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/prod-photo-view.js?v=20261225a"></script>   <%-- 상품 사진 보기 — 명세 표 상품코드 칸의 작은 사진 · 누르면 크게 (2026-12-24) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/trx-stmt.js?v=20261210"></script>   <%-- 거래처별 거래내역서 엑셀 (2026-12-10) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/list-items.js?v=20261211"></script>   <%-- 목록 「상품코드 같이보기」 (2026-12-11) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/trx-hist.js?v=20261117b"></script>   <%-- 판매·매입 전표 수정이력 창 (2026-11-16) --%>
<%-- ★날짜 칸에 [◀][▶][오늘] 을 자동으로 붙인다 (2026-08-17 요청) — 화면 수정 0.
     브라우저 기본 달력의 ↑↓ 는 앞/뒤가 안 읽혀 엉뚱한 달로 넘어가는 일이 잦았다.
     빼려면 그 칸에 data-nonav="1" --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<%-- 회사 설정(기준정보관리 ▸ 회사 정보 수정의 「기능」·「인쇄 옵션」) — window.konetSet (2026-09-11) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/comp-set.js?v=20260917"></script>
<%-- 거래처 입력검색 — 거래처 칸에 직접 쳐서 고른다(2026-08-01). [거래처] 팝업은 그대로 둔다. --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/vendor-pick.js?v=20260911"></script>
<%-- 팝업 창 끌어 옮기기 (2026-09-10) — 제목줄을 잡고 끈다 · 더블클릭 = 처음 자리 (asset/js/ui-popdrag.js 머리말) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-popdrag.js?v=20260910b"></script>
<%-- 상단 명세 표 높이 막대 (2026-09-10) — 합계줄 밑 막대를 아래로 끌면 늘고 위로 끌면 준다 (asset/js/ui-gridgrip.js 머리말) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-gridgrip.js?v=20261014"></script>
<%-- [2026-09-22] 아래 두 표(전표 목록·원장)에도 높이 막대 — 「두개 그리드를 늘렸다 줄였다」. 수금·지급등록과 같은 자리(합계 줄 밑)·같은 규칙 --%>
<script type="text/javascript">konetPopDrag('.sa-pop'); konetGridGrip('saGridWrap', 'saFootWrap', 'salesReg'); konetGridGrip('saListWrap', 'saSumBox', 'salesRegList'); konetGridGrip('lgWrap', 'lgFootWrap', 'salesRegLedger');</script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/vendor-quick.js?v=20260911"></script>
<%-- 거래명세서 양식 — 이 화면과 공개 링크(/pub/stmt.do)가 같이 쓰는 렌더러 (2026-09-09).
     양식을 고칠 때는 이 파일 하나만 고치면 두 곳이 함께 바뀐다. --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/stmt-sheet.js?v=20261027"></script>
<%-- 카톡 공유 — 발주서(poReg)와 **같은 방식**(2026-09-09 확정 「발주서에서 했으니 그대로」).
     키가 없거나 SDK 를 못 불러오면 [🔗 링크 복사]로 넘어간다(카드 미리보기는 og: 태그로 뜬다). --%>
<script src="https://t1.kakaocdn.net/kakao_js_sdk/2.7.4/kakao.min.js" crossorigin="anonymous"></script>
<%-- 전송이력 — 거래명세표를 <누구에게 · 어떤 방법으로> 보냈는지 남기고 보여 준다 (2026-09-10).
     발주서(poReg)와 **같은 파일·같은 표**를 쓴다(docGb 로만 갈린다). --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/send-hist.js?v=20260910f"></script>
<!--
  판매등록 (2026-07-25 신설) — 매입등록 화면과 대칭. 같은 조작감으로 쓰도록 구조를 그대로 맞췄다.
    · 상단 = 전표 입력(헤더 + 명세 그리드) / 하단 좌 = 기간 전표 목록 / 하단 우 = 거래처 원장
    · 저장하면 TBL_SALES_TRX_MST/DTL + 파생 TBL_STOCK_LEDGER(출고 'O') 가 함께 쌓인다
    · ★ 정산서(TBL_SALES_MST)와 다른 표다. 그쪽은 출고장이 준 엑셀 적재표라 같은
      (납품일자+출고장)을 재업로드하면 기존 행이 죽는다. 여기는 정산서 밖에서 직접 판 건이다.
    · 원장·현잔고는 수금등록과 같은 쿼리(/mangr/custLedger.do)를 쓴다 — 두 화면 잔고가 어긋나면 안 된다.
    · DDL : sql/sales_trx_ddl.sql
-->
<style>
  :root{ --sa-bd:#dbe2ea; --sa-teal:#137a6c; --sa-bg:#f5f7f9; }
  *{ box-sizing:border-box; }
  /* ★화면 시작 위치·글꼴 통일 (2026-08-03) — 셸(logistics_demo2.jsp)의 .panel 주석 참고 */
  html,body{ margin:0; padding:0; }
  /* 글자 크기 한 단계 키움(2026-07-25 요청) — 기준 13 → 14px. 이 14px 이 전 화면 공통 기준이 됐다(2026-08-03) */
  .sa-wrap{ padding:14px 11px 16px; font-family:'맑은 고딕','Malgun Gothic',sans-serif; font-size:14px; color:#1f2a37; }
  .sa-wrap h2{ margin:0 0 4px; font-size:20px; }
  .sa-sub{ color:#1f2a37; margin-bottom:12px; font-size:12.5px; font-weight:600; }
  .sa-card{ background:#fff; border:1px solid var(--sa-bd); border-radius:10px; padding:12px; margin-bottom:12px; }
  /* 검색·조건줄은 한 줄로 붙인다(2026-07-25 요청). 넘치면 이 줄만 가로 스크롤 */
  /* 전표 상태 꼬리표 (2026-12-24) — 신규(저장 전 새 전표)만 초록으로 보인다. 「기존 … 수정 중」 주황 꼬리표는 같은 날 뺐다
     (사용자 「입력시 표시 있으니 기존수정중 … 내용 제거」 — 새로 넣은 줄이 초록으로 보이므로) */
  .trx-st{ display:inline-block; flex:0 0 auto; margin-left:8px; padding:4px 12px; border-radius:14px; font-size:13px; font-weight:800; white-space:nowrap; line-height:1.35; }
  .trx-st:empty{ display:none; }
  .trx-st.new{ background:#e2f5e9; color:#14693b; border:1px solid #9bd3b0; }
  .sa-row{ display:flex; gap:8px; align-items:flex-end; flex-wrap:nowrap; overflow-x:auto; margin-bottom:8px; }
  .sa-fld{ display:flex; flex-direction:column; gap:3px; }
  .sa-fld label{ font-size:12px; font-weight:700; color:#1f2a37; white-space:nowrap; }
  .sa-fld input, .sa-fld select{ height:32px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px; font-size:13.5px; }
  .sa-btn{ height:32px; border:1px solid var(--sa-bd); background:#fff; border-radius:7px; padding:0 12px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; }
  .sa-btn:hover{ border-color:var(--sa-teal); }
  .sa-btn.teal{ background:var(--sa-teal); color:#fff; border-color:var(--sa-teal); }
  .sa-btn.red{ color:#c0392b; border-color:#e3b4ae; }
  .sa-bal{ margin-left:auto; display:flex; gap:14px; align-items:center; font-size:12.5px; }
  .sa-bal b{ font-size:15px; color:#c0392b; }
  /* 명세 그리드 */
  /* 상단 명세 그리드 — 기본 높이 210px. 종전엔 아래 모서리(resize)로 늘리고 줄였다(2026-08-04).
     ★[2026-09-10] 합계줄 밑 <높이 막대>로 바꿨다(ui-gridgrip.js — 모서리는 거기서 끈다) : 아래로 끌면 늘고 위로 끌면 준다 ·
       [▲ 줄이기][▼ 늘리기] · 더블클릭 = 이 210px · 고른 높이는 기억. 아래 max-height 도 막대가 풀어 창의 92% 까지. */
  .sa-grid{ height:210px; min-height:112px; max-height:70vh; resize:vertical;
            overflow:auto; scrollbar-gutter:stable; border:1px solid var(--sa-bd); border-radius:8px 8px 0 0; }
  /* 합계 — 그리드 바로 밑 고정. 가로 스크롤은 JS 가 그리드와 맞춘다 */
  .sa-foot{ overflow:hidden; scrollbar-gutter:stable; border:1px solid var(--sa-bd); border-top:0; border-radius:0 0 8px 8px; }
  /* ★그리드 표와 합계 표의 칸 맞춤(2026-08-04) :
       · 두 표 모두 table-layout:fixed + 같은 colgroup + 같은 min-width(colgroup 합 1764px — 2026-09-10 행 조작 칸 82→106, ✖ 삭제가 들어오며).
       · 화면이 그보다 넓으면 width:100% 로 <우측 끝까지> 늘어난다 — 남는 폭은 두 표가
         같은 비율로 나눠 갖고, scrollbar-gutter 로 세로 스크롤바 자리도 똑같이 예약하므로
         어느 쪽도 밀리지 않는다(종전엔 그리드만 스크롤바만큼 좁아져 칸이 어긋났다). */
  .sa-foot table{ width:100%; min-width:1834px; table-layout:fixed; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .sa-foot td{ border:1px solid var(--sa-bd); padding:6px 4px; text-align:center; background:#137a6c; color:#fff; font-weight:800; }
  .sa-foot td.num{ text-align:right; }
  .sa-grid table{ width:100%; min-width:1834px; table-layout:fixed; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .sa-grid th{ background:#f4dcbc; color:#6f4200; font-weight:800; box-shadow:inset 0 -2px 0 #b06a00; border:1px solid var(--sa-bd); padding:7px 6px; position:sticky; top:0; z-index:2; }
  /* 컬럼 폭 조절 손잡이 — 머리글 오른쪽 경계를 끌면 그 칼럼이 늘고 줄어든다(2026-08-04 요청).
     합계줄 colgroup 도 같이 움직여 칸 맞춤이 유지된다(saColResize). */
  .sa-colrz{ position:absolute; top:0; right:-4px; width:8px; height:100%; cursor:col-resize; z-index:4; }
  .sa-colrz:hover{ background:rgba(19,122,108,.25); }
  /* 회사 설정으로 숨긴 칸(서비스·비고, 2026-09-11) — 폭 0 인 칸의 여백·선·글자를 걷는다(saFldApply) */
  .sa-grid .fh, .sa-foot .fh{ padding:0 !important; border-left:0 !important; border-right:0 !important; font-size:0 !important; overflow:hidden; }
  .sa-grid th.fh .sa-colrz{ display:none; }
  .sa-grid td{ border:1px solid var(--sa-bd); padding:2px 4px; text-align:center;
               overflow:hidden; text-overflow:ellipsis; }   /* 고정 폭이라 긴 품명은 …로 줄인다(전체는 hover 안내) */
  .sa-grid td.num{ text-align:right; }
  .sa-grid td.txt{ text-align:left; }
  .sa-grid input{ width:100%; border:0; background:transparent; font-size:13.5px; padding:4px 2px; text-align:right; }
  .sa-grid input:focus{ outline:2px solid #bfe3dc; border-radius:3px; }
  .sa-grid input.txt{ text-align:left; }
  .sa-grid tr.tot td{ background:#137a6c; color:#fff; font-weight:800; }
  .sa-grid .lnk{ color:#137a6c; text-decoration:underline; cursor:pointer; }
  .sa-grid .del{ color:#c0392b; cursor:pointer; font-weight:700; }
  /* 행 조작(삽입·위·아래) — 주문 받은 순서 그대로 입력하기 위한 열(2026-07-31) */
  /* 거래처 부가세 설정 표시 — 계산이 왜 그렇게 나왔는지 화면에서 바로 보이게(2026-08-03) */
  /* 거래처 목록의 거래유형 — 이 화면(매출)에는 그 유형 + '매입&매출' + 유형 미지정이 함께 보인다.
     섞여 있어도 한눈에 갈리게 색을 준다(2026-08-03 요청) */
  .vp-gb{ display:inline-block; white-space:nowrap; padding:1px 7px; border-radius:10px; font-size:11.5px; font-weight:800;
          background:#e9f4f1; color:#137a6c; border:1px solid #b9ded4; }
  .vp-gb.both{ background:#eef0ff; color:#3f43a8; border-color:#c9cdf3; }
  .vp-gb.none{ background:#f2f4f6; color:#8a97a4; border-color:#dde3e9; }
  .vat-tag{ display:inline-block; white-space:nowrap; margin-left:6px; padding:2px 8px; border-radius:10px; font-size:12.5px;
            font-weight:800; background:#eef3f2; color:#37475a; border:1px solid #cfd8e3; vertical-align:middle; }
  .vat-tag.inc { background:#eaf3ff; color:#1a56a8; border-color:#b9d3f2; }
  .vat-tag.free{ background:#fff1e8; color:#b45309; border-color:#f0c9a4; }
  .sa-grid td.no{ text-align:center; color:#8a97a4; font-weight:700; background:#fbfcfd; }
  /* 반품 줄 — 글자를 전부 빨강으로. 안쪽 input·select 까지 물려야 줄 전체가 빨갛게 보인다.
     배경까지 칠하면 입력칸이 묻혀 읽기 어려워, 아주 옅은 분홍만 깐다. */
  .sa-grid tr.ret td{ color:#c0392b; background:#fff5f4; }
  .sa-grid tr.ret td.no{ background:#ffe9e6; color:#c0392b; }
  /* 저장 전 새 줄 (2026-12-24 사용자 「기존것하고 저장전 자료구분이 안되서」) — 기존 전표를 열어 둔 채 새로 넣은 줄만 초록. 저장된 줄은 그대로(흰색) */
  .sa-grid tr.newln:not(.ret) td{ background:#ecf9f0; }
  .sa-grid tr.newln td.no{ background:#bfe8cd; color:#14693b; font-weight:800; box-shadow:inset 4px 0 0 #2e9e5b; }
  .sa-grid tr.ret input, .sa-grid tr.ret select, .sa-grid tr.ret .lnk{ color:#c0392b; font-weight:700; }
  .sa-grid td.ops{ white-space:nowrap; padding:2px 1px; }
  .sa-grid td.ops span{ display:inline-block; width:20px; height:20px; line-height:19px; margin:0 1px;
                        border:1px solid var(--sa-bd); border-radius:4px; cursor:pointer; font-size:11px; color:#37475a; background:#fff; }
  .sa-grid td.ops span:hover{ border-color:var(--sa-teal); color:var(--sa-teal); }
  /* 줄 삭제 ✖ — 맨 앞 번호 바로 뒤로 옮겼다(2026-09-10 요청, 종전엔 맨 끝 거래구분 칸). 빨강 + 옆 ＋ 와 조금 띄움 */
  .sa-grid td.ops span.del{ color:#c0392b; border-color:#e3b4ae; margin-right:5px; }
  .sa-grid td.ops span.del:hover{ color:#c0392b; border-color:#c0392b; background:#fdecea; }
  .sa-grid .hist{ cursor:pointer; font-size:13px; }
  .sa-grid .hist:hover{ filter:brightness(1.3); }
  /* 하단 목록 */
  /* 하단 목록 — 5행 고정 + 자동 스크롤(매출내역과 같은 방식) */
  .sa-list{ max-height:196px; overflow:auto; border:1px solid var(--sa-bd); border-radius:8px; }
  /* 🔎 품목 판매이력 (2026-11-05) — 품목 후보 · 거래처 묶음 줄 */
  #sphList{ position:absolute; left:0; right:0; top:100%; max-height:260px; overflow:auto; background:#fff; border:1px solid var(--sa-bd); border-radius:6px; box-shadow:0 8px 24px rgba(0,0,0,.15); z-index:60; display:none; min-width:360px; }
  #sphList div{ padding:5px 10px; cursor:pointer; font-size:13px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #sphList div:hover, #sphList div.sel{ background:#e3f2ee; }
  #saListBody tr.sphv td{ background:#dff0ee; border-top:2px solid #9fc9c0; font-weight:700; color:#125a4e; text-align:left; cursor:default; }
  #saListBody tr.sphi{ cursor:pointer; } #saListBody tr.sphi td.ret{ color:#a6241c; font-weight:700; }
  /* ★본문 목록만 max(…, vh) (2026-08-28 글자 축소 시 하단 빈공간) — 고정 px 라 축소해 화면이 커져도
     안 늘어났다. 100% 는 종전 그대로, 축소할수록 vh 쪽이 커진다. 팝업 안 목록은 그대로(제 안에서 일관).
     iframe 화면이라 vh 만으로 정확(상자 역보정 — CLAUDE.md 배율 항목). */
  #saListWrap{ max-height:max(196px, 30vh); }
  .sa-list table{ width:100%; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .sa-list th{ background:#f4dcbc; color:#6f4200; font-weight:800; box-shadow:inset 0 -2px 0 #b06a00; border:1px solid var(--sa-bd); padding:7px 8px; position:sticky; top:0; z-index:2; }
  .sa-list td{ border:1px solid var(--sa-bd); padding:6px 8px; text-align:center; }
  .sa-list td.num{ text-align:right; }
  .sa-list tr{ cursor:pointer; }
  .sa-list tr:hover td{ background:#f3f8f6; }
  .sa-list tr.on td{ background:#fdeef0; font-weight:700; }
  .sa-sum{ display:flex; gap:0; border:1px solid var(--sa-bd); border-top:0; border-radius:0 0 8px 8px; overflow:hidden; }
  .sa-sum div{ flex:1; padding:8px 10px; font-size:13.5px; }
  .sa-sum div.k{ background:#eef3f2; font-weight:700; flex:0 0 90px; text-align:center; }
  .sa-sum div.v{ text-align:right; font-weight:700; }
  /* 팝업 */
  .sa-pop{ display:none; position:fixed; inset:0; background:rgba(0,0,0,.35); z-index:200; }
  .sa-pop.on{ display:block; }
  .sa-pop .box{ background:#fff; width:min(940px,96vw); max-height:80vh; margin:6vh auto; border-radius:12px; display:flex; flex-direction:column; box-shadow:0 12px 40px rgba(0,0,0,.3); }
  .sa-pop .hd{ padding:12px 16px; border-bottom:1px solid var(--sa-bd); font-weight:800; display:flex; align-items:center; gap:8px; }
  /* ★padding-top 을 0 으로 (2026-08-03) — sticky 머리글은 이 영역의 '패딩 안쪽' 맨 위에 서기 때문에
     위쪽 여백 12px 구간으로 지나가는 줄이 머리글 위에 비쳐 보였다.
     표가 제목줄(.hd) 밑선에 딱 붙게 되는데, .hd 에 아래 테두리가 있어 그대로 깔끔하다. */
  .sa-pop .bd{ padding:0 16px 12px; overflow:auto; }
  .sa-pop .ft{ padding:10px 16px; border-top:1px solid var(--sa-bd); text-align:right; }
  .sa-pop table{ width:100%; border-collapse:collapse; font-size:12.5px; }
  /* ★머리글 고정 (2026-08-03 요청) — 목록을 내리면 어느 칸이 무엇인지 알 수 없었다.
     border-collapse 표에서는 sticky th 의 테두리가 같이 안 따라와 줄이 사라지므로
     box-shadow 로 아래·위 선을 그려 준다. */
  .sa-pop thead th{ background:#eef3f2; border:1px solid var(--sa-bd); padding:6px 8px;
                 position:sticky; top:0; z-index:5;
                 box-shadow:inset 0 1px 0 var(--sa-bd), inset 0 -1px 0 var(--sa-bd); }
  .sa-pop tbody td{ position:relative; z-index:1; }   /* 줄이 머리글을 덮지 않게 */
  .sa-pop td{ border:1px solid var(--sa-bd); padding:6px 8px; text-align:center; }
  .sa-pop td .vat-tag{ margin-left:0; }
  .sa-pop td.num{ text-align:right; }
  .sa-pop tr.pick{ cursor:pointer; }
  .sa-pop tr.pick:hover td{ background:#f3f8f6; }
  /* 매칭코드 줄 — 원코드 줄과 '같은 칸'에 맞춰 그리되(코드는 코드 칸, 품명은 품명 칸),
     그 상품에 딸린 줄임을 알 수 있게 파란 계열 + 왼쪽 띠만 다르게 둔다 */
  .sa-pop tr.sa-exrow td{ color:#274b8f; background:#f7faff; }
  .sa-pop tr.sa-exrow td:first-child{ box-shadow:inset 3px 0 0 #c9d9f5; }
  .sa-pop tr.sa-exrow:hover td{ background:#eef4ff; }
  .sa-msg{ padding:10px; color:#5a6b7a; text-align:center; font-size:12.5px; }
  /* 원장 합계 — 스크롤 영역 밖에 고정 */
  .sa-lgfoot{ overflow:hidden; border:1px solid var(--sa-bd); border-top:0; border-radius:0 0 8px 8px; }
  .sa-lgfoot table{ width:100%; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .sa-lgfoot td{ border:1px solid var(--sa-bd); padding:7px 8px; text-align:right; background:#d9f0e0; font-weight:800; }
  .sa-lgfoot td:first-child{ text-align:center; }
  /* ── 거래명세표 출력 조건 팝업 (2026-09-09) ──────────────────────────
     조건은 '이름표 + 라디오' 한 줄짜리라 표를 만들지 않고 격자 두 칸으로 세운다.
     ⚠라디오 줄은 flex 라 글자가 두 줄로 접히기 쉽다 — nowrap 을 직접 건다(konet-ui-fix 규칙과 같은 이유). */
  .prt-2{ display:grid; grid-template-columns:1fr 1fr; gap:10px; }
  .prt-box{ border:1px solid var(--sa-bd); border-radius:8px; padding:10px 12px; }
  .prt-tit{ font-weight:800; color:var(--sa-teal); font-size:13px; margin-bottom:8px;
            display:flex; align-items:center; gap:6px; }
  .prt-r{ display:flex; align-items:center; gap:8px; padding:3px 0; white-space:nowrap; }
  .prt-r > span.lb{ flex:0 0 62px; font-weight:700; font-size:12.5px; color:#37475a; }
  /* 제목 옆 ⓘ — 길게 적던 설명을 여기로 내렸다(2026-09-09 「간결하게」) */
  .prt-tit .tipx{ font-weight:700; color:#8a97a4; cursor:help; font-size:13px; }
  .prt-tit .tipx:hover{ color:var(--sa-teal); }
  /* ▸ 공급자 칸 단추 — 색을 준다 (2026-09-11 「색깔표시」) : 흰 단추라 누르면 펼쳐지는 칸인지 눈에 안 띄었다.
     ①·② 제목과 같은 청록 계열의 <옅은 칠>. 화면 규칙 3(채운 색은 주된 작업 하나 = [🖨 인쇄])을 지켜 꽉 채우지는 않는다.
     펼치면(.on) 한 톤 진하게 — 지금 열려 있다는 표시. */
  .sa-btn.ps-tog{ background:#e3f2ee; color:#0f6b5e; border-color:#9fd0c4; font-weight:800; }
  .sa-btn.ps-tog:hover{ background:#d2e9e2; border-color:var(--sa-teal); }
  .sa-btn.ps-tog.on{ background:#c3e2d8; border-color:var(--sa-teal); color:#0b5246; }
  .prt-r label{ display:inline-flex; align-items:center; gap:3px; font-size:12.5px; cursor:pointer; }
  .prt-r label input{ margin:0; }
  .prt-r input[type=number], .prt-r select, .prt-r input[type=text]{
            height:28px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 7px; font-size:12.5px; }
  .prt-hint{ color:#8a97a4; font-size:11.5px; margin-top:6px; line-height:1.5; white-space:normal; }
  .prt-sup{ display:grid; grid-template-columns:repeat(4, minmax(0,1fr)); gap:6px 10px; }
  .prt-sup .f{ display:flex; flex-direction:column; gap:2px; min-width:0; }
  .prt-sup .f label{ font-size:11.5px; font-weight:700; color:#5a6b7a; }
  .prt-sup .f input{ height:28px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 7px; font-size:12.5px; width:100%; }
  /* 카톡 단추 — 발주서(poReg)와 같은 노란 카카오 색 */
  .sa-btn.kakao{ background:#fee500; color:#191919; border-color:#f2d900; }
  .sa-btn.kakao:hover{ border-color:#d9c200; }
  .sa-btn[disabled]{ opacity:.45; cursor:not-allowed; }
  /* ✉ 이메일 발송 창 — 요구 화면 그대로(수신자 + 저장된 주소 고르기 + [저장]).
     ⚠출력 조건 창 <위에> 떠야 한다 — 마크업이 그보다 앞에 있어 z-index 를 올려 주지 않으면 뒤에 깔린다 */
  #saMailPop{ z-index:210; }
  .mail-row{ display:flex; gap:8px; align-items:center; margin-bottom:8px; }
  .mail-row > label.lb{ flex:0 0 128px; font-weight:700; font-size:12.5px; color:#37475a; }
  .mail-row input[type=text], .mail-row select{ height:32px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px; font-size:13px; }
  .mail-row input.grow{ flex:1 1 auto; min-width:0; }
  .mail-row textarea{ flex:1 1 auto; min-height:64px; border:1px solid var(--sa-bd); border-radius:6px; padding:6px 8px; font-size:13px; font-family:inherit; }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「판매 등록, 수금 등록도」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 합계 줄 크림(#fcf8e3). 그 밖의 줄 색·배지·입력칸은 그대로 */
  .sa-grid th, .sa-list th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; border:1px solid #9fb6c3 !important; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
  .sa-grid td, .sa-list td{ border:1px solid #c9d3dc; }
  .sa-grid tr.tot td, .sa-foot td{ background:#fcf8e3 !important; color:#1f2a37 !important; font-weight:800; border:1px solid #c9d3dc; }
</style>

<div class="sa-wrap">
  <%-- 제목줄 = 제목 + (우측) 정산 엑셀 올리기. 정산 엑셀 버튼은 매출내역 화면에서 이 자리로 옮겨왔다(2026-08-01 요청)
       — 매출을 넣는 화면에서 정산서도 같이 올리도록. 실제 파일 선택·확인·저장은 부모(물류관리 셸)의 기존 흐름 그대로다. --%>
  <div style="display:flex; align-items:flex-start; gap:12px">
    <div style="flex:1 1 auto; min-width:0">
      <h2>🧾 판매등록</h2>
      <%-- 설명글은 한 줄로 (2026-11-06 「판매등록 밑에 내용 간결하게」) — 세부(재고 출고·원장 반영·출고차감 규칙)는 마우스를 올리면 툴팁으로 --%>
      <div class="sa-sub" title="저장하면 재고가 출고로 빠지고 거래처 원장의 매출·미수에 잡힙니다.&#10;출고차감을 넣은 줄은 재고가 (합계수량 − 출고차감)만 빠집니다(금액·명세서는 그대로).">정산서 밖 <b>직접 판매</b> 전표 — 저장하면 재고·거래처 원장에 반영됩니다.</div>
    </div>
    <%-- 설명은 버튼 '앞(왼쪽)' — 버튼 아래에 두면 아래 입력카드와 붙어 읽기 나빴다(2026-08-01 요청) --%>
    <div style="flex:0 0 auto; display:flex; align-items:center; gap:10px">
      <%-- 💬 카톡 주문 (2026-09-04 신설) — 삼성 외 업체는 카톡으로 주문한다. 글을 붙여넣으면 거래처·품목·수량으로 갈라 그리드로 보여 주고
           사람이 고쳐서 [→ 판매등록으로] 명세에 담고, 이 화면의 [저장]으로 저장한다(2026-09-05 떠 있는 창). 아래 saKtPop / kt* 참고.
           자리 = 정산서 설명글 <앞> (2026-09-05 「표시 앞으로」) — 정산서 묶음(설명+단추)과 떨어져 보이게 --%>
      <%-- 📥 판매자료 엑셀업로드 (2026-11-06) — 구전산 매출 엑셀 → 판매전표. 자리 = 카톡 주문 가져오기 <앞>(사용자 지정) · 떠 있는 창에서 내용을 다 보여 준 뒤 [💾 선택 전표 저장]으로만 저장 --%>
      <button class="sa-btn" id="saBtnXu" onclick="xuOpen()" style="margin-right:8px"
              title="구전산(옛 전산) 판매자료 엑셀을 올려 판매일자·거래처별 전표로 저장합니다.&#10;올린 내용을 표로 다 보여 주고(거래처·상품 매칭·금액 확인), [💾 선택 전표 저장]을 눌러야 저장됩니다.">📥 판매자료 엑셀업로드</button>
      <button class="sa-btn" onclick="ktOpen()" style="margin-right:14px"
              title="카톡 주문 창이 열립니다.&#10;주문 글을 붙여넣고 부분을 선택해 분류하면 거래처 ▸ 품목 ▸ 수량으로 보여 주고,&#10;체크한 줄을 [→ 판매등록으로] 넘겨 이 화면에서 확인 후 [저장]합니다.">💬 카톡 주문 가져오기</button>
      <span style="font-size:11.5px; color:#5a6b7a; line-height:1.5; text-align:right">
        출고장이 보내준 <b>정산서(받을 금액)</b> 엑셀을 가져옵니다.<br>
        가져온 내용은 <b>매출내역</b> 화면에서 출고와 대사됩니다.
      </span>
      <button class="sa-btn teal" onclick="saSlsExcel()"
              title="출고장이 준 정산 엑셀을 고릅니다(여러 개 가능).&#10;고르면 확인·저장 창이 열립니다.&#10;출고장은 파일명에서 인식합니다 — 2026.07.11_평택.xlsx → 평택">📥 정산서 가져오기</button>
    </div>
  </div>

  <!-- ========== 전표 입력 ========== -->
  <div class="sa-card">
    <div class="sa-row">
      <div class="sa-fld" style="flex:0 0 140px"><label>판매일자</label><input type="date" id="saDt" onchange="saNextNo()"></div>
      <div class="sa-fld" style="flex:0 0 90px"><label>전표번호</label><input type="text" id="saNo" readonly style="background:#f5f7f9"></div>
      <%-- 거래처 = 직접 입력검색(거래처명·코드·별칭·대표·담당 부분일치). 목록을 훑어보려면 [거래처] 버튼. --%>
      <div class="sa-fld" style="flex:0 0 220px"><label>거래처</label><input type="text" id="saVenNm" placeholder="거래처명 입력 또는 [거래처]" title="거래처명·코드·별칭·대표자·담당자로 검색합니다. ↑↓ 로 고르고 Enter."><span id="saVatTag" class="vat-tag" style="display:none"></span></div>
      <%-- 거래처 코드 (2026-10-19 「판매등록도 같은 식으로」) — 같은 이름이 두 코드일 때 구분. saVenNm 의 data-cd 를 따라간다(saVenCdWatch) --%>
      <div class="sa-fld" style="flex:0 0 74px"><label>코드</label><input type="text" id="saVenCd" readonly tabindex="-1" style="background:#f5f7f9; color:#5a6b7a; text-align:center" title="거래처 코드 — 같은 이름이 두 코드로 있을 때 구분합니다"></div>
      <button class="sa-btn teal" onclick="saVenOpen()">거래처</button>
      <button class="sa-btn" onclick="saVenNew()" title="없는 거래처를 이 자리에서 바로 등록합니다">＋신규</button>
      <%-- 납품분 = 그 거래처에 이미 나간 품목(판매전표+정산서)을 중복 없이 모아 보여준다.
           체크한 순서 그대로 명세에 담긴다 — 주문 받은 순서대로 입력하기 위한 장치(2026-07-31). --%>
      <button class="sa-btn teal" onclick="saDlvOpen()" title="이 거래처가 받아 온 품목 목록에서 골라 담기">납품분</button>
      <%-- 견적서에서 가져오기 (2026-10-06) — 채택된 견적서의 품목·단가를 담고 「이 판매가 그 견적에서 나왔다」는 연결을 남긴다.
           연결이 있어야 정보 현황 ▸ 진행 현황의 견적 「판매등록」 단계가 센다. 견적 없는 판매는 지금처럼 그대로 된다. --%>
      <button class="sa-btn teal" onclick="saQtOpen()" title="채택된 견적서를 골라 품목·단가를 담습니다.&#10;이 판매가 그 견적에서 나왔다는 연결이 함께 저장됩니다(진행 현황 ▸ 견적 판매등록).">📄 견적서</button>
      <div class="sa-fld" style="flex:0 0 120px"><label>담당자</label><input type="text" id="saMgrNm" readonly style="background:#f5f7f9"></div>
      <div class="sa-fld" style="flex:0 0 130px"><label>창고<span id="saDpNote" style="color:#6b3fa0"></span></label><select id="saWhNm" onchange="saDpChange()" title="이 전표의 창고 — 재고가 여기서 빠집니다(기타입고처를 고르면 기본창고에서)"></select></div>
      <%-- 일괄등록 (2026-08-06 — 매입등록과 동일) — 거래처는 그대로 두고 일자만 바꿔 여러 상품을 일자별 전표로 저장 --%>
      <button class="sa-btn teal" onclick="saBatchOpen()" title="거래처가 선택된 상태에서 일자만 바꿔 여러 상품을 일자별 전표로 저장합니다">일괄등록</button>
      <%-- 납품일자 = 원장에 잡히는 날. 비우면 판매일자를 그대로 쓴다.
           정산서(TBL_SALES_MST)가 DLV_DT 로 귀속되는 것과 같은 규칙이라 두 매출이 같은 기준에 선다. --%>
      <div class="sa-fld" style="flex:0 0 140px"><label>납품일자(비우면 판매일)</label><input type="date" id="saDlvDt"></div>
      <%-- ☑ 사진보기 (2026-12-24 사용자 「매입,판매,발주서 사진 내용 사진보기 체크하면 보이게로 변경」) — 꺼 두면(처음) 상품 사진이 안 보인다. 동작은 prod-photo-view.js(.ppv-ck).
           자리 = 윗줄 끝(잔고 앞) — 같은 날 사용자 「판매등록도」(매입등록은 [📋 발주서] 단추 옆 · 처음엔 작업 단추 줄의 「거래내역서 엑셀」 뒤였다). --%>
      <label class="ppv-ckl" style="margin:0 0 7px 4px" title="체크하면 상품코드 앞에 상품 사진이 보입니다(명세 표 · 상품 선택 창). 사진을 누르면 크게 봅니다 — 사진은 상품코드 등록에서 넣습니다"><input type="checkbox" class="ppv-ck" data-ppk="sa"> 사진보기</label>
      <div class="sa-bal">
        <span>현잔고(미수) <b id="saBalNow">0</b></span>
        <span>거래후잔고 <b id="saBalAfter">0</b></span>
      </div>
    </div>

    <%-- 합계는 스크롤 영역 밖(그리드 바로 밑)에 둔다 — 안에 두면 행이 적을 때 빈 공간 위에 떠서
         그리드 중간에 걸린 것처럼 보인다(2026-07-25 요청). 두 표의 열 너비는 같은 colgroup 으로 맞추고
         가로 스크롤은 JS 로 동기화한다. --%>
    <div class="sa-grid" id="saGridWrap">
      <table>
        <colgroup><col style="width:38px"><col style="width:106px"><col style="width:110px"><col style="width:320px"><col style="width:140px"><col style="width:70px"><col style="width:70px"><col style="width:80px"><col style="width:70px"><col style="width:85px"><col style="width:95px"><col style="width:70px"><col style="width:95px"><col style="width:85px"><col style="width:100px"><col style="width:60px"><col style="width:110px"><col style="width:50px"><col style="width:80px"></colgroup>
        <thead><tr>
          <th>No</th><th title="✖ 이 줄 삭제 · ＋ 이 줄 위에 삽입 · ▲▼ 순서 바꾸기">행(✖/＋/▲▼)</th><th>상품코드</th><th>품명(단가이력조회)</th>
          <th>[입수량]규격</th><th>BOX수량</th><th>EA수량</th>
          <%-- ★출고차감 (2026-10-02 사용자 「수량은 입력하지만 재고에서는 덜 나가는 것으로 — (정상 출고수량 − 출고차감) · 외부 나가는 것은 모두 정상 출고수량 ·
               매출금액은 유지 · 합계수량 뒤에 표시」) — 재고 원장에는 (합계수량 − 출고차감)만 나간다. 수량·단가·금액·거래명세서는 합계수량 그대로.
               ⚠칸이 하나 늘었다 — 두 colgroup · 합계줄 · saFldApply 의 칸 번호(서비스 15 · 비고 16)를 함께 고쳤다. DDL docs/sql/20261002_sales_trx_stockcut.sql --%>
          <th>합계수량</th><th title="재고에서 덜 나가게 할 수량 — 재고는 (합계수량 − 출고차감)만 빠집니다. 금액·거래명세서는 합계수량 그대로입니다">출고차감</th><th>단가</th><th>금액</th>
          <th>DC</th><th>공급가</th><th>부가세</th>
          <th>판매금액</th><th>서비스</th><th>비고</th>
          <th>행사</th><th>거래구분</th>
        </tr></thead>
        <tbody id="saBody"></tbody>
      </table>
    </div>
    <div id="saGridPager" style="padding:5px 2px 0; text-align:center; min-height:22px"></div>
    <div class="sa-foot" id="saFootWrap">
      <table>
        <colgroup><col style="width:38px"><col style="width:106px"><col style="width:110px"><col style="width:320px"><col style="width:140px"><col style="width:70px"><col style="width:70px"><col style="width:80px"><col style="width:70px"><col style="width:85px"><col style="width:95px"><col style="width:70px"><col style="width:95px"><col style="width:85px"><col style="width:100px"><col style="width:60px"><col style="width:110px"><col style="width:50px"><col style="width:80px"></colgroup>
        <tbody><tr class="tot">
          <td colspan="5">■ 합계</td>
          <td class="num" id="tBox">0</td><td class="num" id="tEa">0</td><td class="num" id="tQty">0</td><td class="num" id="tCut" title="출고차감 합계 — 재고에서 덜 나가는 수량"></td>
          <td></td><td class="num" id="tAmt">0</td><td class="num" id="tDc">0</td>
          <td class="num" id="tSup">0</td><td class="num" id="tVat">0</td><td class="num" id="tTot">0</td>
          <td class="num" id="tSvc">0</td><td colspan="3"></td>
        </tr></tbody>
      </table>
    </div>

    <div class="sa-row" style="margin-top:10px">
      <div class="sa-fld" style="flex:1 1 320px"><label>판매메모</label><input type="text" id="saRemark" style="width:100%"></div>
      <div class="sa-fld" style="flex:0 0 110px"><label>수금구분</label>
        <select id="saPayGb"><option>현금</option><option>카드</option><option selected>외상</option><option>계좌이체</option></select>
      </div>
      <div class="sa-fld" style="flex:0 0 120px"><label>수금액</label><input type="text" id="saPayAmt" value="0" style="text-align:right" oninput="saCalc()"></div>
      <button class="sa-btn" onclick="saPayFill()">판매액</button>
      <div class="sa-fld" style="flex:0 0 120px"><label>할인액</label><input type="text" id="saDcAmt" value="0" style="text-align:right" oninput="saCalc()"></div>
      <button class="sa-btn" onclick="saDcFill()">털기</button>
    </div>

    <div class="sa-row" style="margin-top:4px">
      <button class="sa-btn teal" onclick="saNew()">＋ 신규등록</button>
      <button class="sa-btn" id="saBtnSave" onclick="saSave()">💾 저장</button>
      <button class="sa-btn" onclick="saReload()">🔄 새로고침</button>
      <%-- 거래명세표 = 지금 화면에 올라와 있는 전표를 A4 로 (2026-09-09 요청).
           저장 전 전표도 그대로 찍힌다 — 조건은 팝업에서 고르고 브라우저 인쇄로 나간다. --%>
      <button class="sa-btn" id="saBtnPrt" onclick="saPrtOpen()" title="지금 화면의 명세를 거래명세표(A4)로 출력합니다 — 출력 조건을 먼저 고릅니다">🖨 거래명세표</button>
      <button class="sa-btn red" id="saBtnDel" onclick="saDelete()">✖ 삭제하기</button>
      <%-- 전송이력 (2026-09-10) — 처음엔 거래명세표 조건 창 안 → 「전송이력 밖으로」로 작업 단추 줄 → 「전송이력을 뒤로」로 삭제하기 뒤(줄 맨 끝).
           저장 전에도 열린다(그때는 「전체 이력」 탭만). 줄마다 [↻ 재전송] · 읽음·열람 표시. --%>
      <button class="sa-btn" id="saBtnHist" onclick="saSendHist()" title="이 명세서를 언제·누구에게·어떤 방법으로 보냈는지, 받는 쪽이 읽었는지 봅니다.&#10;[전체 이력] 탭에서는 기간으로 모든 명세서의 전송을 훑어보고, 줄마다 [↻ 재전송]할 수 있습니다.">📨 전송이력</button>
      <%-- 📥 거래내역서 엑셀 (2026-12-10 사용자 「매입등록하고, 판매등록에서 특정거래처별 거래내역서 각각 엑셀출력」) — 아래 목록의 검색기간 · 거래처 칸 그대로. 자리 = 작업 단추 줄 끝(같은 날 사용자 캡처 「위치 표시로 이동」 — 처음엔 [리스트조회] 옆). 거래처마다 시트 한 장(asset/js/trx-stmt.js) --%>
      <button class="sa-btn" onclick="konetTrxStmt({gb:'S', from:'saFrom', to:'saTo', find:'saFindNm', comp:this.getAttribute('data-comp'), btn:this})" data-comp="<c:out value='${sessionScope.s_comp_nm}'/>" title="업체에 주는 거래내역서를 엑셀로 받습니다 — 아래 목록의 검색기간 · 거래처 칸으로 — 판매 전표 상품 줄(일자 · 번호 · 상품명 · 규격 · 수량 · 단가 · 공급가액 · 부가세 · 합계, 날마다 일계 · 끝에 합계).&#10;거래처 칸에 이름을 넣으면 그 거래처만(여러 곳이 걸리면 거래처마다 시트 한 장), 비워 두면 한 번 묻고 모든 거래처를 시트 하나씩으로 냅니다.&#10;담당 · 내부 비고 · 거래처 코드는 싣지 않습니다.">📥 거래내역서 엑셀</button>
      <span id="saState" class="trx-st new"></span><span id="saNewLn" class="trx-st new" style="margin-left:6px"></span>
      <%-- 이 전표가 어느 견적에서 나왔는지 (2026-10-06) — 비어 있으면 견적 없는 판매 --%>
      <span id="saQtTag" style="margin-left:8px"></span>
      <span style="margin-left:auto; color:#8a97a4; font-size:11.5px"
            title="상품칸에 바로 입력해 ↑↓·Enter 로 고르고, Enter 로 다음 칸/다음 줄, ↑↓ 로 줄을 오갑니다">⌨ 상품칸 입력검색 · Enter 다음칸 · ↑↓ 줄이동 · Ctrl+S 저장 · Alt+N 신규</span>
    </div>
  </div>

  <!-- ========== 하단 : 좌 전표목록 / 우 거래처 원장 ========== -->
  <div style="display:flex; gap:12px; align-items:flex-start">
  <div class="sa-card" style="flex:1 1 auto; min-width:0">
    <div class="sa-row">
      <span style="font-weight:700">Total : <span id="saTotal">0</span></span>
      <div class="sa-fld" style="flex:0 0 140px"><label>검색기간</label><input type="date" id="saFrom"></div>
      <div class="sa-fld" style="flex:0 0 140px"><label>&nbsp;</label><input type="date" id="saTo"></div>
      <div class="sa-fld" style="flex:0 0 200px"><label>거래처</label><input type="text" id="saFindNm" placeholder="거래처명" title="검색기간 안에서 이 거래처 전표만 찾습니다 (2026-11-09)"></div>
      <%-- 🔎 품목 판매이력 (2026-11-05 「판매등록도 발주서등록 검색처럼」) — 코드·상품명을 치면 아래 목록이 「거래처 줄 → 그 거래처 전표 줄」로(날짜 무관). 지우고 [리스트조회]면 보통 목록 --%>
      <div class="sa-fld" style="flex:0 0 230px; position:relative"><label title="품목 판매이력 — 코드·상품명을 치고 고르면 아래 목록이 그 품목의 판매 내역(거래처별)로 바뀝니다. 코드는 끝까지 치면 바로 조회">품목</label><input type="text" id="sphQ" placeholder="품목 판매이력 — 코드·상품명" autocomplete="off" oninput="sphSuggest()" onkeydown="sphKey(event)" onblur="setTimeout(sphHide,150)"><div id="sphList"></div></div>
      <button class="sa-btn teal" onclick="saLoad()">리스트조회</button>
      <%-- ☑ 상품코드 같이보기 (2026-12-11 사용자 「하단 클릭하면서 상품코드가 무엇인지 조회하는데 … 체크 상품코드같이보기 로 하단내용에 상단내용 같이보는 조회」)
           — 켜면 전표 줄 밑에 그 전표의 품목 줄(코드·품명·규격·구분·수량·단가·금액). 모양 = asset/js/list-items.js · 줄 자료 = /mangr/trxStatLines.do(원래 있던 조회) --%>
      <label class="itl-ck" style="height:32px; flex:0 0 auto" title="켜면 아래 목록의 전표 줄 밑에 그 전표의 상품(코드·품명·수량·단가·금액)이 같이 보입니다 — 전표를 하나씩 눌러 보지 않아도 됩니다"><input type="checkbox" id="saItl" onchange="saItlToggle()"> 상품코드 같이보기</label>
      <%-- 🕘 수정이력 (2026-11-16 사용자 「표시 부분에 수정이력 버튼으로 조회 내역」) — 목록과 같은 기간·거래처로 연다. 창은 asset/js/trx-hist.js --%>
      <button class="sa-btn" style="margin-left:auto" onclick="konetTrxHist({kind:'sales', title:'판매', single:true, seq:(_cur&&_cur.saleSeq)||null, open:function(s){ sphOpen(s, null); }})" title="아래 목록에서 고른(위에 불러온) 판매전표의 수정이력 — 누가 언제 등록·수정·삭제했는지, 저장한 판마다 품목·금액 (2026-11-17)">🕘 수정이력</button>
      <%-- 🗑 삭제 전표 (2026-11-25 「판매전표 되살리기도 넣어줘」) — 검색기간의 지운 판매전표 목록 + 되살리기 --%>
      <button class="sa-btn" onclick="sdlOpen()" title="지운 판매전표 — 왼쪽 검색기간에 판매일자가 있거나 그 기간에 지운 전표를 모아 봅니다. 그 자리에서 되살릴 수 있습니다.">🗑 삭제 전표</button>
    </div>
    <%-- 🔎 품목 판매이력 요약 줄 — 발주서 관리와 같은 자리(도구줄 아래, 표 위) (2026-11-05 「판매등록도 이런 식으로」) --%>
    <div id="sphHead" style="display:none; margin:2px 0 6px; font-size:13px; color:#37475a"></div>
    <div class="sa-list" id="saListWrap">
      <table>
        <thead><tr>
          <th style="width:70px">복사저장</th><th style="width:110px">판매일시</th><th style="width:64px">번호</th>
          <%-- 거래처명은 폭을 지정해 줄인다(2026-08-04) — 자동 폭이면 남는 자리를 혼자 다 먹었다 --%>
          <th style="width:70px" title="거래처 코드 — 같은 이름이 두 코드로 있을 때 구분합니다 (2026-10-19)">코드</th><th style="width:220px">거래처명</th><th style="width:84px">담당사원</th><th style="width:64px">상품수</th>
          <th style="width:110px">금액</th><th style="width:84px">창고</th><th style="width:84px">등록자</th>
        </tr></thead>
        <tbody id="saListBody"><tr><td colspan="10" class="sa-msg">[리스트조회]를 누르세요.</td></tr></tbody>
      </table>
    </div>
    <div id="saPager" style="padding:6px 2px; text-align:center; min-height:26px"></div>
    <div class="sa-sum" id="saSumBox">
      <div class="k">판매계</div><div class="v" id="sPurch">0</div>
      <div class="k">반품계</div><div class="v" id="sRet">0</div>
      <div class="k">수금계</div><div class="v" id="sPay">0</div>
      <div class="k">할인계</div><div class="v" id="sDc">0</div>
      <div class="k">미수금</div><div class="v" id="sUnpaid">0</div>
    </div>
  </div>

  <!-- 거래처 원장(분개장) — 거래처를 고르면 그 거래처의 일자별 매출·수금·잔고.
       수금등록과 같은 쿼리(/mangr/custLedger.do)라 두 화면의 잔고가 항상 같다.
       460→560→680px (2026-08-04 "원장 좌측으로 확대") — 왼쪽 목록은 그만큼 자동으로 줄어든다. -->
  <div class="sa-card" style="flex:0 0 680px">
    <div style="display:flex; align-items:center; gap:8px; margin-bottom:8px">
      <b>원장</b>
      <span style="margin-left:auto; font-size:11.5px; color:#5a6b7a">* 일자를 클릭하면 그 날 매출품목이 보입니다.</span>
    </div>
    <div style="border:1px solid var(--sa-bd); border-radius:6px; padding:6px 8px; margin-bottom:6px; font-size:12.5px">
      <b>거래처명</b> <span id="lgVen" style="margin-left:8px">—</span>
    </div>
    <%-- 원장 스크롤 : 머리글 고정 + 합계는 스크롤 영역 밖(항상 보임). 지급등록 화면과 같은 규격 --%>
    <div class="sa-list" id="lgWrap" style="max-height:max(300px, 38vh); border-radius:8px 8px 0 0">
      <table>
        <%-- 균형 배분(2026-08-04) — 매출만 넓고 나머지가 좁아 한쪽으로 쏠려 보였다.
             금액 4칸(매출·수금·잔고 + DC·할인)을 고르게 나눈다. --%>
        <colgroup><col style="width:96px"><col><col style="width:88px"><col style="width:112px"><col style="width:88px"><col style="width:122px"></colgroup>
        <thead><tr><th>일자</th><th>매출</th><th>DC</th><th>수금</th><th>할인</th><th>잔고</th></tr></thead>
        <tbody id="lgBody"><tr><td colspan="6" class="sa-msg">거래처를 선택하세요.</td></tr></tbody>
      </table>
    </div>
    <div class="sa-lgfoot" id="lgFootWrap">
      <table>
        <%-- 균형 배분(2026-08-04) — 매출만 넓고 나머지가 좁아 한쪽으로 쏠려 보였다.
             금액 4칸(매출·수금·잔고 + DC·할인)을 고르게 나눈다. --%>
        <colgroup><col style="width:96px"><col><col style="width:88px"><col style="width:112px"><col style="width:88px"><col style="width:122px"></colgroup>
        <tbody id="lgFoot"></tbody>
      </table>
    </div>
  </div>
  </div>
</div>

<!-- 거래처 선택 팝업 -->
<div class="sa-pop" id="saVenPop">
  <div class="box" style="width:min(1140px,96vw)"><%-- 총판매·총매입 칼럼이 늘어 기본(940)보다 넓게 --%>
    <div class="hd">거래처 선택
      <input type="text" id="saVenQ" placeholder="거래처명·코드·별칭·대표자" style="flex:1; height:30px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px" oninput="saVenRender()">
    </div>
    <%-- 총판매·총매입 표시(2026-08-04) — 정렬(총판매 순)의 근거가 화면에 보이게 --%>
    <div class="bd"><table><thead><tr><th style="width:78px">코드</th><th>거래처명</th><th style="width:96px">거래유형</th><th style="width:74px">부가세</th><th style="width:108px" title="정산서 매출 + 판매전표를 모두 더한 금액입니다. 숫자에 마우스를 올리면 내역이 보입니다.">총판매</th><th style="width:108px">총매입</th><th style="width:110px">별칭</th><th style="width:92px">대표자</th><th style="width:88px">담당사원</th></tr></thead>
      <tbody id="saVenBody"></tbody></table></div>
    <div class="ft" style="justify-content:space-between"><span style="display:flex;gap:6px"><button class="sa-btn" id="saVenAllBtn" onclick="saVenAll(!_venAll)" title="끄면 매출 거래처(+유형 미지정)만 보입니다">전체</button><button class="sa-btn teal" onclick="saVenNew()">＋ 신규 거래처</button></span><button class="sa-btn" onclick="saVenClose()">닫기</button></div>
  </div>
</div>

<!-- 상품 선택 팝업 -->
<div class="sa-pop" id="saProdPop">
  <div class="box">
    <div class="hd">상품 선택
      <input type="text" id="saProdQ" placeholder="상품코드·상품명 — 거래처가 준 품목코드로도 찾습니다" style="flex:1; height:30px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px" oninput="saProdRender()">
      <label class="ppv-ckl" title="체크하면 상품코드 앞에 상품 사진이 보입니다(명세 표 · 상품 선택 창). 사진을 누르면 크게 봅니다 — 사진은 상품코드 등록에서 넣습니다"><input type="checkbox" class="ppv-ck" data-ppk="sa"> 사진보기</label>
    </div>
    <%-- 거래처 통보품목으로 찾기 (2026-08-01 통화 확정)
         거래처가 준 코드로 입력할 때, 원 상품코드를 골라 둔 통보분이면 그대로 우리 상품이 잡히고,
         안 골라 둔 것(미연결)은 그 자리에서 알려 준다 — 몰래 다른 상품으로 넣지 않는다. --%>
    <div class="bd" id="saExtWrap" style="display:none; padding-bottom:0">
      <div style="font-size:12px; font-weight:800; color:#37475a; margin-bottom:4px">🔖 거래처 매칭코드</div>
      <table><thead><tr><th style="width:110px">거래처 코드</th><th>거래처가 부르는 품목명</th><th style="width:110px">규격</th><th style="width:150px">우리 상품코드</th></tr></thead>
        <tbody id="saExtBody"></tbody></table>
    </div>
    <%-- ✔칸으로 여러 상품을 체크해 한꺼번에 담을 수 있다(2026-08-06 요청, 매입등록·납품분 팝업과 같은 방식).
         줄 클릭 = 종전 그대로 한 건 즉시 담기. 🔖 매칭코드 줄은 종전대로 클릭으로만 담는다. --%>
    <div class="bd"><table><thead><tr><th style="width:44px" title="체크한 순서대로 한꺼번에 담습니다">✔</th><th style="width:110px">상품코드</th><th>상품명</th><th style="width:110px">규격</th><th style="width:60px">입수</th><th style="width:90px">판매가</th></tr></thead>
      <tbody id="saProdBody"></tbody></table></div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span id="saPickInfo" style="font-size:12.5px; color:#137a6c; font-weight:700"></span>
      <span style="margin-left:auto"></span>
      <button class="sa-btn teal" onclick="saProdMultiApply()" title="체크한 상품을 순서대로 명세에 담습니다. BOX수량은 1로 채워집니다">확인 — 선택 담기</button>
      <button class="sa-btn" onclick="saProdClose()">닫기</button>
    </div>
  </div>
</div>

<!-- 일괄등록 팝업 (2026-08-06 — 매입등록과 동일) —————————————————————
     좌 = 담을 내용(전표 미리보기, BOX·EA·단가 수정 가능) / 우 = [상품코드]·[최근 판매내역] 두 탭.
     체크하는 순간의 '판매일자'가 그 줄의 등록일자 — 일자를 바꿔 체크하면 일자별 전표로 나뉘고
     [일괄저장]이 일자마다 전표 한 장씩 바로 저장한다(팝업 유지, 명세 그리드는 건드리지 않음). -->
<div class="sa-pop" id="saBatchPop">
  <div class="box" style="width:min(1600px,97vw)">
<%-- 머리줄 글자·버튼 높이 30px 통일 — 한 선상 정렬(2026-08-06 요청, 매입등록과 동일) --%>
    <div class="hd" style="align-items:center">일괄등록 — <span id="btVen" style="color:#137a6c">—</span>
      <span class="sa-btn" style="pointer-events:none; background:#f1f5f4; height:30px; line-height:28px; padding:0 10px">판매일자</span>
      <input type="date" id="btDt" style="height:30px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px; font-size:13px" onchange="saBatchDtHint();saBatchRender()">
      <span id="btDtHint" style="font-size:12px; font-weight:700; color:#c0392b; line-height:30px"></span>
      <%-- 담을 내용 비우기 — [전체 초기화]만 여기에. 일자별 삭제는 왼쪽 일자 머리줄의 ✖ 로 --%>
      <button class="sa-btn red" style="height:30px; line-height:1; padding:0 10px" onclick="saBatchDelAll()" title="담을 내용을 모두 비웁니다">전체 초기화</button>
      <%-- [일괄저장]은 상단 우측(✕ 옆) 배치 (2026-08-06 확정 — 판매·매입 동일). 누르면 확인창이 먼저 뜬다 --%>
      <span style="margin-left:auto; display:flex; align-items:center; gap:8px">
        <%-- 버튼 너비(112px)만큼 왼쪽으로 — ✕ 와 붙어 잘못 누르는 것 방지(2026-08-06 요청) --%>
        <button class="sa-btn teal" style="min-width:112px; height:30px; line-height:1; margin-right:112px" onclick="saBatchApply()" title="담을 내용을 일자별 전표로 한 장씩 바로 저장합니다 (확인창이 먼저 뜹니다)">💾 일괄저장</button>
        <span class="sa-btn" style="border:0;background:transparent;font-size:18px" onclick="saBatchClose()">✕</span>
      </span>
    </div>
    <div class="bd">
      <div style="display:flex; gap:12px; align-items:flex-start; margin-top:10px">
        <div style="flex:1 1 58%; min-width:0">
          <div style="font-size:12.5px; font-weight:800; color:#37475a; margin:0 0 4px">⤒ 담을 내용
            <span style="font-weight:600; color:#8a97a4">— 오른쪽 목록에서 체크한 상품이 순서대로 쌓입니다. 확인 후 [일괄저장]</span></div>
          <div style="height:60vh; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px">
            <table>
              <%-- 순서(▲▼)는 코드 앞 (2026-08-06 요청 — 명세 그리드의 행 조작 열과 같은 자리) --%>
              <thead><tr><th style="width:36px">#</th><th style="width:52px" title="▲▼ 순서 조정(같은 일자 안)">순서</th><th style="width:106px">상품코드</th><th>상품명</th>
                <th style="width:104px">[입수량]규격</th><th style="width:58px">BOX</th><th style="width:58px">EA</th><th style="width:64px">합계</th><th style="width:82px">단가</th><th style="width:92px">금액</th><th style="width:34px"></th></tr></thead>
              <tbody id="btSelBody"><tr><td colspan="11" class="sa-msg">오른쪽 목록에서 체크하면 여기에 순서대로 담깁니다.</td></tr></tbody>
            </table>
          </div>
        </div>
        <div style="flex:1 1 42%; min-width:0">
          <div style="display:flex; gap:6px; margin:0 0 6px">
            <button class="sa-btn" id="btTab1" onclick="saBatchTab(1)">상품코드</button>
            <button class="sa-btn" id="btTab2" onclick="saBatchTab(2)">최근 판매내역</button>
            <input type="text" id="btQ" placeholder="상품코드·상품명" style="flex:1; height:32px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px; font-size:13.5px" oninput="saBatchRender()">
          </div>
          <div style="height:56vh; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px">
            <table>
              <thead id="btHead"></thead>
              <tbody id="btBody"></tbody>
            </table>
          </div>
          <div style="margin-top:6px; font-size:12px; color:#3d4d5c">
            체크하면 위 <b>판매일자</b>로 담깁니다 — <b>일자를 바꿔 체크하면 일자별 전표로 나뉘고</b>, [일괄저장]이 전표를 일자마다 한 장씩 저장합니다.
            상품코드 탭은 BOX수량 1(=EA 1), 최근 판매내역 탭은 그때의 수량·단가 그대로. 담긴 줄은 왼쪽에서 고치거나 ✖ 로 뺍니다.
          </div>
        </div>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="font-size:12.5px; color:#137a6c; font-weight:700" id="btCnt"></span>
      <span style="margin-left:auto"></span>
      <button class="sa-btn" style="min-width:112px" onclick="saBatchClose()">닫기</button>
    </div>
  </div>
</div>

<%-- ═══ 💬 카톡 주문 가져오기 (2026-09-04 신설 · 2026-09-05 오른쪽 서랍으로 재설계) ═══
     화면 오른쪽 서랍에 카톡 글을 붙여넣고 [🔍 분류] → 거래처 ▸ 품목 ▸ 수량 그리드(판매등록 명세와 같은 칸).
     줄을 체크하고 거래처 묶음의 [→ 판매등록으로] → 왼쪽 명세 그리드에 들어간다 → 사람이 확인·수정 → 판매등록 [💾 저장](기존 방식).
     ★직접 저장 단추는 없다(2026-09-05 사용자 결정 「확인 후 판매등록에서 기존처럼 저장」). ktSaveGroup/ktSaveAll 은 남아 있지만 화면에서 부르지 않는다.
     ★거래처·상품 고르기는 기존 팝업(saVenPop·saProdPop)을 그대로 쓴다 — 그래서 이 서랍의 z-index(190)는 그 팝업(200)보다 낮다. --%>
<style>
  /* ★[2026-09-05 재설계] 모달 → 오른쪽 <서랍>. 「카카오 주문을 오른쪽에 보여주고 판매등록을 보면서 선택해서 보내고,
       확인 후 판매등록에서 기존처럼 저장」— 그래서 화면을 덮는 배경(backdrop)이 없고, 열리면 본문(.sa-wrap)이
       서랍 폭만큼 왼쪽으로 좁아져 명세 그리드가 그대로 보인다. 직접 저장 단추([전체 저장]·[💾 저장])는 뺐다 —
       저장은 늘 판매등록의 [💾 저장] 한 곳. 함수(ktSaveGroup/ktSaveAll)는 남겨 두되 화면에서 부르지 않는다. */
  /* ★[2026-09-05 3판] 오른쪽 서랍 → <판매등록 아래 전폭 패널> — 「1번(카톡)을 2번(원장) 밑으로 넓게」.
       서랍은 본문을 좁혀 명세·원장이 답답했다. 이제 화면 맨 아래(전표 목록·원장 밑)에 가로로 넓게 펼치고,
       왼쪽 원문 ↔ 오른쪽 분류 그리드를 나란히 둔다. 열면 그 자리로 스크롤, [→ 판매등록으로]는 위 명세로 스크롤. */
  /* ★[2026-09-05 4판] <떠 있는 창>(팝업) — 「팝업으로 뜨게, 닫기를 눌러야 닫히게」. 배경을 덮지 않아 판매등록을 그대로 만지며 쓰고,
       머리줄을 잡아 끌어 옮기고(위치 기억), 오른쪽 아래를 끌어 크기를 바꾼다. ESC·바깥 클릭으로는 안 닫힌다 — [닫기]/✕ 만. */
  /* 기본 자리 = 화면 <오른쪽 절반> (2026-09-05 「우측에, 판매등록까지 다 보이게」) — 왼쪽에 판매등록 입력·명세가 그대로 보인다. 끌어서 옮기고 크기도 바꿀 수 있다 */
  #saKtPop{ display:none; position:fixed; left:44vw; top:3vh; width:55vw; height:94vh; min-width:520px; min-height:380px;   /* 「팝업 좌측 확장」 43→55vw · 「하단 아래로 조금 확대」 88→94vh. 끌어서 옮기거나 모서리로 크기 조절 가능 */
            resize:both; overflow:hidden; z-index:190; background:#fff; border:1px solid #9fc9c0; border-radius:8px; box-shadow:0 14px 40px rgba(15,23,32,.28);
            font-family:'맑은 고딕','Malgun Gothic',sans-serif; font-size:14px; color:#1f2a37; }
  #saKtPop.on{ display:flex; flex-direction:column; }
  #saKtPop > .hd{ display:flex; align-items:center; gap:8px; padding:9px 14px; border-bottom:1px solid var(--sa-bd); background:#e6f1ee; font-weight:800; font-size:15px; color:#125a4e; border-radius:8px 8px 0 0; cursor:move; user-select:none; flex:0 0 auto; }
  #saKtPop > .bd{ flex:1 1 auto; min-height:0; }
  #saKtPop > .ft{ flex:0 0 auto; }
  #saKtPop > .bd{ display:flex; flex-direction:column; gap:8px; padding:10px 12px 6px; align-items:stretch; }   /* 오른쪽 반쪽 창이라 원문(위) → 그리드(아래)로 쌓는다 */
  #saKtPop > .ft{ padding:6px 12px; border-top:1px solid var(--sa-bd); background:#fafcfb; display:flex; align-items:center; gap:8px; border-radius:0 0 8px 8px; }
  .kt-left{ flex:0 0 auto; display:flex; flex-direction:column; gap:6px; }
  .kt-left textarea{ height:280px; border:1px solid var(--sa-bd); border-radius:6px; padding:9px; font-size:13.5px; line-height:1.5; resize:vertical; font-family:inherit; }   /* 「카톡 영역 아래로 조금 확장」 200→280. 끌어서 더 키울 수 있다 */
  .kt-left.fold textarea{ display:none; }
  .kt-right{ flex:1 1 auto; min-width:0; min-height:0; display:flex; flex-direction:column; }
  .kt-tbwrap{ flex:1 1 auto; min-height:120px; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px; }
  table.kt{ width:100%; border-collapse:collapse; font-size:12.5px; }
  table.kt th{ position:sticky; top:0; background:#eaf2f0; color:#125a4e; font-weight:600; padding:5px 6px; border-bottom:1px solid var(--sa-bd); white-space:nowrap; z-index:1; }
  table.kt td{ padding:3px 6px; border-bottom:1px solid #eef1f4; vertical-align:middle; white-space:nowrap; }
  table.kt tr.kg td{ background:#dff0ee; padding:6px; border-top:2px solid #9fc9c0; }
  /* 거래처 묶음 줄·참고 줄의 내용은 가로 스크롤해도 제자리에 (2026-09-05 「표시 고정」) — 칸은 표 전체 폭이라 그 안에서 sticky 로 붙인다(대시보드 .gl 과 같은 요령) */
  table.kt tr.kg .kgbar{ display:inline-flex; align-items:center; gap:6px 8px; flex-wrap:wrap; white-space:nowrap; position:sticky; left:6px; z-index:3; background:inherit; }   /* 폭(max-width)은 ktRender 가 표 보이는 폭으로 맞춰 준다 — 길면 두 줄로 접혀 금액까지 다 보인다 */
  table.kt tr.kn td{ background:#fff8e6; color:#7a5a12; white-space:normal; }
  table.kt tr.ke td{ background:#f7f8fa; color:#6b7a89; white-space:normal; }
  table.kt tr.kx td{ background:#f4f4f4; color:#8a97a4; }
  table.kt input[type=text], table.kt input[type=number]{ height:24px; border:1px solid var(--sa-bd); border-radius:4px; padding:0 5px; font-size:12.5px; }
  table.kt .raw{ color:#5a6b7a; width:170px; max-width:170px; overflow:hidden; text-overflow:ellipsis; }
  /* ★앞 7칸(☑·#·날짜·거래처·카톡 원문·읽은 품목·우리 상품) 좌측 고정, 뒷칸(상태~비고)만 가로 스크롤 (2026-09-05 「우리상품까지 고정」).
       칸 폭이 정해져 있어야 붙는 자리(left)가 맞는다 — 28·30·84·124·170·130·230 = 796px. 머리글은 위·왼쪽 둘 다 고정. */
  /* (2026-09-05 「우리상품까지 스크롤되게」) 고정은 앞 6칸(☑~읽은 품목)까지, 우리 상품부터 스크롤 */
  table.kt thead th:nth-child(-n+6), table.kt tr.ki td:nth-child(-n+6){ position:sticky; z-index:2; background:#fff; }
  table.kt thead th:nth-child(-n+6){ z-index:4; background:#eaf2f0; }
  table.kt tr.kx td:nth-child(-n+6){ background:#f4f4f4; }
  table.kt th:nth-child(1), table.kt tr.ki td:nth-child(1){ left:0; }
  table.kt th:nth-child(2), table.kt tr.ki td:nth-child(2){ left:28px; }
  table.kt th:nth-child(3), table.kt tr.ki td:nth-child(3){ left:58px; }
  table.kt th:nth-child(4), table.kt tr.ki td:nth-child(4){ left:142px; }
  table.kt th:nth-child(5), table.kt tr.ki td:nth-child(5){ left:266px; }
  table.kt th:nth-child(6), table.kt tr.ki td:nth-child(6){ left:436px; border-right:2px solid #9fc9c0; }
  table.kt th:nth-child(1), table.kt tr.ki td:nth-child(1){ min-width:28px; max-width:28px; }
  table.kt th:nth-child(2), table.kt tr.ki td:nth-child(2){ min-width:30px; max-width:30px; }
  table.kt th:nth-child(3), table.kt tr.ki td:nth-child(3){ min-width:84px; max-width:84px; }
  table.kt th:nth-child(4), table.kt tr.ki td:nth-child(4){ min-width:124px; max-width:124px; }
  table.kt th:nth-child(5), table.kt tr.ki td:nth-child(5){ min-width:170px; max-width:170px; }   /* 폭이 정해져야 sticky 자리가 어긋나지 않는다(빈 표에서 머리글이 밀리던 것) */
  table.kt th:nth-child(6), table.kt tr.ki td:nth-child(6){ min-width:130px; max-width:130px; overflow:hidden; text-overflow:ellipsis; }
  table.kt th:nth-child(7), table.kt tr.ki td:nth-child(7){ min-width:230px; max-width:230px; overflow:hidden; text-overflow:ellipsis; }
  /* 날짜가 하나도 없는 글이면 날짜 칸을 숨긴다 (2026-09-05 「공간 축소」) — 고정칸 붙는 자리(left)도 84px 씩 앞으로 */
  table.kt.nodt th:nth-child(3), table.kt.nodt tr.ki td:nth-child(3), table.kt.nodt tr.kn td:nth-child(3), table.kt.nodt tr.ke td:nth-child(3){ display:none; }
  table.kt.nodt th:nth-child(4), table.kt.nodt tr.ki td:nth-child(4){ left:58px; }
  table.kt.nodt th:nth-child(5), table.kt.nodt tr.ki td:nth-child(5){ left:182px; }
  table.kt.nodt th:nth-child(6), table.kt.nodt tr.ki td:nth-child(6){ left:352px; }
  .kt-st{ display:inline-block; padding:1px 7px; border-radius:10px; font-size:11px; font-weight:700; white-space:nowrap; }
  .kt-st.ok{ background:#d5efe9; color:#0b5349; } .kt-st.gs{ background:#fdf0cf; color:#7a5a12; } .kt-st.no{ background:#fde1de; color:#a6241c; } .kt-st.pk{ background:#dbe7f7; color:#274b8f; }
  .kt-prod{ cursor:pointer; border-bottom:1px dashed #9fb6cc; }
  .kt-prod:hover{ color:#137a6c; }
  .kt-help{ font-size:11.5px; color:#5a6b7a; line-height:1.5; }
  .kt-done{ font-size:11.5px; font-weight:700; color:#0b5349; background:#c3e2d8; border-radius:10px; padding:1px 8px; }
  .kt-guide{ font-size:12.5px; font-weight:800; color:#a6241c; background:#fff1ef; border:1px solid #f3c1bb; border-radius:10px; padding:1px 10px; }
  .kt-guide.blink{ animation:ktBlink 1s steps(2,jump-none) 10; }   /* 1초 × 10회 뒤 멈춤 */
  @keyframes ktBlink{ 0%,100%{ opacity:1; } 50%{ opacity:.15; } }
  /* ── 📥 엑셀 업로드(구전산 매출) 창 (2026-11-06) — 카톡 주문 창과 같은 꼴의 떠 있는 창 ── */
  #saXuPop{ display:none; position:fixed; left:18vw; top:3vh; width:80vw; height:92vh; min-width:720px; min-height:380px; background:#fff; border:1px solid var(--sa-bd); border-radius:8px; box-shadow:0 10px 32px rgba(0,0,0,.28); z-index:150; resize:both; overflow:hidden; }
  #saXuPop.on{ display:flex; flex-direction:column; }
  #saXuPop > .hd{ display:flex; align-items:center; gap:8px; padding:9px 14px; border-bottom:1px solid var(--sa-bd); background:#e6f1ee; font-weight:800; font-size:15px; color:#125a4e; border-radius:8px 8px 0 0; cursor:move; user-select:none; flex:0 0 auto; }
  #saXuPop > .bd{ flex:1 1 auto; min-height:0; display:flex; flex-direction:column; gap:8px; padding:10px 12px 6px; }
  #saXuPop > .ft{ flex:0 0 auto; padding:6px 12px; border-top:1px solid var(--sa-bd); background:#fafcfb; display:flex; align-items:center; gap:8px; flex-wrap:wrap; border-radius:0 0 8px 8px; font-size:12.5px; color:#3d4d5c; }
  .xu-bar{ display:flex; align-items:center; gap:8px; flex-wrap:wrap; font-size:12.5px; color:#37475a; }
  .xu-bar label{ display:inline-flex; align-items:center; gap:4px; cursor:pointer; }
  .xu-tbwrap{ flex:1 1 auto; min-height:120px; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px; }
  table.xu{ width:100%; border-collapse:collapse; font-size:12.5px; min-width:1180px; }
  table.xu th{ position:sticky; top:0; background:#eaf2f0; color:#125a4e; font-weight:600; padding:5px 6px; border-bottom:1px solid var(--sa-bd); white-space:nowrap; z-index:1; text-align:center; }
  table.xu td{ padding:3px 6px; border-bottom:1px solid #eef1f4; vertical-align:middle; white-space:nowrap; }
  table.xu td.num{ text-align:right; font-variant-numeric:tabular-nums; }
  table.xu td.txt{ max-width:260px; overflow:hidden; text-overflow:ellipsis; }
  table.xu tr.xg td{ background:#dff0ee; padding:6px; border-top:2px solid #9fc9c0; font-weight:700; }
  table.xu tr.xg.bad td{ background:#fdecea; border-top-color:#e3b4ae; }
  table.xu tr.xg.dup td{ background:#fff3d6; border-top-color:#e8c98a; }
  table.xu tr.xg.ok td{ background:#eef7ee; border-top-color:#a9d3a9; }
  table.xu tr.xr.bad td{ background:#fff5f4; }
  table.xu tr.xr.bad td.cd{ color:#c0392b; font-weight:700; }
  table.xu tr.xr td.cd, table.xu tr.xr td.nm{ cursor:pointer; }
  table.xu tr.xr td.cd:hover, table.xu tr.xr td.nm:hover{ text-decoration:underline; }
  .xu-st{ display:inline-block; padding:0 6px; border-radius:9px; font-size:11px; font-weight:700; line-height:17px; }
  .xu-st.m{ background:#d8f0ea; color:#0f6b5e; }  .xu-st.x{ background:#e3eefb; color:#2a5fa8; }  .xu-st.b{ background:#f9d6d2; color:#a93226; }  .xu-st.w{ background:#fff0c2; color:#8a5a00; }
  .xu-fold{ cursor:pointer; color:#137a6c; margin-right:4px; font-weight:800; }
  .xu-link{ color:#137a6c; cursor:pointer; text-decoration:underline; font-weight:600; }
</style>
<div id="saKtPop">
    <div class="hd" id="ktHd" title="잡아서 끌면 창이 옮겨집니다">💬 카톡 주문
      <span id="ktCnt" style="font-size:12.5px; font-weight:600; color:#137a6c"></span>
      <span style="margin-left:auto; display:flex; align-items:center; gap:6px">
        <span class="sa-btn" style="border:0;background:transparent;font-size:18px;height:28px;line-height:1" onclick="ktClose()" title="닫기 (ESC)">✕</span>
      </span>
    </div>
    <div class="bd">
        <div class="kt-left" id="ktLeft">
          <%-- 설명글은 최소로 (2026-09-05 「사용자는 안 읽는다 — 반드시 필요한 것만」). 세부 규칙은 단추·칸의 title(hover)에만 --%>
          <div style="display:flex; align-items:center; gap:8px; font-size:12.5px; font-weight:800; color:#37475a">① 카톡 글 붙여넣기
            <span style="margin-left:auto; cursor:pointer; color:#137a6c; font-weight:600" id="ktFoldBtn" onclick="ktFold()" title="원문 칸 접기/펼치기"></span>
          </div>
          <textarea id="ktText" oninput="ktKeep()" onpaste="setTimeout(ktTidy,0)" placeholder="카톡 대화를 그대로 복사해 붙여넣으세요."></textarea>
          <div style="display:flex; gap:6px">
            <button class="sa-btn teal" style="flex:1" onclick="ktParseGo()" title="붙여넣은 글 전체를 분류합니다 (일부만 하려면 그 부분을 마우스로 선택한 뒤 누르세요)">🔍 분류</button>
            <button class="sa-btn" onclick="ktReset()">비우기</button>
          </div>
        </div>
        <div class="kt-right">
          <div style="font-size:12.5px; font-weight:800; color:#37475a; margin:0 0 4px; display:flex; align-items:center; gap:10px">② 분류 결과 <span style="font-weight:600; color:#8a97a4">— 붙여넣기 → [분류] → 체크 → [→ 판매등록으로]</span>
            <%-- 분류 뒤 안내 (2026-09-05 요청) — 10번 깜박이고 멈춘다(프로젝트 공통 규칙, 계속 깜박이면 거슬린다) --%>
            <span id="ktGuide" class="kt-guide" style="display:none">👉 우측 끝에 금액 확인하고 판매등록 하세요</span>
          </div>
          <div class="kt-tbwrap"><table class="kt"><thead><tr>
            <th style="width:28px"><input type="checkbox" id="ktChkAll" onchange="ktChkAll(this.checked)" title="품목 줄 전체 선택/해제"></th>
            <th style="width:30px">#</th><th style="width:84px">날짜</th><th style="width:124px" title="이 줄의 거래처 — 잘못 붙었으면 여기서 옮깁니다">거래처</th><th style="width:170px">카톡 원문</th><th style="width:130px">읽은 품목</th>
            <th style="width:230px">우리 상품 <span style="font-weight:400">(눌러서 바꾸기)</span></th><th style="width:64px">상태</th>
            <%-- 판매등록 명세와 같은 칸 (2026-09-05 요청 「그리드 각 컬럼」) — 여기 보이는 값이 그대로 전표에 저장된다 --%>
            <th style="width:92px" title="상품마스터의 [입수량]규격">규격</th><th style="width:56px" title="박스 수 — 판매등록 규칙대로 BOX n → EA n">BOX</th><th style="width:56px">EA</th>
            <th style="width:78px" title="그 거래처 최근 판매단가(없으면 상품마스터 판매가). 고치면 고친 값으로 저장">단가</th><th style="width:88px" title="EA × 단가 (부가세 별도)">금액</th>
            <th style="width:34px">세트</th><th>비고</th><th style="width:26px"></th>
          </tr></thead><tbody id="ktBody"><tr><td colspan="16" class="sa-msg">위에 카톡 글을 붙여넣고 [🔍 분류]를 누르세요.</td></tr></tbody></table></div>
        </div>
    </div>
    <div class="ft">
      <span class="kt-help">저장은 왼쪽 판매등록 [💾 저장]에서.</span>
      <span style="margin-left:auto"></span>
      <button class="sa-btn" style="min-width:90px" onclick="ktClose()">닫기</button>
    </div>
</div>

<%-- 📥 엑셀 업로드 (2026-11-06 「구전산 매출엑셀자료를 판매등록에서 엑셀업로드 저장」) — 카톡 주문 창과 같은 떠 있는 창. [닫기]로만 닫힌다 --%>
<div id="saXuPop">
    <div class="hd" id="xuHd" title="잡아서 끌면 창이 옮겨집니다">📥 판매자료 엑셀업로드 — 구전산 매출 → 판매전표
      <span id="xuCnt" style="font-size:12.5px; font-weight:600; color:#137a6c"></span>
      <span style="margin-left:auto; display:flex; align-items:center; gap:6px">
        <span class="sa-btn" style="border:0;background:transparent;font-size:18px;height:28px;line-height:1" onclick="xuClose()" title="닫기">✕</span>
      </span>
    </div>
    <div class="bd">
      <div class="xu-bar">
        <input type="file" id="xuFile" accept=".xlsx,.xls" style="display:none" onchange="xuFileChg(this)">
        <button class="sa-btn teal" onclick="document.getElementById('xuFile').click()" title="첫 줄이 머리글인 엑셀 — 판매일자·거래처(코드 또는 이름)·상품코드·BOX/EA(또는 합계수량)·단가 칸이 있어야 합니다. 공급가·부가세·판매금액 칸이 있으면 그 값을 그대로 저장합니다.">📂 엑셀 파일 고르기</button>
        <span id="xuFileNm" style="color:#5a6b7a"></span>
        <label title="켜면 엑셀의 공급가·부가세·판매금액 칸을 그대로 저장합니다(옛 전산 금액과 1원도 안 어긋나게). 끄면 판매등록 규칙(합계 × 단가, 거래처 부가세 구분)으로 다시 셉니다."><input type="checkbox" id="xuAmtX" checked onchange="xuRegroup()"> 엑셀 공급가·부가세·판매금액 그대로</label>
        <button class="sa-btn" id="xuFoldAllBtn" onclick="xuFoldAll()" style="display:none" title="전표 묶음의 줄을 모두 접거나 펼칩니다">⊟ 전체 접기</button>
        <span style="margin-left:auto; color:#37475a; font-size:12px; font-weight:700" title="올린 내용은 저장되지 않습니다 — 아래 표에서 확인한 뒤 [💾 선택 전표 저장]을 눌러야 저장됩니다">① 파일 고르기 → ② 아래 표에서 확인(거래처·상품·금액) → ③ [💾 선택 전표 저장]</span>
        <span style="flex-basis:100%; color:#8a97a4; font-size:11.5px">전표 = 판매일자 + 거래처 · 빨간 칸을 누르면 거래처·상품을 고를 수 있습니다 · 이미 있는 전표는 체크가 꺼져 있습니다 · 저장은 체크한 전표만</span>
      </div>
      <div class="xu-tbwrap"><table class="xu"><thead><tr>
        <th style="width:28px"><input type="checkbox" id="xuChkAll" checked onchange="xuChkAll(this.checked)" title="전표 전체 선택/해제"></th>
        <th style="width:30px">#</th><th style="width:118px">상품코드</th><th style="width:240px">상품명</th><th style="width:120px">규격</th>
        <th style="width:52px" title="상품마스터 입수">입수</th><th style="width:56px">BOX</th><th style="width:64px">EA</th><th style="width:72px" title="BOX × 입수 + EA">합계</th>
        <th style="width:84px">단가</th><th style="width:92px">공급가</th><th style="width:80px">부가세</th><th style="width:96px">판매금액</th>
        <th style="width:170px">비고</th><th style="width:160px">상태</th>
      </tr></thead><tbody id="xuBody"><tr><td colspan="15" class="sa-msg">[📂 엑셀 파일 고르기]로 구전산 매출 엑셀을 올리세요.</td></tr></tbody></table></div>
    </div>
    <div class="ft">
      <span id="xuSum"></span>
      <span style="margin-left:auto"></span>
      <button class="sa-btn teal" id="xuSaveBtn" onclick="xuSave()" disabled title="체크한 전표를 판매일자·거래처별로 한 장씩 저장합니다(기존 저장과 같은 길). 거래처·상품이 안 맞는 전표는 건너뜁니다.">💾 선택 전표 저장</button>
      <button class="sa-btn" style="min-width:90px" onclick="xuClose()">닫기</button>
    </div>
</div>

<!-- 납품분 검색 팝업 (2026-07-31) —————————————————————————————
     그 거래처에 이미 나간 품목을 중복 없이 모아 보여준다(판매전표 + 정산서).
       · 체크한 '순서'가 곧 명세 줄 순서다. 체크 칸에 1,2,3… 이 찍혀 순서를 눈으로 확인한다.
       · [납품분제외] = 앞으로 이 목록에 안 나오게 한다(거래처별). 판매 이력은 그대로 둔다.
       · [제외이력보기] 에서 되돌릴 수 있다. -->
<%-- 견적서에서 가져오기 (2026-10-06) — 채택(A)된 견적만. 이미 판매로 이어진 견적도 보인다(분할 납품) — 「판매 n건」으로 알려 줄 뿐 막지 않는다 --%>
<div class="sa-pop" id="saQtPop">
  <div class="box" style="width:min(980px,96vw)">
    <div class="hd">📄 견적서에서 가져오기 <span style="font-weight:600;font-size:12.5px;color:#6b7a89;margin-left:6px">채택된 견적서만 보입니다</span>
      <span style="margin-left:auto"><span class="sa-btn" style="border:0;background:transparent;font-size:18px" onclick="saQtClose()">✕</span></span>
    </div>
    <div class="bd">
      <div style="display:flex; gap:6px; margin-bottom:8px">
        <input type="text" id="qtQ" placeholder="문서번호·수신처" style="flex:1; height:32px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px; font-size:13.5px" onkeydown="if(event.key==='Enter') saQtLoad()">
        <button class="sa-btn" onclick="saQtLoad()">🔍</button>
      </div>
      <div style="max-height:420px; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px">
        <table>
          <thead><tr><th style="width:130px">문서번호</th><th style="width:90px">견적일</th><th>수신</th><th style="width:110px">담당</th>
            <th style="width:90px">채택일</th><th style="width:60px">품목</th><th style="width:100px">공급가</th><th style="width:90px">판매</th></tr></thead>
          <tbody id="qtBody"><tr><td colspan="8" style="padding:20px;color:#8a97a4">불러오는 중…</td></tr></tbody>
        </table>
      </div>
      <div style="margin-top:8px; font-size:12px; color:#6b7a89; line-height:1.6">
        줄을 누르면 그 견적의 품목·단가가 명세에 담기고, 저장하면 이 판매가 그 견적에서 나왔다는 연결이 함께 남습니다.<br>
        ★수량은 견적의 수량을 <b>낱개(EA)</b>로 넣습니다 — 이번에 납품할 만큼 고치세요. 상품코드가 없는 견적 줄은 담지 못해 알려 드립니다.
      </div>
    </div>
  </div>
</div>

<div class="sa-pop" id="saDlvPop">
  <div class="box" style="width:min(980px,96vw)">
    <div class="hd">납품분 검색
      <select id="dvPeriod" style="height:30px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 6px; font-size:12.5px" onchange="saDlvLoad()">
        <option value="1">최근 1년</option><option value="3">최근 3년</option><option value="">전체</option>
      </select>
      <select id="dvSrc" style="height:30px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 6px; font-size:12.5px" onchange="saDlvLoad()">
        <option value="">전체(전표+정산서)</option><option value="TRX">판매전표만</option><option value="MST">정산서만</option>
      </select>
      <button class="sa-btn" id="dvExclBtn" onclick="saDlvToggleExcl()">📋 제외이력보기</button>
      <span style="margin-left:auto"><span class="sa-btn" style="border:0;background:transparent;font-size:18px" onclick="saDlvClose()">✕</span></span>
    </div>
    <div class="bd">
      <div style="display:flex; gap:6px; margin-bottom:8px">
        <input type="text" id="dvQ" placeholder="상품코드·상품명·규격·제조사" style="flex:1; height:32px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px; font-size:13.5px" oninput="saDlvRender()">
        <button class="sa-btn" onclick="saDlvRender()">🔍</button>
      </div>
      <div style="max-height:420px; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px">
        <table>
          <thead><tr>
            <th style="width:46px"><input type="checkbox" id="dvAll" onchange="saDlvAll(this.checked)"></th>
            <th style="width:110px">상품코드</th><th>상품명</th><th style="width:110px">규격</th>
            <th style="width:110px">제조사</th><th style="width:90px">단가</th><th style="width:90px">현재고</th>
            <th style="width:96px">최근거래</th><th style="width:66px">원천</th>
          </tr></thead>
          <tbody id="dvBody"><tr><td colspan="9" class="sa-msg">거래처를 먼저 선택하세요.</td></tr></tbody>
        </table>
      </div>
      <div style="margin-top:8px; font-size:12.5px; color:#3d4d5c">
        체크한 <b>순서대로</b> 명세에 담깁니다. <span id="dvPickInfo" style="color:#137a6c; font-weight:700"></span>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="font-size:12.5px; color:#5a6b7a" id="dvCnt">0건</span>
      <span style="margin-left:auto"></span>
      <button class="sa-btn red" id="dvExclSave" onclick="saDlvExclSave()">🚫 납품분제외</button>
      <button class="sa-btn teal" id="dvOk" onclick="saDlvApply()">확인 — 순서대로 담기</button>
    </div>
  </div>
</div>

<!-- 원장 일자 클릭 → 그 날 매출품목 (2026-07-31) —————————————
     정산서 매출과 판매전표를 함께 보여준다(원장 금액과 같은 원천 selectCustDayDetail).
     [불러오기] 는 '새 전표'로 올린다 — 그 날 전표를 고치는 게 아니다.
     이미 저장된 판매전표를 다시 담아 저장하면 매출이 두 번 잡히므로 확인을 받는다. -->
<div class="sa-pop" id="saDayPop">
  <div class="box" style="width:min(900px,96vw)">
    <div class="hd">원장 — <span id="dyTitle">일자별 매출품목</span>
      <span style="margin-left:auto"><span class="sa-btn" style="border:0;background:transparent;font-size:18px" onclick="saDayClose()">✕</span></span>
    </div>
    <div class="bd">
      <div style="max-height:380px; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px">
        <table>
          <thead><tr>
            <th style="width:90px">구분</th><th style="width:130px">전표·발주</th><th style="width:110px">품목코드</th>
            <th>품목명</th><th style="width:80px">수량</th><th style="width:90px">단가</th><th style="width:100px">금액</th>
          </tr></thead>
          <tbody id="dyBody"><tr><td colspan="7" class="sa-msg">불러오는 중…</td></tr></tbody>
        </table>
      </div>
      <div style="margin-top:8px; font-size:12.5px; color:#3d4d5c">
        <b>합계</b> <span id="dySum" style="color:#c0392b; font-weight:700">0</span>
        <span style="margin-left:12px">* [불러오기] 는 이 품목들을 <b>새 전표</b>로 올립니다. 그대로 저장하면 매출이 한 번 더 잡힙니다.</span>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:8px">
      <span style="margin-left:auto"></span>
      <button class="sa-btn teal" onclick="saDayApply()">⤓ 불러오기</button>
      <button class="sa-btn" onclick="saDayClose()">닫기</button>
    </div>
  </div>
</div>

<!-- 복사저장 설정 팝업 — 지난 전표의 명세를 '다른 일자·다른 거래처'로 복제할 때 쓴다 -->
<%-- 🗑 삭제 전표 (2026-11-25) — 지운 판매전표 목록 + [↩ 되살리기] --%>
<div class="sa-pop" id="saDelPop">
  <div class="box" style="width:min(1120px,96vw)">
    <div class="hd">🗑 삭제 전표 <span id="sdlHead" style="font-weight:400;font-size:12.5px;color:#5a6b7a"></span><span style="margin-left:auto"><span class="sa-btn" style="border:0;background:transparent;font-size:18px" onclick="sdlClose()">✕</span></span></div>
    <div class="bd">
      <%-- 창 안 검색 (2026-11-25 「검색도 가능하게」) — 기간(판매일자 또는 지운 날) + 거래처·품목코드·품목명 --%>
      <div style="display:flex; align-items:center; gap:6px; margin-top:10px; flex-wrap:wrap">
        <input type="date" id="sdlFr" style="height:32px; border:1px solid var(--sa-bd, #d7dee6); border-radius:6px; padding:0 8px; font-size:13.5px">
        <span style="color:#8a97a4">~</span>
        <input type="date" id="sdlTo" style="height:32px; border:1px solid var(--sa-bd, #d7dee6); border-radius:6px; padding:0 8px; font-size:13.5px">
        <input type="text" id="sdlQ" placeholder="거래처 · 품목코드 · 품목명" title="거래처명·거래처코드, 또는 그 전표에 든 품목의 코드·이름으로 찾습니다 (Enter = 조회)" style="flex:1; min-width:200px; height:32px; border:1px solid var(--sa-bd, #d7dee6); border-radius:6px; padding:0 8px; font-size:13.5px" onkeydown="if(event.key==='Enter'){ sdlLoad(); }">
        <button class="sa-btn teal" onclick="sdlLoad()">조회</button>
      </div>
      <div style="max-height:56vh; overflow:auto; border:1px solid var(--sa-bd, #d7dee6); border-radius:6px; margin-top:8px">
        <table><thead><tr><th style="width:92px">판매일자</th><th style="width:52px">번호</th><th>거래처</th><th>품목</th><th style="width:70px" title="그 전표 전 품목의 수량 합 — 줄을 누르면 품목마다 펼쳐집니다">수량(합)</th><th style="width:104px">합계</th><th style="width:128px">지운 때</th><th style="width:76px">지운 사람</th></tr></thead>
          <tbody id="sdlBody"></tbody></table>
      </div>
      <div style="margin-top:8px; color:#3d4d5c; font-size:12.5px">지운 전표는 재고·매출에 들어 있지 않습니다. <b>줄을 누르면 그 전표의 품목</b>이 펼쳐지고, 거기서 <b>되살릴 품목만 체크</b>할 수 있습니다(전체 선택 · 개별 선택 — 목록의 수량은 전 품목 합). 되살리기는 전표 한 건씩입니다 — 펼친 칸의 <b>[↩ 체크한 품목 되살리기]</b>를 누르면 체크한 품목과 전표·출고가 되살아납니다 — 중복 전표였는지는 확인창에서 알려 줍니다.</div>
    </div>
    <div class="ft"><button class="sa-btn" onclick="sdlClose()">닫기</button></div>
  </div>
</div>
<div class="sa-pop" id="saCopyPop">
  <div class="box" style="width:min(620px,94vw)">
    <div class="hd">복사저장 설정 <span style="margin-left:auto"><span class="sa-btn" style="border:0;background:transparent;font-size:18px" onclick="saCopyClose()">✕</span></span></div>
    <div class="bd">
      <div style="display:flex; align-items:center; gap:10px; margin-bottom:12px">
        <span class="sa-btn" style="pointer-events:none; background:#f1f5f4">판매일자선택</span>
        <input type="date" id="cpDt" style="height:32px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px; font-size:13.5px">
      </div>
      <div style="font-weight:700; margin-bottom:6px">거래처선택</div>
      <div style="display:flex; gap:6px; margin-bottom:8px">
        <input type="text" id="cpQ" placeholder="거래처명·코드·별칭·대표자" style="flex:1; height:32px; border:1px solid var(--sa-bd); border-radius:6px; padding:0 8px; font-size:13.5px" oninput="saCopyRender()">
        <button class="sa-btn" onclick="saCopyRender()">🔍</button>
      </div>
      <div style="max-height:280px; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px">
        <table><thead><tr><th style="width:90px">거래처코드</th><th>거래처명</th><th style="width:120px">별칭</th><th style="width:100px">대표자</th><th style="width:90px">담당사원</th></tr></thead>
          <tbody id="cpBody"></tbody></table>
      </div>
      <div style="margin-top:8px; color:#3d4d5c; font-size:12.5px">거래처를 클릭하면 그 거래처·일자로 <b>새 전표</b>가 만들어집니다. 내용을 확인한 뒤 [저장]을 누르세요.</div>
    </div>
    <div class="ft"><button class="sa-btn" onclick="saCopyClose()">닫기</button></div>
  </div>
</div>

<!-- 판매단가 이력 팝업 -->
<div class="sa-pop" id="saHistPop">
  <div class="box">
    <div class="hd">거래처 상품 판매 단가 이력</div>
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
      <div style="max-height:300px; overflow:auto; border:1px solid var(--sa-bd); border-radius:6px">
        <table><thead><tr>
          <th style="width:34px">#</th><th style="width:100px">거래 일자</th><th>거래처</th>
          <th style="width:80px">단가</th><th style="width:70px">Box 수량</th><th style="width:70px">낱개 수량</th>
          <th style="width:80px">전체 수량</th><th style="width:100px">금액</th><th style="width:50px">행사</th><th style="width:50px">반품</th>
        </tr></thead><tbody id="saHistBody"></tbody></table>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center">
      <label style="font-size:12.5px; cursor:pointer"><input type="checkbox" id="hvEvtOnly" onchange="saHistRender()"> 행사만 보기</label>
      <span style="margin-left:auto"><button class="sa-btn" onclick="saHistClose()">✕ 닫기</button></span>
    </div>
  </div>
</div>

<%-- ================= ✉ 매출 거래명세서 이메일 발송 (2026-09-09) =================
     요구 화면 그대로 : 수신자(거래처) 이메일 한 줄 + [직접입력/저장된 주소] 고르기 + [저장] 체크.
     ★[이메일발송] 이 하는 일은 `saMailSend()` **한 곳**에 모아 두었다 —
       · 메일 계정(mail.properties)이 채워져 있으면 **서버가 직접 보낸다**(위너넷 방식).
       · 아직 비어 있으면 **메일 프로그램(mailto)** 으로 넘긴다. 계정이 없어도 기능이 죽지 않는다.
     ★「저장」 = 그 주소를 **거래처 마스터 EMAIL** 에 남긴다(주소 여럿은 세미콜론으로 이어 붙는다). --%>
<div class="sa-pop" id="saMailPop">
  <div class="box" style="width:min(660px,96vw)">
    <div class="hd">✉ 매출 거래명세서 이메일 발송
      <span id="saMailWho" style="font-weight:600; font-size:12.5px; color:#5a6b7a"></span>
      <span style="margin-left:auto"><button class="sa-btn" onclick="saMailClose()">✕</button></span>
    </div>
    <div class="bd" style="padding-top:14px">
      <div style="text-align:center; font-weight:800; color:#37475a; margin-bottom:10px">수신자(거래처) 이메일</div>
      <div class="mail-row">
        <input type="text" class="grow" id="mailTo" placeholder="name@company.co.kr" autocomplete="off">
        <select id="mailPick" style="flex:0 0 150px" onchange="saMailPick()">
          <option value="">직접입력</option>
        </select>
        <label style="flex:0 0 auto; font-size:12.5px; cursor:pointer; white-space:nowrap"
               title="이 주소를 거래처 정보에 남깁니다 — 다음에 이 거래처를 고르면 자동으로 채워집니다">
          <input type="checkbox" id="mailSave"> 저장</label>
      </div>
      <div class="mail-row"><label class="lb">제목</label>
        <input type="text" class="grow" id="mailSubj"></div>
      <div class="mail-row" style="align-items:flex-start"><label class="lb" style="padding-top:6px">하고 싶은 말</label>
        <textarea id="mailMemo" placeholder="비워도 됩니다 — 명세서 안내문과 [명세서 보기] 단추는 자동으로 들어갑니다"></textarea></div>
      <div class="prt-hint" id="mailHint" style="margin-top:2px"></div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:6px">
      <%-- ★[이메일발송]을 맨 앞으로 (2026-09-11 「이메일발송 gmail 뒤로」) — 서버 발송이 되면서 이것이 주 단추가 됐다.
           Gmail·내용 복사는 서버 발송이 안 될 때의 보조 길이라 그 뒤에 둔다. [닫기]만 오른쪽 끝. --%>
      <span style="display:flex; gap:6px">
        <%-- 보내는 동안 잠긴다 (2026-09-10 「보내고 있다 메시지가 없어서 계속 누름」 — 누른 만큼 다 나갔다) --%>
        <button class="sa-btn teal" id="mailSendBtn" onclick="saMailSend()">이메일발송</button>
        <button class="sa-btn" onclick="saMailGmail()" title="Gmail 쓰기 창을 새 탭으로 엽니다 — 받는사람·제목·본문이 채워집니다">Gmail 로 열기</button>
        <button class="sa-btn" onclick="saMailCopy()" title="받는사람·제목·본문을 복사합니다 — 네이버·다음 등 아무 메일에나 붙여 넣으세요">📋 내용 복사</button>
      </span>
      <span style="margin-left:auto; display:flex; gap:6px">
        <button class="sa-btn" onclick="saMailClose()">닫기</button>
      </span>
    </div>
  </div>
</div>

<%-- ================= 거래명세표 출력 조건 (2026-09-09 신설) =================
     ① = 무엇을 찍을지(정렬·금액·단가·잔고·반전·박스단가·단가변동·부가세)
     ② = 어떻게 나눠 찍을지(한 장에 품목 몇 줄 · 공급자용/공급받는자용을 한 장에 모두인지 두 장인지)
     ★[2026-09-11] 바코드·반품실매출·음영·인쇄일시가 늘었다(고객 요청 「회사정보 수정」 ③ — 2026-09-09 「바코드 제외」를 뒤집음, 기본은 아니오).
     ★[2026-09-11] 처음 조건 = 회사 설정(회사 정보 수정 ③) — 종전 localStorage(konetSalesPrt1)는 더 안 쓴다. --%>
<div class="sa-pop" id="saPrtPop">
  <div class="box" style="width:min(900px,96vw)">
    <div class="hd">🖨 거래명세표 출력
      <span id="saPrtWho" style="font-weight:600; font-size:12.5px; color:#5a6b7a"></span>
      <span style="margin-left:auto"><button class="sa-btn" onclick="saPrtClose()">✕</button></span>
    </div>
    <div class="bd" style="padding-top:12px">
      <div class="prt-2">

        <div class="prt-box">
          <%-- ★설명은 제목 옆 ⓘ 와 각 줄 툴팁으로 내렸다 (2026-09-09 「너무 복잡, 간결하게」) —
               긴 ※ 문단이 창 절반을 먹어 정작 조건이 눈에 안 들어왔다. --%>
          <%-- ★처음 값 = 회사 설정(기준정보관리 ▸ 회사 정보 수정 ③ 인쇄 옵션, 2026-09-11) — 어느 PC에서 열어도 같다.
               여기서 바꾼 조건은 이 화면을 닫을 때까지만 기억한다. 늘 쓰려면 [⚙ 회사 기본값으로]. --%>
          <div class="prt-tit">① 출력 조건
            <span class="tipx" title="※ 처음 값은 회사 설정(기준정보관리 ▸ 회사 정보 수정 ③)입니다 — 어느 PC에서 열어도 같습니다.&#10;※ 여기서 바꾼 조건은 이 화면을 닫을 때까지만 기억합니다. 늘 이렇게 찍으려면 [⚙ 회사 기본값으로].&#10;※ 금액 칸의 뜻은 [부가세 출력]이 정합니다 — 예면 「공급가액 + 세액」 두 칸, 아니면 부가세를 더한 「금액」 한 칸이라 품목 합과 하단 합계가 같습니다.">ⓘ</span>
            <button type="button" class="sa-btn" style="height:24px; padding:0 9px; font-size:11.5px; margin-left:auto" onclick="saPrtDefSave()"
                    title="지금 고른 조건(①·②)을 회사 기본값으로 저장합니다 — 다음부터 어느 PC에서 열어도 이 조건으로 시작합니다">⚙ 회사 기본값으로</button>
          </div>
          <div class="prt-r"><span class="lb">정렬</span>
            <label><input type="radio" name="po_ord" value="in" checked> 입력순서</label>
            <label title="상품마스터의 조회순서 → 없으면 상품코드 순"><input type="radio" name="po_ord" value="sort"> 조회번호</label>
          </div>
          <div class="prt-r"><span class="lb">금액</span>
            <label><input type="radio" name="po_amt" value="Y" checked> 출력</label>
            <label title="품목 금액칸과 하단 금액칸을 모두 비웁니다 — 납품 확인용"><input type="radio" name="po_amt" value="N"> 미출력</label>
          </div>
          <div class="prt-r"><span class="lb">단가</span>
            <label><input type="radio" name="po_price" value="Y" checked> 출력</label>
            <label><input type="radio" name="po_price" value="N"> 미출력</label>
          </div>
          <div class="prt-r"><span class="lb">잔고</span>
            <label title="하단 전잔고·잔고 칸에 금액을 찍습니다"><input type="radio" name="po_bal" value="Y"> 출력</label>
            <label><input type="radio" name="po_bal" value="N" checked> 미출력</label>
          </div>
          <div class="prt-r"><span class="lb">반전</span>
            <label title="표 머리글·이름칸을 진한 바탕 + 흰 글자로"><input type="radio" name="po_inv" value="Y"> 예</label>
            <label><input type="radio" name="po_inv" value="N" checked> 아니오</label>
          </div>
          <div class="prt-r"><span class="lb">박스단가</span>
            <label title="단가 칸에 [BOX 단가 = 단가 × 입수량] 을 한 줄 더"><input type="radio" name="po_boxp" value="Y"> 예</label>
            <label><input type="radio" name="po_boxp" value="N" checked> 아니오</label>
          </div>
          <div class="prt-r"><span class="lb">단가변동</span>
            <label title="이 거래처의 직전 판매단가와 다르면 ▲▼ 와 직전단가를 함께 찍습니다(전표를 읽어 옵니다)"><input type="radio" name="po_chg" value="Y"> 예</label>
            <label><input type="radio" name="po_chg" value="N" checked> 아니오</label>
          </div>
          <div class="prt-r"><span class="lb">부가세</span>
            <label title="품목에 [공급가액 + 세액] 두 칸이 서고 하단에도 세액이 찍힙니다"><input type="radio" name="po_vat" value="Y"> 예</label>
            <label title="부가세를 더한 「금액」 한 칸 — 품목 합과 하단 합계가 같아집니다"><input type="radio" name="po_vat" value="N" checked> 아니오</label>
          </div>
          <%-- 회사 정보 수정 ③ 에서 늘어난 넷 (2026-09-11) --%>
          <div class="prt-r"><span class="lb">바코드</span>
            <label title="품명 뒤에 바코드 칸이 섭니다 — 상품의 낱개바코드, 없으면 박스바코드"><input type="radio" name="po_bc" value="Y"> 예</label>
            <label><input type="radio" name="po_bc" value="N" checked> 아니오</label>
          </div>
          <div class="prt-r"><span class="lb" style="letter-spacing:-.5px">반품·실매출</span>
            <label title="하단 메모 줄에 반품액과 실매출액(매출액 − 반품액)을 찍습니다"><input type="radio" name="po_rtn" value="Y"> 예</label>
            <label><input type="radio" name="po_rtn" value="N" checked> 아니오</label>
          </div>
          <div class="prt-r"><span class="lb">음영</span>
            <label title="품목 줄을 한 줄씩 건너 옅게 칠합니다"><input type="radio" name="po_shade" value="Y"> 예</label>
            <label><input type="radio" name="po_shade" value="N" checked> 아니오</label>
          </div>
          <div class="prt-r"><span class="lb">인쇄일시</span>
            <label title="맨 윗줄 오른쪽에 찍은 날짜·시각"><input type="radio" name="po_ptime" value="Y" checked> 예</label>
            <label><input type="radio" name="po_ptime" value="N"> 아니오</label>
          </div>
        </div>

        <div class="prt-box">
          <div class="prt-tit">② 용지 · 매수 (A4 세로)</div>
          <div class="prt-r"><span class="lb">한 장에 품목</span>
            <input type="number" id="po_rows" min="3" max="40" step="1" value="10" style="width:74px" onchange="saPrtRowsSync()"> 줄
            <span style="color:#8a97a4; font-size:11.5px">(빠른선택</span>
            <button type="button" class="sa-btn" style="height:24px; padding:0 8px; font-size:11.5px" onclick="saPrtRows(10)">10</button>
            <button type="button" class="sa-btn" style="height:24px; padding:0 8px; font-size:11.5px" onclick="saPrtRows(15)">15</button>
            <button type="button" class="sa-btn" style="height:24px; padding:0 8px; font-size:11.5px" onclick="saPrtRows(20)">20</button>
            <span style="color:#8a97a4; font-size:11.5px">)</span>
          </div>
          <div class="prt-r" style="align-items:flex-start"><span class="lb" style="padding-top:4px">인쇄 방식</span>
            <span style="display:flex; flex-direction:column; gap:4px">
              <label title="한 장(A4)에 공급받는자용 + 공급자 보관용을 위아래로 — 잘라서 한 부씩 씁니다">
                <input type="radio" name="po_mode" value="both" checked onchange="saPrtModeHint()"> 공급자용 · 공급받는자용 <b>한 장에 모두</b></label>
              <label title="공급받는자용 한 장, 공급자 보관용 한 장 — 모두 두 장">
                <input type="radio" name="po_mode" value="two" onchange="saPrtModeHint()"> 공급자용 · 공급받는자용 <b>두 장으로</b></label>
              <label title="공급받는자용만 한 부"><input type="radio" name="po_mode" value="b1" onchange="saPrtModeHint()"> 공급받는자용만</label>
              <label title="공급자 보관용만 한 부"><input type="radio" name="po_mode" value="r1" onchange="saPrtModeHint()"> 공급자 보관용만</label>
            </span>
          </div>
          <div class="prt-hint" id="po_modeHint"
               title="품목이 [한 장에 품목] 줄 수보다 많으면 장이 늘어나고(1/2 · 2/2), 합계·이하여백은 마지막 장에만 찍힙니다.&#10;A4 실측 — 「한 장에 모두」는 한 부가 종이의 절반이라 12줄까지, 한 장에 한 부로 찍으면 38줄까지."></div>
        </div>
      </div>

      <%-- 공급자(우리 회사) 칸 — 값은 모두 회사 마스터(TBL_COMP_MST)에서 온다.
           ★업태·종목·계좌는 2026-09-09 에 마스터 칸을 새로 만들었다(sql/comp_mst_bizinfo_alter.sql) —
             여기서 고치고 [💾 회사 정보로 저장]을 누르면 서버에 남아 <다른 PC에서도> 같게 찍힌다.
           나머지 칸은 기준정보관리 ▸ 회사/사용자 관리에서 고친다(여기서 고치면 이 브라우저에만 남는다). --%>
      <%-- ★기본은 접어 둔다 (2026-09-09 「간결하게」) — 한 번 채우면 거의 안 바꾸는 칸인데
           펼쳐 두면 창의 절반을 먹어 정작 조건이 눈에 안 들어왔다. 요약 한 줄만 보인다. --%>
      <div class="prt-box" style="margin-top:10px">
        <div class="prt-tit" style="margin-bottom:0">
          <button type="button" class="sa-btn ps-tog" id="psToggle" style="height:24px; padding:0 9px; font-size:11.5px"
                  onclick="saPrtSupToggle()" title="공급자(우리 회사) 칸을 펼쳐 고칩니다">▸ 공급자 칸</button>
          <span id="psSum" style="font-weight:600; font-size:12px; color:#5a6b7a; overflow:hidden; text-overflow:ellipsis; white-space:nowrap"></span>
          <span style="margin-left:auto; display:flex; gap:6px">
            <button type="button" class="sa-btn" style="height:24px; padding:0 9px; font-size:11.5px" onclick="saPrtSupReset()" title="화면에서 고친 것을 버리고 서버에 저장된 회사 정보를 다시 불러옵니다">↺ 다시 읽기</button>
            <button type="button" class="sa-btn teal" style="height:24px; padding:0 9px; font-size:11.5px" onclick="saPrtSupSave()" title="업태·종목·계좌를 회사 정보에 저장합니다 — 다른 PC에서도 같게 찍힙니다">💾 저장</button>
          </span>
        </div>
        <div id="psBox" hidden style="margin-top:10px">
        <div class="prt-sup">
          <div class="f"><label>상호</label><input type="text" id="ps_nm"></div>
          <div class="f"><label>사업자번호</label><input type="text" id="ps_biz"></div>
          <div class="f"><label>성명(대표)</label><input type="text" id="ps_ceo"></div>
          <div class="f"><label style="color:#137a6c">업태 <span style="font-weight:600">· 서버</span></label><input type="text" id="ps_cond"></div>
          <div class="f" style="grid-column:span 2"><label>주소</label><input type="text" id="ps_addr"></div>
          <div class="f" style="grid-column:span 2"><label style="color:#137a6c">종목 <span style="font-weight:600">· 서버</span></label><input type="text" id="ps_item"></div>
          <div class="f" style="grid-column:span 2"><label style="color:#137a6c" title="회사의 기본 계좌입니다. 거래처관리에서 그 거래처에 「계좌」를 적어 두었으면 명세서에는 그 계좌가 찍힙니다">계좌 <span style="font-weight:600">· 서버</span></label><input type="text" id="ps_bank" placeholder="국민은행 (주)코네트 000000-00-000000" title="회사의 기본 계좌 — 거래처에 계좌가 적혀 있으면 명세서에는 그 계좌가 찍힙니다"></div>
          <div class="f" style="grid-column:span 2"><label>연락처</label><input type="text" id="ps_tel"></div>
          <div class="f" style="grid-column:span 4"><label style="color:#137a6c">공지사항 <span style="font-weight:600">· 서버</span> <span style="font-weight:600;color:#8a97a4">(맨 아래 칸에 늘 찍히는 글)</span></label><input type="text" id="ps_notice" placeholder="비워 두면 빈 칸으로 나갑니다"></div>
        </div>
        <div class="prt-hint">
          <b style="color:#137a6c">· 서버</b> 칸(업태 · 종목 · 계좌 · 공지사항)은 <b>[💾 저장]</b>으로 회사 정보에 남아 어느 PC에서도 같게 찍힙니다.
          나머지는 <b>기준정보관리 ▸ 회사/사용자 관리</b>에서 고칩니다. 공급받는자 칸은 <b>거래처 정보</b>에서 그대로 옵니다.
        </div>
        </div>
      </div>
    </div>
    <div class="ft" style="display:flex; align-items:center; gap:6px; flex-wrap:wrap">
      <%-- 보내기 3종 — 저장된 전표만 (링크가 그 전표를 가리키므로). 발주서와 같은 방식이다. --%>
      <span style="display:flex; gap:6px">
        <%-- 보내기는 저장된 전표만 — 받는 쪽은 로그인 없이 그 전표 하나만 보고 인쇄·PDF 저장도 된다(툴팁으로 안내) --%>
        <%-- ★보내는 명세서도 <위에서 고른 조건 그대로> 나간다 (2026-09-10) — 조건은 주소 뒤에 붙어 간다.
             종전에는 공개 페이지가 조건을 고정으로 갖고 있어 미리보기와 받는 쪽 화면이 달랐다. --%>
        <button class="sa-btn kakao" id="saPrtKakao" onclick="saShareKakao()" title="거래처에 카톡으로 보냅니다 — 로그인 없이 열리는 명세서 주소를 카드로 보냅니다.&#10;위에서 고른 출력 조건 그대로 보입니다(미리보기와 같은 모양).&#10;받는 쪽은 그 화면에서 인쇄·PDF 저장도 할 수 있습니다. 저장된 전표만 보낼 수 있습니다.">💬 카톡</button>
        <button class="sa-btn" id="saPrtMail" onclick="saMailOpen()" title="거래처 이메일로 보냅니다 — 수신자 주소를 고르거나 넣고 [저장]을 체크하면 거래처 정보에 남습니다.&#10;위에서 고른 출력 조건 그대로 보입니다(미리보기와 같은 모양).">✉ 이메일</button>
        <button class="sa-btn" id="saPrtLink" onclick="saShareLink()" title="명세서 주소를 복사합니다 — 문자·메신저 어디에나 붙여 넣어 보낼 수 있습니다.&#10;위에서 고른 출력 조건 그대로 보입니다(미리보기와 같은 모양).">🔗 링크</button>
        <%-- 📨 전송이력 단추는 작업 단추 줄(🖨 거래명세표 옆)에 있다 — 2026-09-10 「전송이력 밖으로」 --%>
        <span id="saShareInfo" style="font-size:11.5px; color:#8a97a4; align-self:center"></span>
      </span>
      <span style="margin-left:auto; display:flex; gap:6px">
        <button class="sa-btn" onclick="saPrtGo(false)" title="새 창에 A4 모양으로 그려만 봅니다(인쇄 대화상자는 안 뜹니다)">👁 미리보기</button>
        <button class="sa-btn teal" onclick="saPrtGo(true)">🖨 인쇄</button>
        <button class="sa-btn" onclick="saPrtClose()">닫기</button>
      </span>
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
var _venSum = {};      // 거래처별 총판매·총매입 {s,p} — 팝업에 표시하고 총판매 순으로 정렬(2026-08-04)
/* ── 회사 설정 (기준정보관리 ▸ 회사 정보 수정 「기능」, 2026-09-11 — asset/js/comp-set.js) ──
     기본값 = 종전 동작 그대로라, 설정을 아무도 안 건드리면 이 화면은 예전과 똑같다. */
var KS = window.konetSet || { f:function(){ return null; }, prt:null };
var VAT_DEF   = KS.f('venVat') || '별도';   // 거래처 부가세 구분이 비었을 때 (종전 = 별도)
var PRICE_DEC = KS.f('priceDec') !== 'N';   // 단가 소수점 (종전 = 소수 2자리)
var QTY_DEC   = KS.f('qtyDec') === 'Y';     // 수량 소수점 (종전 = 정수)
var SVC_FLD   = KS.f('svcFld') !== 'N';     // 서비스 칸 보이기
var RMK_FLD   = KS.f('rmkFld') !== 'N';     // 비고 칸 보이기
var BAD_RTN   = KS.f('badRtn') === 'Y';     // 거래구분 「불량반품」 — 금액은 반품처럼 빠지고 재고로는 안 돌아간다
/* 설정 다시 반영 (2026-09-17 「데이터 수정 후 연관 조회 바로 안 됨」) — 셸이 이 화면을 다시 보여 줄 때 konetSetReload() 로
   회사 설정을 새로 읽은 뒤 konetShown 에서 부른다. 이미 담은 줄·고른 거래처는 그대로(새로 담는 줄부터 새 설정). */
function saApplySet(){ VAT_DEF=KS.f('venVat')||'별도'; PRICE_DEC=KS.f('priceDec')!=='N'; QTY_DEC=KS.f('qtyDec')==='Y'; SVC_FLD=KS.f('svcFld')!=='N'; RMK_FLD=KS.f('rmkFld')!=='N'; BAD_RTN=KS.f('badRtn')==='Y'; }
/* 반품 줄인가 — 「불량반품」도 금액·표시 부호는 반품과 같다(재고만 다르다, 서버 saveSalesTrx) */
function isRtn(g){ return g === '반품' || g === '불량반품'; }
/* 고른 거래처의 부가세 설정 '별도'|'포함'|'면세' (TBL_VENDOR_MST.VAT_GB).
   비어 있으면 회사 기본값(VAT_DEF)으로 본다 — 예전 자료는 이 칸이 비어 있는데, 지금까지의 동작이 별도였다. */
var _venVat = VAT_DEF;
/* 고른 거래처의 DC율(%) — DC 사용 = 예 인 거래처만(TBL_VENDOR_MST.DC_YN/DC_RATE). 0 이면 자동 DC 없음 */
var _venDc = 0;
var _prods = [];       // 상품 마스터
var _sph={ cd:'', list:[], idx:-1, mode:false, thead0:null, tm:null };   /* 🔎 품목 판매이력 상태 — saLoad 보다 먼저 있어야 한다 (2026-11-05) */
var _extItems = [];    // 거래처 통보품목(TBL_EXT_ITEM_MST) — 거래처가 준 코드로 찾기용
var _cur = null;       // 선택된 전표(수정 모드)
var _quoteLink = null; // 이 전표가 나온 견적 {quoteSeq, docNo} — 없으면 견적 없는 판매 (2026-10-06)
/* 수정 중인 전표가 '저장된 상태로' 현잔고에 이미 반영해 놓은 금액(판매금액 − 수금액 − 할인액).
   현잔고는 그 전표를 포함해 계산되므로, 거래후잔고를 낼 때 이 값을 빼지 않으면 이중으로 더해진다.
   신규 전표는 0. (2026-07-25 수정 — 전표를 고르면 거래후잔고가 두 배로 뜨던 문제) */
var _curNet = 0;
var _prodTargetRow = -1;

function n(v){ var x = Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x) ? x : 0; }
function fmt(v){ return Math.round(n(v)).toLocaleString(); }
/* 단가 표시용 — 소수점을 살린다(소수 2자리, 2026-08-05 요청·매입등록과 동일). fmt 는 반올림이라 230.5 가 231 로 보였다.
   금액(합계)은 종전대로 정수 반올림(fmt) — DB 도 DECIMAL(18,2)라 소수 2자리까지 저장된다. */
function fmtP(v){ if (!PRICE_DEC) return fmt(v);   // 회사 설정 「단가 소수점 = 아니오」면 정수로 (2026-09-11)
  v = Math.round(n(v)*100)/100; return v.toLocaleString(undefined, {maximumFractionDigits:2}); }
/* 수량 표시 — 회사 설정 「수량 소수점 = 예」면 소수 3자리까지, 아니면 종전대로 정수 (2026-09-11) */
function fmtQ(v){ if (!QTY_DEC) return fmt(v);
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
/* 📥 정산 엑셀 — 매출내역 화면에 있던 버튼을 이 화면으로 옮겼다(2026-08-01 요청).
   ★기능 자체는 옮기지 않았다. 파일 선택·미리보기·저장은 부모(물류관리 셸 logistics_demo2)의 기존 흐름을 그대로 부른다
     — 파서·출고장 인식·중복 파일 판정이 거기 다 있어서, 여기로 복사하면 두 벌이 되어 갈라진다.
   ★확인·저장 창은 화면 전체를 덮는 오버레이라 이 화면 위에 그대로 뜬다. */
function saSlsExcel(){
  try{
    if (window.parent && window.parent !== window && typeof window.parent.konetSlsExcelPick === 'function'){
      if (window.parent.konetSlsExcelPick()) return;
    }
  }catch(e){}   // 부모 접근 불가(단독 창으로 연 경우 등)
  swAlert('정산 엑셀은 <b>물류관리</b> 화면 안에서만 올릴 수 있습니다.<br>왼쪽 메뉴로 들어와 <b>매출 관리 ▸ 판매 등록</b> 에서 다시 눌러 주세요.');
}
function swConfirm(msg, title, okText){
  return new Promise(function(resolve){
    if (!window._confirmBox) { resolve(confirm(String(msg).replace(/<br\s*\/?>/gi,'\n'))); return; }
    _confirmBox({ msg:msg, icon:'❓', okText:okText||'확인',
                  onOk:function(){ resolve(true); }, onCancel:function(){ resolve(false); } });
  });
}
/* 전표 상태 꼬리표 — kind : 'new'(저장하면 새로 등록) · 'edit'(저장하면 그 전표가 바뀐다). txt = 뒤에 붙일 말(일자 / 번호 등) */
function saStateSet(kind, txt){ var el=document.getElementById('saState'); if(!el) return; var ed=(kind==='edit');
  /* 'edit' = 아무것도 안 보인다 (2026-12-24 사용자 「기존수정중 … 내용 제거」) — 어느 전표인지는 위 전표번호 칸·아래 목록의 선택 줄이 말한다 */
  if(ed){ el.className='trx-st'; el.textContent=''; el.title=''; return; }
  el.className='trx-st new'; el.textContent='🆕 신규 전표'+(txt?' — '+txt:''); el.title='새 전표입니다 — [저장]하면 새로 등록됩니다'; }
function post(url, body, isJson){
  return fetch(CTX+url, { method:'POST', credentials:'same-origin',
    headers:{'Content-Type': isJson?'application/json':'application/x-www-form-urlencoded'},
    body: isJson ? JSON.stringify(body) : body });
}
/* ★마감 확정된 달 확인창 (2026-09-16 P2-g) — 거래처별 채권·채무에서 [🔒 이 달 마감 확정]한 달의 전표를 저장·삭제하면
     막지 않고 한 번 묻는다(사용자 방침 「메시지 처리」). 확정 당시 받을금액(스냅샷)과 달라진다는 것을 알리는 것이 목적.
     마감 정보를 못 읽으면(옛 서버 등) 조용히 통과 — 저장은 되어야 한다. 수금등록(rcvReg)의 svClosedAsk 와 같은 규칙. */
function saClosedAsk(dts, what){
  var yms={}; (dts||[]).forEach(function(d){ d=String(d||'').replace(/-/g,''); if(d.length>=6) yms[d.slice(0,4)+'-'+d.slice(4,6)]=1; });
  var ks=Object.keys(yms).sort(); if(!ks.length) return Promise.resolve(true);
  return post('/mangr/settleCloseInfo.do','settleGb=RCV').then(function(r){ return r.json(); })
    .then(function(j){
      var closed={}; ((j&&j.closed)||[]).forEach(function(c){ var y=String(c.closeYm||''); closed[y.slice(0,4)+'-'+y.slice(4,6)]=1; });
      var hit=ks.filter(function(k){ return closed[k]; });
      if(!hit.length) return true;
      return swConfirm('<b>'+hit.join(', ')+'</b> 은 <b>마감 확정</b>된 달입니다.<br><span style="font-size:13px;color:#3d4d5c">그대로 '+what+'하면 확정 당시 받을금액과 달라집니다.<br>(거래처별 채권·채무 ▸ 월별 이력에 차이가 표시됩니다)</span>', null, '그래도 '+what);
    })
    .catch(function(){ return true; });
}

/* ── 초기화 ───────────────────────────────────────────── */
(function init(){
  document.getElementById('saDt').value = today();
  var d = new Date(); d.setMonth(d.getMonth()-1);
  document.getElementById('saFrom').value = d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-01';
  document.getElementById('saTo').value = today();
  saNew();
  saLoadMasters();
  (function(){ var c=document.getElementById('saItl'); if(c && window.konetItl) c.checked = konetItl.on('sa'); })();   /* 상품코드 같이보기 — 지난번에 켜 두었으면 켠 채로 첫 조회 (2026-12-11) */
  saLoad();
  /* 거래처 칸 입력검색 — 고르는 동작은 팝업과 같은 saVenPick() 을 그대로 탄다(잔고·원장·담당자 갱신 포함).
     _vendors 는 saLoadMasters() 가 나중에 채우므로 배열이 아니라 '함수'로 넘긴다. */
  _vendorPick(document.getElementById('saVenNm'), {
    list   : function(){ return _vendors.filter(saVenFit); },   // 거래유형 필터(＋신규/전체 버튼과 같은 기준)
    rank   : function(o){ return (_venSum[o.vendorCd]||{}).s||0; },   // 총판매(정산서+판매전표) 많은 순 — [거래처] 팝업과 같은 기준(2026-08-05)
    onPick : function(o){ saVenPick(o.vendorCd); },
    onClear: function(){ saVenVat(null); saMgrMe(); saVenBal(''); saXrefLoad(''); }
  });
})();

/* 합계 표는 그리드 밖에 있으므로 가로 스크롤을 따라가게 맞춘다 */
(function bindFootScroll(){
  var g = document.getElementById('saGridWrap'), f = document.getElementById('saFootWrap');
  if (g && f) g.addEventListener('scroll', function(){ f.scrollLeft = g.scrollLeft; });
})();

/* 컬럼 폭 조절(2026-08-04 요청) — 머리글 오른쪽 경계를 끌면 그 칼럼이 늘고 준다.
   ★그리드와 합계 표의 colgroup 을 <같이> 바꾼다 — 한쪽만 바꾸면 칸 맞춤이 깨진다.
   ★끌고 나면 두 표의 min-width 를 칼럼 합으로 다시 잡는다 — 안 잡으면 넓힌 만큼
     다른 칼럼이 눌려 전체 폭이 그대로가 된다(table-layout:fixed 의 배분 규칙). */
(function bindColResize(){
  var gw = document.getElementById('saGridWrap'), fw = document.getElementById('saFootWrap');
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
    h.className = 'sa-colrz';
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

/* 회사 설정 「서비스 칸·비고 칸 = 아니오」 (2026-09-11 회사 정보 수정 「기능」) — 그 칸의 폭을 0 으로.
   ★칸을 <지우지 않고> 폭만 0 — 칸 수가 그대로라 그리드·합계 두 colgroup 의 짝(위 bindColResize)이 안 깨진다.
   ★값은 _rows 에 그대로 있어 저장된다(줄에서는 입력칸 대신 빈 칸 td.fh 를 그린다 — saRender). */
(function saFldApply(){
  var hide = [];
  if (!SVC_FLD) hide.push(15);     // 0:No 1:행 2:코드 3:품명 4:규격 5:BOX 6:EA 7:합계 8:출고차감 9:단가 10:금액 11:DC 12:공급가 13:부가세 14:판매금액 15:서비스 16:비고 (출고차감이 들어와 하나씩 밀림 · 2026-10-02)
  if (!RMK_FLD) hide.push(16);
  if (!hide.length) return;
  ['saGridWrap','saFootWrap'].forEach(function(id){
    var w = document.getElementById(id); if (!w) return;
    var cs = w.querySelectorAll('colgroup col'), sum = 0;
    hide.forEach(function(i){ if (cs[i]) cs[i].style.width = '0px'; });
    for (var k = 0; k < cs.length; k++) sum += parseInt(cs[k].style.width, 10) || 0;
    var t = w.querySelector('table'); if (t) t.style.minWidth = sum + 'px';
  });
  var ths = document.querySelectorAll('#saGridWrap thead th');
  hide.forEach(function(i){ if (ths[i]) ths[i].classList.add('fh'); });
  if (!SVC_FLD) { var ts = document.getElementById('tSvc'); if (ts) ts.classList.add('fh'); }
})();

/* 등록내용 새로고침 — 지금 보고 있는 전표를 서버에서 다시 읽는다.
   목록·원장·잔고도 같이 갱신한다. 신규 작성 중이면 목록만 새로 읽는다(입력분은 보존). */
function saReload(){
  var seq = _cur ? _cur.saleSeq : null;
  saLoadMasters();   // ★기준자료도 새로 (2026-09-13) — 다른 화면·다른 PC 에서 고친 상품·거래처·매칭코드를 반영
  saLoad();
  if (seq) {
    post('/mangr/salesTrxDetail.do','saleSeq='+seq).then(function(r){return r.json();}).then(function(j){
      var d = j&&j.data; if(!d){ saNew(); return; }
      saApply(d);
    }).catch(function(){});
  } else {
    var cd = document.getElementById('saVenNm').dataset.cd||'';
    if (cd) saVenBal(cd);
  }
}

/* ★기준자료(상품·거래처·매칭코드)는 화면을 열 때 한 번만 읽으면 안 된다 (2026-08-01 지적:
     "상품 등록하고 다시 로그인하지 않으면 상품검색이 이전 것으로 나온다").
     이 화면은 물류관리 셸 안의 iframe 이라 한 번 뜨면 다시 로드되지 않는다 —
     다른 화면에서 상품·매칭코드를 등록해도 여기 목록은 옛것 그대로였다.
     그래서 상품 선택 팝업을 열 때마다 다시 읽고, 도착하면 열려 있는 목록을 그 자리에서 다시 그린다. */
/* ★창고 셀렉트 (2026-09-16 P3) — 값 = 창고코드, 글자 = 이름. 목록은 /prod/whList.do(사용 중인 창고), 처음엔 기본창고.
     전표를 불러오면 saWhSet(저장된 코드·이름) 으로 맞춘다(옛 전표는 코드가 비어 이름 '물류창고' 만 있다 → 기본창고). */
var _saWh=[];
/* ★기타입고처 (2026-12-29 「판매등록·매입등록에도」) — 창고 관리에서 등록한 받는 곳(TBL_DLV_PLACE). 창고가 아니다 : 콤보 값 'D:코드'.
     · saWhCd()·saWhNmTxt() 는 늘 «진짜 창고»를 준다(열어 둔 전표의 창고 _saDpWh, 새로 골랐으면 기본창고) — 재고·줄 창고·인쇄는 종전 그대로
     · 전표에는 글(이름, 주소)이 DLV_TO 로 남는다. saDpVal() : 글 = 저장 · '' = 비움 · undefined = 안 보냄(목록에 없는 옛 글은 콤보를 바꾸기 전엔 지킨다) */
var _saDp=[], _saDpWh='', _saDpChg=false;
function saDpIs(){ var e=document.getElementById('saWhNm'); return !!e && String(e.value||'').indexOf('D:')===0; }
function saDpTxt(d){ return d.dlvNm+(d.dlvAddr?', '+d.dlvAddr:''); }
function saDpOf(){ var v=document.getElementById('saWhNm').value; return _saDp.filter(function(d){ return 'D:'+d.dlvCd===v; })[0]||null; }
function saDpOpts(){ return _saDp.length ? '<optgroup label="기타입고처">'+_saDp.map(function(d){ return '<option value="D:'+esc(d.dlvCd)+'" title="'+esc(saDpTxt(d))+'">'+esc(d.dlvNm)+'</option>'; }).join('')+'</optgroup>' : ''; }
function saDpHit(t){ t=String(t||'').trim(); if(!t) return null; var nm=t.split(',')[0].trim();
  return _saDp.filter(function(d){ return saDpTxt(d)===t; })[0] || _saDp.filter(function(d){ return d.dlvNm===nm; })[0] || null; }
function saDpVal(){ if(saDpIs()){ var d=saDpOf(); return d ? saDpTxt(d) : undefined; } return (_cur && _cur.dlvTo && !_saDpChg) ? undefined : ''; }
function saDpReal(){ return _saWh.filter(function(w){ return _saDpWh && w.whCd===_saDpWh; })[0] || _saWh.filter(function(w){ return w.defaultYn==='Y'; })[0] || _saWh[0] || null; }
function saDpMark(){
  var e=document.getElementById('saWhNm'), h=document.getElementById('saDpNote'); if(!e) return; var on=saDpIs(), d=on?saDpOf():null, w=on?saDpReal():null;
  e.style.background=on?'#f3ecff':''; e.style.color=on?'#6b3fa0':''; e.style.borderColor=on?'#c9b3ea':'';
  Array.prototype.forEach.call(e.querySelectorAll('option, optgroup'), function(o){ o.style.background=on?'#fff':''; o.style.color=on?'#1f2a37':''; });
  if(h){ h.textContent=on?' · 재고 '+((w||{}).whNm||'기본창고'):''; h.title=d?saDpTxt(d):''; } }
function saDpChange(){ _saDpChg=true; _saDpWh=''; saDpMark(); }
function saDpOff(){ if(saDpIs()){ var w=saDpReal(); saWhSet(w?w.whCd:'', ''); } _saDpChg=false; }   /* 새 전표·복사 — 앞 전표의 기타입고처가 따라가지 않게 */
function saDpCell(o){ var t=String(o.dlvTo||'').trim(); return t ? '<span style="color:#6b3fa0;font-weight:700" title="'+esc('기타입고처 : '+t+'\n재고 : '+(o.whNm||''))+'">📍 '+esc(t.split(',')[0])+'</span>' : esc(o.whNm); }
function saDpBad(t){ var j={}; try{ j=JSON.parse(t); }catch(e){} return j.dlvFail===true; }
var saDPBAD='<br><span style="font-size:12.5px;color:#c0392b">⚠ 기타입고처는 저장되지 않았습니다(전표는 저장됨)</span>';
function saWhLoad(){
  post('/prod/dlvPlaceList.do','useOnly=Y').then(function(r){ return r.json(); }).then(function(j){ if(j&&j.ok==='Y') _saDp=j.data||[]; }).catch(function(){}).then(saWhLoad2); }
function saWhLoad2(){
  fetch(CTX+'/prod/whList.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'useOnly=Y' })
    .then(function(r){ return r.json(); }).then(function(j){
      _saWh=(j&&j.data)||[]; var e=document.getElementById('saWhNm'); if(!e) return;
      var cur=e.value;
      e.innerHTML=_saWh.map(function(w){ return '<option value="'+w.whCd+'"'+(w.defaultYn==='Y'?' data-def="1"':'')+'>'+w.whNm+'</option>'; }).join('')+saDpOpts();
      if(cur && Array.prototype.some.call(e.options, function(o){ return o.value===cur; })){ e.value=cur; saDpMark(); } else if(_cur) saWhSet(_cur.whCd, _cur.whNm, _cur.dlvTo); else saWhSet('','');
    }).catch(function(){});
}
function saWhCd(){ var e=document.getElementById('saWhNm'); if(saDpIs()) return (saDpReal()||{}).whCd||''; return e ? (e.value||'') : ''; }
function saWhNmTxt(){ var e=document.getElementById('saWhNm'); if(saDpIs()) return (saDpReal()||{}).whNm||''; return (e && e.selectedIndex>=0) ? e.options[e.selectedIndex].text : ''; }
function saWhSet(cd, nm, dlv){
  var e=document.getElementById('saWhNm'); if(!e) return;
  var dp=saDpHit(dlv); _saDpChg=false; _saDpWh=dp?(cd||''):'';
  if(dp){ e.value='D:'+dp.dlvCd; saDpMark(); return; }   /* 기타입고처가 적힌 전표 (2026-12-29) */
  var hit=_saWh.filter(function(w){ return cd && w.whCd===cd; })[0] || _saWh.filter(function(w){ return nm && w.whNm===nm; })[0]
        || _saWh.filter(function(w){ return w.defaultYn==='Y'; })[0] || _saWh[0];
  if(hit) e.value=hit.whCd;
  saDpMark();
}
function saLoadMasters(){
  saWhLoad();                                                     // 창고 목록(2026-09-16 P3)
  post('/vendor/selectVendorMst.do','').then(function(r){return r.json();}).then(function(j){ _vendors=(j&&j.data)||[]; }).catch(function(){});
  /* 거래처 팝업용 — 거래처별 총판매·총매입(2026-08-04). 표시 + 총판매 순 정렬에 쓴다.
     못 받아와도 팝업은 이름순·금액 0 으로 그대로 뜬다. */
  post('/vendor/vendorTrxSum.do','').then(function(r){return r.json();}).then(function(j){
    _venSum = {};
    ((j&&j.data)||[]).forEach(function(o){
      /* 총판매 = 정산서(settleAmt) + 판매전표(trxAmt) — 내역은 칸에 마우스를 올리면 보인다 */
      _venSum[o.vendorCd] = { s:n(o.saleAmt), p:n(o.purchAmt), st:n(o.settleAmt), tx:n(o.trxAmt) };
    });
    }).catch(function(){});
  /* ★계약단가 (2026-10-27 사용자 「판매등록에도 계약단가 우선 적용」) — 상품코드 등록의 계약 이력(TBL_PROD_CONTRACT)을 한 번 읽어 둔다.
       판매일자에 유효한 계약(납품 시작 ≤ 판매일 ≤ 납품 종료, 종료가 비면 무기한)이 있으면 그 계약단가가 «거래처 최근 단가»보다 앞선다.
       실패해도 조용히 — 그때는 종전대로(마스터 → 최근 단가). */
  post('/prod/contractList.do','').then(function(r){return r.json();}).then(function(j){
    var m={}; ((j&&j.data)||[]).forEach(function(c){ var cd=String(c.prodCd||''); if(cd) (m[cd]=m[cd]||[]).push(c); }); _saCt=m;
  }).catch(function(){});
  post('/prod/prodList.do','findData=').then(function(r){return r.json();}).then(function(j){
    /* ★거래중지된 코드 — **빼지 않고 표시한다** (2026-08-17 지시 "중지일 표시").
       종전에는 목록에서 뺐는데, 그러면 ***왜 안 보이는지 알 수 없다***("있는 코드인데 검색이 안 된다").
       ⇒ 보여 주고 「중지」와 중지일을 적어 **고를 수 없게** 만든다(줄 클릭도 막는다).
       실제 차단은 언제나 서버(저장 관문)가 전표일자로 판정한다. */
    _prods=(j&&j.data)||[];
    saProdRefreshed();
  }).catch(function(){});
  /* 거래처 매칭코드 — 상품 선택 팝업에서 '거래처가 준 코드'로도 찾기 위한 목록 (2026-08-01) */
  post('/prod/extItemList.do','').then(function(r){return r.json();}).then(function(j){ _extItems=(j&&j.data)||[]; saProdRefreshed(); }).catch(function(){});
}
/* 새로 읽은 목록이 도착했을 때 — 팝업이 열려 있으면 그 자리에서 다시 그린다(닫혀 있으면 아무 일 없음) */
function saProdRefreshed(){
  var p=document.getElementById('saProdPop');
  if(p && p.classList.contains('on')) saProdRender();
}
/* ★다시 보일 때 기준자료를 새로 읽는다 (2026-09-13 「기존 정보 바꿔도 적용 안 돼 로그아웃했다 들어가야」)
     종전에는 상품 선택 팝업·카톡 창을 열 때만 다시 읽어, 명세 칸에 코드를 바로 치거나(입력검색)
     거래처를 입력검색으로 고르면 옛 목록(옛 품명·입수·판매가·거래처 DC율…)을 그대로 썼다.
     셸(logiFrame)이 이 화면을 다시 보여 줄 때 부른다 — 다른 메뉴에서 고치고 돌아오면 바로 새것이다.
   ★이미 담은 명세 줄은 건드리지 않는다 — 새로 담는 줄부터 새 정보(저장된 전표를 몰래 바꾸지 않는다).
   ★연달아 불려도 3초 안에는 한 번만 읽는다. */
var _saMastersAt=0;
window.konetShown=function(){
  if(Date.now()-_saMastersAt<3000) return;
  _saMastersAt=Date.now();
  saApplySet();      // 회사 설정(셸이 바로 앞에서 konetSetReload 로 새로 읽어 둔 것) — 2026-09-17
  saLoadMasters();
};

/* ── 전표 입력 ────────────────────────────────────────── */
function saNew(){
  saDpOff();
  _cur = null; _curNet = 0; _rows = [];
  _shareUrl = '';                 /* 전표가 바뀌면 공개 주소도 다시 받는다 (2026-09-09) */
  _xrefNm = {};                       // 거래처가 비워지므로 그 거래처 표기표도 비운다
  document.getElementById('saVenNm').value=''; document.getElementById('saVenNm').dataset.cd='';
  saMgrMe();
  document.getElementById('saRemark').value=''; document.getElementById('saPayAmt').value='0'; document.getElementById('saDcAmt').value='0';
  document.getElementById('saDlvDt').value='';
  saStateSet('new', '');
  _quoteLink = null; saQtTag();          // 새 전표는 견적 연결 없음 (2026-10-06)
  for (var i=0;i<5;i++) _rows.push(emptyRow());
  saRender(); saNextNo();
  Array.prototype.forEach.call(document.querySelectorAll('#saListBody tr'), function(tr){ tr.classList.remove('on'); });
  saFocusFirstProd();                    // 진입 즉시 첫 상품칸에 커서(2026-08-04)
}
/* ── 계약단가 (2026-10-27) ── _saCt = 품목코드 → 계약 줄들. 판매일자(없으면 오늘) 기준 «납품 시작이 그날 이전인 계약 중 가장 늦은 것».
     ★납품 종료일은 보지 않는다 (같은 날 사용자 「a로 맞춰줘」) — 삼성 출고·마감이 판매가 이력을 「적용일 <= 납품일 중 최신」으로 집고 종료일을 안 보므로
       판매 등록도 같게 : 만료돼도 다음 계약이 들어올 때까지 마지막 계약단가를 쓴다. 상품 판매단가도 만료 때 되돌리지 않는다(2026-10-01 결정). */
var _saCt={};
function saCtDay(){
  var d=String((document.getElementById('saDt')||{}).value||'').replace(/-/g,'');
  if(d.length!==8){ var t=new Date(); d=''+t.getFullYear()+('0'+(t.getMonth()+1)).slice(-2)+('0'+t.getDate()).slice(-2); }
  return d;
}
function saCtOf(cd){
  var l=_saCt[String(cd||'')]; if(!l||!l.length) return null;
  var d=saCtDay();
  var best=null; l.forEach(function(c){ var fr=String(c.frDt||'');
    if(fr && fr<=d && n(c.contractPrice)>0 && (!best || fr>String(best.frDt))) best=c; });
  return best;
}
/* 줄에 계약단가를 넣는다 — 넣었으면 true. 표시는 «안 보이는» 칸(_ct)에 둔다 : 저장 때 줄이 통째로 서버에 가므로 모르는 칸을 싣지 않는다 */
function saCtApply(o){
  var c=o&&saCtOf(o.prodCd); if(!c){ if(o) Object.defineProperty(o,'_ct',{ value:null, writable:true, configurable:true, enumerable:false }); return false; }
  o.unitPrice=n(c.contractPrice);
  Object.defineProperty(o,'_ct',{ value:c, writable:true, configurable:true, enumerable:false });
  return true;
}
/* noFile = 계약을 올린 엑셀 파일명을 빼고 (상품을 줄에 넣을 때 알림용 — 파일명만 보면 무슨 글인지 모른다, 2026-12-24) */
function saCtTip(c, noFile){ var exp=(c.toDt && String(c.toDt)<saCtDay());
  return '계약단가 '+fmt(c.contractPrice)+' · 납품 '+fmtDt(c.frDt)+(c.toDt?' ~ '+fmtDt(c.toDt):' ~')+(exp?' (계약 만료 — 다음 계약 전까지 마지막 계약단가)':'')+(c.srcFile && !noFile?' · '+c.srcFile:''); }
function emptyRow(){ return { prodCd:'', prodNm:'', spec:'', packQty:1, boxQty:0, eaQty:0, qty:0, unitPrice:0, amt:0, dcAmt:0,
                              supplyAmt:0, vatAmt:0, totAmt:0, serviceQty:0, stockCutQty:0, remark:'', eventYn:'N', trxGb:'판매', taxGb:'과세' }; }
function saNextNo(){
  var dt = document.getElementById('saDt').value;
  if (!dt || _cur) return;
  post('/mangr/salesTrxNextNo.do','saleDt='+encodeURIComponent(dt))
    .then(function(r){return r.json();}).then(function(j){ document.getElementById('saNo').value = (j&&j.data)||'0001'; })
    .catch(function(){ document.getElementById('saNo').value='0001'; });
}
/* 명세 그리드도 매출내역과 같은 방식 — 8행씩 보여주고 스크롤하면 이어붙인다(2026-07-25 요청).
     · 화면에 안 그려진 행도 _rows 에 그대로 있어 저장에는 전부 들어간다(입력값 보존).
     · 편집으로 다시 그릴 때 이미 펼친 만큼(_pShown)은 유지한다 — 안 그러면 보던 줄이 접힌다. */
// (PU_ROWS·_pShown·_pBound 선언은 파일 위 전역 블록으로 옮겼다 — init() 보다 먼저 값이 있어야 한다)
function saGridMore(cnt){
  if (_pShown >= _rows.length) return;
  _pShown = Math.min(_pShown + (cnt||PU_ROWS), _rows.length);
  saRender();
}
function saGridBind(){
  var g = document.getElementById('saGridWrap');
  if (!g || _pBound) return; _pBound = true;
  g.addEventListener('scroll', function(){
    if (_pShown >= _rows.length) return;
    if (g.scrollTop + g.clientHeight >= g.scrollHeight - 30) saGridMore();
  });
}
function saGridPager(){
  /* 안내 줄·[모두 표시] 없음 (2026-09-10) — 명세를 전부 그리므로 알릴 것이 없다. 자리(div)는 남겨 두되 숨긴다 */
  var el = document.getElementById('saGridPager');
  if (el) { el.innerHTML = ''; el.style.display = 'none'; }
}
/* ★내용이 없으면 [저장]·[거래명세표]·[삭제하기]를 잠근다 (2026-09-09 요청, 삭제는 같은 날 추가) —
     종전에는 눌러야 「상품을 한 줄 이상 입력하세요」가 떴다. 못 누르는 것이 먼저 보이는 편이 낫다.
   · 저장      = 거래처 + 품목 한 줄 이상   (saSave 의 관문과 같은 조건)
   · 거래명세표 = 품목 한 줄 이상            (saPrtOpen 의 관문과 같은 조건)
   · 삭제하기   = **저장된 전표를 고른 상태** (saDelete 의 관문과 같은 조건 — 화면에 친 것은 지울 게 없다)
     ⇒ 지우고 나면 saNew() 로 신규 전표가 되므로 <삭제 직후 저절로 잠긴다>(2026-09-09 「삭제해서 하나도 없을때」).
   ⚠각 함수의 관문 검사는 그대로 둔다 — 단축키(Ctrl+S)나 다른 길로 들어올 수 있다. */
function saBtnState(){
  var items = _rows.filter(function(o){ return o.prodCd; }).length;
  var ven   = !!(document.getElementById('saVenNm').dataset.cd || '');
  var saved = !!(_cur && _cur.saleSeq);
  var b1 = document.getElementById('saBtnSave'), b2 = document.getElementById('saBtnPrt'),
      b3 = document.getElementById('saBtnDel');
  if (b1){
    b1.disabled = !(ven && items);
    b1.title = b1.disabled ? (!ven ? '거래처를 먼저 고르세요.' : '상품을 한 줄 이상 입력하세요.') : '';
  }
  if (b2){
    b2.disabled = !items;
    b2.title = b2.disabled ? '출력할 명세가 없습니다 — 품목을 입력하거나 아래 목록에서 전표를 고르세요.'
                           : '지금 화면의 명세를 거래명세표(A4)로 출력합니다 — 출력 조건을 먼저 고릅니다';
  }
  if (b3){
    b3.disabled = !saved;
    b3.title = b3.disabled ? '지울 전표가 없습니다 — 아래 목록에서 저장된 전표를 먼저 고르세요.'
                           : '이 전표를 지웁니다 — 재고(수불원장)에서 빠졌던 출고도 함께 되돌아옵니다.';
  }
}
/* 저장 전 새 줄 — 기존 전표(_cur)를 연 채 새로 넣은 줄. 저장된 줄은 서버가 dtlSeq 를 실어 보낸다(가져오기·복사로 만든 줄은 emptyRow() 라 없다).
   새 전표(_cur 없음)는 모든 줄이 저장 전이라 따로 칠하지 않는다 — 위 꼬리표가 «신규»다 */
function saIsNewLn(o){ return !!(_cur && o && o.prodCd && !o.dtlSeq); }
function saNewLnPaint(){ var el=document.getElementById('saNewLn'); if(!el) return; var c=0; if(_cur) _rows.forEach(function(o){ if(saIsNewLn(o)) c++; });
  el.textContent = c ? '🟩 새로 넣은 줄 '+c+' · 저장 전' : ''; el.title = c ? '초록 줄은 아직 저장되지 않았습니다 — [저장]해야 이 전표에 들어갑니다' : ''; }
function saRender(){
  saNewLnPaint();
  var _keep = saCaptureFocus();          // 다시 그려도 커서가 있던 칸을 유지(2026-08-04 키보드 입력)
  var h = '';
  /* ★명세는 <전부> 그린다 (2026-09-10 요청 「판매등록도 동일하게」) — 8행씩 이어붙이던 규칙과 [모두 표시] 단추를 걷고 표 안 스크롤만 남긴다.
       _pShown 은 다른 코드(줄 끼우기 등)가 아직 보므로 늘 전체로 맞춰 둔다. */
  _pShown = _rows.length;
  _rows.slice(0, _pShown).forEach(function(o,i){
    /* 반품 줄은 **줄 전체를 빨간색**으로 (2026-08-03 요청) — 거래구분 칸만 봐서는
         여러 줄 중 어느 것이 반품인지 눈에 안 들어온다. 글자색은 CSS(tr.ret)에서 준다. */
    var sg = isRtn(o.trxGb) ? -1 : 1;   // 표시 부호 — 반품(불량반품 포함) 줄은 −로 보인다(값은 양수, 매입등록과 동일 2026-09-05)
    h += '<tr class="'+(isRtn(o.trxGb) ? 'ret' : '')+(saIsNewLn(o) ? ' newln" title="저장 전 — 이 전표에 새로 넣은 줄입니다. [저장]해야 반영됩니다' : '')+'">'
      /* 맨 앞 순번 — 화면에 보이는 줄 번호(1부터). 저장 자료가 아니라 표시용이라
         줄을 지우거나 순서를 바꾸면 자동으로 다시 매겨진다. */
      + '<td class="no">'+(i+1)+'</td>'
      /* 행 조작 — 주문 받은 순서대로 넣기 위한 열(2026-07-31).
           ＋ = 이 줄 '위'에 빈 줄 삽입 / ▲▼ = 순서 바꾸기.
         (예전 ＋ 는 상품선택이었다. 상품선택은 아래 상품코드 칸을 눌러 그대로 쓴다) */
      + '<td class="ops">'
      +   '<span class="del" title="이 줄 삭제" onclick="saDelRow('+i+')">✖</span>'   // 번호 바로 뒤 (2026-09-10 — 종전 맨 끝)
      +   '<span title="이 줄 위에 새 줄 삽입" onclick="saInsRow('+i+')">＋</span>'
      +   '<span title="한 줄 위로" onclick="saMoveRow('+i+',-1)">▲</span>'
      +   '<span title="한 줄 아래로" onclick="saMoveRow('+i+',1)">▼</span>'
      + '</td>'
      /* 상품코드 = 우리 코드. 그 아래 작게 '거래처가 부르는 코드'(매칭코드)를 함께 보여 준다(2026-08-01).
         수동 판매는 주문서에 적힌 대로 넣고 확인해야 해서, 우리 코드만 보이면 대조가 안 된다.
         ★빈 줄은 '상품코드 칸에 직접 입력검색'(2026-08-04) — 칸에 쳐서 ↑↓·Enter 로 고른다(saPin*).
           고르면 그 행에 담기고 커서가 BOX수량 칸으로 넘어간다(2026-09-10, 종전 EA수량). [🔍]는 종전 상품 선택 팝업. */
      + (o.prodCd
          ? '<td data-ppc="'+esc(o.prodCd)+'">'+(window.ppvThumb?window.ppvThumb(o.prodCd):'')+'<span class="lnk" title="클릭 → 다른 상품으로 바꾸기" onclick="saProdOpen('+i+')">'+esc(o.prodCd)+'</span>'
              /* 매칭으로 골라 넣은 행만 그 코드를 보여 준다 — 원코드로 넣었으면 표시가 없다(구별) */
              + (o.extCd ? '<div style="font-size:11px;color:#274b8f;margin-top:1px" title="거래처가 부르는 품목코드 (매칭코드)로 넣었습니다">🔖 '+esc(o.extCd)+'</div>' : '')
              + '</td>'
          : '<td class="txt" style="padding:2px 3px"><div style="display:flex;align-items:center;gap:2px">'
              + '<input class="saPin" data-r="'+i+'" data-f="prod" placeholder="상품검색" autocomplete="off"'
              +   ' oninput="saPinInput(this)" onkeydown="saPinKey(this,event)" onblur="saPinBlur()"'
              +   ' style="width:100%;border:0;background:transparent;font-size:13.5px;text-align:left;padding:4px 2px">'
              + '<span class="lnk" title="상품 선택 팝업으로 찾기" style="font-size:12px" onclick="saProdOpen('+i+')">🔍</span>'
              + '</div></td>')
      /* 품명 클릭 = 그 거래처의 판매단가 이력. 찾기 쉽게 📈 아이콘을 붙였다(2026-07-25)
         ★거래처 표기로 바뀐 품명은 🔗 로 표시하고 우리 품명은 hover 로 함께 보여 준다(2026-08-01).
           출고는 요청한 이름으로 나가야 하지만, 우리가 무엇을 파는지도 화면에서 잃으면 안 된다. */
      + '<td class="txt">'+ (function(){
            if(!o.prodNm) return '';
            var our = saOurNm(o.prodCd), alias = (our && our !== o.prodNm);
            return '<span class="lnk" onclick="saHistOpen('+i+')" title="'
              + (alias ? '거래처가 요청한 품명입니다 (우리 품명: '+esc(our)+')&#10;' : '')
              + '클릭 → 이 거래처의 판매단가 이력(최대 3년)">'+esc(o.prodNm)+'</span>'
              + (alias ? ' <span title="거래처 요청 품명 — 이 이름으로 출고됩니다 (우리 품명: '+esc(our)+')" style="cursor:help">🔗</span>' : '')
              + ' <span class="hist" onclick="saHistOpen('+i+')" title="판매단가 이력 보기">📈</span>';
          })() +'</td>'
      + '<td class="txt">'+ (o.packQty?('['+fmt(o.packQty)+']'):'') + esc(o.spec) +'</td>'
      /* 반품 줄은 수량·금액을 「−」로 보여 준다 — 저장값은 양수(규칙), 표시만 부호를 붙인다(매입등록과 동일, 2026-09-05) */
      + '<td><input inputmode="'+(QTY_DEC?'decimal':'numeric')+'" data-r="'+i+'" data-f="boxQty" value="'+(n(o.boxQty)*sg)+'" onchange="saSet('+i+',\'boxQty\',this.value)"></td>'
      + '<td><input inputmode="'+(QTY_DEC?'decimal':'numeric')+'" data-r="'+i+'" data-f="eaQty" value="'+(n(o.eaQty)*sg)+'" onchange="saSet('+i+',\'eaQty\',this.value)"></td>'
      + '<td class="num">'+fmtQ(n(o.qty)*sg)+'</td>'
      /* 출고차감 (2026-10-02) — 값이 있으면 주황으로 도드라지게 + 「재고에서는 n 만 나갑니다」 */
      + '<td><input inputmode="'+(QTY_DEC?'decimal':'numeric')+'" data-r="'+i+'" data-f="stockCutQty" value="'+(n(o.stockCutQty)?n(o.stockCutQty):'')+'" placeholder="0"'
      +   (n(o.stockCutQty)>0 ? ' style="color:#b45309;font-weight:700;background:#fff7e6" title="재고에서는 '+fmtQ(n(o.qty)-n(o.stockCutQty))+' 만 '+(isRtn(o.trxGb)?'돌아옵니다':'나갑니다')+' (합계수량 '+fmtQ(o.qty)+' − 출고차감 '+fmtQ(o.stockCutQty)+'). 금액·거래명세서는 합계수량 그대로입니다"'
                              : ' title="재고에서 덜 나가게 할 수량 — 금액·거래명세서는 합계수량 그대로이고 재고만 (합계수량 − 출고차감)으로 나갑니다"')
      +   ' onchange="saSet('+i+',\'stockCutQty\',this.value)"></td>'
      /* 단가·DC 는 천단위 콤마로 보여 준다(2026-08-04 "단가 단위구분") — n() 이 콤마를 지우므로 계산은 그대로다 */
      + '<td><input inputmode="'+(PRICE_DEC?'decimal':'numeric')+'" data-r="'+i+'" data-f="unitPrice" value="'+fmtP(o.unitPrice)+'" onchange="saSet('+i+',\'unitPrice\',this.value)"></td>'
      + '<td class="num">'+fmt(n(o.amt)*sg)+'</td>'
      /* DC 칸 — 거래처 DC율로 저절로 들어간 값이면 옅은 파랑 + 툴팁 (2026-09-11). 손으로 고치면 그 줄은 자동 계산을 멈춘다 */
      + '<td><input inputmode="numeric" data-r="'+i+'" data-f="dcAmt" value="'+fmt(o.dcAmt)+'"'
      +   (o._dcByAuto ? ' style="color:#1d4ed8" title="거래처 DC율 '+_venDc+'% 로 자동 계산 — 손으로 고치면 이 줄은 자동 계산을 멈춥니다"' : '')
      +   ' onchange="saSet('+i+',\'dcAmt\',this.value)"></td>'
      + '<td class="num">'+fmt(n(o.supplyAmt)*sg)+'</td>'
      + '<td class="num">'+fmt(n(o.vatAmt)*sg)+'</td>'
      + '<td class="num">'+fmt(n(o.totAmt)*sg)+'</td>'
      /* 서비스·비고 칸 — 회사 설정으로 숨기면 빈 칸(폭 0)만 남긴다. 값은 _rows 에 그대로 있어 저장된다 (2026-09-11) */
      + (SVC_FLD ? '<td><input inputmode="numeric" data-r="'+i+'" data-f="serviceQty" value="'+n(o.serviceQty)+'" onchange="saSet('+i+',\'serviceQty\',this.value)"></td>' : '<td class="fh"></td>')
      + (RMK_FLD ? '<td><input class="txt" data-r="'+i+'" data-f="remark" value="'+esc(o.remark)+'" onchange="saSet('+i+',\'remark\',this.value)"></td>' : '<td class="fh"></td>')
      + '<td><input type="checkbox" '+(o.eventYn==='Y'?'checked':'')+' onchange="saSet('+i+',\'eventYn\',this.checked?\'Y\':\'N\')"></td>'
      + '<td><select onchange="saSet('+i+',\'trxGb\',this.value)" style="border:0;background:transparent;font-size:12.5px">'
      +   '<option '+(o.trxGb==='판매'?'selected':'')+'>판매</option><option '+(o.trxGb==='반품'?'selected':'')+'>반품</option>'
      /* 불량반품 — 회사 설정이 켜져 있거나, 이미 불량반품으로 저장된 줄이면 보인다(끈 뒤에도 옛 줄이 판매로 둔갑하지 않게) */
      +   ((BAD_RTN || o.trxGb==='불량반품') ? '<option '+(o.trxGb==='불량반품'?'selected':'')+' title="금액은 반품처럼 빠지고 재고로는 돌아가지 않습니다">불량반품</option>' : '')
      +   '</select></td>'
      + '</tr>';
  });
  document.getElementById('saBody').innerHTML = h;
  saGridBind(); saGridPager();
  saCalc();
  saBtnState();                          // 내용이 없으면 [저장]·[거래명세표] 잠금 (2026-09-09)
  saRestoreFocus(_keep);                 // _focusNext 가 있으면 그 칸으로, 없으면 있던 칸 그대로
}
function saSet(i, k, v){
  var o = _rows[i]; if(!o) return;
  o[k] = (k==='remark'||k==='eventYn'||k==='trxGb') ? v : n(v);
  /* 회사 설정(2026-09-11) — 단가·수량 소수점을 안 쓰면 친 값을 반올림한다 */
  if (k==='unitPrice' && !PRICE_DEC) o[k] = Math.round(o[k]);
  if ((k==='boxQty'||k==='eaQty') && !QTY_DEC) o[k] = Math.round(o[k]);
  if (k==='stockCutQty') { o[k] = Math.abs(o[k]); if (!QTY_DEC) o[k] = Math.round(o[k]); }   /* 출고차감 — 양수만. 합계수량을 넘으면 saCalcRow 가 합계수량으로 자른다 (2026-10-02) */
  if (k==='dcAmt') { o._dcAuto = false; o._dcByAuto = false; }   // DC 를 손으로 고치면 그 줄은 자동 DC 를 멈춘다
  /* ★수량에 음수를 치면 「반품 + 양수」로 (2026-09-05, 매입등록과 같은 규칙) — 줄이 음수면 합계·저장 머리·SQL 에서
       「반품이면 −」가 한 번 더 붙어 부호가 두 번 뒤집힌다(매입등록 2026-07-29/0005 실사고) */
  if ((k==='boxQty'||k==='eaQty') && o[k] < 0) { o[k] = Math.abs(o[k]); if (!isRtn(o.trxGb)) o.trxGb = '반품'; }
  /* ★[2026-09-10 변경] BOX 를 쳐도 EA 는 따라오지 않는다 — 합계수량 = BOX × 입수 + EA (매입등록과 같은 규칙).
       종전(2026-08-01 확정)은 「BOX 1 → EA 1 · 합계 1, 입수로 환산 안 함」이었다 — 사용자 요청
       「box 수량 치면 상품코드에 입수수량 곱해서 합계수량해서 단가계산」으로 뒤집었다. 옛 전표는 saApply 가 보정한다. */
  saCalcRow(o);
  if (i === _rows.length-1 && o.prodCd) saEnsureTail();   // 마지막 줄을 쓰면 새 줄 자동 추가(그 줄이 보이게)
  saRender();
}
/* 담당자 = 저장하는 로그인 사용자 (2026-11-11 사용자 「로그인 사용자로 바꿔줘요」) — 거래처 담당자는 더 이상 안 옮긴다. 서버(save 관문)가 새 전표엔 로그인 사용자를, 고친 전표엔 원래 담당자를 지킨다 */
function saMgrMe(){ var m=document.getElementById('saMgrNm'); m.value='${sessionScope.s_user_nm}'; m.dataset.cd='${sessionScope.s_user_id}'; }
function saCalcRow(o){
  o.boxQty = Math.abs(n(o.boxQty)); o.eaQty = Math.abs(n(o.eaQty));   // 어느 길로 들어와도 수량은 양수 — 반품은 trxGb 로만 (2026-09-05)
  /* ★합계수량 = BOX × 입수 + EA (2026-09-10 — 매입등록 puCalcRow 와 같은 식). 입수가 0·빈값이면 1.
     예) [9]1.5kg 에 BOX 2 → 합계 18 → 금액 = 18 × 단가. (종전 2026-08-01 「합계 = EA, 입수 환산 안 함」은 폐기) */
  o.qty = n(o.boxQty) * (n(o.packQty)||1) + n(o.eaQty);
  if (QTY_DEC) o.qty = Math.round(o.qty * 1000) / 1000;       // 소수 수량이면 부동소수 찌꺼기(0.30000000004) 제거
  o.stockCutQty = Math.min(Math.abs(n(o.stockCutQty)), o.qty);   /* 출고차감은 합계수량을 넘지 못한다 — 수량을 줄이면 따라 준다 (2026-10-02 · 서버도 같은 다듬기) */
  /* 거래처 DC율 자동 (2026-09-11 회사 정보 수정 「기능」) — DC 사용 = 예 인 거래처만.
       ★저장된 전표를 불러온 줄(_dcAuto=false)·손으로 DC 를 고친 줄은 건드리지 않는다.
       ★DC율이 0 인 거래처로 바꾸면 자동으로 넣었던 DC 만 걷어낸다(손으로 넣은 DC·이력으로 온 DC 는 그대로). */
  if (o._dcAuto !== false && o.prodCd) {
    if (_venDc > 0) { o.dcAmt = Math.round(Math.round(o.qty * n(o.unitPrice)) * _venDc / 100); o._dcByAuto = true; }
    else if (o._dcByAuto) { o.dcAmt = 0; o._dcByAuto = false; }
  }
  /* ★할인은 원 단위 정수 (2026-11-09 사용자 「할인 정수로」 — 우리푸드 2025-12-02 전표(157)에 할인 -0.5 가 들어가 합계가 3,438,851.5 로 저장됐다).
       반올림(Math.round, -0.5 → 0). ||0 은 -0 을 0 으로. */
  o.dcAmt = Math.round(n(o.dcAmt)) || 0;
  o.amt = Math.round(o.qty * n(o.unitPrice)) - n(o.dcAmt);
  /* 부가세 = ① 거래처 설정(TBL_VENDOR_MST.VAT_GB) × ② 품목 과세여부 (2026-08-03 요청)
       · 별도(기본) : 공급가 = 금액,        부가세 = 금액의 10%   → 합계 = 금액 + 부가세
       · 포함       : 공급가 = 금액 ÷ 1.1,  부가세 = 금액 − 공급가 → 합계 = 금액 (그대로)
       · 면세       : 부가세 0
     ★품목이 면세면 거래처가 무엇이든 면세다(면세 품목에 세금을 붙일 수는 없다).
     ★거래처를 바꾸면 담긴 줄을 전부 다시 계산한다(saVenVat 참고). */
  var vg = _venVat || VAT_DEF;
  var tax = (o.taxGb !== '면세') && (vg !== '면세');
  if (!tax)                 { o.supplyAmt = o.amt;                        o.vatAmt = 0; }
  else if (vg === '포함')   { o.supplyAmt = Math.round(o.amt / 1.1);      o.vatAmt = o.amt - o.supplyAmt; }
  else                      { o.supplyAmt = o.amt;                        o.vatAmt = Math.round(o.amt * 0.1); }
  o.totAmt = o.supplyAmt + o.vatAmt;
}
/* 거래처의 부가세 설정을 화면에 반영 — 담긴 줄 전부 재계산 + 거래처 칸 옆 표시 */
function saVenVat(o){
  _venVat = (o && o.vatGb) || VAT_DEF;
  _venDc  = (o && o.dcYn === 'Y') ? Math.max(0, n(o.dcRate)) : 0;   // 거래처 DC율 (2026-09-11)
  var b = document.getElementById('saVatTag');
  if (b) {
    b.textContent = '부가세 ' + _venVat;
    b.style.display = '';
    b.className = 'vat-tag' + (_venVat === '면세' ? ' free' : (_venVat === '포함' ? ' inc' : ''));
  }
  /* 담긴 줄을 다시 계산하고 화면·합계까지 갱신 — 거래처를 바꾸면 부가세가 그 자리에서 달라져야 한다 */
  _rows.forEach(saCalcRow); saRender();
}
function saDelRow(i){ _rows.splice(i,1); saTail(); saRender(); }
/* ── 행 순서 (2026-07-31) ───────────────────────────────
     거래처가 불러 준 순서 그대로 명세가 서야 한다. 저장할 때 화면 순서가 그대로
     ROW_NO 1,2,3… 이 되므로(saveSalesTrx), 여기서 줄을 옮기면 전표에도 그 순서로 남는다.
     · saInsRow(i) : i번째 줄 '위'에 빈 줄을 끼운다 — 빠뜨린 품목을 사이에 넣을 때
     · saMoveRow(i,d) : 한 줄 위/아래로. 맨 끝의 빈 줄과는 자리를 바꾸지 않는다
       (빈 줄은 항상 맨 아래에 있어야 '마지막 줄을 쓰면 새 줄 추가' 규칙이 깨지지 않는다) */
/* 맨 아래 빈 줄은 항상 하나 있어야 한다 — '마지막 줄을 쓰면 새 줄이 붙는' 규칙(saSet)이
   거기에 걸려 있다. 줄을 끼우거나 옮기거나 지운 뒤 이걸 불러 모양을 되돌린다. */
/* 마지막 줄에 상품이 들어오면 그 뒤에 빈 줄('선택')을 하나 남겨 둔다 (2026-08-03 요청).
   ★_pShown 까지 같이 늘려야 한다 — 줄을 배열에 넣기만 하고 '보여 줄 줄 수'를 안 늘리면
     줄은 생겼는데 화면에는 안 나온다(상품을 골라 담을 때 실제로 그랬다). */
function saEnsureTail(){
  var last = _rows[_rows.length-1];
  if (!last || last.prodCd) { _rows.push(emptyRow()); }
  if (_pShown < _rows.length) _pShown = _rows.length;
  saScrollTail();
}
/* 새로 생긴 빈 줄이 화면에 보이게 그리드를 끝까지 내린다 (2026-08-03 요청).
   그리드는 높이가 고정(210px)이라 줄이 늘면 아래로 밀려 나가는데, 지금까지는
   오른쪽 스크롤막대를 손으로 내려야 그 줄이 보였다.
   ★다시 그린 뒤라야 높이가 반영되므로 setTimeout 으로 한 박자 늦춘다. */
function saScrollTail(){
  setTimeout(function(){
    var w = document.getElementById('saGridWrap');
    if (!w) return;
    /* 사용자가 위쪽 줄을 보려고 일부러 올려 둔 경우까지 끌어내리지는 않는다 —
       마지막 줄 근처(두 줄 높이 안)에 있을 때만 따라 내린다. */
    var gap = w.scrollHeight - w.scrollTop - w.clientHeight;
    if (gap <= 74) w.scrollTop = w.scrollHeight;
  }, 0);
}
function saTail(){
  if (!_rows.length) { _rows.push(emptyRow()); return; }
  if (_rows[_rows.length-1].prodCd) _rows.push(emptyRow());
}
function saInsRow(i){
  _rows.splice(i, 0, emptyRow());
  saTail();
  _pShown = Math.min(_rows.length, Math.max(_pShown + 1, i + 2));   // 끼운 줄이 화면에 보이게
  saRender();
}
function saMoveRow(i, d){
  var j = i + d;
  if (j < 0 || j >= _rows.length) return;
  if (!_rows[i].prodCd && !_rows[j].prodCd) return;                 // 빈 줄끼리는 의미 없음
  var t = _rows[i]; _rows[i] = _rows[j]; _rows[j] = t;
  saTail();                                                          // 맨 끝 빈 줄을 끌어내렸으면 되돌린다
  if (_pShown < j + 1) _pShown = Math.min(j + 1, _rows.length);
  saRender();
}
function saCalc(){
  var t = {box:0, ea:0, qty:0, amt:0, dc:0, sup:0, vat:0, tot:0, svc:0};
  _rows.forEach(function(o){
    if(!o.prodCd) return;
    var sign = isRtn(o.trxGb) ? -1 : 1;
    t.box += n(o.boxQty)*sign; t.ea += n(o.eaQty)*sign; t.qty += n(o.qty)*sign;
    t.cut = (t.cut||0) + n(o.stockCutQty)*sign;   /* 출고차감 합계 (2026-10-02) */
    t.amt += n(o.amt)*sign; t.dc += n(o.dcAmt); t.sup += n(o.supplyAmt)*sign;
    t.vat += n(o.vatAmt)*sign; t.tot += n(o.totAmt)*sign; t.svc += n(o.serviceQty);
  });
  document.getElementById('tBox').textContent=fmtQ(t.box); document.getElementById('tEa').textContent=fmtQ(t.ea);
  document.getElementById('tQty').textContent=fmtQ(t.qty); document.getElementById('tAmt').textContent=fmt(t.amt);
  document.getElementById('tDc').textContent=fmt(t.dc);   document.getElementById('tSup').textContent=fmt(t.sup);
  document.getElementById('tVat').textContent=fmt(t.vat); document.getElementById('tTot').textContent=fmt(t.tot);
  document.getElementById('tSvc').textContent=fmt(t.svc);
  var tce=document.getElementById('tCut'); if(tce) tce.textContent = t.cut ? fmtQ(t.cut) : '';
  /* 거래후잔고 = 현잔고 − (이 전표가 이미 반영해 둔 금액) + (지금 화면 금액)
       · 신규     : _curNet = 0 → 현잔고 + 이번 전표
       · 수정 중  : 고친 만큼만 움직인다. 아무것도 안 고치면 현잔고와 같다
       · 삭제     : 저장 후 목록·잔고를 다시 읽으므로 그만큼 빠진다 */
  var now = n(document.getElementById('saBalNow').textContent);
  var net = t.tot - n(document.getElementById('saPayAmt').value) - n(document.getElementById('saDcAmt').value);
  document.getElementById('saBalAfter').textContent = fmt(now - _curNet + net);
  return t;
}
function saPayFill(){ document.getElementById('saPayAmt').value = n(document.getElementById('tTot').textContent); saCalc(); }
function saDcFill(){   // 털기 — 판매금액에서 수금액을 뺀 잔돈을 할인으로
  var rest = n(document.getElementById('tTot').textContent) - n(document.getElementById('saPayAmt').value);
  document.getElementById('saDcAmt').value = rest > 0 ? rest : 0; saCalc();
}

/* ── 저장 / 삭제 ──────────────────────────────────────── */
function saSave(){
  var venCd = document.getElementById('saVenNm').dataset.cd || '';
  if (!venCd) { swErr('거래처를 선택하세요.'); return; }
  var items = _rows.filter(function(o){ return o.prodCd; });
  if (!items.length) { swErr('상품을 한 줄 이상 입력하세요.'); return; }
  var t = saCalc();
  var dto = {
    saleSeq: _cur ? _cur.saleSeq : null,
    saleDt: document.getElementById('saDt').value,
    dlvDt: document.getElementById('saDlvDt').value,
    saleNo: document.getElementById('saNo').value,
    custCd: venCd, custNm: document.getElementById('saVenNm').value,
    mgrCd: document.getElementById('saMgrNm').dataset.cd||'', mgrNm: document.getElementById('saMgrNm').value,
    whCd: saWhCd(), whNm: saWhNmTxt(), dlvTo: saDpVal(),
    totBoxQty:t.box, totEaQty:t.ea, totQty:t.qty,
    supplyAmt:t.sup, vatAmt:t.vat, totAmt:t.tot, dcAmt:n(document.getElementById('saDcAmt').value),
    payGb: document.getElementById('saPayGb').value, payAmt:n(document.getElementById('saPayAmt').value),
    taxGb: '과세',
    remark: document.getElementById('saRemark').value,
    /* 견적 연결 (2026-10-06) — 견적 없는 판매는 null. 서버는 null 이면 기존 연결을 그대로 둔다 */
    quoteSeq: _quoteLink ? _quoteLink.quoteSeq : null, quoteDocNo: _quoteLink ? (_quoteLink.docNo||'') : '',
    items: items
  };
  /* ★마감 확정된 달이면 먼저 묻는다(2026-09-16 P2-g) — 막지 않는다. 수정이면 옮기기 전 날짜도 본다 */
  saClosedAsk([dto.saleDt].concat(_cur ? [_cur.saleDt] : []), '저장').then(function(ok0){
    if(!ok0) return;
    saAdjGuard(items).then(function(go){ return go ? saFixGuard(items) : false; }).then(function(go){ if(!go) return;   /* 재고조정 뒤 품목의 수량이 달라졌으면 한 번 묻는다 (2026-11-25) · 맞춘 날짜보다 앞 날짜면 한 번 알린다(saFixGuard) */
    post('/mangr/salesTrxSave.do', dto, true).then(function(r){
      return r.text().then(function(t2){ if(!r.ok) throw new Error(t2); return t2; });
    }).then(function(t2){ swOk('저장했습니다.'+(saDpBad(t2)?saDPBAD:'')); saNew(); saLoad(); })
      .catch(function(e){ swErr('저장에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
    });
  });
}
/* ★[🗑 삭제 전표] 창 + 되살리기 (2026-11-25 사용자 「판매전표 되살리기도 넣어줘」 — 매입등록 pdl* · pphRestore 와 같은 꼴).
     목록 = 검색기간에 판매일자가 있거나 그 기간에 지운 전표(+거래처명) · 지운 때 최근 순 300장 (/mangr/salesTrxDelList.do).
     [↩ 되살리기] = ①salesTrxRestoreInfo 로 확인창(번호 겹침 · 같은 거래처·같은 합계의 살아 있는 전표 = 중복 의심 ·
        지운 뒤 재고조정을 한 품목 「현재고 128 → 83」— 되살리면 출고가 다시 빠져 재고가 그만큼 준다) ②salesTrxRestore(머리·줄·재고 원장).
     판매단가 이력·견적 연결은 그대로다. 저장 때의 재고 부족·여신 제한은 거치지 않는다. */
function sdlOpen(){
  /* 처음 값 = 목록의 검색기간·거래처 — 창 안에서 따로 바꿔 찾을 수 있다 (2026-11-25 「검색도 가능하게」) */
  document.getElementById('sdlFr').value = document.getElementById('saFrom').value;
  document.getElementById('sdlTo').value = document.getElementById('saTo').value;
  document.getElementById('sdlQ').value = (document.getElementById('saFindNm').value||'').trim();
  document.getElementById('saDelPop').classList.add('on'); sdlLoad();
}
function sdlHit(o){   /* 검색어에 걸린 품목 — 「🔎 코드 품명 — 이 품목 250」(여럿이면 종 수와 합) */
  var c = n(o.hitCnt); if (!c) return '';
  return '<div class="dl-hit" style="margin-top:2px;font-size:12px;color:#0f6b5e;font-weight:700">🔎 '
       + (c === 1 ? esc(o.hitCd||'')+' '+esc(String(o.hitNm||'').slice(0,26))+' — 이 품목 '+fmt(o.hitQty) : '검색에 걸린 품목 '+c+'종 · 합 '+fmt(o.hitQty))+'</div>';
}
function sdlClose(){ document.getElementById('saDelPop').classList.remove('on'); }
function sdlLoad(){
  var b = document.getElementById('sdlBody'), fr = document.getElementById('sdlFr').value, to = document.getElementById('sdlTo').value, nm = (document.getElementById('sdlQ').value||'').trim();
  document.getElementById('sdlHead').textContent = '— '+fr+' ~ '+to+' (판매일자 또는 지운 날)'+(nm ? ' · 검색 「'+nm+'」' : '');
  b.innerHTML = '<tr><td colspan="8" class="sa-msg">조회 중…</td></tr>';
  post('/mangr/salesTrxDelList.do', 'fromDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)+'&findData='+encodeURIComponent(nm))
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .then(function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } }
      if (!j || j.result !== 'OK') throw new Error((j && j.message) || '지운 전표를 읽지 못했습니다.');
      b.innerHTML = sdlHtml(j.data || []);
      document.getElementById('sdlHead').textContent += ' · '+(j.data||[]).length+'장'; })
    .catch(function(e){ b.innerHTML = '<tr><td colspan="8" class="sa-msg" style="color:#c0392b">'+esc(e.message||'지운 전표를 읽지 못했습니다.')+'</td></tr>'; });
}
function sdlHtml(list){
  if (!list || !list.length) return '<tr><td colspan="8" class="sa-msg">이 조건에 맞는 지운 판매전표가 없습니다.</td></tr>';
  var h = '';
  list.forEach(function(o){
    var cnt = n(o.lineCnt), nm = String(o.firstNm||'');
    h += '<tr style="cursor:pointer" onclick="sdlToggle('+Number(o.saleSeq)+', this, event)" title="누르면 이 전표의 품목별 수량이 펼쳐집니다"><td>'+esc(fmtDt(o.saleDt))+'</td><td>'+esc(o.saleNo||'')+'</td>'
       + '<td class="txt" style="text-align:left">'+esc(o.custNm||'')+(o.custCd ? ' <span style="color:#8a97a4;font-size:12px">['+esc(o.custCd)+']</span>' : '')+'</td>'
       + '<td class="txt" style="text-align:left;white-space:normal;color:#37475a" title="'+esc(nm)+'">'+esc(nm.length > 30 ? nm.slice(0,30)+'…' : nm)+(cnt > 1 ? ' <span style="color:#5a6b7a">외 '+(cnt-1)+'</span>' : '')+sdlHit(o)+'</td>'
       + '<td class="num">'+fmt(o.qty)+'</td><td class="num">'+fmt(o.totAmt)+'</td>'
       + '<td style="color:#c0392b;white-space:nowrap">'+esc(String(o.delDttm||'').slice(0,16))+'</td><td>'+esc(o.delUserNm||o.delUser||'')+'</td>'
       + '</tr>';   /* 줄의 「되살리기」 칸은 뺐다 (2026-11-25) — 줄을 눌러 펼친 칸에서 품목을 체크하고 되살린다 */
  });
  return h;
}
/* 줄을 누르면 그 전표의 품목별 수량을 밑에 편다 (2026-11-25 사용자 그림 — 9-16 전표 「수량 954」에 동그라미 「250개인데 확인해줘요」).
     목록의 수량은 전표 «전 품목 합»이다(250 + 105 + 599 = 954) — 품목마다 얼마였는지는 줄을 눌러 본다. 자료 = 되살리기 확인과 같은 조회(/mangr/salesTrxRestoreInfo.do).
     다시 누르면 접힌다 · [↩ 되살리기] 단추 위를 누른 것은 무시한다. */
function sdlToggle(seq, tr, ev){
  if (ev && ev.target && ev.target.closest && ev.target.closest('button,input')) return;   /* 단추·체크 칸을 누른 것은 펼치지 않는다 */
  var nx = tr && tr.nextElementSibling;
  if (nx && nx.className === 'sdl-sub') { nx.parentNode.removeChild(nx); return; }
  var sub = document.createElement('tr'); sub.className = 'sdl-sub';
  sub.innerHTML = '<td colspan="8" style="background:#f7f9fb;text-align:left;padding:6px 12px;color:#5a6b7a">품목을 읽는 중…</td>';
  tr.parentNode.insertBefore(sub, tr.nextSibling);
  post('/mangr/salesTrxRestoreInfo.do', { saleSeq:seq }, true).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); }).then(function(j){
    if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } }
    if (!j || j.result !== 'OK') throw new Error((j && j.message) || '품목을 읽지 못했습니다.');
    sub.innerHTML = '<td colspan="8" style="background:#f7f9fb;text-align:left;padding:6px 12px">'+sdlSubHtml(j.lines || [], seq)+'</td>';
  }).catch(function(e){ sub.innerHTML = '<td colspan="8" style="background:#f7f9fb;text-align:left;padding:6px 12px;color:#c0392b">'+esc(e.message||'품목을 읽지 못했습니다.')+'</td>'; });
}
/* ★펼친 품목에 전체 선택 · 개별 선택 (2026-11-25 사용자 그림 — 펼친 품목 줄에 동그라미 「펼쳐진 내용 전체선택 개별선택 살리기 · 되살리기는 전표 한 건씩으로」).
     ★처음엔 체크가 없다(같은 날 「처음엔 체크 안 된 상태로 해줘」 — 처음 판은 전부 체크였다). 하나도 안 고르고 누르면 안내만 하고 안 되살린다(통째는 [전체 선택]).
     ★되살리기 단추는 «펼친 칸 안의 [↩ 체크한 품목 되살리기]» 하나다 — 목록 줄의 「되살리기」 칸은 없다(같은 날 그림 「매입,판매 표시 되살리기 제거」 = 줄 단추에 동그라미).
       이 자리의 왕복 : 줄 단추 + 칸 단추 → 「체크 되살리기는 제거」를 칸 단추를 빼라는 뜻으로 읽어 줄 단추만 남김(잘못 읽음) → 줄 단추를 빼고 칸 단추를 되살림(지금).
     되살릴 품목만 체크하고 누르면 «그 전표에서 고른 품목만» 되살아난다 —
     전표 합계는 되살린 품목만으로 다시 계산되고, 나머지 품목은 지운 채로 남는다(그 전표는 살아나므로 남은 품목을 이 창에서 따로 되살릴 수는 없다).
     전부 체크돼 있으면 종전처럼 전표 통째. 전표 여러 장을 한꺼번에 되살리는 것은 없다(같은 날 잠깐 넣었다가 사용자 지시로 뺐다). */
function sdlSubHtml(lines, seq){
  if (!lines.length) return '<span style="color:#8a97a4">품목 줄이 없습니다.</span>';
  var h = '<div class="sdl-items" data-seq="'+Number(seq)+'" style="font-size:12.5px;color:#37475a;line-height:1.8">'
        + '<label style="cursor:pointer;font-weight:700"><input type="checkbox" class="sdl-ia" onclick="sdlItAll(this)"> 전체 선택</label>'
        + ' <span style="color:#8a97a4">— 이 전표의 품목 '+lines.length+'종 · 되살릴 품목을 체크 — 전부면 [전체 선택] (목록의 수량은 전 품목 합)</span>'
        + ' <button type="button" class="sa-btn" style="height:auto;padding:1px 8px;font-size:11.5px;margin-left:8px" onclick="sdlItRestore(this)">↩ 체크한 품목 되살리기</button>';
  lines.forEach(function(x){
    h += '<div><label style="cursor:pointer"><input type="checkbox" class="sdl-ic" value="'+esc(x.prodCd||'')+'" onclick="sdlItSync(this)"> <b>'+esc(x.prodCd||'')+'</b> '+esc(x.prodNm||'')
       + ' — <b style="color:#0f6b5e">출고 '+fmt(Math.abs(n(x.qty)))+'</b>'+(n(x.qty) < 0 ? ' <span style="color:#a6241c">(반품)</span>' : '')
       + ' <span style="color:#8a97a4">· 지금 현재고 '+fmt(x.curQty)+'</span></label></div>';
  });
  return h + '</div>';
}
function sdlItBox(el){ var q = el; while (q && !(q.className && String(q.className).indexOf('sdl-items') >= 0)) q = q.parentNode; return q || null; }
function sdlItCks(box){ return (box && box.querySelectorAll) ? Array.prototype.slice.call(box.querySelectorAll('input.sdl-ic')) : []; }
function sdlItAll(cb){ sdlItCks(sdlItBox(cb)).forEach(function(c){ c.checked = !!cb.checked; }); }
function sdlItSync(cb){ var box = sdlItBox(cb), all = sdlItCks(box), ia = (box && box.querySelector) ? box.querySelector('input.sdl-ia') : null;
  if (ia) ia.checked = all.length > 0 && all.every(function(c){ return c.checked; }); }
function sdlItPick(box){ var all = sdlItCks(box); return { all:all.length, sel:all.filter(function(c){ return c.checked; }).map(function(c){ return String(c.value); }) }; }
function sdlItGo(seq, box){
  var pk = sdlItPick(box);
  if (!pk.sel.length) { swErr('되살릴 품목을 체크하세요.<br><span style="font-size:12.5px;color:#3d4d5c">체크가 하나도 없습니다 — 전표를 통째로 되살리려면 [전체 선택]을 체크합니다.</span>'); return; }
  sdlRestore(seq, pk.sel.length === pk.all ? null : pk.sel);
}
function sdlItRestore(btn){ var box = sdlItBox(btn); if (box) sdlItGo(Number(box.getAttribute('data-seq')), box); }
var _sdlResBusy = false;
function sdlRestore(seq, cds){   /* cds = 되살릴 품목코드(없으면 전표의 품목 전부) */
  if (_sdlResBusy || !seq) return;
  _sdlResBusy = true;
  var unwrap = function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } } return j; };
  var fail = function(m){ _sdlResBusy = false; swErr('되살리지 못했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(m||'')+'</span>'); };
  post('/mangr/salesTrxRestoreInfo.do', { saleSeq:seq }, true).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); }).then(function(j){
    j = unwrap(j);
    if (!j || j.result !== 'OK' || !j.head) throw new Error((j && j.message) || '전표를 읽지 못했습니다.');
    var hd = j.head, lines = j.lines || [], dup = hd.dupYn === 'Y', allN = lines.length, part = !!(cds && cds.length);
    if (part) {   /* 고른 품목만 (2026-11-25) — 전부 골랐으면 종전처럼 전표 통째 */
      lines = lines.filter(function(x){ return cds.indexOf(String(x.prodCd||'')) >= 0; });
      if (!lines.length) throw new Error('고른 품목이 이 전표에 없습니다.');
      if (lines.length === allN) { part = false; cds = null; }
    }
    var m = '이 전표를 되살릴까요?<br><b>'+esc(fmtDt(hd.saleDt))+' / '+esc(hd.saleNo||'')+'</b> '+esc(hd.custNm||'')
          + (part
              ? '<br><span style="font-size:13px;color:#3d4d5c">품목 '+allN+'종 중 <b style="color:#0f6b5e">'+lines.length+'종만</b> 되살립니다 — 재고(수불원장)에서 출고가 다시 빠집니다.</span>'
                + '<div class="sa-part" style="margin-top:6px;text-align:left;font-size:12.5px;line-height:1.5;color:#37475a">'
                + lines.slice(0, 6).map(function(x){ return '<div>· <b>'+esc(x.prodCd||'')+'</b> '+esc(String(x.prodNm||'').slice(0,22))+' — 출고 '+fmt(Math.abs(n(x.qty)))+'</div>'; }).join('')
                + (lines.length > 6 ? '<div>· 외 '+(lines.length-6)+'종</div>' : '')
                + '<div style="margin-top:4px;color:#8a5a00">전표 합계는 이 품목만으로 다시 계산됩니다. 나머지 '+(allN-lines.length)+'종은 지운 채로 남고, 이 창에서 따로 되살릴 수 없습니다(필요하면 전표를 열어 직접 넣습니다).</div></div>'
              : '<br><span style="font-size:13px;color:#3d4d5c">합계 '+fmt(hd.totAmt)+'원 · 품목 '+lines.length+'종 — 재고(수불원장)에서 출고가 다시 빠집니다.</span>');
    if (dup) m += '<div style="margin-top:7px;font-size:12.5px;color:#274b8f">같은 날 '+esc(hd.saleNo||'')+' 번이 그새 다른 전표에 쓰여, <b>'+esc(hd.nextNo||'')+'</b> 번으로 되살립니다.</div>';
    if (hd.twinNo) { var tw = String(hd.twinNo).split('-');
      m += '<div class="sa-twin" style="margin-top:9px;padding:8px 10px;border:1px solid #e6a9a3;background:#fdecea;border-radius:8px;text-align:left;font-size:12.5px;line-height:1.5;color:#8a2a22">'
         + '<b>⚠ 같은 거래처 · 같은 금액의 전표가 이미 있습니다</b><br>'+esc(fmtDt(tw[0]))+' / '+esc(tw[1]||'')+' — 같은 판매를 두 번 넣었던 것이면 <b>되살리지 마세요</b>(재고·매출이 두 번 잡힙니다).</div>'; }
    var adj = lines.filter(function(x){ return x.lastAdjDt && Math.abs(n(x.qty)) > 0.0001; });
    adj.forEach(function(x){ x.delta = -n(x.qty); });   /* 되살리면 출고가 다시 빠진다 → 현재고가 그만큼 준다 */
    m += saAdjWarnHtml(adj, 'res');
    return swConfirm(m, null, '되살리기').then(function(ok){
      if (!ok) { _sdlResBusy = false; return; }
      return post('/mangr/salesTrxRestore.do', { saleSeq:seq, prodCds:(part ? cds : null) }, true).then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); }).then(function(k){
        k = unwrap(k);
        if (!k || k.result !== 'OK') throw new Error((k && k.message) || '서버가 답하지 않았습니다.');
        _sdlResBusy = false;
        swOk('되살렸습니다 — '+esc(fmtDt(k.saleDt))+' / '+esc(k.saleNo)+(k.oldNo && k.oldNo !== k.saleNo ? ' (번호 '+esc(k.oldNo)+' → '+esc(k.saleNo)+')' : ''));
        saLoad();
        if (document.getElementById('saDelPop').classList.contains('on')) sdlLoad();
      });
    });
  }).catch(function(e){ fail(e && e.message); });
}
/* ★전표 뒤에 재고조정을 한 품목 경고 (2026-11-25 사용자 「판매전표 삭제·수정에도 같은 경고 넣어줘」 — 매입등록 puAdjAfter·puAdjWarnHtml·puAdjGuard 와 같은 뜻).
     재고조정은 «그때 재고에 얼마를 더했다»로 저장된다 — 실물에 맞춰 조정한 뒤 그 전 날짜의 판매 전표를 지우거나 수량을 고치면 현재고가 그만큼 달라진다.
     서버가 주는 qty = 이 전표가 재고에서 «뺀» 수량(판매 = 수량 − 출고차감 · 반품 = −돌아온 수량 · 불량반품 = 0). 지우면 현재고가 그만큼 는다.
     ★막지 않는다 · 서버가 옛 판이거나 조회가 실패하면 빈 목록 = 경고 없이 종전 흐름. */
function saAdjAfter(saleSeq){
  if (!saleSeq) return Promise.resolve([]);
  return post('/mangr/salesTrxAdjAfter.do', { saleSeq:saleSeq }, true)
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } } return (j && j.data) || []; })
    .catch(function(){ return []; });
}
/* list 의 delta = 저장(삭제) 뒤 현재고가 달라지는 양(삭제 = +뺐던 수량 · 수정 = 옛 뺀 수량 − 새 뺀 수량) */
function saAdjWarnHtml(list, mode){
  if (!list || !list.length) return '';
  var md = function(d){ d = String(d||''); return d.length === 8 ? d.slice(4,6)+'-'+d.slice(6,8) : d; };
  var h = '<div class="sa-adjwarn" style="margin-top:9px;padding:8px 10px;border:1px solid #f0c36d;background:#fff8e1;border-radius:8px;text-align:left;font-size:12.5px;line-height:1.5;color:#5a4a1a">'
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
/* 수정 저장 — 조정 뒤 품목이 «재고에서 빠지는 수량»이 달라졌을 때만 묻는다(단가·비고만 고친 저장은 그대로). 새 전표는 해당 없음.
     재고에서 빠지는 수량 = 합계수량 − 출고차감(반품은 −, 불량반품은 0) — 서버 saveSalesTrx 와 같은 셈 */
function saAdjGuard(items){
  if (!_cur || !_cur.saleSeq) return Promise.resolve(true);
  return saAdjAfter(_cur.saleSeq).then(function(adj){
    if (!adj.length) return true;
    var now = {};
    (items||[]).forEach(function(o){ var c = String(o.prodCd||'').trim(); if (o.trxGb === '불량반품') return;
      var q = Math.abs(n(o.qty)), out = Math.round(q - Math.min(Math.abs(n(o.stockCutQty)), q));
      now[c] = (now[c]||0) + out * (o.trxGb === '반품' ? -1 : 1); });
    var ch = adj.filter(function(x){ x.delta = n(x.qty) - (now[String(x.prodCd||'').trim()]||0); return Math.abs(x.delta) > 0.0001; });
    if (!ch.length) return true;
    return swConfirm('수량이 바뀐 품목이 있습니다. 그대로 저장할까요?'+saAdjWarnHtml(ch, 'mod'), null, '저장');
  });
}
/* ★수정재고가 고정된 품목 안내 (2026-11-25 사용자 「앞 날짜 전표 넣을 때 안내도 넣어줘」).
     재고조정으로 맞춘 재고는 기준으로 고정된다(현재고 = 수정재고 + 맞춘 날짜부터의 입고·출고) — 맞춘 날짜보다 «앞 날짜»의 전표는 새로 넣거나 수량을 고쳐도 현재고가 안 달라진다.
     실사 뒤에 실제로 나간 물건을 앞 날짜로 적으면 재고에 안 잡히므로 저장 직전에 한 번 알린다. ★막지 않는다.
     새 전표 = 품목 전부 · 수정 = 날짜를 옮겼거나 재고에 닿는 수량이 달라진 품목만(단가·비고만 고친 저장은 그대로 지나간다).
     서버가 옛 판이거나 조회가 실패하면 안내 없이 종전 흐름. */
function saFixHtml(list){
  var md = function(d){ d = String(d||''); return d.length === 8 ? d.slice(4,6)+'-'+d.slice(6,8) : d; };
  var h = '<div class="sa-fixwarn" style="margin-top:9px;padding:8px 10px;border:1px solid #9cc9bf;background:#eef7f4;border-radius:8px;text-align:left;font-size:12.5px;line-height:1.5;color:#1f4d44">'
        + '<b>🔒 재고를 맞춘 날짜보다 앞 날짜의 전표입니다</b><br>아래 품목은 저장해도 <b>현재고가 달라지지 않습니다</b>(맞춘 재고가 기준).';
  list.slice(0, 5).forEach(function(x){ var nm = String(x.prodNm||'');
    h += '<div style="margin-top:4px">· <b>'+esc(x.prodCd)+'</b> <span title="'+esc(nm)+'">'+esc(nm.length > 16 ? nm.slice(0,16)+'…' : nm)+'</span>'
       + ' <span style="color:#4f7a70">— '+esc(md(x.adjDt))+' 에 재고 '+fmtQ(n(x.aftQty))+' (으)로 맞춤</span></div>'; });
  if (list.length > 5) h += '<div style="margin-top:4px">· 외 '+(list.length-5)+'품목</div>';
  h += '<div style="margin-top:6px">재고를 맞춘 <b>뒤에</b> 실제로 나간 것이라면, 전표 날짜를 맞춘 날짜 이후로 바꿔 저장하세요.</div></div>';
  return h;
}
/* 재고에서 빠지는 수량(품목별) — 합계수량 − 출고차감 · 반품은 − · 불량반품은 0 (saAdjGuard·서버 saveSalesTrx 와 같은 셈) */
function saFixSum(items){
  var m = {}; (items||[]).forEach(function(o){ var c = String((o && o.prodCd) || '').trim(); if (!c || o.trxGb === '불량반품') return;
    var q = Math.abs(n(o.qty)), out = Math.round(q - Math.min(Math.abs(n(o.stockCutQty)), q));
    m[c] = (m[c]||0) + out * ((o.trxGb === '반품' || n(o.qty) < 0) ? -1 : 1); });
  return m;
}
function saFixGuard(items){
  var dt = String(document.getElementById('saDt').value||'').replace(/[^0-9]/g,''), now = saFixSum(items);
  var edit = !!(_cur && _cur.saleSeq), old = (edit && _cur._fixQ) || {}, same = edit && String(_cur._fixDt||'').replace(/[^0-9]/g,'') === dt;
  var cds = Object.keys(now).concat(Object.keys(old)).filter(function(c, i, a){ return a.indexOf(c) === i; })
              .filter(function(c){ return !same || Math.abs((now[c]||0) - (old[c]||0)) > 0.0001; });
  if (dt.length !== 8 || !cds.length) return Promise.resolve(true);
  return post('/prod/adjFixCheck.do', { dt:dt, prodCds:cds }, true)
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } }
      var list = (j && j.data) || []; if (!list.length) return true;
      return swConfirm('그대로 저장할까요?'+saFixHtml(list), null, '저장'); })
    .catch(function(){ return true; });
}
function saDelete(){
  if (!_cur) { swErr('목록에서 전표를 먼저 선택하세요.'); return; }
  var delSeq = _cur.saleSeq;
  /* 삭제 전 — 이 전표 뒤에 재고조정을 한 품목이 있으면 확인창에 같이 알린다 (2026-11-25 saAdjAfter) */
  saClosedAsk([_cur.saleDt], '삭제').then(function(ok0){ return ok0
    ? saAdjAfter(delSeq).then(function(adj){ adj.forEach(function(x){ x.delta = n(x.qty); });
        return swConfirm('이 전표를 삭제할까요?<br><span style="font-size:13px;color:#3d4d5c">재고(수불원장)에서 빠졌던 출고도 함께 되돌아옵니다.</span>'+saAdjWarnHtml(adj, 'del'), null, '삭제'); })
    : false; })
    .then(function(ok){
      if(!ok) return;
      if(!_cur || _cur.saleSeq !== delSeq) return;   // 묻는 사이 다른 전표를 골랐으면 지우지 않는다
      post('/mangr/salesTrxDelete.do', { saleSeq:_cur.saleSeq, saleDt:_cur.saleDt, saleNo:_cur.saleNo }, true)
        .then(function(r){ if(!r.ok) return r.text().then(function(t){ throw new Error(t); }); swOk('삭제했습니다.'); saNew(); saLoad(); })
        .catch(function(e){ swErr('삭제에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
    });
}

/* ── 전표 목록 ────────────────────────────────────────── */
function saLoad(){
  if(window.ppvLoad) window.ppvLoad();   /* 상품 사진 정보 — 조회할 때마다 다시(그 사이 상품코드 등록에서 넣은 사진이 보이게) */
  /* 품목 판매이력 (2026-11-05) — 품목 칸에 코드가 남아 있으면 그 품목으로, 비어 있으면 보통 목록(품목 모드 해제) */
  var sphq=(document.getElementById('sphQ').value||'').trim().split(' ')[0];
  if(sphq){ _sph.cd=sphq; sphLoad(); return; }
  sphExit();
  /* ★검색기간은 늘 건다 — 거래처명은 그 기간 안에서 거르는 조건 (2026-11-09 사용자 「거래처 상관없이 기간것만 나오게」).
       2026-10-31 에는 「거래처 입력 시에는 일자 상관없이 검색」으로 거래처명이 있으면 기간을 비워 보냈는데, 사용자가 되돌렸다.
       전체 기간이 필요하면 기간 칸을 넓히면 된다. (매입등록 puLoad 는 10-31 규칙 그대로 — 요청 범위 밖) */
  var nm = (document.getElementById('saFindNm').value||'').trim();
  var b = 'fromDt='+encodeURIComponent(document.getElementById('saFrom').value)
        + '&toDt='+encodeURIComponent(document.getElementById('saTo').value)
        + '&findData='+encodeURIComponent(nm);
  document.getElementById('saListBody').innerHTML = '<tr><td colspan="10" class="sa-msg">조회 중…</td></tr>';
  post('/mangr/salesTrxList.do', b).then(function(r){return r.json();}).then(function(j){
    _list = (j&&j.data)||[];
    if(saItlOn()) saItlLoad().then(saListRender); else saListRender();   /* 상품코드 같이보기 — 품목 줄을 받은 뒤 그린다(못 받아도 목록은 그린다) */
  }).catch(function(e){ document.getElementById('saListBody').innerHTML='<tr><td colspan="10" class="sa-msg" style="color:#c0392b">조회 오류 : '+esc(e.message)+'</td></tr>'; });
}
/* 하단 목록 — 5행만 보여주고 스크롤이 바닥에 닿으면 다음 5행을 이어붙인다(매출내역과 같은 방식).
     행수에 따라 화면 높이가 들쑥날쑥하던 것을 막는다(2026-07-25 요청).
     페이지 버튼 대신 아래에 '몇 건까지 나왔는지'와 [모두 표시]를 둔다. */
var LIST_ROWS = 5, _lShown = 0, _lBound = false;
function saRowHtml(o, i){
  return '<tr onclick="saPick('+i+')">'
    + '<td><button class="sa-btn" style="height:24px;padding:0 8px;font-size:12px" onclick="event.stopPropagation();saCopy('+i+')">복사저장</button></td>'
    + '<td>'+esc(fmtDt(o.saleDt))+'</td><td>'+esc(o.saleNo)+'</td>'
    + '<td style="color:#5a6b7a; font-size:12.5px">'+esc(o.custCd)+'</td>'   /* 거래처 코드 (2026-10-19) */
    + '<td class="txt" style="text-align:left">'+esc(o.custNm)+'</td><td>'+esc(o.mgrNm)+'</td>'
    + '<td>'+n(o.prodCnt)+'</td><td class="num">'+fmt(o.totAmt)+'</td>'
    + '<td>'+saDpCell(o)+'</td><td>'+esc(o.regUser)+'</td></tr>'
    + saItlRow(o, i);
}
/* ── ☑ 상품코드 같이보기 (2026-12-11) ── 전표 줄 밑에 그 전표의 품목 줄. 줄 자료는 기간의 매입·판매 명세 조회(/mangr/trxStatLines.do)에서 판매(gb S)만 골라 전표번호로 묶는다.
   ⚠그 조회는 3년을 넘는 기간이면 끝에서 3년만 준다 — 그보다 오래된 전표는 품목 줄 없이 전표 줄만 보인다.
   ⚠품목 줄(tr.itl)이 끼므로 «줄 번호로 고르는» 코드는 tr:not(.itl) 로 센다(saPick). */
var _itl = { key:'', map:null };
function saItlOn(){ var c=document.getElementById('saItl'); return !!(c && c.checked && window.konetItl); }
/* 품목 줄을 물을 기간 = «목록에 실제로 나온 전표»의 가장 이른 날 ~ 가장 늦은 날 (화면 기간 칸이 비어 있어도 목록과 어긋나지 않게) */
function saItlRange(){
  var a='', z='';
  _list.forEach(function(o){ var d=String(o.saleDt||'').replace(/[^0-9]/g,''); if(d.length!==8) return; if(!a||d<a) a=d; if(!z||d>z) z=d; });
  return a ? [a, z] : null;
}
function saItlLoad(){
  var rg=saItlRange(); if(!rg){ _itl={ key:'', map:{} }; return Promise.resolve(); }
  var fr=rg[0], to=rg[1], k=fr+'|'+to;
  return post('/mangr/trxStatLines.do','frDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)).then(function(r){return r.json();}).then(function(j){
    _itl = { key:k, map: konetItl.group((j&&j.data)||[], 'seq', function(x){ return x.gb==='S'; }) };
  }).catch(function(){ _itl = { key:k, map:null }; });   /* 못 받으면 전표 줄만 */
}
function saItlRow(o, i){
  if(!saItlOn() || !_itl.map) return '';
  return konetItl.row(10, _itl.map[String(o.saleSeq)], { attr:'onclick="saPick('+i+')"', amt:'totAmt' });
}
function saItlToggle(){
  var on=document.getElementById('saItl').checked; if(window.konetItl) konetItl.save('sa', on);
  if(_sph.mode) return;                                  /* 품목 판매이력이 목록 자리를 쓰는 동안은 그대로 — 다음 [리스트조회] 때 적용 */
  var rg=saItlRange(), k=rg?rg.join('|'):'';
  var draw=function(){ saListRender(); saItlMark(); };
  if(on && (!_itl.map || _itl.key!==k)) saItlLoad().then(draw); else draw();
}
/* 다시 그린 뒤 위에 불러 둔 전표의 줄을 다시 칠한다(보이는 범위 안에 있을 때) */
function saItlMark(){
  if(!_cur || !_cur.saleSeq) return;
  var trs=document.querySelectorAll('#saListBody tr:not(.itl)');
  for(var i=0;i<_list.length && i<trs.length;i++) if(String(_list[i].saleSeq)===String(_cur.saleSeq)){ trs[i].classList.add('on'); break; }
}
function saListRender(){
  if(_sph.mode) return;   /* 품목 판매이력이 목록 자리를 쓰는 동안은 안 덮는다 (2026-11-05) */
  document.getElementById('saTotal').textContent = _list.length;
  var tb = document.getElementById('saListBody');
  if (!_list.length) { tb.innerHTML='<tr><td colspan="10" class="sa-msg">전표가 없습니다.</td></tr>'; _lShown=0; saPagerRender(); saSumRender(); return; }
  _lShown = Math.min(LIST_ROWS, _list.length);
  tb.innerHTML = _list.slice(0,_lShown).map(function(o,i){ return saRowHtml(o,i); }).join('');
  saListBind();
  saPagerRender(); saSumRender();
  saListFill();
}
function saListMore(cnt){
  if (_lShown >= _list.length) return;
  var to = Math.min(_lShown + (cnt||LIST_ROWS), _list.length), h='';
  for (var i=_lShown; i<to; i++) h += saRowHtml(_list[i], i);
  document.getElementById('saListBody').insertAdjacentHTML('beforeend', h);
  _lShown = to; saPagerRender();
}
/* ★스크롤이 «생길 때까지» 먼저 채운다 (2026-09-10, 매입등록 puListFill 과 동일) — 한 묶음(5줄)이 상자보다 낮으면
     스크롤바가 안 생겨 나머지를 볼 길이 없다([모두 표시]가 그 탈출구였다). 상자보다 길어질 때까지 묶음을 더 붙인다.
   ⚠guard 는 무한루프 방지 — 줄 높이가 0 으로 잡히는 순간(숨겨진 탭 등)에도 멈춘다. */
function saListFill(){
  var w = document.getElementById('saListWrap');
  if (!w) return;
  var guard = 0;
  while (_lShown < _list.length && w.scrollHeight <= w.clientHeight + 4 && guard++ < 200) saListMore();
}
function saListBind(){
  var w = document.getElementById('saListWrap');
  if (!w || _lBound) return; _lBound = true;
  w.addEventListener('scroll', function(){
    if (_lShown >= _list.length) return;
    if (w.scrollTop + w.clientHeight >= w.scrollHeight - 30) saListMore();   // 바닥 30px 전에 미리
  });
}
/* ★목록 아래 안내 줄을 없앴다 (2026-09-10 「모두표시 제거 스크롤 되게 판매등록도 동일하게」 — 매입등록과 같은 처리) —
     「n / m건 — 아래로 스크롤하면 이어서 나옵니다」 와 [모두 표시] 단추를 걷고 <스크롤만> 남긴다.
   ⚠걷은 것은 «표시»뿐이다 — 바닥에 닿으면 다음 묶음을 붙이는 규칙(saListBind → saListMore)은 그대로다.
   ⚠부르는 자리는 그대로 두었다 — 함수만 비워야 「어디선가 다시 그려서 되살아나는」 일이 없다. */
function saPagerRender(){
  var el = document.getElementById('saPager');
  if (!el) return;
  el.innerHTML = '';
  el.style.display = 'none';          // 빈 칸(min-height 26px)이 남지 않게 자리째 접는다
}
function fmtDt(s){ s=String(s||''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; }
function saSumRender(){
  var p=0, r=0, pay=0, dc=0;
  _list.forEach(function(o){ var a=n(o.totAmt); if(a<0) r+=a; else p+=a; pay+=n(o.payAmt); dc+=n(o.dcAmt); });
  document.getElementById('sPurch').textContent=fmt(p);
  document.getElementById('sRet').textContent=fmt(r);
  document.getElementById('sPay').textContent=fmt(pay);
  document.getElementById('sDc').textContent=fmt(dc);
  document.getElementById('sUnpaid').textContent=fmt(p+r-pay-dc);
}
/* ══════════════ 🔎 품목 판매이력 (2026-11-05 — 발주서 관리의 품목 발주이력과 같은 꼴) ══════════════
   하단 목록 도구줄 「품목」 칸에 코드·상품명 → /mangr/salesHistByProd.do 로 그 품목이 든 판매전표 줄 전부(날짜 무관, 최근 500줄)를 받아
   목록을 「거래처 줄(위) → 그 거래처 전표 줄(아래, 날짜 역순)」로 바꿔 그린다. 줄 클릭 = 그 전표 열기(saApply).
   코드를 끝까지 치면 고르지 않아도 0.4초 뒤 조회 · 후보에 없는 코드도 Enter 로 조회. 지우기만 해서는 안 바뀌고 지우고 [리스트조회]면 보통 목록. */
/* _sph 선언은 위쪽(_prods 옆) — 화면 초기화가 saLoad() 를 먼저 부르는데 var 할당이 아직이라 TypeError 로 목록이 안 떴다 (2026-11-05 실측 「기본 검색 안됨」) */
function sphHide(){ var l=document.getElementById('sphList'); l.style.display='none'; _sph.idx=-1; }
function sphProd(cd){ cd=String(cd||''); for(var i=0;i<_prods.length;i++){ if(String(_prods[i].prodCd)===cd) return _prods[i]; } return null; }
function sphSuggest(){
  var q=(document.getElementById('sphQ').value||'').trim().toLowerCase(), l=document.getElementById('sphList'); _sph.cd=''; _sph.list=[];
  if(!q){ sphHide(); return; }
  for(var i=0;i<_prods.length && _sph.list.length<40;i++){ var p=_prods[i]; var hay=(String(p.prodCd)+' '+(p.prodNm||'')+' '+(p.spec||'')).toLowerCase(); if(hay.indexOf(q)>=0) _sph.list.push(p); }
  var exact=sphProd(document.getElementById('sphQ').value.trim());
  if(exact){ _sph.cd=String(exact.prodCd); clearTimeout(_sph.tm); _sph.tm=setTimeout(function(){ if(_sph.cd===String(exact.prodCd)){ sphHide(); sphLoad(); } }, 400); }
  if(!_sph.list.length){ l.innerHTML='<div style="color:#8a97a4;cursor:default">후보 없음 — Enter 를 누르면 친 코드로 조회합니다</div>'; l.style.display='block'; return; }
  l.innerHTML=_sph.list.map(function(p,i){ return '<div data-i="'+i+'" onmousedown="sphPick('+i+')"><b>'+esc(p.prodCd)+'</b> '+esc(p.prodNm||'')+(p.spec?' <span style="color:#8a97a4">'+esc(p.spec)+'</span>':'')+'</div>'; }).join('');
  l.style.display='block'; _sph.idx=-1;
}
function sphKey(e){
  var l=document.getElementById('sphList'), on=l.style.display==='block';
  if(e.key==='ArrowDown'||e.key==='ArrowUp'){ if(!on) return; e.preventDefault(); var nI=_sph.idx+(e.key==='ArrowDown'?1:-1); if(nI<0) nI=_sph.list.length-1; if(nI>=_sph.list.length) nI=0; _sph.idx=nI;
    Array.prototype.forEach.call(l.children, function(d,i){ d.classList.toggle('sel', i===nI); }); var sel=l.children[nI]; if(sel&&sel.scrollIntoView) sel.scrollIntoView({block:'nearest'}); return; }
  if(e.key==='Enter'){ e.preventDefault(); if(on && _sph.list.length) sphPick(_sph.idx>=0?_sph.idx:0); else { var q=(document.getElementById('sphQ').value||'').trim().split(' ')[0]; if(q.length>=4){ _sph.cd=q; sphHide(); sphLoad(); } } return; }
  if(e.key==='Escape'){ sphHide(); }
}
function sphPick(i){ var p=_sph.list[i]; if(!p) return; _sph.cd=String(p.prodCd); document.getElementById('sphQ').value=p.prodCd+' '+(p.prodNm||''); sphHide(); sphLoad(); }
function sphHead(on){ var tb=document.getElementById('saListBody').parentNode, th=tb.tHead; if(!th) return; if(_sph.thead0==null) _sph.thead0=th.innerHTML;
  if(on) th.innerHTML='<tr><th style="width:92px">판매일자</th><th style="width:56px">번호</th><th style="width:70px">코드</th><th>거래처 / 상품명(전표에 적힌 것)</th><th style="width:84px">담당</th><th style="width:60px">BOX</th><th style="width:60px">EA</th><th style="width:78px">수량</th><th style="width:84px">단가</th><th style="width:100px">공급가</th></tr>';
  else th.innerHTML=_sph.thead0; }
function sphExit(){ if(!_sph.mode) return; _sph.mode=false; _sph.cd=''; document.getElementById('sphQ').value=''; sphHead(false); var hd=document.getElementById('sphHead'); if(hd) hd.style.display='none'; }
function sphLoad(){
  var b=document.getElementById('saListBody');
  if(!_sph.cd){ swAlert('품목을 고르세요 — 코드나 상품명을 치면 후보가 뜹니다.'); return; }
  var p=sphProd(_sph.cd)||{}; _sph.mode=true; sphHead(true); _list=[]; _lShown=0;
  b.innerHTML='<tr><td colspan="10" class="sa-msg">조회 중…</td></tr>';
  /* 지운 전표도 함께 읽는다(2026-11-25) — 실패·옛 서버면 빈 목록이라 종전 화면 그대로 */
  Promise.all([ post('/mangr/salesHistByProd.do','prodCd='+encodeURIComponent(_sph.cd)).then(function(r){ return r.json(); }), sphDelLoad(_sph.cd) ]).then(function(pa){
    var j=pa[0], del=pa[1]||[];
    if(!_sph.mode) return;
    var rows=(j&&j.data)||[], h='', tq=0, ta=0, groups=[], gmap={};
    rows.forEach(function(o){ var k=String(o.custCd||'')+'|'+(o.custNm||''); var g=gmap[k]; if(!g){ g=gmap[k]={ nm:o.custNm||'(거래처 없음)', cd:o.custCd||'', rows:[], qty:0, amt:0, last:'' }; groups.push(g); } g.rows.push(o); var sg=(String(o.trxGb||'').indexOf('반품')>=0)?-1:1; g.qty+=sg*n(o.qty); g.amt+=sg*n(o.supplyAmt); if(String(o.saleDt||'')>g.last) g.last=String(o.saleDt||''); tq+=sg*n(o.qty); ta+=sg*n(o.supplyAmt); });
    groups.forEach(function(g){
      h+='<tr class="sphv"><td colspan="10">🏢 '+esc(g.nm)+(g.cd?' <span style="font-weight:400;color:#5a6b7a">['+esc(g.cd)+']</span>':'')+' <span style="font-weight:400;color:#37475a;margin-left:10px">전표 '+g.rows.length+'건 · 수량 '+fmt(g.qty)+' · 공급가 '+fmt(g.amt)+' · 최근 '+esc(fmtDt(g.last))+'</span></td></tr>';
      g.rows.forEach(function(o){ var ret=String(o.trxGb||'').indexOf('반품')>=0;
        h+='<tr class="sphi" onclick="sphOpen('+o.saleSeq+', this)" title="누르면 이 전표를 엽니다"><td>'+esc(fmtDt(o.saleDt))+'</td><td>'+esc(o.saleNo)+'</td><td style="color:#5a6b7a;font-size:12.5px">'+esc(o.custCd||'')+'</td>'
          +'<td class="txt" style="text-align:left;white-space:normal;color:#37475a">'+esc(o.prodNm||'')+(o.extCd&&String(o.extCd)!==String(o.prodCd)?' <span style="font-size:11px;color:#274b8f" title="매칭코드로 판 줄">🔖'+esc(o.extCd)+'</span>':'')+(ret?' <span class="ret" style="color:#a6241c;font-weight:700">['+esc(o.trxGb)+']</span>':'')+'</td>'
          +'<td>'+esc(o.mgrNm||'')+'</td><td class="num">'+n(o.boxQty)+'</td><td class="num">'+n(o.eaQty)+'</td><td class="num'+(ret?' ret':'')+'"><b>'+fmt(o.qty)+'</b></td><td class="num">'+fmt(o.unitPrice)+'</td><td class="num">'+fmt(o.supplyAmt)+'</td></tr>'; });
    });
    if(!rows.length) h='<tr><td colspan="10" class="sa-msg">이 품목이 든 판매전표가 없습니다.</td></tr>';
    h+=sphDelHtml(del);
    b.innerHTML=h;
    document.getElementById('saTotal').textContent=rows.length;
    var hd=document.getElementById('sphHead'); hd.style.display=''; hd.innerHTML='🔎 <b>'+esc(_sph.cd)+'</b> '+esc(p.prodNm||'')+(p.spec?' <span style="color:#8a97a4">'+esc(p.spec)+'</span>':'')+' · 거래처 <b>'+groups.length+'곳</b> · 전표 '+rows.length+'건 · 수량 '+fmt(tq)+' · 공급가 '+fmt(ta)+(rows.length>=500?' <span style="color:#a6241c">(최근 500줄까지만)</span>':'')+' <span style="color:#8a97a4">— 날짜 무관 · 지우고 [리스트조회]로 돌아갑니다</span>';   /* 요약은 표 위 한 줄에 (발주서 관리와 같은 꼴, 2026-11-05) */
  }).catch(function(e){ b.innerHTML='<tr><td colspan="10" class="sa-msg" style="color:#c0392b">조회 오류 : '+esc(e.message)+'</td></tr>'; });
}
/* ★품목 판매이력 맨 아래 «지운 전표» (2026-11-25 사용자 「판매등록 품목 판매이력에도 지운 전표 보이게 해줘」 — 매입등록 pphDelLoad·pphDelHtml 의 판매 판).
     자료 = 품목별재고현황 「삭제된 출고」 줄과 같은 /prod/prodDelPurchList.do 응답의 sales(그 품목이 든 지운 판매전표 · 지운 때 최근 순 20).
     수량 = 그 전표가 재고에서 뺐던 수량(합계수량 − 출고차감 · 반품 전표였으면 「반품」 표시). 합계·건수(위 요약 줄 · Total)에는 안 넣는다.
     줄의 [↩ 되살리기] = [🗑 삭제 전표] 창의 것과 같은 sdlRestore(seq) — 되살린 뒤 saLoad 가 이 목록을 다시 읽는다. */
function sphDelLoad(cd){
  return post('/prod/prodDelPurchList.do','prodCd='+encodeURIComponent(cd))
    .then(function(r){ return r.ok ? r.json() : null; })
    .then(function(j){ if (typeof j === 'string') { try { j = JSON.parse(j); } catch(e){ j = null; } } return (j && j.result === 'OK' && j.sales) || []; })
    .catch(function(){ return []; });
}
function sphDelHtml(list){
  list = (list||[]).filter(function(o){ return Math.abs(n(o.qty)) > 0.0001; });
  if (!list.length) return '';
  var h = '<tr class="sphv sphdel"><td colspan="10" style="background:#f1f2f4;color:#55606c">🗑 지운 전표 '+list.length+'건'
        + ' <span style="font-weight:400;margin-left:10px">삭제된 전표라 재고·매출·위 합계에 들어 있지 않습니다 (보기만 — 되살리기는 목록 오른쪽 [🗑 삭제 전표]에서)</span></td></tr>';
  list.forEach(function(o){
    var del = String(o.delDttm||''), who = o.delUserNm || o.delUser || '', q = n(o.qty), ret = q < 0;
    h += '<tr class="sphdel" style="color:#8a97a4;cursor:default" title="'+esc(fmtDt(o.saleDt)+'-'+(o.saleNo||'')+' 전표 — '+del+' '+who+' 삭제')+'">'
       + '<td>'+esc(fmtDt(o.saleDt))+'</td><td>'+esc(o.saleNo||'')+'</td><td style="font-size:12.5px">'+esc(o.custCd||'')+'</td>'
       + '<td class="txt" style="text-align:left;white-space:normal">'+esc(o.custNm||'')+(ret ? ' <span style="color:#a6241c;font-weight:700">[반품]</span>' : '')
       +   ' <span style="color:#c0392b;font-weight:700;white-space:nowrap">[삭제 '+esc(del.slice(0,16))+(who ? ' · '+esc(who) : '')+']</span></td>'
       + '<td></td>'   /* [↩ 되살리기] 단추는 뺐다 (2026-11-25 「품목 이력의 지운 전표 되살리기도 빼줘」) — 되살리기는 [🗑 삭제 전표] 창에서. 칸은 남겨 10칸 그대로 */
       + '<td class="num"></td><td class="num"></td><td class="num"><b>'+fmt(Math.abs(q))+'</b></td><td class="num">'+fmt(o.unitPrice)+'</td><td class="num">'+fmt(Math.abs(n(o.amt)))+'</td></tr>';
  });
  return h;
}
function sphOpen(seq, tr){
  post('/mangr/salesTrxDetail.do','saleSeq='+seq).then(function(r){return r.json();}).then(function(j){ var d=j&&j.data; if(!d) return; saApply(d);
    Array.prototype.forEach.call(document.querySelectorAll('#saListBody tr'), function(x){ x.classList.toggle('on', x===tr); }); });
}
function saPick(i){
  var o = _list[i]; if(!o) return;
  if(window.ppvLoad) window.ppvLoad();
  post('/mangr/salesTrxDetail.do','saleSeq='+o.saleSeq).then(function(r){return r.json();}).then(function(j){
    var d = j&&j.data; if(!d) return;
    saApply(d);
    Array.prototype.forEach.call(document.querySelectorAll('#saListBody tr.on'), function(tr){ tr.classList.remove('on'); });
    Array.prototype.forEach.call(document.querySelectorAll('#saListBody tr:not(.itl)'), function(tr,k){ tr.classList.toggle('on', k===i); });   /* 품목 줄(tr.itl)은 세지 않는다 (2026-12-11) */
  });
}
/* 서버에서 읽은 전표 1건을 상단 입력 영역에 그대로 얹는다 (선택·새로고침 공용) */
function saApply(d){
  _cur = d;
  d._fixQ = saFixSum(d.items); d._fixDt = d.saleDt;   /* 불러온 순간의 품목별 수량·날짜 — 수정 저장 때 «달라진 품목»만 안내하려고 (2026-11-25 saFixGuard) */
  _quoteLink = (d && d.quoteSeq) ? { quoteSeq:d.quoteSeq, docNo:d.quoteDocNo||'' } : null; saQtTag();   // 견적 연결 (2026-10-06)
  _shareUrl = '';                 /* 다른 전표를 열었으니 공개 주소도 그 전표 것으로 다시 받는다 (2026-09-09) */
  _curNet = n(d.totAmt) - n(d.payAmt) - n(d.dcAmt);   // 이 전표가 현잔고에 이미 반영해 둔 금액
  document.getElementById('saDt').value = fmtDt(d.saleDt);
  document.getElementById('saNo').value = d.saleNo;
  var v = document.getElementById('saVenNm'); v.value = d.custNm||''; v.dataset.cd = d.custCd||'';
  var m = document.getElementById('saMgrNm'); m.value = d.mgrNm||''; m.dataset.cd = d.mgrCd||'';
  /* 저장된 전표를 열 때도 그 거래처의 부가세 설정을 적용한다 —
     안 하면 직전에 보던 거래처의 설정이 남아 금액이 달리 보인다. */
  saVenVat(_vendors.filter(function(x){ return String(x.vendorCd)===String(d.custCd||''); })[0]);
  saWhSet(d.whCd, d.whNm, d.dlvTo);
  document.getElementById('saDlvDt').value = d.dlvDt ? fmtDt(d.dlvDt) : '';
  document.getElementById('saRemark').value = d.remark||'';
  document.getElementById('saPayGb').value = d.payGb||'외상';
  document.getElementById('saPayAmt').value = n(d.payAmt);
  document.getElementById('saDcAmt').value = n(d.dcAmt);
  /* 매칭판매 표기(extCd)는 이제 DB(TBL_SALES_TRX_DTL.EXT_CD)에서 그대로 온다 (2026-08-06 신설) —
     품명 추정 방식은 통보명=마스터명인 상품에서 오판해 폐기. EXT_CD 칼럼 추가 이전의 옛 전표는 표시가 없다(정확). */
  _rows = (d.items||[]).map(function(x){ x.taxGb='과세';
    x._dcAuto = false;   /* 저장된 전표의 DC 는 그 전표의 사실 — 거래처 DC율로 다시 계산하지 않는다 (2026-09-11) */
    /* 옛 전표 보정 (2026-09-05) : 음수 수량으로 저장된 줄은 「반품 + 양수」로 — 매입등록과 같은 규칙 */
    if (n(x.qty) < 0 || n(x.boxQty) < 0 || n(x.eaQty) < 0) {
      if (!isRtn(x.trxGb)) x.trxGb = '반품';
      ['boxQty','eaQty','qty','amt','supplyAmt','vatAmt','totAmt'].forEach(function(k){ x[k] = Math.abs(n(x[k])); });
    }
    /* ★옛 규칙 전표 보정 (2026-09-10) : 합계 = BOX × 입수 + EA 로 바뀌기 전 줄은 BOX = EA = 합계로 저장돼 있다.
         그대로 두면 단가 한 칸만 고쳐도 saCalcRow 가 합계를 새 식으로 다시 세어 **수량·금액이 몰래 바뀐다**.
         ⇒ 저장된 합계가 새 식과 안 맞는 줄은 「BOX 0 · EA = 저장된 합계」로 — 합계·금액은 저장값 그대로 남는다. */
    if (n(x.qty) !== n(x.boxQty) * (n(x.packQty)||1) + n(x.eaQty)) { x.boxQty = 0; x.eaQty = n(x.qty); }
    return x; });
  _rows.push(emptyRow());
  /* 저장된 품명은 그대로 둔다(그 전표의 사실). 표기표는 이후 '품목 추가' 에만 쓴다. */
  saXrefLoad(d.custCd||'', false);
  saStateSet('edit', fmtDt(d.saleDt)+' / '+d.saleNo);
  saRender(); saVenBal(d.custCd);
}
/* ── 복사저장 ─────────────────────────────────────────
     지난 전표의 명세를 그대로 두고 '판매일자'와 '거래처'만 바꿔 새 전표로 만든다.
     같은 물건을 다른 거래처에도 팔거나, 같은 거래처에 반복 판매할 때 쓴다.
     팝업에서 일자·거래처를 고르면 그 조건으로 상단에 복사본이 올라온다(저장은 아직 안 함). */
var _cpSrc = -1;
function saCopy(i){
  _cpSrc = i;
  var o = _list[i];
  document.getElementById('cpDt').value = o ? fmtDt(o.saleDt) : today();
  document.getElementById('cpQ').value = '';
  saCopyRender();
  document.getElementById('saCopyPop').classList.add('on');
}
function saCopyClose(){ document.getElementById('saCopyPop').classList.remove('on'); }
/* 거래처 팝업 공통 정렬 — <총판매금액 많은 순>, 같거나 없으면 이름순(2026-08-04 요청) */
function saVenSort(l){
  l.sort(function(a,b){
    var d = ((_venSum[b.vendorCd]||{}).s||0) - ((_venSum[a.vendorCd]||{}).s||0);
    return d || String(a.vendorNm||'').localeCompare(String(b.vendorNm||''), 'ko');
  });
  return l;
}
function saCopyRender(){
  var q = (document.getElementById('cpQ').value||'').toLowerCase();
  var l = saVenSort(_vendors.filter(function(o){
    if(!saVenFit(o)) return false;
    if(!q) return true;
    return [o.vendorCd,o.vendorNm,o.alias,o.ceoNm,o.mgrNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
  })).slice(0,200);
  document.getElementById('cpBody').innerHTML = l.length ? l.map(function(o){
    return '<tr class="pick" onclick="saCopyPick(\''+esc(o.vendorCd)+'\')"><td>'+esc(o.vendorCd)+'</td>'
         + '<td class="txt" style="text-align:left">'+esc(o.vendorNm)+'</td><td>'+esc(o.alias)+'</td>'
         + '<td>'+esc(o.ceoNm)+'</td><td>'+esc(o.mgrNm)+'</td></tr>';
  }).join('') : '<tr><td colspan="7" class="sa-msg">검색 결과가 없습니다.</td></tr>';
}
function saCopyPick(cd){
  var src = _list[_cpSrc]; if(!src) { saCopyClose(); return; }
  var ven = _vendors.filter(function(x){ return String(x.vendorCd)===String(cd); })[0];
  var dt  = document.getElementById('cpDt').value || today();
  saCopyClose();
  post('/mangr/salesTrxDetail.do','saleSeq='+src.saleSeq).then(function(r){return r.json();}).then(function(j){
    var d = j&&j.data; if(!d) return;
    saApply(d);                       // 명세를 그대로 올린 뒤
    _cur = null; _curNet = 0;         // 새 전표로 돌린다 — 현잔고에 반영된 게 없다
    saDpOff();
    document.getElementById('saDt').value = dt;
    /* ★납품일자는 비운다(=판매일로 저장) — 원본 전표의 납품일자가 남으면 원장·수금에서 원본 날짜로 들어간다
         (2026-11-09 샐러드 플러스 12월 5장이 01-08 전표를 복사해 납품일자 20260108 로 저장 → 원장 12월에서 사라짐). */
    document.getElementById('saDlvDt').value = '';
    if (ven) {
      var v = document.getElementById('saVenNm'); v.value = ven.vendorNm||''; v.dataset.cd = ven.vendorCd||'';
      saVenBal(ven.vendorCd);         // 바뀐 거래처의 현잔고·원장으로 갱신
    }
    saStateSet('new', '복사본 · ' + dt + ' / ' + (ven?ven.vendorNm:'') + ' · 내용 확인 후 [저장]');
    saNextNo();
    Array.prototype.forEach.call(document.querySelectorAll('#saListBody tr'), function(tr){ tr.classList.remove('on'); });
  }).catch(function(e){ swErr('복사에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
}

/* ── 거래처 / 상품 / 단가이력 팝업 ───────────────────── */
/* ── 거래처 거래유형 필터 (2026-08-03 요청) ─────────────────────────
     이 화면은 '매출' 화면이라 매출 거래처만 보여 주는 게 맞다(거래처가 400여 종이라
     반대편 거래처가 섞이면 고르기 어렵다). 다만 —
     · '매입&매출' 은 양쪽 다 보인다.
     · **거래유형이 안 적힌 예전 거래처는 그대로 보여 준다** — 안 그러면 분류를 안 해 둔
       거래처가 화면에서 통째로 사라져 "거래처가 없어졌다" 가 된다.
     · [전체] 로 끄면 모두 보인다(오분류를 찾을 때 필요). */
  var _venAll = false;
  function saVenFit(o){
    if (_venAll) return true;
    var g = String((o && o.vendorGb) || '');
    return !g || g.indexOf('매출') >= 0;
  }
  function saVenAll(on){
    _venAll = !!on;
    var b = document.getElementById('saVenAllBtn');
    if (b) { b.textContent = _venAll ? '전체 ✔' : '전체'; b.classList.toggle('teal', _venAll); }
    saVenRender();
  }
  /* 없는 거래처를 이 자리에서 등록 — 저장되면 목록에 넣고 곧바로 고른 상태로 만든다 */
  function saVenNew(){
    var box = document.getElementById('saVenNm');
    var typed = (box && box.value || '').trim();
    /* 팝업 검색칸에 친 글자가 있으면 그걸 우선 쓴다(대개 거기서 못 찾아 누른다) */
    var q = document.getElementById('saVenQ');
    if (q && document.getElementById('saVenPop').classList.contains('on') && (q.value||'').trim()) typed = q.value.trim();
    _vendorQuickOpen({
      gb: '매출', ctx: CTX, name: typed,
      list: function(){ return _vendors; },
      onDone: function(o){
        _vendors.push(o);
        saVenClose();
        if (box) { box.value = o.vendorNm; box.dataset.cd = o.vendorCd; }
        saVenPick(o.vendorCd);
        swOk('거래처를 등록했습니다 — '+o.vendorNm+' ('+o.vendorCd+')');
      }
    });
  }
  function saVenOpen(){ document.getElementById('saVenPop').classList.add('on'); document.getElementById('saVenQ').value=''; saVenRender(); }
function saVenClose(){ document.getElementById('saVenPop').classList.remove('on'); }
function saVenRender(){
  var q = (document.getElementById('saVenQ').value||'').toLowerCase();
  var l = saVenSort(_vendors.filter(function(o){
    if(!saVenFit(o)) return false;
    if(!q) return true;
    return [o.vendorCd,o.vendorNm,o.alias,o.ceoNm,o.mgrNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
  })).slice(0,200);
  /* 같은 이름이 둘 이상이면 ⚠ (2026-10-19 — 제이투팩(주)가 매출·매입 두 코드로 있어 엉뚱한 쪽을 골랐었다) */
  var _venDupCnt={}; _vendors.forEach(function(o){ var k=String(o.vendorNm||'').trim(); _venDupCnt[k]=(_venDupCnt[k]||0)+1; });
  document.getElementById('saVenBody').innerHTML = l.length ? l.map(function(o){
    var gb = String(o.vendorGb||''), vt = String(o.vatGb||'') || VAT_DEF;
    var sum = _venSum[o.vendorCd] || {};
    return '<tr class="pick" onclick="saVenPick(\''+esc(o.vendorCd)+'\')"><td>'+esc(o.vendorCd)+'</td><td class="txt" style="text-align:left">'+esc(o.vendorNm)+((_venDupCnt[String(o.vendorNm||'').trim()]||0)>1?' <span style="font-size:11px; font-weight:800; color:#9a4b00; background:#fff1e0; border:1px solid #f0c9a4; border-radius:6px; padding:0 5px" title="같은 이름의 거래처가 '+_venDupCnt[String(o.vendorNm||'').trim()]+'개 있습니다 — 코드·거래유형을 보고 고르세요">⚠ 같은 이름 '+_venDupCnt[String(o.vendorNm||'').trim()]+'개</span>':'')+'</td>'
         /* 거래유형·부가세도 같이 보여 준다 (2026-08-03 요청) — 고르기 전에 성격을 알 수 있게.
            부가세가 비어 있는 예전 거래처는 '별도*' 로 — 계산도 별도로 하고 있음을 별표로 알린다. */
         + '<td>'+(gb ? '<span class="vp-gb'+(gb.indexOf('&')>=0?' both':'')+'">'+esc(gb)+'</span>'
                      : '<span class="vp-gb none">미지정</span>')+'</td>'
         + '<td><span class="vat-tag'+(vt==='면세'?' free':(vt==='포함'?' inc':''))+'">'+esc(vt)+(o.vatGb?'':'*')+'</span></td>'
         /* 총판매·총매입 — 0 이면 빈칸(숫자 소음을 줄인다). 이 목록의 정렬 기준이 총판매다.
            ★총판매에는 <정산서 매출과 판매전표가 모두> 들어간다 — hover 로 내역을 보여 준다(2026-08-04). */
         + '<td class="num"'+(sum.s ? ' title="정산서 '+fmt(sum.st)+' + 판매전표 '+fmt(sum.tx)+' = '+fmt(sum.s)+'"' : '')+'>'
         +   (sum.s ? fmt(sum.s) : '')+'</td>'
         + '<td class="num">'+(sum.p ? fmt(sum.p) : '')+'</td>'
         + '<td>'+esc(o.alias)+'</td><td>'+esc(o.ceoNm)+'</td><td>'+esc(o.mgrNm)+'</td></tr>';
  }).join('') : '<tr><td colspan="9" class="sa-msg">검색 결과가 없습니다.</td></tr>';
}
function saVenPick(cd){
  var o = _vendors.filter(function(x){ return String(x.vendorCd)===String(cd); })[0]; if(!o) return;
  /* 💬 카톡 주문 창에서 [거래처]로 열었으면 그 묶음에 넣고 끝 — 본 화면 거래처는 건드리지 않는다 (2026-09-04) */
  if (_kt.venRowTarget != null) { var rid=_kt.venRowTarget; _kt.venRowTarget=null; saVenClose(); ktSetRowVen(rid, o); return; }   // 💬 줄 하나만 (2026-09-05)
  if (_kt.venTarget != null) { var gi=_kt.venTarget; _kt.venTarget=null; saVenClose(); ktSetGroupVen(gi, o); return; }
  /* 📥 엑셀 업로드 창의 거래처 칸에서 열었으면 그 묶음(같은 이름 전부)에 넣고 끝 (2026-11-06) */
  if (_xu.venTarget != null) { var xg=_xu.venTarget; _xu.venTarget=null; saVenClose(); xuSetVen(xg, o); return; }
  var v = document.getElementById('saVenNm'); v.value = o.vendorNm||''; v.dataset.cd = o.vendorCd||'';
  saVenVat(o);
  saVenClose(); saVenBal(o.vendorCd); saXrefLoad(o.vendorCd);
}

/* ── 거래처 표기(품명) ────────────────────────────────────
     ★출고는 '거래처가 요청한 품목명' 으로 나가야 한다 (2026-08-01).
     코네트 품목은 하나지만 거래처는 같은 물건을 자기 이름으로 부른다. 그 이름을 명세 품명에
     채워 저장하면 TBL_SALES_TRX_DTL.PROD_NM 에 그대로 남아 명세서·조회에 그 이름으로 보인다.
     · 표기가 없는 품목은 우리 PROD_NM 을 그대로 쓴다(_xrefNm 에 없으면 원래 동작).
     · 품명 칸은 입력칸이 아니라 표시 전용이라, 거래처를 바꾸면 담긴 행도 다시 맞춰도 안전하다
       (사람이 손으로 고쳐 둔 값을 덮어쓸 여지가 없다).
     · 우리 품명은 사라지지 않는다 — 셀 hover(title)로 함께 보여 준다. */
var _xrefNm = {};        // 우리 prodCd → 그 거래처 표기(EXT_ITEM_NM)
/* 우리 품명은 '상품마스터(_prods)' 에서 직접 읽는다 (2026-08-01).
   ★행에 찍힌 prodNm 을 우리 이름으로 기억해 두면 안 된다 — 저장된 전표를 불러올 때 거기 찍힌 것은
     이미 '거래처 표기' 라, 그걸 우리 이름으로 잘못 기억하면 다른 거래처로 바꿀 때 옛 거래처 이름이 남는다. */
var _ourNmMap = null;
function saOurNm(cd){
  if(!cd) return '';
  var n0 = (_prods||[]).length;
  if(!_ourNmMap || _ourNmMap.__n !== n0){       // 마스터가 늦게 도착하므로 건수가 바뀌면 다시 만든다
    _ourNmMap = { __n: n0 };
    (_prods||[]).forEach(function(p){ if(p.prodCd) _ourNmMap[p.prodCd] = p.prodNm; });
  }
  return _ourNmMap[cd] || '';
}
/* apply=false 로 부르면 표기표만 받아 두고 담긴 행은 건드리지 않는다.
   ★저장된 전표를 불러올 때가 그 경우다 — 그때 찍힌 이름이 그 전표의 사실이므로,
     지금 매핑이 바뀌었다고 과거 전표의 품명을 조용히 갈아치우면 안 된다. */
function saXrefLoad(cd, apply){
  if(apply === undefined) apply = true;
  _xrefNm = {};
  if(!cd){ if(apply) saXrefApply(); return; }
  post('/prod/xrefNames.do','vendorCd='+encodeURIComponent(cd))
    .then(function(r){return r.json();})
    .then(function(j){
      ((j&&j.data)||[]).forEach(function(x){ if(x.prodCd && x.extItemNm) _xrefNm[x.prodCd]=x.extItemNm; });
      if(apply) saXrefApply();
    })
    .catch(function(){ if(apply) saXrefApply(); });   // 실패해도 우리 품명으로 그냥 간다
}
/* 그 거래처 표기로 품명을 맞춘다(표기 없으면 우리 품명으로 되돌린다) */
function saXrefApply(){
  var changed = false;
  _rows.forEach(function(o){
    if(!o.prodCd) return;
    var want = _xrefNm[o.prodCd] || saOurNm(o.prodCd) || o.prodNm;
    if(want && want !== o.prodNm){ o.prodNm = want; changed = true; }
  });
  if(changed) saRender();
}
/* 품목을 담을 때 쓸 이름 — 그 거래처 표기 우선 */
function saNmFor(prodCd, ourNm){
  return (prodCd && _xrefNm[prodCd]) ? _xrefNm[prodCd] : ourNm;
}
/* 현잔고 = 그 거래처의 미수 누계 = 매출 − DC − 수금 − 할인.
   수금등록(rcvReg)과 같은 쿼리·같은 식이라 두 화면 잔고가 어긋나지 않는다.
   여기 매출에는 정산서(TBL_SALES_MST)와 판매전표가 함께 들어간다. */
function saVenBal(cd){
  if(!cd){ document.getElementById('saBalNow').textContent='0'; saCalc(); saLedger(''); return; }
  /* ★원장 조회 한 번으로 현잔고까지 계산한다(2026-08-04 "깜박거림") —
       종전엔 같은 custLedger.do 를 잔고용·원장용으로 <두 번> 불러 화면이 두 번 출렁였다.
       잔고 = 원장 마지막 누계와 같은 식이라 saLedger 안에서 함께 채운다. */
  saLedger(cd);
}

/* ── 거래처 원장(분개장) ──────────────────────────────
     서버는 일자별 매출·DC·수금·할인만 준다. 잔고 누계와 [월 계]·[합 계] 는 여기서 만든다
     (원본 화면과 같은 형태 — 월이 바뀌는 자리에 월계 줄을 끼워 넣는다). */
/* ★ 원장을 그린 거래처를 따로 들고 있는다 (2026-07-31).
     저장 후 saNew() 는 상단 거래처를 비우지만 원장은 그대로 남는다. 그 상태에서
     원장 일자를 눌렀을 때 상단 거래처(빈 값)를 보면 아무 일도 안 일어난 것처럼 죽는다.
     원장에 보이는 것이 곧 이 거래처이므로, 일자 클릭은 이 값을 기준으로 삼는다. */
var _lgCd = '', _lgSeq = 0;
function saLedger(cd){
  _lgCd = cd || '';
  var tb = document.getElementById('lgBody'), wrap = document.getElementById('lgWrap');
  var seq = ++_lgSeq;                     /* 행을 연달아 눌러도 <마지막 요청>만 화면에 남는다 */
  document.getElementById('lgVen').textContent = cd ? (document.getElementById('saVenNm').value||cd) : '—';
  if(!cd){ tb.innerHTML='<tr><td colspan="6" class="sa-msg">거래처를 선택하세요.</td></tr>'; document.getElementById('lgFoot').innerHTML=''; return; }
  /* ★깜박임 방지(2026-08-04) — 표를 지우지 않는다. 종전엔 '불러오는 중…' 으로 비웠다가
       다시 그려서 행을 누를 때마다 원장이 하얗게 번쩍였다. 기존 내용을 살짝 흐리게만 두고
       새 자료가 오면 통째로 갈아끼운다. */
  wrap.style.transition = 'opacity .15s'; wrap.style.opacity = '.55';
  post('/mangr/custLedger.do','custCd='+encodeURIComponent(cd)).then(function(r){return r.json();}).then(function(j){
    if (seq !== _lgSeq) return;           /* 더 새 요청이 이미 나갔다 — 이 응답은 버린다 */
    wrap.style.opacity = '';
    var l = (j&&j.data)||[];
    if(!l.length){
      tb.innerHTML='<tr><td colspan="6" class="sa-msg">거래 내역이 없습니다.</td></tr>';
      document.getElementById('lgFoot').innerHTML='';
      document.getElementById('saBalNow').textContent='0'; saCalc();
      return;
    }
    var h='', bal=0, mm=null, m={p:0,d:0,y:0,c:0}, t={p:0,d:0,y:0,c:0};
    function monthRow(){
      if(mm===null) return '';
      return '<tr style="background:#e8f6ec"><td>[월 계]</td><td class="num">'+fmt(m.p)+'</td><td class="num">'+fmt(m.d)
           + '</td><td class="num">'+fmt(m.y)+'</td><td class="num">'+fmt(m.c)+'</td><td></td></tr>';
    }
    l.forEach(function(o){
      var dt = String(o.dt||''), ym = dt.slice(0,6);
      var p=n(o.saleAmt), d=n(o.dcAmt), y=n(o.rcvAmt), c=n(o.discAmt);
      if(mm!==null && ym!==mm){ h+=monthRow(); m={p:0,d:0,y:0,c:0}; }
      mm = ym;
      bal += p - d - y - c;
      m.p+=p; m.d+=d; m.y+=y; m.c+=c;
      t.p+=p; t.d+=d; t.y+=y; t.c+=c;
      /* 일자 줄 클릭 → 그 날 매출품목 팝업(2026-07-31). [월 계]·[합 계] 줄은 클릭 대상이 아니다 */
      h += '<tr onclick="saDayOpen(\''+dt+'\')" title="클릭 → 이 날 매출품목 보기">'
         + '<td>'+esc(fmtDt(dt))+'</td><td class="num">'+fmt(p)+'</td><td class="num">'+fmt(d)
         + '</td><td class="num">'+fmt(y)+'</td><td class="num">'+fmt(c)+'</td><td class="num"><b>'+fmt(bal)+'</b></td></tr>';
    });
    h += monthRow();
    tb.innerHTML = h;
    /* 합계는 스크롤 영역 밖에 — 아무리 내려도 항상 보인다 */
    document.getElementById('lgFoot').innerHTML =
      '<tr><td>합 계</td><td>'+fmt(t.p)+'</td><td>'+fmt(t.d)+'</td><td>'+fmt(t.y)+'</td><td>'+fmt(t.c)+'</td><td>'+fmt(bal)+'</td></tr>';
    /* 현잔고 = 원장 마지막 누계 — 같은 응답으로 함께 채운다(별도 조회 없음) */
    document.getElementById('saBalNow').textContent = fmt(bal); saCalc();
  }).catch(function(e){
    if (seq !== _lgSeq) return;
    wrap.style.opacity = '';
    tb.innerHTML='<tr><td colspan="6" class="sa-msg" style="color:#c0392b">원장 조회 오류</td></tr>';
  });
}

/* 열 때마다 기준자료를 다시 읽는다 — 방금 등록한 상품·매칭코드가 바로 보여야 한다(재로그인 없이).
   먼저 들고 있던 목록으로 즉시 그리고, 새 목록이 도착하면 saProdRefreshed 가 다시 그린다(기다리게 하지 않는다). */
function saProdOpen(i){
  if(window.ppvLoad) window.ppvLoad();   /* 상품 사진 정보 — 창을 열 때마다 다시 */
  _prodTargetRow=i;
  document.getElementById('saProdPop').classList.add('on');
  var q=document.getElementById('saProdQ'); q.value='';
  _ppPick = [];                          // 다중선택은 열 때마다 새로 시작
  saProdRender();
  saLoadMasters();
  /* 열리면 바로 검색칸에 커서 — 마우스로 칸을 다시 누를 필요 없이 즉시 친다(2026-08-05 요청, 매입등록과 동일) */
  setTimeout(function(){ q.focus(); }, 0);
}
function saProdClose(){ document.getElementById('saProdPop').classList.remove('on'); }
function saProdRender(){
  var q = (document.getElementById('saProdQ').value||'').toLowerCase();
  /* ★검색은 매칭코드까지 훑는다 (2026-08-01) — 주문서에 적힌 '거래처 코드·거래처 품명' 으로 쳐도
       우리 상품이 나와야 한다. 그 코드로 걸린 상품코드 집합을 먼저 만들어 아래 필터에서 함께 본다. */
  var byExt={};
  if(q) _extItems.forEach(function(e){
    if(!e.prodCd) return;
    if([e.extItemCd,e.extItemNm,e.extSpec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; }))
      byExt[String(e.prodCd)]=1;
  });
  /* 코드로 검색하면 장부 넘겨 보듯 — 걸린 상품(우리 코드·매칭코드, 코드순)을 앞에 두고, 그 뒤에
     **찾은 코드 다음 코드의 상품들을 이어서** 보여 준다(2026-08-05 요청·매입등록과 동일 —
     걸린 것만 나오면 이웃 상품을 못 고른다). 걸린 상품은 코드를 굵은 초록으로 구분. 이름·규격 매치는 맨 뒤. */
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
  document.getElementById('saProdBody').innerHTML = l.length ? l.map(function(o){
    /* ★한 상품에 매칭코드가 여럿일 수 있다 — 전부 보여 주고 **무엇으로 넣을지 골라 누르게** 한다(2026-08-01).
         · 줄(상품코드·상품명) 클릭 = 우리 원코드·우리 품명으로 넣기
         · 🔖 줄 클릭            = 그 거래처 코드·그 품명으로 넣기(주문서에 적힌 대로)
       종전에는 매칭 하나만 골라 보여 주고 자동으로 그 품명을 썼다 — 어느 것으로 들어갔는지 알 수 없었다. */
    var exl=saExtListFor(o.prodCd);
    /* ✔칸 — 체크하면 순번(1,2,3…)이 찍히고 그 순서대로 담긴다. 체크박스 클릭이 줄 클릭(한 건 담기)으로
       번지지 않게 td 에서 끊는다(매입등록과 동일). */
    var k = _ppPick.indexOf(String(o.prodCd));
    /* ★거래중지된 코드 — 「중지」와 중지일을 적고 **고를 수 없게** 한다 (2026-08-17 지시).
       숨기지 않는 이유 : 안 보이면 「있는 코드인데 검색이 안 된다」가 된다. 보여 주고 이유를 말한다.
       ⚠서브코드(🔖) 줄도 이 상품 밑에는 안 붙인다 — 어차피 못 고르는 상품이다. */
    if(o.stopYn==='Y'){
      var sd=String(o.stopFrDt||'');
      if(sd.length===8) sd=sd.slice(0,4)+'-'+sd.slice(4,6)+'-'+sd.slice(6,8);
      /* ★한 줄로 (2026-08-17 지시) — 코드 칸이 좁아 배지·날짜를 아래로 내리면 세 줄이 된다.
         ⇒ 코드 칸엔 **배지만**(줄바꿈 금지), 날짜는 **상품명 뒤에** 붙인다. */
      return '<tr style="background:#f5f6f7;color:#9aa7b3" title="거래중지된 코드입니다 — 쓸 수 없습니다">'
           + '<td></td>'
           + '<td style="white-space:nowrap" data-ppc="'+esc(o.prodCd)+'">'+(window.ppvThumb?window.ppvThumb(o.prodCd):'')+esc(o.prodCd)
           +   ' <span style="display:inline-block;padding:0 5px;border-radius:8px;background:#eceff1;'
           +   'color:#546e7a;font-size:11px;font-weight:700">중지</span></td>'
           + '<td class="txt" style="text-align:left">'+esc(o.prodNm)
           +   (sd?' <span style="font-size:11.5px">('+esc(sd)+' 부터 중지)</span>':'')+'</td>'
           + '<td>'+esc(o.spec)+'</td><td class="num">'+n(o.packQty)+'</td><td class="num">'+fmt(o.salePrice)+'</td></tr>';
    }
    /* 원코드 줄 — 누르면 우리 코드·우리 품명으로 넣는다 */
    var h='<tr class="pick" onclick="saProdPick(\''+esc(o.prodCd)+'\')" title="이 줄을 누르면 우리 원코드로 넣습니다">'
         + '<td style="cursor:pointer" onclick="event.stopPropagation();saProdToggle(\''+esc(o.prodCd)+'\')">'
         +   (k>=0 ? '<b style="color:#137a6c">'+(k+1)+'</b>' : '<input type="checkbox" style="pointer-events:none">')
         + '</td>'
         /* 상품 사진 (2026-12-24 「상품 선택 창에도 사진 있으면」) — 코드 앞 작은 사진. 누르면 크게 보기만 열리고 줄은 담기지 않는다 */
         + '<td data-ppc="'+esc(o.prodCd)+'" style="white-space:nowrap">'+(window.ppvThumb?window.ppvThumb(o.prodCd):'')+(hit[String(o.prodCd)] ? '<b style="color:#137a6c">'+esc(o.prodCd)+'</b>' : esc(o.prodCd))+'</td>'
         + '<td class="txt" style="text-align:left">'+esc(o.prodNm)+'</td>'
         + '<td>'+esc(o.spec)+'</td><td class="num">'+n(o.packQty)+'</td><td class="num">'+fmt(o.salePrice)+'</td></tr>';
    /* 매칭코드 줄 — ★같은 칸(코드는 코드 칸, 품명은 품명 칸)에 맞춰 별도 줄로 둔다(2026-08-01 지적).
       품명 칸에 코드까지 몰아넣으니 어느 것이 코드인지 읽히지 않았다.
       🔖 줄도 ✔ 체크로 다중선택된다(2026-08-06 요청) — 담기면 그 거래처 코드·품명으로 들어간다. */
    h += exl.map(function(e){
      var ek = _ppPick.indexOf('ext:'+String(e.extSeq));
      return '<tr class="pick sa-exrow" onclick="saExtPick('+e.extSeq+')"'
        + ' title="이 거래처 코드·품명으로 넣습니다'+(e.vendorNm?(' — '+esc(e.vendorNm)):'')+'">'
        + '<td style="cursor:pointer" onclick="event.stopPropagation();saExtToggle('+e.extSeq+')">'
        +   (ek>=0 ? '<b style="color:#137a6c">'+(ek+1)+'</b>' : '<input type="checkbox" style="pointer-events:none">')
        + '</td>'
        + '<td>🔖 '+esc(e.extItemCd)+'</td>'
        + '<td class="txt" style="text-align:left">'+esc(e.extItemNm||'')
        +   (e.vendorNm?(' <span style="color:#8a97a3">('+esc(e.vendorNm)+')</span>'):'')+'</td>'
        + '<td>'+esc(e.extSpec||'')+'</td><td class="num"></td>'
        + '<td class="num">'+(e.extPrice!=null?fmt(e.extPrice):'')+'</td></tr>';
    }).join('');
    return h;
  }).join('') : '<tr><td colspan="6" class="sa-msg">검색 결과가 없습니다.</td></tr>';
  saPickInfo();
  saExtRender(q);
}
/* ── 상품 다중선택 담기 (2026-08-06 요청, 매입등록과 동일) ─────────────────
     ✔를 체크한 순서대로 명세에 한꺼번에 담는다. 담긴 줄의 BOX수량은 기본 1 —
     이 화면 규칙(BOX 치면 EA 가 친 대로 따라온다, saSet 참고)대로 EA수량도 1 로 채운다.
     줄 클릭(한 건 즉시 담기)·🔖 매칭코드 줄은 종전 그대로다. */
var _ppPick = [];   // 원코드는 상품코드 그대로, 🔖 매칭코드 줄은 'ext:extSeq' 로 섞여 들어간다(체크 순서 유지)
function saProdToggle(cd){
  cd = String(cd);
  var k = _ppPick.indexOf(cd);
  if (k >= 0) _ppPick.splice(k,1); else _ppPick.push(cd);   // 뺀 자리는 뒤 번호가 당겨진다
  saProdRender();
}
function saExtToggle(seq){
  var tk = 'ext:'+String(seq);
  var k = _ppPick.indexOf(tk);
  if (k >= 0) _ppPick.splice(k,1); else _ppPick.push(tk);
  saProdRender();
}
function saPickInfo(){
  var el = document.getElementById('saPickInfo');
  if (el) el.textContent = _ppPick.length ? ('선택 '+_ppPick.length+'건 — 체크한 순서대로 담깁니다 (BOX수량 1)') : '';
}
function saProdMultiApply(){
  if (!_ppPick.length) { swErr('담을 상품을 체크하세요.<br><span style="font-size:12.5px;color:#3d4d5c">한 건만 담을 때는 줄을 바로 클릭하면 됩니다.</span>'); return; }
  var ven = document.getElementById('saVenNm').dataset.cd || '';
  var rows = _rows.filter(function(o){ return o.prodCd; });
  var added = [], dup = [];
  _ppPick.forEach(function(tk){
    /* 🔖 매칭코드 줄('ext:extSeq')이면 연결된 우리 상품을 찾아 그 거래처 코드·품명으로 담는다(saExtPick 과 같은 규칙) */
    var ext = null, cd = String(tk);
    if (cd.indexOf('ext:') === 0){
      ext = _extItems.filter(function(x){ return String(x.extSeq)===cd.slice(4); })[0];
      if (!ext || !ext.prodCd) return;
      cd = String(ext.prodCd);
    }
    var p = _prods.filter(function(x){ return String(x.prodCd)===String(cd); })[0]; if(!p) return;
    if (rows.some(function(o){ return String(o.prodCd)===String(cd); })) { dup.push(ext?ext.extItemCd:cd); return; }
    var o = emptyRow();
    o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=saNmFor(p.prodCd, p.prodNm); o.spec=p.spec||'';
    o.extCd=null; o.extNm=null;                   // 원코드 기본 — 매칭 체크면 바로 아래에서 덮는다
    if (ext){ o.extCd=ext.extItemCd; o.extNm=ext.extItemNm||''; if(ext.extItemNm) o.prodNm=ext.extItemNm; }
    o.packQty=n(p.packQty)||1; o.taxGb=p.taxGb||'과세';
    o.unitPrice=n(p.salePrice); saCtApply(o);    // 계약단가가 있으면 그것 (2026-10-27)
    o.boxQty=1; o.eaQty=0;                        // BOX수량 기본 1 (2026-08-06 요청) — 합계 = 1 × 입수 (2026-09-10)
    saCalcRow(o);
    rows.push(o); added.push(o);
  });
  rows.push(emptyRow());
  _rows = rows; _pShown = _rows.length;
  saRender(); saProdClose();
  /* 그 거래처의 최근 판매단가가 있으면 그 값으로 덮는다 — 한 건 담기(saProdPick)와 같은 규칙.
     ★이전 비고도 따라온다(2026-09-13 「판매등록도 같게」 — 매입등록과 같은 규칙) — 줄 비고가 비어 있을 때만 채운다. */
  added.forEach(function(o){
    post('/mangr/salesLastPrice.do','prodCd='+encodeURIComponent(o.prodCd)+'&remark='+encodeURIComponent(ven))
      .then(function(r){return r.json();}).then(function(j){
        if(!j) return;
        var ch=false;
        if(j.data && !o._ct){ o.unitPrice=n(j.data); ch=true; }   /* 계약단가가 있으면 최근 단가로 안 덮는다 (2026-10-27) */
        if(j.remark && !o.remark){ o.remark=j.remark; ch=true; }
        if(ch){ saCalcRow(o); saRender(); }
      })
      .catch(function(){});
  });
  if (dup.length) swAlert(added.length+'건을 담았습니다.<br><span style="font-size:12.5px;color:#3d4d5c">이미 명세에 있는 '+dup.length+'건은 건너뛰었습니다 — '+esc(dup.join(', '))+'</span>');
}
/* 거래처 통보품목으로 찾기 (2026-08-01 통화 확정)
     · 원 상품코드를 골라 둔 통보분 → 누르면 그 우리 상품이 그대로 잡힌다(품명은 거래처 통보명으로).
     · 안 골라 둔 것(미연결) → 누르면 알려만 준다. 임의로 다른 상품에 붙이지 않는다.
   현재 거래처의 통보분을 위로 올린다(거래처를 안 가린 공통 통보도 함께). */
/* 우리 상품코드 → 그 거래처가 부르는 코드(매칭코드) 하나 찾기.
   같은 상품에 코드가 여럿이면 ① 지금 고른 거래처 것 ② 거래처를 안 가린 것(신규코드) 순으로 고른다. */
function saExtCdFor(prodCd){
  var l=saExtListFor(prodCd); return l.length?l[0]:null;
}
/* 그 상품에 붙어 있는 매칭코드 전부 — 지금 고른 거래처 것을 앞에, 거래처를 안 가린 것(신규코드)을 뒤에 */
function saExtListFor(prodCd){
  if(!prodCd || !_extItems.length) return [];
  var ven=document.getElementById('saVenNm').dataset.cd||'';
  var l=_extItems.filter(function(o){ return String(o.prodCd||'')===String(prodCd); });
  l.sort(function(a,b){
    var av=(ven&&a.vendorCd===ven)?0:(a.vendorCd?2:1), bv=(ven&&b.vendorCd===ven)?0:(b.vendorCd?2:1);
    return av-bv;
  });
  return l;
}
function saExtRender(q){
  var wrap=document.getElementById('saExtWrap'), body=document.getElementById('saExtBody');
  if(!wrap||!body) return;
  if(!_extItems.length){ wrap.style.display='none'; body.innerHTML=''; return; }
  var ven=document.getElementById('saVenNm').dataset.cd||'';
  /* 검색어가 없어도 '지금 고른 거래처의 매칭코드'는 먼저 펼쳐 둔다(2026-08-01) —
     수동 판매는 주문서의 거래처 코드로 찾는 일이 잦아, 매번 쳐야 하면 이 목록이 없는 것과 같다. */
  var l;
  if(q){
    l=_extItems.filter(function(o){
      return [o.extItemCd,o.extItemNm,o.extSpec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
    });
  }else{
    if(!ven){ wrap.style.display='none'; body.innerHTML=''; return; }   // 거래처도 검색어도 없으면 접어 둔다
    l=_extItems.filter(function(o){ return o.vendorCd===ven; });
  }
  if(ven) l.sort(function(a,b){ return ((b.vendorCd===ven)?1:0)-((a.vendorCd===ven)?1:0); });
  l=l.slice(0,30);
  if(!l.length){ wrap.style.display='none'; body.innerHTML=''; return; }
  body.innerHTML=l.map(function(o){
    var linked=!!o.prodCd;
    return '<tr class="pick" onclick="saExtPick('+o.extSeq+')">'
      + '<td>'+esc(o.extItemCd)+'</td>'
      + '<td class="txt" style="text-align:left">'+esc(o.extItemNm||'')
      +   (o.vendorNm?(' <span style="color:#9aa7b3;font-size:11.5px">'+esc(o.vendorNm)+'</span>'):'')+'</td>'
      + '<td>'+esc(o.extSpec||'')+'</td>'
      + '<td>'+(linked ? ('<b style="color:#137a6c">'+esc(o.prodCd)+'</b>')
                       : '<span style="color:#c0392b;font-weight:700">미연결</span>')+'</td></tr>';
  }).join('');
  wrap.style.display='';
}
function saExtPick(seq){
  var o=null; for(var i=0;i<_extItems.length;i++){ if(String(_extItems[i].extSeq)===String(seq)){ o=_extItems[i]; break; } }
  if(!o) return;
  if(!o.prodCd){
    swAlert('<b>'+esc(o.extItemCd)+'</b> 은 아직 우리 상품과 <b>연결되지 않았습니다</b>.<br>'
      + '기준정보 ▸ <b>상품코드등록</b> 화면에서 상품을 고른 뒤 하단 <b>거래처 매칭코드</b> 에 등록해 주세요.<br>'
      + '<span style="color:#5a6b7a;font-size:12.5px">연결 전에는 아래 목록에서 상품을 직접 고르셔도 됩니다.</span>');
    return;
  }
  /* 📥 엑셀 업로드 창에서 열었으면 그 줄에 매칭으로 넣고 끝 (2026-11-06) */
  if (_xu.prodTarget != null) { var xr2=xuRowById(_xu.prodTarget); _xu.prodTarget=null; saProdClose();
    var xp=_prods.filter(function(x){ return String(x.prodCd)===String(o.prodCd); })[0]; if(xr2 && xp) xuSetProd(xr2, xp, o); return; }
  /* 💬 카톡 주문 창에서 열었으면 그 줄에 매칭으로 넣고 끝 (2026-09-04) */
  if (_kt.prodTarget != null) { var kr=ktRowById(_kt.prodTarget); _kt.prodTarget=null; saProdClose();
    if(kr){ ktSetProd(kr, o.prodCd, '매칭'); kr.extCd=o.extItemCd; kr.extNm=o.extItemNm||''; ktRender(); } return; }
  saProdPick(o.prodCd);
  /* 매칭으로 고른 것 — 코드·품명을 그 표기로 바꿔 두고, 어느 매칭으로 넣었는지 행에 남긴다.
     (saProdPick 이 extCd 를 지우므로 반드시 그 뒤에) */
  var r=_rows[_prodTargetRow];
  if(r){ r.extCd=o.extItemCd; r.extNm=o.extItemNm||''; if(o.extItemNm) r.prodNm=o.extItemNm; saRender(); }
}
function saProdPick(cd){
  var p = _prods.filter(function(x){ return String(x.prodCd)===String(cd); })[0]; if(!p) return;
  /* 💬 카톡 주문 창의 상품 칸에서 열었으면 그 줄에 넣고 끝 — 명세 그리드(_rows)는 건드리지 않는다 (2026-09-04) */
  if (_kt.prodTarget != null) { var kr=ktRowById(_kt.prodTarget); _kt.prodTarget=null; saProdClose();
    if(kr){ ktSetProd(kr, p.prodCd, '선택'); kr.extCd=null; kr.extNm=null; ktRender(); } return; }
  /* 📥 엑셀 업로드 창의 상품 칸에서 열었으면 그 줄(같은 코드 전부)에 넣고 끝 (2026-11-06) */
  if (_xu.prodTarget != null) { var xr=xuRowById(_xu.prodTarget); _xu.prodTarget=null; saProdClose(); if(xr) xuSetProd(xr, p, null); return; }
  var o = _rows[_prodTargetRow]; if(!o) return;
  /* 품명 = 그 거래처가 요청한 이름(있으면). 없으면 우리 품명 그대로 */
  o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=saNmFor(p.prodCd, p.prodNm); o.spec=p.spec||'';
  /* ★매칭 품명을 여기서 자동으로 씌우지 않는다 (2026-08-01) — 매칭으로 넣으려면 팝업에서 🔖 줄을 고른다.
       자동으로 바꾸면 '원코드로 넣었는지 매칭으로 넣었는지' 를 화면에서 구별할 수 없다.
       원코드로 고르면 이 행의 매칭 표시(extCd)도 지운다. */
  o.extCd=null; o.extNm=null;
  o.packQty=n(p.packQty)||1; o.taxGb=p.taxGb||'과세';
  o.unitPrice=n(p.salePrice);   // 기본값 = 상품마스터 판매가 (매입 화면은 inPrice 를 쓴다)
  var _ctHit=saCtApply(o);       // ★계약단가가 있으면 그것이 먼저 (2026-10-27)
  /* 수량이 빈 줄이면 BOX수량 기본 1 (2026-08-06 요청 — 🔖 매칭코드·인라인 검색 담기 포함) — 합계 = 1 × 입수 (2026-09-10).
     이미 수량이 있는 줄(다른 상품으로 바꾸기)은 건드리지 않는다. */
  if (!n(o.boxQty) && !n(o.eaQty)) { o.boxQty = 1; o.eaQty = 0; }
  saProdClose();
  // 그 거래처의 최근 판매단가가 있으면 그 값으로 덮는다 · 이전 비고는 줄 비고가 비었을 때만 (2026-09-13)
  var ven = document.getElementById('saVenNm').dataset.cd||'';
  post('/mangr/salesLastPrice.do','prodCd='+encodeURIComponent(p.prodCd)+'&remark='+encodeURIComponent(ven))
    .then(function(r){return r.json();}).then(function(j){
      if(j&&j.data&&!o._ct) o.unitPrice=n(j.data);
      if(j&&j.remark&&!o.remark) o.remark=j.remark;
    })
    .catch(function(){}).then(function(){
      /* 계약정보 알림 (2026-12-24 사용자 「.XLSX 표시가 있어서 무엇인지 몰랐음 — 계약정보로 해서 보여주세요」) — 「계약정보」라고 밝히고 엑셀 파일명은 뺀다 */
      if(_ctHit && window._toast) _toast('계약정보 — '+saCtTip(o._ct, true),'ok');
      saCalcRow(o);
      if (_prodTargetRow === _rows.length-1) saEnsureTail();
      saRender();
    });
}

/* ── 일괄등록 (2026-08-06 — 매입등록(puBatch*)과 동일 구조, 판매 규칙으로 치환) ─────
     · 탭1 [상품코드]      : 상품마스터 코드순(이웃검색) — 담으면 BOX 1 → EA 1(판매 합계=EA 규칙).
     · 탭2 [최근 판매내역] : 원장(custLedger)에서 매출 있던 일자(최근 15일치) → selectCustDayDetail
       의 SALE·STRX 줄. 일자 머리줄 ✔=그 날 전체선택. 수량은 BOX=EA=|수량| 그대로(원장 불러오기와 동일).
     · 체크 순간의 판매일자(dt)로 담기고, [일괄저장]이 일자마다 전표 한 장씩 저장(팝업 유지). */
var _btTab = 1, _btDays = null;
var _btSel = [];
function btDtVal(){ return document.getElementById('btDt').value || today(); }
function btSelIdx1(cd){ var d=btDtVal(); for (var i=0;i<_btSel.length;i++){ var s=_btSel[i]; if (s.t===1 && !s.ext && String(s.cd)===String(cd) && s.dt===d) return i; } return -1; }
/* 🔖 매칭코드 줄로 체크한 항목 — 원코드 체크와 따로 센다 */
function btSelIdx1e(seq){ var d=btDtVal(); for (var i=0;i<_btSel.length;i++){ var s=_btSel[i]; if (s.t===1 && String(s.ext||'')===String(seq) && s.dt===d) return i; } return -1; }
function btSelIdx2(di,ii){ var d=btDtVal(); for (var i=0;i<_btSel.length;i++){ var s=_btSel[i]; if (s.t===2 && s.di===di && s.ii===ii && s.dt===d) return i; } return -1; }
function btOrderOf(k){ if (k<0) return 0; var d=_btSel[k].dt, c=0; for (var i=0;i<=k;i++){ if (_btSel[i].dt===d) c++; } return c; }

function saBatchOpen(){
  var cd = document.getElementById('saVenNm').dataset.cd || '';
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  _btTab = 1; _btSel = []; _btDays = null;
  document.getElementById('btVen').textContent = document.getElementById('saVenNm').value || cd;
  document.getElementById('btDt').value = document.getElementById('saDt').value || today();
  document.getElementById('btQ').value = '';
  document.getElementById('saBatchPop').classList.add('on');
  saBatchTab(1);
  saBatchSelRender();
  saBatchDtHint();
}
function saBatchClose(){ document.getElementById('saBatchPop').classList.remove('on'); }
/* 판매일자를 바꾸면 그 날 이 거래처 판매전표가 이미 있는지 옆에 알려 준다(저장은 막지 않는다) */
var _btDtSeq = 0;
function saBatchDtHint(){
  var el = document.getElementById('btDtHint');
  var venNm = document.getElementById('saVenNm').value || '';
  var dt = document.getElementById('btDt').value;
  if (!el) return;
  el.textContent = '';
  if (!venNm || !dt) return;
  var seq = ++_btDtSeq;
  post('/mangr/salesTrxList.do','fromDt='+encodeURIComponent(dt)+'&toDt='+encodeURIComponent(dt)+'&findData='+encodeURIComponent(venNm))
    .then(function(r){return r.json();}).then(function(j){
      if (seq !== _btDtSeq) return;
      var ex = ((j&&j.data)||[]).filter(function(o){ return String(o.custNm||'')===venNm; });
      el.textContent = ex.length ? ('⚠ 이 일자에 전표 '+ex.length+'건 있음') : '';
    }).catch(function(){});
}
function saBatchTab(t){
  _btTab = t;
  document.getElementById('btTab1').classList.toggle('teal', t===1);
  document.getElementById('btTab2').classList.toggle('teal', t===2);
  if (t===2 && _btDays === null) { saBatchLoad2(); return; }
  saBatchRender();
}
/* 탭2 자료 — 원장에서 매출이 있던 일자를 최근 것부터 15일치 골라, 날짜별 매출 줄을 병렬로 읽는다 */
function saBatchLoad2(){
  var cd = document.getElementById('saVenNm').dataset.cd || '';
  document.getElementById('btHead').innerHTML = '';
  document.getElementById('btBody').innerHTML = '<tr><td class="sa-msg">최근 판매내역을 불러오는 중…</td></tr>';
  post('/mangr/custLedger.do','custCd='+encodeURIComponent(cd)).then(function(r){return r.json();}).then(function(j){
    var dts = [];
    ((j&&j.data)||[]).forEach(function(o){ if (n(o.saleAmt)) dts.push(String(o.dt||'')); });
    dts = dts.filter(function(d,i){ return d && dts.indexOf(d)===i; }).sort().reverse().slice(0,15);
    if (!dts.length) { _btDays = []; saBatchRender(); return; }
    return Promise.all(dts.map(function(dt){
      return post('/mangr/selectCustDayDetail.do','custCd='+encodeURIComponent(cd)+'&trxDt='+encodeURIComponent(dt))
        .then(function(r){return r.json();})
        /* 직접판매(판매전표 STRX)만 (2026-08-06 확정) — 정산서(SALE) 매출은 일자별 목록에서 제외 */
        .then(function(j2){ return { dt:dt, items:((j2&&j2.data)||[]).filter(function(o){ return o.gb==='STRX'; }) }; })
        .catch(function(){ return { dt:dt, items:[] }; });
    })).then(function(gs){ _btDays = gs.filter(function(g){ return g.items.length; }); saBatchRender(); });
  }).catch(function(){
    _btDays = [];
    document.getElementById('btBody').innerHTML = '<tr><td class="sa-msg" style="color:#c0392b">최근 판매내역 조회 오류</td></tr>';
  });
}
function saBatchRender(){ if (_btTab===1) saBatchRender1(); else saBatchRender2(); }
function saBatchRender1(){
  var q = (document.getElementById('btQ').value||'').toLowerCase();
  document.getElementById('btHead').innerHTML =
    '<tr><th style="width:44px" title="체크한 순서대로 담깁니다">✔</th><th style="width:110px">상품코드</th><th>상품명</th>'
    + '<th style="width:110px">규격</th><th style="width:60px">입수</th><th style="width:90px">판매가</th></tr>';
  /* 검색은 매입과 같은 장부식(걸린 코드 + 다음 코드 이웃) + 거래처 매칭코드로도 찾는다.
     🔖 매칭코드 줄도 체크 가능 — 담긴 줄에는 '주코드'가 보이고 매칭코드는 그 밑에 작게 붙는다(2026-08-06). */
  var byExt = {};
  if(q) _extItems.forEach(function(e){
    if(!e.prodCd) return;
    if([e.extItemCd,e.extItemNm,e.extSpec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; }))
      byExt[String(e.prodCd)]=1;
  });
  var byCode = function(a,b){ return String(a.prodCd||'').localeCompare(String(b.prodCd||'')); };
  var l, hit = {};
  if(!q){ l = _prods.slice().sort(byCode).slice(0,300); }
  else{
    var byCd=[], byNm=[];
    _prods.forEach(function(o){
      if(String(o.prodCd||'').toLowerCase().indexOf(q)>=0 || byExt[String(o.prodCd)]) byCd.push(o);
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
    var h = '<tr class="pick" onclick="saBatchTgl1(\''+esc(o.prodCd)+'\')">'
      + '<td>'+(k>=0 ? '<b style="color:#137a6c">'+btOrderOf(k)+'</b>' : '<input type="checkbox" style="pointer-events:none">')+'</td>'
      + '<td>'+cd+'</td><td class="txt" style="text-align:left;max-width:210px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="'+esc(o.prodNm)+'">'+esc(o.prodNm)+'</td>'
      + '<td>'+esc(o.spec)+'</td><td class="num">'+n(o.packQty)+'</td><td class="num">'+fmt(o.salePrice)+'</td></tr>';
    /* 🔖 매칭코드 줄 — 체크하면 담을 내용에 주코드 + 매칭코드(작게)로 표시된다 */
    h += saExtListFor(o.prodCd).map(function(e){
      var ek = btSelIdx1e(e.extSeq);
      return '<tr class="pick sa-exrow" onclick="saBatchTglE('+e.extSeq+',\''+esc(o.prodCd)+'\')"'
        + ' title="이 거래처 코드·품명으로 담깁니다'+(e.vendorNm?(' — '+esc(e.vendorNm)):'')+'">'
        + '<td>'+(ek>=0 ? '<b style="color:#137a6c">'+btOrderOf(ek)+'</b>' : '<input type="checkbox" style="pointer-events:none">')+'</td>'
        + '<td>🔖 '+esc(e.extItemCd)+'</td>'
        + '<td class="txt" style="text-align:left;max-width:210px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="'+esc(e.extItemNm||'')+'">'+esc(e.extItemNm||'')
        +   (e.vendorNm?(' <span style="color:#8a97a3">('+esc(e.vendorNm)+')</span>'):'')+'</td>'
        + '<td>'+esc(e.extSpec||'')+'</td><td class="num"></td>'
        + '<td class="num">'+(e.extPrice!=null?fmt(e.extPrice):'')+'</td></tr>';
    }).join('');
    return h;
  }).join('') : '<tr><td colspan="6" class="sa-msg">검색 결과가 없습니다.</td></tr>';
  saBatchInfo();
}
function saBatchRender2(){
  document.getElementById('btHead').innerHTML =
    '<tr><th style="width:44px">✔</th><th style="width:106px">상품코드</th><th>상품명</th>'
    + '<th style="width:66px">수량</th><th style="width:84px">단가</th><th style="width:96px">금액</th></tr>';
  if (_btDays === null) return;
  var q = (document.getElementById('btQ').value||'').toLowerCase();
  var h = '';
  _btDays.forEach(function(g, di){
    var idx = [];
    g.items.forEach(function(o, ii){
      if (!q || [o.itemCd,o.itemNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; })) idx.push(ii);
    });
    if (!idx.length) return;
    var all = idx.every(function(ii){ return btSelIdx2(di,ii) >= 0; });
    var sum = 0, dns = [];
    idx.forEach(function(ii){ sum += n(g.items[ii].amt);
      var dn = String(g.items[ii].docNo||''); if (dn && dns.indexOf(dn)<0) dns.push(dn); });
    h += '<tr style="background:#e8f6ec; cursor:pointer" onclick="saBatchDayAll('+di+','+(all?'false':'true')+')" title="클릭 → 이 날 전체선택/해제">'
      + '<td><input type="checkbox" style="pointer-events:none"'+(all?' checked':'')+'></td>'
      + '<td colspan="2" class="txt" style="text-align:left"><b>'+esc(fmtDt(g.dt))+'</b> — '+idx.length+'건'
      +   (dns.length ? ' <span style="color:#137a6c;font-weight:700">전표 '+esc(dns.join(', '))+'</span>' : '')
      +   ' <span style="color:#5a6b7a">(일자별 전체선택)</span></td>'
      + '<td></td><td></td><td class="num"><b>'+fmt(sum)+'</b></td></tr>';
    idx.forEach(function(ii){
      var o = g.items[ii], on = btSelIdx2(di,ii) >= 0;
      /* '매칭코드로 판매했는지'는 저장된 EXT_CD 로 판별 (2026-08-06 신설 — selectCustDayDetail 이 extCd 를 준다).
         원코드 판매·옛 전표(EXT_CD 없음)에는 안 붙는다. 표기는 본 명세 그리드와 동일: 주코드 위, 🔖 매칭코드 아래 */
      h += '<tr class="pick" onclick="saBatchTgl2('+di+','+ii+')">'
        + '<td><input type="checkbox" style="pointer-events:none"'+(on?' checked':'')+'></td>'
        + '<td>'+esc(o.itemCd)
        +   (o.extCd ? '<div style="font-size:11px;color:#274b8f;margin-top:1px;white-space:nowrap" title="매칭코드로 판매한 건입니다">🔖 '+esc(o.extCd)+'</div>' : '')
        + '</td>'
        + '<td class="txt" style="text-align:left;max-width:210px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="'+esc(o.itemNm)+'">'+esc(o.itemNm)+'</td>'
        + '<td class="num">'+fmt(o.qty)+'</td><td class="num">'+fmtP(o.price)+'</td><td class="num">'+fmt(o.amt)+'</td></tr>';
    });
  });
  document.getElementById('btBody').innerHTML = h || '<tr><td colspan="6" class="sa-msg">'
    + (q ? '검색 결과가 없습니다.' : '이 거래처의 최근 판매내역이 없습니다.') + '</td></tr>';
  saBatchInfo();
}
function saBatchTgl1(cd){
  var k = btSelIdx1(cd);
  if (k>=0) _btSel.splice(k,1); else _btSel.push({ t:1, cd:String(cd), dt:btDtVal() });
  saBatchRender1(); saBatchSelRender();
}
/* 🔖 매칭코드 줄 체크 — 주코드로 담기되 매칭 표기(extCd·품명)를 행에 남긴다 */
function saBatchTglE(seq, cd){
  var k = btSelIdx1e(seq);
  if (k>=0) _btSel.splice(k,1); else _btSel.push({ t:1, cd:String(cd), ext:String(seq), dt:btDtVal() });
  saBatchRender1(); saBatchSelRender();
}
function saBatchTgl2(di, ii){
  var k = btSelIdx2(di, ii);
  if (k>=0) _btSel.splice(k,1); else _btSel.push({ t:2, di:di, ii:ii, dt:btDtVal() });
  saBatchRender2(); saBatchSelRender();
}
function saBatchDayAll(di, on){
  var q = (document.getElementById('btQ').value||'').toLowerCase();
  var g = _btDays[di]; if(!g) return;
  g.items.forEach(function(o, ii){
    if (q && ![o.itemCd,o.itemNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; })) return;
    var k = btSelIdx2(di, ii);
    if (on) { if (k<0) _btSel.push({ t:2, di:di, ii:ii, dt:btDtVal() }); }
    else if (k>=0) _btSel.splice(k,1);
  });
  saBatchRender2(); saBatchSelRender();
}
function saBatchInfo(){
  document.getElementById('btCnt').textContent = _btSel.length ? ('담을 내용 '+_btSel.length+'건') : '';
}
/* 체크 하나 → 명세 행 하나 (미리보기·저장 공용) */
function saBatchRowFor(s){
  if (s.t===1){
    var p = _prods.filter(function(x){ return String(x.prodCd)===String(s.cd); })[0]; if(!p) return null;
    var o = emptyRow();
    o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=saNmFor(p.prodCd, p.prodNm); o.spec=p.spec||'';
    o.extCd=null; o.extNm=null;
    /* 🔖 매칭코드로 체크한 줄 — 주코드는 그대로, 매칭 코드·품명을 행에 남긴다(saExtPick 과 같은 규칙) */
    if (s.ext){
      var e = _extItems.filter(function(x){ return String(x.extSeq)===String(s.ext); })[0];
      if (e){ o.extCd=e.extItemCd; o.extNm=e.extItemNm||''; if(e.extItemNm) o.prodNm=e.extItemNm; }
    }
    o.packQty=n(p.packQty)||1; o.taxGb=p.taxGb||'과세';
    o.unitPrice=n(p.salePrice); saCtApply(o);    // 계약단가가 있으면 그것 (2026-10-27)
    o.boxQty=1; o.eaQty=0;                            /* BOX 1 — 합계 = 1 × 입수 (2026-09-10, 매입과 같은 규칙) */
    saCalcRow(o);
    return btSelOverride(s, o);
  }
  var g = (_btDays||[])[s.di], it = g && g.items[s.ii]; if(!it) return null;
  var p2 = _prods.filter(function(x){ return String(x.prodCd)===String(it.itemCd); })[0] || {};
  var r = emptyRow();
  r.prodSeq = p2.prodSeq; r.prodCd = it.itemCd; r.prodNm = it.itemNm || p2.prodNm || '';
  r.spec = p2.spec || ''; r.packQty = n(p2.packQty)||1; r.taxGb = p2.taxGb || '과세';
  r.unitPrice = n(it.price);
  /* 매칭판매였던 줄은 저장된 EXT_CD 를 그대로 잇는다 — 미리보기·재저장에 🔖 유지 (2026-08-06) */
  if (it.extCd){ r.extCd = it.extCd; r.extNm = it.itemNm || ''; }
  /* 저장된 합계수량을 입수로 BOX·EA 로 나눠 되돌린다 (2026-09-10 — 합계 = BOX × 입수 + EA, 매입 일괄등록과 같은 식).
     나눈 뒤 다시 계산해도 합계가 저장값과 같다(BOX×입수 + 나머지). */
  var qv = n(it.qty), aq = Math.abs(qv), pk = n(r.packQty)||1;
  if (pk > 1) { r.boxQty = Math.floor(aq/pk); r.eaQty = aq - r.boxQty*pk; } else { r.boxQty = 0; r.eaQty = aq; }
  if (qv < 0) r.trxGb = '반품';
  saCalcRow(r);
  return btSelOverride(s, r);
}
/* 미리보기에서 고친 값(BOX·EA·단가)은 체크 항목(s)에 남겨 두었다가 매번 덮어씌운다.
   BOX 와 EA 는 따로 논다 — 합계 = BOX × 입수 + EA (2026-09-10, saSet 과 동일. 종전엔 BOX 를 고치면 EA 가 따라왔다). */
function btSelOverride(s, o){
  if (s.boxQty != null) o.boxQty = n(s.boxQty);
  if (s.eaQty  != null) o.eaQty = n(s.eaQty);
  if (s.unitPrice != null) o.unitPrice = n(s.unitPrice);
  if (s.boxQty != null || s.eaQty != null || s.unitPrice != null) saCalcRow(o);
  return o;
}
function saBatchSelSet(i, k, v){
  var s = _btSel[i]; if(!s) return;
  s[k] = n(v);
  saBatchSelRender();
}
/* 좌측 '담을 내용' — 등록일자(dt)별 머리줄 + 일자마다 순번 1부터. BOX·EA·단가는 입력칸 */
function saBatchSelRender(){
  var tb = document.getElementById('btSelBody');
  if (!_btSel.length){
    tb.innerHTML = '<tr><td colspan="11" class="sa-msg">오른쪽 목록에서 체크하면 여기에 담깁니다. 일자를 바꿔 체크하면 일자별 전표로 나뉩니다.</td></tr>';
    saBatchInfo(); return;
  }
  var perDt = {};
  _btSel.forEach(function(s){ perDt[s.dt] = (perDt[s.dt]||0) + 1; });
  var inp = 'style="width:100%;border:0;background:transparent;font-size:13px;text-align:right;padding:2px"';
  var h = '', tot = 0, cnt = 0, num = 0, lastDt = null;
  _btSel.forEach(function(s, i){
    var o = saBatchRowFor(s); if(!o) return;
    if (s.dt !== lastDt){
      lastDt = s.dt; num = 0;
      h += '<tr style="background:#e8f6ec"><td colspan="10" class="txt" style="text-align:left"><b>📅 '+esc(s.dt)+'</b> 전표 — '+perDt[s.dt]+'건 <span style="color:#5a6b7a">— 이 일자로 저장됩니다</span></td>'
        + '<td><span style="color:#c0392b;cursor:pointer;font-weight:700;white-space:nowrap" title="'+esc(s.dt)+' 전표로 담은 줄 모두 빼기" onclick="saBatchDelDtOf(\''+esc(s.dt)+'\')">✖</span></td></tr>';
    }
    num++; cnt++; tot += n(o.totAmt) * (isRtn(o.trxGb) ? -1 : 1);
    /* 매칭코드로 담은 줄 — 주코드를 보여주고 매칭코드는 그 밑에 작게(명세 그리드와 같은 표기, 2026-08-06 요청) */
    h += '<tr'+(isRtn(o.trxGb) ? ' style="color:#c0392b"' : '')+'><td>'+num+'</td>'
      /* ▲▼ 순서 조정 — 코드 앞 (2026-08-06 요청). 같은 일자(전표) 안에서만 움직인다 */
      + '<td style="white-space:nowrap">'
      +   '<span style="cursor:pointer;color:#37475a" title="한 줄 위로" onclick="saBatchSelMove('+i+',-1)">▲</span>'
      +   '<span style="cursor:pointer;color:#37475a" title="한 줄 아래로" onclick="saBatchSelMove('+i+',1)">▼</span></td>'
      /* 상품코드 표기는 본 명세 그리드와 동일 (2026-08-06 확정) — 주코드 위, 매칭코드는 아래 작게 🔖 */
      + '<td>'+esc(o.prodCd)
      +   (o.extCd ? '<div style="font-size:11px;color:#274b8f;margin-top:1px;white-space:nowrap" title="거래처가 부르는 품목코드 (매칭코드)로 넣었습니다">🔖 '+esc(o.extCd)+'</div>' : '')
      + '</td><td class="txt" style="text-align:left">'+esc(o.prodNm)+'</td>'
      + '<td class="txt">'+ (o.packQty?('['+fmt(o.packQty)+']'):'') + esc(o.spec||'') +'</td>'
      + '<td><input inputmode="numeric" '+inp+' value="'+n(o.boxQty)+'" onchange="saBatchSelSet('+i+',\'boxQty\',this.value)"></td>'
      + '<td><input inputmode="numeric" '+inp+' value="'+n(o.eaQty)+'" onchange="saBatchSelSet('+i+',\'eaQty\',this.value)"></td>'
      + '<td class="num">'+fmt(o.qty)+'</td>'
      + '<td><input inputmode="decimal" '+inp+' value="'+fmtP(o.unitPrice)+'" onchange="saBatchSelSet('+i+',\'unitPrice\',this.value)"></td>'
      + '<td class="num">'+fmt(o.totAmt)+'</td>'
      + '<td><span style="color:#c0392b;cursor:pointer;font-weight:700" title="빼기" onclick="saBatchSelDel('+i+')">✖</span></td></tr>';
  });
  h += '<tr style="background:#137a6c;color:#fff;font-weight:800"><td colspan="9">■ 합계 '+cnt+'건 · 전표 '+Object.keys(perDt).length+'장</td><td class="num">'+fmt(tot)+'</td><td></td></tr>';
  tb.innerHTML = h;
  saBatchInfo();
}
function saBatchSelDel(i){
  _btSel.splice(i,1);
  saBatchRender(); saBatchSelRender();
}
/* ▲▼ 순서 조정 — 같은 일자(전표) 안에서만 옮긴다 */
function saBatchSelMove(i, d){
  var j = i + d;
  if (j < 0 || j >= _btSel.length) return;
  if (_btSel[i].dt !== _btSel[j].dt) return;
  var t = _btSel[i]; _btSel[i] = _btSel[j]; _btSel[j] = t;
  saBatchRender(); saBatchSelRender();
}
function saBatchDelDtOf(d){
  _btSel = _btSel.filter(function(s){ return s.dt!==d; });
  saBatchRender(); saBatchSelRender();
}
function saBatchDelAll(){
  if (!_btSel.length) { swAlert('담은 내용이 없습니다.'); return; }
  swConfirm('담을 내용 '+_btSel.length+'건을 모두 비울까요?', null, '전체 초기화').then(function(ok){
    if(!ok) return;
    _btSel = [];
    saBatchRender(); saBatchSelRender();
  });
}
/* [일괄저장] — 등록일자별로 전표 한 장씩 바로 저장. 팝업 유지, 명세 그리드는 건드리지 않는다 */
function saBatchApply(){
  var venCd = document.getElementById('saVenNm').dataset.cd || '';
  if (!venCd) { swErr('거래처를 먼저 선택하세요.'); return; }
  var venNm = document.getElementById('saVenNm').value || '';
  var entries = _btSel.map(function(s){ var r = saBatchRowFor(s); return r ? { s:s, row:r } : null; }).filter(Boolean);
  if (!entries.length) { swErr('담을 상품을 체크하세요.'); return; }
  var dts = [], byDt = {};
  entries.forEach(function(e){
    if (dts.indexOf(e.s.dt) < 0) dts.push(e.s.dt);
    (byDt[e.s.dt] = byDt[e.s.dt] || []).push(e);
  });
  /* [같은 일자 전표에 합치기]는 2026-08-06 사용자 요청으로 제거 — 항상 별도 전표로 추가한다.
     (같은 일괄저장 안의 같은 일자 체크분은 어차피 한 전표로 묶인다) */
  Promise.all(dts.map(function(d){
    return post('/mangr/salesTrxList.do','fromDt='+encodeURIComponent(d)+'&toDt='+encodeURIComponent(d)+'&findData='+encodeURIComponent(venNm))
      .then(function(r){return r.json();})
      .then(function(j){
        var ex = ((j&&j.data)||[]).filter(function(o){ return String(o.custNm||'')===venNm; });
        if (!ex.length) return '';
        var sum = 0; ex.forEach(function(o){ sum += n(o.totAmt); });
        return '<br><span style="font-size:13px;color:#c0392b">⚠ '+d+' 에 이미 전표 '+ex.length+'건 ('+fmt(sum)+'원) — 별도 전표로 추가됩니다.</span>';
      }).catch(function(){ return ''; });
  })).then(function(exArr){
    var brk = dts.map(function(d){ return d+' '+byDt[d].length+'건'; }).join(' · ');
    var msg = '총 '+entries.length+'건을 <b>일자별 전표 '+dts.length+'장</b>으로 바로 저장할까요?'
      + '<br><span style="font-size:13px;color:#3d4d5c">'+esc(brk)+'</span>' + exArr.join('');
    return swConfirm(msg, null, '일괄저장');
  }).then(function(ok){
    if(!ok) return;
    var jobs = [];
    entries.forEach(function(e){
      if (e.s.t !== 1) return;
      var keepP = (e.s.unitPrice != null);   /* 단가를 직접 고친 줄은 그 값 그대로 — 비고는 받는다(2026-09-13) */
      jobs.push(post('/mangr/salesLastPrice.do','prodCd='+encodeURIComponent(e.row.prodCd)+'&remark='+encodeURIComponent(venCd))
        .then(function(r){return r.json();}).then(function(j){
          if(j&&j.data&&!keepP&&!e.row._ct){ e.row.unitPrice=n(j.data); saCalcRow(e.row); }   /* 계약단가 줄은 최근 단가로 안 덮는다 */
          if(j&&j.remark&&!e.row.remark) e.row.remark=j.remark;
        })
        .catch(function(){}));
    });
    var made = [];                       /* 저장된 전표 [일자 · 번호] — 완료 알림에 보여 준다 */
    function saveOne(k){
      if (k >= dts.length) return Promise.resolve();
      var d = dts[k], grp = byDt[d].map(function(e){ return e.row; });
      return post('/mangr/salesTrxNextNo.do','saleDt='+encodeURIComponent(d))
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
            saleSeq:null, saleDt:d, dlvDt:d, saleNo:no,
            custCd:venCd, custNm:venNm,
            mgrCd: document.getElementById('saMgrNm').dataset.cd||'', mgrNm: document.getElementById('saMgrNm').value||'',
            whCd: saWhCd(), whNm: saWhNmTxt(), dlvTo: saDpVal()||'',
            totBoxQty:t.box, totEaQty:t.ea, totQty:t.qty,
            supplyAmt:t.sup, vatAmt:t.vat, totAmt:t.tot, dcAmt:0,
            payGb: document.getElementById('saPayGb').value||'외상', payAmt:0,
            taxGb:'과세', remark:'', items: grp
          };
          return post('/mangr/salesTrxSave.do', dto, true)
            .then(function(r){ return r.text().then(function(t2){ if(!r.ok) throw new Error(d+' — '+t2); made.push(d+' · 전표 '+no+' ('+grp.length+'건)'); }); });
        })
        .then(function(){ return saveOne(k+1); });
    }
    /* 일괄 저장도 마감 확정된 달이 섞였으면 한 번 묻는다(2026-09-16) — 취소하면 아무것도 저장하지 않는다 */
    Promise.all(jobs).then(function(){ return saClosedAsk(dts, '저장'); }).then(function(ok0){ if(!ok0) throw new Error('__CANCEL__'); return saveOne(0); }).then(function(){
      swOk('일자별 전표 '+dts.length+'장, 총 '+entries.length+'건을 저장했습니다.'
        + '<br><span style="font-size:12.5px;color:#3d4d5c">'+made.join('<br>')+'</span>');
      _btSel = []; _btDays = null;
      if (_btTab === 2) saBatchLoad2(); else saBatchRender();
      saBatchSelRender(); saBatchDtHint();
      saLoad(); saVenBal(venCd);            /* 하단 목록·현잔고·원장 갱신 — 명세 그리드는 건드리지 않는다 */
    }).catch(function(e){
      if(String(e && e.message)==='__CANCEL__') return;      // 마감 확인창에서 취소 — 저장된 것 없음
      swErr('저장 중 오류가 났습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)
        + '<br>이미 저장된 일자 전표는 하단 목록에서 확인하세요.</span>');
      saLoad();
    });
  });
}

/* 거래처 상품 판매 단가 이력 — 품명을 클릭하면 뜬다.
     상단(거래처·상품·바코드·단가)은 이미 받아둔 상품마스터에서 채우고,
     아래 이력만 서버에서 읽는다(그 거래처 × 그 상품, 최대 3년). */
var _hist = [];
function saHistOpen(i){
  var o=_rows[i]; if(!o||!o.prodCd) return;
  var ven = document.getElementById('saVenNm').dataset.cd||'';
  var p = _prods.filter(function(x){ return String(x.prodCd)===String(o.prodCd); })[0] || {};
  document.getElementById('hvVen').textContent   = document.getElementById('saVenNm').value || '(전체 거래처)';
  document.getElementById('hvNm').textContent    = o.prodNm || p.prodNm || '';
  document.getElementById('hvBc').textContent    = p.unitBarcode || '—';
  document.getElementById('hvBox').textContent   = p.boxBarcode || '—';
  document.getElementById('hvIn').textContent    = fmt(p.inPrice);
  document.getElementById('hvSale').textContent  = fmt(p.salePrice);
  document.getElementById('hvWhole').textContent = fmt(p.wholePrice);
  document.getElementById('hvEvtOnly').checked   = false;
  _hist = [];
  document.getElementById('saHistBody').innerHTML = '<tr><td colspan="10" class="sa-msg">불러오는 중…</td></tr>';
  document.getElementById('saHistPop').classList.add('on');
  post('/mangr/salesPriceHist.do','prodCd='+encodeURIComponent(o.prodCd)+'&remark='+encodeURIComponent(ven))
    .then(function(r){return r.json();}).then(function(j){ _hist=(j&&j.data)||[]; saHistRender(); })
    .catch(function(){ document.getElementById('saHistBody').innerHTML='<tr><td colspan="10" class="sa-msg">조회 오류</td></tr>'; });
}
function saHistRender(){
  var only = document.getElementById('hvEvtOnly').checked;
  var l = only ? _hist.filter(function(x){ return x.eventYn==='Y'; }) : _hist;
  document.getElementById('hvCnt').textContent = '[ 조회 건 수: '+l.length+'/'+_hist.length+' ]';
  document.getElementById('saHistBody').innerHTML = l.length ? l.map(function(x,k){
    return '<tr><td>'+(k+1)+'</td><td>'+esc(fmtDt(x.spec))+'</td><td class="txt" style="text-align:left">'+esc(x.prodNm)+'</td>'
         + '<td class="num">'+fmtP(x.unitPrice)+'</td><td class="num">'+n(x.boxQty)+'</td><td class="num">'+n(x.eaQty)+'</td>'
         + '<td class="num">'+n(x.qty)+'</td><td class="num">'+fmt(x.amt)+'</td>'
         + '<td>'+(x.eventYn==='Y'?'●':'')+'</td><td>'+(isRtn(x.trxGb)?'●':'')+'</td></tr>';
  }).join('') : '<tr><td colspan="10" class="sa-msg">'+(only?'행사 판매 이력이 없습니다.':'이 상품의 판매 이력이 아직 없습니다.')+'</td></tr>';
}
function saHistClose(){ document.getElementById('saHistPop').classList.remove('on'); }

/* ── 납품분 (2026-07-31) ────────────────────────────────
     [납품분] = 그 거래처에 이미 나간 품목을 중복 없이 모은 목록(판매전표 + 정산서).
     상품마스터 전체에서 찾지 않고 '이 거래처가 늘 받는 것' 중에서 고른다.

     ★ 핵심은 '순서' — 거래처가 불러 준 순서대로 체크하면 그 순서 그대로 명세에 담긴다.
       체크 순서를 _dvPick(상품코드 배열)에 쌓고, 체크 칸에 1,2,3… 을 찍어 눈으로 확인한다.
       (체크박스를 다시 누르면 그 자리만 빠지고 뒤 번호가 당겨진다)
     ★ [납품분제외] = 앞으로 이 목록에 안 나오게 한다. 거래처별이고, 판매 이력은 손대지 않는다.
       되돌리려면 [제외이력보기] → [해제]. 서버는 TBL_SALES_DLV_EXCL 한 줄을 ACTION_YN 으로 뒤집는다. */
var _dlv = [];          // 서버에서 받은 납품분(또는 제외이력) 목록
var _dvPick = [];       // 체크한 상품코드 — ★배열 순서 = 담길 순서
var _dvExclMode = false;// true 면 제외이력 보기

/* ── 견적서에서 가져오기 (2026-10-06 사용자 「견적서관리에서 등록·제출·채택 과정 및 판매등록 진행 상황 볼 수 있게」) ──
     채택(A)된 견적서를 골라 품목·단가를 담고, 저장할 때 「이 판매가 그 견적에서 나왔다」(QUOTE_SEQ·문서번호)를 남긴다.
     ★거래처는 수신처 이름이 거래처 이름과 «정확히 하나» 맞을 때만 저절로 고른다 — 비슷한 이름으로 짐작해 고르면 틀린 거래처로 나간다.
     ★상품코드가 없는(또는 상품마스터에 없는) 견적 줄은 담지 못한다 — 판매는 상품코드로 재고가 빠지기 때문. 무엇이 빠졌는지 알려 준다.
     ★이미 명세에 있는 상품은 건너뛴다(납품분 담기와 같은 규칙). */
var _qtList = [];
function saQtOpen(){ document.getElementById('saQtPop').classList.add('on'); document.getElementById('qtQ').value=''; saQtLoad();
  setTimeout(function(){ var q=document.getElementById('qtQ'); if(q) q.focus(); }, 30); }
function saQtClose(){ document.getElementById('saQtPop').classList.remove('on'); }
function saQtLoad(){
  var tb=document.getElementById('qtBody');
  tb.innerHTML='<tr><td colspan="8" style="padding:20px;color:#8a97a4">불러오는 중…</td></tr>';
  post('/mangr/quoteAdoptList.do','findData='+encodeURIComponent(document.getElementById('qtQ').value||''))
    .then(function(r){ return r.json(); })
    .then(function(j){ _qtList=(j&&j.data)||[]; saQtRender(); })
    .catch(function(e){ tb.innerHTML='<tr><td colspan="8" style="padding:20px;color:#c0392b">불러오지 못했습니다 — '+esc(e.message)+'</td></tr>'; });
}
function saQtD8(d){ d=String(d||''); return /^\d{8}$/.test(d) ? d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8) : d; }
function saQtRender(){
  var tb=document.getElementById('qtBody');
  if(!_qtList.length){ tb.innerHTML='<tr><td colspan="8" style="padding:20px;color:#8a97a4">채택된 견적서가 없습니다.<br><span style="font-size:12px">견적서 관리에서 상태를 「채택」으로 바꾸면 여기에 나타납니다.</span></td></tr>'; return; }
  tb.innerHTML=_qtList.map(function(q,i){
    var sold=n(q.saleCnt)>0;
    return '<tr style="cursor:pointer" onclick="saQtPick('+i+')" title="눌러서 이 견적의 품목·단가를 담습니다">'
      +'<td><b>'+esc(q.docNo)+'</b></td><td>'+esc(saQtD8(q.quoteDt))+'</td><td style="text-align:left">'+esc(q.recvNm)+'</td><td>'+esc(q.mgrNm)+'</td>'
      +'<td>'+esc(saQtD8(q.adoptDt))+'</td><td class="num">'+n(q.itemCnt)+'</td><td class="num">'+fmt(q.amt)+'</td>'
      +'<td>'+(sold?'<span style="color:#137a6c;font-weight:700" title="이 견적에서 이미 판매한 전표 '+n(q.saleCnt)+'건 · 마지막 '+esc(saQtD8(q.saleLastDt))+'">💰 '+n(q.saleCnt)+'건</span>':'<span style="color:#8a97a4">—</span>')+'</td></tr>';
  }).join('');
}
function saQtPick(i){
  var q=_qtList[i]; if(!q) return;
  post('/mangr/quoteDetail.do','quoteSeq='+encodeURIComponent(q.quoteSeq))
    .then(function(r){ return r.json(); })
    .then(function(j){
      var items=(j&&j.data)||[];
      /* 거래처 — 아직 안 골랐을 때만, 이름이 정확히 하나 맞으면 고른다 */
      var venNote='';
      var curVen=(document.getElementById('saVenNm').dataset.cd||'');
      if(!curVen){
        var nm=String(q.recvNm||'').replace(/\s+/g,'');
        var hit=_vendors.filter(function(v){ return String(v.vendorNm||'').replace(/\s+/g,'')===nm; });
        if(hit.length===1) saVenPick(hit[0].vendorCd);
        else venNote='<br><span style="font-size:12.5px;color:#b06a00">거래처를 골라 주세요 — 견적 수신처 「'+esc(q.recvNm)+'」와 이름이 '+(hit.length?'같은 거래처가 여럿':'같은 거래처가 없어')+' 저절로 고르지 않았습니다.</span>';
      }
      var rows=_rows.filter(function(o){ return o.prodCd; });
      var added=0, dup=[], miss=[];
      items.forEach(function(it){
        var cd=String(it.prodCd||'').trim();
        var p=cd ? _prods.filter(function(x){ return String(x.prodCd)===cd; })[0] : null;
        if(!p){ miss.push(it.prodNm||('줄 '+it.rowNo)); return; }
        if(rows.some(function(o){ return String(o.prodCd)===cd; })){ dup.push(cd); return; }
        var o=emptyRow();
        o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=saNmFor(p.prodCd, p.prodNm); o.spec=p.spec||'';
        o.packQty=n(p.packQty)||1; o.taxGb=p.taxGb||'과세';
        o.unitPrice=n(it.unitPrice);          // 견적 단가(채택된 값)
        o.boxQty=0; o.eaQty=n(it.qty);        // 견적 수량을 낱개로 — 납품할 만큼 고친다
        saCalcRow(o); rows.push(o); added++;
      });
      rows.push(emptyRow());
      _rows=rows; _pShown=_rows.length;
      _quoteLink={ quoteSeq:q.quoteSeq, docNo:q.docNo||'' }; saQtTag();
      saRender(); saQtClose();
      var msg='견적 <b>'+esc(q.docNo)+'</b> 에서 '+added+'개 품목을 담았습니다.'
        +(dup.length?'<br><span style="font-size:12.5px;color:#3d4d5c">이미 명세에 있는 '+dup.length+'건은 건너뛰었습니다.</span>':'')
        +(miss.length?'<br><span style="font-size:12.5px;color:#c0392b">상품코드가 없거나 상품마스터에 없어 못 담은 줄 '+miss.length+'건 — '+esc(miss.slice(0,5).join(', '))+(miss.length>5?' 외':'')+'</span>':'')
        +venNote
        +'<br><span style="font-size:12.5px;color:#3d4d5c">저장하면 이 판매가 그 견적에서 나왔다는 연결이 남습니다.</span>';
      swAlert(msg);
    })
    .catch(function(e){ swErr('견적서를 읽지 못했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
}
/* 상태줄 옆 표시 — 저장 전(새 전표)이면 ✕ 로 연결을 풀 수 있다. 저장된 전표의 연결은 다른 견적을 가져와야 바뀐다 */
function saQtTag(){
  var el=document.getElementById('saQtTag'); if(!el) return;
  if(!_quoteLink){ el.innerHTML=''; return; }
  el.innerHTML='<span style="display:inline-flex;align-items:center;gap:4px;background:#e8f4f1;border:1px solid #b9e6dd;color:#0e6657;border-radius:11px;padding:1px 9px;font-size:12px;font-weight:700"'
    +' title="이 판매는 견적서 '+esc(_quoteLink.docNo)+' 에서 나왔습니다(정보 현황 ▸ 진행 현황의 견적 「판매등록」에 셉니다)">📄 견적 '+esc(_quoteLink.docNo||'')
    +(_cur?'':' <span style="cursor:pointer;color:#8a97a4;font-weight:400" title="이 견적과의 연결을 풉니다(품목은 그대로)" onclick="_quoteLink=null;saQtTag()">✕</span>')+'</span>';
}

function saDlvOpen(){
  var cd = document.getElementById('saVenNm').dataset.cd || '';
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  _dvPick = []; _dvExclMode = false;
  document.getElementById('dvQ').value = '';
  document.getElementById('dvAll').checked = false;
  document.getElementById('saDlvPop').classList.add('on');
  saDlvLoad();
}
function saDlvClose(){ document.getElementById('saDlvPop').classList.remove('on'); }
function saDlvToggleExcl(){ _dvExclMode = !_dvExclMode; _dvPick = []; saDlvLoad(); }
function saDlvLoad(){
  var cd = document.getElementById('saVenNm').dataset.cd || '';
  if (!cd) return;
  var yrs = document.getElementById('dvPeriod').value;
  var from = '';
  if (yrs) { var d = new Date(); d.setFullYear(d.getFullYear() - Number(yrs)); from = d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
  var url = _dvExclMode ? '/mangr/salesDlvExclList.do' : '/mangr/salesDlvList.do';
  var body = 'custCd='+encodeURIComponent(cd)
           + '&fromDt='+encodeURIComponent(_dvExclMode ? '' : from)
           + '&srcFilter='+encodeURIComponent(_dvExclMode ? '' : document.getElementById('dvSrc').value);
  document.getElementById('dvBody').innerHTML = '<tr><td colspan="9" class="sa-msg">불러오는 중…</td></tr>';
  document.getElementById('dvExclBtn').textContent = _dvExclMode ? '↩ 납품분으로' : '📋 제외이력보기';
  document.getElementById('dvExclSave').textContent = _dvExclMode ? '↩ 제외해제' : '🚫 납품분제외';
  document.getElementById('dvOk').style.display = _dvExclMode ? 'none' : '';
  document.getElementById('dvPeriod').disabled = _dvExclMode;
  document.getElementById('dvSrc').disabled = _dvExclMode;
  post(url, body).then(function(r){return r.json();}).then(function(j){
    _dlv = (j&&j.data)||[]; saDlvRender();
  }).catch(function(e){
    document.getElementById('dvBody').innerHTML =
      '<tr><td colspan="9" class="sa-msg" style="color:#c0392b">조회 오류 — 납품분제외 표(TBL_SALES_DLV_EXCL)가 없으면 sql/sales_dlv_excl_ddl.sql 을 먼저 실행하세요.</td></tr>';
  });
}
function saDlvFiltered(){
  var q = (document.getElementById('dvQ').value||'').toLowerCase();
  return _dlv.filter(function(o){
    if(!q) return true;
    return [o.prodCd,o.prodNm,o.spec,o.makerNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
  });
}
function saDlvRender(){
  var l = saDlvFiltered();
  document.getElementById('dvCnt').textContent = l.length + '건'
    + (l.length !== _dlv.length ? ' (전체 '+_dlv.length+'건 중)' : '');
  document.getElementById('dvBody').innerHTML = l.length ? l.map(function(o){
    var cd = String(o.prodCd||'');
    var k  = _dvPick.indexOf(cd);
    var st = n(o.curQty);
    return '<tr class="pick" onclick="saDlvPick(\''+esc(cd)+'\')">'
      + '<td>' + (k>=0
          ? '<b style="color:#137a6c">'+(k+1)+'</b>'
          : '<input type="checkbox" onclick="event.stopPropagation();saDlvPick(\''+esc(cd)+'\')">') + '</td>'
      + '<td>'+esc(cd)+'</td>'
      + '<td class="txt" style="text-align:left">'+esc(o.prodNm)+'</td>'
      + '<td>'+esc(o.spec)+'</td><td>'+esc(o.makerNm)+'</td>'
      + '<td class="num">'+fmtP(o.unitPrice)+'</td>'
      + '<td class="num"'+(st<0?' style="color:#c0392b;font-weight:700"':'')+'>'+fmt(st)+'</td>'
      + '<td>'+esc(_dvExclMode ? String(o.regDttm||'').slice(0,10) : fmtDt(o.lastDt))+'</td>'
      + '<td>'+esc(_dvExclMode ? '제외' : (o.srcGb||''))+'</td></tr>';
  }).join('') : '<tr><td colspan="9" class="sa-msg">'
      + (_dvExclMode ? '제외해 둔 품목이 없습니다.' : '이 거래처에 나간 품목이 아직 없습니다.') + '</td></tr>';
  saDlvInfo();
}
function saDlvPick(cd){
  var k = _dvPick.indexOf(cd);
  if (k >= 0) _dvPick.splice(k,1); else _dvPick.push(cd);   // 뺀 자리는 뒤 번호가 당겨진다
  saDlvRender();
}
function saDlvAll(on){
  _dvPick = on ? saDlvFiltered().map(function(o){ return String(o.prodCd||''); }) : [];
  saDlvRender();
}
function saDlvInfo(){
  var el = document.getElementById('dvPickInfo');
  el.textContent = _dvPick.length ? ('선택 '+_dvPick.length+'건 — '+_dvPick.join(' → ')) : '';
}
/* [확인] — 체크한 순서대로 명세에 담는다.
     이미 입력된 줄 뒤에 붙이고, 화면에 있던 빈 줄은 걷어낸 뒤 맨 끝에 하나만 다시 둔다. */
function saDlvApply(){
  if (!_dvPick.length) { swErr('담을 품목을 체크하세요.'); return; }
  var rows = _rows.filter(function(o){ return o.prodCd; });
  var added = 0, dup = [];
  _dvPick.forEach(function(cd){
    var s = _dlv.filter(function(x){ return String(x.prodCd)===String(cd); })[0]; if(!s) return;
    if (rows.some(function(o){ return String(o.prodCd)===String(cd); })) { dup.push(cd); return; }
    var o = emptyRow();
    o.prodSeq  = s.prodSeq;  o.prodCd = s.prodCd; o.prodNm = saNmFor(s.prodCd, s.prodNm); o.spec = s.spec||'';
    o.packQty  = n(s.packQty)||1;
    o.taxGb    = s.taxGb || '과세';
    o.unitPrice= n(s.unitPrice);      // 그 거래처의 최근 거래단가
    saCtApply(o);                     // ★계약단가가 있으면 그것이 먼저 (2026-10-27)
    saCalcRow(o);
    rows.push(o); added++;
  });
  rows.push(emptyRow());
  _rows = rows; _pShown = _rows.length;
  saRender();
  saDlvClose();
  if (dup.length) swAlert(added+'건을 담았습니다.<br><span style="font-size:12.5px;color:#3d4d5c">이미 명세에 있는 '+dup.length+'건은 건너뛰었습니다 — '+esc(dup.join(', '))+'</span>');
}
/* [납품분제외] / [제외해제] — 체크한 품목을 거래처별로 넣거나 뺀다 */
function saDlvExclSave(){
  var cd = document.getElementById('saVenNm').dataset.cd || '';
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  if (!_dvPick.length) { swErr('품목을 체크하세요.'); return; }
  var on = !_dvExclMode;   // 납품분 목록에서 누르면 제외, 제외이력에서 누르면 해제
  var msg = on
    ? '체크한 '+_dvPick.length+'건을 <b>납품분에서 제외</b>할까요?<br><span style="font-size:13px;color:#3d4d5c">'
      + document.getElementById('saVenNm').value + ' 거래처의 납품분 목록에만 안 나옵니다. 지난 판매 자료는 그대로입니다.</span>'
    : '체크한 '+_dvPick.length+'건의 <b>제외를 해제</b>할까요?<br><span style="font-size:13px;color:#3d4d5c">다시 납품분 목록에 나옵니다.</span>';
  swConfirm(msg, null, on?'제외':'해제').then(function(ok){
    if(!ok) return;
    var one = (_dvPick.length===1) ? (_dlv.filter(function(x){ return String(x.prodCd)===String(_dvPick[0]); })[0]||{}) : {};
    var body = 'custCd='+encodeURIComponent(cd)
             + '&actionYn='+(on?'Y':'N')
             + '&prodNm='+encodeURIComponent(one.prodNm||'')
             + '&prodCds='+encodeURIComponent(_dvPick.join(','));
    post('/mangr/salesDlvExclSave.do', body).then(function(r){
      return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; });
    }).then(function(){
      _dvPick = [];
      document.getElementById('dvAll').checked = false;
      saDlvLoad();
      swOk(on ? '납품분에서 제외했습니다.' : '제외를 해제했습니다.');
    }).catch(function(e){ swErr('처리에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
  });
}

/* ── 원장 일자 클릭 → 그 날 매출품목 (2026-07-31) ────────
     원장 금액과 같은 원천(selectCustDayDetail)에서 그 날 것만 읽어
     정산서 매출(SALE)과 판매전표(STRX)만 골라 보여준다. 매입·수금 줄은 여기 관심사가 아니다.
     [불러오기] 는 그 품목들을 '새 전표'로 올린다 — 그 날 전표를 여는 게 아니다.
     판매전표에서 온 줄이 섞여 있으면 그대로 저장할 때 매출이 두 번 잡히므로 미리 알린다. */
var _day = [], _dayDt = '';
function saDayOpen(dt){
  /* 기준은 '원장에 보이는 거래처'(_lgCd) — 상단이 비어 있어도(신규 전표) 원장은 살아 있다 */
  var cd = _lgCd || document.getElementById('saVenNm').dataset.cd || '';
  if (!dt) return;
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  _dayDt = dt; _day = [];
  var nm = (_lgCd && _lgCd === (document.getElementById('saVenNm').dataset.cd||''))
             ? document.getElementById('saVenNm').value
             : (document.getElementById('lgVen').textContent||cd);
  document.getElementById('dyTitle').textContent = fmtDt(dt) + ' · ' + (nm||cd);
  document.getElementById('dyBody').innerHTML = '<tr><td colspan="7" class="sa-msg">불러오는 중…</td></tr>';
  document.getElementById('dySum').textContent = '0';
  document.getElementById('saDayPop').classList.add('on');
  post('/mangr/selectCustDayDetail.do','custCd='+encodeURIComponent(cd)+'&trxDt='+encodeURIComponent(dt))
    .then(function(r){return r.json();}).then(function(j){
      _day = ((j&&j.data)||[]).filter(function(o){ return o.gb==='SALE' || o.gb==='STRX'; });
      saDayRender();
    }).catch(function(e){
      document.getElementById('dyBody').innerHTML = '<tr><td colspan="7" class="sa-msg" style="color:#c0392b">조회 오류</td></tr>';
    });
}
function saDayClose(){ document.getElementById('saDayPop').classList.remove('on'); }
function saDayRender(){
  var sum = 0;
  document.getElementById('dyBody').innerHTML = _day.length ? _day.map(function(o){
    sum += n(o.amt);
    return '<tr><td>'+esc(o.gbNm)+'</td><td>'+esc(o.docNo)+'</td><td>'+esc(o.itemCd)+'</td>'
      + '<td class="txt" style="text-align:left">'+esc(o.itemNm)+'</td>'
      + '<td class="num">'+fmt(o.qty)+'</td><td class="num">'+fmt(o.price)+'</td><td class="num">'+fmt(o.amt)+'</td></tr>';
  }).join('') : '<tr><td colspan="7" class="sa-msg">이 날 매출품목이 없습니다.</td></tr>';
  document.getElementById('dySum').textContent = fmt(sum);
}
function saDayApply(){
  if (!_day.length) { swErr('불러올 품목이 없습니다.'); return; }
  var hasTrx = _day.some(function(o){ return o.gb==='STRX'; });
  var msg = fmtDt(_dayDt)+' 매출품목 '+_day.length+'건을 <b>새 전표</b>로 올릴까요?'
    + (hasTrx ? '<br><span style="font-size:13px;color:#c0392b">이 날 이미 저장된 판매전표가 섞여 있습니다. 그대로 저장하면 매출이 한 번 더 잡힙니다.</span>' : '')
    + '<br><span style="font-size:13px;color:#3d4d5c">지금 입력 중인 명세는 지워집니다.</span>';
  swConfirm(msg, null, '불러오기').then(function(ok){
    if(!ok) return;
    /* 거래처는 원장 기준(_lgCd). 상단이 비어 있거나 다른 거래처면 거래처마스터에서 채워 넣는다 */
    var cur = document.getElementById('saVenNm').dataset.cd||'';
    var ven;
    if (_lgCd && _lgCd !== cur) {
      var v0 = _vendors.filter(function(x){ return String(x.vendorCd)===String(_lgCd); })[0] || {};
      ven = { cd:_lgCd, nm: v0.vendorNm || document.getElementById('lgVen').textContent || _lgCd,
              mgrCd: v0.mgrCd||'', mgrNm: v0.mgrNm||'' };
    } else {
      ven = { cd: cur, nm: document.getElementById('saVenNm').value||'',
              mgrCd: document.getElementById('saMgrNm').dataset.cd||'', mgrNm: document.getElementById('saMgrNm').value||'' };
    }
    saNew();                                   // 새 전표로 시작(수정 중이던 전표는 놓아준다)
    var v = document.getElementById('saVenNm'); v.value = ven.nm; v.dataset.cd = ven.cd;
    document.getElementById('saDt').value = fmtDt(_dayDt);
    var rows = [];
    _day.forEach(function(o){
      var p = _prods.filter(function(x){ return String(x.prodCd)===String(o.itemCd); })[0] || {};
      var r = emptyRow();
      r.prodSeq = p.prodSeq; r.prodCd = o.itemCd; r.prodNm = o.itemNm || p.prodNm || '';
      r.spec = p.spec || ''; r.packQty = n(p.packQty)||1; r.taxGb = p.taxGb || '과세';
      r.unitPrice = n(o.price);
      /* 저장된 합계수량을 입수로 BOX·EA 로 나눠 되돌린다 (2026-09-10 — 합계 = BOX × 입수 + EA, 매입 원장 불러오기와 같은 식). */
      var q = n(o.qty), aq = Math.abs(q), pk = n(r.packQty)||1;
      if (pk > 1) { r.boxQty = Math.floor(aq/pk); r.eaQty = aq - r.boxQty*pk; } else { r.boxQty = 0; r.eaQty = aq; }
      if (q < 0) r.trxGb = '반품';
      saCalcRow(r);
      rows.push(r);
    });
    rows.push(emptyRow());
    _rows = rows; _pShown = _rows.length;
    saStateSet('new', '원장에서 불러옴 · '+fmtDt(_dayDt)+' · 내용 확인 후 [저장]');
    saRender(); saNextNo(); saVenBal(ven.cd);
    saDayClose();
  });
}

/* ══════════════════════════════════════════════════════════════════════
   명세 그리드 키보드 입력 (2026-08-04) — 현장/영업 중 사장이 노트북으로 빠르게 친다.
     ① 빈 줄 '상품코드' 칸에 직접 쳐서 ↑↓·Enter 로 상품을 고른다(saPin*) — 팝업을 안 열어도 된다.
     ② 칸에서 Enter = 다음 칸, 줄 끝이면 다음 줄로. ↑↓ = 같은 칸으로 윗줄/아랫줄.
     ③ 진입하면 첫 상품칸에 커서. Ctrl+S = 저장, Alt+N = 신규.
   ★그리드는 값이 바뀔 때마다 통째로 다시 그린다(saRender). 그래서 커서가 튀지 않게
     '다시 그리기 전에 어느 칸에 있었는지'를 잡아 두었다가(saCaptureFocus) 다시 그린 뒤 되돌린다.
     다음 칸으로 옮길 때는 _focusNext 에 목표 칸을 적어 두면 saRestoreFocus 가 그쪽을 먼저 본다.
   기존 동작(최근단가 자동채움·부가세·반품·납품분·복사저장)은 그대로다 — 위에 얹기만 했다. */
var _focusNext = null;                     // 다음에 커서를 둘 칸 {r,f,sel} — saRender 가 소비하고 비운다

function saCaptureFocus(){
  var a = document.activeElement;
  if (!a || !a.dataset || a.dataset.r == null) return null;      // 그리드 입력칸이 아니면 신경쓰지 않는다
  if (!a.closest || !a.closest('#saBody')) return null;
  var s = null, e = null;
  try { s = a.selectionStart; e = a.selectionEnd; } catch(_){}    // 텍스트칸이면 캐럿 위치 보존
  return { r:a.dataset.r, f:a.dataset.f, s:s, e:e };
}
function saRestoreFocus(keep){
  var t = _focusNext; _focusNext = null;   // 이동 목표가 있으면 그쪽이 먼저
  if (t) { saFocusCell(t); return; }
  if (keep) saFocusCell(keep);             // 없으면 있던 칸 그대로(단순 재계산 재렌더)
}
function saFocusCell(t){
  if (!t) return false;
  var el = document.querySelector('#saBody [data-r="'+t.r+'"][data-f="'+t.f+'"]');
  if (!el && t.f === 'prod') el = document.querySelector('#saBody [data-r="'+t.r+'"][data-f="eaQty"]');
  if (!el) return false;                   // 그 줄이 아직 없거나(꼬리줄 대기) 페이징 밖이면 실패
  try {
    el.focus();
    if (t.sel === 'all' || t.s == null) { if (el.select) el.select(); }
    else el.setSelectionRange(t.s, t.e);
  } catch(_){}
  return true;
}
function saFocusFirstProd(){
  setTimeout(function(){
    var el = document.querySelector('#saBody input.saPin[data-f="prod"]');
    if (el) el.focus();
  }, 0);
}

/* 칸 사이 이동 — Enter 는 '상품 → BOX수량 → 단가 → (다음 줄)'. 그 밖의 칸은 다음 줄로 넘어간다.
   중간 줄이면 다음 줄이 이미 차 있으니 그 줄 BOX수량으로, 맨 끝 줄이면 새 빈 줄의 상품칸으로 간다.
   ★[2026-09-10] EA수량 → BOX수량 — 합계 = BOX × 입수 + EA 가 되어 매입등록과 같이 BOX 부터 친다. */
function saNextEnter(r, f){
  if (f === 'prod') return { r:r, f:'boxQty' };
  if (f === 'boxQty' || f === 'eaQty') return { r:r, f:'unitPrice' };
  var nr = r + 1;
  if (_rows[nr] && _rows[nr].prodCd) return { r:nr, f:'boxQty' };
  return { r:nr, f:'prod' };
}
/* #saBody 에 위임 — 숫자·비고 칸의 Enter/↑/↓. 상품 입력칸(saPin)은 자체 처리하므로 건너뛴다. */
function saGridKey(e){
  var t = e.target;
  if (!t || !t.dataset || t.dataset.r == null) return;
  if (t.classList && t.classList.contains('saPin')) return;
  var r = +t.dataset.r, f = t.dataset.f;
  if (e.key === 'Enter') {
    e.preventDefault();
    var nx = saNextEnter(r, f);
    _focusNext = nx ? { r:nx.r, f:nx.f, sel:'all' } : null;
    t.blur();                              // 값 확정(onchange→saSet→saRender→_focusNext 로 이동)
    if (_focusNext) {                      // 값이 안 바뀌어 재렌더가 없었던 경우
      if (!saFocusCell(_focusNext)) {      // 갈 줄이 아직 없으면 꼬리 빈 줄을 만들어 그린다
        saTail(); if (_pShown < _rows.length) _pShown = _rows.length; saRender();
      } else { _focusNext = null; }
    }
  } else if (e.key === 'ArrowDown') { e.preventDefault(); saStepRow(t, 1); }
  else if (e.key === 'ArrowUp')     { e.preventDefault(); saStepRow(t, -1); }
}
function saStepRow(t, dr){
  var r = +t.dataset.r, f = t.dataset.f, nr = r + dr;
  if (nr < 0 || nr >= _rows.length) return;
  _focusNext = { r:nr, f:f, sel:'all' };
  t.blur();
  if (_focusNext) { saFocusCell(_focusNext); _focusNext = null; }
}

/* 상품코드 칸 입력검색 — vendor-pick 과 같은 조작감(↑↓·Enter·Esc)을 상품에 준다.
     이미 화면에 들고 있는 상품마스터(_prods)·매칭코드(_extItems)만 훑어 서버를 부르지 않는다.
     · 우리 코드/품명/규격 + 거래처 매칭코드(🔖, 연결된 것만)로 찾는다.
     · 고르면 그 행에 담기고(saProdPick / saExtPick 재사용) 커서가 BOX수량으로 넘어간다(2026-09-10, 종전 EA수량).
   드롭다운은 그리드가 overflow 라 잘리므로 body 에 position:fixed 로 띄운다. */
var _pinInp = null, _pinRow = -1, _pinList = [], _pinIdx = -1, _pinDrop = null;
function _pinHit(q){ return function(x){ return String(x==null?'':x).toLowerCase().indexOf(q) >= 0; }; }
function saPinCands(q){
  var out = [], ven = (document.getElementById('saVenNm').dataset.cd) || '';
  var ext = _extItems.filter(function(x){ return x.prodCd && [x.extItemCd,x.extItemNm,x.extSpec].some(_pinHit(q)); });
  ext.sort(function(a,b){ return ((b.vendorCd===ven)?1:0) - ((a.vendorCd===ven)?1:0); });   // 지금 거래처 것 먼저
  ext.slice(0,5).forEach(function(x){
    out.push({ k:'ext', seq:x.extSeq, code:x.extItemCd, nm:x.extItemNm||'', spec:x.extSpec||'', price:x.extPrice, vendorNm:x.vendorNm });
  });
  for (var i=0; i<_prods.length && out.length<12; i++){
    var p = _prods[i]; if (!p.prodCd) continue;
    if (![p.prodCd,p.prodNm,p.spec].some(_pinHit(q))) continue;
    out.push({ k:'prod', code:p.prodCd, nm:p.prodNm, spec:p.spec, price:p.salePrice, prodCd:p.prodCd });
  }
  return out.slice(0,12);
}
function saPinInput(inp){
  _pinInp = inp; _pinRow = +inp.dataset.r;
  var q = String(inp.value||'').trim().toLowerCase();
  if (!q) { saPinClose(); return; }
  _pinList = saPinCands(q); _pinIdx = _pinList.length ? 0 : -1;
  saPinDraw(inp);
}
function saPinDraw(inp){
  if (!_pinDrop) {
    _pinDrop = document.createElement('div');
    _pinDrop.id = 'saPinDrop';
    _pinDrop.style.cssText = 'position:fixed;z-index:400;background:#fff;border:1px solid #cfd8e3;border-radius:8px;box-shadow:0 10px 30px rgba(0,0,0,.18);font-size:12.5px;max-height:260px;overflow:auto';
    document.body.appendChild(_pinDrop);
  }
  if (!_pinList.length) { saPinClose(); return; }
  var rc = inp.getBoundingClientRect();
  _pinDrop.style.left = rc.left + 'px';
  _pinDrop.style.top = (rc.bottom + 2) + 'px';
  _pinDrop.style.minWidth = Math.max(380, rc.width) + 'px';
  _pinDrop.innerHTML = _pinList.map(function(it,k){
    var on = (k === _pinIdx);
    var badge = (it.k === 'ext') ? '<span style="color:#274b8f">🔖 </span>' : '';
    return '<div data-k="'+k+'" onmousedown="saPinPickMd(event,'+k+')"'
      + ' style="display:flex;gap:8px;padding:6px 10px;cursor:pointer;white-space:nowrap;'+(on?'background:#e9f4f1;':'')+'">'
      + '<b style="min-width:100px;color:#137a6c">'+badge+esc(it.code)+'</b>'
      + '<span style="flex:1;text-align:left;color:#1f2a37">'+esc(it.nm)+'</span>'
      + '<span style="min-width:96px;color:#8a97a4">'+esc(it.spec||'')+'</span>'
      + '<span style="min-width:66px;text-align:right;color:#37475a">'+(it.price!=null&&it.price!==''?fmt(it.price):'')+'</span>'
      + (it.vendorNm ? '<span style="color:#9aa7b3">('+esc(it.vendorNm)+')</span>' : '')
      + '</div>';
  }).join('');
  _pinDrop.style.display = 'block';
}
function saPinKey(inp, e){
  if (e.key === 'ArrowDown') { e.preventDefault(); if (_pinList.length){ _pinIdx = Math.min(_pinList.length-1, _pinIdx+1); saPinDraw(inp); } }
  else if (e.key === 'ArrowUp') { e.preventDefault(); if (_pinList.length){ _pinIdx = Math.max(0, _pinIdx-1); saPinDraw(inp); } }
  else if (e.key === 'Enter') {
    e.preventDefault();
    if (_pinList.length && _pinIdx >= 0) saPinPick(_pinIdx);
    else saProdOpen(+inp.dataset.r);       // 후보가 없으면 상품 선택 팝업으로
  }
  else if (e.key === 'Escape') { saPinClose(); }
}
function saPinPickMd(e, k){ e.preventDefault(); saPinPick(k); }   // mousedown 이라 input blur 보다 먼저
function saPinPick(k){
  var it = _pinList[k]; if (!it) { saPinClose(); return; }
  var row = _pinRow;
  saPinClose();
  _prodTargetRow = row;
  _focusNext = { r:row, f:'boxQty', sel:'all' };  // 담긴 뒤 커서는 BOX수량으로 (2026-09-10 — 합계 = BOX × 입수 + EA)
  if (it.k === 'ext') saExtPick(it.seq); else saProdPick(it.prodCd);   // 기존 담기 로직 재사용
}
function saPinClose(){ if (_pinDrop) _pinDrop.style.display = 'none'; _pinList = []; _pinIdx = -1; }
function saPinBlur(){ setTimeout(saPinClose, 150); }

/* ══════════════ 💬 카톡 주문 가져오기 (2026-09-04 신설) ══════════════
   삼성웰스토리는 엑셀(정산서·발주현황표)로 오지만 그 외 업체는 카톡으로 주문한다(사용자 2026-09-03).
   카톡 글을 그대로 붙여넣으면 거래처 ▸ 품목 ▸ 수량으로 <어느 정도> 갈라 그리드로 보여 주고(「분류해서 주고 판단하게」),
   사람이 고친 뒤 거래처 묶음마다 [→ 담기](명세 그리드로 — 더 검토 후 [저장]) 또는 [💾 저장](전표 바로 저장) 한다.
   ★사용자 확인(2026-09-03~04)으로 정해진 규칙 :
     · 「*우리푸드」「• 샐러드」는 거래처다. 한 글에 여러 업체가 같이 온다 → 업체 덩이로 갈라 전표를 거래처별로 따로.
     · 약칭은 업체마다 다르다 → 상품 추정은 그 거래처의 매칭코드(TBL_EXT_ITEM_MST) 먼저, 없으면 전체 매칭코드·상품명.
     · 이 채널로 오는 것은 전부 판매등록(매입 아님).
     · 「~보다 ~ 많게」 문장은 수량으로 넣지 않는다(노란 줄로만). 「예)」 뒤 숫자는 체크 해제된 후보로.
   ★아직 확인 안 된 것(질문지 1·2·11·23번) — 「N박스 세트」의 뜻 · 1박스=몇 개 · 업체별 약칭표 · 업체 이름 목록.
     그래서 박스는 판매등록 규칙대로 BOX n → EA n (입수 환산 안 함, 2026-08-01 확정) 으로만 담고 세트는 ✔ 표시만 남긴다.
     확정되면 ktToRow 의 수량 분기 · ktSuggest · KT_VEN_HINT 만 고치면 된다.
   ★거래처·상품 고르기는 기존 팝업(saVenPop·saProdPop)을 그대로 쓴다 — saVenPick/saProdPick/saExtPick 첫 줄의 _kt 분기가
     이 창으로 돌려보낸다(고르는 화면을 두 벌 만들지 않는다). 그래서 이 창(#saKtPop)의 z-index 는 그 팝업보다 낮다.
   ★상품·거래처 마스터는 이 화면이 이미 갖고 있는 _prods·_vendors·_extItems 를 그대로 본다 — 서버 호출은 저장(salesTrxSave) ·
     최근단가(salesLastPrice) · 전표번호(salesTrxNextNo) 셋뿐, 전부 기존 엔드포인트라 서버 무변경(JSP만). */
var _kt = { rows:[], groups:[], venTarget:null, prodTarget:null, seq:0 };
var KT_UNIT_SRC = '(\\d[\\d,]*(?:\\.\\d+)?)\\s*(박스|BOX|Box|box|개|EA|Ea|ea|세트|병|팩|장|롤|봉|매|묶음|캔)(?![가-힣A-Za-z])';
var KT_QTY_RE   = new RegExp(KT_UNIT_SRC);
var KT_QTY_ALL  = new RegExp(KT_UNIT_SRC, 'g');
var KT_SENT_RE  = /(보다|정도|많게|적게|덜|더\s|맞춰|맞추)/;                 // 문장형 지시(수량으로 넣지 않는다)
var KT_VERB_RE  = /(합니다|습니다|해주세요|해 주세요|하세요|주세요|드립니다|입니다|부탁|발주|주문)/;  // 문장(거래처 이름이 아니다)
var KT_NAME_RE  = /(님|팀장|과장|부장|대표|사장|이사|주임|대리|차장)$/;     // 사람 이름(발신자 줄 등)
var KT_DATE_RE  = /(\d{4})\s*년\s*(\d{1,2})\s*월\s*(\d{1,2})\s*일/;
var KT_TIME_RE  = /^(오전|오후)\s*\d{1,2}:\d{2}$/;
var KT_PC_RE    = /^\[(.+?)\]\s*\[(오전|오후)\s*\d{1,2}:\d{2}\]\s*(.*)$/;                                   // PC 카톡 복사 : [이름] [오후 1:53] 내용
var KT_MOB_RE   = /^(\d{4})\.\s*(\d{1,2})\.\s*(\d{1,2})\.\s*(오전|오후)\s*\d{1,2}:\d{2},\s*(.+?)\s*:\s*(.*)$/; // 모바일 내보내기 : 2026. 9. 3. 오후 1:53, 이름 : 내용
var KT_PHONE_RE = /01[016789]-?\d{3,4}-?\d{4}/;
/* 주소 — 시도명이나 「○○시 ○○동/로」 꼴이 있어야 한다. 「내일 2시30분」의 '시3' 에 걸리지 않게(실측) */
var KT_ADDR_RE  = /(서울|부산|대구|인천|광주|대전|울산|세종|경기|강원|충북|충남|전북|전남|경북|경남|제주)\s|[가-힣]+(시|군|구)\s+[가-힣]+(읍|면|동|로|길)|\d+번길/;
var KT_SKIP_RE  = /^(네|넵|예|ㅇㅇ|응|알겠습니다|알겠어요|감사합니다|감사해요|고마워|고맙습니다|ok|OK|확인|확인했습니다|수고하세요|수고|넹|ㄳ|ㄱㅅ)[.!~ ]*$/;
/* ★「이름--수량」 꼴 (2026-09-10 「*세진유퉁 복숭아자두--2 레드자몽--1 … 이런 식으로 와도 박스로」) —
     단위가 없으면 <박스>로 읽는다. 한 줄에 여러 개가 이어 와도 품목마다 갈라 준다.
     기호가 두 글자 이상(--, ~~, ==)이면 그대로 받고, 한 글자(-, ~, :, =)는 <한글·닫는 괄호 바로 뒤 + 3자리 이하>일 때만 —
     날짜(2026-09-10)·전화(010-…)·시각(1:53)·코드(A-12)를 수량으로 읽지 않게. 단위가 붙어 오면(--2개) 그 단위를 쓴다 */
var KT_DASH_ALL = /([-‐‑–—―~〜=:：]+)\s*(\d+(?:\.\d+)?)\s*(박스|BOX|Box|box|개|EA|Ea|ea|세트|병|팩|장|롤|봉|매|묶음|캔)?(?![\d가-힣A-Za-z])/g;
function ktDashHits(bare){
  var out=[], m; KT_DASH_ALL.lastIndex=0;
  while((m=KT_DASH_ALL.exec(bare))){
    if(m[1].length<2){
      var prev = bare.slice(0, m.index).replace(/\s+$/,'').slice(-1);
      if(!/[가-힣)\]]/.test(prev) || m[2].length>3) continue;
    }
    out.push({ at:m.index, end:m.index+m[0].length, q:m[2], u:(m[3]||'박스'), tok:m[0].trim() });
  }
  /* 「레몬 2」 — 기호 없이 띄어쓰기 + 숫자로 끝나는 줄도 (같은 날 「품명 뒤에 숫자를 박스로」).
     ★<줄 끝>의 숫자 하나만 본다 — 가운데 숫자는 품명의 일부일 수 있다(「PET 500 용기 2」→ 품명 「PET 500 용기」 · 2박스).
     3자리 이하 · 앞말에 글자가 있어야 · 연락처·주소·문장 줄은 제외 */
  if(!out.length && !KT_PHONE_RE.test(bare) && !KT_ADDR_RE.test(bare) && !KT_VERB_RE.test(bare)){
    var t=/\s(\d{1,3}(?:\.\d+)?)\s*$/.exec(bare);
    if(t && /[가-힣A-Za-z)\]]/.test(bare.slice(0, t.index))) out.push({ at:t.index, end:bare.length, q:t[1], u:'박스', tok:' '+t[1] });
  }
  return out;
}

function ktOpen(){
  var pop=document.getElementById('saKtPop'); pop.classList.add('on');
  try{ localStorage.setItem('konetKtOpen','1'); }catch(e){}
  /* 화면 밖에 남아 있던 위치(창 크기가 달라진 경우)는 안으로 끌어온다 */
  setTimeout(function(){ var r=pop.getBoundingClientRect(); if(r.left>window.innerWidth-200 || r.top>window.innerHeight-100){ pop.style.left='44vw'; pop.style.top='3vh'; } }, 0);
  saLoadMasters();                                        // 상품·거래처·매칭코드를 새로 읽는다(다른 화면에서 등록한 것 반영)
  ktFold(false);
  setTimeout(function(){ document.getElementById('ktText').focus(); }, 0);
}
function ktClose(){ document.getElementById('saKtPop').classList.remove('on'); _kt.venTarget=null; _kt.venRowTarget=null; _kt.prodTarget=null; try{ localStorage.setItem('konetKtOpen','0'); }catch(e){} }
/* 원문 칸 접기 — 분류 뒤에는 자동으로 접어 그리드에 자리를 준다. 다시 붙여넣을 땐 펼친다 */
function ktFold(on){
  var l=document.getElementById('ktLeft'); if(on===undefined) on=!l.classList.contains('fold');
  l.classList.toggle('fold', !!on);
  document.getElementById('ktFoldBtn').textContent = on ? '▾ 원문 펼치기' : '▴ 원문 접기';
}
/* 서랍 폭 : 보통 700px ↔ 넓게 55vw (localStorage 기억) */
function ktWide(){
  var w = (localStorage.getItem('konetKtWide')==='1') ? '' : '1';
  localStorage.setItem('konetKtWide', w); ktWideApply();
}
function ktWideApply(){ document.documentElement.style.setProperty('--ktw', localStorage.getItem('konetKtWide')==='1' ? '55vw' : '700px'); }
ktWideApply();
/* 서랍 상태 기억 (2026-09-05 「사용자가 닫지 않는 한」) — 새로고침·다른 메뉴 갔다 와도 사용자가 ✕ 를 누르기 전엔
   열린 채로, 붙여넣은 글도 그대로 남는다(localStorage). 분류는 자동으로 다시 돌리지 않는다 — [🔍 분류] 한 번. */
function ktKeep(){ try{ localStorage.setItem('konetKtText', document.getElementById('ktText').value); }catch(e){} }
/* 떠 있는 창 끌어 옮기기 (2026-09-05) — 머리줄(ktHd)을 잡고 끌면 위치가 바뀌고 localStorage 에 남는다. 단추 위에서는 끌지 않는다 */
(function ktDrag(){
  var hd=document.getElementById('ktHd'), pop=document.getElementById('saKtPop'); if(!hd||!pop||!hd.addEventListener) return;
  var sx=0, sy=0, ox=0, oy=0, on=false;
  hd.addEventListener('mousedown', function(e){
    if(e.button!==0 || e.target.closest('button,.sa-btn,input,select')) return;
    var r=pop.getBoundingClientRect(); sx=e.clientX; sy=e.clientY; ox=r.left; oy=r.top; on=true; e.preventDefault();
  });
  document.addEventListener('mousemove', function(e){ if(!on) return;
    var x=Math.max(0, Math.min(window.innerWidth-120, ox+e.clientX-sx)), y=Math.max(0, Math.min(window.innerHeight-60, oy+e.clientY-sy));
    pop.style.left=x+'px'; pop.style.top=y+'px'; });
  document.addEventListener('mouseup', function(){ if(!on) return; on=false;
    try{ localStorage.setItem('konetKtPos', JSON.stringify({l:pop.style.left, t:pop.style.top})); }catch(e){} });
  try{ var p=JSON.parse(localStorage.getItem('konetKtPos')||'null'); if(p&&p.l){ pop.style.left=p.l; pop.style.top=p.t; } }catch(e){}
})();
(function(){ try{
  var t=localStorage.getItem('konetKtText'); if(t) document.getElementById('ktText').value=t;
  if(localStorage.getItem('konetKtOpen')==='1') ktOpen();
}catch(e){} })();
function ktReset(){ _kt.rows=[]; _kt.seq=0; document.getElementById('ktText').value=''; ktKeep(); ktRender(); var gd=document.getElementById('ktGuide'); if(gd) gd.style.display='none'; }
function ktRowById(id){ for(var i=0;i<_kt.rows.length;i++){ if(_kt.rows[i].id===id) return _kt.rows[i]; } return null; }
/* 비교용 정규화 — 공백·(주)·기호를 떼고 소문자로. '105 파이'와 '105파이', '(주)에그탑'과 '에그탑'이 같아진다 */
function ktNorm(s){ return String(s==null?'':s).toLowerCase().replace(/\(주\)|㈜|주식회사/g,'').replace(/[\s\-_·.,()\[\]\/]/g,''); }
function ktYmd(y,m,d){ return y+'-'+('0'+m).slice(-2)+'-'+('0'+d).slice(-2); }
function ktUnit(u){ u=String(u||''); if(/^(box)$/i.test(u)) return '박스'; if(/^ea$/i.test(u)) return '개'; return u||'개'; }

/* 비슷한 거래처 후보 (2026-09-05 「있는 것은 선택하게 — 비슷한 것」) — 이름의 낱말(2자 이상)이 마스터 이름·별칭·전체명에
   들어 있으면 후보. 「샐러드」→ 샐러드 플러스, 「우리푸드 / 샐러드…」한 덩이로 온 줄도 낱말별로 찾는다. 최대 6개 */
function ktVenLike(nm){
  var words = String(nm||'').split(/[\s\/|,·•*()\[\]]+/).map(ktNorm).filter(function(w){ return w.length>=2; });
  if(!words.length) return [];
  var out=[], seen={};
  _vendors.forEach(function(v){
    var cs=[v.vendorNm, v.alias, v.fullNm].map(ktNorm).filter(Boolean), hit=0;
    words.forEach(function(w){ cs.forEach(function(c){ if(c.indexOf(w)>=0 || (c.length>=2 && w.indexOf(c)>=0)) hit=Math.max(hit, c===w?2:1); }); });
    if(hit && !seen[v.vendorCd]){ seen[v.vendorCd]=1; out.push({v:v, h:hit}); }
  });
  out.sort(function(a,b){ return b.h-a.h || String(a.v.vendorNm).localeCompare(String(b.v.vendorNm)); });
  return out.slice(0,6).map(function(o){ return o.v; });
}
function ktVenByCd(cd){ return _vendors.filter(function(v){ return String(v.vendorCd)===String(cd); })[0]||null; }
/* 거래처 마스터에서 이름·별칭·전체명으로 찾는다 — 정확히 같으면 3, 한쪽이 다른 쪽을 품으면 2. 짧은 말(2자 이하)은 정확일치만 */
function ktFindVen(nm){
  var k = ktNorm(nm); if(!k) return null;
  var best = null;
  _vendors.forEach(function(v){
    [v.vendorNm, v.alias, v.fullNm].forEach(function(c){
      c = ktNorm(c); if(!c) return;
      var sc = (c===k) ? 3 : ((k.length>2 && (c.indexOf(k)>=0 || k.indexOf(c)>=0)) ? 2 : 0);
      if(sc && (!best || sc>best.sc)) best = { v:v, sc:sc };
    });
  });
  return best ? best.v : null;
}

/* ── 분류 ── 줄 하나하나를 거래처 / 품목 / 문장 / 기타 로 가른다. 무엇이든 버리지 않는다(기타로라도 남긴다 — 사람이 본다) */
/* 붙여넣은 글 정돈 (2026-09-05 「복사해 넣으면 같은 내용으로 정렬」) — 「 / 」「 | 」로 이어진 한 줄을 줄바꿈으로 갈라
   카톡 원문 모양으로 되돌린다. 붙여넣기 직후와 [분류] 직전에 한 번씩 */
function ktTidy(){
  var t=document.getElementById('ktText'), v=t.value;
  var nv=v.replace(/\s\/\s|\s\|\s/g,'\n').split('\n').map(function(s){ return s.replace(/\s+$/,''); }).join('\n').replace(/\n{3,}/g,'\n\n');
  if(nv!==v){ t.value=nv; ktKeep(); }
}
function ktParseGo(){
  ktTidy();
  var t=document.getElementById('ktText'), all=t.value, s=t.selectionStart, e=t.selectionEnd, txt, part=(e>s && !!all.slice(s,e).trim());
  /* ★선택하지 않아도 된다 (2026-09-10 「상단 선택하고 하는 것 무시」 — 2026-09-05 「반드시 선택으로」를 뒤집음) —
       선택이 없으면 <붙여넣은 글 전체>를 분류한다. 선택이 있으면 종전대로 그 부분만 +
       선택 위쪽의 가장 가까운 거래처 머리줄(*·• 로 시작, 수량 없음)을 함께 넣어 거래처가 비지 않게 */
  if(!all.trim()){ swAlert('카톡 글을 붙여넣고 [분류]를 누르세요.'); t.focus(); return; }
  if(part){
    txt=all.slice(s,e);
    var above=all.slice(0,s).split('\n'), i;
    for(i=above.length-1;i>=0;i--){ var L=above[i].trim(); if(/^[*•·▪■●◆○◇※#>]/.test(L) && !KT_QTY_RE.test(L)){ txt=L+'\n'+txt; break; } }
  } else txt=all;
  /* ★이어 붙인다 (2026-09-05 「한 거래처만 하는 게 아니어서」) — 거래처별로 골라 [분류]를 여러 번 눌러도 앞 결과가 남는다.
       같은 원문 줄이 이미 있으면 다시 넣지 않는다. 전부 지우는 건 [비우기] */
  /* 겹침 판정에 품목 이름까지 넣는다 (2026-09-10) — 한 원문 줄에서 여러 품목이 나오면(「(용기4박스, 뚜껑2박스)」)
       원문이 같아 두 번째 품목이 「이미 있음」으로 빠졌다 */
  var add = ktParse(txt), have = {};
  var ktKey = function(r){ return (r.dt||'')+'|'+(r.biz||'')+'|'+(r.raw||'')+'|'+(r.name||''); };
  _kt.rows.forEach(function(r){ have[ktKey(r)] = 1; });
  add = add.filter(function(r){ var k=ktKey(r); if(have[k]) return false; have[k]=1; return true; });
  _kt.rows = _kt.rows.concat(add);
  _kt.part = part;
  ktRender();
  if(!add.length && _kt.rows.length) swAlert((part?'선택한 부분은':'이 글은')+' 이미 분류되어 있습니다.');
  /* 분류가 되면 안내를 다시 깜박인다 — 클래스를 뗐다 붙여 애니메이션을 처음부터(reflow 강제) */
  var gd=document.getElementById('ktGuide'); if(gd && _kt.rows.length){ gd.style.display=''; gd.classList.remove('blink'); void gd.offsetWidth; gd.classList.add('blink'); }
  if(!_kt.rows.length) swAlert('읽을 내용이 없습니다. 카톡 글을 붙여넣고 다시 눌러 주세요.');
  /* 원문 칸은 분류 뒤에도 접지 않는다 (2026-09-05 「카톡 내용을 좀 더 크게, 닫지 않게」) — 접기는 머리줄 단추로만 */
}
function ktParse(text){
  /* 줄 나누기 — 줄바꿈 외에 「 / 」「 | 」도 줄 경계로 본다 (2026-09-05 : 판매메모에 남긴 원문(' / '로 이어 붙인 것)을
     다시 붙여넣으면 한 줄로 들어와 거래처·품목이 한 덩이로 읽혔다) */
  var lines = String(text||'').replace(/\r/g,'').split(/\n|\s\/\s|\s\|\s/);
  var rows = [], cur = { biz:'', venCd:'', venNm:'' }, dt = '', inEx = false;
  /* ★기호로 거래처 묶기 (2026-09-05 「우리푸드로 거래처 되어야 하지 않나」) —
       「*우리푸드」「• 샐러드」처럼 거래처 머리줄의 기호가 서로 다르면, 「* 105파이(대짜흰색) 1박스 세트」같이
       같은 기호로 시작하는 품목 줄은 <바로 위 거래처>가 아니라 <그 기호의 거래처>에 붙인다.
       기호가 하나뿐이거나(둘 다 *) 품목 줄에 기호가 없으면 종전대로 바로 위 거래처. */
  var markVen = {}, lineMk = '';
  function mkDistinct(){ return Object.keys(markVen).length >= 2; }
  function owner(){ return (lineMk && mkDistinct() && markVen[lineMk]) ? markVen[lineMk] : cur; }
  /* 줄 번호(id)는 이어서 매긴다 — 선택 분류를 여러 번 이어 붙이므로 0 으로 되돌리면 번호가 겹친다(2026-09-05). 초기화는 ktReset 에서 */
  function push(r){ r.id = ++_kt.seq; rows.push(r); return r; }
  function backfill(){   // 롤지 주문처럼 <품목 → 주소 → 업체 이름> 순으로 오면, 업체 이름이 나올 때 앞의 주인 없는 줄에 붙인다
    for(var i=rows.length-1;i>=0;i--){ var r=rows[i]; if(r.t==='biz') break; if(r.biz) break; r.biz=cur.biz; r.venCd=cur.venCd; r.venNm=cur.venNm; if(r.t==='item' && !r.prodCd) ktSuggest(r); }
  }
  function item(raw, name, qtyS, unit, tail, ex){
    var set = /세트/.test(tail||'') || /세트$/.test(name||'');
    name = String(name||'').replace(/세트$/,'').replace(/[\-:：x×*]+$/,'').trim();
    var note = String(tail||'').replace(/세트/g,'').replace(/^[\s\-,·]+/,'').trim();
    var ow = owner();
    var r = push({ t:'item', dt:dt, biz:ow.biz, venCd:ow.venCd, venNm:ow.venNm, raw:raw, name:name, qty:n(qtyS), unit:ktUnit(unit),
                   set:set, note:(ex?'「예)」 문장에서 읽은 후보 — 수량 확인 필요'+(note?' · '+note:''):note), chk:!ex, ex:!!ex,
                   prodCd:'', prodNm:'', prodSeq:null, st:'none', box:0, ea:0, unitPrice:0, priceEdited:false, priceSrc:'' });
    /* 판매등록 규칙 : 박스 n → BOX n (EA 0, 합계 = BOX × 입수 — 2026-09-10). 개 단위는 EA 만.
       (종전 2026-08-01 「박스 n → BOX n · EA n, 입수 환산 안 함」은 폐기) */
    r.box = (r.unit==='박스') ? r.qty : 0; r.ea = (r.unit==='박스') ? 0 : r.qty;
    ktSuggest(r);
  }
  /* 거래처 머리줄 — 수량 없는 줄과 「*세진유퉁  복숭아자두--2 …」 앞머리가 같이 쓴다 */
  function bizPush(raw, nm, v){
    inEx=false;
    /* 바로 앞 줄도 거래처(품목 없이)였으면 그 줄은 발신자 이름 같은 것 — 새 거래처로 대체한다.
       ★단 기호(*·•)가 붙은 줄은 사람이 쓴 거래처 머리줄이 분명하므로 지우지 않는다(「*우리푸드」 바로 밑에 「• 샐러드」가 와도 둘 다 남는다) */
    if(rows.length && rows[rows.length-1].t==='biz' && !rows[rows.length-1].venCd && !rows[rows.length-1].mk) rows.pop();
    cur = { biz:(v?v.vendorNm:nm), venCd:(v?v.vendorCd:''), venNm:(v?v.vendorNm:'') };
    if(lineMk) markVen[lineMk] = cur;                       // 이 기호 = 이 거래처
    backfill();   // ★거래처 줄을 넣기 <전에> — 넣은 뒤 부르면 첫 줄이 곧 거래처 줄이라 바로 멈춘다(실측으로 잡은 순서 버그)
    push({ t:'biz', dt:dt, biz:cur.biz, venCd:cur.venCd, venNm:cur.venNm, raw:raw, mk:lineMk, hint:(v?'':'거래처 마스터에 없는 이름 — [거래처]로 골라 주세요') });
  }
  lines.forEach(function(rawLine){
    var s = rawLine.replace(/ /g,' ').trim(), m;
    if(!s){ inEx=false; return; }
    /* 판매메모에서 다시 붙여넣은 머리줄 「[카톡 주문 2026-09-03 · 우리푸드]」 — 날짜만 취하고 줄은 버린다 (2026-09-05) */
    if((m=/^\[카톡 주문(?:\s+(\d{4})-(\d{1,2})-(\d{1,2}))?[^\]]*\]$/.exec(s))){ if(m[1]) dt=ktYmd(m[1],m[2],m[3]); cur={biz:'',venCd:'',venNm:''}; return; }
    if((m=KT_MOB_RE.exec(s))){ dt=ktYmd(m[1],m[2],m[3]); s=m[6].trim(); if(!s) return; }
    else if((m=KT_PC_RE.exec(s))){ s=m[3].trim(); if(!s) return; }
    if((m=KT_DATE_RE.exec(s))){ dt=ktYmd(m[1],m[2],m[3]); cur={biz:'',venCd:'',venNm:''}; inEx=false;   // 날짜 구분줄 = 다른 날 주문
      if(!s.replace(KT_DATE_RE,'').replace(/[요일월화수목금토\s()]/g,'')) return; }
    if(KT_TIME_RE.test(s) || KT_SKIP_RE.test(s)) return;
    lineMk = (/^[*•·\-▪■●◆○◇※#>]/.exec(s)||[''])[0];          // 이 줄의 머리 기호(없으면 '')
    var bare = s.replace(/^[\s*•·\-▪■●◆○◇※#>]+/,'').trim();
    if(!bare) return;
    /* 「예) 750d 2000개 / 303 4000개」 — 예시는 주문이 아니다. 후보(체크 해제)로만 */
    if((m=/예\)\s*(.*)$/.exec(bare))){ inEx=true;
      m[1].split(/[\/,，]/).forEach(function(p){ p=p.trim(); var q=KT_QTY_RE.exec(p); if(!q) return;
        item(s, p.slice(0,p.lastIndexOf(q[0])).trim(), q[1], q[2], p.slice(p.lastIndexOf(q[0])+q[0].length), true); });
      return; }
    var hasQty = KT_QTY_RE.test(bare);
    if(KT_SENT_RE.test(bare) && !/^\S+\s+\d[\d,]*\s*(개|박스|세트)$/.test(bare)){          // 문장형 지시 (숫자가 있어도 수량으로 안 본다)
      push({ t:'note', dt:dt, biz:cur.biz, venCd:cur.venCd, venNm:cur.venNm, raw:s, chk:false }); return; }
    /* 「복숭아자두--2」·「*세진유퉁  복숭아자두--2 레드자몽--1 …」 — 단위 없는 수량은 박스 (2026-09-10).
         한 줄에 둘 이상이면 품목마다 가른다. 하나뿐이면서 단위 달린 수량(2박스)도 있으면 종전 길로 보낸다 */
    var dh = ktDashHits(bare);
    if(dh.length>=2 || (dh.length===1 && !hasQty)){
      var pos=0;
      dh.forEach(function(h, i){
        var nm = bare.slice(pos, h.at).replace(/[,，·\s]+$/,'').replace(/^[,，·\s]+/,''); pos = h.end;
        if(i===0){
          /* 첫 품목 앞에 거래처 이름이 붙어 올 수 있다(「*세진유퉁  복숭아자두--2」). 가르는 근거는 셋 중 하나 —
             ①두 칸 이상 띄움 ②앞말이 거래처 마스터에 있음 ③한 줄에 품목 여럿 + 줄머리 기호(*·•).
             근거가 없으면 통째로 품목 이름이다(「오렌지 한라봉--2」) */
          var head='', gap=/^(\S.*?)\s{2,}(\S.*)$/.exec(nm);
          if(gap){ head=gap[1]; nm=gap[2]; }
          else if(/\s/.test(nm)){
            var sp=nm.lastIndexOf(' '), h1=nm.slice(0,sp).trim();
            if(ktFindVen(h1) || (dh.length>=2 && lineMk)){ head=h1; nm=nm.slice(sp+1); }
          }
          if(head) bizPush((lineMk||'')+head, head, ktFindVen(head));
        }
        if(nm) item(nm+h.tok, nm, h.q, h.u, '', inEx);
      });
      return;
    }
    if(hasQty){
      /* 「210 (용기4박스, 뚜껑2박스)」 — 괄호 안에 수량이 둘 이상이면 각각 한 줄로 (품목이 다르다) */
      var pm=/^(.*?)\(([^)]*\d+\s*(?:박스|BOX|개|EA|세트)[^)]*)\)\s*(.*)$/i.exec(bare);
      if(pm && /[,，]/.test(pm[2])){
        pm[2].split(/[,，]/).forEach(function(p){ var q=KT_QTY_RE.exec(p); if(!q) return;
          item(s, (pm[1].trim()+' ('+p.replace(KT_QTY_RE,'').trim()+')'), q[1], q[2], pm[3], inEx); });
        return; }
      var all=bare.match(KT_QTY_ALL), last=all[all.length-1], at=bare.lastIndexOf(last), q=KT_QTY_RE.exec(last);
      item(s, bare.slice(0,at), q[1], q[2], bare.slice(at+last.length), inEx); return; }
    /* 수량이 없는 줄 — 거래처 이름인지 본다 : 짧고, 숫자 두 자리 이상 없고, 문장·연락처·주소·사람 이름이 아니어야 */
    var v = ktFindVen(bare);
    var bizLike = bare.length<=22 && !/\d{2,}/.test(bare) && !KT_VERB_RE.test(bare) && !KT_PHONE_RE.test(bare) && !KT_ADDR_RE.test(bare);
    if(v || (bizLike && !KT_NAME_RE.test(bare))){ bizPush(s, bare, v); return; }
    push({ t:'etc', dt:dt, biz:cur.biz, venCd:cur.venCd, venNm:cur.venNm, raw:s, chk:false,
           kind: KT_PHONE_RE.test(bare)?'연락처':(KT_ADDR_RE.test(bare)?'주소':(KT_NAME_RE.test(bare)?'이름':'')) });
  });
  return rows;
}

/* ── 우리 상품 추정 ── ① 그 거래처의 매칭코드 ② 아무 거래처 매칭코드 ③ 상품명·규격·코드. 확정이 아니라 <추정>이다 — 상태색으로 알린다 */
function ktSuggest(r){
  var k = ktNorm(r.name); if(!k) return;
  var mine=null, any=null;
  _extItems.forEach(function(e){
    if(!e.prodCd) return;
    var c1=ktNorm(e.extItemNm), c2=ktNorm(e.extItemCd);
    var h = (c1===k||c2===k) ? 2 : ((k.length>1 && ((c1&&c1.indexOf(k)>=0)||(c2&&c2.indexOf(k)>=0)||(c1&&c1.length>1&&k.indexOf(c1)>=0))) ? 1 : 0);
    if(!h) return;
    if(r.venCd && e.vendorCd===r.venCd){ if(!mine||h>mine.h) mine={e:e,h:h}; }
    else if(!any||h>any.h) any={e:e,h:h};
  });
  var pk = mine||any;
  if(pk){ ktSetProd(r, pk.e.prodCd, (mine && pk.h===2) ? '매칭' : '추정'); r.extCd=pk.e.extItemCd; r.extNm=pk.e.extItemNm||''; r.alt=0; return; }
  var byProd = function(key){ return _prods.filter(function(p){ return p.stopYn!=='Y' && (ktNorm(p.prodCd)===key || (key.length>1 && (ktNorm(p.prodNm).indexOf(key)>=0 || ktNorm(p.spec).indexOf(key)>=0))); }); };
  var hits = byProd(k);
  /* 「210 (용기)」처럼 괄호로 나눈 줄은 괄호 앞 말(210)로 한 번 더 — 괄호 안은 우리 품명에 없는 말일 수 있다 */
  if(!hits.length && /\(/.test(r.name||'')){ var head=ktNorm(String(r.name).split('(')[0]); if(head && head!==k) hits = byProd(head); }
  if(hits.length){ ktSetProd(r, hits[0].prodCd, '추정'); r.extCd=null; r.extNm=null; r.alt=hits.length-1; }
}
function ktSetProd(r, cd, st){
  var p=_prods.filter(function(x){ return String(x.prodCd)===String(cd); })[0]; if(!p) return;
  r.prodCd=p.prodCd; r.prodNm=p.prodNm||''; r.prodSeq=p.prodSeq; r.spec=p.spec||''; r.packQty=n(p.packQty)||1; r.taxGb=p.taxGb||'과세';
  r.st=st||'선택'; r.alt=0;
  /* 단가 = 상품마스터 판매가로 먼저 채우고, 그 거래처 최근 판매단가가 있으면 그것으로 덮는다(saProdPick 과 같은 규칙).
     사람이 단가 칸을 고쳤으면(priceEdited) 어느 쪽도 덮지 않는다 — 그리드에 보이는 값이 그대로 저장된다 */
  if(!r.priceEdited){ r.unitPrice=n(p.salePrice); r.priceSrc='마스터'; if(saCtApply(r)) r.priceSrc='계약'; else ktPriceLookup(r); }   /* 계약단가 우선 (2026-10-27) */
}
function ktAmt(r){ return Math.round((n(r.box)*(n(r.packQty)||1) + n(r.ea))*n(r.unitPrice)); }   // 합계 = BOX × 입수 + EA (2026-09-10)
function ktPriceLookup(r){
  if(!r.prodCd || !r.venCd) return;
  var cd=r.prodCd, ven=r.venCd;
  post('/mangr/salesLastPrice.do','prodCd='+encodeURIComponent(cd)+'&remark='+encodeURIComponent(ven))
    .then(function(x){ return x.json(); }).then(function(j){
      if(!(j&&j.data) || r.priceEdited || r._ct || r.prodCd!==cd || r.venCd!==ven) return;
      r.unitPrice=n(j.data); r.priceSrc='최근'; ktPaintRow(r); })
    .catch(function(){});
}
/* 한 줄의 단가·금액·묶음 합계만 다시 칠한다 — 전체를 다시 그리면 치고 있던 칸의 커서가 날아간다 */
function ktPaintRow(r){
  var pi=document.getElementById('ktP'+r.id); if(pi && document.activeElement!==pi){ pi.value=fmtP(r.unitPrice); pi.title=(r.priceSrc==='계약'&&r._ct?saCtTip(r._ct):(r.priceSrc==='최근'?'그 거래처 최근 판매단가':(r.priceSrc==='마스터'?'상품마스터 판매가':'직접 입력'))); }
  var ai=document.getElementById('ktA'+r.id); if(ai) ai.textContent=fmt(ktAmt(r));
  var ei=document.getElementById('ktE'+r.id); if(ei && document.activeElement!==ei) ei.value=n(r.ea);
  ktSums();
}
function ktSums(){
  _kt.groups.forEach(function(g, gi){
    var el=document.getElementById('ktG'+gi); if(!el) return;
    var v=_vendors.filter(function(x){ return String(x.vendorCd)===String(g.venCd); })[0]||{}, vg=v.vatGb||VAT_DEF, sup=0, vat=0, tot=0;
    g.rows.forEach(function(r){ if(r.t!=='item'||!r.chk||!r.prodCd) return; var o=ktToRow(r); ktCalcRow(o, vg); sup+=o.supplyAmt; vat+=o.vatAmt; tot+=o.totAmt; });
    el.innerHTML = '공급가 <b>'+fmt(sup)+'</b> · 부가세 '+fmt(vat)+' · <b>합계 '+fmt(tot)+'</b> <span style="color:#8a97a4">('+esc(vg)+')</span>';
  });
}
function ktProdOpen(id){
  var r=ktRowById(id); if(!r) return;
  _kt.prodTarget=id; _prodTargetRow=-1; _ppPick=[];
  document.getElementById('saProdPop').classList.add('on');
  var q=document.getElementById('saProdQ'); q.value=r.name||'';       // 읽은 품목명을 검색어로 미리 넣는다
  saProdRender(); saLoadMasters();
  setTimeout(function(){ q.focus(); q.select(); }, 0);
}
function ktVenOpen(gi){
  var g=_kt.groups[gi]; if(!g) return;
  _kt.venTarget=gi; saVenOpen();
  var q=document.getElementById('saVenQ'); q.value=(g.venCd?'':(g.biz||'')); saVenRender();
  setTimeout(function(){ q.focus(); }, 0);
}
function ktSetGroupVen(gi, v){
  var g=_kt.groups[gi]; if(!g||!v) return;
  g.rows.forEach(function(r){ r.venCd=v.vendorCd; r.venNm=v.vendorNm||''; r.biz=v.vendorNm||r.biz;
    if(r.t!=='item') return;
    if(r.st!=='선택' && r.st!=='매칭') ktSuggest(r);          // 거래처가 정해졌으니 그 거래처 매칭코드로 다시 추정
    else ktPriceLookup(r); });                                 // 상품은 그대로, 단가만 그 거래처 최근값으로
  ktRender();
}
/* ── 줄 단위 거래처 바꾸기 (2026-09-05 「어디가 거래처인지 선택 기능」) ──
     품목 줄마다 [거래처 ▾] — 이 글에서 읽은 거래처 묶음 중 하나를 고르면 그 줄이 그 묶음으로 옮겨 간다.
     규칙(기호·바로 위 줄)이 틀리게 붙였을 때 사람이 바로잡는 길. 「다른 거래처 고르기…」는 거래처 팝업(saVenOpen)으로. */
function ktMoveRow(id, key){
  var r=ktRowById(id); if(!r) return;
  if(key==='__pick'){ _kt.venRowTarget=id; saVenOpen(); var q=document.getElementById('saVenQ'); q.value=''; saVenRender(); setTimeout(function(){ q.focus(); },0); ktRender(); return; }
  if(key.indexOf('v:')===0){ ktSetRowVen(id, ktVenByCd(key.slice(2))); return; }     // 「비슷한 거래처」에서 고른 것
  var g=(_kt.groups||[]).filter(function(x){ return x.key===key; })[0]; if(!g) return;
  r.biz=g.biz; r.venCd=g.venCd; r.venNm=g.venNm; if(g.dt && !r.dt) r.dt=g.dt;
  if(r.st!=='선택' && r.st!=='매칭') ktSuggest(r); else ktPriceLookup(r);   // 거래처가 바뀌었으니 매칭·단가를 그 거래처 기준으로
  ktRender();
}
function ktSetRowVen(id, v){   // 거래처 팝업에서 골라 온 것을 이 줄에만
  var r=ktRowById(id); if(!r||!v) return;
  r.venCd=v.vendorCd; r.venNm=v.vendorNm||''; r.biz=v.vendorNm||r.biz;
  if(r.st!=='선택' && r.st!=='매칭') ktSuggest(r); else ktPriceLookup(r);
  ktRender();
}
function ktVenSel(r){   // 줄의 [거래처 ▾] — 이 글의 거래처 묶음 + 직접 고르기
  var cur = r.venCd ? ('c:'+r.venCd) : ('n:'+(r.biz||''));
  var h='<select style="height:24px;border:1px solid var(--sa-bd);border-radius:4px;font-size:12px;max-width:118px;background:#fff'+(r.venCd?'':';border-color:#e0871a')+'" onchange="ktMoveRow('+r.id+',this.value)" title="이 줄의 거래처 — 잘못 붙었으면 여기서 옮기세요">';
  (_kt.groups||[]).forEach(function(g){ h+='<option value="'+esc(g.key)+'"'+(g.key===cur?' selected':'')+'>'+esc(g.venNm||g.biz||'(거래처 없음)')+(g.venCd?'':' (미연결)')+'</option>'; });
  /* 마스터에 연결이 안 된 줄이면 비슷한 거래처를 바로 고를 수 있게 (2026-09-05) — 거래처 이름·원문 낱말로 찾는다 */
  if(!r.venCd){
    var like = ktVenLike((r.biz||'')+' '+(r.raw||''));
    if(like.length){ h+='<optgroup label="비슷한 거래처">'; like.forEach(function(v){ h+='<option value="v:'+esc(v.vendorCd)+'">→ '+esc(v.vendorNm)+'</option>'; }); h+='</optgroup>'; }
  }
  return h+'<option value="__pick">다른 거래처 고르기…</option></select>';
}
function ktEdit(id, k, v){
  var r=ktRowById(id); if(!r) return;
  if(k==='chk'){ r.chk=!!v; ktCnt(); ktSums(); return; }
  if(k==='box'){ r.box=n(v); ktPaintRow(r); return; }        // BOX·EA 는 따로 논다 — 합계 = BOX × 입수 + EA (2026-09-10, saSet 과 동일). r.qty 는 원문 수량 그대로
  if(k==='ea'){ r.ea=n(v); ktPaintRow(r); return; }
  if(k==='unitPrice'){ r.unitPrice=n(v); r.priceEdited=true; r.priceSrc='직접'; ktPaintRow(r); return; }
  r[k]=v;
}
function ktDel(id){ _kt.rows=_kt.rows.filter(function(r){ return r.id!==id; }); ktRender(); }
function ktChkAll(on){ _kt.rows.forEach(function(r){ if(r.t==='item') r.chk=!!on; }); ktRender(); }

/* 거래처 묶음 — 같은 거래처(코드, 없으면 이름)가 이어져 나오면 한 묶음. 첫 줄의 날짜를 묶음 날짜로 */
function ktGroups(){
  var gs=[], map={};
  _kt.rows.forEach(function(r){
    var key = r.venCd ? ('c:'+r.venCd) : ('n:'+(r.biz||''));
    var g = map[key]; if(!g){ g=map[key]={ key:key, biz:r.biz||'', venCd:r.venCd||'', venNm:r.venNm||'', dt:r.dt||'', rows:[], done:'' }; gs.push(g); }
    if(!g.dt && r.dt) g.dt=r.dt;
    g.rows.push(r);
  });
  /* 저장·담기 표시는 묶음이 다시 만들어져도 남아야 한다 — 이전 묶음에서 옮겨 온다 */
  (_kt.groups||[]).forEach(function(o){ gs.forEach(function(g){ if(g.key===o.key && o.done) g.done=o.done; }); });
  return gs;
}
function ktStBadge(r){
  if(!r.prodCd) return '<span class="kt-st no">미연결</span>';
  if(r.st==='매칭') return '<span class="kt-st ok" title="그 거래처 매칭코드와 정확히 같음">매칭</span>';
  if(r.st==='선택') return '<span class="kt-st pk" title="사람이 골랐음">선택</span>';
  return '<span class="kt-st gs" title="이름이 비슷해 추정만 했습니다 — 맞는지 확인'+(r.alt?(' (다른 후보 '+r.alt+')'):'')+'">추정'+(r.alt?('+'+r.alt):'')+'</span>';
}
function ktRender(){
  _kt.groups = ktGroups();
  var b=document.getElementById('ktBody'), h='';
  /* 스크롤 원위치 (2026-09-05) — 다시 그릴 때(거래처 바꾸기·상품 바꾸기·단가 도착) 표가 맨 위·맨 왼쪽으로 튀지 않게, 그리기 전 위치를 기억해 되돌린다 */
  var wrap=b.parentNode && b.parentNode.parentNode, sTop=wrap?wrap.scrollTop:0, sLeft=wrap?wrap.scrollLeft:0;
  if(!_kt.rows.length){ b.innerHTML='<tr><td colspan="16" class="sa-msg">위에 카톡 글을 붙여넣고 [🔍 분류]를 누르세요.</td></tr>'; ktCnt(); return; }
  _kt.groups.forEach(function(g, gi){
    var items=g.rows.filter(function(r){ return r.t==='item'; }), chk=items.filter(function(r){ return r.chk; }), miss=chk.filter(function(r){ return !r.prodCd; });
    /* 품목이 한 줄도 없는 묶음(발신자 이름·인사말 같은 참고 줄만) — 담기·저장 단추 없이 얇은 머리줄만 */
    if(!items.length){
      h += '<tr class="kg"><td colspan="16" style="background:#f1f5f4;border-top-color:#d5e2de"><div class="kgbar"><span style="color:#6b7a89;font-weight:600">📎 참고 줄'+(g.venNm||g.biz?(' — '+esc(g.venNm||g.biz)):' (거래처 없음)')+'</span></div></td></tr>';
    } else
    h += '<tr class="kg"><td colspan="16"><div class="kgbar">'
      +  '<span>🏢 <b>'+(g.venNm ? esc(g.venNm) : (g.biz ? esc(g.biz) : '<span style="color:#a6241c">(거래처 미지정)</span>'))+'</b>'
      +   (g.venCd ? ' <span style="color:#5a6b7a;font-weight:400">['+esc(g.venCd)+']</span>' : ' <span class="kt-st no">거래처 마스터 연결 필요</span>')+'</span>'
      /* 미연결 묶음 — 마스터에 비슷한 이름이 있으면 바로 누를 수 있게 (2026-09-05 「있는 것은 선택하게」) */
      +  (g.venCd ? '' : ktVenLike(g.biz).map(function(v){ return '<button class="sa-btn" style="height:24px;line-height:1;padding:0 8px;font-size:12px;border-color:#e0871a;color:#8a4c0d" onclick="ktSetGroupVen('+gi+', ktVenByCd(\''+esc(v.vendorCd)+'\'))" title="이 거래처로 연결">→ '+esc(v.vendorNm)+'</button>'; }).join(''))
      +  '<button class="sa-btn" style="height:24px;line-height:1;padding:0 8px;font-size:12px" onclick="ktVenOpen('+gi+')" title="이 묶음의 거래처를 마스터에서 고릅니다">거래처</button>'
      +  (g.dt ? '<span style="font-weight:400;color:#37475a">📅 '+esc(g.dt)+'</span>' : '')
      +  '<span style="font-weight:400;color:#37475a">품목 '+items.length+'줄 · 체크 '+chk.length+(miss.length?(' · <b style="color:#a6241c">미연결 '+miss.length+'</b>'):'')+'</span>'
      +  '<span id="ktG'+gi+'" style="font-weight:400;color:#37475a" title="체크된 줄의 금액 — 이 거래처 부가세 설정으로 계산. 이대로 전표에 저장됩니다"></span>'
      +  (g.done ? '<span class="kt-done">'+esc(g.done)+'</span>' : '')
      /* [→ 판매등록으로] = 줄 오른쪽 끝 (2026-09-05 「원위치(우측 끝)」). 줄(kgbar)의 폭을 ktRender 가 표의 <보이는 폭>으로 고정해 두므로
         스크롤 없이도 늘 오른쪽 끝에 보인다. 직접 저장 단추는 뺐다 — 저장은 판매등록 [💾 저장] 한 곳 */
      +  '<span style="margin-left:auto;display:flex;gap:6px">'
      +    '<button class="sa-btn teal" style="height:24px;line-height:1;padding:0 10px;font-size:12px" onclick="ktApply('+gi+')" title="체크된 품목을 왼쪽 판매등록 명세에 넣습니다 — 거기서 확인·수정한 뒤 판매등록 [저장]">→ 판매등록으로</button>'
      +  '</span></div></td></tr>';
    var no=0;   // # = 이 거래처 묶음 안의 품목 순번(전표 명세 줄 순서와 같다). 참고·문장 줄은 번호 없음 (2026-09-05 「# 숫자 표시는」)
    g.rows.forEach(function(r){
      if(r.t==='biz'){ if(r.hint) h+='<tr class="ke"><td></td><td></td><td>'+esc(r.dt)+'</td><td colspan="13" style="white-space:normal">'+esc(r.raw)+' <span style="color:#a6241c">— '+esc(r.hint)+'</span></td></tr>'; return; }
      if(r.t==='note'){ h+='<tr class="kn"><td></td><td></td><td>'+esc(r.dt)+'</td><td colspan="12" style="white-space:normal">📝 <b>문장형 지시</b> — 수량으로 넣지 않았습니다. 필요하면 아래 후보를 체크하거나 명세에서 직접 고치세요.<br><span style="color:#37475a">'+esc(r.raw)+'</span></td><td><span style="cursor:pointer;color:#c0392b" onclick="ktDel('+r.id+')">✖</span></td></tr>'; return; }
      if(r.t==='etc'){ h+='<tr class="ke"><td></td><td></td><td>'+esc(r.dt)+'</td><td colspan="12" style="white-space:normal">'+(r.kind?('<b>'+esc(r.kind)+'</b> · '):'')+esc(r.raw)+'</td><td><span style="cursor:pointer;color:#c0392b" onclick="ktDel('+r.id+')">✖</span></td></tr>'; return; }
      h += '<tr class="ki'+(r.ex?' kx':'')+'">'      /* ki = 품목 줄(앞 7칸 고정 스크롤 대상) */
        + '<td><input type="checkbox" '+(r.chk?'checked':'')+' onchange="ktEdit('+r.id+',\'chk\',this.checked)"></td>'
        + '<td style="color:#8a97a4">'+(++no)+'</td><td>'+esc(r.dt)+'</td>'
        + '<td>'+ktVenSel(r)+'</td>'
        + '<td class="raw" title="'+esc(r.raw)+'">'+esc(r.raw)+'</td>'
        + '<td title="'+esc(r.name)+'">'+esc(r.name)+'</td>'
        + '<td><span class="kt-prod" onclick="ktProdOpen('+r.id+')" title="눌러서 상품 선택 팝업 — 읽은 품목명이 검색어로 들어갑니다">'
        +   (r.prodCd ? ('<b>'+esc(r.prodCd)+'</b> '+esc(r.prodNm)) : '<span style="color:#a6241c">상품 고르기…</span>')+'</span>'
        +   (r.extCd ? ' <span style="font-size:11px;color:#274b8f" title="거래처 매칭코드">🔖'+esc(r.extCd)+'</span>' : '')+'</td>'
        + '<td>'+ktStBadge(r)+'</td>'
        /* 판매등록 명세와 같은 칸 — 규격 · BOX · EA · 단가 · 금액. 여기 값이 그대로 전표에 들어간다 */
        + '<td style="color:#5a6b7a;font-size:11.5px" title="'+esc(r.spec||'')+'">'+(r.prodCd?('['+n(r.packQty||1)+'] '+esc(r.spec||'')):'')+'</td>'
        + '<td><input type="number" style="width:50px;text-align:right" value="'+n(r.box)+'" oninput="ktEdit('+r.id+',\'box\',this.value)" title="원문 : '+n(r.qty)+' '+esc(r.unit)+'"></td>'
        + '<td><input type="number" id="ktE'+r.id+'" style="width:50px;text-align:right" value="'+n(r.ea)+'" oninput="ktEdit('+r.id+',\'ea\',this.value)"></td>'
        + '<td><input type="text" id="ktP'+r.id+'" style="width:72px;text-align:right" value="'+fmtP(r.unitPrice)+'" oninput="ktEdit('+r.id+',\'unitPrice\',this.value)" title="'+(r.priceSrc==='최근'?'그 거래처 최근 판매단가':(r.priceSrc==='마스터'?'상품마스터 판매가':'직접 입력'))+'"></td>'
        + '<td id="ktA'+r.id+'" style="text-align:right;font-weight:700">'+fmt(ktAmt(r))+'</td>'
        + '<td style="text-align:center">'+(r.set?'✔':'')+'</td>'
        + '<td><input type="text" style="width:100%;min-width:140px" value="'+esc(r.note||'')+'" oninput="ktEdit('+r.id+',\'note\',this.value)"></td>'
        + '<td><span style="cursor:pointer;color:#c0392b" onclick="ktDel('+r.id+')">✖</span></td></tr>';
    });
  });
  b.innerHTML=h; ktCnt(); ktSums();
  /* 날짜가 하나도 없으면 날짜 칸 숨김 (「공간 축소」). 참고·문장 줄의 colspan 도 한 칸 줄여 폭을 맞춘다 */
  var tb=b.parentNode; if(tb && tb.classList){ var hasDt=_kt.rows.some(function(r){ return !!r.dt; }); tb.classList.toggle('nodt', !hasDt);
    if(!hasDt) Array.prototype.forEach.call(b.querySelectorAll('td[colspan]'), function(td){ var c=parseInt(td.getAttribute('colspan'),10); if(c>1 && !td.parentNode.classList.contains('kg')) td.setAttribute('colspan', c-1); }); }
  /* 거래처 줄(sticky)의 폭을 표의 보이는 폭에 맞춘다 — 길면 두 줄로 접혀 [→ 판매등록으로]·금액이 스크롤 없이 다 보인다 (2026-09-05) */
  if(wrap && wrap.clientWidth){ var mw=(wrap.clientWidth-28)+'px'; Array.prototype.forEach.call(b.querySelectorAll('.kgbar'), function(el){ el.style.width=mw; el.style.maxWidth=mw; }); }   // 폭 = 보이는 폭 → margin-left:auto 인 단추가 오른쪽 끝에
  if(wrap){ wrap.scrollTop=sTop; wrap.scrollLeft=sLeft; }
}
function ktCnt(){
  var it=_kt.rows.filter(function(r){ return r.t==='item'; }), chk=it.filter(function(r){ return r.chk; }), ok=chk.filter(function(r){ return r.prodCd; });
  var notes=_kt.rows.filter(function(r){ return r.t==='note'; }).length;
  document.getElementById('ktCnt').textContent = _kt.rows.length ? ((_kt.part?'[선택 부분만] ':'')+'거래처 '+_kt.groups.length+' · 품목 '+it.length+'줄 · 체크 '+chk.length+' (연결 '+ok.length+' / 미연결 '+(chk.length-ok.length)+')'+(notes?(' · 문장 '+notes):'')) : '';
  var all=document.getElementById('ktChkAll'); if(all) all.checked = it.length>0 && chk.length===it.length;
}

/* ── 카톡 줄 → 명세 행 ── 판매등록 규칙 그대로 : 합계 = BOX × 입수 + EA (2026-09-10 — 종전 「BOX n → EA n, 입수 환산 안 함」 폐기). 원문은 비고에 남긴다 */
function ktToRow(r){
  var o=emptyRow();
  o.prodSeq=r.prodSeq; o.prodCd=r.prodCd; o.prodNm=saNmFor(r.prodCd, r.prodNm); o.spec=r.spec||''; o.packQty=r.packQty||1; o.taxGb=r.taxGb||'과세';
  o.unitPrice=n(r.unitPrice);                                  // 그리드에 보이는 단가 그대로(최근단가·마스터·직접입력)
  if(r.extCd){ o.extCd=r.extCd; o.extNm=r.extNm||''; if(r.extNm) o.prodNm=r.extNm; }
  o.boxQty=n(r.box); o.eaQty=n(r.ea);                         // 그리드의 BOX·EA 그대로
  if(!o.boxQty && !o.eaQty) o.eaQty=1;                        // 둘 다 비었을 때만 EA 1 (종전 「EA 0 이면 1」은 BOX 줄에 1개를 더 얹게 된다)
  o.remark=('카톡 '+(r.raw||'')+(r.set?' [세트]':'')+(r.note&&!r.ex?(' · '+r.note):'')).slice(0,200);
  return o;
}
/* 거래처 부가세 설정으로 줄 금액 계산 — saCalcRow 는 화면의 거래처(_venVat)를 보므로, 다른 거래처 전표를 바로 저장할 때는 이걸 쓴다 */
function ktCalcRow(o, vg){
  o.dcAmt=Math.round(n(o.dcAmt))||0;   // 할인은 원 단위 정수 (2026-11-09 — saCalcRow 와 같다)
  o.qty=n(o.boxQty)*(n(o.packQty)||1)+n(o.eaQty); o.amt=Math.round(o.qty*n(o.unitPrice))-n(o.dcAmt);   // 합계 = BOX × 입수 + EA (saCalcRow 와 같은 식)
  var tax=(o.taxGb!=='면세')&&((vg||VAT_DEF)!=='면세');
  if(!tax){ o.supplyAmt=o.amt; o.vatAmt=0; }
  else if(vg==='포함'){ o.supplyAmt=Math.round(o.amt/1.1); o.vatAmt=o.amt-o.supplyAmt; }
  else { o.supplyAmt=o.amt; o.vatAmt=Math.round(o.amt*0.1); }
  o.totAmt=o.supplyAmt+o.vatAmt;
}
function ktReady(g){   // 담기·저장 전 점검 — 거래처·체크·연결. 문제면 메시지, 아니면 줄 배열
  if(!g.venCd){ swErr('<b>'+esc(g.biz||'이 묶음')+'</b>의 <b>거래처</b>가 마스터에 연결되지 않았습니다.<br>거래처 줄의 [거래처]로 골라 주세요.'); return null; }
  var items=g.rows.filter(function(r){ return r.t==='item' && r.chk; });
  if(!items.length){ swErr('담을 줄을 체크하세요.'); return null; }
  var miss=items.filter(function(r){ return !r.prodCd; });
  if(miss.length){ swErr('<b>상품이 연결되지 않은 줄 '+miss.length+'개</b>가 있습니다.<br>상품 칸을 눌러 고르거나 체크를 해제하세요.'); return null; }
  return items;
}
/* [→ 담기] — 위 명세 그리드로. 거래처를 그 묶음 거래처로 바꾸고, 채워진 줄 뒤에 이어 붙인다. 저장은 사람이 [저장]으로 */
function ktApply(gi){
  var g=_kt.groups[gi]; if(!g) return; var items=ktReady(g); if(!items) return;
  var filled=_rows.filter(function(o){ return o.prodCd; }), curVen=document.getElementById('saVenNm').dataset.cd||'';
  var go=function(){
    if(_cur) saNew();                                                        // 수정 중인 전표에 섞지 않는다
    if(curVen!==g.venCd) saVenPick(g.venCd);
    if(g.dt){ document.getElementById('saDt').value=g.dt; saNextNo(); }
    /* 카톡 원문을 판매메모에 넣어 둔다 — 저장하면 전표 REMARK 에 남는다(한 줄 입력칸이라 줄바꿈은 ' / ' 로) */
    var rm=document.getElementById('saRemark'); rm.value=((rm.value?rm.value+' | ':'')+ktRawOf(g, g.dt).replace(/\n/g,' / ')).slice(0,500);
    _rows=_rows.filter(function(o){ return o.prodCd; });
    var added=[];
    items.forEach(function(r){ var o=ktToRow(r); saCalcRow(o); _rows.push(o); added.push(o); });
    saTail(); _pShown=_rows.length; saRender(); saCalc();
    /* 단가는 그리드에 보이던 값 그대로 — 여기서 다시 최근단가를 덮지 않는다(사람이 고친 값이 날아간다) */
    g.done='판매등록에 담김 '+items.length+'줄'; ktRender();
    /* 창은 닫지 않는다 (2026-09-05 「닫기를 눌러야 닫히게」) — 판매등록 명세를 확인해 저장하고, 다음 거래처를 이어서 넘긴다 */
    swOk('<b>'+esc(g.venNm||g.biz)+'</b> 품목 '+items.length+'줄을 명세에 담았습니다.<br><span style="font-size:12.5px;color:#3d4d5c">수량·단가를 확인한 뒤 [💾 저장]을 누르세요.</span>');
  };
  if(filled.length && !_cur && curVen && curVen!==g.venCd){
    swConfirm('명세에 <b>'+curVen+'</b> 거래처 줄 '+filled.length+'개가 있습니다.<br>거래처가 <b>'+esc(g.venNm)+'</b>로 바뀌고 그 뒤에 이어 담습니다. 계속할까요?', null, '담기').then(function(ok){ if(ok) go(); });
  } else go();
}
/* [💾 저장] — 그 거래처 전표를 바로 저장(일괄등록 saBatchApply 와 같은 순서 : 최근단가 → 전표번호 → salesTrxSave). 명세 그리드는 건드리지 않는다 */
function ktSaveGroup(gi){
  var g=_kt.groups[gi]; if(!g) return; var items=ktReady(g); if(!items) return;
  var v=_vendors.filter(function(x){ return String(x.vendorCd)===String(g.venCd); })[0]||{};
  var dt=g.dt||document.getElementById('saDt').value||today();
  var pv=ktPreview(g, items, v);
  swConfirm('<b>'+esc(g.venNm||g.biz)+'</b> 전표 1장 — 품목 '+items.length+'줄을 <b>'+esc(dt)+'</b> 로 바로 저장할까요?'
    + '<br><span style="font-size:12.5px;color:#3d4d5c">'+pv+'<br>그리드에 보이는 BOX·EA·단가 그대로 들어갑니다. 저장 뒤 하단 목록에서 고칠 수 있습니다.</span>', null, '저장')
  .then(function(ok){ if(!ok) return; return ktSaveOne(g, items, dt, v).then(function(made){
      swOk(made+'<br><span style="font-size:12.5px;color:#3d4d5c">하단 전표 목록에서 확인·수정할 수 있습니다.</span>'); ktRender(); saLoad();
      if((document.getElementById('saVenNm').dataset.cd||'')===g.venCd) saVenBal(g.venCd);
    }).catch(function(e){ swErr('저장에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); saLoad(); }); });
}
/* 그 거래처 묶음의 카톡 원문 — 전표 메모(REMARK, 500자)에 그대로 남긴다. 머리 한 줄 + 읽은 줄 전부 */
function ktRawOf(g, dt){
  var head='[카톡 주문'+(dt?(' '+dt):'')+(g.venNm?(' · '+g.venNm):'')+']';
  return (head+'\n'+g.rows.map(function(r){ return r.raw||''; }).filter(Boolean).join('\n')).slice(0,500);
}
/* 확인창에 보여 줄 금액 요약 — 그리드와 같은 계산(ktToRow → ktCalcRow) */
function ktPreview(g, items, v){
  var vg=(v&&v.vatGb)||VAT_DEF, sup=0, vat=0, tot=0;
  items.forEach(function(r){ var o=ktToRow(r); ktCalcRow(o, vg); sup+=o.supplyAmt; vat+=o.vatAmt; tot+=o.totAmt; });
  return '공급가 '+fmt(sup)+' · 부가세 '+fmt(vat)+' ('+esc(vg)+') · <b>합계 '+fmt(tot)+'</b>';
}
function ktSaveOne(g, items, dt, v){
  /* 단가는 그리드에 보이는 값 그대로(최근단가는 분류 때 이미 받아 뒀다) — 여기서 다시 조회해 덮지 않는다 */
  var rows=items.map(ktToRow), vg=v.vatGb||VAT_DEF;
  rows.forEach(function(o){ ktCalcRow(o, vg); });
  return post('/mangr/salesTrxNextNo.do','saleDt='+encodeURIComponent(dt)).then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||'0001'; }).catch(function(){ return '0001'; })
  .then(function(no){
    var t={box:0,ea:0,qty:0,sup:0,vat:0,tot:0};
    rows.forEach(function(o){ t.box+=n(o.boxQty); t.ea+=n(o.eaQty); t.qty+=n(o.qty); t.sup+=n(o.supplyAmt); t.vat+=n(o.vatAmt); t.tot+=n(o.totAmt); });
    var dto={ saleSeq:null, saleDt:dt, dlvDt:dt, saleNo:no, custCd:g.venCd, custNm:g.venNm||g.biz,
              mgrCd:v.mgrCd||'', mgrNm:v.mgrNm||'', whCd:saWhCd(), whNm:saWhNmTxt(),
              totBoxQty:t.box, totEaQty:t.ea, totQty:t.qty, supplyAmt:t.sup, vatAmt:t.vat, totAmt:t.tot, dcAmt:0,
              payGb:document.getElementById('saPayGb').value||'외상', payAmt:0, taxGb:'과세',
              /* ★카톡 원문을 전표 메모(REMARK nvarchar(500))에 그대로 남긴다 (2026-09-05 「카톡원본도 저장가능하게」) —
                   그 거래처 묶음의 줄 전부(거래처 줄·품목·문장·참고). 500자를 넘으면 뒤가 잘린다(명세 줄 비고에도 줄마다 원문이 있다) */
              remark:ktRawOf(g, dt), items:rows };
    return post('/mangr/salesTrxSave.do', dto, true).then(function(r){ return r.text().then(function(t2){ if(!r.ok) throw new Error(t2);
      g.done='저장됨 · '+dt+' 전표 '+no; return '<b>'+esc(g.venNm||g.biz)+'</b> '+dt+' · 전표 '+no+' ('+rows.length+'줄) 저장했습니다.'; }); });
  });
}
/* [💾 전체 저장] — 거래처 묶음마다 전표 한 장씩. 거래처 미연결·미연결 상품이 있는 묶음은 건너뛰고 알린다 */
function ktSaveAll(){
  var todo=[], skip=[];
  _kt.groups.forEach(function(g){
    var items=g.rows.filter(function(r){ return r.t==='item' && r.chk; }); if(!items.length) return;
    if(/^저장됨/.test(g.done||'')){ skip.push(esc(g.venNm||g.biz)+' — 이미 저장됨'); return; }
    if(!g.venCd){ skip.push(esc(g.biz||'(거래처 미지정)')+' — 거래처 미연결'); return; }
    var miss=items.filter(function(r){ return !r.prodCd; }).length; if(miss){ skip.push(esc(g.venNm)+' — 상품 미연결 '+miss+'줄'); return; }
    todo.push({ g:g, items:items, v:(_vendors.filter(function(x){ return String(x.vendorCd)===String(g.venCd); })[0]||{}), dt:(g.dt||document.getElementById('saDt').value||today()) });
  });
  if(!todo.length){ swErr('저장할 묶음이 없습니다.'+(skip.length?('<br><span style="font-size:12.5px;color:#3d4d5c">'+skip.join('<br>')+'</span>'):'')); return; }
  var brk=todo.map(function(x){ return esc(x.g.venNm)+' '+x.dt+' '+x.items.length+'줄 — '+ktPreview(x.g, x.items, x.v); }).join('<br>');
  swConfirm('<b>거래처별 전표 '+todo.length+'장</b>을 바로 저장할까요?<br><span style="font-size:12.5px;color:#3d4d5c">'+brk+'<br>그리드에 보이는 BOX·EA·단가 그대로 들어갑니다.</span>'
    + (skip.length?('<br><span style="font-size:12.5px;color:#c0392b">건너뜀 : '+skip.join(' · ')+'</span>'):''), null, '전체 저장')
  .then(function(ok){ if(!ok) return; var made=[];
    function one(k){ if(k>=todo.length) return Promise.resolve(); var x=todo[k];
      return ktSaveOne(x.g, x.items, x.dt, x.v).then(function(m){ made.push(m); return one(k+1); }); }
    return one(0).then(function(){ ktRender(); saLoad(); swOk('전표 '+made.length+'장을 저장했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+made.join('<br>')+'</span>'); })
      .catch(function(e){ ktRender(); saLoad(); swErr('저장 중 오류가 났습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'<br>이미 저장된 전표 : '+(made.length?made.join(', '):'없음')+'</span>'); }); });
}
/* [📥 엑셀 출력] — 분류 결과 전 줄(문장·기타 포함). 택배출고관리(poLoadStyleXlsx)와 같은 방식으로 스타일 지원 xlsx 를 그때 읽는다 */
var _ktXlsx=null;
function ktLoadXlsx(cb){
  if(_ktXlsx){ cb(_ktXlsx); return; }
  var srcs=[ CTX+'/assets/vendor/xlsx-js-style/xlsx.bundle.js', 'https://cdn.jsdelivr.net/npm/xlsx-js-style@1.2.0/dist/xlsx.bundle.js' ], prev=window.XLSX, i=0;
  (function next(){ if(i>=srcs.length){ window.XLSX=prev; cb(null); return; }
    var s=document.createElement('script'); s.src=srcs[i++];
    s.onload=function(){ _ktXlsx=window.XLSX; window.XLSX=prev; cb(_ktXlsx); }; s.onerror=function(){ window.XLSX=prev; next(); };
    document.head.appendChild(s); })();
}
function ktExcel(){
  if(!_kt.rows.length){ swAlert('먼저 카톡 글을 붙여넣고 [🔍 분류]를 누르세요.'); return; }
  ktLoadXlsx(function(X){
    if(!X){ swErr('엑셀 모듈을 불러오지 못했습니다.'); return; }
    var head=['날짜','거래처','거래처코드','구분','카톡 원문','읽은 품목','원문 수량','단위','우리 상품코드','우리 품명','규격','입수','상태','BOX','EA','단가','금액','세트','비고','담기'];
    var aoa=[head], kinds={item:'품목',note:'문장형 지시',etc:'기타',biz:'거래처'};
    _kt.rows.forEach(function(r){
      if(r.t==='biz') return;
      var it = r.t==='item';
      aoa.push([ r.dt||'', r.venNm||r.biz||'', r.venCd||'', (it&&r.ex)?'예시 후보':(kinds[r.t]||r.t), r.raw||'',
                 it?(r.name||''):'', it?n(r.qty):'', it?(r.unit||''):'', it?(r.prodCd||''):'', it?(r.prodNm||''):'', it?(r.spec||''):'', (it&&r.prodCd)?n(r.packQty||1):'',
                 it?(r.prodCd?(r.st==='매칭'?'매칭':(r.st==='선택'?'선택':'추정')):'미연결'):'',
                 it?n(r.box):'', it?n(r.ea):'', it?n(r.unitPrice):'', it?ktAmt(r):'', (it&&r.set)?'✔':'', r.note||(r.kind||''), (it&&r.chk)?'✔':'' ]);
    });
    var ws=X.utils.aoa_to_sheet(aoa);
    ws['!cols']=[{wch:11},{wch:16},{wch:10},{wch:10},{wch:38},{wch:18},{wch:8},{wch:6},{wch:14},{wch:30},{wch:14},{wch:6},{wch:8},{wch:7},{wch:7},{wch:10},{wch:12},{wch:5},{wch:32},{wch:6}];
    ws['!freeze']={ xSplit:0, ySplit:1, topLeftCell:'A2', activePane:'bottomLeft', state:'frozen' };
    var hs={ font:{bold:true,color:{rgb:'FFFFFF'},sz:11}, fill:{fgColor:{rgb:'137A6C'}}, alignment:{horizontal:'center',vertical:'center'} };
    head.forEach(function(_,c){ var a=X.utils.encode_cell({r:0,c:c}); if(ws[a]) ws[a].s=hs; });
    for(var r=1;r<aoa.length;r++){ var kind=aoa[r][3], bg=(kind==='문장형 지시')?'FFF8E6':(kind==='기타'?'F7F8FA':(kind==='예시 후보'?'F4F4F4':null));
      if(bg) for(var c=0;c<head.length;c++){ var a2=X.utils.encode_cell({r:r,c:c}); if(ws[a2]) ws[a2].s={ fill:{fgColor:{rgb:bg}} }; }
      [6,13,14,15,16].forEach(function(c){ var qa=X.utils.encode_cell({r:r,c:c}); if(ws[qa] && typeof ws[qa].v==='number') ws[qa].z='#,##0'; }); }
    var wb=X.utils.book_new(); X.utils.book_append_sheet(wb, ws, '카톡주문 분류');
    var fn='카톡주문_분류_'+today().replace(/-/g,'')+'.xlsx'; X.writeFile(wb, fn);
    swOk('<b>'+esc(fn)+'</b><br>엑셀 파일을 내려받았습니다.');
  });
}

/* ══════════════════════════════════════════════════════════════════════════
   📥 엑셀 업로드 — 구전산 매출 엑셀 → 판매전표 (2026-11-06 「구전산 매출엑셀자료를 판매등록에서 엑셀업로드 저장 기능구현」)
   함수 접두사 xu* · 상태 _xu
   · 양식 = 첫 줄 머리글(D:/코네트/판매내역_판매등록양식.xlsx 꼴). 머리글 이름으로 칸을 찾는다 —
       필수 : 판매일자 · 거래처(코드 또는 이름) · 상품코드 · BOX/EA(또는 합계수량) · 단가(「단가(입력용)」이 있으면 그것)
       선택 : 부가세구분 · 합계수량(캡처) · DC · 공급가 · 부가세 · 판매금액 · 서비스 · 비고. 시트는 그 머리글이 있는 첫 시트.
   · 전표 = 판매일자 + 거래처 한 장, 줄 = 명세(엑셀 줄 차례 그대로 ROW_NO).
   · 거래처 = 거래처코드 → 마스터, 없으면 이름(거래처명·전체이름·별칭, 띄어쓰기 무시) 정확히 하나. 상품 = 상품마스터 코드 →
       매칭코드(TBL_EXT_ITEM_MST, 서브코드는 주코드로 — 「매칭」 배지). 못 맞춘 것은 빨갛게 — 칸을 누르면 기존 거래처 팝업(saVenOpen)·
       상품 팝업(saProdOpen 과 같은 창)으로 고른다(_xu.venTarget / _xu.prodTarget — 카톡 주문 창과 같은 수법). 같은 이름·같은 코드 줄에 함께 적용.
   · 수량 = 판매등록 현행(합계 = BOX × 우리 입수 + EA). ★엑셀의 합계수량(캡처 = 옛 전산 합계)과 어긋나면 우리 입수가 다른 품목이라
       BOX 대신 EA 로 넣어 수량을 맞춘다(「입수 → EA」 표시 — 양식 설명 시트의 규칙).
   · 금액 = 엑셀에 공급가·부가세·판매금액이 있으면 <그대로 저장>(기본 켬 — 옛 전산과 1원도 안 어긋나게. 우리 셈은 부가세 반올림이라
       38줄에서 1원 많아진다는 것이 양식 설명). 끄면 ktCalcRow(거래처 부가세 구분 — 엑셀 부가세구분 칸이 있으면 그 값 우선)로 다시 센다.
   · 저장 = 기존 경로 그대로(salesTrxNextNo → salesTrxSave, 카톡 ktSaveOne 과 같은 payload) 전표마다 차례로 — 서버 무변경.
       같은 판매일자·거래처 전표가 이미 있으면(salesTrxList 로 미리 본다) 「이미 전표 n장」 표시 + 체크를 끈다(= 건너뛰기).
       다시 체크하면 추가로 저장 — 저장 전에 한 번 묻는다. 결과 = 성공 n장 · 실패 n장(사유 — 한 장이 실패해도 다음 장을 계속 저장).
   · 전표 메모 = 「[엑셀 업로드 파일명]」 · 줄 비고 = 엑셀 비고. 마감 확정된 달은 saClosedAsk 로 묻는다(저장과 같은 규칙).
   ══════════════════════════════════════════════════════════════════════════ */
var _xu = { file:'', rows:[], groups:[], seq:0, venTarget:null, prodTarget:null, dup:null, busy:false, open:{}, chk:{}, miss:[] };
function xuUseX(){ var e=document.getElementById('xuAmtX'); return !e || e.checked; }
function xuOpen(){
  var pop=document.getElementById('saXuPop'); pop.classList.add('on');
  setTimeout(function(){ var r=pop.getBoundingClientRect(); if(r.left>window.innerWidth-200 || r.top>window.innerHeight-100){ pop.style.left='18vw'; pop.style.top='3vh'; } }, 0);
  saLoadMasters();                     // 상품·거래처·매칭코드를 새로 읽는다(다른 화면에서 등록한 것 반영)
}
function xuClose(){ document.getElementById('saXuPop').classList.remove('on'); _xu.venTarget=null; _xu.prodTarget=null; }
/* 떠 있는 창 끌어 옮기기 — 카톡 주문 창(ktDrag)과 같은 수법. 머리줄(xuHd)을 잡고 끌면 위치가 바뀌고 localStorage 에 남는다 */
(function xuDrag(){
  var hd=document.getElementById('xuHd'), pop=document.getElementById('saXuPop'); if(!hd||!pop||!hd.addEventListener) return;
  var sx=0, sy=0, ox=0, oy=0, on=false;
  hd.addEventListener('mousedown', function(e){
    if(e.button!==0 || e.target.closest('button,.sa-btn,input,select')) return;
    var r=pop.getBoundingClientRect(); sx=e.clientX; sy=e.clientY; ox=r.left; oy=r.top; on=true; e.preventDefault();
  });
  document.addEventListener('mousemove', function(e){ if(!on) return;
    var x=Math.max(0, Math.min(window.innerWidth-120, ox+e.clientX-sx)), y=Math.max(0, Math.min(window.innerHeight-60, oy+e.clientY-sy));
    pop.style.left=x+'px'; pop.style.top=y+'px'; });
  document.addEventListener('mouseup', function(){ if(!on) return; on=false;
    try{ localStorage.setItem('konetXuPos', JSON.stringify({l:pop.style.left, t:pop.style.top})); }catch(e){} });
  try{ var p=JSON.parse(localStorage.getItem('konetXuPos')||'null'); if(p&&p.l){ pop.style.left=p.l; pop.style.top=p.t; } }catch(e){}
})();
/* 파일 → 엑셀 모듈(카톡 창과 같은 ktLoadXlsx) → 파싱 */
function xuFileChg(inp){
  var f=inp.files && inp.files[0]; if(!f) return;
  var nm=f.name; inp.value='';
  document.getElementById('xuFileNm').textContent='읽는 중… '+nm;
  var rd=new FileReader();
  rd.onload=function(ev){
    ktLoadXlsx(function(X){
      if(!X){ swErr('엑셀 모듈을 불러오지 못했습니다.'); document.getElementById('xuFileNm').textContent=''; return; }
      var wb; try{ wb=X.read(new Uint8Array(ev.target.result), {type:'array', cellDates:true}); }
      catch(e){ swErr('엑셀 파일을 읽지 못했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); document.getElementById('xuFileNm').textContent=''; return; }
      var res=xuParse(X, wb, nm);
      if(res.err){ swErr(res.err); document.getElementById('xuFileNm').textContent=''; return; }
      document.getElementById('xuFileNm').textContent=nm+' · '+esc(res.sheet)+' 시트 '+_xu.rows.length+'줄';
      xuRegroup(); xuDupLoad();
      if(window._toast) _toast('엑셀 '+_xu.rows.length+'줄을 '+_xu.groups.length+'장 전표로 읽었습니다 — 아직 저장되지 않았습니다. 표를 확인한 뒤 [💾 선택 전표 저장]을 누르세요.','info');
    });
  };
  rd.onerror=function(){ swErr('파일을 읽지 못했습니다.'); };
  rd.readAsArrayBuffer(f);
}
function xuNorm(h){ return String(h==null?'':h).replace(/\s+/g,'').toUpperCase(); }
/* 머리글 → 칸 번호. 「단가(입력용)」·「합계수량(우리 입수 적용)」 처럼 양식이 두 벌 준 칸은 입력용을 먼저 집는다 */
function xuCols(hdr){
  var hs=hdr.map(xuNorm), c={};
  function find(fn){ for(var i=0;i<hs.length;i++){ if(hs[i] && fn(hs[i], i)) return i; } return -1; }
  function pick(){ for(var k=0;k<arguments.length;k++){ var i=find(arguments[k]); if(i>=0) return i; } return -1; }
  c.dt    = pick(function(h){ return h==='판매일자'; }, function(h){ return h.indexOf('일자')>=0 && !/납품|배송|등록/.test(h); }, function(h){ return h==='날짜'; });
  c.venCd = find(function(h){ return h.indexOf('거래처코드')>=0; });
  c.venNm = pick(function(h){ return h.indexOf('거래처명')>=0; }, function(h){ return h==='거래처'; });
  c.vat   = find(function(h){ return h.indexOf('부가세구분')>=0; });
  c.cd    = find(function(h){ return /^(상품|품목)코드/.test(h); });
  c.nm    = find(function(h){ return /^(상품명|품명|품목명)/.test(h); });
  c.spec  = find(function(h){ return /^규격/.test(h); });
  c.box   = find(function(h){ return /^BOX/.test(h); });
  c.ea    = find(function(h){ return /^EA/.test(h); });
  c.qty   = pick(function(h){ return h.indexOf('합계수량(우리')>=0; }, function(h){ return /^합계수량/.test(h) && h.indexOf('캡처')<0; }, function(h){ return h==='수량'; });
  c.qtyCap= pick(function(h){ return h.indexOf('합계수량(캡처')>=0; }, function(h){ return /^합계수량/.test(h) && h.indexOf('우리')<0 && h.indexOf('캡처')<0; });
  if(c.qtyCap===c.qty) c.qtyCap=-1;
  c.price = pick(function(h){ return /^단가\(입력/.test(h); }, function(h){ return /^단가/.test(h); });
  c.dc    = pick(function(h){ return h==='DC'; }, function(h){ return /^할인/.test(h); });
  c.sup   = find(function(h){ return /^공급가/.test(h); });
  c.vatAmt= find(function(h){ return /^부가세/.test(h) && h.indexOf('구분')<0; });
  c.tot   = pick(function(h){ return /^판매금액/.test(h); }, function(h){ return /^합계금액/.test(h); });
  c.svc   = find(function(h){ return /^서비스/.test(h); });
  c.rmk   = find(function(h){ return /^비고/.test(h); });
  var miss=[];
  if(c.dt<0) miss.push('판매일자'); if(c.venCd<0 && c.venNm<0) miss.push('거래처코드 또는 거래처명'); if(c.cd<0) miss.push('상품코드');
  if(c.box<0 && c.ea<0 && c.qty<0) miss.push('BOX/EA 또는 합계수량'); if(c.price<0) miss.push('단가');
  c.miss=miss; return c;
}
/* 엑셀 날짜 → 'YYYY-MM-DD' (Date · 시리얼 · 글자 모두). 못 읽으면 '' */
function xuDate(v){
  if(v==null || v==='') return '';
  if(v instanceof Date || Object.prototype.toString.call(v)==='[object Date]'){ if(isNaN(v.getTime())) return ''; return v.getFullYear()+'-'+('0'+(v.getMonth()+1)).slice(-2)+'-'+('0'+v.getDate()).slice(-2); }
  if(typeof v==='number'){ if(v>19000000 && v<30000000){ var s0=String(v); return s0.slice(0,4)+'-'+s0.slice(4,6)+'-'+s0.slice(6,8); }
    var d=new Date(Date.UTC(1899,11,30)+Math.round(v)*86400000); return d.getUTCFullYear()+'-'+('0'+(d.getUTCMonth()+1)).slice(-2)+'-'+('0'+d.getUTCDate()).slice(-2); }
  var s=String(v).trim(), m=s.match(/^(\d{4})[-./년\s]*(\d{1,2})[-./월\s]*(\d{1,2})/);
  if(m) return m[1]+'-'+('0'+m[2]).slice(-2)+'-'+('0'+m[3]).slice(-2);
  if(/^\d{8}$/.test(s)) return s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8);
  return '';
}
function xuNum(v){ if(v==null || v==='') return null; var x=Number(String(v).replace(/,/g,'').trim()); return isFinite(x)?x:null; }
function xuStr(v){ return v==null ? '' : String(v).trim(); }
/* 워크북 → _xu.rows. 머리글 줄은 앞 8줄 안에서 「일자」+「코드」 가 함께 있는 줄 */
function xuParse(X, wb, fname){
  var sheet=null, rows=null, h=-1;
  for(var si=0; si<wb.SheetNames.length && !sheet; si++){
    var ws=wb.Sheets[wb.SheetNames[si]]; if(!ws || !ws['!ref']) continue;
    var aoa=X.utils.sheet_to_json(ws, {header:1, raw:true, defval:null});
    for(var i=0;i<Math.min(8,aoa.length);i++){ var hs=(aoa[i]||[]).map(xuNorm).join('|'); if(hs.indexOf('일자')>=0 && hs.indexOf('코드')>=0){ sheet=wb.SheetNames[si]; rows=aoa; h=i; break; } }
  }
  if(!sheet) return { err:'<b>판매등록 양식</b>이 아닙니다.<br><span style="font-size:12.5px;color:#3d4d5c">첫 줄에 판매일자·거래처·상품코드·BOX/EA·단가 머리글이 있는 시트가 없습니다.</span>' };
  var c=xuCols(rows[h]);
  if(c.miss.length) return { err:'양식에 <b>없는 칸</b>이 있습니다 : '+esc(c.miss.join(' · '))+'<br><span style="font-size:12.5px;color:#3d4d5c">시트 「'+esc(sheet)+'」 머리글 : '+esc(rows[h].filter(Boolean).join(', ').slice(0,200))+'</span>' };
  _xu.file=fname; _xu.rows=[]; _xu.seq=0; _xu.dup=null; _xu.open={}; _xu.chk={}; _xu.groups=[];
  var get=function(r, k){ return c[k]>=0 ? r[c[k]] : null; };
  for(var ri=h+1; ri<rows.length; ri++){
    var r=rows[ri]||[]; var cd=xuStr(get(r,'cd')), dt=xuDate(get(r,'dt'));
    var box=xuNum(get(r,'box')), ea=xuNum(get(r,'ea')), qty=xuNum(get(r,'qty')), qtyCap=xuNum(get(r,'qtyCap'));
    if(!cd && !dt && box==null && ea==null && qty==null) continue;            // 빈 줄·합계 줄
    if(!cd && /합계|소계|총계/.test(xuStr(get(r,'venNm'))+xuStr(get(r,'dt')))) continue;
    var o={ id:++_xu.seq, line:ri+1, dt:dt, venCdX:xuStr(get(r,'venCd')), venNmX:xuStr(get(r,'venNm')), vatX:xuStr(get(r,'vat')),
            cd:cd, nmX:xuStr(get(r,'nm')), specX:xuStr(get(r,'spec')), box:box, ea:ea, qtyX:qty, qtyCap:qtyCap,
            price:xuNum(get(r,'price')), dc:xuNum(get(r,'dc')), sup:xuNum(get(r,'sup')), vat:xuNum(get(r,'vatAmt')), tot:xuNum(get(r,'tot')),
            svc:xuNum(get(r,'svc')), rmk:xuStr(get(r,'rmk')).slice(0,200), venCd:'', venNm:'', prodCd:'', st:'미연결', err:'' };
    o.hasX = (o.sup!=null && o.tot!=null);
    if(!o.dt) o.err='판매일자 못 읽음'; else if(!o.cd) o.err='상품코드 없음'; else if(o.price==null) o.err='단가 없음';
    var v=xuVenOf(o.venCdX, o.venNmX); if(v){ o.venCd=String(v.vendorCd); o.venNm=v.vendorNm||''; }
    var p=xuProdOf(o.cd); if(p) xuSetProdFields(o, p.p, p.ext);
    xuQty(o);
    _xu.rows.push(o);
  }
  if(!_xu.rows.length) return { err:'시트 「'+esc(sheet)+'」 에 자료 줄이 없습니다.' };
  return { sheet:sheet };
}
/* 거래처 = 코드 → 이름(거래처명·전체이름·별칭, 띄어쓰기 무시) 정확히 하나 */
function xuVenOf(cd, nm){
  if(cd){ var v=_vendors.filter(function(x){ return String(x.vendorCd)===String(cd); })[0]; if(v) return v; }
  var k=xuNorm(nm); if(!k) return null;
  var hit=_vendors.filter(function(x){ return xuNorm(x.vendorNm)===k || xuNorm(x.fullNm)===k || xuNorm(x.alias)===k; });
  return hit.length===1 ? hit[0] : (hit.length>1 ? hit[0] : null);
}
/* 상품 = 마스터 코드 → 매칭코드(서브코드 → 주코드). {p, ext} 또는 null */
function xuProdOf(cd){
  if(!cd) return null;
  var p=_prods.filter(function(x){ return String(x.prodCd)===String(cd); })[0]; if(p) return { p:p, ext:null };
  var e=_extItems.filter(function(x){ return String(x.extItemCd)===String(cd) && x.prodCd; })[0]; if(!e) return null;
  var p2=_prods.filter(function(x){ return String(x.prodCd)===String(e.prodCd); })[0]; return p2 ? { p:p2, ext:e } : null;
}
function xuSetProdFields(o, p, ext){
  o.prodSeq=p.prodSeq; o.prodCd=p.prodCd; o.prodNm=p.prodNm||''; o.spec=p.spec||''; o.packQty=n(p.packQty)||1; o.taxGb=p.taxGb||'과세';
  o.extCd=ext?ext.extItemCd:null; o.extNm=ext?(ext.extItemNm||''):null; o.st=ext?'매칭':'코드';
}
/* 수량 — BOX·EA 그대로, 합계 = BOX × 우리 입수 + EA. 엑셀 합계(캡처)와 어긋나면 EA 로(양식 설명 시트 규칙) */
function xuQty(o){
  var pk=n(o.packQty)||1;
  o.boxQty=n(o.box); o.eaQty=n(o.ea);
  if(o.box==null && o.ea==null && o.qtyX!=null){ o.boxQty=0; o.eaQty=n(o.qtyX); }
  var q=o.boxQty*pk+o.eaQty, ref=(o.qtyCap!=null)?o.qtyCap:o.qtyX; o.note='';
  if(ref!=null && Math.abs(q-n(ref))>0.0001){ o.boxQty=0; o.eaQty=n(ref); o.note='입수 '+pk+' ≠ 엑셀 → EA '+fmt(ref); }
  o.qty=o.boxQty*pk+o.eaQty;
}
function xuRowById(id){ for(var i=0;i<_xu.rows.length;i++){ if(_xu.rows[i].id===id) return _xu.rows[i]; } return null; }
/* 줄 → 묶음(판매일자 + 거래처). 접힘·체크는 묶음 키로 기억해 다시 묶어도 남는다 */
function xuRegroup(applyDup){
  var map={}, list=[];
  _xu.rows.forEach(function(r){
    var key=r.dt+'|'+(r.venCd?('c:'+r.venCd):('n:'+xuNorm(r.venNmX||r.venCdX)));
    var g=map[key]; if(!g){ g={ key:key, dt:r.dt, venCd:r.venCd, venNm:r.venNm, venRaw:r.venNmX||r.venCdX||'(거래처 없음)', rows:[], done:'', dup:[] }; map[key]=g; list.push(g); }
    g.rows.push(r);
  });
  var old={}; _xu.groups.forEach(function(g){ old[g.key]=g; });
  list.forEach(function(g){
    var o=old[g.key]; if(o){ g.done=o.done; }
    var v=g.venCd ? (_vendors.filter(function(x){ return String(x.vendorCd)===g.venCd; })[0]||{}) : {};
    var vx=(g.rows[0]||{}).vatX; g.vatGb = (/^(포함|별도|면세)$/.test(vx) ? vx : '') || v.vatGb || VAT_DEF;
    g.dup = (_xu.dup && g.venCd && _xu.dup[g.dt+'|'+g.venCd]) || [];
    g.bad = !g.venCd || g.rows.some(function(r){ return !r.prodCd || r.err; });
    if(_xu.chk[g.key]===undefined) _xu.chk[g.key]=true;
    if(applyDup && g.dup.length) _xu.chk[g.key]=false;                        // 이미 있는 전표 = 기본 건너뛰기(다시 체크하면 추가 저장)
    if(_xu.open[g.key]===undefined) _xu.open[g.key]=true;      // ★올린 내용은 전부 펼쳐 보인다(2026-11-06 「업로드 내용 보여주고 저장기능으로」) — 접는 것은 사람이
    g.chk=_xu.chk[g.key]; g.open=_xu.open[g.key];
    g.rows.forEach(function(r){ xuCalc(r, g); });
  });
  _xu.groups=list; xuRender();
}
/* 한 줄의 저장 모양(SalesTrxDtl) — 카톡 ktCalcRow 와 같은 식. 엑셀 금액 그대로면 공급가·부가세·판매금액을 덮고 차이는 fix 로 */
function xuCalc(r, g){
  var o=emptyRow();
  o.prodSeq=r.prodSeq||null; o.prodCd=r.prodCd||''; o.prodNm=r.prodNm||r.nmX||''; o.spec=r.spec||r.specX||''; o.packQty=n(r.packQty)||1; o.taxGb=r.taxGb||'과세';
  o.boxQty=r.boxQty; o.eaQty=r.eaQty; o.unitPrice=n(r.price); o.dcAmt=n(r.dc); o.serviceQty=n(r.svc); o.remark=r.rmk||'';
  if(r.extCd){ o.extCd=r.extCd; o.extNm=r.extNm||''; }
  ktCalcRow(o, g.vatGb);
  r.fix=0;
  if(xuUseX() && r.hasX){
    var sup=n(r.sup), tot=n(r.tot), vat=(r.vat!=null)?n(r.vat):(tot-sup), calc=o.amt;
    o.supplyAmt=sup; o.vatAmt=vat; o.totAmt=tot; o.amt=(g.vatGb==='포함')?tot:sup; r.fix=o.amt-calc;
  }
  r.o=o; return o;
}
function xuGroupSum(g){ var t={box:0,ea:0,qty:0,sup:0,vat:0,tot:0}; g.rows.forEach(function(r){ var o=r.o||xuCalc(r,g); t.box+=n(o.boxQty); t.ea+=n(o.eaQty); t.qty+=n(o.qty); t.sup+=n(o.supplyAmt); t.vat+=n(o.vatAmt); t.tot+=n(o.totAmt); }); return t; }
function xuStBadge(r){
  var h='';
  if(r.err) h+='<span class="xu-st b" title="이 줄은 저장할 수 없습니다">'+esc(r.err)+'</span> ';
  if(!r.prodCd) h+='<span class="xu-st b" title="상품마스터·매칭코드에 없는 코드 — 상품코드 칸을 눌러 고르세요">미연결</span>';
  else if(r.st==='매칭') h+='<span class="xu-st x" title="매칭코드 '+esc(r.extCd)+' → 우리 상품 '+esc(r.prodCd)+'">매칭 '+esc(r.extCd)+'</span>';
  else if(r.st==='선택') h+='<span class="xu-st x" title="상품 팝업에서 고른 상품">선택</span>';
  else h+='<span class="xu-st m" title="상품마스터 코드와 같음">마스터</span>';
  if(r.note) h+=' <span class="xu-st w" title="우리 입수로 BOX × 입수 + EA 를 세면 엑셀 합계와 다릅니다 — 엑셀 합계를 EA 로 넣었습니다">'+esc(r.note)+'</span>';
  if(r.fix) h+=' <span class="xu-st w" title="엑셀 금액을 그대로 저장합니다. 우리 셈(합계 × 단가)과의 차이 = '+fmt(r.fix)+'원">금액 '+(r.fix>0?'+':'')+fmt(r.fix)+'</span>';
  return h;
}
function xuRender(){
  var tb=document.getElementById('xuBody'); if(!tb) return;
  if(!_xu.groups.length){ tb.innerHTML='<tr><td colspan="15" class="sa-msg">[📂 엑셀 파일 고르기]로 구전산 매출 엑셀을 올리세요.</td></tr>'; xuSumPaint(); return; }
  var h='';
  _xu.groups.forEach(function(g, gi){
    var t=xuGroupSum(g), cls='xg'+(g.bad?' bad':(/^저장됨/.test(g.done)?' ok':(g.dup.length?' dup':'')));
    var ven = g.venCd ? '<span class="xu-link" onclick="xuVenOpen('+gi+')" title="눌러서 다른 거래처로 바꾸기">'+esc(g.venNm)+' <span style="font-weight:600;color:#5a6b7a">('+esc(g.venCd)+')</span></span>'
                      : '<span class="xu-link" style="color:#c0392b" onclick="xuVenOpen('+gi+')" title="거래처 마스터에 없습니다 — 눌러서 고르세요">'+esc(g.venRaw)+' — 거래처 고르기</span>';
    h+='<tr class="'+cls+'"><td><input type="checkbox" '+(g.chk?'checked':'')+' onchange="xuChk('+gi+',this.checked)" title="이 전표를 저장 대상에 넣기"></td>'
      +'<td colspan="14"><span class="xu-fold" onclick="xuFold('+gi+')" title="줄 접기/펼치기">'+(g.open?'▾':'▸')+'</span>'
      +'<b>'+esc(g.dt||'(날짜 없음)')+'</b> · '+ven+' · 줄 '+g.rows.length+' · <span style="font-weight:600;color:#5a6b7a">부가세 '+esc(g.vatGb)+'</span>'
      +' · 공급가 '+fmt(t.sup)+' · 부가세 '+fmt(t.vat)+' · <b>합계 '+fmt(t.tot)+'</b>'
      +(g.dup.length?' <span class="xu-st w" title="이 판매일자·거래처로 이미 저장된 전표 번호 : '+esc(g.dup.join(', '))+' — 체크하면 추가로 한 장 더 저장됩니다">이미 전표 '+g.dup.length+'장 ('+esc(g.dup.join(', '))+')</span>':'')
      +(g.done?' <span class="xu-st '+(/^저장됨/.test(g.done)?'m':'b')+'">'+esc(g.done)+'</span>':'')
      +'</td></tr>';
    if(!g.open) return;
    g.rows.forEach(function(r, i){
      var o=r.o, bad=(!r.prodCd || r.err);
      h+='<tr class="xr'+(bad?' bad':'')+'"><td></td><td style="text-align:center;color:#8a97a4">'+(i+1)+'</td>'
        +'<td class="cd" onclick="xuProdOpen('+r.id+')" title="눌러서 상품 고르기 (엑셀 '+r.line+'행)">'+esc(r.cd)+(r.prodCd && String(r.prodCd)!==String(r.cd)?' <span style="color:#2a5fa8;font-size:11px">→ '+esc(r.prodCd)+'</span>':'')+'</td>'
        +'<td class="nm txt" onclick="xuProdOpen('+r.id+')" title="'+esc(r.prodNm||r.nmX)+(r.nmX && r.prodNm && r.nmX!==r.prodNm?'\n엑셀 : '+esc(r.nmX):'')+'">'+esc(r.prodNm||r.nmX||'')+'</td>'
        +'<td class="txt" title="'+esc(o.spec)+'">'+esc(o.spec)+'</td>'
        +'<td class="num">'+(r.prodCd?fmt(o.packQty):'')+'</td><td class="num">'+fmt(o.boxQty)+'</td><td class="num">'+fmt(o.eaQty)+'</td><td class="num"><b>'+fmt(o.qty)+'</b></td>'
        +'<td class="num">'+fmtP(o.unitPrice)+'</td><td class="num">'+fmt(o.supplyAmt)+'</td><td class="num">'+fmt(o.vatAmt)+'</td><td class="num"><b>'+fmt(o.totAmt)+'</b></td>'
        +'<td class="txt" title="'+esc(r.rmk)+'">'+esc(r.rmk)+'</td><td>'+xuStBadge(r)+'</td></tr>';
    });
  });
  tb.innerHTML=h;
  var all=document.getElementById('xuChkAll'); if(all) all.checked=_xu.groups.every(function(g){ return g.chk; });
  xuSumPaint();
}
function xuSumPaint(){
  var el=document.getElementById('xuSum'), cnt=document.getElementById('xuCnt'); if(!el) return;
  var sb=document.getElementById('xuSaveBtn'), fb=document.getElementById('xuFoldAllBtn');
  if(sb && !_xu.busy) sb.disabled=!_xu.groups.length;                      // 파일을 올리기 전엔 저장할 것이 없다
  if(fb){ fb.style.display=_xu.groups.length?'':'none'; fb.textContent=_xu.groups.some(function(g){ return g.open; })?'⊟ 전체 접기':'⊞ 전체 펼치기'; }
  if(!_xu.groups.length){ el.textContent=''; if(cnt) cnt.textContent=''; return; }
  var gs=_xu.groups, chk=gs.filter(function(g){ return g.chk; }), noVen=gs.filter(function(g){ return !g.venCd; }).length,
      noProd=_xu.rows.filter(function(r){ return !r.prodCd; }).length, dup=gs.filter(function(g){ return g.dup.length; }).length,
      t={sup:0,vat:0,tot:0}; chk.forEach(function(g){ var s=xuGroupSum(g); t.sup+=s.sup; t.vat+=s.vat; t.tot+=s.tot; });
  el.innerHTML='전표 <b>'+gs.length+'장</b>(체크 '+chk.length+') · 줄 '+_xu.rows.length
    +(noVen?' · <span style="color:#c0392b;font-weight:700">거래처 미연결 '+noVen+'장</span>':'')
    +(noProd?' · <span style="color:#c0392b;font-weight:700">상품 미연결 '+noProd+'줄</span>':'')
    +(dup?' · <span style="color:#8a5a00;font-weight:700">이미 있는 전표 '+dup+'장</span>':'')
    +' · 체크한 전표 공급가 '+fmt(t.sup)+' · 부가세 '+fmt(t.vat)+' · <b>합계 '+fmt(t.tot)+'</b>';
  var wait=gs.filter(function(g){ return !/^저장됨/.test(g.done||''); }).length;
  if(cnt) cnt.textContent=gs.length+'장 · '+_xu.rows.length+'줄'+(wait?(' · 확인 대기 '+wait+'장 — 아직 저장 안 됨'):' · 전부 저장됨');
}
function xuFold(gi){ var g=_xu.groups[gi]; if(!g) return; _xu.open[g.key]=!g.open; g.open=!g.open; xuRender(); }
function xuChk(gi, on){ var g=_xu.groups[gi]; if(!g) return; _xu.chk[g.key]=!!on; g.chk=!!on; xuRender(); }
function xuChkAll(on){ _xu.groups.forEach(function(g){ _xu.chk[g.key]=!!on; g.chk=!!on; }); xuRender(); }
function xuFoldAll(){ var on=!_xu.groups.some(function(g){ return g.open; }); _xu.groups.forEach(function(g){ _xu.open[g.key]=on; g.open=on; }); xuRender(); }
/* 거래처 고르기 — 기존 거래처 팝업(saVenOpen). saVenPick 이 _xu.venTarget 을 보고 xuSetVen 으로 돌려준다 */
function xuVenOpen(gi){
  var g=_xu.groups[gi]; if(!g) return;
  _xu.venTarget=gi; _kt.venTarget=null; _kt.venRowTarget=null; saVenOpen();
  var q=document.getElementById('saVenQ'); q.value=g.venCd?'':(g.venRaw||''); saVenRender();
  setTimeout(function(){ q.focus(); }, 0);
}
function xuSetVen(gi, v){
  var g=_xu.groups[gi]; if(!g||!v) return;
  var raw=xuNorm(g.venRaw), was=g.venCd, cnt=0;
  _xu.rows.forEach(function(r){
    var same = was ? (r.venCd===was && r.dt===g.dt) : (!r.venCd && xuNorm(r.venNmX||r.venCdX)===raw);   // 미연결이면 같은 이름 전부 · 바꾸기면 그 전표만
    if(!same) return; r.venCd=String(v.vendorCd); r.venNm=v.vendorNm||''; cnt++;
  });
  xuRegroup();
  if(window._toast) _toast('거래처 '+(v.vendorNm||'')+' — '+cnt+'줄에 적용','ok');
}
/* 상품 고르기 — 기존 상품 팝업. saProdPick(원코드)·saExtPick(🔖 매칭) 이 _xu.prodTarget 을 보고 xuSetProd 로 돌려준다 */
function xuProdOpen(id){
  var r=xuRowById(id); if(!r) return;
  _xu.prodTarget=id; _kt.prodTarget=null; _prodTargetRow=-1; _ppPick=[];
  document.getElementById('saProdPop').classList.add('on');
  var q=document.getElementById('saProdQ'); q.value=r.prodCd?'':(r.cd||r.nmX||'');
  saProdRender(); saLoadMasters();
  setTimeout(function(){ q.focus(); q.select(); }, 0);
}
function xuSetProd(r, p, ext){
  var raw=r.cd, cnt=0;
  _xu.rows.forEach(function(x){ if(x.cd!==raw) return; xuSetProdFields(x, p, ext); if(!ext) x.st='선택'; xuQty(x); cnt++; });   // 같은 코드 줄 전부
  xuRegroup();
  if(window._toast) _toast((ext?('매칭코드 '+ext.extItemCd+' → '):'')+p.prodCd+' '+(p.prodNm||'')+' — '+cnt+'줄에 적용','ok');
}
/* 이미 있는 전표 — 파일 날짜 범위의 전표 목록을 한 번 읽어 판매일자|거래처코드 → 전표번호들 */
function xuDupLoad(){
  var ds=_xu.rows.map(function(r){ return r.dt; }).filter(Boolean).sort(); if(!ds.length) return;
  var b='fromDt='+encodeURIComponent(ds[0])+'&toDt='+encodeURIComponent(ds[ds.length-1])+'&findData=';
  post('/mangr/salesTrxList.do', b).then(function(r){ return r.json(); }).then(function(j){
    var m={}; ((j&&j.data)||[]).forEach(function(x){ var k=fmtDt(x.saleDt)+'|'+String(x.custCd||''); (m[k]=m[k]||[]).push(String(x.saleNo||'')); });
    _xu.dup=m; xuRegroup(true);
  }).catch(function(){});
}
/* [💾 선택 전표 저장] — 체크한 전표 가운데 거래처·상품이 다 맞는 것만, 전표마다 차례로. 실패해도 다음 장을 계속 */
function xuSave(){
  if(_xu.busy) return;
  if(!_xu.groups.length){ swErr('먼저 엑셀 파일을 올리세요.'); return; }
  var todo=[], skip=[];
  _xu.groups.forEach(function(g){
    if(!g.chk) return;
    var lab=esc(g.dt)+' '+esc(g.venNm||g.venRaw);
    if(/^저장됨/.test(g.done||'')){ skip.push(lab+' — 이미 저장됨'); return; }
    if(!g.venCd){ skip.push(lab+' — 거래처 미연결'); return; }
    var miss=g.rows.filter(function(r){ return !r.prodCd; }).length; if(miss){ skip.push(lab+' — 상품 미연결 '+miss+'줄'); return; }
    var bad=g.rows.filter(function(r){ return r.err; }).length; if(bad){ skip.push(lab+' — '+g.rows.filter(function(r){ return r.err; })[0].err); return; }
    todo.push(g);
  });
  var skipH = skip.length ? '<br><span style="font-size:12.5px;color:#c0392b">건너뜀 : '+skip.join(' · ')+'</span>' : '';
  if(!todo.length){ swErr('저장할 전표가 없습니다.'+skipH); return; }
  var dups=todo.filter(function(g){ return g.dup.length; });
  var p = dups.length
    ? swConfirm('<b>이미 전표가 있는</b> 판매일자·거래처 <b>'+dups.length+'장</b>이 체크돼 있습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'
        + dups.map(function(g){ return esc(g.dt)+' '+esc(g.venNm)+' (전표 '+esc(g.dup.join(', '))+')'; }).join('<br>')
        + '<br>그대로 저장하면 그 날짜·거래처에 전표가 <b>한 장 더</b> 생깁니다. 건너뛰려면 [취소] 뒤 체크를 끄세요.</span>', null, '추가 저장')
    : Promise.resolve(true);
  p.then(function(ok){ if(!ok) return false; return saClosedAsk(todo.map(function(g){ return g.dt; }), '저장'); })
   .then(function(ok){ if(!ok) return;
     var t={sup:0,vat:0,tot:0,n:0}; todo.forEach(function(g){ var s=xuGroupSum(g); t.sup+=s.sup; t.vat+=s.vat; t.tot+=s.tot; t.n+=g.rows.length; });
     return swConfirm('<b>전표 '+todo.length+'장</b> (줄 '+t.n+') 을 저장할까요?<br><span style="font-size:12.5px;color:#3d4d5c">공급가 '+fmt(t.sup)+' · 부가세 '+fmt(t.vat)+' · <b>합계 '+fmt(t.tot)+'</b>'
       + '<br>'+(xuUseX()?'엑셀의 공급가·부가세·판매금액을 그대로 저장합니다.':'판매등록 규칙(합계 × 단가 · 거래처 부가세 구분)으로 다시 센 금액입니다.')
       + ' 전표 메모에 「[엑셀 업로드 '+esc(_xu.file)+']」 가 남습니다.</span>'+skipH, null, '저장')
       .then(function(ok2){ if(ok2) return xuSaveRun(todo); });
   });
}
function xuSaveRun(todo){
  _xu.busy=true; var btn=document.getElementById('xuSaveBtn'); if(btn){ btn.disabled=true; btn.textContent='⏳ 저장 중…'; }
  var made=[], fail=[];
  function one(k){
    if(k>=todo.length) return Promise.resolve();
    var g=todo[k]; g.done='⏳ 저장 중…'; xuRender();
    return xuSaveOne(g).then(function(m){ made.push(m); }, function(e){ g.done='실패 · '+(e&&e.message||e); fail.push(esc(g.dt)+' '+esc(g.venNm)+' — '+esc(e&&e.message||e)); })
      .then(function(){ return one(k+1); });
  }
  return one(0).then(function(){
    _xu.busy=false; if(btn){ btn.disabled=false; btn.textContent='💾 선택 전표 저장'; }
    xuRender(); saLoad();
    var msg='<b>전표 '+made.length+'장</b>을 저장했습니다.'+(fail.length?' · <span style="color:#c0392b">실패 '+fail.length+'장</span>':'')
      +'<br><span style="font-size:12.5px;color:#3d4d5c">'+made.join('<br>')+(fail.length?'<br><span style="color:#c0392b">'+fail.join('<br>')+'</span>':'')+'<br>하단 전표 목록에서 확인·수정할 수 있습니다.</span>';
    (fail.length?swErr:swOk)(msg);
  });
}
/* 전표 한 장 — 카톡 ktSaveOne 과 같은 payload(salesTrxNextNo → salesTrxSave). 서버 무변경 */
function xuSaveOne(g){
  var rows=g.rows.map(function(r){ return xuCalc(r, g); }), v=_vendors.filter(function(x){ return String(x.vendorCd)===g.venCd; })[0]||{};
  return post('/mangr/salesTrxNextNo.do','saleDt='+encodeURIComponent(g.dt)).then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||'0001'; }).catch(function(){ return '0001'; })
  .then(function(no){
    var t={box:0,ea:0,qty:0,sup:0,vat:0,tot:0};
    rows.forEach(function(o){ t.box+=n(o.boxQty); t.ea+=n(o.eaQty); t.qty+=n(o.qty); t.sup+=n(o.supplyAmt); t.vat+=n(o.vatAmt); t.tot+=n(o.totAmt); });
    var dto={ saleSeq:null, saleDt:g.dt, dlvDt:g.dt, saleNo:no, custCd:g.venCd, custNm:g.venNm,
              mgrCd:v.mgrCd||'', mgrNm:v.mgrNm||'', whCd:saWhCd(), whNm:saWhNmTxt(),
              totBoxQty:t.box, totEaQty:t.ea, totQty:t.qty, supplyAmt:t.sup, vatAmt:t.vat, totAmt:t.tot, dcAmt:0,
              payGb:(document.getElementById('saPayGb')||{}).value||'외상', payAmt:0, taxGb:'과세',
              remark:('[엑셀 업로드 '+_xu.file+']').slice(0,500), quoteSeq:null, quoteDocNo:'', items:rows };
    return post('/mangr/salesTrxSave.do', dto, true).then(function(r){ return r.text().then(function(t2){ if(!r.ok) throw new Error(t2||('HTTP '+r.status));
      g.done='저장됨 · 전표 '+no; _xu.chk[g.key]=false; g.chk=false; return esc(g.dt)+' '+esc(g.venNm)+' · 전표 '+esc(no)+' ('+rows.length+'줄 · '+fmt(t.tot)+')'; }); });
  });
}

/* ══════════════════════════════════════════════════════════════════════════
   🖨 거래명세표 출력  (2026-09-09 요청)  — 함수 접두사 saPrt* / 공급자칸 saPrtSup*

   요구 그대로 두 덩어리다 :
     ① 출력 조건 — 정렬 · 금액 · 단가 · 잔고 · 반전 · 박스단가 · 단가변동 · 부가세
     ② 용지·매수 — 한 장에 품목 몇 줄 · 공급자용/공급받는자용을 <한 장에 모두> 인지 <두 장> 인지
     ★바코드는 제외(확정) — 그래서 바코드 칸을 아예 만들지 않는다.

   ★그리는 곳은 <새 창>이다. 이 화면은 물류관리 셸 안 iframe 이라 여기서 window.print() 를
     부르면 판매등록 화면 전체(또는 셸)가 찍힌다 — 일계장(dayBook)에서 겪은 그 함정이다.
     새 창에 명세표만 그려 그 창이 제 print() 를 부른다(발주서 인쇄 poPrint.jsp 와 같은 꼴).
   ★서버는 건드리지 않았다 — 화면에 이미 있는 값(_rows·거래처마스터·회사마스터)만 쓴다.
     단가변동(예)일 때만 기존 엔드포인트 salesPriceHist.do 를 품목별로 읽는다. */
var SA_COMP_CD  = '${sessionScope.s_comp_cd}';
var SAPRT_KEY   = 'konetSalesPrt1';    /* 출력 조건 */
var SASUP_KEY   = 'konetSalesSup1';    /* 공급자 칸 — 회사 마스터에 없는 항목(업태·종목·계좌…) */
/* ★처음 조건 = 회사 설정 (기준정보관리 ▸ 회사 정보 수정 ③ 인쇄 옵션, 2026-09-11 — asset/js/comp-set.js).
     종전에는 이 브라우저(localStorage konetSalesPrt1)에만 남아 PC 마다 조건이 달랐다 — 이제 어느 PC 에서 열어도 같다.
     조건 창에서 바꾼 것은 이 화면을 닫을 때까지만(_prtLast) 기억한다. 늘 쓰려면 [⚙ 회사 기본값으로](saPrtDefSave). */
var SAPRT_DEF   = (KS && KS.prt) ? KS.prt
                : { ord:'in', amt:'Y', price:'Y', bal:'N', inv:'N', boxp:'N', chg:'N', vat:'N', rows:10, mode:'both',
                    bc:'N', rtn:'N', shade:'N', ptime:'Y' };
var SAPRT_YN    = ['ord','amt','price','bal','inv','boxp','chg','vat','bc','rtn','shade','ptime'];   /* 라디오 po_<키> */
var _prtLast    = null;                /* 이 화면에서 마지막으로 고른 조건 (새로 열면 회사 설정부터) */
var _supMst     = null;                /* 회사 마스터에서 한 번 읽은 값 */

function saLs(k){ try{ return JSON.parse(localStorage.getItem(k)||'null'); }catch(e){ return null; } }
function saLsSet(k,v){ try{ localStorage.setItem(k, JSON.stringify(v)); }catch(e){} }
function saRadio(nm){ var el=document.querySelector('input[name="'+nm+'"]:checked'); return el?el.value:''; }
function saRadioSet(nm,v){
  var l=document.getElementsByName(nm);
  for(var i=0;i<l.length;i++) l[i].checked = (l[i].value===String(v));
}

function saPrtOpen(){
  var rows = _rows.filter(function(o){ return o.prodCd; });
  if (!rows.length){ swErr('출력할 명세가 없습니다.<br><span style="font-size:12.5px;color:#3d4d5c">품목을 입력하거나 아래 목록에서 전표를 고르세요.</span>'); return; }
  var who = document.getElementById('saVenNm').value || '(거래처 미지정)';
  document.getElementById('saPrtWho').textContent =
      '— ' + who + ' · ' + document.getElementById('saDt').value
      + (document.getElementById('saNo').value ? ' / '+document.getElementById('saNo').value : '')
      + ' · 품목 ' + rows.length + '줄' + (_cur ? '' : ' (저장 전)');
  var o = _prtLast || {};
  SAPRT_YN.forEach(function(k){ saRadioSet('po_'+k, o[k]!=null?o[k]:SAPRT_DEF[k]); });
  saRadioSet('po_mode', o.mode||SAPRT_DEF.mode);
  document.getElementById('po_rows').value = n(o.rows)||SAPRT_DEF.rows;
  saPrtModeHint();
  saPrtSupLoad();
  /* 공급자 칸은 접은 채로 연다 — 채워져 있으면 요약 한 줄이면 충분하다 */
  var psb = document.getElementById('psBox');
  psb.hidden = true; document.getElementById('psToggle').textContent = '▸ 공급자 칸'; document.getElementById('psToggle').classList.remove('on');
  saShareOn();                            /* 보내기 3종은 저장된 전표만 */
  document.getElementById('saPrtPop').classList.add('on');
}
function saPrtClose(){ document.getElementById('saPrtPop').classList.remove('on'); }
function saPrtRows(v){ document.getElementById('po_rows').value = v; saPrtModeHint(); }
function saPrtRowsSync(){ saPrtModeHint(); }
function saPrtModeHint(){
  var m = saRadio('po_mode'), r = n(document.getElementById('po_rows').value)||10;
  var rows = _rows.filter(function(o){ return o.prodCd; });
  /* ★★장수는 <렌더러가 세는 그대로> 쓴다 (2026-09-09 「인쇄시 조금 모순이 있어서」) —
       여기서 `Math.ceil(품목수 / 줄수)` 로 따로 세다가 실제와 어긋났다 :
       렌더러는 **마지막 장에 [수량합계]·이하여백 두 줄이 들어갈 자리가 없으면 한 장을 더** 만드는데
       그 규칙이 여기엔 없어서, 9줄/10줄씩 = 조건 창 「1장」 · 실제 2장 이었다.
     ⚠장수를 세는 곳은 `konetStmt.pages()` 하나뿐이어야 한다 — 두 군데서 세면 반드시 갈라진다. */
  var per  = konetStmt.pages(rows, Math.max(3, r)).length;
  var cnt  = (m==='two') ? per*2 : per;          /* 두 장으로 = 부마다 그만큼 */
  var txt  = (m==='both') ? '한 장에 두 부(위=공급받는자용 · 아래=공급자 보관용) — 잘라서 한 부씩'
           : (m==='two')  ? '공급받는자용 · 공급자 보관용을 각각 따로'
           : (m==='b1')   ? '공급받는자용 한 부만' : '공급자 보관용 한 부만';
  /* ★A4 실측(2026-09-09, 머리표 4줄 기준) — 쓸 수 있는 높이 279mm · 품목 한 줄 5.3mm ·
       한 장에 두 부 10줄 = 246mm(12줄 267 · 13줄 278=한계) / 한 부 40줄 = 278mm(=한계).
       한계에 딱 붙으면 조금만 밀려도 다음 장으로 넘어가므로 <한 칸 아래>를 안전선으로 삼는다. */
  var lim  = (m==='both') ? 12 : 38;
  var over = (r>lim)
     ? '<br><b style="color:#c0392b">⚠ 이 방식은 '+lim+'줄까지 들어갑니다 — '+r+'줄이면 아래가 다음 장으로 밀릴 수 있습니다.</b>' : '';
  document.getElementById('po_modeHint').innerHTML =
      /* ⚠`rows` 는 배열이다(장수를 konetStmt.pages 로 세려고 2026-09-09 에 숫자→배열로 바꿨다) —
           그대로 이어 붙이면 「품목 [object Object],[object Object]…줄」이 찍힌다(2026-09-11 실화면). 건수는 .length */
      esc(txt) + ' — <b>모두 ' + cnt + '장</b> (품목 ' + rows.length + '줄 기준)' + over;
}
/* 조건 읽기 — 이 화면을 닫을 때까지 기억한다(_prtLast). 회사 설정은 [⚙ 회사 기본값으로]만 바꾼다 (2026-09-11) */
function saPrtOpts(){
  var o = { rows: Math.max(3, Math.min(40, n(document.getElementById('po_rows').value)||10)), mode: saRadio('po_mode') };
  SAPRT_YN.forEach(function(k){ o[k] = saRadio('po_'+k) || SAPRT_DEF[k]; });
  _prtLast = o;
  return o;
}
/* [⚙ 회사 기본값으로] — 지금 조건을 회사 설정 ③ 인쇄 옵션(웹)으로 저장 (2026-09-11).
   ★prt 덩어리만 고친다(/user/compSetPatch.do) — 기능·앱 옵션 등 다른 설정은 서버가 그대로 둔다. */
function saPrtDefSave(){
  var o = saPrtOpts();
  swConfirm('지금 고른 출력 조건을 <b>회사 기본값</b>으로 저장할까요?<br><span style="font-size:12.5px;color:#3d4d5c">다음부터 어느 PC에서 열어도 이 조건으로 시작합니다<br>(기준정보관리 ▸ 회사 정보 수정 ③ 과 같은 값입니다).</span>', null, '저장')
    .then(function(ok){
      if (!ok) return;
      post('/user/compSetPatch.do', { key:'prt', val:o }, true)
        .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; }); })
        .then(function(){ SAPRT_DEF = o; if (KS) KS.prt = o; swOk('회사 기본값으로 저장했습니다.'); })
        .catch(function(e){ swErr('저장하지 못했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
    });
}

/* ── 보낼 주소에 붙일 <출력 조건> (2026-09-10) ──────────────────────────────
   ★[💬 카톡]·[✉ 이메일]·[🔗 링크]로 나가는 명세서는 [👁 미리보기]·[🖨 인쇄]와 <같은 조건>이어야 한다
     (2026-09-10 「카톡·이메일 조건으로 안 나옴, 미리보기·인쇄는 잘됨」) — 종전에는 공개 페이지가
     조건을 고정으로 갖고 있어(컨트롤러 stmtJson) 인쇄방식·줄수를 바꿔도 늘 「공급받는자용 한 부 · 38줄」이었다.
   ★조건은 <주소 뒤>로 보낸다 — 전표에 저장하지 않는다. 토큰은 전표당 하나뿐이라 저장해 버리면
     조건만 바꿔 다시 보낼 때 «이미 보낸 링크»의 모양까지 같이 바뀐다.
   ★잔고는 <보낼 때의 숫자>를 함께 싣는다 — 공개 페이지에서 원장을 다시 세면 나중에 열 때마다
     잔고가 달라져 「내가 보낸 명세서」와 어긋난다.
   ⚠글자 순서는 서버(UserController.stmtOpt)와 짝이다 — 한쪽만 고치면 조건이 조용히 무시된다. */
function saShareOpt(){
  /* ★조건 창이 열려 있으면 <지금 화면의 라디오>, 아니면 <지난번에 고른 값>을 쓴다 —
       전송이력의 [↻ 재전송]은 조건 창을 거치지 않고 바로 메일 창을 여는데(2026-09-10),
       그때 라디오는 아직 HTML 처음값이라 사람이 고른 조건과 다르다. */
  var O;
  if (document.getElementById('saPrtPop').classList.contains('on')) O = saPrtOpts();
  else { var s = _prtLast || {}; O = {}; for (var k in SAPRT_DEF) O[k] = (s[k]!=null ? s[k] : SAPRT_DEF[k]); }
  var f = function(v){ return v==='Y' ? '1' : '0'; };
  /* ★2026-09-11 넷이 늘었다(바코드·반품실매출·음영·인쇄일시) — 7자리 뒤에 4자리를 더 붙인다(모두 11자리).
       서버 stmtOpt 는 7자리(옛 링크)와 11자리를 둘 다 받는다 — 이미 나간 링크는 그대로 열린다. */
  var o = { o: (O.ord==='sort' ? 's' : 'i')
             + f(O.amt) + f(O.price) + f(O.bal) + f(O.inv) + f(O.boxp) + f(O.chg) + f(O.vat)
             + f(O.bc) + f(O.rtn) + f(O.shade) + f(O.ptime)
             + '-' + O.rows + '-' + O.mode, b: '' };
  if (O.bal === 'Y'){
    var D = saPrtData();
    o.b = Math.round(n(D.balBefore)) + ',' + Math.round(n(D.balAfter));
  }
  return o;
}
/* 주소에 붙일 꼬리 — 카톡·링크·메일프로그램은 화면이 붙이고, 서버 발송 이메일은 서버가 붙인다(같은 글자) */
function saShareOptQs(){
  var o = saShareOpt();
  return '&o=' + encodeURIComponent(o.o) + (o.b ? '&b=' + encodeURIComponent(o.b) : '');
}

/* ── 공급자(우리 회사) 칸 ────────────────────────────────────────────
     상호·사업자번호·성명·주소는 회사 마스터(TBL_COMP_MST)에서 온다.
     업태·종목·계좌·연락처·공지사항은 마스터에 칸이 없어 여기서 적어 두면 이 브라우저에 남는다. */
/* 접었을 때 보이는 요약 한 줄 — 무엇이 찍힐지 펼치지 않고도 알 수 있게 (2026-09-09 「간결하게」) */
function saPrtSupSum(){
  var s = { nm:document.getElementById('ps_nm').value, biz:document.getElementById('ps_biz').value,
            ceo:document.getElementById('ps_ceo').value, item:document.getElementById('ps_item').value };
  var l = [s.nm, s.biz, s.ceo, s.item].filter(function(x){ return x && x.trim(); });
  var el = document.getElementById('psSum');
  if (el) el.textContent = l.length ? '— ' + l.join(' · ') : '— 아직 비어 있습니다 (펼쳐서 채우세요)';
}
function saPrtSupToggle(){
  var b = document.getElementById('psBox'), t = document.getElementById('psToggle');
  b.hidden = !b.hidden;
  t.textContent = (b.hidden ? '▸' : '▾') + ' 공급자 칸';
  t.classList.toggle('on', !b.hidden);      /* 열려 있으면 한 톤 진하게 (2026-09-11 「색깔표시」) */
}
function saPrtSupFill(s){
  document.getElementById('ps_nm').value   = s.nm||'';
  document.getElementById('ps_biz').value  = s.biz||'';
  document.getElementById('ps_ceo').value  = s.ceo||'';
  document.getElementById('ps_cond').value = s.cond||'';
  document.getElementById('ps_item').value = s.item||'';
  document.getElementById('ps_addr').value = s.addr||'';
  document.getElementById('ps_bank').value = s.bank||'';
  document.getElementById('ps_tel').value  = s.tel||'';
  document.getElementById('ps_notice').value = s.notice||'';
  saPrtSupSum();
}
function saPrtSupGet(){
  var s = { nm:document.getElementById('ps_nm').value.trim(),   biz:document.getElementById('ps_biz').value.trim(),
            ceo:document.getElementById('ps_ceo').value.trim(), cond:document.getElementById('ps_cond').value.trim(),
            item:document.getElementById('ps_item').value.trim(), addr:document.getElementById('ps_addr').value.trim(),
            bank:document.getElementById('ps_bank').value.trim(), tel:document.getElementById('ps_tel').value.trim(),
            notice:document.getElementById('ps_notice').value.trim() };
  saLsSet(SASUP_KEY, s);
  /* 공지사항2·도장은 회사 정보 수정 화면에서만 고친다 — 여기서는 서버 값을 그대로 싣는다 (2026-09-11).
     ⚠localStorage 에는 안 담는다(도장 그림이 크다) — 위 saLsSet 뒤에 붙인다 */
  var c = _supMst || {};
  return { nm:s.nm, biz:s.biz, ceo:s.ceo, cond:s.cond, item:s.item, addr:s.addr, bank:s.bank, tel:s.tel, notice:s.notice,
           notice2: c.stmtNotice2 || '', stamp: c.stampImg || '' };
}
/* 회사 마스터(TBL_COMP_MST) → 공급자 칸 모양으로.
   ★업태·종목·계좌도 이제 마스터 칸이다 (2026-09-09, DDL: sql/comp_mst_bizinfo_alter.sql) —
     종전에는 마스터에 자리가 없어 이 브라우저에만 남았고, PC 를 바꾸면 빈 칸으로 찍혔다. */
function saPrtSupMst(){
  var c = _supMst || {};
  return { nm:c.compNm||'', biz:c.busiNum||'', ceo:c.compCeo||'',
           cond:c.bizCond||'', item:c.bizItem||'', bank:c.bankAcct||'', notice:c.stmtNotice||'',
           addr:((c.compAddr||'')+' '+(c.compExtradr||'')).trim(), tel:c.compTel||'' };
}
function saPrtSupLoad(){
  var saved = saLs(SASUP_KEY);
  if (saved) saPrtSupFill(saved);        /* 서버 응답 전에도 지난 값으로 바로 보인다 */
  if (_supMst){ saPrtSupMerge(); return; }
  /* ★회사 정보 수정 화면과 같은 조회(/user/compInfoGet.do, 2026-09-11) — 세션 회사 한 건만 오고
       공지사항2·도장까지 함께 온다. (종전 compCdList 는 관리자 회사가 빈 값으로 부르면 전 회사 목록이 왔다) */
  post('/user/compInfoGet.do','')
    .then(function(r){ return r.json(); })
    .then(function(j){
      _supMst = (j && j.info) || {};
      saPrtSupMerge();
    }).catch(function(){});
}
/* 서버가 들고 있는 칸 — 이 넷은 [💾 저장] 으로 회사 정보에 올라간다.
   ★공지사항도 2026-09-09 에 서버로 옮겼다(「공지내용 서버적용」) — 종전에는 이 브라우저에만 남아
     PC 를 바꾸면 빈 칸으로 찍혔고, 공개 링크(/pub/stmt.do)에는 아예 안 나갔다. */
var SASUP_SRV = ['cond','item','bank','notice'];
/* 서버 값 ↔ 화면 값 맞추기 —
     · 위 네 칸 : **서버가 이긴다**(어느 PC 에서 열어도 같은 값이 찍혀야 한다).
       단 서버가 비어 있으면 적어 둔 값을 지우지 않는다 — 그대로 두고 [💾 저장]으로 올리면 된다.
     · 상호·사업자·성명·주소·연락처 : 비어 있을 때만 마스터로 채운다(화면에서 고친 값을 존중). */
function saPrtSupMerge(){
  var m = saPrtSupMst(), s = saLs(SASUP_KEY) || {};
  SASUP_SRV.forEach(function(k){ if (m[k]) s[k] = m[k]; });
  ['nm','biz','ceo','addr','tel'].forEach(function(k){ if (!s[k] && m[k]) s[k] = m[k]; });
  saPrtSupFill(s); saLsSet(SASUP_KEY, s);
}
function saPrtSupReset(){
  if (!_supMst){ swAlert('회사 정보를 아직 읽지 못했습니다. 잠시 뒤 다시 눌러 주세요.'); return; }
  var m = saPrtSupMst();
  saPrtSupFill(m); saLsSet(SASUP_KEY, m);
}
/* [💾 저장] — 업태·종목·계좌·공지사항을 회사 정보에 올린다 (2026-09-09).
   회사코드는 서버가 세션에서 꺼낸다(화면이 안 보낸다). 나머지 칸은 회사/사용자 관리 화면에서 고친다. */
function saPrtSupSave(){
  var s = saPrtSupGet();
  post('/user/compBizInfoSave.do',
       'bizCond='+encodeURIComponent(s.cond)+'&bizItem='+encodeURIComponent(s.item)
       +'&bankAcct='+encodeURIComponent(s.bank)+'&stmtNotice='+encodeURIComponent(s.notice))
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; }); })
    .then(function(){
      if (_supMst){ _supMst.bizCond=s.cond; _supMst.bizItem=s.item; _supMst.bankAcct=s.bank; _supMst.stmtNotice=s.notice; }
      swOk('회사 정보에 저장했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">업태·종목·계좌·공지사항은 이제 <b>다른 PC·다른 브라우저</b>에서도, <b>거래처에 보낸 명세서</b>에도 같게 찍힙니다.</span>');
    })
    .catch(function(e){ swErr('저장에 실패했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
}

/* ── 인쇄 ──────────────────────────────────────────────────────────── */
function saPrtGo(doPrint){
  var O = saPrtOpts(), S = saPrtSupGet(), D = saPrtData();
  if (!D.rows.length){ swErr('출력할 명세가 없습니다.'); return; }
  var go = function(prev){
    var w = window.open('', '_blank', 'width=1040,height=860,scrollbars=yes');
    if (!w){ swErr('새 창이 막혀 있습니다.<br><span style="font-size:12.5px;color:#3d4d5c">브라우저 주소창 오른쪽의 <b>팝업 차단</b>을 허용으로 바꿔 주세요.</span>'); return; }
    w.document.open(); w.document.write(saPrtHtml(D,O,S,prev,doPrint)); w.document.close();
    try{ w.focus(); }catch(e){}
    /* ★★조건 창은 스스로 닫히지 않는다 — [닫기]·✕·ESC 로만 (2026-09-09, 두 번에 걸쳐 확정
         「미리보기 닫기 하면 설정에서 나감」 → 「인쇄도 닫기하면 나갑니다」).
       인쇄창을 닫으면 조건 창까지 사라져, 조건을 조금 바꿔 다시 뽑으려면 [🖨 거래명세표]부터
       다시 눌러야 했다. 한 전표를 여러 조건으로 뽑는 일이 흔하다.
       ⚠「다 찍었으면 알아서 닫자」는 얘기가 나오면 이 이력부터 확인할 것. */
  };
  if (O.chg !== 'Y' || !D.venCd) { go(null); return; }
  /* 단가변동(예) — 이 거래처의 직전 판매단가를 품목마다 읽는다(기존 엔드포인트, 한꺼번에) */
  saPrtPrev(D).then(go).catch(function(){ go(null); });
}
/* 직전 판매단가 map {prodCd: 단가} — 지금 전표(같은 판매일자)는 건너뛴다 */
function saPrtPrev(D){
  var ymd = String(D.dt||'').replace(/-/g,''), seen = {}, cds = [];
  D.rows.forEach(function(o){ if(!seen[o.prodCd]){ seen[o.prodCd]=1; cds.push(o.prodCd); } });
  return Promise.all(cds.map(function(cd){
    return post('/mangr/salesPriceHist.do','prodCd='+encodeURIComponent(cd)+'&remark='+encodeURIComponent(D.venCd))
      .then(function(r){ return r.json(); })
      .then(function(j){
        var l = (j&&j.data)||[];
        for (var i=0;i<l.length;i++){ if (String(l[i].spec||'') !== ymd) return {cd:cd, p:n(l[i].unitPrice)}; }
        return {cd:cd, p:null};
      }).catch(function(){ return {cd:cd, p:null}; });
  })).then(function(a){ var m={}; a.forEach(function(x){ if(x.p!=null) m[x.cd]=x.p; }); return m; });
}
/* 지금 화면의 전표 한 장 — 저장 여부와 무관하게 <보이는 그대로> 찍는다 */
function saPrtData(){
  var t     = saCalc();
  var venCd = document.getElementById('saVenNm').dataset.cd || '';
  var ven   = _vendors.filter(function(x){ return String(x.vendorCd)===String(venCd); })[0] || {};
  var pay   = n(document.getElementById('saPayAmt').value);
  var dc    = n(document.getElementById('saDcAmt').value);
  /* 전잔고 = 현잔고 − (이 전표가 이미 반영해 둔 금액). 신규 전표는 _curNet=0 이라 현잔고 그대로 */
  var before = n(document.getElementById('saBalNow').textContent) - _curNet;
  return { dt: document.getElementById('saDt').value,
           no: document.getElementById('saNo').value,
           dlvDt: document.getElementById('saDlvDt').value,
           venCd: venCd, ven: ven,
           venNm: document.getElementById('saVenNm').value,
           mgrNm: document.getElementById('saMgrNm').value,
           whNm : saWhNmTxt(),
           remark: document.getElementById('saRemark').value,
           payGb: document.getElementById('saPayGb').value,
           pay: pay, dc: dc, t: t,
           rows: _rows.filter(function(o){ return o.prodCd; }),
           balBefore: before, balAfter: before + t.tot - pay - dc };
}
/* ★명세서를 그리는 코드는 [asset/js/stmt-sheet.js] 한 곳에 있다 (2026-09-09) —
     공개 링크(/pub/stmt.do?t=토큰)가 <같은 파일>로 그린다. 여기서는 화면 값을 그 모양으로 넘기기만 한다.
   ⚠양식(칸·머리표·하단)을 고칠 일이 있으면 이 파일이 아니라 stmt-sheet.js 를 고칠 것 —
     두 벌로 두면 <거래처에 보낸 명세서>와 <내가 찍은 명세서>가 조용히 달라진다. */
function saPrtHtml(D,O,S,prev,doPrint){
  /* 정렬 '조회번호' = 상품마스터의 조회순서(SORT_ORD) — 그 표만 만들어 넘긴다(렌더러는 상품마스터를 모른다) */
  if (!D.sortMap){
    D.sortMap = {};
    _prods.forEach(function(p){ if (D.sortMap[p.prodCd]==null) D.sortMap[p.prodCd] = p.sortOrd; });
  }
  /* 바코드 칸(2026-09-11) — 낱개바코드, 없으면 박스바코드. 렌더러는 상품마스터를 모르므로 표만 넘긴다 */
  if (!D.bcMap){
    D.bcMap = {};
    _prods.forEach(function(p){ var b = p.unitBarcode || p.boxBarcode; if (b && D.bcMap[p.prodCd]==null) D.bcMap[p.prodCd] = b; });
  }
  return konetStmt.doc(D, O, S, prev, { autoPrint: !!doPrint });
}
/* ══════════════════════════════════════════════════════════════════════════
   거래명세서 보내기 — 💬 카톡 · ✉ 이메일 · 🔗 링크  (2026-09-09 요청)

   ★발주서(poReg)와 **똑같은 방식**이다(사용자 확정 「발주서에서 했으니 그대로」) —
     카카오는 파일을 붙일 수 없어 «로그인 없이 그 전표 하나만 보는 공개 주소»를 만들어 링크로 보낸다.
     주소 = /pub/stmt.do?t=토큰 · 토큰은 **처음 보낼 때** 발급되고 이후 바뀌지 않는다
     (이미 보낸 링크가 살아 있어야 하므로). 링크를 죽이려면 그 전표의 SHARE_TOKEN 을 지운다.
   ★저장된 전표만 보낼 수 있다 — 링크가 그 전표를 가리키기 때문. 저장 전이면 단추를 잠근다.
   ★이메일은 `saMailSend()` **한 곳**이 갈래를 정한다 :
       메일 계정(mail.properties)이 채워져 있으면 → 서버가 직접 발송(위너넷 방식)
       비어 있으면                                 → 메일 프로그램(mailto)
     계정이 생기면 이 함수 하나만 보면 된다 — 화면은 안 건드린다. */
var KAKAO_KEY = '${kakaoJsKey}', SHARE_BASE = '${shareBase}';
var _shareUrl = '';          // 지금 전표의 공개 주소(발급받아 두면 다시 안 부른다)
var _mailReady = null;       // 서버 발송이 되는가 — /mangr/mailReady.do 로 한 번 묻는다
var _mailFrom  = '';         // 보내는 계정 — 인증 실패(535) 안내에서 «어느 계정을 고쳐야 하는지» 알려 준다
var _mailPwFrom = '';        // 그 비밀번호가 «어디서» 오는가 — 실행옵션 / 파일 (값은 서버가 안 보낸다)

function saShareOn(){        // 보내기 단추 켜고 끄기 — 저장된 전표만
  var ok = !!(_cur && _cur.saleSeq);
  ['saPrtKakao','saPrtMail','saPrtLink'].forEach(function(id){
    var b=document.getElementById(id); if(b) b.disabled = !ok;
  });
  var el = document.getElementById('saShareInfo');
  /* 「위에서 고른 조건 그대로 나간다」를 한 줄로 알린다 (2026-09-10) — 종전에는 고정이라 미리보기와 달랐다 */
  if (el) el.innerHTML = ok
    ? ('위 조건 그대로 보냅니다'
       + (n(_cur.shareCnt) > 0
            ? ' · 이미 <b>'+fmt(_cur.shareCnt)+'번</b> 보냈습니다'+(_cur.lastShareDttm ? ' · '+esc(String(_cur.lastShareDttm).slice(0,16)) : '')
            : ''))
    : '<b style="color:#c0392b">저장한 뒤에 보낼 수 있습니다</b>';
}
/* 공개 주소 받기 — 없으면 서버가 그 자리에서 발급한다 */
function saShareUrl(){
  if (!(_cur && _cur.saleSeq)) { swErr('먼저 전표를 저장하세요.'); return Promise.reject(); }
  if (_shareUrl) return Promise.resolve(_shareUrl);
  return post('/mangr/salesTrxShare.do','saleSeq='+encodeURIComponent(_cur.saleSeq))
    .then(function(r){ return r.json(); })
    .then(function(j){
      if (!j || j.error || !j.url) throw new Error((j&&j.error)||'주소를 만들지 못했습니다.');
      _shareUrl = j.url;
      _cur.shareCnt = n(_cur.shareCnt)+1; saShareOn();
      return _shareUrl;
    });
}
function saShareTitle(){
  return '거래명세서 — '+(document.getElementById('saVenNm').value||'')
       + ' '+document.getElementById('saDt').value
       + (document.getElementById('saNo').value ? ' / '+document.getElementById('saNo').value : '');
}
/* ── 📨 전송이력 (2026-09-10) — 공용 [asset/js/send-hist.js] · 발주서와 같은 표(TBL_SEND_HIST) ──
   ★기록과 조회가 **같은 함수**(saHistDoc)로 «지금 전표»를 만든다 — 두 곳이 어긋나면
     보낸 줄을 그 전표 이력에서 못 찾는다.
   ★서버가 직접 보내는 이메일은 <서버가> 남긴다(stmtMailSend.do, 성공·실패 둘 다) —
     여기서 또 부르면 한 번 보낸 것이 두 줄이 된다. 화면은 카톡·링크·메일프로그램만 남긴다. */
function saHistDoc(){
  return { docGb   : 'STMT',
           docSeq  : (_cur && _cur.saleSeq) || 0,
           docDt   : document.getElementById('saDt').value,
           docNo   : document.getElementById('saNo').value,
           vendorCd: document.getElementById('saVenNm').dataset.cd || '',
           vendorNm: document.getElementById('saVenNm').value || '',
           totAmt  : n(String(document.getElementById('tTot').textContent||'').replace(/,/g,'')) };
}
/* 보낸 사실 남기기 — 실패해도 흐름을 막지 않는다(공용 스크립트가 늘 resolve 한다) */
function saHistLog(gb, extra){
  if (!window.konetSendHist) return;
  var o = saHistDoc(); o.sendGb = gb;
  if (extra) for (var k in extra) o[k] = extra[k];
  konetSendHist.log(o);
}
/* 읽음·열람 열쇠 (2026-09-10) — 보낼 때마다 새 열쇠를 만들어 주소 뒤에 &s= 로 붙인다.
   받는 쪽이 그 주소를 열면 공개 페이지가 «이 전송 한 줄»의 열람을 올린다. 공개 주소(토큰)는 그대로다. */
function saHistTag(u){
  var k = window.konetSendHist ? konetSendHist.key() : '';
  return { k:k, u:(k ? konetSendHist.tag(u, k) : u) };
}
/* 📨 전송이력 창 — 재전송·다른 전표 열기는 이 화면의 함수로 돌아온다 (2026-09-10 「재전송 가능하게」) */
function saSendHist(){
  if (!window.konetSendHist){ swErr('전송이력을 불러오지 못했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">새로고침 뒤 다시 눌러 보세요.</span>'); return; }
  var o = saHistDoc();
  o.onResend = function(row){
    /* 같은 수단으로 다시 — 서버 발송·메일프로그램·Gmail·복사는 모두 «메일 창»에 받는 곳·제목·메모를 채워 연다
       (실제 보내기는 사람이 [이메일발송]을 눌러야 나간다 — 조용히 한 번 더 나가지 않게) */
    var gb = String(row.sendGb||'');
    if (gb === 'KAKAO')      saShareKakao();
    else if (gb === 'LINK')  saShareLink();
    else saMailOpen({ to:row.sendTo||'', subj:row.subject||'', memo:row.memo||'' });
  };
  o.onOpenDoc = function(seq){
    /* 그 전표를 화면에 올린 뒤 이력 창을 다시 연다 — 목록에 있으면 목록 줄 강조까지 같이 */
    var i = -1; _list.forEach(function(x, k){ if (String(x.saleSeq) === String(seq)) i = k; });
    var after = function(){ saSendHist(); };
    if (i >= 0){ saPick(i); setTimeout(after, 400); return; }
    post('/mangr/salesTrxDetail.do','saleSeq='+encodeURIComponent(seq)).then(function(r){ return r.json(); })
      .then(function(j){ var d=j&&j.data; if(!d){ swErr('그 전표를 찾을 수 없습니다(삭제됐을 수 있습니다).'); return; } saApply(d); after(); })
      .catch(function(){ swErr('전표를 여는 중 오류가 났습니다.'); });
  };
  konetSendHist.open(o);
}
/* 🔗 링크 복사 — 카톡·문자 어디에나 붙여 넣을 수 있다(카드 미리보기는 og: 태그로 뜬다) */
/* ★링크 복사는 <전송>이 아니라 전송이력에 남기지 않는다 (2026-09-10 「링크복사는 전송내역이 아니지 않나요」) —
   주소를 손에 쥔 것뿐, 누구에게 보냈는지 우리 쪽에서 알 길이 없다. 그래서 읽음·열람 꼬리표도 안 붙인다(토큰 주소 그대로). */
function saShareLink(){
  saShareUrl().then(function(u0){
    var u = u0 + saShareOptQs();          /* 지금 고른 출력 조건 그대로 (2026-09-10) */
    var done=function(){
      swOk('명세서 주소를 복사했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">붙여 넣으면 거래처가 <b>로그인 없이</b> 봅니다.</span><br><span style="font-size:11.5px;color:#6b7a89;word-break:break-all">'+esc(u)+'</span>'); };
    if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(u).then(done, function(){ saCopyFallback(u); done(); });
    else { saCopyFallback(u); done(); }
  }).catch(function(e){ if(e&&e.message) swErr(esc(e.message)); });
}
function saCopyFallback(txt){
  var t=document.createElement('textarea'); t.value=txt;
  t.style.position='fixed'; t.style.left='-9999px'; document.body.appendChild(t);
  t.select(); try{ document.execCommand('copy'); }catch(e){} document.body.removeChild(t);
}
/* 💬 카톡 — 발주서와 같은 카카오 「공유하기」 카드. 키가 없으면 링크 복사로 넘긴다 */
function saShareKakao(){
  saShareUrl().then(function(u0){
    /* 출력 조건(&o=) 을 먼저 붙이고 그 위에 읽음·열람 열쇠(&s=) — 카드가 여는 주소가 곧 보낸 명세서다 */
    var t = saHistTag(u0 + saShareOptQs()), u = t.u;
    if (!window.Kakao || !KAKAO_KEY){
      swAlert('카카오 공유 설정이 없어 <b>링크 복사</b>로 보냅니다.<br><span style="font-size:12px;color:#6b7a89">kakao.properties 의 kakao.js.key 를 채우고 Kakao Developers 에 이 사이트 도메인을 등록하면 카드로 보내집니다.</span>');
      saShareLink(); return;
    }
    try{ if(!Kakao.isInitialized()) Kakao.init(KAKAO_KEY); }
    catch(e){ swErr('카카오 초기화 실패 — 링크 복사로 보내세요.'); saShareLink(); return; }
    try{
      Kakao.Share.sendDefault({
        objectType:'text',
        text: saShareTitle()+'\n합계 '+document.getElementById('tTot').textContent+'원',
        link: { webUrl:u, mobileWebUrl:u },
        buttonTitle:'명세서 보기'
      });
      saHistLog('KAKAO', { shareUrl:u, trackKey:t.k });
    }catch(e){ saHistLog('KAKAO', { shareUrl:u, trackKey:t.k, resultGb:'FAIL', errMsg:e.message });
      swErr('카카오 공유 실패 — 링크 복사로 보내세요.<br><span style="font-size:12px">'+esc(e.message)+'</span>'); }
  }).catch(function(e){ if(e&&e.message) swErr(esc(e.message)); });
}

/* ── ✉ 이메일 발송 창 ─────────────────────────────────────────────── */
/* pre = {to, subj, memo} — 전송이력 [↻ 재전송] 이 같은 받는 곳·제목·메모를 채워 연다 (2026-09-10). 없으면 종전대로 */
function saMailOpen(pre){
  if (!(_cur && _cur.saleSeq)) { swErr('먼저 전표를 저장하세요.'); return; }
  var venCd = document.getElementById('saVenNm').dataset.cd || '';
  var ven   = _vendors.filter(function(x){ return String(x.vendorCd)===String(venCd); })[0] || {};
  document.getElementById('saMailWho').textContent =
      '— ' + (document.getElementById('saVenNm').value||'') + ' · ' + document.getElementById('saDt').value
      + (document.getElementById('saNo').value ? ' / '+document.getElementById('saNo').value : '');
  /* 저장된 주소 = 거래처 마스터 EMAIL(여럿이면 세미콜론·쉼표로 갈라 담겨 있다) */
  var list = String(ven.email||'').split(/[;,]/).map(function(x){ return x.trim(); }).filter(function(x){ return x; });
  var sel = document.getElementById('mailPick');
  sel.innerHTML = '<option value="">직접입력</option>'
                + list.map(function(x){ return '<option value="'+esc(x)+'">'+esc(x)+'</option>'; }).join('');
  document.getElementById('mailTo').value = list[0] || '';
  if (list.length) sel.value = list[0];
  document.getElementById('mailSave').checked = false;
  document.getElementById('mailSubj').value = saShareTitle();
  document.getElementById('mailMemo').value = '';
  if (pre && typeof pre === 'object'){          /* 재전송 — 지난번 그대로 채운다(보내기는 사람이 누른다) */
    if (pre.to)   { document.getElementById('mailTo').value = pre.to; sel.value = (list.indexOf(pre.to) >= 0) ? pre.to : ''; }
    if (pre.subj)   document.getElementById('mailSubj').value = pre.subj;
    if (pre.memo)   document.getElementById('mailMemo').value = pre.memo;
  }
  document.getElementById('saMailPop').classList.add('on');
  saMailHint();
  setTimeout(function(){ document.getElementById('mailTo').focus(); }, 30);
}
function saMailClose(){ document.getElementById('saMailPop').classList.remove('on'); }
function saMailPick(){
  var v = document.getElementById('mailPick').value;
  if (v) document.getElementById('mailTo').value = v;
}
/* 서버 발송이 되는지 한 번만 물어 안내문을 정한다 */
function saMailHint(){
  var el = document.getElementById('mailHint');
  var draw = function(){
    el.innerHTML = _mailReady
      ? '[이메일발송] 을 누르면 <b>서버가 바로 보냅니다.</b> 본문에는 안내와 <b>[명세서 보기]</b> 단추(로그인 없이 열리는 주소)가 들어갑니다.'
      : '메일 계정이 아직 설정되지 않아 [이메일발송] 은 <b>이 PC 의 메일 프로그램</b>(Outlook 등)을 엽니다 — 열린 창에서 [보내기]를 누르세요.'
        + '<br>네이버·지메일 같은 웹메일만 쓰시면 창이 안 열릴 수 있습니다. 그때는 <b>[Gmail 로 열기]</b> 나 <b>[📋 내용 복사]</b> 를 쓰세요.';
  };
  if (_mailReady !== null) { draw(); return; }
  el.textContent = '메일 설정을 확인하는 중…';
  post('/mangr/mailReady.do','').then(function(r){ return r.json(); })
    .then(function(j){ _mailReady = !!(j&&j.ready); _mailFrom = (j&&j.from)||''; _mailPwFrom = (j&&j.pwFrom)||''; draw(); })
    .catch(function(){ _mailReady = false; draw(); });
}
/* 「저장」 체크 — 그 주소를 거래처 마스터 EMAIL 에 남긴다(이미 있으면 그대로 둔다) */
function saMailKeep(to){
  if (!document.getElementById('mailSave').checked) return Promise.resolve();
  var venCd = document.getElementById('saVenNm').dataset.cd || '';
  if (!venCd) return Promise.resolve();
  var ven  = _vendors.filter(function(x){ return String(x.vendorCd)===String(venCd); })[0];
  var list = String((ven&&ven.email)||'').split(/[;,]/).map(function(x){ return x.trim(); }).filter(function(x){ return x; });
  to.split(/[;,]/).map(function(x){ return x.trim(); }).filter(function(x){ return x; })
    .forEach(function(x){ if (list.indexOf(x) < 0) list.push(x); });
  var val = list.join(';');
  return post('/vendor/vendorEmailSave.do','vendorCd='+encodeURIComponent(venCd)+'&email='+encodeURIComponent(val))
    .then(function(r){ if(r.ok && ven) ven.email = val; })   // 화면의 거래처 목록도 같이 맞춘다
    .catch(function(){});
}
function saMailArgs(){
  var to = (document.getElementById('mailTo').value||'').trim();
  if (!to) { swErr('받는 사람 이메일을 넣으세요.'); return null; }
  if (to.indexOf('@') < 0) { swErr('이메일 주소가 아닌 것 같습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(to)+'</span>'); return null; }
  return { to:to, subj:(document.getElementById('mailSubj').value||saShareTitle()),
           memo:(document.getElementById('mailMemo').value||'') };
}
/* 메일 본문(메일 프로그램·복사용) — 서버 발송일 때는 서버가 같은 내용을 HTML 로 만든다 */
function saMailBody(a, url){
  return (document.getElementById('saVenNm').value||'') + ' 귀하\n\n'
       + '거래명세서를 보내 드립니다.\n'
       + (a.memo ? '\n'+a.memo+'\n' : '')
       + '\n· 일자 : ' + document.getElementById('saDt').value
       +   ' (' + (document.getElementById('saNo').value||'') + ')'
       + '\n· 합계금액 : ' + document.getElementById('tTot').textContent + ' 원'
       + '\n\n아래 주소를 누르면 로그인 없이 명세서를 보실 수 있습니다.\n' + url + '\n';
}
/* ★[이메일발송] — 갈래를 정하는 단 한 곳.
     · 메일 계정이 있으면 서버가 직접 보낸다(위너넷 방식)
     · 없으면 이 PC 의 메일 프로그램을 연다 */
/* ★보내는 동안 잠근다 (2026-09-10 「보내고 있다 메시지가 없어서 계속 누름」) — 서버 발송은 SMTP 왕복으로 몇 초 걸리는데
     아무 표시가 없어 사람이 또 눌렀고, 누른 횟수만큼 메일이 다 나갔다(같은 명세서 7통).
     ⇒ 누르는 순간 `_mailBusy` 를 세우고 단추를 「⏳ 보내는 중…」으로 잠근다. 끝나면(성공·실패 모두) 되돌린다. */
var _mailBusy = false;
function saMailBusy(on){
  _mailBusy = !!on;
  var b = document.getElementById('mailSendBtn');
  if (b){ b.disabled = _mailBusy; b.textContent = _mailBusy ? '⏳ 보내는 중…' : '이메일발송'; }
  ['saMailPop'].forEach(function(id){ var p=document.getElementById(id); if(p) p.style.cursor = _mailBusy ? 'progress' : ''; });
  var h = document.getElementById('mailHint');
  if (h && _mailBusy) h.innerHTML = '<b style="color:#137a6c">⏳ 서버가 메일을 보내는 중입니다 — 잠시만 기다리세요.</b> (다시 누르지 않아도 됩니다)';
  if (h && !_mailBusy) saMailHint();
}
function saMailSend(){
  if (_mailBusy) return;                       /* 이미 보내는 중 — 두 번째 클릭은 버린다 */
  var a = saMailArgs(); if (!a) return;
  saMailBusy(true);
  saShareUrl().then(function(u0){
    /* 출력 조건 (2026-09-10) — 서버 발송은 <서버가> 주소를 만들므로 조건을 넘겨서 붙이게 하고,
       메일 프로그램·Gmail·복사는 여기서 만든 주소에 그대로 붙인다. 글자는 한 곳(saShareOpt)에서 나온다. */
    var so = saShareOpt(), url = u0 + '&o=' + encodeURIComponent(so.o) + (so.b ? '&b='+encodeURIComponent(so.b) : '');
    return saMailKeep(a.to).then(function(){
      if (_mailReady){
        return post('/mangr/stmtMailSend.do',
                    'saleSeq='+encodeURIComponent(_cur.saleSeq)+'&to='+encodeURIComponent(a.to)
                    +'&subject='+encodeURIComponent(a.subj)+'&memo='+encodeURIComponent(a.memo)
                    +'&opt='+encodeURIComponent(so.o)+'&bal='+encodeURIComponent(so.b))
          .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; }); })
          .then(function(){ saMailBusy(false); saMailClose(); swOk('<b>'+esc(a.to)+'</b><br>이메일을 보냈습니다.'); });
      }
      saMailBusy(false);
      /* 계정이 없을 때 — 메일 프로그램으로.
         ★전송이력에 남기지 않는다 (2026-09-10 「이것도 실제 받은 게 이메일이 아닌데」) — 창을 열어 준 것뿐,
           실제 발송은 그 창에서 사람이 하고 우리 서버는 그 사실을 모른다. 이력 = <실제로 나간 것>만(카톡·서버 발송). */
      var href = 'mailto:'+encodeURIComponent(a.to)
               + '?subject='+encodeURIComponent(a.subj)
               + '&body='+encodeURIComponent(saMailBody(a, url));
      location.href = href;
      saMailClose();
      swAlert('메일 프로그램을 열었습니다 — 열린 창에서 <b>[보내기]</b>를 누르세요.<br><span style="font-size:12.5px;color:#3d4d5c">아무 창도 안 열리면 <b>[Gmail 로 열기]</b> 나 <b>[📋 내용 복사]</b> 를 쓰세요.</span>');
    });
  }).catch(function(e){
    saMailBusy(false);
    var m = (e && e.message) ? String(e.message) : '';
    /* ★답이 안 왔으면 «서버는 어떻게 됐나»를 되물어 본다 (2026-09-10 실측) —
         서버는 보낸 결과를 성공·실패 <모두> 전송이력에 남기는데, 그 사이 응답만 끊기면
         화면은 이유를 모른 채 「답이 오지 않았습니다」만 말한다. 실제로 그렇게 떠서
         «네이버가 계정을 거부(535)» 라는 사실을 서버 로그·DB 까지 뒤져서야 알았다.
       ⇒ 이력 한 줄만 읽으면 화면이 그 자리에서 진짜 사유를 말할 수 있다(나갔는지 아닌지까지). */
    if (/failed to fetch|networkerror|load failed|aborted/i.test(m)){
      saMailWhy().then(function(x){
        if (!x) { swErr(saMailErrMsg(e)); return; }
        if (String(x.resultGb||'') === 'FAIL'){ swErr(saMailErrMsg({ message: x.errMsg || '' })); return; }
        /* 서버는 보냈다 — 응답만 못 온 것이다. 또 누르면 같은 명세서가 한 번 더 나간다 */
        saMailClose();
        swOk('<b>'+esc(String(x.sendTo||''))+'</b><br>이메일은 <b>나갔습니다</b>.<br><span style="font-size:12.5px;color:#3d4d5c">응답만 늦게 끊겼을 뿐입니다 — 다시 누르지 마세요(<b>[📨 전송이력]</b>에 남아 있습니다).</span>');
      });
      return;
    }
    swErr(saMailErrMsg(e));
  });
}
/* 방금 이 전표로 나간 «이메일 한 줄» — 전송이력에서 5분 안쪽의 가장 최근 것 (2026-09-10).
   못 읽어도 흐름을 막지 않는다(그때는 종전대로 「답이 오지 않았습니다」). */
function saMailWhy(){
  if (!(_cur && _cur.saleSeq)) return Promise.resolve(null);
  return post('/mangr/sendHistList.do','docGb=STMT&docSeq='+encodeURIComponent(_cur.saleSeq))
    .then(function(r){ return r.json(); })
    .then(function(j){
      var l = (j && j.data) || [];                    /* SEND_SEQ 내림차순 — 앞이 가장 최근 */
      /* ★때를 «글자»로 견준다 — REG_DTTM 이 'YYYY-MM-DD HH:MM:SS' 문자열이라 그대로 크기 비교가 된다
           (매퍼도 fromDt/toDt 를 이렇게 견준다). Date.parse 는 브라우저마다 이 꼴을 다르게 읽어
           **못 읽으면 지난번 줄을 이번 것으로 오해**한다 — 그러면 안 나간 메일을 「나갔습니다」로 말하게 된다. */
      var d = new Date(Date.now() - 5*60*1000), p2 = function(v){ return ('0'+v).slice(-2); };
      var cut = d.getFullYear()+'-'+p2(d.getMonth()+1)+'-'+p2(d.getDate())
              + ' '+p2(d.getHours())+':'+p2(d.getMinutes())+':'+p2(d.getSeconds());
      for (var i = 0; i < l.length; i++){
        if (String(l[i].sendGb||'') !== 'EMAIL') continue;
        var w = String(l[i].regDttm||'');
        return (w.length === 19 && w >= cut) ? l[i] : null;   /* 모르겠으면 아무 말도 안 한다(안전한 쪽) */
      }
      return null;
    }).catch(function(){ return null; });
}
/* 실패 안내 (2026-09-10) — 메일 오류 글자는 험해서 그대로 보여 주면 무슨 일인지 알 수 없다.
   실제로 「Failed to fetch」 한 줄만 떠서 **원인을 서버 로그·전송이력까지 뒤져야** 했다.
   ★이 둘은 뜻이 아주 다르다 :
     · fetch 가 깨짐(Failed to fetch) = 서버 응답이 <끊긴> 것 — 메일은 **이미 나갔을 수도 있다**(서버는 계속 보내는 중일 수 있다).
       ⇒ 다시 누르기 전에 [📨 전송이력]을 봐야 한다(같은 명세서를 두 번 보내지 않게).
     · 535 = 메일 서버가 <계정·비밀번호를 거부> 한 것 — 받는 주소와 상관없이 아무것도 못 나간다.
       ⇒ 보내는 계정의 **앱 비밀번호**를 다시 넣어야 한다. 그전까지는 [Gmail 로 열기]·[📋 내용 복사] 가 길이다. */
function saMailErrMsg(e){
  var m = (e && e.message) ? String(e.message) : '';
  if (/failed to fetch|networkerror|load failed|aborted/i.test(m))
    return '서버에서 답이 오지 않았습니다.<br><span style="font-size:12.5px;color:#3d4d5c">메일이 <b>이미 나갔을 수도</b> 있습니다 — <b>[📨 전송이력]</b>에서 확인한 뒤 다시 보내세요.</span>';
  if (/\b535\b|username and password not accepted|authentication failed/i.test(m)){
    /* ★「지금 쓰는 비밀번호가 어디서 오는가」를 같이 적는다 (2026-09-10) — 실행옵션이 파일보다 우선이라
         새 WAR 를 올려도 <옛 실행옵션>이 걸려 있으면 조용히 그쪽이 쓰인다. 고칠 자리를 못 찾는 이유가 이것이다. */
    var wh = (_mailPwFrom === '실행옵션') ? '지금 비밀번호는 <b>톰캣 실행옵션</b>(-Dmail.smtp.password)에서 옵니다 — <b>파일을 고쳐도 안 바뀝니다.</b>'
           : (_mailPwFrom === '톰캣설정파일') ? '지금 비밀번호는 <b>톰캣 conf\\konet-mail.properties</b> 에서 옵니다 — 거기 한 줄을 고치면 됩니다.'
           : (_mailPwFrom === '파일')     ? '지금 비밀번호는 <b>mail.properties 파일</b>에서 옵니다.'
           : '';
    return '메일 계정이 거부됐습니다 <b>(535 인증 실패)</b>.<br><span style="font-size:12.5px;color:#3d4d5c">보내는 계정(<b>'+esc(String(_mailFrom||'메일 계정'))+'</b>)의 <b>앱 비밀번호</b>를 다시 발급해 넣어야 합니다 — <b>받는 주소와는 상관없습니다.</b>'
         + (wh ? '<br>'+wh : '')
         + '<br>그때까지는 <b>[Gmail 로 열기]</b>·<b>[📋 내용 복사]</b>·<b>[💬 카톡]</b>으로 보내세요.</span>';
  }
  return '보내지 못했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">'+esc(m||'알 수 없는 오류')+'</span>';
}
/* Gmail 쓰기 창 — 웹메일만 쓰는 경우의 길 */
function saMailGmail(){
  var a = saMailArgs(); if (!a) return;
  saShareUrl().then(function(u0){
    var url = u0 + saShareOptQs();        /* 지금 고른 출력 조건 그대로 (2026-09-10) */
    return saMailKeep(a.to).then(function(){
      /* Gmail 창도 메일 프로그램과 같다 — 열어 준 것뿐이라 이력에 남기지 않는다 (2026-09-10) */
      window.open('https://mail.google.com/mail/?view=cm&fs=1'
        + '&to='+encodeURIComponent(a.to)
        + '&su='+encodeURIComponent(a.subj)
        + '&body='+encodeURIComponent(saMailBody(a, url)), '_blank');
      saMailClose();
    });
  }).catch(function(e){ if(e&&e.message) swErr(esc(e.message)); });
}
/* 📋 내용 복사 — 네이버·다음 등 어떤 메일에도 붙여 넣을 수 있게 */
function saMailCopy(){
  var a = saMailArgs(); if (!a) return;
  saShareUrl().then(function(u0){
    var url = u0 + saShareOptQs();        /* 지금 고른 출력 조건 그대로 (2026-09-10) */
    /* 내용 복사도 링크 복사와 같은 성격(붙여 넣기 전까지는 보낸 것이 아니다) — 이력에 남기지 않는다 (2026-09-10) */
    var txt = '받는사람: '+a.to+'\n제목: '+a.subj+'\n\n'+saMailBody(a, url);
    var done = function(){
      swOk('메일 내용을 복사했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">쓰던 메일(네이버·다음 등)에 붙여 넣으세요.</span>'); };
    if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(txt).then(done, function(){ saCopyFallback(txt); done(); });
    else { saCopyFallback(txt); done(); }
  }).catch(function(e){ if(e&&e.message) swErr(esc(e.message)); });
}

/* 전역 리스너 — 그리드 키 위임, 스크롤 시 드롭다운 닫기, 저장/신규 단축키.
   (함수 선언은 hoisting 되므로 init 보다 뒤에 있어도 안전하다) */
/* 거래처 코드 칸 — saVenNm 의 data-cd 가 바뀔 때마다 따라 적는다 (2026-10-19) */
(function saVenCdWatch(){
  var v=document.getElementById('saVenNm'), c=document.getElementById('saVenCd'); if(!v||!c) return;
  var sync=function(){ c.value=v.dataset.cd||''; };
  if(window.MutationObserver) new MutationObserver(sync).observe(v, { attributes:true, attributeFilter:['data-cd'] });
  v.addEventListener('input', function(){ setTimeout(sync, 0); }); sync();
})();
(function saKbdBind(){
  var b = document.getElementById('saBody');
  if (b) b.addEventListener('keydown', saGridKey);
  var g = document.getElementById('saGridWrap');
  if (g) g.addEventListener('scroll', saPinClose);
  window.addEventListener('resize', saPinClose);
  document.addEventListener('keydown', function(e){
    if ((e.ctrlKey || e.metaKey) && (e.key === 's' || e.key === 'S')) { e.preventDefault(); saSave(); }
    else if (e.altKey && (e.key === 'n' || e.key === 'N')) { e.preventDefault(); saNew(); }
    /* ESC = 상품 선택 팝업 닫기(2026-08-05 요청, 매입등록과 동일) — 한글 조합 중 ESC 는 IME 취소라 건드리지 않는다 */
    else if (e.key === 'Escape' && !e.isComposing){
      var p = document.getElementById('saProdPop');
      if (p && p.classList.contains('on')) { e.preventDefault(); saProdClose(); }
      var b = document.getElementById('saBatchPop');
      if (b && b.classList.contains('on')) { e.preventDefault(); saBatchClose(); }
      /* ✉ 이메일 창이 조건 창 위에 뜨므로 먼저 닫는다 */
      var mp = document.getElementById('saMailPop');
      if (mp && mp.classList.contains('on')) { e.preventDefault(); saMailClose(); return; }
      var pr = document.getElementById('saPrtPop');
      if (pr && pr.classList.contains('on')) { e.preventDefault(); saPrtClose(); }
      /* 💬 카톡 주문 창은 ESC 로 닫지 않는다 (2026-09-05 「닫기를 눌러야 닫히게」) — 위에 뜬 거래처·상품 팝업만 ESC 로 닫힌다 */
    }
  });
})();
</script>

<%-- 노트북(1366×768·1440×900) 대응 공통 CSS — 2026-08-02 추가.
     ★이 화면은 <head> 가 없는 조각 JSP 라 문서 맨 끝에 둔다 — 위 <style> 보다 뒤에 와야 값이 덮인다. --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-notebook.css">
<%-- ★공통 UI 보정 (2026-08-21) — 단추 글자 두 줄 접힘 방지 + [글자 축소/확대] 단추 모양.
     화면 크기와 무관하게 늘 적용된다(위 konet-notebook.css 는 노트북 전용 @media 라 큰 화면에서는 안 걸린다). --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css?v=20260821i">
