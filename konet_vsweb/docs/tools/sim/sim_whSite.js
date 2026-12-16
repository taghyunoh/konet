// 창고 관리(prod/whMng.jsp) — 사업장 묶음 시뮬 (2026-12-16 「본사 1A·1B·1C / 어비리 2A·2B·2C / 장서리 3A·3B·3C 명칭 및 코드 관리하게」)
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_whSite.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const W=path.join(__dirname,'../../../src/main/webapp/');
const src=fs.readFileSync(W+'WEB-INF/jsp/main/prod/whMng.jsp','utf8').replace(/\r\n/g,'\n');
let bad=0, ok=0; const T=(c,m)=>{ if(c){ ok++; } else { bad++; console.log('✗ '+m); } };
const WH=[
  { whCd:'WH1', whNm:'제1창고', defaultYn:'Y', sortOrd:10, useYn:'Y', siteNm:'', hqYn:'N' },
  { whCd:'1A', whNm:'본사 1A', defaultYn:'N', sortOrd:110, useYn:'Y', siteNm:'본사', hqYn:'Y' },
  { whCd:'1B', whNm:'본사 1B', defaultYn:'N', sortOrd:120, useYn:'N', siteNm:'본사', hqYn:'Y' },
  { whCd:'2A', whNm:'어비리 2A', defaultYn:'N', sortOrd:210, useYn:'Y', siteNm:'어비리', hqYn:'N' },
  { whCd:'3A', whNm:'장서리 3A', defaultYn:'N', sortOrd:310, useYn:'Y', siteNm:'장서리', hqYn:'N' } ];
