<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%-- ★날짜 칸에 달력 아이콘·[◀][▶][오늘] 을 자동으로 붙인다 (2026-08-17 요청) — 화면 수정 0.
     기본 달력의 ↑↓ 는 앞/뒤가 안 읽혀, 월 이동을 ‹ › 로 둔 우리 달력을 띄운다.
     빼려면 그 칸에 data-nonav="1" --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<script src="${pageContext.request.contextPath}/asset/js/dc-map.js?v=20260916"></script>
<%-- 상품 사진 «보기» (2026-12-24 「여기도 상품이미지 있으면 … 클릭하면 전체 보이게」) — 품목코드 칸(d2CodeTd)의 작은 그림 · 누르면 크게. 넣기·지우기는 상품코드 등록에서만 --%>
<script src="${pageContext.request.contextPath}/asset/js/prod-photo-view.js?v=20261225a"></script>
<%--
  출고현황표(데시보드2) — 사이드바 iframe 패널로 로드되는 단독 화면 (logistics_demo.jsp 의 logiFrame 패턴)
  · 상단: 데시보드1과 공통 — 제목 + 액션버튼(엑셀업로드/매출·매입 업로드/출고데이타저장/출고장별 출력, 클릭 시 데시보드1로 전환하여 실행)
          + 조회바(출고일자/조회/당일/당월) + KPI
  · 툴바: 데시보드1과 공통 — 사업장 찾기 / 줌 / 전체화면·기본화면 / 출고장 접기·펼치기 / 품목·출고장 추가·초기화(데시보드1로 위임) / 사업장 보기
          — 합계맨앞 체크박스는 두지 않음(합계·소계는 항상 앞쪽(상단) 고정 배열)
  · 본문: 좌측 출고장 + 우측 내용(사업장·품목명·품목코드·출고수량)을 한 그리드(단일 표)로 표시
          — 맨 위 전체 합계 행, 출고장 블록마다 소계 행을 상단에 표시. 출고장 셀/소계행 클릭으로 개별 접기·펼치기
  · 하단 출고내역·재고(당월출고 이하 데모행)는 표시하지 않음
  · 데이터: /shipout/selectShipoutMst.do (단일 출고일자 활성배치) — 데시보드1과 동일 소스
--%>
<!DOCTYPE html>

<html>
<head>
<meta charset="UTF-8">
<title>납기현황표(데시보드2)</title>
<style>
  :root { --teal:#1f9b8e; --teal-dk:#178074; --bd:#dfe6e3; --bg:#f4f8f7; }
  * { box-sizing:border-box; }
  html, body { height:100%; }
  /* ★글꼴·기본 크기는 전 화면 공통 (2026-08-03) — 셸(logistics_demo2.jsp)의 .panel 주석 참고 */
  body { margin:0; padding:0; background:var(--bg); font-family:'맑은 고딕','Malgun Gothic',sans-serif; font-size:14px; color:#10161d; font-weight:700; }
  b, th, h2 { font-weight:900; }
  

  
  /* 화면(iframe) 높이를 세로로 꽉 채움 — 그리드가 남는 공간을 모두 차지(해상도 커져도 하단 빈공간 없음) */
  /* 아래 여백을 줄여 표를 하단까지 내린다 (2026-08-28 요청 「하단공간 조금 넓혀서」).
     이 화면은 iframe 이고 높이가 100vh 로 고정이라, 표가 쓸 수 있는 세로는
     <바깥 여백 + 카드 안쪽 여백>을 줄인 만큼만 늘어난다. 좌우·위 여백은 그대로. */
  .d2-wrap { padding:14px 11px 3px; height:100vh; display:flex; flex-direction:column; }
  .d2-head, .d2-topbar { flex:0 0 auto; }
  /* gap 10 → 8 (2026-08-28 「출고세부조회가 두줄로」 — 한 줄에 담기게 조금씩 줄임)
     ★justify-content : space-between → flex-start (2026-08-28 연속 지적의 결론) —
       남는 공간을 요소 <사이>에 두는 한 어딘가는 늘 구멍으로 보였다(①[전체]↔요약 ②요약↔업로드
       ③제목 옆 — 세 번 다 동그라미로 지적됨). 전부 왼쪽으로 붙이고 남는 공간은 줄 맨 오른쪽
       끝에만 둔다. 줄이 접혀도(출고세부조회) 각 줄이 왼쪽부터 차므로 가운데 구멍이 안 생긴다. */
  .d2-head { display:flex; align-items:center; justify-content:flex-start; gap:8px; flex-wrap:wrap; margin-bottom:14px; }
  .d2-head h2 { margin:0; font-size:20px; color:#1f2a37; }
  .d2-head .sub { font-size:13px; color:#37475a; margin-top:4px; }
  .d2-head .actions { display:flex; gap:6px; flex-wrap:wrap; align-items:center; flex:1 1 auto; }   /* flex:1 — [♻ 삭제 복구]를 줄 맨 오른쪽 끝으로 (2026-12-25) */
  /* 단추 좌우 여백 14 → 10 (2026-08-28 「출고세부조회가 두줄로」 — 한 줄 확보용, 이 줄만) */
  .d2-head .actions .btn-teal, .d2-head .actions .btn-line { padding:8px 10px; }
  .badge { display:inline-block; background:#e3f4ef; color:#137a6c; border:1px solid #b9e6dd; border-radius:11px; padding:1px 10px; font-size:11.5px; vertical-align:middle; }
  /* 목록의 매칭 사업장 알약 — 지정된 줄이 한눈에 보이게 */
  .d2-mtag { display:inline-block; background:#e3f4ef; color:#137a6c; border:1px solid #b9e6dd; border-radius:10px;
             padding:0 8px; font-size:11.5px; font-weight:700; max-width:100%; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; vertical-align:middle; }

  .btn-teal { background:var(--teal); color:#fff; border:none; border-radius:8px; padding:8px 14px; font-size:13px; cursor:pointer; font-weight:500; }
  .btn-teal:hover { background:var(--teal-dk); }
  .btn-line { background:#fff; color:#37475a; border:1px solid var(--bd); border-radius:8px; padding:8px 14px; font-size:13px; cursor:pointer; font-weight:500; }
  .btn-line:hover { background:#eef3f2; }

  /* 상단 조회바 + KPI (데시보드1 동일 스타일) */
  .d2-topbar { display:flex; align-items:center; justify-content:space-between; gap:14px; flex-wrap:wrap;
               background:#fff; border:1px solid var(--bd); border-left:4px solid var(--teal); border-radius:10px; padding:10px 16px; margin-bottom:14px; }
  /* ★조회조건 묶음(.tb-left)은 2026-08-28 요청으로 <제목줄(.d2-head)>로 올렸다 —
     그래서 규칙을 .d2-topbar 밑이 아니라 .tb-left 자체에 건다(어디에 놓이든 같은 모양). */
  .tb-left { display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
  /* 제목 · 조회조건 · 요약숫자는 왼쪽으로 모으고, 남는 자리는 <요약숫자 오른쪽>에 준다
     → 액션단추만 오른쪽 끝. (2026-08-28 「표시부분은 조금 좌측으로」 — 종전에는 남는 자리가
        조회조건 오른쪽에 몰려 요약숫자가 액션단추에 붙어 있었다) */
  /* ★요약숫자 좌우 틈은 <작게 고정> (2026-08-28 「1번,2번 공간 조금만 좁혀줘」) —
     남는 공간은 위 .d2-head 의 flex-start 가 줄 맨 오른쪽 끝으로 보낸다(요소 사이 구멍 금지).
     [이력] margin 18px → 35px 「우측을 살짝」 → auto/auto 「빈공간 축소」 → 제목 뒤 auto
     (「제목 옆 구멍」 지적으로 폐기) → 14px 고정 + flex-start(지금). 되살리기 전에 이 이력 확인. */
  .d2-head .tb-stats { margin-left:14px; margin-right:14px; gap:6px; }
  .tb-left label { font-size:13px; color:#37475a; }
  /* width 132px 명시 (2026-08-28 머리줄 한 줄 확보 — 기본폭이 화면마다 150px 안팎으로 넉넉했다) */
  .tb-left input[type=date] { height:34px; width:132px; border:1px solid #cfd9e2; border-radius:8px; padding:0 8px; font-size:13px; cursor:pointer; background:#fff; font-weight:400; }
  .tb-left input[type=date]:hover { border-color:var(--teal); }
  .tb-left .btn-teal, .tb-left .btn-line { padding:5px 10px; }  /* 14 → 10 (2026-08-28 한 줄 확보) */
  /* ★날짜칸은 자동조회하지 않는다 (2026-08-28 요청 「날짜 선택하면 자동검색인데 조회버튼 실행해야 되게」).
     자동조회를 끄면 <바꾼 날짜와 화면의 표가 다른> 시간이 생긴다 — 그 사실이 보여야 한다.
     그래서 날짜가 바뀌면 [조회]가 주황으로 깜박이고 옆에 안내가 뜬다. 조회하면 원래대로. */
  #d2BtnSearch.need { background:#e67e22; animation:d2NeedPulse 1.2s ease-out infinite; }
  #d2BtnSearch.need:hover { background:#d3701b; }
  @keyframes d2NeedPulse { 0%{ box-shadow:0 0 0 0 rgba(230,126,34,.55); } 70%{ box-shadow:0 0 0 9px rgba(230,126,34,0); } 100%{ box-shadow:0 0 0 0 rgba(230,126,34,0); } }
  #d2NeedMsg { display:none; font-size:12px; font-weight:700; color:#c0651a; white-space:nowrap; }
  .d2-info { font-size:12px; color:#6b7a89; flex:1 1 200px; min-width:160px; line-height:1.4; }
  .d2-srcbadge { display:inline-block; background:#eef3f2; color:#37475a; border:1px solid var(--bd); border-radius:11px; padding:1px 10px; font-size:11.5px; margin-right:6px; }
  .d2-srcbadge.up { background:#e3f4ef; color:#137a6c; border-color:#b9e6dd; }
  .tb-stats { display:flex; gap:8px; flex-wrap:wrap; }
  .tb-stats .st { background:var(--bg); border:1px solid var(--bd); border-radius:8px; padding:5px 14px; text-align:center; min-width:92px; }
  .tb-stats .st-l { display:block; font-size:11px; color:#6b7a89; }
  .tb-stats .st-v { display:block; font-size:18px; font-weight:800; color:#1f2a37; line-height:1.25; }

  /* 툴바 (데시보드1 공통) */
  /* 좌→우로 채우되 폭 부족 시 다음 줄로 내려감(데시보드1처럼). overflow:visible 이라야 드롭다운이 잘리지 않고 제자리에 뜸 */
  .d2-toolbar { display:flex; align-items:center; justify-content:flex-start; gap:8px; flex-wrap:wrap; overflow:visible; margin-bottom:12px; }
  .d2-toolbar .tl, .d2-toolbar .tr { display:flex; gap:6px; align-items:center; flex-wrap:nowrap; flex:0 0 auto; }
  /* 보기 탭 — 목록 / 가로표 (2026-08-28) */
  /* 보기 탭 — 2026-08-28 「표시 크게 / 기본선택표시」. 지금 어느 화면인지 한눈에 보여야 해서 크게+진하게. */
  .d2-vtab { display:inline-flex; border:1px solid var(--bd); border-radius:9px; overflow:hidden; margin-right:8px; }
  .d2-vtab .vt { border:0; background:#fff; color:#5a6b7a; font-size:15px; font-weight:800; padding:8px 22px; cursor:pointer; letter-spacing:-0.3px; }
  .d2-vtab .vt + .vt { border-left:1px solid var(--bd); }
  .d2-vtab .vt:hover { background:#eef3f2; }
  .d2-vtab .vt.on { background:#137a6c; color:#fff; box-shadow:inset 0 -3px 0 rgba(0,0,0,.18); }
  /* 제목줄 콤보가 길어지면 그 줄이 통째로 접혀 「엑셀 보기/출력」 단추가 아랫줄로 내려간다 — 폭을 묶어 막는다 */
  #d2OutBox { position:relative; display:inline-block; }
  #d2OutBtn { background:#eaf2fd; border-color:#a9c8ee; color:#1f5fa8; font-weight:700; }   /* 옆 단추와 살짝 구분 (2026-12-26) */
  #d2OutBtn:hover, #d2OutBtn[aria-expanded="true"] { background:#d6e6fa; }
  #d2OutMenu { display:none; position:absolute; left:0; top:calc(100% + 4px); z-index:9000; min-width:180px; padding:5px; background:#fff; border:1px solid var(--bd); border-radius:8px; box-shadow:0 8px 24px rgba(20,40,60,.18); }
  #d2OutMenu.on { display:block; }
  #d2OutMenu button { display:block; width:100%; padding:9px 12px; border:0; border-radius:6px; background:none; color:#37475a; font-size:13px; font-weight:600; text-align:left; white-space:nowrap; cursor:pointer; }
  #d2OutMenu button:hover, #d2OutMenu button:focus { background:#e6f4f1; color:#178074; outline:none; }
  .d2-head .actions select { max-width:150px; }
  /* 가로표 — 첫 칸(출고장)과 머리줄을 고정해 옆으로 밀어도 무엇의 값인지 보인다 */
  /* 글자 크기 (2026-08-28 「폰트 조금 크게」) — 표 13.5px / 품목 머리줄 12px.
     ★키우면 칸도 같이 넓혀야 한다 — 안 그러면 품목명이 더 잘게 접혀 머리줄만 높아진다. */
  table.d2-mx { border-collapse:separate; border-spacing:0; font-size:15px; }
  table.d2-mx th, table.d2-mx td { border:1px solid var(--bd); padding:5px 9px; white-space:nowrap; text-align:right; background:#fff; }
  table.d2-mx .cn { text-align:left; position:sticky; left:0; z-index:2; font-weight:600; }   /* ★폭은 아래 --mxcn 규칙이 단독으로 정한다 — 여기에 min-width 를 다시 쓰면 드래그가 안 먹는다(2026-09-02) */
  table.d2-mx thead th { position:sticky; top:0; z-index:3; background:#dfeaf5; color:#1f2a37; height:34px; }
  /* 「출고장 / 품목」 모서리칸 · 사업장 머리줄은 표에서 길잡이라 본문보다 크게(2026-08-28) */
  table.d2-mx thead th.cn { z-index:4; background:#dfeaf5; font-size:17px; font-weight:800; }
  table.d2-mx thead th.it { top:34px; background:#eef4fa; font-weight:600; white-space:normal;
                            min-width:104px; max-width:140px; line-height:1.35; font-size:12px; padding:6px 6px; word-break:break-all; }   /* 2026-09-03 「여기도 동일하게 좁게」 132→104px (월별 출고현황과 같은 비율) */
  table.d2-mx thead th.it .nm { color:#5a6b7a; font-weight:400; }
  table.d2-mx td.none { background:#f1f3f5; }
  /* ★출고장 줄 높이를 못박는다 — 접었다 폈다 해도 위아래 간격이 그대로여야 눈이 줄을 안 놓친다(2026-08-28) */
  table.d2-mx tbody td { height:29px; box-sizing:border-box; }
  /* 사업장 머리칸 = 접기 손잡이 */
  /* ★사업장 병합 머리칸 진하게 + 사업장 경계 구분선 (2026-08-28 요청 「사업장 구분선 및 진하게」) —
       연한 파랑에 경계선이 옅어 어느 품목이 어느 사업장 것인지 줄을 세로로 따라가기 어려웠다.
       .gs = 각 사업장의 첫 칸(머리줄·품목줄·본문·합계·현재고까지) — 굵은 세로선으로 경계를 내려 긋는다. */
  table.d2-mx thead th.bz { cursor:pointer; user-select:none; font-size:16px; font-weight:900; letter-spacing:-0.2px; padding:6px 9px;
                            background:#5a7a9a; color:#fff; }
  table.d2-mx thead th.bz:hover { background:#49688a; }
  table.d2-mx th.gs, table.d2-mx td.gs { border-left:2px solid #5a7a9a; }
  /* ★접힌 사업장 (2026-08-28 「엑셀처럼 헤더 축소/확대」) — 접혀 있다는 것이 색으로 바로 보이게.
     .fd = 머리칸·합계 머리줄 / .fdv = 그 아래 값 칸(호박색 = 여러 품목을 더한 값이라는 표시) */
  table.d2-mx thead th.bz.fd { background:#7a6a3f; }
  table.d2-mx thead th.bz.fd:hover { background:#655736; }
  table.d2-mx thead th.bz .fn { font-size:12.5px; font-weight:700; color:#e8dfc4; }
  table.d2-mx thead th.it.fd { background:#f6efd9; color:#6b5a20; font-weight:800; cursor:pointer; }
  table.d2-mx thead th.it.fd:hover { background:#efe4c4; }
  table.d2-mx td.fdv { background:#fdf8ec; font-weight:800; }
  table.d2-mx tr.grp td.fdv { background:#0f6c60; }
  table.d2-mx tr.sum td.fdv { background:#efe9dc; }
  table.d2-mx tr.zc  td.fdv { background:#dde9d2; }
  table.d2-mx tr.stk td.fdv { background:#fbeedd; }
  /* 숨긴 사업장 되살리기 줄 — 가로로 밀어도 따라오게 sticky left:0 (2026-08-28 「숨김/펼치기」) */
  .d2-mxhide { position:sticky; left:0; width:max-content; max-width:100%; margin:0 0 8px; padding:7px 10px;
               background:#fff7e6; border:1px solid #f0d9a8; border-radius:8px; font-size:13px; color:#7a5a12;
               display:flex; align-items:center; gap:6px; flex-wrap:wrap; }
  .d2-mxhide .wn { color:#a1741c; font-size:12.5px; }
  .d2-mxhide .hc { border:1px solid #e0c48a; background:#fff; color:#7a5a12; border-radius:14px; padding:3px 11px; font-size:12.5px; font-weight:700; cursor:pointer; }
  .d2-mxhide .hc:hover { background:#fdf1d8; }
  .d2-mxhide .hall { border:1px solid var(--bd); background:#fff; color:#137a6c; border-radius:8px; padding:3px 11px; font-size:12.5px; font-weight:700; cursor:pointer; }
  .d2-mxhide .hall:hover { background:#eef3f2; }
  /* 눌러서 접는 줄(2026-08-28) — 고정칸(cn·합계·품목수)은 제 배경을 따로 갖고 있어 함께 지정해야
     줄 전체가 같이 어두워진다(안 그러면 가운데 칸만 색이 바뀌어 줄이 갈라져 보인다). */
  table.d2-mx tr.grp { cursor:pointer; }
  table.d2-mx tr.grp:hover td,
  table.d2-mx tr.grp:hover td.cn, table.d2-mx tr.grp:hover td.rtot, table.d2-mx tr.grp:hover td.rcnt { background:#0e6659; }
  table.d2-mx tr.grp td { background:#137a6c; color:#fff; font-weight:700; }
  table.d2-mx tr.grp td.none { background:#0e6659; }
  table.d2-mx tr.grp td.cn { background:#137a6c; }
  table.d2-mx tr.grp .sub { font-weight:400; color:#cdeee8; font-size:13px; }
  table.d2-mx td.cn.zn { padding-left:20px; font-weight:400; }
  /* ★낱알(출고장) 수량 — 이름 바로 옆(2026-09-02 「개별숫자 표시」). 목록 보기 td.zone .z-qty 와 같은 모양 */
  table.d2-mx td.cn .z-qty { margin-left:7px; font-weight:800; font-size:14.5px; }
  table.d2-mx td.cn.zn.zpick { cursor:pointer; }               /* 체크가 켜져 있을 때만 누를 수 있음을 커서로 */
  table.d2-mx td.cn.zn.zpick:hover { background:#eef7f4; }
  .mxfull { color:#9aa7b3; font-weight:400; font-size:.86em; } /* 병기(전체값) — 옅게 */
  th.cn .mxzchk { display:block; margin-top:6px; font-size:12px; font-weight:600; color:#37475a; cursor:pointer; user-select:none; }
  th.cn .mxzchk input { vertical-align:-2px; margin-right:3px; }
  /* 출고장 선택 필터 중인 줄 강조 (2026-08-30) */
  table.d2-mx tr.zsel td { background:#fff8e1; }
  table.d2-mx tr.zsel td.cn { background:#fdf3cd; font-weight:800; }
  table.d2-mx tr.zsel td.rtot { background:#fbeebb; }
  table.d2-mx td.rtot { background:#fff2cc; font-weight:700; }
  table.d2-mx td.rcnt { background:#e2efda; font-weight:700; }
  table.d2-mx th.rtot { background:#fbe9bd; }
  table.d2-mx th.rcnt { background:#d5e8c6; }
  table.d2-mx tr.sum td { background:#f2f2f2; font-weight:700; }
  /* 배송·직송 합계 두 줄(2026-09-10 「화면 가로표에도 배송·직송 두 줄로」) — 엑셀(sumD/sumJ)과 같은 색. 고정칸(cn)도 불투명하게 */
  table.d2-mx tr.sumd td, table.d2-mx tr.sumd td.cn { background:#e8f1fb; font-weight:700; color:#20415a; }
  table.d2-mx tr.sumj td, table.d2-mx tr.sumj td.cn { background:#fdebd3; font-weight:700; color:#a04a00; }
  table.d2-mx tr.sumd td.fdv { background:#dbe7f5; }  table.d2-mx tr.sumj td.fdv { background:#f6dfc0; }
  table.d2-mx tr.zc td { background:#e2efda; font-weight:700; color:#375623; }
  /* 센터 소계(csub) — 가로표 판. ★색·글자 = 목록의 묶음 합계(gsub)와 동일 톤(2026-08-30 요청) · 고정칸 배경 불투명 필수 */
  table.d2-mx tr.csub td { background:#c3e2d8; color:#0b5246; font-weight:800; font-size:14.5px; }
  table.d2-mx tr.csub td.cn { background:#aed8ca; padding-left:22px; }
  table.d2-mx tr.csub td.rtot { background:#c3e2d8; }
  table.d2-mx tr.csub td.none { background:#c3e2d8; }
  /* 입고장 소계(isub) — 가로표 판. ★시작 위치·글자 크기 = csub 와 동일(2026-09-02), 바탕색만 옅게 */
  table.d2-mx tr.isub td { background:#dcefe7; color:#12695a; font-weight:800; font-size:14.5px; }
  table.d2-mx tr.isub td.cn { background:#cbe6dc; padding-left:22px; }
  table.d2-mx tr.isub td.rtot { background:#dcefe7; }
  table.d2-mx tr.isub td.none { background:#dcefe7; }
  /* 「직송」 단어만 빨간 글씨 (2026-08-30 최종 — 라벨 전체 빨강에서 축소) */
  table.d2-tb .jkw, table.d2-mx .jkw { color:#c0392b; font-weight:800; }
  /* 통상 출고장과 다름 (2026-09-16) — ⚠빨강 = 처음 가는 곳 / △주황 = 드물게 가는 곳. 옆에 <늘 가던 곳>을 적는다 */
  table.d2-tb .zodd { display:inline-block; margin-left:5px; padding:0 5px; border-radius:9px; font-size:11px; font-weight:800;
      background:#fdecea; color:#c0392b; border:1px solid #f5c6c0; cursor:help; white-space:nowrap; }
  table.d2-tb .zodd.rare { background:#fff4e5; color:#8a4b12; border-color:#f1d9b5; }
  /* 진청록 묶음 머리줄(tr.grp) 위에서는 진빨강이 안 보인다(2026-08-30 지적) → 밝은 살구빛 빨강 */
  table.d2-mx tr.grp .jkw, table.d2-tb tr.grp .jkw { color:#ffb4a2; }
  /* 검정 바탕(전체 합계 줄)에서도 마찬가지 — 진빨강은 안 읽힌다(2026-08-31) */
  table.d2-tb tr.tot .jkw { color:#ff9e8a; }
  table.d2-mx tr.stk td { background:#fff4e6; font-weight:700; color:#137a6c; }
  table.d2-mx tr.stk td.neg { color:#c0392b; }
  /* ★고정칸(출고장·합계·품목수)의 바탕은 반드시 <불투명한 색>이어야 한다.
       background:inherit 은 tr 에 색이 없어 결국 투명 → 옆으로 밀면 스크롤되는 칸이 고정칸 <뒤로 비쳐>
       「합계 1 209 179」처럼 없는 숫자가 겹쳐 보인다(2026-08-28 지적). 색을 직접 박는다. */
  table.d2-mx tr.sum td.cn { background:#f2f2f2; }
  table.d2-mx tr.zc  td.cn { background:#e2efda; }
  table.d2-mx tr.stk td.cn { background:#fff4e6; }

  /* ★합계·품목수를 「출고장」 바로 뒤로 옮기고 같이 얼린다(2026-08-28 요청) — 옆으로 끝까지 밀어도 총량이 보인다.
     ★sticky 의 left 값은 앞칸 폭의 <합>이라 폭을 못박아야 한다. .cn 300(2026-08-30 「출고장 늘려줘」 — 배송·직송 나눔 라벨이 길어졌다) → 합계 300.
       폭을 바꾸면 left 도 같이 고쳐야 한다(안 그러면 칸이 겹치거나 틈이 생긴다). */
  /* 폭 이력 : 합계 86 → 108 → **84** · 품목수 78 → 96 → **72** · 출고장 300 → **360**
     (2026-09-02 「1번 늘리고 2번 줄이고」 — 합계 3단 라벨 `오산물류센터 합계 (배송 9 · 직송 6)` 이 길어져
      출고장 칸에서 잘렸고, 반대로 합계·품목수는 세 자리 숫자에 견줘 자리가 남았다).
     ⚠★left 값은 앞칸 폭의 <합>이다 — 합계 left=360(.cn), 품목수 left=360+84=444. **폭을 또 바꾸면 여기도 함께 고칠 것**
       (안 그러면 칸이 겹치거나 틈이 생긴다). */
  /* ★출고장 칸 폭은 <CSS 변수 --mxcn> 하나로 묶는다 (2026-09-02 「조금 줄이고 헤더 조절되게」) —
       종전엔 폭과 sticky left 를 px 로 따로 적어 한쪽만 고치면 칸이 겹쳤다. 이제 --mxcn 만 바꾸면 left 가 따라온다.
       드래그로 바꾼 값은 localStorage(konetMxCnW)에 남아 다음에 들어와도 그대로. */
  /* ⚠기본값은 var() 의 <폴백>으로만 준다 — `table.d2-mx{--mxcn:330px}` 처럼 표에 직접 정의하면
       JS 가 :root 에 넣는 값보다 표 쪽이 가까워 이겨서 드래그가 안 먹는다(2026-09-02 실수해서 고침). */
  table.d2-mx .cn   { width:var(--mxcn,330px); min-width:var(--mxcn,330px); max-width:var(--mxcn,330px); box-sizing:border-box; }
  table.d2-mx .rtot { position:sticky; left:var(--mxcn,330px); z-index:2; width:84px; min-width:84px; max-width:84px; box-sizing:border-box; }
  table.d2-mx .rcnt { position:sticky; left:calc(var(--mxcn,330px) + 84px); z-index:2; width:72px; min-width:72px; max-width:72px; box-sizing:border-box; }
  /* 머리칸 오른쪽 경계 손잡이 — 끌어서 출고장 칸 폭 조절 */
  table.d2-mx thead th.cn { position:sticky; }
  table.d2-mx thead th.cn .mx-rz { position:absolute; top:0; right:0; width:8px; height:100%; cursor:col-resize; z-index:6; }
  table.d2-mx thead th.cn .mx-rz:hover { background:rgba(255,255,255,.35); }
  /* 글자도 한 단계 크게 — 이 두 칸이 표에서 가장 먼저 읽는 숫자다 */
  table.d2-mx td.rtot, table.d2-mx td.rcnt { font-size:16.5px; font-weight:800; }
  table.d2-mx thead th.rtot, table.d2-mx thead th.rcnt { font-size:15px; font-weight:800; }
  table.d2-mx thead th.rtot, table.d2-mx thead th.rcnt { z-index:4; }
  /* 줄 종류별 바탕색을 되살린다 — 안 넣으면 노랑/연두가 묶음줄·합계줄을 덮어쓴다 */
  table.d2-mx tr.grp td.rtot, table.d2-mx tr.grp td.rcnt { background:#137a6c; color:#fff; }
  table.d2-mx tr.sum td.rtot, table.d2-mx tr.sum td.rcnt { background:#f2f2f2; }
  table.d2-mx tr.zc  td.rtot, table.d2-mx tr.zc  td.rcnt { background:#e2efda; color:#375623; }
  table.d2-mx tr.stk td.rtot, table.d2-mx tr.stk td.rcnt { background:#fff4e6; }
  .d2-toolbar .tm { margin:0; flex:0 0 auto; }
  /* ★[2026-08-21] 화면 배율(가－/가＋)로 유효 폭이 줄면 우측 덩어리(출고장 접기~사업장 보기)가
     통째로 다음 줄로 떨어졌다(90% 실측 신고 「표시부분 밑으로 밀림」).
     ⚠flex-shrink 로는 못 막는다 — flex-wrap 컨테이너는 **줄이기 전에 줄바꿈부터** 한다(실측).
     ⇒ **컨테이너 쿼리** : 카드 폭이 좁아지면 검색칸·셀렉트·간격을 명시적으로 좁혀 한 줄을 지킨다.
       (배율은 CSS px 폭을 바꾸므로 컨테이너 쿼리가 정확히 따라간다. 90%≈1560 · 100%≈1400 근방이 목표,
        그보다 더 좁으면 종전대로 줄바꿈 — 110%↑ 배율에서는 어쩔 수 없다.)
       ⚠overflow-x:auto 로 풀면 안 된다 — 대표출고장·그룹순서 드롭다운(.dc-pop)이 잘린다. */
  #d2Card{ container-type:inline-size; }
  /* 상단 접기 — 2026-08-21 도구줄만 → 2026-08-28 '조회바+도구줄 통째로'(제목줄 .d2-head 까지)
       → ★같은 날 최종 「조회조건접기에서 해당라인의 제외」(제목줄에 밑줄+동그라미 스크린샷) :
         제목줄(.d2-head = 출고일자·조회·당일/당월/전체·요약숫자·엑셀 업로드/출력 단추)은 <접지 않는다>.
         접으면 조회·엑셀 업로드까지 사라져 매번 펼쳤다 접어야 했다 — 접는 것은 도구줄(.d2-toolbar)
         + 안내줄(.d2-topbar)만. (한때 body.tb-fold .d2-head{display:none} 이 여기 있었다 — 되살리자는
         얘기가 나오면 이 이력부터 확인할 것.)
     ★단추는 제목줄(#d2TbFoldBtn, 아래) + 셸(logistics_demo2.jsp) 맨 위 <자주 쓰는 메뉴> 줄의 [조회조건 접기].
       2026-08-28: 제목줄 오른쪽 끝에 두었더니 폭이 좁은 창에서 화면 밖으로 잘려 못 눌렀다.
       접기 자체는 여기 d2TbFold 가 하고, 셸 단추가 iframe 의 그 함수를 부른다.
     ⚠.d2-topbar 는 #d2Card 의 형제(.d2-wrap 직속)라 카드 클래스로는 못 잡는다 → body 에도 같은 클래스를 건다. */
  /* 2026-12-26 접기·펼치기 단추(#d2TbFoldBtn) — 도구줄 오른쪽 끝에 두었다가 같은 날 제목줄 맨 뒤([출고자료복구] 오른쪽)로 옮겼다. 제목줄은 접히지 않으므로 접어도 늘 보인다.
     셸의 [조회조건 접기]와 같은 d2TbFold 를 불러 두 단추의 상태가 늘 같다. */
  #d2Card.tb-fold .d2-toolbar{ display:none; }
  #d2TbFoldBtn{ min-width:92px; text-align:center; background:#e8f5f2; border-color:#a9d8cd; color:#137a6c; font-weight:700; white-space:nowrap; }
  #d2TbFoldBtn:hover{ background:#d7ede8; }
  body.tb-fold .d2-topbar{ display:none !important; }
  /* 제목줄에 얹힌 요약숫자는 조금 좁게 — 제목+조회조건+요약+액션단추가 한 줄에 들어가야 한다.
     (1870px 실측: 제목 202 + 조회조건 647 + 요약 412 + 액션 567 = 여유가 거의 없다) */
  .d2-head .tb-stats .st { min-width:56px; padding:4px 9px; }  /* 64/12 → 56/9 (2026-08-28 「두줄로 생겨서」 한 줄 확보) */
  .d2-head .tb-stats .st-v { font-size:17px; }
  /* [이력] 2026-08-28 「해당 라벨 삭제」로 라벨을 감췄다가 「내용표시 없어짐」으로 <되살렸다> —
     숫자만 남으니 90/219/12/79 가 무엇인지 알 수 없었다. 대신 글자를 조금 줄여 한 줄을 지킨다. */
  .d2-head .tb-stats .st-l { font-size:10.5px; }
  @container (max-width:1660px){
    .d2-toolbar input[type=text]{ width:100px; }
  }
  @container (max-width:1480px){
    .d2-toolbar{ gap:6px; }
    .d2-toolbar .tl, .d2-toolbar .tr{ gap:4px; }
    .d2-toolbar input[type=text]{ width:76px; }
    .d2-toolbar select{ max-width:110px; }
    .d2-toolbar .sep{ padding-left:5px; gap:4px; }
    .d2-toolbar .btn-teal, .d2-toolbar .btn-line{ padding:5px 8px; }
  }
  .d2-toolbar > * { flex:0 0 auto; }
  /* 대표출고장(물류센터) 다중선택 콤보 — 드롭다운 체크박스(하나 이상 선택 조회) */
  .d2-toolbar .tm { position:relative; display:flex; align-items:center; }
  #d2DcBtn { min-width:150px; display:flex; align-items:center; justify-content:space-between; gap:6px; text-align:left; }
  #d2DcBtn .arr { margin-left:auto; flex:0 0 auto; color:#178074; }
  .dc-pop { display:none; position:absolute; top:38px; left:0; z-index:60; background:#fff; border:1px solid var(--bd);
            border-radius:8px; box-shadow:0 6px 18px rgba(31,42,55,.18); padding:8px 6px; min-width:220px; max-height:320px; overflow-y:auto; }
  .dc-pop.open { display:block; }
  .dc-pop label { display:flex; align-items:center; gap:7px; padding:6px 10px; font-size:12.5px; color:#37475a; cursor:pointer; border-radius:6px; }
  .dc-pop label:hover { background:#eef3f2; }
  .dc-pop label.all { color:#178074; border-bottom:1px dashed var(--bd); border-radius:6px 6px 0 0; margin-bottom:4px; }
  .dc-pop label.on { color:#0e6657; background:#e3f4ef; }
  .dc-pop label.kid { padding-left:26px; font-size:12px; }   /* 묶음 하위 개별 출고장 (2026-08-02) */
  .d2-toolbar label { font-size:13px; color:#37475a; font-weight:700; }
  .d2-toolbar input[type=text] { height:32px; border:1px solid #cfd9e2; border-radius:8px; padding:0 8px; font-size:13px; width:130px; font-weight:400; }
  .d2-toolbar select { height:32px; border:1px solid var(--bd); border-radius:6px; padding:0 8px; font-size:13px; font-weight:700; max-width:150px; }
  .d2-toolbar .btn-teal, .d2-toolbar .btn-line { padding:5px 11px; font-size:13px; }
  .d2-toolbar .zoomlbl { min-width:42px; text-align:center; font-size:13px; color:var(--teal-dk); font-weight:700; }
  .d2-toolbar .sep { padding-left:8px; margin-left:2px; border-left:1px solid var(--bd); display:inline-flex; gap:6px; align-items:center; }
  /* 접기/펼치기 라벨 길이가 달라도 폭 고정 — 줄바꿈 위치가 밀려 버튼이 이동하는 현상 방지 */
  #d2BtnZoneToggle { min-width:112px; text-align:center; }
  

  /* 본문: 출고장 + 내용 한 그리드 — 남는 세로 공간을 모두 차지(flex 채움) */
  .card { background:#fff; border:1px solid var(--bd); border-radius:10px; padding:12px 10px 5px; flex:1 1 auto; display:flex; flex-direction:column; min-height:0; }
  .card .d2-toolbar { flex:0 0 auto; }
  .card.d2-full { position:fixed; inset:0; z-index:999; border-radius:0; overflow:auto; }
  .card.d2-full .d2-scroll { flex:1 1 auto; }
  /* 그리드 스크롤 영역 = 남는 높이 전부. 데이터가 적으면 표가 그만큼만 차지(하단 빈공간은 카드 배경으로 채워짐) */
  .d2-scroll { flex:1 1 auto; min-height:0; overflow-y:auto; overflow-x:hidden; border:1px solid var(--bd); border-radius:8px; }
  /* 맨 아래 «끝» 표시 (2026-12-26 「제일 하단으로 갔을 때 끝인지 표시가 없어서」) — 마지막 줄 바로 뒤에 붙는다. 자료가 없을 때는 안 나온다 */
  .d2-scroll:has(tbody tr):not(:has(.d2-empty))::after { content:"— 목록 끝 —"; display:block; position:sticky; left:0; margin:0; padding:9px 0 11px; text-align:center;
    font-size:13px; font-weight:700; letter-spacing:.04em; color:#1c3d6e; background:#eaf2fc; border-top:2px solid #3b86d9; }
  /* 그리드 글자체 — 기준 13px, 그룹 12.5px, 출고장명 weight 600. table-layout:fixed = 컬럼폭 드래그 조절 */
  table.d2-tb { width:100%; border-collapse:separate; border-spacing:0; font-size:13px; table-layout:fixed; }
  table.d2-tb th, table.d2-tb td { border-bottom:1px solid var(--bd); border-right:1px solid var(--bd); padding:6px 8px; text-align:center; background:#fff; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  /* 헤더 열너비 조절 핸들 */
  table.d2-tb thead th { position:sticky; }
  .col-rz { position:absolute; top:0; right:0; width:8px; height:100%; cursor:col-resize; z-index:4; }
  .col-rz:hover { background:rgba(255,255,255,.5); }
  table.d2-tb th:first-child, table.d2-tb td:first-child { border-left:none; }
  <%-- ★[2026-08-28 요청 「스크롤시 글자 보이고 헤더 진하게」] 머리글을 다시 **진한 청록 + 흰 글자** 로.
       (2026-08-20 에 연한 청록으로 바꿨던 것을 이 화면만 사용자 요청으로 되돌림 — 이력 확인 후 손댈 것.)
       ★height:30px 로 못박는다 — 아래 tr.tot(전체 합계)가 top:30px 에 고정인데, 공통 밀도 CSS
       (konet-ui-fix §3)가 머리글 padding 을 줄여 실제 높이가 30px 미만이 되면서 **그 틈으로
       스크롤되는 자료 글자가 비쳐 보였다**(「스크롤시 글자 보이고」의 원인). 높이를 30 으로 맞추고
       tot 를 29px(1px 겹침)에 붙여 배율(zoom) 반올림 실틈까지 막는다 — 그래서 z-index 는 tot(3)보다
       높은 4 (겹친 1px 을 머리글이 덮는다). --%>
  <%-- 글자 12.5 → 14px (2026-08-28 요청 「헤더 글자 조금더 크게」) — 고정 높이 30px 안에 여유 있다. --%>
  table.d2-tb thead th { position:sticky; top:0; z-index:4; height:30px; background:#3b86d9; color:#fff; font-weight:800; font-size:14px; letter-spacing:.02em; border-bottom:1px solid #2a6db8; }   /* 진청록 → 파랑 #3b86d9 (2026-12-17 「표시부분도」 — 물류센터 묶음 줄과 같은 색) */
  table.d2-tb td.txt-l { text-align:left; }
  table.d2-tb td.num { text-align:right; font-variant-numeric:tabular-nums; }  /* [2026-08-20] 콘셉 : 세로로 자릿수가 맞아 눈으로 검산된다 */
  /* 「적정」 칸 발주 배지 (2026-10-22 사용자 「발주한 품목은 V 색을 다르게 · ㅁ 에 발주 수량·날짜(마우스 올리면)」) — 📦수량. 날짜·발주번호는 title 로 */
  #d2CutTip { display:none; position:fixed; z-index:9000; max-width:560px; padding:4px 8px; border:1px solid #8f9aa5; border-radius:4px; background:#fff; color:#111; font-size:13px; font-weight:500; line-height:1.45; box-shadow:0 2px 6px rgba(0,0,0,.16); pointer-events:none; }
  table.d2-tb td.num.tight { padding-left:3px; padding-right:5px; }   /* 적정·현재고 — 100% 에서 안 잘리게 좌우 여백만 줄임 (2026-12-26) */
  table.d2-tb td.num .d2po { display:inline-block; margin-left:4px; padding:0 4px; border-radius:4px; background:#1e7a46; color:#fff; font-size:10.5px; font-weight:800; line-height:15px; vertical-align:1px; cursor:help; white-space:nowrap; }
  /* 출고장 셀(좌측 rowspan) — 데시보드1의 td.stick 속성(#f4f8f7 / teal / weight 600) + 클릭으로 접기/펼치기 */
  table.d2-tb td.zone { background:#f4f8f7; color:#178074; font-weight:600; text-align:left; vertical-align:top; position:sticky; left:0; z-index:2; cursor:pointer; }
  /* ★낱알(출고장) 수량 — 이름 바로 옆(2026-09-02 「낱개에도 숫자」). 합계 줄의 (배송 X · 직송 Y) 와 같은 자리·같은 굵기 */
  table.d2-tb td.zone .z-qty { margin-left:7px; font-weight:800; font-size:14.5px; }
  table.d2-tb td.zone:hover { background:#eef3f2; }
  table.d2-tb td.zone .zcaret { display:inline-block; width:12px; color:#1f9b8e; font-size:10px; }
  /* 납기일자 — 출고장명 아래 줄에 표시 (한 줄 표기 시 잘리는 문제 방지) */
  table.d2-tb td.zone .z-dlv { display:block; color:#c47f17; font-weight:700; font-size:11.5px; margin-left:14px; margin-top:2px; }
  /* 출고장명 옆 물류센터코드 — 괄호 표기(예: 광주물류센터 출고장 (E400)) */
  table.d2-tb td.zone .z-dc { color:#5b6b7a; font-weight:600; font-size:inherit; margin-left:4px; }
  /* 출고장 헤더 삭제 아이콘 — 기본 숨김, Ctrl+Del 로 토글(body.d2-del-on) */
  table.d2-tb td.zone .z-del { display:none; margin-left:8px; cursor:pointer; font-size:12px; opacity:.7; vertical-align:1px; }
  body.d2-del-on table.d2-tb td.zone .z-del { display:inline-block; }
  table.d2-tb td.zone .z-del:hover { opacity:1; transform:scale(1.15); }
  /* 선택 출고장 관리 (2026-12-25) — 출고장 칸에 마우스를 두고(또는 누르고) Ctrl+D → 그 칸에만 [⚙ 변경·삭제] 단추 */
  table.d2-tb td.zone.zsel { box-shadow: inset 0 0 0 2px #e67e22; }
  table.d2-tb td.zone .z-chk { width:15px !important; height:15px !important; margin:0 16px 0 2px !important; vertical-align:-2px; cursor:pointer; accent-color:#e67e22; flex:none; position:relative; z-index:1; }
  /* [📝 출고자료변경] — 체크한 출고장 칸에만 보인다 (2026-12-25) */
  #d2MngBtn { margin-left:auto; font-weight:700; }   /* 늘 보이고, 출고장을 체크해야 눌린다 (2026-12-26) */
  #d2MngBtn:disabled, #d2MngBtn:disabled:hover { background:#f3f5f5; border-color:#d5dcda; color:#a3adaa; cursor:not-allowed; }
  #d2MngBtn.on { border-color:#e67e22; color:#b9560b; }
  #d2MngBtn.on:hover { background:#e67e22; color:#fff; }
  #d2MngLogTb { width:100%; border-collapse:collapse; font-size:12.5px; }
  #d2MngLogTb th { background:#f2f7f5; color:#125a4e; font-weight:700; padding:5px 6px; border:1px solid #d5dfdc; white-space:nowrap; position:sticky; top:0; }
  #d2MngLogTb td { padding:4px 6px; border:1px solid #e3e9e7; text-align:center; white-space:nowrap; }
  #d2MngLogTb .tg { display:inline-block; padding:1px 8px; border-radius:10px; font-size:11.5px; font-weight:800; }
  #d2MngLogTb .tgS { background:#e3ecfb; color:#1f4fa3; } #d2MngLogTb .tgD { background:#f8d7d3; color:#a5281c; } #d2MngLogTb .tgR { background:#dff3ea; color:#0f6b4e; }
  #d2MngTb { width:100%; border-collapse:collapse; font-size:13px; }
  #d2MngTb th { background:#eaf2f0; color:#125a4e; font-weight:700; padding:6px 6px; border:1px solid #d5dfdc; white-space:nowrap; position:sticky; top:0; }
  #d2MngTb td { padding:5px 6px; border:1px solid #e3e9e7; text-align:center; white-space:nowrap; }
  #d2MngTb td.r { text-align:right; font-variant-numeric:tabular-nums; }
  #d2MngTb tr.stD td { background:#fdf1f0; color:#8a3a32; }
  #d2MngTb tr.stN td { background:#f6f7f8; color:#8b96a1; }
  #d2MngTb .tg { display:inline-block; padding:1px 8px; border-radius:10px; font-size:11.5px; font-weight:800; }
  #d2MngTb .tgY { background:#dff3ea; color:#0f6b4e; } #d2MngTb .tgD { background:#f8d7d3; color:#a5281c; } #d2MngTb .tgN { background:#e6e9ec; color:#6b7783; }
  #d2MngTb button { height:27px; padding:0 9px; border:1px solid #c5d0cc; border-radius:6px; background:#fff; font-size:12px; font-weight:700; cursor:pointer; margin:0 2px; white-space:nowrap; }
  #d2MngTb button.red { color:#c0392b; border-color:#e5b5af; } #d2MngTb button.grn { color:#0f6b4e; border-color:#a9d6c4; }
  #d2MngTb button.fill { background:#137a6c; color:#fff; border-color:#137a6c; }
  #d2MngTb input[type=date] { height:27px; border:1px solid #c5d0cc; border-radius:6px; padding:0 6px; font-size:12.5px; font-weight:700; }

  /* ── 차수(배치)별 수량 컬럼 — 메인 그리드(이력조회와 동일 표기) ── */
  /* 좁은 칸 머리글이 「본사…」로 잘렸다 (2026-12-17 사용자 그림 「해상도 키우면 헤더 본사... 현상」) — 좁은 칸은 글자를 조금 줄이고 좌우 여백을 없애고 … 대신 그대로 보인다 */
  table.d2-tb thead th[data-ck="no"], table.d2-tb thead th[data-ck="safe"], table.d2-tb thead th[data-ck="stock"],
  table.d2-tb thead th[data-ck="hqsafe"], table.d2-tb thead th[data-ck="hqstock"] { font-size:12px; letter-spacing:-.04em; padding-left:1px; padding-right:1px; text-overflow:clip; }
  table.d2-tb thead th[data-ck="no"], table.d2-tb thead th[data-ck="safe"], table.d2-tb thead th[data-ck="stock"] { font-size:14px; }   /* 12 → 14px, 옆 머리글과 같은 크기 (2026-12-26 「표시 한단계 크게」) */
  table.d2-tb th.bcol { line-height:1.15; }
  table.d2-tb th.bcol .hb-dt { display:block; font-size:10px; color:#8fa6b6; font-weight:700; margin-top:2px; }
  table.d2-tb th.bcol .cur { display:inline-block; background:var(--teal-dk); color:#fff; border-radius:9px; padding:0 6px; font-size:9.5px; margin-left:3px; vertical-align:1px; }
  table.d2-tb td.hc { text-align:right; font-weight:800; }
  table.d2-tb td.hc-none { color:#c3ccd3; font-weight:600; }
  table.d2-tb td.hc-first { color:#1f2a37; }
  table.d2-tb td.hc-same { color:#37475a; }
  table.d2-tb td.hc-new  { color:#137a6c; background:#eafaf5; }
  table.d2-tb td.hc-new b { color:#0d5f54; }
  table.d2-tb td.hc-up   { color:#1663c7; background:#eef4fd; }
  table.d2-tb td.hc-dn   { color:#c0392b; background:#fdeeec; }
  table.d2-tb td.hc-del  { color:#9aa7b3; background:#f2f4f6; text-decoration:line-through; }
  /* 변동사항 그룹 헤더 — 2차전~N차전을 하나로 묶어 표시(세부 차수는 소계행에서 확인) */
  table.d2-tb th.bcol-chg { background:#3b86d9; color:#fff;   /* #20415a → 다른 머리글과 같은 파랑 (2026-12-17 「변동사항도 기존 헤더와 같은 색으로」) */ font-size:14px; letter-spacing:2px; }  <%-- 12→14px — 머리글 글자 키움(2026-08-28)과 보조 맞춤 --%>
  /* 소계행: 각 출고장 '자기 차수' 라벨+시각+소계수량 (출고장마다 다른 차수를 자기 열에 표기) */
  table.d2-tb td.bcell-h { line-height:1.2; padding:2px 4px; background:#f4f8f7; text-align:right; }
  table.d2-tb td.bcell-h .bh-lab { display:block; font-size:10px; font-weight:800; color:#137a6c; }
  table.d2-tb td.bcell-h .bh-dt  { display:block; font-size:9px; font-weight:700; color:#8fa6b6; }
  table.d2-tb td.bcell-h .bh-sum { display:block; font-size:15px; font-weight:900; color:#1f2a37; }

  
  /* 전체 합계(맨 위) — 데시보드1 tr.ztot 속성.
     ★top:29px = 머리글(높이 30 고정, 위 thead th 주석)과 1px 겹침 — 배율 반올림 실틈으로
       자료 글자가 비치지 않게. 겹친 1px 은 z-index 4 인 머리글이 덮는다. */
  table.d2-tb tr.tot td { background:#1c3d6e; color:#fff; font-weight:700; border-bottom:2px solid #142e55;   /* #2f3b4a → 남색 #1c3d6e (2026-12-26 「하늘색과 대비·조화되는 색」 — 머리글 #3b86d9 와 같은 파랑 계열의 짙은 색) · #11161d → #2f3b4a (2026-12-17 「검은 부분 살짝 연하게」) */ font-size:14.5px;   /* 13 → 14.5px (2026-12-17 「검은 부분 글자 폰트 조금 크게」) */
                          height:34px;   /* 줄을 조금 크게 (2026-08-28 요청 「검은 전체출고장 합계폭 조금 확대」 — 표 셀에선 최소높이로 동작) */
                          position:sticky; top:29px; z-index:3; }   /* 헤더 바로 아래에 고정 — 스크롤해도 전체합계 유지 */
  /* 물류센터 대표그룹 행 — 데시보드1 tr.lgrp 속성 (▼ 그룹 헤더): 11.5px / weight 700 / teal */
  table.d2-tb tr.grp { cursor:pointer; }
  /* 대표출고장(물류센터) 그룹 헤더 — 크게 + 구분색(진한 청록 밴드/흰 글자) */
  table.d2-tb tr.grp td { background:#3b86d9; color:#ffffff; font-weight:900; font-size:18px; text-align:left; letter-spacing:.3px; border-bottom:2px solid #2a6db8; }   /* 진청록 → 파랑 #3b86d9 (2026-12-17 사용자 그림 「표시색을 첫번째 색으로 변경」 — 견본 = 「자료실」 단추 색) */
  table.d2-tb tr.grp td.num { text-align:right; color:#eaf3ff; }
  table.d2-tb tr.grp td:first-child { background:#2f74c2; position:sticky; left:0; z-index:2; box-shadow:inset 4px 0 0 #ffd166; }
  table.d2-tb tr.grp:hover td { background:#2f74c2; }
  table.d2-tb tr.grp:hover td:first-child { background:#255fa3; }
  table.d2-tb tr.grp td .zcaret { display:inline-block; width:15px; color:#ffffff; font-size:12px; }
  /* 물류센터 합계 행 — 데시보드1 tr.lsub 속성 */
  /* ★묶음 합계(gsub) = 합계 3단의 <맨 위> — 주황 계열로 한 단계 더 크게 (2026-09-02 「한단계 크게 주황색으로」).
       청록 두 줄(센터 csub · 입고장 isub)과 <색 자체를 달리해> 묶음 합계임이 한눈에 구분되게 한다.
       크기 = 16px(묶음) > 14.5px(센터·입고장) > 13px(자료). */
  table.d2-tb tr.gsub td { background:#fbe3c6; color:#8a4c0d; font-weight:800; text-align:left; font-size:16px; }
  table.d2-tb tr.gsub td:first-child { background:#f7d0a0; position:sticky; left:0; z-index:2; }
  table.d2-tb tr.gsub td.num { text-align:right; }
  /* 센터 소계(csub) — 오산센터 묶음 안 물류센터 단위 합계. ★색·글자 = 묶음 합계(gsub)와 동일(2026-08-30 요청) */
  /* ★합계 두 줄(센터·입고장)은 <같은 자리에서 시작>하고 글자를 키운다 (2026-09-02 「1번처럼 2번 위치 앞으로, 둘다 폰트 크게」).
       종전엔 입고장 소계를 30px 들여써 계층을 나타냈는데, 왼쪽 끝이 어긋나 오히려 읽기 나빴다.
       계층 구분은 <색>이 맡는다(csub 진한 톤 / isub 옅은 톤). 표 기본 13px → 14.5px. */
  table.d2-tb tr.csub td { background:#c3e2d8; color:#0b5246; font-weight:800; text-align:left; font-size:14.5px; }
  table.d2-tb tr.csub td:first-child { background:#aed8ca; position:sticky; left:0; z-index:2; padding-left:16px; }
  table.d2-tb tr.csub td.num { text-align:right; }
  /* ★입고장 소계(isub) — 센터 아래 한 단계(2026-09-02 「오산 5 (배송 7 · 직송 1)」 요청).
       같은 입고장의 배송+직송을 묶는다. 시작 위치·글자 크기는 csub 와 동일, 바탕색만 한 톤 옅게. */
  table.d2-tb tr.isub td { background:#dcefe7; color:#12695a; font-weight:800; text-align:left; font-size:14.5px; }
  table.d2-tb tr.isub td:first-child { background:#cbe6dc; position:sticky; left:0; z-index:2; padding-left:16px; }
  table.d2-tb tr.isub td.num { text-align:right; }
  /* 출고장 소계(블록 상단) */
  table.d2-tb tr.sub td { background:#eef3f2; font-weight:700; color:#0e6657; }
  table.d2-tb tbody tr.item:nth-child(even) td { background:#fbfdfc; }
  table.d2-tb tbody tr.item td.zone, table.d2-tb tr.sub td.zone { background:#e9f5f2; }
  /* 사업장·품목명 — 데시보드1과 동일한 본문 글자체(weight 600) */
  table.d2-tb tr.item td.txt-l { font-weight:600; color:#1f2a37; }
  /* 이력(신규/삭제) 표시 */
  .hist-badge { display:inline-block; font-size:10.5px; font-weight:800; border-radius:9px; padding:0 7px; margin-left:4px; vertical-align:1px; }
  .hist-badge.new { background:#e3f4ef; color:#0e6657; border:1px solid #7fd0bf; }
  .hist-badge.del { background:#fdecec; color:#b3261e; border:1px solid #f0b4b0; }
  .hist-badge.chg { background:#fff4e0; color:#a85700; border:1px solid #f0d9a8; }
  .hist-badge.chg.up { background:#eaf6ec; color:#1a7a33; border-color:#a9dcb4; }
  .hist-badge.chg.dn { background:#fdf0e6; color:#b3600f; border-color:#f0c79a; }
  .hist-badge.keep { background:#eef1f3; color:#8090a0; border:1px solid #d6dde2; }
  .chg-dttm { font-size:10.5px; font-weight:600; color:#8a97a3; margin-left:5px; white-space:nowrap; }   /* 변경일시(UPLOAD_DTTM) */
  table.d2-tb td.dttm-cell { font-size:10px; color:#6b7a89; white-space:nowrap; letter-spacing:-.3px; padding-left:3px; padding-right:3px; }   /* 최초/변경일시 컬럼 — 좁게 */
  /* 배치 상태 배지 — 최초(파랑)/재생성(주황) */
  .batch-badge { display:inline-block; font-size:11px; font-weight:800; border-radius:9px; padding:1px 9px; margin-left:6px; vertical-align:1px; }
  .batch-badge.first { background:#e7f0fd; color:#1b5fc4; border:1px solid #a9c8f5; }
  .batch-badge.regen { background:#fff1e0; color:#b3600f; border:1px solid #f0c79a; }
  table.d2-tb tr.sub .batch-badge, table.d2-tb tr.sub .hist-badge { cursor:default; }   /* 소계 배지는 접기 커서 X */
  /* 그리드 행 선택 표시 */
  table.d2-tb tr.item.d2-sel td { background:#d8ebff !important; }
  table.d2-tb tr.item.d2-sel td:first-child { box-shadow: inset 3px 0 0 #2b7de9; }
  table.d2-tb tr.r-new td { background:#f2fbf8 !important; }
  table.d2-tb tr.r-new td.txt-l { color:#0e6657; }
  table.d2-tb tr.r-chg td { background:#fffdf6 !important; }
  /* 현재≠직전(수량 차이) 행 — 매칭·사업장·품목코드·품목명·현재·직전 칸만 노란색 강조
     (No·현재고·변동사항 제외)
     ★칸 번호가 <또> 한 칸 밀렸다 (2026-08-28 「매칭 사업장」 열이 현재고 뒤에 들어왔다) —
       1=No 2=현재고 3=매칭 4=사업장 5=품목코드 6=품목명 7=현재 8=직전.
     ★현재고는 일부러 뺀다 (2026-08-07 요청 "노란색에 겹쳐도 기존 색깔 유지") —
       노랑은 <출고 수량이 직전과 다르다> 는 뜻이라 재고와는 상관이 없고,
       덮어 칠하면 음수 빨강·양수 초록이 지워져 재고를 못 읽는다. */
  /* ★칸 번호가 <또> 한 칸 밀렸다 (2026-10-02 「적정재고」 열이 No 뒤 · 현재고 앞에 들어왔다) —
       1=No 2=적정재고 3=현재고 4=매칭 5=사업장 6=품목코드 7=품목명 8=현재 9=직전. 적정재고·현재고는 노랑에서 뺀다(제 색을 지킨다). */
  /* ★또 두 칸 밀렸다 (2026-12-17 「본사적정 · 본사재고」 열이 현재고 뒤에) — 4~9 → 6~11 */
  table.d2-tb tr.item.r-diff td:nth-child(6),
  table.d2-tb tr.item.r-diff td:nth-child(7),
  table.d2-tb tr.item.r-diff td:nth-child(8),
  table.d2-tb tr.item.r-diff td:nth-child(9),
  table.d2-tb tr.item.r-diff td:nth-child(10),
  table.d2-tb tr.item.r-diff td:nth-child(11) { background:#ffe680 !important; color:#1f2a37 !important; }
  table.d2-tb tr.item.r-diff td:nth-child(10) b,
  table.d2-tb tr.item.r-diff td:nth-child(11) b { color:#8a5a00 !important; }
  table.d2-tb tr.r-del td { background:#fbf4f4 !important; color:#b06a66; text-decoration:line-through; text-decoration-color:#d99; }
  /* 삭제 줄이라도 재고는 지워진 게 아니다 — 취소선·회색을 걷어 원래 색을 지킨다(2026-08-07) */
  table.d2-tb tr.item.r-del td:nth-child(2),
  table.d2-tb tr.item.r-del td:nth-child(3),
  table.d2-tb tr.item.r-del td:nth-child(4),
  table.d2-tb tr.item.r-del td:nth-child(5) { text-decoration:none; color:inherit; }   /* 2 = 적정재고 · 3 = 현재고 (2026-10-02 한 칸 밀림) */
  table.d2-tb tr.r-del td.num { color:#b06a66; }
  /* 「정산 0」 (2026-11-24 사용자 「정산 0으로 구분해줘」) — 발주현황표에는 있는데 그날 정산서에 짝이 없어 «현재»(정산수량)가 0 이 된 줄.
     지운 줄(r-del)과 달리 취소선 없이 주황 바탕 — 자료는 살아 있고 정산서만 짝을 못 찾은 것이다 */
  table.d2-tb tr.r-s0 td { background:#fff8ec !important; color:#8a5a12; }
  .hist-badge.s0 { background:#fff1dc; color:#a3570a; border:1px solid #f0c98a; cursor:help; }
  .d2-empty { padding:38px 20px; text-align:center; color:#6b7a89; font-size:13.5px; }
  .note { font-size:12px; color:#6b7a89; margin-top:8px; }
  /* 출고일자별 독립 블록 (기간·전체 조회 시) — 날짜 배너 + 표. 여러 표가 세로로 쌓임 */
  .d2-datehdr { position:sticky; top:0; z-index:5; display:flex; align-items:center; gap:10px; margin:14px 0 0; padding:7px 12px;
                background:linear-gradient(135deg,#142e55,#1f467d); /* #11161d,#243447 → 남색 (2026-12-26 「하늘색과 대비·조화되는 색」) */ color:#fff; font-size:15px; font-weight:900; border-radius:8px 8px 0 0; }
  .d2-datehdr:first-child { margin-top:0; }
  /* ★기간 조회(날짜 블록)에서 머리글이 날짜 배너 밑에 숨었다 (2026-12-17 사용자 그림 「헤더 스크롤시 고정되게」) — 배너도 머리글도 top:0 이라 배너(z 5)가 머리글을 덮었다.
       배너 높이를 36px 로 못박고, 배너 바로 뒤 표의 머리글은 그 아래(top 36px) · 전체 합계 줄은 그 아래(+29px)에 붙인다.
       표는 확대·축소(zoom)가 걸려 top 도 같이 커지므로 d2ApplyZoom 이 --d2dh = 36 ÷ 배율 을 표에 넣는다 */
  .d2-datehdr { height:36px; box-sizing:border-box; }
  .d2-datehdr + table.d2-tb thead th { top:var(--d2dh,36px); }
  .d2-datehdr + table.d2-tb tr.tot td { top:calc(var(--d2dh,36px) + 29px); }
  .d2-datehdr .d2-dsum { font-size:12px; font-weight:700; color:#aef0e7; margin-left:auto; }
  table.d2-tb.d2-tb-blk { margin-bottom:10px; }

  /* 출고장 변경 알림 — 화면 하단 고정 마퀴 바 (위너넷 알림바 스타일) */
  #d2Ticker { position:fixed; bottom:0; left:0; width:100%; height:36px; color:#fff; display:none; align-items:center;
    z-index:9999; overflow:hidden; font-size:13px; box-shadow:0 -2px 8px rgba(0,0,0,.15);
    background:linear-gradient(135deg,#1e3a5f 0%,#2c5282 100%); }
  body.d2-asqbar-on .d2-wrap { height:calc(100vh - 36px); }   /* 바가 뜨면 그만큼 본문 축소(가림 방지) */
  #d2Ticker .tk-lbl { flex-shrink:0; height:100%; display:flex; align-items:center; gap:6px; padding:0 14px;
    background:#e67e22; color:#fff; font-weight:700; font-size:13px; white-space:nowrap; }
  #d2Ticker .tk-lbl .bell { animation:d2bell 1.6s ease-in-out infinite; transform-origin:50% 0; display:inline-block; }
  @keyframes d2bell { 0%,70%,100%{ transform:rotate(0) } 78%{ transform:rotate(12deg) } 86%{ transform:rotate(-9deg) } 94%{ transform:rotate(4deg) } }
  #d2Ticker .tk-view { flex:1; height:100%; overflow:hidden; display:flex; align-items:center; }
  #d2Ticker .tk-track { display:flex; align-items:center; white-space:nowrap; animation:d2tkflow 40s linear infinite; }
  #d2Ticker .tk-track:hover { animation-play-state:paused; }   /* 마우스 올리면 멈춤 */
  #d2Ticker .tk-spacer { display:inline-block; flex-shrink:0; width:100vw; }   /* 우측 밖에서 시작 */
  @keyframes d2tkflow { 0%{ transform:translateX(0); } 100%{ transform:translateX(-100%); } }
  #d2Ticker .tk-item { display:inline-block; padding:0 6px; font-weight:700; }
  #d2Ticker .tk-item[data-zone] { cursor:pointer; }
  #d2Ticker .tk-item[data-zone]:hover { text-decoration:underline; text-underline-offset:2px; }
  #d2Ticker .tk-item .z { color:#ffd700; font-weight:800; }   /* 출고장명 = 금색 */
  #d2Ticker .tk-sep { color:#4a7ab5; margin:0 14px; }
  #d2Ticker .tk-new{ color:#68d391; } #d2Ticker .tk-up{ color:#9ae6b4; } #d2Ticker .tk-dn{ color:#fbd38d; } #d2Ticker .tk-del{ color:#feb2b2; } #d2Ticker .tk-mv{ color:#ff7b7b; font-weight:800; }   /* 이동·전환 = 오배송 위험 (2026-09-16) */
  #d2Ticker .tk-toggle { flex-shrink:0; margin:0 8px; padding:3px 10px; border-radius:4px; cursor:pointer; font-size:11px;
    color:#fff; white-space:nowrap; background:rgba(255,255,255,.15); border:1px solid rgba(255,255,255,.3); transition:background .2s; }
  #d2Ticker .tk-toggle:hover { background:rgba(255,255,255,.25); }

  /* 토스트 */
  /* 아래쪽 → 화면 한가운데 (2026-12-26 「하단에 검은색으로 뜨는 메세지 중앙으로」) */
  .d2-toast { position:fixed; left:50%; top:50%; transform:translate(-50%,-50%); background:#1f2a37; color:#fff; border-radius:10px; padding:14px 24px; font-size:14.5px; line-height:1.6; text-align:center; box-shadow:0 8px 28px rgba(0,0,0,.28); pointer-events:none; z-index:9999; display:none; max-width:80vw; }
  /* 조회 중 안내 — 진입/조회 시 DB 응답이 올 때까지 화면을 덮는다 (빈 표가 잠깐 보이는 것 방지)
     z-index 는 토스트(9999)·삭제모달(9998) 아래 */
  /* ★조회 중 안내는 '알림'일 뿐 클릭을 막지 않는다(pointer-events:none) — 2026-07-29.
       종전에는 inset:0 로 화면 전체를 덮어 <상단 [📤 발주현황표 엑셀 보기/업로드]> 클릭이 통째로 먹혔다.
       조회가 끝날 때까지(응답이 안 오면 최대 20초) 버튼이 죽은 것처럼 보여 "두 번 눌러야 된다"는 증상이 났다. */
  .d2-loading { position:fixed; inset:0; background:rgba(255,255,255,.72); z-index:9997; display:none; align-items:center; justify-content:center; pointer-events:none; }
  .d2-loading.on { display:flex; }
  .d2-loading .box { display:flex; align-items:center; gap:12px; background:#fff; border:1px solid var(--bd); border-radius:12px; padding:16px 22px; box-shadow:0 10px 30px rgba(0,0,0,.14); font-size:14px; font-weight:800; color:#137a6c; }
  .d2-loading .sp { width:20px; height:20px; border:3px solid #d7ece7; border-top-color:#137a6c; border-radius:50%; animation:d2spin .8s linear infinite; flex:0 0 auto; }
  @keyframes d2spin { to { transform:rotate(360deg); } }
  /* 조회 중 진행바 (2026-11-24 사용자 「납기현황표도 진행바 확인해줘」 — 정산서 누락 조회·월별 출고현황과 같은 흐르는 바) + 단계(받은 조회 수/전체) · 걸린 초 */
  .d2-loading .box.col { flex-direction:column; align-items:stretch; gap:8px; min-width:340px; }
  .d2-loading .box .row1 { display:flex; align-items:center; gap:12px; }
  .d2-loading .lbar { height:4px; background:#e8efed; border-radius:2px; overflow:hidden; }
  .d2-loading .lbar > i { display:block; height:100%; width:34%; border-radius:2px; background:linear-gradient(90deg,#0f6b5f,#3fbfae); animation:d2lslide 1.05s infinite ease-in-out; }
  @keyframes d2lslide { 0%{ margin-left:-34%; } 100%{ margin-left:100%; } }
  .d2-loading .lsub { font-size:12px; font-weight:600; color:#6b7a89; }
  /* 납기현황표(대시보드)·납기세부조회 표 모양은 원래대로 둔다 (2026-10-21 「대시보드는 원복」 — 매출장 그리드 색을 넣었다가 되돌림) */
</style>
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
</head>
<body>
<div class="d2-wrap">

  <!-- 상단 공통 (데시보드1과 동일 구성 — 버튼은 데시보드1로 전환하여 실행) -->
  <div class="d2-head">
    <div>
      <%-- [제외 2026-08-28 요청 「표시부분 제거」] 제목 옆 보기방식 배지(출고장별 보기 등) —
           d2SetView 의 d2ViewTag 갱신은 if(t) 가드라 요소가 없어도 조용히 지나간다. 재노출 시 주석 해제
      <h2>출고현황표 <span class="badge" id="d2ViewTag">출고장별 보기</span> --%>
      <h2>납기출고현황표
        <%-- 보기전환 콤보 — 대시보드(출고장별)에서는 감추고, 출고세부조회에서는 보인다(2026-07-25 요청).
             대시보드는 좌측 메뉴가 이미 그 보기를 정해줘 콤보가 자리만 차지했다. 반면 출고세부조회는
             출고장별품목 ↔ 사업장별 ↔ 품목별 을 오가는 화면이라 콤보가 있어야 한다.
             ★요소를 지우지는 않는다 — d2SetView 가 sel.value 를 읽고 쓰기 때문에 지우면 보기 전환이 깨진다.
             표시/숨김은 d2SetView 안에서 D2_VIEW 로 판단한다. --%>
        <span id="d2ViewSelBox" style="display:none; margin-left:12px;white-space:nowrap;gap:6px;vertical-align:middle">
          <select id="d2ViewSel" onchange="d2SetView(this.value)" title="보기 방식 선택 (출고장별 / 출고장별 품목 / 사업장별 / 품목별)"
                  style="height:34px;border:1px solid var(--bd);border-radius:8px;padding:0 30px 0 14px;font-size:13.5px;font-weight:800;cursor:pointer;color:#137a6c;background:#fff url(&quot;data:image/svg+xml;utf8,&lt;svg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%23137a6c' stroke-width='3'&gt;&lt;path d='M6 9l6 6 6-6'/&gt;&lt;/svg&gt;&quot;) no-repeat right 10px center;-webkit-appearance:none;-moz-appearance:none;appearance:none">
            <option value="zone">출고장별</option>
            <option value="zoneitem">출고장별 품목</option>
            <option value="biz">사업장별</option>
            <option value="item">품목별</option>
            <%-- 엑셀 [출고장 × 품목 (가로표)] 과 같은 화면 (2026-08-28 요청) --%>
            <option value="matrix">가로표 (출고장 × 품목)</option>
          </select>
        </span>
      </h2>
      <%-- [제외 2026-08-28 요청] 제목 밑 설명줄 — 화면을 위로 끌어올리려고 뺐다. 재노출 시 주석 해제
      <div class="sub">발주현황표(엑셀)를 업로드하면 <b>사업장·품목별 출고량</b> 과 <b>출고장별 수량</b> 이 자동 작성됩니다.</div>
      --%>
    </div>
    <%-- ★조회조건(출고일자·조회·당일/당월/전체)을 이 제목줄로 올렸다 (2026-08-28 요청 「표시 내용 출고현황표 옆으로」)
         — 종전에는 아래 .d2-topbar 안에 있었다. 제목 오른쪽 빈자리를 쓰고 화면을 그만큼 위로 끌어올린다.
         ★[조회조건 접기]를 눌러도 이 제목줄은 <남는다> (2026-08-28 「해당라인의 제외」) — 접히는 건 도구줄뿐.
           CSS 상단 접기 주석 참고. --%>
    <div class="tb-left">
      <span style="font-size:20px">📅</span>
      <label>납기일자</label>
      <%-- ★날짜를 고르는 것만으로는 조회하지 않는다 (2026-08-28 요청) — d2DateDirty 는 [조회]를 눌러 달라고 표시만 한다.
           종전에는 onchange="d2Load()" 라 날짜를 만질 때마다 DB 조회가 돌았다.
           ※[당일][당월][전체]는 그 자체가 실행 단추라 종전대로 바로 조회한다. --%>
      <input type="date" id="d2DateFrom" onchange="d2DateDirty()" onclick="d2OpenCal(this)" onfocus="d2OpenCal(this)" title="클릭하여 달력 선택 — 고른 뒤 [조회]를 누르세요">
      <span style="color:#9aa7b3">~</span>
      <input type="date" id="d2DateTo" onchange="d2DateDirty()" onclick="d2OpenCal(this)" onfocus="d2OpenCal(this)" title="클릭하여 달력 선택 — 고른 뒤 [조회]를 누르세요">
      <button class="btn-teal" id="d2BtnSearch" onclick="d2Load()" title="선택한 납기일자의 데이터를 DB에서 다시 조회합니다">🔍 조회</button>
      <span id="d2NeedMsg">← 날짜가 바뀌었습니다. [조회]를 누르세요</span>
      <%-- [당일][당월][전체] 단추는 뺐다 (2026-12-25 사용자 요청) — 조회는 일주일까지만(D2_MAX_DAYS) --%>
    </div>
    <%-- 요약숫자(KPI)도 이 제목줄로 올렸다 (2026-08-28 요청 「표시부분을 위로 이동」) —
         조회조건 다음, 액션단추 앞. 아래 줄에는 안내(#d2Info)만 남고 할 말이 없으면 줄째로 감춰진다. --%>
    <%-- 라벨(.st-l)은 CSS 로 감춰 둔다(2026-08-28 요청) — 무슨 숫자인지는 title 로 뜬다. --%>
    <div class="tb-stats">
      <div class="st" title="조회한 기간의 납기품목 수"><span class="st-l"><span id="d2KpiPrefix">당일</span> 납기품목</span><span class="st-v" id="d2KpiItem">0</span></div>
      <div class="st" title="출고수량 합계 (BOX)"><span class="st-l">납기수량(BOX)</span><span class="st-v" id="d2KpiQty">0</span></div>
      <div class="st" title="출고장 수"><span class="st-l">출고장 수</span><span class="st-v" id="d2KpiZone">0</span></div>
      <div class="st" title="사업장 수"><span class="st-l">사업장</span><span class="st-v" id="d2KpiBiz">0</span></div>
    </div>
    <div class="actions">
      <%-- 2026-07-26 사용자: 누르자마자 탐색기(파일 선택창)가 뜨지 않게 — 지정 폴더의 자료를 최신순으로 보여주는
           미리보기 모달을 먼저 연다. 탐색기가 필요하면 모달 안 [📄 파일 선택]. --%>
      <%-- 표시는 「발주현황표 업로드」 (2026-08-28 요청 — 종전 「발주현황표 엑셀 보기 / 업로드」에서 줄임.
           동작은 그대로 = 보기 모달 먼저) --%>
      <button class="btn-teal" onclick="d2Go('upload')" title="지정한 자료 폴더의 발주현황표를 최신순으로 보여줍니다 (탐색기는 모달 안 [📄 파일 선택])">📤 발주현황표 업로드</button>
      <%-- [삭제 2026-07-05] 매출금액/매입금액 업로드·출고데이타저장 버튼 제거 (마감관리 메뉴로 일원화) --%>
      <select id="d2PrintFmt" onchange="d2PrintFmtPick(this)" title="출력 형식 선택 — 기본값은 지금 보고 있는 화면(목록/가로표)입니다. 직접 고르면 그 선택이 유지됩니다." style="height:35px;border:1px solid var(--bd);border-radius:6px;padding:0 8px;font-size:13px;font-weight:700;cursor:pointer;color:#37475a;background:#fff">
        <option value="zone">출고장별</option>
        <option value="zoneitem">출고장별 품목</option>
        <option value="item">품목별</option>
        <option value="biz">사업장별 품목</option>
        <%-- 가로표 : 행=출고장(물류센터 묶음), 열=품목(사업장별 병합 머리줄). 한 장에 쭉 펴고,
             아무 데도 안 나가는 품목 열·아무것도 안 나가는 출고장 행은 빼서 가로를 줄인다.
             오른쪽 합계·품목수 / 아래 합계·출고장수 로 횡·종 대사가 가능하다. --%>
        <option value="matrix" selected>출고장 × 품목 (가로표)</option>
      </select>
      <%-- 품목코드 출력 여부 (2026-09-03 요청) — 가로표는 칸 너비가 7 이라 코드 10자리가 들어가면
           품목명이 밀린다. 기본은 끔. 켜면 「코드(품목명)」으로 나간다. 선택은 브라우저에 기억한다. --%>
      <label id="d2PrintCodeBox" title="가로표 엑셀의 품목 머리줄에 품목코드를 함께 넣습니다"
             style="display:inline-flex;align-items:center;gap:5px;font-size:13px;font-weight:700;color:#37475a;
                    border:1px solid var(--bd);border-radius:6px;height:35px;padding:0 10px;cursor:pointer;background:#fff;white-space:nowrap">
        <input type="checkbox" id="d2PrintCode" onchange="d2PrintCodeSave()" style="margin:0;cursor:pointer">품목코드
      </label>
      <%-- 출력 단추 3개를 메뉴 하나로 (2026-12-26 「출력물선택 누르면 메뉴식으로」) --%>
      <span id="d2OutBox">
        <button type="button" class="btn-line" id="d2OutBtn" onclick="d2OutToggle()" aria-haspopup="true" aria-expanded="false" title="출력할 자료를 고릅니다">🖨️ 출력물선택 ▾</button>
        <span id="d2OutMenu">
          <button type="button" onclick="d2OutPick('daily')" title="선택한 형식(출고장별/품목별)으로 출고일자별 출력">🏷️ 일자별 출력</button>
          <button type="button" onclick="d2OutPick('sum')" title="선택한 형식(출고장별/품목별)으로 기간 합계 출력">🧮 합계 출력</button>
          <button type="button" onclick="d2OutPick('wh')" title="지금 조회한 발주현황표의 품목마다 납기수량과 창고별 재고(본사 A1 … 장서리 C1)·본사재고·전체재고·출고 뒤 재고를 엑셀로">🏬 창고별 재고 출력</button>
        </span>
      </span>
      <button class="btn-line" id="d2MngBtn" disabled onclick="d2MngOpenSel()" title="출고장 앞 체크칸을 체크하면 눌립니다 — 체크한 출고장의 삭제 · 복구 · 출고일자 변경 · 변경 기록">📝 출고자료변경</button>
      <button class="btn-line" onclick="d2MngOpenDeleted()" title="조회한 납기일자 기간에 삭제한 출고장을 보고 다시 살립니다">♻ 출고자료복구</button>
      <button type="button" class="btn-line" id="d2TbFoldBtn" onclick="d2TbFold()" title="아래 도구줄을 접습니다 (표가 그만큼 넓게 보입니다)"><span class="a">▴</span><span class="t"> 조건접기</span></button>
    </div>
  </div>

  <!-- 조회바 + KPI (데시보드1 유지) -->
  <%-- 안내 전용 줄 — 조회조건·요약숫자가 제목줄로 올라가(2026-08-28) 여기엔 #d2Info 만 남았다.
       할 말(데이터 없음·대표출고장·찾기)이 없으면 d2Render 가 줄째로 감춘다. 그래서 처음엔 숨겨 둔다. --%>
  <div class="d2-topbar" style="display:none">
    <span id="d2Info" class="d2-info"></span>
  </div>

  <!-- 출고장 + 내용 한 그리드 (맨 위 전체 합계, 출고장별 소계 상단) -->
  <div class="card" id="d2Card">
    <!-- 툴바 (데시보드1 공통 — 합계맨앞 없음) -->
    <div class="d2-toolbar">
      <div class="tl">
        <%-- 보기 탭 (2026-08-28 요청 「기존 것 유지하면서 탭으로 두 개 선택」) —
             대시보드에서는 위 보기 콤보가 숨겨져 있어 가로표로 갈 길이 없었다. 여기 탭으로 오간다. --%>
        <span class="d2-vtab">
          <button type="button" class="vt on" id="d2VtList" onclick="d2SetView('zone')" title="지금까지 쓰던 목록 화면">목록</button>
          <button type="button" class="vt" id="d2VtMx" onclick="d2SetView('matrix')" title="엑셀 [출고장 × 품목] 과 같은 가로표">가로표</button>
        </span>
        <label>🔎 사업장 찾기</label>
        <input id="d2BizFind" type="text" list="d2BizFindList" placeholder="사업장명 입력"
               oninput="d2BizFindSet(this.value)" onkeydown="if(event.keyCode===13){d2BizFindSet(this.value);}">
        <datalist id="d2BizFindList"></datalist>
        <label>📦 품목 찾기</label>
        <input id="d2ItemFind" type="text" placeholder="품목명/품목코드/사업장" autocomplete="off" title="사업장명·품목명·품목코드 전체에서 부분일치(LIKE)로 찾습니다. 공백으로 여러 단어 입력 시 모두 포함된 행만 표시"
               oninput="d2ItemFindSet(this.value)" onkeydown="if(event.keyCode===13){d2ItemFindSet(this.value);}">
        <button class="btn-line" onclick="d2FindClear()" title="사업장/품목 찾기 해제(전체 보기)">전체</button>
        <span class="sep">
          <button class="btn-line" onclick="d2ZoomOut()" title="축소">🔍－</button>
          <span class="zoomlbl" id="d2ZoomLbl">100%</span>
          <button class="btn-line" onclick="d2ZoomIn()" title="확대">🔍＋</button>
          <button class="btn-line" id="d2BtnBasic" onclick="d2FullExit()" title="기본 화면 + 원래 크기로">⟲ 기본화면</button>
        </span>
      </div>
      <!-- 대표출고장(물류센터) 다중선택 콤보 — 드롭다운에서 하나 이상 체크 조회 -->
      <div class="tm" id="d2DcWrap">
        <button class="btn-line" id="d2DcBtn" onclick="d2DcOpen(event)" title="대표출고장(물류센터)을 하나 이상 선택하여 조회합니다"><span>🏬 대표출고장:</span><span class="arr"><b id="d2DcLbl" style="color:#178074">전체</b> ▾</span></button>
        <div class="dc-pop" id="d2DcPop"></div>
      </div>
      <div class="tr">
        <button class="btn-line" id="d2BtnZoneToggle" onclick="d2ToggleAllZones()">－ 출고장 접기</button>
        <%-- 가로표 전용 : 세로줄(사업장) 접기. 목록에서는 숨는다(d2VtSync) --%>
        <button class="btn-line" id="d2BtnBizFold" style="display:none" onclick="d2MxFoldAll()"
                title="가로표에서 사업장 열을 숨깁니다 / 다시 폅니다 (사업장 머리칸을 눌러 하나씩도 됩니다)">－ 사업장 접기</button>
        <span style="position:relative" id="d2GordWrap">
          <button class="btn-line" onclick="d2GordOpen(event)" title="출고장 그룹(물류센터) 표시 순서를 지정합니다. 브라우저에 저장되어 수정하지 않는 한 유지됩니다">⚙ 그룹순서</button>
          <div class="dc-pop" id="d2GordPop" style="left:auto; right:0; min-width:260px"></div>
        </span>
        <button class="btn-line" onclick="d2ColReset()" title="드래그로 바꾼 컬럼 너비를 기본값으로 되돌립니다 (헤더 경계 더블클릭도 동일)">↺ 열초기화</button>
        <%-- 📋 발주목록 실행 (2026-10-02) — 지금 조회된 품목 가운데 적정재고 미달인 것을 발주목록에 넣는다. 발주서 관리 [📋 발주목록 리스트]에서 골라 담는다 --%>
        <%-- 방식 (2026-10-02 사용자 「전체로 할지 개별로 할지 — 기본은 개별」) — 개별 = 주황색 「적정」 칸을 눌러 하나씩 · 전체 = 단추로 미달 품목을 한꺼번에.
             화면을 열 때마다 개별로 시작한다(전체는 실수로 누르면 한꺼번에 들어가므로 그때그때 고르게) --%>
        <select id="d2PoReqMode" onchange="d2PoReqBadge()" style="height:30px;border:1px solid #cfd8e3;border-radius:7px;padding:0 6px;font-size:12.5px;font-weight:700;color:#37475a"
                title="발주목록에 올리는 방식 — 개별 : 주황색 「적정」 칸을 눌러 하나씩 올리고, 하늘색 칸을 누르면 뺍니다 · 전체 : 오른쪽 단추로 미달 품목을 한꺼번에 올립니다">
          <option value="one" selected>개별</option><option value="all">전체</option>
        </select>
        <button class="btn-line" id="d2PoReqBtn" onclick="d2PoReqRun()" title="지금 조회된 품목 가운데 적정재고 미달인 것을 발주목록에 넣습니다.&#10;발주서 관리 ▸ [📋 발주목록 리스트]에서 골라 발주서에 담습니다.&#10;이미 발주해 입고예정으로 채워지는 품목은 넣지 않습니다.">📋 발주목록 실행</button>
        <%-- [제외 2026-07-02] 품목 추가/출고장 추가/출고장 초기화 — 편집 기능은 데시보드1에서만. 재노출 시 주석 해제
        <button class="btn-teal" onclick="d2Go('additem')" title="데시보드1로 이동하여 품목을 추가합니다">＋ 품목 추가</button>
        <button class="btn-line" onclick="d2Go('addzone')" title="데시보드1로 이동하여 출고장을 추가합니다">＋ 출고장 추가</button>
        <button class="btn-line" style="color:#c0392b; border-color:#e3b4ae" onclick="d2Go('clear')" title="데시보드1로 이동하여 출고장 데이터를 초기화합니다">🔄 출고장 초기화</button>
        --%>
        <label style="margin-left:6px">사업장 보기</label>
        <select id="d2BizSel" onchange="d2Render()"></select>
        <%-- [제외 2026-07-02] 이력(신규/삭제) 체크박스 — 기본 켜짐 유지 + UI 숨김(항상 이력 비교 동작). 재노출 시 display:none 제거 --%>
        <label style="display:none; margin-left:6px; cursor:pointer; color:#137a6c" title="직전 업로드와 비교해 이번에 새로 들어온 품목(신규)·빠진 품목(삭제)을 표시합니다"><input type="checkbox" id="d2HistChk" onchange="d2Render()" checked style="vertical-align:-2px"> 🕘 이력(신규/삭제)</label>
      </div>
    </div>
    <div class="d2-scroll">
      <table class="d2-tb" id="d2Tbl"></table>
    </div>
    <%-- [제외 2026-07-02] 하단 안내문 — 재노출 시 주석 해제
    <div class="note">※ 좌측 <b>출고장</b> 칸(또는 소계 행)을 클릭하면 해당 출고장을 접거나 펼칩니다. 맨 위 행은 <b>전체 출고장 합계</b>, 각 출고장 첫 행은 해당 출고장 <b>소계</b>입니다.</div>
    --%>
  </div>

</div>
<div class="d2-toast" id="d2Toast"></div>

<%-- 조회 중 안내 — 처음 진입 시 DB 조회(사업장분류→출고→직전배치→차수이력)가 끝날 때까지 표시.
     화면이 그려지기 전부터 보여야 하므로 'on' 상태로 시작하고 d2Render() 에서 해제한다. --%>
<div class="d2-loading on" id="d2Loading">
  <div class="box col"><div class="row1"><span class="sp"></span><span id="d2LoadingMsg">출고현황 자료를 불러오는 중입니다…</span></div>
    <div class="lbar"><i></i></div><div class="lsub" id="d2LoadingSub"></div></div>
</div>

<!-- 선택 출고장 관리 모달 (2026-12-25) — 이력(납기일자·출고장·출고일자) · 삭제 · 복구 · 출고일자 변경 -->
<div id="d2MngOverlay" style="display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:9998; align-items:flex-start; justify-content:center;">
  <div style="background:#fff; width:min(980px,96vw); margin-top:7vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3);">
    <div style="background:linear-gradient(135deg,#137a6c,#0e6657); color:#fff; padding:12px 18px; border-radius:12px 12px 0 0; display:flex; justify-content:space-between; align-items:center;">
      <b style="font-size:15px" id="d2MngTitle">📝 출고자료변경</b>
      <button onclick="d2MngClose()" style="background:none;border:none;color:#fff;font-size:22px;line-height:1;cursor:pointer">&times;</button>
    </div>
    <div style="padding:14px 18px 16px;">
      <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap; margin-bottom:10px; font-size:13px; font-weight:700; color:#37475a">
        <span>납기일자</span>
        <input type="date" id="d2MngFrom" style="height:32px;border:1px solid var(--bd);border-radius:6px;padding:0 8px;font-weight:700">
        <span>~</span>
        <input type="date" id="d2MngTo" style="height:32px;border:1px solid var(--bd);border-radius:6px;padding:0 8px;font-weight:700">
        <button class="btn-line" style="font-weight:800" onclick="d2MngLoad()">조회</button>
        <label style="margin-left:10px; font-weight:600; cursor:pointer" title="다시 올려서 바뀌기 전의 옛 자료(업로드 이력)도 함께 봅니다"><input type="checkbox" id="d2MngN" onchange="d2MngDraw()"> 업로드 이력도 보기</label>
        <span id="d2MngCnt" style="margin-left:auto; color:#6b7a89; font-weight:600"></span>
      </div>
      <div style="max-height:52vh; overflow:auto; border:1px solid #d5dfdc; border-radius:8px">
        <table id="d2MngTb"><thead><tr><th>납기일자</th><th>출고장</th><th>출고일자</th><th>상태</th><th>줄 수</th><th>수량</th><th>올린 때</th><th>바꾼 때 · 사람</th><th>작업</th></tr></thead>
          <tbody id="d2MngBody"><tr><td colspan="9" style="padding:18px;color:#8b96a1">불러오는 중…</td></tr></tbody></table>
      </div>
      <div style="margin-top:12px; font-size:13px; font-weight:800; color:#125a4e">📝 변경 기록 <span id="d2MngLogCnt" style="font-weight:600; color:#6b7a89"></span></div>
      <div style="max-height:22vh; overflow:auto; border:1px solid #d5dfdc; border-radius:8px; margin-top:5px">
        <table id="d2MngLogTb"><thead><tr><th>변경일시</th><th>납기일자</th><th>출고장</th><th>구분</th><th>출고일자 (전 → 후)</th><th>줄 수</th><th>사람</th></tr></thead>
          <tbody id="d2MngLogBody"><tr><td colspan="7" style="padding:12px;color:#8b96a1">—</td></tr></tbody></table>
      </div>
      <div id="d2MngMsg" style="display:none;margin-top:12px;padding:10px 13px;background:#fff7e6;border:1px solid #f0cf8a;border-radius:8px;color:#7a4b00;font-size:13.5px;font-weight:700"></div>
      <div id="d2MngAsk" style="display:none;margin-top:12px;padding:11px 13px;background:#fdecec;border:1px solid #f0b4b0;border-radius:8px">
        <div id="d2MngAskMsg" style="font-size:13px;font-weight:800;color:#a5281c;line-height:1.5;margin-bottom:10px"></div>
        <div style="display:flex;justify-content:flex-end;gap:8px">
          <button class="btn-line" onclick="d2MngAskNo()">아니오</button>
          <button class="btn-line" id="d2MngAskYes" style="background:#c0392b;color:#fff;border-color:#c0392b;font-weight:800" onclick="d2MngAskGo()">예</button>
        </div>
      </div>
      <div style="margin-top:10px; font-size:12px; color:#6b7a89; line-height:1.6">※ 납기일자는 바꾸지 않습니다. 출고일자 변경·삭제·복구는 이 출고장(같은 입고장의 직송 줄 포함)에만 적용됩니다. 삭제한 자료는 [복구]로 되살릴 수 있습니다.</div>
      <div style="display:flex; justify-content:flex-end; margin-top:10px"><button class="btn-line" onclick="d2MngClose()">닫기</button></div>
    </div>
  </div>
</div>

<!-- 사업장 출고 삭제 모달 (소프트 삭제 · 이력 보존) -->
<div id="d2DelOverlay" style="display:none; position:fixed; inset:0; background:rgba(15,23,32,.5); z-index:9998; align-items:flex-start; justify-content:center;">
  <div style="background:#fff; width:min(460px,92vw); margin-top:11vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3);">
    <div style="background:linear-gradient(135deg,#c0392b,#a5281c); color:#fff; padding:12px 18px; border-radius:12px 12px 0 0; display:flex; justify-content:space-between; align-items:center;">
      <b style="font-size:15px">🗑️ 출고장 출고 삭제</b>
      <button onclick="d2DelClose()" style="background:none;border:none;color:#fff;font-size:22px;line-height:1;cursor:pointer">&times;</button>
    </div>
    <div style="padding:16px 18px;">
      <div style="font-size:12.5px;color:#6b7a89;margin-bottom:14px;line-height:1.5">선택한 <b>출고일자</b>의 <b>출고장</b> 출고분(활성)을 삭제합니다.</div>
      <div style="margin-bottom:12px"><label style="display:block;font-size:12px;font-weight:700;color:#37475a;margin-bottom:4px">출고일자</label>
        <select id="d2DelDate" onchange="d2DelFillZones(); d2DelDo();" style="width:100%;height:36px;border:1px solid var(--bd);border-radius:6px;padding:0 8px;font-weight:700;font-size:13px"></select></div>
      <div><label style="display:block;font-size:12px;font-weight:700;color:#37475a;margin-bottom:4px">출고장</label>
        <select id="d2DelZone" onchange="d2DelDo()" style="width:100%;height:36px;border:1px solid var(--bd);border-radius:6px;padding:0 8px;font-weight:700;font-size:13px"></select></div>
      <!-- 삭제 확인 메시지 (인라인) -->
      <div id="d2DelConfirmBox" style="display:none;margin-top:14px;padding:11px 13px;background:#fdecec;border:1px solid #f0b4b0;border-radius:8px">
        <div id="d2DelConfirmMsg" style="font-size:13px;font-weight:800;color:#a5281c;line-height:1.5;margin-bottom:10px"></div>
        <div style="display:flex;justify-content:flex-end;gap:8px">
          <button class="btn-line" onclick="d2DelClose()">아니오</button>
          <button class="btn-line" style="background:#c0392b;color:#fff;border-color:#c0392b;font-weight:800" onclick="d2DelExec()">예, 삭제합니다</button>
        </div>
      </div>
    </div>
  </div>
</div>

<!-- 출고장 변경 알림 — 화면 하단 고정 마퀴 바 (위너넷 알림바 스타일) -->
<div id="d2Ticker">
  <div class="tk-lbl"><span class="bell">🔔</span> 알림</div>
  <div class="tk-view"><div class="tk-track" id="d2TickerTrack"></div></div>
  <button class="tk-toggle" id="d2TickerToggle" onclick="d2TickerToggle()" title="알림 멈춤/재생">끄기</button>
</div>


<script type="text/javascript">
  var CTX='${pageContext.request.contextPath}';
  /* ★가로표 열 차례 (2026-09-01 요청 「출고장마다 사업장 많은 순으로」) —
       ①사업장은 한 덩어리로 유지한다(묶음이 갈라지면 머리칸·소계·접기가 전부 깨진다)
       ②사업장 묶음끼리는 <출고수량(BOX)이 많은 쪽>이 앞 — 많이 나가는 거래처를 왼쪽에 모은다
       ③수량이 같으면 나가는 출고장 수(중복 없이) → 값 있는 칸 수 → 사업장명 ㄱㄴㄷ
       ④묶음 안 품목도 같은 규칙(수량 → 출고장 수 → 품목명)
     화면 가로표와 가로표 엑셀이 같은 함수를 쓴다 — 차례가 갈라지면 안 된다.
     zones = 셀 수 있는 출고장 이름 목록, rowsOf(zn) = 그 출고장의 행맵. */
  function d2MxColSort(list, ag, zones){
    var zc={}, qt={}, bzs={}, bcell={}, bq={};
    list.forEach(function(c){
      var n=0, q=0;
      for(var i=0;i<zones.length;i++){
        var zn=zones[i], rs=(ag.zones[zn]||{}).rows||{}, t=0;
        for(var k=0;k<c.keys.length;k++){ var x=rs[c.keys[k]]; if(x) t+=(+x.qty||0); }
        if(t>0){ n++; q+=t; (bzs[c.biz]||(bzs[c.biz]={}))[zn]=1; }   /* ★출고장은 <중복 없이> 센다 */
      }
      zc[c.ck]=n; qt[c.ck]=q;
      bcell[c.biz]=(bcell[c.biz]||0)+n; bq[c.biz]=(bq[c.biz]||0)+q;
    });
    function bzn(b){ return Object.keys(bzs[b]||{}).length; }   /* 그 사업장이 나가는 출고장 수 */
    list.sort(function(a,b){
      if(a.biz!==b.biz) return (bq[b.biz]-bq[a.biz]) || (bzn(b.biz)-bzn(a.biz))
                            || (bcell[b.biz]-bcell[a.biz]) || a.biz.localeCompare(b.biz,'ko');
      return (qt[b.ck]-qt[a.ck]) || (zc[b.ck]-zc[a.ck]) || a.name.localeCompare(b.name,'ko');
    });
    return list;
  }
  var D2_DATA=[];            // {code,item,biz,bizCode,dc,zone,qty,dlvDt,date}
  var D2_PREV=[];            // 직전 배치(이력 비교용) — 같은 매핑
  var D2_HISTALL=[];         // 전 배치(모든 출고장) — 차수별 수량 매트릭스용(활성+이력)
  var D2_BIZI={};            // TBL_BIZI_MST {사업장코드:대표사업장명} — 사업장 유니크 카운트용(데시보드1 ssBiziMap 동일)
  /* 사업장 공통 매칭 {사업장코드:매칭명칭} — 거래처관리에서 지정한다(2026-08-28).
     ★쓰는 곳은 <가로표 화면 + 가로표 엑셀> 뿐이다. 목록 보기·KPI·다른 출력은 그대로 둔다.
     ★매칭이 없는 사업장은 원래 사업장 이름을 그대로 쓴다(사용자 확정). */
  var D2_BIZMT={};
  /* 목록의 <매칭 사업장> 칸 (2026-08-28) — 거래처관리에서 지정한 공통 매칭명칭.
     ★매칭이 없으면 '—'. 사업장명을 되풀이하지 않는다(두 칸이 같은 말이면 읽는 데 방해만 된다). */
  function d2MatchCell(r){
    var c=(''+((r&&r.bizCode)||'')).trim(), m=c && D2_BIZMT[c];
    return m ? ('<td class="txt-l"><span class="d2-mtag">'+d2Esc(m)+'</span></td>')
             : '<td style="color:#c9d2da">—</td>';
  }
  function d2MtNm(r){
    var c=(''+((r&&r.bizCode)||'')).trim();
    return (c && D2_BIZMT[c]) || (r&&r.biz) || '(사업장없음)';
  }
  var D2_SRC='', D2_UP=false;
  var D2_COLL={};            // 접힌 출고장 { zone:1 }
  var D2_GCOLL={};           // 접힌 물류센터 그룹 { dc:1 }
  var D2_ZOOM=100;
  var D2_VIEW='zone';        // 보기 모드: 'zone'(출고장별) | 'biz'(사업장별) | 'item'(품목별)
  var D2_UNIT='출고장';       // 좌측 단위 라벨 (zone=출고장 / biz 재사용 시 사업장)
  var D2_FIND='';            // 사업장 찾기(부분일치)
  var D2_IFIND='';           // 품목 찾기(품목명/품목코드 부분일치)
  var D2_DCSEL={};           // 선택된 대표출고장(물류센터) { dc:1 } — 비어있으면 전체
  // 출고장 그룹(물류센터) 표시 순서 — 데시보드1과 공유(localStorage 'logiGroupOrder', 물류센터명 배열).
  // 한쪽에서 정한 순서가 다른 쪽에도 동일 적용. 미지정 그룹은 ㄱㄴㄷ순 뒤에 붙음
  var D2_GORD=[];
  function d2GordLoad(){ try{ D2_GORD=JSON.parse(localStorage.getItem('logiGroupOrder')||'[]')||[]; }catch(e){ D2_GORD=[]; } return D2_GORD; }
  function d2GordSave(){ try{ localStorage.setItem('logiGroupOrder', JSON.stringify(D2_GORD)); }catch(e){} }
  d2GordLoad();

  // 컬럼 정의(전역) — 기본폭은 화면폭 비율(frac 합계 1)로 계산해 우측까지 꽉 채움.
  // 드래그는 엑셀처럼 그 열만 px로 조절(옆 열 안 건드림). 넘치면 가로 스크롤, 값은 px로 저장
  // 고정(기준) 컬럼 — 품목코드를 품목명 앞으로. 최초일시·변경일시 제거. 오른쪽엔 차수(배치)별 수량 컬럼이 동적으로 붙음
  var D2_BASECOLS=[
    /* [원복 2026-08-28] 「전체 출고장 폭 조금넓게」를 열 폭으로 잘못 읽어 0.16 으로 키웠다가
       「무엇을했는지 그것은 원복」 지시로 0.14 복귀 — 실제 요청은 검은 <전체 출고장 합계 줄> 높이(tr.tot). */
    /* 폭 0.14 → 0.175 → **0.205** (2026-09-02 「출고장 조금 확대」 두 번) — 합계 3단이 생기며 라벨이 길어져
       `왜관물류센터 합계 (배송 13 · 직송…` 처럼 잘렸다(td 가 nowrap+ellipsis 라 조용히 잘린다).
       늘린 만큼은 품목명(0.275→0.215)과 변동사항 칸(0.042→0.034)에서 덜어냈다. */
    {k:'zone', nm:'출고장', f:0.121},   /* 0.135 → 0.112 → 0.121 (2026-12-26 「우측을 조금만 축소」) — 적정·현재고로 넘겼다 */   /* 0.205 → 0.155 (2026-12-17 「출고장 헤더를 조금 줄이고 적정, 현재고, 본사적정, 본사재고 한 선상으로」) — 본사 두 칸에 자리를 넘겼다 */
    {k:'no',   nm:'No',    f:0.026},   /* No~본사재고 다섯 칸을 조금씩 줄임 (2026-12-17 「표시부분 헤더 조금씩 줄여주세요」) — 덜어낸 폭은 품목명으로 */
    /* 현재고 (2026-08-07 요청 "No 뒤에") — 근거는 재고현황(①)과 같다: 수불원장 입고−출고.
       여기서 바로 보이면 "이만큼 나가는데 재고는 있나" 를 화면을 옮기지 않고 안다. */
    /* 적정재고 (2026-10-02 사용자 「현재고 앞에 적정재고 보여주고 미달이면 표시」) — 상품코드의 SAFE_STOCK(주코드 기준). 미달이면 빨간 「미달」.
       ⚠기준칸이 7 → 8칸이 됐다 — 전체합계·그룹·센터/입고장 소계·출고장 소계·묶음 합계 줄의 빈 칸/colspan 과 CSS 칸 번호를 함께 고쳤다.
       폭은 품목명에서 덜어 왔다(0.215 → 0.180). */
        {k:'safe', nm:'적정', f:0.054},   /* 0.046 → 0.060 → 0.054 (2026-12-26 글자 100% 에서 「300…」 으로 잘려서 — 📦배지까지 들어갈 폭) */
        {k:'stock',nm:'현재고', f:0.039},   /* 0.033 → 0.042 → 0.039 (2026-12-26 「491 주」 가 잘려서) */
    /* 본사적정 · 본사재고 (2026-12-17) — 처음엔 현재고·적정 칸 둘째 줄 「본 n」이었다가 같은 날 별도 칸으로. ⚠기준칸 8 → 10칸 — 전체합계·그룹·소계 줄의 빈 칸/colspan 과 CSS 칸 번호를 함께 고쳤다 */
        {k:'hqsafe', nm:'본사적정', f:0.031},
        {k:'hqstock',nm:'본사재고', f:0.031},
    /* 매칭 사업장 (2026-08-28 요청 「현재고와 사업장 사이」) — 거래처관리에서 지정한 공통 매칭명칭.
       ★없으면 '—' 로 둔다. 사업장명을 그대로 되풀이하면 두 칸이 같은 말이 되어 읽는 데 방해만 된다.
       ⚠기준칸이 6 → 7칸이 됐다. 아래 네 줄(전체합계·그룹·출고장·소계)의 colspan 도 함께 늘렸다. */
    /* 폭 0.10 → 0.065 (2026-08-28 「조금 좁게」) — 들어가는 값이 브랜드 이름 한 마디라 넓을 이유가 없다.
       ⚠사용자가 열 경계를 끌어 조절한 적이 있으면 localStorage(D2_COLW) 값이 이 기본값을 이긴다. */
    {k:'match',nm:'매칭 사업장', f:0.054},
    {k:'biz',  nm:'사업장', f:0.1435},   /* 0.15 → 0.138 → 0.142 → 0.1435(≈240px) (2026-12-26) — 품목코드로 넘겼다 */
    {k:'code', nm:'품목코드', f:0.060},   /* 0.052 → 0.064 → 0.060 (2026-12-26 사진 있는 줄의 코드가 「10007938…」 로 잘려서) */   /* 출고장 .155→.135 · 품목코드 .075→.062 (2026-12-17 「출고장, 품목코드 조금만 축소」) — 덜어낸 폭은 품목명으로 */
    {k:'item', nm:'품목명', f:0.1835}   /* 0.275 → 0.245 → 0.215 (2026-09-02 「품목명 조금 축소」+출고장 재확대) — 출고장 칸에 자리를 넘겼다 */
  ];
  var D2_COLS=D2_BASECOLS.slice();   // d2Render에서 매 렌더 시 [기준 + 차수컬럼]으로 재구성
  var D2_COLW={};   // {k: fraction(0~1)} — 사용자 조절값(localStorage). 합계 1 유지 → 항상 우측까지 채움
  try{ D2_COLW=JSON.parse(localStorage.getItem('d2ColWidths15')||'{}')||{}; }catch(e){ D2_COLW={}; }
  // 이전 버전(px 저장) 잔여값 정리 — 비율(0~1) 범위를 벗어난 값이 있으면 전체 초기화
  (function(){ for(var k in D2_COLW){ var v=D2_COLW[k]; if(!(v>0 && v<=1)){ D2_COLW={}; try{ localStorage.removeItem('d2ColWidths15'); }catch(e){} break; } } })();
  function d2ColSave(){ try{ localStorage.setItem('d2ColWidths15', JSON.stringify(D2_COLW)); }catch(e){} }
  function d2ColFrac(k){ if(D2_COLW[k]>0 && D2_COLW[k]<=1) return D2_COLW[k]; for(var i=0;i<D2_COLS.length;i++) if(D2_COLS[i].k===k) return D2_COLS[i].f; return 0.15; }
  /* ★가로표 「출고장 / 품목」 칸 너비 조절 (2026-09-02 「조금 줄이고 헤더 조절되게」)
       - 폭은 CSS 변수 `--mxcn` 하나로 묶어 두었다 → 이것만 바꾸면 합계·품목수 칸의 sticky left 가 따라온다.
       - 값은 <표 요소>가 아니라 그 위 컨테이너(.d2-mxwrap 없으면 table 자신)에 심어도 되지만,
         표를 다시 그릴 때마다 사라지지 않게 **문서 루트(:root)에 심고** table 규칙이 var() 로 읽게 한다.
       - 240~900px 로 제한(너무 좁으면 라벨이, 너무 넓으면 품목 칸이 안 보인다). 두 번 누르면 기본 330px. */
  var MXCN_KEY='konetMxCnW', MXCN_DEF=330;
  function d2MxCnSet(px, save){
    px=Math.max(240, Math.min(900, Math.round(px||MXCN_DEF)));
    document.documentElement.style.setProperty('--mxcn', px+'px');
    if(save!==false){ try{ localStorage.setItem(MXCN_KEY, px); }catch(e){} }
    return px;
  }
  (function(){ var v=0; try{ v=parseInt(localStorage.getItem(MXCN_KEY)||'',10)||0; }catch(e){} if(v) d2MxCnSet(v,false); })();
  function d2MxCnDrag(e){
    e.preventDefault(); e.stopPropagation();
    var th=e.target.closest('th'); if(!th) return;
    var startX=e.clientX, startW=th.getBoundingClientRect().width;
    document.body.style.userSelect='none'; document.body.style.cursor='col-resize';
    function mv(ev){ d2MxCnSet(startW+(ev.clientX-startX), false); }
    function up(ev){
      document.removeEventListener('mousemove', mv); document.removeEventListener('mouseup', up);
      document.body.style.userSelect=''; document.body.style.cursor='';
      d2MxCnSet(startW+(ev.clientX-startX));   // 놓을 때 한 번만 저장
    }
    document.addEventListener('mousemove', mv); document.addEventListener('mouseup', up);
  }
  (function(){   // 헤더 경계 드래그 — 왼쪽 열↔오른쪽(다음) 열이 폭을 주고받음(총폭 고정, 우측 여백/스크롤 없음)
    var dragging=false, startX=0, tblW=1, ck=null, nk=null, sFi=0, sFn=0, MIN=0.005;
    document.addEventListener('mousedown', function(e){
      var h=e.target && e.target.closest ? e.target.closest('.col-rz') : null; if(!h) return;
      e.preventDefault();
      ck=h.getAttribute('data-ck');
      var ci=-1; for(var i=0;i<D2_COLS.length;i++) if(D2_COLS[i].k===ck){ ci=i; break; }
      if(ci<0 || ci>=D2_COLS.length-1) return;      // 마지막 열은 경계 없음
      nk=D2_COLS[ci+1].k;
      var tbl=document.getElementById('d2Tbl'); tblW=(tbl?tbl.offsetWidth:1)||1;
      sFi=d2ColFrac(ck); sFn=d2ColFrac(nk); startX=e.clientX; dragging=true;
      document.body.style.userSelect='none'; document.body.style.cursor='col-resize';
    });
    
    document.addEventListener('mousemove', function(e){
      if(!dragging) return;
      var dF=(e.clientX-startX)/tblW;             // 이동량을 비율로
      var total=sFi+sFn;
      var fi=Math.min(total-MIN, Math.max(MIN, sFi+dF));
      var fn=total-fi;
      var ci=document.getElementById('d2col_'+ck), cn=document.getElementById('d2col_'+nk);
      if(ci) ci.style.width=(fi*100)+'%'; if(cn) cn.style.width=(fn*100)+'%';
      D2_COLW[ck]=fi; D2_COLW[nk]=fn;
    });
    document.addEventListener('mouseup', function(){
      if(!dragging) return; dragging=false;
      document.body.style.userSelect=''; document.body.style.cursor='';
      d2ColSave(); ck=null; nk=null;
    });
    document.addEventListener('dblclick', function(e){   // 더블클릭 = 전체 컬럼폭 기본값 복원
      var h=e.target && e.target.closest ? e.target.closest('.col-rz') : null; if(!h) return;
      d2ColReset();
    });
  })();
  // 컬럼 폭 초기화(기본 비율로 복원) — 헤더 더블클릭 또는 버튼에서 호출
  /* 「…」 으로 잘린 칸에 마우스를 대면 전체 글자를 띄운다 (2026-12-26 사용자 「...부분 마우스 대면 보이게」).
     폭을 매번 재므로 열 폭·글자 크기를 바꿔도 맞다 — 안 잘린 칸에는 안 뜬다. 칸 설명(title)에 이미 같은 글자가 있으면 그쪽에 맡긴다. */
  (function(){
    var box=null, cur=null;
    function hide(){ cur=null; if(box) box.style.display='none'; }
    document.addEventListener('mouseover', function(e){
      var td=(e.target && e.target.closest) ? e.target.closest('table.d2-tb td') : null;
      if(td===cur) return;
      hide(); if(!td) return; cur=td;
      if(td.scrollWidth<=td.clientWidth+1 || td.querySelector('select')) return;
      var t=(td.textContent||'').replace(/\s+/g,' ').trim(); if(!t || (td.title && td.title.indexOf(t)>=0)) return;
      if(!box){ box=document.createElement('div'); box.id='d2CutTip'; document.body.appendChild(box); }
      box.textContent=t; box.style.display='block';
      var r=td.getBoundingClientRect(), w=box.offsetWidth, h=box.offsetHeight;
      box.style.left=Math.max(4, Math.min(r.left, document.documentElement.clientWidth-w-6))+'px';
      box.style.top=(r.top-h-3>=0 ? r.top-h-3 : r.bottom+3)+'px';
    });
    document.addEventListener('mouseleave', hide);
    document.addEventListener('scroll', hide, true);
  })();
  function d2ColReset(){ D2_COLW={}; try{ localStorage.removeItem('d2ColWidths15'); }catch(e){} d2Render(); d2Toast('↺ 컬럼 너비를 기본값으로 초기화했습니다'); }

  function d2Pad(n){ return (n<10?'0':'')+n; }
  function d2Ymd(d){ return d.getFullYear()+'-'+d2Pad(d.getMonth()+1)+'-'+d2Pad(d.getDate()); }
  function d2TomorrowYmd(){ var d=new Date(); d.setDate(d.getDate()+1); return d2Ymd(d); }
  var D2_TODAY=d2Ymd(new Date());
  /* 진입 기본 조회일 — 내일(현재일+1). 납기 화면은 다음 날 나갈 것을 미리 보는 곳이다(사용자 2026-09-07).
     ★D2_TODAY 는 그대로 둔다 — 날짜가 빈 자료의 대체값(r.date||D2_TODAY)과 [당일] 단추가 쓴다. */
  var D2_TOMORROW=d2TomorrowYmd();
  /* ★자정 넘김 보정 (2026-09-16 「항상 다음날짜인데 오늘날짜로 보일 때 있음」)
       이 화면은 셸(logistics_demo2)의 iframe 이라 **로그아웃 전까지 다시 안 뜬다**(src 가 있으면 다시 안 넣는다).
       그런데 위 두 값은 **뜨는 순간 한 번만** 셌다 → 브라우저를 켜 둔 채 날이 바뀌면
       어제 기준 「내일」 = 오늘이 날짜칸에 그대로 남고, 포커스 복귀 재조회가 그 날짜로 다시 불렀다.
       게다가 d2Load 가 그 날짜를 localStorage(logiShipDate)에 저장하므로, 켜 둔 **다른 탭의 옛 날짜가
       storage 이벤트로 새로 연 탭까지 오늘로 끌어내렸다.**
       ⇒ 조회 직전·포커스 복귀·1분마다 날짜가 바뀌었는지 보고, 바뀌었으면 두 값을 다시 센다.
          날짜칸은 **기본값(어제 기준 내일)을 그대로 보고 있던 때만** 새 내일로 옮긴다 — 손으로 고른 날짜는 둔다. */
  function d2DayRollover(){
    var today=d2Ymd(new Date());
    if(today===D2_TODAY) return false;
    var oldTomorrow=D2_TOMORROW;
    D2_TODAY=today; D2_TOMORROW=d2TomorrowYmd();
    var f=document.getElementById('d2DateFrom'), t=document.getElementById('d2DateTo');
    if(f && t && f.value===oldTomorrow && t.value===oldTomorrow){ f.value=D2_TOMORROW; t.value=D2_TOMORROW; }
    return true;
  }
  /* ── 현재고 (2026-08-07 요청) ─────────────────────────────
       근거를 재고현황(②번째 화면)과 <같은 것>으로 둔다 — 같은 서버 조회를 그대로 부른다.
       여기서 따로 계산하면 두 화면이 어긋나고, 어느 쪽이 맞는지 아무도 모르게 된다.
     · 원장(TBL_STOCK_LEDGER) 기준이라 <출고반영된 분>까지 빠져 있는 값이다.
       아직 재집계하지 않은 업로드분은 안 빠져 있다 — 그때는 재고현황의 [출고반영 재집계] 한 번.
     · 목록을 기다리게 하지 않는다. 도착하면 표만 다시 그린다(안 왔으면 칸은 비어 있다). */
  /* ★[조회]할 때마다 다시 읽는다 (2026-09-10 「재조회시 현재고 다시 가져오게」).
       종전에는 <화면이 살아 있는 동안 한 번만> 읽어 두고 계속 그 값을 썼다. 그래서 두 가지가 났다 :
       ① [출고반영 재집계]·정산서 반영으로 원장이 바뀌어도 옛 숫자가 그대로 남았다
          (2026-09-10 실측 : 화면 −622 · 같은 시각 원장 −145).
       ② ★처음 읽기가 한 번이라도 실패하면 «빈 표»가 캐시로 굳었다 —
          빈 객체 {} 도 참이라 `if(!D2_STOCK)` 를 지나가 버려 다시 읽을 길이 없었다.
          ⇒ 그 화면이 살아 있는 내내 현재고가 '·' 로만 나온다(「최초 조회는 되는데 재조회하면 안 나옴」의 정체).
     ⇒ 조회(_d2LoadInner)마다 캐시를 버리고, <실패하면 굳히지 않는다>(다음 조회에서 다시 시도).
     ⚠실패했을 때 대기 콜백을 부르지 않는 것도 일부러다 — d2Render 가 다시 부르면 «실패 → 재조회» 가 무한히 돈다. */
  /* ── 적정재고 · 발주목록 실행 (2026-10-02 사용자 「대시보드에서 현재고 앞에 적정재고 보여주고 적정재고 미달일 경우 표시하고,
       실행하면 발주서등록을 위해 데이터 발생」) ──────────────────────────────
     · 적정재고 = 상품코드의 SAFE_STOCK(주코드 기준 — 재고의 주인이 주코드라 현재고와 같은 코드를 본다). /prod/safeStockMap.do 가 적정재고 있는 상품만 준다.
     · 미달 = 적정재고가 있고 현재고 < 적정재고. 적정 칸에 빨간 「미달」을 단다(재고가 안 잡힌 품목은 0 으로 본다).
     · [📋 발주목록 실행] = 지금 조회된 품목 가운데 미달인 것을 발주목록(TBL_PO_REQ)에 넣는다 → 발주서 관리 [📋 발주목록 리스트]에서 골라 담는다.
       ★서버가 한 번 더 거른다 : 이미 발주해 «입고예정»으로 채워지는 품목은 넣지 않는다(중복 발주 방지). 그래서 화면의 미달 수보다 적게 들어갈 수 있다. */
  var D2_SAFE={};
  /* ★「적정」 칸 바탕색 (2026-10-02 사용자 「발주목록 올린 것은 하늘색 · 아직 안 올린 것은 주황색」) — 미달 품목만 칠한다.
       하늘색 = 발주목록에 올라가 있다(미등록이든, 발주서에 등록돼 아직 덜 들어온 것이든) · 주황색 = 미달인데 아직 안 올렸다.
       D2_REQ = 주코드 → 'N'(미등록) | 'Y'(발주서 등록·입고 대기). /mangr/poReqCodes.do — 현재고와 함께 조회마다 다시 읽는다. */
  var D2_REQ={};
  /* ★발주한 품목 (2026-10-22 사용자 「적정재고 옆에 발주서 관리에서 작성한 발주 수량과 날짜 — 발주했는지 바로 보이게」) —
       D2_PO = 품목코드 → { qty:미입고 잔량 합, lines:[{poDt,poNo,qty,remainQty,vendorNm}] }. /mangr/poOpenLines.do(발주서의 미입고 줄 = 재고현황 「입고예정」과 같은 셈).
       「적정」 칸 : 발주가 있으면 초록 바탕 + 📦잔량 배지, 배지에 마우스를 올리면 발주일·발주번호·거래처가 줄줄이. 발주목록(D2_REQ)과는 별개 — 발주목록에 안 올리고 바로 발주한 것도 잡힌다. */
  var D2_PO={};
  function d2PoBuild(list){ var m={}; (list||[]).forEach(function(o){ var c=(''+(o.prodCd||'')).trim(); if(!c) return;
      var q=+o.remainQty||0; if(!(q>0)) return; var e=m[c]||(m[c]={ qty:0, lines:[] }); e.qty+=q;
      e.lines.push({ poDt:(''+(o.poDt||'')), poNo:(''+(o.poNo||'')), qty:(+o.qty||0), remainQty:q, vendorNm:(''+(o.vendorNm||'')) }); });
    return m; }
  /* 주코드와 제 코드 양쪽을 본다(발주서에 서브코드로 적힌 줄도 같은 품목) */
  function d2PoOf(code){ var c=(''+(code||'')).trim(); if(!c) return null; var mk=d2StockMain(c)||c, a=D2_PO[mk], b=(mk!==c)?D2_PO[c]:null;
    if(!a && !b) return null; if(!b) return a; if(!a) return b; return { qty:a.qty+b.qty, lines:a.lines.concat(b.lines) }; }
  function d2PoDt(d){ d=(''+(d||'')).replace(/[^0-9]/g,''); return d.length>=8 ? d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8) : d; }
  /* 배지 팁 — 발주일 차례로 「2026-10-20 · 발주 300 · 미입고 300 · 거래처 · PO번호」 */
  function d2PoTip(po){ var ls=po.lines.slice().sort(function(a,b){ return a.poDt<b.poDt?-1:(a.poDt>b.poDt?1:0); });
    return '발주 '+ls.length+'건 · 미입고 '+d2Num(po.qty)+'\n'+ls.map(function(l){ return d2PoDt(l.poDt)+' · 발주 '+d2Num(l.qty)+(l.remainQty!==l.qty?' · 미입고 '+d2Num(l.remainQty):'')+(l.vendorNm?' · '+l.vendorNm:'')+(l.poNo?' · No.'+l.poNo:''); }).join('\n'); }
  function d2ReqOf(code){ var c=(''+(code||'')).trim(); if(!c) return ''; var mk=d2StockMain(c)||c; return D2_REQ[mk]||D2_REQ[c]||''; }
  function d2SafeOf(code){
    var c=(''+(code||'')).trim(); if(!c) return null;
    var main=d2StockMain(c), key=main||c, safe=+(D2_SAFE[key]||0);
    if(!(safe>0) && main){ key=c; safe=+(D2_SAFE[c]||0); }      /* 주코드에 적정재고가 없으면 제 코드라도 */
    if(!(safe>0)) return null;
    var q=d2StockQty(c); if(q==null) q=0;
    return { key:key, safe:safe, cur:q, low:(q<safe) };
  }
  function d2SafeCell(code){
    if(!D2_STOCK) return '<td class="num tight" style="color:#c3ccd4">·</td>';
    var s=d2SafeOf(code);
    if(!s) return '<td class="num tight" style="color:#c3ccd4" title="적정재고가 없는 품목입니다 — 상품코드 등록에서 넣습니다.">·</td>';
    /* 칸에는 숫자만(미달이면 빨강) — 「미달」 글자는 팁으로 옮겼다 (2026-10-02).
       미달이면 바탕색 : 발주목록에 올린 것 = 하늘색 · 아직 안 올린 것 = 주황색 (!important — 줄 강조색(노랑·줄무늬)에 안 덮이게) */
    var rq = s.low ? d2ReqOf(code) : '';
    var po = d2PoOf(code);   /* 발주서에 미입고 줄이 있는 품목 (2026-10-22) */
    /* 바탕색 : 발주함(미입고 있음) = 초록 — 미달이든 아니든 · 미달인데 발주 없음 : 발주목록에 올림 = 하늘 · 안 올림 = 주황 (2026-10-22 사용자 「발주한 품목은 색을 다르게」) */
    var bg = po ? 'background:#c6efce !important;' : (!s.low ? '' : (rq ? 'background:#cfe8ff !important;' : 'background:#ffd9a8 !important;'));
    var tail = (!s.low ? ' — 충족' : (' — 적정재고 미달 (부족 '+d2Num(s.safe-s.cur)+')'
             + (rq==='Y' ? ' · 발주서에 등록됨(입고 대기)' : (rq ? ' · 발주목록에 올림(아직 발주서 미등록)' : ' · 아직 발주목록에 안 올림'))))
             + (po ? '\n📦 '+d2PoTip(po) : '');
    /* ★미달 칸은 누를 수 있다 (2026-10-02 사용자 「개별로 들어가게 하고 여기에서 발주목록 저장 취소도」) —
         주황(안 올림) = 누르면 그 품목 하나를 발주목록에 올린다 · 하늘(미등록) = 누르면 발주목록에서 뺀다 · 하늘(발주서 등록됨) = 여기서는 못 뺀다(발주서 관리에서).
         코드는 data-cd(주코드)로 싣고 읽는다 — 인라인 onclick 에 글자로 넣지 않는다. */
    var mk = d2StockMain((''+(code||'')).trim()) || s.key;
    var act = !s.low ? '' : (' data-cd="'+d2Esc(mk)+'" data-st="'+rq+'" onclick="d2PoReqOne(this)"');
    var how = !s.low ? '' : (rq==='Y' ? '' : (rq ? '\n▶ 누르면 발주목록에서 뺄지 묻습니다' : '\n▶ 누르면 이 품목을 발주목록에 올릴지 묻습니다'));
    var badge = po ? '<span class="d2po" title="'+d2Esc(d2PoTip(po))+'">📦'+d2Num(po.qty)+'</span>' : '';   /* 발주 잔량 배지 — 마우스를 올리면 발주일·번호·거래처 */
    return '<td class="num tight" style="font-weight:700;'+bg+(s.low?'cursor:pointer;':'')+'color:'+(s.low?'#c0392b':'#37475a')+'"'+act+' title="적정재고 '+d2Num(s.safe)+' · 현재고 '+d2Num(s.cur)+tail+how+'">'+d2Num(s.safe)+badge+'</td>';
  }
  /* 지금 조회된 품목 가운데 미달인 것 — 주코드 기준으로 한 번씩만 */
  function d2ShortCodes(){
    var seen={}, out=[];
    /* ★보내는 코드는 «주코드» (2026-10-02 「대시보드에서 발주등록은 주코드가 들어가게」) — 적정재고가 서브코드 쪽에만 있어도 주코드를 보낸다.
         서버(makePoReq)도 한 번 더 주코드로 바꾸고, 재고·입고예정은 주코드 것으로 계산한다. */
    (D2_DATA||[]).forEach(function(r){ var s=d2SafeOf(r.code); if(!s || !s.low) return;
      var mk=d2StockMain((''+(r.code||'')).trim()) || s.key;
      if(!seen[mk]){ seen[mk]=1; out.push(mk); } });
    return out;
  }
  function d2PoReqBadge(){
    var b=document.getElementById('d2PoReqBtn'); if(!b) return;
    var all=D2_STOCK ? d2ShortCodes() : [], k=all.filter(function(c){ return !D2_REQ[c]; }).length;   /* 숫자 = 미달인데 아직 발주목록에 안 올린 품목(주황색) */
    var one=d2PoReqIsOne();
    b.innerHTML = (one ? '📋 발주목록 (개별)' : '📋 발주목록 전체 실행') + (k ? ' <b>'+k+'</b>' : '');
    b.title = '지금 조회된 품목 가운데 적정재고 미달 '+all.length+'개 — 아직 안 올린 것 '+k+'개(주황색) · 올린 것 '+(all.length-k)+'개(하늘색) · 발주서에 미입고가 있으면 초록색(📦 잔량).\n'
      + (one ? '개별 방식 : 주황색 「적정」 칸을 눌러 하나씩 올리고, 하늘색 칸을 누르면 뺍니다. 한꺼번에 올리려면 왼쪽을 「전체」로 바꾸세요.'
             : '전체 방식 : 누르면 미달 품목을 한꺼번에 발주목록에 넣습니다(이미 올린 것은 수량만 갱신).')
      + '\n발주서 관리 ▸ [📋 발주목록 리스트]에서 골라 담습니다.';
    b.style.color = k ? '#c0392b' : ''; b.style.borderColor = k ? '#f0b4b0' : '';
  }
  function d2Ask(msg, onOk, okText){
    var P=null; try{ P=window.parent; }catch(e){}
    var f=window._confirmBox || (P && P._confirmBox);
    if(f){ f({ msg:msg, icon:'📋', okText:okText||'실행', okColor:'blue', onOk:onOk, onCancel:function(){} }); return; }
    if(confirm(String(msg).replace(/<br\s*\/?>/gi,'\n').replace(/<[^>]+>/g,''))) onOk();
  }
  function d2Say(msg, icon){
    var P=null; try{ P=window.parent; }catch(e){}
    var f=window._alertBox || (P && P._alertBox);
    if(f){ f(msg, { icon:icon||'ℹ️' }); return; }
    d2Toast(msg);
  }
  /* 발주목록에 올린 품목만 다시 읽어 칸 색을 바꾼다(현재고·적정재고는 그대로 둔다 — 가볍게) */
  function d2ReqReload(){
    fetch(CTX+'/mangr/poReqCodes.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ var m={}; ((j&&j.data)||[]).forEach(function(o){ var c=(''+(o.prodCd||'')).trim(); if(c) m[c]=(o.regYn==='Y'?'Y':'N'); }); D2_REQ=m; d2Render(); d2PoReload(); })
      .catch(function(){});
  }
  /* 발주서 미입고 줄만 다시 읽어 「적정」 칸의 초록·📦배지를 맞춘다 (2026-10-22) */
  function d2PoReload(){
    fetch(CTX+'/mangr/poOpenLines.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ D2_PO=d2PoBuild((j&&j.data)||[]); d2Render(); })
      .catch(function(){});
  }
  /* 「적정」 칸 클릭 — 품목 하나를 발주목록에 올리거나(주황) 뺀다(하늘·미등록).
       ★바로 하지 않고 «먼저 확인창으로 묻는다» (2026-10-02 사용자 「적정재고 클릭 시 자동 저장·취소가 아니고 ALERT 기능」) —
         종전엔 확인창 없이 누르는 즉시 올리고 뺐다(잘못 눌러도 그대로 들어갔다). 발주서에 이미 등록된 품목은 알림창만 띄운다. */
  var _d2ReqBusy=false;
  function d2PoReqOne(el){
    if(_d2ReqBusy) return;
    var cd=el.getAttribute('data-cd')||'', st=el.getAttribute('data-st')||'';
    if(!cd) return;
    /* 확인창 문구는 짧게(같은 날 사용자 「메시지는 기존 쓰는 것, 간결하게」) — 코드·품명 + 한 줄. 창은 공용 확인창(_confirmBox) 그대로 */
    var nm='';
    (D2_DATA||[]).some(function(r){ var c=(''+(r.code||'')).trim(); if((d2StockMain(c)||c)!==cd) return false; nm=r.item||''; return true; });
    var head='<b>'+d2Esc(cd)+'</b>'+(nm?' '+d2Esc(nm):'');
    if(st==='Y'){ d2Say(head+'<br>이미 발주서에 등록된 품목입니다.'); return; }
    if(st) d2Ask(head+'<br>발주목록에서 뺄까요?', function(){ d2PoReqDo(cd, st); }, '빼기');
    else   d2Ask(head+'<br>발주목록에 올릴까요?', function(){ d2PoReqDo(cd, st); }, '올리기');
  }
  function d2PoReqDo(cd, st){
    if(_d2ReqBusy) return;
    var url = st ? '/mangr/poReqCancel.do' : '/mangr/poReqMake.do';
    var body = st ? { prodCd:cd } : { prodCds:[cd], dlvDt:((document.getElementById('d2DateFrom')||{}).value||'') };
    _d2ReqBusy=true;
    fetch(CTX+url, { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json; charset=UTF-8'}, body:JSON.stringify(body) })
      .then(function(r){ return r.text(); })
      .then(function(t){ _d2ReqBusy=false; var j=null; try{ j=JSON.parse(t); if(typeof j==='string') j=JSON.parse(j); }catch(e){ j=null; }
        if(!j){ d2Toast('⚠️ 서버 응답을 읽지 못했습니다.'); return; }
        if(j.error){ d2Toast('⚠️ '+d2Esc(j.error)); return; }
        if(st){ d2Toast((j.cnt||0) ? ('↩ <b>'+d2Esc(cd)+'</b> 발주목록에서 뺐습니다.') : ('ℹ️ <b>'+d2Esc(cd)+'</b> — 뺄 미등록 줄이 없습니다(이미 발주서에 등록됐을 수 있습니다).')); }
        else if((j.newCnt||0)+(j.updCnt||0) > 0){ d2Toast('📋 <b>'+d2Esc(cd)+'</b> 발주목록에 올렸습니다 — 발주서 관리 ▸ [발주목록 리스트]'); }
        else { d2Toast('ℹ️ <b>'+d2Esc(cd)+'</b> — 올리지 않았습니다. 이미 발주해 입고예정으로 채워지는 품목입니다.'); }
        d2ReqReload();
      })
      .catch(function(e){ _d2ReqBusy=false; d2Toast('⚠️ 처리하지 못했습니다 : '+d2Esc(e&&e.message||'')); });
  }
  function d2PoReqIsOne(){ var m=document.getElementById('d2PoReqMode'); return !m || m.value!=='all'; }   /* 기본 = 개별 */
  function d2PoReqRun(){
    if(d2PoReqIsOne()){ d2Toast('ℹ️ <b>개별</b> 방식입니다 — 주황색 「적정」 칸을 눌러 하나씩 올립니다(하늘색 칸을 누르면 뺍니다).<br>한꺼번에 올리려면 왼쪽을 <b>「전체」</b>로 바꾼 뒤 누르세요.'); return; }
    if(!D2_STOCK){ d2Toast('⚠️ 현재고를 아직 읽지 못했습니다 — [조회]를 한 번 누른 뒤 다시 해 주세요.'); return; }
    var cds=d2ShortCodes();
    if(!cds.length){ d2Say('지금 조회된 품목 가운데 <b>적정재고 미달</b>이 없습니다.<br><span style="font-size:12.5px;color:#3d4d5c">적정재고는 상품코드 등록에서 품목마다 넣습니다.</span>'); return; }
    var dlv=(document.getElementById('d2DateFrom')||{}).value||'';
    d2Ask('적정재고 미달 품목 <b>'+cds.length+'</b>개를 <b>발주목록</b>에 넣습니다.<br><span style="font-size:12.5px;color:#3d4d5c;line-height:1.7">'
      +'· 발주수량 = (적정재고 − 현재고 − 입고예정)을 입수 배수로 올린 값<br>'
      +'· 이미 발주해 입고예정으로 채워지는 품목은 넣지 않습니다<br>'
      +'· 발주서 관리 ▸ <b>[📋 발주목록 리스트]</b>에서 골라 발주서에 담습니다</span>', function(){
      fetch(CTX+'/mangr/poReqMake.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json; charset=UTF-8'},
              body:JSON.stringify({ prodCds:cds, dlvDt:dlv }) })
        .then(function(r){ return r.text(); })
        .then(function(t){ var j=null; try{ j=JSON.parse(t); if(typeof j==='string') j=JSON.parse(j); }catch(e){ j=null; }
          if(!j){ d2Say('발주목록을 만들지 못했습니다 — 서버 응답을 읽지 못했습니다.','⚠️'); return; }
          if(j.error){ d2Say(d2Esc(j.error),'⚠️'); return; }
          d2Say('발주목록을 만들었습니다.<br><span style="font-size:13px;color:#3d4d5c;line-height:1.7">새로 <b>'+(j.newCnt||0)+'</b> · 수량 갱신 <b>'+(j.updCnt||0)+'</b>'
            +((j.skipCnt||0)?' · 제외 <b>'+j.skipCnt+'</b> (입고예정으로 충족)':'')
            +'<br>발주서 관리 ▸ <b>[📋 발주목록 리스트]</b>에서 골라 담으세요.</span>','✅');
          d2ReqReload();   /* 올린 품목을 다시 읽어 「적정」 칸을 하늘색으로 (2026-10-02) */
        })
        .catch(function(e){ d2Say('발주목록을 만들지 못했습니다.<br><span style="font-size:12.5px">'+d2Esc(e&&e.message||'')+'</span>','⚠️'); });
    });
  }
  var D2_STOCK=null, D2_MAINCD=null, _d2StkBusy=false, _d2StkWait=[];
  /* ★본사재고 · 본사 적정재고 (2026-12-17 사용자 그림 — 적정·현재고 칸에 동그라미 「본사재고 및 적정재고는」) —
       D2_HQ = 주코드 → 본사 창고(HQ_YN — 없으면 기본창고) 재고 합(/prod/whStockList.do, 현재고와 같은 기준일) · D2_HQSAFE = 주코드 → 본사 적정재고(/prod/safeHqMap.do). null = 못 받음(옛 서버) → 안 보인다.
       칸을 늘리지 않고(합계 줄 colspan · CSS 칸 번호가 줄줄이 걸린다) 현재고·적정 칸 «둘째 줄»에 작은 파란 글씨 「본 n」으로 보인다. */
  var D2_HQ=null, D2_HQSAFE=null, D2_HQNM='';
  /* 창고별 수량 말풍선 (2026-12-20 「마우스 대면 (본사재고, 현재고) 창고별 재고」) — D2_WHQ = 품목코드 → [{nm, q, hq}] (창고 관리 순서 · 0 은 뺌). 본사재고와 같은 조회에서 채운다 */
  var D2_WHQ=null, D2_WHLIST=null;   /* D2_WHLIST = 창고 목록 [{nm, hq}] (창고 관리 순서 — 창고별 재고 엑셀의 칸) */
  function d2WhTip(c, hqOnly){
    if(!D2_WHQ) return '';
    var main=d2StockMain(c), a=(main && D2_WHQ[main]) ? D2_WHQ[main] : D2_WHQ[c]; if(!a) return '';
    a=a.filter(function(x){ return !hqOnly || x.hq; }); if(!a.length) return '';
    return '&#10;'+a.map(function(x){ return '· '+d2Esc(x.nm)+' : '+d2Num(x.q); }).join('&#10;');
  }
  function d2HqLine(code, kind){
    var src=(kind==='safe') ? D2_HQSAFE : D2_HQ; if(!src) return '';
    var c=(''+(code||'')).trim(); if(!c) return ''; var main=d2StockMain(c), v=(main && src[main]!=null) ? src[main] : src[c];
    if(kind==='safe'){ v=+v||0; if(!(v>0)) return ''; var hq=d2HqQty(c), low=(hq!=null && hq<v);
      return '<div style="font-size:11.5px;font-weight:700;line-height:1.25;color:'+(low?'#c0392b':'#1b4f86')+'" title="본사 적정재고 '+d2Num(v)+(hq!=null?' · 본사재고 '+d2Num(hq)+(low?' — 본사 적정 미달':''):'')+'">본 '+d2Num(v)+'</div>'; }
    if(v==null){ if(d2StockQty(c)==null) return ''; v=0; } v=+v||0;
    return '<div style="font-size:11.5px;font-weight:700;line-height:1.25;color:'+(v<0?'#c0392b':'#1b4f86')+'" title="본사재고 '+d2Num(v)+(D2_HQNM?' ('+d2Esc(D2_HQNM)+')':'')+'">본 '+d2Num(v)+'</div>';
  }
  /* 본사적정 · 본사재고 칸 (2026-12-17) */
  function d2HqSafeCell(code){
    var c=(''+(code||'')).trim(); if(!D2_STOCK || !D2_HQSAFE || !c) return '<td class="num" style="color:#c3ccd4">·</td>';
    var main=d2StockMain(c), v=+((main && D2_HQSAFE[main]!=null) ? D2_HQSAFE[main] : D2_HQSAFE[c])||0;
    if(!(v>0)) return '<td class="num" style="color:#c3ccd4" title="본사 적정재고가 없는 품목입니다 — 창고별 재고현황에서 넣습니다.">·</td>';
    var hq=d2HqQty(c), low=(hq!=null && hq<v);
    return '<td class="num" style="font-weight:700;color:'+(low?'#c0392b':'#1b4f86')+'" title="본사 적정재고 '+d2Num(v)+(hq!=null?' · 본사재고 '+d2Num(hq)+(low?' — 본사 적정 미달 (부족 '+d2Num(v-hq)+')':' — 충족'):'')+'">'+d2Num(v)+'</td>';
  }
  function d2HqStockCell(code){
    var c=(''+(code||'')).trim(); if(!D2_STOCK || !D2_HQ || !c) return '<td class="num" style="color:#c3ccd4">·</td>';
    if(d2StockQty(c)==null) return '<td class="num" style="color:#c3ccd4" title="재고가 잡혀 있지 않은 품목입니다.">·</td>';
    var v=d2HqQty(c);
    return '<td class="num" style="cursor:help;font-weight:700;color:'+(v<0?'#c0392b':'#1b4f86')+'" title="본사재고 '+d2Num(v)+(D2_HQNM?' ('+d2Esc(D2_HQNM)+')':'')+' · 전체 '+d2Num(d2StockQty(c))+d2WhTip(c,true)+'">'+d2Num(v)+'</td>';
  }
  function d2HqQty(c){ if(!D2_HQ) return null; var main=d2StockMain(c), v=(main && D2_HQ[main]!=null) ? D2_HQ[main] : D2_HQ[c]; return (v==null) ? 0 : (+v||0); }
  function d2StockInvalidate(){ D2_STOCK=null; D2_MAINCD=null; }
  function d2StockLoad(cb){
    if(D2_STOCK) { if(cb) cb(); return; }
    if(cb) _d2StkWait.push(cb);      /* 부르는 중이면 줄을 세운다 — 종전에는 <버려서> 표를 다시 안 그렸다 */
    if(_d2StkBusy) return;
    _d2StkBusy=true;
    var left=8, m={}, mc={}, sf={}, rq={}, po=[], ok=true, hq=null, hqs=null, hqn='';   /* 7·8번째 = 본사재고 · 본사 적정재고 (2026-12-17) */   /* 4번째 = 적정재고(safeStockMap) · 5번째 = 발주목록에 올린 품목(poReqCodes) — 2026-10-02 · 6번째 = 발주서 미입고 줄(poOpenLines) — 2026-10-22 */
    function done(bad){
      if(bad) ok=false;
      if(--left) return;
      _d2StkBusy=false;
      var w=_d2StkWait; _d2StkWait=[];
      if(!ok){ D2_STOCK=null; D2_MAINCD=null; return; }   /* 실패 — 캐시하지 않는다(다음 조회에서 재시도) */
      D2_STOCK=m; D2_MAINCD=mc; D2_SAFE=sf; D2_REQ=rq; D2_PO=d2PoBuild(po); D2_HQ=hq; D2_HQSAFE=hqs; D2_HQNM=hqn;
      w.forEach(function(f){ try{ f(); }catch(e){} });
    }
    function fail(){ done(true); }
    /* ★재고현황(stockStatusList)이 아니라 <가벼운 전용 조회>를 부른다 (2026-08-07 속도개선).
         근거(수불원장 입고−출고)는 똑같고, 화면에 안 쓰는 extQtys 만 안 만든다.
         실측 664ms → 29ms. 값이 어긋날 일은 없다 — 같은 원장을 같은 규칙으로 더한다. */
    /* ★현재고 = 보고 있는 납기일(끝날짜)까지 (2026-11-04 사용자 「납기일 11-04 화면이면 11-04 출고까지만 빠진 재고로」).
         종전에는 기준일 없이 원장 전체라, 하루 전 오후에 올라온 다음 날 발주현황표 출고까지 미리 빠져 있었다.
         끝날짜가 비면(전체 조회) 종전대로 원장 전체. 적정재고 「미달」도 이 숫자로 판정한다. */
    var _asOf=((document.getElementById('d2DateTo')||{}).value||'').replace(/-/g,'');
    fetch(CTX+'/prod/stockQtyMap.do', { method:'POST', credentials:'same-origin',
            headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:(_asOf?('asOfDt='+_asOf):'') })
      .then(function(r){ return r.json(); })
      .then(function(j){ ((j&&j.data)||[]).forEach(function(o){
              var c=(''+(o.prodCd||'')).trim();
              if(c) m[c]={ q:(+o.curQty||0), i:(+o.inQty||0) }; }); done(); })
      .catch(fail);
    /* 본사재고 (2026-12-17) — 창고별 재고에서 본사 창고 것만. 실패해도 전체 실패로 치지 않는다(그때는 「본 n」 줄이 안 보일 뿐) */
    fetch(CTX+'/prod/whStockList.do', { method:'POST', credentials:'same-origin',
            headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'findData=&asOfDt='+_asOf })
      .then(function(r){ return r.json(); })
      .then(function(j){ var wh=(j&&j.wh)||[], set={}, nm=[];
              wh.forEach(function(w){ if(w.hqYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm||w.whCd); } });
              if(!nm.length) wh.forEach(function(w){ if(w.defaultYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm||w.whCd); } });
              var x={}; ((j&&j.data)||[]).forEach(function(o){ var c=(''+(o.prodCd||'')).trim(); if(c && set[o.whCd]) x[c]=(x[c]||0)+(+o.curQty||0); });
              var ord={}, wm={}; wh.forEach(function(w,i){ ord[w.whCd]={ i:i, nm:(w.whNm||w.whCd) }; });
              ((j&&j.data)||[]).forEach(function(o){ var c=(''+(o.prodCd||'')).trim(), q=(+o.curQty||0), w=ord[o.whCd]; if(!c || !q) return;
                (wm[c]=wm[c]||[]).push({ i:(w?w.i:999), nm:(w?w.nm:o.whCd), q:q, hq:!!set[o.whCd] }); });
              Object.keys(wm).forEach(function(k){ wm[k].sort(function(a,b){ return a.i-b.i; }); });
              D2_WHQ=wm; D2_WHLIST=wh.filter(function(w){ return w.useYn!=='N'; }).map(function(w){ return { nm:(w.whNm||w.whCd), hq:!!set[w.whCd] }; });
              hq=x; hqn=nm.join(' · '); done(); })
      .catch(function(){ done(); });
    fetch(CTX+'/prod/safeHqMap.do', { method:'POST', credentials:'same-origin',
            headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ if(j && j.ok==='Y') hqs=(j.data||{}); done(); })
      .catch(function(){ done(); });
    /* 발주목록에 올린 품목 (2026-10-02) — 바탕색용. 실패해도 전체 실패로 치지 않는다(그때는 미달이 전부 주황으로 보인다) */
    fetch(CTX+'/mangr/poReqCodes.do', { method:'POST', credentials:'same-origin',
            headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ ((j&&j.data)||[]).forEach(function(o){
              var c=(''+(o.prodCd||'')).trim(); if(c) rq[c]=(o.regYn==='Y'?'Y':'N'); }); done(); })
      .catch(function(){ done(); });
    /* 발주서 미입고 줄 (2026-10-22) — 「적정」 칸 초록·📦배지용. 실패해도 전체 실패로 치지 않는다 */
    fetch(CTX+'/mangr/poOpenLines.do', { method:'POST', credentials:'same-origin',
            headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ po=((j&&j.data)||[]); done(); })
      .catch(function(){ done(); });
    /* 적정재고 (2026-10-02) — ★실패해도 전체 실패로 치지 않는다 : 적정재고가 안 와도 현재고는 보여야 한다(옛 서버면 이 주소가 없다) */
    fetch(CTX+'/prod/safeStockMap.do', { method:'POST', credentials:'same-origin',
            headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){ ((j&&j.data)||[]).forEach(function(o){
              var c=(''+(o.prodCd||'')).trim(); if(c) sf[c]=(+o.safeStock||0); }); done(); })
      .catch(function(){ done(); });
    /* 매칭코드 → 주코드. 재고는 주코드로만 쌓이므로(원장 PROD_CD) 이 표가 없으면
       매칭코드 줄은 영영 빈칸이다. '매칭'과 '연결' 둘 다 같은 구실을 하므로 함께 읽는다. */
    ['/prod/extItemList.do','/prod/xrefList.do'].forEach(function(u){
      fetch(CTX+u, { method:'POST', credentials:'same-origin',
              headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
        .then(function(r){ return r.json(); })
        .then(function(j){ ((j&&j.data)||[]).forEach(function(o){
                var e=(''+(o.extItemCd||'')).trim(), p=(''+(o.prodCd||'')).trim();
                if(e && p && !mc[e]) mc[e]=p; }); done(); })
        .catch(fail);
    });
  }
  /* 현재고 칸.
     · 그 코드로 재고가 잡혀 있으면 그대로.
     · 매칭코드면 재고가 <주코드>에 있다 — 그 값을 대신 보여주고 어디 재고인지 밝힌다
       (2026-08-07 "그런 찾아서 -82를 해야할것같은데"). 같은 주코드를 쓰는 줄이 여럿이면
       같은 숫자가 되풀이되는데, 실제로 같은 재고를 나눠 쓰는 것이므로 그게 맞다.
     · 어느 쪽도 아니면 '·' — 0으로 쓰면 '재고 없음' 으로 잘못 읽힌다. */
  /* fld : 'q'=현재고, 'i'=입고. 입고도 재고와 <똑같이> 주코드를 타고 찾는다
     (2026-08-07 "입고수량도 같이 같은 매칭") — 매입은 언제나 주코드로 들어오므로
     매칭코드 줄에서 입고를 보려면 주코드 쪽을 볼 수밖에 없다. */
  /* 숫자만 필요할 때(엑셀 출력) — 화면 칸(d2StockCell)과 <같은 규칙>으로 값을 고른다.
     매칭코드면 주코드 재고를 대신 본다. 어느 쪽도 없으면 null(빈칸). */
  /* ★★[2026-09-10] 매칭코드면 «언제나» 주코드 재고를 본다 — 종전에는 <그 코드 자체에 재고가 잡혀 있으면>
       그걸 먼저 썼다. 평소에는 서브코드에 재고가 없어 티가 안 났지만, 서브코드로 매입·재고조정이
       잘못 들어가면 그 코드에 재고가 생겨 **같은 품목인데 화면마다 다른 숫자**가 나온다 :
         실측 2026-09-10 — 서브 1000791735 조정 +157 · 주코드 9904013072 −145
         → 납기현황표 157 / 품목별재고현황 −145 (사용자 지적 「대시보드 157로 나오네요」).
     ⇒ **재고의 주인은 주코드다.** 품목별재고현황(대표코드로 바꿔 조회)과 규칙을 맞춘다.
     ⚠주코드 쪽에 아무 것도 없을 때만 제 코드 값으로 물러선다(있는 자료를 감추지 않으려고).
     ⚠서브코드에 남은 재고는 «갈라진 자국»이다 — 화면을 맞춘다고 사라지지 않는다. 조정을 되돌려 주코드로 다시 넣어야 한다. */
  function d2StockMain(c){ return (D2_MAINCD && D2_MAINCD[c]) ? D2_MAINCD[c] : ''; }
  function d2StockQty(code){
    var c=(''+(code||'')).trim();
    if(!D2_STOCK || !c) return null;
    var main=d2StockMain(c);
    var o = main ? D2_STOCK[main] : null;
    if(o==null) o=D2_STOCK[c];
    return (o==null) ? null : (+o.q||0);
  }
  function d2StockCell(code, fld){
    fld = fld || 'q';
    var c=(''+(code||'')).trim();
    if(!D2_STOCK || !c) return '<td class="num tight" style="color:#c3ccd4">·</td>';
    var main=d2StockMain(c), o = main ? D2_STOCK[main] : null;
    if(o==null){ if(main) main=''; o=D2_STOCK[c]; }   /* 주코드에 아무 것도 없으면 제 코드라도(그때는 「주」 표시 없음) */
    if(o==null) return '<td class="num tight" style="color:#c3ccd4" title="이 코드로도, 주코드로도 재고가 잡혀 있지 않습니다.">·</td>';
    var v=(+o[fld]||0), isQ=(fld==='q');
    var what = isQ ? '재고' : '입고';
    var tip = main ? ('이 코드는 매칭코드입니다. '+what+'는 주코드 '+main+' 에 잡혀 있어 그 값을 보여줍니다.')
                   : '재고현황과 같은 근거(수불원장)입니다.';
    var col = isQ ? (v<0?'#c0392b':'#137a6c') : '#137a6c';
    return '<td class="num tight" style="font-weight:700;color:'+col+(isQ?';cursor:help':'')+'" title="'+d2Esc(tip)+(isQ ? '&#10;현재고 '+d2Num(v)+d2WhTip(c,false) : '')+'">'
         + (v===0 && !isQ ? '<span style="color:#c3ccd4;font-weight:400">0</span>' : d2Num(v))
         + (main ? ' <span style="font-size:12.5px;font-weight:600;color:#7d8a96;padding:0 2px;cursor:help">주</span>' : '')   /* ★「주」 글자 키움 (2026-09-10 「주 글자 조금 크게, 팁이 잘 선택 안 돼서」 — 10px 은 마우스가 안 걸렸다) */
         + '</td>';
  }
  function d2Num(n){ return (Math.round(n||0)).toLocaleString(); }
  function d2Num0(n){ return (Math.round(n||0)===0) ? '' : d2Num(n); }   // 0은 빈칸 표시
  /* 품목코드 칸 (2026-12-24) — 상품 사진이 있으면 코드 앞에 작은 그림(prod-photo-view.js · 누르면 크게). 사진 정보가 늦게 오면 그 파일이 data-ppc 칸에 끼워 넣는다 */
  function d2CodeTd(c){ var k=(''+(c==null?'':c)).trim(); return '<td'+(k?' data-ppc="'+d2Esc(k)+'"':'')+'>'+((k && window.ppvThumb)?window.ppvThumb(k):'')+d2Esc(c)+'</td>'; }
  function d2Esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
  function d2Set(id,html){ var e=document.getElementById(id); if(e) e.innerHTML=html; }
  function d2OpenCal(el){ try{ if(el && el.showPicker) el.showPicker(); }catch(e){} }
  function d2Toast(html){
    var t=document.getElementById('d2Toast'); if(!t) return;
    t.innerHTML=html; t.style.display='block';
    clearTimeout(t._tm); t._tm=setTimeout(function(){ t.style.display='none'; }, 3200);
  }
  /* 조회 중 안내 — d2Load() 시작에 켜고 d2Render() 에서 끈다.
     모든 조회 경로(단일일자·기간·오류)가 마지막에 d2Render() 로 수렴하므로 해제 지점은 한 곳이면 된다.
     응답이 끝내 오지 않는 경우 대비 20초 자동 해제 */
  var _d2LoadingTmr=null, _d2LoadT0=0, _d2LoadTick=null, _d2Step={ done:0, all:0 };
  /* ★단계·걸린 초 (2026-11-24 사용자 「납기현황표도 진행바 확인해줘」) — 조회 4개(분류표·현재배치·직전배치·차수이력, 기간은 3개)를 동시에 부르므로
       「받은 조회 n/4」 로 보인다. 다 받으면 「표를 그리는 중」 으로 바꾸고 한 박자 쉰 뒤 그린다(d2LoadRenderSoon) — 그리는 동안 화면이 멈춰도 무엇을 하는지 보이게. */
  function d2LoadingSub(){
    var sec=_d2LoadT0 ? Math.floor((Date.now()-_d2LoadT0)/1000) : 0;
    var t=(_d2Step.all ? ('받은 조회 '+_d2Step.done+' / '+_d2Step.all) : '')+(sec>=1 ? ((_d2Step.all?' · ':'')+sec+'초') : '');
    d2Set('d2LoadingSub', t);
  }
  function d2LoadStep(all){ _d2Step={ done:0, all:all }; d2LoadingSub(); }
  function d2LoadStepDone(){ if(_d2Step.done<_d2Step.all) _d2Step.done++; d2LoadingSub(); }
  function d2LoadRenderSoon(fn){ d2Set('d2LoadingMsg', '표를 그리는 중…'); setTimeout(fn, 30); }
  function d2LoadingOn(msg){
    var o=document.getElementById('d2Loading'); if(!o) return;
    d2Set('d2LoadingMsg', msg || '출고현황 자료를 불러오는 중입니다…');
    _d2LoadT0=Date.now(); _d2Step={ done:0, all:0 }; d2LoadingSub();
    clearInterval(_d2LoadTick); _d2LoadTick=setInterval(d2LoadingSub, 500);
    o.classList.add('on');
    clearTimeout(_d2LoadingTmr);
    _d2LoadingTmr=setTimeout(d2LoadingOff, 60000);   /* 응답이 끝내 안 올 때의 안전장치 — 종전 20초는 긴 기간 조회에서 다 받기 전에 꺼질 수 있어 60초로 (2026-11-24) */
  }
  function d2LoadingOff(){
    var o=document.getElementById('d2Loading'); if(o) o.classList.remove('on');
    clearTimeout(_d2LoadingTmr); _d2LoadingTmr=null;
    clearInterval(_d2LoadTick); _d2LoadTick=null; _d2LoadT0=0;
  }


  // ── 상단/툴바 액션버튼: 데시보드1 기능을 화면 전환 없이 그 자리에서 실행 (동일 출처 iframe)
  //    · 미리보기 모달(ssPvOverlay 등)은 숨겨진 데시보드1 패널 안에 있어 부모 body 로 옮겨서 표시(fixed 오버레이라 화면은 데시보드2 유지)
  //    · 실행 전 데시보드1의 출고일자를 데시보드2 선택일자와 동기화(단일 일자일 때)
  function d2Go(act){
    var p=null;
    try{ if(window.parent && window.parent!==window && window.parent.logiGo) p=window.parent; }catch(e){}
    if(!p){ d2Toast('⚠️ 물류관리 메인(사이드바) 안에서 열었을 때만 동작합니다.'); return; }
    function lift(id){ try{ var el=p.document.getElementById(id); if(el && el.parentNode!==p.document.body) p.document.body.appendChild(el); }catch(e){} }
    /* ★업로드 모달은 아래 '날짜 동기화(재조회)'보다 먼저 연다 — 2026-07-29.
         재조회가 걸리면 그 사이 조회중 안내가 뜨고 모달이 늦게 떠서 "안 눌렸다"로 보였다.
         모달은 조회 결과와 무관(엑셀 미리보기)하므로 먼저 열어도 안전하다. */
    if(act==='upload'){
      lift('ssPvOverlay');
      if(p.ssPvOpen) p.ssPvOpen(true);
      else { var e0=p.document.getElementById('ssFile'); if(e0) e0.click(); }   // 구버전 폴백
    }
    try{
      var f=(document.getElementById('d2DateFrom')||{}).value||'';
      var t=(document.getElementById('d2DateTo')||{}).value||'';
      if(f && f===t){
        var df=p.document.getElementById('ssDateFrom'), dt=p.document.getElementById('ssDateTo');
        if(df && dt && (df.value!==f || dt.value!==f)){ df.value=f; dt.value=f; if(p.ssLoadShipoutFromDB) p.ssLoadShipoutFromDB(); }
      }
    }catch(e){}
    try{
      // 업로드(act==='upload')는 위에서 이미 처리했다 — 탐색기부터 열지 않고 미리보기 모달을 연다(2026-07-26 사용자).
      //   ssPvOpen(true) → ssHistRefresh → 지정 폴더 스캔(최신순) → 최신 파일 자동 표시.
      if(act==='sales'){ lift('ssSalesPvOverlay'); var e2=p.document.getElementById('ssSalesFile'); if(e2) e2.click(); }
      else if(act==='cost'){ lift('ssCostPvOverlay'); var e3=p.document.getElementById('ssCostFile'); if(e3) e3.click(); }
      else if(act==='save' && p.ssSaveData) p.ssSaveData();
      else if(act==='zoneprint') d2DownloadByZone();
      else if(act==='additem' && p.ssAddItem) p.ssAddItem();
      else if(act==='addzone' && p.ssAddZone) p.ssAddZone();
      else if(act==='clear' && p.ssClearAll) p.ssClearAll();
    }catch(e){}
  }
  // 출력 디스패처 — 형식 선택(출고장별/품목별) × 모드(일자별/합계)
  // 출력물선택 메뉴 — 바깥을 누르거나 Esc 면 닫힌다
  function d2OutShow(on){
    var m=document.getElementById('d2OutMenu'), b=document.getElementById('d2OutBtn');
    if(!m || !b) return;
    m.classList.toggle('on', on); b.setAttribute('aria-expanded', on?'true':'false');
  }
  function d2OutToggle(){ d2OutShow(!document.getElementById('d2OutMenu').classList.contains('on')); }
  function d2OutPick(k){ d2OutShow(false); if(k==='wh') d2DownloadWhStock(); else d2Download(k); }
  document.addEventListener('click', function(e){ var x=document.getElementById('d2OutBox'); if(x && !x.contains(e.target)) d2OutShow(false); }, true);
  document.addEventListener('keydown', function(e){ if(e.key==='Escape') d2OutShow(false); });
  function d2Download(mode){
    var fmt=(document.getElementById('d2PrintFmt')||{}).value||'zone';
    if(fmt==='item') d2DownloadByItem(mode);
    else if(fmt==='biz') d2DownloadByBiz(mode);
    else if(fmt==='zoneitem') d2DownloadByZoneItem(mode);
    else if(fmt==='matrix') d2DownloadByMatrix(mode);   // 출고장(행) × 품목(열) 가로표 — 2026-08-28
    else d2DownloadByZone(mode);
  }

  // ── 출고장 출고 삭제 (소프트 삭제 · 이력 보존) — 출고일자+출고장(DC_CD+INWH) 선택 후 활성분 ACTION_YN='D'
  function d2DelOpen(){
    if(!D2_DATA || !D2_DATA.length){ d2Toast('⚠️ 먼저 조회하세요. (삭제할 데이터가 없습니다)'); return; }
    var dates={}; D2_DATA.forEach(function(r){ if(r.date) dates[r.date]=1; });
    var dsel=document.getElementById('d2DelDate');
    var ds=Object.keys(dates).sort().reverse();
    dsel.innerHTML=ds.map(function(d){ return '<option value="'+d2Esc(d)+'">'+d2Esc(d)+'</option>'; }).join('');
    var f=(document.getElementById('d2DateFrom')||{}).value||''; if(f && ds.indexOf(f)>=0) dsel.value=f;
    d2DelFillZones();
    document.getElementById('d2DelOverlay').style.display='flex';
  }
  // 선택 출고일자에 존재하는 출고장만 채움 (dcCd+inwh 보관)
  function d2DelFillZones(){
    d2DelCancelConfirm();   // 선택 바뀌면 확인 메시지 닫기
    var dt=(document.getElementById('d2DelDate')||{}).value||'';
    var zmap={};
    /* ⚠직송 낱알(… 직송)은 목록에서 버린다(2026-08-30) — 서버 삭제키가 (dcCd+inwh)라 직송 행만 골라 지울 수 없고,
       inwh 가 겹치는 배송 입고장을 지우면 그 입고장의 직송 행도 함께 내려간다(종전과 같은 동작). */
    D2_DATA.forEach(function(r){ if((r.date||D2_TODAY)!==dt) return; if(!r.zone) return; if(/\s직송$/.test(r.zone)) return; if(!zmap[r.zone]) zmap[r.zone]={dcCd:(r.dcCd||''), inwh:(r.inwh||'')}; });
    window._d2DelZmap=zmap;
    var zsel=document.getElementById('d2DelZone');
    var names=Object.keys(zmap).sort(function(a,b){ return a.localeCompare(b,'ko'); });
    zsel.innerHTML = names.length
      ? names.map(function(z){ var m=zmap[z]; return '<option value="'+d2Esc(z)+'">'+d2Esc(z)+(m.dcCd?(' ('+d2Esc(m.dcCd)+(m.inwh?('-'+d2Esc(m.inwh)):'')+')'):'')+'</option>'; }).join('')
      : '<option value="">(해당 일자에 출고장 없음)</option>';
  }
  function d2DelClose(){ var o=document.getElementById('d2DelOverlay'); if(o) o.style.display='none'; d2DelCancelConfirm(); }
  function d2DelCancelConfirm(){ var b=document.getElementById('d2DelConfirmBox'); if(b) b.style.display='none'; window._d2DelPending=null; }
  // 1단계: 검증 후 인라인 확인 메시지 표시
  function d2DelDo(){
    var dt=(document.getElementById('d2DelDate')||{}).value||'';
    var zsel=document.getElementById('d2DelZone');
    var zlabel=(zsel&&zsel.value)||'';
    var m=(window._d2DelZmap||{})[zlabel]||{};
    var dcCd=m.dcCd||'', inwh=m.inwh||'';
    if(!dt){ d2Toast('⚠️ 출고일자를 선택하세요.'); return; }
    if(!zlabel){ d2Toast('⚠️ 출고장을 선택하세요.'); return; }
    if(!dcCd){ d2Toast('⚠️ 물류센터코드가 없어 안전상 삭제할 수 없습니다.'); return; }
    window._d2DelPending={ dcCd:dcCd, inwh:inwh, dt:dt, label:zlabel };
    d2Set('d2DelConfirmMsg', '⚠️ 출고일자 <u>'+d2Esc(dt)+'</u> 의 출고장 "<b>'+d2Esc(zlabel)+'</b>" 출고분을 삭제하시겠습니까?');
    var box=document.getElementById('d2DelConfirmBox'); if(box) box.style.display='block';
  }
  // 그리드 출고장 헤더의 🗑️ 클릭 → 삭제 모달을 해당 출고일자·출고장으로 맞춰 열고 인라인 확인 표시
  function d2DelZoneFromGrid(el){
    var dt=el.getAttribute('data-dt')||'', cd=el.getAttribute('data-cd')||'', iw=el.getAttribute('data-iw')||'', zn=el.getAttribute('data-zn')||'';
    if(!cd){ d2Toast('⚠️ 물류센터코드가 없어 삭제할 수 없습니다.'); return; }
    if(!dt){ d2Toast('⚠️ 출고일자를 확인할 수 없습니다.'); return; }
    d2DelOpen();
    var dsel=document.getElementById('d2DelDate');
    if(dsel){ var hasD=false,i; for(i=0;i<dsel.options.length;i++){ if(dsel.options[i].value===dt){ hasD=true; break; } }
      if(!hasD){ var od=document.createElement('option'); od.value=dt; od.text=dt; dsel.appendChild(od); }
      dsel.value=dt; }
    d2DelFillZones();
    var zsel=document.getElementById('d2DelZone');
    if(zsel){ var hasZ=false,k; for(k=0;k<zsel.options.length;k++){ if(zsel.options[k].value===zn){ hasZ=true; break; } }
      if(!hasZ){ window._d2DelZmap=window._d2DelZmap||{}; window._d2DelZmap[zn]={dcCd:cd,inwh:iw};
        var oz=document.createElement('option'); oz.value=zn; oz.text=zn+' ('+cd+(iw?('-'+iw):'')+')'; zsel.appendChild(oz); }
      zsel.value=zn; }
    d2DelDo();   // 검증 + 인라인 확인 메시지
  }

  // 2단계: 실제 삭제 실행
  function d2DelExec(){
    var pd=window._d2DelPending; if(!pd){ d2DelCancelConfirm(); return; }
    fetch(CTX+'/shipout/deleteShipoutZone.do', {
      method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin',
      body:'dcCd='+encodeURIComponent(pd.dcCd)+'&inwh='+encodeURIComponent(pd.inwh)+'&shpoutDt='+encodeURIComponent(pd.dt)
    })
    .then(function(r){ return r.text(); })
    .then(function(txt){ var j; try{ j=JSON.parse(txt); }catch(e){ j=null; }
      if(j && j.ok){
        d2DelClose();
        if((+j.count||0)>0) d2Toast('🗑️ 삭제 완료 · '+(j.count||0)+'행 (출고장 '+pd.label+' · '+pd.dt+')'+(j.stockErr?'<br>⚠ 재고 반영 실패 — [출고반영 재집계]를 눌러 주세요 : '+String(j.stockErr).replace(/[<>]/g,'').slice(0,120):(j.stockSync!=null?' · 재고 반영됨':'')));
        else d2Toast('ℹ️ 삭제할 활성 출고분이 없습니다 (출고장 '+pd.label+' · '+pd.dt+')');
        d2Load();
      } else { d2Toast('⚠️ 삭제 실패: '+((j&&j.msg)||txt||'오류').toString().replace(/[<>]/g,'').slice(0,150)); }
    })
    .catch(function(e){ d2Toast('⚠️ 삭제 통신오류: '+e.message); });
  }

  /* Ctrl+Del · Ctrl+D 단축키는 없앴다 (2026-12-25 사용자) — 출고장 앞 체크칸 + 위쪽 [출고자료변경] 단추로 한다. */

  /* ── 선택 출고장 관리 (2026-12-25) ─────────────────────────────────────────────
       Ctrl+Del 은 모든 출고장에 🗑 를 켠다. 이쪽은 <고른 출고장 하나>만 —
       출고장 칸에 마우스를 두거나 눌러 둔 채 Ctrl+D → 그 칸에 [⚙ 변경·삭제] 단추 → 창에서
       이력(납기일자·출고장·출고일자) 보기 · 삭제 · 삭제분 복구 · 출고일자 변경. 납기일자는 안 바꾼다. */
  var _d2MngSel=null, _d2Mng=null, _d2MngRows=[], _d2MngPend=null;
  /* 출고장 앞 체크칸 — 하나만 고를 수 있다(다른 칸을 체크하면 앞의 것은 풀린다). 다시 그려도 체크가 남게 키(출고장+날짜)로 기억한다. */
  function d2MngIsSel(zn, dt){ return !!(_d2MngSel && _d2MngSel.zn===zn && _d2MngSel.dt===dt); }
  function d2MngChk(el){
    var td=el.closest ? el.closest('td.zone') : null; if(!td) return;
    var a=document.querySelectorAll('table.d2-tb td.zone .z-chk'), i;
    for(i=0;i<a.length;i++){ if(a[i]!==el) a[i].checked=false; }
    var b=document.querySelectorAll('table.d2-tb td.zone.zsel'); for(i=0;i<b.length;i++) b[i].classList.remove('zsel');
    if(el.checked){ _d2MngSel={ zn:td.getAttribute('data-z')||'', dt:td.getAttribute('data-dt')||'' }; td.classList.add('zsel'); }
    else _d2MngSel=null;
    d2MngBtnSync();
  }
  /* 단추는 화면에 체크된 칸이 있을 때만 눌린다 — 다시 조회해 그 출고장이 사라지면 비활성으로 돌아간다 */
  function d2MngBtnSync(){
    var on=!!document.querySelector('table.d2-tb td.zone .z-chk:checked'), btn=document.getElementById('d2MngBtn');
    if(btn){ btn.disabled=!on; btn.classList.toggle('on', on); }
  }
  /* 위쪽 [출고자료변경] 단추 — 체크한 출고장의 창을 연다 */
  function d2MngOpenSel(){
    var td=null, tds=document.querySelectorAll('table.d2-tb td.zone[data-z]'), i;
    if(_d2MngSel){ for(i=0;i<tds.length;i++){ if(tds[i].getAttribute('data-z')===_d2MngSel.zn && tds[i].getAttribute('data-dt')===_d2MngSel.dt){ td=tds[i]; break; } } }
    if(!td){ d2Toast('⚠️ 먼저 바꿀 출고장 앞의 체크칸을 하나 체크해 주세요.'); return; }
    if(!(td.getAttribute('data-cd')||'')){ d2Toast('⚠️ 이 줄은 물류센터코드가 없어 변경·삭제할 수 없습니다.'); return; }
    d2MngOpen(td);
  }
  function d2MngYmd(v){ v=(''+(v||'')).replace(/[^0-9]/g,''); return v.length>=8 ? (v.slice(0,4)+'-'+v.slice(4,6)+'-'+v.slice(6,8)) : ''; }
  function d2MngOpen(td){
    var zn=td.getAttribute('data-z')||'', cd=td.getAttribute('data-cd')||'', iw=td.getAttribute('data-iw')||'';
    var dlv=(td.getAttribute('data-dlv')||'').split(',').map(d2MngYmd).filter(function(x){ return x; }).sort();
    var dt=d2MngYmd(td.getAttribute('data-dt'));
    var lab=(typeof d2ZoneLabText==='function' ? (d2ZoneLabText(zn.replace(/\s*직송$/,''))||zn) : zn).replace(/\s*배송$/,'');
    _d2Mng={ zn:zn, dcCd:cd, inwh:iw, base:lab, code:cd+(iw?('-'+iw):''), label:lab+' ('+cd+(iw?('-'+iw):'')+')' };
    d2Set('d2MngTitle', '📝 출고자료변경 — '+d2Esc(_d2Mng.label));
    document.getElementById('d2MngFrom').value = dlv.length ? dlv[0] : dt;
    document.getElementById('d2MngTo').value   = dlv.length ? dlv[dlv.length-1] : dt;
    d2MngAskNo();
    document.getElementById('d2MngOverlay').style.display='flex';
    d2MngLoad();
  }
  /* ♻ 삭제 복구 — 지운 출고장은 표에서 사라져 체크할 수 없다 → 위쪽 단추로 <조회 기간의 삭제분 전부>를 연다 (2026-12-25) */
  function d2MngOpenDeleted(){
    var f=(document.getElementById('d2DateFrom')||{}).value||'', t=(document.getElementById('d2DateTo')||{}).value||'';
    if(!f || !t){ d2MngSay('⚠️ 먼저 납기일자를 넣어 주세요.'); return; }
    _d2Mng={ all:true, dcCd:'', inwh:'', base:'', code:'', label:'삭제된 출고장' };
    d2Set('d2MngTitle', '♻ 출고자료복구');
    document.getElementById('d2MngFrom').value=f; document.getElementById('d2MngTo').value=t;
    d2MngAskNo();
    document.getElementById('d2MngOverlay').style.display='flex';
    d2MngLoad();
  }
  /* 줄마다의 출고장 이름·코드 — 한 출고장 창에서는 고른 출고장, 삭제 복구 창에서는 그 줄의 것(「김해 1」= 센터명 축약 + 입고장) */
  function d2MngRowZone(r){
    if(_d2Mng && !_d2Mng.all) return { base:_d2Mng.base, code:_d2Mng.code, label:_d2Mng.label, dcCd:_d2Mng.dcCd, inwh:_d2Mng.inwh };
    var cd=(''+(r.dcCd||'')), iw=(''+(r.inwh||'')), nm=(''+(r.dcNm||cd)).replace(/\s*물류센터$|\s*센터$/,'');
    var base=nm+(iw?(' '+iw):''), code=cd+(iw?('-'+iw):'');
    return { base:base, code:code, label:base+' ('+code+')', dcCd:cd, inwh:iw };
  }
  function d2MngClose(){ var o=document.getElementById('d2MngOverlay'); if(o) o.style.display='none'; d2MngAskNo(); }
  function d2MngPost(url, o){
    var b=Object.keys(o).map(function(k){ return encodeURIComponent(k)+'='+encodeURIComponent(o[k]==null?'':o[k]); }).join('&');
    return fetch(CTX+url, { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin', body:b })
      .then(function(r){ return r.text(); }).then(function(t){ try{ return JSON.parse(t); }catch(e){ return { ok:false, msg:(t||'응답을 읽을 수 없습니다').replace(/<[^>]*>/g,'').slice(0,150) }; } });
  }
  function d2MngLoad(){
    if(!_d2Mng) return;
    var f=document.getElementById('d2MngFrom').value, t=document.getElementById('d2MngTo').value;
    if(!f || !t){ d2MngSay('⚠️ 납기일자를 넣어 주세요.'); return; }
    if(f>t){ var x=f; f=t; t=x; }
    d2Set('d2MngBody','<tr><td colspan="9" style="padding:18px;color:#8b96a1">불러오는 중…</td></tr>');
    d2MngPost('/shipout/zoneHist.do', { dcCd:_d2Mng.dcCd, inwh:_d2Mng.inwh, dlvDtFrom:f, dlvDtTo:t, actionYn:(_d2Mng.all?'D':'') }).then(function(j){
      if(!j || !j.ok){ _d2MngRows=[]; d2Set('d2MngBody','<tr><td colspan="9" style="padding:18px;color:#a5281c">불러오지 못했습니다 : '+d2Esc((j&&j.msg)||'오류')+'</td></tr>'); return; }
      _d2MngRows=j.data||[]; d2MngDraw(); d2MngLogDraw(j);
    }).catch(function(e){ d2Set('d2MngBody','<tr><td colspan="9" style="padding:18px;color:#a5281c">통신 오류 : '+d2Esc(e.message)+'</td></tr>'); });
  }
  function d2MngDraw(){
    var showN=(document.getElementById('d2MngN')||{}).checked, h='', nY=0, nD=0, nN=0;
    _d2MngRows.forEach(function(r, i){
      var st=r.actionYn||'';
      if(st==='Y') nY++; else if(st==='D') nD++; else nN++;
      if(st!=='Y' && st!=='D' && !showN) return;
      var tg = st==='Y' ? '<span class="tg tgY">사용 중</span>' : (st==='D' ? '<span class="tg tgD">삭제됨</span>' : '<span class="tg tgN">업로드 이력</span>');
      var act='';
      if(st==='Y') act='<button onclick="d2MngDtEdit('+i+')" title="납기일자는 그대로 두고 출고일자만 바꿉니다">출고일자 변경</button><button class="red" onclick="d2MngDel('+i+')">삭제</button>';
      else if(st==='D') act='<button class="grn" onclick="d2MngRestore('+i+')" title="삭제한 자료를 다시 살립니다">복구</button>';
      /* 출고장 칸 — 「김해 1」 굵게 + 배송(청록)·직송(빨강) 표 + 코드는 흐리게 (2026-12-25 「구분되게」) */
      var nJ=(+r.jikCnt||0), nB=(+r.rowCnt||0)-nJ, Z=d2MngRowZone(r);
      var zc='<b style="color:#0e6657;font-size:13.5px">'+d2Esc(Z.base)+'</b>'
        +(nB>0?' <span class="tg tgY">배송'+(nJ>0?(' '+nB+'줄'):'')+'</span>':'')
        +(nJ>0?' <span class="tg tgD">직송'+(nB>0?(' '+nJ+'줄'):'')+'</span>':'')
        +' <span style="color:#8b96a1;font-size:11.5px">'+d2Esc(Z.code)+'</span>';
      h+='<tr class="st'+d2Esc(st)+'"><td>'+d2Esc(d2MngYmd(r.dlvDt))+'</td><td style="text-align:left;background:#eef7f4">'+zc+'</td>'
        +'<td id="d2MngDt'+i+'"><b>'+d2Esc(d2MngYmd(r.shpoutDt))+'</b></td><td>'+tg+'</td>'
        +'<td class="r">'+d2Num(+r.rowCnt||0)+'</td><td class="r">'+d2Num(+r.qty||0)+'</td>'
        +'<td>'+d2Esc(r.uploadDttm||'')+'</td><td>'+d2Esc((r.updDttm||'')+(r.updUser?(' · '+r.updUser):''))+'</td>'
        +'<td id="d2MngAct'+i+'">'+act+'</td></tr>';
    });
    if(!h) h='<tr><td colspan="9" style="padding:18px;color:#8b96a1">'+(_d2Mng.all ? '이 납기일자 기간에는 삭제된 출고자료가 없습니다.' : _d2MngRows.length ? '사용 중이거나 삭제된 자료가 없습니다. (업로드 이력만 있습니다)' : '이 납기일자에는 이 출고장 자료가 없습니다.')+'</td></tr>';
    d2Set('d2MngBody', h);
    d2Set('d2MngCnt', '사용 중 '+nY+' · 삭제됨 '+nD+' · 업로드 이력 '+nN);
  }
  /* 변경 기록(TBL_SHIPOUT_ZONE_LOG) — 출고일자 변경은 전 → 후 날짜를 보여 준다. 표가 없으면(logOff) 그 사실을 알린다 */
  function d2MngLogDraw(j){
    if(j && j.logOff){ d2Set('d2MngLogCnt',''); d2Set('d2MngLogBody','<tr><td colspan="7" style="padding:12px;color:#a85a0c">기록용 표가 아직 없어 변경 기록이 남지 않습니다. (docs/sql/20261225_shipout_zone_log.sql 을 DB 에 한 번 실행해 주세요)</td></tr>'); return; }
    var a=(j&&j.log)||[], NM={S:'출고일자 변경',D:'삭제',R:'복구'}, h='';
    a.forEach(function(g){
      var gb=g.chgGb||'', b=d2MngYmd(g.befDt), f=d2MngYmd(g.aftDt);
      var gz=d2MngRowZone(g); if(_d2Mng && _d2Mng.all && !g.dcNm) gz.base='';   /* 이름을 못 찾으면 코드만 */
      var dt = gb==='S' ? ('<span style="color:#8b96a1">'+d2Esc(b)+'</span> → <b>'+d2Esc(f)+'</b>') : d2Esc(b||f);
      h+='<tr><td>'+d2Esc(g.regDttm||'')+'</td><td>'+d2Esc(d2MngYmd(g.dlvDt))+'</td><td style="text-align:left"><b style="color:#0e6657">'+d2Esc(gz.base)+'</b> <span style="color:#8b96a1;font-size:11.5px">'+d2Esc(gz.code)+'</span></td><td><span class="tg tg'+d2Esc(gb)+'">'+d2Esc(NM[gb]||gb)+'</span></td>'
        +'<td>'+dt+'</td><td>'+d2Num(+g.rowCnt||0)+'</td><td>'+d2Esc(g.regUser||'')+'</td></tr>';
    });
    d2Set('d2MngLogBody', h || '<tr><td colspan="7" style="padding:12px;color:#8b96a1">이 납기일자에는 변경 기록이 없습니다.</td></tr>');
    d2Set('d2MngLogCnt', a.length ? ('· '+a.length+'건') : '');
  }
  /* 창이 떠 있을 때의 안내는 <창 안>에 띄운다 — 아래쪽 토스트는 창 뒤에 가려 안 보였다 (2026-12-25) */
  var _d2MngMsgT=null;
  function d2MngSay(msg){
    var o=document.getElementById('d2MngOverlay'), m=document.getElementById('d2MngMsg');
    if(!o || !m || o.style.display==='none' || !o.style.display){ d2Toast(msg); return; }
    m.innerHTML=msg; m.style.display='block';
    if(_d2MngMsgT) clearTimeout(_d2MngMsgT);
    _d2MngMsgT=setTimeout(function(){ m.style.display='none'; }, 5000);
  }
  function d2MngAskNo(){ var b=document.getElementById('d2MngAsk'); if(b) b.style.display='none'; _d2MngPend=null; }
  function d2MngAskShow(msg, yes, fn){
    _d2MngPend=fn; d2Set('d2MngAskMsg', msg);
    var y=document.getElementById('d2MngAskYes'); if(y) y.textContent=yes;
    document.getElementById('d2MngAsk').style.display='block';
  }
  function d2MngAskGo(){ var fn=_d2MngPend; d2MngAskNo(); if(fn) fn(); }
  function d2MngDone(j, okMsg){
    if(j && j.ok){
      if((+j.count||0)>0) d2MngSay(okMsg+' · '+j.count+'줄'+(j.stockErr?'<br>⚠ 재고 반영 실패 — [출고반영 재집계]를 눌러 주세요':''));
      else d2MngSay('ℹ️ 바뀐 줄이 없습니다. (이미 처리됐을 수 있습니다)');
      d2MngLoad(); d2Load();
    } else d2MngSay('⚠️ '+d2Esc(((j&&j.msg)||'처리하지 못했습니다').toString().slice(0,160)));
  }
  function d2MngDel(i){
    var r=_d2MngRows[i]; if(!r) return;
    var sd=d2MngYmd(r.shpoutDt), Z=d2MngRowZone(r);
    d2MngAskShow('⚠️ 출고일자 <u>'+d2Esc(sd)+'</u> 의 "<b>'+d2Esc(Z.label)+'</b>" 출고분을 삭제하시겠습니까? (나중에 [복구]할 수 있습니다)', '예, 삭제합니다', function(){
      d2MngPost('/shipout/deleteShipoutZone.do', { dcCd:Z.dcCd, inwh:Z.inwh, shpoutDt:sd }).then(function(j){ d2MngDone(j, '🗑️ 삭제 완료'); })
        .catch(function(e){ d2MngSay('⚠️ 통신 오류 : '+d2Esc(e.message)); });
    });
  }
  function d2MngRestore(i){
    var r=_d2MngRows[i]; if(!r) return; var Z=d2MngRowZone(r);
    d2MngAskShow('납기일자 <u>'+d2Esc(d2MngYmd(r.dlvDt))+'</u> · 출고일자 <u>'+d2Esc(d2MngYmd(r.shpoutDt))+'</u> 의 "<b>'+d2Esc(Z.label)+'</b>" 삭제분을 복구하시겠습니까?', '예, 복구합니다', function(){
      d2MngPost('/shipout/zoneRestore.do', { dcCd:Z.dcCd, inwh:Z.inwh, dlvDt:d2MngYmd(r.dlvDt), shpoutDt:d2MngYmd(r.shpoutDt), jobSeq:r.jobSeq }).then(function(j){ d2MngDone(j, '♻️ 복구 완료'); })
        .catch(function(e){ d2MngSay('⚠️ 통신 오류 : '+d2Esc(e.message)); });
    });
  }
  function d2MngDtEdit(i){
    var r=_d2MngRows[i]; if(!r) return;
    d2MngAskNo();
    var cur=d2MngYmd(r.shpoutDt);
    d2Set('d2MngDt'+i, '<input type="date" id="d2MngDtIn'+i+'" value="'+d2Esc(cur)+'">');
    d2Set('d2MngAct'+i, '<button class="fill" onclick="d2MngDtSave('+i+')">저장</button><button onclick="d2MngDraw()">취소</button>');
    var el=document.getElementById('d2MngDtIn'+i); if(el){ try{ el.focus(); }catch(e){} }
  }
  function d2MngDtSave(i){
    var r=_d2MngRows[i]; if(!r) return;
    var cur=d2MngYmd(r.shpoutDt), nv=(document.getElementById('d2MngDtIn'+i)||{}).value||'';
    if(!nv){ d2MngSay('⚠️ 새 출고일자를 넣어 주세요.'); return; }
    if(nv===cur){ d2MngSay('ℹ️ 출고일자가 지금과 같습니다.'); return; }
    d2MngAskShow('납기일자 <u>'+d2Esc(d2MngYmd(r.dlvDt))+'</u> "<b>'+d2Esc(_d2Mng.label)+'</b>" 의 출고일자를 <u>'+d2Esc(cur)+'</u> → <u>'+d2Esc(nv)+'</u> 로 바꾸시겠습니까?', '예, 바꿉니다', function(){
      d2MngPost('/shipout/zoneShpoutDtChg.do', { dcCd:_d2Mng.dcCd, inwh:_d2Mng.inwh, dlvDt:d2MngYmd(r.dlvDt), shpoutDt:cur, shpoutDtTo:nv }).then(function(j){ d2MngDone(j, '📅 출고일자 변경 완료'); })
        .catch(function(e){ d2MngSay('⚠️ 통신 오류 : '+d2Esc(e.message)); });
    });
  }

  /* == 출고장 × 품목 가로표 엑셀 (2026-08-28 요청) ==============================
       모양 : 행 = 출고장, 열 = 품목. 열은 <사업장 단위>로 묶여 머리줄에 사업장명이 병합되어 얹힌다.
              한 장에 쭉 — 블록으로 자르지 않는다(2026-08-28 「한 장으로 나오되 가로를 줄이는 방법」).
       ★가로를 줄이는 규칙 : <아무 출고장도 내보내지 않는 품목 열>과 <아무것도 안 나가는 출고장 행>은 아예 뺀다.
         빈칸이 남는 것은 그 조합만 없는 것이라 정상 — 대신 아래 두 집계로 무엇이 몇 개인지 알 수 있게 한다.
       ★횡·종 집계 (2026-08-28 「출고장 몇 개, 품목 몇 개 나가는지 횡과 종으로」)
         · 오른쪽 : 합계(수량) · 품목수  → 이 출고장이 <몇 품목> 나가는가
         · 아래   : 합계(수량) · 출고장수 → 이 품목이 <몇 출고장> 나가는가 */
  function d2DownloadByMatrix(mode){
    mode = (mode==='daily') ? 'daily' : 'sum';
    var p=null;
    try{ if(window.parent && window.parent!==window && window.parent.ssLoadStyleXlsx) p=window.parent; }catch(e){}
    if(!p){ d2Toast('⚠️ 물류관리 메인(사이드바) 안에서 열었을 때만 동작합니다.'); return; }
    p.ssLoadStyleXlsx(function(XLSXS){
      var LIB = XLSXS || p.XLSX, styled = !!XLSXS;
      if(!LIB){ d2Toast('⚠️ 엑셀 모듈을 불러오지 못했습니다(인터넷 필요).'); return; }
      var from=(document.getElementById('d2DateFrom')||{}).value||'';
      var to=(document.getElementById('d2DateTo')||{}).value||'';
      var dlab=(from&&from===to)?from:(from+' ~ '+to);
      var aoa=[], merges=[], meta=[], maxW=1, made=0;
      /* ★gsMeta[행] = { 그 행에서 <사업장이 새로 시작되는> 열번호들 } (2026-08-28 요청
           「엑셀도 사업장별 선 구분 명확하게」) — 그 열의 왼쪽에 굵은 세로선을 그어
           어디부터 어디까지가 한 사업장인지 눈으로 끊기게 한다(화면 가로표와 같은 규칙).
         날짜별(daily) 모드는 구간마다 품목 구성이 달라 <행마다> 따로 들고 다녀야 한다. */
      var gsMeta=[], gsCur={};
      function push(row,ty){ aoa.push(row); meta.push(ty||''); gsMeta.push(gsCur); }
      /* ★[2026-09-03] 맨 위 <조회조건> 줄을 뺐다(요청) — 날짜는 바로 아래 날짜 배너에 이미 있고,
           KPI 숫자는 표 안의 합계·품목수·출고장수와 겹쳐 읽을 것만 늘렸다.
         ★같이 뺀 것 : 맨 아래 <현재고> 줄. 되살리려면 이 주석 자리와 rowStk 쪽을 함께 되돌릴 것.
           (2026-08-28 에 넣었던 것을 2026-09-03 에 뺀 것이라, 다시 넣어 달라는 요청이 오면 이 두 곳이다) */
      function buildSection(ag, dateHdr){
        var zones=d2ZonesSorted(ag).filter(function(zn){
          var rs=ag.zones[zn].rows;
          return Object.keys(rs).some(function(k){ return (+rs[k].qty||0)>0; });
        });
        if(!zones.length) return;
        /* 열 = <매칭명칭 x 품목> — 화면 가로표(d2RenderMatrixView)와 <같은 규칙>이어야 값이 안 어긋난다.
           매칭이 없는 사업장은 원래 사업장 이름 그대로. 같은 매칭·같은 품목은 한 칸으로 더한다. */
        var colMap={}, cols=[];
        zones.forEach(function(zn){
          var rs=ag.zones[zn].rows;
          Object.keys(rs).forEach(function(rk){
            var r=rs[rk]; if((+r.qty||0)<=0) return;
            var ik=(r.code ? r.code : ('NM:'+(r.name||'')));
            var ck=d2MtNm(r)+'\u0001'+ik;
            var c=colMap[ck];
            if(!c){ c=colMap[ck]={ ck:ck, biz:d2MtNm(r), code:(r.code||''), name:(r.name||''), keys:[], kset:{} }; cols.push(c); }
            if(!c.kset[rk]){ c.kset[rk]=1; c.keys.push(rk); }
          });
        });
        if(!cols.length) return;
        d2MxColSort(cols, ag, zones);   // 화면 가로표와 같은 차례(출고수량 많은 사업장부터)
        function colQty(rs, c){ var t=0; for(var i=0;i<c.keys.length;i++){ var x=rs[c.keys[i]]; if(x) t+=(+x.qty||0); } return t; }
        /* 맨 위 '출고장일자' 줄은 뺐다 (2026-08-28 요청) — 이 날짜 배너가 같은 내용을 이미 담고 있다 */
        push(['📅 '+(dateHdr||dlab)+' 납기     ※ 회색 칸 = 그 출고장에 그 품목이 없음'], 'datehdr');
        /* ★열 차례 : [0]출고장  [1]합계  [2]품목수  [3~]사업장·품목  (2026-08-28 「엑셀도 합계·품목수가 앞으로」)
             화면 가로표와 같은 차례다. 세 칸을 틀 고정하므로 옆으로 끝까지 밀어도 총량이 보인다.
           ⚠아래 서식 루프의 자리번호(1·2)와 !cols·!freeze(xSplit:3) 가 이 차례에 묶여 있다 — 바꾸면 같이 고칠 것. */
        var W=cols.length+3;
        if(W>maxW) maxW=W;
        var cTot=1, cCnt=2, cOff=3;                     // cOff = 첫 품목 열
        var r1=new Array(W); for(var i=0;i<W;i++) r1[i]='';
        r1[0]='구분';
        r1[cTot]='합계'; r1[cCnt]='품목수';
        merges.push({s:{r:aoa.length,c:cTot}, e:{r:aoa.length+1,c:cTot}});
        merges.push({s:{r:aoa.length,c:cCnt}, e:{r:aoa.length+1,c:cCnt}});
        /* 이 구간의 사업장 경계 열 — 첫 사업장은 뺀다(왼쪽이 이미 합계·품목수 칸 경계라 선이 겹친다) */
        gsCur={};
        for(var g0=1;g0<cols.length;g0++) if(cols[g0].biz!==cols[g0-1].biz) gsCur[g0+cOff]=1;
        var start=0, bz=cols[0].biz;
        for(var i2=0;i2<cols.length;i2++){
          if(cols[i2].biz!==bz){
            r1[start+cOff]=bz;
            if(i2-start>=2) merges.push({s:{r:aoa.length,c:start+cOff}, e:{r:aoa.length,c:i2-1+cOff}});
            start=i2; bz=cols[i2].biz;
          }
        }
        r1[start+cOff]=bz;
        if(cols.length-start>=2) merges.push({s:{r:aoa.length,c:start+cOff}, e:{r:aoa.length,c:cols.length-1+cOff}});
        push(r1,'bizhdr');
        /* ★품목명 앞의 (브랜드)를 뺀다 (2026-09-03 요청 「사업장명 밑에 품목명 중복된 내용은 빼고」) —
             바로 위 병합 머리줄이 이미 그 사업장(또는 매칭명)이라 같은 말이 두 번 적힌다.
           ★사업장 이름과 <상관없는> 괄호는 남긴다 — (휴폐업)·(신) 같은 표시까지 지우면 뜻이 달라진다.
             그래서 괄호 안 글자가 사업장 이름에 들어 있을 때만 뗀다. */
        function _shortNm(c){
          var nm=(''+(c.name||'')), bz=(''+(c.biz||'')).trim();
          var m=/^\(([^)]*)\)\s*/.exec(nm);
          if(!m || !m[1] || !bz) return nm;
          /* ★어느 쪽이 더 긴지 모른다 (2026-09-03 재지적) —
               매칭명 「배고픈덮밥」 · 품목 브랜드 「(배고픈덮밥이)」 처럼 <브랜드가 더 긴> 경우가 있어
               「사업장명이 브랜드를 포함」만 보면 안 걸린다. 양쪽 어느 방향이든 겹치면 뗀다.
             ★띄어쓰기는 무시한다 — 「배고픈 덮밥이」와 「배고픈덮밥이」가 섞여 있다.
             ★두 글자 미만은 보지 않는다 — 우연히 겹쳐 엉뚱한 괄호를 떼는 것을 막는다. */
          var a=m[1].replace(/\s+/g,''), b=bz.replace(/\s+/g,'');
          if(a.length>=2 && b.length>=2 && (b.indexOf(a)>=0 || a.indexOf(b)>=0)) nm=nm.slice(m[0].length);
          return nm;
        }
        /* ★품목코드는 상단 [품목코드] 체크에 따라 넣거나 뺀다 (2026-09-03 요청 「출력여부 조건으로」).
             칸 너비가 7 이라 코드 10자리가 들어가면 이름이 밀려 읽기 어렵다 — 그래서 기본은 뺀다.
           ★이름이 아예 없는 품목은 코드라도 적는다 — 빈 칸이면 무슨 열인지 알 길이 없다. */
        var _wc=d2PrintCodeOn();
        var r2=['출고장/품목','',''];
        cols.forEach(function(c){
          var nm=_shortNm(c);
          r2.push( (_wc && c.code) ? (nm ? (c.code+'('+nm+')') : c.code) : (nm || c.code || '') );
        });
        push(r2,'colhdr');
        var sums=cols.map(function(){ return 0; });
        /* ★배송·직송 나눔 누계 (2026-09-10 「하단 합계 위에 직송, 배송 합계 표시」) — 열별로 따로 더해 합계 줄 바로 위에 두 줄로 적는다.
             나눔 기준은 화면 합계 줄과 같다 : 출고장 이름이 「… 직송」이면 직송, 나머지는 배송. */
        var dSums=cols.map(function(){ return 0; }), jSums=cols.map(function(){ return 0; }), dTot=0, jTot=0, dItems={}, jItems={}, dZn=0, jZn=0;
        var zcnt=cols.map(function(){ return 0; });
        var grand=0, itemAll={};
        /* ★출고장을 대시보드처럼 <물류센터 묶음> 아래에 넣는다 (2026-08-28 요청).
             묶음 줄에는 그 묶음의 소계(열별 수량 · 합계 · 품목수)를 함께 적는다 — 화면의 ▼ 그룹 줄과 같은 뜻.
             묶음 순서는 화면의 [그룹순서] 설정(D2_GORD)을 그대로 따른다. */
        var groups={}, gOrder=[];
        zones.forEach(function(zn){ var g=(ag.zones[zn].dc||zn); if(!groups[g]){ groups[g]=[]; gOrder.push(g); } groups[g].push(zn); });
        gOrder.sort(function(a,b){
          var ia=D2_GORD.indexOf(a), ib=D2_GORD.indexOf(b);
          if(ia>=0&&ib>=0) return ia-ib;
          if(ia>=0) return -1; if(ib>=0) return 1;
          return a.localeCompare(b,'ko');
        });
        gOrder.forEach(function(g){
          /* 정렬 = 화면 가로표와 동일: 센터명으로 묶고 → 입고장 번호 → 같은 입고장이면 직송이 아래 (2026-09-01) */
          var gz=groups[g].slice().sort(function(a,b){
            var c=d2CenterNm(a).localeCompare(d2CenterNm(b),'ko'); if(c!==0) return c;
            var na=d2InwhNo(a), nb=d2InwhNo(b); if(na!==nb) return na-nb;   // ★입고장 번호 먼저(2026-09-01)
            var ja=/\s직송$/.test(a)?1:0, jb=/\s직송$/.test(b)?1:0; if(ja!==jb) return ja-jb;
            return a.localeCompare(b,'ko');
          });
          var gs=cols.map(function(){ return 0; }), gItems={}, lines=[];
          /* 센터 소계 — 화면 csub 와 같은 규칙(묶음 안 센터 여럿 + 그 센터 2줄 이상일 때만) (2026-08-30) */
          var _cCnt={}; gz.forEach(function(zn){ var c=d2CenterNm(zn); _cCnt[c]=(_cCnt[c]||0)+1; });
          var _cMulti=Object.keys(_cCnt).length>1;
          /* ★입고장 소계(isub)도 엑셀에 (2026-09-02 「연관 엑셀에도 적용」) — 화면과 같은 두 조건:
               ①그 입고장에 줄이 2개 이상 ②그 센터에 입고장이 2가지 이상. `_cIG` = 센터별 입고장 가짓수. */
          var _iCnt={}, _cIG={};
          gz.forEach(function(zn){ var k=d2InwhKey(zn); if(_iCnt[k]==null){ _iCnt[k]=0; var _c0=d2CenterNm(zn); _cIG[_c0]=(_cIG[_c0]||0)+1; } _iCnt[k]++; });
          function _splitOf(list){ var d=0,j=0; list.forEach(function(zn){ var t=ag.zones[zn].tot||0; if(/\s직송$/.test(zn)) j+=t; else d+=t; }); return d2BdxText(d,j); }
          var _cCur=null, _cs=cols.map(function(){ return 0; }), _cItems={}, _cTot=0, _cIdx=0, _cN=0, _cZl=[];
          var _iCur=null, _is=cols.map(function(){ return 0; }), _iItems={}, _iTot=0, _iIdx=0, _iN=0, _iZl=[];
          function _cFlushX(){
            if(_cCur!==null && _cMulti && _cCnt[_cCur]>1){
              /* 블록 맨 앞에 끼움(2026-09-02, 화면과 동일) — lines 는 나중에 행번호를 매기므로 splice 가 안전하다 */
              lines.splice(_cIdx, 0, { ty:'csub', row:['  '+_cCur+' 합계'+_splitOf(_cZl), _cTot||'', Object.keys(_cItems).length||''].concat(_cs.map(function(v){ return v||''; })) });
            }
            _cs=cols.map(function(){ return 0; }); _cItems={}; _cTot=0; _cN=0; _cZl=[];
          }
          /* ⚠_iFlushX 를 _cFlushX 보다 <먼저> 부를 것 — 나중에 부르면 입고장 소계가 다음 센터 영역으로 넘어간다.
               csub 는 _cIdx(≤_iIdx)에 끼우므로, 먼저 들어간 isub 를 오른쪽으로 밀 뿐 차례는 안 흐트러진다. */
          function _iFlushX(){
            if(_iCur!==null && _iCnt[_iCur]>1 && _cIG[d2CenterNm(_iZl[0])]>1){
              lines.splice(_iIdx, 0, { ty:'isub', row:['   '+d2ZoneBase(_iZl[0])+_splitOf(_iZl), _iTot||'', Object.keys(_iItems).length||''].concat(_is.map(function(v){ return v||''; })) });
            }
            _is=cols.map(function(){ return 0; }); _iItems={}; _iTot=0; _iN=0; _iZl=[];
          }
          gz.forEach(function(zn){
            var _zc=d2CenterNm(zn), _zi=d2InwhKey(zn);
            if(_iCur!==null && _zi!==_iCur) _iFlushX();
            if(_cCur!==null && _zc!==_cCur) _cFlushX();
            if(!_cN) _cIdx=lines.length;
            if(!_iN) _iIdx=lines.length;
            _cN++; _cCur=_zc; _cZl.push(zn); _iN++; _iCur=_zi; _iZl.push(zn);
            var rs=ag.zones[zn].rows, cells=[], rt=0, rc=0;
            var _jk=/\s직송$/.test(zn); if(_jk) jZn++; else dZn++;   // 배송·직송 나눔 + 곳수(2026-09-10)
            cols.forEach(function(c,ix){
              var q=colQty(rs,c);
              if(q>0){ sums[ix]+=q; zcnt[ix]++; gs[ix]+=q; _cs[ix]+=q; _is[ix]+=q; rt+=q; rc++; itemAll[c.ck]=1; gItems[c.ck]=1; _cItems[c.ck]=1; _iItems[c.ck]=1; if(_jk){ jSums[ix]+=q; jItems[c.ck]=1; } else { dSums[ix]+=q; dItems[c.ck]=1; } }
              cells.push(q>0 ? q : '');
            });
            grand+=rt; _cTot+=rt; _iTot+=rt; if(_jk) jTot+=rt; else dTot+=rt;
            /* 낱알 이름도 화면과 같은 표기 「오산 5 직송」 (2026-09-02) — 종전엔 내부 키(오산물류센터5 직송)가 그대로 나갔다.
               ★이름 옆 수량도 화면(td .z-qty)과 똑같이 붙인다(2026-09-02 「엑셀도 낱개 숫자」).
               ⚠값은 화면과 같은 <필터 무관 전체합>(ag.zones[zn].tot) — 옆 합계 칸(rt)은 필터가 걸리면 걸린 값이라 다를 수 있다. */
            lines.push({ ty:'body', row:['    '+d2ZoneLabText(zn)+'  '+d2Num(ag.zones[zn].tot||0), rt||'', rc||''].concat(cells) });
          });
          _iFlushX();   // 마지막 입고장 소계 — ★센터보다 먼저
          _cFlushX();   // 마지막 센터 소계
          var gTot=0; gs.forEach(function(v){ gTot+=v; });
          push(['▼ '+g+'   ('+gz.length+'개 출고장)'+_splitOf(gz), gTot||'', Object.keys(gItems).length||'']
                 .concat(gs.map(function(v){ return v||''; })), 'grp');
          lines.forEach(function(r){ push(r.row, r.ty); });
        });
        /* ★합계 줄 바로 위 : 배송 합계 · 직송 합계 (2026-09-10 요청). 직송이 하나도 없으면 직송 줄은 빈 값으로 나간다(줄은 그대로 — 자리 고정). */
        push(['배송 합계 ('+dZn+'곳)', dTot||'', Object.keys(dItems).length||'']
               .concat(dSums.map(function(v){ return v||''; })), 'sumD');
        push(['직송 합계 ('+jZn+'곳)', jTot||'', Object.keys(jItems).length||'']
               .concat(jSums.map(function(v){ return v||''; })), 'sumJ');
        push(['합계', grand||'', Object.keys(itemAll).length||'']
               .concat(sums.map(function(v){ return v||''; })), 'sum');
        push(['출고장수', zones.length, '']
               .concat(zcnt.map(function(v){ return v||''; })), 'zcnt');
        /* 현재고 줄은 2026-09-03 요청으로 뺐다 — 화면 가로표에는 그대로 있다(엑셀에서만 뺀 것). */
        push([], 'blank');
        push([], 'blank');
        made++;
      }
      if(mode==='daily'){
        var dset={}; (D2_DATA||[]).forEach(function(r){ var d=r.date||D2_TODAY; if(from&&d<from)return; if(to&&d>to)return; dset[d]=1; });
        Object.keys(dset).sort().forEach(function(d){
          buildSection(d2Aggregate(D2_DATA.filter(function(r){ return (r.date||D2_TODAY)===d; }), d, d), d);
        });
      } else {
        buildSection(d2Aggregate(), null);
      }
      if(!made){ d2Toast('⚠️ 출고량이 있는 자료가 없습니다.'); return; }
      var ws=LIB.utils.aoa_to_sheet(aoa);
      /* 품목 칸 폭 18 (2026-08-28 「품목 칸 폭도 조금 넓게」) — 14 에서는 품목명이 너무 잘게 접혔다.
         ⚠아래 머리줄 높이 계산의 '한 줄에 몇 자'(9자)도 이 폭에 맞춘 값이다 — 폭을 바꾸면 같이 바꿀 것. */
      /* 품목 칸 너비 7.5 (2026-09-03 — 5 → 7 → 6.5 → 7 → 7.5). 열이 많아 한 화면에 담으려고 좁힌 값이다.
         ⚠아래 머리줄 높이 계산의 '한 줄에 몇 자'(4자)도 이 너비에 맞춘 값이다 — 너비를 바꾸면 같이 바꿀 것. */
      var cw=[{wch:24},{wch:10},{wch:9}]; for(var i3=3;i3<maxW;i3++) cw.push({wch:7.5});
      ws['!cols']=cw;
      ws['!merges']=merges;
      /* ★틀 고정 — 출고장명 열(A)과 머리줄 3행을 얼려, 오른쪽으로 밀어도 <무엇의 값인지> 보이게 한다
           (2026-08-28 요청 「표시는 고정으로 우측으로 스크롤해도」).
         ⚠xlsx-js-style 1.2.0 원본에는 이 기능이 <없다> — assets/vendor/xlsx-js-style/xlsx.bundle.js 를
           우리가 고쳐 넣었다(파일 머리 주석 참고). 그 파일을 새 버전으로 갈아 끼우면 고정이 조용히 사라진다.
           인터넷 CDN 폴백본에도 이 수정이 없다(로컬 파일이 먼저 시도되므로 평소엔 문제 없다). */
      /* 조회조건 2줄이 앞에 붙었으므로 고정할 머리줄도 2줄 늘어난다(날짜배너·사업장·품목명 = 3+2=5) */
      /* 출고장·합계·품목수 3열(A~C)과 머리줄 5행을 얼린다 — 앞으로 옮긴 두 칸도 같이 고정(2026-08-28) */
      /* 얼릴 머리줄 : 날짜배너 + 사업장 + 품목명 = 3줄.
         ⚠2026-09-03 에 위 <조회조건 2줄>을 빼면서 5 → 3 으로 줄였다. 줄을 더하거나 빼면 여기도 같이. */
      ws['!freeze']={xSplit:3, ySplit:3, topLeftCell:'D4', activePane:'bottomRight', state:'frozen'};
      /* ★인쇄 설정을 파일에 박아 둔다 (2026-09-03 요청) — 받는 사람이 매번 [가로]·[배율]·[여백]을
           손으로 맞추지 않게. 열이 수십 개라 세로·100% 로는 종이 여러 장으로 찢어진다.
         · 여백 단위는 <인치>다. 엑셀 대화상자는 cm 로 보여 준다 — 0.5cm = 0.197in.
         · 배율(scale)은 쓰지 않는다 — 아래 fitToPage(자동 맞춤)가 대신 정한다.
         · paperSize 9 = A4.
         ⚠<pageSetup> 은 xlsx-js-style 원본이 안 써 준다 — assets/vendor/xlsx-js-style/xlsx.bundle.js 를
           우리가 고쳐 넣었다(파일 머리 주석). 그 파일을 갈아 끼우면 이 설정이 조용히 사라진다. */
      ws['!margins'] = { left:0.197, right:0.197, top:0.748, bottom:0.748, header:0.315, footer:0.315 };
      /* ★배율을 손으로 정하지 않고 <가로 4장에 맞춘다> (2026-09-03 요청 「최대 넓게, 4장 범위에서」).
           엑셀이 4장에 딱 들어가는 <가장 큰 배율>을 스스로 고른다 — 품목 수가 날마다 달라
           50%·55% 같은 고정값은 어떤 날은 넘치고 어떤 날은 쓸데없이 작았다.
         ★세로도 1장으로 묶는다 — <총 장수 = 가로 × 세로> 다.
           fitToHeight:0(무제한)으로 두었더니 가로 4 × 세로 2 = <8장>이 나왔다(2026-09-03 지적).
           4×1 로 묶어야 「4장 안에서 최대한 크게」가 된다.
         · fitToPage 를 켜면 scale 은 무시되므로 아예 주지 않는다.
         ⚠fitToPage 스위치(<pageSetUpPr>)도 원본이 안 써 준다 — 벤더 파일을 고쳐 넣었다(파일 머리 주석). */
      ws['!pageSetup'] = { orientation:'landscape', paperSize:9, fitToPage:true, fitToWidth:4, fitToHeight:1 };
      if(styled){
        var enc=LIB.utils.encode_cell;
        var LINE={style:'thin', color:{rgb:'9BA7B4'}};
        var box={top:LINE,bottom:LINE,left:LINE,right:LINE};
        var S={
          dateL:{ font:{bold:true,sz:12,color:{rgb:'1F2A37'}}, alignment:{horizontal:'left',vertical:'center'} },
          datehdr:{ fill:{fgColor:{rgb:'11161D'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:13}, alignment:{horizontal:'left',vertical:'center'} },
          /* 사업장명도 품목명처럼 줄바꿈해서 넣는다 (2026-08-28 요청) — 이름이 길면 한 줄로는 잘린다.
             ⚠병합된 칸은 엑셀이 높이를 자동으로 안 늘린다 → 아래에서 행 높이를 직접 준다. */
          bizhdr:{ fill:{fgColor:{rgb:'BDD7EE'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:10}, alignment:{horizontal:'center',vertical:'center',wrapText:true}, border:box },
          colhdr:{ fill:{fgColor:{rgb:'DEEAF6'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:10}, alignment:{horizontal:'center',vertical:'center',wrapText:true}, border:box },
          zoneL:{ font:{color:{rgb:'10161D'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          /* ★값이 있는 칸은 <흰 바탕 + 굵은 숫자>, 없는 칸은 <옅은 회색 바탕> (2026-08-28 요청).
             ⚠빈칸에 글자(-, · 등)를 넣지 않는다 — 넣으면 엑셀에서 합계·개수·필터가 그 글자를 세어 버린다. */
          num:{ font:{bold:true,color:{rgb:'1F2A37'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          none:{ fill:{fgColor:{rgb:'F1F3F5'}}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          grpNone:{ fill:{fgColor:{rgb:'0E6659'}}, border:box },
          rtot:{ fill:{fgColor:{rgb:'FFF2CC'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          rcnt:{ fill:{fgColor:{rgb:'E2EFDA'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          grpL:{ fill:{fgColor:{rgb:'137A6C'}}, font:{bold:true,color:{rgb:'FFFFFF'},sz:11}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          grpN:{ fill:{fgColor:{rgb:'137A6C'}}, font:{bold:true,color:{rgb:'FFFFFF'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          sumL:{ fill:{fgColor:{rgb:'F2F2F2'}}, font:{bold:true,color:{rgb:'1F2A37'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          sumN:{ fill:{fgColor:{rgb:'F2F2F2'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          /* 배송·직송 합계 줄(2026-09-10) — 배송 = 옅은 파랑, 직송 = 옅은 주황(화면의 직송 표시와 같은 계열) */
          sumDL:{ fill:{fgColor:{rgb:'E8F1FB'}}, font:{bold:true,color:{rgb:'20415A'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          sumDN:{ fill:{fgColor:{rgb:'E8F1FB'}}, font:{bold:true,color:{rgb:'20415A'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          sumJL:{ fill:{fgColor:{rgb:'FDEBD3'}}, font:{bold:true,color:{rgb:'A04A00'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          sumJN:{ fill:{fgColor:{rgb:'FDEBD3'}}, font:{bold:true,color:{rgb:'A04A00'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          /* ★센터 소계(csub)·입고장 소계(isub) — 색은 화면(tr.csub #c3e2d8 / tr.isub #dcefe7)과 같다.
             ⚠csubL/csubN 은 2026-08-30 에 csub 행을 넣으면서 <서식 정의를 빠뜨려> 이 표에서만 서식 없이 나가고 있었다
               (S.csubL 이 undefined). 2026-09-02 입고장 소계를 넣으며 함께 채웠다. */
          csubL:{ fill:{fgColor:{rgb:'C3E2D8'}}, font:{bold:true,color:{rgb:'0B5246'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          csubN:{ fill:{fgColor:{rgb:'C3E2D8'}}, font:{bold:true,color:{rgb:'0B5246'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          isubL:{ fill:{fgColor:{rgb:'DCEFE7'}}, font:{bold:true,color:{rgb:'12695A'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          isubN:{ fill:{fgColor:{rgb:'DCEFE7'}}, font:{bold:true,color:{rgb:'12695A'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          zcntL:{ fill:{fgColor:{rgb:'E2EFDA'}}, font:{bold:true,color:{rgb:'375623'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          zcntN:{ fill:{fgColor:{rgb:'E2EFDA'}}, font:{bold:true,color:{rgb:'375623'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          cond:{ fill:{fgColor:{rgb:'EAF1F8'}}, font:{bold:true,color:{rgb:'20415A'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          stkL:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'8A5B14'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          stkN:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'137A6C'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          stkNeg:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'C0392B'},sz:14}, alignment:{horizontal:'center',vertical:'center'}, border:box }
        };
        function put(r,c,st){ var ref=enc({r:r,c:c}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=st; }
        var rowsH=[];
        meta.forEach(function(ty,r){
          var wid=(aoa[r]||[]).length, h=null, c;
          if(ty==='date'){ put(r,0,S.dateL); put(r,1,S.dateL); h=20; }
          else if(ty==='datehdr'){ put(r,0,S.datehdr); h=22; }
          else if(ty==='bizhdr'){
            for(c=0;c<wid;c++) put(r,c,S.bizhdr);
            /* 사업장명이 길면 두세 줄이 되므로 그만큼 높이를 준다 — 칸 폭 14 기준 대략 7자에 한 줄 */
            var _ln=1; (aoa[r]||[]).forEach(function(v){ var t=(''+(v==null?'':v)); if(t) _ln=Math.max(_ln, Math.min(3, Math.ceil(t.length/9))); });
            h=Math.max(20, 15*_ln+6);
          }
          else if(ty==='colhdr'){
            for(c=0;c<wid;c++) put(r,c,S.colhdr);
            /* 품목명 줄은 <가장 긴 이름에 맞춰> 높이를 준다. 안 그러면 뒷부분이 잘린다.
               ⚠칸 너비를 18 → 7 로 좁혔으므로(2026-09-03) 한 줄에 들어가는 글자도 9 → 4 자다.
                 이름이 길면 줄 수가 늘어나 머리줄이 높아진다 — 상한을 20줄로 둔다. */
            var _cl=3; (aoa[r]||[]).forEach(function(v){ var t=(''+(v==null?'':v)); if(t) _cl=Math.max(_cl, Math.min(20, Math.ceil(t.length/4))); });
            h=Math.max(48, 13*_cl+8);
          }
          else if(ty==='body'){
            put(r,0,S.zoneL);
            put(r,1,S.rtot); put(r,2,S.rcnt);          // ★합계·품목수는 앞(B·C)으로 옮겼다
            for(c=3;c<wid;c++){ var bv=(aoa[r]||[])[c]; put(r,c, (bv===''||bv==null) ? S.none : S.num); }
            h=26;
          }
          else if(ty==='grp'){
            put(r,0,S.grpL);
            for(c=1;c<wid;c++){ var gv=(aoa[r]||[])[c]; put(r,c, (gv===''||gv==null) ? S.grpNone : S.grpN); }
            h=26;
          }
          else if(ty==='csub'){ put(r,0,S.csubL); for(c=1;c<wid;c++) put(r,c,S.csubN); h=26; }
          else if(ty==='isub'){ put(r,0,S.isubL); for(c=1;c<wid;c++) put(r,c,S.isubN); h=26; }   // 입고장 소계(2026-09-02)
          else if(ty==='sum'){ put(r,0,S.sumL); for(c=1;c<wid;c++) put(r,c,S.sumN); h=26; }
          else if(ty==='sumD'){ put(r,0,S.sumDL); for(c=1;c<wid;c++) put(r,c,S.sumDN); h=26; }   // 배송 합계(2026-09-10)
          else if(ty==='sumJ'){ put(r,0,S.sumJL); for(c=1;c<wid;c++) put(r,c,S.sumJN); h=26; }   // 직송 합계(2026-09-10)
          else if(ty==='zcnt'){ put(r,0,S.zcntL); for(c=1;c<wid;c++) put(r,c,S.zcntN); h=26; }
          else if(ty==='cond'){ for(c=0;c<wid;c++) put(r,c,S.cond); h=26; }
          else if(ty==='stk'){
            put(r,0,S.stkL);
            /* B·C(합계·품목수 자리)는 현재고에 쓰지 않는다 — 회색(S.none)으로 두면 「값 없음」으로 읽혀 헷갈린다 */
            put(r,1,S.stkN); put(r,2,S.stkN);
            for(c=3;c<wid;c++){ var sv=(aoa[r]||[])[c]; put(r,c, (sv==='' || sv==null) ? S.none : ((+sv<0) ? S.stkNeg : S.stkN)); }
            h=26;
          }
          rowsH.push(h?{hpx:h}:{});
        });
        /* ★사업장 경계에 굵은 세로선 (2026-08-28 요청 「엑셀도 사업장별 선 구분 명확하게」) —
             머리줄(사업장·품목명)부터 본문·묶음·합계·출고장수·현재고 줄까지 <같은 열>에 그어
             한 사업장 덩어리가 세로로 끊겨 보이게 한다. 화면 가로표의 구분선과 같은 규칙.
           ⚠S.* 서식 객체는 여러 칸이 <같은 것을 공유>한다 — 그대로 고치면 표 전체가 굵어진다.
             그래서 그 칸만 복사본을 만들어 왼쪽 선을 얹는다.
           ⚠날짜 배너·조회조건 줄은 제외(한 칸짜리 줄이라 선이 뜬금없이 뜬다). */
        var GSB={style:'medium', color:{rgb:'2F5597'}};
        function gsMark(r,c){
          var ref=enc({r:r,c:c}), cell=ws[ref]; if(!cell) return;
          var s=cell.s ? JSON.parse(JSON.stringify(cell.s)) : {};
          s.border=s.border||{}; s.border.left=GSB; cell.s=s;
        }
        meta.forEach(function(ty,r){
          if(ty==='cond' || ty==='datehdr' || ty==='date' || ty==='blank') return;
          var set=gsMeta[r]; if(!set) return;
          for(var k in set) gsMark(r, +k);
        });
        ws['!rows']=rowsH;
      }
      var wb=LIB.utils.book_new();
      LIB.utils.book_append_sheet(wb, ws, '출고장x품목');
      var fn='출고장x품목_'+(mode==='daily'?'일자별_':'')+((dlab.replace(/[^0-9]/g,'')).slice(0,8)||'출력')+'.xlsx';
      LIB.writeFile(wb, fn);
      d2Toast('📥 <b>'+fn+'</b> 로 내려받았습니다');
    });
  }
  // ── 출고장별 엑셀 출력 — 데시보드2 그리드 그대로 출력 (TBL_BIZI_MST 무시, 사업장명[코드] 표시, 현재 필터 반영)
  //    엑셀 라이브러리는 부모(데시보드1)의 ssLoadStyleXlsx/XLSX 재사용. 레이아웃·색상은 데시보드1 출고장별 출력과 동일
  function d2DownloadByZone(mode){   // mode: 'daily'(일자별) | 'sum'(기간 합계, 기본)
    mode = (mode==='daily') ? 'daily' : 'sum';
    var p=null;
    try{ if(window.parent && window.parent!==window && window.parent.ssLoadStyleXlsx) p=window.parent; }catch(e){}
    if(!p){ d2Toast('⚠️ 물류관리 메인(사이드바) 안에서 열었을 때만 동작합니다.'); return; }
    p.ssLoadStyleXlsx(function(XLSXS){
      var LIB = XLSXS || p.XLSX;
      var styled = !!XLSXS;
      if(!LIB){ d2Toast('⚠️ 엑셀 모듈을 불러오지 못했습니다(인터넷 필요).'); return; }
      var from=(document.getElementById('d2DateFrom')||{}).value||'';
      var to=(document.getElementById('d2DateTo')||{}).value||'';
      var dlab=(from&&from===to)?from:(from+' ~ '+to);

      var COLS=5, aoa=[], merges=[], meta=[];
      function mergeRow(ri,e){ merges.push({s:{r:ri,c:0}, e:{r:ri,c:(e==null?COLS-1:e)}}); }
      function push(row,ty,mEnd){ aoa.push(row); meta.push(ty); if(mEnd!=null) mergeRow(aoa.length-1,mEnd); }
      /* 중간 끼워넣기 (2026-09-02 센터 합계 줄을 블록 맨 앞으로) — aoa·meta 를 같이 벌리고,
           ★이미 기록된 병합(merges)은 절대 행번호라 idx 이후 것을 한 줄씩 밀어야 한다(안 밀면 병합이 엉뚱한 줄에 걸린다). */
      function insertAt(idx,row,ty,mEnd){
        aoa.splice(idx,0,row); meta.splice(idx,0,ty);
        merges.forEach(function(m){ if(m.s.r>=idx){ m.s.r++; m.e.r++; } });
        if(mEnd!=null) merges.push({s:{r:idx,c:0}, e:{r:idx,c:mEnd}});
      }
      push(['출고장별 출고현황'+(mode==='daily'?' (일자별)':' (기간 합계)')],'title',COLS-1);
      push(['출고일자  '+dlab],'date',COLS-1);
      push([],'blank');

      var grandAll=0, madeAll=0;
      // ag 하나(범위) 기준 출고장 섹션 생성. dateHdr 주면 날짜배너 + 날짜합계 추가
      function buildSection(ag, dateHdr){
        var zonesSorted=d2ZonesSorted(ag);
        var zonesWithItems=zonesSorted.filter(function(zn){ return Object.keys(ag.zones[zn].rows).length>0; });
        if(!zonesWithItems.length) return;
        if(dateHdr) push(['📅 '+dateHdr+' 납기'],'datehdr',COLS-1);
        // 물류센터(대표그룹) 단위로 묶기 — 화면과 동일 (오산센터 등)
        function d2CenterOfX(zn){ return (''+zn).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim(); }
        var groups={}, gOrder=[];
        zonesWithItems.forEach(function(zn){ var g=ag.zones[zn].dc || zn; if(!groups[g]){ groups[g]=[]; gOrder.push(g); } groups[g].push(zn); });
        gOrder.sort(function(a,b){ var ia=D2_GORD.indexOf(a), ib=D2_GORD.indexOf(b); if(ia>=0&&ib>=0)return ia-ib; if(ia>=0)return -1; if(ib>=0)return 1; return a.localeCompare(b,'ko'); });
        var sub=0;
        gOrder.forEach(function(g){
          var gz=groups[g], gsum=0; gz.forEach(function(zn){ gsum+=ag.zones[zn].tot; });
          function _splitOf(list){ var d=0,j=0; list.forEach(function(zn){ var t=ag.zones[zn].tot||0; if(/\s직송$/.test(zn)) j+=t; else d+=t; }); return d2BdxText(d,j); }
          push(['▼ '+g+'   ('+gz.length+'개 출고장 · 출고 '+d2Num(gsum)+')'+_splitOf(gz)],'grp',COLS-1);
          /* 센터 소계 — 화면 csub 와 같은 규칙(2026-08-30 「엑셀도」) */
          var _cCnt={}; gz.forEach(function(zn){ var c=d2CenterOfX(zn); _cCnt[c]=(_cCnt[c]||0)+1; });
          var _cMulti=Object.keys(_cCnt).length>1;
          /* ★입고장 소계(isub)도 엑셀에 (2026-09-02 「연관 엑셀에도 적용」) — 화면과 같은 두 조건 */
          var _iCnt={}, _cIG={};
          gz.forEach(function(zn){ var k=d2InwhKey(zn); if(_iCnt[k]==null){ _iCnt[k]=0; var _c0=d2CenterOfX(zn); _cIG[_c0]=(_cIG[_c0]||0)+1; } _iCnt[k]++; });
          var _cCur=null, _cTot=0, _cIdx=0, _cN=0, _cZl=[];
          var _iCur=null, _iTot=0, _iIdx=0, _iN=0, _iZl=[];
          /* 센터 합계 = 블록 맨 앞(2026-09-02, 화면과 동일) — 첫 출고장 ▣ 줄 바로 위에 insertAt. 뒤 빈 줄은 출고장 블록마다 이미 있어 안 넣는다. */
          function _cFlush(){
            if(_cCur!==null && _cMulti && _cCnt[_cCur]>1){ insertAt(_cIdx, ['▣ '+_cCur+' 합계'+_splitOf(_cZl),'','','',_cTot],'sub',COLS-2); }
            _cTot=0; _cN=0; _cZl=[];
          }
          /* ⚠_iFlush 를 _cFlush 보다 먼저 — 나중에 부르면 입고장 소계가 다음 센터 영역으로 넘어간다 */
          function _iFlush(){
            if(_iCur!==null && _iCnt[_iCur]>1 && _cIG[d2CenterOfX(_iZl[0])]>1){ insertAt(_iIdx, ['▷ '+d2ZoneBase(_iZl[0])+_splitOf(_iZl),'','','',_iTot],'isub',COLS-2); }
            _iTot=0; _iN=0; _iZl=[];
          }
          gz.forEach(function(zn){
            var _zc=d2CenterOfX(zn), _zi=d2InwhKey(zn);
            if(_iCur!==null && _zi!==_iCur) _iFlush();
            if(_cCur!==null && _zc!==_cCur) _cFlush();
            if(!_cN) _cIdx=aoa.length;
            if(!_iN) _iIdx=aoa.length;
            _cN++; _cCur=_zc; _cZl.push(zn); _iN++; _iCur=_zi; _iZl.push(zn);
            var z=ag.zones[zn];
            var keys=Object.keys(z.rows).sort(function(a,b){
              var A=z.rows[a],B=z.rows[b];
              return A.biz.localeCompare(B.biz,'ko')||A.name.localeCompare(B.name,'ko');
            });
            var dla=Object.keys(z.dlv).sort();   // 납기일자 — 출고일자와 무관하게 항상 표시
            var dl=dla.length?('납기일자 '+dla.join(', ')):'';
            push(['▣ '+d2ZoneLabText(zn)+'   (품목 '+keys.length+'종 · 출고 '+d2Num(z.tot)+(dl?(' · '+dl):'')+')'],(/\s직송$/.test(zn)?'zonej':'zone'),COLS-1);   // 직송 블록 제목=빨간 글씨(2026-08-30) · 라벨 「평택 1 배송」(2026-09-02, 화면과 동일)
            push(['No','사업장','품목명','품목코드','출고수량'],'head');
            keys.forEach(function(k,ix){ var r=z.rows[k]; push([ix+1, r.biz, r.name, r.code, r.qty],'item'); });
            push(['소계','','','',z.tot],'sub',COLS-2);
            push([],'blank');
            sub+=z.tot; _cTot+=z.tot; _iTot+=z.tot; madeAll++;
          });
          _iFlush();   // 마지막 입고장 소계 — ★센터보다 먼저
          _cFlush();
        });
        if(dateHdr){ push([dateHdr+' 합계','','','',sub],'dtot',COLS-2); push([],'blank'); }
        grandAll+=sub;
      }

      if(mode==='daily'){
        // 출고일자별로 섹션 반복 (화면 날짜블록과 동일)
        var dset={}; (D2_DATA||[]).forEach(function(r){ var d=r.date||D2_TODAY; if(from&&d<from)return; if(to&&d>to)return; dset[d]=1; });
        Object.keys(dset).sort().forEach(function(d){
          var rowsD=D2_DATA.filter(function(r){ return (r.date||D2_TODAY)===d; });
          buildSection(d2Aggregate(rowsD, d, d), d);
        });
      } else {
        buildSection(d2Aggregate(), null);   // 기간 전체 합산
      }
      if(!madeAll){ d2Toast('⚠️ 출고량이 있는 출고장이 없습니다.'); return; }
      push(['전체 합계','','','',grandAll],'grand',COLS-2);

      var ws=LIB.utils.aoa_to_sheet(aoa);
      ws['!cols']=[{wch:5},{wch:26},{wch:44},{wch:14},{wch:11}];
      ws['!merges']=merges;

      if(styled){
        var enc=LIB.utils.encode_cell;
        var LINE={style:'thin', color:{rgb:'A9B7B1'}};   // 셀 구분선 — 살짝 진하게
        var box={top:LINE,bottom:LINE,left:LINE,right:LINE};
        var S={
          title:{ fill:{fgColor:{rgb:'178074'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          date:{ font:{color:{rgb:'1F2A37'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          datehdr:{ fill:{fgColor:{rgb:'11161D'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:13}, alignment:{horizontal:'left',vertical:'center'} },
          grp:{ fill:{fgColor:{rgb:'137A6C'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:13}, alignment:{horizontal:'left',vertical:'center'} },
          /* 센터 소계 — 색은 화면 tr.csub(#c3e2d8 / 글자 #0b5246)와 맞춘다(2026-09-02 진하게 조정) */
          csubL:{ fill:{fgColor:{rgb:'C3E2D8'}}, font:{color:{rgb:'0B5246'},bold:true}, alignment:{horizontal:'left',vertical:'center'}, border:{top:{style:'thin',color:{rgb:'C9DCD6'}},bottom:{style:'thin',color:{rgb:'C9DCD6'}},left:{style:'thin',color:{rgb:'C9DCD6'}},right:{style:'thin',color:{rgb:'C9DCD6'}}} },   // 센터 소계(2026-08-30)
          csubN:{ fill:{fgColor:{rgb:'C3E2D8'}}, font:{color:{rgb:'0B5246'},bold:true}, alignment:{horizontal:'right',vertical:'center'}, border:{top:{style:'thin',color:{rgb:'C9DCD6'}},bottom:{style:'thin',color:{rgb:'C9DCD6'}},left:{style:'thin',color:{rgb:'C9DCD6'}},right:{style:'thin',color:{rgb:'C9DCD6'}}} },
          /* ★입고장 소계 — 화면 tr.isub(#dcefe7 / 글자 #12695a). 센터 소계보다 한 톤 옅다(2026-09-02) */
          isubL:{ fill:{fgColor:{rgb:'DCEFE7'}}, font:{color:{rgb:'12695A'},bold:true}, alignment:{horizontal:'left',vertical:'center'}, border:{top:{style:'thin',color:{rgb:'C9DCD6'}},bottom:{style:'thin',color:{rgb:'C9DCD6'}},left:{style:'thin',color:{rgb:'C9DCD6'}},right:{style:'thin',color:{rgb:'C9DCD6'}}} },
          isubN:{ fill:{fgColor:{rgb:'DCEFE7'}}, font:{color:{rgb:'12695A'},bold:true}, alignment:{horizontal:'right',vertical:'center'}, border:{top:{style:'thin',color:{rgb:'C9DCD6'}},bottom:{style:'thin',color:{rgb:'C9DCD6'}},left:{style:'thin',color:{rgb:'C9DCD6'}},right:{style:'thin',color:{rgb:'C9DCD6'}}} },
          zone:{ fill:{fgColor:{rgb:'1F9B8E'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          zonej:{ fill:{fgColor:{rgb:'FDECEA'}}, font:{color:{rgb:'C0392B'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },   // 직송 블록 제목(빨간 글씨, 2026-08-30)
          head:{ fill:{fgColor:{rgb:'E3F4EF'}}, font:{color:{rgb:'137A6C'},bold:true}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemL:{ font:{color:{rgb:'10161D'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          itemCB:{ font:{color:{rgb:'000000'}}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemN:{ font:{color:{rgb:'1F2A37'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box },
          subL:{ fill:{fgColor:{rgb:'F4F8F7'}}, font:{color:{rgb:'37475A'},bold:true}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          subN:{ fill:{fgColor:{rgb:'F4F8F7'}}, font:{color:{rgb:'137A6C'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box },
          dtotL:{ fill:{fgColor:{rgb:'20415A'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          dtotN:{ fill:{fgColor:{rgb:'20415A'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'} },
          grandL:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          grandN:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:14}, alignment:{horizontal:'right',vertical:'center'} }
        };
        function put(r,c,st){ var ref=enc({r:r,c:c}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=st; }
        var rows=[];
        meta.forEach(function(ty,r){
          var h=null;
          if(ty==='title'){ put(r,0,S.title); h=26; }
          else if(ty==='date'){ put(r,0,S.date); h=24; }
          else if(ty==='datehdr'){ put(r,0,S.datehdr); h=22; }
          else if(ty==='grp'){ put(r,0,S.grp); h=22; }
          else if(ty==='zone'){ put(r,0,S.zone); h=22; }
          else if(ty==='zonej'){ put(r,0,S.zonej); h=22; }
          else if(ty==='head'){ for(var c=0;c<COLS;c++) put(r,c,S.head); h=20; }
          else if(ty==='item'){ put(r,0,S.itemCB); put(r,1,S.itemL); put(r,2,S.itemL); put(r,3,S.itemCB); put(r,4,S.itemN); }
          else if(ty==='sub'){ for(var c2=0;c2<COLS-1;c2++) put(r,c2,S.subL); put(r,COLS-1,S.subN); h=19; }
          else if(ty==='isub'){ for(var c9=0;c9<COLS-1;c9++) put(r,c9,S.isubL); put(r,COLS-1,S.isubN); h=19; }   // 입고장 소계(2026-09-02)
          else if(ty==='dtot'){ for(var c4=0;c4<COLS-1;c4++) put(r,c4,S.dtotL); put(r,COLS-1,S.dtotN); h=21; }
          else if(ty==='grand'){ for(var c3=0;c3<COLS-1;c3++) put(r,c3,S.grandL); put(r,COLS-1,S.grandN); h=22; }
          rows.push(h!=null?{hpt:h}:{});
        });
        ws['!rows']=rows;
      }

      var wb=LIB.utils.book_new();
      LIB.utils.book_append_sheet(wb, ws, mode==='daily'?'출고장별_일자별':'출고장별_합계');
      LIB.writeFile(wb, '출고장별_'+(mode==='daily'?'일자별_':'합계_')+(from||'')+((to&&to!==from)?'~'+to:'')+'.xlsx');
      d2Toast('📥 출고장별 '+(mode==='daily'?'일자별':'합계')+' 엑셀 저장 완료 · '+dlab);
    });
  }

  // ── 품목별 출력 (별도 형식) — 품목별 총 출고수량 합산. mode: 'daily'(일자별) | 'sum'(기간 합계)
  function d2DownloadByItem(mode){
    mode=(mode==='daily')?'daily':'sum';
    var p=null;
    try{ if(window.parent && window.parent!==window && window.parent.ssLoadStyleXlsx) p=window.parent; }catch(e){}
    if(!p){ d2Toast('⚠️ 물류관리 메인(사이드바) 안에서 열었을 때만 동작합니다.'); return; }
    p.ssLoadStyleXlsx(function(XLSXS){
      var LIB = XLSXS || p.XLSX;
      var styled = !!XLSXS;
      if(!LIB){ d2Toast('⚠️ 엑셀 모듈을 불러오지 못했습니다(인터넷 필요).'); return; }
      var from=(document.getElementById('d2DateFrom')||{}).value||'';
      var to=(document.getElementById('d2DateTo')||{}).value||'';
      var dlab=(from&&from===to)?from:(from+' ~ '+to);
      // ag → 품목별(품목코드|품목명) 합산 목록
      function itemsFromAg(ag){
        var items={};
        ag.zoneOrder.forEach(function(zn){ var z=ag.zones[zn]; Object.keys(z.rows).forEach(function(rk){
          var r=z.rows[rk]; if(!((+r.qty||0)>0)) return;
          var k=r.code?('C:'+r.code):('N:'+r.name);
          if(!items[k]) items[k]={code:r.code||'', name:r.name||'', qty:0};
          items[k].qty+=(+r.qty||0);
        }); });
        return Object.keys(items).map(function(k){ return items[k]; })
          .sort(function(a,b){ return a.name.localeCompare(b.name,'ko')||a.code.localeCompare(b.code,'ko'); });
      }

      var COLS=4, aoa=[], merges=[], meta=[], grandAll=0, madeAll=0;
      function mergeRow(ri,e){ merges.push({s:{r:ri,c:0}, e:{r:ri,c:(e==null?COLS-1:e)}}); }
      function push(row,ty,mEnd){ aoa.push(row); meta.push(ty); if(mEnd!=null) mergeRow(aoa.length-1,mEnd); }
      push(['품목별 출고 합계'+(mode==='daily'?' (일자별)':' (기간 합계)')],'title',COLS-1);
      push(['출고일자  '+dlab],'date',COLS-1);
      push([],'blank');
      function buildItemSection(list, dateHdr){
        if(!list.length) return;
        if(dateHdr) push(['📅 '+dateHdr+' 납기'],'datehdr',COLS-1);
        push(['No','품목코드','품목명','출고수량'],'head');
        var sub=0;
        list.forEach(function(r,ix){ push([ix+1, r.code, r.name, r.qty],'item'); sub+=r.qty; madeAll++; });
        if(dateHdr){ push([dateHdr+' 합계','','',sub],'dtot',COLS-2); push([],'blank'); }
        grandAll+=sub;
      }
      if(mode==='daily'){
        var dset={}; (D2_DATA||[]).forEach(function(r){ var d=r.date||D2_TODAY; if(from&&d<from)return; if(to&&d>to)return; dset[d]=1; });
        Object.keys(dset).sort().forEach(function(d){
          var rowsD=D2_DATA.filter(function(r){ return (r.date||D2_TODAY)===d; });
          buildItemSection(itemsFromAg(d2Aggregate(rowsD, d, d)), d);
        });
      } else {
        buildItemSection(itemsFromAg(d2Aggregate()), null);
      }
      if(!madeAll){ d2Toast('⚠️ 출고량이 있는 품목이 없습니다.'); return; }
      push(['전체 합계','','',grandAll],'grand',COLS-2);

      var ws=LIB.utils.aoa_to_sheet(aoa);
      ws['!cols']=[{wch:5},{wch:16},{wch:50},{wch:12}];
      ws['!merges']=merges;
      if(styled){
        var enc=LIB.utils.encode_cell;
        var LINE={style:'thin', color:{rgb:'A9B7B1'}}; var box={top:LINE,bottom:LINE,left:LINE,right:LINE};
        var S={
          title:{ fill:{fgColor:{rgb:'178074'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          date:{ font:{color:{rgb:'1F2A37'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          datehdr:{ fill:{fgColor:{rgb:'11161D'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:13}, alignment:{horizontal:'left',vertical:'center'} },
          head:{ fill:{fgColor:{rgb:'E3F4EF'}}, font:{color:{rgb:'137A6C'},bold:true}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemCB:{ font:{color:{rgb:'000000'}}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemL:{ font:{color:{rgb:'10161D'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          itemN:{ font:{color:{rgb:'1F2A37'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box },
          dtotL:{ fill:{fgColor:{rgb:'20415A'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          dtotN:{ fill:{fgColor:{rgb:'20415A'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'} },
          grandL:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          grandN:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:14}, alignment:{horizontal:'right',vertical:'center'} }
        };
        function put(r,c,st){ var ref=enc({r:r,c:c}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=st; }
        var rows=[];
        meta.forEach(function(ty,r){ var h=null;
          if(ty==='title'){ put(r,0,S.title); h=26; }
          else if(ty==='date'){ put(r,0,S.date); h=24; }
          else if(ty==='datehdr'){ put(r,0,S.datehdr); h=22; }
          else if(ty==='head'){ for(var c=0;c<COLS;c++) put(r,c,S.head); h=20; }
          else if(ty==='item'){ put(r,0,S.itemCB); put(r,1,S.itemCB); put(r,2,S.itemL); put(r,3,S.itemN); }
          else if(ty==='dtot'){ for(var c4=0;c4<COLS-1;c4++) put(r,c4,S.dtotL); put(r,COLS-1,S.dtotN); h=21; }
          else if(ty==='grand'){ for(var c3=0;c3<COLS-1;c3++) put(r,c3,S.grandL); put(r,COLS-1,S.grandN); h=22; }
          rows.push(h!=null?{hpt:h}:{});
        });
        ws['!rows']=rows;
      }
      var wb=LIB.utils.book_new();
      LIB.utils.book_append_sheet(wb, ws, mode==='daily'?'품목별_일자별':'품목별_합계');
      LIB.writeFile(wb, '품목별_'+(mode==='daily'?'일자별_':'합계_')+(from||'')+((to&&to!==from)?'~'+to:'')+'.xlsx');
      d2Toast('📥 품목별 '+(mode==='daily'?'일자별':'합계')+' 엑셀 저장 완료 · '+dlab);
    });
  }

  // ── 사업장별 품목합계 출력 — 사업장 그룹 안에 품목별 총 출고수량. mode: 'daily' | 'sum'
  function d2DownloadByBiz(mode){
    mode=(mode==='daily')?'daily':'sum';
    var p=null;
    try{ if(window.parent && window.parent!==window && window.parent.ssLoadStyleXlsx) p=window.parent; }catch(e){}
    if(!p){ d2Toast('⚠️ 물류관리 메인(사이드바) 안에서 열었을 때만 동작합니다.'); return; }
    p.ssLoadStyleXlsx(function(XLSXS){
      var LIB = XLSXS || p.XLSX;
      var styled = !!XLSXS;
      if(!LIB){ d2Toast('⚠️ 엑셀 모듈을 불러오지 못했습니다(인터넷 필요).'); return; }
      var from=(document.getElementById('d2DateFrom')||{}).value||'';
      var to=(document.getElementById('d2DateTo')||{}).value||'';
      var dlab=(from&&from===to)?from:(from+' ~ '+to);
      // ag → 사업장별 { 사업장: {items, tot} } (품목코드|품목명 기준 합산)
      function bizFromAg(ag){
        var bm={};
        ag.zoneOrder.forEach(function(zn){ var z=ag.zones[zn]; Object.keys(z.rows).forEach(function(rk){
          var r=z.rows[rk]; if(!((+r.qty||0)>0)) return;
          var b=r.biz||'(사업장 미지정)';
          var g=bm[b]||(bm[b]={items:{}, tot:0});
          var k=r.code?('C:'+r.code):('N:'+r.name);
          if(!g.items[k]) g.items[k]={code:r.code||'', name:r.name||'', qty:0};
          g.items[k].qty+=(+r.qty||0); g.tot+=(+r.qty||0);
        }); });
        return bm;
      }

      var COLS=5, aoa=[], merges=[], meta=[], grandAll=0, madeAll=0;   // [사업장, No, 품목코드, 품목명, 출고수량]
      function mergeRow(ri,e){ merges.push({s:{r:ri,c:0}, e:{r:ri,c:(e==null?COLS-1:e)}}); }
      function push(row,ty,mEnd){ aoa.push(row); meta.push(ty); if(mEnd!=null) mergeRow(aoa.length-1,mEnd); }
      push(['사업장별 품목합계'+(mode==='daily'?' (일자별)':' (기간 합계)')],'title',COLS-1);
      push(['출고일자  '+dlab],'date',COLS-1);
      push([],'blank');
      function buildBizSection(bm, dateHdr){
        var names=Object.keys(bm).sort(function(a,b){ return a.localeCompare(b,'ko'); });
        if(!names.length) return;
        if(dateHdr) push(['📅 '+dateHdr+' 납기'],'datehdr',COLS-1);
        push(['사업장','No','품목코드','품목명','출고수량'],'head');
        var sub=0;
        names.forEach(function(b){
          var g=bm[b];
          var list=Object.keys(g.items).map(function(k){ return g.items[k]; })
            .sort(function(x,y){ return x.name.localeCompare(y.name,'ko')||x.code.localeCompare(y.code,'ko'); });
          var startR=aoa.length;   // 사업장 좌측 병합 시작 = 소계 행
          push([b, '소계', '', '(품목 '+list.length+'종)', g.tot], 'bizsub');   // A=사업장(좌측), B=소계
          list.forEach(function(r,ix){ push(['', ix+1, r.code, r.name, r.qty], 'item'); });
          var endR=aoa.length-1;
          if(endR>startR) merges.push({s:{r:startR,c:0}, e:{r:endR,c:0}});   // 사업장 A열 세로 병합(조회화면처럼)
          sub+=g.tot; madeAll++;
        });
        if(dateHdr) push(['📅 '+dateHdr+' 합계','','','',sub],'dtot',COLS-2);
        grandAll+=sub;
      }
      if(mode==='daily'){
        var dset={}; (D2_DATA||[]).forEach(function(r){ var d=r.date||D2_TODAY; if(from&&d<from)return; if(to&&d>to)return; dset[d]=1; });
        Object.keys(dset).sort().forEach(function(d){
          var rowsD=D2_DATA.filter(function(r){ return (r.date||D2_TODAY)===d; });
          buildBizSection(bizFromAg(d2Aggregate(rowsD, d, d)), d);
        });
      } else {
        buildBizSection(bizFromAg(d2Aggregate()), null);
      }
      if(!madeAll){ d2Toast('⚠️ 출고량이 있는 사업장이 없습니다.'); return; }
      push(['전체 합계','','','',grandAll],'grand',COLS-2);

      var ws=LIB.utils.aoa_to_sheet(aoa);
      ws['!cols']=[{wch:26},{wch:5},{wch:16},{wch:44},{wch:11}];   // 사업장·No·품목코드·품목명·출고수량
      ws['!merges']=merges;
      if(styled){
        var enc=LIB.utils.encode_cell;
        var LINE={style:'thin', color:{rgb:'A9B7B1'}}; var box={top:LINE,bottom:LINE,left:LINE,right:LINE};
        var S={
          title:{ fill:{fgColor:{rgb:'178074'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          date:{ font:{color:{rgb:'1F2A37'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          datehdr:{ fill:{fgColor:{rgb:'11161D'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:13}, alignment:{horizontal:'left',vertical:'center'} },
          za:{ fill:{fgColor:{rgb:'E3EFEC'}}, font:{color:{rgb:'0E6657'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center',wrapText:true}, border:box },   // 사업장 좌측 셀
          head:{ fill:{fgColor:{rgb:'E3F4EF'}}, font:{color:{rgb:'137A6C'},bold:true}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemCB:{ font:{color:{rgb:'000000'}}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemL:{ font:{color:{rgb:'10161D'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          itemN:{ font:{color:{rgb:'1F2A37'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box },
          subL:{ fill:{fgColor:{rgb:'F4F8F7'}}, font:{color:{rgb:'37475A'},bold:true}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          subN:{ fill:{fgColor:{rgb:'F4F8F7'}}, font:{color:{rgb:'137A6C'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box },
          dtotL:{ fill:{fgColor:{rgb:'20415A'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          dtotN:{ fill:{fgColor:{rgb:'20415A'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'} },
          grandL:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          grandN:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:14}, alignment:{horizontal:'right',vertical:'center'} }
        };
        function put(r,c,st){ var ref=enc({r:r,c:c}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=st; }
        var rows=[];
        meta.forEach(function(ty,r){ var h=null;
          if(ty==='title'){ put(r,0,S.title); h=26; }
          else if(ty==='date'){ put(r,0,S.date); h=24; }
          else if(ty==='datehdr'){ put(r,0,S.datehdr); h=22; }
          else if(ty==='head'){ for(var c=0;c<COLS;c++) put(r,c,S.head); h=20; }
          else if(ty==='bizsub'){ put(r,0,S.za); put(r,1,S.subL); put(r,2,S.subL); put(r,3,S.subL); put(r,4,S.subN); h=18; }
          else if(ty==='item'){ put(r,0,S.za); put(r,1,S.itemCB); put(r,2,S.itemCB); put(r,3,S.itemL); put(r,4,S.itemN); }
          else if(ty==='dtot'){ for(var c4=0;c4<COLS-1;c4++) put(r,c4,S.dtotL); put(r,COLS-1,S.dtotN); h=21; }
          else if(ty==='grand'){ for(var c3=0;c3<COLS-1;c3++) put(r,c3,S.grandL); put(r,COLS-1,S.grandN); h=22; }
          rows.push(h!=null?{hpt:h}:{});
        });
        ws['!rows']=rows;
      }
      var wb=LIB.utils.book_new();
      LIB.utils.book_append_sheet(wb, ws, mode==='daily'?'사업장별품목_일자별':'사업장별품목_합계');
      LIB.writeFile(wb, '사업장별품목_'+(mode==='daily'?'일자별_':'합계_')+(from||'')+((to&&to!==from)?'~'+to:'')+'.xlsx');
      d2Toast('📥 사업장별 품목합계 '+(mode==='daily'?'일자별':'')+' 엑셀 저장 완료 · '+dlab);
    });
  }

  // ── 창고별 재고 엑셀 (2026-12-20 「발주현황표 수량에 대한 창고별 재고현황 엑셀 출력」) — 지금 조회한 발주현황표의 품목(매칭코드는 주코드로 합침)마다
  //    납기수량 · 창고별 재고(창고 관리 순서) · 본사재고 · 전체재고 · 출고 뒤 재고(전체 − 납기) · 부족. 재고는 화면 현재고와 같은 자료(D2_STOCK · D2_WHQ)
  function d2DownloadWhStock(){
    var p=null;
    try{ if(window.parent && window.parent!==window && window.parent.ssLoadStyleXlsx) p=window.parent; }catch(e){}
    if(!p){ d2Toast('⚠️ 물류관리 메인(사이드바) 안에서 열었을 때만 동작합니다.'); return; }
    if(!D2_STOCK || !D2_WHQ || !D2_WHLIST){ d2Toast('⚠️ 창고별 재고를 아직 읽지 못했습니다 — 잠시 뒤 다시 눌러 주세요.'); return; }
    var src=d2ItemsFromAg(d2Aggregate()), map={}, list=[];
    src.forEach(function(it){ var c=(''+(it.code||'')).trim(), main=d2StockMain(c), k=main||c||('N:'+it.name);
      var o=map[k]; if(!o){ o=map[k]={ cd:(main||c), nm:it.name, qty:0, sub:[] }; list.push(o); }
      o.qty+=(+it.qty||0); if(main && main!==c && o.sub.indexOf(c)<0) o.sub.push(c); });
    if(!list.length){ d2Toast('⚠️ 조회된 발주현황표 품목이 없습니다.'); return; }
    p.ssLoadStyleXlsx(function(XLSXS){
      var LIB=XLSXS || p.XLSX, styled=!!XLSXS;
      if(!LIB){ d2Toast('⚠️ 엑셀 모듈을 불러오지 못했습니다(인터넷 필요).'); return; }
      var from=(document.getElementById('d2DateFrom')||{}).value||'', to=(document.getElementById('d2DateTo')||{}).value||'';
      var dlab=(from&&from===to)?from:(from+' ~ '+to);
      var W=D2_WHLIST, nW=W.length, head=['No','품목코드','품목명','납기수량'].concat(W.map(function(w){ return w.nm; })).concat(['본사재고','전체재고','출고 뒤 재고','부족','매칭코드']);
      var NC=head.length, cW0=4, cHq=4+nW, cTot=5+nW, cAft=6+nW, cLack=7+nW;
      var aoa=[['발주현황표 품목 — 창고별 재고현황'],['납기일자  '+dlab+'  ·  품목 '+list.length+'종  ·  재고 = 화면 현재고와 같은 기준'],[],head];
      var sum=[]; for(var i=0;i<NC;i++) sum.push(''); sum[0]='합계'; sum[3]=0; for(i=cW0;i<=cLack;i++) sum[i]=0;
      list.forEach(function(o,ix){
        var row=[ix+1, o.cd, o.nm, o.qty], by={}; (D2_WHQ[o.cd]||[]).forEach(function(x){ by[x.nm]=(by[x.nm]||0)+x.q; });
        W.forEach(function(w){ row.push(by[w.nm]||0); });
        var st=D2_STOCK[o.cd], tot=st ? (+st.q||0) : 0, hq=(D2_HQ && D2_HQ[o.cd]!=null) ? (+D2_HQ[o.cd]||0) : 0, aft=tot-o.qty;
        row.push(hq, tot, aft, aft<0 ? -aft : 0, o.sub.join(', '));
        aoa.push(row); sum[3]+=o.qty; for(var c=cW0;c<=cLack;c++) sum[c]+=(+row[c]||0);
      });
      sum[cAft]=sum[cTot]-sum[3];
      aoa.push(sum);
      var ws=LIB.utils.aoa_to_sheet(aoa);
      ws['!merges']=[{s:{r:0,c:0},e:{r:0,c:NC-1}},{s:{r:1,c:0},e:{r:1,c:NC-1}},{s:{r:aoa.length-1,c:0},e:{r:aoa.length-1,c:2}}];
      ws['!cols']=head.map(function(h,c){ return { wch:(c===0?5 : c===1?13 : c===2?46 : c===NC-1?22 : 11) }; });
      ws['!freeze']={ xSplit:4, ySplit:4 }; ws['!views']=[{ state:'frozen', xSplit:4, ySplit:4 }];
      if(styled){
        var bd={ style:'thin', color:{rgb:'9AA5B1'} }, B={top:bd,bottom:bd,left:bd,right:bd}, last=aoa.length-1;
        for(var r=0;r<aoa.length;r++) for(var c2=0;c2<NC;c2++){
          var ad=LIB.utils.encode_cell({r:r,c:c2}), cell=ws[ad]; if(!cell){ if(r<3) continue; cell=ws[ad]={t:'s',v:''}; }
          if(r===0){ cell.s={ font:{name:'맑은 고딕',sz:15,bold:true}, alignment:{horizontal:'center',vertical:'center'} }; continue; }
          if(r===1){ cell.s={ font:{name:'맑은 고딕',sz:10,color:{rgb:'48606F'}}, alignment:{horizontal:'left'} }; continue; }
          if(r===2) continue;
          var num=(c2===0 || (c2>=3 && c2<=cLack)), st2={ font:{name:'맑은 고딕',sz:10}, border:B, alignment:{horizontal:(num?(c2===0?'center':'right'):(c2===1?'center':'left')),vertical:'center'} };
          if(r===3){ var fg=(c2===3)?'FFE699' : (c2>=cW0 && c2<cHq)?(W[c2-cW0].hq?'D6E6F7':'E2F0D9') : (c2===cHq)?'BDD7EE' : (c2===cTot)?'FCE4D6' : (c2===cAft||c2===cLack)?'FFF2CC' : 'D9EDF7';
            st2.font.bold=true; st2.alignment.horizontal='center'; st2.alignment.wrapText=true; st2.fill={patternType:'solid',fgColor:{rgb:fg}}; }
          else { if(num && c2>0 && typeof cell.v==='number'){ cell.z='#,##0'; if(cell.v<0 || (c2===cLack && cell.v>0)) st2.font={name:'맑은 고딕',sz:10,bold:true,color:{rgb:'C0392B'}}; if(cell.v===0 && c2>=cW0 && c2!==cTot && c2!==cAft) st2.font={name:'맑은 고딕',sz:10,color:{rgb:'B8C2CC'}}; }
            if(r===last){ st2.font=Object.assign({},st2.font,{bold:true}); st2.fill={patternType:'solid',fgColor:{rgb:'FCF8E3'}}; if(c2===0) st2.alignment.horizontal='center'; } }
          cell.s=st2;
        }
        ws['!rows']=[{hpt:26},{hpt:17},{hpt:6},{hpt:30}];
      }
      var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb, ws, '창고별재고');
      LIB.writeFile(wb, '발주현황표_창고별재고_'+String(dlab).replace(/[^0-9~]/g,'').replace('~','-')+'.xlsx');
      d2Toast('📥 창고별 재고 출력 저장 완료 · '+dlab+' · 품목 '+list.length+'종');
    });
  }

  // ── 출고장별 품목 엑셀 출력 — 출고장 그룹 + 품목코드 합산 (좌측 출고장 세로병합, 사업장별 출력과 동일 레이아웃)
  function d2DownloadByZoneItem(mode){
    mode=(mode==='daily')?'daily':'sum';
    var p=null;
    try{ if(window.parent && window.parent!==window && window.parent.ssLoadStyleXlsx) p=window.parent; }catch(e){}
    if(!p){ d2Toast('⚠️ 물류관리 메인(사이드바) 안에서 열었을 때만 동작합니다.'); return; }
    p.ssLoadStyleXlsx(function(XLSXS){
      var LIB = XLSXS || p.XLSX;
      var styled = !!XLSXS;
      if(!LIB){ d2Toast('⚠️ 엑셀 모듈을 불러오지 못했습니다(인터넷 필요).'); return; }
      var from=(document.getElementById('d2DateFrom')||{}).value||'';
      var to=(document.getElementById('d2DateTo')||{}).value||'';
      var dlab=(from&&from===to)?from:(from+' ~ '+to);

      var COLS=5, aoa=[], merges=[], meta=[], grandAll=0, madeAll=0;   // [출고장, No, 품목코드, 품목명, 출고수량]
      function mergeRow(ri,e){ merges.push({s:{r:ri,c:0}, e:{r:ri,c:(e==null?COLS-1:e)}}); }
      function push(row,ty,mEnd){ aoa.push(row); meta.push(ty); if(mEnd!=null) mergeRow(aoa.length-1,mEnd); }
      push(['출고장별 품목합계'+(mode==='daily'?' (일자별)':' (기간 합계)')],'title',COLS-1);
      push(['출고일자  '+dlab],'date',COLS-1);
      push([],'blank');
      function buildZoneSection(zones, dateHdr){
        if(!zones.length) return;
        if(dateHdr) push(['📅 '+dateHdr+' 납기'],'datehdr',COLS-1);
        push(['출고장','No','품목코드','품목명','출고수량'],'head');
        var gp=d2GroupZones(zones), sub=0;
        gp.order.forEach(function(g){
          var zs=gp.groups[g], gtot=0; zs.forEach(function(z){ gtot+=z.tot; });
          push(['🏬 '+g+'  ('+zs.length+'개 출고장)', '', '', '', gtot], 'grphdr', COLS-2);   // 대표그룹(오산센터) 밴드
          zs.forEach(function(z){
            var startR=aoa.length;   // 출고장 좌측 병합 시작 = 소계 행
            var zlab=z.zone+(z.dcCd?(' ('+z.dcCd+')'):'');
            push([zlab, '소계', '', '(품목 '+z.items.length+'종)', z.tot], 'bizsub');
            z.items.forEach(function(r,ix){ push(['', ix+1, r.code, r.name, r.qty], 'item'); });
            var endR=aoa.length-1;
            if(endR>startR) merges.push({s:{r:startR,c:0}, e:{r:endR,c:0}});   // 출고장 A열 세로 병합
            madeAll++;
          });
          sub+=gtot;
        });
        if(dateHdr) push(['📅 '+dateHdr+' 합계','','','',sub],'dtot',COLS-2);
        grandAll+=sub;
      }
      if(mode==='daily'){
        var dset={}; (D2_DATA||[]).forEach(function(r){ var d=r.date||D2_TODAY; if(from&&d<from)return; if(to&&d>to)return; dset[d]=1; });
        Object.keys(dset).sort().forEach(function(d){
          var rowsD=D2_DATA.filter(function(r){ return (r.date||D2_TODAY)===d; });
          buildZoneSection(d2ZoneItemsFromAg(d2Aggregate(rowsD, d, d)), d);
        });
      } else {
        buildZoneSection(d2ZoneItemsFromAg(d2Aggregate()), null);
      }
      if(!madeAll){ d2Toast('⚠️ 출고량이 있는 출고장이 없습니다.'); return; }
      push(['전체 합계','','','',grandAll],'grand',COLS-2);

      var ws=LIB.utils.aoa_to_sheet(aoa);
      ws['!cols']=[{wch:26},{wch:5},{wch:16},{wch:44},{wch:11}];   // 출고장·No·품목코드·품목명·출고수량
      ws['!merges']=merges;
      if(styled){
        var enc=LIB.utils.encode_cell;
        var LINE={style:'thin', color:{rgb:'A9B7B1'}}; var box={top:LINE,bottom:LINE,left:LINE,right:LINE};
        var S={
          title:{ fill:{fgColor:{rgb:'178074'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          date:{ font:{color:{rgb:'1F2A37'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          datehdr:{ fill:{fgColor:{rgb:'11161D'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:13}, alignment:{horizontal:'left',vertical:'center'} },
          grphdr:{ fill:{fgColor:{rgb:'0E6657'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          grphdrN:{ fill:{fgColor:{rgb:'0E6657'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:12}, alignment:{horizontal:'right',vertical:'center'} },
          za:{ fill:{fgColor:{rgb:'E3EFEC'}}, font:{color:{rgb:'0E6657'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center',wrapText:true}, border:box },
          head:{ fill:{fgColor:{rgb:'E3F4EF'}}, font:{color:{rgb:'137A6C'},bold:true}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemCB:{ font:{color:{rgb:'000000'}}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemL:{ font:{color:{rgb:'10161D'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          itemN:{ font:{color:{rgb:'1F2A37'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box },
          subL:{ fill:{fgColor:{rgb:'F4F8F7'}}, font:{color:{rgb:'37475A'},bold:true}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          subN:{ fill:{fgColor:{rgb:'F4F8F7'}}, font:{color:{rgb:'137A6C'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box },
          dtotL:{ fill:{fgColor:{rgb:'20415A'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          dtotN:{ fill:{fgColor:{rgb:'20415A'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'} },
          grandL:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          grandN:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:14}, alignment:{horizontal:'right',vertical:'center'} }
        };
        function put(r,c,st){ var ref=enc({r:r,c:c}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=st; }
        var rows=[];
        meta.forEach(function(ty,r){ var h=null;
          if(ty==='title'){ put(r,0,S.title); h=26; }
          else if(ty==='date'){ put(r,0,S.date); h=24; }
          else if(ty==='datehdr'){ put(r,0,S.datehdr); h=22; }
          else if(ty==='grphdr'){ for(var cg=0;cg<COLS-1;cg++) put(r,cg,S.grphdr); put(r,COLS-1,S.grphdrN); h=20; }
          else if(ty==='head'){ for(var c=0;c<COLS;c++) put(r,c,S.head); h=20; }
          else if(ty==='bizsub'){ put(r,0,S.za); put(r,1,S.subL); put(r,2,S.subL); put(r,3,S.subL); put(r,4,S.subN); h=18; }
          else if(ty==='item'){ put(r,0,S.za); put(r,1,S.itemCB); put(r,2,S.itemCB); put(r,3,S.itemL); put(r,4,S.itemN); }
          else if(ty==='dtot'){ for(var c4=0;c4<COLS-1;c4++) put(r,c4,S.dtotL); put(r,COLS-1,S.dtotN); h=21; }
          else if(ty==='grand'){ for(var c3=0;c3<COLS-1;c3++) put(r,c3,S.grandL); put(r,COLS-1,S.grandN); h=22; }
          rows.push(h!=null?{hpt:h}:{});
        });
        ws['!rows']=rows;
      }
      var wb=LIB.utils.book_new();
      LIB.utils.book_append_sheet(wb, ws, mode==='daily'?'출고장별품목_일자별':'출고장별품목_합계');
      LIB.writeFile(wb, '출고장별품목_'+(mode==='daily'?'일자별_':'합계_')+(from||'')+((to&&to!==from)?'~'+to:'')+'.xlsx');
      d2Toast('📥 출고장별 품목합계 '+(mode==='daily'?'일자별':'')+' 엑셀 저장 완료 · '+dlab);
    });
  }

  /* 포커스 복귀 시 «날이 바뀐 경우만» 다시 조회한다 (2026-12-26 「그리드 선택하다 보면 조회가 된다」).
     종전엔 자료가 있으면 무조건 재조회라, 메뉴·다른 창을 만진 뒤 표를 누르기만 해도 조회가 돌고 선택이 풀렸다.
     업로드 뒤 갱신은 업로드 쪽(logi-oh.js ssSaveShipoutToDB)이 konetAsqRefresh 로 직접 알려 준다. */
  var _d2FocusTm=0;
  window.addEventListener('focus', function(){
    var now=new Date().getTime();
    if(now-_d2FocusTm<3000) return;
    _d2FocusTm=now;
    if(d2Ymd(new Date())!==D2_TODAY) d2Load();
  });
  /* 자정 넘김 — 포커스가 안 오는 경우(벽 모니터처럼 켜만 둔 화면)도 1분마다 보고, 날이 바뀌었으면 한 번 다시 부른다.
     d2Load 첫머리의 d2DayRollover 가 날짜칸을 새 「내일」로 옮긴다(손으로 고른 날짜면 그 날짜로 다시 부른다). */
  setInterval(function(){ if(d2Ymd(new Date())!==D2_TODAY) d2Load(); }, 60000);
  document.addEventListener('visibilitychange', function(){
    if(document.visibilityState==='visible' && d2Ymd(new Date())!==D2_TODAY) d2Load();
  });

  // ── 대표출고장(물류센터) 다중선택 콤보 — 체크 토글, 전체 클릭 시 선택 해제
  function d2DcToggle(g){ if(D2_DCSEL[g]) delete D2_DCSEL[g]; else D2_DCSEL[g]=1; d2Render(); }
  function d2DcAllSel(){ D2_DCSEL={}; d2Render(); }
  function d2DcOpen(ev){ if(ev) ev.stopPropagation(); var p=document.getElementById('d2DcPop'); if(p) p.classList.toggle('open'); }
  document.addEventListener('click', function(e){
    [['d2DcWrap','d2DcPop'],['d2GordWrap','d2GordPop']].forEach(function(pair){
      var w=document.getElementById(pair[0]), p=document.getElementById(pair[1]);
      if(p && p.classList.contains('open') && w && !w.contains(e.target)) p.classList.remove('open');
    });
  });

  // ── 출고장 그룹(물류센터) 순서 설정 — ▲▼로 이동, localStorage 저장(수정 전까지 고정)
  function d2GordOpen(ev){ if(ev) ev.stopPropagation(); var p=document.getElementById('d2GordPop'); if(p) p.classList.toggle('open'); }
  function d2GordMove(g, dir){
    var base=(window._d2GOrderNow||[]).slice();     // 현재 화면 표시 순서 기준으로 스왑
    var i=base.indexOf(g), j=i+dir;
    if(i<0 || j<0 || j>=base.length) return;
    var tmp=base[i]; base[i]=base[j]; base[j]=tmp;
    D2_GORD=base; d2GordSave(); d2Render();
  }
  function d2GordReset(){ D2_GORD=[]; d2GordSave(); d2Render(); }
  // 데시보드1(부모)에서 순서를 바꾸면 즉시 반영 (같은 출처 localStorage 공유)
  window.addEventListener('storage', function(e){ if(e.key==='logiGroupOrder'){ d2GordLoad(); d2Render(); } });

  // ── 사업장/품목 찾기 / 줌 / 전체화면
  function d2BizFindSet(v){ D2_FIND=(''+(v||'')).trim(); d2Render(); }
  function d2ItemFindSet(v){ D2_IFIND=(''+(v||'')).trim(); d2Render(); }
  function d2FindClear(){
    D2_FIND=''; D2_IFIND='';
    var e=document.getElementById('d2BizFind'); if(e) e.value='';
    var e2=document.getElementById('d2ItemFind'); if(e2) e2.value='';
    d2Render();
  }
  /* 가로표(.d2-mx)도 같이 확대/축소 — 안 넣으면 가로표에서 🔍＋가 먹통이다(2026-08-28) */
  function d2ApplyZoom(){ var ts=document.querySelectorAll('table.d2-tb, table.d2-mx'); for(var i=0;i<ts.length;i++){ ts[i].style.zoom=(D2_ZOOM/100); ts[i].style.setProperty('--d2dh', (36/(D2_ZOOM/100)).toFixed(2)+'px'); } d2Set('d2ZoomLbl', D2_ZOOM+'%'); }
  function d2ZoomIn(){ if(D2_ZOOM<200) D2_ZOOM+=10; d2ApplyZoom(); }
  function d2ZoomOut(){ if(D2_ZOOM>40) D2_ZOOM-=10; d2ApplyZoom(); }
  function d2FullExpand(){ document.getElementById('d2Card').classList.add('d2-full'); }
  function d2FullExit(){ document.getElementById('d2Card').classList.remove('d2-full'); D2_ZOOM=100; d2ApplyZoom(); }

  // ── 출고장 접기/펼치기 (개별 + 물류센터 그룹 + 전체)
  function d2ToggleZone(zn){ if(D2_COLL[zn]) delete D2_COLL[zn]; else D2_COLL[zn]=1; d2Render(); }
  function d2ToggleGroup(g){ if(D2_GCOLL[g]) delete D2_GCOLL[g]; else D2_GCOLL[g]=1; d2Render(); }
  // 상단 접기/펼치기 — 도구줄(.d2-toolbar) + 안내줄(.d2-topbar)만 접는다. 대시보드(ssTbFold)와 같은 규칙.
  //  · ★제목줄(.d2-head = 출고일자·조회·요약숫자·엑셀 업로드)은 접지 않는다 (2026-08-28 「해당라인의 제외」 — CSS 주석 참고).
  //  · ★단추는 둘 — 제목줄 맨 뒤 #d2TbFoldBtn(2026-12-26) 과 셸 맨 위 줄의 [조회조건 접기](konetTbFold)가 여기 d2TbFold 를 부른다.
  //    (2026-08-28: 제목줄에 두었더니 좁은 창에서 잘려 못 눌렀다. 이 화면은 iframe 이라 제 폭을 못 넓힌다)
  //  · 조회바는 #d2Card 밖(형제)이라 body 클래스로 감춘다.
  //  · 저장키는 종전 그대로 konetD2TbFold — 이미 접어 둔 사용자는 다음 접속에 접힌 상태로 열린다.
  function d2TbFoldSet(on){
    var c=document.getElementById('d2Card'); if(!c) return;
    c.classList.toggle('tb-fold', !!on);
    document.body.classList.toggle('tb-fold', !!on);
    var fb=document.getElementById('d2TbFoldBtn');
    if(fb){ fb.innerHTML='<span class="a">'+(on?'▾':'▴')+'</span><span class="t"> '+(on?'조건펼치기':'조건접기')+'</span>'; fb.title=on?'접어 둔 아래 도구줄(찾기·확대·대표출고장·발주목록)을 다시 폅니다':'아래 도구줄을 접습니다 (표가 그만큼 넓게 보입니다)'; }
    try{ localStorage.setItem('konetD2TbFold', on?'1':''); }catch(e){}
    // 셸 단추의 글자(접기 ↔ 펼치기)를 맞춰 준다. 셸 밖에서 단독으로 열려도 조용히 넘어간다.
    try{ if(window.parent && window.parent!==window && window.parent.konetTbFoldSync) window.parent.konetTbFoldSync(!!on); }catch(e){}
  }
  function d2TbFold(){ var c=document.getElementById('d2Card'); d2TbFoldSet(!(c&&c.classList.contains('tb-fold'))); }
  // 접힘·펼침 어느 쪽이든 부른다 — 셸 단추 글자까지 이때 맞춰지므로 '펼침'도 그냥 지나가면 안 된다.
  window.addEventListener('load', function(){ var on=false; try{ on = localStorage.getItem('konetD2TbFold')==='1'; }catch(e){} d2TbFoldSet(on); });

  function d2ToggleAllZones(){
    var ag=d2Aggregate();
    // 렌더(zonesWithItems)와 동일 기준 — 활성행 없이 '삭제행'만 있는 출고장도 접기 대상에 포함
    var zs=ag.zoneOrder.filter(function(zn){ var z=ag.zones[zn]; return Object.keys(z.rows).length>0 || (z.delRows&&z.delRows.length>0); });
    var allColl = zs.length>0 && zs.every(function(zn){ return !!D2_COLL[zn]; });
    D2_COLL={}; D2_GCOLL={};
    if(!allColl) zs.forEach(function(zn){ D2_COLL[zn]=1; });
    d2Render();
  }

  function d2Today(){ d2DayRollover(); document.getElementById('d2DateFrom').value=D2_TODAY; document.getElementById('d2DateTo').value=D2_TODAY; d2Load(); }
  function d2Month(){
    var d=new Date(), y=d.getFullYear(), m=d.getMonth(), last=new Date(y,m+1,0).getDate();
    document.getElementById('d2DateFrom').value=y+'-'+d2Pad(m+1)+'-01';
    document.getElementById('d2DateTo').value=y+'-'+d2Pad(m+1)+'-'+d2Pad(last);
    d2Load();   // 당월=기간 조회 → 출고일자별 독립 블록으로 표시
  }
  // 전체 — 출고일자 무관 DB 전체를 출고일자별 블록으로 (날짜칸 비우고 조회)
  function d2All(){
    var f=document.getElementById('d2DateFrom'), t=document.getElementById('d2DateTo');
    if(f) f.value=''; if(t) t.value='';
    d2Load();
  }

  // ── 대표사업장 판정 (데시보드1 ssRowBrand 동일): 사업장코드→TBL_BIZI_MST 매핑, 없으면 품목명 () 접두어
  function d2Brand(r){
    var bc=(''+((r&&r.bizCode)||'')).trim();
    if(bc && D2_BIZI[bc]) return D2_BIZI[bc];
    var m=/^\(([^)]+)\)/.exec((r&&r.item)||'');
    return m?m[1]:'기타·공통';
  }
  // TBL_BIZI_MST 조회 → D2_BIZI{사업장코드:대표사업장명}
  function d2LoadBizi(cb){
    fetch(CTX+'/shipout/selectBiziMst.do', { method:'POST', credentials:'same-origin' })
    .then(function(res){ return res.text(); })
    .then(function(txt){
      try{ var j=JSON.parse(txt); var m={}, mt={};
        (j.data||[]).forEach(function(o){
          var c=(''+(o.bizCd||'')).trim(); if(!c) return;
          m[c]=(''+(o.bizNm||'')).trim();
          /* 공통 매칭 (2026-08-28) — 이름이 비면 코드라도 쓴다. 둘 다 비면 담지 않는다
             = 그 사업장은 <매칭 없음> 이고, 가로표에서 원래 사업장 이름 그대로 나온다. */
          var mn=(''+(o.matchNm||'')).trim() || (''+(o.matchCd||'')).trim();
          if(mn) mt[c]=mn;
        });
        D2_BIZI=m; D2_BIZMT=mt; }
      catch(e){}
      if(cb) cb();
    })
    .catch(function(){ if(cb) cb(); });
  }

  // ── DB 조회: 단일 일자(시작=종료)만 조회. 기간 모드는 현재 데이터로 렌더만. (데시보드1과 동일 규칙)
  // ── 대시보드1↔2 출고일자 조건 동기화 (localStorage 'logiShipDate' 공유 + storage 이벤트) ──
  var _d2DateSyncing=false;
  function d2SaveSharedDate(){
    try{ localStorage.setItem('logiShipDate', JSON.stringify({
      from:(document.getElementById('d2DateFrom')||{}).value||'',
      to:(document.getElementById('d2DateTo')||{}).value||'' })); }catch(e){}
  }
  function d2ApplySharedDate(){   // 저장된 공유 날짜 적용(있으면 true)
    try{ var d=JSON.parse(localStorage.getItem('logiShipDate')||'null'); if(!d) return false;
      var f=document.getElementById('d2DateFrom'), t=document.getElementById('d2DateTo');
      if(f && d.from!=null) f.value=d.from; if(t && d.to!=null) t.value=d.to; return true;
    }catch(e){ return false; }
  }
  window.addEventListener('storage', function(e){   // 대시보드1에서 날짜 바꾸면 따라가기
    if(e.key!=='logiShipDate') return;
    try{ var d=JSON.parse(e.newValue||'null'); if(!d) return;
      var f=document.getElementById('d2DateFrom'), t=document.getElementById('d2DateTo'); if(!f||!t) return;
      if(f.value===(d.from||'') && t.value===(d.to||'')) return;
      _d2DateSyncing=true; f.value=d.from||''; t.value=d.to||''; d2Load(); _d2DateSyncing=false;
    }catch(_){}
  });
  /* ── 날짜칸 자동조회 끄기 (2026-08-28 요청 「날짜 선택하면 자동검색인데 조회버튼 실행해야 되게」) ──
       날짜칸의 onchange 는 이제 조회를 부르지 않고 <조회를 눌러 달라는 표시>만 켠다.
       ⚠표시를 반드시 두는 이유 : 자동조회를 끄면 「바꾼 날짜」와 「화면의 표」가 다른 시간이 생긴다.
         표시가 없으면 옛 자료를 새 날짜의 자료로 잘못 읽는다.
       ※값을 코드로 넣는 곳(당일·당월·전체·공유날짜 복원)은 change 가 안 도므로 표시도 안 켜진다 — 그대로 두면 된다. */
  function d2DateDirty(){
    var b=document.getElementById('d2BtnSearch'); if(b) b.classList.add('need');
    var m=document.getElementById('d2NeedMsg');   if(m) m.style.display='inline';
  }
  function d2DateClean(){
    var b=document.getElementById('d2BtnSearch'); if(b) b.classList.remove('need');
    var m=document.getElementById('d2NeedMsg');   if(m) m.style.display='none';
  }
  /* ── 조회 기간 제한 : 최대 3개월 (2026-08-28 요청 「3달 이상은 조회 안되게」) ──────────
       왜 : 기간 조회는 날짜별 블록을 전부 그린다. 몇 달치를 한 번에 부르면 DB·화면이 함께 느려지고,
            실제로 그렇게 넓게 보는 일도 없다(월 단위로 본다).
       기준 : 시작 + 3개월 <보다 뒤>면 막는다 — 딱 3개월(1/16 ~ 4/16)까지는 된다.
       ⚠[전체]는 날짜를 <비우고> 부르는 별도 경로다 — 여기 걸리지 않는다(f·t 가 비면 통과).
       막을 때 [조회]의 강조는 그대로 둔다 — 아직 조회가 안 됐다는 표시라서. */
  /* ★[2026-12-25 사용자 「일주일 이상 조회 못하게」] 종전 3개월 → 7일(시작일 포함). 날짜를 비운 «전체» 조회도 막는다. */
  var D2_MAX_DAYS = 7;
  function d2RangeTooLong(){
    var f=(document.getElementById('d2DateFrom')||{}).value||'';
    var t=(document.getElementById('d2DateTo')||{}).value||'';
    if(!f && !t) return { empty:true };                      // 전체(날짜 없음) — 이제 조회하지 않는다
    if(!f || !t || f > t) return null;                       // 한쪽 빈값·뒤집힌 값은 d2DateClean 이 다룬다
    var a=new Date(f+'T00:00:00'), b=new Date(t+'T00:00:00');
    var days=Math.round((b-a)/86400000)+1;
    if(days<=D2_MAX_DAYS) return null;
    return { from:f, to:t, days:days };
  }
  function d2Load(){
    d2DayRollover();   // 날이 바뀌었으면 옛 「내일」(=오늘)을 새 내일로 — 저장(logiShipDate) 전에 해야 다른 탭으로 안 번진다
    var over=d2RangeTooLong();
    if(over){
      d2Toast(over.empty ? '⚠️ 납기일자를 넣어 주세요. (전체 조회는 할 수 없습니다 — <b>최대 '+D2_MAX_DAYS+'일</b>)'
        : '⚠️ 조회 기간은 <b>최대 '+D2_MAX_DAYS+'일(일주일)</b>입니다.<br>지금 고른 기간 '+over.from+' ~ '+over.to+' ('+over.days+'일) 은 너무 깁니다 — 납기일자를 줄여 주세요.');
      d2LoadingOff();
      return;
    }
    d2DateClean(); d2LoadingOn(); if(!_d2DateSyncing) d2SaveSharedDate(); _d2LoadInner();
  }   // 조회 시작(분류표는 안에서 병렬 조회) + 날짜 공유 저장
  // ★속도 개선(2026-07-31): 종전엔 분류표→출고→직전배치→차수이력 4건을 순차 호출해 최초 진입이
  //   합산 지연(운영 실측 약 0.5+0.7+2.2+1.3 ≈ 4.8초)이었다 → 4건을 병렬로 던지고 전부 도착하면 1회 렌더.
  //   체감 대기 = 가장 느린 1건(직전배치 ≈ 2.2초) 수준. 쿼리·서버는 무변경(JSP만).
  function _d2LoadInner(){
    /* ★조회할 때마다 현재고를 다시 읽는다 (2026-09-10 요청) — 여기서 캐시를 버리면
         d2Render 의 「없으면 불러온다」 가지가 알아서 새로 읽어 온다. 조회 경로가 모두 이 함수로 모이므로
         [조회]·[당일]·[당월]·[전체] 어느 쪽으로 들어와도 같다. (뷰 전환·다시 그리기만으로는 안 읽는다) */
    d2StockInvalidate();
    if(window.ppvLoad) window.ppvLoad();   /* 상품 사진 정보 (2026-12-24) */
    d2ZhLoad();                 // 통상 출고장 이력(2026-09-16) — 조회 구간이 바뀔 때만 다시 받는다. 늦게 와도 그때 배지를 입힌다
    var f=(document.getElementById('d2DateFrom')||{}).value||'';
    var t=(document.getElementById('d2DateTo')||{}).value||'';
    // 단일일자(시작=종료)=기존 배치 매트릭스 경로. 그 외(기간·전체)=날짜별 독립 블록 경로.
    _d2PerfStart();
    if(!(f && f===t)){ _d2LoadRange(f, t); return; }
    var _body='shpoutDt='+encodeURIComponent(f);
    var pBizi=new Promise(function(done){ d2LoadBizi(done); });   // 분류표(TBL_BIZI_MST) — 렌더 전까지만 도착하면 됨
    // 현재 배치 — 실패 시에도 렌더는 한 번만(전부 도착 후). 오류 문구/토스트는 종전과 동일.
    var pMst=fetch(CTX+'/shipout/selectShipoutMst.do', {
      method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin', body:_body
    })
    .then(function(res){ return res.text().then(function(txt){ return {status:res.status, ok:res.ok, txt:txt}; }); })
    .then(function(r){
      if(!r.ok){ D2_SRC='⚠️ DB 조회 HTTP '+r.status; D2_UP=false; D2_DATA=[]; d2Toast('⚠️ 출고 조회 실패 (HTTP '+r.status+')'); return; }
      var j; try{ j=JSON.parse(r.txt); }catch(e){ D2_SRC='⚠️ 응답형식 오류'; D2_UP=false; D2_DATA=[]; d2Toast('⚠️ 조회 응답이 JSON이 아닙니다'); return; }
      var rows=(j&&j.data)||[];
      D2_DATA = rows.map(function(o){ return d2MapRow(o, f); });
      D2_UP = rows.length>0;
      D2_SRC = rows.length>0 ? ('🗄️ DB 조회 '+f+' · '+rows.length+'건') : ('🗄️ DB '+f+' — 데이터 없음');
      /* 정산서로 읽은 행 수 — 납기일자에 정산서가 있는 행(2026-09-03 규칙) */
      var _ns=0; D2_DATA.forEach(function(r){ if(r.settle) _ns++; }); if(_ns) D2_SRC+=' · 📄 정산서 반영 '+_ns+'건';
      D2_COLL={};
    })
    .catch(function(e){ D2_SRC='⚠️ DB 통신오류'; D2_UP=false; D2_DATA=[]; d2Toast('⚠️ 출고 조회 통신오류: '+e.message); });
    // 직전 배치(이력) — 실패해도 현재본은 그대로 표시
    var pPrev=fetch(CTX+'/shipout/selectShipoutPrev.do', {
      method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin', body:_body
    })
    .then(function(res){ return res.ok?res.text():''; })
    .then(function(txt){ var pj; try{ pj=JSON.parse(txt); }catch(e){ pj=null; }
      var prows=(pj&&pj.data)||[]; D2_PREV=prows.map(function(o){ return d2MapRow(o, f); }); })
    .catch(function(){ D2_PREV=[]; });
    // 차수 매트릭스용 전 배치(모든 출고장)
    var pHist=fetch(CTX+'/shipout/selectShipoutHistAll.do', {
      method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin', body:_body
    })
    .then(function(res){ return res.ok?res.text():''; })
    .then(function(txt){ var hj; try{ hj=JSON.parse(txt); }catch(e){ hj=null; }
      var hrows=(hj&&hj.data)||[]; D2_HISTALL=hrows.map(function(o){ return d2MapRow(o, f); }); })
    .catch(function(){ D2_HISTALL=[]; });
    d2LoadStep(4); [pBizi, pMst, pPrev, pHist].forEach(function(p){ p.then(d2LoadStepDone, d2LoadStepDone); });   /* 진행 단계 (2026-11-24) */
    Promise.all([pBizi, pMst, pPrev, pHist]).then(function(){ _d2Perf('단일일자 '+f); d2LoadRenderSoon(function(){ d2Render(); _d2PerfDraw(); }); });
  }

  /* ── 속도 계측 (2026-08-07 요청) ──────────────────────────────────
       이 화면은 조회 4개(분류표·현재배치·직전배치·차수이력)를 **동시에** 부르고
       전부 도착한 뒤 한 번만 그린다. 그래서 체감 시간 = **가장 느린 조회 하나**다.
       어느 조회가 발목을 잡는지 모르면 엉뚱한 곳을 고치게 되므로, 넷을 따로 잰다.
       F12 콘솔에 [출고현황표] 로 찍힌다. */
  var _d2T0=0, _d2Mark={};
  function _d2PerfStart(){
    _d2T0=(window.performance&&performance.now)?performance.now():0; _d2Mark={};
    /* fetch 를 잠깐 감싸 각 조회의 왕복 시간을 잰다 — 원래 호출부는 손대지 않는다 */
    if(window._d2FetchWrapped) return; window._d2FetchWrapped=true;
    var of=window.fetch;
    window.fetch=function(u,o){
      var nm=String(u||'').split('/').pop().split('?')[0];
      if(nm.indexOf('.do')<0) return of.apply(this,arguments);
      var t=(window.performance&&performance.now)?performance.now():0;
      return of.apply(this,arguments).then(function(r){
        var e=(window.performance&&performance.now)?performance.now():0;
        _d2Mark[nm]=Math.round(e-t); return r;
      });
    };
  }
  function _d2Perf(lab){
    if(!window.console||!console.log) return;
    var t=(window.performance&&performance.now)?performance.now():0;
    var parts=[], mx=0;
    for(var k in _d2Mark){ parts.push(k.replace('.do','')+' '+_d2Mark[k]+'ms'); if(_d2Mark[k]>mx) mx=_d2Mark[k]; }
    /* ★'조회합계'는 벽시계가 아니라 **가장 느린 조회**로 잡는다 —
         넷을 동시에 부르므로 체감 시간은 합이 아니라 최댓값이고,
         벽시계로 재면 렌더 경로에 따라 0ms 같은 엉뚱한 값이 찍힌다(2026-08-07 관찰). */
    console.log('[출고현황표] '+lab+' · 가장느린조회 '+mx+'ms'
      +(parts.length?(' · '+parts.join(' / ')):'')+' · 행 '+(D2_DATA?D2_DATA.length:0)+'건');
    _d2T0=t;   // 여기서부터는 그리기 시간
  }
  function _d2PerfDraw(){
    if(!window.console||!console.log||!_d2T0) return;
    var t=(window.performance&&performance.now)?performance.now():0;
    console.log('[출고현황표] 그리기 '+Math.round(t-_d2T0)+'ms');
    _d2T0=0;
  }

  // 기간/전체 조회 — 날짜별 독립 블록용. (직전배치는 단일일자 전용이라 생략)
  //  ★속도 개선(2026-07-31): 출고·차수이력·분류표를 병렬 조회 후 1회 렌더(단일일자 경로와 동일 방침).
  function _d2LoadRange(f, t){
    _d2PerfStart();
    var body, lab;
    if(f && t){ body='shpoutDtFrom='+encodeURIComponent(f)+'&shpoutDtTo='+encodeURIComponent(t); lab=f+' ~ '+t; }
    else      { body=''; lab='전체(전 기간)'; }   // 날짜 비우면 전 기간
    var pBizi=new Promise(function(done){ d2LoadBizi(done); });
    var pMst=fetch(CTX+'/shipout/selectShipoutMst.do', {
      method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin', body:body
    })
    .then(function(res){ return res.text().then(function(txt){ return {ok:res.ok, status:res.status, txt:txt}; }); })
    .then(function(r){
      if(!r.ok){ D2_SRC='⚠️ DB 조회 HTTP '+r.status; D2_UP=false; D2_DATA=[]; d2Toast('⚠️ 출고 조회 실패 (HTTP '+r.status+')'); return; }
      var j; try{ j=JSON.parse(r.txt); }catch(e){ D2_SRC='⚠️ 응답형식 오류'; D2_UP=false; D2_DATA=[]; d2Toast('⚠️ 조회 응답이 JSON이 아닙니다'); return; }
      var rows=(j&&j.data)||[];
      D2_DATA = rows.map(function(o){ return d2MapRow(o, f); });
      D2_UP = rows.length>0;
      var nd={}; D2_DATA.forEach(function(x){ nd[x.date]=1; });
      D2_SRC = rows.length>0 ? ('🗄️ DB 조회 '+lab+' · '+rows.length+'건 · '+Object.keys(nd).length+'일') : ('🗄️ DB '+lab+' — 데이터 없음');
      D2_COLL={};
    })
    .catch(function(e){ D2_SRC='⚠️ DB 통신오류'; D2_UP=false; D2_DATA=[]; d2Toast('⚠️ 출고 조회 통신오류: '+e.message); });
    // 배치이력(현재/직전 차수) 기간 조회 → 날짜별 블록에서 각 날짜로 필터해 사용 (단일일자와 동일 로직)
    var pHist=fetch(CTX+'/shipout/selectShipoutHistAll.do', {
      method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin', body:body
    })
    .then(function(res){ return res.ok?res.text():''; })
    .then(function(txt){ var hj; try{ hj=JSON.parse(txt); }catch(e){ hj=null; }
      var hrows=(hj&&hj.data)||[]; D2_HISTALL=hrows.map(function(o){ return d2MapRow(o, f); }); })
    .catch(function(){ D2_HISTALL=[]; });
    D2_PREV=[];   // 신규/삭제 비교는 기간 모드에서 생략(종전과 동일)
    d2LoadStep(3); [pBizi, pMst, pHist].forEach(function(p){ p.then(d2LoadStepDone, d2LoadStepDone); });   /* 진행 단계 (2026-11-24) */
    Promise.all([pBizi, pMst, pHist]).then(function(){ _d2Perf(lab); d2LoadRenderSoon(function(){ d2Render(); _d2PerfDraw(); }); });
  }
  // DB행 → 화면행 매핑(현재/직전 공용). date = 행의 실제 출고일자(SHPOUT_DT) — 기간조회 시 날짜별 분리에 사용
  // 화면 표시용 물류센터 그룹 치환 — 특정 물류센터코드는 하나의 대표그룹으로 묶어 표시(DB 저장은 무관)
  var D2_DCGROUP=window.konetDc.GROUP;      // ★단일 원천 asset/js/dc-map.js(TBL_DC_MST) — 2026-09-16 통합
  var D2_ZONEORDER=window.konetDc.ORDER;    // 묶음 안 표시 차례도 같은 표
  function d2ZoneRank(ag, zn){
    var z=ag.zones[zn]; var cd=(z&&z.dcCd)||'';
    var i=D2_ZONEORDER.indexOf(cd);
    if(i<0 && /제주/.test(zn)) i=D2_ZONEORDER.indexOf('E600');   // 이름에 제주 있으면 E600 위치로(코드 누락 대비)
    return i<0 ? 999 : i;
  }
  function d2ZonesSorted(ag){   // 지정 순서 우선, 나머지는 이름순
    return ag.zoneOrder.slice().sort(function(a,b){
      var ra=d2ZoneRank(ag,a), rb=d2ZoneRank(ag,b);
      if(ra!==rb) return ra-rb;
      var c=d2CenterNm(a).localeCompare(d2CenterNm(b),'ko'); if(c!==0) return c;   // rank 동률이면 센터끼리 묶어야 소계가 안 갈라진다
      var na=d2InwhNo(a), nb=d2InwhNo(b); if(na!==nb) return na-nb;   // ★입고장 번호 먼저(2026-09-01 「배송조건과 똑같이」)
      var ja=/\s직송$/.test(a)?1:0, jb=/\s직송$/.test(b)?1:0;
      if(ja!==jb) return ja-jb;   // 같은 입고장 안에서만 직송이 아래(2026-08-30 → 2026-09-01 범위 축소)
      return a.localeCompare(b,'ko');
    });
  }
  /* 낱알 → 물류센터명 (끝 ' 직송'·숫자 떼기) — 가로표 센터 소계용 전역판.
     ⚠같은 식이 d2BuildTableInner(d2CenterOf)·엑셀(d2CenterOfX)에도 지역함수로 있다 — 규칙 바꾸면 셋 다. */
  function d2CenterNm(zn){ return (''+zn).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim(); }
  /* ★낱알 → 입고장 번호 (2026-09-01 「직송도 배송조건과 똑같이 입고장별로」).
     낱알 = 물류센터명 + 입고장 [+ ' 직송'] 이므로 ' 직송' 을 뗀 뒤 끝 숫자가 입고장이다.
     정렬을 <센터 → 입고장 → 직송여부> 로 만들어 「평택물류센터1 · 평택물류센터1 직송 · 평택물류센터2」 순이 되게 한다.
     입고장이 없으면 -1(센터 맨 앞) — 종전 이름순과 같은 자리.
     ⚠logi-oh.js 에 같은 식이 ssInwhNo 로 있다 — 규칙을 바꾸면 둘 다. */
  function d2InwhNo(zn){ var m=(''+zn).replace(/\s*직송$/,'').match(/(\d+)\s*$/); return m ? +m[1] : -1; }
  /* ★낱알 <표시 라벨> (2026-09-02 요청 「평택물류센터1 출고장 → 평택 1 배송 / 평택 1 직송」).
       데이터 키(zn = '평택물류센터1' / '평택물류센터1 직송')는 **그대로** 둔다 — 정렬·센터 소계·🗑 삭제키·
       가로표 선택(D2_MXZSEL)·저장된 출고장 순서(물류센터명)가 전부 이 키를 본다. 바꾸는 것은 **글자뿐**.
     표기 = 센터 축약(물류센터/센터 꼬리 뗌) + [입고장 번호] + 배송|직송.
       입고장이 없으면 「평택 배송 / 평택 직송」(사용자 예시 그대로).
     ⚠물류센터 낱알이 아니면(옛 양식 존값 'A8' 등 — dcNm 없이 들어온 것) null → 호출부가 종전 표기를 쓴다.
       판정 = 센터명이 '센터' 로 끝나는가. 이름 규칙이 바뀌면 여기부터 볼 것.
     ⚠logi-oh.js(데시보드2)에 같은 식이 ssZoneLab* 로 있다 — 표기를 바꾸면 둘 다. */
  function d2ZoneLab(zn){
    var c=d2CenterNm(zn);
    if(!c || !/센터$/.test(c)) return null;
    var no=d2InwhNo(zn);
    return { ctr:c.replace(/\s*(물류)?센터$/,'').trim()||c, no:(no>=0?no:null), jik:/\s직송$/.test(zn) };
  }
  function d2ZoneLabText(zn){            // 엑셀·title 용 순수 글자
    var L=d2ZoneLab(zn); if(!L) return ''+zn;
    return L.ctr+(L.no!==null?(' '+L.no):'')+' '+(L.jik?'직송':'배송');
  }
  /* ★입고장 소계(isub)용 — 배송/직송을 뗀 이름과 묶음키 (2026-09-02 「오산 5 (배송 7 · 직송 1)」).
       이름 = '오산 5'(센터축약+입고장) / 키 = 센터명|입고장번호. 같은 입고장의 배송·직송이 한 키로 묶인다.
     ⚠물류센터 낱알이 아니면(옛 양식 존값) 낱알 자체를 키로 써 <혼자 있는 묶음>이 되어 소계가 안 생긴다. */
  function d2ZoneBase(zn){ var L=d2ZoneLab(zn); if(!L) return ''+zn; return L.ctr+(L.no!==null?(' '+L.no):''); }

  /* ═══ 통상 출고장 대비 «이상» 배지 (2026-09-16, 분석 §② 빠진 것 2) ═══
       「이 사업장은 늘 평택1인데 이번만 김해3」을 아무도 안 보고 있었다 — 직송 오배송의 마지막 구멍.
       ★판정 단위 = **물류센터명+입고장**(직송 꼬리는 뗀다). 배송↔직송은 정상 짝이고 P1-d 「🔁 전환」이 따로 잡는다.
       ★운영 실측(90일) : 센터는 **한 번도 안 바뀌었다**(1,381곳 전부 센터 1개) · 입고장까지 보면 188곳이 두 곳 이상.
         그중 «주력 90%↑» 는 17곳뿐이라, 아래 임계로 거르면 8월 이후 6주에 **처음 가는 곳 23건(사업장마다 한 번씩)** ·
         드물게 가는 곳 26건만 남는다(날마다 0~2건). 이 숫자를 바꾸려면 그 실측부터 다시 할 것.
       ★자료는 조회 때 한 번 받는다(1,687줄) — 실패하면 배지만 안 뜬다(화면은 그대로). */
  var D2_ZH=null, D2_ZH_KEY='';        // { 사업장코드 : {z:{출고장:날짜수}, tot:합, mx:최다} }
  var D2_ZH_MIN=5;                     // 이력이 이만큼(날짜 수)은 쌓여야 판정한다 — 새 사업장은 안 본다
  function d2ZoneKeyOf(zn){ return (''+(zn||'')).replace(/\s*직송$/,'').trim(); }   // 서버 낱알과 같은 꼴(직송 뗌)
  /* 조회 기간 앞 90일을 학습 구간으로 — 보고 있는 날짜 자체는 뺀다(오늘 잘못 온 것이 '통상'이 되면 안 된다) */
  function d2ZhRange(){
    var f=(document.getElementById('d2DateFrom')||{}).value||'';
    var base=/^\d{4}-\d{2}-\d{2}$/.test(f) ? new Date(f+'T00:00:00') : new Date();
    var to=new Date(base.getTime()-86400000), fr=new Date(to.getTime()-90*86400000);
    var p=function(d){ return d.getFullYear()+d2Pad(d.getMonth()+1)+d2Pad(d.getDate()); };
    return [p(fr), p(to)];
  }
  function d2ZhLoad(){
    var r=d2ZhRange(), key=r[0]+'~'+r[1];
    if(D2_ZH && D2_ZH_KEY===key) return;          // 같은 구간이면 다시 안 받는다
    D2_ZH_KEY=key;
    fetch(CTX+'/shipout/bizZoneHist.do', { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'dlvDtFrom='+r[0]+'&dlvDtTo='+r[1] })
      .then(function(res){ return res.json(); })
      .then(function(j){
        var m={};
        ((j&&j.data)||[]).forEach(function(o){
          var b=(''+(o.bizCd||'')).trim(), z=d2ZoneKeyOf(o.zone), d=(+o.days||0);
          if(!b || !z || d<=0) return;
          var e=m[b]||(m[b]={z:{}, tot:0, mx:0});
          e.z[z]=(e.z[z]||0)+d; e.tot+=d; if(e.z[z]>e.mx) e.mx=e.z[z];
        });
        D2_ZH=m; d2Render();                       // 늦게 와도 그때 배지를 입힌다
      })
      .catch(function(){ D2_ZH=D2_ZH||{}; });      // 실패 = 배지 없음(조회 전용이라 화면을 막지 않는다)
  }
  /* 배지 — 빨강 ⚠ = 이 사업장이 **처음 가는** 출고장 / 주황 = 드물게(10% 이하) 가는 곳. 그 밖에는 아무것도 안 붙인다. */
  function d2ZoneOddBadge(bizCode, zn){
    if(!D2_ZH) return '';
    var b=(''+(bizCode||'')).trim(); if(!b) return '';
    var e=D2_ZH[b]; if(!e || e.tot<D2_ZH_MIN) return '';
    if(e.mx/e.tot < 0.9) return '';                                   // 여러 곳을 고루 쓰는 사업장 — 판정하지 않는다
    var cur=d2ZoneKeyOf(zn), n=e.z[cur]||0;
    if(n/e.tot > 0.1) return '';                                      // 늘 가던 곳(또는 자주 가는 곳)
    var usual='', um=0;
    Object.keys(e.z).forEach(function(k){ if(e.z[k]>um){ um=e.z[k]; usual=k; } });
    var tip='이 사업장은 최근 '+e.tot+'일 중 '+um+'일을 「'+d2ZoneBase(usual)+'」로 보냈습니다.\n'
          + '이번 출고장 「'+d2ZoneBase(cur)+'」는 '+(n?('그중 '+n+'일뿐입니다.'):'최근 이력에 없습니다.')+'\n'
          + '발주현황표가 맞는지 확인해 주세요. (배송↔직송 전환은 위 변경 알림이 따로 알립니다)';
    return ' <span class="zodd'+(n?' rare':'')+'" title="'+d2Esc(tip)+'">'+(n?'△':'⚠')+' '+d2Esc(d2ZoneBase(usual))+'</span>';
  }
  function d2InwhKey(zn){ var L=d2ZoneLab(zn); if(!L) return 'Z:'+zn; return d2CenterNm(zn)+'|'+(L.no===null?'-':L.no); }
  function d2ZoneLabHtml(zn, unit){      // 화면용 — 「직송」 낱말만 빨강(.jkw). 라벨을 못 만들면 종전 표기(+단위)
    var L=d2ZoneLab(zn);
    if(!L) return d2Esc(zn).replace(/\s직송$/,' <span class="jkw">직송</span>')+(unit?(' '+unit):'');
    return d2Esc(L.ctr)+(L.no!==null?(' '+L.no):'')+' '+(L.jik?'<span class="jkw">직송</span>':'배송');
  }
  /* ★센터별 바탕색 (2026-09-02 요청 「센터별로 구별하기 쉽게 바탕색」) — 출고장 칸(목록 td.zone · 가로표 td.cn)에 건다.
       색은 센터명 해시로 고른다 → 조회할 때마다·화면(목록/가로표/엑셀)마다 **같은 센터 = 같은 색**.
       (그리는 순서로 매기면 필터·접기 상태에 따라 색이 바뀐다.) 옅은 톤 8색 — 글자색(직송 빨강)은 그대로 읽힌다. */
  /* ⚠배수 97 · 9색은 실제 센터 7곳(용인·왜관·김해·광주·평택·제주·오산)이 전부 다른 칸에 떨어지도록 골라 낸 값
       (31·8색은 평택·왜관·김해·오산 4곳이 같은 색으로 겹쳤다 — 2026-09-02 실측). 센터가 늘면 겹칠 수 있으니 다시 확인할 것.
       logi-oh.js SS_CTRPAL/ssCtrBg 와 반드시 같은 값 — 두 대시보드가 같은 센터 = 같은 색. */
  var D2_CTRPAL=['#e8f4f0','#eef0fb','#fdf1e6','#e8f1fb','#fbeef2','#f0f6e6','#fbf5e4','#eef3f6','#f3ecf7'];
  function d2CtrBg(zn){
    var c=d2CenterNm(zn); if(!c) return '';
    var h=0; for(var i=0;i<c.length;i++) h=((h*97)+c.charCodeAt(i))>>>0;
    return D2_CTRPAL[h%D2_CTRPAL.length];
  }
  /* 배송/직송 나눔 라벨 — 합계 줄 이름 뒤에 「(배송 X · 직송 Y)」 (2026-08-30 「배송직송 합계표시 출고장별」).
     직송이 없는 센터는 빈 문자열(표시 없음 — 전부 배송이라 나눌 것이 없다). */
  function d2BdxLabel(delSum, jikSum){
    if(!(jikSum>0)) return '';
    /* ★(배송 X · 직송 Y)도 합계 줄과 <같은 굵기·같은 크기> (2026-09-02 「합계쪽은 전체가 진하게 표시」) —
         종전엔 600·0.92em 이라 정작 나눔 숫자가 흐리게 보였다. 크기 지정을 없애 줄 글자를 그대로 따른다. */
    return ' <span style="font-weight:800">(배송 '+d2Num(delSum)+' · <span class="jkw">직송</span> '+d2Num(jikSum)+')</span>';
  }
  /* 엑셀용 — 위와 같은 문구의 <순수 글자> 판(엑셀 셀에는 HTML 을 넣을 수 없다). 규칙을 바꾸면 둘 다(2026-09-02) */
  function d2BdxText(delSum, jikSum){
    if(!(jikSum>0)) return '';
    return ' (배송 '+d2Num(delSum)+' · 직송 '+d2Num(jikSum)+')';
  }
  /* ★납기현황표의 수량 = «라벨수량 그대로» (2026-11-24 저녁 사용자 「납기현황표는 라벨수량 그대로 보여줘」 — 사용자가 올린 엑셀(발주현황표)의 라벨수량과 화면이 같은지 본다).
       라벨수량이 없는 옛 줄만 수량(CUR_QTY). 같은 날 낮의 「라벨수량 · 수량이 더 크면 수량」 은 이 화면에서는 쓰지 않는다 —
       ⚠그 규칙은 재고·월별 출고현황·매출내역(서버 SQL · logi-oh.js ssShipQty)에는 그대로 있다. 여기와 일부러 다르다(11월 3,668줄 중 24줄이 갈린다). 맞추려고 되돌리지 말 것 */
  function d2ShipQty(o){ var hasL=(o.labelQty!=null&&o.labelQty!==''); if(hasL) return (+o.labelQty||0);
    return (o.curQty!=null&&o.curQty!=='')?(+o.curQty||0):0; }
  function d2MapRow(o, f){
    var dcNm=(''+(o.dcNm||'')).trim(), inwh=(''+(o.inwh||'')).trim();
    /* ★배송/직송 구분 (2026-08-30) — 데시보드2(logi-oh.js SHIP_DATA 매핑)와 같은 규칙.
       직송 행(ZONE 또는 배송구분='직송')은 '물류센터명 직송' 낱알로 따로. */
    var _rz=(''+(o.zone||'')).trim(), _jk=(_rz==='직송'||(''+(o.dlvGb||'')).trim()==='직송');
    var zone = dcNm ? (dcNm+inwh+(_jk?' 직송':'')) : _rz;   // ★직송도 입고장까지(2026-09-01 「배송조건과 똑같이」)
    var bizNm=(''+(o.bizNm||'')).trim(), bizCd=(''+(o.bizCd||'')).trim();
    var bizLbl = bizCd ? (bizNm ? (bizNm+' ['+bizCd+']') : ('['+bizCd+']')) : bizNm;
    var _dlv=(''+(o.dlvDt||'')).trim(); if(/^\d{8}$/.test(_dlv)) _dlv=_dlv.slice(0,4)+'-'+_dlv.slice(4,6)+'-'+_dlv.slice(6,8);
    var _sd=(''+(o.shpoutDt||'')).trim(); if(/^\d{8}$/.test(_sd)) _sd=_sd.slice(0,4)+'-'+_sd.slice(4,6)+'-'+_sd.slice(6,8);
    var _dcCd=(''+(o.dcCd||'')).trim();
    var _grp=D2_DCGROUP[_dcCd] || (/제주/.test(dcNm) ? '오산센터' : dcNm);   // E200/E400/E300/E700 + 제주(이름) → '오산센터' 그룹
    return { code:(''+(o.itemCd||'')).trim(), item:(''+(o.itemNm||'')).trim(),
             /* ★출고수량 = 라벨수량(LABEL_QTY) (2026-09-01 사용자 확정 「수량은 라벨수량을 출고수량으로」) —
                  LABEL_QTY 가 없는 옛 행만 CUR_QTY(수량) 폴백. logi-oh.js ssOutQty 와 같은 규칙(한쪽만 고치면 두 대시보드가 어긋난다). */
             biz:bizLbl, bizCode:bizCd, dc:_grp, dcCd:_dcCd, inwh:inwh, zone:zone,
             /* ★정산서 반영 (2026-09-03 규칙): 납기일자에 정산서가 있으면(settleYn=Y) 발주수량 대신 정산수량(settleQty, 발주라인 비율 배분).
                  원장·출고재고현황과 같은 규칙. 이력(selectShipoutHistAll·Prev)엔 settleYn 이 없어 발주수량 그대로.
                ★★[2026-11-24 원복 — 사용자 「납기현황표도 원래대로 원복해줘(오류수정은 유지하고)」] 같은 날 「현재 = 발주수량 · 다르면 정산 n 배지」로 바꿨다가 되돌렸다
                  (월별 출고현황과 같이 — 발주 ↔ 정산 대사는 「정산서 누락 조회」가 맡는다). 다시 꺼내지 말 것.
                  남긴 오류 수정 = ①정산서 짝이 없어 0 이 된 줄을 «삭제» 대신 「정산 0」으로(아래 z.s0 · ordQty) ②발주 쪽 수량 = 라벨수량 · 수량이 더 크면 수량(d2ShipQty).
                ★★★[2026-11-24 저녁 — 사용자 「납기현황표는 정산서와 상관없이 발주현황표 받은대로」] 납기현황표·납기세부조회는 이제 «늘» 발주현황표 수량이다.
                  정산서가 와도 수량을 갈아 끼우지 않는다(settle 은 늘 false) — 그래서 「📄 정산서 반영 n건」 글·「정산 0」 구분(z.s0 · r-s0)은 더는 생기지 않는다(코드는 남겨 둠 — 이 두 줄만 되돌리면 되살아난다).
                  ⚠바뀌지 않은 곳 : 재고(원장)·월별 출고현황·품목별재고현황·매출내역은 종전대로 «그 날 그 물류센터 정산서가 있으면 정산서». 서버(selectShipoutMst)는 settleYn·settleQty 를 그대로 준다(매출내역이 쓴다).
                  같은 셈이어야 하는 곳 = 진행 현황 「업무 진행 상황」의 납기수량(UserServiceImpl.selectPipelineWorkShip) — 같이 고쳤다. */
             qty:d2ShipQty(o),
             settle:false, dlvDt:_dlv, date:(_sd||f),
             ordQty:d2ShipQty(o),   /* 발주수량 원값 — 정산서 짝이 없어 qty 가 0 인 줄(「정산 0」)을 알아보는 데 쓴다 (2026-11-24) */
             uploadDttm:(''+(o.uploadDttm||'')).trim().slice(0,19),   // 변경일시(현재 배치)
             firstDttm:(''+(o.firstDttm||'')).trim().slice(0,19),     // 최초일시(같은 품목 MIN)
             jobSeq:(+o.jobSeq||0) };   // 배치 버전(1=최초, 2↑=재생성)
  }

  // ── 집계: 출고장별 (사업장+품목) 행 — 출고량 있는 품목만. 사업장 찾기/보기 필터 반영
  function d2Aggregate(rowsIn, fromOv, toOv){
    d2GordLoad();   // 그룹순서 최신값 반영(데시보드1에서 바꾼 것도 즉시 적용)
    var from=(fromOv!=null)?fromOv:((document.getElementById('d2DateFrom')||{}).value||'');
    var to=(toOv!=null)?toOv:((document.getElementById('d2DateTo')||{}).value||'');
    var selEl=document.getElementById('d2BizSel');
    var bizSel=(selEl && selEl.value) ? selEl.value : '__ALL__';
    var findLc=D2_FIND.toLowerCase();
    var ifindTk=D2_IFIND.toLowerCase().split(/\s+/).filter(function(s){ return s; });
    var dcAny=Object.keys(D2_DCSEL).length>0;
    var zones={}, zoneOrder=[], itemSet={}, bizSet={}, bizAll={}, matchAll={}, dcAll={}, zoneAll={}, totQty=0, curDttm='';
    (rowsIn||D2_DATA).forEach(function(r){
      var d=r.date||D2_TODAY;
      if(from && d<from) return;
      if(to && d>to) return;
      if(r.uploadDttm && r.uploadDttm>curDttm) curDttm=r.uploadDttm;   // 현재 배치 업로드(=삭제 발생) 시각
      var dcg=r.dc||r.zone||'미배정';
      dcAll[dcg]=1;                                            // 필터 무관 전체 대표출고장(콤보 목록용)
      /* 개별 출고장도 모은다 — 콤보를 2단(묶음 + 개별)으로 만들기 위해서(2026-08-02 요청).
         ★반드시 '필터 앞'에서 모아야 한다. 걸러진 뒤에 모으면 한 곳을 고른 순간 나머지가 목록에서 사라져 되돌릴 수 없다. */
      if(r.zone){ (zoneAll[dcg]||(zoneAll[dcg]={}))[r.zone]=1; }
      if(r.biz) bizAll[r.biz]=1;                               // 필터 무관 전체 사업장(옵션용)
      /* 매칭명칭도 찾기 후보에 넣는다 — 가로표에 그 이름이 보이는데 자동완성에 없으면 못 찾는다.
         ★사업장 보기 콤보(정확일치)에는 넣지 않는다 — 거기는 원래 사업장 하나를 고르는 자리다. */
      { var _mn=d2MtNm(r); if(_mn && _mn!==r.biz) matchAll[_mn]=1; }
      if(dcAny && !(D2_DCSEL[dcg] || (r.zone && D2_DCSEL[r.zone]))) return;   // 대표출고장/개별 출고장 다중선택(선택 없으면 전체)
      if(bizSel!=='__ALL__' && r.biz!==bizSel) return;         // 사업장 보기(정확일치)
      /* ★찾기는 <매칭명칭으로도> 걸려야 한다 (2026-08-28) —
           가로표 머리줄은 매칭명칭(예: 배고픈덮밥)인데 찾기는 원래 사업장명(파스타입니다…)만 봤다.
           그래서 「화면에 보이는 이름으로 검색하면 안 나오는」 상태였다. 둘 다 훑는다. */
      if(findLc && ((r.biz||'')+' '+d2MtNm(r)).toLowerCase().indexOf(findLc)<0) return;   // 사업장 찾기(부분일치)
      if(ifindTk.length){                                      // 품목 찾기 — 행 전체 LIKE(사업장명+매칭명+품목명+품목코드), 공백 구분 다중 키워드 AND
        var hay=((r.biz||'')+' '+d2MtNm(r)+' '+(r.item||'')+' '+(r.code||'')).toLowerCase();
        for(var ti=0; ti<ifindTk.length; ti++){ if(hay.indexOf(ifindTk[ti])<0) return; }
      }
      var q=+r.qty||0;
      var zn=r.zone||'미배정';
      var z=zones[zn];
      if(!z){ z=zones[zn]={dc:(r.dc||''), dcCd:(r.dcCd||''), inwh:(r.inwh||''), tot:0, dlv:{}, rows:{}, jobSeq:0}; zoneOrder.push(zn); }
      if(!z.dcCd && r.dcCd) z.dcCd=r.dcCd;   // 물류센터코드 — 존 첫 유효값 유지
      if(!z.inwh && r.inwh) z.inwh=r.inwh;   // 입고장 — 출고장(=물류센터+입고장) 매칭용
      if((+r.jobSeq||0)>z.jobSeq) z.jobSeq=(+r.jobSeq||0);   // 배치 버전(최대) — 최초/재생성 판정용
      if(r.dlvDt) z.dlv[r.dlvDt]=1;
      if(q<=0){                            // 출고량 있는 품목만 표시(출고장별 출력과 동일)
        /* ★「정산 0」 기억 (2026-11-24) — 정산서가 온 날(settle)에 발주는 있는데 정산수량이 0 인 줄. 이력 대조에서 «삭제»가 아니라 «정산 0» 으로 보인다.
             (현재 = 정산수량이라, 정산서에 짝이 없는 발주 줄은 q 가 0 이 되어 여기로 온다 — 2026-11-24 원복 뒤 다시 쓰이는 길) */
        if(r.settle && (+r.ordQty||0)>0){ var _ik0=(r.code?r.code:('NM:'+r.item)); var _s0=(z.s0||(z.s0={})); var _k0=(r.biz||'')+'|'+_ik0; _s0[_k0]=(_s0[_k0]||0)+(+r.ordQty||0); }
        return;
      }
      z.tot+=q; totQty+=q;
      bizSet[d2Brand(r)]=1;                // 사업장 = 대표사업장(브랜드) 기준 유니크 (데시보드1 KPI와 동일)
      var ik=(r.code?r.code:('NM:'+r.item));
      itemSet[ik]=1;
      var rk=(r.biz||'')+'|'+ik;
      var row=z.rows[rk];
      /* bizCode 를 남긴다 — 가로표가 <사업장 공통 매칭>을 찾을 때 쓴다(2026-08-28). 다른 보기는 안 쓴다. */
      if(!row) row=z.rows[rk]={biz:(r.biz||''), bizCode:(r.bizCode||''), name:r.item, code:r.code, qty:0, uploadDttm:(r.uploadDttm||''), firstDttm:(r.firstDttm||''), ozones:{}};
      row.qty+=q;
      // 원래 출고장 분포 누적(사업장별 뷰에서 품목명 옆 출고장 콤보용, 2026-07-24). origZone 없으면(=출고장별 뷰) 무시
      if(r.origZone){ if(!row.ozones) row.ozones={}; row.ozones[r.origZone]=(row.ozones[r.origZone]||0)+q; }
      if(r.uploadDttm && r.uploadDttm>(row.uploadDttm||'')) row.uploadDttm=r.uploadDttm;   // 변경일시 최신값
      if(r.firstDttm && (!row.firstDttm || r.firstDttm<row.firstDttm)) row.firstDttm=r.firstDttm;   // 최초일시 최소값
    });

    // ── 이력(신규/삭제) — 직전 배치(D2_PREV)와 (출고장+사업장+품목코드)로 대조
    var histC=document.getElementById('d2HistChk');
    // 이력(신규/삭제) 비교는 단일일자(시작=종료)에서만 의미 있음. 기간/역순(시작>종료) 범위에선 끔
    // — 안 그러면 현재행은 날짜필터로 빠지고 직전배치만 남아 전부 '삭제'로 오표시됨
    var histOn = !!(histC && histC.checked && from && from===to && rowsIn==null);   // 단일일자 전역 렌더에서만(날짜별 블록 제외)
    function _pass(r){   // 현재 필터를 삭제행에도 동일 적용
      var dcg=r.dc||r.zone||'미배정';
      if(dcAny && !(D2_DCSEL[dcg] || (r.zone && D2_DCSEL[r.zone]))) return false;
      if(bizSel!=='__ALL__' && r.biz!==bizSel) return false;
      if(findLc && (r.biz||'').toLowerCase().indexOf(findLc)<0) return false;
      if(ifindTk.length){ var hay=((r.biz||'')+' '+(r.item||'')+' '+(r.code||'')).toLowerCase();
        for(var i=0;i<ifindTk.length;i++) if(hay.indexOf(ifindTk[i])<0) return false; }
      return true;
    }
    if(histOn){
      var prevByZone={};
      D2_PREV.forEach(function(r){
        var q=+r.qty||0; if(q<=0) return;
        var zn=r.zone||'미배정';
        var ik=(r.code?r.code:('NM:'+r.item)); var rk=(r.biz||'')+'|'+ik;
        (prevByZone[zn]=prevByZone[zn]||{})[rk]={biz:(r.biz||''), name:r.item, code:r.code, qty:q, dc:(r.dc||''), zone:zn, uploadDttm:(r.uploadDttm||''), firstDttm:(r.firstDttm||'')};
      });
      // 현재 존재하는 출고장: 신규 표시 + 삭제 항목 수집. (최초 배치는 pv 없음 → 판정 보류, 배치 배지로만 표시)
      Object.keys(zones).forEach(function(zn){
        var pv=prevByZone[zn], z=zones[zn]; z.delRows=z.delRows||[];
        z.hasPrev = !!pv;                     // 직전배치 존재 = 재생성 / 없으면 최초 (신규·삭제 비교와 동일 기준)
        if(!pv) return;                       // 직전배치 없는 출고장(최초 포함) = 품목 판정 보류
        Object.keys(z.rows).forEach(function(rk){
          if(!pv[rk]) z.rows[rk].isNew=true;                 // 직전에 없던 품목 = 신규
          else z.rows[rk].prevQty=pv[rk].qty;               // 기존 품목 = 직전 수량 기록(이력 표시)
        });
        Object.keys(pv).forEach(function(rk){ if(!z.rows[rk]){ var pr=pv[rk];
          if(z.s0 && z.s0[rk]){ pr.settle0=true; pr.ordQty=z.s0[rk]; }   /* 발주는 이번 배치에 그대로 있다 — 정산서 짝만 없음 = 「정산 0」 (2026-11-24) */
          if(_pass(pr)) z.delRows.push(pr); } });   // 이번에 빠진 품목 = 삭제(정산 0 포함 — 그리기에서 갈린다)
      });
      // 완전히 사라진 출고장(직전엔 있고 현재 없음)의 삭제 항목도 표시
      Object.keys(prevByZone).forEach(function(zn){
        if(zones[zn]) return;
        var dels=[]; var pv=prevByZone[zn];
        Object.keys(pv).forEach(function(rk){ if(_pass(pv[rk])) dels.push(pv[rk]); });
        if(dels.length){ zones[zn]={dc:(dels[0].dc||''), dcCd:(dels[0].dcCd||''), inwh:(dels[0].inwh||''), tot:0, dlv:{}, rows:{}, delRows:dels, delOnly:true, hasPrev:true}; zoneOrder.push(zn); }
      });
    }

    return {zones:zones, zoneOrder:zoneOrder, histOn:histOn, itemCnt:Object.keys(itemSet).length,
            bizCnt:Object.keys(bizSet).length, bizAll:Object.keys(bizAll).sort(function(a,b){ return a.localeCompare(b,'ko'); }),
            matchAll:Object.keys(matchAll).sort(function(a,b){ return a.localeCompare(b,'ko'); }),
            dcAll:Object.keys(dcAll).sort(function(a,b){
              var ia=D2_GORD.indexOf(a), ib=D2_GORD.indexOf(b);   // 그룹순서 설정 반영, 미지정은 ㄱㄴㄷ순 뒤에
              if(ia>=0 && ib>=0) return ia-ib;
              if(ia>=0) return -1;
              if(ib>=0) return 1;
              return a.localeCompare(b,'ko');
            }),
            zoneAll:zoneAll,                 // { 묶음: {개별출고장:1} } — 콤보 2단용(2026-08-02)
            totQty:totQty, curDttm:curDttm};
  }

  // ── 보기 모드 전환 (출고장별/사업장별/품목별) — 메뉴 또는 툴바에서 호출
  function d2SetView(v){
    D2_VIEW=(v==='biz'||v==='item'||v==='zoneitem'||v==='matrix')?v:'zone';
    // 상단 보기 콤보박스 선택 동기화 — 메뉴/외부 호출로 바뀔 때도 콤보가 따라오게(2026-07-24)
    var sel=document.getElementById('d2ViewSel'); if(sel && sel.value!==D2_VIEW) sel.value=D2_VIEW;
    /* 콤보는 출고세부조회에서만 보인다 — 대시보드(zone)는 좌측 메뉴가 보기를 정해줘 필요 없다(2026-07-25 요청) */
    /* ★가로표도 숨긴다 — 탭이 그 역할을 하고, 콤보 글자가 길어 제목줄이 접히면서
       「발주현황표 엑셀 보기/출력」 단추들이 아랫줄로 내려가 버린다(2026-08-28 지적). */
    var box=document.getElementById('d2ViewSelBox'); if(box) box.style.display=(D2_VIEW==='zone'||D2_VIEW==='matrix')?'none':'inline-flex';
    /* 보기 탭 선택표시 — 목록/가로표 둘 중 어디에 있는지 늘 보이게 (2026-08-28) */
    var _vl=document.getElementById('d2VtList'), _vm=document.getElementById('d2VtMx');
    if(_vl) _vl.className='vt'+((D2_VIEW==='matrix')?'':' on');
    if(_vm) _vm.className='vt'+((D2_VIEW==='matrix')?' on':'');
    var t=document.getElementById('d2ViewTag'); if(t) t.textContent=(D2_VIEW==='matrix'?'가로표 보기':(D2_VIEW==='biz'?'사업장별 보기':(D2_VIEW==='item'?'품목별 보기':(D2_VIEW==='zoneitem'?'출고장별 품목보기':'출고장별 보기'))));
    /* 출력 형식 콤보는 <값을> 건드리지 않는다 (2026-09-03) — 기본 <가로표>를 그대로 두고 사용자가 정한다.
       ★탭을 옮길 때 형식을 따라 바꾸면, 목록을 보다가 가로표로 뽑으려 할 때마다 다시 골라야 한다.
       (아래에서 보이기/숨기기만 한다 — 그래서 pf 는 여기서 잡아 둔다) */
    var pf=document.getElementById('d2PrintFmt');
    /* ★보기 콤보가 떠 있는 화면(출고세부조회)에서는 출력형식 콤보를 숨긴다 (2026-08-28 머리줄 두 줄 지적) —
       바로 위에서 현재 보기로 동기화되므로 두 콤보가 같은 값으로 나란히 떠 자리만 먹었다.
       출력은 지금 보는 형식 그대로 나간다. 대시보드(zone·matrix)는 보기 콤보가 없어 종전대로 보인다.
       ⚠요소를 지우지 않는다 — d2Download 가 pf.value 를 읽는다(숨겨도 값은 산다). */
    if(pf) pf.style.display=(D2_VIEW==='zone'||D2_VIEW==='matrix')?'':'none';
    d2Render();
  }
  // 부모(사이드바 메뉴)에서 보기 전환 요청 수신
  window.addEventListener('message', function(e){ var d=e.data; if(d && d.type==='d2view'){ d2SetView(d.view); } });
  /* 다시 보일 때 기준자료 다시 읽기 (2026-09-17 「데이터 수정 후 연관 조회 바로 안 됨」) — 셸 iframe 은 로그아웃 전까지 그대로라 다른 화면에서 고친 것을 몰랐다. 3초 안 중복 호출은 한 번만. 여기서는 사업장 이름·매칭 맵(d2LoadBizi)만 다시 읽고 다시 그린다 — 출고 자료는 [조회] 때. */
  var _d2ShownAt=0;
  window.konetShown=function(){
    if(Date.now()-_d2ShownAt<3000) return; _d2ShownAt=Date.now();
    try{ d2LoadBizi(function(){ try{ d2Render(); }catch(e){} }); }catch(e){}
  };

  // ag → 품목별 합산 목록 [{code,name,qty,zones:{출고장:수량},bizs:{사업장:수량}}]
  //   zones/bizs = 이 품목이 어느 출고장·사업장에 얼마나 나갔는지(연계자료, 2026-07-24). 순수 화면단 집계.
  function d2ItemsFromAg(ag){
    var items={};
    ag.zoneOrder.forEach(function(zn){ var z=ag.zones[zn]; Object.keys(z.rows).forEach(function(rk){
      var r=z.rows[rk]; if(!((+r.qty||0)>0)) return; var k=r.code?('C:'+r.code):('N:'+r.name);
      if(!items[k]) items[k]={code:r.code||'',name:r.name||'',qty:0,zones:{},bizs:{}};
      var q=(+r.qty||0); items[k].qty+=q;
      if(zn) items[k].zones[zn]=(items[k].zones[zn]||0)+q;
      var b=r.biz||'(사업장 미지정)'; items[k].bizs[b]=(items[k].bizs[b]||0)+q;
    }); });
    return Object.keys(items).map(function(k){ return items[k]; }).sort(function(a,b){ return a.name.localeCompare(b.name,'ko')||a.code.localeCompare(b.code,'ko'); });
  }
  // ag → 사업장별 { 사업장:{items,tot} }
  function d2BizFromAg(ag){
    var bm={};
    ag.zoneOrder.forEach(function(zn){ var z=ag.zones[zn]; Object.keys(z.rows).forEach(function(rk){
      var r=z.rows[rk]; if(!((+r.qty||0)>0)) return; var b=r.biz||'(사업장 미지정)';
      var g=bm[b]||(bm[b]={items:{},tot:0}); var k=r.code?('C:'+r.code):('N:'+r.name);
      if(!g.items[k]) g.items[k]={code:r.code||'',name:r.name||'',qty:0}; g.items[k].qty+=(+r.qty||0); g.tot+=(+r.qty||0);
    }); });
    return bm;
  }
  // ag → 출고장별 [{zone,dcCd,items:[{code,name,qty}],tot}] — 출고장 안에서 같은 품목코드는 합산
  function d2ZoneItemsFromAg(ag){
    var out=[];
    d2ZonesSorted(ag).forEach(function(zn){
      var z=ag.zones[zn]; if(!z) return;
      var items={};
      Object.keys(z.rows).forEach(function(rk){
        var r=z.rows[rk]; if(!((+r.qty||0)>0)) return;
        var k=r.code?('C:'+r.code):('N:'+r.name);
        if(!items[k]) items[k]={code:r.code||'',name:r.name||'',qty:0,bizs:{}};
        var q=(+r.qty||0); items[k].qty+=q;
        // 이 품목이 이 출고장에서 어느 사업장으로 나갔나(품목명 옆 사업장 콤보용, 2026-07-24)
        var b=r.biz||'(사업장 미지정)'; items[k].bizs[b]=(items[k].bizs[b]||0)+q;
      });
      var list=Object.keys(items).map(function(k){ return items[k]; })
        .sort(function(a,b){ return a.name.localeCompare(b.name,'ko')||a.code.localeCompare(b.code,'ko'); });
      var tot=0; list.forEach(function(r){ tot+=r.qty; });
      if(tot>0) out.push({ zone:zn, dc:(z.dc||zn), dcCd:(z.dcCd||''), items:list, tot:tot });
    });
    return out;
  }
  // 출고장 배열 → 대표그룹(오산센터 등)으로 묶기 — 대시보드와 동일한 그룹 순서
  function d2GroupZones(zones){
    var groups={}, gOrder=[];
    zones.forEach(function(z){ var g=z.dc||z.zone; if(!groups[g]){ groups[g]=[]; gOrder.push(g); } groups[g].push(z); });
    gOrder.sort(function(a,b){
      var ia=D2_GORD.indexOf(a), ib=D2_GORD.indexOf(b);
      if(ia>=0 && ib>=0) return ia-ib;
      if(ia>=0) return -1;
      if(ib>=0) return 1;
      return a.localeCompare(b,'ko');
    });
    return { groups:groups, order:gOrder };
  }
  // 출고장별 품목 한 집계(ag) → 표 HTML (출고장 그룹 + 품목코드 합산 목록)
  function d2ZoneItemsTableHtml(ag){
    // 출고장별 품목 — 품목명 옆에 사업장 분포 열 추가(2026-07-24). 이 출고장에서 이 품목이 어느 사업장으로 나갔나. 대표 1곳 + 2곳↑이면 콤보
    var COLG='<colgroup><col style="width:6%"><col style="width:15%"><col style="width:38%"><col style="width:28%"><col style="width:13%"></colgroup>';
    var THEAD='<thead><tr><th>No</th><th>품목코드</th><th>품목명</th><th>사업장</th><th>출고수량</th></tr></thead>';
    var zones=d2ZoneItemsFromAg(ag), grand=0; zones.forEach(function(z){ grand+=z.tot; });
    var gp=d2GroupZones(zones);
    var html='<table class="d2-tb d2-tb-blk">'+COLG+THEAD+'<tbody>';
    html+='<tr class="tot"><td class="txt-l" colspan="4">전체 합계 (출고장 '+zones.length+'곳)</td><td class="num">'+d2Num(grand)+'</td></tr>';
    if(!zones.length) html+='<tr class="item"><td class="txt-l" colspan="5"><div class="d2-empty">표시할 출고장이 없습니다.</div></td></tr>';
    gp.order.forEach(function(g){
      var zs=gp.groups[g], gtot=0; zs.forEach(function(z){ gtot+=z.tot; });
      // 대표그룹(오산센터 등) 헤더
      html+='<tr class="grp"><td class="txt-l" colspan="4">🏬 '+d2Esc(g)+' <span style="font-weight:600">('+zs.length+'개 출고장)</span></td><td class="num">'+d2Num(gtot)+'</td></tr>';
      zs.forEach(function(z){
        // 출고장 소계 + 품목(코드 합산)
        html+='<tr class="sub"><td class="txt-l" colspan="4" style="padding-left:20px">↳ '+d2Esc(z.zone)+(z.dcCd?' <span style="font-weight:600">('+d2Esc(z.dcCd)+')</span>':'')+' <span style="color:#9aa7b3">(품목 '+z.items.length+'종)</span></td><td class="num">'+d2Num(z.tot)+'</td></tr>';
        z.items.forEach(function(r,ix){ html+='<tr class="item"><td>'+(ix+1)+'</td><td>'+d2Esc(r.code)+'</td><td class="txt-l">'+d2Esc(r.name)+'</td><td class="txt-l">'+d2DistCell(r.bizs,'사업장')+'</td><td class="num">'+d2Num0(r.qty)+'</td></tr>'; });
      });
    });
    return html+'</tbody></table>';
  }
  // 품목별 분포 셀(출고장/사업장): 대표(최다) 1곳만 보이고, 2곳↑이면 화살표 콤보박스로 전체 열람 (2026-07-24)
  //   dist = {이름:수량}. 수량 내림차순 정렬 → 첫 곳(대표)이 기본 선택. 화살표 클릭 시 전체 목록이 펼쳐진다.
  function d2DistCell(dist, unit){
    var keys=Object.keys(dist||{});
    if(!keys.length) return '<span style="color:#c0392b">-</span>';
    keys.sort(function(a,b){ return (dist[b]||0)-(dist[a]||0)||a.localeCompare(b,'ko'); });
    // 1곳뿐이면 콤보 불필요 — 이름만 표기(수량 생략, 2026-07-24)
    if(keys.length<2) return '<span>'+d2Esc(keys[0])+'</span>';
    var opts=keys.map(function(k){ return '<option>'+d2Esc(k)+'  ('+d2Num0(dist[k])+')</option>'; }).join('');
    var arrow="url(&quot;data:image/svg+xml;utf8,&lt;svg xmlns='http://www.w3.org/2000/svg' width='11' height='11' viewBox='0 0 24 24' fill='none' stroke='%23137a6c' stroke-width='3'&gt;&lt;path d='M6 9l6 6 6-6'/&gt;&lt;/svg&gt;&quot;)";
    return '<select title="'+d2Esc(unit)+' '+keys.length+'곳 전체 보기" onclick="event.stopPropagation()"'
         +' style="max-width:100%;height:28px;border:1px solid var(--bd);border-radius:6px;padding:0 26px 0 9px;font-size:12.5px;font-weight:700;cursor:pointer;color:#137a6c;'
         +'background:#fff '+arrow+' no-repeat right 8px center;-webkit-appearance:none;-moz-appearance:none;appearance:none">'
         +opts+'</select>'
         +' <span style="color:#9aa7b3;font-size:11.5px">'+keys.length+'곳</span>';
  }
  // 사업장별/품목별 한 집계(ag) → 표 HTML 한 개
  function d2GroupTableHtml(ag, mode){
    var html;
    if(mode==='item'){
      // 품목별 — 품목명 뒤에 연계자료(출고장 분포·사업장 분포) 열 추가(2026-07-24). 각 셀은 대표 1곳 + [＋N] 펼침
      var COLG='<colgroup><col style="width:5%"><col style="width:13%"><col style="width:26%"><col style="width:26%"><col style="width:20%"><col style="width:10%"></colgroup>';
      var THEAD='<thead><tr><th>No</th><th>품목코드</th><th>품목명</th><th>출고장 분포</th><th>사업장</th><th>출고수량</th></tr></thead>';
      html='<table class="d2-tb d2-tb-blk">'+COLG+THEAD+'<tbody>';
      var items=d2ItemsFromAg(ag), grand=0; items.forEach(function(r){ grand+=r.qty; });
      html+='<tr class="tot"><td class="txt-l" colspan="5">품목 합계 ('+items.length+'종)</td><td class="num">'+d2Num(grand)+'</td></tr>';
      if(!items.length) html+='<tr class="item"><td class="txt-l" colspan="6"><div class="d2-empty">표시할 품목이 없습니다.</div></td></tr>';
      items.forEach(function(r,ix){
        html+='<tr class="item"><td>'+(ix+1)+'</td><td>'+d2Esc(r.code)+'</td><td class="txt-l">'+d2Esc(r.name)+'</td>'
            +'<td class="txt-l">'+d2DistCell(r.zones,'출고장')+'</td>'
            +'<td class="txt-l">'+d2DistCell(r.bizs,'사업장')+'</td>'
            +'<td class="num">'+d2Num0(r.qty)+'</td></tr>';
      });
    } else {
      var COLG='<colgroup><col style="width:7%"><col style="width:17%"><col style="width:56%"><col style="width:20%"></colgroup>';
      var THEAD='<thead><tr><th>No</th><th>품목코드</th><th>품목명</th><th>출고수량</th></tr></thead>';
      html='<table class="d2-tb d2-tb-blk">'+COLG+THEAD+'<tbody>';
      var bm=d2BizFromAg(ag), names=Object.keys(bm).sort(function(a,b){ return a.localeCompare(b,'ko'); }), gtot=0;
      names.forEach(function(b){ gtot+=bm[b].tot; });
      html+='<tr class="tot"><td class="txt-l" colspan="3">사업장 합계 ('+names.length+' 사업장)</td><td class="num">'+d2Num(gtot)+'</td></tr>';
      if(!names.length) html+='<tr class="item"><td class="txt-l" colspan="4"><div class="d2-empty">표시할 사업장이 없습니다.</div></td></tr>';
      names.forEach(function(b){
        var g=bm[b];
        var list=Object.keys(g.items).map(function(k){ return g.items[k]; }).sort(function(x,y){ return x.name.localeCompare(y.name,'ko')||x.code.localeCompare(y.code,'ko'); });
        html+='<tr class="grp"><td class="txt-l" colspan="3">🏢 '+d2Esc(b)+' <span style="font-weight:600">(품목 '+list.length+'종)</span></td><td class="num">'+d2Num(g.tot)+'</td></tr>';
        list.forEach(function(r,ix){ html+='<tr class="item"><td>'+(ix+1)+'</td><td>'+d2Esc(r.code)+'</td><td class="txt-l">'+d2Esc(r.name)+'</td><td class="num">'+d2Num0(r.qty)+'</td></tr>'; });
      });
    }
    return html+'</tbody></table>';
  }
  // 사업장별/품목별 렌더 — 단일일자=1개 / 기간=출고일자별 섹션
  //  · 사업장별(biz): 사업장을 '출고장'처럼 취급해 기존 출고장별 렌더(현재/직전·소계) 재사용
  //  · 품목별(item): 플랫 목록
  /* ══ 화면 가로표 보기 (2026-08-28 요청 「기존 조회 화면 말고 엑셀 내용을 여기에」) ═══════
       엑셀 [출고장 × 품목 (가로표)] 과 <같은 내용·같은 규칙>을 화면에 그대로 그린다.
         · 행 = 출고장(물류센터 묶음 아래), 열 = 품목(사업장별 병합 머리줄)
         · 아무 데도 안 나가는 품목 열 · 아무것도 안 나가는 출고장 행은 뺀다(가로 줄이기)
         · 값 없는 칸은 회색, 오른쪽 합계·품목수 / 아래 합계·출고장수·현재고
       ★엑셀과 계산을 <한 곳에서> 하지 않는다 — 둘 다 d2Aggregate 결과만 쓰므로 값이 어긋날 일은 없다.
         모양을 고칠 때는 엑셀(d2DownloadByMatrix)도 같이 볼 것. */
  /* 사업장 접기 상태 — 사업장명 → 1(접힘). D2_MXBIZALL 은 이번에 그린 전체 사업장.
     ★[2026-08-28 요청 「엑셀처럼 헤더 축소/확대」] 머리칸을 누르면 그 사업장이 <합계 한 칸>으로
       줄어들고(▸), 다시 누르면 품목 칸들로 펼쳐진다(▾) — 엑셀의 열 그룹 접기와 같다.
       값은 전부 그대로 더해지므로 합계·품목수가 화면과 어긋나지 않는다.
     [이력] 종전에는 누르면 사업장이 통째로 <숨어> 합계에서도 빠졌고(그래서 d2-mxhide 안내줄이
       필요했다) — 이 판에서 숨김·안내줄을 접기(축소)로 대체했다. 되살리려면 이 이력부터 확인. */
  var D2_MXFOLD = {}, D2_MXBIZALL = [];
  function d2MxFold(b){ if(!b) return; if(D2_MXFOLD[b]) delete D2_MXFOLD[b]; else D2_MXFOLD[b]=1; d2Render(); }
  function d2MxFoldAll(){
    /* 하나라도 보이면 전부 숨기고, 다 숨겨져 있으면 전부 편다 */
    var any=false, i;
    for(i=0;i<D2_MXBIZALL.length;i++){ if(!D2_MXFOLD[D2_MXBIZALL[i]]){ any=true; break; } }
    for(i=0;i<D2_MXBIZALL.length;i++){ var b=D2_MXBIZALL[i]; if(any) D2_MXFOLD[b]=1; else delete D2_MXFOLD[b]; }
    d2Render();
  }
  function d2MxShowAll(){ D2_MXFOLD={}; d2Render(); }
  /* ★출고장 줄 클릭 = 그 출고장의 품목 칸만 표시 (2026-08-30 「출고장/품목 누르면 우측 해당 품목만」).
     ★다중선택 지원(사용자 확인) — 누를 때마다 켜고 끄고, 여러 개면 <합집합> 품목이 보인다.
     행은 다 남긴다(다른 출고장과 비교용) — 칸만 걸러지므로 합계·품목수도 보이는 칸 기준으로
     다시 계산된다(사업장 접기와 같은 원리). 해제 = 같은 줄 다시 클릭 or 안내줄 [전체 품목 보기]. */
  var D2_MXZSEL={};
  /* ★무조건 필터는 헷갈린다(2026-08-30 사용자) → 머리칸 ☑「선택 출고장 품목만」이 켜져 있을 때만
     출고장 클릭이 필터로 동작한다. 끄면 선택도 비운다. localStorage 로 기억. */
  /* ★기본 = 꺼짐(출고장 선택 모드 아님) — 진입할 때마다 항상 전체 보기로 시작한다(2026-08-30 확정).
     localStorage 기억을 뒀다가 뺐다 — 지난번 켜 둔 것이 남아 있으면 「기본이 선택 모드」가 되어 버린다. */
  var D2_MXZONLY=false;
  function d2MxZoneChk(v){ D2_MXZONLY=!!v; if(!D2_MXZONLY) D2_MXZSEL={}; d2Render(); }
  /* ★단일선택 (2026-08-30 확정 — 「선택은 하나만, 이전 것은 없어져야」): 새 출고장을 누르면
     이전 선택이 지워지고 그것만 남는다. 같은 줄을 다시 누르면 해제. 다중선택은 폐기 —
     되살리자는 얘기가 나오면 이 이력부터 확인(합집합 표시가 헷갈린다는 피드백이 발단). */
  function d2MxZoneSel(zn){ if(!zn || !D2_MXZONLY) return; var on=!!D2_MXZSEL[zn]; D2_MXZSEL={}; if(!on) D2_MXZSEL[zn]=1; d2Render(); }
  function d2MxZoneClear(){ D2_MXZSEL={}; d2Render(); }
  function d2RenderMatrixView(ag, from, to){
    var sc=document.querySelector('.d2-scroll'); if(!sc) return;
    sc.style.overflowX='auto';                    // 가로표는 옆으로 밀어 본다(기본 보기는 hidden)
    var zones=d2ZonesSorted(ag).filter(function(zn){
      var rs=ag.zones[zn].rows;
      return Object.keys(rs).some(function(k){ return (+rs[k].qty||0)>0; });
    });
    if(!zones.length){ sc.innerHTML='<div style="padding:26px;text-align:center;color:#9aa7b3">출고량이 있는 자료가 없습니다.</div>'; return; }
    /* 열 = <매칭명칭 × 품목>. 매칭이 없는 사업장은 <원래 사업장 이름>이 그대로 한 덩어리다(2026-08-28).
       ★같은 매칭·같은 품목이면 여러 사업장의 수량을 <한 칸으로 더한다> — 그게 묶는 목적이다.
         그래서 칸마다 「합칠 원본 행키(keys)」를 들고 다닌다. */
    var colMap={}, allCols=[];
    zones.forEach(function(zn){
      var rs=ag.zones[zn].rows;
      Object.keys(rs).forEach(function(rk){
        var r=rs[rk]; if((+r.qty||0)<=0) return;
        var ik=(r.code ? r.code : ('NM:'+(r.name||'')));
        var ck=d2MtNm(r)+'\u0001'+ik;
        var c=colMap[ck];
        if(!c){ c=colMap[ck]={ ck:ck, biz:d2MtNm(r), code:(r.code||''), name:(r.name||''), keys:[], kset:{} }; allCols.push(c); }
        if(!c.kset[rk]){ c.kset[rk]=1; c.keys.push(rk); }
      });
    });
    d2MxColSort(allCols, ag, zones);
    function colQty(rs, c){ var t=0; for(var i=0;i<c.keys.length;i++){ var x=rs[c.keys[i]]; if(x) t+=(+x.qty||0); } return t; }
    /* 출고장 선택 필터 — ☑가 켜져 있을 때만. 재조회로 사라진 출고장은 선택에서 뺀다 */
    Object.keys(D2_MXZSEL).forEach(function(zn){ if(!ag.zones[zn]) delete D2_MXZSEL[zn]; });
    var _selZs=D2_MXZONLY?Object.keys(D2_MXZSEL):[];
    var allColsFull=allCols.slice();   // 필터 전 전체 칸 — 병기(전체값)·직송 나눔은 이걸로 센다
    var MXF=_selZs.length>0;           // 필터 가동 중
    /* ★거르고 나면 남는 칸이 달라지니 차례를 다시 잡는다.
       ⚠세는 출고장은 <고른 출고장>이 아니라 <전부(zones)>다 — 이 필터는 <열(품목)만> 걸러내고
         칸 값은 여전히 전 출고장 합계로 보여 주기 때문이다. 고른 출고장 수량으로 세면
         화면에 30·32 로 찍힌 사업장이 5·4 기준으로 줄서서 <숫자와 차례가 어긋난다>(2026-09-01 실측). */
    if(MXF){ allCols=d2MxColSort(allCols.filter(function(c){ return _selZs.some(function(zn){ return colQty(ag.zones[zn].rows,c)>0; }); }), ag, zones); }
    /* 전체 기준 값 — 합계=ag.zones tot 합 / 품목수=allColsFull 중 수량 있는 칸 수 */
    function fullTot(zList){ var t=0; zList.forEach(function(zn){ t+=(ag.zones[zn]&&ag.zones[zn].tot||0); }); return t; }
    function fullCnt(zList){ var n=0; allColsFull.forEach(function(c){ for(var i=0;i<zList.length;i++){ if(colQty(ag.zones[zList[i]].rows,c)>0){ n++; return; } } }); return n; }
    /* 병기 — 필터 중에만 「보이는값 (전체값)」, 같으면 그냥 값 (2026-08-30 ②번 확정) */
    function bng(vis, full){ vis=+vis||0; full=+full||0; if(!MXF || vis===full) return (vis>0?d2Num(vis):(MXF&&full>0?'0':'')); return d2Num(vis)+' <span class="mxfull">('+d2Num(full)+')</span>'; }

    /* 사업장 묶음 → ★접힌 사업장은 <합계 한 칸>으로 줄인다 (엑셀 열 그룹 접기와 같다).
       cols = 실제로 그릴 칸 목록. 접힌 묶음은 그 사업장 품목 전부를 더하는 가상 칸 하나(fold:true)로
       들어가므로, 아래 집계·본문 코드는 <칸 하나>만 보고 그리면 되어 손댈 곳이 없다. */
    var bgsAll=[], bgs=[], cols=[], nFold=0;
    allCols.forEach(function(c){
      var g=bgsAll[bgsAll.length-1];
      if(!g || g.biz!==c.biz){ g={ biz:c.biz, cols:[] }; bgsAll.push(g); }
      g.cols.push(c);
    });
    D2_MXBIZALL = bgsAll.map(function(g){ return g.biz; });
    bgsAll.forEach(function(g){
      if(D2_MXFOLD[g.biz]){
        nFold++;
        var keys=[], kset={};
        g.cols.forEach(function(c){ c.keys.forEach(function(k){ if(!kset[k]){ kset[k]=1; keys.push(k); } }); });
        var fc={ ck:'FOLD'+g.biz, biz:g.biz, code:'', name:'합계 (품목 '+g.cols.length+'종)',
                 keys:keys, kset:kset, fold:true, nItem:g.cols.length, subs:g.cols };
        g.view=[fc]; cols.push(fc);   /* subs = 접기 전 원본 칸들 — 품목수를 <원래 품목 수>로 세는 데 쓴다 */
      } else { g.view=g.cols; g.cols.forEach(function(c){ cols.push(c); }); }
      bgs.push(g);
    });
    var FCLK=' onclick="d2MxFold(this.getAttribute(\'data-b\'))"';
    var GCLK=' onclick="d2ToggleGroup(this.getAttribute(\'data-g\'))"';   // 좌측 물류센터 묶음 접기(목록 보기와 공유)
    var bar='';   /* (숨김 안내줄은 접기 방식으로 바뀌며 없어졌다 — 위 D2_MXFOLD 주석의 [이력]) */
    if(_selZs.length){
      bar='<div class="d2-mxhide">📌 <b>'+_selZs.map(d2Esc).join(' · ')+'</b> 품목만 보는 중 ('+allCols.length+'칸 · 줄을 다시 누르면 해제 · <span class="mxfull" style="font-size:12px">괄호 = 전체 기준 값</span>) '
         +'<a style="margin-left:8px;color:#137a6c;font-weight:700;cursor:pointer;text-decoration:underline" onclick="d2MxZoneClear()">✕ 전체 품목 보기</a></div>';
    }

    /* ① 사업장 병합 머리줄 — 누르면 그 사업장이 숨는다 */
    /* ★GSIX = 각 사업장의 <첫 품목 칸> 열번호 (첫 사업장 제외 — 왼쪽은 고정칸 경계라 필요 없다).
         머리줄·품목줄·본문·합계·현재고 줄이 전부 이 표로 .gs 를 붙여 경계선이 세로로 이어진다(2026-08-28). */
    var GSIX={}; (function(){ var ix=0; bgs.forEach(function(g,bi){ if(bi>0) GSIX[ix]=1; ix+=g.view.length; }); })();
    var GC=function(ix,extra){ var cls=((GSIX[ix]?'gs ':'')+(extra||'')).trim(); return cls?' class="'+cls+'"':''; };
    var h='<table class="d2-mx"><thead><tr><th class="cn" rowspan="2">출고장 / 품목'
        + '<label class="mxzchk" title="켜면 출고장 줄을 눌러 그 출고장의 품목만 남길 수 있습니다(하나만 선택 · 다시 누르면 해제)"><input type="checkbox" onchange="d2MxZoneChk(this.checked)"'+(D2_MXZONLY?' checked':'')+'> 선택 출고장 품목만</label>'
        + '<span class="mx-rz" title="끌어서 출고장 칸 너비를 조절합니다 (두 번 누르면 기본값)" onmousedown="d2MxCnDrag(event)" ondblclick="d2MxCnSet(330)"></span></th>'
        + '<th class="rtot" rowspan="2">합계</th><th class="rcnt" rowspan="2">품목수</th>';
    bgs.forEach(function(g,bi){
      var fold=!!D2_MXFOLD[g.biz];
      h += '<th class="bz'+(bi>0?' gs':'')+(fold?' fd':'')+'" colspan="'+g.view.length+'" data-b="'+d2Esc(g.biz)+'"'+FCLK
         + ' title="'+d2Esc(g.biz)+' — 누르면 '+(fold?('품목 '+g.cols.length+'칸으로 펼칩니다'):'합계 한 칸으로 접습니다')+'">'
         + (fold?'▸ ':'▾ ')+d2Esc(g.biz)+(fold?(' <span class="fn">('+g.cols.length+')</span>'):'')+'</th>';
    });
    h+='</tr><tr>';
    cols.forEach(function(c,ix){
      /* 접힌 사업장의 칸 — 품목코드 대신 '합계' 라고 적고, 눌러서 펼칠 수 있게 같은 클릭을 건다 */
      if(c.fold){
        h+='<th class="it fd'+(GSIX[ix]?' gs':'')+'" data-b="'+d2Esc(c.biz)+'"'+FCLK
          +' title="'+d2Esc(c.biz)+' — 품목 '+c.nItem+'종 합계. 누르면 펼칩니다">Σ 합계<br><span class="nm">품목 '+c.nItem+'종</span></th>';
        return;
      }
      var lab=c.code ? (c.code+'<br><span class="nm">'+d2Esc(c.name)+'</span>') : d2Esc(c.name);
      h+='<th class="it'+(GSIX[ix]?' gs':'')+'" title="'+d2Esc((c.code?c.code+' ':'')+c.name)+'">'+lab+'</th>';
    });
    h+='</tr></thead><tbody>';

    /* ② 물류센터 묶음 → 출고장 행 */
    var sums=cols.map(function(){ return 0; }), zcnt=cols.map(function(){ return 0; });
    /* ★배송·직송 열별 누계(2026-09-10) — 합계 줄 위에 두 줄로. 나눔 = 출고장 이름 「… 직송」 여부(합계 줄 글표시와 같은 기준) */
    var dSums=cols.map(function(){ return 0; }), jSums=cols.map(function(){ return 0; }), dTot=0, jTot=0, dItems={}, jItems={}, dZl=[], jZl=[];
    var grand=0, itemAll={}, zoneVis=0;   // zoneVis = 보이는 사업장 물량이 <실제로 있는> 출고장 수
    var groups={}, gOrder=[];
    zones.forEach(function(zn){ var g=(ag.zones[zn].dc||zn); if(!groups[g]){ groups[g]=[]; gOrder.push(g); } groups[g].push(zn); });
    gOrder.sort(function(a,b){
      var ia=D2_GORD.indexOf(a), ib=D2_GORD.indexOf(b);
      if(ia>=0&&ib>=0) return ia-ib;
      if(ia>=0) return -1; if(ib>=0) return 1;
      return a.localeCompare(b,'ko');
    });
    gOrder.forEach(function(g){
      /* ★센터명으로 먼저 묶고 → 그 안에서 직송을 맨 아래로. 직송 플래그를 먼저 비교하면
           직송 줄들이 그룹 끝에 모여 센터 소계가 두 번씩 생긴다(2026-08-30 실화면으로 확인된 버그). */
      var gz=groups[g].slice().sort(function(a,b){
        var c=d2CenterNm(a).localeCompare(d2CenterNm(b),'ko'); if(c!==0) return c;
        var na=d2InwhNo(a), nb=d2InwhNo(b); if(na!==nb) return na-nb;   // ★입고장 번호 먼저(2026-09-01)
        var ja=/\s직송$/.test(a)?1:0, jb=/\s직송$/.test(b)?1:0; if(ja!==jb) return ja-jb;
        return a.localeCompare(b,'ko');
      });
      var gs=cols.map(function(){ return 0; }), gItems={}, lines='';
      /* ★센터 소계(csub) — 「오산물류센터도 평택처럼 SUM」(2026-08-30). 목록 보기와 같은 규칙:
           묶음 안 센터가 여럿이고 그 센터가 2줄 이상일 때만. 묶음=센터 하나면 grp 줄이 이미 그 센터 합계. */
      var _cCnt={}; gz.forEach(function(zn){ var c=d2CenterNm(zn); _cCnt[c]=(_cCnt[c]||0)+1; });
      var _cMulti=Object.keys(_cCnt).length>1;
      var _cCur=null, _cs=cols.map(function(){ return 0; }), _cItems={}, _cTot=0, _cZl=[], _cMarkM=0;
      /* 센터 합계 줄 = 블록 맨 앞 (2026-09-02 「가로표 마찬가지로」) — 목록 _cFlush 와 같은 요령(시작 위치 기억 → flush 때 끼움) */
      function _cFlushM(){
        if(_cCur!==null && _cMulti && _cCnt[_cCur]>1){
          /* ★배송/직송 나눔은 <전체 기준> — 필터 중 화면 누계로 세면 직송 표시가 사라진다(2026-08-30 재지적) */
          var _fj=0; _cZl.forEach(function(zn){ if(/\s직송$/.test(zn)) _fj+=(ag.zones[zn].tot||0); });
          var _ft=fullTot(_cZl);
          var _row = '<tr class="csub"><td class="cn">'+d2Esc(_cCur)+' 합계'+d2BdxLabel(_ft-_fj,_fj)+'</td>'
                 + '<td class="rtot">'+bng(_cTot,_ft)+'</td><td class="rcnt">'+bng(Object.keys(_cItems).length, MXF?fullCnt(_cZl):Object.keys(_cItems).length)+'</td>'
                 + _cs.map(function(v,ix){ return v>0?('<td'+GC(ix)+'>'+d2Num(v)+'</td>'):'<td'+GC(ix,'none')+'></td>'; }).join('')
                 + '</tr>';
          lines=lines.slice(0,_cMarkM)+_row+lines.slice(_cMarkM);
        }
        _cs=cols.map(function(){ return 0; }); _cItems={}; _cTot=0; _cZl=[];
      }
      /* 입고장 소계(isub) — 목록과 같은 규칙·같은 자리(2026-09-02 「오산 5 (배송 7 · 직송 1)」). 줄이 하나뿐인 입고장은 안 만든다. */
      /* ★센터 안에 입고장이 2가지 이상일 때만 (2026-09-02 「하나만 있을 시 하나는 제외」 — 목록과 같은 규칙) */
      var _iCnt={}, _cIG={};
      gz.forEach(function(zn){ var k=d2InwhKey(zn); if(_iCnt[k]==null){ _iCnt[k]=0; var _c0=d2CenterNm(zn); _cIG[_c0]=(_cIG[_c0]||0)+1; } _iCnt[k]++; });
      var _iCur=null, _is=cols.map(function(){ return 0; }), _iItems={}, _iTot=0, _iZl=[], _iMarkM=0;
      function _iFlushM(){
        if(_iCur!==null && _iCnt[_iCur]>1 && _cIG[d2CenterNm(_iZl[0])]>1){
          var _fj=0; _iZl.forEach(function(zn){ if(/\s직송$/.test(zn)) _fj+=(ag.zones[zn].tot||0); });
          var _ft=fullTot(_iZl);
          var _row = '<tr class="isub"><td class="cn">'+d2Esc(d2ZoneBase(_iZl[0]))+d2BdxLabel(_ft-_fj,_fj)+'</td>'
                 + '<td class="rtot">'+bng(_iTot,_ft)+'</td><td class="rcnt">'+bng(Object.keys(_iItems).length, MXF?fullCnt(_iZl):Object.keys(_iItems).length)+'</td>'
                 + _is.map(function(v,ix){ return v>0?('<td'+GC(ix)+'>'+d2Num(v)+'</td>'):'<td'+GC(ix,'none')+'></td>'; }).join('')
                 + '</tr>';
          lines=lines.slice(0,_iMarkM)+_row+lines.slice(_iMarkM);
        }
        _is=cols.map(function(){ return 0; }); _iItems={}; _iTot=0; _iZl=[];
      }
      gz.forEach(function(zn){
        var _zc=d2CenterNm(zn), _zi=d2InwhKey(zn);
        if(_iCur!==null && _zi!==_iCur) _iFlushM();          // ★센터보다 먼저
        if(_cCur!==null && _zc!==_cCur) _cFlushM();
        if(!_cZl.length) _cMarkM=lines.length;
        if(!_iZl.length) _iMarkM=lines.length;
        _cCur=_zc; _cZl.push(zn); _iCur=_zi; _iZl.push(zn);
        var rs=ag.zones[zn].rows, rt=0, rc=0, tds='';
        var _jk=/\s직송$/.test(zn), _sS=_jk?jSums:dSums, _sI=_jk?jItems:dItems; (_jk?jZl:dZl).push(zn);   // 배송·직송 나눔(2026-09-10)
        cols.forEach(function(c,ix){
          var q=colQty(rs,c);
          if(q>0){
            sums[ix]+=q; zcnt[ix]++; gs[ix]+=q; _cs[ix]+=q; _is[ix]+=q; rt+=q; _sS[ix]+=q;
            /* ★품목수는 <접기와 무관하게> 원래 품목으로 센다 — 접었다고 1종으로 줄면
                 화면 숫자가 접기 상태에 따라 달라져 믿을 수 없게 된다(2026-08-28). */
            if(c.fold){ c.subs.forEach(function(s){ if(colQty(rs,s)>0){ rc++; itemAll[s.ck]=1; gItems[s.ck]=1; _cItems[s.ck]=1; _iItems[s.ck]=1; _sI[s.ck]=1; } }); }
            else { rc++; itemAll[c.ck]=1; gItems[c.ck]=1; _cItems[c.ck]=1; _iItems[c.ck]=1; _sI[c.ck]=1; }
          }
          tds += q>0 ? ('<td'+GC(ix,c.fold?'fdv':'')+'>'+d2Num(q)+'</td>') : '<td'+GC(ix,'none')+'></td>';
        });
        grand+=rt; _cTot+=rt; _iTot+=rt; if(rt>0) zoneVis++; if(_jk) jTot+=rt; else dTot+=rt;
        /* ★사업장을 숨기면 그 출고장 줄이 통째로 빌 수 있다 — 그때 0 이 아니라 빈칸이어야 한다
             (0 은 「0개 나갔다」로 읽혀 없는 실적을 있는 것처럼 만든다) */
        var _zTitle=D2_MXZONLY?'누르면 이 출고장의 품목만 남습니다 (다른 줄을 누르면 그쪽으로 바뀌고, 다시 누르면 해제)':'품목만 보려면 머리칸의 [선택 출고장 품목만] 체크를 먼저 켜세요';
        var _zBgM=d2CtrBg(zn);   // 센터별 바탕색 — 목록과 같은 색(2026-09-02)
        lines += '<tr'+((D2_MXZONLY&&D2_MXZSEL[zn])?' class="zsel"':'')+'><td class="cn zn'+(D2_MXZONLY?' zpick':'')+'" data-z="'+d2Esc(zn)+'"'+(_zBgM?(' style="background:'+_zBgM+'"'):'')+' onclick="d2MxZoneSel(this.getAttribute(\'data-z\'))" title="'+d2Esc(zn)+' — '+_zTitle+'">'+d2ZoneLabHtml(zn,'')
               /* ★낱알에도 수량 (2026-09-02 「개별숫자 표시」) — 목록 보기 td.zone .z-qty 와 같은 규칙.
                    합계 줄이 이름 옆에 (배송 X · 직송 Y) 를 달고 있는 것과 짝을 맞춘다.
                  ⚠값은 <필터와 무관한> 그 출고장 전체합(ag.zones[zn].tot) — 목록 보기가 쓰는 z.tot 과 같은 값이라
                    두 화면 숫자가 어긋나지 않는다(옆 합계 칸은 필터가 걸리면 걸린 값을 보여 준다). */
               +'<span class="z-qty">'+d2Num(ag.zones[zn].tot||0)+'</span>'+'</td>'
               + '<td class="rtot">'+bng(rt, MXF?fullTot([zn]):rt)+'</td><td class="rcnt">'+bng(rc, MXF?fullCnt([zn]):rc)+'</td>'+tds+'</tr>';
      });
      _iFlushM(); _iCur=null;   // 마지막 입고장 소계 — ★센터보다 먼저
      _cFlushM(); _cCur=null;   // 마지막 센터 소계
      var gTot=0; gs.forEach(function(v){ gTot+=v; });
      /* ★물류센터 묶음 접기 (2026-08-28 「화살표 접기 작동 안 함」) — ▼ 를 그려 놓고 클릭이 없어
           눌러도 아무 일이 없었다. 목록 보기와 <같은 상태>(D2_GCOLL·d2ToggleGroup)를 쓰므로
           한쪽에서 접으면 다른 보기에서도 접혀 있다. 접어도 묶음 줄의 합계·품목수는 그대로다. */
      var gCol=!!D2_GCOLL[g];
      var _gfj=0; gz.forEach(function(zn){ if(/\s직송$/.test(zn)) _gfj+=(ag.zones[zn].tot||0); });   // 직송 나눔 = 전체 기준(필터와 무관)
      var _gft=fullTot(gz);
      h += '<tr class="grp" data-g="'+d2Esc(g)+'"'+GCLK+' title="'+d2Esc(g)+' — 누르면 출고장 줄을 '+(gCol?'폅니다':'접습니다')+'">'
         + '<td class="cn">'+(gCol?'▶':'▼')+' '+d2Esc(g)+' <span class="sub">('+gz.length+'개 출고장)</span>'+d2BdxLabel(_gft-_gfj,_gfj)+'</td>'
         + '<td class="rtot">'+bng(gTot,_gft)+'</td><td class="rcnt">'+bng(Object.keys(gItems).length, MXF?fullCnt(gz):Object.keys(gItems).length)+'</td>'
         + gs.map(function(v,ix){ return v>0 ? ('<td'+GC(ix)+'>'+d2Num(v)+'</td>') : '<td'+GC(ix,'none')+'></td>'; }).join('')
         + '</tr>' + (gCol ? '' : lines);
    });

    /* ③ 아래 집계 — 합계 · 출고장수 · 현재고(품목별) */
    /* 맨 아래 「합계」 줄에도 배송/직송을 나눠 적는다 (2026-08-31 요청 「가로표에도 직송 표시」).
       ★묶음 줄·목록 보기와 <같은 근거>여야 한다 — 나눔은 필터와 무관한 <전체 기준>(ag.zones[].tot).
         화면에 걸린 누계로 세면 사업장을 숨긴 순간 직송 표시가 사라진다(2026-08-30 에 겪은 것). */
    var _aJk=0, _aDl=0, _aJkZ=0;
    zones.forEach(function(zn){
      var t=ag.zones[zn].tot||0;
      if(/\s직송$/.test(zn)){ _aJk+=t; _aJkZ++; } else _aDl+=t;
    });
    /* ★합계 줄 위 배송·직송 두 줄(2026-09-10 요청) — 값 규칙은 합계 줄과 같다(필터 중이면 bng 로 「보이는 값 (전체)」).
         전체값은 합계 줄의 _aDl/_aJk(필터 무관, ag.zones[].tot) 를 그대로 쓴다. 직송 출고장이 하나도 없으면 직송 줄은 안 그린다. */
    function _splitRow(cls, lab, arr, tot, items, zl, full){
      return '<tr class="'+cls+'"><td class="cn">'+lab+'</td>'
        + '<td class="rtot">'+bng(tot, MXF?full:tot)+'</td><td class="rcnt">'+bng(Object.keys(items).length, MXF?fullCnt(zl):Object.keys(items).length)+'</td>'
        + arr.map(function(v,ix){ return v>0 ? ('<td'+GC(ix)+'>'+d2Num(v)+'</td>') : '<td'+GC(ix,'none')+'></td>'; }).join('')
        + '</tr>';
    }
    h += _splitRow('sumd', '배송 합계 <span class="sub">('+d2Num(dZl.length)+'곳)</span>', dSums, dTot, dItems, dZl, _aDl);
    if(_aJkZ) h += _splitRow('sumj', '<span class="jkw">직송</span> 합계 <span class="sub">('+d2Num(_aJkZ)+'곳)</span>', jSums, jTot, jItems, jZl, _aJk);
    h += '<tr class="sum"><td class="cn">합계'
       + (_aJkZ ? ('<span class="sub" style="font-weight:600"> · <span class="jkw">직송</span> '+d2Num(_aJkZ)+'곳 '+d2Num(_aJk)
                   +' <span style="opacity:.8">(배송 '+d2Num(_aDl)+')</span></span>') : '')
       + '</td>'
       + '<td class="rtot">'+bng(grand, MXF?fullTot(zones):grand)+'</td><td class="rcnt">'+bng(Object.keys(itemAll).length, MXF?allColsFull.length:Object.keys(itemAll).length)+'</td>'
       + sums.map(function(v,ix){ return v>0 ? ('<td'+GC(ix)+'>'+d2Num(v)+'</td>') : '<td'+GC(ix,'none')+'></td>'; }).join('')
       + '</tr>';
    h += '<tr class="zc"><td class="cn">출고장수</td>'
       + '<td class="rtot">'+bng(zoneVis, MXF?zones.length:zoneVis)+'</td><td class="rcnt"></td>'
       + zcnt.map(function(v,ix){ return v>0 ? ('<td'+GC(ix)+'>'+v+'</td>') : '<td'+GC(ix,'none')+'></td>'; }).join('')
       + '</tr>';
    /* 현재고 — 화면 '현재고' 칸과 같은 근거. 못 찾으면 0 이 아니라 빈칸(0 은 '재고 없음'으로 잘못 읽힌다) */
    /* ★이미 받아 뒀으면 다시 부르지 않는다 — 부르면 콜백이 곧바로 돌아 d2Render → 무한루프가 된다 */
    if(!D2_STOCK) d2StockLoad(function(){ var t=document.querySelector('.d2-mx'); if(t) d2Render(); });
    var stkTd='', anyStk=false;
    cols.forEach(function(c,ix){
      var q=d2StockQty(c.code);
      if(q==null){ stkTd+='<td'+GC(ix,'none')+'></td>'; return; }
      anyStk=true;
      stkTd += '<td'+GC(ix, q<0?'neg':'')+'>'+d2Num(q)+'</td>';
    });
    if(anyStk) h += '<tr class="stk"><td class="cn">현재고</td><td class="rtot"></td><td class="rcnt"></td>'+stkTd+'</tr>';
    h += '</tbody></table>';
    sc.innerHTML = bar + h;
    /* 툴바 단추 글씨를 현재 상태에 맞춘다 */
    var bf=document.getElementById('d2BtnBizFold');
    if(bf) bf.innerHTML=(nFold>=bgsAll.length && bgsAll.length) ? '＋ 사업장 펼치기' : '－ 사업장 접기';
  }

  function d2RenderGroupView(ag, from, to, mode){
    var scroll=document.querySelector('.d2-scroll'); if(!scroll) return;
    var dset={}; (D2_DATA||[]).forEach(function(r){ var d=r.date||D2_TODAY; if(from && d<from) return; if(to && d>to) return; dset[d]=1; });
    var dates=Object.keys(dset).sort().reverse();
    var html;
    if(mode==='biz'){
      // 사업장을 '출고장(zone)'처럼 매핑 → 기존 배치 매트릭스 렌더(현재/직전·소계) 재사용
      D2_UNIT='사업장';
      var _mapB=function(r){ return { code:r.code, item:r.item, biz:r.biz, bizCode:r.bizCode, dc:'전체 사업장', dcCd:(r.bizCode||''), inwh:'', zone:(r.biz||'(사업장 미지정)'), origZone:(r.zone||''), qty:r.qty, dlvDt:r.dlvDt, date:r.date, uploadDttm:r.uploadDttm, firstDttm:r.firstDttm, jobSeq:r.jobSeq }; };
      var dataB=(D2_DATA||[]).map(_mapB), histB=(D2_HISTALL||[]).map(_mapB);
      if(dates.length<=1){
        var agB=d2Aggregate(dataB, from, to);
        html='<table class="d2-tb" id="d2Tbl">'+d2BuildTableInner(agB, from, to, dataB, histB, (dates.length===1?dates[0]:from))+'</table>';
      } else {
        html='';
        dates.forEach(function(d){
          var rowsD=dataB.filter(function(r){ return (r.date||D2_TODAY)===d; });
          var histD=histB.filter(function(r){ return (r.date||D2_TODAY)===d; });
          var agD=d2Aggregate(rowsD, d, d);
          var zc=agD.zoneOrder.filter(function(zn){ return agD.zones[zn].tot>0; }).length;
          html+='<div class="d2-datehdr">📅 '+d2Esc(d)+' 출고 <span class="d2-dsum">사업장 '+zc+'곳</span></div>'
              +'<table class="d2-tb d2-tb-blk">'+d2BuildTableInner(agD, d, d, rowsD, histD, d)+'</table>';
        });
      }
    } else if(mode==='zoneitem'){
      // 출고장별 품목 — 출고장 그룹 + 품목코드 합산 (단일=1개 / 기간=출고일자별 섹션)
      if(dates.length<=1){
        html=d2ZoneItemsTableHtml(ag);
      } else {
        html='';
        dates.forEach(function(d){
          var rowsD=D2_DATA.filter(function(r){ return (r.date||D2_TODAY)===d; });
          var agD=d2Aggregate(rowsD, d, d);
          var tot=0; d2ZoneItemsFromAg(agD).forEach(function(z){ tot+=z.tot; });
          html+='<div class="d2-datehdr">📅 '+d2Esc(d)+' 출고 <span class="d2-dsum">합계 '+d2Num(tot)+' BOX</span></div>'+d2ZoneItemsTableHtml(agD);
        });
      }
    } else {
      // 품목별 — 사업장 제외, 품목별 합계 플랫 목록 (단일=1개 / 기간=출고일자별 섹션)
      if(dates.length<=1){
        html=d2GroupTableHtml(ag, 'item');
      } else {
        html='';
        dates.forEach(function(d){
          var rowsD=D2_DATA.filter(function(r){ return (r.date||D2_TODAY)===d; });
          var agD=d2Aggregate(rowsD, d, d);
          var tot=0; d2ItemsFromAg(agD).forEach(function(r){ tot+=r.qty; });
          html+='<div class="d2-datehdr">📅 '+d2Esc(d)+' 출고 <span class="d2-dsum">합계 '+d2Num(tot)+' BOX</span></div>'+d2GroupTableHtml(agD, 'item');
        });
      }
    }
    scroll.innerHTML=html;
    d2ApplyZoom();
    if(window.self!==window.top){ try{ window.parent.postMessage({type:'konetAsq', hide:true, html:''}, '*'); }catch(e){} }  // 변경알림바 숨김
  }

  /* 탭 선택표시. ★첫 화면은 d2SetView 를 거치지 않아 아무 탭도 안 켜져 있었다 → 그릴 때마다 맞춘다 */
  function d2VtSync(){
    var mx=(D2_VIEW==='matrix');
    var l=document.getElementById('d2VtList'), m=document.getElementById('d2VtMx');
    if(l) l.className='vt'+(mx?'':' on');
    if(m) m.className='vt'+(mx?' on':'');
    /* 가로표엔 접을 행이 없고, 목록엔 접을 열이 없다 → 쓸모 있는 단추만 자리에 둔다(폭도 그대로) */
    var zb=document.getElementById('d2BtnZoneToggle'); if(zb) zb.style.display=mx?'none':'';
    var bb=document.getElementById('d2BtnBizFold');    if(bb) bb.style.display=mx?'':'none';
  }
  /* 출력 형식은 <가로표>가 기본이다 (2026-09-03 확정).
     ★화면(목록/가로표)을 따라 바꾸지 않는다 — 목록을 보면서 가로표로 뽑는 일이 대부분이라,
       탭을 옮길 때마다 형식이 따라 바뀌면 뽑을 때마다 다시 골라야 한다.
       한 번 고르면 그대로 둔다(기본값은 markup 의 selected). */
  function d2PrintFmtPick(el){ /* 지금은 하는 일 없음 — onchange 자리를 남겨 둔다 */ }
  /* 품목코드 출력 여부 (2026-09-03) — 가로표 엑셀 전용. 선택을 브라우저에 기억해 매번 다시 켜지 않게. */
  function d2PrintCodeOn(){ var e=document.getElementById('d2PrintCode'); return !!(e && e.checked); }
  function d2PrintCodeSave(){ try{ localStorage.setItem('d2PrintCode', d2PrintCodeOn()?'1':'0'); }catch(e){} }
  (function(){
    function _restore(){
      var e=document.getElementById('d2PrintCode'); if(!e) return;
      try{ e.checked = (localStorage.getItem('d2PrintCode')==='1'); }catch(x){}
    }
    if(document.readyState==='loading') document.addEventListener('DOMContentLoaded', _restore); else _restore();
  })();
  function d2Render(){
    d2LoadingOff();   // 조회 중 안내 해제 (모든 조회 경로가 이 함수로 수렴)
    setTimeout(d2MngBtnSync, 0);   // 표를 다 그린 뒤 [출고자료변경] 활성/비활성 맞춤
    d2VtSync();
    /* 현재고는 목록을 기다리게 하지 않는다 — 없으면 그 칸만 '·' 로 두고, 도착하면 한 번 더 그린다.
       ★재귀 조심 : D2_STOCK 이 채워진 뒤에만 다시 부르므로 두 번째에는 이 가지로 안 들어온다. */
    if(!D2_STOCK) d2StockLoad(function(){ d2Render(); });
    d2PoReqBadge();   /* 적정재고 미달 품목 수 — [📋 발주목록 실행] 단추 (2026-10-02) */
    var ag=d2Aggregate();
    var from=(document.getElementById('d2DateFrom')||{}).value||'';
    var to=(document.getElementById('d2DateTo')||{}).value||'';

    // KPI
    var single=!!(from && from===to);
    d2Set('d2KpiPrefix', single ? (from===D2_TODAY?'당일':'선택일') : '기간');
    var zoneCnt=0; ag.zoneOrder.forEach(function(zn){ if(ag.zones[zn].tot>0) zoneCnt++; });
    d2Set('d2KpiItem', d2Num(ag.itemCnt));
    d2Set('d2KpiQty',  d2Num(ag.totQty));
    d2Set('d2KpiZone', d2Num(zoneCnt));
    d2Set('d2KpiBiz',  d2Num(ag.bizCnt));

    // 당일/당월 버튼 상태
    var ym=D2_TODAY.slice(0,7);
    var _d=new Date(); var monLast=ym+'-'+d2Pad(new Date(_d.getFullYear(), _d.getMonth()+1, 0).getDate());
    var bt=document.getElementById('d2BtnToday'); if(bt) bt.className=(single && from===D2_TODAY)?'btn-teal':'btn-line';
    var bm=document.getElementById('d2BtnMonth'); if(bm) bm.className=(from===ym+'-01' && to===monLast)?'btn-teal':'btn-line';

    /* 조회 정보
       ★[제외 2026-08-28 요청] <🗄️ DB 조회 …건> 배지와 <📅 2026-08-28 (금일)> 은 빼 두었다 —
         바로 위 출고일자 칸에 같은 내용이 있어 겹쳤다. 되살리려면 아래 _inf 맨 앞에 이 두 줄을 다시 넣으면 된다:
           var range=single ? (from+(from===D2_TODAY?' <b>(금일)</b>':'')) : ((from||'~')+' ~ '+(to||'~'));
           _inf.push('<span class="d2-srcbadge'+(D2_UP?' up':'')+'">'+(D2_SRC||'조회 전')+'</span> 📅 '+range);
         ⚠줄(#d2Info) 자체는 남긴다 — 데이터 없음·대표출고장·찾기 안내가 여기 뜬다.
         ⚠조회 실패(HTTP·통신오류)는 D2_SRC 말고 d2Toast 로도 뜬다 — 배지를 빼도 오류는 보인다(확인함).
       남는 안내는 있는 것만 ' | ' 로 잇는다 — 그냥 이어 붙이면 줄이 ' | ' 로 시작한다. */
    var _inf=[];
    if(ag.totQty<=0) _inf.push('<span style="color:#c0392b">해당 기간 데이터 없음</span>');
    if(Object.keys(D2_DCSEL).length>0) _inf.push('<span style="color:#178074">대표출고장 '+Object.keys(D2_DCSEL).length+'곳 선택</span>');
    if(D2_FIND)  _inf.push('<span style="color:#178074">사업장 찾기: '+d2Esc(D2_FIND)+'</span>');
    if(D2_IFIND) _inf.push('<span style="color:#178074">품목 찾기: '+d2Esc(D2_IFIND)+'</span>');
    var _infoHtml=_inf.join(' &nbsp;|&nbsp; ');
    d2Set('d2Info', _infoHtml);
    /* 조회조건·요약숫자가 제목줄로 올라가(2026-08-28) 이 줄엔 안내만 남았다 —
       할 말이 없으면 줄째로 감춘다(빈 흰 줄이 자리만 차지하지 않게). 접기(body.tb-fold)는 CSS 가 따로 감춘다. */
    var _tbBar=document.querySelector('.d2-topbar'); if(_tbBar) _tbBar.style.display=_infoHtml?'':'none';

    // 대표출고장(물류센터) 다중선택 콤보 — 버튼 라벨 + 드롭다운 체크박스 (열림 상태 유지)
    var dcSelCnt=Object.keys(D2_DCSEL).length;
    d2Set('d2DcLbl', dcSelCnt===0 ? '전체' : (dcSelCnt===1 ? Object.keys(D2_DCSEL)[0] : dcSelCnt+'곳 선택'));
    /* 2단 콤보 (2026-08-02 요청) — 1단 묶음(오산센터 등) / 2단 개별 출고장.
       ★묶음을 고르면 그 아래 개별을 따로 안 골라도 전부 나온다(필터가 둘 중 하나만 맞으면 통과).
       ★출고장이 1곳뿐인 묶음은 하위를 또 보여줄 필요가 없어 접어 둔다(줄만 늘어난다). */
    var _zAll=(ag.zoneAll||{});
    var _kidHtml=function(z){
      var kon=!!D2_DCSEL[z];
      return '<label class="kid'+(kon?' on':'')+'">'
        +'<input type="checkbox"'+(kon?' checked':'')+' data-g="'+d2Esc(z)+'" '
        +'onchange="d2DcToggle(this.getAttribute(&#39;data-g&#39;))"> '+d2Esc(z)+'</label>';
    };
    d2Set('d2DcPop',
      '<label class="all'+(dcSelCnt===0?' on':'')+'">'
      +'<input type="checkbox"'+(dcSelCnt===0?' checked':'')+' onchange="d2DcAllSel()"> 전체 ('+ag.dcAll.length+'개 물류센터)</label>'
      + ag.dcAll.map(function(g){
          var on=!!D2_DCSEL[g];
          var kids=Object.keys(_zAll[g]||{}).sort(function(a,b){ return a.localeCompare(b,'ko'); });
          var h='<label class="'+(on?'on':'')+'">'
            +'<input type="checkbox"'+(on?' checked':'')+' data-g="'+d2Esc(g)+'" '
            +'onchange="d2DcToggle(this.getAttribute(&#39;data-g&#39;))"> &#128451; '+d2Esc(g)
            +(kids.length>1?' <span style="color:#9aa7b3">('+kids.length+'곳)</span>':'')+'</label>';
          if(kids.length>1) h+=kids.map(_kidHtml).join('');
          return h;
        }).join(''));

    // 사업장 찾기 datalist + 사업장 보기 select (전체 사업장 기준, 선택 유지)
    /* 매칭명칭을 <맨 위>에 둔다 — 여러 사업장을 한 번에 잡는 이름이라 먼저 보이는 게 쓸모 있다 */
    d2Set('d2BizFindList', (ag.matchAll||[]).concat(ag.bizAll)
            .map(function(bz){ return '<option value="'+d2Esc(bz)+'"></option>'; }).join(''));
    var sel=document.getElementById('d2BizSel');
    if(sel){
      var keep=sel.value||'__ALL__';
      sel.innerHTML='<option value="__ALL__">전체 ('+ag.bizAll.length+' 사업장)</option>'
        + ag.bizAll.map(function(bz){ return '<option value="'+d2Esc(bz)+'">'+d2Esc(bz)+'</option>'; }).join('');
      sel.value = (keep!=='__ALL__' && ag.bizAll.indexOf(keep)>=0) ? keep : '__ALL__';
    }

    // 보기 모드가 사업장별/품목별이면 별도 그리드 렌더 후 종료 (출고장별은 아래 기존 로직)
    /* 가로표 보기 — 엑셀 [출고장 × 품목] 과 같은 모양을 화면에 그린다 (2026-08-28 요청) */
    if(D2_VIEW==='matrix'){ d2RenderMatrixView(ag, from, to); return; }
    /* 가로표에서 켠 가로 스크롤을 목록으로 돌아올 때 되돌린다 — 안 되돌리면 목록에도 가로 스크롤이 남는다 */
    var _sc0=document.querySelector('.d2-scroll'); if(_sc0) _sc0.style.overflowX='';
    if(D2_VIEW!=='zone'){ d2RenderGroupView(ag, from, to, D2_VIEW); return; }
    D2_UNIT='출고장';   // 출고장별 렌더

    // ── 표 영역: 단일일자=기존 배치 매트릭스 1개 / 기간·전체=출고일자별 독립 블록 여러 개
    d2SetGordPop(ag);   // 그룹순서 팝업·이동기준 = 전체 기준 1회
    var _scroll=document.querySelector('.d2-scroll');
    var _dset={}; (D2_DATA||[]).forEach(function(r){ var d=r.date||D2_TODAY; if(from && d<from) return; if(to && d>to) return; _dset[d]=1; });
    var _dates=Object.keys(_dset).sort().reverse();
    if(_dates.length<=1){
      _scroll.innerHTML='<table class="d2-tb" id="d2Tbl"></table>';
      document.getElementById('d2Tbl').innerHTML=d2BuildTableInner(ag, from, to, D2_DATA, D2_HISTALL, (_dates.length===1?_dates[0]:from));
    } else {
      var _html='';
      _dates.forEach(function(d){
        var rowsD=D2_DATA.filter(function(r){ return (r.date||D2_TODAY)===d; });
        var histD=(D2_HISTALL||[]).filter(function(r){ return (r.date||D2_TODAY)===d; });   // 이 날짜의 배치이력만 → 현재/직전
        var agD=d2Aggregate(rowsD, d, d);
        var zc=agD.zoneOrder.filter(function(zn){ return agD.zones[zn].tot>0; }).length;
        _html+='<div class="d2-datehdr">📅 '+d2Esc(d)+' 출고'
             +'<span class="d2-dsum">합계 '+d2Num(agD.totQty)+' BOX · 출고장 '+zc+'곳 · 품목 '+d2Num(agD.itemCnt)+'종</span></div>'
             +'<table class="d2-tb d2-tb-blk">'+d2BuildTableInner(agD, d, d, rowsD, histD, d)+'</table>';
      });
      _scroll.innerHTML=_html;
    }
    d2ApplyZoom();
    d2RenderTicker(ag);
    var _zwi=ag.zoneOrder.filter(function(zn){ var z=ag.zones[zn]; return Object.keys(z.rows).length>0 || (z.delRows&&z.delRows.length>0); });
    var _allColl=_zwi.length>0 && _zwi.every(function(zn){ return !!D2_COLL[zn]; });
    var _zt=document.getElementById('d2BtnZoneToggle'); if(_zt) _zt.innerHTML=_allColl ? '＋ 출고장 펼치기' : '－ 출고장 접기';
  }

  // 그룹순서(물류센터) 설정 팝업 + 이동기준 — 전체 ag 기준 1회 (날짜별 블록마다 안 함)
  function d2SetGordPop(ag){
    var zonesSorted=d2ZonesSorted(ag);
    var zonesWithItems=zonesSorted.filter(function(zn){ var z=ag.zones[zn]; return Object.keys(z.rows).length>0 || (z.delRows&&z.delRows.length>0); });
    var groups={}, gOrder=[];
    zonesWithItems.forEach(function(zn){ var g=ag.zones[zn].dc || zn; if(!groups[g]){ groups[g]=[]; gOrder.push(g); } groups[g].push(zn); });
    gOrder.sort(function(a,b){ var ia=D2_GORD.indexOf(a), ib=D2_GORD.indexOf(b);
      if(ia>=0&&ib>=0)return ia-ib; if(ia>=0)return -1; if(ib>=0)return 1; return a.localeCompare(b,'ko'); });
    window._d2GOrderNow=gOrder.slice();
    d2Set('d2GordPop',
      gOrder.map(function(g,ix){
        return '<label style="justify-content:space-between; cursor:default">'
          +'<span>'+(ix+1)+'. '+d2Esc(g)+'</span>'
          +'<span style="display:inline-flex; gap:3px">'
          +'<button class="btn-line" style="padding:1px 8px" data-g="'+d2Esc(g)+'" onclick="event.stopPropagation(); d2GordMove(this.getAttribute(\'data-g\'),-1)" title="위로">▲</button>'
          +'<button class="btn-line" style="padding:1px 8px" data-g="'+d2Esc(g)+'" onclick="event.stopPropagation(); d2GordMove(this.getAttribute(\'data-g\'),1)" title="아래로">▼</button>'
          +'</span></label>';
      }).join('')
      +'<label class="all" style="border-bottom:none; border-top:1px dashed var(--bd); margin-top:4px; border-radius:0 0 6px 6px; justify-content:center">'
      +'<button class="btn-line" style="padding:3px 12px" onclick="event.stopPropagation(); d2GordReset()">↺ 순서 초기화 (ㄱㄴㄷ순)</button></label>');
  }

  // 표 1개(HTML) 생성 — ag:집계, from/to:이 표 기간(블록이면 해당 출고일자), rowsForBatch:차수 폴백용 원본행, histForBatch:이 표의 배치이력(현재/직전)
  function d2BuildTableInner(ag, from, to, rowsForBatch, histForBatch, blockDate){
    // ── 한 그리드: 출고장(좌) + 내용(우), 맨 위 전체 합계 + 출고장별 소계(블록 상단)
    var zonesSorted=d2ZonesSorted(ag);
    var zonesWithItems=zonesSorted.filter(function(zn){ var z=ag.zones[zn]; return Object.keys(z.rows).length>0 || (z.delRows&&z.delRows.length>0); });
    function dlvLabel(z){   // 납기일자 — 출고일자와 같든 다르든 항상 표시
      var a=Object.keys(z.dlv).sort();
      return a.length ? ('납기일자 '+a.join(', ')) : '';
    }
    // ── 차수(배치) 매트릭스 — D2_HISTALL(전 배치)로 (출고장+사업장+품목) × 배치(업로드 분) 피벗. 이력 팝업과 동일 개념
    var SEP='';
    // 출고장마다 '자기 배치(차수)'가 독립 — 따로 업로드하면 차수·시각이 다르므로 전역 공통이 아니라,
    // 각 출고장 배치를 '상대 슬롯(현재→과거)'에 채우고, 실제 차수 라벨·시각·소계는 각 출고장 소계행에 표기
    var zBatch={}, HQ={};                 // zBatch[zn]={set,list:[bk..asc],label:{bk:..}} ; HQ[zn][rk][bk]=qty
    (histForBatch||D2_HISTALL||[]).forEach(function(r){
      var bk=(''+(r.uploadDttm||'')).slice(0,16); if(!bk) return;          // 분 단위 = 1업로드(차수)
      var zn=r.zone||'미배정';
      var zb=zBatch[zn]||(zBatch[zn]={set:{}, list:[], label:{}});
      if(!zb.set[bk]){ zb.set[bk]=1; zb.list.push(bk); }
      var ik=(r.code?r.code:('NM:'+r.item)); var rk=(r.biz||'')+'|'+ik;
      var zq=HQ[zn]||(HQ[zn]={}); (zq[rk]||(zq[rk]={})); zq[rk][bk]=(zq[rk][bk]||0)+(+r.qty||0);
    });
    var noHist=true; for(var _zz in zBatch){ noHist=false; break; }
    if(noHist){                            // 전 배치 없음 → 활성분을 각 출고장 '현재' 1배치로 폴백
      zBatch={}; HQ={};
      (rowsForBatch||D2_DATA||[]).forEach(function(r){ var zn=r.zone||'미배정';
        var zb=zBatch[zn]||(zBatch[zn]={set:{'__CUR__':1}, list:['__CUR__'], label:{'__CUR__':'출고수량'}});
        var ik=(r.code?r.code:('NM:'+r.item)); var rk=(r.biz||'')+'|'+ik;
        var zq=HQ[zn]||(HQ[zn]={}); (zq[rk]||(zq[rk]={})); zq[rk]['__CUR__']=(zq[rk]['__CUR__']||0)+(+r.qty||0); });
    } else {
      Object.keys(zBatch).forEach(function(zn){ var zb=zBatch[zn]; zb.list.sort();
        zb.list.forEach(function(bk,i){ zb.label[bk]=(i===0?'최초 생성':'생성 '+i+'차'); }); });
    }
    // 상대 슬롯 수 = 출고장 중 최대 배치 수. slot 0 = 현재(최신)
    var maxN=1; Object.keys(zBatch).forEach(function(zn){ maxN=Math.max(maxN, zBatch[zn].list.length); });
    function slotBk(zn, s){ var zb=zBatch[zn]; if(!zb) return null; var idx=zb.list.length-1-s; return idx>=0?zb.list[idx]:null; }
    // 동적 컬럼 = 기준 + 상대 차수 슬롯(현재/직전/N차 전)
    /* 변동사항(2차 전 이후) 폭 0.042 → 0.034 (2026-09-02 「변동사항 조금 축소」) — 들어가는 값이 한두 자리 숫자라
       넓을 이유가 없다. 덜어낸 자리는 출고장 칸으로 간다. 현재·직전(0.045)은 가장 먼저 읽는 칸이라 그대로. */
    var slotCols=[]; for(var s0=0;s0<maxN;s0++){ slotCols.push({ k:'bcol'+s0, slot:s0, chg:(s0>=2), nm:(s0===0?'현재':s0===1?'직전':(s0+'차 전')), batch:true, f:(s0<2?0.037:0.034) }); }   /* 현재·직전 .045→.037 (2026-12-17 「품목명 뒤에 현재, 직전도 조금만 축소」) — 덜어낸 폭은 품목명으로 */
    D2_COLS = D2_BASECOLS.concat(slotCols);
    function delRk(r){ return (r.biz||'')+'|'+(r.code?r.code:('NM:'+r.name)); }
    // 품목 셀 — 각 출고장 '자기 배치' 시간순으로 증감/신규/삭제 판정 후 상대 슬롯에 배치
    function itemRowCells(zn, rk){
      var zb=zBatch[zn]; var q=(HQ[zn]&&HQ[zn][rk])||{}; var cell={}, prev=null;
      (zb?zb.list:[]).forEach(function(bk,i){ var v=q[bk]; var cls,txt;
        if(v==null){ if(prev!=null){cls='hc-del';txt='삭제';} else {cls='hc-none';txt='·';} }
        else if(i===0||prev==null){ cls=(i===0?'hc-first':'hc-new'); txt=d2Num0(v)+((i>0&&v!==0)?' <b>신규</b>':''); }
        else if(v>prev){ cls='hc-up'; txt=d2Num0(v)+' <b>▲'+d2Num(v-prev)+'</b>'; }
        else if(v<prev){ cls='hc-dn'; txt=d2Num0(v)+' <b>▼'+d2Num(prev-v)+'</b>'; }
        else { cls=(v===0?'hc-none':'hc-same'); txt=d2Num0(v); }
        cell[bk]={cls:cls,txt:txt}; prev=v; });
      var h=''; for(var s=0;s<maxN;s++){ var bk=slotBk(zn,s); var c=bk?cell[bk]:null; h+='<td class="hc '+(c?c.cls:'hc-none')+'">'+(c?c.txt:'')+'</td>'; }
      return h;
    }
    // 현재(최신 배치) vs 직전 배치 수량이 다른 행 여부 — 감색(네이비) 강조용. 직전 배치 없으면(단일 배치) 비교 안 함
    function itemRowChanged(zn, rk){
      var zb=zBatch[zn]; if(!zb || zb.list.length<2) return false;
      var q=(HQ[zn]&&HQ[zn][rk])||{};
      var cur=q[slotBk(zn,0)]; var prv=q[slotBk(zn,1)];
      cur=(cur==null?null:cur); prv=(prv==null?null:prv);
      return cur!==prv;   // 증감·신규·삭제 모두 '차이'로 간주
    }
    // 출고장별 슬롯(bk) 소계 — 표시 품목 기준
    var zSub={};
    zonesWithItems.forEach(function(zn){ zSub[zn]={}; var zq=HQ[zn]||{}; var z=ag.zones[zn]; var seen={};
      Object.keys(z.rows).concat((z.delRows||[]).map(delRk)).forEach(function(rk){ if(seen[rk])return; seen[rk]=1;
        var q=zq[rk]||{}; (zBatch[zn]?zBatch[zn].list:[]).forEach(function(bk){ var v=q[bk]; if(v!=null) zSub[zn][bk]=(zSub[zn][bk]||0)+v; });
      });
    });
    // 소계행 셀 — 각 출고장의 '자기 차수' 라벨+시각 + 소계수량 (자기컬럼 표현)
    function zoneHeadCells(zn){ var zb=zBatch[zn]; var h='';
      for(var s=0;s<maxN;s++){ var bk=slotBk(zn,s);
        if(!bk){ h+='<td></td>'; continue; }
        var lab=(zb&&zb.label[bk])||''; var dt=(bk==='__CUR__'?'':(''+bk).slice(5,16));
        h+='<td class="num bcell-h"><span class="bh-lab">'+d2Esc(lab)+'</span>'+(dt?'<span class="bh-dt">'+d2Esc(dt)+'</span>':'')
          +'<span class="bh-sum">'+d2Num0((zSub[zn]&&zSub[zn][bk])||0)+'</span></td>';
      }
      return h;
    }
    // 합계행 셀 — 상대 슬롯별 합(현재 합계/직전 합계…)
    function slotTotalCells(zoneList){ var h='';
      for(var s=0;s<maxN;s++){ var sum=0; zoneList.forEach(function(zn){ var bk=slotBk(zn,s); if(bk!=null) sum+=((zSub[zn]||{})[bk]||0); }); h+='<td class="num">'+d2Num0(sum)+'</td>'; }
      return h;
    }

    // 컬럼 폭 — 비율(%). 경계 드래그 시 옆 열과 주고받아 총폭 고정
    var colg='<colgroup>'+D2_COLS.map(function(c){ return '<col id="d2col_'+c.k+'" style="width:'+(d2ColFrac(c.k)*100)+'%">'; }).join('')+'</colgroup>';
    // 헤더(단일 줄): 기준 + 현재/직전 + '변동사항'(2차전~N차전을 하나로 묶어 표시, 세부 차수는 소계행에서 확인)
    var chgCols = slotCols.filter(function(c){ return c.chg; });
    var fixCols = D2_BASECOLS.concat(slotCols.filter(function(c){ return !c.chg; }));
    var lastK = D2_COLS[D2_COLS.length-1].k;
    var thh='<thead><tr>'
      + fixCols.map(function(c){
          // 사업장별 조회 헤더 조정(2026-07-24): 좌측 'zone'=대표사업장, 중복이던 'biz'열을 '출고장'으로 재활용
          var hnm=c.nm;
          if(D2_VIEW==='biz'){ if(c.k==='zone') hnm='대표사업장'; else if(c.k==='biz') hnm='출고장'; }
          return '<th data-ck="'+c.k+'"'+(c.batch?' class="bcol"':'')+'>'+d2Esc(hnm)
            +(c.k!==lastK?'<span class="col-rz" data-ck="'+c.k+'" title="드래그하여 열 너비 조절 (더블클릭 시 기본값 복원)"></span>':'')+'</th>';
        }).join('')
      + (chgCols.length ? '<th class="bcol bcol-chg" colspan="'+chgCols.length+'">변동사항</th>' : '')
      + '</tr></thead>';
    var h=colg+thh+'<tbody>';
    /* 전체 합계 (상단) — **기준 6열** + 차수별 총계
       ★[2026-08-20 수정] 이 줄만 기준칸이 **5칸**이라 뒤의 숫자가 **한 칸씩 왼쪽으로 밀려**
         머리글(현재·직전·변동사항)과 어긋났다. 맨 오른쪽 칸이 비어 보이던 것이 그 증거다.
         (2026-08-07 에 **현재고** 칸을 No 뒤에 끼워 넣으면서 이 줄만 안 늘린 것이 원인.)
       ⚠기준칸은 zone·no·**stock**·biz·code·item **6칸**이다 — 아래 그룹행(colspan 5+1)·
         출고장행(1+1+1+colspan 3)·소계행(1+colspan 5) 은 모두 6칸으로 맞아 있었다.
       ⚠칸을 더하거나 뺄 때는 **이 네 줄을 함께** 고쳐야 한다.
       ★[2026-10-02] 「적정재고」 칸이 No 뒤에 들어와 기준칸이 **8칸**(zone·no·safe·stock·match·biz·code·item)이 됐다 —
         이 줄(1+빈 4+colspan 3) · 그룹(1+colspan 7) · 센터/입고장 소계·묶음 합계(1+colspan 7) · 출고장 소계(zone+빈 4+colspan 3)를 함께 늘렸다. */
    /* 직송 요약 (2026-08-31 요청 「직송 총 몇 건 표시」) —
       출고장 이름이 '… 직송' 인 곳이 직송이다(d2MapRow 가 그렇게 붙인다).
       물류센터 합계 줄의 (배송 N · 직송 M) 과 <같은 근거·같은 말>로 맞춘다 — 수량 기준.
       ★직송이 하나도 없으면 아무것도 안 붙인다(늘 '직송 0' 이 붙으면 눈에 안 들어온다). */
    var _tJk=0, _tDl=0, _tJkZ=0;
    zonesWithItems.forEach(function(zn){
      var t=ag.zones[zn].tot||0;
      if(/\s직송$/.test(zn)){ _tJk+=t; _tJkZ++; } else _tDl+=t;
    });
    h+='<tr class="tot"><td class="txt-l">전체 '+D2_UNIT+' 합계</td><td></td><td></td><td></td><td></td><td></td><td></td>'
      +'<td class="txt-l" colspan="3">'+D2_UNIT+' '+d2Num(zonesWithItems.length)+'곳 · 품목 '+d2Num(ag.itemCnt)+'종 · 사업장 '+d2Num(ag.bizCnt)+'곳'
      + (_tJkZ ? (' · <span class="jkw">직송</span> '+d2Num(_tJkZ)+'곳 <b>'+d2Num(_tJk)+'</b>'
                 +' <span style="font-weight:600;font-size:.92em;opacity:.85">(배송 '+d2Num(_tDl)+')</span>') : '')
      +'</td>'
      + slotTotalCells(zonesWithItems)+'</tr>';

    // 물류센터(대표그룹) 단위로 묶기 — 데시보드1의 ▼ 그룹과 동일 개념 (그룹 = DC_NM, 없으면 출고장명)
    var groups={}, gOrder=[];
    zonesWithItems.forEach(function(zn){
      var g=ag.zones[zn].dc || zn;
      if(!groups[g]){ groups[g]=[]; gOrder.push(g); }
      groups[g].push(zn);
    });
    // 그룹 순서: 저장된 사용자 지정 순서(D2_GORD) 우선, 미지정 그룹은 ㄱㄴㄷ순 뒤에
    gOrder.sort(function(a,b){
      var ia=D2_GORD.indexOf(a), ib=D2_GORD.indexOf(b);
      if(ia>=0 && ib>=0) return ia-ib;
      if(ia>=0) return -1;
      if(ib>=0) return 1;
      return a.localeCompare(b,'ko');
    });
    /* ★센터 소계(csub) — 「오산물류센터도 평택처럼 SUM」(2026-08-30 요구).
       묶음 안 센터가 여럿(오산센터)이고 그 센터 출고장이 2줄 이상일 때만 끼워 넣는다
       (묶음=센터 하나면 아래 gsub 이 이미 그 센터 합계). */
    function d2CenterOf(zn){ return (''+zn).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim(); }
    gOrder.forEach(function(g){
      var zs=groups[g];
      var gColl=!!D2_GCOLL[g];
      // ▼ 대표그룹 헤더 (데시보드1 lgrp 형태: "▼ 광주물류센터" + "1개 출고장") — 클릭 시 그룹 접기/펼치기
      h+='<tr class="grp" data-g="'+d2Esc(g)+'" onclick="d2ToggleGroup(this.getAttribute(\'data-g\'))" title="클릭하여 그룹 접기/펼치기">'
        +'<td><span class="zcaret">'+(gColl?'▶':'▼')+'</span> '+d2Esc(g)+'</td>'
        +'<td colspan="9">'+zs.length+'개 '+D2_UNIT+(gColl?' <span style="color:#9aa7b3">— 접힘(클릭하여 펼치기)</span>':'')+'</td>'
        + slotTotalCells(zs)+'</tr>';
      /* ★묶음 합계(gsub)를 넣을 자리 = 그룹 머리줄 <바로 밑> (2026-09-02 「센터 합계를 각 그룹 밑으로 이동,
           그룹핑 맨 아래가 아니고」). 값은 블록을 다 그려야 나오므로 여기 위치만 기억해 두고 끝에서 끼워 넣는다
           — 센터(csub)·입고장(isub) 소계와 같은 요령. 세 소계가 모두 <제 블록 맨 앞>에 서게 된다. */
      var _gMark=h.length;

      var _cCnt={}; zs.forEach(function(zn){ var c=d2CenterOf(zn); _cCnt[c]=(_cCnt[c]||0)+1; });
      var _cMulti=Object.keys(_cCnt).length>1;
      var _cCur=null, _cZs=[], _cMark=0;
      /* ★센터 합계 줄은 블록 <맨 앞> (2026-09-02 「표시를 센터별에 앞으로」) — 출고장 소계가 블록 위에 있는 것과 같은 자리.
           합계는 블록을 다 그려야 나오므로 블록 시작 위치(_cMark = 그때의 h 길이)를 기억해 뒀다가 flush 때 그 자리에 끼워 넣는다.
           줄을 그리는 h+= 는 손대지 않는다. 가로표(_cFlushM)·엑셀 2곳·데시보드2 도 같은 요령 — 한쪽만 고치면 화면끼리 어긋난다. */
      function _cFlush(){
        if(_cCur!==null && _cMulti && _cCnt[_cCur]>1){
          var _dS=0,_jS=0; _cZs.forEach(function(zn){ var t=ag.zones[zn].tot||0; if(/\s직송$/.test(zn)) _jS+=t; else _dS+=t; });
          var _row='<tr class="csub"><td>'+d2Esc(_cCur)+' 합계'+d2BdxLabel(_dS,_jS)+'</td><td colspan="9"></td>'+slotTotalCells(_cZs)+'</tr>';
          h=h.slice(0,_cMark)+_row+h.slice(_cMark);
        }
        _cZs=[];
      }
      /* ★입고장 소계(isub) — 센터 아래 한 단계 (2026-09-02 「예처럼 오산 5 (배송 7 직송 1)」).
           같은 입고장의 배송+직송을 묶어 그 입고장 블록 <맨 앞>에 넣는다(센터 합계와 같은 요령).
           ⚠줄이 하나뿐인 입고장(김해 1 직송처럼 직송만·배송만)은 만들지 않는다 — 그 줄이 곧 소계라 중복이다.
           ⚠_cFlush 보다 _iFlush 를 <먼저> 불러야 한다 — 나중에 부르면 입고장 소계가 다음 센터 영역으로 넘어간다. */
      /* ★센터 안에 입고장이 <2가지 이상>일 때만 만든다 (2026-09-02 「하나만 있을 시 하나는 제외」) —
           왜관·광주처럼 입고장이 하나뿐인 센터는 입고장 소계 = 센터 합계라 같은 줄이 두 번 나온다.
           _cIG[센터] = 그 센터의 입고장 가짓수. */
      var _iCnt={}, _cIG={};
      zs.forEach(function(zn){ var k=d2InwhKey(zn); if(_iCnt[k]==null){ _iCnt[k]=0; var _c0=d2CenterOf(zn); _cIG[_c0]=(_cIG[_c0]||0)+1; } _iCnt[k]++; });
      var _iCur=null, _iZs=[], _iMark=0;
      function _iFlush(){
        if(_iCur!==null && _iCnt[_iCur]>1 && _cIG[d2CenterOf(_iZs[0])]>1){
          var _dS=0,_jS=0; _iZs.forEach(function(zn){ var t=ag.zones[zn].tot||0; if(/\s직송$/.test(zn)) _jS+=t; else _dS+=t; });
          var _row='<tr class="isub"><td>'+d2Esc(d2ZoneBase(_iZs[0]))+d2BdxLabel(_dS,_jS)+'</td><td colspan="9"></td>'+slotTotalCells(_iZs)+'</tr>';
          h=h.slice(0,_iMark)+_row+h.slice(_iMark);
        }
        _iZs=[];
      }
      if(!gColl){
        zs.forEach(function(zn){
          var _zc=d2CenterOf(zn), _zi=d2InwhKey(zn);
          if(_iCur!==null && _zi!==_iCur) _iFlush();
          if(_cCur!==null && _zc!==_cCur) _cFlush();
          if(!_cZs.length) _cMark=h.length;
          if(!_iZs.length) _iMark=h.length;
          _cCur=_zc; _cZs.push(zn); _iCur=_zi; _iZs.push(zn);
          var z=ag.zones[zn];
          var keys=Object.keys(z.rows).sort(function(a,b){
            var A=z.rows[a],B=z.rows[b];
            return A.biz.localeCompare(B.biz,'ko')||A.name.localeCompare(B.name,'ko');
          });
          var dels=(ag.histOn && z.delRows) ? z.delRows.slice().sort(function(a,b){ return (a.biz||'').localeCompare(b.biz||'','ko')||(a.name||'').localeCompare(b.name||'','ko'); }) : [];
          var coll=!!D2_COLL[zn];
          var dl=dlvLabel(z);
          var bodyRows=coll?0:(keys.length+dels.length);   // 소계 아래 표시 행 수
          var _jkC=/\s직송$/.test(zn)?' jikz':'';   // 직송 낱알 = 빨간 글씨(2026-08-30)
          /* 표시 = 「평택 1 배송 / 평택 1 직송」 + 센터별 바탕색 (2026-09-02) — data-z(키)·🗑 data-* 는 종전 그대로.
               사업장 보기(D2_UNIT='사업장')처럼 물류센터 낱알이 아니면 d2ZoneLabHtml 이 종전 표기+단위로 돌아간다. */
          var _zBg=d2CtrBg(zn);
          var zoneCell='<td class="zone'+_jkC+(d2MngIsSel(zn, (blockDate||from||''))?' zsel':'')+'" rowspan="'+(1+bodyRows)+'" data-z="'+d2Esc(zn)+'" '
            +'data-cd="'+d2Esc(z.dcCd||'')+'" data-iw="'+d2Esc(z.inwh||'')+'" data-dt="'+d2Esc(blockDate||from||'')+'" data-dlv="'+d2Esc(Object.keys(z.dlv||{}).sort().join(','))+'" '
            +(_zBg?('style="background:'+_zBg+'" '):'')
            +'onclick="if(event.target&&event.target.closest&&event.target.closest(\'.z-chk\')) return; d2ToggleZone(this.getAttribute(\'data-z\'))" title="'+d2Esc(zn)+' — 클릭하여 접기/펼치기">'
            +(z.dcCd?('<input type="checkbox" class="z-chk" title="출고자료변경 할 출고장 고르기 (하나만)" onclick="event.stopPropagation(); d2MngChk(this)"'+(d2MngIsSel(zn, (blockDate||from||''))?' checked':'')+'>'):'')
            +'<span class="zcaret">'+(coll?'▶':'▼')+'</span>'+d2ZoneLabHtml(zn, D2_UNIT)
            /* ★낱알에도 수량 (2026-09-02 「낱개에도 숫자」) — 합계 줄이 이름 옆에 (배송 X · 직송 Y) 를
                 보여 주는 것과 같은 자리. 값은 그 출고장 합계(z.tot)로, 오른쪽 차수 칸을 안 훑어도 읽힌다. */
            +'<span class="z-qty">'+d2Num(z.tot||0)+'</span>'
            +(z.dcCd?'<span class="z-dc">('+d2Esc(z.dcCd)+')</span>':'')
            +((D2_VIEW==='zone' && z.dcCd && !/\s직송$/.test(zn))?'<span class="z-del" title="이 출고장의 해당 출고일자 출고분을 삭제(이력 보존)" data-dt="'+d2Esc(blockDate||from||'')+'" data-cd="'+d2Esc(z.dcCd||'')+'" data-iw="'+d2Esc(z.inwh||'')+'" data-zn="'+d2Esc(zn)+'" onclick="event.stopPropagation(); d2DelZoneFromGrid(this)">🗑️</span>':'')
            +(dl?'<span class="z-dlv">('+d2Esc(dl)+')</span>':'')
            +'</td>';
          // 출고장 소계(블록 상단) + 차수별 소계
          h+='<tr class="sub">'+zoneCell+'<td></td><td></td><td></td><td></td><td></td><td></td><td class="txt-l" colspan="3" data-z="'+d2Esc(zn)+'" '
            +'onclick="d2ToggleZone(this.getAttribute(\'data-z\'))" style="cursor:pointer" title="클릭하여 접기/펼치기">소계 '
            +'<span style="color:#9aa7b3">(품목 '+keys.length+'종'+(coll?' — 접힘':'')+')</span>'
            +'</td>'+zoneHeadCells(zn)+'</tr>';
          if(!coll){
            keys.forEach(function(k,ix){
              var r=z.rows[k];
              // 사업장별 뷰: 중복이던 '사업장' 칸을 '출고장' 화살표 콤보박스로 교체(원래 어느 출고장에서 나갔나, 2026-07-24)
              /* 출고장별 뷰에서만 「통상 출고장과 다름」 배지를 붙인다(2026-09-16) — 사업장별 뷰의 그 칸은 출고장 콤보라 뜻이 겹친다 */
              var bizCell=(D2_VIEW==='biz')?d2DistCell(r.ozones,'출고장'):(d2Esc(r.biz)+d2ZoneOddBadge(r.bizCode, zn));
              h+='<tr class="item'+(r.isNew?' r-new':'')+(itemRowChanged(zn,k)?' r-diff':'')+'"><td>'+(ix+1)+'</td>'
                + d2SafeCell(r.code)        /* 적정재고 (2026-10-02) — 현재고 앞 */
                + d2StockCell(r.code,'q')
                + d2HqSafeCell(r.code) + d2HqStockCell(r.code)   /* 본사적정 · 본사재고 (2026-12-17) */
                + d2MatchCell(r)
                +'<td class="txt-l">'+bizCell+'</td>'
                + d2CodeTd(r.code)
                +'<td class="txt-l">'+d2Esc(r.name)+'</td>'
                + itemRowCells(zn, k)
                +'</tr>';
            });
            // 이번에 빠진(삭제) 품목 — 회색+취소선. 차수 열에서 삭제 시점 표기
            dels.forEach(function(r){
              var rk=delRk(r);
              /* 「정산 0」 은 지운 줄이 아니다 — 취소선 없이 주황 · 배지 「정산 0」 (2026-11-24) */
              var _s0=!!r.settle0;
              var _bdg=_s0 ? ' <span class="hist-badge s0" title="발주현황표에는 발주 '+d2Num(r.ordQty||0)+' 이(가) 그대로 있습니다 — 그날 정산서에서 이 품목 짝을 못 찾아 출고(정산수량)가 0 입니다.&#10;정산서 누락 조회(매출 관리)에서 원인을 볼 수 있습니다.">정산 0</span>'
                           : ' <span class="hist-badge del">삭제</span>';
              h+='<tr class="item '+(_s0?'r-s0':'r-del')+'"><td>–</td>'
                + d2SafeCell(r.code)        /* 적정재고 (2026-10-02) — 현재고 앞 */
                + d2StockCell(r.code,'q')
                + d2HqSafeCell(r.code) + d2HqStockCell(r.code)   /* 본사적정 · 본사재고 (2026-12-17) */
                + d2MatchCell(r)
                +'<td class="txt-l">'+((D2_VIEW==='biz')?d2DistCell(r.ozones,'출고장'):d2Esc(r.biz))+'</td>'
                + d2CodeTd(r.code)
                +'<td class="txt-l">'+d2Esc(r.name)+_bdg+'</td>'
                + itemRowCells(zn, rk)
                +'</tr>';
            });
          }
        });
      }
      _iFlush(); _iCur=null;   // 마지막 입고장 소계 — ★센터보다 먼저
      _cFlush(); _cCur=null;   // 마지막 센터 소계(그룹이 안 접혔을 때만 의미 있음)
      // 물류센터 합계 행 (데시보드1 lsub 형태: "광주물류센터 합계") — 상대 슬롯별 합계
      var _gdS=0,_gjS=0; zs.forEach(function(zn){ var t=ag.zones[zn].tot||0; if(/\s직송$/.test(zn)) _gjS+=t; else _gdS+=t; });
      /* ★맨 아래가 아니라 <그룹 머리줄 바로 밑>(_gMark)에 끼운다 (2026-09-02) —
           csub/isub 는 이미 각자 블록 앞에 들어가 있고, 그 삽입은 전부 _gMark 뒤에서 일어나므로 자리가 안 어긋난다. */
      var _gRow='<tr class="gsub"><td>'+d2Esc(g)+' 합계'+d2BdxLabel(_gdS,_gjS)+'</td><td colspan="9"></td>'
        + slotTotalCells(zs)+'</tr>';
      h=h.slice(0,_gMark)+_gRow+h.slice(_gMark);
    });
    h+='</tbody>';
    if(!zonesWithItems.length){
      h='<tbody><tr><td><div class="d2-empty">표시할 출고 데이터가 없습니다. 출고일자를 선택 후 <b>조회</b>하세요.</div></td></tr></tbody>';
    }
    return h;
  }

  // 기간(날짜별) 모드용 — 배치이력(D2_HISTALL)에서 출고장별 '현재 vs 직전' 변경 집계 (모든 날짜 합산)
  /* ★「이동·전환」 탐지 (2026-09-16, 사용자 「기본으로 늘 보이게」) — 종전엔 비교가 **같은 출고장 안**에 갇혀
       사업장·품목이 평택1 → 김해3 으로 옮겨가면 「평택1 삭제 1 · 김해3 신규 1」로 흩어졌다(오배송이 나는 바로 그 자리).
       ⇒ 같은 날짜 안에서 <한 출고장에서 사라진 키(사업장|품목)> 와 <다른 출고장에 나타난 같은 키> 를 짝지어 「이동」으로 묶는다.
          출고장 이름이 「 직송」 꼬리만 다르면(평택1 ↔ 평택1 직송) 「전환」(배송↔직송).
       · 짝지은 것은 삭제·신규에서 빼고 mvOut/mvIn 으로 센다 — 같은 건을 두 번 세지 않게.
       · 받는 쪽 출고장이 **처음 올라온 배치**(직전 없음)여도 짝은 맺는다 — 새 출고장으로 옮겨 간 것이 가장 위험한 경우라서.
         (종전 규칙대로 그런 출고장의 나머지 줄은 「신규」로 세지 않는다 — 전부 신규가 되어 뜻이 없다.)
       · 반환 꼴이 바뀌었다 : { zones:{출고장:{nw,up,dn,dl,mvOut,mvIn}}, moves:[{date,biz,item,from,to,kind,qty}] }
         부르는 곳은 d2RenderTicker 두 갈래뿐(d2TickerItems 로 모았다). */
  function d2ChangeFromHist(){
    var byDate={}, LBL={};   // LBL[rk] = 표시용 사업장·품목 이름
    (D2_HISTALL||[]).forEach(function(r){
      var d=r.date||D2_TODAY, zn=r.zone||'미배정', bk=(''+(r.uploadDttm||'')).slice(0,16); if(!bk) return;
      var dz=byDate[d]||(byDate[d]={});
      var z=dz[zn]||(dz[zn]={set:{}, list:[], HQ:{}});
      if(!z.set[bk]){ z.set[bk]=1; z.list.push(bk); }
      var ik=(r.code?r.code:('NM:'+r.item)); var rk=(r.biz||'')+'|'+ik;
      if(!LBL[rk]) LBL[rk]={biz:(r.biz||''), item:(r.item||r.code||'')};
      (z.HQ[rk]||(z.HQ[rk]={}))[bk]=(z.HQ[rk][bk]||0)+(+r.qty||0);
    });
    var zoneAgg={}, moves=[];
    function agg(zn){ return zoneAgg[zn]||(zoneAgg[zn]={nw:0,up:0,dn:0,dl:0,mvOut:0,mvIn:0}); }
    function base(zn){ return (''+zn).replace(/\s직송$/,''); }
    Object.keys(byDate).forEach(function(d){
      var dz=byDate[d], gone={}, came={};   // gone[rk]=사라진 출고장 · came[rk]=[{zn,qty}] 나타난 출고장들
      Object.keys(dz).forEach(function(zn){
        var z=dz[zn]; z.list.sort();
        var cur=z.list[z.list.length-1], prv=(z.list.length>=2)?z.list[z.list.length-2]:null;
        Object.keys(z.HQ).forEach(function(rk){
          var c=z.HQ[rk][cur], p=prv?z.HQ[rk][prv]:null;
          if(c!=null && p==null) (came[rk]||(came[rk]=[])).push({zn:zn, qty:c});
          else if(c==null && p!=null) gone[rk]=zn;
        });
      });
      var paired={};   // rk|출고장 → 1 : 아래 신규/삭제 집계에서 뺀다
      Object.keys(gone).forEach(function(rk){
        var from=gone[rk], cands=(came[rk]||[]).filter(function(x){ return x.zn!==from; });
        if(!cands.length) return;
        var to=cands[0], kind=(base(from)===base(to.zn))?'전환':'이동';
        moves.push({date:d, biz:LBL[rk].biz, item:LBL[rk].item, from:from, to:to.zn, kind:kind, qty:to.qty});
        agg(from).mvOut++; agg(to.zn).mvIn++;
        paired[rk+'|'+from]=1; paired[rk+'|'+to.zn]=1;
      });
      // 종전 집계(신규/증가/감소/삭제) — 직전 배치가 있는 출고장만, 짝지은 것은 뺀다
      Object.keys(dz).forEach(function(zn){
        var z=dz[zn]; if(z.list.length<2) return;   // 직전 배치 없으면 비교 불가
        var cur=z.list[z.list.length-1], prv=z.list[z.list.length-2], a=agg(zn);
        Object.keys(z.HQ).forEach(function(rk){
          if(paired[rk+'|'+zn]) return;
          var c=z.HQ[rk][cur], p=z.HQ[rk][prv];
          if(c!=null && p==null) a.nw++;
          else if(c==null && p!=null) a.dl++;
          else if(c!=null && p!=null){ if(c>p) a.up++; else if(c<p) a.dn++; }
        });
      });
    });
    return { zones:zoneAgg, moves:moves };
  }

  // 변경 알림 항목 만들기 — 이동·전환이 맨 앞(가장 위험한 것부터), 그 뒤 출고장별 요약. d2RenderTicker 의 두 갈래가 같이 쓴다.
  //   이동 항목의 data-zone = 옮겨 간 출고장 → 클릭하면 그리로 간다(직전에 있던 곳은 title 에).
  function d2TickerItems(res){
    var items=[], _za=(res&&res.zones)||{}, mv=(res&&res.moves)||[], MAXMV=8;
    mv.slice(0,MAXMV).forEach(function(m){
      var lab=(m.kind==='전환')?'🔁 전환':'🚚 이동';
      items.push('<span class="tk-item tk-mv" data-zone="'+d2Esc(m.to)+'" title="'+d2Esc(m.date)+' · 직전 배치에서는 「'+d2Esc(m.from)+'」에 있던 건입니다 — 클릭하면 옮겨 간 출고장으로 이동">'
        + lab+' '+d2Esc(m.biz)+' · '+d2Esc(m.item)+' : '+d2Esc(m.from)+' → <b>'+d2Esc(m.to)+'</b> ('+d2Num(m.qty)+')</span>');
    });
    if(mv.length>MAXMV) items.push('<span class="tk-item tk-mv">… 이동·전환 외 '+(mv.length-MAXMV)+'건</span>');
    Object.keys(_za).sort(function(a,b){ return a.localeCompare(b,'ko'); }).forEach(function(zn){
      var c=_za[zn]; if(c.nw+c.up+c.dn+c.dl+c.mvOut+c.mvIn===0) return;
      var parts=[];
      if(c.mvIn)  parts.push('<span class="tk-mv">←이동 '+c.mvIn+'</span>');
      if(c.mvOut) parts.push('<span class="tk-mv">이동→ '+c.mvOut+'</span>');
      if(c.nw) parts.push('<span class="tk-new">신규 '+c.nw+'</span>');
      if(c.up) parts.push('<span class="tk-up">▲증가 '+c.up+'</span>');
      if(c.dn) parts.push('<span class="tk-dn">▼감소 '+c.dn+'</span>');
      if(c.dl) parts.push('<span class="tk-del">삭제 '+c.dl+'</span>');
      items.push('<span class="tk-item" data-zone="'+d2Esc(zn)+'" title="클릭하면 해당 출고장으로 이동"><span class="z">'+d2Esc(zn)+'</span> '+parts.join(' · ')+'</span>');
    });
    return items;
  }

  // 출고장 변경 알림 — iframe(부모 셸) 안이면 부모의 독립 하단 바로 postMessage, 단독 실행이면 자체 바 렌더.
  function d2RenderTicker(ag){
    // 1) 변경요약 계산(신규/증감/삭제, 출고장별)
    var items=[], hide;
    if(ag.histOn){
      hide=false;
      // ★ 하단바 증감도 그리드 셀·행강조와 '동일 소스'(D2_HISTALL 배치 매트릭스)로 산출.
      //   과거엔 D2_PREV(z.rows.prevQty)로 계산 → '직전' 정의가 그리드(selectShipoutHistAll: UPLOAD_DTTM 슬롯, 출고장=DC+INWH)와
      //   달라(selectShipoutPrev: ACTION_YN='N'+MAX(JOB_SEQ) per DC_CD) 재생성 출고장에서 유령 ▲증가가 발생했음.
      //   d2ChangeFromHist()는 그리드 슬롯0(현재) vs 슬롯1(직전)과 완전히 같은 배치·같은 키(사업장|품목코드)로 비교하므로 셀과 항상 일치.
      items = (D2_HISTALL && D2_HISTALL.length) ? d2TickerItems(d2ChangeFromHist()) : [];   // 이동·전환 + 출고장별 요약
      if(!items.length) items.push('<span class="tk-item">✓ 직전 업로드 대비 변경 없음</span>');
    } else if(D2_DATA && D2_DATA.length){
      // 기간(날짜별) 모드 — 데이터만 있으면 무조건 알림 표시. 배치이력 있으면 변경요약, 없으면 기간 요약.
      hide=false;
      if(D2_HISTALL && D2_HISTALL.length){
        items = d2TickerItems(d2ChangeFromHist());   // 이동·전환 + 출고장별 요약(단일 모드와 같은 함수)
      }
      if(!items.length){   // 변경 없음(또는 이력 없음) → 기간 요약이라도 표시
        var _nd={}, _zs={}, _q=0;
        D2_DATA.forEach(function(r){ _nd[r.date]=1; if(r.zone)_zs[r.zone]=1; _q+=(+r.qty||0); });
        var _ff=(document.getElementById('d2DateFrom')||{}).value||'', _tt=(document.getElementById('d2DateTo')||{}).value||'';
        items.push('<span class="tk-item">📅 기간 '+d2Esc(_ff||'~')+' ~ '+d2Esc(_tt||'~')+' · 출고 '+Object.keys(_nd).length+'일 · 출고장 '+Object.keys(_zs).length+'곳 · '+d2Num(_q)+' BOX <span class="tk-new">· 직전 대비 변경 없음</span></span>');
      }
    } else { hide=true; }
    var trackHtml = hide ? '' : ('<span class="tk-spacer"></span>'+items.join('<span class="tk-sep">|</span>'));

    // 2) iframe(부모 셸) 안이면 → 부모 독립 하단 바로 전송(자체 바는 숨김)
    if(window.self !== window.top){
      try{ window.parent.postMessage({type:'konetAsq', hide:hide, html:trackHtml}, '*'); }catch(e){}
      var tkL=document.getElementById('d2Ticker'); if(tkL) tkL.style.display='none';
      document.body.classList.remove('d2-asqbar-on');
      return;
    }

    // 3) 단독 실행(직접 접근) → 자체 하단 바 렌더
    var tk=document.getElementById('d2Ticker'), track=document.getElementById('d2TickerTrack');
    if(!tk||!track) return;
    if(hide){ tk.style.display='none'; track.innerHTML=''; document.body.classList.remove('d2-asqbar-on'); return; }
    track.innerHTML=trackHtml;
    tk.style.display='flex';
    document.body.classList.add('d2-asqbar-on');
    var dur=Math.max(20, Math.round(track.scrollWidth/90));
    track.style.animationDuration=dur+'s';
    track.style.animationPlayState = window._d2TkOff ? 'paused' : 'running';
    track.style.opacity = window._d2TkOff ? '0.35' : '1';
  }
  // 자체 바 멈춤/재생(단독 실행 시)
  function d2TickerToggle(){
    var track=document.getElementById('d2TickerTrack'), btn=document.getElementById('d2TickerToggle');
    if(!track) return;
    window._d2TkOff = !window._d2TkOff;
    track.style.animationPlayState = window._d2TkOff ? 'paused' : 'running';
    track.style.opacity = window._d2TkOff ? '0.35' : '1';
    if(btn) btn.textContent = window._d2TkOff ? '켜기' : '끄기';
  }

  // 알림 항목 클릭 → 해당 출고장으로 이동(그룹/출고장 펼치기 + 스크롤 + 하이라이트)
  function d2GotoZone(zn){
    if(!zn) return;
    var ag=d2Aggregate();
    var g=(ag.zones[zn] && ag.zones[zn].dc) || zn;
    if(D2_GCOLL[g]) delete D2_GCOLL[g];   // 그룹 펼치기
    if(D2_COLL[zn]) delete D2_COLL[zn];   // 출고장 펼치기
    d2Render();
    var cells=document.querySelectorAll('.d2-scroll [data-z]'), el=null;
    for(var i=0;i<cells.length;i++){ if(cells[i].getAttribute('data-z')===zn){ el=cells[i]; break; } }
    if(!el) return;
    if(el.scrollIntoView) el.scrollIntoView({behavior:'smooth', block:'center'});
    var orig=el.style.background;   // 노란 플래시
    el.style.transition='background .3s'; el.style.background='#fff3b0';
    setTimeout(function(){ el.style.background=orig||''; }, 1500);
  }
  // 부모 셸 바에서 온 요청 수신 — 이동(konetAsqGoto) / 새로고침(konetAsqRefresh)
  window.addEventListener('message', function(e){
    var d=e.data; if(!d) return;
    if(d.type==='konetAsqGoto'){ d2GotoZone(d.zone); return; }
    if(d.type==='konetAsqRefresh'){ d2Load(); return; }   // 현재 조회일자로 재조회 → 새 요약 postMessage
  });
  // 단독 실행(직접 접근) 시 자체 바 클릭 → 이동
  (function(){
    var tk=document.getElementById('d2Ticker');
    if(tk) tk.addEventListener('click', function(e){
      var it=e.target.closest ? e.target.closest('.tk-item[data-zone]') : null;
      if(it) d2GotoZone(it.getAttribute('data-zone'));
    });
  })();

  // 그리드 행 선택 표시(한 줄만) — #d2Tbl 은 재렌더에도 유지되므로 위임 리스너 1회 부착
  (function(){
    var tb=document.getElementById('d2Tbl');
    if(!tb) return;
    tb.addEventListener('click', function(e){
      var tr=e.target.closest ? e.target.closest('tr.item') : null;
      if(!tr) return;
      var prev=tb.querySelector('tr.item.d2-sel');
      if(prev===tr){ tr.classList.remove('d2-sel'); return; }   // 같은 행 재클릭 = 선택 해제
      if(prev) prev.classList.remove('d2-sel');
      tr.classList.add('d2-sel');
    });
  })();

  // 초기(로그인/진입): 항상 **내일(현재일+1)** 로 시작 — 납기는 다음 날 나갈 것을 보는 화면이다(사용자 2026-09-07).
  //   이전 날짜는 기억하지 않는다. [당일] 단추는 그대로 오늘이다. (두 대시보드 동시 사용 중엔 storage 이벤트로 실시간 동기화)
  (function(){
    document.getElementById('d2DateFrom').value=D2_TOMORROW;
    document.getElementById('d2DateTo').value=D2_TOMORROW;
    d2Load();
  })();
</script>
</body>
</html>
