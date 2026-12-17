<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>출고 일마감</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창(_alertBox·_confirmBox·_toast) --%>
<!--
  출고 일마감 (2026-12-14 신설 — 사용자 「출고를 바로 반영하지 말고 해당일자 마감을 통해서 적용(어제까지는 기존대로) · 마감취소 기능도」). 셸 iframe(logiFrame).
  자료 /mangr/dayCloseList.do → selectDayCloseList · 처리 /mangr/dayCloseSave.do → dayCloseAct (act C 마감 · X 마감취소).
    · 시작일(서버 fromDt · 매퍼 조각 dayCloseFrom) 앞 날짜 = 종전대로 바로 재고 반영 — 이 화면에서는 「기존 방식」으로만 보인다(단추 없음).
    · 시작일부터 = [마감]을 눌러야 그 날짜(납기일자 · 판매일자)의 출고가 재고에서 빠진다. [마감취소]를 누르면 다시 재고로 돌아온다.
    · 대상 = 발주현황표 · DC 발주 · 토더 · 대상 · 동원홈푸드 · 판매 등록(직접판매) · 정산서. 한 날짜를 통째로 마감한다(원천별 따로 마감은 없다).
    · 마감한 날에 뒤늦게 올리거나 고친 자료는 종전처럼 바로 반영된다(그 날은 이미 열려 있으므로).
  ★줄을 누르면 아래에 그 날짜 상세가 펼쳐진다 (2026-12-14 사용자 「내용 클릭시 정산서와 차이 내용 보여주고 관련내용 보여주고」) — /mangr/dayCloseDetail.do :
    ① 정산서 차이 = 정산서 누락 조회와 같은 줄(selectSettleGap · 그 날짜만) — 수량 다름 · 발주현황표만 · 정산서만 · 정산서 안 온 센터
    ② 품목별 = 품목마다 원천별 수량(발주현황표·DC·토더·대상·동원·판매 등록·정산서) + 정산 − 발주 + 재고 반영(원장) + 마감 대기. 기본은 「차이 있는 품목만」
    ③ 원천별 탭 = 발주현황표 · DC 발주 · 토더 · 대상 · 동원 · 판매 등록(직접판매) — 그 날 그 원천의 내역(센터·사업장(거래처·전표번호)·품목·수량) (같은 날 「발주현황표 내역 dc발주, 토더, 대상, 동원, 직접판매 구분으로 보여줘요」)
    ★차이 줄(① · ②의 차이 있는 품목)을 누르면 «근거»가 그 줄 밑에 펼쳐진다 (같은 날 「차이나는것은 이런근거로 보여주고」) — /mangr/dayCloseEvid.do :
      발주현황표 원본 줄(센터·사업장·발주번호·수량·올린 때) ↔ 정산서 원본 줄(발주번호·발주량·정산수량·구분(정상/반품)·순수량·올린 때) + 한 줄 풀이(evWhy).
  칸 「재고 반영」 = 지금 원장에 들어가 있는 그 날 출고 순수량 — 마감 전에는 0 이어야 한다. 정산서가 온 센터는 발주현황표 대신 정산서 수량으로 들어가므로 원천 합과 꼭 같지는 않다.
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
  .bar input[type=date]{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; background:#fff; }
  .bar .lab{ font-size:13px; color:#37475a; font-weight:700; }
  .bar .sep{ width:1px; height:22px; background:var(--bd); margin:0 6px; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 13px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; white-space:nowrap; }
  .btn:hover{ border-color:var(--teal); }
  .btn:disabled{ opacity:.5; cursor:default; }
  .btn.sm{ height:30px; padding:0 10px; font-size:12.5px; }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .btn-red{ background:#fff; color:var(--red); border-color:#e3b3ad; }
  .btn-red:hover{ border-color:var(--red); }
  .dim{ color:#5b6b7a; }
  .cnt{ margin-left:auto; color:#37475a; font-size:13px; font-weight:700; background:#eef4f2; border:1px solid #cfe0da; border-radius:14px; padding:5px 12px; white-space:nowrap; }
  .help{ font-size:12.5px; color:#37475a; margin:0 0 8px; line-height:1.65; background:#fff; border:1px solid var(--bd); border-radius:10px; padding:8px 12px; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; overflow:auto; flex:1 1 auto !important; min-height:150px; }
  table.g{ border-collapse:collapse; width:100%; font-size:13px; }
  table.g thead{ position:sticky; top:0; z-index:2; }
  table.g th{ background:#d9edf7; color:#1f2a37; font-weight:700; font-size:12.5px; border:1px solid #9fb6c3; padding:6px 6px; text-align:center; white-space:nowrap; }
  table.g td{ border:1px solid #c9d3dc; padding:5px 7px; text-align:right; font-variant-numeric:tabular-nums; white-space:nowrap; }
  table.g td.l{ text-align:left; }
  table.g td.c{ text-align:center; }
  table.g tbody tr:hover{ background:#eef6f4; }
  table.g tr.today td{ background:#fffbe6; }
  /* 기존 방식 줄도 글자는 진하게 — 흐린 회색이라 읽기 어려웠다(2026-12-14 「내용 진하게」). 구분은 바탕색 + 「기존 방식」 배지로 */
  table.g tr.old td{ color:#1f2a37; background:#f6f8fa; }
  table.g td .n{ color:#4a5866; font-size:12px; margin-left:4px; }
  table.g td{ color:#1f2a37; }
  .st{ display:inline-block; padding:2px 10px; border-radius:10px; font-size:12px; font-weight:800; white-space:nowrap; }
  .st.Y{ background:#e1f3ee; color:#0f6b5f; } .st.N{ background:#fdecea; color:#b03a2e; } .st.O{ background:#eceff1; color:#4a5866; } .st.M{ background:#e3eefb; color:#1b4f86; }
  .warn{ color:#b03a2e; font-weight:700; }
  table.g tbody tr.pick{ cursor:pointer; } table.g tbody tr.sel td{ background:#dff1ec !important; box-shadow:inset 0 1px 0 #137a6c, inset 0 -1px 0 #137a6c; }
  /* ★목록은 줄어들지 않게(flex-shrink 0) · 상세는 남는 높이만(basis 0) — 종전엔 상세 표가 길면 목록이 최소 높이로 눌려 막대를 아래로 끌어도 안 커졌다(2026-12-14 「아래로 조정안됨」) */
  .card.top{ flex:0 0 auto !important; max-height:42vh; min-height:70px; }
  .dt{ display:none; flex:1 1 0 !important; min-height:110px; margin-top:8px; flex-direction:column; }
  .dt.on{ display:flex; }
  /* 목록 ↔ 상세 가름 막대 (2026-12-14 「막대표시 축소 확대」) — 끌면 위 목록 높이가 바뀐다 · 두 번 누르면 처음 크기 */
  .split{ flex:0 0 auto; height:12px; margin:-4px 0 4px; cursor:row-resize; display:flex; align-items:center; justify-content:center; touch-action:none; user-select:none; }
  .split i{ display:block; width:64px; height:4px; border-radius:2px; background:#b9c6d2; }
  .split:hover i, .split.drag i{ background:var(--teal); width:110px; }
  .dt .hd{ display:flex; gap:6px; align-items:center; flex-wrap:wrap; margin-bottom:6px; }
  .dt .hd .ttl{ font-size:15px; font-weight:800; margin-right:6px; }
  .dt .t{ height:30px; padding:0 13px; border:1px solid var(--bd); background:#fff; border-radius:15px; cursor:pointer; font-size:12.5px; font-weight:700; color:#37475a; }
  .dt .t.on{ background:var(--teal); border-color:var(--teal); color:#fff; }
  .dt .t b{ font-weight:800; }
  .dt label{ font-size:12.5px; color:#37475a; font-weight:700; cursor:pointer; }
  .dt input[type=text]{ height:30px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13px; width:170px; }
  .dt .card{ min-height:60px; flex:1 1 0 !important; }
  .rs{ display:inline-block; padding:1px 8px; border-radius:9px; font-size:12px; font-weight:800; white-space:nowrap; }
  .rs.Q{ background:#fff1dc; color:#a3570a; } .rs.O{ background:#fdecea; color:#b03a2e; } .rs.S{ background:#eceff1; color:#4a5866; } .rs.N{ background:#e3eefb; color:#1b4f86; }
  .dt .t.z{ color:#7a8794; }
  table.g tbody tr.ev{ cursor:pointer; } table.g tbody tr.ev.open td{ background:#fff7e0; }
  tr.evrow > td{ background:#fbfcfd !important; padding:10px 14px !important; text-align:left !important; white-space:normal !important; }
  .evwrap{ display:flex; gap:16px; flex-wrap:wrap; align-items:flex-start; }
  .evbox{ flex:1 1 380px; min-width:320px; }
  .evbox h4{ margin:0 0 4px; font-size:13px; }
  .evbox table{ border-collapse:collapse; width:100%; font-size:12.5px; }
  .evbox th{ background:#eef2f5; border:1px solid #c9d3dc; padding:4px 6px; font-weight:700; text-align:center; white-space:nowrap; position:static; }
  .evbox td{ border:1px solid #d5dde5; padding:4px 6px; text-align:right; white-space:nowrap; background:#fff !important; }
  .evbox td.l{ text-align:left; white-space:normal; } .evbox td.c{ text-align:center; }
  .evbox tr.sum td{ background:#fcf8e3 !important; font-weight:800; }
  .evbox tr.only td{ background:#fff1ee !important; }
  /* 풀이는 마우스를 대면 보인다 (2026-12-14 「1번 마우스 대면 보이게」) */
  .evtip{ position:relative; display:inline-block; margin:0 0 8px; }
  .evtip > .chip{ display:inline-block; padding:3px 11px; border-radius:13px; background:#fff3cd; border:1px solid #e9d58a; font-size:12.5px; font-weight:700; color:#6b5200; cursor:help; }
  .evtip > .evwhy{ display:none; position:absolute; left:0; top:100%; z-index:20; width:max-content; max-width:760px; margin:4px 0 0; box-shadow:0 6px 18px rgba(0,0,0,.18); }
  .evtip:hover > .evwhy{ display:block; }
  .evwhy{ margin:0 0 8px; font-size:13px; line-height:1.7; background:#fffbe6; border:1px solid #f0e2a8; border-radius:8px; padding:7px 11px; }
  td.up{ color:#1b6fb0; font-weight:700; } td.dn{ color:#c0392b; font-weight:700; } table.g th.hq{ background:#cfe2f7; } table.g td.hq{ background:#f3f8fe; color:#1b4f86; } table.g td.hq.dn{ color:#c0392b; }   /* 본사 칸 (2026-12-17) */
  .cd{ font-family:Consolas,monospace; font-size:12.5px; }
  table.g tr.tot td{ position:sticky; bottom:0; background:#fcf8e3; font-weight:800; z-index:1; box-shadow:inset 0 1px 0 #9fb6c3; }
  .empty{ text-align:center !important; color:#8a97a4; padding:26px 10px !important; }
</style>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-date8.js?v=20261208"></script>   <%-- 날짜 칸 숫자 8자리 이어 치기 --%>
</head>
<body>
<div class="wrap">
  <h2>출고 일마감 <span class="dim" style="font-size:13px;font-weight:400">— 날짜를 마감해야 그 날 출고가 재고에서 빠집니다</span></h2>
  <div class="bar">
    <span class="lab">일자</span>
    <input type="date" id="frDt"> <span class="dim">~</span> <input type="date" id="toDt">
    <button class="btn btn-teal" id="btnLoad" onclick="load()">리스트조회</button>
    <%-- 「날짜 지정 · 마감 · 마감취소」는 뺐다 (2026-12-14 「표시 제거하고 하단 선택해서 마감 적용하게」) — 아래 상세 머리의 단추(#dtAct)가 고른 날짜를 마감/취소한다 --%>
    <span class="cnt" id="cnt">—</span>
  </div>
  <div class="help" id="help"></div>
  <div class="card top" id="listCard"><table class="g">
    <thead><tr>
      <th style="width:120px">일자</th><th style="width:96px">상태</th>
      <th>발주현황표</th><th>DC 발주</th><th>토더</th><th>대상</th><th>동원홈푸드</th><th>판매 등록<br>(직접판매)</th><th>정산서</th>
      <th style="width:96px" title="지금 재고 원장에 들어가 있는 그 날 출고 순수량(출고 − 반품)">재고 반영</th>
      <th style="width:190px">마감생성자 · 일시</th><th style="width:110px">처리</th>
    </tr></thead>
    <tbody id="body"><tr><td colspan="12" class="empty">불러오는 중…</td></tr></tbody>
  </table></div>
  <div class="dt" id="dt">
    <div class="split" id="split" title="끌어서 위 목록 크기를 조절 · 두 번 누르면 처음 크기"><i></i></div>
    <div class="hd">
      <span class="ttl" id="dtTtl"></span>
      <span id="dtAct" style="display:inline-flex;gap:4px"></span>
      <span id="dtTabs" style="display:inline-flex;gap:5px;flex-wrap:wrap"></span>
      <label id="dtDiffLab" style="margin-left:8px"><input type="checkbox" id="dtDiff" checked onchange="dtRender()"> 차이 있는 품목만</label>
      <input type="text" id="dtQ" placeholder="품목코드 · 품목명 · 센터" oninput="dtRender()">
      <button class="btn sm" id="dtGapBtn" onclick="goGap()" title="정산서 누락 조회 화면을 이 날짜로 엽니다">🔎 정산서 누락 조회로</button>
      <span style="margin-left:auto;display:inline-flex;gap:4px"><button class="btn sm" onclick="splitStep(-1)" title="위 목록을 줄이고 상세를 넓힙니다">▲ 목록 줄이기</button><button class="btn sm" onclick="splitStep(1)" title="위 목록을 늘립니다">▼ 목록 늘리기</button><button class="btn sm" onclick="dtClose()">✕ 닫기</button></span>
    </div>
    <div class="card"><table class="g"><thead id="dtHead"></thead><tbody id="dtBody"></tbody></table></div>
  </div>
</div>

<script>
var CTX='${pageContext.request.contextPath}';
var ROWS=[], FROM='', _loadSeq=0, _shownAt=0, _busy=false;
var WD=['일','월','화','수','목','금','토'];
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmtq(v){ return (Math.round(n(v)*100)/100).toLocaleString(); }
function d8(s){ return String(s||'').replace(/[^0-9]/g,'').slice(0,8); }
function d10(s){ s=d8(s); return s.length>=8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : ''; }
function ymd(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
function wd(s){ s=d10(s); if(!s) return ''; var p=s.split('-'); return WD[new Date(+p[0], +p[1]-1, +p[2]).getDay()]; }
function gv(id){ return (document.getElementById(id)||{}).value||''; }

function post(url, body){
  return fetch(CTX+url, { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:body }).then(function(r){ return r.json(); });
}
function load(){
  var my=++_loadSeq;
  document.getElementById('cnt').textContent='조회 중…';
  post('/mangr/dayCloseList.do', 'frDt='+encodeURIComponent(gv('frDt'))+'&toDt='+encodeURIComponent(gv('toDt')))
    .then(function(j){
      if(my!==_loadSeq) return;
      if(!j || j.result!=='OK'){ ROWS=[]; render(); _alertBox((j&&j.login==='N')?'로그인이 끊겼습니다. 다시 로그인해 주세요.':('목록을 불러오지 못했습니다.'+(j&&j.msg?'<br><span style="font-size:12.5px;color:#5b6b7a">'+esc(j.msg)+'</span>':'')),{icon:'⚠️'}); return; }
      if(j.frDt) document.getElementById('frDt').value=d10(j.frDt);
      if(j.toDt) document.getElementById('toDt').value=d10(j.toDt);
      FROM=d8(j.fromDt); ROWS=j.data||[]; render();
      if(DT_SEL){ if(rowOf(DT_SEL)) dtOpen(DT_SEL); else dtClose(); }   /* 열어 둔 날짜 상세도 새로 */
    })
    .catch(function(e){ if(my!==_loadSeq) return; ROWS=[]; render(); _alertBox('조회 오류 — '+esc(e.message),{icon:'⚠️'}); });
}
function cell(cnt, qty, unit){ return n(cnt) ? fmtq(qty)+'<span class="n">'+n(cnt).toLocaleString()+(unit||'줄')+'</span>' : '<span class="dim">—</span>'; }
function srcSum(r){ return n(r.poCnt)+n(r.dcCnt)+n(r.tdCnt)+n(r.dsCnt)+n(r.dwCnt)+n(r.stCnt)+n(r.smCnt); }
function render(){
  var today=d8(ymd(new Date())), h='', open=0, closed=0;
  document.getElementById('help').innerHTML=
      '<b>'+(FROM?d10(FROM):'시작일')+'</b> 부터는 발주현황표 · DC 발주 · 토더 · 대상 · 동원홈푸드 · 판매 등록(직접판매) · 정산서를 올리거나 저장해도 <b>바로 재고에서 빠지지 않습니다</b>. '
    + '그 날짜를 <b>[마감]</b> 해야 재고에 반영되고, <b>[마감취소]</b> 하면 그 날 출고가 다시 재고로 돌아옵니다. '
    + '날짜 기준은 <b>발주현황표·DC·토더·대상·동원 = 출고일자</b>, 정산서 = 납기일자, 판매 등록 = 판매일자입니다. 그 앞 날짜는 종전대로 바로 반영돼 있습니다(<span class="st O">기존 방식</span>). '
    + '<span class="dim">마감한 날에 뒤늦게 올리거나 고친 자료는 바로 반영됩니다.</span>';
  if(!ROWS.length){ document.getElementById('body').innerHTML='<tr><td colspan="12" class="empty">이 기간에 출고 자료가 없습니다.</td></tr>'; document.getElementById('cnt').textContent=d10(gv('frDt'))+' ~ '+d10(gv('toDt')); return; }
  ROWS.forEach(function(r){
    var dt=d8(r.dt), old=(r.oldYn==='Y'), cl=(r.closeYn==='Y'), mc=(r.monthClosed==='Y');
    var st = old ? '<span class="st O">기존 방식</span>' : (cl ? '<span class="st Y">마감</span>' : '<span class="st N">미마감</span>');
    if(mc) st+=' <span class="st M" title="월 마감이 확정된 달 — 일마감을 바꿀 수 없습니다">월마감</span>';
    if(!old){ if(cl) closed++; else if(srcSum(r)) open++; }
    var led=n(r.ledQty), ledTd = (!old && !cl && led!==0) ? '<span class="warn" title="마감 전인데 원장에 출고가 들어 있습니다 — 시작일 전에 올린 자료일 수 있습니다. [마감] 하면 정리됩니다">'+fmtq(led)+'</span>' : (led!==0 ? fmtq(led) : '<span class="dim">—</span>');
    /* 미마감인데 이미 재고에 들어간 출고 → 바로 옆에 [↩ 빼기] (처리 칸은 화면 오른쪽 끝이라 잘 안 보였다, 2026-12-14) */
    if(!old && !cl && !mc && led!==0) ledTd+=' <button class="btn sm btn-red" style="height:24px;padding:0 8px;margin-left:4px" title="마감 전인데 이미 재고에 들어가 있는 이 날 출고를 재고에서 빼 «마감 대기»로 돌립니다" onclick="act(\''+dt+'\',\'R\')">↩ 빼기</button>';
    if(!old && !cl && n(r.pendQty)!==0) ledTd+='<span class="n" title="판매 등록 줄 중 마감을 기다리는 수량">대기 '+fmtq(r.pendQty)+'</span>';
    var btn = (old || mc) ? '<span class="dim">—</span>'
            : (cl ? '<button class="btn sm btn-red" onclick="act(\''+dt+'\',\'X\')">마감취소</button>'
                  : '<button class="btn sm btn-teal" onclick="act(\''+dt+'\',\'C\')">🔒 마감</button>');
    h+='<tr class="pick '+(dt===today?'today ':'')+(old?'old':'')+(dt===DT_SEL?' sel':'')+'" data-dt="'+dt+'" onclick="rowClick(event,this)">'
      +'<td class="c">'+d10(dt)+' <span class="dim">('+wd(dt)+')</span>'+(dt===today?' <b style="color:#b0560f">오늘</b>':'')+'</td>'
      +'<td class="c">'+st+'</td>'
      +'<td>'+cell(r.poCnt,r.poQty)+'</td><td>'+cell(r.dcCnt,r.dcQty)+'</td><td>'+cell(r.tdCnt,r.tdQty)+'</td><td>'+cell(r.dsCnt,r.dsQty)+'</td><td>'+cell(r.dwCnt,r.dwQty)+'</td>'
      +'<td>'+cell(r.stCnt,r.stQty,'장')+'</td><td>'+cell(r.smCnt,r.smQty)+'</td>'
      +'<td>'+ledTd+'</td>'
      +'<td class="c">'+(cl ? esc(r.closeUser||'')+' <span class="dim">'+esc(String(r.closeDttm||'').slice(0,16))+'</span>' : '<span class="dim">—</span>')+'</td>'
      +'<td class="c">'+btn+'</td></tr>';
  });
  document.getElementById('body').innerHTML=h;
  document.getElementById('cnt').innerHTML='미마감 <b style="color:#b03a2e">'+open+'</b>일 · 마감 '+closed+'일';
}
function rowOf(dt){ for(var i=0;i<ROWS.length;i++){ if(d8(ROWS[i].dt)===dt) return ROWS[i]; } return null; }
function act(dt, a){
  if(_busy) return;
  dt=d8(dt);
  if(dt.length!==8){ _alertBox('날짜를 넣어 주세요.',{icon:'⚠️'}); return; }
  if(FROM && dt<FROM){ _alertBox(d10(dt)+' 은 일마감 시작일('+d10(FROM)+') 앞이라 종전대로 바로 반영돼 있습니다 — 마감 대상이 아닙니다.',{icon:'ℹ️'}); return; }
  var r=rowOf(dt), has=r && srcSum(r);
  /* 마감 안 한 날에 「마감을 취소할까요?」가 뜨지 않게 — 묻기 전에 상태부터 본다 (2026-12-14 「마감 안했는데 마감 취소 메세지 뜸」). 목록에 없는 날짜는 서버가 같은 검사를 한다 */
  if(a==='X' && (!r || r.closeYn!=='Y')){ _alertBox('<b>'+d10(dt)+' ('+wd(dt)+')</b> 은 마감하지 않은 날짜입니다 — 취소할 마감이 없습니다.',{icon:'ℹ️'}); return; }
  if(a==='C' && r && r.closeYn==='Y'){ _alertBox('<b>'+d10(dt)+' ('+wd(dt)+')</b> 은 이미 마감돼 있습니다.',{icon:'ℹ️'}); return; }
  var msg = a==='R' ? '<b>'+d10(dt)+' ('+wd(dt)+')</b> 출고를 재고에서 뺄까요?<br><span style="font-size:13px;color:#5b6b7a">마감 전인데 이미 재고에 들어가 있는 이 날 출고'+(r?' ('+fmtq(r.ledQty)+')':'')+'를 «마감 대기»로 돌립니다. 재고가 그만큼 늘어나고, [마감] 하면 다시 빠집니다.</span>' : a==='C'
    ? '<b>'+d10(dt)+' ('+wd(dt)+')</b> 을 마감할까요?<br><span style="font-size:13px;color:#5b6b7a">그 날 출고가 재고에서 빠집니다.'+(has?'':' (지금은 그 날 출고 자료가 없습니다 — 마감해 두면 뒤에 올리는 자료가 바로 반영됩니다)')+'</span>'
    : '<b>'+d10(dt)+' ('+wd(dt)+')</b> 마감을 취소할까요?<br><span style="font-size:13px;color:#5b6b7a">그 날 출고가 재고로 되돌아갑니다(재고가 그만큼 늘어납니다).</span>';
  _confirmBox({ msg:msg, icon:(a==='C'?'🔒':'↩️'), okText:(a==='C'?'마감':(a==='R'?'반영 빼기':'마감취소')), okColor:(a==='C'?'blue':''), onOk:function(){
    _busy=true;
    post('/mangr/dayCloseSave.do', 'closeDt='+encodeURIComponent(dt)+'&act='+a)
      .then(function(j){
        _busy=false;
        if(!j || j.result!=='OK'){ _alertBox((j&&j.login==='N')?'로그인이 끊겼습니다. 다시 로그인해 주세요.':esc((j&&j.msg)||'처리하지 못했습니다.'),{icon:'⚠️'}); return; }
        if(window._toast) _toast(d10(dt)+(a==='C'?' 마감했습니다 — 재고에 반영됐습니다.':(a==='R'?' 출고를 재고에서 뺐습니다 — 마감 대기입니다.':' 마감을 취소했습니다 — 재고에서 되돌렸습니다.')),'success');
        /* 목록 기간 밖 날짜를 처리했으면 그 날이 보이게 기간을 넓힌다 */
        if(dt<d8(gv('frDt'))) document.getElementById('frDt').value=d10(dt);
        if(dt>d8(gv('toDt'))) document.getElementById('toDt').value=d10(dt);
        load();
      })
      .catch(function(e){ _busy=false; _alertBox('처리 오류 — '+esc(e.message),{icon:'⚠️'}); });
  }});
}
/* 고른 날짜(DT_SEL)의 마감 · 마감취소 단추 — 상세 머리(#dtAct). 상태에 맞는 것 하나만 : 미마감 → [마감] · 마감 → [마감취소] · 기존 방식 → 없음 */
function dtActRender(){ var el=document.getElementById('dtAct'); if(!el) return; var r=DT_SEL?rowOf(DT_SEL):null;
  if(!r || r.oldYn==='Y'){ el.innerHTML=(r?'<span class="dim" style="font-size:12.5px">기존 방식 — 마감 대상 아님</span>':''); return; }
  el.innerHTML=(r.closeYn==='Y') ? '<button class="btn sm btn-red" onclick="act(DT_SEL,\'X\')">마감취소</button>' : '<button class="btn sm btn-teal" onclick="act(DT_SEL,\'C\')">🔒 이 날짜 마감</button>'; }

/* ── 날짜 상세 (2026-12-14 「내용 클릭시 정산서와 차이 내용 보여주고 관련내용 보여주고」) ── */
var DT_SEL='', DT_TAB='PO',   /* 기본 탭 = 발주현황표 (2026-12-14 「기본은 아래 발주현황표 선택되게」) */
     DT_D=[], DT_G=[], DT_GERR=false, _dtSeq=0;
var GB_NM={ Q:'수량 다름', O:'발주현황표만 (정산서 누락)', S:'정산서만', N:'정산서 안 온 센터' };
var RS_NM={ DAY:'발주현황표 미업로드', CODE:'상품코드 다름', ITEM:'발주현황표에 없는 발주', NOSETTLE:'정산서 안 옴', QTY:'수량 다름' };
function rsNm(r){ return (r.reason==='ITEM' && r.gb==='O') ? '정산서에 없는 발주' : (RS_NM[r.reason]||r.reason||''); }
function sg(d){ d=Math.round(d*100)/100; return '<td class="'+(d>0?'up':(d<0?'dn':''))+'">'+(d>0?'+':'')+(d===0?'<span class="dim">0</span>':fmtq(d))+'</td>'; }
function rowClick(e, tr){
  if(e && e.target && e.target.closest && e.target.closest('button')) return;   /* [마감] 단추는 상세를 열지 않는다 */
  dtOpen(tr.getAttribute('data-dt'));
}
function dtOpen(dt){
  if(d8(dt)!==DT_SEL) DT_TAB='PO';   /* 다른 날짜를 고르면 발주현황표부터 — 같은 날짜를 새로 읽을 때(마감 뒤)는 보던 탭 그대로 */
  DT_SEL=d8(dt); var my=++_dtSeq;
  Array.prototype.forEach.call(document.querySelectorAll('#body tr.pick'), function(tr){ tr.classList.toggle('sel', tr.getAttribute('data-dt')===DT_SEL); });
  document.getElementById('dt').classList.add('on'); splitApply(splitSaved());
  document.getElementById('dtTtl').textContent=d10(DT_SEL)+' ('+wd(DT_SEL)+')';
  document.getElementById('dtHead').innerHTML=''; document.getElementById('dtBody').innerHTML='<tr><td class="empty">불러오는 중…</td></tr>';
  hqLoad();   /* 본사 재고 (2026-12-17) — 날짜를 열 때마다 */
  post('/mangr/dayCloseDetail.do', 'dt='+encodeURIComponent(DT_SEL))
    .then(function(j){
      if(my!==_dtSeq) return;
      if(!j || j.result!=='OK'){ DT_D=[]; DT_G=[]; document.getElementById('dtBody').innerHTML='<tr><td class="empty">'+esc((j&&j.login==='N')?'로그인이 끊겼습니다. 다시 로그인해 주세요.':('상세를 불러오지 못했습니다. '+((j&&j.msg)||'')))+'</td></tr>'; return; }
      DT_D=j.detail||[]; DT_G=j.gap||[]; DT_GERR=(j.gapErr==='Y');
      /* 차이 줄이 없으면 품목별부터 보여 준다 */
      dtTab(DT_TAB);
    })
    .catch(function(e){ if(my!==_dtSeq) return; document.getElementById('dtBody').innerHTML='<tr><td class="empty">조회 오류 — '+esc(e.message)+'</td></tr>'; });
}
function dtClose(){ DT_SEL=''; _dtSeq++; document.getElementById('dt').classList.remove('on'); splitApply(0); Array.prototype.forEach.call(document.querySelectorAll('#body tr.sel'), function(tr){ tr.classList.remove('sel'); }); }
function dtTab(v){ DT_TAB=v; dtRender(); }
var SRC_TABS=[['PO','발주현황표'],['DC','DC 발주'],['TD','토더'],['DS','대상'],['DW','동원홈푸드'],['ST','판매 등록(직접판매)']];   /* 「미리 출고 · 이 날 출고」 탭은 뺐다 — 그 줄들은 출고한 날의 발주현황표 탭에 있다(출고·납기일자 파랑) (2026-12-14 「발주현황표에 있으면 제거해도 됨」). 맞춤 줄의 수량(PE·PL)은 그대로 쓴다 */
/* 현재고 · 마감 후 재고 칸 (2026-12-14 「해당일자 선택하면 현재 재고, 적용일자 재고 표시 — 수량 뒤에」) — 음수는 빨강 */
/* DT_OPEN = 현재고 칸을 보일지(지금은 늘 true — dtRender) */
var DT_OPEN=false, STK_E2='<td></td><td></td><td></td><td></td>', STK_N=4;   /* 현재고 · 마감 후 재고 · 본사 재고 · 본사 마감 후 (2026-12-17 +2) */
/* ★본사 재고 · 본사 마감 후 재고 (2026-12-17 사용자 그림 「현재고, 마감후재고 이후 추가 본사재고, 본사마감후재고」)
     · 본사 재고 = 창고별 재고현황과 같은 조회(/prod/whStockList.do, 기준일 없이 = 지금)에서 «본사 창고»(창고 관리 hqYn Y — 없으면 기본창고)만 더한 값.
     · 본사 마감 후 = 본사 재고 − 앞선 미마감 몫(PV) − 이 날 마감으로 더 빠질 수량(rem) — 자동 출고는 기본창고(본사 1A)에서 빠지므로 「마감 후 재고」와 같은 수량을 본사에서 뺀다.
       (판매 등록 전표에서 지사 창고를 고른 줄은 실제로는 지사에서 빠진다 — 그 몫까지 가르지는 않는다. 칸 말풍선에 적음)
     · 날짜를 열 때마다 다시 읽는다(마감·취소 뒤 재고가 바뀐다). 못 받으면 두 칸이 「—」. */
var DT_HQ=null, DT_HQNM='', _hqSeq=0;
function hqLoad(){
  var my=++_hqSeq;
  fetch(CTX+'/prod/whStockList.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'findData=&asOfDt=' })
    .then(function(x){ if(!x.ok) throw new Error('HTTP '+x.status); return x.json(); })   /* 이 조회는 result 칸이 없어 post() 를 안 쓴다 */
    .then(function(j){ if(my!==_hqSeq) return; var wh=(j&&j.wh)||[], set={}, nm=[];
      wh.forEach(function(w){ if(w.hqYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm); } });
      if(!nm.length) wh.forEach(function(w){ if(w.defaultYn==='Y'){ set[w.whCd]=1; nm.push(w.whNm); } });
      var m={}; ((j&&j.data)||[]).forEach(function(d){ if(set[d.whCd]){ var k=String(d.prodCd||''); if(k) m[k]=(m[k]||0)+n(d.curQty); } });
      DT_HQ=m; DT_HQNM=nm.join('·'); if(DT_SEL) dtRender(); })
    .catch(function(){ if(my!==_hqSeq) return; DT_HQ=null; DT_HQNM=''; if(DT_SEL) dtRender(); });
}
function hqTds(o){ if(!DT_OPEN) return '';
  if(!o || !DT_HQ) return '<td class="hq"><span class="dim">—</span></td><td class="hq"><span class="dim">—</span></td>';
  var hq=Math.round(n(DT_HQ[o.cd])*1000)/1000, af=Math.round((hq-n(o.PV)-n(o.rem))*1000)/1000;
  var tip=' title="본사 창고('+esc(DT_HQNM)+') 재고에서 앞선 미마감 몫'+(o.PV?' '+fmtq(o.PV):'')+'·이 날 더 빠질 수량'+(o.rem?' '+fmtq(o.rem):'')+'을 뺀 값 — 자동 출고는 기본창고(본사)에서 빠집니다. 판매 등록에서 지사 창고를 고른 줄은 실제로는 지사에서 빠집니다"';
  return '<td class="hq'+(hq<0?' dn':'')+'">'+fmtq(hq)+'</td><td class="hq'+(af<0?' dn':'')+'"'+tip+' style="font-weight:700">'+fmtq(af)+'</td>'; }
function stkTh(){ return DT_OPEN ? STK_TH : ''; }
function stkE2(bg){ return DT_OPEN ? (bg ? new Array(STK_N+1).join('<td style="background:'+bg+'"></td>') : STK_E2) : ''; }
var STK_TH='<th style="width:86px" title="지금 재고(전 창고 합)">현재고</th><th style="width:96px" title="이 날까지 마감한 뒤의 재고 = 현재고 − 앞선 미마감 날짜의 출고 − 아직 안 빠진 이 날 출고(그 품목 전체)">마감 후 재고</th>'
  +'<th class="hq" style="width:86px" title="지금 본사 창고 재고(창고 관리에서 본사로 표시한 창고)">본사재고</th><th class="hq" style="width:104px" title="본사 재고 − 앞선 미마감 날짜의 출고 − 아직 안 빠진 이 날 출고 — 자동 출고는 기본창고(본사)에서 빠집니다">본사 마감 후 재고</th>';
/* 마감 후 재고 칸 — 앞선 미마감 날짜 몫(pv)이 있으면 작은 글씨로 같이 (예 : 42 (앞 −3)) */
function aftTd(o){ return aftTd0(o)+hqTds(o); }   /* 마감 후 재고 + 본사 두 칸 (2026-12-17) */
function aftTd0(o){ if(!o || o.aft==null) return stkTd(null); var x=o.PV ? ' <span class="n" title="앞선 미마감 날짜에 아직 안 빠진 출고 '+fmtq(o.PV)+' 를 먼저 뺐습니다">(앞 −'+fmtq(o.PV)+')</span>' : ''; return '<td'+(o.aft<0?' class="dn"':'')+' style="font-weight:700">'+fmtq(o.aft)+x+'</td>'; }
function stkTd(v, bold){ if(!DT_OPEN) return ''; if(v==null) return '<td><span class="dim">—</span></td>'; return '<td'+(v<0?' class="dn"':'')+(bold?' style="font-weight:700"':'')+'>'+fmtq(v)+'</td>'; }
/* 이 품목의 센터별 출고 — 원천 줄 전부(발주현황표·DC·토더·대상·동원·판매 등록)를 품목 → 센터로 모은다. 원천 탭 · 품목별 탭 · 정산서 차이 탭이 같이 쓴다 (2026-12-14 「다른 물류센터도 보여줘」「다른 내용도 적용해줘」) */
var CTR_TH='<th style="min-width:230px" title="이 품목이 이 날 나가는 곳 전부(센터별 수량) — 현재고에서 마감 후 재고로 줄어드는 수량의 내역입니다. 굵은 글씨 = 이 줄의 센터">이 품목 센터별 출고</th>';
function ctrNm(s){ return String(s||'').replace(/물류센터$/,''); }
function dtCenters(){ var CT={}; DT_D.forEach(function(r){ if(['PO','DC','TD','DS','DW','ST'].indexOf(r.k)<0) return; var c=r.prodCd||'(코드 없음)', o=CT[c]||(CT[c]={tot:0,by:{},ord:[]}), lb=ctrNm(r.k==='ST' ? '판매 '+(r.lbl||'') : (r.lbl||'(센터 없음)')); if(o.by[lb]==null){ o.by[lb]=0; o.ord.push(lb); } o.by[lb]+=n(r.qty); o.tot+=n(r.qty); }); return CT; }
function ctrCell(CT, prodCd, mine){ var o=CT[prodCd||'(코드 없음)']; if(!o) return '<td class="l"><span class="dim">—</span></td>'; var me=ctrNm(mine);
  var a=o.ord.slice().sort().map(function(lb){ var s=esc(lb)+' '+fmtq(o.by[lb]); return (lb===me || (me && lb.indexOf(me)===0)) ? '<b>'+s+'</b>' : s; });
  return '<td class="l" style="font-size:12.5px">'+(o.ord.length>1 ? '<b style="color:#0f6b5f">합 '+fmtq(o.tot)+'</b> = ' : '')+a.join(' · ')+'</td>'; }
function srcRows(k){ return DT_D.filter(function(r){ return r.k===k; }); }
/* 품목별로 가로로 펴기 — 원천 줄(k)을 품목코드로 묶는다 */
function dtPivot(){
  var m={}, l=[], anySM=DT_D.some(function(r){ return r.k==='SM'; });   /* 그 날 정산서가 한 줄도 없으면 「정산 − 발주」를 차이로 치지 않는다(아직 안 온 날) */
  DT_D.forEach(function(r){
    var c=r.prodCd||'(코드 없음)', o=m[c]; if(!o){ o=m[c]={ cd:c, nm:'', PO:0, DC:0, PX:0, TD:0, DS:0, DW:0, ST:0, SM:0, LY:0, LP:0, PV:0, PE:0, PL:0, hasSM:false, hasPO:false, lbl:{}, stk:null }; l.push(o); }
    if(o.stk==null && r.stk!=null && r.stk!=='') o.stk=n(r.stk);
    if(!o.nm && r.prodNm) o.nm=r.prodNm;
    if(o[r.k]!=null) o[r.k]+=n(r.qty);
    if(r.k==='SM') o.hasSM=true; if(r.k==='PX') o.hasPO=true;   /* PX = 납기일자 기준 발주(정산서와 견줄 몫) · PO·DC = 출고일자 기준(마감 몫) — 2026-12-14 「발주현황표는 출고일자 기준」 */
    if(r.lbl && r.k!=='LY' && r.k!=='LP' && r.k!=='PX' && r.k!=='PE' && r.k!=='PL' && r.k!=='PV') o.lbl[r.lbl]=1;
  });
  l.forEach(function(o){
    o.ord=o.PX;                                   /* 정산서와 견주는 발주 = 발주현황표 + DC 발주(둘 다 삼성 정산서 몫) */
    o.gapOn=anySM && (o.hasSM || o.hasPO);
    o.gap=o.gapOn ? Math.round((o.SM-o.ord)*100)/100 : 0;
    o.src=(o.hasSM ? Math.max(0, o.SM-o.PE)+o.PL : (o.PO+o.DC))+o.TD+o.DS+o.DW+o.ST;   /* PE = 미리 출고(출고일자에 이미 빠짐 → 뺀다) · PL = 이 날 출고·납기 다른 날(이 날 빠짐 → 더한다) — 2026-12-14 「647개 같은데」 */   /* 마감하면 재고에서 빠질 수량(정산서가 있으면 정산서 수량으로) */
    o.centers=Object.keys(o.lbl).join(', ');
    /* 마감 후 재고 = 현재고 − (이 날 마감으로 더 빠질 수량). 이미 마감했거나 기존 방식 날짜면 더 빠질 것이 없다 → 현재고 그대로 (2026-12-14) */
    var rw=rowOf(DT_SEL), open=!!rw && rw.oldYn!=='Y' && rw.closeYn!=='Y';
    o.rem=open ? Math.max(0, Math.round((o.src-o.LY)*1000)/1000) : 0;
    o.aft=(o.stk==null) ? null : Math.round((o.stk-o.PV-o.rem)*1000)/1000;   /* PV = 앞선 미마감 날짜에 아직 안 빠진 출고(누적) */
  });
  return l;
}
function dtRender(){
  if(!DT_SEL) return;
  dtActRender();
  DT_OPEN=true;   /* 늘 보인다 — 「미마감 날짜에만」(같은 날 「마감 안된 내용만 적용」)은 바로 뒤 「지금내용무시」로 거뒀다. 미마감에만 보이게 하려면 rowOf(DT_SEL) 의 oldYn·closeYn 으로 정한다 */
  var q=gv('dtQ').trim().toLowerCase(), head=document.getElementById('dtHead'), body=document.getElementById('dtBody'), h='';
  var piv=dtPivot().filter(function(o){ return o.PO||o.DC||o.TD||o.DS||o.DW||o.ST||o.SM||o.PX||o.LY||o.LP; })   /* PV 만 있는 품목(이 날 출고 없음)은 뺀다 */,
      sumK=function(k){ return DT_D.reduce(function(a,r){ return a+(r.k===k?n(r.qty):0); },0); }, nDiff=piv.filter(function(o){ return o.gap!==0; }).length, st=DT_D.filter(function(r){ return r.k==='ST'; });
  var tb=function(v,nm,c,zero){ return '<button class="t'+(DT_TAB===v?' on':'')+(zero?' z':'')+'" onclick="dtTab(\''+v+'\')">'+nm+' <b>'+c+'</b></button>'; };
  document.getElementById('dtTabs').innerHTML=tb('G','정산서 차이',DT_GERR?'!':DT_G.length,false)+tb('P','품목별',nDiff+' / '+piv.length,false)
    + SRC_TABS.map(function(t){ var c=srcRows(t[0]).length; return tb(t[0],t[1],c,!c); }).join('');
  document.getElementById('dtDiffLab').style.display=(DT_TAB==='P')?'':'none';
  document.getElementById('dtGapBtn').style.display=(DT_TAB==='G')?'':'none';
  if(DT_TAB==='G'){
    head.innerHTML='<tr><th style="width:150px">구분</th><th style="width:150px">원인</th><th style="width:90px">물류센터</th><th style="width:104px">발주번호</th><th style="width:110px">상품코드</th><th style="min-width:220px">품목명</th><th style="min-width:150px">사업장</th><th style="width:80px">발주수량</th><th style="width:80px">정산수량</th><th style="width:74px">차이<br>(정산−발주)</th>'+CTR_TH+stkTh()+'</tr>';
    var GN=DT_OPEN?11+STK_N:11, CTG=dtCenters(), PVG={}; piv.forEach(function(o){ PVG[o.cd]=o; });
    /* 맞춤 줄 (2026-12-14 「그럼 정산서 차이 있지 않나요」) — 목록의 발주현황표(출고일자)와 정산서(납기일자)가 다른 까닭을 한 줄로 */
    var qPO=sumK('PO')+sumK('DC'), qPE=sumK('PE'), qPL=sumK('PL'), qPX=sumK('PX'), qSM=sumK('SM'), dF=Math.round((qSM-qPX)*100)/100;
    var recon=(qPE||qPL||qSM) ? '<tr><td colspan="'+GN+'" style="text-align:left;background:#f1f7fb;white-space:normal;line-height:1.8;padding:7px 12px">'
      +'<b>이 날 출고한 발주</b> '+fmtq(qPO)
      +(qPE?' <b style="color:#1b6fb0">+ 미리 출고(납기 이 날) '+fmtq(qPE)+'</b>':'')
      +(qPL?' <b style="color:#c0392b">− 이 날 출고·납기 다른 날 '+fmtq(qPL)+'</b>':'')
      +' = <b>납기일자 기준 발주 '+fmtq(qPX)+'</b> ↔ <b>정산서 '+fmtq(qSM)+'</b> → 차이 <b style="color:'+(dF?'#c0392b':'#137a6c')+'">'+(dF>0?'+':'')+fmtq(dF)+'</b>'
      +(qPE && DT_SEL>='20261214' ? '<br><span style="color:#37475a">※ 미리 출고 '+fmtq(qPE)+' 은 <b>출고일자에 이미 재고에서 빠졌습니다</b> — 이 날 마감 때 정산서로 빠지는 수량은 그만큼 뺀 <b>'+fmtq(Math.max(0,qSM-qPE))+'</b> 입니다(센터·품목별로 계산).</span>' : '')
      +' <span class="dim">(정산서는 납기일자로 오므로 납기일자끼리 견줍니다)</span></td></tr>' : '';
    if(DT_GERR){ body.innerHTML='<tr><td colspan="'+GN+'" class="empty">정산서 차이를 불러오지 못했습니다 — 「품목별」 탭의 「정산 − 발주」 칸으로 볼 수 있습니다.</td></tr>'; return; }
    var ord={Q:0,O:1,S:2,N:3}, g=DT_G.filter(function(r){ return !q || [r.itemCd,r.prodCd,r.itemNm,r.ordNo,r.bizNm,r.dcNm,r.dcCd].join(' ').toLowerCase().indexOf(q)>=0; })
          .sort(function(a,b){ return (ord[a.gb]-ord[b.gb]) || String(a.dcCd||'').localeCompare(String(b.dcCd||'')) || String(a.prodCd||'').localeCompare(String(b.prodCd||'')); });
    if(!g.length){ body.innerHTML=recon+'<tr><td colspan="'+GN+'" class="empty">'+(DT_G.length?'찾는 줄이 없습니다.':'발주현황표와 정산서가 모두 짝이 맞습니다 (차이 없음). 정산서가 아직 없는 날이면 「품목별」 탭에서 발주 내역을 볼 수 있습니다.')+'</td></tr>'; return; }
    var so=0, ss=0; h+=recon;
    g.forEach(function(r){
      var o=n(r.ordQty), s0=n(r.setQty); so+=o; ss+=s0;
      h+='<tr'+(r.gb==='N'?'':' class="ev" title="누르면 근거(발주현황표·정산서 원본 줄)가 펼쳐집니다" onclick="evToggle(this,\''+esc(r.prodCd||r.itemCd||'')+'\',\''+esc(r.dcCd||'')+'\','+GN+')"')+'><td class="c"><span class="rs '+esc(r.gb)+'">'+esc(GB_NM[r.gb]||r.gb)+'</span></td><td class="c">'+esc(r.gb==='N'?'정산서 안 옴':rsNm(r))+'</td><td class="c">'+esc(r.dcNm||r.dcCd||'')+'</td>'
        +'<td class="c cd">'+esc(r.ordNo||'')+'</td><td class="c cd">'+esc(r.prodCd||r.itemCd||'')+'</td>'
        +'<td class="l">'+(r.gb==='N' ? '<span class="dim">발주 '+n(r.lineCnt).toLocaleString()+'줄 — 그 센터 정산서가 아직 없습니다</span>' : esc(r.itemNm||''))+'</td>'
        +'<td class="l">'+esc(r.bizNm||'')+(n(r.bizCnt)>1 && r.gb!=='N' ?' <span class="dim">외 '+(n(r.bizCnt)-1)+'곳</span>':'')+'</td>'
        +'<td>'+fmtq(o)+'</td><td>'+fmtq(s0)+'</td>'+sg(s0-o)+ctrCell(CTG, r.prodCd||r.itemCd, r.dcNm||'')+(function(){ var pv=PVG[r.prodCd||r.itemCd||'']; return pv ? stkTd(pv.stk)+aftTd(pv) : stkE2(); })()+'</tr>';
    });
    h+='<tr class="tot"><td class="c" colspan="7">합계 '+g.length.toLocaleString()+'줄</td><td>'+fmtq(so)+'</td><td>'+fmtq(ss)+'</td>'+sg(ss-so)+'<td></td>'+stkE2()+'</tr>';
    body.innerHTML=h; return;
  }
  if(DT_TAB==='P'){
    head.innerHTML='<tr><th style="width:110px">상품코드</th><th style="min-width:220px">품목명</th>'+CTR_TH
      +'<th>발주현황표</th><th>DC 발주</th><th>정산서</th><th title="정산서 − 납기일자가 이 날인 발주(발주현황표 + DC 발주). 발주현황표·DC 칸은 출고일자 기준이라, 미리 출고한 줄이 있으면 칸 합과 다를 수 있습니다">정산 − 발주</th><th>토더</th><th>대상</th><th>동원</th><th>판매 등록</th>'
      +'<th title="마감하면 재고에서 빠질 수량 — 정산서가 있는 품목은 정산서 수량으로">마감 시 출고</th><th title="지금 재고 원장에 들어가 있는 수량">재고 반영</th><th title="판매 등록 줄 중 마감을 기다리는 수량">마감 대기</th>'+stkTh()+'</tr>';
    var onlyDiff=document.getElementById('dtDiff').checked, CTP=dtCenters();
    var l=piv.filter(function(o){ return (!onlyDiff || o.gap!==0) && (!q || [o.cd,o.nm,o.centers].join(' ').toLowerCase().indexOf(q)>=0); });
    if(!l.length){ body.innerHTML='<tr><td colspan="'+(DT_OPEN?14+STK_N:14)+'" class="empty">'+(piv.length ? (onlyDiff?'발주와 정산서 수량이 다른 품목이 없습니다 — 「차이 있는 품목만」을 끄면 전체가 보입니다.':'찾는 품목이 없습니다.') : '이 날짜에 출고 자료가 없습니다.')+'</td></tr>'; return; }
    var z=function(v){ return v ? fmtq(v) : '<span class="dim">—</span>'; }, T={PO:0,DC:0,SM:0,TD:0,DS:0,DW:0,ST:0,src:0,LY:0,LP:0,gap:0};
    l.forEach(function(o){
      ['PO','DC','SM','TD','DS','DW','ST','src','LY','LP','gap'].forEach(function(k){ T[k]+=o[k]; });
      var warn=(Math.round((o.LY+o.LP-o.src)*100)/100!==0 && (o.LY!==0 || o.LP!==0));   /* 원장에 든 수량이 원천과 다르다 */
      h+='<tr'+((o.hasSM||o.hasPO)?' class="ev" title="누르면 근거(발주현황표·정산서 원본 줄)가 펼쳐집니다" onclick="evToggle(this,\''+esc(o.cd)+'\',\'\','+(DT_OPEN?14+STK_N:14)+')"':'')+'><td class="c cd">'+esc(o.cd)+'</td><td class="l">'+esc(o.nm)+'</td>'+ctrCell(CTP, o.cd, '')
        +'<td>'+z(o.PO)+'</td><td>'+z(o.DC)+'</td><td>'+(o.hasSM?fmtq(o.SM):'<span class="dim">없음</span>')+'</td>'+(o.gapOn ? sg(o.gap) : '<td><span class="dim">—</span></td>')
        +'<td>'+z(o.TD)+'</td><td>'+z(o.DS)+'</td><td>'+z(o.DW)+'</td><td>'+z(o.ST)+'</td>'
        +'<td><b>'+z(o.src)+'</b></td><td'+(warn?' class="dn" title="원장 수량이 「마감 시 출고」와 다릅니다 — 소수 수량 반올림이거나, 올린 뒤 원장이 다시 만들어지지 않은 품목입니다"':'')+'>'+z(o.LY)+'</td><td>'+z(o.LP)+'</td>'+stkTd(o.stk)+aftTd(o)+'</tr>';
    });
    h+='<tr class="tot"><td class="c" colspan="3">합계 '+l.length.toLocaleString()+'품목</td><td>'+z(T.PO)+'</td><td>'+z(T.DC)+'</td><td>'+z(T.SM)+'</td>'+sg(T.gap)+'<td>'+z(T.TD)+'</td><td>'+z(T.DS)+'</td><td>'+z(T.DW)+'</td><td>'+z(T.ST)+'</td><td>'+z(T.src)+'</td><td>'+z(T.LY)+'</td><td>'+z(T.LP)+'</td>'+stkE2()+'</tr>';
    body.innerHTML=h; return;
  }
  /* ── 원천별 내역 탭 (발주현황표 · DC 발주 · 토더 · 대상 · 동원 · 판매 등록) ── */
  var isX=(DT_TAB==='PE'||DT_TAB==='PL'), isST=(DT_TAB==='ST'), nmOf=''; SRC_TABS.forEach(function(t){ if(t[0]===DT_TAB) nmOf=t[1]; });
  head.innerHTML = isST
    ? '<tr><th style="width:110px">전표번호</th><th style="min-width:180px">거래처</th><th style="width:110px">상품코드</th><th style="min-width:240px">품목명</th><th style="min-width:230px" title="이 품목이 이 날 나가는 곳 전부(센터별 수량) — 현재고에서 마감 후 재고로 줄어드는 수량의 내역입니다. 굵은 글씨 = 이 줄의 센터">이 품목 센터별 출고</th><th style="width:90px">재고 수량</th>'+stkTh()+'</tr>'
    : '<tr><th style="width:130px">'+(DT_TAB==='PO'||DT_TAB==='DC'||isX?'물류센터':'출고장')+'</th><th style="min-width:170px">사업장</th><th style="width:110px">상품코드</th><th style="min-width:240px">품목명</th><th style="min-width:230px" title="이 품목이 이 날 나가는 곳 전부(센터별 수량) — 현재고에서 마감 후 재고로 줄어드는 수량의 내역입니다. 굵은 글씨 = 이 줄의 센터">이 품목 센터별 출고</th><th style="width:96px">출고일자</th><th style="width:96px">납기일자</th><th style="width:60px">줄</th><th style="width:90px">수량</th>'+stkTh()+'</tr>';
  var all=srcRows(DT_TAB), nc=(isST?6:9)+(DT_OPEN?STK_N:0), PV={}; piv.forEach(function(o){ PV[o.cd]=o; });
  /* 이 품목의 센터별 출고 (2026-12-14 「다른 물류센터도 보여줘 그래야 숫자 확인됨 — 지금은 코드로 검색함」) — 원천 줄 전부(발주현황표·DC·토더·대상·동원·판매 등록)를 품목 → 센터로 모은다 */
  var CT=dtCenters(), ctrTd=function(r){ return ctrCell(CT, r.prodCd, isST ? '판매 '+(r.lbl||'') : (r.lbl||'(센터 없음)')); };
  var stk2=function(r){ var o=PV[r.prodCd||'(코드 없음)']; return o ? stkTd(o.stk)+aftTd(o) : stkE2(); };
  var dts=function(r){ var a=String(r.docNo||'').split('|'), o=d8(a[0]||''), d=d8(a[1]||''); if(isX){ var x=d8(r.docNo||''); o=(DT_TAB==='PE')?x:DT_SEL; d=(DT_TAB==='PE')?DT_SEL:x; }   /* 미리 출고·이 날 출고 탭 : docNo = 다른 쪽 날짜 하나 (2026-12-14 「헤더로 구분해줘」) */
    var df=(o && d && o!==d), st=df?' style="color:#1b6fb0;font-weight:700"':''; return '<td class="c"'+st+'>'+(o?d10(o):'')+'</td><td class="c"'+st+'>'+(d?d10(d):'')+'</td>'; };
  var rows=all.filter(function(r){ return !q || [r.docNo,r.lbl,r.bizNm,r.prodCd,r.prodNm].join(' ').toLowerCase().indexOf(q)>=0; })
     .sort(function(a,b){ return (isST ? String(a.docNo||'').localeCompare(String(b.docNo||'')) : 0) || String(a.lbl||'').localeCompare(String(b.lbl||'')) || String(a.bizNm||'').localeCompare(String(b.bizNm||'')) || String(a.prodCd||'').localeCompare(String(b.prodCd||'')); });
  if(!rows.length){ body.innerHTML='<tr><td colspan="'+nc+'" class="empty">'+(all.length?'찾는 줄이 없습니다.':'이 날짜에 '+esc(nmOf)+' 자료가 없습니다.')+'</td></tr>'; return; }
  var tq=0, tc=0, grp=null, gq=0, gc=0, gn=0;
  var sub=function(){ if(grp!==null && gn>1) h+='<tr style="background:#f3f7fa"><td class="c" colspan="'+(nc-(DT_OPEN?STK_N:0)-(isST?1:2))+'" style="font-weight:700;background:#f3f7fa">'+esc(grp)+' 소계</td>'+(isST?'':'<td style="font-weight:700;background:#f3f7fa">'+gc.toLocaleString()+'</td>')+'<td style="font-weight:700;background:#f3f7fa">'+fmtq(gq)+'</td>'+stkE2('#f3f7fa')+'</tr>'; };
  rows.forEach(function(r){
    var g=isST ? (r.docNo||'')+' '+(r.lbl||'') : (r.lbl||'');
    if(g!==grp){ sub(); grp=g; gq=0; gc=0; gn=0; }
    gq+=n(r.qty); gc+=n(r.cnt); gn++; tq+=n(r.qty); tc+=n(r.cnt);
    var neg=n(r.qty)<0 ? ' class="dn" title="반품(재고로 돌아옴)"' : '';
    h+= isST
      ? '<tr><td class="c cd">'+esc(r.docNo||'')+'</td><td class="l">'+esc(r.lbl||'')+'</td><td class="c cd">'+esc(r.prodCd||'')+'</td><td class="l">'+esc(r.prodNm||'')+'</td>'+ctrTd(r)+'<td'+neg+'>'+fmtq(r.qty)+'</td>'+stk2(r)+'</tr>'
      : '<tr><td class="c">'+esc(r.lbl||'')+'</td><td class="l">'+esc(r.bizNm||'')+'</td><td class="c cd">'+esc(r.prodCd||'')+'</td><td class="l">'+esc(r.prodNm||'')+'</td>'+ctrTd(r)+dts(r)+'<td>'+n(r.cnt).toLocaleString()+'</td><td'+neg+'>'+fmtq(r.qty)+'</td>'+stk2(r)+'</tr>';
  });
  sub();
  h+='<tr class="tot"><td class="c" colspan="'+(nc-(DT_OPEN?STK_N:0)-(isST?1:2))+'">'+esc(nmOf)+' 합계 '+rows.length.toLocaleString()+'줄</td>'+(isST?'':'<td>'+tc.toLocaleString()+'</td>')+'<td>'+fmtq(tq)+'</td>'+stkE2()+'</tr>';
  body.innerHTML=h;
}
/* ── 목록 ↔ 상세 가름 막대 (2026-12-14 「막대표시 축소 확대」) — 높이는 이 브라우저에 기억(localStorage) ── */
var SPLIT_KEY='konet.dayClose.listH';
function splitSaved(){ try{ return parseInt(localStorage.getItem(SPLIT_KEY)||'0',10)||0; }catch(e){ return 0; } }
function splitApply(h){   /* h = 0 → 처음 크기(스타일시트) */
  var c=document.getElementById('listCard');
  if(!h){ c.style.height=''; c.style.maxHeight=''; c.style.flex=''; return; }
  var max=Math.max(120, window.innerHeight-330);   /* 상세 머리줄 + 표 두세 줄은 남긴다 */ h=Math.max(70, Math.min(h, max));
  c.style.flex='0 0 auto'; c.style.maxHeight='none'; c.style.height=h+'px';
}
function splitSet(h){ splitApply(h); try{ if(h) localStorage.setItem(SPLIT_KEY, String(Math.round(document.getElementById('listCard').offsetHeight))); else localStorage.removeItem(SPLIT_KEY); }catch(e){} }
function splitStep(d){ splitSet(document.getElementById('listCard').offsetHeight + d*120); }
(function(){
  var bar=document.getElementById('split'), y0=0, h0=0, on=false;
  bar.addEventListener('pointerdown', function(e){ on=true; y0=e.clientY; h0=document.getElementById('listCard').offsetHeight; bar.classList.add('drag'); try{ bar.setPointerCapture(e.pointerId); }catch(x){} e.preventDefault(); });
  bar.addEventListener('pointermove', function(e){ if(on) splitApply(h0+(e.clientY-y0)); });
  var end=function(){ if(!on) return; on=false; bar.classList.remove('drag'); splitSet(document.getElementById('listCard').offsetHeight); };
  bar.addEventListener('pointerup', end); bar.addEventListener('pointercancel', end);
  bar.addEventListener('dblclick', function(){ splitSet(0); });
})();
/* ── 차이의 근거 (2026-12-14 「차이나는것은 이런근거로 보여주고」) — 그 줄 밑에 발주현황표 원본 줄 ↔ 정산서 원본 줄을 편다 ── */
function evToggle(tr, prodCd, dcCd, cols){
  var nx=tr.nextElementSibling;
  if(nx && nx.classList.contains('evrow')){ nx.parentNode.removeChild(nx); tr.classList.remove('open'); return; }
  if(!prodCd) return;
  tr.classList.add('open');
  var er=document.createElement('tr'); er.className='evrow'; er.innerHTML='<td colspan="'+cols+'"><span class="dim">근거를 불러오는 중…</span></td>';
  tr.parentNode.insertBefore(er, tr.nextSibling);
  var ask=function(dc, retry){
    post('/mangr/dayCloseEvid.do', 'dt='+encodeURIComponent(DT_SEL)+'&prodCd='+encodeURIComponent(prodCd)+'&dcCd='+encodeURIComponent(dc||''))
      .then(function(j){
        if(!er.parentNode) return;
        if(!j || j.result!=='OK'){ er.firstChild.innerHTML='<span class="warn">근거를 불러오지 못했습니다. '+esc((j&&j.msg)||'')+'</span>'; return; }
        if(!(j.data||[]).length && dc && retry){ ask('', false); return; }   /* 센터 코드로 못 찾으면 전 센터로 한 번 더 */
        er.firstChild.innerHTML=evHtml(j.data||[], prodCd);
      })
      .catch(function(e){ if(er.parentNode) er.firstChild.innerHTML='<span class="warn">조회 오류 — '+esc(e.message)+'</span>'; });
  };
  ask(dcCd, true);
}
/* 한 줄 풀이 — 원본 줄만 보고 말할 수 있는 것만 적는다(추정은 「~로 보입니다」) */
function evWhy(po, sm){
  var pq=po.reduce(function(t,r){ return t+n(r.qty); },0), sq=sm.reduce(function(t,r){ return t+n(r.qty); },0), d=Math.round((sq-pq)*100)/100, a=[];
  var rt=sm.filter(function(r){ return r.dlvType==='X'; }), poNo={}, poHasNo=false, poLast='', smLast='';
  po.forEach(function(r){ if(r.ordNo){ poNo[r.ordNo]=1; poHasNo=true; } if((r.regDttm||'')>poLast) poLast=r.regDttm||''; });
  sm.forEach(function(r){ if((r.regDttm||'')>smLast) smLast=r.regDttm||''; });
  a.push('발주현황표 <b>'+po.length+'줄 · '+fmtq(pq)+'</b> ↔ 정산서 <b>'+sm.length+'건 · 순수량 '+fmtq(sq)+'</b> → 차이 <b style="color:'+(d>0?'#1b6fb0':(d<0?'#c0392b':'#37475a'))+'">'+(d>0?'+':'')+fmtq(d)+'</b>');
  if(!sm.length) a.push('그 날 이 품목의 정산서 줄이 없습니다 — 정산서가 아직 안 왔거나, 실제로 안 나간(결품·취소) 발주입니다.');
  else if(!po.length) a.push('발주현황표에 이 품목 줄이 없습니다 — 발주현황표를 올린 뒤에 들어온 발주이거나, 그날 그 센터 발주현황표를 안 올린 경우입니다.');
  else {
    if(rt.length) a.push('정산서에 <b>반품(취소) '+rt.length+'건</b>이 있습니다 — 반품 줄은 돌아온 수량만큼 뺍니다(순수량 = 정산수량 그대로 −).');
    if(sm.length>po.length && d>0) a.push('정산서의 발주 건수('+sm.length+')가 발주현황표 줄('+po.length+')보다 많습니다 — 발주현황표'+(poLast?'(마지막 올린 때 '+esc(poLast)+')':'')+' 뒤에 <b>추가로 들어온 발주</b>로 보입니다.');
    if(d<0) a.push('정산서 수량이 발주보다 적습니다 — <b>결품·부분 출고·취소</b>로 덜 나간 것으로 보입니다.');
    if(poHasNo){ var miss=sm.filter(function(r){ return r.ordNo && !poNo[r.ordNo]; }).map(function(r){ return r.ordNo; }); if(miss.length) a.push('발주현황표에 없는 발주번호 : <span class="cd">'+esc(miss.join(', '))+'</span>'); }
    else if(sm.length) a.push('<span class="dim">발주현황표 줄에 발주번호가 비어 있어(마감 전에 받은 자료) 어느 발주가 어느 사업장 것인지는 번호로 맞출 수 없습니다.</span>');
  }
  if(d!==0 && sm.length) a.push('<span class="dim">재고는 정산서 수량('+fmtq(sq)+')으로 빠집니다.</span>');
  return a.join('<br>');
}
function evHtml(rows, prodCd){
  var po=rows.filter(function(r){ return r.src==='PO'; }), sm=rows.filter(function(r){ return r.src==='SM'; }), poNo={}, poHasNo=false;
  po.forEach(function(r){ if(r.ordNo){ poNo[r.ordNo]=1; poHasNo=true; } });
  var pq0=po.reduce(function(t,r){ return t+n(r.qty); },0), sq0=sm.reduce(function(t,r){ return t+n(r.qty); },0), d0=Math.round((sq0-pq0)*100)/100;
  var h='<div class="evtip"><span class="chip">💡 차이 '+(d0>0?'+':'')+fmtq(d0)+' 풀이 — 마우스를 대면 보입니다</span><div class="evwhy">'+evWhy(po, sm)+'</div></div><div class="evwrap">';
  h+='<div class="evbox"><h4>📋 발주현황표 원본 줄 <span class="dim" style="font-weight:400">('+esc(prodCd)+')</span></h4><table><tr><th>물류센터</th><th>사업장</th><th>발주번호</th><th>구분</th><th>출고일자</th><th>납기일자</th><th>수량</th><th>올린 때</th></tr>';
  var dd=function(v){ v=d8(v||''); return v.length===8 ? v.slice(0,4)+'-'+v.slice(4,6)+'-'+v.slice(6,8) : '<span class="dim">—</span>'; };
  if(!po.length) h+='<tr><td colspan="8" class="c dim">줄 없음</td></tr>';
  var pq=0; po.forEach(function(r){ pq+=n(r.qty); h+='<tr><td class="c">'+esc(r.dcNm)+'</td><td class="l">'+esc(r.bizNm)+'</td><td class="c cd">'+(r.ordNo?esc(r.ordNo):'<span class="dim">(비어 있음)</span>')+'</td><td class="c">'+(r.kind==='DC'?'DC 발주':'발주현황표')+'</td><td class="c">'+dd(r.shpoutDt)+'</td><td class="c">'+dd(r.dlvDt)+'</td><td>'+fmtq(r.qty)+'</td><td class="c dim">'+esc(r.regDttm||'')+'</td></tr>'; });
  if(po.length) h+='<tr class="sum"><td class="c" colspan="6">합계 '+po.length+'줄</td><td>'+fmtq(pq)+'</td><td></td></tr>';
  h+='</table></div>';
  h+='<div class="evbox"><h4>🧾 정산서 원본 줄</h4><table><tr><th>물류센터</th><th>발주번호</th><th>출고일자</th><th>납기일자</th><th>발주량</th><th>정산수량</th><th>구분</th><th>순수량</th><th>올린 때</th></tr>';
  if(!sm.length) h+='<tr><td colspan="9" class="c dim">줄 없음</td></tr>';
  var sq=0; sm.forEach(function(r){ sq+=n(r.qty); var x=(r.dlvType==='X'), only=(poHasNo && r.ordNo && !poNo[r.ordNo]);
    h+='<tr'+(only?' class="only" title="발주현황표에 없는 발주번호"':'')+'><td class="c">'+esc(r.dcNm)+'</td><td class="c cd">'+esc(r.ordNo||'')+'</td><td class="c">'+dd(r.shpoutDt)+'</td><td class="c">'+dd(r.dlvDt)+'</td><td>'+fmtq(r.ordQty)+'</td><td'+(n(r.outQty)<0?' style="color:#c0392b"':'')+'>'+fmtq(r.outQty)+'</td><td class="c">'+(x?'<span class="rs O">반품(X)</span>':'정상')+'</td><td><b>'+fmtq(r.qty)+'</b></td><td class="c dim">'+esc(r.regDttm||'')+'</td></tr>'; });
  if(sm.length) h+='<tr class="sum"><td class="c" colspan="7">합계 '+sm.length+'건</td><td>'+fmtq(sq)+'</td><td></td></tr>';
  h+='</table></div></div>';
  return h;
}
/* 정산서 누락 조회 화면을 이 날짜로 연다 — 그 화면이 window.parent.konetSettleGapRange 를 읽는다(settleGap.jsp takeRange) */
function goGap(){
  try{
    var P=window.parent, el=P.document.querySelector('.mi[data-key="settleGap"]');
    P.konetSettleGapRange={ fr:DT_SEL, to:DT_SEL, tab:'Q' };
    P.logiFrame('settleGap', CTX+'/mangr/settleGap.do', el);
  }catch(e){ _alertBox('정산서 누락 조회 화면을 열지 못했습니다 — 메뉴(매출 관리 ▸ 정산서 누락 조회)에서 이 날짜로 조회해 주세요.',{icon:'ℹ️'}); }
}

/* 처음 기간 = 이번 달 1일 ~ 사흘 뒤(내일·모레 납기분이 미리 올라와 있다). 시작일이 이번 달 안이면 서버 응답 뒤에도 그대로 둔다 — 앞 날짜는 「기존 방식」으로 보인다 */
(function(){
  var t=new Date(), f=new Date(t.getFullYear(), t.getMonth(), 1), e=new Date(t.getFullYear(), t.getMonth(), t.getDate()+3);
  document.getElementById('frDt').value=ymd(f); document.getElementById('toDt').value=ymd(e);
})();
window.konetShown=function(){ if(Date.now()-_shownAt<3000) return; _shownAt=Date.now(); load(); };
_shownAt=Date.now(); load();
</script>
</body>
</html>
