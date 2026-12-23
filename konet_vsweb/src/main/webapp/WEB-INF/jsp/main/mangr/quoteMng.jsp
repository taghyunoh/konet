<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>견적서 관리</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창(_alertBox·_confirmBox·_toast) — 브라우저 alert 금지 --%>
<script src="${pageContext.request.contextPath}/asset/js/ui-gridgrip.js?v=20261014"></script>   <%-- 목록 높이 막대 (2026-10-01) — 아래 konetGridGrip('lsWrap', …) --%>
<script src="${pageContext.request.contextPath}/asset/js/ui-popdrag.js?v=20260910b"></script>   <%-- 변경 이력 팝업 끌어 옮기기 (2026-10-01) — konetPopDrag('.rvpop', '.dh') --%>
<script src="${pageContext.request.contextPath}/assets/vendor/xlsx-js-style/xlsx.bundle.js"></script>   <%-- 원본 보기(시트를 병합 살려 표로) — 전역 XLSX --%>
<script src="${pageContext.request.contextPath}/asset/js/comp-set.js?v=20260917c"></script>   <%-- 🧮 마진 조회 — 스냅샷 없는 옛 근거자료의 센터 비율 폴백(konetSet.cost) --%>
<%-- 카카오톡 공유 (2026-09-28 「발주서 관리처럼 카톡 공유」) — 발주서(poReg)와 같은 SDK·같은 설정(kakao.properties).
     ⚠못 받아도 화면은 그대로 돈다(아래 quoteKakao 가 「링크 복사」로 물러선다). --%>
<script src="https://t1.kakaocdn.net/kakao_js_sdk/2.7.2/kakao.min.js" crossorigin="anonymous"></script>
<script src="${pageContext.request.contextPath}/asset/js/send-hist.js?v=20260910f"></script>   <%-- 📨 전송이력 — 실제로 나간 것(카톡)만 남긴다 --%>
<!--
  견적서 관리 (2026-09-17 신설 — 「견적서 엑셀을 입고예약서처럼 올리고 저장, 일자·담당자·문서번호로 관리」) — 매출 관리 ▸ 견적서 관리. 셸 iframe(logiFrame) 화면.
  · 우리가 낸 견적서 엑셀(xls/xlsx, 표본 260729-1(900cc, 500cc).xls)을 끌어다 놓으면 서버(POI)가 문서번호·견적일·수신·담당자·유효기간·품목 줄·비고를 읽어 미리보기를 준다.
    머리표(문서번호·견적일·수신·담당자)는 미리보기에서 고칠 수 있다(관리 기준). [저장] = TBL_QUOTE_MST/DTL + 원본 파일(base64).
  · 같은 문서번호를 다시 올리면 앞의 것을 대체한다. 목록은 견적일 기간·담당자·문서번호/수신/품명 검색. 줄을 누르면 아래에 품목 줄. [원본 내려받기]·[선택 삭제].
  · 자료 /mangr/quoteParse.do(base64) · 저장 /mangr/quoteSave.do · 목록 /mangr/quoteList.do · 줄 /mangr/quoteDetail.do · 원본 /mangr/quoteFile.do · 삭제 /mangr/quoteDelete.do
  · ★[🧮 마진] (2026-09-17 「원가마진계산도 저장 및 조회하게」) — 작성 화면이 견적서마다 저장해 둔 근거자료(TBL_QUOTE_MST.CALC_JSON)를
    읽기 전용 표로 조회(marginView). 식은 작성 화면과 같고, 물류비율·보관값은 저장 때 스냅샷(set.rate·calc.storeVal)을 그대로 쓴다 —
    설정이 나중에 바뀌어도 「그때 계산」이 보인다(스냅샷 없는 옛 자료만 회사 설정으로 물러선다). 계산 없는 견적서는 안내만.
