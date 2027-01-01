<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%-- 메시지는 프로젝트 공통 컴포넌트(로그인 화면과 동일) --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<%-- ★날짜 칸에 [◀][▶][오늘] 을 자동으로 붙인다 (2026-08-17 요청) — 화면 수정 0.
     브라우저 기본 달력의 ↑↓ 는 앞/뒤가 안 읽혀 엉뚱한 달로 넘어가는 일이 잦았다.
     빼려면 그 칸에 data-nonav="1" --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<%-- 거래처 입력검색 — 거래처 칸에 직접 쳐서 고른다(2026-08-01). [거래처] 팝업은 그대로 둔다. --%>
<%-- 회사 설정(회사 정보 수정 「기능」 ▸ 수금 기본 유형, 2026-09-11) — window.konetSet --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/comp-set.js?v=20260917"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/vendor-pick.js?v=20260911"></script>
<%-- 표 높이 막대 (2026-09-10 「수금등록 지급등록도 높이 막대」) — 판매·매입·발주서와 같은 공용 파일(asset/js/ui-gridgrip.js).
     전표 목록(수금계 줄 밑) · 원장(합계 줄 밑) · 그 날 매출품목 — 세 표에 하나씩, 높이는 표마다 따로 기억한다.
     아래로 끌면 늘고 위로 끌면 준다 · [▲ 줄이기][▼ 늘리기] · 더블클릭 = 원래 모양(원장의 inline max-height 도 되살린다). --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-gridgrip.js?v=20261014"></script>
<%-- 팝업 창 끌어 옮기기 (2026-09-10 「수금등록 지급등록 팝업도 움직이게」) — 판매·매입·발주서와 같은 공용 파일(asset/js/ui-popdrag.js).
     거래처 선택 창 : 제목줄을 잡고 끈다(검색칸 위는 제외) · 자리 기억 · 더블클릭 = 처음 자리 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-popdrag.js?v=20260910b"></script>
<script type="text/javascript">konetPopDrag('.sv-pop');</script>
<script type="text/javascript">konetGridGrip('svListWrap', 'svSumBox', 'rcvRegList'); konetGridGrip('lgWrap', 'lgFootWrap', 'rcvRegLedger'); konetGridGrip('svDayWrap', 'svDayWrap', 'rcvRegDay'); konetGridGrip('arWrap', 'arWrap', 'rcvRegAr'); konetGridGrip('ssWrap', 'ssFootWrap', 'rcvRegSs');   /* 미수 현황·삼성웰스토리 미수현황도 (2026-12-31) */</script>
<!--
  수금등록 — 홀세일닥터 '수금 등록' 이관 (2026-07-25 신설)
    · 원천 : TBL_SETTLE_TRX (TRX_GB='RCV'). 지급등록과 같은 테이블·같은 쿼리를 쓴다
    · 우측 원장은 매출(정산서) + 수금전표를 합쳐 일자별 잔고를 낸다
    · 설계 근거 : docs/매입등록_설계안.md §4-2
