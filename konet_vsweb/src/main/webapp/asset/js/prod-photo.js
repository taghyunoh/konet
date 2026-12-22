/* =====================================================================================================
   prod-photo.js — 상품코드등록 ▸ 상품 사진   (2026-12-22 신설)

   사용자 요청 : 「konet 상품코드에 상품사진을 넣고 싶어하는데」 → 「코드당 최대 2장인데 사용자는 한 장 이야기함」 → 「이대로 만들어줘」

   ■ 하는 일
     ① 수정 창(#ov)의 「상품 사진」 칸(#ppBox) — 대표 · 추가 두 칸. 칸 누르기(파일 고르기) · 끌어다 놓기 · Ctrl+V 붙여넣기.
        수정 창에서는 «넣는 즉시» 저장된다([저장]과 무관). 추가·복사등록 창에서는 들고 있다가 상품이 저장되면 같이 올린다(ppFlush).
     ② 목록 상품명 앞의 작은 그림(대표 사진) — 마우스를 올리면 조금 크게, 누르면 크게 보기.
     ③ 크게 보기 — 두 장이면 아래 단추로 바꿔 본다. 닫기 = ✕ · Esc · 바깥 누르기.
   ■ 사진은 브라우저가 줄여서 보낸다 : 긴 변 1000px JPEG(원본은 안 보낸다) + 목록용 300px. 한 장 450KB 를 넘으면 화질을 낮춘다
     (운영 nginx 요청 한도 1MB · 서버 상한 600KB).
   ■ 대표(1번)가 비어 있으면 2번 칸에 넣어도 1번으로 들어간다. 대표를 지우면 추가가 대표로 올라온다(서버 promote).
   ■ 서버 = ProdPhotoController (/prod/photoList · photoSave · photoDel · photoImg.do) · 표 = docs/sql/20261222_prod_photo.sql
     표가 아직 없으면(noTable) 칸에 안내만 뜨고 화면의 나머지는 그대로 돈다.
   ■ 기대는 것 (prodcd.jsp 의 전역) : CTX · _byseq · LIST · toast · esc · confirmBox  /  DOM : #ov · #ppBox · tbody#tb > tr[data-seq] > td.nm
     prodcd.jsp 가 부르는 것 : ppCell(상품코드) — 줄 그릴 때 · ppOpen(상품코드|null) — 창 열 때 · ppFlush(상품코드) — 새 상품 저장 뒤
   ⚠고친 뒤 prodcd.jsp 의 ?v= 를 올릴 것(브라우저 캐시)
   ===================================================================================================== */
