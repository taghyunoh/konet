<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>  
<%@ taglib prefix="ui" uri="http://egovframework.gov/ctl/ui"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags"%>
<%@ taglib prefix="decorator" uri="http://www.opensymphony.com/sitemesh/decorator" %>
<%@ taglib uri="http://www.opensymphony.com/sitemesh/page" prefix="page" %>
<%@ page import ="java.util.Date" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<title>공통코드 관리</title>
<!-- 대시보드 테마 (medcost /assets) -->
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/vendor/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/libs/css/style.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/vendor/fonts/fontawesome/css/fontawesome-all.css">
<link rel="stylesheet" href="https://cdn.datatables.net/v/dt/jszip-3.10.1/dt-2.1.8/b-3.2.0/b-colvis-3.2.0/b-html5-3.2.0/b-print-3.2.0/datatables.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/addstyle.css?v=100">
<style> /* 글꼴 지정 제거: 재고현황·거래처관리 등과 동일하게 기본 sans 글꼴 상속 */ </style>
<!-- jQuery 먼저 -->
<script src="https://code.jquery.com/jquery-3.7.1.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdfmake/0.2.7/pdfmake.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/pdfmake/0.2.7/vfs_fonts.js"></script>
<script src="https://cdn.datatables.net/v/dt/jszip-3.10.1/dt-2.1.8/b-3.2.0/b-colvis-3.2.0/b-html5-3.2.0/b-print-3.2.0/datatables.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/vendor/bootstrap/js/bootstrap.bundle.js"></script>
<script src="${pageContext.request.contextPath}/assets/vendor/inputmask/js/jquery.inputmask.bundle.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<!-- winmc 공통 프레임워크 (dataLoad/getFormat/formValueSet/comm_Check/messageBox/authControl 등) -->
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/main.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/mess_cd.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/message.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/commons.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/contact.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/loading.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/jqBootstrapValidation.min.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/schcommons.js"></script>
<script type="text/javascript" src="${pageContext.request.contextPath}/js/winmc/authControl.js"></script>
<script>
/* 컨텍스트 경로 (서버 /konet, 로컬 루트 "") — 모든 AJAX URL prefix */
var ctx = '${pageContext.request.contextPath}';
/* 권한 전역값 (authControl.js 의 applyAuthControl 참조) — 관리화면이므로 전체 허용 */
var s_insauth = 'Y', s_updauth = 'Y', s_delauth = 'Y', s_inqauth = 'Y';
$(document).on('init.dt', function(e, settings) {
    setTimeout(function() { try { $(settings.nTable).DataTable().columns.adjust(); } catch(e){} }, 300);
});
</script>
<style>
  /* iframe 단독 표시 — 테마의 사이드바 여백(264px) 제거하고 우측 전체 폭 사용 */
  html, body { margin:0 !important; padding:0 !important; }
  .dashboard-wrapper { margin-left:0 !important; padding:14px 11px 16px !important; width:100% !important; }
  /* ★화면 시작 위치·글꼴 통일 (2026-08-03) — 셸(logistics_demo2.jsp)의 .panel 주석 참고.
     이 화면은 부트스트랩 테마라 글꼴이 혼자 달랐다 → 다른 화면과 같은 '맑은 고딕' 14px 로 맞춘다. */
  body, .dashboard-wrapper { font-family:'맑은 고딕','Malgun Gothic',sans-serif; }
  .konet-ptit { margin:0 0 4px; font-size:20px; font-weight:700; color:#1f2a37; }
  .konet-psub { color:#6b7a89; font-size:12.5px; margin-bottom:14px; }
  .dashboard-content, .container-fluid { max-width:100% !important; width:100% !important; margin:0 !important; padding:0 !important; }
</style>

<!-- Customized Bootstrap Stylesheet -->
<link href="${pageContext.request.contextPath}/css/winmc/style_comm.css?v=127"  rel="stylesheet">
<link href="${pageContext.request.contextPath}/css/winmc/logi-skin.css?v=2"  rel="stylesheet"> <!-- logistics_demo 스타일 리스킨 -->
<style>
  /* ★ style_comm.css(.dashboard-wrapper margin-left:300px) 뒤에서 덮어써 우측 전체폭 사용 */
  html, body { margin:0 !important; padding:0 !important; }
  .dashboard-wrapper { margin-left:0 !important; padding:14px 11px 16px !important; width:100% !important; }
  /* ★화면 시작 위치·글꼴 통일 (2026-08-03) — 셸(logistics_demo2.jsp)의 .panel 주석 참고.
     이 화면은 부트스트랩 테마라 글꼴이 혼자 달랐다 → 다른 화면과 같은 '맑은 고딕' 14px 로 맞춘다. */
  body, .dashboard-wrapper { font-family:'맑은 고딕','Malgun Gothic',sans-serif; }
  .konet-ptit { margin:0 0 4px; font-size:20px; font-weight:700; color:#1f2a37; }
  .konet-psub { color:#6b7a89; font-size:12.5px; margin-bottom:14px; }
  .dashboard-content, .container-fluid { max-width:100% !important; width:100% !important; margin:0 !important; padding:0 !important; }
</style>
<style>
</style>
	<!-- ============================================================== -->
	<!-- Main Form start -->
	<!-- ============================================================== -->
<%-- 노트북(1366×768·1440×900) 대응 공통 CSS — 2026-08-02 추가.
     이 한 줄만 빼면 종전 데스크탑 화면 그대로다(파일 안에서 폭·높이 조건으로만 동작). --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-notebook.css">
<%-- ★공통 UI 보정 (2026-08-21) — 단추 글자 두 줄 접힘 방지 + [글자 축소/확대] 단추 모양.
     화면 크기와 무관하게 늘 적용된다(위 konet-notebook.css 는 노트북 전용 @media 라 큰 화면에서는 안 걸린다). --%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/konet-ui-fix.css?v=20260821i">
<%-- 그리드 머리글을 진하게 (2026-08-07 요청) —
       거래처관리(vendorMng)와 같은 색으로 맞춰 화면끼리 따로 놀지 않게 한다.
       ★DataTables 가 자체 스타일을 늦게 입히므로 !important 가 필요하다.
       ★정렬 화살표는 currentColor 가 아니라 따로 지정해야 배경에 묻히지 않는다. --%>
<style>
  table.dataTable thead th,
  table.dataTable thead td,
  .dataTables_scrollHead table thead th{
    background:#b9ded4 !important; color:#0b4f43 !important;
    font-weight:800 !important; font-size:14px !important;
    box-shadow:inset 0 -2px 0 #0e6657 !important;
    border-bottom-color:#0e6657 !important;
  }
  table.dataTable thead th.sorting:after, table.dataTable thead th.sorting_asc:after,
  table.dataTable thead th.sorting_desc:after,
  table.dataTable thead th.sorting:before, table.dataTable thead th.sorting_asc:before,
  table.dataTable thead th.sorting_desc:before{ color:#0b4f43 !important; opacity:.55; }
</style>
<%-- ★[2026-08-20] 화면 콘셉 공통 — 표 형식 입력 · 세로선 격자 · Pretendard.
     반드시 이 화면의 <style>·다른 CSS **뒤에** 걸어야 옛 규칙을 덮는다.
     이 두 줄만 빼면 이 화면만 예전 모습으로 돌아간다. 규칙 설명은 CSS 파일 머리말. --%>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/winmc/ui-concept.css?v=20260820">
<%-- ★제목 줄 고정 (2026-08-28 요청 「표시부분은 스크롤 안 되게」) — 스크롤해도 화면 이름이 남는다.
     ⚠여기까지만 한다. 같은 날 이 화면에 <조작줄 합치기 + 창높이 배분>까지 넣었다가 표 두 개의
       초기화 방식이 서로 달라 화면이 깨져 전량 되돌렸다(git checkout). 다시 시도한다면
       ①창높이 배분 → 확인 → ②조작줄 합치기(좌측 표부터) 순으로 <나눠서> 넣을 것.
     ⚠DataTables 표(머리글·조작줄)에는 손대지 않는다 — 그 표들은 제 안에서 스크롤되고,
       바깥에서 sticky 를 걸면 머리·본문 폭 동기화와 부딪혀 표가 사라진다(compcd 에서 겪음). --%>
<style>
  .konet-phead{ position:sticky; top:0; z-index:40; background:#fff; flex:0 0 auto;
                margin:-14px -11px 6px; padding:14px 11px 4px; }

  /* ★★[2026-08-28 요청 「전체 스크롤 안 되게」] 페이지는 스크롤하지 않고 **표 안에서만** 스크롤.
     ⚠CSS flex 사슬만으로는 안 잡혔다(부트스트랩 카드 겹이 많아 한 칸만 min-height:auto 여도 밀린다) —
       그래서 **표 높이를 JS(kFit)가 픽셀로 직접 계산해 박는다.** 아래 두 줄은 바깥 스크롤만 잠근다. */
  html, body{ height:100%; overflow:hidden; }
  .dashboard-wrapper{ height:100%; overflow:hidden; }
  /* ★「거래처 매출장·마감」 그리드 모양으로 (2026-10-21 사용자 「회사/사용자관리, 공통코드관리도」 — 품목별재고현황과 같게)
       머리줄 하늘(#d9edf7)+회청 테두리(#9fb6c3) · 칸 테두리 #c9d3dc · 글자 12.5px. DataTables 가 늦게 입히므로 !important. 고른 줄 바탕색은 그대로 */
  table.dataTable thead th, table.dataTable thead td, .dataTables_scrollHead table thead th{
    background:#d9edf7 !important; color:#1f2a37 !important; font-weight:700 !important; font-size:12.5px !important; border:1px solid #9fb6c3 !important; padding:6px 6px !important; box-shadow:none !important; }
  table.dataTable thead th.sorting:after, table.dataTable thead th.sorting_asc:after, table.dataTable thead th.sorting_desc:after,
  table.dataTable thead th.sorting:before, table.dataTable thead th.sorting_asc:before, table.dataTable thead th.sorting_desc:before{ color:#1f2a37 !important; }
  table.dataTable tbody td{ border:1px solid #c9d3dc !important; padding:4px 6px !important; font-size:12.5px; }

  /* ★★[2026-12-08 사용자 캡처 「화면에 맞게 쫙차게 구성」] 두 가지가 비어 있었다 :
     ①왼쪽 표가 카드 폭의 2/3 만 썼다 — 화면 스크립트가 표를 보여 줄 때 display:inline-block 을 박는다(tableName.style.display).
       inline-block 인 표는 열 폭 합(약 625px)만큼만 차지한다 → 넓은 모니터일수록 오른쪽이 비었다.
       ⇒ DataTables 가 된 뒤(.dataTable 클래스)에는 display:table + 폭 100%. 머리 복제 표(.dt-scroll-headInner)도 같이 100%.
         (.dataTable 을 조건으로 건 까닭 = 조회 전에는 스크립트가 display:none 으로 감춰 둔다 — 그건 그대로 둔다)
     ②표 높이가 600px 로 굳어 있었다 — 아래 kFit 이 .dataTables_scrollBody 를 찾는데 이 화면의 DataTables 는 2.1.8 이라 클래스가 .dt-scroll-body 다.
       못 찾고 그냥 나가서 큰 화면은 아래가 비고 작은 화면은 카드가 잘렸다 ⇒ kFit 을 고쳤다(아래). */
  #tableName.dataTable, #cd_tableName.dataTable{ display:table !important; width:100% !important; }
  #tableName_wrapper .dt-scroll-headInner, #cd_tableName_wrapper .dt-scroll-headInner,
  #tableName_wrapper .dt-scroll-headInner > table, #cd_tableName_wrapper .dt-scroll-headInner > table{ width:100% !important; }
  .dashboard-content > .row > [class*="col-"] > .card{ margin-bottom:0 !important; }
  /* 오른쪽 카드 맨 아래의 가로 스크롤 막대 — 표가 아니라 감싼 칸(.left-panel, overflow-x:auto)이 7px 넘쳐서 생긴 것(건수 줄 .row 의 바깥 여백). 넘침만 가린다 */
  .card .left-panel{ overflow-x:hidden !important; padding-right:0 !important; }
</style>
<script>
(function(){
  /* 표 높이를 창에 맞춘다 : 표 몸통 높이 = 창높이 − 몸통의 시작 y − 아래(행수·페이지 단추) − 여백.
     ⚠DataTables 가 scrollY(600px)를 인라인으로 박으므로 setProperty(...,'important') 로 덮는다.
     ⚠화면이 <안 보이는 동안>에는 재지 않는다 — 폭·높이가 0 인 채로 재면 표가 찌그러진다(compcd 교훈).
     ⚠DataTables 내부(머리글·조작줄)에는 손대지 않는다 — 건드렸다가 표가 사라져 되돌린 적이 있다. */
  var IDS=['tableName','cd_tableName'], _w={};
  /* ★2026-12-08 고침 — ①몸통 클래스 = DataTables 2 는 .dt-scroll-body(옛 이름 .dataTables_scrollBody 도 같이 찾는다 — 종전엔 옛 이름만 찾아 아무 일도 안 했다)
     ②아래 여백을 어림(26px)으로 빼지 않고 «몸통 아래끝 ~ 카드 아래끝» 을 재서 뺀다 — 두 카드의 아래끝이 창 아래에서 10px 위로 똑같이 맞는다
       (왼쪽은 [30 ▾]·페이지 단추 줄이 있어 아래가 더 길다 — 어림값이면 두 카드 높이가 어긋났다)
     ③폭이 바뀌면 열 폭을 다시 맞춘다(columns.adjust) — 표가 이제 카드 폭을 따라 늘어나므로 머리·몸통 폭을 같이 움직인다 */
  function kFit(){
    var vh=document.documentElement.clientHeight;
    IDS.forEach(function(id){
      var w=document.getElementById(id+'_wrapper');
      if(!w || w.offsetParent===null || !w.getBoundingClientRect().width) return;   // 안 보이면 건너뜀
      var body=w.querySelector('.dt-scroll-body, .dataTables_scrollBody'); if(!body) return;
      var card=w.closest('.card') || w, br=body.getBoundingClientRect();
      var below=Math.max(0, card.getBoundingClientRect().bottom - br.bottom);        // 몸통 아래에 붙은 것(건수·페이지 단추·카드 안쪽 여백)
      var h=Math.max(140, Math.floor(vh - br.top - below - 10));
      body.style.setProperty('height', h+'px', 'important');
      body.style.setProperty('max-height', h+'px', 'important');
      var cw=Math.round(w.getBoundingClientRect().width);
      if(_w[id]!==cw){ _w[id]=cw; try{ if(window.jQuery && jQuery.fn.DataTable.isDataTable('#'+id)) jQuery('#'+id).DataTable().columns.adjust(); }catch(e){} }
    });
  }
  if(document.readyState==='loading') document.addEventListener('DOMContentLoaded', kFit); else kFit();
  window.addEventListener('load', function(){ kFit(); setTimeout(kFit,300); setTimeout(kFit,1200); });
  window.addEventListener('resize', kFit);
  /* 표를 다시 그릴 때(조회·상세 선택 등)도 다시 맞춘다 */
  try{ if(window.jQuery) jQuery(document).on('draw.dt init.dt', function(){ setTimeout(kFit,0); }); }catch(e){}
})();
</script>
<style>/* 2026-12-19 「공통코드도」 — 대표코드·상세코드 표 글자 한 단계 크게 */
  table.dataTable thead th{ font-size:14px !important; }
  table.dataTable tbody td{ font-size:14px !important; }
</style>
</head>
<body>
<div class="dashboard-wrapper">
	<%-- ★화면 제목 (2026-08-03 추가) — 다른 화면은 모두 맨 위에 제목이 있는데 이 화면만 없어
	     좌측 메뉴를 옮길 때 시작 위치가 달라 보였다. 위치·글자는 공통 규격(.konet-ptit). --%>
	<%-- .konet-phead = 스크롤해도 남는 제목 묶음 (2026-08-28) --%>
	<div class="konet-phead">
		<h2 class="konet-ptit">🧩 공통코드 관리</h2>
		<div class="konet-psub">화면·업무에서 공통으로 쓰는 코드(대분류 · 상세)를 등록·수정합니다.</div>
	</div>
	<div class="container-fluid dashboard-content">
		<div class="row">
			<!-- 좌측 카드 : 상단 내용 (너비를 줄여서 50% 배정) -->
			<div class="col-xl-6 col-lg-6 col-md-6 col-sm-12 col-12">
				<div class="card">
					<div class="card-body">
						<div class="form-row mb-2">
							<div class="col-sm-5">
								<div class="input-group">
									<input id="findData" type="text" class="form-control"
										placeholder="3글자 이상 입력 후 [ enter ]" onkeyup="findEnterKey()"
										oninput="findField(this)">
									<div class="input-group-append">
										<button type="button" class="btn btn-rounded btn-primary" style = "margin-left : 8px" 
											onClick="fn_FindData()">
											조회. <i class="fas fa-search"></i>
										</button>
									</div>
								</div>
							</div>
							<div class="col-sm-6">
								<div class="btn-group ml-auto">
									<button class="btn btn-outline-dark d-none"  data-toggle="tooltip"
										data-placement="top" title="" onClick="fn_re_load()">
										재조회. <i class="fas fa-binoculars"></i>
									</button>
									<button class="btn btn-outline-dark btn-insert" data-toggle="tooltip"
										data-placement="top" title="신규 Data 입력" onClick="modal_Open('I')">
										입력. <i class="far fa-edit"></i>
									</button>
									<button class="btn btn-outline-dark btn-update" data-toggle="tooltip"
										data-placement="top" title="선택 Data 수정" onClick="modal_Open('U')">
										수정. <i class="far fa-save"></i>
									</button>
									<button class="btn btn-outline-dark btn-delete"
										data-toggle="tooltip" data-placement="top" title="선택 Data 삭제"onClick="modal_Open('D')">
										삭제. <i class="far fa-trash-alt"></i>   
									</button>
									<button class="btn btn-outline-dark d-none btn-delete"
										data-toggle="tooltip" data-placement="top" title="체크 Data 삭제"onClick="fn_findchk()">
										선택삭제. <i class="far fa-calendar-check"></i>
									</button>
									<button class="btn btn-outline-dark" data-toggle="tooltip"data-placement="top" title="화면 Size 확대.축소"
										id="fullscreenToggle">
										화면확장축소. <i class="fas fa-expand" id="fullscreenIcon"></i>
									</button>
								</div>
							</div>
						</div>
						<div style="width: 100%;">
							<table id="tableName"
								class="display nowrap stripe hover cell-border order-column responsive">
								<!-- 테이블 내용 -->
							</table>
						</div>
					</div>
				</div>
			</div>

			<!-- 우측 카드 : 기존 하단의 공통세부정보 영역을 이동 -->
			<div class="col-xl-6 col-lg-6 col-md-6 col-sm-12 col-12">
				<div class="card">
					<div class="card-body">
						<div class="d-flex justify-content-between">
							<!-- 여기서 w-100를 사용하여 영역을 꽉 채울 수 있습니다 -->
							<div class="left-panel w-100 pr-2">
								<div class="form-row mb-2">
								    <div class="col-sm-6">
								    	<h6 class="mb-1 fw-bold text-dark">공통세부정보</h6>
								    </div>	
									<div class="col-sm-6">
										<div class="btn-group ml-auto">
											<button class="btn btn-outline-dark btn-insert" data-toggle="tooltip"
												data-placement="top" title="신규 Data 입력" onClick="cd_modal_Open('I')">
												입력. <i class="far fa-edit"></i>
											</button>
											<button class="btn btn-outline-dark btn-update" data-toggle="tooltip"
												data-placement="top" title="선택 Data 수정"
												onClick="cd_modal_Open('U')">
												수정. <i class="far fa-save"></i>
											</button>
											<button class="btn btn-outline-dark btn-delete" data-toggle="tooltip"
												data-placement="top" title="선택 Data 삭제"
												onClick="cd_modal_Open('D')">
												삭제. <i class="far fa-trash-alt"></i>
											</button>
										</div>
								  </div>
								</div>
								<table id="cd_tableName"
									class="display nowrap stripe hover cell-border order-column responsive">
									<!-- 테이블 내용 -->
								</table>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
		<!-- row end -->
	</div>
</div>

<!-- ============================================================== -->
	<!-- Main Form end 공통대표 세부코드-->
	<!-- ============================================================== -->
	<!--  -->
	<!-- ============================================================== -->
	<!-- modal form start -->
	<!-- ============================================================== -->
	<div class="modal fade" id="modalName" tabindex="-1"
		data-backdrop="static" role="dialog" aria-hidden="false"
		data-keyboard="false">
		<div class="modal-dialog modal-dialog-centered modal-dialog-scrollable"
			role="dialog"
			style="position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); 
			                                     width: 50vw; max-width: 35vw; height: 40vh; max-height: 60vh;">
			<div class="modal-content"
				style="height: 40%; display: flex; flex-direction: column;">
				<div class="modal-header bg-light">
					<h6 class="modal-title" id="modalHead"></h6>
					<!-- ============================================================== -->
					<!-- button start -->
					<!-- ============================================================== -->
					<div class="form-row">
						<div class="col-sm-12 mb-2" style="text-align: right;">
							<button id="form_btn_new" type="submit"
								class="btn btn-outline-dark" onClick="fn_Potion()">
								센터. <i class="far fa-object-group"></i>
							</button>
							<button id="form_btn_ins" type="submit"
								class="btn btn-outline-info btn-insert"  onClick="fn_Insert()">입력. <i class="far fa-edit"></i>
							</button>
							<button id="form_btn_udt" type="submit"
								class="btn btn-outline-success btn-update" onClick="fn_Update()">수정. <i class="far fa-save"></i>
							</button>
							<button id="form_btn_del" type="submit"
								class="btn btn-outline-danger btn-delete" onClick="fn_Delete()">삭제. <i class="far fa-trash-alt"></i>
							</button>
							<button type="button" class="btn btn-outline-dark"
								data-dismiss="modal" onClick="modalMainClose()">
								닫기 <i class="fas fa-times"></i>
							</button>
						</div>
					</div>
					<!-- ============================================================== -->
					<!-- end button -->
					<!-- ============================================================== -->
				</div>
				<div class="modal-body"
					style="text-align: left; flex: 1; overflow-y: auto;">
	
					<!-- ================================================================== -->
					<div id="inputZone">
						<!-- ============================================================== -->
						<!-- text input 1개 start -->
						<!-- ============================================================== -->
						<input type="hidden" id="hospUuid" name="hospUuid" value="">
						<input type="hidden" id="regUser"  name="regUser"  value="">
						<input type="hidden" id="updUser"  name="updUser"  value="">
						<input type="hidden" id="regIp"    name="regIp"    value=""> 
						<input type="hidden" id="updIp"    name="updIp"    value="">
						<div class="form-group row ">
							<label for="codeCd"
								class="col-2 col-sm-2 col-form-label text-left">대표코드</label>
							<div class="col-10 col-sm-10">
								<input id="codeCd" name="codeCd" type="text"
									class="form-control is-invalid text-left" required
									placeholder="대표코드를 입력하세요">
							</div>
						</div>
						<div class="form-group row">
							<label for="codeNm"
								class="col-2 col-lg-2 col-form-label d-flex align-items-center h-100 justify-content-center">대표코드명칭</label>
							<div class="col-10 col-sm-10">
								<input id="codeNm" name="codeNm" type="text"
									class="form-control text-left" placeholder="대표코드명칭을 입력하세요">
							</div>
						</div>
						<div class="form-group row">
							<label for="startDt"
								class="col-2 col-lg-2 col-form-label text-left">시작일자</label>
							<div class="col-4 col-lg-4">
								<input id="startDt" name="startDt" type="text" value = "20000101"
									class="form-control date1-inputmask" placeholder="yyyy-mm-dd"
									maxlength="">
							</div>
							<label for="endDt" class="col-2 col-lg-2 col-form-label text-left">종료일자</label>
							<div class="col-4 col-lg-4">
								<input id="endDt" name="endDt" type="text" value = "20991231"
									class="form-control date1-inputmask" placeholder="yyyy-mm-dd"
									maxlength="">
							</div>
						</div>
						<!-- ============================================================== -->
						<!-- end form 수정해야 될 곳 -->
						<!-- ============================================================== -->
					</div>
	
					<div class="modal-footer"></div>
				</div>
			</div>
		</div>
	</div>
	<!-- 모달 -->
	<div class="modal fade" id="cd_modalName" tabindex="-1"
		data-backdrop="static" role="dialog" aria-hidden="true"
		data-keyboard="false">
		<div class="modal-dialog modal-dialog-centered modal-dialog-scrollable"
			role="dialog"
			style="position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); width: 50vw; max-width: 50vw; max-height: 90vh;">
			<div class="modal-content"
				style="height: auto; display: flex; flex-direction: column;">
				<div class="modal-header bg-light">
					<h6 class="modal-title" id="cd_modalHead"></h6>
					<div class="form-row">
						<div class="col-sm-12 mb-2" style="text-align: right;">
							<button id="cd_form_btn_ins" type="submit"
								class="btn btn-outline-info btn-insert" onClick="cd_fn_Insert()">입력. <i class="far fa-edit"></i>
							</button>
							<button id="cd_form_btn_udt" type="submit"
								class="btn btn-outline-success btn-update" onClick="cd_fn_Update()">수정. <i class="far fa-save"></i>
							</button>
							<button id="cd_form_btn_del" type="submit"
								class="btn btn-outline-danger btn-delete" onClick="cd_fn_Delete()">삭제. <i class="far fa-trash-alt"></i>
							</button>
							<button type="button" class="btn btn-outline-dark"
								data-dismiss="modal" onClick="cd_modalClose()">닫기 <i class="fas fa-times"></i>
							</button>
						</div>
					</div>
				</div>
				<div class="modal-body"
					style="text-align: left; flex: 1; overflow-y: auto;">
					<div id="cd_inputZone">
					    <input type="hidden" id="dtlCodeNm_one" name="dtlCodeNm_one"   value= "">
						<input type="hidden" id="regUser_one"   name="regUser_one"     value="">
						<input type="hidden" id="updUser_one"   name="updUser_one"     value="">
						<input type="hidden" id="regIp_one"     name="regIp_one"       value="">
						<input type="hidden" id="updIp_one"     name="updIp_one"       value="">
						<div class="form-group row ">
							<label for="codeGb_one"
							class="col-2 col-lg-2 col-form-label text-left">코드구분</label>
							<div class="col-2 col-lg-2">
								<select id="codeGb_one" name="codeGb_one" class="custom-select"
									oninput="findField(this)" style="height: 35px; font-size: 14px;">
									<option value="Z" selected>Z.공통</option>
								</select>
							</div>
							<label for="codeCd_one"
								class="col-2 col-lg-2 form-control text-left">공통코드</label>
							<div class="col-2 col-lg-2">
								<input id="codeCd_one" name="codeCd_one" type="text"
									class="form-control"  placeholder="">
							</div>
							<label for="subCode_one"
								class="col-2 col-lg-2 form-control text-left">세부코드</label>
							<div class="col-2 col-lg-2">
								<input id="subCode_one" name="subCode_one" type="text"
									class="form-control" placeholder="">
							</div>
						</div>
						<div class="form-group row row g-0 mb-0">
							<label for="subCodeNm_one"
								class="col-2 col-sm-2 col-form-label text-left">세부명칭</label>
							<div class="col-10 col-sm-10">
								<textarea id="subCodeNm_one" name="subCodeNm_one" rows="8"
									class="form-control text-left" placeholder="세부명칭을 입력하세요"
										style="height:100px; min-height:90px; resize:vertical; white-space:pre-wrap; overflow-wrap:anywhere; line-height:1.5;"></textarea>
							</div>
						</div>
						<div class="form-group row ">
							<label for="startDt_one"
								class="col-2 col-lg-2 col-form-label text-left">적용일자</label>
							<div class="col-4 col-lg-4">
								<input id="startDt_one" name="startDt_one" type="text" value = "20000101"
									class="form-control date1-inputmask" placeholder="yyyy-mm-dd">
							</div>
							<label for="endDt_one"
								class="col-2 col-lg-2 col-form-label text-left">종료일자</label>
							<div class="col-4 col-lg-4">
								<input id="endDt_one" name="endDt_one" type="text" value = "20991231"
									class="form-control date1-inputmask" placeholder="yyyy-mm-dd">
							</div>
						</div>
						<div class="form-group row">
							<label for="sort_one"
								class="col-2 col-lg-2 col-form-label text-left">순서</label>
							<div class="col-4 col-lg-4">
								<input id="sort_one" name="sort_one" type="text" value = "1"
									class="form-control" placeholder="">
							</div>
							<label for="useYn_one"
								class="col-2 col-lg-2 col-form-label text-left">사용구분</label>
							<div class="col-4 col-lg-4">
								<select id="useYn_one" name="useYn_one" class="custom-select">
									<option value="Y">Y</option>
									<option value="N" selected>N</option>
								</select>
							</div>
						</div>
						<div class="form-group row">
							<label for="prop1_one"
								class="col-2 col-lg-2 col-form-label text-left">사용1</label>
							<div class="col-4 col-lg-4">
								<input id="prop1_one" name="prop1_one" type="text"
									class="form-control" placeholder="">
							</div>
							<label for="prop2_one"
								class="col-2 col-lg-2 col-form-label text-left">사용2</label>
							<div class="col-4 col-lg-4">
								<input id="prop2_one" name="prop2_one" type="text"
									class="form-control" placeholder="">
							</div>
						</div>
						<div class="form-group row">
							<label for="prop3_one"
								class="col-2 col-lg-2 col-form-label text-left">사용3</label>
							<div class="col-4 col-lg-4">
								<input id="prop3_one" name="prop3_one" type="text"
									class="form-control" placeholder="">
							</div>
							<label for="prop4_one"
								class="col-2 col-lg-2 col-form-label text-left">사용4</label>
							<div class="col-4 col-lg-4">
								<input id="prop4_one" name="prop4_one" type="text"
									class="form-control" placeholder="">
							</div>
						</div>
						<div class="form-group row">
							<label for="prop5_one"
								class="col-2 col-lg-2 col-form-label text-left">사용5</label>
							<div class="col-4 col-lg-4">
								<input id="prop5_one" name="prop5_one" type="text"
									class="form-control" placeholder="">
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>
		<!-- 계약관계등록관리끝  -->
		
        <!-- ============================================================== -->
        <!-- modal form end -->
        <!-- ============================================================== -->
		<!-- ============================================================== -->
		<!-- 기본 초기화 Start -->
		<!-- ============================================================== -->
		<script type="text/javascript">
		// 안해도 상관없음, 단 getElementById를 변경하면 꼭해야됨
		// Form마다 수정해야 될 부분 시작
		var tableName = document.getElementById('tableName');
		tableName.style.display = 'none';		
		var modalName = document.getElementById('modalName');
		var modalHead = document.getElementById('modalHead');
		modalHead.innerText = "...";
		var inputZone = document.getElementById('inputZone');
		// Form마다 수정해야 될 부분 종료
		
		// Form마다 조회 조건 변경 시작
		var findTxtln  = 0;    // 조회조건시 글자수 제한 / 0이면 제한 없음
		var firstflag  = false; // 첫음부터 Find하시려면 false를 주면됨
		var findValues = [];
		// 조회조건이 있으면 설정하면됨 / 조건 없으면 막으면 됨
		// 글자수조건 있는건 1개만 설정가능 chk: true 아니면 모두 flase
		// 조회조건은 필요한 만큼 추가사용 하면됨.
		findValues.push({ id: "findData", val: "",  chk: true  });
		//Form마다 조회 조건 변경 종료
		
		// 초기값 설정
		var mainFocus = 'findData'; // Main 화면 focus값 설정, Modal은 따로 Focus 맞춤
		var edit_Data = null;
		var dataTable = new DataTable();
		dataTable.clear();
		<!-- ============================================================== -->
		<!-- 공통코드 Setting Start -->
		<!-- ============================================================== -->
		var list_flag = ['Z'];     										// 대표코드, ['Z','X','Y'] 여러개 줄 수 있음
		//  list_code, select_id, firstnull는 갯수가 같아야함. firstnull의 마지막이 'N'이면 생략가능, 하지만 쌍으로 맞추는게 좋음 
		var list_code = ['CODE_GB'];     // 구분코드 필요한 만큼 선언해서 사용
		var select_id = ['codeGb_one'];     // 구분코드 데이터 담길 Select (ComboBox ID) 
		var firstnull = ['N'];                              // Y 첫번째 Null,이후 Data 담김 / N 바로 Data 담김 
		<!-- ============================================================== -->
		<!-- 공통코드 Setting End -->
		<!-- ============================================================== -->
		var format_convert = ['startDt','endDt','hospTel' ,'acceptDt','joinDt','closeDt','hospTel', 'hospFax',
		                      'startDt_one','endDt_one','acceptDt_one','joinDt_one','closeDt_one'
			                 ] ; //날자에서 '-' '/' 제외설정   
		
		<!-- ============================================================== -->
		<!-- Table Setting Start -->
		<!-- ============================================================== -->
		var gridColums = [];
		var btm_Scroll = false;   		// scrollX 끔 → 표가 폭 100% 채움
		var auto_Width = false;   		// 열 너비 자동 계산 off → 컬럼 폭 분배
		var page_Hight =  600;    		// Page 길이보다 Data가 많으면 자동 scroll - scrollY
		var p_Collapse = false;  		// Page 길이까지 auto size - scrollCollapse
		
		var datWaiting = true;   		// Data 가져오는 동안 대기상태 Waiting 표시 여부
		var page_Navig = true;   		// 페이지 네비게이션 표시여부 
		var hd_Sorting = true;   		// Head 정렬(asc,desc) 표시여부
		var info_Count = true;   		// 총건수 대비 현재 건수 보기 표시여부 
		var searchShow = true;   		// 검색창 Show/Hide 표시여부
		var showButton = true;   		// Button (복사, 엑셀, 출력)) 표시여부
		var copyBtn_nm = '복사.';
		var copy_Title = 'Copy Title';		
		var excelBtnnm = '엑셀.';
		var excelTitle = 'Excel Title';
		var excelFName = "파일명_";		// Excel Download시 파일명
		var printBtnnm = '출력.';
		var printTitle = 'Print Title';
        
		var find_Enter = false;  		// 검색창 바로바로 찾기(false) / Enter후 찾기(true)
		var row_Select = true;   		// Page내 Data 선택시 선택 row 색상 표시
		
		var colPadding = '0.2px'   		// 행 높이 간격 설정
		var data_Count = [15 , 30, 50, 70, 100, 150, 200];  // Data 보기 설정
		var defaultCnt = 30;                      // Data Default 갯수
		
		
		//  DataTable Columns 정의, c_Head_Set, columnsSet갯수는 항상 같아야함.
		var c_Head_Set = [{name:'대표코드',   className: 'dt-body-center' },
			              {name:'코드명칭',   className: 'dt-body-center' },
			              {name:'시작일자',   className: 'dt-body-center' },
			              {name:'종료일자',   className: 'dt-body-center' }
			              ];
		
		var columnsSet = [  // data 컬럼 id는 반드시 DTO의 컬럼,Modal id는 일치해야 함 (조회시)
	        				// name 컬럼 id는 반드시 DTO의 컬럼 일치해야 함 (수정,삭제시), primaryKey로 수정, 삭제함.
	        				// dt-body-center, dt-body-left, dt-body-right	        				
	        				{ data: 'codeCd',        visible: true,  className: 'dt-body-center'  , width: '150px',  name: 'keycodeCd', primaryKey: true },
	        				{ data: 'codeNm',        visible: true,  className: 'dt-body-left'    },   /* 폭 없음 = 남는 폭을 다 가진다(2026-12-08 「화면에 맞게 쫙차게」) */
	        				// getFormat 사용시 
	        				{ data: 'startDt',        visible: true,  className: 'dt-body-center', width: '120px', 
	                          	render: function(data, type, row) {
		            				if (type === 'display') {
		            					return getFormat(data,'d1')
		                			}
		                			return data;
	            				}
	        				},
	        				{ data: 'endDt',    visible: true,  className: 'dt-body-center', width: '120px', 
	                          	render: function(data, type, row) {
		            				if (type === 'display') {
		            					return getFormat(data,'d1')
		                			}                                                      
		                			return data;
	            				}
	        				}
					    ];
		
		var s_CheckBox = true;   		           	 // CheckBox 표시 여부
        var s_AutoNums = true;   		             // 자동순번 표시 여부
        
		// 초기 data Sort,  없으면 []
		var muiltSorts = [
							['codeCd', 'asc' ]
        				 ];
        // Sort여부 표시를 일부만 할 때 개별 id, ** 전체 적용은 '_all'하면 됩니다. ** 전체 적용 안함은 []        				 
		var showSortNo = ['codeCd','codeNm','codeCd_one','subCodeNm_one']                   
		// Columns 숨김 columnsSet -> visible로 대체함 hideColums 보다 먼제 처리됨 ( visible를 선언하지 않으면 hideColums컬럼 적용됨 )	
		var hideColums = [];             // 없으면 []; 일부 컬럼 숨길때		
		var txt_Markln = 30;                       				 // 컬럼의 글자수가 설정값보다 크면, 다음은 ...로 표시함
		// 글자수 제한표시를 일부만 할 때 개별 id, ** 전체 적용은 '_all'하면 됩니다. ** 전체 적용 안함은 []
		var markColums = ['codeNm'];
		var mousePoint = 'pointer';                				 // row 선택시 Mouse모양
		<!-- ============================================================== -->
		<!-- Table Setting End -->
		<!-- ============================================================== -->
		window.onload = function() { 
			find_Check();
		    comm_Check();
		};
		
		// find_data` 입력 필드에서 Enter 키 이벤트를 강제 실행하는 함수
		function triggerEnterKey() {
		    let findDataInput = document.getElementById("findData");
		    if (findDataInput) {
		        findDataInput.focus(); // 자동 포커스 설정
		        // 가짜 'Enter' 키 이벤트 생성하여 `findEnterKey()` 실행
		        let enterEvent = new KeyboardEvent("keyup", { key: "Enter" });
		        findDataInput.dispatchEvent(enterEvent);
		        console.log("🔍 Enter 키 자동 실행 완료!");
		    }
		}
	
		</script>
		<!-- ============================================================== -->
		<!-- 기본 초기화 End -->
		<!-- ============================================================== -->
    	
		<!-- ============================================================== -->
		<!-- 화면 Size변경 Start -->
		<!-- ============================================================== -->
		<script type="text/javascript">
		const fullscreenToggle = document.getElementById('fullscreenToggle');
		const fullscreenIcon   = document.getElementById('fullscreenIcon');
		
		fullscreenToggle.addEventListener('click', toggleFullscreen);
		
		function toggleFullscreen() {
			if (!document.fullscreenElement) {
				
				if (document.documentElement.requestFullscreen) {
				    document.documentElement.requestFullscreen();
				} else if (document.documentElement.webkitRequestFullscreen) {
				    document.documentElement.webkitRequestFullscreen();
				} else if (document.documentElement.msRequestFullscreen) {
				    document.documentElement.msRequestFullscreen();
				}
				fullscreenIcon.classList.replace('fa-expand', 'fa-compress');
			  
			} else {
				if (document.exitFullscreen) {
				    document.exitFullscreen();
				} else if (document.webkitExitFullscreen) {
				    document.webkitExitFullscreen();
				} else if (document.msExitFullscreen) {
				    document.msExitFullscreen();
				}
				fullscreenIcon.classList.replace('fa-compress', 'fa-expand');
			}
		}
		document.addEventListener('fullscreenchange', updateIcon);
		document.addEventListener('webkitfullscreenchange', updateIcon);
		document.addEventListener('msfullscreenchange', updateIcon);
		
		function updateIcon() {
		    if (document.fullscreenElement) {
		        fullscreenIcon.classList.replace('fa-expand', 'fa-compress');
		    } else {
		        fullscreenIcon.classList.replace('fa-compress', 'fa-expand');
		    }
		}
		</script>
		<!-- ============================================================== -->
		<!-- 화면 Size변경 End -->
		<!-- ============================================================== -->
		
		<!-- ============================================================== -->
		<!-- modal Form 띄우기 Start -->
		<!-- ============================================================== -->
		<script type="text/javascript">
		//수정시 키는 readonly
		function modal_key_hidden(flag) {	
			// 공통대표
	        const codeCdInput     = document.getElementById("codeCd");
	        // 공통세부
	        const codeCd_oneInput  = document.getElementById("codeCd_one");
	        const codeGb_oneInput     = document.getElementById("codeGb_one");
	        const subCode_oneInput    = document.getElementById("subCode_one");
	        const inputs = [codeCdInput, codeCd_oneInput, subCode_oneInput,codeGb_oneInput];
	        if (flag !== 'I') {
		        const isReadOnly = flag !== 'I';
		        inputs.forEach(input => {
		            if (input) { // 요소가 존재하는지 확인
		                input.readOnly = isReadOnly;
		            }
		        });
		    }else{
		        const isReadOnly = flag == 'N';
		        inputs.forEach(input => {
		            if (input) { // 요소가 존재하는지 확인
		                input.readOnly = isReadOnly;
		            }
		        });	
		        //무조건 읽기만 합니다 
		        codeCd_oneInput.readOnly = true ;
		    }
	        if (flag !== 'I') {
	            $(codeGb_oneInput).css("pointer-events", "none").css("background-color", "#e9ecef"); // 비활성화된 느낌의 배경색 적용
	        } else {
	            $(codeGb_oneInput).css("pointer-events", "").css("background-color", ""); // 활성화
	        }
		}		
		function modal_Open(flag) {
			
			let modal_OpenFlag = true;
			const insertButton = document.getElementById('form_btn_ins');
		    const updateButton = document.getElementById('form_btn_udt');
		    const deleteButton = document.getElementById('form_btn_del');

		    // Hide all
		    insertButton.style.display = 'none';
		    updateButton.style.display = 'none';
		    deleteButton.style.display = 'none';
		
		    // Show button
		    switch (flag) {
		        case 'I': // Show Insert button
		            insertButton.style.display = 'inline-block';
		            modalHead.innerText  = "입력 모드입니다" ; 
		            break;
		        case 'U': // Show Update button
		            updateButton.style.display = 'inline-block';
		            modalHead.innerText  = "수정 모드입니다" ;
		            break;
		        case 'D': // Show Delete button
		            deleteButton.style.display = 'inline-block';
		            modalHead.innerText  = "삭제 모드입니다" ;
		            break;
		    }    
		    applyAuthControl(); //권한관리 (입력수정삭제 ) 모달뛰우기전 			
		    formValClear(inputZone.id);
		    
			if (flag !== 'I'){ 
				// 수정.삭제 모드 (대상확인)
				if (edit_Data) {
					// Value Setting
					formValueSet(inputZone.id,edit_Data);
					
				} else {
					modal_OpenFlag = false;
					messageBox("1","<h5>작업 할 Data가 선택되지 않았습니다. !!</h5><p></p><br>",mainFocus,"","");			
					return null;
				}
			}
			
			if (modal_OpenFlag) {
				// 모달을 드레그할 수 있도록 처리
			    // Make the DIV element draggable:	    
			    
				var element = document.querySelector('#' + modalName.id);
			    dragElement(element);
				//수정시 키는 readonly 
				modal_key_hidden(flag) ;
				
			    function dragElement(elmnt) {
			        var pos1 = 0, pos2 = 0, pos3 = 0, pos4 = 0;
			        // 어디든 클릭하여 움직여도 가능 (.modal-content)
			        // 타이틀 클릭하여 움직여만 가능 (.modal-header)
			        // 필요시 변경하여 사용하면 됨
			        if (elmnt.querySelector('.modal-header')) {
			            elmnt.querySelector('.modal-header').onmousedown = dragMouseDown;
			        } else {
			            elmnt.onmousedown = dragMouseDown;
			        }
			        function dragMouseDown(e) {
			            e = e || window.event;
			            //e.preventDefault(); // 기본 동작 방지
			            pos3 = e.clientX;
			            pos4 = e.clientY;
			            document.onmouseup = closeDragElement;
			            document.onmousemove = elementDrag;
			        }
		
			        function elementDrag(e) {
			            e = e || window.event;
			            //e.preventDefault(); // 기본 동작 방지
			            pos1 = pos3 - e.clientX;
			            pos2 = pos4 - e.clientY;
			            pos3 = e.clientX;
			            pos4 = e.clientY;
			            elmnt.style.top  = (elmnt.offsetTop - pos2)  + "px";
			            elmnt.style.left = (elmnt.offsetLeft - pos1) + "px";
			        }
		
			        function closeDragElement() {
			            document.onmouseup = null;
			            document.onmousemove = null;
			        }
			    }
		
			    function centerModal() {
			        const modal = document.querySelector('#' + modalName.id);
			        modal.style.top  = "50%";
			        modal.style.left = "50%";
			        modal.style.transform = "translate(-50%, -50%)";
			    }
			    // 모달 띄울 때 항상 중앙에 위치
			    $("#" + modalName.id).on('show.bs.modal', function () {	    	
			        centerModal();
			        var firstFocus = $(this).find('input:first');
			        setTimeout(function () {
		     	        $("#" + firstFocus.attr('id')).focus();
			        }, 500); // 포커스 강제 설정
			    });
			    // 모달 창 크기가 변경될 때도 중앙에 유지
			    window.addEventListener('resize', centerModal);
			    // 모달 띄우기
			    $("#" + modalName.id).modal('show');   
			    
			    if (getCookie("s_userid")) {
			        inputZone.querySelector("[name='regUser']").value = getCookie("s_userid");
			        inputZone.querySelector("[name='updUser']").value = getCookie("s_userid");
			    }

			    if (getCookie("s_connip")) {
			        inputZone.querySelector("[name='regIp']").value = getCookie("s_connip");
			        inputZone.querySelector("[name='updIp']").value = getCookie("s_connip");
			    }
			}
		}
		function fn_Potion() {
		    
			const modal = document.querySelector('#' + modalName.id);
		    modal.style.top  = "50%";
		    modal.style.left = "50%";
		    modal.style.transform = "translate(-50%, -50%)";    
		}
		</script>
		<!-- ============================================================== -->
		<!-- modal Form 띄우기 End -->
		<!-- ============================================================== -->
		
		<!-- ============================================================== -->
		<!-- DataTable 설정 Start -->
		<!-- ============================================================== -->
		<script type="text/javascript">
		function fn_FirstGridSet() {
			(function($) {
				 dataTable = $('#' + tableName.id).DataTable({	
						language : {
		 					search: "자 료 검 색 : ",
						    emptyTable: "데이터가 없습니다.",
						    lengthMenu: "_MENU_",
						    info: "현재 _START_ - _END_ / 총 _TOTAL_건",
						    infoEmpty: "데이터 없음",
						    infoFiltered: "( _MAX_건의 데이터에서 필터링됨 )",
						    loadingRecords: "대기중...",
						    processing: "잠시만 기다려 주세요...",
						    paginate: {"next": "다음", "previous": "이전"},
						},
						scrollX:        btm_Scroll,
						autoWidth:      auto_Width,				
					    scrollY:        page_Hight, 
					    scrollCollapse: p_Collapse,
					    select:         row_Select,					    
					    processing:     datWaiting,
					    paging:         page_Navig,
					    ordering:       hd_Sorting,					    
					    info:           info_Count,					    
		    			searching:      searchShow,
		    			search: {
		    	            return:     find_Enter,          	            
		    	        },		    	        
					    rowCallback: function(row, data, index) {
				            $(row).find('td').css('padding',colPadding); 
				        },				        
				        lengthMenu: [data_Count, data_Count],
				        pageLength: defaultCnt, 
					     // 페이지와 버튼 간격 넓히기      
						//	 dom: showButton   ? '<"row"<"col-sm-2"l><"col-sm-2"B><"col-sm-5"><"col-sm-3"f>>t<"row mt-2"<"col-sm-7"i><"col-sm-5"p>>'
						//	                   : '<"row"<"col-sm-2"l><"col-sm-7"><"col-sm-3"f>>t<"row mt-2"<"col-sm-7"i><"col-sm-5"p>>',

						// 페이지와 버튼 간격 좁히기 
					    dom: showButton  
					        ? '<"datatable-controls d-flex align-items-center justify-content-between"<"d-flex"<"mr-2"l><"mr-2"B><"ml-auto"f>>>' +
					          't' +
					          '<"row mt-2"<"col-sm-7"i><"col-sm-5"p>>'
					        : '<"datatable-controls d-flex align-items-center justify-content-between"<"d-flex"<"mr-2"l><"ml-auto"f>>>' +
					          't' +
					          '<"row mt-2"<"col-sm-7"i><"col-sm-5"p>>',
                        //
						     buttons: showButton
				             ? [
				            	{
				        		    extend: 'copy',
				        		    text:  copyBtn_nm,
				        		    title: copy_Title
				        		},
				        		{
				        			extend: 'excelHtml5',
				        		    text: excelBtnnm,
				        		    filename: function() {
				        		        var d = new Date();
				        		        var formattedDate = d.getFullYear() + 
				        		                            ('0' + (d.getMonth() + 1)).slice(-2) + 
				        		                            ('0' + d.getDate()).slice(-2) + '_' +
				        		                            ('0' + d.getHours()).slice(-2) + 
				        		                            ('0' + d.getMinutes()).slice(-2) + 
				        		                            ('0' + d.getSeconds()).slice(-2);
				        		        return excelFName + formattedDate;
				        		    },
				        		    title: excelTitle
				        		},  
				        		{
				        			extend: 'print',
				        			text: printBtnnm,
				        		    autoPrint: true,
				        		    title: printTitle,
				        		    customize: function(win) {
				        		        $(win.document.body).find('h1').text(printTitle);
				        		        $(win.document.body).css('font-size', '10pt');
				        		        $(win.document.body).find('table')
				        		            .addClass('compact')
				        		            .css('font-size', 'inherit');
				        		  }
				        		}]
				             : []
				        ,
			    		columns: gridColums,
				        order: muiltSorts,
					    columnDefs: [
					    	// 특정 열만 정렬
					    	{ 
					    		orderable: true,  
					    		targets: showSortNo 
					    	},					    	
					    	// 모든 나머지 열 정렬 불가능 설정
				            {
				                orderable: false,
				                targets: '_all'
				            },				            
				         	// column 숨김
				            { 
				            	visible: false, 
				            	targets: hideColums 
				            },
					        {
				            	targets: markColums,
					            render: function(data, type, row) {
					                return type === 'display' && data.length > txt_Markln ?
					                data.substr(0, txt_Markln) + '...' : data;
					            }
					        },				            
					        {
					            targets: ['_all'], 
					            createdCell: function (td, cellData, rowData, row, col) {
					                $(td).css('cursor', mousePoint);
					            }
					        }
					    ],
					    
					    ajax: dataLoad,
					});
				 
				// 전체 선택 체크박스 기능
			    $('#selectAll').on('click', function() {
			        var rows = dataTable.rows({ 'search': 'applied' }).nodes();
			        $('input[type="checkbox"]', rows).prop('checked', this.checked);
			    });
		
				
			    // 개별 체크박스 변경 시 전체 선택 체크박스 상태 업데이트
			    $('#' + tableName.id + ' tbody').on('change', 'input[type="checkbox"]', function() {
			        var allChecked = ($('input[type="checkbox"]:checked', dataTable.rows().nodes()).length === dataTable.rows().count());
			        $('#selectAll').prop('checked', allChecked);
			    });
			    
			    
			    // 입력 버튼 클릭 이벤트
			    $('#' + tableName.id + ' tbody').on('click', '.ins-btn', function() {
			        // 여기에 입력 로직을 구현하세요
			        
			    });
			    // 수정 버튼 클릭 이벤트
			    $('#' + tableName.id + ' tbody').on('click', '.upt-btn', function() {
			        var data = dataTable.row($(this).parents('tr')).data();
			        // 여기에 수정 로직을 구현하세요
			    });
		
			    // 삭제 버튼 클릭 이벤트
			    $('#' + tableName.id + ' tbody').on('click', '.del-btn', function() {
			    	
			    	var data = dataTable.row($(this).parents('tr')).data();
			    	
			    	messageBox("9","<h5>정말로 삭제하시겠습니까 ? 요양기관코드 : " + data.hospCd + " 입니다. </h5><p></p><br>",mainFocus,"","");
			    	confirmYes.addEventListener('click', () => {
			    		// Yes후 여기서 처리할 로직 구현
			    		
			    		// grid data 삭제
			    		dataTable.row($(this).parents('tr')).remove().draw();    		 
			    		messageDialog.hide();
			    		
			        });
			    });
			    
			    // 컬럼 Click과 CheckBox를 이벤트 동작이 동시에 일어나 분리함  
			    dataTable.on('click', 'td', function(e) {
			    	var column = $(this).index();        
			        var $row = $(this).closest('tr');
			        var $checkbox = $row.find('input[type="checkbox"]');
			        
			        // 체크박스가 아닌 다른 부분을 클릭했을 때 방지하기 위해 column순번 넣음
			        if ((!$(e.target).is(':checkbox')) & column === 0) {
			            e.preventDefault();         // 기본 동작 방지
			            $checkbox.trigger('click'); // 체크박스 클릭 이벤트 트리거
			        }
			    });
			    // 체크박스 클릭 이벤트
			    dataTable.on('change', 'input[type="checkbox"]', function(e) {
			        e.stopPropagation(); // 이벤트 전파 중지
			        var $row = $(this).closest('tr');
			    });
			    
			    /* row data선택 후 value set start */
			    dataTable.on('click', 'tbody tr', function() {
				    edit_Data = dataTable.row(this).data();
				});	    
			    /* 싱글 선택 start */
			    if (row_Select) {
				    dataTable.on('click', 'tbody tr', (e) => {
				  	    let classList = e.currentTarget.classList;
				  	 
				  	    if (!classList.contains('selected')) {
				  	    	dataTable.rows('.selected').nodes().each((row) => row.classList.remove('selected'));
				  	        classList.add('selected');
				  	    } 
				  	});    
			    }
				//더블클릭시 수정모드  
			    $('#' + tableName.id + ' tbody').on('dblclick', 'tr', function () {
			        let table = $('#' + tableName.id).DataTable();
			        let rowData = table.row(this).data(); // 해당 행 데이터 가져오기
			        modal_Open('U', rowData);
			    });	
				//datatable(jquery) 옵션관련 label을 span 변환 
				 $(document).ready(function() {
	                 let replaceLabelWithSpan = function(forValue) {
	                     let $label = $("label[for='" + forValue + "']");
	                     if ($label.length) {
	                         let $span = $("<span>").html($label.html()).attr("id", $label.attr("for"));
	                         $label.replaceWith($span);
	                     }
	                 };
	                 replaceLabelWithSpan('dt-search-0');
	                 replaceLabelWithSpan('dt-search-1');
	                 replaceLabelWithSpan('dt-length-0');
	                 replaceLabelWithSpan('dt-length-1');
	             });
				
			})(jQuery);
		}	   
		
		//ajax 함수 정의
		function dataLoad(data, callback, settings) {
		
			// var table = $(settings.nTable).DataTable();
		    // table.processing(true); // 처리 중 상태 시작
				
		    let find = {};
		   	
		   	for (let findValue of findValues) {
		   		let key = findValue.id === "fee_type1" ? "fee_type" : findValue.id;
		   		find[key] = findValue.val;
		   	}
		   	
		    $.ajax({
		        type: "POST",
		        url: ctx + "/base/commMstList.do",
		        data: find,
		        dataType: "json",
		        
		        // timeout: 10000, // 10초 후 타임아웃
		        beforeSend : function () {
		        	
				},
		        success: function(response) {
		        	// table.processing(false); // 처리 중 상태 종료
		            if (response && Object.keys(response).length > 0) {
		            	callback(response);
		            } else {
		            	callback([]); // 빈 배열을 콜백으로 전달
		            }
		        },
		        error: function(jqXHR, textStatus, errorThrown) {
		        	// table.processing(false); // 처리 중 상태 종료		                    
		            callback({
		                data: []
		            });
		            // table.clear().draw(); // 테이블 초기화 및 다시 그리기
		        }
		    });
		    
		    
		}
		
		
		// DataTable에 자료 담기 Start	   
		function fn_FindData() {
			cdtmpedit_Data = null;
			// 조회조건이 있을 경우	
			if (findValues && findValues.length > 0) {
				
				// 조회조건시 문자 길이가 있을 경우
				if (findTxtln > 0) {
						
					const foundItem = findValues.find(item => item.chk === true);
		
					if (foundItem !== undefined) {
						
						const index = findValues.findIndex(item => item.id === foundItem.id);
						
					    let { kCount, eCount, nCount, tCount } = getLengthCounts(findValues[index].val);
						
					    if (tCount >= findTxtln) {
			                fn_FindDataTable(); 	
						} else {
							messageBox("4","조회시 " + findTxtln + "글자 이상 " + getCodeMessage("A001"),findValues[index].id,"","");
						}
					    
					} else {
					    
					    messageBox("4","글자수 " + findTxtln + "글자 이상 조건이 있지만 조회 객체에는 true설정 안됨 !!","","","");			    
					}
					
				} else {
					fn_FindDataTable();
				}
			} else {
				fn_FindDataTable();
			}
			
		}
		
		function fn_FindDataTable() {
			if (firstflag) {
				firstflag = false;
				tableName.style.display = 'inline-block';
				fn_FirstGridSet();	
			} else {
				dataTable.ajax.reload();
			}
			edit_Data = null;
			// 재조회시 전체 선택 체크박스 해제
			$("#selectAll").prop("checked", false);
		}
		
		function fn_re_load(){
			if (findValues && findValues.length > 0) {
				fn_FindData();
			} 
		}
		//DataTable에 자료 담기 End
		</script>
		<!-- ============================================================== -->
		<!-- DataTable 설정 End -->
		<!-- ============================================================== -->
		
		<!-- ============================================================== -->
		<!-- 입력, 수정, 삭제 Start -->
		<!-- ============================================================== -->
		<script type="text/javascript">
		//Modal Form에서 입력
		//일력값 오류체크및 서버데이타전달(json) 
		function validateForm() {
		    const results = formValCheck(inputZone.id, {
		    	codeCd:      { kname: "대표코드"   , k_min: 3, k_max: 20, k_req: true, k_spc: true, k_clr: true },
		    	codeNm:      { kname: "대표명칭"  , k_req: true },
		    	startDt:     { kname: "시작일자"},
		    	endDt:       { kname: "종료일자"}
		    });
		    return results;
		}
		//그리드상 데이타생성및 수정 작업
		function newuptData() {
        	let newData = {
        		codeCd:      $('#codeCd').val(),
        		codeNm:      $('#codeNm').val(), 
        		startDt:     $('#startDt').val(),
        		endDt:       $('#endDt').val()
			    };
		    return newData;
		}	     
		function fn_Insert(){
			const results = validateForm();
			if (results)
			{
				let dats = [];
				let data = {};
		        results.forEach(result => {
		        	if (format_convert.length > 0) {
		        		if (format_convert.includes(result.id)) {
				            data[result.id] = replaceMulti(result.val,'-','/');		        		
			        	}else{
			        		data[result.id] = result.val;
			        	}
		        	}else{
		        		data[result.id] = result.val;
		        	}	
		        });
				
		        dats.push(data);	    
			    $.ajax({
			            type: "POST",
			            url: ctx + "/base/commMstInsert.do",
			            data: JSON.stringify(dats),
			            contentType: "application/json",
			    	    dataType: "json",
			            success: function(response) {
			            	// checkbox, 자동순번은 넣지 않습니다.
			            	// *******단, 나머지 컬럼은 반드시 기술해야 합니다. 
			            	let newData = newuptData();
	
			            	dataTable.row.add(newData).draw(false);
			            	
			            	messageBox("1","<h5> 정상처리 되었습니다 ...... </h5><p></p><br>",mainFocus,"","");	            	
			            	$("#" + modalName.id).modal('hide');
			            	
			        	},
			        	error: function(xhr, status, error) {
				         	switch (xhr.status){  
				         	     case 500: messageBox("5","<h5>서버에 문제가 발생했습니다.</h5>" +  
			                               "<h5>잠시후 다시, 시도해주십시요. !!</h5>",mainFocus,"","");
				        		    break;
				         	     case 400:
				        		    messageBox("5","<h5>기존자료가 존재합니다.</h5>" +  
			                               "<h5>다시 확인하고, 시도해주십시요. !!</h5>",mainFocus,"","");
				        		    break;
				        		 defalut:  
				                     messageBox("5", "<h5>알 수 없는 오류가 발생했습니다.</h5>" +  
			                                   "<h5>관리자에게 문의하세요.</h5>", mainFocus, "", "");
			                        break;
				        		end    
				           	}
			        	}	
			    });
			}
		}
		// Modal Form에서 수정
		function fn_Update() {
		    // 1. 입력값 검증 및 유효성 검사
            const results = validateForm();
		    if (results) {
		        // 2. 데이터 수집
		        let data = {};
		        results.forEach(result => {
		        	if (format_convert.length > 0) {
		        		if (format_convert.includes(result.id)) {
				            data[result.id] = replaceMulti(result.val,'-','/');		        		
			        	}else{
			        		data[result.id] = result.val;
			        	}
		        	}else{
		        		data[result.id] = result.val;
		        	}	
  	
		        });
		
		        // 3. 선택된 행의 Primary Key 가져오기
		        var selectedRows = dataTable.rows('.selected');
		        let keys = dataTableKeys(dataTable, selectedRows);
		
		        // 4. Primary Key와 입력 데이터 병합 (배열로 만들어 서버에 전송)
		        let mergeData = keys.map(key => ({ ...data, ...key }));
		        // 5. AJAX로 서버 업데이트 요청
		        $.ajax({
		            type: "POST",
		            url: ctx + "/base/commMstUpdate.do",
		            data: JSON.stringify(mergeData), // JSON 변환
		            contentType: "application/json",
		            dataType: "json",
		            success: function(response) {
		                console.log("업데이트 성공", response);
		                // 6. DataTable에 변경된 값 반영
		                let updatedData = newuptData();		                

		                selectedRows.every(function(rowIdx) {
		                    let rowData = this.data();
		                    Object.keys(updatedData).forEach(function(key) {
		                    	rowData[key] = updatedData[key];
		                    });
		                    this.data(rowData);
		                });
		
		                dataTable.draw(false);
		                
		                // 7. 모달 닫기 및 성공 메시지 표시
		                $("#" + modalName.id).modal('hide');
		                messageBox("1", "<h5> 정상적으로 업데이트되었습니다. </h5>", mainFocus, "", "");
		            },
		            error: function(xhr, status, error) {
		                console.error("업데이트 실패", xhr.responseText);
		                messageBox("5", "<h5>서버에 문제가 발생했습니다.</h5><h5>잠시 후 다시 시도해주세요.</h5>", mainFocus, "", "");
		            }
		        });
		    }
		}

		// Modal Form에서 삭제
		function fn_Delete(){
			let isKey = false;
			// success:  성공 또는 완료를 나타내는 녹색 체크 마크 아이콘
			// error:    오류나 실패를 나타내는 빨간색 X 아이콘
			// warning:  주의나 경고를 나타내는 노란색 느낌표 아이콘
			// info:     정보를 나타내는 파란색 i 아이콘
			// question: 질문이나 확인을 나타내는 파란색 물음표 아이콘	
			Swal.fire({title:'삭제여부',text:'정말 삭제 하시겠습니까 ?', icon:'question' ,
					   showCancelButton:true,confirmButtonText:'예',cancelButtonText:'아니오',
					   customClass: {
						   popup: 'small-swal'}
			     }).then((result) => {
				// 사용자가 '예' 버튼을 클릭한 경우
				let data = {};
				if (result.isConfirmed) {
					// (수정.삭제 primaryKey로 조회)			
				    // primaryKey로 설정된 컬럼 찾기 
				    var selectedRows = dataTable.rows('.selected');
					let keys = dataTableKeys(dataTable, selectedRows);
					if (keys.length > 0) {	        	
						$.ajax({
				            type: "POST",
				            url: ctx + "/base/commMstDelete.do",
				            data: JSON.stringify(keys),	    	    
				    	    contentType: "application/json",
				    	    dataType: "json",
				            success: function(response) {
				            	Swal.fire({
						            title: '처리확인',
						            text:  '정상처리 되었습니다. ',
						            icon:  'success',
						            confirmButtonText: '확인',
						            timer: 1500, // 1.5초후 없어짐
						            timerProgressBar: true,
						            showConfirmButton: false,
						            customClass: {
										   popup: 'small-swal'}
						        });
							    // 선택된 행 삭제
							    selectedRows.remove().draw();
							    // 삭제 후 선택 초기화
							    selectedRow = null; 
							    $("#" + modalName.id).modal('hide');
		
				        	},
				        	error: function(xhr, status, error) {
				        		Swal.fire({
						            title: '에러확인',
						            text:  '문제 발생, 잠시후 다시 하십시요.',
						            icon:  'error',
						            confirmButtonText: '확인',
						            timer: 1500, // 1.5초후 없어짐
						            timerProgressBar: true,
						            showConfirmButton: false,
						            customClass: {
										   popup: 'small-swal'}
						        });
				        	}
					    });
							
					} else {
						Swal.fire({
				            title: '오류확인',
				            text:  '삭제 Key가 존재하지 않습니다. ',
				            icon:  'warning',
				            confirmButtonText: '확인',
				            timer: 1500, // 1.5초후 없어짐
				            timerProgressBar: true,
				            showConfirmButton: false ,
				            customClass: {
								   popup: 'small-swal'}
				        });
					}
				
				} else if (result.isDismissed) {
					Swal.fire({
			            title: '취소확인',
			            text:  '작업이 취소 되었습니다. ',
			            icon:  'info',
			            confirmButtonText: '확인',
			            timer: 1000, // 1.5초후 없어짐
			            timerProgressBar: true,
			            showConfirmButton: false ,
			            customClass: {
							   popup: 'small-swal'}
			        });
				}
			});
		}
		// Check된 자료 찾아 삭제
		function fn_findchk(){
			let isKey = false; 	    
		 	// success:  성공 또는 완료를 나타내는 녹색 체크 마크 아이콘
			// error:    오류나 실패를 나타내는 빨간색 X 아이콘
			// warning:  주의나 경고를 나타내는 노란색 느낌표 아이콘
			// info:     정보를 나타내는 파란색 i 아이콘
			// question: 질문이나 확인을 나타내는 파란색 물음표 아이콘	
			Swal.fire({title:'삭제여부',text:'정말 삭제 하시겠습니까 ?', 
				       icon:'question' ,
					   showCancelButton:true,confirmButtonText:'예',cancelButtonText:'아니오',
					   customClass: {
						   popup: 'small-swal'}
			          }).then((result) => {

               	  // 사용자가 '예' 버튼을 클릭한 경우
				if (result.isConfirmed) {
					// 체크박스가 ':checked'인 행만 선택
					let selectedRows = dataTable.rows(function (idx, data, node) {
					    let $row = $(node); // 현재 행의 DOM 노드
					    let $checkbox = $row.find('input[type="checkbox"]'); // 체크박스 찾기
					    return $checkbox.is(':checked'); // 체크된 행만 필터링
					});
					
					let keys = dataTableKeys(dataTable, selectedRows);
					
			        if (keys.length > 0) {
						$.ajax({
				            type: "POST",
				            url: ctx + "/user/commMstDelete.do",    	    
				    	    data: JSON.stringify(keys),	    	    
				    	    contentType: "application/json",
				    	    dataType: "json",
				            success: function(response) {
				            	Swal.fire({
						            title: '처리확인',
						            text:  '정상처리 되었습니다. ',
						            icon:  'success',
						            confirmButtonText: '확인',
						            timer: 1500, // 1.5초후 없어짐
						            timerProgressBar: true,
						            showConfirmButton: false ,
						            customClass: {
										   popup: 'small-swal'}
						        });
				            	// 선택된 행 삭제
							    selectedRows.remove().draw();
							    // 삭제 후 선택 초기화
							    selectedRow = null; 
				        	},
				        	error: function(xhr, status, error) {
				        		Swal.fire({
						            title: '에러확인',
						            text:  '문제 발생, 잠시후 다시 하십시요.',
						            icon:  'error',
						            confirmButtonText: '확인',
						            timer: 1500, // 1.5초후 없어짐
						            timerProgressBar: true,
						            showConfirmButton: false ,
						            customClass: {
										   popup: 'small-swal'}
						        });
				        	}
					    });
							
					} else {
						
						Swal.fire({
				            title: '오류확인',
				            text:  '삭제 Key가 존재하지 않습니다. ',
				            icon:  'warning',
				            confirmButtonText: '확인',
				            timer: 1500, // 1.5초후 없어짐
				            timerProgressBar: true,
				            showConfirmButton: false ,
				            customClass: {
								   popup: 'small-swal'}
				        });
					}
				} else if (result.isDismissed) {
					Swal.fire({
			            title: '취소확인',
			            text:  '작업이 취소 되었습니다. ',
			            icon:  'info',
			            confirmButtonText: '확인',
			            timer: 1500, // 1.5초후 없어짐
			            timerProgressBar: true,
			            showConfirmButton: false ,
			            customClass: {
							   popup: 'small-swal'}
			        });
				}
			});
		}
		</script>	
		<!-- ============================================================== -->
		<!-- 입력, 수정, 삭제 End -->
		<!-- ============================================================== -->
			
		<!-- ============================================================== -->
		<!-- 기타 정보 Start -->
		<!-- ============================================================== -->
		<script type="text/javascript">
		// key Setting
		function dataTableKeys(dataTable, selectedRows) {
			// 데이터 객체 초기화
			let  keysID = []; 
			if (selectedRows.count() > 0) {
			    // 선택된 행의 데이터 가져오기
			    selectedRows.every(function(rowIdx, tableLoop, rowLoop) {
			        var rowData = this.data(); // 현재 행의 데이터 가져오기
			        let  key_ID = {};
			        // rowData가 배열이 아니라 객체 형태일 경우
			        if (rowData && typeof rowData === "object") {
			        	// primaryKey로 설정된 컬럼 찾기
				        dataTable.settings()[0].aoColumns.forEach(function(column, index) {
				            if (column.primaryKey) {
				            	// primaryKey로 name으로 id 설정
				            	key_ID[column.name] = rowData[column.data]; 
				            }	
				        });
		
				        // 객체를 배열에 추가
				        keysID.push(key_ID);
			        } 
			    });
			}
			return keysID;
		}
		
		// 첫조회 확인
		function find_Check() {
			if (!firstflag){
				
				if (findTxtln > 0) {
					
					const foundItem = findValues.find(item => item.chk === true);
		
					if (foundItem !== undefined) {
						
						const index = findValues.findIndex(item => item.id === foundItem.id);
						
					    let { kCount, eCount, nCount, tCount } = getLengthCounts(findValues[index].val);
						
					    if (tCount >= findTxtln) {
					    	tableName.style.display = 'inline-block';
							fn_FirstGridSet();	
						} else {
							firstflag = true;
							messageBox("4","조회시 " + findTxtln + "글자 이상 " + getCodeMessage("A001"),findValues[index].id,"","");
						}
					    
					} else {
						firstflag = true;
					    messageBox("4","글자수 " + findTxtln + "글자 이상 조건이 있지만 조회 객체에는 true설정 안됨 !!",mainFocus,"","");			    
					}
					
				} else {
					tableName.style.display = 'inline-block';
					fn_FirstGridSet();
				}
		    }	
			$("#" + mainFocus).focus();
		}
		// 공통담기
		function comm_Check() {			
			if (list_code.length > 0) {
				$.ajax({
				    type: "POST",
				    url: ctx + "/base/commList.do",    
				    data: {
				        listGb: list_flag,
				        listCd: list_code
				    },
				    dataType: "json",
				 	
				    beforeSend : function () {
				    	
					},
				    success: function(response) {
				   	
				        const commList = response.data || [];
				        
				        for (var i = 0; i < select_id.length; i++) {
				            
				        	let select = $('#' + select_id[i]);
				            select.empty();
				            
				            let filteredItems = commList.filter(item => item.codeCd === list_code[i]);
				            
				            if (filteredItems.length > 0) {
				            	if (firstnull[i] === "Y")
				            		select.append('<option value=""></option>');
				            		
				            	filteredItems.forEach(function (item) {
				                    select.append('<option value=' + item.subCode + '>' + item.subCodeNm + '</option>');
				                });
				            } else {
				                select.append('<option value="">No options</option>');
				            }
				        }
				    },
				    error: function(jqXHR, textStatus, errorThrown) {
				    	console.error("Status:   " + jqXHR.status);
				        console.error("Response: " + jqXHR.responseText);
				    }
				});
			}
		}
			
		
		//mask 설정
		$(function(e) {
		    "use strict";
		    $(".date1-inputmask").inputmask("9999-99-99"),
		    $(".phone-inputmask").inputmask("(999)-9999-9999"),
		    $(".email-inputmask").inputmask({
		        mask: "*{1,20}[.*{1,20}][.*{1,20}][.*{1,20}]@*{1,20}[*{2,6}][*{1,2}].*{1,}[.*{2,6}][.*{1,2}]",
		        greedy: !1,
		        onBeforePaste: function(n, a) {
		            return (e = e.toLowerCase()).replace("mailto:", "")
		        },
		        definitions: {
		            "*": {
		                validator: "[0-9A-Za-z!#$%&'*+/=?^_`{|}~/-]",
		                cardinality: 1,
		                casing: "lower"
		            }
		        }
		    })
		});
		
		// modal EnterKey 
		document.addEventListener('DOMContentLoaded', () => {
			inputEnterFocus(inputZone.id);
		
		});
	
		// Table Heads 정리하기
		if (c_Head_Set.length > 0) {
		    const thead = document.createElement('thead');
		    thead.id = 'tableHead';
		
		    const tr = document.createElement('tr');
		
		    // 체크박스 열 추가
		    if (s_CheckBox) {
		        const th = document.createElement('th');
		        th.innerHTML = '<input type="checkbox" id="selectAll">';
		        th.classList.add('dt-body-center'); // 체크박스는 가운데 정렬
		        tr.appendChild(th);
		    }
		
		    // 자동 번호 열 추가
		    if (s_AutoNums) {
		        const th = document.createElement('th');
		        th.textContent = 'No';
		        th.classList.add('dt-body-center'); // 번호도 가운데 정렬
		        tr.appendChild(th);
		    }
		
		    // 헤더 배열을 순회하며 <th> 추가
		    c_Head_Set.forEach(header => {
		        const th = document.createElement('th');
		        th.textContent = header.name; // 컬럼명 설정
		        th.classList.add(header.className); // c_Head_Set에서 정의된 className 적용
		        tr.appendChild(th);
		    });
		
		    thead.appendChild(tr);
		
		    // 기존 thead가 있으면 대체하고 없으면 새로 추가
		    const existingThead = tableName.querySelector('thead');
		    if (existingThead) {
		        tableName.removeChild(existingThead);
		    }
		    tableName.insertBefore(thead, tableName.firstChild);
		}

		// Table Columns 정리하기
        if (columnsSet.length > 0) {
        	gridColums = [];
        	let setnum = 0;
        	if (s_CheckBox) {
	   			gridColums.push({ data: null, orderable: false, searchable: false, className: 'select-checkbox dt-body-center', width: '34px',   /* 2026-12-08 표가 카드 폭을 다 쓰게 되면서 폭 없는 칸(체크·No)이 남는 폭을 가져갔다 → 두 칸은 좁게 못 박고 남는 폭은 코드명칭으로 */
	               	render: function (data, type, full, meta) {
	                   	return '<input type="checkbox" name="id[]" value="' + $('<div/>').text(data.id).html() + '">';
	               	}
	           	});
	   			setnum++;
       	 	}
        	if (s_AutoNums) {
        		gridColums.push({ data: null, orderable: false, searchable: false, className: 'dt-body-center', width: '46px',
                    render: function (data, type, row, meta) {
                        return meta.row + 1; // 자동순번: 현재 행 번호
                    }
                });
        		setnum++;
            }
        	let mark_Colnm = []; 
        	let show_Sorts = [];
        	let hide_Colnm = [];
        	let muilt_Sort = [];
        	for (let i = 0; i < columnsSet.length; i++) {
        		gridColums.push(columnsSet[i]);
        		for (let a = 0; a < markColums.length; a++) {
        			if (markColums[a] === columnsSet[i].data) {
        				mark_Colnm.push(setnum+i);
        			}
        		}
        		for (let b = 0; b < showSortNo.length; b++) {
        			if (showSortNo[b] === columnsSet[i].data) {
        				show_Sorts.push(setnum+i);
        			}
        		}
        		for (let c = 0; c < hideColums.length; c++) {
        			if (hideColums[c] === columnsSet[i].data) {
        				hide_Colnm.push(setnum+i);
        			}
        		}
        		for (let d = 0; d < muiltSorts.length; d++) {
        			if (muiltSorts[d][0] === columnsSet[i].data) {
        				muilt_Sort.push(setnum+i); 
        				muilt_Sort.push(muiltSorts[d][1]);
        			}
        		}
        	}
        	if (mark_Colnm.length > 0) { markColums = mark_Colnm; }
        	if (show_Sorts.length > 0) { showSortNo = show_Sorts; }
        	if (hide_Colnm.length > 0) { hideColums = hide_Colnm; }
        	if (muilt_Sort.length > 0) {        		
        		muiltSorts = [];
	        	for (let j = 0; j < muilt_Sort.length; j += 2) {
	        		muiltSorts.push([muilt_Sort[j],muilt_Sort[j + 1]]);
	        	}
        	}
        }
		// 조회 조건 담기
		function findField(element) {
			
			const index = findValues.findIndex(item => item.id === element.id);
		
			if (index !== -1) {
			    findValues[index].val = element.value;
			} else {
			    findValues.push({ id: element.id, val: element.value });
			}
		}
		// 조회 조건에서 input Field가 있으면 EnterKey 후 검색 (단, input Field에서 함수 호출 해야됨)
		function findEnterKey() {
		    if (event.key === 'Enter') {
		    	fn_FindData(); 
		    }
		}
		$(document).ready(function () {
		    // 모달이 열릴 때 카카오 주소 검색 실행
		    initCdResultsTable(); //계약관리   
 
		});

        //공동새부 전역변수 
        var cdedit_Data = null;
        var cdtmpedit_Data = null;
		var cd_tableName  = document.getElementById('cd_tableName');
		var cd_modalName  = document.getElementById('cd_modalName');
		var cd_inputZone  = document.getElementById('cd_inputZone');
		var cd_dataTable  = new DataTable();
		cd_dataTable.clear();
		function cd_validateForm() {
		    const results = formValCheck(cd_inputZone.id, {
		    	codeGb_one:       { kname: "상세구분", k_req: true, k_spc: true, k_clr: true },
		    	subCode_one:      { kname: "상세코드", k_req: true },
		    	subCodeNm_one:    { kname: "상세코드명", k_req: true },
		    	startDt_one:      { kname: "적용시작일" },
		    	endDt_one:        { kname: "적용종료일"},
		    	sort_one:         { kname: "정렬" },
		    	useYn_one:        { kname: "사용여부"},
		    });
		    return results;
		}
		//그리드상 데이타생성및 수정 작업
		function cd_newuptData() {
        	let cd_newData = {
        		codeGb_one:     $('#codeGb_one').val(),
        		codeCd_one:     $('#codeCd_one').val(),
            	dtlCodeNm_one:  $('#dtlCodeNm_one').val(),
        		subCode_one:    $('#subCode_one').val(),
        		subCodeNm_one:  ($('#subCodeNm_one').val() || '').replace(/\r\n|\r|\n/g, '\\r\\n'),
        		startDt_one:    $('#startDt_one').val(),
        		endDt_one:      $('#endDt_one').val(),
        		sort_one:       $('#sort_one').val(),
        		useYn_one:      $('#useYn_one').val(),
        		prop1_one:      $('#prop1_one').val(),
        		prop2_one:      $('#prop2_one').val(),
        		prop3_one:      $('#prop3_one').val(),
        		prop4_one:      $('#prop4_one').val(),
        		prop5_one:      $('#prop5_one').val(),
			    };
		    return cd_newData;
		}
		//	
		function initCdResultsTable() {
		  if (!$.fn.DataTable.isDataTable('#' + cd_tableName.id)) {
		   	cd_dataTable =  $('#' + cd_tableName.id).DataTable({  // 올바르게 닫힌 선택자
		            language: {
						search: "자 료 검 색 : ",
					    emptyTable: "데이터가 없습니다.",
					    lengthMenu: "_MENU_",
					    info: "현재 _START_ - _END_ / 총 _TOTAL_건",
					    infoEmpty: "데이터 없음",
					    infoFiltered: "( _MAX_건의 데이터에서 필터링됨 )",
					    loadingRecords: "대기중...",
					    processing: "잠시만 기다려 주세요...",
					    paginate: {"next": "다음", "previous": "이전"},
		            },
		   		    responsive:    false,
		            autoWidth:     false,
		            ordering:      false,
		            searching:     true, // 검색 기능 제거 searching:      searchShow,
		            lengthChange:  true, // 페이지당 개수 변경 옵션 제거
		            info:          info_Count,
		            paging:        true, // 페이징 제거
		            scrollY:       page_Hight, // 세로 스크롤 추가
		            fixedHeader: true, // 헤더 고정
		            search: {
	    	            return:  false,          	            
	    	        },	
				    rowCallback: function(row, data, index) {
			            $(row).find('td').css('padding',colPadding); 
			        },	
			        lengthMenu: [data_Count, data_Count],
			        pageLength: defaultCnt, 
					// 페이지와 버튼 간격 좁히기 
				    dom: showButton  
				        ? '<"datatable-controls d-flex align-items-center justify-content-between"<"d-flex"<"mr-2"><"mr-2"B><"ml-auto"f>>>' +
				          't' +
				          '<"row mt-2"<"col-sm-7"i><"col-sm-5"p>>'
				        : '<"datatable-controls d-flex align-items-center justify-content-between"<"d-flex"<"mr-2"><"ml-auto"f>>>' +
				          't' +
				          '<"row mt-2"<"col-sm-7"i><"col-sm-5"p>>',
                    //
					     buttons: showButton
			             ? [
			            	{
			        		    extend: 'copy',
			        		    text:  copyBtn_nm,
			        		    title: copy_Title
			        		},
			        		{
			        			extend: 'excelHtml5',
			        		    text: excelBtnnm,
			        		    filename: function() {
			        		        var d = new Date();
			        		        var formattedDate = d.getFullYear() + 
			        		                            ('0' + (d.getMonth() + 1)).slice(-2) + 
			        		                            ('0' + d.getDate()).slice(-2) + '_' +
			        		                            ('0' + d.getHours()).slice(-2) + 
			        		                            ('0' + d.getMinutes()).slice(-2) + 
			        		                            ('0' + d.getSeconds()).slice(-2);
			        		        return excelFName + formattedDate;
			        		    },
			        		    title: excelTitle
			        		},  
			        		{
			        			extend: 'print',
			        			text: printBtnnm,
			        		    autoPrint: true,
			        		    title: printTitle,
			        		    customize: function(win) {
			        		        $(win.document.body).find('h1').text(printTitle);
			        		        $(win.document.body).css('font-size', '10pt');
			        		        $(win.document.body).find('table')
			        		            .addClass('compact')
			        		            .css('font-size', 'inherit');
			        		    }
			        		}]
			             : []
			        ,
		    		columns: gridColums,
			        order:   muiltSorts,
				    columnDefs: [
				    	// 특정 열만 정렬
				    	{ 
				    		orderable: true,  
				    		targets: showSortNo 
				    	},					    	
				    	// 모든 나머지 열 정렬 불가능 설정
			            {
			                orderable: false,
			                targets: '_all'
			            },				            
			         	// column 숨김
			            { 
			            	visible: false, 
			            	targets: hideColums 
			            },
				        {
			            	targets: markColums,
				            render: function(data, type, row) {
				                return type === 'display' && data.length > txt_Markln ?
				                data.substr(0, txt_Markln) + '...' : data;
				            }
				        },				            
				        {
				            targets: ['_all'], 
				            createdCell: function (td, cellData, rowData, row, col) {
				                $(td).css('cursor', mousePoint);
				            }
				        }
				    ],
		            columns: [
		            	{ title: "코드구분",    data: "codeGb_one"     ,  visible: false  , name: 'keycodeGb'           , primaryKey: true },
		            	{ title: "구분명칭",    data: "dtlCodeNm_one"  ,  className: "text-center", defaultContent: ''},
		            	{ title: "대표코드",    data: "codeCd_one"     ,  visible: false  , name: 'keycodeCd'           , primaryKey: true },
		            	{ title: "세부코드",    data: "subCode_one"    ,  className: "text-center" , name: 'keysubCode' , primaryKey: true }, 
		            	{ title: "세부코드명칭", data: "subCodeNm_one"  ,  className: "text-left" ,  width: '300px',} ,
		            	{ title: "적용일자",    data: "startDt_one"    ,  className: "text-center" , 
			                render: function(data, type, row) {
					            	if (type === 'display') {
					            		return getFormat(data,'d1')
					                }
					                return data;
			                }        
					     },
					     { title: "종료일자",  data: "endDt_one",      className: "text-center" , 
				                render: function(data, type, row) {
						            	if (type === 'display') {
						            		return getFormat(data,'d1')
						                }
						                return data;
				                }        
						 },
					    { title: "순서",      data: "sort_one",         className: "text-right" },  
		            	{ title: "사용여부",   data: "useYn_one",     className: "text-center"}  
		            ],
		            ajax: cdontLoad,   
				});                               
			    // 입력 버튼 클릭 이벤트
			    $('#' + cd_tableName.id + ' tbody').on('click', '.ins-btn', function() {
			        // 여기에 입력 로직을 구현하세요
			        
			    });
			    // 수정 버튼 클릭 이벤트
			    $('#' + cd_tableName.id + ' tbody').on('click', '.upt-btn', function() {
			        var data = cd_dataTable.row($(this).parents('tr')).data();
			        // 여기에 수정 로직을 구현하세요
			    });
		
			    // 삭제 버튼 클릭 이벤트
			    $('#' + cd_tableName.id + ' tbody').on('click', '.del-btn', function() {
			    	var data = cd_dataTable.row($(this).parents('tr')).data();
			    	messageBox("9","<h5>정말로 삭제하시겠습니까 ? 요양기관기호 : " + data.hospCdone + " 입니다. </h5><p></p><br>",mainFocus,"","");
			    	confirmYes.addEventListener('click', () => {
			    		// Yes후 여기서 처리할 로직 구현
			    		// grid data 삭제
			    		cd_dataTable.row($(this).parents('tr')).remove().draw();    		 
			    		messageDialog.hide();
			    		
			        });
			    });
		   	//row 모든데이타 자동 가져오기(모달창에서 데이타 조건없이뿌려짐)  
		   	    $('#' + cd_tableName.id + ' tbody').on('click', 'tr', function() {
		        	  cdedit_Data = cd_dataTable.row(this).data(); // 선택한 행 데이터 저장
		        });  
			    /* 싱글 선택 start */
			    if (row_Select) {
			    	cd_dataTable.on('click', 'tbody tr', (e) => {
				  	    let classList = e.currentTarget.classList;
				  	 
				  	    if (!classList.contains('selected')) {
				  	    	cd_dataTable.rows('.selected').nodes().each((row) => row.classList.remove('selected'));
				  	        classList.add('selected');
				  	    } 
				  	});    
			    }	
				//더블클릭시 수정모드  
			    $('#' + cd_tableName.id + ' tbody').on('dblclick', 'tr', function () {
			        let table = $('#' + cd_tableName.id).DataTable();
			        let rowData = table.row(this).data(); // 해당 행 데이터 가져오기
			        cd_modal_Open('U', rowData);
			    });	
				//datatable(jquery) 옵션관련 label을 span 변환 
				 $(document).ready(function() {
	                 let replaceLabelWithSpan = function(forValue) {
	                     let $label = $("label[for='" + forValue + "']");
	                     if ($label.length) {
	                         let $span = $("<span>").html($label.html()).attr("id", $label.attr("for"));
	                         $label.replaceWith($span);
	                     }
	                 };

	                 replaceLabelWithSpan('dt-search-0');
	                 replaceLabelWithSpan('dt-length-0');
	                 replaceLabelWithSpan('dt-length-1');
	             });
		    }
		}
		//메인그리드 클릭시 
		function cdontLoad(data, callback, settings) {
			$('#' + tableName.id).on("click", "tr", function () {
				cdedit_Data = null ;
				cdtmpedit_Data = null ;
				var selectedRowData = $('#' + tableName.id).DataTable().row(this).data(); // 선택한 행 데이터 가져오기
			    if (!selectedRowData) return;
			    var codeCd_one    = selectedRowData.codeCd; // 선택한 병원 코드(hospUuid)
			    //상단에서 기존row에서 받은자료에  cdedit_Data 추가로 json저장  
				// 기존 cdedit_Data 유지, hospCdone 값이 사라지는 걸 방지
				cdtmpedit_Data = cdtmpedit_Data || {}; 
				cdtmpedit_Data.codeCd_one = codeCd_one;
			    if (codeCd_one) {
			        // AJAX 요청하여 hospUuid에 해당하는 데이터 가져오기
			        $.ajax({
			            url: ctx + "/base/commDtlList.do", // 실제 서버 엔드포인트 입력
			            type: "POST",
			            data: { codeCd: codeCd_one }, // hospUuid 전달
			            dataType: "json",
				        beforeSend : function () {
				        	var table = $('#'+ cd_tableName.id).DataTable();
		                    table.clear().draw(); // 기존 데이터 초기화				        	
						},
					    success: function(response) {
					       if (response && Object.keys(response).length > 0) {
					    	   // 데이터가 없을 경우 빈 배열로 초기화
					    	    let receiveList = receiveDTO(response,"_one") || [];

					    	    // DataTable 적용 시 데이터 확인 후 처리 받은 DTO KEY 뱐환작업(중복ID 배제)   
					    	    if (Array.isArray(receiveList) && receiveList.length > 0) {
					    	    	$('#' + cd_tableName.id).DataTable().clear().rows.add(receiveList).draw();
					    	    } else {
					    	        $('#' + cd_tableName.id).DataTable().clear().draw();
					    	    }
					    	    ///////////////////////////////////////////////////////
   					           callback(receiveList);
  					       }else{
  					    	 callback([]); // 빈 배열을 콜백으로 전달
					       }    
					    },
					    error: function(jqXHR, textStatus, errorThrown) {
					        console.error("🚨 AJAX Error:", textStatus, errorThrown);
					        callback({ data: [] });
					    }

			        });
			    }
			});
		}
		function cd_modal_Open(flag) {
			
			
			let cd_modal_OpenFlag = true;
			const cd_insertButton = document.getElementById('cd_form_btn_ins');
		    const cd_updateButton = document.getElementById('cd_form_btn_udt');
		    const cd_deleteButton = document.getElementById('cd_form_btn_del');
  
		    // Hide all
		    cd_insertButton.style.display = 'none';
		    cd_updateButton.style.display = 'none';
		    cd_deleteButton.style.display = 'none';
		
		    // Show button
		    switch (flag) {
		        case 'I': // Show Insert button
		            cd_insertButton.style.display = 'inline-block';
		            cd_modalHead.innerText  = "입력 모드입니다" ; 
		            break;
		        case 'U': // Show Update button
		            cd_updateButton.style.display = 'inline-block';
		            cd_modalHead.innerText  = "수정 모드입니다" ;
		            break;
		        case 'D': // Show Delete button
		            cd_deleteButton.style.display = 'inline-block';
		            cd_modalHead.innerText  = "삭제 모드입니다" ;
		            break;
		    }    
		    applyAuthControl(); //권한관리 (입력수정삭제 ) 모달뛰우기전 	
		    formValClear(cd_inputZone.id);
		 // codeCdone 값이 있는지 확인 후 설정
		    if (flag == 'I'){
                console.log("cdtmpedit_Data", cdtmpedit_Data);
                if (!cdtmpedit_Data) {
		        	messageBox("1","<h5> 공통대표코드를 선택되지 않았습니다. !!</h5><p></p><br>",mainFocus,"","");	
		            return;
		        }
                $("#codeGb_one").val("Z") ; //입력 코드구분 공통으로 설정 
		        $("#codeCd_one").val(cdtmpedit_Data.codeCd_one ? cdtmpedit_Data.codeCd_one : '');
		    }   
		    if (flag !== 'I') {
				// 수정.삭제 모드 (대상확인)
				if (cdedit_Data) {
					formValueSet(cd_inputZone.id,cdedit_Data);
					// 세부명칭(메모): 저장된 리터럴 개행(\r\n)을 실제 줄바꿈으로 표시 — 저장 시 cd_newuptData에서 다시 \r\n으로 복원
					var _cdSn = document.getElementById('subCodeNm_one');
					if (_cdSn) _cdSn.value = String(cdedit_Data.subCodeNm_one == null ? '' : cdedit_Data.subCodeNm_one).replace(/\\r\\n|\\n|\\r/g, '\n');
			
				} else {
					cd_modal_OpenFlag = false;
					messageBox("1","<h5>작업 할 Data가 선택되지 않았습니다. !!</h5><p></p><br>",mainFocus,"","");			
					return null;
				}
			}
			
			if (cd_modal_OpenFlag) {
				// 모달을 드레그할 수 있도록 처리
			    // Make the DIV element draggable:	    
			    
				var element = document.querySelector('#' + cd_modalName.id);
			    dragElement(element);
			    //수정키 readonly 
				modal_key_hidden(flag) ;
			    function dragElement(elmnt) {
			        var pos1 = 0, pos2 = 0, pos3 = 0, pos4 = 0;
			        // 어디든 클릭하여 움직여도 가능 (.modal-content)
			        // 타이틀 클릭하여 움직여만 가능 (.modal-header)
			        // 필요시 변경하여 사용하면 됨
			        if (elmnt.querySelector('.modal-header')) {
			            elmnt.querySelector('.modal-header').onmousedown = dragMouseDown;
			        } else {
			            elmnt.onmousedown = dragMouseDown;
			        }
			        function dragMouseDown(e) {
			            e = e || window.event;
			            //e.preventDefault(); // 기본 동작 방지
			            pos3 = e.clientX;
			            pos4 = e.clientY;
			            document.onmouseup = closeDragElement;
			            document.onmousemove = elementDrag;
			        }
		
			        function elementDrag(e) {
			            e = e || window.event;
			            //e.preventDefault(); // 기본 동작 방지
			            pos1 = pos3 - e.clientX;
			            pos2 = pos4 - e.clientY;
			            pos3 = e.clientX;
			            pos4 = e.clientY;
			            elmnt.style.top  = (elmnt.offsetTop - pos2)  + "px";
			            elmnt.style.left = (elmnt.offsetLeft - pos1) + "px";
			        }
		
			        function closeDragElement() {
			            document.onmouseup = null;
			            document.onmousemove = null;
			        }
			    }
		
			    function centerModal() {
			        const modal = document.querySelector('#' + cd_modalName.id);
			        modal.style.top  = "50%";
			        modal.style.left = "50%";
			        modal.style.transform = "translate(-50%, -50%)";
			    }
			    // 모달 띄울 때 항상 중앙에 위치
			    $("#" + cd_modalName.id).on('show.bs.modal', function () {	    	
			        centerModal();
			        var firstFocus = $(this).find('input:first');
			        setTimeout(function () {
		     	        $("#" + firstFocus.attr('id')).focus();
			        }, 500); // 포커스 강제 설정
			    });
			    // 모달 창 크기가 변경될 때도 중앙에 유지
			    window.addEventListener('resize', centerModal);
			    // 모달 띄우기
			    $("#" + cd_modalName.id).modal('show');   
			    
			    if (getCookie("s_userid")) {
			        cd_inputZone.querySelector("[name='regUser_one']").value = getCookie("s_userid");
			        cd_inputZone.querySelector("[name='updUser_one']").value = getCookie("s_userid");
			    }

			    if (getCookie("s_connip")) {
			        cd_inputZone.querySelector("[name='regIp_one']").value = getCookie("s_connip");
			        cd_inputZone.querySelector("[name='updIp_one']").value = getCookie("s_connip");
			    }  
			}
		}		

		// 페이지 로드 시 자동 적용(입력시 참고인덱스한것 가져오는 조건 )
		window.addEventListener('DOMContentLoaded', function() {
		    var select = document.getElementById('codeGb_one');
		    document.getElementById('dtlCodeNm_one').value = select.options[select.selectedIndex].text;
		});
		
		// 사용자가 선택을 변경할 때 적용
		document.getElementById('codeGb_one').addEventListener('change', function() {
		    document.getElementById('dtlCodeNm_one').value = this.options[this.selectedIndex].text;
		});
		
		
		function cd_fn_Insert(){
		
			const results = cd_validateForm();
			if (results)
			{
				let dats = [];
				let data = {};
		        results.forEach(result => {
		        	if (format_convert.length > 0) {
		        		if (format_convert.includes(result.id)) {
				            data[result.id] = replaceMulti(result.val,'-','/');		        		
			        	}else{
			        		data[result.id] = result.val;
			        	}
		        	}else{
		        		data[result.id] = result.val;
		        	}	
		        });
		        //////////////////// ✅ sendDTO(true)의 반환값 추가 (필요한 경우)
		        let dtoData = sendDTO(true,"_one");
		        Object.keys(dtoData).forEach(key => {
		            if (format_convert.length > 0 && format_convert.includes(key)) {
		            	dtoData[key] = replaceMulti(dtoData[key], '-', '/');  
		            }
		        });
		        ////////////////////////////////////////////////////// 위내용을 다시적용해야합니다 		        
		        if (dtoData && Object.keys(dtoData).length > 0) {
		            dats.push(dtoData);
		        }
			    $.ajax({
			            type: "POST",
			            url: ctx + "/base/CommDtlInsert.do",
			            data: JSON.stringify(dats),
			            contentType: "application/json",
			    	    dataType: "json",
			            success: function(response) {
			            	// checkbox, 자동순번은 넣지 않습니다.
	                        let cd_newData = cd_newuptData();
	
			            	cd_dataTable.row.add(cd_newData).draw(false);
			            	
			            	messageBox("1","<h5> 정상처리 되었습니다 ...... </h5><p></p><br>",mainFocus,"","");	            	
			            	$("#" + cd_modalName.id).modal('hide');
			        	},
			        	error: function(xhr, status, error) {
				         	switch (xhr.status){  
				         	     case 500: messageBox("5","<h5>서버에 문제가 발생했습니다.</h5>" +  
			                               "<h5>잠시후 다시, 시도해주십시요. !!</h5>",mainFocus,"","");
				        		    break;
				         	     case 400:
				        		    messageBox("5","<h5>기존자료가 존재합니다.</h5>" +  
			                               "<h5>다시 확인하고, 시도해주십시요. !!</h5>",mainFocus,"","");
				        		    break;
				         	     default:  
				                     messageBox("5", "<h5>알 수 없는 오류가 발생했습니다.</h5>" +  
			                                   "<h5>관리자에게 문의하세요.</h5>", mainFocus, "", "");
			                        break;
				        		end    
				           	}
			        	}	
			    });
			}
		}
		// Modal Form에서 수정
		function cd_fn_Update() {
		    // 1. 입력값 검증 및 유효성 검사
            const results = cd_validateForm();
		    if (results) {
		        // 2. 데이터 수집
		        let data = {};
	     
		        results.forEach(result => {
		        	if (format_convert.length > 0) {
		        		if (format_convert.includes(result.id)) {
				            data[result.id] = replaceMulti(result.val,'-','/');		  
			        	}else{
			        		data[result.id] = result.val;
			        	}
		        	}else{
		        		data[result.id] = result.val;
		        	}	
  	
		        });
		     // ✅ sendDTO(true) 먼저 호출하여 값 가져오기
		        let sendData = sendDTO(true,"_one"); 
				Object.keys(sendData).forEach(key => {
				    if (format_convert.length > 0 && format_convert.includes(key)) {
				        sendData[key] = replaceMulti(sendData[key], '-', '/');  
				    }
				});
		        
		        data = { ...data, ...sendData }; //id중복(_one) 제거    
		        ////////////////////////////////////////////////////// 위내용을 다시적용해야합니다 

		        // 3. 선택된 행의 Primary Key 가져오기
		        var selectedRows = cd_dataTable.rows('.selected');
		        let keys = dataTableKeys(cd_dataTable, selectedRows);
		
		        // 4. Primary Key와 입력 데이터 병합 (배열로 만들어 서버에 전송)
		        let mergeData = keys.map(key => ({ ...data, ...key }));
		        // 5. AJAX로 서버 업데이트 요청
		        $.ajax({
		            type: "POST",
		            url: ctx + "/base/CommDtlUpdate.do",
		            data: JSON.stringify(mergeData), // JSON 변환
		            contentType: "application/json",
		            dataType: "json",
		            success: function(response) {
		                console.log("업데이트 성공", response);
		                // 6. DataTable에 변경된 값 반영
		                let cd_updatedData = cd_newuptData();		                

		                selectedRows.every(function(rowIdx) {
		                    let rowData = this.data();
		                    Object.keys(cd_updatedData).forEach(function(key) {
		                    	rowData[key] = cd_updatedData[key];
		                    });
		                    this.data(rowData);
		                });

		                cd_dataTable.draw(false);

		                // 7. 모달 닫기 및 성공 메시지 표시
		                $("#" + cd_modalName.id).modal('hide');
		                messageBox("1", "<h5> 정상적으로 업데이트되었습니다. </h5>", mainFocus, "", "");
		            },
		            error: function(xhr, status, error) {
		                console.error("업데이트 실패", xhr.responseText);
		                messageBox("5", "<h5>서버에 문제가 발생했습니다.</h5><h5>잠시 후 다시 시도해주세요.</h5>", mainFocus, "", "");
		            }
		        });
		    }
		}

		// Modal Form에서 삭제
		function cd_fn_Delete(){
			let isKey = false;
			Swal.fire({title:'삭제여부',text:'정말 삭제 하시겠습니까 ?', icon:'question' ,
					   showCancelButton:true,confirmButtonText:'예',cancelButtonText:'아니오',
					   customClass: {
						   popup: 'small-swal'}
			     }).then((result) => {
				// 사용자가 '예' 버튼을 클릭한 경우
				let data = {};
				if (result.isConfirmed) {
					// (수정.삭제 primaryKey로 조회)			
				    // primaryKey로 설정된 컬럼 찾기 
				    var selectedRows = cd_dataTable.rows('.selected');
					let keys = dataTableKeys(cd_dataTable, selectedRows);
					if (keys.length > 0) {	        	
						$.ajax({
				            type: "POST",
				            url: ctx + "/base/CommDtlDelete.do",	    	    
				    	    data: JSON.stringify(keys),	    	    
				    	    contentType: "application/json",
				    	    dataType: "json",
				            success: function(response) {
				            	Swal.fire({
						            title: '처리확인',
						            text:  '정상처리 되었습니다. ',
						            icon:  'success',
						            confirmButtonText: '확인',
						            timer: 1500, // 1.5초후 없어짐
						            timerProgressBar: true,
						            showConfirmButton: false,
						            customClass: {
										   popup: 'small-swal'}
						        });
							    // 선택된 행 삭제
							    selectedRows.remove().draw();
							    // 삭제 후 선택 초기화
							    selectedRow = null; 
							    $("#" + cd_modalName.id).modal('hide');
		
				        	},
				        	error: function(xhr, status, error) {
				        		Swal.fire({
						            title: '에러확인',
						            text:  '문제 발생, 잠시후 다시 하십시요.',
						            icon:  'error',
						            confirmButtonText: '확인',
						            timer: 1500, // 1.5초후 없어짐
						            timerProgressBar: true,
						            showConfirmButton: false,
						            customClass: {
										   popup: 'small-swal'}
						        });
				        	}
					    });
							
					} else {
						Swal.fire({
				            title: '오류확인',
				            text:  '삭제 Key가 존재하지 않습니다. ',
				            icon:  'warning',
				            confirmButtonText: '확인',
				            timer: 1500, // 1.5초후 없어짐
				            timerProgressBar: true,
				            showConfirmButton: false ,
				            customClass: {
								   popup: 'small-swal'}
				        });
					}
				
				} else if (result.isDismissed) {
					Swal.fire({
			            title: '취소확인',
			            text:  '작업이 취소 되었습니다. ',
			            icon:  'info',
			            confirmButtonText: '확인',
			            timer: 1000, // 1.5초후 없어짐
			            timerProgressBar: true,
			            showConfirmButton: false ,
			            customClass: {
							   popup: 'small-swal'}
			        });
				}
			});
		}
		// DTO내용을 중복피하기위해 "_one" 추가 
		function receiveDTO(response, suffix) {
		    if (!response || !response.data || !Array.isArray(response.data)) {
		        console.error("🚨 변환할 데이터가 올바르지 않습니다:", response);
		        return [];
		    }

		    console.log("📌 원본 데이터:", response);

		    return response.data.map(data => {
		        let transformedData = {};
		        Object.entries(data).forEach(([key, value]) => {
		            transformedData[key + suffix] = value; // ✅ ID 변경 (예: codeCd → codeCd_one)
		        });
		        console.log("📌 바뀐 데이터:", transformedData);
		        return transformedData;
		    });
		}
		// 화면의 값을 DTO로 정상적으로 변환하여 서버로 전송 (_one붙인 값 반전)
		function sendDTO(isSub , suffix) {
		    let dto = {};
		    // 모든 입력 요소(input, select, textarea)를 순회
		    $("input, select, textarea").each(function () {
		        let key = $(this).attr("id");
		        if (key) {
		            let newKey = key; // 기본적으로 기존 key 유지
		
		            if (isSub && key.endsWith(suffix)) {
		                newKey = key.replace(suffix, ""); // ✅ "_one" 제거
		            }
		            // ✅ SELECT 요소는 선택된 값(value)을 가져옴
		            // ✅ CHECKBOX는 체크 여부에 따라 true/false 또는 value 값을 설정
		            if ($(this).is("input[type='checkbox']")) {
		                dto[newKey] = $(this).prop("checked") ? $(this).val() || true : false;
		            } else if ($(this).is("input[type='radio']")) {
		                if ($(this).prop("checked")) {
		                    dto[newKey] = $(this).val();
		                }
		            } else {
		                dto[newKey] = $(this).val();
		            }
		            // ✅ 기존 `_one` 키를 dto에서 제거
		            if (isSub && key !== newKey && dto.hasOwnProperty(key)) {
		                delete dto[key];
		            }
		        }
		    });
		    console.log("✅ 최종 DTO 데이터 (중복 제거 후):", dto);
		    return dto;
		}
		function modalMainClose() {
			$("#" + modalName.id).modal('hide');
		}
		function cd_modalClose() {
			$("#" + cd_modalName.id).modal('hide');
		}
		//권한조건체크 applyAuthControl.js
	    document.addEventListener("DOMContentLoaded", function() {
	        applyAuthControl();
	    });
		</script>
		<!-- ============================================================== -->
		<!-- 기타 정보 End -->
		<!-- ============================================================== -->
</body>
</html>
