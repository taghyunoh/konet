/* =====================================================================================================
   quote-xl.js — 견적서 작성 ▸ 품목 표를 «엑셀 쓰듯»   (2026-12-10 신설)

   사용자 요청 : 「이 내용을 엑셀 사용하는 것처럼 … 엑셀 도표처럼」 + 표본 「최동준 원가.xls」
                 → 「수식, 셀 축소확대, 확대 기능 등」 · 「기존 내용 형식은 유지하면서」 · 「복사기능 포함」

   ■ 화면 모양·칸 차례·계산식은 하나도 안 바꾼다. 이 파일은 그 위에 <쓰는 법>만 얹는다.
     ① 칸 이동   ↑↓ · Enter(아래)·Shift+Enter(위) · Tab/Shift+Tab(옆 칸) · ←→(글자 끝에서 옆 칸) · F2(글자 고치기) · Esc(고치기 전 값)
                 위아래는 «화면에서 바로 위·아래에 있는 칸»으로 간다(동판 수량은 MOQ수량 밑이라 그리로 내려간다). 맞는 칸이 없는 줄은 건너뛴다.
     ② 수식      숫자 칸에 「=25000*2*3/9000」처럼 = 로 시작해 적고 Enter. + - * / ^ ( ) % 와 ROUND·ROUNDUP·ROUNDDOWN·INT·ABS·SUM·MIN·MAX·AVERAGE.
                 적는 동안 칸 위에 식과 결과가 뜬다. 식은 그 줄의 calc.fx 에 남아(저장됨) 칸에 다시 들어가면 식이 보인다 — 왼쪽 위 초록 귀퉁이 = 수식 칸.
                 ⚠다른 칸을 가리키는 식(=E11*2)은 없다 — 이 표에는 칸 주소가 없다. 값이 다른 길(자동연계·↻·[→])로 바뀌면 식은 조용히 지운다(markAll).
     ③ 복사      여러 칸 고르기 = 마우스로 끌기 · Shift+누르기 · Shift+방향키. Ctrl+C 로 복사해 엑셀에 붙인다(계산 칸도 같이).
     ④ 붙여넣기  엑셀에서 여러 칸을 복사해 Ctrl+V — 서 있는 칸부터 오른쪽·아래로. 계산 칸·잠긴 칸 자리는 건너뛴다. 줄이 모자라면 남는 줄은 안 넣는다(줄을 만들지 않는다).
     ⑤ 칸 폭     머리글 오른쪽 가장자리를 잡고 끈다 · 두 번 누르면 기본 폭. 이 PC 브라우저에 기억(localStorage konetQuoteColD — 기본 폭에서 더한 값).
                 품명·규격은 종전 손잡이(.colgrip · konetQuoteColW) 그대로.
     ⑥ 확대·축소 [－ 100% ＋] (크게 보기 왼쪽) · 표 위에서 Ctrl+마우스 휠. 60~160%. 이 PC 브라우저에 기억(konetQuoteZoom).

   ■ 기대는 것 (quoteEdit.jsp 의 전역) : _lines · renderLines · xFit · _toast  /  DOM : #itemWrap > table.g > thead#lhead · tbody#lbody · #bigBtn
     칸이 어느 값인지는 입력칸의 oninput 글에서 읽는다(keyInfo) — cset(i,'k') · cxset(i,j,'k') · sellSet(i) · lgFeeSet(i) · _lines[i].k=n(
     ⇒ quoteEdit 에서 그 호출 모양을 바꾸면 keyInfo 를 같이 볼 것(못 읽는 칸은 수식을 계산만 하고 기억하지 않는다 — 죽지는 않는다).
     수식 저장 = quoteEdit 의 newCalc()·저장 payload(calcs)에 fx 칸이 있어야 한다.
   ⚠고친 뒤 quoteEdit.jsp 의 ?v= 를 올릴 것(브라우저 캐시)
   ===================================================================================================== */
