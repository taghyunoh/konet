/* =====================================================================================================
   prod-photo.js — 상품코드등록 ▸ 상품 사진   (2026-12-22 신설)

   사용자 요청 : 「konet 상품코드에 상품사진을 넣고 싶어하는데」 → 「코드당 최대 2장인데 사용자는 한 장 이야기함」 → 「이대로 만들어줘」

   ■ 하는 일
     ① 수정 창(#ov)의 「상품 사진」 칸(#ppBox) — 대표 · 추가 두 칸. 칸 누르기(파일 고르기) · 끌어다 놓기 · Ctrl+V 붙여넣기.
        수정 창에서는 «넣는 즉시» 저장된다([저장]과 무관). 추가·복사등록 창에서는 들고 있다가 상품이 저장되면 같이 올린다(ppFlush).
     ② 목록 상품명 앞의 작은 그림(대표 사진) — 마우스를 올리면 조금 크게, 누르면 크게 보기.
     ③ 크게 보기 — 두 장이면 아래 단추로 바꿔 본다. 확대·축소 = 아래 [－][%][＋][화면 맞춤] · 마우스 휠 · + − 0 키. 닫기 = [닫기] · ✕ · Esc · 바깥 누르기.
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
    /* W.ppReadyP — 사진 정보를 다 읽었을 때(성공·실패 둘 다) 풀린다. 상품코드 화면이 처음 그릴 때 기다린다 (2026-12-23 「초기 화면 3단계로 새로 그려짐」) */
    return (W.ppReadyP = post('/prod/photoList.do', {}).then(function(j){
      var by={}; (j.data||[]).forEach(function(r){ var k=String(r.prodCd); (by[k]=by[k]||[]).push(r); });
      _map={}; Object.keys(by).forEach(function(k){ put(k, by[k]); });
      _state='ok'; paint(); render();
      /* 「사진 있는 것만」이 체크된 채로 사진 정보가 뒤늦게 왔으면 한 번 더 거른다 (2026-12-22) */
      var f=D.getElementById('fPh'); if(f && f.checked && typeof W.pcFilter==='function') W.pcFilter();
    }).catch(function(e){ if(_state!=='notable'){ _state='err'; _errMsg=e.message||''; } render(); }));
  }

  /* ── 목록의 작은 그림 ── */
  /* ★[2026-12-22 사용자 「작은 그림 빼줘」] 상품명 앞 작은 그림(img.ppt · 마우스 올리면 미리보기)은 뺐다 — 「사진」 칸의 [사진] 단추와 하는 일이 겹쳤다.
     목록에서 사진은 [사진] 단추로만 본다. ppCell 은 이름만 남겨 빈 글을 준다(옛 화면이 불러도 죽지 않게). */
  W.ppCell=function(){ return ''; };
  /* 사진 정보 다시 읽기 (2026-12-23 사용자 「다른 쪽에서 사진 올려서 조회했는데 안 보여 다시 로그인해야 보임」) — 종전엔 화면을 처음 열 때 한 번만 읽었다.
     상품코드 화면의 [↻ 조회]·다시 보일 때(pcLoad)가 부른다. 읽는 중이면 그 약속을 그대로 돌려준다 */
  W.ppReload=function(){ if(_state==='load' && W.ppReadyP) return W.ppReadyP; return load(); };
  /* 목록의 「사진」 칸 (2026-12-22 사용자 「사진 그리드 추가하고 사진있으면 버튼(텍스트 사진) 추가 이미지 볼수있게」) — 사진이 있는 상품에만 [사진] 단추 */
  /* ★[2026-12-22 사용자 캡처 「여기에서 보기 저장 기능 같이」] 칸에 [보기] · [저장] 을 같이 둔다 — 수정 창을 열지 않고 줄에서 바로 사진을 넣는다.
       [보기] = 사진이 있을 때만 · [저장] = 늘(파일을 고르면 줄여서 대표 사진으로 저장 · 이미 있으면 바꿀지 먼저 묻는다). 사진 정보를 읽기 전(_state)에는 비워 둔다. */
  var _rowBusy={}, _pickCd=null;   // 줄에서 올리는 중인 상품코드 · 파일 고르기 창을 연 줄(null = 수정 창의 칸)
  W.ppBtn=function(cd){
    if(_state!=='ok') return '';
    cd=String(cd);
    if(_rowBusy[cd]) return '<span class="ppw2">올리는 중…</span>';
    var has=!!_map[cd];
    /* ★[2026-12-23 사용자 「보기에 이미지 보여지게」] [보기] 단추 = 작은 사진(썸네일) — 누르면 크게, 마우스를 대면 미리보기(종전과 같음). 그림은 pointer-events:none 이라 누름은 단추가 받는다 */
    var ph=has ? (_map[cd][1] || _map[cd][2]) : null;
    return (has ? '<button type="button" class="ppbtn ppth" draggable="true" data-cd="'+h(cd)+'" title="누르면 크게 봅니다 · 다른 상품의 사진 칸으로 끌면 그 상품에 복사됩니다"><img alt="보기" src="'+h(src(ph, true))+'"></button>' : '')
         + '<button type="button" class="ppsv" data-cd="'+h(cd)+'" title="'+(has ? '새 사진으로 바꿉니다 — 파일을 고르면 저장됩니다' : '사진 파일을 고르면 이 상품의 사진으로 저장됩니다')+'">'+(has ? '변경' : '저장')+'</button>';   /* 사진이 있으면 「변경」 (2026-12-23 「보기 있으면 변경」) */
    /* ★[2026-12-22 「삭제기능」 → 곧바로 「삭제는 제거」] 줄의 [삭제] 단추는 넣었다가 뺐다. 사진 지우기는 수정 창의 「지우기」 + [변경] 확인창 오른쪽 위 [🗑 삭제](2026-12-25 사용자 요청, rowDel). 줄에 [삭제] 를 다시 권하지 말 것 */
  };
  /* 줄의 [저장] — 고른 파일을 그 상품의 대표 사진(1번 칸)으로 */
  function rowSave(cd, f){
    cd=String(cd); if(_rowBusy[cd]) return;
    if(f.type && f.type.indexOf('image/')!==0){ tst('그림 파일이 아닙니다.','warn'); return; }
    _rowBusy[cd]=1; paint(cd);
    var done=function(){ delete _rowBusy[cd]; paint(cd); if(_cur===cd) render(); };
    shrink(f).then(function(d){ d.fileNm=String(f.name||'').slice(0,200); return send(cd, 1, d); })
      .then(function(){ done(); }, function(e){   /* ★[2026-12-22 「저장 후 메세지도 제거」] 저장된 뒤의 알림은 띄우지 않는다(줄에 [보기] 가 생기는 것으로 충분) — 실패 알림만 */ done(); tst((e&&e.message)||'사진을 넣지 못했습니다.','err'); });
  }
  function rowPick(cd){
    cd=String(cd);
    if(_state!=='ok'){ tst(_state==='notable'?'사진 표가 아직 없습니다.':'사진 정보를 아직 못 읽었습니다.','warn'); return; }
    var go=function(){ _pickCd=cd; file().value=''; file().click(); };
    if(!(_map[cd] && _map[cd][1])){ go(); return; }
    var msg='['+h(cd)+'] '+h(prodNm(cd))+'<br>이미 사진이 있습니다 — <b>새 사진으로 바꿀까요?</b><br><span style="font-size:13px;color:#5b6b7a">바꾸면 지금 사진은 되살릴 수 없습니다.</span>';
    /* ★[2026-12-25 사용자 「변경시 삭제 버튼추가 상단 우측에」] 이 확인창 왼쪽 위에 [🗑 삭제](같은 날 「삭제 좌측으로」) — 줄에는 여전히 [삭제] 단추를 두지 않는다(2026-12-22).
         단추는 «글 칸 안»에 넣는다 — 확인창(ui-message)은 한 벌을 돌려쓰므로, 글이 바뀌면 단추도 함께 사라져 다른 확인창에 남지 않는다. 누르면 삭제 여부를 한 번 묻고 지운다. */
    msg+='<button type="button" id="ppCfmDel" title="이 상품의 사진을 삭제합니다 — 삭제 여부를 한 번 묻습니다" style="position:absolute;top:10px;left:10px;height:29px;padding:0 10px;border:1px solid #e3b6b6;border-radius:8px;background:#fff;color:#c0392b;font-size:12.5px;font-weight:700;cursor:pointer;white-space:nowrap">🗑 삭제</button>';
    if(W.confirmBox){ W.confirmBox(msg, go, '바꾸기', '📷');
      /* ★[2026-12-25 사용자 「취소 버튼 닫기로」] 이 창에서만 [취소] → [닫기]. 확인창은 한 벌을 돌려쓰므로 창이 닫히면(=다음 확인창 전에) 글자를 [취소]로 되돌린다 */
      var cb=D.getElementById('confirmCancel'), bd=D.getElementById('confirmBackdrop');
      if(cb && bd && W.MutationObserver){ cb.textContent='닫기';
        var mo=new MutationObserver(function(){ if(bd.style.display==='none' || !D.getElementById('ppCfmDel')){ cb.textContent='취소'; mo.disconnect(); } });
        mo.observe(bd, { attributes:true, attributeFilter:['style'] }); mo.observe(D.getElementById('confirmMsg'), { childList:true }); }
      var db=D.getElementById('ppCfmDel');
      if(db){ if(db.parentNode && db.parentNode.parentNode) db.parentNode.parentNode.style.position='relative';
        db.onclick=function(ev){ ev.stopPropagation(); var c=D.getElementById('confirmCancel'); if(c) c.click(); rowDel(cd); }; } }   /* 이 창을 닫고 삭제 여부를 묻는다 */
    else if(W.confirm('이미 사진이 있습니다. 새 사진으로 바꿀까요?')) go();
  }
  /* 줄의 사진 지우기 — [변경] 확인창의 [🗑 삭제] 에서만 온다. 대표(1번) 칸을 지운다(추가 사진이 있으면 서버가 대표로 올린다 — 수정 창의 「지우기」와 같은 길 /prod/photoDel.do) */
  function rowDel(cd){
    cd=String(cd); if(!(_map[cd] && _map[cd][1])) return;
    var go=function(){
      post('/prod/photoDel.do', { prodCd:cd, sortNo:1 }).then(function(j){ put(cd, j.photos); paint(cd); if(_cur===cd) render(); })
        .catch(function(e){ tst((e&&e.message)||'지우지 못했습니다.','err'); });
    };
    /* ★[2026-12-25 사용자 「삭제 여부 메세지 없음」] 삭제 여부를 한 번 묻고, [삭제] 를 누르면 바로 지운다(지운 뒤 알림 없음). 같은 날 잠깐 «묻지 않고 바로»로 바꿨다가 되돌렸다 — 묻는 창을 빼지 말 것 */
    W.confirmBox('['+h(cd)+'] '+h(prodNm(cd))+'<br><b>사진을 삭제할까요?</b><br><span style="font-size:13px;color:#5b6b7a">삭제한 사진은 되살릴 수 없습니다.</span>', go, '삭제', '🗑️');
  }
  /* 목록 조건 「사진 있는 것만」 (2026-12-22 사용자 「체크로 사진등록내용 검색되게」) — prodcd.jsp 의 pcFilter 가 부른다 */
  W.ppHas=function(cd){ return !!_map[String(cd)]; };
  function paint(cd){
    var tb=D.getElementById('tb'); if(!tb) return;
    var by=W._byseq||{}, trs=tb.querySelectorAll('tr[data-seq]');
    for(var i=0;i<trs.length;i++){
      var o=by[trs[i].getAttribute('data-seq')]; if(!o) continue;
      if(cd!=null && String(o.prodCd)!==String(cd)) continue;
      var pc=trs[i].querySelector('td.ppc'); if(pc) pc.innerHTML=W.ppBtn(o.prodCd);
    }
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
      return send(cd, n, d).then(function(){ done(); });   // 저장 알림 없음(「저장 후 메세지도 제거」) — 칸에 사진이 보인다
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
      post('/prod/photoDel.do', { prodCd:cd, sortNo:n }).then(function(j){ put(cd, j.photos); paint(cd); render(); })   /* ★[2026-12-22 「지우기 삭제 후 메세지 제거」] 지운 뒤의 알림은 띄우지 않는다 — 칸이 비는 것으로 충분. 실패 알림은 남긴다 */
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
    one().then(function(){ })   // 저장 알림 없음(「저장 후 메세지도 제거」)
         .catch(function(e){ tst('상품은 저장됐지만 사진은 올리지 못했습니다 — 수정 창에서 다시 넣어 주세요. ('+((e&&e.message)||'')+')','err'); });
  };

  /* ── 크게 보기 ──
     ★[2026-12-22 사용자 캡처 「확대 축소기능」 · 「닫기 기능도 추가」] 아래 단추 줄 = [－][100%][＋][화면 맞춤] · [닫기].
       · 처음에는 원래 크기(화면보다 크면 화면에 맞게 줄임). 마우스 휠 = 확대·축소(가리킨 자리 기준) · 그림을 끌면 옮겨 본다 · 두 번 누르면 화면 맞춤 ↔ 100%.
       · 키 : + − 0(100%) · Esc(닫기). 배율은 사진의 실제 점 기준(100% = 저장된 크기). */
  var _v=null;   // { m:{1,2}, n, tit }
  var _wb=100, _wt=0;                             // 휠 — 받을 수 있는 양(한 칸 = 100) · 마지막으로 받은 때
  var _z=1, _zw=0, _zh=0, _drag=null, _moved=0;   // 배율 · 그림의 원래 크기 · 끌어 옮기기 · 끌기를 마친 때
  function prodNm(cd){ var l=W.LIST||[]; for(var i=0;i<l.length;i++){ if(String(l[i].prodCd)===String(cd)) return l[i].prodNm||''; } return ''; }
  function vB(){ return D.getElementById('ppvB'); }
  function vI(){ return D.getElementById('ppvI'); }
  /* 화면에 맞는 배율 — up 이면 작은 그림도 키워서 꽉 채운다 */
  function zFit(up){
    var b=vB(), s=Math.min(Math.max(50,b.clientWidth-32)/_zw, Math.max(50,b.clientHeight-10)/_zh);
    return up ? s : Math.min(1, s);
  }
  /* 배율 바꾸기 — (cx,cy) 화면 자리가 가리키던 그림 위의 점이 그대로 그 자리에 있게 스크롤을 맞춘다 */
  function zSet(z, cx, cy){
    if(!_zw) return;
    z=Math.max(0.1, Math.min(8, z));
    var b=vB(), im=vI(), r0=im.getBoundingClientRect();
    if(cx==null){ var rb=b.getBoundingClientRect(); cx=rb.left+rb.width/2; cy=rb.top+rb.height/2; }
    var px=r0.width ? Math.max(0, Math.min(1, (cx-r0.left)/r0.width)) : 0.5, py=r0.height ? Math.max(0, Math.min(1, (cy-r0.top)/r0.height)) : 0.5;
    _z=z; im.style.width=Math.round(_zw*z)+'px'; im.style.height=Math.round(_zh*z)+'px';
    var r1=im.getBoundingClientRect();
    b.scrollLeft+=(r1.left+px*r1.width)-cx; b.scrollTop+=(r1.top+py*r1.height)-cy;
    var l=D.getElementById('ppvZ'); if(l) l.textContent=Math.round(z*100)+'%';
  }
  function vReady(){
    var im=vI(); if(!im || !im.naturalWidth) return;
    _zw=im.naturalWidth; _zh=im.naturalHeight;
    im.style.visibility=''; vB().scrollLeft=0; vB().scrollTop=0;
    zSet(zFit(false));
  }
  function view(m, n, tit){
    if(!m) return; if(!m[n]) n=m[1]?1:2; if(!m[n]) return;
    var v=D.getElementById('ppView');
    if(!v){
      v=D.createElement('div'); v.id='ppView';
      /* ★[2026-12-23 사용자 「상품코드등록도 사진함처럼 제어기능 및 버튼 위치」] 단추를 아래 줄 → **위 제목 줄 오른쪽**으로(사진함과 같은 자리·모양) — [대표/추가] [－ % ＋ 맞춤] [✕ 닫기 (Esc)], 아래는 안내 한 줄 */
      v.innerHTML='<div class="ppvh"><span id="ppvT"></span><span class="ppvn" id="ppvN"></span>'
                 +'<span class="ppvz"><button type="button" data-z="out" title="축소 — 마우스 휠 · － 키">－</button>'
                 +'<button type="button" data-z="one" id="ppvZ" class="pct" title="원래 크기(100%)로 — 0 키">100%</button>'
                 +'<button type="button" data-z="in" title="확대 — 마우스 휠 · ＋ 키">＋</button>'
                 +'<button type="button" data-z="fit" title="화면에 꽉 차게 — 그림을 두 번 눌러도 됩니다">맞춤</button></span>'
                 +'<button type="button" class="ppvc" data-z="close" title="닫기 (Esc)">✕ 닫기 (Esc)</button></div>'
                 +'<div class="ppvb" id="ppvB"><img id="ppvI" alt="" draggable="false"></div>'
                 +'<div class="ppvf">휠·＋−로 확대·축소 (가리킨 자리 기준) · 끌어서 옮기기 · 두 번 누르면 맞춤 ↔ 100% · Esc 닫기</div>';
      D.body.appendChild(v);
      v.addEventListener('click', function(e){
        var t=e.target, z=t.getAttribute ? t.getAttribute('data-z') : null;
        if(t.getAttribute && t.getAttribute('data-n')){ view(_v.m, Number(t.getAttribute('data-n')), _v.tit); return; }
        if(z==='close'){ viewClose(); return; }
        if(z==='in'){ zSet(_z*1.25); return; }
        if(z==='out'){ zSet(_z/1.25); return; }
        if(z==='one'){ zSet(1); return; }
        if(z==='fit'){ zSet(zFit(true)); return; }
        if(t.id==='ppvI' || (t.closest && (t.closest('.ppvf') || t.closest('.ppvh')))) return;   // 그림 · 위 단추 줄 · 아래 안내 줄의 빈 곳
        if(Date.now()-_moved<300) return;                                 // 그림을 끌다 바깥에서 놓은 직후
        viewClose();
      });
      /* ★[2026-12-22 사용자 「마우스로 조정는 최소 최대만 됨」] 휠 «한 번» 에 이벤트가 수십 개 오는 마우스(부드러운 스크롤)가 있다 — 이벤트마다 15% 씩 곱했더니 한 칸에 끝까지 갔다.
           ⇒ ①굴린 양(deltaY)에 비례해 바꾼다(보통 한 칸 = 100 = 약 16%) ②한꺼번에 몰려와도 0.05초에 한 칸 분량까지만 받는다(_wb). */
      vB().addEventListener('wheel', function(e){
        if(!_zw) return; e.preventDefault();
        var d=e.deltaY*(e.deltaMode===1 ? 33 : (e.deltaMode===2 ? 100 : 1)); if(!d) return;
        var now=Date.now(); _wb=Math.min(100, _wb+(now-_wt)*2); _wt=now;
        var use=Math.min(Math.abs(d), _wb); if(use<=0) return; _wb-=use;
        zSet(_z*Math.exp((d<0 ? 1 : -1)*use*0.0015), e.clientX, e.clientY);
      }, { passive:false });
      vI().addEventListener('load', vReady);
      vI().addEventListener('dblclick', function(e){ var f=zFit(true); zSet(Math.abs(_z-f)<0.01 ? 1 : f, e.clientX, e.clientY); });
      vI().addEventListener('mousedown', function(e){
        if(e.button!==0) return; e.preventDefault();
        _drag={ x:e.clientX, y:e.clientY, l:vB().scrollLeft, t:vB().scrollTop, mv:false }; vI().classList.add('grab');
      });
      W.addEventListener('mousemove', function(e){
        if(!_drag) return;
        var dx=e.clientX-_drag.x, dy=e.clientY-_drag.y; if(Math.abs(dx)+Math.abs(dy)>3) _drag.mv=true;
        vB().scrollLeft=_drag.l-dx; vB().scrollTop=_drag.t-dy;
      });
      W.addEventListener('mouseup', function(){ if(!_drag) return; if(_drag.mv) _moved=Date.now(); _drag=null; vI().classList.remove('grab'); });
    }
    _v={ m:m, n:n, tit:tit };
    var ph=m[n];
    D.getElementById('ppvT').textContent=tit+' — '+NM[n]+' 사진'+((ph.w&&ph.h)?'  ('+ph.w+'×'+ph.h+')':'');
    D.getElementById('ppvN').innerHTML=(m[1]&&m[2]) ? [1,2].map(function(k){ return '<button type="button" data-n="'+k+'"'+(k===n?' class="on"':'')+'>'+NM[k]+'</button>'; }).join('') : '';
    v.style.display='flex';
    var im=vI(), u=src(ph,false);
    _zw=0; _zh=0; im.style.visibility='hidden'; im.style.width=''; im.style.height='';
    if(im.getAttribute('src')===u && im.complete) vReady(); else im.src=u;   // 같은 사진을 다시 열면 load 가 안 올 수 있다
  }
  function viewClose(){ var v=D.getElementById('ppView'); if(v) v.style.display='none'; _v=null; _drag=null; }
  function viewOpen(){ return !!_v; }

  /* ★[2026-12-22 사용자 「일괄저장은제거」] 여러 장 한꺼번에 올리기([📷 사진 일괄] · ppBulk · 창 #ppBk)는 같은 날 넣었다가 뺐다 — 사진은 수정 창에서 한 장씩 넣는다. 다시 권하지 말 것 */

  /* ── 목록 [보기] 에 마우스를 대면 미리보기 ──
     ★[2026-12-22 사용자 「보기 마우스 대면 보이기」] 누르지 않아도 사진이 뜬다. 누르면 전처럼 크게 보기(확대·축소).
       단추 왼쪽에 띄우고(칸이 화면 오른쪽 끝이라), 자리가 없으면 오른쪽. 마우스를 떼거나 · 누르거나 · 목록을 굴리면 사라진다. pointer-events 없음 — 단추를 가리지 않는다. */
  var _hv=null, _hvCd=null, _hvBtn=null;
  /* ★[같은 날 이어서 「잠깐 머물러야 뜨게 바꿔줘」] 지나가기만 해도 큰 사진이 화면을 덮었다 ⇒ 단추 위에 HOV_MS(0.4초) 머물러야 뜬다. 그 전에 떼면 안 뜬다. */
  var HOV_MS=400, _hvT=null;
  function hovHide(){ if(_hvT){ clearTimeout(_hvT); _hvT=null; } if(_hv) _hv.style.display='none'; }
  function hovWait(b){ if(_hvT) clearTimeout(_hvT); _hvT=setTimeout(function(){ _hvT=null; if(D.body.contains(b)) hovShow(b); }, HOV_MS); }
  /* ★[같은 날 이어서 「아니면 사진과 같이 보기로 원사진크기로 보이게」] 작은 그림(280px)이 아니라 **원래 사진 크기**(저장된 크기 · 긴 변 최대 1000px)로 띄운다.
       화면에 다 안 들어갈 때만 들어가게 줄인다(크게 보기의 처음 배율과 같은 생각). 크기는 목록이 준 w·h 로 먼저 잡고, 없으면 그림이 온 뒤에 잡는다. */
  function hovPlace(b, w, hh){
    if(!_hv || !w || !hh) return;
    var r=b.getBoundingClientRect(), vw=D.documentElement.clientWidth, vh=D.documentElement.clientHeight, pad=12;   // pad = 상자 테두리+안쪽 여백
    var left=r.left-8-4-pad, right=vw-r.right-8-4-pad, onLeft=left>=right, room=Math.max(60, onLeft?left:right);
    var k=Math.min(1, room/w, (vh-8-pad)/hh), iw=Math.max(1, Math.round(w*k)), ih=Math.max(1, Math.round(hh*k));
    var im=_hv.firstChild; im.style.width=iw+'px'; im.style.height=ih+'px';
    var bw=iw+pad, bh=ih+pad;
    var x=onLeft ? r.left-8-bw : r.right+8;
    var y=Math.max(4, Math.min(vh-bh-4, r.top+r.height/2-bh/2));
    _hv.style.left=Math.round(Math.max(4, x))+'px'; _hv.style.top=Math.round(y)+'px';
  }
  function hovShow(b){
    var cd=String(b.getAttribute('data-cd')), m=_map[cd], ph=m && (m[1]||m[2]); if(!ph) return;
    if(!_hv){
      _hv=D.createElement('div'); _hv.id='ppHov'; _hv.innerHTML='<img alt="">'; D.body.appendChild(_hv);
      _hv.firstChild.addEventListener('load', function(){ if(_hv.style.display!=='none' && _hvBtn) hovPlace(_hvBtn, this.naturalWidth, this.naturalHeight); });
    }
    var u=src(ph, false), im=_hv.firstChild;
    if(_hvCd!==cd+'|'+u){ im.removeAttribute('src'); im.src=u; _hvCd=cd+'|'+u; }
    _hvBtn=b; _hv.style.display='block';
    hovPlace(b, +ph.w || im.naturalWidth || 300, +ph.h || im.naturalHeight || 300);
  }
  function isView(t){ return (t && t.closest) ? t.closest('button.ppbtn') : null; }   /* 단추 안 썸네일을 가리켜도 단추로 (2026-12-23) */
  /* ★[2026-12-23 사용자 「마우스 대면 이미지 팁은 제거」] 썸네일로 바뀌어 미리보기 팁이 겹친다 — 대도 안 뜬다(누르면 크게 보기만). hovWait 는 남겨 둠 */
  // D.addEventListener('mouseover', function(e){ var b=isView(e.target); if(b) hovWait(b); });
  D.addEventListener('mouseout',  function(e){ var b=isView(e.target); if(b && !(e.relatedTarget && b.contains(e.relatedTarget))) hovHide(); });
  D.addEventListener('scroll', hovHide, true);
  D.addEventListener('mousedown', hovHide, true);

  /* ── 이벤트 ── */
  D.addEventListener('click', function(e){
    var t=e.target; if(!t || !t.closest) return;
    if(t.classList && t.classList.contains('ppsv')){ rowPick(t.getAttribute('data-cd')); return; }   // 목록 「사진」 칸의 [저장]
    var vb=t.closest('button.ppbtn');
    if(vb){   // 목록 「사진」 칸의 [보기](썸네일)
      var cd=vb.getAttribute('data-cd'), m=_map[String(cd)];
      if(m) view(m, m[1]?1:2, '['+cd+'] '+prodNm(cd));
      return;
    }
    var a=t.closest('#ppBox [data-act]'); if(!a) return;
    var act=a.getAttribute('data-act'), sl=a.closest('.pps'), n=sl ? Number(sl.getAttribute('data-slot')) : 0;
    if(act==='reload'){ load(); render(); }
    else if(act==='pick'){ _pickCd=null; _pickSlot=n||0; file().value=''; file().click(); }
    else if(act==='view'){ var cur=slots(); view(cur, n, (_cur!=null ? '['+_cur+'] '+prodNm(_cur) : '새 상품')); }
    else if(act==='del'){ del(n); }
  });
  function file(){
    if(!_file){
      _file=D.createElement('input'); _file.type='file'; _file.accept='image/*'; _file.style.display='none';
      _file.addEventListener('change', function(){
        var f=_file.files && _file.files[0], cd=_pickCd; _pickCd=null; if(!f) return;
        if(cd!=null) rowSave(cd, f); else take(f, _pickSlot);      // 줄의 [저장] · 수정 창의 칸
      });
      D.body.appendChild(_file);
    }
    return _file;
  }

  /* ── 끌어다 놓기 ──
     수정 창 = 창 안 어디에 놓아도 받는다(칸 위면 그 칸 · 아니면 빈 칸). 목록 = 「사진」 칸(td.ppc)에 놓으면 그 줄 상품의 대표 사진으로.
     끌어온 것은 두 가지로 받는다(dragKind) :
         pp   = 목록의 사진(썸네일)을 다른 줄의 사진 칸으로 → **그 상품에 복사**(rowCopy — 서버에 든 그림을 그대로 받아 다시 올린다 · 화질 그대로)
                ★[2026-12-24 사용자 캡처 「선택이미지를 여기에서 다른코드로 복사가능」]
         file = 그림 파일(탐색기 · 압축 폴더 안 · 다른 브라우저 창의 그림) → 줄여서 저장(종전)
     ⚠[2026-12-24 사용자 「파일이 이미지아니고 드그레그해서 안에 이미지처리는 취소」] 파일이 아닌 «문서 안의 그림»(끌려온 글 text/html 의 img 주소 · text/uri-list)을
       받아 저장하던 것(ref)은 **뺐다** — 다시 넣지 말 것. 그림 «파일»만 받는다.
     ⚠이 화면 안에서 시작한 끌기(_own=1 — 글자 선택 · 수정 창의 사진)는 받지 않는다. 썸네일 끌기만 _own=2 */
  function hasType(e, t){ var ty=e.dataTransfer && e.dataTransfer.types; if(!ty) return false; for(var i=0;i<ty.length;i++){ if(ty[i]===t) return true; } return false; }
  function hasFiles(e){ return hasType(e, 'Files'); }
  function dropMark(sl){ var l=D.querySelectorAll('#ppBox .pps.drop'); for(var i=0;i<l.length;i++){ if(l[i]!==sl) l[i].classList.remove('drop'); } if(sl) sl.classList.add('drop'); }
  /* 사진 칸(#ppFld) 자체를 숨겼을 때는 끌어놓기·붙여넣기도 받지 않는다 — 안 보이는 칸에 사진이 몰래 올라가지 않게 */
  function boxOn(){ var b=D.getElementById('ppBox'); return !!(b && b.offsetParent!==null); }

  var DT_PP='application/x-konet-prodphoto';
  var _own=0, _dragCd=null;   // 이 화면에서 시작한 끌기 : 0 = 아님(밖에서 옴) · 1 = 글자·그림 등 · 2 = 목록의 사진(썸네일) / 끌고 있는 사진의 상품코드
  function dragKind(e){
    if(hasType(e, DT_PP)) return 'pp';
    if(_own===1) return '';
    if(hasFiles(e)) return 'file';
    return '';
  }
  function firstImg(fl){ for(var i=0;fl && i<fl.length;i++){ if(!fl[i].type || fl[i].type.indexOf('image/')===0) return fl[i]; } return null; }

  var ov=D.getElementById('ov');
  if(ov){
    var ovOk=function(e){ return boxOn() && dragKind(e)==='file'; };
    ov.addEventListener('dragover', function(e){ if(!ovOk(e)) return; e.preventDefault(); e.dataTransfer.dropEffect='copy'; dropMark(e.target.closest ? e.target.closest('#ppBox .pps') : null); });
    ov.addEventListener('dragleave', function(e){ if(e.target===ov) dropMark(null); });
    ov.addEventListener('drop', function(e){
      if(!ovOk(e)) return; e.preventDefault();
      var sl=e.target.closest ? e.target.closest('#ppBox .pps') : null; dropMark(null);
      takeMany(e.dataTransfer.files, sl ? Number(sl.getAttribute('data-slot')) : 0);
    });
  }

  /* 목록 「사진」 칸에 끌어다 놓기 (2026-12-23 사용자 「저장에 드래그해서 넣으면 저장되게」) — 그 줄 상품의 대표 사진으로 저장(= 줄의 [저장]).
       이미 사진이 있으면 바꿀지 먼저 묻는다. 칸 위에 끌고 오면 칸이 파랗게 표시된다. 수정 창(ov) 안 끌어놓기는 위 규칙 그대로 */
  function rowCell(e){ var td=e.target && e.target.closest ? e.target.closest('td.ppc') : null; if(!td) return null; var b=td.querySelector('[data-cd]'); return b ? { td:td, cd:b.getAttribute('data-cd') } : null; }
  var _dropTd=null; function rowMark(td){ if(_dropTd && _dropTd!==td) _dropTd.classList.remove('ppdrop'); _dropTd=td; if(td) td.classList.add('ppdrop'); }
  function rowAsk(cd, q, go){
    if(!(_map[cd] && _map[cd][1])){ go(); return; }
    var msg='['+h(cd)+'] '+h(prodNm(cd))+'<br>이미 사진이 있습니다 — <b>'+h(q)+'</b><br><span style="font-size:13px;color:#5b6b7a">바꾸면 지금 사진은 되살릴 수 없습니다.</span>';
    if(W.confirmBox) W.confirmBox(msg, go, '바꾸기', '📷'); else if(W.confirm('이미 사진이 있습니다. '+q)) go();
  }
  function dataUrl(b){ return new Promise(function(ok, no){ var r=new FileReader(); r.onload=function(){ ok(String(r.result)); }; r.onerror=function(){ no(new Error('사진을 읽지 못했습니다.')); }; r.readAsDataURL(b); }); }
  /* 사진 복사 — from 상품의 사진(대표, 없으면 추가)을 to 상품의 대표 사진으로. 서버의 그림(본 사진 + 작은 그림)을 그대로 받아 다시 올린다(다시 줄이지 않는다) */
  function rowCopy(from, to){
    from=String(from); to=String(to);
    var m=_map[from], ph=m && (m[1]||m[2]); if(!ph || from===to || _rowBusy[to]) return;
    _rowBusy[to]=1; paint(to);
    var done=function(){ delete _rowBusy[to]; paint(to); if(_cur===to) render(); };
    var get=function(thumb){
      return fetch(src(ph, thumb), { credentials:'same-origin' })
        .then(function(r){ if(!r.ok) throw new Error('사진을 읽지 못했습니다 (HTTP '+r.status+')'); return r.blob(); })
        .then(function(b){ if(!b.size || (b.type && b.type.indexOf('image/')!==0)) throw new Error('사진을 읽지 못했습니다 — 다시 로그인한 뒤 해 보세요.'); return dataUrl(b); });
    };
    Promise.all([ get(false), get(true) ])
      .then(function(a){ return send(to, 1, { img:a[0], thumb:a[1], w:+ph.w||0, h:+ph.h||0, fileNm:'' }); })
      .then(function(){ done(); }, function(e){ done(); tst((e&&e.message)||'사진을 복사하지 못했습니다.','err'); });
  }
  D.addEventListener('dragstart', function(e){
    var b=isView(e.target);
    if(b && b.classList.contains('ppth')){
      _own=2; _dragCd=String(b.getAttribute('data-cd')); hovHide();
      try{ e.dataTransfer.setData(DT_PP, _dragCd); e.dataTransfer.effectAllowed='copy'; }catch(x){}
    } else { _own=1; _dragCd=null; }
  });
  D.addEventListener('dragend', function(){ _own=0; _dragCd=null; rowMark(null); });
  D.addEventListener('dragover', function(e){
    var k=dragKind(e); if(!k || (ov && ov.contains(e.target))) return;
    var c=rowCell(e); if(!c || (k==='pp' && String(c.cd)===_dragCd)){ rowMark(null); return; }
    e.preventDefault(); e.dataTransfer.dropEffect='copy'; rowMark(c.td);
  });
  D.addEventListener('dragleave', function(e){ if(_dropTd && !(e.relatedTarget && _dropTd.contains(e.relatedTarget))) rowMark(null); });
  D.addEventListener('drop', function(e){
    var k=dragKind(e); if(!k || (ov && ov.contains(e.target))) return;
    var c=rowCell(e); rowMark(null); if(!c) return;
    e.preventDefault();
    var cd=String(c.cd), dt=e.dataTransfer;
    if(k==='pp'){
      var from=String(dt.getData(DT_PP)||_dragCd||''); if(!from || from===cd) return;
      if(_state!=='ok' || !_map[from]) return;
      rowAsk(cd, '['+from+'] 의 사진으로 바꿀까요?', function(){ rowCopy(from, cd); });
      return;
    }
    var f=firstImg(dt.files);
    if(!f){ tst('그림 파일이 아닙니다.','warn'); return; }
    if(_state!=='ok'){ tst(_state==='notable'?'사진 표가 아직 없습니다.':'사진 정보를 아직 못 읽었습니다.','warn'); return; }
    rowAsk(cd, '끌어온 사진으로 바꿀까요?', function(){ rowSave(cd, f); });
  });
  /* 붙여넣기 (Ctrl+V) — 클립보드의 그림 한 장.
       ① 수정 창이 열려 있으면 그 창의 사진 칸으로 (종전 그대로)
       ② 목록이면 «고른 줄»의 상품 사진으로 (2026-12-24 사용자 「이미지가 아닌 자료 들어가서 복사하고 CTRL + V 하면 들어가는 기능도」) —
          PDF·엑셀·한글·웹 문서를 열어 그 안의 그림을 복사해 온 경우. 문서 안 그림 «끌어다 놓기»는 그림이 여러 개 딸려 올 수 있어 같은 날 뺐지만, 복사는 사용자가 한 장을 골라 온 것이다.
          사진이 이미 있는 줄은 바꿀지 먼저 묻는다([저장] 단추 · 파일 놓기와 같은 규칙).
     글자가 같이 든 복사(엑셀 칸 등)는 그림으로 치지 않는다 — 글자 붙여넣기를 방해하지 않게. 다른 창이 떠 있으면 목록 붙여넣기는 하지 않는다. */
  function clipImg(e){
    var cb=e.clipboardData; if(!cb || !cb.items) return null;
    var f=null, txt='';
    for(var i=0;i<cb.items.length;i++){ var it=cb.items[i]; if(it.kind==='file' && it.type.indexOf('image/')===0 && !f) f=it.getAsFile(); }
    try{ txt=String(cb.getData('text/plain')||'').trim(); }catch(x){ txt=''; }
    return (f && !txt) ? f : null;
  }
  function selCd(){ var b=D.querySelector('tr.sel td.ppc [data-cd]'); return b ? String(b.getAttribute('data-cd')) : ''; }
  /* 검색 칸 같은 글자 입력 칸에 커서가 있어도 받는다 — 이 화면은 검색 칸에 커서를 둔 채 ↑↓ 로 줄을 고르고, 그림만 든 클립보드는 글자 칸에 붙여도 아무 일이 없다. 그림을 받는 편집 칸(contenteditable)만 뺀다 */
  function inField(){ var el=D.activeElement; return !!(el && el.isContentEditable); }
  function popOpen(){ return ['ss','ct','ch','rc','sp'].some(function(id){ var p=D.getElementById(id); return !!(p && p.classList.contains('on')); }) || !!D.querySelector('.swal2-container'); }
  D.addEventListener('paste', function(e){
    if(viewOpen()) return;
    if(ovOpen()){ if(!boxOn()) return; var f0=clipImg(e); if(!f0) return; e.preventDefault(); take(f0, 0); return; }
    if(inField() || popOpen()) return;
    var f=clipImg(e); if(!f) return;
    e.preventDefault();
    var cd=selCd();
    if(!cd){ tst('사진을 넣을 상품 줄을 먼저 고르세요 — 줄을 누른 뒤 Ctrl+V.','warn'); return; }
    if(_state!=='ok'){ tst(_state==='notable'?'사진 표가 아직 없습니다.':'사진 정보를 아직 못 읽었습니다.','warn'); return; }
    rowAsk(cd, '붙여넣은 사진으로 바꿀까요?', function(){ rowSave(cd, f); });
  });
  /* Esc — 크게 보기가 떠 있으면 그것만 닫는다(수정 창은 그대로) */
  W.addEventListener('keydown', function(e){
    var esc=(e.key==='Escape' || e.keyCode===27), eat=function(){ e.preventDefault(); e.stopImmediatePropagation(); };
    if(viewOpen()){
      if(esc){ eat(); viewClose(); return; }
      if(e.ctrlKey || e.metaKey || e.altKey) return;            // 브라우저 확대(Ctrl +/-)는 그대로
      if(e.key==='+' || e.key==='='){ eat(); zSet(_z*1.25); }
      else if(e.key==='-' || e.key==='_'){ eat(); zSet(_z/1.25); }
      else if(e.key==='0'){ eat(); zSet(1); }
      return;
    }
  }, true);

  /* ── 모양 ── */
  var css=''
    /* ⚠#ov .fld 의 min-height:44px 때문에, 창이 화면 높이에 눌리면 이 칸의 줄이 44px 로 줄고 사진 칸이 아래 칸을 덮는다(격자 줄의 최소 = min-height) — auto 로 풀어 내용 높이를 지킨다 */
    +'#ov #ppFld{min-height:auto;}'
    +'td.ppc{text-align:center;white-space:nowrap;}td.ppc.ppdrop{background:#dbeafe !important;outline:2px dashed #2a5298;outline-offset:-3px;}'
    +'td.ppc button.ppbtn,td.ppc button.ppsv{display:block;margin:2px auto 0;}td.ppc button:first-child{margin-top:0;}'   /* 위 [보기] · 아래 [저장] (2026-12-23 「보기 저장 위아래로」) */
    +'button.ppbtn{height:18px;line-height:16px;padding:0 9px;border:1px solid #9cc4bc;border-radius:10px;background:#e8f5f2;color:#0f6b5e;font-size:11.5px;font-weight:700;cursor:pointer;vertical-align:middle;box-sizing:border-box;}'
    +'button.ppbtn:hover{background:#137a6c;border-color:#137a6c;color:#fff;}'
    +'button.ppbtn.ppth{height:auto;padding:1px;border-radius:5px;background:#fff;line-height:0;}button.ppbtn.ppth:hover{background:#fff;border-color:#137a6c;box-shadow:0 0 0 2px rgba(19,122,108,.25);}'
    +'button.ppbtn.ppth img{display:block;height:34px;max-width:56px;object-fit:contain;border-radius:3px;pointer-events:none;}'
    +'button.ppsv{height:18px;line-height:16px;padding:0 9px;margin-left:3px;border:1px solid #a9c3de;border-radius:10px;background:#eef5fc;color:#1b5f9e;font-size:11.5px;font-weight:700;cursor:pointer;vertical-align:middle;box-sizing:border-box;}'
    +'button.ppsv:first-child{margin-left:0;}'
    +'button.ppsv:hover{background:#1b6fb5;border-color:#1b6fb5;color:#fff;}'
    +'td.ppc .ppw2{font-size:11.5px;color:#137a6c;font-weight:700;}'
    +'#ppHov{position:fixed;z-index:70;display:none;padding:5px;box-sizing:border-box;background:#fff;border:1px solid #9fb3c6;border-radius:10px;box-shadow:0 8px 26px rgba(20,40,60,.28);pointer-events:none;line-height:0;}'
    +'#ppHov img{display:block;border-radius:6px;background:#f4f7fa;}'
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
    +'#ppView .ppvh{display:flex;align-items:center;gap:8px;padding:10px 14px;color:#e9eef2;font-size:14.5px;}'
    +'#ppView #ppvT{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-weight:700;}'
    +'#ppView .ppvx{background:none;border:none;color:#fff;font-size:28px;line-height:1;cursor:pointer;}'
    +'#ppView .ppvb{flex:1 1 auto;min-height:0;display:flex;overflow:auto;padding:4px 16px;}'
    +'#ppView .ppvb img{margin:auto;flex:0 0 auto;max-width:none;display:block;background:#fff;border-radius:6px;box-shadow:0 10px 40px rgba(0,0,0,.5);cursor:grab;user-select:none;-webkit-user-drag:none;}'
    +'#ppView .ppvb img.grab{cursor:grabbing;}'
    +'#ppView .ppvf{padding:8px 14px 12px;color:#aeb9c3;font-size:12px;text-align:center;}'
    +'#ppView .ppvn{display:flex;gap:8px;}'
    +'#ppView .ppvn button{border:1px solid rgba(255,255,255,.4);background:transparent;color:#fff;border-radius:6px;height:30px;padding:0 12px;font-size:13px;cursor:pointer;}'
    +'#ppView .ppvn button.on{background:#fff;color:#10161d;font-weight:700;}'
    +'#ppView .ppvz{display:inline-flex;align-items:center;gap:2px;margin-right:6px;}'   /* 사진함 .zbar 와 같은 모양 */
    +'#ppView .ppvz button,#ppView .ppvc{height:30px;min-width:34px;padding:0 10px;border:1px solid rgba(255,255,255,.25);border-radius:6px;background:rgba(255,255,255,.1);color:#fff;font-size:13px;font-weight:700;cursor:pointer;}'
    +'#ppView .ppvz button:hover,#ppView .ppvc:hover{background:rgba(255,255,255,.22);}'
    +'#ppView .ppvz .pct{min-width:58px;border-color:transparent;background:transparent;font-variant-numeric:tabular-nums;}';
  var st=D.createElement('style'); st.textContent=css; D.head.appendChild(st);

  render(); load();
})();
