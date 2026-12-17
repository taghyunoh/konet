<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>창고별 입고현황</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<script src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<script src="${pageContext.request.contextPath}/assets/vendor/xlsx-js-style/xlsx.bundle.js"></script>
<!--
  창고별 입고현황 (2026-12-17 신설 — 사용자 「창고별 입고현황 메뉴추가」) — 창고별재고관리 ▸ 창고별 입고현황. 셸 iframe(logiFrame).
  · 원천 = 재고 원장(TBL_STOCK_LEDGER) — 매입 입고(PURCH I) · 매입 반품(PURCH R, 수량 음수) · 고르면 창고 이동으로 들어온 쪽(MOVE, 수량 양수).
    서버 /prod/whInList.do (selectWhInList) — 반품 금액은 음수로 온다.
  · 보기 둘 : 「입고 내역」(줄마다 — 입고일·창고·구분·전표·거래처·품목·수량·단가·금액) / 「품목별 합계」(품목 × 창고 수량 칸 + 합계·금액).
  · 창고 골라 보기·위 창고 카드 누르기 = 창고별 재고현황과 같은 규칙(전체 / 사업장 전체 / 창고 하나).
  · 엑셀 = 지금 보기 그대로, 창고별 재고현황과 같은 서식(제목·조건 줄·하늘색 머리·테두리·합계 줄).
