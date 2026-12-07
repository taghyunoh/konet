/* 직원 업무일지 — 여기서 작성 + 줄마다 진행 체크 시뮬 (2026-12-07)
   empWorkLog.jsp 를 통째로 올리고 서버(/emp/workLogList.do · /emp/wlList.do · /emp/wlSave.do)는 가짜로.
   쓰는 법 : node docs/tools/sim/sim_empWorkLogWrite.js   (jsdom 은 wnn_medcost 쪽 node_modules 를 빌린다 — docs/tools/check/README.md) */
const fs = require('fs'), path = require('path');
let JSDOM; try { JSDOM = require('jsdom').JSDOM; } catch (e) { JSDOM = require('C:/Users/user/git/winn/wnn_medcost/docs/tools/sim/node_modules/jsdom').JSDOM; }
const F = path.join(__dirname, '../../../src/main/webapp/WEB-INF/jsp/main/mangr/empWorkLog.jsp');
let src = fs.readFileSync(F, 'utf8').replace(/\r\n/g, '\n');
src = src.replace(/<%@[\s\S]*?%>/g, '').replace(/<%--[\s\S]*?--%>/g, '').replace(/\$\{pageContext\.request\.contextPath\}/g, '')
         .replace(/<script src="[^"]*"><\/script>/g, '').replace(/<link [^>]*>/g, '');

let pass = 0, failN = 0;
function ok(c, m) { if (c) { pass++; } else { failN++; console.log('  ✗ ' + m); } }

const TODAY = new Date(); const pad = n => (n < 10 ? '0' : '') + n;
const iso = d => d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
const T = iso(TODAY), Y = iso(new Date(TODAY.getFullYear(), TODAY.getMonth(), TODAY.getDate() - 1)), Y2 = iso(new Date(TODAY.getFullYear(), TODAY.getMonth(), TODAY.getDate() - 2));
const md = s => (+s.slice(5, 7)) + '/' + (+s.slice(8, 10));

function run(opt) {
  opt = opt || {};
  const dom = new JSDOM(src, { runScripts: 'outside-only', url: 'http://localhost:9071/emp/workLog.do', pretendToBeVisual: true });
  const w = dom.window, calls = [];
  let WL = (opt.wl || []).map(x => Object.assign({}, x)), seq = 100;
  w._alertBox = (m, o) => { calls.push({ alert: String(m) }); if (o && o.onOk) o.onOk(); };   /* 확인을 누른 셈 */
  w._confirmBox = (o) => { calls.push({ confirm: o.msg }); if (opt.confirm !== false && o.onOk) o.onOk(); else if (o.onCancel) o.onCancel(); };
  w._toast = (m) => { calls.push({ toast: String(m) }); };
  w.fetch = (url, init) => {
    const b = JSON.parse(init.body || '{}'); calls.push({ url, body: b });
    let r;
    if (url.endsWith('/emp/workLogList.do')) r = { result: 'OK', me: 'K003', master: opt.master ? 'Y' : 'N', list: opt.msgs || [], rooms: [{ roomSeq: 1, roomGb: 'G', roomNm: '전체방', dispNm: '전체방' }] };
    else if (url.endsWith('/emp/wlList.do')) {
      if (opt.noTable) r = { result: 'FAIL', noTable: 'Y', message: '업무일지 표(TBL_EMP_WORKLOG)가 아직 없습니다' };
      else r = { result: 'OK', me: 'K003', meNm: '설재우', master: opt.master ? 'Y' : 'N', list: WL.filter(x => x.workDt >= b.frDt && x.workDt <= b.toDt).map(x => Object.assign({}, x)) };
    } else if (url.endsWith('/emp/wlSave.do')) {
      if (opt.saveFail) r = { result: 'FAIL', message: '저장 실패(시험)' };
      else {
        const OW = b.userId || 'K003'; let cur = WL.filter(x => x.userId === OW && x.workDt === b.workDt)[0];
        if (cur) { if (!b.content) { WL = WL.filter(x => x !== cur); r = { result: 'OK', deleted: 'Y', wlSeq: cur.wlSeq }; } else { cur.content = b.content; cur.updDttm = T + ' 18:50:00'; r = { result: 'OK', wlSeq: cur.wlSeq }; } }
        else if (b.content) { cur = { wlSeq: ++seq, userId: OW, userNm: OW === 'K003' ? '설재우' : OW === 'K001' ? '강인성' : OW, workDt: b.workDt, content: b.content, regDttm: T + ' 18:50:00', updDttm: '' }; WL.push(cur); r = { result: 'OK', wlSeq: cur.wlSeq }; }
        else r = { result: 'OK', deleted: 'Y' };
      }
    } else r = { result: 'FAIL', message: '?' };
    return Promise.resolve({ ok: true, json: () => Promise.resolve(JSON.parse(JSON.stringify(r))) });
  };
  const code = [...src.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]).join('\n');
  w.eval(code);
  return { w, d: w.document, calls, get WL() { return WL; } };
}
const tick = (n) => new Promise(r => setTimeout(r, n || 30));
/* 일지 내용(HTML 또는 옛 글자) → 보이는 줄 글자 */
const L = (S, c) => S.w.schedLines(S.w.wlHtml(c)).lines.map(l => l.txt);
const edLines = (S) => L(S, S.d.getElementById('ed').innerHTML);
function type(S, html) { S.d.getElementById('ed').innerHTML = html; S.w.edTouched(); }

