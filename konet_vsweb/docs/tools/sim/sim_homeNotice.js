/* 공지사항 화면 + 로그인 첫 화면 (2026-12-09 「납기출고현황표 위에 공지사항 메뉴 추가하고 입고예정 보여주게 · 로그인 최초 뜨게」 · 「오늘것포함 이후 것 다보여주기, 그리고 이전것도 보여주는 기능」)
   node docs/tools/sim/sim_homeNotice.js   (jsdom 필요 — NODE_PATH 로 빌려 써도 된다)
   ① 실제 asset/js/emp-badge.js — 로그인 표식이 있으면 공지사항을 logiFrame(key,url,null)로 열고 「입고 예정 발주」 창은 안 띄우는가
   ② 실제 mangr/homeNotice.jsp — 서버는 가짜(/mangr/poDueBoard.do). 어느 줄이 오는지는 서버(SQL)가 정하고, 여기서는 화면이 그것을 어떻게 가르고 그리는지 본다 */
const fs=require('fs'), path=require('path');
const { JSDOM }=require('jsdom');
const ROOT=path.join(__dirname,'../../../src/main/webapp/');
const js=fs.readFileSync(ROOT+'asset/js/emp-badge.js','utf8');
const cl=fs.readFileSync(ROOT+'asset/js/ceo-lines.js','utf8');
let ok=0, bad=0; function T(c,m){ if(c) ok++; else { bad++; console.log('✗ '+m); } }
function d8(off){ const d=new Date(); d.setDate(d.getDate()+off); return ''+d.getFullYear()+String(d.getMonth()+1).padStart(2,'0')+String(d.getDate()).padStart(2,'0'); }
const tick=(ms)=>new Promise(r=>setTimeout(r,ms||30));

/* ── ① 로그인 첫 화면 ── */
function shell(o){ o=o||{};
  const dom=new JSDOM('<!doctype html><body><div class="logi-side">'
    +(o.noNotice?'':'<a class="mi" data-key="homeNotice" data-url="/mangr/homeNotice.do" id="mHn">공지사항</a>')
    +'<a class="mi on" data-key="shipstatus2" id="mShip">납기출고현황표</a><a class="mi" data-key="poReg" id="mPo">발주서 관리</a></div>'
    +'<iframe id="if-poReg"></iframe></body>',{ runScripts:'outside-only', pretendToBeVisual:true, url:'http://localhost/' });
  const w=dom.window; w._calls=[]; w._lf=[]; w._click=0;
  if(o.justLogin) w.sessionStorage.setItem('konetJustLogin','1');
  if(!o.noLogiFrame) w.logiFrame=function(k,u,el){ w._lf.push([k,u,el]); w.document.querySelectorAll('.logi-side a.mi').forEach(a=>a.classList.remove('on')); };
  w.fetch=function(url){ w._calls.push(url);
    if(/poDueSoon/.test(url)) return Promise.resolve({ ok:true, json:()=>Promise.resolve({ data:[{ poSeq:1, poDt:d8(-1), poNo:'0001', vendorNm:'가', dueDt:d8(1), totQty:1, totAmt:1, lineCnt:1, remainSum:1, inSum:0, firstNm:'x' }], today:d8(0), days:3 }) });
    return Promise.resolve({ ok:true, json:()=>Promise.resolve({ data:[] }) }); };
  w.setInterval=function(){ return 0; };
  const hn=w.document.getElementById('mHn'); if(hn) hn.addEventListener('click', ()=>w._click++);
  w.eval(cl); w.eval(js);
  return w;
}

