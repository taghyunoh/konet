<%@ page contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c"      uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form"   uri="http://www.springframework.org/tags/form" %>
<%@ taglib prefix="ui"     uri="http://egovframework.gov/ctl/ui"%>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags"%>  
<%@ page import = "java.util.*" %>
<%
  /* ── 로그인 화면 색 (2026-12-08 「두가지 만들고 설정에서 바꿀수있게」 · 「DB 설정」) ──
     노랑(yellow · 처음 값) / 파랑(blue) 두 가지. 고르는 곳 = 기준정보관리 ▸ 회사 정보 수정 ▸ ⚙ 기능 ▸ 화면 ▸ 「로그인 화면 색」
     → 회사 설정(TBL_COMP_SET.SET_JSON 의 func.loginTheme)에 저장된다. 어느 PC·브라우저에서 열어도 같다.
     · 로그인 전이라 세션에 회사가 없다 → 기본 회사(1298667271 — UserServiceImpl.compSetInt 와 같은 값)의 설정을 읽는다.
     · 자바를 안 고치려고 JSP 가 서비스 빈을 직접 꺼낸다(컨트롤러 여러 곳이 이 JSP 를 돌려준다 — /konet.do · /main.do 미로그인 · iframe 조각들).
     · 못 읽으면 노랑. 주소에 ?theme=blue|yellow 를 붙이면 저장 없이 그 색으로 본다(설정 화면의 [미리보기]가 쓴다). */
  String lgTheme = "yellow";
  try {
    org.springframework.web.context.WebApplicationContext lgAc =
        org.springframework.web.context.support.WebApplicationContextUtils.getWebApplicationContext(application);
    if (lgAc != null) {
      Map<String,Object> lgP = new HashMap<String,Object>(); lgP.put("compCd", "1298667271");
      String lgJs = lgAc.getBean(egovframework.konet.user.service.UserService.class).selectCompSetJson(lgP);
      if (lgJs != null && java.util.regex.Pattern.compile("\"loginTheme\"\\s*:\\s*\"blue\"").matcher(lgJs).find()) lgTheme = "blue";
    }
  } catch (Exception lgEx) { /* 설정을 못 읽으면 노랑 */ }
  String lgPv = request.getParameter("theme");
  if ("blue".equals(lgPv) || "yellow".equals(lgPv)) lgTheme = lgPv;
%>
<!DOCTYPE html>
<html class="lg-<%= lgTheme %>">

 <head>
  <meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" /> 
<!-- Bootstrap CSS -->
<link href="${pageContext.request.contextPath}/bootstrap/css/bootstrap.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/asset/css/common.css" rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/login.css" rel="stylesheet">
<style>
  /* ───────────────────────────────────────────────────────
     로그인 박스 — 모든 컨텐츠가 좌측 흰박스 안에 들어오게 강하게 압축
  ─────────────────────────────────────────────────────── */
  
  #login .login-box {
    display: flex !important;
    align-items: stretch !important;
    height: 520px !important;       /* login.css 의 400 → 520 (전체 박스 살짝 더 크게) */
    min-width: 0;                    /* 기존 880 제거 — max-width 가 적용되도록 */
    max-width: 540px;                /* 전체 박스 폭 제한 → 폼이 우측으로 과하게 늘어나지 않게 */
    width: 100%;
    margin: 0 auto;                  /* 가운데 정렬 */
    box-sizing: border-box;
  }
  
  #login .login-wrap {
    flex: 1 1 auto;
    display: flex;
    flex-direction: column;
    justify-content: center;       /* 컨텐츠를 박스 세로 중앙에 위치 */
    padding: 30px 22px !important; /* 좌우 18→22 (살짝 여유), 위아래 22→30 (상하 더 시원하게) */
    margin: 0 !important;           /* login.css 의 margin:0 50px 좌우 50px 빈공간 제거 */
    box-sizing: border-box;
    overflow: hidden;               /* 박스 밖으로 절대 안 나가게 */
  }
  #login .img-wrap {
    flex: 0 0 auto;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 0 8px;                  /* 이미지 좌우 살짝 여유 — 박스 가장자리에 붙지 않게 */
  }
  #login .img-wrap img {
    max-height: 100%;
    height: auto;
    max-width: 100%;                 /* 박스가 커져도 비율 유지하며 함께 커지도록 */
  }

  /* 박스 520px 에 맞춰 내부 컨텐츠 균형 — 충분한 간격으로 안정감 있게 */
  #login .login-wrap h1 {
    font-size: 30px !important;
    line-height: 1.25;
    margin: 0 0 22px 0;
    color: #1976d2;
    font-weight: 800;
    text-align: center;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;                       /* 로고와 제목 사이 간격 */
    transform: translateX(-22px);    /* 제목 줄(로고+텍스트) 살짝 왼쪽으로 이동 */
  }
  #login .login-wrap h1 .title-logo {  /* 제목 좌측 코네트 로고 */
    height: 72px;
    width: auto;
    flex: 0 0 auto;
  }
  #login .login-wrap .mb-3 {         /* "처음 방문하셨나요?" 배너 */
    margin-bottom: 16px !important;
    padding: 9px !important;
    font-size: 14px;
  }
  #login .login-wrap .id-box {
    margin-top: 4px;
  }
  #login .login-wrap .id-box h2 {    /* "로그인" 소제목 */
    font-size: 16px !important;
    margin: 6px 0 10px 0;
  }
  #login .login-wrap input.form-control {
    padding-top: 9px;
    padding-bottom: 9px;
    font-size: 14px;
    margin-top: 8px !important;
  }
  #login .login-wrap .id-box > div[style*="font-size:12px"] {  /* 안내문구 (※) */
    margin-top: 10px !important;
    font-size: 13px !important;
    line-height: 1.5;
  }
  #login .login-wrap .form-check {   /* 아이디 저장 */
    margin-top: 18px !important;
    margin-bottom: 4px;
    font-size: 14px;
  }
  #login .login-wrap .btn-primary.btn-lg {  /* 로그인 버튼 — 큼직하게 */
    padding-top: 13px;
    padding-bottom: 13px;
    margin-top: 10px !important;
    font-size: 16px;
    font-weight: 600;
  }
  #login .login-wrap .set-btn-box {  /* 비밀번호 초기화/변경 — 두 버튼이 가로폭 꽉 채우게 */
    margin-top: 14px;
    gap: 12px;
  }
  #login .login-wrap .set-btn-box .btn {
    flex: 1 1 0;        /* 가용 공간 균등 분할 — 두 버튼이 함께 폭 확장 */
    padding-top: 9px;
    padding-bottom: 9px;
    font-size: 16px;
  }
  /* 토스트·확인모달 스타일은 공통 ui-message.js 가 자동 주입 */
