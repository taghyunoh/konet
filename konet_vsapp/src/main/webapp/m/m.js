/* 코네트 모바일(PWA) 공통 스크립트 — 요약·판매·수금지급·재고 네 화면이 함께 쓴다 (2026-09-11).
 *
 * ★모든 서버 요청은 M.form / M.json 으로 보낸다 — 헤더 `X-Konet-M` 를 붙여서.
 *   서버의 MobileGuardFilter 가 이 헤더가 달린 요청에서 세션이 없으면 401 로 거절한다
 *   (기존 엔드포인트는 세션을 안 봐서, 세션이 끊긴 채 부르면 전 회사 자료가 오고 저장은 기본 회사로 들어간다).
 *   401 이 오면 모바일 로그인으로 보낸다.
 * ★저장·삭제 응답은 문자열이 한 번 더 JSON 으로 싸여 올 수 있다(메시지 변환기가 Jackson 하나뿐) — M.body 가 풀어 준다.
 * 컨텍스트 경로는 이 파일의 <script src> 에서 뽑는다(화면 전역변수에 기대지 않는다).
 */
(function(){
  var me = document.currentScript || (function(){ var s=document.getElementsByTagName('script'); return s[s.length-1]; })();
  var CTX = (me && me.src) ? new URL(me.src, location.href).pathname.replace(/\/m\/m\.js$/, '') : '';

  if (typeof window._alertBox !== 'function') { window._alertBox = function(m){ alert(String(m).replace(/<[^>]*>/g,'')); }; }
  if (typeof window._confirmBox !== 'function') { window._confirmBox = function(o){ if(confirm(String(o.msg).replace(/<[^>]*>/g,''))&&o.onOk) o.onOk(); }; }
  if (typeof window._toast !== 'function') { window._toast = function(m){ console.log(m); }; }

  var M = window.M = { CTX: CTX };

  /* ---------- 도우미 ---------- */
  M.$ = function(id){ return document.getElementById(id); };
  M.n = function(v){ if(typeof v==='string') v=v.replace(/,/g,''); v=+v; return isFinite(v) ? v : 0; };
  M.fmt  = function(v){ v=Math.round(M.n(v)); return v===0 ? '—' : v.toLocaleString('ko-KR'); };          // 화면 규칙 6 : 빈 값은 —
  M.fmt0 = function(v){ return Math.round(M.n(v)).toLocaleString('ko-KR'); };                               // 0 도 0 으로(합계·잔고)
  M.fmtQ = function(v){ v=Math.round(M.n(v)*10)/10; return v===0 ? '—' : v.toLocaleString('ko-KR'); };
  M.fmtP = function(v){ v=M.n(v); return v===0 ? '—' : v.toLocaleString('ko-KR',{maximumFractionDigits:2}); };  // 단가만 소수 2자리
  M.esc = function(s){ return String(s==null?'':s).replace(/[&<>"']/g,function(c){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); };
  function pad(x){ return (x<10?'0':'')+x; }
  M.ymd = function(d){ d=d||new Date(); return d.getFullYear()+'-'+pad(d.getMonth()+1)+'-'+pad(d.getDate()); };
  M.addDay = function(s,k){ var d=new Date(s+'T00:00:00'); d.setDate(d.getDate()+k); return M.ymd(d); };
  M.ym6 = function(s){ return String(s||'').replace(/-/g,'').slice(0,6); };
  M.d10 = function(s){ s=String(s||'').replace(/-/g,''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; };
  M.lblDay = function(s){ var d=new Date(M.d10(s)+'T00:00:00'); return (d.getMonth()+1)+'월 '+d.getDate()+'일 ('+'일월화수목금토'.charAt(d.getDay())+')'; };
  M.lblMon = function(s){ s=M.d10(s); return s.slice(0,4)+'년 '+(+s.slice(5,7))+'월'; };
  M.norm = function(s){ return String(s==null?'':s).toLowerCase().replace(/\s+/g,''); };

  /* ---------- 서버 요청 ---------- */
  function goLogin(){ location.replace(CTX+'/m/login.do'); }
  /** 응답 본문 풀기 — JSON 이면 객체, 문자열이 한 번 더 싸여 있으면 한 겹 더 벗긴다 */
  M.body = function(r){
    return r.text().then(function(t){
      var v=t;
      try{ v=JSON.parse(t); if(typeof v==='string'){ try{ v=JSON.parse(v); }catch(e){} } }catch(e){}
      if(r.status===401 && v && v.login){ goLogin(); throw new Error('로그인이 끊겼습니다.'); }
      if(!r.ok){ throw new Error((typeof v==='string' && v) ? v : ('서버 오류 (HTTP '+r.status+')')); }
      return v;
    });
  };
  function send(url, body, type){
    return fetch(CTX+url, { method:'POST', credentials:'same-origin',
      headers:{ 'Content-Type':type, 'X-Konet-M':'1' }, body:body }).then(M.body);
  }
  M.form = function(url, params){
    var b=Object.keys(params||{}).map(function(k){ var v=params[k]; return encodeURIComponent(k)+'='+encodeURIComponent(v==null?'':v); }).join('&');
    return send(url, b, 'application/x-www-form-urlencoded');
  };
  M.json = function(url, obj){ return send(url, JSON.stringify(obj||{}), 'application/json'); };
  M.errMsg = function(e){ var m=(e&&e.message)||''; return /Failed to fetch|NetworkError|Load failed/i.test(m) ? '서버에 연결하지 못했습니다. 인터넷 연결을 확인하세요.' : (m||'오류가 발생했습니다.'); };

  /** 로그인 확인 — 자료를 부르기 전에. 머리줄 #who 에 회사·사용자 이름 */
  M.session = function(){
    return M.form('/m/session.do',{}).then(function(s){
      if(!s || !s.ok){ goLogin(); throw new Error('login'); }
      var w=M.$('who'); if(w) w.textContent=(s.compNm||'')+(s.userNm?' · '+s.userNm:'');
      M.user=s;
      if(!M._adjInit){ M._adjInit=1; setTimeout(M.adjBadge, 400); adjWatch(); }   // 새 재고조정 알림(아래)
      idleWatch();                                                                 // 장시간 미사용 자동 로그아웃(아래)
      return s;
    });
  };
  M.logout = function(){
    _confirmBox({ msg:'로그아웃할까요?', icon:'🚪', okText:'로그아웃', okColor:'blue', onOk:function(){ idleClear(); location.href=CTX+'/m/logout.do'; } });
  };

  /* ---------- 장시간 미사용 자동 로그아웃 (2027-01-01 「konet_vsapp 장시간 미사용시 로그아웃」) ----------
     PC 화면(logi-oh.js KONET_IDLE_MIN)과 같은 규칙 — 마지막 손놀림(터치·키·스크롤·입력)에서 IDLE_MIN 분이 지나면
     /m/logout.do 로 보내 로그아웃한다. 1분 전에 한 번 알린다.
     · 폰은 앱을 내려 두면 타이머가 멈춘다 → 마지막 손놀림 시각을 이 기기에 적어 두고(localStorage konetMLast),
       앱으로 돌아올 때(visibilitychange · pageshow)와 다음 손놀림 때 먼저 지난 시간을 따진다.
     · 로그인하면 login.jsp 가 그 시각을 새로 적는다(안 그러면 옛 시각 때문에 로그인하자마자 다시 나간다).
     · 시간을 바꾸려면 IDLE_MIN 을 고치고, web.xml 의 session-timeout 을 그보다 조금 길게 맞춘다
       (2027-01-01 30분 → 60분 · session-timeout 70). 서버 세션이 먼저 끊기면 이 시간 전에 로그인으로 넘어간다. */
  var IDLE_MIN=60, IDLE_KEY='konetMLast', _idleOn=0, _idleLast=0, _idleSaved=0, _idleOut=0, _idleWarn=0;
  function idleRead(){ var v=0; try{ v=+(localStorage.getItem(IDLE_KEY)||0) || 0; }catch(e){} return Math.max(v, _idleLast); }
  function idleClear(){ try{ localStorage.removeItem(IDLE_KEY); }catch(e){} }
  function idleGo(){
    if(_idleOut) return; _idleOut=1;
    idleClear();
    try{ sessionStorage.setItem('konetMIdleOut', String(IDLE_MIN)); }catch(e){}
    location.replace(CTX+'/m/logout.do');
  }
  /** 지난 시간 따지기 — 넘었으면 로그아웃(true), 1분 전이면 알림 */
  function idleCheck(){
    if(_idleOut) return true;
    var idle=Date.now()-idleRead();
    if(idle >= IDLE_MIN*60000){ idleGo(); return true; }
    if(idle >= (IDLE_MIN-1)*60000 && !_idleWarn){ _idleWarn=1; _toast('⏰ 1분 뒤 자동 로그아웃됩니다 — 계속 쓰시려면 화면을 한 번 눌러 주세요', 'warn'); }
    return false;
  }
  function idleTouch(){
    if(idleCheck()) return;                       // 이미 시간이 넘은 화면을 누른 것이면 손놀림으로 치지 않고 로그아웃
    var now=Date.now(); _idleLast=now; _idleWarn=0;
    if(now-_idleSaved > 10000){ _idleSaved=now; try{ localStorage.setItem(IDLE_KEY, String(now)); }catch(e){} }
  }
  function idleWatch(){
    if(_idleOn) return; _idleOn=1;
    if(!idleRead()){ _idleLast=Date.now(); try{ localStorage.setItem(IDLE_KEY, String(_idleLast)); }catch(e){} }   // 적힌 시각이 없으면 지금부터 센다
    if(idleCheck()) return;
    ['touchstart','pointerdown','keydown','input','wheel'].forEach(function(ev){ document.addEventListener(ev, idleTouch, { capture:true, passive:true }); });
    document.addEventListener('scroll', idleTouch, { capture:true, passive:true });
    document.addEventListener('visibilitychange', function(){ if(!document.hidden) idleCheck(); });
    window.addEventListener('pageshow', idleCheck);
    setInterval(function(){ if(!document.hidden) idleCheck(); }, 20000);
  }

  /* ---------- 아래 탭 ---------- */
  M.TABS = [
    /* 2026-12-31 요약·판매등록·조정내역을 메뉴에서 뺐다 — 화면(/m/summary.do · sales.do · adjhis.do)은 남아 있다. 앱을 열면 나오는 첫 화면(/m/index.do)은 창고이동 */
    { k:'whmove', href:'/m/whmove.do', i:'🔁', t:'창고이동' },
    { k:'whstock', href:'/m/whstock.do', i:'🏬', t:'창고별재고' },   // 2026-12-26 「수금·지급」 자리 (수금·지급 화면 /m/settle.do 는 남아 있고 메뉴만 뺐다)
    { k:'stock',  href:'/m/stock.do',  i:'📦', t:'재고·상품' },
    { k:'photo',  href:'/m/photo.do',  i:'📷', t:'사진' }        // 2026-11-26 사진 올리기 → PC 「사진함」
  ];
  M.tabbar = function(active){
    var nav=document.createElement('nav'); nav.className='tabbar';
    nav.innerHTML='<div class="in">'+M.TABS.map(function(t){
      return '<a href="'+CTX+t.href+'"'+(t.k===active?' class="on" aria-current="page"':'')+'><i>'+t.i+'</i>'+t.t
        +'<b class="tbn" id="tbn-'+t.k+'" hidden></b></a>';
    }).join('')+'</div>';
    document.body.appendChild(nav);
  };

  /* ---------- 새 재고조정 알림 (앱 안) — 2026-09-14 「모바일에서 알림 효과」 ----------
     «마지막으로 본 조정 번호(ADJ_SEQ)» 를 이 기기에 적어 두고(localStorage konetAdjSeen), 그보다 새 «저장 묶음» 수를
     아래 탭 [조정내역] 에 빨간 숫자로 띄운다(설치한 앱은 아이콘 배지도 — 되는 기기만) + 숫자가 늘면 한 번 토스트.
     · 센다 : 화면을 열 때 · 앱으로 돌아올 때(visibilitychange) · 켜 둔 동안 5분마다. 최근 7일 안에서, **내가 한 조정은 안 센다**.
     · 조정내역 화면(data-page="adjhis")을 열면 그 화면이 «본 번호»를 올려 0 이 된다.
     ⚠앱을 닫아 두면 오지 않는다 — 푸시 알림이 아니다(푸시는 별도 준비가 필요 · CLAUDE.md). */
  var SEEN_KEY='konetAdjSeen', _abT=0;
  M.adjSeen = function(v){ try{ if(v!=null) localStorage.setItem(SEEN_KEY, String(v)); return +(localStorage.getItem(SEEN_KEY)||0) || 0; }catch(e){ return 0; } };
  M.adjBadgeSet = function(cnt){
    var el=document.getElementById('tbn-adjhis');
    if(el){ el.hidden=!cnt; el.textContent = cnt>99 ? '99+' : String(cnt||''); }
    try{ var p = cnt ? (navigator.setAppBadge && navigator.setAppBadge(cnt)) : (navigator.clearAppBadge && navigator.clearAppBadge()); if(p && p.catch) p.catch(function(){}); }catch(e){}
  };
  M.adjBadge = function(){
    if(!M.TABS.some(function(t){ return t.k==='adjhis'; })){ M.adjBadgeSet(0); return Promise.resolve(0); }   // 메뉴에 조정내역이 없으면 알리지 않는다 (2026-12-31)
    if(document.body && document.body.getAttribute('data-page')==='adjhis') return Promise.resolve(0);   // 그 화면은 스스로 0 으로
    var seen=M.adjSeen(), me=String((M.user && M.user.userId) || '');
    return M.form('/prod/stockAdjHisList.do',{ regFrom:M.addDay(M.ymd(),-6) }).then(function(res){
      var b={};
      (res.data||[]).forEach(function(r){ if(M.n(r.adjSeq)>seen && String(r.regUser||'')!==me) b[r.batchNo]=1; });
      var cnt=Object.keys(b).length;
      M.adjBadgeSet(cnt);
      try{
        var last=+(sessionStorage.getItem('konetAdjToast')||0);
        if(cnt>last) _toast('📝 새 재고조정 <b>'+cnt+'</b>건 — 아래 [조정내역] 에서 확인하세요', 'info');
        sessionStorage.setItem('konetAdjToast', String(cnt));
      }catch(e){}
      return cnt;
    }).catch(function(){ return 0; });
  };
  function adjWatch(){
    if(_abT) return;
    _abT=setInterval(function(){ if(!document.hidden) M.adjBadge(); }, 5*60*1000);
    document.addEventListener('visibilitychange', function(){ if(!document.hidden) M.adjBadge(); });
  }

  /* ---------- 아래에서 올라오는 선택 창 ----------
     M.sheet({ title, placeholder, opt:{label, checked}, list:function(q, optOn){ return [{html, dis, v}] }, onPick:function(v){} })
     list 는 검색어가 바뀔 때마다 불린다(화면이 이미 들고 있는 목록을 거르는 용도 — 서버를 부르지 않는다). */
  var _sh=null;
  function sheetDom(){
    if(_sh) return _sh;
    var bd=document.createElement('div'); bd.className='sheet-bd';
    var el=document.createElement('div'); el.className='sheet'; el.setAttribute('role','dialog');
    el.innerHTML='<div class="sh"><h3></h3><button type="button" class="x" aria-label="닫기">✕</button></div>'
      +'<div class="sf"><input class="inp" type="search" autocomplete="off"><label class="sopt" hidden><input type="checkbox"><span></span></label></div>'
      +'<div class="sb"></div>';
    document.body.appendChild(bd); document.body.appendChild(el);
    _sh={ bd:bd, el:el, h:el.querySelector('h3'), q:el.querySelector('.sf input.inp'), optL:el.querySelector('.sopt'),
          opt:el.querySelector('.sopt input'), optT:el.querySelector('.sopt span'), b:el.querySelector('.sb'), cfg:null, rows:[] };
    bd.onclick=M.sheetClose; el.querySelector('.x').onclick=M.sheetClose;
    _sh.q.oninput=sheetDraw; _sh.opt.onchange=sheetDraw;
    _sh.b.onclick=function(e){
      var r=e.target.closest('[data-i]'); if(!r) return;
      var it=_sh.rows[+r.getAttribute('data-i')]; if(!it || it.dis) return;
      var cb=_sh.cfg.onPick; M.sheetClose(); if(cb) cb(it.v);
    };
    return _sh;
  }
  function sheetDraw(){
    var s=_sh, rows=s.cfg.list(s.q.value.trim(), s.opt.checked)||[];
    s.rows=rows;
    s.b.innerHTML = rows.length
      ? '<div class="list" style="margin-top:0">'+rows.map(function(r,i){ return '<div class="row tap'+(r.dis?' dis':'')+'" data-i="'+i+'">'+r.html+'</div>'; }).join('')+'</div>'
      : '<div class="empty">'+(s.cfg.emptyMsg ? s.cfg.emptyMsg(s.q.value.trim()) : '찾는 항목이 없습니다.')+'</div>';
  }
  M.sheet = function(cfg){
    var s=sheetDom(); s.cfg=cfg; s.q.parentNode.hidden=false;
    s.h.textContent=cfg.title||''; s.q.placeholder=cfg.placeholder||'검색'; s.q.value=cfg.q||'';
    s.optL.hidden=!cfg.opt; if(cfg.opt){ s.optT.textContent=cfg.opt.label; s.opt.checked=!!cfg.opt.checked; }
    sheetDraw();
    s.bd.classList.add('on'); requestAnimationFrame(function(){ s.el.classList.add('on'); });
    if(cfg.focus!==false) setTimeout(function(){ s.q.focus(); }, 220);
  };
  /** 검색칸 없이 내용만 보여 주는 창(상세 보기용). 돌려준 요소에 나중에 더 그려 넣어도 된다. */
  M.sheetHtml = function(title, html){
    var s=sheetDom(); s.cfg={ list:function(){ return []; } }; s.rows=[];
    s.q.parentNode.hidden=true; s.h.textContent=title||''; s.b.innerHTML=html||'';
    s.bd.classList.add('on'); requestAnimationFrame(function(){ s.el.classList.add('on'); });
    s.b.scrollTop=0; return s.b;
  };
  M.sheetRedraw = function(){ if(_sh && _sh.cfg) sheetDraw(); };
  M.sheetClose = function(){ if(!_sh) return; _sh.el.classList.remove('on'); _sh.bd.classList.remove('on'); _sh.q.blur(); };

  /* ---------- 거래처 ----------
     목록은 PC 판매·수금·지급 화면과 같은 /vendor/selectVendorMst.do (한 번만 읽는다).
     gb('매출'|'매입') 를 주면 그 구분 거래처만 먼저 보여 주고 「전체 거래처」 체크로 넓힌다
     — 구분이 빈 거래처는 양쪽 다 보인다(PC 판매등록 saVenFit 과 같은 규칙). */
  var _ven=null;
  M.vendors = function(){
    if(_ven) return Promise.resolve(_ven);
    return M.form('/vendor/selectVendorMst.do',{}).then(function(res){ _ven=res.data||[]; return _ven; });
  };
  function venScore(v, q){
    var cd=M.norm(v.vendorCd), nm=M.norm(v.vendorNm);
    if(cd===q) return 0;
    if(cd.indexOf(q)===0) return 1;
    if(nm.indexOf(q)===0) return 2;
    if(nm.indexOf(q)>=0) return 3;
    if([v.fullNm,v.alias,v.ceoNm,v.mgrNm,v.bizno].some(function(x){ return M.norm(x).indexOf(q)>=0; })) return 4;
    return -1;
  }
  M.pickVendor = function(opt, onPick){
    opt=opt||{};
    M.vendors().then(function(list){
      M.sheet({
        title: opt.title||'거래처 선택', placeholder:'거래처명 · 코드 · 대표자',
        opt: opt.gb ? { label:'전체 거래처 보기 ('+opt.gb+' 외 포함)', checked:false } : null,
        list: function(q, all){
          var qn=M.norm(q), out=[];
          list.forEach(function(v){
            if(opt.gb && !all){ var g=String(v.vendorGb||''); if(g && g.indexOf(opt.gb)<0) return; }
            var sc = qn ? venScore(v, qn) : 5;
            if(sc<0) return;
            out.push({ sc:sc, v:v });
          });
          out.sort(function(a,b){ return a.sc-b.sc; });
          return out.slice(0,80).map(function(o){ var v=o.v;
            return { v:v, html:'<div class="k">'+M.esc(v.vendorNm)+'<small>'+M.esc(v.vendorCd)
              +(v.vendorGb?' · '+M.esc(v.vendorGb):'')+(v.ceoNm?' · '+M.esc(v.ceoNm):'')+'</small></div>' };
          });
        },
        emptyMsg: function(q){ return q ? '「'+M.esc(q)+'」 거래처가 없습니다.' : '거래처가 없습니다.'; },
        onPick: onPick
      });
    }).catch(function(e){ _alertBox('거래처 목록을 불러오지 못했습니다.<br>'+M.esc(M.errMsg(e)),{icon:'❌',okColor:'red'}); });
  };

  /* ---------- 거래처 잔고 = custLedger 누계 (PC 수금·판매·지급 화면과 같은 식) ----------
     기초잔액 개념이 없어 처음부터의 누계가 곧 지금 잔고다.
     받을금액 = 매출 − 매출할인 − 수금 − 할인 / 지급할금액 = 매입 − 지급 − 할인 */
  M.balance = function(custCd){
    return M.form('/mangr/custLedger.do',{ custCd:custCd }).then(function(res){
      var r=0, p=0;
      (res.data||[]).forEach(function(x){
        r += M.n(x.saleAmt) - M.n(x.dcAmt) - M.n(x.rcvAmt) - M.n(x.discAmt);
        p += M.n(x.purchAmt) - M.n(x.payAmt) - M.n(x.discAmt);
      });
      return { recv:r, pay:p, rows:res.data||[] };
    });
  };

  /* ---------- 숫자 입력칸 : 콤마 표시 ---------- */
  M.numIn = function(el, onChange, decimals){
    el.addEventListener('focus', function(){ var v=M.n(el.value); el.value = v ? String(v) : ''; setTimeout(function(){ try{ el.select(); }catch(e){} },0); });
    el.addEventListener('blur', function(){ var v=M.n(el.value); el.value = v ? v.toLocaleString('ko-KR',{maximumFractionDigits:decimals||0}) : ''; });
    el.addEventListener('input', function(){ if(onChange) onChange(M.n(el.value)); });
  };
  M.setNum = function(el, v, decimals){ v=M.n(v); el.value = v ? v.toLocaleString('ko-KR',{maximumFractionDigits:decimals||0}) : ''; };

  /* ---------- QR 찍기 (2026-12-31) ----------
     M.scan(function(text){ … }) — 카메라 화면을 띄워 QR 하나를 읽으면 닫고 그 글자를 넘긴다.
     아이폰은 브라우저에 QR 읽기가 없어 jsQR(누를 때만 내려받는다)로 모든 폰을 같은 방식으로 읽는다. 사진은 저장·전송하지 않는다. */
  var JSQR={ src:'https://cdn.jsdelivr.net/npm/jsqr@1.4.0/dist/jsQR.js', sri:'sha256-vEDIoVGWI2sjFNsIVvcsoLSZgM1UE7jIUqc0n1/uCFk=' }, _jsqr=null;
  function loadJsQR(){
    if(window.jsQR) return Promise.resolve();
    if(!_jsqr) _jsqr=new Promise(function(ok, no){
      var t=document.createElement('script'); t.src=JSQR.src; t.integrity=JSQR.sri; t.crossOrigin='anonymous';
      t.onload=function(){ ok(); }; t.onerror=function(){ _jsqr=null; t.remove(); no({ scanMsg:'QR 읽기 기능을 내려받지 못했습니다. 인터넷 연결을 확인하고 다시 눌러 주세요.' }); };
      document.head.appendChild(t);
    });
    return _jsqr;
  }
  function camMsg(e){
    if(e && e.scanMsg) return e.scanMsg;
    var nm=(e && e.name)||'';
    if(nm==='NotAllowedError' || nm==='SecurityError') return '카메라 사용이 막혀 있습니다. 폰 설정에서 이 사이트의 카메라를 「허용」으로 바꾼 뒤 다시 눌러 주세요.';
    if(nm==='NotFoundError' || nm==='OverconstrainedError') return '사용할 수 있는 카메라가 없습니다.';
    if(nm==='NotReadableError') return '다른 앱이 카메라를 쓰고 있습니다. 그 앱을 닫고 다시 눌러 주세요.';
    return '카메라를 열지 못했습니다. '+(nm||'');
  }
  /* 카메라는 찍을 때마다 껐다 켜면 연속으로 찍을 때 검은 화면·초점 맞추기로 놓친다 (2026-12-31 「연속해서 … 가끔 인식못함」).
     그래서 창을 닫아도 15초는 켜 둔 채 다시 쓰고, 그 뒤나 화면을 벗어나면 끈다. */
  var _cam=null, _camT=0;
  function camOff(){ clearTimeout(_camT); if(_cam) _cam.getTracks().forEach(function(t){ t.stop(); }); _cam=null; }
  function camLive(){ var k=_cam && _cam.getVideoTracks()[0]; return !!k && k.readyState==='live' && !k.muted; }
  function camOpen(){
    clearTimeout(_camT); if(camLive()) return Promise.resolve(_cam);
    camOff();
    return navigator.mediaDevices.getUserMedia({ audio:false, video:{ facingMode:{ ideal:'environment' }, width:{ ideal:1920 }, height:{ ideal:1080 } } })
      .then(function(s){ _cam=s; return s; });
  }
  document.addEventListener('visibilitychange',function(){ if(document.hidden) camOff(); });
  window.addEventListener('pagehide',camOff);
  var _scanOn=false;
  /* 읽기 도구는 화면이 열리면 미리 받아 둔다 — 처음 찍을 때 기다리지 않게 */
  window.addEventListener('load',function(){ setTimeout(function(){ if(document.querySelector('.qrb')) loadJsQR().catch(function(){}); },800); });
  M.scan = function(onText){
    if(_scanOn) return; _scanOn=true;
    var el=document.createElement('div'), tm=0, done=false; el.className='scan'; el.setAttribute('role','dialog'); el.setAttribute('aria-label','QR 찍기');
    el.innerHTML='<video playsinline muted autoplay></video><div class="fr"></div><p>카메라를 여는 중…</p><button type="button">닫기</button>';
    document.body.appendChild(el);
    var v=el.querySelector('video'), msg=el.querySelector('p'), fr=el.querySelector('.fr'), cv=document.createElement('canvas'), cx=cv.getContext('2d',{ willReadFrequently:true });
    function hide(){ if(document.hidden) close(); }
    function close(){
      if(done) return; done=true; _scanOn=false; clearTimeout(tm); document.removeEventListener('visibilitychange',hide);
      v.srcObject=null; el.remove(); clearTimeout(_camT); if(_cam) _camT=setTimeout(camOff,15000);
    }
    el.querySelector('button').onclick=close;
    document.addEventListener('visibilitychange',hide);
    /* 네모(.fr) 안에 QR 이 여러 개면 가장 크게 보이는 것을 읽는다 (크기가 비슷하면 가운데에 가까운 것).
       jsQR 은 한 장에서 하나만 읽고 여러 개가 보이면 못 읽기도 해서, 네모를 여러 조각(전체·7할·5할)으로 나눠 읽어 모은다.
       비추자마자 읽히지 않게, 같은 것을 HOLD(1초) 동안 비춰야 끝낸다.
       그동안은 찾은 자리만 이어서 보고(느린 폰에서도 빠르게) 나머지 조각은 한 번에 둘씩만 살펴 더 큰 것이 있으면 바꾼다.
       GRACE(0.9초) 안에 다시 읽히면 손떨림·초점으로 놓친 것은 봐준다 (2026-12-31 「잘안읽킴」).
       폰에 QR 읽기 기능(BarcodeDetector · 안드로이드 크롬)이 있으면 그것을 쓰고, 없으면(아이폰) jsQR 로 읽는다. */
    /* ZOOM : 아이폰은 15~25cm 보다 가까우면 초점이 안 맞아 흐려진다. 화면을 2배로 보여 떨어져서 찍게 하고,
       읽는 자리도 그만큼 좁아 빨라진다 (2026-12-31 「아이폰인데 인식이 너무 오래 걸리고」 · 1.5초 → 1초) */
    var ZOOM=2, t0=0; v.style.transform='scale('+ZOOM+')';
    var HOLD=1000, GRACE=900, lock=null, since=0, seen=0, turn=0, det=null, none=0, vt=null, vAt=0, again=0;
    var WIN=[[0,0,1]], wk=document.createElement('canvas'), wx=wk.getContext('2d',{ willReadFrequently:true });
    [0,.15,.3].forEach(function(y){ [0,.15,.3].forEach(function(x){ WIN.push([x,y,.7]); }); });
    [0,.25,.5].forEach(function(y){ [0,.25,.5].forEach(function(x){ WIN.push([x,y,.5]); }); });
    function shot(){   // 화면의 네모 자리만 떠 온다. 영상은 화면을 꽉 채워(cover) 보이므로 그 배율로 되돌려 계산한다
      var w=v.videoWidth, h=v.videoHeight; if(!w || !h || v.readyState<2) return 0;
      var f=fr.getBoundingClientRect(), k=Math.max(el.clientWidth/w, el.clientHeight/h)*ZOOM, a=f.width/k, n=Math.min(Math.round(a),800);
      cv.width=cv.height=n; cx.drawImage(v,(f.left-(el.clientWidth-w*k)/2)/k,(f.top-(el.clientHeight-h*k)/2)/k,a,a,0,0,n,n);
      bg.width=bg.height=400; bx.drawImage(v,(f.left-f.width/2-(el.clientWidth-w*k)/2)/k,(f.top-f.height/2-(el.clientHeight-h*k)/2)/k,a*2,a*2,0,0,400,400);
      return n;
    }
    function best(L){
      if(!L.length) return null;
      var mx=Math.max.apply(null,L.map(function(o){ return o.s; }));
      return L.filter(function(o){ return o.s>=mx*.85; }).sort(function(a,b){ return a.d-b.d; })[0];
    }
    function hit(t,P,z,x,y){   // P=네 모서리 · z=네모 폭을 1로 보는 배율 · x,y=조각 자리
      var X=(P[0].x+P[1].x+P[2].x+P[3].x)/4*z+x, Y=(P[0].y+P[1].y+P[2].y+P[3].y)/4*z+y;
      return { t:t, x:X, y:Y, s:(Math.hypot(P[0].x-P[2].x,P[0].y-P[2].y)+Math.hypot(P[1].x-P[3].x,P[1].y-P[3].y))*z,
               d:Math.hypot(X-.5,Y-.5) };
    }
    /* 가까이 대서 QR 이 네모보다 크게 비칠 때 : 네모의 2배 넓이를 따로 읽되, 네모를 거의 덮고 가운데 있는 것만 받는다 */
    var BIG=[-.5,-.5,2], bg=document.createElement('canvas'), bx=bg.getContext('2d',{ willReadFrequently:true });
    function around(o,k){   // 찾은 QR 둘레만 (한 변의 k배) — 작거나 흐린 것도 크게 보고, 조금 움직여도 따라간다
      var w=Math.min(1,o.s/2.83*k); return [Math.max(0,Math.min(1-w,o.x-w/2)),Math.max(0,Math.min(1-w,o.y-w/2)),w];
    }
    function readWin(W,n){
      var sz=W[2]*n, m=Math.min(Math.round(sz),400), X=wx;
      if(W===BIG){ X=bx; m=bg.width; } else { wk.width=wk.height=m; wx.drawImage(cv,W[0]*n,W[1]*n,sz,sz,0,0,m,m); }
      var r=window.jsQR(X.getImageData(0,0,m,m).data,m,m,{ inversionAttempts:'dontInvert' }), t=r && String(r.data||'').trim(), q=t && r.location;
      var o=t ? hit(t,[q.topLeftCorner,q.topRightCorner,q.bottomRightCorner,q.bottomLeftCorner],W[2]/m,W[0],W[1]) : null;
      return o && W===BIG && (o.s/2.83<.75 || o.d>.4) ? null : o;
    }
    function found(L,at){   // 한 바퀴 읽은 결과 → 이어서 셀지, 끝낼지
      if(done) return;
      var now=Date.now(), b=best(L);
      none=b ? 0 : none+1;
      if(b){
        if(!lock || lock.t!==b.t){ if(!lock || b.s>lock.s*1.15){   // 잡은 것보다 작은 것으로는 바꾸지 않는다 (놓치면 GRACE 뒤에 새로 찾는다)
          lock=b; since=at; seen=now; } }
        else { lock=b; seen=now; if(now-since>=HOLD){ close(); if(navigator.vibrate) navigator.vibrate(60); onText(b.t); return; } }
      }
      if(lock && now-seen>GRACE) lock=null;
      fr.classList.toggle('on',!!lock); msg.textContent=lock ? '읽는 중… 그대로 들고 계세요' : (now-t0>3000 ? '흐리면 폰을 20~30cm 떼어 보세요' : '네모 안에서 가장 큰 QR을 읽습니다');
      if(lock) t0=now;
      tm=setTimeout(tick,30);
    }
    function mark(){   // 네모 둘레까지 띄엄띄엄 본 점 값 — 살아 있는 카메라는 미세하게라도 늘 달라진다
      var D=bx.getImageData(0,0,bg.width,bg.height).data, h=7, i; for(i=0;i<D.length;i+=52) h=(h*31+D[i]*3+D[i+1]*5+D[i+2])|0; return h;
    }
    function frozen(n){   // 영상이 멈췄거나 안 나오면 다시 틀고, 그래도 안 되면 카메라를 새로 연다
      var now=Date.now(), k=_cam && _cam.getVideoTracks()[0], ok=k && k.readyState==='live', c=n ? mark() : null;
      if(ok && n && c!==vt){ vt=c; vAt=now; return false; }
      if(ok && (now-vAt<1500 || again>=4)){ tm=setTimeout(tick,40); return true; }   // 새 장면이 아니면 읽지 않는다 (앞서 찍은 것이 다시 읽히지 않게)
      vAt=now; if(again++>=4){ fail({ scanMsg:'카메라 화면이 나오지 않습니다. 닫고 다시 눌러 주세요.' }); return true; }
      if(again===1 && ok){ v.play().catch(function(){}); tm=setTimeout(tick,40); return true; }
      msg.textContent='카메라를 다시 여는 중…'; lock=null; fr.classList.remove('on'); camOff();
      start().then(function(){ if(done) return; msg.textContent='네모 안에서 가장 큰 QR을 읽습니다'; tick(); },fail);
      return true;
    }
    function tick(){
      if(done) return;
      var n=shot(); if(frozen(n)) return;
      var at=Date.now();
      /* 폰 기능으로 몇 번 못 찾으면 한 번 걸러 jsQR 로도 찾아본다 */
      if(det && !(!lock && none>=4 && none%2 && window.jsQR)){
        Promise.race([ det.detect(cv), new Promise(function(ok,no){ setTimeout(no,2000); }) ]).then(function(R){
          found(R.map(function(r){ var t=String(r.rawValue||'').trim(); return t && r.cornerPoints.length===4 ? hit(t,r.cornerPoints,1/n,0,0) : null; }).filter(Boolean),at);
        }).catch(function(){ if(done) return; det=null; loadJsQR().then(tick,fail); });   // 폰 기능이 안 되면 jsQR 로
        return;
      }
      var Q, L=[], i;
      if(!lock) Q=[WIN[0],BIG].concat(WIN.slice(1));
      else if(lock.s/2.83>=.7) Q=[BIG,WIN[0]];
      else { Q=[around(lock,1.35),around(lock,1.7),around(lock,2.4)];   // 좁게도 봐서 바로 옆 QR 이 끼지 않게
        for(i=0;i<2;i++){ turn=(turn+1)%WIN.length; Q.push(WIN[turn]); } }
      (function step(){   // 한 조각씩 나눠 읽어 화면이 멈추지 않게
        if(done) return;
        if(!Q.length){ found(L,at); return; }
        var h=readWin(Q.shift(),n); if(h){ L.push(h); det=null; if(!lock && L.length===1 && Q.length>=WIN.length-1) Q=[]; }   // 전체에서 바로 찾았으면 나머지 조각은 이어서 볼 때 살핀다
          // 폰 기능이 못 찾은 것을 찾았으면 이쪽으로 계속
        tm=setTimeout(step,0);
      })();
    }
    function fail(e){ if(done) return; camOff(); el.classList.add('bad'); msg.textContent=camMsg(e); }
    function reader(){   // 폰에 있는 QR 읽기 기능 확인
      if(!window.BarcodeDetector) return loadJsQR();
      return window.BarcodeDetector.getSupportedFormats().then(function(F){
        if(F.indexOf('qr_code')<0) return loadJsQR();
        det=new window.BarcodeDetector({ formats:['qr_code'] }); loadJsQR().catch(function(){});
      }).catch(function(){ det=null; return loadJsQR(); });
    }
    function focus(){   // 가까운 것에 계속 초점을 맞추게 (되는 폰만)
      try{
        var k=_cam.getVideoTracks()[0], c=k.getCapabilities && k.getCapabilities();
        if(c && c.focusMode && c.focusMode.indexOf('continuous')>=0) k.applyConstraints({ advanced:[{ focusMode:'continuous' }] }).catch(function(){});
      }catch(e){}
    }
    if(!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia){ el.classList.add('bad'); msg.textContent='이 화면에서는 카메라를 쓸 수 없습니다. 사파리나 크롬, 또는 설치한 코네트 앱에서 열어 주세요.'; return; }
    function start(){
      return camOpen().then(function(s){
        if(done){ if(!_scanOn){ clearTimeout(_camT); _camT=setTimeout(camOff,15000); } return; }
        v.srcObject=s; vt=null; vAt=Date.now(); focus(); var y=v.play(); if(y) y.catch(function(){});   // play() 가 끝나지 않는 폰이 있어 기다리지 않는다
      });
    }
    Promise.all([ start(), reader() ])
      .then(function(){ if(done) return; msg.textContent='네모 안에서 가장 큰 QR을 읽습니다'; vAt=t0=Date.now(); tick(); })
      .catch(fail);
  };

  /* ---------- 서비스워커 ---------- */
  if('serviceWorker' in navigator){ navigator.serviceWorker.register(CTX+'/m/sw.js',{scope:CTX+'/m/'}).catch(function(){}); }
})();
