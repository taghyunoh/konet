/* 월별 출고현황 「🏭 매입처별 보기」 (2026-12-03 사용자 「여기에서 매입처 별로 볼수있나요 — 매입이 같은 코드가 매입처가 다를 수도 있는 경우 감안해서, 공간이 부족하면 별도 화면도 가능」)
   · 월별 출고현황(stockOutMonth.jsp) 위에 화면 가득 뜨는 겹 화면 — 기간은 그 화면에서 조회한 그대로, 출고 수량도 그 화면이 이미 받은 것(RAW.months)을 쓴다.
   · 행 = 매입처 ▸ 품목 · 열 = 현재고 · 기간 매입 · 기간 출고 · 년월(최근월부터). 달 칸 = 그 품목 출고(굵게) + 그 매입처에서 들어온 수량(파랑 「입」).
   · 매입 = 수불원장의 매입 줄(/prod/stockInByVendor.do — 출고 · 현재고와 같은 단위, 하단 「입고내역」과 같은 줄).
   · ★품목의 매입처를 정하는 차례 (값을 지어내지 않는다 — 출고에는 매입처가 없어 «이 출고가 어느 매입처 것»인지는 알 수 없다) :
       ① 조회 기간 안에 매입한 매입처 전부 — 둘 이상이면 «매입처 여러 곳» 품목 : 매입처마다 줄을 두고, 매입 수량은 매입처별 실제 값, 출고 수량은 품목 전체를 그대로 보이며 ※ 를 붙인다
          (나누어 적지 않는다). 매입처 합계에는 「※ 여러 곳 품목」 출고를 따로 적고, 맨 위 전체 합계는 품목을 한 번만 센다.
       ② 기간 안에 매입이 없으면 → 기간 앞의 마지막 매입처(「기간 내 매입 없음 · 마지막 yyyy-mm-dd」)
       ③ 매입 기록이 아예 없으면 → 품목 등록의 매입처(「품목 등록 매입처」)
       ④ 그것도 없으면 → 「(매입 기록 없음)」 묶음
     기간 앞에 다른 매입처에서 산 적이 있으면 「전 매입처」 꼬리표로 알린다.
   · 출고가 있는 품목만 보인다(용차비용 · 동판비용처럼 매입만 있고 출고가 없는 줄은 여기 안 나온다).
   · 이 파일은 화면의 전역(RAW · CTX · toast · somFindNow)을 빌려 쓴다. 다른 화면에서는 쓰지 않는다. */
