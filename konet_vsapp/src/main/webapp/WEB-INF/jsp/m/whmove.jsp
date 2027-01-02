<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%-- 모바일(PWA) 창고이동 — /m/whmove.do · 첫 화면 /m/index.do (MobileController, 로그인 필수). 2026-12-31 신설(아래 탭 맨 앞).
     ★같은 날 「옮긴내역은 별도 탭으로 하고 창고이동 PC처럼」 — PC 창고이동관리(whMove.jsp)와 같은 짜임 : 품목 목록 → 품목을 누르면 창고별 줄(현재 창고 고정 → 옮길 창고 · 수량 · 비고 · [이동]).
       옮긴내역은 머리줄의 둘째 탭. 품목 화면에서는 폰의 뒤로 단추로 목록에 돌아온다(history.pushState).
     · 저장·취소 = PC 창고 이동과 같은 길(/prod/stockMoveSave.do · stockMoveCancel.do — 원장 A 행 한 쌍 REF_GB='MOVE'). 전체 재고는 그대로.
     · 자료 = /prod/whStockList.do 한 번. **저장 직전에 그 품목만 다시 읽어** 재고를 넘지 않는지 본다(폰을 켜 둔 사이 PC 에서 움직였을 수 있고, 서버는 재고를 안 본다).
     · 서브코드(매칭코드)로 쳐도 주코드로 찾는다 — stock.jsp·whstock.jsp 와 같은 규칙. --%>
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#218ecb">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="코네트">
<title>코네트 창고이동</title>
<link rel="manifest" href="<%=request.getContextPath()%>/m/manifest.json">
<link rel="apple-touch-icon" href="<%=request.getContextPath()%>/m/icons/apple-touch-icon.png?v=20270102c">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<link rel="stylesheet" href="<%=request.getContextPath()%>/m/m.css?v=20270102b">
<script src="<%=request.getContextPath()%>/asset/js/ui-message.js"></script>
<script src="<%=request.getContextPath()%>/m/m.js?v=20270101b"></script>
<style>
  /* 찾기 · 창고 · 체크 = 한 줄 (2026-12-31). 좁은 폰에서는 체크만 아래로 내려간다. 넓은 화면은 위 탭(.seg)과 왼쪽·오른쪽 끝을 맞춘다 */
  .flt{ display:flex; flex-wrap:wrap; align-items:center; gap:8px 10px; max-width:560px; margin:10px auto 0; font-size:16px; }
  .flt input[type=search]{ flex:1 1 150px; height:42px; border:0; border-radius:10px; padding:0 12px; font-size:17.5px; min-width:0; color:var(--ink); }
  .flt select{ display:none; }   /* 값만 들고 있고, 보이는 것은 .sel 단추 → 자체 선택 창 pickSel (2026-12-31) */
  .flt .sel{ flex:0 1 auto; display:flex; align-items:center; gap:8px; height:42px; border:0; border-radius:10px; padding:0 12px; background:#fff; color:var(--ink); font-size:16px; min-width:118px; max-width:45%; white-space:nowrap; }
  .flt .sel span{ overflow:hidden; text-overflow:ellipsis; } .flt .sel::after{ content:"▾"; margin-left:auto; color:var(--mute); }
  .flt label{ display:flex; align-items:center; gap:6px; white-space:nowrap; }
  .flt .qrb{ margin-left:auto; }
  .flt input[type=checkbox]{ width:17px; height:17px; accent-color:#fff; }
  @media (min-width:768px){ .flt{ flex-wrap:nowrap; margin-left:max(0px, calc((100% - var(--wmax)) / 2)); margin-right:auto; } }
  .it{ padding:11px 2px; border-bottom:1px solid #edf2f8; cursor:pointer; }
  .it:active{ background:#f1f7ff; }
  .it .t{ display:flex; gap:8px; align-items:flex-start; }
  .it .k{ flex:1; min-width:0; font-size:17px; line-height:1.35; word-break:break-all; }
  .it .k small{ display:block; font-size:14.5px; color:var(--mute); }
  .it .v{ font-size:18px; font-weight:800; white-space:nowrap; font-variant-numeric:tabular-nums; }
  .cd{ font-style:normal; font-weight:700; color:#37475a; }   /* 품목코드 — 회색 글자 속에서 조금 진하게 (2026-12-31) */
  .chips{ display:flex; flex-wrap:wrap; gap:5px; margin-top:6px; }
  .chips span{ font-size:14.5px; padding:2px 8px; border-radius:7px; background:#eef4fb; color:#37475a; }
  .chips span.out{ background:#fdf0df; color:#8a4c0d; }   /* 기본창고가 아닌 곳의 재고 — PC 의 주황 숫자 */
  .chips b{ margin-left:4px; font-variant-numeric:tabular-nums; }
  .ptop{ display:flex; gap:10px; align-items:center; }
  .ptop .k{ flex:1; min-width:0; font-size:18px; font-weight:800; line-height:1.35; word-break:keep-all; overflow-wrap:anywhere; }
  .ptop .k small{ display:block; font-size:14.5px; font-weight:500; color:var(--mute); }
  .pdt{ display:flex; align-items:center; gap:10px; margin-top:10px; font-size:16px; font-weight:700; color:var(--mute); } .pdt .inp{ flex:1; height:40px; background:#eaf2fc; border-color:#a9c6ea; color:#1b4f86; font-weight:700; }   /* 이동일자 = 하늘색 · 옮길 창고 = 주황 (2026-12-31) */
  /* 창고 한 곳 = 카드 하나 (PC 의 창고별 줄 : 현재 창고 · 재고 → 옮길 창고 · 수량 · 비고 · 이동) */
  .wr .hd{ display:flex; align-items:baseline; gap:8px; margin-bottom:9px; font-size:17.5px; font-weight:800; }
  .wr .hd b{ margin-left:auto; font-size:21px; color:var(--teal-d); font-variant-numeric:tabular-nums; }
  .wr .hd small{ font-size:15px; font-weight:500; color:var(--mute); }
  .wr .ln{ display:flex; gap:7px; margin-top:8px; } .wr .ln .inp{ flex:1; } .wr .ln .btn{ height:44px; }
  /* 옮길 창고 = 주황 칸(누르면 아래에서 선택 창) — 아이폰 기본 선택 창은 줄 간격이 넓어 자체 창으로 바꿨다 (2026-12-31) */
  .wr .to{ display:flex; align-items:center; gap:8px; text-align:left; background:#fff4e3; border-color:#e9c08a; color:#7a4408; font-weight:700; }
  .wr .to::after{ content:"▾"; margin-left:auto; font-size:18px; }
  .whl button{ display:flex; align-items:center; width:100%; height:46px; padding:0 12px; border:0; border-bottom:1px solid #edf2f8; background:#fff; color:var(--ink); font-size:17.5px; font-weight:700; text-align:left; }
  .whl button b{ margin-left:auto; font-size:18px; color:var(--teal-d); font-variant-numeric:tabular-nums; }
  .whl button b.z{ color:#b3bdc7; font-weight:500; }
  .whl button.on{ background:#fff4e3; color:#7a4408; border-radius:8px; }
  .wr .q{ font-size:20px; font-weight:800; text-align:right; }
  .wr .aft{ margin-top:8px; padding:7px 11px; border-radius:9px; background:var(--teal-l); font-size:15.5px; line-height:1.5; font-variant-numeric:tabular-nums; }
  .mv{ padding:10px 2px; border-bottom:1px solid #edf2f8; display:flex; gap:8px; align-items:center; }
  .mv .k{ flex:1; min-width:0; font-size:16.5px; line-height:1.4; word-break:break-all; }
  .mv .k small{ display:block; font-size:14.5px; color:var(--mute); }
  .mv .k em{ display:block; font-style:normal; font-weight:700; color:var(--teal-d); }
  .mv .v{ font-size:19px; font-weight:800; white-space:nowrap; font-variant-numeric:tabular-nums; }
</style>
</head>
<body>
<header>
  <div class="hd1">
    <h1>창고이동</h1>
    <div class="who" id="who"></div>
    <button type="button" onclick="load(); hist();" title="다시 불러오기">↻</button>
    <button type="button" onclick="M.logout()">로그아웃</button>
  </div>
  <div class="seg" id="seg"><button type="button" class="on" onclick="tab('mv')">창고이동</button><button type="button" onclick="tab('hs')">옮긴내역</button></div>
  <div id="hdMv">
    <form class="flt" onsubmit="$('q').blur(); return false;"><input type="search" id="q" placeholder="상품코드 · 품명 · 규격" autocomplete="off" enterkeyhint="search" oninput="draw()">
      <button type="button" class="sel" onclick="pickSel('whSel','창고 선택')"><span id="whSelT">전체 창고</span></button><select id="whSel" onchange="draw()" aria-label="창고"><option value="">전체 창고</option></select>
      <label><input type="checkbox" id="onlyOut" onchange="draw()">본사(A1)제외 재고</label>
      <button type="button" class="qrb" onclick="scan()">📷 QR 찍기</button>
    </form>
  </div>
  <div id="hdHs" hidden>
    <form class="flt" onsubmit="$('hq').blur(); return false;"><input type="search" id="hq" placeholder="품목 · 창고 · 비고" autocomplete="off" enterkeyhint="search" oninput="hDraw()">
      <button type="button" class="sel" onclick="pickSel('hDay','기간 선택')"><span id="hDayT">최근 30일</span></button><select id="hDay" onchange="hist()" aria-label="기간"><option value="0">오늘</option><option value="6">최근 7일</option><option value="29" selected>최근 30일</option><option value="89">최근 90일</option></select></form>
  </div>
</header>

<main>
  <%-- 창고이동 : 품목 목록 --%>
  <section class="card" id="pgList"><h2>품목 <small id="cnt"></small></h2><div id="body" class="loading">불러오는 중…</div></section>
  <%-- 창고이동 : 고른 품목의 창고별 줄 --%>
  <div id="pgItem" hidden>
    <section class="card">
      <div class="ptop"><div class="k" id="pkNm"></div><button type="button" class="btn ghost" onclick="history.back()">‹ 목록</button></div>
      <div class="pdt"><label for="dt">이동일자</label><input type="date" class="inp" id="dt" max="9999-12-31"></div>
    </section>
    <div id="rows"></div>
  </div>
  <%-- 옮긴내역 --%>
  <section class="card" id="pgHist" hidden><h2>옮긴내역 <small id="hCnt"></small></h2><div id="hBody" class="loading">불러오는 중…</div></section>
</main>

<script>
var $=M.$, n=M.n, esc=M.esc;
var _wh=[], _list=[], _by={}, _alias={}, _cur=null, _tab='mv', _keepTo='', _busy=false, _ready=false, _hSeq=0, _hist=[], _top=0, MAX=200;

function q0(v){ return Math.round(n(v)).toLocaleString('ko-KR'); }
function whOf(cd){ return _wh.filter(function(x){ return x.whCd===cd; })[0]||null; }
function whNm(cd){ var w=whOf(cd); return (w && w.whNm) || cd || '(창고 없음)'; }
function useWh(){ return _wh.filter(function(w){ return w.useYn==='Y'; }); }
function defWh(){ var w=_wh.filter(function(x){ return x.defaultYn==='Y'; })[0]; return w?w.whCd:''; }
function qOf(o, cd){ return (o && o.q[cd]) || 0; }
function maxOf(o, cd){ return Math.max(0, Math.floor(qOf(o, cd))); }   // 이동 수량은 정수만
/* 재고가 있는 창고 — 창고 표 차례, 표에 없는 창고는 뒤에 */
function whHas(o){
  var L=_wh.map(function(w){ return w.whCd; });
  Object.keys(o.q).forEach(function(k){ if(L.indexOf(k)<0) L.push(k); });
  return L.filter(function(k){ return !!Math.round(qOf(o,k)); });
}

/* ---------- 화면 전환 : 탭 · 목록 ↔ 품목 (폰의 뒤로 단추로도 목록에 돌아온다) ---------- */
function show(){
  var mv=_tab==='mv', it=mv && !!_cur;
  $('seg').children[0].className=mv?'on':''; $('seg').children[1].className=mv?'':'on';
  $('hdMv').hidden=!mv || it; $('hdHs').hidden=mv;
  $('pgList').hidden=!mv || it; $('pgItem').hidden=!it; $('pgHist').hidden=mv;
}
function tab(t){
  if(t===_tab){ if(t==='mv' && _cur) history.back(); return; }
  _tab=t; show(); window.scrollTo(0,0); if(t==='hs') hist();
}
function openItem(cd){
  var o=_by['_'+cd]; if(!o) return;
  _top=window.pageYOffset; _cur=o; history.pushState({ item:cd },''); itemDraw(); show(); window.scrollTo(0,0);
}
window.addEventListener('popstate', function(){ if(!_cur) return; _cur=null; _tab='mv'; show(); draw(); window.scrollTo(0,_top); });

/* ---------- 재고 ---------- */
function toItems(rows){
  var by={}, list=[];
  rows.forEach(function(r){
    var cd=String(r.prodCd||''); if(!cd) return;
    var o=by['_'+cd];
    if(!o){ o=by['_'+cd]={ cd:cd, nm:r.prodNm||'', spec:r.spec||'', q:{}, tot:0 }; o.key=M.norm(cd+' '+o.nm+' '+o.spec); list.push(o); }
    o.q[r.whCd||'']=(o.q[r.whCd||'']||0)+n(r.curQty); o.tot+=n(r.curQty);
  });
  return { by:by, list:list };
}
function load(){
  return M.form('/prod/whStockList.do',{ findData:'', asOfDt:'' }).then(function(res){
    var t=toItems(res.data||[]), s=$('whSel'), keep=s.value; _wh=res.wh||[]; _list=t.list; _by=t.by; _ready=true;
    s.innerHTML='<option value="">전체 창고</option>'+useWh().map(function(w){ return '<option value="'+esc(w.whCd)+'">'+esc(w.whNm||w.whCd)+'</option>'; }).join('');
    s.value=keep; if(s.value!==keep) s.value='';
    selLab('whSel'); draw();
    if(_cur){ _cur=_by['_'+_cur.cd]||_cur; itemDraw(); }
    if(_hist.length) hDraw();
  }).catch(function(e){
    if(!_ready){ $('body').className=''; $('body').innerHTML='<div class="err">조회하지 못했습니다. '+esc(M.errMsg(e))+'<button type="button" onclick="load()">다시</button></div>'; }
    else _toast('재고를 다시 불러오지 못했습니다. '+esc(M.errMsg(e)),'error');
  });
}
function loadAlias(){
  M.form('/prod/extItemList.do',{}).then(function(res){
    (res.data||[]).forEach(function(o){ if(o.prodCd && o.extItemCd && String(o.extItemCd)!==String(o.prodCd)) _alias[M.norm(o.extItemCd)]=String(o.prodCd); });
    if($('q').value) draw();
  }).catch(function(){});
}

/* ---------- 품목 목록 (PC 왼쪽) ---------- */
function draw(){
  if(!_ready) return;
  var k=M.norm($('q').value), main=k?_alias[k]:'', wc=$('whSel').value, only=$('onlyOut').checked, d=defWh();
  var v=_list.filter(function(o){
    var has=whHas(o); if(!has.length) return false;
    if(wc){ if(has.indexOf(wc)<0) return false; } else if(only && !has.some(function(c){ return c!==d; })) return false;   // 창고를 골랐으면 그 창고가 먼저(PC 와 같다)
    return !k || (main ? o.cd===main : o.key.indexOf(k)>=0);
  });
  $('cnt').textContent=v.length.toLocaleString()+'품목'; $('body').className='';
  if(!v.length){ $('body').innerHTML='<div class="empty">맞는 품목이 없습니다.</div>'; return; }
  $('body').innerHTML='<div class="list" style="margin-top:0">'+v.slice(0,MAX).map(function(o){
    return '<div class="it" data-cd="'+esc(o.cd)+'"><div class="t"><div class="k">'+esc(o.nm||o.cd)+'<small><i class="cd">'+esc(o.cd)+'</i>'+(o.spec?' · '+esc(o.spec):'')+'</small></div><div class="v'+(o.tot<0?' red':'')+'">'+q0(o.tot)+'</div></div>'
      +'<div class="chips">'+whHas(o).map(function(c){ return '<span'+(c!==d?' class="out"':'')+'>'+esc(whNm(c))+'<b'+(qOf(o,c)<0?' class="red"':'')+'>'+q0(qOf(o,c))+'</b></span>'; }).join('')+'</div></div>';
  }).join('')+'</div>'+(v.length>MAX?'<p class="note">앞 '+MAX+'품목만 보입니다. 상품코드나 품명으로 좁혀 주세요.</p>':'');
}
$('body').onclick=function(e){ var r=e.target.closest('.it'); if(r) openItem(r.getAttribute('data-cd')); };

/* QR 찍기 — 박스의 품목코드(서브코드도 된다)를 읽어 그 품목을 바로 연다 (2026-12-31) */
function scan(){
  M.scan(function(t){
    if(!_ready){ _toast('재고를 불러오는 중입니다. 잠시 뒤 다시 찍어 주세요.','error'); return; }
    var k=M.norm(t), o=_by['_'+t] || _by['_'+(_alias[k]||'')] || _list.filter(function(x){ return M.norm(x.cd)===k; })[0];
    if(o) openItem(o.cd); else _toast('재고 자료에 없는 코드입니다 : '+esc(t.slice(0,60)),'error');
  });
}

/* ---------- 창고별 줄 (PC 오른쪽) : 현재 창고 고정 → 옮길 창고 · 수량 · 비고 ---------- */
function itemDraw(){
  var o=_cur, d=defWh(), has=whHas(o); M.sheetClose();
  $('pkNm').innerHTML=esc(o.nm||o.cd)+'<small><i class="cd">'+esc(o.cd)+'</i>'+(o.spec?' · '+esc(o.spec):'')+' · <span style="white-space:nowrap">전체 재고 '+q0(o.tot)+'</span></small>';
  $('rows').innerHTML=has.map(function(c){
    var q=qOf(o,c), w=whOf(c), ok=maxOf(o,c)>0 && w && w.useYn==='Y';
    var to=(c!==d && whOf(d) && whOf(d).useYn==='Y') ? d : (_keepTo!==c ? _keepTo : '');   // 기본창고가 아니면 기본창고로(PC 와 같다), 기본창고면 바로 앞에 고른 창고
    var h='<section class="card wr" data-fr="'+esc(c)+'"><div class="hd">'+esc(whNm(c))+'<b class="'+(q<0?'red':'')+'">'+q0(q)+'</b><small>재고</small></div>';
    if(!ok) return h+'<p class="note" style="margin:0">'+(q<0?'재고가 마이너스라 옮길 수 없습니다 — 재고 조정으로 먼저 맞추세요.':'사용하지 않는 창고입니다.')+'</p></section>';
    return h+'<button type="button" class="inp to" data-to value="'+esc(to)+'" aria-label="옮길 창고">'+toLab(to)+'</button>'
      +'<div class="ln"><input class="inp q" data-q type="text" inputmode="numeric" autocomplete="off" placeholder="최대 '+q0(maxOf(o,c))+'" aria-label="옮길 수량"><button type="button" class="btn ghost" data-all>전체</button></div>'
      +'<div class="aft" hidden></div>'
      +'<div class="ln"><input class="inp" data-rmk type="text" maxlength="100" autocomplete="off" placeholder="비고"><button type="button" class="btn fill" data-go>🔁 이동</button></div></section>';
  }).join('') || '<div class="card empty">재고가 있는 창고가 없습니다.</div>';
}
/* 위쪽 창고·기간 고르기 — 숨긴 select 의 항목을 자체 선택 창으로 보여 준다 */
function selLab(id){ var o=$(id).options[$(id).selectedIndex]; $(id+'T').textContent=o?o.text:''; }
function pickSel(id, title){
  var s=$(id), box=M.sheetHtml(title, '<div class="whl">'+[].map.call(s.options,function(o,i){ var on=i===s.selectedIndex;
    return '<button type="button" data-ix="'+i+'"'+(on?' class="on"':'')+'>'+(on?'✓ ':'')+esc(o.text)+'</button>'; }).join('')+'</div>');
  box.firstChild.onclick=function(e){ var w=e.target.closest('[data-ix]'); if(!w) return; M.sheetClose();
    var i=+w.getAttribute('data-ix'); if(i===s.selectedIndex) return; s.selectedIndex=i; selLab(id); s.onchange(); };
}
function toLab(c){ return c ? '→ '+esc(whNm(c))+(Math.round(qOf(_cur,c)) ? ' · '+q0(qOf(_cur,c)) : '') : '옮길 창고 선택'; }
/* 옮길 창고 고르기 — 자체 선택 창(한 줄에 한 창고 · 오른쪽 재고) */
function pickTo(r, b){
  var fr=r.getAttribute('data-fr'), o=_cur;
  var box=M.sheetHtml(whNm(fr)+' 에서 옮길 창고', '<div class="whl">'+useWh().filter(function(x){ return x.whCd!==fr; }).map(function(x){ var q=qOf(o,x.whCd);
    return '<button type="button" data-wh="'+esc(x.whCd)+'"'+(x.whCd===b.value?' class="on"':'')+'>'+(x.whCd===b.value?'✓ ':'')+esc(x.whNm||x.whCd)+'<b'+(q<0?' class="red"':(Math.round(q)?'':' class="z"'))+'>'+q0(q)+'</b></button>'; }).join('')+'</div>');
  box.firstChild.onclick=function(e){ var w=e.target.closest('[data-wh]'); if(!w) return; M.sheetClose(); if(!b.isConnected) return; b.value=w.getAttribute('data-wh'); b.innerHTML=toLab(b.value); rowSync(r); };
}
function rowQ(r){ return Math.round(n(r.querySelector('[data-q]').value)); }
/* 수량은 그 창고 재고를 넘을 수 없다 — 넘게 치면 재고만큼으로 줄인다 (알림 창은 칠 때마다 쌓여서 뺐다 2026-12-31) */
function rowSync(r){
  var c=r.getAttribute('data-fr'), mx=maxOf(_cur,c), i=r.querySelector('[data-q]'), a=r.querySelector('.aft'), to=r.querySelector('[data-to]').value, q=rowQ(r);
  if(q>mx){ q=mx; i.value=q0(mx); }
  a.hidden=!(q>0 && to);
  if(!a.hidden) a.innerHTML=esc(whNm(c))+' '+q0(qOf(_cur,c))+' → <b>'+q0(qOf(_cur,c)-q)+'</b><br>'+esc(whNm(to))+' '+q0(qOf(_cur,to))+' → <b>'+q0(qOf(_cur,to)+q)+'</b>';
}
$('rows').addEventListener('input', function(e){ if(e.target.matches('[data-q]')) rowSync(e.target.closest('.wr')); });
$('rows').addEventListener('click', function(e){
  var r=e.target.closest('.wr'), b=e.target.closest('button'); if(!r || !b || _busy) return;
  if(b.hasAttribute('data-all')){ r.querySelector('[data-q]').value=q0(maxOf(_cur,r.getAttribute('data-fr'))); rowSync(r); }
  else if(b.hasAttribute('data-to')) pickTo(r,b);
  else if(b.hasAttribute('data-go')) save(r,b);
});

/* ---------- 이동 저장 — 그 품목 재고를 다시 읽어 넘지 않을 때만 ---------- */
function save(r, b){
  var o=_cur, fr=r.getAttribute('data-fr'), to=r.querySelector('[data-to]').value, q=rowQ(r), dt=$('dt').value, rmk=r.querySelector('[data-rmk]').value.trim();
  if(!dt){ _alertBox('이동일자를 고르세요.',{icon:'⚠️'}); return; }
  if(!to){ _alertBox('옮길 창고를 고르세요.',{icon:'⚠️'}); return; }
  if(q<=0){ _alertBox('옮길 수량을 넣으세요.',{icon:'⚠️'}); return; }
  _busy=true; b.disabled=true; b.textContent='저장 중…';
  M.form('/prod/whStockList.do',{ findData:o.cd, asOfDt:'' }).then(function(res){
    var now=toItems(res.data||[]).by['_'+o.cd], h=now?maxOf(now,fr):0;
    if(q>h){ var e=new Error('stock'); e.stock=h; throw e; }
    return M.json('/prod/stockMoveSave.do',{ trxDt:dt, fromWh:fr, toWh:to, prodCd:o.cd, qty:q, remark:rmk });
  }).then(function(){
    _toast('<b>'+q0(q)+'</b>개 : '+esc(whNm(fr))+' → '+esc(whNm(to)),'success');
    _keepTo=to; return load();
  }).catch(function(e){
    b.disabled=false; b.textContent='🔁 이동';
    if(e.stock!=null){ load(); _alertBox('그사이 재고가 바뀌었습니다.<br><b>'+esc(whNm(fr))+'</b> 재고는 지금 <b>'+q0(e.stock)+'</b>개입니다.',{icon:'⚠️'}); return; }
    _alertBox('이동하지 못했습니다.<br>'+esc(M.errMsg(e))+'<br>[옮긴내역] 에 없으면 다시 눌러 주세요.',{icon:'❌',okColor:'red'});
  }).then(function(){ _busy=false; if(b.isConnected && b.disabled){ b.disabled=false; b.textContent='🔁 이동'; } });
}

/* ---------- 옮긴내역 · 취소 ---------- */
function hist(){
  var my=++_hSeq;
  return M.form('/prod/stockMoveList.do',{ fromDt:M.addDay(M.ymd(),-(+$('hDay').value)), toDt:'' }).then(function(res){
    if(my!==_hSeq) return; _hist=res.data||[]; hDraw();
  }).catch(function(e){ if(my!==_hSeq) return;
    $('hCnt').textContent=''; $('hBody').className=''; $('hBody').innerHTML='<div class="err">불러오지 못했습니다. '+esc(M.errMsg(e))+'<button type="button" onclick="hist()">다시</button></div>'; });
}
function hDraw(){
  var k=M.norm($('hq').value), L=_hist.filter(function(r){ return !k || M.norm([r.prodCd,r.prodNm,whNm(r.fromWh),whNm(r.toWh),r.remark].join(' ')).indexOf(k)>=0; });
  $('hCnt').textContent=L.length.toLocaleString()+'건'; $('hBody').className='';
  $('hBody').innerHTML = L.length ? L.slice(0,MAX).map(function(r){
    return '<div class="mv"><div class="k">'+esc(r.prodNm||r.prodCd)+'<em>'+esc(whNm(r.fromWh))+' → '+esc(whNm(r.toWh))+'</em><small>'+esc(M.d10(r.trxDt))+' · <i class="cd">'+esc(r.prodCd)+'</i>'
      +(r.regUser?' · '+esc(r.regUser):'')+(r.remark?' · '+esc(r.remark):'')+'</small></div><div class="v">'+q0(r.qty)+'</div><button type="button" class="btn sm danger" data-cx="'+esc(r.refNo)+'">취소</button></div>';
  }).join('')+(L.length>MAX?'<p class="note">최근 '+MAX+'건만 보입니다.</p>':'') : '<div class="empty">'+(k?'맞는 내역이 없습니다.':'이 기간에 옮긴 것이 없습니다.')+'</div>';
}
$('hBody').onclick=function(e){
  var b=e.target.closest('[data-cx]'); if(!b || b.disabled) return;
  _confirmBox({ msg:'이 창고이동을 취소할까요?<br>두 창고의 수량이 이동 전으로 돌아갑니다.', icon:'❓', okText:'이동 취소', okColor:'red', onOk:function(){
    b.disabled=true;
    M.json('/prod/stockMoveCancel.do',{ refNo:b.getAttribute('data-cx') }).then(function(){ _toast('이동을 취소했습니다','success'); hist(); load(); })
      .catch(function(x){ b.disabled=false; _alertBox('취소하지 못했습니다.<br>'+esc(M.errMsg(x)),{icon:'❌',okColor:'red'}); });
  } });
};

/* ---------- 시작 ---------- */
M.tabbar('whmove');
$('dt').value=M.ymd();
M.session().then(function(){ load(); loadAlias(); }).catch(function(){});
</script>
</body>
</html>
