// 출고 일마감(mangr/dayClose.jsp) — 본사 재고 · 본사 마감 후 재고 칸 시뮬 (2026-12-17 「현재고, 마감후재고 이후 추가 본사재고, 본사마감후재고」)
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_dayCloseHq.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const src=fs.readFileSync(path.join(__dirname,'../../../src/main/webapp/WEB-INF/jsp/main/mangr/dayClose.jsp'),'utf8').replace(/\r\n/g,'\n');
let ok=0, bad=0; const T=(c,m)=>{ if(c) ok++; else { bad++; console.log('✗ '+m); } };
const wait=(ms)=>new Promise(r=>setTimeout(r,ms||40));
async function boot(opt){
  const html=src.replace(/<%@[\s\S]*?%>/g,'').replace(/<%--[\s\S]*?--%>/g,'').replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet').replace(/<script[^>]*src=[^>]*><\/script>/g,'');
  const dom=new JSDOM(html,{ runScripts:'outside-only', url:'http://x/konet/mangr/dayClose.do', pretendToBeVisual:true }); const w=dom.window;
  w.fetch=(u)=>{ let j={ result:'OK' }, okk=true;
    if(/dayCloseList/.test(u)) j={ result:'OK', data:[ { dt:'20261217', closeYn:opt.closed?'Y':'N', oldYn:'N', poCnt:2, poQty:8 } ], fromDt:'20261214' };
    else if(/dayCloseDetail/.test(u)) j={ result:'OK', detail:[ { k:'PO', prodCd:'P1', prodNm:'품목1', qty:5, stk:20, lbl:'광주물류센터' }, { k:'PO', prodCd:'P2', prodNm:'품목2', qty:3, stk:-1, lbl:'평택물류센터' } ], gap:[] };
    else if(/whStockList/.test(u)){ if(opt.whFail) okk=false; j={ wh:[ {whCd:'1A',whNm:'본사 1A',hqYn:'Y',defaultYn:'Y'}, {whCd:'2A',whNm:'어비리 2A',hqYn:'N'} ], data:[ {prodCd:'P1',whCd:'1A',curQty:12}, {prodCd:'P1',whCd:'2A',curQty:8}, {prodCd:'P2',whCd:'1A',curQty:-1} ] }; }
    return Promise.resolve({ ok:okk, status:okk?200:500, json:()=>Promise.resolve(j) }); };
  w._alertBox=()=>{}; w._toast=()=>{}; w._confirmBox=()=>{};
  const scr=[...src.matchAll(/<script(?:\s+type="text\/javascript")?>([\s\S]*?)<\/script>/g)].map(m=>m[1].replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet')).join('\n');
  try{ w.eval(scr); }catch(e){ console.log('eval err '+e.message); }
  await wait(60); w.dtOpen('20261217'); await wait(80); return w;
}
(async()=>{
  let w=await boot({}), d=w.document;
  const heads=()=>[...d.querySelectorAll('#dtHead th')].map(t=>t.textContent);
  const rowOf=(cd)=>[...d.querySelectorAll('#dtBody tr')].find(tr=>[...tr.children].some(td=>td.textContent===cd));
  let H=heads(), i=H.indexOf('현재고'); 
  T(i>=0 && H[i+1]==='마감 후 재고' && H[i+2]==='본사재고' && H[i+3]==='본사 마감 후 재고', '발주현황표 탭 머리 = 현재고·마감 후·본사재고·본사 마감 후 : '+H.join('|'));
  let c=[...rowOf('P1').children].map(x=>x.textContent);
  T(c[i]==='20' && c[i+1]==='15' && c[i+2]==='12' && c[i+3]==='7', 'P1 = 현재고 20 · 마감 후 15 · 본사 12(어비리 8 제외) · 본사 마감 후 7 : '+c.slice(i).join('|'));
  c=[...rowOf('P2').children]; T(c[i+2].textContent==='-1' && c[i+3].textContent==='-4' && /dn/.test(c[i+3].className), 'P2 본사 -1 → 마감 후 -4 빨강 : '+c[i+3].outerHTML);
  T(/본사 1A/.test(rowOf('P1').children[i+3].getAttribute('title')||''), '본사 마감 후 말풍선에 본사 창고 이름');
  const tot=[...d.querySelectorAll('#dtBody tr.tot')][0]; T(tot && tot.children.length+ (+tot.children[0].colSpan-1) === H.length, '합계 줄 칸 수 = 머리 칸 수 : '+(tot&&tot.children.length)+'+'+(tot&&tot.children[0].colSpan)+' / '+H.length);
  // 품목별 탭
  d.getElementById('dtDiff').checked=false; w.dtTab('P'); await wait(); H=heads(); i=H.indexOf('현재고');   /* 「차이 있는 품목만」 기본 켬 → 끈다 */
  T(H[i+2]==='본사재고' && H[i+3]==='본사 마감 후 재고', '품목별 탭 머리에도 본사 두 칸');
  c=[...rowOf('P1').children].map(x=>x.textContent); T(c[i+2]==='12' && c[i+3]==='7', '품목별 P1 본사 12 · 7 : '+c.slice(i).join('|'));
  const ptot=[...d.querySelectorAll('#dtBody tr.tot')][0]; T(ptot && ptot.children.length-1+ptot.children[0].colSpan===H.length, '품목별 합계 줄 칸 수 = 머리 : '+(ptot.children.length-1+ptot.children[0].colSpan)+' / '+H.length);
  // 정산서 차이 탭(빈 목록) — 칸 수만
  w.dtTab('G'); await wait(); const ge=d.querySelector('#dtBody td.empty'); T(ge && +ge.colSpan===heads().length, '정산서 차이 빈 줄 colspan = 머리 : '+(ge&&ge.colSpan)+' / '+heads().length);
  // 이미 마감한 날 = 마감 후 = 현재고, 본사 마감 후 = 본사 재고
  w=await boot({ closed:true }); d=w.document; H=heads(); i=H.indexOf('현재고');
  c=[...rowOf('P1').children].map(x=>x.textContent); T(c[i+1]==='20' && c[i+2]==='12' && c[i+3]==='12', '마감한 날 = 더 빠질 것 없음 → 본사 마감 후 = 본사 12 : '+c.slice(i).join('|'));
  // 창고 재고 못 받음
  w=await boot({ whFail:true }); d=w.document; H=heads(); i=H.indexOf('현재고');
  c=[...rowOf('P1').children].map(x=>x.textContent); T(c[i]==='20' && c[i+1]==='15' && c[i+2]==='—' && c[i+3]==='—', '창고 재고 못 받으면 본사 두 칸 「—」, 나머지 그대로 : '+c.slice(i).join('|'));
  console.log((bad?'✗':'✓')+' sim_dayCloseHq '+ok+'/'+(ok+bad)); process.exit(bad?1:0);
})().catch(e=>{ console.log('✗ '+e.stack); process.exit(1); });
