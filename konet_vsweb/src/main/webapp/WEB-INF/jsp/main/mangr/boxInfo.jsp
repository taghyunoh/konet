<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>박스 기본 정보</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창(_alertBox·_confirmBox·_toast) — 브라우저 alert 금지 --%>
<script src="${pageContext.request.contextPath}/assets/vendor/xlsx-js-style/xlsx.bundle.js"></script>   <%-- 견적서 엑셀 읽기(전역 XLSX) --%>
<script src="${pageContext.request.contextPath}/asset/js/box-quote.js?v=20270101a"></script>   <%-- 견적서 엑셀 읽기 · 품목 맞추기 --%>
<%--
  박스 기본 정보 (2027-01-01 신설 — 사용자 「견적서관리 메뉴 하단에 "박스 기본 정보" · 업체(거래처)에서 받은 엑셀의 헤더·빈 자료를 채워서 보내려고 ·
          첫 번째 엑셀(견적서)에 근거해 두 번째 엑셀(소모품 기본 정보)을 만드는 프로그램 · 이미지는 1024*1024」)
    · 셸 견적서관리 ▸ 박스 기본 정보(logiFrame('boxInfo')). 서버 = BoxInfoController(/mangr/boxInfo*.do) · 표 = docs/sql/20270101_box_info.sql(TBL_BOX_INFO).
    · 탭 ① 기본 정보 = 품목마다 한 번 적어 두는 값(이미지 · 제조사 · 입수 · 소재 · 중량 · 체적 · 공급센터 · 리드타임 · 배송 방법).
      탭 ② 거래처 양식 만들기 = 견적서 엑셀을 올리면 품목·규격·입수·금액(매입가)을 읽고, 기본 정보와 맞춰 「소모품 기본 정보」 엑셀을 만든다.
      탭 ③ 만든 양식 이력 (2027-01-01 「2번이 작성되면 이력을 남기고 필요에 따라 조회 및 출력」) = 엑셀을 만들 때마다 한 줄(TBL_BOX_FORM_HIST) —
        [보기] 그때 내용 · [엑셀] 그때 내용으로 다시 내려받기 · [인쇄] · [지우기]. 이미지는 지금 기본 정보의 것이 나온다.
      ★요청 양식은 「소모품 기본 정보」 한 가지로 고정(사용자 「거의 고정 — 변동되면 그때 조정」). 서버(BoxInfoService.excel)는 form 을 받으면 다른 머리글도 만들 수 있다.
        맞는 기본 정보가 없는 줄은 [＋ 등록]으로 그 자리에서 채운다(견적서의 품목·규격·입수가 미리 들어간다). 맞춘 것은 기억한다(다음 견적서부터 자동).
    · 이미지 = 어떤 크기·비율의 그림이든 화면에서 1024×1024 정사각형으로 맞춘다 — 비율은 그대로, 남는 곳은 흰색(찌그러지지 않는다). JPEG 로 저장.
    · 엑셀은 서버가 만든다(POI) — 이미지를 칸 안에 넣어야 해서. 글·숫자는 이 화면이 보낸 값 그대로.