/* ── ② 공지사항 화면 ── */
const jsp=fs.readFileSync(ROOT+'WEB-INF/jsp/main/mangr/homeNotice.jsp','utf8').replace(/\r\n/g,'\n');
const bodyHtml=jsp.slice(jsp.indexOf('<body>')+6, jsp.indexOf('<script>', jsp.indexOf('<body>'))).replace(/<%--[\s\S]*?--%>/g,'');
const script=jsp.slice(jsp.indexOf('<script>', jsp.indexOf('<body>'))+8, jsp.lastIndexOf('</script>')).replace(/\$\{pageContext\.request\.contextPath\}/g,'');
function row(seq,due,o){ return Object.assign({ poSeq:seq, poDt:d8(-10), poNo:String(seq).padStart(4,'0'), vendorNm:'거래처'+seq, mgrNm:'', dueDt:due, totQty:10, totAmt:1000, remark:'', lineCnt:1, remainSum:10, inSum:0, firstNm:'품목'+seq }, o||{}); }
/* 서버 흉내 — pastDays·incDone 을 SQL 과 같은 규칙으로 거른다 */
const ALL=[
  row(1, d8(-40)),                                   /* 40일 지남 · 미입고 */
  row(2, d8(-3), { inSum:4, remainSum:6 }),           /* 3일 지남 · 부분 */
  row(3, d8(-2), { remainSum:0, inSum:10 }),          /* 2일 지남 · 끝 */
  row(4, d8(0), { lineCnt:3, firstNm:'오늘품목', mgrNm:'마스터', remark:'꼭', items:'오늘품목\t270.00\t270.00\t500\n<둘째> 품목\t225.00\t100.00\t400\t9904013148\n셋째 품목\t10.00\t0.00\t100' }),
  row(5, d8(2)),
  row(6, d8(30), { items:'단품\t10.00\t10.00\t1000' }),   /* 품목 하나 — 종전 한 줄 모양 */                                    /* 한 달 뒤 — 3일 상한 없이 나와야 */
  row(7, d8(400), { vendorNm:'<b>꺾쇠</b>' }),
  row(8, d8(5), { remainSum:0, inSum:10 }),           /* 앞으로 · 끝 */
];
/* 직원 공지 — 서버 차례(고정 먼저)로 준다. 화면은 등록 시각 내림차순으로 다시 세워야 한다 */
const NOTICES=[
  { noticeSeq:1, title:'고정 공지(오래됨)', pinYn:'Y', regNm:'마스터', regDttm:'2026-11-01 09:00', readYn:'Y', readCnt:5, readNames:'가 11-01' },
  { noticeSeq:3, title:'<i>최신</i> 공지', pinYn:'N', regNm:'설재우', regDttm:'2026-12-08 17:30', readYn:'N', readCnt:1, readNames:'' },
  { noticeSeq:2, title:'중간 공지', pinYn:'N', regNm:'', regUser:'kim', regDttm:'2026-12-01 08:00', readYn:'N', readCnt:0, readNames:'' },
];
function page(o){ o=o||{};
  const dom=new JSDOM('<!doctype html><body>'+bodyHtml+'</body>',{ runScripts:'outside-only', pretendToBeVisual:true, url:'http://localhost/' });
  const w=dom.window; w._req=[]; w._alert=[];
  if(o.pref) w.localStorage.setItem('konetHnPo', JSON.stringify(o.pref));
  w._alertBox=function(m){ w._alert.push(m); };
  w._nreq=[]; w._badge=0;
  /* 회사 설정(DB) 흉내 — comp-set.js 의 konetSet · konetSetReload · /user/compSetPatch.do */
  w._db = { func: Object.assign({ venVat:'별도' }, o.setFunc||{}) }; w._patch=[]; w._reload=0;
  w.konetSet = { _raw:JSON.parse(JSON.stringify(w._db)), f:function(k){ const v=this._raw.func&&this._raw.func[k]; return v==null ? 3 : v; } };
  w.konetSetReload = function(){ w._reload++; w.konetSet._raw=JSON.parse(JSON.stringify(w._db)); return w.konetSet; };
  w.fetch=function(url,opt){
    if(/compSetPatch/.test(url)){ const b=JSON.parse(opt.body); w._patch.push(b);
      if(o.patchFail) return Promise.resolve({ ok:false, status:500, text:()=>Promise.resolve('저장 오류') });
      w._db[b.key]=b.val; return Promise.resolve({ ok:true, text:()=>Promise.resolve('1') }); }
    if(/\/emp\//.test(url)){   /* 직원 공지 — JSON 본문 */
      const b=JSON.parse(opt&&opt.body||'{}'); w._nreq.push(url+' '+JSON.stringify(b));
      if(o.ntFail) return Promise.resolve({ ok:true, json:()=>Promise.resolve({ result:'FAIL', msg:'공지 실패' }) });
      if(/noticeList/.test(url)) return Promise.resolve({ ok:true, json:()=>Promise.resolve({ result:'OK', list:JSON.parse(JSON.stringify(o.notices||NOTICES)) }) });
      if(/noticeGet/.test(url)){ const n=(o.notices||NOTICES).filter(x=>x.noticeSeq===b.noticeSeq)[0];
        return Promise.resolve({ ok:true, json:()=>Promise.resolve(n ? { result:'OK', notice:{ noticeSeq:n.noticeSeq, title:n.title, content:'본문 '+n.noticeSeq+'\n둘째 줄 <b>꺾쇠</b>', updDttm:n.noticeSeq===3?'2026-12-08 10:00':'' } } : { result:'FAIL', msg:'공지가 없습니다' }) }); }
    }
    const q=new URLSearchParams(opt&&opt.body||''); w._req.push(url+'?'+q.toString());
    if(o.fail) return Promise.resolve({ ok:true, json:()=>Promise.resolve({ result:'FAIL', msg:'읽지 못함' }) });
    const pd=q.get('pastDays'), done=q.get('incDone')==='Y';
    const fr= pd==='all' ? '00000000' : d8(-(parseInt(pd,10)||0));
    const data=ALL.filter(x=>x.dueDt>=fr && (done || x.remainSum>0));
    return Promise.resolve({ ok:true, json:()=>Promise.resolve({ result:'OK', today:d8(0), frDt:fr, data:JSON.parse(JSON.stringify(data)), more:'N' }) });
  };
  if(o.parent){   /* 셸 흉내 — 메뉴와 발주서 관리 iframe */
    const P={ _menu:0, _opened:[], document:null };
    const pd=new JSDOM('<!doctype html><body><div class="logi-side"><a class="mi" data-key="poReg">발주서 관리</a></div><iframe id="if-poReg"></iframe></body>',{ pretendToBeVisual:true });
    P.document=pd.window.document;
    P.document.querySelector('a.mi').addEventListener('click', ()=>P._menu++);
    const f=P.document.getElementById('if-poReg'); f.contentWindow.poOpen=function(s){ P._opened.push(s); };
    P.konetEmpBadge=function(){ w._badge++; };
    const pn=P.document.createElement('a'); pn.className='mi'; pn.setAttribute('data-key','empNotice'); P.document.querySelector('.logi-side').appendChild(pn);
    pn.addEventListener('click', ()=>P._ntMenu=(P._ntMenu||0)+1);
    const fn=P.document.createElement('iframe'); fn.id='if-empNotice'; P.document.body.appendChild(fn);
    fn.contentWindow.LIST=[]; fn.contentWindow.open_=function(s){ (P._ntOpen=P._ntOpen||[]).push(s); };
    Object.defineProperty(w,'parent',{ value:P, configurable:true });
    w._P=P;
  }
  w.eval(script);
  return w;
}
const $=(w,s)=>w.document.querySelector(s), $$=(w,s)=>[...w.document.querySelectorAll(s)];
const seqs=w=>$$(w,'#hnPoBody .pd-i').map(e=>+e.getAttribute('data-seq'));

