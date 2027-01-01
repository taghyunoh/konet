/* ============================================================================
   박스 기본 정보 — 견적서 엑셀 읽기 · 품목 맞추기 (2027-01-01)
   · 사용자 「첫 번째 엑셀(견적서)에 근거해 두 번째 엑셀(거래처 양식 — 소모품 기본 정보)을 채워서 보내려고」
   · boxQuoteParse(wb)  : 견적서 엑셀(전역 XLSX 로 읽은 워크북) → {docNo, recvNm, quoteDt, brand, lines:[{item, spec, box, qty, price, amt, remark, main, key}]}
       머리글은 글자로 찾는다(「품목」「규격」 줄 · 그 줄이나 다음 줄의 「단가」「금액」) — 칸 자리가 달라도 읽힌다.
       main = 첫 품목 묶음(빈 줄이 나오기 전). 빈 줄 뒤의 줄(다른 안 · 샘플 제작비)은 기본으로 체크를 뺀다.
   · boxQuoteMatch(line, boxes) : 그 줄에 맞는 박스 기본 정보 — {box, sure}. sure = 전에 맞춰 둔 줄(quoteKey) 이거나 이름·규격이 똑같다.
   · boxQuoteKey(item, spec)    : 맞춘 것을 기억하는 열쇠(띄어쓰기·기호 무시)
   ⚠화면 = WEB-INF/jsp/main/mangr/boxInfo.jsp. 고치면 그 화면의 ?v= 를 올릴 것.
   ============================================================================ */
