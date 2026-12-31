<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<%-- 알림·확인은 프로젝트 공통 표준(ui-message.js) — Swal 신규 사용 금지 --%>
<%-- ★날짜 칸에 [◀][▶][오늘] 을 자동으로 붙인다 (2026-08-17 요청) — 화면 수정 0.
     브라우저 기본 달력의 ↑↓ 는 앞/뒤가 안 읽혀 엉뚱한 달로 넘어가는 일이 잦았다.
     빼려면 그 칸에 data-nonav="1" --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<%-- 칸 폭 조절 — 머리글 오른쪽 경계를 끌면 그 칸이 늘고 준다(더블클릭 = 처음 폭으로).
     표에 data-colrz="이름" 만 주면 걸린다. 폭은 localStorage 에 남아 다음에도 그대로. --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-colresize.js?v=20260907"></script>
<%-- ★[2026-08-20 요청 「글자체도」] 요즘 한국 업무화면에서 쓰는 **Pretendard**.
     맑은 고딕보다 획이 고르고 숫자 폭이 일정해 표에서 자릿수가 맞는다.
     ⚠외부 CDN 이라 못 받으면 **아래 font-family 의 맑은 고딕으로 조용히 내려간다**(화면이 깨지지 않는다).
       사내망에서 막히면 이 <link> 한 줄만 빼면 종전 글자체로 돌아간다. --%>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<%-- 회사 설정(회사 정보 수정 「기능」 ▸ 상품 기본 과세 유형, 2026-09-11) — window.konetSet --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/comp-set.js?v=20260917"></script>
<title>상품코드 등록 (TBL_PROD_MST)</title>
<%-- 상품코드 등록 (2026-08-01 신설)
     ★같은 마스터(TBL_PROD_MST)를 보는 '등록 전용' 화면이다 — 상품(품목)관리와 데이터·엔드포인트가 같다.
       상품(품목)관리는 하단 이력/재고 4탭이 붙은 무거운 화면이라, 코드만 빠르게 넣고 훑는 용도로 이 화면을 나눴다.
     ★서식은 매입/매출 거래처 관리(vendorMng.jsp)와 동일 : 추가·수정·삭제 버튼을 상단 공통 줄에 두고,
       그리드에는 행별 [수정]·[삭제] 버튼을 두지 않는다(행 클릭 = 선택, 더블클릭 = 수정). --%>
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; }
  *{ box-sizing:border-box; }
  /* ★화면 시작 위치·글꼴 통일 (2026-08-03) — 셸(logistics_demo2.jsp)의 .panel 주석 참고 */
  html,body{ margin:0; padding:0; }
  <%-- 글자체 : Pretendard → (못 받으면) 맑은 고딕. 숫자는 표에서 자릿수가 맞도록 폭을 고정한다. --%>
  body{ font-family:'Pretendard Variable',Pretendard,'맑은 고딕','Malgun Gothic',system-ui,sans-serif;
        color:#1f2a37; background:var(--bg); font-size:14px; -webkit-font-smoothing:antialiased; }
  input, select, textarea, button, table{ font-family:inherit; }
  /* ★목록을 화면 아래까지 채운다(2026-08-01 요청) — [고정 머리(제목·검색줄·탭)] + [남는 공간 전부 = 목록] + [하단 페이지줄] 3층.
     페이지 안 행이 화면보다 많으면 목록 칸 안에서만 스크롤된다(머리글은 sticky 로 붙어 있음).
     종전에는 페이지 전체가 흐르는 구조라 목록 아래가 통째로 비어 보였다. */
  html,body{ height:100%; overflow:hidden; }
  /* 위 여백을 줄여 목록을 조금 올렸다(2026-08-04 요청) — 설명줄을 뺀 만큼 표가 더 보인다 */
  .wrap{ padding:8px 11px 10px; height:100%; display:flex; flex-direction:column; min-height:0; }
  .wrap > h2, .wrap > .sub, .wrap > .bar, .wrap > .tabs, .wrap > .pager, .wrap > .pgrip{ flex:0 0 auto; }
  /* ★[2026-09-22] 목록 아래 높이 막대(#pager.pgrip) — 옛 「전체 N건 펼침 · ▲ 접기」 줄 자리. 판매등록 막대(ui-gridgrip.js)와 같은 모양.
       끌면 위 목록 ↔ 아래 매칭코드 창의 경계(--mc-h)가 움직인다 : 아래로 = 목록 늘고 매칭코드 창 줄고 / 위로 = 반대. */
  #pager.pgrip{ position:relative; height:16px; margin-top:4px; display:flex; align-items:center; justify-content:center;
                cursor:ns-resize; user-select:none; border-radius:6px; background:#f3f6f8; }
  #pager.pgrip:hover, #pager.pgrip.on{ background:#dff0eb; }
  #pager.pgrip i{ display:block; width:64px; height:4px; border-radius:2px; background:#b9c6d2; pointer-events:none; }
  #pager.pgrip:hover i, #pager.pgrip.on i{ background:#137a6c; }
  #pager.pgrip .pg-bt{ position:absolute; right:4px; top:0; display:flex; gap:4px; }
  #pager.pgrip .pg-bt b{ height:16px; line-height:14px; padding:0 7px; font-size:11px; font-weight:700; color:#37475a;
                         background:#fff; border:1px solid #cfd8e3; border-radius:4px; cursor:pointer; white-space:nowrap; }
  #pager.pgrip .pg-bt b:hover{ border-color:#137a6c; color:#137a6c; }
  h2{ margin:0 0 2px; font-size:20px; }
  .sub{ color:#9aa7b3; font-size:12px; margin-bottom:8px; }
  /* ★[2026-08-18 요청] 검색·단추 줄과 아래 탭 줄 사이 **간격을 준다**(12 → 18 → 24px) —
       두 줄이 붙어 있어 한 덩어리로 읽혔다. 여기 한 값만 고치면 된다. */
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; margin-bottom:24px; }
  .bar input.search{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 10px; font-size:13px; width:280px; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:8px; padding:0 14px; cursor:pointer; font-size:13px; font-weight:500; color:#37475a; }
  .btn:hover{ border-color:var(--teal); }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .btn-danger{ color:#c0392b; border-color:#e3b4ae; }
  .cnt{ margin-left:8px; color:#6b7a89; font-size:12.5px; }
  .tabs{ display:flex; gap:4px; margin-bottom:10px; border-bottom:2px solid #e2e8e6; }
  .tabs .t{ height:32px; padding:0 14px; border:1px solid #dfe6e3; border-bottom:none; background:#f1f5f4; border-radius:8px 8px 0 0; cursor:pointer; font-size:13px; font-weight:700; color:#5a6b7a; }
  .tabs .t.on{ background:var(--teal); color:#fff; border-color:var(--teal); }
  /* 남는 세로 공간을 목록이 다 먹는다 — 넘치는 행은 여기서만 스크롤(페이지 버튼은 항상 아래에 보인다) */
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; overflow:auto; flex:1 1 auto; min-height:120px; }
  /* 스크롤해도 머리글은 남아야 한다. z-index 없으면 행이 머리글 위로 그려진다 */
  .card thead th{ position:sticky; top:0; z-index:3; }
  /* ★[2026-08-20 「다듬기」] 화면 규칙에 맞춘다(칸 순서·조작은 그대로) :
       ① 값은 보통 굵기 — 표 전체가 700 이라 어디가 중요한지 구분이 안 됐다(코드·금액만 500).
       ② 숫자는 자릿수 고정(tabular-nums) — 세로로 자릿수가 맞아 눈으로 검산된다.
       ③ 머리글은 한 겹 선으로 — 안쪽 그림자(inset)로 굵은 밑줄을 그리던 것을 뗀다. */
  <%-- ★★[2026-08-20 사용자 지정 콘셉] **그리드는 세로선이 있는 격자** —
       머리글 가운데 정렬 · 칸마다 세로 구분선 · 금액은 오른쪽 + 자릿수 고정 · 고른 줄은 옅게 강조.
       (앞서 「표는 가로선만」으로 뒀던 것은 이 결정으로 대체된다.) --%>
  table{ width:100%; border-collapse:collapse; font-size:13px; white-space:nowrap; }
  thead th{ background:#eaf2f0; color:#125a4e; font-weight:600; font-size:12.5px; letter-spacing:.02em;
            border-bottom:1px solid #cfe0da; border-right:1px solid #d8e6e1;
            padding:9px 10px; text-align:center; position:sticky; top:0; z-index:1; }
  thead th:last-child{ border-right:none; }
  thead th.r{ text-align:right; }
  tbody td{ border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5;
            padding:7px 10px; vertical-align:middle; text-align:center; }
  tbody td:last-child{ border-right:none; }
  tbody td.num, thead th.r{ font-variant-numeric:tabular-nums; }
  /* 긴 글자는 왼쪽 — 가운데 정렬은 짧은 값(코드·수량·상태)에만 어울린다 */
  tbody td.nm{ text-align:left; }
  tbody td.code{ font-weight:500; }
  tbody tr:hover td{ background:#f3f8f6; }
  tbody tr{ cursor:pointer; }
  tbody tr.sel td{ background:#c8e6dc !important; }   /* 2026-12-24 사용자 「선택 조금더 진하게」(#dcefe9 → #b4dccf) → 같은 날 「선택 조금만 연하게」 = 그 중간 */
  /* ★[2026-08-19 요청] 거래중지된 상품은 **줄 전체를 빨간색**으로 — 오른쪽 끝 [중지일] 칸과
     코드 칸 배지만으로는 긴 목록을 스크롤하며 훑을 때 눈에 안 들어왔다.
     ★칸에 직접 박은 색(거래처명 · 중지일 등)을 이기려고 `!important` 를 쓴다.
       배지(과세·매칭·중지·서브)는 제 색을 그대로 둔다 — 전부 빨간색이 되면 오히려 구분이 안 된다. */
  tbody tr.stopped td{ background:#fff4f3; color:#c0392b !important; }
  tbody tr.stopped:hover td{ background:#ffe7e3; }
  tbody tr.stopped.sel td{ background:#f9c9c2 !important; }
  td.code{ font-family:Consolas,monospace; }
  td.nm{ white-space:normal; min-width:400px; max-width:500px; }   /* 2026-12-23 「제조사 축소 그 대신 상품명 확대」 330~420 → 400~500 */   /* 2026-12-19 「상품코드등록도」 — 규격·유형을 줄이고 상품명을 넓힘 (종전 220~340) */
  /* ★[2026-08-17 요청 「거래처명이 제조사에 너무 붙어 있음 — 좌측으로 2.5cm」]
       원인 : `table{width:100%}` 인데 폭을 정해 둔 칸이 상품명뿐이라 ***남는 폭을 규격이 다 먹었다.***
              그래서 규격 칸이 넓게 벌어지고 거래처명이 오른쪽 끝(제조사 옆)까지 밀렸다.
     ⇒ **규격에 상한을 주고**(3번째 칸) 거래처명에 제 폭을 준다(4번째) — 남는 폭은 상품명이 먹는다.
     ★2.5cm ≒ 95px : 규격이 먹던 여백이 그만큼 줄어 거래처명이 왼쪽으로 당겨진다.
     ⚠칸 번호(nth-child)로 지정한다 — **칸 순서를 바꾸면 이 숫자도 함께 고쳐야 한다.**
       지금 순서 : 1코드 2상품명 3규격 4거래처명 5제조사 … */
  /* ★규격 폭이 곧 **거래처명·제조사·유형 세 칸의 시작 위치**다 — 규격을 넓히면 그만큼 오른쪽으로 밀린다.
       150 → 200 → 260 → **300px** (사용자가 보면서 조금씩 오른쪽으로 옮긴 값이다).
       ⚠더 미세하게 조절할 곳은 이 한 줄이다(min/max 를 같이 올리거나 내린다). */
    /* ★[2026-08-18] 규격이 길면 **거래처명 칸으로 삐져나왔다**(사용자 지적) —
       `table{white-space:nowrap}` 이라 글자가 칸 밖으로 그대로 흘러 옆 칸 글자와 겹쳤다.
       ⇒ 넘치면 **`…` 으로 자른다**(overflow:hidden + text-overflow:ellipsis).
       ★잘린 전체 값은 **마우스를 올리면** 보인다(행을 만들 때 title 을 함께 넣는다).
       ⚠td 에서 ellipsis 가 듣게 하려면 **max-width 가 반드시 있어야 한다** — 위 max-width 가 그 몫이다. */
  .card table th:nth-child(3), .card table td:nth-child(3){ min-width:200px; max-width:220px;
       overflow:hidden; text-overflow:ellipsis; }  /* 규격 (2026-12-19 300~320 → 200~220) */
  .card table th:nth-child(4), .card table td:nth-child(4){ min-width:90px; max-width:120px; overflow:hidden; text-overflow:ellipsis; }  /* 제조사 — 좁게, 넘치면 … · 전체는 마우스 (2026-12-23) */
  .card table th:nth-child(5), .card table td:nth-child(5){ min-width:120px; max-width:150px; overflow:hidden; text-overflow:ellipsis; }  /* 유형 — 넘치면 … , 전체는 마우스 (2026-12-19) */
  /* ★[2026-08-20] 거래처명 칸 삭제로 nth-child(4) 폭 규칙(2026-08-18 「제조사·유형 우측으로」 180px)도
       걷어냈다 — 남겨 두면 이제 4번째가 된 제조사가 애꿎게 넓어진다. */
  td.num{ text-align:right; }
  .tx{ display:inline-block; padding:1px 8px; border-radius:10px; font-size:11px; font-weight:700; color:#fff; }
  .empty{ padding:26px; text-align:center; color:#9aa7b3; }
  .pager{ display:flex; gap:4px; justify-content:center; align-items:center; margin-top:14px; flex-wrap:wrap; }
  .pager button{ min-width:32px; height:32px; border:1px solid var(--bd); background:#fff; border-radius:7px; cursor:pointer; font-size:12.5px; font-weight:700; color:#37475a; padding:0 8px; }
  .pager button.on{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .pager button:disabled{ opacity:.45; cursor:default; }
  .pager .ell{ padding:0 4px; color:#9aa7b3; }
  /* 하단 줄 — 보고 있는 범위·전체 건수 + [전체 펼치기/접기] */
  .pager .pinfo{ margin-right:10px; color:#5a6b7a; font-size:12.5px; }
  .pager .pinfo b{ color:#1f2a37; }
  .pager .pmore{ margin-left:10px; min-width:0; padding:0 12px; color:var(--teal); border-color:#a9d5cd; font-size:12.5px; }
  #ov{ display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:50; align-items:flex-start; justify-content:center; }
  #ov.on{ display:flex; }
  /* ★폭 820 → 960 · 위 여백 4vh → 2vh (2026-08-20 요청 「모달 하단 확대 잘보이게」) —
     아래 재고수량·조정 이력까지 스크롤 없이(또는 조금만 내려서) 한눈에 들어오게 */
  #ov .box{ background:#fff; width:min(960px,94vw); margin-top:2vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); max-height:95vh; display:flex; flex-direction:column; }
  #ov .mh{ background:linear-gradient(135deg,#1f9b8e,#137a6c); color:#fff; padding:13px 18px; border-radius:12px 12px 0 0; display:flex; justify-content:space-between; align-items:center; }
  #ov .mh b{ font-size:16px; }
  #ov .mh .x{ background:none; border:none; color:#fff; font-size:22px; cursor:pointer; }
  <%-- ★★[2026-08-20 사용자 지정 콘셉] **입력은 「표 형식」** — 라벨이 왼쪽 회색 칸, 값이 오른쪽 칸인 격자.
       (거래처 사업자등록 화면과 같은 모양. 앞서 넣었던 '칸 위 작은 라벨' 은 이 결정으로 대체된다.)
       ★HTML 은 그대로다 — `.fld` 한 덩이(라벨+입력)를 **두 칸짜리 격자**로 바꿔 표처럼 보이게 한 것뿐이다.
         바깥 `.mb` 가 2열이라 한 줄에 [라벨|값][라벨|값] 네 칸이 선다.
       ★선은 겹치지 않게 : 바깥이 위·왼쪽, 각 칸이 아래·오른쪽을 그린다(표 테두리 한 겹). --%>
  <%-- ★[2026-08-20 요청 「좌우 조금만 간격유지」] 표를 창에 딱 붙이지 않는다 —
       붙여 놨더니 왼쪽 라벨 글자가 창 테두리에 닿고 오른쪽 [유사 상품] 단추가 밖으로 밀려 잘렸다.
       바깥 여백(14/16)을 되살리고, 값 칸 안에도 숨 쉴 자리(4/8)를 준다. --%>
  #ov .mb{ padding:14px 16px; overflow:auto; display:grid; grid-template-columns:1fr 1fr; gap:0;
           border-top:none; }
  #ov .fld{ display:grid; grid-template-columns:132px minmax(0,1fr); align-items:center;
            border-top:1px solid var(--bd); border-left:1px solid var(--bd);
            border-right:1px solid var(--bd); border-bottom:1px solid var(--bd);
            margin:0 0 -1px -1px;                          /* 이웃한 칸과 선을 1px 겹쳐 두 겹으로 보이지 않게 */
            min-height:44px; min-width:0; }
  <%-- 값 칸 안쪽 여백 — 입력칸이 셀 선에 닿지 않게. 상품명처럼 안에 묶음(div)이 든 칸도 같이. --%>
  #ov .fld > input, #ov .fld > select, #ov .fld > div{ margin:4px 8px; min-width:0; }
  <%-- ⚠예외 — 「최근 등록 코드」 안내줄은 라벨이 없는 한 줄 띠다. 표 칸으로 만들면 글이 눌린다. --%>
  #ov .fld.lastcd{ display:flex; flex-direction:row; align-items:center; flex-wrap:wrap;
                   border:none; margin:0; min-height:0; }
  /* ♻ 삭제 목록 모달 (2026-08-17) — #ov 와 같은 골격, 폭만 넓다(표를 본다) */
  #ss{ display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:61; align-items:flex-start; justify-content:center; }
  #ss.on{ display:flex; }
  #ss .box{ background:#fff; width:min(680px,94vw); margin-top:5vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); display:flex; flex-direction:column; max-height:90vh; }
  #ss .mh{ background:linear-gradient(135deg,#1f9b8e,#137a6c); color:#fff; padding:13px 18px; border-radius:12px 12px 0 0; display:flex; gap:10px; align-items:center; }
  #ss .mh b{ font-size:16px; } #ss .mh .x{ background:none; border:none; color:#fff; font-size:22px; cursor:pointer; }
  #ss .mb{ padding:14px 16px; overflow:auto; }
  #rc{ display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:60; align-items:flex-start; justify-content:center; }
  #rc.on{ display:flex; }
  #rc .box{ background:#fff; width:min(1320px,97vw); margin-top:4vh; border-radius:12px;
            box-shadow:0 12px 40px rgba(0,0,0,.3); max-height:90vh; display:flex; flex-direction:column; }
  #rc .mh{ background:linear-gradient(135deg,#6b7a89,#48566a); color:#fff; padding:13px 18px;
           border-radius:12px 12px 0 0; display:flex; gap:10px; align-items:center; }
  #rc .mh b{ font-size:16px; } #rc .mh .x{ margin-left:auto; background:none; border:none; color:#fff; font-size:22px; cursor:pointer; }
  #rc .mb{ padding:12px 16px; overflow:auto; }
  /* ★table-layout:fixed 로 못 박는다 (2026-08-17) — 안 하면 상품명이 길어 표가 모달보다 넓어지고
     ***오른쪽 [되살리기] 칸이 잘린다.*** 긴 글자는 줄임표로 접고, 전체 내용은 title 로 본다. */
  #rc table{ width:100%; border-collapse:collapse; font-size:13px; table-layout:fixed; }
  #rc th{ background:#eef3f6; color:#3d4d5c; padding:7px 8px; text-align:left; position:sticky; top:0; }
  #rc td{ padding:6px 8px; border-bottom:1px solid #eef1f4;
          white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #rc td.num{ text-align:right; }
  #rc .empty{ text-align:center; color:#8a97a3; padding:26px 0; }
  /* 📄 계약 엑셀 모달 (2026-10-01) — #rc 와 같은 골격. 표 둘(올린 엑셀 미리보기 · 계약 이력) */
  #ct{ display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:62; align-items:flex-start; justify-content:center; }
  #ct.on{ display:flex; }
  #ct .box{ background:#fff; width:min(1380px,97vw); margin-top:3vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); max-height:93vh; display:flex; flex-direction:column; }
  #ct .mh{ background:linear-gradient(135deg,#1f9b8e,#137a6c); color:#fff; padding:13px 18px; border-radius:12px 12px 0 0; display:flex; gap:10px; align-items:center; }
  #ct .mh b{ font-size:16px; } #ct .mh .x{ margin-left:auto; background:none; border:none; color:#fff; font-size:22px; cursor:pointer; }
  #ct .mb{ padding:12px 16px; overflow:auto; }
  /* 저장 진행 바 (2026-10-01) — 올리기 상자를 덮는다 */
  #ct .box{ position:relative; }
  #ctPg{ display:none; position:absolute; inset:0; background:rgba(255,255,255,.82); z-index:5; border-radius:12px; align-items:center; justify-content:center; }
  #ctPg.on{ display:flex; }
  #ctPg .pgbox{ background:#fff; border:1px solid #dbe2ea; border-radius:12px; box-shadow:0 8px 28px rgba(0,0,0,.18); padding:18px 22px; width:min(440px,86%); text-align:center; }
  #ctPg .pgtrack{ height:14px; background:#e6ecf1; border-radius:8px; overflow:hidden; }
  #ctPgBar{ height:100%; width:0; background:linear-gradient(90deg,#1f9b8e,#137a6c); border-radius:8px; transition:width .25s ease; }
  #ct .cttw{ border:1px solid #dbe2ea; border-radius:8px; overflow:auto; }
  #ct table{ width:100%; border-collapse:collapse; font-size:13px; table-layout:fixed; }
  #ct th{ background:#eef3f6; color:#3d4d5c; padding:7px 8px; text-align:center; position:sticky; top:0; z-index:1; border-right:1px solid #e1e8ee; }
  #ct td{ padding:6px 8px; border-bottom:1px solid #eef1f4; border-right:1px solid #f0f3f6; text-align:center; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #ct td.num{ text-align:right; font-variant-numeric:tabular-nums; } #ct td.l{ text-align:left; } #ct td.code{ font-weight:600; }
  #ct .empty{ text-align:center; color:#8a97a3; padding:22px 0; }
  #ct .ctb, #ch .ctb{ display:inline-block; padding:0 7px; border-radius:8px; font-size:11.5px; font-weight:700; }
  /* 📄 계약 이력 조회 창 (2026-10-01) — 상품 하나의 계약 줄들. 올리기 창(#ct) 위에 뜬다 */
  #ch{ display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:64; align-items:flex-start; justify-content:center; }
  #ch.on{ display:flex; }
  #ch .box{ background:#fff; width:min(1080px,96vw); margin-top:9vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); max-height:84vh; display:flex; flex-direction:column; }
  #ch .mh{ background:linear-gradient(135deg,#3f5fae,#2f4f9a); color:#fff; padding:13px 18px; border-radius:12px 12px 0 0; display:flex; gap:10px; align-items:center; }
  #ch .mh b{ font-size:16px; } #ch .mh .x{ margin-left:auto; background:none; border:none; color:#fff; font-size:22px; cursor:pointer; }
  #ch .mb{ padding:12px 16px; overflow:auto; }
  #ch .cttw{ border:1px solid #dbe2ea; border-radius:8px; overflow:auto; }
  #ch table{ width:100%; border-collapse:collapse; font-size:13px; table-layout:fixed; }
  #ch th{ background:#eef3f6; color:#3d4d5c; padding:7px 8px; text-align:center; position:sticky; top:0; z-index:1; border-right:1px solid #e1e8ee; }
  #ch td{ padding:6px 8px; border-bottom:1px solid #eef1f4; border-right:1px solid #f0f3f6; text-align:center; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #ch td.num{ text-align:right; font-variant-numeric:tabular-nums; } #ch td.l{ text-align:left; }
  #ch .empty{ text-align:center; color:#8a97a3; padding:22px 0; }
  /* 목록 「납품기간」 칸의 단추 */
  .ctbtn{ height:24px; padding:0 8px; border:1px solid #9db2de; background:#f3f6fd; color:#2f4f9a; border-radius:6px; font-size:12px; font-weight:700; cursor:pointer; }
  .ctbtn:hover{ background:#e3ebfb; border-color:#2f4f9a; }
  /* ⛔ 거래중지 입력창 (2026-08-17) — prompt() 대신 프로젝트 창 모양으로. **중지일만** 받는다 */
  #sp{ display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:70; align-items:flex-start; justify-content:center; }
  #sp.on{ display:flex; }
  #sp .box{ background:#fff; width:min(460px,94vw); margin-top:12vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); }
  #sp .mh{ background:linear-gradient(135deg,#c0392b,#96281b); color:#fff; padding:12px 16px; border-radius:12px 12px 0 0; font-weight:700; }
  #sp .mb{ padding:16px; }
  #sp .mb input{ height:36px; width:100%; border:1px solid var(--bd); border-radius:7px; padding:0 10px; font-size:14px; }
  #sp .mf{ padding:0 16px 14px; display:flex; gap:8px; justify-content:flex-end; }
  #ov .fld.full{ grid-column:1 / -1; }
  <%-- ★[2026-08-20 「다듬기」] 라벨에서 **파란 알약을 걷어냈다** — 칸 위 작은 회색 글씨로 통일.
       왜 : 알약이 값보다 눈에 먼저 들어와 정작 읽어야 할 내용이 뒤로 밀렸고, 고정폭(104px)이
            칸마다 다른 여백을 만들어 줄이 어긋나 보였다(2026-08-20 「규칙이 없다」 지적).
       ⚠라벨은 자리만 바뀌지 않았다 — 종전에도 칸 위였다. 모양만 바꾼 것이라 조작은 그대로다.
       (2026-08-04 「진하게·가운데」 는 이 결정으로 대체된다.) --%>
  <%-- 라벨 = 왼쪽 회색 칸(표의 머리칸). 값 칸과 선으로 나뉜다. --%>
  #ov label{ font-size:13px; font-weight:500; color:#37475a; background:#f6f8fa;
             border-right:1px solid var(--bd); align-self:stretch;
             display:flex; align-items:center; padding:0 12px; white-space:nowrap; margin:0; }
  <%-- 입력칸 : 높이 38 · 모서리 8 · 테두리 한 겹 · 초점은 teal 링 하나로(화면 규칙) --%>
  #ov input, #ov select{ height:38px; border:1px solid #cfd9e2; border-radius:8px; padding:0 11px;
             font-size:14px; font-family:inherit; color:#1f2a37; background:#fff;
             transition:border-color .12s, box-shadow .12s; }
  #ov input:focus, #ov select:focus{ outline:none; border-color:var(--teal); box-shadow:0 0 0 3px rgba(19,122,108,.14); }
  #ov input[readonly]{ background:#f2f5f7; color:#5f7381; }
  /* ★[2026-08-17 요청 「과세 이쪽으로 옮겨」] select 에 폭이 없으면 **글자만큼만 좁게** 나와
     오른쪽 칸의 왼쪽에 붙어 보였다 — 다른 입력칸처럼 칸을 채워야 한다.
     ⚠[2026-08-20 수정] 그런데 `width:100%` 는 **표 형식으로 바꾼 뒤 셀 밖으로 삐져나온다** —
       칸을 꽉 채운 폭에 좌우 여백(8px)이 더해져 화살표가 창 테두리에 걸렸다(사용자 지적).
       격자 칸에서는 폭을 주지 않아도 **저절로 칸을 채운다**(stretch) ⇒ auto 로 되돌린다.
       ***표 안의 입력칸에는 width:100% 를 쓰지 말 것.*** */
  #ov select{ width:auto; }
  /* 추가 창 안의 '거래처 코드' 묶음 — 상품 항목과 섞이지 않게 옅은 칸으로 감싼다 */
  #ov .sub{ grid-column:1 / -1; border:1px dashed #b9c9d6; border-radius:8px; padding:10px 12px;
            background:#f7fbfd; display:grid; grid-template-columns:1fr 1fr; gap:10px 14px; }
  #ov .sub .cap{ grid-column:1 / -1; font-size:12.5px; color:#5a6b7a; font-weight:700; }
  /* ── 재고수량 (수정 창에만) — 재고 일괄조정(stockAdj.jsp)의 한 줄 판 ──
     칸 배열·정렬을 그 화면과 똑같이 둔다(BOX재고·EA재고·합계재고 → 수정BOX·수정EA → 증감, 숫자는 오른쪽).
     두 화면을 오가며 재고를 만지는 사람이 같은 눈으로 읽게 하려는 것. */
  /* ★한 단계씩 키움 (2026-08-20 요청 「하단 확대 잘보이게」) — 글자 13→14.5px · 칸 여백·입력 높이 확대 */
  #ov .stk{ grid-column:1 / -1; border:1px dashed #b9c9d6; border-radius:8px; padding:12px 14px; background:#f7fbfd; }
  #ov .stk .cap{ font-size:13.5px; color:#5a6b7a; font-weight:700; margin-bottom:9px; }
  #ov .stk table{ width:100%; border-collapse:collapse; font-size:14.5px; }
  #ov .stk th{ background:#eaf2f0; border-bottom:1px solid #cfe0da; padding:8px 9px; font-weight:600; color:#125a4e; text-align:center; white-space:nowrap; font-size:12.5px; }
  #ov .stk td{ border-bottom:1px solid #eef1f5; padding:7px 9px; background:#fff; font-variant-numeric:tabular-nums; }
  #ov .stk td.r{ text-align:right; }
  #ov .stk td.c{ text-align:center; }
  #ov .stk td.neg{ color:#b23b3b; font-weight:500; }        /* 음수 재고 = 입고 누락 신호 (stockAdj 와 동일) */
  #ov .stk input{ width:104px; height:34px; text-align:right; font-variant-numeric:tabular-nums; font-size:14.5px; }
  #ov .stk .diff{ font-weight:600; }
  #ov .stk .diff.up{ color:#1f7a4b; }
  #ov .stk .diff.dn{ color:#b23b3b; }
  #ov .stk .rmk{ display:flex; gap:8px; align-items:center; margin-top:9px; }
  #ov .stk .rmk input{ flex:1 1 auto; width:auto; height:32px; text-align:left; }
  #ov .stk .dim{ color:#9aa7b3; }
  /* 이 상품의 조정 이력 — stockAdj 하단 [조정 이력]의 축소판(이 상품 것만) */
  #ov .stk .his{ margin-top:11px; border-top:1px dashed #b9c9d6; padding-top:9px; }
  #ov .stk .his .hcap{ font-size:13.5px; color:#5a6b7a; font-weight:700; margin-bottom:6px; }
  #ov .stk .hgrid{ max-height:220px; overflow:auto; }
  #ov .stk .his table{ font-size:13.5px; }
  #ov .stk .his th{ position:sticky; top:0; z-index:1; }
  #ov .stk .undo{ height:24px; width:auto; border:1px solid #b23b3b; background:#fff; color:#b23b3b;
                  border-radius:4px; padding:0 9px; font-size:12.5px; font-weight:700; cursor:pointer; text-align:center; }
  /* 규격·제조사명은 한 단계 크게 (2026-08-04 요청) — 값을 눈으로 대조하며 고르는 칸이라 */
  <%-- ★[2026-08-20 「다듬기」] 높이 예외(36px)를 없앴다 — 한 줄에 38·36 이 섞여 칸 아래선이 어긋났다.
       글자만 한 단계 크게 두던 뜻(값을 눈으로 대조하는 칸)은 그대로 살린다. --%>
  #ov #f_spec, #ov #f_maker{ font-size:15px; }
  #ov .mf{ padding:12px 18px; border-top:1px solid var(--bd); display:flex; justify-content:flex-end; gap:8px; }
  /* 취소·저장은 가로를 넉넉히 (2026-08-04 요청) — 창을 닫는 마지막 손동작이라 누르기 쉬워야 한다 */
  #ov .mf .btn{ min-width:104px; padding:0 22px; }
  /* 「최종 코드」 안내 — 상품코드 칸 바로 아래 한 줄 (2026-08-12 요청). 추가할 때만 보인다.
     상품(품목)관리·매입/매출 거래처 화면과 같은 모양 — 세 화면을 오갈 때 눈이 자리를 다시 잡지 않게. */
  #ov .lastcd{ flex-direction:row; align-items:center; gap:7px; flex-wrap:wrap;
               background:#f2f8f6; border:1px solid #cfe3dd; border-radius:7px; padding:6px 10px; font-size:13.5px; color:#37475a; }
  #ov .lastcd b{ font-family:Consolas,monospace; font-size:14.5px; color:#0e6657; }
  #ov .lastcd .nmx{ font-weight:700; color:#1f2a37; }   /* 코드와 함께 '무슨 상품이었나'가 보여야 한다 */
  #ov .lastcd .dim{ color:#8b98a5; }
  #ov .lastcd button{ height:26px; padding:0 11px; font-size:12.5px; font-weight:700; border:1px solid var(--teal);
                      background:#fff; color:var(--teal); border-radius:6px; cursor:pointer; }
  #ov .lastcd button:hover{ background:var(--teal); color:#fff; }
  /* ───── 규격·제조사명 입력검색 (2026-08-04 요청) ─────
     이미 쓰고 있는 값 중에서 골라 넣는다 — 같은 규격이 표기만 달라 갈라지는 것을 막으려는 것.
     ★목록에 없는 값도 그냥 칠 수 있다(규격은 이제부터 채워 나가는 칸이라 고르기를 강요하면 못 쓴다).
     ★자리는 fixed 로 잡는다 — 모달 본문(.mb)이 overflow:auto 라 안쪽에 절대배치하면 목록이 잘린다. */
  .pfac{ position:fixed; z-index:70; background:#fff; border:1px solid var(--bd); border-radius:8px;
         box-shadow:0 8px 26px rgba(0,0,0,.20); font-size:13.5px; display:none; flex-direction:column; max-height:320px; }
  .pfac.on{ display:flex; }
  /* 안내줄은 반드시 한 줄 (2026-08-04 지적) — 두 줄로 접히면 그만큼 목록이 밀려 첫 후보가 안 보인다 */
  .pfac .h{ flex:0 0 auto; padding:5px 10px; background:#f7f9fa; color:#6b7a89; font-size:11.5px; border-bottom:1px solid #f0f3f5;
            white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .pfac .b{ flex:1 1 auto; min-height:0; overflow:auto; }
  .pfac .i{ padding:6px 10px; border-bottom:1px solid #f0f3f5; cursor:pointer; display:flex; gap:8px; align-items:center; }
  .pfac .i:last-child{ border-bottom:none; }
  .pfac .i:hover, .pfac .i.on{ background:#eef4ff; }
  .pfac .i .v{ flex:1 1 auto; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; color:#1f2a37; font-weight:700; }
  /* 건수 = 이 값을 쓰는 상품 수. 값 이름이 길어도 이 칸은 줄지 않는다(밀려서 잘리던 것 수정) */
  .pfac .i .c{ flex:0 0 auto; margin-left:auto; white-space:nowrap; color:#5a6b7a; background:#eef2f5;
               border-radius:9px; padding:1px 7px; font-size:11px; font-weight:700; }
  .pfac .nohit{ padding:9px 10px; color:#9aa7b3; cursor:default; }
  /* ───────── 거래처 매칭코드 — 하단 도킹 패널 (상품(품목)관리의 이력/재고 패널과 같은 방식) ─────────
     높이는 한 곳(--mc-h)에서만 정한다. .wrap 높이와 어긋나면 목록 끝이 패널에 가린다.
     ★2026-08-17 : 매칭코드가 여러 건인 상품이 늘어 34vh 로는 두세 줄밖에 안 보였다 ⇒ **46vh** 로 넓혔다.
       (입력 방식은 그대로다 — 보이는 공간만 늘렸다. 접기(▾)를 누르면 종전처럼 44px 로 접힌다.) */
  :root{ --mc-h:46vh; }
  /* min-height 330 → 150px (2026-09-22) — 막대로 매칭코드 창을 줄여 목록을 넓힐 수 있게. 막대 JS 도 150px 밑으로는 안 줄인다(PC_MC_MIN) */
  #mc{ position:fixed; left:0; right:0; bottom:0; height:var(--mc-h); min-height:150px; z-index:45; }
  #mc.min{ height:44px; min-height:0; }
  #mc .box{ background:#fff; width:100%; height:100%; border-radius:12px 12px 0 0; box-shadow:0 -10px 34px rgba(0,0,0,.18);
            border-top:2px solid #8fc7bc; display:flex; flex-direction:column; }
  #mc.min .mb2{ display:none; }
  /* ★제목 띠 = 진한 teal → 연한 teal (2026-08-20 요청 「너무 진한색 연하게」) — 글자·닫기 색도 어두운 초록으로 */
  #mc .mh{ background:linear-gradient(135deg,#e3f2ee,#d2e9e2); color:#0b4f43; padding:8px 16px; border-radius:12px 12px 0 0;
           display:flex; align-items:center; gap:10px; }
  #mc .mh b{ font-size:14.5px; flex:0 0 auto; }
  #mc .mh .pick{ flex:1 1 auto; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;
                 background:rgba(19,122,108,.08); border-radius:6px; padding:4px 10px; font-size:12.5px; }
  #mc .mh .x{ background:none; border:none; color:#137a6c; font-size:20px; cursor:pointer; flex:0 0 auto; }
  #mc .mb2{ flex:1 1 auto; min-height:0; display:flex; flex-direction:column; }
  #mc .tbwrap{ flex:1 1 auto; min-height:60px; overflow:auto; }
  #mc table{ width:100%; border-collapse:collapse; font-size:13px; white-space:nowrap; }
  /* 머리글 — 조금 크게·구분색 (2026-08-04 요청). 위 목록의 검은 머리글과 색을 달리해
     '여기부터는 거래처 매칭코드 표'라는 것이 한눈에 갈리게 한다(패널 제목줄의 teal 과 같은 계열). */
  #mc thead th{ background:#b9ded4; color:#0b4f43; font-weight:800; border:1px solid #b6d6cf; border-bottom:2px solid var(--teal);
                padding:9px 10px; text-align:left; position:sticky; top:0; z-index:3; font-size:13.5px; font-weight:700; }
  #mc thead th.r{ text-align:right; }
  #mc tbody td{ border:1px solid var(--bd); padding:6px 10px; color:#10161d; }
  #mc tbody td.num{ text-align:right; }
  #mc tbody td.code{ font-family:Consolas,monospace; font-weight:700; }
  /* 추가 매칭코드 칸 (2026-09-13) — 칸 안에서 바로 고친다(Enter 저장 · Esc 되돌림). 고치고 저장 안 한 칸은 노랗게 */
  #mc tbody td.addcd{ padding:3px 6px; }
  #mc tbody td.addcd input{ box-sizing:border-box; width:100%; height:28px; border:1px solid var(--bd); border-radius:6px;
                            padding:0 7px; font-family:Consolas,monospace; font-weight:700; font-size:13px; background:#fff; }
  #mc tbody td.addcd input.dirty{ background:#fff7d6; border-color:#e0b84a; }
  #mc tbody td.addcd input::placeholder{ color:#b8c2cc; font-weight:400; }
  #mc .empty{ padding:18px; text-align:center; color:#9aa7b3; }
  /* 등록 줄 — 구두·문서로 받은 내용을 그대로 받아 적는 자리 */
  #mc .addbar{ flex:0 0 auto; border-top:1px solid var(--bd); background:#fafbfc; padding:9px 12px;
               display:flex; gap:6px; flex-wrap:wrap; align-items:flex-end; }
  #mc .addbar .f{ display:flex; flex-direction:column; gap:3px; }
  /* 글자 한 단계 크게 + 칸이름 진하게 (2026-08-04 요청) — 매일 받아 적는 자리라 흐리면 눈이 피로하다 */
  #mc .addbar label{ font-size:12.5px; font-weight:700; color:#1f2a37; }
  #mc .addbar input, #mc .addbar select{ height:34px; border:1px solid var(--bd); border-radius:6px; padding:0 8px; font-size:14px; }
  /* 품목명 입력칸 — 화면 폭을 다 먹지 않게 580px 로 (2026-08-02 요청, 380→490→580 재조정). 좁아지면 줄어들기만 한다 */
  #mc .addbar .grow{ flex:0 1 580px; }
  /* 하단 패널 탭 (2026-10-27) — [🔖 매칭코드][📄 계약정보]. 고른 탭만 진하게 · 다른 탭은 글자만 */
  #mc .mh .tab{ flex:0 0 auto; border:1px solid transparent; background:none; color:#3d6b62; font-size:14px; font-weight:700; padding:3px 10px; border-radius:7px; cursor:pointer; }
  #mc .mh .tab.on{ background:#fff; border-color:#8fc7bc; color:#0b4f43; font-weight:800; box-shadow:0 1px 3px rgba(0,0,0,.08); }
  #mc .mh .tab .tn{ display:inline-block; min-width:16px; margin-left:4px; padding:0 5px; border-radius:8px; background:#137a6c; color:#fff; font-size:11px; line-height:16px; }
  #mc .mh .tab .tn:empty{ display:none; }
  #mc .ctb{ display:inline-block; padding:0 7px; border-radius:8px; font-size:11.5px; font-weight:700; }
  #mcCt td.l{ text-align:left; } #mcCt td.c{ text-align:center; }
  #mcCtBar .hint{ align-self:center; font-size:12px; color:#6b7a89; max-width:520px; line-height:1.5; }
  #mc .addbar .grow input{ width:100%; }
  /* 표 맨 끝 빈 칸 — 남는 폭을 여기서 먹어 품목명 칸이 늘어나지 않게 한다 */
  #mc thead th.sp{ border-left:none; }
  #mc tbody td.sp{ border-left:none; }
  #mc .addbar .btn{ height:34px; font-size:13.5px; }   /* 입력칸이 커진 만큼 [＋ 등록]도 같이 (2026-08-04) */
  /* ───── 품목코드 칸의 주상품코드 검색 (2026-08-02 요청) ─────
     거래처가 부르는 코드를 받아 적을 때 "이게 어느 주상품에 붙는 코드인지"를 이 자리에서 찾는다.
     ★위로 펼친다(bottom:100%) — 등록 줄이 화면 맨 아래라 아래로 열면 잘린다. */
  #mc .addbar .f.acwrap{ position:relative; }
  /* ★[2026-08-19 요청] 품목코드 칸 옆 「이 코드가 상품코드에 있는가」 표시.
     ★입력칸 **아래**가 아니라 **칸이름 줄**에 붙인다 — addbar 가 `align-items:flex-end` 라
       아래에 줄을 더하면 그 칸만 위로 들려 옆 칸들과 높이가 어긋난다. */
  #mc .addbar .acwrap label{ display:flex; align-items:baseline; gap:6px; max-width:520px; }
  #mc .addbar .cdinfo{ font-size:11.5px; font-weight:700; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  #mc .ac{ position:absolute; bottom:calc(100% + 4px); left:0; width:560px; max-height:340px;
           background:#fff; border:1px solid var(--bd); border-radius:8px; box-shadow:0 -8px 26px rgba(0,0,0,.20);
           z-index:60; font-size:12.5px; display:flex; flex-direction:column; }
  /* 창 안의 검색칸 — 위(품목코드)는 '등록할 거래처 코드', 여기는 '주상품 찾기'다. 둘을 섞지 않는다 */
  #mc .ac .ac-s{ flex:0 0 auto; padding:7px 8px; border-bottom:1px solid var(--bd); background:#f7f9fa; display:flex; gap:6px; align-items:center; }
  #mc .ac .ac-s input{ flex:1 1 auto; height:30px; border:1px solid var(--bd); border-radius:6px; padding:0 8px; font-size:13px; }
  #mc .ac .ac-s .lb{ flex:0 0 auto; font-size:11.5px; font-weight:700; color:#6b7a89; }
  #mc .ac .ac-b{ flex:1 1 auto; min-height:0; overflow:auto; }
  #mc .ac .ac-i{ padding:6px 10px; border-bottom:1px solid #f0f3f5; cursor:pointer; display:flex; gap:8px; align-items:baseline; }
  #mc .ac .ac-i:last-child{ border-bottom:none; }
  #mc .ac .ac-i:hover, #mc .ac .ac-i.on{ background:#eef4ff; }
  #mc .ac .ac-i .c{ font-family:Consolas,monospace; font-weight:700; color:#274b8f; flex:0 0 110px; }
  #mc .ac .ac-i .n{ flex:1 1 auto; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; color:#1f2a37; }
  #mc .ac .ac-i .s{ flex:0 0 auto; color:#9aa7b3; font-size:11.5px; }
  #mc .ac .ac-i.self .c{ color:#9aa7b3; }          /* 붙일 상품 자기 자신 — 고를 일이 거의 없는 줄 */
  #mc .ac .ac-w{ padding:7px 10px; background:#fff6e8; border-bottom:1px solid #f2dfc2; color:#8a5a00; font-weight:700; }
  #mc .ac .ac-w.dup{ background:#fdeceb; border-bottom-color:#f5cfcc; color:#a5342c; }
  #mc .ac .nohit{ cursor:default; }                /* 알림 줄 — 누르는 자리가 아니다 */
  #mc .ac .ac-h{ padding:5px 10px; background:#f7f9fa; color:#6b7a89; font-size:11.5px; position:sticky; top:0; }
  #mc .ac .ac-f{ padding:5px 10px; background:#f7f9fa; color:#9aa7b3; font-size:11px; border-top:1px solid #f0f3f5; }
  /* 하단 패널 높이만큼 본문(스크롤 목록)이 짧아진다 — padding 이 아니라 높이로 뺀다 */
  .wrap{ height:calc(100% - var(--mc-h)); }
  .tag{ display:inline-block; padding:1px 8px; border-radius:10px; font-size:11px; font-weight:700; background:#eef4ff; color:#274b8f; border:1px solid #c9d9f5; }
  .tag-n{ color:#9aa7b3; background:#f4f6f8; border-color:#e4e9ee; }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「두 개 메뉴도 수정, 원가관리도」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 합계 줄 크림(#fcf8e3). !important = 공용 ui-concept.css(.card thead th) 가 덮지 않게. 그 밖의 줄 색·표시는 그대로 */
  thead th, #mc thead th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3 !important; padding:9px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
  tbody td{ border:1px solid #c9d3dc; }
  /* 상품 목록 글자 한 단계 크게 (2026-12-19 「상품등록 그리드 글자 폰트 한단계 확대 · 헤더도」) — 목록 표만 */
  table[data-colrz="prodcd-list"]{ font-size:14px !important; }
  table[data-colrz="prodcd-list"] thead th{ font-size:13.5px !important; }
  table[data-colrz="prodcd-list"] tbody td{ font-size:14px !important; }
</style>
<%-- 노트북(1366×768·1440×900) 대응 공통 CSS — 2026-08-02 추가.
     이 한 줄만 빼면 종전 데스크탑 화면 그대로다(파일 안에서 폭·높이 조건으로만 동작). --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-notebook.css">
<%-- ★공통 UI 보정 (2026-08-21) — 단추 글자 두 줄 접힘 방지 + [글자 축소/확대] 단추 모양.
     화면 크기와 무관하게 늘 적용된다(위 konet-notebook.css 는 노트북 전용 @media 라 큰 화면에서는 안 걸린다). --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css?v=20260821i">
</head>
<body>
<div class="wrap">
  <h2>🏷️ 상품코드 등록 <span style="font-size:13px;color:#9aa7b3;font-weight:400">(상품마스터 · TBL_PROD_MST)</span></h2>
  <%-- 설명줄은 뺐다(2026-08-04 요청) — 늘 같은 말이라 자리만 먹었다. 키 안내만 남긴다 --%>
  <div class="sub">⌨ <b>↑↓</b> 줄 이동 · <b>Enter</b> 수정 · <b>Alt+N</b> 추가
    &nbsp;|&nbsp; 창에서 <b>Enter</b> 다음 칸 · <b>Ctrl+S</b> 저장 · <b>Esc</b> 닫기</div>

  <div class="bar">
    <input type="text" class="search" id="q" placeholder="코드·상품명·규격·제조사·유형·바코드 검색" oninput="pcFilterLazy()" onkeydown="if(event.key==='Enter') pcFilter()">
    <button class="btn" onclick="pcLoad()">↻ 조회</button>
    <%-- 매칭 여부로 좁혀 보기 — 미매칭 목록이 곧 '그 코드로 오면 미매핑이 될 상품들' 이다 --%>
    <select id="fMc" onchange="pcFilter()" style="height:34px;border:1px solid var(--bd);border-radius:7px;padding:0 8px;font-size:13px;font-weight:700;color:#37475a"
            title="거래처 매칭코드를 붙여 둔 상품만 / 아직 안 붙인 상품만">
      <option value="">전체 (매칭 무관)</option>
      <option value="Y">매칭된 것만</option>
      <option value="N">미매칭만</option>
    </select>
    <%-- ★거래중지 조건 (2026-08-17 요청) — 중지한 코드만 모아 보거나, 살아 있는 것만 본다 --%>
    <select id="fStop" onchange="pcFilter()" style="height:34px;border:1px solid var(--bd);border-radius:7px;padding:0 8px;font-size:13px;font-weight:700;color:#37475a"
            title="거래중지된 상품만 / 중지 안 된 것만">
      <option value="">전체 (중지 무관)</option>
      <option value="Y">거래중지만</option>
      <option value="N">중지 안 된 것만</option>
    </select>
    <%-- ★계약 조건 (2026-10-01 「상단에 이력 있는 것 조회조건도」) — 계약 엑셀로 올린 계약(납품기간) 이력이 있는 상품만 / 없는 것만 / 만료·임박만 --%>
    <select id="fCt" onchange="pcFilter()" style="height:34px;border:1px solid var(--bd);border-radius:7px;padding:0 8px;font-size:13px;font-weight:700;color:#37475a"
            title="계약 엑셀로 올린 계약(납품기간) 이력이 있는 상품만 / 없는 것만 / 만료됐거나 60일 안에 만료되는데 다음 계약이 아직 없는 것만">
      <option value="">전체 (계약 무관)</option>
      <option value="Y">계약 이력 있는 것만</option>
      <option value="E">만료·임박만 (다음 계약 없음)</option>
      <option value="N">계약 이력 없는 것만</option>
    </select>
    <%-- ★사진 조건 (2026-12-22 사용자 캡처 「체크로 사진등록내용 검색되게」) — 체크하면 사진을 넣은 상품만. 다른 조건(검색어 · 매칭 · 중지 · 계약 · 과세)과 함께 걸린다.
         사진 정보는 prod-photo.js 가 따로 읽는다(ppHas) — 읽기 전에 체크돼 있으면 읽은 뒤 한 번 더 거른다 --%>
    <label id="fPhL" title="체크하면 사진을 넣은 상품만 보입니다 — 다른 조건과 함께 걸립니다"
           style="display:inline-flex;align-items:center;gap:5px;height:34px;box-sizing:border-box;padding:0 10px;border:1px solid var(--bd);border-radius:7px;background:#fff;font-size:13px;font-weight:700;color:#37475a;cursor:pointer;white-space:nowrap;user-select:none">
      <input type="checkbox" id="fPh" onchange="pcFilter()" style="width:15px;height:15px;margin:0;cursor:pointer">사진등록여부</label>   <%-- 글 = 사용자 「사진저장만 으로」 → 「사진등록여부 로」(2026-12-22) --%>
    <button class="btn btn-teal" style="margin-left:auto" onclick="pcOpen()">＋ 상품코드 추가</button>
    <button class="btn btn-teal" onclick="pcCopySel()" title="고른 상품의 값을 그대로 담아 새 코드로 등록합니다 — 규격·색만 다른 상품을 만들 때. 원본은 그대로 있습니다.">⧉ 복사등록</button>
    <button class="btn" onclick="pcEditSel()">✎ 수정</button>
    <button class="btn btn-danger" onclick="pcDelSel()">🗑 삭제</button>
    <%-- ★거래중지 (2026-08-17) — 거래가 붙어 **지울 수 없는** 잘못된 코드를 「앞으로 안 쓰는 코드」로.
         옛 전표·재고는 그대로 두고 매입·판매에서만 막힌다. --%>
    <button class="btn" id="btStop" onclick="pcStopSel()" title="이 코드를 앞으로 쓰지 않게 표시합니다(옛 자료는 그대로)">⛔ 거래중지</button>
    <%-- 삭제는 소프트 삭제라 자료가 남아 있다 — 실수로 지운 것을 여기서 되살린다 (2026-08-17 요청) --%>
    <%-- 적정재고 일괄 입력 (2026-09-16) — 품목이 많으면 하나씩 폼으로 넣을 수 없다. 엑셀 두 열을 그대로 붙여넣는다 --%>
    <button class="btn" onclick="ssOpen()" title="엑셀에서 「품목코드 적정재고」 두 열을 복사해 붙여넣으면 한 번에 들어갑니다.&#10;적정재고를 넣어 두면 품목별재고현황·발주서가 미달을 알려 줍니다.">📊 적정재고 일괄</button>
    <%-- 📄 계약 엑셀 (2026-10-01 「삼성 계약 엑셀 · 신규코드는 납품기간 · 기존코드는 이력관리」) — 납품기간·계약단가를 올린다. 계약단가는 납품 시작일부터 적용 --%>
    <button class="btn" onclick="ctOpen()" title="삼성웰스토리 계약 엑셀(품목코드 · 계약단가 · 납품기간)을 올립니다.&#10;신규코드는 상품코드로 새로 만들고, 기존코드는 계약 이력을 쌓아 납품 시작일부터 계약단가를 적용합니다.">📄 계약 엑셀</button>
    <button class="btn" onclick="rcOpen()" title="삭제한 상품코드를 보고 되살립니다">♻ 삭제 목록</button>
    <button class="btn" onclick="pcExcel()">📥 엑셀 출력</button>
    <%-- 🔳 QR코드 (2026-12-31 사용자 「상품등록에서 QR코드생성 추가」) — 고른 상품의 QR 을 새 창에 띄워 인쇄·PNG·SVG 저장. 함수는 asset/js/prod-qr.js --%>
    <button class="btn" onclick="pcQrSel()" title="고른 상품의 QR코드를 만듭니다 — 새 창에서 크기·장수를 고르고 인쇄하거나 그림 파일(PNG·SVG)로 저장합니다.&#10;QR 안에는 상품코드가 들어 있어, 모바일 [QR 찍기]로 찍으면 그 품목이 바로 열립니다.">🔳 QR코드</button>
    <span class="cnt" id="cnt">0건</span>
  </div>
  <%-- 「이 코드만 보기」 띠 (2026-10-27) — 발주현황표 업로드 뒤 계약 알림의 [상품코드 등록에서 보기] 가 넘긴 코드들만 목록에 남겼을 때 보인다 --%>
  <div id="pcOnlyBar" style="display:none;margin:6px 0 0;padding:6px 12px;border-radius:8px;background:#fff3cd;border:1px solid #f0d58a;color:#7a5200;font-size:13px;font-weight:700;align-items:center;gap:10px">
    <span id="pcOnlyLbl"></span><button class="btn" style="height:26px;padding:0 10px;font-size:12px" onclick="pcOnlyClear()">✕ 전체 보기</button>
  </div>

  <div class="tabs" id="taxTabs">
    <button class="t on" data-g=""     onclick="pcTab('')">전체</button>
    <button class="t"    data-g="과세" onclick="pcTab('과세')">과세</button>
    <button class="t"    data-g="면세" onclick="pcTab('면세')">면세</button>
  </div>

  <div class="card">
    <%-- data-colrz : 머리글 오른쪽 경계를 끌어 칸 폭을 조절한다(ui-colresize.js).
         ⚠칸을 더하거나 뺄 때 저장된 폭(칸 수)이 어긋나면 스스로 버리고 종전 폭으로 돌아간다. --%>
    <table data-colrz="prodcd-list">
      <thead><tr>
        <%-- ★[2026-08-17 요청] 적정재고를 **과세 앞으로** 옮겼다 — 오른쪽 끝에 있어 가로 스크롤을
             해야 보였다. 제조사·유형은 요청대로 **그대로** 둔다.
             ⚠칸 순서를 바꿀 때는 **머리글과 pcRender() 의 td 순서를 함께** 고쳐야 한다(둘 다 손댔다). --%>
        <%-- ★[2026-08-17 요청] 칸 순서 재배치 — **가로 스크롤 없이 봐야 하는 것을 앞으로.**
               · 적정재고 : **유형 뒤**로(제조사·유형은 원래 자리 그대로 앞에 둔다)
               · 중지일·매칭 : 오른쪽 끝에 있어 **스크롤해야 보였다** → 기본수량 뒤로 당김
               · 낱개BC·박스BC : 자주 안 보는 값이라 **맨 뒤로**
             ⚠칸 순서를 바꿀 때는 **머리글과 pcRender() 의 td 순서를 함께** 고쳐야 한다(둘 다 손댔다).
               어긋나면 값이 한 칸씩 밀려 엉뚱한 열에 보인다. --%>
        <%-- ★[2026-08-20 요청] 거래처명 칸 **삭제** — 거의 빈 칸이라 자리만 먹었다.
             값 자체(VENDOR_CD/NM)는 마스터에 남아 있고 수정 창의 거래처 칸에서 본다.
             (2026-08-17 「규격 뒤」 배치 이력은 git 참고. 되살리면 pcRender 의 td 도 같이.) --%>
        <th>코드</th><th>상품명</th><th>규격</th>
        <th>제조사</th><th>유형</th><th class="r">적정재고</th><th>과세</th>
        <th class="r">입수</th><th class="r">입고가</th><th class="r">판매가</th><th class="r">도매가</th>
        <%-- ★납품기간 (2026-10-01) — [📄 계약 엑셀]로 올린 계약의 납품기간. 윗줄 = 지금 계약(만료·임박 배지) · 아랫줄 = 시작 전 계약(「10-12 부터 33,200」).
             ⚠칸이 하나 늘었다 — 아래 colspan(17)과 pcRender 의 td 순서도 같이 고쳤다 --%>
        <th title="계약 엑셀로 올린 납품기간 — 계약이 있는 상품에 [📄 계약] 단추가 보입니다. 누르면 그 상품의 계약 이력(계약단가 · 납품기간 · 상태)">납품기간</th>
        <%-- ★[2026-08-18 요청 「기본수량·매칭 위치 변경」] 기본수량을 **매칭 뒤로** 밀었다 —
             중지일·매칭이 한 칸씩 앞으로 당겨져 가로 스크롤 없이 먼저 보인다(자주 보는 값이다).
             바뀐 순서 : … 도매가 · 중지일 · 매칭 · **기본수량** · 낱개BC · 박스BC --%>
        <th title="거래중지 시작일 — 이 날짜부터 매입·판매에서 막힙니다">중지일</th><th>매칭</th>
        <th class="r">기본수량</th>
        <%-- ★사진 칸 (2026-12-22 사용자 캡처 「사진 그리드 추가하고 사진있으면 버튼(텍스트 사진) 추가 이미지 볼수있게」) — 기본수량 뒤 · 낱개BC 앞.
             사진이 있는 상품에만 [사진] 단추(prod-photo.js 의 ppBtn) — 누르면 크게 보기. ⚠pcRowHtml 의 td 차례와 함께 고칠 것 --%>
        <th title="[보기] = 마우스를 잠깐 대고 있으면 사진이 원래 크기로 뜨고, 누르면 확대·축소해 봅니다(사진이 있을 때만) · [저장] = 사진 파일을 골라 이 상품의 사진으로 저장합니다 — 그림 파일을 이 칸에 끌어다 놓아도 됩니다. 사진(작은 그림)을 다른 상품의 사진 칸으로 끌면 그 상품에 복사됩니다. 문서 안의 그림은 복사한 뒤, 줄을 고르고 Ctrl+V 하면 그 상품에 들어갑니다. 수정 창에서도 넣을 수 있습니다">사진</th>
        <th>낱개BC</th><th>박스BC</th>
      </tr></thead>
      <tbody id="tb"><tr><td colspan="18" class="empty">불러오는 중…</td></tr></tbody>
    </table>
  </div>
  <%-- ★[2026-09-22 고객 요청 「이 부분(①)을 자유롭게 늘였다 줄였다 · 아래 서브코드(②)도 따라서」] 페이지 줄 → 높이 막대.
       목록은 늘 전체를 스크롤로 본다(페이지 나눔 없음 — 건수는 위 조회줄 오른쪽에 있다). --%>
  <div id="pager" class="pgrip" title="끌어서 높이 조절 — 아래로 = 목록 늘리기(매칭코드 줄이기) · 위로 = 매칭코드 늘리기 · 더블클릭 = 처음 높이"><i></i><span class="pg-bt"><b data-d="-1" title="목록 줄이기 — 매칭코드 창이 120px 커집니다">▲ 줄이기</b><b data-d="1" title="목록 늘리기 — 매칭코드 창이 120px 작아집니다">▼ 늘리기</b></span></div>
</div>

<%-- ───────── 거래처 매칭코드 — 하단 도킹 패널 (2026-08-01 요청) ─────────
     거래처(삼성 등)가 **구두·문서로** 알려 주는 품목코드·품목명을 그 상품에 붙여 둔다.
     ★진입은 언제나 '우리 상품이 먼저' 다 — 위에서 상품 줄을 고르고 여기에 받아 적는다.
       (자료가 엑셀로 오지 않으므로 대량 붙여넣기는 두지 않았다.)
     ★등록해 두면 발주현황표 업로드가 이 코드를 읽어 그 상품으로 해석한다 → 미매핑으로 안 잡힌다.
       등록이 없으면 종전과 완전히 같다 — 미매핑으로 남고 품목코드(매핑)·업로드 [연결](TBL_PROD_XREF)로 처리.
     ★여기 등록해도 상품이 새로 생기지 않는다. 있는 상품에 '이름표'를 더 붙이는 것이다. --%>
<div id="mc">
  <div class="box">
    <div class="mh">
      <%-- 제목에서 '거래처' 는 뺐다(2026-08-04 요청) — 바로 아래 첫 칸이 '거래처'라 같은 말이 겹쳤다 --%>
      <%-- 탭 (2026-10-27 사용자 「매칭코드 · 계약정보 탭 추가로 하단에 보여 주고 입력할 수도 있게」) — 같은 상품(위에서 고른 줄)을 두 갈래로 본다 --%>
      <button type="button" class="tab on" id="mcTabMc" onclick="mcTab('mc')" title="거래처가 부르는 코드 ↔ 우리 상품코드">🔖 매칭코드</button>
      <button type="button" class="tab" id="mcTabCt" onclick="mcTab('ct')" title="이 상품의 계약단가 · 납품기간 이력 — 여기서 바로 등록도 합니다">📄 계약정보<span class="tn" id="mcCtN"></span></button>
      <span class="pick" id="mcPick">위 목록에서 상품을 고르세요.</span>
      <%-- 전체 보기 — 고른 상품 것만이 아니라 등록된 매칭코드 전부를 상품코드·상품명과 함께 본다 --%>
      <button class="btn" id="mcAllBtn" style="height:26px;padding:0 10px;font-size:12px" onclick="mcAllToggle()"
              title="등록된 매칭코드를 전부 봅니다(상품코드·상품명 포함). 줄을 누르면 그 상품으로 갑니다.">📋 전체 보기</button>
      <button class="x" id="mcToggleBtn" onclick="mcToggle()" title="접기/펼치기">&#9662;</button>
    </div>
    <div class="mb2" id="mcPaneMc">
      <div class="tbwrap">
        <table>
          <thead id="mth"></thead>
          <tbody id="mtb"><tr><td colspan="12" class="empty">위 목록에서 상품 줄을 고르세요.</td></tr></tbody>
        </table>
      </div>
      <div class="addbar">
        <%-- 거래처를 고르지 않으면 빈 값으로 저장되고 목록에는 '신규코드'로 표시된다(어느 거래처에도 매이지 않는 코드) --%>
        <div class="f"><label>거래처</label><select id="a_ven" style="width:170px"><option value="">(해당없음)</option></select></div>
        <%-- 품목코드 = 이 상품에 붙일 코드. 칸을 누르면 상품마스터 검색창이 열린다(2026-08-02 요청).
             ① 창에서 줄을 고르면 품목코드·품목명·규격이 그 줄 값으로 채워진다
             ② 붙는 곳은 언제나 '위에서 고른 상품' — 이 창은 대상 상품을 바꾸지 않는다 --%>
        <%-- ★[2026-08-19 요청] 친 코드가 상품코드(상품마스터)에 있으면 그 「주코드 명칭」을,
             없으면 「코드 없음」을 그 자리에서 알려 준다(mcCdInfo). 등록을 막지는 않는다. --%>
        <div class="f acwrap"><label>품목코드 * <span id="a_cdInfo" class="cdinfo"></span></label>
          <input id="a_cd" style="width:130px" autocomplete="off"
                 onclick="mcAcOpen()" onfocus="mcAcOpen()" oninput="mcAcTyped()" onkeydown="mcAcKey(event)">
          <div id="a_ac" class="ac" style="display:none"></div>
        </div>
        <%-- ★추가 매칭코드 (2026-09-13) — 대체 구매한 품목을 매칭코드로 붙였는데 삼성은 새 코드를 몰라 «옛 코드»로
             발주할 때, 그 옛 코드를 적는다. 그 코드로 들어온 발주·정산도 이 줄의 주코드로 잡힌다(재고는 주코드 하나로).
             기존 매칭에 먼저 걸리는 코드·다른 줄에 이미 쓴 코드는 넣을 수 없다. 비워 두면 종전과 같다. --%>
        <div class="f"><label title="삼성이 옛 코드로 발주할 때 그 코드 — 기존 매칭에 안 걸리면 이 줄의 주코드로 잡힙니다">추가 매칭코드</label>
          <input id="a_add" style="width:130px" autocomplete="off" placeholder="(없으면 비움)"
                 title="삼성이 옛 코드로 발주할 때 그 코드를 적습니다 — 그 코드로 온 발주·정산도 이 줄의 주코드로 잡힙니다"
                 onkeydown="if(event.keyCode===13){ mcAdd(); }"></div>
        <%-- 품목명 + [유사 품명] — 치고 나서 **누를 때** 찾아 본다(2026-08-17 요청).
             코드가 달라도 같은 물건을 또 등록하는 것을 막을 사람은 사용자뿐이라, 판단 재료를 여기서 준다. --%>
        <div class="f grow"><label>품목명</label>
          <div style="display:flex; gap:6px">
            <%-- ★품목명을 치고 칸을 벗어나면 **그 자리에서** 비슷한 이름을 확인한다(2026-08-17 지시).
                 저장 순간이 아니라 **입력 직후**라야 고쳐 넣을 여지가 있다. --%>
            <%-- ★onfocus=mcCdFill — Tab·Enter 말고 **마우스로 품목명 칸을 바로 누를 때도**
                 채워진다(2026-08-19 추가 요청 「품명으로 선택해도」). 빈 칸일 때만 채우니 타이핑을 방해하지 않는다. --%>
            <input id="a_nm" style="flex:1" onfocus="mcCdFill()" onblur="mcSimBlur()"
                   onkeydown="if(event.keyCode===13){ mcSimBlur(); mcAdd(); }">
            <button class="btn" style="flex:0 0 auto" onclick="mcSimShow()"
                    title="비슷한 품목명이 이미 등록돼 있는지 찾아 봅니다">🔍 유사 품명</button>
          </div>
        </div>
        <div class="f"><label>규격</label><input id="a_spec" style="width:160px"></div>
        <div class="f"><label>단위</label><input id="a_unit" style="width:70px" placeholder="BOX"></div>
        <div class="f"><label>단가</label><input id="a_price" type="number" step="0.01" style="width:100px"></div>
        <div class="f"><label>받은날</label><input id="a_noti" type="date" style="width:140px"></div>
        <div class="f"><label>비고</label><input id="a_remark" style="width:150px" placeholder="예) 담당자 구두통보"></div>
        <button class="btn btn-teal" id="a_addBtn" onclick="mcAdd()">＋ 등록</button>
        <span id="a_msg" style="align-self:center; font-size:12px; color:#6b7a89">상품을 고른 뒤 코드를 입력하세요.</span>
      </div>
    </div>
    <%-- 📄 계약정보 탭 (2026-10-27) — 위 [📄 계약] 창과 같은 표 + 직접 등록줄. 저장은 [📄 계약 엑셀]과 같은 길(/prod/contractSave.do)이라 규칙이 같다 :
         납품 시작일이 오늘 이전이면 판매단가가 바로 계약단가로 바뀌고, 미래면 「대기」로 두었다가 그날 바뀐다. 같은 시작일을 다시 넣으면 앞의 것을 대체한다. --%>
    <div class="mb2" id="mcPaneCt" style="display:none">
      <div class="tbwrap">
        <table id="mcCt">
          <thead><tr><th class="r" style="width:120px">계약단가</th><th class="r" style="width:100px" title="계약을 올릴 때의 판매단가">이전 단가</th>
            <th style="width:110px">납품 시작</th><th style="width:110px">납품 종료</th><th style="width:150px">상태</th><th>올린 파일 · 메모</th>
            <th style="width:190px">올린 때</th><th style="width:76px">지우기</th></tr></thead>
          <tbody id="mcCtTb"><tr><td colspan="8" class="empty">위 목록에서 상품 줄을 고르세요.</td></tr></tbody>
        </table>
      </div>
      <div class="addbar" id="mcCtBar">
        <%-- ★신규 코드 (2026-10-27) — 켜면 위에서 고른 상품 대신 여기 적은 코드·품명으로 상품코드를 새로 만들고 계약을 붙인다(계약 엑셀의 「새 코드 등록」과 같은 길). --%>
        <div class="f"><label>대상</label><label style="display:flex;align-items:center;gap:5px;height:34px;font-weight:700;color:#1f7a34;cursor:pointer" title="켜면 아래 칸에 적은 코드·품명으로 상품코드를 새로 만들고 계약을 붙입니다"><input type="checkbox" id="c_new" style="height:16px;width:16px" onchange="mcCtNewSync()"> 신규 코드</label></div>
        <div class="f c-newf" style="display:none"><label>품목코드 *</label><input id="c_cd" style="width:130px" autocomplete="off" placeholder="예) 9904013500" oninput="mcCtCdInfo()"></div>
        <div class="f c-newf" style="display:none"><label>품명 * <span id="c_cdInfo" style="font-weight:400;font-size:11.5px"></span></label><input id="c_nm" style="width:300px"></div>
        <div class="f c-newf" style="display:none"><label>과세</label><select id="c_tax" style="width:80px"><option>과세</option><option>면세</option></select></div>
        <div class="f c-newf" style="display:none"><label>단위</label><input id="c_unit" style="width:70px" placeholder="BOX"></div>
        <div class="f"><label>계약단가 *</label><input id="c_price" type="number" step="0.01" min="0" style="width:120px" onkeydown="if(event.keyCode===13) mcCtAdd()"></div>
        <div class="f"><label>납품 시작 *</label><input id="c_fr" type="date" style="width:150px"></div>
        <div class="f"><label>납품 종료</label><input id="c_to" type="date" style="width:150px" title="비우면 기한 없음"></div>
        <div class="f"><label>메모</label><input id="c_memo" style="width:240px" placeholder="예) 2026 하반기 삼성 계약" title="계약 이력의 「올린 파일」 칸에 남습니다. 비우면 「직접 입력」" onkeydown="if(event.keyCode===13) mcCtAdd()"></div>
        <button class="btn btn-teal" id="c_addBtn" onclick="mcCtAdd()">＋ 계약 등록</button>
        <span class="hint" id="c_msg">상품을 고른 뒤 계약단가와 납품 시작일을 넣으세요.</span>
      </div>
    </div>
  </div>
</div>

<div id="ov">
  <div class="box">
    <div class="mh"><b id="ovTit">상품코드 추가</b><button class="x" onclick="pcClose()">&times;</button></div>
    <div class="mb">
      <input type="hidden" id="f_seq">
      <%-- 새 코드는 9번대(2026-08-12) — 원천 코드(1000…)와 부딪히지 않게. 원천 코드를 직접 넣는 것은 막지 않는다. --%>
      <div class="fld"><label>상품코드 *</label><input id="f_cd" placeholder="예: 9000000001 (새 코드는 9번대)" title="새로 만드는 상품코드는 9로 시작합니다. 아래 줄의 새 코드가 미리 들어가 있습니다."></div>
      <div class="fld"><label>과세</label><select id="f_tax"><option value="과세">과세</option><option value="면세">면세</option></select></div>
      <%-- 코드 칸 바로 아래 줄 = 마지막으로 등록한 상품코드·상품명 (2026-08-12). 추가할 때만 나온다. --%>
      <div class="fld full lastcd" id="lastCd" style="display:none"></div>
      <%-- 거래처 칸은 규격 줄 오른쪽으로 옮겼다 (2026-08-20 요청 「규격 줄 2등분 우측」) — 아래 규격 옆에 있다. --%>
      <%-- ★상품명을 치고 칸을 벗어나면 **비슷한 상품이 이미 있는지** 알려 준다 (2026-08-17 요청).
           신규 등록 순간이 유일한 방어선이다 — 같은 물건을 다른 이름·다른 코드로 또 만들면
           ***재고가 두 코드로 갈라지고*** 뒤에 합칠 방법이 없다. 막지는 않는다(다른 물건일 수 있다). --%>
      <div class="fld full"><label>상품명 *</label>
        <div style="display:flex; gap:6px">
          <input id="f_nm" placeholder="상품명" style="flex:1" onblur="pcSimBlur()">
          <button type="button" class="btn" style="flex:0 0 auto" onclick="pcSimShow()"
                  title="비슷한 상품명이 이미 등록돼 있는지 찾아 봅니다">🔍 유사 상품</button>
        </div>
      </div>
      <%-- 규격·제조사명은 쓰던 값을 찾아 넣는다(2026-08-04) — 목록에 없으면 그냥 쳐도 된다 --%>
      <%-- ★규격 줄을 2등분 — 왼쪽 규격 · 오른쪽 거래처 (2026-08-20 요청). 둘 다 full 을 뗐다. --%>
      <div class="fld"><label>규격</label><input id="f_spec" placeholder="규격 — 쓰던 값 검색 (없으면 그냥 입력)" autocomplete="off"></div>
      <%-- ★[2026-08-17] 상품마스터에 **거래처 칸을 새로 만들어**(sql/prod_mst_vendor_alter.sql)
             여기서 「이 상품의 거래처」를 그대로 저장한다. 코드 칸이 필요 없어졌다.
           ⚠***거래처코드 매칭(아래 패널)과 다른 것***이다 :
             · 이 칸        = 「이 상품을 주로 대는 거래처」 — 사람이 보는 정보
             · 아래 매칭코드 = 「거래처가 부르는 코드 ↔ 우리 상품코드」 — 매입 자료를 잡는 열쇠
             매입 매칭은 여전히 코드가 있어야 도니, 코드를 붙일 때는 아래 패널을 쓴다.
           ★목록은 **입력칸 바로 아래**에 붙는다(규격·제조사와 같은 입력검색 방식 — pcAc 는 fixed 배치라
             칸이 어디 있든 따라온다). datalist 폐기·placeholder 축약 이력은 git(2026-08-17·18) 참고. --%>
      <div class="fld">
        <label>거래처</label>
        <input id="f_venQ" placeholder="거래처명 검색"
               autocomplete="off"
               title="이 상품을 주로 대는 거래처입니다. 매입 자료를 코드로 잡는 것은 아래 [거래처 매칭코드] 패널에서 합니다.">
        <input type="hidden" id="f_ven">
      </div>
      <div class="fld"><label>제조사명</label><input id="f_maker" placeholder="쓰던 값 검색 (없으면 그냥 입력)" autocomplete="off"></div>
      <div class="fld"><label>유형명</label><input id="f_type"></div>
      <%-- ★입수수량 입력칸은 **이 하나뿐**이다 (2026-08-20 「변수 중복」 지적) —
             수정 창에서는 이 칸(f_pack)을 통째로 아래 재고 표의 첫 칸(s_pkTd)으로 **옮겨 달고** 이 자리는 숨긴다.
             추가 창에서는 재고 표가 없으므로 여기 그대로 둔다. 값이 두 군데 살지 않으니 동기화도 없다. --%>
      <div class="fld" id="packFld"><label>입수수량</label><input id="f_pack" type="number" value="1"
           title="입수수량(BOX당 EA) — 고치면 BOX/EA 재고가 다시 나뉩니다"></div>
      <div class="fld"><label>조회순서</label><input id="f_sort" type="number" value="999999"></div>
      <div class="fld"><label>입고단가</label><input id="f_in" type="number" step="0.01" value="0"></div>
      <div class="fld"><label>판매단가</label><input id="f_sale" type="number" step="0.01" value="0"></div>
      <div class="fld"><label>도매단가</label><input id="f_whole" type="number" step="0.01" value="0"></div>
      <div class="fld"><label title="전 창고 합계 기준 적정재고 — 발주 추천에 씁니다">적정재고(전체)</label><input id="f_safe" type="number" value="0"></div>
      <div class="fld" id="f_safehqFld"><label title="본사 창고(A1·A2·A3) 합계 기준 적정재고 — 창고별 재고현황의 본사로 이동 추천에 씁니다">본사 적정재고</label><input id="f_safehq" type="number" value="" placeholder="비우면 없음"></div>
      <div class="fld"><label>판매기본수량</label><input id="f_base" type="number" value="0"></div>
      <div class="fld"><label>낱개바코드</label><input id="f_ubc"></div>
      <div class="fld"><label>박스바코드</label><input id="f_bbc"></div>
      <%-- ★상품 사진 (2026-12-22 사용자 「상품코드에 상품사진을」 · 「코드당 최대 2장」) — 칸 안은 asset/js/prod-photo.js 가 그린다(대표 · 추가 두 칸).
             수정 창에서는 넣는 즉시 저장 · 추가 창에서는 상품을 저장할 때 같이 올린다. 표 = docs/sql/20261222_prod_photo.sql --%>
      <%-- ★[2026-12-22 사용자 「두개중에 추가만 히든처리」] 대표 칸만 보인다 — «추가» 칸은 prod-photo.js 의 MAXN=1 이 숨긴다(2 로 올리면 되살아난다) --%>
      <div class="fld full" id="ppFld"><label title="대표 사진이 목록에 보입니다">상품 사진</label><div id="ppBox"></div></div>
      <%-- ★재고수량 (2026-08-20 요청) — **수정 창에만** 나온다(새 상품은 재고가 없다).
             재고 일괄조정(stockAdj.jsp)과 같은 칸 배열 : 현재고(BOX·EA·합계) → 수정BOX·수정EA → 증감.
           ★현재고는 창을 열 때 **이 상품 것만** 읽는다 — 목록(prodList)에 합계재고를 붙이면
             원장 집계가 조회마다 돌아 느려진다(재고 일괄조정에서 겪은 그 문제). 여기는 창 열 때 한 번뿐.
           ★저장은 stockAdjSave.do 재사용 — 덮어쓰지 않고 **차이만큼 조정행(IO_GB='A')** 이 남고,
             재고 일괄조정 화면의 [조정 이력]에서 똑같이 보이고 되돌릴 수 있다. --%>
      <div class="stk" id="stkBox" style="display:none">
        <%-- 괄호 안내(재고 일괄조정과 같은 방식…)는 뺐다 — 2026-08-20 요청 「표시삭제」 --%>
        <div class="cap">📦 재고수량 — 수정BOX·EA 칸(본사)이나 어비리·장서리 칸을 누르면 <b>창고별로 실사 수량</b>을 넣고, 창고마다 <b>차이만큼 조정</b>으로 저장됩니다</div>
        <%-- ★입수수량이 **제일 앞** (2026-08-20 요청) — 재고 일괄조정의 칸 순서(입수수량 → 재고들)와 같다.
               이 칸은 비어 있다가 수정 창을 열 때 위 상품 항목의 입수수량 입력칸(f_pack)이 **통째로 옮겨 들어온다**
               (pcStkOpen) — 같은 값을 두 칸에 두고 동기화하는 중복을 없앤 것(2026-08-20 「변수 중복」 지적). --%>
        <table>
          <thead><tr>
            <th>입수수량</th>
            <th style="background:#fbe3c6 !important;color:#8a4c0d !important;font-weight:800" title="모든 창고를 더한 재고 — 마우스를 올리면 창고별 수량">전체재고</th>
            <th>BOX재고</th><th>EA재고</th>
            <th id="s_curTh" style="background:#cfe2f7 !important;color:#1b4f86 !important;font-weight:800" title="본사 창고(본사 A1·A2·A3 …)를 모두 더한 재고 — BOX·EA 재고와 수정 칸이 이 기준입니다">본사재고</th>
            <th>수정BOX재고</th><th>수정EA재고</th><th id="s_dfTh">증감</th>
          </tr></thead>
          <tbody><tr id="s_tr">
            <td class="c" id="s_pkTd"></td>
            <td class="r" id="s_tot" style="background:#fdf3e4;font-weight:700">-</td>
            <td class="r" id="s_vb">-</td>
            <td class="r" id="s_ve">-</td>
            <td class="r" id="s_cur" style="background:#e8f1fb;font-weight:700">-</td>
            <td class="c"><input id="s_bx" type="number" readonly onmousedown="event.preventDefault();pcStkPop('HQ',this)" onfocus="pcStkPop('HQ',this)" title="누르면 본사 창고별(BOX · EA)로 실사 수량을 넣는 창이 뜹니다" style="cursor:pointer"></td>
            <td class="c"><input id="s_ea" type="number" readonly onmousedown="event.preventDefault();pcStkPop('HQ',this)" onfocus="pcStkPop('HQ',this)" title="누르면 본사 창고별(BOX · EA)로 실사 수량을 넣는 창이 뜹니다" style="cursor:pointer"></td>
            <td class="r" id="s_df"><span class="dim">-</span></td>
          </tr></tbody>
        </table>
        <div class="rmk"><label>사유</label><input id="s_rmk" placeholder="재고 조정 사유 (비우면 '상품코드등록에서 조정' 으로 남습니다)"></div>
        <%-- 이 상품의 조정 이력 (2026-08-20 요청) — 재고 일괄조정 하단 [조정 이력]과 같은 내용을 이 상품 것만.
             되돌리기는 stockAdj 와 같은 묶음(BATCH_NO) 단위 — 한 저장에 여러 상품이 섞였으면 **전부 함께** 내려간다. --%>
        <div class="his">
          <div class="hcap">📜 이 상품의 조정 이력</div>
          <div class="hgrid">
            <table>
              <thead><tr>
                <th>기준일자</th><th>창고</th><th class="r">전</th><th class="r">후</th><th class="r">증감</th>
                <th class="r">입수</th><th>사유</th><th>등록자</th><th>등록일시</th><th class="c">되돌리기</th>
              </tr></thead>
              <tbody id="s_hisBody">
                <tr><td colspan="10" class="c dim" style="padding:10px">-</td></tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
    <div class="mf">
      <button class="btn btn-teal" onclick="pcSave()">💾 저장</button>
      <button class="btn" onclick="pcClose()">닫기</button>   <%-- 2026-12-24 사용자 「저장을 취소 하고 위치 변경 그리고 취소를 닫기 로」 — 저장이 왼쪽 · 「취소」 글자는 「닫기」 --%>
    </div>
  </div>
</div>

<script>
var CTX='${pageContext.request.contextPath}';
/* 한 페이지 50행 — 목록이 화면 아래까지 늘어난 만큼 담는 양도 늘렸다(2026-08-01).
   화면보다 많으면 목록 칸 안에서 스크롤되고, 다 보고 나면 아래 페이지 버튼으로 넘어간다. */
/* ★[2026-08-17 요청 「하단 페이징 스크롤되게 변경」] **기본을 「전체 펼침」으로** 바꿨다(_all=true) —
     페이지 단추(‹ 1 … 11 12 ›)를 눌러 넘기는 대신 ***목록을 그냥 스크롤***해 훑는다.
     이미 있던 [▼ 전체 펼치기] 기능을 기본값으로 돌린 것이라 새 코드가 아니다.
   ★`.card` 가 이미 `overflow:auto` 이고 머리글이 `position:sticky` 라 **스크롤해도 머리글은 남는다.**
   ⚠[▲ 접기] 단추는 남겨 둔다 — 다시 페이지 단위로 보고 싶을 때 쓸 수 있어야 한다(되돌리는 문). */
var LIST=[], _view=[], _page=1, PAGE=50, _byseq={}, _tax='', _sel=null, _all=true;   // _all = 전체 펼침(기본)

function toast(s,t){ if(window._toast) window._toast(s, t||'info'); }
/* 확인창. ★단추 글자·아이콘을 **부르는 쪽이 정한다** (2026-08-17) —
   기본이 '삭제/🗑️' 로 박혀 있어서 거래해제 창에도 [삭제] 가 떴다(사용자 지적).
   ***창의 단추는 그 창이 실제로 하는 일을 말해야 한다.*** */
function confirmBox(msg, onOk, okText, icon){
  if(window._confirmBox){ window._confirmBox({ msg:msg, icon:icon||'🗑️', okText:okText||'삭제', onOk:onOk }); return; }
  if(confirm((''+msg).replace(/<br\s*\/?>/gi,'\n'))) onOk();
}
/* 알림 — ★공통 표준(ui-message.js)을 쓴다. **Swal 직접 사용 금지**(이 파일 머리 규칙).
   삭제 확인창과 같은 모양이라 사용자에게도 같은 창으로 읽힌다. 없으면 alert 로 내려간다. */
function alertBox(msg, icon){
  if(window._alertBox){ window._alertBox(msg, { icon: icon || 'ℹ️' }); return; }
  alert((''+msg).replace(/<br\s*\/?>/gi,'\n').replace(/<[^>]+>/g,''));
}
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function num(v){ return (v==null||v==='')?'':Number(v).toLocaleString(); }
function gv(id){ return (document.getElementById(id).value||'').trim(); }
function gnum(id){ var v=gv(id); return v===''?null:Number(v); }

/* ★done 콜백을 받는다(2026-08-17) — 상품을 새로 만든 뒤 **그 상품의 prodSeq 를 알아야** 매칭코드를
     붙일 수 있어서, 목록을 다시 읽고 나서 이어 할 일을 넘긴다. 인수를 안 주면 종전과 똑같이 동작한다. */
/* 다른 화면이 넘긴 검색어 (2026-11-05) — 월별 재고현황 상품 정보 창의 [상품코드등록 열기] 등. 목록을 읽은 뒤 검색칸에 넣고 거른다 */
var _pcPendQ='';
function pcTakeQ(q){ q=String(q||'').trim(); if(!q) return; var el=document.getElementById('q'); if(!el) return;
  if(!LIST.length){ _pcPendQ=q; return; }
  el.value=q; pcFilter(); _pcPendQ='';
  var first=document.querySelector('#tb tr[data-seq]'); if(first) pcSel(first, Number(first.getAttribute('data-seq')));   /* 첫 줄을 골라 아래 매칭코드·계약도 바로 보이게 */
  el.focus(); el.select(); }
window.addEventListener('message', function(e){ var d=e&&e.data; if(d&&d.type==='konetProdcdFind') pcTakeQ(d.q); });
(function(){ try{ var q=localStorage.getItem('konetProdcdQ'); if(q){ localStorage.removeItem('konetProdcdQ'); _pcPendQ=q; } }catch(e){} })();
/* ★속도 (2026-11-20 사용자 「속도점검」 — 운영 실측) : 2,268줄 표를 한 번 그리는 데 약 1.1초(글 만들기 0.33 · 스타일 0.23 · 배치 0.56)인데
     ①처음 열 때 두 번 그렸다 — 상품 목록을 받아 한 번, 이어서 계약 이력(ctLoad)을 받아 또 한 번.
     ②다른 화면에 갔다 돌아올 때마다(konetShown) 자료가 그대로여도 또 두 번 그렸다(약 2.2초 멈춤).
   ⇒ 상품 목록과 계약 이력을 «같이» 받아 한 번만 그린다. 받은 글이 지난번과 글자 하나 다르지 않으면 다시 그리지 않는다(_pcTxt·_ctTxt).
     계약 이력만 다시 읽을 때(계약 삭제 뒤 ctLoad)는 «납품기간» 칸만 바꿔 끼운다(ctPatch). */
var _pcTxt='', _ctTxt='';
function pcLoad(done, waitP){
  /* 다시 조회할 때는 사진 정보도 새로 읽는다 — 다른 PC·다른 화면에서 올린 사진이 [↻ 조회]로 보이게 (2026-12-23). 처음 열 때는 prod-photo.js 가 스스로 읽는다 */
  var phP = (!waitP && typeof window.ppReload === 'function') ? window.ppReload() : null;
  var pC=fetch(CTX+'/prod/contractList.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
    .then(function(r){ return r.text(); }).catch(function(){ return null; });   /* 계약 이력은 실패해도 목록은 그린다(종전 ctLoad 와 같이 조용히) */
  fetch(CTX+'/prod/prodList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'' })
    .then(function(r){ return r.text(); })
    .then(function(txt){ return pC.then(function(ctTxt){ return [txt, ctTxt]; }); })
    .then(function(a){ var txt=a[0], ctTxt=a[1], j; try{ j=JSON.parse(txt); }catch(e){ toast('목록 응답 오류','err'); return; }
      var same=(txt===_pcTxt) && (ctTxt==null || ctTxt===_ctTxt) && LIST.length>0;   /* 지난번과 같은 자료 — 그리기를 건너뛴다 */
      _pcTxt=txt;
      LIST=(j&&j.data)||[]; _byseq={}; LIST.forEach(function(o){ _byseq[o.prodSeq]=o; }); if(!same) _viewKey='';   /* 새 자료면 꼭 다시 그린다 (2026-11-05) */
      if(ctTxt!=null) ctApply(ctTxt);   /* 계약 이력을 그리기 전에 — 「납품기간」 칸이 첫 그리기에 같이 들어간다 */
      /* ★[2026-08-19] 고른 상품(_mcCur)도 **새로 읽은 줄로 갈아 끼운다** — 안 하면
         [⛔ 거래중지]·[▶ 거래해제] 를 누른 뒤에도 **옆날 상태**를 들고 있어
         매칭코드 잠금(아래 mcStopSync)이 그대로 남거나 풀리지 않는다. */
      if(_mcCur) _mcCur=_byseq[_mcCur.prodSeq]||_mcCur;
      pcUniqBuild();                     // 규격·제조사명 입력검색이 볼 값 목록(2026-08-04)
      /* ★처음 열 때 한 번에 그리기 (2026-12-23 사용자 「초기 화면 뜰 때 3단계로 리프레시되고 뜸」) — 종전엔 ①목록 ②매칭코드(주·서브 표시, 600여 줄 바뀌어 통째로 다시)
           ③사진 칸 이 따로 와서 세 번 바뀌어 보였다. 처음 한 번은 매칭코드(waitP)와 사진 정보(ppReadyP)를 기다렸다가(최대 2.5초) 한 번만 그린다 */
      if(waitP || phP){ var _ok=function(){ return null; }, _fin=false, _go=function(){ if(_fin) return; _fin=true; pcLoadFin(done); };
        Promise.all([ Promise.resolve(waitP).catch(_ok), Promise.resolve(phP || window.ppReadyP).catch(_ok) ]).then(_go); setTimeout(_go, 2500); return; }
      pcLoadFin(done);
    })
    .catch(function(e){ toast('통신오류: '+e.message,'err'); });
}
function pcLoadFin(done){
      pcFilter();
      if(_pcPendQ){ pcTakeQ(_pcPendQ); }   /* 다른 화면이 넘긴 검색어 (2026-11-05) */
      ctSide();                          // 계약 이력 창·하단 계약정보 탭 (계약은 위에서 같이 받았다 — 2026-11-20)
      mcStopSync();                      // 중지·해제가 반영되면 [＋ 등록] 잠금도 같이 맞춘다
      if(typeof done==='function'){ try{ done(); }catch(e){} }
}
function pcTab(g){
  _tax=g;
  Array.prototype.forEach.call(document.querySelectorAll('#taxTabs .t'), function(b){ b.classList.toggle('on', b.getAttribute('data-g')===g); });
  pcFilter();
}
/* 검색 칸은 글자마다 바로 거르지 않는다 (2026-11-05 속도) — 2,252줄 그리드를 통째로 다시 그리는 데 220~300ms 라 타자가 걸렸다.
   0.2초 멈추면 한 번만 거른다(Enter 는 바로). 거른 결과가 직전과 같으면(검색어·조건 같음) 다시 그리지도 않는다 — 자료를 새로 읽으면(pcLoad) 꼭 다시 그린다 */
var _pcFt=null, _viewKey='';
function pcFilterLazy(){ clearTimeout(_pcFt); _pcFt=setTimeout(pcFilter, 200); }
function pcFilter(){
  clearTimeout(_pcFt);
  var q=(document.getElementById('q').value||'').trim().toLowerCase();
  var mc=(document.getElementById('fMc')||{}).value||'';
  var sp=(document.getElementById('fStop')||{}).value||'';   // ★거래중지 조건(2026-08-17)
  var ph=!!(document.getElementById('fPh')||{}).checked;      // ★사진 조건(2026-12-22) — ppHas 는 prod-photo.js
  var ctf=(document.getElementById('fCt')||{}).value||'';    // ★계약 조건(2026-10-01) — _ctBy 는 계약 이력을 읽을 때(ctLoad) 채워진다
  _view=LIST.filter(function(o){
    if(_pcOnly && !_pcOnly[String(o.prodCd)]) return false;   /* 「이 코드만 보기」 (2026-10-27) */
    if(_tax && (''+(o.taxGb||''))!==_tax) return false;
    // 매칭 필터 — _mcCnt 는 하단 [거래처 매칭코드] 를 읽을 때 채워진다(상품별 건수)
    if(mc==='Y' && !_mcCnt[o.prodSeq]) return false;
    if(mc==='N' &&  _mcCnt[o.prodSeq]) return false;
    if(sp==='Y' && o.stopYn!=='Y') return false;
    if(sp==='N' && o.stopYn==='Y') return false;
    if(ph && !(window.ppHas && ppHas(o.prodCd))) return false;   /* ★사진 있는 것만 (2026-12-22) */
    if(ctf){
      var ca=_ctBy[String(o.prodCd)], has=!!(ca&&ca.length);
      if(ctf==='Y' && !has) return false;
      if(ctf==='N' && has) return false;
      if(ctf==='E'){ var cp=has?ctPick(o.prodCd):null, cc=cp?cp.cur:null, ck=cc?ctState(cc, cc, cp.nxt).k:''; if(ck!=='end' && ck!=='soon') return false; }   /* 다음 계약이 있으면 'next' 라 안 걸린다 (2026-10-28) */
    }
    if(!q) return true;
    return [o.prodCd,o.prodNm,o.spec,o.makerNm,o.typeNm,o.unitBarcode,o.boxBarcode]
      .some(function(v){ return (''+(v||'')).toLowerCase().indexOf(q)>=0; });
  });
  _page=1;
  var key=[q, mc, sp, ctf, ph, _tax, _all, (_pcOnly?Object.keys(_pcOnly).join(','):''), _view.length, (_view.length?_view[0].prodSeq+'-'+_view[_view.length-1].prodSeq:'')].join('\u0001');
  if(key===_viewKey && document.getElementById('tb').children.length) return;   /* 같은 검색어·조건이면 그리기 생략 (2026-11-05) */
  _viewKey=key; pcRender();
}
/* 그리드 한 줄 — pcRender 가 전 줄을, pcPatchRows 가 바뀐 줄만 그린다 (2026-11-05 속도 : 매칭코드 등록·삭제 뒤 2,252줄을 통째로 다시 그리던 220~300ms 를 없앰) */
function pcRowHtml(o){
    var c=(o.taxGb==='면세')?'#2e7d32':'#5a6b7a';
    /* ★이 상품코드가 **다른 주코드의 서브로 등록돼 있으면** 그렇게 적는다 (2026-08-17 요청) —
       매입등록 상품검색과 **같은 모양**(빨간 '서브' 배지 + → 주코드, 아래에 마스터 상품명).
       주코드를 누르면 그 상품 줄로 옮겨 간다(이미 있는 mcGoProd 를 쓴다). */
    var sb=_subOf[String(o.prodCd)], cdCell=esc(o.prodCd), mstNm='';
    /* ★거래중지 표시 (2026-08-17) — 목록에서 지우지 않는다(해제도 여기서 한다).
       ★코드 칸엔 **배지만 한 줄로** 붙인다 — 날짜는 오른쪽 [중지일] 칸에 따로 있다. */
    if(o.stopYn==='Y'){
      cdCell = '<span style="white-space:nowrap">' + cdCell
             + ' <span style="display:inline-block;padding:0 5px;border-radius:8px;'
             + 'background:#eceff1;color:#546e7a;font-size:11px;font-weight:700">중지</span></span>';
    }
    if(sb){
      var mp=_byseq[sb.prodSeq]||{};
      /* ★[2026-08-18 요청] 「서브 → 주코드」 줄만 **두 단계 크게** — 배지 11→12→13px, 코드 11.5→12.5→13.5px.
           누르는 자리인데 너무 작아 눈에 안 들어왔다. 아래 「마스터 : …」 는 읽기만 하는 줄이라 그대로 둔다. */
      /* ★[2026-09-22 요청 「주코드를 위에, 해당코드를 밑에」] 순서를 뒤집었다 —
           위 = [주] 주코드(누르면 그 상품으로) · 아래 = [서브] 이 줄 자신의 코드(중지 배지 포함).
           종전엔 제 코드가 위, 「서브 → 주코드」가 아래였다. 정렬·검색은 여전히 이 줄 자신의 코드(o.prodCd)로 한다. */
      var ownCd = cdCell;
      cdCell = '<div><span style="display:inline-block;padding:0 5px;border-radius:8px;'
             +  'background:#e3f2ee;color:#0f6b5e;font-size:13px;font-weight:700">주</span>'
             /* ★[2026-08-18] **인라인 onclick 을 없앴다** — 「주코드를 눌러도 다른 데로 간다 / 선택이 없어진다」가
                  이어졌다. 원인 후보 1순위는 ***문자열로 조립한 onclick 속성***이었다(코드를 따옴표로 감싸며
                  이스케이프가 어긋나면 핸들러가 통째로 죽고, ***누른 티도 안 난다*** — 화면은 직전 선택을
                  그대로 들고 있어 「다른 코드로 갔다」처럼 보인다).
                ⇒ 값은 **data 속성**으로만 싣고, 실제 처리는 **위임 핸들러 한 곳**에서 한다(아래 pcSubGoBind).
                  조립할 JS 문자열이 없어져 이 부류의 오류가 원천 차단된다. */
             +  ' <a href="javascript:;" class="subgo" data-cd="'+esc(sb.prodCd)+'" data-seq="'+sb.prodSeq+'"'
             +  ' style="font-size:13.5px;color:#1f7a4d;font-weight:700;text-decoration:underline"'
             +  ' title="주코드 '+esc(sb.prodCd)+' 를 선택합니다 — 화면은 그대로 있고 하단 매칭코드만 바뀝니다">'
             +  esc(sb.prodCd)+'</a></div>'
             +  '<div style="margin-top:2px"><span style="display:inline-block;padding:0 5px;border-radius:8px;'
             +  'background:#fdecea;color:#c0392b;font-size:13px;font-weight:700">서브</span> '+ownCd+'</div>';
      /* ★상품명도 코드와 «같은 차례»로 (2026-10-01 사용자 「주코드·서브코드 명칭 오류 수정(순서 오류)」) —
           코드 칸은 09-22 에 위 = [주] 주코드 · 아래 = [서브] 제 코드로 뒤집었는데 상품명 칸은 그대로(위 = 제 이름 · 아래 = 마스터 이름)라
           옆으로 읽으면 주코드 옆에 서브의 이름이 놓였다. 이름도 위 = 마스터(주코드) 이름 · 아래 = 이 줄(서브) 이름으로 맞춘다. */
      if(mp.prodNm) mstNm='<div style="font-size:11.5px;color:#8a97a3;margin-bottom:2px">마스터 : '+esc(mp.prodNm)+'</div>';
    }
    /* ★중지된 줄은 class="stopped" — 색칠하기는 CSS 가 한다(2026-08-19 요청) */
    return '<tr'+(o.stopYn==='Y'?' class="stopped"':'')+' data-seq="'+o.prodSeq+'" onclick="pcSel(this,'+o.prodSeq+')" ondblclick="pcOpen('+o.prodSeq+')">'
      +'<td class="code">'+cdCell+'</td><td class="nm">'+mstNm+esc(o.prodNm)+'</td>'   /* 마스터(주) 이름이 위 · 이 줄 이름이 아래 — 코드 칸과 같은 차례 */
      /* ★칸 순서는 위 thead 와 **똑같이** 유지한다(2026-08-20 거래처명 칸 삭제) :
           규격 → 제조사 → 유형 → 적정재고 → 과세 → 입수 → 입고가 → 판매가 → 도매가
           → 중지일 → 매칭 → 기본수량 → 낱개BC → 박스BC
         ★거래처명 칸은 뺐다(2026-08-20 요청) — 값(VENDOR_CD/NM)은 마스터에 그대로, 수정 창에서 본다. */
      +'<td title="'+esc(o.spec)+'">'+esc(o.spec)+'</td>'   /* 잘려도 마우스로 전체를 본다 */
      +'<td title="'+esc(o.makerNm)+'">'+esc(o.makerNm)+'</td><td title="'+esc(o.typeNm)+'">'+esc(o.typeNm)+'</td>'
      +'<td class="num">'+num(o.safeStock)+(o.safeStockSrc==='A'?' <sup style="color:#137a6c;font-weight:800" title="자동 산출값(품목별재고현황 ▸ 적정재고 산출). 여기서 고쳐 저장하면 수기가 됩니다">A</sup>':'')+'</td>'   /* 출처 배지(2026-09-17) */
      +'<td><span class="tx" style="background:'+c+'">'+esc(o.taxGb||'-')+'</span></td>'
      +'<td class="num">'+num(o.packQty)+'</td><td class="num">'+num(o.inPrice)+'</td>'
      +'<td class="num">'+num(o.salePrice)+'</td><td class="num">'+num(o.wholePrice)+'</td>'
      +'<td style="white-space:nowrap;font-size:12.5px">'+(_ctHtml[o.prodSeq]=ctCell(o))+'</td>'   /* 납품기간 (2026-10-01) — 계약 엑셀 · 그린 글은 _ctHtml 에 (ctPatch 가 견준다 2026-11-20) */
      /* 중지일 — 값이 있으면 회색으로. 코드 아래 배지와 겹치지만, ***칸으로도 있어야*** 훑거나
         엑셀로 뽑을 때 읽힌다(2026-08-17 요청). */
      +'<td style="white-space:nowrap;color:#546e7a">'+(o.stopYn==='Y'?esc(pcFmtDt8(o.stopFrDt)):'')+'</td>'
      // 매칭 = 이 상품에 붙여 둔 거래처 코드 수. 0이면 그 코드로 오는 자료는 미매핑이 된다
      +'<td>'+(_mcCnt[o.prodSeq] ? ('<span class="tag">'+_mcCnt[o.prodSeq]+'</span>') : '<span class="tag tag-n">0</span>')+'</td>'
      /* ★기본수량은 **매칭 뒤**다(2026-08-18) — 머리글과 순서를 맞춘 것이다. 어긋나면 값이 밀린다. */
      +'<td class="num">'+num(o.saleBaseQty)+'</td>'
      +'<td class="ppc">'+(window.ppBtn?ppBtn(o.prodCd):'')+'</td>'   /* 사진 칸 (2026-12-22) — [보기](사진 있을 때) · [저장] */
      +'<td>'+esc(o.unitBarcode)+'</td><td>'+esc(o.boxBarcode)+'</td>'
    +'</tr>';
}
var _rgen=0, _rq=null, PC_FIRST=200, PC_CHUNK=400;   /* 나눠 그리기 (2026-11-20 속도) — _rq = 아직 안 붙인 줄 {gen, rows, i} */
function pcChunk(all){
  var q=_rq; if(!q || q.gen!==_rgen) return;
  var tb=document.getElementById('tb'), end=all ? q.rows.length : Math.min(q.i+PC_CHUNK, q.rows.length);
  tb.insertAdjacentHTML('beforeend', q.rows.slice(q.i,end).map(pcRowHtml).join(''));
  q.i=end;
  if(_sel!=null && !tb.querySelector('tr.sel')){ var sr=tb.querySelector('tr[data-seq="'+_sel+'"]'); if(sr) sr.classList.add('sel'); }   /* 고른 줄이 뒤쪽에 있으면 붙일 때 표시 */
  if(q.i>=q.rows.length){ _rq=null; return; }
  setTimeout(function(){ pcChunk(false); }, 0);
}
function pcFlush(){ if(_rq) pcChunk(true); }   /* 남은 줄을 지금 다 붙인다 — 줄을 찾기 전에 부른다 */
function pcRender(){
  var tot=_view.length, pages=Math.max(1,Math.ceil(tot/PAGE)); if(_page>pages)_page=pages;
  document.getElementById('cnt').textContent=tot.toLocaleString()+'건 / 전체 '+LIST.length.toLocaleString()+'건';
  // ★_sel 은 지우지 않는다 — 매칭코드 등록 후 목록을 다시 그려도 고른 상품이 풀리면 안 된다
  //   (그 행이 이번 화면에 없으면 아래 복원에서 자연히 표시만 안 된다)
  var tb=document.getElementById('tb');
  /* ★[2026-12-22 사용자 「체크했는데 다보이네요」] 0건이어도 **붙이던 나머지 줄은 먼저 버린다** — 전에는 아래 `_rgen++` 보다 앞에서 돌아가 버려,
       앞 그리기가 나눠 붙이던 줄(200번째부터)이 「데이터가 없습니다」 밑에 그대로 이어 붙었다(사진 조건이 켜진 채 새로고침하면 늘 그랬다). */
  _rgen++; _rq=null;
  if(!tot){ tb.innerHTML='<tr><td colspan="18" class="empty">데이터가 없습니다.</td></tr>'; _pager(0,1,0); return; }
  // 펼침(_all)이면 조회된 전 건을 한 번에 — 페이지 버튼 대신 목록 스크롤로 훑는다
  var from = _all ? 0 : (_page-1)*PAGE, to = _all ? tot : Math.min(from+PAGE, tot);
  /* ★나눠 그리기 (2026-11-20 속도) — 2,268줄을 한 번에 넣으면 1.1초 동안 화면이 멈춘다. 앞 PC_FIRST 줄을 먼저 넣고(0.1초) 나머지는 PC_CHUNK 줄씩 이어 붙인다.
       ⚠스크롤을 내려 둔 상태(저장 뒤 다시 그리기 등)에서는 한 번에 그린다 — 나눠 그리면 잠깐 짧아진 표 때문에 보던 자리가 맨 위로 튄다.
       ⚠줄을 찾는 곳(↑↓ 이동·주코드로 가기)은 먼저 pcFlush() 로 남은 줄을 다 붙인다. 새로 그리면(_rgen — 위에서 올린다) 붙이던 것은 버린다. */
  var rows=_view.slice(from,to), card=document.querySelector('.card');
  if(rows.length > PC_FIRST+PC_CHUNK && !(card && card.scrollTop>0)){
    tb.innerHTML=rows.slice(0,PC_FIRST).map(pcRowHtml).join('');
    _rq={gen:_rgen, rows:rows, i:PC_FIRST}; setTimeout(function(){ pcChunk(false); }, 0);
  } else tb.innerHTML=rows.map(pcRowHtml).join('');
  // 선택행 하이라이트 복원 — 매칭코드를 등록하면 목록을 다시 그리는데, 고른 상품 표시가 풀리면 안 된다
  if(_sel!=null){ var sr=tb.querySelector('tr[data-seq="'+_sel+'"]'); if(sr) sr.classList.add('sel'); }
  _pager(pages,_page,tot,from,to);
}
/* ★매칭코드가 바뀐 줄만 바꿔 끼운다 (2026-11-05 속도) — 매칭 건수(_mcCnt)나 서브→주코드 표시(_subOf)가 달라진 상품 줄만.
     oldCnt·oldSub = 다시 읽기 전 지도(mcIndex 가 새 객체를 만들므로 옛 것은 그대로 남는다). 화면에 없는 줄(다른 페이지)은 건너뛴다. */
function pcPatchRows(oldCnt, oldSub){
  var tb=document.getElementById('tb'); if(!tb) return;
  var seqs={}, k;
  for(k in _mcCnt){ if((_mcCnt[k]||0)!==(oldCnt[k]||0)) seqs[k]=1; }
  for(k in oldCnt){ if((_mcCnt[k]||0)!==(oldCnt[k]||0)) seqs[k]=1; }
  var cds={}, key=function(s){ return s ? (s.prodSeq+'/'+s.prodCd) : ''; };
  for(k in _subOf){ if(key(_subOf[k])!==key(oldSub[k])) cds[k]=1; }
  for(k in oldSub){ if(key(_subOf[k])!==key(oldSub[k])) cds[k]=1; }
  if(Object.keys(cds).length) LIST.forEach(function(o){ if(o.prodCd && cds[String(o.prodCd)]) seqs[o.prodSeq]=1; });
  /* ★바뀐 줄이 많으면 통째로 새로 그린다 (2026-11-20 속도 실측) — 매칭코드가 표보다 늦게 오면 600여 줄이 바뀌는데, 한 줄씩 찾아 바꾸면 1.1초 멈췄다.
       새로 그리기는 나눠 그리기(pcRender)라 화면이 안 멈춘다. 몇 줄만 바뀌는 평소(매칭코드 등록·삭제)는 종전대로 그 줄만 */
  if(Object.keys(seqs).length > 150 && tb.querySelector('tr[data-seq]')){ _viewKey=''; pcRender(); return; }   /* 아직 안 그린 표(불러오는 중)는 건드리지 않는다 */
  var tmp=document.createElement('tbody');
  for(k in seqs){
    var tr=tb.querySelector('tr[data-seq="'+k+'"]'), o=_byseq[k];
    if(!tr || !o) continue;
    tmp.innerHTML=pcRowHtml(o); var nt=tmp.firstChild; if(!nt) continue;
    if(tr.classList.contains('sel')) nt.classList.add('sel');
    tr.parentNode.replaceChild(nt, tr);
  }
}
/* 페이지를 넘기면 목록 맨 위로 — 스크롤이 중간에 있던 채로 다음 장이 그려지면 첫 줄을 놓친다 */
function _go(p){ _page=p; pcRender(); var c=document.querySelector('.card'); if(c) c.scrollTop=0; }
function pcSel(tr,seq){
  var tb=document.getElementById('tb');
  Array.prototype.forEach.call(tb.querySelectorAll('tr.sel'),function(r){ r.classList.remove('sel'); });
  tr.classList.add('sel'); _sel=seq;
  mcPickProd(seq);           // 아래 [거래처 매칭코드] 패널을 이 상품으로 맞춘다
  pcStopBtnSync();           // ★고른 상품이 중지 상태면 단추를 [거래해제] 로 (2026-08-17 요청)
}
/* 단추 하나로 중지·해제를 다 한다 — 두 개를 나란히 두면 어느 것이 지금 쓸 것인지 헷갈린다.
   ★고른 상품의 상태를 단추가 그대로 말해 준다. 아무것도 안 골랐으면 기본 문구. */
function pcStopBtnSync(){
  var b=document.getElementById('btStop'); if(!b) return;
  var o=(_sel!=null)?(_byseq[_sel]||{}):{};
  if(o.stopYn==='Y'){
    b.textContent='▶ 거래해제';
    b.title='이 코드를 다시 매입·판매에 쓸 수 있게 합니다'
          + (o.stopFrDt ? (' (지금 '+pcFmtDt8(o.stopFrDt)+' 부터 중지)') : '');
  }else{
    b.textContent='⛔ 거래중지';
    b.title='이 코드를 앞으로 쓰지 않게 표시합니다(옛 자료는 그대로)';
  }
}
function pcEditSel(){ if(_sel==null){ toast('수정할 행을 먼저 선택하세요.','warn'); return; } pcOpen(_sel); }
/* 복사등록 (사용자 2026-09-07) — 고른 상품의 값을 담은 채 새 코드로 등록 창을 연다. 원본은 건드리지 않는다. */
function pcCopySel(){ if(_sel==null){ toast('복사할 행을 먼저 선택하세요.','warn'); return; } pcOpen(_sel, true); }
function pcDelSel(){ if(_sel==null){ toast('삭제할 행을 먼저 선택하세요.','warn'); return; } pcDel(_sel); }
/* 하단 줄 = [보고 있는 범위 · 전체 건수] + [페이지 버튼] + [펼치기/접기] (2026-08-01 요청)
   펼치기 = 조회된 전 건을 한 화면에 붙여 스크롤로 훑는다(Ctrl+F 검색·전체 복사에도 쓴다). */
/* ★[2026-09-22] 이 줄은 이제 그리지 않는다 — #pager 자리가 높이 막대(pcMcGrip)가 됐다. 목록은 늘 전체(_all).
     부르는 자리(pcRender 두 곳)는 그대로 두고 여기서 바로 돌아간다 — 막대 모양을 덮어쓰지 않게. */
function _pager(pages,cur,tot,from,to){
  _all=true; return;
  var el=document.getElementById('pager');
  if(!tot){ el.innerHTML=''; return; }
  var info = _all
    ? '<span class="pinfo">전체 <b>'+tot.toLocaleString()+'</b>건 펼침 — 목록을 스크롤하세요</span>'
    : '<span class="pinfo">'+(from+1).toLocaleString()+'~'+to.toLocaleString()+' / <b>'+tot.toLocaleString()+'</b>건</span>';
  var h='';
  if(!_all && pages>1){
    h+='<button '+(cur<=1?'disabled':'')+' onclick="_go('+(cur-1)+')">‹</button>';
    var f=Math.max(1,cur-3), t=Math.min(pages,cur+3);
    if(f>1){ h+='<button onclick="_go(1)">1</button>'; if(f>2)h+='<span class="ell">…</span>'; }
    for(var p=f;p<=t;p++) h+='<button class="'+(p===cur?'on':'')+'" onclick="_go('+p+')">'+p+'</button>';
    if(t<pages){ if(t<pages-1)h+='<span class="ell">…</span>'; h+='<button onclick="_go('+pages+')">'+pages+'</button>'; }
    h+='<button '+(cur>=pages?'disabled':'')+' onclick="_go('+(cur+1)+')">›</button>';
  }
  var btn = _all
    ? '<button class="pmore" onclick="pcCollapse()" title="한 페이지씩 보기로 돌아갑니다">▲ 접기</button>'
    : (tot>PAGE ? '<button class="pmore" onclick="pcExpand()" title="조회된 '+tot.toLocaleString()+'건을 한 번에 펼쳐 스크롤로 봅니다">▼ 전체 펼치기</button>' : '');
  el.innerHTML = info + h + btn;
}
function pcExpand(){ _all=true; pcRender(); var c=document.querySelector('.card'); if(c) c.scrollTop=0; }
function pcCollapse(){ /* 2026-09-22 페이지 나눔 없앰 — 늘 전체 펼침. 부르는 곳이 남아 있어도 아무 일 안 한다 */ }
function _set(id,v){ document.getElementById(id).value=(v==null?'':v); }

/* ── 신규등록 창 「최종 코드」 안내 (2026-08-12 요청) ─────────────────────────────
   새 상품코드를 붙이려면 '지금 어디까지 썼나'를 먼저 알아야 한다. 목록은 코드순이라
   ★맨 끝 줄이 최근 등록분이 아니다. 그래서 두 가지를 같이 낸다:
     ① 가장 최근 등록(REG_DTTM 기준 · 코드 + 상품명) ② ★9번대 최대 코드 → 다음 코드(아래 규칙).
   ★자릿수가 다른 코드는 한 줄에 세우지 않는다 — 섞이면 '가장 큰 코드'가 뜻을 잃는다.
   ★수정은 REG_DTTM 을 안 건드리므로(updateProd 는 제자리 UPDATE) '최근 등록'이 실제 신규 등록순 그대로다.
   ★목록(LIST)은 이미 화면에 들어와 있으므로 서버를 부르지 않는다. 탭·검색은 화면단 필터라
     LIST 는 늘 전체다 — '최근 등록'이 지금 보고 있는 탭에 따라 달라지지 않는다.
   같은 것이 상품(품목)관리(prodmst.jsp)·매입/매출 거래처(vendorMng.jsp)에 있다 — 규칙을 고치면 함께. */
var _nextCd = '';
function _cdParse(cd){                       // 코드 → {pre, num, w} · 끝의 숫자 덩어리를 본다
  var m=/^(.*?)(\d+)$/.exec(String(cd==null?'':cd));
  if(!m || m[2].length>15) return null;      // 16자리 넘는 숫자는 Number 로 정확히 못 다룬다 → 아예 추천하지 않는다
  return { pre:m[1], num:m[2], w:m[2].length };
}
function _cdNext(cd){                        // 같은 접두·자릿수로 +1 (자릿수가 넘치면 그대로 늘어난다)
  var p=_cdParse(cd); if(!p) return '';
  var n=String(Number(p.num)+1);
  while(n.length<p.w) n='0'+n;
  return p.pre+n;
}
/* ── ★새 상품코드는 「9」로 시작한다 (2026-08-12 확정) ───────────────────────────
   원천 코드(웰스토리 발주현황표)는 `1000…` 번대다. 우리가 직접 붙이는 코드를 그 번호대에
   끼워 넣으면 뒤에 들어올 원천 코드와 부딪친다 → ★신규 코드는 9번대만 쓴다.
   그래서 '다음 코드'는 최근 등록분의 형식이 아니라 ★9로 시작하는 코드 중 최대값 +1.
   자릿수는 9번대 코드가 있으면 그 중 가장 최근 등록분을 따르고, 하나도 없으면 NEW_W
   (10자리 = 원천 코드와 같은 길이) 로 9000000001 부터 시작한다.
   ★9가 아닌 코드도 등록은 막지 않는다 — 원천 코드를 손으로 넣어야 할 때가 있다(안내만 한다). */
var NEW_PRE='9', NEW_W=10;
function _isNewCd(cd){ return /^9\d*$/.test(String(cd==null?'':cd)); }   // 9로 시작하는 숫자코드
function pcNineInfo(list){                   // 9번대 최대코드 → 다음코드
  var nine=[], recent=null;
  list.forEach(function(o){
    if(!_isNewCd(o.prodCd)) return;
    nine.push(o);
    if(!recent || String(o.regDttm||'') > String(recent.regDttm||'')) recent=o;
  });
  if(!nine.length){                          // 9번대가 아직 하나도 없다 → 시작 코드를 만들어 준다
    var s='1'; while(s.length < NEW_W-1) s='0'+s;
    return { max:null, next:NEW_PRE+s };
  }
  var w=String(recent.prodCd).length, max=null, mx=-1;   // 자릿수가 섞여 있으면 최근 등록분의 형식만 센다
  nine.forEach(function(o){
    var c=String(o.prodCd); if(c.length!==w) return;
    if(Number(c) > mx){ mx=Number(c); max=c; }
  });
  return { max:max, next:max?_cdNext(max):'' };
}
function pcLastInfo(){
  var last=null;
  LIST.forEach(function(o){                  // REG_DTTM 은 'YYYY-MM-DD HH:MM:SS' 문자열이라 그대로 비교된다
    if(!o.regDttm) return;
    if(!last || String(o.regDttm) > String(last.regDttm)) last=o;
  });
  // 등록일시가 아예 없는 자료면 코드가 가장 큰 줄을 대신 잡는다
  if(!last) LIST.forEach(function(o){ if(!last || String(o.prodCd) > String(last.prodCd)) last=o; });
  var n=pcNineInfo(LIST);
  return { last:last, max:n.max, next:n.next };   // 목록이 비어 있어도 시작 코드는 낸다
}
function pcLastCdShow(on){
  var el=document.getElementById('lastCd'); if(!el) return;
  _nextCd='';
  var i = on ? pcLastInfo() : null;
  if(!i){ el.style.display='none'; el.innerHTML=''; return; }
  var h='';
  if(i.last)                                 // 최근 등록은 9번대가 아니어도 그대로 보여 준다(무엇을 마지막에 넣었나)
    h+='🕘 <span class="dim">최근 등록</span> <b>'+esc(i.last.prodCd)+'</b> '
     + '<span class="nmx" title="'+esc(i.last.spec||'')+'">'+esc(i.last.prodNm||'(이름 없음)')+'</span>'
     + (i.last.regDttm ? ' <span class="dim">· '+esc(String(i.last.regDttm).slice(0,10))+'</span>' : '')
     + ' <span class="dim">·</span>';
  h+=' <span class="dim">9번대 마지막</span> '
   + (i.max ? '<b>'+esc(i.max)+'</b>' : '<span class="dim">아직 없음</span>');
  if(i.next){
    _nextCd=i.next;
    h+=' <span class="dim">→ 새 코드</span> <b>'+esc(i.next)+'</b>'
     + ' <button type="button" onclick="pcUseNext()" title="상품코드 칸에 넣습니다. 창을 열면 이미 들어가 있습니다 — 그대로 두거나 직접 쳐도 됩니다.">넣기</button>';
  }
  el.innerHTML=h; el.style.display='flex';
}
/* 추가/수정 창의 거래처 콤보 — 아래 [거래처 매칭코드] 패널이 읽어 둔 VEN 을 그대로 쓴다.
   ★따로 불러오지 않는다 — 두 곳이 다른 목록을 보여 주면 어느 것이 맞는지 알 수 없다.
   ⚠VEN 은 mcLoad 가 채운다. 아직 비어 있으면 '(해당없음)' 만 남는다 — 거래처 없이도 등록은 된다. */
/* 거래처 후보를 **입력검색과 같은 자료 구조**(_uniq.ven)에 담는다 — 그림·조작이 저절로 같아진다.
   ★표시는 「이름 [코드]」 — 같은 이름이 둘일 때 가려낼 수 있어야 한다.
   ★고르면 pcAcPick 이 이름을 칸에 넣고, 숨은 칸(f_ven)에 **코드**를 담는다(서버에 보내는 값은 코드). */
function pcVenFill(){
  _uniq.ven=(VEN||[]).filter(function(v){ return v.vendorCd; })
    .map(function(v){ return { v:(v.vendorNm||v.vendorCd)+' ['+v.vendorCd+']', n:0, cd:v.vendorCd }; });
}
function pcUseNext(){
  if(!_nextCd) return;
  var el=document.getElementById('f_cd');
  el.value=_nextCd; el.focus();
}

/* seq = 고칠 상품(없으면 추가) · copy = **복사등록**(사용자 2026-09-07)
     — 고른 상품의 값을 그대로 담되 **새 상품으로 저장**한다. 비슷한 상품(규격·색만 다른 것)을
       매번 처음부터 치지 않게. 코드는 9번대 새 코드가 들어가고 고칠 수 있다(f_seq 를 비워 두므로 저장은 등록).
     ★재고 칸은 안 띄운다(새 상품이라 현재고가 없다) · 유사 이름 확인은 다시 돈다(같은 이름으로 또 만들 수 있으므로). */
function pcOpen(seq, copy){
  var o=(seq!=null)?_byseq[seq]:null;
  var isNew=(!o || !!copy);                     // 복사등록도 '새로 만드는 것'
  _pcSimLast = (o && !copy) ? String(o.prodNm||'') : '';   // ★새로 열면 유사 확인을 다시 한다(수정은 원래 이름은 넘긴다)
  document.getElementById('ovTit').textContent = o ? (copy ? ('상품코드 복사등록 — 원본 '+o.prodCd) : ('상품코드 수정 — '+o.prodCd)) : '상품코드 추가';
  _set('f_seq', (o&&!copy)?o.prodSeq:'');
  _set('f_cd', (o&&!copy)?o.prodCd:''); document.getElementById('f_cd').readOnly=(!!o&&!copy);   // 수정 시 코드는 잠금
  _set('f_nm', o?o.prodNm:''); _set('f_spec', o?o.spec:'');
  _set('f_maker', o?o.makerNm:''); _set('f_type', o?o.typeNm:'');
  // 새 상품의 과세 첫 값 = 회사 설정 「상품 기본 과세 유형」(회사 정보 수정 「기능」, 2026-09-11)
  _set('f_tax', o?(o.taxGb||'과세'):((window.konetSet && konetSet.f('prodTax')) || '과세'));
  _set('f_pack', o?(o.packQty!=null?o.packQty:1):1);
  _set('f_sort', o?(o.sortOrd!=null?o.sortOrd:999999):999999);
  _set('f_in', o?(o.inPrice!=null?o.inPrice:0):0);
  _set('f_sale', o?(o.salePrice!=null?o.salePrice:0):0);
  _set('f_whole', o?(o.wholePrice!=null?o.wholePrice:0):0);
  _set('f_safe', o?(o.safeStock!=null?o.safeStock:0):0);
  pcHqSafeFill(o && !copy ? o.prodCd : null);   /* 본사 적정재고 (2026-12-19) */
  _set('f_base', o?(o.saleBaseQty!=null?o.saleBaseQty:0):0);
  _set('f_ubc', o?o.unitBarcode:''); _set('f_bbc', o?o.boxBarcode:'');
  /* ★거래처 코드 묶음 (2026-08-17) — **추가할 때만** 쓴다. 수정은 아래 패널에서 목록을 보며 고친다. */
  /* ★거래처 코드 묶음은 **추가·수정 둘 다** 쓴다(2026-08-17) — 이미 있는 상품에 코드를 붙일 때도
     아래 패널까지 내려가지 않아도 된다. **값은 열 때마다 비운다** — 남아 있으면 다른 상품에
     엉뚱한 코드를 또 붙인다(이 칸은 「지금 새로 붙일 코드」를 받는 자리다). */
  /* 거래처 — 저장된 값을 그대로 보여 준다(수정). 이름은 지금 목록에서 찾아 붙여 **바뀐 이름도 반영**한다. */
  pcVenFill();                                         // 거래처 목록 = 아래 패널과 같은 자료(VEN)
  _set('f_ven', o?(o.vendorCd||''):'');
  _set('f_venQ', o&&o.vendorCd ? ((mcVenNm(o.vendorCd)||o.vendorNm||'')+' ['+o.vendorCd+']') : '');
  pcLastCdShow(isNew);                // 추가·복사등록일 때만 「최근 등록 코드·상품명」 줄을 낸다 (수정은 코드가 잠겨 있어 쓸모없다)
  if(window.ppOpen) ppOpen((o&&!copy)?o.prodCd:null);   /* 상품 사진 칸 (2026-12-22) — 추가·복사등록이면 빈 칸(저장할 때 같이 올린다) */
  pcStkOpen(copy?null:o);             // 재고수량 칸 — 수정이면 이 상품의 현재고를 읽어 채운다(추가·복사등록이면 숨김)
  // 추가는 9번대 새 코드를 미리 넣어 둔다 — 아래에서 코드 칸을 select 하므로 그냥 쳐서 바꿀 수 있다
  if(isNew && _nextCd) _set('f_cd', _nextCd);
  document.getElementById('ov').classList.add('on');
  pcAcClose();                        // 이전에 열려 있던 규격·제조사 후보창은 닫고 시작한다
  // 창을 열면 곧바로 칠 수 있게(2026-08-04) — 추가는 상품코드에 포커스.
  // ★수정 창은 아무것도 선택하지 않는다 (2026-08-20 요청 「기본선택이 상품명인데 선택없게」) —
  //   상품명이 통째로 선택된 채 열려 키를 잘못 누르면 이름이 날아갔다.
  if(isNew){
    var first=document.getElementById('f_cd');
    setTimeout(function(){ if(first){ first.focus(); if(first.select) first.select(); } }, 0);
  }
}
function pcClose(){ document.getElementById('ov').classList.remove('on'); pcAcClose(); }

/* ==================== 재고수량 (수정 창의 재고 칸) ====================
   재고 일괄조정(stockAdj.jsp)의 한 줄 판 — 규칙을 그 화면과 똑같이 둔다.
   ★현재고 = /prod/stockQtyMap.do (원장 합계, 대시보드가 쓰는 가벼운 조회 — 2026-08-07 실측 29ms).
     ***목록 조회(prodList)에는 붙이지 않는다*** — 전 품목 원장 집계가 조회마다 돌면
     재고 일괄조정에서 겪은 「현재고 계산 때문에 조회가 느려지는」 문제가 여기서도 생긴다.
     창을 여는 순간 한 번만 읽는다.
   ★BOX/EA 분해 = 현재고를 입수수량으로 나눈 표시일 뿐(음수는 부호 유지 — stockAdj 와 동일).
     입수수량 칸(f_pack)을 고치면 그 자리에서 다시 나눈다(수정칸도 같이 맞춰 증감 0).
   ★저장 = /prod/stockAdjSave.do 재사용 — 차이만큼 조정행(A)+이력. 되돌리기는 재고 일괄조정의 [조정 이력]. */
var _stk=null, _stkSeq=null;   /* 2026-12-19 창고별 — _stk = {wq:{창고:지금 수량}, nm:{창고:이름}, grps:[{k,nm,whs}], ed:{창고:{bef,aft}}} · null 이면 아직 못 읽음(재고 저장은 건너뜀) */
function pcStkG(k){ return (_stk && _stk.grps.filter(function(g){ return g.k===k; })[0]) || null; }
function pcStkBef(k){ var g=pcStkG(k), t=0; if(g) g.whs.forEach(function(w){ t+=(_stk.wq[w]||0); }); return t; }
function pcStkSum(k){ var g=pcStkG(k), t=0; if(g) g.whs.forEach(function(w){ t+=(_stk.ed[w] ? _stk.ed[w].aft : (_stk.wq[w]||0)); }); return t; }
function pcStkTip(k){ var g=pcStkG(k); if(!g) return ''; return g.whs.map(function(w){ var b=_stk.wq[w]||0, a=_stk.ed[w]?_stk.ed[w].aft:b; return _stk.nm[w]+' : '+b+(a!==b?' → '+a:''); }).join('\n'); }
/* ★창고별 재고 (2026-12-19 사용자 「상품코드등록도 재고수정 수정해줘요」 — 재고 일괄조정과 같은 방식)
   본사재고(본사 창고 모두) = BOX·EA 재고와 수정 칸의 기준 · 그 밖 사업장(어비리·장서리…)은 뒤 칸 — 칸을 누르면 창고별 BOX · EA 창.
   저장하면 바뀐 창고마다 stockAdjSave.do 를 따로 부른다(창고마다 차이만큼 조정 · 직원이면 창고마다 승인 요청). */
function pcStkOpen(o){
  var box=document.getElementById('stkBox');
  _stk=null; _stkSeq=o?String(o.prodSeq):null;
  document.getElementById('s_rmk').value='';
  /* ★입수수량 입력칸(f_pack)은 하나뿐 — 수정 창에서는 재고 표 첫 칸으로 옮겨 달고 위 자리는 숨긴다. 추가 창에서는 원래 자리(packFld)로 되돌린다. */
  var pf=document.getElementById('packFld'), pi=document.getElementById('f_pack');
  if(!o){ pf.appendChild(pi); pf.style.display=''; box.style.display='none'; return; }
  document.getElementById('s_pkTd').appendChild(pi); pf.style.display='none';
  box.style.display='block';
  Array.prototype.forEach.call(document.querySelectorAll('#stkBox .s_gx'), function(x){ x.parentNode.removeChild(x); });
  ['s_tot','s_vb','s_ve','s_cur'].forEach(function(id){ var el=document.getElementById(id); el.textContent='…'; el.className='r'; el.title=''; });
  document.getElementById('s_df').innerHTML='<span class="dim">-</span>';
  ['s_bx','s_ea'].forEach(function(id){ var el=document.getElementById(id); el.value=''; el.disabled=true; });
  pcStkHisLoad(o);                                     // 이 상품의 조정 이력 — 재고와 나란히 읽는다
  fetch(CTX+'/prod/whStockList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'prodCd='+encodeURIComponent(o.prodCd)+'&findData='+encodeURIComponent(o.prodCd) })
    .then(function(r){ return r.json(); })
    .then(function(j){
      if(_stkSeq!==String(o.prodSeq)) return;          // 그 사이 다른 상품을 열었다 — 옛 응답은 버린다
      var whs=((j&&j.wh)||[]).filter(function(w){ return w.useYn!=='N'; }), wq={}, nm={}, tot=0, def=whs.filter(function(w){ return w.defaultYn==='Y'; })[0]||null;
      ((j&&j.data)||[]).forEach(function(x){ if(String(x.prodCd)!==String(o.prodCd)) return; var q=Number(x.curQty)||0; wq[x.whCd]=(wq[x.whCd]||0)+q; tot+=q; });
      ((j&&j.wh)||[]).forEach(function(w){ nm[w.whCd]=w.whNm; });
      /* 묶음 = 본사(본사 창고 모두 — 없으면 기본창고) → 사업장 이름 차례 · 꺼진 창고에 재고가 남아 있으면 「기타」로 (고칠 수 있게) */
      var hq=whs.filter(function(w){ return w.hqYn==='Y'; }).map(function(w){ return w.whCd; }); if(!hq.length && def) hq=[def.whCd];
      var grps=[{ k:'HQ', nm:'본사', whs:hq }], seen={}; hq.forEach(function(w){ seen[w]=1; });
      whs.forEach(function(w){ if(seen[w.whCd]) return; var sn=w.siteNm||w.whNm, g=grps.filter(function(x){ return x.k===sn; })[0]; if(!g){ g={ k:sn, nm:sn, whs:[] }; grps.push(g); } g.whs.push(w.whCd); seen[w.whCd]=1; });
      var etc=Object.keys(wq).filter(function(k){ return !seen[k] && wq[k]; }); if(etc.length) grps.push({ k:'기타', nm:'기타', whs:etc });
      Object.keys(wq).forEach(function(k){ if(!nm[k]) nm[k]=k; });
      _stk={ wq:wq, nm:nm, grps:grps, ed:{}, tot:tot };
      var tt=document.getElementById('s_tot'); tt.textContent=tot; tt.className='r'+(tot<0?' neg':''); tt.style.cursor='help';
      tt.title=Object.keys(nm).filter(function(k){ return wq[k]!=null || whs.some(function(w){ return w.whCd===k; }); }).map(function(k){ return nm[k]+' : '+(wq[k]||0); }).join('\n')||'창고 없음';
      document.getElementById('s_cur').style.cursor='help';
      /* 다른 사업장 칸 — 수정EA 뒤, 증감 앞 */
      var thR=document.getElementById('s_dfTh'), tdR=document.getElementById('s_df');
      grps.forEach(function(g){ if(g.k==='HQ') return;
        var th=document.createElement('th'); th.className='s_gx'; th.style.cssText='background:#e3edd6 !important;color:#3d5a1f !important;font-weight:800'; th.textContent=g.nm+'재고';
        th.title=g.nm+' 창고('+g.whs.map(function(w){ return nm[w]; }).join(' · ')+') 합 — 칸을 눌러 창고별로 고칩니다'; thR.parentNode.insertBefore(th, thR);
        var td=document.createElement('td'); td.className='r s_gx'; td.setAttribute('data-k', g.k); td.style.cssText='cursor:pointer;background:#f4f7f0;font-weight:700;color:#3d5a1f';
        td.onclick=function(){ pcStkPop(g.k); }; tdR.parentNode.insertBefore(td, tdR); });
      ['s_bx','s_ea'].forEach(function(id){ document.getElementById(id).disabled=false; });
      pcStkSplit();
    })
    .catch(function(){
      if(_stkSeq!==String(o.prodSeq)) return;
      ['s_tot','s_vb','s_ve','s_cur'].forEach(function(id){ document.getElementById(id).textContent='?'; });
      toast('현재고를 불러오지 못했습니다 — 재고 칸은 이번 저장에서 빠집니다.','warn');
    });
}
function pcStkPack(){ var v=Number(gv('f_pack')||0); return v<1?1:v; }
function pcStkSpl(q){ var pk=pcStkPack(), g=q<0?-1:1, bb=g*Math.floor(Math.abs(q)/pk); return [bb, q-bb*pk]; }
function pcStkSplit(){
  if(!_stk) return;
  var pack=pcStkPack(), cur=pcStkBef('HQ'), now=pcStkSum('HQ'), cs=pcStkSpl(cur), ns=pcStkSpl(now);
  document.getElementById('s_vb').textContent=cs[0];
  document.getElementById('s_ve').textContent=cs[1];
  var c=document.getElementById('s_cur'); c.textContent=cur; c.className='r'+(cur<0?' neg':''); c.title=pcStkTip('HQ');
  var bx=document.getElementById('s_bx'), se=document.getElementById('s_ea'), hc=(now!==cur);
  bx.value=ns[0]; se.value=ns[1];
  [bx,se].forEach(function(e){ e.style.background=hc?'#fff3c4':'#fff'; e.style.color='#1f2d3a'; e.style.fontWeight=hc?'800':'600'; });
  /* 입수 1 이면 EA 칸은 잠긴 모양(누르면 안내) — 재고 일괄조정과 같은 규칙 */
  var lk=(pack<=1); se.style.color=lk?'#9aa8b2':''; if(lk) se.style.background='#eef1f4'; se.style.cursor=lk?'not-allowed':'pointer';
  se.title=lk?'입수수량이 1이라 EA 칸은 잠겨 있습니다 — 수정BOX 칸을 누르세요':'누르면 본사 창고별(BOX · EA)로 실사 수량을 넣는 창이 뜹니다';
  Array.prototype.forEach.call(document.querySelectorAll('#stkBox td.s_gx'), function(td){ var k=td.getAttribute('data-k'), a=pcStkSum(k), b=pcStkBef(k);
    var ch=(a!==b);   /* 상자 모양 (2026-12-19 「어비리, 장서리 박스 표시」) — 수정 칸처럼 눌러서 고치는 칸으로 보이게 */
    td.innerHTML='<span style="display:inline-block;min-width:66px;height:28px;line-height:26px;padding:0 8px;box-sizing:border-box;text-align:right;border:1px solid '+(ch?'#d4a017':'#9fbf7a')+';border-radius:6px;background:'+(ch?'#fff3c4':'#fff')+';font-weight:'+(ch?'800':'700')+'">'+(a<0?'<span class="neg">'+a+'</span>':a)+'</span>';
    td.title=pcStkTip(k)+'\n— 칸을 눌러 창고별로 고칩니다'; td.style.background='#f4f7f0'; td.style.textAlign='center'; });
  pcStkChg();
}
function pcStkDiff(){ if(!_stk) return 0; var d=0; Object.keys(_stk.ed).forEach(function(w){ d+=_stk.ed[w].aft-_stk.ed[w].bef; }); return d; }
function pcStkN(){ return _stk ? Object.keys(_stk.ed).length : 0; }
function pcStkChg(){
  var td=document.getElementById('s_df');
  if(!_stk || !pcStkN()){ td.innerHTML='<span class="dim">-</span>'; td.title=''; return; }
  var d=pcStkDiff();
  td.innerHTML=(d===0?'<b>0</b>':'<span class="diff '+(d>0?'up':'dn')+'">'+(d>0?'+':'')+d+'</span>')+' <span style="font-size:11px;color:#8a6d1f">창고별</span>';
  td.title=Object.keys(_stk.ed).map(function(w){ var e=_stk.ed[w]; return _stk.nm[w]+' : '+e.bef+' → '+e.aft; }).join('\n');
}
/* 창고별 BOX · EA 창 — 재고 일괄조정 whAdjOpen 과 같은 모양 (k = 'HQ' 본사 · 사업장 이름) */
function pcStkPop(k, el){
  if(el && el.id==='s_ea' && pcStkPack()<=1){ el.blur(); toast('입수수량이 1이라 EA 칸은 잠겨 있습니다 — 수정BOX 칸에서 수량을 조정하세요.','warn');
    var b0=document.getElementById('s_bx'); b0.style.outline='2px solid #e67e22'; setTimeout(function(){ b0.style.outline=''; }, 1600); return; }
  if(el) el.blur();
  if(!_stk){ toast('창고별 재고를 불러오는 중입니다 — 잠시 뒤 다시 눌러 주세요.','warn'); return; }
  var g=pcStkG(k); if(!g) return;
  if(!g.whs.length){ toast('이 묶음에 쓰는 창고가 없습니다.','warn'); return; }
  var pk=pcStkPack(), spl=pcStkSpl;
  var IST='height:32px;text-align:right;font-size:14px;border:1px solid #9fbfe2;border-radius:6px;padding:0 8px';
  var row=function(w){ var b=_stk.wq[w]||0, a=_stk.ed[w]?_stk.ed[w].aft:b, bs=spl(b), as=spl(a);
    return '<tr class="war" data-k="'+esc(w)+'" data-b="'+b+'"><td style="text-align:left;padding:6px 10px;font-weight:700">'+esc(_stk.nm[w])+'</td>'
      +'<td style="text-align:right;padding:6px 10px">'+b.toLocaleString()+(pk>1?'<div style="font-size:11.5px;color:#7a8a99">BOX '+bs[0]+' · EA '+bs[1]+'</div>':'')+'</td>'
      +'<td style="padding:4px 6px"><input type="number" class="wab" value="'+as[0]+'" style="width:80px;'+IST+'"></td>'
      +'<td style="padding:4px 6px"><input type="number" class="wae" value="'+as[1]+'"'+(pk>1?'':' readonly tabindex="-1" title="입수수량이 1이라 EA 칸은 잠겨 있습니다 — BOX 칸에 넣으세요"')+' style="width:70px;'+IST+(pk>1?'':';background:#eef1f4;color:#9aa8b2')+'"></td>'
      +'<td class="waq" style="text-align:right;padding:6px 10px;font-weight:700"></td>'
      +'<td class="wd" style="text-align:right;padding:6px 10px;min-width:60px"></td></tr>'; };
  var rowQ=function(tr){ return Math.round(Number(tr.querySelector('.wab').value)||0)*pk+Math.round(Number(tr.querySelector('.wae').value)||0); };
  var h='<div style="text-align:left">'
    +'<div style="font-weight:800;margin-bottom:4px">'+esc(gv('f_cd')||'')+' '+esc(gv('f_nm')||'')+'</div>'
    +'<div style="font-size:12.5px;color:#5b6b7a;margin-bottom:8px">창고마다 실사 BOX · EA 를 넣으세요'+(pk>1?' · 입수 '+pk+' (실사 = BOX × '+pk+' + EA)':' · 입수 1 (BOX 하나 = 1개)')+' — 저장하면 창고마다 따로 조정됩니다.</div>'
    +'<table id="waTbl" style="border-collapse:collapse;width:100%;font-size:14px"><thead><tr style="background:#eef4f2"><th style="padding:6px 10px;text-align:left">창고</th><th style="padding:6px 10px;text-align:right">지금 재고</th><th style="padding:6px 8px">실사 BOX</th><th style="padding:6px 8px">실사 EA</th><th style="padding:6px 10px;text-align:right">실사 합계</th><th style="padding:6px 10px;text-align:right">증감</th></tr></thead><tbody>'
    +g.whs.map(row).join('')+'</tbody><tfoot><tr style="border-top:2px solid #9fbfe2;font-weight:800"><td style="padding:6px 10px;text-align:left">'+esc(g.nm)+'재고</td><td id="waB" style="padding:6px 10px;text-align:right"></td><td></td><td></td><td id="waA" style="padding:6px 10px;text-align:right"></td><td id="waD" style="padding:6px 10px;text-align:right"></td></tr></tfoot></table></div>';
  _confirmBox({ msg:h, icon:'🏬', okText:'이 수량으로', okColor:'blue', onOk:function(){
    Array.prototype.forEach.call(document.querySelectorAll('#waTbl tr.war'), function(tr){ var w=tr.getAttribute('data-k'), b=Number(tr.getAttribute('data-b'))||0, a=rowQ(tr);
      if(a!==b) _stk.ed[w]={ bef:b, aft:a }; else delete _stk.ed[w]; });
    pcStkSplit();
  } });
  var cb=document.querySelector('.cfm-box'); if(cb){ cb.style.width='min(680px,96vw)'; cb.style.maxWidth='min(680px,96vw)';
    var bd0=cb.parentNode; if(bd0 && window.MutationObserver){ var mo=new MutationObserver(function(){ if(bd0.style.display==='none'){ cb.style.width=''; cb.style.maxWidth=''; mo.disconnect(); } }); mo.observe(bd0, { attributes:true, attributeFilter:['style'] }); } }
  var calc=function(){ var B=0, A=0;
    Array.prototype.forEach.call(document.querySelectorAll('#waTbl tr.war'), function(tr){ var b=Number(tr.getAttribute('data-b'))||0, a=rowQ(tr), dd=a-b; B+=b; A+=a;
      tr.querySelector('.waq').textContent=a.toLocaleString(); var t=tr.querySelector('.wd'); t.innerHTML=dd?'<b style="color:'+(dd>0?'#1b7a3a':'#c0392b')+'">'+(dd>0?'+':'')+dd.toLocaleString()+'</b>':'<span style="color:#aab4bd">-</span>'; });
    var D=A-B; document.getElementById('waB').textContent=B.toLocaleString(); document.getElementById('waA').textContent=A.toLocaleString();
    document.getElementById('waD').innerHTML=D?'<span style="color:'+(D>0?'#1b7a3a':'#c0392b')+'">'+(D>0?'+':'')+D.toLocaleString()+'</span>':'-'; };
  var norm=function(tr){ if(pk<=1) return; var sp=spl(rowQ(tr)); tr.querySelector('.wab').value=sp[0]; tr.querySelector('.wae').value=sp[1]; };
  Array.prototype.forEach.call(document.querySelectorAll('#waTbl input.wab, #waTbl input.wae'), function(e){ e.addEventListener('input', calc); e.addEventListener('focus', function(){ e.select(); });
    if(pk>1) e.addEventListener('change', function(){ var tr=e.closest('tr'), ev=Math.round(Number(tr.querySelector('.wae').value)||0);
      if(ev>=pk || ev<0){ norm(tr); calc(); toast('EA 가 입수수량('+pk+') 이상이라 BOX 로 올렸습니다.'); } }); });
  if(pk>1) Array.prototype.forEach.call(document.querySelectorAll('#waTbl input.wae'), function(e){ e.setAttribute('max', pk-1); e.title='EA 는 0 ~ '+(pk-1)+' (입수수량 '+pk+' — 넘으면 BOX 로 올립니다)'; });
  calc(); var f0=document.querySelector('#waTbl input.wab'); if(f0) setTimeout(function(){ f0.focus(); }, 30);
}
/* 입수수량을 고치면 BOX/EA 를 그 자리에서 다시 나눈다 — 안 하면 옛 BOX 숫자가 새 입수수량으로
   곱해져 건드리지도 않은 재고가 바뀐 것처럼 잡힌다(stockAdj packChg 와 같은 이유).
   ★리스너는 요소에 붙어 있으므로 칸을 재고 표로 옮겨 달아도(appendChild) 그대로 산다. */
(function(){ var p=document.getElementById('f_pack'); if(p) p.addEventListener('input', function(){ if(_stk) pcStkSplit(); }); })();
function _todayYmd(){ var d=new Date(); return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }

/* ── 이 상품의 조정 이력 — stockAdj 하단 [조정 이력]의 축소판 ─────────────────
   조회는 같은 엔드포인트(stockAdjHisList.do)에 prodSeq 만 얹는다(SQL 이 이미 받는다 — 서버 무변경).
   되돌리기도 stockAdj 와 같은 묶음(BATCH_NO) 단위 — 한 저장에 여러 상품이 섞였으면 전부 함께 내려간다. */
/* 조정 이력 전·후 밑 BOX · EA (2026-12-19 「조정이력도 변경」) — 입수 1 이면 안 쓴다 */
function pcHisBe(h,w){ var pk=Number(h.packQty)||0; if(pk<=1) return ''; var b=h[w+'Box'], e=h[w+'Ea']; if(b==null&&e==null){ var q=Number(h[w+'Qty'])||0, g=q<0?-1:1; b=g*Math.floor(Math.abs(q)/pk); e=q-b*pk; } return '<div style="font-size:11px;color:#7a8a99;font-weight:400;white-space:nowrap">BOX '+(b||0)+' · EA '+(e||0)+'</div>'; }
function pcStkHisLoad(o){
  var tb=document.getElementById('s_hisBody');
  tb.innerHTML='<tr><td colspan="10" class="c dim" style="padding:10px">불러오는 중…</td></tr>';
  fetch(CTX+'/prod/stockAdjHisList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
      credentials:'same-origin', body:'prodSeq='+encodeURIComponent(o.prodSeq) })
    .then(function(r){ return r.json(); })
    .then(function(j){
      if(_stkSeq!==String(o.prodSeq)) return;          // 그 사이 다른 상품을 열었다
      var rows=(j&&j.data)||[];
      if(!rows.length){ tb.innerHTML='<tr><td colspan="10" class="c dim" style="padding:10px">조정 이력이 없습니다.</td></tr>'; return; }
      tb.innerHTML=rows.map(function(h){
        var d=Number(h.diffQty)||0, bd=String(h.baseDt||'');
        if(bd.length===8) bd=bd.slice(0,4)+'-'+bd.slice(4,6)+'-'+bd.slice(6,8);
        return '<tr>'
          + '<td class="c">'+esc(bd)+'</td>'
          + '<td class="c" style="white-space:nowrap">'+(h.whNm?esc(h.whNm):'<span class="dim">-</span>')+'</td>'
          + '<td class="r">'+(h.befQty==null?'':h.befQty)+pcHisBe(h,'bef')+'</td>'
          + '<td class="r">'+(h.aftQty==null?'':h.aftQty)+pcHisBe(h,'aft')+'</td>'
          + '<td class="r"><span class="diff '+(d>0?'up':'dn')+'">'+(d>0?'+':'')+d+'</span></td>'
          + '<td class="r">'+(h.packQty==null?'':h.packQty)+'</td>'
          + '<td>'+esc(h.remark)+'</td>'
          + '<td class="c">'+esc(h.regUser)+'</td>'
          + '<td class="c">'+esc(h.regDttm)+'</td>'
          + '<td class="c"><button type="button" class="undo" onclick="pcStkUndo(\''+esc(h.batchNo)+'\')">되돌리기</button></td>'
          + '</tr>';
      }).join('');
    })
    .catch(function(){
      if(_stkSeq!==String(o.prodSeq)) return;
      tb.innerHTML='<tr><td colspan="10" class="c dim" style="padding:10px">이력을 불러오지 못했습니다.</td></tr>';
    });
}
function pcStkUndo(batchNo){
  var seq=gv('f_seq'), o=seq?_byseq[seq]:null;
  confirmBox('<b>'+esc(batchNo)+'</b> 묶음을 되돌립니다.<br>'
           + '이 저장으로 만들어진 <b>조정행이 모두 내려갑니다</b> — 같은 저장에 다른 상품이 섞였으면 그것도 함께 되돌아갑니다.',
    function(){
      fetch(CTX+'/prod/stockAdjCancel.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
          credentials:'same-origin', body:'batchNo='+encodeURIComponent(batchNo) })
        .then(function(r){ return r.json(); })
        .then(function(d){
          if(!d||d.result!=='OK'){ alertBox('되돌리지 못했습니다.<br>'+esc((d&&d.message)||''),'⚠️'); return; }
          toast(d.cnt+'건 되돌렸습니다.','ok');
          if(o) pcStkOpen(o);                          // 현재고·이력을 새 값으로 다시 읽는다 (사유 칸은 비워진다)
        })
        .catch(function(){ alertBox('되돌리지 못했습니다.','⚠️'); });
    }, '되돌리기', '⚠️');
}

/* ★본사 적정재고 (2026-12-19 「적정재고는 전체재고, 본사재고 적정재고 입력하게」) — TBL_PROD_MST.SAFE_STOCK_HQ
     읽기 /prod/safeHqMap.do(한 번 받아 둠) · 쓰기 /prod/safeHqSave.do(창고별 재고현황과 같은 길). 칸이 없는 DB(ok≠Y)면 칸을 숨긴다. */
var _hqSafeMap=null, _hqSafeOrg='';
function pcHqSafeFill(cd){
  var el=document.getElementById('f_safehq'); if(!el) return; _hqSafeOrg=''; el.value='';
  var put=function(){ if(!_hqSafeMap){ document.getElementById('f_safehqFld').style.display='none'; return; }
    document.getElementById('f_safehqFld').style.display='';
    var v=(cd && _hqSafeMap[String(cd)]!=null && Number(_hqSafeMap[String(cd)])>0) ? String(_hqSafeMap[String(cd)]) : '';
    el.value=v; _hqSafeOrg=v; };
  if(_hqSafeMap){ put(); return; }
  fetch(CTX+'/prod/safeHqMap.do', { method:'POST', credentials:'same-origin' }).then(function(r){ return r.json(); })
    .then(function(j){ _hqSafeMap=(j && j.ok==='Y') ? (j.data||{}) : null; put(); }).catch(function(){ _hqSafeMap=null; put(); });
}
function pcHqSafeSave(cd){
  var el=document.getElementById('f_safehq'); if(!el || !_hqSafeMap) return;
  var v=String(el.value||'').trim(); if(v===_hqSafeOrg) return;
  var q=v==='' ? 0 : Math.round(Number(v)); if(isNaN(q) || q<0){ toast('본사 적정재고는 0 이상 숫자로 넣으세요 — 저장 안 됨','warn'); return; }
  fetch(CTX+'/prod/safeHqSave.do', { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin', body:JSON.stringify({ rows:[{ prodCd:cd, safeHq:q }] }) })
    .then(function(r){ return r.text().then(function(t){ return {ok:r.ok, t:t}; }); })
    .then(function(r){ if(!r.ok){ toast('본사 적정재고 저장 실패 : '+(r.t||'').slice(0,100),'err'); return; }
      if(q>0) _hqSafeMap[String(cd)]=q; else delete _hqSafeMap[String(cd)]; })
    .catch(function(){ toast('본사 적정재고 저장 실패 (통신오류)','err'); });
}
function pcSave(){
  var seq=gv('f_seq'), cd=gv('f_cd'), nm=gv('f_nm');
  if(!cd){ toast('상품코드를 입력하세요.','warn'); return; }
  if(!nm){ toast('상품명을 입력하세요.','warn'); return; }
  var dto={ prodCd:cd, prodNm:nm, spec:gv('f_spec')||null, makerNm:gv('f_maker')||null, typeNm:gv('f_type')||null,
    taxGb:gv('f_tax')||null, packQty:gnum('f_pack'), sortOrd:gnum('f_sort'),
    inPrice:gnum('f_in'), salePrice:gnum('f_sale'), wholePrice:gnum('f_whole'),
    safeStock:gnum('f_safe'), saleBaseQty:gnum('f_base'),
    unitBarcode:gv('f_ubc')||null, boxBarcode:gv('f_bbc')||null,
    /* ★거래처 (2026-08-17) — 코드와 그때 그 이름을 함께 보낸다(목록에서 조인 없이 보여 주려고) */
    vendorCd:gv('f_ven')||null, vendorNm:(gv('f_ven')?(mcVenNm(gv('f_ven'))||null):null) };
  /* 상품코드 중복 막기 (2026-09-07) — 같은 코드가 두 줄이 되면 재고가 갈린다(실측 15개 코드,
     1000783958 은 한쪽에 입고·다른 쪽에 출고가 붙어 −140 까지 갔다). 복사등록에서 코드를 안 고치고
     저장하는 일이 잦아 여기서 먼저 걸러 준다. 저장 직전 서버(prodInsert.do)에서 한 번 더 막는다. */
  if(!seq){
    var dupx = LIST.filter(function(o){ return String(o.prodCd||'').trim()===cd; });
    if(dupx.length){
      toast('이미 있는 상품코드입니다 : '+cd+' — 코드를 바꾸세요.','warn');
      var fc=document.getElementById('f_cd'); if(fc){ fc.focus(); if(fc.select) fc.select(); }
      return;
    }
  }
  var url, okmsg;
  if(seq){ dto.prodSeq=Number(seq); url='/prod/prodUpdate.do'; okmsg='💾 수정 완료'; }
  else   { url='/prod/prodInsert.do'; okmsg='＋ 등록 완료'; }

  /* ★재고 증감 — 수정 창에서 재고 칸을 고쳤으면 상품 저장 **뒤에** 조정을 보낸다.
       (stockAdj 와 같은 순서 : 입수수량이 먼저 저장돼야 조정 이력에 새 입수수량이 박힌다)
     ★재고는 잘못 건드리면 티가 안 나므로, 0 이 아니면 저장 전에 한 번 묻는다. */
  var stkDiff=(seq&&_stk)?pcStkDiff():0, stkN=(seq&&_stk)?pcStkN():0;   /* 창고별 — 합이 0 이어도(창고끼리 맞바꿈) 바뀐 창고가 있으면 조정 */

  var go=function(){
  fetch(CTX+url, { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin', body:JSON.stringify(dto) })
    .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, status:res.status, t:t}; }); })
    .then(function(r){ if(!r.ok){ toast('실패 (HTTP '+r.status+'): '+(r.t||'').slice(0,120),'err'); return; }
      /* 주코드 입고단가를 고치면 매칭 코드 중 상품으로 등록된 것도 같이 바뀐다 (2026-09-21) — 응답 "건수|같이 고친 상품 수" */
      var sm=/\|(\d+)/.exec(r.t||''); if(sm) okmsg+=' · 매칭 상품 '+sm[1]+'개 입고단가도 같이 변경';
      /* ★새 코드로 이미 올라와 있던 출고를 서버가 붙였다 (2026-11-22) — 응답 "건수|R날짜수". 재고가 그만큼 빠진 채로 시작하므로 알림창으로 알린다
           (토스트는 금방 사라진다 — 곧바로 재고를 맞추는 사람이 「전」이 왜 마이너스인지 알아야 한다) */
      pcHqSafeSave(cd);   /* 본사 적정재고 — 바뀐 때만 따로 저장 (2026-12-19) */
      if(!seq && window.ppFlush) ppFlush(cd);   /* 추가 창에서 골라 둔 상품 사진 (2026-12-22) */
      var rm=/\|R(\d+)/.exec(r.t||'');
      if(rm && Number(rm[1])>0){ pcClose(); pcLoad();
        alertBox('＋ 등록 완료<br><span style="font-size:13px;color:#3d4d5c;line-height:1.7">이 코드(<b>'+esc(cd)+'</b>)로 이미 올라와 있던 <b>지난 출고 '+rm[1]+'일치</b>를 이 상품에 붙였습니다.<br>재고가 그만큼 빠진 채로 시작합니다 — 품목별재고현황에서 확인한 뒤 재고를 맞추세요.</span>', '✅'); return; }
      if(!stkN){ pcClose(); toast(okmsg,'ok'); pcLoad(); return; }
      /* 재고 조정 — 바뀐 창고마다 재고 일괄조정의 저장 엔드포인트를 따로 (2026-12-19 창고별). 창고마다 차이만큼 조정행(A)+이력 · 직원이면 창고마다 승인 요청 */
      var wks=Object.keys(_stk.ed), pk=pcStkPack(), res=[];
      var one=function(i){ if(i>=wks.length) return Promise.resolve();
        var w=wks[i], e=_stk.ed[w], bs=pcStkSpl(e.bef), as=pcStkSpl(e.aft);
        return fetch(CTX+'/prod/stockAdjSave.do', { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin',
            body: JSON.stringify({ baseDt:_todayYmd(), remark:gv('s_rmk')||'상품코드등록에서 조정', src:'prodcd', whCd:w,
              rows:[{ prodSeq:Number(seq), prodCd:cd, prodNm:gv('f_nm'), packQty:pk, befQty:e.bef, befBox:bs[0], befEa:bs[1], aftBox:as[0], aftEa:as[1] }] }) })
          .then(function(r2){ return r2.json(); })
          .then(function(d){ res.push({ w:w, d:d }); return one(i+1); }, function(er){ res.push({ w:w, d:{ result:'FAIL', message:(er&&er.message)||'통신오류' } }); return one(i+1); }); };
      one(0).then(function(){
        var req=res.filter(function(x){ return x.d && x.d.result==='REQ'; }), bad=res.filter(function(x){ return !x.d || (x.d.result!=='OK' && x.d.result!=='REQ'); });
        if(bad.length) alertBox('상품은 저장됐지만 <b>재고 조정 '+bad.length+'건은 실패</b>했습니다.<br>'+bad.map(function(x){ return esc(_stk.nm[x.w]||x.w)+' : '+esc((x.d&&x.d.message)||''); }).join('<br>'),'⚠️');
        else if(req.length) alertBox('상품은 저장했습니다.<br><b>재고 조정 '+req.length+'건(창고별)은 승인 요청</b>으로 올렸습니다.<br><span style="font-size:13px;color:#5b6b7a">총괄관리자·부관리자가 [재고 일괄조정] 화면에서 승인하면 반영됩니다(재고는 아직 그대로).</span>','⏳');
        else toast('💾 수정 + 재고 조정 '+res.length+'건(창고별) 완료','ok');
        pcClose(); pcLoad();
      });
    })
    .catch(function(e){ toast('통신오류: '+e.message,'err'); });
  };

  if(stkN){
    var lst=Object.keys(_stk.ed).map(function(w){ var e=_stk.ed[w], dd=e.aft-e.bef; return '<div>'+esc(_stk.nm[w])+' : <b>'+e.bef+' → '+e.aft+'</b> ('+(dd>0?'+':'')+dd+')</div>'; }).join('');
    confirmBox('재고를 창고마다 조정합니다 (증감 합 <b>'+(stkDiff>0?'+':'')+stkDiff+'</b>).<div style="margin:6px 0;text-align:left;display:inline-block">'+lst+'</div><br>'
             + '창고마다 조정 이력이 남고, 재고 일괄조정의 [조정 이력]에서 되돌릴 수 있습니다.', go, '저장', '💾');
    return;
  }
  go();
}
function pcDel(seq){
  var o=_byseq[seq]; if(!o) return;
  confirmBox('['+esc(o.prodCd)+'] '+esc(o.prodNm||'')+'<br>삭제하시겠습니까? (이력 보존)', function(){
    fetch(CTX+'/prod/prodDelete.do', { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin', body:JSON.stringify({prodSeq:Number(seq)}) })
      .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, status:res.status, t:t}; }); })
      .then(function(r){ if(!r.ok){ toast((r.t||'').trim() || ('삭제 실패 (HTTP '+r.status+')'), 'err'); return; }
        toast('🗑️ 삭제 완료','ok'); pcLoad(); })
      .catch(function(e){ toast('통신오류: '+e.message,'err'); });
  });
}

function pcExcel(){
  var list=_view; if(!list.length){ toast('출력할 데이터가 없습니다.','warn'); return; }
  /* ★코드 관계를 **양쪽 다** 싣는다 (2026-08-17 요청) — 화면에서 보이는 것이 엑셀에도 있어야 한다.
       · 구분 / 주코드      : 이 줄이 **다른 주코드의 서브**면 '서브' 와 그 주코드·상품명
       · 서브코드(참고 품목코드) : 이 줄에 **붙여 둔 서브코드**들(여러 개면 줄바꿈으로)
     ⇒ 한 파일에서 「이건 누구의 서브인가」와 「내 서브는 누구인가」가 같이 읽힌다. */
  function subsOf(seq){
    return MC.filter(function(x){ return String(x.prodSeq)===String(seq); })
             .map(function(x){ return x.extItemCd + (x.extItemNm?(' '+x.extItemNm):''); });
  }
  var head=['코드','구분','주코드','주상품명','서브코드(참고 품목코드)',
            '상품명','규격','제조사','유형','과세','입수수량','입고단가','판매단가','도매단가','적정재고','판매기본수량','낱개바코드','박스바코드','조회순서'];
  var rows=list.map(function(o){
    var sb=_subOf[String(o.prodCd)], mp=sb?(_byseq[sb.prodSeq]||{}):{};
    var mine=subsOf(o.prodSeq);
    return [o.prodCd, sb?'서브':'', sb?sb.prodCd:'', sb?(mp.prodNm||''):'', mine.join('\n'),
            o.prodNm,o.spec,o.makerNm,o.typeNm,o.taxGb,o.packQty,o.inPrice,o.salePrice,o.wholePrice,o.safeStock,o.saleBaseQty,o.unitBarcode,o.boxBarcode,o.sortOrd];
  });
  /* ★기존 출력 서식으로 (2026-12-24 사용자 「엑셀출력 기존 스타일로」) — 품목별재고현황(stkExcel)·마감장과 같은 모양 :
       1줄 제목(굵게 15 · 가운데) · 2줄 조건 줄(왼쪽 = 건 조건 · 건수 · 출력일) · 3줄 머리글(하늘색 D9EDF7 · 굵게) · 자료(맑은 고딕 10 · 검은 가는 테두리 · 숫자는 오른쪽 #,##0).
     칸 구성·순서는 종전 그대로다. 서식은 서식본(xlsx-js-style)일 때만 먹고, 못 불러오면 같은 배치로 무색 저장. CSV 는 제목·조건 줄 없이 표만(flat). */
  function selTxt(id){ var e=document.getElementById(id); return (e && e.value && e.options[e.selectedIndex]) ? e.options[e.selectedIndex].text : ''; }
  var cd=[], qv=(document.getElementById('q').value||'').trim();
  if(qv) cd.push('검색 「'+qv+'」');
  if(_tax) cd.push(_tax);
  [selTxt('fMc'), selTxt('fStop'), selTxt('fCt')].forEach(function(t){ if(t) cd.push(t); });
  if((document.getElementById('fPh')||{}).checked) cd.push('사진 등록된 것만');
  if(_pcOnly) cd.push('고른 코드만');
  var dt=new Date(), ymd=dt.getFullYear()+'-'+('0'+(dt.getMonth()+1)).slice(-2)+'-'+('0'+dt.getDate()).slice(-2);
  var flat=[head].concat(rows);
  var aoa=[['상품코드 목록'], ['조건 : '+(cd.length?cd.join(' · '):'전체')+'    건수 : '+list.length.toLocaleString()+'건 (전체 '+LIST.length.toLocaleString()+'건)    출력일 : '+ymd], head].concat(rows);
  var fnm='상품코드_'+ymd.replace(/-/g,'')+'.xlsx';
  var P=window.parent;
  function byLib(LIB, styled){
    var ws=LIB.utils.aoa_to_sheet(aoa), NC=head.length, r, c, ref, st;
    /* 코드 / 구분 / 주코드 / 주상품명 / 서브코드 … 앞 5칸이 새로 늘었다(2026-08-17) */
    ws['!cols']=[{wch:14},{wch:6},{wch:14},{wch:36},{wch:40},
                 {wch:44},{wch:16},{wch:14},{wch:16},{wch:6},{wch:8},{wch:11},{wch:11},{wch:11},{wch:9},{wch:9},{wch:16},{wch:16},{wch:9}];
    ws['!merges']=[ { s:{r:0,c:0}, e:{r:0,c:NC-1} }, { s:{r:1,c:0}, e:{r:1,c:NC-1} } ];
    var NUM={10:1,11:1,12:1,13:1,14:1,15:1,18:1}, CEN={0:1,1:1,2:1,9:1,16:1,17:1};   /* 숫자 칸 = 입수·단가 셋·적정재고·기본수량·조회순서 / 가운데 = 코드·구분·주코드·과세·바코드 */
    for(r=3;r<aoa.length;r++) for(c in NUM){ ref=LIB.utils.encode_cell({r:r,c:Number(c)}); if(ws[ref] && ws[ref].t==='n') ws[ref].z=(Math.round(ws[ref].v)===ws[ref].v ? '#,##0' : '#,##0.##'); }
    if(styled){
      var bd={ style:'thin', color:{ rgb:'000000' } }, box={ top:bd, bottom:bd, left:bd, right:bd };
      for(r=0;r<aoa.length;r++) for(c=0;c<NC;c++){
        ref=LIB.utils.encode_cell({r:r,c:c}); if(!ws[ref]) ws[ref]={ t:'s', v:'' };
        st={ font:{ name:'맑은 고딕', sz:10 }, alignment:{ vertical:'center' } };
        if(r===0){ st.font={ name:'맑은 고딕', sz:15, bold:true }; st.alignment.horizontal='center'; }
        else if(r===1){ st.alignment.horizontal='left'; st.border={ bottom:bd }; }
        else if(r===2){ st.font.bold=true; st.alignment.horizontal='center'; st.alignment.wrapText=true; st.fill={ fgColor:{ rgb:'D9EDF7' } }; st.border=box; }
        else {
          st.border=box; st.alignment.horizontal = NUM[c] ? 'right' : (CEN[c] ? 'center' : 'left');
          if(c===4) st.alignment.wrapText=true;                                   /* 서브코드 = 여러 개면 줄바꿈으로 들어 있다 */
          if(c===1 && ws[ref].v==='서브') st.font.color={ rgb:'B06A00' };          /* 품목별재고현황 엑셀과 같은 색 */
        }
        ws[ref].s=st; }
      ws['!rows']=[{ hpt:26 }, { hpt:18 }, { hpt:20 }];
    }
    var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb,ws,'상품코드'); LIB.writeFile(wb,fnm);
    toast('📥 엑셀 저장 완료 · '+list.length+'건'+(styled?'':' — 서식 없이'),'ok');
  }
  try{ if(P && P.ssLoadStyleXlsx){ P.ssLoadStyleXlsx(function(XS){ var LIB=XS||P.XLSX; if(LIB){ byLib(LIB, !!XS); } else { csv(); } }); return; } }catch(e){}
  if(P && P.XLSX){ byLib(P.XLSX, false); return; }
  csv();
  function csv(){ var c=flat.map(function(r){ return r.map(function(x){ x=(x==null?'':(''+x)); return '"'+x.replace(/"/g,'""')+'"'; }).join(','); }).join('\r\n');
    var b=new Blob(['﻿'+c],{type:'text/csv;charset=utf-8'}), a=document.createElement('a');
    a.href=URL.createObjectURL(b); a.download=fnm.replace(/\.xlsx$/,'.csv'); document.body.appendChild(a); a.click(); a.remove();
    toast('📥 CSV 저장 완료','ok'); }
}
/* ==================== 거래처 매칭코드 (하단 패널) ====================
   거래처가 구두·문서로 알려 주는 코드·품명을 '고른 상품'에 붙인다.
   ★서버 표는 TBL_EXT_ITEM_MST. 업로드 해석이 이 표를 읽는다(XREF → 이 표 → 코드직결).
     붙여 둔 게 없으면 종전과 같다 — 미매핑으로 남고 품목코드(매핑)에서 연결. */
var MC=[], VEN=[], _mcCnt={}, _mcCur=null, _mcAll=false, _subOf={};   // _subOf = 서브코드 → 그 주코드 통보줄   // _mcAll = 전체 보기 모드

function mcVendors(){
  fetch(CTX+'/vendor/selectVendorMst.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'' })
    .then(function(r){ return r.json(); })
    .then(function(j){ VEN=(j&&j.data)||[];
      document.getElementById('a_ven').innerHTML='<option value="">(해당없음)</option>'
        + VEN.map(function(v){ return '<option value="'+esc(v.vendorCd)+'">'+esc(v.vendorNm)+'</option>'; }).join('');
    }).catch(function(){});
}
function mcVenNm(cd){ for(var i=0;i<VEN.length;i++){ if(VEN[i].vendorCd===cd) return VEN[i].vendorNm; } return ''; }
function mcFmtDt(s){ s=(''+(s||'')); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; }
function mcToday(){ var d=new Date(); return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }

/* 전 건을 한 번에 읽는다 — 상품 목록의 [매칭] 개수에 필요하고 양이 작다 */
function mcLoad(keepList){
  return fetch(CTX+'/prod/extItemList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'' })
    .then(function(r){ return r.json(); })
    .then(function(j){
      var oc=_mcCnt||{}, os=_subOf||{};   /* 다시 읽기 전 지도 — 바뀐 줄만 찾으려고 (2026-11-05 속도) */
      MC=(j&&j.data)||[]; mcIndex();
      if(!keepList){
        // 매칭 필터가 걸려 있으면 목록 자체가 바뀌므로 다시 거른다. 그 외에는 바뀐 줄만 바꿔 끼운다(2,252줄 통째로 다시 그리지 않는다 — 2026-11-05)
        if((document.getElementById('fMc')||{}).value) pcFilter(); else pcPatchRows(oc, os);
      } else if(document.querySelector('#tb tr[data-seq]')) pcPatchRows(oc, os);   /* ★표가 먼저 그려졌으면 바뀐 줄(매칭 개수·서브 표시)만 채운다 (2026-11-20 속도) — 종전엔 계약 이력을 받고 표를 통째로 한 번 더 그리면서 채워졌는데, 이제 한 번만 그리므로 매칭코드가 늦게 오면 빈칸으로 남는다 */
      mcRender();
    })
    .catch(function(e){ toast('매칭코드 조회 오류: '+e.message,'err'); });
}
function mcPickProd(seq){
  _mcCur=_byseq[seq]||null;
  var el=document.getElementById('mcPick');
  if(!_mcCur){ el.textContent='위 목록에서 상품을 고르세요.'; mcRender(); mcCtRender(); return; }
  el.innerHTML='<b>'+esc(_mcCur.prodCd)+'</b> '+esc(_mcCur.prodNm||'')
    + (_mcCur.spec?(' · '+esc(_mcCur.spec)):'');
  document.getElementById('a_msg').textContent='이 상품에 거래처 코드를 붙입니다.';
  mcStopSync();                            // ★중지된 상품이면 여기서 바로 잠긴다(2026-08-19)
  mcCdInfo();                              // 친 코드가 남아 있으면 표시도 다시 맞춘다
  if(!gv('a_noti')) document.getElementById('a_noti').value=mcToday();
  if(document.getElementById('mc').classList.contains('min')) mcToggle();   // 접혀 있으면 펼친다
  mcCtRender();                            // 계약정보 탭도 이 상품으로 (2026-10-27)
  mcRender();
}
/* 목록 그리기 — 모드 둘
     ① 이 상품만(기본) : 위에서 고른 상품에 붙여 둔 코드
     ② 전체 보기       : 등록된 매칭코드 전부 + 어느 상품인지(상품코드·상품명). 줄을 누르면 그 상품으로 간다.
   ★머리글이 모드마다 달라 thead(#mth)도 여기서 그린다 — 정적 thead 를 두면 칸 수가 어긋난다. */
var _byCdP={};   /* 상품코드 → 상품 줄 (매칭코드 표의 입고가·판매가용, mcRender 때마다 새로) */
function mcRender(){
  _byCdP={}; LIST.forEach(function(p){ if(p.prodCd) _byCdP[String(p.prodCd)]=p; });
  var th=document.getElementById('mth'), tb=document.getElementById('mtb');
  /* 품목명 칸을 줄이고, 남는 폭은 맨 끝 빈 칸(sp)이 먹는다 (2026-08-02 요청).
     ★품목명에 폭만 주면 소용없다 — table{width:100%} 이라 남는 폭이 제일 긴 칸(품목명)으로 다시 몰린다. */
  /* ★[2026-08-17 재요청 「주코드, 상품명 삭제」] **이 상품만 모드에서는 두 칸을 뺀다** —
     이 모드는 고른 상품 하나의 것만 보여 주므로 줄마다 **같은 주코드·상품명이 되풀이**됐고,
     그 값은 이미 **패널 머리줄**(📌 매칭코드 9904013213 은박보냉팩…)에 있다.
     ⇒ 남는 폭은 품목명(400→560)이 먹어 실제로 봐야 할 칸이 넓어진다.
   ⚠**전체 보기 모드(HEAD_ALL)는 그대로 둔다** — 여러 상품이 섞여 나오므로
     「이 줄이 어느 상품 것인지」를 지우면 읽을 수 없다. */
  /* ★추가 매칭코드 칸 (2026-09-13) — 품목코드 바로 뒤. 이 상품만 모드에서는 칸 안에서 바로 고친다(mcAddSave),
     전체 보기에서는 줄을 누르면 그 상품으로 가므로 글자만 보여 준다. 폭은 품목명에서 떼어 왔다. */
  var ADD_TIP='삼성이 옛 코드로 발주할 때 그 코드 — 기존 매칭에 안 걸리면 이 줄의 주코드로 잡힙니다';
  var HEAD_ONE='<tr>'
    +'<th style="width:150px">거래처</th><th style="width:130px">품목코드</th>'
    +'<th style="width:150px" title="'+ADD_TIP+'. 칸에서 바로 고치고 Enter 로 저장합니다.">추가 매칭코드</th><th style="width:470px">품목명</th>'
    +'<th style="width:175px">규격</th><th class="r" style="width:90px">단가</th><th class="r" style="width:96px" title="매칭 코드가 상품코드로도 등록돼 있으면 그 상품의 입고가(굵게), 아니면 주코드 상품의 입고가(옅게). 주코드와 다르면 주황">입고가</th><th class="r" style="width:96px" title="매칭 코드가 상품코드로도 등록돼 있으면 그 상품의 판매가(굵게), 아니면 주코드 상품의 판매가(옅게)">판매가</th>'
    +'<th style="width:100px">받은날</th><th style="width:150px">비고</th><th style="width:64px">관리</th><th class="sp"></th></tr>';
  var HEAD_ALL='<tr><th style="width:120px">상품코드</th><th style="width:230px">상품명</th>'
    +'<th style="width:150px">거래처</th><th style="width:130px">품목코드</th>'
    +'<th style="width:130px" title="'+ADD_TIP+'">추가 매칭코드</th><th style="width:420px">품목명</th>'
    +'<th style="width:175px">규격</th><th class="r" style="width:90px">단가</th><th class="r" style="width:96px" title="매칭 코드가 상품코드로도 등록돼 있으면 그 상품의 입고가(굵게), 아니면 주코드 상품의 입고가(옅게). 주코드와 다르면 주황">입고가</th><th class="r" style="width:96px" title="매칭 코드가 상품코드로도 등록돼 있으면 그 상품의 판매가(굵게), 아니면 주코드 상품의 판매가(옅게)">판매가</th>'
    +'<th style="width:100px">받은날</th><th style="width:64px">관리</th><th class="sp"></th></tr>';
  function row(o, all){
    // 거래처를 안 고른 줄 = 어느 거래처에도 매이지 않은 코드 → '신규코드'로 표시(값은 빈 값으로 저장)
    //   ★esc() 로 감싸면 태그가 글자로 보인다 — 태그는 밖에 두고 값만 esc 한다
    var vn=o.vendorNm||mcVenNm(o.vendorCd)||o.vendorCd||'';
    var h='<tr'+(all?(' style="cursor:pointer" onclick="mcGoProd('+o.prodSeq+')"'):'')+'>';
    /* ★상품코드·상품명 칸은 **전체 보기에서만** 적는다(2026-08-17 「주코드, 상품명 삭제」) —
       이 상품만 모드에서는 같은 값이 줄마다 되풀이돼 지웠다(값은 패널 머리줄에 있다). */
    if(all){
      var pm=_byseq[o.prodSeq]||{};
      h+='<td class="code">'+esc(o.prodCd||pm.prodCd||'')+'</td>'
        +'<td>'+esc(pm.prodNm||'')+'</td>';
    }
    h+='<td>'+(vn ? esc(vn) : '<span style="color:#9aa7b3">신규코드</span>')+'</td>'
      +'<td class="code">'+esc(o.extItemCd)+'</td>'
      + (all ? ('<td class="code">'+(o.addItemCd ? esc(o.addItemCd) : '<span style="color:#b8c2cc;font-weight:400">—</span>')+'</td>')
             : ('<td class="addcd"><input value="'+esc(o.addItemCd||'')+'" data-seq="'+o.extSeq+'" data-v="'+esc(o.addItemCd||'')+'"'
                +' placeholder="—" autocomplete="off" title="'+ADD_TIP+' · Enter = 저장 · Esc = 되돌림"'
                +' oninput="mcAddInput(this)" onkeydown="mcAddKey(event,this)"></td>'))
      +'<td>'+esc(o.extItemNm)+'</td>'
      +'<td>'+esc(o.extSpec)+'</td><td class="num">'+num(o.extPrice)+'</td>'
      +(function(){   /* 입고가·판매가 — 매칭 코드가 상품으로 등록돼 있으면 그 상품 값, 아니면 주코드 값(옅게) */
        var main=_byseq[o.prodSeq]||{}, sub=_byCdP[String(o.extItemCd||'')]||_byCdP[String(o.addItemCd||'')]||null;
        if(sub && String(sub.prodSeq)===String(main.prodSeq)) sub=null;
        var src=sub||main, own=!!sub, diff=own && Number(sub.inPrice||0)!==Number(main.inPrice||0);
        var st=own?('font-weight:700;'+(diff?'color:#b45309':'')):'color:#9aa7b3';
        var tip=own?('상품코드 '+esc(sub.prodCd)+' 로 등록된 값'+(diff?' — 주코드 입고가 '+num(main.inPrice)+' 와 다릅니다(주코드 입고가를 고쳐 저장하면 같이 맞춰집니다)':'')):'상품으로 등록 안 된 코드 — 주코드 상품의 값';
        return '<td class="num" style="'+st+'" title="'+tip+'">'+num(src.inPrice)+'</td><td class="num" style="'+(own?'font-weight:700':'color:#9aa7b3')+'" title="'+tip+'">'+num(src.salePrice)+'</td>';
      })()
      +'<td>'+esc(mcFmtDt(o.notiDt))+'</td>';
    if(!all) h+='<td>'+esc(o.remark)+'</td>';
    h+='<td><button class="btn btn-danger" style="height:26px;padding:0 9px;font-size:11.5px"'
      +' onclick="event.stopPropagation();mcDel('+o.extSeq+')">삭제</button></td><td class="sp"></td></tr>';
    return h;
  }
  if(_mcAll){
    th.innerHTML=HEAD_ALL;
    var RL=MC.filter(mcReal);            // 추가 코드를 펼친 가상 줄은 뺀다 — 그 값은 원래 줄의 칸에 있다
    tb.innerHTML = RL.length ? RL.map(function(o){ return row(o,true); }).join('')
                             : '<tr><td colspan="13" class="empty">등록된 매칭코드가 없습니다.</td></tr>';
    return;
  }
  th.innerHTML=HEAD_ONE;
  if(!_mcCur){ tb.innerHTML='<tr><td colspan="12" class="empty">위 목록에서 상품 줄을 고르세요.'
    +' <span style="color:#5a6b7a">— 등록된 것을 다 보려면 [📋 전체 보기]</span></td></tr>'; return; }
  var l=MC.filter(function(o){ return mcReal(o) && String(o.prodSeq)===String(_mcCur.prodSeq); });
  if(!l.length){ tb.innerHTML='<tr><td colspan="12" class="empty">이 상품에 붙여 둔 거래처 코드가 없습니다 — 아래에서 등록하세요.'
    +' <span style="color:#c0392b">(없으면 그 코드로 오는 자료는 미매핑이 됩니다)</span></td></tr>'; return; }
  tb.innerHTML=l.map(function(o){ return row(o,false); }).join('');
}
/* 전체 보기 토글 — 켜도 아래 등록 줄은 그대로 '고른 상품'에 붙는다(등록 대상이 바뀌지 않는다) */
/* ── 하단 패널 탭 (2026-10-27) ── 매칭코드 / 계약정보. 「📋 전체 보기」는 매칭코드 탭에서만 뜻이 있어 계약 탭에서는 숨긴다 */
var _mcTab='mc';
function mcTab(t){
  _mcTab=(t==='ct'?'ct':'mc');
  document.getElementById('mcTabMc').classList.toggle('on', _mcTab==='mc');
  document.getElementById('mcTabCt').classList.toggle('on', _mcTab==='ct');
  document.getElementById('mcPaneMc').style.display=(_mcTab==='mc'?'':'none');
  document.getElementById('mcPaneCt').style.display=(_mcTab==='ct'?'':'none');
  document.getElementById('mcAllBtn').style.display=(_mcTab==='mc'?'':'none');
  if(_mcTab==='ct' && _mcAll) mcAllToggle();       /* 전체 보기를 켠 채 넘어오면 「이 상품만」으로 — 계약 탭은 고른 상품 하나를 본다 */
  if(document.getElementById('mc').classList.contains('min')) mcToggle();
  mcCtRender();
}
/* 계약정보 탭 — 고른 상품의 계약 줄(_ctBy, ctLoad 가 채움). 줄 모양은 [📄 계약] 창(chRender)과 같은 함수(ctRowHtml) */
function mcCtRender(){
  var n=document.getElementById('mcCtN'), tb=document.getElementById('mcCtTb'); if(!tb) return;
  var cd=_mcCur ? String(_mcCur.prodCd) : '', l=cd ? (_ctBy[cd]||[]) : [];
  if(n) n.textContent = l.length ? String(l.length) : '';
  var msg=document.getElementById('c_msg'), btn=document.getElementById('c_addBtn');
  if(mcCtIsNew()){ if(btn) btn.disabled=false; if(msg) msg.innerHTML='<b style="color:#1f7a34">신규 코드</b> — 적은 코드·품명으로 상품코드를 새로 만들고 계약을 붙입니다. 판매단가는 계약단가로 시작합니다(입고단가·매입처는 나중에 [✎ 수정]).'; }
  if(!_mcCur){ tb.innerHTML='<tr><td colspan="8" class="empty">위 목록에서 상품 줄을 고르세요'+(mcCtIsNew()?' — 신규 코드는 저장하면 그 코드가 골라집니다.':'.')+'</td></tr>'; if(btn&&!mcCtIsNew()) btn.disabled=true; if(msg&&!mcCtIsNew()) msg.textContent='상품을 고른 뒤 계약단가와 납품 시작일을 넣으세요 — 새 코드면 「신규 코드」를 켜세요.'; var fr0=document.getElementById('c_fr'); if(fr0 && !fr0.value) fr0.value=mcToday(); return; }
  if(btn) btn.disabled=false;
  if(_ctErr){ tb.innerHTML='<tr><td colspan="8" class="empty" style="color:#c0392b">'+esc(_ctErr)+'</td></tr>'; return; }
  var cp=ctPick(cd), cur=cp.cur;
  tb.innerHTML = l.length ? l.map(function(c){ return ctRowHtml(c, cur, cp.nxt); }).join('')
                          : '<tr><td colspan="8" class="empty">이 상품에 등록된 계약이 없습니다 — 아래에서 바로 등록하거나 [📄 계약 엑셀]로 올립니다.</td></tr>';
  if(msg && !mcCtIsNew()) msg.innerHTML='지금 판매단가 <b>'+num(_mcCur.salePrice)+'</b> · 납품 시작일이 오늘 이전이면 <b>판매단가가 바로</b> 계약단가로 바뀌고, 미래면 그날 바뀝니다(「대기」).';
  var fr=document.getElementById('c_fr'); if(fr && !fr.value) fr.value=mcToday();
}
/* 신규 코드 모드 (2026-10-27) */
function mcCtIsNew(){ var c=document.getElementById('c_new'); return !!(c && c.checked); }
function mcCtNewSync(){
  var on=mcCtIsNew();
  Array.prototype.forEach.call(document.querySelectorAll('#mcCtBar .c-newf'), function(e){ e.style.display=on?'':'none'; });
  if(on){ var cd=document.getElementById('c_cd'); setTimeout(function(){ cd.focus(); },0); }
  mcCtCdInfo(); mcCtRender();
}
/* 친 코드가 이미 있으면 그 이름을, 지운 코드면 그 사실을 바로 알린다(등록 매칭코드 칸 mcCdInfo 와 같은 생각) */
function mcCtCdInfo(){
  var el=document.getElementById('c_cdInfo'); if(!el) return;
  var cd=String((document.getElementById('c_cd')||{}).value||'').trim(); if(!cd){ el.innerHTML=''; return; }
  var hit=null; LIST.forEach(function(o){ if(String(o.prodCd)===cd) hit=o; });
  el.innerHTML = hit ? '<span style="color:#b06a00">이미 있는 코드 — '+esc(hit.prodNm||'')+' (그 상품에 계약을 붙입니다)</span>' : '<span style="color:#1f7a34">새 코드</span>';
}
/* 계약 한 줄 등록 — [📄 계약 엑셀]과 같은 서버 길(/prod/contractSave.do)에 한 줄만 보낸다. 같은 품목·같은 시작일 계약은 대체된다 */
function mcCtAdd(){
  var isNewMode=mcCtIsNew(), o;
  if(isNewMode){
    var ncd=String(document.getElementById('c_cd').value||'').trim(), nnm=String(document.getElementById('c_nm').value||'').trim();
    if(!ncd){ alertBox('품목코드를 넣으세요.','⚠️'); document.getElementById('c_cd').focus(); return; }
    if(ncd.length>20){ alertBox('품목코드는 20자까지입니다.','⚠️'); document.getElementById('c_cd').focus(); return; }
    var hit=null; LIST.forEach(function(x){ if(String(x.prodCd)===ncd) hit=x; });
    if(!hit && !nnm){ alertBox('새 코드는 품명이 있어야 합니다.','⚠️'); document.getElementById('c_nm').focus(); return; }
    o = hit ? hit : { prodCd:ncd, prodNm:nnm, unit:String(document.getElementById('c_unit').value||'').trim(), taxGb:document.getElementById('c_tax').value, salePrice:null, _new:true };
  } else {
    if(!_mcCur){ alertBox('위 목록에서 상품 줄을 먼저 고르세요 — 새 코드면 「신규 코드」를 켜세요.','⚠️'); return; }
    o=_mcCur;
  }
  var price=Number(document.getElementById('c_price').value||0), fr=(document.getElementById('c_fr').value||'').replace(/-/g,''), to=(document.getElementById('c_to').value||'').replace(/-/g,'');
  var memo=(document.getElementById('c_memo').value||'').trim();
  if(!(price>0)){ alertBox('계약단가를 넣으세요.','⚠️'); document.getElementById('c_price').focus(); return; }
  if(fr.length!==8){ alertBox('납품 시작일을 넣으세요.','⚠️'); document.getElementById('c_fr').focus(); return; }
  if(to && to<fr){ alertBox('납품 종료일이 시작일보다 앞입니다.','⚠️'); document.getElementById('c_to').focus(); return; }
  var cd=String(o.prodCd), t=ctYmd(), now=(fr<=t), same=(_ctBy[cd]||[]).filter(function(c){ return String(c.frDt)===fr; }).length;
  var msg='['+esc(cd)+'] '+esc(o.prodNm||'')+'<br>계약단가 <b>'+num(price)+'</b> · 납품 '+pcFmtDt8(fr)+' '+CT_TL+' '+(to?pcFmtDt8(to):'(기한 없음)')
    +(o._new ? '<br><b style="color:#1f7a34">새 상품코드를 만듭니다</b> — 과세 '+esc(o.taxGb)+(o.unit?' · 단위 '+esc(o.unit):'')+' · 판매단가 = 계약단가 · 입수 1<br><span style="font-size:12px;color:#5b6b7a">입고단가 · 매입처 · 규격은 비어 있습니다 — 저장 뒤 [✎ 수정]으로 채우세요.</span>' : '')
    +'<br><br><span style="font-size:12.5px;color:#3d4d5c;line-height:1.7">'
    +(o._new ? '' : now ? '· 시작일이 오늘 이전 — <b>판매단가가 바로 '+num(o.salePrice)+' → '+num(price)+'</b> 로 바뀝니다<br>'
          : '· 시작일이 미래 — 지금 판매단가 '+num(o.salePrice)+' 는 그대로, <b>'+pcFmtDt8(fr)+'</b> 이 되면 '+num(price)+' 로 바뀝니다<br>')
    +'· 판매단가 이력에도 「계약 납품 …」 줄이 남습니다(출고·매출 단가가 날짜별로 이것을 따릅니다)'
    +(same ? '<br>· <b style="color:#b06a00">같은 시작일 계약이 이미 있어 그것을 대체합니다</b>' : '')+'</span>';
  confirmBox(msg, function(){
    var b=document.getElementById('c_addBtn'); b.disabled=true;
    fetch(CTX+'/prod/contractSave.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json; charset=UTF-8'},
      body:JSON.stringify({ fileNm:(memo||'직접 입력'), rows:[{ prodCd:cd, prodNm:(o.prodNm||''), unit:(o.unit||''), taxGb:(o.taxGb||''), price:price, frDt:fr, toDt:to }] }) })
      .then(function(r){ return r.text().then(function(tx){ if(!r.ok) throw new Error(tx); return tx; }); })
      .then(function(tx){ b.disabled=false; var sum={}; try{ sum=JSON.parse(tx); }catch(e){}
        if(sum.skipCnt){ alertBox('등록하지 못했습니다 — '+esc((sum.skip||[]).join(' / ')),'⚠️'); return; }
        toast(o._new ? ('새 코드 '+cd+' 를 만들고 계약을 등록했습니다.') : (now ? '계약을 등록했습니다 — 판매단가를 '+num(price)+' 로 바꿨습니다.' : '계약을 등록했습니다 — '+pcFmtDt8(fr)+' 부터 적용됩니다.'),'ok');
        document.getElementById('c_price').value=''; document.getElementById('c_to').value=''; document.getElementById('c_memo').value='';
        if(isNewMode){ ['c_cd','c_nm','c_unit'].forEach(function(id){ document.getElementById(id).value=''; }); document.getElementById('c_new').checked=false; mcCtNewSync(); }
        pcLoad(isNewMode ? function(){ mcGoProd(null, cd); } : null);   /* 목록·계약 이력을 다시 읽고, 신규 코드 모드였으면 그 코드를 골라 준다 */
      })
      .catch(function(e){ b.disabled=false; alertBox('등록하지 못했습니다 : '+esc(e.message||''),'⚠️'); });
  }, '계약 등록', '📄');
}
function mcAllToggle(){
  _mcAll=!_mcAll;
  var b=document.getElementById('mcAllBtn');
  b.textContent=_mcAll?'📌 이 상품만':'📋 전체 보기';
  document.getElementById('mcPick').innerHTML=_mcAll
    ? '전체 <b>'+MC.filter(mcReal).length.toLocaleString()+'</b>건 — 줄을 누르면 그 상품으로 갑니다'
    : (_mcCur ? ('<b>'+esc(_mcCur.prodCd)+'</b> '+esc(_mcCur.prodNm||'')) : '위 목록에서 상품을 고르세요.');
  if(_mcAll && document.getElementById('mc').classList.contains('min')) mcToggle();
  mcRender();
}
/* 전체 보기에서 줄을 누르면 그 상품으로 — 위 목록의 선택 상태까지 맞춘다 */
/* ★[2026-08-18] **화면에 보여 준 코드로 찾아간다**(cd 인수 신설) —
     「주코드를 누르면 다른 코드로 간다」는 신고가 있었다. 자료는 정상이었다(통보줄의 prodSeq↔prodCd
     어긋남 **0건** 실측). 그래도 ***보여 준 코드와 도착지가 다를 여지***를 아예 없애는 편이 낫다 :
       · 코드를 받으면 **지금 목록(LIST)에서 그 코드의 줄을 찾아** 그 seq 로 간다
       · 코드가 없거나 목록에 없으면 종전처럼 seq 로 간다(옛 호출도 그대로 동작)
   ⇒ ***눈에 보인 코드 = 도착한 코드*** 가 보장된다. */
/* 서브 배지의 주코드 링크 — **위임 처리**(2026-08-18). 표를 다시 그려도 다시 걸 필요가 없다.
   ★행 클릭(pcSel)으로 번지지 않게 stopPropagation·preventDefault 를 여기서 한 번에 처리한다. */
(function pcSubGoBind(){
  document.addEventListener('click', function(ev){
    var a=ev.target && ev.target.closest ? ev.target.closest('a.subgo') : null;
    if(!a) return;
    ev.preventDefault(); ev.stopPropagation();
    mcGoProd(Number(a.getAttribute('data-seq'))||null, a.getAttribute('data-cd')||'');
  }, true);   // ★캡처 단계 — 행 클릭 핸들러보다 먼저 잡아야 선택이 엉키지 않는다
})();
/* ★[2026-08-18 요청 「클릭하면 화면이 바뀐다 — 고정이어야 한다」 · 세 번째 신고]
     서브 배지의 주코드를 누를 때 화면이 움직이는 곳은 **세 군데**였다. 셋 다 끊는다 :
       ① `scrollIntoView` — ***스크롤되는 조상을 전부*** 굴린다(이 화면은 iframe 안이라 바깥 셸까지).
       ② 목록(.card) 스크롤 — 주코드 줄로 굴리면 ***보던 자리를 잃는다.*** 2,001건이라 한참 멀다.
       ③ 하단 매칭코드 패널 — mcPickProd 가 **접혀 있으면 펼친다**(44px → 46vh). 목록 높이가
          통째로 줄어 「화면이 확 바뀐 것」의 실제 몸통이었다. ***사용자가 접어 둔 것은 접힌 채 둔다.***
   ⇒ 이제 이 클릭이 바꾸는 것은 **선택된 줄과 하단 매칭코드 내용뿐**이다 — 스크롤·패널은 그대로.
   ⚠되돌리려면(다시 그 줄로 굴러가게) _pick 안에서 .card 의 scrollTop 을 옮기면 된다. */
function mcGoProd(seq, cd){
  if(cd){
    for(var i=0;i<LIST.length;i++){
      if(String(LIST[i].prodCd)===String(cd)){ seq=LIST[i].prodSeq; break; }
    }
  }
  if(seq==null) return;
  _mcAll=false; document.getElementById('mcAllBtn').textContent='📋 전체 보기';
  /* ★접어 둔 하단 패널은 접힌 채로 (2026-08-18) — mcPickProd 가 안에서 펼치므로 전후를 비교해 되돌린다.
     ★행을 직접 누를 때(pcSel)는 종전대로 펼친다 — 그건 「이 상품 매칭코드를 보겠다」는 뜻이라 펼치는 게 맞다. */
  var mcEl=document.getElementById('mc'), wasMin=!!(mcEl && mcEl.classList.contains('min'));
  _sel=seq; mcPickProd(seq);
  if(wasMin && mcEl && !mcEl.classList.contains('min')) mcToggle();
  /* ★[2026-08-18] 그 줄이 화면에 없으면 **필터를 풀어 데려온다**(사용자 지적 「선택이 없어짐」) —
       주코드는 검색어·과세탭·매칭·중지 조건에 걸려 목록에서 빠져 있기 쉽다(예: '99' 로 검색해 서브코드
       줄만 보고 있는 상태). 종전에는 「목록 밖에 있습니다」 안내만 띄우고 **선택이 풀린 채로 끝났다.**
     ⇒ 조건을 지우고 다시 그린 뒤 그 줄을 고른다. ***'이동'이라고 했으면 실제로 이동해야 한다.***
     ⚠필터를 건드렸다는 사실은 알려 준다 — 사용자가 걸어 둔 조건이 말없이 사라지면 그게 또 혼란이다. */
  function _pick(){
    pcFlush();   /* 나눠 그리는 중이면 남은 줄부터 (2026-11-20) */
    var sr=document.querySelector('#tb tr[data-seq="'+seq+'"]');
    if(!sr) return false;
    Array.prototype.forEach.call(document.querySelectorAll('#tb tr.sel'),function(r){ r.classList.remove('sel'); });
    sr.classList.add('sel');   // ★굴리지 않는다 — 보던 자리를 그대로 둔다(위 ② 참고)
    return true;
  }
  /* ★화면이 안 움직이니 **골랐다는 사실을 글로 알려 준다** — 안 그러면 누른 티가 안 난다.
       (하단 매칭코드 줄도 그 상품으로 바뀌지만, 접어 둔 상태면 그것마저 안 보인다.) */
  if(_pick()){ toast('주코드 '+(cd||seq)+' 을 선택했습니다 — 하단 매칭코드가 그 상품으로 바뀌었습니다.','ok'); return; }
  /* 조건 해제 — 검색어 · 과세탭 · 매칭 · 중지 */
  var cleared=[];
  var qEl=document.getElementById('q');
  if(qEl && qEl.value.trim()){ cleared.push('검색어'); qEl.value=''; }
  if(_tax){ cleared.push('과세 탭'); pcTab(''); }          // pcTab 이 안에서 pcFilter 까지 부른다
  var fm=document.getElementById('fMc'), fs=document.getElementById('fStop');
  if(fm && fm.value){ cleared.push('매칭 조건'); fm.value=''; }
  if(fs && fs.value){ cleared.push('중지 조건'); fs.value=''; }
  pcFilter();                                              // 조건을 지운 상태로 다시 그린다
  if(_pick()){
    if(cleared.length) toast('주코드로 이동하려고 '+cleared.join('·')+'을 해제했습니다.','warn');
    return;
  }
  toast('주코드 줄을 목록에서 찾지 못했습니다 — 조회를 다시 해 보세요.','warn');
}
/* ==================== 품목코드 칸 — 상품코드 검색 (2026-08-02 요청) ====================
   잘못 만들어진 코드를 제 주코드 밑으로 정리하는 작업용이다.
     ① 칸을 누르면 바로 열리고, 창 안 검색칸으로 상품마스터를 좁혀 본다(코드 앞부분 → 코드 포함 → 상품명 포함)
     ② 줄을 고르면 **품목코드·품목명·규격**이 그 줄 값으로 채워진다 (= 붙일 코드를 받아 적는 것)
     ③ 친 코드가 이미 다른 상품 매칭코드거나 상품마스터에도 있으면 맨 위에 알림 줄(누르는 자리 아님)
   ★붙일 상품은 언제나 **위 목록에서 고른 상품**이다 — 이 창은 대상 상품을 바꾸지 않고, 위 목록도 움직이지 않는다
     (2026-08-02 확정: "상단 선택코드에 매칭코드로 넣어야 함 · 정리는 상단에서").
   ★검색은 이미 받아 둔 LIST(상품 전체)·MC(매칭코드 전체)만 본다 — 서버를 다시 부르지 않는다. */
var _acRows=[], _acIdx=-1, AC_MAX=200, _acLock=false;   // AC_MAX = 한 번에 그릴 줄 수(1,941건 전부 그리면 열 때마다 버벅인다)
function mcAcOpened(){ var d=document.getElementById('a_ac'); return !!(d && d.style.display!=='none'); }
/* 상품을 고른 뒤·등록 직후에 커서를 품목코드 칸으로 돌려놓는데, 그냥 focus() 하면
   onfocus 가 창을 도로 연다. 그 한 번만 막는다(_acLock). */
function mcAcFocusCd(){
  _acLock=true;
  var el=document.getElementById('a_cd'); if(el) el.focus();
  setTimeout(function(){ _acLock=false; }, 0);
}
function mcAcHide(){
  _acRows=[]; _acIdx=-1;
  var d=document.getElementById('a_ac'); if(d){ d.style.display='none'; d.innerHTML=''; }
}
/* 칸을 클릭(또는 포커스)하면 바로 연다 — 글자를 안 쳐도 전 상품이 보인다.
   창 안의 검색칸으로 좁혀 간다. 창을 다시 그릴 때 검색칸을 새로 만들면 타이핑 중 포커스가 튀므로
   껍데기(검색칸)는 한 번만 만들고 목록(.ac-b)만 다시 그린다. */
function mcAcOpen(){
  if(_acLock) return;
  var d=document.getElementById('a_ac'); if(!d) return;
  if(mcAcOpened()) return;                 // 이미 열려 있으면 그대로 둔다(검색어·스크롤 유지)
  d.innerHTML='<div class="ac-s"><span class="lb">주상품 찾기</span>'
    + '<input id="ac_q" autocomplete="off" placeholder="상품코드 · 상품명으로 검색"'
    + ' oninput="mcAcBody()" onkeydown="mcAcKey(event)"></div>'
    + '<div class="ac-b" id="ac_b"></div>';
  d.style.display='';
  var q=document.getElementById('ac_q'); if(q) q.value=gv('a_cd');   // 이미 친 코드가 있으면 그걸로 시작
  mcAcBody();
}
/* ★★[2026-08-19 요청] **거래중지(중지일 있는) 상품에는 매칭코드를 붙이지 못하게 막는다.**
     「앞으로 안 쓰는 코드」에 새 이름표를 달면 그 코드로 오는 자료가 다시 그 상품으로 살아난다.
   ★막는 자리는 두 곳 —
       ① 눈으로 : [＋ 등록] 을 잠그고 **왜** 잠겼는지 옆에 적는다(mcStopSync)
       ② 실제로 : mcAdd 에서 한 번 더 본다 — [＋ 등록] 도 Enter 도 결국 그 함수를 지난다
   ★풀리는 길은 위 목록의 [▶ 거래해제] — 해제하면 목록을 다시 읽으면서 잠금도 같이 풀린다. */
function mcCurLive(){ return _mcCur ? (_byseq[_mcCur.prodSeq]||_mcCur) : null; }
function mcStopped(){ var c=mcCurLive(); return !!(c && c.stopYn==='Y'); }
function mcStopSync(){
  var b=document.getElementById('a_addBtn'), m=document.getElementById('a_msg');
  if(!b) return;
  var st=mcStopped(), c=mcCurLive();
  if(!_mcSaving){ b.disabled=st; b.style.opacity=st?'.5':''; }   /* 저장 중이면 _mcBusy 가 임자다 */
  b.title=st?'거래중지된 상품이라 매칭코드를 등록할 수 없습니다':'';
  if(!m) return;
  if(st){
    m.innerHTML='<span style="color:#c0392b;font-weight:700">⛔ 거래중지된 상품 — 매칭코드를 등록할 수 없습니다'
      + (c && c.stopFrDt ? (' ('+esc(pcFmtDt8(c.stopFrDt))+' 부터)') : '') + '</span>';
  }else if(c){ m.textContent='이 상품에 거래처 코드를 붙입니다.'; }
}
/* ★[2026-08-19 요청] 품목코드 칸에 친 코드가 **상품코드(상품마스터)에 있는 코드인지**를
     칸이름 줄에서 바로 알려 준다.
       · 있으면 : ✔ 그 코드의 상품명(= 주코드 명칭)
       · 없으면 : ⚠ 코드 없음
   ★등록을 막지 않는다 — 거래처가 부르는 코드는 우리 상품코드와 다른 것이 정상이다
     (달라서 매칭코드를 붙인다). 잘못 만들어진 코드를 제 주코드 밑으로 정리할 때
     「이 코드가 우리 마스터에도 있나」를 보려는 것이다.
   ★서버를 부르지 않는다 — 이미 받아 둔 LIST(상품 전체)만 본다. */
function mcCdInfo(){
  var el=document.getElementById('a_cdInfo'); if(!el) return;
  var cd=gv('a_cd');
  if(!cd || !LIST.length){ el.textContent=''; el.removeAttribute('title'); el.style.color=''; return; }   /* ★목록을 아직 못 읽었으면 아무 말도 하지 않는다 — 있는 코드를 '없음'으로 적으면 안 된다 */
  var k=cd.toLowerCase(), p=null, i;
  for(i=0;i<LIST.length;i++){ if(String(LIST[i].prodCd||'').toLowerCase()===k){ p=LIST[i]; break; } }
  if(p && p.stopYn==='Y'){
    /* ★친 코드가 **거래중지된 상품**의 코드면 빨강으로(2026-08-19 「중지된 코드는 빨간색」) —
       초록 ✔ 로 띄우면 멀슐한 코드로 읽혀 중지 사실을 모르고 붙이게 된다. 등록 자체는 안 막는다 —
       막히는 것은 「중지된 상품에 붙이기」지, 중지된 코드를 다른 산 상품의 매칭코드로 다는 것은 정상이다. */
    el.textContent='⛔ '+(p.prodNm||'(이름 없음)')+' (중지'+(p.stopFrDt?(' '+pcFmtDt8(p.stopFrDt)):'')+')';
    el.title='거래중지된 상품의 코드입니다 — '+p.prodCd+' '+(p.prodNm||'');
    el.style.color='#c0392b';
  }else if(p){
    el.textContent='✔ '+(p.prodNm||'(이름 없음)');
    el.title='상품코드(상품마스터)에 있는 코드입니다 — '+p.prodCd+' '+(p.prodNm||'')
           + (p.spec?(' · '+p.spec):'');
    el.style.color='#1f7a4d';
  }else{
    /* ★없는 코드여도 **등록은 된다** (2026-08-19 확정) — 거래처가 부르는 코드는
       우리 상품코드와 다른 것이 정상이다(달라서 매칭코드를 붙인다).
       대신 **어느 주코드에 붙는지**를 같이 적어 잘못 붙이는 것을 그 자리에서 막는다. */
    var t=mcCurLive();
    el.textContent='⚠ 없는 코드'
      + (t ? (' → '+(t.prodCd||'')+' '+(t.prodNm||'')+' 에 등록') : '');
    el.title='상품코드(상품마스터)에는 없는 코드입니다 — 그대로 등록됩니다.'
           + (t ? ('\n붙을 주코드 : '+(t.prodCd||'')+' '+(t.prodNm||'')) : '');
    el.style.color='#c0392b';
  }
}
/* 품목코드 칸에 글자를 치면 — 경고(정확히 같은 코드)와 후보를 그 글자로 다시 맞춘다 */
function mcAcTyped(){
  mcCdInfo();                              // ★코드가 바뀌었으니 표시도 같이 (2026-08-19)
  if(!mcAcOpened()){ mcAcOpen(); return; }
  var q=document.getElementById('ac_q'); if(q) q.value=gv('a_cd');
  mcAcBody();
}
function mcAcBody(){
  var b=document.getElementById('ac_b'); if(!b) return;
  var code=gv('a_cd').toLowerCase();                                   // 등록하려는 거래처 코드(경고 판정용)
  var qe=document.getElementById('ac_q'), ql=((qe&&qe.value)||'').trim().toLowerCase();   // 창 안 검색어
  var i, h='', rows=[];
  /* (1) 경고 — 품목코드 칸의 값이 '정확히 같을' 때만. 부분일치까지 경고하면 타이핑 내내 뜬다.
         ★알림 줄일 뿐 누르는 자리가 아니다 — 여기 적힌 상품은 '주코드'라서, 눌러서 채우면
           붙일 코드가 주코드로 바뀌어 버린다(반대로 등록됨). */
  if(code){
    for(i=0;i<MC.length;i++){
      if(String(MC[i].extItemCd||'').toLowerCase()!==code) continue;
      var m=MC[i], mp=_byseq[m.prodSeq]||{}, mine=(_mcCur && String(m.prodSeq)===String(_mcCur.prodSeq));
      var kind=(m.addYn==='Y')?'추가 매칭코드':'매칭코드';     // 추가 코드를 펼친 줄이면 그렇게 알린다(2026-09-13)
      h+='<div class="ac-w dup nohit">'
        + (mine ? ('⚠ 이 상품에 이미 등록된 '+kind+'입니다 (중복 등록 안 됨)')
                : ('⚠ 이미 '+kind+'로 등록됨 — 주코드 '+esc(m.prodCd||mp.prodCd||'')+' '+esc(mp.prodNm||'')
                   + ' <span style="color:#9aa7b3">(옮기려면 그 주코드에서 '+(m.addYn==='Y'?'추가 매칭코드를 지운':'삭제한')+' 뒤 여기에 등록)</span>'))
        + '</div>';
    }
    for(i=0;i<LIST.length;i++){
      if(String(LIST[i].prodCd||'').toLowerCase()!==code) continue;
      h+='<div class="ac-w nohit">⚠ 이 코드는 상품마스터에도 있는 코드입니다 — '
        + esc(LIST[i].prodCd)+' '+esc(LIST[i].prodNm||'')+'</div>';
      break;
    }
  }
  /* (2) 목록 — 검색어가 없으면 전 상품(앞 AC_MAX건). 있으면 코드 앞부분 → 코드 포함 → 상품명 포함 순 */
  var cand;
  if(!ql){ cand=LIST.slice(0); }
  else {
    var a=[], b2=[], c=[];
    for(i=0;i<LIST.length;i++){
      var o=LIST[i], cd=String(o.prodCd||'').toLowerCase(), nm=String(o.prodNm||'').toLowerCase();
      if(cd.indexOf(ql)===0) a.push(o); else if(cd.indexOf(ql)>=0) b2.push(o); else if(nm.indexOf(ql)>=0) c.push(o);
    }
    cand=a.concat(b2,c);
  }
  var tot=cand.length, more=Math.max(0, tot-AC_MAX); cand=cand.slice(0, AC_MAX);
  h+='<div class="ac-h">상품 '+tot.toLocaleString()+'건'+(more?(' 중 앞 '+AC_MAX+'건 — 위 칸에서 더 좁혀 주세요'):'')
    + ' · 고르면 <b>품목코드·품목명·규격</b>이 그 줄 값으로 채워집니다'
    + (_mcCur ? (' → <b>'+esc(_mcCur.prodCd)+'</b> 에 붙습니다') : '') + '</div>';
  if(!tot){ h+='<div class="ac-f">찾는 상품이 없습니다.</div>'; }
  h+=cand.map(function(o){
    rows.push(o.prodSeq);
    var sel=(_mcCur && String(o.prodSeq)===String(_mcCur.prodSeq));
    return '<div class="ac-i'+(sel?' self':'')+'" data-i="'+(rows.length-1)+'" onmousedown="mcAcPick('+o.prodSeq+')">'
      +'<span class="c">'+esc(o.prodCd)+'</span><span class="n">'+esc(o.prodNm||'')+'</span>'
      +'<span class="s">'+(sel?'붙일 상품(자기 자신)':(_mcCnt[o.prodSeq]?('매칭 '+_mcCnt[o.prodSeq]):''))+'</span></div>';
  }).join('');
  h+='<div class="ac-f">붙일 상품은 <b>위 목록에서 고른 상품</b> 그대로입니다 — 이 창은 붙일 코드를 찾는 곳입니다. (Esc 닫기)</div>';
  /* ★목록은 언제나 맨 위부터 — 고른 상품 줄로 스크롤해 두면 '검색하면 그 코드로 따라가는' 느낌이 된다
       (2026-08-02 사용자 지적). 여기서 찾는 것은 붙일 코드지, 붙일 상품이 아니다. */
  _acRows=rows; _acIdx=-1;
  b.innerHTML=h; b.scrollTop=0;
}
/* ★[2026-08-19 요청] 품목코드 칸에서 **Tab·Enter** 를 치면 품목명을 채워 준다.
     · 친 코드가 상품마스터에 **있으면** : 그 코드의 상품명·규격 (검색창에서 고른 것과 같은 값)
     · **없으면** : 위에서 선택한 주코드(_mcCur)의 명칭·규격 — 거래처 코드는 보통 이름도
       안 주고 오므로, 붙을 상품의 이름을 바로 잎어 치는 수고를 된다.
   ★사람이 이미 친 품목명은 **덮지 않는다** — 거래처가 준 이름을 적는 것이 이 칸 본래 용도다.
     (등록 직후에는 칸이 비니 연달아 받아 적는 흐름에서는 매번 채워진다.) */
function mcCdFill(){
  var cd=gv('a_cd'); if(!cd || gv('a_nm')) return;
  var k=cd.toLowerCase(), p=null, i;
  for(i=0;i<LIST.length;i++){ if(String(LIST[i].prodCd||'').toLowerCase()===k){ p=LIST[i]; break; } }
  var src = p || mcCurLive();          // 마스터에 있으면 그 코드, 없으면 선택한 주코드
  if(!src) return;
  _set('a_nm', src.prodNm||'');
  if(!gv('a_spec')) _set('a_spec', src.spec||'');
  if(!p) toast('없는 코드라 주코드 명칭을 채웠습니다 — '+esc(src.prodCd||'')+' '+esc(src.prodNm||''),'info');
}
function mcAcKey(e){
  var b=document.getElementById('ac_b'), open=(mcAcOpened() && _acRows.length);
  var inQ=(e.target && e.target.id==='ac_q');
  if(e.keyCode===27){ mcAcHide(); mcAcFocusCd(); return; }   // Esc — 그냥 focus() 하면 창이 도로 열린다
  /* ★Tab (2026-08-19) — 품목명을 채우고 창을 닫는다. preventDefault 는 안 한다 —
       초점은 브라우저가 다음 칸(품목명)으로 그대로 옮긴다. 검색창 안(inQ)에서는 안 한다. */
  if(e.keyCode===9 && !inQ){ mcCdFill(); mcAcHide(); return; }
  if(open && (e.keyCode===38 || e.keyCode===40)){                                      // ↑ ↓
    e.preventDefault();
    _acIdx += (e.keyCode===40?1:-1);
    if(_acIdx<0) _acIdx=_acRows.length-1; if(_acIdx>=_acRows.length) _acIdx=0;
    Array.prototype.forEach.call(b.querySelectorAll('[data-i]'), function(el){
      var on=(Number(el.getAttribute('data-i'))===_acIdx);
      el.classList.toggle('on', on); if(on) el.scrollIntoView({block:'nearest'});
    });
    return;
  }
  if(e.keyCode!==13) return;
  /* Enter
       · 창 안 검색칸 : 고른 줄(또는 결과가 하나면 그것)을 선택 — 여기서 등록이 되면 안 된다
       · 품목코드 칸  : 방향키로 고른 줄이 있을 때만 선택, 그 외에는 종전대로 등록
                        (기존 손버릇 = 코드 치고 Enter → 등록. 가로채면 흐름이 끊긴다) */
  if(inQ){
    e.preventDefault();
    if(_acIdx>=0) mcAcPick(_acRows[_acIdx]);
    else if(_acRows.length===1) mcAcPick(_acRows[0]);
    return;
  }
  if(open && _acIdx>=0){ e.preventDefault(); mcAcPick(_acRows[_acIdx]); return; }
  mcCdFill();                          // ★Enter 로 바로 등록할 때도 품목명이 빈 채 들어가지 않게(2026-08-19)
  mcAcHide(); mcAdd();
}
/* 바깥을 누르면 닫는다 — 창 안(검색칸·줄)을 누를 때는 닫히면 안 되므로 blur 로 닫지 않는다 */
document.addEventListener('mousedown', function(e){
  if(!mcAcOpened()) return;
  var w=document.querySelector('#mc .addbar .acwrap');
  if(w && !w.contains(e.target)) mcAcHide();
});
/* 후보를 고르면 = '붙일 코드'를 받아 적는 것 (2026-08-02 확정)
     ★붙일 상품(_mcCur)은 **위에서 고른 상품 그대로** 둔다 — 매칭코드는 언제나 상단 선택 코드에 붙는다.
       (잘못 만들어진 코드 정리는 위 목록에서 상품을 골라 가며 한다)
     ★위 목록도 건드리지 않는다 — 페이지를 넘기거나 그 줄로 스크롤하면 보고 있던 자리를 잃는다.
     여기서 고른 상품의 코드·상품명·규격이 등록 줄(품목코드·품목명·규격)로 들어온다. */
function mcAcPick(seq){
  mcAcHide();
  var o=(seq==null)?null:_byseq[seq];
  if(!o){ toast('상품마스터에서 찾을 수 없는 줄입니다.','warn'); mcAcFocusCd(); return; }
  if(!_mcCur) toast('위 목록에서 붙일 상품을 먼저 고르세요 — 코드만 채웠습니다.','warn');
  else if(String(o.prodSeq)===String(_mcCur.prodSeq)) toast('붙일 상품과 같은 코드입니다 — 확인하세요.','warn');
  _set('a_cd', o.prodCd||'');
  _set('a_nm', o.prodNm||'');
  _set('a_spec', o.spec||'');
  mcCdInfo();                              // 고른 줄은 상품마스터 것이니 ✔ 로 바뀐다
  mcAcFocusCd();
}

/* ★두 번 눌리는 것을 막는다 (2026-08-01 증상: "이미 저장됐다고 뜨는데 조금 뒤 보면 등록돼 있음")
     저장은 과거 업로드분 소급 반영·재고 재계산까지 하느라 응답이 늦다. 그 사이 [등록]을 다시 누르거나
     Enter 를 또 치면 두 번째 요청이 **이미 저장된 코드**를 만나 409(이미 등록된 품목코드)로 튕겼다.
     첫 요청은 정상 저장되므로 잠시 뒤 목록에 나타난다 — 오류가 아니라 중복 제출이었다. */
var _mcSaving=false;
function _mcBusy(on){
  _mcSaving=on;
  var b=document.getElementById('a_addBtn');
  if(b){ b.disabled=on; b.textContent=on?'저장 중…':'＋ 등록'; b.style.opacity=on?'.6':''; }
}
/* ★"이미 등록되어 있다는데 이 상품엔 아무것도 없다" (2026-08-06 지적 — 원인은 그 코드를 다른 주코드에 넣어 둔 것)
     같은 (거래처 + 품목코드)는 표 전체에 한 건뿐이라 서버가 409 로 막는데,
     하단 표는 **고른 상품 것만** 보여 준다 — 그 코드가 다른 주코드에 붙어 있으면
     화면은 비어 있는 채 "이미 등록"만 떠서 어디 있는지 알 길이 없었다.
     → 종전 메시지 뒤에 **어느 주코드에 붙어 있는지**를 붙여 준다(MC = 전 건이라 서버를 더 부르지 않는다). */
function mcFindDup(cd, ven){
  var k=String(cd||'').trim().toLowerCase(), v=String(ven||'');
  for(var i=0;i<MC.length;i++){
    if(!mcReal(MC[i])) continue;                      // 추가 코드 겹침은 mcAddCheck 가 본다
    if(String(MC[i].extItemCd||'').trim().toLowerCase()!==k) continue;
    if(String(MC[i].vendorCd||'')!==v) continue;      // 거래처가 다르면 별개 코드다
    return MC[i];
  }
  return null;
}
/* 종전 메시지 + 붙어 있는 주코드. 상품에 안 붙은 줄(주코드 없음)도 알려 준다 */
function mcDupMsg(cd, dup){
  var m='이미 등록된 품목코드입니다 — '+esc(cd);
  if(!dup) return m;
  if(String(dup.prodSeq)===String((_mcCur||{}).prodSeq)) return '이 상품에 이미 등록된 품목코드입니다 — '+esc(cd);
  var p=_byseq[dup.prodSeq]||{};
  return m + '<br>' + (dup.prodSeq==null ? '주코드에 붙어 있지 않은 코드입니다 ([📋 전체 보기]에서 확인)'
    : ('주코드 <b>'+esc(dup.prodCd||p.prodCd||'')+'</b> '+esc(dup.prodNm||p.prodNm||'')+' 에 등록돼 있습니다'));
}
/* ═══ 비슷한 품목명 찾기 (2026-08-17 요청) ══════════════════════════════════
   ★코드가 달라도 **같은 물건**을 다른 이름으로 또 등록하는 것이 실제 사고다.
     코드 중복(mcFindDup)은 서버가 막지만, ***이름이 비슷한 것은 아무도 안 막는다.***
   ⇒ 등록 직전에 비슷한 이름을 찾아 **주코드와 함께** 보여 주고 사람이 판단하게 한다(막지는 않는다).
   ★비교는 **정규화 후**에 한다 — 같은 물건인데 띄어쓰기·괄호·쉼표만 다른 경우가 대부분이다.
     예) "아이스컵,14OZ,92Ø(파이)" ↔ "아이스컵 14oz 92파이"  */
function mcNorm(s){
  return String(s||'').toLowerCase()
    .replace(/[\s,.\-_/()\[\]]/g,'')     // 띄어쓰기·구두점은 뜻을 안 바꾼다
    .replace(/파이/g,'ø');               // 같은 것을 두 가지로 쓴다
}
/** 비슷한 이름 후보 — 상품마스터(LIST)와 등록된 매칭코드(MC) 양쪽에서 찾는다. 최대 6건. */
function mcSimilar(nm){
  var q=mcNorm(nm); if(q.length<3) return [];      // 너무 짧으면 아무거나 걸린다
  var out=[], seen={};
  function push(cd, name, why, seq){
    var k=String(cd)+'|'+String(name); if(seen[k]) return; seen[k]=1;
    out.push({cd:cd, nm:name, why:why, seq:seq});
  }
  function hit(a){
    if(!a) return null;
    if(a===q) return '같은 이름';
    if(a.indexOf(q)>=0 || q.indexOf(a)>=0) return '이름이 포함됨';
    /* 앞부분이 길게 같으면 같은 계열 — 품명은 앞에서 갈리는 일이 드물다 */
    var n=Math.min(a.length,q.length,10);
    if(n>=6 && a.slice(0,n)===q.slice(0,n)) return '앞부분이 같음';
    return null;
  }
  for(var i=0;i<LIST.length && out.length<6;i++){
    var w=hit(mcNorm(LIST[i].prodNm));
    if(w) push(LIST[i].prodCd, LIST[i].prodNm, '상품마스터 · '+w, LIST[i].prodSeq);
  }
  for(var j=0;j<MC.length && out.length<6;j++){
    if(!mcReal(MC[j])) continue;                       // 같은 이름이 두 번 나오지 않게
    var w2=hit(mcNorm(MC[j].extItemNm));
    if(w2){ var p=_byseq[MC[j].prodSeq]||{};
            push(MC[j].extItemCd, MC[j].extItemNm, '이미 등록된 코드 · 주코드 '+(MC[j].prodCd||p.prodCd||'?'), MC[j].prodSeq); }
  }
  return out;
}
/* ═══ 신규 상품 등록 — 비슷한 상품명 확인 (2026-08-17 요청) ═════════════════════
   ★***신규 등록 순간이 유일한 방어선***이다. 같은 물건을 다른 이름·다른 코드로 또 만들면
     재고가 두 코드로 갈라지고, 이미 거래가 붙은 뒤에는 합칠 방법이 없다.
   ⚠수정 중(f_seq 있음)이면 **자기 자신은 뺀다** — 제 이름과 같다고 알릴 일이 아니다.
   ⚠막지는 않는다. 규격만 다른 별개 품목이 실제로 많다(14oz / 20oz). 판단은 사람이 한다. */
function pcSimFind(nm){
  var q=mcNorm(nm); if(q.length<3) return [];
  var mySeq=String(gv('f_seq')||''), out=[];
  function hit(a){
    if(!a) return null;
    if(a===q) return '같은 이름';
    if(a.indexOf(q)>=0 || q.indexOf(a)>=0) return '이름이 포함됨';
    var n=Math.min(a.length,q.length,10);
    if(n>=6 && a.slice(0,n)===q.slice(0,n)) return '앞부분이 같음';
    return null;
  }
  for(var i=0;i<LIST.length && out.length<8;i++){
    if(mySeq && String(LIST[i].prodSeq)===mySeq) continue;     // 자기 자신
    var w=hit(mcNorm(LIST[i].prodNm));
    if(w) out.push({cd:LIST[i].prodCd, nm:LIST[i].prodNm, why:w, seq:LIST[i].prodSeq});
  }
  /* 같은 이름 → 포함 → 앞부분 순으로 위에 오게 (급한 것부터 읽힌다) */
  var rank={'같은 이름':0,'이름이 포함됨':1,'앞부분이 같음':2};
  out.sort(function(a,b){ return (rank[a.why]||9)-(rank[b.why]||9); });
  return out;
}
function pcSimTell(nm, sim, quiet){
  if(!sim.length){ if(!quiet) toast('비슷한 상품명이 없습니다 — 새 상품으로 보입니다.','ok'); return; }
  /* ★문구는 **사실만** (2026-08-17 지시) — 「그 코드를 쓰세요」 같은 지시문은 뺐다.
     같은 물건인지 아닌지는 화면이 알 수 없고, 판단은 사용자가 한다. */
  /* ★공통 표준 창으로 (2026-08-17 지시 "직관적으로") — 코드는 초록 굵게, 근거는 작은 회색.
     한눈에 「어느 코드와 비슷한가」가 읽히게 한다. */
  alertBox('<div style="text-align:left"><b style="font-size:15px">유사상품 있습니다</b>'
    + ' <span style="color:#8a97a3;font-size:12.5px">('+sim.length+'건)</span>'
    + '<div style="margin-top:10px">'
    + sim.map(function(s){
        return '<div style="padding:6px 0;border-top:1px solid #eef1f4">'
             + '<b style="color:#137a6c">'+esc(s.cd)+'</b> '+esc(s.nm||'')
             + '<div style="font-size:11.5px;color:#9aa7b3">'+esc(s.why)+'</div></div>';
      }).join('')
    + '</div></div>', '🔍');
}
function pcSimShow(){
  var nm=gv('f_nm');
  if(!nm){ toast('상품명을 먼저 입력하세요.','warn'); document.getElementById('f_nm').focus(); return; }
  pcSimTell(nm, pcSimFind(nm), false);
}
/* 칸을 벗어날 때 자동 확인 — 같은 값으로 두 번 알리지 않는다(드나들 때마다 뜨면 못 쓴다).
   없을 때는 조용히 지나간다 — 새 상품을 넣을 때마다 「없습니다」가 뜨면 걸림돌이다. */
var _pcSimLast='';
function pcSimBlur(){
  var nm=gv('f_nm');
  if(!nm){ _pcSimLast=''; return; }
  if(nm===_pcSimLast) return;
  _pcSimLast=nm;
  pcSimTell(nm, pcSimFind(nm), true);
}

/** 유사 품명 결과를 알린다. 공통 — 버튼과 자동확인이 같은 문구를 쓴다. */
function mcSimTell(nm, sim, quiet){
  if(!sim.length){ if(!quiet) toast('비슷한 품목명이 없습니다 — 새 품목으로 보입니다.','ok'); return; }
  /* 문구는 사실만 · 창은 공통 표준 — 상품명 쪽(pcSimTell)과 같은 모양으로 맞춘다(2026-08-17) */
  alertBox('<div style="text-align:left"><b style="font-size:15px">유사품목 있습니다</b>'
    + ' <span style="color:#8a97a3;font-size:12.5px">('+sim.length+'건)</span>'
    + '<div style="margin-top:10px">'
    + sim.map(function(s){
        return '<div style="padding:6px 0;border-top:1px solid #eef1f4">'
             + '<b style="color:#137a6c">'+esc(s.cd)+'</b> '+esc(s.nm||'')
             + '<div style="font-size:11.5px;color:#9aa7b3">'+esc(s.why)+'</div></div>';
      }).join('')
    + '</div></div>', '🔍');
}
/** [🔍 유사 품명] 단추 — 언제든 눌러 본다. 없으면 없다고도 알려 준다. */
function mcSimShow(){
  var nm=gv('a_nm');
  if(!nm){ toast('품목명을 먼저 입력하세요.','warn'); document.getElementById('a_nm').focus(); return; }
  mcSimTell(nm, mcSimilar(nm), false);
}
/* ★품목명을 치고 칸을 벗어날 때 자동 확인 (2026-08-17 지시 — 저장 때가 아니라 **입력 직후**).
   ⚠같은 값으로 두 번 알리지 않는다 — 칸을 드나들 때마다 창이 뜨면 못 쓴다.
   ⚠없을 때는 조용히 지나간다(quiet) — 새 품목을 넣을 때마다 「없습니다」가 뜨면 걸림돌이다. */
var _mcSimLast='';
function mcSimBlur(){
  var nm=gv('a_nm');
  if(!nm){ _mcSimLast=''; return; }
  if(nm===_mcSimLast) return;
  _mcSimLast=nm;
  mcSimTell(nm, mcSimilar(nm), true);
}
function mcAdd(){
  if(_mcSaving) return;                      // 저장이 끝날 때까지는 받지 않는다
  if(!_mcCur){ toast('먼저 위 목록에서 상품을 고르세요.','warn'); return; }
  /* ★★[2026-08-19 요청] 거래중지된 상품은 여기서 막는다 — [＋ 등록]·Enter 둘 다 이 길을 지난다. */
  if(mcStopped()){
    var sc=mcCurLive()||{};
    mcStopSync();
    alertBox('<div style="text-align:left"><b style="font-size:15px">거래중지된 상품입니다</b>'
      + '<div style="margin-top:8px"><b style="color:#137a6c">'+esc(sc.prodCd||'')+'</b> '+esc(sc.prodNm||'')+'</div>'
      + (sc.stopFrDt ? ('<div style="font-size:12.5px;color:#9aa7b3">'+esc(pcFmtDt8(sc.stopFrDt))+' 부터 중지</div>') : '')
      + '<div style="margin-top:10px;font-size:13px">중지된 코드에는 매칭코드를 등록할 수 없습니다.<br>'
      + '붙여야 한다면 위 목록에서 그 상품을 고른 뒤 <b>[▶ 거래해제]</b> 를 먼저 누르세요.</div></div>', '⛔');
    return;
  }
  var cd=gv('a_cd');
  if(!cd){ toast('거래처가 부르는 품목코드를 입력하세요.','warn'); document.getElementById('a_cd').focus(); return; }
  var ven=gv('a_ven');
  var dto={ extItemCd:cd, extItemNm:gv('a_nm')||null, extSpec:gv('a_spec')||null, extUnit:gv('a_unit')||null,
    extPrice:gv('a_price')?Number(gv('a_price')):null,
    vendorCd:ven||null, vendorNm:ven?mcVenNm(ven):null,
    notiDt:gv('a_noti')||null, statGb:'신규', remark:gv('a_remark')||null,
    prodSeq:_mcCur.prodSeq, prodCd:_mcCur.prodCd };
  /* 보내기 전에 전 건에서 찾아 본다 — 있으면 어느 주코드인지까지 적어 돌려준다(서버 호출 없음) */
  var dup=mcFindDup(cd, ven);
  if(dup){ toast(mcDupMsg(cd, dup),'warn'); return; }
  /* ★추가 매칭코드 (2026-09-13) — 서버와 같은 규칙으로 먼저 본다(서버 호출 없음) */
  var add=gv('a_add');
  dto.addItemCd=add||null;
  var bad=mcAddCheck(cd, add, _mcCur, null);
  if(bad){ alertBox('<div style="text-align:left">'+bad+'</div>','⚠️'); return; }
  /* ⚠유사 품명 확인은 **저장 때 하지 않는다**(2026-08-17 사용자 지시) —
     품목명을 치고 칸을 벗어날 때(mcSimBlur) 이미 확인했다. 저장 순간에 또 묻으면 걸림돌만 된다. */
  mcSend(dto);
}
function mcSend(dto){
  var cd=dto.extItemCd;
  _mcBusy(true);
  fetch(CTX+'/prod/extItemSave.do', { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin', body:JSON.stringify(dto) })
    .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, status:res.status, t:t}; }); })
    .then(function(r){
      _mcBusy(false);
      if(!r.ok){
        /* 409 = 서버가 막은 중복. 화면이 들고 있던 MC 가 낡아 미리 못 잡은 경우다
           (다른 사람이 방금 등록했거나, 목록을 읽은 뒤 바뀐 경우) — 다시 읽어 주코드까지 알려 준다. */
        if(r.status===409){
          /* 추가 매칭코드 겹침은 서버 문구가 곧 안내다 — 그대로 보여 주고 목록을 새로 읽는다(2026-09-13) */
          if((r.t||'').indexOf('추가 매칭코드')>=0){
            alertBox('<div style="text-align:left;white-space:pre-wrap">'+esc(r.t.trim())+'</div>','⚠️'); mcLoad(); return;
          }
          mcRecheckDup(dto); return;
        }
        /* ★403 = 서버가 막은 **거래중지** (2026-08-19). 화면이 미리 막지만, 창을 열어 둔 사이에
           다른 사람이 중지했으면 여기로 온다 — 목록을 다시 읽어 화면 잠금도 같이 맞춘다. */
        if(r.status===403){
          alertBox('<div style="text-align:left;white-space:pre-wrap">'+esc((r.t||'거래중지된 상품입니다.').trim())+'</div>','⛔');
          pcLoad(); return;
        }
        toast((r.t||'').trim()||('등록 실패 (HTTP '+r.status+')'),'err'); return;
      }
      // 연달아 받아 적는 흐름 — 코드·품명·규격·단가만 비우고 거래처·받은날은 남긴다
      _set('a_cd',''); _set('a_nm',''); _set('a_spec',''); _set('a_price',''); _set('a_add',''); mcCdInfo();
      toast('＋ 매칭코드 등록 — '+esc(cd),'ok');
      mcAcHide(); mcAcFocusCd();          // 등록 직후에 후보창이 도로 열리지 않게
      mcLoad();
    })
    .catch(function(e){ _mcBusy(false); toast('통신오류: '+e.message,'err'); });
}
/* 서버가 409 를 줬는데 화면에선 못 찾았을 때 — 목록을 새로 읽고 다시 찾아 안내한다 */
function mcRecheckDup(dto){
  fetch(CTX+'/prod/extItemList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'' })
    .then(function(r){ return r.json(); })
    .then(function(j){
      MC=(j&&j.data)||[]; mcIndex();
      mcRender();
      pcRender();   // ★그리드의 「서브 → 주코드」 표시도 새로 등록한 코드까지 반영한다
      toast(mcDupMsg(dto.extItemCd, mcFindDup(dto.extItemCd, dto.vendorCd||'')),'warn');
    })
    .catch(function(){ toast('이미 등록된 품목코드입니다 — '+esc(dto.extItemCd),'err'); });
}
function mcDel(seq){
  var o=null; for(var i=0;i<MC.length;i++){ if(mcReal(MC[i]) && String(MC[i].extSeq)===String(seq)){ o=MC[i]; break; } }
  if(!o) return;
  confirmBox('['+esc(o.extItemCd)+'] '+esc(o.extItemNm||'')+'<br>이 매칭코드를 지우시겠습니까?'
    +(o.addItemCd ? ('<br><span style="color:#b06a00;font-size:12.5px">추가 매칭코드 <b>'+esc(o.addItemCd)+'</b> 도 함께 풀립니다.</span>') : '')
    +'<br><span style="color:#9aa7b3;font-size:12px">지우면 이 코드로 오는 자료는 다시 미매핑이 되고,'
    +'<br><b>이미 이 상품에 붙어 있던 과거 출고·정산도 되돌아갑니다</b>(재고 다시 계산 — 몇 초 걸릴 수 있음).</span>', function(){
    fetch(CTX+'/prod/extItemDelete.do', { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin', body:JSON.stringify({extSeq:Number(seq)}) })
      .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, t:t}; }); })
      .then(function(r){ if(!r.ok){ toast((r.t||'').trim()||'삭제 실패','err'); return; } toast('🗑️ 삭제 완료','ok'); mcLoad(); })
      .catch(function(e){ toast('통신오류: '+e.message,'err'); });
  });
}
/* ★추가 매칭코드 (2026-09-13) ════════════════════════════════════════════════
   대체 구매한 품목을 매칭코드로 붙였는데 삼성은 새 코드를 몰라 «옛 코드»로 발주한다.
   그 옛 코드를 그 줄의 「추가 매칭코드」에 적으면 그 코드로 들어온 발주·정산(과거분 포함)도 주코드로 잡힌다.
   ★해석 순서 XREF → 매칭코드 → 추가 매칭코드 → 코드 직결 — 기존 매칭이 이기고, 코드 직결보다는 먼저다.
   ★한 코드는 표 전체에서 한 곳에만 — 서버(selectExtCodeConflict)와 같은 규칙을 화면이 먼저 본다(mcAddCheck).
   ★서버는 추가 코드를 «한 줄 더»(addYn='Y') 펼쳐 준다. 이 패널의 목록·건수·삭제는 그 줄을 뺀다(mcReal).
     다른 화면(매입·판매·재고조정·대시보드…)은 그 줄 덕분에 손대지 않아도 추가 코드를 주코드로 안다. */
function mcReal(o){ return o.addYn!=='Y'; }
/* 상품별 건수 · 서브코드 지도 — 목록을 읽을 때마다 다시 만든다 */
function mcIndex(){
  _mcCnt={}; _subOf={};
  MC.forEach(function(o){
    if(o.prodSeq!=null && mcReal(o)) _mcCnt[o.prodSeq]=(_mcCnt[o.prodSeq]||0)+1;
    /* ★서브코드 지도 (2026-08-17 요청) — 상품마스터에 **서브코드로도 등록된** 코드가 있다.
       그 줄에 「이건 어느 주코드의 서브다」를 매입등록 검색과 **같은 모양**으로 적어 준다.
       추가 매칭코드(가상 줄)도 넣는다 — 그 코드도 주코드로 가는 코드다. 자기 자신(서브=주)은 뺀다. */
    if(o.prodCd && o.extItemCd && String(o.extItemCd)!==String(o.prodCd)) _subOf[String(o.extItemCd)]=o;
  });
}
/* 겹침 확인 — 막아야 하면 안내 문구(html), 괜찮으면 null.
   cd = 이 줄의 품목코드(바로 고치기에서는 '' — 품목코드는 안 바뀐다) · add = 추가 매칭코드 · cur = 붙을 상품 · selfSeq = 수정 중인 줄 */
function mcAddCheck(cd, add, cur, selfSeq){
  var k=String(cd||'').trim().toLowerCase(), a=String(add||'').trim().toLowerCase();
  if(a && a===k) return '추가 매칭코드가 품목코드와 같습니다 — <b>'+esc(add)+'</b><br>같은 코드면 적을 필요가 없습니다.';
  if(a && cur && a===String(cur.prodCd||'').toLowerCase()) return '추가 매칭코드가 주코드 자신입니다 — <b>'+esc(add)+'</b>';
  /* ★[2026-09-13 「추가 매칭코드는 이미 등록된 경우라는 메세지 무시하고 등록되게」]
       «이미 매칭코드(품목코드)로 등록된 코드»와 겹치는 것은 막지 않는다 — 해석 순서가 매칭코드 → 추가 매칭코드라
       겹쳐도 매칭코드가 이기고(그 코드에 한해 추가 쪽은 쉬는 셈), 소급 반영(repoint*ProdAdd)도 매칭코드로 잡힌 행은 안 건드린다.
       ★추가 매칭코드끼리 겹치는 것만 막는다 — 어느 주코드로 갈지 못 정하고, DB 유일 인덱스(UX_EXT_ITEM_ADD)도 막는다.
       서버(selectExtCodeConflict)도 같은 규칙. */
  for(var i=0;i<MC.length;i++){
    var o=MC[i]; if(!mcReal(o)) continue;
    if(selfSeq!=null && String(o.extSeq)===String(selfSeq)) continue;
    var oa=String(o.addItemCd||'').trim().toLowerCase();
    var at='주코드 <b>'+esc(o.prodCd||'')+'</b> '+esc((_byseq[o.prodSeq]||{}).prodNm||o.prodNm||'');
    if(a && oa===a) return '추가 매칭코드 <b>'+esc(add)+'</b> 는 이미 다른 줄의 추가 매칭코드입니다 — '+at+' (품목코드 '+esc(o.extItemCd)+')'
      + '<br><span style="color:#5a6b7a;font-size:12.5px">추가 매칭코드끼리는 겹칠 수 없습니다(어느 주코드로 갈지 정할 수 없습니다). 옮기려면 그 줄에서 먼저 지우세요.</span>';
  }
  return null;
}
/* 칸 안에서 바로 고치기 — Enter = 저장 · Esc = 되돌림. 고치고 저장 안 한 칸은 노랗게(dirty) 남는다.
   ⚠칸을 벗어날 때 저장·되돌림을 하지 않는다 — 확인창이 뜨는 순간 칸을 벗어나므로 그 길을 쓰면 엉킨다. */
function mcAddInput(el){ el.classList.toggle('dirty', (el.value||'').trim()!==(el.getAttribute('data-v')||'')); }
function mcAddKey(e, el){
  if(e.key==='Escape'){ e.preventDefault(); el.value=el.getAttribute('data-v')||''; mcAddInput(el); return; }
  if(e.key!=='Enter') return;
  e.preventDefault(); mcAddSave(el);
}
/* 저장은 그 줄을 **통째로** 다시 보낸다 — updateExtItem 이 모든 칸을 덮으므로 한 칸만 보내면 나머지가 지워진다.
   서버가 옛 추가 코드 되돌리기 + 새 코드 소급 반영 + 재고 재계산까지 한다. */
function mcAddSave(el){
  if(_mcSaving) return;
  var seq=el.getAttribute('data-seq'), o=null;
  for(var i=0;i<MC.length;i++){ if(mcReal(MC[i]) && String(MC[i].extSeq)===String(seq)){ o=MC[i]; break; } }
  if(!o) return;
  var v=(el.value||'').trim(), old=el.getAttribute('data-v')||'';
  if(v===old){ mcAddInput(el); return; }
  var bad=(v && v.toLowerCase()===String(o.extItemCd||'').trim().toLowerCase())
          ? ('추가 매칭코드가 품목코드와 같습니다 — <b>'+esc(v)+'</b>')
          : mcAddCheck('', v, _byseq[o.prodSeq]||{prodCd:o.prodCd}, o.extSeq);
  if(bad){ alertBox('<div style="text-align:left">'+bad+'</div>','⚠️'); return; }
  var msg = v
    ? ('추가 매칭코드를 <b>'+esc(v)+'</b> 로 저장합니다'+(old?(' <span style="color:#9aa7b3">(종전 '+esc(old)+')</span>'):'')+'.'
       + '<br><span style="color:#5a6b7a;font-size:12.5px">이 코드로 들어온 발주·정산(과거분 포함)이 주코드 <b>'+esc(o.prodCd||'')+'</b> 로 잡히고'
       + ' 재고를 다시 계산합니다(몇 초 걸릴 수 있음).</span>')
    : ('추가 매칭코드 <b>'+esc(old)+'</b> 를 지웁니다.'
       + '<br><span style="color:#5a6b7a;font-size:12.5px">그 코드로 잡혀 있던 과거 발주·정산은 되돌아가고 재고를 다시 계산합니다(몇 초 걸릴 수 있음).</span>');
  confirmBox(msg, function(){
    var dto={ extSeq:o.extSeq, vendorCd:o.vendorCd||null, vendorNm:o.vendorNm||null, dcCd:o.dcCd||null, dcNm:o.dcNm||null,
      extItemCd:o.extItemCd, extItemNm:o.extItemNm, extSpec:o.extSpec, extUnit:o.extUnit, extPrice:o.extPrice, taxGb:o.taxGb,
      notiDt:o.notiDt, useFrDt:o.useFrDt, statGb:o.statGb, prodSeq:o.prodSeq, prodCd:o.prodCd, remark:o.remark,
      addItemCd:v||null };
    _mcBusy(true);
    fetch(CTX+'/prod/extItemSave.do', { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin', body:JSON.stringify(dto) })
      .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, status:res.status, t:t}; }); })
      .then(function(r){
        _mcBusy(false); mcStopSync();
        if(!r.ok){
          alertBox('<div style="text-align:left;white-space:pre-wrap">'+esc(((r.t||'').trim())||('저장 실패 (HTTP '+r.status+')'))+'</div>',
                   r.status===403?'⛔':'⚠️');
          return;
        }
        toast(v ? ('🔖 추가 매칭코드 저장 — '+esc(v)) : '추가 매칭코드를 지웠습니다','ok');
        mcLoad();
      })
      .catch(function(e){ _mcBusy(false); mcStopSync(); toast('통신오류: '+e.message,'err'); });
  }, v?'저장':'지우기', '🔖');
}
/* 접기/펼치기 — 목록을 넓게 보고 싶을 때. 접으면 그만큼 위 목록이 늘어난다 */
function mcToggle(){
  var el=document.getElementById('mc'), min=el.classList.toggle('min');
  /* 펼칠 때는 막대로 골라 둔 높이가 있으면 그 높이로(2026-09-22), 없으면 CSS 기본 46vh */
  var s=pcMcGet();
  if(!min && s) pcMcSet(s,false);
  else document.documentElement.style.setProperty('--mc-h', min ? '44px' : '46vh');
  document.getElementById('mcToggleBtn').innerHTML = min ? '&#9652;' : '&#9662;';
}

/* ══════════════════════════════════════════════════════════════════════════
   목록 ↔ 매칭코드 창 높이 막대 (2026-09-22 고객 요청 「①을 자유롭게 늘였다 줄였다 · 아래 서브코드 ②도 따라서」)
   ─────────────────────────────────────────────────────────────────────────
   · 두 표는 화면을 나눠 쓴다 — 경계는 CSS 변수 --mc-h 하나(.wrap 높이 = 100% − --mc-h, #mc 높이 = --mc-h).
     그래서 막대 하나가 둘을 함께 움직인다 : 아래로 끌면 목록이 늘고 매칭코드 창이 준다(판매등록 막대와 같은 방향).
   · [▲ 줄이기]·[▼ 늘리기] = 목록 기준 120px · 더블클릭 = 처음(46vh) · 높이는 localStorage(konetPcMcH, px) 에 남는다.
   · 범위 : 매칭코드 창 150px ~ 목록이 120px 남는 데까지. 창 크기가 바뀌면 넘친 만큼만 줄여 보여 준다(저장값은 그대로).
   · 매칭코드 창이 접혀(▴) 있으면 막대를 건드리는 순간 펼친다. */
var PC_MC_KEY='konetPcMcH', PC_MC_MIN=150, PC_MC_STEP=120;
function pcMcGet(){ try{ var v=parseFloat(localStorage.getItem(PC_MC_KEY)); return v>0?v:null; }catch(e){ return null; } }
function pcMcMax(){
  var c=document.querySelector('.card'), g=document.getElementById('pager');
  var top=c?c.getBoundingClientRect().top:200, gh=g?g.offsetHeight+14:30;
  return Math.max(PC_MC_MIN, Math.round(window.innerHeight - top - 120 - gh));
}
function pcMcCur(){ var el=document.getElementById('mc'); return el?el.getBoundingClientRect().height:0; }
function pcMcSet(h, save){
  var el=document.getElementById('mc');
  if(el && el.classList.contains('min')){
    el.classList.remove('min'); var b=document.getElementById('mcToggleBtn'); if(b) b.innerHTML='&#9662;';
  }
  h=Math.max(PC_MC_MIN, Math.min(pcMcMax(), Math.round(h)));
  document.documentElement.style.setProperty('--mc-h', h+'px');
  if(save){ try{ localStorage.setItem(PC_MC_KEY, String(h)); }catch(e){} }
  return h;
}
function pcMcReset(){
  try{ localStorage.removeItem(PC_MC_KEY); }catch(e){}
  var el=document.getElementById('mc');
  if(el && el.classList.contains('min')){ el.classList.remove('min'); var b=document.getElementById('mcToggleBtn'); if(b) b.innerHTML='&#9662;'; }
  document.documentElement.style.setProperty('--mc-h', '46vh');
}
(function pcMcGrip(){
  var g=document.getElementById('pager'); if(!g) return;
  g.addEventListener('mousedown', function(e){
    if(e.button!==0 || (e.target.closest && e.target.closest('b'))) return;
    e.preventDefault();
    var y0=e.clientY, h0=pcMcCur(); g.classList.add('on');
    function mv(ev){ pcMcSet(h0-(ev.clientY-y0), false); }
    function up(){ document.removeEventListener('mousemove',mv); document.removeEventListener('mouseup',up);
                   g.classList.remove('on'); pcMcSet(pcMcCur(), true); }
    document.addEventListener('mousemove',mv); document.addEventListener('mouseup',up);
  });
  g.addEventListener('click', function(e){
    var b=e.target.closest && e.target.closest('b[data-d]'); if(!b) return;
    pcMcSet(pcMcCur() - Number(b.getAttribute('data-d'))*PC_MC_STEP, true);
  });
  g.addEventListener('dblclick', function(e){ if(e.target.closest && e.target.closest('b')) return; pcMcReset(); });
  var s=pcMcGet(); if(s) pcMcSet(s,false);
  window.addEventListener('resize', function(){
    var el=document.getElementById('mc'), v=pcMcGet();
    if(v && el && !el.classList.contains('min')) pcMcSet(v,false);
  });
})();

/* ══════════════════════════════════════════════════════════════════════════
   규격 · 제조사명 입력검색 (2026-08-04 요청) — 상품코드 추가/수정 창 전용
   ─────────────────────────────────────────────────────────────────────────
   왜 : 같은 물건인데 규격을 사람마다 다르게 적으면(`150*200*H35MM` / `150X200X35`)
        한 규격이 여러 개로 갈라져 나중에 묶어 보지 못한다. 그래서 **이미 쓰고 있는 값**을
        먼저 보여 주고 그중에서 고르게 한다. 제조사명은 이미 값이 쌓여 있어 바로 쓸 수 있고,
        규격은 대부분 비어 있어 **여기서부터 채워 나가는 칸**이다.
   ★고르기를 강요하지 않는다 — 목록에 없으면 그냥 치면 그대로 저장된다(새 규격이 그렇게 는다).
   ★원천은 이미 화면에 들어와 있는 LIST(상품마스터 전 건) — 서버를 따로 부르지 않는다.
   ★거래처 매칭코드 줄(mcAc*)과는 별개다 — 그쪽은 손대지 않았다(2026-08-04 "거래처는 제외").
   ══════════════════════════════════════════════════════════════════════════ */
var _uniq={ spec:[], maker:[], ven:[] };   // ven = 거래처(2026-08-17)
function pcUniqBuild(){
  var m={ spec:{}, maker:{} };
  LIST.forEach(function(o){
    var s=(''+(o.spec||'')).trim();    if(s) m.spec[s]  = (m.spec[s]||0)+1;
    var k=(''+(o.makerNm||'')).trim(); if(k) m.maker[k] = (m.maker[k]||0)+1;
  });
  ['spec','maker'].forEach(function(t){
    // 많이 쓰는 값이 위 — 자주 쓰는 것이 손에 가깝게. 건수가 같으면 이름순
    _uniq[t]=Object.keys(m[t]).map(function(v){ return {v:v, n:m[t][v]}; })
      .sort(function(a,b){ return b.n-a.n || (a.v<b.v?-1:(a.v>b.v?1:0)); });
  });
}
var _faEl=null, _faFor=null, _faKind='', _faIdx=-1, _faRows=[];
function pcAcBox(){
  if(_faEl) return _faEl;
  _faEl=document.createElement('div'); _faEl.className='pfac';
  // ★mousedown 을 막아야 한다 — 안 막으면 입력칸 blur 가 먼저 나 목록이 닫히고 클릭이 허공을 친다
  _faEl.addEventListener('mousedown', function(e){ e.preventDefault(); });
  document.body.appendChild(_faEl);
  return _faEl;
}
function pcAcClose(){ if(_faEl) _faEl.classList.remove('on'); _faFor=null; _faIdx=-1; _faRows=[]; }
function pcAcPos(inp){
  var box=pcAcBox(), r=inp.getBoundingClientRect(), below=window.innerHeight-r.bottom;
  box.style.left=r.left+'px';
  // 입력칸보다 좁아지지 않게 + 최소 340px — 값 이름과 건수가 한 줄에 같이 들어가야 한다
  box.style.width=Math.max(r.width, 340)+'px';
  // 아래가 좁으면 위로 편다(창을 아래로 내려 열었을 때)
  if(below<190 && r.top>below){ box.style.top='auto'; box.style.bottom=(window.innerHeight-r.top+4)+'px'; }
  else                        { box.style.bottom='auto'; box.style.top=(r.bottom+4)+'px'; }
}
function pcAcDraw(inp, kind){
  var q=(inp.value||'').trim().toLowerCase(), ws=q?q.split(/\s+/):[];
  // 띄어쓰기로 나눠 AND — 규격은 낱말 순서가 제각각이라 통짜 비교로는 잘 안 걸린다
  _faRows=_uniq[kind].filter(function(o){
    if(!ws.length) return true;
    var lv=o.v.toLowerCase();
    return ws.every(function(w){ return lv.indexOf(w)>=0; });
  }).slice(0,60);
  _faFor=inp; _faKind=kind; _faIdx=-1;
  var lab=(kind==='spec'?'규격':kind==='ven'?'거래처':'제조사명'), box=pcAcBox();
  // ★한 줄에 담기게 짧게 — 길게 쓰면 접혀서 목록 첫 줄을 밀어낸다(2026-08-04 지적)
  var h='<div class="h">'+lab+' '+_uniq[kind].length.toLocaleString()+(kind==='ven'?'곳':'종')
      + (q ? (' · 검색 '+_faRows.length+'건') : '')
      + (kind==='ven' ? ' · 비워두면 등록 안 함' : ' · 없으면 그냥 입력')+'</div><div class="b">';
  if(!_faRows.length) h+='<div class="nohit">맞는 값이 없습니다'
      + (kind==='ven' ? ' — 거래처는 목록에 있는 것만 고를 수 있습니다' : (' — 새 '+lab+'으로 저장됩니다'))+'</div>';
  else _faRows.forEach(function(o,i){
    h+='<div class="i" data-i="'+i+'" onclick="pcAcPick('+i+')">'
      +'<span class="v">'+esc(o.v)+'</span><span class="c">'+(kind==='ven'?'':(o.n+'건'))+'</span></div>';
  });
  box.innerHTML=h+'</div>';
  box.classList.add('on'); pcAcPos(inp);
}
function pcAcMove(d){
  if(!_faRows.length) return;
  _faIdx += d;
  if(_faIdx<0) _faIdx=_faRows.length-1;
  if(_faIdx>=_faRows.length) _faIdx=0;
  var box=pcAcBox();
  Array.prototype.forEach.call(box.querySelectorAll('.i'), function(el){
    var on = (Number(el.getAttribute('data-i'))===_faIdx);
    el.classList.toggle('on', on);
    if(on && el.scrollIntoView) el.scrollIntoView({block:'nearest'});
  });
}
function pcAcPick(i){
  var o=_faRows[i]; if(!o || !_faFor) return;
  var inp=_faFor; inp.value=o.v;
  /* ★거래처는 **코드를 숨은 칸에** 담는다 — 서버에 보내는 값은 이름이 아니라 코드다(2026-08-17) */
  if(_faKind==='ven'){ var h=document.getElementById('f_ven'); if(h) h.value=o.cd||''; }
  pcAcClose(); inp.focus();
}
function pcAcAttach(id, kind){
  var inp=document.getElementById(id); if(!inp) return;
  inp.addEventListener('focus', function(){ pcAcDraw(inp, kind); });
  inp.addEventListener('input', function(){ pcAcDraw(inp, kind); });
  inp.addEventListener('blur',  function(){ setTimeout(pcAcClose, 120); });   // 클릭이 끝날 틈을 준다
  inp.addEventListener('keydown', function(e){
    var open=_faEl && _faEl.classList.contains('on');
    if(e.key==='ArrowDown'){ e.preventDefault(); if(open) pcAcMove(1); else pcAcDraw(inp,kind); }
    else if(e.key==='ArrowUp'){ if(open){ e.preventDefault(); pcAcMove(-1); } }
    // Enter 는 고른 줄이 있을 때만 가로챈다 — 그냥 친 값으로 넘어가려는 것을 막으면 안 된다.
    // ★stopPropagation 필수 — 안 하면 창의 'Enter=다음 칸' 이 이어서 돌아, 고른 값을 볼 새도 없이 넘어간다.
    else if(e.key==='Enter'){ if(open && _faIdx>=0){ e.preventDefault(); e.stopPropagation(); pcAcPick(_faIdx); } }
    // ★Esc 도 마찬가지 — 안 하면 후보창만 닫으려던 Esc 가 창까지 같이 닫는다
    else if(e.key==='Escape'){ if(open){ e.preventDefault(); e.stopPropagation(); pcAcClose(); } }
  });
}
pcAcAttach('f_spec','spec'); pcAcAttach('f_maker','maker');
/* ★거래처도 **같은 입력검색**으로 (2026-08-17) — 목록이 입력칸 바로 아래에 붙는다.
   ⚠거래처는 **목록에 있는 것만** 값이 된다(코드로 바꿔 저장하므로) — 그냥 친 글자는 값이 아니다.
     칸을 지우면 숨은 칸(f_ven)도 비워 「거래처 없음」으로 저장된다. */
pcAcAttach('f_venQ','ven');
(function(){ var e=document.getElementById('f_venQ'); if(!e) return;
  e.addEventListener('input', function(){ if(!e.value.trim()){ var h=document.getElementById('f_ven'); if(h) h.value=''; } });
})();

/* ══════════════════════════════════════════════════════════════════════════
   키보드 편의 (2026-08-04 요청) — 손이 마우스로 안 가게
   ★적용 범위는 「위쪽」뿐이다 : 목록 + 상품코드 추가/수정 창.
     하단 [거래처 매칭코드] 패널은 제외(사용자 지정) — 그쪽은 이미 자체 키 처리(mcAcKey)가 있고,
     아래 두 핸들러 모두 #mc 안에서 눌린 키는 손대지 않고 그대로 흘려보낸다.
   ─────────────────────────────────────────────────────────────────────────
   목록 : 진입 시 검색칸 포커스 · ↑↓ 행 이동(페이지 경계에서 자동으로 앞뒤 장 넘김) · Enter 수정 · Alt+N 추가
   창   : Enter 다음 칸(마지막 칸에서는 저장) · Ctrl+S 저장 · Esc 닫기
   ══════════════════════════════════════════════════════════════════════════ */
function pcOvOpen(){ return document.getElementById('ov').classList.contains('on'); }
function pcInMc(t){ var el=document.getElementById('mc'); return !!(el && t && el.contains(t)); }

/* ── 창 안 이동 순서 = 화면에 보이는 순서(모달이 2단 격자라 DOM 순서와 같다) ──
   ★수정 창은 입수수량(f_pack)이 아래 재고 표 첫 칸으로 옮겨 가므로 순서도 그 자리다 —
     한 배열로 쓰면 Enter 가 유형명 → (아래 표) 입수수량 → (다시 위로) 조회순서 로 널뛴다. */
var PC_FLOW_ADD =['f_cd','f_tax','f_nm','f_spec','f_maker','f_type','f_pack','f_sort',
                  'f_in','f_sale','f_whole','f_safe','f_safehq','f_base','f_ubc','f_bbc'];
var PC_FLOW_EDIT=['f_cd','f_tax','f_nm','f_spec','f_maker','f_type','f_sort',
                  'f_in','f_sale','f_whole','f_safe','f_safehq','f_base','f_ubc','f_bbc',
                  'f_pack','s_bx','s_ea','s_rmk'];         // 재고 표 = 입수수량 → 수정BOX → 수정EA → 사유(마지막 = 저장)
function pcFlow(){ return document.getElementById('stkBox').style.display==='none' ? PC_FLOW_ADD : PC_FLOW_EDIT; }
function pcNext(id){
  var FLOW=pcFlow();
  var i=FLOW.indexOf(id); if(i<0) return null;
  for(var k=i+1;k<FLOW.length;k++){
    var el=document.getElementById(FLOW[k]);
    // 잠긴 칸(수정 시 상품코드)·안 보이는 칸은 건너뛴다 — offsetParent 는 display:none 이면 null
    if(el && !el.readOnly && !el.disabled && el.offsetParent!==null) return el;
  }
  return null;                                             // 마지막 칸 = 저장
}
document.getElementById('ov').addEventListener('keydown', function(e){
  if(e.key!=='Enter') return;
  var t=e.target; if(!t || pcFlow().indexOf(t.id)<0) return;
  // 규격·제조사 후보창에서 줄을 고르는 Enter 는 그쪽이 먼저 먹고 여기까지 오지 않는다(stopPropagation)
  e.preventDefault(); pcAcClose();
  var nx=pcNext(t.id);
  if(nx){ nx.focus(); if(nx.select) nx.select(); }
  else pcSave();                                           // 박스바코드에서 Enter = 저장
});

document.addEventListener('keydown', function(e){
  if(pcInMc(e.target)) return;                             // ★하단 거래처 매칭코드 패널은 제외

  if((e.ctrlKey||e.metaKey) && (e.key==='s'||e.key==='S')){ // 저장 — 창이 떠 있을 때만
    if(pcOvOpen()){ e.preventDefault(); pcSave(); }
    return;
  }
  if(e.altKey && (e.key==='n'||e.key==='N')){ e.preventDefault(); pcOpen(null); return; }   // 새 상품코드
  if(e.key==='Escape' && pcOvOpen()){ e.preventDefault(); pcClose(); return; }
  if(pcOvOpen()) return;                                   // 창이 떠 있으면 아래 목록 조작은 안 한다

  // 목록 조작 — 검색칸(#q)에서는 그대로 먹힌다(검색어 치고 ↓ 로 바로 결과로 내려가라고).
  // 그 밖의 입력칸에 커서가 있으면 손대지 않는다.
  var t=e.target, tag=(t&&t.tagName||'').toUpperCase();
  if((tag==='INPUT'||tag==='SELECT'||tag==='TEXTAREA') && t.id!=='q') return;
  if(e.key==='ArrowDown'){ e.preventDefault(); pcRowMove(1); }
  else if(e.key==='ArrowUp'){ e.preventDefault(); pcRowMove(-1); }
  else if(e.key==='Enter'){
    if(_sel==null){ pcRowMove(1); return; }                // 아직 고른 줄이 없으면 첫 줄부터
    e.preventDefault(); pcOpen(_sel);
  }
});
/* ↑↓ 행 이동 — 이 장의 끝에 닿으면 앞뒤 장으로 넘어가 첫/끝 줄을 잡는다.
   (mcPickProd 는 이미 받아 둔 자료만 보므로 빠르게 눌러도 서버를 부르지 않는다) */
function pcRowMove(d){
  pcFlush();   /* 나눠 그리는 중이면 남은 줄부터 (2026-11-20) */
  var tb=document.getElementById('tb');
  var rows=Array.prototype.slice.call(tb.querySelectorAll('tr[data-seq]'));
  if(!rows.length) return;
  var i=-1;
  if(_sel!=null) for(var k=0;k<rows.length;k++){ if(rows[k].getAttribute('data-seq')===String(_sel)){ i=k; break; } }
  var n=(i<0) ? (d>0?0:rows.length-1) : i+d;
  if(n<0 || n>=rows.length){
    var pages=Math.max(1,Math.ceil(_view.length/PAGE));
    if(!_all && n<0 && _page>1){ _go(_page-1); pcRowEdge(false); return; }
    if(!_all && n>=rows.length && _page<pages){ _go(_page+1); pcRowEdge(true); return; }
    n=(n<0)?0:rows.length-1;                               // 첫 장 맨 위·끝 장 맨 아래에서는 제자리
  }
  pcSel(rows[n], Number(rows[n].getAttribute('data-seq')));
  if(rows[n].scrollIntoView) rows[n].scrollIntoView({block:'nearest'});
}
function pcRowEdge(first){
  pcFlush();
  var rows=document.getElementById('tb').querySelectorAll('tr[data-seq]');
  if(!rows.length) return;
  var tr=first?rows[0]:rows[rows.length-1];
  pcSel(tr, Number(tr.getAttribute('data-seq')));
  if(tr.scrollIntoView) tr.scrollIntoView({block:'nearest'});
}
/* 창 본문을 스크롤하면 입력칸이 움직인다 — 붙어 있던 목록도 같이 따라가야 한다 */
(function(){
  var mb=document.querySelector('#ov .mb');
  if(mb) mb.addEventListener('scroll', function(){ if(_faFor) pcAcPos(_faFor); });
  window.addEventListener('resize', function(){ if(_faFor) pcAcPos(_faFor); });
})();

/* ── 「이 코드만 보기」 (2026-10-27) — 셸이 window.konetPcOnly = {cds:[…], label} 를 두고 이 화면을 열면 그 코드들만 남긴다.
     처음 열 때(pcLoad 끝)와 다시 보일 때(konetShown) 받아 간다 — 받으면 셸의 값은 지운다(한 번만). 다른 조건(검색·과세·계약)은 풀어 둔다 : 그 코드가 다른 조건에 걸려 안 보이면 「안 나온다」가 된다. */
var _pcOnly=null;
function pcOnlyTake(){
  var P=null; try{ P=window.parent; }catch(e){}
  var x=null; try{ x=P && P.konetPcOnly; if(x) P.konetPcOnly=null; }catch(e){}
  if(!x || !x.cds || !x.cds.length) return;
  _pcOnly={}; x.cds.forEach(function(c){ _pcOnly[String(c)]=1; });
  ['q'].forEach(function(id){ var e=document.getElementById(id); if(e) e.value=''; });
  ['fMc','fStop','fCt'].forEach(function(id){ var e=document.getElementById(id); if(e) e.value=''; });
  if(_tax) pcTab('');
  document.getElementById('pcOnlyLbl').textContent='📄 '+(x.label||('코드 '+x.cds.length+'개'))+'만 보는 중 — 납품기간 칸의 [📄 계약]으로 계약을 확인·등록하세요';
  document.getElementById('pcOnlyBar').style.display='flex';
  pcFilter();
}
function pcOnlyClear(){ _pcOnly=null; document.getElementById('pcOnlyBar').style.display='none'; pcFilter(); }
var _bootMc = mcLoad(true); mcVendors(); pcLoad(pcOnlyTake, _bootMc);   /* 처음 한 번은 매칭코드·사진을 기다렸다가 한 번에 그린다 (2026-12-23) */
/* 다시 보일 때 기준자료 다시 읽기 (2026-09-17 「데이터 수정 후 연관 조회 바로 안 됨」) — 셸 iframe 은 로그아웃 전까지 그대로라 다른 화면에서 고친 것을 몰랐다. 3초 안 중복 호출은 한 번만. 수정 창(#ov)이 열려 있으면 건너뛴다(입력 중인 것을 지키려고). */
var _shownAt=0;
window.konetShown=function(){
  pcOnlyTake();                       /* 셸이 넘긴 「이 코드만 보기」가 있으면 먼저 (2026-10-27) */
  if(Date.now()-_shownAt<3000) return; _shownAt=Date.now();
  var ov=document.getElementById('ov'); if(ov && ov.classList.contains('on')) return;
  pcLoad(); mcVendors(); mcLoad(true);
};
/* 진입하면 검색칸에 커서 — 코드를 쳐서 찾는 것이 이 화면의 첫 동작이다(2026-08-04) */
(function(){ var q=document.getElementById('q'); if(q) q.focus(); })();

/* ═══ ♻ 삭제 목록 · 되살리기 (2026-08-17 요청) ═══════════════════════════
   ★삭제가 소프트 삭제라 **되살리기는 값 하나를 'Y' 로 되돌리는 것**뿐이다.
     그래서 복원 표도 백업도 필요 없다. 서버가 ACTION_YN='N' 인 것만 되돌린다. */
var RC=[];
/* ── 적정재고 일괄 입력 (2026-09-16 P1-c 후반) ─────────────────────────────
     적정재고 칸은 예전부터 있었지만 넣는 길이 「품목마다 폼」뿐이라 실제로는 비어 있었다.
     그래서 「떨어졌는데 발주를 안 하는」 것을 아무도 못 잡았다. 엑셀 두 열을 그대로 받는다.
     ★막지 않는다 — 없는 코드는 건너뛰고 몇 개인지 알려 준다(사용자 원칙 「메시지 처리」). */
function ssOpen(){ document.getElementById('ss').classList.add('on');
  document.getElementById('ssMsg').textContent='';
  var t=document.getElementById('ssTxt'); t.value=''; ssPre();
  t.oninput=ssPre; setTimeout(function(){ t.focus(); },30); }
function ssClose(){ document.getElementById('ss').classList.remove('on'); }
function ssParse(){
  var raw=(document.getElementById('ssTxt').value||'').split(/\r?\n/), rows=[], bad=0;
  raw.forEach(function(ln){
    ln=ln.trim(); if(!ln) return;
    /* ★가르는 차례가 중요하다 : 탭·세미콜론 → 빈칸 → 쉼표.
         엑셀에서 복사하면 칸 사이가 탭이고 수량은 「1,200」처럼 천 단위 쉼표가 붙어 온다.
         쉼표부터 가르면 1,200 이 「1」과 「200」으로 쪼개져 **200 이 저장된다**(눈에 안 띄는 사고). */
    var p=ln.split(/[\t;]/).filter(function(x){ return x.trim()!==''; });
    if(p.length<2) p=ln.split(/\s+/).filter(function(x){ return x!==''; });
    if(p.length<2) p=ln.split(/,/).filter(function(x){ return x.trim()!==''; });
    if(p.length<2){ bad++; return; }
    var cd=p[0].trim().replace(/^[,\s]+|[,\s]+$/g,''), q=p[p.length-1].replace(/[^0-9.\-]/g,'');
    if(!cd || q==='' || isNaN(Number(q))){ bad++; return; }        // 머리줄(「품목코드 적정재고」)이 여기서 걸러진다
    rows.push({ prodCd:cd, safeStock:Math.max(0, Math.round(Number(q))) });
  });
  return { rows:rows, bad:bad };
}
function ssPre(){
  var r=ssParse(), el=document.getElementById('ssPre');
  if(!r.rows.length){ el.innerHTML=r.bad?('<span style="color:#b06a00">읽을 수 있는 줄이 없습니다 — 「코드 수량」 두 값이 한 줄에 있어야 합니다.</span>'):''; return; }
  var head=r.rows.slice(0,3).map(function(x){ return esc(x.prodCd)+' → '+x.safeStock; }).join(' · ');
  el.innerHTML='읽은 줄 <b>'+r.rows.length+'</b>'+(r.bad?(' <span style="color:#b06a00">(건너뛴 줄 '+r.bad+' — 머리줄이면 정상입니다)</span>'):'')
    +'<br><span style="color:#6b7a89">'+head+(r.rows.length>3?' …':'')+'</span>';
}
function ssSave(){
  var r=ssParse();
  if(!r.rows.length){ toast('넣을 줄이 없습니다.','warn'); return; }
  var btn=document.getElementById('ssGo'); btn.disabled=true;
  document.getElementById('ssMsg').textContent='저장 중…';
  fetch(CTX+'/prod/safeStockBulk.do',{ method:'POST', credentials:'same-origin',
      headers:{'Content-Type':'application/json; charset=UTF-8'}, body:JSON.stringify({ rows:r.rows }) })
    .then(function(res){ return res.text().then(function(t){ if(!res.ok) throw new Error(t); return t; }); })
    .then(function(t){
      var j={}; try{ j=JSON.parse(t); }catch(e){}
      btn.disabled=false;
      var done=j.done||0, miss=j.miss||0, cds=(j.missCds||[]).join(', ');
      document.getElementById('ssMsg').innerHTML='적용 <b>'+done+'</b>건'+(miss?(' · <span style="color:#c0392b">없는 코드 '+miss+'건</span>'):'');
      toast('적정재고 '+done+'건을 넣었습니다.'+(miss?(' (없는 코드 '+miss+'건: '+cds+(miss>20?' …':'')+')'):''), miss?'warn':'success');
      pcLoad();   // 목록의 적정재고 칸을 새로 읽는다
    })
    .catch(function(e){ btn.disabled=false; document.getElementById('ssMsg').textContent=''; toast('저장 실패: '+e.message,'err'); });
}

/* ═══ 📄 계약 엑셀 — 납품기간 · 계약단가 (2026-10-01 「삼성하고 계약으로 이루어진 코드 · 엑셀로 제공 ·
     신규코드는 납품기간(from~to)이 있어야 함(상품코드에 등록) · 기존코드는 이력관리해서 입력되게 · 기존 시스템은 날짜 도래 시 입력」) ═══
   삼성웰스토리가 주는 계약 엑셀(품목코드 · 품명 · 단위 · 계약단가 · 납품기간 From/To)을 올린다. 자료 = TBL_PROD_CONTRACT (DDL docs/sql/20261001_prod_contract.sql).
     · 신규코드(상품코드에 없는 품목코드) = 상품코드를 새로 만든다(품명·과세·계약단가). 입고단가·매입처·입수량은 비어 있다 — 나중에 [✎ 수정]으로.
     · 기존코드 = 계약 이력에 한 줄 쌓고, 계약단가는 «납품 시작일부터» 적용한다. 시작일이 미래면 지금 판매단가는 그대로 두고 그 날짜가 되면 서버가 바꾼다
       (상품 목록을 읽을 때 — prodList.do). 발주·출고 마감은 판매가 이력의 적용일로 단가를 집으므로 그날 발주분부터 새 단가다.
     · 납품 종료일이 지나도 단가는 그대로 — 목록 「납품기간」 칸에 「만료」(60일 전부터 「임박」 — 2026-11-10 종전 30일)만 표시한다.
     · ★만료·임박 표시·「만료·임박만」 필터·업로드 알림은 «다음 계약이 없을 때만» (2026-10-28 사용자 「추가 계약정보가 없는 경우」) — 다음 계약이 있으면 파랑 「다음 계약 있음」.
     · 배송구분 · 물류비율 · 수수료율은 읽지 않는다(사용자 결정).
   ⚠날짜 칸은 엑셀 «날짜 일련번호»로 온다 — ctDate 가 숫자·글자(2026-10-12 · 20261012 · 10/12/26) 어느 쪽이든 YYYYMMDD 로 바꾼다. */
var CT=[], _ctBy={}, _ctRows=[], _ctFile='', _ctErr='';
var _ctFiles=[];   /* 올린 파일들 [{nm, n(읽은 줄)}] — 여러 파일 (2026-10-27) */
var CT_TL=String.fromCharCode(126);   /* 물결표 — 기간 표시용 */
function ctP2(n){ return ('0'+n).slice(-2); }
function ctYmd(){ var d=new Date(); return ''+d.getFullYear()+ctP2(d.getMonth()+1)+ctP2(d.getDate()); }
function ctAddDays(ymd, n){ var d=new Date(+ymd.slice(0,4), +ymd.slice(4,6)-1, +ymd.slice(6,8)+n); return ''+d.getFullYear()+ctP2(d.getMonth()+1)+ctP2(d.getDate()); }
function ctShort(d){ d=String(d||''); return d.length===8 ? d.slice(2,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8) : ''; }
/* 한 품목의 계약들 → 지금 계약(시작일이 오늘 이전인 것 중 가장 늦은 것) · 다음 계약(아직 시작 전인 것 중 가장 이른 것) */
function ctPick(cd){
  var a=_ctBy[String(cd)]||[], t=ctYmd(), cur=null, nxt=null;
  a.forEach(function(c){ if(String(c.frDt)<=t){ if(!cur||String(c.frDt)>String(cur.frDt)) cur=c; } else { if(!nxt||String(c.frDt)<String(nxt.frDt)) nxt=c; } });
  return { cur:cur, nxt:nxt };
}
/* ★만료·임박 경고는 «다음 계약이 없을 때만» (2026-10-28 사용자 「계약 종료 1개월 전부터 — 추가 계약정보가 없는 경우」) —
     다음 계약이 이미 등록돼 있으면 사람이 할 일이 없으므로 빨강·노랑 대신 파랑 「다음 계약 있음」. nxt 는 ctPick(cd).nxt (없으면 종전과 같다) */
/* 만료 임박 기준 일수 (2026-11-10 사용자 「계약종료 한 달 전 → 두 달」, 종전 30) — 대시보드 발주현황표 알림 logi-oh.js SS_CT_SOON 과 같은 값 */
var CT_SOON=60;
function ctState(c, cur, nxt){
  var t=ctYmd();
  /* ★신규코드는 「대기」가 아니라 「신규」 (2026-10-01 사용자 「이것은 신규품목으로 금액 보여주나요」 → 표시만 바꾸기) —
       계약 엑셀로 새로 만든 상품코드는 만들 때 계약단가가 곧 판매가다(유지할 이전 단가가 없다). 납품 시작일 전이라고 「대기」로 적으면
       판매가가 아직 반영 전인 것처럼 읽힌다. 기존코드의 「대기」(= 그 날짜까지 지금 단가, 그날 바뀜)와 뜻이 다르다. */
  if(String(c.frDt)>t && c.newYn==='Y') return { k:'new', nm:'신규 — 납품 '+ctShort(c.frDt)+' 부터', col:'#1f7a34', bg:'#e6f4ea' };
  if(String(c.frDt)>t) return { k:'wait', nm:'대기 — '+ctShort(c.frDt)+' 부터', col:'#2f4f9a', bg:'#e8eefb' };
  if(c!==cur) return { k:'old', nm:'지난 계약', col:'#6b7a89', bg:'#eef2f5' };
  if(c.toDt && String(c.toDt)<=ctAddDays(t,CT_SOON) && nxt) return { k:'next', nm:(String(c.toDt)<t?'만료':'만료 예정')+' — 다음 계약 '+ctShort(nxt.frDt)+' 부터', col:'#2f4f9a', bg:'#e8eefb' };
  if(c.toDt && String(c.toDt)<t) return { k:'end', nm:'계약 만료', col:'#c0392b', bg:'#fdecea' };
  if(c.toDt && String(c.toDt)<=ctAddDays(t,CT_SOON)) return { k:'soon', nm:'만료 임박', col:'#b06a00', bg:'#fff3cd' };
  return { k:'on', nm:'적용 중', col:'#1f7a34', bg:'#e6f4ea' };
}
/* 목록 「납품기간」 칸 — ★글자 대신 «단추»만 둔다 (2026-10-01 사용자 「이런 경우 버튼 표시로 · 조회로 보게」).
   계약이 있는 상품에만 [📄 계약] 단추(여러 건이면 건수) + 상태 한 마디(대기 = 시작 전 계약이 있음 · 임박 · 만료). 누르면 그 상품의 계약 이력 창(chOpen).
   기간·단가는 단추에 마우스를 올리면 보인다. ⚠인라인 onclick 에 코드를 글자로 넣지 않는다 — data-cd 로 싣고 읽는다(따옴표 사고 방지) */
function ctCell(o){
  var a=_ctBy[String(o.prodCd)]; if(!a||!a.length) return '';
  var p=ctPick(o.prodCd), st=p.cur?ctState(p.cur, p.cur, p.nxt):null, tip=[];
  if(p.cur) tip.push('지금 계약 '+num(p.cur.contractPrice)+' · '+pcFmtDt8(p.cur.frDt)+' '+CT_TL+' '+pcFmtDt8(p.cur.toDt)+(st.k==='end'?' (만료)':(st.k==='soon'?' (만료 임박)':(st.k==='next'?' (만료 예정 — 다음 계약 등록됨)':''))));
  var isNew=!!(p.nxt && p.nxt.newYn==='Y');   /* 계약 엑셀로 새로 만든 코드 — 판매가는 이미 계약단가 */
  if(p.nxt) tip.push(isNew ? ('신규코드 — 판매가는 계약단가 '+num(p.nxt.contractPrice)+' 로 등록됨 · 납품 '+pcFmtDt8(p.nxt.frDt)+' 부터')
                           : ('다음 계약 '+num(p.nxt.contractPrice)+' · '+pcFmtDt8(p.nxt.frDt)+' 부터'));
  var bd=(st&&st.k==='end')?['만료','#fdecea','#c0392b']:((st&&st.k==='soon')?['임박','#fff3cd','#b06a00']:(p.nxt?(isNew?['신규','#e6f4ea','#1f7a34']:['대기','#e8eefb','#2f4f9a']):null));
  return '<button type="button" class="ctbtn" data-cd="'+esc(o.prodCd)+'" title="'+esc(tip.join(' / '))+' — 누르면 계약 이력"'
    +' onclick="event.stopPropagation(); chOpen(this.getAttribute(\'data-cd\'))" ondblclick="event.stopPropagation()">📄 계약'+(a.length>1?' '+a.length:'')+'</button>'
    +(bd?' <span style="display:inline-block;padding:0 5px;border-radius:8px;background:'+bd[1]+';color:'+bd[2]+';font-size:11px;font-weight:700">'+bd[0]+'</span>':'');
}
/* 계약 이력 — 받은 글을 CT·_ctBy 로 (pcLoad 와 ctLoad 가 같이 쓴다, 2026-11-20). 못 읽으면 false */
var _ctHtml={};   /* prodSeq → 마지막으로 그린 「납품기간」 칸 글 */
function ctApply(t){
  var j; try{ j=JSON.parse(t); }catch(e){ return false; }
  _ctTxt=t; CT=(j&&j.data)||[]; _ctErr=(j&&j.error)||''; _ctBy={};
  CT.forEach(function(c){ (_ctBy[String(c.prodCd)]=_ctBy[String(c.prodCd)]||[]).push(c); });
  return true;
}
function ctSide(){
  if(document.getElementById('ct').classList.contains('on')) ctPreRender();
  if(document.getElementById('ch').classList.contains('on')) chRender();
  mcCtRender();                       /* 하단 계약정보 탭 (2026-10-27) */
}
/* 그려 둔 줄의 「납품기간」 칸만 바꾼다 (2026-11-20 속도 — 종전엔 계약 하나 지워도 2,268줄을 통째로 다시 그렸다). 칸 순서 = 머리글 12번째(0부터 11) */
function ctPatch(){
  pcFlush();
  Array.prototype.forEach.call(document.querySelectorAll('#tb tr[data-seq]'), function(tr){
    var seq=tr.getAttribute('data-seq'), o=_byseq[seq]; if(!o || !tr.cells[11]) return;
    var h=ctCell(o); if(_ctHtml[seq]===h) return;
    _ctHtml[seq]=h; tr.cells[11].innerHTML=h;
  });
}
function ctLoad(){
  fetch(CTX+'/prod/contractList.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
    .then(function(r){ return r.text(); })
    .then(function(t){
      if(!ctApply(t)) return;
      if((document.getElementById('fCt')||{}).value) pcFilter(); else ctPatch();   /* 계약 조건이 걸려 있으면 새 이력으로 다시 거른다 · 아니면 그 칸만 */
      ctSide();
    }).catch(function(){});
}
function ctOpen(){ document.getElementById('ct').classList.add('on'); ctDropBind(); ctPreRender(); }
/* ★파일 창 — 누를 때마다 «여러 개 선택»이 켜진 입력칸을 새로 만들어 연다 (2026-10-27 사용자 「Ctrl 하고 클릭하면 선택이 안 됨」).
     화면에 박아 둔 #ctFi 에 multiple 을 실었는데도 파일 창이 한 개 모드로 열렸다는 신고 — 속성을 어디서 잃든 상관없게 매번 JS 로 켠다.
     입력칸은 문서에 붙였다가 고른 뒤 뗀다(붙여 두지 않으면 일부 브라우저가 change 를 안 준다). */
function ctPickFiles(){
  var i=document.createElement('input');
  i.type='file'; i.multiple=true; i.setAttribute('multiple','multiple'); i.accept='.xlsx,.xls';
  i.style.cssText='position:fixed;left:-9999px;top:0;width:1px;height:1px;opacity:0';
  i.addEventListener('change', function(){ var fl=Array.prototype.slice.call(i.files||[]); if(i.parentNode) i.parentNode.removeChild(i); if(fl.length) ctFile(fl); });
  document.body.appendChild(i);
  i.click();
}
/* ★끌어다 놓기 (2026-10-27 사용자 「여러 개 선택되게 — 한 개 선택만 됨」) — 파일 창은 Ctrl·Shift 를 누른 채 눌러야 여러 개가 골라진다.
     그걸 모르면 하나만 잡힌다 ⇒ 탐색기에서 여러 파일을 골라 이 창에 끌어다 놓아도 되게 한다(같은 ctFile 길). 엑셀이 아닌 파일은 뺀다. */
function ctDropBind(){
  var box=document.querySelector('#ct .box'); if(!box || box._ctDrop) return; box._ctDrop=1;
  var on=function(v){ box.classList.toggle('ctdrop', v); };
  box.addEventListener('dragover', function(e){ if(e.dataTransfer && Array.prototype.indexOf.call(e.dataTransfer.types||[],'Files')>=0){ e.preventDefault(); e.dataTransfer.dropEffect='copy'; on(true); } });
  box.addEventListener('dragleave', function(e){ if(!box.contains(e.relatedTarget)) on(false); });
  box.addEventListener('drop', function(e){
    e.preventDefault(); on(false);
    var fl=Array.prototype.filter.call((e.dataTransfer&&e.dataTransfer.files)||[], function(x){ return /\.xlsx?$/i.test(x.name); });
    if(!fl.length){ alertBox('엑셀 파일(.xlsx · .xls)만 올릴 수 있습니다.','⚠️'); return; }
    ctFile(fl);
  });
}
function ctClose(){ document.getElementById('ct').classList.remove('on'); }
function ctReset(){ _ctRows=[]; _ctFile=''; _ctFiles=[]; ctPreRender(); }
/* 엑셀 읽기 도구 — 이 화면에 없으면 묶음 파일을 그때 싣는다(토더 발주 등록과 같은 파일). 그래도 없으면 셸의 것 */
function ctLib(cb){
  if(window.XLSX && window.XLSX.read){ cb(window.XLSX); return; }
  var s=document.createElement('script'); s.src=CTX+'/assets/vendor/xlsx-js-style/xlsx.bundle.js';
  s.onload=function(){ cb((window.XLSX&&window.XLSX.read)?window.XLSX:null); };
  s.onerror=function(){ var P=null; try{ P=window.parent; }catch(e){} cb(P&&P.XLSX&&P.XLSX.read?P.XLSX:null); };
  document.head.appendChild(s);
}
function ctKey(s){ return String(s==null?'':s).replace(/\s+/g,''); }
function ctDate(v){
  if(v==null||v==='') return '';
  if(v instanceof Date) return ''+v.getFullYear()+ctP2(v.getMonth()+1)+ctP2(v.getDate());
  if(typeof v==='number'){
    if(v>19000101 && v<21001231 && Math.floor(v)===v) return String(v);            /* 20261012 처럼 숫자로 적은 날짜 */
    var d=new Date(Math.round((v-25569)*86400000));                               /* 엑셀 날짜 일련번호(25569 = 1970-01-01) */
    return ''+d.getUTCFullYear()+ctP2(d.getUTCMonth()+1)+ctP2(d.getUTCDate());
  }
  var s=String(v).trim(), m=/^(\d{4})[-./]?(\d{1,2})[-./]?(\d{1,2})/.exec(s);
  if(m) return m[1]+ctP2(m[2])+ctP2(m[3]);
  m=/^(\d{1,2})\/(\d{1,2})\/(\d{2,4})$/.exec(s);                                   /* 10/12/26 (월/일/년) */
  if(m) return (m[3].length===2?'20'+m[3]:m[3])+ctP2(m[1])+ctP2(m[2]);
  return '';
}
/* ★엑셀 고쳐 읽기 (2026-10-01 실측 「품목코드 머리글을 찾지 못했습니다」) — 삼성웰스토리 계약 엑셀은 글자 칸 목록(xl/sharedStrings.xml)을
     <si ><t>품목코드</t></si> 처럼 «이름표 안에 빈칸이 낀» 꼴로 적는다. 엑셀·POI 는 읽지만 이 화면의 읽기 도구(SheetJS)는 그 꼴을 몰라
     글자 칸을 전부 빈 값으로 준다(숫자·날짜만 읽힌다 → 머리글을 못 찾는다).
     ⇒ 읽기 전에 그 파일 안의 글자 칸 목록만 꺼내 빈칸을 걷고 다시 묶는다. 고칠 것이 없거나 도중에 실패하면 받은 그대로 돌려준다(종전 동작). */
function ctFixXlsx(X, u8){
  try{
    if(!X.CFB || !X.CFB.read || !X.CFB.write || !window.TextDecoder || !window.TextEncoder) return u8;
    var cfb=X.CFB.read(u8,{ type:'array' }), idx=-1;
    (cfb.FullPaths||[]).forEach(function(p,i){ if(/xl\/sharedStrings\.xml$/i.test(p)) idx=i; });
    if(idx<0) return u8;
    var f=cfb.FileIndex[idx], raw=(f.content instanceof Uint8Array)?f.content:new Uint8Array(f.content);
    var txt=new TextDecoder('utf-8').decode(raw);
    var fixed=txt.replace(/<(\/?)((?:\w+:)?(?:si|t|r|rPr|sst))\s+>/g,'<$1$2>');
    if(fixed===txt) return u8;                                   /* 보통 엑셀 — 손댈 것 없음 */
    var enc=new TextEncoder().encode(fixed); f.content=enc; f.size=enc.length;
    var z=X.CFB.write(cfb,{ type:'array', fileType:'zip' });
    return (z instanceof Uint8Array)?z:new Uint8Array(z);
  }catch(e){ return u8; }
}
/* ★여러 파일 (2026-10-27 사용자 「계약파일 선택 한 파일이 아니고 여러 개 올릴 수 있게」) —
     파일 창에서 여러 개를 함께 고르거나, [📂 계약파일 선택]을 다시 눌러 더 붙인다(앞에 읽은 줄은 그대로 · 새로 시작하려면 [비우기]).
     파일마다 따로 읽고, 못 읽은 파일은 건너뛴 뒤 끝에 한 번에 알린다(한 파일 때문에 나머지를 버리지 않는다).
     같은 (품목코드·납품 시작일)이 여러 파일에 있으면 «나중에 읽은 파일» 것을 쓴다 — 한 파일 안에서 뒤의 줄을 쓰는 것과 같은 규칙.
     줄마다 어느 파일에서 왔는지(_fn)를 들고 있다가 저장할 때 그 파일 이름을 계약 이력(SRC_FILE)에 남긴다. */
function ctFile(files){
  var fl=Array.prototype.slice.call(files||[]); if(!fl.length) return;
  ctLib(function(X){
    if(!X){ alertBox('엑셀 읽기 도구를 불러오지 못했습니다 — 화면을 새로 고친 뒤 다시 해 주세요.','⚠️'); return; }
    var bad=[], add=0, rep=0, i=0;
    var next=function(){
      if(i>=fl.length){
        ctPreRender();
        if(bad.length) alertBox('읽지 못한 파일 <b>'+bad.length+'</b>개는 건너뛰었습니다.<br><span style="font-size:12.5px;color:#3d4d5c;line-height:1.7">'+bad.map(function(b){ return '· <b>'+esc(b.nm)+'</b> — '+b.msg; }).join('<br>')+'</span>','⚠️');
        else if(fl.length>1 || _ctFiles.length>1) toast('파일 '+fl.length+'개에서 '+add+'줄을 읽었습니다'+(rep?' — 앞에 읽은 줄과 겹친 '+rep+'줄은 나중 파일 것으로 바꿨습니다':'')+'.','ok');
        return;
      }
      var f=fl[i++], rd=new FileReader();
      rd.onload=function(e){
        try{
          var wb=X.read(ctFixXlsx(X, new Uint8Array(e.target.result)),{ type:'array' }), ws=wb.Sheets[wb.SheetNames[0]];
          var r=ctParse(X.utils.sheet_to_json(ws,{ header:1, raw:true, defval:'' }), f.name);
          if(r.err) bad.push({ nm:f.name, msg:r.err }); else { add+=r.n; rep+=r.rep; }
        }catch(err){ bad.push({ nm:f.name, msg:'엑셀을 읽지 못했습니다'+(err&&err.message?' ('+esc(err.message)+')':'') }); }
        next();
      };
      rd.onerror=function(){ bad.push({ nm:f.name, msg:'파일을 열지 못했습니다' }); next(); };
      rd.readAsArrayBuffer(f);
    };
    next();
  });
}
/* 머리줄 = 「품목코드」가 든 줄(그 아랫줄에 「품목면과세」 같은 둘째 머리줄이 있을 수 있다 — 두 줄을 함께 본다) */
function ctParse(aoa, fileNm){
  var hr=-1, i, j;
  for(i=0;i<Math.min(aoa.length,30)&&hr<0;i++){ for(j=0;j<(aoa[i]||[]).length;j++){ if(ctKey(aoa[i][j])==='품목코드'){ hr=i; break; } } }
  if(hr<0) return { err:'「품목코드」 머리글을 찾지 못했습니다 — 계약 엑셀이 맞는지 확인하세요.' };
  var col={ cd:-1, nm:-1, unit:-1, price:-1, fr:-1, to:-1, tax:-1 };
  [hr, hr+1].forEach(function(r){ (aoa[r]||[]).forEach(function(v, c){
    var k=ctKey(v), lo=k.toLowerCase();
    if(k==='품목코드' && col.cd<0) col.cd=c;
    else if((k==='품명'||k==='품목명'||k==='상품명') && col.nm<0) col.nm=c;
    else if(k==='단위' && col.unit<0) col.unit=c;
    else if(k==='계약단가' && col.price<0) col.price=c;
    else if(k.indexOf('납품기간')>=0 && lo.indexOf('from')>=0) col.fr=c;
    else if(k.indexOf('납품기간')>=0 && lo.indexOf('to')>=0) col.to=c;
    else if(k==='품목면과세') col.tax=c;
    else if(k==='면과세' && col.tax<0) col.tax=c;
  }); });
  var miss=[]; if(col.price<0) miss.push('계약단가'); if(col.fr<0) miss.push('납품기간(From)');
  if(miss.length) return { err:'엑셀에 <b>'+miss.join(' · ')+'</b> 칸이 없습니다.' };
  var rows=[], seen={};
  for(i=hr+1;i<aoa.length;i++){
    var r=aoa[i]||[], cd=String(r[col.cd]==null?'':r[col.cd]).trim();
    if(!cd || ctKey(cd)==='품목코드') continue;
    var o={ prodCd:cd, prodNm:col.nm>=0?String(r[col.nm]||'').trim():'', unit:col.unit>=0?String(r[col.unit]||'').trim():'',
            taxGb:(col.tax>=0&&String(r[col.tax]||'').indexOf('면')>=0)?'면세':'과세',
            price:Number(String(r[col.price]==null?'':r[col.price]).replace(/,/g,''))||0,
            frDt:ctDate(r[col.fr]), toDt:col.to>=0?ctDate(r[col.to]):'', _fn:fileNm||'' };
    var key=cd+'|'+o.frDt;
    if(seen[key]!=null) rows[seen[key]]=o; else { seen[key]=rows.length; rows.push(o); }   /* 같은 (품목·시작일)이 두 번이면 뒤의 것 */
  }
  if(!rows.length) return { err:'읽을 품목 줄이 없습니다.' };
  /* 앞 파일에서 읽은 줄에 붙인다 — 같은 (품목·시작일)이면 이 파일 것으로 바꾼다 */
  var at={}, rep=0; _ctRows.forEach(function(x, k){ at[x.prodCd+'|'+x.frDt]=k; });
  rows.forEach(function(o){ var k=at[o.prodCd+'|'+o.frDt]; if(k!=null){ _ctRows[k]=o; rep++; } else { at[o.prodCd+'|'+o.frDt]=_ctRows.length; _ctRows.push(o); } });
  _ctFiles=_ctFiles.filter(function(x){ return x.nm!==fileNm; }); _ctFiles.push({ nm:fileNm||'', n:rows.length });
  _ctFile=_ctFiles.map(function(x){ return x.nm; }).join(', ');
  return { n:rows.length, rep:rep };
}
/* ★새 코드는 품명이 있어야 한다 (2026-10-27 확인) — 서버(saveProdContracts)는 품명 없는 새 코드를 「새 코드인데 품명이 없음」으로 건너뛴다.
     종전엔 미리보기가 그 줄을 「새 코드 등록」으로 보여 놓고 저장에서 빠졌다 → 미리보기에서 먼저 빨갛게 알린다. 기존 코드는 품명이 비어도 된다(상품코드 이름을 안 바꾼다). */
/* ★속도 (2026-10-27) — 종전엔 줄마다 상품 목록 2,191줄을 처음부터 훑었다(미리보기 한 번에 줄 수 × 2,191). 목록이 바뀔 때만 표를 다시 만든다 */
var _ctCdSet=null, _ctCdSrc=null;
function ctIsNewCd(cd){
  if(_ctCdSrc!==LIST || !_ctCdSet){ _ctCdSet={}; LIST.forEach(function(o){ _ctCdSet[String(o.prodCd)]=1; }); _ctCdSrc=LIST; }
  return !_ctCdSet[String(cd)];
}
function ctRowErr(x){
  if(!(x.price>0)) return '계약단가 없음';
  if(!String(x.prodNm||'').trim() && ctIsNewCd(x.prodCd)) return '새 코드인데 품명 없음';
  if(String(x.frDt).length!==8) return '납품 시작일 없음';
  if(x.toDt && String(x.toDt)<String(x.frDt)) return '종료일이 시작일보다 빠름';
  return '';
}
function ctPreRender(){
  var tb=document.getElementById('ctTb'), msg=document.getElementById('ctMsg'), go=document.getElementById('ctGo');
  document.getElementById('ctFn').innerHTML=_ctFiles.length ? ('📎 '+_ctFiles.map(function(x){ return esc(x.nm)+' <span style="color:#8a97a3;font-weight:400">('+x.n+'줄)</span>'; }).join(' · ')) : '';
  if(_ctErr){ msg.innerHTML='<span style="color:#c0392b;font-weight:700">'+esc(_ctErr)+'</span>'; }
  if(!_ctRows.length){
    tb.innerHTML='<tr><td colspan="11" class="empty">[📂 계약파일 선택]으로 계약 엑셀을 올리세요(여러 개를 함께 골라도 됩니다) — 품목코드 · 품명 · 단위 · 계약단가 · 납품기간(From/To)을 읽습니다.</td></tr>';
    if(!_ctErr) msg.innerHTML=''; go.disabled=true; return;
  }
  var byCd={}; LIST.forEach(function(o){ byCd[String(o.prodCd)]=o; });
  var t=ctYmd(), nNew=0, nNow=0, nWait=0, nBad=0;
  tb.innerHTML=_ctRows.map(function(x){
    var o=byCd[x.prodCd], er=ctRowErr(x), isNew=!o, cur=o?Number(o.salePrice||0):null, diff=(o&&x.price>0)?(x.price-cur):null;
    var again=(_ctBy[x.prodCd]||[]).some(function(c){ return String(c.frDt)===String(x.frDt); });
    var ap;
    if(er){ nBad++; ap='<span style="color:#c0392b;font-weight:700">'+er+' — 건너뜀</span>'; }
    else if(isNew){ nNew++; ap='<b style="color:#1f7a34">새 코드 등록</b> · 계약단가로 시작'; }
    else if(String(x.frDt)<=t){ nNow++; ap='<b>바로 적용</b>'; }
    else { nWait++; ap='<b style="color:#2f4f9a">'+pcFmtDt8(x.frDt)+' 부터</b> · 그때까지 지금 단가'; }
    if(!er && again) ap+=' <span style="color:#8a97a3;font-size:11.5px">(같은 시작일 계약을 다시 올림 — 앞의 것 대체)</span>';
    /* ★이미 계약이 있던 품목 표시 (2026-10-01 「상단 엑셀 업로드 시 기존 있었으면 표시로」) — 누르면 그 상품의 계약 이력 창 */
    var had=_ctBy[x.prodCd]||[];
    if(had.length){ var hp=ctPick(x.prodCd), hc=hp.cur||hp.nxt||had[0];
      ap+=' <a href="javascript:;" class="ctb" data-cd="'+esc(x.prodCd)+'" style="background:#fff3cd;color:#8a5a00;text-decoration:none"'
        +' title="이미 올린 계약이 있습니다 — 가장 가까운 것 : 계약단가 '+num(hc.contractPrice)+' · '+pcFmtDt8(hc.frDt)+' '+CT_TL+' '+pcFmtDt8(hc.toDt)+'. 누르면 계약 이력"'
        +' onclick="chOpen(this.getAttribute(\'data-cd\'))">기존 계약 '+had.length+'건</a>'; }
    if(_ctFiles.length>1 && x._fn) ap+=' <span style="color:#8a97a3;font-size:11px" title="이 줄을 읽은 파일">· '+esc(x._fn)+'</span>';
    return '<tr'+(er?' style="background:#fff5f5"':'')+'>'
      +'<td>'+(isNew?'<span class="ctb" style="background:#e6f4ea;color:#1f7a34">신규</span>':'<span class="ctb" style="background:#eef2f5;color:#48566a">기존</span>')+'</td>'
      +'<td class="code">'+esc(x.prodCd)+'</td><td class="l" title="'+esc(x.prodNm)+'">'+esc(x.prodNm)+(o&&o.prodNm&&o.prodNm!==x.prodNm?'<div style="font-size:11.5px;color:#8a97a3" title="우리 상품코드의 상품명">등록명 : '+esc(o.prodNm)+'</div>':'')+'</td>'
      +'<td>'+esc(x.unit)+'</td><td>'+esc(x.taxGb)+'</td>'
      +'<td class="num">'+(o?num(cur):'')+'</td><td class="num"><b>'+num(x.price)+'</b></td>'
      +'<td class="num" style="color:'+(diff>0?'#c0392b':(diff<0?'#1f5fbf':'#8a97a3'))+'">'+(diff==null?'':(diff>0?'+':'')+num(diff))+'</td>'
      +'<td>'+pcFmtDt8(x.frDt)+'</td><td>'+pcFmtDt8(x.toDt)+'</td><td class="l">'+ap+'</td></tr>';
  }).join('');
  if(!_ctErr) msg.innerHTML=(_ctFiles.length>1?'파일 <b>'+_ctFiles.length+'</b>개 · ':'')+'읽은 줄 <b>'+_ctRows.length+'</b> — 신규 <b>'+nNew+'</b> · 기존 바로 적용 <b>'+nNow+'</b> · 기존 날짜 대기 <b>'+nWait+'</b>'
    +(nBad?' · <span style="color:#c0392b">건너뛸 줄 '+nBad+'</span>':'')+' <span style="color:#8a97a3">— 확인한 뒤 [💾 저장]</span>';
  go.disabled=!!_ctErr || (_ctRows.length-nBad)<1;
}
/* 진행 바 — d < 0 이면 감춘다. 저장하는 동안 올리기 창을 덮어 다른 단추를 못 누르게 한다 */
function ctProg(d, n){
  var w=document.getElementById('ctPg'); if(!w) return;
  if(d<0){ w.classList.remove('on'); return; }
  var pct=n>0?Math.round(d*100/n):0;
  document.getElementById('ctPgBar').style.width=pct+'%';
  document.getElementById('ctPgTxt').innerHTML='저장 중 <b>'+d+'</b> / '+n+'줄 <span style="color:#6b7a89">('+pct+'%)</span>';
  w.classList.add('on');
}
function ctSave(){
  var ok=_ctRows.filter(function(x){ return !ctRowErr(x); });
  if(!ok.length){ toast('저장할 줄이 없습니다.','warn'); return; }
  var byCd={}; LIST.forEach(function(o){ byCd[String(o.prodCd)]=o; });
  var t=ctYmd(), nNew=0, nNow=0, nWait=0;
  ok.forEach(function(x){ if(!byCd[x.prodCd]) nNew++; else if(String(x.frDt)<=t) nNow++; else nWait++; });
  confirmBox((_ctFiles.length>1?'파일 <b>'+_ctFiles.length+'</b>개 · ':'')+'계약 <b>'+ok.length+'</b>줄을 저장합니다.<br><span style="font-size:12.5px;color:#3d4d5c;line-height:1.7">'
    +'· 신규코드 <b>'+nNew+'</b> — 상품코드를 새로 만듭니다(입고단가·매입처·입수량은 나중에 수정으로)<br>'
    +'· 기존코드 바로 적용 <b>'+nNow+'</b> — 판매단가가 지금 계약단가로 바뀝니다<br>'
    +'· 기존코드 날짜 대기 <b>'+nWait+'</b> — 납품 시작일이 되면 판매단가가 바뀝니다(그때까지 지금 단가)</span>',
    function(){
      /* ★진행 바 (2026-10-01 「엑셀 저장 시 진행바」) — 한 번에 다 보내면 끝날 때까지 화면이 멈춘 것처럼 보인다(줄마다 DB 를 여러 번 다녀온다).
           CT_STEP 줄씩 나눠 차례로 보내고, 한 묶음이 끝날 때마다 바를 채운다.
         ⚠묶음마다 따로 저장된다 — 도중에 멈추면 앞 묶음은 이미 저장된 상태다. 같은 (품목·납품 시작일)을 다시 올리면 앞의 줄을 대체하므로
           [💾 저장]을 다시 눌러 처음부터 보내도 겹치지 않는다(멈췄을 때 그렇게 안내한다). */
      var go=document.getElementById('ctGo'); go.disabled=true;
      /* ★한 번에 20줄 (2026-10-27 속도 — 종전 5줄). 줄마다 DB 를 7번쯤 다녀오는데 DB 는 빠르고(한 번 4ms) 요청 왕복 수가 더 컸다.
           묶음은 «같은 파일 줄끼리» 만든다 — 서버가 묶음마다 받은 파일 이름 하나를 계약 이력(SRC_FILE)에 적기 때문 */
      var CT_STEP=20, done=0, sum={ newCnt:0, nowCnt:0, pendCnt:0, retroCnt:0, skip:[] }, parts=[];
      ok.forEach(function(x){ var p=parts[parts.length-1]; if(!p || p.fn!==(x._fn||'') || p.rows.length>=CT_STEP){ p={ fn:x._fn||'', rows:[] }; parts.push(p); } p.rows.push(x); });
      ctProg(0, ok.length);
      var finish=function(){
        ctProg(-1);
        alertBox('계약을 저장했습니다.<br><span style="font-size:13px;color:#3d4d5c;line-height:1.7">신규코드 <b>'+sum.newCnt+'</b> · 바로 적용 <b>'+sum.nowCnt+'</b> · 날짜 대기 <b>'+sum.pendCnt+'</b>'
          +(sum.retroCnt?'<br>새 코드로 이미 올라와 있던 <b>지난 출고 '+sum.retroCnt+'일치</b>를 재고에 반영했습니다.':'')
          +(sum.skip.length?'<br><span style="color:#c0392b">건너뛴 줄 '+sum.skip.length+' : '+esc(sum.skip.slice(0,8).join(' / '))+(sum.skip.length>8?' …':'')+'</span>':'')+'</span>', sum.skip.length?'⚠️':'✅');
        _ctRows=[]; _ctFile=''; _ctFiles=[]; ctPreRender();
        pcLoad();   /* 목록(새 코드·바뀐 단가)과 계약 이력을 다시 읽는다 — pcLoad 가 ctLoad 까지 부른다 */
      };
      var next=function(){
        if(!parts.length){ finish(); return; }
        var pp=parts.shift(), part=pp.rows;
        fetch(CTX+'/prod/contractSave.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json; charset=UTF-8'},
            body:JSON.stringify({ fileNm:pp.fn||_ctFile, rows:part.map(function(x){ return { prodCd:x.prodCd, prodNm:x.prodNm, unit:x.unit, taxGb:x.taxGb, price:x.price, frDt:x.frDt, toDt:x.toDt }; }) }) })
          .then(function(res){ return res.text().then(function(tx){ if(!res.ok) throw new Error(tx); return tx; }); })
          .then(function(tx){
            var j={}; try{ j=JSON.parse(tx); if(typeof j==='string') j=JSON.parse(j); }catch(e){ j={}; }
            sum.newCnt+=Number(j.newCnt||0); sum.nowCnt+=Number(j.nowCnt||0); sum.pendCnt+=Number(j.pendCnt||0); sum.retroCnt+=Number(j.retroCnt||0); sum.skip=sum.skip.concat(j.skip||[]);
            done+=part.length; ctProg(done, ok.length); next();
          })
          .catch(function(e){
            ctProg(-1); go.disabled=false;
            var m=String(e&&e.message||''); if(m.indexOf('<')>=0) m='서버 오류(응답을 읽지 못했습니다)';   /* 오류 페이지(HTML)를 그대로 띄우지 않는다 */
            alertBox('저장하다 멈췄습니다 — <b>'+done+' / '+ok.length+'</b>줄까지 저장됐습니다.<br><span style="font-size:12.5px;color:#3d4d5c;line-height:1.7">'+esc(m)
              +'<br>[💾 저장]을 다시 누르면 처음부터 다시 저장합니다 — 이미 들어간 줄은 대체되므로 겹치지 않습니다.</span>','⚠️');
            if(done>0) pcLoad();
          });
      };
      next();
    }, '저장', '📄');
}
/* ── 📄 계약 이력 조회 — 상품 하나의 계약 줄들 (2026-10-01 「버튼 표시로 조회로 보게 · 올리기 창 아래 이력 표는 보여 주지 말고」) ──
   목록 「납품기간」 칸의 [📄 계약] 단추, 올리기 미리보기의 「기존 계약 n건」 표시가 연다. 올리기 창(#ct) 위에 뜬다.
   종전엔 올리기 창 아래에 전체 계약 이력 표가 있었다 — 뺐다. 이력은 상품별로 이 창에서 본다 */
var _chCd=null;
function chOpen(cd){ _chCd=String(cd==null?'':cd); document.getElementById('ch').classList.add('on'); chRender(); }
function chClose(){ document.getElementById('ch').classList.remove('on'); _chCd=null; }
function chRender(){
  if(_chCd==null) return;
  var l=_ctBy[_chCd]||[], o=null; LIST.forEach(function(x){ if(String(x.prodCd)===_chCd) o=x; });
  document.getElementById('chWho').innerHTML='<b>'+esc(_chCd)+'</b> '+esc((o&&o.prodNm)||(l[0]&&l[0].prodNm)||'')+(o?' · 지금 판매단가 <b>'+num(o.salePrice)+'</b>':'');
  var cp=ctPick(_chCd), cur=cp.cur;
  document.getElementById('chTb').innerHTML = l.length ? l.map(function(c){ return ctRowHtml(c, cur, cp.nxt); }).join('')
                                                       : '<tr><td colspan="8" class="empty">이 상품에 올린 계약이 없습니다.</td></tr>';
}
/* 계약 한 줄 — [📄 계약] 창(chRender)과 하단 계약정보 탭(mcCtRender)이 같이 쓴다 (2026-10-27 한 벌로) */
function ctRowHtml(c, cur, nxt){
    var st=ctState(c, cur, nxt);
    return '<tr><td class="num"><b>'+num(c.contractPrice)+'</b>'+(c.newYn==='Y'?' <span class="ctb" style="background:#e6f4ea;color:#1f7a34" title="이 계약으로 상품코드를 새로 만들었습니다">신규</span>':'')+'</td>'
      +'<td class="num">'+(c.prevPrice==null?'':num(c.prevPrice))+'</td>'
      +'<td>'+pcFmtDt8(c.frDt)+'</td><td>'+pcFmtDt8(c.toDt)+'</td>'
      +'<td><span class="ctb" style="background:'+st.bg+';color:'+st.col+'">'+st.nm+'</span></td>'
      +'<td class="l" title="'+esc(c.srcFile)+'">'+esc(c.srcFile)+'</td>'
      +'<td>'+esc(String(c.regDttm||'').slice(0,16))+(c.regUser?' · '+esc(c.regUser):'')+'</td>'
      +'<td><button class="btn btn-danger" style="height:26px;padding:0 9px;font-size:11.5px" onclick="ctDel('+c.contractSeq+')">지우기</button></td></tr>';
}
function ctDel(seq){
  var c=null; CT.forEach(function(x){ if(String(x.contractSeq)===String(seq)) c=x; }); if(!c) return;
  confirmBox('['+esc(c.prodCd)+'] '+esc(c.prodNm||'')+'<br>계약단가 <b>'+num(c.contractPrice)+'</b> · 납품 '+pcFmtDt8(c.frDt)+' '+CT_TL+' '+pcFmtDt8(c.toDt)
    +'<br><br>이 계약 줄을 지울까요?<br><span style="font-size:12.5px;color:#5b6b7a">'
    +(c.appliedYn==='Y'?'이미 판매단가에 반영된 계약입니다 — 지워도 <b>판매단가는 그대로</b> 둡니다(필요하면 상품코드 수정에서 고치세요).':'아직 적용 전입니다 — 지우면 그 날짜에 판매단가가 바뀌지 않습니다.')
    +(c.newYn==='Y'?'<br>이 계약으로 만든 상품코드는 지워지지 않습니다.':'')+'</span>',
    function(){
      fetch(CTX+'/prod/contractDelete.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body:JSON.stringify({ contractSeq:seq }) })
        .then(function(r){ return r.text().then(function(tx){ if(!r.ok) throw new Error(tx); return tx; }); })
        .then(function(){ toast('계약 줄을 지웠습니다.','ok'); ctLoad(); })
        .catch(function(e){ toast(e.message||'지우지 못했습니다.','err'); });
    }, '지우기', '🗑️');
}

function rcOpen(){
  document.getElementById('rc').classList.add('on');
  document.getElementById('rcTb').innerHTML='<tr><td colspan="9" class="empty">불러오는 중…</td></tr>';
  fetch(CTX+'/prod/prodDeletedList.do',{method:'POST',credentials:'same-origin',
      headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'findData='})
    .then(function(r){return r.json();})
    .then(function(j){ RC=(j&&j.data)||[]; rcRender(); })
    .catch(function(){ document.getElementById('rcTb').innerHTML='<tr><td colspan="9" class="empty">불러오지 못했습니다.</td></tr>'; });
}
function rcClose(){ document.getElementById('rc').classList.remove('on'); }
function rcRender(){
  var q=(document.getElementById('rcQ').value||'').toLowerCase();
  var l=RC.filter(function(o){
    if(!q) return true;
    return [o.prodCd,o.prodNm,o.spec,o.makerNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
  });
  document.getElementById('rcCnt').textContent=l.length+'건';
  document.getElementById('rcTb').innerHTML = l.length ? l.map(function(o){
    /* 줄임표로 접히므로 전체 글자는 title 로 본다(마우스를 올리면 뜬다) */
    return '<tr><td class="code" title="'+esc(o.prodCd)+'">'+esc(o.prodCd)+'</td>'
      +'<td title="'+esc(o.prodNm)+'">'+esc(o.prodNm)+'</td>'
      +'<td title="'+esc(o.spec)+'">'+esc(o.spec)+'</td>'
      +'<td title="'+esc(o.makerNm)+'">'+esc(o.makerNm)+'</td>'
      +'<td class="num">'+num(o.inPrice)+'</td><td class="num">'+num(o.salePrice)+'</td>'
      +'<td>'+esc(o.updDttm||'')+'</td><td>'+esc(o.updUser||'')+'</td>'
      +'<td><button class="btn btn-teal" style="height:26px;padding:0 10px;font-size:11.5px"'
      +' onclick="rcRestore('+o.prodSeq+')">되살리기</button></td></tr>';
  }).join('') : '<tr><td colspan="9" class="empty">'+(q?'검색 결과가 없습니다.':'삭제한 상품코드가 없습니다.')+'</td></tr>';
}
function rcRestore(seq){
  var o=null; for(var i=0;i<RC.length;i++){ if(String(RC[i].prodSeq)===String(seq)){ o=RC[i]; break; } }
  if(!o) return;
  /* 확인창은 공통 표준(ui-message) — 브라우저 기본 confirm 을 쓰지 않는다 (2026-11-22 이 함수를 고치며 함께) */
  confirmBox('['+esc(o.prodCd)+'] '+esc(o.prodNm||'')+'<br>이 상품코드를 되살릴까요?', function(){
  fetch(CTX+'/prod/prodRestore.do',{method:'POST',credentials:'same-origin',
      headers:{'Content-Type':'application/json'},body:JSON.stringify({prodSeq:seq})})
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; }); })
    .then(function(t){
      /* ★지워져 있던 동안 이 코드로 올라온 출고를 서버가 붙였다 (2026-11-22) — 응답 "1|R날짜수". 새 상품코드 등록과 같은 알림 */
      var rm=/\|R(\d+)/.exec(t||'');
      if(rm && Number(rm[1])>0) alertBox('되살렸습니다 — '+esc(o.prodCd)+'<br><span style="font-size:13px;color:#3d4d5c;line-height:1.7">지워져 있던 동안 이 코드로 올라온 <b>출고 '+rm[1]+'일치</b>를 이 상품에 붙였습니다.<br>재고가 그만큼 빠집니다 — 품목별재고현황에서 확인하세요.</span>', '✅');
      else toast('되살렸습니다 — '+o.prodCd,'ok');
      RC=RC.filter(function(x){ return String(x.prodSeq)!==String(seq); });
      rcRender();
      pcLoad();     /* ★목록을 다시 읽는다 — 안 하면 되살렸는데 화면에 안 보인다 */
    })
    .catch(function(e){ toast(e.message||'되살리지 못했습니다.','err'); });
  }, '되살리기', '♻️');
}


/* ═══ 거래중지 (2026-08-17 요청) ══════════════════════════════════════════════
   ★거래가 붙은 코드는 **지울 수 없다**(매입가·판매가 이력·재고 원장이 막는다). 지워서도 안 된다 —
     지우면 그 원장 행이 주인 없는 자료가 된다.
   ⇒ 지우는 대신 「앞으로 안 쓰는 코드」로 표시한다. ***옛 전표·재고는 그대로 유지***되고,
     매입등록·판매등록에서만 막힌다(서버 stopBlockMsg 가 전표일자로 판정).
   ★중지 시작일을 받는다 — 「언제부터 중지인지」가 있어야 지난 전표를 잘못 막지 않는다. */
function pcFmtDt8(d){ d=String(d||''); return d.length===8 ? d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8) : d; }
function pcStopSel(){
  if(!_sel){ toast('목록에서 상품을 먼저 고르세요.','warn'); return; }
  var o=_byseq[_sel]||{};
  if(o.stopYn==='Y'){                                  // 이미 중지 → 해제를 묻는다
    confirmBox('['+esc(o.prodCd)+'] '+esc(o.prodNm||'')
      +'<br><br>거래중지를 <b>해제</b>할까요?<br><span style="font-size:12.5px;color:#5b6b7a">다시 매입·판매에 쓸 수 있게 됩니다.</span>',
      function(){ pcStopSend('/prod/prodUnstop.do', {prodSeq:o.prodSeq}, '거래중지를 해제했습니다'); },
      '거래해제', '▶');   // ★[삭제] 가 아니라 [거래해제] — 하는 일을 단추가 말한다
    return;
  }
  /* ★prompt 대신 창으로 (2026-08-17 지시) — **중지일만** 받는다. 사유는 묻지 않는다. */
  var d=new Date();
  document.getElementById('spWho').innerHTML='<b>'+esc(o.prodCd)+'</b> '+esc(o.prodNm||'');
  document.getElementById('spDt').value =
    d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2);
  document.getElementById('sp').classList.add('on');
  document.getElementById('spDt').focus();
}
function spClose(){ document.getElementById('sp').classList.remove('on'); }
function spOk(){
  var o=_byseq[_sel]||{};
  var v=(document.getElementById('spDt').value||'').replace(/[^0-9]/g,'');   // YYYY-MM-DD → YYYYMMDD
  if(v.length!==8){ toast('중지 시작일을 고르세요.','warn'); return; }
  spClose();
  pcStopSend('/prod/prodStop.do', {prodSeq:o.prodSeq, stopFrDt:v},
             pcFmtDt8(v)+' 부터 거래중지로 표시했습니다');
}
function pcStopSend(url, body, okMsg){
  fetch(CTX+url,{method:'POST',credentials:'same-origin',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)})
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; }); })
    .then(function(t){
      /* ★거래중지를 풀 때 서버가 안 붙어 있던 출고를 붙였으면 알린다 (2026-11-22) — 응답 "1|R날짜수". 보통은 붙일 것이 없어 종전 토스트 그대로 */
      var rm=/\|R(\d+)/.exec(t||'');
      if(rm && Number(rm[1])>0) alertBox(esc(okMsg)+'<br><span style="font-size:13px;color:#3d4d5c;line-height:1.7">이 코드로 올라와 아직 안 붙어 있던 <b>출고 '+rm[1]+'일치</b>를 이 상품에 붙였습니다.<br>재고가 그만큼 빠집니다 — 품목별재고현황에서 확인하세요.</span>', '✅');
      else toast(okMsg,'ok');
      /* 목록을 다시 읽은 뒤 단추도 맞춘다 — 안 하면 해제했는데 단추가 [거래해제] 로 남는다 */
      pcLoad(); setTimeout(pcStopBtnSync, 300); })
    .catch(function(e){ toast(e.message||'처리하지 못했습니다.','err'); });
}
</script>
<script src="${pageContext.request.contextPath}/asset/js/prod-qr.js?v=20261231k"></script>   <%-- 상품 QR코드 (2026-12-31) --%>
<script src="${pageContext.request.contextPath}/asset/js/prod-photo.js?v=20261225d"></script>   <%-- 상품 사진 (2026-12-22) — 수정 창의 사진 칸 · 목록의 작은 그림 · 크게 보기 --%>

<%-- ───────── ♻ 삭제 목록 (2026-08-17 요청) ─────────
     삭제는 처음부터 **소프트 삭제**(ACTION_YN='N')였다 — 자료가 남아 있으니 되살리기는 값 하나를
     되돌리는 것뿐이다. 「왜 지웠더라」를 판단하도록 **지운 날짜·지운 사람**을 같이 보여 준다. --%>
<%-- 적정재고 일괄 입력 (2026-09-16 P1-c 후반) — 적정재고를 넣어야 「미달」을 알려 줄 수 있는데 지금은 품목마다 폼뿐이라 실제로는 아무도 못 채운다 --%>
<div id="ss">
  <div class="box">
    <div class="mh"><b>📊 적정재고 일괄 입력</b>
      <span style="font-size:12.5px;opacity:.9">엑셀에서 「품목코드 · 적정재고」 두 열을 복사해 붙여넣으세요</span>
      <button class="x" onclick="ssClose()" style="margin-left:auto">&times;</button>
    </div>
    <div class="mb">
      <div style="font-size:12.5px;color:#4a5a68;line-height:1.7;margin-bottom:8px">
        한 줄에 <b>품목코드</b> 와 <b>적정재고</b> — 사이는 탭·쉼표·빈칸 어느 것이든 됩니다. 머리줄(「품목코드」 같은 글자)은 저절로 건너뜁니다.<br>
        <b>0 을 넣으면 그 품목은 미달 판정에서 빠집니다</b>(적정재고를 지우는 것과 같습니다). 없는 코드는 건너뛰고 몇 개인지 알려 드립니다.
      </div>
      <textarea id="ssTxt" placeholder="9904013265	30&#10;9904013376	12&#10;..." style="width:100%;height:230px;border:1px solid #d7dfe6;border-radius:8px;padding:9px 11px;font-family:Consolas,monospace;font-size:13px;line-height:1.55"></textarea>
      <div id="ssPre" style="margin-top:8px;font-size:12.5px;color:#37475a"></div>
    </div>
    <div class="mf" style="display:flex;gap:8px;align-items:center;padding:10px 16px;border-top:1px solid #e6ecf1">
      <span id="ssMsg" style="margin-right:auto;font-size:12.5px;color:#6b7a89"></span>
      <button class="btn" onclick="ssClose()">닫기</button>
      <button class="btn btn-teal" id="ssGo" onclick="ssSave()">저장</button>
    </div>
  </div>
</div>

<%-- ───────── 📄 계약 엑셀 — 납품기간 · 계약단가 (2026-10-01) ─────────
     삼성웰스토리 계약 엑셀을 올려 신규코드는 상품코드로 만들고, 기존코드는 계약 이력을 쌓는다. 계약단가는 납품 시작일부터 적용.
     올린 엑셀 미리보기(저장 전)만 보인다. ★계약 이력 표는 뺐다(2026-10-01 「1번은 보여 주지 말고」) — 이력은 상품별 조회 창(#ch)에서 본다. --%>
<style>#ct .box.ctdrop{ outline:3px dashed #1a8a7d; outline-offset:-6px; background:#f2fbf9; }</style>
<div id="ct">
  <div class="box">
    <%-- 진행 바 (2026-10-01 「엑셀 저장 시 진행바」) — 저장하는 동안 상자를 덮는다. ctProg 가 켜고 끈다 --%>
    <div id="ctPg"><div class="pgbox">
      <div id="ctPgTxt" style="font-size:14px;color:#1f2a37;margin-bottom:10px">저장 중…</div>
      <div class="pgtrack"><div id="ctPgBar"></div></div>
      <div style="font-size:12px;color:#8a97a3;margin-top:8px">끝날 때까지 창을 닫지 마세요.</div>
    </div></div>
    <div class="mh"><b>📄 계약 엑셀 — 납품기간 · 계약단가</b>
      <span style="font-size:12.5px;opacity:.9">계약단가는 납품 시작일부터 적용됩니다 · 신규코드는 상품코드로 새로 만듭니다</span>
      <button class="x" onclick="ctClose()">&times;</button>
    </div>
    <div class="mb">
      <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-bottom:8px">
        <button class="btn btn-teal" onclick="ctPickFiles()" title="삼성웰스토리가 준 계약 엑셀(xlsx) — 여러 개를 함께 고를 수 있고, 다시 누르면 더 붙입니다. 품목코드 · 품명 · 단위 · 계약단가 · 납품기간(From/To)을 읽습니다">📂 계약파일 선택</button>
        <input type="file" id="ctFi" accept=".xlsx,.xls" multiple style="display:none" onchange="ctFile(this.files); this.value=''">
        <span style="font-size:11.5px;color:#6b7a89" title="파일 창에서 Ctrl 을 누른 채 파일을 하나씩 누르면 여러 개가 골라집니다">여러 개 : 파일 창에서 <b>Ctrl + 클릭</b> · 또는 이 창에 <b>끌어다 놓기</b></span>
        <span id="ctFn" style="font-size:12.5px;color:#37475a;font-weight:700"></span>
        <span id="ctMsg" style="font-size:12.5px;color:#37475a"></span>
        <button class="btn" style="margin-left:auto" onclick="ctReset()" title="올린 엑셀 미리보기를 비웁니다(저장된 계약은 그대로)">비우기</button>
        <button class="btn btn-teal" id="ctGo" onclick="ctSave()" disabled>💾 저장</button>
      </div>
      <div class="cttw" style="max-height:64vh">
        <table>
          <thead><tr><th style="width:54px">구분</th><th style="width:110px">품목코드</th><th>품명</th><th style="width:56px">단위</th><th style="width:56px">과세</th>
            <th style="width:100px" title="우리 상품코드에 지금 들어 있는 판매단가">지금 판매단가</th><th style="width:90px">계약단가</th><th style="width:80px">차이</th>
            <th style="width:96px">납품 시작</th><th style="width:96px">납품 종료</th><th style="width:380px">적용</th></tr></thead>
          <tbody id="ctTb"></tbody>
        </table>
      </div>
      <div style="margin-top:8px;font-size:12px;color:#8a97a3;line-height:1.6">
        이미 계약이 있던 품목은 「적용」 칸에 <b style="color:#8a5a00">기존 계약 n건</b>으로 표시됩니다(누르면 그 상품의 계약 이력). 저장한 뒤의 이력은 목록 「납품기간」 칸의 <b>[📄 계약]</b> 단추로 봅니다.
      </div>
    </div>
  </div>
</div>

<%-- ───────── 📄 계약 이력 조회 (2026-10-01 「버튼 표시로 조회로 보게」) — 상품 하나의 계약 줄들. 목록 [📄 계약] 단추 · 올리기 미리보기의 「기존 계약 n건」이 연다 --%>
<div id="ch">
  <div class="box">
    <div class="mh"><b>📄 계약 이력</b>
      <span id="chWho" style="font-size:13px;opacity:.95"></span>
      <button class="x" onclick="chClose()">&times;</button>
    </div>
    <div class="mb">
      <div class="cttw" style="max-height:60vh">
        <table>
          <thead><tr><th style="width:120px">계약단가</th><th style="width:100px" title="계약을 올릴 때의 판매단가">이전 단가</th>
            <th style="width:100px">납품 시작</th><th style="width:100px">납품 종료</th><th style="width:140px">상태</th><th>올린 파일</th>
            <th style="width:180px">올린 때</th><th style="width:70px">지우기</th></tr></thead>
          <tbody id="chTb"></tbody>
        </table>
      </div>
      <div style="margin-top:8px;font-size:12px;color:#8a97a3;line-height:1.6">
        계약단가는 납품 시작일부터 적용됩니다. 같은 품목에 계약이 다시 오면 줄이 하나 더 쌓입니다. 납품 종료일이 지나도 단가는 그대로이고 「계약 만료」로만 표시합니다.
      </div>
    </div>
  </div>
</div>

<div id="rc">
  <div class="box">
    <div class="mh"><b>♻ 삭제한 상품코드</b>
      <input id="rcQ" placeholder="코드·상품명·규격·제조사" oninput="rcRender()"
             style="height:28px;border:0;border-radius:6px;padding:0 10px;width:280px;font-size:13px">
      <span id="rcCnt" style="font-size:12.5px;opacity:.9"></span>
      <button class="x" onclick="rcClose()">&times;</button>
    </div>
    <div class="mb">
      <table>
        <%-- 폭 합계가 모달 안쪽을 넘지 않게 잡는다(상품명만 남는 폭을 먹는다) — 넘치면 오른쪽이 잘린다 --%>
        <thead><tr><th style="width:110px">코드</th><th>상품명</th><th style="width:150px">규격</th>
          <th style="width:100px">제조사</th><th style="width:80px">입고가</th><th style="width:80px">판매가</th>
          <th style="width:150px">지운 날</th><th style="width:90px">지운 사람</th><th style="width:86px">되살리기</th></tr></thead>
        <tbody id="rcTb"><tr><td colspan="9" class="empty">불러오는 중…</td></tr></tbody>
      </table>
      <div style="margin-top:10px;font-size:12.5px;color:#8a97a3">
        되살리면 목록에 다시 나타납니다. 매입가·판매가·재고 이력은 삭제 때 지워지지 않으므로 그대로 남아 있습니다.
      </div>
    </div>
  </div>
</div>

<%-- ⛔ 거래중지 — **중지일만** 받는다 (2026-08-17 지시). 사유는 안 묻는다(입력 단계를 늘리지 않는다) --%>
<div id="sp">
  <div class="box">
    <div class="mh">⛔ 거래중지</div>
    <div class="mb">
      <div id="spWho" style="font-size:13px;color:#37475a;margin-bottom:10px"></div>
      <label style="font-size:12.5px;font-weight:700;color:#1f2a37">중지 시작일</label>
      <input type="date" id="spDt">
      <div style="margin-top:8px;font-size:12px;color:#8a97a3">
        이 날짜부터 매입·판매에서 막힙니다. <b>그 전 전표와 재고는 그대로</b> 유지됩니다.
      </div>
    </div>
    <div class="mf">
      <button class="btn" onclick="spClose()">취소</button>
      <button class="btn btn-danger" onclick="spOk()">⛔ 거래중지</button>
    </div>
  </div>
</div>
</body>
</html>
