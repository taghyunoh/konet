<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>창고이동관리</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창 — 브라우저 alert 금지 --%>
<script src="${pageContext.request.contextPath}/asset/js/ui-datenav.js?v=20261208"></script>
<!--
  창고 이동 (품목별) — 2026-12-17 신설. 창고별재고관리 ▸ 창고 이동. 셸 iframe(logiFrame · panel-whMove).
  사용자 「매입발생은 처음 창고지정으로 끝나고(최초 창고수정까지는 가능) 그 후 창고이동(수량이동)은 별도 화면 관리로 · 품목별 관리가 필요함
          (여러 번 창고이동 입고 처리하려면 매입등록에서 하는 것은 무리)」
  · 왼쪽 = 품목 목록(품목 × 창고 현재고 — /prod/whStockList.do 한 번). 찾기 · 「기본창고 밖에 재고가 있는 품목만」.
  · 오른쪽 = 고른 품목 : 창고별 재고 칩(누르면 보내는 창고) → 이동 등록(일자 · 보내는 창고 → 받는 창고 · 수량 · 비고) → 그 품목의 입고·이동 이력(취소).
    품목을 안 골랐으면 최근 창고 이동 전체.
  · 저장 = 창고 관리의 창고 이동과 같은 길(/prod/stockMoveSave.do — 원장 A 행 한 쌍 REF_GB='MOVE'). 전체 재고는 그대로, 창고별 숫자만 옮겨진다.
  · 다른 화면에서 품목을 넘길 때 : parent.konetWhMoveProd='품목코드' 를 두고 이 메뉴를 연다(konetShown 이 집는다).