-->
<style>
  :root{ --sv-bd:#dbe2ea; --sv-teal:#137a6c; }
  *{ box-sizing:border-box; }
  /* ★화면 시작 위치·글꼴 통일 (2026-08-03) — 셸(logistics_demo2.jsp)의 .panel 주석 참고 */
  html,body{ margin:0; padding:0; }
  .sv-wrap{ padding:14px 11px 16px; font-family:'맑은 고딕','Malgun Gothic',sans-serif; font-size:14px; color:#1f2a37; }
  .sv-wrap h2{ margin:0 0 4px; font-size:20px; }
  .sv-sub{ color:#1f2a37; margin-bottom:8px; font-size:12.5px; font-weight:600; }
  .sv-card{ background:#fff; border:1px solid var(--sv-bd); border-radius:10px; padding:10px; margin-bottom:10px; }
  .sv-btn{ height:32px; border:1px solid var(--sv-bd); background:#fff; border-radius:7px; padding:0 12px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; }
  .sv-btn:hover{ border-color:var(--sv-teal); }
  .sv-btn.teal{ background:var(--sv-teal); color:#fff; border-color:var(--sv-teal); }
  .sv-btn.red{ color:#c0392b; border-color:#e3b4ae; }
  /* 입력 표 — 원본처럼 라벨/값 2열 */
  .sv-form{ width:100%; border-collapse:collapse; font-size:13.5px; }
  .sv-form th{ background:#eef3f2; border:1px solid var(--sv-bd); padding:6px 10px; width:90px; text-align:center; font-weight:700; }
  .sv-form td{ border:1px solid var(--sv-bd); padding:5px 8px; }
  .sv-form input, .sv-form select{ height:29px; border:1px solid var(--sv-bd); border-radius:6px; padding:0 8px; font-size:13.5px; }
  .sv-form input.num{ text-align:right; }
  .sv-form input[readonly]{ background:#f5f7f9; }
  .sv-lbl{ color:#1f2a37; margin:0 4px 0 8px; font-size:12.5px; font-weight:700; white-space:nowrap; }
  .sv-bal{ font-weight:800; font-size:15px; color:#c0392b; }
  /* 목록 — 5행 고정 + 자동 스크롤(매출내역과 같은 방식) */
  .sv-list{ max-height:196px; overflow:auto; border:1px solid var(--sv-bd); border-radius:8px; }
  /* ★본문 목록만 max(…, vh) — 판매등록(salesReg #saListWrap)과 같은 이유·같은 날(2026-08-28) */
  #svListWrap{ max-height:max(196px, 30vh); }
  /* ↑ 전표 목록·원장·매출품목 세 표 모두 높이 막대(ui-gridgrip.js, 2026-09-10) — 고르면 그 높이로 고정되고 max-height 가 풀린다 · 더블클릭 = 원래 모양 */
  .sv-list table{ width:100%; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .sv-list th{ background:#f4dcbc; color:#6f4200; font-weight:800; box-shadow:inset 0 -2px 0 #b06a00; border:1px solid var(--sv-bd); padding:7px 8px; position:sticky; top:0; z-index:2; }
  .sv-list td{ border:1px solid var(--sv-bd); padding:6px 8px; text-align:center; }
  .sv-list td.num{ text-align:right; }
  .sv-list tr{ cursor:pointer; }
  /* 우측 카드 탭 — 원장 / 미수 현황 (2026-11-01) */
  .sv-tabs{ display:flex; gap:6px; align-items:center; margin-bottom:8px; }
  .sv-tab{ height:30px; padding:0 12px; border:1px solid var(--sv-bd); border-radius:7px; background:#fff; font-size:13px; font-weight:700; color:#37475a; cursor:pointer; white-space:nowrap; }
  .sv-tab.on{ background:#137a6c; border-color:#137a6c; color:#fff; }
  #arQ{ height:30px; width:200px; border:1px solid var(--sv-bd); border-radius:7px; padding:0 10px; font-size:13px; font-family:inherit; }
  /* 원장 일자 앞 점 = 판매등록 전표가 아닌 매출(발주 등록·정산서) (2026-12-31 「간단하게 구분되게」). 점이 없는 줄도 같은 폭을 비워 일자가 나란하다 */
  i.lg-etc{ display:inline-block; width:12px; font-style:normal; font-size:9px; color:#e08a00; vertical-align:middle; }
  #arList tr.on td{ background:#e3f2ee; }
  /* 삼성 미수현황 (2026-12-31) */
  #ssList tr.ss-hd td{ background:#eef5fb; border-top:2px solid #c9d9e8; } #ssList td.nm{ text-align:left; } #ssList td.nm small{ color:#8a97a5; font-weight:400; }
  #ssList tr.ss-hd{ cursor:pointer; } #ssList tr.ss-hd:hover td{ background:#e2eef8; } .ss-car{ display:inline-block; width:16px; color:#137a6c; font-size:11px; }
  #ssList tr.ss-row td{ font-size:14px; } #ssList tr.ss-mon td{ background:#e8f6ec; font-size:14px; } #ssList tr.ss-hd td{ font-size:14.5px; }   /* 한 단계 크게 (2026-12-31 사용자 「한폰트크게」) */ #ssList td{ text-align:center; } #ssList td.num{ text-align:right; }
  .ss-btn{ height:24px; padding:0 9px; border:1px solid #137a6c; border-radius:6px; background:#137a6c; color:#fff; font-size:12px; font-weight:700; cursor:pointer; } .ss-btn:hover{ background:#0f6457; }
  #arList td.nm{ text-align:left; }
  .ar-due{ display:inline-block; padding:1px 7px; border-radius:10px; font-size:11.5px; font-weight:800; }
  .ar-due.ok{ background:#e3f2ee; color:#0f6b5e; } .ar-due.w{ background:#fff3cd; color:#8a4c0d; } .ar-due.b{ background:#fde2e2; color:#b42318; }
  /* 거래처 통합(수금 묶음) 2026-11-05 — 대표 줄(통합 합계) + 그 밑 소속 줄(분리) */
  .ar-grp{ display:inline-block; margin-left:4px; padding:1px 7px; border-radius:10px; background:#fff3cd; color:#8a4c0d; font-size:11px; font-weight:800; vertical-align:middle; }
  tr.ar-mem td{ background:#fafcfd; color:#5a6b7a; font-size:12px; padding-top:2px; padding-bottom:2px; }
  tr.ar-mem td.nm{ padding-left:16px; } tr.ar-mem td.nm b{ font-weight:600; color:#3d4d5c; }
  .sv-list tr:hover td{ background:#f3f8f6; }
  .sv-list tr.on td{ background:#fdeef0; font-weight:700; }
  /* 원장에서 고른 줄 — 왼쪽 빨간 막대 + 조금 진한 바탕 (2027-01-01) */
  #svDayTb td{ overflow:hidden; text-overflow:ellipsis; white-space:nowrap; padding-left:6px; padding-right:6px; }
  #lgBody tr.on td{ background:#ffe1c4; }
  #lgBody tr.on td:first-child{ box-shadow:inset 4px 0 0 #d9480f; }
  .sv-sum{ display:flex; border:1px solid var(--sv-bd); border-top:0; border-radius:0 0 8px 8px; overflow:hidden; }
  .sv-sum div{ flex:1; padding:8px 10px; font-size:13.5px; }
  .sv-sum div.k{ background:#eef3f2; font-weight:700; flex:0 0 90px; text-align:center; }
  .sv-sum div.v{ text-align:right; font-weight:700; }
  /* 팝업 */
  .sv-pop{ display:none; position:fixed; inset:0; background:rgba(0,0,0,.35); z-index:200; }
  .sv-pop.on{ display:block; }
  .sv-pop .box{ background:#fff; width:min(680px,94vw); max-height:80vh; margin:6vh auto; border-radius:12px; display:flex; flex-direction:column; box-shadow:0 12px 40px rgba(0,0,0,.3); }
  .sv-pop .hd{ padding:12px 16px; border-bottom:1px solid var(--sv-bd); font-weight:800; display:flex; gap:8px; align-items:center; }
  .sv-pop .bd{ padding:12px 16px; overflow:auto; }
  .sv-pop .ft{ padding:10px 16px; border-top:1px solid var(--sv-bd); text-align:right; }
  .sv-pop table{ width:100%; border-collapse:collapse; font-size:13px; }
  .sv-pop th{ background:#eef3f2; border:1px solid var(--sv-bd); padding:6px 8px; }
  .sv-pop td{ border:1px solid var(--sv-bd); padding:6px 8px; text-align:center; }
  .sv-pop tr.pick{ cursor:pointer; }
  .sv-pop tr.pick:hover td{ background:#f3f8f6; }
  .sv-msg{ padding:10px; color:#5a6b7a; text-align:center; font-size:12.5px; }
  /* 원장 합계 — 스크롤 영역 밖에 고정 */
  .sv-lgfoot{ overflow:hidden; border:1px solid var(--sv-bd); border-top:0; border-radius:0 0 8px 8px; }
  .sv-lgfoot table{ width:100%; border-collapse:collapse; font-size:13.5px; white-space:nowrap; }
  .sv-lgfoot td{ border:1px solid var(--sv-bd); padding:7px 8px; text-align:right; background:#d9f0e0; font-weight:800; }
  .sv-lgfoot td:first-child{ text-align:center; }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「판매 등록, 수금 등록도」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 합계 줄 크림(#fcf8e3). 그 밖의 줄 색·배지·입력칸은 그대로 */
  .sv-list th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; border:1px solid #9fb6c3 !important; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3 !important; }
  .sv-list td{ border:1px solid #c9d3dc; }
</style>

<div class="sv-wrap">
  <h2>💰 수금등록</h2>
  <div class="sv-sub">매출처에서 받은 금액을 건 단위로 기록합니다. 우측 원장에 매출·수금·잔고가 함께 쌓입니다.</div>

  <%-- 좌우 2단 : 왼쪽에 입력+목록, 오른쪽 원장은 ★맨 위부터 시작한다(2026-07-25 요청).
       전에는 원장이 하단 목록과 같은 줄에서 시작해 화면 오른쪽 위가 비어 보였다.
       ★2026-07-31 : 좌우 비중 조정. 720px 로 묶었더니 입력 칸이 줄바꿈되고 목록에 가로
         스크롤이 생겨 너무 좁았다 → '좌측이 조금 더 넓은 반반'으로 되돌린다.
         고정폭이 아니라 비율이라 화면이 넓어지면 양쪽이 같이 늘어난다.
         좁은 화면에서는 wrap 으로 원장이 아래로 내려간다. --%>
  <div style="display:flex; gap:12px; align-items:flex-start; flex-wrap:wrap">
  <div style="flex:1.25 1 720px; min-width:0">

  <!-- ===== 입력 ===== -->
  <div class="sv-card">
    <table class="sv-form">
      <tr>
        <th>수금일자</th>
        <td>
          <input type="date" id="svDt" onchange="svNextNo()">
          <span class="sv-lbl">번호</span><input type="text" id="svNo" readonly tabindex="-1" style="width:70px">
          <span class="sv-lbl">구분</span>
          <select id="svPayGb"><option>무통장입금</option><option>현금</option><option>카드</option><option>계좌이체</option><option>어음</option></select>
          <span class="sv-lbl">계좌</span>
          <select id="svAcct" style="min-width:250px">
            <option value="">(선택 안 함)</option>
            <option>국민은행 / 699237-01-004560 / (주)코네트</option>
            <option>우리은행 / 1005-201-931176 / (주)코네트</option>
          </select>
        </td>
      </tr>
      <tr>
        <th>거래처</th>
        <td>
          <%-- 거래처 = 직접 입력검색(거래처명·코드·별칭·대표·담당 부분일치). 목록을 훑어보려면 [거래처] 버튼. --%>
          <input type="text" id="svCustNm" placeholder="매출처명 입력 또는 [거래처]" style="width:230px" title="거래처명·코드·별칭·대표자·담당자로 검색합니다. ↑↓ 로 고르고 Enter.">
          <%-- 거래처 코드 (2026-10-19 「매입처 코드도 추가」와 같은 식) — 같은 이름이 두 코드일 때 구분. svCustNm 의 data-cd 를 따라간다(svCustCdWatch) --%>
          <input type="text" id="svCustCd" readonly tabindex="-1" style="width:64px; background:#f5f7f9; color:#5a6b7a; text-align:center" title="거래처 코드 — 같은 이름이 두 코드로 있을 때 구분합니다" placeholder="코드">
          <button class="sv-btn teal" tabindex="-1" onclick="svCustOpen()">거래처</button>
          <span class="sv-lbl">담당자</span><input type="text" id="svMgrNm" readonly tabindex="-1" style="width:110px">
          <span class="sv-lbl">현잔고</span><span class="sv-bal" id="svBal">0</span>
          <%-- 수금 후 잔고 = 제 줄로 내려, 숫자 오른쪽 끝을 아래 「수금액」 칸의 오른쪽 끝에 맞춘다 (2027-01-01 「수금액 위치에 맞게」).
               종전엔 줄 끝에서 숫자만 다음 줄 맨 왼쪽으로 떨어졌다. 폭은 svAfterFit() 이 수금액 칸을 재서 맞춘다 --%>
          <div id="svAfterLine" style="display:flex; justify-content:space-between; align-items:baseline; white-space:nowrap; margin-top:5px; width:230px">
            <span class="sv-lbl" style="margin-left:0">수금 후 잔고</span><span class="sv-bal" id="svBalAfter" style="margin:0; padding-right:9px">0</span>
          </div>
        </td>
      </tr>
      <tr>
        <th>금액</th>
        <td>
          <span class="sv-lbl" style="margin-left:0">수금액</span><input type="text" class="num" id="svAmt" value="0" style="width:150px" oninput="svCalc()" onkeydown="svKey(event)">
          <span class="sv-lbl">할인액</span><input type="text" class="num" id="svDc" value="0" style="width:130px" oninput="svCalc()" onkeydown="svKey(event)">
          <span class="sv-lbl">합계금액</span><input type="text" class="num" id="svTot" value="0" readonly tabindex="-1" style="width:150px">
        </td>
      </tr>
      <!-- 매출할인(DC) 는 수금 화면에만 있는 칸. 받은 돈이 아니라 매출을 깎아주는 금액이라
           잔고에서는 수금액과 똑같이 빠지지만 '수금계' 에는 잡히지 않는다. -->
      <tr>
        <th>매출할인(DC)</th>
        <td><input type="text" class="num" id="svSaleDc" value="0" style="width:150px" oninput="svCalc()" onkeydown="svKey(event)">
            <%-- 남은 미수를 그대로 새 수금 전표로 올린다(2026-08-01 요청). 잔고가 있을 때만 보인다. --%>
            <button class="sv-btn teal" id="svBalBtn" tabindex="-1" style="display:none; margin-left:10px" onclick="svBalTake()"
                    title="이 거래처의 남은 미수를 새 수금 전표로 올립니다. 금액·일자를 확인한 뒤 [저장]을 누르세요.">잔고 수금</button>
        </td>
      </tr>
      <tr><th>메모</th><td><input type="text" id="svRemark" style="width:100%" onkeydown="svKey(event)"></td></tr>
    </table>
    <%-- 작업 버튼은 입력 칸 아래 — 판매등록·매입등록과 같은 자리(2026-08-01 요청).
         종전에는 이 카드 맨 위에 있어 네 화면의 버튼 위치가 서로 달랐다. --%>
    <div style="display:flex; gap:6px; margin-top:10px; flex-wrap:wrap">
      <button class="sv-btn teal" onclick="svNew()">＋ 신규등록</button>
      <button class="sv-btn" onclick="svSave()">💾 저장</button>
      <button class="sv-btn" onclick="svReload()">🔄 새로고침</button>
      <button class="sv-btn red" onclick="svDelete()">✖ 삭제하기</button>
      <span id="svState" style="margin-left:8px; align-self:center; color:#3d4d5c; font-size:12.5px"></span>
      <span style="margin-left:auto; align-self:center; color:#8a97a4; font-size:11.5px"
            title="거래처 칸에 쳐서 ↑↓·Enter 로 고르면 금액칸으로 넘어갑니다. 금액칸에서 Enter 로 저장.">⌨ 거래처 입력검색 · 금액칸 Enter 저장 · Ctrl+S 저장 · Alt+N 신규</span>
    </div>
  </div>

  <!-- ===== 목록 ===== -->
    <div class="sv-card">
      <%-- 검색줄은 한 줄로 붙인다(2026-07-25 요청) — flex-wrap:wrap 이면 창이 좁을 때 접혀
           [리스트조회] 만 아랫줄로 떨어져 보기 나쁘다. 넘치면 이 줄만 가로 스크롤한다. --%>
      <div style="display:flex; gap:6px; align-items:center; flex-wrap:nowrap; overflow-x:auto; margin-bottom:8px">
        <span style="font-weight:700; align-self:center">Total : <span id="svTotal">0</span></span>
        <span class="sv-lbl">검색기간</span>
        <input type="date" id="svFrom" style="height:32px; border:1px solid var(--sv-bd); border-radius:6px; padding:0 8px">
        <span>~</span>
        <input type="date" id="svTo" style="height:32px; border:1px solid var(--sv-bd); border-radius:6px; padding:0 8px">
        <span class="sv-lbl">구분</span>
        <select id="svFPayGb" style="height:32px; border:1px solid var(--sv-bd); border-radius:6px; padding:0 8px">
          <option value="">전체</option><option>무통장입금</option><option>현금</option><option>카드</option><option>계좌이체</option><option>어음</option>
        </select>
        <span class="sv-lbl">거래처</span>
        <input type="text" id="svFind" placeholder="거래처명" style="height:32px; border:1px solid var(--sv-bd); border-radius:6px; padding:0 8px; width:150px">
        <button class="sv-btn teal" onclick="svLoad()">리스트조회</button>
      </div>
      <div class="sv-list" id="svListWrap">
        <table>
          <%-- 행 클릭 = 그 '거래처'를 고른다(신규 전표 상태 유지). 지난 전표를 고치려면 [수정] 버튼.
               2026-08-01 사용자 확정 — 종전에는 행 클릭이 곧 수정 진입이라, 거래처를 고르려고
               눌렀을 뿐인데 그대로 저장하면 새 수금이 아니라 옛 전표를 덮어썼다. --%>
          <thead><tr>
            <th style="width:56px">수정</th>
            <th style="width:150px">수금일자</th><th style="width:70px">번호</th><th style="width:70px" title="거래처 코드 — 같은 이름이 두 코드로 있을 때 구분합니다 (2026-10-19)">코드</th><th>거래처명</th>
            <th style="width:90px">담당자</th><th style="width:100px">구분</th>
            <th style="width:120px">수금액</th><th style="width:100px">할인액</th>
            <th style="width:90px">등록자</th><th style="width:150px">비고</th>
          </tr></thead>
          <tbody id="svListBody"><tr><td colspan="11" class="sv-msg">[리스트조회]를 누르세요.</td></tr></tbody>
        </table>
      </div>
      <div id="svPager" style="padding:6px 2px; text-align:center; min-height:26px"></div>
      <div class="sv-sum" id="svSumBox">
        <div class="k">수금계</div><div class="v" id="sPay">0</div>
        <div class="k">할인계</div><div class="v" id="sDc">0</div>
      </div>
    </div>

    </div><!-- /좌측 열 -->

    <!-- 우측 열 — 원장 + 그 날 매출품목 (2026-07-31). 좌측보다 조금 좁은 비율 -->
    <div style="flex:1 1 620px; min-width:520px">
    <div class="sv-card">
      <%-- 탭 2개 (2026-11-01 「우측에 탭 추가해서 판매 근거 수금 안 된 정보를 거래처별로 · 검색도」) — 종전엔 [신규등록]에서 거래처를 하나씩 찾아야 잔고를 볼 수 있었다 --%>
      <div class="sv-tabs">
        <button type="button" class="sv-tab on" id="svTabLg" onclick="svRTab('lg')">📒 원장</button>
        <button type="button" class="sv-tab" id="svTabAr" onclick="svRTab('ar')" title="판매(정산서·판매전표·발주 등록)는 있는데 수금이 덜 된 거래처를 한눈에 — 줄을 누르면 그 거래처가 왼쪽 전표에 올라갑니다">💰 미수 현황</button>
        <%-- ★삼성 미수현황 (2026-12-31 사용자 「미수현황 옆에 삼성미수현황 에서 출고장 10일 씩 묶음서 매출금액 합하고 입금처리할수있게 … 10일은 설정하게」)
               출고장별 수금 묶음(거래처 통합 화면의 체크 · 없으면 이름에 「삼성」이 든 묶음)의 소속 거래처마다 매출을 기간(기본 10일)으로 묶어 보이고 [입금] 으로 그 금액을 전표에 올린다. 묶음이 없으면 단추를 숨긴다 --%>
        <button type="button" class="sv-tab" id="svTabSs" style="display:none" onclick="svRTab('ss')" title="출고장별로 매출을 기간 단위로 묶어 보입니다 — [입금] 을 누르면 그 출고장·그 금액이 왼쪽 전표에 올라갑니다">🏬 삼성웰스토리 미수현황</button>
        <span style="margin-left:auto; font-size:11.5px; color:#5a6b7a" id="svRTabHint">* 일자를 클릭하면 아래에 그 날 매출품목이 나옵니다. ● = 판매등록이 아닌 매출</span>
      </div>
      <div id="svRLg">
      <div style="border:1px solid var(--sv-bd); border-radius:6px; padding:6px 8px; margin-bottom:6px; font-size:13px">
        <b>거래처명</b> <span id="lgCust" style="margin-left:8px">—</span>
      </div>
      <%-- 원장 스크롤 : 머리글은 위에 고정(sticky), 합계는 스크롤 영역 밖에 두어 항상 보이게 한다.
           두 표의 열 너비는 같은 colgroup 으로 맞춘다(2026-07-25 요청). --%>
      <div class="sv-list" id="lgWrap" style="max-height:max(440px, 52vh); border-radius:8px 8px 0 0">
        <table>
          <%-- 열 너비 = 비율(2026-08-01 요청). 종전에는 '매출'만 너비가 없어 남는 폭을 전부 먹어
                 혼자 두 배 넓고 나머지가 눌렸다. 짝을 이루는 열끼리 같은 폭 —
                 매출·매입 14% / 수금·지급 12% / DC·할인 9% / 잔고 16%(누계라 가장 큼) / 일자 14%. --%>
          <colgroup><col style="width:14%"><col style="width:14%"><col style="width:9%"><col style="width:12%"><col style="width:14%"><col style="width:12%"><col style="width:9%"><col style="width:16%"></colgroup>
          <thead><tr><th>일자</th><th>매출</th><th>DC</th><th>수금</th><th>매입</th><th>지급</th><th>할인</th><th>잔고</th></tr></thead>
          <tbody id="lgBody"><tr><td colspan="8" class="sv-msg">거래처를 선택하세요.</td></tr></tbody>
        </table>
      </div>
      <div class="sv-lgfoot" id="lgFootWrap">
        <table>
          <%-- 열 너비 = 비율(2026-08-01 요청). 종전에는 '매출'만 너비가 없어 남는 폭을 전부 먹어
                 혼자 두 배 넓고 나머지가 눌렸다. 짝을 이루는 열끼리 같은 폭 —
                 매출·매입 14% / 수금·지급 12% / DC·할인 9% / 잔고 16%(누계라 가장 큼) / 일자 14%. --%>
          <colgroup><col style="width:14%"><col style="width:14%"><col style="width:9%"><col style="width:12%"><col style="width:14%"><col style="width:12%"><col style="width:9%"><col style="width:16%"></colgroup>
          <tbody id="lgFoot"></tbody>
        </table>
      </div>
      </div>
      <div id="svRSs" style="display:none">
        <div style="display:flex; gap:8px; align-items:center; margin-bottom:6px; flex-wrap:wrap">
          <label style="font-size:12.5px; display:flex; align-items:center; gap:4px" title="매출을 며칠씩 묶을지 — 10 이면 1~10일 · 11~20일 · 21~말일, 20 이면 1~20일 · 21~말일. 고치고 Enter 또는 [저장] (회사 설정에 남습니다)">묶음 일수 <input type="number" id="ssDays" min="1" max="31" value="10" style="width:56px; height:28px; text-align:right; border:1px solid var(--sv-bd); border-radius:6px; padding:0 6px" onkeydown="if(event.key==='Enter'){ ssDaysSave(); }"> 일</label>
          <button type="button" class="sv-btn" style="height:30px; padding:0 10px; font-size:12.5px" onclick="ssDaysSave()">저장</button>
          <label style="font-size:12.5px; display:flex; align-items:center; gap:4px"><input type="checkbox" id="ssOnly" checked onchange="ssRender()"> 미수 있는 기간만</label>
          <button type="button" class="sv-btn" id="ssFoldAll" style="height:30px; padding:0 10px; font-size:12.5px" onclick="ssFoldAll()" title="모든 출고장의 기간 줄을 펴거나 접습니다 — 출고장 줄을 누르면 그 출고장만">▼ 모두 펼치기</button>
          <button type="button" class="sv-btn" style="height:30px; padding:0 10px; font-size:12.5px" onclick="ssLoad(true)" title="새로고침">🔄</button>
          <span id="ssInfo" style="margin-left:auto; font-size:12.5px; color:#5a6b7a"></span>
        </div>
        <%-- 원장과 같은 모양 (2026-12-31 사용자 「이미지 스타일로 삼성미수현황도」) — 매출 · DC · 수금 칸을 따로, 달마다 [월 계], 합계는 스크롤 밖 아래에 고정(.sv-lgfoot) --%>
        <div class="sv-list" id="ssWrap" style="max-height:max(440px, 52vh); border-radius:8px 8px 0 0">
          <table>
            <colgroup><col style="width:24%"><col style="width:18%"><col style="width:14%"><col style="width:9%"><col style="width:13%"><col style="width:14%"><col style="width:8%"></colgroup>
            <thead><tr><th>출고장</th><th>기간</th><th>매출</th><th>DC</th><th>수금</th><th>미수</th><th>입금</th></tr></thead>
            <tbody id="ssList"><tr><td colspan="7" class="sv-msg">읽는 중…</td></tr></tbody>
          </table>
        </div>
        <div class="sv-lgfoot" id="ssFootWrap">
          <table>
            <colgroup><col style="width:24%"><col style="width:18%"><col style="width:14%"><col style="width:9%"><col style="width:13%"><col style="width:14%"><col style="width:8%"></colgroup>
            <tbody id="ssFoot"></tbody>
          </table>
        </div>
        <div style="font-size:11.5px; color:#5a6b7a; margin-top:6px">※ 매출·DC = 그 출고장 원장의 매출·매출DC 를 기간별로 합한 값 · 수금 = 그 출고장의 수금(할인 포함)을 «오래된 기간부터» 채운 값 · 미수 = 매출 − DC − 수금. [입금] = 그 출고장·그 미수 금액을 왼쪽 새 전표에 올립니다(저장은 직접).</div>
      </div>
      <%-- 미수 현황 — 원천 = 거래처별 채권·채무와 같은 selectCustBalance(전 거래처 × 월 누계). 받을금액 = (매출 − 매출DC) − 수금 · 화면에서 거래처로 접는다 --%>
      <div id="svRAr" style="display:none">
        <div style="display:flex; gap:8px; align-items:center; margin-bottom:6px; flex-wrap:wrap">
          <input type="search" id="arQ" placeholder="🔎 거래처명 / 코드" title="거래처명·코드 부분일치(영타로 쳐도 한글로 봅니다). Esc = 지우기" oninput="arRender()" onkeydown="if(event.key==='Escape'){ this.value=''; arRender(); }">
          <label style="font-size:12.5px; display:flex; align-items:center; gap:4px"><input type="checkbox" id="arOnly" checked onchange="arRender()"> 미수 있는 곳만</label>
          <button type="button" class="sv-btn" style="height:30px; padding:0 10px; font-size:12.5px" onclick="arLoad(true)" title="새로고침">🔄</button>
          <span id="arInfo" style="margin-left:auto; font-size:12.5px; color:#5a6b7a"></span>
        </div>
        <div class="sv-list" id="arWrap" style="max-height:max(440px, 52vh)">
          <table>
            <colgroup><col style="width:30%"><col style="width:15%"><col style="width:15%"><col style="width:16%"><col style="width:12%"><col style="width:12%"></colgroup>
            <thead><tr><th>거래처</th><th>매출</th><th>수금</th><th>미수(잔고)</th><th>마지막 수금</th><th>경과</th></tr></thead>
            <tbody id="arList"><tr><td colspan="6" class="sv-msg">읽는 중…</td></tr></tbody>
          </table>
        </div>
        <div style="font-size:11.5px; color:#5a6b7a; margin-top:6px">※ 매출 = 정산서 + 판매전표 + 발주 등록(토더·대상·동원) − 매출DC · 수금 = 수금 전표(할인 포함) · 미수 = 매출 − 수금 (거래처별 채권·채무 화면과 같은 식). 경과 = 마지막 수금일(없으면 마지막 매출일)부터 오늘까지.</div>
      </div>
    </div>

    <%-- 원장 일자를 누르면 여기에 그 날 매출품목이 펼쳐진다 (2026-07-31 요청).
         원천은 원장 금액과 같다(selectCustDayDetail) — 정산서 매출 + 판매전표 명세.
         수금등록에는 명세 그리드가 없으므로 '보여주기'만 한다(불러오기 없음). --%>
    <div class="sv-card" id="svDayCard" style="display:none">
      <div style="display:flex; align-items:center; gap:8px; margin-bottom:8px">
        <b>매출품목</b> <span id="svDayTitle" style="color:#137a6c; font-weight:700">—</span>
        <span style="margin-left:auto; font-size:12.5px">합계 <b id="svDaySum" style="color:#c0392b">0</b></span>
        <span class="sv-btn" style="cursor:pointer" onclick="svDayClose()">✕ 닫기</span>
      </div>
      <div class="sv-list" id="svDayWrap" style="max-height:max(300px, 34vh)">
        <%-- 표를 칸 폭에 맞춰 고정 — 품목명이 길어도 옆으로 밀리지 않고 「…」로 줄여, 금액 칸이 늘 보인다 (2027-01-01 「품목명 조금 줄이기 합계보이게」).
             줄인 품목명은 마우스를 대면 전체가 뜬다 --%>
        <table id="svDayTb" style="table-layout:fixed; width:100%; min-width:0">
          <colgroup><col style="width:98px"><col style="width:160px"><col style="width:108px"><col><col style="width:44px"><col style="width:64px"><col style="width:80px"></colgroup>
          <thead><tr><th>구분</th><th>전표·발주</th><th>품목코드</th><th>품목명</th><th>수량</th><th>단가</th><th>금액</th></tr></thead>
          <tbody id="svDayBody"></tbody>
        </table>
      </div>
    </div>
    </div><!-- /우측 열 -->
  </div>
</div>

<!-- 거래처 선택 팝업 -->
<div class="sv-pop" id="svCustPop">
  <div class="box">
    <div class="hd">거래처 선택
      <input type="text" id="svCustQ" placeholder="거래처명·코드·별칭·대표자" style="flex:1; height:30px; border:1px solid var(--sv-bd); border-radius:6px; padding:0 8px" oninput="svCustRender()">
      <%-- 매출 거래처만 (2026-10-19 「수금등록도 같은 식으로」 — 지급등록은 매입만, 여기는 매출만). [전체]로 끄면 모두 --%>
      <button class="sv-btn" id="svVenAllBtn" onclick="svVenAll(!_venAll)" title="평소엔 거래유형이 매출(또는 미지정)인 거래처만 보입니다 — 누르면 매입 거래처까지 전부" style="margin-left:6px">전체</button>
    </div>
    <div class="bd"><table><thead><tr><th style="width:90px">코드</th><th>거래처명</th><th style="width:84px">거래유형</th><th style="width:130px">별칭</th><th style="width:100px">대표자</th><th style="width:90px">담당사원</th></tr></thead>
      <tbody id="svCustBody"></tbody></table></div>
    <div class="ft"><button class="sv-btn" onclick="svCustClose()">닫기</button></div>
  </div>
</div>

<script>
var CTX = '${pageContext.request.contextPath}';
var GB = 'RCV';            // 이 화면은 수금. 지급 화면(payReg.jsp)은 'PAY' 만 다르다
var _list = [], _vendors = [], _cur = null, _curNet = 0, _balNow = 0;

function n(v){ var x = Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x) ? x : 0; }
function fmt(v){ return Math.round(n(v)).toLocaleString(); }
function esc(s){ return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function today(){ var d=new Date(); return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
function fmtDt(s){ s=String(s||''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; }
function post(url, body, isJson){
  return fetch(CTX+url, { method:'POST', credentials:'same-origin',
    headers:{'Content-Type': isJson?'application/json':'application/x-www-form-urlencoded'},
    body: isJson ? JSON.stringify(body) : body });
}
/* 메시지 — 로그인 화면과 같은 공통 컴포넌트(asset/js/ui-message.js) */
function swOk(m){ if(window._alertBox) return _alertBox(m,{icon:'✅'}); alert(m); }
function swErr(m){ if(window._alertBox) return _alertBox(m,{icon:'❌',okColor:'red'}); alert(m); }
function swConfirm(m, okText){
  return new Promise(function(res){
    if(!window._confirmBox){ res(confirm(String(m).replace(/<br\s*\/?>/gi,'\n'))); return; }
    _confirmBox({ msg:m, icon:'❓', okText:okText||'확인', onOk:function(){res(true);}, onCancel:function(){res(false);} });
  });
}
/* ★마감 확정된 달 확인창 (2026-09-16 P2-g) — 거래처별 채권·채무에서 [🔒 이 달 마감 확정]한 달의 전표를 저장·삭제하면
     막지 않고 한 번 묻는다(사용자 방침 「메시지 처리」). 확정 당시 받을금액(스냅샷)과 달라진다는 것을 알리는 것이 목적.
     마감 정보를 못 읽으면(옛 서버 등) 조용히 통과 — 저장은 되어야 한다. 판매등록(salesReg)의 saClosedAsk 와 같은 규칙. */
function svClosedAsk(dts, what){
  var yms={}; (dts||[]).forEach(function(d){ d=String(d||'').replace(/-/g,''); if(d.length>=6) yms[d.slice(0,4)+'-'+d.slice(4,6)]=1; });
  var ks=Object.keys(yms).sort(); if(!ks.length) return Promise.resolve(true);
  return post('/mangr/settleCloseInfo.do','settleGb=RCV').then(function(r){ return r.json(); })
    .then(function(j){
      var closed={}; ((j&&j.closed)||[]).forEach(function(c){ var y=String(c.closeYm||''); closed[y.slice(0,4)+'-'+y.slice(4,6)]=1; });
      var hit=ks.filter(function(k){ return closed[k]; });
      if(!hit.length) return true;
      return swConfirm('<b>'+hit.join(', ')+'</b> 은 <b>마감 확정</b>된 달입니다.<br><span style="font-size:13px;color:#3d4d5c">그대로 '+what+'하면 확정 당시 받을금액과 달라집니다.<br>(거래처별 채권·채무 ▸ 월별 이력에 차이가 표시됩니다)</span>', '그래도 '+what);
    })
    .catch(function(){ return true; });
}

(function init(){
  document.getElementById('svDt').value = today();
  var d = new Date(); d.setMonth(d.getMonth()-2);
  document.getElementById('svFrom').value = d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-01';
  document.getElementById('svTo').value = today();
  svLoadMasters();
  svNew(); svLoad();
  /* 거래처 칸 입력검색 — 고르는 동작은 팝업과 같은 svCustPick() 을 그대로 탄다(잔고·원장·담당자 갱신 포함).
     _vendors 는 위 조회가 나중에 채우므로 배열이 아니라 '함수'로 넘긴다. */
  _vendorPick(document.getElementById('svCustNm'), {
    list   : function(){ return _vendors; },
    onPick : function(o){ svCustPick(o.vendorCd); },
    onClear: function(){ svMgrMe(); svBal(''); svLedger(''); }
  });
})();

/* ── 입력 ── */
function svNew(){
  _cur = null; _curNet = 0;
  document.getElementById('svCustNm').value=''; document.getElementById('svCustNm').dataset.cd='';
  svMgrMe();
  document.getElementById('svAmt').value='0'; document.getElementById('svDc').value='0';
  document.getElementById('svSaleDc').value='0';
  document.getElementById('svRemark').value='';
  /* 입금구분 첫 값 = 회사 설정 「수금 기본 유형」 (기준정보관리 ▸ 회사 정보 수정 「기능」, 2026-09-11).
     종전에는 svNew 가 이 칸을 안 건드려 직전에 고른 구분이 남았다. */
  var pg = (window.konetSet && konetSet.f('rcvPayGb')) || '';
  if (pg && [].some.call(document.getElementById('svPayGb').options, function(o){ return o.value === pg; }))
    document.getElementById('svPayGb').value = pg;
  _balNow = 0;
  document.getElementById('svBal').textContent='0';
  document.getElementById('svBalAfter').textContent='0';
  document.getElementById('svState').textContent='신규 전표';
  svCalc(); svNextNo(); svLedger(''); svBalBtnUpd();
  Array.prototype.forEach.call(document.querySelectorAll('#svListBody tr'), function(tr){ tr.classList.remove('on'); });
  svFocusCust();                     // 신규는 거래처부터(2026-08-04)
}
function svNextNo(){
  var dt = document.getElementById('svDt').value;
  if (!dt || _cur) return;
  post('/mangr/settleNextNo.do','trxGb='+GB+'&trxDt='+encodeURIComponent(dt))
    .then(function(r){return r.json();}).then(function(j){ document.getElementById('svNo').value=(j&&j.data)||'0001'; })
    .catch(function(){ document.getElementById('svNo').value='0001'; });
}
/* 「수금 후 잔고」 줄의 폭을 아래 수금액 칸의 오른쪽 끝에 맞춘다 (2027-01-01) */
function svAfterFit(){
  var d=document.getElementById('svAfterLine'), a=document.getElementById('svAmt'); if(!d || !a) return;
  var w=a.getBoundingClientRect().right - d.getBoundingClientRect().left;
  if(w > 120) d.style.width = Math.round(w)+'px';
}
window.addEventListener('load', svAfterFit); window.addEventListener('resize', svAfterFit); setTimeout(svAfterFit, 300);

function svCalc(){
  var a = n(document.getElementById('svAmt').value), d = n(document.getElementById('svDc').value);
  var s = n(document.getElementById('svSaleDc').value);
  document.getElementById('svTot').value = fmt(a + d);
  /* 현잔고(_balNow)에는 선택 중인 전표가 이미 들어 있다. 그래서 저장된 값(_curNet)을
     되돌린 뒤 화면 값을 얹어야 '수금 후 잔고' 가 두 번 반영되지 않는다. */
  document.getElementById('svBalAfter').textContent = fmt(_balNow + _curNet - (a + d + s));
}
/* 저장 뒤 화면 — 거래처와 원장은 그대로 두고 입력만 비운다 (2026-08-01).
   종전에는 svNew() 가 거래처까지 지워서, 방금 넣은 수금이 잔고·원장에 어떻게 반영됐는지
   보려면 목록에서 그 전표를 다시 눌러야 했다. 그런데 목록 클릭은 '수정 중' 진입이라
   저장하자마자 수정 모드로 들어가 버리는 이상한 흐름이 됐다. */
function svNewKeep(){
  var c = document.getElementById('svCustNm'), cd = c.dataset.cd || '';
  if(!cd){ svNew(); return; }
  _cur = null; _curNet = 0;
  document.getElementById('svAmt').value='0'; document.getElementById('svDc').value='0';
  document.getElementById('svSaleDc').value='0';
  document.getElementById('svRemark').value='';
  document.getElementById('svState').textContent='신규 전표 — '+c.value;
  svCalc(); svNextNo();
  svBal(cd); svLedger(cd);          // 방금 저장분이 반영된 잔고·원장을 다시 읽는다
  Array.prototype.forEach.call(document.querySelectorAll('#svListBody tr'), function(tr){ tr.classList.remove('on'); });
  svFocusAmt();                     // 같은 거래처로 이어 넣으니 금액칸으로(2026-08-04)
}
function svSave(){
  var cd = document.getElementById('svCustNm').dataset.cd||'';
  if (!cd) { swErr('거래처를 선택하세요.'); return; }
  var a = n(document.getElementById('svAmt').value), d = n(document.getElementById('svDc').value);
  var s = n(document.getElementById('svSaleDc').value);
  if (a === 0 && d === 0 && s === 0) { swErr('수금액·할인액·매출할인 중 하나는 입력하세요.'); return; }
  var dto = {
    trxSeq: _cur ? _cur.trxSeq : null, trxGb: GB,
    trxDt: document.getElementById('svDt').value, trxNo: document.getElementById('svNo').value,
    payGb: document.getElementById('svPayGb').value,
    acctNm: document.getElementById('svAcct').value, acctCd: '',
    custCd: cd, custNm: document.getElementById('svCustNm').value,
    mgrCd: document.getElementById('svMgrNm').dataset.cd||'', mgrNm: document.getElementById('svMgrNm').value,
    amt: a, dcAmt: d, saleDcAmt: s, totAmt: a + d,
    remark: document.getElementById('svRemark').value
  };
  /* ★ 목록에서 지난 전표를 누르면 화면이 '수정 중' 이 된다 — 그 상태로 저장하면
       새 수금이 아니라 그 전표를 덮어쓴다. 눈에 잘 안 띄는 차이라 저장 전에 한 번 묻는다. */
  var askEdit = function(){ return _cur
    ? swConfirm('지난 전표를 <b>수정</b>합니다 — '+fmtDt(_cur.trxDt)+' / '+_cur.trxNo
              + '<br><span style="font-size:13px;color:#3d4d5c">새 수금이 아니라 이 전표를 덮어씁니다.</span>', '수정')
    : Promise.resolve(true); };
  /* ★마감 확정된 달이면 먼저 묻고(2026-09-16), 그다음 수정 확인 — 창 두 개가 겹치지 않게 차례로(수정 전 날짜도 본다) */
  svClosedAsk([dto.trxDt].concat(_cur ? [_cur.trxDt] : []), '저장').then(function(ok0){ return ok0 ? askEdit() : false; }).then(function(ok){
    if(!ok) return;
    var edit = !!_cur;
    post('/mangr/settleSave.do', dto, true)
      .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; }); })
      .then(function(){
        /* 무엇이 저장됐는지 분명히 — '저장했습니다' 만으로는 신규인지 수정인지 알 수 없다 */
        swOk(edit ? ('전표를 수정했습니다 — '+dto.trxDt+' / '+dto.trxNo)
                  : ('새 수금 전표로 저장했습니다 — '+dto.trxDt+' / '+dto.trxNo));
        svNewKeep(); svLoad(); arLoad(true); _ssLoaded=false; if(_arTab==='ss') ssLoad(true);
      })
      .catch(function(e){ swErr('저장에 실패했습니다.<br><span style="font-size:13px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
  });
}
function svDelete(){
  /* 행 클릭은 '거래처 선택'이라 _cur 가 안 잡힌다 — 삭제할 전표는 [수정] 으로 불러와야 한다 */
  if (!_cur) { swErr('삭제할 전표를 먼저 불러오세요.<br><span style="font-size:13px;color:#3d4d5c">아래 목록에서 그 줄의 [수정] 버튼을 누르세요.</span>'); return; }
  svClosedAsk([_cur.trxDt], '삭제').then(function(ok0){ return ok0 ? swConfirm('이 수금 전표를 삭제할까요?', '삭제') : false; }).then(function(ok){
    if(!ok) return;
    post('/mangr/settleDelete.do', { trxSeq:_cur.trxSeq }, true)
      .then(function(r){ if(!r.ok) return r.text().then(function(t){ throw new Error(t); }); swOk('삭제했습니다.'); svNewKeep(); svLoad(); arLoad(true); _ssLoaded=false; if(_arTab==='ss') ssLoad(true); })
      .catch(function(e){ swErr('삭제에 실패했습니다.<br><span style="font-size:13px;color:#3d4d5c">'+esc(e.message)+'</span>'); });
  });
}
function svReload(){ svLoadMasters(); svLoad(); var cd=document.getElementById('svCustNm').dataset.cd||''; if(cd){ svBal(cd); } }   // 거래처 목록도 새로(2026-09-13)
/* ★거래처 목록을 «다시 보일 때»·창을 열 때 새로 읽는다 (2026-09-13 「수금·지급·발주서 등록도 같게」 — 매입·판매등록과 같은 규칙)
     셸 iframe 은 로그아웃 전까지 그대로라, 화면을 열 때 한 번만 읽으면 다른 화면에서 고친 거래처(이름·담당자…)가 안 보였다.
     읽는 때 = 화면을 열 때 · 🔄 새로고침 · 거래처 창을 열 때 · 셸이 이 화면을 다시 보여 줄 때(konetShown, 3초 안 중복은 한 번만).
     도착하면 열려 있는 거래처 창을 그 자리에서 다시 그린다. 이미 고른 거래처·입력 중인 전표는 건드리지 않는다. */
function svLoadMasters(){
  post('/vendor/selectVendorMst.do','').then(function(r){return r.json();}).then(function(j){ _vendors=(j&&j.data)||[]; svCustRefreshed(); ssTabShow(); if(_arTab==='ss' && _ssLoaded) ssRender(); }).catch(function(){});
}
var _svMastersAt=0;
window.konetShown=function(){
  if(Date.now()-_svMastersAt<3000) return;
  _svMastersAt=Date.now();
  svLoadMasters();
};

/* ── 목록 (5행 고정 + 자동 스크롤) ── */
var LIST_ROWS = 5, _lShown = 0, _lBound = false;
/* 거래처 검색어가 통합 묶음(대표·소속 이름/코드)에 걸리면 그 묶음 — [대표코드, 소속코드…] · 아니면 null (2026-11-05) */
function svGrpByFind(f){ f=String(f||'').toLowerCase().replace(/\s+/g,''); if(!f) return null;
  var gs=arGroups(); for(var i=0;i<gs.length;i++){ var g=gs[i], names=[g.mainNm||'', g.mainCd].concat((g.members||[]).map(function(m){ return m.nm||''; }), (g.members||[]).map(function(m){ return String(m.cd||m); }));
    if(names.some(function(x){ return String(x||'').toLowerCase().replace(/\s+/g,'').indexOf(f)>=0; })) return { main:String(g.mainCd), nm:g.mainNm||g.mainCd, codes:arGroupCodes(g.mainCd) }; }
  return null; }
function svGrpOfCd(cd){ cd=String(cd||''); var gs=arGroups(); for(var i=0;i<gs.length;i++){ var c=arGroupCodes(gs[i].mainCd); if(c.indexOf(cd)>=0) return { main:String(gs[i].mainCd), nm:gs[i].mainNm||gs[i].mainCd, codes:c }; } return null; }
var _lGrp=null;   /* 지금 목록이 통합 묶음으로 걸러진 것이면 그 묶음 */
function svLoad(){
  var find=document.getElementById('svFind').value, grp=svGrpByFind(find); _lGrp=grp;
  var b = 'trxGb='+GB
        + '&fromDt='+encodeURIComponent(document.getElementById('svFrom').value)
        + '&toDt='+encodeURIComponent(document.getElementById('svTo').value)
        + '&payGb='+encodeURIComponent(document.getElementById('svFPayGb').value)
        + '&findData='+encodeURIComponent(grp?'':find);   /* 묶음이면 이름으로 안 거르고 받아서 코드로 거른다 (2026-11-05) */
  document.getElementById('svListBody').innerHTML='<tr><td colspan="11" class="sv-msg">조회 중…</td></tr>';
  post('/mangr/settleList.do', b).then(function(r){return r.json();}).then(function(j){
    _list=(j&&j.data)||[]; if(grp) _list=_list.filter(function(o){ return grp.codes.indexOf(String(o.custCd))>=0; }); svListRender();
  }).catch(function(e){ document.getElementById('svListBody').innerHTML='<tr><td colspan="11" class="sv-msg" style="color:#c0392b">조회 오류</td></tr>'; });
}
function svRowHtml(o,i){
  return '<tr onclick="svPickCust('+i+')" title="클릭 → 이 거래처를 골라 새 수금 전표로">'
    + '<td><button class="sv-btn" style="height:24px;padding:0 8px;font-size:12px" title="이 전표를 불러와 고칩니다"'
    +   ' onclick="event.stopPropagation();svEdit('+i+')">수정</button></td>'
    + '<td>'+esc(fmtDt(o.trxDt))+' '+esc(String(o.regDttm||'').slice(11,16))+'</td>'
    + '<td>'+esc(o.trxNo)+'</td><td style="color:#5a6b7a; font-size:12.5px">'+esc(o.custCd)+'</td><td style="text-align:left">'+esc(o.custNm)+(function(){ var g=svGrpOfCd(o.custCd); return g?'<span class="ar-grp" title="통합 묶음 — 대표 '+esc(g.nm)+'">통합</span>':''; })()+'</td><td>'+esc(o.mgrNm)+'</td>'   /* 거래처 코드 (2026-10-19) · 통합 표 (2026-11-05) */
    + '<td>'+esc(o.payGb)+'</td><td class="num">'+fmt(o.amt)+'</td><td class="num">'+fmt(o.dcAmt)+'</td>'
    + '<td>'+esc(o.regUser)+'</td><td style="text-align:left">'+esc(o.remark)+'</td></tr>';
}
/* ★수금 내역이 없는 거래처도 «원장»을 볼 수 있게 (2026-12-31 사용자 「수금 내역없으면 원장 볼수가 없음」) —
     원장은 목록 줄을 눌러야 떴는데, 아래 검색칸에 거래처명을 넣어 조회한 결과가 0건이면 누를 줄이 없었다.
     ⇒ 검색한 이름에 맞는 거래처가 하나면 곧바로 그 거래처를 골라 원장·현잔고를 보이고(위 거래처 칸이 비어 있고 수정 중이 아닐 때만),
        여럿이면 「전표가 없습니다」 밑에 거래처 단추를 늘어놓는다 — 누르면 svCustPick() (위 [거래처] 로 고른 것과 같다). */
function svNoRowCust(){
  var q=String(document.getElementById('svFind').value||'').replace(/\s+/g,'').toLowerCase(); if(!q) return '';
  var hit=(_vendors||[]).filter(function(v){ return String(v.vendorNm||'').replace(/\s+/g,'').toLowerCase().indexOf(q)>=0 || String(v.vendorCd||'').toLowerCase()===q; });
  if(!hit.length) return '';
  var c=document.getElementById('svCustNm');
  if(hit.length===1 && !_cur && !(c.dataset.cd||'')){
    var o=hit[0]; c.value=o.vendorNm||''; c.dataset.cd=o.vendorCd||''; svBal(o.vendorCd); svLedger(o.vendorCd);
    return '<div style="margin-top:6px;color:#0f6b5e">「'+esc(o.vendorNm)+'」 의 원장을 오른쪽에 보였습니다.</div>';
  }
  return '<div style="margin-top:8px;color:#3d4d5c">원장을 볼 거래처를 누르세요'+(hit.length>12?' (맞는 거래처 '+hit.length+'곳 중 12곳 — 이름을 더 적으면 줄어듭니다)':'')+'</div><div style="margin-top:6px">'
    + hit.slice(0,12).map(function(o,k){ return '<button class="sv-btn" style="height:26px;margin:2px 3px;font-size:12.5px" title="이 거래처를 골라 원장·현잔고를 봅니다" onclick="svCustPick(\''+esc(String(o.vendorCd)).replace(/'/g,'')+'\')">'+esc(o.vendorNm)+' <span style="color:#8a97a3">'+esc(o.vendorCd)+'</span></button>'+((k+1)%5===0?'<br>':''); }).join('')+'</div>';
}
function svListRender(){
  document.getElementById('svTotal').textContent = _list.length;
  var tb = document.getElementById('svListBody');
  if(!_list.length){ tb.innerHTML='<tr><td colspan="11" class="sv-msg">전표가 없습니다.'+svNoRowCust()+'</td></tr>'; _lShown=0; svPager(); svSum(); return; }
  _lShown = Math.min(LIST_ROWS, _list.length);
  tb.innerHTML = _list.slice(0,_lShown).map(function(o,i){ return svRowHtml(o,i); }).join('');
  svBind(); svPager(); svSum();
  svListFill();
}
/* ★목록 칸이 5줄보다 높으면 스크롤이 안 생겨 「아래로 스크롤하면 이어서」가 영영 안 돈다 (2026-11-09 사용자 「다안보옴」 — 5 / 28건에서 멈춤).
     ⇒ 칸이 찰 때까지 더 붙인다(판매등록 saListFill 과 같은 규칙). 창 크기·목록 칸 높이(끌기 손잡이)가 바뀌어도 다시 채운다. */
function svListFill(){
  var w = document.getElementById('svListWrap');
  if(!w) return;
  var guard = 0;
  while(_lShown < _list.length && w.scrollHeight <= w.clientHeight + 4 && guard++ < 200) svMore();
}
window.addEventListener('resize', svListFill);
(function(){ var w = document.getElementById('svListWrap'); if(w && window.ResizeObserver) new ResizeObserver(svListFill).observe(w); })();
function svMore(cnt){
  if(_lShown >= _list.length) return;
  var to = Math.min(_lShown + (cnt||LIST_ROWS), _list.length), h='';
  for(var i=_lShown;i<to;i++) h += svRowHtml(_list[i], i);
  document.getElementById('svListBody').insertAdjacentHTML('beforeend', h);
  _lShown = to; svPager();
}
function svBind(){
  var w = document.getElementById('svListWrap'); if(!w||_lBound) return; _lBound=true;
  w.addEventListener('scroll', function(){
    if(_lShown >= _list.length) return;
    if(w.scrollTop + w.clientHeight >= w.scrollHeight - 30) svMore();
  });
}
function svPager(){
  var el = document.getElementById('svPager');
  if(_lShown >= _list.length){
    el.innerHTML = _list.length > LIST_ROWS ? '<span style="color:#5a6b7a;font-size:12.5px">총 '+_list.length+'건 — 모두 표시됨</span>' : '';
    return;
  }
  el.innerHTML = '<span style="color:#5a6b7a;font-size:12.5px">'+_lShown+' / <b>'+_list.length+'</b>건'
    + ' <span style="color:#5a6b7a">— 아래로 스크롤하면 이어서 나옵니다</span></span>'
    + ' <button class="sv-btn" style="height:24px;margin-left:8px;font-size:12px" onclick="svMore('+_list.length+')">모두 표시</button>';
}
function svSum(){
  var p=0,d=0; _list.forEach(function(o){ p+=n(o.amt); d+=n(o.dcAmt); });
  document.getElementById('sPay').textContent=fmt(p);
  document.getElementById('sDc').textContent=fmt(d);
  svGrpSum();
}
/* 목록 밑 통합 묶음 소계 — 목록에 묶음 거래처 전표가 있으면 묶음마다 「대표 통합 n곳 : 수금 합계 (대표 a · 소속 b …)」 (2026-11-05) */
function svGrpSum(){
  var box=document.getElementById('svGrpSum'), anchor=document.getElementById('svSumBox'); if(!anchor) return;
  if(!box){ box=document.createElement('div'); box.id='svGrpSum'; box.style.cssText='padding:4px 10px 2px; font-size:12.5px; color:#3d4d5c; display:none'; anchor.parentNode.insertBefore(box, anchor.nextSibling); }
  var by={}, ord=[];
  _list.forEach(function(o){ var g=svGrpOfCd(o.custCd); if(!g) return; var G=by[g.main]; if(!G){ G=by[g.main]={ nm:g.nm, codes:g.codes, amt:0, dc:0, each:{} }; ord.push(g.main); }
    G.amt+=n(o.amt); G.dc+=n(o.dcAmt); var k=String(o.custCd); var e=G.each[k]=G.each[k]||{ nm:o.custNm, amt:0 }; e.amt+=n(o.amt); });
  if(!ord.length){ box.style.display='none'; box.innerHTML=''; return; }
  box.style.display=''; box.innerHTML=ord.map(function(k){ var G=by[k]; return '<div><span class="ar-grp" style="margin:0 6px 0 0">통합 '+G.codes.length+'곳</span><b>'+esc(G.nm)+'</b> 수금 소계 <b style="color:#0f6b5e">'+fmt(G.amt)+'</b>'+(G.dc?' · 할인 '+fmt(G.dc):'')
    +' <span style="color:#5a6b7a">( '+Object.keys(G.each).map(function(c){ return esc(G.each[c].nm)+' '+fmt(G.each[c].amt); }).join(' · ')+' )</span>'+(_lGrp&&_lGrp.main===k?' <span style="color:#8a4c0d">— 거래처 검색이 묶음이라 소속 전표를 함께 보입니다</span>':'')+'</div>'; }).join('');
}
/* 목록 행 클릭 = '이 거래처를 고른다' (2026-08-01 사용자 확정).
   거래처·담당자만 가져오고 화면은 신규 전표 상태를 지킨다 — 수금일자는 오늘, 금액은 0.
   우측 원장·현잔고가 그 거래처로 바뀌므로, 잔고가 있으면 [잔고 수금] 으로 바로 이어진다.
   ★지난 전표를 고치는 것은 행 안의 [수정] 버튼(svEdit) 으로만 — 실수로 덮어쓰지 않게 갈라 놓았다. */
function svPickCust(i){
  var o=_list[i]; if(!o) return;
  _cur = null; _curNet = 0;
  var c=document.getElementById('svCustNm'); c.value=o.custNm||''; c.dataset.cd=o.custCd||'';
  svMgrMe();   /* 복사 = 새 전표 → 로그인 사용자 */
  document.getElementById('svDt').value = today();
  document.getElementById('svAmt').value='0'; document.getElementById('svDc').value='0';
  document.getElementById('svSaleDc').value='0';
  document.getElementById('svRemark').value='';
  document.getElementById('svState').textContent='신규 전표 — '+(o.custNm||'');
  svCalc(); svNextNo(); svBal(o.custCd); svLedger(o.custCd);
  Array.prototype.forEach.call(document.querySelectorAll('#svListBody tr'), function(tr,k){ tr.classList.toggle('on', k===i); });
}
/* 지난 전표 수정 — 종전의 행 클릭 동작. 이제는 [수정] 버튼으로만 들어온다. */
function svEdit(i){
  var o=_list[i]; if(!o) return;
  _cur = o; _curNet = n(o.amt) + n(o.dcAmt) + n(o.saleDcAmt);
  document.getElementById('svDt').value = fmtDt(o.trxDt);
  document.getElementById('svNo').value = o.trxNo;
  document.getElementById('svPayGb').value = o.payGb||'무통장입금';
  document.getElementById('svAcct').value = o.acctNm||'';
  var c=document.getElementById('svCustNm'); c.value=o.custNm||''; c.dataset.cd=o.custCd||'';
  var m=document.getElementById('svMgrNm'); m.value=o.mgrNm||''; m.dataset.cd=o.mgrCd||'';
  document.getElementById('svAmt').value = n(o.amt);
  document.getElementById('svDc').value = n(o.dcAmt);
  document.getElementById('svSaleDc').value = n(o.saleDcAmt);
  document.getElementById('svRemark').value = o.remark||'';
  document.getElementById('svState').textContent = '수정 중 — '+fmtDt(o.trxDt)+' / '+o.trxNo;
  svCalc(); svBal(o.custCd); svLedger(o.custCd);
  Array.prototype.forEach.call(document.querySelectorAll('#svListBody tr'), function(tr,k){ tr.classList.toggle('on', k===i); });
}

/* ── 거래처 ── */
/* 거래처 코드 칸 — svCustNm 의 data-cd 가 바뀔 때마다(고르기·목록 클릭·수정·새로고침 어느 길이든) 따라 적는다 (2026-10-19) */
(function svCustCdWatch(){
  var v=document.getElementById('svCustNm'), c=document.getElementById('svCustCd'); if(!v||!c) return;
  var sync=function(){ c.value=v.dataset.cd||''; };
  if(window.MutationObserver) new MutationObserver(sync).observe(v, { attributes:true, attributeFilter:['data-cd'] });
  v.addEventListener('input', function(){ setTimeout(sync, 0); }); sync();
})();
function svCustOpen(){ document.getElementById('svCustPop').classList.add('on'); document.getElementById('svCustQ').value=''; svCustRender(); svLoadMasters(); }
function svCustClose(){ document.getElementById('svCustPop').classList.remove('on'); }
/* 새로 읽은 거래처 목록이 도착했을 때 — 창이 열려 있으면 그 자리에서 다시 그린다(닫혀 있으면 아무 일 없음) */
function svCustRefreshed(){ var p=document.getElementById('svCustPop'); if(p && p.classList.contains('on')) svCustRender(); }
/* 거래처 고르기 — 매출(또는 미지정) 거래처만 보이고, 같은 이름이 둘 이상이면 ⚠ 를 붙인다 (2026-10-19, 지급등록과 같은 식)
     거래유형이 비어 있는 예전 거래처는 그대로 보여 준다. [전체]를 켜면 모두 보인다. */
var _venAll=false;
function svVenAll(on){ _venAll=!!on; var b=document.getElementById('svVenAllBtn'); if(b){ b.textContent=_venAll?'전체 ✔':'전체'; b.style.background=_venAll?'#137a6c':''; b.style.color=_venAll?'#fff':''; } svCustRender(); }
function svVenFit(o){ if(_venAll) return true; var g=String((o&&o.vendorGb)||''); return !g || g.indexOf('매출')>=0; }
function svCustRender(){
  var q=(document.getElementById('svCustQ').value||'').toLowerCase();
  var cnt={}; _vendors.forEach(function(o){ var k=String(o.vendorNm||'').trim(); cnt[k]=(cnt[k]||0)+1; });
  var l=_vendors.filter(function(o){ if(!svVenFit(o)) return false; if(!q) return true;
    return [o.vendorCd,o.vendorNm,o.alias,o.ceoNm,o.mgrNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; }); }).slice(0,200);
  document.getElementById('svCustBody').innerHTML = l.length ? l.map(function(o){
    var gb=String(o.vendorGb||''), dup=(cnt[String(o.vendorNm||'').trim()]||0)>1;
    return '<tr class="pick" onclick="svCustPick(\''+esc(o.vendorCd)+'\')"><td>'+esc(o.vendorCd)+'</td>'
         + '<td style="text-align:left">'+esc(o.vendorNm)+(dup?' <span style="font-size:11px; font-weight:800; color:#9a4b00; background:#fff1e0; border:1px solid #f0c9a4; border-radius:6px; padding:0 5px" title="같은 이름의 거래처가 '+cnt[String(o.vendorNm||'').trim()]+'개 있습니다 — 코드·거래유형을 보고 고르세요">⚠ 같은 이름 '+cnt[String(o.vendorNm||'').trim()]+'개</span>':'')+'</td>'
         + '<td><span style="display:inline-block; padding:1px 7px; border-radius:10px; font-size:11.5px; font-weight:800; '+(gb?(gb.indexOf('&')>=0?'background:#eef0ff; color:#3f43a8':(gb.indexOf('매출')>=0?'background:#e6f4f1; color:#137a6c':'background:#fdecec; color:#c0392b')):'background:#f2f4f6; color:#8a97a4')+'">'+esc(gb||'미지정')+'</span></td>'
         + '<td>'+esc(o.alias)+'</td><td>'+esc(o.ceoNm)+'</td><td>'+esc(o.mgrNm)+'</td></tr>';
  }).join('') : '<tr><td colspan="6" class="sv-msg">'+(_venAll?'검색 결과가 없습니다.':'매출 거래처 중에는 없습니다 — [전체]를 켜면 매입 거래처까지 보입니다.')+'</td></tr>';
}
/* 담당자 = 저장하는 로그인 사용자 (2026-11-11 사용자 「로그인 사용자로 바꿔줘요」) — 거래처 담당자는 더 이상 안 옮긴다. 서버(save 관문)가 새 전표엔 로그인 사용자를, 고친 전표엔 원래 담당자를 지킨다 */
function svMgrMe(){ var m=document.getElementById('svMgrNm'); m.value='${sessionScope.s_user_nm}'; m.dataset.cd='${sessionScope.s_user_id}'; }
function svCustPick(cd){
  var o=_vendors.filter(function(x){ return String(x.vendorCd)===String(cd); })[0]; if(!o) return;
  var c=document.getElementById('svCustNm'); c.value=o.vendorNm||''; c.dataset.cd=o.vendorCd||'';
  svCustClose(); svBal(o.vendorCd); svLedger(o.vendorCd);
  svFocusAmt();                     // 거래처를 고르면 곧바로 금액 입력으로(2026-08-04)
}
/* 현잔고 = 매출 − 매출할인(DC) − 수금 − 할인 누계 (미수 잔액) */
/* 개별입금 — 체크돼 있으면 통합 묶음이어도 고른 거래처 한 곳만 (2026-12-31). 묶음이 아닌 거래처에서는 체크칸을 숨긴다 */
var _solo=false;   /* 체크칸은 뺐다(2026-12-31 「개별입금 제거」) — 삼성 미수현황·미수 현황의 소속 줄에서 고르면 켜지고, 그 밖에는 묶음 설정(출고장별 수금)을 따른다 */
function svSolo(){ return _solo; }
/* ★개별입금의 «기본값» (2026-12-31 사용자 「삼성은 출고장별 잔고수금」 — 미수 현황에서 삼성웰스토리 평택을 눌렀는데 잔고 수금이 통합 8곳 금액이었다)
     · 거래처가 바뀔 때 : 그 묶음이 「출고장별 수금」(거래처 통합 화면의 체크 · solo)이면 체크, 아니면 해제.
     · 미수 현황에서 누른 줄(_soloNext) : 소속 줄(└) = 체크 · 통합 줄 = 해제 — 묶음 설정보다 먼저다.
     그 뒤에는 사람이 체크칸을 고친 대로 둔다(같은 거래처를 다시 읽을 때 덮지 않는다) */
var _soloCd=null, _soloNext=null;
function arGroupSolo(cd){ var c=arGroupCodes(cd); if(c.length<2) return false; var g=arGroups().filter(function(x){ return String(x.mainCd)===c[0]; })[0]; return !!(g && g.solo); }
function svCds(cd){ cd=String(cd||''); var g=arGroupCodes(cd);
  if(_soloNext!==null || cd!==_soloCd){ _solo = g.length>1 && (_soloNext!==null ? _soloNext : arGroupSolo(cd)); _soloNext=null; _soloCd=cd; }
  return (g.length>1 && svSolo()) ? [cd] : g; }
/* ★출고장별 수금 묶음(삼성웰스토리 — 지역마다 사업자가 다르다)의 «소속» 거래처를 고르면
     오른쪽 원장은 통합으로 보여 주되, 왼쪽 현잔고·수금 후 잔고·[잔고 수금] 은 그 지역 한 곳의 금액으로 한다
     (2027-01-01 사용자 「삼성은 통합으로 보여주지만 우리푸드와 달리 지역 사업자가 달라서 잔고수금은 지역별 합계」).
     대표 거래처를 고르면 묶음 전체 · 우리푸드 같은 보통 묶음은 종전대로 통합 금액. 대상 묶음 = ssGroups()(삼성웰스토리 미수현황 탭과 같다) */
function svBalCds(cd){ cd=String(cd||''); var cds=svCds(cd);
  if(cds.length>1 && cd!==cds[0] && ssGroups().some(function(g){ return arGroupCodes(g.mainCd).indexOf(cd)>=0; })) return [cd];
  return cds; }
function svBal(cd){
  if(!cd){ _balNow=0; document.getElementById('svBal').textContent='0'; svCalc(); svBalBtnUpd(); return; }
  /* 통합 묶음의 대표 거래처면 소속 거래처 원장까지 합친다 — 입금이 대표로 같이 들어오므로 (2026-11-05 거래처 통합) */
  var cds=svBalCds(cd);
  Promise.all(cds.map(function(c){ return post('/mangr/custLedger.do','custCd='+encodeURIComponent(c)).then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||[]; }); })).then(function(ls){
    if((document.getElementById('svCustNm').dataset.cd||'')!==String(cd)) return;   // 그새 다른 거래처를 골랐으면 버린다
    var bal=0;
    ls.forEach(function(l){ l.forEach(function(o){ bal += n(o.saleAmt) - n(o.dcAmt) - n(o.rcvAmt) - n(o.discAmt); }); });
    _balNow = bal;
    document.getElementById('svBal').textContent = fmt(bal)+(cds.length>1?' (통합 '+cds.length+'곳)':(arGroupCodes(cd).length>1?' (이 출고장만)':''));
    svCalc();                                // 수금 후 잔고 다시 계산
    svBalBtnUpd();
  }).catch(function(){});
}

/* ── 잔고 수금 (2026-08-01 요청) ────────────────────────
     받을 돈이 남아 있으면 '그 금액을 그대로 수금'하는 것이 보통이다. 그런데 종전에는
     [신규등록] → 거래처를 다시 찾기 → 금액 입력 순서라 손이 많이 갔다.
     이제 목록에서 거래처를 고르면(원장·현잔고가 뜬다) [잔고 수금] 한 번으로
     같은 거래처의 새 전표에 남은 미수가 그대로 올라온다.
     ★저장까지 하지는 않는다 — 금액·일자·구분을 확인하고 [저장]을 누르는 것은 사용자 몫.
       돈이 걸린 화면이라 한 번에 저장되면 되돌리기가 번거롭다. */
function svBalBtnUpd(){
  var b = document.getElementById('svBalBtn'); if(!b) return;
  var cd = document.getElementById('svCustNm').dataset.cd || '';
  var on = !!cd && _balNow > 0;                    // 선수금(음수)·0 이면 숨긴다
  b.style.display = on ? '' : 'none';
  b.textContent = on ? ('잔고 수금 ' + fmt(_balNow)) : '잔고 수금';
}
function svBalTake(){
  var c = document.getElementById('svCustNm'), cd = c.dataset.cd || '';
  if(!cd){ swErr('거래처를 먼저 선택하세요.'); return; }
  if(!(_balNow > 0)){ swErr('남은 미수 잔고가 없습니다.'); return; }
  var bal = _balNow;
  /* 거래처·담당자는 그대로 두고 '새 전표'로 바꾼다 — 목록에서 고른 지난 전표를
     고치는 것이 아니다. _cur 을 먼저 비워야 svNextNo() 가 새 번호를 받아 온다. */
  _cur = null; _curNet = 0;
  document.getElementById('svDt').value = today();
  document.getElementById('svAmt').value = bal;
  document.getElementById('svDc').value = '0';
  document.getElementById('svSaleDc').value = '0';
  document.getElementById('svRemark').value = '';
  document.getElementById('svState').textContent = '잔고 수금 — ' + fmt(bal) + ' 원 · 내용 확인 후 [저장]';
  Array.prototype.forEach.call(document.querySelectorAll('#svListBody tr'), function(tr){ tr.classList.remove('on'); });
  svNextNo(); svCalc();                            // 수금 후 잔고 = 0 이 된다
  var a = document.getElementById('svAmt'); a.focus(); a.select();   // 일부만 받는 경우 바로 고칠 수 있게
}

/* ── 원장 ──
     ★ 원장을 그린 거래처를 따로 들고 있는다(2026-07-31). 저장·신규등록으로 상단 거래처가
       비어도 원장은 그대로 남는다 — 일자 클릭은 '원장에 보이는 거래처' 기준이어야 한다. */
var _lgCd = '';
/* 합계 줄 열 맞춤 — 원장이 길어져 세로 스크롤바가 생기면 스크롤 영역 안의 표만 그만큼 좁아진다.
   합계(.sv-lgfoot)는 스크롤 영역 '밖'이라 그대로 두면 열이 스크롤바 폭만큼 어긋난다.
   열 너비가 비율(%)이라 어긋남이 전 열에 퍼지므로 반드시 맞춰 준다.
   (판매등록 그리드가 가로 스크롤을 맞추는 것과 같은 취지) */
function lgFootPad(){
  var w = document.getElementById('lgWrap'), f = document.getElementById('lgFootWrap');
  if(!w || !f) return;
  f.style.paddingRight = Math.max(0, w.offsetWidth - w.clientWidth) + 'px';
}
window.addEventListener('resize', lgFootPad);

function svLedger(cd){
  _lgCd = cd || '';
  svDayClose();
  var tb=document.getElementById('lgBody');
  document.getElementById('lgCust').textContent = cd ? (document.getElementById('svCustNm').value||cd) : '—';
  if(!cd){ tb.innerHTML='<tr><td colspan="8" class="sv-msg">거래처를 선택하세요.</td></tr>'; document.getElementById('lgFoot').innerHTML=''; return; }
  tb.innerHTML='<tr><td colspan="8" class="sv-msg">불러오는 중…</td></tr>';
  /* 통합 묶음의 대표면 소속 거래처 원장도 같이 받아 날짜순으로 합친다 — 줄마다 거래처 이름(cnm) (2026-11-05) */
  var cds=svCds(cd), grp=cds.length>1, solo=!grp && arGroupCodes(cd).length>1;
  if(solo) document.getElementById('lgCust').textContent=(document.getElementById('svCustNm').value||cd)+' (개별 — 통합 '+arGroupCodes(cd).length+'곳 중 이 거래처만)';
  if(grp) document.getElementById('lgCust').textContent=(cds[0]!==String(cd) ? (arGroupMainNm(cd)||cds[0])+' — '+(document.getElementById('svCustNm').value||cd)+' 포함' : (document.getElementById('svCustNm').value||cd))+' (통합 '+cds.length+'곳)';
  Promise.all(cds.map(function(c){ return post('/mangr/custLedger.do','custCd='+encodeURIComponent(c)).then(function(r){ return r.json(); }).then(function(j){ return ((j&&j.data)||[]).map(function(o){ o.cnm=grp?(function(){ var v=_vendors.filter(function(x){ return String(x.vendorCd)===c; })[0]; return v?v.vendorNm:c; })():''; o.ccd=c; return o; }); }); })).then(function(ls){
    if(_lgCd!==String(cd)) return;   // 그새 다른 거래처를 골랐으면 버린다
    var l=[]; ls.forEach(function(x){ l=l.concat(x); });
    /* 같은 날짜 안에서는 «거래처 통합 화면에서 정한 순서»(대표 먼저, 소속은 저장된 차례) — 종전에는 이름순 (2026-12-31 사용자 「소속 거래처 나열 순서를 정하게」) */
    if(grp) l.sort(function(a,b){ return String(a.dt)<String(b.dt)?-1:(String(a.dt)>String(b.dt)?1:(cds.indexOf(a.ccd)-cds.indexOf(b.ccd))); });
    if(!l.length){ tb.innerHTML='<tr><td colspan="8" class="sv-msg">거래 내역이 없습니다.</td></tr>'; document.getElementById('lgFoot').innerHTML=''; return; }
    var h='', bal=0, mm=null, m=z(), t=z();
    function z(){ return {s:0,d:0,r:0,p:0,y:0,c:0}; }
    function monthRow(){
      if(mm===null) return '';
      return '<tr style="background:#e8f6ec"><td>[월 계]</td><td class="num">'+fmt(m.s)+'</td><td class="num">'+fmt(m.d)
           + '</td><td class="num">'+fmt(m.r)+'</td><td class="num">'+fmt(m.p)+'</td><td class="num">'+fmt(m.y)
           + '</td><td class="num">'+fmt(m.c)+'</td><td></td></tr>';
    }
    l.forEach(function(o){
      var dt=String(o.dt||''), ym=dt.slice(0,6);
      var s=n(o.saleAmt), d=n(o.dcAmt), r=n(o.rcvAmt), p=n(o.purchAmt), y=n(o.payAmt), c=n(o.discAmt);
      if(mm!==null && ym!==mm){ h+=monthRow(); m=z(); }
      mm=ym;
      bal += s - d - r - c;                    // 매출처 잔고 = 매출 − DC − 수금 − 할인
      m.s+=s;m.d+=d;m.r+=r;m.p+=p;m.y+=y;m.c+=c;
      t.s+=s;t.d+=d;t.r+=r;t.p+=p;t.y+=y;t.c+=c;
      /* 일자 줄 클릭 → 아래 카드에 그 날 매출품목. [월 계]·[합 계] 줄은 클릭 대상이 아니다 */
      h += '<tr data-dt="'+esc(dt)+'" data-cd="'+esc(o.ccd||'')+'" data-nm="'+esc(o.cnm||'')+'" onclick="'+(grp?'svLgRow(\''+esc(o.ccd)+'\'); ':'')+'svDayOpen(\''+dt+'\')" title="클릭 → 이 날 매출품목 보기'+(grp?' ('+esc(o.cnm)+')':'')+'">'
         + '<td style="white-space:nowrap">'+(n(o.etcSale)?'<i class="lg-etc" title="판매등록 전표가 아닌 매출 — 발주 등록(대상·동원·토더) 또는 정산서">●</i>':'<i class="lg-etc"></i>')+esc(fmtDt(dt))+(grp?' <span style="color:#5a6b7a; font-size:11.5px">'+esc(o.cnm)+'</span>':'')+'</td><td class="num">'+fmt(s)+'</td><td class="num">'+fmt(d)+'</td><td class="num">'+fmt(r)
         + '</td><td class="num">'+fmt(p)+'</td><td class="num">'+fmt(y)+'</td><td class="num">'+fmt(c)
         + '</td><td class="num"><b>'+fmt(bal)+'</b></td></tr>';
    });
    h += monthRow();
    tb.innerHTML = h;
    /* 합계는 스크롤 영역 밖에 — 아무리 내려도 항상 보인다 */
    document.getElementById('lgFoot').innerHTML =
      '<tr><td>합 계</td><td>'+fmt(t.s)+'</td><td>'+fmt(t.d)+'</td><td>'+fmt(t.r)+'</td><td>'+fmt(t.p)
      + '</td><td>'+fmt(t.y)+'</td><td>'+fmt(t.c)+'</td><td>'+fmt(bal)+'</td></tr>';
    lgFootPad();
  }).catch(function(){ tb.innerHTML='<tr><td colspan="8" class="sv-msg" style="color:#c0392b">원장 조회 오류</td></tr>'; });
}

/* ── 원장 일자 클릭 → 그 날 매출품목 (2026-07-31 요청) ────
     원장 금액과 같은 원천(selectCustDayDetail)에서 그 날 것만 읽어
     정산서 매출(SALE)과 판매전표 명세(STRX)만 보여준다 — '무엇을 팔아서 이 금액이 됐는지'.
     수금등록에는 명세 그리드가 없으므로 조회 전용이다(불러오기 없음). */
/* 통합 원장의 줄을 눌렀을 때 — 그 줄의 거래처를 기억한다(아래 매출품목이 그 거래처 것으로 나온다).
   ★출고장별 수금 묶음(삼성웰스토리)이면 왼쪽 전표의 거래처·현잔고·[잔고 수금] 도 그 줄의 거래처로 바꾼다
     (2027-01-01 사용자 「1번(거래처 단추) 선택이 아니고 2번(원장 줄) 선택에 따라」). 원장은 다시 읽지 않는다 — 통합 그대로.
     저장된 전표를 고치는 중(_cur)에는 거래처를 바꾸지 않는다. 우리푸드 같은 보통 묶음은 종전대로(입금이 대표로 들어온다). */
function svLgRow(ccd){
  ccd=String(ccd||''); _lgCd=ccd;
  var c=document.getElementById('svCustNm'); if(!ccd || _cur || String(c.dataset.cd||'')===ccd) return;
  if(!ssGroups().some(function(g){ return arGroupCodes(g.mainCd).indexOf(ccd)>=0; })) return;
  var o=_vendors.filter(function(x){ return String(x.vendorCd)===ccd; })[0]; if(!o) return;
  c.value=o.vendorNm||''; c.dataset.cd=o.vendorCd||'';
  var cds=arGroupCodes(ccd);
  document.getElementById('lgCust').textContent=(cds[0]!==ccd ? (arGroupMainNm(ccd)||cds[0])+' — '+(o.vendorNm||ccd)+' 포함' : (o.vendorNm||ccd))+' (통합 '+cds.length+'곳)';
  svBal(ccd);
}
function svDayClose(){
  document.getElementById('svDayCard').style.display = 'none';
  Array.prototype.forEach.call(document.querySelectorAll('#lgBody tr'), function(tr){ tr.classList.remove('on'); });
}
function svDayOpen(dt){
  var cd = _lgCd || document.getElementById('svCustNm').dataset.cd || '';
  if (!dt) return;
  if (!cd) { swErr('거래처를 먼저 선택하세요.'); return; }
  /* 고른 줄을 표시해 둔다 — 어느 날을 펼쳐 놓았는지 원장에서 바로 보인다 */
  /* 통합 원장은 같은 날짜에 거래처 줄이 여럿이다 — 날짜만 보면 그 날 줄이 모두 칠해져 어느 줄을 골랐는지 알 수 없었다.
     누른 그 거래처 줄 하나만 표시하고, 아래 제목에도 그 거래처 이름을 쓴다 (2027-01-01 「상단 선택표시가 없어서」) */
  var pickNm = '';
  Array.prototype.forEach.call(document.querySelectorAll('#lgBody tr'), function(tr){
    var rc = tr.getAttribute('data-cd') || '';
    var on = tr.getAttribute('data-dt') === dt && (!rc || rc === cd);
    tr.classList.toggle('on', on);
    if (on && rc) pickNm = tr.getAttribute('data-nm') || '';
  });
  document.getElementById('svDayTitle').textContent = fmtDt(dt) + ' · ' + (pickNm || document.getElementById('lgCust').textContent || cd);
  document.getElementById('svDaySum').textContent = '0';
  document.getElementById('svDayBody').innerHTML = '<tr><td colspan="7" class="sv-msg">불러오는 중…</td></tr>';
  document.getElementById('svDayCard').style.display = '';
  post('/mangr/selectCustDayDetail.do','custCd='+encodeURIComponent(cd)+'&trxDt='+encodeURIComponent(dt))
    .then(function(r){return r.json();}).then(function(j){
      var l = ((j&&j.data)||[]).filter(function(o){ return o.gb==='SALE' || o.gb==='STRX'; });
      var sum = 0;
      document.getElementById('svDayBody').innerHTML = l.length ? l.map(function(o){
        sum += n(o.amt);
        return '<tr><td>'+esc(o.gbNm)+'</td><td>'+esc(o.docNo)+'</td><td>'+esc(o.itemCd)+'</td>'
          + '<td class="txt" style="text-align:left" title="'+esc(o.itemNm)+'">'+esc(o.itemNm)+'</td>'
          + '<td class="num">'+fmt(o.qty)+'</td><td class="num">'+fmt(o.price)+'</td><td class="num">'+fmt(o.amt)+'</td></tr>';
      }).join('') : '<tr><td colspan="7" class="sv-msg">이 날 매출품목이 없습니다(수금·매입만 있는 날).</td></tr>';
      document.getElementById('svDaySum').textContent = fmt(sum);
    }).catch(function(){
      document.getElementById('svDayBody').innerHTML = '<tr><td colspan="7" class="sv-msg" style="color:#c0392b">조회 오류</td></tr>';
    });
}

/* ══════════════════════════════════════════════════════════════════════
   키보드 편의 (2026-08-04) — 이 화면은 명세 그리드가 없는 단순 폼이라(값을 바꿔도 다시 그리지 않음)
   네이티브 Tab 이 그대로 통한다. 그래서 표시 전용 칸을 Tab 에서 빼고(tabindex=-1) 손이 덜 가게만 했다.
     · 신규/진입 → 거래처 칸에 커서. 거래처를 고르면(입력검색·팝업 공용) 금액칸으로 넘어간다.
     · 금액·할인·매출할인·메모 칸에서 Enter = 저장. Ctrl+S = 저장, Alt+N = 신규.
   (함수 선언은 hoisting 되므로 init 의 svNew() 보다 뒤에 있어도 안전하다) */
function svFocusCust(){ var c=document.getElementById('svCustNm'); if(c){ c.focus(); if(c.select) c.select(); } }
function svFocusAmt(){ var a=document.getElementById('svAmt'); if(a){ a.focus(); if(a.select) a.select(); } }
function svKey(e){ if(e.key==='Enter'){ e.preventDefault(); svSave(); } }   // 금액·메모칸 Enter=저장
document.addEventListener('keydown', function(e){
  if((e.ctrlKey||e.metaKey) && (e.key==='s'||e.key==='S')){ e.preventDefault(); svSave(); }
  else if(e.altKey && (e.key==='n'||e.key==='N')){ e.preventDefault(); svNew(); }
});

/* ── 💰 미수 현황 탭 (2026-11-01 「우측에 탭 추가해서 판매 근거 수금 안 된 정보 거래처별로 · 검색도 — 지금은 신규등록으로 일일이 검색」) ──
     원천 = /mangr/selectCustBalance.do (거래처별 채권·채무 화면과 같은 조회 · 전 거래처 × 월 누계 · 기간을 안 건다 = 전 기간 누계가 곧 잔액).
     화면에서 거래처로 접는다 : 매출 = saleAmt − saleDcAmt · 수금 = rcvAmt · 미수 = 매출 − 수금. 서버 무변경.
     탭을 처음 열 때 한 번 읽고, 저장·삭제 뒤(arLoad(true))와 [🔄] 로 다시 읽는다. 줄을 누르면 svCustPick(기존) 으로 왼쪽 전표에 거래처가 올라간다(탭은 그대로 — 다음 거래처를 이어서 고를 수 있게). */
var _ar=[], _arLoaded=false, _arBusy=false, _arTab='lg';
/* ── 거래처 통합(수금 묶음) 2026-11-05 — 기준정보관리 ▸ 거래처 통합(custGrp.jsp) 에서 정한 회사 설정 custGrp.groups[{mainCd, members:[{cd,nm}]}]
     미수 현황 : 대표 거래처 줄 = 묶음 전체 합계(통합) + 그 밑에 소속 거래처(대표 포함) 줄 = 분리. 대표 줄을 누르면 대표 거래처가 전표에 올라간다.
     현잔고·잔고 수금 : 대표 거래처를 고르면 묶음 전체 원장 합(통합) */
function arGroups(){ try{ var g=(window.konetSet && konetSet._raw && konetSet._raw.custGrp && konetSet._raw.custGrp.groups)||[]; return g.filter(function(x){ return x && x.mainCd && (x.members||[]).length; }); }catch(e){ return []; } }
/* ★소속 거래처를 골라도 «묶음 전체»를 돌려준다 (2026-12-31 사용자 「통합인데 같이 안보이네요」 — 삼성웰스토리 제주를 고르면 제주 원장만 떴다).
     종전에는 대표 코드일 때만 묶음을 폈다. 이제 소속 코드면 [대표, 소속…] — 대표를 골랐을 때와 같은 목록·같은 차례 */
function arGroupCodes(cd){ cd=String(cd||''); var mem=function(x){ return (x.members||[]).map(function(m){ return String(m.cd||m); }); };
  var g=arGroups().filter(function(x){ return String(x.mainCd)===cd; })[0] || arGroups().filter(function(x){ return mem(x).indexOf(cd)>=0; })[0];
  if(!g) return [cd]; var main=String(g.mainCd); return [main].concat(mem(g).filter(function(c){ return c && c!==main; })); }
/* 묶음의 대표 이름 — 소속 거래처를 골랐을 때 원장 제목에 「대표 (통합 n곳)」 로 적는다. 묶음이 아니면 '' */
function arGroupMainNm(cd){ var c=arGroupCodes(cd); if(c.length<2) return ''; var g=arGroups().filter(function(x){ return String(x.mainCd)===c[0]; })[0]; return g ? (g.mainNm||c[0]) : ''; }
function arGroupify(list){
  var gs=arGroups(); if(!gs.length) return list;
  var byCd={}; list.forEach(function(o){ byCd[o.custCd]=o; });
  var used={}, out=[];
  gs.forEach(function(g){ var main=String(g.mainCd||''), cds=arGroupCodes(main), mem=cds.filter(function(c){ return byCd[c] && !used[c]; }); if(!mem.length) return;
    var G={ custCd:main, custNm:byCd[main]?byCd[main].custNm:(g.mainNm||main), grp:true, members:[], sale:0, rcv:0, recv:0, lastSaleDt:'', lastRcvDt:'' };
    mem.forEach(function(c){ var o=byCd[c]; used[c]=1; G.members.push(o); G.sale+=o.sale; G.rcv+=o.rcv; G.recv+=o.recv; if(o.lastSaleDt>G.lastSaleDt) G.lastSaleDt=o.lastSaleDt; if(o.lastRcvDt>G.lastRcvDt) G.lastRcvDt=o.lastRcvDt; });
    out.push(G); });
  list.forEach(function(o){ if(!used[o.custCd]) out.push(o); });
  return out;
}
var _arAlloc={};   /* 대표코드 → { 소속코드: { rcv, recv } } — 오래된 매출부터 배분한 결과 (2026-11-05) */
function arAllocLoad(G){
  var codes=[G.custCd].concat(G.members.map(function(m){ return m.custCd; }).filter(function(c){ return c!==G.custCd; }));
  Promise.all(codes.map(function(c){ return post('/mangr/custLedger.do','custCd='+encodeURIComponent(c)).then(function(r){ return r.json(); }).then(function(j){ return ((j&&j.data)||[]).map(function(o){ return { dt:String(o.dt||''), cd:c, net:n(o.saleAmt)-n(o.dcAmt), paid:n(o.rcvAmt)+n(o.discAmt) }; }); }); }))
  .then(function(ls){
    var rows=[]; ls.forEach(function(x){ rows=rows.concat(x); });
    var remain=0; rows.forEach(function(o){ remain+=o.paid; });                       /* 묶음 전체 입금(할인 포함) */
    rows.sort(function(a,b){ return a.dt<b.dt?-1:(a.dt>b.dt?1:0); });   /* 날짜순 */
    var alloc={}, sale={}; codes.forEach(function(c){ alloc[c]=0; sale[c]=0; });
    rows.forEach(function(o){ sale[o.cd]+=o.net; });
    /* 날짜별로 묶어 오래된 날부터 지운다. 같은 날 두 곳 매출이 있으면 그 날 매출 비율로 나눈다 */
    var days={}, dts=[]; rows.forEach(function(o){ if(o.net<=0) return; if(!days[o.dt]){ days[o.dt]=[]; dts.push(o.dt); } days[o.dt].push(o); });
    dts.forEach(function(dt){ if(remain<=0) return; var l=days[dt], dayNet=0; l.forEach(function(o){ dayNet+=o.net; }); var take=Math.min(remain, dayNet); remain-=take;
      var given=0; l.forEach(function(o,k){ var a=(k===l.length-1)?(take-given):Math.round(take*o.net/dayNet); alloc[o.cd]+=a; given+=a; }); });
    if(remain>0) alloc[G.custCd]+=remain;                                             /* 남는 입금(선수금)은 대표에 */
    var A={}; codes.forEach(function(c){ A[c]={ rcv:alloc[c], recv:sale[c]-alloc[c] }; });
    _arAlloc[G.custCd]=A; if(_arTab==='ar') arRender();
  }).catch(function(){});
}
function arFindCd(cd){ cd=String(cd); for(var i=0;i<_ar.length;i++){ var o=_ar[i]; if(o.custCd===cd) return o; if(o.members) for(var j=0;j<o.members.length;j++) if(o.members[j].custCd===cd) return o.members[j]; } return null; }
function svRTab(t){
  _arTab=t;
  document.getElementById('svTabLg').classList.toggle('on', t==='lg'); document.getElementById('svTabAr').classList.toggle('on', t==='ar');
  document.getElementById('svRLg').style.display=(t==='lg')?'':'none'; document.getElementById('svRAr').style.display=(t==='ar')?'':'none';
  document.getElementById('svTabSs').classList.toggle('on', t==='ss'); document.getElementById('svRSs').style.display=(t==='ss')?'':'none';
  if(t==='ss'){ var hs=document.getElementById('svRTabHint'); if(hs) hs.textContent='* [입금] 을 누르면 그 출고장·금액이 왼쪽 전표에 올라갑니다.'; svDayClose();   /* 아래 「매출품목」 칸은 원장 탭의 것 — 삼성 미수현황에서는 닫는다 (2026-12-31 사용자 「삼성미수현황으로 가면 하단 안보이게」) */ if(!_ssLoaded) ssLoad(false); else ssRender(); return; }
  var h=document.getElementById('svRTabHint'); if(h) h.textContent=(t==='lg')?'* 일자를 클릭하면 아래에 그 날 매출품목이 나옵니다. ● = 판매등록이 아닌 매출':'* 줄을 누르면 그 거래처가 왼쪽 전표에 올라갑니다.';
  if(t==='ar'){ if(!_arLoaded) arLoad(false); else arRender(); var q=document.getElementById('arQ'); if(q) q.focus(); }
}
/* ── 삼성 미수현황 (2026-12-31) ─────────────────────────────
     대상 묶음 = 「출고장별 수금」을 켠 묶음(거래처 통합 화면). 하나도 없으면 대표 이름에 「삼성」이 든 묶음.
     출고장(대표·소속)마다 원장(/mangr/custLedger.do)을 읽어 날짜를 기간으로 묶는다 — 묶음 일수 N(회사 설정 custGrp.ssDays, 기본 10) :
       기간 번호 = min( (일−1)÷N , 올림(30÷N)−1 ) → 10 이면 1~10 · 11~20 · 21~말일 · 20 이면 1~20 · 21~말일(31일은 마지막 기간에 든다).
       ★올림이다 — 처음엔 내림이라 20일이 «한 달 통째»가 됐다(2026-12-31 사용자 「20일 했는데 한달로 됨」).
     수금(할인 포함)은 전표에 «어느 기간 것»이라는 표시가 없으므로 오래된 기간부터 채운다(미수 현황의 통합 배분과 같은 생각). 남는 수금 = 선수금 */
var _ss=[], _ssLoaded=false, _ssBusy=false;
function ssGroups(){ var gs=arGroups(), f=gs.filter(function(g){ return g.solo; }); if(!f.length) f=gs.filter(function(g){ return String(g.mainNm||'').indexOf('삼성')>=0; }); return f; }
function ssDays(){ var v=0; try{ v=Number(konetSet._raw.custGrp.ssDays); }catch(e){}   /* 거래처 통합 설정(custGrp) 안에 둔다 — 서버가 받는 설정 이름이 정해져 있어 새 이름(ssAr)은 「알 수 없는 설정」으로 막혔다 (2026-12-31) */ return (isFinite(v) && v>=1 && v<=31) ? Math.floor(v) : 10; }
function ssBucket(dt, N){ dt=String(dt||'').replace(/\D/g,''); var d=Number(dt.slice(6,8))||1, nb=Math.max(1,Math.ceil(30/N)), k=Math.min(Math.floor((d-1)/N), nb-1);
  var fr=k*N+1, last=new Date(Number(dt.slice(0,4)), Number(dt.slice(4,6)), 0).getDate(), to=(k===nb-1)?last:(k+1)*N;
  return { key:dt.slice(0,6)+('0'+k).slice(-2), lbl:dt.slice(0,4)+'-'+dt.slice(4,6)+' · '+fr+'~'+to+'일' }; }
function ssFold(rows, N){   /* 한 출고장의 원장 줄 → { per:[{key,lbl,gross,dc,sale(=gross−dc),rcv,recv}], gross, dc, sale, rcv, recv, pre } */
  var m={}, ks=[], paid=0; rows.forEach(function(o){ var g=n(o.saleAmt), d=n(o.dcAmt); paid+=n(o.rcvAmt)+n(o.discAmt); if(!g && !d) return; var b=ssBucket(o.dt,N); if(!m[b.key]){ m[b.key]={ key:b.key, ym:b.key.slice(0,6), lbl:b.lbl, gross:0, dc:0, sale:0, rcv:0, recv:0 }; ks.push(b.key); } m[b.key].gross+=g; m[b.key].dc+=d; m[b.key].sale+=g-d; });
  ks.sort(); var left=paid, T={ per:[], gross:0, dc:0, sale:0, rcv:paid, recv:0, pre:0 };
  ks.forEach(function(k){ var p=m[k], use=Math.max(0, Math.min(left, p.sale)); p.rcv=use; p.recv=p.sale-use; left-=use; T.per.push(p); T.sale+=p.sale; T.gross+=p.gross; T.dc+=p.dc; });
  T.recv=T.sale-paid; T.pre=Math.max(0,left); return T; }
function ssTabShow(){ var b=document.getElementById('svTabSs'); if(!b) return; var g=ssGroups(); b.style.display=g.length?'':'none';
  if(g.length){ var nm=String(g[0].mainNm||''); b.textContent='🏬 '+(nm||'삼성웰스토리')+' 미수현황';   /* 대표 거래처 이름 그대로 (2026-12-31 사용자 「삼성웰스토리 미수현황으로」) */ } var d=document.getElementById('ssDays'); if(d && document.activeElement!==d) d.value=ssDays(); }
function ssLoad(force){
  if(_ssBusy) return; if(_ssLoaded && !force) return;
  var cds=[]; ssGroups().forEach(function(g){ arGroupCodes(g.mainCd).forEach(function(c){ if(cds.indexOf(c)<0) cds.push(c); }); });
  var tb=document.getElementById('ssList'); if(!cds.length){ tb.innerHTML='<tr><td colspan="7" class="sv-msg">출고장별 수금 묶음이 없습니다 — 거래처 통합 화면에서 묶음의 「출고장별 수금」을 체크하세요.</td></tr>'; return; }
  _ssBusy=true; tb.innerHTML='<tr><td colspan="7" class="sv-msg">읽는 중…</td></tr>';
  Promise.all(cds.map(function(c){ return post('/mangr/custLedger.do','custCd='+encodeURIComponent(c)).then(function(r){ return r.json(); }).then(function(j){ var v=_vendors.filter(function(x){ return String(x.vendorCd)===c; })[0]; return { cd:c, nm:v?v.vendorNm:c, rows:(j&&j.data)||[] }; }); }))
    .then(function(l){ _ss=l; _ssLoaded=true; _ssBusy=false; ssRender(); })
    .catch(function(e){ _ssBusy=false; tb.innerHTML='<tr><td colspan="7" class="sv-msg">읽지 못했습니다 — '+esc(e.message||e)+'</td></tr>'; });
}
function ssRender(){
  var tb=document.getElementById('ssList'); if(!tb || !_ssLoaded) return;
  var N=ssDays(), only=document.getElementById('ssOnly').checked, h='', cnt=0, nHd=0, nOp=0, A={ g:0, d:0, r:0, v:0 };
  var num=function(v, red, bold){ return '<td class="num"'+((red||bold)?' style="'+(red?'color:#c62828;':'')+(bold?'font-weight:700':'')+'"':'')+'>'+fmt(v)+'</td>'; };
  _ss.forEach(function(c){ var T=ssFold(c.rows, N), per=T.per.filter(function(p){ return !only || p.recv>0; }); if(!T.per.length || (only && !per.length && !(T.recv>0))) return;
    A.g+=T.gross; A.d+=T.dc; A.r+=T.rcv; A.v+=T.recv;
    var op=!!_ssOpen[c.cd]; nHd++; if(op) nOp++;
    h+='<tr class="ss-hd" onclick="ssFoldTgl(\''+esc(c.cd)+'\')" title="누르면 기간 줄을 '+(op?'접습니다':'펼칩니다')+'"><td class="nm"><span class="ss-car">'+(op?'▼':'▶')+'</span><b>'+esc(c.nm)+'</b> <small>'+esc(c.cd)+'</small></td><td>'+(T.pre>0?'<span style="color:#1565c0">선수금 '+fmt(T.pre)+'</span>':'소계')+'</td>'+num(T.gross)+num(T.dc)+num(T.rcv)+num(T.recv,true,true)
      +'<td>'+(T.recv>0?'<button type="button" class="ss-btn" onclick="event.stopPropagation(); ssTake(\''+esc(c.cd)+'\','+T.recv+',\'전체 미수\')" title="이 출고장의 미수 전부를 전표에 올립니다">전체</button>':'')+'</td></tr>';
    cnt+=per.length; if(!op) return;
    var M=null, mrow=function(){ return (M && M.n>1) ? '<tr class="ss-mon"><td></td><td>[월 계] '+M.ym.slice(0,4)+'-'+M.ym.slice(4)+'</td>'+num(M.g)+num(M.d)+num(M.r)+num(M.v)+'<td></td></tr>' : ''; };
    per.forEach(function(p){ if(!M || M.ym!==p.ym){ h+=mrow(); M={ ym:p.ym, n:0, g:0, d:0, r:0, v:0 }; } M.n++; M.g+=p.gross; M.d+=p.dc; M.r+=p.rcv; M.v+=p.recv;
      h+='<tr class="ss-row"><td></td><td>'+esc(p.lbl)+'</td>'+num(p.gross)+num(p.dc)+num(p.rcv)+num(p.recv, p.recv>0, true)
      +'<td>'+(p.recv>0?'<button type="button" class="ss-btn" onclick="ssTake(\''+esc(c.cd)+'\','+p.recv+',\''+esc(p.lbl)+'분\')">입금</button>':'')+'</td></tr>'; });
    h+=mrow(); });
  tb.innerHTML=h||'<tr><td colspan="7" class="sv-msg">'+(only?'미수가 남은 기간이 없습니다.':'매출이 없습니다.')+'</td></tr>';
  document.getElementById('ssFoot').innerHTML=h?('<tr><td colspan="2" style="text-align:center">합 계</td><td>'+fmt(A.g)+'</td><td>'+fmt(A.d)+'</td><td>'+fmt(A.r)+'</td><td>'+fmt(A.v)+'</td><td></td></tr>'):'';
  ssFit();
  _ssAllOpen=(nHd>0 && nOp===nHd); var fb=document.getElementById('ssFoldAll'); if(fb) fb.textContent=_ssAllOpen?'▲ 모두 접기':'▼ 모두 펼치기';
  document.getElementById('ssInfo').innerHTML='묶음 '+N+'일 · 기간 '+cnt+'줄 · 미수 합계 <b style="color:#c62828">'+fmt(A.v)+'</b>';
}
/* [입금] — 그 출고장을 왼쪽 «새 전표»에 올리고 수금액 = 그 기간 미수, 메모 = 기간. 저장은 사람이 한다(잔고 수금과 같은 원칙) */
/* 접기·펼치기 (2026-12-31 사용자 「접기 펼치기」) — 출고장 줄을 누르면 그 출고장의 기간 줄을 접고 편다. 처음에는 모두 접혀 출고장 소계만 보인다(8곳 × 36기간이라 길다) */
var _ssOpen={}, _ssAllOpen=false;
/* 표 높이 = 왼쪽 열(전표·목록)의 아래 끝까지 (2026-12-31 사용자 「기본 선까지」 — 종전 max(440px,52vh) 라 아래가 비었다). 왼쪽 끝을 못 재면 창 아래까지 */
function ssFit(){ var w=document.getElementById('ssWrap'), box=document.getElementById('svRSs'); if(!w || !box || box.style.display==='none') return;
  var nh=0, e=w.nextElementSibling; while(e){ nh+=e.offsetHeight+6; e=e.nextElementSibling; } var top=w.getBoundingClientRect().top, bot=window.innerHeight-12;
  try{ var col=box.parentNode.parentNode, left=col.previousElementSibling; if(left){ var lb=left.getBoundingClientRect().bottom; if(lb>top+200) bot=lb; } }catch(e){}
  w.style.maxHeight=Math.max(300, Math.round(bot-top-nh-12))+'px';
  var f=document.getElementById('ssFootWrap'); if(f) f.style.paddingRight=Math.max(0, w.offsetWidth-w.clientWidth-2)+'px'; }
window.addEventListener('resize', function(){ ssFit(); });
function ssFoldTgl(cd){ _ssOpen[cd]=!_ssOpen[cd]; ssRender(); }
function ssFoldAll(){ var on=!_ssAllOpen; _ssOpen={}; if(on) _ss.forEach(function(c){ _ssOpen[c.cd]=true; }); ssRender(); }
function ssTake(cd, amt, lbl){
  if(!_vendors.some(function(x){ return String(x.vendorCd)===String(cd); })){ swErr('거래처 목록에 없는 코드입니다 — '+cd); return; }
  _soloNext=true; _cur=null; _curNet=0;
  svCustPick(cd);
  document.getElementById('svDt').value=today(); document.getElementById('svAmt').value=Math.round(amt);
  document.getElementById('svDc').value='0'; document.getElementById('svSaleDc').value='0'; document.getElementById('svRemark').value=lbl;
  document.getElementById('svState').textContent='삼성웰스토리 미수현황 — '+document.getElementById('svCustNm').value+' '+lbl+' '+fmt(Math.round(amt))+' 원 · 내용 확인 후 [저장]';
  Array.prototype.forEach.call(document.querySelectorAll('#svListBody tr'), function(tr){ tr.classList.remove('on'); });
  svNextNo(); svCalc(); svFocusAmt();
}
/* 저장할 덩어리 = 지금의 거래처 통합 설정 그대로 + ssDays (묶음 목록을 건드리지 않는다) */
function ssGrpVal(v){ var o={}, g={}; try{ g=(konetSet._raw && konetSet._raw.custGrp)||{}; }catch(e){} for(var k in g){ if(Object.prototype.hasOwnProperty.call(g,k)) o[k]=g[k]; } if(!o.groups) o.groups=[]; o.ssDays=v; return o; }
function ssDaysSave(){ var el=document.getElementById('ssDays'), v=Math.floor(Number(el.value));
  if(!(v>=1 && v<=31)){ swErr('묶음 일수는 1~31 사이로 넣으세요.'); el.value=ssDays(); return; }
  fetch(CTX+'/user/compSetPatch.do',{ method:'POST', credentials:'same-origin', headers:{ 'Content-Type':'application/json;charset=UTF-8' }, body:JSON.stringify({ key:'custGrp', val:ssGrpVal(v) }) })
    .then(function(r){ if(!r.ok) return r.text().then(function(t){ throw new Error(t||('HTTP '+r.status)); }); try{ if(window.konetSet && konetSet._raw) konetSet._raw.custGrp=ssGrpVal(v); }catch(e){} ssRender(); swOk('묶음 일수를 '+v+'일로 저장했습니다.'); })
    .catch(function(e){ swErr('저장하지 못했습니다 — '+(e.message||e)); });
}
function arLoad(force){
  if(_arBusy) return; if(_arLoaded && !force && _arTab!=='ar') return;
  _arBusy=true; if(!_arLoaded){ var tb=document.getElementById('arList'); if(tb) tb.innerHTML='<tr><td colspan="6" class="sv-msg">읽는 중…</td></tr>'; }
  post('/mangr/selectCustBalance.do','').then(function(r){ return r.json(); }).then(function(j){
    _ar=arGroupify(arFold((j&&j.data)||[])); _arLoaded=true; _arBusy=false; if(_arTab==='ar') arRender();   /* 통합 묶음은 대표 줄로 (2026-11-05) */
    _arAlloc={}; _ar.filter(function(o){ return o.grp; }).forEach(arAllocLoad);   /* 분리 줄의 수금·미수 = 오래된 매출부터 배분 (2026-11-05) */
  }).catch(function(e){ _arBusy=false; var tb=document.getElementById('arList'); if(tb) tb.innerHTML='<tr><td colspan="6" class="sv-msg" style="color:#c0392b">조회 오류 — '+esc(e.message)+'</td></tr>'; });
}
/* 거래처로 접기 — custBalance.jsp cbFold 와 같은 식(이월·당월 구분 없이 전부 누계) */
function arFold(rows){
  var m={}, ord=[];
  rows.forEach(function(r){ var k=String(r.custCd||''); if(!k) return;
    var o=m[k]; if(!o){ o=m[k]={ custCd:k, custNm:r.custNm||k, sale:0, rcv:0, recv:0, lastSaleDt:'', lastRcvDt:'' }; ord.push(k); }
    var sale=n(r.saleAmt)-n(r.saleDcAmt), rcv=n(r.rcvAmt);
    o.sale+=sale; o.rcv+=rcv; o.recv+=sale-rcv;
    if(String(r.lastSaleDt||'')>o.lastSaleDt) o.lastSaleDt=String(r.lastSaleDt||'');
    if(String(r.lastRcvDt||'')>o.lastRcvDt) o.lastRcvDt=String(r.lastRcvDt||'');
  });
  return ord.map(function(k){ return m[k]; }).filter(function(o){ return o.sale!==0 || o.rcv!==0; });   // 매출·수금이 둘 다 0 인 곳(매입처)은 뺀다
}
function arDtLbl(d){ d=String(d||'').replace(/-/g,''); return d.length===8 ? (d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6)) : ''; }
function arDueDays(o){
  if(Math.round(o.recv)<=0) return null; var d=String(o.lastRcvDt||o.lastSaleDt||'').replace(/-/g,''); if(d.length!==8) return null;
  var b=new Date(+d.slice(0,4), +d.slice(4,6)-1, +d.slice(6)), t=new Date(); t=new Date(t.getFullYear(), t.getMonth(), t.getDate());
  return Math.max(0, Math.round((t-b)/86400000));
}
/* 경과 기준일 = 회사 설정 dueWarn(⚠, 기본 30)·dueBad(⛔, 기본 60) — 거래처별 채권·채무 「미수 경과」와 같은 값 */
function arDueWarn(){ var v=Number(window.konetSet ? konetSet.f('dueWarn') : 0); return (isFinite(v)&&v>0)?v:30; }
function arDueBad(){ var v=Number(window.konetSet ? konetSet.f('dueBad') : 0); return (isFinite(v)&&v>0)?Math.max(v,arDueWarn()):Math.max(60,arDueWarn()); }
function arNorm(s){ return String(s||'').toLowerCase().replace(/\s+/g,''); }
function arView(){
  var q=arNorm((document.getElementById('arQ')||{}).value), only=!!(document.getElementById('arOnly')||{}).checked, qs=[q];
  if(q && typeof engToKor==='function'){ try{ var k=arNorm(engToKor(q)); if(k && k!==q) qs.push(k); }catch(e){} }   // 영타 → 한글도 한 번 더(vendor-pick 과 같은 요령)
  return _ar.filter(function(o){
    if(only && Math.round(o.recv)<=0) return false;
    if(!q) return true;
    var nm=arNorm(o.custNm+(o.members?o.members.map(function(m){ return m.custNm; }).join(' '):'')), cd=arNorm(o.custCd+(o.members?o.members.map(function(m){ return m.custCd; }).join(' '):''));   /* 통합 줄은 소속 이름·코드로도 찾힌다 */
    return qs.some(function(x){ return nm.indexOf(x)>=0 || cd.indexOf(x)>=0; });
  }).sort(function(a,b){ return b.recv-a.recv; });
}
function arRender(){
  var tb=document.getElementById('arList'), info=document.getElementById('arInfo'); if(!tb) return;
  if(!_arLoaded){ tb.innerHTML='<tr><td colspan="6" class="sv-msg">읽는 중…</td></tr>'; return; }
  var v=arView(), cur=String((document.getElementById('svCustNm')||{}).dataset ? (document.getElementById('svCustNm').dataset.cd||'') : ''), sum=0;
  if(!v.length){ tb.innerHTML='<tr><td colspan="6" class="sv-msg">'+(_ar.length?'맞는 거래처가 없습니다 — 검색어를 지우거나 「미수 있는 곳만」을 끄세요.':'매출 자료가 없습니다.')+'</td></tr>'; if(info) info.textContent=''; return; }
  var row=function(o, mem, G){ var d=arDueDays(o), lv=(d==null)?'':(d>=arDueBad()?'b':(d>=arDueWarn()?'w':'ok'));
    var al=(mem && G && _arAlloc[G.custCd] && _arAlloc[G.custCd][o.custCd]) || null;   /* 분리 줄 : 배분된 수금·미수 (2026-11-05) */
    if(al){ o={ custCd:o.custCd, custNm:o.custNm, sale:o.sale, rcv:al.rcv, recv:al.recv, lastSaleDt:o.lastSaleDt, lastRcvDt:o.lastRcvDt }; }
    return '<tr data-cd="'+esc(o.custCd)+'" class="'+(mem?'ar-mem':'')+(o.custCd===cur&&!mem?' on':'')+'" onclick="arPick(\''+esc(o.custCd)+'\','+(mem?1:0)+')" title="'+(mem?'소속 거래처(분리) — 누르면 이 거래처가 전표에 올라갑니다':(o.grp?'통합 묶음 — 누르면 대표 거래처가 왼쪽 전표에 올라갑니다(현잔고·잔고 수금은 통합 금액)':'누르면 이 거래처가 왼쪽 전표에 올라갑니다'))+'">'
      +'<td class="nm">'+(mem?'└ ':'')+'<b>'+esc(o.custNm)+'</b> <span style="color:#5a6b7a;font-size:12px">'+esc(o.custCd)+'</span>'+(o.grp?'<span class="ar-grp" title="소속 '+o.members.map(function(m){ return esc(m.custNm); }).join(' · ')+'">통합 '+o.members.length+'곳</span>':'')+'</td>'
      +'<td class="num">'+fmt(o.sale)+'</td><td class="num"'+(al?' title="통합 입금을 오래된 매출부터 배분한 값(표시용 — 전표는 대표 거래처에)"':'')+'>'+fmt(o.rcv)+(al?' <span style="color:#8a4c0d; font-size:10.5px">배분</span>':'')+'</td>'
      +'<td class="num" style="font-weight:'+(mem?'600':'800')+';color:'+(Math.round(o.recv)>0?'#c0392b':(Math.round(o.recv)<0?'#1b5fb3':'#37475a'))+'">'+fmt(o.recv)+'</td>'
      +'<td>'+(o.lastRcvDt?arDtLbl(o.lastRcvDt):'<span style="color:#9aa6b2">없음</span>')+'</td>'
      +'<td>'+(d==null?'':('<span class="ar-due '+lv+'" title="마지막 수금 '+(o.lastRcvDt?arDtLbl(o.lastRcvDt):'없음')+' · 마지막 매출 '+(o.lastSaleDt?arDtLbl(o.lastSaleDt):'없음')+'">'+d+'일</span>'))+'</td></tr>'; };
  /* 통합 묶음 = 대표 줄(합계) + 소속 줄(분리, 대표 자신 포함) (2026-11-05) */
  tb.innerHTML=v.map(function(o){ sum+=o.recv; return row(o,false)+(o.grp?o.members.map(function(m){ return row(m,true,o); }).join(''):''); }).join('');
  if(info) info.innerHTML='<b>'+v.length+'</b>곳'+(v.length<_ar.length?' / '+_ar.length:'')+' · 미수 합계 <b style="color:#c0392b">'+fmt(sum)+'</b>';
}
/* 줄 클릭 → 기존 svCustPick(거래처 칸·담당자·현잔고·원장·금액칸 커서). 거래처 마스터에 없는 코드(옛 거래처)면 이름만 넣는다 */
function arPick(cd, mem){
  var o=arFindCd(cd); if(!o) return;
  _soloNext = !!mem;   /* 소속 줄 = 그 거래처 한 곳의 잔고로(개별입금) · 통합 줄 = 묶음 전체 (2026-12-31) */   /* 통합 줄 → 대표 거래처 · 소속 줄 → 그 거래처 (2026-11-05) */
  if(_cur) svNewKeep();                                   // 저장된 전표를 보고 있었으면 새 전표로(엉뚱한 전표에 거래처가 덮이지 않게)
  if(_vendors.some(function(x){ return String(x.vendorCd)===o.custCd; })) svCustPick(o.custCd);
  else { var c=document.getElementById('svCustNm'); c.value=o.custNm; c.dataset.cd=o.custCd; svBal(o.custCd); svLedger(o.custCd); svFocusAmt(); }
  Array.prototype.forEach.call(document.querySelectorAll('#arList tr'), function(tr){ tr.classList.toggle('on', tr.getAttribute('data-cd')===o.custCd && !tr.classList.contains('ar-mem')); });
}
</script>

<%-- 노트북(1366×768·1440×900) 대응 공통 CSS — 2026-08-02 추가.
     ★이 화면은 <head> 가 없는 조각 JSP 라 문서 맨 끝에 둔다 — 위 <style> 보다 뒤에 와야 값이 덮인다. --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-notebook.css">
<%-- ★공통 UI 보정 (2026-08-21) — 단추 글자 두 줄 접힘 방지 + [글자 축소/확대] 단추 모양.
     화면 크기와 무관하게 늘 적용된다(위 konet-notebook.css 는 노트북 전용 @media 라 큰 화면에서는 안 걸린다). --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css?v=20260821i">
