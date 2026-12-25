<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<%-- 알림·확인은 프로젝트 공통 표준(ui-message.js) — Swal 신규 사용 금지 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-popdrag.js?v=20260910b"></script>   <%-- 팝업 끌어 옮기기 — 실사 시점 창 (2026-11-23) --%>
<%-- 상품 사진 «보기» (2026-12-24 「여기서도 사진 있으면 구현해줘」) — 상품코드 칸의 작은 그림 · 누르면 크게. 넣기·지우기는 상품코드 등록에서만 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/prod-photo-view.js?v=20261225a"></script>
<title>재고 일괄조정</title>
<%-- 재고 일괄조정 (2026-08-19 신설)
     기존화면(거래처 시스템)의 [리스트조회] + [수정저장] 을 우리 구조로 옮긴 것.

     ★재고의 주인은 수불원장(TBL_STOCK_LEDGER) 하나다.
       수정값으로 덮어쓰지 않고 **차이만큼 조정행(IO_GB='A')** 을 더한다.
       덮어쓰면 과거 이력이 사라지고, 같은 날 두 번 저장하면 값이 겹쳐 어긋난다.
     ★매입등록(단가 0)으로 맞추지 않는다 — 이동평균 분모에 들어가 재고금액이 낮아진다.
       조정행은 단가를 안 넣어 그 문제가 없다.
     ★BOX/EA 는 화면 표기일 뿐이다. 원장에는 EA 로 환산해 담는다(EA = BOX × 입수수량 + EA).
     ★창고는 아직 나누지 않는다 — 원장에 창고 칸이 없다. 드롭다운은 자리만 잡아 둔다. --%>
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; height:100%; overflow:hidden; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  /* ★[2026-08-19 요청 「상단을 조금 줄이고 조정이력을 위로 확대」] 위쪽 여백·조회줄 패딩을 한 단계씩 줄였다 */
  .wrap{ padding:4px 11px 8px; height:100%; display:flex; flex-direction:column; min-height:0; }

  .bar{ display:flex; flex-wrap:wrap; align-items:center; gap:4px 8px; padding:5px 10px;
        background:#fff; border:1px solid var(--bd); border-radius:8px; margin-bottom:6px; }
  .bar label{ font-size:13px; color:#48606f; font-weight:600; }
  .bar select, .bar input[type=text], .bar input[type=date]{
        height:30px; border:1px solid #cbd5e1; border-radius:5px; padding:0 8px; font-size:13px;
        font-family:inherit; }
  .bar .sp{ flex:1; }

  .btn{ height:30px; border:1px solid var(--teal); background:var(--teal); color:#fff;
        border-radius:5px; padding:0 14px; font-size:13px; font-weight:700; cursor:pointer; }
  .btn.ghost{ background:#fff; color:var(--teal); }
  .btn.warn{ background:#fff; color:#b23b3b; border-color:#b23b3b; }
  .btn[disabled]{ background:#b9c8d2; border-color:#b9c8d2; color:#fff; cursor:not-allowed; }

  /* 목록이 남는 공간을 전부 쓰고, 넘치면 이 안에서만 스크롤된다(머리글은 sticky).
     ★flex-basis 를 0 으로 두어야 아래 [사유줄]·[이력]이 커져도 목록이 밀리지 않는다. */
  .grid{ flex:1 1 0; min-height:0; overflow:auto; background:#fff; border:1px solid var(--bd); border-radius:8px; }
  .foot, .hist{ flex:0 0 auto; }
  /* ★목록 ↔ 조정 이력 높이 막대 (2026-11-18 사용자 「막대 표시로 줄이고 늘리고 기능」) — 목록 표 바로 밑.
     목록은 «남는 높이 전부»(flex:1)라 막대는 아래 [조정 이력] 표의 높이를 거꾸로 바꾼다 : 아래로 끌면 이력이 줄고 목록이 그만큼 는다.
     모양은 판매·매입 등록의 공용 막대(ui-gridgrip.js .kgg)와 같다. 그 파일을 안 쓴 까닭 = 그쪽은 «잡은 표의 높이»를 늘리는 한 방향뿐이다. */
  .agrip{ flex:0 0 auto; position:relative; height:16px; margin-top:3px; display:flex; align-items:center; justify-content:center;
          cursor:ns-resize; user-select:none; border-radius:6px; background:#f3f6f8; }
  .agrip:hover, .agrip.on{ background:#dff0eb; }
  .agrip i{ display:block; width:64px; height:4px; border-radius:2px; background:#b9c6d2; pointer-events:none; }
  .agrip:hover i, .agrip.on i{ background:#137a6c; }
  .agrip .bt{ position:absolute; right:4px; top:0; display:flex; gap:4px; }
  .agrip .bt b{ height:16px; line-height:14px; padding:0 7px; font-size:11px; font-weight:700; color:#37475a; background:#fff;
                border:1px solid #cfd8e3; border-radius:4px; cursor:pointer; white-space:nowrap; }
  .agrip .bt b:hover{ border-color:#137a6c; color:#137a6c; }
  table{ width:100%; min-width:1240px; border-collapse:collapse; font-size:13px; }
  thead th{ position:sticky; top:0; z-index:2; background:#eef2f5; border-bottom:1px solid #c8d4dd;
            padding:7px 8px; font-weight:700; color:#3a4a53; white-space:nowrap; }
  tbody td{ border-bottom:1px solid #eef1f4; padding:5px 8px; white-space:nowrap; }
  tbody tr:hover{ background:#f7fbfa; }
  td.r, th.r{ text-align:right; }
  /* 상품코드 칸의 상품 사진 (2026-12-24) — 사진이 있는 줄만 [작은 그림 | 코드] 를 나란히. 없는 줄은 종전 그대로(.ppc 는 그냥 상자) */
  .ppc:has(> .ppv-th){ display:inline-flex; align-items:center; vertical-align:middle; }
  .ppc > .ppv-th{ flex:0 0 auto; margin:0 5px 0 0; }
  td.c, th.c{ text-align:center; }
  .dim{ color:#9aa8b2; }
  .neg{ color:#b23b3b; font-weight:700; }          /* 음수 재고 = 입고 누락 신호 */

  input.ed{ width:78px; height:26px; border:1px solid #cbd5e1; border-radius:4px;
            padding:0 6px; font-size:13px; text-align:right; font-family:inherit; }
  input.ed:focus{ outline:none; border-color:var(--teal); }
  /* ★입수수량 1 인 줄의 수정EA 칸은 잠근다 (2026-11-22 사용자 「입수 1이면 EA 칸 잠그게」) — 입수 1 이면 현재고가 전부 BOX 칸에 들어 있어
     EA 칸에 치면 BOX 칸 값과 더해진다(40 이 든 줄의 EA 칸에 60 → 100. 운영 이력 4003071185 : 51 + 600 = 651). */
  input.ed.lk{ background:#eef1f4; color:#9aa8b2; border-color:#dde3e9; cursor:not-allowed; }
  input.ed.lk:focus{ border-color:#dde3e9; }
  tr.chg{ background:#fff8e8; }                     /* 고친 줄 */
  /* ★고른 줄 (2026-11-22 사용자 「선택코드 조정이력 추가」) — 위 목록에서 줄을 누르면 그 상품이 «고른 코드»가 되고 아래 [조정 이력]이 그 코드 것만 보인다.
     고친 줄(노랑)·중지 줄(빨강) 바탕은 그대로 두고 왼쪽 청록 띠 + 코드 칸 옅은 청록으로만 알린다 */
  /* ★줄 전체 (2026-11-23 사용자 「상단 선택표시 상품코드만 표시되는데 해당 줄 전체 선택표시 되게」) — 종전엔 코드 칸만 칠했다. 줄 전체를 옅은 청록 + 위아래 선, 맨 앞 칸에 청록 띠.
     중지 줄의 빨간 글자는 그대로(글자색은 안 건드린다). 고친 줄(노랑)은 고른 동안만 청록으로 덮이고 다른 줄을 고르면 돌아온다 */
  #body tr.pick, #body tr.pick:hover{ background:#dcf0ea; }
  #body tr.pick > td{ background:#dcf0ea; box-shadow:inset 0 1px 0 #7fbfae, inset 0 -1px 0 #7fbfae; }
  #body tr.pick > td:first-child{ box-shadow:inset 4px 0 0 var(--teal), inset 0 1px 0 #7fbfae, inset 0 -1px 0 #7fbfae; }
  /* 고른 코드 이력 탭 (2026-11-23 「해당 조정코드이력 탭 별도 추가」) — 줄을 고르면 나타난다. 코드 · 상품명(줄임) · ✕(고르기 풀기) */
  .htab .tb{ white-space:nowrap; flex:none; }   /* 탭 글자가 두 줄로 꺾이지 않게 (2026-11-23) */
  .htab .tb.selt{ display:none; align-items:center; gap:5px; flex:0 1 auto; min-width:150px; max-width:340px; }
  .htab .tb.selt.has{ display:inline-flex; }
  .htab .tb.selt .nm{ font-weight:400; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; min-width:0; }
  .htab .tb.selt .x{ flex:none; width:18px; height:18px; line-height:16px; border-radius:50%; background:rgba(15,107,94,.12); font-weight:800; text-align:center; }
  .htab .tb.selt.on .x{ background:rgba(255,255,255,.28); }
  .htab .tb.selt .x:hover{ background:#b23b3b; color:#fff; }
  @keyframes seltFlash{ 0%{ box-shadow:0 0 0 0 rgba(19,122,108,.55); } 100%{ box-shadow:0 0 0 7px rgba(19,122,108,0); } }
  .htab .tb.selt.flash{ animation:seltFlash .9s ease-out 2; }
  #hSel{ display:none; align-items:center; gap:6px; height:26px; padding:0 4px 0 9px; border:1px solid var(--teal); border-radius:13px; background:#e6f4f0;
         color:#0f6b5e; font-size:12.5px; font-weight:700; white-space:nowrap; max-width:420px; }
  #hSel.on{ display:inline-flex; }
  #hSel .nm{ font-weight:400; color:#37475a; overflow:hidden; text-overflow:ellipsis; }
  #hSel button{ width:20px; height:20px; border:0; border-radius:50%; background:#fff; color:#0f6b5e; font-weight:800; cursor:pointer; line-height:18px; padding:0; }
  #hSel button:hover{ background:#137a6c; color:#fff; }
  tr.chg:hover{ background:#fff3d8; }
  /* ★[2026-08-19 요청] 상품코드등록과 같은 표시 — 거래중지 상품은 줄 전체 빨간색.
     ⚠chg(고친 줄)보다 뒤에 둔다 — 중지 표시가 누런 배경에 묻히면 안 된다. */
  tr.stopped, tr.stopped:hover, tr.stopped.chg{ background:#fff4f3; }
  /* ★!important — 음수(.neg) 등 칸에 박은 색을 이기고 줄 전체가 빨강이 되게(2026-08-19 재지적 「중지된 코드는 빨간색」) */
  tr.stopped td{ color:#c0392b !important; }
  /* 서브 배지·주코드 링크·마스터 상품명 — 상품코드등록(prodcd.jsp)과 같은 모양 */
  .subbdg{ display:inline-block; padding:0 5px; border-radius:8px; background:#fdecea; color:#c0392b;
           font-size:12px; font-weight:700; }
  /* 주코드 배지 — 상품코드등록과 같은 청록(2026-09-23) */
  .mainbdg{ display:inline-block; padding:0 5px; border-radius:8px; background:#e3f2ee; color:#0f6b5e;
            font-size:12px; font-weight:700; }
  /* ★[2026-08-19 확정 「여기서는 주코드 보여주는 것」] 주코드는 **표시 전용** —
     처음엔 링크(검색 이동 → 스크롤 이동)를 달았다가 액션 자체를 걷어냈다.
     이 화면은 재고를 고치는 곳이지 코드를 다루는 곳이 아니다 — 코드 정리는 상품코드등록에서.
     다시 달자는 얘기가 나오면 이 이력부터 확인할 것. */
  .subgo{ font-size:12.5px; color:#1f7a4d; font-weight:700; }
  .subgo.stop{ color:#c0392b; }              /* 주코드가 중지면 빨강 */
  .mstnm{ font-size:11.5px; color:#8a97a3; margin-bottom:2px; white-space:normal; }   /* 2026-10-01 — 마스터 이름이 위로 올라가 여백도 아래쪽으로 */
  .stopbdg{ display:inline-block; padding:0 5px; border-radius:8px; background:#eceff1; color:#546e7a;
            font-size:11px; font-weight:700; }
  .diff{ font-weight:800; }
  .diff.up{ color:#1f7a4b; }
  .diff.dn{ color:#b23b3b; }
  b.aft{ font-weight:800; color:#125a4e; } b.aft.neg{ color:#b23b3b; }   /* 조정 후 재고 (2026-11-19) */
  .afnow{ display:block; font-size:11px; color:#6b7a89; font-weight:600; white-space:nowrap; } .afnow b{ color:#125a4e; } .afnow b.neg{ color:#b23b3b; }   /* 지난 날짜 조정 — 지금 재고 예상 (2026-11-23) */
  #pastNote{ display:none; margin:0 8px 6px; padding:7px 12px; border:1px solid #e9c46a; border-radius:8px; background:#fff8e1; color:#5c4400; font-size:13px; line-height:1.65; }
  .daychip{ display:inline-block; margin-top:2px; height:19px; line-height:17px; padding:0 7px; border:1px solid #d9a441; border-radius:10px; background:#fff8e1; color:#7a5200; font-size:11px; font-weight:700; cursor:pointer; white-space:nowrap; }
  .daychip.set{ background:#7a5200; border-color:#7a5200; color:#fff; } .daychip:hover{ border-color:#7a5200; }   /* 그날 입출고 — 실사 시점 고르기 (2026-11-23) */
  #dayPop{ position:fixed; inset:0; background:rgba(15,23,32,.35); display:none; align-items:flex-start; justify-content:center; z-index:100000; padding-top:10vh; }
  #dayPop.on{ display:flex; } #dayPop .hd{ cursor:move; user-select:none; }   /* 끌어 옮기기 (2026-11-23) */
  #dayPop table{ width:100%; min-width:0; border-collapse:collapse; font-size:13px; } #dayPop th{ position:static; background:#f1f5f8; padding:5px 6px; border-bottom:1px solid #dbe2ea; font-weight:700; white-space:nowrap; }   /* 화면 표의 min-width:1240px 를 끊는다 */
  #dayPop td{ padding:5px 6px; border-bottom:1px solid #eef1f4; } #dayPop td.r{ text-align:right; font-variant-numeric:tabular-nums; } #dayPop tr.after td{ color:#9aa7b3; text-decoration:line-through; }
  #dayPop .seg{ display:inline-flex; border:1px solid #cbd5e1; border-radius:12px; overflow:hidden; } #dayPop .seg b{ padding:2px 9px; font-size:12px; cursor:pointer; color:#5a6b7a; font-weight:700; background:#fff; }
  #dayPop .seg b.on{ background:#137a6c; color:#fff; } #dayPop .seg b.on.af{ background:#b45309; }
  #pastNote.on{ display:block; } #pastNote b{ color:#8a5200; } #pastNote .btn{ height:24px; padding:0 10px; font-size:12px; margin-left:6px; vertical-align:1px; }

  .foot{ display:flex; align-items:center; gap:12px; padding:5px 10px; margin-top:6px;
         background:#fff; border:1px solid var(--bd); border-radius:8px; font-size:13px; }
  .foot b{ color:var(--teal); }
  /* ── 하단 조정 이력 ─────────────────────────────────────────── */
  .hist{ margin-top:6px; background:#fff; border:1px solid var(--bd); border-radius:8px;
         display:flex; flex-direction:column; min-height:0; }
  .hist.off .hgrid{ display:none; }
  /* ── 승인 요청 (2026-11-18) — 조정 이력과 같은 상자 모양. 대기가 없으면 표를 접어 자리를 안 먹는다 ── */
  #reqBox .hgrid{ height:25vh; min-height:0; max-height:none; }   /* 하단 두 탭 공통 높이 (2026-12-19 「하단은 공통으로 위로」 — 조정 이력과 같게) */
  /* [바꿈 2026-11-19 사용자 「이 상태에서 (높이 막대) 작동 안 함」] 종전 = 요청이 없으면 표를 숨겼다(display:none) → 탭으로 묶은 뒤로는 승인 요청 탭이 기본인데
     숨은 표라 높이 막대가 늘리고 줄일 대상이 없어 눌러도 아무 일이 없었다. ⇒ 비어 있어도 표를 보이고(머리줄 + 「승인 대기 중인 요청이 없습니다」 한 줄) 막대로 늘릴 수 있게 한다. */
  #reqBox.none .hgrid{ height:25vh; min-height:0; }
  #reqBody td.rq-empty{ text-align:center; color:#8a98a8; padding:14px 8px; }
  /* 내 요청 결과 띠 (2026-11-18 「요청한 직원에게도 승인/반려 결과 알림 표시」) — 승인·반려됐는데 아직 [확인했습니다] 안 한 내 요청 */
  #reqMine{ margin:0 8px 8px; border:1px solid #cfe3dc; background:#f3faf7; border-radius:8px; padding:7px 10px; font-size:13px; }
  #reqMine.rej{ border-color:#f0c9c9; background:#fff6f5; }
  #reqMine .rm-hd{ display:flex; align-items:center; gap:10px; margin-bottom:3px; }
  #reqMine .rm-hd b{ color:#0f6b5e; } #reqMine.rej .rm-hd b{ color:#a12b2b; }
  /* ★결과는 «표(그리드)» 로 — 상품 한 줄에 한 칸씩, 요청마다 번호·결과·처리 칸을 세로로 묶는다(rowspan). 내용이 많으면 이 상자 안에서 스크롤
     (2026-11-18 사용자 「어떤 상품이 반려 승인 됐는지 표시」 → 「내용이 많을 때는 복잡한 — 그리드 형태로 · 스크롤되게」. 처음 판은 글자를 한 줄로 늘어놓았다). */
  #reqMine .rm-grid{ max-height:min(26vh, 200px); overflow:auto; border:1px solid #d5e3dd; border-radius:6px; background:#fff; }
  #reqMine.rej .rm-grid{ border-color:#ecd2d2; }
  #reqMine .rm-grid table{ min-width:0; width:100%; font-size:12.5px; }
  #reqMine .rm-grid thead th{ background:#e6f2ee; padding:5px 8px; }
  #reqMine.rej .rm-grid thead th{ background:#f8e9e7; }
  #reqMine .rm-grid tbody td{ padding:4px 8px; border-right:1px solid #eef1f4; vertical-align:middle; }
  #reqMine .rm-grid tbody td.wr{ white-space:normal; min-width:120px; }
  #reqMine .rm-grid tr.rm-first td{ border-top:2px solid #cfdcd6; }
  #reqMine .rm-grid tbody tr:first-child td{ border-top:0; }
  #reqMine .rm-grid .st{ font-weight:800; white-space:nowrap; }
  #reqMine .rm-grid tr.A .st, #reqMine .rm-grid td.A .st{ color:#137a6c; }
  #reqMine .rm-grid td.R .st, #reqMine .rm-grid td.C .st{ color:#b23b3b; }
  #reqMine .rm-grid .why{ color:#b23b3b; font-weight:700; }
  #reqMine .rm-grid td.nm{ font-weight:700; text-align:left; white-space:normal; min-width:160px; }
  #reqBox .htab .tb.pend{ background:#b06a00; border-color:#b06a00; color:#fff; }
  #histBox .htab .tb.pend{ border-color:#b06a00; color:#8a5200; background:#fff6e5; }   /* 조정 이력을 보는 중에도 «승인 대기 있음»이 보이게 (2026-11-19 탭) */
  .rq-st{ display:inline-block; padding:1px 8px; border-radius:10px; font-size:11.5px; font-weight:800; white-space:nowrap; }
  .rq-st.P{ background:#fff3d6; color:#8a5a00; } .rq-st.A{ background:#e3f4ef; color:#0e6657; }
  .rq-st.R{ background:#fde8e8; color:#b23b3b; } .rq-st.C{ background:#eef1f4; color:#6b7a89; }
  /* ★승인 요청 표도 «상품이 보이는 그리드» (2026-11-18 사용자 「승인 입장도 이런 형태로 보여줘요」 — 요청한 직원의 「내 요청 결과」 표와 같은 꼴).
     요청마다 상품 한 줄씩(rq-h = 그 요청의 첫 줄 · rq-i = 나머지 상품 줄), 요청 칸(번호·상태·사유·요청·처리·작업)은 상품 수만큼 세로로 묶는다(rowspan).
     종전 = 요청 한 줄 + 줄을 눌러야 품목이 펼쳐졌다(rq-d) — 승인하는 사람이 무엇을 승인하는지 한 번 더 눌러야 보였다. */
  tr.rq-h > td{ border-top:2px solid #d3dee6; }
  #reqBody tr:first-child > td{ border-top:0; }
  tr.rq-h.P td, tr.rq-i.P td{ background:#fffdf5; }
  #reqBody td{ border-right:1px solid #eef1f4; vertical-align:middle; }
  #reqBody td.nm{ font-weight:700; text-align:left; white-space:normal; min-width:170px; }
  #reqBody td.wr{ white-space:normal; min-width:110px; }
  .rq-be{ display:block; margin-top:1px; font-size:11.5px; color:#7a8a99; font-weight:400; white-space:nowrap; }
  #reqBody .rq-sum{ display:block; margin-top:2px; font-size:11.5px; color:#6b7a89; white-space:nowrap; }
  /* [승인][반려] 칸은 오른쪽에 붙여 둔다 — 창이 좁아 표를 가로로 밀어야 할 때도 단추가 늘 보인다 */
  #reqWrap th.rq-act, #reqBody td.rq-act{ position:sticky; right:0; box-shadow:-2px 0 4px rgba(30,50,70,.08); }
  #reqWrap th.rq-act{ z-index:3; }
  #reqBody td.rq-act{ background:#fff; border-right:0; }
  #reqBody tr.P td.rq-act{ background:#fffdf5; }
  .rq-ok, .rq-no, .rq-cx{ height:23px; border-radius:4px; padding:0 9px; font-size:11.5px; font-weight:800; cursor:pointer; margin:0 2px; white-space:nowrap; }
  .rq-ok{ border:1px solid var(--teal); background:var(--teal); color:#fff; }
  .rq-no{ border:1px solid #b23b3b; background:#fff; color:#b23b3b; }
  .rq-cx{ border:1px solid #9aa8b2; background:#fff; color:#5b6b7a; }
  .htab{ display:flex; align-items:center; gap:6px 10px; padding:6px 10px; border-bottom:1px solid var(--bd); }
  .htab .tb{ height:26px; border:1px solid var(--teal); background:#fff; color:var(--teal);
             border-radius:5px; padding:0 12px; font-size:13px; font-weight:700; cursor:pointer; }
  .htab .tb.on{ background:var(--teal); color:#fff; }
  .htab label{ font-size:13px; color:#48606f; font-weight:600; }
  .htab input{ height:26px; border:1px solid #cbd5e1; border-radius:4px; padding:0 7px;
               font-size:13px; font-family:inherit; }
  /* ★이력이 높아진 만큼 위 목록(.grid, flex:1)이 자연히 줍어든다 — 28vh → 40vh (2026-08-19 요청)
     ★min-height 추가 (2026-08-20 요청 「하단을 조금 위로 확대」) — 내용이 없어도(이력조회 전)
       이만큼 자리를 잡아 하단이 납작하게 붙지 않고, 위 목록이 그만큼 올라간다. */
  .hgrid{ height:25vh; min-height:0; max-height:none; overflow:auto; }   /* 처음 높이 2배 (2026-12-19 「기본이 한단 너무 좁게 나옴 — 2배 정도」 · 종전 24vh~46vh) */
  .hgrid table{ font-size:12.5px; }
  .hgrid thead th{ background:#f4f7f8; }
  /* 입력 되돌리기 (2026-11-23 사용자 「입력 후 되돌리기」) — 저장 전, 고친 줄의 증감 칸 옆 ↩ · 고친 줄 수 옆 [↩ 입력 모두 되돌리기] */
  .rowundo{ height:20px; min-width:22px; margin-left:5px; padding:0 4px; border:1px solid #cbd5e1; border-radius:4px; background:#fff; color:#5a6b7a; font-size:12px; line-height:18px; cursor:pointer; vertical-align:middle; }
  .rowundo:hover{ border-color:#b23b3b; color:#b23b3b; background:#fff6f5; }
  #undoAll{ display:none; height:22px; margin-left:8px; padding:0 9px; border:1px solid #b23b3b; border-radius:4px; background:#fff; color:#b23b3b; font-size:12px; font-weight:700; cursor:pointer; }
  #undoAll.on{ display:inline-block; } #undoAll:hover{ background:#b23b3b; color:#fff; }
  .undo{ height:22px; border:1px solid #b23b3b; background:#fff; color:#b23b3b;
         border-radius:4px; padding:0 8px; font-size:11.5px; font-weight:700; cursor:pointer; }
  /* ★[2026-08-19 요청 「모래시계」] 조회 중 오버레이 — 진짜 작업 중이라 클릭을 막는다
     (조회가 도는 사이 [수정저장]·재조회가 겹치면 안 된다 — shpProgOv 와 같은 원칙). */
  .busy{ position:fixed; inset:0; background:rgba(255,255,255,.45); display:none; z-index:999;
         align-items:center; justify-content:center; cursor:progress; }
  .busy.on{ display:flex; }
  .busy .bx{ background:#fff; border:1px solid var(--bd); border-radius:10px; padding:13px 24px;
             font-size:14.5px; font-weight:700; color:var(--teal); box-shadow:0 8px 26px rgba(0,0,0,.18); }
  .busy .hg{ display:inline-block; animation:hgFlip 1.2s linear infinite; margin-right:6px; }
  @keyframes hgFlip{ 0%,80%{ transform:rotate(0) } 90%,100%{ transform:rotate(180deg) } }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「메뉴 3개 내용도 수정해줘」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc. 고친 줄(노랑)·음수 재고(빨강)·입력칸은 그대로 */
  table{ font-size:12.5px; }
  thead th{ background:#d9edf7 !important; color:#1f2a37 !important; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }   /* !important : 공용 ui-concept.css(.card thead th) 가 덮어서 */
  tbody td{ border:1px solid #c9d3dc; padding:4px 6px; }
  .hgrid thead th{ background:#d9edf7 !important; }
  /* 목록 표 글자 한 단계 크게 (2026-12-19 「재고 일괄조정도」 — 상품코드등록과 같게) — 위 목록만, 아래 승인·이력 표는 그대로 */
  #adjGrid table{ font-size:14px !important; }
  #adjGrid thead th{ font-size:13.5px !important; }
  #adjGrid input.ed{ font-size:14px; }
  #adjGrid tbody td:nth-child(3), #adjGrid tbody td:nth-child(5){ white-space:normal; word-break:break-all; }   /* 규격 칸 줄바꿈 — 안 하면 긴 규격 글자 폭만큼 칸이 안 줄어든다 (2026-12-19 「규격 조금 축소, 상품명 조금 확대」) */
  /* 조정 이력 표 글자 한 단계 크게 · 상품명·사유 왼쪽 정렬 (2026-12-19) */
  #hisWrap table{ font-size:14px !important; }
  #hisWrap thead th{ font-size:13.5px !important; }
  #hisWrap table{ table-layout:fixed; }   /* 칸 폭을 머리글 그대로 — 남는 폭은 폭 없는 상품명 칸이 갖는다(사유 380px 고정) (2026-12-19 「상품명 좀더 축소, 사유 좀더 확대」) */
  #hisWrap tbody td.l{ white-space:normal; word-break:break-all; }
</style>
<%-- ★[2026-08-20] 화면 콘셉 공통 — 표 형식 입력 · 세로선 격자 · Pretendard.
     반드시 이 화면의 <style>·다른 CSS **뒤에** 걸어야 옛 규칙을 덮는다.
     이 두 줄만 빼면 이 화면만 예전 모습으로 돌아간다. 규칙 설명은 CSS 파일 머리말. --%>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/ui-concept.css?v=20260820">
<%-- ★공통 UI 보정 (2026-08-21) — 단추 글자 두 줄 접힘 방지 + [글자 축소/확대] 단추 모양 --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css?v=20260821i">
</head>
<body>
<div class="wrap">

  <div class="bar">
    <label>창고</label>
    <select id="whCd" title="원장에 창고 구분이 없어 지금은 하나입니다">
      <option value="">물류창고</option>
    </select>

    <label>정렬</label>
    <select id="sortGb">
      <option value="CD">코드</option>
      <option value="NM">상품명</option>
      <option value="QTY">재고</option>
    </select>

    <label><input type="checkbox" id="zeroExc"> 재고 0 제외</label>
    <%-- 변동만 (2026-11-25 「목록 줄에도 변동 표시 넣어줘」) — 재고조정으로 맞춘 재고가 그 뒤 어긋난 품목(상품명 옆 빨간 「변동 ±d → n」)만 --%>
    <label title="재고조정으로 맞춘 재고가 그 뒤에 어긋난 품목만 봅니다 — 조정한 뒤에 그 앞 날짜의 입고·출고가 바뀐 품목(상품명 옆 빨간 「변동」)"><input type="checkbox" id="driftOnly" onchange="if(_ALL.length) applyFilter()"> 변동만 <span id="driftCnt" class="dim"></span></label>

    <%-- ★[2026-09-23 요청] 상품 검색칸 ↔ 창고 자리 맞바꿈 — 검색은 앞(기준일자 앞), 창고는 뒤(유형 앞) --%>
    <label>상품</label>
    <%-- ★「치면 바로 조회」 폐지 (2026-08-20 요청) — 목록을 아직 안 읽은 상태에서 글자를 치면
         현재고 집계(원장 합계) 조회가 바로 돌아 느렸다. 이제 **Enter 나 [리스트조회]를 눌러야** 검색된다. --%>
    <input type="text" id="findData" placeholder="코드 · 상품명 · 규격 — 입력 후 Enter" style="width:210px"
           onkeydown="if(event.keyCode===13){ load(); }">
    <label>기준일자</label>
    <input type="date" id="baseDt" title="오늘(또는 그 뒤) = 지금 현재고 전체(품목별재고현황과 같은 숫자 — 내일 납기로 이미 나간 출고까지 뺀 값)&#10;지난 날짜 = 그날까지의 누계 재고. 조정행도 이 날짜로 남습니다.&#10;★실사를 늦게 입력할 때 — 실사한 날을 고르고 그날 센 수량을 넣으면, 그 뒤 입출고는 저절로 이어서 계산됩니다.">

    <%-- ★한 번 읽었으면 화면에서 거른다 — 누를 때마다 현재고 집계(느린 조회)가 돌지 않게(2026-08-20).
         서버를 다시 읽는 길 = 기준일자 변경 · 저장 직후 자동 재조회. --%>
    <button type="button" class="btn ghost" onclick="load();"
            title="이미 읽어 둔 목록에서 검색·필터를 겁니다. 서버에서 다시 읽으려면 기준일자를 바꾸세요.">리스트조회</button>
    <button type="button" class="btn" id="btnSave" onclick="save();">수정저장</button>
    <button type="button" class="btn ghost" onclick="packAuto();"
            title="상품명 끝의 1000EA/BOX · 300EA · 2000매 같은 숫자를 읽어 입수수량에 채웁니다">입수수량 자동채우기</button>
    <%-- 📥 엑셀 (2026-09-23 요청) — 지금 조건(검색·유형·제조사·재고0제외·정렬)으로 걸러진 **전체**(화면 200줄 상한 밖까지). 고치던 수정칸 값도 함께 --%>
    <button type="button" class="btn ghost" onclick="adjExcel();"
            title="지금 조건으로 걸러진 목록 전체를 엑셀로 (화면에 안 보이는 줄까지). 수정BOX/EA·증감은 화면에 보이는 줄만 값이 들어갑니다">📥 엑셀출력</button>

    <span class="sp"></span>

    <%-- 창고 (2026-09-16 P3) — 조정은 창고마다. 목록의 현재고도 그 창고 것. 비면 전 창고 합계라 저장을 막는다 --%>
    <label>창고</label>
    <select id="adjWh" title="조정할 창고 — 목록의 현재고가 그 창고 재고로 바뀝니다" onchange="load()"></select>
    <label>유형</label>
    <select id="typeNm"><option value="">전체</option></select>
    <label>제조사</label>
    <select id="makerNm"><option value="">전체</option></select>
  </div>
  <%-- 지난 날짜 조정 안내 (2026-11-23 사용자 「조정했던 일자로 재고조정도 하고 싶어함 — 11/19 파악 일자로」) — 기준일자가 오늘보다 앞이면 뜬다. 글은 pastNote() --%>
  <div id="pastNote"></div>

  <%-- ★[2026-08-20] 화면 콘셉 통일 — 목록 표를 다른 화면과 같은 격자로.
       공통 CSS(ui-concept)는 「card」 안의 표에만 걸리므로 **class 에 card 를 더한다**(HTML 한 낱말).
       이 화면은 부트스트랩을 안 쓰므로 card 라는 이름이 다른 모양을 끌고 오지 않는다. --%>
  <div class="grid card" id="adjGrid">
    <table>
      <thead id="adjHead">
        <tr>
          <th style="width:110px">상품코드</th>
          <th style="width:360px;min-width:360px">상품명</th>
          <th style="width:150px;min-width:150px">규격</th>
          <th class="r" style="width:80px">입수수량</th>
          <th style="width:100px;min-width:100px">유형</th>
          <%-- ★[2026-08-19 요청] 상품코드등록처럼 중지일도 보여 준다 --%>
          <th class="c" style="width:95px" title="거래중지 시작일 — 이 날짜부터 매입·판매에서 막힙니다">중지일</th>
          <th class="r" style="width:90px;background:#fbe3c6 !important;color:#8a4c0d !important;font-weight:800" title="모든 창고를 더한 재고 (품목별재고현황의 현재고와 같은 값)">전체재고</th>
          <th class="r" style="width:90px">BOX재고</th>
          <th class="r" style="width:80px">EA재고</th>
          <th class="r" id="thCur" style="width:105px;background:#cfe2f7 !important;color:#1b4f86 !important;font-weight:800" title="위에서 고른 창고의 재고 — 조정은 이 창고 재고를 고칩니다">합계재고</th>
          <th class="c" style="width:95px">수정BOX재고</th>
          <th class="c" style="width:95px">수정EA재고</th>
          <th class="r" style="width:90px">증감</th>
          <%-- 조정 후 재고 (2026-11-19 사용자 「수정수량 하면 증감이 나오는데 실제 현재고가 얼마다 표시했으면」) — 수정BOX × 입수 + 수정EA. 고친 줄에만 숫자가 나온다 --%>
          <th class="r" style="width:100px" title="저장(승인)하면 되는 재고 = 수정BOX재고 × 입수수량 + 수정EA재고. 수량을 고친 줄에만 나옵니다">조정 후 재고</th>
        </tr>
      </thead>
      <tbody id="body">
        <tr><td colspan="20" class="c dim" style="padding:26px">[리스트조회] 를 눌러 주세요.</td></tr>
      </tbody>
    </table>
  </div>

  <div class="foot">
    <span id="cnt" class="dim">—</span>
    <span>고친 줄 <b id="chgCnt">0</b><button type="button" id="undoAll" onclick="undoAll()" title="저장하기 전, 수정칸에 넣은 수량·입수수량을 모두 처음 값으로 되돌립니다(저장된 재고는 그대로)">↩ 입력 모두 되돌리기</button></span>
    <span class="sp" style="flex:1"></span>
    <label>사유</label>
    <input type="text" id="remark" placeholder="재고 일괄조정 (이력에 남습니다)" style="width:280px; height:26px;
           border:1px solid #cbd5e1; border-radius:4px; padding:0 7px; font-size:13px; font-family:inherit;">
  </div>


  <%-- ── 하단 : 조정 이력 ─────────────────────────────────────────────
       원장에는 차이만 남는다. 여기서는 '전 → 후' 와 저장 묶음을 보여준다.
       묶음(BATCH_NO) 단위로 되돌릴 수 있다 — 원장 조정행도 함께 내려간다. --%>
  <%-- ── 승인 요청 (2026-11-18 「총괄관리자 및 부관리자가 승인해야 저장되게」) ──
       직원의 [승인 요청]은 재고를 바꾸지 않고 여기 쌓인다. 총괄관리자·부관리자가 [✔ 승인]하면 그때 재고(조정행 · 조정 이력)에 반영된다.
       관리자가 직접 누른 [수정저장]은 종전대로 바로 반영된다. 서버가 요청 목록을 못 주면(옛 서버 · 표 없음) 이 상자는 안 보인다. --%>
  <div class="hist none" id="reqBox" style="display:none">
    <div class="htab">
      <%-- ★탭 두 개 (2026-11-19 사용자 「탭 두 개로 승인요청 · 조정이력으로 구성 — 기본은 승인요청 탭」) — 종전엔 두 상자가 위아래로 쌓여 목록 자리를 둘이 나눠 먹었다.
           한 번에 한 상자만 보인다(tabGo). 켜진 탭을 다시 누르면 종전처럼 접기/펼치기. 두 상자 머리줄에 같은 탭 두 개를 둔다 — 어느 쪽이 보여도 탭 자리가 같다. --%>
      <button type="button" class="tb on" id="reqTab" onclick="tabGo('req');" title="승인 요청 — 켜진 탭을 다시 누르면 접기/펼치기">⏳ 승인 요청 <b id="reqCnt"></b></button>
      <button type="button" class="tb" onclick="tabGo('his');" title="조정 이력 보기">📜 조정 이력</button>
      <button type="button" class="tb selt" onclick="tabGo('sel');" title="해당코드 조정이력 — 위 목록에서 고른 상품의 조정 이력만"></button>
      <span id="reqHint" class="dim" style="font-size:12.5px"></span>
      <span class="sp" style="flex:1"></span>
      <label style="cursor:pointer"><input type="checkbox" id="reqAll" onchange="reqLoad();" style="height:auto;vertical-align:-2px"> 끝난 요청도 (최근 60일)</label>
      <button type="button" class="btn ghost" onclick="reqLoad(true);">새로고침</button>
    </div>
    <div id="reqMine" style="display:none"></div>
    <div class="hgrid card" id="reqWrap">
      <table>
        <thead>
          <tr>
            <th style="width:54px">번호</th>
            <th style="width:104px">상태</th>
            <th style="width:112px">상품코드</th>
            <th>상품명</th>
            <th class="r" style="width:76px">전</th>
            <th class="r" style="width:76px">후</th>
            <th class="r" style="width:76px">증감</th>
            <th>사유</th>
            <th style="width:150px">기준일자 · 창고</th>
            <th style="width:150px">요청</th>
            <th style="width:210px">처리</th>
            <th class="c rq-act" style="width:150px">작업</th>
          </tr>
        </thead>
        <tbody id="reqBody"></tbody>
      </table>
    </div>
  </div>

  <div class="hist" id="histBox" style="display:none">
    <div class="htab">
      <button type="button" class="tb" id="reqTab2" onclick="tabGo('req');" title="승인 요청 보기">⏳ 승인 요청 <b id="reqCnt2"></b></button>
      <button type="button" class="tb on" onclick="tabGo('his');" id="hisTab" title="전체 조정 이력 — 켜진 탭을 다시 누르면 접기/펼치기">📜 조정 이력</button>
      <%-- 고른 코드의 조정 이력 탭 (2026-11-23 사용자 「해당 조정코드이력 탭 별도 추가로 보여줘」) — 2026-11-22 판은 줄을 고르면 [조정 이력] 자체가 그 코드 것으로 바뀌었다(칩 표시).
           이제 [조정 이력] = 늘 전체, 이 탭 = 고른 코드 것. 줄을 고르면 탭이 나타나고(이름이 바뀌며 반짝), 누르면 그 코드 이력. ✕ = 고르기 풀기 --%>
      <button type="button" class="tb selt" onclick="tabGo('sel');" title="위 목록에서 고른 상품의 조정 이력만 — 기간 칸이 비어 있으면 전 기간"></button>
      <%-- 상품코드로 찾기 (2026-11-19 사용자 「여기에서 코드로 찾고 재고조정값 취소기능도」) — 읽어 온 이력을 화면에서 거른다(서버에 다시 묻지 않음). 띄어 쓰면 낱말이 모두 든 줄 --%>
      <input type="search" id="hQ" style="width:230px; margin-left:8px" placeholder="🔎 상품코드 / 상품명으로 찾기" oninput="hisPaint();" title="조정 이력을 상품코드·상품명으로 찾습니다 — 찾은 줄의 [이 줄만 취소]로 그 상품의 조정만 물릴 수 있습니다">
      <span class="dim" id="hQCnt" style="font-size:12px"></span>
      <span class="sp" style="flex:1"></span>
      <label>기간</label>
      <input type="date" id="hFrom"> ~ <input type="date" id="hTo">
      <label>등록자</label>
      <input type="text" id="hUser" style="width:110px" placeholder="아이디">
      <button type="button" class="btn ghost" onclick="hisLoad();" title="지금 보는 탭(전체 / 고른 코드)의 조정 이력을 다시 읽습니다">이력조회</button>
    </div>
    <div class="hgrid card" id="hisWrap">
      <table>
        <thead>
          <tr>
            <th style="width:140px">저장묶음</th>
            <th style="width:88px">기준일자</th>
            <th style="width:90px">창고</th>
            <th style="width:100px">상품코드</th>
            <th>상품명</th>
            <th class="r" style="width:64px">전</th>
            <th class="r" style="width:64px">후</th>
            <th class="r" style="width:60px">증감</th>
            <th style="width:380px">사유</th>
            <th style="width:80px">등록자</th>
            <th style="width:140px">등록일시</th>
            <th class="c" style="width:140px">되돌리기 / 취소</th>
          </tr>
        </thead>
        <tbody id="hisBody">
          <tr><td colspan="12" class="c dim" style="padding:18px">[이력조회] 를 눌러 주세요.</td></tr>
        </tbody>
      </table>
    </div>
  </div>
</div>

<%-- ★조회 중 모래시계 (2026-08-19 요청) --%>
<div class="busy" id="busyOv"><div class="bx"><span class="hg">⏳</span><span class="tx">목록을 조회하는 중입니다…</span></div></div>

<script type="text/javascript">
var CTX  = '${pageContext.request.contextPath}';
var ROWS = [];        /* 화면에 보이는 목록(= _ALL 을 검색·필터·정렬한 결과) */
/* ★[2026-09-17 지적 「상품코드에서 수정하고 다시 조회하면 적용이 안 됨 — 로그아웃해야 함」]
     [조회] 단추와 검색칸 Enter 는 <항상> 서버를 다시 부른다(load). 종전엔 첫 조회 뒤로는 받아 둔 _ALL 만 다시 걸러(applyFilter)
     상품코드관리에서 고친 이름·입수·중지가 로그아웃(=셸 새로 로드) 전엔 안 보였다. 글자 칠 때·유형/제조사/재고0제외/정렬은 종전대로 화면에서만 거른다. */
var _ALL = [];        /* ★[2026-08-19 요청 「조회가 느림」] 서버에서 받은 전 품목 —
                          서버는 **기준일자가 바뀔 때만** 부른고(재고 누계가 그 날짜 기준이라),
                          검색어·유형·제조사·재고0제외·정렬은 applyFilter 가 화면에서 바로 건다.
                          종전에는 글자 칠 때마다 원장 집계 쿼리가 돌아 느렸다. */

function gel(id){ return document.getElementById(id); }
function esc(s){ return String(s == null ? '' : s)
    .replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function nvl(v){ return (v == null || v === '') ? 0 : Number(v); }
/* ★지난 날짜로 조정 (2026-11-23 사용자 「항상 현재재고 조정이 아니라 조정했던 일자로 재고조정도 — 11/19 파악 일자로, 입력 늦게 해서 다시 계산하는 것 불편」)
     기능은 처음부터 있었다 : 기준일자를 지난 날짜로 두면 목록이 «그날 하루 끝까지»의 누계로 읽히고, 저장하면 조정행이 그 날짜로 남는다 → 그 뒤 입출고는 저절로 이어진다.
     화면에서 그게 안 보여 «지금 재고만 고칠 수 있다»고 알고, 실사 뒤 나간 수량을 손으로 빼서(925-3-242-1) 오늘 자로 넣고 있었다. 그래서 셋을 더했다 :
       ① 안내 띠(#pastNote) — 기준일자가 오늘보다 앞이면 «그날 끝 재고 = 입력한 수량, 그 뒤는 이어서» · 실사를 그날 출고 전에 했으면 하루 앞 날짜
       ② 조정 후 재고 칸 밑에 «→ 지금 X» — 지금 재고(_nowQ, 같은 목록을 날짜 없이 한 번 더 읽음) + 증감
       ③ 저장 확인 글 — 그 날짜 뒤에 이미 조정이 있는 품목이면 알린다(그 조정도 그대로 더해져 두 번 맞추는 셈이 된다) */
var _pastDt = '', _nowQ = null;
function d10add(d, n){ var q = String(d).split('-'), x = new Date(+q[0], +q[1]-1, +q[2]+n); return x.getFullYear() + '-' + ('0'+(x.getMonth()+1)).slice(-2) + '-' + ('0'+x.getDate()).slice(-2); }
function mdTxt(d){ var q = String(d).split('-'); return (+q[1]) + '/' + (+q[2]); }
function pastNote(){
  var el = gel('pastNote'); if (!el) return;
  if (!_pastDt){ el.className = ''; el.innerHTML = ''; return; }
  var d = _pastDt, nx = d10add(d, 1), pv = d10add(d, -1);
  el.className = 'on';
  /* ★두 줄로 짧게 (2026-11-23 사용자 「상단 노란 설명 좀 더 간단하게」) — 처음 판은 세 문장 + 덧붙임 셋이라 길었다. 자세한 말은 말풍선(title)으로 */
  el.title = '목록 재고 = ' + mdTxt(d) + ' 하루 끝 재고. 센 수량을 넣고 저장하면 ' + mdTxt(d) + ' 자로 맞춰지고, ' + mdTxt(nx) + ' 뒤 입출고는 저절로 이어서 계산됩니다.\n'
    + '그날 출고 전에 셌으면 하루 앞 날짜(' + mdTxt(pv) + ')를, 그날 중간에 셌으면 ⏱ 단추로 실사 뒤 입출고를 고르세요.\n→ 지금 = 저장하면 되는 오늘 재고';
  /* ★한 줄 (2026-11-23 사용자 「한 줄로」) */
  el.innerHTML = '📅 <b>' + mdTxt(d) + ' 실사 수량</b>을 넣으면 그 뒤 입출고는 자동 반영'
    /* 「⏱ 단추」만으론 어디 있는지 몰랐다(수량을 넣어야 나타난다) — 자리를 같이 적는다 (2026-11-23 사용자 「단추의 뜻」) */
    + ' <span style="color:#7a5c00">· 그날 출고 전에 셌으면 <b>' + mdTxt(pv) + '</b> · 중간에 셌으면 수량 입력 후 <b>조정 후 재고 칸의 ⏱</b>로 실사 뒤 입출고 선택</span>'
    + '<button type="button" class="btn ghost" onclick="pastToday()">오늘 기준으로</button>';
}
function pastToday(){ var d = new Date(); gel('baseDt').value = d.getFullYear() + '-' + ('0'+(d.getMonth()+1)).slice(-2) + '-' + ('0'+d.getDate()).slice(-2); load(); }
/* 지금 재고 — 같은 목록을 날짜 없이(= 오늘 기준 전체) 한 번 더 읽어 prodSeq → 수량. 읽는 동안·못 읽으면 «→ 지금»만 안 보인다 */
function nowLoad(){
  var want = _pastDt, p = new URLSearchParams(); p.append('asOfDt', ''); p.append('whCd', gel('adjWh').value || '');
  fetch(CTX + '/prod/stockAdjList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:p.toString() })
    .then(function(r){ return r.json(); })
    .then(function(d){ if (want !== _pastDt) return; var m = {}; ((d && d.data) || []).forEach(function(x){ m[String(x.prodSeq)] = nvl(x.curQty); }); _nowQ = m;
      for (var i = 0; i < ROWS.length; i++) if (gel('af'+i) && gel('bx'+i)) afPaint(i); })
    .catch(function(){});
}
/* ★실사 시점 (2026-11-23 사용자 「같은 날 출고가 있을 시 우선순위를 정해야 할 경우」) —
     원장은 날짜만 있고 시각이 없다. 종전 선택지는 둘뿐 : 그날 끝(그날 입출고가 다 끝난 뒤 셌다) · 하루 앞 날짜(그날 입출고 전에 셌다).
     실사가 낮에 있었고 그날 출고가 앞뒤로 갈리면 다시 손셈이 필요했다. 그래서 그날 입출고를 줄마다 «실사 전 / 실사 뒤»로 고르게 했다.
       · 조정 전 수량(befOf) = 그날 시작 재고 + «실사 전»으로 고른 그날 입출고. 기본 = 전부 실사 전 → 종전과 같은 «그날 끝» 재고
       · 조정행은 그 날짜 그대로 → 그날 끝 재고 = 센 수량 + «실사 뒤» 입출고(출고면 빠진다), 다음 날부터는 종전처럼 이어진다
       · 서버는 그대로 — 화면이 보내는 befQty 가 이 값이 된다(서버는 befQty 로 증감을 만든다). 조정 이력의 «전»에도 이 값이 남는다
     그날 입출고는 지난 날짜에서 수량을 고친 줄에만 읽는다(/prod/stockFlowLedger.do — 재고내용분석의 수불 내역과 같은 조회). 목록을 다시 그리면 고른 것은 풀린다(수량도 풀리므로) */
if (window.konetPopDrag) konetPopDrag('#dayPop', '.hd');   /* 실사 시점 창 끌어 옮기기 (2026-11-23) */
function befOf(r){ return (r && r._bef != null) ? r._bef : nvl(r && r.curQty); }
function dayNet(l){ var q = nvl(l.qty); return l.ioGb === 'O' ? -q : q; }   /* 입고·판매반품·조정 = +, 출고 = − */
function dayIoNm(l){ return l.ioGb === 'O' ? '출고' : (l.ioGb === 'R' ? '판매반품' : (l.ioGb === 'A' ? '조정' : (nvl(l.qty) < 0 ? '반품' : '입고'))); }
function dayLoad(r){
  if (!_pastDt || !r || r._dayLd) return;
  r._dayLd = 'ing'; var want = _pastDt, d8 = _pastDt.split('-').join('');
  var b = 'prodCd=' + encodeURIComponent(r.prodCd) + '&asOfDt=' + d8 + '&whCd=' + encodeURIComponent(gel('adjWh').value || '');
  fetch(CTX + '/prod/stockFlowLedger.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:b })
    .then(function(x){ return x.json(); })
    .then(function(d){ if (want !== _pastDt) return; r._day = ((d && d.data) || []).filter(function(l){ return String(l.trxDt) === d8 && dayNet(l) !== 0; }); r._dayLd = 'ok';
      var i = ROWS.indexOf(r); if (i >= 0) afPaint(i); })
    .catch(function(){ r._dayLd = ''; });
}
function dayOpen(i, ev){
  if (ev){ ev.stopPropagation(); ev.preventDefault(); }
  var r = ROWS[i]; if (!r || !r._day || !r._day.length) return;
  if (!r._dayCk) r._dayCk = r._day.map(function(){ return true; });          /* 기본 = 전부 실사 전(종전과 같다) */
  var ck = r._dayCk.slice(), endQ = nvl(r.curQty), net = 0; r._day.forEach(function(l){ net += dayNet(l); });
  var startQ = endQ - net, md = mdTxt(_pastDt);
  var w = gel('dayPop'); if (!w) return;   /* 늘 있는 덮개 — 켜고 끈다(끌어 옮긴 자리를 공용 도구가 되살리게) */
  function paint(){
    var bef = startQ; r._day.forEach(function(l, k){ if (ck[k]) bef += dayNet(l); });
    var aft = nvl(gel('bx'+i).value) * curPack(i) + nvl(gel('ea'+i).value), aftQ = 0; r._day.forEach(function(l, k){ if (!ck[k]) aftQ += dayNet(l); });
    w.querySelector('tbody').innerHTML = r._day.map(function(l, k){ var n = dayNet(l);
      return '<tr' + (ck[k] ? '' : ' class="after"') + '><td>' + esc(dayIoNm(l)) + (l.refGb ? ' <span class="dim" style="font-size:11px">' + esc(l.refGb) + '</span>' : '') + '</td>'
        + '<td class="r" style="font-weight:700;color:' + (n < 0 ? '#b23b3b' : '#137a6c') + '">' + (n > 0 ? '+' : '') + n + '</td>'
        + '<td style="font-size:12px">' + esc(l.vendorNm || l.remark || '') + '</td><td style="font-size:11.5px;color:#6b7a89;white-space:nowrap" title="전산에 들어온 때(실제 나간 시각과 다를 수 있습니다)">' + esc(String(l.regDttm || '').slice(5, 16)) + '</td>'
        + '<td style="text-align:center"><span class="seg"><b data-k="' + k + '" data-v="1" class="' + (ck[k] ? 'on' : '') + '" title="셀 때 이미 들어오고 나간 것 — 센 수량에 반영돼 있음">실사 전</b><b data-k="' + k + '" data-v="0" class="af' + (ck[k] ? '' : ' on') + '" title="센 다음에 들어오고 나간 것 — 조정 뒤에 이어서 반영">실사 뒤</b></span></td></tr>'; }).join('');
    w.querySelector('.sum').innerHTML = md + ' 시작 재고 <b>' + startQ + '</b> → 실사 때 장부 재고 <b>' + bef + '</b>'
      + (aft !== bef || aft !== endQ ? ' · 센 수량 <b>' + aft + '</b> → 증감 <b style="color:' + (aft - bef < 0 ? '#b23b3b' : '#137a6c') + '">' + (aft - bef > 0 ? '+' : '') + (aft - bef) + '</b> · ' + md + ' 끝 재고 <b>' + (aft + aftQ) + '</b>' : '');
  }
  w.innerHTML = '<div class="box" style="background:#fff;width:min(680px,94vw);max-height:76vh;border-radius:12px;box-shadow:0 12px 40px rgba(0,0,0,.3);display:flex;flex-direction:column;overflow:hidden">'
    + '<div class="hd" title="끌어서 옮기기 · 더블클릭 = 가운데로" style="padding:11px 14px;border-bottom:1px solid #eef1f5;display:flex;align-items:center;gap:8px"><b style="font-size:15px;color:#125a4e">⏱ 실사 시점 — ' + md + ' 입출고</b><span class="dim" style="font-size:12px;flex:1">' + esc(r.prodCd) + ' ' + esc(r.prodNm || '') + '</span></div>'
    /* ★한 줄로 (2026-11-23 사용자 「마우스 올리면 — 좀 더 간단하게 설명」) — 자세한 말은 ⓘ 와 단추 말풍선으로 */
    + '<div style="padding:8px 14px;font-size:13px;color:#48606f">센 <b>다음에</b> 들어오거나 나간 것만 <b style="color:#b45309">[실사 뒤]</b>로 바꾸세요. <span style="cursor:help;color:#137a6c;font-weight:700" title="센 수량에는 [실사 전] 입출고만 반영돼 있다고 보고 조정합니다. [실사 뒤] 입출고는 조정 뒤에 이어서 반영됩니다.&#10;등록 시각은 전산에 들어온 때라 실제 출고 시각과 다를 수 있습니다.">ⓘ</span></div>'
    + '<div style="overflow:auto;padding:0 14px"><table><thead><tr><th style="text-align:left">구분</th><th style="text-align:right">수량</th><th style="text-align:left">거래처 · 비고</th><th style="text-align:left">등록</th><th title="센 때보다 먼저(실사 전) / 나중(실사 뒤)">실사 기준</th></tr></thead><tbody></tbody></table></div>'
    + '<div class="sum" style="padding:9px 14px;font-size:13px;background:#f7faf9;border-top:1px solid #e3e8ee"></div>'
    + '<div style="display:flex;gap:8px;padding:10px 14px;border-top:1px solid #dbe2ea"><button type="button" class="btn ghost" data-a="all1">모두 실사 전</button><button type="button" class="btn ghost" data-a="all0">모두 실사 뒤</button>'
    + '<span style="flex:1"></span><button type="button" class="btn ghost" data-a="x">닫기</button><button type="button" class="btn" data-a="ok">적용</button></div></div>';
  w.onclick = function(e){   /* 덮개가 늘 있으니 열 때마다 덧붙이지 않고 갈아 끼운다 */
    var sb = e.target.closest ? e.target.closest('.seg b') : null;
    if (sb){ ck[+sb.getAttribute('data-k')] = sb.getAttribute('data-v') === '1'; paint(); return; }
    /* 창 바깥(어두운 바탕)을 눌러도 닫지 않는다 (2026-11-23 사용자 「화면 다른 영역 클릭하면 닫힘 방지」) — 고르던 것이 날아가지 않게. 닫기는 [닫기]·[적용]만 */
    var bt = e.target.closest ? e.target.closest('[data-a]') : null, a = bt ? bt.getAttribute('data-a') : '';
    if (a === 'all1' || a === 'all0'){ ck = ck.map(function(){ return a === 'all1'; }); paint(); return; }
    if (a === 'ok'){ r._dayCk = ck; var bef = startQ; r._day.forEach(function(l, k){ if (ck[k]) bef += dayNet(l); });
      r._bef = ck.every(function(x){ return x; }) ? null : bef;                 /* 전부 실사 전 = 종전(그날 끝)과 같으니 표시를 지운다 */
      w.classList.remove('on'); chg(i); return; }
    if (a === 'x') w.classList.remove('on');
  };
  paint(); w.classList.add('on');
}

/* 조정 후 재고 칸 — chg() 와 지금 재고를 다 읽었을 때 같이 쓴다 */
function afPaint(i){
  var r = ROWS[i], af = gel('af'+i); if (!r || !af) return;
  var pack = curPack(i), aft = nvl(gel('bx'+i).value) * pack + nvl(gel('ea'+i).value), diff = aft - befOf(r);
  /* 그날 입출고 단추 — 지난 날짜에서 수량을 고친 줄만. 처음 고칠 때 그날 입출고를 읽어 온다 */
  var chip = '';
  if (_pastDt && (aft !== nvl(r.curQty) || r._bef != null)){
    if (!r._dayLd) dayLoad(r);
    if (r._day && r._day.length){ var nAf = (r._dayCk || []).filter(function(x){ return !x; }).length;
      chip = '<br><span class="daychip' + (nAf ? ' set' : '') + '" onclick="dayOpen(' + i + ', event)" title="' + mdTxt(_pastDt) + ' 입출고 중 실사 뒤에 일어난 것을 고릅니다 — 기본은 전부 실사 전(그날 끝 재고)">⏱ ' + (nAf ? '실사 뒤 ' + nAf + '건' : '그날 입출고 ' + r._day.length + '건') + '</span>'; }
  }
  if (diff === 0){ af.innerHTML = '<span class="dim">-</span>' + chip; return; }
  var h = '<b class="aft' + (aft < 0 ? ' neg' : '') + '" title="조정 후 재고 = 수정BOX ' + nvl(gel('bx'+i).value) + ' × 입수 ' + pack + ' + 수정EA ' + nvl(gel('ea'+i).value) + ' (' + (_pastDt ? mdTxt(_pastDt) + ' 끝 ' : '지금 ') + nvl(r.curQty) + ')">' + aft + '</b>';
  if (_pastDt && _nowQ && _nowQ.hasOwnProperty(String(r.prodSeq))){
    var nw = _nowQ[String(r.prodSeq)], nf = nw + diff;
    h += '<span class="afnow" title="지금 재고 ' + nw + ' 에 증감 ' + (diff > 0 ? '+' : '') + diff + ' 이 더해진 값 — ' + mdTxt(_pastDt) + ' 뒤 입출고는 그대로">→ 지금 <b' + (nf < 0 ? ' class="neg"' : '') + '>' + nf + '</b></span>';
  }
  af.innerHTML = h + chip;
}
function alertBox(msg, icon){
  if (window._alertBox) window._alertBox(msg, { icon: icon || 'ℹ️' });
  else alert(String(msg).replace(/<[^>]+>/g,''));
}
function toast(msg){ if (window._toast) window._toast(msg); }
/* 모래시계 — 서버 조회 동안만 켜진다. ⚠끄는 것은 반드시 응답 도착 지점 모두에서(then·catch) —
   한 곳이라도 빠지면 '진행 중'으로 영영 남는다(RebuildProgress 전례). */
function busy(on, msg){
  var b=gel('busyOv'); if(!b) return;
  if(msg){ var t=b.querySelector('.tx'); if(t) t.textContent=msg; }
  b.classList.toggle('on', !!on);
}

/* ★[2026-08-19 요청] 상품코드등록(prodcd.jsp)과 같은 표시를 이 화면에도 —
     · 서브코드면 빨간 「서브」 배지 + → 주코드 + 마스터 상품명
     · 거래중지면 줄 전체 빨강 + 중지일 칸
   ★서버 SQL(selectStockAdjList)은 안 고친다 — 이미 있는 두 조회(prodList·extItemList)를
     한 번씩 받아 화면에서 짝을 맞춨다. **JSP만 바꿔 WAR 재빌드가 없다.**
   ★늘게 도착해도 맞는다 — 보조자료가 오면 목록이 이미 떠 있을 때만 다시 그린다. */
var _pm = {}, _subOf = {}, _auxOk = false;   /* _pm = prodSeq→상품줄(중지·이름) / _subOf = 서브코드→통보줄 */
function fmtDt8(v){ v=String(v||'').replace(/-/g,''); return v.length===8 ? v.slice(0,4)+'-'+v.slice(4,6)+'-'+v.slice(6,8) : v; }
/* ★보조자료(상품 마스터 · 매칭코드)는 <조회할 때마다> 다시 받는다 (2026-09-17 지적 「상품코드에서 수정하고 다시 조회하면 적용이 안 됨, 로그아웃해야 함」).
     종전엔 화면이 처음 뜰 때 한 번만 받았고, 셸이 iframe 을 살려 두므로 상품코드관리에서 고친 중지·매칭·마스터명이
     로그아웃(=셸 새로 로드) 전엔 여기 안 보였다. 목록(stockAdjList)은 원래 조회마다 새로 받는다. */
function loadAux(){
  function post(u){ return fetch(CTX+u, { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
                                          credentials:'same-origin', body:'' }).then(function(r){ return r.json(); }); }
  return Promise.all([ post('/prod/prodList.do'), post('/prod/extItemList.do') ])
    .then(function(a){
      var pm={}, sub={};
      ((a[0]&&a[0].data)||[]).forEach(function(o){ pm[o.prodSeq]=o; });
      /* 서브 판정은 prodcd.jsp 와 같은 규칙 — 통보 코드와 주코드가 다를 때만 서브다 */
      ((a[1]&&a[1].data)||[]).forEach(function(o){
        if(o.prodCd && o.extItemCd && String(o.extItemCd)!==String(o.prodCd)) sub[String(o.extItemCd)]=o;
      });
      _pm=pm; _subOf=sub;                /* 통째로 바꿔 끼운다 — 지운 매칭·풀린 중지도 사라지게 */
      _auxOk=true;
      if(ROWS.length) render();          /* 목록이 먼저 떠 있으면 표시만 덧그린다 */
      if(_req.ready){ reqRender(); reqMineRender(); }   /* 승인 요청의 빈 상품명을 상품 목록으로 채운다 (2026-11-25) */
    })
    .catch(function(){ /* 보조표시만 빠질 뿐 조정 자체는 동작한다 — 조용히 넘어간다 */ });
}
/* ★처음 열 때는 여기서 부르지 않는다 (2026-11-20 속도점검) — 맨 아래 adjWhInit → load() 가 loadAux() 를 부른다.
     여기서도 부르면 상품 목록(1.4MB)·매칭코드(0.2MB)를 같은 순간에 두 번 받았다(운영 실측). */
/* 셸 메뉴로 다시 들어올 때 — 다른 화면(상품코드관리)에서 고친 것을 반영. 적다 만 조정 수량이 있을 수 있어 목록은 안 건드리고 보조자료만 새로 받아 덧그린다(목록은 [조회]로) */
window.konetShown=function(){ loadAux(); if(typeof reqLoad==='function') reqLoad(); };   /* 승인 요청도 다시(2026-11-18) */

/* 오늘 날짜를 기본값으로 */
(function(){
  var d = new Date();
  gel('baseDt').value = d.getFullYear() + '-'
      + ('0'+(d.getMonth()+1)).slice(-2) + '-' + ('0'+d.getDate()).slice(-2);
})();


/* ── 검색 = Enter 또는 [리스트조회] (2026-08-20 요청 — 「치는 대로 조회」 폐지) ─────
   글자를 칠 때마다 그리면 ①목록 미조회 상태에선 현재고 집계(원장 합계) 조회까지 돌아 느리고
   ②읽은 뒤에도 2,000행 재그리기가 반복돼 순간순간 늦었다.
   이제 검색칸은 아무것도 하지 않는다 — Enter(위 onkeydown) 나 [리스트조회] 를 눌러야 걸린다.
   되살리자는 얘기가 나오면 이 이력부터 확인할 것. */

/* 드롭다운·체크·날짜는 바꾸는 즉시 조회 */
(function(){
  /* ★기준일자만 서버 재조회(재고 누계가 그 날짜 기준) — 나머지는 화면 필터만 재적용(2026-08-19) */
  ['sortGb','typeNm','makerNm'].forEach(function(id){
    var el = gel(id); if (el) el.onchange = function(){ if (_ALL.length) applyFilter(); };
  });
  var b = gel('baseDt'); if (b) b.onchange = function(){ load(); };
  var z = gel('zeroExc'); if (z) z.onchange = function(){ if (_ALL.length) applyFilter(); };
})();

/* ★검색·필터·정렬을 _ALL 에 걸어 ROWS 를 만든다 — 서버 SQL 과 같은 규칙
   (검색 = 코드·상품명·규격 부분일치 / 유형·제조사 일치 / 재고 0 제외 / 정렬 CD·NM·QTY).
   ⚠규칙을 바꾸면 selectStockAdjList 쪽 필터도 같이 볼 것 — 이 화면은 이제 안 타지만
   SQL 에는 그대로 남아 있다(다른 호출부가 쓸 수 있어 안 지웠다). */
var _fltSig = '';   /* 마지막으로 그린 조건 — 같으면 재렌더 생략(2026-08-19 「순간순간 늦다」) */
var _hitCnt = null; /* 검색으로 실제 걸린 건수 — 건수칸에 같이 적어 '검색됐다'를 보이게 */
/* ★한 번에 그리는 줄 수 상한 (2026-08-20 「속도가 많이 늦다」)
     행마다 입력칸이 3개라 1,943행이면 5,800개다 — 그리는 것만으로 화면이 굳는다.
     실제 사용은 '찾아서 몇 품목 고치기'라 전 품목을 펼쳐 둘 일이 없다.
     ★넘친 줄은 조용히 버리지 않는다 — 건수칸에 몇 건이 안 보이는지 적는다. */
var LIST_MAX = 200;
var _FLT = [];        /* 걸러진 전체 목록(상한 자르기 전) — 엑셀용 */
var _cut     = 0;   /* 상한에 걸려 화면에서 빠진 줄 수 */
var _allVer = 0;    /* load() 가 새 자료를 받을 때마다 올린다 — 같은 조건이라도 새 자료면 다시 그린다 */
function applyFilter(){
  var q  = gel('findData').value.trim().toLowerCase();
  var ty = gel('typeNm').value, mk = gel('makerNm').value, z0 = gel('zeroExc').checked;
  var dr = !!(gel('driftOnly') && gel('driftOnly').checked);   /* 변동만 (2026-11-25) — 받아 온 변동 목록이 바뀌면 다시 거른다 */
  var sig = [q, ty, mk, z0?1:0, gel('sortGb').value, _allVer, dr ? ('d' + _drift.ver) : ''].join('|');
  if (sig === _fltSig) return;   /* 조건이 그대로면 또 그리지 않는다(수정 중이던 값도 안 날린다) */
  _fltSig = sig;

  /* ★★검색 = 상품코드등록(prodcd.jsp pcFilter) 과 같은 규칙 (2026-08-20 요청)
       「걸린 것만」 보여 준다 — 이웃도, 장부식도 없다.
       거쳐 온 세 방식(걸린 것 맨 위 / 뒤쪽 이웃 100줄 / 앞뒤 이웃)은 모두 같은 문제를 낳았다 —
       걸린 것이 이웃에 묻혀 "검색이 안 된다"로 보이거나, 걸린 줄을 위로 올려 코드 순서가 깨졌다.
     ★검색 칸도 상품코드등록과 같다 — 코드·상품명·규격·제조사·유형.
     ★정렬은 검색 중에도 그대로 먹는다(종전엔 장부식이라 무시했다). */
  var base = _ALL.filter(function(r){
    if (z0 && nvl(r.curQty) === 0) return false;
    if (dr && !driftOf(r)) return false;
    if (ty && String(r.typeNm||'')  !== ty) return false;
    if (mk && String(r.makerNm||'') !== mk) return false;
    if (!q) return true;
    return [r.prodCd, r.prodNm, r.spec, r.makerNm, r.typeNm]
             .some(function(v){ return String(v||'').toLowerCase().indexOf(q) >= 0; });
  });

  var sg = gel('sortGb').value;
  base.sort(function(a,b){
    if (sg === 'QTY'){ var d = nvl(b.curQty) - nvl(a.curQty); if (d) return d; }
    else if (sg === 'NM'){ var n = String(a.prodNm||'').localeCompare(String(b.prodNm||''),'ko'); if (n) return n; }
    return String(a.prodCd||'') < String(b.prodCd||'') ? -1 : (String(a.prodCd||'') > String(b.prodCd||'') ? 1 : 0);
  });

  /* 한 번에 그리는 줄 상한 — 행마다 입력칸이 3개라 전 품목을 펼치면 화면이 굳는다.
     넘친 줄은 조용히 버리지 않고 건수칸에 적는다. */
  _FLT = base;   /* 엑셀은 화면 상한(LIST_MAX) 전의 전체 걸러진 목록을 쓴다 (2026-09-23) */
  _cut = 0;
  if (base.length > LIST_MAX){ _cut = base.length - LIST_MAX; base = base.slice(0, LIST_MAX); }
  ROWS = base;
  _hitCnt = q ? (ROWS.length + _cut) : null;
  render();
}
/* ── 목록 ────────────────────────────────────────────────────────── */
function load(){
  /* ★서버에는 **기준일자만** 보낸다(2026-08-19) — 전 품목을 받아 두고
     검색·필터·정렬은 applyFilter 가 화면에서 건다 — 글자 칠 때마다
     원장 집계 쿼리가 도는 것이 느린 원인이었다. */
  var p = new URLSearchParams();
  /* ★[2026-09-13 「두 화면 맞추기」] 기준일자가 <오늘 이후>면 날짜로 자르지 않는다 = 품목별재고현황과 같은 «전체 현재고».
       원장 출고의 날짜는 <납기일자>라, 내일 납기분(이미 창고에서 나간 것)이 오늘 기준으로는 빠져 두 화면이 달랐다
       (9904013376 : 재고 일괄조정 983 / 품목별재고현황 977 — 9/14 납기 6개 차이). 조정 저장은 화면의 이 숫자를 조정 전 수량으로 쓴다.
       지난 날짜를 고르면 종전대로 그날까지의 누계. */
  var _bd = gel('baseDt').value || '', _nw = new Date(),
      _td = _nw.getFullYear() + '-' + ('0'+(_nw.getMonth()+1)).slice(-2) + '-' + ('0'+_nw.getDate()).slice(-2);
  p.append('asOfDt',    (_bd && _bd < _td) ? _bd : '');
  _pastDt = (_bd && _bd < _td) ? _bd : ''; _nowQ = null; pastNote();   /* 지난 날짜 조정 안내 (2026-11-23) */
  totLoad(p.get('asOfDt'));                                 /* 전체재고 칸 · 창고 이름 머리글 (2026-12-17) */
  p.append('whCd',      gel('adjWh').value || '');          /* 창고(2026-09-16 P3) — 비면 전 창고 합계 */

  gel('body').innerHTML = '<tr><td colspan="20" class="c dim" style="padding:26px">불러오는 중…</td></tr>';

  busy(true, '목록을 조회하는 중입니다…');           /* ★모래시계 — 문구는 '조회'(2026-08-19 지적: 재고집계 아님) */
  if (window.ppvLoad) window.ppvLoad();              /* 상품 사진 정보도 새로 (2026-12-24) */
  loadAux();                                         /* 보조자료(중지·매칭·마스터명)도 새로 — 2026-09-17 */
  driftLoad();                                       /* 변동 품목(재고조정 뒤 어긋난 것)도 새로 — 2026-11-25 */
  fetch(CTX + '/prod/stockAdjList.do', {
      method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
      credentials:'same-origin', body: p.toString() })
    .then(function(r){ return r.json(); })
    /* ★busy 는 applyFilter(=2,000행 그리기) 뒤에 끈다 — 그리기도 체감 대기시간이다.
       applyFilter 가 터져도 아래 catch 가 받아 busy(false) 를 불러 안 남는다. */
    .then(function(d){ _ALL = (d && d.data) || []; _allVer++; fillFilters(); applyFilter(); busy(false); if (_pastDt) nowLoad(); })
    .catch(function(){ busy(false); alertBox('목록을 불러오지 못했습니다.', '⚠️'); });
}

/* ★전체재고 칸 (2026-12-17 사용자 「헷갈리니 재고 일괄조정에 전체재고 표시하고 본사재고로」) — 창고를 고르면 BOX·EA·재고 칸은 «그 창고» 것이라
   품목별재고현황의 현재고(전 창고 합)와 달라 보였다. 전체재고 = /prod/stockQtyMap.do(같은 기준일), 재고 칸 머리글 = 고른 창고 이름 */
/* ★본사재고 칸 (2026-12-19 사용자 「본사재고를 A 시작하는 것은 모두로」) — 본사 창고(창고 관리 「본사 = 예」 = 본사 A1·A2·A3, 없으면 기본창고)를 모두 더한 값.
     자료 = /prod/whStockList.do(같은 기준일 · 품목×창고) 한 번 → 전체재고(합)·본사재고(본사 창고 합)를 함께 센다. 보기만 — 조정은 위에서 고른 창고. */
var _totQ = null, _hqQ = null, _whQ = null, _whNmOf = {}, _hqSet = {}, _totSeq = 0;
/* ★창고 묶음 (2026-12-19 사용자 「기존 화면 유지하면서 본사재고 · 어비리 · 장서리 두 번째(창고별 창) 형식으로」)
     콤보 값 HQ = 본사 창고 모두 · G:어비리 · G:장서리 = 그 사업장 창고 모두. 목록 재고 = 묶음 합(서버 selectStockAdjList),
     수정 칸을 누르면 묶음 창고마다 실사 수량을 넣는 창 → 저장 때 창고마다 따로 조정. 수정BOX·EA 를 창 없이 바로 고친 차이는 묶음 첫 창고(본사는 기본창고)에. */
var _grp = {}, _grpNm = {};
function grpOn(v){ v = (v == null) ? (gel('adjWh').value || '') : v; return !!_grp[v]; }
function grpWhs(v){ v = (v == null) ? (gel('adjWh').value || '') : v; return _grp[v] || []; }
/* ★다른 묶음 칸 (2026-12-19 사용자 「그리드에 본사 외도 보여주고 A 처럼 수정하게」) — 묶음(본사재고 등)을 고른 동안
     목록에 나머지 묶음(어비리재고 · 장서리재고 …) 칸을 더 보여 준다. 칸을 누르면 그 묶음 창고별 창 → 저장 때 창고마다 따로 조정. */
function gxKeys(){ var v = gel('adjWh').value || ''; if (!grpOn(v)) return []; return Object.keys(_grp).filter(function(k){ return k !== v; }); }
function gxSum(r, k){ if (!_whQ) return null; var m = _whQ[String(r.prodCd)] || {}, t = 0, ch = false;
  grpWhs(k).forEach(function(w){ if (r._wh && r._wh[w]){ t += r._wh[w].aft; ch = true; } else t += (m[w] || 0); }); return { q: t, ch: ch }; }
function gxCell(r, i, k, j){ var x = gxSum(r, k);
  var tip = !_whQ ? '불러오는 중…' : grpWhs(k).map(function(w){ var m = _whQ[String(r.prodCd)] || {}, b = m[w] || 0, a = (r._wh && r._wh[w]) ? r._wh[w].aft : b; return (_whNmOf[w] || w) + ' : ' + b + (a !== b ? ' → ' + a : ''); }).join('\n') + '\n— 눌러서 창고별로 고치기';
  /* ★상자 모양 (2026-12-19 사용자 「어비리, 장서리 박스 표시」) — 수정BOX·EA 칸처럼 눌러서 고치는 칸으로 보이게 */
  var ch = x && x.ch;
  return '<td class="c gx" id="gx' + i + '_' + j + '" onclick="whAdjOpen(' + i + ', null, \'' + k + '\')" title="' + esc(tip) + '" style="cursor:pointer;background:#f4f7f0">'
    + '<span class="gxbx" style="display:inline-block;min-width:66px;height:28px;line-height:26px;padding:0 8px;box-sizing:border-box;text-align:right;border:1px solid ' + (ch ? '#d4a017' : '#9fbf7a') + ';border-radius:6px;background:' + (ch ? '#fff3c4' : '#fff') + ';color:#3d5a1f;font-weight:' + (ch ? '800' : '700') + '">'
    + (x == null ? '<span class="dim">…</span>' : (x.q < 0 ? '<span class="neg">' + x.q + '</span>' : x.q)) + '</span></td>'; }
function gxPaint(i){ var ks = gxKeys(), r = ROWS[i]; ks.forEach(function(k, j){ var e = gel('gx' + i + '_' + j); if (e) e.outerHTML = gxCell(r, i, k, j); }); }
function gxHead(){ Array.prototype.forEach.call(document.querySelectorAll('#adjHead th.gxh'), function(t){ t.parentNode.removeChild(t); });
  var t = gel('thCur'); if (!t) return; var ref = null;   /* 수정EA 뒤 = 증감 앞 (2026-12-19) */
  Array.prototype.forEach.call(t.parentNode.children, function(x){ if (!ref && x.textContent.trim() === '증감') ref = x; });
  gxKeys().forEach(function(k){ var th = document.createElement('th'); th.className = 'r gxh'; th.style.cssText = 'width:96px;background:#e3edd6 !important;color:#3d5a1f !important;font-weight:800';
    th.title = (_grpNm[k] || '') + ' 창고(' + grpWhs(k).join('·') + ') 합 — 칸을 눌러 창고별로 고칩니다'; th.textContent = (_grpNm[k] || '') + '재고'; t.parentNode.insertBefore(th, ref); }); }
/* 재고 칸에 마우스 = 창고별 수량 (2026-12-19 사용자 「하나는 제거하고 마우스 대면 해당 창고 보이게」) — 본사재고면 A1·A2·A3, 창고 하나면 그 창고, 전 창고면 전부 */
function whTip(r){ if (!_whQ) return '창고별 수량 불러오는 중…'; var m = _whQ[String(r.prodCd)] || {}, v = gel('adjWh').value || '';
  var gw = grpWhs(v), ks = Object.keys(_whNmOf).filter(function(k){ return grpOn(v) ? gw.indexOf(k) >= 0 : (v ? k === v : true); });
  var t = ks.map(function(k){ return _whNmOf[k] + ' : ' + (m[k] || 0); });
  return t.length ? t.join('\n') : '창고 없음'; }
var _adjDefWh='';
function adjSaveWh(){ var v=gel('adjWh').value||''; if (v==='HQ') return _adjDefWh; if (grpOn(v)) return grpWhs(v)[0] || ''; return v; }   /* 본사 전체로 고친 증감은 기본창고에 (2026-12-19) */
function totVal(r){ if (!gel('adjWh').value) return nvl(r.curQty); return _totQ ? nvl(_totQ[String(r.prodCd)]) : null; }
function hqVal(r){ return _hqQ ? nvl(_hqQ[String(r.prodCd)]) : null; }
function hqTxt(r){ var v = hqVal(r); if (v == null) return '<span class="dim">…</span>'; return v < 0 ? '<span class="neg">' + v + '</span>' : String(v); }
function totTxt(r){ var v = totVal(r); if (v == null) return '<span class="dim">…</span>'; return v < 0 ? '<span class="neg">' + v + '</span>' : String(v); }
function totPaint(){ if (wideOn()){ renderWide(); return; } for (var i = 0; i < ROWS.length; i++){ var e = gel('vt'+i); if (e) e.innerHTML = totTxt(ROWS[i]); var c = gel('vc'+i); if (c) c.title = whTip(ROWS[i]); gxPaint(i); } }
function whHead(){ var w = gel('adjWh'), t = gel('thCur'); if (t) t.textContent = (w && grpOn(w.value)) ? (_grpNm[w.value] || '') + '재고' : ((w && w.value && w.options[w.selectedIndex]) ? w.options[w.selectedIndex].text + ' 재고' : '합계재고'); }
function totLoad(asOf){
  _totQ = null; _hqQ = null; _whQ = null; whHead(); var my = ++_totSeq;
  var p = new URLSearchParams(); p.append('findData', ''); p.append('asOfDt', asOf || '');
  fetch(CTX + '/prod/whStockList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:p.toString() })
    .then(function(x){ return x.json(); })
    .then(function(d){ if (my !== _totSeq) return; var ws = (d && d.wh) || [], hs = {}, any = false;
      ws.forEach(function(w){ if (w.hqYn === 'Y'){ hs[w.whCd] = 1; any = true; } });
      if (!any) ws.forEach(function(w){ if (w.defaultYn === 'Y') hs[w.whCd] = 1; });
      var m = {}, h = {}, wq = {}, nm = {}; ws.forEach(function(w){ if (w.useYn === 'Y') nm[w.whCd] = w.whNm; });
      ((d && d.data) || []).forEach(function(x){ var k = String(x.prodCd), q = Number(x.curQty) || 0; m[k] = (m[k] || 0) + q; if (hs[x.whCd]) h[k] = (h[k] || 0) + q;
        (wq[k] = wq[k] || {})[x.whCd] = (wq[k][x.whCd] || 0) + q; if (!nm[x.whCd]) nm[x.whCd] = x.whCd; });
      _totQ = m; _hqQ = h; _whQ = wq; _whNmOf = nm; _hqSet = hs; totPaint(); })
    .catch(function(){});
}
/* ★전 창고 펼치기 (2026-12-19 사용자 「재고일괄조정에서 창고를 다 펼쳐야 할 듯」 → 「모든 창고를 칸으로」)
     창고 콤보 = 「전 창고 (펼쳐서 수정)」(처음 값)이면 목록이 창고마다 칸이 된다 — 칸마다 그 창고 지금 재고가 적힌 입력칸(낱개).
     고친 칸만 노랗게 · 증감 = 고친 창고 차이의 합 · 조정 후 재고 = 창고 합. 저장하면 고친 창고마다 따로 조정(본사재고 창고별 수정과 같은 길).
     BOX·EA·입수수량 고치기는 이 보기에 없다(창고 하나를 고르면 종전 화면). 지난 날짜면 그날 끝 창고별 재고(whStockList asOfDt). */
var _headN = null;
function wideOn(){ return (gel('adjWh').value || '') === 'WIDE'; }   /* 전 창고 펼치기는 콤보에서 내렸다(2026-12-19 「기존 화면 유지」) — 코드만 남김 */
function wideCols(){ return Object.keys(_whNmOf || {}); }
function renderWide(){
  var hd = gel('adjHead'); if (_headN == null) _headN = hd.innerHTML;
  var ks = wideCols();
  hd.innerHTML = '<tr><th style="width:110px">상품코드</th><th>상품명</th><th style="width:150px">규격</th><th class="r" style="width:60px">입수</th>'
    + '<th class="r" style="width:84px;background:#fbe3c6 !important;color:#8a4c0d !important;font-weight:800" title="모든 창고를 더한 재고">전체재고</th>'
    + ks.map(function(k){ return '<th class="c" style="width:92px' + (_hqSet[k] ? ';background:#cfe2f7 !important;color:#1b4f86 !important' : '') + '" title="' + esc(k) + (_hqSet[k] ? ' · 본사 창고' : '') + ' — 실사 수량(낱개)을 넣으세요">' + esc(_whNmOf[k]) + '</th>'; }).join('')
    + '<th class="r" style="width:80px">증감</th><th class="r" style="width:90px" title="저장(승인)하면 되는 전 창고 합">조정 후 재고</th></tr>';
  var nc = 7 + ks.length;
  if (!ROWS.length){ gel('body').innerHTML = '<tr><td colspan="' + nc + '" class="c dim" style="padding:26px">자료가 없습니다.</td></tr>'; gel('cnt').textContent = '0건'; gel('chgCnt').textContent = '0'; return; }
  if (!_whQ){ gel('body').innerHTML = '<tr><td colspan="' + nc + '" class="c dim" style="padding:26px">창고별 재고를 불러오는 중…</td></tr>'; return; }
  gel('body').innerHTML = ROWS.map(function(r, i){
    var m = _whQ[String(r.prodCd)] || {}, sb = _subOf[String(r.prodCd)], st = _pm[r.prodSeq] || {};
    var cd = (r._hit ? '<b style="color:#1f7a4d">' + esc(r.prodCd) + '</b>' : esc(r.prodCd)) + (sb ? ' <span class="subbdg" title="주코드 ' + esc(sb.prodCd) + ' 의 매칭코드 — 조정 불가">서브</span>' : '') + (st.stopYn === 'Y' ? ' <span class="stopbdg">중지</span>' : '');
    var tot = 0; ks.forEach(function(k){ tot += (m[k] || 0); });
    return '<tr id="tr' + i + '"><td class="c">' + cd + '</td><td class="nm" style="white-space:normal">' + esc(r.prodNm) + '</td><td>' + esc(r.spec) + '</td>'
      + '<td class="r">' + nvl(r.packQty) + '</td>'
      + '<td class="r" style="background:#fdf3e4;font-weight:700;color:#8a4c0d">' + tot + '</td>'
      + ks.map(function(k, j){ var b = m[k] || 0; return '<td class="c"' + (_hqSet[k] ? ' style="background:#f1f6fd"' : '') + '><input class="ed wq" id="w' + i + '_' + j + '" data-k="' + esc(k) + '" data-b="' + b + '" value="' + b + '" oninput="wdChg(' + i + ')" onfocus="this.select()" style="width:76px' + (b < 0 ? ';color:#c0392b' : '') + '"></td>'; }).join('')
      + '<td class="r" id="df' + i + '"><span class="dim">-</span></td><td class="r" id="af' + i + '"><span class="dim">-</span></td></tr>';
  }).join('');
  gel('cnt').textContent = ROWS.length + '건'; countChg();
}
function wdDiffs(i){ var out = []; Array.prototype.forEach.call(document.querySelectorAll('#tr' + i + ' input.wq'), function(e){ var b = Number(e.getAttribute('data-b')) || 0, a = Math.round(Number(e.value) || 0); if (a !== b) out.push({ k: e.getAttribute('data-k'), bef: b, aft: a }); }); return out; }
function wdChg(i){
  var ds = wdDiffs(i), d = 0, tot = 0;
  Array.prototype.forEach.call(document.querySelectorAll('#tr' + i + ' input.wq'), function(e){ var b = Number(e.getAttribute('data-b')) || 0, a = Math.round(Number(e.value) || 0); tot += a; e.style.background = (a !== b) ? '#fff3c4' : ''; e.style.fontWeight = (a !== b) ? '800' : ''; });
  ds.forEach(function(x){ d += x.aft - x.bef; });
  var tip = ds.map(function(x){ return (_whNmOf[x.k] || x.k) + ' ' + x.bef + ' → ' + x.aft; }).join('&#10;');
  gel('df' + i).innerHTML = !ds.length ? '<span class="dim">-</span>' : '<span class="diff ' + (d > 0 ? 'up' : (d < 0 ? 'dn' : '')) + '" style="cursor:help" title="' + tip + '">' + (d > 0 ? '+' : '') + d + '</span>';
  gel('af' + i).innerHTML = !ds.length ? '<span class="dim">-</span>' : '<b class="aft' + (tot < 0 ? ' neg' : '') + '">' + tot + '</b>';
  gel('tr' + i).classList.toggle('chg', ds.length > 0);
  countChg();
}
function render(){
  if (wideOn()){ renderWide(); return; }
  if (_headN != null){ gel('adjHead').innerHTML = _headN; _headN = null; whHead(); }
  gxHead(); var _gx = gxKeys();
  ROWS.forEach(function(r){ r._bef = null; r._dayCk = null; r._wh = null; });   /* 다시 그리면 수량 칸이 풀리므로 실사 시점 선택도 (2026-11-23) */
  var _ua = gel('undoAll'); if (_ua) _ua.classList.remove('on');   /* 새로 그리면 고친 것이 없다 — [입력 모두 되돌리기] 감춤 */
  if (!ROWS.length){
    gel('body').innerHTML = '<tr><td colspan="20" class="c dim" style="padding:26px">자료가 없습니다.</td></tr>';
    gel('cnt').textContent = '0건';
    gel('chgCnt').textContent = '0';
    return;
  }
  gel('body').innerHTML = ROWS.map(function(r, i){
    var cur = nvl(r.curQty);
    /* ★상품코드등록과 같은 표시(2026-08-19) — 주코드 · 서브 배지 + 마스터 상품명 / 중지행 빨강 */
    var st=_pm[r.prodSeq]||{}, stopped=(st.stopYn==='Y');
    var sb=_subOf[String(r.prodCd)], cdCell=esc(r.prodCd), mstNm='';
    /* 검색에 걸린 코드는 굵은 초록 — 그 아래로는 다음 코드들이 이어진 것(장부식, 판매·매입 검색과 동일) */
    if(r._hit) cdCell='<b style="color:#1f7a4d">'+cdCell+'</b>';
    if(stopped) cdCell='<span style="white-space:nowrap">'+cdCell+' <span class="stopbdg">중지</span></span>';
    if(sb){
      var mp=_pm[sb.prodSeq]||{};
      /* ★주코드가 중지된 상품이면 빨강 + (중지) — 한눈에 알아보게(2026-08-19) */
      var mStop=(mp.stopYn==='Y');
      /* ★[2026-09-23 요청 「상품코드등록처럼 주코드를 위에」] 상품코드등록(prodcd.jsp)과 **같은 차례** —
           위 = [주] 주코드 · 아래 = [서브] 이 줄 자신의 코드(검색 강조·중지 배지 그대로).
           종전엔 제 코드가 위, 「서브 → 주코드」가 아래였다. 정렬·검색·저장은 여전히 이 줄 자신의 코드(r.prodCd)로 한다.
         ★주코드는 여기서 **보여주기만** 한다(2026-08-19 확정) — 누르는 자리 아님.
           이 화면은 재고를 고치는 곳이지 코드를 다루는 곳이 아니다 — 코드 정리는 상품코드등록에서. */
      var ownCd = cdCell;
      cdCell = '<div><span class="mainbdg">주</span>'
             +  ' <span class="subgo'+(mStop?' stop':'')+'"'
             +  ' title="이 줄의 코드 '+esc(r.prodCd)+' 는 주코드 '+esc(sb.prodCd)+' 의 매칭코드입니다'+(mStop?' (거래중지된 상품)':'')+'">'
             +  esc(sb.prodCd)+(mStop?' (중지)':'')+'</span></div>'
             +  '<div style="margin-top:2px"><span class="subbdg">서브</span> '+ownCd+'</div>';
      if(mp.prodNm) mstNm='<div class="mstnm">마스터 : '+esc(mp.prodNm)+'</div>';
    }
    var _cls = (stopped ? 'stopped' : '') + ((_hisSel && String(_hisSel.prodSeq) === String(r.prodSeq)) ? ' pick' : '');   /* 고른 코드(조정 이력) 표시 — 다시 그려도 남는다 */
    return '<tr id="tr'+i+'"'+(_cls ? ' class="'+_cls.replace(/^ /,'')+'"' : '')+'>'
      /* 상품 사진 (2026-12-24) — 이 줄 자신의 코드(r.prodCd)에 넣은 사진. 늦게 오면 prod-photo-view.js 가 data-ppc 자리에 끼워 넣는다 */
      + '<td><div class="ppc" data-ppc="' + esc(r.prodCd) + '">' + (window.ppvThumb ? window.ppvThumb(r.prodCd) : '') + '<div>' + cdCell + '</div></div></td>'
      /* ★상품명도 코드와 «같은 차례»로 (2026-10-01 「주코드·서브코드 명칭 오류 수정(순서 오류)」) — 코드 칸이 위 = [주] · 아래 = [서브] 이므로
           이름도 위 = 마스터(주코드) 이름 · 아래 = 이 줄(서브) 이름. 종전엔 제 이름이 위라 주코드 옆에 서브의 이름이 놓였다(상품코드등록과 같이 고침) */
      + '<td class="nm" style="white-space:normal">' + mstNm + esc(r.prodNm) + '<span id="dr'+i+'">' + adjRunPill(driftOf(r)) + '</span></td>'   /* 변동 (2026-11-25) — 늦게 오면 driftPaint 가 이 자리만 채운다 */
      + '<td>' + esc(r.spec) + '</td>'
      + '<td class="c"><input class="ed pk" id="pk'+i+'" value="' + nvl(r.packQty) + '"'
      +     ' title="입수수량(BOX당 EA) — 엔터를 치거나 칸을 벗어나면 BOX/EA 가 다시 나뉩니다"'
      +     ' onkeydown="if(event.keyCode===13){ packChg(' + i + '); this.blur(); }"'
      +     ' onchange="packChg(' + i + ')"></td>'
      + '<td>' + esc(r.typeNm) + '</td>'
      /* 중지일 — 중지된 상품만 적힌다(2026-08-19) */
      + '<td class="c">' + (stopped ? esc(fmtDt8(st.stopFrDt)) : '') + '</td>'
      + '<td class="r" id="vt'+i+'" style="background:#fdf3e4;font-weight:700;color:#8a4c0d">' + totTxt(r) + '</td>'   /* 전체재고 (2026-12-17) */
      + '<td class="r" id="vb'+i+'">' + nvl(r.boxQty) + '</td>'
      + '<td class="r" id="ve'+i+'">' + nvl(r.eaQty) + '</td>'
      + '<td class="r' + (cur < 0 ? ' neg' : '') + '" id="vc'+i+'" style="background:#e8f1fb;font-weight:700;cursor:help" title="' + whTip(r) + '">' + cur + '</td>'
      + '<td class="c"><input class="ed" id="bx'+i+'" value="' + nvl(r.boxQty) + '"'
      +     ' onfocus="whAdjOpen(' + i + ', this)" oninput="chg(' + i + ')"></td>'
      + '<td class="c"><input class="ed' + (nvl(r.packQty) <= 1 ? ' lk" readonly tabindex="-1" title="' + EA_LOCK_TIP : '') + '" id="ea'+i+'" value="' + nvl(r.eaQty) + '"'
      +     ' onfocus="whAdjOpen(' + i + ', this)" oninput="chg(' + i + ')"></td>'
      + _gx.map(function(k, j){ return gxCell(r, i, k, j); }).join('')   /* 다른 묶음 칸 = 수정EA 뒤 (2026-12-19 「뒤로 이동」) */
      + '<td class="r" id="df'+i+'"><span class="dim">-</span></td>'
      + '<td class="r" id="af'+i+'"><span class="dim">-</span></td>'   /* 조정 후 재고 — 고치면 chg() 가 채운다 (2026-11-19) */
      + '</tr>';
  }).join('');
  gel('cnt').textContent = ROWS.length + '건'
    + (_hitCnt != null ? ' (검색 ' + _hitCnt + '건 · 앞뒤 이웃 포함)' : '')
    + (_cut ? ' · ' + _cut + '건은 안 보임 — 검색해서 좁히세요' : '');
  /* ★[2026-08-19 「순간순간 늦다」] 종전에는 여기서 전 행에 chg() 를 돌렸다(2,000행×DOM 조회 5회 ≈ 1만 회).
     그린 직후에는 수정칸 = 현재값이라 **증감이 전부 0** — 증감 칸은 HTML 에 '-' 로 바로 박고
     건수만 0 으로 맞춘다. 값을 손대면 그때 chg(i) 가 그 한 줄만 다시 계산한다. */
  gel('chgCnt').textContent = '0';
}


/* ── 📥 엑셀 (2026-09-23 요청 「표시부분에 엑셀출력」) ─────────────────────────────
   화면 표와 같은 칸 + 구분/주코드/제조사 — 상품코드등록 pcExcel 과 같은 방식(셸의 SheetJS 를 빌려 쓰고 없으면 CSV).
   ★대상 = 지금 조건으로 걸러진 **전체**(_FLT) — 화면은 200줄 상한이라 「58건은 안 보임」이 엑셀에는 다 들어간다.
   수정BOX/EA·증감은 화면에 그려진 줄(ROWS)의 입력칸 값을 읽는다 — 상한 밖 줄은 빈 칸. */
function adjExcel(){
  var list=_FLT.length?_FLT:ROWS; if(!list.length){ alertBox("출력할 자료가 없습니다 — 먼저 [리스트조회]를 누르세요.","⚠️"); return; }
  var idx={}; ROWS.forEach(function(r,i){ idx[String(r.prodSeq)+"|"+String(r.prodCd)]=i; });
  /* 화면과 같은 칸 (2026-12-19 「엑셀출력도 변경사항 맞게」) — 본사재고 뒤 수정BOX·EA, 그 뒤 다른 묶음(어비리·장서리)재고, 증감, 조정 후 재고, 창고별 수정 */
  var gks=gxKeys(), cg=gel("adjWh")?gel("adjWh").value:"";
  var head=["상품코드","구분","주코드","상품명","규격","입수수량","유형","제조사","중지일","전체재고","BOX재고","EA재고",(gel("thCur")?gel("thCur").textContent:"합계재고"),"수정BOX재고","수정EA재고"]
    .concat(gks.map(function(k){ return (_grpNm[k]||"")+"재고"; })).concat(["증감","조정 후 재고","창고별 수정"]);
  var aoa=[head].concat(list.map(function(r){
    var st=_pm[r.prodSeq]||{}, sb=_subOf[String(r.prodCd)], i=idx[String(r.prodSeq)+"|"+String(r.prodCd)];
    var bx="", ea="", df="", af="", wt="";
    if(i!=null && gel("bx"+i)){ bx=nvl(gel("bx"+i).value); ea=nvl(gel("ea"+i).value); var pk=nvl(gel("pk"+i)?gel("pk"+i).value:r.packQty)||1;
      df=(bx*pk+ea)-befOf(r); af=bx*pk+ea;
      if(r._wh){ var cw=grpWhs(cg); Object.keys(r._wh).forEach(function(k){ if(cw.indexOf(k)<0) df+=r._wh[k].aft-r._wh[k].bef; });
        wt=Object.keys(r._wh).map(function(k){ return (_whNmOf[k]||k)+" "+r._wh[k].bef+"→"+r._wh[k].aft; }).join(" / "); }
      if(!df && !wt){ df=""; af=""; } }
    var gv=gks.map(function(k){ var x=gxSum(r,k); return x?x.q:""; });
    return [r.prodCd, sb?"서브":"", sb?sb.prodCd:"", r.prodNm, r.spec, nvl(r.packQty), r.typeNm||"", r.makerNm||"",
            st.stopYn==="Y"?fmtDt8(st.stopFrDt):"", (totVal(r)==null?"":totVal(r)), nvl(r.boxQty), nvl(r.eaQty), nvl(r.curQty), bx, ea].concat(gv).concat([df, af, wt]);
  }));
  var wh=gel("adjWh"), whNm=wh&&wh.options[wh.selectedIndex]?wh.options[wh.selectedIndex].text:"전체", bd=gel("baseDt").value||"";
  var fn="재고일괄조정_"+(bd||"전체")+(whNm&&whNm!=="전체"?"_"+whNm:"")+".xlsx";
  var P=window.parent;
  function byLib(LIB){
    var ws=LIB.utils.aoa_to_sheet(aoa);
    ws["!cols"]=[{wch:14},{wch:6},{wch:14},{wch:44},{wch:22},{wch:9},{wch:16},{wch:14},{wch:11},{wch:9},{wch:9},{wch:9},{wch:12},{wch:11},{wch:11}]
      .concat(gks.map(function(){ return {wch:11}; })).concat([{wch:8},{wch:12},{wch:40}]);
    /* ★머리글 고정 + 색 (2026-09-23 「헤더 고정으로 하고 색깔 틀리게」) — 첫 줄을 화면 표 머리글과 같은 청록 칠·흰 글자·굵게, 스크롤해도 남게 고정.
       색은 스타일본(xlsx-js-style)일 때만 먹고 원본 SheetJS 면 조용히 무시된다(s 칸을 안 읽는다). 수정BOX/EA 두 칸은 입력칸이라 노랑으로 갈라 둔다 */
    ws["!freeze"]={xSplit:0, ySplit:1, topLeftCell:"A2", activePane:"bottomLeft", state:"frozen"};
    ws["!autofilter"]={ref:"A1:"+LIB.utils.encode_col(head.length-1)+aoa.length};
    var bd={style:"thin",color:{rgb:"B7C9C3"}}, BD={top:bd,bottom:bd,left:bd,right:bd};
    var HS={fill:{fgColor:{rgb:"137A6C"}},font:{bold:true,color:{rgb:"FFFFFF"}},alignment:{horizontal:"center",vertical:"center"},border:BD};
    var HE={fill:{fgColor:{rgb:"E9A23B"}},font:{bold:true,color:{rgb:"FFFFFF"}},alignment:{horizontal:"center",vertical:"center"},border:BD};
    var HG={fill:{fgColor:{rgb:"6B8E3D"}},font:{bold:true,color:{rgb:"FFFFFF"}},alignment:{horizontal:"center",vertical:"center"},border:BD};
    var HB={fill:{fgColor:{rgb:"2F6DB5"}},font:{bold:true,color:{rgb:"FFFFFF"}},alignment:{horizontal:"center",vertical:"center"},border:BD};
    var HT={fill:{fgColor:{rgb:"D9822B"}},font:{bold:true,color:{rgb:"FFFFFF"}},alignment:{horizontal:"center",vertical:"center"},border:BD};
    for(var c=0;c<head.length;c++){ var a=LIB.utils.encode_cell({r:0,c:c}); if(ws[a]) ws[a].s=(c===13||c===14)?HE:(c===9?HT:(c===12?HB:((c>14&&c<15+gks.length)?HG:HS))); }
    /* 바뀐 줄 노랑 · 다른 묶음 칸 연두 (화면과 같은 색) */
    var YL={fill:{fgColor:{rgb:"FFF6D6"}},border:BD}, GN={fill:{fgColor:{rgb:"F1F6EA"}},border:BD};
    for(var rr=1;rr<aoa.length;rr++){ var row=aoa[rr], chgd=(row[15+gks.length]!==""&&row[15+gks.length]!=null)||row[17+gks.length];
      for(var cc=15;cc<15+gks.length;cc++){ var ad=LIB.utils.encode_cell({r:rr,c:cc}); if(ws[ad]) ws[ad].s=GN; }
      if(chgd) for(var c2=13;c2<head.length;c2++){ var a2=LIB.utils.encode_cell({r:rr,c:c2}); if(ws[a2]) ws[a2].s=YL; } }
    ws["!rows"]=[{hpt:22}];
    var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb,ws,"재고일괄조정"); LIB.writeFile(wb,fn);
    toast("📥 엑셀 저장 완료 · "+list.length+"건"+(list.length>ROWS.length?" (화면 밖 "+(list.length-ROWS.length)+"건 포함)":"")); }
  try{ if(P && P.ssLoadStyleXlsx){ P.ssLoadStyleXlsx(function(XS){ var LIB=XS||P.XLSX; if(LIB){ byLib(LIB); } else { csv(); } }); return; } }catch(e){}
  if(P && P.XLSX){ byLib(P.XLSX); return; }
  csv();
  function csv(){ var c=aoa.map(function(r){ return r.map(function(x){ x=(x==null?"":(""+x)); return "\""+x.replace(/"/g,"\"\"")+"\""; }).join(","); }).join("\r\n");
    var b=new Blob(["\ufeff"+c],{type:"text/csv;charset=utf-8"}), a=document.createElement("a");
    a.href=URL.createObjectURL(b); a.download=fn.replace(/\.xlsx$/,".csv"); document.body.appendChild(a); a.click(); a.remove();
    toast("📥 CSV 저장 완료 · "+list.length+"건"); }
}
/* ── 입수수량 자동채우기 ─────────────────────────────────────────────
   상품명 끝에 적힌 포장 단위를 읽어 입수수량 칸에 넣는다.

     크라프트사각용기몸체,…,300EA           → 300
     OPP봉투,20*25CM,2000EA/BOX             → 2000
     (25입)수제샌드위치…,300EA               → 300
     1883 시럽 1.0L*6ea묶음                  → 6
     자스민8/9oz 컵(백색)/1000매(AFP)        → 1000
     8KG(200EA/BOX)                          → 200

   ★규칙 : 숫자 바로 뒤에 EA·매·장·입·PCS 가 붙은 것만 잡는다.
     치수(MM·CM)·용량(OZ·KG·L)은 단위가 달라 걸리지 않는다.
   ★여러 개면 **마지막 것**을 쓴다 — 포장 단위는 이름 끝에 붙는다.
   ★바로 저장하지 않는다. 칸에 채워만 두니 눈으로 보고 고친 뒤 [수정저장] 을 누르면 된다. */
var PACK_RE = /([0-9][0-9,]*)\s*(EA|PCS|매|장|입)(?![A-Za-z0-9])/gi;

function packOf(nm){
  if (!nm) return 0;
  var m, last = 0;
  PACK_RE.lastIndex = 0;
  while ((m = PACK_RE.exec(nm)) !== null){
    var v = parseInt(String(m[1]).replace(/,/g,''), 10);
    if (v > 0 && v <= 1000000) last = v;      /* 터무니없는 값은 버린다 */
  }
  return last;
}

function packAuto(){
  if (!ROWS.length){ alertBox('먼저 목록을 조회해 주세요.', '⚠️'); return; }
  if (wideOn()){ alertBox('입수수량은 창고를 하나 고른 화면에서 고칩니다 — 위 창고 콤보에서 창고를 고르세요.', 'ℹ️'); return; }

  var hit = 0, skip = 0, same = 0;
  for (var i = 0; i < ROWS.length; i++){
    var v = packOf(ROWS[i].prodNm);
    if (!v){ skip++; continue; }               /* 이름에 포장 단위가 없다 */
    if (v === curPack(i)){ same++; continue; } /* 이미 같은 값 */
    gel('pk'+i).value = v;
    packChg(i);                                /* BOX/EA 표시도 다시 나눈다 */
    hit++;
  }

  var msg = '<div style="text-align:left; line-height:1.8">'
          + '<b>' + hit + '건</b> 을 채웠습니다.<br>'
          + '<span style="color:#7b8b97">이미 맞음 ' + same + '건 · 이름에 단위 없음 ' + skip + '건</span><br>'
          + '<b>아직 저장 전입니다.</b> 값을 확인하신 뒤 [수정저장] 을 눌러 주세요.</div>';
  alertBox(msg, hit ? '✅' : 'ℹ️');
}
/* ★수정EA 칸 잠금 (2026-11-22) — 입수수량이 1 이면 잠그고(읽기 전용·회색·Tab 건너뜀) 2 이상이면 푼다.
     처음 그릴 때는 줄 HTML 에 바로 박고, 화면에서 입수수량을 고치면(packChg) 이 함수가 그 줄만 다시 맞춘다. */
var EA_LOCK_TIP = '입수수량이 1이라 EA 칸은 잠겨 있습니다 — 수량은 수정BOX 칸에 넣으세요 (입수수량을 2 이상으로 고치면 열립니다)';
function eaLock(i){
  var e = gel('ea'+i); if (!e) return;
  var lk = (curPack(i) <= 1);
  e.readOnly = lk; e.tabIndex = lk ? -1 : 0; e.classList.toggle('lk', lk); e.title = lk ? EA_LOCK_TIP : '';
}
/* ★입력 되돌리기 (2026-11-23 사용자 「입력 후 되돌리기」) — 저장하기 전, 고친 줄을 처음(읽어 온) 값으로 : 수정BOX·수정EA·입수수량 · 표시 BOX/EA · 실사 시점(⏱) 선택.
     저장된 재고·조정 이력은 건드리지 않는다(저장 뒤 물리는 것은 아래 조정 이력의 [되돌리기]). 종전엔 손으로 원래 숫자를 다시 쳐야 했다 */
function rowDirty(i){ var r = ROWS[i]; if (!r || !gel('bx'+i)) return false; var op = nvl(r.packQty) < 1 ? 1 : nvl(r.packQty);
  return curPack(i) !== op || String(gel('bx'+i).value) !== String(nvl(r.boxQty)) || String(gel('ea'+i).value) !== String(nvl(r.eaQty)) || r._bef != null || !!r._wh; }
/* ★창고별 수정 (2026-12-19 사용자 「수정재고 시 창고 각 보여주고 수정하게」) — 창고 = 「본사재고」일 때 수정 칸을 누르면
     본사 창고(A1·A2·A3)마다 「지금 재고 → 실사 수량」을 적는 창. 확인하면 합계가 수정BOX·EA 로 들어가고(증감·조정 후 재고는 종전대로)
     저장할 때 창고마다 따로 조정한다(r._wh = {창고 : {bef, aft}} — 바뀐 창고만). 창고 하나를 고른 때는 종전대로 그 창고 바로 고침. */
function whAdjTxt(r){ if (!r || !r._wh) return ''; return Object.keys(r._wh).map(function(k){ var x = r._wh[k], d = x.aft - x.bef; return (_whNmOf[k] || k) + ' ' + x.bef + ' → ' + x.aft + ' (' + (d > 0 ? '+' : '') + d + ')'; }).join('&#10;'); }
function whAdjHq(gk){ var gw = grpWhs(gk); return gw.filter(function(k){ return _whNmOf[k]; }); }
function whAdjOpen(i, el, gk){
  if (el && el.readOnly){                   /* 잠긴 EA 칸(입수 1)은 창을 안 열고 안내 → BOX 칸으로 (2026-12-19) */
    el.blur(); toast('입수수량이 1이라 EA 칸은 잠겨 있습니다 — 수정BOX 칸에서 수량을 조정하세요.', 'warn');
    var bxe = gel('bx'+i); if (bxe){ bxe.style.outline = '2px solid #e67e22'; setTimeout(function(){ bxe.style.outline = ''; }, 1600); if (!grpOn()) bxe.focus(); }
    return; }
  var cg = gel('adjWh').value || ''; gk = gk || cg;
  if (!grpOn(gk)) return;
  var mine = (gk === cg);                   /* 고른 묶음이면 합계가 수정BOX·EA 로 · 다른 묶음 칸이면 그 칸만 */
  var r = ROWS[i]; if (!r) return;
  if (!_whQ){ toast('창고별 재고를 불러오는 중입니다 — 잠시 뒤 다시 눌러 주세요.', 'warn'); if (el) el.blur(); return; }
  if (el) el.blur();
  var ks = whAdjHq(gk), m = _whQ[String(r.prodCd)] || {}, pk = curPack(i), cur = r._wh || {};
  /* ★BOX · EA 칸 따로 (2026-12-19 사용자 「창고별 창에도 BOX·EA 칸 따로 넣어줘」) — 실사 = BOX × 입수 + EA. 입수 1 이면 EA 칸 잠금(BOX 하나 = 1개) */
  var spl = function(q){ var g = q < 0 ? -1 : 1, bb = g * Math.floor(Math.abs(q) / pk); return [bb, q - bb * pk]; };
  var IST = 'height:32px;text-align:right;font-size:14px;border:1px solid #9fbfe2;border-radius:6px;padding:0 8px';
  var row = function(k){ var b = m[k] || 0, a = cur[k] ? cur[k].aft : b, bs = spl(b), as = spl(a);
    return '<tr class="war" data-k="' + esc(k) + '" data-b="' + b + '"><td style="text-align:left;padding:6px 10px;font-weight:700">' + esc(_whNmOf[k]) + '</td>'
      + '<td style="text-align:right;padding:6px 10px">' + b.toLocaleString() + (pk > 1 ? '<div style="font-size:11.5px;color:#7a8a99">BOX ' + bs[0] + ' · EA ' + bs[1] + '</div>' : '') + '</td>'
      + '<td style="padding:4px 6px"><input type="number" class="wab" value="' + as[0] + '" style="width:80px;' + IST + '"></td>'
      + '<td style="padding:4px 6px"><input type="number" class="wae" value="' + as[1] + '"' + (pk > 1 ? '' : ' readonly tabindex="-1" title="입수수량이 1이라 EA 칸은 잠겨 있습니다 — BOX 칸에 넣으세요"') + ' style="width:70px;' + IST + (pk > 1 ? '' : ';background:#eef1f4;color:#9aa5b1') + '"></td>'
      + '<td class="waq" style="text-align:right;padding:6px 10px;font-weight:700"></td>'
      + '<td class="wd" style="text-align:right;padding:6px 10px;min-width:60px"></td></tr>'; };
  var rowQ = function(tr){ return Math.round(Number(tr.querySelector('.wab').value) || 0) * pk + Math.round(Number(tr.querySelector('.wae').value) || 0); };
  var h = '<div style="text-align:left">'
    + '<div style="font-weight:800;margin-bottom:4px">' + esc(r.prodCd) + ' ' + esc(r.prodNm || '') + '</div>'
    + '<div style="font-size:12.5px;color:#5b6b7a;margin-bottom:8px">창고마다 실사 BOX · EA 를 넣으세요' + (pk > 1 ? ' · 입수 ' + pk + ' (실사 = BOX × ' + pk + ' + EA)' : ' · 입수 1 (BOX 하나 = 1개)') + ' — 저장하면 창고마다 따로 조정됩니다.</div>'
    + '<table id="waTbl" style="border-collapse:collapse;width:100%;min-width:0;font-size:14px;table-layout:auto"><thead><tr style="background:#eef4f2"><th style="padding:6px 10px;text-align:left">창고</th><th style="padding:6px 10px;text-align:right">지금 재고</th><th style="padding:6px 8px">실사 BOX</th><th style="padding:6px 8px">실사 EA</th><th style="padding:6px 10px;text-align:right">실사 합계</th><th style="padding:6px 10px;text-align:right">증감</th></tr></thead><tbody>'
    + ks.map(row).join('') + '</tbody><tfoot><tr style="border-top:2px solid #9fbfe2;font-weight:800"><td style="padding:6px 10px;text-align:left">' + esc(_grpNm[gk] || '') + '재고</td><td id="waB" style="padding:6px 10px;text-align:right"></td><td></td><td></td><td id="waA" style="padding:6px 10px;text-align:right"></td><td id="waD" style="padding:6px 10px;text-align:right"></td></tr></tfoot></table></div>';
  _confirmBox({ msg: h, icon: '🏬', okText: '이 수량으로', okColor: 'blue', onOk: function(){
    var w = {}, tot = 0;
    Array.prototype.forEach.call(document.querySelectorAll('#waTbl tr.war'), function(tr){ var k = tr.getAttribute('data-k'), b = Number(tr.getAttribute('data-b')) || 0, a = rowQ(tr); tot += a; if (a !== b) w[k] = { bef: b, aft: a }; });
    var nw = {}; Object.keys(r._wh || {}).forEach(function(k){ if (ks.indexOf(k) < 0) nw[k] = r._wh[k]; });   /* 다른 묶음 것은 그대로 두고 이 묶음 것만 바꾼다 */
    Object.keys(w).forEach(function(k){ nw[k] = w[k]; });
    r._wh = Object.keys(nw).length ? nw : null;
    if (mine){ var sg = tot < 0 ? -1 : 1, bx = sg * Math.floor(Math.abs(tot) / pk), ea = tot - bx * pk; gel('bx'+i).value = bx; gel('ea'+i).value = ea; }
    gxPaint(i); chg(i);
  } });
  var box = document.querySelector('.cfm-box'); if (box){ box.style.width = 'min(680px,96vw)'; box.style.maxWidth = 'min(680px,96vw)';
    /* 알림창은 한 개를 돌려 쓴다 — 창고별 창이 닫히면 원래 폭으로 (2026-12-19 「메세지 화면이 이렇게 넓은가요」) */
    var bd0 = box.parentNode; if (bd0 && window.MutationObserver){ var mo = new MutationObserver(function(){ if (bd0.style.display === 'none'){ box.style.width = ''; box.style.maxWidth = ''; mo.disconnect(); } }); mo.observe(bd0, { attributes:true, attributeFilter:['style'] }); } }
  var calc = function(){ var B = 0, A = 0;
    Array.prototype.forEach.call(document.querySelectorAll('#waTbl tr.war'), function(tr){ var b = Number(tr.getAttribute('data-b')) || 0, a = rowQ(tr), d = a - b; B += b; A += a;
      tr.querySelector('.waq').textContent = a.toLocaleString(); var td = tr.querySelector('.wd'); td.innerHTML = d ? '<b style="color:' + (d > 0 ? '#1b7a3a' : '#c0392b') + '">' + (d > 0 ? '+' : '') + d.toLocaleString() + '</b>' : '<span style="color:#aab4bd">-</span>'; });
    var D = A - B; gel('waB').textContent = B.toLocaleString(); gel('waA').textContent = A.toLocaleString();
    gel('waD').innerHTML = D ? '<span style="color:' + (D > 0 ? '#1b7a3a' : '#c0392b') + '">' + (D > 0 ? '+' : '') + D.toLocaleString() + '</span>' : '-'; };
  /* 입수수량 조건 (2026-12-19 사용자 「입수수량 조건에 맞게」) — EA 는 입수수량보다 작게 : 칸을 떠날 때 EA ≥ 입수면 넘친 만큼 BOX 로 올린다 (예 입수 300 · EA 325 → BOX +1 · EA 25) */
  var norm = function(tr){ if (pk <= 1) return; var q = rowQ(tr), sp = spl(q); tr.querySelector('.wab').value = sp[0]; tr.querySelector('.wae').value = sp[1]; };
  Array.prototype.forEach.call(document.querySelectorAll('#waTbl input.wab, #waTbl input.wae'), function(e){ e.addEventListener('input', calc); e.addEventListener('focus', function(){ e.select(); });
    if (pk > 1) e.addEventListener('change', function(){ var tr = e.closest('tr'), ev = Math.round(Number(tr.querySelector('.wae').value) || 0);
      if (ev >= pk || ev < 0){ norm(tr); calc(); toast('EA 가 입수수량(' + pk + ') 이상이라 BOX 로 올렸습니다.'); } }); });
  if (pk > 1) Array.prototype.forEach.call(document.querySelectorAll('#waTbl input.wae'), function(e){ e.setAttribute('max', pk - 1); e.title = 'EA 는 0 ~ ' + (pk - 1) + ' (입수수량 ' + pk + ' — 넘으면 BOX 로 올립니다)'; });
  calc(); var f0 = document.querySelector('#waTbl input.wab'); if (f0) setTimeout(function(){ f0.focus(); }, 30);
}
function rowUndo(i, ev){
  if (ev){ ev.stopPropagation(); ev.preventDefault(); }
  var r = ROWS[i]; if (!r || !gel('bx'+i)) return;
  gel('pk'+i).value = nvl(r.packQty); gel('vb'+i).textContent = nvl(r.boxQty); gel('ve'+i).textContent = nvl(r.eaQty);
  gel('bx'+i).value = nvl(r.boxQty); gel('ea'+i).value = nvl(r.eaQty);
  r._bef = null; r._dayCk = null; r._wh = null; eaLock(i); gxPaint(i); chg(i);   /* 다른 묶음(어비리·장서리) 칸도 원래 값으로 (2026-12-19) */
}
function undoAll(){
  if (wideOn()){ var c = countChg(); renderWide(); if (c) toast('입력한 ' + c + '줄을 처음 값으로 되돌렸습니다.'); return; }
  var n = 0; for (var i = 0; i < ROWS.length; i++) if (rowDirty(i)){ rowUndo(i); n++; }
  if (n) toast('입력한 ' + n + '줄을 처음 값으로 되돌렸습니다.');
}
/* 화면에 적힌 입수수량 (비었거나 1 미만이면 1) */
function curPack(i){
  var v = nvl(gel('pk'+i) ? gel('pk'+i).value : 0);
  return v < 1 ? 1 : v;
}


/* 입수수량을 고쳤을 때 — 재고를 새 기준으로 다시 나눠 보여준다.
   ★수정칸도 같이 맞춰 준다. 안 그러면 BOX칸의 옛 숫자가 새 입수수량으로 곱해져
     건드리지도 않은 재고가 크게 바뀐 것처럼 잡힌다(2026-08-19 지적).
   ★재고 자체는 안 바뀐다 — 나누는 기준만 바뀐다. */
function packChg(i){
  var r    = ROWS[i];
  var pack = curPack(i);
  var cur  = nvl(r.curQty);
  var sign = cur < 0 ? -1 : 1;
  var box  = sign * Math.floor(Math.abs(cur) / pack);
  var ea   = sign * (Math.abs(cur) % pack);

  gel('vb'+i).textContent = box;      // 표시 BOX재고
  gel('ve'+i).textContent = ea;       // 표시 EA재고
  gel('bx'+i).value = box;            // 수정칸도 같은 값으로 — 증감 0 이 된다
  gel('ea'+i).value = ea;
  eaLock(i);                          // 입수 1 이면 EA 칸 잠금 · 2 이상이면 풀림

  chg(i);
}
/* 한 줄의 증감 계산 — 고친 줄만 표시가 바뀐다 */
function chg(i, quiet){
  var r    = ROWS[i];
  var pack = curPack(i);                       /* 화면에서 고친 입수수량을 쓴다 */
  var aft  = nvl(gel('bx'+i).value) * pack + nvl(gel('ea'+i).value);
  var diff = aft - befOf(r);   /* 실사 시점을 고른 줄이면 그 기준 (2026-11-23) */

  var td = gel('df'+i), tr = gel('tr'+i), af = gel('af'+i);
  /* 조정 후 재고 (2026-11-19) — 증감만으로는 «그래서 재고가 얼마가 되나»를 암산해야 했다. 고친 줄에만 굵게, 음수면 빨강 */
  if (af) afPaint(i);   /* 지난 날짜면 «→ 지금 X» 도 (2026-11-23) */
  var ub = rowDirty(i) ? '<button type="button" class="rowundo" onclick="rowUndo(' + i + ', event)" title="이 줄에 넣은 값을 처음 값으로 되돌립니다(저장 전)">↩</button>' : '';   /* 입력 되돌리기 (2026-11-23) */
  if (r._wh){ var cgw0 = grpWhs(); Object.keys(r._wh).forEach(function(k){ if (cgw0.indexOf(k) < 0) diff += r._wh[k].aft - r._wh[k].bef; }); }   /* 다른 묶음(어비리·장서리) 칸에서 고친 몫도 증감에 (2026-12-19) */
  var wt = whAdjTxt(r);   /* 창고별 수정 (2026-12-19) — 합계가 같아도 창고끼리 옮겨 맞춘 줄 */
  if (diff === 0 && !wt){
    td.innerHTML = '<span class="dim">-</span>' + ub;
    tr.classList.remove('chg');
  } else if (diff === 0){
    td.innerHTML = '<span class="diff" style="color:#0e5f8a;cursor:help" title="' + wt + '">창고별 0</span>' + ub;
    tr.classList.add('chg');
  } else {
    td.innerHTML = '<span class="diff ' + (diff > 0 ? 'up' : 'dn') + '"' + (wt ? ' style="cursor:help" title="' + wt + '"' : '') + '>'
                 + (diff > 0 ? '+' : '') + diff + (wt ? ' <small style="color:#0e5f8a">창고별</small>' : '') + '</span>' + ub;
    tr.classList.add('chg');
  }
  if (!quiet) countChg();
  else if (i === ROWS.length - 1) countChg();
}

function countChg(){
  var n = 0;
  if (wideOn()){ for (var w = 0; w < ROWS.length; w++) if (gel('tr' + w) && wdDiffs(w).length) n++;
    gel('chgCnt').textContent = n; var u0 = gel('undoAll'); if (u0) u0.classList.toggle('on', n > 0); return n; }
  for (var i = 0; i < ROWS.length; i++){
    var pack = curPack(i);
    var aft  = nvl(gel('bx'+i).value) * pack + nvl(gel('ea'+i).value);
    if (aft - befOf(ROWS[i]) !== 0 || ROWS[i]._wh) n++;
  }
  gel('chgCnt').textContent = n;
  var any = false; for (var k = 0; k < ROWS.length && !any; k++) if (rowDirty(k)) any = true;
  var ua = gel('undoAll'); if (ua) ua.classList.toggle('on', any);   /* 고친 것이 하나라도 있으면 (2026-11-23) */
  return n;
}

/* 유형·제조사 드롭다운은 불러온 자료에서 만든다 */
function fillFilters(){
  ['typeNm','makerNm'].forEach(function(k){
    var sel = gel(k), keep = sel.value, seen = {}, opts = ['<option value="">전체</option>'];
    _ALL.forEach(function(r){                 /* ★걸러진 ROWS 가 아니라 전 품목 — 고를수록 선택지가 줄면 안 된다 */
      var v = r[k];
      if (v && !seen[v]){ seen[v] = 1; opts.push('<option value="'+esc(v)+'">'+esc(v)+'</option>'); }
    });
    sel.innerHTML = opts.join('');
    sel.value = keep;
  });
}

/* ── 저장 ────────────────────────────────────────────────────────────
   두 가지를 함께 저장한다.
     ① 입수수량  — 고친 것만. 재고는 안 건드리고 환산 기준만 바뀐다.
     ② 재고 조정 — 차이만큼 조정행(A) + 이력.
   ★입수수량을 먼저 저장한다. 나중에 하면 조정 이력에 옛 입수수량이 박힌다. */
function save(){
  if (!ROWS.length){ alertBox('먼저 목록을 조회해 주세요.', '⚠️'); return; }
  var wide = wideOn();   /* 전 창고 펼치기 — 고친 창고마다 (2026-12-19) */
  if (!wide && !gel('adjWh').value){ alertBox('조정할 창고를 고르세요 — 전 창고 합계로는 조정할 수 없습니다.', '⚠️'); return; }
  if (wide && !_whQ){ alertBox('창고별 재고를 아직 못 불러왔습니다 — 잠시 뒤 다시 저장하세요.', '⚠️'); return; }

  var packs = [], rows = [];
  for (var i = 0; i < ROWS.length; i++){
    var r    = ROWS[i];
    if (wide){ var pw = nvl(r.packQty) < 1 ? 1 : nvl(r.packQty), spw = function(q){ var g = q < 0 ? -1 : 1, b = g * Math.floor(Math.abs(q) / pw); return [b, q - b * pw]; };
      if (gel('tr' + i)) wdDiffs(i).forEach(function(x){ var bb = spw(x.bef), aa = spw(x.aft);
        rows.push({ _wh:x.k, prodSeq:r.prodSeq, prodCd:r.prodCd, prodNm:(r.prodNm||''), packQty:pw, befQty:x.bef, befBox:bb[0], befEa:bb[1], aftBox:aa[0], aftEa:aa[1] }); });
      continue; }
    var pack = curPack(i);
    var aBox = nvl(gel('bx'+i).value), aEa = nvl(gel('ea'+i).value);

    // ① 입수수량이 바뀐 줄
    if (pack !== (nvl(r.packQty) < 1 ? 1 : nvl(r.packQty)))
      packs.push({ prodSeq:r.prodSeq, packQty:pack });

    /* 창고별로 고친 줄(본사재고 · 2026-12-19) — 창고마다 따로 한 줄씩. 합계가 같아도(창고끼리 옮겨 맞춤) 보낸다 */
    if (r._wh && grpOn()){
      /* 수정BOX·EA 를 창 밖에서 따로 고친 몫 = (칸 합계) − (고른 묶음의 창고별 수정 반영 합계) → 묶음 첫 창고(본사 = 기본창고)에 더한다 */
      var cgw = grpWhs(), mq = _whQ ? (_whQ[String(r.prodCd)] || {}) : {}, expT = befOf(r);
      Object.keys(r._wh).forEach(function(k){ if (cgw.indexOf(k) >= 0) expT += r._wh[k].aft - r._wh[k].bef; });
      var extra = aBox * pack + aEa - expT, sw = adjSaveWh();
      if (extra && sw){ var e0 = r._wh[sw] || { bef: (mq[sw] || 0), aft: (mq[sw] || 0) }; r._wh[sw] = { bef: e0.bef, aft: e0.aft + extra }; }
      Object.keys(r._wh).forEach(function(k){ var x = r._wh[k], sp = function(q){ var g = q < 0 ? -1 : 1, b = g * Math.floor(Math.abs(q) / pack); return [b, q - b * pack]; }, bb = sp(x.bef), aa = sp(x.aft);
        rows.push({ _wh:k, prodSeq:r.prodSeq, prodCd:r.prodCd, prodNm:(r.prodNm||''), packQty:pack, befQty:x.bef, befBox:bb[0], befEa:bb[1], aftBox:aa[0], aftEa:aa[1] }); });
      continue;
    }
    // ② 재고가 바뀐 줄 — 안 고쳤으면 보내지 않는다
    if (aBox * pack + aEa - befOf(r) === 0) continue;
    rows.push({ prodSeq:r.prodSeq, prodCd:r.prodCd, prodNm:(r.prodNm||''), packQty:pack,   /* prodNm = 승인 요청 목록 표시용(서버 저장은 안 쓴다) */
                befQty:befOf(r), befBox:nvl(r.boxQty), befEa:nvl(r.eaQty),   /* befOf = 실사 시점을 고른 줄이면 그 기준 (2026-11-23) */
                aftBox:aBox, aftEa:aEa });
  }

  if (!packs.length && !rows.length){ alertBox('고친 줄이 없습니다.', 'ℹ️'); return; }

  var post = function(url, body){
    return fetch(CTX + url, { method:'POST', headers:{'Content-Type':'application/json'},
                              credentials:'same-origin', body: JSON.stringify(body) })
             .then(function(r){ return r.json(); });
  };

  var go = function(){
    gel('btnSave').disabled = true;
    busy(true, '저장하는 중입니다…');            /* ★모래시계 (2026-08-19) — load() 가 이어서 제 문구로 갈아끼운다 */

    // 입수수량 먼저 → 그 다음 재고 조정
    var step1 = packs.length ? post('/prod/packQtySave.do', { rows: packs })
                             : Promise.resolve({ result:'OK', cnt:0 });

    step1.then(function(d1){
      if (!d1 || d1.result !== 'OK') throw new Error((d1 && d1.message) || '입수수량 저장 실패');
      if (!rows.length) return { result:'OK', cnt:0, _skip:true };
      /* 창고마다 따로 보낸다(창고별 수정 · 2026-12-19) — 한 번이라도 승인 요청(REQ)이면 REQ, 건수는 더한다 */
      var g = {}, ord = []; rows.forEach(function(x){ var k = x._wh || adjSaveWh(); delete x._wh; if (!g[k]){ g[k] = []; ord.push(k); } g[k].push(x); });
      var acc = { result:'OK', cnt:0 };
      return ord.reduce(function(p, k){ return p.then(function(){ return post('/prod/stockAdjSave.do',
          { baseDt: gel('baseDt').value, remark: gel('remark').value.trim(), whCd: k, src:'stockAdj', rows: g[k] })
        .then(function(d){ if (!d || (d.result !== 'OK' && d.result !== 'REQ')) return Promise.reject(new Error((d && d.message) || '재고 조정 실패'));
          acc.cnt += (d.cnt || 0); if (d.result === 'REQ') acc.result = 'REQ'; }); }); }, Promise.resolve()).then(function(){ return acc; });
    })
    .then(function(d2){
      gel('btnSave').disabled = false;
      /* ★REQ = 승인 요청으로 쌓였다(관리자가 아닌 직원 · 2026-11-18) — 재고는 아직 그대로다 */
      if (!d2 || (d2.result !== 'OK' && d2.result !== 'REQ')) throw new Error((d2 && d2.message) || '재고 조정 실패');
      var msg = [];
      if (packs.length) msg.push('입수수량 ' + packs.length + '건 저장');
      if (d2.result === 'REQ'){
        msg.push('재고 ' + (d2.cnt || 0) + '건 <b>승인 요청</b>');
        busy(false);
        alertBox(msg.join(' · ') + '<br><span style="font-size:13px;color:#5b6b7a">총괄관리자·부관리자가 승인하면 재고에 반영됩니다.<br>재고는 아직 바뀌지 않았습니다 — 아래 [⏳ 승인 요청]에서 진행을 볼 수 있습니다.</span>', '⏳');
      } else {
        if (rows.length) msg.push('재고 ' + (d2.cnt || 0) + '건 저장');
        toast(msg.join(' · ').replace(/ 저장/g, '') + ' 저장했습니다.');
      }
      load();                                   /* 바뀐 값으로 다시 그린다 */
      reqLoad(); reqBadge();
      /* 조정 이력도 새로 (2026-11-23 — 종전엔 저장해도 아래 이력이 그대로라 방금 넣은 조정이 안 보였다).
         보이는 중이면 바로 읽고, 안 보이면 그 탭을 열 때 읽는다(기억 비움 + 키를 어긋나게) */
      _hisCache = {}; _hisSelKey = '\u0000';
      if (tabNow() !== 'req' && !gel('histBox').classList.contains('off')) hisLoad(true);
    })
    .catch(function(e){
      gel('btnSave').disabled = false;
      busy(false);
      alertBox('저장하지 못했습니다.<br>' + esc(e && e.message ? e.message : ''), '⚠️');
    });
  };

  /* ★★서브코드 줄은 저장하지 않는다 (2026-09-10 신설) ─────────────────────────────
       서브코드(거래처 매칭코드)는 «남의 코드»라 **재고의 주인이 아니다.** 그 줄로 조정하면
       같은 물건의 재고가 주코드와 서브코드로 갈라진다 :
         실측 2026-09-10 14:15 — 조정 +157 이 서브코드 1000791735 로 들어가고
         주코드 9904013072 는 −145 그대로였다. 고친 사람은 고쳤다고 믿는다.
       ⚠**[출고반영 재집계]로도 안 고쳐진다** — 그 버튼은 출고 원천(발주현황표·정산서)만 다시 만든다.
     ★막는 곳은 서버(stockAdjSave)다 — 여기는 «저장 전에 먼저 알려 주는» 편의다(매입과 같은 꼴).
     ★바꿔 주지 않는다 — 조정은 <앞수량·뒷수량>이 짝이라 코드만 옮기면 주코드 현재고와 어긋난다.
       대신 주코드를 알려 주고, 그 줄을 화면에서 찾아 준다(검색칸에 넣어 준다). */
  var subBad = [];
  rows.forEach(function(r){
    var sb = _subOf[String(r.prodCd)];
    if (sb && sb.prodCd && String(sb.prodCd) !== String(r.prodCd)) subBad.push({ sub:r.prodCd, main:sb.prodCd, nm:(sb.prodNm||sb.extItemNm||'') });
  });
  if (subBad.length){
    var h = subBad.map(function(s){
      return '<div style="margin:4px 0"><b style="color:#c0392b">' + esc(s.sub) + '</b> (서브)'
           + ' &nbsp;→&nbsp; 주코드 <b style="color:#1f7a4d">' + esc(s.main) + '</b>'
           + (s.nm ? ' <span style="color:#5b6b7a;font-size:12.5px">' + esc(s.nm) + '</span>' : '') + '</div>';
    }).join('');
    var one = subBad[0];
    if (window._confirmBox){
      window._confirmBox({
        icon: '⚠️',
        msg: '<div style="text-align:left; line-height:1.6">서브코드 줄은 <b>재고조정을 할 수 없습니다.</b>'
           + '<div style="margin:8px 0;font-size:12.5px;color:#5b6b7a">서브코드로 조정하면 같은 물건의 재고가 <b>두 코드로 갈라집니다</b>'
           + ' — 조정한 수량이 주코드 재고에는 안 잡힙니다.</div>' + h
           + '<div style="margin-top:8px;font-size:12.5px;color:#5b6b7a">주코드 줄에서 다시 조정해 주세요.</div></div>',
        okText: '주코드 찾기',
        /* [주코드 찾기] — 검색칸에 주코드를 넣고 그 줄만 불러 준다(목록을 다시 뒤지지 않게) */
        onOk: function(){ var s=gel('findData'); if(s){ s.value=one.main; load(); s.focus(); } }
      });
    } else {
      alertBox('서브코드 줄은 재고조정을 할 수 없습니다 — 주코드 ' + esc(one.main) + ' 줄에서 조정하세요.', '⚠️');
    }
    return;                                   /* 저장하지 않는다 */
  }

  /* ★지난 날짜면 — 그 날짜 «뒤»에 이미 조정이 있는 품목을 먼저 알아본다 (2026-11-23). 있으면 그 조정도 그대로 더해져,
     같은 실사를 오늘 자로 이미 넣어 둔 품목이면 두 번 맞추는 셈이 된다. 한 번 읽고 save() 를 다시 부른다(save._later) */
  if (_pastDt && rows.length && !save._later){
    busy(true, mdTxt(_pastDt) + ' 뒤의 조정이 있는지 보는 중…');
    var nd = d10add(_pastDt, 1);
    Promise.all(rows.slice(0, 40).map(function(r){
      return fetch(CTX + '/prod/stockAdjHisList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin',
                    body:'dtFrom=' + encodeURIComponent(nd) + '&prodSeq=' + encodeURIComponent(r.prodSeq) })
        .then(function(x){ return x.json(); }).then(function(d){ return { r:r, h:(d && d.data) || [] }; }).catch(function(){ return { r:r, h:[] }; });
    })).then(function(res){ busy(false); save._later = res.filter(function(x){ return x.h.length; }); save(); });
    return;
  }
  var later = save._later || []; save._later = null;

  var lines = [];
  if (_pastDt && rows.length){
    lines.push('📅 <b>지난 날짜 조정</b> — 입력한 수량이 <b>' + mdTxt(_pastDt) + ' 하루 끝 재고</b>가 되고, 그 뒤 입출고는 그대로 이어서 계산됩니다.');
    if (_nowQ){ var ex = rows.slice(0, 3).map(function(r){ var nw = _nowQ[String(r.prodSeq)]; if (nw == null) return ''; var df = nvl(r.aftBox) * nvl(r.packQty) + nvl(r.aftEa) - nvl(r.befQty);
        return esc(r.prodCd) + ' 지금 ' + nw + ' → <b>' + (nw + df) + '</b>'; }).filter(function(x){ return x; });
      if (ex.length) lines.push('<span style="font-size:12.5px;color:#3d4d5c">저장하면 오늘 재고 : ' + ex.join(' · ') + (rows.length > 3 ? ' …' : '') + '</span>'); }
    var setR = rows.filter(function(x){ var o = null; ROWS.forEach(function(r){ if (r.prodSeq === x.prodSeq) o = r; }); return o && o._bef != null; });
    if (setR.length) lines.push('<span style="font-size:12.5px;color:#7a5200">⏱ 실사 시점을 고른 품목 ' + setR.length + '개 — 그날 입출고 중 «실사 뒤» 것은 조정 뒤에 이어서 반영됩니다(조정 전 수량 = 실사 때 장부 재고).</span>');
    if (later.length) lines.push('<span style="font-size:12.5px;color:#b23b3b">⚠ ' + mdTxt(_pastDt) + ' <b>뒤에 이미 조정이 있는 품목</b> ' + later.length + '개 — '
      + later.slice(0, 3).map(function(x){ var h = x.h[0]; return esc(x.r.prodCd) + ' (' + esc(String(h.baseDt).slice(4,6) + '/' + String(h.baseDt).slice(6,8)) + ' ' + (nvl(h.diffQty) > 0 ? '+' : '') + nvl(h.diffQty) + (x.h.length > 1 ? ' 외 ' + (x.h.length - 1) + '건' : '') + ')'; }).join(', ')
      + (later.length > 3 ? ' …' : '') + '<br>그 조정도 그대로 더해집니다. 같은 실사를 이미 오늘 자로 넣어 둔 것이면, 아래 조정 이력에서 그 조정을 먼저 되돌린 뒤 저장하세요.</span>');
  }
  if (packs.length) lines.push('입수수량 <b>' + packs.length + '건</b> — 환산 기준만 바뀝니다(재고 그대로).');
  var needAppr = (_req.ready && !_req.admin);        /* 직원 = 승인 요청 (서버가 최종 판정 — 화면은 문구만 맞춘다) */
  if (rows.length)  lines.push('재고 <b>' + rows.length + '건</b> 을 <b>'
                             + esc(gel('baseDt').value) + '</b> 자로 ' + (needAppr ? '조정하도록 <b style="color:#8a5a00">승인 요청</b>합니다.' : '조정합니다.'));
  if (rows.length && needAppr) lines.push('<span style="font-size:12.5px;color:#5b6b7a">총괄관리자·부관리자가 승인해야 재고에 반영됩니다(그 전엔 재고 그대로).</span>');
  /* 이미 승인 대기 중인 품목을 또 올리면, 둘 다 승인될 때 증감이 두 번 들어간다 — 미리 알린다 */
  var dupP = rows.filter(function(r){ return _req.pend[String(r.prodSeq)]; });
  if (dupP.length) lines.push('<span style="font-size:12.5px;color:#b23b3b">⚠ 이미 <b>승인 대기 중</b>인 품목 ' + dupP.length + '개 ('
                             + dupP.slice(0,3).map(function(r){ return esc(r.prodCd); }).join(', ') + (dupP.length>3 ? ' …' : '')
                             + ') — 둘 다 승인되면 증감이 <b>두 번</b> 반영됩니다. 앞 요청을 취소·반려한 뒤 올리는 것이 안전합니다.</span>');

  if (window._confirmBox){
    window._confirmBox({
      icon: '❓',
      msg: '<div style="text-align:left; line-height:1.7">' + lines.join('<br>') + '</div>',
      okText: (rows.length && needAppr) ? '승인 요청' : '저장',
      onOk: go
    });
  } else go();
}

/* ══ 승인 요청 (2026-11-18 사용자 「총괄관리자 및 부관리자가 승인해야 저장되게 — 작성 후 승인이 돼야 저장」) ══════════
   · 직원이 [승인 요청]을 누르면 서버(stockAdjSave)가 재고를 바꾸지 않고 요청으로 쌓는다(result 'REQ').
   · 총괄관리자·부관리자는 여기서 [✔ 승인] → 그때 종전 저장이 그대로 돈다(조정행 + 조정 이력 · 등록자 = 요청한 사람 · 사유 끝에 「(승인 ○○)」).
     [✖ 반려]는 사유를 적는다. 요청한 본인은 대기 중인 제 요청을 [요청 취소] 할 수 있다.
   · 관리자가 직접 누른 [수정저장]은 요청을 거치지 않고 바로 반영된다.
   · 반영되는 것은 요청 때의 «전 → 후 차이(증감)» 다 — 요청과 승인 사이에 출고가 더 나가도 증감은 같다(줄을 펼치면 보인다).
   · 누가 관리자인지는 서버가 준다(_req.admin) — 화면은 단추·문구만 맞추고, 막는 것은 전부 서버다.
   · 요청 목록을 못 받으면(옛 서버 · 표 없음) 상자를 숨기고 종전 화면 그대로 둔다. */
var _req = { ready:false, admin:false, me:'', list:[], open:{}, pend:{}, fold:false };
function reqItems(q){ try{ var a = JSON.parse(q.payload || '[]'); return (a && a.length) ? a : []; }catch(e){ return []; } }
/* 요청 줄의 상품명 (2026-11-25 사용자 「상품명 확인해줘요」) — 상품코드등록에서 올린 요청은 상품명이 안 실려 와 빈칸이었다(그쪽도 이제 싣는다).
   실린 이름이 없으면 상품 목록(_pm, prodSeq) → 지금 읽은 재고 목록(_ALL) 차례로 찾는다 */
function reqNm(it){ if (!it) return ''; if (it.prodNm) return it.prodNm; var o = _pm[it.prodSeq]; if (o && o.prodNm) return o.prodNm;
  for (var i = 0; i < _ALL.length; i++){ var r = _ALL[i]; if (String(r.prodSeq) === String(it.prodSeq) || (it.prodCd && String(r.prodCd) === String(it.prodCd))) return r.prodNm || ''; } return ''; }
function reqAft(it){ var p = nvl(it.packQty) < 1 ? 1 : nvl(it.packQty); return nvl(it.aftBox) * p + nvl(it.aftEa); }
function reqLoad(say){
  var all = gel('reqAll') && gel('reqAll').checked;
  fetch(CTX + '/prod/stockAdjReqList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
        credentials:'same-origin', body:'pendOnly=' + (all ? '' : 'Y') })
    .then(function(r){ if(!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
    .then(function(d){
      if (!d || d.result !== 'OK') throw new Error((d && d.message) || '');
      _req.ready = true; _req.admin = (d.admin === 'Y'); _req.me = String(d.me || ''); _req.list = d.data || []; _req.mine = d.mine || [];
      _req.pend = {};
      _req.list.forEach(function(q){ if (q.statGb === 'P') reqItems(q).forEach(function(it){ if (reqAft(it) - nvl(it.befQty) !== 0) _req.pend[String(it.prodSeq)] = 1; }); });
      reqRender();
      if (say) toast('승인 요청 목록을 다시 읽었습니다.');
    })
    .catch(function(){ _req.ready = false; tabPaint(); reqRole(); });   /* 승인 요청을 못 받으면 조정 이력만 (tabPaint) */
}
/* 역할에 맞춰 저장 단추 이름을 바꾼다 — 직원 = 「승인 요청」 */
function reqRole(){
  var b = gel('btnSave'); if (!b) return;
  var need = (_req.ready && !_req.admin);
  b.textContent = need ? '승인 요청' : '수정저장';
  b.title = need ? '고친 줄을 승인 요청으로 올립니다 — 총괄관리자·부관리자가 승인하면 재고에 반영됩니다(입수수량은 바로 저장).'
                 : (_req.ready ? '고친 줄을 바로 저장합니다(관리자). 직원이 올린 요청은 아래 [⏳ 승인 요청]에서 승인합니다.' : '');
}
function reqFold(){ _req.fold = !_req.fold; reqRender(); }
/* ── 탭 (2026-11-19 사용자 「탭 두 개로 승인요청 · 조정이력 — 기본은 승인요청 탭」) ──
   _tab = 'req'(승인 요청 — 기본) | 'his'(조정 이력). 화면을 열 때마다 승인 요청부터(기억하지 않는다 — 사용자가 정한 기본).
   · 다른 탭을 누르면 그 상자로 바꾸고, 켜진 탭을 다시 누르면 종전의 접기/펼치기(reqFold · hisToggle).
   · 조정 이력은 처음 열 때 한 번 저절로 조회한다(종전엔 [이력조회]를 눌러야 했다).
   · 서버가 승인 요청을 못 주면(옛 서버 · 표 없음 — _req.ready=false) 조정 이력만 보이고 승인 요청 탭은 감춘다.
   · 높이 막대(adjGrip)는 «지금 보이는 탭의 표»를 늘리고 줄인다 — tabWrap()/tabBox(). */
var _tab = 'req';
function tabNow(){ if (_tab === 'sel' && !_hisSel) _tab = 'his'; return _req.ready ? _tab : (_tab === 'sel' ? 'sel' : 'his'); }   /* 'sel' = 고른 코드 이력 (2026-11-23) — 상자는 조정 이력 것을 같이 쓴다 */
function tabBox(){ return gel(tabNow() === 'req' ? 'reqBox' : 'histBox'); }
function tabWrap(){ return gel(tabNow() === 'req' ? 'reqWrap' : 'hisWrap'); }
function tabPaint(){
  var rq = gel('reqBox'), hs = gel('histBox'); if (!rq || !hs) return;
  var t = tabNow();
  rq.style.display = (t === 'req') ? '' : 'none';
  hs.style.display = (t !== 'req') ? '' : 'none';
  var ht = gel('hisTab'); if (ht) ht.classList.toggle('on', t === 'his');
  [].forEach.call(document.querySelectorAll('.htab .tb.selt'), function(b){ b.classList.toggle('on', t === 'sel'); });
  var r2 = gel('reqTab2'); if (r2) r2.style.display = _req.ready ? '' : 'none';
  if (t === 'his' && !hs.classList.contains('off') && gel('hisBody').children.length <= 1 && !tabPaint._his){ tabPaint._his = true; hisLoad(); }   /* 처음 열 때 한 번 */
  else if (t !== 'req' && !hs.classList.contains('off') && _hisSelKey !== hisSelKey()) hisShow();   /* 전체 ↔ 고른 코드 탭을 바꿨거나, 다른 탭을 보는 동안 고른 코드가 바뀌었다 */
}
function tabGo(t){
  if (t === 'sel' && !_hisSel){ toast('위 목록에서 상품 줄을 누르면 그 코드의 조정 이력을 봅니다.'); return; }
  if (t === tabNow()){ if (t === 'req') reqFold(); else hisToggle(); return; }   /* 켜진 탭 = 접기/펼치기 */
  _tab = t; tabPaint();
  var v = (typeof adjGripGet === 'function') ? adjGripGet() : 0; if (v && typeof adjGripSet === 'function') setTimeout(function(){ adjGripSet(v, true); }, 0);   /* 고른 높이를 새 탭 표에도 */
}
/* ── 내 요청 결과 띠 (2026-11-18 「요청한 직원에게도 승인/반려 결과 알림 표시」) ──
   내가 올린 요청 중 승인·반려됐는데 아직 [확인했습니다]를 안 누른 것. 표(대기 목록)와 따로 늘 보인다 — 「끝난 요청도」를 안 켜도.
   [확인했습니다] = /prod/stockAdjReqSeen.do → 띠와 메뉴 배지가 사라진다(요청 기록은 「끝난 요청도」에 그대로 남는다). */
function reqMineRender(){
  var el = gel('reqMine'); if (!el) return;
  var M = _req.mine || [];
  if (!M.length){ el.style.display = 'none'; el.innerHTML = ''; return; }
  var rej = M.filter(function(q){ return q.statGb !== 'A'; }).length, nIt = 0;
  var body = M.map(function(q){
    /* 그 요청에 든 상품 — 실제로 바뀌는 줄만(증감 0 은 뺀다). 승인 = 그만큼 재고에 반영된 상품 · 반려/취소 = 반영 안 된 상품 */
    var its = reqItems(q).filter(function(it){ return reqAft(it) - nvl(it.befQty) !== 0; });
    var n = Math.max(1, its.length), rs = n > 1 ? ' rowspan="' + n + '"' : ''; nIt += its.length;
    var st = (q.statGb === 'A') ? '✅ 승인' : (q.statGb === 'R' ? '↩ 반려' : '✖ 취소(관리자)');
    var who = esc(q.apprUserNm || q.apprUser) + ' <span class="dim">' + esc(String(q.apprDttm || '').slice(5, 16)) + '</span>';
    var note = (q.statGb === 'A') ? ('재고 반영' + (q.batchNo ? ' <span class="dim" title="조정 이력의 저장묶음 번호">' + esc(q.batchNo) + '</span>' : ''))
             : ((q.apprMemo ? '<span class="why">' + esc(q.apprMemo) + '</span>' : '<span class="dim">(사유 없음)</span>') + ' <span class="dim">· 재고 반영 안 됨</span>');
    function prod(it){
      if (!it) return '<td class="dim">—</td><td class="nm dim">(상품 내역 없음)</td><td class="r">—</td><td class="r">—</td><td class="r">—</td>';
      var bef = nvl(it.befQty), aft = reqAft(it), df = aft - bef;
      var pk = nvl(it.packQty) < 1 ? 1 : nvl(it.packQty);   /* BOX · EA 로 나눠 보이기 (2026-12-19) — 입수 2 이상만 */
      var be = function(q){ if (pk <= 1) return ''; var g = q < 0 ? -1 : 1, bb = g * Math.floor(Math.abs(q) / pk); return '<div class="rq-be">BOX ' + bb + ' · EA ' + (q - bb * pk) + '</div>'; };
      return '<td>' + esc(it.prodCd) + '</td><td class="nm">' + esc(reqNm(it)) + (pk > 1 ? '<div class="rq-be">입수 ' + pk + '</div>' : '') + '</td><td class="r">' + bef + be(bef) + '</td><td class="r">' + aft + be(aft) + '</td>'
           + '<td class="r"><span class="diff ' + (df > 0 ? 'up' : 'dn') + '">' + (df > 0 ? '+' : '') + df + '</span></td>';
    }
    var h = '<tr class="rm-first ' + esc(q.statGb) + '"><td class="c"' + rs + '>#' + esc(q.reqSeq) + '</td><td class="c ' + esc(q.statGb) + '"' + rs + '><span class="st">' + st + '</span></td>'
          + prod(its[0])
          + '<td class="wr"' + rs + '>' + esc(q.remark) + '</td><td' + rs + '>' + who + '</td><td class="wr"' + rs + '>' + note + '</td></tr>';
    for (var i = 1; i < its.length; i++) h += '<tr class="' + esc(q.statGb) + '">' + prod(its[i]) + '</tr>';
    return h;
  }).join('');
  el.className = rej ? 'rej' : ''; el.style.display = '';
  el.innerHTML = '<div class="rm-hd"><b>📬 내 요청 결과 ' + M.length + '건</b>'
    + '<span class="dim" style="font-size:12px">' + (nIt ? '상품 ' + nIt + '개 · ' : '') + (rej ? '반려된 요청은 사유를 보고 고쳐서 다시 올려 주세요.' : '승인된 요청은 재고에 반영됐습니다.') + '</span>'
    + '<span style="flex:1"></span><button type="button" class="btn ghost" style="height:26px" onclick="reqSeen();" title="확인하면 이 알림과 메뉴의 배지가 사라집니다(요청 기록은 「끝난 요청도」에서 계속 볼 수 있습니다)">확인했습니다</button></div>'
    + '<div class="rm-grid"><table><thead><tr><th style="width:52px">번호</th><th style="width:96px">결과</th><th style="width:110px">상품코드</th><th>상품명</th>'
    + '<th class="r" style="width:74px">전</th><th class="r" style="width:74px">후</th><th class="r" style="width:74px">증감</th>'
    + '<th>요청 사유</th><th style="width:140px">처리</th><th>반려 사유 · 반영</th></tr></thead><tbody>' + body + '</tbody></table></div>';
}
function reqSeen(){
  fetch(CTX + '/prod/stockAdjReqSeen.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'' })
    .then(function(r){ return r.json(); })
    .then(function(d){
      if (!d || d.result !== 'OK'){ alertBox('확인 처리하지 못했습니다.<br>' + esc((d && d.message) || ''), '⚠️'); return; }
      _req.mine = []; reqMineRender(); reqLoad(); reqBadge();
    })
    .catch(function(){ alertBox('확인 처리하지 못했습니다.', '⚠️'); });
}
/* 셸 메뉴의 빨간 배지(승인 대기 건수)를 바로 다시 — 요청·승인·반려·취소 직후 30초를 기다리지 않게 (2026-11-18) */
function reqBadge(){ try{ if (parent && parent !== window && typeof parent.konetEmpBadge === 'function') parent.konetEmpBadge(); }catch(e){} }
function reqRender(){
  var box = gel('reqBox'), body = gel('reqBody'); if (!box || !body) return;
  reqRole();
  var L = _req.list, nP = L.filter(function(q){ return q.statGb === 'P'; }).length;
  tabPaint();   /* 보일지는 탭이 정한다 (2026-11-19) — 종전엔 늘 보였다 */
  box.classList.toggle('none', !L.length);
  box.classList.toggle('off', _req.fold);
  gel('reqCnt').textContent = nP ? (' ' + nP + '건 대기') : '';
  gel('reqTab').classList.toggle('pend', nP > 0);
  var c2 = gel('reqCnt2'), t2 = gel('reqTab2'); if (c2) c2.textContent = nP ? (' ' + nP + '건 대기') : ''; if (t2) t2.classList.toggle('pend', nP > 0);   /* 조정 이력 탭을 보는 중에도 대기 건수 */
  gel('reqHint').innerHTML = !L.length ? '승인 대기 중인 요청이 없습니다.'
      : (_req.admin ? (nP ? '<b style="color:#8a5a00" title="요청 때의 「전 → 후」 차이입니다 — 그 뒤 출고가 더 나갔으면 승인 뒤 재고는 그만큼 다릅니다">승인하면 상품마다 <u>증감</u>만큼 재고에 반영됩니다</b>' : '대기 중인 요청이 없습니다.')
                    : '총괄관리자·부관리자가 승인하면 상품마다 증감만큼 재고에 반영됩니다.');
  var ST = { P:'승인 대기', A:'승인', R:'반려', C:'요청 취소' };
  reqMineRender();
  body.innerHTML = L.map(function(q){
    var k = String(q.reqSeq), d = nvl(q.diffSum), mine = (String(q.reqUser) === _req.me), sg = esc(q.statGb);
    var act = '';
    if (q.statGb === 'P'){
      if (_req.admin) act += '<button type="button" class="rq-ok" onclick="reqAct(' + k + ',\'A\')">✔ 승인</button>'
                           + '<button type="button" class="rq-no" onclick="reqAct(' + k + ',\'R\')">✖ 반려</button>';
      if (mine)       act += '<button type="button" class="rq-cx" onclick="reqAct(' + k + ',\'C\')">요청 취소</button>';
      if (!act)       act = '<span class="dim">승인 대기</span>';
    }
    var done = (q.statGb === 'P') ? '<span class="dim">—</span>'
             : esc(q.apprUserNm || q.apprUser) + ' <span class="dim">' + esc(String(q.apprDttm || '').slice(5, 16)) + '</span>'
               + (q.statGb === 'A' && q.batchNo ? ' <span class="dim" title="조정 이력의 저장묶음 번호">' + esc(q.batchNo) + '</span>' : '')
               + (q.apprMemo ? '<div style="color:#b23b3b;font-size:12px">' + esc(q.apprMemo) + '</div>' : '');
    /* 그 요청의 상품 — 실제로 바뀌는 줄만(증감 0 은 뺀다) */
    var its = reqItems(q).filter(function(it){ return reqAft(it) - nvl(it.befQty) !== 0; });
    var n = Math.max(1, its.length), rs = n > 1 ? ' rowspan="' + n + '"' : '';
    function prod(it){
      if (!it) return '<td class="dim">—</td><td class="nm dim">(상품 내역 없음)</td><td class="r">—</td><td class="r">—</td><td class="r">—</td>';
      var bef = nvl(it.befQty), aft = reqAft(it), df = aft - bef;
      var pk = nvl(it.packQty) < 1 ? 1 : nvl(it.packQty);   /* BOX · EA 로 나눠 보이기 (2026-12-19) — 입수 2 이상만 */
      var be = function(q){ if (pk <= 1) return ''; var g = q < 0 ? -1 : 1, bb = g * Math.floor(Math.abs(q) / pk); return '<div class="rq-be">BOX ' + bb + ' · EA ' + (q - bb * pk) + '</div>'; };
      return '<td>' + esc(it.prodCd) + '</td><td class="nm">' + esc(reqNm(it)) + (pk > 1 ? '<div class="rq-be">입수 ' + pk + '</div>' : '') + '</td><td class="r">' + bef + be(bef) + '</td><td class="r">' + aft + be(aft) + '</td>'
           + '<td class="r"><span class="diff ' + (df > 0 ? 'up' : 'dn') + '">' + (df > 0 ? '+' : '') + df + '</span></td>';
    }
    var h = '<tr class="rq-h ' + sg + '">'
      + '<td class="c"' + rs + '>#' + k + '</td>'
      + '<td class="c"' + rs + '><span class="rq-st ' + sg + '">' + (ST[q.statGb] || sg) + '</span>'
      +   '<span class="rq-sum" title="이 요청의 상품 수 · 증감 합">' + nvl(q.itemCnt) + '건 · 합 ' + (d > 0 ? '+' : '') + d + '</span></td>'
      + prod(its[0])
      + '<td class="wr"' + rs + '>' + esc(q.remark) + (q.src === 'prodcd' ? ' <span class="dim">(상품코드등록)</span>' : '') + '</td>'
      + '<td' + rs + '>' + esc(fmtDt8(q.baseDt)) + '<span class="rq-sum">' + esc(q.whNm || q.whCd || '(기본창고)') + '</span></td>'
      + '<td' + rs + '>' + esc(q.reqUserNm || q.reqUser) + '<span class="rq-sum">' + esc(String(q.reqDttm || '').slice(5, 16)) + '</span></td>'
      + '<td class="wr"' + rs + '>' + done + '</td>'
      + '<td class="c rq-act"' + rs + '>' + act + '</td></tr>';
    for (var i = 1; i < its.length; i++) h += '<tr class="rq-i ' + sg + '">' + prod(its[i]) + '</tr>';
    return h;
  }).join('') || '<tr><td colspan="12" class="rq-empty">승인 대기 중인 요청이 없습니다.</td></tr>';   /* 비어 있어도 표는 보인다 (2026-11-19) */
}
/* 사유를 받는 작은 창(반려) — 브라우저 prompt 는 쓰지 않는다 */
function reqAsk(title, ph, okText, cb){
  var w = document.createElement('div');
  w.style.cssText = 'position:fixed;inset:0;background:rgba(15,23,32,.35);display:flex;align-items:flex-start;justify-content:center;z-index:100000;padding-top:16vh';
  w.innerHTML = '<div style="background:#fff;width:min(460px,92vw);border-radius:12px;box-shadow:0 12px 40px rgba(0,0,0,.3);overflow:hidden">'
    + '<div style="padding:12px 14px;border-bottom:1px solid #eef1f5;font-weight:800">' + title + '</div>'
    + '<div style="padding:14px"><input type="text" id="_rqWhy" maxlength="190" placeholder="' + esc(ph) + '" style="width:100%;height:34px;border:1px solid #cbd5e1;border-radius:6px;padding:0 9px;font-size:13.5px;box-sizing:border-box;font-family:inherit"></div>'
    + '<div style="padding:10px 14px;border-top:1px solid #eef1f5;display:flex;gap:8px;justify-content:flex-end">'
    + '<button type="button" class="btn ghost" id="_rqNo">닫기</button><button type="button" class="btn" id="_rqOk">' + esc(okText) + '</button></div></div>';
  document.body.appendChild(w);
  var inp = w.querySelector('#_rqWhy'), close = function(){ try{ document.body.removeChild(w); }catch(e){} };
  var ok = function(){ var v = String(inp.value || '').trim(); if (!v){ inp.focus(); inp.style.borderColor = '#b23b3b'; return; } close(); cb(v); };
  w.querySelector('#_rqNo').onclick = close; w.querySelector('#_rqOk').onclick = ok;
  inp.onkeydown = function(e){ if (e.keyCode === 13) ok(); if (e.keyCode === 27) close(); };
  setTimeout(function(){ try{ inp.focus(); }catch(e){} }, 30);
}
function reqAct(k, act){
  var q = _req.list.filter(function(x){ return String(x.reqSeq) === String(k); })[0]; if (!q) return;
  var send = function(memo){
    busy(true, act === 'A' ? '승인하고 재고에 반영하는 중입니다…' : '처리하는 중입니다…');
    fetch(CTX + '/prod/stockAdjReqAct.do', { method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin',
          body: JSON.stringify({ reqSeq: Number(k), act: act, memo: memo || '' }) })
      .then(function(r){ return r.json(); })
      .then(function(d){
        busy(false);
        if (!d || d.result !== 'OK'){ alertBox('처리하지 못했습니다.<br>' + esc((d && d.message) || ''), '⚠️'); reqLoad(); return; }
        toast(act === 'A' ? ('승인했습니다 — 재고 ' + nvl(d.cnt) + '건 반영') : (act === 'R' ? '반려했습니다.' : '요청을 취소했습니다.'));
        reqLoad(); reqBadge();
        if (act === 'A'){ if (ROWS.length) load(); if (!gel('histBox').classList.contains('off') && gel('hisBody').children.length > 1) hisLoad(); }
      })
      .catch(function(e){ busy(false); alertBox('처리하지 못했습니다.<br>' + esc(e && e.message ? e.message : ''), '⚠️'); });
  };
  var d = nvl(q.diffSum), who = esc(q.reqUserNm || q.reqUser);
  var sumTxt = '요청 <b>#' + esc(k) + '</b> · ' + who + ' · 품목 <b>' + nvl(q.itemCnt) + '건</b> · 증감 합 <b>' + (d > 0 ? '+' : '') + d + '</b>';
  if (act === 'R'){ reqAsk('✖ 반려 — 요청 #' + esc(k) + ' (' + who + ')', '반려 사유 (요청한 사람에게 보입니다)', '반려', send); return; }
  if (!window._confirmBox){ send(''); return; }
  window._confirmBox({
    icon: act === 'A' ? '✔️' : '❓',
    msg: '<div style="text-align:left; line-height:1.7">' + sumTxt + '<br>'
       + (act === 'A' ? '<b>승인</b>하면 <b>' + esc(fmtDt8(q.baseDt)) + '</b> 자로 재고에 바로 반영됩니다.'
                        + '<br><span style="font-size:12.5px;color:#5b6b7a">반영되는 것은 요청 때의 증감입니다. 잘못 승인했으면 아래 [조정 이력]에서 그 묶음을 되돌릴 수 있습니다.</span>'
                      : '이 요청을 <b>취소</b>합니다(재고는 그대로).') + '</div>',
    okText: act === 'A' ? '승인' : '요청 취소',
    okColor: act === 'A' ? undefined : 'red',
    onOk: function(){ send(''); }
  });
}

/* ── 하단 조정 이력 ──────────────────────────────────────────────── */
function hisToggle(){
  var box = gel('histBox');
  box.classList.toggle('off');   /* 접어도 탭 색은 그대로 — on 은 이제 «켜진 탭» 뜻이다 (2026-11-19) */
  if (!box.classList.contains('off') && gel('hisBody').children.length <= 1) hisLoad();
}

/* ★고른 코드의 조정 이력 (2026-11-22 사용자 「선택코드 조정이력 추가」) — 위 목록에서 줄을 누르면(칸에 들어가도) 그 상품이 «고른 코드»가 된다.
     · 아래 [조정 이력] 탭 줄에 「고른 코드 1000455368 상품명 ✕」 표가 뜨고, 이력은 그 상품 것만 읽는다(서버가 이미 받는 prodSeq 를 얹을 뿐 — 서버 무변경,
       상품코드등록 수정 창의 「이 상품의 조정 이력」과 같은 조회). ★고른 코드일 때는 기간 칸이 비어 있으면 전 기간 — 그 상품이 언제 어떻게 조정됐는지 다 본다.
     · 조정 이력 탭이 보이는 중이면 바로 다시 읽고(모래시계 없이 조용히 · 0.25초 모아서 — 칸을 Tab 으로 넘기며 줄이 바뀔 때마다 서버를 두드리지 않게),
       승인 요청 탭을 보는 중이면 표만 바꿔 두었다가 조정 이력 탭으로 넘어올 때 읽는다(tabPaint).
     · ✕ = 고른 코드 풀기 → 전체 이력. 목록을 다시 조회해도 고른 코드는 남는다(줄 왼쪽 청록 띠). 찾기 칸(#hQ)·[이 줄만 취소]는 그대로 쓴다. */
/* ★2026-11-23 사용자 「해당 조정코드이력 탭 별도 추가로 보여줘」 — 고른 코드 이력을 [조정 이력]과 «따로 선 탭»(sel)으로 뺐다.
     · [조정 이력](his) = 늘 전체 · [🔎 코드 … 이력](sel) = 고른 코드 것만. 줄을 골라도 보던 탭은 그대로이고, 고른 코드 탭의 이름이 바뀌며 반짝인다.
     · 읽은 결과는 탭마다 기억해 두었다가(_hisCache) 탭을 오갈 때 바로 보인다 — [이력조회] · 되돌리기 · 저장 등으로 다시 읽으면 기억은 비운다.
     · 고른 코드 탭을 보는 중에 다른 줄을 고르면 그 코드로 다시 읽는다(종전처럼 0.25초 모아서 · 조용히) */
var _hisSel = null, _hisSelKey = '', _hisSelT = 0, _hisSeq = 0, _hisCache = {};
function hisFilt(){ return tabNow() === 'sel' ? _hisSel : null; }   /* 지금 보는 탭이 거르는 코드 — 전체 탭이면 null */
function hisSelKey(){ var f = hisFilt(); return f ? (f.seqs || [f.prodSeq]).join(',') : ''; }
/* 탭을 바꿨을 때 — 기억한 결과가 있으면 바로, 없으면 읽는다 */
function hisShow(){ var k = hisSelKey(); if (_hisCache.hasOwnProperty(k)){ _his = _hisCache[k]; _hisSelKey = k; hisPaint(); } else hisLoad(false, true); }
function hisSelPaint(flash){
  [].forEach.call(document.querySelectorAll('.htab .tb.selt'), function(el){
    if (!_hisSel){ el.classList.remove('has'); el.innerHTML = ''; return; }
    el.classList.add('has');
    /* ★탭 이름 = 「해당코드 조정이력」 (2026-11-23 사용자 「해당코드 조정이력으로 탭 추가해서」) — 상품명을 길게 늘어놓지 않고 코드만 작게. 상품명은 말풍선에 */
    el.title = '해당코드 조정이력 — ' + _hisSel.prodCd + ' ' + _hisSel.prodNm + (_hisSel.mainCd ? '\n서브코드 줄이라 주코드 ' + _hisSel.mainCd + ' 의 조정 이력도 함께 봅니다' : '') + '\n기간 칸이 비어 있으면 전 기간 · ✕ = 고르기 풀기';
    el.innerHTML = '🔎 해당코드 조정이력 <span class="nm">' + esc(_hisSel.prodCd) + (_hisSel.mainCd ? ' · 주 ' + esc(_hisSel.mainCd) : '') + '</span>' + adjRunPill(adjRunGet(_hisSel.mainSeq != null ? _hisSel.mainSeq : _hisSel.prodSeq)) + '<span class="x" onclick="event.stopPropagation(); hisSelClear();" title="고르기 풀기">✕</span>';
    if (flash && tabNow() !== 'sel'){ el.classList.remove('flash'); void el.offsetWidth; el.classList.add('flash'); }
  });
}
function hisSelGo(){
  clearTimeout(_hisSelT);
  if (tabNow() !== 'sel' || gel('histBox').classList.contains('off')) return;   /* 고른 코드 탭을 안 보는 중 — 그 탭을 열 때 읽는다 */
  _hisSelT = setTimeout(function(){ if (_hisSelKey !== hisSelKey()) hisLoad(true, true); }, 250);   /* 줄만 바꿔 고른 것 — 전체 탭의 기억은 그대로 */
}
function hisPick(i){
  var r = ROWS[i]; if (!r || r.prodSeq == null) return;
  if (_hisSel && String(_hisSel.prodSeq) === String(r.prodSeq)) return;          /* 같은 줄 — 아무 일 없음 */
  /* 서브코드 줄이면 주코드 이력도 같이 (2026-11-23) — 서브 줄은 조정을 막아 두어(주코드에서 조정) 그 줄 이력은 대개 비어 있고, 실제 조정은 주코드에 쌓인다 */
  var sb = _subOf[String(r.prodCd)], mSeq = (sb && sb.prodSeq != null && String(sb.prodSeq) !== String(r.prodSeq)) ? sb.prodSeq : null;
  _hisSel = { prodSeq: r.prodSeq, prodCd: r.prodCd, prodNm: r.prodNm || '', mainSeq: mSeq, mainCd: mSeq != null ? String(sb.prodCd || '') : '',
              seqs: mSeq != null ? [r.prodSeq, mSeq] : [r.prodSeq] };
  var old = document.querySelector('#body tr.pick'); if (old) old.classList.remove('pick');
  var tr = gel('tr' + i); if (tr) tr.classList.add('pick');
  hisSelPaint(true); hisSelGo();
}
/* 줄 고르기는 표 몸통(#body) 한 곳에서 받는다 — 줄을 누르거나, Tab 으로 그 줄의 칸에 들어가거나(focusin).
   줄마다 속성으로 달지 않는다 : onfocusin 은 표준 속성이 아니라 브라우저가 무시하고, 200줄마다 속성 두 개씩이면 그리는 글자만 는다 */
(function(){
  var b = gel('body'); if (!b) return;
  var h = function(e){
    var tr = e.target && e.target.closest ? e.target.closest('tr') : null; if (!tr || !tr.id || tr.id.indexOf('tr') !== 0) return;
    var i = parseInt(tr.id.slice(2), 10); if (i >= 0) hisPick(i);
  };
  b.addEventListener('click', h); b.addEventListener('focusin', h);
})();
function hisSelClear(){
  _hisSel = null;
  var old = document.querySelector('#body tr.pick'); if (old) old.classList.remove('pick');
  var wasSel = (_tab === 'sel');
  hisSelPaint();
  if (wasSel){ _tab = 'his'; tabPaint(); }   /* 고른 코드 탭을 보던 중이면 전체 이력 탭으로 */
}

/* ★「변동 ±d → n」 — 재고 일괄조정에도 (2026-11-25 사용자 「재고 일괄조정 화면에도 같은 표시 넣어줘」 — 품목별재고현황 ② 수불 내역(logi-oh.js stkLedRunMap)·월별 출고현황(somRunCalc)과 같은 셈).
     뜻 = 그 상품의 «가장 최근 조정»으로 맞춰 둔 재고(수정재고)가, 조정한 뒤에 조정일 이전의 입고·출고가 바뀌어(전표 삭제 · 수량 수정 · 정산서 반영) 지금 장부로는 달라져 있다는 알림.
     · 위 목록에서 줄을 고르면 그 상품(서브코드 줄이면 주코드)의 원장 전체를 한 번 읽어(/prod/stockList.do · 품목별재고현황과 같은 주소 · 상품마다 60초) 센다.
     · 어긋나 있으면 ①「🔎 해당코드 조정이력」 탭 이름 옆 ②그 탭의 이력 표에서 최근 조정 줄(원장 줄 번호가 같은 줄)의 「후」 칸 — 두 곳에 빨간 「변동 ±d → n」. 마우스를 대면 설명.
     · 전체 [조정 이력] 탭에는 안 붙인다(상품마다 원장을 읽어야 해서). 맞아 있으면(대부분) 아무 표시도 없다. 못 읽으면 표시 없이 종전 화면.
     · 저장 · 되돌리기 · [이력조회]로 이력을 다시 읽을 때 받아 둔 것을 버린다(hisLoad). 규칙을 바꾸면 세 화면 같이. */
/* ★목록 줄의 「변동」 (2026-11-25 사용자 「목록 줄에도 변동 표시 넣어줘」) — 2천 품목의 원장을 화면이 하나씩 읽을 수는 없어 서버가 한 번에 센다(/prod/stockAdjDrift.do · selectStockAdjDrift).
     어긋난 품목만 온다(운영 138품목 · 1초 안쪽). 목록을 조회할 때마다 다시 읽고, 늦게 오면 줄을 다시 그리지 않고 상품명 옆 자리(#dr줄번호)만 채운다(다시 그리면 치던 수량이 날아간다).
     조회줄 [변동만] = 그 품목만 거른다 · 옆 숫자 = 어긋난 품목 수. 못 읽으면(옛 서버) 표시 없이 종전 화면. 알약·말풍선은 아래 adjRunPill 을 같이 쓴다. */
var _drift = { map: null, busy: false, ver: 0 };
function driftOf(r){ return (_drift.map && r && r.prodSeq != null) ? (_drift.map[String(r.prodSeq)] || null) : null; }
function driftPaint(){
  var c = gel('driftCnt'); if (c) c.textContent = _drift.map ? ('(' + Object.keys(_drift.map).length + ')') : '';
  if (gel('driftOnly') && gel('driftOnly').checked && _ALL.length && gel('chgCnt').textContent === '0'){ applyFilter(); return; }   /* 변동만 보는 중 — 고친 칸이 없을 때만 다시 거른다 */
  ROWS.forEach(function(r, i){ var e = gel('dr' + i); if (e) e.innerHTML = adjRunPill(driftOf(r)); });
}
function driftLoad(){
  if (_drift.busy) return; _drift.busy = true;
  var done = function(map){ _drift.busy = false; if (map){ _drift.map = map; _drift.ver++; } try { driftPaint(); } catch (e) {} };
  try {
    fetch(CTX + '/prod/stockAdjDrift.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'' })
      .then(function(r){ if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
      .then(function(d){
        if (typeof d === 'string') d = JSON.parse(d);
        if (!d || d.result !== 'OK') throw new Error('x');
        var m = {}, rn = function(v){ return Math.round(Number(v) || 0); };
        (d.data || []).forEach(function(x){ if (x.prodSeq == null) return;
          m[String(x.prodSeq)] = { base: rn(x.baseQty), tot: rn(x.curQty), aft: rn(x.adjAft), bef: rn(x.adjBef), dq: rn(x.adjQty), adjSeq: (x.ledgerSeq != null ? String(x.ledgerSeq) : ''), adjDt: String(x.adjDt || '') }; });
        done(m); })
      .catch(function(){ done(null); });
  } catch (e) { done(null); }
}
var _adjRun = {};   /* 상품번호 → { t, m, busy, sig } */
function adjRunCalc(raw){
  raw = raw || []; var L = -1, i;
  for (i = 0; i < raw.length; i++){ var a = raw[i]; if (a && a.ioGb === 'A' && a.adjBef != null && a.adjAft != null){ L = i; break; } }
  if (L < 0) return null;
  var A = raw[L], sg = function(x){ return x ? ((x.ioGb === 'O') ? -(Number(x.qty) || 0) : (Number(x.qty) || 0)) : 0; };
  var tot = 0, post = 0; raw.forEach(function(x){ tot += sg(x); });
  for (i = 0; i < L; i++){ var x = raw[i]; var pre = !!(x && x.ioGb === 'O' && x.srcDttm && A.regDttm && String(x.srcDttm) < String(A.regDttm)); if (!pre) post += sg(x); }   /* 조정할 때 이미 올라와 있던 출고(수정재고에 포함)는 뺀다 */
  var m = { base: Math.round(tot - post), tot: Math.round(tot), aft: Math.round(Number(A.adjAft) || 0), bef: Math.round(Number(A.adjBef) || 0), dq: Math.round(Number(A.qty) || 0),
            adjSeq: (A.ledgerSeq != null ? String(A.ledgerSeq) : ''), adjDt: String(A.trxDt || ''), fix: (A.adjFixYn === 'Y') };   /* fix = 고정된 조정(🔒 · 2026-11-25) — 「변동」이 없다 */
  return m;
}
function adjRunGet(seq){
  if (seq == null || seq === '') return null;
  var k = String(seq), c = _adjRun[k] || (_adjRun[k] = { t: 0, m: null, busy: false, sig: '' });
  if (!c.busy && !(c.t && (Date.now() - c.t) < 60000)){
    c.busy = true;
    var done = function(m){
      var sig = m ? [m.base, m.tot, m.aft, m.adjSeq].join('|') : '', chg = (sig !== c.sig);
      c.m = m; c.sig = sig; c.busy = false; c.t = Date.now();
      if (chg){ try { hisSelPaint(); if (hisFilt() && !gel('histBox').classList.contains('off')) hisPaint(); } catch (e) {} }
    };
    try {
      fetch(CTX + '/prod/stockList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'prodSeq=' + encodeURIComponent(k) })
        .then(function(r){ if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
        .then(function(d){
          if (typeof d === 'string') d = JSON.parse(d);
          done(adjRunCalc((d && d.data) || [])); })   /* 지운 전표를 따로 묻던 것(말풍선의 「바뀐 줄」용)은 그 줄과 함께 뺐다 (2026-11-25) */
        .catch(function(){ done(null); });
    } catch (e) { done(null); }
  }
  return c.m;
}
function adjRunPill(m){
  if (!m || m.base === m.aft || m.fix) return '';
  var n = function(v){ return Math.round(Number(v) || 0).toLocaleString('en-US'); }, df = m.base - m.aft, sd = (df > 0 ? '+' : '') + n(df);
  return '<span class="led-now" style="display:inline-block;cursor:help;margin-left:5px;padding:0 5px;border-radius:9px;background:#fdecea;color:#a6241c;border:1px solid #e7a9a3;font-size:11px;font-weight:800;white-space:nowrap"'
       + ' title="재고조정으로 ' + n(m.aft) + ' 에 맞췄는데, 지금은 ' + n(m.base) + ' 입니다 (재고가 ' + n(Math.abs(df)) + (df < 0 ? ' 줄었습니다' : ' 늘었습니다') + ').&#10;'
       + '조정한 뒤에 그 앞 날짜의 입고·출고가 바뀐 것입니다.&#10;'
       + '실물과 다르면 다시 조정하세요.">변동 ' + sd + ' → ' + n(m.base) + '</span>';
}
/* ⚠최근 조정 줄 밑에 두던 빨간 「조정 뒤 등록」 줄과 말풍선의 「바뀐 줄(추정)」 한 줄은 둘 다 뺐다 (2026-11-25 「그럼 빨간 표는 빼줘」 → 「말풍선의 바뀐 줄(추정)도 빼줘」). */
/* 이력 표의 「후」 칸 — 그 상품의 최근 조정 줄(원장 줄 번호가 같은 줄)에만 */
function adjRunRow(h){
  var m = adjRunGet(h.prodSeq);
  return (m && h.ledgerSeq != null && String(h.ledgerSeq) === m.adjSeq) ? adjRunPill(m) : '';
}
function hisLoad(quiet, keepCache){
  if (!keepCache){ _hisCache = {}; _adjRun = {}; }   /* 저장·되돌리기 뒤에는 「변동」 셈도 다시 */   /* 탭 전환이 아닌 다시 읽기(이력조회·되돌리기·저장 뒤) — 다른 탭의 기억도 낡았다 */
  var p = new URLSearchParams();
  p.append('dtFrom',  gel('hFrom').value || '');
  p.append('dtTo',    gel('hTo').value   || '');
  p.append('regUser', gel('hUser').value.trim());
  var f = hisFilt(), seqs = f ? (f.seqs || [f.prodSeq]) : [null];   /* 해당코드 탭이면 그 코드(+주코드)의 이력만 (2026-11-22 · 2026-11-23 탭으로) */
  var key = hisSelKey(), seq = ++_hisSeq;

  if (!quiet){
    gel('hisBody').innerHTML = '<tr><td colspan="11" class="c dim" style="padding:18px">불러오는 중…</td></tr>';
    busy(true, '조정 이력을 불러오는 중입니다…');   /* ★모래시계 (2026-08-19) */
  }
  Promise.all(seqs.map(function(ps){
      var q = new URLSearchParams(p.toString()); if (ps != null) q.append('prodSeq', ps);
      return fetch(CTX + '/prod/stockAdjHisList.do', {
          method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
          credentials:'same-origin', body: q.toString() })
        .then(function(r){ return r.json(); }); }))
    .then(function(all){
      if (!quiet) busy(false);
      if (seq !== _hisSeq) return;                              /* 그새 다른 줄을 골랐다 — 늦게 온 응답은 버린다 */
      _hisSelKey = key;
      var seen = {}, rows = [];
      all.forEach(function(d){ ((d && d.data) || []).forEach(function(h){ var k = String(h.adjSeq); if (seen[k]) return; seen[k] = 1; rows.push(h); }); });
      if (all.length > 1) rows.sort(function(a, b){ return String(a.regDttm) < String(b.regDttm) ? 1 : (String(a.regDttm) > String(b.regDttm) ? -1 : nvl(b.adjSeq) - nvl(a.adjSeq)); });   /* 두 코드를 합쳤으면 최근 것부터 */
      _his = rows;
      _hisCache[key] = _his;
      hisPaint();
    })
    .catch(function(){ if (!quiet) busy(false); if (seq !== _hisSeq) return; alertBox('이력을 불러오지 못했습니다.', '⚠️'); });
}

/* ★이력 그리기 (2026-11-19 사용자 「여기에서 코드로 찾고 재고조정값 취소기능도」) — 읽어 온 이력(_his)을 탭 옆 검색 칸(#hQ)으로 걸러 그린다.
   찾기 : 상품코드·상품명. 띄어 쓰면 낱말이 모두 든 줄. 서버에 다시 묻지 않는다.
   단추 : · 묶음에 줄이 하나뿐이면 [되돌리기] 하나(종전 그대로)
          · 한 번에 여러 품목을 저장한 묶음이면 줄마다 [이 줄만 취소], 그 묶음의 (보이는) 첫 줄에 [묶음 N건 되돌리기]도 —
            ★종전엔 묶음 첫 줄에만 [되돌리기]가 있어, 코드로 찾아 그 품목만 물리고 싶어도 묶음이 통째로 내려갔다.
   묶음의 줄 수는 «거르기 전 전체»에서 센다 — 검색으로 한 줄만 보여도 그 묶음이 몇 건짜리인지 단추에 적힌다 */
var _his = [];
/* 조정 이력 전·후 밑 BOX · EA (2026-12-19 「조정이력도 변경」 — 승인 화면과 같은 모양) · 입수 1 이면 안 쓴다 */
function hisBe(h, w){ var pk = nvl(h.packQty); if (pk <= 1) return ''; var b = h[w + 'Box'], e = h[w + 'Ea'];
  if (b == null && e == null){ var q = nvl(h[w + 'Qty']), g = q < 0 ? -1 : 1; b = g * Math.floor(Math.abs(q) / pk); e = q - b * pk; }
  return '<div class="rq-be">BOX ' + nvl(b) + ' · EA ' + nvl(e) + '</div>'; }
function hisPaint(){
  var q = gel('hQ') ? gel('hQ').value.trim().toLowerCase() : '', toks = q ? q.split(/\s+/) : [];
  var size = {}; _his.forEach(function(h){ size[h.batchNo] = (size[h.batchNo] || 0) + 1; });
  var rows = toks.length ? _his.filter(function(h){ var t = (String(h.prodCd || '') + ' ' + String(h.prodNm || '')).toLowerCase(); return toks.every(function(k){ return t.indexOf(k) >= 0; }); }) : _his;
  if (gel('hQCnt')) gel('hQCnt').textContent = toks.length ? (rows.length + '건 / 전체 ' + _his.length + '건') : '';
  if (!rows.length){
    gel('hisBody').innerHTML = '<tr><td colspan="12" class="c dim" style="padding:18px">' + (_his.length ? '「' + esc(q) + '」에 맞는 조정 이력이 없습니다 — 기간을 넓혀 [이력조회] 해 보세요.' : (hisFilt() ? '해당코드 ' + esc(hisFilt().prodCd) + (hisFilt().mainCd ? ' (주코드 ' + esc(hisFilt().mainCd) + ' 포함)' : '') + ' 의 조정 이력이 없습니다.' : '조정 이력이 없습니다.')) + '</td></tr>';
    return;
  }
  var prev = null, selTab = !!hisFilt();   /* 해당코드 탭일 때만 「변동」 (2026-11-25) */
  gel('hisBody').innerHTML = rows.map(function(h){
    var head = (h.batchNo !== prev); prev = h.batchNo;
    var diff = nvl(h.diffQty), n = size[h.batchNo] || 1, bt = '';
    if (n <= 1) bt = '<button type="button" class="undo" onclick="hisCancel(\'' + esc(h.batchNo) + '\')">되돌리기</button>';
    else bt = '<button type="button" class="undo" onclick="hisCancelOne(' + Number(h.adjSeq) + ')" title="이 상품의 조정만 취소합니다 — 같은 묶음의 다른 줄은 그대로">이 줄만 취소</button>'
            + (head ? ' <button type="button" class="undo" onclick="hisCancel(\'' + esc(h.batchNo) + '\')" title="이 저장으로 만든 조정 ' + n + '건을 모두 되돌립니다">묶음 ' + n + '건</button>' : '');
    return '<tr>'
      + '<td>' + (head ? esc(h.batchNo) : '<span class="dim">〃</span>') + '</td>'
      + '<td>' + esc(h.baseDt) + '</td>'
      + '<td' + (h.whCd ? ' title="' + esc(h.whCd) + '"' : '') + ' style="white-space:nowrap">' + (h.whNm ? esc(h.whNm) : '<span class="dim">-</span>') + '</td>'
      + '<td>' + esc(h.prodCd) + '</td>'
      + '<td class="l" style="text-align:left">' + esc(h.prodNm) + (nvl(h.packQty) > 1 ? '<div class="rq-be">입수 ' + nvl(h.packQty) + '</div>' : '') + '</td>'
      + '<td class="r">' + nvl(h.befQty) + hisBe(h, 'bef') + '</td>'
      + '<td class="r" style="white-space:nowrap">' + nvl(h.aftQty) + (selTab ? adjRunRow(h) : '') + hisBe(h, 'aft') + '</td>'
      + '<td class="r"><span class="diff ' + (diff > 0 ? 'up' : 'dn') + '">' + (diff > 0 ? '+' : '') + diff + '</span></td>'
      + '<td class="l" style="text-align:left">' + esc(h.remark) + '</td>'
      /* 등록자 = 이름(아이디는 툴팁) · 빈 값 = 로그인이 끊긴 채 저장된 옛 조정 (2026-09-14) */
      + '<td title="' + esc(h.regUser || '로그인이 끊긴 채 저장됨') + '">' + (h.regUser ? esc(h.regUserNm || h.regUser) : '<span class="dim">(기록 없음)</span>') + '</td>'
      + '<td>' + esc(h.regDttm) + '</td>'
      + '<td class="c" style="white-space:nowrap">' + bt + '</td>'
      + '</tr>';
  }).join('');
}

/* 한 줄만 취소 (2026-11-19) — 그 상품의 조정 한 줄과 짝인 원장 조정행만 내린다. 같은 묶음의 다른 줄은 그대로 */
function hisCancelOne(adjSeq){
  var h = null; _his.forEach(function(x){ if (Number(x.adjSeq) === Number(adjSeq)) h = x; });
  if (!h) return;
  var diff = nvl(h.diffQty);
  var go = function(){
    fetch(CTX + '/prod/stockAdjCancel.do', {
        method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
        credentials:'same-origin', body: 'adjSeq=' + encodeURIComponent(adjSeq) })
      .then(function(r){ return r.json(); })
      .then(function(d){
        if (!d || d.result !== 'OK'){ alertBox('취소하지 못했습니다.<br>' + esc((d && d.message) || ''), '⚠️'); return; }
        toast(esc(h.prodCd) + ' 조정 1건을 취소했습니다.');
        hisLoad();
        if (ROWS.length) load();      /* 위 목록도 바뀐 재고로 다시 그린다 */
      })
      .catch(function(){ alertBox('취소하지 못했습니다.', '⚠️'); });
  };
  if (window._confirmBox){
    window._confirmBox({
      icon: '⚠️',
      msg: '<div style="text-align:left; line-height:1.7">이 상품의 조정 <b>한 줄만</b> 취소합니다.<br>'
         + '<b>' + esc(h.prodCd) + '</b> ' + esc(h.prodNm) + '<br>'
         + '조정 : ' + nvl(h.befQty) + ' → ' + nvl(h.aftQty) + ' (<b>' + (diff > 0 ? '+' : '') + diff + '</b>) · 기준일자 ' + esc(h.baseDt) + '<br>'
         + '<span style="font-size:12.5px;color:#3d4d5c">이 조정행만 내려가 재고가 <b>' + (diff > 0 ? '-' : '+') + Math.abs(diff) + '</b> 만큼 돌아갑니다. 같은 묶음의 다른 줄은 그대로입니다.</span></div>',
      okText: '이 줄만 취소',
      onOk: go
    });
  } else if (confirm('이 상품의 조정 한 줄만 취소할까요?')) go();
}

/* 묶음 되돌리기 — 이력과 짝인 원장 조정행을 함께 내린다 */
function hisCancel(batchNo){
  var go = function(){
    fetch(CTX + '/prod/stockAdjCancel.do', {
        method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
        credentials:'same-origin', body: 'batchNo=' + encodeURIComponent(batchNo) })
      .then(function(r){ return r.json(); })
      .then(function(d){
        if (!d || d.result !== 'OK'){
          alertBox('되돌리지 못했습니다.<br>' + esc((d && d.message) || ''), '⚠️');
          return;
        }
        toast(d.cnt + '건 되돌렸습니다.');
        hisLoad();
        if (ROWS.length) load();      /* 위 목록도 바뀐 재고로 다시 그린다 */
      })
      .catch(function(){ alertBox('되돌리지 못했습니다.', '⚠️'); });
  };

  if (window._confirmBox){
    window._confirmBox({
      icon: '⚠️',
      msg: '<div style="text-align:left; line-height:1.7">'
         + '<b>' + esc(batchNo) + '</b> 묶음을 되돌립니다.<br>'
         + '이 저장으로 만들어진 <b>조정행' + (function(){ var n = 0; _his.forEach(function(x){ if (x.batchNo === batchNo) n++; }); return n > 1 ? ' ' + n + '건' : ''; })() + '이 모두 내려갑니다.</b></div>',
      okText: '되돌리기',
      onOk: go
    });
  } else if (confirm('되돌릴까요?')) go();
}

/* ── 진입하면 바로 목록을 읽는다 (2026-08-20 요청 「리스트조회 버튼 실행 없이」) ──────
   종전에는 [리스트조회]를 눌러야 읽었다. 그렇게 둔 이유가 **조회가 느려서**였는데
   ①원장 집계 인덱스(IX_STOCK_LEDGER_AGG) 를 운영 DB에 넣었고
   ②화면에 그리는 줄을 LIST_MAX 로 끊어 5,800개 입력칸을 한 번에 그리던 것을 없앴다.
   두 가지로 가벼워져 자동으로 돌려도 된다.
   ★[리스트조회] 버튼은 그대로 둔다 — 읽은 뒤에는 화면에서 거르는 용도(applyFilter)로 계속 쓴다.
   ★기준일자 기본값(위 IIFE)이 먼저 들어간 뒤라야 그 날짜로 읽는다 — 순서를 바꾸지 말 것. */
/* ★창고 목록을 먼저 채우고(기본창고 선택) 목록을 읽는다 (2026-09-16 P3). 못 받아오면 창고 없이(전 창고 합계) — 저장은 위 가드가 막는다 */
function adjWhInit(){
  fetch(CTX + '/prod/whList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:'useOnly=Y' })
    .then(function(r){ return r.json(); })
    .then(function(j){ var e=gel('adjWh'), l=(j&&j.data)||[];
      /* ★본사 전체 (2026-12-19 사용자 「A1~A3 본사재고 — 기존 A1 와 같은 역할」) — 본사 창고(본사 = 예 : A1·A2·A3)를 한 창고처럼. 처음 값.
           목록 재고 = 본사 창고 합 · 조정(증감)은 기본창고(A1)에 넣는다 — 저장 때 adjSaveWh() */
      var hq=l.filter(function(w){ return w.hqYn==='Y'; }); _adjDefWh=(l.filter(function(w){ return w.defaultYn==='Y'; })[0]||{}).whCd||'';
      /* 묶음 : 본사(본사 = 예) + 사업장별(어비리 · 장서리 …) — 2026-12-19 */
      _grp = {}; _grpNm = {}; var gOpt = '';
      if (hq.length){ _grp.HQ = hq.map(function(w){ return w.whCd; }); _grpNm.HQ = '본사'; gOpt += '<option value="HQ">본사재고 (' + _grp.HQ.join('·') + ')</option>'; }
      var sites = []; l.forEach(function(w){ var s = String(w.siteNm || '').trim(); if (!s || w.hqYn === 'Y') return; if (sites.indexOf(s) < 0) sites.push(s); });
      sites.forEach(function(s){ var k = 'G:' + s; _grp[k] = l.filter(function(w){ return String(w.siteNm || '').trim() === s; }).map(function(w){ return w.whCd; }); _grpNm[k] = s;
        gOpt += '<option value="' + k + '">' + s + '재고 (' + _grp[k].join('·') + ')</option>'; });
      e.innerHTML='<option value="">(전 창고 합계 — 조회만)</option>' + gOpt + '<option disabled>──────────</option>' + l.map(function(w){ return '<option value="'+w.whCd+'">'+w.whNm+'</option>'; }).join('');
      if (_grp.HQ) e.value='HQ'; else { var d=l.filter(function(w){ return w.defaultYn==='Y'; })[0]||l[0]; if(d) e.value=d.whCd; } })
    .catch(function(){})
    .then(function(){ load(); reqLoad(); });   /* 승인 요청 목록 · 역할(단추 이름) — 2026-11-18 */
}
/* ── 목록 ↔ 조정 이력 높이 막대 (2026-11-18 사용자 「막대 표시로 줄이고 늘리고 기능」) ─────────────────
   목록 표(#adjGrid) 바로 밑 막대. 목록은 남는 높이를 전부 쓰므로(flex:1) 막대는 [조정 이력] 표(#hisWrap) 높이를 바꾼다.
   · 아래로 끌면 목록이 늘고(이력이 줄고) 위로 끌면 목록이 준다 · [▲ 줄이기][▼ 늘리기] = 120px · 더블클릭 = 처음 높이(CSS 24vh~46vh)
   · 높이(이력 표 px)는 localStorage('konetAdjHisH') — 다음에 들어와도 그대로
   · 목록은 110px 아래로, 이력은 60px 아래로 안 줄어든다. 이력이 접혀 있으면(📜 탭) 막대를 건드릴 때 펼친다. */
var ADJ_GRIP_K = 'konetAdjHisH4', ADJ_GRIP_STEP = 120, ADJ_LIST_MIN = 110, ADJ_HIS_MIN = 60;
function adjGripGet(){ try{ var v = parseInt(localStorage.getItem(ADJ_GRIP_K), 10); return v > 0 ? v : 0; }catch(e){ return 0; } }
function adjGripPut(v){ try{ if (v > 0) localStorage.setItem(ADJ_GRIP_K, String(Math.round(v))); else localStorage.removeItem(ADJ_GRIP_K); }catch(e){} }
/* 이력 표 높이를 h 로 건다. 목록이 ADJ_LIST_MIN 아래로 눌리거나 화면 밖으로 넘치면 그만큼 되돌린다. 돌려주는 값 = 실제로 건 높이 */
function adjGripSet(h, auto){
  var w = tabWrap(), g = gel('adjGrid'), wrap = g && g.parentNode; if (!w || !g) return 0;   /* 지금 보이는 탭의 표 (2026-11-19) */
  if (w.offsetParent === null) return 0;   /* 탭을 접어 표가 안 보이면 건드리지 않는다 */
  /* auto = 저장값을 저절로 다시 거는 호출(창 크기·탭 바꿈·처음). 승인 요청이 비어 있으면 빈 표를 키우지 않고 제 높이(머리줄 + 안내 한 줄)로 둔다 —
     손으로 막대를 움직인 호출(auto 없음)은 빈 표라도 그대로 따른다 (2026-11-19 「이 상태에서 작동 안 함」) */
  if (auto && tabNow() === 'req' && !(_req.list && _req.list.length)){ w.style.removeProperty('height'); w.style.removeProperty('min-height'); w.style.removeProperty('max-height'); return 0; }
  function put(v){ w.style.setProperty('height', v + 'px', 'important'); w.style.setProperty('min-height', '0', 'important'); w.style.setProperty('max-height', 'none', 'important'); }
  h = Math.max(ADJ_HIS_MIN, Math.round(h)); put(h);
  var lack = Math.max(0, ADJ_LIST_MIN - g.clientHeight) + Math.max(0, wrap.scrollHeight - wrap.clientHeight);
  if (lack > 0){ h = Math.max(ADJ_HIS_MIN, h - lack); put(h); }
  return h;
}
function adjGripReset(){ ['hisWrap','reqWrap'].forEach(function(id){ var w = gel(id); if (!w) return; w.style.removeProperty('height'); w.style.removeProperty('min-height'); w.style.removeProperty('max-height'); }); adjGripPut(0); }   /* 두 탭 표 모두 처음 높이로 */
(function(){
  var g = gel('adjGrid'); if (!g) return;
  var bar = document.createElement('div'); bar.className = 'agrip'; bar.id = 'adjGrip';
  bar.title = '잡고 아래로 끌면 목록이 늘고(아래 탭 표가 줄고), 위로 끌면 목록이 줄어듭니다 · 더블클릭 = 처음 높이';
  bar.innerHTML = '<i></i><span class="bt"><b data-d="-1" title="목록을 줄이고 조정 이력을 늘립니다">▲ 줄이기</b><b data-d="1" title="목록을 늘리고 조정 이력을 줄입니다">▼ 늘리기</b></span>';
  g.parentNode.insertBefore(bar, g.nextSibling);
  var drag = false;
  function hisOff(){ var b = tabBox(); return !!(b && b.classList.contains('off')); }       /* 지금 보이는 탭이 접혀 있나 */
  function hisH(){ var w = tabWrap(); return w ? w.offsetHeight : 0; }
  function hisToggle(){ if (tabNow() === 'req') reqFold(); else window.hisToggle(); }           /* 막대가 펼칠 때 — 보이는 탭 것을 */
  bar.addEventListener('mousedown', function(e){
    if (e.button !== 0 || (e.target.closest && e.target.closest('b'))) return;
    e.preventDefault();
    if (hisOff()) hisToggle();                      /* 접힌 이력은 막대를 건드리면 펼친다 */
    var sy = e.clientY, h0 = hisH(), last = 0, moved = false;
    drag = true; bar.classList.add('on'); document.body.style.cursor = 'ns-resize';
    function mv(ev){ if (!moved && Math.abs(ev.clientY - sy) < 2) return; moved = true; last = adjGripSet(h0 - (ev.clientY - sy)); }
    function up(){ document.removeEventListener('mousemove', mv); document.removeEventListener('mouseup', up);
                   bar.classList.remove('on'); document.body.style.cursor = ''; if (moved) adjGripPut(last); drag = false; }   /* 안 움직였으면 저장하지 않는다 */
    document.addEventListener('mousemove', mv); document.addEventListener('mouseup', up);
  });
  bar.addEventListener('click', function(e){
    var b = e.target.closest && e.target.closest('b[data-d]'); if (!b) return;
    var d = parseInt(b.getAttribute('data-d'), 10);
    if (hisOff()){ if (d < 0) hisToggle(); return; }   /* 접혀 있으면 목록이 이미 가장 크다 — [줄이기]만 이력을 펼친다 */
    adjGripPut(adjGripSet(hisH() - d * ADJ_GRIP_STEP));
  });
  bar.addEventListener('dblclick', function(e){ if (e.target.closest && e.target.closest('b')) return; adjGripReset(); });
  window.addEventListener('resize', function(){ var v = adjGripGet(); if (v) adjGripSet(v, true); });   /* 창이 작아지면 넘친 만큼만 줄여 보여 준다(저장값은 그대로) */
  var s0 = adjGripGet(); if (s0) setTimeout(function(){ adjGripSet(s0, true); }, 0);
  /* ★목록 높이가 «다른 까닭»으로 바뀌면(승인 요청 상자가 나타남 · 조회줄이 두 줄로 접힘 · 이력 접기) 고른 높이를 다시 맞춘다.
       화면을 열 때 승인 요청 상자는 목록보다 늦게 나타난다 — 그때 한 번만 맞추면 목록이 최소 높이 밑으로 눌린 채 남는다(시연 화면 실측 87px).
       끄는 동안에는 쉬고(저장값이 아직 옛 값이라 손과 싸운다), 표 크기를 바꾸는 일이라 다음 틱으로 미룬다. */
  try{ var pend = false;
       new ResizeObserver(function(){ if (drag || pend) return; pend = true;
         setTimeout(function(){ pend = false; var v = adjGripGet(); if (v && !drag) adjGripSet(v, true); }, 0); }).observe(g);
  }catch(e){}
})();

adjWhInit();
</script>
<%-- 실사 시점 창 (2026-11-23) — 덮개 > .box > .hd(제목줄). 제목줄을 끌면 옮겨지고(ui-popdrag.js) 자리는 다음에도 그대로 · 제목줄 더블클릭 = 가운데로 --%>
<div id="dayPop"></div>
</body>
</html>
