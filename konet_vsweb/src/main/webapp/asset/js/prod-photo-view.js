/* 상품 사진 — 다른 화면에서 «보기만» (2026-12-24 사용자 「여기도 상품이미지 있으면 상품코드등록에서처럼 이미지 보여주고 클릭하면 전체 보이게」)
   상품코드 등록(prod-photo.js)에서 넣은 사진(TBL_PROD_PHOTO)을 품목코드 앞에 작은 그림으로 보이고, 누르면 크게 본다.
   크게 보기 = 확대·축소(＋/－ 단추 · 휠 · + − 0 · 더블클릭 = 맞춤 · 끌어 옮기기, 2026-12-25).
   넣기·바꾸기·지우기는 상품코드 등록에서만 한다 — 이 파일은 읽기 전용(/prod/photoList.do · /prod/photoImg.do).

   쓰는 법 — 칸을 그릴 때 :  '<td data-ppc="품목코드">' + ppvThumb(품목코드) + 품목코드 + '</td>'
     · 사진 정보가 표보다 늦게 오면 이 파일이 data-ppc 칸을 찾아 작은 그림을 끼워 넣는다(표를 다시 그리지 않는다).
     · 칸에 data-pps="margin-left:-24px" 처럼 적으면 그 칸의 작은 그림에 그 여백을 준다(품목별재고현황 — 왼쪽 빈 자리에 놓는다).
     · ppvLoad() = 사진 정보를 다시 읽는다(조회할 때 부르면 그 사이 넣은 사진이 보인다).
     · 못 읽으면(로그인 풀림 · 옛 서버) 조용히 사진 없이 — 화면은 종전 그대로.
     · ☑ 사진보기 (2026-12-24 사용자 「매입,판매,발주서 사진 내용 사진보기 체크하면 보이게로 변경」) — 화면에
         <label class="ppv-ckl"><input type="checkbox" class="ppv-ck" data-ppk="화면이름"> 사진보기</label>
       를 두면 그 화면은 «체크했을 때만» 작은 사진이 보인다(처음 = 꺼짐 · 고른 값은 이 브라우저에 화면별로 기억 · 같은 화면의 체크 칸 여럿은 같이 움직인다).
       체크 칸이 없는 화면(납기출고현황표·재고 일괄조정·품목별재고현황·월별 출고현황·업무 알림판)은 종전대로 늘 보인다. */