let posts=[], saveReply='1';
async function boot(siteOk){
  const html=src.replace(/<%@[\s\S]*?%>/g,'').replace(/<%--[\s\S]*?--%>/g,'').replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet').replace(/<script src=[^>]*><\/script>/g,'');
  const dom=new JSDOM(html,{ runScripts:'outside-only', url:'http://x/konet/prod/whMng.do', pretendToBeVisual:true });
  const w=dom.window;
  w.fetch=(u,o)=>{ let body=o&&o.body; posts.push({ u, body });
    const list=JSON.parse(JSON.stringify(WH)).map(x=>{ if(!siteOk){ delete x.siteNm; delete x.hqYn; } return x; });
    const j=/whList/.test(u)?{ data:list, qty:{ WH1:500, '1A':30, '2A':7 }, siteOk:siteOk?'Y':'N' }:{ data:[] };
    return Promise.resolve({ ok:true, json:()=>Promise.resolve(j), text:()=>Promise.resolve(saveReply) }); };
  w._alertBox=(m)=>{ w.__alert=m; }; w._toast=(m)=>{ w.__toast=m; }; w._confirmBox=(o)=>{ o.onOk&&o.onOk(); };
  const scr=[...src.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1].replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet')).join('\n');
  w.eval(scr); await new Promise(r=>setTimeout(r,30));
  return w;
}
(async()=>{
  let w=await boot(true), d=w.document; const $$=s=>[...d.querySelectorAll(s)];
  const grp=$$('#whBody tr.sgrp').map(t=>t.textContent);
  T(grp.length===4 && /본사/.test(grp[0]) && /어비리/.test(grp[1]) && /장서리/.test(grp[2]) && /사업장 없음/.test(grp[3]), '사업장 묶음 = 본사 · 어비리 · 장서리 · (없음) 순 : '+grp.join(' / '));
  T(d.querySelector('#whBody tr.sgrp .hq') && /창고 2곳 \(사용 1\)/.test(grp[0]) && /현재고 합계 30/.test(grp[0]), '본사 머리 줄 = 본사 표시 · 창고 2곳(사용 1) · 현재고 30 : '+grp[0]);
  T($$('#whBody tr[data-cd]').length===5 && $$('#whBody .wsite').length===6 && $$('#whBody .whq').length===6, '창고 5줄 + 새 줄 · 줄마다 사업장·본사 칸');
  T(d.querySelector('#whBody tr[data-cd="1A"] .wsite').value==='본사' && d.querySelector('#whBody tr[data-cd="1A"] .whq').value==='Y' && d.querySelector('#whBody tr[data-cd="2A"] .whq').value==='N', '1A = 본사·본사 Y / 2A = N');
  T(d.getElementById('siteWarn').style.display==='none' && $$('#whGrid .scol').every(t=>t.style.display!=='none') && d.querySelectorAll('#siteList option').length===3, '사업장 칸 보임 · 안내 숨김 · 사업장 고르기 목록 3');
  T(d.querySelectorAll('#mvFrom optgroup').length===4 && d.querySelector('#mvFrom optgroup').label==='사업장 없음', '창고 이동 고르기 = 사업장별 묶음(사용 중인 창고만) : '+[...d.querySelectorAll('#mvFrom optgroup')].map(o=>o.label).join(','));
  // 자동 출고가 빠지는 창고 안내 (2026-12-16) — 기본창고(제1창고)가 본사 창고가 아니면 경고
  T(/빠지는 창고 : 제1창고/.test(d.getElementById('dcDefNote').textContent) && /본사 창고가 아닙니다/.test(d.getElementById('dcDefNote').textContent), '자동 출고 안내 = 기본창고 이름 · 본사 아님 경고 : '+d.getElementById('dcDefNote').textContent);
  // [삭제] (2026-12-16 「제거해주세요」) — 기본창고·재고 있는 창고에는 단추가 없고, 누르면 확인 뒤 /prod/whDelete.do
  T(!d.querySelector('#whBody tr[data-cd="WH1"] .wdel') && !d.querySelector('#whBody tr[data-cd="1A"] .wdel') && !!d.querySelector('#whBody tr[data-cd="1B"] .wdel') && !!d.querySelector('#whBody tr[data-cd="3A"] .wdel'), '삭제 단추 = 기본창고(WH1)·재고 있는 창고(1A)에는 없음 · 빈 창고(1B·3A)에만');
  posts=[]; w.eval("whDel(document.querySelector('#whBody tr[data-cd=\"1B\"] .wdel'))"); await new Promise(r=>setTimeout(r,30));
  { const p=posts.find(x=>/whDelete/.test(x.u)); T(p && JSON.parse(p.body).whCd==='1B' && posts.some(x=>/whList/.test(x.u)), '삭제 = 코드만 보내고 목록 다시 읽기 : '+(p&&p.body)); }
  // 저장 — 사업장·본사가 같이 간다
  posts=[]; const tr=d.querySelector('#whBody tr[data-cd="2A"]'); tr.querySelector('.wnm').value='어비리 2A동'; w.eval("whSave(document.querySelector('#whBody tr[data-cd=\"2A\"] button'))"); await new Promise(r=>setTimeout(r,20));
  { const p=posts.find(x=>/whSave/.test(x.u)); const b=p&&JSON.parse(p.body); T(b && b.whCd==='2A' && b.whNm==='어비리 2A동' && b.siteNm==='어비리' && b.hqYn==='N', '저장 = 코드·이름·사업장·본사 : '+(p&&p.body)); }
  // 한 사업장 안에서 본사 여부가 갈리면 막는다
  posts=[]; w.__alert=''; d.querySelector('#whBody tr[data-cd="1B"] .whq').value='N'; w.eval("whSave(document.querySelector('#whBody tr[data-cd=\"1B\"] button'))"); await new Promise(r=>setTimeout(r,20));
  T(!posts.some(x=>/whSave/.test(x.u)) && /본사 여부를 같게/.test(w.__alert), '같은 사업장인데 본사 여부가 다르면 저장 안 함 : '+w.__alert);
  // 새 창고 추가
  posts=[]; const nr=d.querySelector('#whBody tr[data-new]'); nr.querySelector('.wcd').value='2b'; nr.querySelector('.wnm').value='어비리 2B'; nr.querySelector('.wsite').value='어비리';
  w.eval("whSave(document.querySelector('#whBody tr[data-new] button'))"); await new Promise(r=>setTimeout(r,20));
  { const p=posts.find(x=>/whSave/.test(x.u)); const b=p&&JSON.parse(p.body); T(b && b.whCd==='2B' && b.siteNm==='어비리' && b.hqYn==='N' && b.useYn==='Y', '새 창고 = 코드 대문자 · 사업장 : '+(p&&p.body)); }
  // 서버가 사업장만 못 넣었다고 하면 알린다
  saveReply='SITE_SKIP'; w.__alert=''; w.eval("whSave(document.querySelector('#whBody tr[data-cd=\"3A\"] button'))"); await new Promise(r=>setTimeout(r,20));
  T(/사업장은 저장하지 못했습니다/.test(w.__alert), 'SITE_SKIP = 사업장 저장 못함 알림'); saveReply='1';
  // DB 스크립트 전(사업장 칸 없음) = 종전 모양
  w=await boot(false); d=w.document;
  T(!d.querySelector('#whBody tr.sgrp') && !d.querySelector('#whBody .wsite') && d.querySelectorAll('#whBody tr[data-cd]').length===5, '스크립트 전 = 묶음 줄·사업장 칸 없음 · 창고 5줄 그대로');
  T(d.getElementById('siteWarn').style.display!=='none' && [...d.querySelectorAll('#whGrid .scol')].every(t=>t.style.display==='none') && !d.querySelector('#mvFrom optgroup'), '스크립트 전 = 안내 보임 · 머리 칸 숨김 · 이동 고르기 평평');
  posts=[]; w.eval("whSave(document.querySelector('#whBody tr[data-cd=\"WH1\"] button'))"); await new Promise(r=>setTimeout(r,20));
  { const p=posts.find(x=>/whSave/.test(x.u)); const b=p&&JSON.parse(p.body); T(b && !('siteNm' in b) && !('hqYn' in b), '스크립트 전 저장 = 사업장 안 보냄(종전 그대로) : '+(p&&p.body)); }
  console.log((bad?'✗':'✓')+' sim_whSite : 통과 '+ok+' · 실패 '+bad);
  process.exit(bad?1:0);
})();