(function(){
  'use strict';
  var ST = { rows:null, key:'', fold:{}, q:'', showIn:true, model:null, tm:null };
  var NONE = '~none';

  function E(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
  function N(v){ return Math.round(Number(v)||0).toLocaleString(); }
  function gv(id){ var e=document.getElementById(id); return e ? (''+(e.value||'')) : ''; }
  function d8(v){ return (''+(v||'')).split('-').join(''); }
  function ymL(ym){ ym=''+ym; return ym.length===6 ? ym.slice(0,4)+'-'+ym.slice(4,6) : ym; }
  function dtL(d){ d=''+(d||''); return d.length===8 ? d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8) : d; }
  function say(s){ if(typeof window.toast==='function') window.toast(s); else alert(s); }
  var NL = String.fromCharCode(10);

  function css(){
    if(document.getElementById('sovCss')) return;
    var s=document.createElement('style'); s.id='sovCss';
    s.textContent=[
      '#sovLay{ position:fixed; left:0; top:0; right:0; bottom:0; z-index:900; background:#f5f7f9; display:none; flex-direction:column; font-size:13px; color:#1f2a37; }',
      '#sovLay.on{ display:flex; }',
      '#sovLay .hd{ display:flex; align-items:center; gap:8px; flex-wrap:wrap; padding:10px 12px 8px; background:#fff; border-bottom:1px solid #dbe2ea; }',
      '#sovLay .hd h3{ margin:0 6px 0 0; font-size:17px; }',
      '#sovLay .hd .pr{ color:#4a5866; font-weight:700; }',
      '#sovLay .hd input[type=text]{ height:32px; border:1px solid #dbe2ea; border-radius:7px; padding:0 10px; width:230px; font-size:13px; }',
      '#sovLay .hd .b{ height:32px; border:1px solid #dbe2ea; background:#fff; border-radius:7px; padding:0 12px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; white-space:nowrap; }',
      '#sovLay .hd .b:hover{ border-color:#137a6c; }',
      '#sovLay .hd .b.x{ background:#137a6c; color:#fff; border-color:#137a6c; }',
      '#sovLay .hd label{ display:inline-flex; align-items:center; gap:4px; font-weight:700; color:#37475a; cursor:pointer; white-space:nowrap; }',
      '#sovLay .nt{ padding:6px 12px; background:#fff; border-bottom:1px solid #e6ebf0; color:#4a5866; font-size:12px; line-height:1.55; }',
      '#sovLay .nt b{ color:#137a6c; }',
      '#sovLay .sm{ padding:6px 12px; font-weight:700; color:#37475a; }',
      '#sovLay .sm b{ color:#137a6c; }',
      '#sovLay .sm .w{ color:#b45309; }',
      '#sovLay .bx{ flex:1 1 auto; min-height:0; overflow:auto; margin:0 12px 12px; background:#fff; border:1px solid #dbe2ea; border-radius:8px; }',
      '#sovLay table{ border-collapse:separate; border-spacing:0; min-width:100%; }',
      '#sovLay th, #sovLay td{ border-right:1px solid #e6ebf0; border-bottom:1px solid #e6ebf0; padding:4px 8px; white-space:nowrap; text-align:right; }',
      '#sovLay thead th{ position:sticky; top:0; z-index:3; background:#dbeef5; font-weight:700; text-align:center; height:30px; }',
      '#sovLay thead th.c0{ left:0; z-index:4; text-align:left; }',
      '#sovLay td.c0{ position:sticky; left:0; z-index:2; background:#fff; text-align:left; max-width:620px; min-width:300px; overflow:hidden; text-overflow:ellipsis; }',
      '#sovLay tr.vh td{ background:#eef6f4; font-weight:700; cursor:pointer; border-top:1px solid #c9dcd7; }',
      '#sovLay tr.vh td.c0{ background:#e3f1ee; }',
      '#sovLay tr.vh:hover td{ background:#e3f1ee; }',
      '#sovLay tr.vh .ar{ display:inline-block; width:14px; color:#137a6c; }',
      '#sovLay tr.vh small{ font-weight:600; color:#6b7a89; margin-left:6px; }',
      '#sovLay tbody.fold tr.it{ display:none; }',
      '#sovLay tr.it td.c0{ padding-left:26px; }',
      '#sovLay tr.it:hover td{ background:#fbf7ea; }',
      '#sovLay tr.it .cd{ color:#0e6657; font-weight:700; cursor:pointer; text-decoration:underline dotted; }',
      '#sovLay tr.it .nm{ color:#37475a; margin-left:6px; }',
      '#sovLay .tg{ display:inline-block; margin-left:6px; padding:0 6px; border-radius:9px; font-size:11px; font-weight:700; line-height:17px; vertical-align:1px; }',
      '#sovLay .tg.mu{ background:#fde8c8; color:#9a4d00; }',
      '#sovLay .tg.ol{ background:#e9edf2; color:#566575; }',
      '#sovLay .tg.ms{ background:#e6e9fb; color:#3b46a1; }',
      '#sovLay .tg.pv{ background:#f3e8fb; color:#6b3aa0; }',
      '#sovLay td b{ font-weight:700; }',
      '#sovLay td i{ display:block; font-style:normal; font-size:11px; color:#1d5fbf; line-height:13px; }',
      '#sovLay table.noin td i{ display:none; }',
      '#sovLay td.sh b{ color:#9a4d00; }',
      '#sovLay td.neg{ color:#c0392b; font-weight:700; }',
      '#sovLay td.st{ background:#fff8ee; }',
      '#sovLay tr.vh td.st{ background:#f4efe2; }',
      '#sovLay td.in{ color:#1d5fbf; font-weight:700; }',
      '#sovLay td.tt{ background:#fffbe8; font-weight:700; }',
      '#sovLay tr.vh td.tt{ background:#f3efd6; }',
      '#sovLay td.z{ color:#c3ccd6; }',
      '#sovLay .emp{ padding:40px; text-align:center; color:#8a98a8; }'
    ].join(NL);
    document.head.appendChild(s);
  }

  function shell(){
    var L=document.getElementById('sovLay'); if(L) return L;
    css();
    L=document.createElement('div'); L.id='sovLay';
    L.innerHTML=''
      +'<div class="hd">'
      +  '<h3>🏭 월별 출고현황 — 매입처별</h3><span class="pr" id="sovPr"></span>'
      +  '<input type="text" id="sovQ" placeholder="매입처 / 품목코드 / 품목명 거르기" title="치고 Enter — 매입처 이름으로 걸면 그 매입처 품목 전부, 품목으로 걸면 그 품목이 있는 매입처만 펼쳐서 보입니다">'
      +  '<button class="b" id="sovFoldBtn" type="button">모두 펴기</button>'
      +  '<label title="달 칸의 파란 「입」 = 그 달에 그 매입처에서 들어온 수량(매입 − 매입 반품). 끄면 출고만 보입니다"><input type="checkbox" id="sovIn" checked> 매입 수량도</label>'
      +  '<button class="b" id="sovXls" type="button">📥 엑셀</button>'
      +  '<span style="flex:1 1 auto"></span>'
      +  '<button class="b x" id="sovClose" type="button" title="Esc">← 사업장별 표로</button>'
      +'</div>'
      +'<div class="nt">행 = <b>매입처 ▸ 품목</b>. 달 칸의 굵은 숫자 = 그 품목의 <b>출고</b>(사업장 전체), 파란 <b>입</b> = 그 달 <b>그 매입처에서 들어온 수량</b>(수불원장 매입 줄 · 반품은 뺌). '
      +  '품목의 매입처는 <b>조회 기간 안에 매입한 곳</b>으로 잡고, 없으면 그 앞의 <b>마지막 매입처</b>, 그것도 없으면 <b>품목 등록의 매입처</b>입니다. '
      +  '한 품목을 <b>여러 매입처</b>에서 샀으면 매입처마다 줄이 생깁니다 — 출고에는 매입처가 적히지 않아 나눌 수 없으므로 출고는 <b>품목 전체 수량을 그대로</b> 보이고 <span style="color:#9a4d00;font-weight:700">※ 주황</span>으로 표시합니다(맨 위 합계는 한 번만 셉니다). '
      +  '매입처 줄을 누르면 품목이 펼쳐지고, 품목코드를 누르면 사업장별 표에서 그 품목을 봅니다.</div>'
      +'<div class="sm" id="sovSm"></div>'
      +'<div class="bx" id="sovBx"><div class="emp">불러오는 중…</div></div>';
    document.body.appendChild(L);
    document.getElementById('sovClose').onclick=close;
    document.getElementById('sovFoldBtn').onclick=function(){ foldAll(anyOpen()); };   /* 펼쳐진 것이 있으면 모두 접고, 없으면 모두 편다 */
    document.getElementById('sovIn').onchange=function(){ ST.showIn=this.checked; var t=document.querySelector('#sovBx table'); if(t) t.className=ST.showIn?'':'noin'; };
    document.getElementById('sovXls').onclick=excel;
    var q=document.getElementById('sovQ'), tmr=null;
    q.onkeydown=function(ev){ if(ev.key==='Enter'){ if(tmr){ clearTimeout(tmr); tmr=null; } ST.q=q.value.trim(); paint(); } };
    q.oninput=function(){ if(tmr) clearTimeout(tmr); tmr=setTimeout(function(){ tmr=null; ST.q=q.value.trim(); paint(); }, 350); };
    document.getElementById('sovBx').onclick=function(ev){
      var t=ev.target, cd=t.closest ? t.closest('.cd') : null;
      if(cd){ pick(cd.getAttribute('data-cd')); return; }
      var vh=t.closest ? t.closest('tr.vh') : null;
      if(vh){ var tb=vh.parentNode, k=tb.getAttribute('data-v'); var f=!tb.classList.contains('fold'); tb.classList.toggle('fold', f); ST.fold[k]=f; arrow(tb); foldBtn(); }
    };
    document.addEventListener('keydown', function(ev){ if(ev.key==='Escape' && L.classList.contains('on')){ ev.stopPropagation(); ev.preventDefault(); close(); } }, true);
    return L;
  }
  function arrow(tb){ var a=tb.querySelector('.ar'); if(a) a.textContent=tb.classList.contains('fold') ? '▸' : '▾'; }
  function anyOpen(){ return !!document.querySelector('#sovBx tbody[data-v]:not(.fold)'); }
  function foldBtn(){ var b=document.getElementById('sovFoldBtn'); if(b) b.textContent=anyOpen() ? '모두 접기' : '모두 펴기'; }
  function foldAll(f){
    var l=document.querySelectorAll('#sovBx tbody[data-v]'), i;
    for(i=0;i<l.length;i++){ l[i].classList.toggle('fold', f); ST.fold[l[i].getAttribute('data-v')]=f; arrow(l[i]); }
    ST.foldDef=f; foldBtn();
  }
  function close(){ var L=document.getElementById('sovLay'); if(L) L.classList.remove('on'); }
  /* 품목코드 → 사업장별 표에서 그 품목 */
  function pick(cd){
    if(!cd) return;
    close();
    var q=document.getElementById('q'); if(q){ q.value=cd; if(typeof window.somFindNow==='function') window.somFindNow(); }
  }

  window.somVendorOpen=function(){
    if(!window.RAW){ say('먼저 [🔍 조회]를 누르세요.'); return; }
    var sb=document.getElementById('somBtn');
    if(sb && sb.classList.contains('due')){ say('기간이 바뀌었습니다 — 먼저 [🔍 조회]를 누르세요.'); return; }
    var L=shell(); L.classList.add('on');
    var fr=gv('frDt'), to=gv('toDt');
    document.getElementById('sovPr').textContent=fr+' ~ '+to;
    var key=d8(fr)+'|'+d8(to);
    if(ST.rows && ST.key===key && ST.raw===window.RAW){ paint(); return; }
    document.getElementById('sovBx').innerHTML='<div class="emp">매입 내역을 불러오는 중…</div>'; document.getElementById('sovSm').innerHTML='';
    fetch((window.CTX||'')+'/prod/stockInByVendor.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'frDt='+encodeURIComponent(d8(fr))+'&toDt='+encodeURIComponent(d8(to)) })
      .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
      .then(function(j){ if(!j || !Array.isArray(j.rows)) throw new Error('응답 형식이 다릅니다(서버가 아직 옛 판일 수 있습니다)'); ST.rows=j.rows; ST.key=key; ST.raw=window.RAW; ST.fold={}; ST.foldDef=true; paint(); })
      .catch(function(e){ document.getElementById('sovBx').innerHTML='<div class="emp">매입 내역을 못 불러왔습니다 : '+E(e.message)+'</div>'; });
  };

  /* 매입처 ▸ 품목 × 년월 */
  function build(){
    var RAW=window.RAW, fr=d8(gv('frDt'));
    var P={}, pord=[];
    (RAW.months||[]).forEach(function(r){
      var cd=''+(r.prodCd||''), ym=''+(r.ym||''), q=Number(r.outQty)||0; if(!cd||!ym) return;
      var p=P[cd]; if(!p){ p=P[cd]={ cd:cd, nm:''+(r.prodNm||''), out:{}, outTot:0 }; pord.push(cd); }
      if(!p.nm && r.prodNm) p.nm=''+r.prodNm;
      p.out[ym]=(p.out[ym]||0)+q; p.outTot+=q;
    });
    var stock={}; (RAW.stock||[]).forEach(function(s){ stock[''+s.prodCd]=Number(s.curQty)||0; });
    var VN={}, PV={}, MV={};
    (ST.rows||[]).forEach(function(r){
      var cd=''+(r.prodCd||''), vc=''+(r.vendorCd||''), vn=(''+(r.vendorNm||'')).trim(); if(!cd) return;
      if(vn && !VN[vc]) VN[vc]=vn;
      if(r.kind==='M'){ if(vc) MV[cd]=vc; return; }
      var m=PV[cd]||(PV[cd]={}), x=m[vc]||(m[vc]={ v:vc, inq:{}, inTot:0, rtnTot:0, lastDt:'', has:false, prevDt:'' });
      var ld=''+(r.lastDt||''), ym=''+(r.ym||''), iq=Number(r.inQty)||0, rq=Number(r.rtnQty)||0;
      if(!fr || ld>=fr){ x.has=true; x.inq[ym]=(x.inq[ym]||0)+iq+rq; x.inTot+=iq; x.rtnTot+=rq; if(ld>x.lastDt) x.lastDt=ld; }
      else if(ld>x.prevDt) x.prevDt=ld;      /* 기간 앞의 매입 — 마지막 날짜만 */
    });
    var G={}, gord=[], yset={};
    function grp(vc){ var g=G[vc]; if(!g){ g=G[vc]={ v:vc, nm:(vc===NONE ? '(매입 기록 없음)' : (VN[vc]||('매입처 '+vc))), items:[], inq:{}, out:{}, inTot:0, rtnTot:0, outSole:0, outSh:0, nSh:0 }; gord.push(vc); } return g; }
    var nMulti=0, nNone=0, outNone=0, nOld=0, nMst=0;
    pord.forEach(function(cd){
      var p=P[cd], m=PV[cd]||{}, ks=Object.keys(m), cur=ks.filter(function(k){ return m[k].has; });
      Object.keys(p.out).forEach(function(ym){ yset[ym]=1; });
      p.cur=(cd in stock) ? stock[cd] : null;
      var prev=ks.filter(function(k){ return m[k].prevDt; }).sort(function(a,b){ return m[b].prevDt.localeCompare(m[a].prevDt); });
      var use=[];
      if(cur.length){ cur.sort(function(a,b){ return (m[b].inTot+m[b].rtnTot)-(m[a].inTot+m[a].rtnTot) || a.localeCompare(b); }); cur.forEach(function(k){ use.push({ v:k, basis:'P', x:m[k] }); }); }
      else if(prev.length){ use.push({ v:prev[0], basis:'L', x:null, lastDt:m[prev[0]].prevDt }); nOld++; }
      else if(MV[cd]){ use.push({ v:MV[cd], basis:'M', x:null }); nMst++; }
      else { use.push({ v:NONE, basis:'N', x:null }); nNone++; outNone+=p.outTot; }
      p.multi=cur.length>1; if(p.multi) nMulti++;
      /* 기간 앞에 «지금 매입처가 아닌» 곳에서 산 적 — 꼬리표로만 */
      var now={}; use.forEach(function(u){ now[u.v]=1; });
      p.prevOther=prev.filter(function(k){ return !now[k]; }).map(function(k){ return { nm:VN[k]||k, dt:m[k].prevDt }; });
      p.vs=use.map(function(u){ return { nm:(u.v===NONE?'':(VN[u.v]||u.v)), inTot:u.x?u.x.inTot+u.x.rtnTot:0 }; });
      use.forEach(function(u){
        var g=grp(u.v); g.items.push({ p:p, u:u });
        if(u.x){ g.inTot+=u.x.inTot; g.rtnTot+=u.x.rtnTot; Object.keys(u.x.inq).forEach(function(ym){ g.inq[ym]=(g.inq[ym]||0)+u.x.inq[ym]; yset[ym]=1; }); }
        if(p.multi){ g.outSh+=p.outTot; g.nSh++; } else g.outSole+=p.outTot;
        Object.keys(p.out).forEach(function(ym){ g.out[ym]=(g.out[ym]||0)+p.out[ym]; });
      });
    });
    gord.forEach(function(k){ G[k].items.sort(function(a,b){ return b.p.outTot-a.p.outTot || a.p.cd.localeCompare(b.p.cd); }); });
    gord.sort(function(a,b){ if((a===NONE)!==(b===NONE)) return a===NONE ? 1 : -1; var A=G[a], B=G[b]; return (B.outSole+B.outSh)-(A.outSole+A.outSh) || A.nm.localeCompare(B.nm); });
    var yord=Object.keys(yset).sort(function(a,b){ return b.localeCompare(a); });
    return { P:P, pord:pord, G:G, gord:gord, yord:yord, nMulti:nMulti, nNone:nNone, outNone:outNone, nOld:nOld, nMst:nMst };
  }

  /* 거르기 — 매입처 이름·코드에 걸리면 그 매입처 전부, 아니면 품목코드·품목명에 걸린 품목만 */
  function view(m){
    var q=(ST.q||'').toLowerCase(), out=[];
    m.gord.forEach(function(k){
      var g=m.G[k], its=g.items;
      if(q){
        var gv2=(g.nm+' '+(k===NONE?'':k)).toLowerCase().indexOf(q)>=0;
        if(!gv2) its=its.filter(function(it){ return (it.p.cd+' '+it.p.nm).toLowerCase().indexOf(q)>=0; });
        if(!its.length) return;
      }
      var v={ g:g, k:k, items:its, inq:{}, out:{}, inTot:0, outSole:0, outSh:0, nSh:0, part:its.length!==g.items.length };
      its.forEach(function(it){ var p=it.p, x=it.u.x;
        if(x){ v.inTot+=x.inTot+x.rtnTot; Object.keys(x.inq).forEach(function(ym){ v.inq[ym]=(v.inq[ym]||0)+x.inq[ym]; }); }
        if(p.multi){ v.outSh+=p.outTot; v.nSh++; } else v.outSole+=p.outTot;
        Object.keys(p.out).forEach(function(ym){ v.out[ym]=(v.out[ym]||0)+p.out[ym]; }); });
      out.push(v);
    });
    return out;
  }

  function tags(it){
    var p=it.p, u=it.u, h='';
    if(p.multi){ var tot=0; p.vs.forEach(function(v){ tot+=Math.max(0, v.inTot); });
      h+='<span class="tg mu" title="'+E('이 품목은 조회 기간에 매입처 '+p.vs.length+'곳에서 샀습니다'+NL+p.vs.map(function(v){ return '· '+v.nm+' : 매입 '+N(v.inTot)+(tot>0?' ('+Math.round(Math.max(0,v.inTot)*100/tot)+'%)':''); }).join(NL)+NL+'출고에는 매입처가 적히지 않아 나눌 수 없습니다 — 출고는 품목 전체 수량입니다(※).')+'">매입처 '+p.vs.length+'곳</span>'; }
    if(u.basis==='L') h+='<span class="tg ol" title="조회 기간 안에는 매입이 없습니다 — 그 앞의 마지막 매입처로 보였습니다">기간 내 매입 없음 · 마지막 '+E(dtL(u.lastDt))+'</span>';
    if(u.basis==='M') h+='<span class="tg ms" title="매입 기록이 없어 품목 등록에 적힌 매입처로 보였습니다">품목 등록 매입처</span>';
    if(p.prevOther && p.prevOther.length) h+='<span class="tg pv" title="'+E('조회 기간 앞에는 다른 매입처에서 샀습니다'+NL+p.prevOther.map(function(o){ return '· '+o.nm+' (마지막 '+dtL(o.dt)+')'; }).join(NL))+'">전 매입처 '+E(p.prevOther[0].nm)+(p.prevOther.length>1?' 외':'')+'</span>';
    return h;
  }
  function cellOI(o, i, sh){ if(!o && !i) return '<td class="z">·</td>';
    return '<td'+(sh&&o?' class="sh"':'')+'>'+(o?'<b>'+N(o)+(sh?'※':'')+'</b>':'<b class="z" style="font-weight:400;color:#c3ccd6">·</b>')+(i?'<i>입 '+N(i)+'</i>':'')+'</td>'; }

  function paint(){
    var bx=document.getElementById('sovBx'), sm=document.getElementById('sovSm'); if(!bx) return;
    var t0=Date.now(), m=ST.model=build(), vs=view(m), q=ST.q;
    if(!vs.length){ bx.innerHTML='<div class="emp">'+(q?'「'+E(q)+'」에 걸리는 매입처·품목이 없습니다.':'해당 기간에 출고가 없습니다.')+'</div>'; sm.innerHTML=''; return; }
    var seen={}, gOut=0, gIn=0, nP=0, nSh=0;
    vs.forEach(function(v){ gIn+=v.inTot; v.items.forEach(function(it){ if(!seen[it.p.cd]){ seen[it.p.cd]=1; nP++; gOut+=it.p.outTot; if(it.p.multi) nSh++; } }); });
    var Y=m.yord, h='<table'+(ST.showIn?'':' class="noin"')+'><thead><tr><th class="c0">매입처 ▸ 품목</th><th title="품목 현재고 — 사업장별 표의 맨 위 줄과 같은 값">현재고</th><th title="조회 기간에 그 매입처에서 들어온 수량(매입 − 매입 반품)">기간 매입</th><th title="조회 기간 출고(사업장 전체)">기간 출고</th>';
    Y.forEach(function(ym){ h+='<th>'+E(ymL(ym))+'</th>'; });
    h+='</tr></thead>';
    vs.forEach(function(v){
      var g=v.g, fold=q ? false : (v.k in ST.fold ? ST.fold[v.k] : (ST.foldDef!==false));
      h+='<tbody data-v="'+E(v.k)+'"'+(fold?' class="fold"':'')+'>';
      h+='<tr class="vh"><td class="c0" title="'+E(g.nm+(v.k===NONE?' — 매입 기록도 품목 등록의 매입처도 없는 품목(삼성 직송·재고 조정으로만 들어온 품목 등)':' [매입처 코드 '+v.k+']'))+'"><span class="ar">'+(fold?'▸':'▾')+'</span>'+E(g.nm)
        +'<small>'+N(v.items.length)+'품목'+(v.part?' (전체 '+N(g.items.length)+' 중)':'')+(v.nSh?' · 여러 곳 품목 '+N(v.nSh):'')+'</small></td>'
        +'<td class="st"></td>'
        +'<td class="in">'+(v.inTot?N(v.inTot):'')+'</td>'
        +'<td class="tt"'+(v.outSh?' title="'+E('이 매입처에서만 산 품목 출고 '+N(v.outSole)+NL+'※ 다른 매입처에서도 산 품목 출고 '+N(v.outSh)+' — 그 매입처 줄에도 같은 수량이 보입니다')+'"':'')+'>'+N(v.outSole+v.outSh)+(v.outSh?'<i style="color:#9a4d00">※ '+N(v.outSh)+' 포함</i>':'')+'</td>';
      Y.forEach(function(ym){ h+=cellOI(v.out[ym], v.inq[ym], false); });
      h+='</tr>';
      v.items.forEach(function(it){ var p=it.p, x=it.u.x, inT=x ? x.inTot+x.rtnTot : 0;
        h+='<tr class="it"><td class="c0" title="'+E(p.cd+' '+p.nm)+'"><span class="cd" data-cd="'+E(p.cd)+'" title="사업장별 표에서 이 품목 보기">'+E(p.cd)+'</span><span class="nm">'+E(p.nm)+'</span>'+tags(it)+'</td>'
          +'<td class="st'+(p.cur!=null && p.cur<0?' neg':'')+'">'+(p.cur==null?'':N(p.cur))+'</td>'
          +'<td class="in"'+(x && x.rtnTot?' title="'+E('매입 '+N(x.inTot)+' · 반품 '+N(x.rtnTot))+'"':'')+'>'+(x?N(inT):'')+'</td>'
          +'<td class="tt'+(p.multi?' sh':'')+'">'+N(p.outTot)+(p.multi?'※':'')+'</td>';
        Y.forEach(function(ym){ h+=cellOI(p.out[ym], x ? x.inq[ym] : 0, p.multi); });
        h+='</tr>'; });
      h+='</tbody>';
    });
    h+='</table>';
    bx.innerHTML=h; foldBtn();
    var nV=vs.filter(function(v){ return v.k!==NONE; }).length, none=null; vs.forEach(function(v){ if(v.k===NONE) none=v; });
    sm.innerHTML='매입처 <b>'+N(nV)+'</b>곳 · 품목 <b>'+N(nP)+'</b>종 · 기간 출고 <b>'+N(gOut)+'</b> · 기간 매입 <b>'+N(gIn)+'</b>'
      +(nSh?' · <span class="w" title="조회 기간에 매입처 둘 이상에서 산 품목 — 매입처마다 줄이 있고 출고는 품목 전체 수량(※)입니다. 위 「기간 출고」는 품목을 한 번만 셉니다">매입처 여러 곳 품목 '+N(nSh)+'종</span>':'')
      +(none?' · <span class="w" title="매입 기록도 품목 등록의 매입처도 없는 품목 — 맨 아래 「(매입 기록 없음)」 묶음">매입 기록 없는 품목 '+N(none.items.length)+'종(출고 '+N(none.outSole+none.outSh)+')</span>':'')
      +(q?' · <span style="color:#6b7a89">「'+E(q)+'」로 거름</span>':'')
      +' <span style="color:#8a98a8;font-weight:600">· 그리기 '+((Date.now()-t0)/1000).toFixed(1)+'초</span>';
  }

  /* 엑셀 — 화면 표 그대로 + 월별 출고현황 엑셀과 같은 서식 (2026-12-03 사용자 「여기 엑셀출력도 다른 스타일 같이」) :
       맨 위 조건 줄 · ※ 설명 줄 · 머리 2줄(하늘 BDD7EE / DEEAF6 — 달마다 「출고 | 매입」, [매입 수량도]를 끄면 출고만) · 매입처 줄(연두) 아래 그 품목 줄 ·
       현재고 살구(마이너스 빨강) · 기간 매입 파랑 · 기간 출고 노랑 · 빈 출고 칸 옅은 회색 · 맨 아래 합계 회색 · 틀 고정(품목코드 · 품목명 / 머리 4줄).
       여러 곳 품목의 출고는 «주황 글자»(숫자는 그대로 숫자 — 화면의 ※) + 「구분」 칸에 「매입처 n곳 ※」. 합계 줄은 품목을 한 번만 센다.
       거르기 · 접힘과 상관없이 «지금 걸러진» 매입처의 품목을 전부 편 채로 낸다. 스타일본(xlsx-js-style)이 없으면 서식 없이 값만 나간다(월별 출고현황과 같다). */
  function excel(){
    var m=ST.model; if(!m){ say('출력할 자료가 없습니다.'); return; }
    var vs=view(m); if(!vs.length){ say('출력할 자료가 없습니다.'); return; }
    var Y=m.yord, fr=gv('frDt'), to=gv('toDt'), withIn=!!ST.showIn, per=withIn?2:1, FIX=6, W=FIX+Y.length*per, c;
    var aoa=[], meta=[], merges=[], shRow={};
    var seen={}, gOut=0, gIn=0, nP=0, nSh=0, yOut={}, yIn={};
    vs.forEach(function(v){ gIn+=v.inTot; Y.forEach(function(ym){ yIn[ym]=(yIn[ym]||0)+(v.inq[ym]||0); });
      v.items.forEach(function(it){ var p=it.p; if(seen[p.cd]) return; seen[p.cd]=1; nP++; gOut+=p.outTot; if(p.multi) nSh++;
        Y.forEach(function(ym){ yOut[ym]=(yOut[ym]||0)+(p.out[ym]||0); }); }); });
    var nV=vs.filter(function(v){ return v.k!==NONE; }).length;
    aoa.push(['월별 출고현황 — 매입처별   기간 '+fr+' ~ '+to+'   ·   매입처 '+N(nV)+'곳 · 품목 '+N(nP)+'종 · 기간 출고 '+N(gOut)+' · 기간 매입 '+N(gIn)+(ST.q?'   ·   거르기 「'+ST.q+'」':'')]); meta.push('date');
    aoa.push(['※ 주황 숫자 = 매입처 여러 곳에서 산 품목의 출고 — 출고에는 매입처가 적히지 않아 나눌 수 없으므로 품목 전체 수량을 그 매입처들 줄에 똑같이 보입니다. 맨 아래 합계는 품목을 한 번만 셉니다. 매입 = 그 매입처에서 들어온 수량(매입 − 반품).']); meta.push('note');
    var h1=['매입처 / 품목코드','품목명','구분','현재고','기간 매입','기간 출고'], h2=['','','','','',''];
    Y.forEach(function(ym){ h1.push(ymL(ym)); if(withIn){ h1.push(''); h2.push('출고'); h2.push('매입'); } else h2.push(''); });
    aoa.push(h1); meta.push('hdr'); aoa.push(h2); meta.push('hdr');
    merges.push({s:{r:0,c:0},e:{r:0,c:W-1}}); merges.push({s:{r:1,c:0},e:{r:1,c:W-1}});
    for(c=0;c<FIX;c++) merges.push({s:{r:2,c:c},e:{r:3,c:c}});
    Y.forEach(function(ym, i){ var c0=FIX+i*per; merges.push(withIn ? {s:{r:2,c:c0},e:{r:2,c:c0+1}} : {s:{r:2,c:c0},e:{r:3,c:c0}}); });
    vs.forEach(function(v){ var g=v.g;
      var row=[g.nm, N(v.items.length)+'품목'+(v.part?' (전체 '+N(g.items.length)+' 중)':'')+(v.nSh?' · 여러 곳 품목 '+N(v.nSh):''), (v.k===NONE?'':'매입처 코드 '+v.k), '', v.inTot||'', v.outSole+v.outSh];
      Y.forEach(function(ym){ row.push(v.out[ym]||''); if(withIn) row.push(v.inq[ym]||''); });
      aoa.push(row); meta.push('vh');
      v.items.forEach(function(it){ var p=it.p, u=it.u, x=u.x, tg=[];
        if(p.multi) tg.push('매입처 '+p.vs.length+'곳 ※');
        if(u.basis==='L') tg.push('기간 내 매입 없음 · 마지막 '+dtL(u.lastDt));
        if(u.basis==='M') tg.push('품목 등록 매입처');
        if(p.prevOther && p.prevOther.length) tg.push('전 매입처 '+p.prevOther[0].nm+(p.prevOther.length>1?' 외':''));
        var r=[p.cd, p.nm, tg.join(' · '), p.cur==null?'':p.cur, x?x.inTot+x.rtnTot:'', p.outTot];
        Y.forEach(function(ym){ r.push(p.out[ym]||''); if(withIn) r.push(x && x.inq[ym] ? x.inq[ym] : ''); });
        if(p.multi) shRow[aoa.length]=1;
        aoa.push(r); meta.push('it'); }); });
    var tr=['합계', '품목 '+N(nP)+'종'+(nSh?' (여러 곳 품목 '+N(nSh)+'종은 한 번만 셈)':''), '', '', gIn, gOut];
    Y.forEach(function(ym){ tr.push(yOut[ym]||''); if(withIn) tr.push(yIn[ym]||''); });
    aoa.push(tr); meta.push('sum');

    var P=window.parent, fn='월별출고현황_매입처별_'+d8(fr)+'-'+d8(to)+'.xlsx';
    function byLib(LIB, styled){
      var ws=LIB.utils.aoa_to_sheet(aoa), i;
      var cols=[{wch:16},{wch:46},{wch:28},{wch:9},{wch:11},{wch:11}]; for(i=0;i<Y.length*per;i++) cols.push({wch:withIn?8:10});
      ws['!cols']=cols; ws['!merges']=merges;
      ws['!freeze']={xSplit:2, ySplit:4, topLeftCell:'C5', activePane:'bottomRight', state:'frozen'};
      ws['!pageSetup']={ orientation:'landscape', paperSize:9 };
      if(styled){
        var enc=LIB.utils.encode_cell, LINE={style:'thin', color:{rgb:'9BA7B4'}}, box={top:LINE,bottom:LINE,left:LINE,right:LINE}, NF='#,##0';
        var CT={horizontal:'center',vertical:'center'}, LF={horizontal:'left',vertical:'center'};
        var S={
          dateL:{ font:{bold:true,sz:12,color:{rgb:'1F2A37'}}, alignment:LF },
          note:{ font:{sz:9,color:{rgb:'9A4D00'}}, alignment:LF },
          hdr:{ fill:{fgColor:{rgb:'BDD7EE'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:10}, alignment:{horizontal:'center',vertical:'center',wrapText:true}, border:box },
          hdr2:{ fill:{fgColor:{rgb:'DEEAF6'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:10}, alignment:CT, border:box },
          vhL:{ fill:{fgColor:{rgb:'E2F0D9'}}, font:{bold:true,color:{rgb:'10161D'},sz:11}, alignment:LF, border:box },
          vhS:{ fill:{fgColor:{rgb:'E2F0D9'}}, font:{color:{rgb:'4A5866'},sz:9}, alignment:LF, border:box },
          vhN:{ fill:{fgColor:{rgb:'E2F0D9'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:11}, alignment:CT, border:box, numFmt:NF },
          vhIn:{ fill:{fgColor:{rgb:'E2F0D9'}}, font:{bold:true,color:{rgb:'1D5FBF'},sz:11}, alignment:CT, border:box, numFmt:NF },
          vhTot:{ fill:{fgColor:{rgb:'FFE699'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:11}, alignment:CT, border:box, numFmt:NF },
          itCd:{ font:{bold:true,color:{rgb:'0E6657'}}, alignment:LF, border:box },
          itNm:{ font:{color:{rgb:'1F2A37'}}, alignment:LF, border:box },
          itTg:{ font:{color:{rgb:'9A4D00'},sz:9}, alignment:LF, border:box },
          stk:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'137A6C'}}, alignment:CT, border:box, numFmt:NF },
          stkNeg:{ fill:{fgColor:{rgb:'FFF4E6'}}, font:{bold:true,color:{rgb:'C0392B'}}, alignment:CT, border:box, numFmt:NF },
          inN:{ font:{bold:true,color:{rgb:'1D5FBF'}}, alignment:CT, border:box, numFmt:NF },
          tot:{ fill:{fgColor:{rgb:'FFF2CC'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:12}, alignment:CT, border:box, numFmt:NF },
          totSh:{ fill:{fgColor:{rgb:'FFF2CC'}}, font:{bold:true,color:{rgb:'C55A11'},sz:12}, alignment:CT, border:box, numFmt:NF },
          out:{ font:{bold:true,color:{rgb:'1F2A37'},sz:12}, alignment:CT, border:box, numFmt:NF },
          outSh:{ font:{bold:true,color:{rgb:'C55A11'},sz:12}, alignment:CT, border:box, numFmt:NF },
          none:{ fill:{fgColor:{rgb:'F1F3F5'}}, alignment:CT, border:box },
          blank:{ alignment:CT, border:box },
          sumL:{ fill:{fgColor:{rgb:'F2F2F2'}}, font:{bold:true,color:{rgb:'1F2A37'}}, alignment:LF, border:box },
          sumN:{ fill:{fgColor:{rgb:'F2F2F2'}}, font:{bold:true,color:{rgb:'1F2A37'},sz:12}, alignment:CT, border:box, numFmt:NF },
          sumIn:{ fill:{fgColor:{rgb:'F2F2F2'}}, font:{bold:true,color:{rgb:'1D5FBF'},sz:12}, alignment:CT, border:box, numFmt:NF }
        };
        var put=function(r, cc, s){ var ref=enc({r:r,c:cc}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=s; };
        var isIn=function(cc){ return withIn && cc>=FIX && ((cc-FIX)%2===1); };
        var rowsH=[];
        meta.forEach(function(ty, r){ var cc, row=aoa[r]||[], h=20, v, emp;
          if(ty==='date'){ put(r,0,S.dateL); h=24; }
          else if(ty==='note'){ put(r,0,S.note); h=18; }
          else if(ty==='hdr'){ for(cc=0;cc<W;cc++) put(r,cc,(r===2 || cc<FIX || !withIn) ? S.hdr : S.hdr2); h=22; }
          else if(ty==='vh'){ put(r,0,S.vhL); put(r,1,S.vhS); put(r,2,S.vhS); put(r,3,S.vhN); put(r,4,S.vhIn); put(r,5,S.vhTot);
            for(cc=FIX;cc<W;cc++) put(r,cc, isIn(cc) ? S.vhIn : S.vhN); h=24; }
          else if(ty==='it'){ var sh=!!shRow[r], sv=row[3];
            put(r,0,S.itCd); put(r,1,S.itNm); put(r,2,S.itTg); put(r,3,(sv!=='' && sv!=null && +sv<0) ? S.stkNeg : S.stk); put(r,4,S.inN); put(r,5, sh ? S.totSh : S.tot);
            for(cc=FIX;cc<W;cc++){ v=row[cc]; emp=(v===''||v==null); put(r,cc, isIn(cc) ? (emp ? S.blank : S.inN) : (emp ? S.none : (sh ? S.outSh : S.out))); } h=20; }
          else if(ty==='sum'){ put(r,0,S.sumL); put(r,1,S.sumL); put(r,2,S.sumL); put(r,3,S.sumN); put(r,4,S.sumIn); put(r,5,S.sumN);
            for(cc=FIX;cc<W;cc++) put(r,cc, isIn(cc) ? S.sumIn : S.sumN); h=24; }
          rowsH.push({hpx:h}); });
        ws['!rows']=rowsH;
      }
      var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb, ws, '매입처별'); LIB.writeFile(wb, fn);
      say('<b>'+E(fn)+'</b><br>엑셀 파일을 내려받았습니다.'); }
    try{ if(P && P.ssLoadStyleXlsx){ P.ssLoadStyleXlsx(function(XS){ var LIB=XS||P.XLSX||window.XLSX; if(LIB) byLib(LIB, !!XS); else say('엑셀 모듈을 못 불러왔습니다.'); }); return; } }catch(e){}
    try{ var L2=(P && P.XLSX)||window.XLSX; if(L2){ byLib(L2, false); return; } }catch(e2){ say('엑셀 출력 실패 : '+E(e2.message)); return; }
    say('엑셀 모듈은 물류관리 메인 안에서만 씁니다.');
  }
  window._somVendorState=ST;   /* 점검용 */
})();