(function (w) {
  'use strict';
  function t(v) { return v == null ? '' : String(v).replace(/\r\n/g, '\n').trim(); }
  function sq(v) { return t(v).replace(/\s+/g, ''); }
  function norm(v) { return t(v).toLowerCase().replace(/[\s()\[\]{}·,.\-_\/*×x"'“”]/g, ''); }
  function num(v) { if (typeof v === 'number') return isFinite(v) ? v : 0; var x = Number(t(v).replace(/[,\s원]/g, '')); return isFinite(x) ? x : 0; }
  function one(v) { return t(v).replace(/\s*\n\s*/g, ' ').replace(/\s{2,}/g, ' '); }   // 칸 안 줄바꿈 → 한 줄
  /** 낱말(2자 이상) — 괄호 안(상표 「(아임도넛)」)은 뺀다: 모든 품목에 똑같이 붙어 있어 구별이 안 된다 */
  function words(v) { return t(v).toLowerCase().replace(/\([^)]*\)/g, ' ').split(/[\s,·\/*×\-_\[\]{}"'“”]+/).filter(function (x) { return x.length >= 2; }); }
  function key(item, spec) { return norm(item) + '|' + norm(spec); }

  function grid(ws) {
    var X = w.XLSX, ref = ws['!ref']; if (!ref) return [];
    var rg = X.utils.decode_range(ref), g = [];
    for (var r = rg.s.r; r <= rg.e.r; r++) {
      var row = [];
      for (var c = rg.s.c; c <= rg.e.c; c++) { var cell = ws[X.utils.encode_cell({ r: r, c: c })]; row.push(cell ? (cell.v == null ? '' : cell.v) : ''); }
      g.push(row);
    }
    return g;
  }
  function findCol(row, re) { for (var c = 0; c < row.length; c++) if (re.test(sq(row[c]))) return c; return -1; }
  /** 이름표 칸 오른쪽의 첫 값 */
  function after(g, re, maxRow) {
    for (var r = 0; r < Math.min(g.length, maxRow); r++) for (var c = 0; c < g[r].length; c++) if (re.test(sq(g[r][c]))) {
      for (var k = c + 1; k < g[r].length; k++) if (t(g[r][k]) !== '') return g[r][k];
    }
    return '';
  }
  function d8(v) {
    if (v instanceof Date) return v.getFullYear() + ('0' + (v.getMonth() + 1)).slice(-2) + ('0' + v.getDate()).slice(-2);
    if (typeof v === 'number' && v > 30000 && v < 80000) { var d = new Date(Math.round((v - 25569) * 86400000)); return d.getUTCFullYear() + ('0' + (d.getUTCMonth() + 1)).slice(-2) + ('0' + d.getUTCDate()).slice(-2); }
    var m = t(v).match(/(\d{4})\D+(\d{1,2})\D+(\d{1,2})/); return m ? m[1] + ('0' + m[2]).slice(-2) + ('0' + m[3]).slice(-2) : t(v).replace(/\D/g, '').slice(0, 8);
  }

  function parse(wb) {
    var out = { docNo: '', recvNm: '', quoteDt: '', brand: '', lines: [], err: '' };
    if (!wb || !wb.SheetNames || !wb.SheetNames.length) { out.err = '시트가 없습니다.'; return out; }
    var g = null, hr = -1, si;
    for (si = 0; si < wb.SheetNames.length && hr < 0; si++) {
      g = grid(wb.Sheets[wb.SheetNames[si]]);
      for (var r = 0; r < Math.min(g.length, 60); r++) if (findCol(g[r], /^품목$|^품명$|^품목명$/) >= 0 && findCol(g[r], /규격/) >= 0) { hr = r; break; }
    }
    if (hr < 0) { out.err = '「품목」「규격」 머리글 줄을 찾지 못했습니다 — 견적서 엑셀이 맞는지 확인하세요.'; return out; }
    var H = g[hr], H2 = g[hr + 1] || [];
    var cItem = findCol(H, /^품목$|^품명$|^품목명$/), cSpec = findCol(H, /규격/), cBox = findCol(H, /^단위/), cQty = findCol(H, /^수량/), cRmk = findCol(H, /^비고/);
    var two = findCol(H2, /^단가$/) >= 0 || findCol(H2, /^금액$/) >= 0;
    var P = two ? H2 : H, cPrice = findCol(P, /^단가/), cAmt = findCol(P, /^금액/);
    out.docNo = t(after(g, /^문서번호/, hr)); out.recvNm = t(after(g, /^수신/, hr)).replace(/\s*귀하\s*$/, ''); out.quoteDt = d8(after(g, /^견적일/, hr));
    for (var i = 0; i < hr; i++) for (var j = 0; j < g[i].length; j++) { var m = t(g[i][j]).match(/["“]\s*(\([^)]+\)|[^"”]+?)\s*["”]\s*제품/); if (m && !out.brand) out.brand = m[1]; }
    var gap = false, seen = false;
    for (var rr = hr + (two ? 2 : 1); rr < g.length; rr++) {
      var row = g[rr], item = one(row[cItem]), spec = cSpec >= 0 ? one(row[cSpec]) : '';
      var qty = cQty >= 0 ? num(row[cQty]) : 0, price = cPrice >= 0 ? num(row[cPrice]) : 0, amt = cAmt >= 0 ? num(row[cAmt]) : 0;
      if (!item && !spec) { if (seen) gap = true; continue; }
      if (/^합계|^총계|^소계|^※|^\*/.test(sq(item))) continue;
      if (!amt && qty && price) amt = Math.round(qty * price);
      if (!amt && !qty && !price) continue;           // 글만 있는 줄(안내)
      seen = true;
      out.lines.push({ item: item, spec: spec, box: cBox >= 0 ? num(row[cBox]) : 0, qty: qty, price: price, amt: amt,
                       remark: cRmk >= 0 ? t(row[cRmk]) : '', main: !gap, key: key(item, spec) });
    }
    if (!out.lines.length) out.err = '품목 줄을 찾지 못했습니다.';
    return out;
  }

  function match(line, boxes) {
    var k = line.key, ni = norm(line.item), ns = norm(line.spec), best = null, bs = 0, i, b;
    for (i = 0; i < boxes.length; i++) if (boxes[i].quoteKey && boxes[i].quoteKey === k) return { box: boxes[i], sure: true };
    var wi = words(line.item), ws = words(line.spec), tie = false;
    for (i = 0; i < boxes.length; i++) {
      b = boxes[i]; var bn = norm(b.prodNm), bp = norm(b.spec), all = bn + ' ' + bp, s = 0, hit = 0, k2;
      if (ni && norm(b.prodNm) === ni) s += 6;
      if (ns && bp === ns) s += 6;
      for (k2 = 0; k2 < wi.length; k2++) if (all.indexOf(norm(wi[k2])) >= 0) hit++;
      if (wi.length) s += 4 * hit / wi.length;                       // 품목 낱말이 얼마나 들어 있나
      for (hit = 0, k2 = 0; k2 < ws.length; k2++) if (all.indexOf(norm(ws[k2])) >= 0) hit++;
      if (ws.length) s += 2 * hit / ws.length;                       // 규격 낱말
      if (s > bs + 0.001) { bs = s; best = b; tie = false; } else if (best && Math.abs(s - bs) <= 0.001) tie = true;
    }
    return best && bs >= 3 && !tie ? { box: best, sure: bs >= 12 } : { box: null, sure: false };
  }

  /* ───────── 거래처 요청 양식 읽기 (2027-01-01 사용자 「2번은 요청 엑셀에 따라 계속 바뀌네요」) ─────────
     boxFormParse(wb) : 거래처가 보낸 요청 엑셀의 «머리글»만 읽는다 → {rows, merges, widths, cols, heads, err}
       rows   = 맨 위부터 머리글 끝 줄까지의 글(제목 줄 포함) · merges = 그 안의 병합 [r1,c1,r2,c2] · widths = 칸 폭(글자 수)
       heads  = 칸마다 머리글(윗줄 + 아랫줄 — 「체적/cm 가로」) · cols = 칸마다 무엇을 넣을지(FIELDS 의 열쇠 · 모르면 '')
     머리글 줄 = 아는 낱말(제품명·규격·제조사…)이 가장 많이 든 줄. 그 줄에서 아래로 병합된 칸이 있으면 머리글은 두 줄. */
  var FIELDS = [
    ['no', '번호', /^(번호|no\.?|순번|연번)$/i], ['img', '제품 이미지', /이미지|사진|image/i],
    ['volW', '체적 가로', /(체적|박스|크기|사이즈).*가로|^가로/], ['volD', '체적 세로', /(체적|박스|크기|사이즈).*세로|^세로/], ['volH', '체적 높이', /(체적|박스|크기|사이즈).*높이|^높이/],
    ['vol', '체적(가로*세로*높이)', /체적|박스(규격|크기|사이즈)/], ['prodCd', '품목코드', /(품목|제품|상품)코드|^코드$/],
    ['prodNm', '제품명', /제품명|품명|품목명|상품명|^품목$/], ['makerNm', '제조사(원산지)', /제조사|제조원|원산지/],
    ['weightKg', '중량(kg)', /^중량|^무게|중량\/|무게\//], ['orderUnit', '발주 단위', /^발주단위|^주문단위|^단위/], ['packQty', '박스 입수', /입수/], ['material', '제품 소재', /소재|재질/], ['spec', '제품 규격', /규격/],
    ['centerTxt', '공급센터', /센터/], ['leadTxt', '리드타임', /리드타임|납기/],
    ['price', '매입가(견적 금액)', /매입가|공급가|단가|가격|금액/], ['shipTxt', '배송 방법', /배송/], ['remark', '비고(견적서)', /비고|moq/i]
  ];
  function fieldOf(head) { var h = sq(head); if (!h) return ''; for (var i = 0; i < FIELDS.length; i++) if (FIELDS[i][2].test(h)) return FIELDS[i][0]; return ''; }
  function formParse(wb) {
    var X = w.XLSX, out = { rows: [], merges: [], widths: [], cols: [], heads: [], err: '' };
    if (!wb || !wb.SheetNames || !wb.SheetNames.length) { out.err = '시트가 없습니다.'; return out; }
    var ws = null, g = null, hr = -1, best = 0, si, r, c;
    for (si = 0; si < wb.SheetNames.length; si++) {
      var gg = grid(wb.Sheets[wb.SheetNames[si]]);
      for (r = 0; r < Math.min(gg.length, 40); r++) { var hit = 0; for (c = 0; c < gg[r].length; c++) if (fieldOf(gg[r][c])) hit++; if (hit > best) { best = hit; hr = r; g = gg; ws = wb.Sheets[wb.SheetNames[si]]; } }
    }
    if (hr < 0 || best < 3) { out.err = '머리글 줄(제품명 · 규격 · 제조사 같은 칸 이름)을 찾지 못했습니다 — 거래처 요청 양식이 맞는지 확인하세요.'; return out; }
    var rg = X.utils.decode_range(ws['!ref']), r0 = rg.s.r, c0 = rg.s.c, mg = (ws['!merges'] || []).map(function (m) { return [m.s.r - r0, m.s.c - c0, m.e.r - r0, m.e.c - c0]; });
    var he = hr; mg.forEach(function (m) { if (m[0] === hr && m[2] > he && m[2] <= hr + 2) he = m[2]; });
    var nc = 0; for (r = 0; r <= he; r++) for (c = 0; c < g[r].length; c++) if (t(g[r][c]) !== '' && c + 1 > nc) nc = c + 1;
    mg.forEach(function (m) { if (m[0] <= he && m[0] >= hr && m[3] + 1 > nc) nc = m[3] + 1; });
    for (r = 0; r <= he; r++) { var row = []; for (c = 0; c < nc; c++) row.push(t(g[r][c])); out.rows.push(row); }
    /* 위쪽 빈 줄(r0 앞)·빈 칸(c0 앞)도 자리를 지킨다 — 거래처 양식과 같은 칸에 들어가게 */
    out.rowOff = r0; out.colOff = c0; out.headFrom = hr; out.headTo = he;
    out.merges = mg.filter(function (m) { return m[0] <= he && m[2] <= he && m[3] < nc; });
    var wc = ws['!cols'] || [];
    for (c = 0; c < nc; c++) { var cw = wc[c + c0]; out.widths.push(cw ? Math.round((cw.wch || cw.width || (cw.wpx ? cw.wpx / 7 : 0) || 10) * 100) / 100 : 10); }
    for (c = 0; c < nc; c++) {
      var top = '', k; for (k = c; k >= 0 && !top; k--) { top = t(g[hr][k]); if (top && k < c) { var span = false; mg.forEach(function (m) { if (m[0] === hr && m[1] === k && m[3] >= c) span = true; }); if (!span) top = ''; break; } }
      var sub = he > hr ? t(g[he][c]) : '', head = (top + (sub && sub !== top ? ' ' + sub : '')).replace(/\s+/g, ' ').trim();
      out.heads.push(head); out.cols.push(fieldOf(head));
    }
    return out;
  }

  w.boxFormParse = formParse; w.boxFormFields = FIELDS.map(function (f) { return [f[0], f[1]]; });
  w.boxQuoteParse = parse; w.boxQuoteMatch = match; w.boxQuoteKey = key;
})(typeof window !== 'undefined' ? window : globalThis);
