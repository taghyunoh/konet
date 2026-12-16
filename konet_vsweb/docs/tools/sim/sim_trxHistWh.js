// 매입 전표 수정이력 — 줄 창고 (2026-12-16 사용자 「수정이력에 줄 창고도 남겨줘요」)
//   실행 : node docs/tools/sim/sim_trxHistWh.js   (jsdom — NODE_PATH 로 준다)
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const R=(p)=>fs.readFileSync(path.join(__dirname,'../../../',p),'utf8');
let ok=0, bad=0; const t=(name,c,info)=>{ if(c) ok++; else { bad++; console.log('✗ '+name+(info!==undefined?' — '+info:'')); } };
(async()=>{
  const dom=new JSDOM('<!DOCTYPE html><html><body></body></html>', { runScripts:'outside-only' }); const w=dom.window;
  const HIST=[ { seq:748, dt:'20261215', no:'0002', custCd:'001537', custNm:'부원KH', actionYn:'Y', totAmt:2065800, vk:'2026-12-16 15:00:00', vFrom:'2026-12-15 11:38:27', vUser:'K003', vTo:'2026-12-16 15:00:00', vToUser:'K003', cnt:2, qty:54, amt:2065800 },
               { seq:748, dt:'20261215', no:'0002', custCd:'001537', custNm:'부원KH', actionYn:'Y', totAmt:2065800, vk:'2026-12-16 15:10:00', vFrom:'2026-12-16 15:00:00', vUser:'K003', vTo:'2026-12-16 15:10:00', vToUser:'K003', cnt:3, qty:54, amt:2065800 },
               { seq:748, dt:'20261215', no:'0002', custCd:'001537', custNm:'부원KH', actionYn:'Y', totAmt:2065800, vk:'LIVE', vFrom:'2026-12-16 15:10:00', vUser:'K003', cnt:3, qty:54, amt:2065800 } ];
  const L=(vk,rowNo,cd,qty,x)=>Object.assign({ vk, rowNo, prodCd:cd, prodNm:'품'+cd, qty, unitPrice:100, totAmt:qty*110, trxGb:'매입' }, x||{});
  const LINES=[ L('2026-12-16 15:00:00',1,'A',24), L('2026-12-16 15:00:00',2,'B',30),
                L('2026-12-16 15:10:00',1,'A',14), L('2026-12-16 15:10:00',2,'A',10,{ whCd:'2A', whNm:'어비리 2A' }), L('2026-12-16 15:10:00',3,'B',30),
                L('LIVE',1,'A',14), L('LIVE',2,'A',10,{ whCd:'1B', whNm:'본사 1B' }), L('LIVE',3,'B',30,{ whCd:'3A', whNm:'장서리 3A' }) ];
  w.fetch=(u)=>Promise.resolve({ ok:true, json:()=>Promise.resolve(/trxEditHist/.test(u) ? { result:'OK', data:HIST } : { result:'OK', data:LINES }) });
  w.eval(R('src/main/webapp/asset/js/trx-hist.js'));
  w.konetTrxHist({ kind:'purch', title:'매입', single:true, seq:748, open:()=>{} });
  await new Promise(r=>setTimeout(r,60));
  const vers=[...w.document.querySelectorAll('#kthBody tr.ver')].map(x=>x.textContent), lns=[...w.document.querySelectorAll('#kthBody tr.ln')].map(x=>x.textContent);
  t('판 3개 · 줄 8개가 펼쳐진다', vers.length===3 && lns.length===8, vers.length+'/'+lns.length);
  t('등록 판 — 창고 표시 없음(전부 전표 창고)', !/창고/.test(vers[0]) && !/🏬/.test(lns[0]+lns[1]));
  t('수정 1 — 금액 같음 + 「창고 배정 바뀜」 + 「창고 지정 1줄」', /금액 같음/.test(vers[1]) && /창고 배정 바뀜/.test(vers[1]) && /창고 지정 1줄/.test(vers[1]), vers[1]);
  t('수정 1 — 나뉜 줄에 🏬 어비리 2A · 안 나뉜 줄엔 없음', /🏬 어비리 2A/.test(lns[3]) && !/🏬/.test(lns[2]) && !/🏬/.test(lns[4]), lns[3]);
  t('수정 2(지금 판) — 창고를 또 바꾸면 「창고 배정 바뀜」 + 「창고 지정 2줄」 · 줄에 본사 1B · 장서리 3A', /창고 배정 바뀜/.test(vers[2]) && /창고 지정 2줄/.test(vers[2]) && /🏬 본사 1B/.test(lns[6]) && /🏬 장서리 3A/.test(lns[7]), vers[2]);
  /* 창고가 안 바뀐 수정은 표시 없음 */
  const dom2=new JSDOM('<!DOCTYPE html><html><body></body></html>', { runScripts:'outside-only' }); const w2=dom2.window;
  const LN2=[ L('2026-12-16 15:00:00',1,'A',10,{ whCd:'2A', whNm:'어비리 2A' }), L('2026-12-16 15:10:00',1,'A',10,{ whCd:'2A', whNm:'어비리 2A' }), L('LIVE',1,'A',10,{ whCd:'2A', whNm:'어비리 2A' }) ];
  w2.fetch=(u)=>Promise.resolve({ ok:true, json:()=>Promise.resolve(/trxEditHist/.test(u) ? { result:'OK', data:HIST } : { result:'OK', data:LN2 }) });
  w2.eval(R('src/main/webapp/asset/js/trx-hist.js')); w2.konetTrxHist({ kind:'purch', title:'매입', single:true, seq:748, open:()=>{} });
  await new Promise(r=>setTimeout(r,60));
  const v2=[...w2.document.querySelectorAll('#kthBody tr.ver')].map(x=>x.textContent);
  t('창고 배정이 그대로인 수정 — 「바뀜」 없음 · 「창고 지정 1줄」은 판마다', v2.every(x=>!/창고 배정 바뀜/.test(x)) && v2.every(x=>/창고 지정 1줄/.test(x)), v2.join(' // '));
  /* 연결 */
  const xml=R('src/main/resources/egovframework/sqlmap/mapper/User_SQL.xml'), impl=R('src/main/java/egovframework/konet/user/service/impl/UserServiceImpl.java'), jsp=R('src/main/webapp/WEB-INF/jsp/main/mangr/purchaseReg.jsp');
  t('매퍼 — 모든 판의 줄 창고를 따로 읽는다(지워진 판 포함 · 창고 이름)', /id="selectPurchaseDtlWhHist"/.test(xml) && !/id="selectPurchaseDtlWhHist"[\s\S]{0,600}ACTION_YN/.test(xml.slice(xml.indexOf('id="selectPurchaseDtlWhHist"'), xml.indexOf('id="selectPurchaseDtlWh"'))));
  t('서비스 — 매입 이력 줄에 whCd·whNm 을 얹고 못 읽으면 창고 없이', /mapper\.selectPurchaseDtlWhHist\(p\)/.test(impl) && /r\.put\("whCd", w\.get\("whCd"\)\);/.test(impl));
  t('JSP — 캐시 판 번호', /trx-hist\.js\?v=20261216/.test(jsp));
  console.log((bad?'✗':'✓')+' sim_trxHistWh : 통과 '+ok+' · 실패 '+bad); process.exit(bad?1:0);
})();