--%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css">
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --bg:#f5f7f9; --red:#c0392b; --dim:#6b7a89; --or:#d9480f; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; height:100%; }
  body{ font-family:'Pretendard Variable',Pretendard,'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:14px; }
  .wrap{ padding:14px 11px 12px; height:100vh; display:flex; flex-direction:column; }
  h2{ margin:0 0 8px; font-size:20px; }
  .tabs{ display:flex; gap:6px; margin-bottom:10px; border-bottom:2px solid var(--bd); }
  .tab{ padding:8px 16px; border:1px solid var(--bd); border-bottom:0; border-radius:8px 8px 0 0; background:#eef2f6; cursor:pointer; font-weight:600; color:#4a5866; font-family:inherit; font-size:14px; }
  .tab.on{ background:#fff; color:var(--teal); box-shadow:0 2px 0 #fff; }
  .bar{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; margin-bottom:8px; }
  .bar input[type=text]{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 10px; font-size:13.5px; background:#fff; font-family:inherit; }
  .btn{ height:34px; padding:0 13px; border:1px solid var(--bd); border-radius:7px; background:#fff; cursor:pointer; font-size:13.5px; font-family:inherit; white-space:nowrap; }
  .btn:hover{ background:#f0f4f8; }
  .btn.pri{ background:var(--teal); border-color:var(--teal); color:#fff; font-weight:600; }
  .btn.pri:hover{ background:#0f6458; }
  .btn.red{ color:var(--red); border-color:#e6b8b2; }
  .btn.sm{ height:28px; padding:0 9px; font-size:12.5px; }
  .btn:disabled{ opacity:.5; cursor:default; }
  .dim{ color:var(--dim); font-size:12.5px; }
  .pane{ flex:1 1 auto; min-height:0; display:none; flex-direction:column; }
  .pane.on{ display:flex; }
  .grid{ flex:1 1 auto; min-height:120px; overflow:auto; background:#fff; border:1px solid var(--bd); border-radius:8px; }
  table{ border-collapse:collapse; width:100%; font-size:13px; }
  th{ position:sticky; top:0; background:#eaf0f6; border-bottom:1px solid var(--bd); padding:7px 6px; font-weight:600; white-space:nowrap; z-index:1; }
  td{ border-bottom:1px solid #edf1f5; padding:5px 6px; vertical-align:middle; }
  #bxBody tr{ cursor:pointer; }
  #bxBody tr:hover td{ background:#f3f9f8; }
  td.c{ text-align:center; } td.r{ text-align:right; }
  .thumb{ width:46px; height:46px; border:1px solid var(--bd); border-radius:5px; object-fit:contain; background:#fff; display:block; margin:0 auto; }
  .noimg{ width:46px; height:46px; border:1px dashed #c9d3dd; border-radius:5px; color:#a3afbb; font-size:11px; display:flex; align-items:center; justify-content:center; margin:0 auto; }
  .empty{ padding:38px 10px; text-align:center; color:var(--dim); }
  .tag{ display:inline-block; padding:1px 7px; border-radius:10px; font-size:11.5px; font-weight:600; }
  .tag.ok{ background:#e0f3ee; color:#0f6458; } .tag.warn{ background:#fff0dc; color:#a85a00; } .tag.no{ background:#fde6e3; color:var(--red); }
  select.mt{ height:30px; border:1px solid var(--bd); border-radius:6px; font-family:inherit; font-size:13px; max-width:260px; width:100%; background:#fff; }
  select.mt.guess{ background:#fff8e6; border-color:#e6c36a; }
  /* 등록 창 */
  .ov{ position:fixed; inset:0; background:rgba(0,0,0,.42); display:none; align-items:center; justify-content:center; z-index:900; }
  .ov.on{ display:flex; }
  .dlg{ background:#fff; border-radius:12px; width:880px; max-width:96vw; max-height:94vh; display:flex; flex-direction:column; box-shadow:0 14px 44px rgba(0,0,0,.28); }
  .dlg-h{ padding:13px 18px; border-bottom:1px solid var(--bd); font-size:16px; font-weight:700; display:flex; justify-content:space-between; align-items:center; }
  .dlg-b{ padding:14px 18px; overflow:auto; display:flex; gap:18px; }
  .dlg-f{ padding:11px 18px; border-top:1px solid var(--bd); display:flex; gap:8px; justify-content:flex-end; }
  .form{ flex:1 1 auto; display:grid; grid-template-columns:104px 1fr 92px 1fr; gap:8px 8px; align-items:center; align-content:start; }
  .form label{ color:#4a5866; font-size:13px; text-align:right; }
  .form input{ height:32px; border:1px solid var(--bd); border-radius:6px; padding:0 8px; font-family:inherit; font-size:13.5px; width:100%; min-width:0; }
  .form .w3{ grid-column:2 / span 3; }
  .form .vol{ display:flex; gap:5px; align-items:center; }
  .form input.num{ text-align:right; }
  .imgbox{ flex:0 0 268px; }
  .imgpv{ width:268px; height:268px; border:1px dashed #b9c5d1; border-radius:8px; background:#fff; display:flex; align-items:center; justify-content:center; color:#98a5b2; font-size:13px; text-align:center; overflow:hidden; cursor:pointer; }
  .imgpv img{ width:100%; height:100%; object-fit:contain; display:block; }
  .imgpv.drag{ border-color:var(--teal); background:#f0faf8; }
  .q-hd{ background:#fff; border:1px solid var(--bd); border-radius:8px; padding:9px 12px; margin-bottom:8px; display:flex; gap:16px; flex-wrap:wrap; align-items:center; }
  .q-hd b{ color:var(--teal); }
  .q-ft{ display:flex; gap:8px; align-items:center; flex-wrap:wrap; margin-top:8px; }
  /* ③ 이력 · 보기 창 · 인쇄 */
  #hsBody tr:hover td{ background:#f3f9f8; }
  .dlg.wide{ width:1240px; }
  .pv{ border-collapse:collapse; width:100%; font-size:12.5px; }
  .pv th{ position:static; background:#d9e1f2; border:1px solid #8a96a3; padding:5px 4px; white-space:normal; }
  .pv td{ border:1px solid #8a96a3; padding:4px; text-align:center; vertical-align:middle; }
  .pv img{ width:92px; height:92px; object-fit:contain; display:block; margin:0 auto; }
  .pv-t{ font-size:16px; font-weight:700; margin:0 0 4px; }
  .pv-s{ color:var(--dim); font-size:12.5px; margin-bottom:8px; }
  @media print{
    @page{ size:A4 landscape; margin:9mm; }
    body.printing{ background:#fff; }
    body.printing .wrap, body.printing .dlg-h, body.printing .dlg-f, body.printing .toast-wrap{ display:none !important; }
    body.printing .ov{ position:static; display:block; background:none; }
    body.printing .dlg{ width:auto; max-width:none; max-height:none; box-shadow:none; display:block; }
    body.printing .dlg-b{ overflow:visible; padding:0; display:block; }
    body.printing .pv{ font-size:9.5px; } body.printing .pv img{ width:70px; height:70px; }
    body.printing .pv tr{ page-break-inside:avoid; }
  }
  .q-ft input[type=text]{ height:34px; border:1px solid var(--bd); border-radius:7px; padding:0 10px; font-size:13.5px; font-family:inherit; }
</style>
</head>
<body>
<div class="wrap">
  <h2>📦 박스 기본 정보</h2>
  <div class="tabs">
    <button type="button" class="tab on" id="tabA" onclick="bxTab('A')">① 기본 정보</button>
    <button type="button" class="tab" id="tabB" onclick="bxTab('B')">② 거래처 양식 만들기 (소모품 기본 정보)</button>
    <button type="button" class="tab" id="tabC" onclick="bxTab('C')">③ 만든 양식 이력</button>
  </div>

  <%-- ① 기본 정보 --%>
  <div class="pane on" id="paneA">
    <div class="bar">
      <input type="text" id="bxQ" placeholder="제품명 · 규격 · 제조사 검색" style="width:260px" oninput="bxRender()">
      <button type="button" class="btn pri" onclick="bxOpen(0)">＋ 새로 등록</button>
      <span class="dim" id="bxCnt"></span>
      <span class="dim" style="margin-left:auto">줄을 누르면 고칩니다</span>
    </div>
    <div class="grid">
      <table>
        <thead><tr>
          <th style="width:60px">이미지</th><th>제품명</th><th>제조사(원산지)</th><th>발주 단위</th><th>소재</th><th>제품 규격</th>
          <th>중량(kg)</th><th>체적(cm) 가로×세로×높이</th><th>공급센터</th><th>리드타임</th><th>배송 방법</th>
        </tr></thead>
        <tbody id="bxBody"></tbody>
      </table>
      <div class="empty" id="bxEmpty" style="display:none"></div>
    </div>
  </div>

  <%-- ③ 만든 양식 이력 --%>
  <div class="pane" id="paneC">
    <div class="bar">
      <input type="text" id="hsQ" placeholder="문서번호 · 수신 · 파일 이름 검색" style="width:260px" oninput="hsRender()">
      <span class="dim" id="hsCnt"></span>
      <span class="dim" style="margin-left:auto">② 탭에서 양식 엑셀을 만들 때마다 한 줄씩 남습니다</span>
    </div>
    <div class="grid">
      <table>
        <thead><tr><th>만든 때</th><th>문서번호</th><th>수신</th><th>견적일</th><th>견적서 파일</th><th>만든 엑셀</th><th>품목</th><th>매입가 합</th><th>만든 사람</th><th style="width:230px"></th></tr></thead>
        <tbody id="hsBody"></tbody>
      </table>
      <div class="empty" id="hsEmpty" style="display:none"></div>
    </div>
  </div>

  <%-- ② 거래처 양식 만들기 --%>
  <div class="pane" id="paneB">
    <div class="bar">
      <button type="button" class="btn pri" onclick="document.getElementById('qFile').click()">📂 견적서 엑셀 고르기</button>
      <input type="file" id="qFile" accept=".xls,.xlsx" style="display:none" onchange="qPick(this)">
      <span class="dim">거래처에 보낸 견적서 엑셀(.xls · .xlsx)을 고르면 품목 · 규격 · 입수 · 금액을 읽어 옵니다</span>
    </div>
    <div class="q-hd" id="qHd" style="display:none"></div>
    <div class="grid">
      <table>
        <thead><tr>
          <th style="width:34px"><input type="checkbox" id="qAll" onclick="qAll(this.checked)"></th>
          <th>견적서 품목</th><th>규격</th><th>입수(ea)</th><th>매입가(원)</th><th style="width:280px">박스 기본 정보</th><th>상태</th><th style="width:84px"></th>
        </tr></thead>
        <tbody id="qBody"></tbody>
      </table>
      <div class="empty" id="qEmpty">견적서 엑셀을 고르세요.</div>
    </div>
    <div class="q-ft">
      <span>제목</span><input type="text" id="qTitle" value="□ 소모품 기본 정보" style="width:220px">
      <span>파일 이름</span><input type="text" id="qFileNm" style="width:300px" placeholder="소모품 기본 정보">
      <button type="button" class="btn pri" id="qGo" onclick="qExcel()" disabled>📥 양식 엑셀 만들기</button>
      <span class="dim" id="qSum"></span>
    </div>
  </div>
</div>

<%-- 보기 창 (③ 이력 [보기] · [인쇄]) --%>
<div class="ov" id="hvOv">
  <div class="dlg wide">
    <div class="dlg-h"><span id="hvT">만든 양식</span><button type="button" class="btn sm" onclick="hvClose()">✕</button></div>
    <div class="dlg-b" style="display:block"><div id="hvBody"></div></div>
    <div class="dlg-f">
      <button type="button" class="btn" onclick="hvClose()">닫기</button>
      <button type="button" class="btn" onclick="hsExcel(_hv)">📥 엑셀</button>
      <button type="button" class="btn pri" onclick="hvPrint()">🖨 인쇄</button>
    </div>
  </div>
</div>

<%-- 등록 · 수정 창 --%>
<div class="ov" id="bxOv">
  <div class="dlg">
    <div class="dlg-h"><span id="bxDlgT">박스 기본 정보</span><button type="button" class="btn sm" onclick="bxClose()">✕</button></div>
    <div class="dlg-b">
      <div class="imgbox">
        <div class="imgpv" id="fImgPv" onclick="document.getElementById('fImgFile').click()" title="눌러서 그림 고르기 · 끌어다 놓기 · 붙여넣기(Ctrl+V)"></div>
        <input type="file" id="fImgFile" accept="image/*" style="display:none" onchange="imgPick(this.files[0]); this.value='';">
        <div style="display:flex; gap:6px; margin-top:8px">
          <button type="button" class="btn sm" onclick="document.getElementById('fImgFile').click()">🖼 그림 고르기</button>
          <button type="button" class="btn sm red" id="fImgDel" onclick="imgClear()">그림 빼기</button>
        </div>
        <div class="dim" style="margin-top:7px; line-height:1.5" id="fImgMsg">어떤 크기의 그림이든 <b>1024×1024</b> 정사각형으로 맞춰 저장합니다. 비율은 그대로 두고 남는 곳은 흰색으로 채웁니다.</div>
      </div>
      <div class="form">
        <label>제품명 *</label><input class="w3" id="fProdNm" maxlength="200" placeholder="예) (아임도넛) 8온스 이중 종이컵">
        <label>제품 규격</label><input class="w3" id="fSpec" maxlength="300" placeholder="가로*세로*높이 / 지름 / 두께(평량) / 색상 등">
        <label>제조사(원산지)</label><input id="fMakerNm" maxlength="100"><label>제품 소재</label><input id="fMaterial" maxlength="50" placeholder="종이 · PET · PP">
        <label>박스 입수(EA)</label><input class="num" id="fPackQty" inputmode="numeric" oninput="unitHint()"><label>발주 단위</label><input id="fOrderUnit" maxlength="50" placeholder="비우면 입수로 만듭니다">
        <label>중량(kg)</label><input class="num" id="fWeightKg" inputmode="decimal" placeholder="발주단위(1박스) 기준"><label>품목코드</label><input id="fProdCd" maxlength="30" placeholder="있으면">
        <label>체적(cm)</label>
        <div class="w3 vol"><input class="num" id="fVolW" inputmode="decimal" placeholder="가로"><span>×</span><input class="num" id="fVolD" inputmode="decimal" placeholder="세로"><span>×</span><input class="num" id="fVolH" inputmode="decimal" placeholder="높이"></div>
        <label>공급센터</label><input class="w3" id="fCenterTxt" maxlength="200">
        <label>리드타임</label><input class="w3" id="fLeadTxt" maxlength="200">
        <label>배송 방법</label><input id="fShipTxt" maxlength="50"><span></span><span></span>
      </div>
    </div>
    <div class="dlg-f">
      <button type="button" class="btn red" id="bxDelBtn" onclick="bxDel()" style="margin-right:auto">지우기</button>
      <button type="button" class="btn" onclick="bxClose()">닫기</button>
      <button type="button" class="btn pri" id="bxSaveBtn" onclick="bxSave()">💾 저장</button>
    </div>
  </div>
</div>

<script>
var CTX = '${pageContext.request.contextPath}';
var IMG_PX = 1024;                       /* 거래처가 요구한 이미지 크기 */
var DEF = { centerTxt:'수도권(용/평/오), 왜관, 광주, 김해', leadTxt:'수도권(용/평/오)D-1, 광주 D-1, 왜관 D-1, 김해 D-2', shipTxt:'센터배송' };
var _box = [], _cur = null, _img = null, _imgDel = false, _qLine = -1, _q = null, _qName = '', _busy = false;

function esc(v){ return String(v == null ? '' : v).replace(/[&<>"']/g, function(c){ return { '&':'&amp;', '<':'&lt;', '>':'&gt;', '"':'&quot;', "'":'&#39;' }[c]; }); }
function el(id){ return document.getElementById(id); }
function n(v){ if (v == null || v === '') return null; var x = Number(String(v).replace(/[,\s]/g, '')); return isFinite(x) ? x : null; }
function fmt(v, d){ var x = n(v); if (x == null) return ''; return x.toLocaleString('ko-KR', { minimumFractionDigits: d || 0, maximumFractionDigits: d == null ? 2 : d }); }
function unitOf(b, qty){ var u = (b && b.orderUnit) || ''; if (u) return u; var q = (b && n(b.packQty)) || n(qty); return q ? fmt(q, 0) + 'EA/1박스' : ''; }
function post(url, body){
  return fetch(CTX + url, { method:'POST', credentials:'same-origin', headers:{ 'Content-Type':'application/json' }, body: JSON.stringify(body || {}) })
    .then(function(r){ if (r.status === 401) throw new Error('로그인이 끊겼습니다. 다시 로그인해 주세요.'); return r.json(); });
}
function bxTab(t){ ['A','B','C'].forEach(function(k){ el('tab'+k).classList.toggle('on', k === t); el('pane'+k).classList.toggle('on', k === t); }); if (t === 'C') hsLoad(); }

/* ───────── ① 기본 정보 목록 ───────── */
function bxLoad(after){
  post('/mangr/boxInfoList.do').then(function(r){
    if (!r.ok) { el('bxBody').innerHTML = ''; el('bxEmpty').style.display = ''; el('bxEmpty').textContent = r.msg || '목록을 읽지 못했습니다.'; return; }
    _box = r.data || []; bxRender(); if (_q) qRender(); if (after) after();
  }).catch(function(e){ _toast(e.message || '목록을 읽지 못했습니다.', 'err'); });
}
function imgUrl(b){ return CTX + '/mangr/boxInfoImg.do?seq=' + b.boxSeq + '&t=' + encodeURIComponent(b.imgDttm || ''); }
function bxRender(){
  var q = el('bxQ').value.trim().toLowerCase(), h = '', c = 0;
  _box.forEach(function(b){
    if (q && (b.prodNm + ' ' + b.spec + ' ' + b.makerNm + ' ' + b.prodCd).toLowerCase().indexOf(q) < 0) return;
    c++;
    var vol = [b.volW, b.volD, b.volH].map(function(x){ return fmt(x, 1); });
    h += '<tr onclick="bxOpen(' + b.boxSeq + ')">'
       + '<td class="c">' + (Number(b.hasImg) ? '<img class="thumb" loading="lazy" src="' + imgUrl(b) + '" alt="">' : '<div class="noimg">없음</div>') + '</td>'
       + '<td><b>' + esc(b.prodNm) + '</b>' + (b.prodCd ? ' <span class="dim">' + esc(b.prodCd) + '</span>' : '') + '</td>'
       + '<td class="c">' + esc(b.makerNm) + '</td><td class="c">' + esc(unitOf(b)) + '</td><td class="c">' + esc(b.material) + '</td><td>' + esc(b.spec) + '</td>'
       + '<td class="r">' + fmt(b.weightKg, 1) + '</td><td class="c">' + (vol.join('') ? vol.join(' × ') : '') + '</td>'
       + '<td>' + esc(b.centerTxt) + '</td><td>' + esc(b.leadTxt) + '</td><td class="c">' + esc(b.shipTxt) + '</td></tr>';
  });
  el('bxBody').innerHTML = h;
  el('bxCnt').textContent = _box.length ? (q ? c + ' / ' + _box.length + '건' : _box.length + '건') : '';
  el('bxEmpty').style.display = c ? 'none' : '';
  el('bxEmpty').textContent = _box.length ? '검색 결과가 없습니다.' : '등록된 자료가 없습니다. [＋ 새로 등록]을 누르거나, ② 탭에서 견적서 엑셀을 올려 품목마다 등록하세요.';
}

/* ───────── 등록 · 수정 창 ───────── */
var F = ['ProdNm','Spec','MakerNm','Material','PackQty','OrderUnit','WeightKg','ProdCd','VolW','VolD','VolH','CenterTxt','LeadTxt','ShipTxt'];
function lastOf(k){ for (var i = _box.length - 1; i >= 0; i--) if (_box[i][k]) return _box[i][k]; return DEF[k] || ''; }
function bxOpen(seq, pre){
  _cur = null; _img = null; _imgDel = false; _qLine = pre ? pre.line : -1;
  var b = null; for (var i = 0; i < _box.length; i++) if (Number(_box[i].boxSeq) === Number(seq)) b = _box[i];
  if (seq && !b) return;
  _cur = b;
  var v = b || { prodNm: pre ? pre.prodNm : '', spec: pre ? pre.spec : '', packQty: pre ? pre.packQty : '',
                 centerTxt: lastOf('centerTxt'), leadTxt: lastOf('leadTxt'), shipTxt: lastOf('shipTxt') };
  F.forEach(function(k){ var key = k.charAt(0).toLowerCase() + k.slice(1), x = v[key]; el('f'+k).value = (x == null ? '' : (typeof x === 'number' ? String(x) : x)); });
  el('bxDlgT').textContent = b ? '박스 기본 정보 고치기' : '박스 기본 정보 등록';
  el('bxDelBtn').style.display = b ? '' : 'none';
  imgShow(b && Number(b.hasImg) ? imgUrl(b) : '');
  unitHint();
  el('bxOv').classList.add('on');
  setTimeout(function(){ el('fProdNm').focus(); }, 50);
}
function bxClose(){ el('bxOv').classList.remove('on'); _cur = null; _img = null; _qLine = -1; }
function unitHint(){ var q = n(el('fPackQty').value); el('fOrderUnit').placeholder = q ? fmt(q, 0) + 'EA/1박스 (자동)' : '비우면 입수로 만듭니다'; }
function imgShow(src){
  el('fImgPv').innerHTML = src ? '<img src="' + src + '" alt="">' : '여기를 눌러 그림을 고르거나<br>끌어다 놓으세요<br>(붙여넣기 Ctrl+V 도 됩니다)';
  el('fImgDel').style.display = src ? '' : 'none';
}
function imgClear(){ _img = null; _imgDel = true; imgShow(''); }
/** 어떤 그림이든 1024×1024 정사각형으로 — 비율 그대로(찌그러뜨리지 않는다) · 남는 곳 흰색 · JPEG */
function imgPick(file){
  if (!file) return;
  if (!/^image\//.test(file.type)) { _toast('그림 파일만 넣을 수 있습니다.', 'warn'); return; }
  var url = URL.createObjectURL(file), im = new Image();
  im.onload = function(){
    var w = im.naturalWidth, h = im.naturalHeight, c = document.createElement('canvas'); c.width = IMG_PX; c.height = IMG_PX;
    var g = c.getContext('2d'); g.fillStyle = '#fff'; g.fillRect(0, 0, IMG_PX, IMG_PX);
    g.imageSmoothingEnabled = true; g.imageSmoothingQuality = 'high';
    var s = Math.min(IMG_PX / w, IMG_PX / h), dw = Math.round(w * s), dh = Math.round(h * s);
    g.drawImage(im, Math.round((IMG_PX - dw) / 2), Math.round((IMG_PX - dh) / 2), dw, dh);
    URL.revokeObjectURL(url);
    var q = [0.92, 0.86, 0.8, 0.72, 0.62], d = '';
    for (var i = 0; i < q.length; i++) { d = c.toDataURL('image/jpeg', q[i]); if (d.length < 900000) break; }   /* 한 번에 보내는 크기 한도(1MB) 안으로 */
    _img = d; _imgDel = false; imgShow(d);
    el('fImgMsg').innerHTML = '원본 ' + w + '×' + h + ' → <b>1024×1024</b> 로 맞췄습니다' + (w === h ? '.' : ' (비율 유지 · 남는 곳 흰색).')
      + (Math.max(w, h) < 700 ? '<br><span style="color:#a85a00">원본이 작아 키웠습니다 — 조금 흐릴 수 있습니다.</span>' : '');
  };
  im.onerror = function(){ URL.revokeObjectURL(url); _toast('그림을 읽지 못했습니다.', 'err'); };
  im.src = url;
}
(function(){
  var pv = el('fImgPv');
  pv.addEventListener('dragover', function(e){ e.preventDefault(); pv.classList.add('drag'); });
  pv.addEventListener('dragleave', function(){ pv.classList.remove('drag'); });
  pv.addEventListener('drop', function(e){ e.preventDefault(); pv.classList.remove('drag'); if (e.dataTransfer.files[0]) imgPick(e.dataTransfer.files[0]); });
  document.addEventListener('paste', function(e){
    if (!el('bxOv').classList.contains('on')) return;
    var it = (e.clipboardData && e.clipboardData.items) || [];
    for (var i = 0; i < it.length; i++) if (it[i].kind === 'file' && /^image\//.test(it[i].type)) { imgPick(it[i].getAsFile()); e.preventDefault(); return; }
  });
  document.addEventListener('keydown', function(e){ if (e.key === 'Escape' && el('bxOv').classList.contains('on')) bxClose(); });
})();
function bxSave(){
  if (_busy) return;
  var body = { boxSeq: _cur ? _cur.boxSeq : 0 };
  F.forEach(function(k){ body[k.charAt(0).toLowerCase() + k.slice(1)] = el('f'+k).value.trim(); });
  if (!body.prodNm) { _toast('제품명을 입력하세요.', 'warn'); el('fProdNm').focus(); return; }
  var bad = ['packQty','weightKg','volW','volD','volH'].filter(function(k){ return body[k] !== '' && n(body[k]) == null; });
  if (bad.length) { _toast('입수 · 중량 · 체적은 숫자로 적어 주세요.', 'warn'); return; }
  if (_img) { body.img = _img; body.imgW = IMG_PX; body.imgH = IMG_PX; } else if (_imgDel) body.imgDel = true;
  var line = _qLine;
  if (line >= 0 && _q && _q.lines[line]) body.quoteKey = _q.lines[line].key;
  _busy = true; el('bxSaveBtn').disabled = true;
  post('/mangr/boxInfoSave.do', body).then(function(r){
    _busy = false; el('bxSaveBtn').disabled = false;
    if (!r.ok) { _alertBox(r.msg || '저장하지 못했습니다.', { icon:'⚠️' }); return; }
    _toast('저장했습니다.', 'ok');
    var seq = r.boxSeq;
    el('bxOv').classList.remove('on'); _cur = null; _img = null; _qLine = -1;
    bxLoad(function(){ if (line >= 0 && _q && _q.lines[line]) { _q.lines[line].boxSeq = seq; _q.lines[line].sure = true; _q.lines[line].on = true; qRender(); } });
  }).catch(function(e){ _busy = false; el('bxSaveBtn').disabled = false; _alertBox(e.message || '저장하지 못했습니다.', { icon:'⚠️' }); });
}
function bxDel(){
  if (!_cur) return;
  var seq = _cur.boxSeq;
  _confirmBox({ msg: '「' + esc(_cur.prodNm) + '」 을(를) 지울까요?', icon:'🗑', okText:'지우기', okColor:'red', onOk: function(){
    post('/mangr/boxInfoDel.do', { boxSeq: seq }).then(function(r){
      if (!r.ok) { _toast('지우지 못했습니다.', 'err'); return; }
      _toast('지웠습니다.', 'ok'); bxClose(); bxLoad();
    }).catch(function(e){ _toast(e.message, 'err'); });
  } });
}

/* ───────── ② 거래처 양식 만들기 ───────── */
function qPick(inp){
  var f = inp.files[0]; inp.value = '';
  if (!f) return;
  var rd = new FileReader();
  rd.onload = function(){
    var q;
    try { q = boxQuoteParse(XLSX.read(new Uint8Array(rd.result), { type:'array', cellDates:true })); }
    catch (e) { _alertBox('엑셀을 읽지 못했습니다 : ' + e.message, { icon:'⚠️' }); return; }
    if (q.err) { _alertBox(q.err, { icon:'⚠️' }); return; }
    q.lines.forEach(function(l){ var m = boxQuoteMatch(l, _box); l.boxSeq = m.box ? m.box.boxSeq : 0; l.sure = m.sure; l.on = l.main && !!l.item; });
    _q = q; _qName = f.name.replace(/\.[^.]+$/, '');
    el('qFileNm').value = (q.docNo ? q.docNo + ' ' : '') + (q.brand ? q.brand.replace(/[()]/g, '') + '_' : '') + '소모품 기본 정보';
    qRender();
  };
  rd.onerror = function(){ _toast('파일을 읽지 못했습니다.', 'err'); };
  rd.readAsArrayBuffer(f);
}
function boxOf(seq){ for (var i = 0; i < _box.length; i++) if (Number(_box[i].boxSeq) === Number(seq)) return _box[i]; return null; }
/** 그 줄에서 비어 있는 칸 이름들 */
function lackOf(b){
  var L = [];
  if (!Number(b.hasImg)) L.push('이미지'); if (!b.makerNm) L.push('제조사'); if (!b.material) L.push('소재');
  if (n(b.weightKg) == null) L.push('중량'); if (n(b.volW) == null || n(b.volD) == null || n(b.volH) == null) L.push('체적');
  if (!b.centerTxt) L.push('공급센터'); if (!b.leadTxt) L.push('리드타임'); if (!b.shipTxt) L.push('배송');
  return L;
}
function qRender(){
  if (!_q) return;
  var q = _q, h = '', ok = 0, on = 0;
  el('qHd').style.display = '';
  el('qHd').innerHTML = '<span>견적서 <b>' + esc(_qName) + '</b></span>' + (q.docNo ? '<span>문서번호 <b>' + esc(q.docNo) + '</b></span>' : '')
    + (q.recvNm ? '<span>수신 <b>' + esc(q.recvNm) + '</b></span>' : '') + (q.quoteDt ? '<span>견적일 <b>' + esc(q.quoteDt.replace(/(\d{4})(\d{2})(\d{2})/, '$1-$2-$3')) + '</b></span>' : '')
    + '<span class="dim">품목 ' + q.lines.length + '줄</span>';
  var opt = _box.map(function(b){ return [b.boxSeq, b.prodNm + (b.spec ? ' — ' + b.spec : '')]; });
  q.lines.forEach(function(l, i){
    if (l.boxSeq && !boxOf(l.boxSeq)) l.boxSeq = 0;
    var b = l.boxSeq ? boxOf(l.boxSeq) : null, lack = b ? lackOf(b) : [], st;
    if (!b) st = '<span class="tag no">기본 정보 없음</span>';
    else if (lack.length) st = '<span class="tag warn" title="' + esc(lack.join(' · ')) + '">빈 칸 ' + lack.length + ' : ' + esc(lack.slice(0, 3).join('·')) + (lack.length > 3 ? '…' : '') + '</span>';
    else st = '<span class="tag ok">다 채움</span>';
    if (l.on) { on++; if (b && !lack.length) ok++; }
    var sel = '<select class="mt' + (b && !l.sure ? ' guess' : '') + '" onchange="qSet(' + i + ', this.value)"' + (b && !l.sure ? ' title="이름이 비슷해 골라 둔 것입니다 — 맞는지 확인하세요"' : '') + '><option value="0">(고르세요)</option>'
      + opt.map(function(o){ return '<option value="' + o[0] + '"' + (Number(o[0]) === Number(l.boxSeq) ? ' selected' : '') + '>' + esc(o[1]) + '</option>'; }).join('') + '</select>';
    h += '<tr' + (l.on ? '' : ' style="opacity:.55"') + '><td class="c"><input type="checkbox"' + (l.on ? ' checked' : '') + ' onclick="qOn(' + i + ', this.checked)"></td>'
       + '<td>' + esc(l.item) + (l.remark ? ' <span class="dim">' + esc(l.remark) + '</span>' : '') + '</td><td>' + esc(l.spec) + '</td>'
       + '<td class="r">' + fmt(l.qty, 0) + '</td><td class="r"><b>' + fmt(l.amt, 0) + '</b></td><td>' + sel + '</td><td>' + st + '</td>'
       + '<td class="c">' + (b ? '<button type="button" class="btn sm" onclick="qEdit(' + i + ')">고치기</button>' : '<button type="button" class="btn sm pri" onclick="qNew(' + i + ')">＋ 등록</button>') + '</td></tr>';
  });
  el('qBody').innerHTML = h; el('qEmpty').style.display = 'none';
  el('qGo').disabled = !on;
  el('qSum').textContent = on ? '체크한 ' + on + '줄 중 ' + ok + '줄은 다 채움' + (on > ok ? ' · 나머지는 빈 칸이 있는 채로 나갑니다' : '') : '';
  el('qAll').checked = on > 0 && on === q.lines.length;
}
function qOn(i, v){ _q.lines[i].on = v; qRender(); }
function qAll(v){ _q && _q.lines.forEach(function(l){ l.on = v; }); qRender(); }
function qSet(i, seq){ _q.lines[i].boxSeq = Number(seq) || 0; _q.lines[i].sure = true; qRender(); }
function qNew(i){ var l = _q.lines[i]; bxOpen(0, { line: i, prodNm: l.item, spec: l.spec, packQty: l.qty || '' }); }
function qEdit(i){ var l = _q.lines[i]; bxOpen(l.boxSeq); _qLine = i; }
function qExcel(){
  if (!_q || _busy) return;
  var L = _q.lines.filter(function(l){ return l.on; });
  if (!L.length) { _toast('내보낼 줄을 체크하세요.', 'warn'); return; }
  var none = L.filter(function(l){ return !l.boxSeq; }).length;
  var go = function(){
    var lines = L.map(function(l){
      var b = boxOf(l.boxSeq) || {};
      return { boxSeq: l.boxSeq || 0, prodNm: b.prodNm || l.item, makerNm: b.makerNm || '', orderUnit: unitOf(b, l.qty), material: b.material || '', spec: b.spec || l.spec,
               weightKg: b.weightKg, volW: b.volW, volD: b.volD, volH: b.volH, centerTxt: b.centerTxt || '', leadTxt: b.leadTxt || '', price: l.amt || null, shipTxt: b.shipTxt || '' };
    });
    var nm = el('qFileNm').value.trim() || '소모품 기본 정보';
    _busy = true; el('qGo').disabled = true; el('qGo').textContent = '만드는 중…';
    var done = function(){ _busy = false; el('qGo').disabled = false; el('qGo').textContent = '📥 양식 엑셀 만들기'; };
    fetch(CTX + '/mangr/boxInfoExcel.do', { method:'POST', credentials:'same-origin', headers:{ 'Content-Type':'application/json' },
            body: JSON.stringify({ title: el('qTitle').value.trim(), fileNm: nm, lines: lines, docNo: _q.docNo, recvNm: _q.recvNm, quoteDt: _q.quoteDt, quoteNm: _qName }) })
      .then(function(r){
        if (r.status === 401) throw new Error('로그인이 끊겼습니다. 다시 로그인해 주세요.');
        if (!r.ok) return r.text().then(function(t){ throw new Error(t || '엑셀을 만들지 못했습니다.'); });
        _histOk = Number(r.headers.get('X-Box-Hist')) > 0;
        return r.blob();
      })
      .then(function(bl){
        done();
        saveBlob(bl, nm);
        _toast(_histOk ? '엑셀을 만들었습니다 — ③ 이력에도 남겼습니다.' : '엑셀을 만들었습니다 — 내려받기 폴더를 확인하세요.', 'ok');
        _hs = null;
        /* 맞춘 것 기억 — 다음에 같은 견적 줄이면 자동으로 찾는다 */
        var items = L.filter(function(l){ return l.boxSeq; }).map(function(l){ return { boxSeq: l.boxSeq, quoteKey: l.key }; });
        if (items.length) post('/mangr/boxInfoKey.do', { items: items }).then(function(){ items.forEach(function(x){ var b = boxOf(x.boxSeq); if (b) b.quoteKey = x.quoteKey; }); }).catch(function(){});
      })
      .catch(function(e){ done(); _alertBox(e.message || '엑셀을 만들지 못했습니다.', { icon:'⚠️' }); });
  };
  if (none) _confirmBox({ msg: '기본 정보를 고르지 않은 줄이 ' + none + '줄 있습니다.<br>그 줄은 품목 · 규격 · 매입가만 들어가고 나머지는 빈 칸으로 나갑니다. 그대로 만들까요?', icon:'❓', okText:'그대로 만들기', onOk: go });
  else go();
}

/* ───────── ③ 만든 양식 이력 ───────── */
var _hs = null, _hv = 0, _histOk = false;
function saveBlob(bl, nm){
  var a = document.createElement('a'), u = URL.createObjectURL(bl);
  a.href = u; a.download = String(nm).replace(/\.xlsx$/i, '').replace(/[\\\/:*?"<>|]/g, ' ') + '.xlsx'; document.body.appendChild(a); a.click();
  setTimeout(function(){ document.body.removeChild(a); URL.revokeObjectURL(u); }, 1500);
}
function hsLoad(force){
  if (_hs && !force) { hsRender(); return; }
  post('/mangr/boxFormHistList.do').then(function(r){
    if (!r.ok) { _hs = null; el('hsBody').innerHTML = ''; el('hsCnt').textContent = ''; el('hsEmpty').style.display = ''; el('hsEmpty').textContent = r.msg || '이력을 읽지 못했습니다.'; return; }
    _hs = r.data || []; hsRender();
  }).catch(function(e){ _toast(e.message || '이력을 읽지 못했습니다.', 'err'); });
}
function hsOf(seq){ for (var i = 0; _hs && i < _hs.length; i++) if (Number(_hs[i].histSeq) === Number(seq)) return _hs[i]; return null; }
function hsRender(){
  if (!_hs) return;
  var q = el('hsQ').value.trim().toLowerCase(), h = '', c = 0;
  _hs.forEach(function(x){
    if (q && (x.docNo + ' ' + x.recvNm + ' ' + x.fileNm + ' ' + x.quoteNm).toLowerCase().indexOf(q) < 0) return;
    c++;
    h += '<tr><td class="c">' + esc(String(x.regDttm).slice(0, 16)) + '</td><td class="c"><b>' + esc(x.docNo) + '</b></td><td class="c">' + esc(x.recvNm) + '</td>'
       + '<td class="c">' + esc(String(x.quoteDt).replace(/(\d{4})(\d{2})(\d{2})/, '$1-$2-$3')) + '</td><td>' + esc(x.quoteNm) + '</td><td>' + esc(x.fileNm) + '</td>'
       + '<td class="r">' + fmt(x.lineCnt, 0) + '</td><td class="r">' + fmt(x.sumAmt, 0) + '</td><td class="c">' + esc(x.regNm) + '</td>'
       + '<td class="c"><button type="button" class="btn sm" onclick="hsView(' + x.histSeq + ')">보기</button> <button type="button" class="btn sm" onclick="hsExcel(' + x.histSeq + ')">📥 엑셀</button> '
       + '<button type="button" class="btn sm" onclick="hsView(' + x.histSeq + ', true)">🖨 인쇄</button> <button type="button" class="btn sm red" onclick="hsDel(' + x.histSeq + ')">지우기</button></td></tr>';
  });
  el('hsBody').innerHTML = h;
  el('hsCnt').textContent = _hs.length ? (q ? c + ' / ' + _hs.length + '건' : _hs.length + '건') : '';
  el('hsEmpty').style.display = c ? 'none' : '';
  el('hsEmpty').textContent = _hs.length ? '검색 결과가 없습니다.' : '아직 만든 양식이 없습니다. ② 탭에서 양식 엑셀을 만들면 여기에 남습니다.';
}
function hsExcel(seq){
  var x = hsOf(seq); if (!x || _busy) return;
  _busy = true;
  fetch(CTX + '/mangr/boxFormHistExcel.do', { method:'POST', credentials:'same-origin', headers:{ 'Content-Type':'application/json' }, body: JSON.stringify({ histSeq: seq }) })
    .then(function(r){
      if (r.status === 401) throw new Error('로그인이 끊겼습니다. 다시 로그인해 주세요.');
      if (!r.ok) return r.text().then(function(t){ throw new Error(t || '엑셀을 만들지 못했습니다.'); });
      return r.blob();
    })
    .then(function(bl){ _busy = false; saveBlob(bl, x.fileNm || '소모품 기본 정보'); _toast('엑셀을 다시 만들었습니다 — 내려받기 폴더를 확인하세요.', 'ok'); })
    .catch(function(e){ _busy = false; _alertBox(e.message || '엑셀을 만들지 못했습니다.', { icon:'⚠️' }); });
}
function hsDel(seq){
  var x = hsOf(seq); if (!x) return;
  _confirmBox({ msg: '이 이력을 지울까요?<br>' + esc(x.docNo || x.fileNm), icon:'🗑', okText:'지우기', okColor:'red', onOk: function(){
    post('/mangr/boxFormHistDel.do', { histSeq: seq }).then(function(r){ if (!r.ok) { _toast('지우지 못했습니다.', 'err'); return; } _toast('지웠습니다.', 'ok'); hsLoad(true); }).catch(function(e){ _toast(e.message, 'err'); });
  } });
}
/** 그때 내용 보기 — 양식과 같은 칸 차례. print = 다 그려지면 바로 인쇄 */
function hsView(seq, print){
  var x = hsOf(seq); if (!x) return;
  post('/mangr/boxFormHistOne.do', { histSeq: seq }).then(function(r){
    if (!r.ok) { _alertBox(r.msg || '이력을 읽지 못했습니다.', { icon:'⚠️' }); return; }
    var q = r.req || {}, L = q.lines || [], h = '';
    h += '<div class="pv-t">' + esc(q.title || '□ 소모품 기본 정보') + '</div>'
       + '<div class="pv-s">' + [x.docNo ? '문서번호 ' + esc(x.docNo) : '', x.recvNm ? '수신 ' + esc(x.recvNm) : '', '만든 때 ' + esc(String(x.regDttm).slice(0, 16)), esc(x.fileNm)].filter(Boolean).join(' · ') + '</div>'
       + '<table class="pv"><thead><tr><th rowspan="2">번호</th><th rowspan="2">제품 이미지</th><th rowspan="2">제품명</th><th rowspan="2">제조사<br>(원산지)</th><th rowspan="2">발주 단위</th><th rowspan="2">제품 소재</th>'
       + '<th rowspan="2">제품 규격</th><th rowspan="2">중량/KG</th><th colspan="3">체적/cm</th><th rowspan="2">공급센터</th><th rowspan="2">리드타임</th><th rowspan="2">매입가(원)<br>*VAT별도</th><th rowspan="2">배송 방법</th></tr>'
       + '<tr><th>가로</th><th>세로</th><th>높이</th></tr></thead><tbody>';
    L.forEach(function(l, i){
      var b = l.boxSeq ? boxOf(l.boxSeq) : null;
      h += '<tr><td>' + (i + 1) + '</td><td>' + (b && Number(b.hasImg) ? '<img src="' + imgUrl(b) + '" alt="">' : '') + '</td><td>' + esc(l.prodNm) + '</td><td>' + esc(l.makerNm) + '</td><td>' + esc(l.orderUnit) + '</td><td>' + esc(l.material) + '</td>'
         + '<td>' + esc(l.spec) + '</td><td>' + fmt(l.weightKg, 1) + '</td><td>' + fmt(l.volW, 1) + '</td><td>' + fmt(l.volD, 1) + '</td><td>' + fmt(l.volH, 1) + '</td>'
         + '<td>' + esc(l.centerTxt) + '</td><td>' + esc(l.leadTxt) + '</td><td>' + fmt(l.price, 0) + '</td><td>' + esc(l.shipTxt) + '</td></tr>';
    });
    h += '</tbody></table>';
    _hv = seq; el('hvT').textContent = '만든 양식 — ' + (x.docNo || x.fileNm); el('hvBody').innerHTML = h; el('hvOv').classList.add('on');
    if (print) hvPrint();
  }).catch(function(e){ _toast(e.message || '이력을 읽지 못했습니다.', 'err'); });
}
function hvClose(){ el('hvOv').classList.remove('on'); _hv = 0; }
/** 인쇄 — 그림이 다 뜬 뒤에. 보기 창만 종이에 나간다(A4 가로) */
function hvPrint(){
  var im = el('hvBody').querySelectorAll('img'), left = 0, go = function(){ document.body.classList.add('printing'); setTimeout(function(){ window.print(); }, 60); };
  for (var i = 0; i < im.length; i++) if (!im[i].complete) { left++; im[i].addEventListener('load', one); im[i].addEventListener('error', one); }
  function one(){ if (--left <= 0) go(); }
  if (!left) go();
}
window.addEventListener('afterprint', function(){ document.body.classList.remove('printing'); });
document.addEventListener('keydown', function(e){ if (e.key === 'Escape' && el('hvOv').classList.contains('on') && !el('bxOv').classList.contains('on')) hvClose(); });

bxLoad();
</script>
</body>
</html>