-->
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; --blue:#1b4f86; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; height:100%; }
  body{ font-family:'Pretendard Variable','Pretendard','맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:10px 11px 10px; height:100%; display:flex; flex-direction:column; }
  h2{ margin:0 0 6px; font-size:19px; }
  h2 small{ font-size:12.5px; font-weight:500; color:#5a6b7a; margin-left:10px; }
  .main{ flex:1 1 0; min-height:0; display:flex; gap:10px; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; display:flex; flex-direction:column; min-height:0; }
  .lf{ flex:0 0 clamp(480px, 46%, 860px); }
  .rt{ flex:1 1 0; min-width:0; }
  .hd{ display:flex; align-items:center; gap:8px; padding:8px 11px; border-bottom:1px solid #eef1f5; font-weight:800; color:#125a4e; flex-wrap:wrap; }
  .hd .sp{ margin-left:auto; font-weight:500; color:#5a6b7a; font-size:12.5px; }
  .hd input[type=text]{ height:32px; border:1px solid var(--bd); border-radius:6px; padding:0 8px; font-size:13.5px; width:200px; }
  .hd label.ck{ font-weight:600; font-size:12.5px; color:#37475a; display:inline-flex; align-items:center; gap:4px; cursor:pointer; white-space:nowrap; }
  .sc{ flex:1 1 0; min-height:0; overflow:auto; }
  .btn{ height:32px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 13px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; white-space:nowrap; flex-shrink:0; }
  .btn:hover{ border-color:var(--teal); }
  .btn:disabled{ opacity:.5; cursor:default; }
  .btn-teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .btn.sm{ height:26px; padding:0 8px; font-size:12px; }
  table.g{ border-collapse:collapse; width:100%; font-size:13.5px; }
  table.g th{ position:sticky; top:0; z-index:2; background:#eaf2f0; color:#125a4e; font-weight:600; font-size:12.5px; border-bottom:1px solid #cfe0da; border-right:1px solid #d8e6e1; padding:6px 8px; text-align:center; white-space:nowrap; }
  table.g td{ border-bottom:1px solid #eef1f5; border-right:1px solid #eef1f5; padding:4px 8px; vertical-align:middle; text-align:center; }
  table.g th:last-child, table.g td:last-child{ border-right:none; }
  table.g td.l{ text-align:left; }
  table.g td.r{ text-align:right; font-variant-numeric:tabular-nums; }
  #itBody tr{ cursor:pointer; }
  #itBody tr:hover td{ background:#e3eefb; }
  #itBody tr.on td{ background:#dceafa; font-weight:700; border-top:1px solid #7fa3cc; border-bottom:1px solid #7fa3cc; }
  #itBody tr.on td:first-child{ box-shadow:inset 4px 0 0 #4a78ad; }
  .ws{ font-size:12px; color:#48606f; white-space:nowrap; }
  .ws b{ color:#b45309; }
  .neg{ color:var(--red); }
  .dim{ color:#6b7a89; }
  .empty{ padding:26px; text-align:center; color:#6b7a89; }
  /* 고른 품목 */
  .pick{ padding:9px 12px; border-bottom:1px solid #eef1f5; }
  .pick .nm{ font-size:15.5px; font-weight:800; color:#1f2a37; }
  .pick .nm small{ font-weight:500; color:#5a6b7a; font-size:12.5px; margin-left:8px; }
  .chips{ display:flex; gap:7px; flex-wrap:wrap; margin-top:8px; }
  .chip{ border:1px solid #c7d6e6; background:#f4f8fc; border-radius:9px; padding:5px 11px; cursor:pointer; text-align:center; min-width:92px; }
  .chip:hover{ border-color:#4a78ad; }
  .chip.fr{ background:#fff1dd; border-color:#e0a04a; }
  .chip.to{ background:#e3f4ee; border-color:#4aa68f; }
  .chip .w{ font-size:12px; font-weight:700; color:#37475a; white-space:nowrap; }
  .chip .q{ font-size:16px; font-weight:800; color:var(--blue); font-variant-numeric:tabular-nums; }
  .chip .t{ font-size:11px; font-weight:800; height:14px; }
  .chip.fr .t{ color:#b45309; } .chip.to .t{ color:#137a6c; }
  .chip.z .q{ color:#9aa5b1; }
  .form{ display:flex; gap:8px; align-items:flex-end; flex-wrap:wrap; padding:10px 12px; border-bottom:1px solid #eef1f5; background:#fbfcfd; }
  .fld{ display:flex; flex-direction:column; gap:3px; }
  .fld label{ font-size:11.5px; font-weight:700; color:#48606f; }
  .fld input, .fld select{ height:34px; border:1px solid var(--bd); border-radius:6px; padding:0 8px; font-size:13.5px; background:#fff; }
  .fld select{ font-weight:700; color:var(--blue); }
  .arrow{ font-size:18px; font-weight:800; color:#48606f; padding-bottom:6px; }
  .aft{ font-size:12.5px; color:#37475a; padding:0 12px 8px; background:#fbfcfd; border-bottom:1px solid #eef1f5; min-height:22px; }
  .aft b{ color:var(--blue); }
  .tag{ display:inline-block; font-size:11.5px; font-weight:800; border-radius:6px; padding:1px 7px; white-space:nowrap; }
  .tag.in{ background:#e3f4ee; color:#137a6c; } .tag.mv{ background:#e4edf9; color:#1b4f86; } .tag.rt{ background:#fde8e6; color:#c0392b; }
  .note{ font-size:12.5px; color:#48606f; line-height:1.6; padding:6px 12px; border-top:1px solid #eef1f5; }
</style>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css">
</head>
<body>
<div class="wrap">
  <h2>🔁 창고이동관리 <small>품목을 고르고 창고 사이 수량을 옮깁니다 — 전체 재고는 그대로, 창고별 수량만 바뀝니다</small></h2>
  <div class="main">
    <div class="card lf">
      <div class="hd">품목
        <input type="text" id="q" placeholder="품목코드 · 품목명" autocomplete="off">
        <label class="ck" title="본사A1 창고가 아닌 창고에 재고가 남아 있는 품목만 봅니다"><input type="checkbox" id="onlyOut" checked> 본사(A1)제외 재고</label>
        <select id="whSel" title="창고를 고르면 그 창고에 재고가 있는 품목만 봅니다" style="height:32px; border:1px solid var(--bd); border-radius:6px; font-size:14px; font-weight:600; min-width:124px; padding:0 6px"><option value="">전체 창고</option></select>
        <span class="sp" id="itCnt"></span>
      </div>
      <div class="sc" id="itSc">
        <table class="g">
          <thead id="itHead"><tr><th style="width:112px">품목코드</th><th>품목명</th><th style="width:72px">합계</th></tr></thead>
          <tbody id="itBody"><tr><td colspan="20" class="empty">불러오는 중…</td></tr></tbody>
        </table>
      </div>
    </div>
    <div class="card rt">
      <div id="pickBox" style="display:none">
        <div class="pick">
          <div class="nm" id="pkNm"></div>
        </div>
        <%-- 창고별 재고 줄 (2026-12-17 사용자 「좌측 내용을 우측에 다 보여주고 현재고 창고는 고정 · 변경 창고·수량만 · 숫자가 크면 안 되게」) --%>
        <div style="max-height:38vh; overflow:auto; margin:0 0 6px">
          <table class="g">
            <thead><tr><th style="width:140px">현재 창고</th><th style="width:80px">재고</th><th style="width:150px">이동일자</th><th style="width:185px">옮길 창고</th><th style="width:180px">옮길 수량</th><th>비고</th><th style="width:150px">이동 뒤</th><th style="width:96px"></th></tr></thead>
            <tbody id="mvBody"></tbody>
          </table>
        </div>
      </div>
      <div class="hd"><span id="hsTit">최근 창고 이동</span>
        <span class="sp">기간 <select id="hsDays" style="height:28px; border:1px solid var(--bd); border-radius:6px">
          <option value="30">최근 30일</option><option value="90" selected>최근 90일</option><option value="180">최근 180일</option><option value="365">최근 1년</option></select>
          <button class="btn sm" id="pkClr" style="display:none; margin-left:6px">✕ 품목 선택 풀기</button></span>
      </div>
      <div class="sc">
        <table class="g">
          <thead id="hsHead"></thead>
          <tbody id="hsBody"><tr><td class="empty">불러오는 중…</td></tr></tbody>
        </table>
      </div>
      <div class="note">· 매입은 매입등록(또는 발주서 매입전환)에서 고른 <b>창고 하나</b>로 전량 들어옵니다. 창고별로 수량을 나누거나 옮기는 것은 이 화면에서 품목별로, 몇 번이든 등록합니다.<br>
        · 현재 창고의 재고보다 많이는 옮길 수 없습니다. [취소]하면 그 이동의 두 줄(보냄 · 받음)이 함께 되돌아갑니다.</div>
    </div>
  </div>
</div>
<script>
var CTX='${pageContext.request.contextPath}';
var _wh=[], _items=[], _byCd={}, _sel='', _busy=false, _seq=0, _hsSeq=0, IT_MAX=400;
function $(id){ return document.getElementById(id); }
function esc(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
function n(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
function fmt(v){ return Math.round(n(v)).toLocaleString(); }
function ymd(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
function today(){ return ymd(new Date()); }
function dash(s){ s=String(s||''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; }
function post(url, body, isJson){ return fetch(CTX+url,{ method:'POST', credentials:'same-origin',
  headers:{'Content-Type': isJson?'application/json':'application/x-www-form-urlencoded; charset=UTF-8'}, body: isJson?JSON.stringify(body):body }); }
function toast(m,t){ if(window._toast) _toast(m,t||'success'); else _alertBox(m,{icon:'✅'}); }
function warn(m){ _alertBox(m,{icon:'⚠️'}); }
function err(m){ _alertBox(m,{icon:'❌', okColor:'red'}); }
function ask(m, okText, red){ return new Promise(function(res){ var o={ msg:m, icon:'❓', okText:okText||'확인', onOk:function(){res(true);}, onCancel:function(){res(false);} }; if(red) o.okColor='red'; _confirmBox(o); }); }
function whOf(cd){ return _wh.filter(function(w){ return w.whCd===cd; })[0] || null; }
function whLab(cd){ var w=whOf(cd); if(!w) return cd||'(창고 없음)'; var nm=String(w.whNm||cd); return (w.siteNm && nm.indexOf(w.siteNm)<0) ? w.siteNm+' '+nm : nm; }
function defWh(){ var w=_wh.filter(function(x){ return x.defaultYn==='Y'; })[0]; return w ? w.whCd : ''; }
function useWh(){ return _wh.filter(function(w){ return w.useYn==='Y'; }); }

/* ── 품목 × 창고 현재고 ── */
function load(keep){
  var my=++_seq;
  return post('/prod/whStockList.do','').then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .then(function(j){ if(my!==_seq) return;
      _wh=(j&&j.wh)||[]; _byCd={}; _items=[];
      ((j&&j.data)||[]).forEach(function(r){
        var cd=String(r.prodCd||''); if(!cd) return;
        var o=_byCd[cd]; if(!o){ o=_byCd[cd]={ cd:cd, nm:r.prodNm||'', spec:r.spec||'', wh:{}, tot:0, out:0 }; _items.push(o); }
        var q=Math.round(n(r.curQty)); o.wh[r.whCd||'']=(o.wh[r.whCd||'']||0)+q; o.tot+=q;
      });
      var d=defWh();
      _items.forEach(function(o){ o.out=0; Object.keys(o.wh).forEach(function(k){ if(k!==d && o.wh[k]!==0) o.out+=Math.abs(o.wh[k]); }); });
      fillSel(); itRender();
      if(_sel && !keep) pickPaint(); else if(_sel) pickPaint();
    })
    .catch(function(e){ if(my!==_seq) return; $('itBody').innerHTML='<tr><td colspan="20" class="empty" style="color:#c0392b">조회 오류 — '+esc(e.message)+'</td></tr>'; });
}
function itView(){
  var q=String($('q').value||'').trim().toLowerCase().split(/\s+/).filter(Boolean), only=$('onlyOut').checked;
  return _items.filter(function(o){
    if(_whF){ if(!(o.wh[_whF])) return false; } else if(only && !o.out) return false;   /* 창고를 골랐으면 그 창고에 재고가 있는 품목 (2026-12-17 「창고도 선택되게」) */
    if(!q.length) return true;
    var s=(o.cd+' '+o.nm+' '+o.spec).toLowerCase(); return q.every(function(w){ return s.indexOf(w)>=0; });
  });
}
function whSum(o){
  var d=defWh();
  return Object.keys(o.wh).filter(function(k){ return o.wh[k]!==0; }).sort().map(function(k){
    return (k===d ? esc(whLab(k)) : '<b>'+esc(whLab(k))+'</b>')+' <span class="'+(o.wh[k]<0?'neg':'')+'">'+fmt(o.wh[k])+'</span>'; }).join(' · ');
}
/* 창고별 칸 (2026-12-17 「창고별도 헤더 구분」) — 재고가 한 품목이라도 있는 창고마다 한 칸(창고 표 차례 · 기본창고 ★) */
var _whF='';
function whPick(k){ _whF=(_whF===k)?'':k; itRender(); }
function whCols(){
  var has={}; _items.forEach(function(o){ Object.keys(o.wh).forEach(function(k){ if(o.wh[k]!==0) has[k]=1; }); });
  var out=_wh.filter(function(w){ return has[w.whCd]; }).map(function(w){ delete has[w.whCd]; return w.whCd; });
  return out.concat(Object.keys(has).sort());
}
function itRender(){
  var v=itView(), tb=$('itBody'), wc=whCols(), d=defWh();
  $('itHead').innerHTML='<tr><th style="width:108px">품목코드</th><th>품목명</th><th style="width:64px;background:#fbe3c6;color:#8a4c0d">합계</th>'
    +wc.map(function(k){ return '<th data-whf="'+esc(k)+'" title="누르면 이 창고에 재고가 있는 품목만 — 다시 누르면 풀림" style="width:78px;cursor:pointer;'+(k===_whF?'background:#137a6c;color:#fff':(k===d?'background:#cfe2f7;color:#1b4f86':''))+'">'+(k===_whF?'✔ ':'')+esc(whLab(k))+'</th>'; }).join('')+'</tr>';
  if(_whF && wc.indexOf(_whF)<0) _whF='';
  var ws=$('whSel'); ws.innerHTML='<option value="">전체 창고</option>'+wc.map(function(k){ return '<option value="'+esc(k)+'">'+esc(whLab(k))+'</option>'; }).join(''); ws.value=_whF;
  $('itCnt').textContent=v.length.toLocaleString()+'품목'+(v.length>IT_MAX?' (앞 '+IT_MAX+'개만 — 찾기로 좁히세요)':'');
  if(!v.length){ tb.innerHTML='<tr><td colspan="20" class="empty">'+(_items.length?'맞는 품목이 없습니다.':'재고 자료가 없습니다.')+'</td></tr>'; return; }
  tb.innerHTML=v.slice(0,IT_MAX).map(function(o){
    return '<tr data-cd="'+esc(o.cd)+'"'+(o.cd===_sel?' class="on"':'')+'><td><b>'+esc(o.cd)+'</b></td><td class="l">'+esc(o.nm)+'</td>'
      +'<td class="r'+(o.tot<0?' neg':'')+'" style="background:#fdf3e4"><b>'+fmt(o.tot)+'</b></td>'
      +wc.map(function(k){ var q=o.wh[k]||0; return '<td class="r'+(q<0?' neg':'')+'"'+(k===d?' style="background:#f1f6fc"':'')+'>'+(q===0?'<span style="color:#c3ccd5">·</span>':(k===d?fmt(q):'<b style="color:#b45309">'+fmt(q)+'</b>'))+'</td>'; }).join('')+'</tr>'; }).join('');
}

/* ── 창고별 재고 줄 — 현재 창고는 고정, 옮길 창고와 수량만 (2026-12-17) ── */
function fillSel(){}
function toOpts(fr, sel){
  var use=useWh().filter(function(w){ return w.whCd!==fr; }), one=function(w){ return '<option value="'+esc(w.whCd)+'"'+(w.whCd===sel?' selected':'')+'>'+esc(w.whNm)+'</option>'; };
  var opts=use.map(one).join('');
  if(use.some(function(w){ return w.siteNm; })){
    var sg={}, so=[]; use.forEach(function(w){ var k=w.siteNm||'사업장 없음'; if(!sg[k]){ sg[k]=[]; so.push(k); } sg[k].push(w); });
    opts=so.map(function(k){ return '<optgroup label="'+esc(k)+'">'+sg[k].map(one).join('')+'</optgroup>'; }).join('');
  }
  return opts;
}
function pick(cd){
  _sel=cd||'';
  itRender();
  if(!_sel){ $('pickBox').style.display='none'; $('pkClr').style.display='none'; hsLoad(); return; }
  $('pickBox').style.display=''; $('pkClr').style.display='';
  pickPaint(); hsLoad();
  setTimeout(function(){ try{ var q=$('mvBody').querySelector('input[data-q]'); if(q) q.focus(); }catch(e){} }, 30);
}
function pickPaint(){
  if(!_sel) return;
  var o=_byCd[_sel]||{ cd:_sel, nm:'', spec:'', wh:{}, tot:0 }, d=defWh();
  $('pkNm').innerHTML=esc(o.cd)+' &nbsp;'+esc(o.nm)+'<small>'+esc(o.spec)+' · 전체 재고 '+fmt(o.tot)+'</small>';
  var ks=Object.keys(o.wh).filter(function(k){ return o.wh[k]!==0; }).sort(function(a,b){ return ((a===d)-(b===d)) || (a<b?-1:(a>b?1:0)); });
  if(!ks.length){ $('mvBody').innerHTML='<tr><td colspan="8" class="empty">재고가 있는 창고가 없습니다.</td></tr>'; return; }
  $('mvBody').innerHTML=ks.map(function(k){ var q=o.wh[k]||0, w=whOf(k), ok=(q>0 && w && w.useYn==='Y');
    var to=(k!==d && whOf(d) && whOf(d).useYn==='Y') ? d : '';
    return '<tr data-fr="'+esc(k)+'" data-have="'+q+'"><td><b>'+esc(whLab(k))+'</b>'+'</td><td class="r'+(q<0?' neg':'')+'"><b>'+fmt(q)+'</b></td>'
      +(ok ? '<td><input type="date" data-dt max="9999-12-31" value="'+today()+'" style="height:30px; width:136px; border:1px solid var(--bd); border-radius:6px; padding:0 6px"></td><td><select data-to style="height:30px; width:170px; border:1px solid var(--bd); border-radius:6px"><option value="">(옮길 창고 선택)</option>'+toOpts(k,to)+'</select></td>'
            +'<td style="white-space:nowrap"><input type="text" data-q autocomplete="off" placeholder="최대 '+fmt(q)+'" style="width:100px; height:30px; text-align:right; border:1px solid var(--bd); border-radius:6px; padding:0 8px"> <button class="btn sm" data-all>전체</button></td>'
            +'<td><input type="text" data-rmk maxlength="100" autocomplete="off" style="width:100%; height:30px; border:1px solid var(--bd); border-radius:6px; padding:0 8px"></td>'
            +'<td class="l dim" data-aft style="white-space:nowrap; font-size:12.5px; line-height:1.35"></td><td><button class="btn btn-teal sm" data-go>🔁 이동</button></td>'
          : '<td colspan="6" class="l dim">'+(q<0?'재고가 마이너스라 옮길 수 없습니다 — 재고 일괄조정에서 먼저 맞추세요.':'사용하지 않는 창고입니다.')+'</td>')
      +'</tr>'; }).join('');
}
function rowOf(el){ return el && el.closest ? el.closest('tr[data-fr]') : null; }
function rowQty(tr){ var i=tr.querySelector('input[data-q]'); return i ? Math.round(n(i.value)) : 0; }
/* 수량은 그 창고 재고를 넘을 수 없다 — 넘게 치면 재고만큼으로 줄인다 */
function rowSync(tr, capMsg){
  var o=_byCd[_sel]; if(!o || !tr) return;
  var fr=tr.getAttribute('data-fr'), have=o.wh[fr]||0, inp=tr.querySelector('input[data-q]'), to=(tr.querySelector('select[data-to]')||{}).value||'', a=tr.querySelector('[data-aft]');
  if(!inp || !a) return;
  var q=rowQty(tr);
  if(q>have){ q=have; inp.value=fmt(have); if(capMsg) toast(esc(whLab(fr))+' 재고는 '+fmt(have)+' 입니다 — 그보다 많이는 옮길 수 없습니다.','warn'); }
  if(q<=0 || !to){ a.innerHTML=''; return; }
  a.innerHTML=esc(whLab(fr))+' '+fmt(have)+' → <b>'+fmt(have-q)+'</b><br>'+esc(whLab(to))+' '+fmt(o.wh[to]||0)+' → <b style="color:#1f7a4d">'+fmt((o.wh[to]||0)+q)+'</b>';
}

/* ── 이동 등록 (한 줄) ── */
function moveSave(tr){
  if(_busy || !_sel || !tr) return;
  var o=_byCd[_sel]||{ wh:{} }, dt=(tr.querySelector('input[data-dt]')||{}).value||'', fr=tr.getAttribute('data-fr'), to=(tr.querySelector('select[data-to]')||{}).value||'', q=rowQty(tr), rmk=(tr.querySelector('input[data-rmk]')||{}).value||'';
  var have=o.wh[fr]||0, cd=_sel, btn=tr.querySelector('[data-go]'), inp=tr.querySelector('input[data-q]');
  if(!dt){ warn('이동일자를 고르세요.'); return; }
  if(!to){ warn('옮길 창고를 고르세요.'); return; }
  if(fr===to){ warn('현재 창고와 옮길 창고가 같습니다.'); return; }
  if(q<=0){ warn('옮길 수량을 넣으세요.'); if(inp) inp.focus(); return; }
  if(q>have){ warn('<b>'+esc(whLab(fr))+'</b> 재고는 <b>'+fmt(have)+'</b> 입니다 — 그보다 많이는 옮길 수 없습니다.'); if(inp){ inp.value=fmt(have); rowSync(tr); inp.focus(); } return; }
  _busy=true; if(btn){ btn.disabled=true; btn.textContent='⏳'; }
  post('/prod/stockMoveSave.do', { trxDt:dt, fromWh:fr, toWh:to, prodCd:cd, qty:q, remark:rmk }, true)
    .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t||('HTTP '+r.status)); return t; }); })
    .then(function(){ toast(esc(cd)+' '+fmt(q)+' : '+esc(whLab(fr))+' → '+esc(whLab(to)));
      return load(true).then(function(){ hsLoad(); }); })
    .catch(function(e){ err('이동하지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>'); if(btn){ btn.disabled=false; btn.textContent='🔁 이동'; } })
    .then(function(){ _busy=false; });
}
function moveCancel(refNo){
  ask('이 창고 이동을 취소할까요?<br><span style="font-size:13px;color:#3d4d5c">두 창고의 수량이 이동 전으로 되돌아갑니다.</span>', '이동 취소', true).then(function(y){ if(!y) return;
    post('/prod/stockMoveCancel.do', { refNo:refNo }, true)
      .then(function(r){ return r.text().then(function(t){ if(!r.ok) throw new Error(t||('HTTP '+r.status)); return t; }); })
      .then(function(){ toast('이동을 취소했습니다'); load(true).then(hsLoad); })
      .catch(function(e){ err('취소하지 못했습니다.<br><span style="font-size:13px">'+esc(e.message)+'</span>'); });
  });
}

/* ── 이력 : 품목을 골랐으면 그 품목의 입고(매입)·이동 / 아니면 최근 이동 전체 ── */
function hsRange(){ var d=new Date(); d.setDate(d.getDate()-(parseInt($('hsDays').value,10)||90)); return { fr:ymd(d), to:'2999-12-31' }; }
function hsLoad(){
  var my=++_hsSeq, g=hsRange(), hd=$('hsHead'), tb=$('hsBody');
  if(!_sel){
    $('hsTit').textContent='최근 창고 이동 (전체 품목)';
    hd.innerHTML='<tr><th style="width:100px">이동일자</th><th style="width:112px">품목코드</th><th>품목명</th><th style="width:230px">이동</th><th style="width:80px">수량</th><th>비고</th><th style="width:150px">등록</th><th style="width:60px"></th></tr>';
    post('/prod/stockMoveList.do','fromDt='+encodeURIComponent(g.fr)+'&toDt=').then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
      .then(function(j){ if(my!==_hsSeq) return; var rows=(j&&j.data)||[];
        if(!rows.length){ tb.innerHTML='<tr><td colspan="8" class="empty">이 기간에 창고 이동이 없습니다 — 왼쪽에서 품목을 골라 이동을 등록하세요.</td></tr>'; return; }
        tb.innerHTML=rows.map(function(r){
          return '<tr><td>'+esc(dash(r.trxDt))+'</td><td><a href="#" data-pk="'+esc(r.prodCd)+'" style="font-weight:700;color:#1b4f86">'+esc(r.prodCd)+'</a></td><td class="l">'+esc(r.prodNm||'')+'</td>'
            +'<td>'+esc(whLab(r.fromWh))+' → <b>'+esc(whLab(r.toWh))+'</b></td><td class="r">'+fmt(r.qty)+'</td><td class="l">'+esc(r.remark||'')+'</td>'
            +'<td class="dim">'+esc(String(r.regDttm||'').slice(5,16))+' '+esc(r.regUser||'')+'</td>'
            +'<td><button class="btn sm" data-cx="'+esc(r.refNo)+'">취소</button></td></tr>'; }).join('');
      })
      .catch(function(e){ if(my!==_hsSeq) return; tb.innerHTML='<tr><td colspan="8" class="empty" style="color:#c0392b">조회 오류 — '+esc(e.message)+'</td></tr>'; });
    return;
  }
  var cd=_sel;
  $('hsTit').textContent='이 품목의 입고 · 창고 이동';
  hd.innerHTML='<tr><th style="width:100px">일자</th><th style="width:70px">구분</th><th style="width:250px">창고</th><th style="width:80px">수량</th><th>근거 · 비고</th><th style="width:60px"></th></tr>';
  post('/prod/whStockHist.do','prodCd='+encodeURIComponent(cd)+'&frDt='+encodeURIComponent(g.fr)+'&toDt='+encodeURIComponent(g.to))
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .then(function(j){ if(my!==_hsSeq) return;
      var rows=((j&&j.rows)||[]).filter(function(r){ return r.actYn==='Y' && (r.refGb==='MOVE' || r.refGb==='PURCH'); }), mv={}, out=[];
      rows.forEach(function(r){ if(r.refGb!=='MOVE') return; var m=mv[r.refNo]||(mv[r.refNo]={}); if(n(r.qty)<0) m.fr=r; else m.to=r; });
      var seen={};
      rows.forEach(function(r){
        if(r.refGb==='MOVE'){ if(seen[r.refNo]) return; seen[r.refNo]=1; var m=mv[r.refNo], a=m.fr||{}, b=m.to||{};
          out.push('<tr><td>'+esc(dash(r.trxDt))+'</td><td><span class="tag mv">이동</span></td><td>'+esc(whLab(a.whCd))+' → <b>'+esc(whLab(b.whCd))+'</b></td>'
            +'<td class="r">'+fmt(Math.abs(n((b.qty!=null?b.qty:a.qty))))+'</td><td class="l">'+esc(r.remark||'')+'</td>'
            +'<td><button class="btn sm" data-cx="'+esc(r.refNo)+'">취소</button></td></tr>');
        } else { var q=n(r.qty), rt=(r.ioGb==='R' || q<0);
          out.push('<tr><td>'+esc(dash(r.trxDt))+'</td><td><span class="tag '+(rt?'rt':'in')+'">'+(rt?'매입반품':'매입')+'</span></td><td>'+(rt?'':'→ ')+'<b>'+esc(whLab(r.whCd))+'</b></td>'
            +'<td class="r'+(q<0?' neg':'')+'">'+fmt(q)+'</td><td class="l">매입전표 '+esc(r.refNo||'')+(r.vendorNm?' · '+esc(r.vendorNm):'')+(r.remark?' · '+esc(r.remark):'')+'</td><td></td></tr>'); }
      });
      tb.innerHTML=out.length ? out.join('') : '<tr><td colspan="6" class="empty">이 기간에 매입 입고 · 창고 이동이 없습니다.</td></tr>';
    })
    .catch(function(e){ if(my!==_hsSeq) return; tb.innerHTML='<tr><td colspan="6" class="empty" style="color:#c0392b">조회 오류 — '+esc(e.message)+'</td></tr>'; });
}

/* ── 다른 화면이 넘긴 품목 ── */
function takeHint(){
  var cd=''; try{ cd=String(window.parent && window.parent.konetWhMoveProd || ''); if(cd) window.parent.konetWhMoveProd=''; }catch(e){}
  if(cd){ $('q').value=cd; $('onlyOut').checked=false; itRender(); if(_byCd[cd]) pick(cd); else toast('재고 자료에 없는 품목입니다 — '+esc(cd),'warn'); return true; }
  return false;
}
var _shownAt=0;
window.konetShown=function(){ var t=Date.now(); if(t-_shownAt<3000) return; _shownAt=t; load(true).then(function(){ if(!takeHint()) hsLoad(); }); };

(function init(){
  var qt=null; $('q').addEventListener('input', function(){ clearTimeout(qt); qt=setTimeout(itRender,150); });
  $('q').addEventListener('keydown', function(e){ if(e.key==='Enter'){ var v=itView(); if(v.length) pick(v[0].cd); } else if(e.key==='Escape'){ $('q').value=''; itRender(); } });
  $('onlyOut').addEventListener('change', itRender);
  $('whSel').addEventListener('change', function(){ _whF=this.value; itRender(); });
  $('itHead').addEventListener('click', function(e){ var th=e.target.closest ? e.target.closest('th[data-whf]') : null; if(th) whPick(th.getAttribute('data-whf')); });
  $('itBody').addEventListener('click', function(e){ var tr=e.target.closest ? e.target.closest('tr[data-cd]') : null; if(tr) pick(tr.getAttribute('data-cd')); });
  var mb=$('mvBody');
  mb.addEventListener('input', function(e){ if(e.target.matches && e.target.matches('input[data-q]')) rowSync(rowOf(e.target), true); });
  mb.addEventListener('change', function(e){ if(e.target.matches && e.target.matches('select[data-to]')) rowSync(rowOf(e.target)); });
  mb.addEventListener('keydown', function(e){ if(e.key==='Enter' && !e.isComposing && e.target.matches && e.target.matches('input[data-q],input[data-rmk]')) moveSave(rowOf(e.target)); });
  mb.addEventListener('click', function(e){ var t=e.target, tr=rowOf(t); if(!tr) return;
    if(t.hasAttribute('data-all')){ var i=tr.querySelector('input[data-q]'); i.value=fmt(n(tr.getAttribute('data-have'))); rowSync(tr); i.focus(); }
    else if(t.hasAttribute('data-go')) moveSave(tr); });
  $('pkClr').addEventListener('click', function(){ pick(''); });
  $('hsDays').addEventListener('change', hsLoad);
  $('hsBody').addEventListener('click', function(e){
    var b=e.target.closest ? e.target.closest('[data-cx]') : null; if(b){ moveCancel(b.getAttribute('data-cx')); return; }
    var a=e.target.closest ? e.target.closest('[data-pk]') : null; if(a){ e.preventDefault(); var cd=a.getAttribute('data-pk'); if(_byCd[cd]) pick(cd); }
  });
  _shownAt=Date.now();
  load().then(function(){ if(!takeHint()) hsLoad(); });
})();
</script>
</body>
</html>
