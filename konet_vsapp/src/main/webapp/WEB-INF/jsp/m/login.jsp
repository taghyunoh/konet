<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%-- 모바일(PWA) 로그인 — /m/login.do (MobileController). 로그인 처리는 PC 와 같은 /user/loginChk.do. --%>
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#218ecb">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="코네트">
<title>코네트 로그인</title>
<link rel="manifest" href="<%=request.getContextPath()%>/m/manifest.json">
<link rel="apple-touch-icon" href="<%=request.getContextPath()%>/m/icons/apple-touch-icon.png?v=20270102c">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<script src="<%=request.getContextPath()%>/asset/js/ui-message.js"></script>
<style>
  /* sejong_app 화면 스타일 — Gmarket Sans · 파랑 (2027-01-02 「konet_vsapp 를 sejong_app 화면 스타일로」 · 공통은 m/m.css 맨 아래) */
  @font-face{ font-family:"Gmarket Sans"; font-weight:500; font-display:swap; src:url(<%=request.getContextPath()%>/m/fonts/GmarketSansMedium.otf) format("opentype"); }
  @font-face{ font-family:"Gmarket Sans"; font-weight:700; font-display:swap; src:url(<%=request.getContextPath()%>/m/fonts/GmarketSansBold.otf) format("opentype"); }
  :root{ --teal:#218ecb; --teal-d:#1668a8; --bd:#d3dcea; --ink:#2d303f; --mute:#6b7785; --bg:#f5faff; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; background:var(--bg); color:var(--ink);
    font-family:"Gmarket Sans","Pretendard Variable",Pretendard,"Malgun Gothic",sans-serif; letter-spacing:-.04em; -webkit-text-size-adjust:100%; }
  /* 뒤배경 — 옅은 청록 번짐 두 곳(오른쪽 위·왼쪽 아래) + 잔 점무늬. 이미지 없이 CSS 만 */
  body{ min-height:100vh; min-height:100dvh;
    background:
      radial-gradient(rgba(33,142,203,.07) 1px, transparent 1.6px) 0 0/18px 18px,
      radial-gradient(460px 460px at 108% -8%, rgba(33,142,203,.24), transparent 70%),
      radial-gradient(420px 420px at -12% 108%, rgba(33,142,203,.18), transparent 70%),
      linear-gradient(180deg,#f5faff 0%,#e3ecf7 100%); }
  .wrap{ min-height:100vh; min-height:100dvh; display:flex; flex-direction:column; justify-content:center;
    padding:24px 20px calc(24px + env(safe-area-inset-bottom)); max-width:440px; margin:0 auto; }
  .brand{ display:flex; align-items:center; gap:12px; margin-bottom:28px; }
  .brand img{ width:52px; height:52px; border-radius:13px; }
  .brand h1{ margin:0; font-size:28px; color:var(--teal-d); }
  .brand p{ margin:2px 0 0; font-size:16px; color:var(--mute); }
  label{ display:block; font-size:16px; font-weight:600; color:var(--mute); margin:14px 0 6px; }
  input[type=text],input[type=password]{ width:100%; height:50px; border:1px solid var(--bd); border-radius:10px;
    padding:0 14px; font-size:19px; font-family:inherit; background:#fff; color:var(--ink); }
  input:focus{ outline:none; border-color:var(--teal); box-shadow:0 0 0 3px rgba(33,142,203,.18); }
  .save{ display:flex; align-items:center; gap:8px; margin:14px 0 0; font-size:17px; color:var(--ink); }
  .save input{ width:20px; height:20px; accent-color:var(--teal); }
  button{ width:100%; height:52px; margin-top:22px; border:0; border-radius:10px; background:var(--teal);
    color:#fff; font-size:20px; font-weight:700; font-family:inherit; }
  button:disabled{ opacity:.6; }
  /* 📲 휴대폰에 설치 (2026-12-25 「연결만 되고 설치 메뉴가 안 뜸」) — 브라우저가 설치를 허락하면 단추, 아니면 그 브라우저의 설치 길 안내 */
  .inst{ margin-top:22px; padding:14px 14px 12px; border:1px dashed #9cc3e6; border-radius:12px; background:rgba(255,255,255,.78); }
  .inst b{ display:block; font-size:17px; color:var(--teal-d); margin-bottom:4px; }
  .inst p{ margin:0; font-size:15.5px; line-height:1.55; color:var(--ink); }
  .inst em{ font-style:normal; font-weight:700; color:var(--teal-d); }
  .inst button{ height:46px; margin-top:10px; background:#fff; color:var(--teal-d); border:1.5px solid var(--teal); font-size:18px; }
</style>
</head>
<body>
<div class="wrap">
  <div class="brand">
    <img src="<%=request.getContextPath()%>/m/icons/icon-192.png?v=20270102c" alt="">
    <div><h1>코네트</h1><p>물류·매출 (모바일)</p></div>
  </div>
  <%-- 장시간 미사용으로 자동 로그아웃된 직후에만 보인다 (2027-01-01 · m.js idleGo) --%>
  <p id="idleMsg" hidden style="margin:0 0 14px; padding:10px 12px; border-radius:10px; background:#fff6e5; color:#8a5a00; font-size:15px; line-height:1.45"></p>
  <form id="f" autocomplete="on" onsubmit="mLogin(); return false;">
    <label for="compCd">회사코드</label>
    <input type="text" id="compCd" autocomplete="organization" autocapitalize="characters">
    <label for="userId">아이디</label>
    <input type="text" id="userId" autocomplete="username" autocapitalize="off">
    <label for="passWd">비밀번호</label>
    <input type="password" id="passWd" autocomplete="current-password">
    <div class="save"><input type="checkbox" id="saveId"><label for="saveId" style="margin:0;font-weight:500;color:var(--ink)">회사코드·아이디 저장</label></div>
    <button type="submit" id="btn">로그인</button>
  </form>
  <div class="inst" id="mInst" hidden>
    <b>📲 휴대폰에 설치</b>
    <p id="mInstTxt"></p>
    <button type="button" id="mInstBtn" hidden></button>
  </div>
</div>
<script>
var CTX = '<%=request.getContextPath()%>';
if (typeof window._alertBox !== 'function') { window._alertBox = function(m){ alert(String(m).replace(/<[^>]*>/g,'')); }; }
var K_COMP='konetM.compCd', K_ID='konetM.userId';
/* 커서 = «비어 있는 첫 칸» — 회사코드·아이디가 차 있으면 비밀번호로 간다.
   저장값(localStorage)만 보던 것을 칸의 실제 값·브라우저 자동완성까지 보게 했다(2026-09-12 「회사코드 아이디가 있으면 비밀번호로」). */
var _mFocusDone=false;
function mFilled(el){
  if(el.value) return true;
  try{ if(el.matches(':autofill')) return true; }catch(e){}
  try{ if(el.matches(':-webkit-autofill')) return true; }catch(e){}
  return false;
}
function mFocusFirst(){
  if(_mFocusDone) return;
  var ids=['compCd','userId','passWd'], el=null;
  for(var i=0;i<ids.length;i++){ var x=document.getElementById(ids[i]); if(!mFilled(x)){ el=x; break; } }
  el=el||document.getElementById('passWd');   // 셋 다 차 있으면(자동완성) 비밀번호 — 그대로 Enter 면 로그인
  if(document.activeElement!==el){ try{ el.focus({preventScroll:true}); }catch(e){ el.focus(); } }
}
(function(){
  try{
    var c=localStorage.getItem(K_COMP), u=localStorage.getItem(K_ID);
    if(c){ document.getElementById('compCd').value=c; }
    if(u){ document.getElementById('userId').value=u; document.getElementById('saveId').checked=true; }
  }catch(e){}
  mFocusFirst();
  /* 브라우저 자동완성은 화면을 그린 «뒤에» 칸을 채우고, 뒤로가기(bfcache)로 돌아오면 이 스크립트가 다시 돌지 않는다 → 몇 번 더 맞춘다.
     단 사람이 한 번이라도 누르거나 치면 그 뒤로는 커서를 옮기지 않는다(치는 도중에 칸이 바뀌면 안 된다). */
  ['pointerdown','touchstart','keydown'].forEach(function(t){ document.addEventListener(t,function(){ _mFocusDone=true; },true); });
  window.addEventListener('load',function(){ mFocusFirst(); setTimeout(mFocusFirst,300); setTimeout(mFocusFirst,900); });
  window.addEventListener('pageshow',function(e){ if(e.persisted){ _mFocusDone=false; mFocusFirst(); } });
  window.addEventListener('focus',mFocusFirst);
})();
function mLogin(){
  var comp=document.getElementById('compCd').value.trim(),
      id=document.getElementById('userId').value.trim(),
      pw=document.getElementById('passWd').value;
  if(!comp){ _alertBox('회사코드를 입력하세요.',{icon:'⚠️'}); return; }
  if(!id){ _alertBox('아이디를 입력하세요.',{icon:'⚠️'}); return; }
  if(!pw){ _alertBox('비밀번호를 입력하세요.',{icon:'⚠️'}); return; }
  var btn=document.getElementById('btn'); btn.disabled=true; btn.textContent='확인 중…';
  fetch(CTX+'/user/loginChk.do',{ method:'POST', credentials:'same-origin',
    headers:{'Content-Type':'application/x-www-form-urlencoded'},
    body:'compCd='+encodeURIComponent(comp)+'&userId='+encodeURIComponent(id)+'&passWd='+encodeURIComponent(pw) })
  .then(function(r){ return r.json(); })
  .then(function(d){
    if(d.error_code!=='00000'){ throw new Error(d.error_mess||'로그인 실패'); }
    try{
      if(document.getElementById('saveId').checked){ localStorage.setItem(K_COMP,comp); localStorage.setItem(K_ID,id); }
      else { localStorage.removeItem(K_COMP); localStorage.removeItem(K_ID); }
    }catch(e){}
    try{ localStorage.setItem('konetMLast', String(Date.now())); }catch(e){}   // 미사용 시간은 로그인한 지금부터 센다 (m.js idleWatch)
    /* 판매·수금·재고 주소에서 로그인 화면이 떴으면(서버가 넘기지 않고 그 자리에서 보여 준다) 그 화면으로 되돌아간다 */
    var here=location.pathname.replace(/^.*\/m\//,'');
    location.replace(/^(sales|settle|stock|whstock|whmove|summary)\.do$/.test(here) ? location.pathname+location.search : CTX+'/m/index.do');
  })
  .catch(function(e){
    btn.disabled=false; btn.textContent='로그인';
    _alertBox(e.message||'로그인 요청 중 오류가 발생했습니다.',{icon:'❌',okColor:'red'});
  });
}
try{   /* 자동 로그아웃으로 왔으면 이유를 한 번 알린다 */
  var _im=sessionStorage.getItem('konetMIdleOut');
  if(_im){ sessionStorage.removeItem('konetMIdleOut'); var _ie=document.getElementById('idleMsg'); _ie.textContent='⏰ '+_im+'분 동안 사용하지 않아 자동 로그아웃되었습니다. 다시 로그인해 주세요.'; _ie.hidden=false; }
}catch(e){}
if('serviceWorker' in navigator){ navigator.serviceWorker.register(CTX+'/m/sw.js',{scope:CTX+'/m/'}).catch(function(){}); }

/* ── 📲 휴대폰에 설치 ──
   설치 메뉴는 «브라우저»가 띄운다 — 화면이 아무 말도 안 하면 카톡·네이버 앱 안 브라우저나 아이폰에서는 길이 안 보인다.
   ① 브라우저가 설치를 허락하면(beforeinstallprompt) [앱 설치] 단추 ② 아니면 그 브라우저에서 설치하는 길을 글로 안내.
   이미 설치해 연 화면(standalone)에서는 아무것도 안 보인다. */
(function(){
  var box=document.getElementById('mInst'), txt=document.getElementById('mInstTxt'), btn=document.getElementById('mInstBtn');
  if(!box) return;
  var standalone=false;
  try{ standalone = (window.matchMedia && window.matchMedia('(display-mode: standalone)').matches) || window.navigator.standalone===true; }catch(e){}
  if(standalone) return;
  var ua=navigator.userAgent||'', here=location.href, deferred=null;
  var isIOS=/iPhone|iPad|iPod/i.test(ua) || (/Macintosh/i.test(ua) && navigator.maxTouchPoints>1);
  var isAnd=/Android/i.test(ua);
  if(!isIOS && !isAnd) return;   /* PC 웹에서는 설치 칸을 안 보인다 — QR 로 여는 휴대폰에서만 (2026-12-26) */
  var inKakao=/KAKAOTALK/i.test(ua);
  var inApp=inKakao || /NAVER\(inapp|DaumApps|Line\/|FBAN|FBAV|Instagram|BAND\//i.test(ua);
  var isSamsung=/SamsungBrowser/i.test(ua);
  function show(html, label, fn){
    txt.innerHTML=html;
    if(label){ btn.textContent=label; btn.hidden=false; btn.onclick=fn; } else { btn.hidden=true; btn.onclick=null; }
    box.hidden=false;
  }
  function guide(){
    if(deferred) return;
    if(inApp){
      if(isAnd){
        show('지금은 <em>앱 안의 브라우저</em>라 설치가 안 됩니다. 아래 단추로 <em>크롬</em>에서 연 뒤 설치하세요.', '크롬으로 열기', function(){
          location.href = inKakao ? 'kakaotalk://web/openExternal?url='+encodeURIComponent(here)
                                  : 'intent://'+here.replace(/^https?:\/\//,'')+'#Intent;scheme=https;package=com.android.chrome;end';
        });
      } else if(inKakao){
        show('지금은 <em>카카오톡 안의 브라우저</em>라 설치가 안 됩니다. 아래 단추로 <em>Safari</em>에서 연 뒤, 공유 단추 → <em>홈 화면에 추가</em>를 누르세요.', 'Safari 로 열기', function(){
          location.href='kakaotalk://web/openExternal?url='+encodeURIComponent(here);
        });
      } else {
        show('지금은 <em>앱 안의 브라우저</em>라 설치가 안 됩니다. 화면의 ⋯ 메뉴에서 <em>Safari 로 열기</em>를 누른 뒤, 공유 단추 → <em>홈 화면에 추가</em>를 누르세요.');
      }
    } else if(isIOS){
      /* 아이폰은 여는 곳마다 공유 단추 자리가 다르고, QR 스캐너로 열면 아예 없다(2026-12-25 「QR 찍으면 공유가 안 뜸」) */
      if(/CriOS|FxiOS|EdgiOS|Whale/i.test(ua)){
        show('주소창 오른쪽의 <em>공유 단추</em>(없으면 <em>⋯ 메뉴 → 공유</em>)를 누르고 <em>홈 화면에 추가</em>를 고르세요. 안 보이면 이 주소를 <em>Safari</em>에서 여세요.');
      } else {
        show('<em>① 공유 단추가 안 보이면</em> — 화면 오른쪽 아래 <em>나침반 모양(Safari 로 열기)</em>을 먼저 누르세요. QR 스캐너로 열면 공유 단추가 없습니다.<br>'
           + '<em>② Safari 에서</em> — 아래 <em>공유 단추</em>(네모에서 화살표가 올라가는 모양. 없으면 <em>⋯</em> 를 누르면 그 안에 있습니다) → 목록을 아래로 내려 <em>홈 화면에 추가</em>.');
      }
    } else if(isSamsung){
      show('화면 아래 <em>≡ 메뉴</em> → <em>현재 페이지 추가</em> → <em>홈 화면</em>을 누르세요. (주소창의 설치 아이콘 ⤓ 이 보이면 그것을 눌러도 됩니다)');
    } else if(isAnd){
      show('오른쪽 위 <em>⋮ 메뉴</em> → <em>앱 설치</em> 또는 <em>홈 화면에 추가</em>를 누르세요.');
    } else {
      show('주소창 오른쪽의 <em>설치 아이콘</em>을 누르거나, 브라우저 메뉴에서 <em>앱 설치</em>를 고르세요.');
    }
  }
  window.addEventListener('beforeinstallprompt', function(e){
    e.preventDefault(); deferred=e;
    show('홈 화면에 아이콘을 만들어 앱처럼 씁니다.', '앱 설치', function(){
      if(!deferred) return;
      var d=deferred; deferred=null; btn.disabled=true;
      d.prompt();
      (d.userChoice||Promise.resolve({})).then(function(r){
        btn.disabled=false;
        if(r && r.outcome==='accepted'){ box.hidden=true; } else { deferred=d; }
      }).catch(function(){ btn.disabled=false; });
    });
  });
  window.addEventListener('appinstalled', function(){ deferred=null; box.hidden=true; });
  /* 브라우저가 설치를 허락하는 신호는 화면이 뜬 뒤 조금 있다 온다 — 그때까지 안 오면 글 안내를 보인다 */
  setTimeout(guide, inApp||isIOS ? 0 : 2500);
})();
</script>
</body>
</html>