(function(W, D){
  'use strict';
  var CTX = '';
  (function(){ var cs = D.currentScript, s = (cs && cs.src) || '', i = s.indexOf('/asset/js/'); if(i < 0) return;
    s = s.slice(0, i); var p = s.indexOf('://'); if(p >= 0){ var q = s.indexOf('/', p + 3); s = q < 0 ? '' : s.slice(q); } CTX = s; })();
  if(!CTX && W.KONET_CTX) CTX = String(W.KONET_CTX);

  var _map = null, _at = 0, _v = null;   /* _map = 품목코드 → [{seq, ver, w, h, no}] 차례순 · null = 아직 못 읽음 */
  var NM = { 1:'대표', 2:'추가' };
  function esc(s){ return String(s == null ? '' : s).split('&').join('&amp;').split('<').join('&lt;').split('>').join('&gt;').split('"').join('&quot;'); }
  function key(cd){ return String(cd == null ? '' : cd).trim(); }
  function url(p, thumb){ return CTX + '/prod/photoImg.do?seq=' + encodeURIComponent(p.seq) + (thumb ? '&thumb=1' : '') + '&v=' + encodeURIComponent(p.ver || ''); }

  /* st = 그 칸에서만 쓸 그림 여백(style 글) — 칸에 data-pps 로 적어 두면 늦게 끼워 넣을 때도 같은 값을 쓴다 */
  function thumb(cd, st){
    var k = key(cd), a = _map && _map[k]; if(!a) return '';
    return '<img class="ppv-th" alt="" draggable="false" data-ppv="' + esc(k) + '"' + (st ? ' style="' + esc(st) + '"' : '') + ' src="' + esc(url(a[0], true)) + '" title="상품 사진 — 누르면 크게 봅니다">';
  }
  function paint(root){
    if(!_map) return;
    [].forEach.call((root || D).querySelectorAll('[data-ppc]'), function(td){
      var k = key(td.getAttribute('data-ppc')), has = td.querySelector('.ppv-th');
      if(_map[k]){ if(!has) td.insertAdjacentHTML('afterbegin', thumb(k, td.getAttribute('data-pps'))); }
      else if(has) has.parentNode.removeChild(has);
    });
  }
  function load(){
    var now = Date.now(); if(now - _at < 3000) return Promise.resolve(); _at = now;   /* 잇달아 부르면 한 번만 */
    return fetch(CTX + '/prod/photoList.do', { method:'POST', credentials:'same-origin', headers:{ 'Content-Type':'application/json; charset=UTF-8' }, body:'{}' })
      .then(function(r){ if(!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
      .then(function(j){
        var m = {};
        ((j && j.data) || []).forEach(function(r){ var k = key(r.prodCd); if(!k || !r.photoSeq) return;
          (m[k] || (m[k] = [])).push({ seq:r.photoSeq, ver:r.ver, w:Number(r.w) || 0, h:Number(r.h) || 0, no:Number(r.sortNo) || 1 }); });
        Object.keys(m).forEach(function(k){ m[k].sort(function(a, b){ return a.no - b.no; }); });
        _map = m; paint();
      })
      .catch(function(){ /* 사진 없이 */ });
  }

  /* ── 크게 보기 — 화면에 다 들어오게(작은 사진은 원래 크기). 닫기 = ✕ · Esc · 바깥 누르기 ── */
  function box(){
    var v = D.getElementById('ppvOv'); if(v) return v;
    v = D.createElement('div'); v.id = 'ppvOv';
    v.innerHTML = '<div class="ppv-h"><span class="ppv-t"></span><span class="ppv-n"></span><span class="ppv-z"><button type="button" data-z="out" title="축소 (－ · 마우스 휠)">－</button><button type="button" data-z="fit" class="ppv-zp" title="화면에 맞춤 (0 · 사진 더블클릭)">100%</button><button type="button" data-z="in" title="확대 (＋ · 마우스 휠)">＋</button></span><button type="button" class="ppv-x" title="닫기 (Esc)">✕ 닫기 (Esc)</button></div>'
                + '<div class="ppv-b"><img alt="" draggable="false"></div>';
    D.body.appendChild(v);
    v.addEventListener('click', function(e){
      var t = e.target, b = t.closest ? t.closest('.ppv-n button') : null;
      if(b){ show(_v.cd, Number(b.getAttribute('data-i')) || 0); return; }
      var zb = t.closest ? t.closest('.ppv-z button') : null;
      if(zb){ var k = zb.getAttribute('data-z'); if(k === 'fit') zReset(); else zBy(k === 'in' ? ZSTEP : 1 / ZSTEP); return; }
      if(_zMoved){ _zMoved = false; return; }   /* 끌어 옮기다 사진 밖에서 손을 뗀 것 — 닫지 않는다 */
      if(t.tagName === 'IMG' || (t.closest && t.closest('.ppv-h') && !(t.closest('.ppv-x')))) return;   /* 그림 · 위 줄의 빈 곳은 그대로 */
      close();
    });
    return v;
  }
  function show(cd, i){
    var k = key(cd), a = _map && _map[k]; if(!a) return;
    var p = a[i] || a[0]; i = a.indexOf(p);
    var v = box(); _v = { cd:k, i:i };
    v.querySelector('.ppv-t').textContent = k + ' — ' + (NM[p.no] || '') + ' 사진' + ((p.w && p.h) ? '  (' + p.w + '×' + p.h + ')' : '');
    v.querySelector('.ppv-n').innerHTML = a.length > 1 ? a.map(function(x, n){ return '<button type="button" data-i="' + n + '"' + (n === i ? ' class="on"' : '') + '>' + (NM[x.no] || (n + 1)) + '</button>'; }).join('') : '';
    v.querySelector('.ppv-b img').src = url(p, false);
    zReset();
    v.style.display = 'flex';
  }
  function close(){ var v = D.getElementById('ppvOv'); if(v) v.style.display = 'none'; _v = null; _zDrag = null; }

  /* ── 확대·축소 (2026-12-25 사용자 「사진 볼 때 이미지 확대 축소가 없네요」) — 이 파일을 쓰는 화면 전부에 같이 생긴다.
       배율 1 = 화면에 맞춘 크기(처음). ＋/－ 단추 · 마우스 휠 · 키보드 + − 0 · 사진 더블클릭 = 맞춤. 키운 사진은 끌어서 옮긴다.
       그림 자체 크기는 안 건드리고 transform 만 바꾼다(맞춤 계산은 종전 CSS 그대로). ── */
  var _z = 1, _zx = 0, _zy = 0, _zDrag = null, _zMoved = false, ZSTEP = 1.25, ZMIN = 0.25, ZMAX = 8;
  function zImg(){ var v = D.getElementById('ppvOv'); return v ? v.querySelector('.ppv-b img') : null; }
  function zApply(){
    var im = zImg(); if(!im) return;
    if(_z <= 1){ _zx = 0; _zy = 0; }   /* 맞춤 이하에서는 가운데 */
    im.style.transform = (_z === 1 && !_zx && !_zy) ? '' : 'translate(' + _zx + 'px,' + _zy + 'px) scale(' + _z + ')';
    im.style.cursor = _z > 1 ? (_zDrag ? 'grabbing' : 'grab') : 'default';
    var b = D.querySelector('#ppvOv .ppv-zp'); if(b) b.textContent = Math.round(_z * 100) + '%';
  }
  function zReset(){ _z = 1; _zx = 0; _zy = 0; _zDrag = null; zApply(); }
  function zBy(f){
    var n = Math.min(ZMAX, Math.max(ZMIN, _z * f)); if(Math.abs(n - 1) < 0.04) n = 1;
    _zx = _zx * n / _z; _zy = _zy * n / _z; _z = n; zApply();
  }
  D.addEventListener('wheel', function(e){
    if(!_v) return; var t = e.target; if(!t || !t.closest || !t.closest('#ppvOv')) return;
    e.preventDefault(); zBy(e.deltaY < 0 ? 1.15 : 1 / 1.15);
  }, { passive:false, capture:true });
  D.addEventListener('mousedown', function(e){
    if(!_v || _z <= 1 || e.button !== 0) return; var t = e.target; if(!t || t.tagName !== 'IMG' || !t.closest || !t.closest('#ppvOv .ppv-b')) return;
    e.preventDefault(); _zDrag = { x:e.clientX - _zx, y:e.clientY - _zy, sx:e.clientX, sy:e.clientY }; _zMoved = false; zApply();
  }, true);
  D.addEventListener('mousemove', function(e){
    if(!_zDrag) return; _zx = e.clientX - _zDrag.x; _zy = e.clientY - _zDrag.y;
    if(Math.abs(e.clientX - _zDrag.sx) + Math.abs(e.clientY - _zDrag.sy) > 4) _zMoved = true; zApply();
  }, true);
  D.addEventListener('mouseup', function(){ if(!_zDrag) return; _zDrag = null; zApply(); setTimeout(function(){ _zMoved = false; }, 0); }, true);
  D.addEventListener('dblclick', function(e){ var t = e.target; if(_v && t && t.tagName === 'IMG' && t.closest && t.closest('#ppvOv .ppv-b')){ e.preventDefault(); zReset(); } }, true);

  /* 작은 그림을 누르면 크게 — 줄 선택 같은 그 화면의 누르기 처리보다 먼저 잡는다(capture) */
  D.addEventListener('click', function(e){
    var t = e.target; if(!t || !t.classList || !t.classList.contains('ppv-th')) return;
    e.preventDefault(); e.stopPropagation();
    show(t.getAttribute('data-ppv'), 0);
  }, true);
  D.addEventListener('keydown', function(e){
    if(!_v) return;
    if(e.key === 'Escape' || e.key === 'Esc'){ e.preventDefault(); e.stopPropagation(); close(); return; }
    var zk = (e.key === '+' || e.key === '=') ? 'in' : (e.key === '-' || e.key === '_') ? 'out' : (e.key === '0') ? 'fit' : '';
    if(zk && !e.ctrlKey && !e.metaKey && !e.altKey){ e.preventDefault(); e.stopPropagation(); if(zk === 'fit') zReset(); else zBy(zk === 'in' ? ZSTEP : 1 / ZSTEP); }
  }, true);

  var st = D.createElement('style');
  st.textContent =
      '.ppv-th{box-sizing:border-box;width:17px;height:17px;object-fit:cover;vertical-align:middle;margin:-4px 3px -3px 0;border:1px solid #b9c6d1;border-radius:3px;background:#fff;cursor:zoom-in;}'
    + 'html.ppv-off .ppv-th{display:none !important;}'   /* ☑ 사진보기 를 끈 화면 */
    + 'label.ppv-ckl{display:inline-flex;align-items:center;gap:5px;flex:none;font-size:13px;font-weight:700;color:#37475a;cursor:pointer;user-select:none;white-space:nowrap;}'
    + 'label.ppv-ckl input.ppv-ck{flex:none;width:15px;height:15px;min-width:0;padding:0;margin:0;border:initial;accent-color:#0f6b5e;cursor:pointer;}'   /* 창 머리줄의 input 규칙(넓게·테두리)이 체크 칸에 먹지 않게 */
    + 'table.d2-tb td[data-ppc]:has(> .ppv-th){padding-left:3px;padding-right:3px;}'   /* 납기출고현황표 — 사진이 붙은 칸은 옆 여백을 줄여 코드가 잘리지 않게 */
    + '.ppv-th:hover{border-color:#178074;box-shadow:0 0 0 2px rgba(23,128,116,.25);}'
    + '#ppvOv{position:fixed;left:0;top:0;right:0;bottom:0;z-index:5000;display:none;flex-direction:column;background:rgba(10,16,22,.86);}'
    + '#ppvOv .ppv-h{display:flex;align-items:center;gap:8px;padding:10px 14px;color:#e9eef2;font-size:14.5px;}'
    + '#ppvOv .ppv-t{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-weight:700;text-align:left;}'
    + '#ppvOv .ppv-n{display:flex;gap:6px;}'
    + '#ppvOv .ppv-z{display:flex;gap:4px;margin:0 6px;}'
    + '#ppvOv .ppv-z button{min-width:34px;padding:0 9px;font-weight:700;}'
    + '#ppvOv .ppv-z .ppv-zp{min-width:58px;font-variant-numeric:tabular-nums;}'
    + '#ppvOv button{height:30px;padding:0 12px;border:1px solid rgba(255,255,255,.3);border-radius:6px;background:rgba(255,255,255,.1);color:#fff;font-size:13px;cursor:pointer;}'
    + '#ppvOv button:hover{background:rgba(255,255,255,.22);}'
    + '#ppvOv .ppv-n button.on{background:#fff;color:#10161d;font-weight:700;}'
    + '#ppvOv .ppv-b{flex:1 1 auto;min-height:0;display:flex;align-items:center;justify-content:center;padding:4px 16px 18px;cursor:zoom-out;overflow:hidden;}'
    + '#ppvOv .ppv-b img{max-width:100%;max-height:100%;display:block;background:#fff;border-radius:6px;box-shadow:0 10px 40px rgba(0,0,0,.5);cursor:default;user-select:none;transform-origin:center center;}';
  (D.head || D.documentElement).appendChild(st);

  /* ── ☑ 사진보기 — 체크 칸(.ppv-ck)이 있는 화면만. 값은 localStorage 'konet.ppvShow.<data-ppk>' = 'Y'|'N' (없으면 꺼짐) ── */
  function ckAll(){ return [].slice.call(D.querySelectorAll('input.ppv-ck')); }
  function ckKey(el){ return 'konet.ppvShow.' + ((el && el.getAttribute('data-ppk')) || 'page'); }
  function ckApply(on, from){
    D.documentElement.classList.toggle('ppv-off', !on);
    ckAll().forEach(function(c){ if(c !== from) c.checked = !!on; });
  }
  function ckInit(){
    var a = ckAll(); if(!a.length) return;
    var on = false; try { on = W.localStorage.getItem(ckKey(a[0])) === 'Y'; } catch(e){}
    ckApply(on, null);
  }
  D.addEventListener('change', function(e){
    var t = e.target; if(!t || !t.classList || !t.classList.contains('ppv-ck')) return;
    try { W.localStorage.setItem(ckKey(t), t.checked ? 'Y' : 'N'); } catch(x){}
    ckApply(t.checked, t);
  });
  if(D.readyState === 'loading') D.addEventListener('DOMContentLoaded', ckInit); else ckInit();

  W.ppvThumb = thumb; W.ppvPaint = paint; W.ppvLoad = load; W.ppvOpen = show;
  load();
})(window, document);