</style>
<!-- 부트스트랩 js -->
<script src="${pageContext.request.contextPath}/bootstrap/js/bootstrap.bundle.js"></script>
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script>
<script type="text/javascript" src='${pageContext.request.contextPath}/js/jqgrid_common.js'></script>
<script type="text/javascript" src='${pageContext.request.contextPath}/js/common.js'></script>
<script type="text/javascript" src='${pageContext.request.contextPath}/asset/js/ui-message.js'></script>
<title>로그인</title>
<script type="text/javaScript">
/*  Main Grid  *//*서브그리드 필요*/

// ID 저장 키 (localStorage)
var SAVED_USER_ID_KEY = "sejong_saved_user_id";
var SAVED_COMP_CD_KEY = "sejong_saved_comp_cd";   // 사업장기호(회사코드) 저장

$(document).ready(function(){
	// 저장된 ID 복원
	try {
		var savedId   = localStorage.getItem(SAVED_USER_ID_KEY);
		var savedComp = localStorage.getItem(SAVED_COMP_CD_KEY);
		if (savedComp) { $("#compCd").val(savedComp); }
		if (savedId) {
			$("#userId").val(savedId);
			$("#save_id").prop("checked", true);
			$("#userPw").focus();   // 사업장기호·ID 자동입력 → 비밀번호 포커스
		} else if (savedComp) {
			$("#userId").focus();   // 사업장기호만 있으면 ID로 포커스
		} else {
			$("#compCd").focus();
		}
	} catch (e) {
		// localStorage 미지원/차단 시 무시
		$("#compCd").focus();
	}
});

// ID 저장 체크박스 처리 (체크 해제 즉시 저장값 삭제)
function fnSaveIdToggle(){
	try {
		if (!$("#save_id").is(":checked")) {
			localStorage.removeItem(SAVED_USER_ID_KEY);
			localStorage.removeItem(SAVED_COMP_CD_KEY);
		}
	} catch (e) {}
}

