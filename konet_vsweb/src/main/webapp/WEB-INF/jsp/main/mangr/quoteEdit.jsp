<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>견적서 작성</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창(_alertBox·_confirmBox·_toast) — 브라우저 alert 금지 --%>
<script src="${pageContext.request.contextPath}/asset/js/comp-set.js?v=20260917c"></script>   <%-- 회사 설정 — 센터별 물류비율·보관 기본값(konetSet.cost) --%>
<script src="${pageContext.request.contextPath}/asset/js/ui-popdrag.js?v=20260910b"></script>
<script src="${pageContext.request.contextPath}/asset/js/ui-gridgrip.js?v=20261109"></script>   <%-- 머리 높이 막대 — 판매·매입·수금과 같은 공용 막대 (2026-11-09) --%>   <%-- 팝업 끌어 옮기기 (2026-09-18 「상품검색 마우스 클릭으로 이동」) — 발주서와 같은 .pop+.ph 뼈대 --%>
<script src="${pageContext.request.contextPath}/asset/js/quote-autolink.js?v=20261119a"></script>   <%-- ⚡ 자동연계 작성 (2026-11-18) — 품목·배송 MOQ·배송 단가·동판·목형만 정하면 지난 견적·상품에서 끌어와 계산해 <지금 줄 밑에> 붙인다. 이 화면의 전역(_lines·calcOf·normCalc…)을 쓴다 · 고치면 ?v= 를 올릴 것 --%>
<script src="${pageContext.request.contextPath}/assets/vendor/xlsx-js-style/xlsx.bundle.js"></script>   <%-- 📥 엑셀 (전역 XLSX) --%>
<!--
  견적서 작성 (2026-09-17 신설 — 「여기에서 견적서 작성 및 출력 가능하게」) — 견적서관리 ▸ 견적서 작성. 셸 iframe(logiFrame) 화면.
  · 새 견적서 : 문서번호는 'Konet' + 견적일 yyMMdd + '-' + 두 자리 차례로 자동(고칠 수 있음). 수신·담당자·유효기간·제목은 표본 값이 기본.
  · 머리 칸은 한 줄에 세 칸(라벨+값 세 짝)씩 (2026-09-17 「표시줄을 한 줄에 세 줄로」 — 오른쪽 빈자리 지적).
  · 품목 줄 : 품명·규격·Box·수량·단위·단가·금액(수량×단가 자동)·비고. [🔍 상품] 로 우리 상품 마스터에서 골라 품명·규격·판매가를 채운다.
    「택배출고 단가도」를 켜면 단가 묶음이 둘(센터배송 / 택배출고(D2~3))이 된다 — 표본 260730-1 꼴.
  ★원가·마진 계산 통합 (2026-09-17 「원가마진계산을 견적서 작성에서 품명 연관으로 · 메뉴에서는 없애고」) — 품목 줄의 [🧮] 를 누르면
    그 줄 밑에 계산 칸이 펼쳐진다(표본 오택현.xls 식 그대로 : 구매 = 단가+운송+보관+소분+박스+부대비/개 · 실 마진율 = 실판매÷구매계−1).
    · 판매 단가 이름 = ★「판매적용단가」(종전 원가마진계산 화면의 「평/용센터」 칸 — 2026-09-17 「평/용센터를 판매적용단가로 변경」).
      계산 칸의 판매적용단가 = 품목 줄의 단가(같은 값, 어느 쪽을 고쳐도 같이 움직인다).
    · 목표 마진율을 넣으면 「필요 판매단가」가 나오고 [→ 적용] 으로 판매적용단가(=줄 단가)에 넣는다.
    · ★마진계산이 붙은 줄은 Box = 1 · 수량 = 박스 입수량 으로 자동(2026-09-17 「box 는 1, 수량은 박스입수량」 — 칸이 잠긴다).
    · ★부대비(동판비·목형비 …)는 품명의 <서브 줄>로 : 줄마다 [서브 줄로(별도 청구)/원가 포함/적용 안 함] 을 고른다
      (2026-09-17 「품명에 서브로 동판비·목형비가 적용될지 말지」). 서브 줄은 저장 때 진짜 품목 줄(비고 '별도 청구')로 들어간다.
    · ★계산 내용은 견적서 한 건마다 근거자료로 저장(TBL_QUOTE_MST.CALC_JSON — DDL docs/sql/20260917_quote_calc.sql).
      calcJson = { v, use2(양식2 여부), set(배송·센터·직송비 — mode 값 direct=DC·parcel=직송, 2026-09-18 이름만 변경), calcs(품목 줄 차례대로), genRows(서브 줄의 rowNo — 불러올 때 걷어내고 다시 만든다) }.
    · 센터별 물류비율·보관 기본값은 회사 설정(konetSet.cost, compSetPatch key=cost) — 종전 원가마진계산 화면과 같은 자리.
  ★저장 정리 : 양식2 인데 둘째 단가를 한 줄도 안 넣었으면 <단가 묶음 하나>로 저장한다(price2Nm 비움) —
    인쇄·엑셀(양식 1/2 선택)·목록이 전부 「선택한 내용만」이 된다(2026-09-17 「없으면 출력하지 말고 선택한 내용만」). 양식 라디오는 calcJson.use2 로 되살린다.
  · 저장 = quoteSave.do (파일 없이). 같은 문서번호는 대체되므로 「수정」(?quoteSeq=)도 같은 길 — 그때는 확인 없이 덮는다(confirm=Y).
  · [🖨 출력] = quotePrint.do (A4 양식 — 합계 줄 없음). [📥 엑셀] = quoteExcel.do (양식 파일 그대로 — 합계 줄이 원래 없다).
-->
<!--
  ★문서번호 = 담당자별 · 그 날짜 -NN + 판(개정) 이력 (2026-10-01 「문서번호는 담당자가 동일하면 Konet261001-01 · 작성 중엔 번호 하나 ·
    제출완료 뒤 변경은 -02, 또 변경되면 -03 · 채택 뒤 변경도 사유 넣고 · 담당자가 다르면 -01 부터 · 변경이력 조회」 · 「담당자에 문서번호 증가 · 해당년월일에」)
    · 새 견적서 번호 = 'Konet' + 견적일 yyMMdd + '-' + <그 담당자의 그 날짜 다음 번호>(quoteNextNo.do 에 mgrNm) — 담당자를 바꾸면 번호를 다시 받는다(_docAuto · 손으로 고친 번호는 안 건드린다).
    · 작성 중(W)은 같은 번호에 덮어쓰기(종전) · 제출완료·거절·보류·채택 뒤에 고쳐 저장하면 서버가 <새 판>(-02 …)을 만든다 — 위 띠(.lockbar.rev)가 다음 번호를 미리 보여 주고,
      저장 때 변경 사유를 묻는다(채택은 필수 · 그 밖은 비워도 됨). 응답의 docNo 로 화면이 새 번호로 갈아탄다(loadDoc 다시).
    · 이전 판(latestYn='N')을 열면 보기·인쇄만(.lockbar.oldrev + body.qlock · [저장] 잠금) — [최신 판 열기 →]. 서버도 QUOTE_OLDREV 로 막는다.
  채택된 견적서 잠금 (2026-09-29 「채택이 된 견적서는 수정을 못하게, 꼭 수정을 하여야 한다면 수정 사유를 넣어야 되게끔」)
    · 불러온 견적서의 진행 상태가 「채택(A)」이면 화면을 읽기 전용으로 잠그고 위에 빨간 띠를 띄운다.
    · [🔓 수정 사유 넣고 고치기] 로 사유를 적어야 잠금이 풀리고, 그 사유가 저장에 함께 간다(editMemo → TBL_QUOTE_MST.EDIT_MEMO·EDIT_CNT).
    · 서버도 같은 관문을 둔다(saveQuote) — 사유 없이 채택 견적서를 고치면 400 QUOTE_ADOPTED 로 막는다.