(async () => {
  const msgs = [
    { msgSeq: 1, roomSeq: 1, userId: 'K003', userNm: '설재우', msgTxt: md(Y2) + '\n1. 적정 재고 확인\n2. 삼성 정산 업로드 완료\n3. 이호준 발주', regDttm: Y2 + ' 09:00:00' },
    { msgSeq: 2, roomSeq: 1, userId: 'K005', userNm: '전원배', msgTxt: md(T) + '\n1. 삼성 배송건 출력\n2. 택배', regDttm: T + ' 09:10:00' },
    { msgSeq: 3, roomSeq: 1, userId: 'K003', userNm: '설재우', msgTxt: md(Y) + '\n1. 옛 메신저 줄', regDttm: Y + ' 09:00:00' }
  ];
  const wl = [
    { wlSeq: 11, userId: 'K003', userNm: '설재우', workDt: Y, content: '피킹 및 창고정리 완료\n콘테이너 작업\n용인센터 납품 취소', regDttm: Y + ' 08:00:00', updDttm: '' },   /* 첫 판 글자 일지 */
    { wlSeq: 12, userId: 'K001', userNm: '강인성', workDt: T, content: '<div>창고</div><div>1. <b>택배 피킹</b></div><div>2. <span style="color:#c0392b">출고 정리</span> 완료</div>', regDttm: T + ' 08:00:00', updDttm: '' }   /* 편집기 일지 */
  ];

  console.log('① 두 원천을 합쳐 격자');
  let S = run({ msgs, wl }); await tick(60);
  ok(S.d.getElementById('emp').value === '', '처음 열면 직원 = 「전체」(일반 직원도) — ' + S.d.getElementById('emp').value);
  ok(/설재우 \(나\)/.test(S.d.getElementById('emp').innerHTML), '직원 칸에 (나) 표시');
  ok(/택배 피킹/.test(S.d.getElementById('gBody').innerHTML) && /피킹 및 창고정리/.test(S.d.getElementById('gBody').innerHTML), '처음 격자 = 전체 직원');
  S.w.load(); await tick(60);
  ok(S.d.getElementById('emp').value === '', '다시 조회해도 「전체」 그대로');
  S.d.getElementById('emp').value = ''; S.w.render(); S.w.load(); await tick(60);
  ok(S.d.getElementById('emp').value === '', '「전체」로 바꾸면 조회해도 전체 그대로');
  let E = run({ msgs: [], wl: [] }); await tick(60);
  ok(E.d.getElementById('emp').value === '' && /value="K003"/.test(E.d.getElementById('emp').innerHTML), '내 일지가 없어도 직원 칸에서 나를 고를 수 있다');
  let M = run({ msgs: msgs.filter(m => m.userId !== 'K003'), wl: wl.filter(x => x.userId !== 'K003'), master: true }); await tick(60);
  ok(M.d.getElementById('emp').value === '' && !/\(나\)/.test(M.d.getElementById('emp').innerHTML) && !/value="K003"/.test(M.d.getElementById('emp').innerHTML), '마스터 = 직원 칸 「전체」 · 나를 안 띄움');
  /* ★마스터는 보기만 · 직원 선택과 상관없이 누구든 본다 — 격자·직원별·달력 (2026-12-07 사용자 「마스터는 보기만」 · 「아무나 볼 수 있게 직원 선택 상관없이 — 격자/직원별/내일지」) */
  /* 달력은 마스터도 직원을 골라야 본다 (같은 날 사용자 「내 일지 작성 직원 선택하고 보게 · 마스터도 직원 선택하고 보게」) */
  let mc = M.calls.length; M.w.tab('write'); await tick(60);
  ok(M.calls.slice(mc).some(c => c.alert && /직원.*먼저 고르세요/.test(c.alert)) && M.d.getElementById('writeWrap').style.display === 'flex', '마스터 「전체」 = 달력 탭 들어가며 「직원을 먼저 고르세요」');
  ok(!/택배 피킹/.test(M.d.getElementById('cal').innerHTML) && /직원을 고르세요/.test(M.d.getElementById('calSum').innerHTML), '마스터 「전체」 달력 = 비어 있음 · 달력 줄 「직원을 고르세요」');
  mc = M.calls.length; M.w.calOpen(T); await tick(40);
  ok(M.calls.slice(mc).some(c => c.alert && /직원.*먼저 고르세요/.test(c.alert)) && !M.d.getElementById('wPop').classList.contains('on'), '마스터 「전체」 날짜 칸 → 알림 · 쓰기 창 안 열림');
  M.d.getElementById('emp').value = 'K001'; mc = M.calls.length; M.w.empChg(); await tick(60);
  { const ch = M.d.getElementById('cal').innerHTML; ok(!M.calls.slice(mc).some(c => c.alert) && /강인성/.test(M.d.getElementById('calSum').innerHTML) && /보기만/.test(M.d.getElementById('calSum').innerHTML) && /택배 피킹/.test(ch) && !/피킹 및 창고정리/.test(ch) && ch.indexOf('ckTog(') < 0 && ch.indexOf('msgTog(') < 0, '직원 고르면 그 직원 달력만 · 보기만(네모 없음)'); }
  mc = M.calls.length; M.w.calOpen(T); await tick(40);
  ok(!M.calls.slice(mc).some(c => c.alert) && !M.d.getElementById('wPop').classList.contains('on'), '직원 고른 뒤 날짜 칸 → 고르기만 · 쓰기 창 안 열림');
  M.d.getElementById('emp').value = ''; mc = M.calls.length; M.w.empChg(); await tick(40);
  ok(M.calls.slice(mc).some(c => c.alert && /직원.*먼저 고르세요/.test(c.alert)), '달력 탭에서 「전체」로 되돌리면 알림');
  M.d.getElementById('emp').value = 'K001'; M.w.empChg(); await tick(40);
  mc = M.calls.length; M.w.calCarry(); await tick(40);
  ok(M.calls.slice(mc).some(c => c.alert && /본인 계정/.test(c.alert)) && !M.calls.slice(mc).some(c => c.alert && /보기만 합니다/.test(c.alert)), '[미완료 가져오기] → 「각 직원이 본인 계정으로」(첫 줄 「보기만 합니다」 없음)');
  M.w.tab('grid'); M.d.getElementById('emp').value = ''; M.w.render(); await tick(10);
  { const gh = M.d.getElementById('gBody').innerHTML; ok(gh.indexOf('ckTog(') < 0 && gh.indexOf('msgTog(') < 0 && gh.indexOf('empNeed(') < 0, '마스터 「전체」 격자 = 누를 네모 없음'); }
  M.d.getElementById('emp').value = 'K001'; M.w.empChg(); await tick(10);
  { const gh = M.d.getElementById('gBody').innerHTML; ok(gh.indexOf('ckTog(') < 0 && gh.indexOf('msgTog(') < 0 && !/class="cb on/.test(gh), '마스터가 직원을 골라도 네모를 못 누른다'); }
  mc = M.calls.length; M.w.pick('K001', T); await tick(40);
  ok(!M.d.getElementById('wPop').classList.contains('on') && M.calls.slice(mc).some(c => c.toast && /본인 계정/.test(c.toast)), '마스터 격자 칸 → 안내 토스트 · 창 안 열림');
  mc = M.calls.length; M.w.ckTog(null, 12, 1); M.w.msgTog('K001', T, 0, 'grid'); M.w.wFor('K001', T); await tick(60);
  ok(!M.calls.slice(mc).some(c => c.url && c.url.endsWith('/emp/wlSave.do')) && !M.d.getElementById('wPop').classList.contains('on'), '마스터가 ckTog·msgTog·wFor 를 불러도 저장·창 없음');
  M.d.getElementById('emp').value = ''; mc = M.calls.length; M.w.tab('emp'); await tick(10);
  { const eh = M.d.getElementById('eBody').innerHTML; ok(!M.calls.slice(mc).some(c => c.alert) && /전체 직원/.test(M.d.getElementById('eTitle').textContent) && /class="enm">강인성/.test(eh) && /택배 피킹/.test(eh), '마스터 직원별 「전체」 = 알림 없이 모든 직원(이름 표시)'); }
  { const eh = M.d.getElementById('eBody').innerHTML; ok(eh.indexOf('ckTog(') < 0 && eh.indexOf('msgTog(') < 0, '마스터 직원별 = 누를 네모 없음'); }
  { const gh = S.d.getElementById('gBody').innerHTML; ok(gh.indexOf('ckTog(') < 0 && gh.indexOf("empNeed('K003')") >= 0 && gh.indexOf("empNeed('K001')") < 0, '일반 직원 「전체」 = 내 줄 네모는 메시지 · 남의 줄은 못 누름');
    const ac = S.calls.length; S.w.empNeed('K003'); ok(S.calls.slice(ac).some(c => c.alert && /설재우/.test(c.alert)) && S.d.getElementById('emp').value === 'K003', '메시지의 [설재우 님 고르기] = 직원 칸이 나로'); S.d.getElementById('emp').value = ''; S.w.empChg(); }
  S.d.getElementById('emp').value = 'K003'; S.w.empChg(); await tick(10);
  const gbMine = S.d.getElementById('gBody').innerHTML;
  S.d.getElementById('emp').value = ''; S.w.empChg(); await tick(10);
  const gb =S.d.getElementById('gBody').innerHTML;
  ok(S.calls.some(c => c.url && c.url.endsWith('/emp/wlList.do')), 'wlList 를 부른다');
  ok(/피킹 및 창고정리/.test(gb) && !/옛 메신저 줄/.test(gb), '같은 직원·날짜는 작성 일지가 메신저를 덮는다');
  ok(/적정 재고 확인/.test(gb) && /💬 메신저/.test(gb), '작성 일지 없는 칸은 메신저 일지(💬)');
  ok(/class="cb on late"/.test(gbMine), '나를 고르면 지난 날짜 미완료 네모 = 누를 수 있고 주황(late)');
  ok(/미완료 1/.test(gb), '지난 날짜 미완료 배지');
  ok(/<b>택배 피킹<\/b>/.test(gb) && /color:\s*#c0392b|color:\s*rgb\(192,\s*57,\s*43\)/.test(gb), '편집기 서식(굵게·글자색)이 격자에도');
  ok(/class="ln lN hd"[^>]*><span class="cb nb">/.test(gb) && /창고/.test(gb), '번호 없는 줄 = 묶음 머리(네모 없음)');
  const kangLn = [...S.d.querySelectorAll('#gBody .ln')].filter(e => /택배 피킹|출고 정리/.test(e.textContent));
  ok(kangLn.length === 2 && kangLn.every(e => !e.querySelector('.cb.on')), '남의 일지 네모는 못 누른다');
  ok(/2<small>\/ 4줄/.test(S.d.getElementById('kDone').innerHTML), '완료 KPI = 완료 2 / 4줄(묶음 머리 뺌) — got ' + S.d.getElementById('kDone').innerHTML);
  ok(/class="ln lY"[^]*삼성 정산 업로드/.test(gb), '메신저 줄 끝 「완료」 도 ✔');

  console.log('② 네모 누르기 → 즉시 저장 · 순서 · 실패 되돌림');
  S.d.getElementById('emp').value = 'K003'; S.w.empChg();
  S.calls.length = 0;
  S.w.ckTog(null, 11, 1); S.w.ckTog(null, 11, 1);   /* － → 완료 → 취소 */
  await tick(60);
  const saves = S.calls.filter(c => c.url && c.url.endsWith('/emp/wlSave.do'));
  ok(saves.length === 2, '두 번 누르면 저장 두 번 — got ' + saves.length);
  ok(saves.length === 2 && L(S, saves[1].body.content)[1] === '콘테이너 작업 취소', '마지막 저장 = 취소 — ' + (saves[1] && saves[1].body.content));
  ok(saves.length === 2 && L(S, saves[0].body.content).length === 3 && L(S, saves[0].body.content)[0] === '피킹 및 창고정리 완료', '옛 글자 일지 → 줄마다 div 로 저장, 다른 줄은 그대로');
  ok(saves.length && saves[0].body.workDt === Y, '저장 날짜 = 그 일지 날짜');
  S.w.ckTog(null, 12, 1); await tick(30);
  ok(!S.calls.some(c => c.url && c.url.endsWith('/emp/wlSave.do') && c.body.content.indexOf('택배 피킹') >= 0), '남의 일지는 눌러도 저장 안 함');
  /* 편집기 일지 — 서식 안 깨고 끝 글자만 */
  let K = run({ msgs, wl: wl.map(x => Object.assign({}, x, { userId: 'K003', userNm: '설재우' })) }); await tick(60); K.d.getElementById('emp').value = 'K003'; K.w.empChg();
  K.calls.length = 0; K.w.ckTog(null, 12, 1); await tick(60);
  const ks = K.calls.filter(c => c.url && c.url.endsWith('/emp/wlSave.do'))[0];
  ok(ks && /<b>택배 피킹 완료<\/b>/.test(ks.body.content) && /<span style="color:\s*(#c0392b|rgb\(192, 57, 43\));?">출고 정리<\/span> 완료/.test(ks.body.content), '서식 그대로 · 그 줄 끝에만 「 완료」 — ' + (ks && ks.body.content));
  K.calls.length = 0; K.w.ckTog(null, 12, 0); await tick(60);
  const ks2 = K.calls.filter(c => c.url && c.url.endsWith('/emp/wlSave.do'));
  ok(ks2.length === 0, '묶음 머리(상태 없음)는 눌러도 아무 일 없음');
  let F2 = run({ msgs, wl, saveFail: true }); await tick(60); F2.d.getElementById('emp').value = 'K003'; F2.w.empChg();
  F2.w.ckTog(null, 11, 1); await tick(60);
  ok(F2.w.WLS.filter(x => x.wlSeq === 11)[0].content === wl[0].content, '저장 실패면 되돌린다');
  ok(F2.calls.some(c => c.alert && /저장 실패/.test(c.alert)), '실패 알림');

  console.log('③ 격자 칸 누르기 (아래 상세 없음)');
  S.w.pick('K003', Y); await tick(40);
  ok(S.d.getElementById('wPop').classList.contains('on') && S.d.getElementById('wDate').value === Y, '내 일지 칸 → 그 날 쓰기 창');
  ok(S.d.getElementById('dtl').className.indexOf('on') < 0, '아래 상세 칸은 안 열린다');
  S.w.wClose(true);
  S.w.pick('K003', Y2); await tick(40);
  ok(S.d.getElementById('wPop').classList.contains('on') && S.d.getElementById('wMsgBtn').style.display !== 'none', '내 메신저 일지 칸 → 쓰기 창 + [📥 메신저 일지 넣기]');
  S.w.wClose(true);
  let pc = S.calls.length; S.w.pick('K005', T); await tick(20);
  ok(!S.d.getElementById('wPop').classList.contains('on') && S.calls.slice(pc).some(c => c.toast && /전원배 님 일지/.test(c.toast)), '남의 일지 칸 → 안내만');

  console.log('④ 내 일지 달력 → 날짜 칸 → 쓰기 창(편집기) → 저장');
  S.d.getElementById('emp').value = ''; S.w.render();
  let cw = S.calls.length; S.w.tab('write'); await tick(60);
  ok(!S.calls.slice(cw).some(c => c.alert) && S.d.getElementById('emp').value === '' && S.w.WU() === 'K003', '일반 직원 「전체」로 작성 탭 → 알림 없이 내 달력');
  cw = S.calls.length; S.d.getElementById('emp').value = 'K001'; S.w.empChg();
  ok(S.calls.slice(cw).some(c => c.alert && /본인 것만/.test(c.alert)) && S.d.getElementById('emp').value === 'K003', '작성 탭에서 다른 직원 고르면 알림 + 나로 되돌림');
  S.w.tab('grid'); S.d.getElementById('emp').value = 'K001'; S.w.empChg(); cw = S.calls.length; S.w.tab('write'); await tick(60);
  ok(S.calls.slice(cw).some(c => c.alert && /강인성/.test(c.alert)) && S.d.getElementById('emp').value === 'K003', '다른 직원을 보다가 작성 탭 → 그 이름으로 알리고 나로');
  cw = S.calls.length; S.w.tab('grid'); S.w.tab('write'); await tick(40);
  ok(!S.calls.slice(cw).some(c => c.alert), '이미 나면 알림 없음');
  const cal =S.d.getElementById('cal');
  ok(S.d.getElementById('writeWrap').style.display === 'flex', '작성 탭 = 달력');
  ok(cal.querySelectorAll('.dc').length === 42, '6주 42칸');
  ok(/콘테이너 작업/.test(cal.innerHTML) && !/택배 피킹/.test(cal.innerHTML), '달력엔 내 일지만');
  ok(/💬 메신저/.test(cal.innerHTML) && /적정 재고 확인/.test(cal.innerHTML), '작성 일지 없는 날은 내 메신저 일지를 회색으로');
  ok(cal.querySelector('.dc.tdy'), '오늘 칸 표시');
  { const keep = S.w.MSGS; S.w.MSGS = []; S.w.calRender();
    ok(/적정 재고 확인/.test(cal.innerHTML) && S.w.CAL.msgs.length > 0, '격자가 안 읽은 달이어도 달력이 메신저 일지를 따로 읽어 보인다');
    ok(/💬 메신저로 올린 날 \d+일/.test(S.d.getElementById('calSum').innerHTML), '요약에 메신저로 올린 날 수');
    S.w.MSGS = keep; S.w.calRender(); }
  ok(/이 달/.test(S.d.getElementById('calSum').innerHTML), '이 달 요약');
  ok(!S.d.getElementById('wPop').classList.contains('on'), '처음엔 쓰기 창 닫힘');
  ok(S.d.querySelectorAll('#etb button').length > 20 && S.d.getElementById('tbFont') && S.d.getElementById('tbSize'), '편집 도구 줄(굵게·글꼴·크기·색·번호 정리…)');
  S.w.ckTog(null, 11, 1); await tick(40);   /* ②에서 취소 → － */
  S.calls.length = 0; S.w.ckTog(null, 11, 1); await tick(60);   /* － → 완료 */
  ok(L(S, S.w.CAL.list.filter(x => x.wlSeq === 11)[0].content)[1] === '콘테이너 작업 완료', '달력 체크 → 달력 자료');
  ok(L(S, S.w.WLS.filter(x => x.wlSeq === 11)[0].content)[1] === '콘테이너 작업 완료', '달력 체크 → 격자 자료도');
  ok(S.calls.some(c => c.url && c.url.endsWith('/emp/wlSave.do')), '달력 체크도 바로 저장');
  ok(/class="ln lY"[^]*콘테이너 작업/.test(cal.innerHTML), '달력 줄이 ✔ 로');
  S.w.ckTog(null, 11, 1); await tick(60);   /* 다시 취소로 */
  ok(cal.innerHTML.indexOf('onclick="calOpen(\'' + T + '\')"') >= 0, '날짜 칸 onclick = calOpen(그 날)');
  S.w.calOpen(T); await tick(40);
  ok(S.d.getElementById('wPop').classList.contains('on'), '날짜 칸 누르면 쓰기 창');
  ok(S.d.getElementById('wDate').value === T, '그 날짜로 열림');
  ok(/새 일지/.test(S.d.getElementById('wState').innerHTML) && /작성/.test(S.d.getElementById('wTit').textContent), '오늘 일지 없음 = 새 일지');
  ok(/설재우 \(나\)/.test(S.d.getElementById('wTit').textContent), '쓰기 창 제목에 내 이름(나) — ' + S.d.getElementById('wTit').textContent);
  type(S, '<div>창고</div><div>1. <b>피킹</b></div><div>2. 출고 정리 완료</div><div><br></div><div>3. 사무실 청소</div>');
  ok(/저장 안 됨/.test(S.d.getElementById('wState').innerHTML) && /3건/.test(S.d.getElementById('wState').innerHTML), '고친 표시 · 건수(묶음 머리 뺌)');
  ok(/내용 \d+자/.test(S.d.getElementById('edLen').textContent), '글자 수');
  let c0 = S.calls.length; S.w.wClose(); await tick(10);
  ok(S.calls.slice(c0).some(c => c.confirm && /닫을까요/.test(c.confirm)) === true, '고친 채 닫으면 묻는다');
  S.w.calOpen(T); await tick(40);
  type(S, '<div>창고</div><div>1. <b>피킹</b> 완료</div><div>2. 출고 정리 완료</div><div><br></div><div>3. 사무실 청소<script>alert(1)</script></div>');
  S.calls.length = 0; S.w.wSave(); await tick(100);
  const sv = S.calls.filter(c => c.url && c.url.endsWith('/emp/wlSave.do'))[0];
  ok(sv && /<b>피킹<\/b> 완료/.test(sv.body.content) && !/script/i.test(sv.body.content), '저장 내용 = 편집기 HTML(서식 그대로 · 스크립트는 걸러짐) — ' + (sv && JSON.stringify(sv.body.content)));
  ok(!S.d.getElementById('wPop').classList.contains('on'), '저장하면 창 닫힘');
  ok(S.w.WLS.some(x => x.userId === 'K003' && x.date === T), '저장 뒤 격자 자료에');
  ok(S.w.CAL.list.some(x => x.date === T), '저장 뒤 달력 자료에');
  ok(/사무실 청소/.test(cal.innerHTML) && /<b>피킹<\/b>/.test(cal.innerHTML), '달력에 서식 그대로 보임');
  S.w.calOpen(T); await tick(40);
  type(S, '<div><br></div>'); S.calls.length = 0; S.w.wSave(); await tick(60);
  ok(S.calls.some(c => c.confirm && /지웁니다/.test(c.confirm)), '저장된 일지를 다 비우고 저장 = 지울지 묻는다');
  S.w.wClose(true);
  /* 다시 저장 */
  S.w.calOpen(T); await tick(40);
  ok(!S.w.WLS.some(x => x.userId === 'K003' && x.date === T), '(지워짐)');
  type(S, '<div>1. 피킹 완료</div><div>2. 사무실 청소</div>'); S.w.wSave(); await tick(80);

  console.log('⑤ 날짜 이동 · 고친 것 묻기 · 미완료 가져오기 · 메신저 넣기 · 번호 정리');
  S.w.calOpen(T); await tick(40);
  ok(/저장된 일지/.test(S.d.getElementById('wState').innerHTML) && /수정/.test(S.d.getElementById('wTit').textContent), '다시 열면 저장된 일지(수정)');
  ok(edLines(S).join('|') === '1. 피킹 완료|2. 사무실 청소', '편집 칸에 저장된 내용 — ' + edLines(S).join('|'));
  S.d.getElementById('ed').insertAdjacentHTML('beforeend', '<div>추가 줄</div>'); S.w.edTouched();
  let S2calls = S.calls.length;
  S.w.wDay(-1); await tick(40);
  ok(S.calls.slice(S2calls).some(c => c.confirm && /저장 안 한/.test(c.confirm)), '고친 채 날짜를 바꾸면 묻는다');
  ok(S.d.getElementById('wDate').value === Y, '버리고 어제로');
  ok(edLines(S).indexOf('콘테이너 작업 취소') >= 0, '어제 저장된 내용(옛 글자 일지)이 편집 칸에 줄마다');
  S.w.wGo(T, true); await tick(40);
  type(S, '<div>1. 피킹 완료</div>');
  S.w.wCarry(); await tick(60);
  ok(!/콘테이너|용인센터/.test(edLines(S).join('|')) && edLines(S).join('|') === '1. 피킹 완료|2. 적정 재고 확인|3. 이호준 발주', '어제 작성 일지는 미완료가 없어(완료·취소뿐) 그 앞 메신저 일지(작성 일지 없는 날)의 미완료를 가져옴 미완료 줄이 없어(완료·취소뿐) 안 가져옴 — ' + edLines(S).join('|'));
  S.w.ckTog(null, 11, 1); await tick(40);   /* 콘테이너 작업 취소 → － */
  S.w.wCarry(); await tick(60);
  ok(edLines(S).join('|') === '1. 피킹 완료|2. 적정 재고 확인|3. 이호준 발주|4. 콘테이너 작업', '미완료 줄을 다음 번호로 이어 붙임 — ' + edLines(S).join('|'));
  S.w.wCarry(); await tick(60);
  ok(edLines(S).filter(l => /콘테이너 작업/.test(l)).length === 1, '두 번 가져와도 한 줄');
  S.w.wGo(Y2, true); await tick(40);
  ok(S.d.getElementById('wMsgBtn').style.display !== 'none', '메신저 일지 있는 날 = [📥 메신저 일지 넣기]');
  ok(edLines(S).join('|') === '1. 적정 재고 확인|2. 삼성 정산 업로드|3. 이호준 발주' && /메신저 일지를 불러왔습니다/.test(S.d.getElementById('wState').innerHTML) && !S.w.wDirty(), '메신저 일지만 있는 날을 열면 편집 칸에 미리 채움(저장 전 · 고친 표시 없음) — ' + edLines(S).join('|'));
  S.w.wImportMsg();
  ok(edLines(S).join('|') === '1. 적정 재고 확인|2. 삼성 정산 업로드|3. 이호준 발주', '메신저 줄 넣기(끝 「완료」는 체크 아님 — 떼고 넣음) — ' + edLines(S).join('|'));
  type(S, '<div>창고</div><div>3. 가</div><div>7. 나</div><div>사무</div><div>5. 다</div>');
  S.w.edRenumber();
  ok(edLines(S).join('|') === '창고|1. 가|2. 나|사무|1. 다', '🔢 번호 정리 = 묶음마다 1부터 — ' + edLines(S).join('|'));
  S.w.wClose(true);
  S.w.calCarry(); await tick(80);
  ok(S.d.getElementById('wDate').value === T && /콘테이너 작업$/.test(edLines(S).slice(-1)[0] || ''), '달력 [⤵ 미완료 가져오기] = 오늘 창 + 이어 붙임 — ' + edLines(S).join('|'));
  S.w.wClose(true);
  S.w.calMove(-1); await tick(40); ok(S.w.CAL.ym < T.slice(0,7), '지난달로');
  S.w.calToday(); await tick(40); ok(S.w.CAL.ym === T.slice(0,7), '오늘로');

  console.log('⑥ 지우기 · 키');
  S.w.wGo(T, true); await tick(40);
  type(S, '<div>1. 피킹 완료</div><div>2. 키로 저장</div>');
  S.calls.length = 0; S.d.dispatchEvent(new S.w.KeyboardEvent('keydown', { key: 's', ctrlKey: true, bubbles: true })); await tick(80);
  ok(S.calls.some(c => c.url && c.url.endsWith('/emp/wlSave.do') && /키로 저장/.test(c.body.content)), 'Ctrl+S = 저장');
  S.w.wGo(T, true); await tick(40);
  S.d.dispatchEvent(new S.w.KeyboardEvent('keydown', { key: 'Escape', bubbles: true })); await tick(10);
  ok(!S.d.getElementById('wPop').classList.contains('on'), 'Esc = 닫기');
  S.w.wGo(T, true); await tick(40);
  S.calls.length = 0; S.w.wDel(); await tick(100);
  ok(S.calls.some(c => c.confirm && /지웁니다/.test(c.confirm)), '지우기 확인창');
  ok(S.calls.some(c => c.url && c.url.endsWith('/emp/wlSave.do') && c.body.content === ''), '빈 내용으로 저장 = 지우기');
  ok(!S.w.WLS.some(x => x.userId === 'K003' && x.date === T) && !S.w.CAL.list.some(x => x.date === T), '지운 뒤 격자·달력에서 빠짐');

  console.log('⑦ 표 없음');
  let N = run({ msgs, noTable: true }); await tick(60);
  ok(N.d.getElementById('noTbl').style.display === 'block' && /TBL_EMP_WORKLOG/.test(N.d.getElementById('noTbl').textContent), '안내 띠');
  ok(/적정 재고 확인/.test(N.d.getElementById('gBody').innerHTML), '메신저 일지는 그대로 보임');
  N.w.tab('write'); await tick(40); N.w.calOpen(T); await tick(40);
  ok(N.d.getElementById('wSaveBtn').disabled, '저장 단추 막힘');
  N.w.wClose(true);

  console.log('⑧ 격자 칸 → 쓰기 창(격자에 머문 채)');
  S.w.tab('grid'); await tick(20);
  S.w.pick('K003', Y); await tick(40);
  ok(S.d.getElementById('wPop').classList.contains('on') && S.w.TAB === 'grid', '격자에 머문 채 쓰기 창');
  S.w.wClose(true);

  console.log('⑧-2 저장하면 달력에 바로 (다시 읽기가 늦어도)');
  { const P = run({ msgs, wl }); await tick(60); P.w.tab('write'); await tick(60);
    P.w.calOpen(Y2); await tick(40);   /* 메신저 일지만 있는 날 → 미리 채움 */
    const f0 = P.w.fetch; P.w.fetch = (u, i) => /wlSave/.test(u) ? f0(u, i) : new Promise(() => {});   /* 저장 뒤 다시 읽기는 끝나지 않게 */
    P.w.wSave(); await tick(40);
    const dc = [...P.d.querySelectorAll('#cal .dc')].filter(e => e.getAttribute('onclick') === "calOpen('" + Y2 + "')")[0];
    ok(dc && dc.querySelectorAll('.cb.on').length === 3 && !dc.querySelector('.ev.ms'), '저장 직후 달력 그 날 = 작성 일지(네모 3개 · 회색 메신저 아님)');
    ok(dc && dc.querySelectorAll('.ln.lY').length === 0, '메신저 끝 「완료」는 옮겨도 체크 아님');
    P.w.ckTog(null, P.w.CAL.list.filter(x => x.date === Y2)[0].wlSeq, 0); await tick(10);
    ok(dc && [...P.d.querySelectorAll('#cal .dc')].filter(e => e.getAttribute('onclick') === "calOpen('" + Y2 + "')")[0].querySelectorAll('.ln.lY').length === 1, '이어서 달력 네모를 누르면 바로 ✔'); }

  console.log('⑧-3 메신저 일지 줄 네모 = 업무일지로 옮겨 체크');
  { const Q = run({ msgs, wl }); await tick(60); Q.w.tab('write'); await tick(60);
    const cellOf = d => [...Q.d.querySelectorAll('#cal .dc')].filter(e => e.getAttribute('onclick') === "calOpen('" + d + "')")[0];
    const c0 = cellOf(Y2);
    ok(c0.querySelector('.ev.ms') && c0.querySelectorAll('.cb.on').length === 3, '달력 메신저 날 줄마다 누를 수 있는 네모');
    ok(c0.querySelectorAll('.ln.lY').length === 0 && /삼성 정산 업로드 완료/.test(c0.innerHTML), '메신저 원문 「… 완료」 = 글은 그대로 · 체크 아님');
    Q.calls.length = 0; Q.w.msgTog('K003', Y2, 0, 'cal'); await tick(60);
    const sv = Q.calls.filter(c => c.url && c.url.endsWith('/emp/wlSave.do'))[0];
    ok(sv && L(Q, sv.body.content).join('|') === '1. 적정 재고 확인 완료|2. 삼성 정산 업로드|3. 이호준 발주', '그 날 줄 전부 저장 + 누른 줄만 완료 — ' + (sv && L(Q, sv.body.content).join('|')));
    const c1 = cellOf(Y2);
    ok(!c1.querySelector('.ev.ms') && c1.querySelectorAll('.ln.lY').length === 1, '바로 작성 일지로 바뀜(✔ 1 — 누른 줄만)');
    ok(Q.calls.some(c => c.toast && /옮겨 체크/.test(c.toast)), '안내 토스트');
    Q.w.tab('grid'); Q.d.getElementById('emp').value = ''; Q.w.render(); await tick(10);
    const gb = Q.d.getElementById('gBody').innerHTML;
    ok(!/msgTog\('K005'/.test(gb), '남의 메신저 칸 줄은 네모를 못 누른다');
    let F3 = run({ msgs, wl, saveFail: true }); await tick(60); F3.w.tab('write'); await tick(60);
    F3.w.msgTog('K003', Y2, 0, 'cal'); await tick(60);
    ok([...F3.d.querySelectorAll('#cal .dc')].filter(e => e.getAttribute('onclick') === "calOpen('" + Y2 + "')")[0].querySelector('.ev.ms'), '저장 실패면 도로 메신저 일지'); }

  console.log('⑨ 직원별 · 엑셀 자료');
  S.d.getElementById('emp').value = ''; S.w.render(); let ec = S.calls.length; S.w.tab('emp'); await tick(10);
  ok(S.calls.slice(ec).some(c => c.alert && /직원.*먼저 고르세요/.test(c.alert)) && S.d.getElementById('emp').value === '' && /한 명을 고르세요/.test(S.d.getElementById('eBody').innerHTML), '직원별 탭 + 「전체」 = 알림 (저절로 고르지 않음)');
  S.d.getElementById('emp').value = 'K003'; S.w.empChg(); await tick(10);
  ec = S.calls.length; S.d.getElementById('emp').value = ''; S.w.empChg(); await tick(10);
  ok(S.calls.slice(ec).some(c => c.alert && /직원.*먼저 고르세요/.test(c.alert)), '직원별 탭에서 「전체」로 바꿔도 알림');
  S.d.getElementById('emp').value = 'K003'; S.w.empChg(); await tick(10);
  const eb = S.d.getElementById('eBody').innerHTML;
  ok(/업무일지\(작성\)/.test(eb) && /전체방/.test(eb), '출처 = 작성/방');
  ok(/class="ck ck\w+( late)? on" onclick="ckTog\(event,11,/.test(eb), '직원별 — 작성 일지 줄 칩을 누를 수 있다');
  ok(/msgTog\('K003','/.test(eb), '직원별 — 메신저 일지 줄 칩도 누를 수 있다');
  { const sc = S.calls.length; const m = eb.match(/msgTog\('K003','([\d-]+)',(\d+),'grid'\)/);
    S.w.msgTog('K003', m[1], +m[2], 'grid'); await tick(60);
    ok(S.calls.slice(sc).some(c => c.url && c.url.endsWith('/emp/wlSave.do') && c.body.workDt === m[1]), '직원별 메신저 칩 → 업무일지로 옮겨 저장');
    ok(!/msgTog\('K003','/.test(S.d.getElementById('eBody').innerHTML.split(m[1]).slice(1).join('').slice(0, 300)) , '그 날은 바로 작성 일지 칩으로'); }
  S.d.getElementById('emp').value = 'K001'; S.w.empChg(); await tick(10);
  ok(!/class="ck [^"]*\bon\b/.test(S.d.getElementById('eBody').innerHTML), '남의 직원별 = 칩 못 누름');
  S.d.getElementById('emp').value = 'K003'; S.w.empChg(); await tick(10);
  const ed = S.w.eData();
  ok(ed.some(r => r[3] === '완료') && ed.every(r => r.length === 7), '엑셀 7칸 + 상태');
  S.d.getElementById('emp').value = 'K001'; S.w.render(); await tick(10);
  const ed2 = S.w.eData();
  ok(ed2.some(r => r[4] === '[창고]' && r[3] === '' && r[2] === '') && ed2.some(r => r[2] === '1' && r[4] === '택배 피킹'), '엑셀 — 묶음 머리 [창고] · 번호는 글의 번호 — ' + JSON.stringify(ed2));

  console.log((failN ? '✗ ' : '✓ ') + 'pass ' + pass + ' / fail ' + failN);
  process.exit(failN ? 1 : 0);
})().catch(e => { console.log('ERR', e); process.exit(2); });
