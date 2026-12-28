<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>로그인 이력</title>
<%-- 로그인 이력 (2026-12-28) — 기준정보관리 ▸ 로그인 이력. 총괄관리자만. 자료 /mangr/loginLogList.do · 표 docs/sql/20261228_login_log.sql --%>
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; height:100%; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:#f5f7f9; font-size:14px; }
  .wrap{ padding:12px 11px; height:100vh; display:flex; flex-direction:column; }
  h2{ margin:0 0 8px; font-size:20px; }
  .bar{ display:flex; gap:7px; align-items:center; flex-wrap:wrap; margin-bottom:8px; }
  .bar input, .bar select{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 8px; font-size:13.5px; background:#fff; }
  .bar .lab{ font-size:13px; color:#37475a; font-weight:700; }
  .btn{ height:34px; border:1px solid var(--teal); background:var(--teal); color:#fff; border-radius:7px; padding:0 13px; cursor:pointer; font-size:13px; font-weight:700; }
  .btn:disabled{ opacity:.55; cursor:default; }
  .cnt{ margin-left:auto; color:#37475a; font-size:13px; font-weight:700; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; overflow:auto; flex:1 1 auto; min-height:150px; }
  table{ border-collapse:collapse; width:100%; font-size:13px; }
  thead{ position:sticky; top:0; z-index:2; }
  th{ background:#d9edf7; font-size:12.5px; border:1px solid #9fb6c3; padding:6px; white-space:nowrap; }
  td{ border:1px solid #c9d3dc; padding:5px 8px; text-align:center; white-space:nowrap; }
  tbody tr:hover{ background:#eef6f4; }
  .tg{ display:inline-block; padding:1px 9px; border-radius:9px; font-size:12px; font-weight:800; }
  .tg.S{ background:#dff3ec; color:#0f6b5f; } .tg.F{ background:#fdecea; color:#b03a2e; } .tg.O{ background:#eceff1; color:#4a5866; }
  .empty{ color:#5b6b7a; padding:26px 10px; white-space:normal; }
</style>
</head>
<body>
<div class="wrap">
  <h2>로그인 이력</h2>
  <div class="bar">
    <span class="lab">기간</span>
    <input type="date" id="frDt"> ~ <input type="date" id="toDt">
    <select id="gb" onchange="render()"><option value="">전체</option><option value="S">로그인</option><option value="F">실패</option><option value="O">로그아웃</option></select>
    <select id="app" onchange="render()"><option value="">웹 + 모바일</option><option value="W">웹</option><option value="M">모바일</option></select>
    <input type="text" id="q" placeholder="아이디 · 이름 · IP" style="width:180px" oninput="render()">
    <button class="btn" id="btnLoad" onclick="load()">조회</button>
    <span class="cnt" id="cnt"></span>
  </div>
  <div class="card"><table>
    <thead><tr><th>일시</th><th>아이디</th><th>이름</th><th>구분</th><th>실패 사유</th><th>접속</th><th>IP</th><th>기기 · 브라우저</th></tr></thead>
    <tbody id="body"></tbody>
  </table></div>
</div>
<script>
var CTX='${pageContext.request.contextPath}', ROWS=[], MORE=false;
var GB={ S:'로그인', F:'실패', O:'로그아웃' };
var FAIL={ '10000':'없는 아이디', '10002':'사용 중지 계정', '20000':'비밀번호 틀림', '90001':'처리 오류' };
function el(id){ return document.getElementById(id); }
function esc(v){ return String(v==null?'':v).replace(/[&<>"']/g, function(c){ return '&#'+c.charCodeAt(0)+';'; }); }
function ymd(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
/* 브라우저가 보낸 긴 글자를 «윈도우 · 크롬» 처럼 짧게 — 원문은 마우스를 대면 보인다 */
function dev(u){
  if(!u) return '';
  var o=/iPhone/.test(u)?'아이폰':/iPad/.test(u)?'아이패드':/Android/.test(u)?'안드로이드':/Windows/.test(u)?'윈도우':/Macintosh/.test(u)?'맥':/Linux/.test(u)?'리눅스':'기타';
  var b=/KAKAOTALK/i.test(u)?'카카오톡':/NAVER/i.test(u)?'네이버':/Edg/.test(u)?'엣지':/Whale/.test(u)?'웨일':/SamsungBrowser/.test(u)?'삼성 인터넷':/Chrome|CriOS/.test(u)?'크롬':/Firefox|FxiOS/.test(u)?'파이어폭스':/Safari/.test(u)?'사파리':'';
  return o+(b?' · '+b:'');
}
function msg(t){ el('body').innerHTML='<tr><td colspan="8" class="empty">'+esc(t)+'</td></tr>'; }
function render(){
  var g=el('gb').value, a=el('app').value, q=el('q').value.trim().toLowerCase();
  var L=ROWS.filter(function(r){
    return (!g || r.logGb===g) && (!a || r.appGb===a) && (!q || (r.userId+' '+r.userNm+' '+r.connIp).toLowerCase().indexOf(q)>=0);
  });
  var f=L.filter(function(r){ return r.logGb==='F'; }).length;
  el('cnt').textContent=L.length.toLocaleString()+'건'+(f?' · 실패 '+f.toLocaleString()+'건':'')+(MORE?' (최근 5,000건까지만 — 기간을 줄여 주세요)':'');
  if(!L.length){ msg(ROWS.length?'조건에 맞는 이력이 없습니다.':'이 기간에는 로그인 이력이 없습니다.'); return; }
  el('body').innerHTML=L.map(function(r){
    return '<tr><td>'+esc(r.regDttm)+'</td><td>'+esc(r.userId)+'</td><td>'+esc(r.userNm)+'</td><td><span class="tg '+esc(r.logGb)+'">'+esc(GB[r.logGb]||r.logGb)+'</span></td><td>'
      +esc(r.logGb==='F'?(FAIL[r.failCd]||r.failCd):'')+'</td><td>'+(r.appGb==='M'?'모바일':'웹')+'</td><td>'+esc(r.connIp)+'</td><td title="'+esc(r.userAgent)+'">'+esc(dev(r.userAgent))+'</td></tr>';
  }).join('');
}
function load(){
  var f=el('frDt').value, t=el('toDt').value;
  ROWS=[]; MORE=false; el('cnt').textContent='';
  if(!f || !t){ msg('조회 기간을 넣어 주세요.'); return; }
  if(f>t){ msg('시작일이 종료일보다 늦습니다.'); return; }
  el('btnLoad').disabled=true; msg('불러오는 중…');
  fetch(CTX+'/mangr/loginLogList.do',{ method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, body:'frDt='+f+'&toDt='+t })
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
    .then(function(d){ if(!d.ok){ msg(d.msg||'조회하지 못했습니다.'); return; } ROWS=d.rows||[]; MORE=!!d.more; render(); })
    .catch(function(){ msg('조회하지 못했습니다. 다시 로그인한 뒤 눌러 주세요.'); })
    .then(function(){ el('btnLoad').disabled=false; });
}
(function(){ var n=new Date(), p=new Date(); p.setDate(p.getDate()-6); el('frDt').value=ymd(p); el('toDt').value=ymd(n); load(); })();
</script>
</body>
</html>