(function(){
  'use strict';
  var D=document, W=window;
  var MAXPX=1000, THPX=300, MAXB=450*1024;
  var NM={ 1:'대표', 2:'추가' };
  /* ★[2026-12-22 사용자 「두개중에 추가만 히든처리」] 넣을 수 있는 칸 수 — 1 = 대표만(«추가» 칸 숨김) · 2 로 올리면 종전대로 두 칸.
     이미 추가 사진이 들어 있는 상품은 그 칸을 그대로 보여 준다(안 보이면 지울 길이 없다). */
  var MAXN=1;
  var _map={};            // 상품코드 → { 1:{seq,ver,w,h,bytes}, 2:{…} }
  var _state='load';      // load(읽는 중) · ok · notable(표 없음) · err
  var _errMsg='';
  var _cur=null;          // 열려 있는 수정 창의 상품코드 · null = 추가·복사등록 창
  var _pend={};           // 추가 창에서 미리 고른 사진 { 1:{img,thumb,w,h,fileNm}, 2:{…} }
  var _busy={}, _gen=0;   // 올리는 중인 칸 · 창을 새로 열 때마다 gen 을 올려 옛 창의 일이 새 창을 건드리지 않게
  var _pickSlot=1, _file=null;

  function ctx(){ return W.CTX||''; }
  function tst(s,t){ if(W.toast) W.toast(s, t||'info'); }
  function h(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
  function ovOpen(){ var o=D.getElementById('ov'); return !!(o && o.classList.contains('on')); }
  function src(ph, thumb){
    if(ph.img) return thumb ? (ph.thumb||ph.img) : ph.img;       // 아직 안 올린 사진(추가 창)
    return ctx()+'/prod/photoImg.do?seq='+ph.seq+(thumb?'&thumb=1':'')+'&v='+encodeURIComponent(ph.ver||'');
  }
  function put(cd, rows){
    var m={}; (rows||[]).forEach(function(r){ m[r.sortNo]={ seq:r.photoSeq, ver:r.ver, w:r.w, h:r.h, bytes:r.bytes }; });
    if(m[1]||m[2]) _map[String(cd)]=m; else delete _map[String(cd)];
  }
  function post(url, body){
    return fetch(ctx()+url, { method:'POST', credentials:'same-origin', headers:{ 'Content-Type':'application/json' }, body:JSON.stringify(body||{}) })
      .then(function(r){ return r.text().then(function(t){ var j=null; try{ j=JSON.parse(t); }catch(e){}
        if(!j) throw new Error('서버 응답 오류 (HTTP '+r.status+')');
        if(j.noTable){ _state='notable'; render(); }
        if(!j.ok) throw new Error(j.msg||'실패');
        return j; }); });
  }

  /* ── 사진 정보 읽기 (그림 제외) ── */
  function load(){
    _state='load';
    post('/prod/photoList.do', {}).then(function(j){
      var by={}; (j.data||[]).forEach(function(r){ var k=String(r.prodCd); (by[k]=by[k]||[]).push(r); });
      _map={}; Object.keys(by).forEach(function(k){ put(k, by[k]); });
      _state='ok'; paint(); render();
    }).catch(function(e){ if(_state!=='notable'){ _state='err'; _errMsg=e.message||''; } render(); });
  }

  /* ── 목록의 작은 그림 ── */
  W.ppCell=function(cd){
    var m=_map[String(cd)]; if(!m) return '';
    var ph=m[1]||m[2];
    return '<img class="ppt" loading="lazy" alt="" data-cd="'+h(cd)+'" src="'+h(src(ph,true))+'">';
  };
  function paint(cd){
    var tb=D.getElementById('tb'); if(!tb) return;
    var by=W._byseq||{}, trs=tb.querySelectorAll('tr[data-seq]');
    for(var i=0;i<trs.length;i++){
      var o=by[trs[i].getAttribute('data-seq')]; if(!o) continue;
      if(cd!=null && String(o.prodCd)!==String(cd)) continue;
      var td=trs[i].querySelector('td.nm'); if(!td) continue;
      var old=td.querySelector('img.ppt'), html=W.ppCell(o.prodCd);
      if(old) old.parentNode.removeChild(old);
      if(html) td.insertAdjacentHTML('afterbegin', html);
    }
  }
  function hov(el){
    var b=D.getElementById('ppHov');
    if(!el){ if(b) b.style.display='none'; return; }
    if(!b){ b=D.createElement('div'); b.id='ppHov'; b.innerHTML='<img alt="">'; D.body.appendChild(b); }
    b.firstChild.src=el.getAttribute('src');
    var r=el.getBoundingClientRect(), x=r.right+10, y=r.top-6;
    if(y+260>W.innerHeight) y=Math.max(6, W.innerHeight-260);
    b.style.left=x+'px'; b.style.top=y+'px'; b.style.display='block';
  }

  /* ── 수정 창의 사진 칸 ── */
  function slots(){ return _cur!=null ? (_map[_cur]||{}) : _pend; }
  function render(){
    var box=D.getElementById('ppBox'); if(!box) return;
    if(_state==='notable'){ box.innerHTML='<div class="ppmsg">사진 표가 아직 없습니다 — <b>docs/sql/20261222_prod_photo.sql</b> 을 DB 에 실행하면 여기서 사진을 넣을 수 있습니다.</div>'; return; }
    if(_state==='load'){ box.innerHTML='<div class="ppmsg">사진 정보를 읽는 중…</div>'; return; }
    if(_state==='err'){ box.innerHTML='<div class="ppmsg">사진 정보를 읽지 못했습니다'+(_errMsg?' — '+h(_errMsg):'')+' <a data-act="reload">다시 읽기</a></div>'; return; }
    var m=slots(), s='<div class="pprow">';
    [1,2].forEach(function(n){
      var ph=m[n], busy=_busy[n];
      if(n>MAXN && !ph && !busy) return;                  // 숨긴 칸(추가) — 이미 든 사진이 있을 때만 보인다
      s+='<div class="pps'+(ph?' has':'')+'" data-slot="'+n+'">'
        + '<div class="ppi" data-act="'+(busy?'':(ph?'view':'pick'))+'" title="'+(ph?'누르면 크게 봅니다':'눌러서 사진 파일을 고릅니다 — 끌어다 놓거나 Ctrl+V 로 붙여도 됩니다')+'">'
        + (busy ? '<span class="ppw">올리는 중…</span>' : (ph ? '<img alt="" src="'+h(src(ph,true))+'">' : '<span class="ppe">＋<br>'+NM[n]+' 사진</span>'))
        + '</div>'
        + '<div class="ppb"><b>'+NM[n]+'</b>'+((ph&&!busy) ? '<a data-act="pick">바꾸기</a><a class="d" data-act="del">지우기</a>' : '')+'</div>'
        + '</div>';
    });
    s+='<div class="pph">칸을 눌러 파일을 고르거나, 사진을 <b>끌어다 놓거나</b>, 복사한 그림을 <b>Ctrl+V</b> 로 넣습니다.<br>'
      + (_cur!=null ? '넣는 즉시 저장됩니다([저장]을 누르지 않아도 됩니다).' : '상품을 [저장]하면 사진도 함께 올라갑니다.')
      + '<br>'+(MAXN>1 ? '상품코드마다 2장까지 · ' : '')+'<b>대표</b> 사진이 목록에 보입니다.</div></div>';
    box.innerHTML=s;
  }
  W.ppOpen=function(cd){
    _cur=(cd==null||cd==='') ? null : String(cd);
    _pend={}; _busy={}; _gen++;
    render();
  };

  /* ── 줄이기 : 긴 변 MAXPX JPEG + 목록용 THPX ── */
  function draw(im, w, hh, max){
    var r=Math.min(1, max/Math.max(w,hh)), cw=Math.max(1,Math.round(w*r)), ch=Math.max(1,Math.round(hh*r));
    var c=D.createElement('canvas'); c.width=cw; c.height=ch;
    var g=c.getContext('2d'); g.fillStyle='#fff'; g.fillRect(0,0,cw,ch);   // 투명 PNG 는 흰 바탕으로
    g.imageSmoothingQuality='high'; g.drawImage(im,0,0,cw,ch);
    return { c:c, w:cw, h:ch };
  }
  function shrink(file){
    return new Promise(function(ok, no){
      if(!file){ no(new Error('파일이 없습니다.')); return; }
      var url=URL.createObjectURL(file), im=new Image();
      im.onload=function(){
        try{
          var w=im.naturalWidth, hh=im.naturalHeight; if(!w||!hh) throw new Error('size');
          var big=draw(im,w,hh,MAXPX), q=0.85, data=big.c.toDataURL('image/jpeg',q);
          while(data.length*0.75>MAXB && q>0.45){ q-=0.1; data=big.c.toDataURL('image/jpeg',q); }
          var th=draw(im,w,hh,THPX).c.toDataURL('image/jpeg',0.8);
          URL.revokeObjectURL(url);
          if(data.length*0.75>MAXB){ no(new Error('사진이 너무 큽니다 — 다른 사진으로 넣어 주세요.')); return; }
          ok({ img:data, thumb:th, w:big.w, h:big.h });
        }catch(e){ URL.revokeObjectURL(url); no(new Error('사진을 줄이지 못했습니다.')); }
      };
      im.onerror=function(){ URL.revokeObjectURL(url); no(new Error('이 그림은 읽지 못합니다 — JPG·PNG 파일로 넣어 주세요.')); };
      im.src=url;
    });
  }
  function send(cd, n, d){
    return post('/prod/photoSave.do', { prodCd:cd, sortNo:n, fileNm:d.fileNm||'', w:d.w, h:d.h, img:d.img, thumb:d.thumb })
      .then(function(j){ put(cd, j.photos); paint(cd); return j; });
  }
  function free(){ var m=slots(); return !m[1] ? 1 : ((MAXN>1 && !m[2]) ? 2 : 0); }
  /* 사진 한 장을 n 번 칸에 (n 이 0 이면 빈 칸 · 없으면 알림) */
  function take(file, n){
    if(_state!=='ok'){ tst(_state==='notable'?'사진 표가 아직 없습니다.':'사진 정보를 아직 못 읽었습니다.','warn'); return Promise.resolve(); }
    if(!n) n=free();
    if(!n){ tst((MAXN>1 ? '사진이 두 장 다 찼습니다' : '사진이 이미 있습니다')+' — 바꿀 사진의 [바꾸기]를 누르거나 그 칸에 끌어다 놓으세요.','warn'); return Promise.resolve(); }
    if(n===2 && !slots()[1]) n=1;                       // 대표가 비어 있으면 대표부터
    if(_busy[n]) return Promise.resolve();
    var gen=_gen, cd=_cur;
    _busy[n]=1; render();
    var done=function(){ if(gen===_gen){ delete _busy[n]; render(); } };
    return shrink(file).then(function(d){
      d.fileNm=(file && file.name) ? String(file.name).slice(0,200) : '';
      if(cd==null){ if(gen===_gen) _pend[n]=d; done(); return; }
      return send(cd, n, d).then(function(){ done(); tst('📷 '+NM[n]+' 사진 저장 — '+cd,'ok'); });
    }).catch(function(e){ done(); tst((e&&e.message)||'사진을 넣지 못했습니다.','err'); });
  }
  function takeMany(files, n){
    var imgs=[]; for(var i=0;i<files.length;i++){ if(!files[i].type || files[i].type.indexOf('image/')===0) imgs.push(files[i]); }
    if(!imgs.length){ tst('그림 파일이 아닙니다.','warn'); return; }
    if(imgs.length>MAXN) tst(MAXN>1 ? '사진은 상품코드마다 2장까지입니다 — 앞의 2장만 넣습니다.' : '사진은 한 장만 넣습니다 — 첫 장만 넣습니다.','warn');
    take(imgs[0], n).then(function(){ if(MAXN>1 && imgs[1]) take(imgs[1], 0); });
  }
  function del(n){
    var m=slots(); if(!m[n]) return;
    if(_cur==null){ delete _pend[n]; if(n===1 && _pend[2]){ _pend[1]=_pend[2]; delete _pend[2]; } render(); return; }
    var cd=_cur, go=function(){
      post('/prod/photoDel.do', { prodCd:cd, sortNo:n }).then(function(j){ put(cd, j.photos); paint(cd); render(); tst('🗑️ '+NM[n]+' 사진 삭제 — '+cd,'ok'); })
        .catch(function(e){ tst((e&&e.message)||'지우지 못했습니다.','err'); });
    };
    var msg='['+h(cd)+'] <b>'+NM[n]+' 사진</b>을 지울까요?<br><span style="font-size:13px;color:#5b6b7a">지운 사진은 되살릴 수 없습니다'+((n===1&&m[2])?' · 추가 사진이 대표로 올라옵니다':'')+'.</span>';
    if(W.confirmBox) W.confirmBox(msg, go, '지우기', '🗑️'); else if(W.confirm(NM[n]+' 사진을 지울까요?')) go();
  }
  /* 새 상품이 저장된 뒤 — 추가 창에서 골라 둔 사진을 올린다 */
  W.ppFlush=function(cd){
    var p=_pend, ns=[1,2].filter(function(n){ return !!p[n]; }); _pend={};
    if(!ns.length || cd==null || cd==='') return;
    cd=String(cd);
    var i=0, one=function(){ if(i>=ns.length) return Promise.resolve(); var n=ns[i++]; return send(cd, n, p[n]).then(one); };
    one().then(function(){ tst('📷 사진 '+ns.length+'장 저장 — '+cd,'ok'); })
         .catch(function(e){ tst('상품은 저장됐지만 사진은 올리지 못했습니다 — 수정 창에서 다시 넣어 주세요. ('+((e&&e.message)||'')+')','err'); });
  };

  /* ── 크게 보기 ── */
  var _v=null;   // { m:{1,2}, n, tit }
  function prodNm(cd){ var l=W.LIST||[]; for(var i=0;i<l.length;i++){ if(String(l[i].prodCd)===String(cd)) return l[i].prodNm||''; } return ''; }
  function view(m, n, tit){
    if(!m) return; if(!m[n]) n=m[1]?1:2; if(!m[n]) return;
    var v=D.getElementById('ppView');
    if(!v){
      v=D.createElement('div'); v.id='ppView';
      v.innerHTML='<div class="ppvh"><span id="ppvT"></span><button type="button" class="ppvx" title="닫기 (Esc)">&times;</button></div>'
                 +'<div class="ppvb"><img id="ppvI" alt=""></div><div class="ppvn" id="ppvN"></div>';
      D.body.appendChild(v);
      v.addEventListener('click', function(e){
        var t=e.target;
        if(t.getAttribute && t.getAttribute('data-n')){ view(_v.m, Number(t.getAttribute('data-n')), _v.tit); return; }
        if(t.id==='ppvI') return;
        viewClose();
      });
    }
    _v={ m:m, n:n, tit:tit };
    var ph=m[n];
    D.getElementById('ppvT').textContent=tit+' — '+NM[n]+' 사진'+((ph.w&&ph.h)?'  ('+ph.w+'×'+ph.h+')':'');
    D.getElementById('ppvI').src=src(ph,false);
    D.getElementById('ppvN').innerHTML=(m[1]&&m[2]) ? [1,2].map(function(k){ return '<button type="button" data-n="'+k+'"'+(k===n?' class="on"':'')+'>'+NM[k]+'</button>'; }).join('') : '';
    v.style.display='flex';
  }
  function viewClose(){ var v=D.getElementById('ppView'); if(v) v.style.display='none'; _v=null; }
  function viewOpen(){ return !!_v; }

  /* ── 이벤트 ── */
  D.addEventListener('click', function(e){
    var t=e.target; if(!t || !t.closest) return;
    if(t.classList && t.classList.contains('ppt')){           // 목록의 작은 그림
      var cd=t.getAttribute('data-cd'), m=_map[String(cd)];
      hov(null); if(m) view(m, m[1]?1:2, '['+cd+'] '+prodNm(cd));
      return;
    }
    var a=t.closest('#ppBox [data-act]'); if(!a) return;
    var act=a.getAttribute('data-act'), sl=a.closest('.pps'), n=sl ? Number(sl.getAttribute('data-slot')) : 0;
    if(act==='reload'){ load(); render(); }
    else if(act==='pick'){ _pickSlot=n||0; file().value=''; file().click(); }
    else if(act==='view'){ var cur=slots(); view(cur, n, (_cur!=null ? '['+_cur+'] '+prodNm(_cur) : '새 상품')); }
    else if(act==='del'){ del(n); }
  });
  function file(){
    if(!_file){
      _file=D.createElement('input'); _file.type='file'; _file.accept='image/*'; _file.style.display='none';
      _file.addEventListener('change', function(){ if(_file.files && _file.files[0]) take(_file.files[0], _pickSlot); });
      D.body.appendChild(_file);
    }
    return _file;
  }
  D.addEventListener('mouseover', function(e){ var t=e.target; if(t && t.classList && t.classList.contains('ppt')) hov(t); });
  D.addEventListener('mouseout',  function(e){ var t=e.target; if(t && t.classList && t.classList.contains('ppt')) hov(null); });
  W.addEventListener('scroll', function(){ hov(null); }, true);

  /* 끌어다 놓기 — 수정 창 안 어디에 놓아도 받는다(칸 위면 그 칸 · 아니면 빈 칸). 창 밖은 건드리지 않는다 */
  function hasFiles(e){ var ty=e.dataTransfer && e.dataTransfer.types; if(!ty) return false; for(var i=0;i<ty.length;i++){ if(ty[i]==='Files') return true; } return false; }
  function dropMark(sl){ var l=D.querySelectorAll('#ppBox .pps.drop'); for(var i=0;i<l.length;i++){ if(l[i]!==sl) l[i].classList.remove('drop'); } if(sl) sl.classList.add('drop'); }
  /* 사진 칸(#ppFld) 자체를 숨겼을 때는 끌어놓기·붙여넣기도 받지 않는다 — 안 보이는 칸에 사진이 몰래 올라가지 않게 */
  function boxOn(){ var b=D.getElementById('ppBox'); return !!(b && b.offsetParent!==null); }
  var ov=D.getElementById('ov');
  if(ov){
    ov.addEventListener('dragover', function(e){ if(!boxOn() || !hasFiles(e)) return; e.preventDefault(); e.dataTransfer.dropEffect='copy'; dropMark(e.target.closest ? e.target.closest('#ppBox .pps') : null); });
    ov.addEventListener('dragleave', function(e){ if(e.target===ov) dropMark(null); });
    ov.addEventListener('drop', function(e){
      if(!boxOn() || !hasFiles(e)) return; e.preventDefault();
      var sl=e.target.closest ? e.target.closest('#ppBox .pps') : null; dropMark(null);
      takeMany(e.dataTransfer.files, sl ? Number(sl.getAttribute('data-slot')) : 0);
    });
  }
  /* 붙여넣기 — 수정 창이 열려 있고 클립보드가 «그림만» 일 때. 글자가 같이 들어 있으면(엑셀 칸 복사 등) 글자 붙여넣기를 방해하지 않는다 */
  D.addEventListener('paste', function(e){
    if(!ovOpen() || viewOpen() || !boxOn()) return;
    var cb=e.clipboardData; if(!cb || !cb.items) return;
    var f=null, txt=false;
    for(var i=0;i<cb.items.length;i++){
      var it=cb.items[i];
      if(it.kind==='string' && it.type==='text/plain') txt=true;
      if(it.kind==='file' && it.type.indexOf('image/')===0 && !f) f=it.getAsFile();
    }
    if(!f || txt) return;
    e.preventDefault(); take(f, 0);
  });
  /* Esc — 크게 보기가 떠 있으면 그것만 닫는다(수정 창은 그대로) */
  W.addEventListener('keydown', function(e){
    if(viewOpen() && (e.key==='Escape' || e.keyCode===27)){ e.preventDefault(); e.stopImmediatePropagation(); viewClose(); }
  }, true);

  /* ── 모양 ── */
  var css=''
    /* 목록 줄 높이(26px)를 안 건드리게 — 22px 그림에 위 -2px · 아래 -1px (차지하는 높이 19px. 20px 이면 그 줄만 27px 이 된다 — 2026-12-22 실측) */
    +'img.ppt{float:left;width:22px;height:22px;box-sizing:border-box;object-fit:cover;border-radius:4px;border:1px solid #d5dde5;margin:-2px 7px -1px 0;cursor:zoom-in;background:#fff;}'
    /* ⚠#ov .fld 의 min-height:44px 때문에, 창이 화면 높이에 눌리면 이 칸의 줄이 44px 로 줄고 사진 칸이 아래 칸을 덮는다(격자 줄의 최소 = min-height) — auto 로 풀어 내용 높이를 지킨다 */
    +'#ov #ppFld{min-height:auto;}'
    +'#ppHov{position:fixed;z-index:60;display:none;padding:4px;background:#fff;border:1px solid #c5d0da;border-radius:8px;box-shadow:0 8px 24px rgba(0,0,0,.25);pointer-events:none;}'
    +'#ppHov img{display:block;max-width:240px;max-height:240px;}'
    +'#ppBox .pprow{display:flex;gap:12px;align-items:flex-start;flex-wrap:wrap;}'
    +'#ppBox .pps{width:100px;flex:0 0 auto;}'
    +'#ppBox .ppi{width:100px;height:100px;box-sizing:border-box;border:1.5px dashed #b9c9d6;border-radius:10px;background:#f7fafc;display:flex;align-items:center;justify-content:center;cursor:pointer;overflow:hidden;}'
    +'#ppBox .ppi:hover{border-color:#137a6c;}'
    +'#ppBox .pps.has .ppi{border-style:solid;border-color:#cfd9e2;background:#fff;cursor:zoom-in;}'
    +'#ppBox .pps.drop .ppi{border-color:#137a6c;border-style:solid;background:#e8f5f2;}'
    +'#ppBox .ppi img{max-width:100%;max-height:100%;display:block;}'
    +'#ppBox .ppe{text-align:center;color:#7b8a98;font-size:12.5px;line-height:1.5;}'
    +'#ppBox .ppw{color:#137a6c;font-size:12.5px;font-weight:700;}'
    +'#ppBox .ppb{display:flex;gap:8px;align-items:center;margin-top:4px;font-size:12px;min-height:18px;}'
    +'#ppBox .ppb b{color:#37475a;font-weight:700;margin-right:auto;}'
    +'#ppBox a{color:#1b6fb5;cursor:pointer;text-decoration:underline;}'
    +'#ppBox a.d{color:#b23b3b;}'
    +'#ppBox .pph{flex:1 1 240px;min-width:200px;font-size:12.5px;color:#5a6b7a;line-height:1.75;align-self:center;}'
    +'#ppBox .ppmsg{font-size:12.5px;color:#5a6b7a;line-height:1.7;padding:6px 0;}'
    +'#ppView{position:fixed;inset:0;z-index:2000;display:none;flex-direction:column;background:rgba(10,16,22,.86);}'
    +'#ppView .ppvh{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:10px 16px;color:#fff;font-size:14.5px;}'
    +'#ppView .ppvx{background:none;border:none;color:#fff;font-size:28px;line-height:1;cursor:pointer;}'
    +'#ppView .ppvb{flex:1 1 auto;min-height:0;display:flex;align-items:center;justify-content:center;padding:0 16px;}'
    +'#ppView .ppvb img{max-width:100%;max-height:100%;background:#fff;border-radius:6px;box-shadow:0 10px 40px rgba(0,0,0,.5);}'
    +'#ppView .ppvn{display:flex;justify-content:center;gap:8px;padding:12px;min-height:20px;}'
    +'#ppView .ppvn button{border:1px solid rgba(255,255,255,.5);background:transparent;color:#fff;border-radius:16px;padding:5px 16px;font-size:13px;cursor:pointer;}'
    +'#ppView .ppvn button.on{background:#fff;color:#10161d;font-weight:700;}';
  var st=D.createElement('style'); st.textContent=css; D.head.appendChild(st);

  render(); load();
})();
