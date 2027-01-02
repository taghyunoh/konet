<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>업무 알림판</title>
<script src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>   <%-- 공통 알림창(_alertBox·_toast) --%>
<script src="${pageContext.request.contextPath}/asset/js/comp-set.js?v=20261209"></script>   <%-- 회사 설정(DB) — ⚡ 깜박임 기준 poBlinkDays --%>
<script src="${pageContext.request.contextPath}/asset/js/prod-photo-view.js?v=20261225a"></script>   <%-- 상품 사진 보기 전용(ppvThumb·ppvLoad) — 입고예정 품목코드 앞 작은 그림 (2026-12-24) --%>
<!--
  ★글자 크기 (같은 날 사용자 「폰트도 한단계크게」) — 이 파일의 font-size 를 전부 1px 씩 올렸다(본문 14→15 · 줄 13.5→14.5 · 작은 글 12.5→13.5). 되돌리려면 전부 1px 내린다.
  공지사항 (2026-12-09 신설 — 사용자 「납기출고현황표 위에 공지사항 메뉴 추가하고 입고예정 보여주게 · 로그인 최초 뜨게(나중에 다른내용도 보여줄예정)」)
  · 셸 iframe(logiFrame, panel-homeNotice). 로그인 직후 셸이 이 화면을 먼저 연다(asset/js/emp-badge.js ceoWeekOnLogin) — 그때는 로그인 「입고 예정 발주」 창을 안 띄운다.
  · 탭 두 개 (같은 날 사용자 「탭 두개로 (입고예정 / 공지사항(직원공지사항도 보여주기))로 구성 · 입고예정(오름차순) 공지사항은(내림차순)」)
      📦 입고예정 = 예정일 오름차순(지난 것을 켜면 그것도 오래된 것부터) · 📢 공지사항 = 직원 공지(직원 소통 ▸ 직원 공지와 같은 자료 /emp/noticeList.do) 등록 시각 내림차순.
      ★공지사항은 고정(📌) 공지도 따로 위로 올리지 않는다 — 「내림차순」 그대로. 고정 표시만 붙인다. 게시 기간 안의 것만(관리자라도 — 직원 공지 화면의 「기간 지난 것」 단추와 다르다).
      줄을 누르면 그 자리에서 본문이 펼쳐지고 읽음 처리된다(/emp/noticeGet.do — 직원 공지 화면과 같은 길) · [직원 공지 화면에서 열기] 는 그 공지를 직원 공지 화면에서.
      탭 머리 숫자 = 건수, 안 읽은 공지는 빨간 NEW 수. 고른 탭은 이 브라우저에 기억(localStorage konetHnTab) — 처음은 입고예정.
      ★같은 날 하단 「📢 공지」 흐름 띠와 「공지 띠 켜기/끄기」 메뉴는 없앴다(사용자 「하단 공지도 제거」) — 공지는 이 탭과 우측 직원 소통 패널에서 본다.
  · 칸(카드)마다 제 자료 주소를 따로 둔다 — 입고예정 /mangr/poDueBoard.do · 공지사항 /emp/noticeList.do.
    ★새 내용을 더할 때 = 탭 단추(.hn-tab) 하나 + #hnCards 에 <section class="hn-card" data-tab="…"> 하나 + 그 칸의 load 함수 + LOADERS 에 한 줄. 한 칸이 실패해도 다른 칸은 그린다.
  · 입고 예정 발주 (같은 날 「오늘것포함 이후 것 다보여주기, 그리고 이전것도 보여주는 기능」)
    기본 = 예정일이 오늘 이후인 것 전부(위쪽 끝 없음) · 덜 들어온 것만.
    [지난 예정일도 보기] 를 켜면 고른 기간(7·30·90일·1년·전체)의 지난 것이 위에 붙는다. 꺼 두어도 그 기간의 지난 미입고 건수를 알려 준다(눌러서 켬).
    [입고 끝난 것 포함] = 다 들어왔거나 남은 줄을 마감한 발주서도. 줄을 누르면 발주서 관리에서 그 발주서가 열린다.
    고른 것(지난 것 보기·기간·끝난 것 포함)은 이 브라우저에 기억한다(localStorage konetHnPo). ⚡ 깜박임 기준은 회사 설정(DB, func.poBlinkDays)을 보여 주기만 한다 — 바꾸는 곳은 회사 정보 수정 ▸ ④ 화면 기준설정.
