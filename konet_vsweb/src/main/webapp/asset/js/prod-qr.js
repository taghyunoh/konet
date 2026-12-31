/* 상품 QR코드 만들기 (2026-12-31 사용자 「상품등록에서 QR코드생성 추가」)
   · 상품코드등록 화면의 [🔳 QR코드] 단추 → 고른 상품의 QR 을 새 창에 띄워 인쇄하거나 그림 파일(PNG·SVG)로 저장한다.
   · QR 안에 담는 글자 = 상품코드 그대로. 모바일(창고이동·창고별재고·재고) [QR 찍기] 가 이 글자로 품목을 찾는다.
   · 바깥 라이브러리 없이 여기서 직접 만든다 — 바이트 모드 · 오류복원 Q(25%) · 버전 1~6(글자 약 70바이트까지).
     검증 = node 의 qrcode 라이브러리와 «칸 하나하나» 대조(마스크 8종 × 버전 1~6). 고칠 때는 그 대조를 다시 돌릴 것.
   · 서버·DB 는 쓰지 않는다. alert/confirm 없음(안내는 화면의 toast). */
(function(){
  'use strict';
  /* ── QR 만들기 ─────────────────────────────────────────────── */
  /* 버전별(1~6) 오류복원 Q : [블록당 복원 코드워드 수, [블록 자료 코드워드 수…]] · 남는 비트 */
  var VER=[null, [13,[13]], [22,[22]], [18,[17,17]], [26,[24,24]], [18,[15,15,16,16]], [24,[19,19,19,19]]];
  var EXP=[], LOG=[];
  (function(){ var x=1; for(var i=0;i<255;i++){ EXP[i]=x; LOG[x]=i; x<<=1; if(x&256) x^=0x11D; } })();
  function gmul(a,b){ return (a && b) ? EXP[(LOG[a]+LOG[b])%255] : 0; }
  function rsGen(deg){ var g=[1]; for(var i=0;i<deg;i++){ var n=[]; for(var j=0;j<=g.length;j++) n[j]=(j<g.length ? gmul(g[j], EXP[i]) : 0) ^ (j>0 ? g[j-1] : 0); g=n; } return g; }   /* g[k] = x^k 의 계수 */
  function rsRem(data, deg){
    var g=rsGen(deg), r=[]; for(var i=0;i<deg;i++) r.push(0);
    data.forEach(function(b){ var f=b^r.shift(); r.push(0); for(var k=0;k<deg;k++) r[k]^=gmul(g[deg-1-k], f); });
    return r;
  }
  function utf8(s){ var o=[], e=unescape(encodeURIComponent(String(s))); for(var i=0;i<e.length;i++) o.push(e.charCodeAt(i)); return o; }
  function make(text, opt){
    var bytes=utf8(text), v=0, i, j;
    for(i=1;i<=6;i++){ var cap=VER[i][1].reduce(function(a,b){ return a+b; },0); if(bytes.length+2<=cap){ v=i; break; } }
    if(!v || !bytes.length) return null;                       /* 너무 길거나 빈 글자 */
    var ecLen=VER[v][0], blk=VER[v][1], total=blk.reduce(function(a,b){ return a+b; },0);
    /* 자료 비트 : 모드(바이트 0100) + 글자수 8비트 + 자료 + 끝표시 + 채움 */
    var bits=[]; var put=function(val,len){ for(var k=len-1;k>=0;k--) bits.push((val>>>k)&1); };
    put(4,4); put(bytes.length,8); bytes.forEach(function(b){ put(b,8); });
    put(0, Math.min(4, total*8-bits.length)); while(bits.length%8) bits.push(0);
    var cw=[]; for(i=0;i<bits.length;i+=8){ var x=0; for(j=0;j<8;j++) x=(x<<1)|bits[i+j]; cw.push(x); }
    for(var pad=0xEC; cw.length<total; pad^=0xEC^0x11) cw.push(pad);
    /* 블록 나누기 → 복원 코드워드 → 엇갈려 늘어놓기 */
    var D=[], E=[], at=0; blk.forEach(function(n){ var d=cw.slice(at, at+n); at+=n; D.push(d); E.push(rsRem(d, ecLen)); });
    var out=[], mx=Math.max.apply(null, blk);
    for(i=0;i<mx;i++) D.forEach(function(d){ if(i<d.length) out.push(d[i]); });
    for(i=0;i<ecLen;i++) E.forEach(function(e){ out.push(e[i]); });
    /* 칸 놓기 */
    var n=17+4*v, M=[], F=[];
    for(i=0;i<n;i++){ M.push([]); F.push([]); for(j=0;j<n;j++){ M[i].push(false); F[i].push(false); } }
    var fn=function(x,y,dark){ M[y][x]=!!dark; F[y][x]=true; };
    for(i=0;i<n;i++){ fn(6,i,i%2===0); fn(i,6,i%2===0); }                       /* 타이밍 */
    var finder=function(cx,cy){ for(var dy=-4;dy<=4;dy++) for(var dx=-4;dx<=4;dx++){ var d=Math.max(Math.abs(dx),Math.abs(dy)), x=cx+dx, y=cy+dy;
      if(x>=0 && x<n && y>=0 && y<n) fn(x,y,d!==2 && d!==4); } };
    finder(3,3); finder(n-4,3); finder(3,n-4);
    if(v>=2){ var c=n-7; for(var ay=-2;ay<=2;ay++) for(var ax=-2;ax<=2;ax++) fn(c+ax, c+ay, Math.max(Math.abs(ax),Math.abs(ay))!==1); }   /* 정렬 무늬(버전 2~6은 하나) */
    var fmt=function(mask){
      var data=(3<<3)|mask, rem=data;                                           /* Q = 11 */
      for(var k=0;k<10;k++) rem=(rem<<1)^((rem>>>9)*0x537);
      var b=((data<<10)|rem)^0x5412, bit=function(k){ return ((b>>>k)&1)!==0; };
      for(k=0;k<=5;k++) fn(8,k,bit(k));
      fn(8,7,bit(6)); fn(8,8,bit(7)); fn(7,8,bit(8));
      for(k=9;k<15;k++) fn(14-k,8,bit(k));
      for(k=0;k<8;k++) fn(n-1-k,8,bit(k));
      for(k=8;k<15;k++) fn(8,n-15+k,bit(k));
      fn(8,n-8,true);
    };
    fmt(0);                                                                     /* 자리부터 잡는다 */
    var idx=0, nb=out.length*8;
    for(var right=n-1; right>=1; right-=2){
      if(right===6) right=5;
      for(var vert=0; vert<n; vert++) for(j=0;j<2;j++){
        var xx=right-j, up=((right+1)&2)===0, yy=up ? n-1-vert : vert;
        if(!F[yy][xx] && idx<nb){ M[yy][xx]=((out[idx>>>3]>>>(7-(idx&7)))&1)!==0; idx++; }
      }
    }
    var MASK=[function(x,y){ return (x+y)%2===0; }, function(x,y){ return y%2===0; }, function(x,y){ return x%3===0; }, function(x,y){ return (x+y)%3===0; },
              function(x,y){ return (Math.floor(x/3)+Math.floor(y/2))%2===0; }, function(x,y){ return x*y%2+x*y%3===0; },
              function(x,y){ return (x*y%2+x*y%3)%2===0; }, function(x,y){ return ((x+y)%2+x*y%3)%2===0; }];
    var flip=function(k){ for(var y=0;y<n;y++) for(var x=0;x<n;x++) if(!F[y][x] && MASK[k](x,y)) M[y][x]=!M[y][x]; };
    var penalty=function(){
      var p=0, x, y, k, dark=0;
      for(k=0;k<2;k++) for(y=0;y<n;y++){                                         /* 같은 색 5칸 이상 줄 */
        var run=1; for(x=1;x<n;x++){ var a=k?M[x][y]:M[y][x], b0=k?M[x-1][y]:M[y][x-1];
          if(a===b0){ run++; if(run===5) p+=3; else if(run>5) p++; } else run=1; }
      }
      for(y=0;y<n-1;y++) for(x=0;x<n-1;x++){ var q=M[y][x]; if(q===M[y][x+1] && q===M[y+1][x] && q===M[y+1][x+1]) p+=3; }   /* 2×2 덩어리 */
      var P1=[1,0,1,1,1,0,1,0,0,0,0], P2=[0,0,0,0,1,0,1,1,1,0,1];                 /* 위치 무늬 닮은 꼴 */
      for(k=0;k<2;k++) for(y=0;y<n;y++) for(x=0;x<=n-11;x++){
        var m1=true, m2=true; for(var t=0;t<11;t++){ var c2=(k?M[x+t][y]:M[y][x+t])?1:0; if(c2!==P1[t]) m1=false; if(c2!==P2[t]) m2=false; }
        if(m1) p+=40; if(m2) p+=40;
      }
      for(y=0;y<n;y++) for(x=0;x<n;x++) if(M[y][x]) dark++;                       /* 검은 칸 비율 */
      p+=Math.floor(Math.abs(dark*100/(n*n)-50)/5)*10;
      return p;
    };
    var best=(opt && opt.mask!=null) ? opt.mask : -1;
    if(best<0){ var bp=Infinity; for(i=0;i<8;i++){ flip(i); fmt(i); var pp=penalty(); if(pp<bp){ bp=pp; best=i; } flip(i); } }
    flip(best); fmt(best);
    return { n:n, m:M, version:v, mask:best };
  }
  /* 검은 칸을 가로로 이어 붙인 SVG path (칸 1 = 길이 1) — off = 바깥 흰 여백 칸 수 */
  function path(q, off){
    var p='', n=q.n; off=off||0;
    for(var r=0;r<n;r++) for(var c=0;c<n;c++) if(q.m[r][c]){ var e=c; while(e<n && q.m[r][e]) e++; p+='M'+(c+off)+' '+(r+off)+'h'+(e-c)+'v1h-'+(e-c)+'z'; c=e; }
    return p;
  }
  var QUIET=4;   /* 바깥 흰 여백(칸) — 규격이 정한 최소 4칸. 그림 파일에는 이 여백을 넣어 준다 */
  var FONT='"Malgun Gothic","맑은 고딕","Apple SD Gothic Neo",sans-serif';
  /* 저장 그림에 넣을 글자 자리 (칸 단위) — 코드 한 줄(굵게) + 품목명 최대 3줄. QR 아래 흰 여백 4칸은 그대로 두고 그 밑에 적는다
     (2026-12-31 사용자 「저장하면 표시도 보이게」). wrap = 글자 폭을 재는 함수(화면 canvas) — 없으면 글자 수로 어림한다 */
  function textBox(q, it, wrap){
    var w=q.n+QUIET*2, cs=w*0.085, ns=w*0.052, nm=String(it.nm||'')+(it.spec ? ' · '+it.spec : '');
    var meas=wrap || function(t){ var x=0; for(var i=0;i<t.length;i++) x+=(t.charCodeAt(i)>255 ? 1 : 0.56); return x; };   /* 글자 크기 1 일 때의 폭 */
    var max=(w-2)/ns, lines=[], cur='';
    for(var i=0;i<nm.length;i++){ var c=nm.charAt(i); if(meas(cur+c)>max && cur){ lines.push(cur); cur=''; if(lines.length===3) break; } cur+=c; }
    if(lines.length<3 && cur) lines.push(cur); else if(lines.length===3 && i<nm.length) lines[2]=lines[2].slice(0,-1)+'…';
    var top=q.n+QUIET*2-1;                                    /* 글자 시작 높이 */
    return { w:w, cs:cs, ns:ns, cd:String(it.cd), lines:lines, codeY:top+cs*0.85, nameY:top+cs*1.3, lh:ns*1.32, h:top+cs*1.3+lines.length*ns*1.32+1.2 };
  }
  /* ★파일을 열면 «창에 꽉 차게» 보인다 — width·height 를 mm 로 박으면 브라우저에서 왼쪽 위에 30mm 로 작게 떴다
       (2026-12-31 사용자 「파일로 바로 보이게」). 실제 크기는 주석과 data-mm 에 남긴다 — 벡터라 인쇄소에서 원하는 크기로 놓으면 된다 */
  function svgFile(q, mm, T){
    var w=q.n+QUIET*2, h=T ? T.h : w, k=mm/q.n, tx='';
    if(T){ tx='<text x="'+(w/2)+'" y="'+T.codeY.toFixed(2)+'" text-anchor="middle" font-family=\''+FONT+'\' font-weight="700" font-size="'+T.cs.toFixed(2)+'" fill="#000">'+esc(T.cd)+'</text>';
      T.lines.forEach(function(l,i){ tx+='<text x="'+(w/2)+'" y="'+(T.nameY+(i+0.85)*T.lh).toFixed(2)+'" text-anchor="middle" font-family=\''+FONT+'\' font-size="'+T.ns.toFixed(2)+'" fill="#000">'+esc(l)+'</text>'; }); }
    return '<?xml version="1.0" encoding="UTF-8"?>\n<!-- 실제 크기 : QR '+mm+'mm (전체 '+(k*w).toFixed(1)+' x '+(k*h).toFixed(1)+'mm) -->\n<svg xmlns="http://www.w3.org/2000/svg" width="100%" height="100%" data-mm="'+mm+'" viewBox="0 0 '+w+' '+h.toFixed(2)+'">'
         + '<rect width="'+w+'" height="'+h.toFixed(2)+'" fill="#fff"/><path d="'+path(q,QUIET)+'" fill="#000" shape-rendering="crispEdges"/>'+tx+'</svg>\n';
  }
  function esc(v){ return String(v==null?'':v).replace(/[&<>"']/g, function(c){ return ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'})[c]; }); }
  function fileNm(cd){ return 'QR_'+String(cd).replace(/[^0-9A-Za-z가-힣_.-]/g,'_'); }

  /* ── 새 창 : 크기·장수 고르기 + 인쇄 + PNG/SVG 저장 ─────────────── */
  function open(items){
    var list=[], bad=[];
    (items||[]).forEach(function(it){ var cd=String(it.cd||'').trim(); if(!cd) return; var q=make(cd); if(q) list.push({ cd:cd, nm:it.nm||'', spec:it.spec||'', q:q }); else bad.push(cd); });
    if(!list.length) return { ok:false, msg: bad.length ? ('상품코드가 너무 길어 QR 로 만들 수 없습니다 — '+bad[0]) : 'QR 로 만들 상품코드가 없습니다.' };
    /* 창은 화면 «오른쪽»에 띄운다 — 왼쪽 위에 뜨면 고른 상품 줄을 가렸다 (2026-12-31 사용자 「우측으로 뜨게」). 이미 떠 있는 창도 그 자리로 옮긴다 */
    var W0=900, sx=(window.screenX!=null?window.screenX:0), sy=(window.screenY!=null?window.screenY:0), ow=window.outerWidth||1280;
    var lf=Math.max(0, Math.round(sx+ow-W0-24)), tp=Math.max(0, Math.round(sy+150));
    var w=window.open('', 'konetProdQr', 'width='+W0+',height=460,left='+lf+',top='+tp+',scrollbars=yes,resizable=yes');
    try{ if(w) w.moveTo(lf, tp); }catch(e){}
    if(!w) return { ok:false, msg:'새 창이 막혀 있습니다 — 브라우저 주소창 옆의 팝업 차단을 풀고 다시 눌러 주세요.' };
    var d=w.document;
    d.open();
    d.write('<!doctype html><html lang="ko"><head><meta charset="utf-8"><title>상품 QR코드 — '+esc(list[0].cd)+(list.length>1?' 외 '+(list.length-1)+'건':'')+'</title><style>'
      +'@page{size:A4;margin:10mm}*{box-sizing:border-box}body{margin:0;font-family:"Malgun Gothic","맑은 고딕",sans-serif;color:#000;background:#eef2f5}'
      +'.bar{position:sticky;top:0;z-index:2;display:flex;flex-wrap:wrap;gap:10px;align-items:center;padding:10px 14px;background:#1f2a37;color:#fff;font-size:13px}'
      +'.bar b{font-size:14px;margin-right:6px}.bar label{display:flex;align-items:center;gap:5px}.bar select,.bar input[type=number]{height:30px;border:0;border-radius:5px;padding:0 6px;font-size:13px}'
      +'.bar input[type=number]{width:62px}.bar button{height:32px;padding:0 14px;border:0;border-radius:6px;font-size:13px;font-weight:700;cursor:pointer;background:#fff;color:#1f2a37}'
      +'.bar button.p{background:#17a08f;color:#fff}.tip{padding:8px 14px;font-size:12.5px;color:#5a6b7a;line-height:1.6}'
      +'.sheet{background:#fff;margin:0 14px 18px;padding:6mm;display:flex;flex-wrap:wrap;align-content:flex-start;gap:0}'
      +'.c{border:.2mm dashed #b5bec7;text-align:center;padding:5mm 4mm 3mm;break-inside:avoid;page-break-inside:avoid}.c svg{display:block;margin:0 auto}'
      +'.c b{display:block;margin-top:2.5mm;font-size:12pt;letter-spacing:.3mm}.c small{display:block;margin-top:.8mm;font-size:8pt;line-height:1.3;word-break:break-all}'
      +'.notx b,.notx small{display:none}.notx{padding-bottom:5mm}'
      +'@media print{body{background:#fff}.bar,.tip{display:none}.sheet{margin:0;padding:0}.c{border-color:#ddd}}'
      +'</style></head><body>'
      +'<div class="bar"><b>🔳 상품 QR코드</b>'
      +'<label>크기 <select id="sz"><option value="20">20mm</option><option value="25">25mm</option><option value="30" selected>30mm</option><option value="40">40mm</option><option value="50">50mm</option><option value="70">70mm</option></select></label>'
      +'<label>장수 <input type="number" id="cp" min="1" max="200" value="1"></label>'
      +'<label><input type="checkbox" id="tx" checked> 코드·품목명 글자</label>'
      +'<button class="p" id="bp">🖨 인쇄</button><button id="bg">그림 저장</button><button id="bx">닫기</button></div>'
      /* 안내 글은 뺐다 (2026-12-31 사용자 「표시 제거」) — 창에는 단추 줄과 QR 만 */
      +'<div class="sheet" id="sh"></div></body></html>');
    d.close();
    var $=function(i){ return d.getElementById(i); };
    var draw=function(){
      var mm=+$('sz').value||30, cp=Math.max(1, Math.min(200, Math.floor(+$('cp').value||1))), tx=$('tx').checked, h='';
      list.forEach(function(it){
        var cell='<div class="c'+(tx?'':' notx')+'" style="width:'+(mm+14)+'mm"><svg xmlns="http://www.w3.org/2000/svg" width="'+mm+'mm" height="'+mm+'mm" viewBox="0 0 '+it.q.n+' '+it.q.n+'" shape-rendering="crispEdges"><path d="'+path(it.q,0)+'" fill="#000"/></svg>'
          +'<b>'+esc(it.cd)+'</b><small>'+esc(it.nm)+(it.spec?' · '+esc(it.spec):'')+'</small></div>';
        for(var k=0;k<cp;k++) h+=cell;
      });
      $('sh').innerHTML=h;
      fit();
    };
    /* 창 높이를 내용에 맞춘다 — 아래 빈 자리가 크게 남지 않게 (2026-12-31 사용자 「하단 축소」). 장수·크기를 늘리면 화면 높이까지 따라 커진다 */
    var fit=function(){ try{ var need=d.documentElement.scrollHeight+(w.outerHeight-w.innerHeight)+4, max=(w.screen && w.screen.availHeight ? w.screen.availHeight-40 : 800);
      w.resizeTo(w.outerWidth, Math.max(320, Math.min(need, max))); }catch(e){} };
    /* ★내려받기는 «물류 화면 쪽»(이 창을 띄운 문서)에서 건다 — 주소줄 없는 작은 새 창에서 연달아 내려받으면(PNG 뒤 SVG) 화면이 먹통이 됐다
         (2026-12-31 사용자 「PNG 저장후 SVG 하면 먹통있었음」). 새 창에서는 그림만 만들고, 파일로 내보내는 일은 본 화면이 한다.
         두 번을 잇달아 눌러도 겹치지 않게 0.4초 간격으로 줄 세운다. 본 화면이 없어졌으면(닫힘) 종전처럼 이 창에서 내려받는다 */
    var _q=[], _busy=false;
    var pump=function(){ if(_busy || !_q.length) return; _busy=true; var j=_q.shift(), D=d, W=w;
      try{ if(document && document.body && window.URL){ D=document; W=window; } }catch(e){}
      try{ var a=D.createElement('a'), u=W.URL.createObjectURL(j.b); a.href=u; a.download=j.n; a.style.display='none'; D.body.appendChild(a); a.click(); D.body.removeChild(a);
        setTimeout(function(){ try{ W.URL.revokeObjectURL(u); }catch(e){} }, 10000); }catch(e){}
      setTimeout(function(){ _busy=false; pump(); }, 400); };
    /* ★SVG 도 PNG 와 «똑같은 길»로 내려받는다 (2026-12-31 사용자 「SVG 도 파일 저장처럼」) — PNG 는 그림이 다 만들어진 뒤(단추 누름이 끝난 다음) 내려받는데
         SVG 만 단추를 누르는 그 순간에 바로 내려받았고, 먹통은 SVG 쪽에서만 났다. 이제 둘 다 누름이 끝난 뒤(0.15초) 내려받는다 */
    var save=function(blob, name){ _q.push({ b:blob, n:name }); setTimeout(pump, 150); };
    $('sz').onchange=draw; $('cp').oninput=draw; $('tx').onchange=draw;
    $('bp').onclick=function(){ w.focus(); w.print(); };
    $('bx').onclick=function(){ w.close(); };
    /* 글자 폭은 화면 canvas 로 잰다 — 한글·영문이 섞여도 줄이 그림 밖으로 나가지 않게 */
    var mg=d.createElement('canvas').getContext('2d');
    var wrap=function(t){ mg.font='100px '+FONT; return mg.measureText(t).width/100; };
    var box=function(it){ return $('tx').checked ? textBox(it.q, it, wrap) : null; };   /* [코드·품목명 글자] 를 끄면 QR 만 저장 */
    /* [SVG 저장] 단추는 뺐다 (2026-12-31 사용자 「SVG 없애주고」 — 넣었다 뺐다 끝에 PNG 하나로). 단추가 없으면 아래 줄은 아무 일도 안 한다 */
    if($('bs')) $('bs').onclick=function(){ var mm=+$('sz').value||30; list.forEach(function(it){ var B=w.Blob; try{ if(window.Blob) B=window.Blob; }catch(e){} save(new B([svgFile(it.q, mm, box(it))], {type:'image/svg+xml'}), fileNm(it.cd)+'.svg'); }); };
    $('bg').onclick=function(){
      list.forEach(function(it){
        var cells=it.q.n+QUIET*2, px=Math.max(8, Math.floor(1200/cells)), cv=d.createElement('canvas'), T=box(it); cv.width=cells*px; cv.height=Math.ceil((T ? T.h : cells)*px);   /* 약 1,200px — 칸마다 같은 정수 픽셀이라 번지지 않는다 */
        var g=cv.getContext('2d'); g.fillStyle='#fff'; g.fillRect(0,0,cv.width,cv.height); g.fillStyle='#000';
        for(var r=0;r<it.q.n;r++) for(var c=0;c<it.q.n;c++) if(it.q.m[r][c]) g.fillRect((c+QUIET)*px, (r+QUIET)*px, px, px);
        if(T){ g.textAlign='center'; g.textBaseline='alphabetic'; g.font='700 '+(T.cs*px)+'px '+FONT; g.fillText(T.cd, cv.width/2, T.codeY*px);
          g.font=(T.ns*px)+'px '+FONT; T.lines.forEach(function(l,i){ g.fillText(l, cv.width/2, (T.nameY+(i+0.85)*T.lh)*px); }); }
        cv.toBlob(function(b){ if(b) save(b, fileNm(it.cd)+'.png'); }, 'image/png');
      });
    };
    draw(); w.focus();
    return { ok:true, n:list.length, skipped:bad };
  }
  window.konetQr={ make:make, path:path, svgFile:svgFile, textBox:textBox, open:open };

  /* 상품코드등록 화면의 단추 — 고른 줄(_sel)의 상품으로 연다. _sel·_byseq·toast 는 prodcd.jsp 의 것 */
  window.pcQrSel=function(){
    var say=function(m){ if(typeof toast==='function') toast(m,'warn'); };
    var o=(typeof _sel!=='undefined' && _sel!=null && typeof _byseq!=='undefined') ? _byseq[_sel] : null;
    if(!o){ say('QR 을 만들 상품을 먼저 선택하세요.'); return; }
    /* ★서브코드를 골랐으면 «주코드»로 만든다 — QR 안의 글자도, 아래에 적는 코드·품목명도 주코드 것 (2026-12-31 사용자 「주코드로 생성되게 코드도」).
         재고는 주코드 하나로 잡히므로 박스에는 주코드 QR 이 붙어야 한다. _subOf(서브코드 → 주코드 매칭줄)는 prodcd.jsp 의 것 */
    var sb=(typeof _subOf!=='undefined' && _subOf) ? _subOf[String(o.prodCd)] : null, m=o;
    if(sb && sb.prodCd && String(sb.prodCd)!==String(o.prodCd)){ var mp=_byseq[sb.prodSeq]; m=mp ? mp : { prodCd:sb.prodCd, prodNm:sb.prodNm||o.prodNm, spec:o.spec }; if(!m.prodCd) m={ prodCd:sb.prodCd, prodNm:o.prodNm, spec:o.spec }; }
    var r=open([{ cd:m.prodCd, nm:m.prodNm, spec:m.spec }]);
    if(!r.ok) say(r.msg);
    else if(m!==o && typeof toast==='function') toast('서브코드 '+o.prodCd+' → 주코드 '+m.prodCd+' 로 QR 을 만들었습니다.','info');
  };
})();
