<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>정산서 누락 조회</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창(_alertBox·_toast) --%>
<script src="${pageContext.request.contextPath}/assets/vendor/xlsx-js-style/xlsx.bundle.js"></script>   <%-- 엑셀(색·병합) --%>
<!--
  정산서 누락 조회 (2026-11-24 신설 — 사용자 「발주현황표 대비 정산서 누락 조회화면 구성해줘」) — 매출 관리 ▸ 정산서 누락 조회. 셸 iframe(logiFrame).
  자료 /mangr/settleGapList.do → selectSettleGap — 발주현황표와 정산서를 납기일자·물류센터·품목으로 맞춰 «짝이 안 맞는 줄»만.
    · 정산서만 있음(S) — 월별 출고현황의 「(정산서·발주없음)」 이 되는 줄. 원인 = 발주현황표 미업로드(DAY) · 상품코드 다름(CODE) · 발주현황표에 없는 발주(ITEM)
    · 발주현황표만 있음(O) — 그날 정산서는 왔는데 이 발주 줄의 짝이 정산서에 없다. 원인 = 상품코드 다름 · 정산서에 없는 발주(ITEM)
    · 수량 다름(Q) — 2026-11-24 「같은 방식으로」 : 짝은 맞는데 그날 그 센터 그 품목(주코드) 발주수량 합 ≠ 정산수량 합. 모든 탭 끝 세 칸 = 발주수량 · 정산수량 · 차이(정산 − 발주, + 파랑 · − 빨강)
    ★원인 이름 (2026-11-24 사용자 「발주현황표 없는 날과 품목 없음이 차이가 없는데」 → 「이름 바꾸는 걸로」) — 줄 하나로는 둘 다 「짝이 발주현황표에 없다」라 같아 보인다. 다른 것은 «고치는 길» :
      발주현황표 없는 날 → 「발주현황표 미업로드」(그날 그 센터를 우리가 안 올림 — 올리면 풀린다) · 품목 없음 → 「발주현황표에 없는 발주」(올렸는데 삼성 자료에 그 발주가 없다).
      ITEM 은 탭마다 뜻이 반대라 이름도 갈린다(발주현황표만 탭 = 「정산서에 없는 발주」) — rsNm(reason, 탭). 서버 코드값(DAY·ITEM)은 그대로.
    · 정산서 안 온 날(N) — 그날 그 센터 정산서가 아예 없다(아직 안 왔거나 안 올림)
  ★「상품코드 다름」 = 같은 삼성 품목코드인데 두 자료가 우리 상품코드를 다르게 저장한 것(매칭코드 등록 시점 차이) — 실측 올해 정산서만 있음 571줄 중 407줄.
  ★[2026-11-24 사용자 「주코드 매칭한 것은 제외된 것 맞나요」 → 「1·2번 같이」] 거래처 매칭코드(TBL_EXT_ITEM_MST)로 묶인 하위 코드는 같은 품목으로 보고 짝을 맞춘다(서버 조각 extMainMap) —
    그 407줄이 거의 전부 이것이라 「상품코드 다름」은 0 이 됐다. 이제 남는 것은 매칭코드에 묶이지 않은 다른 코드뿐. 월별 출고현황의 짝 찾기도 같은 기준이다.
  ★재고 수량은 이 표와 상관없이 맞다 — 정산서 수량으로 이미 빠져 있다. 이 화면은 «어느 점포 것인지 못 붙은 것»과 «정산서가 빠진 것»을 찾는 곳.