-->
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; --amber:#b45309; --blue:#2f4f9a; }
  /* MOQ 변형 줄 (2026-11-11) — 품명 줄 사이 굵은 선 대신 가는 점선, 잠긴 품명은 회색 */
  table.g tr.mainln.varln > td{ border-top:1px dashed #7fa89d !important; }
  table.g tr.mainln.varln input.nm.lock{ background:#f1f4f6; color:#5a6b7a; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 16px; }
  h2{ margin:0 0 10px; font-size:20px; display:flex; align-items:center; gap:10px; }
  h2 small{ font-size:12.5px; color:#6b7a89; font-weight:600; }
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 14px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; white-space:nowrap; }
  .btn:hover{ border-color:var(--teal); }
  .btn:disabled{ opacity:.5; cursor:default; }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .btn-red{ color:var(--red); }
  .lnk{ height:26px; padding:0 8px; font-size:12px; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; margin-bottom:14px; }
  .card .hd{ display:flex; align-items:center; gap:10px; flex-wrap:wrap; padding:9px 12px; border-bottom:1px solid #eef1f5; font-weight:800; color:#125a4e; font-size:14px; }
  .card .hd small{ font-weight:600; color:#6b7a89; font-size:12px; }
  /* 머리 칸 — 한 줄에 세 짝 (2026-09-17 「표시줄을 한 줄에 세 줄로」) */
  .fm{ display:grid; grid-template-columns:96px 1fr 96px 1fr 96px 1fr; gap:8px 10px; padding:12px; align-items:center; max-width:1560px; }
  .fm label{ font-weight:700; color:#37475a; font-size:13px; text-align:right; }
  .fm input[type=text], .fm input[type=date], .fm textarea{ width:100%; height:32px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; background:#fff; }
  .fm textarea{ height:58px; padding:6px 8px; resize:vertical; }
  .fm .frmOpt{ display:flex; align-items:center; gap:6px; font-weight:400; text-align:left; font-size:13px; border:1px solid var(--bd); border-radius:8px; padding:6px 12px; cursor:pointer; background:#fff; }
  .fm .frmOpt:has(input:checked){ border-color:#0f6b5e; background:#e3f2ee; }
  .fm .frmOpt input{ margin:0; }
  .fm select#delivSel{ height:32px; border:1px solid var(--bd); border-radius:7px; padding:0 6px; font-size:13.5px; background:#fff; }
  .fm .full{ grid-column:2 / span 5; }
  /* 채택 잠금 띠 (2026-09-29) */
  .lockbar{ display:none; align-items:center; gap:10px; flex-wrap:wrap; background:#fdecec; border:1px solid #f3c9c9; color:#8a2b2b; border-radius:9px; padding:9px 12px; margin-bottom:12px; font-size:13.5px; font-weight:700; }
  .lockbar.on{ display:flex; }
  .lockbar.unlocked{ background:#fff3c4; border-color:#e2b93b; color:#8a5a00; }
  .lockbar .why{ font-weight:600; color:#6b4a2a; }
  .lockbar.rev{ background:#e8eefb; border-color:#b8c7ea; color:#2f4f9a; }        /* 제출완료·거절·보류 뒤 — 고치면 새 판 (2026-10-01) */
  .lockbar.oldrev{ background:#eef2f5; border-color:#cfd8e3; color:#37475a; }     /* 이전 판 — 보기만 */
  .lockbar.oldrev a{ color:#137a6c; }
  body.qlock .card .fm input, body.qlock .card .fm textarea, body.qlock .card .fm select,
  body.qlock table.g input, body.qlock table.g select{ background:#f5f7f9 !important; color:#7b8794 !important; pointer-events:none; }
  body.qlock .btn.lockable{ opacity:.45; pointer-events:none; }
  .tw{ overflow:auto; }
  /* 크게 보기 — 머리 카드를 접고 품목 표를 화면 높이까지 (2026-09-20) */
  body.big #headCard{ display:none; }
  body.big #itemWrap{ max-height:calc(100vh - 210px); }
  /* 머리 접기 (2026-11-09 사용자 「상단 줄이기 기능」) — 머리 카드는 남기고 입력칸만 접는다. 접으면 머리줄에 문서번호·수신·견적일 요약 */
  #headCard.fold .fm{ display:none; }
  #headCard.fold .hd{ border-bottom:0; }
  #hdSum{ font-weight:600; color:#3d4d5c; font-size:12.5px; }
  #hdFm{ overflow:auto; }
  #headCard .kgg{ margin:0 8px 6px; }
  #headCard.fold .kgg{ display:none; }
  body.big #bigBtn{ border-color:#0f6b5e; background:#e3f2ee; color:#0f6b5e; font-weight:800; }
  table.g{ border-collapse:collapse; width:100%; font-size:13px; }
  table.g th{ position:sticky; top:0; z-index:1; background:#eaf2f0; color:#125a4e; font-weight:600; font-size:12.5px; border-bottom:1px solid #cfe0da; border-right:1px solid #d8e6e1; padding:7px 6px; text-align:center; white-space:nowrap; }
  table.g td{ border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5; padding:3px 4px; vertical-align:middle; text-align:center; }
  table.g input[type=text]{ width:100%; height:30px; border:1px solid var(--bd); border-radius:6px; padding:0 6px; font-size:13px; }
  table.g input.num{ text-align:right; font-variant-numeric:tabular-nums; }
  table.g input.lock{ background:#eef1f5; color:#4a5a6a; border:1px dashed #b9c4d0; }
  table.g td.amt{ text-align:right; font-weight:800; color:#137a6c; font-variant-numeric:tabular-nums; padding-right:8px; }
  table.g tr.sum td{ background:#eef4f2; font-weight:800; }
  /* 부대비 서브 줄 (2026-09-17) — 품명 밑에 들여쓴 표시 전용 줄. 값은 위 계산 칸에서 고친다 */
  table.g tr.subln td{ background:#fbfcfd; color:#37475a; font-size:12.5px; }
  table.g tr.subln td.snm{ text-align:left; padding-left:22px; }
  table.g tr.subln td.samt{ text-align:right; font-weight:700; font-variant-numeric:tabular-nums; padding-right:8px; }
  /* 줄별 원가·마진 계산 칸 */
  table.g tr.crow > td{ background:#f4faf8; border-bottom:1px solid #cfe0da; text-align:left; padding:8px 10px; }
  .cwrap{ display:flex; flex-wrap:wrap; gap:6px 12px; align-items:flex-end; }
  .cf{ display:flex; flex-direction:column; gap:2px; font-size:11.5px; color:#5b6b7b; font-weight:700; white-space:nowrap; }
  .cf input{ height:28px !important; font-size:13px !important; }
  .cf input.ci{ border:1.5px solid #e9b98a; background:#fdebd9; width:76px; text-align:right; border-radius:6px; padding:0 6px; }
  .cf input.cm{ background:#fff3c4; border:1.5px solid #e2b93b; width:76px; text-align:right; border-radius:6px; padding:0 6px; }
  .cf input.ca{ background:#eef1f5; border:1px dashed #b9c4d0; width:76px; text-align:right; border-radius:6px; padding:0 6px; color:#4a5a6a; }
  .cv{ display:inline-block; min-width:76px; text-align:right; background:#eef1f5; border:1px dashed #b9c4d0; border-radius:6px; padding:5px 6px; font-weight:700; font-variant-numeric:tabular-nums; font-size:13px; height:28px; }
  .cv.s{ background:#e3f7df; font-weight:800; }
  .cv.p{ background:#d9ecf7; } .cv.q{ background:#fff9d6; }
  .cv.b{ color:var(--blue); font-weight:800; }
  .cv.neg{ color:var(--red); }
  table.g tr.crow.fee > td{ padding-left:2px; padding-right:2px; }
  table.g tr.crow.fee > td:last-child{ padding-left:10px; }
  /* 접힌 동판·목형 줄은 얇게 (2026-11-05 「동판 접기 하고 위아래 좀 더 작게」) — 여백 0·단추 20px·글자 11px */
  table.g tr.crow.feeoff > td{ padding-top:0; padding-bottom:0; background:#f8fbfa; line-height:1.1; }
  table.g tr.crow.feeoff .fee-tg{ height:20px; line-height:18px; font-size:11px; padding:0 5px; margin:1px 0; }
  table.g tr.crow.feeoff .fee-sum{ font-size:11px; }
  .fee-tg{ height:26px; padding:0 6px; font-size:12px; font-weight:700; white-space:nowrap; }
  .fee-sum{ font-size:12px; color:#6b7a89; cursor:pointer; }
  .fee-sum:hover{ color:#0f6b5e; text-decoration:underline; }
  /* 펼친 동판·목형 줄도 위아래를 조금 줄임 (2026-11-05 「펼쳤을 때 위아래 폭 조금만 축소」) — 줄 여백 8→3px · 칸 28→24px · 위 여백 7→0 */
  table.g tr.crow.fee:not(.feeoff) > td{ padding-top:3px; padding-bottom:3px; }
  .cex{ display:flex; flex-wrap:wrap; gap:4px 10px; align-items:center; margin-top:0; font-size:12.5px; }
  .cex select{ height:24px; border:1px solid var(--bd); border-radius:6px; font-size:12px; background:#fff; }
  .cex input{ height:24px; border:1.5px solid #e9b98a; background:#fdebd9; border-radius:6px; padding:0 6px; font-size:13px; }
  /* 계산 칸 = 그룹 머리글 있는 표 — 표본 엑셀과 같은 색 구분 (2026-09-18 「엑셀처럼 헤더 컬럼 구분 명확하게」 : 배송 노랑 · 박스입수량 주황 · 구매/판매 노랑 · 물류비 파랑 · 실 마진율 초록) */
  /* ══ 엑셀형 한 표 (2026-11-13 「엑셀시트 251216(아임도넛 9종)처럼」) — table.g.x : 머리글 한 벌 + 품목 한 줄씩. 칸은 종전과 같은 id·클래스(ci/cm/ca/au) ══ */
  table.g.x{ width:max-content; min-width:100%; font-size:12.5px; }
  table.g.x th{ padding:4px 5px; font-size:12px; white-space:nowrap; line-height:1.25; }
  table.g.x thead tr:nth-child(2) th{ top:var(--xh1, 34px); }   /* 둘째 머리줄은 첫 줄 높이만큼 아래에 붙는다 — xFit 가 잰다 */
  table.g.x th.gq{ background:#eef3f8 !important; }
  table.g.x th.g1{ background:#fff3a3 !important; } table.g.x th.g2{ background:#f7c99a !important; }
  table.g.x th.g4{ background:#a9d0e6 !important; } table.g.x th.g6{ background:#a8e6a0 !important; } table.g.x th.g7{ background:#e6ebf1 !important; }
  table.g.x th .dim2{ font-weight:400; color:#8a98a8; font-size:11px; }
  table.g.x th.cn{ font-size:11px; padding:3px 4px; } table.g.x th.cn.sel{ color:#0f6b5e; text-decoration:underline; text-underline-offset:2px; }
  table.g.x td{ padding:2px 3px; white-space:nowrap; }
  table.g.x input[type=text]{ height:27px; font-size:12.5px; padding:0 4px; }
  table.g.x input.ci{ border:1.5px solid #e9b98a; background:#fdebd9; text-align:right; border-radius:6px; padding:0 5px; width:64px; }
  table.g.x input.cm{ background:#fff3c4; border:1.5px solid #e2b93b; text-align:right; border-radius:6px; padding:0 5px; width:64px; }
  table.g.x input.ca{ background:#eef1f5; border:1px dashed #b9c4d0; text-align:right; border-radius:6px; padding:0 5px; color:#4a5a6a; width:64px; }
  table.g.x td.au{ background:#f3f5f8; color:#2b3a49; font-weight:700; min-width:64px; text-align:right; padding-right:6px; font-variant-numeric:tabular-nums; }
  table.g.x td.au.p{ background:#d9ecf7; } table.g.x td.au.q{ background:#fff9d6; } table.g.x td.au.s{ background:#e3f7df; font-weight:800; }
  table.g.x td.au.b{ color:var(--blue); font-weight:800; background:#eef2f8; } table.g.x .neg{ color:var(--red); }
  table.g.x td.au.cc{ min-width:60px; font-size:11.5px; }
  table.g.x .btn.lnk.xs{ height:24px; padding:0 4px; font-size:11.5px; vertical-align:middle; } table.g.x .btn.lnk.xs.memo{ background:#fff3c4; border-color:#e0b000; }
  table.g.x td.hint{ text-align:left; color:#8a98a8; font-size:12px; padding-left:4px; cursor:pointer; background:#fbfcfd; }
  table.g.x td.hint:hover{ color:#0f6b5e; }
  table.g.x tr.crow > td.hint{ text-align:left; }   /* 요약 줄은 규격 칸 자리부터 (2026-11-13 — tr.crow > td 의 가운데 맞춤에 밀려 화면 가운데로 갔었다) */
  /* 엑셀 틀 고정처럼 — 왼쪽 4칸(No·단추·제조사·품명)은 가로 스크롤에도 남는다. left 는 xFit 가 잰다 */
  table.g.x td.fz, table.g.x th.fz{ position:sticky; z-index:2; background:#fff; }
  table.g.x th.fz{ z-index:4; }
  /* 품명·규격 칸 폭 조절 손잡이 (2026-11-17 「헤더 확대 기능 · 조정할 수 있게」) — 머리글 오른쪽 가장자리. th 는 이미 sticky(=positioned)라 absolute 가 붙는다 */
  table.g.x th.rsz .colgrip{ position:absolute; top:0; right:-4px; width:9px; height:100%; cursor:col-resize; z-index:6; }
  table.g.x th.rsz .colgrip::after{ content:''; position:absolute; top:22%; bottom:22%; left:3px; width:3px; border-radius:2px; background:#8fb3c7; }
  table.g.x th.rsz .colgrip:hover::after, body.colrsz table.g.x th.rsz .colgrip::after{ background:#0f6b5e; top:8%; bottom:8%; }
  body.colrsz, body.colrsz *{ cursor:col-resize !important; user-select:none !important; }
  table.g.x tr.crow > td{ padding:2px 3px; text-align:center; background:#f4faf8; }
  table.g.x tr.crow > td.fz{ background:#f4faf8; }
  table.g.x tr.crow.feex td.fnm{ text-align:left; font-weight:800; color:#125a4e; padding-left:8px; }
  /* 동판비·목형비 한 줄 (2026-11-13 「한줄로」) — 규격 칸부터 나란히 */
  table.g.x tr.crow.feex td.fone{ text-align:left; padding:3px 3px; }
  table.g.x .xmemo{ display:inline-block; max-width:760px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; vertical-align:middle; background:#fff8dc; border:1px solid #e9cf7a; border-radius:5px; padding:0 8px; font-size:12px; line-height:16px; color:#6b4a00; cursor:pointer; }   /* 배송 단가 메모 표시 (2026-11-13) */
  table.g.x .xmemo:hover{ background:#fff0b8; border-color:#d9b23a; }
  table.g.x tr.crow.feex .xmemo{ margin-left:6px; line-height:18px; }
  table.g.x td.hint.memo{ cursor:default; }
  table.g.x tr.crow.feex td.flab{ text-align:right; padding-right:8px; font-weight:800; color:#125a4e; }   /* 첫 품명비 이름 = 규격 칸 오른쪽 끝 (2026-11-13) */   /* MOQ수량 입력칸과 왼쪽 끝이 맞게 */
  table.g.x .fchip{ display:inline-flex; align-items:center; gap:5px; margin-right:18px; vertical-align:middle; }
  table.g.x .fchip b{ color:#125a4e; font-weight:800; margin-right:2px; }
  table.g.x .fchip .fop{ color:#8a98a8; }
  table.g.x .fchip .famt{ display:inline-block; min-width:70px; text-align:right; background:#f3f5f8; border:1px dashed #b9c4d0; border-radius:6px; padding:4px 6px; font-weight:700; font-variant-numeric:tabular-nums; }
  /* 동판·목형 줄 위아래 축소 (2026-11-13 사용자 「동판·목형 줄도 위아래 폭 조금만 축소」) — 입력칸·선택칸·단추 27/26 → 22px, 닫힌 줄 단추 20 → 18px */
  table.g.x tr.crow.feex > td{ padding-top:1px; padding-bottom:1px; }
  table.g.x tr.crow.feex input[type=text]{ height:22px; font-size:12px; }
  table.g.x tr.crow.feex td.fone select{ height:22px; font-size:12px; padding:0 2px; }   /* td.fone 까지 적어 뒤쪽의 26px 규칙을 이긴다 */
  table.g.x tr.crow.feex .fee-tg{ height:22px; line-height:20px; font-size:11.5px; }
  table.g.x tr.crow.feex .fchip .famt{ padding:1px 6px; line-height:18px; }
  table.g.x tr.crow.feeoff .fee-tg{ height:18px; line-height:16px; margin:0; }
  table.g.x tr.crow.feex td.fuse{ text-align:left; }
  table.g.x tr.crow.feex select{ height:26px; font-size:12px; }
  table.g.x tr.crow.feeoff > td{ padding-top:0; padding-bottom:0; line-height:1.1; background:#f8fbfa; }
  table.g.x tr.crow.feeoff > td.fz{ background:#f8fbfa; }
  table.g.x tr.crow.feeoff td.hint{ background:#f8fbfa; }
  table.g.x tr.mainln.varln > td.fz{ background:#fff; }
  body.qlock table.g.x select{ pointer-events:none; }
  /* 품목 구분 띠 — No 칸을 품목마다 두 색으로 번갈아 (2026-11-13). .fz 바탕(흰색·연초록)보다 뒤에 와야 이긴다 */
  table.g.x tr.gA > td.fz:first-child{ background:#eaf6f2 !important; color:#0b5246; font-weight:700; }   /* 연하게 (2026-11-13 「연하게」) */
  table.g.x tr.gB > td.fz:first-child{ background:#fff5e0 !important; color:#8a5200; font-weight:700; }
  /* ★No 칸 표시 두 가지 (2026-12-10 사용자 「어느것을 복사할지 · 신규인지 복사인지 추가인지 구분 맨앞에 표시」)
       ① 복사 대상 = [⧉ 품목 복사]를 누르면 복사될 품목 — 그 품목 줄들(↳·동판·목형 줄 포함)의 No 칸 왼쪽에 파란 띠 + 품명 줄 번호 앞에 ⧉ (curPaint 가 td.cpT / td.cpM 을 붙인다)
       ② 꼬리표 = 이번에 만든 줄이 어떻게 생겼나 : 신규(주황) · 추가(초록 = [＋ 품목 추가]) · 복사(파랑 = [⧉ 품목 복사]). 글자는 data-t 를 ::after 로 — 칸 글자(엑셀식 복사)에 섞이지 않게 */
  table.g.x td.fz.cpT{ box-shadow:inset 4px 0 0 #2f4f9a; }
  table.g.x td.fz.cpM::before{ content:'⧉'; color:#2f4f9a; font-weight:800; margin-right:2px; }
  body.qlock table.g.x td.fz.cpT{ box-shadow:none; }
  body.qlock table.g.x td.fz.cpM::before{ content:none; }
  table.g.x td.fz .org{ display:block; width:max-content; margin:0 auto; padding:0 3px; border-radius:3px; font-size:10px; line-height:13px; font-weight:800; color:#fff; }
  table.g.x td.fz .org::after{ content:attr(data-t); }
  table.g.x td.fz:has(> .org){ line-height:14px; padding-top:1px; padding-bottom:1px; }   /* 꼬리표가 붙어도 줄 높이가 늘지 않게 */
  table.g.x td.fz .org.orgN{ background:#b06a00; }
  table.g.x td.fz .org.orgA{ background:#0f6b5e; }
  table.g.x td.fz .org.orgC{ background:#2f4f9a; }
  #xBtn{ border-color:#0f6b5e; color:#0f6b5e; }
  table.csh{ border-collapse:collapse; font-size:12.5px; background:#fff; }
  table.csh th{ border:1px solid #c9d3dd; padding:4px 6px; text-align:center; font-weight:700; font-size:12px; white-space:nowrap; color:#2b3a49; background:#f3f5f8; }
  table.csh th.g1{ background:#fff3a3; } table.csh th.g2{ background:#f7c99a; }
  table.csh th.g4{ background:#a9d0e6; } table.csh th.g6{ background:#a8e6a0; } table.csh th.g7{ background:#e6ebf1; }
  table.csh td{ border:1px solid #d8e0e8; padding:3px 4px; text-align:right; vertical-align:middle; white-space:nowrap; font-variant-numeric:tabular-nums; }
  table.csh td.au{ background:#f3f5f8; color:#2b3a49; font-weight:700; min-width:76px; }
  table.csh td.au.p{ background:#d9ecf7; } table.csh td.au.q{ background:#fff9d6; } table.csh td.au.s{ background:#e3f7df; font-weight:800; }
  table.csh td.au.b{ color:var(--blue); font-weight:800; background:#eef2f8; }
  table.csh td.neg{ color:var(--red); }
  table.csh td.c{ text-align:center; }
  /* ★센터배송 세부분류 (2026-09-28 고객 요청 「센터 배송시 물류비·실 판매금액·실 마진금액·실 마진율을 평/용·왜관·광주·김해·제주로」) —
     한 묶음이 센터 수만큼 갈라지므로 칸을 조금 좁히고 글자를 한 단계 줄인다. 표는 제 상자가 가로로 스크롤된다 */
  table.csh th.cn{ font-size:11px; padding:3px 4px; font-weight:700; }
  table.csh th.cn.sel{ color:#0f6b5e; text-decoration:underline; text-underline-offset:2px; }   /* 기준 센터 = 필요 판매단가를 내는 센터 */
  table.csh td.au.cc{ min-width:68px; font-size:11.5px; padding:3px 3px; }
  /* 도움말 카드 (2026-09-18) — 탭 단추 .qht + 본문 .qhp */
  .qht{ font-weight:800; color:#37475a; }
  .qht.on{ background:#e3f2ee; border-color:#0f6b5e; color:#0f6b5e; }
  .qhp{ padding:10px 14px 12px; font-size:12.5px; line-height:1.8; color:#37475a; }
  .qhp b{ color:#125a4e; }
  .tot{ font-size:13px; color:#37475a; font-weight:700; } .tot b{ color:var(--teal); }
  .dim{ color:#8a98a8; }
  .csbar{ display:flex; gap:7px; align-items:center; flex-wrap:wrap; padding:4px 12px; border-bottom:1px solid #eef1f5; font-size:13px; }   /* 위아래 8 → 4px (2026-11-13 사용자 「위아래 폭 조금만 축소」) · 단추 사이 10 → 7px (2026-12-10 — [⧉ 품목 복사]가 늘어 세로 스크롤바가 생긴 화면에서 두 줄로 넘어갔다) */
  .csbar .opt{ display:inline-flex; align-items:center; gap:5px; font-size:13px; font-weight:800; border:1px solid var(--bd); border-radius:8px; padding:2px 10px; cursor:pointer; background:#fff; }   /* 갈래 이름 진하게 (2026-09-18 「글자 진하게」) */
  .csbar .opt .dim{ font-weight:600; }
  /* ★갈래 칩이 높았던 까닭 = 아래 「.csbar input{height:30px}」가 라디오 단추에도 걸려 칩이 42px 가 됐다 → 라디오는 제 크기로, 줄의 단추도 34 → 30px (2026-11-13 「위아래 폭 조금만 축소」) */
  .csbar .opt input[type=radio]{ height:auto; padding:0; border:0; margin:0 2px 0 0; }
  .csbar .opt{ min-height:28px; }
  .csbar .btn{ height:30px; }
  .csbar .opt:has(input:checked){ border-color:#0f6b5e; background:#e3f2ee; }
  .csbar select, .csbar input{ height:30px; border:1px solid var(--bd); border-radius:7px; padding:0 6px; font-size:13px; background:#fff; }
  .csbar input.num{ text-align:right; border:1.5px solid #e9b98a; background:#fdebd9; }
  .pop{ position:fixed; inset:0; background:rgba(15,23,32,.35); display:none; align-items:flex-start; justify-content:center; z-index:1000; padding-top:6vh; }
  .pop.on{ display:flex; }
  .pop .box{ background:#fff; width:min(860px,94vw); max-height:84vh; border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); display:flex; flex-direction:column; overflow:hidden; }
  .pop .ph{ display:flex; gap:8px; align-items:center; padding:10px 14px; border-bottom:1px solid #eef1f5; }
  .pop .ph input{ flex:1; height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 10px; font-size:14px; }
  .pop .pb{ overflow:auto; }
  .pop table.g tr.pick{ cursor:pointer; } .pop table.g tr.pick:hover td{ background:#e3f2ee; }
  .pop .pb .in{ border:1.5px solid #e9b98a; background:#fdebd9; height:30px; border-radius:6px; padding:0 6px; font-size:13px; }
  /* ★품목 그리드를 「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「견적서 작성 그리드도 수정해줘」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 합계 줄 크림(#fcf8e3). 입력칸·동판·목형 줄(부대비)·버튼은 그대로. 원가 계산 창(table.csh)은 손대지 않는다 */
  table.g th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
  table.g td{ border:1px solid #c9d3dc; }
  /* 품목별 중간 구분선 (2026-11-05 「해당 품목별 중간 구분선」) — 두 번째 품목부터 품목 줄 위에 굵은 선. 품목 줄 + 동판·목형 줄 + 계산 표가 한 묶음으로 보이게 */
  table.g tr.mainln ~ tr.mainln > td{ border-top:3px solid #7fa89d; }
  /* 🧮 ✕ 단추는 한 줄에 (2026-11-05 「접기하면 위아래 넓어지는 현상」) — 접힌 동판·목형 단추가 작아지며 칸이 좁아져 두 단추가 위아래로 꺾여 품목 줄이 높아졌다 */
  table.g tr.mainln > td:nth-child(2){ white-space:nowrap; min-width:74px; }
  table.g tr.sum td{ background:#fcf8e3 !important; color:#1f2a37; font-weight:800; }
</style>
<%-- 날짜 칸 숫자 8자리 이어 치기 (2026-12-08) — 우리 달력(ui-datenav.js)을 안 싣는 화면이라 이 파일이 맡는다 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-date8.js?v=20261208"></script>
</head>
<body>
<div class="wrap">
  <div class="lockbar" id="lockBar">
    <span id="lockTxt">🔒 <b>채택된 견적서</b>입니다 — 그대로 두는 것이 원칙입니다.</span>
    <button class="btn" style="height:30px;border-color:#c0392b;color:#c0392b" onclick="lockAsk()" id="lockBtn">🔓 수정 사유 넣고 고치기</button>
    <span class="why" id="lockWhy"></span>
  </div>
  <h2>🧾 견적서 작성 <small id="mode">새 견적서</small>
    <button class="btn lnk" style="margin-left:auto" onclick="helpToggle()" title="이 화면 사용법 — 1) 견적서 작성 · 2) 원가·마진 계산">ℹ️ 도움말</button></h2>
  <%-- 도움말 카드 (2026-09-18 「도움말 버튼으로 1) 견적서작성 2) 원가마진계산」) — 기본 접힘, 매출 그래프 도움말 카드와 같은 방식 --%>
  <div class="card" id="qHelp" hidden>
    <div class="hd" style="gap:6px">
      <button class="btn lnk qht on" id="qhB1" onclick="helpTab(1)">1) 견적서 작성</button>
      <button class="btn lnk qht" id="qhB2" onclick="helpTab(2)">2) 원가·마진 계산</button>
      <button class="btn lnk" style="margin-left:auto" onclick="helpToggle()">닫기 ✕</button>
    </div>
    <div id="qhP1" class="qhp">
      <b>흐름</b> : 머리 칸 채우기 → 품목 줄에 [🔍 상품]으로 담기(금액 = 수량 × 단가 자동) → [💾 저장] → [🖨 출력]·[📥 엑셀]<br>
      · <b>양식</b> — 「센터배송 + 택배출고」 = 단가·금액 <b>두 묶음</b> + 비고(MOQ) / 「단가 하나」 = 묶음 하나.
        두 묶음 양식이라도 <b>둘째 단가를 한 줄도 안 넣으면 묶음 하나로 저장·출력</b>됩니다(선택한 내용만 나감).<br>
      · <b>문서번호</b> — 견적일로 자동(고칠 수 있음). <b>같은 문서번호를 저장하면 앞의 것을 대체</b>합니다.<br>
      · <b>제조사</b> — 품명 앞 칸. [🔍 상품]으로 고르면 상품마스터의 제조사가 들어오고 직접 적어도 됩니다. <b>한 줄도 안 적으면 인쇄에 칸 자체가 생기지 않습니다</b>(엑셀은 양식 파일에 「제조」 칸이 있을 때만 채웁니다).<br>
      · <b>배송</b> — 고르면 제목 줄 「(…, 부가세 별도)」와 비고에 같이 들어갑니다. 다르게 쓰려면 옆 칸에 직접 적으세요.<br>
      · <b>출력</b> — A4 양식(하단 합계 줄 없음), 품명·규격·비고가 길면 두 줄로 접힙니다. 엑셀은 견적서 양식 파일 그대로.<br>
      · 저장한 견적서는 <b>견적서관리 목록</b>에서 다시 열기(✏)·출력(🖨)·계산 조회(🧮)를 할 수 있습니다.<br>
      · <b>[⚡ 자동연계 작성]</b>(물류비 줄 오른쪽) — 품목을 고르고 <b>배송 MOQ수량 · 배송 단가 · 동판·목형 · 목표 마진율</b>만 넣으면, 같은 품목의 <b>지난 견적</b>(운송·보관·소분·박스·입수량·동판·목형)이나 <b>상품마스터</b>(품명·규격·입수량·매입가)를 끌어와 구단(계산)·필요 판매단가·판매적용단가·실 마진율까지 계산합니다. [⚡ 견적서에 넣기]를 누르면 <b>지금 적힌 줄은 그대로 두고 그 밑에</b> 품목 줄(MOQ 가 여럿이면 ↳ 줄)로 붙고, 그 뒤로는 손으로 적은 줄과 똑같이 고치고 저장합니다.
    </div>
    <div id="qhP2" class="qhp" hidden>
      <b>여는 법</b> : 품목 줄 맨 앞 <b>[🧮]</b> — 품명비 줄 밑에 계산 표가 펼쳐집니다. 줄은 물류비 줄 오른쪽 [＋ 품목 추가]로 늘립니다.<br>
      · <b>계산 붙은 줄은 Box 1 · 수량 = 박스 입수량 자동</b>(잠김) — 한 박스 기준으로 계산합니다.<br>
      · <b>구매(계산)</b> = 단가 + 운송 + 보관 + 소분 + 박스 (+ 원가 포함 품명비/개). 보관은 「보관료 × 팔레트 × 개월 ÷ MOQ」 자동(배송 단가를 넣은 줄만) — 손대면 노란 칸(직접 값).<br>
      · <b>물류비</b> = 판매 계 × 센터 비율(센터배송) / 판매 계 × DC 비율(DC — 기본 11.5%) / 박스당 직송비(직송) — 표 위 「🧮 마진계산 물류비」에서 고릅니다. 비율·보관 기본값은 [⚙]에서(회사 설정).<br>
      · <b>센터배송이면 물류비·실 판매금액·실 마진금액·실 마진율이 센터마다 갈라져 한꺼번에 보입니다</b>(평/용·왜관·광주·김해·제주 — [⚙]에 적힌 센터 전부). 옆 드롭다운은 <b>기준 센터</b>, 곧 「필요 판매단가」를 내는 센터입니다(그 센터 머리글에 밑줄). DC·직송은 센터가 없어 한 칸씩입니다.<br>
      · <b>판매적용단가 = 품목 줄의 단가</b>(같은 값·양방향). 목표 마진율을 넣으면 필요 판매단가가 나오고 [→ 적용]으로 단가에 넣습니다.<br>
      · <b>품명비(동판·목형)</b> — <b>품목 줄 바로 밑에 늘 보입니다</b>(원가계산과 별개라 [🧮]를 안 열어도 적을 수 있습니다 · 새로 추가한 품목 줄에도). <b>기본은 「적용 안 함」</b> — 쓸 때만 골라 씁니다.<br>
      　<b>값을 적으면</b> 갈래대로 견적서(인쇄·엑셀)·견적서 목록에 나갑니다(작성 화면에는 이 줄에 그대로 보이므로 따로 줄을 만들지 않습니다) :<br>
      　· <b>별도 청구</b> = 단가·금액이 찍히고 <b>합계에 더해집니다</b> · <b>원가 포함</b> = <b>견적서에 줄로 안 나옵니다</b>(단가에 이미 녹아 있어 — 근거 숫자는 비고에 자동 기재 · 2026-09-28) · <b>적용 안 함</b> = 줄만(합계·원가 모두 제외).<br>
      · <b>[⛶ 크게 보기]</b>(물류비 줄 오른쪽) — 품목이 많을 때 머리(문서번호·수신·견적일…) 칸을 접고 <b>품목 표를 화면 위까지</b> 넓힙니다. 다시 누르면 원래대로이고, 다음에 들어와도 그 상태로 열립니다.<br>
      · <b>[⧉ 품목 복사]</b>([＋ 품목 추가] 옆 · 2026-12-10) — 복사할 품목 줄을 한 번 누르고 누르면, 그 품목을 <b>통째로</b>(품명·규격·수량·단가·원가계산·동판·목형·MOQ 줄) 바로 밑에 한 벌 더 넣습니다. 비슷한 품목은 복사한 뒤 다른 곳만 고치세요.<br>
      · <b>맨 앞 No 칸 표시</b>(2026-12-10) — <b style="color:#2f4f9a">⧉ + 파란 띠</b> = 지금 [⧉ 품목 복사]를 누르면 복사될 품목(다른 품목 줄을 누르면 옮겨 갑니다). 번호 밑 꼬리표 = 이번에 만든 줄 : <b style="color:#b06a00">신규</b>(새로 만든 줄) · <b style="color:#0f6b5e">추가</b>([＋ 품목 추가]) · <b style="color:#2f4f9a">복사</b>([⧉ 품목 복사]). 저장하면 꼬리표는 사라지고, 불러온 줄에는 없습니다.<br>
      · <b>엑셀처럼 쓰기</b>(2026-12-10) — <b>칸 이동</b> ↑↓ · Enter · Tab · ←→ (F2 = 글자 고치기 · Esc = 고치기 전 값) · <b>수식</b> 숫자 칸에 <b>=25000*2*3/9000</b> 처럼 = 로 시작해 적고 Enter(+ − × ÷ 괄호 % · ROUND·SUM 등 — 왼쪽 위 초록 귀퉁이가 수식 칸, 다시 들어가면 식이 보이고 견적서에 같이 저장됩니다) ·
      <b>복사</b> 마우스로 끌거나 Shift+누르기·Shift+방향키로 여러 칸을 고르고 Ctrl+C → 엑셀에 붙여넣기 · <b>붙여넣기</b> 엑셀에서 복사한 여러 칸을 Ctrl+V(서 있는 칸부터 오른쪽·아래로 — 계산 칸은 건너뜁니다) ·
      <b>칸 폭</b> 머리글 오른쪽 가장자리를 잡고 끌기(두 번 누르면 기본 폭) · <b>확대·축소</b> 표 위 [－ 100% ＋] 또는 Ctrl+마우스 휠. 칸 폭·확대는 이 PC 브라우저에 기억됩니다.<br>
      · <b>엑셀로 작업하기</b>(2026-12-11) — 맨 아래 <b>[⬇ 작업용 엑셀]</b> = 이 품목 표를 화면 모양 그대로(원가·마진 칸 포함) 엑셀로 받기 → 엑셀에서 고치기 → <b>[⬆ 엑셀 올리기]</b> = 지금 품목을 바꾸거나 밑에 추가(올린 뒤 [💾 저장]).<br>
      　No 칸 : 숫자 = 품목 · ↳ = 윗 품목의 MOQ 줄 · ▸ = 윗줄의 동판·목형(규격 칸 = 이름 · MOQ수량 = 수량 · 단가 = 단가 · 비고 = 원가 포함/별도 청구/적용 안 함) · 회색 칸 = 자동 계산(올릴 때 읽지 않음) · 4행(숨김)은 지우지 마세요. [📥 엑셀]은 거래처에 보내는 견적서 양식입니다.<br>
      · 계산 내용은 <b>저장할 때 견적서에 근거자료로 함께 저장</b>됩니다 — 견적서관리 목록의 [🧮]로 그때 값(비율·보관 포함) 그대로 다시 봅니다.
    </div>
  </div>
  <div class="card" id="headCard">
    <div class="hd">머리 <small id="hdTip" title="문서번호는 견적일로 자동 매깁니다(고칠 수 있음). 같은 문서번호를 저장하면 앞의 것을 대체합니다">— 문서번호 자동 · 같은 번호는 대체</small>
      <span id="hdSum" hidden></span>
      <%-- 품목 안내 한 줄을 여기(머리 줄)로 올렸다 (2026-11-13 사용자 「표시 위로」) — 종전엔 품목 카드 맨 위에 따로 한 줄을 차지해 표가 그만큼 아래로 밀렸다 --%>
      <small id="itHint" style="margin-left:14px"><b style="color:#125a4e;font-weight:800">품목</b> — 금액 = 수량 × 단가 · 🔍 상품 찾기</small>
      <button class="btn lnk" id="hdFoldBtn" style="margin-left:auto;height:26px" onclick="hdFold()" title="머리 입력칸을 접어 품목 표를 위로 올립니다 — 다시 누르면 펼칩니다">▲ 접기</button>
    </div>
    <div class="fm" id="hdFm">
      <label>양식</label><div class="full" style="display:flex;gap:8px;flex-wrap:wrap">
        <label class="frmOpt"><input type="radio" name="frm" value="2" id="use2" checked onchange="renderLines(); delivOnUse2()"> <b>센터배송 + 택배출고(D2~3)</b> <span class="dim">— 단가 두 묶음</span></label>
        <label class="frmOpt"><input type="radio" name="frm" value="1" id="use1" onchange="renderLines(); delivOnUse2()"> <b>단가 하나</b> <span class="dim">— 단가 한 묶음</span></label>
      </div>
      <label>문서번호</label><div style="display:flex;gap:6px"><input type="text" id="docNo" style="font-weight:800" placeholder="(담당자를 적거나 저장하면 자동)" oninput="_docAuto=false" title="Konet + 견적일 yyMMdd + -NN · NN 은 그 담당자의 그 날짜 다음 번호(담당자가 다르면 -01 부터). 제출완료 뒤 고쳐 저장하면 새 판 번호가 자동으로 매겨집니다"><button class="btn lnk" style="height:32px" onclick="nextNo(true)" title="견적일 기준 다음 번호">↻ 번호</button></div>
      <label>견적일</label><div><input type="date" id="quoteDt" onchange="if(!_seq) nextNo(false)">
        <%-- 족보 (2026-10-01 「날짜 바뀐 경우 족보 찾기 쉽게 — 견적일 밑에 따라다니게」) — 판이 둘 이상일 때만 linPaint 가 채운다 --%>
        <div id="linBox" hidden style="font-size:12px;color:#2f4f9a;margin-top:3px;line-height:1.5"></div></div>
      <label>수신</label><input type="text" id="recvNm" value="삼성웰스토리" list="recvList" autocomplete="off">
      <label>담당자</label><input type="text" id="mgrNm" placeholder="예: 김정호 프로님" list="mgrList" autocomplete="off" onchange="mgrChg()" title="지금까지 저장한 담당자 이름이 목록으로 뜹니다(칸을 비우고 ▼ 또는 글자를 치면). 새 이름은 그냥 적으면 됩니다">
      <datalist id="mgrList"></datalist><datalist id="recvList"></datalist>
      <label>유효기간</label><input type="text" id="validTxt" value="견적일로부터 15일">
      <label>단가 묶음 이름</label><div style="display:flex;gap:6px;align-items:center"><input type="text" id="p1" value="센터배송" style="width:130px" title="첫째 묶음 이름(묶음이 하나면 인쇄에 안 나옵니다)"><span class="dim">/</span><input type="text" id="p2" value="택배출고 (D2~3)" style="width:150px" title="둘째 묶음 이름"></div>
      <label>배송</label><div class="full" style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
        <select id="delivSel" onchange="delivPick(this.value)" title="배송 조건 — 제목 줄 「(…, 부가세 별도)」와 비고에 같이 들어갑니다">
          <option value="">(배송 선택)</option>
          <option value="센터배송 / 택배출고 (D2~3)">센터배송 / 택배출고 (D2~3)</option><option value="센터배송">센터배송</option><option value="택배출고 (D2~3)">택배출고 (D2~3)</option><option value="배송비 포함">배송비 포함</option><option value="직송">직송</option><option value="배송비 별도">배송비 별도</option><option value="*">직접 입력…</option>
        </select>
        <input type="text" id="deliv" autocomplete="off" value="센터배송 / 택배출고 (D2~3)" style="width:230px" placeholder="직접 적기" oninput="delivSync()" onchange="delivApply()" title="고른 값이 여기 들어옵니다. 다르게 쓰려면 이 칸에 직접 적으세요">
        <span class="dim" style="font-size:12px">→ 제목·비고에 반영</span></div>
      <label>제목 줄</label><input type="text" id="titleTxt" class="full" value="아래와 같이 견적을 드립니다.(센터배송, 부가세 별도)">
      <label>비고</label><textarea id="remark" class="full" placeholder="예: 배송비 포함, 부가세 별도"></textarea>
    </div>
  </div>

  <div class="card">
    <div class="hd" style="display:none">품목 <small>— (2026-11-13 「표시 위로」 — 이 안내는 머리 줄 #itHint 로 올렸다. 이 줄은 감춘다)</small>
      <%-- [삭제 2026-09-20 사용자 「품목추가세트는 제거 — 버튼」] ➕ 품목 추가 (🧮 세트) 단추를 뺐다.
           함수 addCalcLine() 은 그대로 둔다(다시 넣으려면 여기 단추 한 줄만) — 줄마다 [🧮] 로 계산을 여는 길이 있다.
           [＋ 품목 추가] 는 같은 날 «물류비 줄 오른쪽»으로 옮겼다(사용자 화면 표시) — 아래 #csBar 참고. --%>
    </div>
    <%-- 원가·마진 계산 공통 조건 (2026-09-17 통합) — 물류비 갈래는 견적서 한 장에 하나. 줄별 계산 칸이 이 값을 쓴다 --%>
    <div class="csbar" id="csBar">
      <b style="color:#125a4e">🧮 마진계산 물류비</b>
      <label class="opt"><input type="radio" name="csmode" value="center" onchange="csModeSet()"> 센터배송</label>
      <%-- ★센터배송이면 물류비·실 판매금액·실 마진금액·실 마진율이 센터마다 갈라져 한꺼번에 보인다 (2026-09-28) —
           이 드롭다운은 그중 <기준 센터>, 곧 「필요 판매단가」를 내는 센터를 고르는 칸이다(그 센터 머리글에 밑줄) --%>
      <select id="csCenter" onchange="csCenterSet(this.value)" title="기준 센터 — 「필요 판매단가」를 내는 센터입니다. 물류비·실 판매금액·실 마진금액·실 마진율은 센터 전부가 표에 함께 나옵니다. 비율은 ⚙ 에서 고칩니다" style="min-width:170px"></select>
      <%-- 이름 변경 (2026-09-18 「직송 → DC · 택배 → 직송」) — 값(direct/parcel)은 저장된 근거자료(CALC_JSON set.mode)와 호환되게 그대로 둔다 --%>
      <label class="opt"><input type="radio" name="csmode" value="direct" onchange="csModeSet()"> DC <span class="dim" id="csDcLab">(11.5%)</span></label>
      <label class="opt"><input type="radio" name="csmode" value="parcel" onchange="csModeSet()"> 직송</label>
      <span id="csFeeWrap" style="display:none;align-items:center;gap:5px">직송비/박스 <input type="text" class="num" id="csFee" style="width:84px" onfocus="this.select()" oninput="_cs.fee=n(this.value); csPaintAll()"> 원</span>
      <span class="dim" id="csNote" style="font-size:12px"></span>
      <%-- ★[⚡ 자동연계 작성] 자리 = 물류비 갈래 바로 뒤(왼쪽) (2026-12-10 사용자 캡처 「자동연계히든말고 위치이동」 — 같은 날 「히든처리」로 숨겼다가 곧바로 되돌림. 종전 자리(＋ 품목 추가 앞)에는 [⧉ 품목 복사]가 있다) --%>
      <button class="btn lockable" id="alBtn" style="font-size:15px;font-weight:800;border-color:#b06a00;background:#fff6e5;color:#8a5200" onclick="if(window.alOpen) alOpen(); else _alertBox('자동연계 기능을 불러오지 못했습니다 — 화면을 새로고침(Ctrl+F5)해 주세요.',{icon:'⚠️'})" title="품목 · 배송 MOQ수량 · 배송 단가 · 동판·목형만 정하면 나머지(운송·보관·구단·필요 판매단가·판매적용단가·실 마진율)는 지난 견적·상품에서 끌어와 계산합니다 — 이미 적힌 줄은 그대로 두고 그 밑에 붙습니다">⚡ 자동연계 작성</button>
      <%-- ★[＋ 품목 추가] = 이 줄 오른쪽 (2026-09-20 「1번 줄추가는 표시 위치로 이동 · 품목추가로 이름 변경 · 글자 한 단계 크게 진하게」) — 종전 자리는 품목 카드 제목 줄 오른쪽 끝 --%>
      <%-- ★품목이 많을 때 화면을 위로 넓혀 본다 (2026-09-20 「품목이 많을 경우 화면 위로 확대 기능」) — 머리 카드를 접고 표를 화면 높이까지 --%>
      <%-- 엑셀형 한 표 ↔ 기존 배치 (2026-11-13) — 기본 = 엑셀형. 상태는 localStorage(konetQuoteGrid) --%>
      <button class="btn" id="bigBtn" style="margin-left:auto" onclick="bigToggle()" title="머리(문서번호·수신…) 칸을 접고 품목 표를 화면 위까지 넓힙니다 — 다시 누르면 원래대로">⛶ 크게 보기</button>
      <button class="btn" id="feeFoldBtn" onclick="feeFoldAll()" title="모든 품목의 동판·목형 줄을 한 번에 접거나 폅니다 — 접힌 상태는 견적서에 저장돼 다시 열 때 그대로입니다">▸ 동판·목형 모두 접기</button>
      <button class="btn lockable" id="undoBtn" style="display:none;border-color:#b06a00;background:#fff6e5;color:#8a5200;font-weight:800" onclick="undoLine()" title="✕ 로 뺀 줄을 마지막 것부터 원래 자리에 되돌립니다(값·원가계산·동판·목형 그대로). 다른 견적서를 열면 비워집니다">↩ 뺀 줄 되살리기</button>
      <%-- ★⚡ 자동연계 작성 (2026-11-18 사용자 「견적서 작성 내용으로 품목코드·배송 MOQ·배송 단가 등 사용자 선택과 자동계산 내용을 파악해서 자동연계 견적서 작성 구성(동판·목형 포함) — 기존 내용은 그대로 유지하고 자동연계에서 기존 데이터에 안착」)
           창(asset/js/quote-autolink.js)에서 품목을 고르고 배송 MOQ수량·배송 단가·동판·목형·목표 마진율만 넣으면 → 지난 견적·상품마스터 값을 끌어와 계산 → [견적서에 넣기] = 지금 줄 <밑에> 품목 줄(+↳ MOQ 줄)로.
           만들어지는 줄은 손으로 적은 줄과 같은 자료라 저장·인쇄·엑셀·계산조회는 전부 종전 그대로다. 이 화면의 기존 단추·칸·계산식은 하나도 안 바꿨다. --%>
      <%-- ⧉ 품목 복사 (2026-12-10 사용자 캡처 「품목추가 말고 품목복사기능이고」) — 누른(커서가 있는) 품목을 통째로(값·원가계산·동판·목형·MOQ 줄) 바로 밑에 한 벌 더 · 자리 = 숨긴 [⚡ 자동연계 작성] 자리(같은 날 「그위치에」) --%>
      <button class="btn lockable" id="copyBtn" style="font-size:15px;font-weight:800;border-color:#2f4f9a;background:#e8eefb;color:#2f4f9a" onclick="copyItem()" title="품목을 통째로 복사해 바로 밑에 넣습니다 — 품명·규격·수량·단가·원가계산·동판·목형·MOQ 줄(↳)까지 그대로.&#10;복사할 품목 줄을 먼저 한 번 누르세요(누른 줄이 없으면 맨 아래 품목). 잘못 넣었으면 그 줄의 ✕">⧉ 품목 복사</button>
      <button class="btn" style="font-size:15px;font-weight:800;border-color:#0f6b5e;background:#e3f2ee;color:#0f6b5e" onclick="addLine()" title="품목 줄 하나 더 — 계산은 그 줄의 [🧮] 로">＋ 품목 추가</button>
      <button class="btn lnk" onclick="cenOpen()" title="센터별 물류비율과 보관 기본값 — 회사 설정에 저장(어느 PC 에서나 같다)">⚙ 센터 비율·보관 기본값</button>
    </div>
    <div class="tw" id="itemWrap"><table class="g"><thead id="lhead"></thead><tbody id="lbody"></tbody></table></div>
    <div class="bar" style="padding:10px 12px">
      <button class="btn btn-teal" id="saveBtn" onclick="save()">💾 저장</button>
      <button class="btn" id="printBtn" onclick="printIt()" title="저장한 견적서를 A4 양식으로">🖨 출력</button>
      <button class="btn" onclick="excel()" title="저장한 견적서를 «거래처에 보내는 양식» 그대로 엑셀로 냅니다">📥 엑셀</button>
      <%-- ⬇ 작업용 엑셀 · ⬆ 엑셀 올리기 (2026-12-11 사용자 「이 형식으로 다운로드해서 작업하는 기능 그리고 업로드 기능」) — 위 품목 표(머리글 두 줄 · 칸 차례 그대로 · 원가·마진 칸 포함)를
           엑셀로 받아 엑셀에서 고친 뒤 다시 올린다. 옆 [📥 엑셀]은 거래처에 보내는 견적서 양식이라 다르다. 화면에서만 처리(asset/js/quote-xlio.js) — 올린 내용은 [💾 저장]을 눌러야 저장된다. --%>
      <span style="width:1px;height:22px;background:#d5dde5;margin:0 4px"></span>
      <button class="btn" onclick="if(window.quoteXlDown) quoteXlDown(); else _alertBox('엑셀 작업 기능을 불러오지 못했습니다 — 화면을 새로고침(Ctrl+F5)해 주세요.',{icon:'⚠️'})" title="위 품목 표를 화면 모양 그대로(원가·마진 칸 포함) 엑셀로 받습니다 — 엑셀에서 고친 뒤 [⬆ 엑셀 올리기]로 올립니다.&#10;저장하지 않은 내용도 지금 화면 그대로 나갑니다.">⬇ 작업용 엑셀</button>
      <button class="btn lockable" onclick="document.getElementById('qxlFile').click()" title="[⬇ 작업용 엑셀]로 받아 고친 파일을 올립니다 — 지금 품목을 바꾸거나 밑에 추가합니다.&#10;올린 뒤 [💾 저장]을 눌러야 저장됩니다.">⬆ 엑셀 올리기</button>
      <input type="file" id="qxlFile" accept=".xlsx,.xls" style="display:none" onchange="if(window.quoteXlUp) quoteXlUp(this)">
      <button class="btn" onclick="newDoc()">✨ 새 견적서</button>
      <span class="tot" style="margin-left:auto" id="tot"></span>
    </div>
  </div>
</div>

<div class="pop" id="prodPop">
  <div class="box">
    <div class="ph"><b>🔍 상품 찾기</b><input type="text" id="prodQ" placeholder="상품코드 · 품명 · 규격 · 매칭코드 (비우면 앞 200개 · ESC 닫기)" oninput="prodSearch()" onkeydown="prodKey(event)"><button class="btn" onclick="document.getElementById('prodPop').classList.remove('on')">닫기 ✕</button></div>
    <div class="pb"><table class="g"><thead><tr><th>코드</th><th>제조사</th><th>품명</th><th>규격</th><th>입수</th><th>판매가</th></tr></thead><tbody id="prodBody"><tr><td colspan="6" class="dim" style="padding:20px">글자를 치면 찾습니다.</td></tr></tbody></table></div>
  </div>
</div>

<%-- ⚙ 센터별 물류비율·보관 기본값 (2026-09-17 — 종전 원가·마진 계산 화면에서 옮겨 옴. 회사 설정 konetSet.cost) --%>
<div class="pop" id="cenPop">
  <div class="box" style="width:min(560px,94vw)">
    <div class="ph"><b>⚙ 센터 비율·보관 기본값</b><span class="dim" style="flex:1;font-size:12px">회사 설정에 저장 — 어느 PC 에서나 같다</span><button class="btn" onclick="document.getElementById('cenPop').classList.remove('on')">닫기 ✕</button></div>
    <div class="pb" style="padding:12px">
      <div class="bar" style="margin-bottom:6px"><b>센터별 물류비율(%)</b> <span class="dim" style="font-size:12px">판매 계(박스)에 곱한다</span></div>
      <table class="g"><thead><tr><th>센터</th><th style="width:110px">비율(%)</th><th style="width:50px"></th></tr></thead><tbody id="cenBody"></tbody></table>
      <div class="bar" style="margin-top:8px"><button class="btn lnk" onclick="cenAdd()">➕ 센터</button></div>
      <div class="bar" style="margin-top:14px"><b>보관/개 기본값</b> <span class="dim" style="font-size:12px">= 보관료 × 팔레트 × 개월 ÷ MOQ 수량 · 배송 단가가 빈 줄은 계산 안 함</span></div>
      <div class="bar" style="margin-top:6px">보관료 <input type="text" class="in num" id="storeFee" style="width:90px;text-align:right"> 원 × 팔레트 <input type="text" class="in num" id="storePlt" style="width:56px;text-align:right"> × 개월 <input type="text" class="in num" id="storeMon" style="width:56px;text-align:right">
        <span style="margin-left:14px">DC 비율 <input type="text" class="in num" id="dcRate" style="width:56px;text-align:right" title="DC 갈래의 물류비율 — 물류비 = 판매 계 × 이 비율 (기본 11.5%)"> %</span></div>
      <div class="bar" style="margin-top:14px"><button class="btn btn-teal" onclick="cenSave()">💾 회사 설정에 저장</button></div>
    </div>
  </div>
</div>
<script>
var CTX='${pageContext.request.contextPath}';
var _seq=0, _lines=[], _prodRow=-1, _prodT=null, _savedSeq=0, _savedDocNo='';   /* _savedDocNo = 이 화면에서 방금 저장한 문서번호 — 다시 저장할 땐 중복 확인 없이 덮어쓴다 */
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmt(v,d){ var x=n(v); return d ? x.toLocaleString('ko-KR',{minimumFractionDigits:d,maximumFractionDigits:d}) : (Math.round(x*100)/100).toLocaleString(); }
function d10(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length>=8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : ''; }
function gv(id){ return (document.getElementById(id).value||'').trim(); }
function post(url, body, isJson){ return fetch(CTX+url,{ method:'POST', credentials:'same-origin',
  headers:{'Content-Type': isJson?'application/json':'application/x-www-form-urlencoded; charset=UTF-8'}, body: isJson?JSON.stringify(body):body }); }
function ok(m){ _alertBox(m,{icon:'✅'}); }
function err(m){ _alertBox(m,{icon:'❌', okColor:'red'}); }
function ask(m, okText){ return new Promise(function(res){ _confirmBox({ msg:m, icon:'❓', okText:okText||'확인', onOk:function(){res(true);}, onCancel:function(){res(false);} }); }); }
function use2(){ return document.getElementById('use2').checked; }
/* 품목 표 칸 수 — ★제조사 칸이 늘어 11/13 (2026-09-28 「품목에서 제조사 추가」 · 종전 10/12).
   ⚠품명비(동판·목형) 줄의 colspan(NC-4)·앞 빈 칸 수와 짝이다 — 칸을 더하거나 빼면 renderLines 의 그 자리도 함께 고칠 것 */
function cols(){ return use2()?13:11; }

/* ══ 원가·마진 계산 (2026-09-17 통합 — 종전 costCalc.jsp 의 식 그대로) ══ */
var DEF_COST={ centers:[{nm:'평/용센터',rate:10.5},{nm:'왜관센터',rate:15.1},{nm:'광주센터',rate:14.6},{nm:'김해센터',rate:16.1},{nm:'제주센터',rate:18.1}], storeFee:25000, storePlt:3, storeMon:3, dcRate:11.5 };
var COST=(function(){ var c=(window.konetSet&&konetSet.cost)||{}; return { centers:(c.centers&&c.centers.length)?c.centers.map(function(x){ return {nm:String(x.nm||''),rate:n(x.rate)}; }):DEF_COST.centers.slice(), storeFee:n(c.storeFee)||DEF_COST.storeFee, storePlt:n(c.storePlt)||DEF_COST.storePlt, storeMon:n(c.storeMon)||DEF_COST.storeMon, dcRate:(c.dcRate!=null? n(c.dcRate) : DEF_COST.dcRate) }; })();
var _cs={ mode:'center', center:(COST.centers[0]?COST.centers[0].nm:''), fee:0 };   /* 물류비 갈래 — calcJson.set 으로 견적서마다 저장 */
function csRate(){ for(var i=0;i<COST.centers.length;i++) if(COST.centers[i].nm===_cs.center) return n(COST.centers[i].rate); return COST.centers[0]?n(COST.centers[0].rate):0; }
/* ★센터배송 세부분류 (2026-09-28 고객 요청) — 물류비·실 판매금액·실 마진금액·실 마진율을 <센터마다> 따로 낸다.
   식은 하나뿐이고 센터에 따라 바뀌는 것은 «비율»뿐 : 물류비 = 판매 계 × 그 센터 비율 · 실 판매 = 판매 계 − 물류비 · 실 마진 = 실 판매 − 구매 계 · 실 마진율 = 실 판매 ÷ 구매 계 − 1.
   ⚠DC·직송 갈래는 센터가 없으므로 종전처럼 한 칸씩이다. 센터가 하나뿐이어도 나누지 않는다(같은 값이 한 번 더 나올 뿐). */
function csCents(){ return (COST.centers||[]).filter(function(c){ return (c.nm||'').trim(); }); }
function csSplit(){ return _cs.mode==='center' && csCents().length>1; }
function csCenterFill(){ var s=document.getElementById('csCenter'); s.innerHTML=COST.centers.map(function(c){ return '<option value="'+esc(c.nm)+'">'+esc(c.nm)+' — '+fmt(c.rate,1)+'%</option>'; }).join(''); if(_cs.center) s.value=_cs.center; if(!s.value&&COST.centers[0]){ s.value=COST.centers[0].nm; } _cs.center=s.value; }
function csBarPaint(){ var r=document.querySelector('input[name=csmode][value="'+_cs.mode+'"]'); if(r) r.checked=true; csCenterFill();
  document.getElementById('csFee').value=n(_cs.fee)?fmt(_cs.fee):'';
  document.getElementById('csCenter').style.display=_cs.mode==='center'?'':'none';
  document.getElementById('csFeeWrap').style.display=_cs.mode==='parcel'?'inline-flex':'none';
  var dl=document.getElementById('csDcLab'); if(dl) dl.textContent='('+fmt(n(COST.dcRate),1)+'%)';
  document.getElementById('csNote').textContent=_cs.mode==='center'?'판매 계 × 센터 비율':(_cs.mode==='direct'?'판매 계 × DC 비율':'박스당 직송비'); }   /* 짧게 (2026-11-18 「화면에 보이는 설명 간결하게」) — 종전 「물류비 = 판매 계 × 센터 비율 · 센터 n곳을 표에 함께 보여 줍니다」 */
/* ⚠갈래·기준 센터·센터 목록이 바뀌면 «표 구조»가 바뀐다(센터배송만 네 묶음이 갈라진다) → 값만 다시 칠하지 말고 줄을 다시 그린다 (2026-09-28) */
function csModeSet(){ var r=document.querySelector('input[name=csmode]:checked'); _cs.mode=r?r.value:'center'; csBarPaint(); renderLines(); delivByMode(); }
function csCenterSet(v){ _cs.center=v; if(csSplit()) renderLines(); else csPaintAll(); }   /* 기준 센터 = 필요 판매단가를 내는 센터 · 머리글 밑줄도 그 칸으로 옮긴다 */
function csPaintAll(){ _lines.forEach(function(l,i){ if(l.calc) calcPaint(i); }); calc(); }
/* ★품명 세트 = 품명 + 동판 + 목형 (2026-09-17 「품명, 동판, 목형 세 개 세트 — (동판·목형) 적용 여부만」) —
   자유 추가 「부대비」 목록을 없애고 두 줄 고정. 적용(체크) = 품명 밑 서브 줄(별도 청구·마진 0)로 견적서에 들어간다. */
function newCalc(){ return { open:true, moqQty:0, buy:0, buyMemo:'', feeOpen:false, box:0, trans:0, store:0, storeManual:false, split:0, pack:0, target:0, tgtAmt:0, lgFee:'', fx:{},   /* fx = 칸에 적은 수식(키 → 「=25000*2*3/9000」 — quote-xl.js, 2026-12-10) · lgFee = 줄 물류비 직접 입력('' = 자동, 2026-11-09) · buyMemo = 배송 단가 메모 · feeOpen = 동판·목형 줄 펼침(저장됨) — 2026-11-05 */
  /* ★기본 = 적용 안 함 (2026-09-20 최종 — 같은 날 「원가마진계산 시 적용되게」로 '원가 포함'을 기본으로 했다가 「기본 적용 안 함으로」 되돌렸다.
     쓸 때 골라 쓴다 : 원가 포함 = 개당(금액÷MOQ)으로 구매(계산)에 · 서브 줄로 = 견적서 ↳ 별도 청구 줄) ·
     hide 는 옛 자료 호환으로만 남아 있다(같은 날 「표시 제거」로 체크 자체를 뺐다) */
  extras:[{nm:'동판비',qty:0,price:0,use:'off',hide:false},{nm:'목형비',qty:0,price:0,use:'off',hide:false}] }; }
function normCalc(c){ var b=newCalc(); if(!c) return null; for(var k in b) if(c[k]!=null) b[k]=c[k];
  b.extras=(c.extras||[]).map(function(x){ return { nm:String(x.nm||''), qty:n(x.qty), price:n(x.price), use:(x.use==='sub'||x.use==='cost')?x.use:'off', hide:!!x.hide }; });
  if(!c.extras) b.extras=newCalc().extras;   /* 칸 자체가 없는 옛 자료만 동판·목형 두 줄을 넣는다 — 사람이 ✕ 로 뺀 것(빈 배열)은 뺀 그대로 (2026-09-20) */
  return b; }
/* 줄 물류비를 직접 넣었나 — DC·직송 갈래에서만 (센터배송은 센터별 칸이라 공통 비율 그대로) */
function lgFeeMan(c){ return !!c && _cs.mode!=='center' && c.lgFee!=='' && c.lgFee!=null; }
function lgFeeSet(i,v){ var l=_lines[i]; if(!l||!l.calc) return; var t=String(v||'').replace(/,/g,'').trim();
  l.calc.lgFee = (t==='') ? '' : n(t);
  var e=document.getElementById('cPm'+i); if(e) e.className=(l.calc.lgFee===''?'ca':'cm');
  calcPaint(i); calc(); }
/* 보관/개 자동값 = 보관료 × 팔레트 × 개월 ÷ MOQ 수량.
   ★배송 단가(매입가 c.buy)가 비어 있으면 0 (2026-11-18 사용자 「단가 비어 있으면 보관 계산 안 하게 해줘」) — 새 줄은 MOQ 수량이 1 로 시작해
     보관 총액(기본 25,000 × 3 × 3 = 225,000)이 통째로 1개에 실려 「구단(계산) 225,000」이 떴다. 매입가도 안 넣은 줄에 그 숫자는 근거가 없다.
     단가를 넣는 순간 종전대로 계산된다. 보관 칸에 직접 적은 값(storeManual)은 단가가 비어 있어도 그대로 쓴다 — 이 함수는 «자동값»만 정한다.
     저장 스냅샷(storeVal)도 이 함수를 쓰므로 조회(견적서관리 [🧮])와 어긋나지 않는다. */
function storeAuto(c){ var q=n(c.moqQty); return (q && n(c.buy)) ? COST.storeFee*COST.storePlt*COST.storeMon/q : 0; }
/* 계산에 값이 하나라도 들었나 — 불러올 때 「값이 있을 때만」 펼치는 판정(2026-09-18) · [🧮] 단추 색도 이 값으로 정한다.
   ★품명비(동판·목형)만 적은 것은 «원가 계산»이 아니다 (2026-09-20 「동판·목형만 했을 시 원가계산 아님」) — extras 는 안 본다. */
function calcHasVal(c){ if(!c) return false;
  return ['moqQty','buy','box','trans','store','split','pack','target','tgtAmt'].some(function(k){ return n(c[k])>0; });
}
/* 품명비(동판·목형)에 뭔가 적었나 — 계산은 아니지만 «수정 화면에서는 보이게» 하는 판정 (2026-09-20 「수정 시에는 입력했으면 보이게」) */
/* ↳ 줄 오른쪽 안내 — 갈래별 (2026-09-20) */
function feeNote(u){ return u==='sub' ? '별도 청구 — 단가·금액이 합계에 더해집니다' : (u==='cost' ? '원가 포함 — 단가에 반영 · 견적서에는 줄로 안 나옵니다(근거는 비고에)' :'적용 안 함 — 합계·원가에 안 들어갑니다'); }   /* 말은 고르는 항목과 같게 (2026-09-20 「같은 용어로」) */
function calcHasFee(c){ return !!c && (c.extras||[]).some(function(x){ return n(x.qty)>0 || n(x.price)>0 || (x.use&&x.use!=='off'); }); }
/* ★품명비(동판·목형)의 원천 — MOQ 변형 줄(↳)은 제 칸이 없으므로 <윗줄(품명 줄)> 것을 따른다
   (2026-11-11 사용자 캡처 「첫 번째 MOQ 는 원가 포함이 적용되는데 두 번째 MOQ 부터는 적용 안 됨 — 체크에 따라 두 번째부터도 적용되게」).
   동판·목형은 품명에 한 번 드는 돈이고 MOQ 줄들은 «50,000개로 살 때 / 100,000개로 살 때» 의 갈래라, 줄마다 금액 ÷ <그 줄 MOQ> 를 개당 구매에 더한다
   (50,000 → 160,000÷50,000 = 3.2 · 100,000 → 1.6). 별도 청구·적용 안 함이면 어느 줄에도 안 들어간다. 계산조회(quoteMng marginView)도 같은 규칙. */
/* ★[2026-11-13 사용자 「MOQ 추가 시 동판·목형 같이 생기게」] 변형 줄도 <제 동판·목형 칸>을 가진다 — [＋MOQ] 가 윗줄 것을 복사해 넣는다(addVariant).
   · 제 칸이 있으면(extras 가 비어 있지 않으면) 제 것으로 계산 · 없으면(11-11~11-13 사이에 저장한 옛 자료 = 빈 배열) 종전처럼 윗줄 것을 따른다(varInh).
   · 견적서에 ↳ 줄로 나가는 것(subsOut)은 <윗줄과 다른 것만> — 같은 값이면 품명에 한 번 드는 돈이라 한 번만 찍힌다(다르면 「동판비 (MOQ 100,000)」 로).
   · 계산조회(quoteMng marginView)도 같은 규칙. */
function varParent(l){ var i=_lines.indexOf(l); if(i<0) return null; while(i>0 && _lines[i].variant) i--; var p=_lines[i]; return (p && p!==l) ? p : null; }
function varInh(l){ return !!(l && l.variant && !(l.calc && l.calc.extras && l.calc.extras.length)); }   /* 변형 줄인데 제 칸이 없다 = 윗줄 따름 */
function feeSrcOf(l){
  if(!l) return [];
  if(!varInh(l)) return (l.calc&&l.calc.extras)||[];
  var p=varParent(l); return (p && p.calc && p.calc.extras) || [];
}
/* 견적서에 줄로 나갈 품명비 — 품명 줄 = subsOf 그대로 · 변형 줄 = 윗줄과 <다른 것만>(이름에 MOQ 를 붙여) */
function subsOut(l){
  var a=subsOf(l); if(!l || !l.variant) return a;
  var p=varParent(l), pe=(p&&p.calc&&p.calc.extras)||[];
  return a.filter(function(x){ return !pe.some(function(y){ return String(y.nm||'')===String(x.nm||'') && n(y.qty)===n(x.qty) && n(y.price)===n(x.price) && (y.use||'off')===(x.use||'off'); }); })
          .map(function(x){ var o={}; for(var k in x) o[k]=x[k]; o.nm=String(x.nm||'')+' (MOQ '+fmt(n(l.calc.moqQty))+')'; return o; });
}
/* 윗줄을 따르던 변형 줄에 제 칸을 만든다(윗줄 것을 복사) */
function varFeeOwn(i){ var l=_lines[i]; if(!l||!l.calc) return; var src=feeSrcOf(l); l.calc.extras=JSON.parse(JSON.stringify(src.length? src : newCalc().extras)); l.calc.feeOpen=true; renderLines(); calc(); }
function varInhHtml(i){ var l=_lines[i], p=varParent(l), t=(p&&p.calc)? feeSum(p.calc) : '';
  return '<span class="fee-sum" onclick="varFeeOwn('+i+')" title="이 MOQ 줄은 윗줄 품명의 동판·목형을 따릅니다(원가 포함이면 금액 ÷ 이 줄 MOQ). 누르면 이 줄에 따로 적을 칸이 생깁니다">↑ 윗줄 동판·목형을 따름'+(t&&t.indexOf('닫힘')<0?' — '+t:'')+' · 눌러서 이 줄에 따로 적기</span>'; }
function calcOf(l){
  var c=l.calc; if(!c) return null;
  var G=n(c.box), Q0=n(c.moqQty), E=n(c.buy);
  var exCost=feeSrcOf(l).filter(function(x){ return x.use==='cost'; }).reduce(function(a,x){ return a+n(x.qty)*n(x.price); },0);
  var exPer=Q0? exCost/Q0 : 0;
  var store=c.storeManual? n(c.store) : storeAuto(c);
  var H=E+n(c.trans)+store+n(c.split)+n(c.pack)+exPer;
  var I=H*G, N=n(l.unitPrice), O=N*G;
  /* 물류비 비율 — 센터배송 = 고른 센터, ★DC = 회사 설정 dcRate(기본 11.5% — 2026-09-18 「DC 비는 11.5% 계산」, 종전 「물류비 없음」을 대체), 직송 = 박스당 직송비 */
  var eff=_cs.mode==='center'? csRate() : (_cs.mode==='direct'? n(COST.dcRate) : 0);
  var P=_cs.mode==='parcel'? n(_cs.fee) : O*eff/100;
  /* ★줄 물류비 직접 입력 (2026-11-09 사용자 「물류비는 직접 수기로」 — 직송비가 제품 박스 크기·무게에 따라 2,750~4,500원이라
       직송비/박스 한 값을 모든 줄에 같이 쓰면 원가가 틀린다). DC·직송 갈래에서 줄의 물류비 칸에 적으면 그 값이 이 줄의 물류비 —
       비우면(↻) 종전대로 공통 값(직송비/박스 · DC 비율). 센터배송은 센터마다 갈라지는 칸이라 대상 아님. */
  var lgMan = lgFeeMan(c);
  if(lgMan) P=n(c.lgFee);
  var Q=O-P, R=Q-I, S=I?(Q/I-1):0;
  var t=n(c.target)/100;
  var need= lgMan ? (G? (I*(1+t)+P)/G : 0)
          : (_cs.mode!=='parcel'? (G&&eff<100? I*(1+t)/(G*(1-eff/100)) : 0) : (G? (I*(1+t)+n(_cs.fee))/G : 0));
  /* 센터별 세부 (2026-09-28) — 센터배송일 때만. 위 P·Q·R·S 와 같은 식에 그 센터 비율만 넣는다(기준 센터 값은 위 P 와 똑같이 나온다) */
  var cents=null;
  if(_cs.mode==='center') cents=csCents().map(function(cc){
    var p=O*n(cc.rate)/100, q=O-p, r=q-I;
    return { nm:cc.nm, rate:n(cc.rate), P:p, Q:q, R:r, S:I?(q/I-1):0 };
  });
  return { store:store, H:H, I:I, O:O, P:P, Q:Q, R:R, S:S, need:need, buyTotal:E*Q0, cents:cents, exCost:exCost, exPer:exPer };
}
/* 견적서에 서브 줄로 붙는 품명비 = 별도 청구 + ★원가 포함도 (2026-09-18 「원가 포함이어서 견적서에는 표시되게 — 별도 청구처럼」).
   단, 원가 포함은 금액이 이미 판매적용단가에 녹아 있으므로 저장 줄의 단가·금액은 0(이중 청구 방지) — 근거 숫자는 비고에 적는다. */
/* ★★[확정 2026-09-20 「수정 시 동판비·목형비 있으면 원가계산에 있지만 품목처럼 보이게 — 견적서 목록에서도」]
   값이 들어 있는 품명비는 **갈래와 상관없이** 그 품목 밑 ↳ 줄로 보이고 저장 명세에도 들어간다(= 견적서 목록·인쇄에서도 품목처럼 보인다).
   금액은 갈래대로 : 별도 청구 = 단가·금액 그대로(합계에 더함) · 원가 포함 = 단가·금액 0(단가에 녹아 있어 이중 청구 방지) · 적용 안 함 = 단가·금액 0(표시만).
   ⚠2026-09-18 「원가 포함도 표시되게」 → 09-20 「표시 제거」 → 09-20 이 규칙. 다시 바꾸자는 얘기가 나오면 이 왕복부터 확인할 것. */
function subsOf(l){ return (l.calc&&l.calc.extras||[]).filter(function(x){ return (x.nm||'').trim() && (x.use==='sub' || n(x.qty)>0 || n(x.price)>0); }); }   /* ⚠[원복 2026-09-20 「별도가 아니고 원가계산 시 보이는 내용 보이면 됨」] — 값이 있는 것만 ↳ 줄로(빈 두 줄을 늘 달던 판 폐기) */
/* ★마진계산이 붙은 줄은 Box 1 · 수량 = 박스 입수량 (2026-09-17 확정) */
function calcLineSync(l){ if(l.calc && n(l.calc.box)>0){ l.boxQty=1; l.qty=n(l.calc.box); return true; } return false; }
/* ★엑셀형 한 표에서는 계산 칸이 <처음부터 다 펼쳐져> 있다 (2026-11-13 사용자 「원가계산을 눌러야 하는데 엑셀로 한 줄에 하니까 기존 다 있게」) —
   한 줄 표라 접어 둘 까닭이 없고, 불러올 때마다 줄마다 🧮 를 눌러야 값이 보였다. 엑셀형의 🧮 는 <그 줄만 잠깐 접기>(xFold — 화면 전용, 저장 안 됨)로 쓴다.
   기존 보기(품목마다 계산 표)는 종전대로 open 으로 여닫는다. */
function xOpen(l){ return !!(l && l.calc && !l.calc.xFold); }
function calcToggle(i){ var l=_lines[i]; if(!l) return; if(!l.calc){ l.calc=newCalc(); } else if(xMode()){ l.calc.xFold=!l.calc.xFold; } else l.calc.open=!l.calc.open; calcLineSync(l); renderLines(); }
function calcDrop(i){ var l=_lines[i]; if(!l) return; _confirmBox({ msg:'이 줄의 원가·마진 계산을 뺄까요?<br><span style="font-size:12.5px;color:#3d4d5c">서브 줄(부대비)도 함께 빠집니다. 단가·수량은 지금 값 그대로 남습니다.</span>', icon:'🧮', okText:'빼기', onOk:function(){ l.calc=null; renderLines(); }, onCancel:function(){} }); }
function cset(i,k,v){ var l=_lines[i]; if(!l||!l.calc) return; l.calc[k]=v; if(k==='box'){ if(calcLineSync(l)){ var b=document.getElementById('bv'+i), q=document.getElementById('qv'+i); if(b) b.value='1'; if(q) q.value=fmt(l.qty); } } if(k==='moqQty') moqRmkSync(i); calcPaint(i); calc(); }
/* ★비고가 빈 줄은 MOQ 수량을 자동 기재 (2026-09-18 「비고 공란일 경우 MOQ 수량 표시」) — 빈 칸 또는 「MOQ n개」 꼴(=자동 기재분)일 때만 갈아 끼운다. 사람이 다르게 적은 비고는 안 덮는다.
   ★원천 = 🧮 계산의 MOQ수량, ★계산이 없는 줄은 <줄 수량> 폴백 (2026-09-18 「원가마진 안 찍고 MOQ 안 나온다」 — 계산 없이 쓰는 사용자도 견적 수량이 곧 최소 주문량).
   ⚠계산이 붙었는데 MOQ수량이 빈 줄은 수량으로 안 물러선다 — 그 줄의 수량은 박스 입수량(개당 계산 단위)이라 MOQ 가 아니다 */
function moqRmkSync(i){ var l=_lines[i]; if(!l) return;
  var q=l.calc? n(l.calc.moqQty) : n(l.qty);
  var auto=q?('MOQ '+fmt(q)+'개'):'', cur=(l.remark||'').trim();
  if(cur && !/^MOQ [\d,\.]+개$/.test(cur)) return;
  if(cur===auto) return;
  l.remark=auto; var e=document.getElementById('rv'+i); if(e) e.value=auto;
}
function cxset(i,j,k,v){ var l=_lines[i]; if(!l||!l.calc||!l.calc.extras[j]) return; l.calc.extras[j][k]=v; if(k==='use'){ renderLines(); return; }   /* 견적서 줄(↳)이 생겼다 사라지므로 다시 그린다 */ calcPaint(i); for(var vj=i+1; vj<_lines.length && _lines[vj].variant; vj++) if(_lines[vj].calc) calcPaint(vj);   /* MOQ 변형 줄도 윗줄 품명비를 따른다 (2026-11-11) */ subPaint(i); calc(); }
function subPaint(i){ var l=_lines[i]; if(!l) return; subsOf(l).forEach(function(x,k){
  var q=document.getElementById('sq'+i+'_'+k), p=document.getElementById('sp'+i+'_'+k), a=document.getElementById('sa'+i+'_'+k), amt=Math.round(n(x.qty)*n(x.price));
  if(q) q.textContent=n(x.qty)?fmt(x.qty):''; if(p) p.textContent=n(x.price)?fmt(x.price):''; if(a) a.textContent=amt?fmt(amt):''; }); }
function calcPaint(i){
  var l=_lines[i]; if(!l||!l.calc) return; var r=calcOf(l), c=l.calc;
  var set=function(id,txt,neg){ var e=document.getElementById(id); if(!e) return; e.textContent=txt; e.classList.toggle('neg', !!neg); };
  set('cF'+i, r.buyTotal?fmt(r.buyTotal):'');
  set('cH'+i, r.H?fmt(r.H,2):''); set('cI'+i, r.I?fmt(r.I):'');
  var he=document.getElementById('cH'+i); if(he){ he.title = r.exPer ? ('원가 포함 동판·목형 '+fmt(r.exCost)+' ÷ MOQ '+fmt(n(c.moqQty))+' = 개당 '+fmt(r.exPer,2)+' 포함'+(varInh(l)?' (윗줄 품명의 동판·목형 선택을 따릅니다)':'')) : (r.exCost&&!n(c.moqQty) ? '원가 포함 동판·목형 '+fmt(r.exCost)+' — MOQ수량을 넣으면 개당으로 나눠 더합니다' : ''); he.style.background = r.exPer ? '#fff3c4' : ''; }   /* 원가 포함이 들어간 칸은 옅은 노랑 (2026-11-11) */
  var ke=document.getElementById('cSt'+i); if(ke && !c.storeManual) ke.value=r.store?fmt(r.store,2):'';
  set('cO'+i, r.O?fmt(r.O):''); set('cP'+i, (r.O||r.P)?fmt(r.P):''); set('cQ'+i, r.O?fmt(r.Q):'');
  var pm=document.getElementById('cPm'+i); if(pm && document.activeElement!==pm && !lgFeeMan(c)) pm.value=(r.O||r.P)?fmt(r.P):'';
  set('cR'+i, (r.O||r.I)?fmt(r.R):'', r.R<0); set('cS'+i, (r.I&&r.O)?(fmt(r.S*100,2)+'%'):'', r.S<0);
  /* 센터별 세부 (2026-09-28) — 칸이 없으면(DC·직송·센터 하나) set 이 조용히 넘어간다 */
  if(r.cents) r.cents.forEach(function(cc,k){
    set('cP'+i+'_'+k, (r.O||cc.P)?fmt(cc.P):'');
    set('cQ'+i+'_'+k, r.O?fmt(cc.Q):'');
    set('cR'+i+'_'+k, (r.O||r.I)?fmt(cc.R):'', cc.R<0);
    set('cS'+i+'_'+k, (r.I&&r.O)?(fmt(cc.S*100,2)+'%'):'', cc.S<0);
  });
  set('cNeed'+i, (r.I&&n(c.target))?fmt(r.need,2):'');
  (c.extras||[]).forEach(function(x,j){ var amt=n(x.qty)*n(x.price); set('cxa'+i+'_'+j, amt?fmt(amt):''); });
}
function applyNeed(i){ var l=_lines[i]; if(!l||!l.calc) return; var r=calcOf(l); if(!r||!r.need){ _alertBox('목표 마진율과 구매·입수량을 먼저 넣으세요.',{icon:'⚠️'}); return; }
  l.unitPrice=Math.round(r.need*100)/100;
  var p=document.getElementById('pv'+i); if(p) p.value=fmt(l.unitPrice,2); var s=document.getElementById('cSell'+i); if(s) s.value=fmt(l.unitPrice,2);
  calcPaint(i); calc(); _toast('필요 판매단가를 판매적용단가(줄 단가)에 넣었습니다.'); }
function sellSet(i,v,from){ var l=_lines[i]; if(!l) return; l.unitPrice=n(v);
  var p=document.getElementById('pv'+i), s=document.getElementById('cSell'+i);
  if(from!=='grid'&&p) p.value=n(v)?fmt(l.unitPrice,2):''; if(from!=='calc'&&s) s.value=n(v)?fmt(l.unitPrice,2):'';
  if(l.calc) calcPaint(i); calc(); }
/* ⚙ 센터 비율·보관 설정 */
function cenOpen(){ cenRender(); document.getElementById('cenPop').classList.add('on'); }
function cenRender(){
  document.getElementById('cenBody').innerHTML=COST.centers.map(function(c,i){ return '<tr><td style="text-align:left"><input type="text" class="in" value="'+esc(c.nm)+'" style="width:180px" oninput="COST.centers['+i+'].nm=this.value"></td><td><input type="text" class="in num" style="width:80px;text-align:right" value="'+fmt(c.rate,1)+'" onfocus="this.select()" oninput="COST.centers['+i+'].rate=n(this.value)"></td><td><button class="btn lnk" onclick="COST.centers.splice('+i+',1); cenRender()">✕</button></td></tr>'; }).join('');
  document.getElementById('storeFee').value=fmt(COST.storeFee); document.getElementById('storePlt').value=fmt(COST.storePlt); document.getElementById('storeMon').value=fmt(COST.storeMon);
  document.getElementById('dcRate').value=fmt(n(COST.dcRate),1);
}
function cenAdd(){ COST.centers.push({nm:'',rate:0}); cenRender(); }
function cenSave(){
  COST.storeFee=n(gv('storeFee')); COST.storePlt=n(gv('storePlt')); COST.storeMon=n(gv('storeMon')); COST.dcRate=n(gv('dcRate'));
  COST.centers=COST.centers.filter(function(c){ return (c.nm||'').trim(); });
  post('/user/compSetPatch.do',{ key:'cost', val:{ centers:COST.centers, storeFee:COST.storeFee, storePlt:COST.storePlt, storeMon:COST.storeMon, dcRate:COST.dcRate } },true)
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); }); })
    .then(function(){ if(window.konetSet) konetSet.cost={ centers:COST.centers, storeFee:COST.storeFee, storePlt:COST.storePlt, storeMon:COST.storeMon, dcRate:COST.dcRate }; csBarPaint(); renderLines(); document.getElementById('cenPop').classList.remove('on'); ok('센터 비율·보관 기본값을 회사 설정에 저장했습니다.'); })
    .catch(function(e){ err('저장 실패 — '+esc(e.message)); });
}

/* ── 줄 ── */
function blank(){ return { makerNm:'', prodNm:'', spec:'', boxQty:1, qty:0, unit:'ea', unitPrice:0, unitPrice2:0, remark:'', calc:feeCalc(), _org:'N' }; }   /* _org = No 칸 꼬리표(N 신규 · A 추가 · C 복사) — 화면 표시뿐, 저장 안 함(payload 는 칸을 골라 보낸다) */
function feeCalc(){ var c=newCalc(); c.open=false; return c; }   /* 품명비 칸만 있는 자료 — 계산 표는 안 펼친다 */
function ensureFee(l){ if(l && !l.calc) l.calc=feeCalc(); return l; }   /* 옛 견적서에서 불러온 줄에도 품명비 칸을 달아 준다 */
/* 품명비 줄 닫기·열기 — 기본은 닫힘(feeOpen 없음). 불러올 때만 값이 있으면 연다(loadDoc) */
function feeToggle(i){ var l=_lines[i]; if(!l) return; ensureFee(l); l.calc.feeOpen=!l.calc.feeOpen; renderLines(); }
/* 동판·목형 줄 모두 접기·펼치기 (2026-11-05 「동판,목형 접기 기능」) — 하나라도 열려 있으면 모두 접고, 다 닫혀 있으면 모두 편다. 상태는 저장돼 다시 열 때 그대로 */
function feeFoldAll(){ var anyOpen=_lines.some(function(l){ return l.calc&&l.calc.feeOpen; }); _lines.forEach(function(l){ ensureFee(l); l.calc.feeOpen=!anyOpen; }); renderLines(); }
function feeFoldBtnPaint(){ var b=document.getElementById('feeFoldBtn'); if(!b) return; var anyOpen=_lines.some(function(l){ return l.calc&&l.calc.feeOpen; }); b.innerHTML=anyOpen?'▸ 동판·목형 모두 접기':'▾ 동판·목형 모두 펼치기'; }
/* 배송 단가 메모 (2026-11-05 「배송단가에 대하여 메모 저장 기능 및 팁으로 보여주기」) — 단가의 근거(어느 업체 견적·조건)를 적어 두고 말풍선으로 본다. 견적서와 함께 저장 */
function buyMemoEdit(i){ var l=_lines[i]; if(!l||!l.calc) return;
  var cur=String(l.calc.buyMemo||'');
  _confirmBox({ icon:'📝', okText:'저장',
    msg:'<b>배송 단가 메모</b> — '+esc(l.prodNm||('품목 '+(i+1)))+'<br><span style="font-size:12.5px;color:#5b6b7c">단가의 근거(업체·조건·날짜)를 적어 두면 단가 칸에 말풍선으로 보입니다. 비우고 저장하면 지워집니다.</span>'
      +'<textarea id="buyMemoTa" rows="4" style="width:100%;margin-top:8px;font-size:13px;box-sizing:border-box">'+esc(cur)+'</textarea>',
    onOk:function(){ var ta=document.getElementById('buyMemoTa'); l.calc.buyMemo=ta?ta.value.trim():cur; renderLines(); if(window._toast) _toast(l.calc.buyMemo?'📝 메모 저장 — 견적서를 저장해야 남습니다':'메모를 지웠습니다','ok'); } });
  setTimeout(function(){ var ta=document.getElementById('buyMemoTa'); if(ta){ ta.focus(); ta.selectionStart=ta.value.length; } }, 50);
}
/* 닫혔을 때 한 줄 요약 — 값 든 칸만 「동판비 2 × 100,000 (원가 포함)」 */
function feeSum(c){ var a=(c&&c.extras||[]).filter(function(x){ return n(x.qty)>0||n(x.price)>0||(x.use&&x.use!=='off'); }).map(function(x){
    var u=x.use==='cost'?'원가 포함':(x.use==='sub'?'별도 청구':'적용 안 함');
    return esc(x.nm||'품명비')+' '+(n(x.qty)?fmt(x.qty):'0')+' × '+(n(x.price)?fmt(x.price):'0')+' ('+u+')'; });
  return a.length? a.join(' · ') : '동판비·목형비 — 닫힘 (눌러서 열기)'; }
function addLine(){ var l=blank(); l._org='A'; _lines.push(l); renderLines(); focusLast(); }
/* ★[⧉ 품목 복사] (2026-12-10 사용자 캡처 「품목추가 말고 품목복사기능이고」) — [＋ 품목 추가]는 빈 줄이라 비슷한 품목을 또 적을 때 처음부터 다시 넣어야 했다.
   · 복사 단위 = 품목 한 벌 : 품명 줄 + 그 밑 MOQ 변형 줄(↳) 전부. 줄 자료를 통째로(값·calc — 원가계산·동판·목형·배송 단가 메모·수식 fx·상품코드) 깊은 복사해 <그 품목 바로 밑>에 끼운다.
   · 어느 품목인가 = 마지막으로 누른(커서가 있던) 줄(_curLine — 아래 lbody focusin·mousedown 이 기억). ↳ 줄·동판·목형 줄을 눌렀어도 그 품목 전체. 누른 줄이 없으면 맨 아래 품목.
   · 되돌리기 = 새 줄의 ✕ (뺀 줄 되살리기와 같은 길). 저장·인쇄에는 손으로 적은 줄과 똑같은 자료다 */
var _curLine=-1;
/* ★No 칸 표시 (2026-12-10 사용자 캡처 「어느것을 복사할지 신규인지 복사인지 추가 인 지구분 맨앞에 표시」)
   ① 복사 대상 — copyTgt() = [⧉ 품목 복사]가 복사할 품목의 품명 줄 번호(누른 줄의 품목 · 누른 줄이 없으면 맨 아래 품목). copyItem 과 표시(curPaint)가 같은 함수를 봐야 «표시한 것»과 «복사되는 것»이 어긋나지 않는다.
      curPaint() 는 다시 그리지 않고 No 칸의 class 만 바꾼다(td.cpT = 그 품목의 모든 줄 · td.cpM = 품명 줄) — 줄을 누를 때마다(아래 lbody 듣개)·renderLinesX 끝에서 부른다.
   ② 꼬리표 — 줄의 _org : N 신규(blank() — 새 견적서 첫 줄 · 자동연계가 만든 줄) · A 추가([＋ 품목 추가]) · C 복사([⧉ 품목 복사]). 불러온(저장돼 있던) 줄은 값이 없어 꼬리표도 없다.
      저장하면 지운다(orgClear) — «아직 저장 안 된, 이번에 만든 줄» 표시다. ↳ 줄에는 안 붙인다(↳ 가 이미 그 자리). */
var ORG_NM={ N:'신규', A:'추가', C:'복사' };
function orgChip(l){ var k=l&&l._org; if(!ORG_NM[k]) return '';
  var tip=(k==='C' ? '[⧉ 품목 복사]로 넣은 줄'+(l._orgFrom?' — 「'+l._orgFrom+'」 복사':'') : k==='A' ? '[＋ 품목 추가]로 넣은 줄' : '새로 만든 줄')+' · 아직 저장 전(저장하면 표시가 사라집니다)';
  return '<span class="org org'+k+'" data-t="'+ORG_NM[k]+'" title="'+esc(tip)+'"></span>'; }
function orgClear(){ _lines.forEach(function(l){ delete l._org; delete l._orgFrom; }); var a=document.querySelectorAll('#lbody .org'); for(var i=0;i<a.length;i++) a[i].parentNode.removeChild(a[i]); }
function copyTgt(){ if(!_lines.length) return -1; var p=(_curLine>=0 && _curLine<_lines.length) ? _curLine : _lines.length-1; while(p>0 && _lines[p].variant) p--; return p; }
function curPaint(){ var tb=document.getElementById('lbody'); if(!tb) return;
  var p=copyTgt(), e=p+1; while(p>=0 && e<_lines.length && _lines[e].variant) e++;
  var li=-1; for(var tr=tb.firstElementChild; tr; tr=tr.nextElementSibling){ var m=tr.classList.contains('mainln'); if(m) li++;
    var td=tr.cells[0]; if(!td || !td.classList.contains('fz')) continue; var on=(p>=0 && li>=p && li<e);
    td.classList.toggle('cpT', on); td.classList.toggle('cpM', on && m && li===p);
    if(m && li===p) td.title='[⧉ 품목 복사]를 누르면 이 품목이 복사됩니다 — 다른 품목을 복사하려면 그 품목 줄을 누르세요'; else if(m && td.title) td.removeAttribute('title'); }
}
function copyItem(){
  if(!_lines.length) return;
  var p=copyTgt();
  var e=p+1; while(e<_lines.length && _lines[e].variant) e++;
  var src=_lines.slice(p,e);
  if(!src.some(function(l){ return (l.prodNm||'').trim() || n(l.qty) || n(l.unitPrice) || (l.calc && (calcHasVal(l.calc) || calcHasFee(l.calc))); })){
    _alertBox('복사할 내용이 없습니다.<br>품명이나 값을 적은 품목 줄을 먼저 한 번 누른 뒤 다시 눌러 주세요.',{icon:'⚠️'}); return; }
  var cp=JSON.parse(JSON.stringify(src)), no=0, k;
  cp.forEach(function(l){ l._org='C'; l._orgFrom=String(src[0].prodNm||''); });
  for(k=0;k<=p;k++) if(!_lines[k].variant) no++;
  Array.prototype.splice.apply(_lines, [e,0].concat(cp));
  _curLine=e; renderLines();
  var rows=document.getElementById('lbody').querySelectorAll('tr.mainln'), el=rows[e] && rows[e].querySelector('.nm');
  if(el){ el.focus(); try{ el.select(); }catch(x){} }
  if(window._toast) _toast('⧉ '+no+'번 품목'+(src[0].prodNm?' 「'+src[0].prodNm+'」':'')+' 복사 — 바로 밑에 넣었습니다'+(cp.length>1?' (MOQ 줄 '+(cp.length-1)+'개 포함)':'')+'. 품명·수량을 고치세요.','ok');
}
/* [원복 2026-09-18] 품목 추가 단추를 품명비 줄 맨 앞으로 옮겼다가(「1번 두 개를 2번 앞으로」) 곧바로 「지금 작업 원복」 — 카드 머리(오른쪽 위)가 자리다. 다시 옮기자는 얘기가 나오면 이 이력 확인 */
/* ➕ 품목 추가 = 품명 + 마진계산 + 품명비 세트 한 벌 (2026-09-17 「이 내용을 품목 추가 버튼으로 계속 작성」).
   비어 있는 계산 없는 줄이 하나뿐이면(첫 화면) 새 줄을 만들지 않고 그 줄에 세트를 붙인다 — 빈 줄이 위에 남지 않게 */
function addCalcLine(){
  var l=_lines.length===1 && !_lines[0].calc && !(_lines[0].prodNm||'').trim() && !n(_lines[0].qty) ? _lines[0] : null;
  if(!l){ l=blank(); _lines.push(l); }
  l.calc=newCalc(); renderLines(); focusLast();
}
/* ★MOQ 변형 줄 (2026-11-11 담당자 요청 「1번 품목(아백쉐리 성탄절U봉투)의 MOQ 를 50,000·100,000·200,000 으로 요구 — 품목 추가 말고 MOQ 50,000 아래에 작성」)
   같은 품명을 <잠근 채> 바로 밑에 줄을 하나 더 두고 MOQ수량·구매단가만 다르게 계산한다(계산 칸은 윗줄 것을 복사해 시작). 품명비(동판·목형) <입력 칸>은 품명에 한 번이면 되므로 변형 줄엔 없다 — ★대신 계산은 윗줄 선택을 따른다(feeSrcOf : 원가 포함이면 금액 ÷ 그 줄 MOQ).
   저장은 보통 줄과 같되 calcs[].variant=true 로 표시하고, 품목 줄 차례 = 품명 줄 → 그 MOQ 변형 줄들 → 품명비 서브 줄(payload) → 인쇄·엑셀이 같은 품명을 세로로 합친다(순번 하나).
   품명을 고치거나 🔍 로 다시 고르면 변형 줄도 따라간다(varSync). 윗줄을 지우면 첫 변형 줄이 품명 줄이 된다(delLine). */
function addVariant(i){
  var l=_lines[i]; if(!l) return; var p=i; while(p>0 && _lines[p].variant) p--;
  var src=_lines[p], j=p+1; while(j<_lines.length && _lines[j].variant) j++;
  var v=blank(); v.variant=true; v.makerNm=src.makerNm||''; v.prodNm=src.prodNm; v.prodCd=src.prodCd||''; v.spec=l.spec; v.unit=src.unit; v.boxQty=src.boxQty; v.qty=src.qty; v.unitPrice=src.unitPrice; v.unitPrice2=src.unitPrice2;
  var c=l.calc? JSON.parse(JSON.stringify(l.calc)) : newCalc(); c.extras=(function(e){ return JSON.parse(JSON.stringify(e.length? e : newCalc().extras)); })(feeSrcOf(l)); c.feeOpen=!!(src.calc&&src.calc.feeOpen) || calcHasFee({extras:c.extras}); c.open=true; c.buyMemo='';   /* ★동판·목형 줄도 같이 (2026-11-13 「MOQ 추가 시 동판·목형 같이 생기게」) — 윗줄 값을 복사해 시작, 이 줄에서 따로 고칠 수 있다 */ v.calc=normCalc(c); v.calc.open=true;
  _lines.splice(j,0,v); renderLines();
  if(window._toast) _toast('같은 품명의 MOQ 줄을 밑에 추가했습니다(동판·목형 줄 포함) — MOQ수량·구매단가를 넣으세요. 견적서에는 품명이 하나로 합쳐 나갑니다.','ok');
}
function varSync(i){ var p=_lines[i]; if(!p||p.variant) return; for(var j=i+1;j<_lines.length&&_lines[j].variant;j++){ _lines[j].prodNm=p.prodNm; _lines[j].prodCd=p.prodCd||''; _lines[j].makerNm=p.makerNm||''; } }
/* ★뺀 줄 되살리기 (2026-11-13 사용자 「제거했다가 복구 기능이 없음」) — ✕ 는 묻지 않고 바로 빼므로 잘못 누르면 그 줄의 품명·규격·원가계산·동판·목형이 통째로 사라졌다.
   뺀 줄을 차례로 기억해 두고(_delUndo, 최근 30줄) [↩ 뺀 줄 되살리기] 가 <마지막에 뺀 줄부터> 원래 자리에 되돌린다(값·계산·MOQ 변형 표시 그대로).
   · 품명 줄을 빼서 바로 밑 ↳ 줄이 품명 줄로 올라갔던 경우 — 되살리면 그 줄을 다시 ↳ 로 돌린다(promoted).
   · 기억은 이 화면을 여는 동안만 — 다른 견적서를 불러오거나 새 견적서를 시작하면 비운다(undoReset). 저장에는 아무 영향이 없다. */
var _delUndo=[];
function undoBtnPaint(){ var b=document.getElementById('undoBtn'); if(!b) return; b.style.display=_delUndo.length?'':'none'; b.textContent='↩ 뺀 줄 되살리기'+(_delUndo.length>1?' ('+_delUndo.length+')':''); }
function undoReset(){ _delUndo=[]; _curLine=-1; undoBtnPaint(); }   /* _curLine = [⧉ 품목 복사]가 볼 줄 — 다른 견적서면 비운다 */
function undoLine(){ var u=_delUndo.pop(); if(!u){ undoBtnPaint(); return; }
  var i=Math.min(u.i, _lines.length);
  if(u.promoted && _lines[i]) _lines[i].variant=true;                       /* 올라갔던 ↳ 줄을 다시 변형 줄로 */
  if(u.l.variant && !(i>0 && _lines[i-1])) u.l.variant=false;               /* 윗줄이 없어졌으면 품명 줄로 */
  _lines.splice(i,0,u.l);
  /* 줄이 하나도 없어 자동으로 생겼던 빈 줄은 치운다 */
  if(u.wasLast){ for(var k=_lines.length-1;k>=0;k--){ var x=_lines[k]; if(x!==u.l && !(x.prodNm||'').trim() && !n(x.qty) && !n(x.unitPrice) && !(x.calc&&(calcHasVal(x.calc)||calcHasFee(x.calc)))){ _lines.splice(k,1); break; } } }
  renderLines(); undoBtnPaint();
  if(window._toast) _toast('↩ 뺀 줄을 되살렸습니다'+(u.l.prodNm?' — '+u.l.prodNm:''),'ok'); }
function delLine(i){ var l=_lines[i]; if(!l) return; var promoted=false, wasLast=(_lines.length===1);
  _lines.splice(i,1); if(l&&!l.variant&&_lines[i]&&_lines[i].variant){ _lines[i].variant=false; promoted=true; }
  _delUndo.push({ i:i, l:l, promoted:promoted, wasLast:wasLast }); if(_delUndo.length>30) _delUndo.shift(); _curLine=-1;
  renderLines(); undoBtnPaint();
  /* (삭제 2026-11-18 사용자 「삭제표시하면 되돌린다는 메세지 제거」) 종전엔 「줄을 뺐습니다 — … · 잘못 뺐으면 위 [↩ 뺀 줄 되살리기]」 알림이 떴다. 알림만 뺐다 — 되살리기 단추·기능은 그대로 */ }
function focusLast(){ var tb=document.getElementById('lbody'); var last=tb.querySelectorAll('tr.mainln'); var el=last[last.length-1]&&last[last.length-1].querySelector('.nm'); if(el) el.focus(); }
/* ══ 엑셀형 한 표 (2026-11-13 사용자 「엑셀시트 251216(아임도넛 9종)처럼 입력 및 표기 좋게 — 입력 내용은 그대로」) ══
   표본 엑셀 = 머리글 한 벌(수량·단가·금액 | 수량 | 구단·계·운송비·보관비·소분비·박스비 | 판매·계·마진율 | 물류비 | 실 판매금액 | 실 마진금액 | 실 마진율) 아래
   품목마다 [품목 줄 · 목형비 줄 …] 이 이어지는 한 장의 표. 종전 화면은 품목마다 계산 표(머리글 2줄 포함)가 따로 붙어 품목이 늘면 머리글이 되풀이됐다.
   · 입력 칸·계산식·저장은 종전과 똑같다 — 같은 id(pv/bv/qv/rv · cF/cH/cI/cSt/cO/cPm/cP/cQ/cR/cS/cNeed/cxa)·같은 핸들러(cset/sellSet/lgFeeSet/cxset) 라 calcPaint·calc 가 그대로 돈다.
   · 품목 한 줄 = [No·단추·제조사·품명·규격] [견적서 줄 : Box·수량·단위·단가·금액(·둘째 단가)] [배송 : MOQ수량·단가·금액] [박스 입수량] [구매 : 구단·계·운송·보관·소분·박스]
                 [타겟 금액] [목표 마진율] [판매 : 판매적용단가·계] [물류비] [실 판매금액] [실 마진금액] [실 마진율] [필요 판매단가] [비고]  — 센터배송이면 네 묶음이 센터 수만큼 갈라진다(종전과 같음)
   · 🧮 를 안 누른 줄(계산 접힘)은 계산 칸 자리를 한 칸으로 합쳐 「🧮 원가·마진 칸 열기」 안내만 — 누르면 그 줄에 칸이 펼쳐진다(자료는 종전대로 l.calc.open)
   · 동판·목형 줄 = 엑셀의 목형비 줄처럼 품목 밑에 한 줄씩 : 이름 = 규격 칸 · 수량 = MOQ수량 칸 · 단가 = 단가 칸 · 금액 = 금액 칸 · 갈래 = 구단 칸부터. 닫히면 한 줄 요약(종전과 같음)
   · 왼쪽 4칸(No·단추·제조사·품명)은 엑셀 틀 고정처럼 가로 스크롤에도 남는다(.fz) · 머리글 2줄은 위에 붙는다(sticky) — 자리는 xFit 가 그릴 때마다 잰다
   · [📋 기존 보기] 로 종전 배치(품목마다 계산 표)와 오간다 — localStorage konetQuoteGrid('old' 면 종전). 기본 = 엑셀형 */
/* ★[기존 보기] 단추 제거 (2026-11-13 사용자 「2번 기존보기 제외」) — 엑셀형 한 표만 쓴다. 누가 「기존 보기」로 바꿔 둔 PC(localStorage konetQuoteGrid='old')도 엑셀형으로 뜨게 늘 true.
   종전 배치 코드(renderLines 아랫부분·calcRowHtml·feeHtml)는 남겨 두었다 — 되살리려면 이 함수를 종전(localStorage 판정)으로 돌리고 #csBar 에 xBtn 단추를 다시 넣으면 된다. */
function xMode(){ return true; }
function xToggle(){ var v=!xMode(); try{ localStorage.setItem('konetQuoteGrid', v?'x':'old'); }catch(e){} renderLines(); if(window._toast) _toast(v?'📑 엑셀형 한 표로 봅니다':'📋 기존 배치(품목마다 계산 표)로 봅니다'); }
function xBtnPaint(){ var b=document.getElementById('xBtn'); if(!b) return; var x=xMode(); b.textContent=x?'📋 기존 보기':'📑 엑셀형 한 표';
  b.title=x?'품목마다 계산 표가 따로 붙는 종전 배치로 봅니다':'머리글 한 벌 아래 품목이 한 줄씩 이어지는 엑셀형 한 표로 봅니다 (표본 엑셀 251216 아임도넛 9종)'; }
function xCi(i,k,val,d,w,extra){ return '<input type="text" class="ci" style="width:'+(w||64)+'px" value="'+(n(val)?fmt(val,d||0):'')+'" onfocus="this.select()" oninput="cset('+i+',\''+k+'\', n(this.value))"'+(extra||'')+'>'; }
function xCalcCols(cs){ var K=cs?cs.length:1; return 3+1+6+2+2+4*K+1; }   /* 배송3 + 입수 + 구매6 + 타겟·목표 + 판매2 + 물류·실판매·실마진·실마진율(×센터) + 필요단가 */
/* ══ 품명·규격 칸 폭 조절 (2026-11-17 사용자 「품명 규격 헤더 확대 기능 · 조정할 수 있게」) ══
   머리글 오른쪽 가장자리의 손잡이(.colgrip)를 잡고 끌면 그 칸 폭이 바뀐다(80~700px). 두 번 누르면 기본 폭(품명 180 · 규격 160).
   폭은 이 PC 브라우저에 기억한다(localStorage konetQuoteColW) — 견적서 내용이 아니라 화면 보기 설정이다.
   머리글은 renderLines 때마다 다시 그려지므로 손잡이는 document 위임으로 받는다. 품명은 틀 고정(.fz) 칸이라 폭이 바뀌면 xFit 를 다시 돈다. */
var COLW_DEF={ nm:180, spec:160 }, _colW=(function(){ var o={ nm:COLW_DEF.nm, spec:COLW_DEF.spec };
  try{ var s=JSON.parse(localStorage.getItem('konetQuoteColW')||'{}'); ['nm','spec'].forEach(function(k){ var v=+s[k]; if(v>=80&&v<=700) o[k]=Math.round(v); }); }catch(e){} return o; })();
function colWSave(){ try{ localStorage.setItem('konetQuoteColW', JSON.stringify(_colW)); }catch(e){} }
function colWApply(k){ var th=document.querySelector('#lhead th[data-colw="'+k+'"]'); if(th){ th.style.width=_colW[k]+'px'; th.style.minWidth=_colW[k]+'px'; } }
(function(){
  var st=null;
  document.addEventListener('mousedown', function(e){
    var g=e.target&&e.target.closest?e.target.closest('.colgrip'):null; if(!g||e.button!==0) return;
    var k=g.getAttribute('data-k'); st={ k:k, x:e.clientX, w:_colW[k] }; document.body.classList.add('colrsz'); e.preventDefault(); e.stopPropagation();
  }, true);
  document.addEventListener('mousemove', function(e){
    if(!st) return; _colW[st.k]=Math.max(80, Math.min(700, Math.round(st.w+e.clientX-st.x))); colWApply(st.k);
  });
  document.addEventListener('mouseup', function(){
    if(!st) return; st=null; document.body.classList.remove('colrsz'); colWSave(); try{ xFit(); }catch(e){}
  });
  document.addEventListener('dblclick', function(e){
    var g=e.target&&e.target.closest?e.target.closest('.colgrip'):null; if(!g) return;
    var k=g.getAttribute('data-k'); _colW[k]=COLW_DEF[k]; colWApply(k); colWSave(); try{ xFit(); }catch(er){}
    if(window._toast) _toast('↔ '+(k==='nm'?'품명':'규격')+' 칸을 기본 폭으로 되돌렸습니다');
  });
})();
function xHead(){
  var h2=use2(), cs=csSplit()? csCents() : null, K=cs?cs.length:1;
  var rs=function(t,w,cls,tip){ return '<th rowspan="2"'+(cls?' class="'+cls+'"':'')+(w?' style="width:'+w+'px"':'')+(tip?' title="'+tip+'"':'')+'>'+t+'</th>'; };
  /* 폭을 끌어 바꾸는 칸 — 오른쪽 가장자리 손잡이 */
  var rz=function(t,k,cls){ return '<th rowspan="2" data-colw="'+k+'" class="rsz'+(cls?' '+cls:'')+'" style="width:'+_colW[k]+'px;min-width:'+_colW[k]+'px">'+t
    +'<span class="colgrip" data-k="'+k+'" title="잡고 끌면 '+t+' 칸 폭을 조절합니다 · 두 번 누르면 기본 폭"></span></th>'; };
  return '<tr>'
   + rs('No',44,'fz','⧉ = [⧉ 품목 복사]를 누르면 복사될 품목(줄을 누르면 바뀝니다) · 신규·추가·복사 = 이번에 만든 줄(저장하면 사라집니다)') + rs('',74,'fz','✕ 줄 빼기 · 아랫줄 = 동판·목형 열기/닫기') + rs('제조사',92,'fz','제조사 — 🔍 상품으로 고르면 상품마스터의 제조사가 들어옵니다') + rz('품명','nm','fz') + rz('규격','spec')
   + '<th class="g1" colspan="3">배송</th>'
   + '<th class="gq" colspan="'+(h2?7:5)+'">견적서 줄 <span class="dim2" title="수량·단가·금액이 견적서에 찍힙니다'+(h2?' · 둘째 단가 포함':'')+'">— 인쇄되는 칸</span></th>'
   + rs('박스<br>입수량',0,'g2','마진계산 줄은 Box 1 · 견적 수량 = 이 값(자동)')
   + '<th class="g1" colspan="6">구매</th>'
   + rs('타겟<br>금액',0,'g7','확인용 메모 칸 — 다른 값과 아무 연관 없이 저장만 됩니다')
   + rs('목표<br>마진율(%)',0,'g7','목표 마진율 — 넣으면 「필요 판매단가」가 나오고, 옆 [→] 으로 판매적용단가에 넣습니다')
   + '<th class="g1" colspan="2">판매</th>'
   + (cs? '<th class="g4" colspan="'+K+'">물류비</th><th class="g1" colspan="'+K+'">실 판매금액</th><th class="g1" colspan="'+K+'">실 마진금액</th><th class="g6" colspan="'+K+'">실 마진율</th>'
        : rs('물류비',0,'g4')+rs('실 판매금액',0,'g1')+rs('실 마진금액',0,'g1')+rs('실 마진율',0,'g6'))
   + rs('필요<br>판매단가',0,'g7')
   + rs(h2?'비고 (MOQ)':'비고',120)
   + '</tr><tr>'
   + '<th>MOQ수량</th><th>단가</th><th>금액</th>'
   + '<th class="gq">Box</th><th class="gq">수량</th><th class="gq">단위</th><th class="gq">'+(h2?esc(gv('p1')||'단가1')+' ':'')+'단가</th><th class="gq">금액</th>'
   + (h2?'<th class="gq">'+esc(gv('p2')||'단가2')+' 단가</th><th class="gq">금액</th>':'')
   + '<th title="개당 구매 = 단가 + 운송 + 보관 + 소분 + 박스 + 원가 포함 품명비/개">구단<span class="dim2">(계산)</span></th><th title="구매 계 = 구단(계산) × 입수">계</th><th>운송</th><th>보관</th><th>소분</th><th>박스</th>'
   + '<th style="color:#0f6b5e" title="= 견적서 줄의 단가(같은 값)">판매적용단가</th><th title="판매 계 = 판매적용단가 × 입수">계</th>'
   + (cs? cenHead(cs,'물류비')+cenHead(cs,'실 판매금액')+cenHead(cs,'실 마진금액')+cenHead(cs,'실 마진율') : '')
   + '</tr>';
}
/* 품목 한 줄 — 앞 4칸은 종전 renderLines 의 것과 같은 입력·핸들러 */
function xRow(l,i,no,cs){
  var h2=use2(), c=l.calc, open=xOpen(l);   /* 엑셀형 = 늘 펼침(🧮 로 접은 줄만 닫힘) */
  var amt=Math.round(n(l.qty)*n(l.unitPrice)), amt2=Math.round(n(l.qty)*n(l.unitPrice2));
  var lock=!!(c&&n(c.box)>0), lockTip=' title="마진계산 연결 줄 — Box 1 · 수량 = 박스 입수량(자동)" readonly';
  var hasC=!!(c&&calcHasVal(c)), hasF=!!(c&&calcHasFee(c));
  var h='<tr class="mainln'+(l.variant?' varln':'')+'">'
   +'<td class="fz">'+(l.variant?'<span title="위 품명의 MOQ 변형 줄 — 품명은 윗줄과 같고 MOQ수량·단가만 다릅니다" style="color:#0f6b5e;font-weight:800">↳</span>':no+orgChip(l))+'</td>'
   /* [삭제 2026-11-13 사용자 「1번은 기존 펼치기 제거」] 줄 앞 🧮(원가·마진 칸 펼치기/접기) 단추 — 엑셀형은 칸이 늘 펼쳐져 있어 쓸 일이 없다. ✕(줄 빼기)만 남긴다 */
   +'<td class="fz"><button class="btn lnk" title="이 줄 빼기" onclick="delLine('+i+')">✕</button></td>'
   +'<td class="fz"><input type="text" value="'+esc(l.makerNm||'')+'" placeholder="제조사" style="text-align:center"'+(l.variant?' readonly class="lock" title="윗줄(품명 줄)과 같습니다"':' oninput="_lines['+i+'].makerNm=this.value; varSync('+i+')" title="제조사 — 비워도 됩니다"')+'></td>'
   +(l.variant
     ? '<td class="fz"><div style="display:flex;gap:4px"><input type="text" class="nm lock" value="'+esc(l.prodNm)+'" readonly title="MOQ 변형 줄 — 품명은 윗줄과 같습니다(윗줄에서 고치세요)"></div>'
     : '<td class="fz"><div style="display:flex;gap:4px"><input type="text" class="nm" value="'+esc(l.prodNm)+'" placeholder="품명" oninput="_lines['+i+'].prodNm=this.value; varSync('+i+')"><button class="btn lnk" style="height:27px" onclick="prodOpen('+i+')" title="우리 상품에서 고르기">🔍</button></div>')
     +(l.prodCd?'<div style="text-align:left;font-size:11px;color:#0f6b5e;font-weight:700;margin-top:1px" title="🔍 로 고른 우리 상품코드">상품코드 '+esc(l.prodCd)+' <a href="javascript:void(0)" style="color:#8a98a8;font-weight:400;text-decoration:none" onclick="_lines['+i+'].prodCd=\'\'; renderLines()" title="상품코드 연결만 풀기(품명은 그대로)">✕</a></div>':'')+'</td>'
   +'<td><input type="text" value="'+esc(l.spec)+'" placeholder="규격 및 재질" oninput="_lines['+i+'].spec=this.value"></td>';
  /* 견적서 줄 — Box·수량·단위·단가·금액(·둘째 단가) : 종전 품목 줄의 칸 그대로(같은 id).
     ★자리 = 배송(MOQ수량·단가·금액) <뒤> (2026-11-13 사용자 「배송 부분을 규격 뒤로」 — 엑셀 표본도 규격 다음이 수량·단가·금액이다). 그래서 따로 떼어 q 에 담았다가 배송 3칸 뒤에 끼운다 */
  var q='<td><input type="text" class="num'+(lock?' lock':'')+'" style="width:46px" id="bv'+i+'" value="'+(n(l.boxQty)?fmt(l.boxQty):'')+'"'+(lock?lockTip:' oninput="_lines['+i+'].boxQty=n(this.value)"')+'></td>'
   +'<td><input type="text" class="num'+(lock?' lock':'')+'" style="width:68px" id="qv'+i+'" value="'+(n(l.qty)?fmt(l.qty):'')+'" placeholder="0"'+(lock?lockTip:' onfocus="this.select()" oninput="_lines['+i+'].qty=n(this.value); moqRmkSync('+i+'); calc()"')+'></td>'
   +'<td><input type="text" value="'+esc(l.unit)+'" style="text-align:center;width:40px" oninput="_lines['+i+'].unit=this.value"></td>'
   +'<td><input type="text" class="num" style="width:74px" id="pv'+i+'" value="'+(n(l.unitPrice)?fmt(l.unitPrice,2):'')+'" placeholder="0" onfocus="this.select()" oninput="sellSet('+i+', this.value, \'grid\')" title="'+(c?'= 판매적용단가(같은 값)':'')+'"></td>'
   +'<td class="amt" id="amt'+i+'">'+(amt?fmt(amt):'')+'</td>'
   +(h2?'<td><input type="text" class="num" style="width:74px" value="'+(n(l.unitPrice2)?fmt(l.unitPrice2,2):'')+'" placeholder="0" onfocus="this.select()" oninput="_lines['+i+'].unitPrice2=n(this.value); calc()"></td><td class="amt" id="amt2_'+i+'">'+(amt2?fmt(amt2):'')+'</td>':'');
  if(!open){
    h+='<td class="hint" colspan="3" onclick="calcToggle('+i+')" title="누르면 이 줄에 원가·마진 칸(배송·구매·판매·물류비·마진)이 펼쳐집니다">'+(hasC?'🧮 계산 있음 — 눌러서 펼치기':'🧮 원가·마진 칸 열기')+'</td>'
      + q + '<td class="hint" colspan="'+(xCalcCols(cs)-3)+'" onclick="calcToggle('+i+')"></td>';
  } else {
    h+='<td style="white-space:nowrap">'+xCi(i,'moqQty',c.moqQty,0,70)+' <button class="btn lnk xs" style="font-weight:800;color:#0f6b5e" onclick="addVariant('+i+')" title="같은 품명으로 MOQ수량만 다른 줄을 바로 밑에 추가 (예: 50,000 · 100,000 · 200,000) — 견적서에는 품명이 하나로 합쳐 나갑니다">＋MOQ</button></td>'
     +'<td style="white-space:nowrap"'+(c.buyMemo?' title="📝 '+esc(c.buyMemo)+'"':'')+'>'+xCi(i,'buy',c.buy,2,66,(c.buyMemo?' title="📝 '+esc(c.buyMemo)+'"':''))
       +'<button class="btn lnk xs'+(c.buyMemo?' memo':'')+'" onclick="buyMemoEdit('+i+')" title="'+(c.buyMemo?'메모 : '+esc(c.buyMemo)+' — 누르면 고치기':'배송 단가 메모 적기(근거·조건)')+'">📝</button></td>'
     +'<td class="au" id="cF'+i+'" title="단가 × MOQ수량"></td>'
     + q
     +'<td>'+xCi(i,'box',c.box,0,58)+'</td>'
     +'<td class="au" id="cH'+i+'"></td><td class="au" id="cI'+i+'"></td>'
     +'<td>'+xCi(i,'trans',c.trans,2,56)+'</td>'
     +'<td style="white-space:nowrap"><input type="text" class="'+(c.storeManual?'cm':'ca')+'" style="width:56px" id="cSt'+i+'" value="'+(c.storeManual&&n(c.store)?fmt(c.store,2):'')+'" onfocus="this.select()" oninput="cset('+i+',\'store\', n(this.value)); _lines['+i+'].calc.storeManual=true" title="기본 = 보관료 × 팔레트 × 개월 ÷ MOQ 수량 (배송 단가가 비어 있으면 계산하지 않습니다). 직접 고치면 노란 칸"><button class="btn lnk xs" onclick="_lines['+i+'].calc.storeManual=false; renderLines()" title="기본식으로 되돌리기">↻</button></td>'
     +'<td>'+xCi(i,'split',c.split,2,56)+'</td>'
     +'<td>'+xCi(i,'pack',c.pack,2,56)+'</td>'
     +'<td>'+xCi(i,'tgtAmt',c.tgtAmt,0,70)+'</td>'
     +'<td style="white-space:nowrap">'+xCi(i,'target',c.target,1,50)+' <button class="btn lnk xs" onclick="applyNeed('+i+')" title="목표 마진율로 나온 필요 판매단가를 판매적용단가(줄 단가)에 넣습니다">→</button></td>'
     +'<td><input type="text" class="ci" style="width:78px;border-color:#0f6b5e;background:#e3f2ee" id="cSell'+i+'" value="'+(n(l.unitPrice)?fmt(l.unitPrice,2):'')+'" onfocus="this.select()" oninput="sellSet('+i+', this.value, \'calc\')" title="= 견적서 줄의 단가(같은 값)"></td>'
     +'<td class="au" id="cO'+i+'"></td>'
     +(cs? (cenCells(cs,i,'cP','au p cc')+cenCells(cs,i,'cQ','au q cc')+cenCells(cs,i,'cR','au q cc')+cenCells(cs,i,'cS','au s cc'))
         : ('<td class="au p" style="white-space:nowrap"><input type="text" class="'+(lgFeeMan(c)?'cm':'ca')+'" style="width:62px" id="cPm'+i+'" value="'+(lgFeeMan(c)?fmt(c.lgFee):'')+'" onfocus="this.select()" oninput="lgFeeSet('+i+', this.value)" onblur="if(lgFeeMan(_lines['+i+'].calc)) this.value=fmt(_lines['+i+'].calc.lgFee)" title="이 줄의 물류비 — 비우면 '+(_cs.mode==='parcel'?'직송비/박스':'DC 비율')+' 기본값. 박스 크기·무게에 따라 직접 고치면 노란 칸"><button class="btn lnk xs" onclick="_lines['+i+'].calc.lgFee=\x27\x27; renderLines()" title="기본값('+(_cs.mode==='parcel'?'직송비/박스':'DC 비율')+')으로 되돌리기">↻</button></td><td class="au q" id="cQ'+i+'"></td><td class="au q" id="cR'+i+'"></td><td class="au s" id="cS'+i+'"></td>'))
     +'<td class="au b" style="white-space:nowrap"><span id="cNeed'+i+'"></span> <button class="btn lnk xs btn-red" onclick="calcDrop('+i+')" title="이 줄의 마진계산을 뺀다(값이 지워집니다)">빼기</button></td>';
  }
  h+='<td><input type="text" id="rv'+i+'" value="'+esc(l.remark)+'" placeholder="예: MOQ 50,000개" oninput="_lines['+i+'].remark=this.value" title="비워 두면 「MOQ n개」가 자동 기재됩니다 — 🧮 계산이 있으면 MOQ수량, 없으면 줄 수량(직접 적으면 그대로)"></td></tr>';
  return h;
}
/* 동판·목형 줄 — 엑셀의 목형비 줄처럼 품목 밑 한 줄씩(열면), 닫히면 요약 한 줄. 칸 자리 : 이름 = 규격, 수량 = MOQ수량, 단가 = 단가, 금액 = 금액, 갈래 = 구단부터 */
/* ★배송 단가 메모(📝)가 있으면 그 품목 밑 줄에 글로 보여 준다 (2026-11-13 사용자 「메모 있으면 표시에 보여줘요」) — 종전엔 📝 단추가 노랗게 될 뿐이라 내용은 마우스를 올려야 보였다.
   자리 = 동판·목형 줄의 «박스 입수량» 칸부터(닫힌 줄) · 펼친 줄은 목형비 칩 뒤. 누르면 메모 고치기(buyMemoEdit). 줄바꿈은 ' / ' 로 이어 한 줄로, 길면 말줄임(전체는 말풍선) */
function xMemo(l,i){ var m=String((l.calc&&l.calc.buyMemo)||'').trim(); if(!m) return '';
  var tip=esc(m).replace(/"/g,'&quot;').replace(/\r?\n/g,'&#10;'), one=esc(m.replace(/\s*\r?\n\s*/g,' / '));
  return '<span class="xmemo" onclick="event.stopPropagation(); buyMemoEdit('+i+')" title="📝 배송 단가 메모 — 누르면 고치기&#10;'+tip+'">📝 '+one+'</span>'; }
function xFeeRows(l,i,cs,NCX){
  var h2=use2(), c=l.calc, ex=c.extras||[], fOpen=!!c.feeOpen, fHas=calcHasFee(c), QC=h2?7:5;
  var lead=function(first){ return '<td class="fz"></td><td class="fz">'+(first?'<button class="btn lnk fee-tg" title="'+(fHas?'품명비(동판·목형) 있음 — ':'품명비(동판·목형) — ')+(fOpen?'누르면 닫기':'누르면 열기')+'"'+(fHas?' style="background:#137a6c;border-color:#137a6c;color:#fff"':'')+' onclick="feeToggle('+i+')">'+(fOpen?'▾':'▸')+' 동판,목형</button>':'')+'</td><td class="fz"></td><td class="fz"></td>'; };
  if(varInh(l)) return '<tr class="crow fee feeoff"><td class="fz"></td><td class="fz"></td><td class="fz"></td><td class="fz"></td><td></td><td class="hint" colspan="'+(3+QC)+'">'+varInhHtml(i)+'</td><td class="hint memo" colspan="'+(NCX-5-3-QC)+'">'+xMemo(l,i)+'</td></tr>';   /* 옛 자료의 변형 줄 — 윗줄 따름 */
  if(!fOpen) return '<tr class="crow fee feeoff">'+lead(true)+'<td></td><td class="hint" colspan="'+(3+QC)+'" onclick="feeToggle('+i+')" title="눌러서 동판·목형 칸 열기">'+(fHas? feeSum(c) : '')+'</td><td class="hint memo" colspan="'+(NCX-5-3-QC)+'">'+xMemo(l,i)+'</td></tr>';   /* 값이 없으면 글자 없이 비운다 (2026-11-13 사용자 「표시 글자 제거」 — 종전 「동판비·목형비 — 닫힘 (눌러서 열기)」가 줄마다 되풀이됐다). 값이 있으면 요약(목형비 1 × 175,000 (별도 청구))은 그대로 */
  if(!ex.length) return '<tr class="crow fee feex">'+lead(true)+'<td></td><td colspan="'+(NCX-5)+'" style="text-align:left;padding-left:3px"><button class="btn lnk xs" onclick="cxReset('+i+')" title="동판비·목형비 두 칸을 다시 넣는다">＋ 품명비 넣기</button></td></tr>';
  /* ★시작 자리 = «MOQ수량» 칸 (2026-11-13 사용자 「동판·목형 MOQ수량 같은 위치에서 시작」) — 규격 칸은 비우고 그 다음 칸(배송 MOQ수량)부터. 요약 줄·윗줄 따름 줄도 같은 자리.
     ⚠규격과 배송 사이에 칸이 끼면 아래 빈 칸(<td></td>) 수와 colspan(NCX-5)을 함께 고칠 것 */
  /* ★한 줄로 (2026-11-13 사용자 「동판비, 목형비 한줄로」) — 처음엔 엑셀 목형비 줄처럼 품명비마다 한 줄씩(배송 칸 아래)이었는데 줄이 둘이라 품목이 늘면 표가 길어졌다.
     ⇒ 규격 칸부터 한 줄에 나란히 : [동판비 수량 × 단가 = 금액 갈래] [목형비 …]. 입력·id(cxa)·핸들러(cxset)는 그대로 */
  /* ★첫 품명비(동판비) 이름은 «규격» 칸 오른쪽 끝에 (2026-11-13 사용자 「동판비 시작 1번 표시에서」) — 이름이 규격 칸으로 빠지면 수량 입력칸이 MOQ수량 입력칸 바로 아래에 선다.
     둘째(목형비)부터는 종전처럼 칩 안에 이름을 둔다 */
  var _ft='동판비·목형비 — 값을 적으면 그 품목 밑에 줄로 보입니다 · 원가 포함 = 금액 ÷ MOQ 수량을 개당 구매에 더함 · 적용 안 함 = 줄만 보임';
  return '<tr class="crow fee feex">'+lead(true)+'<td class="flab" title="'+_ft+'">'+esc(ex[0].nm||'품명비1')+'</td><td class="fone" colspan="'+(NCX-5)+'">'+ex.map(function(x,j){
    var amt=n(x.qty)*n(x.price);
    return '<span class="fchip">'
      +(j===0?'':'<b title="'+_ft+'">'+esc(x.nm||('품명비'+(j+1)))+'</b>')
      +'<input type="text" class="num ci" style="width:'+(j===0?70:62)+'px" value="'+(n(x.qty)?fmt(x.qty):'')+'" placeholder="수량" onfocus="this.select()" oninput="cxset('+i+','+j+',\'qty\', n(this.value))">'
      +'<span class="fop">×</span>'
      +'<input type="text" class="num ci" style="width:82px" value="'+(n(x.price)?fmt(x.price):'')+'" placeholder="단가" onfocus="this.select()" oninput="cxset('+i+','+j+',\'price\', n(this.value))">'
      +'<span class="fop">=</span>'
      +'<span class="famt" id="cxa'+i+'_'+j+'">'+(amt?fmt(amt):'')+'</span>'
      +'<select onchange="cxset('+i+','+j+',\'use\', this.value)" title="적용 여부 — 원가 포함 = 금액 ÷ MOQ 수량을 개당 구매에 더함 / 별도 청구 = 단가·금액을 찍고 합계에 더함 / 적용 안 함 = 줄만 보임"><option value="cost"'+(x.use==='cost'?' selected':'')+'>원가 포함</option><option value="sub"'+(x.use==='sub'?' selected':'')+'>별도 청구</option><option value="off"'+(x.use!=='cost'&&x.use!=='sub'?' selected':'')+'>적용 안 함</option></select>'
      +(x.use==='cost'&&amt&&n(c.moqQty)?'<span class="dim" style="font-size:11.5px">÷ MOQ '+fmt(n(c.moqQty))+' = 개당 '+fmt(amt/n(c.moqQty),2)+' → 구단에 포함</span>':'')
      +'</span>';
  }).join('')+xMemo(l,i)+'</td></tr>';
}
/* 그린 뒤 자리 맞춤 — 둘째 머리줄 top(첫 줄 높이) · 틀 고정 4칸의 left */
/* ★표 높이를 <화면에 남은 자리>에 맞춘다 (2026-11-13 사용자 「맨 위까지 가면 헤더는 고정으로」) —
   머리글은 표를 감싼 칸(#itemWrap) 안에서만 붙는다(sticky). 그런데 그 칸에 높이 제한이 없어 표가 길면 <페이지 전체>가 스크롤됐고, 머리글도 함께 화면 밖으로 올라갔다.
   ⇒ #itemWrap 의 높이를 「창 높이 − 표 위쪽 − 아래 저장 줄」로 묶어 <표 안에서> 스크롤되게 한다. 그러면 머리글 2줄은 늘 위에, 가로 스크롤 막대와 [저장] 줄은 늘 아래에 보인다.
   · 남는 자리가 너무 좁으면(머리 칸을 펼쳐 둔 작은 화면) 표를 「창 높이 − 저장 줄」로 잡는다 — 페이지를 조금 내리면 표가 화면을 채우고 그 뒤로는 표 안에서 돈다.
   · 머리 접기·크게 보기·머리 높이 막대·창 크기가 바뀌면 다시 잰다(아래 ResizeObserver·resize). body.big 의 CSS max-height 는 이 값이 덮는다(같은 뜻). */
function xWrapFit(){
  var w=document.getElementById('itemWrap'); if(!w) return;
  var vh=window.innerHeight||document.documentElement.clientHeight||0; if(vh<200) return;
  var top=w.getBoundingClientRect().top + (window.pageYOffset||document.documentElement.scrollTop||0);
  var below=26; for(var sb=w.nextElementSibling; sb; sb=sb.nextElementSibling) below+=sb.offsetHeight+3;   /* 높이 막대 + 저장 줄 + 카드 아래 여백 */
  var h=vh - top - below;
  if(h<320) h=Math.max(320, vh - below - 8);
  w.style.maxHeight=Math.round(h)+'px';
}
function xFit(){
  xWrapFit();
  var tb=document.querySelector('#itemWrap table.g.x'); if(!tb) return;
  var r1=tb.tHead&&tb.tHead.rows[0]; if(!r1) return;
  tb.style.setProperty('--xh1', r1.offsetHeight+'px');
  var lefts=[], x=0; for(var k=0;k<4;k++){ lefts.push(x); x+=r1.cells[k].offsetWidth; }
  tb.querySelectorAll('tr').forEach(function(tr){ var k=0; for(var j=0;j<tr.cells.length&&k<4;j++){ var td=tr.cells[j]; if(!td.classList.contains('fz')) break; td.style.left=lefts[k]+'px'; k++; } });
}
function renderLinesX(){
  var h2=use2(), cs=csSplit()? csCents() : null;
  var tb=document.getElementById('lbody'), tbl=tb.parentNode; tbl.classList.add('x');
  document.getElementById('lhead').innerHTML=xHead();
  if(!_lines.length) _lines.push(blank());
  if(_lines[0]) _lines[0].variant=false;
  var NCX=5+(h2?7:5)+xCalcCols(cs)+1, no=0;
  tb.innerHTML=_lines.map(function(l,i){
    ensureFee(l); calcLineSync(l); if(!l.variant) no++;
    /* ★품목 구분 띠 (2026-11-13 사용자 「품목 구분 No 에 적용 — 한 칸씩 토글 형식 색으로」) — 품목(순번)마다 No 칸 색을 두 가지로 번갈아 칠한다.
         한 품목의 줄들(품목 줄 · ↳ MOQ 줄 · 동판·목형 줄)은 같은 색이라 어디까지가 한 품목인지 왼쪽 띠로 보인다. 색 = CSS tr.gA / tr.gB 의 첫 칸 */
    return (xRow(l,i,no,cs)+xFeeRows(l,i,cs,NCX)).split('<tr class="').join('<tr class="'+(no%2?'gA ':'gB '));   /* 변형 줄(↳)에도 동판·목형 줄 (2026-11-13) */
  }).join('');
  _lines.forEach(function(l,i){ if(xOpen(l)) calcPaint(i); });
  calc(); feeFoldBtnPaint(); xBtnPaint(); xFit(); curPaint();
}
function renderLines(){
  xBtnPaint();
  if(xMode()) return renderLinesX();
  var _t=document.getElementById('lbody'); if(_t&&_t.parentNode) _t.parentNode.classList.remove('x');
  var h2=use2();
  /* 🧮·✕ 칸 = 맨 앞 No 바로 뒤 (2026-09-18 「이번 표시 맨 앞으로」 — 매입·판매등록 「줄 삭제 ✖ = 맨 앞 번호 바로 뒤」와 같은 규칙. 종전 맨 끝) */
  document.getElementById('lhead').innerHTML='<tr><th style="width:36px">No</th><th style="width:74px" title="🧮 원가·마진 계산 / ✕ 줄 빼기"></th><th style="width:110px" title="제조사 — 🔍 상품으로 고르면 상품마스터의 제조사가 들어옵니다. 한 줄도 안 적으면 인쇄·엑셀에는 칸이 생기지 않습니다">제조사</th><th style="min-width:220px">품명</th><th style="min-width:200px">규격</th><th style="width:60px">Box</th><th style="width:84px">수량</th><th style="width:52px">단위</th>'
    +(h2?'<th style="width:90px">'+esc(gv('p1')||'단가1')+' 단가</th><th style="width:100px">금액</th><th style="width:90px">'+esc(gv('p2')||'단가2')+' 단가</th><th style="width:100px">금액</th>':'<th style="width:90px">단가</th><th style="width:100px">금액</th>')
    +'<th style="min-width:110px">'+(h2?'비고 (MOQ)':'비고')+'</th></tr>';
  if(!_lines.length) _lines.push(blank());
  var tb=document.getElementById('lbody'), NC=cols(), no=0;
  if(_lines[0]) _lines[0].variant=false;   /* 첫 줄은 변형일 수 없다 */
  tb.innerHTML=_lines.map(function(l,i){
    ensureFee(l); calcLineSync(l); if(!l.variant) no++;
    var amt=Math.round(n(l.qty)*n(l.unitPrice)), amt2=Math.round(n(l.qty)*n(l.unitPrice2));
    var lock=!!(l.calc&&n(l.calc.box)>0), lockTip=' title="마진계산 연결 줄 — Box 1 · 수량 = 박스 입수량(자동)" readonly';
    var h='<tr class="mainln'+(l.variant?' varln':'')+'"><td>'+(l.variant?'<span title="위 품명의 MOQ 변형 줄 — 품명은 윗줄과 같고 MOQ수량·단가만 다릅니다" style="color:#0f6b5e;font-weight:800">↳</span>':no)+'</td>'
      +(function(){   /* 🧮 단추 = 계산 유무 표시 (2026-09-18 「펼치지 말고 있다고 표시만 — 사용자가 펼치게」) : 값 든 계산 = 진한 청록 칠 · 빈 계산 = 옅은 칠 · 없음 = 흰 단추 */
        /* ★품명비(동판·목형)만 적어 둔 줄도 «있다»고 보이게 — 옅은 칠 + 굵게 (2026-09-20 「수정 시에는 입력했으면 보이게」) */
        var hasC=l.calc&&calcHasVal(l.calc), hasF=l.calc&&calcHasFee(l.calc);
        return '<td><button class="btn lnk" title="'+(l.calc?(hasC?'저장된 원가·마진 계산 있음 — 누르면 펼침/접힘':(hasF?'품명비(동판·목형)를 적어 둔 줄 — 누르면 펼침/접힘':'원가·마진 계산(빈 칸) 펼침/접힘')):'원가·마진 계산 붙이기')+'"'
          +(l.calc?(hasC?' style="background:#137a6c;border-color:#137a6c;color:#fff"':(hasF?' style="background:#e3f2ee;border-color:#0f6b5e;font-weight:800"':' style="background:#e3f2ee;border-color:#0f6b5e"')):'')
          +' onclick="calcToggle('+i+')">🧮</button> <button class="btn lnk" title="이 줄 빼기" onclick="delLine('+i+')">✕</button></td>'; })()
      +'<td><input type="text" value="'+esc(l.makerNm||'')+'" placeholder="제조사" style="text-align:center"'+(l.variant?' readonly class="lock" title="윗줄(품명 줄)과 같습니다"':' oninput="_lines['+i+'].makerNm=this.value; varSync('+i+')" title="제조사 — 비워도 됩니다"')+'></td>'
      +(l.variant
        ? '<td><div style="display:flex;gap:4px"><input type="text" class="nm lock" value="'+esc(l.prodNm)+'" readonly title="MOQ 변형 줄 — 품명은 윗줄과 같습니다(윗줄에서 고치세요)"></div>'
        : '<td><div style="display:flex;gap:4px"><input type="text" class="nm" value="'+esc(l.prodNm)+'" placeholder="품명" oninput="_lines['+i+'].prodNm=this.value; varSync('+i+')"><button class="btn lnk" style="height:30px" onclick="prodOpen('+i+')" title="우리 상품에서 고르기">🔍</button></div>')
        +(l.prodCd?'<div style="text-align:left;font-size:11.5px;color:#0f6b5e;font-weight:700;margin-top:2px" title="🔍 로 고른 우리 상품코드 (2026-09-21 「상품코드 있는 것은 보여 주기」)">상품코드 '+esc(l.prodCd)+' <a href="javascript:void(0)" style="color:#8a98a8;font-weight:400;text-decoration:none" title="상품코드 연결 풀기(품명은 그대로)" onclick="_lines['+i+'].prodCd=\'\'; renderLines()">✕</a></div>':'')+'</td>'
      +'<td><input type="text" value="'+esc(l.spec)+'" placeholder="규격 및 재질" oninput="_lines['+i+'].spec=this.value"></td>'
      +'<td><input type="text" class="num'+(lock?' lock':'')+'" id="bv'+i+'" value="'+(n(l.boxQty)?fmt(l.boxQty):'')+'"'+(lock?lockTip:' oninput="_lines['+i+'].boxQty=n(this.value)"')+'></td>'
      +'<td><input type="text" class="num'+(lock?' lock':'')+'" id="qv'+i+'" value="'+(n(l.qty)?fmt(l.qty):'')+'" placeholder="0"'+(lock?lockTip:' onfocus="this.select()" oninput="_lines['+i+'].qty=n(this.value); moqRmkSync('+i+'); calc()"')+'></td>'
      +'<td><input type="text" value="'+esc(l.unit)+'" style="text-align:center" oninput="_lines['+i+'].unit=this.value"></td>'
      +'<td><input type="text" class="num" id="pv'+i+'" value="'+(n(l.unitPrice)?fmt(l.unitPrice,2):'')+'" placeholder="0" onfocus="this.select()" oninput="sellSet('+i+', this.value, \'grid\')" title="'+(l.calc?'판매적용단가 — 아래 계산 칸과 같은 값':'')+'"></td>'
      +'<td class="amt" id="amt'+i+'">'+(amt?fmt(amt):'')+'</td>'
      +(h2?'<td><input type="text" class="num" value="'+(n(l.unitPrice2)?fmt(l.unitPrice2,2):'')+'" placeholder="0" onfocus="this.select()" oninput="_lines['+i+'].unitPrice2=n(this.value); calc()"></td><td class="amt" id="amt2_'+i+'">'+(amt2?fmt(amt2):'')+'</td>':'')
      +'<td><input type="text" id="rv'+i+'" value="'+esc(l.remark)+'" placeholder="예: MOQ 50,000개" oninput="_lines['+i+'].remark=this.value" title="비워 두면 「MOQ n개」가 자동 기재됩니다 — 🧮 계산이 있으면 MOQ수량, 없으면 줄 수량(직접 적으면 그대로)"></td></tr>';
    /* ⚠[원위치 2026-09-20 「기존 원가 계산에서 동판비·목형비 유지하게 원위치」] — 같은 날 «품목 줄 밑 규격 칸부터» 별도 줄로 냈다가 되돌렸다(견적서 품목에는 ↳ 줄로 이미 따라 붙는다).
       ⇒ 품명비는 원가·마진 계산 칸 안(계산 표 밑)에 있고, 옮기려면 feeHtml 을 tr 로 감싸 이 자리에 넣으면 된다. */
    /* ★품명비(동판·목형)는 «원가계산이 아니다» — 품목이 보이면 늘 함께 보인다 (2026-09-20 「원가계산 아니어서 품목 보일 때 동판·목형은 보이게」).
       계산 칸([🧮])은 표만 펼친다. 품명비 값은 계산에도 쓰이므로 자료는 l.calc.extras 에 그대로 둔다. */
    /* ★시작 자리 = 「규격」 칸 (2026-09-20 「규격 있는 위치부터 시작하게」) — 앞 네 칸(No·단추·제조사·품명)은 비운다.
       ⚠2026-09-28 제조사 칸이 늘면서 3 → 4 가 됐다. 품목 줄 앞 칸이 또 늘면 이 4 와 colspan(NC-4)도 함께 고칠 것 */
    /* ★품명비 줄 닫기·열기 (2026-09-23 「동판비·목형비 닫기·열기 — 수정 시 값 없으면 닫힌 채, 있으면 열림 · 품목 추가는 닫힌 채」) —
       상태 = l.calc.feeOpen(화면 전용). 단추 색은 🧮 와 같은 규칙 : 값 있음 = 진한 청록 칠 · 없음 = 흰 단추. 닫혀도 줄은 얇게 남아 단추가 보인다 */
    var fOpen=!!l.calc.feeOpen, fHas=calcHasFee(l.calc);
    if(varInh(l)) h+='<tr class="crow fee feeoff"><td></td><td></td><td></td><td></td><td colspan="'+(NC-4)+'">'+varInhHtml(i)+'</td></tr>';   /* 옛 자료의 변형 줄 — 윗줄 따름 (2026-11-13) */
    else h+='<tr class="crow fee'+(fOpen?'':' feeoff')+'"><td></td><td><button class="btn lnk fee-tg" title="'+(fHas?'품명비(동판·목형) 있음 — ':'품명비(동판·목형) — ')+(fOpen?'누르면 닫기':'누르면 열기')+'"'
      +(fHas?' style="background:#137a6c;border-color:#137a6c;color:#fff"':'')+' onclick="feeToggle('+i+')">'+(fOpen?'▾':'▸')+' 동판,목형</button></td><td></td><td></td><td colspan="'+(NC-4)+'">'
      +(fOpen? feeHtml(l,i) : '<span class="fee-sum" onclick="feeToggle('+i+')">'+feeSum(l.calc)+'</span>')+'</td></tr>';
    if(l.calc&&l.calc.open) h+=calcRowHtml(l,i,NC);   /* 계산 표 + 품명비 한 줄 — 품명 바로 밑(종전 자리) */
    /* [삭제 2026-09-20 「목형·동판 보이니 2번은 제거」] 품목 밑 ↳ 표시 줄 — 바로 위 품명비 줄에 같은 내용(이름·수량·단가·갈래)이 이미 보여 겹쳤다.
       ⚠저장(견적서·엑셀·목록)에는 그대로 나간다(`payload` 가 `subsOf` 로 만든다) — 화면에서만 뺀 것이다. */
    return h;
  }).join('');
  calc(); feeFoldBtnPaint();
}
/* 줄별 원가·마진 계산 칸 — 표본 오택현.xls 식. 판매 단가 이름 = 판매적용단가(종전 「평/용센터」) */
/* 센터배송 세부분류 머리글·칸 (2026-09-28) — 네 묶음(물류비·실 판매금액·실 마진금액·실 마진율)이 같은 센터 차례로 갈라진다.
   ⚠머리 아랫줄 칸 수와 본문 칸 수가 반드시 같아야 한다 — 한쪽만 고치면 표가 통째로 밀린다 */
function cenHead(cs, grp){ return cs.map(function(cc){
  var sel=(cc.nm===_cs.center);
  return '<th class="cn'+(sel?' sel':'')+'" title="'+esc(grp)+' — '+esc(cc.nm)+' (물류비율 '+fmt(cc.rate,1)+'%)'+(sel?' · 기준 센터(필요 판매단가를 내는 센터)':'')+'">'+esc(cenShort(cc.nm))+'</th>'; }).join(''); }
function cenCells(cs, i, id, cls){ return cs.map(function(cc,k){ return '<td class="'+cls+'" id="'+id+i+'_'+k+'"></td>'; }).join(''); }
function cenShort(nm){ return String(nm||'').replace(/센터$/,''); }   /* 「평/용센터」 → 「평/용」 — 칸이 좁아 꼬리말을 뗀다(전체 이름은 툴팁) */
function calcRowHtml(l,i,NC){
  var c=l.calc, cs=csSplit()? csCents() : null, K=cs?cs.length:0;
  var ci=function(k,val,d,ph,w){ return '<input type="text" class="ci" style="width:'+(w||84)+'px" value="'+(n(val)?fmt(val,d||0):'')+'" placeholder="'+(ph||'')+'" onfocus="this.select()" oninput="cset('+i+',\''+k+'\', n(this.value))">'; };   /* 폭은 inline 로 못박는다 — table.g input 100% 규칙에 안 밀리게 */
  /* 칸 차례·이름·그룹 = 종전 원가마진계산 표(표본 엑셀) 그대로 — 그룹 머리글 색으로 구분 (2026-09-18 「엑셀처럼 헤더 컬럼 구분 명확하게」) :
       [배송] MOQ수량·단가·금액 | [박스 입수량] | [구매] 구매(계산)·계·운송·보관·소분·박스 | [판매] 판매적용단가·계 | 물류비 | 실 판매금액 | 실 마진금액 | 실 마진율 | 목표·필요 */
  /* ⚠품명비(동판·목형) 자리 = 계산 표 <위> — **최종**(2026-09-20 「원가계산 없이 목형비·동판비 작성할 수 있으니 위로 이동」).
     같은 날 위→아래→위로 왕복했다. 뜻 = 계산을 안 해도 품명비만 적는 일이 잦다 → 먼저 보이는 자리에 둔다. 다시 옮기자는 얘기가 나오면 이 왕복부터 확인할 것. */
  var h='<tr class="crow"><td colspan="'+NC+'"><div style="overflow:auto"><table class="csh" id="csh'+i+'">'
    +'<thead><tr>'
    +'<th class="g1" colspan="3">배송</th>'
    +'<th class="g2" rowspan="2">박스<br>입수량</th>'
    +'<th class="g1" colspan="6">구매</th>'
    +'<th class="g7" rowspan="2" title="확인용 메모 칸 — 다른 값과 아무 연관 없이 저장만 됩니다 (2026-09-18)">타겟<br>금액</th>'
    +'<th class="g7" rowspan="2" title="목표 마진율 — 넣으면 맨 오른쪽 「필요 판매단가」가 나오고, 옆 [→ 적용] 으로 판매적용단가에 넣습니다">목표<br>마진율(%)</th>'   /* 타겟 금액 바로 뒤로 (2026-11-02 사용자 「타겟금액 뒤로 목표마진율 이동」 — 종전엔 실 마진율 뒤) */
    +'<th class="g1" colspan="2">판매</th>'
    /* ★센터배송이면 네 묶음이 센터 수만큼 갈라진다 (2026-09-28) — 아랫줄에 센터 이름. DC·직송은 종전대로 한 칸씩 */
    +(cs? ('<th class="g4" colspan="'+K+'">물류비</th><th class="g1" colspan="'+K+'">실 판매금액</th><th class="g1" colspan="'+K+'">실 마진금액</th><th class="g6" colspan="'+K+'">실 마진율</th>')
        : ('<th class="g4" rowspan="2">물류비</th><th class="g1" rowspan="2">실 판매금액</th><th class="g1" rowspan="2">실 마진금액</th><th class="g6" rowspan="2">실 마진율</th>'))
    +'<th class="g7" rowspan="2">필요<br>판매단가</th>'
    +'<th class="g7" rowspan="2"></th>'
    +'</tr><tr>'
    +'<th>MOQ수량</th><th>단가</th><th>금액</th>'
    +'<th title="개당 구매 = 단가 + 운송 + 보관 + 소분 + 박스 + 원가 포함 품명비/개">구매<span style="font-weight:400;color:#8a98a8">(계산)</span></th><th title="구매 계 = 구매(계산) × 입수">계</th><th>운송</th><th>보관</th><th>소분</th><th>박스</th>'
    +'<th style="color:#0f6b5e" title="= 품목 줄의 단가(같은 값)">판매적용단가</th><th title="판매 계 = 판매적용단가 × 입수">계</th>'
    +(cs? cenHead(cs,'물류비')+cenHead(cs,'실 판매금액')+cenHead(cs,'실 마진금액')+cenHead(cs,'실 마진율') : '')
    +'</tr></thead><tbody><tr>'
    +'<td style="white-space:nowrap">'+ci('moqQty',c.moqQty,0)+' <button class="btn lnk" style="height:26px;padding:0 5px;font-weight:800;color:#0f6b5e" onclick="addVariant('+i+')" title="같은 품명으로 MOQ수량만 다른 줄을 바로 밑에 추가 (예: 50,000 · 100,000 · 200,000) — 견적서에는 품명이 하나로 합쳐 나갑니다">＋MOQ</button></td>'   /* 자리표시 팁(MOQ·구매단가·입수·%)은 뺐다 (2026-09-18 「표시 팁 제거」 — 머리글 표가 있어 중복) */
    +'<td style="white-space:nowrap"'+(c.buyMemo?' title="📝 '+esc(c.buyMemo)+'"':'')+'><span style="display:inline-flex;gap:3px;align-items:center">'+ci('buy',c.buy,2,'',74).replace('class="ci"', 'class="ci"'+(c.buyMemo?' title="📝 '+esc(c.buyMemo)+'"':''))
      +'<button class="btn lnk" style="height:26px;padding:0 4px'+(c.buyMemo?';background:#fff3c4;border-color:#e0b000':'')+'" onclick="buyMemoEdit('+i+')" title="'+(c.buyMemo?'메모 : '+esc(c.buyMemo)+' — 누르면 고치기':'배송 단가 메모 적기(근거·조건)')+'">📝</button></span></td>'   /* 배송 단가 메모 · 팁 (2026-11-05) */
    +'<td class="au" id="cF'+i+'" title="단가 × MOQ수량"></td>'
    +'<td>'+ci('box',c.box,0)+'</td>'
    +'<td class="au" id="cH'+i+'"></td>'
    +'<td class="au" id="cI'+i+'"></td>'
    +'<td>'+ci('trans',c.trans,2)+'</td>'
    +'<td><span style="display:inline-flex;gap:3px;align-items:center"><input type="text" class="'+(c.storeManual?'cm':'ca')+'" style="width:84px" id="cSt'+i+'" value="'+(c.storeManual&&n(c.store)?fmt(c.store,2):'')+'" onfocus="this.select()" oninput="cset('+i+',\'store\', n(this.value)); _lines['+i+'].calc.storeManual=true" title="기본 = 보관료 × 팔레트 × 개월 ÷ MOQ 수량 (배송 단가가 비어 있으면 계산하지 않습니다). 직접 고치면 노란 칸"><button class="btn lnk" style="height:26px;padding:0 5px" onclick="_lines['+i+'].calc.storeManual=false; renderLines()" title="기본식으로 되돌리기">↻</button></span></td>'
    +'<td>'+ci('split',c.split,2)+'</td>'
    +'<td>'+ci('pack',c.pack,2)+'</td>'
    +'<td>'+ci('tgtAmt',c.tgtAmt,0)+'</td>'   /* 타겟금액 — 확인용 저장 전용, 어떤 계산에도 안 들어간다 (2026-09-18) */
    +'<td style="white-space:nowrap">'+ci('target',c.target,1,'',64)+' <button class="btn lnk" style="height:28px" onclick="applyNeed('+i+')" title="목표 마진율로 나온 필요 판매단가를 판매적용단가(줄 단가)에 넣습니다">→ 적용</button></td>'   /* 목표 마진율 — 타겟 금액 바로 뒤 (2026-11-02) · [→ 적용] 은 이 칸 옆 (2026-11-05 「목표마진율 옆에 적용」) */
    +'<td><input type="text" class="ci" style="width:90px;border-color:#0f6b5e;background:#e3f2ee" id="cSell'+i+'" value="'+(n(l.unitPrice)?fmt(l.unitPrice,2):'')+'" onfocus="this.select()" oninput="sellSet('+i+', this.value, \'calc\')" title="= 품목 줄의 단가(같은 값)"></td>'
    +'<td class="au" id="cO'+i+'"></td>'
    +(cs? (cenCells(cs,i,'cP','au p cc')+cenCells(cs,i,'cQ','au q cc')+cenCells(cs,i,'cR','au q cc')+cenCells(cs,i,'cS','au s cc'))
        : ('<td class="au p"><span style="display:inline-flex;gap:3px;align-items:center"><input type="text" class="'+(lgFeeMan(c)?'cm':'ca')+'" style="width:70px" id="cPm'+i+'" value="'+(lgFeeMan(c)?fmt(c.lgFee):'')+'" onfocus="this.select()" oninput="lgFeeSet('+i+', this.value)" onblur="if(lgFeeMan(_lines['+i+'].calc)) this.value=fmt(_lines['+i+'].calc.lgFee)" title="이 줄의 물류비 — 비우면 '+(_cs.mode==='parcel'?'직송비/박스':'DC 비율')+' 기본값. 박스 크기·무게에 따라 직접 고치면 노란 칸 (2026-11-09)"><button class="btn lnk" style="height:26px;padding:0 5px" onclick="_lines['+i+'].calc.lgFee=\x27\x27; renderLines()" title="기본값('+(_cs.mode==='parcel'?'직송비/박스':'DC 비율')+')으로 되돌리기">↻</button></span></td><td class="au q" id="cQ'+i+'"></td><td class="au q" id="cR'+i+'"></td><td class="au s" id="cS'+i+'"></td>'))
    +'<td class="au b" id="cNeed'+i+'"></td>'
    +'<td class="c"><button class="btn lnk btn-red" style="height:28px" onclick="calcDrop('+i+')" title="이 줄의 마진계산을 뺀다">계산 빼기</button></td>'
    +'</tr></tbody></table></div></td></tr>';
  setTimeout(function(){ calcPaint(i); feeAlign(i); },0);
  return h;
}
/* ⚠[폐지 2026-09-20 「동판·목형 위치 이 위치로 · 품목 추가 시에도 변동 없게」] 품명비 줄을 계산 표의 「구매(계산)」 칸에 맞춰 들여쓰던 것(feeAlign) —
   줄마다·화면마다 시작 자리가 달라져 품목을 더하면 들쭉날쭉했다. ⇒ **늘 맨 왼쪽에서 시작**(들여쓰기 없음). 자리를 다시 맞추자는 얘기가 나오면 이 이력부터 확인할 것. */
function feeAlign(){}
function feeAlignAll(){ if(typeof xFit==='function') setTimeout(xFit, 0); }   /* 크게 보기 전환 뒤 표 높이 다시 (2026-11-13) — 종전 빈 함수 */
/* ★[⛶ 크게 보기] — 품목이 많을 때 머리 카드를 접고 품목 표를 화면 위까지 넓힌다 (2026-09-20 「품목이 많을 경우 화면 위로 확대 기능」).
   표 자체는 그대로다 — 가리는 것은 머리(문서번호·수신·견적일…) 칸뿐이고, 저장·인쇄에는 아무 영향이 없다.
   상태는 localStorage('konetQuoteBig') 에 남아 다음에 들어와도 그대로. 다시 누르면 원래대로. */
/* ★머리 접기 (2026-11-09 사용자 「상단 줄이기 기능」) — [⛶ 크게 보기]는 머리 카드를 통째로 감추지만, 이건 입력칸만 접고
     머리줄에 요약(문서번호 · 수신 · 견적일)을 남긴다. 머리줄 [▲ 접기] 또는 카드 아래 띠로. 상태는 localStorage('konetQuoteHeadFold').
     저장·인쇄에는 영향 없음(칸은 그대로 있고 보이지만 않는다). */
function hdFold(on){
  var c=document.getElementById('headCard'); if(!c) return;
  var v=(on==null? !c.classList.contains('fold') : !!on);
  c.classList.toggle('fold', v);
  var b=document.getElementById('hdFoldBtn'), tip=document.getElementById('hdTip'), sm=document.getElementById('hdSum');
  if(b) b.textContent=v?'▼ 펼치기':'▲ 접기';
  if(tip) tip.hidden=v;
  if(sm){ sm.hidden=!v; if(v) sm.textContent=hdSumTxt(); }
  try{ localStorage.setItem('konetQuoteHeadFold', v?'1':'0'); }catch(e){}
}
function hdSumTxt(){ var g=function(id){ var e=document.getElementById(id); return e? String(e.value||'').trim() : ''; };
  return [g('docNo'), g('recvNm'), g('quoteDt'), g('mgrNm')].filter(function(x){ return x; }).join(' · '); }
/* 접힌 채로 문서를 불러오거나 번호가 바뀌어도 요약이 따라오게 — 칸이 바뀔 때마다 다시 쓴다 */
document.addEventListener('input', function(e){ var c=document.getElementById('headCard'); if(c && c.classList.contains('fold') && c.contains(e.target)){ var sm=document.getElementById('hdSum'); if(sm) sm.textContent=hdSumTxt(); } });
setInterval(function(){ var c=document.getElementById('headCard'), sm=document.getElementById('hdSum'); if(c && sm && c.classList.contains('fold')){ var t=hdSumTxt(); if(sm.textContent!==t) sm.textContent=t; } }, 1000);
try{ if(localStorage.getItem('konetQuoteHeadFold')==='1') document.addEventListener('DOMContentLoaded', function(){ hdFold(true); }); }catch(e){}
/* ★머리 높이 막대 (2026-11-09 사용자 「1번은 접기, 2번은 막대 줄이기」 → 「기존 막대로 표현」) — 판매·매입·수금 표와 같은 공용 막대
     (asset/js/ui-gridgrip.js). 끌면 입력칸 높이가 줄고 안은 스크롤 · [▲ 줄이기]·[▼ 늘리기] · 더블클릭 = 원래 높이 ·
     높이는 localStorage('konetGridH.quoteHead'). 머리를 접으면 막대도 숨는다. */
if(window.konetGridGrip) konetGridGrip('hdFm', 'hdFm', 'quoteHead', { fit:true });   /* 늘리기는 원래 높이까지만 (2026-11-09 「늘리기는 기본까지」) */
/* ★품목 표 높이 막대 (2026-11-13 사용자 「하단에 막대로 펼치기 기능」) — 표와 [저장] 줄 사이에 공용 막대(ui-gridgrip.js). 판매·매입 등록의 표 막대와 같은 것 :
     끌어서 늘리기·줄이기 · [▲ 줄이기]·[▼ 늘리기](120px) · 더블클릭 = 자동 높이(화면에 맞춤 — xWrapFit) · 안 보이는 줄이 있으면 왼쪽에 「▼ 아래 N줄 더 있음」.
     고른 높이는 localStorage('konetGridH.quoteItems') 에 남는다. 막대로 고른 높이(!important)가 xWrapFit 의 자동 높이보다 먼저다. */
if(window.konetGridGrip) konetGridGrip('itemWrap', 'itemWrap', 'quoteItems');
document.addEventListener('dblclick', function(ev){ if(ev.target && ev.target.closest && ev.target.closest('.kgg')) setTimeout(function(){ if(typeof xWrapFit==='function') xWrapFit(); }, 0); });   /* 더블클릭 = 자동 높이로 */
function bigToggle(on){
  var b=document.body, v=(on==null? !b.classList.contains('big') : !!on);
  b.classList.toggle('big', v);
  var t=document.getElementById('bigBtn'); if(t) t.textContent=v?'⛶ 원래대로':'⛶ 크게 보기';
  try{ localStorage.setItem('konetQuoteBig', v?'1':'0'); }catch(e){}
  feeAlignAll();
}
try{ if(localStorage.getItem('konetQuoteBig')==='1') document.addEventListener('DOMContentLoaded', function(){ bigToggle(true); }); }catch(e){}
window.addEventListener('resize', function(){ if(typeof xFit==='function') xFit(); });   /* 엑셀형 틀 고정 자리 (2026-11-13) */
/* 표 위쪽(머리 카드·물류비 줄)의 높이가 바뀌면 표 높이를 다시 잰다 — 머리 접기·높이 막대·줄바꿈 (2026-11-13 「헤더는 고정으로」) */
document.addEventListener('DOMContentLoaded', function(){ try{ if(!window.ResizeObserver) return; var ro=new ResizeObserver(function(){ if(typeof xWrapFit==='function') xWrapFit(); }); ['headCard','csBar','qHelp'].forEach(function(id){ var e=document.getElementById(id); if(e) ro.observe(e); }); }catch(e){} });
/* ★품명비(동판·목형) — 계산 표 <위>, 같은 줄(crow) 안 (2026-09-20 「원가마진에서 동판·목형이 위로 위치하게」)
   ⚠[원위치 2026-09-20 「동판비·목형비 기존 위치로 원위치」] : 같은 날 잠깐 «품명 바로 밑 별도 줄 + 계산 표는 맨 밑」로 옮겼다가 되돌렸다.
     다시 옮기자는 얘기가 나오면 이 이력부터 확인할 것 — `feeHtml` 을 별도 `tr` 로 감싸 renderLines 에서 품목 줄 뒤에 넣으면 그 모양이 된다.
   설명 문구는 화면에서 빼고 툴팁으로 (2026-09-18 「표시 제거」) · 적용 여부 3옵션은 그대로(2026-09-17 「기존 옵션 유지」).
   ✕ = 그 품명비 한 칸 빼기 · 전부 빼면 [＋ 품명비 넣기] 로 되돌린다(저장·불러오기도 뺀 그대로 — normCalc 는 칸 자체가 없을 때만 채운다). */
function feeHtml(l,i){
  var c=l.calc, ex=c.extras||[];
  var h='<div class="cex" id="cex'+i+'"><b style="color:#125a4e" title="동판비·목형비 — 값을 적으면 그 품목 밑에 줄로 보입니다 · 원가 포함 = 금액 ÷ MOQ 수량을 개당 구매에 더함 · 적용 안 함 = 줄만 보임">동판,목형</b>';
  ex.forEach(function(x,j){
    h+='<span style="display:inline-flex;gap:6px;align-items:center;border:1px solid #dbe2ea;border-radius:8px;padding:4px 8px;background:#fff">'
      +'<b>'+esc(x.nm||('품명비'+(j+1)))+'</b>'
      +'수량 <input type="text" class="num ci" style="width:64px" value="'+(n(x.qty)?fmt(x.qty):'')+'" onfocus="this.select()" oninput="cxset('+i+','+j+',\'qty\', n(this.value))">'
      +'× 단가 <input type="text" class="num ci" style="width:84px" value="'+(n(x.price)?fmt(x.price):'')+'" onfocus="this.select()" oninput="cxset('+i+','+j+',\'price\', n(this.value))">'
      +'= <span class="cv" style="min-width:76px" id="cxa'+i+'_'+j+'"></span>'
      /* ★갈래 이름 (2026-09-20 「서브 줄로만 제거 · 별도 청구로만 표시」) — 「서브 줄로(별도 청구)」에서 <서브 줄로> 라는 말만 빼고 **「별도 청구」**로 적는다.
         값('sub')은 그대로 — 저장된 근거자료(CALC_JSON)·금액 규칙과 호환. */
      +'<select onchange="cxset('+i+','+j+',\'use\', this.value)" title="적용 여부 — 원가 포함 = 금액 ÷ MOQ 수량을 개당 구매에 더함 / 별도 청구 = 단가·금액을 찍고 합계에 더함 / 적용 안 함 = 줄만 보임"><option value="cost"'+(x.use==='cost'?' selected':'')+'>원가 포함</option><option value="sub"'+(x.use==='sub'?' selected':'')+'>별도 청구</option><option value="off"'+(x.use==='off'?' selected':'')+'>적용 안 함</option></select>'
      /* [삭제 2026-09-20 「표시 제거」] ①[견적서에서 빼기] 체크(원가 포함이 견적서에 안 나오게 되어 뺄 것이 없다) ②칩의 ✕ — 동판·목형은 늘 있는 세트라 「적용 안 함」으로 두면 된다.
         `cxDrop`·`cxReset`·[＋ 품명비 넣기] 는 남겨 뒀다(옛 자료가 빈 배열이면 되살리는 길) · hide 값은 옛 자료 호환으로 읽고 저장만 한다 */
      +'</span>';
  });
  if(!ex.length) h+='<button class="btn lnk" style="height:28px" onclick="cxReset('+i+')" title="동판비·목형비 두 칸을 다시 넣는다">＋ 품명비 넣기</button>';
  h+='</div>';
  return h;
}
/* 품명비 한 칸 빼기 / 세트 되돌리기 */
/* ⚠값이 든 칸은 묻고 뺀다 — 원가 포함이면 구매(계산)에서도 함께 빠지기 때문 (2026-09-20 「원가계산 시 목형비·동판비 유지」) */
function cxDrop(i,j){ var l=_lines[i]; if(!l||!l.calc||!l.calc.extras) return; var x=l.calc.extras[j]; if(!x) return;
  var used=n(x.qty)>0||n(x.price)>0||(x.use&&x.use!=='off');
  var go=function(){ l.calc.extras.splice(j,1); renderLines(); calc(); };
  if(!used){ go(); return; }
  _confirmBox({ msg:(x.nm||'품명비')+' 를 뺍니다 — '+(x.use==='cost'?'원가 포함이라 구매(계산)에서도 빠집니다.':x.use==='sub'?'견적서의 별도 청구 줄도 사라집니다.':'적어 둔 값이 지워집니다.'), icon:'⚠️', okText:'빼기', okColor:'#d23', onOk:go });
}
function cxReset(i){ var l=_lines[i]; if(!l||!l.calc) return; l.calc.extras=newCalc().extras; renderLines(); calc(); }
/* ★원가 포함 품명비의 근거는 견적서 비고 칸에 자동 기재 (2026-09-18 「견적서 비고 칸에 비고」) —
   「동판비 2 × 100,000 = 200,000 — 원가 포함(단가에 반영)」 줄을 우리가 만든 블록(_costRmk)으로 들고 있다가
   값이 바뀌면 그 블록만 갈아 끼운다(사람이 적은 비고는 안 건드림 — deliv 의 _delivRmk 와 같은 요령). calc() 가 부른다 */
var _costRmk='';
function costRmkSync(){
  var parts=[];
  _lines.forEach(function(l){ ((l.calc&&l.calc.extras)||[]).forEach(function(x){ var amt=Math.round(n(x.qty)*n(x.price));
    if(x.use==='cost'&&amt&&(x.nm||'').trim()) parts.push(x.nm+' '+fmt(x.qty)+' × '+fmt(x.price)+' = '+fmt(amt)+' — 원가 포함(단가에 반영)'); }); });
  parts=parts.filter(function(x,k){ return parts.indexOf(x)===k; });   /* MOQ 변형 줄이 윗줄 값을 복사해 가지므로 같은 줄은 한 번만 (2026-11-13) */
  var blk=parts.join('\n');
  var r=document.getElementById('remark'); if(!r) return;
  var cur=r.value||'';
  if(blk===_costRmk && (!blk || cur.indexOf(blk)>=0)) return;
  if(_costRmk && cur.indexOf(_costRmk)>=0) cur=cur.replace(_costRmk,'').replace(/\s+$/,'');
  if(blk && cur.indexOf(blk)<0) cur=(cur?cur+'\n':'')+blk;
  r.value=cur; _costRmk=blk;
}
function calc(){
  costRmkSync();
  var sum=0, sum2=0, subSum=0, subCnt=0, h2=use2();
  _lines.forEach(function(l,i){ var a=Math.round(n(l.qty)*n(l.unitPrice)), a2=Math.round(n(l.qty)*n(l.unitPrice2)); sum+=a; sum2+=a2;
    var e=document.getElementById('amt'+i); if(e) e.textContent=a?fmt(a):''; var e2=document.getElementById('amt2_'+i); if(e2) e2.textContent=a2?fmt(a2):'';
    subsOut(l).forEach(function(x){ var sa=Math.round(n(x.qty)*n(x.price)); if(!sa) return; subCnt++; if(x.use==='sub') subSum+=sa; });   /* 원가 포함 줄은 합계에 안 더한다(단가에 이미 반영) */
  });
  document.getElementById('tot').innerHTML='품목 <b>'+_lines.filter(function(l){ return (l.prodNm||'').trim()||n(l.qty); }).length+'</b>줄'
    +(subCnt?' + 부대비 <b>'+subCnt+'</b>줄':'')+' · 합계 <b>'+fmt(sum+subSum)+'</b>원'
    +(h2?' · '+esc(gv('p2')||'둘째')+' 합계 <b>'+fmt(sum2)+'</b>원':'')+' (부가세 별도)';
}

/* ── 상품 찾기 (우리 상품 마스터) — 매입·판매등록과 같은 «장부식» 검색 (2026-09-18 「매입등록이나 판매등록 시 검색처럼」 · salesReg saProdRender 와 같은 규칙) :
   ①마스터·매칭코드를 처음 열 때 한 번 통째로 받아 화면에서 거른다(종전 = 글자마다 서버 조회·걸린 것만 표시)
   ②코드·매칭코드 매치(굵은 초록, 코드순)를 앞에 + 그 뒤에 <찾은 코드 다음 코드>의 상품을 이어붙임(장부 넘겨 보기 — 걸린 것만 나오면 이웃 상품을 못 고른다)
   ③이름·규격 매치는 맨 뒤 ④빈 검색 = 앞 200개 ⑤ESC 로 닫기(한글 조합 중 제외) ⑥거래중지는 흐리게 보여 주되 못 고름(숨기면 「있는 코드인데 검색이 안 된다」가 된다) */
var _prodsAll=null, _extItems=[];
function prodMastersLoad(cb){
  if(_prodsAll){ if(cb) cb(); return; }
  Promise.all([
    post('/prod/prodList.do','findData=').then(function(r){ return r.json(); }).catch(function(){ return null; }),
    post('/prod/extItemList.do','').then(function(r){ return r.json(); }).catch(function(){ return null; })
  ]).then(function(a){ _prodsAll=((a[0]&&a[0].data)||[]); _extItems=((a[1]&&a[1].data)||[]); if(cb) cb(); });
}
function prodOpen(i){ _prodRow=i; document.getElementById('prodPop').classList.add('on'); var q=document.getElementById('prodQ'); q.value=(_lines[i]&&_lines[i].prodNm)||''; q.focus(); q.select(); prodRender(); prodMastersLoad(prodRender); }
function prodKey(ev){ if(ev.key==='Escape' && !ev.isComposing) document.getElementById('prodPop').classList.remove('on'); }
function prodSearch(){ clearTimeout(_prodT); _prodT=setTimeout(prodRender, 120); }
function prodRender(){
  var tb=document.getElementById('prodBody');
  if(!_prodsAll){ tb.innerHTML='<tr><td colspan="6" class="dim" style="padding:20px">상품 목록을 불러오는 중…</td></tr>'; return; }
  var q=gv('prodQ').toLowerCase(), hit={}, l;
  if(!q){ l=_prodsAll.slice(0,200); }
  else{
    var byExt={};
    _extItems.forEach(function(e){ if(!e.prodCd) return;
      if([e.extItemCd,e.extItemNm,e.extSpec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; })) byExt[String(e.prodCd)]=1; });
    var byCd=[], byNm=[];
    _prodsAll.forEach(function(o){
      if(String(o.prodCd||'').toLowerCase().indexOf(q)>=0 || byExt[String(o.prodCd)]) byCd.push(o);
      else if([o.prodNm,o.spec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; })) byNm.push(o);
    });
    var byCode=function(a,b){ return String(a.prodCd||'').localeCompare(String(b.prodCd||'')); };
    byCd.sort(byCode);
    if(byCd.length){
      byCd.forEach(function(o){ hit[String(o.prodCd)]=1; });
      var first=String(byCd[0].prodCd||'');
      var after=_prodsAll.filter(function(o){ return !hit[String(o.prodCd)] && String(o.prodCd||'')>first; }).sort(byCode);
      l=byCd.concat(after).concat(byNm).slice(0,200);
    } else l=byNm.slice(0,200);
  }
  tb.innerHTML = l.length ? l.map(function(p,k){
    var stop=p.stopYn==='Y';
    var cd = hit[String(p.prodCd)] ? '<b style="color:#0f6b5e">'+esc(p.prodCd)+'</b>' : esc(p.prodCd);
    return '<tr class="'+(stop?'':'pick')+'"'+(stop?' style="opacity:.45" title="거래중지 상품 — 고를 수 없습니다"':' onclick="prodPick('+k+')"')
      +'><td>'+cd+(stop?' <span style="color:#c0392b;font-size:11px">중지</span>':'')+'</td><td>'+esc(p.makerNm||'')+'</td><td style="text-align:left">'+esc(p.prodNm)+'</td><td style="text-align:left">'+esc(p.spec||'')+'</td><td>'+fmt(p.packQty)+'</td><td style="text-align:right">'+fmt(p.salePrice,2)+'</td></tr>'; }).join('')
    : '<tr><td colspan="6" class="dim" style="padding:20px">없습니다.</td></tr>';
  window._prodRows=l;
}
function prodPick(k){
  var p=(window._prodRows||[])[k], l=_lines[_prodRow], i=_prodRow; if(!p||!l) return;
  /* ★다시 고른 것 = 그 상품을 쓰겠다는 뜻 — 단가·수량(입수량)을 새 상품 값으로 <바로> 바꾼다
     (2026-09-18 「코드를 다시 검색한 거니까」 — 「빈 칸만 채움」·같은 날 잠깐 냈던 확인창 모두 폐기).
     ⚠판매가 0(미등록)이면 단가를 0 으로 — 옛 상품 단가가 남으면 엉뚱한 값이 견적에 나간다(직접 넣으라는 뜻).
     ⚠입수량 미등록(pk≤1)만 수량을 안 건드린다(바꿔 넣을 값 자체가 없다). */
  l.prodNm=p.prodNm||''; l.spec=p.spec||''; l.prodCd=p.prodCd||'';
  l.makerNm=p.makerNm||'';   /* 제조사도 상품마스터에서 (2026-09-28) — 그 상품에 제조사가 없으면 빈 칸(직접 적는다) */
  varSync(i);   /* MOQ 변형 줄도 같은 품명으로 (2026-11-11) */
  var sp=n(p.salePrice), pk=n(p.packQty);
  l.unitPrice=sp;
  if(pk>1){ if(l.calc){ l.calc.box=pk; calcLineSync(l); } else l.qty=pk; }
  document.getElementById('prodPop').classList.remove('on');
  moqRmkSync(i); renderLines(); calc();
}

/* 쌓인 담당자·수신 이름 (2026-09-17) — datalist 로 보여 주고, 새 견적서면 최근 담당자를 기본으로 */
var _names={ mgr:[], recv:[] };
function loadNames(cb){
  post('/mangr/quoteNames.do','').then(function(r){ return r.json(); }).then(function(j){
    _names={ mgr:(j&&j.mgr)||[], recv:(j&&j.recv)||[] };
    document.getElementById('mgrList').innerHTML=_names.mgr.map(function(v){ return '<option value="'+esc(v)+'">'; }).join('');
    document.getElementById('recvList').innerHTML=_names.recv.map(function(v){ return '<option value="'+esc(v)+'">'; }).join('');
    if(cb) cb();
  }).catch(function(){ if(cb) cb(); });
}
/* 배송 조건 (2026-09-17 「직접 작성 시 배송 내용도 추가」) — 표본 견적서처럼 제목 줄 「(센터배송, 부가세 별도)」와 비고 「1. 센터배송」에 넣는다.
   제목 줄은 「(…, 부가세 별도)」 괄호를 바꿔 끼우고, 비고는 비었거나 앞서 넣은 배송 줄 그대로일 때 통째로 바꾼다.
   사람이 고친(또는 불러온) 비고는 그 안의 배송 글만 바꿔 끼운다(delivSwap, 2026-10-02) — 그 글이 없으면 안 건드린다. */
var _delivPrev='', _delivRmk='';
var DELIV_DEF2='센터배송 / 택배출고 (D2~3)', DELIV_DEF1='센터배송';   /* 양식별 기본 배송 (「이것을 기본으로」) */
function delivTitle(v){ var t=gv('titleTxt')||'아래와 같이 견적을 드립니다.(부가세 별도)'; var par=v?'('+delivRmkTxt(v)+', 부가세 별도)':'(부가세 별도)';   /* 제목 줄도 「DC 배송」 (2026-10-02 「제목줄도」) */
  if(/\(.*부가세 별도\)\s*$/.test(t)) return t.replace(/\(.*부가세 별도\)\s*$/, par); return t.replace(/\s*$/,'')+par; }
/* 비고에 적는 배송 글 — 「DC」처럼 배송이라는 말이 없는 글에는 「배송」을 붙인다 (2026-10-02 사용자 「배송표시」 — 비고가 「DC, 부가세 별도」가 아니라 「DC 배송, 부가세 별도」).
   센터배송 · 택배출고 · 직송 · 배송비 포함처럼 이미 그 말이 든 글은 그대로. 제목 줄 괄호도 같은 글을 쓴다(같은 날 「제목줄도」 — delivTitle). */
function delivRmkTxt(v){ v=String(v||'').trim(); return (!v || /배송|출고|직송/.test(v)) ? v : v+' 배송'; }
function delivApply(){
  var v=(gv('deliv')||'').trim(); delivSync();
  /* 단가 묶음 이름이 비어 있으면 배송 글로 채운다 (2026-11-09 — 새 견적서는 묶음 이름이 빈 채로 시작) :
       「센터배송 / 택배출고 (D2~3)」 → 센터배송 · 택배출고 (D2~3) / 「센터배송」 → 첫 칸만. 사람이 적어 둔 이름은 안 건드린다 */
  if(v){ var pp=v.split("/").map(function(x){ return x.trim(); }), e1=document.getElementById('p1'), e2=document.getElementById('p2'), ch=false;
    if(e1 && !e1.value.trim() && pp[0]){ e1.value=pp[0]; ch=true; }
    if(e2 && !e2.value.trim() && pp[1]){ e2.value=pp[1]; ch=true; }
    if(ch && typeof renderLines==='function' && _lines) renderLines(); }
  document.getElementById('titleTxt').value=delivTitle(v);
  var r=document.getElementById('remark'), cur=(r.value||'').trim(), rv=delivRmkTxt(v);
  var rmk=!v?'':(use2()?rv+', 부가세 별도':'1. '+rv);   /* 표본 꼴 — 양식1 「1. 센타배송」, 양식2 「배송비 포함, 부가세 별도」 */
  if(cur===''||(_delivRmk&&cur===_delivRmk)) r.value=rmk;   /* 사람이 고친 비고는 안 건드린다 */
  /* ★불러온 견적서(수정·복사 작성)에서 배송을 바꾸면 비고의 배송 글도 같이 바꾼다 (2026-10-02 사용자 「1번을 복사해서 2번으로 DC 배송했을 때 비고 내용 바뀌게 — 반대로 DC 를 센터배송으로 할 때도」).
       종전엔 불러온 비고를 「사람이 고친 것」으로 보아 제목 줄만 바뀌고 비고는 옛 배송 글 그대로였다(불러올 때 _delivRmk 가 비기 때문).
       ⇒ 비고 안에 «바꾸기 전 배송 글»이 낱말로 들어 있으면 그 자리만 새 배송 글로 바꾼다 — 사람이 덧붙인 다른 글은 그대로 둔다. */
  else if(_delivPrev && v && _delivPrev!==v){ var nx=delivSwap(r.value, _delivPrev, rv); if(nx!==null) r.value=nx; }
  _delivPrev=v; _delivRmk=rmk;
}
/* 글 안의 prev 를 next 로 — 낱말 경계(앞 = 줄 처음·빈칸·마침표, 뒤 = 줄 끝·빈칸·쉼표)에서 처음 한 곳만. 없으면 null */
function delivSwap(txt, prev, next){
  var pe=String(prev).replace(/[.*+?^$(){}|\[\]\\]/g, function(c){ return '\\'+c; });
  /* 「DC 배송」처럼 배송 글 뒤에 「배송」을 손으로 붙여 둔 것도 같이 바꾼다(안 그러면 「센터배송 배송」이 된다) */
  var tail=/배송$/.test(prev) ? '' : '(?:\\s*배송)?';
  var re=new RegExp('(^|[\\s.])'+pe+tail+'(?=$|[\\s,])', 'm');
  txt=String(txt||'');
  return re.test(txt) ? txt.replace(re, function(m, a){ return a+next; }) : null;
}
/* ★🧮 마진계산 물류비(센터배송 · DC · 직송)를 바꾸면 배송 글도 따라간다 (2026-10-02 사용자 「1번 수정하면 2번 변경 없음」) —
     종전엔 그 단추가 마진 계산 방식만 바꾸고 배송 칸·제목 줄·비고는 그대로였다(DC 로 바꾸고도 「센터배송」으로 나갔다).
     센터배송 → 양식의 기본 배송 글 · DC → 「DC 배송」 · 직송 → 「직송」. 그 뒤는 delivApply 가 제목 줄 괄호와 비고의 배송 글을 바꾼다.
     사람이 배송 칸에 따로 적어 둔 글(예: 배송비 포함)은 건드리지 않는다. 불러올 때는 부르지 않는다(저장된 글 그대로) — 단추를 누를 때만. */
function delivByMode(){
  var d=document.getElementById('deliv'), cur=(d.value||'').trim();
  if(['', DELIV_DEF1, DELIV_DEF2, 'DC', 'DC 배송', 'DC배송', '직송'].indexOf(cur)<0) return;
  var nx=_cs.mode==='center' ? (use2()?DELIV_DEF2:DELIV_DEF1) : (_cs.mode==='direct' ? 'DC 배송' : (_cs.mode==='parcel' ? '직송' : cur));
  if(nx===cur) return;
  d.value=nx; delivApply();
}
function delivPick(v){ if(v==='*'){ var d=document.getElementById('deliv'); d.focus(); d.select(); return; } document.getElementById('deliv').value=v; delivApply(); }
function delivSync(){ var v=(gv('deliv')||'').trim(), sel=document.getElementById('delivSel'), hit=false;   /* 직접 적은 값이 목록에 있으면 그것을, 없으면 「직접 입력…」을 고른 상태로 */
  for(var i=0;i<sel.options.length;i++){ if(sel.options[i].value===v){ sel.selectedIndex=i; hit=true; break; } } if(!hit) sel.value='*'; }
/* 양식을 바꾸면 배송 기본값도 따라간다 — 양식2 「센터배송 / 택배출고 (D2~3)」, 양식1 「센터배송」 (사람이 다르게 적어 둔 값은 그대로) */
function delivOnUse2(){ var d=document.getElementById('deliv'); if(use2()&&d.value===DELIV_DEF1){ d.value=DELIV_DEF2; delivApply(); } else if(!use2()&&d.value===DELIV_DEF2){ d.value=DELIV_DEF1; delivApply(); } else delivApply(); }
function delivFromTitle(t){ var m=/\((.*?),\s*부가세 별도\)\s*$/.exec(t||''); return m?m[1].trim():''; }
/* ── 번호 · 불러오기 ── */
function nextNo(force){
  if(!force && gv('docNo')) return;
  /* 담당자별·날짜별 다음 번호 (2026-10-01) — 담당자를 함께 보낸다. 받은 번호는 «자동 번호»(_docAuto) — 담당자를 바꾸면 다시 받고, 손으로 고친 번호는 안 건드린다 */
  post('/mangr/quoteNextNo.do','quoteDt='+encodeURIComponent(gv('quoteDt'))+'&mgrNm='+encodeURIComponent(gv('mgrNm'))).then(function(r){ return r.json(); }).then(function(j){ if(j&&j.docNo){ document.getElementById('docNo').value=j.docNo; _docAuto=true; } }).catch(function(){});
}
/* 담당자가 바뀌면 : 새 견적서면 번호를 다시 받고(자동 번호일 때만), 제출완료 뒤 개정이면 새 판 번호 미리보기를 다시 센다 */
function mgrChg(){ if(!_seq){ if(_docAuto) nextNo(true); } else if(_statGb!=='W' && _latestYn!=='N' && !copyMode()) revNote(); }
/* 새 판 번호 미리보기 — 제출완료·채택·거절·보류 뒤 고치면 서버가 매길 번호. 띠(lockApply)에 보인다.
   ★번호의 날짜 = 고친 날(오늘) (2026-10-01 「현재일자에 번호부여 — 오늘일자 261001-01 로」) — 견적일·머리를 안 보내면 서버가 오늘 날짜로 그 담당자의 다음 번호를 준다(saveQuote 와 같은 셈) */
function revNote(){
  post('/mangr/quoteNextNo.do','mgrNm='+encodeURIComponent(gv('mgrNm'))).then(function(r){ return r.json(); })
    .then(function(j){ _nextDoc=(j&&j.docNo)||''; lockApply(); }).catch(function(){ _nextDoc=''; lockApply(); });
}
/* 족보 — 견적일 밑에 이 견적서의 판들을 차례로(옛 것 → 새 것). 지금 판은 굵게, 다른 판은 누르면 그 판이 열린다(이전 판은 보기만).
   번호의 날짜가 판마다 다를 수 있어(새 판 = 고친 날) 번호만으로는 족보를 못 찾는다 (2026-10-01) */
function linPaint(l, cur){
  var b=document.getElementById('linBox'); if(!b) return;
  var a=(l||[]).filter(function(x){ return String(x.actionYn)==='Y'; });
  /* ★날짜(번호 머리)가 다른 판이 섞여 있을 때만 보인다 (같은 날 「견적일 같은 경우는 이력 조회로 보면 되는데, 다른 견적서로 된 것은 이력 보기 편하게」) */
  var bs=function(x){ return String(x.docBase||'')||String(x.docNo||'').replace(/-[0-9]+$/,''); };
  var mix=a.some(function(x){ return bs(x)!==bs(a[0]); });
  if(a.length<2 || !mix){ b.hidden=true; b.innerHTML=''; return; }
  b.innerHTML='📜 '+a.map(function(x){
    return n(x.quoteSeq)===n(cur) ? ('<b>'+esc(x.docNo)+'</b>')
      : ('<a href="javascript:void(0)" style="color:#2f4f9a" title="'+(String(x.latestYn)==='Y'?'최신 판 열기':'이 판 보기(보기·인쇄만)')+'" onclick="loadDoc('+n(x.quoteSeq)+')">'+esc(x.docNo)+'</a>');
  }).join(' → ');
  b.hidden=false;
}
/* 개정 사슬 — 최신 판의 번호(이전 판을 열었을 때 [최신 판 열기 →])와 판 수 */
function revHistLoad(seq){
  post('/mangr/quoteRevHist.do','quoteSeq='+encodeURIComponent(seq)).then(function(r){ return r.json(); }).then(function(j){
    var l=(j&&j.data)||[]; _latestSeq=0; _histCnt=l.length;
    l.forEach(function(x){ if(String(x.latestYn)==='Y') _latestSeq=n(x.quoteSeq); });
    lockApply(); linPaint(l, seq);
  }).catch(function(){});
}
/* 도움말 (2026-09-18 「도움말 버튼으로 1) 견적서작성 2) 원가마진계산」) — 기본 접힘, 탭 둘 */
function helpToggle(){ var b=document.getElementById('qHelp'); b.hidden=!b.hidden; }
function helpTab(k){
  document.getElementById('qhP1').hidden=(k!==1); document.getElementById('qhP2').hidden=(k!==2);
  document.getElementById('qhB1').classList.toggle('on',k===1); document.getElementById('qhB2').classList.toggle('on',k===2);
}
function newDoc(){
  _seq=0; _savedSeq=0; _savedDocNo=''; _lines=[blank()]; undoReset();
  _statGb='W'; _editMemo=''; _unlocked=false; _latestYn='Y'; _revNo=1; _prevSeq=null; _docBase=''; _nextDoc=''; _latestSeq=0; _histCnt=0; _revAsked=false; _revDoc=''; _revDt=''; _openDoc=''; _openMgr=''; lockApply(); linPaint([],0);   /* 새 견적서는 잠금 없음 (2026-09-29) · 판 이력 초기화 (2026-10-01) */ document.getElementById('mode').textContent='새 견적서';
  var t=new Date(); document.getElementById('quoteDt').value=t.getFullYear()+'-'+('0'+(t.getMonth()+1)).slice(-2)+'-'+('0'+t.getDate()).slice(-2);
  document.getElementById('docNo').value=''; document.getElementById('mgrNm').value=''; document.getElementById('remark').value='';
  /* ★새 견적서 = 빈 화면 (2026-11-09 사용자 「새 견적서를 눌렀는데 이전 데이터를 갖고 온다 — 전부 클리어」) —
       종전엔 수신 「삼성웰스토리」·최근 담당자·배송 「센터배송 / 택배출고 (D2~3)」와 그 글이 든 제목·비고를 기본으로 채웠다.
       이제 수신·담당자·배송·비고는 비우고, 제목은 배송 없는 기본 문장만. 남기는 것 = 견적일(오늘)·유효기간·양식·단가 묶음 이름(표 머리글)·자동 문서번호. */
  document.getElementById('recvNm').value=''; document.getElementById('validTxt').value='견적일로부터 15일'; document.getElementById('titleTxt').value='아래와 같이 견적을 드립니다.(부가세 별도)';
  document.getElementById('use2').checked=true; document.getElementById('p1').value=''; document.getElementById('p2').value='';   /* 단가 묶음 이름도 비움(2026-11-09 「해당 내용도 초기화」) — 배송을 고르면 delivApply 가 채운다 · 기본 = 양식 2 (2026-09-17 「직접 작성 시 이런 내용 포함이 안 됨」) */
  document.getElementById('deliv').value=''; _delivPrev=''; _delivRmk=''; delivApply();   /* 배송 비움(2026-11-09) → 제목 줄 「(부가세 별도)」·비고 빈칸 */
  _cs={ mode:'center', center:(COST.centers[0]?COST.centers[0].nm:''), fee:(window.konetSet?n(konetSet.f('parcelFeeDef')):0) };
  _costRmk='';
  csBarPaint(); renderLines();
  /* ★번호는 담당자를 채운 <뒤에> 받는다 (2026-10-01 실측 — 앞서 받으면 빈 담당자 번호가 들어와 담당자별 번호와 어긋난다). loadNames 는 실패해도 cb 를 부른다 */
  _docAuto=true; loadNames(function(){});   /* ★문서번호도 비움(2026-11-09 「해당 내용도 초기화」) — 담당자를 적으면 mgrChg 가, 비운 채 저장하면 save 가 번호를 받는다 */
  /* (종전) nextNo(true) 를 여기서 불러 빈 담당자 번호를 미리 채웠다 */   /* 담당자는 비워 둔다(2026-11-09 「전부 클리어」 — 종전엔 최근 담당자를 기본으로). 목록(datalist)은 그대로 받아 고를 수 있다. 담당자를 적으면 mgrChg 가 번호를 다시 받는다 */
}
/* copy=true 면 «복사 작성» — 내용만 베끼고 새 견적서로 (2026-09-20 「견적서 목록에서 견적서 복사 작성 추가」) :
   문서번호·견적일은 오늘 것으로 새로 매기고, 저장해야 새 견적서가 생긴다(원본은 그대로 남는다). */
/* ── 채택 잠금 (2026-09-29) ── */
var _statGb='W', _editMemo='', _unlocked=false;
var _docAuto=true, _latestYn='Y', _revNo=1, _prevSeq=null, _docBase='', _nextDoc='', _latestSeq=0, _histCnt=0, _revAsked=false;   /* 판 이력 (2026-10-01) */
var ST_NM={ W:'작성 중', S:'제출완료', A:'채택', R:'거절', H:'보류' };
function lockApply(){
  var cp=copyMode();
  var oldRev = (_latestYn==='N' && !cp);                         /* 이전 판 — 보기·인쇄만 (2026-10-01) */
  var on  = (!oldRev && _statGb==='A' && !cp);                    /* 채택 — 사유를 넣어야 고친다 (2026-09-29) · 고치면 새 판 */
  var rev = (!oldRev && !on && _statGb!=='W' && !cp);             /* 제출완료·거절·보류 — 고치면 새 판 (2026-10-01) */
  var bar=document.getElementById('lockBar');
  document.body.classList.toggle('qlock', oldRev || (on && !_unlocked));
  bar.classList.toggle('on', oldRev||on||rev);
  bar.classList.toggle('unlocked', on && _unlocked);
  bar.classList.toggle('rev', rev);
  bar.classList.toggle('oldrev', oldRev);
  document.getElementById('lockBtn').style.display = (on && !_unlocked) ? '' : 'none';
  var sb=document.getElementById('saveBtn'); if(sb) sb.disabled=oldRev;
  var nx = _nextDoc ? ('<b>'+esc(_nextDoc)+'</b>') : '<b>다음 판 번호</b>';
  document.getElementById('lockTxt').innerHTML = oldRev
    ? ('📜 <b>이전 판</b>('+_revNo+'판)입니다 — 보기·인쇄만 됩니다. 고치려면 최신 판을 여세요.'+(_latestSeq?' <a href="javascript:void(0)" onclick="loadDoc('+_latestSeq+')" style="font-weight:800">최신 판 열기 →</a>':''))
    : on ? (_unlocked ? '✏ <b>수정 사유를 넣었습니다</b> — 고친 뒤 [💾 저장]을 누르면 <b>새 판</b> '+nx+' 으로 남고 사유가 함께 기록됩니다.'
                      : '🔒 <b>채택된 견적서</b>입니다 — 고치려면 사유를 넣어야 합니다. 고친 것은 새 판 '+nx+' 으로 남습니다.')
    : rev ? ('📌 <b>'+(ST_NM[_statGb]||_statGb)+'</b>된 견적서입니다 — 고쳐서 [💾 저장]하면 <b>새 판</b> '+nx+' 으로 남고, 이 판('+esc(gv('docNo'))+')은 이력으로 남습니다.')
    : '';
  document.getElementById('lockWhy').textContent = (on && _unlocked && _editMemo) ? ('사유 : '+_editMemo) : '';
}
function copyMode(){ return /복사 작성/.test(document.getElementById('mode').textContent||''); }   /* 복사본은 새 견적서라 잠그지 않는다 */
function lockAsk(){
  _promptBox('이 견적서는 <b>채택</b>된 것입니다.<br>고쳐야 하는 <b>사유</b>를 적어 주세요 — 견적서에 기록으로 남습니다.', function(v){
    v=String(v||'').trim(); if(!v){ _alertBox('수정 사유를 적어야 고칠 수 있습니다.',{icon:'⚠️'}); return; }
    _editMemo=v.slice(0,290); _unlocked=true; lockApply();
    if(window._toast) _toast('수정 사유를 받았습니다 — 이제 고칠 수 있습니다.','success');
  });
}
/* ★새 판 저장 확인창 (2026-10-01 「견적일도 바뀌어야 함 · 확인 시 견적일·문서번호 수정 가능하게(입력 타입으로) — 만약을 위해」) —
   제출완료·채택·거절·보류 뒤 고쳐 저장할 때 한 번 뜬다. 견적일(기본 = 오늘)·문서번호(기본 = 그 날짜의 그 담당자 다음 번호)·변경 사유.
   견적일을 바꾸면 번호도 그 날짜 것으로 다시 받는다(받은 뒤 손으로 고쳐도 된다). [확인]하면 견적일 칸이 그 날짜로 바뀌고 번호는 revDocNo 로 서버에 간다.
   사유 : 채택은 필수(lockAsk 에서 받은 것이 채워져 있다) · 그 밖은 비워도 된다. 새 판의 REV_MEMO 로 남는다 */
var _revDoc='', _revDt='', _openDoc='', _openMgr='';   /* _openDoc·_openMgr = 지금 열어 둔 판의 문서번호·담당자(새 판 번호가 이것과 같으면 서버가 막는다 — 2026-11-11) */
/* ★서버 오류 글자 풀기 (2026-11-11 사용자 캡처 「이런 문구가 나오면서 저장이 안 되네」) — quoteSave 는 ResponseEntity<String> 이라 Jackson 이 오류 글자도
   따옴표로 한 겹 감싸 보낸다("QUOTE_DUPNO:…"). 그래서 아래 머리말 검사(QUOTE_DUPNO·OLDREV·ADOPTED)가 한 번도 안 맞았고,
   번호 겹침 때 새 판 확인창이 다시 열리지 않아 [저장]을 다시 눌러도 같은 번호만 계속 보내 같은 오류가 되풀이됐다. */
function errTxt(t){ t=String(t==null?'':t); if(t.length>1 && t.charAt(0)==='"' && t.charAt(t.length-1)==='"'){ try{ var u=JSON.parse(t); if(typeof u==='string') return u; }catch(e){} } return t; }
function revAsk(){
  var adopted=(_statGb==='A'), t=new Date(), today=t.getFullYear()+'-'+('0'+(t.getMonth()+1)).slice(-2)+'-'+('0'+t.getDate()).slice(-2);
  var wrap=document.createElement('div');
  wrap.style.cssText='position:fixed;inset:0;background:rgba(15,23,32,.35);display:flex;align-items:flex-start;justify-content:center;z-index:1300;padding-top:8vh';
  var inp='height:34px;border:1px solid #dbe2ea;border-radius:7px;padding:0 9px;font-size:13.5px;background:#fff';
  wrap.innerHTML='<div style="background:#fff;width:min(540px,94vw);border-radius:12px;box-shadow:0 12px 40px rgba(0,0,0,.3);overflow:hidden">'
    +'<div style="padding:12px 14px;border-bottom:1px solid #eef1f5;font-weight:800;color:#2f4f9a">📝 새 판으로 저장</div>'
    +'<div style="padding:14px;font-size:14px;color:#1f2a37;line-height:1.6">'
    +'<b>'+(ST_NM[_statGb]||'')+'</b>된 견적서('+esc(gv('docNo'))+')를 고쳐 <b>새 판</b>으로 저장합니다. 앞 판은 이력으로 남습니다.'
    +'<div style="display:grid;grid-template-columns:78px 1fr;gap:8px 10px;align-items:center;margin-top:12px">'
    +'<label style="font-weight:700;font-size:13px;text-align:right">견적일</label><input type="date" id="_rvDt" style="'+inp+';width:170px">'
    +'<label style="font-weight:700;font-size:13px;text-align:right">문서번호</label><input type="text" id="_rvNo" maxlength="30" style="'+inp+';font-weight:800" placeholder="Konet261001-01">'
    +'<label style="font-weight:700;font-size:13px;text-align:right">변경 사유</label><input type="text" id="_rvWhy" maxlength="290" style="'+inp+'" placeholder="예: 단가 재협의로 금액 조정'+(adopted?' (필수)':' (비워도 됩니다)')+'">'
    +'</div><div style="font-size:12px;color:#6b7a89;margin-top:8px">견적일을 바꾸면 그 날짜의 다음 번호를 다시 받습니다. 번호는 직접 고쳐도 됩니다.</div></div>'
    +'<div style="padding:10px 14px;border-top:1px solid #eef1f5;display:flex;gap:8px;justify-content:flex-end">'
    +'<button class="btn" id="_rvNoBtn">취소</button><button class="btn btn-teal" id="_rvOk">확인</button></div></div>';
  document.body.appendChild(wrap);
  var dt=wrap.querySelector('#_rvDt'), no=wrap.querySelector('#_rvNo'), why=wrap.querySelector('#_rvWhy'), typed=false, tick=0;
  var fetchNo=function(force){ var k=++tick;
    post('/mangr/quoteNextNo.do','quoteDt='+encodeURIComponent(dt.value)+'&mgrNm='+encodeURIComponent(gv('mgrNm'))).then(function(r){ return r.json(); })
      .then(function(j){ if(k===tick && j && j.docNo && (force || !typed)) no.value=j.docNo; }).catch(function(){}); };
  dt.value=_revDt||today; why.value=_editMemo||'';
  var hd=gv('docNo');   /* 머리의 문서번호 칸을 손으로(또는 [↻ 번호]로) 바꿔 뒀으면 그 번호가 새 판 번호의 기본값 (2026-11-11 — 종전엔 그 칸이 무시됐다) */
  if(_revDoc){ no.value=_revDoc; typed=true; } else if(hd && _openDoc && hd!==_openDoc){ no.value=hd; typed=true; } else fetchNo(false);
  dt.onchange=function(){ if(dt.value){ typed=false; fetchNo(true); } };
  no.oninput=function(){ typed=true; };
  var close=function(){ try{ document.body.removeChild(wrap); }catch(e){} };
  var okGo=function(){
    var d=dt.value, v=String(no.value||'').trim(), w=String(why.value||'').trim().slice(0,290);
    if(!d){ _alertBox('견적일을 고르세요.',{icon:'⚠️'}); return; }
    if(!v){ _alertBox('문서번호를 넣으세요.',{icon:'⚠️'}); return; }
    if(_openDoc && v===_openDoc && gv('mgrNm')===_openMgr){   /* 지금 판 번호 그대로 = 서버가 「이미 있습니다」로 막는다 — 여기서 알리고 다음 번호를 넣어 준다 (2026-11-11) */
      _alertBox('<b>'+esc(v)+'</b> 는 지금 판의 번호입니다.<br><span style="font-size:13px;color:#3d4d5c">'+(ST_NM[_statGb]||'')+'된 견적서는 같은 번호로 덮어쓰지 않고 <b>새 판</b>으로 저장합니다 — 문서번호 칸에 다음 번호를 넣었습니다.</span>',{icon:'ℹ️'});
      typed=false; fetchNo(true); return; }
    if(adopted && !w){ _alertBox('채택된 견적서는 <b>수정 사유</b>가 있어야 합니다.',{icon:'⚠️'}); return; }
    document.getElementById('quoteDt').value=d; _revDt=d; _revDoc=v; _editMemo=w; _revAsked=true; close(); save();
  };
  wrap.querySelector('#_rvNoBtn').onclick=close;
  wrap.querySelector('#_rvOk').onclick=okGo;
  why.onkeydown=function(e){ if(e.keyCode===13) okGo(); if(e.keyCode===27) close(); };
  why.focus();
}
/* 작은 입력창 — ui-message.js 에 프롬프트가 없어 여기서 만든다(브라우저 prompt 금지 규칙) */
function _promptBox(msg, cb, opt){
  opt=opt||{};
  var wrap=document.createElement('div');
  wrap.style.cssText='position:fixed;inset:0;background:rgba(15,23,32,.35);display:flex;align-items:flex-start;justify-content:center;z-index:1300;padding-top:8vh';
  wrap.innerHTML='<div style="background:#fff;width:min(520px,94vw);border-radius:12px;box-shadow:0 12px 40px rgba(0,0,0,.3);overflow:hidden">'
    +'<div style="padding:12px 14px;border-bottom:1px solid #eef1f5;font-weight:800;color:#8a2b2b">'+(opt.title||'✏ 수정 사유')+'</div>'
    +'<div style="padding:14px;font-size:14px;color:#1f2a37;line-height:1.6">'+msg
    +'<input type="text" id="_pmVal" maxlength="290" placeholder="예: 단가 재협의로 금액 조정" style="width:100%;height:34px;margin-top:10px;border:1px solid #dbe2ea;border-radius:7px;padding:0 9px;font-size:13.5px"></div>'
    +'<div style="padding:10px 14px;border-top:1px solid #eef1f5;display:flex;gap:8px;justify-content:flex-end">'
    +'<button class="btn" id="_pmNo">취소</button><button class="btn btn-teal" id="_pmOk">확인</button></div></div>';
  document.body.appendChild(wrap);
  var val=wrap.querySelector('#_pmVal'); val.focus();
  var close=function(){ try{ document.body.removeChild(wrap); }catch(e){} };
  wrap.querySelector('#_pmNo').onclick=close;
  wrap.querySelector('#_pmOk').onclick=function(){ var v=val.value; close(); cb(v); };
  val.onkeydown=function(e){ if(e.keyCode===13){ var v=val.value; close(); cb(v); } if(e.keyCode===27) close(); };
  wrap.onclick=function(e){ if(e.target===wrap) close(); };
}
function loadDoc(seq, copy){
  post('/mangr/quoteMst.do','quoteSeq='+encodeURIComponent(seq)).then(function(r){ return r.json(); }).then(function(j){
    var m=j&&j.mst; if(!m){ err('견적서를 찾을 수 없습니다.'); newDoc(); return; }
    _seq=copy?0:seq; _savedSeq=copy?0:seq; _savedDocNo='';
    document.getElementById('mode').textContent=copy?('복사 작성 — 원본 '+m.docNo):('수정 — '+m.docNo+(n(m.revNo)>1?' · '+n(m.revNo)+'판':'')+(String(m.latestYn)==='N'?' (이전 판)':''));
    document.getElementById('docNo').value=m.docNo; document.getElementById('quoteDt').value=d10(m.quoteDt); document.getElementById('recvNm').value=m.recvNm; document.getElementById('mgrNm').value=m.mgrNm;
    document.getElementById('validTxt').value=m.validTxt; document.getElementById('titleTxt').value=m.titleTxt; document.getElementById('remark').value=m.remark;
    /* 진행 상태 (2026-09-29) — 채택이면 잠근다. 복사 작성은 새 견적서라 잠그지 않는다 */
    _statGb=copy?'W':(String(m.statGb||'W')); _editMemo=''; _unlocked=false;
    /* 판 이력 (2026-10-01) — 이전 판이면 보기만 · 제출완료 뒤면 새 판 번호 미리보기 */
    _latestYn=copy?'Y':String(m.latestYn||'Y'); _revNo=n(m.revNo)||1; _prevSeq=m.prevSeq||null; _docBase=copy?'':String(m.docBase||''); _nextDoc=''; _latestSeq=0; _histCnt=0; _revAsked=false; _revDoc=''; _revDt=''; _openDoc=copy?'':String(m.docNo||'').trim(); _openMgr=copy?'':String(m.mgrNm||'').trim(); _docAuto=false;
    lockApply(); linPaint([],0);
    if(!copy){ if(_latestYn!=='N' && _statGb!=='W') revNote(); if(_latestYn==='N' || _prevSeq) revHistLoad(seq); }
    /* 근거자료(원가·마진 계산) — CALC_JSON. genRows(서브 줄)는 걷어내고 계산에서 다시 만든다 */
    var cj=null; try{ cj=JSON.parse(m.calcJson||'null'); }catch(e){}
    var h2=(cj&&cj.use2!=null)?!!cj.use2:!!m.price2Nm;   /* 양식 라디오 — 묶음이 정리돼 저장됐어도 근거자료가 기억한다 */
    document.getElementById('use2').checked=h2; document.getElementById('use1').checked=!h2; if(m.price1Nm) document.getElementById('p1').value=m.price1Nm; if(m.price2Nm) document.getElementById('p2').value=m.price2Nm;
    _delivPrev=delivFromTitle(m.titleTxt); _delivRmk=''; document.getElementById('deliv').value=_delivPrev; delivSync();   /* 저장된 제목 줄의 「(…, 부가세 별도)」에서 배송을 읽는다 */
    var gen={}; if(cj&&cj.genRows) cj.genRows.forEach(function(r){ gen[r]=true; });
    undoReset();
    _lines=((j&&j.lines)||[]).filter(function(l){ return !gen[l.rowNo]; }).map(function(l){ return { makerNm:l.makerNm||'', prodNm:l.prodNm, spec:l.spec, boxQty:l.boxQty==null?'':n(l.boxQty), qty:n(l.qty), unit:l.unit||'ea', unitPrice:n(l.unitPrice), unitPrice2:n(l.unitPrice2), remark:l.remark, prodCd:l.prodCd||'', calc:null }; });
    if(cj&&cj.calcs) cj.calcs.forEach(function(c,idx){ if(c&&_lines[idx]){ _lines[idx].variant=!!c.variant; _lines[idx].calc=normCalc(c); _lines[idx].calc.open=false; _lines[idx].calc.feeOpen=(c.feeOpen!=null)? !!c.feeOpen : calcHasFee(_lines[idx].calc); } });   /* 저장된 접힘 상태 우선 (2026-11-05) */   /* ★접힌 채 + 🧮 단추 색으로 「있음」 표시만 (2026-09-18 「펼치지 말고 있다고 표시만」 — 같은 날 「다 보이게」를 뒤집음. 펼치기는 🧮) */
    if(cj&&cj.set){ _cs.mode=cj.set.mode||'center'; if(cj.set.center) _cs.center=cj.set.center; _cs.fee=n(cj.set.fee); }
    _costRmk='';   /* 저장된 비고에 이미 든 원가 포함 블록은 costRmkSync 가 그대로 알아본다(중복 안 붙음) */
    _lines.forEach(function(l,i){ moqRmkSync(i); });   /* 옛 저장분(비고 빈 채 저장)도 열면 MOQ 가 채워진다 — 다시 저장하면 인쇄·엑셀에도 나간다 (2026-09-18) */
    csBarPaint(); renderLines();
    if(copy){   /* 견적일 = 오늘 · 문서번호 = 그 날짜로 새로 (저장 전이라 [출력]·[엑셀]은 저장한 뒤에 쓴다) */
      var t=new Date();
      document.getElementById('quoteDt').value=t.getFullYear()+'-'+('0'+(t.getMonth()+1)).slice(-2)+'-'+('0'+t.getDate()).slice(-2);
      document.getElementById('docNo').value=''; nextNo(true);
      if(window._toast) _toast('견적서를 복사했습니다 — 내용을 고친 뒤 [저장]하면 새 견적서가 됩니다.','success');
    }
  }).catch(function(e){ err('불러오지 못했습니다 — '+esc(e.message)); });
}

/* ── 저장 · 출력 · 엑셀 ── */
function payload(){
  var h2=use2();
  _lines.forEach(function(l,i){ moqRmkSync(i); });   /* ★저장 직전에도 한 번 — 비고 빈 줄(동판·목형 안 써도)은 MOQ 수량이 반드시 실려 인쇄·엑셀 비고 칸에 나간다 (2026-09-18) */
  var mains=_lines.filter(function(l){ return (l.prodNm||'').trim()||n(l.qty); });
  var lines=[], calcs=[], genRows=[], no=0;
  /* 품명비 서브 줄은 그 품명의 MOQ 변형 줄들 <뒤>에 붙인다 (2026-11-11) — 인쇄·엑셀이 같은 품명 줄을 잇달아 합치려면 사이에 서브 줄이 끼면 안 된다 */
  var pend=[]; function flush(){ pend.forEach(function(x){ x.rowNo=++no; lines.push(x); genRows.push(no); }); pend=[]; }
  mains.forEach(function(l){
    if(!l.variant) flush();
    lines.push({ rowNo:++no, makerNm:l.makerNm||'', prodNm:l.prodNm, spec:l.spec, boxQty:(l.boxQty===''||l.boxQty==null)?null:n(l.boxQty), unit:l.unit, qty:n(l.qty), unitPrice:n(l.unitPrice), amt:Math.round(n(l.qty)*n(l.unitPrice)), unitPrice2:h2?n(l.unitPrice2):null, amt2:h2?Math.round(n(l.qty)*n(l.unitPrice2)):null, remark:l.remark, prodCd:l.prodCd||'' });
    calcs.push(l.calc? { variant:!!l.variant, moqQty:n(l.calc.moqQty), buy:n(l.calc.buy), buyMemo:String(l.calc.buyMemo||''), feeOpen:!!l.calc.feeOpen, box:n(l.calc.box), trans:n(l.calc.trans), store:n(l.calc.store), storeManual:!!l.calc.storeManual,
      storeVal:(l.calc.storeManual? n(l.calc.store) : storeAuto(l.calc)),   /* 조회용 스냅샷 — 보관 기본값 설정이 나중에 바뀌어도 「그때 계산」이 남게 */
      split:n(l.calc.split), pack:n(l.calc.pack), target:n(l.calc.target), tgtAmt:n(l.calc.tgtAmt), lgFee:((l.calc.lgFee===''||l.calc.lgFee==null)?'':n(l.calc.lgFee)), fx:(l.calc.fx||{}), extras:(l.calc.extras||[]).map(function(x){ return { nm:x.nm, qty:n(x.qty), price:n(x.price), use:x.use, hide:!!x.hide }; }) } : null);
    subsOut(l).forEach(function(x){ var amt=Math.round(n(x.qty)*n(x.price)); if(!amt) return;   /* subsOut = 변형 줄은 윗줄과 다른 것만 (2026-11-13) */
      /* ★★[확정 2026-09-28 사용자 「견적서 출력 시 동판비·목형비 원가 포함이면 품명에서 제외」] — 원가 포함은 견적서에 <줄 자체를 안 만든다>.
         단가에 이미 녹아 있어(구매(계산)에 더해짐) 단가·금액이 빈 줄로 나가 거래처가 보기에 뜻 없는 줄이었다(사용자 캡처).
         근거 숫자는 견적서 비고에 그대로 남는다(costRmkSync — 「동판비 2 × 100,000 = 200,000 — 원가 포함(단가에 반영)」) ·
         작성 화면 품명비 칸·[🧮 계산조회]에도 그대로 보인다.
         ⚠이 줄의 왕복 : 09-18 「원가 포함도 표시되게」 → 09-20 「표시 제거」 → 09-20 「값 있으면 전부」 → **09-28 지금 규칙(원가 포함만 제외)**.
           「적용 안 함」은 종전대로 줄로 나간다(그 갈래의 뜻이 <줄만 보이기>다). 다시 바꾸자는 얘기가 나오면 이 왕복부터 확인할 것. */
      if(x.use==='cost') return;
      if(x.use==='sub')
        pend.push({ prodNm:x.nm, spec:'', boxQty:null, unit:'ea', qty:n(x.qty), unitPrice:n(x.price), amt:amt, unitPrice2:null, amt2:null, remark:'별도 청구', prodCd:'' });
      else   /* 원가 포함 — 표시용 줄. 단가·금액 0(서버 supplyAmt·인쇄 합산에 안 잡힘 — 0이면 서버가 qty×단가 재계산도 안 한다). 근거 숫자는 견적서 비고 칸에(costRmkSync — 2026-09-18 「견적서 비고 칸에 비고」) */
        pend.push({ prodNm:x.nm, spec:'', boxQty:null, unit:'ea', qty:n(x.qty), unitPrice:0, amt:0, unitPrice2:null, amt2:null, remark:(x.use==='cost'?'원가 포함 (단가에 반영)':'적용 안 함 (합계·원가 제외)'), prodCd:'' });
      });
  });
  flush();
  /* ★양식2 인데 둘째 단가를 한 줄도 안 넣었으면 묶음 하나로 저장 (2026-09-17 「없으면 출력하지 말고 선택한 내용만」 — 인쇄·엑셀·목록이 전부 따라온다) */
  var real2 = h2 && lines.some(function(l){ return n(l.unitPrice2)>0; });
  if(h2 && !real2) lines.forEach(function(l){ l.unitPrice2=null; l.amt2=null; });
  /* ★centers = 센터별 세부분류 스냅샷 (2026-09-28) — 목록 [🧮 계산조회]가 «그때 비율»로 센터별 칸을 다시 그린다.
     ⚠이 칸이 없는 옛 저장분은 종전대로 기준 센터 한 칸만 보여 준다(그때는 세부분류가 없었다 — 지금 비율로 채우면 그때 근거가 아니게 된다) */
  var calcJson=JSON.stringify({ v:1, use2:h2, set:{ mode:_cs.mode, center:_cs.center, fee:n(_cs.fee), rate:csRate(), dcRate:n(COST.dcRate),
      centers: csCents().map(function(c){ return { nm:c.nm, rate:n(c.rate) }; }) }, calcs:calcs, genRows:genRows });   /* rate·dcRate 도 스냅샷 — 목록 조회가 그때 비율로 다시 그린다(dcRate 없는 옛 저장분 = 그때 규칙 0%) */
  return { confirm: _seq?'Y':'N', docs:[{ revDocNo:(_statGb!=='W'&&!copyMode())?_revDoc:'',   /* 새 판 확인창에서 정한 문서번호 (2026-10-01) — 견적일은 견적일 칸에 이미 들어가 있다 */ quoteSeq:_seq||0,   /* 고치던 줄 — 서버가 번호가 아니라 이것으로 옛 줄을 찾는다(번호는 담당자별이라 겹칠 수 있다 · 2026-10-01) */ editMemo:(_statGb!=='W'&&!copyMode())?_editMemo:'',   /* 채택은 lockAsk 의 사유 · 제출완료·거절·보류는 revAsk 의 변경 사유 (2026-10-01) */ docNo:gv('docNo'), quoteDt:gv('quoteDt'), recvNm:gv('recvNm'), mgrNm:gv('mgrNm'), validTxt:gv('validTxt'), titleTxt:gv('titleTxt'), remark:gv('remark'),
    price1Nm: h2?gv('p1'):'', price2Nm: real2?gv('p2'):'', fileNm:'', fileB64:'', calcJson:calcJson, lines:lines }] };
}
function save(){
  var p=payload(), d=p.docs[0];
  /* 채택된 견적서는 사유가 있어야 저장된다 (2026-09-29) — 서버도 같은 관문을 둔다 */
  if(_latestYn==='N' && !copyMode()){ _alertBox('<b>이전 판</b>은 고칠 수 없습니다.<br>위 띠의 [최신 판 열기 →]로 최신 판을 열어 고치세요.',{icon:'📜'}); return; }   /* 판 이력 (2026-10-01) */
  if(_statGb==='A' && !(_unlocked && _editMemo)){ _alertBox('<b>채택된 견적서</b>입니다.<br>위의 [🔓 수정 사유 넣고 고치기] 로 사유를 먼저 넣으세요.',{icon:'🔒'}); return; }
  if(_statGb!=='W' && !copyMode() && !_revAsked){ revAsk(); return; }   /* 제출완료·채택·거절·보류 뒤 — 새 판 확인창(견적일·문서번호·사유) 한 번 */
  if(!d.docNo && !_seq && d.quoteDt && !save._noTry){   /* 새 견적서를 문서번호 없이 저장 → 그 담당자·견적일의 다음 번호를 받아 다시 (2026-11-09) */
    save._noTry=true;
    post('/mangr/quoteNextNo.do','quoteDt='+encodeURIComponent(gv('quoteDt'))+'&mgrNm='+encodeURIComponent(gv('mgrNm'))).then(function(r){ return r.json(); })
      .then(function(j){ if(j&&j.docNo){ document.getElementById('docNo').value=j.docNo; _docAuto=true; } save(); save._noTry=false; })
      .catch(function(){ save._noTry=false; _alertBox('문서번호를 받지 못했습니다 — [↻ 번호]를 누르거나 직접 넣으세요.',{icon:'⚠️'}); });
    return;
  }
  if(!d.docNo){ _alertBox('문서번호를 넣으세요.',{icon:'⚠️'}); return; }
  if(!d.quoteDt){ _alertBox('견적일을 고르세요.',{icon:'⚠️'}); return; }
  if(!d.lines.length){ _alertBox('품목을 한 줄 이상 적으세요.',{icon:'⚠️'}); return; }
  var noP=d.lines.filter(function(l){ return !l.qty || !l.unitPrice; });
  var sum=0; d.lines.forEach(function(l){ sum+=l.amt; });
  ask('견적서 <b>'+esc(d.docNo)+'</b>를 저장합니다.<br><span style="font-size:13px;color:#3d4d5c">'+d10(d.quoteDt)+' · '+esc(d.recvNm)+' · '+esc(d.mgrNm)+' · 품목 '+d.lines.length+'줄 · 합계 <b>'+fmt(sum)+'</b>원'+(noP.length?'<br><span style="color:#b45309">⚠ 수량이나 단가가 빈 줄 '+noP.length+'개</span>':'')+((_statGb!=='W'&&!copyMode())?'<br><span style="color:#2f4f9a">'+(ST_NM[_statGb]||'')+' 뒤 변경 — <b>새 판 '+esc(_revDoc||_nextDoc||'(다음 번호)')+'</b> 으로 저장되고 이 판은 이력으로 남습니다'+(_editMemo?' · 사유 : '+esc(_editMemo):'')+'</span>':'')+'<br><span style="color:#6b7a89">원가·마진 계산 내용은 이 견적서의 근거자료로 함께 저장됩니다.</span></span>', (_statGb!=='W'&&!copyMode())?'새 판으로 저장':(_seq?'덮어쓰기':'저장'))
  .then(function(y){ if(!y){ _revAsked=false; return; }   /* 취소하면 다음 [저장] 때 새 판 확인창을 다시 연다(넣었던 값은 남아 있다) */
    var b=document.getElementById('saveBtn'); b.disabled=true;
    var send=function(conf){ p.confirm=conf?'Y':'N'; return post('/mangr/quoteSave.do', p, true).then(function(r){ return r.text().then(function(t){ return { st:r.status, ok:r.ok, t:(r.ok?t:errTxt(t)) }; }); }); };   /* 오류 글자는 따옴표 한 겹을 풀어서 (2026-11-11) */
    send(!!_seq || (_savedDocNo && _savedDocNo===d.docNo)).then(function(res){
      if(res.st===409) return ask('<b>같은 문서번호</b>가 이미 있습니다.<br><span style="font-size:13px;color:#3d4d5c;white-space:pre-line">'+esc(res.t)+'</span><br><span style="font-size:13px;color:#3d4d5c">덮어쓰면 앞의 것은 이력으로 남습니다. 새 번호로 하려면 [취소] 후 [↻ 번호].</span>','덮어쓰기').then(function(y2){ if(!y2) throw new Error('__cancel'); return send(true); });
      return res;
    }).then(function(res){
      if(!res.ok){
        if(String(res.t||'').indexOf('QUOTE_DUPNO:')===0){ _revAsked=false; _revDoc='';   /* 겹친 번호는 버린다 — 다음 [저장] 때 확인창이 다음 번호를 새로 받아 연다 (2026-11-11) */ throw new Error(String(res.t).replace('QUOTE_DUPNO:','')+' — [💾 저장]을 다시 누르면 새 번호로 확인창이 다시 열립니다.'); }   /* 새 판 번호 겹침 (2026-10-01) */
        if(String(res.t||'').indexOf('QUOTE_OLDREV:')===0){ _latestYn='N'; lockApply(); throw new Error(String(res.t).replace('QUOTE_OLDREV:','')); }   /* 이전 판 (2026-10-01) */
        if(String(res.t||'').indexOf('QUOTE_ADOPTED:')===0){   /* 서버 관문 (2026-09-29) */
          _statGb='A'; _unlocked=false; lockApply();
          throw new Error(String(res.t).replace('QUOTE_ADOPTED:',''));
        }
        throw new Error(res.t);
      }
      /* ⚠Jackson 이 ResponseEntity<String> 의 JSON 을 한 번 더 문자열로 감싼다(sessionChk 와 같은 함정 — 2026-10-01 실측 : 첫 파싱 결과가 «문자열»이라 seq·docNo 가 비어
         새 판 -02 를 저장하고도 옛 번호 -01 로 되물어 «이전 판»이 열렸다). 문자열이면 한 겹 더 푼다 · 객체가 아니면 빈 것으로 */
      var jr={}; try{ jr=JSON.parse(res.t); if(typeof jr==='string') jr=JSON.parse(jr); if(!jr||typeof jr!=='object') jr={}; }catch(e){ var m=/\|(\d+)/.exec(String(res.t)); if(m) jr={ seq:+m[1] }; }
      try{ console.log('quoteSave 응답', res.t); }catch(e){}
      var seq=n(jr.seq);
      /* ★서버가 새 판 번호(-02 …)를 매겼으면 그 번호로 갈아탄다 (2026-10-01) — 옛 번호로 다시 물으면 앞 판(이력)이 잡힌다 */
      if(jr.docNo && String(jr.docNo)!==d.docNo){ d.docNo=String(jr.docNo); document.getElementById('docNo').value=d.docNo; }
      _savedDocNo=d.docNo;
      /* ★번호는 서버에 문서번호로 다시 물어 확정한다 (2026-09-17 「저장 후 출력 시 오류」) — 대체 저장이면 옛 번호는 이력(N)이 되므로
           응답 번호가 비거나 늦게 오면 옛 번호로 인쇄해 「찾을 수 없습니다」가 났다. 확정될 때까지 출력 창을 띄우지 않는다. */
      return post('/mangr/quoteByDoc.do','docNo='+encodeURIComponent(d.docNo)+'&mgrNm='+encodeURIComponent(d.mgrNm||'')).then(function(r){ return r.json(); }).then(function(j){
        var s2=n(j&&j.quoteSeq); if(!seq && s2) seq=s2;   /* 응답 seq 가 먼저(2026-10-01 — 번호는 담당자별이라 번호로 되물은 값은 뒷받침일 뿐) */
        _seq=seq||_seq; _savedSeq=seq||_savedSeq;
      }).catch(function(){ _seq=seq||_seq; _savedSeq=seq||_savedSeq; });
    }).then(function(){
      document.getElementById('mode').textContent='수정 — '+d.docNo;
      orgClear();   /* No 칸 신규·추가·복사 꼬리표 = 저장 전 표시 — 저장됐으니 지운다 (2026-12-10) */
      var wasRev=(_statGb!=='W'&&!copyMode());
      ok('견적서 <b>'+esc(d.docNo)+'</b>를 저장했습니다.'+(wasRev?'<br><span style="font-size:13px;color:#2f4f9a">새 판으로 저장됐습니다 — 앞 판은 견적서 목록 [📜 이력]에서 볼 수 있습니다.</span>':'')+'<br><span style="font-size:13px;color:#3d4d5c">인쇄는 [🖨 출력], 엑셀은 [📥 엑셀] 단추로.</span>');   /* 저장 뒤 자동으로 출력을 묻지 않는다(2026-09-17 「별도 출력하게」) */
      _editMemo=''; _unlocked=false; _revAsked=false; _revDoc=''; _revDt='';
      if(_seq) loadDoc(_seq);   /* 판·상태·띠를 서버 값으로 다시 (2026-10-01) — 새 판이면 W(또는 채택 유지)로 시작한다 */
    }).catch(function(e){ if(String(e&&e.message)!=='__cancel') err('저장하지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>'); })
    .then(function(){ b.disabled=false; });
  });
}
function printIt(){ if(!_savedSeq){ _alertBox('먼저 [💾 저장]을 하세요 — 저장된 견적서를 인쇄합니다.',{icon:'ℹ️'}); return; } window.open(CTX+'/mangr/quotePrint.do?quoteSeq='+_savedSeq, '_blank'); }
/* 엑셀 = 서버가 우리 양식 파일(quote_tpl1/2.xls)에 값을 채워 준다 (2026-09-17 「양식 그대로」). 저장된 견적서만.
   ★둘째 묶음을 안 쓴 견적서는 저장 때 price2Nm 이 비므로 양식 1 로 나간다(「엑셀출력도 동일하게」 — 선택한 내용만). 양식엔 합계 줄이 원래 없다. */
function excel(){ if(!_savedSeq){ _alertBox('먼저 [💾 저장]을 하세요 — 저장된 견적서를 양식 그대로 엑셀로 냅니다.',{icon:'ℹ️'}); return; } fileDown(CTX+'/mangr/quoteExcel.do?quoteSeq='+_savedSeq, '견적서.xls'); }
/* 파일 받기 — 새 창(window.open) 대신 이 화면에서 받는다 (2026-09-19 「엑셀 출력 시 화면이 다른 데로 갔다 온다」 — 새 탭이 떴다 닫히며 화면이 튀었다) */
function fileDown(url, fallbackNm){
  fetch(url, {credentials:'same-origin'}).then(function(r){
    if(!r.ok) throw new Error('HTTP '+r.status);
    var cd=r.headers.get('Content-Disposition')||'', nm=fallbackNm||'download';
    var m=/filename\*=UTF-8''([^;]+)/i.exec(cd) || /filename="?([^";]+)"?/i.exec(cd);
    if(m){ try{ nm=decodeURIComponent(m[1]); }catch(e){ nm=m[1]; } }
    return r.blob().then(function(b){
      var a=document.createElement('a'), u=URL.createObjectURL(b);
      a.href=u; a.download=nm; a.style.display='none'; document.body.appendChild(a); a.click();
      setTimeout(function(){ URL.revokeObjectURL(u); a.remove(); }, 1500);
    });
  }).catch(function(e){ _alertBox('파일을 받지 못했습니다 — '+(e&&e.message||e),{icon:'⚠️'}); });
}

/* 시작 — ?quoteSeq= 이면 수정, 아니면 새 견적서.
   ★URL 의 quoteSeq 는 <한 번만> 쓴다 (2026-09-18 「견적서 작성 선택하면 찾을 수 없습니다 발생」) — iframe 은 로그아웃 전까지 그대로라
   URL 에 옛 번호가 남는데, konetShown 이 볼 때마다 다시 불러오면 ①그 견적서를 지운 뒤엔 열 때마다 「찾을 수 없습니다」
   ②[새 견적서]로 작성 중이던 것도 옛 문서로 조용히 덮였다. 같은 번호를 다시 열려면 목록의 [✏ 수정](iframe 재로드)로 온다. */
var _urlSeqDone=false;
(function(){
  var m=/[?&]quoteSeq=(\d+)/.exec(location.search);
  if(m){ _urlSeqDone=true; csBarPaint(); loadNames(); loadDoc(+m[1], /[?&]copy=Y/.test(location.search)); } else newDoc();
})();
/* 마지막으로 누른 품목 줄을 기억한다 — [⧉ 품목 복사] 용. 줄 번호 = 그 줄까지의 품목 줄(tr.mainln) 수 − 1 (동판·목형 줄은 제 품목 줄을 따른다) */
(function(){ var tb=document.getElementById('lbody'); if(!tb) return;
  var set=function(ev){ var tr=ev.target && ev.target.closest ? ev.target.closest('tr') : null; if(!tr || tr.parentNode!==tb) return;
    var i=-1; for(var r=tr; r; r=r.previousElementSibling) if(r.classList.contains('mainln')) i++; if(i>=0 && i!==_curLine){ _curLine=i; curPaint(); } };
  tb.addEventListener('focusin', set); tb.addEventListener('mousedown', set); })();
document.getElementById('p1').addEventListener('input', renderLines); document.getElementById('p2').addEventListener('input', renderLines);
if(window.konetPopDrag) konetPopDrag('.pop', '.ph');   /* 팝업(상품 찾기·⚙ 센터 비율) 제목줄을 끌어 옮긴다 (2026-09-18) — 발주서와 같은 뼈대·같은 호출 */
window.konetShown=function(){ var m=/[?&]quoteSeq=(\d+)/.exec(location.search); if(m && !_urlSeqDone){ _urlSeqDone=true; loadDoc(+m[1], /[?&]copy=Y/.test(location.search)); } loadNames(); takeHandoff();
  try{ var c=window.konetSet&&konetSet.cost; if(c&&c.centers&&c.centers.length){ COST.centers=c.centers.map(function(x){ return {nm:String(x.nm||''),rate:n(x.rate)}; }); COST.storeFee=n(c.storeFee)||COST.storeFee; COST.storePlt=n(c.storePlt)||COST.storePlt; COST.storeMon=n(c.storeMon)||COST.storeMon; if(c.dcRate!=null) COST.dcRate=n(c.dcRate); csBarPaint(); renderLines(); } }catch(e){} };   /* 센터 목록이 바뀌면 표 구조도 바뀐다 (2026-09-28) */
/* 원가·마진 계산 화면(옛 costCalc — 메뉴에서 내림)이 넘긴 품목 받기 — localStorage konet.costToQuote {ts, lines, deliv}. 10분 안의 것만. */
function takeHandoff(){
  var h=null; try{ h=JSON.parse(localStorage.getItem('konet.costToQuote')||'null'); }catch(e){}
  if(!h || !h.lines || !h.lines.length) return;
  if(Date.now()-n(h.ts)>10*60*1000){ try{ localStorage.removeItem('konet.costToQuote'); }catch(e){} return; }
  var apply=function(){
    try{ localStorage.removeItem('konet.costToQuote'); }catch(e){}
    if(_seq){ newDoc(); }
    _lines=h.lines.map(function(l){ return { prodNm:l.prodNm||'', spec:l.spec||'', boxQty:1, qty:n(l.qty), unit:'ea', unitPrice:n(l.unitPrice), unitPrice2:0, remark:l.remark||'', prodCd:'', calc:null }; });
    if(h.deliv){ var d=document.getElementById('deliv'); if(d){ d.value=h.deliv; delivApply(); } }
    renderLines(); _toast('원가·마진 계산에서 품목 '+_lines.length+'줄을 받았습니다.');
  };
  var typed=_lines.filter(function(l){ return (l.prodNm||'').trim()||n(l.qty); }).length;
  if(typed) _confirmBox({ msg:'원가·마진 계산에서 넘긴 품목 <b>'+h.lines.length+'</b>줄이 있습니다.<br>지금 적힌 줄을 지우고 그것으로 바꿀까요?', icon:'🧮', okText:'바꾸기', onOk:apply, onCancel:function(){} });
  else apply();
}
takeHandoff();
</script>
<script src="${pageContext.request.contextPath}/asset/js/quote-xlio.js?v=20261211b"></script>   <%-- ⬇ 작업용 엑셀 · ⬆ 엑셀 올리기 (2026-12-11) --%>
<script src="${pageContext.request.contextPath}/asset/js/quote-xl.js?v=20261210b"></script>   <%-- 품목 표를 엑셀 쓰듯 (2026-12-10) — 칸 이동 · 수식 · 여러 칸 복사/붙여넣기 · 칸 폭 · 확대. 화면 모양·계산식은 그대로, 이 화면의 전역(_lines·renderLines·xFit)을 쓴다 · 고치면 ?v= 를 올릴 것 --%>
</body>
</html>
