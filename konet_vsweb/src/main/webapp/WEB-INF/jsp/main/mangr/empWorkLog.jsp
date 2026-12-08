<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>직원 업무일지</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창(_alertBox·_confirmBox·_toast) — 브라우저 alert 금지 --%>
<script src="${pageContext.request.contextPath}/assets/vendor/xlsx-js-style/xlsx.bundle.js"></script>   <%-- 📥 엑셀 (전역 XLSX · 없으면 CSV 로 물러선다) --%>
<script src="${pageContext.request.contextPath}/asset/js/ui-popdrag.js?v=20260910b"></script>   <%-- 일지 쓰기 창을 제목줄 잡고 끌어 옮긴다 (대표자 일정과 같은 공용) --%>
<script src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20260828f"></script>   <%-- 날짜 칸 공용 달력 — 넣기만 하면 모든 type=date 에 붙는다(기간은 data-range-to 로 한 달력) --%>
<%--
  직원 업무일지 (2026-11-08 신설 — 사용자 「직원업무일지를 메신저로 보고 있는데, 직원별 업무일지를 한눈에 볼 수 있게」)
    · 셸 「직원관리」 ▸ 직원 메신저 밑 메뉴(logiFrame('empWorkLog')) · 읽기 전용 — 메신저 화면·글은 손대지 않는다.
    · 원천 = 직원 메신저 글(TBL_EMP_MSG, /emp/workLogList.do — 내가 든 방의 글(T)만, 기간은 「보낸 때」 기준). 서버는 글 원문만 주고
      날짜 묶음 나누기는 여기 parseWorkLog() 한 곳이 한다 :
        날짜 줄 = ^\s*(\d{4}[./-])?(\d{1,2})[./-](\d{1,2})\s*(\([^)]{1,4}\))?\s*$   (「11/6」「11.06」「2026-11-06」「11/6(목)」)
          연도가 없으면 보낸 날짜의 연도. 단 보낸 달과 6달 넘게 어긋나면 해를 넘긴 것(12월에 쓴 「1/3」 = 다음 해 · 1월에 쓴 「12/30」 = 지난 해).
        항목 줄 = 날짜 줄 다음부터 다음 날짜 줄·글 끝까지의 빈 줄 아닌 줄 — 머리 번호(「1.」「1)」「1,」「3 」「- 」「• 」, 「3.평택」처럼 공백 없어도)는 떼고 번호는 다시 센다.
        ★등록 시간(보낸 때)이 2026-12-08 이후인 메신저 글은 일지에 안 넣는다(MSG_CUT) · 그 전 글도 날짜 줄·번호 줄이 없고 대화 말투인 글은 뺀다(번호 없는 메모 꼴 일지는 남는다) — parseWorkLog 머리말.
        날짜 줄이 하나도 없는 글 = 보낸 날짜 한 묶음. 같은 직원·같은 날짜가 여러 글에 있으면 합친다(나중 글이 뒤에 · 원문은 둘 다 보인다).
    · 조회 기간 = 일지 날짜(묶음의 날짜) 기준. 서버에는 보낸 때를 앞뒤 14일 넓혀 묻는다(캡처처럼 11/6 에 11/8 일지를 미리 쓰는 경우) — 그 뒤 날짜로 거른다.
    · 격자 = 열 직원 · 행 날짜(최근이 위) · 칸 = 번호 줄 목록 + 「n건」. 칸을 누르면 아래 상세(원문·보낸 때·방). [👤 직원별] 탭 = 한 명의 일지를 날짜 순으로 · 🖨 인쇄(새 창 — iframe 이라 window.print 금지) · 📥 엑셀.
    · ⛔[✏ 작성] 탭은 같은 날 사용자 「작성은 기존대로 메신저에 — 여기 작성은 일단 비활성화」로 숨겼다(WRITE_ON=false · 단추 숨김 + tab('write') 거부, 코드는 그대로). 아래는 켰을 때의 동작.
    · [✏ 작성] 탭(2026-11-08 같은 날 사용자 「직원별 업무일지 작성화면도」) = ★새 표 없이 <메신저 글>로 저장 — 날짜(기본 오늘) + 한 줄에 하나씩 적으면 「11/8\n1. …\n2. …」 꼴 글 하나를 고른 방(내가 든 방)에
      기존 /emp/msgSend.do 로 보낸다(권한·4,000자 한도는 그 서비스 그대로). 그래서 메신저에서도 그대로 보이고 위 parseWorkLog 가 그대로 읽는다 — 원천 하나. 날짜 묶음을 여럿(오늘 한 것·내일 할 것) 붙일 수 있다.
      ⚠고치기·지우기는 없다 — 같은 날짜를 다시 쓰면 <새 글로 덧붙고>(격자는 합쳐 보인다), 지우려면 직원 메신저의 내 글 지우기(안내 문구로 알린다). 보낸 뒤 격자를 다시 읽어 그 칸을 바로 연다.
    ★★[2026-12-07] 여기서 작성 + 줄마다 진행 체크 (사용자 「직원업무일지를 여기서 작성하는것으로 해서 구성해줘」 · 「나열해서 작성했는데 한거 못한거 구분이 안 되는데 대표자 일정처럼 진행체크 버튼 기능」)
      · 위 [✏ 작성](메신저로 보내기)은 걷어 내고 [✏ 내 일지 작성] 탭으로 바꿨다 — 저장 = 새 표 TBL_EMP_WORKLOG(직원 × 날짜 한 줄, docs/sql/20261207_emp_worklog.sql) · /emp/wlList.do · /emp/wlSave.do.
        메신저로는 보내지 않는다(메신저는 대화로 남고, 일지는 여기). 고치기·지우기 = 그 날짜를 다시 열어 고쳐 저장(내용을 다 지우고 저장하면 지운다).
      · ★줄 상태 = 대표자 일정과 같은 규칙 «줄 끝 글자» — 「… 완료」 / 「… 취소」, 아무것도 없으면 미완료(DB 칸을 따로 두지 않는다 · lnParse/lnJoin).
        격자 칸·상세·작성 미리보기의 줄 앞 칩을 누르면 － → 완료 → 취소 → － (내 일지만 · 누르는 즉시 저장 — ckTog). 지난 날짜의 미완료 칩은 주황 테두리.
      · 같은 직원·날짜에 작성 일지가 있으면 그것이 격자에 나오고, 예전 메신저 일지는 상세 아래 「같은 날 메신저 글」로만 보인다. 작성 일지가 없는 칸은 종전대로 메신저 일지(읽기 전용, 💬 표시) —
        내 메신저 일지는 상세의 [📥 옮겨서 체크하기]로 작성 일지로 옮길 수 있다. [⤵ 미완료 가져오기] = 가장 최근 지난 날짜의 내 일지에서 미완료 줄을 이어 붙인다(이미 있는 줄은 빼고).
      · 읽기는 회사 직원 누구나(메신저 일지는 종전대로 내가 든 방만) · 쓰기·체크는 본인 것만(서버가 USER_ID 로 막는다). 표가 없으면 안내 띠 + 메신저 일지만.
      · ★[같은 날] 「대표자일정처럼 여기에서 일자선택하고 작성하게」 — [✏ 내 일지 작성] 탭은 월 달력(calRender · CAL), 날짜 칸을 누르면 쓰기 창(#wPop · wGo/wClose), 줄 앞 네모 = 바로 저장(ckTog 가 WLS·CAL.list 둘 다 고친다).
--%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css">
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; --dim:#6b7a89; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; height:100%; }
  body{ font-family:'Pretendard Variable',Pretendard,'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 12px; height:100vh; display:flex; flex-direction:column; }
  h2{ margin:0 0 4px; font-size:20px; }
  .sub{ color:var(--dim); margin-bottom:10px; font-size:12.5px; }
  .sub b{ color:var(--teal); }
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; margin-bottom:8px; }
  .bar input[type=text], .bar select, .bar input[type=date]{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 10px; font-size:13.5px; background:#fff; font-family:inherit; }
  .bar input[type=text]{ width:220px; }
  .bar select{ max-width:260px; }
  .bar .lb{ color:#37475a; font-size:13px; font-weight:700; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 14px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; white-space:nowrap; }
  .btn:hover{ border-color:var(--teal); }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .btn.qb{ height:29px; padding:0 10px; font-size:12.5px; }
  .btn.qb.on{ background:#e3f2ee; color:#0f6b5e; border-color:#bcd9d1; }
  .btn:disabled{ opacity:.5; cursor:default; }
  .tabs{ display:flex; gap:4px; margin-left:auto; }
  .tabs .tb{ height:34px; padding:0 14px; border:1px solid var(--bd); background:#fff; border-radius:7px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; }
  .tabs .tb.on{ background:#e3f2ee; color:#0f6b5e; border-color:#bcd9d1; }
  /* 요약 카드 */
  .kpis{ display:flex; gap:8px; margin-bottom:8px; flex-wrap:wrap; }
  .kpi{ background:#fff; border:1px solid var(--bd); border-radius:10px; padding:8px 14px; min-width:120px; }
  .kpi .k{ color:var(--dim); font-size:12px; }
  .kpi .v{ font-size:20px; font-weight:800; color:var(--teal); font-variant-numeric:tabular-nums; white-space:nowrap; }
  .kpi .v small{ font-size:12px; color:var(--dim); font-weight:600; margin-left:3px; }
  .cols{ display:flex; flex-direction:column; gap:10px; flex:1; min-height:0; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; overflow:auto; }
  #gridWrap{ flex:1; min-height:160px; }
  /* 상세 칸 높이 — 2026-11-08 사용자 「하단 업무일지 이력은 전부 안 보여주네요」 : 38% 는 글 두 건이면 잘렸다 → 기본 60%,
     머리줄 [⛶ 크게] 를 켜면(.big · localStorage konetWlDtlBig) 격자를 최소(120px)로 줄이고 상세가 나머지 전부(제 안에서 스크롤) */
  #dtl{ flex:0 0 auto; max-height:60%; display:none; }
  #dtl.on{ display:block; }
  .cols.big #dtl{ max-height:none; flex:0 1 auto; }
  .cols.big #gridWrap{ min-height:120px; }
  .dh .bg{ cursor:pointer; color:var(--dim); font-size:12.5px; padding:2px 8px; border:1px solid var(--bd); border-radius:6px; background:#fff; }
  .dh .bg:hover{ color:var(--teal); border-color:#bcd9d1; }
  /* 격자 ↔ 상세 사이 높이 막대 (2026-11-08 사용자 「하단 막대로 위아래 조정 가능하게」 — 품목별재고현황 ①·② 막대와 같은 요령) :
     끌면 격자 높이를 px 로 고정(.cols.fixed · #gridWrap inline height)하고 상세가 나머지를 쓴다 · 더블클릭 = 자동(처음 모양) · localStorage konetWlGridH */
  #dtlGrip{ display:none; flex:0 0 auto; height:12px; margin:-5px 0; cursor:row-resize; position:relative; z-index:2; }
  #dtlGrip:before{ content:""; position:absolute; left:50%; top:4px; width:64px; height:4px; margin-left:-32px; border-radius:2px; background:#bcd9d1; }
  #dtlGrip:hover:before, #dtlGrip.drag:before{ background:var(--teal); }
  #dtlGrip.show{ display:block; }
  .cols.fixed #gridWrap{ flex:0 0 auto; min-height:0; }
  .cols.fixed #dtl{ flex:1 1 auto; max-height:none; min-height:80px; }
  /* 격자 */
  table.g{ border-collapse:separate; border-spacing:0; min-width:100%; font-size:13px; }
  table.g th{ background:#eaf2f0; color:#125a4e; font-weight:700; font-size:15px; border-bottom:1px solid #cfe0da; border-right:1px solid #d8e6e1; padding:9px 8px; text-align:center; position:sticky; top:0; z-index:3; white-space:nowrap; }
  table.g th.dt{ left:0; z-index:4; min-width:128px; }
  table.g th.me{ background:#cfe9e2; color:#0b5a4e; box-shadow:inset 0 -3px 0 var(--teal); } table.g th .meck{ display:inline-flex; align-items:center; justify-content:center; width:18px; height:18px; margin-right:5px; border-radius:4px; background:var(--teal); color:#fff; font-size:12px; vertical-align:1px; } table.g th .mek{ margin-left:4px; font-size:13px; color:#0f6b5e; }
  table.g td.me{ background:#f6fbf9; }   /* 내 열 */
  table.g td.me.wr{ cursor:pointer; } table.g td.me.wr:hover{ background:#e9f5f1; }   /* 칸 전체 = 누르면 쓰기 창 */
  table.g th .cnt{ margin-left:6px; color:#3f6e64; font-weight:600; font-size:13px; }
  table.g th small{ display:block; margin-top:2px; color:#3f6e64; font-weight:600; font-size:13px; }
  table.g td{ border-bottom:1px solid #c9d4de; border-right:1px solid #c9d4de; padding:0; vertical-align:top; min-width:210px; }
  table.g td.dt{ position:sticky; left:0; background:#f7faf9; z-index:2; text-align:center; font-weight:700; padding:10px 8px; min-width:128px; white-space:nowrap; font-variant-numeric:tabular-nums; font-size:15px; }
  table.g td.dt small{ display:block; margin-top:3px; color:#4a5a66; font-weight:600; font-size:13.5px; }
  table.g td.dt.sat{ color:#1f5fbf; }  table.g td.dt.sun{ color:#c0392b; }
  table.g td.empty{ color:var(--dim); padding:30px 0; text-align:center; }
  .cell{ padding:6px 8px 7px; cursor:pointer; min-height:34px; }
  .cell:hover{ background:#f3f8f6; }
  .cell.on{ background:#e6f3f0; box-shadow:inset 3px 0 0 var(--teal); }
  .cell.add{ min-height:40px; } .cell.add .plus{ font-size:12px; font-weight:700; color:#a6b3bf; } .cell.add:hover .plus{ color:var(--teal); }   /* 내 열 빈 칸 = 눌러서 쓰기 */
  .cell .n{ display:inline-block; font-size:11px; font-weight:800; color:#0f6b5e; background:#e3f2ee; border:1px solid #bcd9d1; border-radius:9px; padding:0 7px; margin-bottom:3px; }
  .cell .n.z{ color:#9aa5b1; background:#f2f4f6; border-color:#e1e6eb; }
  .cell ol{ margin:0; padding-left:20px; line-height:1.45; }
  .cell ol li{ white-space:normal; word-break:break-word; }
  .cell ol li.hit{ background:#fff3c4; }
  .cell .more{ color:var(--teal); font-size:12px; margin-left:20px; }
  /* 상세 */
  .dh{ display:flex; gap:10px; align-items:center; padding:9px 14px; border-bottom:1px solid var(--bd); background:#fafbfc; position:sticky; top:0; }
  .dh b{ color:var(--teal); font-size:15px; }
  .dh .x{ margin-left:auto; cursor:pointer; color:var(--dim); font-size:16px; padding:0 6px; }
  .dh .x:hover{ color:var(--red); }
  .src{ padding:10px 14px; border-bottom:1px dashed #e3e8ee; display:flex; gap:14px; }
  .src .meta{ flex:0 0 190px; color:var(--dim); font-size:12.5px; line-height:1.6; }
  .src .meta b{ color:#37475a; display:block; font-size:13px; }
  .src pre{ margin:0; flex:1; white-space:pre-wrap; word-break:break-word; font-family:inherit; font-size:13.5px; line-height:1.55; }
  .src pre .dl{ background:#e3f2ee; color:#0f6b5e; font-weight:800; border-radius:4px; padding:0 4px; }
  /* 직원별 보기 */
  table.e{ border-collapse:collapse; width:100%; font-size:13.5px; }
  table.e th{ background:#eaf2f0; color:#125a4e; font-weight:600; font-size:12.5px; border-bottom:1px solid #cfe0da; border-right:1px solid #d8e6e1; padding:7px 8px; text-align:center; position:sticky; top:0; z-index:2; white-space:nowrap; }
  table.e th:last-child, table.e td:last-child{ border-right:none; }
  table.e td{ border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5; padding:6px 8px; vertical-align:top; }
  table.e td.c{ text-align:center; white-space:nowrap; font-variant-numeric:tabular-nums; }
  table.e td.r{ text-align:right; white-space:nowrap; font-variant-numeric:tabular-nums; }
  table.e td.sat{ color:#1f5fbf; } table.e td.sun{ color:#c0392b; }
  table.e tr.d0 td{ border-top:2px solid #cfe0da; }
  table.e tr.wr{ cursor:pointer; } table.e tr.wr:hover td{ background:#eef7f4; }   /* 내 줄 = 누르면 쓰기 창 */
  table.e td.empty{ color:var(--dim); padding:30px 0; text-align:center; }
  table.e td.meta{ color:var(--dim); font-size:12px; white-space:nowrap; }
  .hint{ color:var(--dim); font-size:12px; margin-left:4px; }
  /* 작성 탭 */
  .wbody{ padding:12px 14px 14px; display:flex; flex-direction:column; gap:10px; max-width:980px; }
  .wrow{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; }
  .wrow .lb{ color:#37475a; font-size:13px; font-weight:700; min-width:58px; }
  .wrow select, .wrow input[type=date]{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 10px; font-size:13.5px; background:#fff; font-family:inherit; }
  .wrow select{ max-width:420px; }
  .wblk{ border:1px solid var(--bd); border-radius:9px; padding:10px 12px; background:#fafcfb; }
  .wblk .x{ cursor:pointer; color:var(--dim); font-size:15px; padding:0 6px; margin-left:auto; }
  .wblk .x:hover{ color:var(--red); }
  .wblk textarea{ width:100%; min-height:132px; margin-top:8px; border:1px solid var(--bd); border-radius:7px; padding:9px 10px; font-size:14px; line-height:1.6; font-family:inherit; resize:vertical; }
  .wblk .has{ color:#b06a00; font-size:12px; }
  .wprev{ margin:0; background:#f3f6f8; border:1px dashed #cfd8e0; border-radius:8px; padding:10px 12px; font-family:inherit; font-size:13.5px; line-height:1.55; white-space:pre-wrap; min-height:60px; color:#37475a; }
  .wprev.e{ color:var(--dim); }
  .wnote{ color:var(--dim); font-size:12.5px; line-height:1.5; }
  /* ★진행 체크 칩 (2026-12-07 — 대표자 일정과 같은 세 상태 : － 미완료 · 완료 · 취소) */
  .ck{ display:inline-block; min-width:32px; height:18px; line-height:16px; padding:0 5px; margin-right:5px; border-radius:9px; border:1px solid #c9d4de; background:#fff;
       color:#9aa5b1; font-size:11px; font-weight:800; text-align:center; vertical-align:1px; user-select:none; }
  .ck.on{ cursor:pointer; } .ck.on:hover{ border-color:var(--teal); color:var(--teal); }
  .ck.ckY{ background:#e3f2ee; border-color:#7cc0ad; color:#0f6b5e; }
  .ck.ckC{ background:#f2f4f6; border-color:#cfd6dd; color:#7a8794; }
  .ck.late{ border-color:#f0b35a; color:#b06a00; }
  li.stY .tx, li.stC .tx{ color:#6b7a89; }
  li.stC .tx{ text-decoration:line-through; text-decoration-color:#aab5c0; }
  .cell .n.dn{ color:#0f6b5e; background:#fff; } .cell .n.lt{ color:#b06a00; background:#fff6e5; border-color:#f0d29a; } .cell .n.ms{ color:#6b7a89; background:#f2f4f6; border-color:#e1e6eb; }
  #noTbl{ display:none; margin-bottom:8px; padding:8px 12px; border:1px solid #f0d29a; background:#fff8e6; color:#8a5a00; border-radius:8px; font-size:13px; }
  .wl{ padding:10px 14px 12px; border-bottom:1px solid var(--bd); }
  .wl ol{ margin:0; padding-left:24px; line-height:1.9; font-size:14px; }
  .wl .meta{ margin-top:6px; color:var(--dim); font-size:12px; }
  .wl .acts{ margin-top:8px; display:flex; gap:6px; flex-wrap:wrap; }
  .sech{ padding:7px 14px; background:#f7f9fb; color:#48606f; font-size:12.5px; font-weight:700; border-bottom:1px solid #e3e8ee; }
  .pop .ph .wnm{ display:inline-block; margin-left:6px; padding:1px 10px; border-radius:10px; background:#e3f2ee; color:#0f6b5e; font-size:14px; font-weight:800; vertical-align:1px; }
  #wState b{ color:var(--teal); } #wState .dirty{ color:#b06a00; font-weight:700; }
  /* ★내 일지 달력 (2026-12-07 사용자 「대표자일정처럼 여기에서 일자선택하고 작성하게」) — ceoSched.jsp 달력과 같은 모양 */
  #writeWrap.on{ display:flex !important; }
  .cbar{ display:flex; align-items:center; gap:8px; padding:7px 10px; border-bottom:1px solid var(--bd); background:#fafbfc; flex-wrap:wrap; }
  .cbar .nav{ width:30px; height:30px; border:1px solid #cbd5e1; background:#fff; border-radius:5px; cursor:pointer; font-size:13px; color:#37475a; }
  .cbar .nav:hover{ border-color:var(--teal); color:var(--teal); }
  .cbar .ym{ font-size:17px; font-weight:800; min-width:110px; text-align:center; font-variant-numeric:tabular-nums; }
  .cbar .csum{ font-size:13px; color:#48606f; } .cbar .csum b{ color:#0f6b5e; } .cbar .csum b.late{ color:#b06a00; }
  .cal{ flex:1 1 0; min-height:0; overflow:auto; display:grid; grid-template-columns:minmax(70px,.55fr) repeat(5, minmax(150px,1fr)) minmax(70px,.55fr); align-content:start; grid-auto-rows:max-content; }   /* ★줄 높이 = 내용 전부 (2026-12-07 사용자 「대표자처럼 일자에 내용 다 보이게」 — auto 는 이 칸(스크롤 상자)에서 최소 74px 로 굳어 글이 아래 주로 넘쳐 겹쳤다) */
  .cal .wh{ position:sticky; top:0; z-index:2; background:#eaf2f0; color:#125a4e; font-weight:700; font-size:13px; text-align:center; padding:5px 0; border-bottom:1px solid #cfe0da; }
  .cal .wh.sun{ color:#c0392b; } .cal .wh.sat{ color:#2f4f9a; }
  .cal .dc{ border-right:1px solid #e3e8ee; border-bottom:1px solid #e3e8ee; padding:3px 5px 5px; min-height:74px; cursor:pointer; min-width:64px; max-width:520px; }
  .cal .dc:nth-child(7n){ max-width:none; }   /* 토요일 칸은 남는 폭을 채운다 — 최대 폭을 두면 오른쪽에 빈 자리가 남는다 (대표자 일정과 같다) */
  .cal .dc:nth-child(7n){ border-right:0; }
  .cal .dc:hover{ background:#f6fbfa; }
  .cal .dc.out{ background:#fafbfc; } .cal .dc.out .dn{ color:#b6c0ca; }
  .cal .dn{ display:inline-flex; align-items:center; justify-content:center; min-width:22px; height:22px; font-size:12.5px; font-weight:700; color:#37475a; border-radius:11px; padding:0 4px; }
  .cal .dc.sun .dn{ color:#c0392b; } .cal .dc.sat .dn{ color:#2f4f9a; }
  .cal .dc.tdy .dn{ background:var(--teal); color:#fff; }
  .cal .dc.pick{ box-shadow:inset 0 0 0 2px var(--teal); background:#f2fbf8; }
  .cal .ev{ margin-top:2px; padding:3px 5px 4px 6px; border-radius:4px; background:#e3f2ee; border-left:3px solid var(--teal); }
  .cal .ev.late{ border-left-color:#e3a33a; }
  .cal .ev .eh{ font-size:11.5px; font-weight:800; color:#12453d; margin-bottom:2px; }
  .cal .ev .eh .lt{ color:#b06a00; }
  .cal .ev .eh .who{ color:#0f6b5e; margin-right:5px; }   /* 마스터 달력 — 누구 일지인지 */
  table.e td .enm{ font-size:12px; font-weight:800; color:#0f6b5e; margin-top:2px; }
  .cal .ev.ms{ background:#f2f4f6; border-left-color:#aab5c0; } .cal .ev.ms .eh{ color:#6b7a89; }   /* 메신저 일지도 줄마다 네모를 보인다 — 격자와 같게(2026-12-07 사용자 「여기처럼 다 체크 안 되나요」) · 누를 수 있는 것(본인)만 .on */
  .ln{ display:flex; gap:4px; align-items:flex-start; font-size:12px; line-height:1.4; color:#1f2a37; font-weight:500; word-break:break-all; }
  .ln .no{ flex:none; color:#6b7a89; min-width:14px; text-align:right; }
  .ln .lt{ flex:1; min-width:0; } .ln.lY .lt, .ln.lC .lt{ color:#6b7a89; } .ln.lC .lt{ text-decoration:line-through; text-decoration-color:#aab5c0; }
  .ln.hd{ font-weight:800; color:#12453d; margin-top:2px; } .cb.nb{ border:0; background:none; }
  .wl .ln, .cell .ln{ font-size:13.5px; line-height:1.55; margin:1px 0; } .wl .ln .cb, .cell .ln .cb{ margin-top:3px; }
  .ln .tg{ flex:none; font-size:10.5px; font-weight:700; color:#0f6b5e; margin-left:2px; } .ln.lC .tg{ color:#c0392b; }
  .cb{ flex:none; display:inline-flex; align-items:center; justify-content:center; width:16px; height:16px; margin-top:1px; border:1px solid #b9c4d0; border-radius:4px; background:#fff; color:#fff; font-size:11px; font-weight:800; line-height:1; }
  .cb.on{ cursor:pointer; } .cb.on:hover{ border-color:var(--teal); }
  .cb.late{ border-color:#e3a33a; }
  .ln.lY .cb{ background:#137a6c; border-color:#137a6c; } .ln.lC .cb{ background:#fde8e8; border-color:#e3a5a5; color:#c0392b; }
  /* 쓰기 창 — 대표자 일정 등록·수정 창과 같은 모양 (2026-12-07 사용자 「대표자처럼 작성편집스타일도 동일하게」) */
  .pop{ display:none; position:fixed; inset:0; background:rgba(15,23,32,.35); z-index:9000; align-items:flex-start; justify-content:center; padding-top:4vh; }
  .pop.on{ display:flex; }
  .pop .box{ background:#fff; width:min(760px,96vw); max-height:92vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); display:flex; flex-direction:column; overflow:hidden; }
  .pop .ph{ display:flex; gap:10px; align-items:center; padding:10px 14px; border-bottom:1px solid #eef1f5; flex:none; cursor:move; }
  .pop .ph b{ font-size:15.5px; color:#125a4e; } .pop .ph .info{ flex:1; font-size:12px; color:#8794a1; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .pop .pf{ display:flex; flex-wrap:wrap; gap:6px 8px; align-items:center; padding:7px 14px 0; flex:none; }
  .pop .pf label{ font-size:13px; font-weight:700; color:#48606f; min-width:34px; }
  .pop .pf input[type=date]{ height:32px; border:1px solid #e9b98a; background:#fffaf4; border-radius:6px; padding:0 8px; font-size:13.5px; font-family:inherit; }
  .btn.ghost{ background:#fff; } .btn.danger{ color:var(--red); border-color:#e6c2bd; }
  /* 편집기 (ceoSched.jsp 의 .tb — 이 화면은 탭 단추가 .tb 라 .etb) */
  .etb{ display:flex; flex-wrap:wrap; align-items:center; gap:3px; margin:9px 14px 0; padding:5px 6px; border:1px solid #cbd5e1; border-bottom:0; border-radius:7px 7px 0 0; background:#f3f6f8; flex:none; }
  .etb button{ min-width:28px; height:28px; padding:0 6px; border:1px solid #cfd8e3; border-radius:5px; background:#fff; font-size:13px; color:#1f2a37; cursor:pointer; font-family:inherit; }
  .etb button:hover{ border-color:var(--teal); color:var(--teal); }
  .etb button.on{ background:#dff0eb; border-color:var(--teal); color:#0f6b5e; }
  .etb select{ height:28px; border:1px solid #cfd8e3; border-radius:5px; background:#fff; font-size:12.5px; font-family:inherit; }
  .etb .sep{ width:1px; height:20px; background:#cfd8e3; margin:0 4px; }
  .etb .lb{ font-size:12px; color:#5a6b7a; font-weight:700; margin:0 2px 0 3px; }
  .etb .sw{ width:20px; min-width:20px; height:20px; padding:0; border-radius:4px; border:1px solid #b9c4d0; }
  .etb .sw.no{ background:#fff; color:#b23b3b; font-size:12px; line-height:16px; }
  .ed{ flex:1 1 auto; height:clamp(220px,44vh,460px); min-height:110px; margin:0 14px; padding:10px 12px; border:1px solid #cbd5e1; border-radius:0 0 7px 7px; overflow:auto; font-size:14px; line-height:1.65; outline:none; background:#fff; word-break:break-word; }
  .ed:focus{ border-color:var(--teal); }
  .ed:empty:before{ content:attr(data-ph); color:#a3afbb; }
  .ed p{ margin:0 0 6px; } .ed ul, .ed ol{ margin:4px 0 6px; padding-left:24px; } .ed table{ border-collapse:collapse; } .ed td, .ed th{ border:1px solid #cbd5e1; padding:3px 6px; }
  .ed a{ color:#2f4f9a; }
  .pop .pb{ display:flex; gap:8px; align-items:center; padding:10px 14px; border-top:1px solid #dbe2ea; margin-top:9px; flex:none; flex-wrap:wrap; }
  .pop .pb .sp{ flex:1; } .pop .pb .len{ font-size:12px; color:#8794a1; }
</style>
</head>
<body>
<div class="wrap">
  <h2>📋 직원 업무일지 <span class="hint">여기서 작성 · 줄마다 진행 체크</span></h2>
  <div class="sub"><b>[✏ 내 일지 작성]</b> 달력에서 날짜를 눌러 한 줄에 하나씩 적어 저장합니다. 줄 앞 칩·네모를 누르면 <b>완료 → 취소 → 빈칸</b> 으로 바뀝니다(내 일지만 · 누르면 바로 저장). 12/7 까지 직원 메신저로 올린 일지도 함께 보입니다(💬 · 읽기 전용).</div>
  <div id="noTbl"></div>
  <div class="bar">
    <span class="lb">기간</span>
    <input type="date" id="frDt" data-range-to="toDt" onchange="rgSync()"> <span class="lb">~</span> <input type="date" id="toDt" onchange="rgSync()">
    <button class="btn qb" id="rgD" onclick="rg('d')" title="오늘 하루">당일</button>
    <button class="btn qb" id="rgW" onclick="rg('w')" title="오늘 포함 최근 7일">1주일</button>
    <button class="btn qb" id="rgM" onclick="rg('m')" title="이번 달 1일 ~ 오늘">해당월</button>
    <select id="room" style="display:none"><option value="0">전체 방</option></select>   <%-- 방 칸 숨김(2026-12-08 사용자 「방은 이제 필요 없음 — 여기서 업무일지 작성」) · 늘 전체 방 --%>
    <span class="lb" style="margin-left:30px">직원</span>   <%-- 직원부터 오른쪽으로 조금(2026-12-08 사용자) --%>
    <select id="emp" onchange="empChg()"><option value="">전체</option></select>
    <input type="text" id="q" placeholder="🔎 항목 글자 거르기" oninput="render()" onkeydown="if(event.key==='Escape'){ this.value=''; render(); }">
    <button class="btn btn-teal" onclick="load()">조회</button>
    <div class="tabs">
      <button class="tb on" id="tbGrid" onclick="tab('grid')">📊 격자</button>
      <button class="tb" id="tbWrite" onclick="tab('write')" title="내 업무일지를 날짜별로 적고 고칩니다 — 줄마다 완료·취소 체크">✏ 내 일지 작성</button>
      <button class="tb" id="tbEmp" onclick="tab('emp')">👤 직원별</button>   <%-- 탭 차례 = 격자 · 내 일지 작성 · 직원별 (2026-12-08 사용자 「직원별과 내 일지 작성 위치 변경」) --%>
    </div>
  </div>
  <div class="kpis">
    <div class="kpi"><div class="k">일지 올린 직원</div><div class="v" id="kEmp">—</div></div>
    <div class="kpi"><div class="k">날짜</div><div class="v" id="kDay">—</div></div>
    <div class="kpi"><div class="k">항목</div><div class="v" id="kItem">—</div></div>
    <div class="kpi" title="작성 일지의 줄 중 완료로 체크한 것 (취소한 줄은 셈에서 뺀다)"><div class="k">완료 체크</div><div class="v" id="kDone">—</div></div>
    <div class="kpi"><div class="k">글(메신저)</div><div class="v" id="kMsg">—</div></div>
    <div class="kpi" id="kNote" style="min-width:0;flex:1;display:none"><div class="k">거르기</div><div class="v" id="kNoteV" style="font-size:13px;color:#37475a;display:inline-block"></div><span id="kLock" style="display:none;margin-left:40px;font-size:16px;font-weight:800;color:#c0392b;vertical-align:-1px">🔒 로그인한 본인 일지만 작업할 수 있습니다</span></div>
  </div>
  <div class="cols">
    <div class="card" id="gridWrap">
      <table class="g"><thead id="gHead"></thead><tbody id="gBody"><tr><td class="empty">조회 중…</td></tr></tbody></table>
    </div>
    <div id="dtlGrip" title="끌어서 격자·상세 높이 조절 — 더블클릭 = 자동"></div>
    <div class="card" id="dtl"></div>
    <div class="card" id="empWrap" style="display:none; flex:1;">
      <div class="dh"><b id="eTitle">—</b><span class="hint" id="eSub"></span>
        <button class="btn qb" onclick="ePrint()">🖨 인쇄</button><button class="btn qb" onclick="eExcel()">📥 엑셀</button>
      </div>
      <table class="e"><thead><tr><th style="width:110px">날짜</th><th style="width:44px">요일</th><th style="width:44px">번호</th><th style="width:58px">상태</th><th>항목</th><th style="width:150px">작성·보낸 때</th><th style="width:160px">출처</th></tr></thead><tbody id="eBody"></tbody></table>
    </div>
    <div class="card" id="writeWrap" style="display:none; flex:1; flex-direction:column;">
      <div class="cbar">
        <button class="nav" onclick="calMove(-1)" title="지난달">◀</button><span class="ym" id="calYm">—</span><button class="nav" onclick="calMove(1)" title="다음 달">▶</button>
        <button class="btn qb" onclick="calToday()">오늘</button>
        <button class="btn qb" onclick="calCarry()" title="오늘 일지를 열고, 가장 최근 지난 날짜의 미완료 줄을 이어 붙입니다">⤵ 미완료 가져오기</button>
        <span class="csum" id="calSum"></span>
        <span class="hint" style="margin-left:auto">날짜 칸을 누르면 그 날 일지를 쓰고 고칩니다 · 줄 앞 네모를 누르면 <b>완료 ✔ → 취소 ✕ → 빈칸</b> (바로 저장)</span>
      </div>
      <div class="cal" id="cal"></div>
    </div>
  </div>
</div>
<%-- 일지 쓰기 창 (2026-12-07 사용자 「대표자일정처럼 여기에서 일자선택하고 작성하게」 → 같은 날 「대표자처럼 작성편집스타일도 동일하게」 = 대표자 일정과 같은 편집기) — 달력 날짜 칸 · 격자 상세 [✏ 고치기] 가 연다. 제목줄을 잡고 끌어 옮긴다(ui-popdrag) --%>
<div class="pop" id="wPop" onmousedown="if(event.target===this) wClose()">
  <div class="box">
    <div class="ph"><b id="wTit">✏ 업무일지 작성</b><span class="info" id="wState"></span><button type="button" class="btn ghost" onclick="wClose()">닫기 ✕</button></div>
    <div class="pf">
      <label>일자</label><input type="date" id="wDate" data-norange="1" onchange="wDateChg()">
      <button type="button" class="btn qb" onclick="wDay(-1)" title="하루 앞">◀</button><button type="button" class="btn qb" onclick="wDay(1)" title="하루 뒤">▶</button><button type="button" class="btn qb" onclick="wGo(todayIso())">오늘</button>
    </div>
    <div class="etb" id="etb"></div>
    <div class="ed" id="ed" contenteditable="true" data-ph="할 일을 줄마다 적으세요 — 예) 창고 ⏎ 1. 피킹 및 창고정리 ⏎ (Enter 를 치면 2. 가 저절로) ⏎ 번호만 남은 줄에서 Enter = 번호 끝. 끝난 줄은 끝에 「완료」라고 적거나 달력·격자에서 줄 앞 네모를 누릅니다 (그림은 넣을 수 없습니다)"></div>
    <div class="pb">
      <button type="button" class="btn danger" id="wDelBtn" onclick="wDel()">🗑 삭제</button>
      <button type="button" class="btn ghost" onclick="wCarry()" title="가장 최근 지난 날짜의 내 일지에서 미완료 줄을 끝에 이어 붙입니다 — 이미 있는 줄은 뺍니다">📥 미완료 가져오기</button>
      <button type="button" class="btn ghost" id="wMsgBtn" style="display:none" onclick="wImportMsg()" title="이 날짜에 내가 메신저로 올린 일지 줄을 넣습니다">📥 메신저 일지 넣기</button>
      <span class="sp"></span><span class="len" id="edLen"></span>
      <button type="button" class="btn" id="wSaveBtn" onclick="wSave()" title="Ctrl+S">💾 저장</button>
      <button type="button" class="btn ghost" onclick="wClose()">닫기</button>
    </div>
  </div>
</div>
<script>
var CTX='${pageContext.request.contextPath}';
var USERS=[], MASTER_IDS={}, USER_OK=null;   /* USER_OK = 쓰는 계정(/emp/users.do — 사용여부 'N'·지운 계정은 빠져 있다) 아이디 표 · 못 받으면 null(거르지 않음) */
/* ★사용여부 'N'(또는 지운) 계정은 어디에도 안 나온다 (2026-12-08 사용자 「사용여부 'N' 모든 경우 적용 안 되게」) — 옛 메신저 일지·작성 일지가 있어도 격자 열·직원 칸·직원별·달력·엑셀에서 뺀다 */
function userOff(id){ return !!USER_OK && !USER_OK[id] && !MASTER_IDS[id]; }   /* 등록된 직원(TBL_USER_MST · /emp/users.do) — 마스터(MAIN_GU 1)는 빼고 직원 칸·격자 열에 일지가 없어도 보인다 (2026-12-08 사용자 「등록된 마스터 제외 모두 보이게 · 도표에 직원 표시」) */
var MSGS=[], ROOMS={}, GROUPS=[], EMPS=[], LOAD_REQ=0, _rg='m', _loadedAt=0, _todayAt='', TAB='grid', SEL=null, ME='', ME_NM='', MASTER=false, _empInit=false, _afterLoad=null, _empAuto='';
var WRITE_ON=true;    /* [✏ 내 일지 작성] 탭 — 2026-11-08 「메신저로 보내기」 판은 숨겼다가 2026-12-07 「여기서 작성」으로 바꿔 켰다(저장 = TBL_EMP_WORKLOG) */
var WLS=[], NO_TABLE=false, _saveChain=Promise.resolve();   /* WLS = 작성 일지 [{wlSeq,userId,userNm,workDt(YYYY-MM-DD),content,regDttm,updDttm}] */
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function post(url, body){ return fetch(CTX+url,{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json'}, body: JSON.stringify(body||{}) }).then(function(r){ return r.json(); }); }
function err(m){ _alertBox(m,{icon:'❌', okColor:'red'}); }
function fail(j){ if(j && j.login==='N'){ err(j.message||'로그인이 끊겼습니다.'); return true; } if(!j || j.result!=='OK'){ err((j&&j.message)||'처리하지 못했습니다.'); return true; } return false; }
function pad2(n){ return (n<10?'0':'')+n; }
function iso(d){ return d.getFullYear()+'-'+pad2(d.getMonth()+1)+'-'+pad2(d.getDate()); }
function dOf(s){ var p=(s||'').split('-'); return p.length===3 ? new Date(+p[0], +p[1]-1, +p[2]) : null; }
function addDays(s, n){ var d=dOf(s); d.setDate(d.getDate()+n); return iso(d); }
function todayIso(){ return iso(new Date()); }
var WD=['일','월','화','수','목','금','토'];
function wday(s){ var d=dOf(s); return d ? WD[d.getDay()] : ''; }
function wcls(s){ var d=dOf(s); return !d ? '' : d.getDay()===0 ? 'sun' : d.getDay()===6 ? 'sat' : ''; }
function md(s){ return s ? (+s.slice(5,7))+'/'+(+s.slice(8,10)) : ''; }

/* ── 기간 빠른 단추 — 당일 / 1주일(오늘 포함 7일) / 해당월(1일~오늘). 날짜칸을 손으로 고치면 단추 색이 꺼진다(rgSync) ── */
function rg(k){
  var t=todayIso();
  if(k==='d'){ document.getElementById('frDt').value=t; document.getElementById('toDt').value=t; }
  else if(k==='w'){ document.getElementById('frDt').value=addDays(t,-6); document.getElementById('toDt').value=t; }
  else { document.getElementById('frDt').value=t.slice(0,8)+'01'; document.getElementById('toDt').value=t; }
  _rg=k; rgPaint(); load();
}
function rgSync(){ var t=todayIso(), f=document.getElementById('frDt').value, e=document.getElementById('toDt').value;
  _rg = (f===t && e===t) ? 'd' : (f===addDays(t,-6) && e===t) ? 'w' : (f===t.slice(0,8)+'01' && e===t) ? 'm' : ''; rgPaint(); }
function rgPaint(){ ['d','w','m'].forEach(function(k){ document.getElementById('rg'+k.toUpperCase()).className='btn qb'+(_rg===k?' on':''); }); }

/* ══════════════════════════════════════════════════════════════════════════
   parseWorkLog(msg, sentDttm) — 글 하나 → [{date:'YYYY-MM-DD', items:[...], hasDate}] (파싱 규칙은 파일 머리 주석)
   ══════════════════════════════════════════════════════════════════════════ */
var DATE_RE=/^\s*(\d{4}[./-])?(\d{1,2})[./-](\d{1,2})\s*(\([^)]{1,4}\))?\s*$/;
var ITEM_RE=/^\s*(?:\d{1,3}\s*[.),]|\d{1,2}\s+|[-•·*▪▶]\s*)\s*/;   /* 「1.」「1)」「1,」(실제 글에 쉼표도 있다)「3 창고정리」「- 」「• 」 */
function dateOf(m, sent){   /* m = DATE_RE 결과, sent = 'YYYY-MM-DD…' 보낸 때 */
  var y = m[1] ? parseInt(m[1],10) : parseInt(sent.slice(0,4),10), mo=parseInt(m[2],10), d=parseInt(m[3],10);
  if(!(mo>=1 && mo<=12 && d>=1 && d<=31)) return null;
  if(!m[1]){ var sm=parseInt(sent.slice(5,7),10); var diff=mo-sm; if(diff<=-6) y++; else if(diff>=6) y--; }   /* 12월에 「1/3」 = 다음 해 · 1월에 「12/30」 = 지난 해 */
  var dt=new Date(y, mo-1, d); if(dt.getMonth()!==mo-1) return null;   /* 2/30 같은 것 */
  return iso(dt);
}
/* ★메신저 글 가운데 일지로 치는 것 (2026-12-08 사용자 캡처 — 설재우 12/8 칸에 메신저 답글 「네 알겠습니다.」가 일지 1건으로 떠 있었다) — 사용자 말 세 번으로 정해진 규칙 둘 :
   ① 「등록시간 오늘이후부터는 제거」 = **등록 시간(보낸 때 REG_DTTM)이 12/8 이후인 메신저 글은 통째로 안 넣는다**(MSG_CUT — 기준은 일지 날짜가 아니라 보낸 때).
      업무일지는 12/7 부터 이 화면에서 쓴다. 12/7 에 미리 적어 보낸 「12/8」 예정 묶음은 남는다(일지 꼴이면).
   ② 「이전거라도 업무일지 아닌것은 제거」 = 그 전에 보낸 글도 **날짜 줄·머리 번호·글머리(1. · 1) · 1, · 3 창고 · - · • …) 줄이 하나도 없고, 대화 말투 줄(TALK_RE)이 하나라도 있으면 대화 글**로 보고 뺀다.
      ★대화 말투 줄이 없는 번호 없는 글은 일지로 남는다 (같은 날 사용자 「번호 없는 예전 일지는 다시 보이게」) — 처음엔 번호·날짜 줄 없는 글을 전부 뺐다.
        TALK_RE = 줄 끝이 「?」 또는 말 맺음(…니다 · …세요 · …해요 · …나요 · …까요 · …죠 …) · 줄 전체가 맞장구(네 · 넵 · 예 · 확인 · ok).
        ⚠줄 끝 「요」 한 글자로 보지 않는다 — 「재고 확인 필요」「15~20일 소요」는 메모다. 맺음말 목록에 없는 말투는 일지로 남는다(빼는 쪽보다 남기는 쪽이 안전).
        운영 글로 대조(2026-12-08 · 12/8 전 글자 글 186건) : 번호·날짜 줄 없는 글 28건 = 대화 21건(뺌) + 메모 꼴 7건(남김 — 품목코드 줄·견적 메모·단가표·「10/30 … 이관 예정」)
   격자·직원별·달력·[📥 메신저 일지 넣기]·전날 이어쓰기가 전부 이 함수를 지나므로 한 곳에서 걸린다. 메신저 화면·글은 그대로다(보는 쪽만).
   날짜를 바꾸려면 MSG_CUT 한 줄 · ①을 끄려면 '9999-12-31'(시뮬은 그렇게 돌린다 — 오늘 날짜로 메신저 글을 만든다) */
var MSG_CUT='2026-12-08';
var TALK_RE=/(?:\?|(?:니다|니까|세요|시오|어요|아요|해요|돼요|되요|나요|까요|네요|군요|지요|죠|데요|래요|게요|에요|예요|워요|려요|줘요|둬요|와요|봐요)[\s.!~…^ㅎㅋㅠㅜ]*)$|^\s*(?:네|넵|넹|예|옙|ㅇㅋ|ok|okay|확인)[\s.!~]*$/i;
function parseWorkLog(msg, sentDttm){
  var sent=(sentDttm||'').slice(0,10), lines=(''+(msg||'')).replace(/\r\n?/g,'\n').split('\n');
  if(sent>=MSG_CUT) return [];   /* ① */
  var out=[], cur=null, hasDate=false, marked=false, talk=false;
  for(var i=0;i<lines.length;i++){
    var ln=lines[i], m=DATE_RE.exec(ln);
    if(m){ var dt=dateOf(m, sent); if(dt){ hasDate=true; cur={ date:dt, items:[], hasDate:true }; out.push(cur); continue; } }
    var t=ln.replace(ITEM_RE,'').trim();
    if(!t) continue;
    if(ITEM_RE.test(ln)) marked=true; else if(TALK_RE.test(ln.trim())) talk=true;
    if(!cur){ cur={ date:sent, items:[], hasDate:false }; out.push(cur); }
    cur.items.push(t);
  }
  if(!hasDate && !marked && talk) return [];   /* ② 대화 글 */
  return out.filter(function(g){ return g.items.length>0 || g.hasDate; });
}

/* ══════════════════════════════════════════════════════════════════════════
   줄 상태 (2026-12-07) — 대표자 일정(ceoSched.jsp · ceo-lines.js)과 같은 규칙 : 줄 끝 「 완료」 = Y · 「 취소」(「일정취소」·「[완료]」·「(취소)」도) = C · 없으면 N.
   앞에 띄어쓰기나 괄호가 있어야 한다(「검수완료」는 상태가 아니다).
   ★작성 일지 내용 = 대표자 일정과 같은 편집기 글(HTML) (같은 날 사용자 「대표자처럼 작성편집스타일도 동일하게」) —
     줄 = 블록(div·p·li …)·br 경계(schedLines) · 번호(「1. 」)는 글에 적힌 그대로 · 번호 매긴 줄이 있으면 번호 없는 줄은 묶음 머리(체크 없음) ·
     칠한 글자색·굵기·크기·형광펜은 달력·격자에도 그대로(lnFmt) · 체크는 그 줄의 마지막 글자 마디 끝만 고친다(lnApply — 서식은 그대로).
     옛 글자 일지(첫 판 · 한 줄에 하나)는 wlHtml 이 줄마다 div 로 바꿔 읽는다.
   메신저 일지는 종전대로 글자(lnParse) — 머리 번호를 떼고 화면이 다시 센다.
   ══════════════════════════════════════════════════════════════════════════ */
var LN_MK=/(?:\s+|\s*[\[(])(완료|(?:일정\s?)?취소)\s*[\])]?\s*$/;
var LN_NUM=/^\s*(?:\d{1,3}[.)](?!\d)|[-•·▪▶])\s*/;           /* 메신저 줄 머리 번호 떼기 */
var LN_NO=/^(\d{1,3})([.)])(?!\d)\s*/;                       /* 편집기 줄 번호 — 「11.19」처럼 점 뒤가 숫자면 번호가 아니다 */
var LN_BLK=/^(P|DIV|LI|H1|H2|H3|H4|BLOCKQUOTE|TR|TD|TH|PRE|UL|OL|TABLE|HR)$/;
var ST_NM={ N:'－', Y:'완료', C:'취소' }, ST_NEXT={ N:'Y', Y:'C', C:'N' };
function lnParse(s){
  var tx=(''+(s==null?'':s)).replace(/ /g,' ').replace(/\s+/g,' ').trim(), m=LN_MK.exec(tx);
  var body=(m ? tx.slice(0, m.index) : tx).trim().replace(LN_NUM,'').trim();
  return { t: body, st: m ? (m[1]==='완료' ? 'Y' : 'C') : 'N' };
}
function lnJoin(t, st){ return t + (st==='Y' ? ' 완료' : st==='C' ? ' 취소' : ''); }
/* ★메신저 일지 줄 — 끝 낱말 「완료」·「취소」를 체크로 읽지 않는다 (2026-12-07 사용자 「완료 체크 제거해 주세요」 — 메신저 원문 「…재송부 완료」가 완료 체크로 보였다).
   t = 원문 그대로(번호만 뗌, 화면에 보이는 글) · b = 끝 「완료」·「취소」를 뗀 글(업무일지로 옮길 때 — 옮긴 뒤 체크는 본인이 누른다) · st = 늘 'N' */
function msgParse(s){ var p=lnParse(s), tx=(''+(s==null?'':s)).replace(/\u00A0/g,' ').replace(/\s+/g,' ').trim().replace(LN_NUM,'').trim(); return { t: tx, b: p.t, st:'N' }; }
function lnMark(t){ var m=LN_MK.exec(t||''); if(!m) return { st:'N', body:String(t||'') }; return { st:(m[1]==='완료'?'Y':'C'), body:String(t).slice(0, m.index) }; }
/* 내용 → HTML (옛 글자 일지는 줄마다 div) */
function wlHtml(content){
  var s=''+(content==null?'':content); if(!s.trim()) return '';
  if(/<[a-zA-Z][^>]*>/.test(s)) return s;
  return s.replace(/\r\n?/g,'\n').split('\n').map(function(l){ return l.trim(); }).filter(Boolean).map(function(l){ return '<div>'+esc(l)+'</div>'; }).join('');
}
/* 편집기 글 → 보이는 줄 (대표자 일정 schedLines 와 같다) */
function schedLines(html){
  var doc=new DOMParser().parseFromString('<body>'+String(html==null?'':html)+'</body>','text/html'), out=[], cur=null;
  function flush(){ if(cur) out.push(cur); cur=null; }
  (function walk(n){ [].slice.call(n.childNodes).forEach(function(c){
    if(c.nodeType===3){ if(!cur) cur={ txt:'', nodes:[], pre:'' }; cur.txt+=c.nodeValue; cur.nodes.push(c); return; }
    if(c.nodeType!==1) return;
    var t=c.tagName;
    if(t==='BR'){ flush(); return; }
    if(t==='LI'){ flush(); var p=c.parentNode; cur={ txt:'', nodes:[], pre:((p && p.tagName==='OL') ? (([].filter.call(p.children, function(x){ return x.tagName==='LI'; }).indexOf(c))+1)+'. ' : '• ') }; walk(c); flush(); return; }
    var blk=LN_BLK.test(t); if(blk) flush(); walk(c); if(blk) flush();
  }); })(doc.body);
  flush();
  var lines=[];
  out.forEach(function(l){ var tx=l.txt.replace(/ /g,' ').replace(/\s+/g,' ').trim(); if(!tx) return;
    var m=lnMark(tx); lines.push({ i:lines.length, txt:tx, body:(l.pre+m.body).trim(), st:m.st, nodes:l.nodes }); });
  return { doc:doc, lines:lines };
}
/* 줄의 서식 — 편집기에서 칠한 글자색·크기·굵게·밑줄·형광펜을 달력·격자에도 (대표자 일정 lnFmt 와 같다). 번호는 떼고, 줄 끝 완료·취소는 꼬리표로 */
var LN_TAG={ B:'b', STRONG:'b', I:'i', EM:'i', U:'u', S:'s', STRIKE:'s', SUB:'sub', SUP:'sup', SPAN:'span', FONT:'span', A:'span', H1:'b', H2:'b', H3:'b', H4:'b' };
var LN_CSS=['color','background-color','font-size','font-family','font-weight','font-style','text-decoration-line'];
function lnCss(el){ var st=el.style, out=[]; if(!st) return '';
  LN_CSS.forEach(function(p){ var v=String(st.getPropertyValue(p)||'').replace(/"/g,"'"); if(v && !/url\(|expression|javascript:|[<>]/i.test(v) && !/^(initial|inherit|unset|transparent)$/i.test(v)) out.push(p+':'+v); });
  if(el.tagName==='FONT'){ var c=el.getAttribute('color'); if(c && /^#?[0-9A-Za-z]+$/.test(c)) out.push('color:'+c); }
  return out.join(';'); }
function lnFmt(l, numbered){
  var nodes=l.nodes||[], first=-1, last=-1, k;
  for(k=0;k<nodes.length;k++) if(/\S/.test(String(nodes[k].nodeValue).replace(/ /g,' '))){ if(first<0) first=k; last=k; }
  if(first<0) return '';
  var html='';
  for(k=first;k<=last;k++){
    var t=String(nodes[k].nodeValue).replace(/ /g,' ');
    if(k===first){ t=t.replace(/^\s+/,''); if(numbered) t=t.replace(LN_NO,''); }
    if(k===last){ if(l.st!=='N'){ var m=LN_MK.exec(t); if(m) t=t.slice(0,m.index); } t=t.replace(/\s+$/,''); }
    var h=esc(t), el=nodes[k].parentNode;
    while(el && el.nodeType===1 && el.tagName!=='BODY'){
      var tg=el.tagName, blk=LN_BLK.test(tg) || tg==='LI';
      var css=lnCss(el), w=LN_TAG[tg];
      if(blk){ if(css) h='<span style="'+esc(css)+'">'+h+'</span>'; if(/^H[1-4]$/.test(tg)) h='<b>'+h+'</b>'; break; }
      if(w){ if(w==='span'){ if(css) h='<span style="'+esc(css)+'">'+h+'</span>'; } else h='<'+w+(css?' style="'+esc(css)+'"':'')+'>'+h+'</'+w+'>'; }
      el=el.parentNode;
    }
    html+=h;
  }
  return html;
}
/* 작성 일지 줄 목록 — [{ i(줄 번호 · 체크에 씀), t(글자 · 번호 뗌), st, no(「1.」), hd(묶음 머리), html(서식 그대로) }]. 같은 내용이면 다시 나누지 않는다 */
var _wlIt={};
function wlItems(content){
  var key=String(content==null?'':content); if(_wlIt.hasOwnProperty(key)) return _wlIt[key];
  var L=schedLines(wlHtml(key)).lines, anyNo=false;
  var out=L.map(function(l){ var m=LN_NO.exec(l.body); if(m) anyNo=true;
    return { i:l.i, st:l.st, no: m ? m[1]+(m[2]===')'?')':'.') : '', t: (m ? l.body.slice(m[0].length) : l.body).trim(), html: lnFmt(l, !!m) }; });
  if(anyNo) out.forEach(function(x){ if(!x.no) x.hd=true; });
  if(Object.keys(_wlIt).length>400) _wlIt={};
  _wlIt[key]=out; return out;
}
/* 줄 상태를 바꾼 HTML — 그 줄의 마지막 글자 마디 끝 글자만 고친다(다른 줄·서식은 그대로) */
function lnApply(html, idx, st){
  var P=schedLines(html), l=P.lines[idx]; if(!l) return null;
  var tn=null; for(var k=l.nodes.length-1;k>=0;k--){ if(/\S/.test(String(l.nodes[k].nodeValue).replace(/ /g,' '))){ tn=l.nodes[k]; break; } }
  if(!tn) return null;
  var v=String(tn.nodeValue), m=LN_MK.exec(v.replace(/ /g,' '));
  if(m) v=v.slice(0, m.index); else v=v.replace(/[\s ]+$/,'');
  if(st!=='N') v+=' '+ST_NM[st];
  tn.nodeValue=v;
  return clean(P.doc.body.innerHTML);
}
/* 할 일 줄 수 — 묶음 머리는 세지 않는다 */
function stCnt(items){ var c={ N:0, Y:0, C:0 }; items.forEach(function(x){ if(!x.hd) c[x.st||'N']++; }); return c; }
/* 칩 — 직원별 표의 상태 칸. 작성 일지 = 고른 직원이 나(마스터는 누구든)면 눌러서 바꾼다(ckTog) ·
   ★메신저 일지 줄도 같은 조건이면 칩을 누를 수 있다 — 누르면 그 날 줄 전부를 업무일지로 옮기며 그 줄만 완료(msgTog · 2026-12-07 사용자 「직원별 탭에서도 체크 되게」).
   n = 그 칸 줄 차례(메신저 줄 체크에 씀 · 글자 거르기 중엔 차례가 달라 막는다). 그 밖의 메신저 줄은 상태가 적힌 것만 읽기 전용으로 */
function ckHtml(g, x, n){
  if(x.hd) return '';
  var st=x.st||'N', isWl = g.src==='wl', msgOn = !isWl && g.mine && !NO_TABLE && n!=null && !qOf();
  if(!isWl && st==='N' && !msgOn) return '';
  var late = st==='N' && g.date<todayIso(), on = (isWl && g.mine && !NO_TABLE) || msgOn;
  var clk = isWl ? 'ckTog(event,'+g.wl.wlSeq+','+x.i+')' : "event.stopPropagation(); msgTog('"+esc(g.userId)+"','"+g.date+"',"+n+",'grid')";
  return '<span class="ck ck'+st+(late?' late':'')+(on?' on':'')+'"'
    +(on ? ' onclick="'+clk+'" title="눌러서 바꾸기 : － → 완료 → 취소'+(isWl?'':' (메신저 일지는 업무일지로 옮겨 체크)')+'"' : ' title="'+(isWl ? esc(g.userNm)+' 님만 바꿀 수 있습니다' : '메신저 글에 적힌 상태')+'"')
    +'>'+ST_NM[st]+'</span>';
}
/* 줄 한 개 — 대표자 일정과 같은 네모(✔ 완료 · ✕ 취소) + 번호 + 서식 그대로의 글 + 꼬리표. onclk 가 있으면 네모를 누를 수 있다. 묶음 머리는 네모 없이 굵게 */
function lnHtml(x, late, onclk, cls){
  var st=x.st||'N', hdNo=x.hd && st==='N';
  var box = hdNo ? '<span class="cb nb"></span>'
    : '<span class="cb'+(onclk?' on':'')+(late && st==='N'?' late':'')+'"'+(onclk ? ' onclick="event.stopPropagation(); '+onclk+'" title="'+(x.hd?'묶음 제목에 붙은 '+ST_NM[st]+' — 누르면 지웁니다':'눌러서 바꾸기 : 완료 ✔ → 취소 ✕ → 빈칸')+'"' : '')+'>'+(st==='Y'?'✔':st==='C'?'✕':'')+'</span>';
  return '<div class="ln l'+st+(x.hd?' hd':'')+(cls?' '+cls:'')+'">'+box+(x.no?'<span class="no">'+esc(x.no)+'</span>':'')
    +'<span class="lt">'+(x.html||esc(x.t))+'</span>'+(st!=='N' ? '<span class="tg">'+ST_NM[st]+'</span>' : '')+'</div>';
}

/* ★걸러 내기 (대표자 일정 clean 과 같다) — 허용한 태그·속성만. 붙여 넣을 때 · 저장 전 · 불러와 보여 줄 때 이 함수를 지난다. 서버도 한 번 더 거른다(ceoClean) */
var OKTAG={P:1,DIV:1,BR:1,SPAN:1,B:1,STRONG:1,I:1,EM:1,U:1,S:1,STRIKE:1,FONT:1,UL:1,OL:1,LI:1,H1:1,H2:1,H3:1,H4:1,BLOCKQUOTE:1,A:1,TABLE:1,THEAD:1,TBODY:1,TR:1,TD:1,TH:1,HR:1,SUB:1,SUP:1,PRE:1};
var DROP={SCRIPT:1,STYLE:1,IFRAME:1,OBJECT:1,EMBED:1,IMG:1,SVG:1,MATH:1,LINK:1,META:1,FORM:1,INPUT:1,BUTTON:1,TEXTAREA:1,SELECT:1,VIDEO:1,AUDIO:1,CANVAS:1,HEAD:1,TITLE:1,BASE:1,NOSCRIPT:1,TEMPLATE:1,PICTURE:1,SOURCE:1};
var OKCSS=['color','background-color','font-size','font-family','font-weight','font-style','text-decoration-line','text-align','vertical-align','border','border-collapse','padding','width','margin-left'];
function clean(html){
  var doc=new DOMParser().parseFromString('<body>'+String(html==null?'':html)+'</body>','text/html');
  (function walk(node){
    [].slice.call(node.childNodes).forEach(function(c){
      if(c.nodeType===3) return;
      if(c.nodeType!==1){ node.removeChild(c); return; }
      var tag=String(c.tagName||'').toUpperCase();
      if(DROP[tag]){ node.removeChild(c); return; }
      walk(c);
      if(!OKTAG[tag]){ while(c.firstChild) node.insertBefore(c.firstChild, c); node.removeChild(c); return; }
      var css=[], st=c.style;
      if(st) OKCSS.forEach(function(p){ var v=st.getPropertyValue(p); if(v && !/url\(|expression|javascript:|@import/i.test(v) && !/^(initial|inherit|unset)$/i.test(v)) css.push(p+':'+v); });
      var href=c.getAttribute('href'), cs=c.getAttribute('colspan'), rs=c.getAttribute('rowspan'), face=c.getAttribute('face'), col=c.getAttribute('color');
      [].slice.call(c.attributes).forEach(function(a){ c.removeAttribute(a.name); });
      if(tag==='FONT'){ if(face && /^[0-9A-Za-z가-힣 ,'_-]+$/.test(face)) css.push('font-family:'+face); if(col && /^#?[0-9A-Za-z]+$/.test(col)) css.push('color:'+col); }
      if(css.length) c.setAttribute('style', css.join(';'));
      if(tag==='A' && href && /^(https?:|mailto:)/i.test(href.trim())){ c.setAttribute('href', href.trim()); c.setAttribute('target','_blank'); c.setAttribute('rel','noopener noreferrer'); }
      if(tag==='TD'||tag==='TH'){ if(/^[0-9]{1,3}$/.test(cs||'')) c.setAttribute('colspan', cs); if(/^[0-9]{1,3}$/.test(rs||'')) c.setAttribute('rowspan', rs); }
    });
  })(doc.body);
  return doc.body.innerHTML;
}

/* ── 자료 ── */
function load(){
  var f=document.getElementById('frDt').value, e=document.getElementById('toDt').value;
  if(!f || !e){ _alertBox('기간을 넣어 주세요.',{icon:'⚠️'}); return; }
  if(f>e){ var t=f; f=e; e=t; document.getElementById('frDt').value=f; document.getElementById('toDt').value=e; }
  var my=++LOAD_REQ;
  document.getElementById('gBody').innerHTML='<tr><td class="empty">조회 중…</td></tr>';
  /* 보낸 때는 앞뒤 14일 넓혀 묻는다 — 11/6 에 11/8 일지를 미리 쓰는 글. 날짜 거르기는 build() 가 한다 */
  /* 두 원천을 함께 — 메신저 일지(내가 든 방 · 보낸 때 ±14일) + 작성 일지(TBL_EMP_WORKLOG · 일지 날짜). 한쪽이 실패해도 다른 쪽은 그린다 */
  var pMsg=post('/emp/workLogList.do',{ frDt:addDays(f,-14), toDt:addDays(e,14), roomSeq:+document.getElementById('room').value||0 }).catch(function(){ return null; });
  var pWl=post('/emp/wlList.do',{ frDt:f, toDt:e }).catch(function(){ return null; });
  var pUsr=post('/emp/users.do',{}).catch(function(){ return null; });
  Promise.all([pMsg, pWl, pUsr]).then(function(r){
    if(my!==LOAD_REQ) return;
    var j=r[0], w=r[1], us=r[2];
    if(us && us.result==='OK'){ MASTER_IDS={}; USERS=[]; USER_OK={}; (us.list||[]).forEach(function(u){ var id=String(u.userId||'').trim(); if(!id) return; USER_OK[id]=1; if(String(u.mainGu||'').trim()==='1') MASTER_IDS[id]=1; else USERS.push({ userId:id, userNm:u.userNm||id }); }); }   /* 못 받으면 종전대로(일지 있는 사람만) */
    if((j && j.login==='N') || (w && w.login==='N')){ err('로그인이 끊겼습니다 — 다시 로그인해 주세요.'); document.getElementById('gBody').innerHTML='<tr><td class="empty">조회하지 못했습니다.</td></tr>'; return; }
    var okMsg = j && j.result==='OK', okWl = w && w.result==='OK';
    if(!okMsg && !okWl){ err((w&&w.message)||(j&&j.message)||'서버에서 답이 오지 않았습니다.'); document.getElementById('gBody').innerHTML='<tr><td class="empty">조회하지 못했습니다.</td></tr>'; return; }
    MSGS = okMsg ? (j.list||[]) : []; if(okMsg) roomsFill(j.rooms||[]);
    WLS = okWl ? (w.list||[]).map(function(x){ x.date=x.workDt; return x; }) : [];
    NO_TABLE = !okWl;
    var nb=document.getElementById('noTbl');
    nb.style.display = (!okWl || !okMsg) ? 'block' : 'none';
    nb.textContent = !okWl ? ('⚠ 작성 일지를 읽지 못했습니다 — '+((w&&w.message)||'서버 응답 없음')+' (메신저 일지만 보입니다 · 작성·체크는 안 됩니다)')
                   : !okMsg ? ('⚠ 메신저 일지를 읽지 못했습니다 — '+((j&&j.message)||'서버 응답 없음')+' (작성 일지만 보입니다)') : '';
    _loadedAt=Date.now(); _todayAt=todayIso(); ME=(okWl&&w.me)||(okMsg&&j.me)||ME; ME_NM=(okWl&&w.meNm)||(okMsg&&j.meNm)||ME_NM; if(okWl||okMsg) MASTER=(okWl&&w.master==='Y')||(okMsg&&j.master==='Y');
    build();
    /* ★처음 열면 직원 = 로그인한 나 (2026-12-07 사용자 「로그인 했을 때 자기 것으로 뜨게」) — 한 번만. 그 뒤엔 고른 대로(「전체」로 바꾸면 그대로 둔다) */
    if(!_empInit && ME){ _empInit=true; }   /* ★로그인하면 누구나 「전체」 격자 (2026-12-07 사용자 「로그인하면 전체 격자로 보는 것이 필요 — 일반 직원도 전체를 볼 수 있게」). 종전엔 일반 직원을 본인으로 골라 두었다 */
    render();
    wPrev(); if(TAB==='write') calLoad();
    if(_afterLoad){ var cb=_afterLoad; _afterLoad=null; cb(); }
  });
}
function roomsFill(rooms){
  ROOMS={}; var sel=document.getElementById('room'), cur=sel.value;
  var h='<option value="0">전체 방</option>';
  rooms.forEach(function(r){ ROOMS[r.roomSeq]=r; h+='<option value="'+r.roomSeq+'">'+esc((r.roomGb==='D'?'1:1 · ':'')+(r.dispNm||r.roomNm||('방 '+r.roomSeq)))+'</option>'; });
  sel.innerHTML=h; sel.value=cur; if(sel.value!==cur) sel.value='0';
}
function roomNm(seq){ var r=ROOMS[seq]; return r ? ((r.roomGb==='D'?'1:1 · ':'')+(r.dispNm||r.roomNm||('방 '+seq))) : ('방 '+seq); }

/* build — 글 → 직원×날짜 묶음(GROUPS) + 직원 목록(EMPS). 같은 직원·같은 날짜는 합친다(원문은 srcs 에 전부).
   ★이어 붙이는 차례 = 최근 보낸 글부터(2026-11-08 사용자 캡처 「이 경우 하단이 정리된 것 같은데」 — 상세는 최근 글부터인데 격자는 오래된 글부터라 어긋났다).
   서버는 REG_DTTM 오름차순으로 주므로 여기서 뒤집는다. 격자 칸·직원별·엑셀·인쇄가 전부 이 차례를 쓴다 */
function build(){
  var f=document.getElementById('frDt').value, e=document.getElementById('toDt').value;
  var map={}, emps={};
  USERS.forEach(function(u){ emps[u.userId]=u.userNm; });   /* 등록된 직원은 일지가 없어도 */
  MSGS.slice().sort(function(a,b){ return a.regDttm<b.regDttm?1:a.regDttm>b.regDttm?-1:(b.msgSeq||0)-(a.msgSeq||0); }).forEach(function(m){
    if(userOff(m.userId)) return;   /* 사용 안 함 계정 */
    var gs=parseWorkLog(m.msgTxt, m.regDttm);
    gs.forEach(function(g){
      if(g.date<f || g.date>e) return;
      var k=m.userId+'|'+g.date, o=map[k];
      if(!o){ o=map[k]={ userId:m.userId, userNm:m.userNm, date:g.date, items:[], srcs:[], src:'msg' }; }
      var sent=(m.regDttm||'').slice(0,10);
      g.items.forEach(function(t){ var p=msgParse(t); o.items.push({ t:p.t||t, b:p.b, st:p.st, msgSeq:m.msgSeq, sent:sent }); });
      if(!o.srcs.some(function(s){ return s.msgSeq===m.msgSeq; })) o.srcs.push({ msgSeq:m.msgSeq, regDttm:m.regDttm, roomSeq:m.roomSeq, text:m.msgTxt, hasDate:g.hasDate, sent:sent });
      emps[m.userId]=m.userNm;
    });
  });
  /* ★미리 쓴 예정은 격자에서 뺀다(2026-11-08 사용자 「그날 글이 있으면 전날 미리 쓴 예정은 격자에서 빼 주세요 — 하단에 클릭하면 있으니까」) :
     그 날짜 글이 <그날 이후에> 보낸 글에 있으면, 그보다 먼저 보낸 글의 같은 날짜 부분(전날 적어 둔 예정)은 items 에서 뺀다 — 격자·직원별·엑셀·인쇄 전부.
     그날 글이 아직 없으면(예정뿐) 그대로 보인다. 상세(srcs)는 원문 그대로 두고 그 글에 plan 표시만 */
  GROUPS=Object.keys(map).map(function(k){ var o=map[k];
    if(o.srcs.some(function(s){ return s.sent>=o.date; })){
      o.plan=o.items.filter(function(x){ return x.sent<o.date; }).length;
      if(o.plan){ o.items=o.items.filter(function(x){ return x.sent>=o.date; }); o.srcs.forEach(function(s){ if(s.sent<o.date) s.plan=true; }); }
    }
    return o; });
  /* ★작성 일지가 있으면 그 직원·날짜 칸은 작성 일지로 (2026-12-07) — 같은 날 메신저 글은 srcs 로 남겨 상세 아래에 «참고»로 보인다 */
  var byK={}; GROUPS.forEach(function(o){ byK[o.userId+'|'+o.date]=o; });
  WLS.forEach(function(w){
    if(w.date<f || w.date>e || userOff(w.userId)) return;
    var k=w.userId+'|'+w.date, old=byK[k];
    var o={ userId:w.userId, userNm:w.userNm, date:w.date, src:'wl', wl:w, items:wlItems(w.content), srcs: old ? old.srcs : [] };
    if(old) GROUPS[GROUPS.indexOf(old)]=o; else GROUPS.push(o);
    byK[k]=o; emps[w.userId]=w.userNm;
  });
  GROUPS.forEach(function(o){ o.mine = !!ME && !MASTER && o.userId===ME; });   /* ★본인 것은 본인만 · 마스터는 보기만 (2026-12-07 사용자 「마스터도 본인 것만 수정되게 · 본인 것은 본인이 · 마스터는 보기만 합니다」) */
  if(ME && !MASTER && !emps[ME]) emps[ME]=ME_NM||ME;   /* 기간 안에 내 일지가 없어도 직원 칸에서 나를 고를 수 있게 */
  EMPS=Object.keys(emps).filter(function(id){ return !MASTER_IDS[id]; }).map(function(id){ return { userId:id, userNm:emps[id] }; }).sort(function(a,b){ return a.userNm<b.userNm?-1:a.userNm>b.userNm?1:0; });
  var sel=document.getElementById('emp'), cur=sel.value, h='<option value="">전체</option>';
  EMPS.forEach(function(u){ h+='<option value="'+esc(u.userId)+'">'+esc(u.userNm)+(u.userId===ME && !MASTER?' (나)':'')+'</option>'; });
  sel.innerHTML=h; sel.value=cur; if(sel.value!==cur) sel.value='';
  SEL=null;
}
/* ★작성 대상 직원 (2026-12-07 사용자 「직원 선택되어 있어야 뜨게 작성되게」) — 일반 직원 = 로그인한 나 · 총괄관리자(마스터) = 직원 칸에서 고른 사람(「전체」면 없음 → 쓰기 창을 안 연다) */
function WU(){ return MASTER ? '' : ME; }   /* 쓰는 사람 = 로그인한 나 · 마스터는 없음(보기만 — 같은 날 대신 쓰기를 없앰) */
var MASTER_MSG='업무일지는 각 직원이 본인 계정으로 로그인해서 쓰고 체크합니다.';
function masterView(){ if(!MASTER) return false; _alertBox(MASTER_MSG,{icon:'ℹ️'}); return true; }
/* ★체크·쓰기·고치기는 직원을 고른 때만 (2026-12-07 사용자 「직원 선택 경우 체크 작동하게」 · 「입력 수정도 마찬가지」 · 「전체는 보여 주기만」) —
   직원 칸 = 그 사람이고, 그 사람이 나(마스터는 누구든)일 때. 「전체」면 보기만 */
function canEdit(uid){ var sel=document.getElementById('emp').value||'';
  if(NO_TABLE || MASTER || !uid || uid!==ME) return false;
  if(TAB==='write') return uid===WU();                 /* 내 일지 작성(달력) = 늘 쓰는 사람(일반 직원은 나 · 마스터는 고른 직원) */
  return sel===uid || (!sel && uid===ME);   /* ★격자·직원별 = 그 직원을 고른 때 · 「전체」여도 내 것은 바로 쓰고 고친다(2026-12-08 사용자 「이 상태에서도 수정 등록 가능하게」 — ⑱의 「전체는 보기만」을 내 것에 한해 거둠) */ // — 「전체」는 보기만(누구든 · 2026-12-07 사용자 「격자에서도 직원 선택 안 되어 있으면 메시지」) */
}
/* 고를 수 있는데 안 고른 상태(「전체」) — 체크·쓰기를 누르면 이 메시지. [○○ 님 고르기]를 누르면 직원 칸을 그 사람으로 */
function couldEdit(uid){ return !NO_TABLE && !MASTER && !!uid && uid===ME && !document.getElementById('emp').value; }
function empNeed(uid, ev){ if(ev){ ev.stopPropagation(); ev.preventDefault(); }
  var nm=(EMPS.filter(function(x){ return x.userId===uid; })[0]||{}).userNm || (uid===ME ? ME_NM : uid);
  _alertBox('「전체」는 <b>보기만</b> 합니다.<br>위 「직원」 칸에서 <b>'+esc(nm)+'</b> 님을 고르면 체크·쓰기·고치기가 됩니다.', { icon:'⚠️', okText:esc(nm)+' 님 고르기',
    onOk:function(){ var es=document.getElementById('emp'); es.value=uid; if(es.value!==uid) return; empChg(); } });
}
function WU_NM(){ var u=WU(); if(!u) return ''; if(u===ME && ME_NM) return ME_NM; var e=EMPS.filter(function(x){ return x.userId===u; })[0]; return e ? e.userNm : u; }
function wNeedEmp(){ if(masterView()) return true; if(WU()) return false; _alertBox('위 <b>「직원」</b> 칸에서 직원을 먼저 고르세요.<br>고른 직원의 업무일지를 보고 씁니다.',{icon:'⚠️'}); return true; }
/* 격자에서 내 일지 칸을 누르면 쓰기 창 (본인 것만 — canEdit 이 막는다) */
function wFor(uid, date, how){ if(uid!==ME) return; if(how==='msg') wImportOpen(date); else wGo(date, true); }
/* 직원 칸을 바꿀 때 — 내 일지 작성 탭에서는 본인만(다른 사람·「전체」를 고르면 알리고 「나」로 되돌린다) */
var CAL_PICK_MSG='위 <b>「직원」</b> 칸에서 직원을 먼저 고르세요.<br>고른 직원의 업무일지를 달력으로 봅니다.';
var EMP_PICK_MSG='위 <b>「직원」</b> 칸에서 직원을 먼저 고르세요.<br>직원별 탭은 고른 직원의 일지를 날짜 순으로 보여 줍니다.';
function empChg(){
  var es=document.getElementById('emp');
  if(TAB==='write' && MASTER){ render(); calLoad(); return; }   /* 마스터 = 고른 직원의 달력(「전체」면 모든 직원) · 보기만 */
  if(TAB==='write'){ render(); calLoad(); return; }   /* 일반 직원도 다른 직원 달력을 본다(보기만) · 「전체」= 내 달력 */
  render();
}
function qOf(){ return (document.getElementById('q').value||'').trim().toLowerCase(); }
function hit(t, q){ return !q || (t||'').toLowerCase().indexOf(q)>=0; }
/* 거른 묶음 — 직원·글자. 글자가 있으면 걸린 항목만 남긴다(한 항목도 안 걸리면 그 칸은 비운다) */
function view(){
  var q=qOf(), emp=document.getElementById('emp').value;
  return GROUPS.map(function(g){
    if(emp && g.userId!==emp) return null;
    var items=q ? g.items.filter(function(x){ return hit(x.t,q); }) : g.items;
    if(q && !items.length) return null;
    return { userId:g.userId, userNm:g.userNm, date:g.date, items:items, all:g.items.length, srcs:g.srcs, src:g.src, wl:g.wl, mine:canEdit(g.userId), plan:g.plan };
  }).filter(Boolean);
}

/* ── 격자 ── */
function render(){
  var V=view(), q=qOf(), emp=document.getElementById('emp').value;
  var days={}, cols={}, nItem=0, msgs={};
  V.forEach(function(g){ days[g.date]=1; cols[g.userId]=g.userNm; nItem+=g.items.length; g.srcs.forEach(function(s){ msgs[s.msgSeq]=1; }); });
  var _t=todayIso(); if(!q && ME && !MASTER && _t>=document.getElementById('frDt').value && _t<=document.getElementById('toDt').value) days[_t]=1;   /* 오늘 줄은 늘(내 일지를 격자에서 바로 쓰게) */
  var dayList=Object.keys(days).sort().reverse();
  var colList=EMPS.filter(function(u){ return emp ? u.userId===emp : (q ? !!cols[u.userId] : true); });   /* 「전체」 = 등록된 직원 전부(일지 없는 사람도 빈 열) · 글자 거르기 중엔 걸린 사람만 */
  document.getElementById('kEmp').innerHTML=colList.filter(function(u){ return cols[u.userId]; }).length+'<small>명</small>';
  document.getElementById('kDay').innerHTML=dayList.length+'<small>일</small>';
  document.getElementById('kItem').innerHTML=nItem+'<small>건</small>';
  document.getElementById('kMsg').innerHTML=Object.keys(msgs).length+'<small>건</small>';
  var dc={ N:0, Y:0, C:0 }; V.forEach(function(g){ if(g.src!=='wl') return; var c=stCnt(g.items); dc.N+=c.N; dc.Y+=c.Y; dc.C+=c.C; });
  var dTot=dc.N+dc.Y;
  document.getElementById('kDone').innerHTML = dTot ? (dc.Y+'<small>/ '+dTot+'줄 · '+Math.round(dc.Y*100/dTot)+'%</small>') : '—';
  var note=[]; if(emp){ var u=EMPS.filter(function(x){ return x.userId===emp; })[0]; note.push('직원 '+(u?u.userNm:emp)); } if(q) note.push('「'+q+'」 든 항목만');
  document.getElementById('kNote').style.display=note.length?'':'none'; document.getElementById('kNoteV').textContent=note.join(' · ');   /* 거를 때만(🔒 안내를 없애며 되돌림 · 2026-12-08) */   /* 늘 보인다 — 안내(kLock)를 직원을 안 골라도 보이게 (2026-12-08 사용자 「이름 선택 안 해도 메시지 기본적으로 보이게」) */
  var _se=document.getElementById('emp').value||''; document.getElementById('kLock').style.display = 'none';   /* 🔒 안내 없앰 — 마스터·직원 모두(2026-12-08 사용자 「제거해 주세요」 · 「직원 화면에서도 제거해 주세요」) */   /* 2026-12-07 사용자 「로그인 본인 아니면 작업할 수 없다고 메세지 표시만」 */
  if(TAB==='emp'){ renderEmp(V); return; }
  if(TAB==='write'){ calRender(); return; }
  var head='<tr><th class="dt">날짜</th>';
  colList.forEach(function(u){ var n=V.filter(function(g){ return g.userId===u.userId; }).reduce(function(a,g){ return a+g.items.length; },0); var me = !MASTER && u.userId===ME; head+='<th'+(me?' class="me" title="로그인한 나 — 이 열은 바로 쓰고 고칩니다"':'')+'>'+(me?'<span class="meck">✔</span>':'')+esc(u.userNm)+(me?'<span class="mek">(나)</span>':'')+'<span class="cnt">('+n+'건)</span></th>'; });
  head+='</tr>';
  document.getElementById('gHead').innerHTML=head;
  if(!dayList.length){ document.getElementById('gBody').innerHTML='<tr><td class="empty" colspan="'+(colList.length+1)+'">'+((MSGS.length||WLS.length)?'이 조건에 맞는 일지가 없습니다.':'기간 안에 일지가 없습니다 — [✏ 내 일지 작성]에서 써 보세요.')+'</td></tr>'; return; }
  var by={}; V.forEach(function(g){ by[g.userId+'|'+g.date]=g; });
  var h='';
  dayList.forEach(function(d){
    h+='<tr><td class="dt '+wcls(d)+'">'+esc(d)+'<small>'+wday(d)+'요일</small></td>';
    colList.forEach(function(u){
      var g=by[u.userId+'|'+d], mine=!MASTER && u.userId===ME, wr=mine && !NO_TABLE && canEdit(u.userId);
      var TD = wr ? '<td class="me wr" onclick="wFor(\''+esc(u.userId)+'\',\''+d+'\')" title="눌러서 이 날 업무일지 '+(g ? '쓰기·고치기' : '쓰기')+'">' : mine ? '<td class="me">' : '<td>';   /* 내 열 — 칸 전체가 누르는 자리 */
      if(!g){ h+=TD+'</td>'; return; }
      var on = SEL && SEL.userId===u.userId && SEL.date===d;
      var c=stCnt(g.items), late = g.src==='wl' && d<todayIso() && c.N>0;
      h+=TD+'<div class="cell'+(on?' on':'')+'"'+(wr ? '' : ' onclick="pick(\''+esc(u.userId)+'\',\''+d+'\')"')+' title="'+(g.mine && !NO_TABLE ? '누르면 이 날 업무일지 쓰기 창' : esc(g.userNm)+' 님 일지 — 보기만')+(g.src==='wl'?'':' (💬 메신저로 올린 일지)')+'">'
        +'<span class="n">'+g.items.length+'건'+(g.all>g.items.length?' / '+g.all:'')+'</span>'
        +(g.src==='wl' && c.Y ? ' <span class="n dn">완료 '+c.Y+'</span>' : '')
        +(late ? ' <span class="n lt" title="지난 날짜인데 아직 체크 안 된 줄">미완료 '+c.N+'</span>' : '')
        +(g.src!=='wl' ? ' <span class="n ms" title="직원 메신저로 올린 일지(읽기 전용)">💬 메신저</span>' : '')
        +'<div class="lns">';
      g.items.forEach(function(x, n){ var it = g.src==='wl' ? x : { t:x.t, st:x.st, no:(n+1)+'.' };
        h+=lnHtml(it, d<todayIso(), (!g.mine && couldEdit(g.userId) && !(x.hd && x.st==='N')) ? "empNeed('"+esc(g.userId)+"')" : (g.mine && !NO_TABLE) ? (g.src==='wl' ? ((x.hd && x.st==='N') ? '' : 'ckTog(null,'+g.wl.wlSeq+','+x.i+')') : (q ? '' : "msgTog('"+esc(g.userId)+"','"+d+"',"+n+",'grid')")) : '', q&&hit(x.t,q)?'hit':''); });   /* 글자 거르기 중엔 줄 차례가 달라 메신저 줄 네모는 막는다 */
      h+='</div></div></td>';
    });
    h+='</tr>';
  });
  document.getElementById('gBody').innerHTML=h;
}
/* 칸을 누르면 아래 상세 — 그 직원·그 날짜의 원문 글 전부(날짜 줄은 강조). ★글은 최근 보낸 것부터(2026-11-08 사용자 「최근일자 부터」 — 글 안의 날짜 차례는 원문 그대로) */
/* ★칸 누르기 (2026-12-07 사용자 「상단 클릭 보이는 하단 제거」) — 아래 상세 칸을 없앴다.
   내 일지(마스터는 누구 것이든) = 그 날 쓰기 창(메신저 일지 칸이면 창의 [📥 메신저 일지 넣기]로 옮긴다) · 남의 일지 = 짧은 안내만. 줄 체크는 칸 안 네모로 그대로 */
function pick(userId, date){
  var g=GROUPS.filter(function(x){ return x.userId===userId && x.date===date; })[0];
  if(!g) return;
  if(canEdit(g.userId)){ wFor(g.userId, date); return; }
  if(couldEdit(g.userId)){ empNeed(g.userId); return; }
  /* 남의 일지 = 아무 알림 없이 보기만 (2026-12-07 사용자 「격자, 내 일지 작성 클릭 시마다 메세지 제거」) */
}
/* 옛 아래 상세 칸 (쓰지 않음 — 되살리려면 위 pick 대신 이것을 부른다) */
function pickDtl(userId, date){
  var g=GROUPS.filter(function(x){ return x.userId===userId && x.date===date; })[0];
  if(!g) return;
  SEL={ userId:userId, date:date };
  if(g.src==='wl'){ pickWl(g); return; }
  var mineMsg = g.userId===ME && !NO_TABLE;
  var h='<div class="dh"><b>'+esc(g.userNm)+'</b> '+esc(date)+' ('+wday(date)+') · 항목 '+g.items.length+'건 · 글 '+g.srcs.length+'건'
    +' <small style="color:var(--dim)">💬 메신저 일지 · 읽기 전용</small>'
    +(mineMsg ? ' <button class="btn qb" onclick="wFor(\''+esc(g.userId)+'\',\''+date+'\',\'msg\')" title="이 날짜의 메신저 일지 줄을 내 작성 일지로 옮깁니다 — 저장하면 줄마다 체크할 수 있습니다">📥 옮겨서 체크하기</button>' : '')+(g.srcs.length>1?' <small style="color:var(--dim)">(최근 글부터)</small>':'')+(g.plan?' <small style="color:#b06a00" title="그날 이후에 보낸 글이 있어, 먼저 보낸 글의 이 날짜 부분(미리 쓴 예정)은 격자에서 뺐습니다 — 원문은 아래에 그대로">· 미리 쓴 예정 '+g.plan+'건은 격자에서 뺌</small>':'')+'<span class="bg" onclick="dtlBig()" id="dtlBg" title="상세를 크게 — 격자를 최소로 줄이고 이 칸이 나머지를 다 씁니다 (다시 누르면 원래대로)">⛶ 크게</span><span class="x" onclick="dtlClose()" title="닫기">✕</span></div>';
  g.srcs.slice().sort(function(a,b){ return a.regDttm<b.regDttm?1:a.regDttm>b.regDttm?-1:0; }).forEach(function(s){
    var body=esc(s.text).replace(/\r\n?/g,'\n').split('\n').map(function(ln){ return DATE_RE.test(ln) ? '<span class="dl">'+ln+'</span>' : ln; }).join('\n');
    h+='<div class="src"><div class="meta"><b>'+esc(s.regDttm)+'</b>'+esc(roomNm(s.roomSeq))+(s.hasDate?'':'<br><span style="color:#b06a00">날짜 줄 없음 — 보낸 날짜로</span>')+(s.plan?'<br><span style="color:#b06a00">미리 쓴 예정 — 격자에서 뺌</span>':'')+'</div><pre>'+body+'</pre></div>';
  });
  var d=document.getElementById('dtl'); d.innerHTML=h; d.className='card on'; d.scrollTop=0; dtlBigPaint();
  var cells=document.querySelectorAll('#gBody .cell.on'); for(var i=0;i<cells.length;i++) cells[i].classList.remove('on');
  render();
}
/* 작성 일지 상세 (2026-12-07) — 줄마다 큰 칩(내 것이면 눌러서 바꾼다) · [✏ 고치기] · 같은 날 메신저 글은 아래에 참고로 */
function pickWl(g){
  var w=g.wl, c=stCnt(g.items), date=g.date, d=document.getElementById('dtl'), keep=d.className.indexOf('on')>=0 ? d.scrollTop : 0;
  var h='<div class="dh"><b>'+esc(g.userNm)+'</b> '+esc(date)+' ('+wday(date)+') · '+g.items.length+'줄 · <span style="color:#0f6b5e">완료 '+c.Y+'</span> · 취소 '+c.C+' · '+(c.N && date<todayIso() ? '<span style="color:#b06a00">미완료 '+c.N+'</span>' : '남음 '+c.N)
    +(g.mine && !NO_TABLE ? ' <button class="btn qb" onclick="wFor(\''+esc(g.userId)+'\',\''+date+'\')">✏ 고치기</button>' : '')
    +'<span class="bg" onclick="dtlBig()" id="dtlBg" title="상세를 크게 — 격자를 최소로 줄이고 이 칸이 나머지를 다 씁니다 (다시 누르면 원래대로)">⛶ 크게</span><span class="x" onclick="dtlClose()" title="닫기">✕</span></div>';
  h+='<div class="wl">';
  g.items.forEach(function(x){ h+=lnHtml(x, date<todayIso(), (g.mine && !NO_TABLE && !(x.hd && x.st==='N')) ? 'ckTog(null,'+w.wlSeq+','+x.i+')' : ''); });
  h+='<div class="meta">작성 '+esc((w.regDttm||'').slice(0,16))+(w.updDttm ? ' · 마지막 수정 '+esc(w.updDttm.slice(0,16)) : '')+(g.mine ? ' · 칩을 누르면 바로 저장됩니다' : ' · '+esc(g.userNm)+' 님만 체크할 수 있습니다')+'</div></div>';
  if(g.srcs && g.srcs.length){
    h+='<div class="sech">같은 날 메신저 글 (참고 · '+g.srcs.length+'건) — 격자에는 위 작성 일지가 나옵니다</div>';
    g.srcs.slice().sort(function(a,b){ return a.regDttm<b.regDttm?1:a.regDttm>b.regDttm?-1:0; }).forEach(function(s){
      var body=esc(s.text).replace(/\r\n?/g,'\n').split('\n').map(function(ln){ return DATE_RE.test(ln) ? '<span class="dl">'+ln+'</span>' : ln; }).join('\n');
      h+='<div class="src"><div class="meta"><b>'+esc(s.regDttm)+'</b>'+esc(roomNm(s.roomSeq))+'</div><pre>'+body+'</pre></div>';
    });
  }
  d.innerHTML=h; d.className='card on'; d.scrollTop=keep; dtlBigPaint();
  render();
}
/* 칩 누르기 — 내 작성 일지의 그 줄을 － → 완료 → 취소 → － 로 바꾸고 바로 저장(내용 통째 · wlSave). 화면은 먼저 바꾸고, 실패하면 되돌린다.
   빠르게 여러 번 눌러도 저장은 차례로(_saveChain) — 보낼 때의 최신 내용을 보낸다 */
function ckTog(ev, seq, i){
  if(ev){ ev.stopPropagation(); ev.preventDefault(); }
  /* 같은 일지가 격자 자료(WLS)와 달력 자료(CAL.list) 두 곳에 있을 수 있다 — 둘 다 같이 바꾼다 */
  var ws=WLS.concat(CAL.list).filter(function(x){ return x.wlSeq===seq; }), w=ws[0];
  if(!w || !canEdit(w.userId)) return;
  var it=wlItems(w.content).filter(function(x){ return x.i===i; })[0]; if(!it || (it.hd && it.st==='N')) return;   /* 묶음 머리는 체크 없음(상태가 붙어 있으면 누르면 지운다) */
  var nv=lnApply(wlHtml(w.content), i, it.hd ? 'N' : ST_NEXT[it.st]), old=w.content; if(nv==null) return;
  function setAll(v){ ws.forEach(function(x){ x.content=v; }); }
  setAll(nv); wlRedraw();
  _saveChain=_saveChain.then(function(){
    return post('/emp/wlSave.do',{ workDt:w.date, content:w.content, userId:w.userId }).then(function(j){
      if(j && j.result==='OK') return;
      setAll(old); wlRedraw(); fail(j);
    }).catch(function(){ setAll(old); wlRedraw(); err('저장하지 못했습니다 — 서버에서 답이 오지 않았습니다.'); });
  });
}
/* 작성 일지만 바뀌었을 때 다시 그리기 — 고른 칸(SEL)과 상세를 그대로 둔다 */
function wlRedraw(){
  var keep=SEL; build(); SEL=keep;
  if(TAB==='write'){ render(); return; }
  if(SEL && TAB==='grid'){ var g=GROUPS.filter(function(x){ return x.userId===SEL.userId && x.date===SEL.date; })[0]; if(g){ pick(SEL.userId, SEL.date); return; } SEL=null; }
  render();
}
function dtlClose(){ SEL=null; document.getElementById('dtl').className='card'; render(); dtlGripPaint(); }
/* [⛶ 크게] — .cols.big 토글, localStorage 기억(konetWlDtlBig). 처음 상태는 작게 */
function dtlBigOn(){ try{ return localStorage.getItem('konetWlDtlBig')==='1'; }catch(e){ return false; } }
function dtlBig(){ var on=!dtlBigOn(); try{ localStorage.setItem('konetWlDtlBig', on?'1':'0'); if(on) localStorage.removeItem('konetWlGridH'); }catch(e){} dtlBigPaint(); }
function dtlBigPaint(){ var on=dtlBigOn(); var c=document.querySelector('.cols'); if(c) c.classList.toggle('big', on); var b=document.getElementById('dtlBg'); if(b) b.textContent=on?'⛶ 작게':'⛶ 크게'; dtlGripPaint(); }
/* 높이 막대 — 끌면 격자 높이 고정(상세가 나머지) · 더블클릭 = 자동 · 기억(konetWlGridH). [⛶ 크게] 를 누르면 막대 고정은 푼다(둘 중 나중 것이 이긴다) */
function dtlGripH(){ try{ var v=parseInt(localStorage.getItem('konetWlGridH'),10); return v>0?v:0; }catch(e){ return 0; } }
function dtlGripSet(h){ var c=document.querySelector('.cols'), g=document.getElementById('gridWrap'); if(!c||!g) return;
  if(h>0){ g.style.height=h+'px'; c.classList.add('fixed'); } else { g.style.height=''; c.classList.remove('fixed'); } }
function dtlGripPaint(){ var gr=document.getElementById('dtlGrip'), d=document.getElementById('dtl'); if(!gr||!d) return;
  var on=d.className.indexOf('on')>=0 && TAB==='grid'; gr.classList.toggle('show', on);
  dtlGripSet(on ? dtlGripH() : 0); }
(function(){
  var gr=document.getElementById('dtlGrip'); if(!gr) return;
  var sy=0, sh=0, cur=0, dragging=false;
  function lim(h){ var c=document.querySelector('.cols'); var max=Math.max(200, (c?c.clientHeight:0)-160); return Math.min(max, Math.max(120, Math.round(h))); }
  gr.addEventListener('mousedown', function(e){ if(e.button!==0) return; e.preventDefault(); var g=document.getElementById('gridWrap');
    sy=e.clientY; sh=g.getBoundingClientRect().height; cur=0; dragging=true; gr.classList.add('drag'); document.body.style.userSelect='none'; });
  document.addEventListener('mousemove', function(e){ if(!dragging) return; cur=lim(sh+(e.clientY-sy)); dtlGripSet(cur); });
  document.addEventListener('mouseup', function(){ if(!dragging) return; dragging=false; gr.classList.remove('drag'); document.body.style.userSelect='';
    if(cur>0){ try{ localStorage.setItem('konetWlGridH', String(cur)); localStorage.setItem('konetWlDtlBig','0'); }catch(ex){} dtlBigPaint(); } });
  gr.addEventListener('dblclick', function(){ try{ localStorage.removeItem('konetWlGridH'); }catch(ex){} dtlGripSet(0); });
})();

/* ── 직원별 보기 — 한 명을 고르면 날짜 순 목록(★최근 날짜가 위 — 2026-11-08 사용자 「직원별 최근것부터」, 처음 판은 오래된 것부터). 직원 칸이 「전체」면 첫 직원. 인쇄·엑셀도 eRows 를 써 같은 차례 ── */
function tab(t){
  if(t==='write' && !WRITE_ON) return;   /* 작성 탭 숨김(2026-11-08) — 메신저에서 쓴다 */
  /* ★내 일지 작성 = 로그인한 본인 것만 (2026-12-07 사용자 「내 일지 작성 시 직원 선택 안 되어 있으면 메시지 처리」) —
     직원 칸이 「전체」거나 다른 사람이면 「나」로 바꾸고 알린다. 로그인 계정을 모르면 들어가지 않는다 */
  if(t==='write'){
    if(!ME && !MASTER){ _alertBox('로그인한 계정을 확인하지 못해 내 일지를 쓸 수 없습니다.<br>[조회]를 다시 누르거나, 다시 로그인해 주세요.',{icon:'⚠️'}); return; }
    var esw=document.getElementById('emp');
    if(false && !MASTER && esw.value && esw.value!==ME){   /* 2026-12-07 사용자 「직원도 볼 수는 있게」 — 다른 직원을 골라 둔 채면 그 달력(보기만) */   /* 다른 직원을 골라 둔 채면 나로 바꾸고 알린다 · 「전체」는 그대로(달력은 늘 내 것) — 마스터도 같다 */
      var was=esw.value ? ((EMPS.filter(function(u){ return u.userId===esw.value; })[0]||{}).userNm||esw.value) : '';
      esw.value=ME; _empAuto='';
      _alertBox((was ? '직원이 「'+esc(was)+'」 님으로 골라져 있었습니다.' : '직원이 선택되어 있지 않았습니다(전체).')
        +'<br>내 일지 작성은 <b>로그인한 본인 것만</b> 쓸 수 있어 직원을 「'+esc(ME_NM||ME)+'(나)」로 바꿨습니다.',{icon:'ℹ️'});
    }
  }
  /* ★탭마다 직원 칸 (2026-12-08 사용자 「격자는 전체로 · 직원별·내 일지 작성은 로그인한 사람 선택되게 — 마스터 빼고」) :
     일반 직원 = 격자로 오면 「전체」 · 직원별·내 일지 작성으로 오면 「나」. 탭 안에서는 고른 대로. 마스터는 건드리지 않는다 */
  var est=document.getElementById('emp');
  if(t==='grid'){ est.value=''; _empAuto=''; }   /* [격자] 단추 = 늘 「전체」 — 마스터 포함 · 격자에서 다시 눌러도 (2026-12-08 사용자 「격자를 누르면 전체로 표시」) */
  else if(!MASTER && ME && t!==TAB){ est.value=ME; if(est.value!==ME) est.value=''; _empAuto=''; }
  TAB=t;
  document.getElementById('tbGrid').className='tb'+(t==='grid'?' on':''); document.getElementById('tbEmp').className='tb'+(t==='emp'?' on':''); document.getElementById('tbWrite').className='tb'+(t==='write'?' on':'');
  document.getElementById('gridWrap').style.display = t==='grid' ? '' : 'none';
  document.getElementById('dtl').style.display = t==='grid' && SEL ? 'block' : 'none'; dtlGripPaint();
  document.getElementById('empWrap').style.display = t==='emp' ? '' : 'none';
  document.getElementById('writeWrap').style.display = t==='write' ? 'flex' : 'none';
  if(t==='write'){ calInit(); return; }

  /* 직원별 탭이 「전체」를 첫 직원으로 바꾼 것은 그 탭 안에서만 — 격자로 돌아오면 「전체」로 되돌린다(손으로 고른 직원은 그대로). 2026-11-08 왕복 지적 */
  var es=document.getElementById('emp');
  /* ★직원별 탭인데 직원 칸이 「전체」면 알린다 (2026-12-07 사용자 「직원별 탭에서도 직원 선택 안 되어 있으면 메시지」 — 종전엔 첫 직원을 저절로 골랐다) */
  if(_empAuto && es.value===_empAuto) es.value=''; _empAuto='';   /* 직원별 「전체」 = 모든 직원(누구나 · 2026-12-08) — 알림 없음 */
  render();
}
function eRows(V){
  var emp=document.getElementById('emp').value;
  return V.filter(function(g){ return !emp || g.userId===emp; }).sort(function(a,b){ return a.date<b.date?1:a.date>b.date?-1:(a.userNm||'')<(b.userNm||'')?-1:(a.userNm||'')>(b.userNm||'')?1:0; });   /* 최근이 위 · 마스터 「전체」 = 모든 직원 */
}
function renderEmp(V){
  var emp=document.getElementById('emp').value, u=EMPS.filter(function(x){ return x.userId===emp; })[0];
  var rows=eRows(V);
  var all=!emp;   /* 「전체」 = 모든 직원 — 날짜 칸 밑에 이름 · 내 줄은 canEdit 로 체크 */
  document.getElementById('eTitle').textContent = u ? u.userNm : all ? '전체 직원' : '직원을 고르세요';
  document.getElementById('eSub').textContent = document.getElementById('frDt').value+' ~ '+document.getElementById('toDt').value+' · '+rows.length+'일 · '+rows.reduce(function(a,g){ return a+g.items.length; },0)+'건';
  if(!u && !all){ document.getElementById('eBody').innerHTML='<tr><td class="empty" colspan="7">위 「직원」에서 한 명을 고르세요.</td></tr>'; return; }
  if(!rows.length){ document.getElementById('eBody').innerHTML='<tr><td class="empty" colspan="7">이 기간에 '+(u ? esc(u.userNm)+'의 ' : '')+'일지가 없습니다.</td></tr>'; return; }
  var h='';
  rows.forEach(function(g){
    g.items.forEach(function(x, i){
      var m=itemMeta(g, x);
      var wr = g.mine && !NO_TABLE && !MASTER && g.userId===ME;
      h+='<tr class="st'+(x.st||'N')+(i===0?' d0':'')+(wr?' wr':'')+'"'+(wr ? ' onclick="wFor(\''+esc(g.userId)+'\',\''+g.date+'\')" title="눌러서 이 날 업무일지 쓰기·고치기"' : '')+'>';
      if(i===0) h+='<td class="c '+wcls(g.date)+'" rowspan="'+g.items.length+'">'+esc(g.date)+(all ? '<div class="enm">'+esc(g.userNm)+'</div>' : '')+'</td><td class="c '+wcls(g.date)+'" rowspan="'+g.items.length+'">'+wday(g.date)+'</td>';
      h+='<td class="r">'+esc(x.no ? x.no.replace(/[.)]$/,'') : (x.hd ? '' : i+1))+'</td><td class="c">'+(ckHtml(g, x, i)||(x.hd?'':'<span style="color:#c3ccd5">－</span>'))+'</td><td>'+(x.hd?'<b class="tx">':'<span class="tx">')+(x.html||esc(x.t))+(x.hd?'</b>':'</span>')+'</td><td class="meta">'+esc(m.when)+'</td><td class="meta">'+esc(m.from)+'</td></tr>';
    });
  });
  document.getElementById('eBody').innerHTML=h;
}
/* 한 줄의 «언제·어디서» — 작성 일지 = 마지막 저장 때 · 「업무일지(작성)」 / 메신저 일지 = 보낸 때 · 방 이름 */
function itemMeta(g, x){
  if(g.src==='wl') return { when:((g.wl.updDttm||g.wl.regDttm)||'').slice(0,16), from:'업무일지(작성)' };
  var s=g.srcs.filter(function(z){ return z.msgSeq===x.msgSeq; })[0]||{};
  return { when:s.regDttm||'', from:roomNm(s.roomSeq) };
}
function stTxt(g, x){ if(x.hd && (x.st||'N')==='N') return ''; var st=x.st||'N'; return st==='Y' ? '완료' : st==='C' ? '취소' : (g.src==='wl' ? '미완료' : ''); }
/* 엑셀 — 날짜·요일·번호·상태·항목·작성/보낸 때·출처 (XLSX 가 없으면 CSV)
   ★「전체」도 내려받는다 (2026-12-08 사용자 「직원별 업무일지도 엑셀출력」 — 종전엔 한 명을 골라야만 됐고, 직원별 기본이 「전체」가 되며 막혀 보였다) :
     한 명 = 시트 1장(종전 그대로) · 「전체」 = 첫 시트 「전체」(직원 열 추가, 날짜 최근 위·같은 날 이름 차례) + 직원마다 시트 1장(이름 차례). 화면 목록(eRows)과 같은 자료·같은 차례 */
function eLine(g, x, i, withNm){ var m=itemMeta(g, x), r=[g.date, wday(g.date)]; if(withNm) r.push(g.userNm||g.userId); return r.concat([x.no ? x.no.replace(/[.)]$/,'') : (x.hd ? '' : i+1), stTxt(g, x), x.hd ? '['+x.t+']' : x.t, m.when, m.from]); }
function eData(rows, withNm){
  var out=[]; (rows||eRows(view())).forEach(function(g){ g.items.forEach(function(x,i){ out.push(eLine(g, x, i, withNm)); }); }); return out;
}
function fnSafe(s){ return (s||'').replace(/[\\/:*?"<>|]/g,'_'); }
/* 시트 한 장 — 머리 = 제목 / 빈 줄 / 열 이름(초록) · 상태 칸 색 */
function eSheet(title, data, withNm){
  var head=['날짜','요일'].concat(withNm ? ['직원'] : []).concat(['번호','상태','항목','작성·보낸 때','출처']), n=head.length, sc=withNm ? 4 : 3;
  var aoa=[[title], [], head].concat(data);
  var ws=XLSX.utils.aoa_to_sheet(aoa);
  ws['!cols']=[{wch:12},{wch:5}].concat(withNm ? [{wch:10}] : []).concat([{wch:5},{wch:7},{wch:60},{wch:20},{wch:24}]);
  ws['!merges']=[{ s:{r:0,c:0}, e:{r:0,c:n-1} }];
  var TH={ font:{ bold:true, color:{ rgb:'FFFFFF' } }, fill:{ patternType:'solid', fgColor:{ rgb:'137A6C' } }, alignment:{ horizontal:'center' } };
  for(var c=0;c<n;c++){ var ref=XLSX.utils.encode_cell({ r:2, c:c }); if(ws[ref]) ws[ref].s=TH; }
  for(var r=3;r<aoa.length;r++){ var sr=XLSX.utils.encode_cell({ r:r, c:sc }); var sv=aoa[r][sc];
    if(ws[sr]) ws[sr].s={ alignment:{ horizontal:'center' }, font:{ bold:sv==='완료', color:{ rgb: sv==='완료' ? '0F6B5E' : sv==='미완료' ? 'B06A00' : '7A8794' } } }; }
  var t0=XLSX.utils.encode_cell({ r:0, c:0 }); if(ws[t0]) ws[t0].s={ font:{ bold:true, sz:14 } };
  return { ws:ws, aoa:aoa };
}
/* 직원별로 묶기 — 이름 차례 */
function eByEmp(rows){
  var m={}, order=[];
  rows.forEach(function(g){ if(!m[g.userId]){ m[g.userId]={ userId:g.userId, userNm:g.userNm||g.userId, rows:[] }; order.push(m[g.userId]); } m[g.userId].rows.push(g); });
  return order.sort(function(a,b){ return a.userNm<b.userNm?-1:a.userNm>b.userNm?1:0; });
}
function eExcel(){
  var emp=document.getElementById('emp').value, u=EMPS.filter(function(x){ return x.userId===emp; })[0], all=!emp;
  if(!u && !all){ _alertBox('위 「직원」에서 한 명을 고르세요.',{icon:'⚠️'}); return; }
  var rows=eRows(view()); if(!rows.length){ _alertBox('내려받을 일지가 없습니다.',{icon:'⚠️'}); return; }
  var tag=document.getElementById('frDt').value+'~'+document.getElementById('toDt').value, who=all ? '전체 직원' : u.userNm;
  var file=fnSafe('직원 업무일지 '+who+' '+tag);
  if(window.XLSX && XLSX.utils){
    var wb=XLSX.utils.book_new(), used={};
    var addSheet=function(nm, sh){ var base=fnSafe(nm).replace(/[\[\]]/g,'_').slice(0,31)||'시트', k=base, i=2; while(used[k]){ k=(base.slice(0,28)+'_'+i++); } used[k]=1; XLSX.utils.book_append_sheet(wb, sh.ws, k); };
    if(all){
      addSheet('전체', eSheet('직원 업무일지 — 전체 직원 · '+tag, eData(rows, true), true));
      eByEmp(rows).forEach(function(p){ addSheet(p.userNm, eSheet('직원 업무일지 — '+p.userNm+' · '+tag, eData(p.rows, false), false)); });
    } else addSheet('업무일지_'+u.userNm, eSheet('직원 업무일지 — '+u.userNm+' · '+tag, eData(rows, false), false));
    XLSX.writeFile(wb, file+'.xlsx');
  } else {
    var aoa=[['직원 업무일지 — '+who+' · '+tag], [], ['날짜','요일'].concat(all ? ['직원'] : []).concat(['번호','상태','항목','작성·보낸 때','출처'])].concat(eData(rows, all));
    var csv='\ufeff'+aoa.map(function(r){ return r.map(function(v){ return '"'+(''+(v==null?'':v)).replace(/"/g,'""')+'"'; }).join(','); }).join('\r\n');
    var el=document.createElement('a'); el.href=URL.createObjectURL(new Blob([csv],{type:'text/csv;charset=utf-8'})); el.download=file+'.csv'; document.body.appendChild(el); el.click(); document.body.removeChild(el);
  }
  _toast('엑셀을 내려받습니다.'+(all ? ' (전체 + 직원마다 시트)' : ''),'ok');
}
/* 인쇄 — ★새 창에 그린다. 이 화면은 셸 iframe 이라 여기서 window.print() 를 부르면 셸이 찍힌다 */
function ePrint(){
  var emp=document.getElementById('emp').value, u=EMPS.filter(function(x){ return x.userId===emp; })[0], all=!emp;
  if(!u && !all){ _alertBox('위 「직원」에서 한 명을 고르세요.',{icon:'⚠️'}); return; }
  var rows=eRows(view()); if(!rows.length){ _alertBox('인쇄할 일지가 없습니다.',{icon:'⚠️'}); return; }
  if(all) u={ userNm:'전체 직원' };   /* 「전체」 = 직원마다 묶어 (이름 차례 · 사람마다 이름 머리) — 2026-12-08 엑셀과 함께 */
  var tag=document.getElementById('frDt').value+' ~ '+document.getElementById('toDt').value, b='';
  var groups = all ? eByEmp(rows) : [{ rows:rows }];
  groups.forEach(function(p){ if(all) b+='<h2 class="emp">👤 '+esc(p.userNm)+'</h2>'; p.rows.forEach(function(g){ b+='<h3>'+esc(g.date)+' ('+wday(g.date)+')</h3><ol>'; g.items.forEach(function(x){ var s=stTxt(g, x); b+= x.hd ? '</ol><div class="hd">'+(x.html||esc(x.t))+'</div><ol>' : '<li'+(x.no?' value="'+parseInt(x.no,10)+'"':'')+'>'+(s ? '<span class="s s'+(x.st||'N')+'">'+s+'</span> ' : '')+(x.html||esc(x.t))+'</li>'; }); b+='</ol>'; }); });
  var html='<!DOCTYPE html><html lang="ko"><head><meta charset="UTF-8"><title>직원 업무일지 — '+esc(u.userNm)+'</title><style>@page{margin:0}body{font-family:"맑은 고딕",sans-serif;padding:14mm 12mm;font-size:13px;color:#1f2a37}h2{margin:0 0 2px;font-size:19px}h3{margin:12px 0 3px;font-size:14px;color:#137a6c;border-bottom:1px solid #cfe0da;padding-bottom:2px}ol{margin:0 0 4px;padding-left:22px;line-height:1.5}.s{display:inline-block;min-width:38px;text-align:center;font-size:11px;font-weight:700;border:1px solid #cfd6dd;border-radius:8px;color:#7a8794}.sY{color:#0f6b5e;border-color:#7cc0ad}.sN{color:#b06a00;border-color:#f0b35a}.hd{font-weight:700;margin:6px 0 2px}h2.emp{margin:18px 0 0;font-size:16px;color:#1f3b4d;border-bottom:2px solid #137a6c;padding-bottom:3px}</style></head><body><h2>📋 직원 업무일지 — '+esc(u.userNm)+'</h2><div class="s0" style="color:#6b7a89;font-size:12px;margin-bottom:12px">'+esc(tag)+' · '+rows.length+'일 · '+rows.reduce(function(a,g){ return a+g.items.length; },0)+'건</div>'+b+'<script>window.onload=function(){ setTimeout(function(){ window.print(); },250); }; window.onafterprint=function(){ window.close(); };<\/script></body></html>';
  var w=window.open('','_blank'); if(!w){ _alertBox('팝업이 차단됐습니다. 이 사이트의 팝업을 허용해 주세요.',{icon:'⚠️'}); return; }
  w.document.open(); w.document.write(html); w.document.close();
}

/* ══════════════════════════════════════════════════════════════════════════
   ✏ 내 일지 작성 (2026-12-07) — 날짜 하나 = 일지 한 장(TBL_EMP_WORKLOG).
   ① 달력(대표자 일정처럼) — 날짜 칸을 누르면 그 날 쓰기 창, 줄 앞 네모 = 바로 저장(ckTog)
   ② 쓰기 창 = 대표자 일정과 같은 편집기(같은 날 사용자 「대표자처럼 작성편집스타일도 동일하게」) — 굵게·기울임·밑줄·취소선 · 글꼴 · 크기 · 글자색 · 형광펜 ·
      🔢 번호 정리 · 목록 · 정렬 · 서식 지우기 · 되돌리기. 「1. 무엇」 끝에서 Enter = 「2. 」 저절로(번호만 남은 줄에서 Enter = 번호 끝 → 묶음 머리를 쓴다).
      붙여 넣은 글은 걸러서(clean · 그림은 빠진다). Ctrl+S 저장 · Esc 닫기 · 고친 채 닫으면 묻는다.
   저장 = /emp/wlSave.do {workDt, content(HTML)} — 내용이 비면 지운다. WR = { date, seq, w, req, dirty }
   ══════════════════════════════════════════════════════════════════════════ */
var WR={ date:'', seq:0, w:null, req:0, dirty:false };

/* ── 내 일지 달력 (2026-12-07 사용자 「대표자일정처럼 여기에서 일자선택하고 작성하게」) ──
   한 달(앞뒤 주 포함 6주) 내 작성 일지를 날짜 칸에 줄로(대표자 일정 달력과 같은 모양 · 일·토 칸은 좁게).
   작성 일지가 없는 날에 내가 메신저로 올린 일지가 있으면 회색(읽기 전용 · 칸을 누르면 쓰기 창의 [📥 메신저 일지 넣기]).
   자료 = /emp/wlList.do(그 6주) 중 내 것 + 격자가 읽어 둔 메신저 글(MSGS) */
var CAL={ ym:'', list:[], msgs:[], req:0, pick:'' };
/* 달력이 쓰는 메신저 글 = 격자가 읽어 둔 것(MSGS) + 달력이 제 6주로 따로 읽은 것(CAL.msgs) — 같은 글은 한 번 (2026-12-07 사용자 「기존 작성된 것 여기 들어오게 달력에」 : 격자 기간 밖 달의 메신저 일지도) */
function calMsgs(){ var seen={}, out=[]; MSGS.concat(CAL.msgs).forEach(function(m){ if(seen[m.msgSeq]) return; seen[m.msgSeq]=1; out.push(m); }); return out; }
function calRange(ym){
  var y=+ym.slice(0,4), m=+ym.slice(5,7), first=new Date(y, m-1, 1), start=new Date(y, m-1, 1-first.getDay());
  return { from:iso(start), to:addDays(iso(start), 41) };
}
function calInit(){ if(!CAL.ym) CAL.ym=todayIso().slice(0,7); calLoad(); }
function calMove(n){ var y=+CAL.ym.slice(0,4), m=+CAL.ym.slice(5,7)-1+n; var d=new Date(y, m, 1); CAL.ym=d.getFullYear()+'-'+pad2(d.getMonth()+1); calLoad(); }
function calToday(){ CAL.ym=todayIso().slice(0,7); CAL.pick=todayIso(); calLoad(); }
function calLoad(){
  if(!CAL.ym) return;
  var my=++CAL.req, r=calRange(CAL.ym);
  calRender();
  /* 메신저 일지도 그 6주로(보낸 때는 앞뒤 14일 넓혀 · 내가 든 방 전부) — 오면 다시 그린다. 실패해도 작성 일지는 그린다 */
  post('/emp/workLogList.do',{ frDt:addDays(r.from,-14), toDt:addDays(r.to,14), roomSeq:0 }).then(function(j){ if(my!==CAL.req) return; CAL.msgs=(j && j.result==='OK') ? (j.list||[]) : []; calRender(); }).catch(function(){});
  post('/emp/wlList.do',{ frDt:r.from, toDt:r.to }).then(function(j){
    if(my!==CAL.req) return;
    if(!j || j.result!=='OK'){ CAL.list=[]; calRender(); return; }
    if(j.me) ME=j.me;
    var u=CU(); CAL.list=(j.list||[]).map(function(x){ x.date=x.workDt; return x; }).filter(function(x){ return !userOff(x.userId) && (u ? x.userId===u : (MASTER && !MASTER_IDS[x.userId])); });   /* 마스터 「전체」 = 모든 직원 */
    calRender();
  }).catch(function(){ if(my!==CAL.req) return; CAL.list=[]; calRender(); });
}
/* 달력에 보이는 사람 — 일반 직원 = 나 · 마스터 = 직원 칸(「전체」면 빈 값 = 모든 직원) */
function CU(){ var v=document.getElementById('emp').value||''; return MASTER ? v : (v||ME); }   /* 2026-12-07 사용자 「직원도 마스터처럼 볼 수는 있게」 — 일반 직원도 다른 직원을 고르면 그 달력(보기만) · 「전체」= 나 */
function calView(){ return MASTER || CU()!==ME; }   /* 보기만 달력 */
function calPeople(){ var u=CU(); if(u) return [u]; if(!MASTER) return [];   /* 마스터 「전체」 = 일지 있는 직원 전부(이름 차례) */
  var nm={}; CAL.list.forEach(function(w){ nm[w.userId]=w.userNm; }); calMsgs().forEach(function(m){ if(!nm[m.userId]) nm[m.userId]=m.userNm; });
  return Object.keys(nm).filter(function(id){ return !MASTER_IDS[id] && !userOff(id); }).sort(function(a,b){ return (nm[a]||a)<(nm[b]||b)?-1:(nm[a]||a)>(nm[b]||b)?1:0; }); }
function calNm(u){ var w=CAL.list.filter(function(x){ return x.userId===u; })[0]; if(w) return w.userNm; var m=calMsgs().filter(function(x){ return x.userId===u; })[0]; if(m) return m.userNm; var e=EMPS.filter(function(x){ return x.userId===u; })[0]; return e ? e.userNm : u; }
function calRender(){
  var el=document.getElementById('cal'); if(!el || !CAL.ym) return;
  var r=calRange(CAL.ym), t=todayIso(), by={}, sum={ d:0, Y:0, N:0, late:0, m:0 }, PP=calPeople();
  CAL.list.forEach(function(w){ by[w.userId+'|'+w.date]=w; });
  document.getElementById('calYm').textContent=CAL.ym.slice(0,4)+'년 '+(+CAL.ym.slice(5,7))+'월';
  var h=''; ['일','월','화','수','목','금','토'].forEach(function(n,i){ h+='<div class="wh'+(i===0?' sun':i===6?' sat':'')+'">'+n+'</div>'; });
  for(var k=0;k<42;k++){
    var d=addDays(r.from, k), dw=k%7, out=d.slice(0,7)!==CAL.ym, cls='dc'+(dw===0?' sun':dw===6?' sat':'')+(out?' out':'')+(d===t?' tdy':'')+(d===CAL.pick?' pick':'');
    h+='<div class="'+cls+'" onclick="calOpen(\''+d+'\')" title="'+d+(calView() ? '' : ' — 눌러서 이 날 일지 쓰기·고치기')+'"><span class="dn">'+(+d.slice(8,10))+'</span>';
    var dayM=false;
    PP.forEach(function(p){ var w=by[p+'|'+d], who=(MASTER && !CU()) ? '<span class="who">'+esc(calNm(p))+'</span>' : '';   /* 「전체」면 칸마다 이름 */
    if(w){
      var L=wlItems(w.content), c=stCnt(L), late=d<t && c.N>0;
      if(!out){ sum.d++; sum.Y+=c.Y; sum.N+=c.N; if(late) sum.late+=c.N; }
      h+='<div class="ev'+(late?' late':'')+'"><div class="eh">'+who+(c.N+c.Y+c.C)+'건 · 끝 '+(c.Y+c.C)+(late?' · <span class="lt">미완료 '+c.N+'</span>':'')+'</div>';
      L.forEach(function(x){ h+=lnHtml(x, d<t, (NO_TABLE || calView() || (x.hd && x.st==='N')) ? '' : 'ckTog(null,'+w.wlSeq+','+x.i+')'); });
      h+='</div>';
    } else {
      var mg=wMsgGroupFor(p, d);
      if(mg && mg.items.length && !out) dayM=true;
      if(mg && mg.items.length){ h+='<div class="ev ms" title="메신저로 올린 일지'+(calView() ? '' : ' — 줄 앞 네모를 누르면 업무일지로 옮겨 체크합니다 · 칸을 누르면 쓰기 창')+'"><div class="eh">'+who+'💬 메신저 '+mg.items.length+'건</div>';
        var mok=!NO_TABLE && !calView() && p===ME;
        mg.items.forEach(function(x, n){ h+=lnHtml({ t:x.t, st:x.st, no:(n+1)+'.' }, false, mok ? "msgTog('"+esc(p)+"','"+d+"',"+n+",'cal')" : ''); }); h+='</div>'; }
    }
    });
    if(dayM) sum.m++;
    h+='</div>';
  }
  el.innerHTML=h;
  /* ★칸 폭 = 내용에 맞게 (2026-12-07 사용자 「칸 폭도 대표자처럼 내용에 맞게」 — ceoSched calRows 와 같은 규칙) :
     내용 있는 요일 = 내용 폭까지(자리가 모자라면 같이 줄고 글이 접힌다 · 칸 최대 520px) · 빈 요일 = 바닥 64px · 맨 끝(토)은 남는 폭을 채운다 */
  var colHas=[0,0,0,0,0,0,0];
  [].forEach.call(el.querySelectorAll('.dc'), function(c, i){ if(c.querySelector('.ev')) colHas[i%7]=1; });
  var any=colHas.some(Boolean);
  el.style.gridTemplateColumns=colHas.map(function(v, j){ return (any && v && j<6) ? 'minmax(64px, max-content)' : 'minmax(64px, auto)'; }).join(' ');
  document.getElementById('calSum').innerHTML = (calView() ? '<b>'+(CU() ? esc(calNm(CU())) : '전체 직원')+'</b> · 보기만 · ' : '') + (sum.d ? ('이 달 <b>'+sum.d+'</b>일 · 완료 <b>'+sum.Y+'</b> · 미완료 <b'+(sum.late?' class="late"':'')+'>'+sum.N+'</b>'+(sum.late?' (지난 날 '+sum.late+')':'')) : '이 달 작성한 일지가 없습니다') + (sum.m ? ' · <span style="color:#6b7a89">💬 메신저로 올린 날 '+sum.m+'일(읽기 전용)</span>' : '');
}
function calOpen(d){ if(!MASTER && CU()!==ME){ CAL.pick=d; calRender(); calViewMsg(); return; }   /* 다른 직원 달력 = 보기만 */
  if(MASTER){ CAL.pick=d; calRender(); calViewMsg(); return; } if(wNeedEmp()) return; CAL.pick=d; calRender(); wGo(d); }   /* 마스터는 보기만 — 칸을 눌러도 고르기만 */
/* 보기만 달력의 칸·줄을 누르면 격자와 같은 알림 (2026-12-07 사용자 「여기도 격자처럼 메세지 처리」) */
function calViewMsg(){ return;   /* 2026-12-07 사용자 「클릭 시마다 메세지 제거」 — 알림 없이 보기만 */
  if(NO_TABLE){ _toast('업무일지 표가 없어 쓰고 고칠 수 없습니다','info'); return; } _toast(calNm(CU())+' 님 일지입니다 — '+(MASTER ? '각 직원이 본인 계정으로 씁니다' : '본인만 쓰고 고칠 수 있습니다'), 'info'); }
/* [⤵ 미완료 가져오기] — 오늘 일지를 열고 지난 미완료 줄을 이어 붙인다(저장은 창에서) */
function calCarry(){ if(!MASTER && CU()!==ME){ _alertBox('지금은 <b>'+esc(calNm(CU()))+'</b> 님 달력을 보고 있습니다(보기만).<br>내 일지는 위 「직원」 칸을 나(또는 전체)로 바꾸면 씁니다.',{icon:'ℹ️'}); return; } if(wNeedEmp()) return; CAL.pick=todayIso(); wGo(todayIso(), false, function(){ wCarry(); }); }

/* ══ 편집기 (대표자 일정 ceoSched.jsp 편집기와 같은 것 — 그쪽을 고치면 여기도 본다) ══ */
var ED=null, _rng=null;
var FONTS=['맑은 고딕','굴림','돋움','바탕','궁서'], SIZES=[11,12,13,14,16,18,22,28];
var COLORS=['#1f2a37','#c0392b','#b45309','#137a6c','#2f4f9a','#6b4fa0','#8794a1'], HILITE=['#fff3a3','#d9f2c4','#d6ebff','#ffd9e0'];
function gel(id){ return document.getElementById(id); }
function tbBuild(){
  function b(cmd, html, tip){ return '<button type="button" data-c="'+cmd+'" title="'+tip+'">'+html+'</button>'; }
  gel('etb').innerHTML=
     b('bold','<b>B</b>','굵게 (Ctrl+B)')+b('italic','<i>I</i>','기울임 (Ctrl+I)')+b('underline','<u>U</u>','밑줄 (Ctrl+U)')+b('strikeThrough','<s>S</s>','취소선')
    +'<span class="sep"></span>'
    +'<select id="tbFont" title="글꼴" onchange="edFont(this.value); this.value=\'\'"><option value="">글꼴</option>'+FONTS.map(function(f){ return '<option value="'+f+'" style="font-family:\''+f+'\'">'+f+'</option>'; }).join('')+'</select>'
    +'<select id="tbSize" title="글자 크기" onchange="edSize(this.value); this.value=\'\'"><option value="">크기</option>'+SIZES.map(function(s){ return '<option value="'+s+'">'+s+'</option>'; }).join('')+'</select>'
    +'<span class="sep"></span><span class="lb">글자색</span>'
    + COLORS.map(function(c){ return '<button type="button" class="sw" data-c="foreColor" data-v="'+c+'" style="background:'+c+'" title="글자색"></button>'; }).join('')
    +'<span class="sep"></span><span class="lb">형광펜</span>'
    + HILITE.map(function(c){ return '<button type="button" class="sw" data-c="hiliteColor" data-v="'+c+'" style="background:'+c+'" title="형광펜"></button>'; }).join('')
    +'<button type="button" class="sw no" data-c="hiliteColor" data-v="transparent" title="형광펜 지우기">✕</button>'
    +'<span class="sep"></span>'
    + b('renumber','🔢 번호 정리','번호 매긴 줄을 묶음(번호 없는 줄로 나뉜 덩어리)마다 1부터 다시 매깁니다')
    + b('insertUnorderedList','• 목록','글머리 기호')+b('insertOrderedList','1. 목록','번호 매기기')
    + b('justifyLeft','왼쪽','왼쪽 맞춤')+b('justifyCenter','가운데','가운데 맞춤')+b('justifyRight','오른쪽','오른쪽 맞춤')
    +'<span class="sep"></span>'
    + b('removeFormat','🧹 서식 지우기','고른 글의 굵기·색·크기를 지웁니다')+b('undo','↶','되돌리기 (Ctrl+Z)')+b('redo','↷','다시 (Ctrl+Y)');
  gel('etb').addEventListener('mousedown', function(e){ if(e.target.closest('button')) e.preventDefault(); });   /* 단추를 눌러도 글 고른 것이 풀리지 않게 */
  gel('etb').addEventListener('click', function(e){ var x=e.target.closest('button[data-c]'); if(!x) return; edCmd(x.getAttribute('data-c'), x.getAttribute('data-v')); });
}
function edKeep(){ var s=window.getSelection(); if(s && s.rangeCount && ED.contains(s.anchorNode)) _rng=s.getRangeAt(0).cloneRange(); }
function edBack(){ var s=window.getSelection();
  if(document.activeElement===ED && s && s.rangeCount && ED.contains(s.anchorNode)) return;
  ED.focus(); if(_rng){ s=window.getSelection(); s.removeAllRanges(); s.addRange(_rng); } }
/* 빈 줄에는 밑줄·취소선·형광펜을 남기지 않는다(Enter 로 새 줄에 물려온 것) */
function edLineTidy(){
  var s=window.getSelection(); if(!s || !s.rangeCount || !s.isCollapsed) return;
  var n=s.anchorNode; if(!n || !ED.contains(n) || n===ED) return;
  var blk=(n.nodeType===1 ? n : n.parentNode);
  while(blk && blk!==ED && !/^(DIV|P|LI|H1|H2|H3|H4|BLOCKQUOTE|TD|TH|PRE)$/.test(blk.tagName)) blk=blk.parentNode;
  if(!blk || blk===ED) return;
  if((blk.textContent||'').replace(/[\s ​]/g,'')!=='') return;
  [].slice.call(blk.querySelectorAll('span,font,u,s,strike,b,i,em,strong')).forEach(function(e){
    var tag=e.tagName;
    if(tag==='U' || tag==='S' || tag==='STRIKE') e.style.textDecorationLine='none';
    else if(e.style){ e.style.removeProperty('text-decoration'); e.style.removeProperty('text-decoration-line'); e.style.removeProperty('background-color'); }
  });
}
function edState(){ if(!ED) return; var s=window.getSelection(), inEd=!!(s && s.rangeCount && ED.contains(s.anchorNode));
  ['bold','italic','underline','strikeThrough'].forEach(function(c){ var b=gel('etb').querySelector('button[data-c="'+c+'"]'); if(!b) return; var on=false; try{ on=inEd && document.queryCommandState(c); }catch(e){} b.classList.toggle('on', !!on); }); }
function edCmd(cmd, val){
  if(cmd==='renumber'){ edRenumber(); return; }
  edBack();
  try{ document.execCommand('styleWithCSS', false, true); }catch(e){}
  var ok=false; try{ ok=document.execCommand(cmd, false, val==null?null:val); }catch(e){}
  if(!ok && cmd==='hiliteColor'){ try{ document.execCommand('backColor', false, val); }catch(e){} }
  edKeep(); edTouched();
}
function edFont(f){ if(f) edCmd('fontName', f); }
/* 글자 크기 — execCommand 는 1~7 단계만 안다. 7로 찍어 표식을 만든 뒤 그 자리를 px 로 바꾼다 */
function edSize(px){
  if(!px) return; edBack();
  try{ document.execCommand('styleWithCSS', false, false); document.execCommand('fontSize', false, '7'); }catch(e){}
  [].slice.call(ED.querySelectorAll('font[size="7"]')).forEach(function(f){ var s=document.createElement('span'); s.style.fontSize=px+'px'; while(f.firstChild) s.appendChild(f.firstChild); f.parentNode.replaceChild(s, f); });
  try{ document.execCommand('styleWithCSS', false, true); }catch(e){}
  _rng=null; edTouched();
}
function edLen(){ var n=(ED.textContent||'').length; gel('edLen').textContent=n?('내용 '+n.toLocaleString()+'자'):''; }
function edTouched(){ WR.dirty=true; edLen(); wPrev(); }
/* 「1. 무엇」 줄 끝에서 Enter → 다음 줄 「2. 」 · 번호만 있던 줄에서 Enter → 번호를 지우고 끝 */
function edLineBlk(n){ while(n && n.parentNode && n.parentNode!==ED) n=n.parentNode; return (n && n.parentNode===ED) ? n : null; }
function edPrevLine(blk){
  var p=blk.previousSibling;
  if(p && p.nodeType===1 && /^(DIV|P)$/.test(p.tagName)) return { el:p, txt:p.textContent||'' };
  var t='', nodes=[];
  while(p && !(p.nodeType===1 && (p.tagName==='BR' || /^(DIV|P|UL|OL|TABLE|H1|H2|H3|H4|BLOCKQUOTE|PRE|HR)$/.test(p.tagName)))){ t=(p.textContent||'')+t; nodes.unshift(p); p=p.previousSibling; }
  return { el:null, nodes:nodes, txt:t };
}
function edAutoNum(){
  var sel=window.getSelection(); if(!sel || !sel.rangeCount || !sel.isCollapsed) return;
  var blk=edLineBlk(sel.anchorNode); if(!blk || blk.nodeType!==1 || !/^(DIV|P)$/.test(blk.tagName)) return;
  if((blk.textContent||'').replace(/[\s ​]/g,'')!=='') return;
  var pv=edPrevLine(blk), m=/^\s*(\d{1,3})([.)])(?!\d)(.*)$/.exec(String(pv.txt).replace(/ /g,' '));
  if(!m) return;
  if(!m[3].trim()){ if(pv.el){ pv.el.innerHTML='<br>'; } else pv.nodes.forEach(function(x){ if(x.parentNode) x.parentNode.removeChild(x); }); return; }
  try{ document.execCommand('insertText', false, (+m[1]+1)+m[2]+' '); }catch(e){}
}
function edRenumber(){
  var P=schedLines(ED.innerHTML), k=0, ch=0;
  P.lines.forEach(function(l){
    var m=/^\s*(\d{1,3})([.)])(?!\d)/.exec(String(l.txt));
    if(!m){ k=0; return; }
    k++;
    for(var j=0;j<l.nodes.length;j++){ var v=String(l.nodes[j].nodeValue); if(!/\S/.test(v.replace(/ /g,' '))) continue;
      var nv=v.replace(/^([\s ]*)\d{1,3}(?=[.)])/, '$1'+k); if(nv!==v){ l.nodes[j].nodeValue=nv; ch++; } break; }
  });
  if(!ch){ _toast('번호가 이미 차례대로입니다','ok'); return; }
  ED.innerHTML=clean(P.doc.body.innerHTML); _rng=null; edTouched();
}
function edInit(){
  ED=gel('ed'); if(!ED) return; tbBuild();
  ED.addEventListener('input', function(e){ if(e && (e.inputType==='insertParagraph' || e.inputType==='insertLineBreak')) edLineTidy(); if(e && e.inputType==='insertParagraph') edAutoNum(); edTouched(); });
  ED.addEventListener('keyup', function(e){ if(/^(Enter|ArrowUp|ArrowDown|ArrowLeft|ArrowRight|Home|End|PageUp|PageDown)$/.test(e.key)) edLineTidy(); });
  ED.addEventListener('mouseup', function(){ setTimeout(edLineTidy, 0); });
  document.addEventListener('selectionchange', function(){ edKeep(); edState(); });
  ED.addEventListener('paste', function(e){
    var cd=e.clipboardData; if(!cd) return;
    e.preventDefault();
    var html=cd.getData('text/html'), txt=cd.getData('text/plain');
    var had=/<img\b/i.test(html||'') || (cd.files && cd.files.length>0 && !html && !txt);
    if(html) document.execCommand('insertHTML', false, clean(html));
    else if(txt) document.execCommand('insertText', false, txt);
    if(had) _toast('그림은 넣을 수 없어 글만 붙였습니다','warn');
    edTouched();
  });
  ED.addEventListener('drop', function(e){ if(e.dataTransfer && e.dataTransfer.files && e.dataTransfer.files.length){ e.preventDefault(); _toast('그림·파일은 넣을 수 없습니다','warn'); } });
  document.addEventListener('keydown', function(e){
    if(!popOn()) return;
    if(document.querySelector('.cfm-backdrop[style*="flex"]')) return;   /* 확인창이 떠 있으면 그쪽이 먼저 */
    if((e.ctrlKey||e.metaKey) && (e.key==='s'||e.key==='S')){ e.preventDefault(); wSave(); }
    else if(e.key==='Escape' && !e.isComposing) wClose();
  });
}
/* 편집 칸 끝에 줄을 이어 붙인다 — 이미 있는 줄(글자 같음 · 상태 무시)은 뺀다. 번호는 편집 칸의 마지막 번호 다음부터. 붙인 줄 수를 돌려준다 */
function wAppend(items){
  var cur=wlItems(clean(ED.innerHTML)), have={}, k=0;
  cur.forEach(function(x){ have[x.t.replace(/\s+/g,' ').toLowerCase()]=1; var m=x.no ? parseInt(x.no,10) : 0; if(m) k=m; });
  var h='', n=0;
  items.forEach(function(p){ var key=(p.t||'').replace(/\s+/g,' ').toLowerCase(); if(!key || have[key]) return; have[key]=1; k++; n++; h+='<div>'+k+'. '+esc(lnJoin(p.t, p.st||'N'))+'</div>'; });
  if(n){ if(!(ED.textContent||'').trim()) ED.innerHTML=''; ED.insertAdjacentHTML('beforeend', h); _rng=null; edTouched(); }
  return n;
}

/* ══ 쓰기 창 ══ */
function popOn(){ var p=document.getElementById('wPop'); return !!p && p.className.indexOf('on')>=0; }
function wDirty(){ return !!WR.dirty; }
function wClose(force){
  if(!force && wDirty()){ _confirmBox({ msg:esc(md(WR.date))+' 일지에 저장 안 한 고친 내용이 있습니다.<br>저장하지 않고 닫을까요?', icon:'📝', okText:'저장 안 하고 닫기', okColor:'red', onOk:function(){ wClose(true); } }); return; }
  document.getElementById('wPop').className='pop'; WR.date=''; WR.dirty=false;
  if(WR.restoreEmp!=null){ document.getElementById('emp').value=WR.restoreEmp; WR.restoreEmp=null; render(); }
  if(TAB==='write') calRender();
}
function wFetch(date){
  var f=document.getElementById('frDt').value, e=document.getElementById('toDt').value;
  var inCal=CAL.list.filter(function(x){ return x.date===date; })[0];
  if(f && e && date>=f && date<=e && !NO_TABLE) return Promise.resolve(WLS.filter(function(x){ return x.userId===WU() && x.date===date; })[0]||inCal||null);
  return post('/emp/wlList.do',{ frDt:date, toDt:date }).then(function(j){
    if(!j || j.result!=='OK') return null;
    if(j.me) ME=j.me;
    return (j.list||[]).map(function(x){ x.date=x.workDt; return x; }).filter(function(x){ return x.userId===WU() && x.date===date; })[0]||null;
  }).catch(function(){ return null; });
}
/* 그 날짜를 쓰기 창에 연다. force 가 아니고 고친 것이 남아 있으면 먼저 묻는다. then = 열린 뒤 할 일 */
function wGo(date, force, then){
  if(!date || wNeedEmp()) return;
  if(!force && WR.date && date!==WR.date && wDirty()){
    _confirmBox({ msg:esc(md(WR.date))+' 일지에 저장 안 한 고친 내용이 있습니다.<br>버리고 '+esc(md(date))+' 일지를 열까요?', icon:'❓', okText:'버리고 열기', okColor:'red',
      onOk:function(){ wGo(date, true, then); }, onCancel:function(){ document.getElementById('wDate').value=WR.date; } });
    return;
  }
  document.getElementById('wPop').className='pop on';
  var my=++WR.req;
  WR.date=date; document.getElementById('wDate').value=date;
  document.getElementById('wState').textContent='불러오는 중…';
  wFetch(date).then(function(w){
    if(my!==WR.req) return;
    WR.w=w; WR.seq=w ? w.wlSeq : 0;
    ED.innerHTML=w ? clean(wlHtml(w.content)) : ''; _rng=null;
    /* ★작성 일지가 없고 메신저 일지만 있는 날 = 그 줄을 편집 칸에 미리 채운다 (2026-12-07 사용자 「클릭 시 입력 폼에 나오게」) — 저장해야 표에 들어가고 줄마다 체크된다 */
    WR.fromMsg=false;
    if(!w){ var mg=wMsgGroup(date); if(mg && mg.items.length){ ED.innerHTML=mg.items.map(function(p, n){ return '<div>'+(n+1)+'. '+esc(lnJoin(p.b!=null ? p.b : p.t, p.st||'N'))+'</div>'; }).join(''); WR.fromMsg=true; } }
    WR.dirty=false; edLen(); wPrev();
    setTimeout(function(){ try{ ED.focus(); }catch(e){} }, 30);
    if(then) then();
  });
}
function wDateChg(){ var v=document.getElementById('wDate').value; if(v) wGo(v); }
function wDay(n){ wGo(addDays(WR.date||todayIso(), n)); }
/* 창 머리 글 · 단추 — 편집할 때마다 */
function wPrev(){
  if(!popOn()) return;
  var L=wlItems(clean(ED.innerHTML)), c=stCnt(L);
  document.getElementById('wTit').innerHTML = (WR.seq ? '✏ 업무일지 수정' : '✏ 업무일지 작성')+' <span class="wnm">'+esc(WU_NM())+(WU()===ME && !MASTER ? ' (나)' : '')+'</span>';   /* 누구 일지인지 (같은 날 사용자 「작성 화면 직원 이름 뜨게」) */
  document.getElementById('wState').innerHTML = (WR.date ? '<b>'+esc(WR.date)+' ('+wday(WR.date)+')</b> · ' : '')
    + (WR.seq ? '저장된 일지'+(WR.w && (WR.w.updDttm||WR.w.regDttm) ? ' · 마지막 저장 '+esc((WR.w.updDttm||WR.w.regDttm).slice(5,16)) : '') : '새 일지')
    + ((c.N+c.Y+c.C) ? ' · '+(c.N+c.Y+c.C)+'건 · 완료 '+c.Y+' · 취소 '+c.C : '')
    + (WR.fromMsg && !WR.seq ? ' · <span class="dirty">💬 메신저 일지를 불러왔습니다 — [💾 저장]하면 줄마다 체크됩니다</span>' : '')
    + (wDirty() ? ' · <span class="dirty">✎ 저장 안 됨</span>' : '');
  document.getElementById('wDelBtn').style.display = WR.seq ? '' : 'none';
  var mg=wMsgGroup(WR.date), mb=document.getElementById('wMsgBtn');
  mb.style.display = mg ? '' : 'none'; if(mg) mb.textContent='📥 메신저 일지 넣기 ('+mg.items.length+'줄)';
  document.getElementById('wSaveBtn').disabled = NO_TABLE;
}
/* 이 날짜의 내 메신저 일지(격자가 읽어 둔 MSGS 에서) */
function wMsgGroup(date){ return wMsgGroupFor(WU(), date); }
function wMsgGroupFor(u, date){
  if(!date || !u) return null;
  var g=null;
  calMsgs().forEach(function(m){ if(m.userId!==u) return; parseWorkLog(m.msgTxt, m.regDttm).forEach(function(x){ if(x.date!==date || !x.items.length) return;
    if(!g) g={ items:[] }; x.items.forEach(function(t){ var p=msgParse(t); if(p.t) g.items.push(p); }); }); });
  return g;
}
/* 저장한 일지를 화면 자료(WLS · CAL.list)에 바로 넣는다 — 다시 읽기 전에도 달력·격자가 바뀌게. j = wlSave 응답 */
function wlPut(who, whoNm, date, html, j){
  var now=todayIso()+' '+pad2(new Date().getHours())+':'+pad2(new Date().getMinutes());
  [WLS, CAL.list].forEach(function(arr){
    var i=-1; arr.forEach(function(x, k){ if(x.userId===who && x.date===date) i=k; });
    if(j.deleted==='Y'){ if(i>=0) arr.splice(i,1); return; }
    if(i>=0){ arr[i].content=html; if(j.wlSeq) arr[i].wlSeq=j.wlSeq; arr[i].updDttm=now; }
    else if(arr!==CAL.list || who===WU()) arr.push({ wlSeq:j.wlSeq, userId:who, userNm:whoNm, workDt:date, date:date, content:html, regDttm:now, updDttm:'' });
  });
}
/* ★메신저 일지 줄의 네모 (2026-12-07 사용자 「달력에서도 클릭 동작 대표자 클릭처럼」 — 대표자 일정은 모든 줄에 칩이 있다) :
   메신저로 올린 날의 줄 네모를 누르면 그 날 줄 전부를 작성 일지로 저장하면서 그 줄만 다음 상태(완료)로 — 그 뒤로는 보통 작성 일지(네모 = ckTog).
   src = 'cal'(달력 — wMsgGroupFor) | 'grid'(격자 칸 — GROUPS 의 그 칸 줄). 그린 목록과 같은 차례로 고친다 */
var _msgBusy={};
function msgTog(uid, date, idx, src){
  if(!canEdit(uid)) return;
  var key=uid+'|'+date; if(_msgBusy[key]) return;
  var items;
  if(src==='grid'){ var g=GROUPS.filter(function(x){ return x.userId===uid && x.date===date && x.src!=='wl'; })[0]; items=g ? g.items : null; }
  else { var mg=wMsgGroupFor(uid, date); items=mg ? mg.items : null; }
  if(!items || !items[idx]) return;
  var html=items.map(function(p, n){ var st=p.st||'N'; return '<div>'+(n+1)+'. '+esc(lnJoin(p.b!=null ? p.b : p.t, n===idx ? ST_NEXT[st] : st))+'</div>'; }).join('');
  var nm=(EMPS.filter(function(x){ return x.userId===uid; })[0]||{}).userNm || (uid===ME ? ME_NM : uid);
  _msgBusy[key]=1;
  wlPut(uid, nm, date, html, { wlSeq:0 }); wlRedraw();   /* 화면은 먼저 */
  post('/emp/wlSave.do',{ workDt:date, content:html, userId:uid }).then(function(j){
    delete _msgBusy[key];
    if(fail(j)){ wlPut(uid, nm, date, '', { deleted:'Y' }); wlRedraw(); return; }
    wlPut(uid, nm, date, html, j); wlRedraw();
    _toast(md(date)+' 메신저 일지를 업무일지로 옮겨 체크했습니다','ok');
  }).catch(function(){ delete _msgBusy[key]; wlPut(uid, nm, date, '', { deleted:'Y' }); wlRedraw(); err('저장하지 못했습니다 — 서버에서 답이 오지 않았습니다.'); });
}
function wImportMsg(){
  var g=wMsgGroup(WR.date); if(!g){ _alertBox('이 날짜에 내가 메신저로 올린 일지가 없습니다.',{icon:'⚠️'}); return; }
  var n=wAppend(g.items.map(function(p){ return { t:(p.b!=null ? p.b : p.t), st:'N' }; }));
  _toast(n ? ('메신저 일지 '+n+'줄을 넣었습니다 — [💾 저장]하면 체크할 수 있습니다') : '메신저 일지 줄이 이미 다 들어 있습니다', n?'ok':'info');
}
/* 상세의 [📥 옮겨서 체크하기] — 그 날짜 쓰기 창을 열고 메신저 줄을 넣는다 */
function wImportOpen(date){ wGo(date); }   /* 작성 일지가 없는 날은 wGo 가 메신저 줄을 미리 채운다 */
/* [📥 미완료 가져오기] — 이 날짜 앞 31일 안에서 가장 최근 내 일지(작성 일지 우선, 없으면 격자에 읽어 둔 메신저 일지)의 미완료 줄 */
function wCarry(){
  if(!WR.date) return;
  var d=WR.date, u=WU();
  post('/emp/wlList.do',{ frDt:addDays(d,-31), toDt:addDays(d,-1) }).then(function(j){
    var mine=(j && j.result==='OK') ? (j.list||[]).map(function(x){ x.date=x.workDt; return x; }).filter(function(x){ return x.userId===u && x.date<d; }) : [];
    mine.sort(function(a,b){ return a.date<b.date?1:a.date>b.date?-1:0; });
    var src=null;
    for(var i=0;i<mine.length;i++){ var L=wlItems(mine[i].content).filter(function(x){ return !x.hd && x.st==='N'; }); if(L.length){ src={ date:mine[i].date, items:L }; break; } }
    if(!src){
      var best=null, hasWl={}; mine.forEach(function(x){ hasWl[x.date]=1; });   /* 작성 일지가 있는 날의 메신저 글은 보지 않는다(작성 일지가 앞선다) */
      calMsgs().forEach(function(m){ if(m.userId!==u) return; parseWorkLog(m.msgTxt, m.regDttm).forEach(function(x){ if(x.date>=d || x.date<addDays(d,-31) || hasWl[x.date] || !x.items.length) return;
        if(!best || x.date>best.date) best={ date:x.date, items:[] }; if(best.date===x.date) x.items.forEach(function(t){ var p=lnParse(t); if(p.t && p.st==='N') best.items.push(p); }); }); });
      if(best && best.items.length) src=best;
    }
    if(!src){ _alertBox('지난 31일 안에 가져올 미완료 줄이 없습니다.',{icon:'ℹ️'}); return; }
    var n=wAppend(src.items.map(function(x){ return { t:x.t, st:'N' }; }));
    _toast(n ? (md(src.date)+' 일지에서 미완료 '+n+'줄을 가져왔습니다') : (md(src.date)+' 일지의 미완료 줄이 이미 다 들어 있습니다'), n?'ok':'info');
  }).catch(function(){ err('서버에서 답이 오지 않았습니다.'); });
}
function wSave(del){
  if(NO_TABLE){ err('업무일지 표가 없어 저장할 수 없습니다.'); return; }
  var date=WR.date; if(!date){ _alertBox('날짜를 고르세요.',{icon:'⚠️'}); return; }
  var html = del ? '' : (((ED.textContent||'').trim()==='' && !ED.querySelector('hr,table')) ? '' : clean(ED.innerHTML));
  var L=wlItems(html);
  if(!del && !L.length){ if(!WR.seq){ _alertBox('일지 내용을 적으세요.',{icon:'⚠️'}); try{ ED.focus(); }catch(e){} return; } html=''; }
  if(html.length>200000){ _alertBox('내용이 너무 깁니다(20만 자까지) — 줄여서 저장해 주세요.',{icon:'⚠️'}); return; }
  function go(){
    var btn=document.getElementById('wSaveBtn'); btn.disabled=true; var who=WU(), whoNm=WU_NM();
    post('/emp/wlSave.do',{ workDt:date, content:html, userId:who }).then(function(j){
      btn.disabled=false; if(fail(j)) return;
      _toast(j.deleted==='Y' ? (md(date)+' 일지를 지웠습니다') : (md(date)+' 일지를 저장했습니다'), 'ok');
      var fr=document.getElementById('frDt'), to=document.getElementById('toDt');   /* 기간 밖 날짜면 기간을 그 날짜까지 넓힌다 */
      if(date<fr.value) fr.value=date; if(date>to.value) to.value=date; rgSync();
      /* ★저장하면 달력·격자에 바로 (2026-12-07 사용자 「저장하면 달력에 바로 체크 보이게」) — 서버를 다시 읽기 전에 저장한 내용으로 화면 자료를 먼저 고친다. 다시 읽기는 뒤에서 */
      wlPut(who, whoNm, date, html, j);
      WR.dirty=false; wClose(true);
      wlRedraw();
      load(); if(TAB!=='write') calLoad();
    }).catch(function(){ btn.disabled=false; err('서버에서 답이 오지 않았습니다 — 다시 저장해 주세요.'); });
  }
  if(!html){ _confirmBox({ msg:esc(md(date))+' 일지를 지웁니다.<br><small>적은 줄과 체크가 함께 사라집니다.</small>', icon:'🗑', okText:'지우기', okColor:'red', onOk:go }); return; }
  go();
}
function wDel(){ wSave(true); }

/* 셸이 이 화면을 다시 보일 때(logiFrame) — 날이 바뀌어 끝날짜가 어제 「오늘」에 머물러 있으면 오늘로 옮기고 다시 읽는다. 3초 안 재호출은 한 번만 */
window.konetShown=function(){
  if(Date.now()-_loadedAt<3000) return;
  var t=todayIso(), e=document.getElementById('toDt');
  if(_todayAt && t!==_todayAt && e.value===_todayAt){ e.value=t; if(_rg==='d') document.getElementById('frDt').value=t; else if(_rg==='w') document.getElementById('frDt').value=addDays(t,-6); else if(_rg==='m') document.getElementById('frDt').value=t.slice(0,8)+'01'; }
  load();
};
if(!WRITE_ON) document.getElementById('tbWrite').style.display='none';   /* 작성 탭 단추 숨김 — 위 WRITE_ON */
rg('m');
if(window.konetPopDrag) konetPopDrag('.pop', '.ph');   /* 쓰기 창 — 제목줄을 잡고 끈다 · 두 번 누르면 처음 자리 · 자리 기억 localStorage konetPopPos.wPop */
edInit();   /* 쓰기 창 편집기 — 도구 줄 · Enter 번호 · 붙여넣기 거르기 · Ctrl+S 저장 · Esc 닫기 */
</script>
</body>
</html>