-->
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; height:100%; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:12px 11px 12px; height:100vh; display:flex; flex-direction:column; }
  .wrap > *{ flex:0 0 auto; }
  h2{ margin:0 0 8px; font-size:20px; }
  .bar{ display:flex; gap:7px; align-items:center; flex-wrap:wrap; margin-bottom:8px; }
  .bar input[type=text], .bar input[type=date], .bar select{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; background:#fff; }
  .bar .lab{ font-size:13px; color:#37475a; font-weight:700; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 13px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; white-space:nowrap; }
  .btn:hover{ border-color:var(--teal); }
  .btn.sm{ height:30px; padding:0 10px; font-size:12.5px; }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .dim{ color:#8a97a4; }
  .cnt{ margin-left:auto; color:#37475a; font-size:13px; font-weight:700; background:#eef4f2; border:1px solid #cfe0da; border-radius:14px; padding:5px 12px; white-space:nowrap; }
  .sumbox{ display:grid; grid-template-columns:repeat(4, minmax(0,1fr)); gap:8px; margin-bottom:8px; }
  .sumbox.n3{ grid-template-columns:repeat(3, minmax(0,1fr)); }   /* 상품코드 다름 칸이 없을 때(0건) — 2026-11-24 수량 다름 칸이 생긴 뒤로는 안 쓴다 */
  .sumbox.n5{ grid-template-columns:repeat(5, minmax(0,1fr)); }   /* 상품코드 다름 칸까지 다섯 칸 (2026-11-24) */
  .kpi{ background:#fff; border:1px solid var(--bd); border-radius:10px; padding:8px 12px; cursor:pointer; }
  .kpi.on{ border-color:var(--teal); box-shadow:0 0 0 2px rgba(19,122,108,.15); }
  .kpi .k{ font-size:12.5px; color:#5b6b7a; font-weight:700; }
  .kpi .v{ font-size:19px; font-weight:800; margin-top:2px; font-variant-numeric:tabular-nums; }
  .kpi .s{ font-size:12px; color:#8a97a4; margin-top:2px; }
  .kpi.s1 .v{ color:#b03a2e; } .kpi.s2 .v{ color:#b0560f; } .kpi.s3 .v{ color:#1d6fb8; }
  .tabs{ display:flex; gap:4px; align-items:center; margin-bottom:6px; flex-wrap:wrap; }
  .tabs .t{ height:32px; padding:0 14px; border:1px solid var(--bd); background:#fff; border-radius:16px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; }
  .tabs .t.on{ background:var(--teal); border-color:var(--teal); color:#fff; }
  .help{ font-size:12.5px; color:#5b6b7a; margin:0 0 6px; line-height:1.6; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; overflow:auto; flex:1 1 auto !important; min-height:150px; }
  table.g{ border-collapse:collapse; width:100%; font-size:13px; }
  table.g thead{ position:sticky; top:0; z-index:2; }
  table.g th{ background:#d9edf7; color:#1f2a37; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3; padding:6px 6px; text-align:center; white-space:nowrap; }
  table.g td{ border:1px solid #c9d3dc; padding:5px 7px; text-align:right; font-variant-numeric:tabular-nums; white-space:nowrap; }
  table.g td.l{ text-align:left; white-space:normal; word-break:break-all; }
  table.g td.c{ text-align:center; }
  table.g tbody tr:hover{ background:#eef6f4; }
  table.g tr.tot td{ position:sticky; bottom:0; background:#fcf8e3; font-weight:800; z-index:1; box-shadow:inset 0 1px 0 #9fb6c3; }
  .rs{ display:inline-block; padding:1px 8px; border-radius:9px; font-size:12px; font-weight:800; white-space:nowrap; }
  .rs.DAY{ background:#fdecea; color:#b03a2e; } .rs.CODE{ background:#fff1dc; color:#a3570a; } .rs.ITEM{ background:#eceff1; color:#4a5866; } .rs.NOSETTLE{ background:#e3eefb; color:#1b4f86; } .rs.QTY{ background:#fff1dc; color:#a3570a; }
  td.dq.up{ color:#1b6fb0; font-weight:700; } td.dq.dn{ color:#c0392b; font-weight:700; }   /* 차이 = 정산 − 발주 : + 더 나감(파랑) · − 덜 나감(빨강) (2026-11-24) */
  .cd{ font-family:Consolas,monospace; font-size:12.5px; }
  .cd.diff{ color:#a3570a; font-weight:700; }
  .empty{ text-align:center; color:#8a97a4; padding:26px 10px; }
  /* 조회 진행바 (2026-11-24 사용자 「실행 시 진행바 해줘」) — 물류관리 다른 화면(월별 출고현황·매출내역)의 .qprog 와 같은 모양. 올해 전체는 2~3초 걸린다 */
  .qwrap{ padding:22px 18px 16px; }
  .qprog{ height:4px; background:#e8efed; border-radius:2px; overflow:hidden; max-width:520px; margin:0 auto; }
  .qprog > i{ display:block; height:100%; width:34%; border-radius:2px; background:linear-gradient(90deg,#0f6b5f,#3fbfae); animation:qslide 1.05s infinite ease-in-out; }
  @keyframes qslide{ 0%{ margin-left:-34%; } 100%{ margin-left:100%; } }
  .qmsg{ padding:10px 2px 0; color:#5a6b7a; font-size:12.5px; text-align:center; }
  .sumbox.busy, #tabs.busy{ opacity:.45; pointer-events:none; transition:opacity .15s; }
  /* 윗줄을 누르면 아래에 원본 줄 (2026-12-15 사용자 「이내용을 상단 클릭하면 하단에 보여주게」) — 그 납기일자 × 물류센터 × 품목의 발주현황표 줄 · 정산서 줄(납품·반품) */
  table.g tbody tr[data-i]{ cursor:pointer; }
  table.g tbody tr.sel td{ background:#fff6d8; }
  /* 가름 막대 (2026-12-15 사용자 「표시 막대로 조정할수있게」) — 끌면 아래 칸 높이 · 두 번 누르면 처음 크기 · 높이는 이 브라우저에 기억(konet.settleGap.dtH). 출고 일마감 화면의 막대와 같은 모양 */
  .split{ flex:0 0 auto; height:14px; margin:2px 0 -6px; cursor:row-resize; display:flex; align-items:center; justify-content:center; touch-action:none; user-select:none; }
  .split i{ display:block; width:64px; height:4px; border-radius:2px; background:#b9c6d2; }
  .split:hover i, .split.drag i{ background:var(--teal); width:110px; }
  .dt{ flex:0 0 auto; max-height:44vh; overflow:auto; margin-top:8px; background:#fff; border:1px solid var(--bd); border-radius:10px; padding:8px 10px 10px; }
  .dt .dth{ display:flex; align-items:center; gap:8px; margin-bottom:6px; font-size:13.5px; font-weight:800; }
  .dt .dth .x{ margin-left:auto; }
  .dt .two{ display:flex; gap:10px; align-items:flex-start; flex-wrap:wrap; }
  .dt .two > div{ flex:1 1 420px; min-width:0; }
  .dt .two > div.dsm{ flex:1.5 1 560px; }
  .dt .cap{ font-size:12.5px; font-weight:800; color:#37475a; margin:0 0 4px; }
  .dt .cap span{ font-weight:400; color:#5b6b7a; }
  .dt table.g thead{ position:static; }
  .dt table.g tr.tot td{ position:static; }
  .dt tr.ret td{ color:#c0392b; }
  .dt .tg{ display:inline-block; padding:0 7px; border-radius:8px; font-size:12px; font-weight:800; background:#eceff1; color:#4a5866; }
  .dt .tg.ret{ background:#fdecea; color:#b03a2e; }
  .dt .est{ color:#9aa7b3; }
  .dt .note{ font-size:12.5px; color:#37475a; margin-top:7px; }
  @media (max-width:900px){ .sumbox, .sumbox.n3, .sumbox.n5{ grid-template-columns:repeat(2, minmax(0,1fr)); } }
</style>
<%-- 날짜 칸 숫자 8자리 이어 치기 (2026-12-08) — 우리 달력(ui-datenav.js)을 안 싣는 화면이라 이 파일이 맡는다 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-date8.js?v=20261208"></script>
</head>
<body data-comp="<c:out value='${sessionScope.s_comp_nm}'/>">
<div class="wrap">
  <h2>정산서 누락 조회 <span class="dim" style="font-size:13px;font-weight:400">— 발주현황표와 정산서를 납기일자 · 물류센터 · 품목으로 맞춰 짝이 안 맞는 줄만 봅니다</span></h2>
  <div class="bar">
    <span class="lab">납기일자</span>
    <input type="date" id="frDt"> <span class="dim">~</span> <input type="date" id="toDt">
    <button class="btn sm" onclick="setRange('m0')">이번 달</button>
    <button class="btn sm" onclick="setRange('m1')">지난 달</button>
    <button class="btn sm" onclick="setRange('y0')">올해</button>
    <span class="lab" style="margin-left:6px">물류센터</span>
    <select id="dc" onchange="render()"><option value="">전체</option></select>
    <span class="lab">원인</span>
    <select id="rs" onchange="render()"><option value="">전체</option><option value="DAY">발주현황표 미업로드</option><option value="CODE">상품코드 다름</option><option value="ITEM">발주현황표에 없는 발주</option></select>
    <input type="text" id="q" placeholder="품목코드 · 품목명 · 발주번호 · 사업장" style="width:210px" oninput="render()">
    <button class="btn btn-teal" id="btnLoad" onclick="load()">리스트조회</button>
    <button class="btn" onclick="excel()">📥 엑셀 다운로드</button>
    <span class="cnt" id="cnt">—</span>
  </div>
  <div class="sumbox" id="sumbox"></div>
  <div class="tabs" id="tabs">
    <button class="t on" data-v="S" onclick="tabGo('S')">정산서만 있음</button>
    <button class="t" data-v="O" onclick="tabGo('O')">발주현황표만 있음 (정산서 누락)</button>
    <button class="t" data-v="Q" onclick="tabGo('Q')">수량 다름 (발주 ≠ 정산)</button>   <%-- 2026-11-24 「같은 방식으로」 — 월별 출고현황 「정산 n」 을 줄로 --%>
    <button class="t" data-v="N" onclick="tabGo('N')">정산서 안 온 날</button>
  </div>
  <div class="help" id="help"></div>
  <div class="card"><table class="g"><thead id="head"></thead><tbody id="body"><tr><td class="empty">불러오는 중…</td></tr></tbody></table></div>
  <div class="split" id="split" style="display:none" title="끌어서 아래 칸 크기를 조절 · 두 번 누르면 처음 크기"><i></i></div>
  <div class="dt" id="dt" style="display:none"></div>
</div>

<script>
var CTX='${pageContext.request.contextPath}';
var ROWS=[], VIEW='S', _loadSeq=0, _shownAt=0;
var RS_NM={ DAY:'발주현황표 미업로드', CODE:'상품코드 다름', ITEM:'발주현황표에 없는 발주', NOSETTLE:'정산서 안 옴', QTY:'수량 다름' };
/* ITEM 은 탭마다 뜻이 반대 — 정산서만 탭 = 발주현황표에 없는 발주 · 발주현황표만 탭 = 정산서에 없는 발주 (2026-11-24) */
function rsNm(reason, gb){ return (reason==='ITEM' && gb==='O') ? '정산서에 없는 발주' : (RS_NM[reason]||reason); }
var HELP={
  S:'정산서에는 있는데 같은 날 발주현황표에서 짝을 못 찾은 줄입니다 — 정산서엔 점포 이름이 없어 이 줄은 <b>어느 점포 것인지 모릅니다</b>(월별 출고현황의 「(정산서·발주없음)」). '
   +'<span class="rs DAY">발주현황표 미업로드</span> 그날 그 센터 발주현황표를 <b>안 올린</b> 것 — 올리면 그날 줄이 한 번에 풀립니다 · '
   +'<span class="rs CODE">상품코드 다름</span> 같은 삼성 품목코드인데 두 자료의 우리 상품코드가 다르고 매칭코드로도 묶여 있지 않습니다 — 거래처 매칭코드에 묶으면 짝이 맞습니다 · '
   +'<span class="rs ITEM">발주현황표에 없는 발주</span> 그날 발주현황표는 올렸는데 <b>삼성 자료에 이 발주가 없습니다</b>(마감 뒤 추가 발주·대체 출고 등) — 그 발주가 실린 발주현황표를 받아야 풀립니다. 재고 수량은 이미 맞게 빠져 있습니다. <span class="dim">※ 매칭코드로 묶인 하위 코드(예 1000455370 → 9904013345)는 같은 품목으로 보고 짝을 맞춥니다.</span>',
  O:'그날 그 센터 정산서는 왔는데, 이 발주 줄의 짝이 정산서에 없습니다 — <b>정산서가 빠진 줄</b>입니다. '
   +'<span class="rs CODE">상품코드 다름</span> 정산서엔 같은 삼성 품목이 다른 상품코드로 들어와 있습니다(옆 칸 코드) · '
   +'<span class="rs ITEM">정산서에 없는 발주</span> 정산서에 그 발주 품목이 없습니다 — 실제로 안 나갔거나(결품·취소) 정산서가 덜 왔을 수 있습니다.',
  Q:'발주현황표와 정산서가 <b>짝은 맞는데 수량이 다른</b> 품목입니다(그날 · 그 센터 · 그 품목 합계로 비교) — 납기현황표·월별 출고현황의 「정산 n」 을 줄로 본 것입니다. '
   +'<b>차이 = 정산 − 발주</b> : <span style="color:#c0392b;font-weight:700">−</span> 덜 나감(결품·부분 출고) · <span style="color:#1b6fb0;font-weight:700">+</span> 더 나감. 발주수량은 발주현황표의 「수량」(라벨수량 아님)이고, 재고는 정산서 수량으로 셉니다.',
  N:'발주현황표는 있는데 <b>그날 그 센터 정산서가 아직 한 줄도 없는</b> 날입니다 — 정산서가 아직 안 왔거나 올리지 않았습니다. 정산서를 올리면 이 목록에서 빠집니다.'
};
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmtq(v){ return (Math.round(n(v)*100)/100).toLocaleString(); }
function d10(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length>=8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : ''; }
function gv(id){ return (document.getElementById(id)||{}).value||''; }
function ymd(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
function dcLbl(r){ return r.dcNm || r.dcCd || '(센터 없음)'; }

function setRange(k){
  var t=new Date(), f, e;
  if(k==='m1'){ f=new Date(t.getFullYear(), t.getMonth()-1, 1); e=new Date(t.getFullYear(), t.getMonth(), 0); }
  else if(k==='y0'){ f=new Date(t.getFullYear(), 0, 1); e=t; }
  else { f=new Date(t.getFullYear(), t.getMonth(), 1); e=t; }
  document.getElementById('frDt').value=ymd(f); document.getElementById('toDt').value=ymd(e);
  load();
}
var _busyT=null;
/* 조회 중 표시 — 표 자리에 흐르는 진행바 + 걸린 초 · 요약 칸·탭은 흐리게 · [리스트조회]는 잠근다 (2026-11-24) */
function busy(on, my){
  var b=document.getElementById('btnLoad'), sb=document.getElementById('sumbox'), tb=document.getElementById('tabs');
  if(_busyT){ clearInterval(_busyT); _busyT=null; }
  if(b){ b.disabled=!!on; b.style.opacity=on?'.6':''; }
  if(sb) sb.classList.toggle('busy', !!on); if(tb) tb.classList.toggle('busy', !!on);
  if(!on) return;
  var t0=Date.now(), n=(document.getElementById('head').rows[0]||{cells:[]}).cells.length||9;
  var msg=function(){ return '발주현황표와 정산서를 맞춰 보는 중… ('+d10(gv('frDt').replace(/-/g,''))+' ~ '+d10(gv('toDt').replace(/-/g,''))+')'+(Date.now()-t0>=1000?' · '+Math.floor((Date.now()-t0)/1000)+'초':''); };
  document.getElementById('body').innerHTML='<tr><td colspan="'+n+'"><div class="qwrap"><div class="qprog"><i></i></div><div class="qmsg" id="qmsg">'+esc(msg())+'</div></div></td></tr>';
  _busyT=setInterval(function(){ if(my!==_loadSeq){ clearInterval(_busyT); _busyT=null; return; } var m=document.getElementById('qmsg'); if(m) m.textContent=msg(); }, 500);
}
function load(){
  var my=++_loadSeq;   /* 늦게 온 옛 응답이 새 목록을 덮지 않게 */
  document.getElementById('cnt').textContent='조회 중…';
  busy(true, my);
  fetch(CTX+'/mangr/settleGapList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin',
      body:'frDt='+encodeURIComponent(gv('frDt'))+'&toDt='+encodeURIComponent(gv('toDt')) })
    .then(function(r){ return r.json(); })
    .then(function(j){
      if(my!==_loadSeq) return;
      busy(false);
      if(!j || j.result!=='OK'){ ROWS=[]; render(); _alertBox((j&&j.login==='N')?'로그인이 끊겼습니다. 다시 로그인해 주세요.':'목록을 불러오지 못했습니다.',{icon:'⚠️'}); return; }
      if(j.frDt) document.getElementById('frDt').value=d10(j.frDt);
      if(j.toDt) document.getElementById('toDt').value=d10(j.toDt);
      ROWS=j.data||[]; dcFill(); render();
    })
    .catch(function(e){ if(my!==_loadSeq) return; busy(false); ROWS=[]; render(); _alertBox('조회 오류 — '+esc(e.message),{icon:'⚠️'}); });
}
function dcFill(){
  var s=document.getElementById('dc'), cur=s.value, seen={}, l=[];
  ROWS.forEach(function(r){ var k=r.dcCd||''; if(seen[k]) return; seen[k]=1; l.push({cd:k, nm:dcLbl(r)}); });
  l.sort(function(a,b){ return String(a.cd).localeCompare(String(b.cd)); });
  s.innerHTML='<option value="">전체</option>'+l.map(function(o){ return '<option value="'+esc(o.cd)+'">'+esc(o.nm)+'</option>'; }).join('');
  if(cur && seen[cur]) s.value=cur;
}
/* 거르기 — 표·요약·엑셀이 모두 이 함수를 쓴다 */
function picked(gb){
  var dc=gv('dc'), rs=gv('rs'), q=gv('q').trim().toLowerCase();
  return ROWS.filter(function(r){
    if(gb && r.gb!==gb) return false;
    if(dc && (r.dcCd||'')!==dc) return false;
    if(rs && r.gb!=='N' && r.gb!=='Q' && r.reason!==rs) return false;
    if(q && [r.itemCd,r.prodCd,r.otherProdCd,r.itemNm,r.ordNo,r.bizNm].join(' ').toLowerCase().indexOf(q)<0) return false;
    return true;
  });
}
function tabGo(v){ VIEW=v; Array.prototype.forEach.call(document.querySelectorAll('#tabs .t'), function(b){ b.classList.toggle('on', b.getAttribute('data-v')===v); }); render(); }
function sum(a,k){ return a.reduce(function(t,r){ return t+n(r[k]); },0); }
/* 발주수량 · 정산수량 · 차이(정산 − 발주) 세 칸 (2026-11-24 「수량 다름 탭 + 두 수량 칸」). 옛 서버(ordQty 없음)면 수량 칸 하나로 돌아간다 */
function q3(r){ var o=n(r.ordQty), s0=n(r.setQty), d=Math.round((s0-o)*100)/100; return '<td>'+fmtq(o)+'</td><td>'+fmtq(s0)+'</td><td class="dq'+(d>0?' up':(d<0?' dn':''))+'">'+(d>0?'+':'')+fmtq(d)+'</td>'; }
function q3sum(list){ var o=sum(list,'ordQty'), s0=sum(list,'setQty'), d=Math.round((s0-o)*100)/100; return '<td>'+fmtq(o)+'</td><td>'+fmtq(s0)+'</td><td class="dq'+(d>0?' up':(d<0?' dn':''))+'">'+(d>0?'+':'')+fmtq(d)+'</td>'; }
var Q3H='<th style="width:78px">발주수량</th><th style="width:78px">정산수량</th><th style="width:70px">차이</th>';
function render(){ render0(); dtSync(); }
function render0(){
  var oi=document.querySelector('#rs option[value="ITEM"]'); if(oi) oi.textContent=rsNm('ITEM', VIEW);   /* 탭마다 이름이 다르다(2026-11-24) */
  var S=picked('S'), O=picked('O'), N=picked('N'), Q=picked('Q');
  var cS=function(r){ return S.filter(function(x){ return x.reason===r; }).length; }, cO=function(r){ return O.filter(function(x){ return x.reason===r; }).length; };
  var kp=function(cls,v,k,val,s){ return '<div class="kpi '+cls+(VIEW===v?' on':'')+'" onclick="tabGo(\''+v+'\')"><div class="k">'+k+'</div><div class="v">'+val+'</div><div class="s">'+s+'</div></div>'; };
  document.getElementById('sumbox').innerHTML=
      kp('s1','S','정산서만 있음 (점포를 못 붙임)', S.length.toLocaleString()+'줄', '수량 '+fmtq(sum(S,'qty'))+' · 미업로드 '+cS('DAY')+' · 코드 다름 '+cS('CODE')+' · 발주현황표에 없는 발주 '+cS('ITEM'))
    + kp('s2','O','발주현황표만 있음 (정산서 누락)', O.length.toLocaleString()+'줄', '수량 '+fmtq(sum(O,'qty'))+' · 코드 다름 '+cO('CODE')+' · 정산서에 없는 발주 '+cO('ITEM'))
    + kp('','Q','수량 다름 (발주 ≠ 정산)', Q.length.toLocaleString()+'줄', '발주 '+fmtq(sum(Q,'ordQty'))+' · 정산 '+fmtq(sum(Q,'setQty'))+' · 덜 나감 '+Q.filter(function(r){ return n(r.setQty)<n(r.ordQty); }).length+' · 더 나감 '+Q.filter(function(r){ return n(r.setQty)>n(r.ordQty); }).length)
    + kp('s3','N','정산서 안 온 날', N.length.toLocaleString()+'곳', '발주 '+sum(N,'lineCnt').toLocaleString()+'줄 · 수량 '+fmtq(sum(N,'qty')))
    /* 「상품코드 다름」 칸은 있을 때만 (2026-11-24 사용자 「0건 표시는」) — 주코드 매칭을 같은 품목으로 본 뒤로 늘 0 이라 자리만 차지했다. 0 이면 세 칸이 줄을 채운다 */
    + ((cS('CODE')+cO('CODE')) ? kp('','S','상품코드 다름 (양쪽)', (cS('CODE')+cO('CODE')).toLocaleString()+'건', '같은 삼성 품목인데 매칭코드로 안 묶인 다른 상품코드 — 매칭코드에 묶으면 짝이 맞습니다') : '');
  document.getElementById('sumbox').classList.remove('n3'); document.getElementById('sumbox').classList.toggle('n5', !!(cS('CODE')+cO('CODE')));   /* 기본 네 칸(정산서만·발주현황표만·수량 다름·안 온 날) · 상품코드 다름이 있으면 다섯 (2026-11-24) */
  document.getElementById('cnt').innerHTML=d10(gv('frDt'))+' ~ '+d10(gv('toDt'));
  document.getElementById('help').innerHTML=HELP[VIEW]+' <span style="color:#137a6c;font-weight:700">줄을 누르면 아래에 발주현황표·정산서 원본 줄이 나옵니다.</span>';
  document.getElementById('rs').disabled=(VIEW==='N' || VIEW==='Q');
  var head=document.getElementById('head'), body=document.getElementById('body');
  var list=VIEW==='S'?S:(VIEW==='O'?O:(VIEW==='Q'?Q:N)), h='';
  _list=list;
  if(VIEW==='N'){
    head.innerHTML='<tr><th style="width:110px">납기일자</th><th style="width:110px">물류센터</th><th style="width:100px">발주번호 수</th><th style="width:90px">발주 줄</th>'+Q3H+'<th>안내</th></tr>';
    if(!list.length){ body.innerHTML='<tr><td colspan="8" class="empty">정산서가 안 온 날이 없습니다.</td></tr>'; return; }
    list.forEach(function(r,i){ h+='<tr data-i="'+i+'"><td class="c">'+d10(r.dlvDt)+'</td><td class="c">'+esc(dcLbl(r))+'</td><td>'+n(r.bizCnt).toLocaleString()+'</td><td>'+n(r.lineCnt).toLocaleString()+'</td>'+q3(r)
      +'<td class="l dim">그날 '+esc(dcLbl(r))+' 정산서가 아직 없습니다</td></tr>'; });
    h+='<tr class="tot"><td class="c" colspan="2">합계 '+list.length+'곳</td><td></td><td>'+sum(list,'lineCnt').toLocaleString()+'</td>'+q3sum(list)+'<td></td></tr>';
    body.innerHTML=h; return;
  }
  var mine=VIEW==='S'?'상품코드 (정산서)':(VIEW==='Q'?'상품코드 (주코드)':'상품코드 (발주현황표)'), other=VIEW==='S'?'발주현황표 상품코드':(VIEW==='Q'?'—':'정산서 상품코드');
  var hasBiz=(VIEW==='O' || VIEW==='Q');   /* 사업장 칸 = 발주현황표 쪽이 있는 탭 */
  head.innerHTML='<tr><th style="width:120px">원인</th><th style="width:96px">납기일자</th><th style="width:76px">물류센터</th><th style="width:104px">발주번호</th><th style="width:104px">삼성 품목코드</th>'
    +'<th style="width:110px">'+mine+'</th><th style="width:120px">'+other+'</th><th style="min-width:220px">품목명</th>'+(hasBiz?'<th style="min-width:160px">사업장</th>':'')+Q3H+'</tr>';
  var cols=(hasBiz?9:8)+3;
  if(!list.length){ body.innerHTML='<tr><td colspan="'+cols+'" class="empty">'+(VIEW==='Q'?'수량이 다른 품목이 없습니다.':'짝이 안 맞는 줄이 없습니다.')+'</td></tr>'; return; }
  list.forEach(function(r,i){
    var oth=r.gb==='Q' ? '<span class="dim">—</span>' : r.reason==='CODE' ? '<span class="cd diff" title="같은 삼성 품목('+esc(r.itemCd)+')이 반대쪽에는 이 상품코드로 저장돼 있습니다">'+esc(r.otherProdCd)+'</span>' : (r.reason==='DAY'?'<span class="dim">발주현황표 없음</span>':'<span class="dim">—</span>');
    h+='<tr data-i="'+i+'"><td class="c"><span class="rs '+r.reason+'">'+rsNm(r.reason, r.gb)+'</span></td><td class="c">'+d10(r.dlvDt)+'</td><td class="c">'+esc(dcLbl(r))+'</td><td class="c cd">'+esc(r.ordNo||'')+'</td>'
      +'<td class="c cd">'+esc(r.itemCd||'')+'</td><td class="c cd'+(r.reason==='CODE'?' diff':'')+'">'+esc(r.prodCd||'')+'</td><td class="c">'+oth+'</td><td class="l">'+esc(r.itemNm||'')+'</td>'
      +(hasBiz?'<td class="l">'+esc(r.bizNm||'')+(n(r.bizCnt)>1?' <span class="dim">외 '+(n(r.bizCnt)-1)+'곳</span>':'')+'</td>':'')
      +q3(r)+'</tr>';
  });
  h+='<tr class="tot"><td class="c" colspan="'+(cols-3)+'">합계 '+list.length.toLocaleString()+'줄</td>'+q3sum(list)+'</tr>';
  body.innerHTML=h;
}
/* ── 윗줄 클릭 → 아래 원본 줄 (2026-12-15 「상단 클릭하면 하단에 보여주게」) ──
     /mangr/settleGapDetail.do(dlvDt · dcCd · prodCd · itemCd) → 발주현황표 줄(PO : 수량 qty1 · 라벨수량 qty2) + 정산서 줄(SM : 발주량 qty1 · 입고량 qty2 · 정산수량 qty3 · 단가 · 금액 amt · 정산금액 amt2 · 납품유형 X=반품).
     정산서는 «정산 전»이면 정산수량·정산금액이 0 이라 입고량·금액을 흐리게 대신 보여 준다(정산실적 화면과 같은 규칙). 거르기·탭이 바뀌어 그 줄이 표에서 사라지면 닫는다. */
var _list=[], _dtSeq=0, _selKey='';
function rowKey(r){ return [r.gb, r.dlvDt, r.dcCd, r.ordNo, r.itemCd, r.prodCd].join('|'); }
function dtClose(){ _dtSeq++; _selKey=''; var d=document.getElementById('dt'); if(d){ d.style.display='none'; d.innerHTML=''; } var sp=document.getElementById('split'); if(sp) sp.style.display='none';
  Array.prototype.forEach.call(document.querySelectorAll('#body tr.sel'), function(t){ t.classList.remove('sel'); }); }
function dtSync(){
  if(!_selKey) return;
  var hit=-1; _list.forEach(function(r,i){ if(hit<0 && rowKey(r)===_selKey) hit=i; });
  if(hit<0){ dtClose(); return; }
  var tr=document.querySelector('#body tr[data-i="'+hit+'"]'); if(tr) tr.classList.add('sel');
}
function dtOpen(i){
  var r=_list[i]; if(!r) return;
  if(_selKey===rowKey(r)){ dtClose(); return; }   /* 같은 줄을 다시 누르면 닫는다 */
  _selKey=rowKey(r);
  Array.prototype.forEach.call(document.querySelectorAll('#body tr.sel'), function(t){ t.classList.remove('sel'); });
  var tr=document.querySelector('#body tr[data-i="'+i+'"]'); if(tr) tr.classList.add('sel');
  var my=++_dtSeq, d=document.getElementById('dt');
  var ttl='🔎 '+d10(r.dlvDt)+' · '+esc(dcLbl(r))+(r.itemCd||r.prodCd ? ' · <span class="cd">'+esc(r.itemCd||r.prodCd)+'</span> '+esc(r.itemNm||'') : ' · 그날 발주 줄 전체');
  var head='<div class="dth"><span>'+ttl+'</span><button class="btn sm x" onclick="dtClose()">✕ 닫기</button></div>';
  d.style.display=''; document.getElementById('split').style.display=''; splitApply(splitSaved()); d.innerHTML=head+'<div class="qwrap"><div class="qprog"><i></i></div><div class="qmsg">원본 줄을 불러오는 중…</div></div>';
  fetch(CTX+'/mangr/settleGapDetail.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin',
      body:'dlvDt='+encodeURIComponent(r.dlvDt||'')+'&dcCd='+encodeURIComponent(r.dcCd||'')+'&prodCd='+encodeURIComponent(r.gb==='N'?'':(r.prodCd||''))+'&itemCd='+encodeURIComponent(r.gb==='N'?'':(r.itemCd||'')) })
    .then(function(x){ return x.json(); })
    .then(function(j){
      if(my!==_dtSeq) return;
      if(!j || j.result!=='OK'){ d.innerHTML=head+'<div class="empty">'+esc((j&&j.login==='N')?'로그인이 끊겼습니다. 다시 로그인해 주세요.':((j&&j.msg)||'원본 줄을 불러오지 못했습니다.'))+'</div>'; return; }
      d.innerHTML=head+dtHtml(r, j.data||[]);
    })
    .catch(function(e){ if(my!==_dtSeq) return; d.innerHTML=head+'<div class="empty">원본 줄을 불러오지 못했습니다 — '+esc(e.message)+'</div>'; });
}
/* 가름 막대 — 아래 칸 높이(px). 0 = 처음 크기(내용만큼 · 최대 44vh). 위 목록이 150px 아래로 눌리지 않게 막는다 */
var SPLIT_KEY='konet.settleGap.dtH';
function splitSaved(){ try{ return parseInt(localStorage.getItem(SPLIT_KEY)||'0',10)||0; }catch(e){ return 0; } }
function splitMax(){ var w=document.querySelector('.wrap'), c=document.querySelector('.card'), d=document.getElementById('dt'); if(!w||!c||!d) return 600;
  return Math.max(120, c.offsetHeight + d.offsetHeight - 150); }
function splitApply(h){
  var d=document.getElementById('dt'); if(!d) return 0;
  if(!h){ d.style.height=''; d.style.maxHeight=''; return 0; }
  h=Math.max(90, Math.min(Math.round(h), splitMax()));
  d.style.maxHeight='none'; d.style.height=h+'px'; return h;
}
function splitSet(h){ var v=splitApply(h); try{ if(v) localStorage.setItem(SPLIT_KEY, String(v)); else localStorage.removeItem(SPLIT_KEY); }catch(e){} }
(function(){
  var bar=document.getElementById('split'), y0=0, h0=0, on=false; if(!bar) return;
  bar.addEventListener('pointerdown', function(e){ on=true; y0=e.clientY; h0=document.getElementById('dt').offsetHeight; bar.classList.add('drag'); try{ bar.setPointerCapture(e.pointerId); }catch(x){} e.preventDefault(); });
  bar.addEventListener('pointermove', function(e){ if(on) splitApply(h0-(e.clientY-y0)); });   /* 위로 끌면 아래 칸이 커진다 */
  var end=function(){ if(!on) return; on=false; bar.classList.remove('drag'); splitSet(document.getElementById('dt').offsetHeight); };
  bar.addEventListener('pointerup', end); bar.addEventListener('pointercancel', end);
  bar.addEventListener('dblclick', function(){ splitSet(0); });
})();
function dtHtml(r, rows){
  var po=rows.filter(function(x){ return x.src==='PO'; }), sm=rows.filter(function(x){ return x.src==='SM'; });
  var many={}; rows.forEach(function(x){ many[x.itemCd]=1; }); var showNm=Object.keys(many).length>1;   /* 품목이 여럿일 때만 품목명 칸 */
  var h='<div class="two"><div class="dpo"><div class="cap">📋 발주현황표 '+po.length.toLocaleString()+'줄 <span>— 수량 '+fmtq(sum(po,'qty1'))+' · 라벨수량 '+fmtq(sum(po,'qty2'))+'</span></div>';
  h+='<table class="g"><thead><tr><th>출고일자</th><th>납기일자</th><th>사업장</th><th>삼성 품목코드</th><th>상품코드</th>'+(showNm?'<th>품목명</th>':'')+'<th>단위</th><th>수량</th><th>라벨수량</th></tr></thead><tbody>';
  if(!po.length) h+='<tr><td colspan="'+(showNm?9:8)+'" class="empty">발주현황표에 이 품목 줄이 없습니다.</td></tr>';
  po.forEach(function(x){ h+='<tr><td class="c">'+d10(x.outDt)+'</td><td class="c">'+d10(x.dlvDt)+'</td><td class="l">'+esc(x.bizNm)+'</td><td class="c cd">'+esc(x.itemCd)+'</td><td class="c cd">'+esc(x.prodCd)+'</td>'
    +(showNm?'<td class="l">'+esc(x.itemNm)+'</td>':'')+'<td class="c">'+esc(x.unit)+'</td><td>'+fmtq(x.qty1)+'</td><td>'+fmtq(x.qty2)+'</td></tr>'; });
  if(po.length) h+='<tr class="tot"><td class="c" colspan="'+(showNm?7:6)+'">합계 '+po.length.toLocaleString()+'줄</td><td>'+fmtq(sum(po,'qty1'))+'</td><td>'+fmtq(sum(po,'qty2'))+'</td></tr>';
  h+='</tbody></table></div>';
  var del=sm.filter(function(x){ return x.dlvType!=='X'; }), ret=sm.filter(function(x){ return x.dlvType==='X'; });
  h+='<div class="dsm"><div class="cap">🧾 정산서 '+sm.length.toLocaleString()+'줄 <span>— 납품 '+del.length+'줄 '+fmtq(sum(del,'qty2'))+(ret.length?' · <b style="color:#c0392b">반품 '+ret.length+'줄 '+fmtq(sum(ret,'qty2'))+'</b>':'')+' · 순수량 '+fmtq(sum(sm,'qty2'))+'</span></div>';
  h+='<table class="g"><thead><tr><th>납품일자</th><th>입고일자</th><th>발주번호</th><th>삼성 품목코드</th><th>상품코드</th>'+(showNm?'<th>품목명</th>':'<th>규격</th>')+'<th>단위</th><th>발주량</th><th>입고량</th><th>정산수량</th><th>단가</th><th>정산금액</th><th>납품유형</th></tr></thead><tbody>';
  if(!sm.length) h+='<tr><td colspan="13" class="empty">정산서에 이 품목 줄이 없습니다.</td></tr>';
  var nEst=0, tQ=0, tA=0;
  sm.forEach(function(x){
    var est=(n(x.qty3)===0 && n(x.amt2)===0), sq=est?n(x.qty2):n(x.qty3), sa=est?n(x.amt):n(x.amt2); if(est) nEst++; tQ+=sq; tA+=sa;
    h+='<tr'+(x.dlvType==='X'?' class="ret"':'')+'><td class="c">'+d10(x.dlvDt)+'</td><td class="c">'+d10(x.outDt)+'</td><td class="c cd">'+esc(x.ordNo)+'</td><td class="c cd">'+esc(x.itemCd)+'</td><td class="c cd">'+esc(x.prodCd)+'</td>'
      +'<td class="l">'+esc(showNm?x.itemNm:x.spec)+'</td><td class="c">'+esc(x.unit)+'</td><td>'+fmtq(x.qty1)+'</td><td>'+fmtq(x.qty2)+'</td>'
      +'<td'+(est?' class="est" title="정산서에 정산수량이 아직 없어 입고량으로 대신 보여 줍니다(정산 전)"':'')+'>'+fmtq(sq)+'</td><td>'+Math.round(n(x.price)).toLocaleString()+'</td>'
      +'<td'+(est?' class="est" title="정산금액이 아직 없어 입고금액으로 대신 보여 줍니다(정산 전)"':'')+'>'+Math.round(sa).toLocaleString()+'</td>'
      +'<td class="c"><span class="tg'+(x.dlvType==='X'?' ret':'')+'">'+(x.dlvType==='X'?'반품':'납품')+'</span></td></tr>';
  });
  if(sm.length) h+='<tr class="tot"><td class="c" colspan="7">합계 '+sm.length.toLocaleString()+'줄'+(nEst?' <span class="est" style="font-weight:400">(정산 전 '+nEst+'줄 포함)</span>':'')+'</td><td>'+fmtq(sum(sm,'qty1'))+'</td><td>'+fmtq(sum(sm,'qty2'))+'</td><td>'+fmtq(tQ)+'</td><td></td><td>'+Math.round(tA).toLocaleString()+'</td><td></td></tr>';
  h+='</tbody></table></div></div>';
  if(r.gb==='Q'){ var o=n(r.ordQty), q=n(r.setQty), dq=Math.round((q-o)*100)/100;
    h+='<div class="note">윗줄 계산 : 발주현황표 수량 <b>'+fmtq(o)+'</b> ↔ 정산서 순수량 <b>'+fmtq(q)+'</b>'+(ret.length?' (납품 '+fmtq(sum(del,'qty2'))+' − 반품 '+fmtq(-sum(ret,'qty2'))+')':'')+' → 차이 <b style="color:'+(dq<0?'#c0392b':'#1b6fb0')+'">'+(dq>0?'+':'')+fmtq(dq)+'</b></div>'; }
  return h;
}
/* 엑셀 — 지금 탭·지금 거르기 그대로. 제목·조회기간·하늘색 머리·노란 합계(매입/판매 등록현황과 같은 꾸밈) */
function excel(){
  if(!ROWS.length){ if(window._toast) _toast('먼저 조회하세요.','warning'); return; }
  var X=window.XLSX; if(!X || !X.utils){ _alertBox('엑셀 도구를 불러오지 못했습니다. 새로고침 뒤 다시 눌러 주세요.',{icon:'⚠️'}); return; }
  var list=picked(VIEW), tnm={ S:'정산서만 있음', O:'발주현황표만 있음(정산서 누락)', Q:'수량 다름(발주≠정산)', N:'정산서 안 온 날' }[VIEW], hd, rows;
  var q3x=function(r){ var o=n(r.ordQty), s0=n(r.setQty); return [o, s0, Math.round((s0-o)*100)/100]; };   /* 발주 · 정산 · 차이 (2026-11-24) */
  if(VIEW==='N'){ hd=['납기일자','물류센터','발주번호 수','발주 줄','발주수량','정산수량','차이']; rows=list.map(function(r){ return [d10(r.dlvDt), dcLbl(r), n(r.bizCnt), n(r.lineCnt)].concat(q3x(r)); });
    rows.push(['합계 '+list.length+'곳','','',sum(list,'lineCnt'),sum(list,'ordQty'),sum(list,'setQty'),Math.round((sum(list,'setQty')-sum(list,'ordQty'))*100)/100]); }
  else { var hb=(VIEW==='O'||VIEW==='Q');
         hd=['원인','납기일자','물류센터','발주번호','삼성 품목코드', VIEW==='S'?'상품코드(정산서)':(VIEW==='Q'?'상품코드(주코드)':'상품코드(발주현황표)'), VIEW==='S'?'발주현황표 상품코드':'정산서 상품코드','품목명'].concat(hb?['사업장']:[]).concat(['발주수량','정산수량','차이']);
         rows=list.map(function(r){ return [rsNm(r.reason, r.gb), d10(r.dlvDt), dcLbl(r), r.ordNo||'', r.itemCd||'', r.prodCd||'', r.reason==='CODE'?(r.otherProdCd||''):'', r.itemNm||''].concat(hb?[(r.bizNm||'')+(n(r.bizCnt)>1?' 외 '+(n(r.bizCnt)-1)+'곳':'')]:[]).concat(q3x(r)); });
         var t=new Array(hd.length).fill(''); t[0]='합계 '+list.length+'줄'; t[hd.length-3]=sum(list,'ordQty'); t[hd.length-2]=sum(list,'setQty'); t[hd.length-1]=Math.round((sum(list,'setQty')-sum(list,'ordQty'))*100)/100; rows.push(t); }
  var cond=[gv('dc')?('물류센터 '+document.getElementById('dc').options[document.getElementById('dc').selectedIndex].text):'', (gv('rs')&&VIEW!=='N')?('원인 '+rsNm(gv('rs'), VIEW)):'', gv('q').trim()?('찾기 「'+gv('q').trim()+'」'):''].filter(Boolean);
  var aoa=[['정산서 누락 조회 — '+tnm],[],['납기일자 : '+d10(gv('frDt'))+' ~ '+d10(gv('toDt'))+(cond.length?'   (조건 : '+cond.join(' · ')+')':'')+'   · 출력 '+ymd(new Date())+(document.body.getAttribute('data-comp')?'   · '+document.body.getAttribute('data-comp'):'')],hd].concat(rows);
  var ws=X.utils.aoa_to_sheet(aoa), nC=hd.length;
  ws['!merges']=[{s:{r:0,c:0},e:{r:0,c:nC-1}},{s:{r:2,c:0},e:{r:2,c:nC-1}}];
  ws['!cols']=hd.map(function(h){ return {wch: /품목명/.test(h)?44:(/사업장/.test(h)?30:(/원인/.test(h)?16:13))}; });
  var line={ style:'thin', color:{ rgb:'9AA5B1' } }, B={ top:line, bottom:line, left:line, right:line };
  var put=function(r,c,st){ var a=X.utils.encode_cell({r:r,c:c}); if(!ws[a]) ws[a]={t:'s',v:''}; ws[a].s=st; };
  put(0,0,{ font:{ bold:true, sz:16 }, alignment:{ horizontal:'center' } });
  for(var c=0;c<nC;c++) put(3,c,{ font:{ bold:true }, fill:{ patternType:'solid', fgColor:{ rgb:'DDEBF7' } }, border:B, alignment:{ horizontal:'center' } });
  for(var r=4;r<aoa.length;r++){ var tot=(r===aoa.length-1);
    for(c=0;c<nC;c++){ var v=aoa[r][c], st={ border:B, alignment:{ horizontal: typeof v==='number'?'right':(/품목명|사업장/.test(hd[c])?'left':'center'), wrapText:/품목명|사업장/.test(hd[c]) } };
      if(typeof v==='number') st.numFmt=(Math.round(v)!==v)?'#,##0.##':'#,##0';
      if(tot){ st.font={ bold:true }; st.fill={ patternType:'solid', fgColor:{ rgb:'FFE699' } }; }
      put(r,c,st); } }
  var wb=X.utils.book_new(); X.utils.book_append_sheet(wb, ws, tnm.replace(/[()]/g,'').slice(0,28));
  X.writeFile(wb, '정산서누락조회_'+{S:'정산서만',O:'발주현황표만',Q:'수량다름',N:'정산서안온날'}[VIEW]+'_'+gv('frDt').replace(/-/g,'')+'-'+gv('toDt').replace(/-/g,'')+'.xlsx');
}
/* 다른 화면이 「이 날을 보라」고 넘기면(월별 출고현황 알림 줄 등) — 그 기간으로 연다 (window.parent.konetSettleGapRange = {fr,to,tab}) */
function takeRange(){
  var P=null; try{ P=window.parent; }catch(e){}
  var x=null; try{ x=P && P.konetSettleGapRange; if(x) P.konetSettleGapRange=null; }catch(e){}
  if(!x) return false;
  if(x.fr) document.getElementById('frDt').value=d10(x.fr);
  if(x.to) document.getElementById('toDt').value=d10(x.to);
  if(x.tab) tabGo(x.tab);
  load(); return true;
}
window.konetShown=function(){ if(takeRange()) return; if(Date.now()-_shownAt<3000) return; _shownAt=Date.now(); load(); };
document.getElementById('q').addEventListener('keydown', function(e){ if(e.key==='Escape'){ this.value=''; render(); } });
document.getElementById('body').addEventListener('click', function(e){ var tr=e.target.closest ? e.target.closest('tr[data-i]') : null; if(tr) dtOpen(+tr.getAttribute('data-i')); });
if(!takeRange()) setRange('m0');
</script>
</body>
</html>