(function(){
  'use strict';
  var D=document, W=window;
  function $(id){ return D.getElementById(id); }
  function tbody(){ return $('lbody'); }
  function wrap(){ return $('itemWrap'); }
  function table(){ var b=tbody(); return b?b.parentNode:null; }
  function toast(m){ if(W._toast) W._toast(m); }
  function locked(){ return D.body.classList.contains('qlock'); }
  function isCell(el){ var b=tbody(); return !!(el && el.tagName==='INPUT' && el.type==='text' && b && b.contains(el)); }
  function isNum(el){ return /(^|\s)(num|ci|cm|ca)(\s|$)/.test(el.className||''); }
  function fire(el){ el.dispatchEvent(new Event('input',{bubbles:true})); }
  function num(v){ var x=Number(String(v==null?'':v).replace(/,/g,'')); return isFinite(x)?x:0; }
  function numTxt(r){ r=Math.round(r*10000)/10000; return r.toLocaleString('en-US',{maximumFractionDigits:4}); }
  function lsGet(k,def){ try{ var v=JSON.parse(localStorage.getItem(k)||'null'); return v==null?def:v; }catch(e){ return def; } }
  function lsSet(k,v){ try{ localStorage.setItem(k, JSON.stringify(v)); }catch(e){} }

  /* ══ ② 수식 ══ 글자를 하나씩 읽어 계산한다(eval 을 쓰지 않는다). 함수 괄호 안의 쉼표는 인수 구분, 밖의 「10,000」은 천 단위 */
  function fxEval(src){
    var s=String(src).replace(/\s+/g,'').replace(/×/g,'*').replace(/÷/g,'/').replace(/[−–]/g,'-'), p=0, fnDepth=0;
    function err(m){ throw new Error(m); }
    function peek(){ return s.charAt(p); }
    function pct(v){ if(peek()==='%'){ p++; return v/100; } return v; }
    function number(){
      var st=p; while(/[0-9]/.test(peek())) p++;
      if(!fnDepth){ while(peek()===',' && /^[0-9]{3}(?![0-9])/.test(s.substr(p+1,4))) p+=4; }
      if(peek()==='.'){ p++; while(/[0-9]/.test(peek())) p++; }
      var t=s.slice(st,p).replace(/,/g,''); if(t===''||t==='.') err('숫자가 와야 할 자리입니다');
      return pct(parseFloat(t));
    }
    function rnd(x,d,how){ var k=Math.pow(10, Math.round(d||0)), a=Math.abs(x)*k, sg=x<0?-1:1;
      return sg*(how==='up'?Math.ceil(a-1e-9):how==='down'?Math.floor(a+1e-9):Math.round(a+1e-9))/k; }
    function fn(nm,a){
      var need=function(c){ if(a.length<c) err(nm+' 에 값이 모자랍니다'); };
      if(nm==='ROUND'){ need(1); return rnd(a[0],a[1],''); }
      if(nm==='ROUNDUP'){ need(1); return rnd(a[0],a[1],'up'); }
      if(nm==='ROUNDDOWN'||nm==='TRUNC'){ need(1); return rnd(a[0],a[1],'down'); }
      if(nm==='INT'){ need(1); return Math.floor(a[0]); }
      if(nm==='ABS'){ need(1); return Math.abs(a[0]); }
      if(nm==='SUM'){ return a.reduce(function(x,y){ return x+y; },0); }
      if(nm==='MIN'){ need(1); return Math.min.apply(null,a); }
      if(nm==='MAX'){ need(1); return Math.max.apply(null,a); }
      if(nm==='AVERAGE'){ need(1); return a.reduce(function(x,y){ return x+y; },0)/a.length; }
      err('쓸 수 없는 함수 「'+nm+'」');
    }
    function primary(){
      var c=peek();
      if(c==='('){ p++; var v=expr(); if(peek()!==')') err('괄호가 닫히지 않았습니다'); p++; return pct(v); }
      if(/[A-Za-z]/.test(c)){ var st=p; while(/[A-Za-z]/.test(peek())) p++; var nm=s.slice(st,p).toUpperCase();
        if(peek()!=='(') err('「'+s.slice(st,p)+'」 — 칸 이름은 쓸 수 없습니다(숫자와 + - * / 만)');
        p++; fnDepth++; var a=[]; if(peek()!==')'){ a.push(expr()); while(peek()===','||peek()===';'){ p++; a.push(expr()); } }
        if(peek()!==')') err('괄호가 닫히지 않았습니다'); p++; fnDepth--; return pct(fn(nm,a)); }
      if(/[0-9.]/.test(c)) return number();
      err(c ? '「'+c+'」 자리를 읽을 수 없습니다' : '수식이 끝나지 않았습니다');
    }
    function unary(){ var c=peek(); if(c==='-'){ p++; return -unary(); } if(c==='+'){ p++; return unary(); } return primary(); }
    function pow(){ var b=unary(); if(peek()==='^'){ p++; return Math.pow(b, pow()); } return b; }
    function term(){ var v=pow(); for(;;){ var c=peek(); if(c==='*'){ p++; v*=pow(); } else if(c==='/'){ p++; var d=pow(); if(d===0) err('0 으로 나눌 수 없습니다'); v/=d; } else return v; } }
    function expr(){ var v=term(); for(;;){ var c=peek(); if(c==='+'){ p++; v+=term(); } else if(c==='-'){ p++; v-=term(); } else return v; } }
    if(!s) err('수식이 비었습니다');
    var r=expr(); if(p<s.length) err('「'+s.charAt(p)+'」 자리를 읽을 수 없습니다'); if(!isFinite(r)) err('계산 결과가 숫자가 아닙니다');
    return Math.round(r*1e10)/1e10;
  }

  /* 입력칸 → 그 줄의 어느 값인가 (oninput 글에서 읽는다) */
  function keyInfo(el){
    if(typeof _lines==='undefined') return null;
    var a=el.getAttribute('oninput')||'', m, i, key;
    if((m=/cxset\((\d+),(\d+),'(\w+)'/.exec(a))){ i=+m[1]; key='x'+m[2]+'.'+m[3]; }
    else if((m=/cset\((\d+),'(\w+)'/.exec(a))){ i=+m[1]; key='c.'+m[2]; }
    else if((m=/sellSet\((\d+)/.exec(a))){ i=+m[1]; key='sell'; }
    else if((m=/lgFeeSet\((\d+)/.exec(a))){ i=+m[1]; key='lgFee'; }
    else if((m=/_lines\[(\d+)\]\.(\w+)=n\(/.exec(a))){ i=+m[1]; key='l.'+m[2]; }
    else return null;
    var l=_lines[i]; if(!l||!l.calc) return null;
    if(!l.calc.fx || typeof l.calc.fx!=='object') l.calc.fx={};
    return { line:l, key:key, fx:l.calc.fx };
  }
  function modelOf(info){ var k=info.key, l=info.line, c=l.calc, m;
    if(k==='sell') return l.unitPrice; if(k==='lgFee') return c.lgFee;
    if((m=/^c\.(\w+)$/.exec(k))) return c[m[1]];
    if((m=/^l\.(\w+)$/.exec(k))) return l[m[1]];
    if((m=/^x(\d+)\.(\w+)$/.exec(k))){ var x=(c.extras||[])[+m[1]]; return x? x[m[2]] : undefined; }
    return undefined; }

  /* 수식 칸 표시 — 값이 식과 달라졌으면(다른 길로 바뀜) 식을 지운다 */
  function markOne(el){
    var info=keyInfo(el), f=info? info.fx[info.key] : null;
    if(f){ var r=null; try{ r=fxEval(String(f).replace(/^\s*=/,'')); }catch(e){ r=null; }
      if(r===null || Math.abs(num(modelOf(info))-r)>0.00006 || (info.key==='c.store' && !info.line.calc.storeManual)){ delete info.fx[info.key]; f=null; } }
    if(el._xlT===undefined) el._xlT=el.getAttribute('title')||'';
    if(f){ el.classList.add('xlfx'); el.title='ƒ 수식  '+f+(el._xlT?'\n'+el._xlT:''); }
    else if(el.classList.contains('xlfx')){ el.classList.remove('xlfx'); el.title=el._xlT; }
  }
  function markAll(){ var b=tbody(); if(!b) return; var ins=b.querySelectorAll('input[type=text]'); for(var i=0;i<ins.length;i++) if(isNum(ins[i])) markOne(ins[i]); }

  /* 적는 동안 칸 위에 뜨는 식 + 결과 */
  var tip=null;
  function tipShow(el){
    if(!tip){ tip=D.createElement('div'); tip.className='xlfxtip'; D.body.appendChild(tip); }
    var v=el.value, r=''; try{ r='  →  '+numTxt(fxEval(v.replace(/^\s*=/,''))); }catch(e){ r=''; }
    tip.textContent='ƒ  '+v+r; tip.style.display='block';
    var b=el.getBoundingClientRect(); tip.style.left=Math.max(6, Math.min(b.left, W.innerWidth-tip.offsetWidth-8))+'px'; tip.style.top=Math.max(4, b.top-tip.offsetHeight-4)+'px';
  }
  function tipHide(){ if(tip) tip.style.display='none'; }

  /* 고치기 전으로 — 값이 이미 바뀌어 들어갔으면(_xlTouched) 들어올 때의 값으로 되돌려 넣는다 */
  function restore(el){
    var info=keyInfo(el);
    if(el._xlTouched){
      if(info && isNum(el) && el._xlM0!==undefined){ el.value=(el._xlM0==null?'':String(el._xlM0)); fire(el);
        if(info.key==='c.store' && el._xlSM===false) info.line.calc.storeManual=false; }
      else { el.value=el._xlDisp; fire(el); }
    }
    el.value=el._xlDisp; el._xlTouched=false;
  }
  /* 칸을 떠날 때 — = 로 시작하면 계산해서 값을 넣고 식을 기억한다 */
  function commit(el){
    if(!el.isConnected || el._xlDisp===undefined) return;
    var v=el.value.trim(), info=keyInfo(el);
    if(isNum(el) && v.charAt(0)==='=' && !el.readOnly && !locked()){
      if(info && info.fx[info.key]===v && !el._xlTouched){ el.value=el._xlDisp; return; }   /* 식을 보기만 했다 */
      var r; try{ r=fxEval(v.slice(1)); }
      catch(ex){ restore(el); toast('⚠ 수식을 계산하지 못해 칸을 그대로 두었습니다 — '+ex.message); return; }
      el.value=numTxt(r); fire(el);
      if(info) info.fx[info.key]=v;
      el._xlDisp=el.value; el._xlTouched=false; markOne(el);
      if(info && info.key==='sell') markAll();   /* 견적 단가 · 판매적용단가는 같은 값 두 칸 */
      return;
    }
    if(info && info.fx[info.key] && el._xlTouched){ delete info.fx[info.key]; markOne(el); if(info.key==='sell') markAll(); }   /* 수식 칸에 숫자를 바로 적었다 */
  }

  /* ══ 칸 = 줄 안의 «단위» — 입력칸 · 동판·목형 금액(.famt) · 입력칸 없는 계산 칸(td) ══ */
  function rowsArr(){ var b=tbody(); return b? Array.prototype.slice.call(b.rows) : []; }
  function trOf(u){ return u.closest? u.closest('tr') : null; }
  function unitsOf(tr, onlyInputs){
    var out=[]; if(!tr) return out;
    for(var i=0;i<tr.cells.length;i++){ var td=tr.cells[i], els=td.querySelectorAll('input[type=text], .famt');
      if(els.length){ for(var k=0;k<els.length;k++){ var e=els[k]; if(onlyInputs && e.tagName!=='INPUT') continue; if(e.offsetParent!==null) out.push(e); } }
      else if(!onlyInputs) out.push(td); }
    return out;
  }
  function neighbor(u, dir, onlyInputs){
    var tr=trOf(u); if(!tr) return null;
    if(dir==='left'||dir==='right'){ var us=unitsOf(tr,onlyInputs), i=us.indexOf(u); if(i<0) return null; return us[i+(dir==='right'?1:-1)]||null; }
    var rows=rowsArr(), r=rows.indexOf(tr), step=(dir==='down'?1:-1), b=u.getBoundingClientRect(), cx=(b.left+b.right)/2;
    for(r+=step; r>=0 && r<rows.length; r+=step){
      var us2=unitsOf(rows[r],onlyInputs), best=null, bd=1e9;
      for(var k=0;k<us2.length;k++){ var q=us2[k].getBoundingClientRect(); if(cx>=q.left-3 && cx<=q.right+3){ var d=Math.abs((q.left+q.right)/2-cx); if(d<bd){ bd=d; best=us2[k]; } } }
      if(best) return best;
    }
    return null;
  }
  function tabNext(el, step){
    var rows=rowsArr(), r=rows.indexOf(trOf(el)); if(r<0) return null;
    var us=unitsOf(rows[r],true), i=us.indexOf(el);
    for(i+=step; i>=0 && i<us.length; i+=step) if(!us[i].readOnly) return us[i];
    for(r+=step; r>=0 && r<rows.length; r+=step){ var u2=unitsOf(rows[r],true).filter(function(x){ return !x.readOnly; }); if(u2.length) return step>0? u2[0] : u2[u2.length-1]; }
    return null;
  }
  /* 틀 고정 칸(왼쪽 4칸) · 머리글 밑에 가려지지 않게 */
  function ensureVisible(el){
    var w=wrap(), tr=trOf(el), t=table(); if(!w||!tr||!t) return;
    var r=el.getBoundingClientRect(), td=el.closest('td');
    if(!(td && td.classList.contains('fz'))){ var fz=tr.querySelectorAll('td.fz'), fr=0; for(var i=0;i<fz.length;i++) fr=Math.max(fr, fz[i].getBoundingClientRect().right);
      if(r.left<fr+2) w.scrollLeft-=(fr+8-r.left); }
    if(t.tHead && t.tHead.rows.length){ var hr=t.tHead.rows[t.tHead.rows.length-1], hb=hr.cells.length? hr.cells[0].getBoundingClientRect().bottom : 0; if(r.top<hb+1) w.scrollTop-=(hb+6-r.top); }
  }
  function go(el){ el.focus(); try{ el.select(); }catch(e){} ensureVisible(el); }

  /* ══ ③ 여러 칸 고르기 · 복사 ══ */
  var sel={ a:null, f:null, rows:[] };
  function selCount(){ var c=0; for(var i=0;i<sel.rows.length;i++) c+=sel.rows[i].length; return c; }
  function selPaintOff(){ var b=tbody(); if(!b) return; var on=b.querySelectorAll('.xlsel'); for(var i=0;i<on.length;i++) on[i].classList.remove('xlsel'); }
  function selClear(){ if(!sel.a && !sel.rows.length) return; selPaintOff(); sel={ a:null, f:null, rows:[] }; }
  function selSet(a, f){
    selPaintOff();
    var rows=rowsArr(), ra=rows.indexOf(trOf(a)), rf=rows.indexOf(trOf(f)); if(ra<0||rf<0){ sel={ a:null, f:null, rows:[] }; return; }
    var A=a.getBoundingClientRect(), F=f.getBoundingClientRect(), x0=Math.min(A.left,F.left)-1, x1=Math.max(A.right,F.right)+1, out=[];
    for(var r=Math.min(ra,rf); r<=Math.max(ra,rf); r++){
      var pick=unitsOf(rows[r],false).filter(function(u){ var q=u.getBoundingClientRect(), cx=(q.left+q.right)/2; return cx>=x0 && cx<=x1; });
      pick.forEach(function(u){ u.classList.add('xlsel'); }); if(pick.length) out.push(pick);
    }
    sel={ a:a, f:f, rows:out };
  }
  function selExtend(el, dir){
    var a=sel.a||el, from=sel.f||el, t=neighbor(from, dir, false); if(!t) return;
    selSet(a, t); if(t.scrollIntoView) t.scrollIntoView({ block:'nearest', inline:'nearest' });
  }
  function unitOfTarget(t){
    var b=tbody(); if(!t || !t.closest || !b || !b.contains(t)) return null;
    if(t.tagName==='INPUT' && t.type==='text') return t;
    var f=t.closest('.famt'); if(f) return f;
    if(t.closest('button,select,a,label,.xmemo')) return null;
    var td=t.closest('td'); if(!td) return null;
    return td.querySelectorAll('input[type=text], .famt').length ? null : td;
  }
  function tdText(td){ var t=''; (function walk(nd){ for(var c=nd.firstChild;c;c=c.nextSibling){ if(c.nodeType===3) t+=c.nodeValue; else if(c.nodeType===1 && !/^(BUTTON|SELECT|INPUT|A)$/.test(c.tagName)) walk(c); } })(td); return t.replace(/\s+/g,' ').trim(); }
  function unitText(u){
    var v = (u.tagName==='INPUT') ? ((/^\s*=/.test(u.value) && u._xlDisp!=null) ? u._xlDisp : u.value) : tdText(u);
    v=String(v==null?'':v); return /[\t\n"]/.test(v) ? '"'+v.replace(/"/g,'""')+'"' : v;
  }

  /* ══ ④ 붙여넣기 ══ */
  function tsvParse(t){
    var rows=[], row=[], cell='', q=false, c; t=String(t).replace(/\r\n?/g,'\n');
    for(var i=0;i<t.length;i++){ c=t.charAt(i);
      if(q){ if(c==='"'){ if(t.charAt(i+1)==='"'){ cell+='"'; i++; } else q=false; } else cell+=c; }
      else if(c==='"' && cell===''){ q=true; }
      else if(c==='\t'){ row.push(cell); cell=''; }
      else if(c==='\n'){ row.push(cell); rows.push(row); row=[]; cell=''; }
      else cell+=c; }
    if(cell!=='' || row.length){ row.push(cell); rows.push(row); }
    return rows;
  }
  /* 숫자 칸에 넣을 글 — 숫자가 아니면 null(그 칸은 건너뛴다 — 지우지 않는다) */
  function cleanVal(v, numeric){
    v=String(v==null?'':v).replace(/\s*\n\s*/g,' ').trim(); if(!numeric) return v;
    if(v===''||v==='-') return '';
    var t=v.replace(/[\s₩\\]/g,'');
    return (/^-?[0-9,]*\.?[0-9]*%?$/.test(t) && /[0-9]/.test(t)) ? t.replace(/%$/,'') : null;
  }

  /* ══ ⑤ 칸 폭 ══ 기본 폭에서 더한 값(px)을 머리글 자리(묶음 이름 + 묶음 안 차례)로 기억한다 */
  var CD=lsGet('konetQuoteColD',{}); if(!CD || typeof CD!=='object') CD={};
  function thTxt(th){ var t=''; for(var c=th.firstChild;c;c=c.nextSibling){ if(c.nodeType===3) t+=c.nodeValue; else if(c.nodeType===1 && c.tagName!=='BR' && !/dim2|colgrip|xlgrip/.test(c.className||'')) t+=c.textContent; } return t.replace(/\s+/g,'').trim(); }
  function leafThs(){
    var t=table(); if(!t || !t.tHead || t.tHead.rows.length<2 || !t.classList.contains('x')) return [];
    var r1=t.tHead.rows[0], r2=t.tHead.rows[1], out=[], j=0;
    for(var i=0;i<r1.cells.length;i++){ var th=r1.cells[i];
      if(th.rowSpan>=2) out.push({ th:th, key:thTxt(th)||('#'+i) });
      else { var g=thTxt(th); for(var k=0;k<th.colSpan;k++){ var s=r2.cells[j++]; if(s) out.push({ th:s, key:g+'#'+k }); } } }
    return out;
  }
  function gripAdd(){
    leafThs().forEach(function(L,c){ if(c<2 || L.th.hasAttribute('data-colw') || L.th.querySelector('.xlgrip')) return;
      var g=D.createElement('span'); g.className='xlgrip'; g.setAttribute('data-ck', L.key); g.title='잡고 끌면 칸 폭을 조절합니다 · 두 번 누르면 기본 폭'; L.th.appendChild(g); });
  }
  function colApply(only){
    var ls=leafThs(), b=tbody(); if(!ls.length || !b) return false; var rows=b.rows, any=false;
    ls.forEach(function(L,c){
      if(c<2 || L.th.hasAttribute('data-colw')) return; if(only!=null && only!==L.key) return;
      var d=+CD[L.key]||0; if(!d && only==null && L.th._xw0===undefined) return;   /* 손댄 적 없는 칸은 건드리지 않는다 */
      any=true;
      if(L.th._xw0===undefined){ var w=parseFloat(L.th.style.width); L.th._xw0=isNaN(w)?null:w; L.th._xn=L.th.offsetWidth; }
      if(L.th._xw0!=null) L.th.style.width=Math.max(20, L.th._xw0+d)+'px';
      var hasInput=false;
      for(var r=0;r<rows.length;r++){ var tr=rows[r]; if(!tr.classList.contains('mainln') || tr.cells.length!==ls.length) continue;
        var td=tr.cells[c], inp=td.querySelector('input[type=text]');
        if(inp){ hasInput=true; if(inp._xw0===undefined){ var iw=parseFloat(inp.style.width); inp._xw0=isNaN(iw)? inp.offsetWidth : iw; } inp.style.width=Math.max(24, inp._xw0+d)+'px'; }
        else td.style.minWidth = d<0 ? Math.max(16, 64+d)+'px' : '';
      }
      L.th.style.minWidth = (!hasInput && d>0) ? (L.th._xn+d)+'px' : (L.th._xw0!=null && hasInput ? Math.max(20, L.th._xw0+d)+'px' : '');
    });
    return any;
  }
  function refit(){ if(typeof xFit==='function'){ try{ xFit(); }catch(e){} } }

  /* ══ ⑥ 확대·축소 ══ */
  var Z=(function(){ var z=parseFloat(lsGet('konetQuoteZoom',1)); return (z>=0.6 && z<=1.6) ? Math.round(z*10)/10 : 1; })();
  function zoomPaint(){ var t=table(); if(t) t.style.zoom=(Z===1?'':String(Z)); var l=$('xlZoomLab'); if(l) l.textContent=Math.round(Z*100)+'%'; }
  function zoomSet(z){ z=Math.max(0.6, Math.min(1.6, Math.round(z*10)/10)); if(z===Z) return; Z=z; lsSet('konetQuoteZoom', Z); zoomPaint(); refit(); }
  function zoomUi(){
    var big=$('bigBtn'); if(!big || $('xlZoom')) return;
    var s=D.createElement('span'); s.id='xlZoom'; s.className='xlzoom'; s.title='품목 표 확대·축소 — 표 위에서 Ctrl + 마우스 휠로도 됩니다. 가운데 숫자를 누르면 100%';
    s.innerHTML='<button type="button" class="btn" data-z="-1" title="표 작게 보기">－</button><b id="xlZoomLab" title="눌러서 100%로">100%</b><button type="button" class="btn" data-z="1" title="표 크게 보기">＋</button>';
    s.style.marginLeft='auto'; big.style.marginLeft='0'; big.parentNode.insertBefore(s, big);
    s.addEventListener('click', function(e){ var b=e.target.closest? e.target.closest('[data-z]') : null; if(b) zoomSet(Z + (+b.getAttribute('data-z'))*0.1); else if(e.target.id==='xlZoomLab') zoomSet(1); });
  }

  /* ══ 표가 다시 그려질 때마다 — 손잡이 · 칸 폭 · 수식 표시 ══ */
  /* ★MutationObserver 콜백에서 <바로> 돈다 — requestAnimationFrame 으로 미루면 가려진 탭(셸의 다른 화면을 보는 동안)에서는 돌지 않아 수식 표시·칸 폭이 빠진다(목업 실측) */
  function after(){ sel={ a:null, f:null, rows:[] }; tipHide(); gripAdd(); var moved=colApply(null); markAll(); zoomPaint(); if(moved) refit(); }

  /* ══ 이벤트 ══ */
  D.addEventListener('focusin', function(e){
    var el=e.target; if(!isCell(el)) return;
    el._xlDisp=el.value; el._xlTouched=false;
    var info=keyInfo(el); el._xlM0=info? modelOf(info) : undefined; el._xlSM=(info && info.key==='c.store') ? !!info.line.calc.storeManual : undefined;
    if(info && isNum(el) && !el.readOnly && !locked() && info.fx[info.key]){ var f=info.fx[info.key];
      setTimeout(function(){ if(D.activeElement===el && el.value===el._xlDisp){ el.value=f; try{ el.select(); }catch(x){} tipShow(el); } }, 0); }
  });
  D.addEventListener('focusout', function(e){ var el=e.target; if(isCell(el)) commit(el); tipHide(); });
  /* = 로 시작하는 동안은 화면의 oninput 을 막는다(식을 다 적기 전에 값이 0 으로 들어가 계산이 흔들리지 않게) */
  D.addEventListener('input', function(e){
    var el=e.target; if(!isCell(el)) return;
    if(isNum(el) && !el.readOnly && !locked() && /^\s*=/.test(el.value)){ e.stopPropagation(); tipShow(el); return; }
    tipHide(); el._xlTouched=true;
  }, true);

  D.addEventListener('keydown', function(e){
    var el=e.target; if(!isCell(el)) return;
    if(e.isComposing || e.keyCode===229 || e.altKey || e.metaKey) return;
    var k=e.key, t;
    if(k==='Enter'){ e.preventDefault(); t=neighbor(el, e.shiftKey?'up':'down', true); selClear(); if(t) go(t); else { commit(el); try{ el.select(); }catch(x){} } return; }
    if(k==='Tab'){ if(e.ctrlKey) return; t=tabNext(el, e.shiftKey?-1:1); if(t){ e.preventDefault(); selClear(); go(t); } return; }
    if(k==='Escape'){
      if(selCount()>1){ selClear(); e.preventDefault(); return; }
      if(el._xlDisp!==undefined && (el.value!==el._xlDisp || el._xlTouched)){ restore(el); tipHide(); try{ el.select(); }catch(x){} e.preventDefault(); e.stopPropagation(); }
      return; }
    if(k==='F2'){ e.preventDefault(); var L=el.value.length; try{ el.setSelectionRange(L,L); }catch(x){} return; }
    if(k==='ArrowUp'||k==='ArrowDown'){ if(e.ctrlKey) return; e.preventDefault(); var dir=(k==='ArrowUp'?'up':'down');
      if(e.shiftKey){ selExtend(el, dir); return; }
      t=neighbor(el, dir, true); selClear(); if(t) go(t); return; }
    if(k==='ArrowLeft'||k==='ArrowRight'){ if(e.ctrlKey) return;
      var len=el.value.length, a=el.selectionStart, b=el.selectionEnd, all=(a===0 && b===len), dir2=(k==='ArrowLeft'?'left':'right');
      if(e.shiftKey){ if(all || selCount()>1){ e.preventDefault(); selExtend(el, dir2); } return; }
      var edge = all || (a===b && (dir2==='left' ? a===0 : a===len));
      if(!edge){ selClear(); return; }
      t=neighbor(el, dir2, true); if(t){ e.preventDefault(); selClear(); go(t); } return; }
    if(!e.ctrlKey && k.length===1) selClear();
  }, true);

  /* 마우스로 끌어 고르기 · Shift+누르기 */
  var drag=null;
  D.addEventListener('mousedown', function(e){
    if(e.button!==0) return;
    if(e.target && e.target.closest && e.target.closest('.xlgrip')) return;
    var u=unitOfTarget(e.target);
    if(!u){ selClear(); return; }
    if(e.shiftKey){ var a=sel.a || (isCell(D.activeElement) ? D.activeElement : null); if(a && a!==u){ e.preventDefault(); selSet(a,u); return; } }
    selClear(); drag={ a:u, on:false };
  }, true);
  D.addEventListener('mousemove', function(e){
    if(!drag) return; if(!(e.buttons&1)){ drag=null; D.body.classList.remove('xldrag'); return; }
    var u=unitOfTarget(e.target); if(!u) return; if(!drag.on && u===drag.a) return;
    if(!drag.on){ drag.on=true; D.body.classList.add('xldrag'); }
    e.preventDefault(); if(sel.f!==u || sel.a!==drag.a) selSet(drag.a, u);
  }, true);
  D.addEventListener('mouseup', function(){ if(drag && drag.on) D.body.classList.remove('xldrag'); drag=null; }, true);

  D.addEventListener('copy', function(e){
    var c=selCount(); if(c<2 || !sel.a || !sel.a.isConnected || !e.clipboardData) return;
    e.clipboardData.setData('text/plain', sel.rows.map(function(r){ return r.map(unitText).join('\t'); }).join('\r\n'));
    e.preventDefault(); toast('📋 '+c+'칸을 복사했습니다 — 엑셀에 붙여넣을 수 있습니다');
  });
  D.addEventListener('paste', function(e){
    var el=e.target; if(!isCell(el) || locked() || el.readOnly) return;
    var cb=e.clipboardData||W.clipboardData, text=cb? cb.getData('text') : ''; if(!text) return;
    var rows=tsvParse(text); if(!rows.length || (rows.length<2 && rows[0].length<2)) return;   /* 한 칸 = 브라우저가 하던 대로 */
    e.preventDefault(); selClear(); tipHide();
    var all=rowsArr(), r0=all.indexOf(trOf(el)), u0=unitsOf(trOf(el),false).indexOf(el), put=0, skip=0, left=0, cur=el;
    for(var r=0;r<rows.length;r++){
      if(r>0){ cur=neighbor(cur,'down',true); if(!cur){ left=rows.length-r; break; } }
      var us=unitsOf(trOf(cur),false), s=us.indexOf(cur);
      for(var k=0;k<rows[r].length;k++){ var u=us[s+k]; if(!u) break; if(u.tagName!=='INPUT' || u.readOnly || u.disabled) continue;
        var v=cleanVal(rows[r][k], isNum(u)); if(v===null){ skip++; continue; }
        var info=keyInfo(u); if(info && info.fx[info.key]) delete info.fx[info.key];
        u.value=v; u._xlDisp=v; u._xlTouched=false; fire(u); put++; }
    }
    if(typeof renderLines==='function'){ try{ renderLines(); }catch(x){} }
    var tr=rowsArr()[r0], back=tr? unitsOf(tr,false)[u0] : null; if(back && back.tagName==='INPUT') go(back);
    toast('📥 '+put+'칸을 붙여넣었습니다'+(skip?' · 숫자가 아닌 '+skip+'칸은 건너뜀':'')+(left?' · 줄이 모자라 '+left+'줄은 넣지 않았습니다(＋ 품목 추가 후 다시)':''));
  });

  /* 칸 폭 끌기 */
  var gst=null;
  D.addEventListener('mousedown', function(e){
    var g=e.target && e.target.closest ? e.target.closest('.xlgrip') : null; if(!g || e.button!==0) return;
    var k=g.getAttribute('data-ck'); gst={ k:k, x:e.clientX, d:+CD[k]||0 }; D.body.classList.add('colrsz'); e.preventDefault(); e.stopPropagation();
  }, true);
  D.addEventListener('mousemove', function(e){ if(!gst) return; CD[gst.k]=Math.max(-300, Math.min(700, Math.round(gst.d+(e.clientX-gst.x)/Z))); colApply(gst.k); });
  D.addEventListener('mouseup', function(){ if(!gst) return; if(!CD[gst.k]) delete CD[gst.k]; gst=null; D.body.classList.remove('colrsz'); lsSet('konetQuoteColD', CD); refit(); });
  D.addEventListener('dblclick', function(e){
    var g=e.target && e.target.closest ? e.target.closest('.xlgrip') : null; if(!g) return;
    var k=g.getAttribute('data-ck'); CD[k]=0; colApply(k); delete CD[k]; lsSet('konetQuoteColD', CD); refit(); toast('↔ 칸을 기본 폭으로 되돌렸습니다');
  });

  /* Ctrl + 휠 = 표 확대·축소 (엑셀과 같다) */
  D.addEventListener('wheel', function(e){
    if(!e.ctrlKey) return; var w=wrap(); if(!w || !w.contains(e.target)) return;
    e.preventDefault(); zoomSet(Z + (e.deltaY<0 ? 0.1 : -0.1));
  }, { passive:false, capture:true });

  /* 모양 — 화면의 색·칸은 그대로. 고른 칸 · 수식 귀퉁이 · 폭 손잡이 · 확대 단추만 */
  (function(){
    var st=D.createElement('style');
    st.textContent=''
      +'#lbody .xlsel{ box-shadow:inset 0 0 0 999px rgba(33,115,70,.18) !important; }'
      +'#lbody input.xlfx{ background-image:linear-gradient(135deg,#217346 0,#217346 5px,transparent 5px); background-repeat:no-repeat; }'
      +'body.xldrag #itemWrap{ user-select:none; -webkit-user-select:none; }'
      +'table.g.x th .xlgrip{ position:absolute; top:0; right:0; width:6px; height:100%; cursor:col-resize; z-index:5; }'
      +'table.g.x th .xlgrip:hover, body.colrsz table.g.x th .xlgrip:active{ background:rgba(15,107,94,.45); }'
      +'.xlfxtip{ position:fixed; z-index:9000; display:none; max-width:70vw; background:#fff; border:1.5px solid #217346; border-radius:4px; padding:3px 9px; font:13px/1.5 Consolas,"Malgun Gothic",monospace; color:#1f2a37; box-shadow:0 3px 10px rgba(0,0,0,.18); white-space:nowrap; overflow:hidden; text-overflow:ellipsis; pointer-events:none; }'
      +'.xlzoom{ display:inline-flex; align-items:center; gap:1px; }'   /* 좁게 — 물류비 줄에 단추가 많아 한 줄에 들어가게 (2026-12-10) */
      +'.xlzoom .btn{ min-width:22px; padding:0 5px; font-weight:800; }'
      +'.xlzoom b{ display:inline-block; min-width:34px; text-align:center; font-size:12.5px; color:#37475a; cursor:pointer; font-variant-numeric:tabular-nums; }';
    D.head.appendChild(st);
  })();

  function init(){
    zoomUi(); zoomPaint();
    if(W.MutationObserver){ var mo=new MutationObserver(function(){ try{ after(); }catch(e){} }); var h=$('lhead'), b=tbody(); if(h) mo.observe(h,{ childList:true }); if(b) mo.observe(b,{ childList:true }); }
    after(); if(Z!==1) refit();
  }
  if(D.readyState==='loading') D.addEventListener('DOMContentLoaded', init); else init();

  W.konetQuoteXl={ fxEval:fxEval, tsvParse:tsvParse, zoomSet:zoomSet, zoom:function(){ return Z; }, sel:function(){ return sel; } };
})();
