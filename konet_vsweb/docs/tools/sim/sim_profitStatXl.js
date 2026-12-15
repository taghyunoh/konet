// 이익현황(mangr/profitStat.jsp) 엑셀 꾸밈 시뮬 (2026-11-24 사용자 「체크메뉴 엑셀도 이전 엑셀형식으로」)
//   세 메뉴(gb=1·2·3) 모두 : 제목 · 조회기간 · 띠 · 하늘색 머리 · 노란 Total · % 서식 · 정수 수량 · [회사전체이익] 요약 · 값은 화면 셈(aoaOf)과 같다
//   실행 : NODE_PATH=<jsdom 있는 node_modules> node docs/tools/sim/sim_profitStatXl.js
const fs=require('fs'), path=require('path'); const { JSDOM }=require('jsdom');
const W=path.join(__dirname,'../../../src/main/webapp/');
const src=fs.readFileSync(W+'WEB-INF/jsp/main/mangr/profitStat.jsp','utf8').replace(/\r\n/g,'\n');
let bad=0, ok=0; const T=(c,m)=>{ if(c){ ok++; } else { bad++; console.log('✗ '+m); } };
const DATA=[
  { venCd:'V1', venNm:'우리푸드', mgrNm:'전원배', prodCd:'P1', prodNm:'용기A', spec:'300EA', makerNm:'가', packQty:10, saleAmt:100000, rtnAmt:0, costAmt:60000, saleQty:25, rtnQty:0, logiBase:100000, dcCd:'E100' },
  { venCd:'V1', venNm:'우리푸드', mgrNm:'전원배', prodCd:'P2', prodNm:'뚜껑B', spec:'', makerNm:'나', packQty:1, saleAmt:50000, rtnAmt:5000, costAmt:30000, saleQty:10.5, rtnQty:1, logiBase:0 },
  { venCd:'V2', venNm:'풍풍플라워', mgrNm:'마스터', prodCd:'P1', prodNm:'용기A', spec:'300EA', makerNm:'가', packQty:10, saleAmt:30000, rtnAmt:0, costAmt:40000, saleQty:3, rtnQty:0, logiBase:0 },
];
let EXTRA=[], NOPROD=null;   // EXTRA = 상품코드 없는 줄 등 덧붙일 자료 · NOPROD = /mangr/profitNoProd.do 응답(null = 주소 없음)
async function run(gb, oldServer){   // oldServer = byYm 을 모르는 옛 WAR 흉내(달별 묶음 없이 기간 합만 준다)
  const html=src.replace(/<%@[\s\S]*?%>/g,'').replace(/<%--[\s\S]*?--%>/g,'').replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet').replace(/<script src=[^>]*><\/script>/g,'')
               .replace(/<body[^>]*>/,'<body data-comp="(주)코네트">');
  const dom=new JSDOM(html,{ runScripts:'outside-only', url:'http://x/konet/mangr/profitStat.do?gb='+gb, pretendToBeVisual:true });
  const w=dom.window;
  w.__calls=[];
  // 서버 흉내 — byYm=Y 면 줄마다 ym 을 달아 «그 기간의 달마다» 같은 자료를 준다(2026-12-15 「한 번에 조회하도록」) · 옛 서버는 byYm 을 무시
  const monthsOf=(b)=>{ const m=/frDt=(\d{4})-(\d{2})-\d{2}&toDt=(\d{4})-(\d{2})/.exec(b), out=[]; let y=+m[1], mo=+m[2]; while(y<+m[3] || (y===+m[3] && mo<=+m[4])){ out.push(y+('0'+mo).slice(-2)); mo++; if(mo>12){ mo=1; y++; } } return out; };
  w.fetch=(u,o)=>{ const b=String(o&&o.body||''); if(/profitStatList/.test(u)) w.__calls.push(b);
    let res={ data:[] };
    if(/profitNoProd/.test(u)){ w.__np=(w.__np||0)+1; if(NOPROD===null) return Promise.reject(new Error('404')); res={ result:'OK', data:JSON.parse(JSON.stringify(NOPROD)) }; }
    const DATA2=DATA.concat(EXTRA);
    if(/profitStatList/.test(u)){
      if(/byYm=Y/.test(b) && !oldServer){ const rows=[]; monthsOf(b).forEach(ym=>JSON.parse(JSON.stringify(DATA2)).forEach(r=>{ r.ym=ym; rows.push(r); })); res={ result:'OK', byYm:'Y', data:rows, recv:[] }; }
      else res={ result:'OK', data:JSON.parse(JSON.stringify(DATA2)), recv:[{venCd:'V1',rcvAmt:7000,dcAmt:300}] };
    }
    return Promise.resolve({ json:()=>Promise.resolve(res) }); };
  w._alertBox=()=>{}; w._toast=()=>{};
  w.eval(fs.readFileSync(W+'assets/vendor/xlsx-js-style/xlsx.bundle.js','utf8'));
  let saved=null; w.XLSX.writeFile=(wb,nm)=>{ saved={wb,nm}; };
  const scr=[...src.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1].replace(/\$\{pageContext\.request\.contextPath\}/g,'/konet')).join('\n');
  w.eval(scr+'\n;window.__t={ excel:excel, aoaOf:aoaOf, totRowOf:totRowOf, printIt:printIt };');
  await new Promise(r=>setTimeout(r, gb>=4?120:20));
  if(gb>=4) w.__mon=w.eval('({ mons:_mons.map(function(m){ return m.ym+(m.part?"*":""); }), fr:document.getElementById("frDt").value, calls:window.__calls, head:document.getElementById("head").textContent, tot:document.querySelector("#body tr.tot").textContent, cnt:document.getElementById("cnt").textContent, ov:(document.getElementById("psOv")||{}).hidden, title:document.getElementById("ttl").textContent })');
  w.__t.excel();
  const nm=saved && saved.wb.SheetNames[0], ws=saved && saved.wb.Sheets[nm], a=w.__t.aoaOf();
  let ph=''; w.open=()=>({ document:{ write:(h)=>{ ph+=h; }, close(){} }, print(){} }); w.__t.printIt();
  return { w, ws, nm, file:saved&&saved.nm, a, html:ph };
}
(async()=>{
  // ── 거래처별 이익 ──
  let r=await run(1), ws=r.ws;
  T(r.nm==='거래처별기간이익' && /^거래처별기간이익_\d{8}-\d{8}\.xlsx$/.test(r.file), '거래처별 시트·파일 이름 : '+r.nm+' '+r.file);
  T(ws.A1.v==='[이익현황] 거래처별 기간이익' && ws.A1.s.font.bold && ws.A1.s.font.sz===16, '제목 굵게 16');
  T(/^조회기간 : \d{4}-\d{2}-01 ~ /.test(ws.A3.v), '조회기간 줄 : '+ws.A3.v);
  T(/~/.test(ws.A4.v) && ws.C4.v==='구분' && ws.E4.v==='이익현황 · 거래처별 기간이익' && /^출력일자 : /.test(ws.I4.v) && ws.M4.v==='(주)코네트', '띠 = 기간 · 구분 · 메뉴 · 출력일자 · 회사 : '+[ws.A4.v,ws.C4.v,ws.E4.v,ws.I4&&ws.I4.v,ws.M4&&ws.M4.v].join('|'));
  T(ws.A5.v==='#' && ws.B5.v==='거래처' && ws.M5.v==='할인액' && ws.B5.s.fill.fgColor.rgb==='DDEBF7', '칸 머리 13칸 하늘색');
  // 화면 셈과 같은 값 — aoaOf 첫 줄
  T(ws.B6.v===r.a[1][1] && ws.D6.v===r.a[1][3] && ws.J6.v===r.a[1][9], '값 = 화면 셈(aoaOf) 그대로');
  T(ws.H6.s.numFmt==='0.0%' && ws.K6.s.numFmt==='0.0%' && ws.D6.s.numFmt==='#,##0', '반품율·이익율 % 서식 · 금액 #,##0');
  const tr=6+r.a.length-1;   // Total 줄 번호(1부터)
  T(ws['A'+tr].v==='Total' && ws['B'+tr].v==='2곳' && ws['D'+tr].v===180000 && ws['L'+tr].v===7000 && ws['A'+tr].s.fill.fgColor.rgb==='FFE699', 'Total 줄 노랑 · 판매액 180,000 · 수금액 7,000 : '+(ws['A'+tr]&&ws['A'+tr].v));
  const neg=Object.keys(ws).find(k=>/^J\d+$/.test(k) && ws[k].v<0 && ws[k].s.font && ws[k].s.font.color);
  T(!!neg, '이익금 음수 = 빨강 글자(풍풍플라워 -10,000)');
  const sr=tr+2; T(ws['A'+sr].v==='[회사전체이익]' && ws['A'+(sr+1)].v==='판매액' && ws['A'+(sr+2)].v===180000 && ws['E'+(sr+2)].s.numFmt==='0.0%', '[회사전체이익] 요약 = 판매액 180,000 · 반품율 %');
  T(ws['!merges'].length>=6, '병합(제목·조회기간·띠·요약 제목)');
  // ── 상품별 이익 ──
  r=await run(2); ws=r.ws;
  T(r.nm==='상품별이익' && ws.A1.v==='[이익현황] 상품별 이익' && ws.B5.v==='상품코드' && ws.C5.v==='상품' && ws.U5.v==='이익율' && ws.B6.v==='P1' && ws.B6.s.alignment.horizontal==='center', '상품별 시트 21칸(상품코드 포함)');   // 2026-12-15 「상품별 이익 … 에도 상품코드 추가」
  { const t2=6+r.a.length-1; T(ws['A'+t2].v==='Total' && ws['C'+t2].v==='2품목' && ws['U'+t2].s.numFmt==='0.0%' && ws['H'+t2].v===38.5, 'Total = 상품 칸 아래 2품목 · 이익율 % · 판매합계 38.5 : '+ws['C'+t2].v+' '+ws['H'+t2].v); }
  T(/상품코드/.test(r.w.document.getElementById('head').textContent) && r.w.document.querySelector('#body tr').children.length===21 && r.w.document.querySelector('#body tr.tot').children.length===21, '화면 머리·줄·Total 21칸');
  const row105=Object.keys(ws).find(k=>/^H\d+$/.test(k) && ws[k].v===10.5);
  T(row105 && ws[row105].s.numFmt==='#,##0.##', '소수 수량(10.5)만 소수 서식');
  const rowInt=Object.keys(ws).find(k=>/^H\d+$/.test(k) && ws[k].v===28);
  T(rowInt && ws[rowInt].s.numFmt==='#,##0', '정수 수량(28) = #,##0 — 「28.」로 안 보이게');
  // ── 거래처별 상품별 이익 ──
  r=await run(3); ws=r.ws;
  T(r.nm==='거래처별상품별이익' && ws.A1.v==='[이익현황] 거래처별 상품별 이익' && ws.C5.v==='거래처' && ws.D5.v==='상품코드' && ws.E5.v==='상품' && ws.Q5.v==='이익율' && ws.D6.v==='P1', '거래처별 상품별 시트 17칸(상품코드 포함)');
  T(r.w.document.querySelector('#body tr').children.length===17 && r.w.document.querySelector('#body tr.tot').children.length===17, '화면 줄·Total 17칸');
  const t3=6+r.a.length-1; T(ws['A'+t3].v==='Total' && ws['C'+t3].v==='3줄' && ws['N'+t3].s.numFmt==='0.0%' && ws['G'+t3].v===180000, 'Total 3줄 · 반품율 % · 판매액 180,000');
  // ── 인쇄 = 엑셀과 같은 틀 (2026-11-24 「인쇄도 같은 형식으로」) ──
  for(const g of [1,2,3]){ const q=await run(g), h=q.html, ttl=['','거래처별 기간이익','상품별 이익','거래처별 상품별 이익'][g];
    T(h.indexOf('<h1>[이익현황] '+ttl+'</h1>')>=0 && /class="per">조회기간 : /.test(h), 'gb='+g+' 인쇄 제목·조회기간');
    T(/<tr class="band"><th colspan="2">[^<]*~/.test(h) && h.indexOf('>구분</th>')>=0 && h.indexOf('이익현황 · '+ttl)>=0 && /출력일자 : /.test(h) && h.indexOf('(주)코네트')>=0, 'gb='+g+' 인쇄 띠(기간·구분·메뉴·출력일자·회사)');
    T(h.indexOf('<tr class="tot"><td class="c">Total</td>')>=0 && h.indexOf('[회사전체이익]')>=0 && h.indexOf('물류비(차감) = ')>=0 && h.indexOf('thead{display:table-header-group}')>=0, 'gb='+g+' 인쇄 Total·회사전체이익·물류비 설명·머리 반복'); }
  { const q=await run(1); T(q.html.indexOf('<td class="neg">-10,000</td>')>=0 && q.html.indexOf('%</td>')>=0 && q.html.indexOf('<td class="c">1</td>')>=0, '인쇄 음수 빨강 · % 표시 · # 번호 가운데'); }
  // ── 거래처별 월별 이익 (2026-12-15 「헤더 202612, 202611 … 식으로 거래처별 월별 이익 추가」) — gb=4 : 달마다 한 번씩 조회 · 최근 달이 왼쪽 · 값 = 이익금 ──
  { const one=await run(1), p1=one.a[1][9], p2v=one.a[2][9];          // 한 기간의 거래처별 이익금(같은 가짜 자료가 달마다 온다)
    const q=await run(4), m=q.w.__mon, a=q.a, N=m.mons.length, now=new Date(), thisYm=now.getFullYear()+('0'+(now.getMonth()+1)).slice(-2);
    const d6=new Date(now.getFullYear(), now.getMonth()-5, 1), fr6=d6.getFullYear()+'-'+('0'+(d6.getMonth()+1)).slice(-2)+'-01', ym6=fr6.slice(0,4)+fr6.slice(5,7);
    T(m.title==='거래처별 월별 이익' && m.fr===fr6, '제목 · 검색일자 기본 = 최근 6개월(다섯 달 전 1일부터) : '+m.title+' '+m.fr);   // 2026-12-15 「거래처별도 6개월로」
    T(N===6 && m.calls.length===1 && /byYm=Y/.test(m.calls[0]) && m.calls[0].indexOf('frDt='+fr6)===0 && m.mons[0].replace('*','')===thisYm && m.mons[5].replace('*','')===ym6, '조회는 한 번(byYm=Y · 검색일자 그대로) · 달 6칸 · 최근 달이 왼쪽 : '+m.mons.join(',')+' / 호출 '+m.calls.length);   // 「한 번에 조회하도록」
    { const o=await run(4, true), mo=o.w.__mon;   // 옛 서버 — 응답에 byYm 이 없다 → 달마다 따로 부르는 예비 길
      T(mo.calls.length===1+6 && /byYm=Y/.test(mo.calls[0]) && mo.calls.slice(1).every(c=>!/byYm/.test(c)) && new Set(mo.calls.slice(1)).size===6, '옛 서버면 달마다 따로(1 + 6번 · 달마다 다른 기간) : '+mo.calls.length);
      T(o.a.length===a.length && o.a.every((r,i)=>r.join('|')===a[i].join('|')) && mo.ov===true, '예비 길의 표 = 한 번 조회의 표와 같다 · 진행 상자 거둠'); }
    T(a[0].slice(0,4).join('|')==='#|거래처|담당자|합계' && a[0][4]===thisYm && a[0].length===4+N, '머리 = # · 거래처 · 담당자 · 합계 · 달들 : '+a[0].join(','));
    T(a[1][1]==='우리푸드' && Math.abs(a[1][4]-p1)<1e-6 && Math.abs(a[1][3]-p1*N)<1e-6, '달 칸 = 그 달 이익금 · 합계 = 달들의 합 : '+a[1][4]+' / '+a[1][3]+' (기간 '+p1+')');
    T(Math.abs(a[2][4]-p2v)<1e-6 && a[2][4]<0, '둘째 거래처(적자)도 같은 셈 : '+a[2][4]);
    T(/^Total2곳/.test(m.tot) && m.cnt==='2건' && m.ov===true, 'Total 줄 · 2건 · 진행 상자는 거둠 : '+m.tot.slice(0,30)+' / '+m.cnt+' / '+m.ov);
    T(q.nm==='거래처별월별이익' && q.ws.A1.v==='[이익현황] 거래처별 월별 이익' && q.ws.D5.v==='합계' && q.ws.E5.v===thisYm, '엑셀 시트·제목·머리');
    const tr=6+a.length-1; T(q.ws['A'+tr].v==='Total' && Math.abs(q.ws['D'+tr].v-(p1+p2v)*N)<1e-6 && q.ws['E7'].s.font && q.ws['E7'].s.font.color.rgb==='C0392B', '엑셀 Total = 전 거래처 합 · 적자 칸 빨강');
    T(q.html.indexOf('<h1>[이익현황] 거래처별 월별 이익</h1>')>=0 && q.html.indexOf('<th>'+thisYm+'</th>')>=0 && q.html.indexOf('<tr class="tot"><td class="c">Total</td>')>=0, '인쇄 제목 · 달 머리 · Total');
    // 머리를 눌러 그 달로 정렬
    q.w.eval('sortBy("m'+thisYm+'")'); const b=q.w.__t.aoaOf(); T(b[1][1]==='우리푸드' && b[2][1]==='풍풍플라워', '달 머리 누르면 그 달 이익금 큰 순');
    q.w.eval('sortBy("m'+thisYm+'")'); const c=q.w.__t.aoaOf(); T(c[1][1]==='풍풍플라워', '다시 누르면 작은 순');
  }
  // ── 상품별 월별 이익 (2026-12-15 「상품별 월별 이익도 추가해줘요 기간을 6개월」) — gb=5 : 줄 = 상품(상품별 이익과 같은 묶음) ──
  { const two=await run(2), pA=two.a[1][19], pB=two.a[2][19];          // 상품별 이익의 이익금(용기A · 뚜껑B)
    const q=await run(5), m=q.w.__mon, a=q.a, N=m.mons.length;
    T(m.title==='상품별 월별 이익' && N===6 && m.calls.length===1, '제목 · 6개월 · 조회 한 번 : '+m.title+' '+N);
    T(a[0].slice(0,6).join('|')==='#|상품코드|상품|규격|제조사|합계' && a[0].length===6+6, '머리 = # · 상품코드 · 상품 · 규격 · 제조사 · 합계 · 달 6칸 : '+a[0].join(','));   // 상품코드 = 「상품별은 코드추가해줘」
    T(a.length===3 && a[1][1]==='P1' && a[1][2]==='용기A' && a[1][3]==='300EA' && a[1][4]==='가' && Math.abs(a[1][6]-pA)<1e-6 && Math.abs(a[1][5]-pA*6)<1e-6, '용기A(두 거래처 합) 코드 P1 · 달 칸 = 상품별 이익의 이익금 · 합계 = 6달 : '+a[1][6]+' / '+a[1][5]+' ('+pA+')');
    T(a[2][1]==='P2' && a[2][2]==='뚜껑B' && Math.abs(a[2][6]-pB)<1e-6, '뚜껑B(P2) 도 같은 셈 : '+a[2][6]);
    T(/^Total2품목/.test(m.tot) && m.cnt==='2건' && /상품코드/.test(m.head), 'Total 2품목 · 화면 머리에 상품코드 : '+m.tot.slice(0,30));
    T(q.nm==='상품별월별이익' && q.ws.A1.v==='[이익현황] 상품별 월별 이익' && q.ws.B5.v==='상품코드' && q.ws.F5.v==='합계' && q.ws.B6.v==='P1' && q.ws.B6.s.alignment.horizontal==='center' && q.ws.C6.s.alignment.horizontal==='left' && q.ws.E6.s.alignment.horizontal==='center' && q.ws.F6.s.numFmt==='#,##0', '엑셀 시트·제목·머리·정렬(코드 가운데 · 상품 왼쪽 · 제조사 가운데 · 합계 금액)');
    T(q.html.indexOf('<h1>[이익현황] 상품별 월별 이익</h1>')>=0 && q.html.indexOf('<tr class="tot"><td class="c">Total</td>')>=0, '인쇄 제목 · Total');
    T(q.w.eval('!document.getElementById("mkSel").hidden') && q.w.eval('document.getElementById("mkSel").options.length')===3, '제조사 고르기가 보인다(전체 + 2)');
    q.w.eval('document.getElementById("mkSel").value="나"; render();'); const b=q.w.__t.aoaOf(); T(b.length===2 && b[1][2]==='뚜껑B', '제조사로 거르면 그 상품만');
    q.w.eval('document.getElementById("mkSel").value=""; sortBy("cd");'); const c1=q.w.__t.aoaOf(); q.w.eval('sortBy("cd");'); const c2=q.w.__t.aoaOf();
    T(c1[1][1]==='P2' && c2[1][1]==='P1', '상품코드 머리를 누르면 코드순(내림 → 오름)');
  }
  // ── 거래처별 상품별 월별 이익 (2026-12-15 「거래처별 상품별 월별 이익도 추가해줘요」) — gb=6 : 줄 = 거래처 × 상품 ──
  { const three=await run(3), p=[1,2,3].map(i=>three.a[i][15]);         // 거래처별 상품별 이익의 이익금 3줄
    const q=await run(6), m=q.w.__mon, a=q.a;
    T(m.title==='거래처별 상품별 월별 이익' && m.mons.length===6 && m.calls.length===1, '제목 · 6개월 · 조회 한 번 : '+m.title);
    T(a[0].slice(0,7).join('|')==='#|담당자|거래처|상품코드|상품|규격|합계' && a[0].length===7+6, '머리 = # · 담당자 · 거래처 · 상품코드 · 상품 · 규격 · 합계 · 달 6칸 : '+a[0].join(','));
    T(a.length===4 && a[1][2]==='우리푸드' && a[1][3]==='P1' && a[1][4]==='용기A' && a[2][4]==='뚜껑B' && a[3][2]==='풍풍플라워', '줄 = 거래처 × 상품 3줄(거래처별 상품별 이익과 같은 차례) · 상품코드');
    T([1,2,3].every(i=>Math.abs(a[i][7]-p[i-1])<1e-6 && Math.abs(a[i][6]-p[i-1]*6)<1e-6), '달 칸 = 거래처별 상품별 이익의 이익금 · 합계 = 6달 : '+a[1][7]+','+a[2][7]+','+a[3][7]);
    T(/^Total3줄/.test(m.tot) && m.cnt==='3건', 'Total 3줄 : '+m.tot.slice(0,30));
    const tr=6+a.length-1; T(q.nm==='거래처별상품별월별이익' && q.ws.A1.v==='[이익현황] 거래처별 상품별 월별 이익' && q.ws.D5.v==='상품코드' && q.ws.G5.v==='합계' && q.ws['C'+tr].v==='3줄' && Math.abs(q.ws['G'+tr].v-(p[0]+p[1]+p[2])*6)<1e-6, '엑셀 시트·제목·머리(상품코드)·Total');
    T(q.html.indexOf('<h1>[이익현황] 거래처별 상품별 월별 이익</h1>')>=0 && q.html.indexOf('<tr class="tot"><td class="c">Total</td>')>=0, '인쇄 제목 · Total');
    q.w.eval('document.getElementById("mkSel").value="가"; render();'); const b=q.w.__t.aoaOf(); T(b.length===3 && b[1][4]==='용기A' && b[2][4]==='용기A', '제조사로 거르면 그 상품 줄만(두 거래처)');
  }
  // ── 상품코드 없는 줄 = 「미연결」 + 근거 툴팁 (2026-12-15 「해당 근거 팁으로 보여줘요」) ──
  { const np0=(await run(2)).w.__np||0; T(np0===0, '빈 코드 줄이 없으면 근거 조회를 부르지 않는다');
    EXTRA=[{ venCd:'V1', venNm:'우리푸드', mgrNm:'전원배', prodCd:'', prodNm:'비닐봉투손잡이(대),그린팩', spec:'', makerNm:'', packQty:0, saleAmt:73000, rtnAmt:0, costAmt:0, saleQty:1, rtnQty:0, logiBase:0 }];
    NOPROD=[{ src:'O', itemCd:'1000805147', itemNm:'비닐봉투손잡이(대),그린팩', cnt:5, amt:0, frDt:'20260730', toDt:'20260921' },
            { src:'S', itemCd:'1000805147', itemNm:'비닐봉투손잡이(대),그린팩', cnt:4, amt:292000, frDt:'20260731', toDt:'20260921' },
            { src:'S', itemCd:'9999', itemNm:'다른 품목', cnt:1, amt:100, frDt:'20260801', toDt:'20260801' }];
    for(const g of [2,3,5,6]){ const q=await run(g); await new Promise(r=>setTimeout(r,30));
      const td=q.w.document.querySelector('#body td.nocd'), tip=td?td.getAttribute('title'):'';
      T(td && td.textContent==='미연결' && q.w.__np===1, 'gb='+g+' 빈 코드 칸 = 「미연결」 · 근거 조회 한 번');
      T(/삼성 품목코드 1000805147/.test(tip) && /정산서 4줄 292,000원 \(2026-07-31 ~ 2026-09-21\)/.test(tip) && /출고 5줄 \(2026-07-30 ~ 2026-09-21\)/.test(tip) && !/9999/.test(tip) && /연결하면/.test(tip), 'gb='+g+' 툴팁 = 그 품목의 품목코드 · 정산서/출고 줄 수·금액·기간(다른 품목은 안 섞임)');
      const ci=q.a[0].indexOf('상품코드'), row=q.a.find(r=>r.indexOf('비닐봉투손잡이(대),그린팩')>=0); T(row && row[ci]==='', 'gb='+g+' 엑셀의 상품코드 칸은 빈 채 그대로'); }
    NOPROD=null; { const q=await run(2); await new Promise(r=>setTimeout(r,30)); const td=q.w.document.querySelector('#body td.nocd');
      T(td && /연결되지 않은 품목/.test(td.getAttribute('title')), '옛 서버(근거 주소 없음)면 일반 안내만'); }
    EXTRA=[]; NOPROD=null; }
  console.log((bad?'✗':'✓')+' sim_profitStatXl : 통과 '+ok+' · 실패 '+bad);
  process.exit(bad?1:0);
})();