-->
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; --amber:#b45309; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 16px; }
  h2{ margin:0 0 10px; font-size:20px; }
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; }
  .bar input[type=date], .bar input[type=text]{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; background:#fff; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 14px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; white-space:nowrap; }
  .btn:hover{ border-color:var(--teal); }
  .btn:disabled{ opacity:.5; cursor:default; }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .btn-red{ color:var(--red); }
  .lnk{ height:26px; padding:0 8px; font-size:12px; }
  .lnk.on{ background:#eef4f2; border-color:#9fc9bf; color:var(--teal); }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; margin-bottom:14px; }
  .card .hd{ display:flex; align-items:center; gap:10px; flex-wrap:wrap; padding:9px 12px; border-bottom:1px solid #eef1f5; font-weight:800; color:#125a4e; font-size:14px; }
  .card .hd small{ font-weight:600; color:#6b7a89; font-size:12px; }
  .card .hd .sp{ margin-left:auto; }
  .drop{ margin:10px 12px; border:2px dashed #b9d3cc; border-radius:10px; background:#f6fbfa; padding:10px; text-align:center; color:#4b6b63; cursor:pointer; }   /* 접힌 칸이 펼쳐질 때만 보이므로 얇게 (2026-10-01) */
  .drop.on{ background:#e3f2ee; border-color:var(--teal); }
  .drop b{ color:var(--teal); }
  .drop small{ display:block; margin-top:5px; color:#7c8e98; font-size:12px; }
  .tw{ overflow:auto; max-height:46vh; }
  table.g{ border-collapse:collapse; width:100%; font-size:13px; }
  table.g th{ position:sticky; top:0; z-index:1; background:#eaf2f0; color:#125a4e; font-weight:600; font-size:12.5px; border-bottom:1px solid #cfe0da; border-right:1px solid #d8e6e1; padding:7px 8px; text-align:center; white-space:nowrap; }
  table.g td{ border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5; padding:4px 8px; vertical-align:middle; text-align:center; white-space:nowrap; }
  table.g td.l{ text-align:left; white-space:normal; }
  table.g td.r{ text-align:right; font-variant-numeric:tabular-nums; }
  table.g th.qdt, table.g td.qdt{ padding-left:3px; padding-right:3px; font-size:12.5px; }
  /* 견적일 칸 폭 끌어 바꾸기 (2026-12-23 「견적일 축소확대」) — 폭은 표의 --qdtw, 브라우저에 기억(quoteMng.qdtW) */
  #lsWrap table.g{ --qdtw:132px; } table.g th.qdt{ width:var(--qdtw); min-width:var(--qdtw); max-width:var(--qdtw); } table.g td.qdt{ max-width:var(--qdtw); overflow:hidden; }
  table.g th .cgrip{ position:absolute; top:0; right:-3px; width:7px; height:100%; cursor:col-resize; z-index:3; }
  table.g th .cgrip:hover, table.g th .cgrip.on{ background:rgba(42,82,152,.35); }   /* 견적일 칸 좁게 (2026-12-23 「견적일 좀 더 축소」) */
  table.g tr:hover td{ background:#f7faf9; }
  table.g tr.sel td{ background:#e3f2ee; }
  table.g tr.tap{ cursor:pointer; }
  table.g td, .cmp td, .dtl td{ user-select:text; -webkit-user-select:text; }   /* 글자 드래그 → Ctrl+C (2026-09-17 「Ctrl+C 가 안 됨」). 드래그로 고른 채 놓으면 상세가 안 열려 선택이 남는다 */
  table.g input[type=date], table.g input[type=text]{ height:28px; border:1px solid var(--bd); border-radius:6px; padding:0 6px; font-size:13px; background:#fff; }
  table.g input[type=checkbox]{ width:16px; height:16px; accent-color:var(--teal); cursor:pointer; }
  .doc{ margin:0 12px 12px; border:1px solid var(--bd); border-radius:8px; overflow:hidden; }
  .doc .dh{ display:flex; gap:8px 14px; align-items:center; flex-wrap:wrap; padding:8px 12px; background:#f6fbfa; border-bottom:1px solid #eef1f5; font-size:13px; }
  .doc .dh label{ display:flex; align-items:center; gap:5px; color:#37475a; font-weight:700; white-space:nowrap; }
  .doc .dh input[type=text]{ height:28px; border:1px solid var(--bd); border-radius:6px; padding:0 6px; font-size:13px; }
  .doc .dh input[type=date]{ height:28px; border:1px solid var(--bd); border-radius:6px; padding:0 6px; font-size:13px; }
  .doc .df{ padding:6px 12px; font-size:12.5px; color:#5a6b7a; border-top:1px solid #eef1f5; white-space:pre-wrap; }
  .bd{ display:inline-block; font-size:11px; font-weight:800; border-radius:6px; padding:1px 6px; }
  .bd.xls{ background:#e3f2ee; color:#0f6b5e; } .bd.warn{ background:#fdecec; color:var(--red); } .bd.dup{ background:#fdf0d5; color:#9a5b05; }
  .bd.hand{ background:#e8eefb; color:#2f4f9a; margin-left:6px; vertical-align:1px; }   /* 직접 작성 표시 (2026-09-17) */
  .bd.up{ background:#eef2f5; color:#556; margin-left:6px; vertical-align:1px; }
  /* 진행 상태 (2026-09-29) — 작성 중 / 제출완료 / 채택 / 거절 / 보류 */
  .st{ display:inline-block; font-size:11.5px; font-weight:800; border-radius:6px; padding:2px 8px; white-space:nowrap; cursor:pointer; border:1px solid transparent; }
  .st:hover{ box-shadow:0 0 0 2px rgba(19,122,108,.18); }
  .st.W{ background:#eef2f5; color:#5b6b7b; }
  /* 변경 이력 줄을 누르면 그때 품목 세부내역 (2026-10-01 「이 부분 클릭 시 세부내역도 보여줘」) */
  /* 변경 이력 = 팝업 (2026-10-01 「이력조회는 팝업으로 — 하단 중간에 보여주니 너무 복잡함」) — stpop 뼈대를 빌려 넓게. 제목줄(.dh)을 끌어 옮긴다(ui-popdrag) · [✕ 닫기]로만 닫힌다 */
  .stpop.rvpop{ padding-top:2vh; align-items:flex-start; }
  .stpop.rvpop .box{ width:min(1560px,97vw); display:flex; flex-direction:column; }
  .stpop.rvpop .box .cmp{ margin:0; border:0; border-radius:0; display:flex; flex-direction:column; min-height:0; padding-bottom:4px; }
  .stpop.rvpop .box .cmp .dh{ cursor:move; font-size:14px; }
  /* 표 높이 = 밑의 막대(ui-gridgrip, 「위 부분 막대로 축소확대」)로 고른다 · 안 골랐으면 revFit 이 화면 바닥까지로 맞춘다 */
  .stpop.rvpop .box .cmp > .kgg{ margin:3px 8px 0; }
  #rvWrap tbody tr.rvrow{ cursor:pointer; }
  #rvWrap tbody tr.rvrow:hover td{ background:#f3f7f5; }
  #rvWrap tbody tr.rvon td{ background:#e3f2ee !important; }
  /* 세부내역 = 표 «밑의 별도 칸»(2026-10-01 「상단·하단 분리 — 막대는 상단에」) : 위 = 이력 표(막대로 높이) · 아래 = 누른 줄의 품목 세부내역(남은 높이 안에서 스크롤) */
  #rvWrap .rvdtl{ margin:6px 8px 4px; border:1px solid #c3e2d8; border-radius:8px; background:#f7fbf9; overflow:auto; }
  #rvWrap .rvdtl td.rvchg{ background:#fff8e1; }
  #rvWrap .rvdtl tr.rvadd td{ background:#f0faf2; }
  #rvWrap .rvdtl tr.rvdel td{ color:#9aa7b3; text-decoration:line-through; background:#fdf3f3; }
  .st.S{ background:#e8eefb; color:#2f4f9a; }
  .st.A{ background:#e3f7df; color:#1f7a34; }
  .st.R{ background:#fdecec; color:#c0392b; }
  .st.H{ background:#fff3c4; color:#8a5a00; }
  /* 판매등록 단계 (2026-10-06) — 판매 등록 [📄 견적서]로 이 견적에서 나온 판매전표가 있을 때 */
  .stsale{ display:inline-block; margin-left:4px; font-size:11.5px; font-weight:800; border-radius:6px; padding:2px 7px; white-space:nowrap;
           background:#e3f4ef; color:#0e6657; border:1px solid #9fd8cb; }
  .stsale.wait{ background:#fff; color:#8a5a00; border:1px dashed #e0c58a; font-weight:700; }
  .stdt{ display:block; font-size:11px; color:#6b7a89; margin-top:2px; font-variant-numeric:tabular-nums; }
  .stdt b{ color:#37475a; }
  .stdt.long{ color:#b45309; font-weight:700; }
  .stpop{ position:fixed; inset:0; background:rgba(15,23,32,.35); display:none; align-items:flex-start; justify-content:center; z-index:1200; padding-top:7vh; }
  .stpop.on{ display:flex; }
  .stpop .box{ background:#fff; width:min(520px,94vw); border-radius:12px; box-shadow:0 12px 40px rgba(0,0,0,.3); overflow:hidden; }
  .stpop .ph{ padding:11px 14px; border-bottom:1px solid #eef1f5; font-weight:800; color:#125a4e; }
  .stpop .pb{ padding:14px; }
  .stpop .pf{ padding:10px 14px; border-top:1px solid #eef1f5; display:flex; gap:8px; justify-content:flex-end; }
  .stpop .row{ display:grid; grid-template-columns:104px 1fr; gap:8px 10px; align-items:center; margin-bottom:9px; }
  .stpop .row label{ font-weight:700; color:#37475a; font-size:13px; text-align:right; }
  .stpop input[type=date], .stpop input[type=text]{ height:32px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; width:100%; }
  .stpop .gbs{ display:flex; gap:6px; flex-wrap:wrap; }
  .stpop .gbs label{ display:inline-flex; align-items:center; gap:5px; border:1px solid var(--bd); border-radius:8px; padding:5px 10px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; text-align:left; }
  .stpop .gbs label:has(input:checked){ border-color:#0f6b5e; background:#e3f2ee; color:#0f6b5e; }
  .dim{ color:#8a98a8; }
  .empty{ padding:28px; text-align:center; color:#8a98a8; }
  .err{ margin:0 12px 12px; padding:8px 12px; border-radius:8px; background:#fdecec; color:#8a2a22; font-size:12.5px; line-height:1.7; }
  .tot{ font-size:13px; color:#37475a; font-weight:700; }
  .tot b{ color:var(--teal); }
  .docview{ margin:0 12px 10px; border:1px solid var(--bd); border-radius:8px; overflow:auto; max-height:60vh; background:#fff; position:relative; }
  .docx{ position:sticky; top:6px; float:right; margin:6px 8px 0 0; z-index:2; height:26px; padding:0 9px; font-size:12px; }
  .xh{ padding:8px 10px; }
  .xh table{ border-collapse:collapse; font-size:14px; }
  .xh td{ border:1px solid #d9e0e7; padding:3px 7px; white-space:pre-wrap; vertical-align:middle; min-width:14px; max-width:520px; line-height:1.35; }
  .dtl{ margin:0 12px 12px; border:1px solid var(--bd); border-radius:8px; overflow:hidden; }
  .dtl .dh{ display:flex; gap:8px 14px; align-items:center; flex-wrap:wrap; padding:8px 12px; background:#f6fbfa; border-bottom:1px solid #eef1f5; font-size:13px; }
  .dtl .dh b{ color:var(--teal); }
  /* 견적서별 비교분석(2026-09-17) — 품명 × 견적서 행렬 */
  .cmp{ margin:0 12px 12px; border:1px solid var(--bd); border-radius:8px; overflow:hidden; }
  .cmp .dh{ display:flex; gap:8px 14px; align-items:center; flex-wrap:wrap; padding:8px 12px; background:#f6fbfa; border-bottom:1px solid #eef1f5; font-size:13px; }
  .cmp table.g th{ white-space:normal; min-width:96px; }
  .cmp td.nm{ text-align:left; white-space:normal; min-width:200px; position:sticky; left:0; background:#fff; z-index:1; }
  .cmp th.nm{ position:sticky; left:0; z-index:3; }
  .cmp .up{ color:var(--red); font-weight:700; } .cmp .dn{ color:#1f5fbf; font-weight:700; } .cmp .same{ color:#8a98a8; }
  .cmp .sub{ font-size:11.5px; color:#6b7a89; }
  .cmp tr.tot td{ background:#eef4f2; font-weight:800; }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「견적서 목록」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 합계 줄 크림(#fcf8e3). 목록·미리보기·비교·이력·원본 표(table.g) 모두. 고른 줄 바탕색·진행 배지·버튼은 그대로 */
  table.g th{ background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700; border:1px solid #9fb6c3 !important; padding:6px 6px; box-shadow:inset 0 -1px 0 #9fb6c3, inset 0 1px 0 #9fb6c3; }
  table.g td{ border:1px solid #c9d3dc; }
  .cmp tr.tot td{ background:#fcf8e3; color:#1f2a37; font-weight:800; }
  /* ★두 줄 머리글(물류비·실 판매금액 묶음 + 센터 이름)이 스크롤하면 윗줄이 사라지던 것 (2026-10-21 사용자 「스크롤하면 물류비, 실판매금액이 없어짐」)
       — th 하나하나가 top:0 sticky 라 둘째 줄이 첫째 줄을 덮었다. 계산조회·비교 표는 thead 를 통째로 고정하고 th 는 보통 흐름으로 */
  .cmp table.g thead{ position:sticky; top:0; z-index:3; }
  .cmp table.g thead th{ position:static; }
</style>
<%-- 날짜 칸 숫자 8자리 이어 치기 (2026-12-08) — 우리 달력(ui-datenav.js)을 안 싣는 화면이라 이 파일이 맡는다 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-date8.js?v=20261208"></script>
</head>
<body>
<div class="wrap">
  <h2>📄 견적서 관리</h2>

  <%-- 올리기 칸은 평소 접혀 있다 (2026-10-01 「영역 너무 차지함 — 버튼으로」) : 목록 도구줄 [📥 견적서 올리기]가 파일 창을 바로 열고, 파일을 고르면(읽는 중·미리보기·오류) 이 칸이 펼쳐진다. 비우면 다시 접힌다(upCardSync) --%>
  <div class="card" id="upCard" hidden>
    <div class="hd">📥 견적서 올리기 <small>— 우리가 낸 견적서 엑셀(xls/xlsx). 여러 개를 한 번에. 미리보기에서 문서번호·견적일·담당자를 확인하고 [💾 저장]</small>
      <span class="sp tot" id="pvTot"></span>
      <button class="btn lnk" style="margin-left:8px" onclick="pvClear()" title="올리기 칸 접기">✕ 접기</button>
    </div>
    <div class="drop" id="drop" onclick="document.getElementById('file').click()">
      📄 <b>견적서 엑셀</b>을 여기에 끌어다 놓거나 눌러서 고르세요
      <small>문서번호 · 견적일 · 수신 · 담당자 · 품목(품명·규격·수량·단가·금액·비고)을 읽습니다. 같은 문서번호가 이미 있으면 새로 올린 것으로 대체합니다.</small>
    </div>
    <input type="file" id="file" accept=".xls,.xlsx" multiple hidden onchange="pickFiles(this.files); this.value='';">
    <div id="pvErr"></div>
    <div id="docView" class="docview" hidden></div>
    <div id="pvWrap" hidden>
      <div id="pvDocs"></div>
      <div class="bar" style="padding:0 12px 12px">
        <button class="btn btn-teal" id="saveBtn" onclick="save()">💾 저장</button>
        <button class="btn" onclick="pvClear()">✕ 미리보기 비우기</button>
      </div>
    </div>
  </div>

  <div class="card">
    <div class="hd">📋 견적서 목록 <small>— 견적일 기준</small>
      <span class="bar" style="margin-left:8px">
        <input type="date" id="fr"> ~ <input type="date" id="to">
        <input type="text" id="mgr" placeholder="담당자" style="width:110px" list="mgrList" autocomplete="off"><datalist id="mgrList"></datalist>
        <input type="text" id="q" placeholder="문서번호 · 수신 · 품명" style="width:200px" onkeydown="if(event.keyCode===13) load()">
        <%-- 수신별 조회 (2026-11-08 사용자 「수신별 조회 구성해줘」) — 조회한 목록의 수신을 모아 고른다(건수·금액). 화면에서 거른다(재조회 없음 · 줄 번호는 _ls 그대로라 체크·상세가 그 줄을 가리킨다) --%>
        <select id="recv" onchange="lsRender()" title="수신(거래처)별로 거릅니다 — 조회한 기간 안의 수신만 나옵니다(건수 · 금액)" style="height:32px;border:1px solid var(--bd);border-radius:7px;padding:0 6px;font-size:13px;min-width:260px;max-width:460px">
          <option value="">수신 전체</option>
        </select>
        <%-- 진행 상태 거르기 (2026-09-29) --%>
        <select id="stf" onchange="load()" title="진행 상태로 거릅니다" style="height:32px;border:1px solid var(--bd);border-radius:7px;padding:0 6px;font-size:13px">
          <option value="">진행 전체</option><option value="W">작성 중</option><option value="S">제출완료</option><option value="A">채택</option><option value="R">거절</option><option value="H">보류</option>
        </select>
        <%-- 이전 판 포함 (2026-10-01) — 제출완료 뒤 고치면 새 판이 생기고 앞 판은 목록에서 빠진다(이력으로). 켜면 앞 판도 줄로 보인다 --%>
        <label class="dim" style="font-size:12.5px;white-space:nowrap;cursor:pointer" title="제출완료·채택 뒤 고쳐 저장하면 새 판(-02 …)이 생기고 앞 판은 목록에서 빠집니다. 켜면 앞 판도 함께 보입니다(체크하고 [📜 이력]으로도 봅니다)"><input type="checkbox" id="inclOld" onchange="load()"> 이전 판 포함</label>
        <button class="btn btn-teal" onclick="load()" style="margin-left:auto">🔍 조회</button>
        <%-- 📥 견적서 올리기 (2026-10-01 「영역 너무 차지함 — 버튼으로」) — 위 올리기 칸을 접어 두고 여기서 파일 창을 바로 연다. 파일을 고르면 위 칸이 펼쳐진다 --%>
        <button class="btn" style="border-color:#137a6c;color:#137a6c;font-weight:800" onclick="upOpen()" title="우리가 낸 견적서 엑셀(xls/xlsx)을 올립니다 — 여러 개를 한 번에. 고르면 위에 미리보기가 펼쳐지고 [💾 저장]으로 넣습니다">📥 견적서 올리기</button>
        <button class="btn" style="border-color:#137a6c;color:#137a6c" onclick="cmpOpen()" title="체크한 견적서(없으면 목록 전체)를 품명 × 견적서 행렬로 비교합니다 — 단가 변동·최저·최고">📊 견적 비교</button>
        <%-- 카톡 공유 (2026-09-28) — ★줄마다 단추를 두면 표가 복잡해져 «체크한 줄»에 대해 도구줄에서 보낸다([선택 삭제]와 같은 방식) --%>
        <button class="btn" style="border-color:#f3c200;background:#fff8dd;color:#7a5c00;font-weight:800" onclick="quoteKakao()" title="체크한 견적서 하나를 카카오톡으로 보냅니다 — 받는 쪽은 로그인 없이 견적서를 보고 인쇄·PDF 저장까지 합니다. ★관리자(총괄관리자)가 승인한 견적서만 보낼 수 있습니다">💬 카톡 공유</button>
        <button class="btn" onclick="quoteLink()" title="체크한 견적서의 공개 주소만 복사합니다 — 카톡·문자·메일 어디에나 붙여 넣을 수 있습니다">🔗 링크 복사</button>
        <%-- 📜 이력 (2026-10-01 「출력에 이력 버튼 추가로 복잡한 — 카톡 공유처럼 하나 선택 후 버튼으로」) — 줄마다 두던 단추를 도구줄로 옮겼다. 체크한 줄 하나의 변경 이력(판·덮어쓰기) --%>
        <button class="btn" style="border-color:#2f4f9a;color:#2f4f9a;font-weight:800" onclick="quoteHist()" title="체크한 견적서 하나의 변경 이력 — 판마다 문서번호·상태·금액·변경 사유, 작성 중 덮어쓰기까지. 이력 줄을 누르면 그때 품목 세부내역">📜 이력</button>
        <button class="btn btn-red" onclick="del()">🗑 선택 삭제</button>
      </span>
      <span class="sp tot" id="lsTot"></span>
    </div>
    <%-- 목록 상자 — 높이 막대(ui-gridgrip.js, 2026-10-01 「여기도 막대로 축소확대」) : 아래 막대를 끌면 목록이 늘고 줄어 밑의 변경 이력·품목 창이 그만큼 오르내린다 --%>
    <div class="tw" id="lsWrap">
      <table class="g">
        <thead><tr>
          <th><input type="checkbox" id="lsAll" onchange="lsAllChk(this)"></th>
          <th class="qdt" id="qdtTh" title="오른쪽 끝을 끌어 칸을 줄이고 늘립니다 · 두 번 누르면 처음 폭">견적일<span class="cgrip" id="qdtGrip"></span></th><th>문서번호</th><th title="눌러서 제출완료·채택·거절·보류와 그 일자를 넣습니다 · 작성 기간 = 작성 시작일부터 제출완료일까지">진행</th><th title="관리자(총괄관리자) 승인 — 승인된 견적서만 카톡 공유·링크 복사가 됩니다. 고쳐 저장하면 새 판이라 승인이 풀립니다">승인</th><th>수신</th><th>담당자</th><th>품목</th><th>줄</th><th>금액(부가세 별도)</th><th>유효기간</th><th>원본</th><th title="A4 견적서 양식 인쇄 · 저장된 원가·마진 계산 조회">출력</th><th title="견적서 작성 화면에서 수정">수정</th><th>등록</th>
        </tr></thead>
        <tbody id="lsBody"><tr><td colspan="15" class="empty">조회 중…</td></tr></tbody>
      </table>
    </div>
    <%-- 진행 상태 창 (2026-09-29) --%>
    <div class="stpop" id="stPop" onclick="if(event.target===this) stClose()">
      <div class="box">
        <div class="ph">📌 견적서 진행 상태 <span class="dim" style="font-weight:600;font-size:12.5px" id="stDoc"></span></div>
        <div class="pb">
          <div id="stApprNote" style="display:none;margin-bottom:8px;padding:7px 10px;border:1px solid #f0c9a0;border-radius:8px;background:#fff6ea;color:#8a4c0d;font-size:12.5px;line-height:1.55"></div>
          <div class="row"><label>지금 상태</label><div class="gbs">
            <label><input type="radio" name="stgb" value="W"> 작성 중</label>
            <label><input type="radio" name="stgb" value="S" onclick="stPick('S')"> 제출완료</label>
            <label><input type="radio" name="stgb" value="A" onclick="stPick('A')"> 채택</label>
            <label><input type="radio" name="stgb" value="R" onclick="stPick('R')"> 거절</label>
            <label><input type="radio" name="stgb" value="H" onclick="stPick('H')"> 보류</label>
          </div></div>
          <div class="row"><label>제출완료 일자</label><input type="date" id="stSub"></div>
          <div class="row"><label>채택 일자</label><input type="date" id="stAdo"></div>
          <div class="row"><label>거절 일자</label><input type="date" id="stRej"></div>
          <div class="row"><label>보류 일자</label><input type="date" id="stHol"></div>
          <div class="row"><label>메모</label><input type="text" id="stMemo" maxlength="200" placeholder="거절 사유 · 보류 까닭 등"></div>
          <div class="dim" style="font-size:12.5px;line-height:1.6" id="stInfo"></div>
          <div class="dim" style="font-size:12.5px;margin-top:4px">· 일자는 항목마다 남습니다(제출 뒤 채택이면 둘 다). 칸을 비우고 저장하면 그 일자는 지워집니다.</div>
        </div>
        <div class="pf"><button class="btn" onclick="stClose()">닫기</button><button class="btn btn-teal" onclick="stSave()">💾 저장</button></div>
      </div>
    </div>
    <div id="cmpWrap" hidden></div>
    <div id="mgWrap" hidden></div>
    <%-- 📜 변경 이력 팝업 (2026-10-01 「팝업으로」) — 내용은 revHistHtml 이 #rvBox 에 그린다. 바깥 클릭으로는 안 닫힌다([✕ 닫기]만 — 세부내역을 펼쳐 보다가 잘못 닫히지 않게) --%>
    <div class="stpop rvpop" id="rvWrap"><div class="box" id="rvBox"></div></div>
    <div id="lsDoc" class="docview" hidden></div>
    <div id="dtlWrap" hidden></div>
  </div>
</div>
<script>
var CTX='${pageContext.request.contextPath}';
var KAKAO_KEY='${kakaoJsKey}', SHARE_BASE='${shareBase}';   /* 카톡 공유 (2026-09-28) — 발주서와 같은 kakao.properties */
var IS_MASTER=('${isMaster}'==='Y');   /* 총괄관리자 — 견적서 [✔ 승인] (2026-11-05 「카톡공유 관리자 승인없이 못올라게」). 서버(quoteAppr·quoteShare)가 다시 본다 */
/* 목록 높이 막대 (2026-10-01 「여기도 막대로 축소확대 기능」) — 발주서 목록과 같은 꼴(막대 = 표 상자 바로 뒤) · 보관 이름 konetGridH.quoteMngList · 더블클릭 = 처음(CSS max-height 46vh) */
if(window.konetGridGrip) konetGridGrip('lsWrap', 'lsWrap', 'quoteMngList');
/* 견적일 칸 폭 막대 (2026-12-23 「견적일 축소확대」) — 끌면 폭, 두 번 누르면 처음(132px), 50~240px */
(function(){ var tb = document.querySelector('#lsWrap table.g'), g = document.getElementById('qdtGrip'), K = 'quoteMng.qdtW', DEF = 132;
  if(!tb || !g) return;
  function setW(w){ w = Math.max(50, Math.min(240, Math.round(w))); tb.style.setProperty('--qdtw', w+'px'); return w; }
  try { var sv = Number(localStorage.getItem(K)); if(sv) setW(sv); } catch(e){}
  g.addEventListener('click', function(e){ e.stopPropagation(); });
  g.addEventListener('dblclick', function(e){ e.stopPropagation(); setW(DEF); try { localStorage.removeItem(K); } catch(x){} });
  g.addEventListener('mousedown', function(e){ e.preventDefault(); e.stopPropagation(); var x0 = e.clientX, w0 = document.getElementById('qdtTh').getBoundingClientRect().width, last = w0; g.classList.add('on');
    function mv(ev){ last = setW(w0 + ev.clientX - x0); }
    function up(){ document.removeEventListener('mousemove', mv); document.removeEventListener('mouseup', up); g.classList.remove('on'); try { localStorage.setItem(K, String(last)); } catch(x){} }
    document.addEventListener('mousemove', mv); document.addEventListener('mouseup', up); });
})();
if(window.konetPopDrag) konetPopDrag('.rvpop', '.dh');   /* 변경 이력 팝업 — 제목줄을 잡고 끈다 · 자리 localStorage konetPopPos.rvWrap · 더블클릭 = 가운데 */
var _pv=[], _ls=[], _docs={}, _docOpen='', _sel=null;
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmt(v){ var x=n(v); return (Math.round(x*100)/100).toLocaleString(); }
function d10(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length>=8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : ''; }
function post(url, body, isJson){ return fetch(CTX+url,{ method:'POST', credentials:'same-origin',
  headers:{'Content-Type': isJson?'application/json':'application/x-www-form-urlencoded; charset=UTF-8'}, body: isJson?JSON.stringify(body):body }); }
function ok(m){ _alertBox(m,{icon:'✅'}); }
/* 단가 묶음이 둘(센터배송 · 택배출고)이면 열을 넷으로 — 머리글에 묶음 이름 (2026-09-17 둘째 표본) */
function priceHead(q){ var p1=(q&&q.price1Nm)||'', p2=(q&&q.price2Nm)||''; if(!p2) return '<th>단가</th><th>금액</th>'; return '<th>'+esc(p1||'단가1')+' 단가</th><th>'+esc(p1||'단가1')+' 금액</th><th>'+esc(p2)+' 단가</th><th>'+esc(p2)+' 금액</th>'; }
function priceCells(l, has2){ var h='<td class="r">'+(n(l.unitPrice)?fmt(l.unitPrice):'')+'</td><td class="r"><b>'+(n(l.amt)?fmt(l.amt):'')+'</b></td>'; if(has2) h+='<td class="r">'+(n(l.unitPrice2)?fmt(l.unitPrice2):'')+'</td><td class="r"><b>'+(n(l.amt2)?fmt(l.amt2):'')+'</b></td>'; return h; }   /* 0 은 빈칸 — 원가 포함 품명비 표시 줄(단가·금액 0·비고에 근거) */
function err(m){ _alertBox(m,{icon:'❌', okColor:'red'}); }
function ask(m, okText){ return new Promise(function(res){ _confirmBox({ msg:m, icon:'❓', okText:okText||'확인', onOk:function(){res(true);}, onCancel:function(){res(false);} }); }); }

/* ── 파일 → 서버 해석 ── */
(function(){
  var d=document.getElementById('drop');
  ['dragenter','dragover'].forEach(function(t){ d.addEventListener(t,function(e){ e.preventDefault(); d.classList.add('on'); }); });
  ['dragleave','drop'].forEach(function(t){ d.addEventListener(t,function(e){ e.preventDefault(); d.classList.remove('on'); }); });
  d.addEventListener('drop',function(e){ if(e.dataTransfer && e.dataTransfer.files) pickFiles(e.dataTransfer.files); });
})();
function readB64(f){ return new Promise(function(res,rej){ var r=new FileReader(); r.onload=function(){ res(String(r.result||'')); }; r.onerror=function(){ rej(new Error(f.name+' 을 읽지 못했습니다')); }; r.readAsDataURL(f); }); }
var DROP_HTML=document.getElementById('drop').innerHTML;
function pickFiles(list){
  var fs=Array.prototype.slice.call(list||[]).filter(function(f){ return /\.(xlsx|xls)$/i.test(f.name); });
  if(!fs.length){ _alertBox('엑셀 파일(xls·xlsx)을 골라 주세요.',{icon:'⚠️'}); return; }
  var big=fs.filter(function(f){ return f.size>5*1024*1024; });
  if(big.length){ _alertBox(big[0].name+' 이 5MB 를 넘습니다.',{icon:'⚠️'}); return; }
  var dr=document.getElementById('drop'); dr.innerHTML='⏳ 읽는 중… ('+fs.length+'개)';
  upCardSync(true);   /* 읽는 동안 올리기 칸을 펼쳐 「읽는 중」이 보이게 */
  fs.forEach(docKeep);
  Promise.all(fs.map(function(f){ return readB64(f).then(function(b){ return { name:f.name, b64:b }; }); }))
    .then(function(files){ return post('/mangr/quoteParse.do', { files:files }, true); })
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t||('HTTP '+r.status)); return JSON.parse(t); }); })
    .then(function(j){
      var docs=(j&&j.docs)||[], errs=(j&&j.errors)||[];
      docs.forEach(function(q){ q._on=true; _pv.push(q); });
      document.getElementById('pvErr').innerHTML = errs.length ? '<div class="err">'+errs.map(esc).join('<br>')+'</div>' : '';
      pvRender();
      if(docs.length){ ok('견적서 <b>'+docs.length+'</b>건을 읽었습니다.<br><span style="font-size:13px;color:#3d4d5c">아래 <b>미리보기</b>에서 문서번호·견적일·담당자·품목을 확인하고 [💾 저장]을 누르세요.</span>'); try{ document.getElementById('pvWrap').scrollIntoView({block:'nearest'}); }catch(e){} }
    })
    .catch(function(e){ err('파일을 읽지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>'); })
    .then(function(){ dr.innerHTML=DROP_HTML; upCardSync(); });
}
function pvRender(){
  var w=document.getElementById('pvWrap'), box=document.getElementById('pvDocs');
  w.hidden = !_pv.length;
  var dups={}; _ls.forEach(function(x){ dups[String(x.docNo||'').trim()]=1; });
  box.innerHTML=_pv.map(function(q,i){
    var lines=q.lines||[], sum=0; lines.forEach(function(l){ sum+=n(l.amt); });
    var dup=!!dups[String(q.docNo||'').trim()];
    return '<div class="doc">'
      +'<div class="dh"><input type="checkbox"'+(q._on?' checked':'')+' onchange="_pv['+i+']._on=this.checked; pvTot()" title="저장할 견적서">'
      +'<span class="bd xls" title="'+esc(q.fileNm)+'">'+esc(q.fileNm)+'</span>'
      +'<label>문서번호 <input type="text" value="'+esc(q.docNo)+'" style="width:150px;font-weight:800" oninput="_pv['+i+'].docNo=this.value.trim(); pvTot()"></label>'
      +'<label>견적일 <input type="date" value="'+d10(q.quoteDt)+'" onchange="_pv['+i+'].quoteDt=this.value"></label>'
      +'<label>수신 <input type="text" value="'+esc(q.recvNm)+'" style="width:130px" oninput="_pv['+i+'].recvNm=this.value"></label>'
      +'<label>담당자 <input type="text" value="'+esc(q.mgrNm)+'" style="width:120px" oninput="_pv['+i+'].mgrNm=this.value"></label>'
      +'<label>유효기간 <input type="text" value="'+esc(q.validTxt)+'" style="width:140px" oninput="_pv['+i+'].validTxt=this.value"></label>'
      +((q.exists||dup)?'<span class="bd dup" title="같은 문서번호가 이미 저장돼 있습니다 — 저장하면 새로 올린 것으로 대체되고 앞의 것은 이력으로 남습니다">⚠ 이미 올린 견적서'+(q.exists?' · '+esc(String(q.exists.regDttm||'').slice(0,16))+(q.exists.regUser?' '+esc(q.exists.regUser):''):'')+'</span>':'')
      +(!q.docNo?'<span class="bd warn">문서번호 없음</span>':'')
      +'<span style="margin-left:auto" class="tot">품목 <b>'+lines.length+'</b>줄 · 합계 <b>'+fmt(sum)+'</b>원</span>'
      +(_docs[q.fileNm]?'<button class="btn lnk'+(_docOpen===q.fileNm?' on':'')+'" onclick="docShow(this.getAttribute(\'data-n\'))" data-n="'+esc(q.fileNm)+'" title="올린 엑셀을 그대로 봅니다">📄 원본 보기</button>':'')
      +'</div>'
      +(q.titleTxt?'<div class="df" style="border-top:0;color:#37475a">'+esc(q.titleTxt)+'</div>':'')
      +'<div class="tw" style="max-height:none"><table class="g"><thead><tr><th>No</th><th>상품코드</th><th>품명</th><th>규격</th><th>Box</th><th>수량</th><th>단위</th>'+priceHead(q)+'<th>비고</th></tr></thead><tbody>'
      +(lines.length?lines.map(function(l){ return '<tr><td>'+esc(l.rowNo)+'</td><td style="color:#0f6b5e;font-weight:700">'+esc(l.prodCd||'')+'</td><td class="l">'+esc(l.prodNm)+'</td><td class="l">'+esc(l.spec)+'</td><td class="r">'+(l.boxQty!=null?fmt(l.boxQty):'')+'</td><td class="r"><b>'+fmt(l.qty)+'</b></td><td>'+esc(l.unit)+'</td>'+priceCells(l, !!q.price2Nm)+'<td class="l">'+esc(l.remark)+'</td></tr>'; }).join('')
        :'<tr><td colspan="11" class="empty">품목 줄을 읽지 못했습니다 — 품명·수량·단가 머리글이 있는지 원본을 확인하세요.</td></tr>')
      +'</tbody></table></div>'
      +(q.remark?'<div class="df">비고 : '+esc(q.remark)+'</div>':'')
      +'</div>';
  }).join('');
  pvTot();
}
function pvTot(){ var on=_pv.filter(function(q){ return q._on; }); document.getElementById('pvTot').innerHTML = _pv.length ? ('저장 대상 <b>'+on.length+'</b>/'+_pv.length+'건') : ''; }
function pvClear(){ _pv=[]; document.getElementById('pvErr').innerHTML=''; docShow(''); _docs={}; pvRender(); upCardSync(); }
/* 올리기 칸 펼침/접힘 (2026-10-01 「영역 너무 차지함 — 버튼으로」) — 미리보기·오류·읽는 중이 있을 때만 보인다. force=true 는 읽는 동안 */
function upOpen(){ document.getElementById('file').click(); }
function upCardSync(force){
  var c=document.getElementById('upCard'); if(!c) return;
  var errOn=!!(document.getElementById('pvErr')||{}).innerHTML;
  c.hidden = !(force || _pv.length || errOn);
}
function save(){
  var docs=_pv.filter(function(q){ return q._on; });
  if(!docs.length){ _alertBox('저장할 견적서를 체크하세요.',{icon:'ℹ️'}); return; }
  var noDoc=docs.filter(function(q){ return !String(q.docNo||'').trim(); });
  if(noDoc.length){ _alertBox('문서번호가 빈 견적서가 '+noDoc.length+'건 있습니다 — 미리보기에서 적어 주세요.',{icon:'⚠️'}); return; }
  /* 기존에 올린 게 있는지는 서버가 문서번호로 확인한다(2026-09-17) — 없으면 바로 저장, 있으면 409 로 목록을 주고 여기서 묻는다. 화면 목록의 기간 필터와 무관 */
  var body=function(confirm){ return { confirm: confirm?'Y':'N', docs: docs.map(function(q){ return { docNo:q.docNo, quoteDt:q.quoteDt, recvNm:q.recvNm, mgrNm:q.mgrNm, validTxt:q.validTxt, titleTxt:q.titleTxt, remark:q.remark, price1Nm:q.price1Nm, price2Nm:q.price2Nm, fileNm:q.fileNm, fileB64:q.fileB64, lines:q.lines }; }) }; };
  /* 저장 전 확인 (2026-09-17 「아무 오류 없어도 저장할 거냐 메세지」) — 문서번호·견적일·담당자·품목 수를 보여 주고 [저장]을 눌러야 진행 */
  var sum=0; docs.forEach(function(q){ (q.lines||[]).forEach(function(l){ sum+=n(l.amt); }); });
  ask('견적서 <b>'+docs.length+'</b>건을 저장합니다.<br><span style="font-size:13px;color:#3d4d5c;text-align:left;display:inline-block">'
      +docs.map(function(q){ return '· <b>'+esc(q.docNo)+'</b> '+d10(q.quoteDt)+' · '+esc(q.mgrNm||'')+' · 품목 '+(q.lines||[]).length+'줄'; }).join('<br>')
      +'</span><br><span style="font-size:13px;color:#3d4d5c">합계 <b>'+fmt(sum)+'</b>원 · 원본 파일도 함께 보관합니다.</span>', '저장')
  .then(function(y){ if(!y) return;
  var b=document.getElementById('saveBtn'); b.disabled=true;
  post('/mangr/quoteSave.do', body(false), true)
    .then(function(r){ return r.text().then(function(t){
        if(r.status===409){
          return ask('<b>이미 올린 견적서</b>가 있습니다.<br><span style="font-size:13px;color:#3d4d5c;white-space:pre-line">'+esc(t)+'</span><br><span style="font-size:13px;color:#3d4d5c">저장하면 앞의 것을 새로 올린 것으로 <b>대체</b>합니다(앞의 것은 이력으로 남습니다).</span>','대체 저장')
            .then(function(y){ if(!y) throw new Error('__cancel'); return post('/mangr/quoteSave.do', body(true), true).then(function(r2){ return r2.text().then(function(t2){ if(!r2.ok) throw new Error(t2); return t2; }); }); });
        }
        if(!r.ok) throw new Error(t); return t; }); })
      .then(function(t){
        var jr={}; try{ jr=JSON.parse(t); if(typeof jr==='string') jr=JSON.parse(jr); if(!jr||typeof jr!=='object') jr={}; }catch(e){}   /* Jackson 이 String 응답을 한 겹 더 감싼다 (2026-10-01 실측) */
        ok('견적서 <b>'+esc(jr.cnt!=null?jr.cnt:docs.length)+'</b>건을 저장했습니다.');
        docs.forEach(function(q){ var d=d10(q.quoteDt), fr=document.getElementById('fr'), to=document.getElementById('to'); if(d && (!fr.value || d<fr.value)) fr.value=d; if(d && (!to.value || d>to.value)) to.value=d; });
        pvClear(); load();
      })
      .catch(function(e){ if(String(e&&e.message)!=='__cancel') err('저장하지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>'); })
      .then(function(){ b.disabled=false; });
  });
}

/* ── 원본 보기 — 엑셀 첫 시트를 병합 살려 표로(전역 XLSX) ── */
function docKeep(f){
  var nm=f.name, r=new FileReader();
  r.onload=function(){
    try{
      var wb=XLSX.read(new Uint8Array(r.result), { type:'array' }), ws=wb.Sheets[wb.SheetNames[0]];
      var html=XLSX.utils.sheet_to_html(ws, { editable:false, header:'', footer:'' }); var mt=/<table[\s\S]*<\/table>/i.exec(html);
      _docs[nm]={ html: mt ? mt[0] : html, sheet:wb.SheetNames[0] };
    }catch(e){ _docs[nm]={ err:String(e&&e.message||e) }; }
    if(_pv.length) pvRender();
  };
  r.readAsArrayBuffer(f);
}
function docShow(nm){
  var v=document.getElementById('docView');
  if(!nm || _docOpen===nm){ _docOpen=''; v.hidden=true; v.innerHTML=''; if(nm) pvRender(); return; }
  var d=_docs[nm]; if(!d) return;
  _docOpen=nm; v.hidden=false;
  var closeBtn='<button class="btn docx" onclick="docShow(\''+esc(nm).replace(/'/g,'&#39;')+'\')">✕ 원본 닫기</button>';
  v.innerHTML = closeBtn + (d.err ? '<div class="err" style="margin:10px">원본을 펼치지 못했습니다 — '+esc(d.err)+'</div>' : '<div class="dim" style="padding:6px 10px 0;font-size:12px">'+esc(nm)+' · 시트 「'+esc(d.sheet)+'」</div><div class="xh">'+d.html+'</div>');
  pvRender();
  try{ v.scrollIntoView({block:'nearest'}); }catch(e){}
}

/* ── 목록 ── */
function load(){
  var fr=document.getElementById('fr').value, to=document.getElementById('to').value, mgr=document.getElementById('mgr').value.trim(), q=document.getElementById('q').value.trim();
  var tb=document.getElementById('lsBody'); tb.innerHTML='<tr><td colspan="15" class="empty">조회 중…</td></tr>';
  _sel=null; document.getElementById('dtlWrap').hidden=true;
  /* 다시 조회(저장·삭제 뒤 포함)하면 아래 비교 표·원본 보기·상세도 접는다 (2026-09-17 「선택 삭제하면 아래도 없어지게」) — 지운 견적서가 비교 표에 남지 않게 */
  _cmp=null; var _cw=document.getElementById('cmpWrap'); if(_cw){ _cw.hidden=true; _cw.innerHTML=''; }
  _lsDocSeq=null; var _ld=document.getElementById('lsDoc'); if(_ld){ _ld.hidden=true; _ld.innerHTML=''; }
  _mgSeq=null; var _mw=document.getElementById('mgWrap'); if(_mw){ _mw.hidden=true; _mw.innerHTML=''; }
  _rvSeq=null; var _rw=document.getElementById('rvWrap'); if(_rw){ _rw.classList.remove('on'); var _rb=document.getElementById('rvBox'); if(_rb) _rb.innerHTML=''; }
  post('/mangr/quoteList.do','frDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)+'&mgrNm='+encodeURIComponent(mgr)+'&findData='+encodeURIComponent(q)+'&statGb='+encodeURIComponent((document.getElementById('stf')||{}).value||'')+'&inclOld='+((document.getElementById('inclOld')||{}).checked?'Y':''))
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return JSON.parse(t); }); })
    .then(function(j){ _ls=(j&&j.data)||[]; lsRender(); if(_pv.length) pvRender(); })
    .catch(function(e){ tb.innerHTML='<tr><td colspan="15" class="empty" style="color:#c0392b">조회 오류 — '+esc(e.message)+'</td></tr>'; });
}
/* ── 진행 상태 (2026-09-29 「제출완료·채택·거절·보류 각 항목에 대한 일자 관리」·「작성하기 시작해서 끝나는데 며칠 걸리는지」) ──
     상태 = W 작성 중 · S 제출완료 · A 채택 · R 거절 · H 보류. 일자는 항목마다 따로 남는다(제출 뒤 채택이면 둘 다 남는다).
     작성 기간 = 작성 시작일(첫 저장일)부터 제출완료일까지. 아직 제출 전이면 오늘까지 「N일째」. */
var ST_NM={ W:'작성 중', S:'제출완료', A:'채택', R:'거절', H:'보류' };
var ST_DTK={ S:'submitDt', A:'adoptDt', R:'rejectDt', H:'holdDt' };
function stGb(x){ var g=String((x&&x.statGb)||'W'); return ST_NM[g]?g:'W'; }
function dnum(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length>=8 ? s.slice(0,8) : ''; }
function dToUtc(s){ s=dnum(s); return s? Date.UTC(+s.slice(0,4), +s.slice(4,6)-1, +s.slice(6,8)) : null; }
function daysBetween(a,b){ var x=dToUtc(a), y=dToUtc(b); return (x==null||y==null)? null : Math.round((y-x)/86400000); }
function todayYmd(){ var t=new Date(); return t.getFullYear()+('0'+(t.getMonth()+1)).slice(-2)+('0'+t.getDate()).slice(-2); }
/* 작성 기간 — 제출완료 전이면 오늘까지 며칠째인지 (하루 만에 끝냈으면 1일) */
function stSpan(x){
  var st=dnum(x.startDt)||dnum(x.quoteDt), sub=dnum(x.submitDt);
  if(!st) return null;
  var end=sub||todayYmd(), d=daysBetween(st,end);
  if(d==null||d<0) return null;
  return { days:d+1, done:!!sub, start:st, end:end };
}
function stCell(x,i){
  var g=stGb(x), dt=dnum(x[ST_DTK[g]]||''), sp=stSpan(x), out='';
  var tip=[]; ['S','A','R','H'].forEach(function(k){ var v=dnum(x[ST_DTK[k]]); if(v) tip.push(ST_NM[k]+' '+d10(v)); });
  if(x.statMemo) tip.push('메모 : '+x.statMemo);
  if(n(x.editCnt)) tip.push('채택 뒤 수정 '+n(x.editCnt)+'회'+(x.editMemo?' · 마지막 사유 : '+x.editMemo:''));
  out+='<span class="st '+g+'" onclick="event.stopPropagation(); stOpen('+i+')" title="'+esc(tip.join(' · ')||'눌러서 진행 상태를 넣습니다')+'">'+ST_NM[g]+(dt?' '+d10(dt).slice(5):'')+'</span>';
  if(sp){
    var txt = sp.done ? ('작성 <b>'+sp.days+'일</b>') : ('작성 <b>'+sp.days+'일째</b>');
    out+='<span class="stdt'+(!sp.done&&sp.days>7?' long':'')+'" title="작성 시작 '+d10(sp.start)+(sp.done?' → 제출완료 '+d10(sp.end):' → 아직 제출 전')+'">'+txt+'</span>';
  }
  /* 제출 → 채택 걸린 기간 (2026-10-13) — 두 일자가 다 있을 때만. 같은 날이면 「당일」. 진행 현황 ③ 채택의 평균과 같은 셈 */
  var subD=dnum(x.submitDt), adoD=dnum(x.adoptDt);
  if(adoD){
    var sa=subD ? daysBetween(subD, adoD) : null;
    if(sa!=null && sa>=0) out+='<span class="stdt" title="제출완료 '+d10(subD)+' → 채택 '+d10(adoD)+'">채택까지 <b>'+(sa===0?'당일':sa+'일')+'</b></span>';
    else if(!subD) out+='<span class="stdt" title="제출일 없이 바로 채택 — 상태를 눌러 제출일을 넣으면 제출→채택 기간을 셉니다">제출일 없음</span>';
  }
  if(n(x.editCnt)) out+='<span class="stdt" title="'+esc(x.editMemo||'')+'">✏ 수정 '+n(x.editCnt)+'회</span>';
  /* 판매등록 단계 (2026-10-06) — 견적의 마지막 단계. 판매 등록 [📄 견적서]로 이어진 판매전표가 있으면 「💰 판매 n건」,
     채택됐는데 아직 없으면 「판매 전」(점선) — 채택에서 멈춘 견적이 눈에 띄게. 옛 서버(saleCnt 없음)면 아무것도 안 붙인다 */
  if(x.saleCnt!=null){
    var sc=n(x.saleCnt);
    if(sc>0) out+='<span class="stsale" title="이 견적에서 나온 판매전표 '+sc+'건 · 마지막 '+d10(dnum(x.saleLastDt))+' · 합계 '+fmt(x.saleAmt)+'원">💰 판매 '+sc+'건</span>';
    else if(g==='A') out+='<span class="stsale wait" title="채택됐지만 아직 이 견적으로 등록한 판매가 없습니다 — 판매 등록 ▸ [📄 견적서]에서 가져오면 연결됩니다">판매 전</span>';
  }
  return out;
}
/* 상태 넣기 창 — 네 일자를 한 자리에서 고친다(빈 칸으로 저장하면 그 일자는 지워진다) */
var _stSeq=null, _stAppr=true, _stCur='W';
var ST_DTID={ S:'stSub', A:'stAdo', R:'stRej', H:'stHol' };
/* 승인 전이면 제출완료(S)·채택(A)·거절(R)은 잠근다 = 작성 중·보류만 — 지금 이미 그 상태면 그대로 둘 수는 있다
   (2026-11-12 · ★보류는 같은 날 「보류도 포함」으로 넣었다가 「다시 보류는 미포함」으로 뺐다 — 다시 넣자는 얘기가 나오면 이 왕복부터) */
function stLocked(g){ return !_stAppr && (g==='S'||g==='A'||g==='R') && g!==_stCur; }
function stOpen(i){
  var x=_ls[i]; if(!x) return; _stSeq=x.quoteSeq;
  var g=stGb(x), p=document.getElementById('stPop');
  p.querySelector('#stDoc').textContent=x.docNo+' · '+(x.recvNm||'');
  /* ★승인 전이면 제출완료·채택·거절은 못 고른다 (2026-11-12 「승인 안되면 제출완료, 채택, 거절 안되게」) — 작성 중·보류만. 마지막 문은 서버(quoteStat.do).
     이미 그 상태인 옛 줄은 그 상태·그 일자만 그대로 둘 수 있다(새로 그쪽으로 옮기거나 그 일자를 새로 넣는 것만 막는다) */
  _stAppr=(x.apprYn==='Y'); _stCur=g;
  Array.prototype.forEach.call(p.querySelectorAll('input[name=stgb]'), function(r){
    r.checked=(r.value===g);
    var lock=stLocked(r.value);
    r.disabled=lock; r.parentNode.style.opacity=lock?'.42':''; r.parentNode.style.cursor=lock?'not-allowed':'';
    r.parentNode.title=lock?'관리자 승인 전 — 승인된 뒤에 고를 수 있습니다':'';
  });
  ['S','A','R'].forEach(function(k){
    var e=p.querySelector('#'+ST_DTID[k]), lock=stLocked(k); if(!e) return;
    e.disabled=lock; e.style.background=lock?'#f1f3f5':''; e.title=lock?'관리자 승인 전 — 승인된 뒤에 넣을 수 있습니다':'';
  });
  var nt=p.querySelector('#stApprNote');
  if(nt){
    nt.style.display=_stAppr?'none':'';
    nt.innerHTML=_stAppr?'':('⚠ <b>관리자 승인 전</b>입니다 — <b>제출완료·채택·거절</b>은 승인된 뒤에 넣을 수 있습니다. (작성 중·보류는 됩니다)<br>'
      +(IS_MASTER?'목록 줄의 <b>[미승인]</b>을 눌러 승인한 뒤 다시 여세요.':'관리자(총괄관리자)에게 <b>승인 요청</b>하세요.'));
  }
  p.querySelector('#stSub').value=d10(dnum(x.submitDt)); p.querySelector('#stAdo').value=d10(dnum(x.adoptDt));
  p.querySelector('#stRej').value=d10(dnum(x.rejectDt)); p.querySelector('#stHol').value=d10(dnum(x.holdDt));
  p.querySelector('#stMemo').value=x.statMemo||'';
  var sp=stSpan(x);
  p.querySelector('#stInfo').innerHTML='작성 시작 <b>'+(sp?d10(sp.start):'—')+'</b>'+(sp?(sp.done?' → 제출완료까지 <b>'+sp.days+'일</b>':' → 오늘까지 <b>'+sp.days+'일째</b>'):'')
    +(n(x.editCnt)?' · 채택 뒤 수정 <b>'+n(x.editCnt)+'회</b>':'');
  p.classList.add('on');
}
function stClose(){ document.getElementById('stPop').classList.remove('on'); _stSeq=null; }
/* 상태를 고르면 그 일자를 오늘로 채워 준다(이미 있으면 그대로) */
function stPick(g){
  var id={ S:'stSub', A:'stAdo', R:'stRej', H:'stHol' }[g]; if(!id) return;
  var e=document.getElementById(id); if(e && !e.value){ var t=new Date(); e.value=t.getFullYear()+'-'+('0'+(t.getMonth()+1)).slice(-2)+'-'+('0'+t.getDate()).slice(-2); }
}
function stSave(){
  if(!_stSeq) return;
  var g=(document.querySelector('input[name=stgb]:checked')||{}).value||'W';
  var body={ quoteSeq:_stSeq, statGb:g,
    submitDt:document.getElementById('stSub').value, adoptDt:document.getElementById('stAdo').value,
    rejectDt:document.getElementById('stRej').value, holdDt:document.getElementById('stHol').value,
    statMemo:document.getElementById('stMemo').value };
  if(stLocked(g)){
    _alertBox('<b>관리자 승인 전</b> 견적서는 <b>'+ST_NM[g]+'</b>(으)로 바꿀 수 없습니다.<br><span style="font-size:13px;color:#3d4d5c">'
      +(IS_MASTER?'목록 줄의 [미승인]을 눌러 승인한 뒤 바꾸세요.':'관리자(총괄관리자)에게 승인 요청하세요.')+' 작성 중·보류는 그대로 저장됩니다.</span>',{icon:'⚠️'});
    return;
  }
  if(g!=='W' && !body[ST_DTK[g]]){ _alertBox(ST_NM[g]+' 일자를 넣으세요.',{icon:'⚠️'}); return; }
  /* 채택인데 제출일이 비면 한 번 묻는다(막지 않는다 — 2026-10-13) : 비어 있으면 제출→채택 기간·평균에서 빠진다 */
  if(g==='A' && !body.submitDt && !stSave._ok){
    _confirmBox({ icon:'❓', okText:'제출일 없이 저장',
      msg:'<b>제출일</b>이 비어 있습니다.<br>제출일이 없으면 <b>제출→채택 기간</b>과 평균에서 이 견적이 빠집니다.<br><span style="font-size:13px;color:#5b6b7c">고객에게 낸 날을 알면 [취소] 뒤 제출일을 넣어 주세요.</span>',
      onOk:function(){ stSave._ok=true; try{ stSave(); } finally { stSave._ok=false; } } });
    return;
  }
  post('/mangr/quoteStat.do', body, true).then(function(r){ return r.json().then(function(j){ if(!r.ok){ var er=new Error((j&&j.error)||('HTTP '+r.status)); er.code=(j&&j.code)||''; throw er; } return j; }); })
    .then(function(){ stClose(); load(); if(window._toast) _toast('진행 상태를 저장했습니다.','success'); })
    .catch(function(e){ if(e.code==='NOAPPR'){ stClose(); load(); } _alertBox('저장하지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>',{icon:'⚠️'}); });
}
/* ★족보 (2026-10-01 「날짜 바뀐 경우 족보 찾기 쉽게 — 견적일 밑에 따라다니게 · 이력도」) — 제출완료 뒤 고친 판은 번호의 날짜가 고친 날이라
   번호만으로는 어디서 왔는지 모른다. 견적일 밑에 앞 판 번호를 「↩ Konet260930-01」로 달고, 누르면 변경 이력 창(revView). 서버 lineage(앞 판 번호 '|' 이음 · 옛 서버면 빈 값) */
/* ★«날짜가 다른» 앞 판만 단다 (같은 날 사용자 「견적일 같은 경우는 이력 조회로 보면 되는데, 다른 견적서로 된 것은 이력 보기 편하게」) —
   같은 날짜 안의 -01 → -02 는 번호만 봐도 이어지고 [📜 이력]으로 본다. 날짜가 바뀐 것만 번호로 못 찾으니 견적일 밑에 따라다닌다 */
function linBase(d){ return String(d||'').replace(/-[0-9]+$/,''); }
function linCell(x,i){
  var me=x.docBase||linBase(x.docNo);
  var a=String(x.lineage||'').split('|').filter(function(s){ return s && linBase(s)!==me; }); if(!a.length) return '';
  /* 견적일 칸 안이라 칸을 넓히지 않게 줄여 보인다 (2026-12-23 「축소가 되는 건가요」 — 긴 계보 줄이 nowrap 이라 칸 폭을 늘리고 있었다) */
  return '<div style="font-size:11.5px;color:#2f4f9a;font-weight:700;white-space:normal;line-height:1.3;cursor:pointer;margin-top:2px" title="이 견적서가 나온 앞 판 — '+esc(a.join(' ← '))+' · 누르면 변경 이력" onclick="event.stopPropagation(); revView('+i+')">↩ '+a.map(function(t){ return '<span style="white-space:nowrap">'+esc(t)+'</span>'; }).join(' ← ')+'</div>';   /* 번호는 끊지 않고 판이 여럿이면 ← 에서 다음 줄로 (2026-12-23 「표시가 보이게까지」) */
}
/* ── 수신별 조회 (2026-11-08) — 조회한 목록(_ls)의 수신을 이름순으로 모아 #recv 에 채우고(건수·금액), 고른 수신만 그린다.
   ★줄 번호 i 는 _ls 그대로(거른 줄은 빈 글자) — 체크(data-i)·상세(detail(i))·카톡·이력이 그 번호를 쓴다. 수신이 빈 줄은 「(수신 없음)」 */
var RECV_NONE='__none__';
function recvKey(x){ var v=String(x.recvNm||'').trim(); return v||RECV_NONE; }
function recvFill(){
  var sel=document.getElementById('recv'); if(!sel) return;
  var cur=sel.value, m={};
  _ls.forEach(function(x){ var k=recvKey(x); if(!m[k]) m[k]={ n:0, amt:0 }; m[k].n++; m[k].amt+=n(x.supplyAmt); });
  var ks=Object.keys(m).sort(function(a,b){ if(a===RECV_NONE) return 1; if(b===RECV_NONE) return -1; return a<b?-1:a>b?1:0; });
  var h='<option value="">수신 전체 ('+_ls.length+'건)</option>';
  ks.forEach(function(k){ h+='<option value="'+esc(k)+'">'+(k===RECV_NONE?'(수신 없음)':esc(k))+' ('+m[k].n+'건 · '+fmt(m[k].amt)+'원)</option>'; });
  sel.innerHTML=h; sel.value=cur; if(sel.value!==cur) sel.value='';   /* 다시 조회해 그 수신이 사라졌으면 전체로 */
}
function lsHit(x){ var v=(document.getElementById('recv')||{}).value||''; return !v || recvKey(x)===v; }
function lsView(){ return _ls.filter(lsHit); }
function lsRender(){
  var tb=document.getElementById('lsBody');
  document.getElementById('lsAll').checked=false;
  recvFill();
  if(!_ls.length){ tb.innerHTML='<tr><td colspan="15" class="empty">조건에 맞는 견적서가 없습니다.</td></tr>'; document.getElementById('lsTot').innerHTML=''; return; }
  var amt=0, cnt=0;
  tb.innerHTML=_ls.map(function(x,i){
    if(!lsHit(x)) return '';
    amt+=n(x.supplyAmt); cnt++;
    return '<tr class="tap'+(_sel===x.quoteSeq?' sel':'')+'" onclick="if(event.target.tagName!==\'INPUT\' && event.target.tagName!==\'BUTTON\' && !(window.getSelection&&String(window.getSelection()).length)) detail('+i+')">'
      +'<td><input type="checkbox" class="lchk" data-i="'+i+'"></td>'
      +'<td class="qdt">'+d10(x.quoteDt)+linCell(x,i)+'</td><td><b>'+esc(x.docNo)+'</b>'
        /* 판 배지 (2026-10-01) — 2판부터 「N판」 · 이전 판(최신이 아님)은 회색 「이전 판」 */
        +(n(x.revNo)>1?'<span class="bd" style="background:#e8eefb;color:#2f4f9a;margin-left:6px;vertical-align:1px" title="'+n(x.revNo)+'판'+(x.revMemo?' · 변경 사유 : '+esc(x.revMemo):'')+(x.revDttm?' · '+esc(String(x.revDttm).slice(0,16)):'')+'">'+n(x.revNo)+'판</span>':'')
        +(x.latestYn==='N'?'<span class="bd" style="background:#eef2f5;color:#6b7a89;margin-left:6px;vertical-align:1px" title="이 뒤에 새 판이 있습니다 — 체크하고 [📜 이력]에서 최신 판을 보세요">이전 판</span>':'')
        +(x.histYn==='Y'&&n(x.revNo)<=1&&x.latestYn!=='N'?'<span class="dim" style="font-size:11px;margin-left:6px" title="작성 중 덮어쓴 기록이 있습니다 — 체크하고 [📜 이력]">📜</span>':'')
        +(x.hasFile==='Y'?'<span class="bd up" title="엑셀 파일을 올려 저장한 견적서 ('+esc(x.fileNm)+')">올림</span>':'<span class="bd hand" title="견적서 작성 화면에서 직접 작성한 견적서(올린 파일 없음)">✍ 직접 작성</span>')
        /* 카톡으로 보낸 적이 있으면 작은 표시만 (2026-09-28 — 줄에 단추를 두지 않는 대신) */
        +(n(x.shareCnt)?'<span class="dim" style="font-size:11px;margin-left:6px" title="카톡·링크로 '+n(x.shareCnt)+'회 보냈습니다'+(x.lastShareDttm?' · 마지막 '+esc(String(x.lastShareDttm).slice(0,16)):'')+'">💬'+n(x.shareCnt)+'</span>':'')
        +'</td><td style="white-space:nowrap">'+stCell(x,i)+'</td><td style="white-space:nowrap">'+apprCell(x,i)+'</td><td>'+esc(x.recvNm)+'</td><td>'+esc(x.mgrNm)+'</td>'
      /* ★품명비(동판비·목형비)는 이름 + 갈래를 함께 보여 준다 (2026-09-20 「여기에도 동판·목형 보이게」·「적용 안 함·원가 포함·별도 청구 표시」) — 서버 feeNms(옛 서버면 빈 값) */
      +'<td class="l" style="max-width:320px">'+(x.firstCd?'<span style="color:#0f6b5e;font-weight:700;font-size:12px;margin-right:6px" title="첫 줄의 우리 상품코드'+(n(x.cdCnt)>1?' · 상품코드가 든 줄 '+n(x.cdCnt)+'개':'')+'">'+esc(x.firstCd)+'</span>':(n(x.cdCnt)?'<span style="color:#0f6b5e;font-weight:700;font-size:12px;margin-right:6px" title="상품코드가 든 줄 '+n(x.cdCnt)+'개(첫 줄에는 없음)">코드 '+n(x.cdCnt)+'줄</span>':''))+esc(x.firstNm)+(n(x.lineCnt)>1?' <span class="dim">외 '+(n(x.lineCnt)-1)+'</span>':'')
        +(x.feeNms?'<div class="dim" style="font-size:11.5px;margin-top:2px">🧷 '+esc(x.feeNms)+'</div>':'')+'</td>'
      +'<td class="r">'+fmt(x.lineCnt)+'</td><td class="r"><b>'+fmt(x.supplyAmt)+'</b></td><td class="dim">'+esc(x.validTxt)+'</td>'
      +'<td>'+(x.hasFile==='Y'?'<button class="btn lnk" onclick="viewFile('+x.quoteSeq+', this.getAttribute(\x27data-n\x27))" data-n="'+esc(x.fileNm)+'" title="올린 엑셀 양식을 화면에서 봅니다 ('+esc(x.fileNm)+')">📄 원본</button>':'<button class="btn lnk" onclick="fileDown(CTX+\'/mangr/quoteExcel.do?quoteSeq='+x.quoteSeq+'\', \'견적서.xls\')" title="우리 견적서 양식 그대로 엑셀로 내려받기">📥 엑셀</button>')+'</td>'
      +'<td style="white-space:nowrap"><button class="btn lnk" onclick="printQuote('+x.quoteSeq+')" title="A4 견적서 양식으로 인쇄">🖨 인쇄</button>'
      /* 마진계산 없는 견적서(hasCalc='N')는 [🧮 계산조회] 를 아예 안 그린다 (2026-09-18 「없으면 아이콘 제외」). ⚠옛 서버(hasCalc 미제공)면 종전대로 그린다 — 눌러도 안내창뿐이라 무해 */
      /* ⚠카톡·링크 단추는 줄마다 두지 않는다 (2026-09-28 「선택하면 카톡공유로 — 그리드가 복잡함」) —
         위 도구줄 [💬 카톡 공유]·[🔗 링크 복사]가 <체크한 줄>에 대해 보낸다([선택 삭제]와 같은 방식).
         줄에는 보낸 적이 있을 때만 문서번호 옆에 작은 💬N 만 남긴다. */
      /* 📜 이력 단추는 줄에 두지 않는다 (2026-10-01 「출력에 이력 버튼 추가로 복잡한 — 카톡 공유처럼 하나 선택 후 버튼으로」) — 도구줄 [📜 이력]이 체크한 줄에 대해 연다. histYn 은 문서번호 옆 작은 표시로만 */
      +(x.hasCalc==='N' ? '' : ' <button class="btn lnk" onclick="marginView('+i+')" title="저장된 원가·마진 계산(근거자료) 조회">🧮 계산조회</button>')+'</td>'
      /* 수정 · ★복사 작성 (2026-09-20 「견적서 목록에서 견적서 복사 작성 추가」) — 복사는 내용만 베껴 새 견적서로(번호·견적일은 오늘 것으로 새로) */
      +'<td>'+(x.latestYn==='N'
        ? '<button class="btn lnk" onclick="editQuote('+x.quoteSeq+')" title="이전 판 — 작성 화면에서 보기만(고치려면 최신 판)">👁 보기</button>'
        : '<button class="btn lnk" style="border-color:#0f6b5e;background:#e3f2ee;color:#0f6b5e;font-weight:800" onclick="editQuote('+x.quoteSeq+')" title="견적서 작성 화면에서 이 견적서를 수정'+(stGb(x)!=='W'?' — '+ST_NM[stGb(x)]+' 뒤라 고쳐 저장하면 새 판(-'+('0'+(n(x.revNo)+1)).slice(-2)+' …)이 됩니다':'')+'">📝 수정</button>')
        +' <button class="btn lnk" onclick="copyQuote('+x.quoteSeq+')" title="이 견적서를 베껴 새 견적서로 — 문서번호·견적일은 오늘 것으로 새로 매깁니다(원본은 그대로)">📋 복사 작성</button></td>'
      +'<td class="dim">'+esc(String(x.regDttm||'').slice(0,16))+(x.regUser?'<br>'+esc(x.regUser):'')+'</td></tr>';
  }).join('');
  if(!cnt) tb.innerHTML='<tr><td colspan="15" class="empty">이 수신의 견적서가 없습니다 — 「수신 전체」로 돌리거나 기간을 넓히세요.</td></tr>';
  var rv=(document.getElementById('recv')||{}).value||'';
  document.getElementById('lsTot').innerHTML='<b>'+cnt+'</b>건'+(rv?' / 전체 '+_ls.length:'')+' · 금액 <b>'+fmt(amt)+'</b>원'+(rv?' <span class="dim">(수신 '+(rv===RECV_NONE?'없음':esc(rv))+')</span>':'');
}
function lsAllChk(el){ Array.prototype.forEach.call(document.querySelectorAll('.lchk'), function(c){ c.checked=el.checked; }); }

/* ── 💬 카톡 공유 · 🔗 링크 (2026-09-28 「발주서 관리처럼」) ──
   카카오톡은 파일을 못 붙인다 ⇒ «로그인 없이 그 견적서 하나만 보는 공개 주소»(/pub/quote.do?t=토큰)를 만들어 링크를 보낸다.
   받는 쪽은 그 화면에서 인쇄·PDF 저장까지 한다. 발주서(poKakao)·거래명세서와 같은 방식이다.
   ★토큰은 <처음 보낼 때> 서버가 발급하고 그 뒤로는 바뀌지 않는다 — 이미 쌓인 옛 견적서도 그대로 보낼 수 있고,
     한 번 보낸 링크가 계속 살아 있다. 링크를 죽이려면 그 견적서의 SHARE_TOKEN 을 NULL 로 지운다. */
/* ★★보낼 견적서 = <체크한 줄> 하나 ([선택 삭제]와 같은 고르는 법).
   2026-09-28 사용자 확정 「카톡은 하나씩 선택하게」 — 같은 거래처면 여러 건을 한 링크로 묶는 것을 잠깐 만들다가 되돌렸다.
   뜻 = 카톡 카드 하나가 견적서 한 장을 가리킨다(주소 하나 = 견적서 하나). 다시 얘기가 나오면 이 이력부터 확인할 것. */
function quotePick(what){
  what=what||'보낼';
  var ks=Array.prototype.filter.call(document.querySelectorAll('.lchk'), function(c){ return c.checked; });
  if(!ks.length){ _alertBox(what+' 견적서를 <b>왼쪽 체크칸</b>에서 하나 고르세요.',{icon:'ℹ️'}); return -1; }
  if(ks.length>1){ _alertBox('견적서는 <b>하나씩</b> 고릅니다 — 체크를 하나만 남겨 주세요.'+(what==='보낼'?'<br><span style="font-size:12.5px;color:#3d4d5c">카톡 카드 하나가 견적서 한 장을 가리키기 때문입니다. 여러 건이면 한 건씩 나눠 보내세요.</span>':''),{icon:'ℹ️'}); return -1; }
  return +ks[0].getAttribute('data-i');
}
/* 📜 이력 — 체크한 줄 하나, 체크가 없으면 «클릭해서 고른 줄»(_sel, 아래 품목이 펼쳐진 줄) (2026-10-01 「카톡 공유처럼 하나 선택 후 버튼으로」 → 「체크나 클릭으로 다 되게 — 선택 내용」).
   이력이 없는 견적서(처음 판뿐)면 그 한 줄만 보인다 */
function quoteHist(){
  var ks=Array.prototype.filter.call(document.querySelectorAll('.lchk'), function(c){ return c.checked; });
  var i=-1;
  if(ks.length===1) i=+ks[0].getAttribute('data-i');
  else if(ks.length>1){ _alertBox('이력은 <b>하나씩</b> 봅니다 — 체크를 하나만 남기거나, 체크를 다 풀고 줄을 눌러 고르세요.',{icon:'ℹ️'}); return; }
  else if(_sel!=null){ i=_ls.findIndex(function(x){ return x.quoteSeq===_sel; }); }
  if(i<0){ _alertBox('이력을 볼 견적서를 <b>체크하거나 줄을 눌러</b> 고르세요.',{icon:'ℹ️'}); return; }
  revView(i);
}
/* ── ✔ 관리자 승인 (2026-11-05 「견적서 카톡공유 관리자 승인없이 못올라게」) ──
   카톡 공유·링크 복사(공개 주소 발급)는 총괄관리자가 승인한 견적서만. 줄의 「승인」 칸 = 승인됨(언제·누가) / 마스터면 [✔ 승인] 단추 / 아니면 「미승인」.
   마스터가 미승인 견적서를 보내려 하면 「승인하고 보내기」를 묻는다. 마지막 문은 서버(quoteShare.do · updateQuoteShare)라 화면을 건너뛰어도 막힌다.
   고쳐 저장하면 새 줄(새 QUOTE_SEQ)이라 승인이 저절로 풀린다 — 승인한 내용 그대로만 나간다. */
function apprCell(x,i){
  if(x.apprYn==='Y'){
    return '<span class="bd" style="background:#e3f2ee;color:#0f6b5e;font-weight:800" title="관리자 승인 '+esc(String(x.apprDttm||'').slice(0,16))+(x.apprUser?' · '+esc(x.apprUser):'')+'">✔ 승인</span>'
      +(IS_MASTER?' <a href="javascript:;" class="dim" style="font-size:11px;margin-left:4px" onclick="event.stopPropagation(); quoteAppr('+i+',\'N\')" title="승인을 거둡니다 — 그 뒤로는 카톡 공유·링크 복사가 막힙니다(이미 보낸 링크는 그대로)">취소</a>':'');
  }
  /* 마스터의 미승인 줄 = 「미승인」 단추(누르면 승인) — 2026-11-05 사용자 「승인을 미승인으로」: 단추 글자가 지금 상태를 말해야 한다 */
  if(IS_MASTER) return '<button class="btn lnk" style="border-color:#b45309;color:#b45309;font-weight:800" onclick="event.stopPropagation(); quoteAppr('+i+',\'Y\')" title="아직 승인 전 — 누르면 승인합니다(승인 뒤 카톡 공유·링크 복사가 됩니다)">미승인</button>';
  return '<span class="dim" style="font-size:12px" title="관리자(총괄관리자) 승인 전 — 승인되면 카톡 공유·링크 복사가 됩니다">미승인</span>';
}
function quoteAppr(i, yn){
  var x=_ls[i]; if(!x) return Promise.resolve(false);
  /* ★승인 취소 = 진행 상태를 «작성 중»으로 되돌린다 (2026-11-12 「승인 취소하면 작성 중으로 되돌리게」) — 되돌리는 것은 서버(updateQuoteAppr).
     제출완료·채택·거절이던 줄만(★보류·작성 중은 그대로 — 같은 날 「다시 보류는 미포함」). 그 세 일자도 지워지므로 먼저 묻는다(옛 상태·일자는 메모 끝에 한 줄로 남는다) */
  var back=(yn!=='Y' && 'SAR'.indexOf(stGb(x))>=0);
  if(back && !quoteAppr._ok){
    return new Promise(function(done){
      _confirmBox({ icon:'❓', okText:'승인 취소', okColor:'red',
        msg:'<b>'+esc(x.docNo||'')+'</b> 승인을 취소합니다.<br>진행 상태 <b>'+ST_NM[stGb(x)]+'</b> → <b>작성 중</b>으로 돌아가고 그 일자는 지워집니다.'
          +'<br><span style="font-size:13px;color:#5b6b7c">옛 상태·일자는 메모 끝에 한 줄로 남습니다. 다시 승인해도 상태는 저절로 돌아오지 않습니다.</span>',
        onOk:function(){ quoteAppr._ok=true; var q; try{ q=quoteAppr(i,yn); } finally { quoteAppr._ok=false; } q.then(done); },
        onCancel:function(){ done(false); } });
    });
  }
  return post('/mangr/quoteAppr.do',{ quoteSeq:x.quoteSeq, apprYn:yn },true)
    .then(function(r){ return r.text().then(function(t){ var j={}; try{ j=JSON.parse(t||'{}'); }catch(e){} if(!r.ok) throw new Error(j.error||t||('HTTP '+r.status)); return j; }); })
    .then(function(j){
      x.apprYn=j.apprYn||yn; x.apprDttm=j.apprDttm||''; x.apprUser=j.apprUser||'';
      if(back){ x.statGb='W'; x.submitDt=''; x.adoptDt=''; x.rejectDt=''; }   /* 서버가 작성 중으로 되돌렸다 — 줄도 맞춘다 (보류·작성 중이던 줄은 그대로) */
      lsRender();
      _toast&&_toast((yn==='Y'?'✔ 승인 — ':'승인 취소 — ')+(x.docNo||'')+(back?' · 진행 상태를 작성 중으로 되돌렸습니다':''),'success');
      if(back) load();   /* 메모(되돌린 기록)·작성 기간까지 서버 값으로 다시 */
      return true;
    })
    .catch(function(e){ _alertBox(esc(e.message),{icon:'⚠️', okColor:'red'}); return false; });
}
function quoteShareUrl(i){
  var x=_ls[i]; if(!x) return Promise.reject(new Error('견적서를 찾지 못했습니다.'));
  /* 승인 관문 — 승인 전이면 누구든 막는다 (2026-11-05 사용자 「승인 안 되었으면 카톡 공유 안 되게」 — 마스터도 줄의 [미승인]을 눌러 승인한 뒤에 보낸다.
     처음엔 관리자에게 「승인하고 바로 보낼까요?」를 물었는데 같은 날 이것으로 바꿨다) */
  if(x.apprYn!=='Y'){
    /* ⚠글만 — 받는 쪽(quoteKakao·quoteLink 의 catch)이 esc() 로 감싸 보여 주므로 HTML 을 넣으면 태그가 그대로 찍힌다 (2026-11-05 실제 발생) */
    /* 마스터가 아니면 「승인이 안 되었다 + 승인 요청하세요」 (2026-11-05 사용자 지시) */
    var err=new Error(IS_MASTER
      ? ('승인 전 견적서는 카톡 공유·링크 복사가 안 됩니다 — '+(x.docNo||'')+' · 줄의 [미승인]을 눌러 승인한 뒤 보내세요.')
      : ('이 견적서는 아직 관리자 승인이 안 되었습니다 — '+(x.docNo||'')+' · 관리자(총괄관리자)에게 승인 요청하세요.'));
    /* 알림창용 꾸민 글(html) — quoteKakao·quoteLink 의 catch 가 e.html 이 있으면 그대로, 없으면 esc(e.message) 로 보여 준다 */
    err.html=IS_MASTER
      ? ('<b>승인 전</b> 견적서는 카톡 공유·링크 복사가 안 됩니다 — '+esc(x.docNo||'')+'<br><span style="font-size:12.5px;color:#3d4d5c">줄의 [미승인]을 눌러 승인한 뒤 보내세요.</span>')
      : ('<b>이 견적서는 아직 관리자 승인이 안 되었습니다</b><br>'+esc(x.docNo||'')+'<br><span style="font-size:13.5px">관리자(총괄관리자)에게 <b>승인 요청</b>하세요.</span><br><span style="font-size:12.5px;color:#3d4d5c">승인된 뒤에 카톡 공유·링크 복사가 됩니다.</span>');
    return Promise.reject(err);
  }
  return post('/mangr/quoteShare.do','quoteSeq='+encodeURIComponent(x.quoteSeq))
    .then(function(r){ return r.json(); })
    .then(function(j){
      if(j&&j.login==='N') throw new Error('로그인이 끊겼습니다 — 다시 로그인한 뒤 눌러 주세요.');
      if(j&&j.code==='NOAPPR'){ x.apprYn='N'; lsRender(); }   /* 다른 사람이 승인을 거둔 경우 — 줄 표시도 맞춘다 (2026-11-05) */
      if(!j||j.result!=='OK'||!j.url) throw new Error((j&&j.message)||'공유 주소를 만들지 못했습니다.');
      x.shareCnt=n(x.shareCnt)+1; x.lastShareDttm=new Date().toISOString().slice(0,16).replace('T',' ');
      return j.url;
    });
}
/* 전송이력 꼬리표 — 보낼 때마다 새 열쇠를 붙여 «어느 전송이 열렸나»를 가른다(공개 주소 자체는 그대로, 떼도 열린다) */
function quoteHistTag(u){ var k=window.konetSendHist?konetSendHist.key():''; return { k:k, u:(k?konetSendHist.tag(u,k):u) }; }
function quoteHistLog(i, gb, ex){
  if(!window.konetSendHist) return;
  var x=_ls[i]||{};
  var o={ docGb:'QUOTE', docSeq:x.quoteSeq, docNo:x.docNo, docDt:x.quoteDt, custNm:x.recvNm, totAmt:n(x.supplyAmt), sendGb:gb };
  for(var k in (ex||{})) o[k]=ex[k];
  konetSendHist.log(o);
}
function quoteLink(){
  var i=quotePick(); if(i<0) return;
  quoteShareUrl(i).then(function(u){
    var done=function(){ _alertBox('견적서 링크를 복사했습니다.<br><span style="font-size:12.5px;color:#3d4d5c">카톡·문자·메일에 붙여 넣으면 받는 쪽이 로그인 없이 봅니다.</span>'
      +'<br><span style="font-size:11.5px;color:#6b7a89;word-break:break-all">'+esc(u)+'</span>',{icon:'🔗'}); lsRender(); };
    if(navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(u).then(done, function(){ prompt('아래 주소를 복사하세요', u); lsRender(); });
    else { prompt('아래 주소를 복사하세요', u); lsRender(); }
  }).catch(function(e){ _alertBox(e.html||esc(e.message),{icon:'⚠️', okColor:'red'}); });
}
function quoteKakao(){
  var i=quotePick(); if(i<0) return;
  var x=_ls[i]; if(!x) return;
  quoteShareUrl(i).then(function(u0){
    var tg=quoteHistTag(u0), u=tg.u;
    /* 키가 없거나 SDK 를 못 받았으면 링크 복사로 물러선다 — 기능이 죽지 않게(발주서와 같은 규칙) */
    if(!window.Kakao || !KAKAO_KEY){
      _alertBox('카카오 공유 설정이 없어 <b>링크 복사</b>로 보냅니다.<br><span style="font-size:12px;color:#6b7a89">kakao.properties 의 kakao.js.key 를 채우고 Kakao Developers 에 이 사이트 도메인을 등록하면 카드로 보내집니다.</span>',{icon:'💬'});
      if(navigator.clipboard&&navigator.clipboard.writeText) navigator.clipboard.writeText(u0); else prompt('아래 주소를 복사하세요', u0);
      lsRender(); return;
    }
    try{ if(!Kakao.isInitialized()) Kakao.init(KAKAO_KEY); }
    catch(e){ _alertBox('카카오 초기화 실패 — '+esc(e.message)+'<br><span style="font-size:12px">[🔗 링크]로 보내세요.</span>',{icon:'⚠️', okColor:'red'}); return; }
    try{
      /* 텍스트형 카드 — 그림(썸네일) 없이 글만(발주서와 같은 꼴. feed 형은 이미지가 필수다) */
      Kakao.Share.sendDefault({ objectType:'text',
        text:'📄 견적서 — '+(x.recvNm||'')+'\n'+d10(x.quoteDt)+' · '+(x.docNo||'')+' · 품목 '+n(x.lineCnt)+'줄 · 합계 '+fmt(x.supplyAmt)+'원(부가세 별도)'+(x.mgrNm?' · '+x.mgrNm:''),
        link:{ mobileWebUrl:u, webUrl:u },
        buttons:[ { title:'견적서 보기', link:{ mobileWebUrl:u, webUrl:u } } ] });
      quoteHistLog(i,'KAKAO',{shareUrl:u, trackKey:tg.k});
      _toast&&_toast('카카오톡으로 보냈습니다 — 견적서 '+(x.docNo||''),'success');
      lsRender();
    }catch(e){
      quoteHistLog(i,'KAKAO',{shareUrl:u, trackKey:tg.k, resultGb:'FAIL', errMsg:e.message});
      _alertBox('카카오 공유 실패 — '+esc(e.message)+'<br><span style="font-size:12px">[🔗 링크]로 보내세요.</span>',{icon:'⚠️', okColor:'red'});
    }
  }).catch(function(e){ _alertBox(e.html||esc(e.message),{icon:'⚠️', okColor:'red'}); });
}
function dl(seq){ fileDown(CTX+'/mangr/quoteFile.do?quoteSeq='+seq, '견적서.xls'); }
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
/* 출력 · 수정 (2026-09-17 「여기에서 견적서 작성 및 출력 가능하게」) — 인쇄는 새 창(A4), 수정은 셸의 견적서 작성 화면을 그 번호로 연다 */
function printQuote(seq){ window.open(CTX+'/mangr/quotePrint.do?quoteSeq='+seq, '_blank'); }
/* ★복사 작성 (2026-09-20) — 같은 길로 열되 copy=Y : 작성 화면이 내용만 베끼고 번호·견적일을 오늘 것으로 새로 매긴다(저장해야 새 견적서가 생긴다) */
function copyQuote(seq){ editQuote(seq, true); }
function editQuote(seq, copy){
  var url=CTX+'/mangr/quoteEdit.do?quoteSeq='+seq+(copy?'&copy=Y':'');
  try{
    var P=window.parent; if(P && P!==window && typeof P.logiFrame==='function'){
      var f=P.document.getElementById('if-quoteEdit'); if(f){ f.src=url; }   /* 먼저 그 번호로 로드 — logiFrame 은 src 가 있으면 유지한다 */
      var m=P.document.querySelector('a.mi[data-key="quoteEdit"]'); if(m){ m.click(); return; }
    }
  }catch(e){}
  window.open(url, '_blank');
}
/* 원본을 화면에서 — 보관한 엑셀을 받아 첫 시트를 병합 살려 표로(전역 XLSX). 창 안에 [내려받기]. (2026-09-17 「원본 누르면 엑셀 양식이 뜨나요」) */
var _lsDocSeq=null;
function viewFile(seq, nm){
  var v=document.getElementById('lsDoc');
  if(_lsDocSeq===seq){ _lsDocSeq=null; v.hidden=true; v.innerHTML=''; return; }
  _lsDocSeq=seq; v.hidden=false; v.innerHTML='<div class="dim" style="padding:14px">원본을 불러오는 중…</div>';
  fetch(CTX+'/mangr/quoteFile.do?quoteSeq='+seq, { credentials:'same-origin' })
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.arrayBuffer(); })
    .then(function(ab){
      if(_lsDocSeq!==seq) return;
      var wb=XLSX.read(new Uint8Array(ab), { type:'array' }), ws=wb.Sheets[wb.SheetNames[0]];
      var html=XLSX.utils.sheet_to_html(ws, { editable:false, header:'', footer:'' }); var mt=/<table[\s\S]*<\/table>/i.exec(html);
      v.innerHTML='<div style="position:sticky;top:0;z-index:2;display:flex;gap:8px;align-items:center;padding:6px 10px;background:#f6fbfa;border-bottom:1px solid #eef1f5"><span class="dim" style="font-size:12.5px">'+esc(nm||'')+' · 시트 「'+esc(wb.SheetNames[0])+'」</span>'
        +'<button class="btn lnk" style="margin-left:auto" onclick="dl('+seq+')">⬇ 내려받기</button><button class="btn lnk" onclick="viewFile('+seq+')">✕ 닫기</button></div>'
        +'<div class="xh">'+(mt?mt[0]:html)+'</div>';
      try{ v.scrollIntoView({block:'nearest'}); }catch(e){}
    })
    .catch(function(e){ v.innerHTML='<div class="err" style="margin:10px">원본을 펼치지 못했습니다 — '+esc(e.message)+' <button class="btn lnk" onclick="dl('+seq+')">⬇ 내려받기</button></div>'; });
}
/* ── 📜 변경 이력 (2026-10-01 「최종이 만들어지기까지 이력 조회 확인 가능하게」) ──
     그 견적서의 개정 사슬(quoteRevHist.do — 앞 판·뒤 판 전부, 지운 판 제외)을 판 차례로. 판마다 문서번호·상태·일자·담당자·금액·변경 사유·저장한 사람.
     ★번호 규칙 = 담당자별 · 그 날짜(DOC_BASE) 안에서 1 씩 — 담당자가 바뀐 판은 그 담당자의 번호(-01 부터)로 이어진다. [🖨]·[👁/📝]는 목록과 같은 함수. */
var _rvSeq=null;
function revView(i){
  var x=_ls[i]; if(!x) return;
  /* 팝업(#rvWrap.stpop.rvpop > #rvBox) — 같은 줄로 다시 부르면(= [✕ 닫기]) 닫는다 (2026-10-01 「팝업으로」) */
  var w=document.getElementById('rvWrap'), b=document.getElementById('rvBox');
  if(_rvSeq===x.quoteSeq){ revClose(); return; }
  _rvSeq=x.quoteSeq; b.innerHTML='<div class="cmp"><div class="dh">📜 변경 이력 <span class="dim">불러오는 중…</span></div></div>'; w.classList.add('on');
  post('/mangr/quoteRevHist.do','quoteSeq='+encodeURIComponent(x.quoteSeq)).then(function(r){ return r.json(); }).then(function(j){
    if(_rvSeq!==x.quoteSeq) return;
    _rvList=(j&&j.data)||[];   /* 줄 클릭(세부내역)이 본다 */
    b.innerHTML=revHistHtml(_rvList, x.quoteSeq, i);
    /* 표 밑 높이 막대 (2026-10-01 「위 부분 막대로 축소확대로 변경」) — 다른 표와 같은 막대 · 보관 konetGridH.quoteMngHist · 더블클릭 = 처음(48vh). 그릴 때마다 새 요소라 다시 건다 */
    if(window.konetGridGrip) konetGridGrip('rvTw', 'rvTw', 'quoteMngHist');
    revFit();
  }).catch(function(e){ b.innerHTML='<div class="cmp"><div class="dh">📜 변경 이력 <button class="btn lnk" style="margin-left:auto" onclick="revClose()">✕ 닫기</button></div><div class="err" style="margin:10px">이력을 불러오지 못했습니다 — '+esc(e.message)+'</div></div>'; });
}
function revClose(){ _rvSeq=null; _rvDtlK=null; var w=document.getElementById('rvWrap'), b=document.getElementById('rvBox'); if(w) w.classList.remove('on'); if(b) b.innerHTML=''; }
/* ★팝업 표의 높이 = «지금 창 자리에서 화면 바닥까지» (2026-10-01 사용자 캡처 「1판 선택하면 2판이 가려짐」) —
   세부내역을 펼치면 표가 길어지는데, 창을 끌어 내려 두었거나 화면이 낮으면 창 바닥이 화면 밖으로 나가 아랫줄이 잘렸다(덮개는 스크롤이 없다).
   ⇒ 표(.tw)의 최대 높이를 창 윗변 기준으로 다시 재서 inline !important 로 건다 — 넘치면 표 안에서 스크롤. 그릴 때·펼칠 때·창 크기·끌기(mouseup)·더블클릭 뒤 다시 잰다 */
function revFit(){
  var w=document.getElementById('rvWrap'), b=document.getElementById('rvBox'); if(!w||!b||!w.classList.contains('on')) return;
  var tw=b.querySelector('.cmp > .tw'), hd=b.querySelector('.cmp > .dh'), dv=document.getElementById('rvDtl'); if(!tw) return;
  var top=b.getBoundingClientRect().top, avail=window.innerHeight - Math.max(0, top) - (hd?hd.offsetHeight:44) - 14;
  var dvOn = dv && !dv.hidden;
  var saved=null; try{ saved=localStorage.getItem('konetGridH.quoteMngHist'); }catch(e){}
  /* 위 표 : 막대로 고른 높이가 있으면 그것이 이긴다(ui-gridgrip 이 inline !important 로 건다). 없으면 화면 바닥까지 — 아래 칸이 열려 있으면 절반까지만(나머지는 아래 칸) */
  if(!saved) tw.style.setProperty('max-height', Math.max(160, Math.floor(dvOn ? avail*0.5 : avail))+'px', 'important');
  /* 아래 칸 : 제 윗변부터 화면 바닥까지 — 넘치면 제 안에서 스크롤 */
  if(dvOn){ var dt=dv.getBoundingClientRect().top; dv.style.maxHeight=Math.max(120, Math.floor(window.innerHeight - dt - 14))+'px'; }
}
window.addEventListener('resize', revFit);
document.addEventListener('mouseup', function(){ setTimeout(revFit, 0); });      /* 제목줄을 끌어 옮긴 뒤 */
document.addEventListener('dblclick', function(){ setTimeout(revFit, 0); });    /* 제목줄 더블클릭 = 가운데로 되돌린 뒤 */
/* ★작성 중 덮어쓰기(actionYn='N' — 같은 번호·담당자에 덮어써 대체된 옛 줄)도 줄로 보인다 (2026-10-01 「작성중도 이력 남는지」 → 「1번으로 진행」).
   판 번호는 그대로 하나 · 회색 「↳ 덮어씀」 · 저장 때·사람·금액 차이만 — 옛 줄은 인쇄·수정이 안 된다(ACTION_YN=N 이라 화면이 못 연다) */
function revHistHtml(l, curSeq, i){
  var nLive=l.filter(function(h){ return h.actionYn!=='N'; }).length, nOvw=l.length-nLive;
  var head='<div class="cmp"><div class="dh">📜 변경 이력 <b>'+esc((_ls[i]||{}).docBase||'')+'</b> <span class="dim">'+nLive+'판'+(nOvw?' · 작성 중 덮어쓰기 '+nOvw+'회':'')+' · 최신이 위 · 줄을 누르면 그때 품목이 아래에(바로 앞 저장과 견줌) · 수정은 목록의 [📝 수정](최신 판만)</span>'
    +'<button class="btn lnk" style="margin-left:auto" onclick="revClose()">✕ 닫기</button></div>';
  if(!l.length) return head+'<div class="dim" style="padding:12px">이력이 없습니다.</div></div>';
  var seenLive=false;
  var rows=l.map(function(h,k){
    var g=stGb(h), dt=dnum(h[ST_DTK[g]]||''), me=(n(h.quoteSeq)===n(curSeq)), ovw=(h.actionYn==='N');
    var prev=k>0?l[k-1]:null, diff=prev?(n(h.supplyAmt)-n(prev.supplyAmt)):0;
    var mgrChg=prev && String(prev.mgrNm||'')!==String(h.mgrNm||'');
    var first=!ovw && !seenLive; if(!ovw) seenLive=true;
    /* 줄을 누르면 그때 품목 세부내역 + 앞 줄 대비 무엇이 바뀌었나 (단추 위는 제외) */
    return '<tr class="rvrow" data-k="'+k+'" title="눌러서 그때 저장한 품목 줄과 앞 줄 대비 바뀐 것을 봅니다" onclick="if(event.target.tagName!==\'BUTTON\') revDtl('+k+', this)"'+(me?' style="background:#f2f9f6"':(ovw?' style="color:#6b7a89;background:#fafbfc"':''))+'>'
      +'<td class="r">'+(ovw?'<span class="dim" style="font-size:11.5px" title="작성 중에 같은 번호에 덮어쓴 옛 내용 — 판 번호는 그대로 하나">↳ 덮어씀</span>':'<b>'+n(h.revNo)+'</b>판'+(h.latestYn==='Y'?'<div style="font-size:11px;color:#1f7a34;font-weight:800">최신</div>':''))+'</td>'
      +'<td>'+(ovw?'<span class="dim">'+esc(h.docNo)+'</span>':'<b>'+esc(h.docNo)+'</b>')+(me?'<div class="dim" style="font-size:11px">(목록의 줄)</div>':'')+'</td>'
      +'<td><span class="st '+g+'"'+(ovw?' style="opacity:.6"':'')+'>'+ST_NM[g]+(dt?' '+d10(dt).slice(5):'')+'</span></td>'
      +'<td>'+d10(h.quoteDt)+'</td><td>'+esc(h.mgrNm)+(mgrChg?' <span class="bd" style="background:#fff3c4;color:#8a5a00" title="앞 판과 담당자가 다릅니다 — 번호가 이 담당자의 차례로 이어집니다">담당자 변경</span>':'')+'</td>'
      +'<td class="r">'+fmt(h.lineCnt)+'</td><td class="r"><b>'+fmt(h.supplyAmt)+'</b>'+(prev?'<div style="font-size:11px;color:'+(diff>0?'#c0392b':(diff<0?'#2f4f9a':'#9aa7b3'))+'">'+(diff>0?'▲ +':(diff<0?'▼ ':'='))+(diff?fmt(Math.abs(diff)):'')+'</div>':'')+'</td>'
      +'<td class="l">'+(ovw?'<span class="dim">작성 중 덮어쓰기 — 그때 저장한 내용</span>':(first?'<span class="dim">처음 판</span>':(h.revMemo?esc(h.revMemo):'<span class="dim">(사유 없음)</span>')))+(n(h.editCnt)&&h.editMemo?'<div class="dim" style="font-size:11px">채택 뒤 수정 사유 : '+esc(h.editMemo)+'</div>':'')+'</td>'
      +'<td class="dim">'+esc(String((ovw?h.regDttm:(h.revDttm||h.regDttm))||'').slice(0,16))+((ovw?h.regUser:(h.revUser||h.regUser))?'<br>'+esc(ovw?h.regUser:(h.revUser||h.regUser)):'')+'</td></tr>';
    /* 「보기」 칸(🖨·👁 보기·📝 수정)은 뺐다 (2026-10-01 사용자 「하단에 보여주니까 필요 없을 듯」) — 내용은 줄을 누르면 아래 칸에, 수정은 목록의 [📝 수정], 인쇄는 목록의 [🖨 인쇄] */
  });
  /* ★최신이 위 (2026-10-01 「이력에서 최신이 위로」) — 셈(앞 줄 대비 ▲▼ · 처음 판 · data-k)은 시간순으로 한 뒤 보이는 차례만 뒤집는다 */
  rows=rows.reverse().join('');
  return head+'<div class="tw" id="rvTw" style="max-height:48vh"><table class="g"><thead><tr><th>판</th><th>문서번호</th><th>상태</th><th>견적일</th><th>담당자</th><th>줄</th><th>금액(부가세 별도)</th><th class="l">변경 사유</th><th>저장</th></tr></thead><tbody>'+rows+'</tbody></table></div>'
    +'<div class="rvdtl" id="rvDtl" hidden></div></div>';   /* 아래 칸 — 누른 줄의 세부내역(막대는 위 표 바로 밑, 이 칸은 막대 아래) */
}
/* ── 이력 줄 세부내역 (2026-10-01 「이 부분 클릭 시 세부내역도 보여줘」) ──
   이력 줄을 누르면 바로 밑에 «그때 저장한 품목 줄»을 펼치고, 바로 앞 줄(앞 판 또는 앞 덮어쓰기)과 견주어
   변경(칸 노랑 · 「옛 값 → 새 값」) · 추가(초록) · 삭제(빨강 취소선) 을 표시한다. 줄 짝은 상품코드, 없으면 품명+규격.
   자료 = 기존 quoteDetail.do(옛 N 줄도 TBL_QUOTE_DTL 은 남아 있어 그대로 읽힌다) · 한 번 읽은 것은 _rvDtl 에 둔다. 다시 누르면 접힌다. */
var _rvList=[], _rvDtl={};
function revDtlGet(seq){
  if(_rvDtl[seq]) return Promise.resolve(_rvDtl[seq]);
  return post('/mangr/quoteDetail.do','quoteSeq='+encodeURIComponent(seq)).then(function(r){ return r.json(); }).then(function(j){ var l=(j&&j.data)||[]; _rvDtl[seq]=l; return l; });
}
/* 줄을 누르면 «아래 칸(#rvDtl)»에 그린다 (2026-10-01 「상단·하단 분리」 — 처음엔 줄 밑 sub-row 였는데 표가 길어져 막대·바닥이 흔들렸다).
   ★같은 줄을 다시 눌러도 닫히지 않는다 (2026-10-01 「다시 클릭하면 닫히기 — 사용자 헷갈린다」) — 누르면 늘 그 줄을 보여 주고, 닫는 길은 아래 칸의 [✕] 하나 */
var _rvDtlK=null;
function revDtl(k, tr){
  var tb=tr.parentNode, dv=document.getElementById('rvDtl'); if(!dv) return;
  var h=_rvList[k], p=k>0?_rvList[k-1]:null; if(!h) return;
  Array.prototype.forEach.call(tb.querySelectorAll('tr.rvon'), function(x){ x.classList.remove('rvon'); });
  _rvDtlK=k; tr.classList.add('rvon');
  dv.hidden=false; dv.innerHTML='<div class="dim" style="padding:8px 10px">품목을 불러오는 중…</div>'; revFit();
  Promise.all([ revDtlGet(h.quoteSeq), p ? revDtlGet(p.quoteSeq) : Promise.resolve(null) ]).then(function(a){
    if(_rvDtlK!==k) return;
    dv.innerHTML=revDiffHtml(a[0], a[1], h, p); revFit();
  }).catch(function(e){ if(_rvDtlK===k) dv.innerHTML='<div class="err" style="margin:8px">품목을 불러오지 못했습니다 — '+esc(e.message)+'</div>'; });
}
function revDtlClose(){
  var dv=document.getElementById('rvDtl'); _rvDtlK=null; if(!dv) return;
  dv.hidden=true; dv.innerHTML='';
  var tb=document.querySelector('#rvTw tbody'); if(tb) Array.prototype.forEach.call(tb.querySelectorAll('tr.rvon'), function(x){ x.classList.remove('rvon'); });
  revFit();
}
function revKey(l){ var c=String(l.prodCd||'').trim(); return c ? ('c:'+c) : ('n:'+cmpKey(l.prodNm)+'|'+cmpKey(l.spec)); }
function revFmt(v, t){ if(t===0) return esc(v==null?'':v); if(v==null||v==='') return ''; return t===2 ? n(v).toLocaleString(undefined,{maximumFractionDigits:2}) : fmt(v); }
function revDiffHtml(cur, prev, h, p){
  cur=cur||[];
  var has2=cur.concat(prev||[]).some(function(l){ return n(l.unitPrice2)||n(l.amt2); });
  var F=[['makerNm','제조사',0],['prodNm','품명',0],['spec','규격',0],['boxQty','Box',1],['qty','수량',1],['unit','단위',0],['unitPrice','단가',2],['amt','금액',1]];
  if(has2) F.push(['unitPrice2','단가2',2],['amt2','금액2',1]);
  F.push(['remark','비고',0]);
  var pm={}; (prev||[]).forEach(function(l){ var k=revKey(l); (pm[k]=pm[k]||[]).push(l); });
  var nAdd=0, nChg=0, nDel=0, rows=[];
  cur.forEach(function(l,i){
    var q=pm[revKey(l)], o=(q&&q.length)?q.shift():null, chg=false, cls='', tag='';
    var cells=F.map(function(f){
      var v=l[f[0]], ov=o?o[f[0]]:null;
      var same=!o || (f[2] ? Math.abs(n(v)-n(ov))<0.0005 : String(v==null?'':v).trim()===String(ov==null?'':ov).trim());
      var txt=revFmt(v,f[2]);
      if(!same){ chg=true; txt='<span class="dim" style="text-decoration:line-through">'+(revFmt(ov,f[2])||'(빈 칸)')+'</span> → <b style="color:#c0392b">'+(revFmt(v,f[2])||'(빈 칸)')+'</b>'; }
      return '<td class="'+(f[2]?'r':'l')+(same?'':' rvchg')+'">'+txt+'</td>';
    });
    if(prev && !o){ cls='rvadd'; tag='<span class="bd" style="background:#dff3e3;color:#1f7a34">추가</span>'; nAdd++; }
    else if(chg){ nChg++; tag='<span class="bd" style="background:#fff3c4;color:#8a5a00">변경</span>'; }
    rows.push('<tr class="'+cls+'"><td class="r">'+(i+1)+'</td><td style="color:#0f6b5e;font-weight:700">'+esc(l.prodCd||'')+'</td>'+cells.join('')+'<td>'+tag+'</td></tr>');
  });
  Object.keys(pm).forEach(function(k){ pm[k].forEach(function(o){
    nDel++;
    rows.push('<tr class="rvdel"><td></td><td>'+esc(o.prodCd||'')+'</td>'+F.map(function(f){ return '<td class="'+(f[2]?'r':'l')+'">'+revFmt(o[f[0]],f[2])+'</td>'; }).join('')+'<td><span class="bd" style="background:#fde2e2;color:#a33;text-decoration:none">삭제</span></td></tr>');
  }); });
  var sumC=0; cur.forEach(function(l){ sumC+=n(l.amt); }); var sumP=0; (prev||[]).forEach(function(l){ sumP+=n(l.amt); });
  var head = p
    ? ('앞 줄(<b>'+esc(p.docNo)+'</b> · '+esc(String(p.regDttm||'').slice(0,16))+') 대비 — 변경 <b>'+nChg+'</b> · 추가 <b>'+nAdd+'</b> · 삭제 <b>'+nDel+'</b>'
       +((nChg+nAdd+nDel)?'':' · <span class="dim">품목 줄은 같습니다(머리 칸이나 비고만 바뀐 저장)</span>')+' · 합계 '+fmt(sumP)+' → <b>'+fmt(sumC)+'</b>')
    : ('처음 저장 — 견줄 앞 내용이 없습니다 · 합계 <b>'+fmt(sumC)+'</b>');
  return '<div style="padding:8px 10px"><div style="font-size:12.5px;margin-bottom:6px;display:flex;gap:8px;align-items:center"><span>📋 <b>'+esc(h.docNo)+'</b> 그때 저장한 품목 <b>'+cur.length+'</b>줄 — '+head+'</span>'
    +'<button class="btn lnk" style="margin-left:auto" onclick="revDtlClose()" title="세부내역 칸 닫기">✕</button></div>'
    +'<div class="tw" style="max-height:none"><table class="g" style="font-size:12px"><thead><tr><th>No</th><th>상품코드</th>'+F.map(function(f){ return '<th>'+f[1]+'</th>'; }).join('')+'<th>비교</th></tr></thead><tbody>'
    +(rows.length?rows.join(''):'<tr><td colspan="'+(F.length+3)+'" class="empty">품목 줄이 없습니다.</td></tr>')+'</tbody></table></div></div>';
}
/* ── 🧮 마진 조회 (2026-09-17 「원가마진계산도 저장 및 조회하게」) ── 작성 화면이 저장한 근거자료(CALC_JSON)를 읽기 전용 표로.
     식 = 작성 화면과 동일. 물류비율·보관값은 저장 스냅샷(set.rate·calc.storeVal) 우선 — 없는 옛 자료만 회사 설정(konetSet.cost)으로. */
var _mgSeq=null;
function mgRate(set){ if(set && set.rate!=null) return n(set.rate);
  try{ var cs=(window.konetSet&&konetSet.cost&&konetSet.cost.centers)||[]; for(var i=0;i<cs.length;i++) if(cs[i].nm===set.center) return n(cs[i].rate); }catch(e){} return 0; }
/* ★센터별 세부분류 (2026-09-28) — 저장 때 실은 센터 스냅샷(set.centers)으로 물류비·실 판매금액·실 마진금액·실 마진율을 센터마다 보여 준다.
   ⚠스냅샷이 없는 옛 저장분은 나누지 않는다 — 그때는 이 기능이 없었고, 지금 회사 설정 비율로 채우면 「그때 근거」가 아니게 된다.
   ⚠센터배송(mode='center')이 아니면 센터가 없으므로 역시 한 칸씩. */
function mgCents(set){ if(!set || set.mode!=='center') return null;
  var cs=(set.centers||[]).filter(function(c){ return (c.nm||'').trim(); });
  return cs.length>1 ? cs.map(function(c){ return { nm:String(c.nm), rate:n(c.rate) }; }) : null; }
function mgShort(nm){ return String(nm||'').replace(/센터$/,''); }
function marginView(i){
  var x=_ls[i]; if(!x) return;
  var w=document.getElementById('mgWrap');
  if(_mgSeq===x.quoteSeq){ _mgSeq=null; w.hidden=true; w.innerHTML=''; return; }
  _mgSeq=x.quoteSeq; w.hidden=false; w.innerHTML='<div class="cmp"><div class="dh">🧮 원가·마진 근거 <span class="dim">불러오는 중…</span></div></div>';
  Promise.all([
    post('/mangr/quoteMst.do','quoteSeq='+encodeURIComponent(x.quoteSeq)).then(function(r){ return r.json(); }),
    post('/mangr/quoteDetail.do','quoteSeq='+encodeURIComponent(x.quoteSeq)).then(function(r){ return r.json(); })
  ]).then(function(a){
    if(_mgSeq!==x.quoteSeq) return;
    var mst=(a[0]&&a[0].mst)||{}, lines=(a[1]&&a[1].data)||[];
    var cj=null; try{ cj=JSON.parse(mst.calcJson||'null'); }catch(e){}
    /* ★「계산 있음」 = 입력 아홉 칸 중 0 이 아닌 값이 하나라도 (2026-09-20 「원가계산에서 목형·동판만 이 역시 계산조회 없게」) —
       품명비(동판·목형)만 적은 것은 계산이 아니다. 목록 아이콘(selectQuoteList.hasCalc)·작성 화면 calcHasVal 과 같은 규칙. */
    var mgKeys=['moqQty','buy','box','trans','store','split','pack','target','tgtAmt'];
    var hasReal=!!cj && !!cj.calcs && cj.calcs.some(function(c){ return c && mgKeys.some(function(k){ return n(c[k])>0; }); });
    if(!hasReal){
      _mgSeq=null; w.hidden=true; w.innerHTML='';
      _alertBox('이 견적서에는 저장된 원가·마진 계산이 없습니다.<br><span style="font-size:13px;color:#3d4d5c">견적서 작성 화면에서 품목 줄의 [🧮]로 계산해 저장하면 여기서 조회됩니다.</span>',{icon:'ℹ️'});
      return;
    }
    var gen={}; (cj.genRows||[]).forEach(function(r){ gen[r]=true; });
    var mains=lines.filter(function(l){ return !gen[l.rowNo]; });
    var set=cj.set||{}, rate=mgRate(set);
    var dcRate=n(set.dcRate);   /* DC 비율 스냅샷(2026-09-18 「DC 비는 11.5%」) — 없는 옛 저장분은 그때 규칙(물류비 0) 그대로 */
    var cents=mgCents(set), K=cents?cents.length:0;   /* 센터별 세부분류 (2026-09-28) */
    var modeTxt= set.mode==='center' ? ('센터배송 — '+(cents? ('센터 '+K+'곳 · 기준 '+esc(set.center||'')+' '+rate+'%') : (esc(set.center||'')+' '+rate+'%'))) : (set.mode==='parcel' ? ('직송 — 직송비/박스 '+fmt(set.fee)+'원') : ('DC — '+(dcRate? dcRate+'%' : '물류비 없음')));   /* 이름 변경 2026-09-18 「직송→DC · 택배→직송」 (값 direct/parcel 은 그대로) */
    var h='<div class="cmp"><div class="dh"><b>🧮 원가·마진 근거</b> <b style="color:#137a6c">'+esc(x.docNo)+'</b> · '+d10(x.quoteDt)
      /* [삭제 2026-09-20 「표시 제거 — 중복임」] 이 줄의 [✏ 수정] 단추 — 바로 위 목록 줄에 [📝 수정]이 있어 겹쳤다(안내 문구도 그 단추를 가리키게) */
      +' <span class="dim">저장 때 스냅샷 그대로 · 물류비 = '+modeTxt+' · 고치려면 목록 줄의 [📝 수정]</span>'
      +'<button class="btn lnk" style="margin-left:auto" onclick="marginView('+i+')">✕ 닫기</button></div>'
      /* ★센터별 세부분류면 머리글이 두 줄 — 앞 칸은 rowspan, 네 묶음은 colspan + 아랫줄에 센터 이름 (2026-09-28) */
      +'<div class="tw" style="max-height:56vh"><table class="g"><thead>'
      +(cents
        ? ('<tr><th class="nm" rowspan="2">품명 / 규격</th><th rowspan="2">MOQ수량</th><th rowspan="2">단가</th><th rowspan="2">박스<br>입수량</th><th rowspan="2">구매<br>(계산)</th><th rowspan="2">구매 계</th><th rowspan="2" title="확인용 메모 칸(2026-09-18) — 계산과 무관, 작성 화면에서 적은 값 그대로">타겟금액</th><th rowspan="2">판매<br>적용단가</th><th rowspan="2">판매 계</th>'
           +'<th colspan="'+K+'">물류비</th><th colspan="'+K+'">실 판매금액</th><th colspan="'+K+'">실 마진금액</th><th colspan="'+K+'">실 마진율</th>'
           +'<th rowspan="2">품명비 (동판·목형)</th></tr><tr>'
           +[ '물류비','실 판매금액','실 마진금액','실 마진율' ].map(function(g){ return cents.map(function(z){
               return '<th style="font-size:11px'+(z.nm===set.center?';color:#0f6b5e;text-decoration:underline':'')+'" title="'+esc(g)+' — '+esc(z.nm)+' (물류비율 '+z.rate+'%)'+(z.nm===set.center?' · 기준 센터':'')+'">'+esc(mgShort(z.nm))+'</th>'; }).join(''); }).join('')
           +'</tr>')
        : ('<tr><th class="nm">품명 / 규격</th><th>MOQ수량</th><th>단가</th><th>박스<br>입수량</th><th>구매<br>(계산)</th><th>구매 계</th><th title="확인용 메모 칸(2026-09-18) — 계산과 무관, 작성 화면에서 적은 값 그대로">타겟금액</th><th>판매<br>적용단가</th><th>판매 계</th><th>물류비</th><th>실 판매금액</th><th>실 마진금액</th><th>실 마진율</th><th>품명비 (동판·목형)</th></tr>'))
      +'</thead><tbody>';
    var tI=0, tO=0, tP=0, tQ=0, tR=0, rows=0;
    var zero=function(){ return cents? cents.map(function(){ return 0; }) : null; };
    var tPc=zero(), tQc=zero(), tRc=zero();   /* 센터별 합계 (2026-09-28) */
    mains.forEach(function(l,idx){
      var c=cj.calcs[idx]; if(!c) return; rows++;
      var G=n(c.box), Q0=n(c.moqQty), E=n(c.buy);
      /* ★MOQ 변형 줄(variant)은 윗줄(품명 줄)의 동판·목형 선택을 따른다 (2026-11-11 — 작성 화면 feeSrcOf 와 같은 규칙 : 원가 포함이면 금액 ÷ 그 줄 MOQ) */
      var inh=!!(c.variant && !(c.extras && c.extras.length));   /* 제 동판·목형 칸이 없는 변형 줄만 윗줄을 따른다 (2026-11-13 — 작성 화면 varInh 와 같은 규칙) */
      var fsrc=c; if(inh){ for(var pk=idx-1; pk>=0; pk--){ if(!(cj.calcs[pk]&&cj.calcs[pk].variant)){ fsrc=cj.calcs[pk]||{}; break; } } }
      var exCost=(fsrc.extras||[]).filter(function(e){ return e.use==='cost'; }).reduce(function(a2,e){ return a2+n(e.qty)*n(e.price); },0);
      var exPer=Q0? exCost/Q0 : 0;
      var store=(c.storeVal!=null)? n(c.storeVal) : n(c.store);
      var H=E+n(c.trans)+store+n(c.split)+n(c.pack)+exPer;
      var I=H*G, N=n(l.unitPrice), O=N*G;
      var P= set.mode==='center' ? O*rate/100 : (set.mode==='parcel' ? n(set.fee) : O*dcRate/100);
      var lgMan = set.mode!=='center' && c.lgFee!=null && c.lgFee!=='';   /* 줄 물류비 직접 입력(2026-11-09, 작성 화면 lgFeeMan 과 같은 규칙) */
      if(lgMan) P=n(c.lgFee);
      var Q=O-P, R=Q-I, S=I?(Q/I-1):0;
      tI+=I; tO+=O; tP+=P; tQ+=Q; tR+=R;
      /* 센터별 — 식은 위와 같고 비율만 그 센터 것 (2026-09-28) */
      var cc=cents? cents.map(function(z){ var p=O*n(z.rate)/100, q=O-p; return { P:p, Q:q, R:q-I, S:I?(q/I-1):0 }; }) : null;
      if(cc) cc.forEach(function(z,k){ tPc[k]+=z.P; tQc[k]+=z.Q; tRc[k]+=z.R; });
      var pb=(c.extras||[]).filter(function(e){ return (e.nm||'').trim()&&(n(e.qty)*n(e.price)||e.use!=='off'); }).map(function(e){
        var lab= e.use==='sub'?'서브 줄':(e.use==='cost'?('원가 포함'+(e.hide?' · 견적서 제외':'')):'안 함');   /* hide = 견적서에서만 뺀 것 (2026-09-20) */
        return esc(e.nm)+' '+fmt(n(e.qty)*n(e.price))+' <span class="sub">('+lab+')</span>'; }).join(' · ');
      if(inh && exCost) pb='<span class="sub" title="MOQ 변형 줄 — 윗줄 품명의 원가 포함 동판·목형을 이 줄 MOQ 로 나눠 구매(계산)에 더했습니다">↑ 윗줄 원가 포함 '+fmt(exCost)+' ÷ '+fmt(Q0)+'</span>';
      var pct=function(v){ return (I&&O)?((Math.round(v*10000)/100)+'%'):''; };
      var four = cc
        ? ( cc.map(function(z){ return '<td class="r">'+fmt(z.P)+'</td>'; }).join('')
          + cc.map(function(z){ return '<td class="r">'+fmt(z.Q)+'</td>'; }).join('')
          + cc.map(function(z){ return '<td class="r'+(z.R<0?' up':'')+'"><b>'+fmt(z.R)+'</b></td>'; }).join('')
          + cc.map(function(z){ return '<td class="r"><b'+(z.S<0?' class="up"':'')+'>'+pct(z.S)+'</b></td>'; }).join('') )
        : ( '<td class="r"'+(lgMan?' style="background:#fff3c4" title="이 줄에 직접 넣은 물류비"':'')+'>'+fmt(P)+'</td><td class="r">'+fmt(Q)+'</td>'
          + '<td class="r'+(R<0?' up':'')+'"><b>'+fmt(R)+'</b></td>'
          + '<td class="r"><b'+(S<0?' class="up"':'')+'>'+pct(S)+'</b></td>' );
      h+='<tr><td class="nm"><b>'+esc(l.prodNm)+'</b>'+(l.makerNm?' <span class="sub">('+esc(l.makerNm)+')</span>':'')+(l.spec?'<div class="sub">'+esc(l.spec)+'</div>':'')+'</td>'
        +'<td class="r">'+fmt(Q0)+'</td><td class="r"'+(c.buyMemo?' title="📝 '+esc(c.buyMemo)+'" style="background:#fff8dd;cursor:help"':'')+'>'+fmt(E)+(c.buyMemo?' <span style="font-size:11px">📝</span>':'')+'</td><td class="r">'+fmt(G)+'</td>'   /* 배송 단가 메모 팁 (2026-11-05) */
        +'<td class="r">'+fmt(H)+'</td><td class="r">'+fmt(I)+'</td>'
        +'<td class="r">'+(n(c.tgtAmt)?fmt(c.tgtAmt):'<span class="same">—</span>')+'</td>'
        +'<td class="r"><b>'+fmt(N)+'</b></td><td class="r">'+fmt(O)+'</td>'
        +four
        +'<td class="l" style="white-space:normal;min-width:160px">'+(pb||'<span class="same">—</span>')+'</td></tr>';
    });
    var tS=tI?(tQ/tI-1):0;
    /* ⚠합계 줄도 머리글·자료 줄과 칸 수가 같아야 한다 — 센터별이면 네 묶음이 각각 센터 수만큼 (2026-09-28) */
    var tFour = cents
      ? ( tPc.map(function(v){ return '<td class="r">'+fmt(v)+'</td>'; }).join('')
        + tQc.map(function(v){ return '<td class="r">'+fmt(v)+'</td>'; }).join('')
        + tRc.map(function(v){ return '<td class="r'+(v<0?' up':'')+'"><b>'+fmt(v)+'</b></td>'; }).join('')
        + tQc.map(function(v){ var s=tI?(v/tI-1):0; return '<td class="r"><b'+(s<0?' class="up"':'')+'>'+(tI?(Math.round(s*10000)/100)+'%':'')+'</b></td>'; }).join('') )
      : ( '<td class="r">'+fmt(tP)+'</td><td class="r">'+fmt(tQ)+'</td><td class="r"><b>'+fmt(tR)+'</b></td><td class="r"><b>'+(tI?(Math.round(tS*10000)/100)+'%':'')+'</b></td>' );
    h+='<tr class="tot"><td class="nm">합계 ('+rows+'품목)</td><td></td><td></td><td></td><td></td><td class="r">'+fmt(tI)+'</td><td></td><td></td><td class="r">'+fmt(tO)+'</td>'+tFour+'<td></td></tr>';
    h+='</tbody></table></div></div>';
    w.innerHTML=h;
    try{ w.scrollIntoView({block:'nearest'}); }catch(e){}
  }).catch(function(e){ w.innerHTML='<div class="err">근거자료를 불러오지 못했습니다 — '+esc(e.message)+'</div>'; });
}
function detail(i){
  var x=_ls[i]; if(!x) return; _sel=x.quoteSeq; lsRender();
  var w=document.getElementById('dtlWrap'); w.hidden=false;
  w.innerHTML='<div class="dtl"><div class="dh"><b>'+esc(x.docNo)+'</b> · '+d10(x.quoteDt)+' · '+esc(x.recvNm)+' · 담당 '+esc(x.mgrNm)+(x.validTxt?' · '+esc(x.validTxt):'')+'<span style="margin-left:auto" class="dim">불러오는 중…</span></div></div>';
  post('/mangr/quoteDetail.do','quoteSeq='+encodeURIComponent(x.quoteSeq))
    .then(function(r){ return r.json(); })
    .then(function(j){
      if(_sel!==x.quoteSeq) return;
      var ls=(j&&j.data)||[], sum=0; ls.forEach(function(l){ sum+=n(l.amt); });
      w.innerHTML='<div class="dtl"><div class="dh"><b>'+esc(x.docNo)+'</b> · '+d10(x.quoteDt)+' · '+esc(x.recvNm)+' · 담당 '+esc(x.mgrNm)+(x.validTxt?' · '+esc(x.validTxt):'')
        +'<span style="margin-left:auto" class="tot">품목 <b>'+ls.length+'</b>줄 · 합계 <b>'+fmt(sum)+'</b>원</span></div>'
        +(x.titleTxt?'<div class="df" style="border-top:0;color:#37475a">'+esc(x.titleTxt)+'</div>':'')
        +'<div class="tw" style="max-height:none"><table class="g"><thead><tr><th>No</th><th>상품코드</th><th>제조사</th><th>품명</th><th>규격</th><th>Box</th><th>수량</th><th>단위</th>'+priceHead(x)+'<th>비고</th></tr></thead><tbody>'
        +(ls.length?ls.map(function(l){ return '<tr><td>'+esc(l.rowNo)+'</td><td style="color:#0f6b5e;font-weight:700">'+esc(l.prodCd||'')+'</td><td>'+esc(l.makerNm||'')+'</td><td class="l">'+esc(l.prodNm)+'</td><td class="l">'+esc(l.spec)+'</td><td class="r">'+(l.boxQty!=null?fmt(l.boxQty):'')+'</td><td class="r"><b>'+fmt(l.qty)+'</b></td><td>'+esc(l.unit)+'</td>'+priceCells(l, !!x.price2Nm)+'<td class="l">'+esc(l.remark)+'</td></tr>'; }).join(''):'<tr><td colspan="14" class="empty">품목 줄이 없습니다.</td></tr>')
        +'</tbody></table></div>'+(x.remark?'<div class="df">비고 : '+esc(x.remark)+'</div>':'')+'</div>';
    })
    .catch(function(e){ w.innerHTML='<div class="err">품목을 불러오지 못했습니다 — '+esc(e.message)+'</div>'; });
}
function del(){
  var ks=Array.prototype.filter.call(document.querySelectorAll('.lchk'), function(c){ return c.checked; }).map(function(c){ return _ls[+c.getAttribute('data-i')]; });
  if(!ks.length){ _alertBox('지울 견적서를 체크하세요.',{icon:'ℹ️'}); return; }
  ask('견적서 <b>'+ks.length+'</b>건을 지웁니다.<br><span style="font-size:13px;color:#3d4d5c">'+esc(ks.slice(0,5).map(function(x){ return x.docNo; }).join(', '))+(ks.length>5?' …':'')+'</span>','삭제').then(function(y){ if(!y) return;
    post('/mangr/quoteDelete.do', { seqs: ks.map(function(x){ return x.quoteSeq; }) }, true)
      .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return t; }); })
      .then(function(t){ ok(t+'건을 지웠습니다.'); load(); })
      .catch(function(e){ err('지우지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>'); });
  });
}

/* ── 견적서별 비교분석 (2026-09-17) ── 체크한 견적서(없으면 목록 전체, 최대 30) → 서버에서 품목 줄을 받아 품명 × 견적서 행렬.
     같은 품명(띄어쓰기·대소문자 무시)이 같은 줄. 칸 = 단가1(센터배송) · 아래 작은 글씨로 수량·단가2. 앞 견적 대비 단가 변동은 빨강(↑)/파랑(↓).
     맨 오른쪽 = 최저·최고·최근 변동. 맨 아래 = 견적서 합계·품목 수. [📥 엑셀] 은 같은 표를 시트로. */
var _cmp=null;
function cmpKey(s){ return String(s||'').replace(/\s+/g,'').toLowerCase(); }
function cmpOpen(){
  var seqs=Array.prototype.filter.call(document.querySelectorAll('.lchk'), function(c){ return c.checked; }).map(function(c){ return _ls[+c.getAttribute('data-i')].quoteSeq; });
  if(!seqs.length) seqs=lsView().map(function(x){ return x.quoteSeq; });   /* 수신을 골랐으면 그 수신의 줄만 (2026-11-08) */
  if(seqs.length<1){ _alertBox('비교할 견적서가 없습니다 — 목록을 먼저 조회하세요.',{icon:'ℹ️'}); return; }
  if(seqs.length>30){ seqs=seqs.slice(0,30); _toast&&_toast('최근 30건까지만 비교합니다','warning'); }
  var w=document.getElementById('cmpWrap'); w.hidden=false; w.innerHTML='<div class="cmp"><div class="dh">📊 견적 비교 <span class="dim">불러오는 중…</span></div></div>';
  post('/mangr/quoteCompare.do', { seqs:seqs }, true)
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t); return JSON.parse(t); }); })
    .then(function(j){ _cmp=cmpBuild((j&&j.data)||[]); cmpRender(); try{ w.scrollIntoView({block:'nearest'}); }catch(e){} })
    .catch(function(e){ w.innerHTML='<div class="err">비교 자료를 불러오지 못했습니다 — '+esc(e.message)+'</div>'; });
}
function cmpBuild(rows){
  var qs=[], qi={}, ps=[], pi={};
  rows.forEach(function(r){
    var k=String(r.quoteSeq); if(qi[k]==null){ qi[k]=qs.length; qs.push({ seq:r.quoteSeq, docNo:r.docNo, quoteDt:r.quoteDt, recvNm:r.recvNm, mgrNm:r.mgrNm, price1Nm:r.price1Nm, price2Nm:r.price2Nm, supplyAmt:n(r.supplyAmt), cnt:0 }); }
    var pk=cmpKey(r.prodNm); if(pi[pk]==null){ pi[pk]=ps.length; ps.push({ key:pk, prodNm:r.prodNm, spec:r.spec, cells:{} }); }
    var p=ps[pi[pk]]; p.cells[k]={ price:n(r.unitPrice), price2:(r.unitPrice2==null?null:n(r.unitPrice2)), qty:n(r.qty), amt:n(r.amt) }; if(!p.spec && r.spec) p.spec=r.spec;
    qs[qi[k]].cnt++;
  });
  qs.sort(function(a,b){ return (a.quoteDt||'')<(b.quoteDt||'')?-1:((a.quoteDt||'')>(b.quoteDt||'')?1:(a.seq-b.seq)); });
  return { qs:qs, ps:ps };
}
function cmpRender(){
  var w=document.getElementById('cmpWrap'), c=_cmp; if(!c) return;
  var has2=c.qs.some(function(q){ return !!q.price2Nm; });
  var h='<div class="cmp"><div class="dh"><b>📊 견적 비교</b> <span class="dim">견적서 '+c.qs.length+'건 · 품목 '+c.ps.length+'종 · 단가 = '+esc(c.qs[0]&&c.qs[0].price1Nm||'첫째 묶음')+(has2?' (아래 작은 글씨 = 둘째 묶음 단가)':'')+' · 앞 견적 대비 <span class="up">▲빨강</span>/<span class="dn">▼파랑</span></span>'
    +'<button class="btn lnk" style="margin-left:auto" onclick="cmpExcel()">📥 엑셀</button><button class="btn lnk" onclick="document.getElementById(\'cmpWrap\').hidden=true">✕ 닫기</button></div>'
    +'<div class="tw" style="max-height:60vh"><table class="g"><thead><tr><th class="nm">품명 / 규격</th>';
  c.qs.forEach(function(q){ h+='<th title="'+esc(q.recvNm)+' · '+esc(q.mgrNm)+'">'+esc(q.docNo)+'<div class="sub">'+d10(q.quoteDt)+'</div></th>'; });
  h+='<th>최저</th><th>최고</th><th>최근 변동</th></tr></thead><tbody>';
  c.ps.forEach(function(p){
    h+='<tr><td class="nm"><b>'+esc(p.prodNm)+'</b>'+(p.spec?'<div class="sub">'+esc(p.spec)+'</div>':'')+'</td>';
    var prev=null, vals=[], last=null, lastPrev=null;
    c.qs.forEach(function(q){
      var cell=p.cells[String(q.seq)];
      if(!cell){ h+='<td class="same">—</td>'; return; }
      var pr=cell.price, dif='';
      if(prev!=null && prev>0 && pr!==prev){ var pct=Math.round((pr-prev)/prev*1000)/10; dif='<div class="'+(pr>prev?'up':'dn')+'">'+(pr>prev?'▲':'▼')+fmt(Math.abs(pr-prev))+' ('+(pct>0?'+':'')+pct+'%)</div>'; }
      else if(prev!=null && pr===prev) dif='<div class="same">＝</div>';
      h+='<td class="r"><b>'+fmt(pr)+'</b>'+dif+'<div class="sub">수량 '+fmt(cell.qty)+(has2&&cell.price2!=null&&cell.price2>0?' · '+fmt(cell.price2):'')+'</div></td>';
      if(pr>0){ vals.push(pr); lastPrev=last; last=pr; } prev=pr;
    });
    var mn=vals.length?Math.min.apply(null,vals):0, mx=vals.length?Math.max.apply(null,vals):0;
    var chg = (last!=null && lastPrev!=null && lastPrev>0) ? (last-lastPrev) : null;
    h+='<td class="r">'+(vals.length?fmt(mn):'')+'</td><td class="r">'+(vals.length?fmt(mx):'')+'</td>'
      +'<td class="r">'+(chg==null?'<span class="same">—</span>':(chg===0?'<span class="same">＝</span>':'<span class="'+(chg>0?'up':'dn')+'">'+(chg>0?'▲':'▼')+fmt(Math.abs(chg))+' ('+(chg>0?'+':'')+(Math.round(chg/lastPrev*1000)/10)+'%)</span>'))+'</td></tr>';
  });
  h+='<tr class="tot"><td class="nm">합계(첫째 묶음) · 품목 수</td>';
  c.qs.forEach(function(q){ h+='<td class="r">'+fmt(q.supplyAmt)+'<div class="sub">'+q.cnt+'종</div></td>'; });
  h+='<td></td><td></td><td></td></tr></tbody></table></div></div>';
  w.hidden=false; w.innerHTML=h;
}
function cmpExcel(){
  var c=_cmp; if(!c || typeof XLSX==='undefined'){ _alertBox('엑셀 모듈이 없습니다.',{icon:'⚠️'}); return; }
  var head=['품명','규격']; c.qs.forEach(function(q){ head.push(q.docNo+' ('+d10(q.quoteDt)+') 단가'); head.push('수량'); }); head.push('최저','최고');
  var aoa=[head];
  c.ps.forEach(function(p){ var row=[p.prodNm, p.spec], vals=[]; c.qs.forEach(function(q){ var cell=p.cells[String(q.seq)]; row.push(cell?cell.price:''); row.push(cell?cell.qty:''); if(cell&&cell.price>0) vals.push(cell.price); }); row.push(vals.length?Math.min.apply(null,vals):''); row.push(vals.length?Math.max.apply(null,vals):''); aoa.push(row); });
  var tot=['합계','']; c.qs.forEach(function(q){ tot.push(q.supplyAmt); tot.push(q.cnt+'종'); }); aoa.push(tot);
  var ws=XLSX.utils.aoa_to_sheet(aoa), wb=XLSX.utils.book_new(); XLSX.utils.book_append_sheet(wb, ws, '견적비교');
  XLSX.writeFile(wb, '견적비교_'+new Date().toISOString().slice(0,10).replace(/-/g,'')+'.xlsx');
}

/* 담당자 목록(datalist) — 쌓인 이름 (2026-09-17) */
post('/mangr/quoteNames.do','').then(function(r){ return r.json(); }).then(function(j){ document.getElementById('mgrList').innerHTML=((j&&j.mgr)||[]).map(function(v){ return '<option value="'+esc(v)+'">'; }).join(''); }).catch(function(){});
/* 시작 — 올해 1월 1일 ~ 오늘 */
(function(){
  var t=new Date();
  function ymd(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
  document.getElementById('fr').value=t.getFullYear()+'-01-01'; document.getElementById('to').value=ymd(t);
  load();
})();
window.konetShown=function(){ if(!_pv.length) load(); };
</script>
</body>
</html>
