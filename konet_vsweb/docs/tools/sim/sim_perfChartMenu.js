/* 매출 관리 ▸ 실적그래프(매출실적 · 정산실적) 메뉴 — 자리·이름·겹치는 이름 구분(data-favnm)·옛 이름 옮기기·메뉴 검색 (2026-12-08)
   node docs/tools/sim/sim_perfChartMenu.js   (jsdom 필요 — NODE_PATH 로 빌려 써도 된다) */
const fs=require('fs'); const {JSDOM}=require('jsdom');
const B=require('path').join(__dirname,'../../../src/main/webapp/');
let s=fs.readFileSync(B+'WEB-INF/jsp/main/admin/logistics_demo2.jsp','utf8').replace(/\r\n/g,'\n');
const a=s.indexOf('<div class="grp">매출 관리</div>'), b=s.indexOf('<div class="grp">직원관리</div>');
let side=s.slice(a,b).replace(/<%--[\s\S]*?--%>/g,'').replace(/<%[\s\S]*?%>/g,'').replace(/\$\{pageContext\.request\.contextPath\}/g,'');
const fl=s.slice(s.indexOf('  function favLabel(a){'), s.indexOf('  /* ☆ = 담기/빼기.'));
const dom=new JSDOM('<nav class="logi-side">'+side+'</nav><table><tr><td class="m">x</td><td>y</td></tr></table>',{runScripts:'outside-only',url:'http://localhost/'});
const w=dom.window; let ok=0,bad=0; function t(n,c){ if(c){ok++;} else {bad++; console.log('FAIL',n);} }
w.eval(fl+'; window.favLabel=favLabel; window.favFind=favFind;');
const d=w.document;
const sub=d.getElementById('sub-perfchart');
t('새 묶음 있음', !!sub && sub.previousElementSibling.classList.contains('has-sub'));
t('주메뉴 이름', w.favLabel(sub.previousElementSibling)==='실적그래프');
const items=[...sub.querySelectorAll('a.mi')];
t('서브 2개', items.length===2);
t('보이는 글자', items[0].textContent.replace('📈','')==='매출실적' && items[1].textContent.replace('📊','')==='정산실적');
t('매출실적 이름', w.favLabel(items[0])==='매출실적');
t('정산실적 구분 이름', w.favLabel(items[1])==='정산실적(그래프)');
t('정산실적 → 매출 관리 것', w.favFind('정산실적').getAttribute('data-key')==='settlePerf');
t('정산실적(그래프) → 그래프', w.favFind('정산실적(그래프)').getAttribute('data-key')==='settleChart');
t('매출실적 → 그래프', w.favFind('매출실적').getAttribute('data-key')==='salesChartTab');
t('낱개 메뉴는 없고 묶음 안에만', [...d.querySelectorAll('[data-key="salesChartTab"],[data-key="settleChart"]')].every(x=>x.parentElement.id==='sub-perfchart'));
t('키 하나씩', d.querySelectorAll('[data-key="salesChartTab"]').length===1 && d.querySelectorAll('[data-key="settleChart"]').length===1);
t('자리 = 매출 관리 안(매출마감 아래)', sub.parentElement.id==='sub-salesmng' && sub.previousElementSibling.previousElementSibling.getAttribute('data-key')==='closeSales' && !sub.nextElementSibling);
/* 옛 이름 옮기기 + 메뉴 검색 */
w.localStorage.setItem('konetLogiFav3', JSON.stringify(['매출 그래프','정산 그래프','정산실적']));
w.localStorage.setItem('konetLogiFavOrder2', JSON.stringify(['정산 그래프','매출내역']));
w.localStorage.setItem('konetLogiFavUse', JSON.stringify({'매출 그래프':3,'정산 그래프':2}));
d.body.insertAdjacentHTML('beforeend','<div id="favBar"><span id="favList"></span></div>');
let ms=fs.readFileSync(B+'asset/js/menu-search.js','utf8').replace('function build() {','window.__build = build; function build() {');
w.eval(ms);
t('고정 옮김', w.localStorage.getItem('konetLogiFav3')===JSON.stringify(['매출실적','정산실적(그래프)','정산실적']));
t('순서 옮김', w.localStorage.getItem('konetLogiFavOrder2')===JSON.stringify(['정산실적(그래프)','매출내역']));
const u=JSON.parse(w.localStorage.getItem('konetLogiFavUse')); t('횟수 옮김', u['매출실적']===3 && u['정산실적(그래프)']===2 && !u['매출 그래프']);
const list=w.__build();
const g=list.filter(m=>m.path.join('>').indexOf('실적그래프')>=0);
t('검색 목록 2', g.length===2);
t('검색 이름·경로', g[1].nm==='정산실적' && g[1].path.join('>')==='매출 관리>실적그래프');
t('검색 설명(그래프)', /그래프/.test(g[1].desc) && /그래프/.test(g[0].desc));
const p=list.find(m=>m.a.getAttribute('data-key')==='settlePerf'); t('매출 관리 정산실적 설명 그대로', p && /정산서 원본/.test(p.desc));
console.log('pass',ok,'fail',bad);
