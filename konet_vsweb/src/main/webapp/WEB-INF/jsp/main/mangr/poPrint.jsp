<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>발주서<c:if test="${not empty mst}"> — ${mst.vendorNm}</c:if></title>
<!--
  발주서 인쇄/공개 보기 (2026-09-03 신설)
  · /mangr/poPrint.do?poSeq=   : 로그인 사용자의 인쇄 창 (버튼 : 🖨 인쇄 · 닫기)
  · /pub/po.do?t=토큰          : 카톡 카드가 여는 공개 페이지 — 로그인 없이 이 발주서 하나만 읽는다(pub=true). 토큰이 틀리면 안내만.
  · 양식은 홀세일닥터 발주서와 같은 꼴 : 발주일 · 거래처 귀하 · 합계액 | 공급받는자(우리 회사) | 품목 20줄 | 공급가·세액·합계
  · 카톡 카드 미리보기(og:) 태그 — 링크만 붙여 넣어도 제목·설명이 보인다
-->
<c:if test="${not empty mst}">
<meta property="og:title" content="발주서 — ${mst.vendorNm} (${fn:substring(mst.poDt,0,4)}-${fn:substring(mst.poDt,4,6)}-${fn:substring(mst.poDt,6,8)})">
<meta property="og:description" content="합계 <fmt:formatNumber value="${mst.totAmt}" pattern="#,##0"/>원 · 품목 ${fn:length(items)}종 · ${comp.compNm}">
</c:if>
<style>
  *{ box-sizing:border-box; }
  body{ margin:0; background:#f2f3f5; font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#111; font-size:13px; }
  .bar{ display:flex; gap:8px; align-items:center; padding:10px 14px; background:#fff; border-bottom:1px solid #dbe2ea; }
  .bar b{ font-size:15px; color:#137a6c; margin-right:auto; }
  .bar button{ height:34px; padding:0 14px; border:1px solid #cfd8e3; border-radius:7px; background:#fff; font-weight:700; cursor:pointer; font-size:13px; }
  .bar button.p{ background:#137a6c; color:#fff; border-color:#137a6c; }
  .sheet{ width:210mm; min-height:297mm; margin:14px auto; background:#fff; padding:12mm 10mm; box-shadow:0 4px 20px rgba(0,0,0,.12); }
  table{ border-collapse:collapse; width:100%; table-layout:fixed; }
  td,th{ border:1px solid #222; padding:4px 5px; font-size:12.5px; height:26px; }
  .items thead td{ white-space:nowrap; font-size:12px; padding:4px 2px; }
  .items td.r{ font-size:12px; letter-spacing:-0.2px; }
  h1{ text-align:center; font-size:30px; letter-spacing:12px; margin:0 0 10px; }
  .hd td{ height:28px; }
  .k{ background:#f6f7f9; text-align:center; font-weight:700; }
  .r{ text-align:right; } .c{ text-align:center; } .l{ text-align:left; }
  .items td{ height:26px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  /* ★넘치면 두 줄 (2026-09-10 「주소·품명·규격 넘어가면 두 줄로」) — 줄 높이(26px)는 그대로 두고
     그 안에서 글자를 한 단계 줄여 두 줄로 접는다. 세 번째 줄부터는 자른다(줄 높이가 커지면 장이 밀린다).
     어느 칸이 넘치는지는 아래 script 가 그린 뒤 재서 .w2 를 붙인다(안 넘치면 종전 그대로). */
  td.wrap .tx{ display:block; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  td.w2 .tx{ display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; white-space:normal; word-break:break-all;
             line-height:1.1; font-size:10px; text-overflow:clip; }
  td.w2{ padding-top:1px; padding-bottom:1px; }
  .items thead td{ background:#f6f7f9; font-weight:700; text-align:center; }
  .foot td{ font-weight:700; }
  .items .ld{ font-size:11px; font-weight:800; white-space:nowrap; }   /* 품명 뒤 (입고 12/18) — 이 줄만 입고예정일이 다를 때 (2026-12-09) */
  .foot td .due{ font-weight:800; font-size:13.5px; margin-bottom:3px; }   /* 비고 칸 맨 위 입고예정일 줄 (2026-12-08) */
  .none{ text-align:center; padding:60px 20px; color:#8a97a4; font-size:16px; }
  /* 회사 도장 (2026-09-19 「발주서·견적서·거래명세표 나갈 때 회사 도장」) — 거래명세표(stmt-sheet)와 같은 수법 :
     성명 칸 오른쪽에 겹쳐 찍고 칸 높이는 안 늘린다(그림이 칸 밖으로 비어져 나온다). 도장 = 회사 정보 수정 ② 에서 올린 것 */
  td.stc{ position:relative; overflow:visible; }
  img.stamp{ position:absolute; right:4px; top:50%; transform:translateY(-50%); height:52px; max-width:60%;   /* 2026-10-27 「도장 키워줘」 40→52px (견적서 56px) */ object-fit:contain; opacity:.92;
             pointer-events:none; z-index:2; -webkit-print-color-adjust:exact; print-color-adjust:exact; }
  /* ★인쇄 머리글·바닥글(주소·날짜·쪽번호) 안 나오게 — @page 여백 0 + 종이 여백은 .sheet padding 으로 (일계장 dayBook 과 같은 수법, 2026-10-03) */
  @media print { body{ background:#fff; } .bar{ display:none; } .sheet{ width:auto; min-height:auto; margin:0; padding:12mm 10mm; box-shadow:none; } @page{ size:A4 portrait; margin:0; } }
</style>
</head>
<body>
<div class="bar">
  <b>📋 발주서<c:if test="${not empty mst}"> — ${mst.vendorNm} · ${fn:substring(mst.poDt,0,4)}-${fn:substring(mst.poDt,4,6)}-${fn:substring(mst.poDt,6,8)} · ${mst.poNo}</c:if></b>
  <button class="p" onclick="window.print()">🖨 인쇄</button>
  <c:if test="${!pub}"><button onclick="window.close()">닫기</button></c:if>
</div>
<div class="sheet">
<c:choose>
<c:when test="${empty mst}">
  <div class="none">발주서를 찾을 수 없습니다.<br><span style="font-size:13px">링크가 잘못되었거나 발주서가 삭제되었습니다.</span></div>
</c:when>
<c:otherwise>
  <h1>발 주 서</h1>
  <table class="hd">
    <colgroup><col style="width:16%"><col style="width:16%"><col style="width:4%"><col style="width:12%"><col style="width:22%"><col style="width:9%"><col style="width:21%"></colgroup>
    <fmt:parseNumber var="pm" value="${fn:substring(mst.poDt,4,6)}" integerOnly="true"/><fmt:parseNumber var="pd" value="${fn:substring(mst.poDt,6,8)}" integerOnly="true"/>
    <tr><td colspan="2" class="c">${fn:substring(mst.poDt,0,4)}년 ${pm}월 ${pd}일</td>
        <td rowspan="4" class="c" style="font-weight:700; line-height:1.15">공<br>급<br>받<br>는<br>자</td>
        <td class="k">등록번호</td><td colspan="3" class="c">${comp.busiNum}</td></tr>
    <tr><td colspan="2" class="c">아래와 같이 발주합니다.</td>
        <%-- 도장은 data:image/ 로 시작할 때만(저장 때 서버가 이 꼴만 받는다 — 두 번째 문지기) --%>
        <c:set var="stampOk" value="${not empty comp.stampImg and fn:startsWith(comp.stampImg, 'data:image/')}"/>
        <td class="k">상호</td><td class="c">${comp.compNm}</td><td class="k">성명</td><td class="c${stampOk ? ' stc' : ''}">${comp.compCeo}<c:if test="${stampOk}"><img class="stamp" alt="" src="${comp.stampImg}"></c:if></td></tr>
    <tr><td colspan="2" class="r"><b>${mst.vendorNm}</b> 귀하</td>
        <td class="k">사업장</td><td colspan="3" class="l wrap"><div class="tx">${comp.compAddr}</div></td></tr>
    <tr><td class="k">합계액</td><td class="r"><b><fmt:formatNumber value="${mst.totAmt}" pattern="#,##0"/></b> 원정</td>
        <td class="k">전화번호</td><td colspan="3" class="c">${comp.compTel}</td></tr>   <%-- 전화번호 칸 · 선 표시 (2026-09-03 「전화번호 추가 선표시」) --%>
  </table>
  <table class="items" style="margin-top:6px">
    <colgroup><col style="width:6%"><col style="width:31%"><col style="width:12%"><col style="width:13%"><col style="width:8%"><col style="width:16%"><col style="width:14%"></colgroup>
    <thead><tr><td>번호</td><td>품명</td><td>규격</td><td>BOX/EA수량</td><td>총수량</td><td>BOX/EA단가</td><td>공급가액</td></tr></thead>
    <tbody>
    <c:forEach var="it" items="${items}" varStatus="s">
      <tr><td class="c">${s.index + 1}</td><td class="l wrap" title="${it.prodNm}"><div class="tx">${it.prodNm}<c:if test="${not empty it.dueTxt}"> <span class="ld">(입고 ${it.dueTxt})</span></c:if></div></td><%-- (입고 12/18) = 이 줄만 입고예정일이 다를 때(2026-12-09 줄별 입고예정일) — 컨트롤러 poFillPrint 가 머리 예정일과 다른 줄에만 dueTxt 를 싣는다 --%><td class="l wrap" title="${it.spec}"><div class="tx">${it.spec}</div></td>
          <td class="r"><fmt:formatNumber value="${it.boxQty}" pattern="#,##0.##"/>/<fmt:formatNumber value="${it.eaQty}" pattern="#,##0.##"/></td>
          <td class="r"><fmt:formatNumber value="${it.qty}" pattern="#,##0.##"/></td>
          <td class="r"><fmt:formatNumber value="${it.unitPrice * (empty it.packQty or it.packQty == 0 ? 1 : it.packQty)}" pattern="#,##0"/>/<fmt:formatNumber value="${it.unitPrice}" pattern="#,##0"/></td>
          <td class="r"><fmt:formatNumber value="${vatInc ? it.totAmt : it.supplyAmt}" pattern="#,##0"/></td></tr>   <%-- 부가세 포함 거래처 = 그 줄 매입금액 (2026-11-16) --%>
    </c:forEach>
    <c:forEach begin="${fn:length(items) + 1}" end="20" var="i"><tr><td class="c">${i}</td><td></td><td></td><td></td><td></td><td></td><td></td></tr></c:forEach>
    </tbody>
    <tfoot class="foot">
      <%-- ★입고예정일 (2026-12-08 사용자 「발주서 인쇄에도 입고예정일 나오게」 → 비고 칸 캡처 「여기에 찍는것으로 · 예정일 없으면 (안 찍음)」)
           — 비고 칸 맨 위에 굵게 한 줄(.due), 그 밑에 비고 글. 예정일이 없으면 그 줄이 없고 종전 그대로. 잠깐 머리표 맨 아래 줄에 넣었다가 이 자리로 옮겼다.
           글 = 컨트롤러 poFillPrint 가 만든 dueTxt(「2026년 12월 23일 (수)」). 이 JSP 는 카톡 공개 페이지(/pub/po.do)도 같이 쓴다 --%>
      <%-- ★부가세 포함 거래처 = 양식은 같고 세액만 비운다 (2026-11-16 「양식은 다른 것과 동일하게 · 부가세 표시만 하지 말고」) — 공급가 총액 = 합계 --%>
      <c:choose><c:when test="${vatInc}">
      <tr><td class="k">비고</td><td colspan="2" class="l" rowspan="3" style="vertical-align:top; white-space:normal"><c:if test="${not empty mst.dueTxt}"><div class="due">입고예정일 : ${mst.dueTxt}</div></c:if><c:choose><c:when test="${not empty mst.dlvTo}"><div class="due">입고 장소 : <c:out value="${mst.dlvTo}"/></div></c:when><c:when test="${not empty mst.whNm}"><div class="due">입고 장소 : <c:out value="${mst.whNm}"/></div></c:when></c:choose>${mst.remark}</td><td colspan="3" class="c">공 급 가 총 액</td><td class="r"><fmt:formatNumber value="${mst.totAmt}" pattern="#,##0"/></td></tr>
      <tr><td style="border-right:0"></td><td colspan="3" class="c">세 액 ( 부가가치세 )</td><td class="r"></td></tr>
      <tr><td style="border-right:0"></td><td colspan="3" class="c">합 계 금 액</td><td class="r"><fmt:formatNumber value="${mst.totAmt}" pattern="#,##0"/></td></tr>
      </c:when><c:otherwise>
      <tr><td class="k">비고</td><td colspan="2" class="l" rowspan="3" style="vertical-align:top; white-space:normal"><c:if test="${not empty mst.dueTxt}"><div class="due">입고예정일 : ${mst.dueTxt}</div></c:if><c:choose><c:when test="${not empty mst.dlvTo}"><div class="due">입고 장소 : <c:out value="${mst.dlvTo}"/></div></c:when><c:when test="${not empty mst.whNm}"><div class="due">입고 장소 : <c:out value="${mst.whNm}"/></div></c:when></c:choose>${mst.remark}</td><td colspan="3" class="c">공 급 가 총 액</td><td class="r"><fmt:formatNumber value="${mst.supplyAmt}" pattern="#,##0"/></td></tr>
      <tr><td style="border-right:0"></td><td colspan="3" class="c">세 액 ( 부가가치세 )</td><td class="r"><fmt:formatNumber value="${mst.vatAmt}" pattern="#,##0"/></td></tr>
      <tr><td style="border-right:0"></td><td colspan="3" class="c">합 계 금 액</td><td class="r"><fmt:formatNumber value="${mst.totAmt}" pattern="#,##0"/></td></tr>
      </c:otherwise></c:choose>
    </tfoot>
  </table>
  <div style="margin-top:8px; font-size:11.5px; color:#555">담당 ${mst.mgrNm} · 발주번호 ${mst.poDt}-${mst.poNo}</div>
  <script>
  /* 넘치는 칸만 두 줄로 — 그린 뒤 재서 .w2 를 붙인다. 인쇄 직전(beforeprint)에도 한 번 더(인쇄 폭이 화면과 다를 수 있다) */
  (function(){
    function fit(){
      var a = document.querySelectorAll('td.wrap');
      for (var i = 0; i < a.length; i++){
        var td = a[i], tx = td.querySelector('.tx'); if (!tx) continue;
        td.classList.remove('w2');
        if (tx.scrollWidth > tx.clientWidth + 1) td.classList.add('w2');
      }
    }
    fit();
    window.addEventListener('load', fit);
    window.addEventListener('beforeprint', fit);
  })();
  </script>
</c:otherwise>
</c:choose>
</div>
</body>
</html>
