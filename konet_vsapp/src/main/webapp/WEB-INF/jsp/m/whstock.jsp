<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%-- 모바일(PWA) 창고별 재고 — /m/whstock.do (MobileController, 로그인 필수). 2026-12-26 신설(아래 탭 「수금·지급」 자리). 조회 전용.
     · 자료 = /prod/whStockList.do (PC 「창고별 재고현황」과 같은 조회) — 처음 한 번 전 품목을 읽고, 찾기·창고 고르기는 화면에서 거른다.
     · 창고 칸 = 사용 중인 창고 + 사용을 껐어도 재고가 남은 창고 (PC whCols 와 같은 규칙).
     · 서브코드(매칭코드)로 쳐도 주코드로 찾는다 — stock.jsp 와 같은 규칙. --%>
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#218ecb">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="코네트">
<title>코네트 창고별재고</title>
<link rel="manifest" href="<%=request.getContextPath()%>/m/manifest.json">
<link rel="apple-touch-icon" href="<%=request.getContextPath()%>/m/icons/apple-touch-icon.png?v=20270102c">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<link rel="stylesheet" href="<%=request.getContextPath()%>/m/m.css?v=20270102b">
<script src="<%=request.getContextPath()%>/asset/js/ui-message.js"></script>
<script src="<%=request.getContextPath()%>/m/m.js?v=20270101b"></script>
<style>
  .sbar{ display:flex; gap:6px; max-width:560px; margin:10px auto 0; }
  .sbar input{ flex:1; height:42px; border:0; border-radius:10px; padding:0 12px; font-size:17.5px; min-width:0; color:var(--ink); }
  .sbar button{ height:42px; padding:0 16px; border:0; border-radius:10px; background:rgba(255,255,255,.18); color:#fff; font-size:16.5px; font-weight:700; }
  .opts{ display:flex; align-items:center; gap:14px; max-width:560px; margin:8px auto 0; font-size:16px; }
  .opts label{ display:flex; align-items:center; gap:6px; }
  .opts input{ width:17px; height:17px; accent-color:#fff; }
  .opts .qrb{ margin-left:auto; } .opts label{ white-space:nowrap; }
  .opts select{ min-width:0; height:32px; border:0; border-radius:8px; padding:0 8px; font-size:16px; max-width:60%; }
  @media (min-width:768px){
    .sbar,.opts{ margin-left:max(0px, calc((100% - var(--wmax)) / 2)); margin-right:auto; }
  }
  .neg{ color:var(--red) !important; }
  /* 창고별 합계 = 한 줄 세 칸, 같은 구역(창고코드 앞 글자 A·B·C)끼리 한 줄 — 구역이 바뀌면 새 줄 (2026-12-26) */
  #sum.tiles{ grid-template-columns:repeat(3,minmax(0,1fr)); }
  #sum .tile.nl{ grid-column-start:1; }
  @media (max-width:480px){ #sum.tiles{ gap:6px; } #sum .tile{ padding:8px; } #sum .tile span{ font-size:13.5px; letter-spacing:-.4px; } #sum .tile b{ font-size:18px; } }
  .tile.tap{ cursor:pointer; } .tile.on{ border-color:var(--teal-d); box-shadow:inset 0 0 0 1px var(--teal-d); background:var(--teal-l); }
  .wh{ padding:10px 2px; border-bottom:1px solid #edf2f8; }
  .wh .t{ display:flex; gap:8px; align-items:flex-start; }
  .wh .t .k{ flex:1; min-width:0; font-size:17px; line-height:1.35; word-break:break-all; }
  .wh .t .k small{ display:block; font-size:14.5px; color:var(--mute); }
  .wh .t .v{ font-size:18px; font-weight:800; white-space:nowrap; text-align:right; font-variant-numeric:tabular-nums; }
  .wh .t .v small{ display:block; font-size:13.5px; font-weight:500; color:var(--mute); }
  .cd{ font-style:normal; font-weight:700; color:#37475a; }   /* 품목코드 조금 진하게 — 창고이동과 같게 (2026-12-31) */
  .chips{ display:flex; flex-wrap:wrap; gap:5px; margin-top:6px; }
  .chips span{ font-size:14.5px; padding:2px 8px; border-radius:7px; background:#eef4fb; color:#37475a; }
  .chips span.on{ background:var(--teal-l); color:var(--teal-d); }
  .chips b{ margin-left:4px; font-variant-numeric:tabular-nums; }
  .sub-hint{ font-size:15.5px; color:var(--teal-d); background:var(--teal-l); border-radius:8px; padding:7px 10px; margin-bottom:8px; }
</style>
</head>
<body>
<header>
  <div class="hd1">
    <h1>창고별재고</h1>
    <div class="who" id="who"></div>
    <button type="button" onclick="M.logout()">로그아웃</button>
  </div>
  <form class="sbar" onsubmit="$('q').blur(); draw(); return false;">
    <input type="search" id="q" placeholder="상품코드 · 품명 · 규격" autocomplete="off" enterkeyhint="search" oninput="draw()">
    <button type="button" onclick="load()">새로고침</button>
  </form>
  <div class="opts">
    <select id="whSel" onchange="draw()" aria-label="창고"><option value="">전체 창고</option></select>
    <label><input type="checkbox" id="nz" checked onchange="draw()">재고 있는 것만</label>
    <button type="button" class="qrb" onclick="scan()">📷 QR 찍기</button>
  </div>
</header>

<main>
  <section class="card"><h2>창고별 합계</h2><div id="sum" class="loading">불러오는 중…</div></section>
  <section class="card"><h2>품목 <small id="cnt"></small></h2><div id="body" class="loading">불러오는 중…</div></section>
</main>

<script>
var $=M.$, n=M.n, esc=M.esc;
var _cols=[], _list=[], _alias={}, _ready=false, MAX=200;

function load(){
  $('sum').className='loading'; $('sum').textContent='불러오는 중…';
  $('body').className='loading'; $('body').textContent='불러오는 중…'; $('cnt').textContent='';
  _ready=false;
  M.form('/prod/whStockList.do',{ findData:'', asOfDt:'' }).then(function(res){
    var wh=res.wh||[], rows=res.data||[], seen={}, by={};
    _cols=[]; _list=[];
    wh.forEach(function(w){ if(w.useYn==='Y'){ _cols.push({ cd:w.whCd, nm:w.whNm||w.whCd }); seen[w.whCd]=1; } });
    rows.forEach(function(r){
      var q=n(r.curQty), cd=String(r.prodCd||''), o;
      if(!cd) return;
      if(!seen[r.whCd] && q){ var w=wh.filter(function(x){ return x.whCd===r.whCd; })[0]; _cols.push({ cd:r.whCd, nm:(w&&w.whNm)||r.whCd||'창고 없음' }); seen[r.whCd]=1; }
      o=by['_'+cd]; if(!o){ o=by['_'+cd]={ cd:cd, nm:r.prodNm||'', spec:r.spec||'', q:{}, tot:0 }; o.key=M.norm(cd+' '+o.nm+' '+o.spec); _list.push(o); }
      o.q[r.whCd]=(o.q[r.whCd]||0)+q; o.tot+=q;
    });
    var s=$('whSel'), keep=s.value;
    s.innerHTML='<option value="">전체 창고</option>'+_cols.map(function(c){ return '<option value="'+esc(c.cd)+'">'+esc(c.nm)+'</option>'; }).join('');
    s.value=keep; if(s.value!==keep) s.value='';
    _ready=true; draw();
  }).catch(function(e){
    $('sum').className=''; $('sum').innerHTML='<div class="empty">—</div>';
    $('body').className=''; $('body').innerHTML='<div class="err">조회하지 못했습니다. '+esc(M.errMsg(e))+'<button type="button" onclick="load()">다시</button></div>';
  });
}
/* 매칭코드 → 주코드 (stock.jsp 와 같은 표) — 못 읽어도 화면은 그대로 쓴다 */
function loadAlias(){
  M.form('/prod/extItemList.do',{}).then(function(res){
    (res.data||[]).forEach(function(o){ if(o.prodCd && o.extItemCd && String(o.extItemCd)!==String(o.prodCd)) _alias[M.norm(o.extItemCd)]=String(o.prodCd); });
    if($('q').value) draw();
  }).catch(function(){});
}
/* 구역 = 창고코드 앞 글자(A1·A2 → A) */
function zoneOf(c){ return String(c.cd||'').replace(/[0-9].*$/,''); }
function pick(i){ var c=_cols[i], s=$('whSel'); if(!c) return; s.value=(s.value===c.cd)?'':c.cd; draw(); }
function draw(){
  if(!_ready) return;
  var raw=$('q').value.trim(), main=raw?_alias[M.norm(raw)]:'', key=M.norm(raw), wc=$('whSel').value, nz=$('nz').checked;
  /* 창고별 합계 = 찾은 품목 기준. 창고를 골라도 다른 창고 합계는 그대로 보인다 */
  var hit=_list.filter(function(o){ return !raw || (main ? o.cd===main : o.key.indexOf(key)>=0); });
  var sum={}, kinds={};
  hit.forEach(function(o){ _cols.forEach(function(c){ var q=o.q[c.cd]||0; if(q){ sum[c.cd]=(sum[c.cd]||0)+q; kinds[c.cd]=(kinds[c.cd]||0)+1; } }); });
  $('sum').className='tiles';
  $('sum').innerHTML=_cols.map(function(c,i){
    return '<div class="tile tap'+(i>0 && zoneOf(c)!==zoneOf(_cols[i-1])?' nl':'')+(wc===c.cd?' on':'')+'" onclick="pick('+i+')"><span>'+esc(c.nm)+'</span><b class="'+((sum[c.cd]||0)<0?'red':'teal')+'">'+M.fmtQ(sum[c.cd]||0)+'</b><em>'+(kinds[c.cd]||0).toLocaleString()+'품목</em></div>';
  }).join('') || '<div class="empty">등록된 창고가 없습니다.</div>';
  var rows=hit.filter(function(o){
    if(!nz) return true;
    return wc ? !!(o.q[wc]||0) : _cols.some(function(c){ return !!(o.q[c.cd]||0); });
  });
  var h=main ? '<div class="sub-hint">🔖 <b>'+esc(raw)+'</b> 는 서브코드입니다 → 주코드 <b>'+esc(main)+'</b> 로 찾았습니다.</div>' : '';
  $('cnt').textContent=rows.length.toLocaleString()+'품목'; $('body').className='';
  if(!rows.length){ $('body').innerHTML=h+'<div class="empty">맞는 품목이 없습니다.</div>'; return; }
  $('body').innerHTML=h+'<div class="list" style="margin-top:0">'+rows.slice(0,MAX).map(function(o){
    var v=wc ? (o.q[wc]||0) : o.tot;
    return '<div class="wh"><div class="t"><div class="k">'+esc(o.nm||o.cd)+'<small><i class="cd">'+esc(o.cd)+'</i>'+(o.spec?' · '+esc(o.spec):'')+'</small></div>'
      +'<div class="v'+(v<0?' neg':'')+'">'+M.fmtQ(v)+(wc?'<small>전체 '+M.fmtQ(o.tot)+'</small>':'')+'</div></div>'
      +'<div class="chips">'+_cols.filter(function(c){ return !!(o.q[c.cd]||0); }).map(function(c){
        return '<span'+(wc===c.cd?' class="on"':'')+'>'+esc(c.nm)+'<b'+(o.q[c.cd]<0?' class="neg"':'')+'>'+M.fmtQ(o.q[c.cd])+'</b></span>'; }).join('')+'</div></div>';
  }).join('')+'</div>'+(rows.length>MAX?'<p class="note">앞 '+MAX+'품목만 보입니다(전체 '+rows.length.toLocaleString()+'). 상품코드나 품명으로 좁혀 주세요.</p>':'');
}

/* QR 찍기 — 박스의 품목코드(서브코드도 된다)를 읽어 그 품목만 보인다. 재고가 없는 품목이면 「재고 있는 것만」 을 끈다 (2026-12-31) */
function scan(){
  M.scan(function(t){
    if(!_ready){ _toast('재고를 불러오는 중입니다. 잠시 뒤 다시 찍어 주세요.','error'); return; }
    var k=M.norm(t), cd=_alias[k]||'', o=_list.filter(function(x){ return cd ? x.cd===cd : M.norm(x.cd)===k; })[0];
    if(!o){ _toast('재고 자료에 없는 코드입니다 : '+esc(t.slice(0,60)),'error'); return; }
    $('q').value=t; $('whSel').value='';
    if(!_cols.some(function(c){ return !!(o.q[c.cd]||0); })) $('nz').checked=false;
    draw(); window.scrollTo(0,0);
  });
}

/* ---------- 시작 ---------- */
M.tabbar('whstock');
M.session().then(function(){ load(); loadAlias(); }).catch(function(){});
</script>
</body>
</html>
