<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-message.js"></script>
<%-- 날짜 칸 숫자 8자리 이어 치기 (2026-12-08) — 우리 달력(ui-datenav.js)을 안 싣는 화면이라 이 파일이 맡는다 --%>
<script type="text/javascript" src="${pageContext.request.contextPath}/asset/js/ui-date8.js?v=20261208"></script>
<%-- 휴대폰에서 카톡 카드의 [건 보기]로 들어왔을 때 980px 축소 화면이 아니라 폰 너비로 — 아래 @media(max-width:900px) 쌓기 배치가 먹는다. 셸 안(iframe)에는 영향 없다 --%>
<meta name="viewport" content="width=device-width, initial-scale=1">
<%-- 카톡 공유(2026-12-03) — 발주서(poReg.jsp)와 같은 Kakao JavaScript SDK. async 라 화면을 막지 않고, 못 받아 와도 [카톡 공유]는 «내용 복사» 로 된다 --%>
<script async src="https://t1.kakaocdn.net/kakao_js_sdk/2.7.4/kakao.min.js" crossorigin="anonymous"></script>
<%--
  카톡 업무 대장 (2026-12-03 사용자 「카톡으로 오가는 문의·주문·문제 내용을 효과적으로 관리」 → 시연 뒤 「본 화면으로 만들어줘요」)
    주소 = /talk/board.do (셸 메뉴 「카톡 업무 ▸ 카톡 업무 대장」 — 견적서 묶음 바로 위, panel-talkBoard). 표 = docs/sql/20261203_talk.sql.
    · 카톡 일반 대화방은 프로그램이 직접 읽을 공식 방법이 없다 → 「대화 내용 내보내기」 파일을 이 화면이 읽어 서버에 250줄씩 보낸다.
      같은 파일을 다시 올려도 이미 있는 메시지는 서버가 건너뛴다(방+일시+보낸이+내용+같은 분 안 순번).
    · 읽는 꼴 : PC(날짜 줄 + [이름] [오전 8:12] 내용) · 안드로이드(2026년 12월 1일 오전 8:12, 이름 : 내용) · 아이폰(2026. 12. 1. 오전 8:12, 이름 : 내용) · 맥 CSV.
      모바일 파일은 올린 사람 본인이 「회원님」으로 적힌다 → 그런 파일을 올렸을 때만 「내 카톡 이름」 칸(tkMeBox)이 나와 그 이름으로 바꿔 넣는다(안 바꾸면 PC 에서 올린 것과 중복된다).
    · 왼쪽 = 대화(「주문·문의·문제 후보」는 낱말로 표시만 한다) · 오른쪽 = 업무 건(접수 → 처리중 → 완료). 건으로 올리는 것은 사람이 정한다.
      접수·처리중 건은 기간과 상관없이 늘 보인다. 메뉴 배지 = 접수 + 처리중 건수(/emp/badge.do 의 talkR · talkP).
    · 거래처는 대화 내용에서 거래처 마스터 이름을 찾아 짐작해 넣는다(틀리면 고친다). 사진·전표 연결은 다음 단계.
    · 취소 (2026-12-03 사용자 「우측으로 한 건 취소 기능 및 붙여넣기 하는 것 취소 기능도」) :
        건 목록 줄의 [취소]·건 상세의 [건 등록 취소] = 건만 없애고 대화는 건 미등록으로 · 왼쪽 [건에서 빼기] = 고른 메시지만 건에서 뺌
        [↩ 방금 넣은 n건 취소] = 방금 올리기·붙여넣기로 «새로 들어간 것만» 지움(서버가 돌려준 번호 구간 + 내가 그 방에 넣은 것) — 화면을 새로 열면 사라진다
        [🗑 메시지 지우기] = 고른 메시지를 지움(나중에라도 잘못 넣은 것을 뺄 수 있게).
    · 사진 첨부 (2026-12-03 사용자 「사진 첨부 기능도 추가해주고」) — 건 상세의 「사진」 줄. 표 = docs/sql/20261203_talk_photo.sql (없으면 안내만 뜨고 나머지는 그대로).
        카톡 내보내기 파일에는 사진이 안 들어 있다 → [📷 사진 추가]·끌어다 놓기·Ctrl+V(카톡에서 사진 「복사」 → 붙여넣기)로 건에 따로 붙인다.
        화면이 긴 변 1600 JPEG 로 줄여 한 장씩 보낸다(운영 nginx 본문 1MB 한도 — 사진함과 같은 방식). 한 건 30장까지.
        사진만 바뀌면 사진 줄만 다시 그린다(renderPhotos) — 고치던 제목·메모가 안 날아가게.
    · 카톡 공유 (같은 날 「카톡 공유해서 할 수 있나요」 — 발주서 [카톡 공유] 단추처럼) — 건 상세의 [💬 카톡 공유].
        글 카드(구분 #번호 · 제목 · 거래처 · 상태 · 담당 · 메모) + [건 보기] = /talk/board.do?c=건번호 (로그인한 직원만 열린다 — 공개 화면이 아니다. 사진은 그 화면에서 본다).
        Kakao 열쇠가 없거나 SDK 를 못 받으면 같은 글 + 주소를 «복사» 한다(카톡 대화창에 붙여넣기).
    · 검색 (2026-12-03 사용자 「대화자 및 내용 검색 기능」) — 왼쪽 「🔍 검색」 줄 : 대화자(올려 둔 대화 전체의 보낸이 + 건수) · 내용(띄어 쓰면 «모두» 들어간 것) · 「전체 기간」.
        셋 다 서버가 거른다(/talk/list.do 의 who · kw · all). 「전체 기간」은 검색어가 있을 때만 먹고, 오른쪽 건 목록은 기간 그대로다.
    · 붙여넣기 칸 (같은 날 「카피할 때 이미지도 되게」 · 「복사 영역 확대 기능, 복원 기능」) — [⤢ 크게]·[⤡ 원래대로] 로 칸 크기를 바꾼다.
        사진을 붙여넣었는데 건이 안 열려 있으면(또는 붙여넣기 칸 안에서 붙였으면) 「담아 둔 사진」(tkPend · PENDP)에 둔다 →
        메시지를 골라 건을 만들면 그 건에 자동으로 붙고, 건을 열면 [열린 건에 붙이기]가 나온다. 화면을 새로 열면 담아 둔 것은 사라진다(서버에 안 올라간 상태).
    · 받은 파일 폴더 (2026-12-03 사용자 「본인한테 오는 카톡 내용 및 문서(파일) 저장하여 프로그램으로」 → 「PC 카톡 받은 파일 폴더 연결하는 것만 해도 생큐」 · 「주고받은 대화 내용 포함」)
        카톡 일반 대화는 프로그램이 읽어 갈 공식 길이 없다 → PC 카톡이 파일을 받아 두는 폴더를 이 화면(브라우저)이 «읽기만» 한다(tkFold — 크롬 · 엣지).
        그 폴더의 최근 파일을 보여 주고 고른 것만 가져온다 : 「대화 내보내기」 파일 = 왼쪽 대화로 · 사진 = 건 사진 · 문서(pdf · 엑셀 · 한글 …) = 건 문서.
        건 문서 = 건 상세의 「문서」 줄(dFileBox). 표 = docs/sql/20261203_talk_file.sql (없으면 안내만 뜨고 나머지는 그대로). 600KB 조각으로 나눠 올린다.
        폴더는 이 PC 의 브라우저에만 기억된다(IndexedDB) — 서버·다른 PC 와 무관. 가져온 파일 표시도 이 브라우저(localStorage)에만.
    ⚠이 파일에 mybatis 식 해시-중괄호 글자와 자바스크립트 템플릿 문자열의 달러-중괄호를 쓰지 말 것(JSP EL).
--%>
<style>
  :root{ --bd:#dbe2ea; --teal:#137a6c; --red:#c0392b; --blue:#1f6fb2; }
  *{ box-sizing:border-box; }
  html,body{ margin:0; padding:0; background:#f4f6f9; }
  .tk-wrap{ padding:12px 11px 8px; font-family:'맑은 고딕','Malgun Gothic',sans-serif; font-size:14px; color:#1f2a37; }
  .tk-head{ display:flex; align-items:center; gap:10px; flex-wrap:wrap; margin-bottom:8px; }
  .tk-head h2{ margin:0; font-size:21px; }
  .tk-head .hint{ color:#5a6b7b; font-size:12.5px; font-weight:600; }
  .card{ background:#fff; border:1px solid var(--bd); border-radius:10px; padding:10px 12px; margin-bottom:10px; }
  .row{ display:flex; gap:6px; align-items:center; flex-wrap:wrap; }
  .btn{ height:30px; border:1px solid #c7d0d9; background:#fff; border-radius:6px; padding:0 11px; cursor:pointer; font-size:13px; font-weight:700; color:#37475a; font-family:inherit; white-space:nowrap; }
  .btn:hover{ border-color:var(--teal); }
  .btn.teal{ background:var(--teal); color:#fff; border-color:var(--teal); }
  .btn.blue{ background:#2a6db0; color:#fff; border-color:#2a6db0; }
  .btn.purple{ background:#7d55b3; color:#fff; border-color:#7d55b3; }
  .btn.redf{ background:#c0392b; color:#fff; border-color:#c0392b; }
  .btn.red{ color:var(--red); border-color:#e5a29a; }
  .btn.sm{ height:25px; padding:0 8px; font-size:12px; }
  .btn.kakao{ background:#fee500; color:#191919; border-color:#f2d900; }
  a.btn{ display:inline-flex; align-items:center; text-decoration:none; }
  .btn:disabled{ opacity:.45; cursor:not-allowed; }
  input.t, select.t, textarea.t{ height:30px; border:1px solid #c7d0d9; border-radius:5px; padding:0 7px; font-size:13px; background:#fff; font-family:inherit; }
  textarea.t{ height:auto; padding:6px 7px; resize:vertical; }
  input[type=date].t{ width:134px; }
  .chk{ display:inline-flex; align-items:center; gap:4px; font-weight:700; color:#37475a; cursor:pointer; white-space:nowrap; font-size:13px; }
  .banner{ display:none; margin:0 0 10px; padding:9px 12px; border-radius:8px; font-size:13px; font-weight:700; }
  .banner.warn{ background:#fff4e5; border:1px solid #f0c27a; color:#8a5300; }
  .impmsg{ font-weight:700; color:var(--teal); font-size:13px; }
  .impmsg.bad{ color:var(--red); }
  .rooms{ color:#5a6b7b; font-size:12.5px; font-weight:600; }
  .rooms b{ color:#37475a; }
  .paste{ display:none; margin-top:8px; }
  .paste.big textarea{ height:56vh; }
  .pend{ display:none; margin-top:8px; padding:7px 9px; border:1px solid #9cc3e6; background:#f1f7fd; border-radius:8px; gap:7px; align-items:center; flex-wrap:wrap; font-size:12.5px; font-weight:700; color:#1f4f80; }
  .pend img{ width:44px; height:44px; object-fit:cover; border-radius:5px; border:1px solid var(--bd); background:#fff; }
  .pend .dc{ max-width:170px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; background:#fff; border:1px solid var(--bd); border-radius:5px; padding:3px 7px; font-weight:700; color:#37475a; }
  /* 받은 파일 폴더 (2026-12-03) */
  .fold{ padding:6px 48px 6px 9px; /* 오른쪽 48px — 오른쪽 묶음(가져올 기간 · 붙여넣기 · 연결 끊기)을 조금 왼쪽으로 (2026-12-04 사용자) */ border:1px solid var(--bd); border-radius:8px; background:#f7fafc; font-size:12.5px; }
  .fold b{ white-space:nowrap; color:#37475a; }
  .fold.over{ border-color:var(--teal); background:#e9f6f2; }
  .fold .rt{ margin-left:auto; display:inline-flex; gap:6px; align-items:center; order:2; }
  .fold #tkFoldOff{ order:3; }
  .fold .fnm{ font-weight:800; color:var(--teal); max-width:240px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .fst{ color:#5a6b7b; font-weight:600; font-size:12.5px; }
  .fst.warn{ color:#8a5300; }
  .flist{ display:none; margin-top:6px; max-height:172px; overflow:auto; border:1px solid var(--bd); border-radius:8px; background:#fff; }
  .ff{ display:flex; gap:7px; align-items:center; padding:3px 8px; border-bottom:1px solid #edf0f3; font-size:12.5px; cursor:pointer; }
  .ff:hover{ background:#f3f8f6; }
  .ff.done{ color:#8794a1; }
  .ff .nm{ flex:1 1 auto; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; font-weight:700; }
  .ff .mt{ flex:none; color:#6b7a89; font-size:12px; white-space:nowrap; }
  .kd{ flex:none; font-size:11px; font-weight:800; padding:1px 7px; border-radius:9px; white-space:nowrap; }
  .kd.talk{ background:#fff4c2; color:#6b5300; } .kd.img{ background:#e5f0fb; color:#1f4f80; } .kd.doc{ background:#e5f4ee; color:#0e6657; } .kd.etc{ background:#eef1f4; color:#8794a1; }
  .fbar{ display:none; margin-top:6px; font-size:12.5px; }
  .fbar b{ color:var(--teal); }
  /* 건 문서 */
  .fl{ display:flex; gap:7px; align-items:center; padding:3px 7px; border:1px solid var(--bd); border-radius:6px; margin-bottom:3px; font-size:12.5px; background:#fafcfe; }
  .fl a.nm{ flex:1 1 auto; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; font-weight:700; color:var(--blue); text-decoration:none; }
  .fl a.nm:hover{ text-decoration:underline; }
  .fl .mt{ flex:none; color:#6b7a89; font-size:12px; white-space:nowrap; }
  .fl .x{ flex:none; color:#9aa6b2; cursor:pointer; font-weight:800; }
  .fl .x:hover{ color:var(--red); }
  .srch{ background:#f3f7fb; border:1px solid var(--bd); border-radius:8px; padding:5px 8px; }
  .srch.on{ background:#fff8dc; border-color:#e0a800; }
  .srch b{ white-space:nowrap; color:#37475a; font-size:13px; }
  .cols{ display:flex; gap:10px; align-items:stretch; }
  .col{ flex:1 1 0; min-width:0; display:flex; flex-direction:column; height:calc(100vh - 186px); min-height:430px; margin-bottom:0; }
  .col.c1{ flex:1.15 1 0; }
  .tit{ font-weight:800; margin-bottom:6px; display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
  .tit small{ font-weight:700; color:#5a6b7b; font-size:12.5px; }
  /* 왼쪽 머리 한 줄 : 「대화」 + 기간 + 조회, 건수 요약은 오른쪽 끝 (좁으면 요약만 아랫줄 오른쪽으로 넘어간다) */
  .hd1 .hdt{ font-weight:800; margin-right:2px; }
  .hd1{ gap:4px; }
  .hd1 .hds{ flex:1 1 90px; min-width:90px; text-align:right; font-weight:700; color:#5a6b7b; font-size:12.5px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; cursor:help; }
  .hd1 input[type=date].t{ width:116px; padding:0 4px; }
  .hd1 .btn.sm{ padding:0 6px; }
  .hd1 .btn.blue{ padding:0 9px; }
  .list{ flex:1 1 auto; overflow:auto; border:1px solid var(--bd); border-radius:8px; background:#fbfcfd; }
  .day{ position:sticky; top:0; z-index:1; background:#e9eef3; color:#37475a; font-weight:800; font-size:12.5px; padding:4px 10px; border-bottom:1px solid var(--bd); }
  .m{ display:flex; gap:7px; align-items:flex-start; padding:5px 9px; border-bottom:1px solid #edf0f3; cursor:pointer; }
  .m:hover{ background:#f3f8f6; }
  .m.sel{ background:#dff0eb; }
  .m.hl{ background:#fff8dc; box-shadow:inset 3px 0 0 #e0a800; }
  .m input{ margin-top:3px; }
  .m .tm{ color:#6b7a89; font-size:12px; width:38px; flex:none; margin-top:2px; }
  .m .who{ font-weight:800; width:62px; flex:none; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .m .tx{ flex:1 1 auto; white-space:pre-wrap; word-break:break-word; }
  .m .tx mark{ background:#ffe58a; padding:0 1px; }
  .m .rm{ flex:none; font-size:11px; color:#8794a1; margin-top:2px; max-width:90px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  .chip{ flex:none; font-size:11px; font-weight:800; padding:1px 7px; border-radius:9px; border:1px dashed; white-space:nowrap; margin-top:1px; }
  .chip.ORD{ color:#1f6fb2; border-color:#9cc3e6; background:#f1f7fd; }
  .chip.ASK{ color:#6b3fa0; border-color:#c9b3e6; background:#f7f2fd; }
  .chip.ISS{ color:#c0392b; border-color:#e5a29a; background:#fdf1ef; }
  .ctag{ flex:none; font-size:11px; font-weight:800; padding:2px 8px; border-radius:9px; white-space:nowrap; margin-top:1px; color:#fff; cursor:pointer; }
  .ctag.ORD{ background:#2a6db0; } .ctag.ASK{ background:#7d55b3; } .ctag.ISS{ background:#c0392b; }
  .bar{ display:flex; gap:6px; align-items:center; flex-wrap:wrap; margin-top:8px; }
  .bar b{ color:var(--teal); }
  .tabs{ display:flex; gap:4px; flex-wrap:wrap; }
  .tab{ border:1px solid #c7d0d9; background:#fff; border-radius:14px; padding:3px 11px; font-size:12.5px; font-weight:800; cursor:pointer; color:#37475a; }
  .tab.on{ background:var(--teal); border-color:var(--teal); color:#fff; }
  .tab i{ font-style:normal; opacity:.85; margin-left:3px; }
  table.g{ width:100%; border-collapse:collapse; font-size:12.5px; }
  table.g th{ background:#d9edf7; border:1px solid #9fb6c3; padding:5px 6px; position:sticky; top:0; white-space:nowrap; }
  table.g td{ border:1px solid #c9d3dc; padding:4px 6px; }
  table.g td.c{ text-align:center; white-space:nowrap; }
  table.g td.e{ max-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
  table.g td.e.t1{ width:44%; } table.g td.e.t2{ width:20%; }
  table.g tr.pk{ cursor:pointer; }
  table.g tr.pk:hover td{ background:#f3f8f6; }
  table.g tr.pk.on td{ background:#dff0eb; font-weight:700; }
  .st{ display:inline-block; font-size:11px; padding:1px 8px; border-radius:9px; font-weight:800; }
  .st.R{ background:#fdecea; color:var(--red); } .st.P{ background:#fff4e5; color:#8a5300; } .st.D{ background:#e5f4ee; color:#0e6657; }
  .gb{ font-weight:800; white-space:nowrap; }
  .gb.ORD{ color:#1f6fb2; } .gb.ASK{ color:#6b3fa0; } .gb.ISS{ color:#c0392b; }
  .caselist{ flex:0 0 38%; }
  .detail{ flex:1 1 auto; overflow:auto; margin-top:8px; border:1px solid var(--bd); border-radius:8px; padding:9px 10px; background:#fff; }
  .detail .f{ display:flex; gap:6px; align-items:center; margin-bottom:6px; flex-wrap:wrap; }
  .detail .f label{ width:62px; font-weight:800; color:#37475a; flex:none; font-size:13px; }
  .detail .f .t{ flex:1 1 120px; min-width:0; }
  .detail .meta{ color:#6b7a89; font-size:12px; font-weight:600; }
  .lm{ border-left:3px solid #e0a800; background:#fffbea; padding:3px 8px; margin-bottom:3px; font-size:12.5px; display:flex; gap:6px; align-items:flex-start; }
  .lm .x{ margin-left:auto; flex:none; color:#9aa6b2; cursor:pointer; font-weight:800; }
  .lm .x:hover{ color:var(--red); }
  /* 건 사진 */
  .ph{ display:flex; gap:6px; flex-wrap:wrap; align-items:flex-start; }
  .ph .p{ position:relative; width:76px; height:76px; border:1px solid var(--bd); border-radius:6px; overflow:hidden; background:#eef2f5; cursor:zoom-in; flex:none; }
  .ph .p img{ width:100%; height:100%; object-fit:cover; display:block; }
  .ph .p .x{ position:absolute; top:2px; right:2px; width:19px; height:19px; line-height:18px; text-align:center; border-radius:50%; background:rgba(0,0,0,.55); color:#fff; font-weight:800; font-size:11px; cursor:pointer; }
  .ph .p .x:hover{ background:var(--red); }
  .ph .add{ width:76px; height:76px; border:2px dashed #b6c6d3; border-radius:6px; display:flex; flex-direction:column; gap:2px; align-items:center; justify-content:center; color:#5a6b7b; font-size:11.5px; font-weight:800; cursor:pointer; background:#fafcfe; flex:none; text-align:center; }
  .ph .add:hover{ border-color:var(--teal); color:var(--teal); background:#e9f6f2; }
  .ph .add.busy{ cursor:progress; color:var(--teal); border-style:solid; }
  .detail.over{ outline:2px dashed var(--teal); outline-offset:-3px; background:#f3faf7; }
  .phnote{ color:#8a5300; background:#fff4e5; border:1px solid #f0c27a; border-radius:6px; padding:6px 9px; font-size:12.5px; font-weight:700; }
  /* 거래처 고르는 작은 창 (2026-12-04) — 거래처 칸 오른쪽 끝 아래에 뜬다. 맨 위는 검색 칸, 목록은 8줄 높이 */
  #tkCustPop{ position:fixed; z-index:8000; display:none; width:280px; background:#fff; border:1px solid #9fb0c0; border-radius:6px; box-shadow:0 6px 18px rgba(15,23,32,.22); font-size:12.5px; color:#1f2a37; }
  #tkCustPop .q{ display:flex; gap:5px; align-items:center; padding:5px 6px; border-bottom:1px solid #e1e7ed; background:#f4f7fa; border-radius:6px 6px 0 0; }
  #tkCustPop .q input{ flex:1 1 auto; min-width:0; height:26px; border:1px solid #c7d0d9; border-radius:4px; padding:0 6px; font-size:12.5px; font-family:inherit; background:#fff; }
  #tkCustPop .q .cl{ cursor:pointer; color:#6b7a89; font-weight:800; padding:0 3px; }
  #tkCustPop .ls{ max-height:208px; overflow-y:auto; }
  #tkCustPop .it{ height:26px; line-height:26px; padding:0 9px; cursor:pointer; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  #tkCustPop .it:hover, #tkCustPop .it.on{ background:#e3f1ee; }
  #tkCustPop .it.cur{ font-weight:800; color:#0f766e; }
  #tkCustPop .no{ padding:9px; color:#5a6b7b; text-align:center; }
  #tkCustPop .ft{ padding:4px 9px; border-top:1px solid #e1e7ed; color:#5a6b7b; font-size:11.5px; }
  .tk-view{ position:fixed; left:0; top:0; right:0; bottom:0; z-index:9000; background:rgba(15,23,32,.88); display:none; align-items:center; justify-content:center; }
  .tk-view img{ max-width:92vw; max-height:86vh; background:#fff; box-shadow:0 6px 30px rgba(0,0,0,.5); cursor:zoom-out; }
  .tk-view .nav{ position:fixed; top:50%; margin-top:-28px; width:44px; height:56px; line-height:52px; text-align:center; font-size:34px; font-weight:800; color:#fff; background:rgba(255,255,255,.14); border-radius:8px; cursor:pointer; user-select:none; }
  .tk-view .nav:hover{ background:rgba(255,255,255,.3); }
  .tk-view .nav.l{ left:10px; } .tk-view .nav.r{ right:10px; }
  .tk-view .cap{ position:fixed; left:0; right:0; bottom:8px; display:flex; gap:8px; align-items:center; justify-content:center; flex-wrap:wrap; color:#fff; font-size:13px; font-weight:700; padding:0 10px; }
  .msg0{ padding:26px 12px; text-align:center; color:#5a6b7b; font-weight:600; font-size:13.5px; line-height:1.7; }
  /* 좁은 화면(휴대폰 — 카톡 카드의 [건 보기]로 들어온다) : 위아래로 쌓는다. .col 의 flex:1 1 0 을 풀지 않으면 세로 방향에서 높이 0 이 돼 두 칸이 겹친다 */
  @media (max-width:900px){ .cols{ flex-direction:column; } .col, .col.c1{ flex:none; height:auto; min-height:0; } .list{ max-height:50vh; } .caselist{ flex:none; } }
</style>

<div class="tk-wrap">
  <div class="tk-head">
    <h2>💬 카톡 업무 대장</h2>
    <span class="hint">카톡 대화를 올려 두고, 업무가 되는 것을 주문·문의·문제 건으로 올려 처리 상태를 따라갑니다</span>
  </div>
  <div class="banner warn" id="tkNoTable">⚠ 카톡 업무 대장 표가 아직 없습니다 — <b>docs/sql/20261203_talk.sql</b> 을 운영 DB 에서 먼저 실행해 주세요.</div>
  <div class="banner warn" id="tkMore">⚠ 메시지가 많아 최근 3,000건까지만 보입니다 — 기간을 줄이거나 검색으로 좁혀 주세요.</div>

  <div class="card">
    <%-- 한 줄 (2026-12-04 사용자 「두 줄을 하나로 구성 · 파일 고르기 내용은 제거」) — 예전에는 «내보내기 파일을 끌어다 놓거나 파일 고르기» 줄과 «PC 카톡 받은 파일 폴더» 줄이 따로였다.
         · 왼쪽 = 받은 파일 폴더(2026-12-03) : PC 카톡이 파일을 받아 두는 폴더를 한 번 연결해 두면, 새로 받은 사진·문서와 「대화 내보내기」 파일을 여기서 골라 가져온다.
         · 오른쪽 = 가져올 기간 · 붙여넣기로 넣기.
         · «끌어다 놓거나 파일 고르기» 글과 링크는 없앴다. 내보내기 파일을 이 줄에 끌어다 놓는 것은 그대로 된다(글만 없음).
           크롬·엣지의 폴더 읽기 기능이 없는 브라우저(파이어폭스 · 휴대폰)에서는 폴더 묶음(tkFold)이 안 나오고, 그때만 [파일 고르기] 단추(tkFileL)가 대신 나온다 — 올릴 길이 아예 없어지지 않게. --%>
    <div class="row fold" id="tkTop">
      <span id="tkFold" style="display:none">
        <b>📂 PC 카톡 받은 파일 폴더</b>
        <span class="fnm" id="tkFoldNm"></span>
        <button class="btn sm teal" id="tkFoldPick" title="PC 카톡이 받은 파일을 저장하는 폴더를 고릅니다 — 보통 「문서 ▸ 카카오톡 받은 파일」. 「문서」 폴더 자체는 브라우저가 막으니 그 안의 폴더를 고르세요">폴더 연결</button>
        <button class="btn sm teal" id="tkFoldGrant" style="display:none">폴더 읽기 허용</button>
        <select class="t" id="tkFoldDays" style="height:25px; font-size:12px; display:none" title="PC 에서 이 기간 안에 받은(저장한) 파일만 보여 줍니다"><option value="1">하루 안에 받은 것</option><option value="3">최근 3일</option><option value="7" selected>최근 7일</option><option value="31">최근 1개월</option></select>
        <label class="chk" id="tkFoldAllL" style="display:none; font-size:12px" title="이미 가져왔거나 숨긴 파일도 같이 봅니다"><input type="checkbox" id="tkFoldAll"> 가져온 것도 보기</label>
        <button class="btn sm" id="tkFoldScan" style="display:none" title="폴더를 다시 읽습니다 — 이 화면으로 돌아올 때도 저절로 다시 읽습니다">↻ 다시 읽기</button>
        <span class="fst" id="tkFoldSt"></span>
        <button class="btn sm red" id="tkFoldOff" style="display:none" title="이 PC 에서 폴더 연결을 끊습니다 — 가져온 자료는 그대로">연결 끊기</button>
      </span>
      <label class="btn sm" id="tkFileL" style="display:none" title="카톡 「대화 내용 내보내기」 파일(.txt)을 골라 올립니다">📂 내보내기 파일 고르기<input type="file" id="tkFile" accept=".txt,.csv" hidden></label>
      <span class="rt">
        <%-- 이름표 (2026-12-03 사용자 「표시 선택은 무슨 뜻인가요」) — 고르는 칸만 있으면 무엇을 고르는지 알 수 없었다 --%>
        <b title="내보내기 파일이 몇 년치여도, 여기서 고른 기간만 가져옵니다">파일에서 가져올 기간</b>
        <select class="t" id="tkRange" style="height:25px; font-size:12px" title="파일에서 가져올 범위 — 파일의 마지막 날부터 거슬러 센다. 이미 올린 메시지는 어차피 건너뛴다">
          <option value="31">최근 1개월분</option><option value="92" selected>최근 3개월분</option><option value="366">최근 1년분</option><option value="0">파일 전체</option>
        </select>
        <button class="btn sm blue" id="tkBtnPaste">붙여넣기로 넣기</button>
      </span>
    </div>
    <%-- 「내 카톡 이름」 — 휴대폰에서 내보낸 파일(본인이 「회원님」으로 적힌다)을 올렸을 때만 보인다 (2026-12-03 사용자 「표시는 무엇인가요」 → 평소에는 숨김) --%>
    <div class="row" id="tkMeBox" style="display:none; margin-top:8px; padding:8px 10px; border:1px solid #f0c27a; border-radius:8px; background:#fff9ef">
      <b style="color:#8a5300">📱 휴대폰에서 내보낸 파일입니다</b>
      <span style="font-size:12.5px; color:#5a6b7b; font-weight:600">올린 사람 본인이 「회원님」으로 적혀 있습니다 — 대화방에 보이는 본인 이름을 넣어 주세요</span>
      <input class="t" id="tkMe" placeholder="내 카톡 이름" style="width:150px" maxlength="50">
      <button class="btn teal sm" id="tkMeGo">이 이름으로 올리기</button>
    </div>
    <div class="paste" id="tkPasteBox">
      <div class="row" style="align-items:flex-start">
        <select class="t" id="tkPRoom" title="어느 대화방의 대화인지"></select>
        <input type="date" class="t" id="tkPDt" title="붙여넣은 대화의 날짜">
        <textarea class="t" id="tkPTxt" rows="3" style="flex:1 1 300px" placeholder="PC 카톡에서 메시지를 골라 복사(Ctrl+C)한 뒤 여기에 붙여넣기 — [이름] [오전 9:12] 내용 꼴&#10;사진은 카톡에서 「복사」해 여기에 Ctrl+V 하면 아래 「담아 둔 사진」에 들어갑니다"></textarea>
        <div style="display:flex; flex-direction:column; gap:5px">
          <button class="btn teal" id="tkPGo">넣기</button>
          <button class="btn sm" id="tkPBig" title="붙여넣는 칸을 크게 봅니다 — 다시 누르면 원래 크기로 돌아갑니다">⤢ 크게</button>
        </div>
      </div>
    </div>
    <div class="flist" id="tkFoldList"></div>
    <div class="row fbar" id="tkFoldBar">
      <span>선택 <b id="tkFoldCnt">0</b>개 →</span>
      <button class="btn sm teal" id="tkFoldGo">가져오기</button>
      <%-- 이름 (2026-12-03 사용자 「두 개 의미는」) — 「모두 고르기」·「목록에서 숨기기」만으로는 무엇을 하는지 알 수 없었다 --%>
      <button class="btn sm" id="tkFoldSelAll" title="목록의 파일을 한꺼번에 체크합니다 — 다시 누르면 체크를 모두 풉니다">☑ 전체 체크</button>
      <button class="btn sm" id="tkFoldHide" title="체크한 파일을 가져오지 않고 이 목록에서만 뺍니다(개인 사진처럼 업무와 상관없는 것) — PC 의 파일은 지우지 않습니다. 「가져온 것도 보기」를 켜면 다시 보입니다">🙈 안 가져올 것 숨기기</button>
      <span class="fst" id="tkFoldHint"></span>
    </div>
    <%-- 담아 둔 사진·문서 — 건을 정하기 전에 붙여넣은 사진, 폴더에서 가져온 사진·문서(서버에 아직 안 올라간 상태). 건을 만들면 그 건에 붙는다 --%>
    <div class="pend" id="tkPend"></div>
    <div class="row" style="margin-top:7px"><span class="impmsg" id="tkImpMsg"></span><button class="btn sm red" id="tkUndo" style="display:none" title="방금 올린(붙여넣은) 메시지만 다시 뺍니다 — 이미 있던 메시지는 그대로"></button><span class="rooms" id="tkRooms" title="지금까지 올려 둔 대화 전부입니다(대화방별 건수 · 가장 이른 날~가장 늦은 날). 아래 목록은 이 중 «조회 기간»에 든 것만 보여 주므로 건수가 다를 수 있습니다 — 기간을 넓혀 조회하면 다 보입니다"></span></div>
  </div>

  <div class="cols">
    <div class="card col c1">
      <div class="row hd1" style="margin-bottom:7px">
        <b class="hdt">대화</b>
        <input type="date" class="t" id="fFr"> ~ <input type="date" class="t" id="fTo">
        <button class="btn sm" data-days="1">오늘</button><button class="btn sm" data-days="7">7일</button><button class="btn sm" data-days="31">1개월</button>
        <select class="t" id="fRoom" style="max-width:150px; display:none" title="어느 카톡 대화방의 대화만 볼지 고릅니다 — 올려 둔 대화방이 둘 이상일 때만 나옵니다"><option value="">대화방 전체</option></select>
        <button class="btn blue" id="tkBtnLoad">조회하기</button>
        <small class="hds" id="tkMSum"></small>
      </div>
      <div class="row srch" id="tkSrch" style="margin-bottom:7px">
        <b>🔍 검색</b>
        <select class="t" id="fWho" style="height:28px; max-width:170px" title="대화자(보낸 사람)로 찾습니다 — 괄호 안은 올려 둔 메시지 수"><option value="">대화자 전체</option></select>
        <input class="t" id="fKw" placeholder="내용 검색 — 띄어 쓰면 모두 들어간 것 (Enter)" style="flex:1 1 150px; min-width:120px; height:28px" maxlength="50">
        <label class="chk" title="켜면 위의 기간과 상관없이 올려 둔 대화 전체에서 찾습니다 (대화자나 내용을 넣었을 때만)"><input type="checkbox" id="fAll"> 전체 기간</label>
        <button class="btn blue sm" id="tkBtnFind">검색</button>
        <button class="btn sm" id="tkBtnFindClr" style="display:none">✕ 검색 지우기</button>
      </div>
      <div class="row" style="margin-bottom:7px">
        <label class="chk"><input type="checkbox" id="fUn"> 건 미등록만</label>
        <label class="chk"><input type="checkbox" id="fCand"> 후보만</label>
      </div>
      <div class="list" id="tkMsgList"><div class="msg0">불러오는 중…</div></div>
      <div class="bar">
        <span>선택 <b id="tkSelCnt">0</b>개 →</span>
        <button class="btn blue sm" data-mk="ORD">🛒 주문 건</button>
        <button class="btn purple sm" data-mk="ASK">❓ 문의 건</button>
        <button class="btn redf sm" data-mk="ISS">⚠️ 문제 건</button>
        <button class="btn sm" id="tkBtnAdd">열린 건에 추가</button>
        <button class="btn sm" id="tkBtnOut" title="고른 메시지를 건에서 뺍니다 — 건 미등록으로 돌아갑니다(건은 남음)">건에서 빼기</button>
        <button class="btn sm" id="tkBtnClr">선택 해제</button>
        <button class="btn sm red" id="tkBtnMsgDel" style="margin-left:auto" title="잘못 넣은 대화를 지웁니다 — 내보내기 파일을 다시 올리면 다시 들어옵니다">🗑 메시지 지우기</button>
      </div>
    </div>

    <div class="card col">
      <div class="tit">업무 건
        <span class="tabs" id="tkTabs"></span>
        <select class="t" id="cGb" style="height:26px"><option value="">구분 전체</option><option value="ORD">주문</option><option value="ASK">문의</option><option value="ISS">문제</option></select>
        <select class="t" id="cCust" style="height:26px; max-width:150px"><option value="">거래처 전체</option></select>
      </div>
      <div class="list caselist" id="tkCaseList"></div>
      <div class="detail" id="tkDetail"></div>
    </div>
  </div>
  <%-- 건 사진 (2026-12-03) — 파일 고르기(숨김) + 크게 보기. tkDetail 은 통째로 다시 그려지므로 그 밖에 둔다 --%>
  <input type="file" id="tkPhFile" accept="image/*" multiple style="display:none">
  <input type="file" id="tkDocFile" accept=".pdf,.xls,.xlsx,.xlsm,.csv,.doc,.docx,.ppt,.pptx,.hwp,.hwpx,.txt,.zip" multiple style="display:none">
  <div class="tk-view" id="tkPv">
    <span class="nav l" id="tkPvPrev" title="이전 (←)">‹</span>
    <img id="tkPvImg" alt="" title="누르면 닫힙니다">
    <span class="nav r" id="tkPvNext" title="다음 (→)">›</span>
    <div class="cap"><span id="tkPvCap"></span><a class="btn sm" id="tkPvDl" href="about:blank">⬇ 내려받기</a><button class="btn sm" id="tkPvClose">닫기 (Esc)</button></div>
  </div>
</div>

<script type="text/javascript">
(function(){
'use strict';
var CTX = '${pageContext.request.contextPath}';
var KAKAO_KEY = '${kakaoJsKey}', SHARE_BASE = '${shareBase}';   /* 카톡 공유 — TalkController.board 가 준다(발주서와 같은 kakao.properties) */
var MS = [], MSX = {}, CS = [], VEND = [], VKEYS = [], ROOMS = [];
var sel = {}, cur = 0, curC = null, curMsgs = [], tab = 'ALL', busy = false, ME = '';
var GB = { ORD: { nm: '주문', ic: '🛒' }, ASK: { nm: '문의', ic: '❓' }, ISS: { nm: '문제', ic: '⚠️' } };
var ST = { R: '접수', P: '처리중', D: '완료' };
var CHUNK = 250;
var SENDERS = [], PENDP = [];   /* 대화자 목록(전체) · 건을 정하기 전에 붙여넣은 사진 { file, url } */
var curPhotos = [], noPhotoT = false, PCNT = {}, phBusy = 0, pvI = -1, MAX_PH = 30;   /* 건 사진 — 열린 건의 사진 · 건마다 사진 수 · 올리는 중 */
/* 건 문서 — 열린 건의 문서 · 건마다 문서 수 · 올리는 중. 조각 600KB(운영 nginx 본문 1MB 한도) */
var curFiles = [], noFileT = false, FCNT = {}, fBusy = 0, fProg = '', MAX_FILES = 30, MAX_FBYTES = 20 * 1024 * 1024, FCH = 600 * 1024;
var DOC_EXT = { pdf: 1, xls: 1, xlsx: 1, xlsm: 1, csv: 1, doc: 1, docx: 1, ppt: 1, pptx: 1, hwp: 1, hwpx: 1, txt: 1, zip: 1 };
/* 받은 파일 폴더 — can : 브라우저가 폴더 읽기를 할 수 있는가 · h : 폴더 손잡이 · state : none(연결 안 함) · need(허용 필요) · ok */
var FOLD = { can: typeof window.showDirectoryPicker === 'function' && !!window.indexedDB, h: null, nm: '', state: 'none', files: [], view: [], sel: {}, busy: false, at: 0, more: false, err: '' };
var FDL = [], FDONE = {};   /* 가져온(숨긴) 파일 열쇠 — 이 브라우저에만 적어 둔다 */

function $(id){ return document.getElementById(id); }
function esc(s){ return String(s == null ? '' : s).replace(/[&<>"']/g, function(c){ return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
function p2(n){ n = parseInt(n, 10); return (n < 10 ? '0' : '') + n; }
function d8(s){ return String(s || '').replace(/-/g, ''); }
function dIso(s){ s = d8(s); return s.length === 8 ? s.substr(0, 4) + '-' + s.substr(4, 2) + '-' + s.substr(6, 2) : ''; }
function ymd(d){ return d.getFullYear() + '-' + p2(d.getMonth() + 1) + '-' + p2(d.getDate()); }
function toDate(d){ return new Date(+d.substr(0, 4), +d.substr(4, 2) - 1, +d.substr(6, 2)); }
function addDays(d, n){ var x = toDate(d); x.setDate(x.getDate() + n); return d8(ymd(x)); }
function dtLabel(d){ return dIso(d) + ' (' + ['일', '월', '화', '수', '목', '금', '토'][toDate(d).getDay()] + ')'; }
function dShort(d){ return d ? (+d.substr(4, 2)) + '/' + (+d.substr(6, 2)) : ''; }
function toast(m, k){ if (window._toast) _toast(m, k || 'ok'); }
function alertBox(m, ic){ if (window._alertBox) _alertBox(m, { icon: ic || 'ℹ️' }); else alert(String(m).replace(/<[^>]+>/g, ' ')); }
function pj(url, body){
  return fetch(CTX + url, { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/json;charset=UTF-8' }, body: JSON.stringify(body || {}) })
    .then(function(r){ if (r.status === 401) throw new Error('로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요.'); return r.json(); })
    .then(function(j){ if (!j || j.ok !== true) throw new Error((j && j.msg) || '처리하지 못했습니다.'); return j; });
}
function fail(e){ toast(e && e.message ? e.message : String(e), 'err'); }
function caseOf(id){ for (var i = 0; i < CS.length; i++) if (Number(CS[i].caseSeq) === id) return CS[i]; return null; }
function badge(){ try { if (parent && parent !== window && typeof parent.konetEmpBadge === 'function') parent.konetEmpBadge(); } catch (e) {} }

/* ───────── 내보내기 파일 읽기 ─────────
   ① PC      : 「--------------- 2026년 12월 1일 화요일 ---------------」 날짜 줄 + 「[이름] [오전 8:12] 내용」
   ② 안드로이드 : 「2026년 12월 1일 오전 8:12, 이름 : 내용」
   ③ 아이폰   : 「2026. 12. 1. 오전 8:12, 이름 : 내용」
   ④ 맥(CSV)  : Date,User,Message
   ⑤ PC 에서 «복사» 한 글 : ① 과 같은데 날짜 줄이 줄표 없이 「2026년 12월 3일 목요일」 (2026-12-03 실제 — 이 줄이 앞 메시지 내용에 붙어 들어갔다).
      복사한 글이 날짜 줄보다 앞에서 시작하면 그 앞부분은 날짜를 알 수 없다 → 붙여넣기 칸의 날짜가 날짜 줄보다 앞이면 그 날짜,
      아니면 «날짜 줄 하루 전» 으로 넣고 그 건수를 돌려준다(preCnt · preDt — 화면이 알린다).
   대괄호·날짜로 시작하지 않는 줄은 앞 메시지의 이어지는 줄이다. */
function hm(ap, h, m){ h = parseInt(h, 10); if (ap === '오후' || ap === 'PM') { if (h < 12) h += 12; } else if (ap === '오전' || ap === 'AM') { if (h === 12) h = 0; } return p2(h) + ':' + m; }
function parseCsv(text){
  var rows = [], row = [], f = '', q = false, i, c;
  for (i = 0; i < text.length; i++) {
    c = text.charAt(i);
    if (q) { if (c === '"') { if (text.charAt(i + 1) === '"') { f += '"'; i++; } else q = false; } else f += c; }
    else if (c === '"') q = true;
    else if (c === ',') { row.push(f); f = ''; }
    else if (c === '\n') { row.push(f); rows.push(row); row = []; f = ''; }
    else f += c;
  }
  if (f !== '' || row.length) { row.push(f); rows.push(row); }
  return rows;
}
function parseTalk(text, fileNm, defDt){
  text = String(text || '').replace(/^﻿/, '').replace(/\r\n?/g, '\n');
  var out = [], room = '', i;
  var lines = text.split('\n');
  var first = (lines[0] || '').trim();
  var mr = /^(.+?) 님과 카카오톡 대화$/.exec(first) || /^(.+?) (\d+ )?카카오톡 대화$/.exec(first);
  if (mr) room = mr[1].trim();
  if (!room) room = String(fileNm || '').replace(/\.(txt|csv)$/i, '');

  if (/^Date,User,Message/i.test(first)) {
    var rows = parseCsv(text);
    for (i = 1; i < rows.length; i++) {
      var r = rows[i]; if (r.length < 3) continue;
      var md = /^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})/.exec(r[0]); if (!md) continue;
      out.push({ dt: md[1] + md[2] + md[3], tm: md[4] + ':' + md[5], who: r[1], txt: r.slice(2).join(',') });
    }
  } else {
    var reBar = /^-{5,}\s*(\d{4})년\s*(\d{1,2})월\s*(\d{1,2})일.*-{5,}$/;
    var reDay = /^\s*(\d{4})년\s*(\d{1,2})월\s*(\d{1,2})일\s*[일월화수목금토]요일\s*$/;
    var rePc = /^\[(.+?)\] \[(오전|오후|AM|PM)? ?(\d{1,2}):(\d{2})\] ([\s\S]*)$/;
    var reMob = /^(\d{4})년 (\d{1,2})월 (\d{1,2})일 (오전|오후) (\d{1,2}):(\d{2}),\s*(.+?) : ([\s\S]*)$/;
    var reMobDt = /^(\d{4})년 (\d{1,2})월 (\d{1,2})일 (오전|오후) (\d{1,2}):(\d{2})$/;
    var reIos = /^(\d{4})\. (\d{1,2})\. (\d{1,2})\. (오전|오후)? ?(\d{1,2}):(\d{2}),\s*(.+?) : ([\s\S]*)$/;
    var reSys = /(님이 들어왔습니다|님이 나갔습니다|님을 초대했습니다|님을 내보냈습니다)\.?$/;
    var reHead = /^저장한 날짜\s*:/;
    var dt = defDt || '', c1 = null, x, barDt = '';
    for (i = 0; i < lines.length; i++) {
      var ln = lines[i];
      if (i === 0 && mr) continue;
      if (reHead.test(ln)) continue;
      if ((x = reBar.exec(ln)) || (x = reDay.exec(ln))) { dt = x[1] + p2(x[2]) + p2(x[3]); c1 = null; if (!barDt) barDt = dt; continue; }
      if ((x = rePc.exec(ln))) { c1 = dt ? { dt: dt, tm: hm(x[2], x[3], x[4]), who: x[1], txt: x[5], pre: !barDt } : null; if (c1) out.push(c1); continue; }
      if ((x = reMob.exec(ln)) || (x = reIos.exec(ln))) { c1 = { dt: x[1] + p2(x[2]) + p2(x[3]), tm: hm(x[4], x[5], x[6]), who: x[7], txt: x[8] }; out.push(c1); continue; }
      if (reMobDt.test(ln)) { c1 = null; continue; }
      if (reSys.test(ln)) { c1 = null; continue; }
      if (c1) c1.txt += '\n' + ln;
    }
  }
  out.forEach(function(m){ m.who = String(m.who || '').trim().substr(0, 50); m.txt = String(m.txt || '').replace(/\s+$/, ''); });
  var list = out.filter(function(m){ return m.txt !== '' && m.who !== ''; }), preCnt = 0, preDt = '';
  if (typeof barDt === 'string' && barDt && defDt && defDt >= barDt) {
    preDt = addDays(barDt, -1);
    list.forEach(function(m){ if (m.pre) { m.dt = preDt; preCnt++; } });
  }
  return { room: room.substr(0, 100), list: list, preCnt: preCnt, preDt: preCnt ? preDt : '' };
}

/* ───────── 올리기 — 250줄씩 차례로. 같은 분에 같은 말을 또 보낸 순번(n)은 파일 전체에서 센다(범위를 잘라도 값이 같게) ───────── */
/* 방금 넣은 것 취소 — 마지막 올리기·붙여넣기 한 번만 기억한다(다음 올리기를 시작하면 지워진다) */
var UNDO = null, PEND = null;
function setUndo(u){ UNDO = u; var b = $('tkUndo'); b.style.display = u ? '' : 'none'; b.textContent = u ? '↩ 방금 넣은 ' + Number(u.cnt).toLocaleString() + '건 취소' : ''; }
function confirmBox(msg, okText, go){
  if (window._confirmBox) _confirmBox({ msg: msg, icon: '🗑', okText: okText, okColor: 'red', onOk: go });
  else if (confirm(String(msg).replace(/<[^>]+>/g, ' '))) go();
}
function delCase(id){
  confirmBox('<b>#' + id + '</b> 건 등록을 취소할까요?<br><small>대화는 그대로 남고 「건 미등록」으로 돌아갑니다.</small>', '등록 취소', function(){
    pj('/talk/caseDel.do', { caseSeq: id }).then(function(){
      if (cur === id) { cur = 0; curC = null; curMsgs = []; curPhotos = []; curFiles = []; }
      toast('건 #' + id + ' 등록을 취소했습니다 — 대화는 남아 있습니다'); badge(); return load();
    }).catch(fail);
  });
}
function impMsg(t, bad){ var e = $('tkImpMsg'); e.textContent = t; e.className = 'impmsg' + (bad ? ' bad' : ''); }
function importList(room, list, label, onDone){
  if (busy) { toast('올리는 중입니다 — 끝난 뒤 해 주세요', 'warn'); return; }
  if (!list.length) { impMsg('⚠ 읽은 메시지가 없습니다 — 카톡 「대화 내용 내보내기」 파일이 맞는지 확인해 주세요.', true); return; }
  if (!room) { impMsg('⚠ 대화방 이름을 알 수 없습니다.', true); return; }
  var me = $('tkMe').value.trim();
  var hasMe = list.some(function(m){ return m.who === '회원님'; });
  $('tkMeBox').style.display = hasMe ? 'flex' : 'none';
  if (hasMe && !me) {
    /* 이름을 받을 때까지 읽은 내용을 들고 있다가 [이 이름으로 올리기]에서 이어 간다 */
    PEND = { room: room, list: list, label: label, onDone: onDone };
    impMsg('📱 휴대폰에서 내보낸 파일입니다 — 아래 칸에 본인 카톡 이름을 넣고 [이 이름으로 올리기]를 눌러 주세요.', true);
    $('tkMe').focus(); return;
  }
  PEND = null;
  if (hasMe) list.forEach(function(m){ if (m.who === '회원님') m.who = me; });
  try { localStorage.setItem('konetTalkMe', me); } catch (e) {}
  var cnt = {}, maxDt = '', minDt = '';
  list.forEach(function(m){ var b = m.dt + '|' + m.tm + '|' + m.who + '|' + m.txt; cnt[b] = (cnt[b] || 0) + 1; m.n = cnt[b]; if (m.dt > maxDt) maxDt = m.dt; });
  var days = +$('tkRange').value || 0, cutDt = days ? addDays(maxDt, -days) : '';
  var send = days ? list.filter(function(m){ return m.dt > cutDt; }) : list;
  send.forEach(function(m){ if (!minDt || m.dt < minDt) minDt = m.dt; });
  var total = send.length, add = 0, dup = 0, skip = 0, at = 0, uFrom = -1, uTo = 0;
  setUndo(null);
  busy = true;
  (function next(){
    if (at >= total) {
      busy = false;
      impMsg('✅ ' + label + ' — 읽은 메시지 ' + list.length.toLocaleString() + '건 중 ' + total.toLocaleString() + '건(' + dShort(minDt) + '~' + dShort(maxDt) + ') 확인 · 새로 넣음 ' + add.toLocaleString() + '건 · 이미 있던 ' + dup.toLocaleString() + '건 제외' + (skip ? ' · 못 읽은 ' + skip + '건' : ''));
      toast('새 메시지 ' + add.toLocaleString() + '건 · 중복 ' + dup.toLocaleString() + '건 제외');
      var fr = addDays(maxDt, -6); if (fr < minDt) fr = minDt;
      $('fFr').value = dIso(fr); $('fTo').value = dIso(maxDt); $('fKw').value = ''; $('fWho').value = ''; $('fAll').checked = false;
      if (add > 0 && uFrom >= 0) setUndo({ room: room, from: uFrom, to: uTo, cnt: add });
      load();
      if (onDone) onDone();
      return;
    }
    var part = send.slice(at, at + CHUNK);
    impMsg('⏳ ' + label + ' 올리는 중… ' + at.toLocaleString() + ' / ' + total.toLocaleString());
    pj('/talk/import.do', { roomNm: room, msgs: part.map(function(m){ return { dt: m.dt, tm: m.tm, who: m.who, txt: m.txt, n: m.n }; }) })
      .then(function(j){
        if (Number(j.add) > 0) { if (uFrom < 0) uFrom = Number(j.fromSeq) || 0; uTo = Number(j.toSeq) || 0; }
        add += Number(j.add) || 0; dup += Number(j.dup) || 0; skip += Number(j.skip) || 0; at += part.length; next();
      })
      .catch(function(e){ busy = false; impMsg('⚠ 올리다 멈췄습니다(' + at.toLocaleString() + ' / ' + total.toLocaleString() + ') — ' + (e.message || e) + ' · 같은 파일을 다시 올리면 이어서 들어갑니다.', true); if (add > 0 && uFrom >= 0) setUndo({ room: room, from: uFrom, to: uTo, cnt: add }); if (add) load(); });
  })();
}
/* 파일을 글로 — 카톡 내보내기는 UTF-8(가끔 UTF-16 · 옛 파일 EUC-KR) */
function fileText(file){
  return new Promise(function(ok, no){
    var fr = new FileReader();
    fr.onload = function(){
      var b = new Uint8Array(fr.result), t;
      if (b.length > 1 && b[0] === 0xFF && b[1] === 0xFE) t = new TextDecoder('utf-16le').decode(b);
      else { t = new TextDecoder('utf-8').decode(b); if ((t.match(/\uFFFD/g) || []).length > 5) { try { t = new TextDecoder('euc-kr').decode(b); } catch (e) {} } }
      ok(t);
    };
    fr.onerror = function(){ no(new Error('파일을 읽지 못했습니다' + (file.name ? ' — ' + file.name : ''))); };
    fr.readAsArrayBuffer(file);
  });
}
function readFile(file){
  fileText(file).then(function(t){ var p = parseTalk(t, file.name, ''); importList(p.room, p.list, file.name); }).catch(fail);
}

/* ───────── 후보 표시 — 낱말로 고를 뿐, 건으로 올리는 것은 사람이 한다 ───────── */
var RX_ISS = /누락|파손|오배송|반품|불량|클레임|컴플레인|부족|잘못|안 ?왔|안 ?옴|미도착|변질|이물|터졌|깨졌|찢어|회수|교환|오출고|미출고|오발주|항의/;
var RX_ORD = /주문|발주|추가|취소|수량 ?변경|\d+\s*(개|박스|box|BOX|kg|㎏|봉|팩|판|통|단|롤|장|매|묶음|세트|EA|ea)/;
var RX_ASK = /문의|확인 ?부탁|가능한지|가능할까|가능한가|언제|되나요|할까요|\?\s*$/;
function guess(t){ return RX_ISS.test(t) ? 'ISS' : (RX_ORD.test(t) ? 'ORD' : (RX_ASK.test(t) ? 'ASK' : '')); }

/* ───────── 거래처 짐작 — 거래처 마스터 이름이 대화에 들어 있으면 그 거래처. 가장 긴 이름부터 본다.
   「선식당(당진점)」 은 「선식당당진점」·「당진점」 으로도 찾는다. 여러 거래처에 걸리는 조각(「선식당」)은 쓰지 않는다 ───────── */
function normNm(s){ return String(s || '').replace(/주식회사|유한회사|\(주\)|\(유\)|㈜/g, '').replace(/[\s()\[\]·,.\-_\/]/g, '').toLowerCase(); }
function buildVendKeys(){
  var map = {};
  function add(k, i, full){ if (k.length < (full ? 2 : 3)) return; var o = map[k] || (map[k] = { full: false, v: [] }); if (o.v.indexOf(i) < 0) o.v.push(i); if (full) o.full = true; }
  VEND.forEach(function(v, i){
    var nm = String(v.custNm || '').replace(/주식회사|유한회사|\(주\)|\(유\)|㈜/g, ' ');
    add(normNm(nm), i, true);
    var inner = nm.match(/\(([^)]*)\)/g) || [];
    if (inner.length) { add(normNm(nm.replace(/\([^)]*\)/g, ' ')), i, false); inner.forEach(function(x){ add(normNm(x), i, false); }); }
  });
  VKEYS = Object.keys(map).filter(function(k){ return map[k].full || map[k].v.length === 1; })
    .sort(function(a, b){ return b.length - a.length; }).map(function(k){ return { k: k, i: map[k].v[0] }; });
}
function findVendor(text){ var t = normNm(text); if (!t) return null; for (var i = 0; i < VKEYS.length; i++) if (t.indexOf(VKEYS[i].k) >= 0) return VEND[VKEYS[i].i]; return null; }
function vendByNm(nm){ nm = String(nm || '').trim(); if (!nm) return null; for (var i = 0; i < VEND.length; i++) if (VEND[i].custNm === nm) return VEND[i]; return null; }

/* ───────── 그리기 ───────── */
var PAL = ['#1f6fb2', '#137a6c', '#b0611a', '#7d55b3', '#b23a5c', '#4d6b1f', '#37475a'];
function whoColor(w){ var h = 0; for (var i = 0; i < w.length; i++) h = (h * 31 + w.charCodeAt(i)) % 997; return PAL[h % PAL.length]; }
function markKw(t, kw){
  t = String(t == null ? '' : t);
  var ws = String(kw || '').split(/\s+/).filter(Boolean); if (!ws.length) return esc(t);
  var low = t.toLowerCase(), on = [], i;
  ws.forEach(function(w){ w = w.toLowerCase(); var p = 0, at; while ((at = low.indexOf(w, p)) >= 0) { for (var k = at; k < at + w.length; k++) on[k] = 1; p = at + w.length; } });
  var h = '', a = 0, st = false;
  for (i = 0; i <= t.length; i++) {
    var f = i < t.length && !!on[i];
    if (i === t.length || f !== st) { if (i > a) h += st ? '<mark>' + esc(t.substring(a, i)) + '</mark>' : esc(t.substring(a, i)); a = i; st = f; }
  }
  return h;
}
function fillSel(id, first, vals, keep){
  var e = $(id), v = e.value, h = '<option value="">' + first + '</option>';
  vals.forEach(function(w){ h += '<option value="' + esc(w) + '">' + esc(w) + '</option>'; });
  e.innerHTML = h; e.value = (keep !== false && vals.indexOf(v) >= 0) ? v : '';
}
function fillFilters(){
  var cu = {};
  var fw = $('fWho'), wv = fw.value, wh = '<option value="">대화자 전체</option>', has = false;
  SENDERS.forEach(function(x){ if (x.who === wv) has = true; wh += '<option value="' + esc(x.who) + '">' + esc(x.who) + ' (' + Number(x.cnt).toLocaleString() + ')</option>'; });
  if (wv && !has) wh += '<option value="' + esc(wv) + '">' + esc(wv) + '</option>';
  fw.innerHTML = wh; fw.value = wv;
  CS.forEach(function(c){ if (c.custNm) cu[c.custNm] = 1; });
  fillSel('cCust', '거래처 전체', Object.keys(cu).sort());
  var rn = ROOMS.map(function(r){ return r.roomNm; });
  fillSel('fRoom', '대화방 전체', rn);
  $('fRoom').style.display = (rn.length > 1 || $('fRoom').value) ? '' : 'none';   /* 방이 하나뿐이면 고를 것이 없다 */
  var pr = $('tkPRoom'), pv = pr.value, h = '';
  rn.forEach(function(w){ h += '<option value="' + esc(w) + '">' + esc(w) + '</option>'; });
  pr.innerHTML = h + '<option value="붙여넣기">(새 방) 붙여넣기</option>'; if (pv) pr.value = pv; if (!pr.value) pr.selectedIndex = 0;
  $('tkRooms').innerHTML = ROOMS.length
    ? ' 올려 둔 대화(전체 기간) : ' + ROOMS.map(function(r){ return '<b>' + esc(r.roomNm) + '</b> ' + Number(r.cnt).toLocaleString() + '건 (' + dShort(r.minDt) + '~' + dShort(r.maxDt) + ')'; }).join(' · ')
    : ' 아직 올린 대화가 없습니다.';
}
function renderMsgs(){
  var who = $('fWho').value, kw = $('fKw').value.trim(), un = $('fUn').checked, cand = $('fCand').checked;
  var showRoom = ROOMS.length > 1 && !$('fRoom').value;
  var h = [], last = '', shown = 0, candCnt = 0;
  for (var i = 0; i < MS.length; i++) {
    var m = MS[i], cs = Number(m.caseSeq) || 0, g = cs ? '' : guess(m.txt);
    if (g) candCnt++;
    if (who && m.who !== who) continue;
    if (un && cs) continue; if (cand && !g) continue;
    if (m.dt !== last) { h.push('<div class="day">' + dtLabel(m.dt) + '</div>'); last = m.dt; }
    var c = cs ? caseOf(cs) : null, tag = '';
    if (c) tag = '<span class="ctag ' + c.gb + '" data-c="' + cs + '" title="눌러서 이 건 열기">' + GB[c.gb].ic + ' ' + GB[c.gb].nm + ' #' + cs + ' · ' + ST[c.status] + '</span>';
    else if (cs) tag = '<span class="ctag ASK" data-c="' + cs + '" style="background:#6b7a89">건 #' + cs + '</span>';
    else if (g) tag = '<span class="chip ' + g + '">' + GB[g].nm + ' 후보</span>';
    h.push('<div class="m' + (sel[m.msgSeq] ? ' sel' : '') + (cur && cs === cur ? ' hl' : '') + '" data-s="' + m.msgSeq + '">'
      + '<input type="checkbox"' + (sel[m.msgSeq] ? ' checked' : '') + '>'
      + '<span class="tm">' + esc(m.tm) + '</span><span class="who" style="color:' + whoColor(m.who) + '" title="' + esc(m.who) + '">' + esc(m.who) + '</span>'
      + '<span class="tx">' + markKw(m.txt, kw) + '</span>' + (showRoom ? '<span class="rm" title="' + esc(m.room) + '">' + esc(m.room) + '</span>' : '') + tag + '</div>');
    shown++;
  }
  var srch = !!(who || kw);
  $('tkSrch').className = 'row srch' + (srch ? ' on' : ''); $('tkBtnFindClr').style.display = srch ? '' : 'none';
  var empty = (srch && !MS.length) ? '찾는 대화가 없습니다.' + ($('fAll').checked ? '' : '<br>「전체 기간」을 켜면 위의 기간과 상관없이 올려 둔 대화 전체에서 찾습니다.')
    : MS.length ? '조건에 맞는 메시지가 없습니다.'
    : (ROOMS.length ? '이 기간에 올린 대화가 없습니다.<br>기간을 바꾸거나 새 내보내기 파일을 올려 주세요.' : '아직 올린 대화가 없습니다.<br>PC 카톡 대화방 ▸ 메뉴(≡) ▸ 대화 내용 ▸ 대화 내보내기로 받은 파일을 위에 끌어다 놓으세요.');
  $('tkMsgList').innerHTML = shown ? h.join('') : '<div class="msg0">' + empty + '</div>';
  /* 머리 한 줄에 들어가게 짧게 쓰고, 풀어 쓴 말은 마우스를 올리면 나온다 (2026-12-03 「한줄로 상단 내용 우측으로」) */
  $('tkMSum').textContent = (srch ? '🔍 ' + ($('fAll').checked ? '전체 기간 ' : '') : '') + MS.length.toLocaleString() + '건 · 보이는 ' + shown.toLocaleString() + ' · 후보 ' + candCnt.toLocaleString();
  $('tkMSum').title = (srch ? '검색 결과' + ($('fAll').checked ? '(전체 기간)' : '') + ' — ' : '') + '불러온 대화 ' + MS.length.toLocaleString() + '건 · 지금 목록에 보이는 것 ' + shown.toLocaleString() + '건 · 아직 건으로 안 올린 후보 ' + candCnt.toLocaleString() + '건';
  $('tkSelCnt').textContent = Object.keys(sel).length;
}
function renderCases(){
  var n = { ALL: CS.length, R: 0, P: 0, D: 0 };
  CS.forEach(function(c){ n[c.status] = (n[c.status] || 0) + 1; });
  var t = '';
  [['ALL', '전체'], ['R', '접수'], ['P', '처리중'], ['D', '완료']].forEach(function(x){ t += '<span class="tab' + (tab === x[0] ? ' on' : '') + '" data-t="' + x[0] + '">' + x[1] + '<i>' + n[x[0]] + '</i></span>'; });
  $('tkTabs').innerHTML = t;
  var gb = $('cGb').value, cu = $('cCust').value, rows = '';
  CS.forEach(function(c){
    if (tab !== 'ALL' && c.status !== tab) return; if (gb && c.gb !== gb) return; if (cu && c.custNm !== cu) return;
    var id = Number(c.caseSeq);
    rows += '<tr class="pk' + (id === cur ? ' on' : '') + '" data-c="' + id + '"><td class="c">#' + id + '</td><td class="c"><span class="gb ' + c.gb + '">' + GB[c.gb].ic + ' ' + GB[c.gb].nm + '</span></td>'
      + '<td class="e t1" title="' + esc(c.title) + '">' + esc(c.title) + '</td><td class="e t2" title="' + esc(c.custNm) + '">' + esc(c.custNm) + '</td><td class="c">' + esc(c.mgrNm) + '</td><td class="c">' + dShort(c.caseDt) + '</td>'
      + '<td class="c"><span class="st ' + c.status + '">' + ST[c.status] + '</span></td><td class="c">' + (Number(c.msgCnt) || 0) + (PCNT[id] ? ' <span title="사진 ' + PCNT[id] + '장">📷' + PCNT[id] + '</span>' : '') + (FCNT[id] ? ' <span title="문서 ' + FCNT[id] + '개">📎' + FCNT[id] + '</span>' : '') + '</td>'
      + '<td class="c"><button class="btn sm red" data-del="' + id + '" title="이 건 등록을 취소합니다 — 대화는 건 미등록으로 돌아갑니다">취소</button></td></tr>';
  });
  $('tkCaseList').innerHTML = rows
    ? '<table class="g"><thead><tr><th>번호</th><th>구분</th><th>제목</th><th>거래처</th><th>담당</th><th>일자</th><th>상태</th><th>대화</th><th>취소</th></tr></thead><tbody>' + rows + '</tbody></table>'
    : '<div class="msg0">' + (CS.length ? '조건에 맞는 건이 없습니다.' : '아직 등록한 건이 없습니다.<br>왼쪽에서 메시지를 고르고 [주문 건]·[문의 건]·[문제 건]을 누르세요.') + '</div>';
}
function renderDetail(){
  var c = curC, e = $('tkDetail');
  if (!c) { e.innerHTML = '<div class="msg0">건을 누르면 여기에서 내용을 고치고 처리 상태를 바꿉니다.<br>접수·처리중 건은 기간과 상관없이 늘 목록에 보입니다.</div>'; return; }
  var who = {}, dl = '', lm = '';
  custPopHide();   /* 상세를 다시 그리면 거래처 칸이 새로 생긴다 → 떠 있던 창은 닫는다 */
  if (ME) who[ME] = 1;
  MS.forEach(function(m){ who[m.who] = 1; }); curMsgs.forEach(function(m){ who[m.who] = 1; });
  Object.keys(who).sort().forEach(function(w){ dl += '<option value="' + esc(w) + '">'; });
  curMsgs.forEach(function(m){ lm += '<div class="lm"><span style="color:#6b7a89;white-space:nowrap">' + dShort(m.dt) + ' ' + esc(m.tm) + '</span><b style="white-space:nowrap;color:' + whoColor(m.who) + '">' + esc(m.who) + '</b><span style="white-space:pre-wrap;word-break:break-word">' + esc(m.txt) + '</span><span class="x" data-x="' + m.msgSeq + '" title="이 건에서 빼기">✕</span></div>'; });
  e.innerHTML =
    '<div class="f"><b style="font-size:15px">#' + c.caseSeq + '</b>'
    + '<select class="t" id="dGb" style="flex:0 0 92px"><option value="ORD">🛒 주문</option><option value="ASK">❓ 문의</option><option value="ISS">⚠️ 문제</option></select>'
    + '<span style="margin-left:auto" class="row"><b style="color:#37475a">상태</b>'
    + ['R', 'P', 'D'].map(function(s){ return '<button class="btn sm' + (c.status === s ? ' teal' : '') + '" data-st="' + s + '">' + ST[s] + '</button>'; }).join('') + '</span></div>'
    + '<div class="f"><label>제목</label><input class="t" id="dTitle" maxlength="200"></div>'
    + '<div class="f"><label>거래처</label><input class="t" id="dCust" maxlength="100" autocomplete="off" placeholder="누르면 거래처 목록 — 이름을 쳐도 나옵니다">'
    + '<label style="width:36px">담당</label><input class="t" id="dMgr" list="dlMgr" style="flex:0 1 120px" maxlength="50"><datalist id="dlMgr">' + dl + '</datalist></div>'
    + '<div class="f"><label>관련 전표</label><input class="t" id="dDoc" placeholder="판매전표·출고·발주 번호" maxlength="50"></div>'
    + '<div class="f" style="align-items:flex-start"><label>처리 메모</label><textarea class="t" id="dMemo" rows="2" maxlength="2000" placeholder="어떻게 처리했는지"></textarea></div>'
    + '<div class="f"><button class="btn teal" id="dSave">저장</button><button class="btn" id="dShow">대화에서 보기</button>'
    + '<button class="btn kakao" id="dKakao" title="이 건의 내용(구분·제목·거래처·상태·담당·메모)을 카카오톡으로 보냅니다">💬 카톡 공유</button>'
    + '<span class="meta">등록 ' + esc(c.regDttm || '') + ' ' + esc(c.regUser || '') + (c.doneDttm ? ' · 완료 ' + esc(c.doneDttm) + ' ' + esc(c.doneUser || '') : '') + '</span>'
    + '<button class="btn red" id="dDel" style="margin-left:auto">건 등록 취소 (대화는 남음)</button></div>'
    + '<div id="dPhBox"></div><div id="dFileBox"></div>'
    + '<div style="font-weight:800; margin:8px 0 4px">이 건의 대화 ' + curMsgs.length + '개</div>' + (lm || '<div style="color:#5a6b7b;font-size:12.5px">연결된 대화가 없습니다. 왼쪽에서 메시지를 고르고 [열린 건에 추가]를 누르세요.</div>');
  $('dGb').value = c.gb; $('dTitle').value = c.title; $('dCust').value = c.custNm || ''; $('dMgr').value = c.mgrNm || ''; $('dDoc').value = c.docNo || ''; $('dMemo').value = c.memo || '';
  renderPhotos(); renderFiles();
}
/* 사진 줄만 그린다 — 사진을 올리거나 지울 때 상세 전체를 다시 그리면 고치던 제목·메모가 날아간다 */
function phUrl(seq, thumb){ return CTX + '/talk/photoImg.do?seq=' + seq + (thumb ? '&thumb=1' : ''); }
function renderPhotos(){
  var e = $('dPhBox'); if (!e) return;
  var h = '<div style="font-weight:800; margin:8px 0 4px">사진 ' + curPhotos.length + '장 <small style="font-weight:600; color:#5a6b7b">— 파일을 끌어다 놓거나, 카톡에서 사진을 「복사」해 여기서 Ctrl+V</small></div>';
  if (noPhotoT) { e.innerHTML = h + '<div class="phnote">사진 표가 아직 없습니다 — docs/sql/20261203_talk_photo.sql 을 실행하면 사진을 붙일 수 있습니다.</div>'; return; }
  var t = '';
  curPhotos.forEach(function(p, i){
    t += '<div class="p" data-pv="' + i + '" title="' + esc((p.fileNm ? p.fileNm + ' · ' : '') + (p.regDttm || '') + ' ' + (p.regUser || '')) + '"><img loading="lazy" alt="" src="' + esc(phUrl(p.photoSeq, true)) + '">'
      + '<span class="x" data-pd="' + p.photoSeq + '" title="이 사진 지우기">✕</span></div>';
  });
  t += phBusy ? '<div class="add busy"><span>⏳</span><span>올리는 중…</span></div>'
              : '<div class="add" id="dPhAdd" title="사진 파일을 골라 이 건에 붙입니다 (여러 장 가능)"><span style="font-size:20px">📷</span><span>사진 추가</span></div>';
  e.innerHTML = h + '<div class="ph">' + t + '</div>';
}
function renderAll(){ renderMsgs(); renderCases(); renderDetail(); renderPend(); renderFold(); }

/* ───────── 불러오기 ───────── */
function load(){
  var fr = d8($('fFr').value), to = d8($('fTo').value);
  if (!fr || !to) { toast('기간을 넣어 주세요', 'warn'); return Promise.resolve(); }
  return pj('/talk/list.do', { frDt: fr, toDt: to, room: $('fRoom').value, who: $('fWho').value, kw: $('fKw').value.trim(), all: $('fAll').checked }).then(function(j){
    $('tkNoTable').style.display = j.noTable ? 'block' : 'none';
    $('tkMore').style.display = j.more ? 'block' : 'none';
    MS = (j.msgs || []).slice().reverse(); MSX = {}; MS.forEach(function(m){ MSX[m.msgSeq] = m; });
    CS = j.cases || []; ROOMS = j.rooms || []; SENDERS = j.senders || [];
    PCNT = {}; (j.photoCnts || []).forEach(function(x){ PCNT[Number(x.caseSeq)] = Number(x.cnt) || 0; });
    FCNT = {}; (j.fileCnts || []).forEach(function(x){ FCNT[Number(x.caseSeq)] = Number(x.cnt) || 0; }); noFileT = !!j.noFileTable;
    var keep = {}; Object.keys(sel).forEach(function(k){ if (MSX[k]) keep[k] = 1; }); sel = keep;
    fillFilters();
    if (cur && !caseOf(cur)) { cur = 0; curC = null; curMsgs = []; curPhotos = []; curFiles = []; }
    renderAll();
    if (cur) return openCase(cur, false);
  }).catch(function(e){ $('tkMsgList').innerHTML = '<div class="msg0">⚠ ' + esc(e.message || e) + '</div>'; fail(e); });
}
function openCase(id, scroll){
  return pj('/talk/caseGet.do', { caseSeq: id }).then(function(j){
    cur = id; curC = j.c; curMsgs = j.msgs || []; curPhotos = j.photos || []; noPhotoT = !!j.noPhotoTable; curFiles = j.files || []; noFileT = !!j.noFileTable;
    renderAll();
    if (scroll) { var e = document.querySelector('#tkMsgList .m.hl'); if (e) e.scrollIntoView({ block: 'center' }); }
  }).catch(fail);
}
function formBody(st){
  var nm = $('dCust').value.trim(), v = vendByNm(nm);
  var cd = v ? v.custCd : (nm && nm === (curC.custNm || '') ? (curC.custCd || '') : '');
  return { caseSeq: cur, gb: $('dGb').value, title: $('dTitle').value.trim(), custCd: cd, custNm: nm, mgrNm: $('dMgr').value.trim(),
           docNo: $('dDoc').value.trim(), memo: $('dMemo').value, status: st || curC.status };
}
function saveCase(st){
  if (!curC) return;
  var b = formBody(st);
  if (!b.title) { toast('제목을 넣어 주세요', 'warn'); $('dTitle').focus(); return; }
  pj('/talk/caseSave.do', b).then(function(){
    toast(st ? '#' + cur + ' → ' + ST[st] : '#' + cur + ' 저장했습니다');
    badge();
    return load();
  }).catch(fail);
}

/* ───────── 건 사진 ─────────
   화면이 줄여서 보낸다 — 긴 변 1600 JPEG(크면 더 줄임) + 목록용 360. 본문이 1MB(운영 nginx 기본 한도)를 넘지 않게 base64 85만 자 아래로. */
function shrink(im, max, q){
  var w = im.naturalWidth, h = im.naturalHeight, r = Math.min(1, max / Math.max(w, h)), cw = Math.max(1, Math.round(w * r)), ch = Math.max(1, Math.round(h * r));
  var c = document.createElement('canvas'); c.width = cw; c.height = ch;
  var g = c.getContext('2d'); g.fillStyle = '#fff'; g.fillRect(0, 0, cw, ch); g.drawImage(im, 0, 0, cw, ch);
  return { data: c.toDataURL('image/jpeg', q), w: cw, h: ch };
}
function loadImg(file){
  return new Promise(function(ok, no){
    var u = URL.createObjectURL(file), im = new Image();
    im.onload = function(){ ok({ im: im, u: u }); };
    im.onerror = function(){ URL.revokeObjectURL(u); no(new Error('그림을 읽지 못했습니다 — ' + (file.name || '붙여넣은 그림') + ' (아이폰 HEIC 는 JPG 로 바꿔 주세요)')); };
    im.src = u;
  });
}
function refreshPhotos(id){
  return pj('/talk/caseGet.do', { caseSeq: id }).then(function(j){
    PCNT[id] = (j.photos || []).length; renderCases();
    if (cur === id) { curPhotos = j.photos || []; noPhotoT = !!j.noPhotoTable; renderPhotos(); }
  }).catch(fail);
}
/* 담아 둔 사진·문서 — 건이 안 열려 있을 때(또는 붙여넣기 칸 안에서) 붙여넣은 사진, 폴더에서 가져온 사진·문서. 서버에 올리기 전이라 화면을 새로 열면 사라진다 */
function imgsOf(files){ return Array.prototype.filter.call(files || [], function(f){ return f && isImg(f); }); }
function renderPend(){
  var e = $('tkPend');
  if (!PENDP.length) { e.style.display = 'none'; e.innerHTML = ''; return; }
  var ni = 0, nd = 0, t = '';
  PENDP.forEach(function(p){
    if (p.doc) { nd++; t += '<span class="dc" title="' + esc(p.file.name) + '">📄 ' + esc(p.file.name) + '</span>'; }
    else { ni++; t += '<img alt="" src="' + p.url + '">'; }
  });
  var h = '<span>📎 담아 둔 ' + (ni ? '사진 ' + ni + '장' : '') + (ni && nd ? ' · ' : '') + (nd ? '문서 ' + nd + '개' : '') + '</span>' + t;
  /* 담아 둔 것은 건에 붙어야 저장된다 — 여기서 바로 저장할 수 있게 단추를 둔다 (2026-12-03 「어떻게 저장하나요」) */
  h += '<span style="color:#8a5300">⚠ 아직 저장 전 →</span>';
  if (curC) h += '<button class="btn sm teal" id="tkPendGo" title="오른쪽에 열려 있는 건에 붙여 저장합니다">열린 건 #' + cur + ' 에 저장</button><span style="color:#5a6b7b; font-weight:600">또는</span>';
  h += '<span style="color:#37475a">새 건으로 저장</span>'
    + '<button class="btn sm blue" data-pmk="ORD">🛒 주문 건</button><button class="btn sm purple" data-pmk="ASK">❓ 문의 건</button><button class="btn sm redf" data-pmk="ISS">⚠️ 문제 건</button>'
    + '<span style="color:#5a6b7b; font-weight:600">(왼쪽에서 메시지를 골라 두면 그 대화와 함께 묶입니다)</span>';
  e.innerHTML = h + '<button class="btn sm" id="tkPendClr" style="margin-left:auto" title="담아 둔 것을 버립니다 — PC 의 파일은 그대로">비우기</button>'; e.style.display = 'flex';
}
function clearPend(){ PENDP.forEach(function(p){ if (p.url) URL.revokeObjectURL(p.url); }); PENDP = []; renderPend(); renderFold(); }
function attachPend(){
  if (!PENDP.length || !curC) return;
  var im = [], dc = [];
  PENDP.forEach(function(p){ (p.doc ? dc : im).push(p.file); });
  /* 안 되는 까닭은 addPhotos · addDocs 가 알린다 — 그때는 담아 둔 것을 그대로 둔다 */
  var okI = !noPhotoT && !phBusy && curPhotos.length + im.length <= MAX_PH;
  var okD = !noFileT && !fBusy && curFiles.length + dc.length <= MAX_FILES;
  if (im.length) addPhotos(im);
  if (dc.length) addDocs(dc);
  PENDP = PENDP.filter(function(p){ var keep = p.doc ? !okD : !okI; if (!keep && p.url) URL.revokeObjectURL(p.url); return keep; });
  renderPend(); renderFold();
}
/* 받은 파일을 어디로 — 건이 열려 있으면 바로 그 건에(사진은 사진으로 · 문서는 문서로), 아니면(또는 stash) 담아 둔다 */
function takeAny(files, stash){
  var all = Array.prototype.filter.call(files || [], function(f){ return !!f; }), im = all.filter(isImg), bad = [];
  var dc = all.filter(function(f){ if (isImg(f)) return false; var w = docWhy(f); if (w) bad.push((f.name || '') + ' — ' + w); return !w; });
  if (dc.length && noFileT) { bad.push('문서 ' + dc.length + '개 — 문서 표가 아직 없습니다(docs/sql/20261203_talk_file.sql 을 실행하면 붙일 수 있습니다)'); dc = []; }
  if (bad.length) alertBox('가져오지 못한 파일이 있습니다.<br><small>' + bad.slice(0, 8).map(esc).join('<br>') + (bad.length > 8 ? '<br>… 외 ' + (bad.length - 8) + '개' : '') + '</small>', '⚠️');
  if (!im.length && !dc.length) { if (!bad.length) toast('붙일 파일이 없습니다', 'warn'); return; }
  if (!stash && curC) { if (im.length) addPhotos(im); if (dc.length) addDocs(dc); return; }
  if (PENDP.length + im.length + dc.length > MAX_PH + MAX_FILES) { toast('한 번에 담을 수 있는 수를 넘었습니다 — 먼저 건에 붙인 뒤 이어서 해 주세요', 'warn'); return; }
  im.forEach(function(f){ PENDP.push({ file: f, url: URL.createObjectURL(f) }); });
  dc.forEach(function(f){ PENDP.push({ file: f, url: '', doc: true }); });
  renderPend(); renderFold();
  toast((im.length ? '사진 ' + im.length + '장' : '') + (im.length && dc.length ? ' · ' : '') + (dc.length ? '문서 ' + dc.length + '개' : '') + '를 담아 두었습니다 — '
    + '아직 저장 전입니다. 그 줄의 ' + (curC ? '[열린 건에 저장]이나 ' : '') + '[주문 건]·[문의 건]·[문제 건]을 눌러 저장하세요');
}
function takePhotos(files, stash){
  var list = imgsOf(files);
  if (!list.length) { toast('그림 파일이 아닙니다 (jpg · png 등)', 'warn'); return; }
  takeAny(list, stash);
}
function addPhotos(files){
  if (!curC) { toast('먼저 오른쪽에서 건을 열어 주세요', 'warn'); return; }
  if (noPhotoT) { toast('사진 표가 아직 없습니다 — docs/sql/20261203_talk_photo.sql 을 먼저 실행해 주세요', 'warn'); return; }
  if (phBusy) { toast('사진을 올리는 중입니다 — 끝난 뒤 다시 해 주세요', 'warn'); return; }
  var list = imgsOf(files);
  if (!list.length) { toast('그림 파일이 아닙니다 (jpg · png 등)', 'warn'); return; }
  if (curPhotos.length + list.length > MAX_PH) { toast('한 건에 사진은 ' + MAX_PH + '장까지 붙일 수 있습니다 (지금 ' + curPhotos.length + '장)', 'warn'); return; }
  var id = cur, i = 0, done = 0, bad = '';
  phBusy = 1; renderPhotos();
  function next(){
    if (i >= list.length) {
      phBusy = 0;
      if (done) toast('#' + id + ' 건에 사진 ' + done + '장을 붙였습니다' + (bad ? ' (못 올린 것 있음)' : ''), bad ? 'warn' : 'ok');
      if (bad) alertBox('올리지 못한 사진이 있습니다.<br><small>' + esc(bad) + '</small>', '⚠️');
      return refreshPhotos(id).then(function(){ if (cur === id) renderPhotos(); });
    }
    var f = list[i++];
    return loadImg(f).then(function(o){
      var t = [[1600, 0.82], [1600, 0.7], [1280, 0.7], [1024, 0.65]], big = null;
      for (var k = 0; k < t.length; k++) { big = shrink(o.im, t[k][0], t[k][1]); if (big.data.length < 850000) break; }
      var th = shrink(o.im, 360, 0.7);
      URL.revokeObjectURL(o.u);
      return pj('/talk/photoAdd.do', { caseSeq: id, fileNm: f.name || '', w: big.w, h: big.h, img: big.data, thumb: th.data });
    }).then(function(){ done++; foldMark(f); }, function(e){ if (!bad) bad = (e && e.message) || String(e); }).then(next);
  }
  next();
}
function delPhoto(seq){
  var id = cur;
  confirmBox('이 사진을 지울까요?<br><small>지우면 되돌릴 수 없습니다.</small>', '사진 지우기', function(){
    pj('/talk/photoDel.do', { photoSeq: seq }).then(function(){ toast('사진을 지웠습니다'); return refreshPhotos(id); }).catch(fail);
  });
}
/* 크게 보기 — ← → 로 넘기고 Esc·그림을 누르면 닫는다 */
function pvShow(i){
  if (!curPhotos.length) return;
  pvI = (i + curPhotos.length) % curPhotos.length;
  var p = curPhotos[pvI];
  $('tkPvImg').src = phUrl(p.photoSeq, false);
  $('tkPvCap').textContent = (pvI + 1) + ' / ' + curPhotos.length + (p.fileNm ? ' · ' + p.fileNm : '') + ' · ' + (p.regDttm || '') + ' ' + (p.regUser || '');
  $('tkPvDl').href = phUrl(p.photoSeq, false) + '&dl=1';
  $('tkPvPrev').style.display = $('tkPvNext').style.display = curPhotos.length > 1 ? '' : 'none';
  $('tkPv').style.display = 'flex';
}
function pvHide(){ $('tkPv').style.display = 'none'; $('tkPvImg').removeAttribute('src'); pvI = -1; }

/* ───────── 건 문서 (2026-12-03 「PC 카톡 받은 파일 폴더 연결」) ─────────
   pdf · 엑셀 · 한글 같은 문서는 줄일 수 없다 → 600KB 조각으로 나눠 차례로 보낸다(운영 nginx 본문 1MB 한도). 한 파일 20MB · 한 건 30개.
   문서만 바뀌면 문서 줄만 다시 그린다(renderFiles) — 사진과 같다. */
function extOf(n){ var m = /\.([A-Za-z0-9]+)$/.exec(String(n || '')); return m ? m[1].toLowerCase() : ''; }
function isImg(f){ return /^image\//.test(f.type || '') || /^(jpe?g|png|gif|bmp|webp)$/.test(extOf(f.name)); }
function fmtSz(n){ n = Number(n) || 0; return n >= 1048576 ? (n / 1048576).toFixed(1) + 'MB' : Math.max(1, Math.round(n / 1024)) + 'KB'; }
function fmtTm(ms){ var d = new Date(ms); return (d.getMonth() + 1) + '/' + d.getDate() + ' ' + p2(d.getHours()) + ':' + p2(d.getMinutes()); }
function dt19(ms){ var d = new Date(ms); return isNaN(d.getTime()) ? '' : ymd(d) + ' ' + p2(d.getHours()) + ':' + p2(d.getMinutes()) + ':' + p2(d.getSeconds()); }
function docWhy(f){
  var x = extOf(f.name);
  if (!DOC_EXT[x]) return '붙일 수 없는 형식' + (x ? '(.' + x + ')' : '');
  if (!f.size) return '빈 파일';
  if (f.size > MAX_FBYTES) return '너무 큽니다(' + fmtSz(f.size) + ' — 20MB 까지)';
  return '';
}
function fileUrl(seq, view){ return CTX + '/talk/fileGet.do?seq=' + seq + (view ? '&view=1' : ''); }
function renderFiles(){
  var e = $('dFileBox'); if (!e) return;
  var h = '<div style="font-weight:800; margin:8px 0 4px">문서 ' + curFiles.length + '개 <small style="font-weight:600; color:#5a6b7b">— pdf · 엑셀 · 한글 등. 파일을 끌어다 놓아도 됩니다</small></div>';
  if (noFileT) { e.innerHTML = h + '<div class="phnote">문서 표가 아직 없습니다 — docs/sql/20261203_talk_file.sql 을 실행하면 문서를 붙일 수 있습니다. (사진·대화는 그대로 됩니다)</div>'; return; }
  var t = '';
  curFiles.forEach(function(f){
    t += '<div class="fl"><span>📄</span><a class="nm" href="' + esc(fileUrl(f.fileSeq)) + '" title="내려받기 — ' + esc(f.fileNm) + '">' + esc(f.fileNm) + '</a>'
      + (f.ext === 'pdf' ? '<a class="btn sm" target="_blank" rel="noopener" href="' + esc(fileUrl(f.fileSeq, 1)) + '" title="새 창에서 봅니다">열기</a>' : '')
      + '<span class="mt">' + fmtSz(f.bytes) + (f.fileDttm ? ' · 받은 때 ' + esc(String(f.fileDttm).substr(5)) : '') + (f.regUser ? ' · ' + esc(f.regUser) : '') + '</span>'
      + '<span class="x" data-fd="' + f.fileSeq + '" title="이 문서 지우기">✕</span></div>';
  });
  t += fBusy ? '<div class="fl" style="color:var(--teal); font-weight:800">⏳ ' + esc(fProg || '올리는 중…') + '</div>'
             : '<button class="btn sm" id="dFileAdd" title="문서 파일을 골라 이 건에 붙입니다 (여러 개 가능)">📎 문서 추가</button>';
  e.innerHTML = h + t;
}
function b64(blob){
  return new Promise(function(ok, no){
    var r = new FileReader();
    r.onload = function(){ var s = String(r.result), c = s.indexOf(','); ok(c >= 0 ? s.substr(c + 1) : s); };
    r.onerror = function(){ no(new Error('파일을 읽지 못했습니다')); };
    r.readAsDataURL(blob);
  });
}
function refreshFiles(id){
  return pj('/talk/caseGet.do', { caseSeq: id }).then(function(j){
    FCNT[id] = (j.files || []).length; renderCases();
    if (cur === id) { curFiles = j.files || []; noFileT = !!j.noFileTable; renderFiles(); }
  }).catch(fail);
}
function addDocs(files){
  if (!curC) { toast('먼저 오른쪽에서 건을 열어 주세요', 'warn'); return; }
  if (noFileT) { toast('문서 표가 아직 없습니다 — docs/sql/20261203_talk_file.sql 을 먼저 실행해 주세요', 'warn'); return; }
  if (fBusy) { toast('문서를 올리는 중입니다 — 끝난 뒤 다시 해 주세요', 'warn'); return; }
  var bad = [];
  var list = Array.prototype.filter.call(files || [], function(f){ if (!f) return false; var w = docWhy(f); if (w) bad.push((f.name || '') + ' — ' + w); return !w; });
  if (!list.length) { toast(bad.length ? bad[0] : '붙일 문서가 없습니다', 'warn'); return; }
  if (curFiles.length + list.length > MAX_FILES) { toast('한 건에 문서는 ' + MAX_FILES + '개까지 붙일 수 있습니다 (지금 ' + curFiles.length + '개)', 'warn'); return; }
  var id = cur, i = 0, done = 0;
  fBusy = 1; fProg = ''; renderFiles();
  function one(f){
    var at = 0, seq = 0;
    function part(){
      var end = Math.min(f.size, at + FCH);
      fProg = f.name + ' 올리는 중… ' + Math.round(at * 100 / f.size) + '%' + (list.length > 1 ? ' (' + i + ' / ' + list.length + ')' : '');
      renderFiles();
      return b64(f.slice(at, end)).then(function(d){
        return pj('/talk/fileAdd.do', { caseSeq: id, fileSeq: seq, fileNm: f.name, size: f.size, fileDt: dt19(f.lastModified), data: d, last: end >= f.size });
      }).then(function(j){ seq = Number(j.fileSeq) || 0; at = end; if (at < f.size) return part(); });
    }
    return part();
  }
  function next(){
    if (i >= list.length) {
      fBusy = 0; fProg = '';
      if (done) toast('#' + id + ' 건에 문서 ' + done + '개를 붙였습니다' + (bad.length ? ' (못 올린 것 있음)' : ''), bad.length ? 'warn' : 'ok');
      if (bad.length) alertBox('올리지 못한 문서가 있습니다.<br><small>' + bad.slice(0, 8).map(esc).join('<br>') + '</small>', '⚠️');
      return refreshFiles(id).then(function(){ renderFiles(); });
    }
    var f = list[i++];
    return one(f).then(function(){ done++; foldMark(f); }, function(e){
      var m = (e && e.message) || String(e);
      if (m.indexOf('이미 붙어') >= 0) foldMark(f);   /* 이 건에 이미 있는 파일 — 폴더 목록에서는 가져온 것으로 친다 */
      bad.push((f.name || '') + ' — ' + m);
    }).then(next);
  }
  next();
}
function delFile(seq){
  var id = cur;
  confirmBox('이 문서를 지울까요?<br><small>지우면 되돌릴 수 없습니다. (PC 의 원래 파일은 그대로 있습니다)</small>', '문서 지우기', function(){
    pj('/talk/fileDel.do', { fileSeq: seq }).then(function(){ toast('문서를 지웠습니다'); return refreshFiles(id); }).catch(fail);
  });
}

/* ───────── PC 카톡 받은 파일 폴더 (2026-12-03 사용자 「PC 카톡 받은 파일 폴더 연결하는 것만 해도 생큐」 · 「주고받은 대화 내용 포함」) ─────────
   브라우저의 폴더 읽기(File System Access — 크롬 · 엣지, https 또는 localhost)로 PC 폴더를 «읽기만» 한다. 폴더 손잡이는 이 PC 의 브라우저(IndexedDB)에만 기억한다.
   · 폴더(와 그 아래 두 단계)에서 최근 며칠 안에 받은 파일을 찾아 보여 준다 — 고른 것만 가져온다(자동으로 올리지 않는다 : 개인 파일이 섞여 있다).
       💬 대화 = 카톡 「대화 내보내기」 파일(.txt · .csv — 앞머리로 알아본다) → 왼쪽 대화로 올린다(끌어다 놓기와 같은 길).
       🖼 사진 · 📄 문서 → 열린 건에 붙이고, 열린 건이 없으면 담아 둔다(건을 만들면 붙는다).
   · 가져온 파일은 이 브라우저(localStorage konetTalkFoldDone)에 적어 두고 목록에서 뺀다 — 「가져온 것도 보기」로 다시 본다. 다른 PC 와는 따로다.
   · 브라우저를 새로 열면 폴더 읽기 허용을 한 번 다시 눌러야 할 수 있다(브라우저 규칙). 「문서」 폴더 자체는 브라우저가 막는다 → 그 안의 「카카오톡 받은 파일」을 고른다. */
function kv(op, val){
  return new Promise(function(ok, no){
    var rq;
    try { rq = indexedDB.open('konetTalk', 1); } catch (e) { no(e); return; }
    rq.onupgradeneeded = function(){ rq.result.createObjectStore('kv'); };
    rq.onerror = function(){ no(rq.error); };
    rq.onsuccess = function(){
      var db = rq.result, r;
      try {
        var tx = db.transaction('kv', op === 'get' ? 'readonly' : 'readwrite'), st = tx.objectStore('kv');
        r = op === 'get' ? st.get('foldDir') : (op === 'put' ? st.put(val, 'foldDir') : st['delete']('foldDir'));
        tx.oncomplete = function(){ db.close(); ok(op === 'get' ? r.result : true); };
        tx.onerror = tx.onabort = function(){ db.close(); no(tx.error); };
      } catch (e2) { db.close(); no(e2); }
    };
  });
}
function foldDoneLoad(){
  try { FDL = JSON.parse(localStorage.getItem('konetTalkFoldDone') || '[]') || []; } catch (e) { FDL = []; }
  if (!Array.isArray(FDL)) FDL = [];
  FDONE = {}; FDL.forEach(function(k){ FDONE[k] = 1; });
}
function foldDoneAdd(keys){
  var ch = false;
  keys.forEach(function(k){ if (k && !FDONE[k]) { FDONE[k] = 1; FDL.push(k); ch = true; } });
  if (!ch) return;
  if (FDL.length > 3000) FDL.splice(0, FDL.length - 3000).forEach(function(k){ delete FDONE[k]; });
  try { localStorage.setItem('konetTalkFoldDone', JSON.stringify(FDL)); } catch (e) {}
}
function foldMark(f){ if (f && f._fk) { foldDoneAdd([f._fk]); renderFold(); } }
function isTalkHead(t, name){
  return /카카오톡 대화|저장한 날짜\s*:|^Date,User,Message/.test(t) || /^\[.+?\] \[(오전|오후|AM|PM)? ?\d{1,2}:\d{2}\] /m.test(t) || /^(KakaoTalk|Talk)_?\d|KakaoTalkChats/i.test(name || '');
}
function foldScan(quiet){
  if (!FOLD.h || FOLD.busy) return Promise.resolve();
  var sig0 = FOLD.sig, st0 = FOLD.state, err0 = FOLD.err;
  FOLD.busy = true; if (!quiet) { FOLD.err = ''; renderFold(); }
  var days = +$('tkFoldDays').value || 7, cut = Date.now() - days * 86400000, out = [], seen = 0, more = false;
  function walk(dir, path, depth){
    var it;
    try { it = dir.entries(); } catch (e) { return Promise.reject(e); }
    function step(){
      return it.next().then(function(r){
        if (r.done) return;
        if (seen >= 6000) { more = true; return; }
        seen++;
        var name = r.value[0], h = r.value[1];
        if (h.kind === 'file') {
          if (/^(\.|~\$)|\.(crdownload|tmp|part|ini|db|lnk)$/i.test(name)) return step();
          return h.getFile().then(function(f){ if (f.lastModified >= cut) out.push({ f: f, path: path }); }, function(){}).then(step);
        }
        if (h.kind === 'directory' && depth < 2) return walk(h, path + name + '/', depth + 1).then(step, step);
        return step();
      });
    }
    return step();
  }
  return walk(FOLD.h, '', 0).then(function(){
    out.forEach(function(x){
      x.key = x.path + x.f.name + '|' + x.f.size + '|' + x.f.lastModified;
      try { x.f._fk = x.key; } catch (e) {}
      var ext = extOf(x.f.name);
      x.kind = isImg(x.f) ? 'img' : ((ext === 'txt' || ext === 'csv') ? 'txt' : (DOC_EXT[ext] ? 'doc' : 'etc'));
      if (x.kind === 'doc' && docWhy(x.f)) { x.kind = 'etc'; x.why = docWhy(x.f); }   /* 20MB 넘는 문서 · 빈 파일 */
    });
    out.sort(function(a, b){ return b.f.lastModified - a.f.lastModified; });
    if (out.length > 300) { out = out.slice(0, 300); more = true; }
    /* txt · csv — 앞머리를 읽어 카톡 「대화 내보내기」 파일인지 본다. 아니면 그냥 문서 */
    var tx = out.filter(function(x){ return x.kind === 'txt'; }), i = 0;
    function head(){
      if (i >= tx.length) return;
      var x = tx[i++];
      return fileText(x.f.slice(0, 1500)).then(function(t){ x.kind = isTalkHead(t, x.f.name) ? 'talk' : 'doc'; }, function(){ x.kind = 'doc'; }).then(head);
    }
    return Promise.resolve(head()).then(function(){
      FOLD.files = out; FOLD.more = more; FOLD.at = Date.now(); FOLD.err = '';
      FOLD.sig = out.map(function(x){ return x.key + x.kind; }).join('\n');
      var have = {}; out.forEach(function(x){ have[x.key] = 1; });
      Object.keys(FOLD.sel).forEach(function(k){ if (!have[k]) delete FOLD.sel[k]; });
    });
  }).catch(function(e){
    FOLD.files = []; FOLD.sig = ''; FOLD.at = Date.now();
    if (e && (e.name === 'NotAllowedError' || e.name === 'SecurityError')) FOLD.state = 'need';
    else FOLD.err = '폴더를 읽지 못했습니다 — ' + ((e && e.message) || e) + ' (폴더를 옮겼거나 지웠으면 연결을 끊고 다시 연결해 주세요)';
  }).then(function(){
    FOLD.busy = false;
    if (!quiet || FOLD.sig !== sig0 || FOLD.state !== st0 || FOLD.err !== err0) renderFold();
  });
}
function foldSelCnt(){ return (FOLD.view || []).filter(function(x){ return FOLD.sel[x.key] && x.kind !== 'etc'; }).length; }
function foldSelLabel(){
  var can = (FOLD.view || []).filter(function(x){ return x.kind !== 'etc'; });   /* 보이는 것은 모두 — 「가져온 것도 보기」로 보이는 회색 줄도 (2026-12-03 「모두 고르기 안됨」 : 가져온 것만 보일 때 아무것도 체크되지 않았다) */
  $('tkFoldSelAll').textContent = (can.length && can.every(function(x){ return FOLD.sel[x.key]; })) ? '☐ 체크 모두 풀기' : '☑ 전체 체크';
}
function renderFold(){
  var box = $('tkFold'), lst = $('tkFoldList'), bar = $('tkFoldBar');
  $('tkFileL').style.display = FOLD.can ? 'none' : '';
  if (!FOLD.can) { box.style.display = lst.style.display = bar.style.display = 'none'; return; }
  var on = FOLD.state === 'ok', need = FOLD.state === 'need';
  box.style.display = 'contents';
  $('tkFoldNm').textContent = FOLD.h ? '「' + FOLD.nm + '」' : '';
  $('tkFoldPick').style.display = FOLD.h ? 'none' : '';
  $('tkFoldGrant').style.display = need ? '' : 'none';
  $('tkFoldDays').style.display = $('tkFoldScan').style.display = $('tkFoldAllL').style.display = on ? '' : 'none';
  $('tkFoldOff').style.display = FOLD.h ? '' : 'none';
  var all = $('tkFoldAll').checked, pend = {}, view = [], nNew = 0, nDone = 0;
  PENDP.forEach(function(p){ if (p.file && p.file._fk) pend[p.file._fk] = 1; });
  FOLD.files.forEach(function(x){ var d = !!FDONE[x.key]; if (d) nDone++; else if (x.kind !== 'etc') nNew++; if (all || !d) view.push(x); });
  FOLD.view = view;
  var st = $('tkFoldSt'), warn = false, t;
  if (!FOLD.h) t = '— 한 번 연결해 두면 카톡에서 받은 사진·문서와 「대화 내보내기」 파일을 여기서 바로 가져옵니다';
  else if (need) { t = '— 브라우저를 다시 열어서 폴더 읽기 허용이 한 번 필요합니다'; warn = true; }
  else if (FOLD.busy) t = '읽는 중…';
  else if (FOLD.err) { t = '⚠ ' + FOLD.err; warn = true; }
  else t = '새 파일 ' + nNew + '개' + (nDone ? ' · 가져온 것 ' + nDone + '개' : '') + (FOLD.more ? ' · 파일이 많아 최근 것만 읽었습니다' : '') + ' · 30초마다 자동 확인';
  st.textContent = t; st.className = 'fst' + (warn ? ' warn' : '');
  st.title = on ? 'PC 카톡에서 파일을 받으면(눌러서 내려받으면) 늦어도 30초 안에 이 목록에 나옵니다 — 바로 보려면 [↻ 다시 읽기]' : '';
  if (!on) { lst.style.display = bar.style.display = 'none'; lst.innerHTML = ''; return; }
  var KD = { talk: '💬 대화', img: '🖼 사진', doc: '📄 문서', etc: '가져올 수 없음' }, h = '', sc = lst.scrollTop;
  view.forEach(function(x, i){
    var d = !!FDONE[x.key], pd = !!pend[x.key], no = x.kind === 'etc';
    h += '<label class="ff' + (d ? ' done' : '') + '" title="' + esc(x.path + x.f.name) + '"><input type="checkbox" data-fi="' + i + '"' + (FOLD.sel[x.key] && !no ? ' checked' : '') + (no ? ' disabled' : '') + '>'
      + '<span class="kd ' + x.kind + '">' + KD[x.kind] + (x.why ? ' — ' + esc(x.why) : '') + '</span><span class="nm">' + esc(x.f.name) + '</span>'
      + (pd ? '<span class="mt" style="color:#1f4f80; font-weight:800">📎 담아 둠</span>' : (d ? '<span class="mt">✓ 가져옴</span>' : ''))
      + '<span class="mt">' + fmtSz(x.f.size) + ' · ' + fmtTm(x.f.lastModified) + '</span></label>';
  });
  lst.innerHTML = h || '<div class="msg0" style="padding:9px 12px; font-size:12.5px">' + (FOLD.busy ? '폴더를 읽는 중…' : '이 기간에 새로 받은 파일이 없습니다.' + (nDone ? ' 가져온 것 ' + nDone + '개는 「가져온 것도 보기」를 켜면 보입니다.' : '') + ' 카톡에서 파일을 눌러 받거나, 대화방 ▸ ≡ ▸ 대화 내용 ▸ 대화 내보내기를 이 폴더에 저장하면 여기에 나옵니다.') + '</div>';
  lst.style.display = 'block'; lst.scrollTop = sc;
  bar.style.display = view.length ? 'flex' : 'none';
  $('tkFoldCnt').textContent = foldSelCnt(); foldSelLabel();
  $('tkFoldHint').textContent = '대화 파일은 왼쪽 대화로 올라가고, 사진·문서는 ' + (curC ? '열린 건 #' + cur + ' 에 붙습니다' : '아래에 담아 둡니다 — 거기서 건으로 저장합니다');
}
/* 대화 내보내기 파일 여러 개 — 하나씩 차례로 올린다(importList 는 한 번에 하나) */
function foldTalk(q){
  var i = 0;
  (function next(){
    if (i >= q.length) return;
    var x = q[i++];
    fileText(x.f).then(function(t){
      var p = parseTalk(t, x.f.name, '');
      if (!p.list.length) { toast(x.f.name + ' — 카톡 대화 파일로 읽지 못했습니다', 'warn'); next(); return; }
      importList(p.room, p.list, x.f.name, function(){ foldMark(x.f); next(); });
    }).catch(function(e){ fail(e); next(); });
  })();
}
function foldGo(){
  var pick = (FOLD.view || []).filter(function(x){ return FOLD.sel[x.key] && x.kind !== 'etc'; });
  if (!pick.length) { toast('가져올 파일을 골라 주세요', 'warn'); return; }
  var talk = pick.filter(function(x){ return x.kind === 'talk'; }), rest = pick.filter(function(x){ return x.kind !== 'talk'; });
  if (talk.length && busy) { toast('대화를 올리는 중입니다 — 끝난 뒤 해 주세요', 'warn'); return; }
  FOLD.sel = {};
  if (rest.length) takeAny(rest.map(function(x){ return x.f; }), false);
  if (talk.length) foldTalk(talk);
  renderFold();
}
/* 저절로 다시 읽기 — 이 화면으로 돌아올 때(5초 지났으면) + 화면이 보이는 동안 30초마다. 조용히 읽는다(바뀐 것이 있을 때만 목록을 다시 그린다) */
function foldAuto(gap){ if (FOLD.state === 'ok' && !FOLD.busy && !document.hidden && window.innerWidth > 0 && Date.now() - FOLD.at > (gap || 5000)) foldScan(true); }
function foldInit(){
  foldDoneLoad(); renderFold();
  if (!FOLD.can) return;
  kv('get').then(function(h){
    if (!h || !h.queryPermission) return;
    FOLD.h = h; FOLD.nm = h.name || '';
    return h.queryPermission({ mode: 'read' }).then(function(p){
      FOLD.state = p === 'granted' ? 'ok' : 'need'; renderFold();
      if (p === 'granted') return foldScan();
    });
  }).catch(function(){ renderFold(); });
}

/* ───────── 카톡 공유 ─────────
   발주서 [카톡 공유]와 같은 글 카드. 건은 사내 자료라 공개 화면이 없다 → [건 보기]는 로그인한 직원만 열리는 /talk/board.do?c=번호.
   화면에 고쳐 둔 값(저장 전이라도)으로 만든다 — 보이는 대로 나간다. */
function shareUrl(){ return SHARE_BASE + '/talk/board.do?c=' + cur; }
function shareText(){
  var gb = $('dGb').value, memo = $('dMemo').value.replace(/\s+$/, ''), x = [];
  if ($('dCust').value.trim()) x.push($('dCust').value.trim());
  x.push(ST[curC.status]);
  if ($('dMgr').value.trim()) x.push('담당 ' + $('dMgr').value.trim());
  if ($('dDoc').value.trim()) x.push('전표 ' + $('dDoc').value.trim());
  if (curPhotos.length) x.push('사진 ' + curPhotos.length + '장');
  if (curFiles.length) x.push('문서 ' + curFiles.length + '개');
  return GB[gb].ic + ' [' + GB[gb].nm + ' #' + cur + '] ' + $('dTitle').value.trim() + '\n' + x.join(' · ') + (memo ? '\n' + memo : '');
}
function copyShare(note){
  var t = shareText() + '\n' + shareUrl();
  var done = function(){ toast((note ? note + '<br>' : '') + '건 내용을 복사했습니다 — 카톡 대화창에 붙여 넣으세요', 'ok'); };
  var old = function(){
    var a = document.createElement('textarea'); a.value = t; a.style.position = 'fixed'; a.style.left = '-999px'; document.body.appendChild(a); a.select();
    var ok = false; try { ok = document.execCommand('copy'); } catch (e) {}
    document.body.removeChild(a);
    if (ok) done(); else prompt('아래 내용을 복사하세요', t);
  };
  if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(t).then(done, old); else old();
}
function kakaoShare(){
  if (!curC) return;
  if (!$('dTitle').value.trim()) { toast('제목을 넣어 주세요', 'warn'); $('dTitle').focus(); return; }
  if (!window.Kakao || !KAKAO_KEY) { copyShare('카카오 공유 설정이 없어 복사로 보냅니다.'); return; }
  try { if (!Kakao.isInitialized()) Kakao.init(KAKAO_KEY); } catch (e) { copyShare('카카오 초기화에 실패해 복사로 보냅니다.'); return; }
  var u = shareUrl(), t = shareText();
  if (t.length > 200) t = t.substr(0, 199) + '…';   /* 글 카드는 200자까지 */
  try {
    Kakao.Share.sendDefault({ objectType: 'text', text: t, link: { mobileWebUrl: u, webUrl: u },
      buttons: [ { title: '건 보기', link: { mobileWebUrl: u, webUrl: u } } ] });
  } catch (e2) { copyShare('카카오 공유 창을 열지 못해 복사로 보냅니다.'); }
}

/* ───────── 이벤트 ───────── */
$('tkFile').onchange = function(){ if (this.files[0]) readFile(this.files[0]); this.value = ''; };
(function(){
  var d = $('tkTop');
  function isFile(e){ var t = e.dataTransfer && e.dataTransfer.types; if (!t) return false; for (var i = 0; i < t.length; i++) if (t[i] === 'Files') return true; return false; }
  d.ondragover = function(e){ if (!isFile(e)) return; e.preventDefault(); d.className = 'row fold over'; };
  d.ondragleave = function(){ d.className = 'row fold'; };
  d.ondrop = function(e){ if (!isFile(e)) return; e.preventDefault(); d.className = 'row fold'; if (e.dataTransfer.files[0]) readFile(e.dataTransfer.files[0]); };
})();
$('tkMeGo').onclick = function(){
  if (!$('tkMe').value.trim()) { toast('본인 카톡 이름을 넣어 주세요', 'warn'); $('tkMe').focus(); return; }
  if (!PEND) { toast('올릴 파일을 다시 골라 주세요', 'warn'); return; }
  var p = PEND; importList(p.room, p.list, p.label, p.onDone);
};
$('tkMe').onkeydown = function(e){ if (e.key === 'Enter') $('tkMeGo').onclick(); };
$('tkBtnPaste').onclick = function(){ var b = $('tkPasteBox'); b.style.display = b.style.display === 'block' ? 'none' : 'block'; if (!$('tkPDt').value) $('tkPDt').value = ymd(new Date()); };
$('tkPGo').onclick = function(){
  var t = $('tkPTxt').value, dt = d8($('tkPDt').value);
  if (!t.trim()) { toast('붙여넣은 내용이 없습니다', 'warn'); return; }
  if (!dt) { toast('대화 날짜를 넣어 주세요', 'warn'); return; }
  var p = parseTalk(t, '', dt);
  if (!p.list.length) { impMsg('⚠ 붙여넣은 글에서 메시지를 읽지 못했습니다 — PC 카톡에서 복사한 「[이름] [오전 9:12] 내용」 꼴이어야 합니다.', true); return; }
  $('tkPTxt').value = '';
  importList($('tkPRoom').value || '붙여넣기', p.list, '붙여넣기' + (p.preCnt ? ' (날짜 줄 앞의 ' + p.preCnt + '건은 하루 전 ' + dShort(p.preDt) + ' 로 넣음 — 실제와 다르면 취소 후 날짜를 맞춰 따로 넣으세요)' : ''));
};
$('tkBtnLoad').onclick = function(){ load(); };
$('fKw').onkeydown = function(e){ if (e.key === 'Enter') load(); };
$('tkBtnFind').onclick = function(){ load(); };
$('fWho').onchange = function(){ load(); };
$('fAll').onchange = function(){ if ($('fWho').value || $('fKw').value.trim()) load(); else if (this.checked) toast('「전체 기간」은 대화자나 내용을 넣고 검색할 때 적용됩니다', 'warn'); };
$('tkBtnFindClr').onclick = function(){ $('fWho').value = ''; $('fKw').value = ''; $('fAll').checked = false; load(); };
$('tkPBig').onclick = function(){
  var b = $('tkPasteBox'), on = b.className.indexOf(' big') < 0;
  b.className = 'paste' + (on ? ' big' : ''); this.textContent = on ? '⤡ 원래대로' : '⤢ 크게';
  if (on) $('tkPTxt').focus();
};
$('tkPend').onclick = function(e){
  var t = e.target, g = t.getAttribute ? t.getAttribute('data-pmk') : null;
  if (t.id === 'tkPendGo') attachPend(); else if (t.id === 'tkPendClr') clearPend(); else if (g) makeCase(g, t, true);
};
$('fRoom').onchange = function(){ load(); };
['fUn', 'fCand'].forEach(function(id){ $(id).onchange = renderMsgs; });
Array.prototype.forEach.call(document.querySelectorAll('[data-days]'), function(b){
  b.onclick = function(){ var t = new Date(), f = new Date(); f.setDate(f.getDate() - (+b.getAttribute('data-days') - 1)); $('fFr').value = ymd(f); $('fTo').value = ymd(t); load(); };
});
$('cGb').onchange = renderCases; $('cCust').onchange = renderCases;
$('tkMsgList').onclick = function(e){
  var t = e.target, ct = t.closest ? t.closest('.ctag') : null;
  if (ct) { openCase(+ct.getAttribute('data-c'), false); return; }
  var row = t.closest ? t.closest('.m') : null; if (!row) return;
  var k = row.getAttribute('data-s');
  if (sel[k]) delete sel[k]; else sel[k] = 1;
  row.className = row.className.replace(/ sel/, '') + (sel[k] ? ' sel' : '');
  row.querySelector('input').checked = !!sel[k];
  $('tkSelCnt').textContent = Object.keys(sel).length;
};
function selList(){ return MS.filter(function(m){ return sel[m.msgSeq]; }); }
/* 건 만들기 — 왼쪽에서 고른 메시지로. allowEmpty(담아 둔 사진·문서 줄의 단추)면 메시지 없이도 만든다 :
   담아 둔 것은 건에 붙어야 저장되는데, 묶을 대화가 없을 때 저장할 길이 없었다 (2026-12-03 사용자 「어떻게 저장하나요」) */
function makeCase(gb, b, allowEmpty){
  var ms = selList(), noMsg = !ms.length, title, v, dt = '';
  if (noMsg && !(allowEmpty && PENDP.length)) { toast('먼저 왼쪽에서 메시지를 골라 주세요', 'warn'); return; }
  if (noMsg) {
    var nd = PENDP.filter(function(p){ return p.doc; }).length, ni = PENDP.length - nd, t0 = 0;
    var nm = String(PENDP[0].file.name || '').replace(/\.[A-Za-z0-9]+$/, '');
    title = '카톡 받은 ' + (ni ? '사진 ' + ni + '장' : '') + (ni && nd ? ' · ' : '') + (nd ? '문서 ' + nd + '개' : '') + (nm ? ' — ' + (nm.length > 40 ? nm.substr(0, 40) + '…' : nm) : '');
    v = findVendor(PENDP.map(function(p){ return p.file.name || ''; }).join(' '));
    PENDP.forEach(function(p){ var m = Number(p.file.lastModified) || 0; if (m && (!t0 || m < t0)) t0 = m; });
    dt = d8(ymd(t0 ? new Date(t0) : new Date()));
  } else {
    var first = ms[0].txt.split('\n')[0];
    title = first.length > 40 ? first.substr(0, 40) + '…' : first;
    v = findVendor(ms.map(function(m){ return m.txt; }).join(' '));
  }
  var moved = ms.filter(function(m){ return Number(m.caseSeq) > 0; }).length;
  if (b) b.disabled = true;
  pj('/talk/caseMake.do', { gb: gb, seqs: ms.map(function(m){ return m.msgSeq; }), title: title, custCd: v ? v.custCd : '', custNm: v ? v.custNm : '', noMsg: noMsg, caseDt: dt })
    .then(function(j){
      if (b) b.disabled = false; sel = {}; tab = 'ALL'; cur = Number(j.caseSeq);
      toast(noMsg ? GB[gb].nm + ' 건 #' + cur + ' 을 만들어 담아 둔 것을 붙입니다 — 오른쪽에서 제목·거래처를 고쳐 주세요'
                  : GB[gb].nm + ' 건 #' + cur + ' 등록 — 대화 ' + ms.length + '개' + (moved ? ' (다른 건에 있던 ' + moved + '개를 옮김)' : '') + '. 오른쪽에서 고칠 수 있습니다');
      badge();
      var made = cur;
      return load().then(function(){ if (PENDP.length && curC && cur === made) attachPend(); });
    }).catch(function(e){ if (b) b.disabled = false; fail(e); });
}
Array.prototype.forEach.call(document.querySelectorAll('[data-mk]'), function(b){ b.onclick = function(){ makeCase(b.getAttribute('data-mk'), b, false); }; });
$('tkBtnAdd').onclick = function(){
  var ms = selList();
  if (!curC) { toast('먼저 오른쪽에서 건을 하나 열어 주세요', 'warn'); return; }
  if (!ms.length) { toast('추가할 메시지를 골라 주세요', 'warn'); return; }
  pj('/talk/link.do', { caseSeq: cur, seqs: ms.map(function(m){ return m.msgSeq; }) })
    .then(function(){ sel = {}; toast('#' + cur + ' 에 대화 ' + ms.length + '개를 추가했습니다'); return load(); }).catch(fail);
};
$('tkBtnClr').onclick = function(){ sel = {}; renderMsgs(); };
$('tkBtnOut').onclick = function(){
  var ms = selList().filter(function(m){ return Number(m.caseSeq) > 0; });
  if (!ms.length) { toast('고른 메시지 중 건에 올라간 것이 없습니다', 'warn'); return; }
  pj('/talk/link.do', { caseSeq: 0, seqs: ms.map(function(m){ return m.msgSeq; }) })
    .then(function(){ sel = {}; toast('대화 ' + ms.length + '개를 건에서 뺐습니다 — 건은 남아 있습니다'); return load(); }).catch(fail);
};
$('tkBtnMsgDel').onclick = function(){
  var ms = selList(), inCase = ms.filter(function(m){ return Number(m.caseSeq) > 0; }).length;
  if (!ms.length) { toast('지울 메시지를 골라 주세요', 'warn'); return; }
  if (ms.length > 500) { toast('한 번에 500개까지 지울 수 있습니다', 'warn'); return; }
  confirmBox('고른 메시지 <b>' + ms.length + '개</b>를 지울까요?' + (inCase ? '<br>건에 올라가 있던 <b>' + inCase + '개</b>도 건에서 빠집니다.' : '')
    + '<br><small>카톡 내보내기 파일을 다시 올리면 다시 들어옵니다.</small>', '지우기', function(){
    pj('/talk/msgDel.do', { seqs: ms.map(function(m){ return m.msgSeq; }) })
      .then(function(j){ sel = {}; setUndo(null); toast('메시지 ' + (Number(j.cnt) || 0) + '개를 지웠습니다'); return load(); }).catch(fail);
  });
};
$('tkUndo').onclick = function(){
  var u = UNDO; if (!u) return;
  if (busy) { toast('올리는 중입니다 — 끝난 뒤 해 주세요', 'warn'); return; }
  confirmBox('방금 넣은 메시지 <b>' + Number(u.cnt).toLocaleString() + '건</b>을 취소할까요?<br><small>이번에 새로 들어간 것만 빠집니다. 그 메시지로 만든 건이 있으면 건은 남고 대화만 빠집니다.</small>', '넣기 취소', function(){
    pj('/talk/importUndo.do', { roomNm: u.room, fromSeq: u.from, toSeq: u.to })
      .then(function(j){ setUndo(null); sel = {}; impMsg('↩ 방금 넣은 ' + (Number(j.cnt) || 0).toLocaleString() + '건을 취소했습니다.'); toast('방금 넣은 ' + (Number(j.cnt) || 0).toLocaleString() + '건을 취소했습니다'); return load(); }).catch(fail);
  });
};
$('tkTabs').onclick = function(e){ var t = e.target.closest ? e.target.closest('.tab') : null; if (!t) return; tab = t.getAttribute('data-t'); renderCases(); };
$('tkCaseList').onclick = function(e){
  var d = e.target.getAttribute ? e.target.getAttribute('data-del') : null;
  if (d) { delCase(+d); return; }
  var r = e.target.closest ? e.target.closest('tr.pk') : null; if (r) openCase(+r.getAttribute('data-c'), true);
};
$('tkDetail').onclick = function(e){
  var t = e.target; if (!curC) return;
  if (t.getAttribute('data-st')) { saveCase(t.getAttribute('data-st')); return; }
  if (t.getAttribute('data-x')) {
    pj('/talk/link.do', { caseSeq: 0, seqs: [+t.getAttribute('data-x')] }).then(function(){ return load(); }).catch(fail);
    return;
  }
  if (t.getAttribute('data-pd')) { delPhoto(+t.getAttribute('data-pd')); return; }
  if (t.getAttribute('data-fd')) { delFile(+t.getAttribute('data-fd')); return; }
  if (t.id === 'dFileAdd') { $('tkDocFile').click(); return; }
  var pv = t.closest ? t.closest('[data-pv]') : null;
  if (pv) { pvShow(+pv.getAttribute('data-pv')); return; }
  if (t.closest && t.closest('#dPhAdd')) { $('tkPhFile').click(); return; }
  if (t.id === 'dKakao') { kakaoShare(); return; }
  if (t.id === 'dSave') { saveCase(''); return; }
  if (t.id === 'dShow') {
    if (!curMsgs.length) { toast('이 건에 연결된 대화가 없습니다', 'warn'); return; }
    var srchOn = !!($('fWho').value || $('fKw').value.trim());
    $('fUn').checked = false; $('fCand').checked = false; $('fWho').value = ''; $('fAll').checked = false;
    var inView = !srchOn && curMsgs.every(function(m){ return MSX[m.msgSeq]; });
    if (inView) { renderMsgs(); var el = document.querySelector('#tkMsgList .m.hl'); if (el) el.scrollIntoView({ block: 'center' }); return; }
    /* 불러 둔 기간 밖 — 이 건의 대화 날짜로 기간을 맞춰 다시 부른다 */
    $('fFr').value = dIso(curMsgs[0].dt); $('fTo').value = dIso(curMsgs[curMsgs.length - 1].dt); $('fKw').value = ''; $('fRoom').value = '';
    load().then(function(){ var el2 = document.querySelector('#tkMsgList .m.hl'); if (el2) el2.scrollIntoView({ block: 'center' }); });
    return;
  }
  if (t.id === 'dDel') delCase(cur);
};
/* 사진 — 파일 고르기 · 상세에 끌어다 놓기 · 붙여넣기(카톡에서 사진 「복사」 → Ctrl+V). 글 붙여넣기는 건드리지 않는다 */
$('tkPhFile').onchange = function(){ var f = Array.prototype.slice.call(this.files || []); this.value = ''; if (f.length) addPhotos(f); };
(function(){
  var d = $('tkDetail');
  function hasFiles(e){ var t = e.dataTransfer && e.dataTransfer.types; if (!t) return false; for (var i = 0; i < t.length; i++) if (t[i] === 'Files') return true; return false; }
  d.ondragover = function(e){ if (!hasFiles(e)) return; e.preventDefault(); d.className = 'detail over'; };
  d.ondragleave = function(){ d.className = 'detail'; };
  d.ondrop = function(e){ if (!hasFiles(e)) return; e.preventDefault(); d.className = 'detail'; takeAny(e.dataTransfer.files, false); };
})();
document.addEventListener('paste', function(e){
  var it = e.clipboardData && e.clipboardData.items, fs = [];
  if (!it) return;
  for (var i = 0; i < it.length; i++) if (it[i].kind === 'file' && /^image\//.test(it[i].type)) { var f = it[i].getAsFile(); if (f) fs.push(f); }
  if (fs.length) {   /* 붙여넣기 칸 안에서 붙였으면 «담아 두기» — 열린 건이 있어도 그 건에 바로 붙이지 않는다 */
    e.preventDefault(); var ab = document.activeElement;
    takePhotos(fs, !!(ab && ab.closest && ab.closest('#tkPasteBox'))); return;
  }
  /* 글 (2026-12-03 「카톡 공유로 자료 가져오는 방법」) — 입력 칸 밖에서 붙였고 PC 카톡 대화 꼴([이름] [오전 9:12] 내용)이면
     「붙여넣기로 넣기」 칸을 열어 채워 준다. 복사한 글에는 날짜가 없어 바로 넣지 않는다 — 날짜를 보고 [넣기]를 누른다 */
  var a = document.activeElement, tg = a && a.tagName;
  if (tg === 'INPUT' || tg === 'TEXTAREA' || tg === 'SELECT') return;
  var tx = e.clipboardData.getData('text/plain') || '';
  if (!tx.trim() || !parseTalk(tx, '', d8(ymd(new Date()))).list.length) return;
  e.preventDefault();
  $('tkPasteBox').style.display = 'block';
  if (!$('tkPDt').value) $('tkPDt').value = ymd(new Date());
  $('tkPTxt').value = tx; $('tkPTxt').focus();
  impMsg('📋 카톡에서 복사한 대화를 붙여넣기 칸에 넣었습니다 — 대화 날짜를 확인하고 [넣기]를 누르세요.');
});
/* 문서 — 파일 고르기 */
$('tkDocFile').onchange = function(){ var f = Array.prototype.slice.call(this.files || []); this.value = ''; if (f.length) takeAny(f, false); };
/* 받은 파일 폴더 */
$('tkFoldPick').onclick = function(){
  var pk;
  try { pk = window.showDirectoryPicker({ id: 'konetTalk', mode: 'read', startIn: 'documents' }); } catch (e) { fail(e); return; }
  pk.then(function(h){
    FOLD.h = h; FOLD.nm = h.name || ''; FOLD.state = 'ok'; FOLD.sel = {}; FOLD.files = [];
    kv('put', h).catch(function(){ toast('폴더를 기억해 두지 못했습니다 — 화면을 새로 열면 다시 연결해야 합니다', 'warn'); });
    toast('「' + FOLD.nm + '」 폴더를 연결했습니다');
    return foldScan();
  }).catch(function(e){ if (e && e.name === 'AbortError') return; fail(e); });
};
$('tkFoldGrant').onclick = function(){
  if (!FOLD.h) return;
  FOLD.h.requestPermission({ mode: 'read' }).then(function(p){
    if (p !== 'granted') { toast('폴더 읽기를 허용하지 않았습니다', 'warn'); return; }
    FOLD.state = 'ok'; return foldScan();
  }).catch(fail);
};
$('tkFoldOff').onclick = function(){
  FOLD.h = null; FOLD.nm = ''; FOLD.state = 'none'; FOLD.files = []; FOLD.sel = {}; FOLD.err = '';
  kv('del').catch(function(){});
  renderFold(); toast('폴더 연결을 끊었습니다 — 이미 가져온 자료는 그대로 있습니다');
};
$('tkFoldScan').onclick = function(){ foldScan(); };
$('tkFoldDays').onchange = function(){ foldScan(); };
$('tkFoldAll').onchange = renderFold;
$('tkFoldList').onchange = function(e){
  var i = e.target && e.target.getAttribute ? e.target.getAttribute('data-fi') : null; if (i == null) return;
  var x = (FOLD.view || [])[+i]; if (!x) return;
  if (e.target.checked) FOLD.sel[x.key] = 1; else delete FOLD.sel[x.key];
  $('tkFoldCnt').textContent = foldSelCnt(); foldSelLabel();
};
$('tkFoldSelAll').onclick = function(){
  var can = (FOLD.view || []).filter(function(x){ return x.kind !== 'etc'; });   /* 보이는 것은 모두 — 「가져온 것도 보기」로 보이는 회색 줄도 (2026-12-03 「모두 고르기 안됨」 : 가져온 것만 보일 때 아무것도 체크되지 않았다) */
  var allOn = can.length && can.every(function(x){ return FOLD.sel[x.key]; });
  FOLD.sel = {}; if (!allOn) can.forEach(function(x){ FOLD.sel[x.key] = 1; });
  renderFold();
};
$('tkFoldHide').onclick = function(){
  var keys = (FOLD.view || []).filter(function(x){ return FOLD.sel[x.key]; }).map(function(x){ return x.key; });
  if (!keys.length) { toast('숨길 파일을 골라 주세요', 'warn'); return; }
  foldDoneAdd(keys); FOLD.sel = {}; renderFold();
  toast(keys.length + '개를 가져오지 않고 목록에서 뺐습니다 — 「가져온 것도 보기」를 켜면 다시 보입니다 (PC 의 파일은 그대로)');
};
$('tkFoldGo').onclick = foldGo;
window.addEventListener('focus', function(){ foldAuto(); });
document.addEventListener('visibilitychange', function(){ foldAuto(); });
setInterval(function(){ foldAuto(10000); }, 30000);   /* 셸이 이 화면을 숨겨 둔 동안(너비 0)에는 읽지 않는다 */
$('tkPvImg').onclick = pvHide; $('tkPvClose').onclick = pvHide;
$('tkPv').onclick = function(e){ if (e.target === this) pvHide(); };
$('tkPvPrev').onclick = function(){ pvShow(pvI - 1); }; $('tkPvNext').onclick = function(){ pvShow(pvI + 1); };
document.addEventListener('keydown', function(e){
  if (pvI < 0) return;
  if (e.key === 'Escape') pvHide(); else if (e.key === 'ArrowLeft') pvShow(pvI - 1); else if (e.key === 'ArrowRight') pvShow(pvI + 1);
});

/* ───────── 거래처 고르는 작은 창 (2026-12-04 사용자 「거래처 팝업 조금 작게 하고 팝업 상단에 검색 기능」 · 「표시 위치에서 팝업되게」) ─────────
   브라우저 기본 목록(datalist)은 크기를 못 줄이고 검색 칸도 못 넣는다 → 직접 그린다. 거래처 칸 «오른쪽 끝 바로 아래»에 뜬다(사용자가 표시한 자리).
   거래처 칸에 직접 쳐도 걸러지고(전과 같다), 창 맨 위 검색 칸에 쳐도 걸러진다 — 검색 칸은 거래처 칸의 글을 건드리지 않는다.
   마스터에 없는 이름을 그대로 적어 두는 것도 전과 같다(고르지 않고 닫으면 친 글이 남는다) */
var CP = { el: null, kw: '', hi: -1, list: [] };
function custPopOn(){ return !!(CP && CP.el && CP.el.style.display === 'block'); }
function custPopHide(){ if (CP && CP.el) CP.el.style.display = 'none'; }
function custPopEl(){
  if (CP.el) return CP.el;
  var e = document.createElement('div'); e.id = 'tkCustPop';
  e.innerHTML = '<div class="q"><span>🔍</span><input id="tkCustQ" maxlength="50" autocomplete="off" placeholder="거래처 검색 — 띄어 쓰면 모두 들어간 것"><span class="cl" id="tkCustX" title="닫기 (Esc)">✕</span></div>'
    + '<div class="ls" id="tkCustLs"></div><div class="ft" id="tkCustFt"></div>';
  document.body.appendChild(e);
  e.addEventListener('mousedown', function(ev){
    var t = ev.target.closest ? ev.target.closest('.it') : null;
    if (t) { ev.preventDefault(); custPopPick(CP.list[+t.getAttribute('data-i')]); return; }
    if (ev.target.id === 'tkCustX') { ev.preventDefault(); custPopHide(); }
  });
  $('tkCustQ').oninput = function(){ CP.kw = this.value; CP.hi = -1; custPopDraw(); };
  $('tkCustQ').onkeydown = custPopKey;
  CP.el = e; return e;
}
function custPopPlace(){
  var inp = $('dCust'), e = CP.el; if (!inp || !e) return;
  var r = inp.getBoundingClientRect(), w = Math.min(280, Math.max(200, r.width)), h = e.offsetHeight;
  e.style.width = w + 'px';
  e.style.left = Math.max(4, r.right - w) + 'px';
  e.style.top = ((r.bottom + 2 + h > window.innerHeight && r.top - 2 - h > 0) ? (r.top - 2 - h) : (r.bottom + 2)) + 'px';
}
function custPopDraw(){
  var ws = String(CP.kw || '').toLowerCase().split(' ').filter(function(x){ return x; });
  var curNm = $('dCust') ? $('dCust').value.trim() : '', h = '', n = 0, MAX = 500;
  CP.list = [];
  VEND.forEach(function(v){
    var nm = String(v.custNm || ''); if (!nm) return;
    var a = nm.toLowerCase(), b = a.split(' ').join('');   /* 이름으로만 찾는다(띄어쓰기는 있어도 없어도) */
    for (var i = 0; i < ws.length; i++) if (a.indexOf(ws[i]) < 0 && b.indexOf(ws[i]) < 0) return;
    n++; if (CP.list.length < MAX) CP.list.push(v);
  });
  if (CP.hi >= CP.list.length) CP.hi = CP.list.length - 1;
  CP.list.forEach(function(v, i){
    h += '<div class="it' + (v.custNm === curNm ? ' cur' : '') + (i === CP.hi ? ' on' : '') + '" data-i="' + i + '" title="' + esc(v.custNm + ' (' + (v.custCd || '') + ')') + '">' + esc(v.custNm) + '</div>';
  });
  $('tkCustLs').innerHTML = h || '<div class="no">' + (VEND.length ? '찾는 거래처가 없습니다' : '거래처 목록이 없습니다') + '</div>';
  $('tkCustFt').textContent = (ws.length ? '찾은 거래처 ' : '거래처 ') + n.toLocaleString() + '곳' + (n > MAX ? ' · 앞의 ' + MAX + '곳만 보입니다(더 치면 좁혀집니다)' : '');
  custPopPlace();
}
function custPopOpen(kw){
  if (!$('dCust')) return;
  var e = custPopEl(), ls;
  CP.kw = kw || ''; CP.hi = -1; $('tkCustQ').value = CP.kw;
  e.style.display = 'block';
  custPopDraw();
  ls = $('tkCustLs'); ls.scrollTop = 0;
  var c = ls.querySelector('.it.cur'); if (c) ls.scrollTop = Math.max(0, c.offsetTop - ls.offsetTop - 52);   /* 지금 들어 있는 거래처가 보이게 */
}
function custPopHi(){
  var ls = $('tkCustLs'), its = ls.querySelectorAll('.it'), i, c, top;
  for (i = 0; i < its.length; i++) { if (i === CP.hi) its[i].classList.add('on'); else its[i].classList.remove('on'); }
  c = its[CP.hi]; if (!c) return;
  top = c.offsetTop - ls.offsetTop;
  if (top < ls.scrollTop) ls.scrollTop = top; else if (top + c.offsetHeight > ls.scrollTop + ls.clientHeight) ls.scrollTop = top + c.offsetHeight - ls.clientHeight;
}
function custPopPick(v){
  var inp = $('dCust'); if (!v) return;
  if (inp) inp.value = v.custNm;
  custPopHide();
  if (inp) inp.focus();
}
/* 거래처 칸 · 검색 칸이 같이 쓰는 글쇠 — ↑↓ 고르기 · Enter 넣기 · Esc 닫기. 한글을 조합하는 중의 Enter 는 건드리지 않는다 */
function custPopKey(ev){
  var k = ev.key, open = custPopOn(), inQ = (ev.target.id === 'tkCustQ'), v;
  if (ev.isComposing) return;
  if (k === 'Escape') { if (open) { ev.preventDefault(); ev.stopPropagation(); custPopHide(); if (inQ && $('dCust')) $('dCust').focus(); } return; }
  if (k === 'ArrowDown' || k === 'ArrowUp') {
    ev.preventDefault();
    if (!open) { custPopOpen(''); return; }
    if (!CP.list.length) return;
    CP.hi = (k === 'ArrowDown') ? Math.min(CP.list.length - 1, CP.hi + 1) : Math.max(0, CP.hi - 1);
    custPopHi(); return;
  }
  if (k === 'Enter' && open) {
    ev.preventDefault();
    v = CP.hi >= 0 ? CP.list[CP.hi] : (CP.list.length === 1 ? CP.list[0] : null);
    if (v) custPopPick(v); else if (!inQ) custPopHide();
    return;
  }
  if (k === 'Tab' && open) custPopHide();
}
$('tkDetail').addEventListener('mousedown', function(ev){ if (ev.target.id === 'dCust' && !custPopOn()) custPopOpen(''); });
$('tkDetail').addEventListener('input', function(ev){ if (ev.target.id === 'dCust') custPopOpen(ev.target.value.trim()); });
$('tkDetail').addEventListener('keydown', function(ev){ if (ev.target.id === 'dCust') custPopKey(ev); });
document.addEventListener('mousedown', function(ev){ if (custPopOn() && !CP.el.contains(ev.target) && ev.target.id !== 'dCust') custPopHide(); });
document.addEventListener('scroll', function(ev){ if (custPopOn() && !CP.el.contains(ev.target)) custPopHide(); }, true);   /* 화면이 밀리면 창이 칸에서 떨어진다 → 닫는다(목록 안 스크롤은 그대로) */
window.addEventListener('resize', custPopHide);
window.addEventListener('blur', function(){ if (document.activeElement && document.activeElement.id === 'tkCustQ') return; custPopHide(); });

/* ───────── 시작 ───────── */
(function(){
  var t = new Date(), f = new Date(); f.setDate(f.getDate() - 6);
  $('fFr').value = ymd(f); $('fTo').value = ymd(t);
  try { $('tkMe').value = localStorage.getItem('konetTalkMe') || ''; } catch (e) {}
  renderCases(); renderDetail(); foldInit();
  pj('/talk/init.do', {}).then(function(j){
    VEND = j.vendors || []; ROOMS = j.rooms || []; ME = j.me || '';
    buildVendKeys();
    if (j.noTable) { $('tkNoTable').style.display = 'block'; fillFilters(); renderAll(); return; }
    /* 처음 열었을 때 최근 7일에 대화가 없으면, 가장 최근에 올린 날을 끝으로 7일을 보여 준다 */
    var mx = ''; ROOMS.forEach(function(r){ if (r.maxDt > mx) mx = r.maxDt; });
    if (mx && mx < d8($('fFr').value)) { $('fTo').value = dIso(mx); $('fFr').value = dIso(addDays(mx, -6)); }
    /* 카톡 카드의 [건 보기](/talk/board.do?c=번호)로 들어왔으면 그 건을 바로 연다 — 셸 안(iframe)에서는 주소에 c 가 없다 */
    var qc = +((/[?&]c=([0-9]+)/.exec(location.search) || [])[1] || 0);
    return load().then(function(){
      if (!qc) return;
      return openCase(qc, false).then(function(){ if (cur === qc) $('tkDetail').scrollIntoView({ block: 'start' }); });
    });
  }).catch(function(e){ $('tkMsgList').innerHTML = '<div class="msg0">⚠ ' + esc(e.message || e) + '</div>'; });
})();
/* 셸이 이 화면을 다시 보일 때 — 다른 사람이 바꾼 건 상태를 다시 읽는다(올리는 중에는 건드리지 않는다) */
window.konetShown = function(){ if (!busy) load(); foldAuto(); };
window._talkParse = parseTalk;   /* 점검용 */
})();
</script>