// _toast / _alertBox 는 공통 /asset/js/ui-message.js 에서 제공
// ui-message.js 미로딩(404 등) 대비 안전망 — 로드되면 자동 스킵
if (typeof window._toast !== 'function') { window._toast = function(m){ alert(String(m).replace(/<br\s*\/?>/gi,'\n').replace(/<[^>]*>/g,'')); }; }
if (typeof window._alertBox !== 'function') { window._alertBox = function(m,o){ o=o||{}; alert(String(m).replace(/<br\s*\/?>/gi,'\n').replace(/<[^>]*>/g,'')); if(o.onOk)o.onOk(); }; }
function loginproc2(){
	var comp = $.trim($("#compCd").val());
	var id   = $.trim($("#userId").val());
	var pw   = $("#userPw").val();
	if (!comp) { _alertBox("회사코드를 입력하세요.", {icon:'⚠️', onOk:function(){ $("#compCd").focus(); }}); return; }
	if (!id)   { _alertBox("아이디를 입력하세요.",   {icon:'⚠️', onOk:function(){ $("#userId").focus(); }}); return; }
	if (!pw)   { _alertBox("비밀번호를 입력하세요.", {icon:'⚠️', onOk:function(){ $("#userPw").focus(); }}); return; }

	// KOLGSDB 로그인: COMP_CD + USER_ID + 비밀번호 (form 파라미터 → @ModelAttribute UserDTO)
	$.ajax({
		type: "post",
		url:  CommonUtil.getContextPath() + "/user/loginChk.do",
		data: { compCd: comp, userId: id, passWd: pw },
		dataType: "json",
		success: function(data) {
			if (data.error_code !== "00000") {
				_alertBox(data.error_mess || "로그인 실패", {icon:'❌', okColor:'red', onOk:function(){ $("#userId").focus(); }});
				return;
			}
			// ID 저장 (성공 후에만)
			try {
				if ($("#save_id").is(":checked")) {
					localStorage.setItem(SAVED_USER_ID_KEY, id);
					localStorage.setItem(SAVED_COMP_CD_KEY, comp);
				} else {
					localStorage.removeItem(SAVED_USER_ID_KEY);
					localStorage.removeItem(SAVED_COMP_CD_KEY);
				}
			} catch (e) {}
			/* 방금 로그인했다는 표식 (2026-11-19) — 메인 화면(asset/js/emp-badge.js ⑤)이 읽자마자 지우고, 총괄관리자면 「대표자 일정 — 오늘부터 일주일」 요약 창을 한 번 띄운다 */
			try { sessionStorage.setItem('konetJustLogin', '1'); } catch (e) {}
			location.href = CommonUtil.getContextPath() + "/main.do";
		},
		error: function(){ _alertBox("로그인 요청 중 오류가 발생했습니다.", {icon:'❌', okColor:'red'}); }
	});
}
function logout(){
	$.ajax( {
		type : "post",
		url : CommonUtil.getContextPath() + "/com/loginOut.do",
		dataType : "json",
		success : function(data) {
		}
		})
		location.reload();		
}

function hitEnterKey(e){
	
	  if(e.keyCode == 13){ 
		loginproc2();
	  }else{
	   	e.keyCode == 0;
	  	return;
	  }
}  

function fnPwdChange(){ 
	
	var popupwidth = '550';
	var popupheight = '400';  
	var url = CommonUtil.getContextPath() + "/popup/pwdchg.do";   
	 		
	var LeftPosition = (screen.width-popupwidth)/2;
	var TopPosition  = (screen.height-popupheight)/2; 
	var oPopup = window.open(url,"비밀번호변경","width="+popupwidth+",height="+popupheight+",top="+TopPosition+",left="+LeftPosition+", scrollbars=no");
	if(oPopup){oPopup.focus();}
	   
}

//비밀번호 초기화
function fnPwdClear(){ 

	var popupwidth = '550';
	var popupheight = '400'; 
	var url = "";  

	url = CommonUtil.getContextPath() + "/popup/pwdclear.do";
	 		
 	var LeftPosition = (screen.width-popupwidth)/2;
	var TopPosition  = (screen.height-popupheight)/2;

	var oPopup = window.open(url,"비밀번호변경","width="+popupwidth+",height="+popupheight+",top="+TopPosition+",left="+LeftPosition+", scrollbars=no");
	if(oPopup){oPopup.focus();}
   
}
</script>