-->
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 16px; }
  h2{ margin:0 0 4px; font-size:20px; }
  .sub{ color:#6b7a89; margin-bottom:12px; font-size:12.5px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .sub b{ color:var(--teal); }
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; margin-bottom:12px; }
  .bar input[type=text], .bar input[type=date], .bar select{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; background:#fff; }
  .bar label.ck{ display:flex; align-items:center; gap:5px; font-size:13px; color:#37475a; cursor:pointer; white-space:nowrap; }
  .btn{ height:34px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 12px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; }
  .btn:hover{ border-color:var(--teal); }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .seg{ display:inline-flex; border:1px solid var(--bd); border-radius:7px; overflow:hidden; }
  .seg button{ height:32px; border:0; background:#fff; padding:0 12px; font-size:13px; font-weight:700; color:#37475a; cursor:pointer; }
  .seg button+button{ border-left:1px solid var(--bd); }
  .seg button.on{ background:#1b4f86; color:#fff; }
  .cnt{ margin-left:auto; color:#37475a; font-size:13.5px; font-weight:700; background:#eef4f2; border:1px solid #cfe0da; border-radius:14px; padding:5px 13px; white-space:nowrap; }
  .cnt b{ color:var(--teal); font-weight:800; }
  .kpis{ display:flex; gap:10px; flex-wrap:wrap; margin-bottom:12px; }
  .kpi{ background:#fff; border:1px solid var(--bd); border-radius:10px; padding:8px 14px; min-width:150px; }
  .kpi .l{ font-size:11.5px; color:#6b7a89; font-weight:700; }
  .kpi .v{ font-size:19px; font-weight:800; color:#1f2a37; font-variant-numeric:tabular-nums; }
  .kpi .s{ font-size:11.5px; color:#4a5a6b; font-variant-numeric:tabular-nums; }
  .kpi.whk{ cursor:pointer; }
  .kpi.whk:hover{ border-color:#7fa8d6; }
  .kpi.pick{ border:2px solid #1b4f86; background:#eef5fd; padding:7px 13px; }
  .kpi.dimk{ opacity:.5; }
  .kpi.tot{ border-color:#9fcfc5; background:#f6fbfa; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; overflow:auto; max-height:calc(100vh - 250px); }
  table.g{ border-collapse:collapse; width:100%; font-size:13.5px; }
  table.g th{ background:#eaf2f0; color:#125a4e; font-weight:600; font-size:12.5px; border-bottom:1px solid #cfe0da; border-right:1px solid #d8e6e1; padding:8px 9px; text-align:center; position:sticky; top:0; z-index:2; white-space:nowrap; }
  table.g th:last-child, table.g td:last-child{ border-right:none; }
  table.g td{ border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5; padding:6px 9px; vertical-align:middle; text-align:center; }
  table.g td.l{ text-align:left; }
  table.g td.r{ text-align:right; font-variant-numeric:tabular-nums; white-space:nowrap; }
  table.g td.code{ font-weight:600; white-space:nowrap; }
  table.g td.d{ white-space:nowrap; font-weight:700; color:#2c3e50; }
  table.g tr:hover td{ background:#e3eefb; }
  table.g tbody tr.rsel td{ background:#dceafa !important; color:#14324f !important; font-weight:700; border-top:1px solid #7fa3cc; border-bottom:1px solid #7fa3cc; }
  table.g tbody tr.rsel td:first-child{ box-shadow:inset 4px 0 0 #4a78ad; }
  table.g tbody tr[data-k]{ cursor:pointer; }
  table.g tr.tot td{ background:#eef4f2; font-weight:800; position:sticky; top:37px; z-index:1; }
  table.g tr.day td{ background:#f7fafc; color:#2c4a68; font-weight:700; font-size:12.5px; text-align:left; }
  td.neg, .neg{ color:var(--red); font-weight:800; }
  td.zero{ color:#b8c2cc; }
  .gb{ display:inline-block; padding:0 7px; border-radius:9px; font-size:11.5px; font-weight:800; white-space:nowrap; }
  .gb.in{ background:#e3f4ee; color:#137a6c; border:1px solid #b5ddd0; }
  .gb.rt{ background:#fdeeed; color:#b03a2e; border:1px solid #f1c4bf; }
  .gb.mv{ background:#e8f1fb; color:#1b4f86; border:1px solid #b9d2ee; }
  .whn{ font-weight:700; color:#1b4f86; white-space:nowrap; }
  .empty{ padding:40px; text-align:center; color:#8a98a8; }
</style>
</head>
<body>
<div class="wrap">
  <h2>📥 창고별 입고현황</h2>
  <div class="sub"><span title="재고 원장의 매입 입고·매입 반품(반품은 수량·금액이 음수)을 입고 창고별로 봅니다. 「창고 이동 입고」를 켜면 다른 창고에서 옮겨 들어온 수량도 더합니다.">기간 안 <b>매입 입고</b> · <b>매입 반품</b>(음수) · <b>창고 이동 입고</b>를 창고별로 — 위 창고 카드를 누르면 그 창고만</span></div>
  <div class="bar">
    <input type="date" id="inFrom" title="입고일 시작">
    <span style="color:#8a98a8">~</span>
    <input type="date" id="inTo" title="입고일 끝">
    <button class="btn" onclick="prdSet(0)" title="이번 달 1일 ~ 오늘">이번 달</button>
    <button class="btn" onclick="prdSet(-1)" title="지난 달 1일 ~ 말일">지난 달</button>
    <button class="btn btn-teal" onclick="load()">🔍 조회</button>
    <select id="whSel" onchange="render()" title="볼 창고 — 전체 / 사업장 전체 / 창고 하나. 위의 창고 카드를 눌러도 됩니다."><option value="">전체 창고</option></select>
    <label class="ck"><input type="checkbox" id="gbIn" checked onchange="render()"> 매입</label>
    <label class="ck" style="color:#b03a2e"><input type="checkbox" id="gbRt" checked onchange="render()"> 반품</label>
    <label class="ck" style="color:#1b4f86" title="다른 창고에서 옮겨 들어온 수량(창고 관리 ▸ 창고 이동). 켜고 끄면 다시 조회합니다."><input type="checkbox" id="gbMv" checked onchange="load()"> 창고 이동 입고</label>
    <input type="text" id="q" placeholder="품목코드 · 품목명 · 거래처" title="글자를 치면 그 글자가 들어간 줄만 남깁니다(품목코드·품목명·거래처·전표번호)" style="width:200px" oninput="render()">
    <span class="seg" id="viewSeg"><button type="button" data-v="d" class="on" onclick="viewSet('d')">입고 내역</button><button type="button" data-v="p" onclick="viewSet('p')">품목별 합계</button></span>
    <button class="btn" onclick="excel()">📥 엑셀</button>
    <span class="cnt" id="cnt">—</span>
  </div>
  <div class="kpis" id="kpis"></div>
  <div class="card"><table class="g" id="grid"><thead id="head"></thead><tbody id="body"><tr><td class="empty">조회 중…</td></tr></tbody></table></div>
</div>
<script>
var CTX='${pageContext.request.contextPath}';
var _wh=[], _rows=[], _view='d', _sel='', _shown=[];
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmt(v){ return Math.round(n(v)).toLocaleString(); }
function numTd(v, cls){ var x=Math.round(n(v)); return '<td class="r'+(x<0?' neg':(x===0?' zero':''))+(cls?' '+cls:'')+'">'+(x===0?'-':x.toLocaleString())+'</td>'; }
function post(url, body){ return fetch(CTX+url,{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, body:body }); }
function ymdDash(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
function dShow(d){ d=(''+(d||'')).replace(/-/g,''); if(d.length<8) return d; var dt=new Date(+d.slice(0,4), +d.slice(4,6)-1, +d.slice(6,8)); return d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8)+' ('+'일월화수목금토'.charAt(dt.getDay())+')'; }
/* 기간 — 0 = 이번 달 1일 ~ 오늘, -1 = 지난 달 1일 ~ 말일 */
function prdSet(k){
  var t=new Date(), fr, to;
  if(k===0){ fr=new Date(t.getFullYear(), t.getMonth(), 1); to=t; }
  else { fr=new Date(t.getFullYear(), t.getMonth()-1, 1); to=new Date(t.getFullYear(), t.getMonth(), 0); }
  document.getElementById('inFrom').value=ymdDash(fr); document.getElementById('inTo').value=ymdDash(to); load();
}
var _seq=0;
function load(){
  var fr=document.getElementById('inFrom').value, to=document.getElementById('inTo').value, my=++_seq;
  if(!fr || !to){ _alertBox('입고일 기간을 넣어 주세요.',{icon:'⚠️'}); return; }
  if(fr>to){ _alertBox('시작일이 끝일보다 뒤입니다.',{icon:'⚠️'}); return; }
  document.getElementById('body').innerHTML='<tr><td class="empty">조회 중…</td></tr>';
  post('/prod/whInList.do','frDt='+encodeURIComponent(fr)+'&toDt='+encodeURIComponent(to)+'&inclMove='+(document.getElementById('gbMv').checked?'Y':'N'))
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .then(function(j){ if(my!==_seq) return;
      if(!j || j.result!=='OK'){ document.getElementById('body').innerHTML='<tr><td class="empty">'+esc((j&&j.msg)||(j&&j.result==='LOGIN'?'다시 로그인해 주세요.':'조회하지 못했습니다.'))+'</td></tr>'; return; }
      _wh=j.wh||[]; _rows=(j.data||[]).map(function(r){ r.trxDt=(''+(r.trxDt||'')).replace(/-/g,''); r.qty=n(r.qty); r.amt=n(r.amt); r.unitPrice=n(r.unitPrice); return r; });
      whSelFill(); render(); })
    .catch(function(e){ if(my!==_seq) return; document.getElementById('body').innerHTML='<tr><td class="empty">조회하지 못했습니다 — '+esc(e.message)+'</td></tr>'; });
}
/* 구분 — 매입(I) · 반품(R) · 창고 이동(MOVE) */
function gbOf(r){ return r.refGb==='MOVE' ? 'mv' : (r.ioGb==='R' || r.qty<0 ? 'rt' : 'in'); }
function gbTag(g){ return g==='mv' ? '<span class="gb mv">이동 입고</span>' : (g==='rt' ? '<span class="gb rt">반품</span>' : '<span class="gb in">매입</span>'); }
function whNmOf(cd){ var w=_wh.filter(function(x){ return x.whCd===cd; })[0]; return w ? w.whNm : (cd||'창고 없음'); }
/* 창고 칸 — 사용 중인 창고 + 자료에만 있는 창고 */
function whCols(){
  var seen={}, cols=[];
  _wh.forEach(function(w){ if(w.useYn==='Y'){ cols.push(w); seen[w.whCd]=1; } });
  _rows.forEach(function(r){ if(!seen[r.whCd]){ var w=_wh.filter(function(x){ return x.whCd===r.whCd; })[0]; cols.push(w||{ whCd:r.whCd, whNm:r.whCd||'창고 없음' }); seen[r.whCd]=1; } });
  return cols;
}
function whSelFill(){
  var e=document.getElementById('whSel'), cols=whCols(), keep=e.value, g={}, ord=[], h='<option value="">전체 창고</option>';
  var one=function(w){ return '<option value="'+esc(w.whCd)+'">'+esc(w.whNm)+(w.defaultYn==='Y'?' ★':'')+'</option>'; };
  if(cols.some(function(w){ return w.siteNm; })){
    cols.forEach(function(w){ var k=w.siteNm||''; if(!g[k]){ g[k]=[]; ord.push(k); } g[k].push(w); });
    h+=ord.map(function(k){ return '<optgroup label="'+esc(k||'사업장 없음')+'">'+(k && g[k].length>1 ? '<option value="S:'+esc(k)+'">'+esc(k)+' 전체 ('+g[k].length+'개 창고)</option>' : '')+g[k].map(one).join('')+'</optgroup>'; }).join('');
  } else h+=cols.map(one).join('');
  e.innerHTML=h; e.value=keep; if(e.value!==keep) e.value='';
}
function whSelSet(cols){
  var v=document.getElementById('whSel').value; if(!v) return null;
  var set={}, cnt=0;
  cols.forEach(function(w){ if(v.indexOf('S:')===0 ? (w.siteNm||'')===v.slice(2) : w.whCd===v){ set[w.whCd]=1; cnt++; } });
  return cnt ? set : null;
}
function whPick(cd){ var e=document.getElementById('whSel'); e.value=(e.value===cd) ? '' : cd; if(e.value!==cd && e.value!=='') e.value=''; render(); }
function viewSet(v){ _view=v; _sel=''; [].forEach.call(document.querySelectorAll('#viewSeg button'), function(b){ b.classList.toggle('on', b.getAttribute('data-v')===v); }); render(); }
/* 보이는 줄 — 구분 체크 · 찾기 글자 (창고는 따로 : 카드 숫자는 창고 선택과 무관하게 전 창고) */
function baseRows(){
  var on={ in:document.getElementById('gbIn').checked, rt:document.getElementById('gbRt').checked, mv:document.getElementById('gbMv').checked };
  var q=(document.getElementById('q').value||'').trim().toLowerCase();
  return _rows.filter(function(r){ if(!on[gbOf(r)]) return false;
    if(q && (r.prodCd+' '+r.prodNm+' '+(r.vendorNm||'')+' '+r.refNo).toLowerCase().indexOf(q)<0) return false; return true; });
}
function render(){
  var cols=whCols(), vs=whSelSet(cols), base=baseRows();
  var rows=vs ? base.filter(function(r){ return vs[r.whCd]; }) : base;
  /* 창고 카드 — 창고마다 입고 수량 · 금액 · 전표 수 (구분 체크·찾기는 따르고, 창고 선택은 안 따른다) */
  var K={}; cols.forEach(function(w){ K[w.whCd]={ q:0, a:0, s:{} }; });
  base.forEach(function(r){ var k=K[r.whCd]; if(!k) return; k.q+=r.qty; k.a+=r.amt; k.s[r.refNo||('#'+r.seq)]=1; });
  var tq=0, ta=0, ts={}; rows.forEach(function(r){ tq+=r.qty; ta+=r.amt; ts[r.refNo||('#'+r.seq)]=1; });
  var v=document.getElementById('whSel').value;
  document.getElementById('kpis').innerHTML=cols.map(function(w){ var k=K[w.whCd], pk=(v===w.whCd), dim=vs && !vs[w.whCd];
      return '<div class="kpi whk'+(pk?' pick':'')+(dim?' dimk':'')+'" onclick="whPick(\''+esc(w.whCd)+'\')" title="누르면 이 창고만 — 다시 누르면 전체">'
        +'<div class="l">'+esc(w.whNm)+(w.defaultYn==='Y'?' · 기본':'')+(w.hqYn==='Y'?' · 본사':'')+'</div>'
        +'<div class="v'+(k.q<0?' neg':'')+'">'+fmt(k.q)+' <span style="font-size:11px;color:#6b7a89">EA</span></div>'
        +'<div class="s">'+fmt(k.a)+'원 · 전표 '+Object.keys(k.s).length+'</div></div>'; }).join('')
    +'<div class="kpi tot"><div class="l">'+(vs?'고른 창고 합계':'합계')+'</div><div class="v'+(tq<0?' neg':'')+'">'+fmt(tq)+' <span style="font-size:11px;color:#6b7a89">EA</span></div><div class="s">'+fmt(ta)+'원 · 전표 '+Object.keys(ts).length+'</div></div>';
  if(_view==='p') renderProd(rows, cols, vs); else renderDetail(rows);
  document.getElementById('cnt').innerHTML=(_view==='p' ? '품목 <b>'+_shown.length.toLocaleString()+'</b>' : '줄 <b>'+rows.length.toLocaleString()+'</b>')
    +' · 전표 <b>'+Object.keys(ts).length+'</b>';
}
/* 입고 내역 — 날짜마다 머리줄(그날 수량·금액) 뒤에 줄 */
function renderDetail(rows){
  _shown=rows;
  document.getElementById('head').innerHTML='<tr><th>입고일</th><th>창고</th><th>구분</th><th>전표번호</th><th>거래처 / 보낸 창고</th><th>품목코드</th><th>품목명</th><th>규격</th><th>수량</th><th>단가</th><th>금액</th><th>비고</th></tr>';
  if(!rows.length){ document.getElementById('body').innerHTML='<tr><td class="empty" colspan="12">이 기간·조건에 입고가 없습니다.</td></tr>'; return; }
  var tq=0, ta=0; rows.forEach(function(r){ tq+=r.qty; ta+=r.amt; });
  var h='<tr class="tot"><td colspan="8" style="text-align:left">합계 ('+rows.length.toLocaleString()+'줄)</td>'+numTd(tq)+'<td></td>'+numTd(ta)+'<td></td></tr>';
  var day='', dq={}, da={};
  rows.forEach(function(r){ dq[r.trxDt]=(dq[r.trxDt]||0)+r.qty; da[r.trxDt]=(da[r.trxDt]||0)+r.amt; });
  rows.forEach(function(r){
    if(r.trxDt!==day){ day=r.trxDt; h+='<tr class="day"><td colspan="12">📅 '+esc(dShow(day))+' &nbsp; <span style="color:#4a5a6b;font-weight:600">수량 '+fmt(dq[day])+' · 금액 '+fmt(da[day])+'원</span></td></tr>'; }
    var g=gbOf(r), k='d'+r.seq;
    h+='<tr data-k="'+k+'"'+(_sel===k?' class="rsel"':'')+'><td class="d">'+esc(dShow(r.trxDt).slice(5))+'</td><td><span class="whn">'+esc(whNmOf(r.whCd))+'</span></td><td>'+gbTag(g)+'</td>'
      +'<td style="white-space:nowrap">'+esc(r.refNo)+'</td>'
      +'<td class="l">'+(g==='mv' ? '← '+esc(whNmOf(r.fromWh)) : esc(r.vendorNm||''))+'</td>'
      +'<td class="code">'+esc(r.prodCd)+'</td><td class="l">'+esc(r.prodNm)+'</td><td class="l" style="color:#6b7a89">'+esc(r.spec||'')+'</td>'
      +numTd(r.qty)+'<td class="r">'+(g==='mv'||!r.unitPrice?'':fmt(r.unitPrice))+'</td>'+(g==='mv'?'<td></td>':numTd(r.amt))+'<td class="l" style="color:#6b7a89">'+esc(r.remark||'')+'</td></tr>'; });
  document.getElementById('body').innerHTML=h;
}
/* 품목별 합계 — 품목 × 창고 수량 칸 + 합계 수량 · 금액 · 입고 횟수 */
function prodGroups(rows){
  var m={}, ord=[];
  rows.forEach(function(r){ var g=m[r.prodCd]; if(!g){ g=m[r.prodCd]={ prodCd:r.prodCd, prodNm:r.prodNm, spec:r.spec, q:{}, tot:0, amt:0, cnt:0 }; ord.push(g); }
    g.q[r.whCd]=(g.q[r.whCd]||0)+r.qty; g.tot+=r.qty; g.amt+=r.amt; g.cnt++; });
  ord.sort(function(a,b){ return b.tot-a.tot || (a.prodCd<b.prodCd?-1:1); });
  return ord;
}
function renderProd(rows, cols, vs){
  var vc=vs ? cols.filter(function(w){ return vs[w.whCd]; }) : cols, G=prodGroups(rows); _shown=G;
  document.getElementById('head').innerHTML='<tr><th>품목코드</th><th>품목명</th><th>규격</th>'+vc.map(function(w){ return '<th>'+esc(w.whNm)+(w.defaultYn==='Y'?' ★':'')+'</th>'; }).join('')+'<th>합계 수량</th><th>금액</th><th>입고 횟수</th></tr>';
  var nc=6+vc.length;
  if(!G.length){ document.getElementById('body').innerHTML='<tr><td class="empty" colspan="'+nc+'">이 기간·조건에 입고가 없습니다.</td></tr>'; return; }
  var T={}, tt=0, ta=0, tc=0; G.forEach(function(g){ vc.forEach(function(w){ T[w.whCd]=(T[w.whCd]||0)+(g.q[w.whCd]||0); }); tt+=g.tot; ta+=g.amt; tc+=g.cnt; });
  var h='<tr class="tot"><td colspan="3" style="text-align:left">합계 ('+G.length.toLocaleString()+'품목)</td>'+vc.map(function(w){ return numTd(T[w.whCd]); }).join('')+numTd(tt)+numTd(ta)+numTd(tc)+'</tr>';
  G.forEach(function(g){ var k='p'+g.prodCd;
    h+='<tr data-k="'+esc(k)+'"'+(_sel===k?' class="rsel"':'')+'><td class="code">'+esc(g.prodCd)+'</td><td class="l">'+esc(g.prodNm)+'</td><td class="l" style="color:#6b7a89">'+esc(g.spec||'')+'</td>'
      +vc.map(function(w){ return numTd(g.q[w.whCd]); }).join('')+numTd(g.tot,'b')+numTd(g.amt)+numTd(g.cnt)+'</tr>'; });
  document.getElementById('body').innerHTML=h;
}
/* 줄 누르기 = 고르기(파랑) · 다시 누르면 풀기 */
document.getElementById('body').addEventListener('click', function(e){ var tr=e.target && e.target.closest ? e.target.closest('tr[data-k]') : null; if(!tr) return;
  var k=tr.getAttribute('data-k'); _sel=(_sel===k) ? '' : k;
  [].forEach.call(document.querySelectorAll('#body tr[data-k]'), function(t){ t.classList.toggle('rsel', t.getAttribute('data-k')===_sel); }); });
/* ── 엑셀 — 창고별 재고현황과 같은 서식(제목 · 조건 줄 · 하늘색 머리 · 테두리 · 합계 줄) ── */
function xlWch(v){ var w=0; String(v==null?'':v).split('').forEach(function(ch){ w+=(ch.charCodeAt(0)>255?1.8:1); }); return w; }
function xlSheet(LIB, title, cond, head, body, tot, o){
  var N=head.length, E=function(k){ var a=[]; for(var i=0;i<k;i++) a.push(''); return a; };
  var bd={ style:'thin', color:{ rgb:'000000' } }, box={ top:bd, bottom:bd, left:bd, right:bd };
  var aoa=[ [title].concat(E(N-1)), E(N), [cond].concat(E(N-1)), head ], kinds=['t','t','p','h'], W=head.map(function(h){ return xlWch(h)+2; });
  body.forEach(function(r){ aoa.push(r); kinds.push('row'); r.forEach(function(v,i){ if(typeof v==='string') W[i]=Math.max(W[i], Math.min(48, xlWch(v)+2)); }); });
  if(tot){ aoa.push(tot); kinds.push('tot'); }
  var ws=LIB.utils.aoa_to_sheet(aoa);
  if(!LIB.utils.encode_cell) return ws;
  for(var r=0;r<aoa.length;r++){ var k=kinds[r];
    for(var c=0;c<N;c++){ var ref=LIB.utils.encode_cell({ r:r, c:c }); if(!ws[ref]) ws[ref]={ t:'s', v:'' };
      var st={ font:{ name:'굴림', sz:9 }, alignment:{ vertical:'center', wrapText:true } };
      if(k==='t'){ st.font={ name:'굴림', sz:17, bold:true }; st.alignment.horizontal='center'; }
      else if(k==='p'){ st.alignment.horizontal='left'; st.border={ bottom:bd }; }
      else if(k==='h'){ st.font.bold=true; st.alignment.horizontal='center'; st.fill={ fgColor:{ rgb:'D9EDF7' } }; st.border=box; }
      else { st.border=box; st.fill={ fgColor:{ rgb:(k==='tot'?'FCF8E3':'FFFFFF') } }; if(k==='tot') st.font.bold=true;
        st.alignment.horizontal=(o.num && o.num[c]) ? 'right' : ((o.left||[]).indexOf(c)>=0 ? 'left' : 'center');
        if(ws[ref].t==='n' && o.num && o.num[c]){ ws[ref].z=o.num[c]; if(ws[ref].v<0){ st.font.color={ rgb:'C0392B' }; st.font.bold=true; } } }
      ws[ref].s=st; } }
  ws['!merges']=[ { s:{ r:0, c:0 }, e:{ r:1, c:N-1 } }, { s:{ r:2, c:0 }, e:{ r:2, c:N-1 } } ];
  ws['!cols']=W.map(function(w,i){ return { wch:(o.num && o.num[i] ? Math.max(w, 9) : w) }; });
  ws['!rows']=aoa.map(function(x,i){ return { hpt:(i<2?18.75:16.5) }; });
  return ws;
}
function excel(){
  var LIB=(window.XLSX && window.XLSX.utils) ? window.XLSX : (window.parent && window.parent.XLSX);
  if(!LIB){ _alertBox('엑셀 도구를 아직 못 불러왔습니다. 잠시 뒤 다시 눌러 보세요.',{icon:'⚠️'}); return; }
  if(!_shown.length){ _alertBox('내보낼 자료가 없습니다.',{icon:'⚠️'}); return; }
  var cols=whCols(), vs=whSelSet(cols), vc=vs ? cols.filter(function(w){ return vs[w.whCd]; }) : cols, QF='#,##0', head, body, tot, num={}, left, i;
  var fr=document.getElementById('inFrom').value, to=document.getElementById('inTo').value;
  var gbs=[document.getElementById('gbIn').checked?'매입':'', document.getElementById('gbRt').checked?'반품':'', document.getElementById('gbMv').checked?'창고 이동 입고':''].filter(Boolean).join('·');
  var q=(document.getElementById('q').value||'').trim();
  var cond='입고일 : '+fr+' ~ '+to+'   (창고 : '+(vs ? vc.map(function(w){ return w.whNm; }).join(' · ') : '전체 창고')+' · 구분 : '+(gbs||'없음')+(q?' · 찾기 : '+q:'')+')';
  if(_view==='p'){
    head=['품목코드','품목명','규격'].concat(vc.map(function(w){ return w.whNm; })).concat(['합계 수량','금액','입고 횟수']);
    var T=vc.map(function(){ return 0; }), tt=0, ta=0, tc=0;
    body=_shown.map(function(g){ var a=[g.prodCd, g.prodNm, g.spec||''].concat(vc.map(function(w,j){ var x=Math.round(g.q[w.whCd]||0); T[j]+=x; return x; }));
      tt+=Math.round(g.tot); ta+=Math.round(g.amt); tc+=g.cnt; return a.concat([Math.round(g.tot), Math.round(g.amt), g.cnt]); });
    tot=['합 계', _shown.length.toLocaleString()+'품목', ''].concat(T).concat([tt, ta, tc]);
    for(i=3;i<head.length;i++) num[i]=QF; left=[1,2];
  } else {
    head=['입고일','창고','구분','전표번호','거래처 / 보낸 창고','품목코드','품목명','규격','수량','단가','금액','비고'];
    var sq=0, sa=0;
    body=_shown.map(function(r){ var g=gbOf(r); sq+=Math.round(r.qty); if(g!=='mv') sa+=Math.round(r.amt);
      return [dShow(r.trxDt).slice(0,10), whNmOf(r.whCd), g==='mv'?'이동 입고':(g==='rt'?'반품':'매입'), r.refNo, g==='mv' ? '← '+whNmOf(r.fromWh) : (r.vendorNm||''),
        r.prodCd, r.prodNm, r.spec||'', Math.round(r.qty), (g==='mv'||!r.unitPrice)?'':Math.round(r.unitPrice), g==='mv'?'':Math.round(r.amt), r.remark||'']; });
    tot=['합 계', _shown.length.toLocaleString()+'줄', '', '', '', '', '', '', sq, '', sa, ''];
    num={8:QF, 9:QF, 10:QF}; left=[4,6,7,11];
  }
  var ws=xlSheet(LIB, '[창고별 입고현황]', cond, head, body, tot, { num:num, left:left });
  var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb, ws, _view==='p'?'품목별합계':'입고내역');
  LIB.writeFile(wb, '창고별입고현황_'+(_view==='p'?'품목별_':'')+fr.replace(/-/g,'')+'_'+to.replace(/-/g,'')+(vs?'_'+vc.map(function(w){ return w.whCd; }).join('+'):'')+'.xlsx');
}
/* 셸이 다시 보여 줄 때 — 다시 읽는다(다른 화면에서 매입을 넣었을 수 있다) */
window.konetShown=function(){ load(); };
prdSet(0);
</script>
</body>
</html>
