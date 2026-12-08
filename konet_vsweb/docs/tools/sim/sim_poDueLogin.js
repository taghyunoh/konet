/* 로그인 직후 「입고 예정 발주」 창 (2026-12-08 「발주서관리에서 입고예정일 등록하게 하고 로그인하면 입고예정일 3일전부터 팝업으로 발주정보 뜨게」)
   node docs/tools/sim/sim_poDueLogin.js   (jsdom 필요 — NODE_PATH 로 빌려 써도 된다)
   실제 asset/js/emp-badge.js 를 태운다. 서버는 가짜(/mangr/poDueSoon.do · ceoSchedList.do 만 답함) — 어느 줄이 오는지는 서버(SQL)가 정하고, 여기서는 창이 그것을 어떻게 보이는지만 본다 */
const fs=require('fs'), path=require('path');
const { JSDOM }=require('jsdom');
const js=fs.readFileSync(path.join(__dirname,'../../../src/main/webapp/asset/js/emp-badge.js'),'utf8');
const cl=fs.readFileSync(path.join(__dirname,'../../../src/main/webapp/asset/js/ceo-lines.js'),'utf8');
let ok=0, bad=0; function T(c,m){ if(c) ok++; else { bad++; console.log('✗ '+m); } }
function d8(off){ const d=new Date(); d.setDate(d.getDate()+off); return ''+d.getFullYear()+String(d.getMonth()+1).padStart(2,'0')+String(d.getDate()).padStart(2,'0'); }
const ROWS=[
  { poSeq:11, poDt:d8(-20), poNo:'0003', vendorNm:'지난상사',   mgrNm:'설재우', dueDt:d8(-2), totQty:60,  totAmt:3115200, remark:'늦는 중', lineCnt:1, remainSum:60, inSum:0,  firstNm:'<b>꺾쇠</b> 상품' },
  { poSeq:12, poDt:d8(-5),  poNo:'0001', vendorNm:'오늘상사',   mgrNm:'마스터', dueDt:d8(0),  totQty:100, totAmt:3630000, remark:'',        lineCnt:3, remainSum:40, inSum:60, firstNm:'종이용기 900cc' },
  { poSeq:13, poDt:d8(-1),  poNo:'0005', vendorNm:'사흘뒤상사', mgrNm:'',       dueDt:d8(3),  totQty:1234.5, totAmt:500, remark:'반드시 입고', lineCnt:1, remainSum:1234.5, inSum:0, firstNm:'숟가락' },
  { poSeq:14, poDt:d8(-1),  poNo:'0006', vendorNm:'같은날상사', mgrNm:'설재우', dueDt:d8(3),  totQty:5,   totAmt:100,    remark:'',        lineCnt:2, remainSum:5,  inSum:0,  firstNm:'젓가락' }
];
function make(o){ o=o||{};
  const dom=new JSDOM('<!doctype html><body><div class="logi-side">'+(o.noMenu?'':'<a class="mi" data-key="poReg" id="mPo">발주서 관리</a>')+'</div>'
    +(o.ceo?'<span id="ceoLateBadge"></span>':'')+'<iframe id="if-poReg"></iframe></body>',{ runScripts:'outside-only', pretendToBeVisual:true, url:'http://localhost/' });
  const w=dom.window; w._calls=[]; w._opened=[]; w._menu=0;
  if(o.justLogin) w.sessionStorage.setItem('konetJustLogin','1');
  if(o.skip) w.localStorage.setItem('konetPoDueSkip', o.skip);
  w.fetch=function(url,opt){ w._calls.push(url);
    if(/poDueSoon/.test(url)) return o.fail ? Promise.reject(new Error('x')) : Promise.resolve({ ok:true, json:()=>Promise.resolve({ data:(o.rows===undefined?ROWS:o.rows), today:d8(0), days:3 }) });
    if(/ceoSchedList/.test(url)) return Promise.resolve({ ok:true, json:()=>Promise.resolve({ data:[] }) });
    return Promise.resolve({ ok:true, json:()=>Promise.resolve({}) }); };
  w.setInterval=function(){ return 0; };
  const m=w.document.getElementById('mPo'); if(m) m.addEventListener('click', function(){ w._menu++; });
  const f=w.document.getElementById('if-poReg'); try{ f.contentWindow.poOpen=function(s){ w._opened.push(s); }; }catch(e){}
  w.eval(cl); w.eval(js);
  return w;
}
const tick=(ms)=>new Promise(r=>setTimeout(r,ms||30));
(async()=>{
  /* 직접 부르기 */
  let w=make(); w.konetPoDue(); await tick(); await tick();
  let box=w.document.getElementById('poDue'); T(!!box, '창이 뜬다'); let txt=box?box.textContent:'';
  T(/입고 예정 4건/.test(txt) && /오늘 1/.test(txt) && /예정일 지남 1건/.test(txt), '요약 줄 : '+(txt.match(/입고 예정 \d+건[^📋]{0,40}/)||''));
  const heads=[...w.document.querySelectorAll('#poDue .pd-d')].map(e=>e.textContent);
  T(heads.length===3, '날짜 묶음 3(지남 · 오늘 · D-3 — 같은 날 두 장은 한 묶음) : '+heads.length);
  T(/2일 지남/.test(heads[0]) && /오늘/.test(heads[1]) && /D-3/.test(heads[2]), '꼬리표 : '+heads.join(' | '));
  T(w.document.querySelector('#poDue .pd-d.late') && w.document.querySelector('#poDue .pd-d.tdy'), '지남 · 오늘 색 갈래');
  const iso=(x)=>x.slice(0,4)+'-'+x.slice(4,6)+'-'+x.slice(6,8);   /* 연도까지 (같은 날 「로그인창도 년도표시」) */
  T(heads[1].indexOf(iso(d8(0))+'(')===0 && heads[2].indexOf(iso(d8(3))+'(')===0, '날짜 머리에 연도 : '+heads[1]);
  T(w.document.querySelector('#poDue .pd-i .no').textContent===iso(d8(-20))+' 0003', '발주 번호에도 연도 : '+w.document.querySelector('#poDue .pd-i .no').textContent);
  const items=[...w.document.querySelectorAll('#poDue .pd-i')];
  T(items.length===4, '발주서 4줄');
  T(/종이용기 900cc 외 2종/.test(items[1].textContent) && /부분 입고/.test(items[1].textContent) && /남은 수량 40/.test(items[1].textContent), '부분 입고 줄 : '+items[1].textContent);
  T(/미입고/.test(items[0].textContent) && !/남은 수량/.test(items[0].textContent), '미입고 줄에는 남은 수량 없음');
  T(/3,630,000원/.test(items[1].textContent) && /1,234.5/.test(items[2].textContent), '금액 · 소수 수량');
  T(/담당 마스터/.test(items[1].textContent) && !/담당/.test(items[2].textContent), '담당 없으면 안 적음');
  T(/반드시 입고/.test(items[2].textContent), '비고');
  T(!box.querySelector('.pd-i b b') && /<b>꺾쇠<\/b> 상품/.test(items[0].textContent), '상품명 꺾쇠는 글자로(esc)');
  /* 줄 누르기 → 메뉴 + 그 발주서 */
  items[2].click(); await tick(300);
  T(!w.document.getElementById('poDue'), '줄을 누르면 창 닫힘');
  T(w._menu===1 && w._opened.length===1 && w._opened[0]===13, '메뉴 클릭 1 · poOpen(13) : '+w._menu+' / '+w._opened.join(','));
  /* [발주서 관리로] */
  w=make(); w.konetPoDue(); await tick(); await tick();
  w.document.querySelector('#poDue [data-pd="go"]').click(); await tick(300);
  T(w._menu===1 && w._opened.length===0 && !w.document.getElementById('poDue'), '[발주서 관리로] = 화면만');
  /* 닫기 · 바깥 · Esc */
  w=make(); w.konetPoDue(); await tick(); await tick();
  w.document.querySelector('#poDue .pd-cl').click(); T(!w.document.getElementById('poDue'), '[닫기]');
  T(w.localStorage.getItem('konetPoDueSkip')==null, '체크 없이 닫으면 표식 없음');
  w.konetPoDue(); await tick(); await tick();
  w.document.getElementById('poDue').click(); T(!w.document.getElementById('poDue'), '창 바깥');
  w.konetPoDue(); await tick(); await tick();
  w.document.querySelector('#poDue .pd-box').click(); T(!!w.document.getElementById('poDue'), '창 안 빈 곳은 안 닫힘');
  w.document.dispatchEvent(new w.KeyboardEvent('keydown',{ key:'Escape', bubbles:true })); T(!w.document.getElementById('poDue'), 'Esc');
  /* 오늘은 그만 보기 */
  w.konetPoDue(); await tick(); await tick();
  w.document.getElementById('poDueSkip').checked=true; w.document.querySelector('#poDue .pd-x').click();
  T(w.localStorage.getItem('konetPoDueSkip')===d8(0), '체크하고 닫으면 오늘 날짜');
  /* 없음 · 실패 · 메뉴 없음 = 조용히 */
  w=make({ rows:[] }); w.konetPoDue(); await tick(); await tick(); T(!w.document.getElementById('poDue'), '0건 = 창 없음');
  w=make({ fail:true }); w.konetPoDue(); await tick(); await tick(); T(!w.document.getElementById('poDue'), '조회 실패 = 창 없음');
  w=make({ noMenu:true }); w.konetPoDue(); await tick(); await tick(); T(!w.document.getElementById('poDue') && !w._calls.some(u=>/poDueSoon/.test(u)), '메뉴 없으면 묻지도 않음');
  /* 로그인 표식 */
  w=make(); await tick(700); T(!w.document.getElementById('poDue') && !w._calls.some(u=>/poDueSoon/.test(u)), '로그인 직후가 아니면(새로고침) 안 뜸');
  w=make({ justLogin:true }); await tick(700); T(!!w.document.getElementById('poDue'), '로그인 직후 = 뜸');
  T(w.sessionStorage.getItem('konetJustLogin')==null, '표식은 읽자마자 지움');
  w=make({ justLogin:true, skip:d8(0) }); await tick(700); T(!w.document.getElementById('poDue'), '오늘 그만 보기 = 안 뜸');
  w=make({ justLogin:true, skip:d8(-1) }); await tick(700); T(!!w.document.getElementById('poDue'), '어제 표식 = 다시 뜸');
  /* 대표자 일정 창과 같이 */
  w=make({ justLogin:true, ceo:true }); await tick(800);
  const c=w.document.getElementById('ceoWeek'), p=w.document.getElementById('poDue');
  T(!!c && !!p, '총괄관리자 = 두 창 다');
  const zi=(id)=>Number((w.document.getElementById(id+'Css').textContent.match(/z-index:(\d+)/)||[])[1]);
  T(zi('ceoWeek')>zi('poDue'), '일정 창이 위(z '+zi('ceoWeek')+' > '+zi('poDue')+')');
  w.document.dispatchEvent(new w.KeyboardEvent('keydown',{ key:'Escape', bubbles:true }));
  T(!w.document.getElementById('ceoWeek') && !!w.document.getElementById('poDue'), 'Esc 한 번 = 위의 일정 창만');
  w.document.dispatchEvent(new w.KeyboardEvent('keydown',{ key:'Escape', bubbles:true }));
  T(!w.document.getElementById('poDue'), 'Esc 두 번째 = 입고 예정 창');
  /* 일정 창만 「그만 보기」여도 입고 예정 창은 뜬다 */
  const w2=(function(){ const x=make({ ceo:true }); x.localStorage.setItem('konetCeoWeekSkip', d8(0)); return x; })();
  w2.sessionStorage.setItem('konetJustLogin','1'); w2.eval(js); await tick(800);
  T(!w2.document.getElementById('ceoWeek') && !!w2.document.getElementById('poDue'), '일정 창만 그만 보기 = 입고 예정 창은 뜸');
  console.log((bad?'FAIL':'OK')+' '+ok+'/'+(ok+bad)); process.exit(bad?1:0);
})();