<%-- ★[2026-08-20] 로그인 화면을 **다른 화면과 같은 콘셉**으로 (요청 「로그인화면 콘셉에 맞게」).
     종전에는 제목·로그인 단추가 **파랑(#1976d2)** 이라 업무화면(청록 #137a6c)과 따로 놀았다 —
     같은 프로그램인데 문을 열면 색이 바뀌었다.
     ★고친 것은 **색·글자체·모서리·초점 표시**뿐이다 — 배치·문구·동작은 그대로 두었다.
     ★부트스트랩 기본값을 덮어야 해서 `!important` 를 쓴다(이 화면은 bootstrap.css 를 통째로 싣는다).
     ⚠되돌리려면 이 블록만 지우면 된다. --%>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<style>
  /* 글자체 — 업무화면과 같은 것. 못 받으면 맑은 고딕으로 조용히 내려간다.
     ⚠**`#login *` 로 안쪽까지 덮어야 한다** — `reset.css` 가 `h1,h2,p,label…` 을 낱개로 잡아
       「Noto Sans KR」 을 박아 두어서, 바깥(#login)에만 걸면 제목·라벨이 안 바뀐다(2026-08-20 실측). */
  #login, #login *{
    font-family:'Pretendard Variable',Pretendard,'맑은 고딕','Malgun Gothic',system-ui,sans-serif;
  }
  /* 제목 — 파랑 → 청록. 로고는 그대로 둔다(회사 표시라 색을 바꾸지 않는다) */
  #login .login-wrap h1{ color:#0e6657 !important; letter-spacing:-.02em; }
  #login .login-wrap .id-box h2{ color:#37475a !important; font-weight:600; }

  /* 입력칸 — 업무화면 규칙(모서리 8 · 한 겹 테두리 · 초점은 청록 링 하나) */
  #login .login-wrap input.form-control{
    height:46px !important; border:1px solid #cfd9e2 !important; border-radius:8px !important;
    padding:0 13px !important; font-size:15px !important; color:#1f2a37 !important;
    background:#fff !important; box-shadow:none !important;
    transition:border-color .12s, box-shadow .12s;
  }
  #login .login-wrap input.form-control:focus{
    border-color:#137a6c !important; box-shadow:0 0 0 3px rgba(19,122,108,.14) !important;
  }
  #login .login-wrap input.form-control::placeholder{ color:#9aa7b3; }

  /* 로그인 단추 — 이 화면의 **주된 작업 하나**만 채운 색(화면 규칙 3) */
  #login .login-wrap .btn-primary.btn-lg{
    background:#137a6c !important; border-color:#137a6c !important; color:#fff !important;
    border-radius:8px !important; text-decoration:none !important; letter-spacing:.01em;
  }
  #login .login-wrap .btn-primary.btn-lg:hover{ background:#0e6657 !important; border-color:#0e6657 !important; }
  #login .login-wrap .btn-primary.btn-lg:focus{ box-shadow:0 0 0 3px rgba(19,122,108,.22) !important; }

  /* 나머지 단추 — 테두리만(주된 작업과 헷갈리지 않게) */
  #login .login-wrap .set-btn-box .btn{
    border-radius:8px !important; border-color:#cfd9e2 !important; color:#37475a !important;
    background:#fff !important; font-weight:500 !important;
  }
  #login .login-wrap .set-btn-box .btn:hover{ border-color:#137a6c !important; color:#0e6657 !important; }

  /* 아이디 저장 체크 — 청록으로 */
  #login .form-check-input:checked{ background-color:#137a6c !important; border-color:#137a6c !important; }
  #login .form-check-input:focus{ box-shadow:0 0 0 3px rgba(19,122,108,.14) !important; border-color:#137a6c !important; }

  /* ── 배경 사진 = 좌우 두 장 (2026-11-07 사용자 「배경을 좌우 두 장으로」 — 왼쪽 ③ 어두운 창고 랙(CHUTTERSNAP) · 오른쪽 ① 파란 선반 창고(Jacques Dillies). Unsplash · 무료, 출처 표기 불요)
       사진은 asset/img/login-bg-dark.jpg(③ 1600×1065 · 327KB) · login-bg.jpg(① 2800×975 · 786KB) 로 프로젝트 안에 둔다(외부 링크 X — 사내망에서도 뜬다). 바꾸려면 같은 이름으로 덮어쓰면 된다.
       body:before = 왼쪽 반(③) · body:after = 오른쪽 반(①) — 각각 제 반쪽을 cover 로 채우고 그 위에 청록 그라데이션 덮개(.42/.30/.45)를 같은 배경 안에 얹는다(사진이 안 받아지면 덮개 색만 남아 깨지지 않는다).
       한 장으로 되돌리려면 : body 배경에 사진을 걸고 before 를 덮개만(inset:0)·after 를 지운다(같은 날 ①→③→①→두 장 왕복 — CLAUDE.md 참고).
       ⚠login.css 가 body 배경색을 변수로 박아 두어 !important 가 필요하다. ⚠되돌리려면 이 블록만 지우면 된다. */
  body{ background:#0e2b27 !important; min-height:100vh; }
  body:before, body:after{ content:""; position:fixed; top:0; bottom:0; width:50%; z-index:0; pointer-events:none; background-repeat:no-repeat; background-position:center; background-size:cover; }
  body:before{ left:0;
    background-image:linear-gradient(135deg, rgba(14,102,87,.42) 0%, rgba(11,60,52,.30) 55%, rgba(8,32,29,.45) 100%), url('${pageContext.request.contextPath}/asset/img/login-bg-dark.jpg');
    border-right:1px solid rgba(255,255,255,.18); box-sizing:border-box; }   /* 가운데 이음새 가는 선 */
  body:after{ right:0;
    background-image:linear-gradient(135deg, rgba(14,102,87,.42) 0%, rgba(11,60,52,.30) 55%, rgba(8,32,29,.45) 100%), url('${pageContext.request.contextPath}/asset/img/login-bg.jpg'); }
  #login.container{ background:transparent !important; }   /* login.css 가 #login.container(100vw×100vh)에 파란 바탕을 깔아 body 사진을 덮는다 — 투명으로 */
  /* 2026-11-07 「스크롤이 되면 하단 보이는 현상 — 스크롤 안 되게」 : #login.container 가 100vh 인데 그 밑에 바닥글(#footer)이 붙어 문서가 세로로 넘쳐 스크롤이 생기고, 내리면 사진 밖 흰 띠(바닥글 바탕)가 보였다.
     ⇒ 바닥글을 사진 위 맨 아래 <고정>(fixed) 으로 띄우고 문서 스크롤을 막는다. 아주 낮은 창(620px 미만)에서는 카드가 잘리지 않게 스크롤을 다시 허용 */
  html, body{ height:100%; overflow:hidden !important; }
  #login{ position:relative; z-index:1; }
  #footer{ position:fixed; left:0; right:0; bottom:0; z-index:1; margin:0; padding:8px 0; background:transparent !important; }
  @media (max-height:620px){ html, body{ overflow:auto !important; } #footer{ position:relative; } }
  #login .login-box{ box-shadow:0 18px 48px rgba(0,0,0,.38) !important; border-radius:12px; overflow:hidden; }
  #footer, #footer p{ color:rgba(230,241,238,.85) !important; text-shadow:0 1px 2px rgba(0,0,0,.4); }
  /* ══ [2026-12-08] 좌우 두 칸 로그인 카드 — 왼쪽 노란 그림 칸(.lg-side) · 오른쪽 입력 칸(.login-wrap) ══
     위 두 블록(크기 압축 · 청록 콘셉)의 규칙 위에 덮는다 — 같은 명시도라 **뒤에 있어야** 이긴다(이 블록을 앞으로 옮기지 말 것).
     되돌리려면 : 이 블록 + 마크업의 .lg-side · .lg-mbrand · .lg-title · .lg-f 를 걷고 h1(로고+제목)·h2「로그인」을 되살린다(git 이력). */
  #login .login-box{ height:600px !important; max-width:960px !important; width:calc(100vw - 48px); align-items:stretch !important; justify-content:flex-start !important; }
  /* 왼쪽 — 바탕색은 그림의 노랑(#FFB32C)과 같아 이음새가 없다. 그림은 아래에 붙이고 트럭(코네트 로고)이 가운데쯤 오게 */
  #login .lg-side{ flex:0 0 50%; min-width:0; box-sizing:border-box; padding:38px 40px 0; color:#1c1c1c;
    background:#FFB32C url('${pageContext.request.contextPath}/asset/img/login-side.png') 47% 100% / auto 196px no-repeat;
    display:flex; flex-direction:column; }
  #login .lg-brand{ display:flex; align-items:center; gap:12px; }
  #login .lg-logo{ flex:0 0 auto; background:#fff; border-radius:10px; padding:5px 9px 4px; box-shadow:0 2px 8px rgba(120,70,0,.18); line-height:0; }
  #login .lg-logo img{ height:40px; width:auto; display:block; }
  #login .lg-bn{ display:flex; flex-direction:column; line-height:1.25; min-width:0; }
  #login .lg-bn b{ font-size:18px; font-weight:800; letter-spacing:-.02em; color:#1c1c1c; white-space:nowrap; }
  #login .lg-bn i{ font-style:normal; font-size:12px; color:rgba(40,28,0,.72); letter-spacing:.01em; }
  #login .lg-tag{ margin-top:44px; font-size:28px; font-weight:800; line-height:1.34; letter-spacing:-.03em; color:#161616; word-break:keep-all; }
  #login .lg-pts{ list-style:none; margin:22px 0 0; padding:0; }
  #login .lg-pts li{ position:relative; padding-left:16px; margin-top:9px; font-size:14.5px; font-weight:500; color:#2b2206; letter-spacing:-.01em; word-break:keep-all; }
  #login .lg-pts li:before{ content:""; position:absolute; left:2px; top:.56em; width:6px; height:6px; border-radius:50%; background:#21376C; }   /* 점 = 로고의 남색 */
  /* 오른쪽 */
  #login .login-wrap{ flex:1 1 0 !important; min-width:0; padding:0 56px !important; align-items:stretch !important; gap:0 !important; background:#fff; }
  #login .lg-mbrand{ display:none; }
  #login .lg-title{ font-size:30px; font-weight:800; color:#16202b; letter-spacing:-.03em; margin:0 0 18px; }
  #login .lg-f{ margin-top:13px; position:relative; }
  #login .lg-f label{ display:block; font-size:13.5px; font-weight:500; color:#5b6877; margin:0 0 6px 1px; }
  #login .login-wrap .lg-f input.form-control{ margin-top:0 !important; padding:0 13px 0 40px !important; }
  /* 칸 안 아이콘 = 입력칸의 배경이 아니라 **감싸는 칸(.lg-f)의 :after** (2026-12-08 사용자 「비밀번호 칸 아이콘이 안 보여요」) —
     브라우저가 저장된 값을 자동으로 채우면(:-webkit-autofill) 입력칸의 background-image 를 지워 버려 아이콘이 사라졌다(작성자 CSS 로는 못 이긴다).
     입력칸 높이 46 · 아이콘 19 → 아래에서 13.5px. 입력칸 높이를 바꾸면 이 숫자도 같이 */
  #login .lg-f:after{ content:""; position:absolute; left:12px; bottom:13.5px; width:19px; height:19px; pointer-events:none;
    background-repeat:no-repeat; background-position:center; background-size:19px 19px; }
  #login .lg-f-comp:after{ background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%238a97a6' stroke-width='1.7' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M4 20V6l8-3v17'/%3E%3Cpath d='M12 9h8v11'/%3E%3Cpath d='M2 20h20'/%3E%3Cpath d='M7.5 9v.01M7.5 12.5v.01M7.5 16v.01M16 12.5v.01M16 16v.01'/%3E%3C/svg%3E"); }
  #login .lg-f-user:after{ background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%238a97a6' stroke-width='1.7' stroke-linecap='round' stroke-linejoin='round'%3E%3Ccircle cx='12' cy='8' r='4'/%3E%3Cpath d='M4 20c1.2-3.6 4.2-5.4 8-5.4s6.8 1.8 8 5.4'/%3E%3C/svg%3E"); }
  #login .lg-f-lock:after{ background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%238a97a6' stroke-width='1.7' stroke-linecap='round' stroke-linejoin='round'%3E%3Crect x='5' y='10.5' width='14' height='9.5' rx='2'/%3E%3Cpath d='M8 10.5V7.5a4 4 0 0 1 8 0v3'/%3E%3C/svg%3E"); }
  #login .login-wrap .form-check{ margin-top:16px !important; }
  #login .login-wrap .btn-primary.btn-lg{ margin-top:12px !important; height:50px; padding-top:0; padding-bottom:0; }
  /* 로그인 단추 = 옅은 파랑 바탕 + 파란 글자 + 가는 테두리 (2026-12-08 사용자 「이 색으로 변경」 — 홈택스 「다른 로그인 안내」 단추를 가리킴. 캡처에서 잰 값 : 바탕 #F6F9FF · 테두리 #DADDE5 · 글자 #3868B8 안팎)
     같은 날 청록 → 로고 남색(#21376C 채움) → 이 색. 남색 채움으로 되돌리려면 background·border-color 를 #21376C · color 를 #fff 로 */
  /* 로그인 단추 = 청록 채움 + 흰 굵은 글자 (2026-12-08 사용자가 보낸 단추 캡처 「이것으로 적용」 — 홀세일닥터 wholedoc.net/login.asp 의 로그인 단추 값을 그대로 잰 것 : 바탕 #4F969C · 테두리 #2F9FA8 · 둥글기 4px · 흰 글자 700). 바로 앞 판 = 홈택스 「다른 로그인 안내」 모양(#F7F9FF 바탕 · #BED0EF 테두리 · #236AEB 글자) */
  #login .login-wrap .btn-primary.btn-lg{ background:#4F969C !important; border:1px solid #2F9FA8 !important; color:#fff !important; font-weight:700 !important; border-radius:4px !important; letter-spacing:1px; box-shadow:none !important; }
  #login .login-wrap .btn-primary.btn-lg:hover{ background:#45888E !important; border-color:#2A8F97 !important; color:#fff !important; }
  #login .login-wrap .btn-primary.btn-lg:focus{ box-shadow:0 0 0 3px rgba(79,150,156,.28) !important; }
  /* 체크 · 입력칸 초점 · 작은 단추 hover 도 남색으로 (같은 날 「체크와 입력칸 테두리도 남색으로」) — 이 화면의 강조색은 이제 전부 로고 남색이다 */
  #login .login-wrap input.form-control:focus{ border-color:#21376C !important; box-shadow:0 0 0 3px rgba(33,55,108,.16) !important; }
  #login .form-check-input:checked{ background-color:#21376C !important; border-color:#21376C !important; }
  #login .form-check-input:focus{ box-shadow:0 0 0 3px rgba(33,55,108,.16) !important; border-color:#21376C !important; }
  #login .login-wrap .set-btn-box .btn:hover{ border-color:#21376C !important; color:#21376C !important; }
  #login .login-wrap .set-btn-box{ margin-top:14px; }
  #login .login-wrap .set-btn-box .btn{ font-size:14px; padding-top:8px; padding-bottom:8px; }
  /* 낮은 창 — 카드를 조금 낮추고, 더 낮으면(620px 미만) 스크롤을 풀어 준다(위 블록의 규칙과 한 묶음) */
  @media (max-height:700px){ #login .login-box{ height:540px !important; } #login .lg-side{ padding-top:28px; background-size:auto 170px; } #login .lg-tag{ margin-top:30px; font-size:25px; } #login .lg-pts{ margin-top:16px; } }
  @media (max-height:620px){ #login.container{ height:auto !important; min-height:100vh; padding:16px 0; box-sizing:border-box; } }
  /* 좁은 창 — 왼쪽 칸을 접고 입력 칸만(로고·이름은 입력 칸 위에 작게) */
  @media (max-width:860px){
    #login .login-box{ max-width:440px !important; height:auto !important; }
    #login .lg-side{ display:none; }
    #login .login-wrap{ padding:34px 28px 30px !important; }
    #login .lg-mbrand{ display:flex; align-items:center; gap:10px; margin-bottom:18px; }
    #login .lg-mbrand img{ height:46px; width:auto; } #login .lg-mbrand b{ font-size:19px; font-weight:800; color:#21376C; letter-spacing:-.02em; }
    #login .lg-title{ font-size:22px; margin-bottom:8px; }
  }

  /* ══ [2026-12-08] 파란 로그인 화면 (html.lg-blue) — 위의 노란 화면과 둘 중 하나. 고르는 곳·읽는 곳은 이 파일 맨 위 스크립틀릿 머리말 ══
     사용자 「로그인 배경색을 좌측(동그라미), 노란색 제거」(InventMgr 로그인 캡처) → 「그림 이미지는 적용하고」 → 「보완 세 가지 넣어서」 → 「두가지 만들고 설정에서 바꿀수있게」.
     · 왼쪽 칸 = 파랑→남색 그라데이션 + 옅은 흰 동그라미 둘 + 같은 그림의 파란 판(asset/img/login-side-blue.png — 노란 바탕을 투명으로, 안쪽 노랑은 하늘색으로 바꾼 것.
       만드는 스크립트 = docs/tools/img/recolor_login_side.ps1. 그림 밑 28% 는 짙은 남색 바닥 띠 — 원본은 노란 바탕이 곧 바닥이라 투명하게만 빼면 건물이 떠 보였다)
     · 보완 셋 = ①그림 밑 바닥 띠(그림 파일 안) ②로그인 단추도 파랑(청록 단추는 파란 칸 옆에서 따로 놀았다) ③뒤 사진의 덮개를 청록 → 남색으로 + 카드 테두리 한 줄(파란 칸이 어두운 사진에 묻혔다)
     · 모양·크기·글자는 노란 화면과 똑같다 — 여기는 색만 덮는다. 그래서 위 블록을 고치면 두 화면이 같이 바뀐다. */
  html.lg-blue #login .lg-side{ color:#fff;
    background:
      url('${pageContext.request.contextPath}/asset/img/login-side-blue.png?v=20261208') 47% 100% / auto 196px no-repeat,
      radial-gradient(circle at 96% 4%, rgba(255,255,255,.085) 0, rgba(255,255,255,.085) 170px, transparent 171px),
      radial-gradient(circle at -4% 60%, rgba(255,255,255,.07) 0, rgba(255,255,255,.07) 135px, transparent 136px),
      linear-gradient(152deg,#1D4ED8 0%,#1B46BE 36%,#18379A 70%,#162C78 100%); }
  html.lg-blue #login .lg-logo{ box-shadow:0 4px 14px rgba(0,0,0,.22); }
  html.lg-blue #login .lg-bn b{ color:#fff; }
  html.lg-blue #login .lg-bn i{ color:rgba(226,235,255,.78); }
  html.lg-blue #login .lg-tag{ color:#fff; }
  html.lg-blue #login .lg-pts li{ color:rgba(236,242,255,.92); }
  html.lg-blue #login .lg-pts li:before{ background:#60A5FA; }
  @media (max-height:700px){ html.lg-blue #login .lg-side{ background-size:auto 170px, auto, auto, auto; } }
  html.lg-blue #login .login-wrap .btn-primary.btn-lg{ background:#2563EB !important; border:1px solid #2563EB !important; border-radius:6px !important; }
  html.lg-blue #login .login-wrap .btn-primary.btn-lg:hover{ background:#1D4ED8 !important; border-color:#1D4ED8 !important; }
  html.lg-blue #login .login-wrap .btn-primary.btn-lg:focus{ box-shadow:0 0 0 3px rgba(37,99,235,.28) !important; }
  html.lg-blue #login .login-wrap input.form-control:focus{ border-color:#2563EB !important; box-shadow:0 0 0 3px rgba(37,99,235,.16) !important; }
  html.lg-blue #login .form-check-input:checked{ background-color:#2563EB !important; border-color:#2563EB !important; }
  html.lg-blue #login .form-check-input:focus{ box-shadow:0 0 0 3px rgba(37,99,235,.16) !important; border-color:#2563EB !important; }
  html.lg-blue #login .login-wrap .set-btn-box .btn:hover{ border-color:#2563EB !important; color:#2563EB !important; }
  html.lg-blue #login .login-box{ box-shadow:0 0 0 1px rgba(255,255,255,.30), 0 28px 80px rgba(0,0,0,.55) !important; }
  html.lg-blue body{ background:#0b1430 !important; }
  html.lg-blue body:before{ background-image:linear-gradient(135deg, rgba(20,44,110,.58) 0%, rgba(12,24,62,.56) 55%, rgba(6,12,32,.66) 100%), url('${pageContext.request.contextPath}/asset/img/login-bg-dark.jpg') !important; }
  html.lg-blue body:after{ background-image:linear-gradient(135deg, rgba(20,44,110,.58) 0%, rgba(12,24,62,.56) 55%, rgba(6,12,32,.66) 100%), url('${pageContext.request.contextPath}/asset/img/login-bg.jpg') !important; }
</style>
</head>

<body> 
  <div id="login" class="container">

    <div class="login-box">
      <%-- ★[2026-12-08] 좌우 두 칸 (사용자 「로그인화면을 좌측 스타일로」 「이 배경을 좌측 놓고」 「문구는 업무에 맞게」) —
           왼쪽 = 코네트 쇼핑몰 메인 그림(노란 바탕 · asset/img/login-side.png = 원본 720×319 에서 위쪽 글자 줄을 잘라낸 아래 205px) + 업무 문구,
           오른쪽 = 로그인 입력. 입력칸 id(compCd·userId·userPw·save_id)와 동작은 그대로다. 좁은 창(860px 미만)에서는 왼쪽 칸을 접는다. --%>
      <div class="lg-side" aria-hidden="true">
        <div class="lg-brand">
          <span class="lg-logo"><img src="${pageContext.request.contextPath}/asset/img/konet_login.svg?v=20261125f" alt=""></span>
          <span class="lg-bn"><b>코네트 물류관리 시스템</b><i>Konet Logistics Management</i></span>
        </div>
        <div class="lg-tag">발주부터 출고 · 정산까지<br>한 흐름으로 관리합니다</div>
        <ul class="lg-pts">
          <li>발주 · 입고 · 출고 · 재고를 한 화면 흐름으로</li>
          <li>납기출고현황표로 오늘 나갈 물량을 한눈에</li>
          <li>거래처별 매입가 · 견적 · 정산서 관리</li>
          <li>직송 · 택배 출고와 직원 업무 공유</li>
        </ul>
      </div>
      <div class="login-wrap">
        <div class="lg-mbrand"><img src="${pageContext.request.contextPath}/asset/img/konet_login.svg?v=20261125f" alt="Konet"><b>코네트 물류관리 시스템</b></div>
        <div class="lg-title">로그인</div>

        <div class="id-box w-100">
          <div class="lg-f lg-f-comp"><label for="compCd">회사코드</label>
            <input name="compCd" class="form-control lg-i-comp" type="text" id="compCd" placeholder="회사코드" aria-label="회사코드"></div>
          <div class="lg-f lg-f-user"><label for="userId">아이디</label>
            <input name="userId" class="form-control lg-i-user" type="text" id="userId" placeholder="아이디" aria-label="아이디"></div>
          <div class="lg-f lg-f-lock"><label for="userPw">비밀번호</label>
            <input type="password" class="form-control lg-i-lock" id="userPw" placeholder="비밀번호" onKeypress="hitEnterKey(event);"></div>
        </div>

        <!-- ID 저장 체크박스 -->
        <div class="form-check mt-2 w-100" style="text-align:left;">
          <input class="form-check-input" type="checkbox" id="save_id" onchange="fnSaveIdToggle();">
          <label class="form-check-label" for="save_id">아이디 저장</label>
        </div>

        <button type="submit" class="btn btn-primary btn-lg w-100 mt-2" onclick="javascript:loginproc2();">로그인</button>

        <div class="set-btn-box  w-100">
          	<button type="button" class="btn btn-outline-dark" onclick="javascript:fnPwdClear();">비밀번호 초기화</button>
          	<button type="button" class="btn btn-outline-dark" onclick="javascript:fnPwdChange();">비밀번호 변경</button>
        </div>
      </div>
    </div>
  </div>
<jsp:include page="footer.jsp"></jsp:include>
  </body>
</html>