-->
<style>
  :root{ --bd:#dbe2ea; --navy:#1d4f91; --bg:#f5f7f9; --red:#b23b3b; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; }
  body{ font-family:'맑은 고딕','Malgun Gothic',sans-serif; color:#1f2a37; background:var(--bg); font-size:15px; }
  .wrap{ padding:12px 11px 24px; }
  .hd{ display:flex; align-items:baseline; gap:10px; margin-bottom:10px; }
  .hd h2{ margin:0; font-size:21px; }
  .hd .sub{ color:#6b7a89; font-size:14px; }
  .hd .rf{ margin-left:auto; }
  .btn{ height:32px; border:1px solid var(--bd); background:#fff; border-radius:7px; padding:0 12px; cursor:pointer; font-size:14px; font-weight:700; color:#37475a; white-space:nowrap; font-family:inherit; }
  .btn:hover{ border-color:var(--navy); }
  .btn-navy{ background:var(--navy); border-color:var(--navy); color:#fff; }
  .btn-navy:hover{ background:#173f75; }
  .hn-card{ background:#fff; border:1px solid var(--bd); border-radius:12px; margin-bottom:12px; overflow:hidden; }
  .hn-ch{ display:flex; align-items:center; gap:10px; flex-wrap:wrap; padding:10px 14px; background:#f2f6fc; border-bottom:1px solid var(--bd); }
  .hn-ch b.t{ font-size:16.5px; color:var(--navy); }
  .hn-ch .sp{ flex:1; }
  .hn-ch .dv{ flex:0 0 1px; align-self:stretch; margin:2px 4px; background:#b9c6d4; }   /* 구분 선 (2026-12-21 「구분 표시」 — 안내 글·찾기·체크 사이) */
  .hn-ch label{ display:inline-flex; align-items:center; gap:5px; font-size:14px; color:#37475a; cursor:pointer; user-select:none; }
  /* 거래처 검색 칸 (2026-12-09) — 글자가 들어 있으면(.on) 파란 테두리로 «걸러 보는 중»임을 알린다 */
  .hn-ch input.hn-ven{ height:30px; width:190px; padding:0 10px; border:1px solid var(--bd); border-radius:7px; font-size:14px; font-family:inherit; background:#fff; color:#22303c; }
  .hn-ch input.hn-ven.on{ border-color:#2f6fd6; background:#f1f6ff; font-weight:700; }
  #hnPoBody .it.hit .nm{ background:#fff1a6; border-radius:3px; font-weight:700; }   /* 품목 검색에 맞은 품목 줄 (2026-12-24) */
  .hn-ch label input{ width:15px; height:15px; accent-color:var(--navy); cursor:pointer; }
  .hn-ch select{ height:30px; border:1px solid var(--bd); border-radius:6px; font-family:inherit; font-size:13.5px; padding:0 4px; }
  .hn-ch select:disabled{ opacity:.45; }
  .hn-ch .hn-bk{ display:inline-flex; align-items:center; gap:4px; height:30px; padding:0 4px; font-size:14px; color:#5a6b7a; white-space:nowrap; }   /* 누르는 칸처럼 안 보이게 — 테두리·바탕 없음 */
  .hn-ch .hn-bk b{ color:#37475a; }
  .hn-sum{ padding:7px 14px; font-size:14px; color:#37475a; border-bottom:1px solid #eef1f4; }
  .hn-sum b{ color:var(--navy); } .hn-sum b.late{ color:var(--red); }
  .hn-sum a{ color:var(--red); font-weight:800; cursor:pointer; text-decoration:underline; }
  .hn-b{ padding:4px 14px 12px; }
  /* ★[2026-12-09] 「아래까지 차면 스크롤로」 — 화면(iframe) 높이를 꽉 채우고 목록(.hn-b)만 안에서 스크롤. 제목·탭·조건 줄·요약은 그대로 서 있고
       머리줄(.pd-hd/.nt-hd, sticky)은 목록 안 맨 위에 붙는다. 카드는 바닥까지 늘어난다(줄이 적어도 아래가 비어 끊겨 보이지 않게) */
  html,body{ height:100%; }
  .wrap{ height:100%; display:flex; flex-direction:column; padding-bottom:12px; }
  .wrap > .hd, .wrap > .hn-tabs{ flex:0 0 auto; }
  #hnCards{ flex:1 1 auto; min-height:0; display:flex; flex-direction:column; }
  #hnCards .hn-card[data-tab].on{ display:flex; flex-direction:column; flex:1 1 auto; min-height:0; margin-bottom:0; }
  #hnCards .hn-card .hn-ch, #hnCards .hn-card .hn-sum{ flex:0 0 auto; }
  #hnCards .hn-card .hn-b{ flex:1 1 auto; min-height:0; overflow:auto; padding-top:0; }
  #hnCards .hn-card .hn-b .pd-hd, #hnCards .hn-card .hn-b .nt-hd{ margin-top:0; }
  .hn-e{ padding:26px 6px; text-align:center; color:#8794a1; font-size:14.5px; }
  .pd-d{ display:flex; align-items:center; gap:8px; margin:12px 0 4px; padding-bottom:3px; border-bottom:1px solid #e3e8ee; font-size:14.5px; font-weight:800; color:#48606f; }
  .pd-d.tdy{ color:var(--navy); } .pd-d.late{ color:var(--red); } .pd-d.past{ color:#7d8b9c; }
  .pd-d i{ font-style:normal; padding:0 8px; border-radius:9px; font-size:12.5px; background:#fff1dc; color:#9a4b00; }
  .pd-d.tdy i, .pd-d.late i{ background:#fde8e8; color:#a12b2b; }
  .pd-d.far i{ background:#eef1f4; color:#5a6b7a; }
  .pd-d.past i{ background:#eef1f4; color:#7d8b9c; }
  /* ★📅 달력 보기 (2026-12-10 사용자 캡처 「표시부분에 달력보기 누르면 달력에서 보듯이 보이게 (직관적으로) — 달력을 다시 보는 경우가 있음」)
       날짜 줄마다 꼬리표(D-n) 옆에 단추 → 그 달의 달력 창. 날짜 칸에 그 날 입고 예정 거래처가 상태 색(미입고 빨강 · 부분 입고 주황 · 입고 끝 초록)으로 놓인다.
       날짜를 누르면 아래에 그 날 발주서가 펼쳐지고, [목록에서 보기 →] 가 창을 닫고 목록의 그 날짜로 데려간다. 자료는 목록에 보이는 것 그대로(다시 묻지 않는다) */
  .pd-d .pd-cal{ height:24px; padding:0 9px; border:1px solid #b9c7d8; border-radius:12px; background:#fff; color:var(--navy); font-size:12.5px; font-weight:700; font-family:inherit; cursor:pointer; white-space:nowrap; }
  .pd-d .pd-cal:hover{ background:#eef4fc; border-color:var(--navy); }
  .pd-d{ scroll-margin-top:46px; }
  .pd-d.flash{ animation:hnFlash 1.8s ease-out 1; }
  @keyframes hnFlash{ 0%,45%{ background:#ffe9a8; } 100%{ background:transparent; } }
  .hn-cal{ display:none; position:fixed; inset:0; z-index:50; background:rgba(22,32,44,.42); align-items:center; justify-content:center; }
  .hn-cal.on{ display:flex; }
  .hn-cal .bx{ width:min(1240px,96vw); max-height:94vh; display:flex; flex-direction:column; background:#fff; border-radius:12px; box-shadow:0 18px 50px rgba(0,0,0,.28); overflow:hidden; }
  .hn-cal .ch{ display:flex; align-items:center; gap:8px; flex-wrap:wrap; padding:10px 14px; background:#f2f6fc; border-bottom:1px solid var(--bd); }
  .hn-cal .ch b.t{ font-size:16.5px; color:var(--navy); margin-right:6px; }
  .hn-cal .ch b.ym{ min-width:112px; text-align:center; font-size:18px; color:#22303c; }
  .hn-cal .ch .btn.nv{ padding:0 10px; }
  .hn-cal .ch .ms{ font-size:13.5px; color:#48606f; margin-left:6px; }
  .hn-cal .ch .ms b{ color:var(--navy); } .hn-cal .ch .ms b.late{ color:var(--red); }
  .hn-cal .ch .sp{ flex:1; }
  .hn-cal .ch .lg{ display:inline-flex; gap:5px; align-items:center; font-size:12.5px; }
  .hn-cal .sc{ overflow:auto; padding:0 14px 12px; }
  .hn-cal .wk, .hn-cal .gr{ display:grid; grid-template-columns:repeat(7,minmax(0,1fr)); }
  .hn-cal .wk{ position:sticky; top:0; z-index:1; background:#fff; padding-top:8px; }
  .hn-cal .wk span{ padding:5px 0; text-align:center; font-size:13.5px; font-weight:800; color:#48606f; border-bottom:2px solid #4a5563; }
  .hn-cal .wk .sun, .hn-cal .cd.sun .dn b{ color:#c23a3a; } .hn-cal .wk .sat, .hn-cal .cd.sat .dn b{ color:#2f5fb8; }
  .hn-cal .gr{ border-left:1px solid #e3e8ee; }
  .hn-cal .cd{ min-height:92px; padding:4px 5px 5px; border-right:1px solid #e3e8ee; border-bottom:1px solid #e3e8ee; display:flex; flex-direction:column; gap:2px; cursor:pointer; min-width:0; }
  .hn-cal .cd:hover{ background:#f6f9fd; }
  .hn-cal .cd.ot{ background:#fafbfc; } .hn-cal .cd.ot .dn b{ opacity:.45; } .hn-cal .cd.ot .c{ opacity:.6; }
  .hn-cal .cd.tdy{ background:#eef4fc; }
  .hn-cal .cd.sel{ box-shadow:inset 0 0 0 2px var(--navy); background:#fffbe9; }
  .hn-cal .cd .dn{ display:flex; align-items:center; gap:5px; font-size:14px; }
  .hn-cal .cd .dn b{ font-weight:800; color:#22303c; }
  .hn-cal .cd .dn em{ font-style:normal; padding:0 6px; border-radius:8px; background:var(--navy); color:#fff; font-size:11.5px; font-weight:700; }
  .hn-cal .cd .dn .n{ margin-left:auto; font-size:12px; font-weight:700; color:#5a6b7a; }
  .hn-cal .cd.late .dn .n{ color:var(--red); }
  .hn-cal .c{ display:block; padding:1px 6px; border-radius:5px; font-size:12.5px; font-weight:700; line-height:18px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .hn-cal .c.wait{ background:#fde8e8; color:#a12b2b; }
  .hn-cal .c.part{ background:#fff1dc; color:#9a4b00; }
  .hn-cal .c.done{ background:#e3f3ee; color:#137a6c; }
  .hn-cal .cd .mo{ font-size:12px; color:#5a6b7a; padding-left:4px; }
  .hn-cal .dt{ margin-top:10px; border:1px solid var(--bd); border-radius:9px; overflow:hidden; }
  .hn-cal .dt .dh{ display:flex; align-items:center; gap:8px; flex-wrap:wrap; padding:7px 12px; background:#f7f8fa; border-bottom:1px solid #e3e8ee; font-size:14.5px; }
  .hn-cal .dt .dh b{ color:#22303c; } .hn-cal .dt .dh i{ font-style:normal; padding:0 8px; border-radius:9px; font-size:12.5px; background:#fff1dc; color:#9a4b00; }
  .hn-cal .dt .dh i.late{ background:#fde8e8; color:#a12b2b; } .hn-cal .dt .dh i.past{ background:#eef1f4; color:#7d8b9c; }
  .hn-cal .dt .dh .cn{ font-size:13.5px; color:#48606f; } .hn-cal .dt .dh .sp{ flex:1; }
  .hn-cal .dr{ display:grid; grid-template-columns:128px minmax(110px,190px) minmax(160px,1fr) 80px 170px 120px 76px; gap:10px; align-items:center; padding:6px 12px; border-bottom:1px solid #eef1f4; font-size:14px; }
  .hn-cal .dr:last-child{ border-bottom:0; }
  .hn-cal .dr.h{ font-size:13px; font-weight:700; color:#48606f; background:#fff; }
  .hn-cal .dr > span{ white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .hn-cal .dr .vn{ font-weight:700; color:#22303c; } .hn-cal .dr .r{ text-align:right; } .hn-cal .dr .ce{ text-align:center; }
  .hn-cal .dr .rc{ color:#137a6c; font-weight:700; } .hn-cal .dr .lf{ color:var(--red); font-weight:700; } .hn-cal .dr small{ color:#6b7a89; }
  .hn-cal .de{ padding:14px; text-align:center; color:#6b7a89; font-size:14px; }
  .hn-cal .nt2{ margin-top:8px; font-size:12.5px; color:#6b7a89; }
  /* [2026-12-09] 「도래 3일전것부터는 깜박깜박」 — D-3 이내·지났는데 덜 들어온 날 : 날짜 꼬리표(D-n) 와 그 날 덜 들어온 줄의 상태 표시가 1.1초마다 깜박(빨강 바탕 ↔ 옅게).
       눈이 피로하지 않게 꼬리표·상태 알약만(줄 전체는 안 깜박). ⚠「움직임 줄이기」(prefers-reduced-motion) 예외는 두지 않는다 — 윈도 「애니메이션 효과」를 끈 사무실 PC 가 많아 그러면 아예 안 깜박인다(내장 브라우저에서 실제로 그랬다) */
  @keyframes hnBlink{ 0%,100%{ opacity:1; } 50%{ opacity:.35; } }   /* 2027-01-02 「자연스럽게 깜박이게」 — 뚝 끊기던 것을 서서히 흐려졌다 돌아오게 */
  #hnPoBody .pd-d.soon i{ background:#e04545; color:#fff; animation:hnBlink 1.5s ease-in-out infinite; }
  #hnPoBody .pd-i.soon .tg{ background:#e04545; color:#fff; animation:hnBlink 1.5s ease-in-out infinite; }
  .pd-sep{ margin:16px 0 2px; font-size:13.5px; font-weight:800; color:#7d8b9c; letter-spacing:.3px; }
  /* 칸 = 발주일·번호 | 거래처 | 품목 | 수량·금액 | 비고(담당 · 비고) | 상태 — 비고는 첫 줄 상태 앞 (2026-12-09 사용자 「비고를 미입고표시 앞으로 첫줄에」, 종전엔 둘째 줄) */
  /* ★[같은 날] 「표시 조금 앞으로」 — 거래처 칸이 넓어(1fr) 품목이 한참 오른쪽에서 시작했고, 품목 수량은 품목 칸 오른쪽 끝에 붙어 이름과 멀었다.
       거래처는 170px 까지만 · 품목 칸 안은 「이름 | 수량」 두 칸 격자(수량이 가장 긴 이름 바로 뒤에 줄 맞춰 선다) · 남는 폭은 비고가 갖는다 */
  /* ★[같은 날] 「두개표시도 분리」 — 품목 · 수량 → 품목 | 수량, 합계(수량 · 금액) → 합계수량 | 금액. 칸 = 번호 | 거래처 | 품목 | 수량 | 합계수량 | 금액 | 비고 | 상태.
       품목이 여러 개면 품목 칸(.pn.ls)이 품목·수량 두 칸에 걸치고(span 2), 그 안의 격자 「1fr | 110px」·사이 12px 가 바깥 칸과 같아 수량이 머리줄 「수량」 밑에 선다
       ★[같은 날] 「표시 좌측으로 조금이동」 — 품목 칸이 1.2fr 라 남는 폭을 다 가져가 비고가 오른쪽 끝으로 밀렸다 → 품목 최대 400px(긴 이름은 … + 마우스 올리면 전부) · 수량 130→110px. 남는 폭은 비고가 갖는다
       ★[이어서] 「표시 전체 조금 우측으로 이동 그대로」 — 수량~비고 묶음을 모양 그대로 오른쪽으로 : 품목 최대 400 → 470px(묶음이 70px 오른쪽으로). 칸 사이 간격은 그대로 */
  .pd-i, .pd-hd{ display:grid; grid-template-columns:128px minmax(110px,170px) minmax(220px,470px) 170px 84px 90px 120px 104px minmax(160px,1fr) 64px;   /* 수량 뒤 84px = 이전 미입고 (2026-12-21) */   /* 금액 뒤 104px = 입고예정지 (2026-12-17) */ gap:12px; align-items:start; padding:7px 8px; border-radius:7px; cursor:pointer; font-size:14.5px; }
  .pd-i:hover{ background:#f2f6fc; }
  /* [같은 날] 「클릭하면 발주관리로 이동하는것 제거 — 상단 버튼 제공하니까」 — 줄은 눌러도 아무 일 없다(손가락 모양도 안 보인다). 이동은 위 [📋 발주서 관리로 →] 하나 */
  .pd-i{ cursor:default; }
  /* 품목코드 앞 상품 사진 (2026-12-24 사용자 캡처 「여기도 코드에 앞에 사진있으면 구현」) — 거래처와 품목코드 사이 빈 자리에 놓는다 : 코드·품목명은 한 칸도 안 밀린다.
       그림은 줄(.pd-i)을 기준으로 띄워서(absolute · 자리는 제자리) 품목 칸의 overflow:hidden 에 안 잘린다. 사진 붙은 줄만 거래처 글 끝을 9px 비워 겹치지 않게 */
  .pd-i{ position:relative; } .pd-i .cd .ppv-th{ position:absolute; margin:1px 0 0 -21px; }
  .pd-i:has(.ppv-th) .vn{ padding-right:9px; }
  /* ★머리줄 (같은 날 사용자 가비아 공지 목록 캡처 「이런식으로 헤더 구분」) — 위 굵은 선 · 옅은 회색 바탕 · 가운데 글자 · 아래 가는 선. 줄 사이도 가는 선.
       스크롤해도 위에 붙어 있다(sticky). 칸 너비는 줄과 같은 격자(.pd-i, .pd-hd / .nt-h, .nt-hd 를 한 규칙으로) — 따로 두면 어긋난다 */
  .pd-hd, .nt-hd{ position:sticky; top:0; z-index:2; margin-top:8px; border-top:1px solid #9fb6c3; border-bottom:1px solid #9fb6c3; background:#d9edf7;
                  font-size:14px; font-weight:700; color:#1f2a37; cursor:default; border-radius:0; }   /* 머리줄 글자 진하게(2026-12-17 「헤더 지금 진하게」 — 종전 700·#48606f 회청색이라 흐렸다) */
  .pd-hd > span, .nt-hd > span{ text-align:center; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .pd-hd{ padding:9px 8px; } .nt-hd{ padding:10px 8px; }
  .pd-i{ border-radius:0; border-bottom:1px solid #eef1f4; }
  .pd-d{ margin-top:14px !important; }
  /* 일자 줄 구분 (2027-01-02 「일자영역 조금 구분되게」) — 옅은 바탕 띠 + 왼쪽 색 막대. 오늘·지남은 붉은 띠, 지난 것(입고 끝)은 회색 */
  #hnPoBody .pd-d{ padding:6px 10px; border:1px solid #d5e0ee; border-left:4px solid #5b84b8; border-radius:6px; background:#eef4fb; }
  #hnPoBody .pd-d.tdy, #hnPoBody .pd-d.late{ background:#fdf1f1; border-color:#f1cfcf; border-left-color:#d9534f; }
  .hn-fa{ flex:0 0 auto; height:26px; padding:0 11px; border:1px solid #b9c7d8; border-radius:13px; background:#fff; color:var(--navy); font-size:13px; font-weight:700; font-family:inherit; cursor:pointer; white-space:nowrap; }
  .hn-fa:hover{ background:#eef4fc; border-color:var(--navy); }
  #hnPoBody .pd-d{ cursor:pointer; user-select:none; }
  #hnPoBody .pd-d .pd-fd{ display:inline-block; width:14px; font-size:12px; color:#5a6b7a; transition:transform .12s; }
  #hnPoBody .pd-d.fold .pd-fd{ transform:rotate(-90deg); }
  #hnPoBody .pd-d .pd-fn{ display:none; font-size:12.5px; font-weight:600; color:#5a6b7a; }
  #hnPoBody .pd-d.fold .pd-fn{ display:inline; }
  #hnPoBody .pd-d.past{ background:#f3f5f7; border-color:#e1e6eb; border-left-color:#a9b4c0; }
  .pd-i .no{ color:#5a6b7a; font-size:13.5px; font-variant-numeric:tabular-nums; white-space:nowrap; }
  .pd-i .vn{ font-weight:800; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .pd-i .pn{ color:#37475a; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .pd-i .pn small{ color:#8794a1; }
  /* 품목 전부 (2026-12-09 「두건인데 한건을 표시됨」) — 품목마다 한 줄 : 품목명 · 수량(남은 수량) */
  .pd-i .pn{ grid-column:span 3; min-width:0; }
  .pd-i .pn.ls{ white-space:normal; display:grid; grid-template-columns:minmax(0,1fr) 170px 84px; column-gap:12px; row-gap:2px; align-items:baseline; }
  .pd-i .pn.ls .it{ display:contents; }
  .pd-i .pn.ls .it .nm{ min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .pd-i .pn.ls .it .q{ font-size:13px; color:#6b7a89; font-variant-numeric:tabular-nums; white-space:nowrap; text-align:right; }
  .pd-i .pn.ls .it .q b{ color:#37475a; } .pd-i .pn.ls .it .q .lf{ color:#a12b2b; } .pd-i .pn.ls .it .q .rc{ color:#137a6c; }   /* rc = 이미 들어온 수량(2026-12-10 「130 입고 50 남음 80」 — 그래서 수량 칸 110 → 170px) */
  .pd-i .tq small.rc{ color:#137a6c; }
  .pd-i .pn.ls .it .q .lf{ color:#a12b2b; } .pd-i .pn.ls .it.fin .nm{ color:#8794a1; }
  /* 품목코드 — 품목명 앞에 (2026-12-09 「품목앞에 품목코드 표시」) */
  .pd-i .pn.ls .it .nm .cd{ display:inline-block; width:100px; margin-right:8px; vertical-align:baseline; font-variant-numeric:tabular-nums; }
  .pd-i .pn.ls .it[data-cd] .nm .cd{ cursor:help; } .pd-i .pn.ls .it[data-cd] .nm .cd:hover{ color:#1b4f86; text-decoration:underline dotted; }   /* 품목코드에 대면 창고 재고 말풍선 */
  /* ★[같은 날] 「한개 이상은 각각하고 합계표시」 — 품목이 둘 이상이면 품목 칸이 품목·수량·합계수량·금액 네 칸에 걸치고(span 4, 안쪽 격자 = 바깥 칸 너비·사이 12px 그대로)
       품목 줄마다 「이름 | 수량 | (빈칸) | 그 품목 금액」, 맨 아래 「합계 n종 | | 합계수량 | 합계 금액」 줄. 종전엔 합계가 첫 품목 줄에 붙어 첫 품목 값처럼 읽혔다. 품목 하나면 종전 한 줄 그대로 */
  .pd-i .pn.ls.mul{ grid-column:span 5; grid-template-columns:minmax(0,1fr) 170px 84px 90px 120px; }
  /* 이전 미입고 (2026-12-21 사용자 「표시에 미입고 수량 표시 · 이전 날짜 건」) — 이 발주보다 앞선 날짜의 같은 품목 발주 중 아직 안 들어온 수량 */
  .pd-i .pn.ls .it .q .nx{ font-size:12px; color:#1b4f86; font-weight:700; cursor:help; } .pd-i .pn.ls .it .q .nx .lk{ color:#c0392b; font-weight:800; margin-left:3px; }
  .pd-i .pn.ls .it .pv{ grid-column:3; font-size:13px; text-align:right; font-variant-numeric:tabular-nums; white-space:nowrap; color:#b45309; font-weight:800; cursor:help; }
  .pd-i .pn.ls .sm .su{ grid-column:3; } .pd-hd .pv{ text-align:right; }
  .pd-i .pn.ls .it .t{ grid-column:4; font-size:13px; color:#37475a; font-variant-numeric:tabular-nums; white-space:nowrap; text-align:right; }
  .pd-i .pn.ls .it.fin .t{ color:#8794a1; }
  .pd-i .pn.ls .it .a{ grid-column:5; font-size:13px; color:#6b7a89; font-variant-numeric:tabular-nums; white-space:nowrap; text-align:right; }
  .pd-i .pn.ls .sm{ display:contents; }
  .pd-i .pn.ls .sm > span{ border-top:1px dashed #cfd6de; padding-top:3px; margin-top:2px; }
  .pd-i .pn.ls .sm .sl{ grid-column:1; font-size:13px; font-weight:800; color:#48606f; }
  /* 합계 줄의 수량 칸 — 덜 들어온 발주서면 「입고 n · 남음 m」 한 줄 (2026-12-10 「합계칸에 한줄로」 — 처음엔 합계수량 밑에 두 줄로 쌓았다). 비어도 칸은 둔다(점선이 이어지게) */
  .pd-i .pn.ls .sm .sr{ grid-column:2; font-size:13px; color:#6b7a89; font-variant-numeric:tabular-nums; white-space:nowrap; text-align:right; }
  .pd-i .pn.ls .sm .sr .rc{ color:#137a6c; } .pd-i .pn.ls .sm .sr .lf{ color:#a12b2b; }
  .pd-i .pn.ls .sm .sl small{ font-weight:600; color:#8794a1; }
  .pd-i .pn.ls .sm .tq, .pd-i .pn.ls .sm .am{ grid-column:auto; }
  .pd-i .tq, .pd-i .am{ font-size:13.5px; color:#37475a; text-align:right; font-variant-numeric:tabular-nums; white-space:nowrap; }
  .pd-i .tq b, .pd-i .am b{ font-weight:700; } .pd-i .tq small{ display:block; font-size:12px; color:#a12b2b; }
  .pd-hd .iq, .pd-hd .tq, .pd-hd .am{ text-align:right; }
  /* 머리줄 품목코드 | 품목명 분리 (2026-12-09 「해더 분리」) — 품목코드 칸 너비 = 줄의 .cd(100px + 사이 8px), 글꼴은 품목명과 같게 */
  .pd-hd .pn{ text-align:left; } .pd-hd .pn .hcd{ display:inline-block; width:108px; } .pd-hd .pn .hnm{ display:inline-block; }
  .pd-i .tg{ justify-self:end; padding:1px 8px; border-radius:9px; background:#eef1f4; color:#5a6b7a; font-size:12.5px; font-weight:800; white-space:nowrap; }
  .pd-i .tg.part{ background:#fde8e8; color:#a12b2b; } .pd-i .tg.done{ background:#e3f4ee; color:#137a6c; }
  .pd-i.done .vn, .pd-i.done .pn{ color:#8794a1; font-weight:600; }
  /* [같은 날] 「비고 조금우측으로」 — 금액(…원) 바로 뒤에 붙어 읽혔다 → 비고 칸 안쪽 왼쪽 여백 28px(머리줄도 같이) */
  .pd-hd .rm{ padding-left:28px; }
  /* 입고예정지 = 발주서의 입고 창고 (2026-12-17 「금액, 비고 사이에 입고예정지도 보여줘」) — 정하지 않았으면 — */
  .pd-i .wh{ text-align:center; font-size:13.5px; font-weight:700; color:#1b4f86; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; } .pd-i .wh.no{ color:#b3bdc7; font-weight:400; } .pd-i .wh.dl{ color:#b85c00; text-align:left; }
  .pd-i .rm{ padding-left:28px; min-width:0; font-size:13.5px; color:#48606f; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .pd-i .rm .mg{ color:#8794a1; }
  /* 탭 */
  .hn-tabs{ display:flex; gap:4px; border-bottom:2px solid var(--navy); margin-bottom:12px; }
  .hn-tab{ height:38px; padding:0 18px; border:1px solid var(--bd); border-bottom:0; border-radius:9px 9px 0 0; background:#eef2f7; color:#48606f; font-size:15.5px; font-weight:800; cursor:pointer; font-family:inherit; display:inline-flex; align-items:center; gap:7px; }
  .hn-tab:hover{ background:#e2eaf5; }
  .hn-tab.on{ background:var(--navy); border-color:var(--navy); color:#fff; }
  .hn-tab .n{ font-size:13px; font-weight:800; padding:0 7px; border-radius:9px; background:rgba(0,0,0,.08); }
  .hn-tab.on .n{ background:rgba(255,255,255,.22); }
  .hn-tab .nw{ font-size:12px; font-weight:800; padding:0 6px; border-radius:8px; background:#e74c3c; color:#fff; }
  .hn-card[data-tab]{ display:none; } .hn-card[data-tab].on{ display:block; }
  /* 🏬 창고별 재고 (2026-12-21 사용자 「창고이동이 아닌 창고별재고현황으로 변경 구성」) — 창고 수가 바뀌므로 격자 대신 표 */
  table.ws{ width:100%; border-collapse:collapse; font-size:14.5px; }
  table.ws th{ position:sticky; top:0; z-index:2; background:#d9edf7; color:#1f2a37; font-weight:700; font-size:14px; padding:8px 6px; border-top:1px solid #9fb6c3; border-bottom:1px solid #9fb6c3; white-space:nowrap; text-align:center; }
  table.ws th.hq{ background:#c9e0f3; } table.ws th.tot{ background:#fde6c8; }
  table.ws td{ padding:7px 6px; border-bottom:1px solid #eef1f4; white-space:nowrap; }
  table.ws td.cd{ font-weight:700; color:#1b4f86; } table.ws td.nm{ white-space:normal; min-width:240px; }
  table.ws td.q{ text-align:right; font-variant-numeric:tabular-nums; } table.ws td.q.z{ color:#c5ced6; } table.ws td.q.neg{ color:#c0392b; font-weight:700; }
  table.ws td.tot{ text-align:right; font-weight:800; background:#fff7ec; font-variant-numeric:tabular-nums; } table.ws td.hqv{ text-align:right; font-weight:800; color:#1b4f86; background:#f1f7fd; font-variant-numeric:tabular-nums; }
  table.ws tbody tr{ cursor:pointer; } table.ws tbody tr:hover td{ background:#eaf2fc; }
  table.ws tbody tr.sel td{ background:#dceafa; font-weight:700; } table.ws tbody tr.sel td:first-child{ box-shadow:inset 4px 0 0 #2a5298; }
  table.ws td.md{ color:#37475a; font-variant-numeric:tabular-nums; } table.ws td.mv{ color:#48606f; font-size:13.5px; }
  table.ws td.mv b{ color:#1b4f86; } table.ws td.mv .more{ color:#8794a1; font-size:12.5px; margin-left:4px; }
  table.ws th.hs{ background:#e3dcf3; } table.ws td.hs{ text-align:right; color:#5b3f99; background:#f6f3fc; font-variant-numeric:tabular-nums; }
  table.ws td.hs .lk{ display:inline-block; margin-left:6px; padding:0 5px; border-radius:6px; background:#fdecec; color:#c0392b; font-size:12px; font-weight:800; }
  table.ws tfoot td{ position:sticky; bottom:0; background:#f4f6f9; font-weight:800; border-top:2px solid #9fb6c3; padding:7px 6px; }
  /* 입고예정 품목에 마우스 = 창고별 재고 말풍선 (2026-12-21) */
  #hnStkTip{ position:fixed; z-index:400; display:none; min-width:330px; max-width:480px; padding:9px 12px; background:#fff; border:2px solid #2a5298; border-radius:9px; box-shadow:0 8px 22px rgba(0,0,0,.22); font-size:13.5px; line-height:1.5; color:#1f2d3a; pointer-events:none; }
  #hnStkTip .h{ font-weight:800; color:#1b4f86; margin-bottom:5px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #hnStkTip table{ width:100%; border-collapse:collapse; } #hnStkTip td{ padding:2px 4px; white-space:nowrap; } #hnStkTip td.v{ text-align:right; font-weight:700; font-variant-numeric:tabular-nums; }
  #hnStkTip tr.sp td{ border-top:1px solid #c9d3dc; padding-top:5px; } #hnStkTip .lk{ color:#c0392b; font-size:12px; font-weight:800; margin-left:4px; } #hnStkTip .pd{ color:#137a6c; font-size:12px; font-weight:700; margin-left:4px; }
  #hnStkTip tr.tiph td{ font-size:11.5px; font-weight:700; color:#6b7a89; border-bottom:1px solid #c9d3dc; padding-bottom:3px; } #hnStkTip td.pd{ margin:0; }
  #hnStkTip .k1{ background:#fff7ec; } #hnStkTip .k3{ background:#f1f7fd; } #hnStkTip .k4{ background:#f6f3fc; } #hnStkTip .dim{ color:#8794a1; font-weight:400; }
  /* 말풍선의 상품 사진 (2026-12-24) — 사진이 등록된 품목만. 칸 높이를 미리 잡아 그림이 늦게 와도 말풍선이 안 흔들린다 */
  #hnStkTip .ph{ height:170px; margin:2px 0 8px; display:flex; align-items:center; justify-content:center; background:#f6f8fa; border:1px solid #dfe6ec; border-radius:6px; overflow:hidden; }
  #hnStkTip .ph img{ display:block; max-width:100%; max-height:100%; }
  #hnPoBody .it[data-cd]{ cursor:help; }
  /* 공지사항 */
  .nt-i{ border-bottom:1px solid #eef1f4; }
  .nt-h, .nt-hd{ display:grid; grid-template-columns:52px 132px minmax(0,1fr) 120px 70px; gap:10px; align-items:center; padding:9px 8px; cursor:pointer; font-size:14.5px; border-radius:7px; }
  .nt-h:hover{ background:#f2f6fc; }
  /* [2026-12-09] 「번호부여」 — 맨 앞 번호(최근 것이 큰 번호 · 게시판처럼 전체 건수부터 거꾸로) */
  .nt-h .no{ text-align:center; color:#7d8b9c; font-size:13px; font-variant-numeric:tabular-nums; }
  .nt-h .dt{ color:#5a6b7a; font-size:13.5px; font-variant-numeric:tabular-nums; white-space:nowrap; }
  .nt-h .tt{ font-weight:700; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .nt-i.unread .nt-h .tt{ font-weight:900; color:#1f2a37; }
  .nt-i:not(.unread) .nt-h .tt{ color:#48606f; }
  .nt-h .tt .new{ display:inline-block; margin-right:6px; padding:0 6px; border-radius:8px; background:#e74c3c; color:#fff; font-size:11.5px; font-weight:800; vertical-align:1px; }
  .nt-h .tt .pin{ margin-right:4px; }
  .nt-h .wr{ color:#6b7a89; font-size:13.5px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .nt-h .rc{ justify-self:end; color:#8794a1; font-size:13px; white-space:nowrap; }
  .nt-b{ display:none; margin:0 8px 10px; padding:12px 14px; background:#fafbfd; border:1px solid #e3e8ee; border-radius:8px; }
  .nt-i.open .nt-b{ display:block; }
  .nt-i.open .nt-h{ background:#eef4fc; }
  .nt-b .tx{ white-space:pre-wrap; word-break:break-word; font-size:15px; line-height:1.7; color:#1f2a37; }
  .nt-b .mt{ margin-top:10px; display:flex; gap:10px; align-items:center; flex-wrap:wrap; font-size:13.5px; color:#6b7a89; }
  .nt-b .mt .sp{ flex:1; }
  @media (max-width:900px){ .nt-h, .nt-hd{ grid-template-columns:40px 96px minmax(0,1fr) 60px; } .nt-h .wr, .nt-hd .wr{ display:none; } }
  @media (max-width:900px){ .pd-i, .pd-hd{ grid-template-columns:120px 1fr 80px; } .pd-i .pn, .pd-i .tq, .pd-i .am, .pd-hd .pn, .pd-hd .iq, .pd-hd .tq, .pd-hd .am, .pd-hd .rm, .pd-i .wh, .pd-hd .wh{ display:none; } .pd-i .rm{ grid-column:2 / -1; order:9; } }
</style>
</head>
<body>
<div class="wrap">
  <div class="hd">
    <h2>📋 업무 알림판</h2><span class="sub">로그인하면 이 화면이 먼저 뜹니다</span>
    <button type="button" class="btn rf" id="hnReload" title="다시 읽기">⟳ 새로고침</button>
  </div>

  <div class="hn-tabs" id="hnTabs">
    <button type="button" class="hn-tab" data-tab="po">📦 입고예정 <span class="n" id="hnTabPoN">…</span></button>
    <button type="button" class="hn-tab" data-tab="nt">📢 공지사항 <span class="n" id="hnTabNtN">…</span><span class="nw" id="hnTabNtNew" style="display:none"></span></button>
    <button type="button" class="hn-tab" data-tab="ws">🏬 창고별재고 <span class="n" id="hnTabWsN">…</span></button>
  </div>

  <div id="hnCards">
    <%-- ① 입고예정 — 예정일 오름차순 --%>
    <section class="hn-card" id="hnPo" data-tab="po">
      <div class="hn-ch">
        <b class="t">📦 입고 예정 발주</b>
        <%-- 설명 글을 빼고 건수·[모두 접기]를 이 줄로 올렸다 (2027-01-02 「1번없애고 아래 표시 위에 한선상」) --%>
        <span class="hn-sum" id="hnPoSum" style="padding:0; border:0">불러오는 중…</span>
        <%-- 거래처 검색 (2026-12-09 사용자 「거래처 검색가능하게」) — 거래처 이름 일부를 치면 그 거래처 발주만 남긴다. 받아 둔 목록을 화면에서 거른다(서버에 다시 안 묻는다).
             ★검색어는 저장하지 않는다 — 로그인하면 먼저 뜨는 화면이라, 남아 있으면 다른 거래처의 입고 예정이 조용히 가려진다. 탭 숫자도 거르기 전 건수 그대로 --%>
        <input type="search" class="hn-ven" id="hnVen" placeholder="🔍 거래처 검색" autocomplete="off" title="거래처 이름 일부를 치면 그 거래처의 입고 예정만 보입니다. 지우면 전부 보입니다(검색어는 저장되지 않습니다)">
        <%-- 품목 검색 (2026-12-24 사용자 캡처 「품목코드명 검색도 되게」) — 품목코드나 품목명 일부를 치면 그 품목이 든 발주서만 남기고, 맞는 품목 줄을 노랗게 표시한다. 거래처 검색과 함께 걸린다. 검색어는 저장하지 않는다 --%>
        <input type="search" class="hn-ven" id="hnItem" placeholder="🔍 품목코드·품목명 검색" autocomplete="off" style="width:210px" title="품목코드나 품목명 일부를 치면 그 품목이 든 발주서만 보이고, 맞는 품목 줄이 노랗게 표시됩니다. 지우면 전부 보입니다(검색어는 저장되지 않습니다)">
        <span class="sp"></span>
        <label title="켜면 고른 기간 안의 지난 예정일도 위에 붙습니다"><input type="checkbox" id="hnPast"> 지난 예정일도 보기</label>
        <select id="hnPastDays" title="지난 예정일을 어디까지 볼지">
          <option value="7">최근 7일</option><option value="30">최근 30일</option><option value="90">최근 90일</option><option value="365">최근 1년</option><option value="all">전체</option>
        </select>
        <label title="다 들어왔거나 남은 줄을 마감한 발주서도 보입니다"><input type="checkbox" id="hnDone"> 입고 끝난 것 포함</label>
        <%-- [2026-12-09] 「언제부터 깜박하는지 설정하게」 → 「db 설정으로」 → 「보여주기만」 → 「이동안하고 안내도 하지말고」 — 회사 설정(TBL_COMP_SET.SET_JSON 의 func.poBlinkDays)을 글자로 <보여 주기만> 한다(누름·툴팁 없음).
             바꾸는 곳은 기준정보관리 ▸ 회사 정보 수정 ▸ ④ 화면 기준설정 한 곳(아무 직원이나 여기서 고르면 회사 전체가 바뀌던 것을 막았다). 지났는데 덜 들어온 것은 「끄기」가 아니면 늘 깜박 --%>
        <span class="hn-bk" id="hnBlinkInfo">⚡ 알림 <b id="hnBlinkTxt">3일 전부터</b></span>
        <button type="button" class="btn btn-navy" id="hnGoPo" title="왼쪽 메뉴 「발주서 관리」 화면을 엽니다">📋 발주서 관리로 →</button>
        <button type="button" class="hn-fa" id="hnFoldAll" style="display:none">▲ 모두 접기</button>
      </div>
      <div class="hn-b" id="hnPoBody"></div>
    </section>

    <%-- ② 공지사항 — 직원 공지, 등록 시각 내림차순 --%>
    <section class="hn-card" id="hnNt" data-tab="nt">
      <div class="hn-ch">
        <b class="t">📢 공지사항</b>
        <span style="font-size:13.5px; color:#6b7a89">직원 공지 · 최근 것부터 · 줄을 누르면 본문이 펼쳐집니다</span>
        <span class="sp"></span>
        <button type="button" class="btn btn-navy" id="hnGoNt" title="왼쪽 메뉴 「직원 공지」 화면을 엽니다 — 거기서 글쓰기·수정">📢 직원 공지 화면으로 →</button>
      </div>
      <div class="hn-sum" id="hnNtSum">불러오는 중…</div>
      <div class="hn-b" id="hnNtBody"></div>
    </section>

    <%-- ③ 창고별 재고 (2026-12-21 사용자 「창고이동이 아닌 창고별재고현황으로 변경 구성」 — 처음엔 최근 창고 이동이었다) — 창고별 재고현황(/prod/whStockList.do)과 같은 자료, 지금 재고 --%>
    <section class="hn-card" id="hnWs" data-tab="ws">
      <div class="hn-ch">
        <b class="t">🏬 창고별재고</b>
        <span style="font-size:13.5px; color:#6b7a89; white-space:nowrap">품목마다 창고별 지금 재고 · 본사 재고 = 본사 창고 합</span>
        <span class="dv"></span>
        <input id="hnWsQ" class="btn" style="height:30px;width:220px;flex:0 0 220px;text-align:left;cursor:text" placeholder="🔍 품목코드 · 품목명">
        <span class="dv"></span>
        <label style="font-size:13.5px;color:#37475a;cursor:pointer"><input type="checkbox" id="hnWsZero" checked> 재고 0 품목 숨김</label>
        <label style="font-size:13.5px;color:#37475a;cursor:pointer"><input type="checkbox" id="hnWsMulti"> 본사 외 창고에 있는 품목만</label>
        <label style="font-size:13.5px;color:#37475a;cursor:pointer"><input type="checkbox" id="hnWsMvOnly"> 창고 이동 있는 품목만</label>
        <label style="font-size:13.5px;color:#b45309;font-weight:700;cursor:pointer" title="합계재고 + 입고예정(전체)이 합계적정(상품코드 적정재고)보다 적은 품목 — 창고별 재고현황의 「전체 미달만」과 같은 기준"><input type="checkbox" id="hnWsTotLack"> 전체 적정재고 부족 <span id="hnWsTotLackN"></span></label>
        <label style="font-size:13.5px;color:#c0392b;font-weight:700;cursor:pointer" title="본사재고 + 본사로 들어올 입고예정이 본사 적정재고보다 적은 품목(본사 적정은 창고별 재고현황에서 넣는다)"><input type="checkbox" id="hnWsHqLack"> 본사 적정재고 부족 <span id="hnWsLackN"></span></label>
        <span class="sp"></span>
        <button type="button" class="btn btn-navy" id="hnGoWs" title="왼쪽 메뉴 「창고별 재고현황」을 엽니다 — 적정재고·이동·엑셀">📊 창고별 재고현황으로 →</button>
      </div>
      <div class="hn-sum" id="hnWsSum" style="display:none"></div>
      <div class="hn-b" id="hnWsBody"></div>
    </section>
  </div>
</div>

<%-- 📅 입고 예정 달력 (2026-12-10) — 날짜 줄의 [📅 달력 보기]가 연다. 내용은 hnCalPaint() 가 채운다 --%>
<div class="hn-cal" id="hnCal">
  <div class="bx" role="dialog" aria-label="입고 예정 달력">
    <div class="ch">
      <b class="t">📅 입고 예정 달력</b>
      <button type="button" class="btn nv" data-calnav="-1" title="이전 달">◀</button>
      <b class="ym" id="hnCalYm"></b>
      <button type="button" class="btn nv" data-calnav="1" title="다음 달">▶</button>
      <button type="button" class="btn" data-calnav="today" title="오늘이 있는 달로">오늘</button>
      <span class="ms" id="hnCalMs"></span>
      <span class="sp"></span>
      <span class="lg"><span class="c wait">미입고</span><span class="c part">부분 입고</span><span class="c done">입고 끝</span></span>
      <button type="button" class="btn" data-calx="1" title="닫기 (Esc)">✕ 닫기</button>
    </div>
    <div class="sc">
      <div class="wk"><span class="sun">일</span><span>월</span><span>화</span><span>수</span><span>목</span><span>금</span><span class="sat">토</span></div>
      <div class="gr" id="hnCalGr"></div>
      <div class="dt" id="hnCalDt"></div>
      <div class="nt2" id="hnCalNote"></div>
    </div>
  </div>
</div>

<script>
var CTX = '${pageContext.request.contextPath}';
var WK = ['일','월','화','수','목','금','토'];
function esc(v){ return String(v==null?'':v).replace(/[&<>"']/g,function(c){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); }
function d8(s){ s=String(s||''); return new Date(+s.slice(0,4), +s.slice(4,6)-1, +s.slice(6,8)); }
function ymdw(s){ s=String(s||''); return s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8)+'('+WK[d8(s).getDay()]+')'; }
function num(v){ var x=Number(v); if(!isFinite(x)) return '0'; return (Math.round(x*100)/100).toLocaleString('ko-KR'); }
function post(url, body){
  return fetch(CTX+url, { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body: body||'' })
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); });
}

/* 셸(부모)의 메뉴를 눌러 화면을 열고, 그 화면의 함수가 준비되면 부른다 — emp-badge.js openScreen 과 같은 요령 */
function hnOpenScreen(key, ready, run){
  var P = window.parent, a = null;
  try { a = P && P !== window ? P.document.querySelector('.logi-side a.mi[data-key="'+key+'"]') : null; } catch(e){ a = null; }
  if(!a){ _alertBox('그 화면을 메뉴에서 찾지 못했습니다. 왼쪽 메뉴에서 직접 열어 주세요.', {icon:'ℹ️'}); return; }
  a.click();
  var n = 0;
  (function tryRun(){
    var f = null, w = null;
    try { f = P.document.getElementById('if-'+key); w = f && f.contentWindow; } catch(e){}
    if(w && ready(w)){ try{ run(w); }catch(e){} return; }
    if(++n < 24) setTimeout(tryRun, 250);
  })();
}
function hnGoPo(seq){
  if(seq) hnOpenScreen('poReg', function(w){ return typeof w.poOpen === 'function'; }, function(w){ w.poOpen(Number(seq)); });
  else hnOpenScreen('poReg', function(){ return true; }, function(){});
}

/* ── ① 입고 예정 발주 ── */
var HN_PO_KEY = 'konetHnPo';
function hnPoPrefLoad(){
  var o = {}; try { o = JSON.parse(localStorage.getItem(HN_PO_KEY)||'{}') || {}; } catch(e){ o = {}; }
  document.getElementById('hnPast').checked = (o.past === true);
  var sel = document.getElementById('hnPastDays'); sel.value = (o.days && /^(7|30|90|365|all)$/.test(String(o.days))) ? String(o.days) : '30';
  document.getElementById('hnDone').checked = (o.done === true);
  hnBlinkSync();
}
/* 깜박임 기준 = 회사 설정(DB) func.poBlinkDays — 예정일까지 남은 날 ≤ 이 값이면 깜박(-1 = 끄기). 못 읽으면 3.
   이 화면은 보여 주기만 한다(바꾸는 곳 = 회사 정보 수정 ▸ ④ 화면 기준설정) */
var HN_BLINK_OK = [-1,0,1,2,3,5,7,14], HN_BLINK_N = 3;
function hnBlinkCfg(){ var v = NaN; try { v = Number(window.konetSet && window.konetSet.f('poBlinkDays')); } catch(e){} return HN_BLINK_OK.indexOf(v) >= 0 ? v : 3; }
function hnBlinkSync(){
  HN_BLINK_N = hnBlinkCfg();
  document.getElementById('hnBlinkTxt').textContent = HN_BLINK_N < 0 ? '끄기' : (HN_BLINK_N === 0 ? '오늘만' : HN_BLINK_N+'일 전부터');
}
function hnBlinkN(){ return HN_BLINK_N; }
function hnPoPrefSave(){
  try { localStorage.setItem(HN_PO_KEY, JSON.stringify({ past: document.getElementById('hnPast').checked, days: document.getElementById('hnPastDays').value, done: document.getElementById('hnDone').checked })); } catch(e){}
}
var HN_PO_DATA = null;   /* 마지막으로 받은 것 — 「지난 것 보기」만 바뀌면 다시 묻지 않고 그린다 */
function hnPoOpt(reload){
  hnPoPrefSave();
  if(reload || !HN_PO_DATA) hnPoLoad(); else hnPoPaint();
}
var HN_PO_REQ = 0;
function hnPoLoad(){
  var my = ++HN_PO_REQ;
  var days = document.getElementById('hnPastDays').value, done = document.getElementById('hnDone').checked ? 'Y' : 'N';
  document.getElementById('hnPoSum').textContent = '불러오는 중…';
  return post('/mangr/poDueBoard.do', 'pastDays='+encodeURIComponent(days)+'&incDone='+done)
    .then(function(j){
      if(my !== HN_PO_REQ) return;   /* 더 새 조회가 나갔다 — 늦게 온 옛 응답은 버린다 */
      if(!j || j.result !== 'OK'){ HN_PO_DATA = null; document.getElementById('hnTabPoN').textContent = '!'; document.getElementById('hnPoSum').innerHTML = '<span style="color:#b23b3b">'+esc((j && j.msg) || (j && j.login === 'N' ? '로그인이 끊겼습니다. 다시 로그인해 주세요.' : '입고 예정 발주를 읽지 못했습니다.'))+'</span>'; document.getElementById('hnPoBody').innerHTML=''; return; }
      HN_PO_DATA = j; hnPoPaint();
    })
    .catch(function(){ if(my !== HN_PO_REQ) return; HN_PO_DATA = null; document.getElementById('hnPoSum').innerHTML = '<span style="color:#b23b3b">입고 예정 발주를 읽지 못했습니다.</span>'; document.getElementById('hnPoBody').innerHTML=''; });
}
/* 품목 칸 — 서버의 items(줄마다 「품목명 TAB 수량 TAB 남은 수량」)가 있으면 품목마다 한 줄. 없으면(옛 서버) 종전대로 첫 품목 + 외 n종 */
/* 전 품목 미입고 발주 줄 (2026-12-21) — 「이전 미입고」 칸과 말풍선 「다른 발주」가 같이 쓴다. /mangr/poRemainLines.do (prodCd 없이 = 전 품목) */
var HN_PO_ALL = null;
/* 상품 사진 정보 (2026-12-24 사용자 캡처 「이것 마우스 대면 팝업 보여주는데 이미지 있으면 같이 보여주세요」) — 상품코드 등록에서 넣은 사진(/prod/photoList.do · 그림 빼고 정보만).
     품목코드 말풍선(hnStkTipHtml)이 대표 사진(차례가 앞선 것)을 맨 위에 보인다. 못 읽으면(표 없음 등) 조용히 사진 없이 */
var HN_PH = {};
function hnPhLoad(){ return postJson('/prod/photoList.do', {}).then(function(j){ var m = {}; ((j && j.data) || []).forEach(function(r){ var k = String(r.prodCd || ''); if(!k || !r.photoSeq) return; if(!m[k] || Number(r.sortNo) < Number(m[k].sortNo)) m[k] = r; }); HN_PH = m; }).catch(function(){}); }
function hnPhHtml(cd){ var p = HN_PH[String(cd)]; if(!p) return '';
  return '<div class="ph"><img alt="" src="'+esc(CTX+'/prod/photoImg.do?seq='+encodeURIComponent(p.photoSeq)+'&thumb=1&v='+encodeURIComponent(p.ver || ''))+'"></div>'; }
function hnPoAllLoad(){ return post('/mangr/poRemainLines.do', '').then(function(j){ var m = {}; ((j && j.ok === 'Y' && j.data) || []).forEach(function(x){ var k = String(x.prodCd || ''); if(k) (m[k] || (m[k] = [])).push(x); });
    HN_PO_ALL = m; Object.keys(m).forEach(function(k){ HN_PO_LINES[k] = m[k]; }); if(HN_PO_DATA) hnPoPaint(); }).catch(function(){ HN_PO_ALL = {}; }); }
function hnYmd(add){ var t = new Date(); t.setDate(t.getDate()+add); return t.getFullYear()+('0'+(t.getMonth()+1)).slice(-2)+('0'+t.getDate()).slice(-2); }
function hnPrevPo(cd, x){
  var L = (HN_PO_ALL || {})[cd] || [], d = String(x.poDt || ''), no = String(x.poNo || '');
  return L.filter(function(y){ var yd = String(y.poDt || ''), yn = String(y.poNo || ''); return yd < d || (yd === d && yn < no); });
}
/* 남은 수량이 뒤 날짜 발주로 다시 잡혔는지 (2026-12-21 「나머지는 2027-01-04 40개 있어서 여기에 표시됨」) —
     일부만 들어온 줄인데 같은 품목의 뒤 날짜 발주가 있으면 수량 칸 아래에 「↪ 2027-01-04 예정 80 (12-17 0001)」 + 마감 필요.
     남은 수량을 새 발주에 넣었으면 이 줄의 남음은 겹쳐 세어진다 — 이 줄을 마감하면 입고예정이 맞아진다 */
function hnNextPoHtml(cd, x, q, lf){
  if(!cd || !(lf > 0 && lf < q)) return '';
  var L = (HN_PO_ALL || {})[cd] || [], d = String(x.poDt || ''), no = String(x.poNo || '');
  var N = L.filter(function(y){ var yd = String(y.poDt || ''), yn = String(y.poNo || ''); return yd > d || (yd === d && yn > no); });
  if(!N.length) return '';
  function ymd(v){ v = String(v || ''); return v ? v.slice(0,4)+'-'+v.slice(4,6)+'-'+v.slice(6,8) : ''; }
  var y = N[0], due = String(y.dueDt || ''), tip = '남은 '+num(lf)+' 과 같은 품목이 뒤 날짜 발주에 있습니다\n'
    + N.map(function(z){ return ymd(z.poDt)+' '+(z.poNo || '')+' · 잔량 '+num(z.remainQty)+(z.dueDt ? ' · 입고예정 '+ymd(z.dueDt) : ''); }).join('\n')
    + '\n남은 수량을 새 발주에 넣었으면 이 줄을 발주서 관리에서 마감하세요(입고예정이 겹쳐 세어집니다)';
  return '<br><span class="nx" title="'+esc(tip)+'">↪ '+(due ? esc(ymd(due))+' 예정 ' : esc(ymd(y.poDt))+' 발주 ')+num(y.remainQty)+(N.length > 1 ? ' 외 '+(N.length-1) : '')+(due && due < hnYmd(0) ? ' <span class="lk">마감 필요</span>' : '')+'</span>';   /* 미래 일자면 꼬리표 없음 (2026-12-21 「미래일자는 마감 필요 제거」) */
}
function hnPrevPoHtml(cd, x){
  if(!cd) return '<span class="pv"></span>';
  var P = hnPrevPo(cd, x), q = P.reduce(function(a, y){ return a + (Number(y.remainQty) || 0); }, 0);
  if(!q) return '<span class="pv"></span>';
  var tip = '이전 날짜 발주 중 미입고\n' + P.map(function(y){ var yd = String(y.poDt || ''); return yd.slice(0,4)+'-'+yd.slice(4,6)+'-'+yd.slice(6,8)+' '+(y.poNo || '')+' 잔량 '+num(y.remainQty)+(Number(y.inQty) > 0 ? ' ('+num(y.qty)+' 중 '+num(y.inQty)+' 입고 — 마감 필요)' : ' (미입고'+(y.dueDt ? ' · 예정 '+String(y.dueDt).slice(0,4)+'-'+String(y.dueDt).slice(4,6)+'-'+String(y.dueDt).slice(6,8) : '')+((y.dueDt ? String(y.dueDt) < hnYmd(0) : true) ? ' — 마감 필요' : '')+')'); }).join('\n');
  return '<span class="pv" title="'+esc(tip)+'">'+num(q)+'</span>';
}
var HN_ITEM_Q = '';   /* 품목 검색어(소문자) — hnPoPaint 가 넣는다 */
function hnItemHit(nm, cd){ return !!HN_ITEM_Q && (String(nm||'').toLowerCase().indexOf(HN_ITEM_Q) >= 0 || String(cd||'').toLowerCase().indexOf(HN_ITEM_Q) >= 0); }
function hnPoItems(x, cnt){
  var raw = String(x.items == null ? '' : x.items);
  if(!raw) return '<span class="pn" title="'+esc(x.firstNm)+'">'+esc(x.firstNm||'')+(cnt>1 ? ' <small>외 '+(cnt-1)+'종</small>' : '')+'</span>';
  var h = '', lines = raw.split('\n').filter(function(ln){ return !!ln; }), mul = lines.length > 1;
  lines.forEach(function(ln){
    var p = ln.split('\t'), nm = p[0] || '', q = Number(p[1]) || 0, lf = Number(p[2]) || 0, cd = p[4] || '';
    h += '<span class="it'+(lf <= 0 ? ' fin' : '')+(hnItemHit(nm, cd) ? ' hit' : '')+'"'+(cd ? ' data-cd="'+esc(cd)+'" data-lf="'+lf+'" data-wh="'+esc(x.whNm || '')+'" data-po="'+esc(String(x.poDt||'')+'-'+String(x.poNo||''))+'"' : '')+'><span class="nm"'+(cd ? '' : ' title="'+esc(nm)+'"')+'>'+(cd ? '<span class="cd" data-ppc="'+esc(cd)+'">'+(window.ppvThumb ? ppvThumb(cd) : '')+esc(cd)+'</span>' : '')+esc(nm)+'</span>'
       + '<span class="q"><b>'+num(q)+'</b>'+(lf > 0 && lf < q ? ' · 입고 <span class="rc">'+num(q-lf)+'</span> · 남음 <span class="lf">'+num(lf)+'</span>' : (lf <= 0 ? ' · 입고 끝' : ''))+hnNextPoHtml(cd, x, q, lf)+'</span>'
       + hnPrevPoHtml(cd, x)
       /* 여럿일 때만 — 합계수량 칸에도 그 품목 수량(같은 날 「여기도 표시」 — 품목 하나짜리 줄처럼 수량·합계수량 둘 다), 금액 칸에 품목 금액(넷째 칸이 없는 옛 서버면 빈칸) */
       + (mul ? '<span class="t">'+num(q)+'</span>' : '')
       + (mul ? '<span class="a">'+(p.length > 3 && p[3] !== '' ? num(Number(p[3])||0)+'원' : '')+'</span>' : '')
       + '</span>';
  });
  if(!mul) return '<span class="pn ls">'+h+'</span>';
  /* 합계 줄 — 합계수량 · 금액 칸 아래에 발주서 합계, 덜 들어왔으면 남음 */
  var rem = Number(x.remainSum)||0, inS = Number(x.inSum)||0;
  h += '<span class="sm"><span class="sl">합계 <small>'+lines.length+'종</small></span>'
     + '<span class="sr">'+(rem > 0 && inS > 0 ? '입고 <span class="rc">'+num(inS)+'</span> · 남음 <span class="lf">'+num(rem)+'</span>' : '')+'</span>'
     + '<span class="su"></span>'
     + '<span class="tq"><b>'+num(x.totQty)+'</b></span>'
     + '<span class="am"><b>'+num(x.totAmt)+'</b>원</span></span>';
  return '<span class="pn ls mul">'+h+'</span>';
}
function hnPoRow(x){
  var pd = String(x.poDt||''), cnt = Number(x.lineCnt)||0, rem = Number(x.remainSum)||0, inS = Number(x.inSum)||0;
  var st = rem <= 0 ? 'done' : (inS > 0 ? 'part' : '');
  return '<div class="pd-i'+(st==='done'?' done':'')+(x._soon && st!=='done' ? ' soon' : '')+'" data-seq="'+esc(x.poSeq)+'">'
    + '<span class="no">'+esc(pd.slice(0,4)+'-'+pd.slice(4,6)+'-'+pd.slice(6,8)+' '+(x.poNo||''))+'</span>'
    + '<span class="vn" title="'+esc(x.vendorNm)+'">'+esc(x.vendorNm||'(거래처 없음)')+'</span>'
    + (function(){ var it = hnPoItems(x, cnt);
        /* 품목 여럿(.mul)이면 합계수량·금액은 품목 칸 안 합계 줄에 이미 있다 */
        return it.indexOf('pn ls mul') >= 0 ? it
          : it + '<span class="tq"><b>'+num(x.totQty)+'</b></span>'   /* 덜 들어온 것은 같은 줄 수량 칸에 「입고 n · 남음 m」로 이미 보인다 */
               + '<span class="am"><b>'+num(x.totAmt)+'</b>원</span>'; })()
    /* 입고처(판매처로 바로 가는 발주의 받는 곳)를 적었으면 창고 대신 주황 📍 로 (2026-12-29 업무 알림판에 입고처 보이게) */
    + (x.dlvTo ? '<span class="wh dl" title="'+esc('입고처(판매처로 바로) : '+x.dlvTo)+'">📍 '+esc(x.dlvTo)+'</span>'
    : '<span class="wh'+(x.whNm?'':' no')+'" title="'+esc(x.whNm ? '입고 창고 '+x.whNm : '입고 창고 미지정 발주서')+'">'+esc(x.whNm||'미지정')+'</span>')
    /* 비고 — 첫 줄 상태 앞(칸은 늘 둔다 — 비어도 상태가 제자리에 오게). 길면 … 으로 줄이고 마우스를 올리면 전부 */
    + '<span class="rm" title="'+esc((x.mgrNm ? '담당 '+x.mgrNm : '')+(x.mgrNm && x.remark ? ' · ' : '')+(x.remark||''))+'">'
    +   (x.mgrNm ? '<span class="mg">담당 '+esc(x.mgrNm)+'</span>' : '')+(x.mgrNm && x.remark ? '<span class="mg"> · </span>' : '')+esc(x.remark||'')+'</span>'
    + '<span class="tg '+st+'">'+(st==='done' ? '입고 끝' : (st==='part' ? '부분 입고' : '미입고'))+'</span>'
    + '</div>';
}
/* ══ 📅 달력 보기 (2026-12-10 사용자 캡처 「표시부분에 달력보기 누르면 달력에서 보듯이 보이게 (직관적으로) 달력을 다시 보는 경우가 있음」) ══
   · 날짜 줄(.pd-d)마다 [📅 달력 보기] → 그 날짜가 든 달의 달력 창(#hnCal). 누른 날짜가 골라진 채로 열린다.
   · 자료 = HN_CAL.rows — hnPoPaint 가 «목록에 실제로 그린 줄»을 그대로 넘긴다(지난 예정일 보기 · 입고 끝난 것 포함 · 거래처 검색이 달력에도 같이 걸린다 → 목록과 달력이 어긋나지 않는다. 서버에 다시 안 묻는다).
   · 날짜 칸 = 그 날 입고 예정 발주서마다 거래처 이름 한 줄(상태 색 : wait 미입고 · part 부분 입고 · done 입고 끝), 6건 넘으면 「+n건 더」. 오늘 · 고른 날 · 토·일 색.
   · 날짜를 누르면 아래(#hnCalDt)에 그 날 발주서 표, [목록에서 보기 →] = 창을 닫고 목록의 그 날짜 줄로(잠깐 노랗게).
   · 창이 열린 채 목록이 다시 그려지면(새로고침·옵션) 달력도 다시 그린다. Esc · 바깥 누르기 · [✕ 닫기] 로 닫는다. 달·고른 날은 저장하지 않는다 */
var HN_CAL = { rows:[], today:'', note:'' }, HN_CAL_YM = '', HN_CAL_SEL = '', HN_CAL_MAX = 6;
function hnCalSt(x){ var rem = Number(x.remainSum)||0, inS = Number(x.inSum)||0; return rem <= 0 ? 'done' : (inS > 0 ? 'part' : 'wait'); }
function hnCalStNm(st){ return st === 'done' ? '입고 끝' : (st === 'part' ? '부분 입고' : '미입고'); }
function hnCalKey(dt){ return String(dt.getFullYear()) + ('0'+(dt.getMonth()+1)).slice(-2) + ('0'+dt.getDate()).slice(-2); }
function hnCalIsOpen(){ var el = document.getElementById('hnCal'); return !!(el && el.classList.contains('on')); }
function hnCalOpen(day){ if(!/^\d{8}$/.test(String(day||''))) return; HN_CAL_SEL = String(day); HN_CAL_YM = HN_CAL_SEL.slice(0,6); hnCalPaint(); document.getElementById('hnCal').classList.add('on'); }
function hnCalClose(){ document.getElementById('hnCal').classList.remove('on'); }
function hnCalMove(n){ var d = new Date(+HN_CAL_YM.slice(0,4), +HN_CAL_YM.slice(4,6)-1+n, 1); HN_CAL_YM = hnCalKey(d).slice(0,6); hnCalPaint(); }
function hnCalToday(){ var a = HN_CAL.today || hnCalKey(new Date()); HN_CAL_SEL = a; HN_CAL_YM = a.slice(0,6); hnCalPaint(); }
function hnCalDfTag(day){
  var a = HN_CAL.today; if(!a) return '';
  var df = Math.round((d8(day) - d8(a)) / 86400000), left = HN_CAL.rows.some(function(x){ return x._d === day && Number(x.remainSum) > 0; });
  return '<i class="'+(df < 0 ? (left ? 'late' : 'past') : (df === 0 ? 'late' : ''))+'">'+(df < 0 ? Math.abs(df)+'일 지남' : (df === 0 ? '오늘' : 'D-'+df))+'</i>';
}
function hnCalPaint(){
  if(!/^\d{6}$/.test(HN_CAL_YM)) return;
  var y = +HN_CAL_YM.slice(0,4), m = +HN_CAL_YM.slice(4,6)-1, a = HN_CAL.today;
  var by = {}, monN = 0, monLeft = 0;
  HN_CAL.rows.forEach(function(x){ (by[x._d] = by[x._d] || []).push(x); if(x._d.slice(0,6) === HN_CAL_YM){ monN++; if(Number(x.remainSum) > 0) monLeft++; } });
  document.getElementById('hnCalYm').textContent = y+'년 '+(m+1)+'월';
  document.getElementById('hnCalMs').innerHTML = monN ? '이 달 입고 예정 <b>'+monN+'</b>건'+(monLeft ? ' · 덜 들어온 것 <b class="late">'+monLeft+'</b>건' : ' · 모두 입고 끝') : '이 달 입고 예정 없음';
  var first = new Date(y, m, 1), last = new Date(y, m+1, 0), weeks = Math.ceil((first.getDay() + last.getDate()) / 7), h = '';
  for(var i = 0; i < weeks*7; i++){
    var dt = new Date(y, m, 1 - first.getDay() + i), k = hnCalKey(dt), list = by[k] || [], wd = dt.getDay();
    var late = !!(a && k < a && list.some(function(x){ return Number(x.remainSum) > 0; }));
    h += '<div class="cd'+(dt.getMonth() !== m ? ' ot' : '')+(k === a ? ' tdy' : '')+(k === HN_CAL_SEL ? ' sel' : '')+(wd === 0 ? ' sun' : (wd === 6 ? ' sat' : ''))+(late ? ' late' : '')+'" data-day="'+k+'" title="'+esc(ymdw(k))+(list.length ? ' — 입고 예정 '+list.length+'건 (눌러서 아래에 펼치기)' : '')+'">'
       + '<div class="dn"><b>'+dt.getDate()+'</b>'+(k === a ? '<em>오늘</em>' : '')+(list.length ? '<span class="n">'+list.length+'건</span>' : '')+'</div>';
    list.slice(0, HN_CAL_MAX).forEach(function(x){ var st = hnCalSt(x); h += '<span class="c '+st+'">'+esc(x.vendorNm||'(거래처 없음)')+'</span>'; });
    if(list.length > HN_CAL_MAX) h += '<span class="mo">+'+(list.length - HN_CAL_MAX)+'건 더</span>';
    h += '</div>';
  }
  document.getElementById('hnCalGr').innerHTML = h;
  /* 고른 날의 발주서 */
  var sl = by[HN_CAL_SEL] || [], d = '';
  if(/^\d{8}$/.test(HN_CAL_SEL)){
    var slLeft = sl.filter(function(x){ return Number(x.remainSum) > 0; }).length;
    d += '<div class="dh"><b>'+esc(ymdw(HN_CAL_SEL))+' 입고 예정</b>'+hnCalDfTag(HN_CAL_SEL)
       + '<span class="cn">'+(sl.length ? sl.length+'건'+(slLeft ? ' · 덜 들어온 것 '+slLeft+'건' : ' · 모두 입고 끝') : '')+'</span><span class="sp"></span>'
       + (sl.length ? '<button type="button" class="btn btn-navy" data-calgo="'+HN_CAL_SEL+'" title="달력을 닫고 목록의 이 날짜로 갑니다">목록에서 보기 →</button>' : '')+'</div>';
    if(sl.length){
      d += '<div class="dr h"><span class="ce">발주일 · 번호</span><span class="ce">거래처</span><span class="ce">품목</span><span class="ce">합계수량</span><span class="ce">입고 · 남음</span><span class="ce">금액</span><span class="ce">상태</span></div>';
      sl.forEach(function(x){
        var pd = String(x.poDt||''), cnt = Number(x.lineCnt)||0, rem = Number(x.remainSum)||0, inS = Number(x.inSum)||0, st = hnCalSt(x);
        var nm = String(x.items == null ? '' : x.items).split('\n')[0].split('\t')[0] || String(x.firstNm||'');
        d += '<div class="dr"><span>'+esc(pd.slice(0,4)+'-'+pd.slice(4,6)+'-'+pd.slice(6,8)+' '+(x.poNo||''))+'</span>'
           + '<span class="vn" title="'+esc(x.vendorNm)+'">'+esc(x.vendorNm||'(거래처 없음)')+'</span>'
           + '<span title="'+esc(nm)+'">'+esc(nm)+(cnt > 1 ? ' <small>외 '+(cnt-1)+'종</small>' : '')+'</span>'
           + '<span class="r"><b>'+num(x.totQty)+'</b></span>'
           + '<span class="ce">'+(st === 'done' ? '<span class="rc">입고 끝</span>' : (st === 'part' ? '입고 <span class="rc">'+num(inS)+'</span> · 남음 <span class="lf">'+num(rem)+'</span>' : '남음 <span class="lf">'+num(rem)+'</span>'))+'</span>'
           + '<span class="r"><b>'+num(x.totAmt)+'</b>원</span>'
           + '<span class="ce"><span class="c '+st+'">'+hnCalStNm(st)+'</span></span></div>';
      });
    } else d += '<div class="de">이 날 입고 예정인 발주서가 없습니다.</div>';
  }
  document.getElementById('hnCalDt').innerHTML = d;
  document.getElementById('hnCalNote').textContent = HN_CAL.note ? '※ 목록에 보이는 것과 같습니다 — '+HN_CAL.note : '';
}
function hnCalGo(day){
  hnCalClose();
  var el = document.querySelector('#hnPoBody .pd-d[data-day="'+day+'"]'); if(!el) return;
  if(HN_FOLD[day]){ delete HN_FOLD[day]; hnFoldApply(); }
  try { el.scrollIntoView({ block:'start' }); } catch(e){ el.scrollIntoView(); }
  el.classList.remove('flash'); void el.offsetWidth; el.classList.add('flash');
}
document.getElementById('hnCal').addEventListener('click', function(e){
  var t = e.target; if(t === this){ hnCalClose(); return; }
  if(!t.closest) return;
  if(t.closest('[data-calx]')){ hnCalClose(); return; }
  var nv = t.closest('[data-calnav]'); if(nv){ var v = nv.getAttribute('data-calnav'); if(v === 'today') hnCalToday(); else hnCalMove(Number(v)); return; }
  var go = t.closest('[data-calgo]'); if(go){ hnCalGo(go.getAttribute('data-calgo')); return; }
  var cd = t.closest('.cd[data-day]'); if(cd){ HN_CAL_SEL = cd.getAttribute('data-day'); if(HN_CAL_SEL.slice(0,6) !== HN_CAL_YM) HN_CAL_YM = HN_CAL_SEL.slice(0,6); hnCalPaint();
    var dtEl = document.getElementById('hnCalDt'); try { dtEl.scrollIntoView({ block:'nearest' }); } catch(x){}   /* 건수가 많은 날은 아래 표가 창 밖으로 나간다 — 보이는 데까지 내린다 */ }
});
document.addEventListener('keydown', function(e){ if(e.key === 'Escape' && hnCalIsOpen()) hnCalClose(); });
function hnPoPaint(){
  var j = HN_PO_DATA; if(!j) return;
  var a = /^\d{8}$/.test(String(j.today||'')) ? String(j.today) : '';
  var showPast = document.getElementById('hnPast').checked, done = document.getElementById('hnDone').checked;
  var sel = document.getElementById('hnPastDays');
  var fut = [], past = [];
  (j.data||[]).forEach(function(x){ var d = String(x.dueDt||'').replace(/[^0-9]/g,''); if(d.length !== 8) return; x._d = d; (d >= a ? fut : past).push(x); });
  function ord(p,q){ return p._d < q._d ? -1 : (p._d > q._d ? 1 : (String(p.poDt) < String(q.poDt) ? -1 : (String(p.poDt) > String(q.poDt) ? 1 : (String(p.poNo) < String(q.poNo) ? -1 : 1)))); }
  fut.sort(ord); past.sort(ord);
  /* 거래처 검색 (2026-12-09 「거래처 검색가능하게」) — 거래처 이름에 검색어가 든 줄만. 탭 숫자(allN)는 거르기 전 건수 */
  var allN = fut.length + (showPast ? past.length : 0);
  var vEl = document.getElementById('hnVen'), vRaw = String(vEl.value||'').trim(), vq = vRaw.toLowerCase();
  vEl.classList.toggle('on', !!vq);
  if(vq){ var vHit = function(x){ return String(x.vendorNm||'').toLowerCase().indexOf(vq) >= 0; }; fut = fut.filter(vHit); past = past.filter(vHit); }
  /* 품목 검색 (2026-12-24 「품목코드명 검색도 되게」) — 품목코드나 품목명에 검색어가 든 품목이 «하나라도» 있는 발주서만(발주서는 통째로 보이고 맞는 품목 줄만 노랗게 — hnPoItems). 거래처 검색과 함께 걸린다 */
  var iEl = document.getElementById('hnItem'), iRaw = String(iEl.value||'').trim(), iq = iRaw.toLowerCase();
  iEl.classList.toggle('on', !!iq); HN_ITEM_Q = iq;
  if(iq){ var iHit = function(x){ var t = String(x.items == null ? '' : x.items); if(!t) return hnItemHit(x.firstNm, ''); return t.split('\n').some(function(ln){ var p = ln.split('\t'); return hnItemHit(p[0], p[4]); }); }; fut = fut.filter(iHit); past = past.filter(iHit); }
  var fNm = [ vq ? '거래처 「'+vRaw+'」' : '', iq ? '품목 「'+iRaw+'」' : '' ].filter(function(t){ return !!t; }).join(' · ');   /* 걸려 있는 검색어 — 요약 줄 · 달력 · 빈 목록 안내가 같이 쓴다 */
  /* 📅 달력 자료 = 목록에 그리는 줄 그대로 (2026-12-10) — 창이 열려 있으면 같이 다시 그린다 */
  HN_CAL = { rows:(showPast ? past : []).concat(fut), today:a,
             note:[ showPast ? '' : '지난 예정일은 꺼져 있어 달력에도 나오지 않습니다', done ? '' : '입고 끝난 발주서는 빠져 있습니다', fNm ? fNm+' 만' : '' ].filter(function(t){ return !!t; }).join(' · ') };
  var pastLeft = past.filter(function(x){ return Number(x.remainSum) > 0; }).length;
  var nToday = fut.filter(function(x){ return x._d === a; }).length, nLeft = fut.filter(function(x){ return Number(x.remainSum) > 0; }).length;
  var pastNm = { '7':'최근 7일', '30':'최근 30일', '90':'최근 90일', '365':'최근 1년', 'all':'전체 기간' }[sel.value] || '';

  /* 요약 줄 */
  var s = (fNm ? '<b>'+esc(fNm)+'</b> · ' : '') + '오늘 이후 <b>'+fut.length+'</b>건' + (done && nLeft !== fut.length ? ' (덜 들어온 것 <b>'+nLeft+'</b>)' : '') + (nToday ? ' · 오늘 <b>'+nToday+'</b>' : '');
  if(showPast) s += ' &nbsp;|&nbsp; 지난 예정일('+esc(pastNm)+') <b class="late">'+past.length+'</b>건' + (done && pastLeft !== past.length ? ' (덜 들어온 것 <b class="late">'+pastLeft+'</b>)' : '');
  else if(pastLeft) s += ' &nbsp;|&nbsp; <a data-hn="pastOn" title="눌러서 지난 예정일도 봅니다">예정일 지났는데 덜 들어온 것 '+pastLeft+'건 ('+esc(pastNm)+') — 보기</a>';
  if(j.more === 'Y') s += ' &nbsp;<span style="color:#9a4b00">· 1000건까지만 보입니다 — 기간을 줄여 보세요</span>';
  if(fNm) s += ' &nbsp;<span style="color:#6b7a89">(전체 '+allN+'건 중)</span>';
  document.getElementById('hnPoSum').innerHTML = s;
  document.getElementById('hnTabPoN').textContent = String(allN);

  /* 본문 — 지난 것(켰을 때) → 오늘 이후, 날짜별로 묶는다. 맨 위 머리줄 한 번(줄이 하나라도 있을 때) */
  var h = (fut.length || (showPast && past.length))
    ? '<div class="pd-hd"><span class="no">발주일 · 번호</span><span class="vn">거래처</span><span class="pn"><span class="hcd">품목코드</span><span class="hnm">품목명</span></span><span class="iq">발주수량</span><span class="pv" title="이 발주보다 앞선 날짜의 같은 품목 발주 중 아직 안 들어온 수량">미입고</span><span class="tq">합계발주수량</span><span class="am">금액</span><span class="wh">입고예정지</span><span class="rm">비고</span><span class="tg">상태</span></div>'
    : '';
  var bn = hnBlinkN();
  function group(list, isPast){
    var day = '';
    list.forEach(function(x){
      if(x._d !== day){
        day = x._d;
        var df = a ? Math.round((d8(day) - d8(a)) / 86400000) : 0, left = list.some(function(y){ return y._d === day && Number(y.remainSum) > 0; });
        var cls = isPast ? (left ? 'late' : 'past') : (df === 0 ? 'tdy' : (df > 7 ? 'far' : ''));
        /* [같은 날] 「도래 3일전것부터는 깜박깜박」 → [같은 날] 「언제부터 깜박하는지 설정하게」(⚡ 깜박임 고르기, 기본 3일) — 예정일이 고른 날 안이거나 지났는데 덜 들어온 날은 날짜 꼬리표가 깜박인다 */
        if(bn >= 0 && df <= bn && left) cls += ' soon';
        var dn = list.filter(function(y){ return y._d === day; }).length;
        h += '<div class="pd-d '+cls+(HN_FOLD[day] ? ' fold' : '')+'" data-day="'+day+'" title="누르면 이 날짜를 접거나 펼칩니다"><span class="pd-fd">▼</span>'+esc(ymdw(day))+' 입고 예정 <i>'+(df < 0 ? Math.abs(df)+'일 지남' : (df === 0 ? '오늘' : 'D-'+df))+'</i>'
           + '<button type="button" class="pd-cal" data-cal="'+day+'" title="이 날짜가 든 달을 달력으로 봅니다 — 날짜마다 입고 예정 거래처가 놓입니다">📅 달력 보기</button><span class="pd-fn">접힘 · '+dn+'건</span></div>';
      }
      /* 그 날의 줄 중 덜 들어온 것은 상태 표시(미입고·부분 입고)도 깜박인다 — 다 들어온 줄은 안 깜박 */
      x._soon = (a && bn >= 0) ? (Math.round((d8(x._d) - d8(a)) / 86400000) <= bn && Number(x.remainSum) > 0) : false;
      h += hnPoRow(x);
    });
  }
  if(showPast){
    h += '<div class="pd-sep">지난 예정일 · '+esc(pastNm)+'</div>';
    if(past.length) group(past, true); else h += '<div class="hn-e" style="padding:12px">이 기간에 지난 예정일 발주서가 없습니다.</div>';
    h += '<div class="pd-sep">오늘 이후</div>';
  }
  if(fut.length) group(fut, false);
  else if(fNm) h += '<div class="hn-e">'+esc(fNm)+' 의 오늘 이후 입고 예정 발주서가 없습니다.<br><span style="font-size:13.5px">검색어를 지우면 전부 보입니다.</span></div>';
  else h += '<div class="hn-e">오늘 이후 입고 예정인 발주서가 없습니다.<br><span style="font-size:13.5px">발주서 관리에서 발주서를 열어 「입고예정일」을 적으면 여기에 보입니다.</span></div>';
  document.getElementById('hnPoBody').innerHTML = h;
  hnFoldApply();
  if(hnCalIsOpen()) hnCalPaint();
}
/* 일자 접기·펼치기 (2027-01-02 「일자 접기 펼치기 기능 기본은 펼치기」) — 일자 줄을 누르면 그 날의 줄을 숨긴다. 기억하지 않는다(화면을 다시 열면 모두 펼침) */
var HN_FOLD = {};
function hnFoldApply(){
  var hide = false;
  Array.prototype.forEach.call(document.getElementById('hnPoBody').children, function(el){
    var c = el.classList;
    if(c.contains('pd-d')){ hide = !!HN_FOLD[el.getAttribute('data-day')]; c.toggle('fold', hide); return; }
    if(c.contains('pd-sep') || c.contains('pd-hd') || c.contains('hn-e')){ hide = false; return; }
    el.style.display = hide ? 'none' : '';
  });
  /* 전체 접기·펼치기 단추 (2027-01-02) — 하나라도 펼쳐져 있으면 「모두 접기」, 전부 접혀 있으면 「모두 펼치기」 */
  var ds = hnFoldDays(), bt = document.getElementById('hnFoldAll'), allF = ds.length > 0 && ds.every(function(k){ return HN_FOLD[k]; });
  bt.style.display = ds.length ? '' : 'none'; bt.textContent = allF ? '▼ 모두 펼치기' : '▲ 모두 접기';
}
function hnFoldDays(){ return Array.prototype.map.call(document.querySelectorAll('#hnPoBody .pd-d'), function(el){ return el.getAttribute('data-day'); }); }
document.getElementById('hnFoldAll').addEventListener('click', function(){
  var ds = hnFoldDays(), allF = ds.length > 0 && ds.every(function(k){ return HN_FOLD[k]; });
  HN_FOLD = {}; if(!allF) ds.forEach(function(k){ HN_FOLD[k] = 1; });
  hnFoldApply();
});
document.getElementById('hnPoBody').addEventListener('click', function(e){ var b = e.target.closest ? e.target.closest('[data-cal]') : null; if(b){ hnCalOpen(b.getAttribute('data-cal')); return; }
  var d = e.target.closest ? e.target.closest('.pd-d') : null; if(d){ var k = d.getAttribute('data-day'); if(HN_FOLD[k]) delete HN_FOLD[k]; else HN_FOLD[k] = 1; hnFoldApply(); } });   /* 📅 달력 보기 */
function hnPastOn(){ document.getElementById('hnPast').checked = true; hnPoOpt(false); }
/* 단추·칸 — 화면 글(HTML)에 onclick 을 달지 않고 여기서 한 번에 */
/* 줄 클릭 → 발주서 관리 이동은 뺐다(같은 날 사용자 「상단 버튼 제공하니까」) — 위 [📋 발주서 관리로 →] 만 */
document.getElementById('hnPoSum').addEventListener('click', function(e){ if(e.target.closest && e.target.closest('[data-hn="pastOn"]')) hnPastOn(); });
document.getElementById('hnPast').addEventListener('change', function(){ hnPoOpt(false); });
document.getElementById('hnVen').addEventListener('input', function(){ if(HN_PO_DATA) hnPoPaint(); });
document.getElementById('hnItem').addEventListener('input', function(){ if(HN_PO_DATA) hnPoPaint(); });   /* 품목 검색 (2026-12-24) */   /* 거래처 검색 — 치는 대로 거른다(다시 묻지 않는다) */
document.getElementById('hnPastDays').addEventListener('change', function(){ hnPoOpt(true); });
document.getElementById('hnDone').addEventListener('change', function(){ hnPoOpt(true); });
document.getElementById('hnGoPo').addEventListener('click', function(){ hnGoPo(''); });
document.getElementById('hnReload').addEventListener('click', function(){ hnLoadAll(); });

/* ── ② 공지사항 (직원 공지 · 내림차순) ── */
function postJson(url, obj){
  return fetch(CTX+url, { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/json; charset=UTF-8'}, body: JSON.stringify(obj||{}) })
    .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); });
}
var HN_NT = [], HN_NT_REQ = 0, HN_NT_OPEN = 0;
function hnNtLoad(){
  var my = ++HN_NT_REQ;
  document.getElementById('hnNtSum').textContent = '불러오는 중…';
  return postJson('/emp/noticeList.do', { findData:'' })
    .then(function(j){
      if(my !== HN_NT_REQ) return;
      if(!j || j.result !== 'OK'){ HN_NT = []; document.getElementById('hnNtSum').innerHTML = '<span style="color:#b23b3b">'+esc((j && j.msg) || '공지를 읽지 못했습니다.')+'</span>'; document.getElementById('hnNtBody').innerHTML=''; document.getElementById('hnTabNtN').textContent='!'; return; }
      /* 내림차순 = 등록 시각 늦은 것부터(같으면 번호 큰 것) — 서버의 「고정 먼저」 차례는 쓰지 않는다 */
      HN_NT = (j.list || []).slice().sort(function(p,q){ var a=String(p.regDttm||''), b=String(q.regDttm||''); return a < b ? 1 : (a > b ? -1 : (Number(q.noticeSeq)||0) - (Number(p.noticeSeq)||0)); });
      hnNtPaint();
    })
    .catch(function(){ if(my !== HN_NT_REQ) return; HN_NT = []; document.getElementById('hnNtSum').innerHTML = '<span style="color:#b23b3b">공지를 읽지 못했습니다.</span>'; document.getElementById('hnNtBody').innerHTML=''; document.getElementById('hnTabNtN').textContent='!'; });
}
function hnNtPaint(){
  var unread = HN_NT.filter(function(n){ return n.readYn !== 'Y'; }).length;
  document.getElementById('hnTabNtN').textContent = String(HN_NT.length);
  var nw = document.getElementById('hnTabNtNew'); nw.textContent = unread ? 'NEW '+unread : ''; nw.style.display = unread ? '' : 'none';
  document.getElementById('hnNtSum').innerHTML = '공지 <b>'+HN_NT.length+'</b>건' + (unread ? ' · 안 읽음 <b class="late">'+unread+'</b>' : '') + ' <span style="color:#8794a1">(게시 기간 안의 것)</span>';
  if(!HN_NT.length){ document.getElementById('hnNtBody').innerHTML = '<div class="hn-e">게시 중인 공지가 없습니다.<br><span style="font-size:13.5px">직원 소통 ▸ 직원 공지에서 글을 쓰면 여기에 보입니다.</span></div>'; return; }
  var h = '<div class="nt-hd"><span class="no">번호</span><span class="dt">등록일</span><span class="tt">제목</span><span class="wr">작성자</span><span class="rc">읽음</span></div>';
  HN_NT.forEach(function(n, i){
    var seq = Number(n.noticeSeq), op = (seq === HN_NT_OPEN);
    h += '<div class="nt-i'+(n.readYn !== 'Y' ? ' unread' : '')+(op ? ' open' : '')+'" data-seq="'+seq+'">'
      + '<div class="nt-h" title="누르면 본문을 펼칩니다 — 펼치면 읽음으로 남습니다(직원 공지 화면과 같은 기록)"><span class="no">'+(HN_NT.length - i)+'</span><span class="dt">'+esc(n.regDttm||'')+'</span>'
      + '<span class="tt">'+(n.readYn !== 'Y' ? '<span class="new">NEW</span>' : '')+(n.pinYn === 'Y' ? '<span class="pin" title="고정 공지">📌</span>' : '')+esc(n.title)+'</span>'
      + '<span class="wr">✍ '+esc(n.regNm || n.regUser || '')+'</span>'
      + '<span class="rc" title="'+esc(n.readNames || '')+'">읽음 '+(Number(n.readCnt)||0)+'</span></div>'
      + '<div class="nt-b" id="hnNtB'+seq+'">'+(op && n._body != null ? hnNtBodyHtml(n) : '<span style="color:#8794a1">불러오는 중…</span>')+'</div></div>';
  });
  document.getElementById('hnNtBody').innerHTML = h;
}
function hnNtBodyHtml(n){
  return '<div class="tx">'+esc(n._body)+'</div>'
    + '<div class="mt">'+(n._upd ? '<span>고침 '+esc(n._upd)+'</span>' : '')+'<span class="sp"></span>'
    + '<button type="button" class="btn" data-nt="go" title="직원 공지 화면에서 이 공지를 엽니다 — 읽은 사람·수정">직원 공지 화면에서 열기 →</button></div>';
}
function hnNtToggle(seq){
  var n = HN_NT.filter(function(x){ return Number(x.noticeSeq) === seq; })[0]; if(!n) return;
  if(HN_NT_OPEN === seq){ HN_NT_OPEN = 0; hnNtPaint(); return; }
  HN_NT_OPEN = seq; hnNtPaint();
  if(n._body != null) return;
  postJson('/emp/noticeGet.do', { noticeSeq: seq })
    .then(function(j){
      var box = document.getElementById('hnNtB'+seq);
      if(!j || j.result !== 'OK' || !j.notice){ if(box) box.innerHTML = '<span style="color:#b23b3b">'+esc((j && j.msg) || '공지를 읽지 못했습니다.')+'</span>'; return; }
      n._body = j.notice.content || ''; n._upd = j.notice.updDttm || '';
      var wasUnread = (n.readYn !== 'Y');
      if(wasUnread){ n.readYn = 'Y'; n.readCnt = (Number(n.readCnt)||0) + 1; }
      if(HN_NT_OPEN === seq) hnNtPaint();
      /* 읽음이 바뀌었으면 셸의 배지(직원 공지 · 직원 소통)도 새로 */
      if(wasUnread){ try { if(window.parent && window.parent !== window && typeof window.parent.konetEmpBadge === 'function') window.parent.konetEmpBadge(); } catch(e){} }
    })
    .catch(function(){ var box = document.getElementById('hnNtB'+seq); if(box) box.innerHTML = '<span style="color:#b23b3b">공지를 읽지 못했습니다.</span>'; });
}
function hnGoNt(seq){
  if(seq) hnOpenScreen('empNotice', function(w){ return typeof w.open_ === 'function' && w.LIST; }, function(w){ w.open_(Number(seq)); });
  else hnOpenScreen('empNotice', function(){ return true; }, function(){});
}
document.getElementById('hnNtBody').addEventListener('click', function(e){
  var it = e.target.closest ? e.target.closest('.nt-i[data-seq]') : null; if(!it) return;
  var seq = Number(it.getAttribute('data-seq'));
  if(e.target.closest('[data-nt="go"]')){ hnGoNt(seq); return; }
  if(e.target.closest('.nt-h')) hnNtToggle(seq);
});
document.getElementById('hnGoNt').addEventListener('click', function(){ hnGoNt(0); });

/* ── 🏬 창고별 재고 (2026-12-21) ── 창고별 재고현황과 같은 자료(/prod/whStockList.do — 품목×창고 줄 + 창고 목록). 품목으로 묶어 창고마다 한 칸 */
var HN_WS = { wh:[], grp:[] }, HN_WS_SEL = '', HN_WS_MV = {}, HN_WS_HQ = {};
/* 본사 적정재고 (2026-12-21 사용자 「본사 적정재고 추가하고 본사 적정재고 부족 체크 검색하게」) — 창고별 재고현황의 「본사 적정」과 같은 자료(/prod/safeHqMap.do, {품목코드: 수량}) */
var HN_WS_SAFE = {};   /* 전체 적정(상품코드) — 창고 기록 없는 품목의 합계적정용 (safeHqMap 응답 safe, 2026-12-21) */
function hnWsHqLoad(){ return post('/prod/safeHqMap.do', '').then(function(j){ HN_WS_HQ = (j && j.ok === 'Y' && j.data) || {}; HN_WS_SAFE = (j && j.ok === 'Y' && j.safe) || {}; }).catch(function(){ HN_WS_HQ = {}; HN_WS_SAFE = {}; }); }
function hnWsHqSafe(cd){ return Math.round(Number(HN_WS_HQ[cd]) || 0); }
/* 본사 입고예정 (2026-12-21 사용자 「본사 적정재고 부족도 입고예정 반영」) — 창고별 재고현황과 같은 규칙 : 발주 입고 창고가 본사 창고이거나 정하지 않은(기본창고) 미입고 수량 */
var HN_WS_PEND = {};
function hnWsPendLoad(){
  return post('/mangr/poRemainByProdWh.do', '').then(function(j){
    var m = {}; if(!(j && j.ok === 'Y')) throw new Error('wh');
    (j.data || []).forEach(function(x){ if(x.prodCd == null) return; var k = String(x.prodCd), w = String(x.whCd == null ? '' : x.whCd); (m[k] || (m[k] = {}))[w] = (m[k][w] || 0) + (Number(x.remainQty) || 0); });
    HN_WS_PEND = { byWh:m };
  }).catch(function(){
    return post('/mangr/poRemainByProd.do', '').then(function(j){ var m = {}; ((j && j.data) || []).forEach(function(x){ if(x.prodCd != null) m[String(x.prodCd)] = { '':Number(x.remainQty) || 0 }; }); HN_WS_PEND = { byWh:m }; }).catch(function(){ HN_WS_PEND = {}; });
  });
}
function hnWsPend(cd){
  var m = (HN_WS_PEND.byWh || {})[cd]; if(!m) return 0;
  var hqs = HN_WS.hqs || {}, defHq = (HN_WS.wh || []).some(function(w){ return w.defaultYn === 'Y' && w.hqYn === 'Y'; }) || !(HN_WS.wh || []).some(function(w){ return w.defaultYn === 'Y'; });
  return Object.keys(m).reduce(function(a, w){ return a + ((w === '' ? defHq : !!hqs[w]) ? m[w] : 0); }, 0);
}
/* 전체 입고예정 = 그 품목 미입고 전부(창고 무관) — 합계적정 부족은 창고별 재고현황 「전체 미달」과 같게 「합계재고 + 입고예정」과 견준다 (2026-12-21) */
function hnWsPendAll(cd){ var m = (HN_WS_PEND.byWh || {})[cd]; return m ? Object.keys(m).reduce(function(a, w){ return a + m[w]; }, 0) : 0; }
function hnWsTotLack(g){ var p = g.tot + hnWsPendAll(g.cd); return g.safe > 0 && p < g.safe ? g.safe - p : 0; }   /* 전체 적정재고 부족 (2026-12-21 「전체 적정재고 부족 추가」) */
function hnWsLack(g){ var s = hnWsHqSafe(g.cd), have = g.hq + hnWsPend(g.cd); return s > 0 && have < s ? s - have : 0; }
/* 최근 이동 (2026-12-21 사용자 「창고이동처럼 최근 이동 내용도 보여줘 · 최근 이동일자하고」) — 품목마다 가장 최근 창고 이동 한 건 + 건수. 창고 관리 ▸ 창고 이동과 같은 자료(/prod/stockMoveList.do, 기간 없이 전부 — 이동은 드물다) */
function hnWsMvLoad(){
  return post('/prod/stockMoveList.do', '').then(function(j){
    var m = {};
    ((j && j.data) || []).forEach(function(x){ var k = String(x.prodCd || ''); if(!k) return; var a = m[k] || (m[k] = { list:[] }); a.list.push(x); });
    Object.keys(m).forEach(function(k){ m[k].list.sort(function(a, b){ var p = String(a.trxDt||'')+String(a.regDttm||''), q = String(b.trxDt||'')+String(b.regDttm||''); return p < q ? 1 : (p > q ? -1 : 0); }); });
    HN_WS_MV = m;
  }).catch(function(){ HN_WS_MV = {}; });
}
function hnWsLoad(){
  return Promise.all([ post('/prod/whStockList.do', 'findData=&asOfDt='), hnWsMvLoad(), hnWsHqLoad(), hnWsPendLoad() ])
    .then(function(rs){ var j = rs[0];
      var wh = (j && j.wh) || [], m = {};
      ((j && j.data) || []).forEach(function(r){ var k = String(r.prodCd || ''); if(!k) return;
        var g = m[k] || (m[k] = { cd:k, nm:r.prodNm || '', q:{}, tot:0, hq:0, safe:0 });
        g.safe = Math.max(g.safe, Math.round(Number(r.safeStock) || 0));   /* 합계적정 = 상품코드의 적정재고(창고별 재고현황 「전체 적정」과 같은 값) */
        var q = Number(r.curQty) || 0; g.q[r.whCd] = (g.q[r.whCd] || 0) + q; g.tot += q; });
      var hqs = {}; wh.forEach(function(w){ if(w.hqYn === 'Y') hqs[w.whCd] = 1; });
      Object.keys(m).forEach(function(k){ var g = m[k]; Object.keys(g.q).forEach(function(c){ if(hqs[c]) g.hq += g.q[c]; }); });
      HN_WS = { wh:wh, hqs:hqs, grp:Object.keys(m).sort().map(function(k){ return m[k]; }) };
      hnWsPaint();
    })
    .catch(function(e){ HN_WS = { wh:[], grp:[] }; document.getElementById('hnTabWsN').textContent = '!'; document.getElementById('hnWsBody').innerHTML = '<div class="hn-e" style="color:#b23b3b">창고별 재고를 못 불러왔습니다 — '+esc(e.message)+'</div>'; });
}
function hnWsPaint(){
  var q = String(document.getElementById('hnWsQ').value || '').trim().toLowerCase(), z = document.getElementById('hnWsZero').checked, mu = document.getElementById('hnWsMulti').checked, mo = document.getElementById('hnWsMvOnly').checked, lk = document.getElementById('hnWsHqLack').checked, tl = document.getElementById('hnWsTotLack').checked;
  var wh = HN_WS.wh, hqs = HN_WS.hqs || {};
  var list = HN_WS.grp.filter(function(g){
    if(z && !Object.keys(g.q).some(function(c){ return g.q[c] !== 0; })) return false;
    if(mu && !Object.keys(g.q).some(function(c){ return !hqs[c] && g.q[c] !== 0; })) return false;
    if(mo && !HN_WS_MV[g.cd]) return false;
    if(lk && !hnWsLack(g)) return false;
    if(tl && !hnWsTotLack(g)) return false;
    return !q || (g.cd+' '+g.nm).toLowerCase().indexOf(q) >= 0; });
  var tlN = HN_WS.grp.filter(function(g){ return hnWsTotLack(g) > 0; }).length; document.getElementById('hnWsTotLackN').textContent = tlN ? '('+tlN+')' : '';
  var lackN = HN_WS.grp.filter(function(g){ return hnWsLack(g) > 0; }).length; document.getElementById('hnWsLackN').textContent = lackN ? '('+lackN+')' : '';
  document.getElementById('hnTabWsN').textContent = String(HN_WS.grp.filter(function(g){ return Object.keys(g.q).some(function(c){ return g.q[c] !== 0; }); }).length);
  if(!list.length){ document.getElementById('hnWsBody').innerHTML = '<div class="hn-e">'+(q ? '찾는 품목이 없습니다.' : '보일 품목이 없습니다.')+'</div>'; return; }
  var tot = {}, tt = 0, th = 0, cell = function(v, cls){ v = Number(v) || 0; return '<td class="'+cls+(v === 0 ? ' z' : (v < 0 ? ' neg' : ''))+'">'+(v === 0 ? '-' : num(v))+'</td>'; };
  var whNm = function(cd){ var w = wh.filter(function(x){ return x.whCd === cd; })[0]; return w ? (w.whNm || cd) : (cd || '-'); };
  var mvTd = function(cd){ var a = HN_WS_MV[cd]; if(!a) return '<td class="md" style="color:#c5ced6">-</td><td class="mv"></td>';
    var x = a.list[0], d = String(x.trxDt || '');
    var tip = a.list.slice(0, 8).map(function(y){ var e = String(y.trxDt||''); return e.slice(0,4)+'-'+e.slice(4,6)+'-'+e.slice(6,8)+' '+whNm(y.fromWh)+' → '+whNm(y.toWh)+' '+num(y.qty); }).join('\n')+(a.list.length > 8 ? '\n외 '+(a.list.length-8)+'건' : '');
    return '<td class="md">'+esc(ymdw(d))+'</td><td class="mv" title="'+esc(tip)+'">'+esc(whNm(x.fromWh))+' → <b>'+esc(whNm(x.toWh))+'</b> '+num(x.qty)+(a.list.length > 1 ? '<span class="more">외 '+(a.list.length-1)+'건</span>' : '')+'</td>'; };
  var h = '<table class="ws"><thead><tr><th style="width:120px">품목코드</th><th>품목명</th><th style="width:130px">최근 이동일자</th><th style="width:240px" title="가장 최근 창고 이동 — 마우스를 올리면 이동 내역">최근 이동</th>'
    + wh.map(function(w){ return '<th'+(w.hqYn === 'Y' ? ' class="hq"' : '')+' title="'+esc((w.siteNm || '')+' '+(w.whNm || w.whCd))+'">'+esc(w.whNm || w.whCd)+'</th>'; }).join('')
    + '<th class="tot" style="width:90px">합계재고</th><th class="tot" style="width:110px" title="상품코드의 적정재고 · 빨간 ▼ = 합계재고가 모자란 수량">합계적정</th><th class="hq" style="width:110px" title="본사 창고('+esc(wh.filter(function(w){ return w.hqYn === 'Y'; }).map(function(w){ return w.whNm || w.whCd; }).join('·'))+') 합">본사재고</th><th class="hs" style="width:130px" title="본사 적정재고(창고별 재고현황에서 넣는 값) · 빨간 ▼ = 본사재고가 모자란 수량">본사적정</th></tr></thead><tbody>';
  list.forEach(function(g){
    h += '<tr data-cd="'+esc(g.cd)+'"'+(HN_WS_SEL === g.cd ? ' class="sel"' : '')+'><td class="cd">'+esc(g.cd)+'</td><td class="nm">'+esc(g.nm)+'</td>'+mvTd(g.cd)
      + wh.map(function(w){ var v = g.q[w.whCd] || 0; tot[w.whCd] = (tot[w.whCd] || 0) + v; return cell(v, 'q'); }).join('')
      + '<td class="tot'+(g.tot < 0 ? ' neg' : '')+'">'+num(g.tot)+'</td>'+'<td class="tot" style="font-weight:600">'+(g.safe ? num(g.safe) : '<span style="color:#c5ced6">-</span>')+(hnWsTotLack(g) > 0 ? '<span class="lk" style="display:inline-block;margin-left:6px;padding:0 5px;border-radius:6px;background:#fdecec;color:#c0392b;font-size:12px;font-weight:800" title="합계재고 '+num(g.tot)+(hnWsPendAll(g.cd) ? ' + 입고예정 '+num(hnWsPendAll(g.cd)) : '')+' / 합계적정 '+num(g.safe)+'">▼'+num(hnWsTotLack(g))+'</span>' : '')+'</td><td class="hqv'+(g.hq < 0 ? ' neg' : '')+'">'+num(g.hq)+(function(){ var p = hnWsPend(g.cd); return p ? ' <span style="color:#137a6c;font-size:12.5px;font-weight:700" title="본사로 들어올 입고예정(미입고 발주)">+'+num(p)+'</span>' : ''; })()+'</td>'
      + (function(){ var sf = hnWsHqSafe(g.cd), lkq = hnWsLack(g); return '<td class="hs">'+(sf ? num(sf) : '<span style="color:#c5ced6">-</span>')+(lkq ? '<span class="lk" title="본사재고 '+num(g.hq)+(hnWsPend(g.cd) ? ' + 입고예정 '+num(hnWsPend(g.cd)) : '')+' / 본사적정 '+num(sf)+'">▼'+num(lkq)+'</span>' : '')+'</td>'; })()+'</tr>';
    tt += g.tot; th += g.hq;
  });
  h += '</tbody><tfoot><tr><td colspan="4">합계 ('+list.length+'품목)</td>'+wh.map(function(w){ return '<td style="text-align:right">'+num(tot[w.whCd] || 0)+'</td>'; }).join('')
    + '<td style="text-align:right">'+num(tt)+'</td><td></td><td style="text-align:right;color:#1b4f86">'+num(th)+'</td><td></td></tr></tfoot></table>';
  document.getElementById('hnWsBody').innerHTML = h;
}
function hnGoWs(){ hnOpenScreen('whStock', function(){ return true; }, function(){}); }
document.getElementById('hnWsQ').addEventListener('input', hnWsPaint);
document.getElementById('hnWsZero').addEventListener('change', hnWsPaint);
document.getElementById('hnWsMulti').addEventListener('change', hnWsPaint);
document.getElementById('hnWsMvOnly').addEventListener('change', hnWsPaint);
document.getElementById('hnWsHqLack').addEventListener('change', hnWsPaint);
document.getElementById('hnWsTotLack').addEventListener('change', hnWsPaint);
document.getElementById('hnGoWs').addEventListener('click', hnGoWs);
document.getElementById('hnWsBody').addEventListener('click', function(e){ var tr = e.target.closest ? e.target.closest('tr[data-cd]') : null; if(!tr) return; var cd = tr.getAttribute('data-cd'); HN_WS_SEL = (HN_WS_SEL === cd) ? '' : cd;
  [].forEach.call(document.querySelectorAll('#hnWsBody tr[data-cd]'), function(x){ x.classList.toggle('sel', x.getAttribute('data-cd') === HN_WS_SEL); }); });

/* ── 입고예정 품목에 마우스 → 창고별 재고 (2026-12-21 사용자 「입고예정에 마우스 대면 개별 창고는 있는 곳만 · 우측 합계재고부터 본사적정까지」) ──
   자료 = 창고별재고 탭이 받아 둔 것(HN_WS · 본사적정 · 입고예정) 그대로 — 따로 묻지 않는다 */
/* 한 품목의 미입고 발주 줄 — 말풍선을 처음 띄울 때 한 번 받아 둔다 (/mangr/poRemainLines.do) */
var HN_PO_LINES = {};
function hnPoLinesLoad(cd, done){ if(HN_PO_LINES[cd]) return; HN_PO_LINES[cd] = null;
  post('/mangr/poRemainLines.do', 'prodCd='+encodeURIComponent(cd)).then(function(j){ HN_PO_LINES[cd] = (j && j.ok === 'Y' && j.data) || []; done && done(); }).catch(function(){ HN_PO_LINES[cd] = []; done && done(); }); }
function hnStkTipHtml(cd, nmFb, me){
  var g = (HN_WS.grp || []).filter(function(x){ return x.cd === cd; })[0];
  if(!HN_WS.wh || !HN_WS.wh.length) return '<span class="dim">재고를 불러오는 중…</span>';
  var none = !g;   /* 창고 재고 기록이 없는 품목도 같은 꼴로 (2026-12-21 「없는 경우도 표시」) */
  if(none) g = { cd:cd, nm:nmFb || '', q:{}, tot:0, hq:0, safe:Math.round(Number(HN_WS_SAFE[cd]) || 0) };
  /* ★표로 다시 짰다 (2026-12-21 「이 내용도 혼동됨」) — 종전엔 「41 +61」처럼 재고 옆에 입고예정을 붙여 같은 +61 이 세 줄에 되풀이되고,
       「다른 발주」는 뒤 날짜 발주까지 섞여 목록의 「미입고」 칸(앞선 날짜만)과 숫자가 달랐다.
       ⇒ 칸 = 지금 재고 | 입고예정 | 입고 후, 적정 줄은 「입고 후」 기준 부족 ▼. 아래 입고예정 나눔 = 이 발주 · 미입고(앞선 날짜 — 목록 칸과 같은 수) · 이후 발주 */
  var pw = {}, pm = (HN_WS_PEND.byWh || {})[cd] || {}, defW = ((HN_WS.wh || []).filter(function(w){ return w.defaultYn === 'Y'; })[0] || HN_WS.wh[0] || {}).whCd;
  /* ★입고예정 = 이 발주 + 앞선 날짜 발주만 (2026-12-21 「입고예정에 일자 이후는 합치지 말게」) — 뒤 날짜 발주는 아래 나눔에 따로만 보인다.
       발주 줄(HN_PO_LINES)을 아직 못 받았으면 종전대로 전부 */
  var L = HN_PO_LINES[cd], key = me && me.po, d0 = key ? key.split('-')[0] : '', n0o = key ? key.split('-')[1] : '', mineL = null, prev = [], next = [];
  (L || []).forEach(function(x){ var k = String(x.poDt||'')+'-'+String(x.poNo||''); if(k === key){ mineL = x; return; }
    var yd = String(x.poDt||''), yn = String(x.poNo||''); (yd < d0 || (yd === d0 && yn < n0o) ? prev : next).push(x); });
  var cut = !!(L && key);
  if(cut){ pm = {}; prev.concat(mineL ? [mineL] : []).forEach(function(x){ var w = String(x.whCd || ''); pm[w] = (pm[w] || 0) + (Number(x.remainQty) || 0); }); }
  Object.keys(pm).forEach(function(w){ var k = (w === '' ? defW : w); pw[k] = (pw[k] || 0) + pm[w]; });
  var hqsM = HN_WS.hqs || {}, defHqY = (HN_WS.wh || []).some(function(w){ return w.defaultYn === 'Y' && w.hqYn === 'Y'; }) || !(HN_WS.wh || []).some(function(w){ return w.defaultYn === 'Y'; });
  function n0(v){ return v ? num(v) : '<span class="dim">-</span>'; }
  function row(cls, nm, now, p){ return '<tr'+(cls ? ' class="'+cls+'"' : '')+'><td>'+nm+'</td><td class="v"'+(now < 0 ? ' style="color:#c0392b"' : '')+'>'+(now ? num(now) : '<span class="dim">0</span>')+'</td>'
      + '<td class="v pd">'+(p ? '+'+num(p) : '')+'</td><td class="v">'+num(now + (p || 0))+'</td></tr>'; }
  var rows = HN_WS.wh.filter(function(w){ return (g.q[w.whCd] || 0) !== 0 || pw[w.whCd]; }).map(function(w){ return row('', esc(w.whNm || w.whCd), g.q[w.whCd] || 0, pw[w.whCd] || 0); }).join('');
  var hs = hnWsHqSafe(g.cd), hp, ap, tl, hl;
  if(cut){ ap = Object.keys(pm).reduce(function(a, w){ return a + pm[w]; }, 0);
    hp = Object.keys(pm).reduce(function(a, w){ return a + ((w === '' ? defHqY : !!hqsM[w]) ? pm[w] : 0); }, 0);
    tl = g.safe > 0 ? Math.max(0, g.safe - (g.tot + ap)) : 0; hl = hs > 0 ? Math.max(0, hs - (g.hq + hp)) : 0; }
  else { tl = hnWsTotLack(g); hl = hnWsLack(g); hp = hnWsPend(g.cd); ap = hnWsPendAll(g.cd); }
  function safeRow(cls, nm, sv, lack){ return '<tr class="'+cls+'"><td>'+nm+'</td><td class="v">'+n0(sv)+'</td><td></td><td class="v">'+(sv ? (lack ? '<span class="lk" style="margin:0">▼'+num(lack)+' 부족</span>' : '<span style="color:#137a6c;font-size:12px">충분</span>') : '')+'</td></tr>'; }
  var h = '<div class="h">'+esc(g.cd)+' '+esc(g.nm)+'</div>'+hnPhHtml(g.cd)+'<table>'
    + '<tr class="tiph"><td></td><td class="v">지금 재고</td><td class="v">입고예정</td><td class="v">입고 후</td></tr>'
    + (rows || '<tr><td colspan="4" class="dim">'+(none ? '창고 재고 기록 없음(아직 입고 전)' : '창고에 재고 없음')+'</td></tr>')
    + row('sp k1', '<b>합계재고</b>', g.tot, ap) + safeRow('k1', '합계적정', g.safe, tl)
    + row('k3', '<b>본사재고</b>', g.hq, hp) + safeRow('k4', '본사적정', hs, hl) + '</table>';
  if(!ap) return h;
  /* 입고예정 나눔 — 이 발주(수량 칸 남은 수량) · 미입고(앞선 날짜 = 목록 「미입고」 칸). 뒤 날짜 발주는 입고예정에 안 넣고 따로 */
  var mine = mineL ? (Number(mineL.remainQty) || 0) : Math.max(0, Math.min(ap, Number(me && me.lf) || 0));
  function sum(A){ return A.reduce(function(t, x){ return t + (Number(x.remainQty) || 0); }, 0); }
  /* 「마감 필요」 (2026-12-21 「이것은 왜 마감 필요가 아닌지」) — 종전엔 일부만 들어온 줄만 붙였다. 하나도 안 들어왔어도 **입고 예정일이 지났거나 예정일을 안 적었으면** 붙인다 */
  var td = (function(){ var t = new Date(); return t.getFullYear()+('0'+(t.getMonth()+1)).slice(-2)+('0'+t.getDate()).slice(-2); })(),
      d30 = (function(){ var t = new Date(); t.setDate(t.getDate()-30); return t.getFullYear()+('0'+(t.getMonth()+1)).slice(-2)+('0'+t.getDate()).slice(-2); })();
  function line(x){ var d = String(x.poDt||''), part = Number(x.inQty) > 0, due = String(x.dueDt||''), late = due ? due < td : true;   /* 예정일을 안 적은 앞선 발주 = 언제 올지 모르는 발주 → 마감 확인 대상 */
    var why = part ? '일부만 들어온 발주' : (due ? '입고 예정일('+due.slice(0,4)+'-'+due.slice(4,6)+'-'+due.slice(6,8)+')이 지났는데 하나도 안 들어온 발주' : '입고 예정일을 적지 않은 채 하나도 안 들어온 발주');
    return '<div style="font-size:12.5px;margin:1px 0 0 12px">'+esc(d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8))+' '+esc(x.poNo||'')+' 잔량 <b>'+num(x.remainQty)+'</b>'
      + (part ? ' <span class="dim">('+num(x.qty)+' 중 '+num(x.inQty)+' 입고)</span>' : ' <span class="dim">(미입고'+(due ? ' · 예정 '+due.slice(0,4)+'-'+due.slice(4,6)+'-'+due.slice(6,8) : '')+')</span>')
      + ((part || late) ? ' <span class="lk" title="'+esc(why)+' — 더 들어올 일이 없으면 발주서 관리에서 그 줄을 마감하세요">마감 필요</span>' : '')+'</div>'; }
  h += '<div style="margin-top:7px;padding-top:5px;border-top:1px dashed #c9d3dc;font-size:12.5px"><b>입고예정 '+num(ap)+'</b> 나눔</div>'
     + '<div style="font-size:12.5px;margin-left:6px">· 이 발주 <b>'+num(mine)+'</b>'+(me && me.wh ? ' <span class="dim">('+esc(me.wh)+')</span>' : '')+'</div>';
  if(!L){ if(ap > mine) h += '<div class="dim" style="font-size:12px;margin-left:6px">· 다른 발주 '+num(ap - mine)+' (불러오는 중…)</div>'; return h; }
  if(prev.length) h += '<div style="font-size:12.5px;margin-left:6px">· 미입고 <b style="color:#b45309">'+num(sum(prev))+'</b> <span class="dim">— 이 발주보다 앞선 날짜</span></div>' + prev.map(line).join('');
  /* 뒤 날짜 발주는 말풍선에 안 보인다 (2026-12-21 「여기에서 미래 것은 제거」) — 수량 칸 아래 「↪ 2027-01-04 예정 80」이 그 몫 */
  return h;
}
(function(){
  var box = document.getElementById('hnPoBody'), tip = null, cur = null;
  function show(el){ if(!tip){ tip = document.createElement('div'); tip.id = 'hnStkTip'; document.body.appendChild(tip); }
    var nmEl = el.querySelector('.nm'), nmTx = nmEl ? String(nmEl.textContent || '').replace(el.getAttribute('data-cd') || '', '').trim() : '';
    var meInfo = { lf:el.getAttribute('data-lf'), wh:el.getAttribute('data-wh'), po:el.getAttribute('data-po') }, ccd = el.getAttribute('data-cd');
    tip.innerHTML = hnStkTipHtml(ccd, nmTx, meInfo);
    if(HN_PO_LINES[ccd] === undefined) hnPoLinesLoad(ccd, function(){ if(cur === el) show(el); }); tip.style.display = 'block';
    var rc = (el.querySelector('.nm .cd') || el.querySelector('.nm') || el).getBoundingClientRect(), w = tip.offsetWidth, h = tip.offsetHeight;   /* 품목코드 칸 아래에 붙인다 (2026-12-21 「명칭은 제외하고 품목코드에 마우스 대면」) */
    var x = Math.min(rc.left, window.innerWidth - w - 8), y = rc.bottom + 4;   /* 품명 칸 가운데 아래 (2026-12-21 「표시 두 개 합쳐서 가운데로」) */ if(y + h > window.innerHeight - 6) y = Math.max(6, rc.top - h - 4);
    tip.style.left = Math.max(6, x)+'px'; tip.style.top = y+'px'; }
  box.addEventListener('mouseover', function(e){ var it = (e.target.closest && e.target.closest('.nm .cd')) ? e.target.closest('.it[data-cd]') : null;   /* 품목코드 위에서만 — 품명에 대면 안 뜬다 */ if(it === cur) return; cur = it; if(it) show(it); else if(tip) tip.style.display = 'none'; });
  box.addEventListener('mouseleave', function(){ cur = null; if(tip) tip.style.display = 'none'; });
  box.addEventListener('scroll', function(){ cur = null; if(tip) tip.style.display = 'none'; });
})();

/* ── 탭 ── */
var HN_TAB_KEY = 'konetHnTab';
function hnTab(k){
  var ok = false;
  [].forEach.call(document.querySelectorAll('#hnTabs .hn-tab'), function(b){ var on = (b.getAttribute('data-tab') === k); b.classList.toggle('on', on); if(on) ok = true; });
  if(!ok) return hnTab('po');
  [].forEach.call(document.querySelectorAll('#hnCards .hn-card[data-tab]'), function(c){ c.classList.toggle('on', c.getAttribute('data-tab') === k); });
  try { localStorage.setItem(HN_TAB_KEY, k); } catch(e){}
}
document.getElementById('hnTabs').addEventListener('click', function(e){ var b = e.target.closest ? e.target.closest('.hn-tab') : null; if(b) hnTab(b.getAttribute('data-tab')); });
window.hnTab = hnTab;

/* ── 전체 ── 칸이 늘면 여기 한 줄씩 */
var LOADERS = [ hnPoLoad, hnNtLoad, hnWsLoad, hnPoAllLoad, hnPhLoad, function(){ if(window.ppvLoad) ppvLoad(); } ];   /* 끝 = 품목코드 앞 작은 사진(prod-photo-view.js) — 늦게 와도 data-ppc 칸에 끼워 넣는다 */
function hnLoadAll(){
  /* 다시 읽을 때 회사 설정도 새로 — 다른 직원·회사 정보 수정에서 깜박임 기준을 바꿨을 수 있다 */
  try { if(window.konetSetReload) window.konetSetReload(); } catch(e){} hnBlinkSync();
  LOADERS.forEach(function(f){ try { f(); } catch(e){} });
}
hnPoPrefLoad();
hnTab('po');   /* 열 때는 늘 입고예정 (2026-12-21 사용자 「기본 선택은 입고예정」 — 종전엔 마지막에 본 탭을 기억해 창고이동으로 열리기도 했다) */
hnLoadAll();
/* 셸이 이 화면을 다시 보여 줄 때(메뉴를 다시 눌렀을 때) 새로 읽는다 — 그 사이 발주서·매입을 고쳤을 수 있다. 3초 안에 또 오면 건너뛴다 */
var _shownAt = Date.now();
window.konetShown = function(){ if(Date.now() - _shownAt < 3000) return; _shownAt = Date.now(); hnLoadAll(); };
</script>
</body>
</html>