(async()=>{
  /* ① */
  let w=shell({ justLogin:true }); await tick(700);
  T(w._lf.length===1 && w._lf[0][0]==='homeNotice' && w._lf[0][1]==='/mangr/homeNotice.do' && w._lf[0][2]===null, '로그인 → logiFrame(homeNotice, url, null) : '+JSON.stringify(w._lf));
  T($(w,'#mHn').classList.contains('on') && !$(w,'#mShip').classList.contains('on'), '공지사항 메뉴만 켜짐');
  T(w._click===0, '메뉴 click 은 안 함(자주 쓰는 메뉴 칩에 안 담기게)');
  T(!w.document.getElementById('poDue') && !w._calls.some(u=>/poDueSoon/.test(u)), '「입고 예정 발주」 창은 안 뜨고 묻지도 않음');
  T(w.sessionStorage.getItem('konetJustLogin')===null, '로그인 표식은 지움');
  w=shell({}); await tick(700);
  T(w._lf.length===0 && $(w,'#mShip').classList.contains('on'), '새로고침(표식 없음) → 그대로 납기출고현황표');
  w=shell({ justLogin:true, noNotice:true }); await tick(700);
  T(w._lf.length===0 && !!w.document.getElementById('poDue'), '공지사항 메뉴가 없는 셸 → 종전대로 창');
  w=shell({ justLogin:true, noLogiFrame:true }); await tick(700);
  T(!!w.document.getElementById('poDue'), 'logiFrame 이 없으면 → 종전대로 창');
  w=shell({}); T(typeof w.konetHomeNotice==='function', 'konetHomeNotice 노출');

  /* ② 기본 = 오늘 이후 전부 · 덜 들어온 것만 */
  w=page(); await tick(80);
  T(w._req.length===1 && /pastDays=30/.test(w._req[0]) && /incDone=N/.test(w._req[0]), '첫 조회 : 지난 30일까지 받음(알림용) · 끝난 것 빼고 : '+w._req[0]);
  T(JSON.stringify(seqs(w))===JSON.stringify([4,5,6,7]), '보이는 줄 = 오늘·2일·30일·400일 뒤(지난 것·끝난 것 없음) : '+seqs(w));
  const sum=$(w,'#hnPoSum').textContent;
  T(/오늘 이후 4건/.test(sum) && /오늘 1/.test(sum), '요약 : '+sum);
  T(/덜 들어온 것 1건 \(최근 30일\)/.test(sum) && $(w,'#hnPoSum a'), '지난 미입고 알림 1건(40일 전 것은 30일 밖 · 2일 전 것은 끝남) : '+sum);
  const hd=$$(w,'#hnPoBody .pd-d').map(e=>e.textContent);
  T(hd.length===4 && /오늘/.test(hd[0]) && /D-2/.test(hd[1]) && /D-30/.test(hd[2]) && /D-400/.test(hd[3]), '날짜 머리 : '+hd.join(' | '));
  T($(w,'#hnPoBody .pd-d.tdy') && $$(w,'#hnPoBody .pd-d.far').length===2, '오늘 색 · 8일 넘으면 흐린 꼬리표');
  T(/^\d{4}-\d{2}-\d{2}\(/.test(hd[0]), '날짜에 연도');
  const r4=$(w,'#hnPoBody .pd-i[data-seq="4"]').textContent;
  T(/담당 마스터 · 꼭/.test(r4) && /미입고/.test(r4) && !/외 2종/.test(r4), '줄 내용 : '+r4);
  /* 품목 전부 (「두건인데 한건을 표시됨」) */
  const its=$$(w,'#hnPoBody .pd-i[data-seq="4"] .pn.ls .it');
  T(its.length===3, '품목 3줄 다 보임 : '+its.length);
  T(its[0].querySelector('.nm').textContent==='오늘품목' && its[0].querySelector('.q').textContent==='270', '1줄 = 품목명 · 수량 : '+its[0].textContent);
  T(its[1].querySelector('.nm').textContent==='9904013148<둘째> 품목' && /^225 · 입고 125 · 남음 100$/.test(its[1].querySelector('.q').textContent), '2줄 = 부분 입고(입고 n · 남음 n) · 꺾쇠 글자 : '+its[1].textContent);
  T(its[1].querySelector('.nm .cd').textContent==='9904013148' && !its[0].querySelector('.nm .cd') && /^9904013148 /.test(its[1].querySelector('.nm').title), '품목코드 — 품목명 앞에(코드 없는 줄은 이름만) · 툴팁에도');
  T(its[2].classList.contains('fin') && /입고 끝/.test(its[2].textContent), '3줄 = 입고 끝 흐리게');
  T(/품목5/.test($(w,'#hnPoBody .pd-i[data-seq="5"] .pn').textContent) && !$(w,'#hnPoBody .pd-i[data-seq="5"] .pn.ls'), 'items 없으면(옛 서버) 종전 모양');
  T($(w,'#hnPoBody .pd-i[data-seq="7"] .vn').textContent==='<b>꺾쇠</b>', '거래처 꺾쇠는 글자로');
  /* 비고 = 첫 줄 상태 앞 (「비고를 미입고표시 앞으로 첫줄에」) */
  const kids=[...$(w,'#hnPoBody .pd-i[data-seq="4"]').children].map(e=>e.className.split(' ')[0]);
  T(JSON.stringify(kids)==='["no","vn","pn","rm","tg"]', '품목 여럿 = 품목 칸이 금액까지 걸침(합계는 그 안) : '+kids);
  const k6=[...$(w,'#hnPoBody .pd-i[data-seq="6"]').children].map(e=>e.className.split(' ')[0]);
  T(JSON.stringify(k6)==='["no","vn","pn","tq","am","rm","tg"]' && !$(w,'#hnPoBody .pd-i[data-seq="6"] .pn.mul') && !$(w,'#hnPoBody .pd-i[data-seq="6"] .it .a'), '품목 하나 = 종전 한 줄(합계수량·금액 칸 따로, 품목 금액 없음) : '+k6);
  /* 「한개 이상은 각각하고 합계표시」 */
  T($(w,'#hnPoBody .pd-i[data-seq="4"] .pn.ls.mul'), '품목 여럿 = mul');
  T(its.map(e=>e.querySelector('.t').textContent).join('|')==='270|225|10', '합계수량 칸에도 품목 수량 : '+its.map(e=>e.querySelector('.t').textContent));
  T(its.map(e=>e.querySelector('.a').textContent).join('|')==='500원|400원|100원', '품목마다 금액 : '+its.map(e=>e.querySelector('.a').textContent));
  const sm=$(w,'#hnPoBody .pd-i[data-seq="4"] .pn .sm');
  T(sm && /합계\s*3종/.test(sm.querySelector('.sl').textContent) && sm.querySelector('.tq').textContent==='10' && sm.querySelector('.am').textContent==='1,000원', '합계 줄 = 3종 · 합계수량 · 금액 : '+(sm&&sm.textContent));
  const hk=[...$(w,'#hnPoBody .pd-hd').children].map(e=>e.className+'='+e.textContent);
  T(JSON.stringify(hk)==='["no=발주일 · 번호","vn=거래처","pn=품목코드품목명","iq=수량","tq=합계수량","am=금액","rm=비고","tg=상태"]', '머리줄 8칸(두 개씩 갈라짐 · 품목 칸은 품목코드 | 품목명) : '+hk);
  T($(w,'#hnPoBody .pd-hd .pn .hcd').textContent==='품목코드' && $(w,'#hnPoBody .pd-hd .pn .hnm').textContent==='품목명', '머리줄 품목 칸 = 품목코드 | 품목명 두 조각');
  T($(w,'#hnPoBody .pd-i[data-seq="6"] .am').textContent==='1,000원' && $(w,'#hnPoBody .pd-i[data-seq="6"] .tq').textContent==='10', '합계수량 · 금액 따로(품목 하나)');
  T($(w,'#hnPoBody .pd-i[data-seq="4"] .rm').getAttribute('title')==='담당 마스터 · 꼭', '비고 툴팁에 전부');
  T($(w,'#hnPoBody .pd-i[data-seq="5"] .rm') && $(w,'#hnPoBody .pd-i[data-seq="5"] .rm').textContent==='', '비고가 없어도 칸은 있다(상태 제자리)');
  T(!$(w,'#hnPoBody .pd-sep'), '지난 것 안 볼 때는 구분 머리 없음');

  /* 알림 링크 → 지난 것 켬(다시 묻지 않음) */
  $(w,'#hnPoSum a').click(); await tick(40);
  T(w._req.length===1, '지난 것 켜기는 받은 자료로 다시 그림(서버 다시 안 감)');
  T(JSON.stringify(seqs(w))===JSON.stringify([2,4,5,6,7]), '지난 30일 미입고(2) + 오늘 이후 : '+seqs(w));
  T($$(w,'#hnPoBody .pd-sep').map(e=>e.textContent).join('|')==='지난 예정일 · 최근 30일|오늘 이후', '구분 머리 2');
  T(/3일 지남/.test($(w,'#hnPoBody .pd-d.late').textContent), '지난 날짜 꼬리표 : '+$(w,'#hnPoBody .pd-d.late').textContent);
  T(JSON.parse(w.localStorage.getItem('konetHnPo')).past===true, '고른 것 기억');

  /* 기간 바꾸기 → 다시 받음 */
  $(w,'#hnPastDays').value='all'; $(w,'#hnPastDays').dispatchEvent(new w.Event('change')); await tick(80);
  T(/pastDays=all/.test(w._req[w._req.length-1]), '전체 기간 조회 : '+w._req[w._req.length-1]);
  T(JSON.stringify(seqs(w))===JSON.stringify([1,2,4,5,6,7]), '40일 전 것까지 : '+seqs(w));

  /* 입고 끝난 것 포함 */
  $(w,'#hnDone').checked=true; $(w,'#hnDone').dispatchEvent(new w.Event('change')); await tick(80);
  T(/incDone=Y/.test(w._req[w._req.length-1]), '끝난 것 포함 조회');
  T(JSON.stringify(seqs(w))===JSON.stringify([1,2,3,4,5,8,6,7]), '끝난 것(3·8)도 날짜 차례로 : '+seqs(w));
  T(/입고 끝/.test($(w,'#hnPoBody .pd-i[data-seq="3"]').textContent) && $(w,'#hnPoBody .pd-i[data-seq="3"]').classList.contains('done'), '끝난 줄 표시');
  T($$(w,'#hnPoBody .pd-d.past').length===1 && $$(w,'#hnPoBody .pd-d.late').length===2, '지난 날짜 중 덜 들어온 것이 있는 날만 빨강(40일·3일 전) · 다 끝난 2일 전은 회색');
  /* 「도래 3일전것부터는 깜박깜박」 — D-3 이내·지났는데 덜 들어온 것만 */
  const soonRows=$$(w,'#hnPoBody .pd-i.soon').map(e=>Number(e.getAttribute('data-seq')));
  T(JSON.stringify(soonRows)===JSON.stringify([1,2,4,5]), '깜박 줄 = 지난 미입고(1·2)·오늘(4)·D-2(5), 끝난 3·D-5 끝난 8·한 달 뒤 6·7 은 아님 : '+soonRows);
  T($$(w,'#hnPoBody .pd-d.soon').length===4 && !$(w,'#hnPoBody .pd-d.past.soon'), '날짜 꼬리표 깜박 = 덜 들어온 날만(다 끝난 2일 전은 아님)');
  /* 「언제부터 깜박하는지 설정하게」 → 「db 설정으로」 → 「보여주기만 · 이동 안 하고 · 안내도 하지 말고 · 깜박임을 알림으로」 */
  T(!$(w,'#hnBlink') && !$(w,'#hnBlinkInfo').getAttribute('title') && /⚡ 알림 3일 전부터/.test($(w,'#hnBlinkInfo').textContent), '고르기 없음 · 툴팁 없음 · 「⚡ 알림 3일 전부터」(DB 에 값 없음 → 3) : '+$(w,'#hnBlinkInfo').textContent);
  { const n0=w._req.length; $(w,'#hnBlinkInfo').click(); await tick(30); T(w._req.length===n0 && w._patch.length===0, '눌러도 아무 일 없음(저장·이동 없음)'); }
  /* DB 값대로 표시·깜박 — 지난 것 보기·끝난 것 포함 켠 상태(pref)로 */
  const P={ past:true, days:'all', done:true };
  const soonOf=x=>JSON.stringify($$(x,'#hnPoBody .pd-i.soon').map(e=>+e.getAttribute('data-seq')));
  { const w2=page({ pref:P, setFunc:{ poBlinkDays:0 } }); await tick(80);
    T($(w2,'#hnBlinkTxt').textContent==='오늘만' && soonOf(w2)==='[1,2,4]', 'DB 0 = 「오늘만」 · 지난 미입고(1·2)·오늘(4) : '+soonOf(w2)); }
  { const w2=page({ pref:P, setFunc:{ poBlinkDays:7 } }); await tick(80);
    T($(w2,'#hnBlinkTxt').textContent==='7일 전부터' && soonOf(w2)==='[1,2,4,5]', 'DB 7 = 1·2·4·5(D-5 의 8 은 끝난 것) : '+soonOf(w2)); }
  { const w2=page({ pref:P, setFunc:{ poBlinkDays:-1 } }); await tick(80);
    T($(w2,'#hnBlinkTxt').textContent==='끄기' && $$(w2,'#hnPoBody .soon').length===0, 'DB -1 = 「끄기」 · 하나도 안 깜박'); }
  { const w2=page({ pref:P, setFunc:{ poBlinkDays:99 } }); await tick(80);
    T($(w2,'#hnBlinkTxt').textContent==='3일 전부터', '이상한 값 = 3'); }
  { const w4=page(); await tick(80); w4._db.func.poBlinkDays=7; const r0=w4._reload;
    w4.eval('_shownAt=0'); w4.konetShown(); await tick(60);
    T($(w4,'#hnBlinkTxt').textContent==='7일 전부터' && w4._reload>r0, '다시 보일 때 회사 설정도 새로 읽음(설정 화면에서 바꾼 값)'); }
  const sum2=$(w,'#hnPoSum').textContent;
  T(/오늘 이후 5건 \(덜 들어온 것 4\)/.test(sum2) && /지난 예정일\(전체 기간\) 3건 \(덜 들어온 것 2\)/.test(sum2), '요약(끝난 것 포함) : '+sum2);

  /* 기억한 것으로 다시 열기 */
  const pref=JSON.parse(w.localStorage.getItem('konetHnPo'));
  w=page({ pref }); await tick(80);
  T($(w,'#hnPast').checked && $(w,'#hnPastDays').value==='all' && $(w,'#hnDone').checked && /pastDays=all&incDone=Y/.test(w._req[0]), '다시 열면 고른 것 그대로 : '+w._req[0]);

  /* 실패 */
  w=page({ fail:true }); await tick(80);
  T(/읽지 못함/.test($(w,'#hnPoSum').textContent) && $(w,'#hnPoBody').innerHTML==='', '실패 안내');

  /* 줄 누르기 → 아무 일 없음(「상단 버튼 제공하니까」) · 이동은 [발주서 관리로] 만 */
  w=page({ parent:true }); await tick(80);
  $(w,'#hnPoBody .pd-i[data-seq="5"]').click(); await tick(300);
  T(!w._P._menu && w._P._opened.length===0 && !$(w,'#hnPoBody .pd-i[data-seq="5"]').getAttribute('title'), '줄 클릭 = 이동 없음 : '+w._P._menu+' / '+w._P._opened);
  $(w,'#hnGoPo').click(); await tick(300);
  T(w._P._menu===1 && w._P._opened.length===0, '[발주서 관리로] = 화면만');
  w=page(); await tick(80); $(w,'#hnGoPo').click(); await tick(50);
  T(w._alert.length===1, '셸 밖이면 안내');

  /* 다시 보일 때 */
  w=page(); await tick(80); const n0=w._req.length; w.konetShown(); await tick(30);
  T(w._req.length===n0, '3초 안에 다시 보이면 건너뜀');

  /* ③ 탭 · 공지사항 */
  w=page(); await tick(80);
  T($(w,'.hn-tab.on').getAttribute('data-tab')==='po' && $(w,'#hnPo').classList.contains('on') && !$(w,'#hnNt').classList.contains('on'), '처음은 입고예정 탭');
  T($(w,'#hnTabPoN').textContent==='4', '입고예정 탭 숫자 4 : '+$(w,'#hnTabPoN').textContent);
  T(w._nreq.length===1 && /noticeList/.test(w._nreq[0]), '공지도 같이 읽음(탭을 안 열어도 숫자가 보이게)');
  T($(w,'#hnTabNtN').textContent==='3' && $(w,'#hnTabNtNew').textContent==='NEW 2' && $(w,'#hnTabNtNew').style.display!=='none', '공지 탭 숫자 3 · NEW 2');
  $(w,'.hn-tab[data-tab="nt"]').click();
  T($(w,'#hnNt').classList.contains('on') && !$(w,'#hnPo').classList.contains('on') && w.localStorage.getItem('konetHnTab')==='nt', '공지 탭으로 · 기억');
  const order=$$(w,'#hnNtBody .nt-i').map(e=>+e.getAttribute('data-seq'));
  T(JSON.stringify(order)==='[3,2,1]', '내림차순 3·2·1 — 고정 공지도 날짜대로 : '+order);
  T($(w,'.nt-i[data-seq="1"] .pin') && $$(w,'.nt-i.unread').length===2 && $(w,'.nt-i[data-seq="3"] .new'), '고정 표시 · 안 읽음 NEW');
  T($(w,'.nt-i[data-seq="3"] .tt').textContent.indexOf('<i>최신</i>')>=0, '제목 꺾쇠는 글자로');
  /* 「번호부여」 — 보이는 차례로 전체 건수부터 거꾸로(최근이 큰 번호) */
  T($$(w,'#hnNtBody .nt-i .nt-h .no').map(e=>e.textContent).join(',')==='3,2,1' && $(w,'#hnNtBody .nt-hd .no').textContent==='번호', '번호 3,2,1 · 머리줄 「번호」');
  T(/✍ kim/.test($(w,'.nt-i[data-seq="2"] .wr').textContent), '작성자 이름 없으면 아이디');
  T(/공지 3건 · 안 읽음 2/.test($(w,'#hnNtSum').textContent), '공지 요약 : '+$(w,'#hnNtSum').textContent);
  /* 펼치기 → 본문 · 읽음 */
  w=page({ parent:true }); await tick(80); w.hnTab('nt');
  $(w,'.nt-i[data-seq="3"] .nt-h').click(); await tick(60);
  T($(w,'.nt-i[data-seq="3"]').classList.contains('open') && w._nreq.some(r=>/noticeGet.do {"noticeSeq":3}/.test(r)), '줄 누르면 펼침 + noticeGet(3)');
  T($(w,'#hnNtB3 .tx').textContent==='본문 3\n둘째 줄 <b>꺾쇠</b>' && !$(w,'#hnNtB3 .tx b'), '본문(줄바꿈 그대로 · 꺾쇠 글자) : '+JSON.stringify($(w,'#hnNtB3 .tx').textContent));
  T(/고침 2026-12-08 10:00/.test($(w,'#hnNtB3').textContent), '고친 때');
  T(!$(w,'.nt-i[data-seq="3"]').classList.contains('unread') && $(w,'#hnTabNtNew').textContent==='NEW 1' && w._badge===1, '읽음 처리 · 탭 NEW 1 · 셸 배지 새로');
  T(/읽음 2/.test($(w,'.nt-i[data-seq="3"] .rc').textContent), '읽은 수 +1');
  $(w,'.nt-i[data-seq="2"] .nt-h').click(); await tick(60);
  T($$(w,'.nt-i.open').length===1 && $(w,'.nt-i[data-seq="2"]').classList.contains('open'), '다른 줄을 열면 앞엣것은 닫힘');
  const nq0=w._nreq.length; $(w,'.nt-i[data-seq="3"] .nt-h').click(); await tick(40);
  T(w._nreq.length===nq0 && $(w,'#hnNtB3 .tx'), '이미 읽은 본문은 다시 안 물음');
  $(w,'.nt-i[data-seq="3"] .nt-h').click(); await tick(20);
  T($$(w,'.nt-i.open').length===0, '같은 줄을 다시 누르면 닫힘');
  $(w,'.nt-i[data-seq="3"] .nt-h').click(); await tick(20);
  $(w,'#hnNtB3 [data-nt="go"]').click(); await tick(300);
  T(w._P._ntMenu===1 && JSON.stringify(w._P._ntOpen)==='[3]', '[직원 공지 화면에서 열기] → 메뉴 · open_(3)');
  $(w,'#hnGoNt').click(); await tick(300);
  T(w._P._ntMenu===2 && w._P._ntOpen.length===1, '[직원 공지 화면으로] = 화면만');
  /* 기억한 탭 · 빈 목록 · 실패 */
  w=(function(){ const x=page({ notices:[] }); return x; })(); await tick(60);
  T(/게시 중인 공지가 없습니다/.test($(w,'#hnNtBody').textContent) && $(w,'#hnTabNtNew').style.display==='none' && $(w,'#hnTabNtN').textContent==='0', '공지 없음 안내');
  w=page({ ntFail:true }); await tick(60);
  T(/공지 실패/.test($(w,'#hnNtSum').textContent) && $(w,'#hnTabNtN').textContent==='!' && $(w,'#hnTabPoN').textContent==='4', '공지만 실패해도 입고예정은 그림');
  w=page({ fail:true }); await tick(60);
  T($(w,'#hnTabPoN').textContent==='!' && $(w,'#hnTabNtN').textContent==='3', '입고예정만 실패해도 공지는 그림');

  console.log((bad?'✗':'✓')+' sim_homeNotice : '+ok+' 통과'+(bad?' · '+bad+' 실패':''));
  process.exit(bad?1:0);
})();
