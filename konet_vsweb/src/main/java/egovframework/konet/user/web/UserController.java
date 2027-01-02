package egovframework.konet.user.web;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import org.springframework.http.ResponseEntity;

import egovframework.konet.admin.service.AdminService;
import egovframework.konet.user.model.CodeMdDTO;
import egovframework.konet.user.model.CompConDTO;
import egovframework.konet.user.model.CompMdDTO;
import egovframework.konet.user.model.SjgnDTO;
import egovframework.konet.user.model.UserDTO;
import egovframework.konet.user.service.UserService;
import egovframework.util.EgovFileScrty;

import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RequestBody;
import egovframework.konet.util.ResponseObject;

@Controller
public class UserController {

	private static final Logger log = LoggerFactory.getLogger(UserController.class);


	@Resource(name = "UserService") // 서비스 선언
	private UserService svc;

	@Resource(name = "LoginLogService") // 로그인 이력(2026-12-28)
	private egovframework.konet.loginlog.service.LoginLogService loginLog;

	@Resource(name = "AdminService") // 환자(T_USER_TRAN) 처리용
	private AdminService adminSvc;

	@Resource(name = "TalkService") // 카톡 업무 대장 — /emp/badge.do 의 미처리 건수(talkR·talkP)만 쓴다 (2026-12-03)
	private egovframework.konet.talk.service.TalkService talkSvc;

	    @GetMapping("/")
	    public String redirectToLogin() {
	    	return ".login/base_login";   // 첫 주소(kotline.co.kr)에서 바로 로그인 화면 — 주소가 안 바뀐다 (2026-12-24, 종전 allcare24.kr/login.do 로 넘김)
	    }

	    @RequestMapping(value = "/konet.do")
	    public String KonetEntry(HttpServletRequest request) throws Exception {
	        return ".login/base_login";   // 정문은 항상 로그인 → 성공 시 /main.do 로 이동
	    }

	    //메인화면 호출 (환자 P → 환자 메인, 그 외 → 물류 화면 단독 메인)
		@RequestMapping(value = "/main.do")
		public String MainPage(HttpServletRequest request, ModelMap model) throws Exception {
			HttpSession session = request.getSession();
			if (session.getAttribute("q_user_id") == null) return ".login/base_login";   // 미로그인 진입 차단(konet.do 와 동일)
			String userGb = (String) session.getAttribute("q_admin_yn");
			return ".raw/main/admin/logistics_demo2";   // 셸(사이드바) = logistics_demo2.jsp — 로그인 후 메인
		}

		/* 출고현황표(데시보드2) = logistics_demo1.jsp — 셸(logistics_demo2.jsp)의 사이드메뉴에서
		   iframe 패널(logiFrame 'shipstatus2')로 로드되는 단독 화면. (파일명: demo1 = 대시보드2 내용) */
		@RequestMapping(value = "/admin/logistics_demo1.do")
		public String LogisticsDemo2(HttpServletRequest request, ModelMap model) throws Exception {
			if (request.getSession().getAttribute("q_user_id") == null) return ".login/base_login";   // 미로그인 직접접근 차단(iframe 조각)
			return ".raw/main/admin/logistics_demo1";
		}

		/* 물류관리 셸(사이드바) = logistics_demo2.jsp — 로그인 후 /main.do 및 상단 '물류관리' 버튼
		   (header.jsp loadMenuPage)로 로드되는 메인 화면. tiles .raw (nav/top 래핑 없음).
		   (파일명: demo2 = 셸 내용. 대시보드2는 이 화면 iframe 안에서 demo1.do 로 로드) */
		@RequestMapping(value = "/admin/logistics_demo2.do")
		public String LogisticsDemo(HttpServletRequest request, ModelMap model) throws Exception {
			if (request.getSession().getAttribute("q_user_id") == null) return ".login/base_login";   // 미로그인 직접접근 차단
			return ".raw/main/admin/logistics_demo2";
		}

		//최초 로그인 페이지 호출
		@RequestMapping(value = "/index.do")
		public String IndexPage(@ModelAttribute("DTO") UserDTO dto, HttpServletRequest request, ModelMap model) throws Exception {
		
			return ".login/base_login";
			
		}	 
		
		// 2026-05-27 정리: /test/test.do, /test/pagetest.do 제거 (대상 JSP 삭제됨)

		/* 사용자 로그인 처리 */
		@RequestMapping(value="/user/loginAct.do", method = RequestMethod.POST)
		public String UserLoginProcess(@ModelAttribute("DTO") UserDTO dto, HttpServletRequest request, Model model) throws Exception {
			
			try {  
//				HashMap<String, Object> reqMap = new HashMap<String, Object>();

				dto.setUserId(EgovFileScrty.encryptPassword(dto.getUserId(), dto.getUserId()));
				
				UserDTO result = svc.userLoginCheck(dto);

				if("".equals(result.getUserId()) && result.getUserId() == null ) {
						model.addAttribute("error_code", "20000");
						model.addAttribute("error_msg", "사용자 ID 정보가 존재하지 않습니다."); 
					return "jsonView";
				}else {	
					byte[] salt = {};
					//String chkpwd = EgovFileScrty.encryptPassword(dto.getUserPw(), dto.getUserId());
					String chkpwd = EgovFileScrty.encryptPassword(dto.getUserPw(), "1234");
					//비밀번호 초기화 여부 체크
					String resetpwd = EgovFileScrty.encryptPassword("1234", dto.getUserId()); 
					HttpSession session = request.getSession(); 
					
					session.setAttribute("q_user_id"   , result.getUserId());   //사용자 ID
					session.setAttribute("q_user_nm"   , result.getUserNm());   //사용자 명
					session.setAttribute("q_admin_yn"  , result.getUserGb()); 	// 관리자 구분 'A', 의사 : D
					session.setAttribute("q_user_ip"   , request.getRemoteAddr().toString()); 	// 접속IP 주소
					session.setAttribute("q_screen_id" , "login");
					session.setAttribute("admingu"     , result.getUserGb());
					session.setAttribute("q_uuid"      , "8e17a341-a750-4bfb-9e6c-35d31a7308dd");
					
			
					if(!result.getUserPw().equals(chkpwd)) {
						model.addAttribute("error_code", "30000");
						model.addAttribute("error_msg" , "비밀번호를 확인하세요.!");
//					}else if(!"Y".equals(result.getUseyn())) {
//						model.addAttribute("error_code", "20000");
//						model.addAttribute("error_msg" , "사용자의 사용여부가 비활성화된 상태입니다.");
					}else {
						model.addAttribute("error_code", "00000");
						model.addAttribute("error_msg" , "");
					}
				}
				
			}catch(Exception ex) {
				log.error(" LOGIN ERROR ! : "+ ex.getMessage());
				model.addAttribute("error_code", "20000");
				model.addAttribute("error_msg" , "사용자 정보가 존재하지 않습니다."); 
							
			}
			
			
			return "jsonView";
		}
		
		/* ============================================================
		   KOLGSDB 로그인 — COMP_CD + USER_ID + 비밀번호
		   비밀번호 검증은 WNN_CONSULT 방식 그대로 이식
		   (PASS_WD = Base64(SHA-256(salt + 비밀번호)), salt = USER_ID)
		   로그인 성공 시 세션에 COMP_CD 등록.
		   ============================================================ */
		@RequestMapping(value="/user/loginChk.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,String> compLogin(@ModelAttribute("DTO") UserDTO dto,
				HttpSession session, HttpServletRequest request,
				javax.servlet.http.HttpServletResponse response) throws Exception {

			Map<String,String> res = new HashMap<String,String>();
			try {
				if (dto.getCompCd() == null || dto.getCompCd().trim().isEmpty()
				 || dto.getUserId() == null || dto.getUserId().trim().isEmpty()
				 || dto.getPassWd() == null || dto.getPassWd().isEmpty()) {
					res.put("error_code", "10000");
					res.put("error_mess", "회사코드/아이디/비밀번호를 입력하세요.");
					return res;
				}
				dto.setCompCd(dto.getCompCd().trim());
				dto.setUserId(dto.getUserId().trim());

				UserDTO result = svc.compLoginCheck(dto);
				if (result == null || result.getUserId() == null) {
					res.put("error_code", "10000");
					res.put("error_mess", "사용자 정보가 존재하지 않습니다.");
					return res;
				}

				// ★사용여부 'N' = 로그인 자체가 안 된다 — 비밀번호보다 먼저 본다 (2026-12-08 사용자 「'N' 이면 로그인 자체가 안 되게」).
				//   종전엔 비밀번호 확인 뒤에 봐서, 비밀번호가 틀리면 「비밀번호를 확인하세요」만 떠 막힌 계정인지 알 수 없었다. Y/NULL/공백은 허용
				//   ★★진짜 원인 (같은 날 실측) : UserDTO 에 useYn 과 useyn(소문자 호환용) 두 칸이 있어 MyBatis 가 대소문자 구분 없이 짝을 찾다가
				//     값을 **useyn 쪽에** 넣는다 → getUseYn() 은 늘 null 이라 이 검사가 한 번도 걸린 적이 없었다(N 계정도 비밀번호만 맞으면 로그인됐다). 그래서 둘 다 본다
				String loginUseYn = result.getUseYn() != null ? result.getUseYn() : result.getUseyn();
				if (loginUseYn != null && "N".equalsIgnoreCase(loginUseYn.trim())) {
					res.put("error_code", "10002");
					res.put("error_mess", "사용이 중지된 계정입니다. 관리자에게 문의하세요.");
					return res;
				}

				// WNN_CONSULT 와 동일한 2-way 비교 (salt=userId / salt=userId.toLowerCase 후 URL-base64)
				String chkpwd1  = EgovFileScrty.encryptPassword(dto.getPassWd(), dto.getUserId());
				String inputEnc = EgovFileScrty.encryptPassword(dto.getPassWd(), dto.getUserId().toLowerCase());
				String chkpwd2  = Base64.getUrlEncoder().encodeToString(inputEnc.getBytes(StandardCharsets.UTF_8));

				if (!chkpwd1.equals(result.getPassWd()) && !chkpwd2.equals(result.getPassWd())) {
					res.put("error_code", "20000");
					res.put("error_mess", "비밀번호를 확인하세요.");
					return res;
				}

				// ★ 로그인 성공 → COMP_CD 등 세션 등록
				session.setAttribute("s_comp_cd", result.getCompCd());     // ★ COMP_CD
				session.setAttribute("s_comp_nm", result.getCompNm());
				session.setAttribute("s_user_id", result.getUserId());
				session.setAttribute("s_user_nm", result.getUserNm());
				session.setAttribute("s_main_gu", result.getMainGu());     // 사용자구분
				// ★ 관리자여부 = 회사(TBL_COMP_MST.COMMST_YN) 기준 (2026-07-31 변경 — 종전엔 TBL_USER_MST.COMMST_YN)
				//   'Y' 회사만 회사/사용자 관리 메뉴 노출 + 전체 회사코드 조회 허용
				String adminYn = "Y".equals(result.getCompAdminYn()) ? "Y" : "N";
				session.setAttribute("s_admin_yn", adminYn);
				session.setAttribute("s_conn_ip", request.getRemoteAddr());
				// 기존 진입 가드(KonetEntry/main.do)가 q_user_id 로 미로그인 판정하므로 함께 세팅
				session.setAttribute("q_user_id", result.getUserId());
				session.setAttribute("q_user_nm", result.getUserNm());

				// compcd.jsp(winmc commons.js)가 쿠키(getCookie)로 등록자/IP/회사코드를 참조 → 쿠키도 심음
				String connIp = request.getRemoteAddr();
				addCookie(response, "s_userid", result.getUserId());
				addCookie(response, "s_connip", connIp);
				addCookie(response, "s_compcd", result.getCompCd());

				res.put("login_Comp", result.getCompNm());
				res.put("login_User", result.getUserNm());
				res.put("login_AdminYn", adminYn);   // 관리자여부(회사 COMMST_YN 기준)
				res.put("error_code", "00000");
				res.put("error_mess", "정상적 처리 되었습니다.");
				return res;

			} catch (Exception ex) {
				log.error("compLogin ERROR: " + ex.getMessage(), ex);
				res.put("error_code", "90001");
				res.put("error_mess", "로그인 처리 중 오류가 발생했습니다.");
				return res;
			} finally {
				// 로그인 이력(2026-12-28) — 성공·실패 모두. 비밀번호까지 다 넣은 시도만 센다. 기록이 실패해도 로그인은 그대로
				if (dto.getPassWd() != null && !dto.getPassWd().isEmpty())
					loginLog.login(request, dto.getCompCd(), dto.getUserId(), res.get("error_code"), res.get("error_mess"), "W");
			}
		}

		/* 사용자 로그아웃 처리 — 사이드바 하단 '로그아웃' 메뉴(logistics_demo2.jsp logiLogout)·header.jsp 공용.
		   ※ /login.do 는 이 컨텍스트에 매핑이 없어 종전 forward:/login.do 는 404 였다(2026-07-31 수정)
		      → 정문(/konet.do = 로그인 화면)으로 리다이렉트. */
		@RequestMapping(value="/user/loginOutAct.do")
		 public String UserLogOutProcess(@ModelAttribute("DTO") UserDTO dto, HttpServletRequest request, ModelMap model) throws Exception {

			loginLog.logout(request, "W");   // 세션을 지우기 전에 기록(2026-12-28)
			HttpSession session = request.getSession();
			//세션 초기화
			session.invalidate();

			return "redirect:/konet.do";
		}

		/* ★서버 기동 식별자 (2026-09-19 「재배포했는데 세션이 안 끊겨 오작동」) — 클래스가 다시 실릴 때(재배포·재기동)마다 새 값.
		   화면(logi-oh.js konetSesChk)이 5분마다·포커스 복귀 때 물어, 값이 달라졌으면 강제 로그아웃해 새 화면·새 세션으로 다시 들어오게 한다. */
		private static final String BOOT_ID = java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 16);

		/* 세션·재배포 확인 — ⚠세션을 새로 만들지 않는다(getSession(false)). login=N(세션 소멸) 또는 boot 변경이면 화면이 스스로 로그아웃한다. */
		@RequestMapping(value = "/user/sessionChk.do")
		public ResponseEntity<String> sessionChk(HttpServletRequest request) {
			HttpSession s = request.getSession(false);
			boolean in = s != null && s.getAttribute("s_comp_cd") != null;
			return ResponseEntity.ok()
				.header("Content-Type", "application/json; charset=UTF-8")
				.header("Cache-Control", "no-store")
				.body("{\"boot\":\"" + BOOT_ID + "\",\"login\":\"" + (in ? "Y" : "N") + "\"}");
		}

		// =====================================================================
		// 환자(T_USER_TRAN, USER_GB='P') 로그인 / 회원가입
		// =====================================================================

		/** 환자 로그인 페이지 — 통합 로그인으로 리다이렉트 (호환 유지) */
		@RequestMapping(value = "/patient/login.do")
		public String patientLoginPage() {
			return "redirect:/login.do";
		}

		/** 환자 회원가입 페이지 — raw 단독 JSP (tiles wrap 없음, InternalResourceViewResolver 처리) */
		@RequestMapping(value = "/patient/register.do")
		public String patientRegisterPage() {
			return ".raw/login/patient_register";
		}


		@RequestMapping(value = "/getSignList.do", method = RequestMethod.POST)
		@ResponseBody
		public ResponseObject getSignList(@RequestBody Map<String, Object> map) throws Exception {
			ResponseObject res = new ResponseObject();
			try {
				List<SjgnDTO> list = svc.getSignList(map);
				res.IsSucceed = true;
				res.Data = list;
			} catch (Exception ex) {
				// T_SIGN_MST 가 아직 없거나 SQL 오류 시에도 폼을 막지 않도록 빈 목록으로 정상 응답.
				// 클라이언트는 "약관이 준비 중입니다." 안내만 표시.
				log.warn("getSignList — 약관 마스터 조회 실패 (테이블 미설정 가능): " + ex.getMessage());
				res.IsSucceed = true;
				res.Data = new java.util.ArrayList<SjgnDTO>();
			}
			return res;
		}

		/**
		 * 통합 로그인 — 단일 폼에서 의료진(T_ADMIN_MST) + 환자(T_USER_TRAN) 자동 구분
		 *
		 * 입력: { idOrPhone: "kim123 또는 01012345678", password: "1234" }
		 *
		 * 알고리즘
		 *   1) T_ADMIN_MST 시도: USER_ID = SHA256(idOrPhone || idOrPhone) Base64 매칭
		 *      → 매칭되면 USER_PW = SHA256("1234" || password) 비교 → 성공 시 의사/관리자 세션
		 *   2) 1)이 실패하면 T_USER_TRAN(USER_GB='P') 시도: PHONE = idOrPhone
		 *      → 매칭되면 USER_PW = SHA256(phone || password) 비교 → 성공 시 환자 세션
		 *   3) 둘 다 실패하면 거부
		 *
		 * 세션 q_admin_yn = 'A'/'D' (의료진) 또는 'P' (환자)

		/** 환자 식사 기록 화면 — raw 단독 JSP */
		@RequestMapping(value = "/patient/food.do")
		public String patientFoodPage(HttpSession session) {
			if (session.getAttribute("userUuid") == null) return "redirect:/login.do";
			return ".raw/main/patient/patient_food";
		}

		/** 환자 운동 기록 화면 — raw 단독 JSP */
		@RequestMapping(value = "/patient/exer.do")
		public String patientExerPage(HttpSession session) {
			if (session.getAttribute("userUuid") == null) return "redirect:/login.do";
			return ".raw/main/patient/patient_exer";
		}

		/* 사용자 비밀번호변경 화면 */
		@RequestMapping(value="/popup/pwdchg.do")
		public String UserPwdChangePage(@ModelAttribute("DTO") UserDTO dto, HttpServletRequest request, ModelMap model)
				throws Exception {  
			 
			 
			return ".login/APLO_03";
		}
		/* 로그인한 사용자 비밀번호변경 화면 */
		@RequestMapping(value="/popup/Hpwdchg.do")
		public String UserHPwdChangePage(@ModelAttribute("DTO") UserDTO dto, HttpServletRequest request, ModelMap model)
				throws Exception {  
			 
			 
			return ".login/Hpwdchg";
		}
		/* 사용자 비밀번호 초기화 화면 */
		@RequestMapping(value="/popup/pwdclear.do")
		public String UserPwdClearPage(@ModelAttribute("DTO") UserDTO dto, HttpServletRequest request, ModelMap model)
				throws Exception {  
			 
			
			return ".login/APLO_02";
		}
		

		/* 사용자 비밀번호 초기화 처리 — KOLGSDB(TBL_USER_MST), '1234' 로 초기화 (salt=userId) */
		@RequestMapping(value="/json/user/pwdresetAct.do")
		public String UserPwdResetSave(@ModelAttribute("DTO") UserDTO dto, HttpServletRequest request, ModelMap model)
				throws Exception {

			try {
				if (dto.getCompCd() == null || dto.getCompCd().trim().isEmpty()
				 || dto.getUserId() == null || dto.getUserId().trim().isEmpty()) {
					model.addAttribute("error_code", "30000");
					model.addAttribute("error_msg" , "회사코드와 사용자 ID를 입력하세요.");
					return "jsonView";
				}
				dto.setCompCd(dto.getCompCd().trim());
				dto.setUserId(dto.getUserId().trim());

				UserDTO result = svc.compUserInfo(dto);
				if(result == null || result.getUserId() == null) {
					model.addAttribute("error_code", "30000");
					model.addAttribute("error_msg" , "사용자 정보가 존재하지 않습니다.");
					return "jsonView";
				}
				// '1234' 로 초기화 — WNN_CONSULT 표준 형식: base64url(SHA-256(아이디소문자+"1234"))
				String resetEnc = EgovFileScrty.encryptPassword("1234", dto.getUserId().toLowerCase());
				dto.setEncUserPwd(Base64.getUrlEncoder().encodeToString(resetEnc.getBytes(StandardCharsets.UTF_8)));
				int chk = svc.compPwdUpdate(dto);
				if(chk > 0) {
					model.addAttribute("error_code", "0");
					model.addAttribute("error_msg" , "");
				}else {
					model.addAttribute("error_code", "10000");
					model.addAttribute("error_msg" , "사용자 비밀번호 초기화 실패하였습니다.");
				}
			}catch(Exception ex) {
				log.error(" UserPwdResetSave ERROR ! : "+ ex.getMessage());
				model.addAttribute("error_code", "20000");
				model.addAttribute("error_msg" , "사용자 비밀번호 초기화 실패하였습니다.");

			}
			//
			return "jsonView";
		}
		

		/* 사용자 비밀번호변경 처리 */
		@RequestMapping(value="/json/user/pwdchgAct.do")
		public String UserPwdChangeSave(@ModelAttribute("DTO") UserDTO dto, HttpServletRequest request, ModelMap model)
				throws Exception {  
			
			try {
				if (dto.getCompCd() == null || dto.getCompCd().trim().isEmpty()
				 || dto.getUserId() == null || dto.getUserId().trim().isEmpty()) {
					model.addAttribute("error_code", "20000");
					model.addAttribute("error_msg" , "회사코드와 사용자 ID를 입력하세요.");
					return "jsonView";
				}
				dto.setCompCd(dto.getCompCd().trim());
				dto.setUserId(dto.getUserId().trim());

				UserDTO result = svc.compUserInfo(dto);
				if(result == null || result.getUserId() == null){
					model.addAttribute("error_code", "20000");
					model.addAttribute("error_msg" , "비밀번호 변경할 사용자 정보가 존재하지 않습니다.");
					return "jsonView";
				}

				// 현재 비밀번호 검증 (로그인과 동일한 2-way, salt=userId)
				String chk1  = EgovFileScrty.encryptPassword(dto.getUserPw(), dto.getUserId());
				String enc   = EgovFileScrty.encryptPassword(dto.getUserPw(), dto.getUserId().toLowerCase());
				String chk2  = Base64.getUrlEncoder().encodeToString(enc.getBytes(StandardCharsets.UTF_8));
				if(!chk1.equals(result.getPassWd()) && !chk2.equals(result.getPassWd())) {
					model.addAttribute("error_code", "30000");
					model.addAttribute("error_msg" , "현재 비밀번호를 확인하세요.!");
					return "jsonView";
				}

				if(dto.getBfUserPwd() == null || dto.getBfUserPwd().isEmpty()) {
					model.addAttribute("error_code", "30000");
					model.addAttribute("error_msg" , "변경할 비밀번호를 입력하세요.");
					return "jsonView";
				}
				// 신규 비밀번호 저장 — WNN_CONSULT 표준 형식: base64url(SHA-256(아이디소문자+신규비번))
				String newEnc = EgovFileScrty.encryptPassword(dto.getBfUserPwd(), dto.getUserId().toLowerCase());
				dto.setEncUserPwd(Base64.getUrlEncoder().encodeToString(newEnc.getBytes(StandardCharsets.UTF_8)));
				int chk = svc.compPwdUpdate(dto);

				if(chk > 0) {
					model.addAttribute("error_code", "0");
					model.addAttribute("error_msg" , "");
				}else {
					model.addAttribute("error_code", "10000");
					model.addAttribute("error_msg" , "사용자 비밀번호 변경 실패하였습니다.");
				}
			}catch(Exception ex) {
				log.error(" UserPwdChangeSave ERROR ! : "+ ex.getMessage());
				model.addAttribute("error_code", "10000");
				model.addAttribute("error_msg" , "사용자 비밀번호 변경 실패하였습니다.");

			}
			//
			return "jsonView";
		}

		// ============================================================
		// 회사/계약/사용자 관리 (compcd.jsp = hospcd.jsp 포팅, KOLGSDB)
		//   화면 진입은 세션 s_comp_cd 로 로그인 확인
		// ============================================================
		@RequestMapping(value="/mangr/compcd.do")
		public String compcd(HttpSession session, ModelMap model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			// ★ 회사/사용자 관리 = 관리자 회사(TBL_COMP_MST.COMMST_YN='Y')만 — 메뉴 숨김 + 직접 URL 접근도 차단
			if (!"Y".equals(session.getAttribute("s_admin_yn"))) return "redirect:/main.do";
			if (!isChief(session)) return "redirect:/main.do";   // ★관리자 회사여도 총괄관리자(MAIN_GU='1')만 (2026-09-17)
			return ".raw/main/mangr/compcd";
		}

		/* ---- 회사 ---- */
		@RequestMapping(value="/user/compCdList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> compCdList(@ModelAttribute("DTO") CompMdDTO dto, HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return null;
			// ★ 관리자 회사(COMMST_YN='Y')가 특정 회사코드 없이 조회하면 전체 회사 목록.
			//   (멀티테넌트 인터셉터가 빈 compCd 를 자기 회사로 채우므로 allYn 으로 필터를 우회)
			//   비관리자는 인터셉터 주입 그대로 → 자기 회사 1건만.
			if ("Y".equals(session.getAttribute("s_admin_yn"))
			 && (dto.getCompCd() == null || dto.getCompCd().trim().isEmpty())) {
				dto.setAllYn("Y");
			}
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selCompCdList(dto));
			return response;
		}

		/** 거래명세표 <공급자(우리 회사)> 칸 — 업태·종목·계좌·공지사항만 저장 (2026-09-09)
		 *  판매등록 ▸ [🖨 거래명세표] ▸ 공급자 칸의 [💾 회사 정보로 저장] 이 부른다.
		 *  ★회사코드는 화면 값을 받지 않고 <세션>에서 꺼낸다 — 남의 회사 마스터를 고칠 길을 만들지 않는다.
		 *  ★인쇄 양식 칸이라 이력(JOB_SEQ)을 만들지 않고 활성행을 그 자리에서 고친다(updateCompBizInfo). */
		@RequestMapping(value="/user/compBizInfoSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> compBizInfoSave(@RequestParam(value="bizCond",  required=false) String bizCond,
		                                              @RequestParam(value="bizItem",  required=false) String bizItem,
		                                              @RequestParam(value="bankAcct", required=false) String bankAcct,
		                                              @RequestParam(value="stmtNotice", required=false) String stmtNotice,
		                                              HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				CompMdDTO dto = new CompMdDTO();
				dto.setCompCd(String.valueOf(session.getAttribute("s_comp_cd")));
				dto.setBizCond(bizCond == null ? "" : bizCond.trim());
				dto.setBizItem(bizItem == null ? "" : bizItem.trim());
				dto.setBankAcct(bankAcct == null ? "" : bankAcct.trim());
				dto.setStmtNotice(stmtNotice == null ? "" : stmtNotice.trim());
				dto.setUpdUser(session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
				dto.setUpdIp(request.getRemoteAddr());
				int cnt = svc.updateCompBizInfo(dto);
				if (cnt == 0) return ResponseEntity.status(404).body("회사 정보를 찾을 수 없습니다.");
				return ResponseEntity.ok(String.valueOf(cnt));
			} catch (Exception e) {
				log.error(" compBizInfoSave ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		// ============================================================
		// 회사 정보 수정 (기준정보관리 ▸ 회사 정보 수정, 2026-09-11) — compInfo.jsp
		//   ★모든 회사가 쓴다(관리자 전용 아님). 회사코드는 늘 <세션>에서 — 화면 값을 받지 않는다.
		//   ★쓰기는 세션 회사코드가 비면 거절한다(fail-open 이 쓰기에 걸리면 전 회사가 바뀐다).
		//   화면 3장(① 필수·기본 정보 ② 도장 ③ 거래명세서 인쇄 옵션 + 「기능」) 을 한 화면에 담는다.
		// ============================================================
		private static final com.fasterxml.jackson.databind.ObjectMapper COMP_JSON = new com.fasterxml.jackson.databind.ObjectMapper();

		private String sessComp(HttpSession session) {
			Object c = session.getAttribute("s_comp_cd");
			return c == null ? "" : String.valueOf(c).trim();
		}
		private Map<String,Object> compParam(HttpSession session, HttpServletRequest request) {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", sessComp(session));
			p.put("updUser", session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
			if (request != null) p.put("updIp", request.getRemoteAddr());
			return p;
		}
		/** SQL 이 직접 봐야 하는 설정(평균 매입단가 0원 포함)만 칸으로 따로 둔다 — DB 가 2012 라 JSON_VALUE 가 없다 */
		@SuppressWarnings("unchecked")
		private static String avgZeroOf(Object set) {
			if (set instanceof Map) {
				Object f = ((Map<String,Object>) set).get("func");
				if (f instanceof Map && "N".equals(String.valueOf(((Map<String,Object>) f).get("avgZero")))) return "N";
			}
			return "Y";
		}
		private static String trimStr(Object o, int max) {
			if (o == null) return "";
			String s = String.valueOf(o).trim();
			return s.length() > max ? s.substring(0, max) : s;
		}

		@RequestMapping(value="/mangr/compInfo.do")
		public String compInfo(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/compInfo";
		}

		/** 화면이 여는 순간 한 번 — 회사 정보 + 설정 + 계좌·카드 목록 */
		@RequestMapping(value="/user/compInfoGet.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> compInfoGet(HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (sessComp(session).isEmpty()) { res.put("error", "로그인이 필요합니다."); return res; }
			Map<String,Object> p = compParam(session, null);
			Map<String,Object> info = svc.selectCompInfoFull(p);
			res.put("info", info == null ? new HashMap<String,Object>() : info);
			res.put("bank", svc.selectCompBankList(p));
			res.put("card", svc.selectCompCardList(p));
			return res;
		}

		/** 다른 화면(판매·매입·수금·상품·거래처 등록)이 「기능」·인쇄 옵션을 읽는 곳 — 설정 JSON 만 돌려준다 */
		@RequestMapping(value="/user/compSetGet.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> compSetGet(HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (sessComp(session).isEmpty()) return res;
			String js = svc.selectCompSetJson(compParam(session, null));
			res.put("setJson", js == null ? "" : js);
			return res;
		}

		/** ① 필수·기본 정보 + 설정(JSON) 저장 — body = {info:{...}, set:{...}} */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/user/compInfoSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> compInfoSave(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (sessComp(session).isEmpty()) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				Map<String,Object> info = body.get("info") instanceof Map ? (Map<String,Object>) body.get("info") : null;
				Object set = body.get("set");
				int cnt = 0;
				if (info != null) {
					Map<String,Object> p = compParam(session, request);
					String[][] cols = {
						{"compNm","100"},{"compCeo","50"},{"busiNum","20"},{"bizCond","100"},{"bizItem","200"},
						{"zipCd","10"},{"compAddr","200"},{"compExtradr","200"},{"compHp","30"},{"compTel","30"},
						{"compFax","30"},{"compEmail","100"},{"foundDt","10"},{"corpNo","20"},{"ceoBirth","10"},
						{"bankAcct","200"},{"stmtNotice","500"},{"stmtNotice2","500"} };
					for (String[] c : cols) p.put(c[0], trimStr(info.get(c[0]), Integer.parseInt(c[1])));
					if (String.valueOf(p.get("compNm")).isEmpty() || String.valueOf(p.get("compCeo")).isEmpty()
					 || String.valueOf(p.get("busiNum")).isEmpty())
						return ResponseEntity.status(400).body("회사명·대표자명·사업자번호는 꼭 넣어야 합니다.");
					cnt = svc.updateCompInfoSelf(p);
					if (cnt == 0) return ResponseEntity.status(404).body("회사 정보를 찾을 수 없습니다.");
					// 거래명세표 화면이 세션 회사명을 쓰는 곳이 있어 함께 맞춘다
					session.setAttribute("s_comp_nm", p.get("compNm"));
				}
				if (set instanceof Map) {
					Map<String,Object> p = compParam(session, request);
					p.put("setJson", COMP_JSON.writeValueAsString(set));
					p.put("avgZeroYn", avgZeroOf(set));
					svc.mergeCompSetJson(p);
				}
				return ResponseEntity.ok(String.valueOf(cnt));
			} catch (Exception e) {
				log.error(" compInfoSave ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		/** 설정 한 덩어리만 고친다 — body = {key:"prt", val:{...}}
		 *  판매등록 거래명세표 조건 창의 [회사 기본값으로 저장] 이 부른다(설정 전체를 들고 있지 않으므로 그 덩어리만). */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/user/compSetPatch.do", method = RequestMethod.POST)
		public ResponseEntity<String> compSetPatch(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (sessComp(session).isEmpty()) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String key = trimStr(body.get("key"), 20);
				if (!key.matches("func|prt|prtApp|cost|leave|custGrp")) return ResponseEntity.status(400).body("알 수 없는 설정입니다.");   // custGrp = 거래처 통합(수금 묶음) 2026-11-05   // cost = 원가·마진 계산의 센터 비율·보관 기본값 (2026-09-17) · leave = 휴가 구분 목록 (2026-10-21)
				Map<String,Object> p = compParam(session, request);
				String js = svc.selectCompSetJson(p);
				Map<String,Object> all = (js == null || js.trim().isEmpty())
					? new java.util.LinkedHashMap<String,Object>() : COMP_JSON.readValue(js, java.util.LinkedHashMap.class);
				all.put(key, body.get("val"));
				p.put("setJson", COMP_JSON.writeValueAsString(all));
				p.put("avgZeroYn", avgZeroOf(all));
				svc.mergeCompSetJson(p);
				return ResponseEntity.ok("1");
			} catch (Exception e) {
				log.error(" compSetPatch ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		/** ② 도장 — data URL 한 줄(화면이 300px 안쪽 PNG 로 줄여 보낸다). 빈 값 = 지우기 */
		@RequestMapping(value="/user/compStampSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> compStampSave(@RequestParam(value="stampImg", required=false) String stampImg,
		                                            HttpServletRequest request, HttpSession session) {
			try {
				if (sessComp(session).isEmpty()) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String v = stampImg == null ? "" : stampImg.trim();
				if (!v.isEmpty()) {
					if (!v.matches("^data:image/(png|jpeg|gif|webp);base64,[A-Za-z0-9+/=]+$"))
						return ResponseEntity.status(400).body("그림 파일(png·jpg·gif·webp)만 올릴 수 있습니다.");
					if (v.length() > 900000) return ResponseEntity.status(400).body("그림이 너무 큽니다.");
				}
				Map<String,Object> p = compParam(session, request);
				p.put("stampImg", v.isEmpty() ? null : v);
				svc.mergeCompStamp(p);
				return ResponseEntity.ok("1");
			} catch (Exception e) {
				log.error(" compStampSave ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		/** 은행계좌 관리 — body = {bankSeq?, bankNm, acctNo, acctHolder, aliasNm, sortOrd} */
		@RequestMapping(value="/user/compBankSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> compBankSave(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (sessComp(session).isEmpty()) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				Map<String,Object> p = compParam(session, request);
				p.put("bankSeq", body.get("bankSeq") == null || String.valueOf(body.get("bankSeq")).isEmpty() ? null : Long.valueOf(String.valueOf(body.get("bankSeq"))));
				p.put("bankNm", trimStr(body.get("bankNm"), 50));
				p.put("acctNo", trimStr(body.get("acctNo"), 50));
				p.put("acctHolder", trimStr(body.get("acctHolder"), 100));
				p.put("aliasNm", trimStr(body.get("aliasNm"), 100));
				p.put("sortOrd", body.get("sortOrd") == null || String.valueOf(body.get("sortOrd")).isEmpty() ? null : Integer.valueOf(String.valueOf(body.get("sortOrd"))));
				if (String.valueOf(p.get("bankNm")).isEmpty() || String.valueOf(p.get("acctNo")).isEmpty())
					return ResponseEntity.status(400).body("은행명과 계좌번호를 넣어 주세요.");
				int cnt = svc.saveCompBank(p);
				if (cnt == 0) return ResponseEntity.status(404).body("계좌를 찾을 수 없습니다.");
				return ResponseEntity.ok(String.valueOf(cnt));
			} catch (Exception e) {
				log.error(" compBankSave ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}
		@RequestMapping(value="/user/compBankDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> compBankDelete(@RequestParam("bankSeq") Long bankSeq, HttpServletRequest request, HttpSession session) {
			try {
				if (sessComp(session).isEmpty()) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				Map<String,Object> p = compParam(session, request);
				p.put("bankSeq", bankSeq);
				return ResponseEntity.ok(String.valueOf(svc.deleteCompBank(p)));
			} catch (Exception e) {
				log.error(" compBankDelete ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		/** 카드 관리 — ★카드번호는 뒤 4자리만 받는다(숫자 4개가 아니면 버린다) */
		@RequestMapping(value="/user/compCardSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> compCardSave(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (sessComp(session).isEmpty()) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				Map<String,Object> p = compParam(session, request);
				p.put("cardSeq", body.get("cardSeq") == null || String.valueOf(body.get("cardSeq")).isEmpty() ? null : Long.valueOf(String.valueOf(body.get("cardSeq"))));
				p.put("cardCo", trimStr(body.get("cardCo"), 50));
				p.put("cardNm", trimStr(body.get("cardNm"), 100));
				String l4 = trimStr(body.get("cardLast4"), 40).replaceAll("[^0-9]", "");
				p.put("cardLast4", l4.length() >= 4 ? l4.substring(l4.length() - 4) : "");
				p.put("cardUser", trimStr(body.get("cardUser"), 50));
				p.put("cardGb", trimStr(body.get("cardGb"), 10));
				p.put("remark", trimStr(body.get("remark"), 200));
				p.put("sortOrd", body.get("sortOrd") == null || String.valueOf(body.get("sortOrd")).isEmpty() ? null : Integer.valueOf(String.valueOf(body.get("sortOrd"))));
				if (String.valueOf(p.get("cardCo")).isEmpty() && String.valueOf(p.get("cardNm")).isEmpty())
					return ResponseEntity.status(400).body("카드사나 카드 이름을 넣어 주세요.");
				int cnt = svc.saveCompCard(p);
				if (cnt == 0) return ResponseEntity.status(404).body("카드를 찾을 수 없습니다.");
				return ResponseEntity.ok(String.valueOf(cnt));
			} catch (Exception e) {
				log.error(" compCardSave ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}
		@RequestMapping(value="/user/compCardDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> compCardDelete(@RequestParam("cardSeq") Long cardSeq, HttpServletRequest request, HttpSession session) {
			try {
				if (sessComp(session).isEmpty()) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				Map<String,Object> p = compParam(session, request);
				p.put("cardSeq", cardSeq);
				return ResponseEntity.ok(String.valueOf(svc.deleteCompCard(p)));
			} catch (Exception e) {
				log.error(" compCardDelete ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		@RequestMapping(value="/user/compCdInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> compCdInsert(@RequestBody List<CompMdDTO> data) {
			try {
				for (CompMdDTO dto : data) {
					if ("Y".equals(svc.CompCdMstDupChk(dto))) return ResponseEntity.status(400).body(dto.getKeyCompCd());
					svc.insertCompCdMst(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/user/compCdUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> compCdUpdate(@RequestBody List<CompMdDTO> data) {
			try {
				for (CompMdDTO dto : data) { svc.updateCompCdMst(dto); svc.insertCompCdMst(dto); }
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/user/compCdDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> compCdDelete(@RequestBody List<CompMdDTO> data) {
			try {
				for (CompMdDTO dto : data) { dto.setCompCd(dto.getKeyCompCd()); svc.updateCompCdMst(dto); }
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ---- 출고장(발주현황표) 엑셀 업로드 저장 ----
		   · 논리키 = (DLV_DT 납품일자 + DC_CD 물류센터코드). 조합별 1배치 — 기존 활성배치 이력마감 후 JOB_SEQ+1 신규 INSERT
		   · ★SHPOUT_DT(출고일자)는 키에서 제외(2026-07-27 요청). 종전 키에는 출고일자가 있어, 같은 납품일자·출고장을
		     다른 출고일자로 다시 올리면 기존 자료가 활성인 채 남아 두 배치가 함께 잡혔다(이중계상). 이제 대체된다.
		     출고일자는 저장·조회 컬럼으로는 그대로 쓴다(화면 조회 기준은 여전히 SHPOUT_DT).
		   · "기존화면 자료 초기화 후 생성" = 기존 활성배치 ACTION_YN='N' 처리(이력보존) 후 신규 적재
		   · 날짜('-' 포함 yyyy-mm-dd)는 매퍼에서 REPLACE 로 '-' 제거하여 NVARCHAR(10) 저장 */
		/* 발주현황표 줄의 «같은 줄» 열쇠 — 발주번호+항번+사업장+품목+수량+주문번호+주문항번. 발주번호가 비면 null(겹침 판정 안 함) (2026-11-24) */
		private static String shipDupKey(egovframework.konet.user.model.ShipoutDTO r) {
			String o = r.getOrdNo() == null ? "" : r.getOrdNo().trim();
			if (o.isEmpty()) return null;
			return o + "|" + nz(r.getOrdItemNo()) + "|" + nz(r.getBizCd()) + "|" + nz(r.getItemCd()) + "|" + r.getLabelQty() + "|" + r.getCurQty()
			     + "|" + nz(r.getJumunNo()) + "|" + nz(r.getJumunItemNo());
		}
		private static String nz(String s) { return s == null ? "" : s.trim(); }
		@RequestMapping(value="/shipout/saveShipoutMst.do", method = RequestMethod.POST)
		public ResponseEntity<String> saveShipoutMst(@RequestBody List<egovframework.konet.user.model.ShipoutDTO> rows,
		                                             HttpServletRequest request, HttpSession session) {
			try {
				if (rows == null || rows.isEmpty()) return ResponseEntity.ok("0");

				String regUser = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id"))
				               : (session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "");
				String regIp   = request.getRemoteAddr();

				// (납품일자 DLV_DT + 물류센터 DC_CD) 복합키로 묶어 각 조합을 1배치로 저장 (출고일자·사업장은 키 아님)
				java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>> groups
				    = new java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>>();
				for (egovframework.konet.user.model.ShipoutDTO r : rows) {
					String key = (r.getDlvDt() == null ? "" : r.getDlvDt())
					           + "|" + (r.getDcCd() == null ? "" : r.getDcCd());
					java.util.List<egovframework.konet.user.model.ShipoutDTO> g = groups.get(key);
					if (g == null) { g = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>(); groups.put(key, g); }
					g.add(r);
				}

				/* ★한 번에 올린 파일끼리 겹치는 줄 걸러내기 (2026-11-24 「전체 확인」 — 정산서와 같은 결함이 발주현황표에도 4일 있었다)
				     실측 : 1/8(8.xlsx·9.xlsx) · 3/24(24·25) · 7/17(17·18) · 10/13(23.31.11·23.31.22) — 같은 날 자료를 담은 두 파일을 함께 올려 786줄이 두 번 들어갔다.
				     ⇒ (납기일자+물류센터) 묶음 안에서 같은 줄 열쇠(shipDupKey)가 «다른 파일»에도 있으면 뒤에 온 파일 것만 남긴다. 한 파일 안의 같은 줄·발주번호 빈 줄은 그대로.
				     (뚜껑·용기 입고예약서처럼 같은 발주번호라도 품목이 다르면 열쇠가 달라 둘 다 남는다) */
				int dupSkip = 0;
				for (java.util.Map.Entry<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>> ge : groups.entrySet()) {
					java.util.List<egovframework.konet.user.model.ShipoutDTO> grp = ge.getValue();
					java.util.Map<String,String> lastFile = new java.util.HashMap<String,String>();
					for (egovframework.konet.user.model.ShipoutDTO r : grp) { String k = shipDupKey(r); if (k != null) lastFile.put(k, r.getSrcFile() == null ? "" : r.getSrcFile()); }
					java.util.List<egovframework.konet.user.model.ShipoutDTO> keep = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>(grp.size());
					for (egovframework.konet.user.model.ShipoutDTO r : grp) {
						String k = shipDupKey(r), f = r.getSrcFile() == null ? "" : r.getSrcFile();
						if (k != null && !f.equals(lastFile.get(k))) { dupSkip++; continue; }
						keep.add(r);
					}
					ge.setValue(keep);
				}
				if (dupSkip > 0) log.info(" saveShipoutMst 파일 간 겹친 줄 제외 : " + dupSkip);

				int total = 0;
				java.util.LinkedHashSet<String> syncDates = new java.util.LinkedHashSet<String>();
				for (java.util.List<egovframework.konet.user.model.ShipoutDTO> grp : groups.values()) {
					if (grp.isEmpty()) continue;
					// 0) 이력마감으로 사라질 기존 활성배치의 출고일자 수집  1) 같은 (납품일자,물류센터) 기존 활성배치 이력마감(삭제이력)
					// 2) 신규 JOB_SEQ  3) 그룹 전체행 INSERT
					egovframework.konet.user.model.ShipoutDTO head = grp.get(0);
					head.setUpdUser(regUser);
					head.setUpdIp(regIp);
					// ★[2026-09-03] 재고원장 키 = 납기일자(DLV_DT). 배치 키가 (납품일자,물류센터)라 옛 배치도 같은 납기일자 → 그 날 하나만 재동기화하면 된다.
					//   (종전엔 옛 배치의 출고일자들(selectShipoutActiveShpoutDts)을 모았다 — 출고일자 키였을 때 얘기)
					String _dlv = (head.getDlvDt() == null) ? "" : head.getDlvDt().trim().replace("-", "");
					//   ※ DB 값은 'yyyymmdd', 화면에서 온 값은 'yyyy-mm-dd' — 같은 날이 두 번 돌지 않게 '-' 를 떼어 담는다.
					if (!_dlv.isEmpty()) syncDates.add(_dlv);
					svc.markShipoutHistory(head);

					int jobSeq = svc.getShipoutNextJobSeq(head);
					int seq = 0;
					/* ★행마다 INSERT 를 던지지 않고 <40행씩 묶어> 한 문장으로 넣는다 (2026-08-28 속도 개선).
					     종전 : 4,564행 업로드 = INSERT 왕복 4,564번 → 「서버 반영 중…」에서 오래 멈췄다.
					     지금 : 약 115문장. 값 채우는 순서·내용은 종전과 같다(JOB_SEQ·ROW_NO·등록자).
					   ⚠40행 상한은 지킬 것 — SQL Server 는 한 문장의 파라미터가 2,100개를 넘을 수 없고
					     이 INSERT 는 행당 41개를 쓴다(40행 = 1,640개). 늘리면 런타임에 터진다. */
					final int BULK = 40;
					java.util.List<egovframework.konet.user.model.ShipoutDTO> buf
					    = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>(BULK);
					for (egovframework.konet.user.model.ShipoutDTO r : grp) {
						r.setJobSeq(jobSeq);
						r.setActionYn("Y");
						if (r.getRowNo() == null) r.setRowNo(seq + 1);
						r.setRegUser(regUser);
						r.setRegIp(regIp);
						buf.add(r);
						seq++; total++;
						if (buf.size() >= BULK) { svc.insertShipoutMstBulk(buf); buf.clear(); }
					}
					if (!buf.isEmpty()) { svc.insertShipoutMstBulk(buf); buf.clear(); }
					/* ★거래처 코드 → 우리 품목 해석 (2026-08-01). 반드시 INSERT 뒤·재고연동(A) 앞.
					   · 원본 ITEM_CD/ITEM_NM 은 건드리지 않는다. PROD_SEQ 칸만 채운다.
					   · 행마다 조회하지 않는다 — 배치 단위 UPDATE 한 문장(resolveShipoutProd).
					   · 매핑이 없으면 PROD_SEQ 가 NULL 로 남고, 그 행은 재고연동에서 자연히 빠진다
					     (= 미매핑 보류). 나중에 매핑을 걸면 saveXref 가 소급으로 채운다. */
					egovframework.konet.user.model.ProdXrefDTO rx = new egovframework.konet.user.model.ProdXrefDTO();
					rx.setJobSeq(Long.valueOf(jobSeq));
					rx.setDlvDt(head.getDlvDt());
					rx.setDcCd(head.getDcCd());
					svc.resolveShipoutProd(rx);

					// 새 배치의 납기일자(행 단위로 모은다 — 원장 키가 납기일자, 2026-09-03). 납기일자가 빈 행만 출고일자로 대신한다.
					for (egovframework.konet.user.model.ShipoutDTO r : grp) {
						String _rd = (r.getDlvDt() != null && !r.getDlvDt().trim().isEmpty()) ? r.getDlvDt() : r.getShpoutDt();
						if (_rd != null && !_rd.trim().isEmpty()) syncDates.add(_rd.trim().replace("-", ""));
					}
				}
				// (A) 출고→재고 자동연동 : 저장된 출고일자별로 원장 O행 재동기화 후 전체 현재고 재집계
				//     (재고 동기화 실패가 출고 저장 자체를 롤백하지 않도록 별도 try — 실패 시 로그만)
				/* ★★실패를 <조용히> 넘기지 않는다 (2026-09-10 신설) —
				   종전에는 로그만 남기고 업로드는 «성공»으로 끝났다. 그러면 자료는 들어갔는데 재고만 안 맞고,
				   그 사실을 아무도 모른 채 나중에 「재고조정도 안 했는데 재고가 틀어졌다」로 나타난다
				   (사용자가 [출고반영 재집계]를 습관적으로 누르게 된 이유이기도 하다).
				   ⇒ 저장 자체는 그대로 성공시키되(롤백하면 올린 자료를 잃는다), <재고 반영이 안 됐다>는 사실을
				     응답에 실어 화면이 곧바로 알리게 한다. 화면은 그때 [출고반영 재집계]를 권한다.
				   ★글자 모양 : "<건수>|STOCKFAIL:<사유>" — 앞의 건수는 종전 그대로라 옛 화면도 안 깨진다. */
				/* ★사업장 자동 등록 + 주소 없는 직송 사업장 (2026-09-16 P2-c, 목적 ④「삼성 발주 정확한 배송」)
				   종전엔 업로드가 사업장 마스터(TBL_BIZI_MST)를 안 만들어, 새 직송 사업장은 택배납기관리에서 「신규」 배지 + 빈 주소로만 드러났다.
				   ⇒ 올라온 사업장 코드·이름을 마스터에 넣고(있으면 그대로 — insertBiziIfAbsent), 직송 사업장 중 주소가 없는 것을 응답에 실어
				     화면이 바로 알리고 택배납기관리로 보낸다. 실패해도 업로드는 그대로 성공(try 로 감싼다 — 사업장 등록이 자료 저장을 막으면 안 된다).
				   ★응답 꼬리 "|BIZ:{json}" — 화면이 lastIndexOf 로 떼어 낸다(옛 화면은 건수 앞부분만 읽으므로 안 깨진다). */
				String bizInfo = "";
				try {
					java.util.LinkedHashMap<String,String> allBiz = new java.util.LinkedHashMap<String,String>();
					java.util.LinkedHashSet<String> jikBiz = new java.util.LinkedHashSet<String>();
					for (egovframework.konet.user.model.ShipoutDTO r : rows) {
						String bc = r.getBizCd() == null ? "" : r.getBizCd().trim();
						String bn = r.getBizNm() == null ? "" : r.getBizNm().trim();
						if (bc.isEmpty() || bn.isEmpty()) continue;
						if (!allBiz.containsKey(bc)) allBiz.put(bc, bn);
						String zn = r.getZone() == null ? "" : r.getZone().trim(), dg = r.getDlvGb() == null ? "" : r.getDlvGb().trim();
						if ("직송".equals(zn) || "직송".equals(dg)) jikBiz.add(bc);
					}
					int newCnt = 0;
					for (java.util.Map.Entry<String,String> e : allBiz.entrySet()) {
						egovframework.konet.user.model.BiziDTO b = new egovframework.konet.user.model.BiziDTO();
						b.setCompCd(session.getAttribute("s_comp_cd") == null ? null : String.valueOf(session.getAttribute("s_comp_cd")));
						b.setBizCd(e.getKey()); b.setBizNm(e.getValue()); b.setRegUser(regUser); b.setRegIp(regIp);
						newCnt += svc.insertBiziIfAbsent(b);
					}
					StringBuilder sb = new StringBuilder("{\"newCnt\":" + newCnt + ",\"noAddr\":[");
					if (!jikBiz.isEmpty()) {
						java.util.List<String> codes = new java.util.ArrayList<String>(jikBiz);
						if (codes.size() > 500) codes = codes.subList(0, 500);   // 한 문장 파라미터 상한(2,100) 안
						Map<String,Object> q = new HashMap<String,Object>();
						q.put("codes", codes); q.put("compCd", session.getAttribute("s_comp_cd"));
						java.util.List<Map<String,Object>> na = svc.selectBiziNoAddr(q);
						int k = 0;
						for (Map<String,Object> m : na) {
							if (k++ > 0) sb.append(",");
							sb.append("{\"bizCd\":\"").append(poJs(m.get("bizCd"))).append("\",\"bizNm\":\"").append(poJs(m.get("bizNm"))).append("\"}");
						}
					}
					bizInfo = "|BIZ:" + sb.append("]}").toString();
				} catch (Exception be) { log.error(" saveShipoutMst 사업장 등록 WARN : " + be.getMessage()); bizInfo = ""; }
				String stockWarn = null;
				try {
					for (String d : syncDates) svc.syncShipoutLedgerDate(d, regUser, regIp);
					if (!syncDates.isEmpty()) svc.recalcStockMstAll(regUser, regIp);
				} catch (Exception se) {
					log.error(" saveShipoutMst 재고연동 WARN : " + se.getMessage());
					stockWarn = (se.getMessage() == null || se.getMessage().trim().isEmpty())
					          ? se.getClass().getSimpleName() : se.getMessage().trim();
				}
				return ResponseEntity.ok(String.valueOf(total)
				        + (dupSkip > 0 ? "|DUP:" + dupSkip : "")   /* 파일끼리 겹쳐 뺀 줄 수 (2026-11-24) — 화면이 떼어 알린다 */
				        + (stockWarn == null ? "" : "|STOCKFAIL:" + stockWarn)
				        + bizInfo);
			} catch (Exception e) {
				log.error(" saveShipoutMst ERROR ! : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		/* ---- 매출(판매) 확정내역 — 출고장 제공 엑셀 업로드 저장 ----
		   · 원천 = 출고장 프로그램이 출력하는 엑셀(발주번호·발주항번·입고량·단가·매입금액)
		   · ★엑셀은 '출고장 기준' → 우리 기준으로 환산해 받는다
		       엑셀 '입고량'=우리 출고량(outQty) / '단가'=우리 판매단가(salePrice) / '매입금액'=우리 매출액(saleAmt)
		   · 논리키 = (DLV_DT 납품일자 + DC_NM 출고장). 파일 1개 = 1배치 — 기존 활성배치 이력마감 후 JOB_SEQ+1 신규 INSERT
		   · 출고장(평택 등)은 엑셀 안에 없어 화면(파일명 파싱)에서 dcNm 으로 실어 보낸다 */
		//   · 응답은 반드시 Map(JSON 객체)으로 — ResponseEntity<String> 로 JSON 문자열을 담으면
		//     Jackson 이 그 문자열을 한 번 더 감싸서 "{\"saved\":..}" 로 나가고, 화면의 JSON.parse 가 객체가 아닌
		//     문자열을 받아 saved/price 가 전부 0으로 보인다(실제 저장은 정상인데 토스트만 0). 그 함정 회피.
		/* 정산서 줄의 «같은 줄» 열쇠 — 발주번호+항번+품목+납품유형. 발주번호가 비면 null(겹침 판정 안 함) (2026-11-24) */
		private static String salesDupKey(egovframework.konet.user.model.SalesDTO r) {
			String o = r.getOrdNo() == null ? "" : r.getOrdNo().trim();
			if (o.isEmpty()) return null;
			return o + "|" + (r.getOrdItemNo() == null ? "" : r.getOrdItemNo().trim()) + "|" + (r.getItemCd() == null ? "" : r.getItemCd().trim())
			     + "|" + (r.getDlvType() == null ? "" : r.getDlvType().trim());
		}
		@RequestMapping(value="/sales/saveSalesMst.do", method = RequestMethod.POST)
		@ResponseBody
		public ResponseEntity<Map<String,Object>> saveSalesMst(@RequestBody List<egovframework.konet.user.model.SalesDTO> rows,
		                                           HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new java.util.HashMap<String,Object>();
			try {
				if (rows == null || rows.isEmpty()) {
					res.put("saved", 0); res.put("price", 0); res.put("none", 0); res.put("skip", 0);
					return ResponseEntity.ok(res);
				}

				String regUser = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id"))
				               : (session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "");
				String regIp   = request.getRemoteAddr();

				// (납품일자 DLV_DT + 출고장 DC_NM) 복합키로 묶어 각 조합을 1배치로 저장
				java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.SalesDTO>> groups
				    = new java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.SalesDTO>>();
				for (egovframework.konet.user.model.SalesDTO r : rows) {
					String key = (r.getDlvDt() == null ? "" : r.getDlvDt())
					           + "|" + (r.getDcNm() == null ? "" : r.getDcNm());
					java.util.List<egovframework.konet.user.model.SalesDTO> g = groups.get(key);
					if (g == null) { g = new java.util.ArrayList<egovframework.konet.user.model.SalesDTO>(); groups.put(key, g); }
					g.add(r);
				}

				/* ★한 번에 올린 파일끼리 겹치는 줄 걸러내기 (2026-11-24 사용자 「정산수량이 많은 것은」 — 김해 4/21~4/30 정산서가 두 배)
				     파일 여러 개를 한 번에 저장하면 (납품일자+출고장) 묶음에 여러 파일의 줄이 같이 들어온다. 이력마감은 «DB 에 있던» 옛 자료만 닫으므로
				     같은 날을 담은 두 파일(실측 : 2026.08.23_김해.xlsx 1/1~8/20 · 2026.08.24_김해.xlsx 2/11~6/20)을 같이 올리면 겹친 날이 통째로 두 번 들어갔다
				     (76줄 · 2,938,476원 · 재고도 두 번 차감). ⇒ 묶음 안에서 같은 발주번호+항번+품목+납품유형이 «다른 파일»에도 있으면 뒤에 온 파일 것만 남긴다
				     (한 파일 안의 같은 열쇠 줄은 그대로 — 원본에 실제로 두 줄일 수 있다). 발주번호가 빈 줄은 건드리지 않는다. */
				int dupSkip = 0;
				for (java.util.Map.Entry<String, java.util.List<egovframework.konet.user.model.SalesDTO>> ge : groups.entrySet()) {
					java.util.List<egovframework.konet.user.model.SalesDTO> grp = ge.getValue();
					java.util.Map<String,String> lastFile = new java.util.HashMap<String,String>();
					for (egovframework.konet.user.model.SalesDTO r : grp) { String k = salesDupKey(r); if (k != null) lastFile.put(k, r.getSrcFile() == null ? "" : r.getSrcFile()); }
					java.util.List<egovframework.konet.user.model.SalesDTO> keep = new java.util.ArrayList<egovframework.konet.user.model.SalesDTO>(grp.size());
					for (egovframework.konet.user.model.SalesDTO r : grp) {
						String k = salesDupKey(r), f = r.getSrcFile() == null ? "" : r.getSrcFile();
						if (k != null && !f.equals(lastFile.get(k))) { dupSkip++; continue; }
						keep.add(r);
					}
					ge.setValue(keep);
				}
				if (dupSkip > 0) log.info(" saveSalesMst 파일 간 겹친 줄 제외 : " + dupSkip);

				int total = 0;
				for (java.util.List<egovframework.konet.user.model.SalesDTO> grp : groups.values()) {
					if (grp.isEmpty()) continue;
					// 1) 같은 (납품일자,출고장) 기존 활성배치 이력마감  2) 신규 JOB_SEQ  3) 그룹 전체행 INSERT
					egovframework.konet.user.model.SalesDTO head = grp.get(0);
					head.setUpdUser(regUser);
					head.setUpdIp(regIp);
					svc.markSalesHistory(head);

					int jobSeq = svc.getSalesNextJobSeq(head);
					int seq = 0;
					for (egovframework.konet.user.model.SalesDTO r : grp) {
						r.setJobSeq(jobSeq);
						r.setActionYn("Y");
						if (r.getRowNo() == null) r.setRowNo(seq + 1);
						r.setRegUser(regUser);
						r.setRegIp(regIp);
						svc.insertSalesMst(r);
						seq++; total++;
					}
					/* ★거래처 코드 → 우리 품목 해석 (2026-08-01) — 발주현황표와 같은 처리.
					   정산서에는 규격·단가·면과세가 있어 매핑 '검증' 의 주 근거가 된다.
					   여기서 PROD_SEQ 가 채워지면 매출내역 대사가 우리 품목 기준으로 통일된다. */
					egovframework.konet.user.model.ProdXrefDTO rx = new egovframework.konet.user.model.ProdXrefDTO();
					rx.setJobSeq(Long.valueOf(jobSeq));
					rx.setDlvDt(head.getDlvDt());
					svc.resolveSalesProd(rx);
				}

				/* ★정산서 → 재고원장 동기화 (2026-08-19) — 출고 원천이 정산서로 바뀌면서 생긴 연결.
				   종전에는 [재고 재집계] 버튼을 따로 눌러야 재고에 반영됐다 — 업로드만 하면 재고가
				   그대로여서 「올렸는데 재고가 안 바뀜다」가 된다. 날짜당 1회(중복 제거).
				   ★실패해도 정산서 저장 자체는 이미 끝난 것 — 롤백하지 않고 로그만 남긴다
				   (판매단가 이력 반영과 같은 규칙). 마감 확정월은 서비스가 조용히 건너뛴다. */
				int ledgerRows = 0;
				try {
					java.util.LinkedHashSet<String> dts = new java.util.LinkedHashSet<String>();
					for (egovframework.konet.user.model.SalesDTO r : rows)
						if (r.getDlvDt() != null && !r.getDlvDt().trim().isEmpty()) dts.add(r.getDlvDt().trim());
					for (String d : dts) ledgerRows += svc.syncSalesLedger(d, null, regUser, regIp);
				} catch (Exception le) {
					log.error(" saveSalesMst 재고원장 동기화 WARN : " + le.getMessage());
					res.put("ledgerErr", le.getMessage());
				}
				res.put("ledger", ledgerRows);   // 재고원장에 만든 출고·반품 행수 (화면은 몰라도 무해)

				// (B) 판매단가 이력 반영 — 매출마감의 출고단가가 '(마스터)' 폴백이 아니라 '(이력)' = 실제 확정가로 잡히게 한다.
				//     · ★키 = 품목코드 + 납품일자(DLV_DT = 발주일자) → TBL_PROD_SALEPRICE_HST.APPLY_DT
				//       출고일자를 쓰면 안 된다 — 먼 지역은 발주분을 하루 당겨 출고해서 출고일자가 발주일자보다 이를 수 있고,
				//       매출마감은 'APPLY_DT <= 발주일자' 로 집으므로 기준을 발주일자로 통일해야 맞물린다.
				//     · 같은 품목·같은 날 단가가 서로 다르면 어느 쪽이 맞는지 알 수 없으므로 넣지 않고 건너뛴다(추측 금지)
				//     · 이력 반영 실패가 매출 저장 자체를 롤백하지 않도록 별도 try (실패 시 로그만)
				int pApplied = 0, pSkip = 0, pNone = 0;
				try {
					java.util.LinkedHashMap<String, egovframework.konet.user.model.SalesDTO> pmap
					    = new java.util.LinkedHashMap<String, egovframework.konet.user.model.SalesDTO>();
					java.util.HashSet<String> conflict = new java.util.HashSet<String>();
					for (egovframework.konet.user.model.SalesDTO r : rows) {
						if (r.getItemCd() == null || r.getItemCd().trim().isEmpty()) continue;
						if (r.getDlvDt()  == null || r.getDlvDt().trim().isEmpty())  continue;
						if (r.getSalePrice() == null) continue;
						String k = r.getItemCd().trim() + "|" + r.getDlvDt().trim();
						egovframework.konet.user.model.SalesDTO p = pmap.get(k);
						if (p == null) pmap.put(k, r);
						else if (p.getSalePrice().compareTo(r.getSalePrice()) != 0) conflict.add(k);
					}
					for (java.util.Map.Entry<String, egovframework.konet.user.model.SalesDTO> en : pmap.entrySet()) {
						if (conflict.contains(en.getKey())) { pSkip++; continue; }
						egovframework.konet.user.model.SalesDTO src = en.getValue();
						egovframework.konet.user.model.SalesDTO h = new egovframework.konet.user.model.SalesDTO();
						h.setItemCd(src.getItemCd().trim());
						h.setDlvDt(src.getDlvDt().trim());
						h.setSalePrice(src.getSalePrice());
						h.setRegUser(regUser);
						h.setRegIp(regIp);
						// 반환 0 = 상품마스터에 없는 품목코드이거나 이미 같은 단가 → 이력 변화 없음
						if (svc.mergeSalepriceFromSales(h) > 0) pApplied++; else pNone++;
					}
					if (!conflict.isEmpty())
						log.error(" saveSalesMst 판매단가 이력 SKIP(같은 품목·같은 날 단가 상이) : " + conflict);
				} catch (Exception pe) {
					log.error(" saveSalesMst 판매단가 이력 WARN : " + pe.getMessage());
				}

				res.put("saved", total);      // 저장된 행수
				res.put("price", pApplied);   // 판매단가 이력이 실제로 들어가거나 바뀐 품목수
				res.put("none",  pNone);      // 변화 없음(이미 같은 단가 or 품목코드가 상품마스터에 없음)
				res.put("skip",  pSkip);      // 같은 품목·같은 날 단가가 달라 확정 못해 건너뜀
				res.put("dupSkip", dupSkip); // 한 번에 올린 파일끼리 겹쳐 뺀 줄 수 (2026-11-24)
				return ResponseEntity.ok(res);
			} catch (Exception e) {
				log.error(" saveSalesMst ERROR ! : " + e.getMessage());
				res.put("error", e.getMessage());
				return ResponseEntity.status(500).body(res);
			}
		}

		/* 정산 그래프 «월별» 합계 (2026-10-07 「월별은 서버에서 합계로」) — {dlvDtFrom, dlvDtTo} → {data:[{ym, dcCd, dcNm, n, amt, cost, noCost, retN, retAmt}]}.
		   계산 규칙은 서비스 selectSettleChartMonth 머리말(화면 logi-oh.js sgRender 와 같은 규칙). 일자별 탭은 종전대로 selectSalesMst.do 를 쓴다 */
		@RequestMapping(value="/sales/settleChartMonth.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> settleChartMonth(@RequestParam(value="dlvDtFrom", required=false) String fr,
		                                           @RequestParam(value="dlvDtTo", required=false) String to, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				res.put("data", svc.selectSettleChartMonth(String.valueOf(session.getAttribute("s_comp_cd")), poStr(fr), poStr(to)));
			} catch (Exception e) {
				log.error(" settleChartMonth ERROR : " + e.getMessage());
				res.put("data", new java.util.ArrayList<Object>()); res.put("error", "조회하지 못했습니다.");
			}
			return res;
		}
		/* 매출 확정내역 조회 — 기간(dlvDtFrom~dlvDtTo) 또는 단일 납품일자 + 출고장(선택) (JSON: {data:[...]}) */
		@RequestMapping(value="/sales/selectSalesMst.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectSalesMst(@ModelAttribute("DTO") egovframework.konet.user.model.SalesDTO dto,
		                                          HttpSession session) throws Exception {
			Map<String,Object> res = new java.util.HashMap<String,Object>();
			try {
				res.put("data", svc.selectSalesMst(dto));
			} catch (Exception e) {
				log.error(" selectSalesMst ERROR ! : " + e.getMessage());
				res.put("data", new java.util.ArrayList<Object>());
				res.put("error", e.getMessage());
			}
			return res;
		}

		/* ================= 거래처 마스터 관리 (TBL_VENDOR_MST — 회계 거래처, 사업장 TBL_BIZI_MST 와 별개) ================= */
		@RequestMapping(value="/mangr/vendorMng.do")
		public String vendorMng(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/vendorMng";
		}
		@RequestMapping(value="/vendor/insertVendorMst.do", method = RequestMethod.POST)
		public ResponseEntity<String> insertVendorMst(@RequestBody egovframework.konet.user.model.VendorDTO dto, HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getVendorCd()==null || dto.getVendorCd().trim().isEmpty()) return ResponseEntity.status(400).body("거래처코드 필요");
				if (svc.vendorDupChk(dto) > 0) return ResponseEntity.status(409).body("이미 존재하는 거래처코드입니다: "+dto.getVendorCd());
				dto.setRegUser(session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"");
				dto.setRegIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.insertVendorMst(dto)));
			} catch (Exception e) { log.error(" insertVendorMst ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/vendor/updateVendorMst.do", method = RequestMethod.POST)
		public ResponseEntity<String> updateVendorMst(@RequestBody egovframework.konet.user.model.VendorDTO dto, HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getVendorCd()==null || dto.getVendorCd().trim().isEmpty()) return ResponseEntity.status(400).body("거래처코드 필요");
				dto.setUpdUser(session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"");
				dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.updateVendorMst(dto)));
			} catch (Exception e) { log.error(" updateVendorMst ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/vendor/deleteVendorMst.do", method = RequestMethod.POST)
		public ResponseEntity<String> deleteVendorMst(@RequestBody egovframework.konet.user.model.VendorDTO dto, HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getVendorCd()==null || dto.getVendorCd().trim().isEmpty()) return ResponseEntity.status(400).body("거래처코드 필요");
				dto.setUpdUser(session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"");
				dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteVendorMst(dto)));
			} catch (Exception e) { log.error(" deleteVendorMst ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 거래처리스트.xls 재업로드 — 화면에서 파싱·코드기준 병합까지 끝낸 행 목록을 받아 코드별 MERGE upsert
		   (파일 자체는 확장자만 xls 인 HTML 표 — 화면 DOMParser 가 파싱한다) */
		@RequestMapping(value="/vendor/uploadVendorMst.do", method = RequestMethod.POST)
		public ResponseEntity<String> uploadVendorMst(@RequestBody List<egovframework.konet.user.model.VendorDTO> rows, HttpServletRequest request, HttpSession session) {
			try {
				if (rows == null || rows.isEmpty()) return ResponseEntity.ok("0");
				String u = session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"";
				String ip = request.getRemoteAddr();
				int n = 0;
				for (egovframework.konet.user.model.VendorDTO r : rows) {
					if (r.getVendorCd()==null || r.getVendorCd().trim().isEmpty()) continue;
					r.setRegUser(u); r.setRegIp(ip); r.setUpdUser(u); r.setUpdIp(ip);
					n += svc.mergeVendorMst(r);
				}
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" uploadVendorMst ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* 거래처 마스터 조회 — TBL_VENDOR_MST (TBL_BIZI_MST 사업장과 별개)
		   · gbFilter='매입' → 매입처 후보(매입가·재고입고 화면 선택박스). 빈값이면 전체
		   · findData → 코드/거래처명/정식명칭/별칭/사업자번호/대표자 부분검색 */
		@RequestMapping(value="/vendor/selectVendorMst.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectVendorMst(@ModelAttribute("DTO") egovframework.konet.user.model.VendorDTO dto,
		                                           HttpSession session) throws Exception {
			Map<String,Object> res = new java.util.HashMap<String,Object>();
			try {
				res.put("data", svc.selectVendorMst(dto));
			} catch (Exception e) {
				log.error(" selectVendorMst ERROR ! : " + e.getMessage());
				res.put("data", new java.util.ArrayList<Object>());
				res.put("error", e.getMessage());
			}
			return res;
		}

		/* 거래처별 최근 6개월 매출·매입 합계 (2026-08-04)
		   — 거래처 선택 팝업 정렬용: 판매등록은 saleAmt, 매입등록은 purchAmt 내림차순으로 쓴다. */
		@RequestMapping(value="/vendor/vendorTrxSum.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> vendorTrxSum(@ModelAttribute("DTO") egovframework.konet.user.model.VendorDTO dto,
		                                        HttpSession session) throws Exception {
			Map<String,Object> res = new java.util.HashMap<String,Object>();
			try {
				res.put("data", svc.selectVendorTrxSum(dto));
			} catch (Exception e) {
				log.error(" vendorTrxSum ERROR ! : " + e.getMessage());
				res.put("data", new java.util.ArrayList<Object>());
				res.put("error", e.getMessage());
			}
			return res;
		}

		/* 이미 업로드(반영)된 매출 엑셀 파일 목록 — 업로드 화면 '이미 반영' 배지용 */
		@RequestMapping(value="/sales/selectSalesSrcFiles.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectSalesSrcFiles(HttpSession session) throws Exception {
			Map<String,Object> res = new java.util.HashMap<String,Object>();
			try {
				res.put("data", svc.selectSalesSrcFiles());
			} catch (Exception e) {
				log.error(" selectSalesSrcFiles ERROR ! : " + e.getMessage());
				res.put("data", new java.util.ArrayList<Object>());
			}
			return res;
		}

		/* 출고장 정정(2026-07-27) — 엑셀 파일명에서 잘못 딴 출고장(예: '15.24.')이 그대로 저장된 지난 자료를
		     바로잡는다. 범위 = 조회 기간(dlvDtFrom~dlvDtTo) 안의 그 출고장 전체(활성+이력).
		   응답: {ok:true, rows:n} / 키 충돌이면 {ok:false, conflict:true} / 입력오류면 {ok:false, msg:...} */
		@RequestMapping(value="/sales/renameSalesDc.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> renameSalesDc(@ModelAttribute("DTO") egovframework.konet.user.model.SalesDTO dto,
		                                        HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new java.util.HashMap<String,Object>();
			try {
				String oldNm = dto.getDcNm()    == null ? "" : dto.getDcNm().trim();
				String newNm = dto.getNewDcNm() == null ? "" : dto.getNewDcNm().trim();
				if (oldNm.isEmpty() || newNm.isEmpty()) { res.put("ok", false); res.put("msg", "출고장이 비어 있습니다."); return res; }
				if (oldNm.equals(newNm))                { res.put("ok", false); res.put("msg", "같은 출고장입니다.");     return res; }
				dto.setDcNm(oldNm); dto.setNewDcNm(newNm);
				dto.setUpdUser(session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id"))
				             : (session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : ""));
				dto.setUpdIp(request.getRemoteAddr());
				int n = svc.renameSalesDc(dto);
				if (n < 0) { res.put("ok", false); res.put("conflict", true); return res; }   // 같은 납품일자에 그 출고장 활성배치가 이미 있다
				res.put("ok", true); res.put("rows", n);
			} catch (Exception e) {
				log.error(" renameSalesDc ERROR ! : " + e.getMessage());
				res.put("ok", false); res.put("msg", "서버 오류: " + e.getMessage());
			}
			return res;
		}

		/* ================= 견적서 관리 (2026-09-17) — 화면 mangr/quoteMng.jsp =================
		   우리가 낸 견적서 엑셀(xls/xlsx)을 올려 문서번호·견적일·수신·담당자·품목을 저장하고 목록으로 관리. 원본 파일도 같이 보관(내려받기).
		   멀티파트 설정이 없어 파일은 base64 JSON 으로 받는다(DC 발주 등록과 같은 길). */
		@RequestMapping(value="/mangr/quoteMng.do")
		public String quoteMng(HttpServletRequest request, HttpSession session, Model model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			/* 카톡 공유 (2026-09-28) — 발주서(poReg)와 같은 설정(kakao.properties). 키가 비면 화면이 「링크 복사」로 물러선다 */
			model.addAttribute("kakaoJsKey", poProp("kakao.js.key"));
			model.addAttribute("shareBase", poShareBase(request));
			/* 관리자 승인 (2026-11-05) — 총괄관리자(s_main_gu '1')만 [✔ 승인] 단추를 본다. 마지막 문은 quoteAppr·quoteShare 가 다시 본다 */
			model.addAttribute("isMaster", leaveAdmin(session) ? "Y" : "N");
			return ".raw/main/mangr/quoteMng";
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/quoteParse.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteParse(@RequestBody Map<String,Object> p, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			List<Map<String,Object>> docs = new java.util.ArrayList<Map<String,Object>>();
			List<String> errs = new java.util.ArrayList<String>();
			if (session.getAttribute("s_comp_cd") == null) { errs.add("로그인이 필요합니다."); res.put("docs", docs); res.put("errors", errs); return res; }
			List<Map<String,Object>> files = (List<Map<String,Object>>) p.get("files");
			if (files != null) for (Map<String,Object> fl : files) {
				String nm = poStr(fl.get("name"));
				try {
					String b64 = poStr(fl.get("b64")); int cm = b64.indexOf(','); if (b64.startsWith("data:") && cm > 0) b64 = b64.substring(cm + 1);
					byte[] b = Base64.getDecoder().decode(b64);
					if (b.length > 5 * 1024 * 1024) { errs.add(nm + " : 5MB 가 넘습니다."); continue; }
					Map<String,Object> q = svc.parseQuoteXls(b, nm);
					q.put("fileB64", b64);
					/* 기존에 올린 게 있는지 (2026-09-17) — 미리보기에 「이미 올린 견적서」 배지 */
					if (!poStr(q.get("docNo")).isEmpty()) { Map<String,Object> k = new HashMap<String,Object>(); k.put("compCd", session.getAttribute("s_comp_cd")); k.put("docNo", poStr(q.get("docNo"))); k.put("mgrNm", poStr(q.get("mgrNm")).trim()); q.put("exists", svc.selectQuoteByDoc(k)); }
					if (((List<?>) q.get("lines")).isEmpty() && poStr(q.get("docNo")).isEmpty()) errs.add(nm + " : 견적서 양식을 찾지 못했습니다(문서 번호·품명·수량·단가 머리글이 있어야 합니다).");
					docs.add(q);
				} catch (Exception e) {
					log.error(" quoteParse " + nm + " : " + e.getMessage());
					errs.add(nm + " : 읽지 못했습니다 — " + e.getClass().getSimpleName() + (e.getMessage() == null ? "" : " " + e.getMessage()));
				}
			}
			res.put("docs", docs); res.put("errors", errs);
			return res;
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/quoteSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> quoteSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				List<Map<String,Object>> docs = (List<Map<String,Object>>) p.get("docs");
				if (docs == null || docs.isEmpty()) return ResponseEntity.status(400).body("저장할 견적서가 없습니다.");
				/* ★기존에 올린 게 있으면 먼저 묻는다 (2026-09-17) — confirm=Y 가 아니면 409 + 「문서번호(등록일시·담당자)」 목록. 화면이 확인창을 띄우고 confirm=Y 로 다시 보낸다.
				   화면 목록(기간 필터)이 아니라 서버가 문서번호로 찾으므로 기간 밖에 있는 것도 잡는다. */
				if (!"Y".equals(poStr(p.get("confirm")))) {
					StringBuilder dup = new StringBuilder();
					for (Map<String,Object> q : docs) {
						String dn = poStr(q.get("docNo")); if (dn.isEmpty()) continue;
						Map<String,Object> k = new HashMap<String,Object>(); k.put("compCd", compCd); k.put("docNo", dn); k.put("mgrNm", poStr(q.get("mgrNm")).trim());   // 번호는 담당자별 (2026-10-01)
						Map<String,Object> ex = svc.selectQuoteByDoc(k);
						if (ex != null) { if (dup.length() > 0) dup.append("\n"); dup.append(dn).append(" (").append(poStr(ex.get("regDttm")).length() >= 16 ? poStr(ex.get("regDttm")).substring(0, 16) : poStr(ex.get("regDttm"))).append(poStr(ex.get("regUser")).isEmpty() ? "" : " · " + poStr(ex.get("regUser"))).append(")"); }
					}
					if (dup.length() > 0) return ResponseEntity.status(409).body(dup.toString());
				}
				int n = 0; StringBuilder seqs = new StringBuilder(); long lastSeq = 0;
				for (Map<String,Object> q : docs) { long s = svc.saveQuote(q, u, request.getRemoteAddr(), compCd); if (seqs.length() > 0) seqs.append(','); seqs.append(s); lastSeq = s; n++; }
				/* JSON 으로 (2026-09-17 「저장 출력 오류」) — 종전 「n|번호」 글자를 화면이 번호로 못 읽어 출력·재저장이 「저장 전」으로 취급됐다 */
				/* 저장된 번호도 돌려준다 (2026-10-01) — 제출완료 뒤 고치면 서버가 새 판 번호(-02 …)를 매기므로 화면이 그 번호로 갈아탄다 */
				String lastDoc = "";
				if (lastSeq > 0) { Map<String,Object> k = new HashMap<String,Object>(); k.put("compCd", compCd); k.put("quoteSeq", Long.valueOf(lastSeq)); Map<String,Object> lm = svc.selectQuoteMst(k); if (lm != null) lastDoc = poStr(lm.get("docNo")); }
				return ResponseEntity.ok().header("Content-Type", "application/json;charset=UTF-8").body("{\"cnt\":" + n + ",\"seqs\":[" + seqs + "],\"seq\":" + lastSeq + ",\"docNo\":\"" + lastDoc.replace("\\", "\\\\").replace("\"", "\\\"") + "\"}");
			} catch (Exception e) {
				/* 채택된 견적서를 사유 없이 고치려 한 경우 (2026-09-29) — 화면이 사유를 묻고 다시 보낸다 */
				String msg = e.getMessage() == null ? "" : e.getMessage();
				if (msg.startsWith("QUOTE_ADOPTED:") || msg.startsWith("QUOTE_OLDREV:") || msg.startsWith("QUOTE_DUPNO:")) return ResponseEntity.status(400).body(msg);   // 이전 판 수정 차단 (2026-10-01)
				log.error(" quoteSave ERROR : " + msg); return ResponseEntity.status(500).body(msg);
			}
		}
		@RequestMapping(value="/mangr/quoteList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteList(@RequestParam(value="frDt", required=false) String frDt, @RequestParam(value="toDt", required=false) String toDt,
		                                    @RequestParam(value="mgrNm", required=false) String mgrNm, @RequestParam(value="findData", required=false) String findData,
		                                    @RequestParam(value="statGb", required=false) String statGb,
		                                    @RequestParam(value="inclOld", required=false) String inclOld,
		                                    HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>();
			q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", frDt); q.put("toDt", toDt); q.put("mgrNm", mgrNm); q.put("findData", findData);
			q.put("statGb", statGb);   // 진행 상태 거르기 (2026-09-29) — 빈 값이면 전체
			q.put("inclOld", inclOld); // 이전 판 포함 (2026-10-01) — 'Y' 가 아니면 사슬의 최신 판만
			res.put("data", svc.selectQuoteList(q));
			return res;
		}
		/* 견적서 변경 이력 (2026-10-01 「최종이 만들어지기까지 이력 조회」) — 그 견적서의 개정 사슬(앞 판·뒤 판 전부, 지운 판 제외) */
		@RequestMapping(value="/mangr/quoteRevHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteRevHist(@RequestParam("quoteSeq") long quoteSeq, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("quoteSeq", Long.valueOf(quoteSeq));
			res.put("data", svc.selectQuoteRevHist(q));
			return res;
		}
		@RequestMapping(value="/mangr/quoteDetail.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteDetail(@RequestParam("quoteSeq") long quoteSeq, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("quoteSeq", Long.valueOf(quoteSeq));
			res.put("data", svc.selectQuoteDtl(q));
			return res;
		}
		/* 견적서 작성·출력 (2026-09-17 「여기에서 견적서 작성 및 출력 가능하게」) — 작성 화면 mangr/quoteEdit.jsp (새로/수정), 인쇄 mangr/quotePrint.jsp
		   저장은 quoteSave.do 그대로(파일 없이) — 같은 문서번호는 대체되므로 「수정」도 같은 길이다. */
		@RequestMapping(value="/mangr/quoteEdit.do")
		public String quoteEdit(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/quoteEdit";
		}
		/* 원가·마진 계산 (2026-09-17 — 표본 오택현.xls 「견적서를 내기 위한 원가계산」) — 화면뿐, DB 표 없음. 센터 비율은 compSetPatch key=cost */
		@RequestMapping(value="/mangr/costCalc.do")
		public String costCalc(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/costCalc";
		}
		/* 원가 관리 (2026-09-21 「비용 등록까지 해서 … 전체 원가관리」) — 회사 전체의 달별 매출·매입원가·비용·순이익. 매출 관리 ▸ 원가 관리.
		   ★총괄관리자만 — 메뉴 숨김 + 직접 URL 차단(비용 등록과 같은 규칙). 자료는 아래 costBase.do */
		@RequestMapping(value="/mangr/costMng.do")
		public String costMng(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			if (!isChief(session)) return "redirect:/main.do";
			return ".raw/main/mangr/costMng";
		}
		/* 원가 관리 자료 (2026-09-21) — 총괄관리자만.
		   최근 N개월(기본 = 끝난 달까지, cur=Y 면 이번 달 포함)의 달별 매출·매입원가(매출 그래프 selectSalesChart 와 같은 규칙)와
		   비용(마감과 같은 규칙 expenseSumOf — 사용 끈 항목 제외, 택배 자동 포함)을 모아 준다. 비용률 = 비용 합 ÷ 매출 합.
		   화면은 이 비용률을 판매 계에 곱해 품목마다 간접비를 싣는다. DB 쓰기 없음. */
		@RequestMapping(value="/mangr/costBase.do", method = RequestMethod.POST)
		@ResponseBody
		@SuppressWarnings("unchecked")
		public Map<String,Object> costBase(@RequestParam(value="months", required=false, defaultValue="3") int months,
		                                   @RequestParam(value="cur", required=false, defaultValue="N") String cur,
		                                   HttpSession session, javax.servlet.http.HttpServletResponse response) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { response.setStatus(401); res.put("error", "로그인이 필요합니다."); return res; }
			if (!isChief(session)) { response.setStatus(403); res.put("error", "총괄관리자만 볼 수 있습니다."); return res; }
			String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
			int n = Math.max(1, Math.min(24, months));
			java.time.YearMonth last = "Y".equals(cur) ? java.time.YearMonth.now() : java.time.YearMonth.now().minusMonths(1);
			java.time.YearMonth first = last.minusMonths(n - 1);
			java.time.format.DateTimeFormatter F = java.time.format.DateTimeFormatter.ofPattern("yyyyMM");
			egovframework.konet.user.model.ClosingDTO dto = new egovframework.konet.user.model.ClosingDTO();
			dto.setCompCd(compCd); dto.setFromDt(first.format(F) + "01"); dto.setToDt(last.format(F) + "01");
			Map<String,double[]> byYm = new java.util.TreeMap<String,double[]>();   // ym → {매출, 매입원가}
			for (java.time.YearMonth m = first; !m.isAfter(last); m = m.plusMonths(1)) byYm.put(m.format(F), new double[]{0, 0});
			for (Map<String,Object> r : svc.selectSalesChart(dto)) {
				double[] a = byYm.get(poStr(r.get("ym"))); if (a == null) continue;
				a[0] += costNum(r.get("saleAmt")); a[1] += costNum(r.get("costAmt"));
			}
			List<Map<String,Object>> rows = new java.util.ArrayList<Map<String,Object>>();
			Map<String,double[]> byItem = new java.util.LinkedHashMap<String,double[]>(); Map<String,String> itemNm = new HashMap<String,String>();
			double tSale = 0, tCost = 0, tExp = 0;
			for (Map.Entry<String,double[]> e : byYm.entrySet()) {
				String ym = e.getKey(); double exp = svc.expenseSumOf(ym, compCd);
				Map<String,Object> row = new HashMap<String,Object>();
				row.put("ym", ym); row.put("saleAmt", Math.round(e.getValue()[0])); row.put("costAmt", Math.round(e.getValue()[1])); row.put("expAmt", Math.round(exp));
				rows.add(row); tSale += e.getValue()[0]; tCost += e.getValue()[1]; tExp += exp;
				Map<String,Object> mi = new HashMap<String,Object>(); row.put("items", mi);   // 그 달의 항목별 금액 {itemCd: amt} — 원가 관리의 「비용 항목 × 달」
				/* 항목별 — 비용 등록 화면과 같은 자료(사용 끈 항목 제외, 택배 자동은 auto 금액) */
				Map<String,Object> mon = svc.selectExpenseMonth(ym, compCd);
				Map<String,Object> auto = (Map<String,Object>) mon.get("auto");
				Map<String,Double> trx = new HashMap<String,Double>();
				for (Map<String,Object> t : (List<Map<String,Object>>) mon.get("trx")) trx.put(poStr(t.get("itemCd")), costNum(t.get("amt")));
				for (Map<String,Object> it : (List<Map<String,Object>>) mon.get("items")) {
					if (!"Y".equals(poStr(it.get("useYn")))) continue;
					String cd = poStr(it.get("itemCd")); itemNm.put(cd, poStr(it.get("itemNm")));
					double amt = "PARCEL".equals(poStr(it.get("autoSrc"))) ? (auto == null ? 0 : costNum(auto.get("amt"))) : (trx.get(cd) == null ? 0 : trx.get(cd));
					double[] a = byItem.get(cd); if (a == null) { a = new double[]{0}; byItem.put(cd, a); } a[0] += amt;
					if (Math.round(amt) != 0) mi.put(cd, Math.round(amt));
				}
			}
			List<Map<String,Object>> items = new java.util.ArrayList<Map<String,Object>>();
			for (Map.Entry<String,double[]> e : byItem.entrySet()) { if (Math.round(e.getValue()[0]) == 0) continue; Map<String,Object> m = new HashMap<String,Object>(); m.put("itemCd", e.getKey()); m.put("itemNm", itemNm.get(e.getKey())); m.put("amt", Math.round(e.getValue()[0])); items.add(m); }
			res.put("months", rows); res.put("items", items);
			res.put("saleAmt", Math.round(tSale)); res.put("costAmt", Math.round(tCost)); res.put("expAmt", Math.round(tExp));
			res.put("expRate", tSale > 0 ? Math.round(tExp / tSale * 10000.0) / 100.0 : 0);   // % 소수 둘째 자리
			res.put("fromYm", first.format(F)); res.put("toYm", last.format(F));
			return res;
		}
		private static double costNum(Object o) { if (o == null) return 0; try { return Double.parseDouble(String.valueOf(o).replace(",", "").trim()); } catch (Exception e) { return 0; } }
		@RequestMapping(value="/mangr/quoteMst.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteMst(@RequestParam("quoteSeq") long quoteSeq, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) return res;
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("quoteSeq", Long.valueOf(quoteSeq));
			res.put("mst", svc.selectQuoteMst(q)); res.put("lines", svc.selectQuoteDtl(q));
			return res;
		}
		/* 쌓인 담당자·수신 이름 (2026-09-17) — 작성 화면의 목록(datalist). {mgr:[…], recv:[…]} 최근 차례 */
		@RequestMapping(value="/mangr/quoteNames.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteNames(HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			List<String> mgr = new java.util.ArrayList<String>(), recv = new java.util.ArrayList<String>();
			if (session.getAttribute("s_comp_cd") != null) {
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd"));
				for (Map<String,Object> r : svc.selectQuoteNames(q)) { if ("mgr".equals(poStr(r.get("kind")))) mgr.add(poStr(r.get("nm"))); else recv.add(poStr(r.get("nm"))); }
			}
			res.put("mgr", mgr); res.put("recv", recv);
			return res;
		}
		/* 문서번호 → 지금 활성 번호 (2026-09-17 「저장 후 출력 시 오류」) — 저장 직후 화면이 응답 번호 대신 이것으로 확정한다(대체 저장 뒤 옛 번호로 인쇄하던 것) */
		@RequestMapping(value="/mangr/quoteByDoc.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteByDoc(@RequestParam("docNo") String docNo, @RequestParam(value="mgrNm", required=false) String mgrNm, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("quoteSeq", 0);
			if (session.getAttribute("s_comp_cd") == null || docNo == null || docNo.trim().isEmpty()) return res;
			Map<String,Object> k = new HashMap<String,Object>(); k.put("compCd", session.getAttribute("s_comp_cd")); k.put("docNo", docNo.trim()); k.put("mgrNm", mgrNm == null ? "" : mgrNm.trim());   // 번호는 담당자별 (2026-10-01)
			Map<String,Object> ex = svc.selectQuoteByDoc(k);
			if (ex != null) { res.put("quoteSeq", ex.get("quoteSeq")); res.put("docNo", ex.get("docNo")); }
			return res;
		}
		@RequestMapping(value="/mangr/quoteNextNo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteNextNo(@RequestParam(value="quoteDt", required=false) String quoteDt,
		                                      @RequestParam(value="mgrNm", required=false) String mgrNm,
		                                      @RequestParam(value="docBase", required=false) String docBase, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("docNo", ""); return res; }
			/* 담당자별·날짜별 다음 번호 (2026-10-01) — docBase 를 주면(개정판 미리 보기) 그 머리의 다음 번호 */
			res.put("docNo", svc.nextQuoteNo(String.valueOf(session.getAttribute("s_comp_cd")), quoteDt, mgrNm, docBase));
			return res;
		}
		@RequestMapping(value="/mangr/quotePrint.do")
		public String quotePrint(@RequestParam("quoteSeq") long quoteSeq, Model model, HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("quoteSeq", Long.valueOf(quoteSeq));
			return quoteFillPrint(svc.selectQuoteMst(q), model, false);
		}
		/* ★공개 견적서 (2026-09-28 「발주서 관리처럼 카톡 공유」) — 카톡 카드가 여는 주소. 로그인 없이 토큰만으로 읽는다.
		     토큰이 없거나 틀리면 mst 가 null 이라 화면이 「견적서를 찾을 수 없습니다」만 보여 준다(발주서 /pub/po.do 와 같은 규칙).
		   ★한 주소 = 견적서 한 장이다 (2026-09-28 사용자 확정 「카톡은 하나씩 선택하게」) —
		     같은 거래처 여러 건을 한 링크로 묶는 것을 잠깐 만들다가 되돌렸다. 다시 얘기가 나오면 이 이력부터 확인할 것. */
		@RequestMapping(value="/pub/quote.do")
		public String quotePublic(@RequestParam(value="t", required=false) String token,
		                          @RequestParam(value="s", required=false) String trackKey, Model model) throws Exception {
			Map<String,Object> mst = svc.selectQuoteMstByToken(token);
			if (mst != null) sendHistView(trackKey, "QUOTE");   /* 읽음·열람 — 전송이력이 있으면 센다 */
			return quoteFillPrint(mst, model, true);
		}
		/** 인쇄 화면 채우기 — 로그인 인쇄와 공개 링크가 <같은 JSP·같은 값>을 쓴다(양식이 두 벌로 갈리지 않게).
		 *  ★공개 쪽은 세션이 없으므로 회사 정보는 «그 견적서가 실어 온 회사코드»로 읽는다 — 이게 유일한 열쇠다
		 *    (거래명세서에서 이 값을 안 실어 공급자 칸이 절반만 찍힌 사고가 있었다. 2026-09-10). */
		private String quoteFillPrint(Map<String,Object> mst, Model model, boolean pub) throws Exception {
			model.addAttribute("pub", pub);
			model.addAttribute("mst", mst);
			if (mst != null) {
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("quoteSeq", mst.get("quoteSeq")); q.put("compCd", mst.get("compCd"));
				java.util.List<Map<String,Object>> items = svc.selectQuoteDtl(q);
				quoteNmSpan(mst, items);   /* 같은 품명 잇단 줄(MOQ 변형) 세로 합침 (2026-11-11) · 동판·목형 줄은 그 품목 순번에 묶음 (2026-11-13) */
				model.addAttribute("items", items);
				Map<String,Object> c = new HashMap<String,Object>(); c.put("compCd", mst.get("compCd"));
				Map<String,Object> comp = svc.selectCompInfo(c); if (comp == null) comp = new HashMap<String,Object>();
				poFillDefault(comp, "compNm", "company.name"); poFillDefault(comp, "busiNum", "company.busi.num"); poFillDefault(comp, "compCeo", "company.ceo");
				poFillDefault(comp, "compAddr", "company.addr"); poFillDefault(comp, "compTel", "company.tel"); poFillDefault(comp, "compType", "company.type");
				poFillDefault(comp, "compFax", "company.fax");
				/* ★업태는 기준정보(회사 정보 ▸ 업태 = TBL_COMP_MST.BIZ_COND)가 먼저다 (2026-10-01 사용자 「업태 기준정보 읽어서 — 제조가 빠짐」).
				     종전엔 company.properties 의 고정값 「도. 소매」가 늘 덮어써 회사 정보의 「제조,도소매」가 안 나왔다. 회사 정보가 비어 있을 때만 설정값으로 물러선다. */
				String bizCond = poStr(comp.get("bizCond")); if (!bizCond.isEmpty()) comp.put("compType", bizCond);
				model.addAttribute("comp", comp);
			}
			return ".raw/main/mangr/quotePrint";
		}
		/** 같은 품명이 잇달아 있으면(MOQ 변형 줄 — 2026-11-11 「1번 품명은 고정, MOQ 수량만 다르게」) 인쇄에서 순번·품명 칸을 세로로 합친다 :
		 *  첫 줄 nmSpan = 줄 수, 이어지는 줄 0, 보통 줄 1. 원가 포함 품명비 줄(인쇄에서 빠지는 줄)은 건너뛰고 센다. 품명·제조사가 같아야 한 묶음. */
		/* ★noSpan (2026-11-13 사용자 「출력도 화면처럼 — 동판·목형은 번호 카운트 안 함 · 품목 번호 따라가게」) = 순번 칸 세로 합침 줄 수 :
		     품목 줄 + MOQ 변형 줄 + 딸린 품명비(동판·목형) 서브 줄. 서브 줄은 noSpan 0(순번 칸 없음)·nmSpan 1(품명 칸은 따로). 판정 = UserServiceImpl.quoteSubFlags(엑셀과 공용) */
		private static void quoteNmSpan(Map<String,Object> mst, java.util.List<Map<String,Object>> items) {
			if (items == null) return;
			java.util.List<Map<String,Object>> vis = new java.util.ArrayList<Map<String,Object>>();
			for (Map<String,Object> it : items) {
				boolean cost = poNum(it.get("unitPrice")) <= 0 && poNum(it.get("amt")) <= 0 && poStr(it.get("remark")).startsWith("원가 포함");
				it.put("nmSpan", Integer.valueOf(1)); it.put("noSpan", Integer.valueOf(1));
				if (!cost) vis.add(it);
			}
			boolean[] sub = egovframework.konet.user.service.impl.UserServiceImpl.quoteSubFlags(mst, vis);
			int i = 0;
			while (i < vis.size()) {
				String nm = poStr(vis.get(i).get("prodNm")).trim(), mk = poStr(vis.get(i).get("makerNm")).trim();
				int j = i + 1;
				while (j < vis.size() && !sub[j] && !nm.isEmpty() && nm.equals(poStr(vis.get(j).get("prodNm")).trim()) && mk.equals(poStr(vis.get(j).get("makerNm")).trim())) j++;
				int e = j; while (e < vis.size() && sub[e]) e++;   /* 딸린 동판·목형 줄 */
				vis.get(i).put("nmSpan", Integer.valueOf(j - i)); vis.get(i).put("noSpan", Integer.valueOf(e - i));
				for (int k = i + 1; k < j; k++) { vis.get(k).put("nmSpan", Integer.valueOf(0)); vis.get(k).put("noSpan", Integer.valueOf(0)); }
				for (int k = j; k < e; k++) { vis.get(k).put("nmSpan", Integer.valueOf(1)); vis.get(k).put("noSpan", Integer.valueOf(0)); }
				i = e;
			}
		}
		/** 견적서 공유 주소 — 화면이 [💬 카톡]·[🔗 링크]를 누르면 부른다. 토큰을 발급(처음 한 번)하고 공개 주소를 돌려준다 */
		/* 견적서 진행 상태·일자 (2026-09-29 「제출완료·채택·거절·보류 각 항목에 대한 일자 관리」)
		   body {quoteSeq, statGb:W|S|A|R|H, submitDt, adoptDt, rejectDt, holdDt, statMemo} — 네 일자를 한 번에 받는다(빈 값 = 그 일자 지움) */
		@RequestMapping(value="/mangr/quoteStat.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteStat(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session,
		                                    javax.servlet.http.HttpServletResponse response) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { response.setStatus(401); res.put("error", "로그인이 필요합니다."); return res; }
				long seq = Math.round(poNum(body.get("quoteSeq")));
				if (seq <= 0) { response.setStatus(400); res.put("error", "견적서를 고르세요."); return res; }
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("quoteSeq", Long.valueOf(seq)); p.put("compCd", session.getAttribute("s_comp_cd"));
				p.put("statGb", poStr(body.get("statGb")));
				p.put("submitDt", poStr(body.get("submitDt"))); p.put("adoptDt", poStr(body.get("adoptDt")));
				p.put("rejectDt", poStr(body.get("rejectDt"))); p.put("holdDt", poStr(body.get("holdDt")));
				p.put("statMemo", poStr(body.get("statMemo")));
				p.put("statUser", session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
				p.put("statIp", request.getRemoteAddr());
				/* ★관리자 승인 전이면 제출완료·채택·거절로 못 바꾼다 (2026-11-12 「승인 안되면 제출완료, 채택, 거절 안되게」) — 화면(quoteMng stOpen·stSave)이 먼저 막고 마지막 문은 여기.
				   작성 중·보류는 그대로 된다. 이미 그 상태인 옛 줄은 메모·그 일자를 고칠 수 있다 — 막는 것은 «새로 그 상태로 옮기기»와 «그 일자를 새로 넣기»뿐 */
				Map<String,Object> cq = new HashMap<String,Object>(); cq.put("compCd", session.getAttribute("s_comp_cd")); cq.put("quoteSeq", Long.valueOf(seq));
				Map<String,Object> cur = svc.selectQuoteMst(cq);
				if (cur == null) { response.setStatus(404); res.put("error", "견적서를 찾을 수 없습니다."); return res; }
				if (!"Y".equals(poStr(cur.get("apprYn")))) {
					String ng = poStr(body.get("statGb")).toUpperCase(), og = poStr(cur.get("statGb"));
					String[][] gk = { { "S", "submitDt", "제출완료" }, { "A", "adoptDt", "채택" }, { "R", "rejectDt", "거절" } };   // 보류는 넣었다가 뺐다(같은 날 「다시 보류는 미포함」)
					for (String[] k : gk) {
						if (k[0].equals(og)) continue;
						String nd = poStr(body.get(k[1])).replace("-", ""), od = poStr(cur.get(k[1])).replace("-", "");
						if (k[0].equals(ng) || (!nd.isEmpty() && !nd.equals(od))) {
							response.setStatus(409); res.put("code", "NOAPPR");
							res.put("error", "관리자(총괄관리자) 승인 전입니다 — 승인된 견적서만 " + k[2] + (k[0].equals(ng) ? "(으)로 바꿀 수 있습니다." : " 일자를 넣을 수 있습니다."));
							return res;
						}
					}
				}
				int n = svc.saveQuoteStat(p);
				if (n == 0) { response.setStatus(404); res.put("error", "견적서를 찾을 수 없습니다."); return res; }
				res.put("result", "OK"); res.put("cnt", n);
				return res;
			} catch (Exception e) { log.error(" quoteStat ERROR : " + e.getMessage()); response.setStatus(500); res.put("error", e.getMessage()); return res; }
		}
		@RequestMapping(value="/mangr/quoteShare.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteShare(@RequestParam("quoteSeq") long quoteSeq, HttpServletRequest request, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			/* ★관리자 승인 전이면 공개 주소를 내주지 않는다 (2026-11-05 「카톡공유 관리자 승인없이 못올라게」) — 화면이 먼저 막지만 마지막 문은 여기(+ updateQuoteShare WHERE) */
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("quoteSeq", Long.valueOf(quoteSeq));
			Map<String,Object> mst = svc.selectQuoteMst(q);
			if (mst == null) { res.put("result", "FAIL"); res.put("message", "견적서를 찾을 수 없습니다."); return res; }
			if (!"Y".equals(poStr(mst.get("apprYn")))) { res.put("result", "FAIL"); res.put("code", "NOAPPR"); res.put("message", "관리자(총괄관리자) 승인 전입니다 — 승인된 견적서만 카톡 공유·링크 복사가 됩니다."); return res; }
			String token = svc.shareQuote(quoteSeq, String.valueOf(session.getAttribute("s_comp_cd")));
			if (token == null || token.isEmpty()) { res.put("result", "FAIL"); res.put("message", "견적서를 찾을 수 없습니다."); return res; }
			res.put("result", "OK");
			res.put("url", poShareBase(request) + "/pub/quote.do?t=" + token);
			return res;
		}
		/* 견적서 관리자 승인·취소 (2026-11-05 「카톡공유 관리자 승인없이 못올라게」) — 총괄관리자(s_main_gu '1')만. body = { quoteSeq, apprYn:'Y'|'N' } */
		@RequestMapping(value="/mangr/quoteAppr.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteAppr(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session,
		                                    javax.servlet.http.HttpServletResponse response) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { response.setStatus(401); res.put("error", "로그인이 필요합니다."); return res; }
				if (!leaveAdmin(session)) { response.setStatus(403); res.put("error", "견적서 승인은 관리자(총괄관리자)만 할 수 있습니다."); return res; }
				long seq = Math.round(poNum(body.get("quoteSeq")));
				if (seq <= 0) { response.setStatus(400); res.put("error", "견적서를 고르세요."); return res; }
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("quoteSeq", Long.valueOf(seq)); p.put("compCd", session.getAttribute("s_comp_cd"));
				p.put("apprYn", poStr(body.get("apprYn")));
				p.put("apprUser", session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
				p.put("apprIp", request.getRemoteAddr());
				int n = svc.approveQuote(p);
				if (n == 0) { response.setStatus(404); res.put("error", "견적서를 찾을 수 없습니다."); return res; }
				res.put("result", "OK"); res.put("apprYn", p.get("apprYn")); res.put("apprUser", p.get("apprUser"));
				res.put("apprDttm", new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date()));
				return res;
			} catch (Exception e) { log.error(" quoteAppr ERROR : " + e.getMessage()); response.setStatus(500); res.put("error", e.getMessage()); return res; }
		}
		/* 견적서 엑셀 (2026-09-17 「엑셀로 출력은 양식 그대로」) — 우리 양식 파일(quote_tpl1/2.xls)에 값만 채워 내려준다. 파일 이름 = 문서번호.xls */
		@RequestMapping(value="/mangr/quoteExcel.do")
		public void quoteExcel(@RequestParam("quoteSeq") long quoteSeq, HttpSession session, javax.servlet.http.HttpServletResponse response) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { response.sendError(401); return; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("quoteSeq", Long.valueOf(quoteSeq));
			Map<String,Object> mst = svc.selectQuoteMst(q);
			if (mst == null) { response.sendError(404); return; }
			/* 회사 도장 (2026-09-19) — 인쇄(quotePrint)와 같은 회사 정보에서. 엑셀 「대표이사」 칸에 겹쳐 찍힌다 */
			try {
				Map<String,Object> c = new HashMap<String,Object>(); c.put("compCd", session.getAttribute("s_comp_cd"));
				Map<String,Object> comp = svc.selectCompInfo(c);
				if (comp != null && comp.get("stampImg") != null) mst.put("stampImg", comp.get("stampImg"));
				if (comp != null && !poStr(comp.get("bizCond")).isEmpty()) mst.put("supBizCond", poStr(comp.get("bizCond")));   // 업태 = 기준정보 (2026-10-01) — 양식에 박힌 「도. 소매」를 갈아 끼운다
			} catch (Exception e) { /* 도장 없이 나간다 */ }
			byte[] b = svc.buildQuoteXls(mst, svc.selectQuoteDtl(q));
			String nm = poStr(mst.get("docNo")); if (nm.isEmpty()) nm = "견적서"; nm += ".xls";
			String enc = java.net.URLEncoder.encode(nm, "UTF-8").replace("+", "%20");
			response.setContentType("application/vnd.ms-excel");
			response.setHeader("Content-Disposition", "attachment; filename=\"" + enc + "\"; filename*=UTF-8''" + enc);
			response.setContentLength(b.length);
			response.getOutputStream().write(b); response.getOutputStream().flush();
		}
		/* 견적서별 비교분석 (2026-09-17) — {seqs:[…]} 최대 30건. 고른 견적서들의 품목 줄 전부를 주고 화면이 품명 × 견적서 행렬로 짠다 */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/quoteCompare.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteCompare(@RequestBody Map<String,Object> p, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			List<Long> seqs = new java.util.ArrayList<Long>();
			Object raw = p.get("seqs");
			if (raw instanceof List) for (Object o : (List<Object>) raw) { long v = Math.round(poNum(o)); if (v > 0 && seqs.size() < 30) seqs.add(Long.valueOf(v)); }
			if (seqs.isEmpty()) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("seqs", seqs);
			res.put("data", svc.selectQuoteCompare(q));
			return res;
		}
		/* ★자동연계 견적 작성 (2026-11-18 사용자 「견적서 작성 내용으로 … 자동연계 견적서 작성 구성(동판·목형 포함)」) — 견적서 작성 화면의 [⚡ 자동연계 작성] 창이 한 번 읽는다.
		   docs = 최근 견적서(최신 판) 머리 + 근거자료(calcJson) · lines = 그 견적서들의 품목 줄. 화면(asset/js/quote-autolink.js)이 품목별 이력으로 짠다. 조회만 — 저장은 종전 quoteSave.do 그대로. */
		@RequestMapping(value="/mangr/quoteItemHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteItemHist(HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("docs", new java.util.ArrayList<Object>()); res.put("lines", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd"));
			res.put("docs", svc.selectQuoteHistDocs(q));
			res.put("lines", svc.selectQuoteHistLines(q));
			return res;
		}
		/* 원본 내려받기 — base64 를 풀어 그대로 준다. 파일 이름은 올린 이름(없으면 문서번호.xls) */
		@RequestMapping(value="/mangr/quoteFile.do")
		public void quoteFile(@RequestParam("quoteSeq") long quoteSeq, HttpSession session, javax.servlet.http.HttpServletResponse response) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { response.sendError(401); return; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("quoteSeq", Long.valueOf(quoteSeq));
			Map<String,Object> f = svc.selectQuoteFile(q);
			if (f == null || f.get("fileB64") == null) { response.sendError(404); return; }
			byte[] b = Base64.getDecoder().decode(String.valueOf(f.get("fileB64")));
			String nm = poStr(f.get("fileNm")); if (nm.isEmpty()) nm = poStr(f.get("docNo")) + ".xls";
			String enc = java.net.URLEncoder.encode(nm, "UTF-8").replace("+", "%20");
			response.setContentType(nm.toLowerCase().endsWith(".xlsx") ? "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" : "application/vnd.ms-excel");
			response.setHeader("Content-Disposition", "attachment; filename=\"" + enc + "\"; filename*=UTF-8''" + enc);
			response.setContentLength(b.length);
			response.getOutputStream().write(b); response.getOutputStream().flush();
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/quoteDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> quoteDelete(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				List<Object> seqs = (List<Object>) p.get("seqs"); int n = 0;
				if (seqs != null) for (Object o : seqs) {
					Map<String,Object> q = new HashMap<String,Object>();
					q.put("compCd", session.getAttribute("s_comp_cd")); q.put("quoteSeq", Long.valueOf(Math.round(poNum(o))));
					q.put("regUser", session.getAttribute("s_user_id")); q.put("regIp", request.getRemoteAddr());
					n += svc.deleteQuote(q);
				}
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" quoteDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= DC 발주 등록 (2026-09-17) =================
		   삼성웰스토리 SRM 「발주현황조회」에서 상품종류 DC 인 발주 — 발주현황표(통합가마감/라벨발행)에는 안 실린다.
		   그래서 정산서가 올 때까지 재고가 안 빠지고, 출고내역 대사에서는 「정산서만」으로 떴다.
		   · 원본 두 가지 : 입고예약서(PDF, 입고예약서번호·업체출고일·발주번호·납품장소) / 발주서(엑셀 ZMMA_XI_13_PO_QUERY, 발주일자·납기일자, 발주번호 없음)
		   · 저장 = TBL_SHIPOUT_MST, PROD_KIND='DC'. 출고장은 납품장소 이름으로(없으면 평택 E500 — 사용자 확정 2026-09-17)
		   · 납기현황관리(대시보드·납기세부·이력)에서만 빠지고 재고 원장·정산서 교체·월별 출고현황·마감·출고내역 대사에는 들어간다
		   · 멀티파트 설정이 없어 파일은 base64 JSON 으로 받는다. 해석은 서버(POI · itext)가 하고 화면은 미리보기 후 저장한다 */
		/* ================= 토더 발주 등록 (2026-09-21) — 토더(가맹점 발주 플랫폼) 「상품별 발주 목록」 엑셀 → TBL_SHIPOUT_MST PROD_KIND='TD'.
		   엑셀은 화면이 읽는다(SheetJS). 사업장코드·품목코드는 화면에서 넣고, 저장된 (이름 → 코드) 짝이 다음 업로드의 자동 매칭이 된다.
		   DC 발주와 같은 자리 — 재고·정산서 대사·월별 출고현황·마감 포함 / 납기현황관리 제외. ================= */
		@RequestMapping(value="/shipout/toderPo.do")
		public String toderPo(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/toderPo";
		}
		@RequestMapping(value="/shipout/toderPoMap.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> toderPoMap(HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>(); Map<String,String> biz = new HashMap<String,String>(), item = new HashMap<String,String>();
			if (session.getAttribute("s_comp_cd") != null) {
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd"));
				for (Map<String,Object> r : svc.selectTdPoMap(q)) { if ("biz".equals(poStr(r.get("kind")))) biz.put(poStr(r.get("nm")), poStr(r.get("cd"))); else item.put(poStr(r.get("nm")), poStr(r.get("cd"))); }
			}
			res.put("biz", biz); res.put("item", item);
			return res;
		}
		@RequestMapping(value="/shipout/toderPoList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> toderPoList(@RequestParam(value="frDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", fr); q.put("toDt", to);
			res.put("data", svc.selectTdPoList(q));
			return res;
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/toderPoSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> toderPoSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String ip = request.getRemoteAddr();
				String brand = poStr(p.get("brand")); String dcNm = "토더";   // 출고장 이름은 「토더」 하나로 (2026-09-21 사용자 지시) — 브랜드(샐러링 등)는 비고에 남긴다
				java.util.List<Map<String,Object>> in = (java.util.List<Map<String,Object>>) p.get("rows");
				java.util.List<egovframework.konet.user.model.ShipoutDTO> rows = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				if (in != null) for (Map<String,Object> m : in) {
					String dlv = poStr(m.get("dlvDt")).replace("-", "").replace("/", "");
					String bizCd = poStr(m.get("bizCd")), itemCd = poStr(m.get("itemCd")), bizNm = poStr(m.get("bizNm")), itemNm = poStr(m.get("itemNm"));
					long q = Math.round(poNum(m.get("qty")));
					if (!dlv.matches("[0-9]{8}") || bizCd.isEmpty() || itemCd.isEmpty() || bizNm.isEmpty() || itemNm.isEmpty() || q == 0) continue;
					egovframework.konet.user.model.ShipoutDTO d = new egovframework.konet.user.model.ShipoutDTO();
					d.setDlvDt(dlv); d.setShpoutDt(dlv);                       // 발주일자 = 납기일자 = 출고일자
					d.setDcCd("TODER"); d.setDcNm(dcNm);
					d.setBizCd(bizCd.length() > 20 ? bizCd.substring(0, 20) : bizCd); d.setBizNm(bizNm.length() > 100 ? bizNm.substring(0, 100) : bizNm);
					d.setItemCd(itemCd.length() > 30 ? itemCd.substring(0, 30) : itemCd); d.setItemNm(itemNm.length() > 200 ? itemNm.substring(0, 200) : itemNm);
					String unit = poStr(m.get("unit")); d.setUnit(unit.length() > 20 ? unit.substring(0, 20) : unit);
					d.setCurQty((int) q); d.setLabelQty((int) q);
					/* ★판매가(2026-09-22 사용자 확정 「매입가 → 판매가 · 부가세 포함」) — 토더 엑셀의 매입가가 곧 우리 판매가. 매출 = 수량 × 이 값 */
					if (!poStr(m.get("price")).isEmpty()) d.setSalePrice(poNum(m.get("price")));
					String ord = poStr(m.get("ordNo")); d.setOrdNo(ord.length() > 30 ? ord.substring(0, 30) : ord);
					String lineNo = poStr(m.get("no")); d.setOrdItemNo(lineNo.length() > 20 ? lineNo.substring(0, 20) : lineNo);   // 엑셀의 no — 반품이 (발주번호, 번호)로 온다(2026-09-21)
					d.setZone("TD"); d.setDlvGb("TD");
					String rmk = "토더 발주" + (brand.isEmpty() ? "" : "(" + brand + ")");
					if (!poStr(m.get("ordDttm")).isEmpty()) rmk += " · 발주일시 " + poStr(m.get("ordDttm"));
					if (!poStr(m.get("dueDt")).isEmpty()) rmk += " · 출고마감 " + poStr(m.get("dueDt"));
					if (!poStr(m.get("price")).isEmpty()) rmk += " · 단가 " + poStr(m.get("price"));
					if (!poStr(m.get("status")).isEmpty()) rmk += " · " + poStr(m.get("status"));
					d.setRemark(rmk.length() > 490 ? rmk.substring(0, 490) : rmk);
					String src = poStr(m.get("fileNm")); d.setSrcFile(src.length() > 250 ? src.substring(0, 250) : src);
					rows.add(d); dates.add(dlv);
				}
				if (rows.isEmpty()) return ResponseEntity.status(400).body("저장할 줄이 없습니다(발주일자·사업장코드·품목코드·수량을 확인하세요).");
				/* ★[2026-09-22 「사업장코드·품목코드 선택한 것에 대하여 없으면 등록 안 되게」] 마스터에 없는 코드가 한 줄이라도 있으면 통째로 거절한다.
				     종전(09-21)엔 「노랑 = 마스터에 없는 코드(그래도 저장은 된다)」였다 — 그런 줄은 재고에서 조용히 빠지고(우리 상품을 못 찾음) 매출도 못 붙는다. */
				java.util.LinkedHashSet<String> bc = new java.util.LinkedHashSet<String>(), ic = new java.util.LinkedHashSet<String>();
				for (egovframework.konet.user.model.ShipoutDTO r : rows) { bc.add(r.getBizCd()); ic.add(r.getItemCd()); }
				String miss = tdMissingCodes(bc, ic, compCd);
				if (miss != null) return ResponseEntity.status(400).body(miss);
				/* 재고 연동 (2026-09-21 저녁 「토더도 재고 맞추어 주고 정산서는 사용자 협의 후」) — 낮의 「TBL_SHIPOUT_MST 에만」을 바꿨다. 그 날짜들의 출고 원장을 다시 만든다 */
				int n = svc.saveTdPo(rows, u, ip, compCd);
				String warn = dcResync(dates, u, ip);
				return ResponseEntity.ok(n + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" toderPoSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/toderPoDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> toderPoDelete(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				java.util.List<Map<String,Object>> keys = (java.util.List<Map<String,Object>>) p.get("keys");
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				if (keys != null) for (Map<String,Object> k : keys) { String d = poStr(k.get("dlvDt")).replace("-", ""); if (d.matches("[0-9]{8}")) dates.add(d); }
				int n = svc.deleteTdPo(keys, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));
				String warn = dcResync(dates, u, request.getRemoteAddr());   // 지운 날짜들의 재고도 다시 맞춘다
				return ResponseEntity.ok(n + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" toderPoDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* ★[2026-09-22 「저장 후 품목코드·사업장코드 수정 가능하게」] {kind:'biz'|'item', nm:토더 이름, cd:새 코드}
		   이름 단위로 살아 있는 토더 줄을 모두 고친다(서비스 updateTdPoCode 머리말). 새 코드도 마스터에 있어야 한다 — 저장과 같은 관문.
		   품목을 고치면 그 이름이 든 날짜들의 재고 원장을 다시 만든다. 응답 = "고친 줄 수" (+ "|STOCKFAIL:사유") */
		@RequestMapping(value="/shipout/toderPoCode.do", method = RequestMethod.POST)
		public ResponseEntity<String> toderPoCode(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String kind = poStr(p.get("kind")), nm = poStr(p.get("nm")), cd = poStr(p.get("cd"));
				if (!("biz".equals(kind) || "item".equals(kind)) || nm.isEmpty() || cd.isEmpty()) return ResponseEntity.status(400).body("고칠 이름과 새 코드를 확인하세요.");
				if (cd.length() > ("biz".equals(kind) ? 20 : 30)) return ResponseEntity.status(400).body("코드가 너무 깁니다.");
				java.util.LinkedHashSet<String> bc = new java.util.LinkedHashSet<String>(), ic = new java.util.LinkedHashSet<String>();
				if ("biz".equals(kind)) bc.add(cd); else ic.add(cd);
				String miss = tdMissingCodes(bc, ic, compCd);
				if (miss != null) return ResponseEntity.status(400).body(miss);
				Map<String,Object> r = svc.updateTdPoCode(kind, nm, cd, u, request.getRemoteAddr(), compCd);
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				Object ds = r.get("dates"); if (ds instanceof java.util.List) for (Object d : (java.util.List<?>) ds) { String s = poStr(d); if (s.matches("[0-9]{8}")) dates.add(s); }
				String warn = dcResync(dates, u, request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(r.get("n")) + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" toderPoCode ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* ★[2026-09-22 「지금까지 반품은 수정으로 처리」] 저장된 토더 한 줄의 수량·판매가 고치기.
		   {ordNo, bizNm, itemNm, qty, price} — 키는 삭제와 같다. 수량 0 = 전량 반품(줄은 남고 재고·매출에서 빠진다).
		   고친 뒤 그 날짜의 재고 원장을 다시 만든다. 매출은 조회 때 수량 × 판매가로 세므로 따로 할 일이 없다. 응답 = "1" (+ "|STOCKFAIL:사유") */
		@RequestMapping(value="/shipout/toderPoRow.do", method = RequestMethod.POST)
		public ResponseEntity<String> toderPoRow(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String itemNm = poStr(p.get("itemNm")), bizNm = poStr(p.get("bizNm")), ordNo = poStr(p.get("ordNo"));
				if (itemNm.isEmpty() || bizNm.isEmpty()) return ResponseEntity.status(400).body("고칠 줄을 찾을 수 없습니다.");
				double qd = poNum(p.get("qty"));
				if (qd < 0 || qd != Math.floor(qd) || qd > 1000000) return ResponseEntity.status(400).body("수량은 0 이상의 정수로 넣으세요(0 = 전량 반품).");
				Double price = null;
				if (!poStr(p.get("price")).isEmpty()) { price = poNum(p.get("price")); if (price < 0) return ResponseEntity.status(400).body("판매가는 0 이상으로 넣으세요."); }
				String dlv = svc.updateTdPoRow(ordNo, bizNm, itemNm, (int) qd, price, u, request.getRemoteAddr(), compCd);
				if (dlv == null) return ResponseEntity.status(404).body("저장된 줄을 찾을 수 없습니다(다른 곳에서 지웠거나 다시 올렸을 수 있습니다) — [조회]로 새로 읽으세요.");
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>(); if (dlv.matches("[0-9]{8}")) dates.add(dlv);
				String warn = dcResync(dates, u, request.getRemoteAddr());
				return ResponseEntity.ok("1" + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" toderPoRow ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* ================= 동원홈푸드 등록 (2026-10-29 사용자 「대상 발주 등록 밑에 동원홈푸드 등록 메뉴 추가 · 토더 등록 형태 · 엑셀 동원홈푸드 매출장부 · 매출 및 재고 직접 연계」) =================
		   동원홈푸드 「직송발주정보_주문내역」 엑셀(배송일자·상품코드·상품명·규격·출고단위·최종주문량·주문번호·순번·배송처코드·배송처·주소·연락처)을 화면이 읽어(SheetJS)
		   TBL_SHIPOUT_MST 에 PROD_KIND='TD' · DC_CD='DONGWON' 으로 넣는다 — 토더와 같은 틀(매퍼 markDwPoReplace 머리말).
		   · 엑셀에 단가가 없다 → 화면이 지난 동원 저장 단가 → 계약단가 → 상품 판매가 차례로 채우고 사람이 고친다. 판매가 = ★부가세 별도(거래처 「동원홈푸드」 VAT_GB 별도).
		   · 사업장코드·품목코드는 토더와 같은 관문(tdMissingCodes) — 마스터에 없으면 통째로 거절. 저장·삭제·수량 수정 뒤 그 날짜들의 재고 원장을 다시 만든다(dcResync). */
		@RequestMapping(value="/shipout/dongwonPo.do")
		public String dongwonPo(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/dongwonPo";
		}
		/* 자동 매칭 자료 — {biz:{배송처→사업장코드}, item:{상품명→품목코드}, dwcd:{동원 상품코드→품목코드}, price:{품목코드→마지막 판매가}} */
		@RequestMapping(value="/shipout/dongwonPoMap.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dongwonPoMap(HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			Map<String,String> biz = new HashMap<String,String>(), item = new HashMap<String,String>(), dwcd = new HashMap<String,String>(), price = new HashMap<String,String>();
			if (session.getAttribute("s_comp_cd") != null) {
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd"));
				for (Map<String,Object> r : svc.selectDwPoMap(q)) {
					String k = poStr(r.get("kind"));
					if ("biz".equals(k)) biz.put(poStr(r.get("nm")), poStr(r.get("cd")));
					else if ("item".equals(k)) item.put(poStr(r.get("nm")), poStr(r.get("cd")));
					else if ("dwcd".equals(k)) dwcd.put(poStr(r.get("nm")), poStr(r.get("cd")));
					else if ("price".equals(k)) price.put(poStr(r.get("nm")), poStr(r.get("cd")));
				}
			}
			res.put("biz", biz); res.put("item", item); res.put("dwcd", dwcd); res.put("price", price);
			return res;
		}
		@RequestMapping(value="/shipout/dongwonPoList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dongwonPoList(@RequestParam(value="frDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", fr); q.put("toDt", to);
			res.put("data", svc.selectDwPoList(q));
			return res;
		}
		/* 저장 — {rows:[{dlvDt, ordNo, no(순번), reqNo(의뢰번호), bizCode(동원 배송처코드), bizNm(배송처), bizCd(우리 사업장코드), dwItemCd(동원 상품코드), itemNm, itemCd, spec, unit, qty, price, rcvAddr, rcvTel, status, createDttm, fileNm}]}
		   응답 = "줄 수" (+ "|STOCKFAIL:사유"). 토더(toderPoSave)와 같은 길 — 다른 점은 받는 곳·동원 상품코드·의뢰번호를 함께 싣는 것 */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/dongwonPoSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> dongwonPoSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String ip = request.getRemoteAddr();
				java.util.List<Map<String,Object>> in = (java.util.List<Map<String,Object>>) p.get("rows");
				java.util.List<egovframework.konet.user.model.ShipoutDTO> rows = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				if (in != null) for (Map<String,Object> m : in) {
					String dlv = poStr(m.get("dlvDt")).replace("-", "").replace("/", "").replace(".", "");
					String bizCd = poStr(m.get("bizCd")), itemCd = poStr(m.get("itemCd")), bizNm = poStr(m.get("bizNm")), itemNm = poStr(m.get("itemNm"));
					long q = Math.round(poNum(m.get("qty")));
					if (!dlv.matches("[0-9]{8}") || bizCd.isEmpty() || itemCd.isEmpty() || bizNm.isEmpty() || itemNm.isEmpty() || q <= 0) continue;
					egovframework.konet.user.model.ShipoutDTO d = new egovframework.konet.user.model.ShipoutDTO();
					d.setDlvDt(dlv); d.setShpoutDt(dlv);                       // 배송일자 = 납기일자 = 출고일자
					d.setDcCd("DONGWON"); d.setDcNm("동원홈푸드");
					d.setBizCd(dsCut(bizCd, 20)); d.setBizNm(dsCut(bizNm, 100));
					d.setItemCd(dsCut(itemCd, 30)); d.setItemNm(dsCut(itemNm, 200));
					String unit = poStr(m.get("unit")); d.setUnit(dsCut(unit, 20));
					d.setCurQty((int) q); d.setLabelQty((int) q);
					/* 판매가(부가세 별도) — 화면이 채운 값(지난 저장 → 계약단가 → 상품 판매가 → 사람이 고침). 비면 NULL = 매출 0(화면이 저장 전에 알린다) */
					if (!poStr(m.get("price")).isEmpty()) { double pr = poNum(m.get("price")); if (pr < 0) continue; d.setSalePrice(pr); }
					String ord = poStr(m.get("ordNo")); d.setOrdNo(dsCut(ord, 30));
					String lineNo = poStr(m.get("no")); d.setOrdItemNo(dsCut(lineNo, 20));   // 동원 순번 — (주문번호, 순번)이 줄의 열쇠
					String reqNo = poStr(m.get("reqNo")); if (!reqNo.isEmpty()) d.setJumunNo(dsCut(reqNo, 30));   // 의뢰번호
					d.setZone("DW"); d.setDlvGb("DW");
					d.setRcvItemCd(dsCut(poStr(m.get("dwItemCd")), 30));                      // 동원 상품코드 — 다음 업로드의 코드 매칭 자료
					d.setRcvNm(dsCut(bizNm, 100)); d.setRcvAddr(dsCut(poStr(m.get("rcvAddr")), 300)); d.setRcvTel(dsCut(poStr(m.get("rcvTel")), 40));   // 받는 곳(택배 처리용)
					String rmk = "동원홈푸드 발주";
					if (!poStr(m.get("bizCode")).isEmpty()) rmk += " · 배송처코드 " + poStr(m.get("bizCode"));
					if (!reqNo.isEmpty()) rmk += " · 의뢰 " + reqNo;
					if (!poStr(m.get("spec")).isEmpty()) rmk += " · 규격 " + poStr(m.get("spec"));
					if (!poStr(m.get("createDttm")).isEmpty()) rmk += " · 생성 " + poStr(m.get("createDttm"));
					if (!poStr(m.get("status")).isEmpty()) rmk += " · " + poStr(m.get("status"));
					d.setRemark(dsCut(rmk, 490));
					d.setSrcFile(dsCut(poStr(m.get("fileNm")), 250));
					rows.add(d); dates.add(dlv);
				}
				if (rows.isEmpty()) return ResponseEntity.status(400).body("저장할 줄이 없습니다(배송일자·사업장코드·품목코드·수량을 확인하세요).");
				java.util.LinkedHashSet<String> bc = new java.util.LinkedHashSet<String>(), ic = new java.util.LinkedHashSet<String>();
				for (egovframework.konet.user.model.ShipoutDTO r : rows) { bc.add(r.getBizCd()); ic.add(r.getItemCd()); }
				String miss = tdMissingCodes(bc, ic, compCd);   // 마스터에 없는 사업장·품목코드면 통째로 거절(토더와 같은 관문)
				if (miss != null) return ResponseEntity.status(400).body(miss);
				int n = svc.saveDwPo(rows, u, ip, compCd);
				String warn = dcResync(dates, u, ip);   // 그 날짜들의 출고 원장을 다시 만들어 재고에서 뺀다
				return ResponseEntity.ok(n + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" dongwonPoSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/dongwonPoDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> dongwonPoDelete(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				java.util.List<Map<String,Object>> keys = (java.util.List<Map<String,Object>>) p.get("keys");
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				if (keys != null) for (Map<String,Object> k : keys) { String d = poStr(k.get("dlvDt")).replace("-", ""); if (d.matches("[0-9]{8}")) dates.add(d); }
				int n = svc.deleteDwPo(keys, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));
				String warn = dcResync(dates, u, request.getRemoteAddr());   // 지운 날짜들의 재고도 다시 맞춘다
				return ResponseEntity.ok(n + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" dongwonPoDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 저장 뒤 코드 수정 {kind:'biz'|'item', nm, cd} — 토더(toderPoCode)와 같은 규칙. 응답 = "고친 줄 수" (+ "|STOCKFAIL:사유") */
		@RequestMapping(value="/shipout/dongwonPoCode.do", method = RequestMethod.POST)
		public ResponseEntity<String> dongwonPoCode(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String kind = poStr(p.get("kind")), nm = poStr(p.get("nm")), cd = poStr(p.get("cd"));
				if (!("biz".equals(kind) || "item".equals(kind)) || nm.isEmpty() || cd.isEmpty()) return ResponseEntity.status(400).body("고칠 이름과 새 코드를 확인하세요.");
				if (cd.length() > ("biz".equals(kind) ? 20 : 30)) return ResponseEntity.status(400).body("코드가 너무 깁니다.");
				java.util.LinkedHashSet<String> bc = new java.util.LinkedHashSet<String>(), ic = new java.util.LinkedHashSet<String>();
				if ("biz".equals(kind)) bc.add(cd); else ic.add(cd);
				String miss = tdMissingCodes(bc, ic, compCd);
				if (miss != null) return ResponseEntity.status(400).body(miss);
				Map<String,Object> r = svc.updateDwPoCode(kind, nm, cd, u, request.getRemoteAddr(), compCd);
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				Object ds = r.get("dates"); if (ds instanceof java.util.List) for (Object d : (java.util.List<?>) ds) { String s = poStr(d); if (s.matches("[0-9]{8}")) dates.add(s); }
				String warn = dcResync(dates, u, request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(r.get("n")) + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" dongwonPoCode ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 저장된 한 줄의 수량·판매가 고치기 {ordNo, lineNo, itemNm, qty, price} — 수량 0 = 전량 반품. 응답 = "1" (+ "|STOCKFAIL:사유") */
		@RequestMapping(value="/shipout/dongwonPoRow.do", method = RequestMethod.POST)
		public ResponseEntity<String> dongwonPoRow(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String itemNm = poStr(p.get("itemNm")), lineNo = poStr(p.get("lineNo")), ordNo = poStr(p.get("ordNo"));
				if (itemNm.isEmpty() || ordNo.isEmpty()) return ResponseEntity.status(400).body("고칠 줄을 찾을 수 없습니다.");
				double qd = poNum(p.get("qty"));
				if (qd < 0 || qd != Math.floor(qd) || qd > 1000000) return ResponseEntity.status(400).body("수량은 0 이상의 정수로 넣으세요(0 = 전량 반품).");
				Double price = null;
				if (!poStr(p.get("price")).isEmpty()) { price = poNum(p.get("price")); if (price < 0) return ResponseEntity.status(400).body("판매가는 0 이상으로 넣으세요."); }
				String dlv = svc.updateDwPoRow(ordNo, lineNo, itemNm, (int) qd, price, u, request.getRemoteAddr(), compCd);
				if (dlv == null) return ResponseEntity.status(404).body("저장된 줄을 찾을 수 없습니다(다른 곳에서 지웠거나 다시 올렸을 수 있습니다) — [조회]로 새로 읽으세요.");
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>(); if (dlv.matches("[0-9]{8}")) dates.add(dlv);
				String warn = dcResync(dates, u, request.getRemoteAddr());
				return ResponseEntity.ok("1" + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" dongwonPoRow ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* ================= 대상 발주 등록 (2026-10-02 사용자 「토더처럼 대상이라는 곳에서 이메일로 엑셀을 캡쳐해서 옵니다 … 매출관리에 대상발주등록 추가 … 매출은 토더처럼 발생하게」) =================
		   대상(대상주식회사)의 배송요청 표(받는 사람·주소·전화·수량·제품코드·제품명)를 화면에서 붙여넣거나 쳐서 TBL_SHIPOUT_MST 에 넣는다.
		   · 토더와 같은 종류(PROD_KIND='TD')에 출고장만 DAESANG — 매출·재고·마감·채권 조회를 안 고치고 토더와 똑같이 선다(매퍼 selectDsPoList 머리말).
		   · 금액·발주일자가 없다 → 화면이 상품코드 판매가를 채우고 사람이 발주일자(납품일자)·품목코드·단가를 넣는다. 받는 사람은 배송 정보로만(RCV_* 칸).
		   · 사업장 = 화면에서 고른 대상 사업장 하나. 매출 거래처 = DC_CD 가 DAESANG 인 거래처(대상주식회사). ⛔DDL docs/sql/20261002_daesang_po.sql 먼저.
		   · 응답은 모두 JSON(Map) — 문자열(text/plain) 응답은 변환기가 없어 저장 뒤에 500 이 난다. */
		@RequestMapping(value="/shipout/daesangPo.do")
		public String daesangPo(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/daesangPo";
		}
		private static String dsCut(String s, int n) { return s.length() > n ? s.substring(0, n) : s; }
		private static String dsErr(Exception e, String what) {
			String m = e.getMessage() == null ? "" : e.getMessage();
			if (m.contains("RCV_")) return what + " — DB 에 배송 정보 칸이 없습니다. docs/sql/20261002_daesang_po.sql 을 먼저 실행해 주세요.";
			if (m.contains("DS_ROUND") || m.contains("TBL_DS_PRICE")) return what + " — DB 에 차수 칸·대상 단가표가 없습니다. docs/sql/20261027_daesang_price.sql 을 먼저 실행해 주세요.";
			return what + (m.trim().isEmpty() ? "" : " : " + (m.length() > 200 ? m.substring(0, 200) : m));
		}
		@RequestMapping(value="/shipout/daesangPoMap.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoMap(HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); Map<String,String> item = new HashMap<String,String>();
			try {
				if (session.getAttribute("s_comp_cd") != null) {
					Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd"));
					for (Map<String,Object> r : svc.selectDsPoMap(q)) item.put(poStr(r.get("nm")), poStr(r.get("cd")));
				}
			} catch (Exception e) { log.error(" daesangPoMap ERROR : " + e.getMessage()); }
			res.put("item", item);
			/* ★대상 단가표·차수 목록 (2026-10-27) — 따로 잡는다 : DDL 전이라 표가 없어도 자동 매칭(item)은 그대로 준다. 실패하면 priceErr 로 알린다 */
			try {
				if (session.getAttribute("s_comp_cd") != null) {
					String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
					res.put("price", svc.selectDsPriceList(compCd));
					res.put("rounds", svc.selectDsRounds(compCd));
				}
			} catch (Exception e) { log.error(" daesangPoMap price ERROR : " + e.getMessage()); res.put("priceErr", dsErr(e, "대상 단가표를 읽지 못했습니다")); }
			return res;
		}
		@RequestMapping(value="/shipout/daesangPoList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoList(@RequestParam(value="frDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", fr); q.put("toDt", to);
				res.put("data", svc.selectDsPoList(q));
			} catch (Exception e) { log.error(" daesangPoList ERROR : " + e.getMessage()); res.put("data", new java.util.ArrayList<Object>()); res.put("error", dsErr(e, "조회하지 못했습니다")); }
			return res;
		}
		/* 저장 — {bizCd, bizNm, fileNm, force:'Y'|'', rows:[{dlvDt, rcvNm, rcvAddr, rcvTel, rcvTel2, qty, rcvItemCd, itemNm, itemCd, price, fee}]}
		   응답 = {cnt, warn?} · 거절 {error} · 같은 줄이 이미 있으면 {dup:n}(화면이 물은 뒤 force='Y' 로 다시 보낸다) */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/daesangPoSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String ip = request.getRemoteAddr();
				String bizCd = poStr(p.get("bizCd")), bizNm = poStr(p.get("bizNm")), fileNm = poStr(p.get("fileNm"));
				boolean force = "Y".equals(poStr(p.get("force")));
				if (bizCd.isEmpty() || bizNm.isEmpty()) { res.put("error", "사업장(대상)을 고르세요."); return res; }
				java.util.List<Map<String,Object>> in = (java.util.List<Map<String,Object>>) p.get("rows");
				String ordNo = "DS" + new java.text.SimpleDateFormat("yyMMddHHmmss").format(new java.util.Date());   // 발주번호가 없다 — 저장 묶음 번호
				java.util.List<egovframework.konet.user.model.ShipoutDTO> rows = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>(), ic = new java.util.LinkedHashSet<String>(), bc = new java.util.LinkedHashSet<String>();
				int line = 0, bad = 0;
				if (in != null) for (Map<String,Object> m : in) {
					String dlv = poStr(m.get("dlvDt")).replace("-", "").replace("/", "").replace(".", "");
					String itemCd = poStr(m.get("itemCd")), itemNm = poStr(m.get("itemNm"));
					double qd = poNum(m.get("qty"));
					Double price = null;
					if (!poStr(m.get("price")).isEmpty()) price = poNum(m.get("price"));
					if (!dlv.matches("[0-9]{8}") || itemCd.isEmpty() || itemNm.isEmpty() || qd < 1 || qd != Math.floor(qd) || qd > 100000000 || (price != null && price < 0)) { bad++; continue; }
					egovframework.konet.user.model.ShipoutDTO d = new egovframework.konet.user.model.ShipoutDTO();
					d.setDlvDt(dlv); d.setShpoutDt(dlv);                       // 발주일자(납품일자) = 출고일자
					d.setBizCd(dsCut(bizCd, 20)); d.setBizNm(dsCut(bizNm, 100));
					d.setItemCd(dsCut(itemCd, 30)); d.setItemNm(dsCut(itemNm, 200));
					d.setUnit("EA");
					d.setCurQty((int) qd); d.setLabelQty((int) qd);
					d.setSalePrice(price);
					d.setOrdNo(ordNo); d.setOrdItemNo(String.valueOf(++line));
					d.setZone("DS"); d.setDlvGb("DS");
					d.setRemark("대상 발주");
					d.setSrcFile(dsCut(fileNm, 250));
					d.setRcvNm(dsCut(poStr(m.get("rcvNm")), 100)); d.setRcvAddr(dsCut(poStr(m.get("rcvAddr")), 300));
					d.setRcvTel(dsCut(poStr(m.get("rcvTel")), 40)); d.setRcvTel2(dsCut(poStr(m.get("rcvTel2")), 40));
					d.setRcvItemCd(dsCut(poStr(m.get("rcvItemCd")), 30));
					d.setDsRound(dsCut(poStr(m.get("dsRound")), 20));   // 차수 「10월 1차」 (2026-10-27)
					/* DC·서비스·영세·거래구분·비고 (2026-10-27 판매등록 그리드와 같게) — 빈 값은 NULL/기본 */
					String dcS = poStr(m.get("dsDcAmt")); if (!dcS.isEmpty()) { double dcv = poNum(dcS); if (dcv < 0) { bad++; continue; } d.setDsDcAmt(Double.valueOf(dcv)); }
					String svS = poStr(m.get("dsSvcQty")); if (!svS.isEmpty()) { double svv = poNum(svS); if (svv < 0 || svv != Math.floor(svv)) { bad++; continue; } d.setDsSvcQty(Integer.valueOf((int) svv)); }
					d.setDsZeroYn("Y".equals(poStr(m.get("dsZeroYn"))) ? "Y" : "N"); d.setDsTrxGb("반품".equals(poStr(m.get("dsTrxGb"))) ? "반품" : "판매"); d.setDsMemo(dsCut(poStr(m.get("dsMemo")), 200));
					String vtS = poStr(m.get("dsVatAmt")); if (!vtS.isEmpty()) { double vtv = poNum(vtS); if (vtv < 0) { bad++; continue; } d.setDsVatAmt(Double.valueOf(vtv)); }   /* 손 부가세 (2026-10-27) */
					/* 택배비(운임) — 빈 칸이면 저장하지 않는다(NULL). 엑셀의 운임 칸으로 나가는 값이고 매출·재고와는 무관하다 */
					String fs = poStr(m.get("fee"));
					if (!fs.isEmpty()) { double fd = poNum(fs); if (fd < 0 || fd > 100000000) { bad++; continue; } d.setRcvFee(Integer.valueOf((int) Math.round(fd))); }
					rows.add(d); dates.add(dlv); ic.add(d.getItemCd());
				}
				if (bad > 0) { res.put("error", "발주일자·품목코드·제품명·수량(1 이상의 정수)·단가를 확인하세요 — 잘못된 줄 " + bad + "개. 저장하지 않았습니다."); return res; }
				if (rows.isEmpty()) { res.put("error", "저장할 줄이 없습니다."); return res; }
				bc.add(dsCut(bizCd, 20));
				String miss = tdMissingCodes(bc, ic, compCd);   // 마스터에 없는 사업장·품목코드면 통째로 거절(토더와 같은 관문)
				if (miss != null) { res.put("error", miss); return res; }
				if (!force) { int dup = svc.countDsPoDup(rows, compCd); if (dup > 0) { res.put("dup", Integer.valueOf(dup)); return res; } }
				int n = svc.saveDsPo(rows, u, ip, compCd);
				svc.syncDsFeeRows(dates, u, ip, compCd);   // 택배비(로젠) 줄 (2026-10-27) — 매출에만, 재고 원장은 뺀다
				String warn = dcResync(dates, u, ip);   // 그 날짜들의 출고 원장을 다시 만들어 재고에서 뺀다
				res.put("cnt", Integer.valueOf(n)); if (warn != null) res.put("warn", warn);
			} catch (Exception e) { log.error(" daesangPoSave ERROR : " + e.getMessage()); res.put("error", dsErr(e, "저장하지 못했습니다")); }
			return res;
		}
		/* 저장 취소(삭제) — {seqs:[SEQ…]} · 출고 자료에서 빠지고 그 날짜들의 재고를 다시 맞춘다 */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/daesangPoDelete.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoDelete(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				java.util.List<Long> ids = new java.util.ArrayList<Long>();
				Object so = p.get("seqs");
				if (so instanceof java.util.List) for (Object o : (java.util.List<Object>) so) { try { ids.add(Long.valueOf(poStr(o))); } catch (NumberFormatException ne) { /* 숫자가 아닌 것은 버린다 */ } }
				if (ids.isEmpty()) { res.put("error", "삭제할 줄을 고르세요."); return res; }
				java.util.List<String> ds = svc.deleteDsPo(ids, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				for (String d : ds) if (d != null && d.matches("[0-9]{8}")) dates.add(d);
				svc.syncDsFeeRows(dates, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));   // 택배비(로젠) 줄 다시 (2026-10-27)
				String warn = dcResync(dates, u, request.getRemoteAddr());
				res.put("cnt", Integer.valueOf(ds.size())); if (warn != null) res.put("warn", warn);
			} catch (Exception e) { log.error(" daesangPoDelete ERROR : " + e.getMessage()); res.put("error", dsErr(e, "삭제하지 못했습니다")); }
			return res;
		}
		/* 저장된 한 줄의 배송 정보·제품명 고치기 — {seq, rcvNm, rcvAddr, rcvTel, rcvTel2, rcvItemCd, itemNm} (바꾸지 않는 칸도 지금 값을 그대로 보낸다).
		   그 줄만 바뀐다. 매출·재고와 무관한 글자 칸이라 재고를 다시 맞추지 않는다. 제품명은 비울 수 없다(자동 매칭의 이름이다) */
		@RequestMapping(value="/shipout/daesangPoInfo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoInfo(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				long seq; try { seq = Long.parseLong(poStr(p.get("seq"))); } catch (NumberFormatException ne) { res.put("error", "고칠 줄을 찾을 수 없습니다."); return res; }
				if (poStr(p.get("itemNm")).isEmpty()) { res.put("error", "제품명은 비울 수 없습니다."); return res; }
				Map<String,Object> v = new HashMap<String,Object>();
				v.put("rcvNm", dsCut(poStr(p.get("rcvNm")), 100)); v.put("rcvAddr", dsCut(poStr(p.get("rcvAddr")), 300));
				v.put("rcvTel", dsCut(poStr(p.get("rcvTel")), 40)); v.put("rcvTel2", dsCut(poStr(p.get("rcvTel2")), 40));
				v.put("rcvItemCd", dsCut(poStr(p.get("rcvItemCd")), 30)); v.put("itemNm", dsCut(poStr(p.get("itemNm")), 200));
				v.put("dsRound", dsCut(poStr(p.get("dsRound")), 20));   // 차수 (2026-10-27)
				v.put("dsMemo", dsCut(poStr(p.get("dsMemo")), 200)); v.put("dsDcAmt", poStr(p.get("dsDcAmt"))); v.put("dsZeroYn", poStr(p.get("dsZeroYn"))); v.put("dsVatAmt", poStr(p.get("dsVatAmt")));   // DC·영세·비고·부가세 (2026-10-27)
				int n = svc.updateDsPoInfo(seq, v, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));
				if (n == 0) { res.put("error", "저장된 줄을 찾을 수 없습니다(다른 곳에서 지웠거나 고쳤을 수 있습니다) — [조회]로 새로 읽으세요."); return res; }
				res.put("cnt", Integer.valueOf(n));
			} catch (Exception e) { log.error(" daesangPoInfo ERROR : " + e.getMessage()); res.put("error", dsErr(e, "고치지 못했습니다")); }
			return res;
		}
		/* ★이력 조회 (2026-10-27 「이력조회 및 복구기능」) — frDt·toDt(발주일자) → 고쳐서 닫힌 줄(N)·삭제한 줄(D) */
		@RequestMapping(value="/shipout/daesangPoHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoHist(@RequestParam(value="frDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", fr); q.put("toDt", to);
				res.put("data", svc.selectDsPoHist(q));
			} catch (Exception e) { log.error(" daesangPoHist ERROR : " + e.getMessage()); res.put("data", new java.util.ArrayList<Object>()); res.put("error", dsErr(e, "이력을 읽지 못했습니다")); }
			return res;
		}
		/* 복구 — {seq}. 수정 전 줄이면 지금 살아 있는 짝을 닫고 되살린다. 그 날짜들의 재고 원장을 다시 만든다 */
		@RequestMapping(value="/shipout/daesangPoRestore.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoRestore(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				long seq; try { seq = Long.parseLong(poStr(p.get("seq"))); } catch (NumberFormatException ne) { res.put("error", "복구할 줄을 찾을 수 없습니다."); return res; }
				java.util.List<String> ds = svc.restoreDsPo(seq, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));
				if (ds == null) { res.put("error", "복구할 줄을 찾을 수 없습니다(이미 복구됐거나 다른 곳에서 바뀌었을 수 있습니다) — 이력을 다시 읽으세요."); return res; }
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				for (String d : ds) if (d != null && d.matches("[0-9]{8}")) dates.add(d);
				svc.syncDsFeeRows(dates, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));   // 택배비(로젠) 줄 다시 (2026-10-27)
				String warn = dcResync(dates, u, request.getRemoteAddr());
				res.put("cnt", Integer.valueOf(1)); if (warn != null) res.put("warn", warn);
			} catch (Exception e) { log.error(" daesangPoRestore ERROR : " + e.getMessage()); res.put("error", dsErr(e, "복구하지 못했습니다")); }
			return res;
		}
		/* 택배비(로젠) 줄 다시 만들기 — {frDt, toDt} 기간의 날짜마다 syncDsFeeRows + 재고 원장 (2026-10-27). 화면 [🚚 택배비 다시 계산] 끝에 부른다 — 아무 줄도 안 바뀐 날(옛 저장분)에도 줄이 생기게 */
		@RequestMapping(value="/shipout/daesangFeeSync.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangFeeSync(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", compCd); q.put("frDt", poStr(p.get("frDt"))); q.put("toDt", poStr(p.get("toDt")));
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				for (Map<String,Object> r : svc.selectDsPoList(q)) { String d = poStr(r.get("dlvDt")); if (d.matches("[0-9]{8}")) dates.add(d); }
				int made = svc.syncDsFeeRows(dates, u, request.getRemoteAddr(), compCd);
				String warn = dcResync(dates, u, request.getRemoteAddr());
				res.put("cnt", Integer.valueOf(made)); res.put("days", Integer.valueOf(dates.size())); if (warn != null) res.put("warn", warn);
			} catch (Exception e) { log.error(" daesangFeeSync ERROR : " + e.getMessage()); res.put("error", dsErr(e, "택배비 줄을 만들지 못했습니다")); }
			return res;
		}
		/* ★대상 단가표 저장 (2026-10-27) — {rows:[{prodCd, baseQty, basePrice, underPrice, remark, sortOrd, useYn}]} · 품목코드는 마스터(상품코드·매칭코드)에 있어야 한다 */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/daesangPriceSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPriceSave(@RequestBody Map<String,Object> p, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				Object ro = p.get("rows");
				if (!(ro instanceof java.util.List) || ((java.util.List<?>) ro).isEmpty()) { res.put("error", "저장할 줄이 없습니다."); return res; }
				java.util.List<Map<String,Object>> rows = (java.util.List<Map<String,Object>>) ro;
				java.util.LinkedHashSet<String> ic = new java.util.LinkedHashSet<String>();
				for (Map<String,Object> r : rows) {
					String cd = poStr(r.get("prodCd"));
					if (cd.isEmpty()) continue;
					if (poNum(r.get("basePrice")) <= 0) { res.put("error", "품목 " + cd + " 의 기본(이상) 단가를 넣으세요."); return res; }
					ic.add(cd);
				}
				if (ic.isEmpty()) { res.put("error", "품목코드를 넣으세요."); return res; }
				String miss = tdMissingCodes(new java.util.LinkedHashSet<String>(), ic, compCd);
				if (miss != null) { res.put("error", miss); return res; }
				res.put("cnt", Integer.valueOf(svc.saveDsPrice(rows, u, compCd)));
				res.put("price", svc.selectDsPriceList(compCd));
			} catch (Exception e) { log.error(" daesangPriceSave ERROR : " + e.getMessage()); res.put("error", dsErr(e, "단가표를 저장하지 못했습니다")); }
			return res;
		}
		@RequestMapping(value="/shipout/daesangPriceDel.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPriceDel(@RequestBody Map<String,Object> p, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String compCd = String.valueOf(session.getAttribute("s_comp_cd")), cd = poStr(p.get("prodCd"));
				if (cd.isEmpty()) { res.put("error", "지울 품목코드가 없습니다."); return res; }
				res.put("cnt", Integer.valueOf(svc.deleteDsPrice(cd, compCd)));
				res.put("price", svc.selectDsPriceList(compCd));
			} catch (Exception e) { log.error(" daesangPriceDel ERROR : " + e.getMessage()); res.put("error", dsErr(e, "단가표에서 지우지 못했습니다")); }
			return res;
		}
		/* 저장된 한 줄의 택배비 고치기 — {seq, fee}(빈 값 = 지움). 그 줄만 바뀐다. 매출·재고와 무관해 재고를 다시 맞추지 않는다 */
		@RequestMapping(value="/shipout/daesangPoFee.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoFee(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				long seq; try { seq = Long.parseLong(poStr(p.get("seq"))); } catch (NumberFormatException ne) { res.put("error", "고칠 줄을 찾을 수 없습니다."); return res; }
				Integer fee = null;
				String fs = poStr(p.get("fee"));
				if (!fs.isEmpty()) { double fd = poNum(fs); if (fd < 0 || fd > 100000000) { res.put("error", "택배비는 0 이상으로 넣으세요."); return res; } fee = Integer.valueOf((int) Math.round(fd)); }
				int n = svc.updateDsPoFee(seq, fee, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));
				if (n == 0) { res.put("error", "저장된 줄을 찾을 수 없습니다(다른 곳에서 지웠거나 고쳤을 수 있습니다) — [조회]로 새로 읽으세요."); return res; }
				res.put("cnt", Integer.valueOf(n));
			} catch (Exception e) { log.error(" daesangPoFee ERROR : " + e.getMessage()); res.put("error", dsErr(e, "택배비를 저장하지 못했습니다")); }
			return res;
		}
		/* 저장된 한 줄 고치기 — {seq, dlvDt, itemCd, qty, price} (바꾸지 않는 칸도 지금 값을 그대로 보낸다). 새 품목코드도 마스터에 있어야 한다 */
		@RequestMapping(value="/shipout/daesangPoRow.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> daesangPoRow(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				long seq; try { seq = Long.parseLong(poStr(p.get("seq"))); } catch (NumberFormatException ne) { res.put("error", "고칠 줄을 찾을 수 없습니다."); return res; }
				String dlv = poStr(p.get("dlvDt")).replace("-", "").replace("/", "").replace(".", ""), itemCd = poStr(p.get("itemCd"));
				double qd = poNum(p.get("qty"));
				if (!dlv.matches("[0-9]{8}")) { res.put("error", "발주일자를 확인하세요."); return res; }
				if (itemCd.isEmpty() || itemCd.length() > 30) { res.put("error", "품목코드를 확인하세요."); return res; }
				if (qd < 1 || qd != Math.floor(qd) || qd > 100000000) { res.put("error", "수량은 1 이상의 정수로 넣으세요(취소는 [선택 삭제])."); return res; }
				Double price = null;
				if (!poStr(p.get("price")).isEmpty()) { price = poNum(p.get("price")); if (price < 0) { res.put("error", "단가는 0 이상으로 넣으세요."); return res; } }
				java.util.LinkedHashSet<String> ic = new java.util.LinkedHashSet<String>(); ic.add(itemCd);
				String miss = tdMissingCodes(new java.util.LinkedHashSet<String>(), ic, compCd);
				if (miss != null) { res.put("error", miss); return res; }
				Integer svcQ = null; String svS = poStr(p.get("dsSvcQty")); if (!svS.isEmpty()) { double svv = poNum(svS); if (svv < 0 || svv != Math.floor(svv)) { res.put("error", "서비스 수량은 0 이상의 정수로 넣으세요."); return res; } svcQ = Integer.valueOf((int) svv); }
				String trxG = poStr(p.get("dsTrxGb")); if (trxG.isEmpty()) trxG = null;   /* 서비스·거래구분 (2026-10-27) — 안 보내면 옛 값 */
				java.util.List<String> ds = svc.updateDsPoRow(seq, dlv, itemCd, (int) qd, price, svcQ, trxG, u, request.getRemoteAddr(), compCd);
				if (ds == null) { res.put("error", "저장된 줄을 찾을 수 없습니다(다른 곳에서 지웠거나 고쳤을 수 있습니다) — [조회]로 새로 읽으세요."); return res; }
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				for (String d : ds) if (d != null && d.matches("[0-9]{8}")) dates.add(d);
				svc.syncDsFeeRows(dates, u, request.getRemoteAddr(), compCd);   // 택배비(로젠) 줄 다시 (2026-10-27)
				String warn = dcResync(dates, u, request.getRemoteAddr());
				res.put("cnt", Integer.valueOf(ds.isEmpty() ? 0 : 1)); if (warn != null) res.put("warn", warn);
			} catch (Exception e) { log.error(" daesangPoRow ERROR : " + e.getMessage()); res.put("error", dsErr(e, "고치지 못했습니다")); }
			return res;
		}
		/* 마스터에 없는 코드 → 거절 문구(없으면 null). 빈 집합은 조회에서 뺀다(foreach 는 빈 목록을 못 받는다) */
		private String tdMissingCodes(java.util.Set<String> bizCds, java.util.Set<String> itemCds, String compCd) throws Exception {
			java.util.Set<String> hb = new java.util.HashSet<String>(), hi = new java.util.HashSet<String>();
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", compCd);
			q.put("bizCds", new java.util.ArrayList<String>(bizCds.isEmpty() ? java.util.Collections.singleton("") : bizCds));   // 빈 칸 하나 = 걸릴 것 없는 자리 채움
			q.put("itemCds", new java.util.ArrayList<String>(itemCds.isEmpty() ? java.util.Collections.singleton("") : itemCds));
			for (Map<String,Object> r : svc.selectTdCodeExist(q)) { if ("biz".equals(poStr(r.get("kind")))) hb.add(poStr(r.get("cd"))); else hi.add(poStr(r.get("cd"))); }
			java.util.List<String> mb = new java.util.ArrayList<String>(), mi = new java.util.ArrayList<String>();
			for (String c : bizCds) if (!hb.contains(c)) mb.add(c);
			for (String c : itemCds) if (!hi.contains(c)) mi.add(c);
			if (mb.isEmpty() && mi.isEmpty()) return null;
			StringBuilder sb = new StringBuilder("마스터에 없는 코드가 있어 저장하지 않았습니다.");
			if (!mb.isEmpty()) sb.append(" 사업장코드 : ").append(String.join(", ", mb.subList(0, Math.min(10, mb.size())))).append(mb.size() > 10 ? " 외 " + (mb.size() - 10) + "개" : "").append(" (거래처관리(사업장)에 먼저 등록).");
			if (!mi.isEmpty()) sb.append(" 품목코드 : ").append(String.join(", ", mi.subList(0, Math.min(10, mi.size())))).append(mi.size() > 10 ? " 외 " + (mi.size() - 10) + "개" : "").append(" (상품코드등록 또는 매칭코드에 먼저 등록).");
			return sb.toString();
		}
		@RequestMapping(value="/shipout/dcPo.do")
		public String dcPo(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/dcPo";
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/dcPoParse.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dcPoParse(@RequestBody Map<String,Object> p, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			java.util.List<Map<String,Object>> rows = new java.util.ArrayList<Map<String,Object>>();
			java.util.List<String> errs = new java.util.ArrayList<String>();
			if (session.getAttribute("s_comp_cd") == null) { errs.add("로그인이 필요합니다."); res.put("rows", rows); res.put("errors", errs); return res; }
			java.util.List<Map<String,Object>> files = (java.util.List<Map<String,Object>>) p.get("files");
			if (files != null) for (Map<String,Object> fl : files) {
				String nm = poStr(fl.get("name"));
				try {
					String b64 = poStr(fl.get("b64")); int cm = b64.indexOf(','); if (b64.startsWith("data:") && cm > 0) b64 = b64.substring(cm + 1);
					byte[] b = Base64.getDecoder().decode(b64);
					if (b.length > 15 * 1024 * 1024) { errs.add(nm + " : 15MB 가 넘습니다."); continue; }
					java.util.List<Map<String,Object>> got = (b.length > 4 && b[0] == '%' && b[1] == 'P' && b[2] == 'D' && b[3] == 'F')
					        ? dcParsePdf(b, nm) : dcParseXlsx(b, nm);
					if (got.isEmpty()) errs.add(nm + " : 품목 줄을 찾지 못했습니다(입고예약서 PDF 또는 발주서 엑셀인지 확인).");
					rows.addAll(got);
				} catch (Exception e) {
					log.error(" dcPoParse " + nm + " : " + e.getMessage());
					errs.add(nm + " : 읽지 못했습니다 — " + e.getClass().getSimpleName() + (e.getMessage() == null ? "" : " " + e.getMessage()));
				}
			}
			res.put("rows", rows); res.put("errors", errs);
			return res;
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/dcPoSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> dcPoSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String ip = request.getRemoteAddr();
				java.util.List<Map<String,Object>> in = (java.util.List<Map<String,Object>>) p.get("rows");
				java.util.List<egovframework.konet.user.model.ShipoutDTO> rows = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				if (in != null) for (Map<String,Object> m : in) {
					String dlv = poStr(m.get("dlvDt")).replace("-", "").replace("/", "");
					String cd = poStr(m.get("itemCd"));
					long q = Math.round(poNum(m.get("qty")));
					if (!dlv.matches("\\d{8}") || cd.isEmpty() || q == 0) continue;
					String dcCd = poStr(m.get("dcCd")).toUpperCase(); if (dcCd.isEmpty()) dcCd = "E500";
					egovframework.konet.user.model.ShipoutDTO d = new egovframework.konet.user.model.ShipoutDTO();
					d.setDlvDt(dlv);
					String sh = poStr(m.get("shpoutDt")).replace("-", "").replace("/", ""); d.setShpoutDt(sh.matches("\\d{8}") ? sh : dlv);
					d.setDcCd(dcCd); d.setDcNm(dcNmOf(dcCd, poStr(m.get("place"))));
					d.setItemCd(cd); d.setItemNm(poStr(m.get("itemNm")));
					d.setUnit(poStr(m.get("unit"))); d.setCurQty((int) q); d.setLabelQty((int) q);
					d.setOrdNo(poStr(m.get("ordNo")));
					d.setZone("DC"); d.setDlvGb("DC"); d.setBizNm("DC 입고(" + d.getDcNm() + ")");
					String rsv = poStr(m.get("rsvNo")), ordDt = poStr(m.get("ordDt"));
					String rmk = (rsv.isEmpty() ? "" : "입고예약서 " + rsv) + (ordDt.isEmpty() ? "" : (rsv.isEmpty() ? "" : " · ") + "발주일 " + ordDt);
					if (!poStr(m.get("price")).isEmpty()) rmk += (rmk.isEmpty() ? "" : " · ") + "단가 " + poStr(m.get("price"));
					d.setRemark(rmk.length() > 190 ? rmk.substring(0, 190) : rmk);
					String src = poStr(m.get("fileNm")); d.setSrcFile(src.length() > 190 ? src.substring(0, 190) : src);
					rows.add(d); dates.add(dlv);
				}
				if (rows.isEmpty()) return ResponseEntity.status(400).body("저장할 줄이 없습니다(납기일자·품목코드·수량을 확인하세요).");
				int n = svc.saveDcPo(rows, u, ip, compCd);
				String warn = dcResync(dates, u, ip);
				return ResponseEntity.ok(n + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" dcPoSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/shipout/dcPoList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dcPoList(@RequestParam(value="dlvDtFrom", required=false) String fr, @RequestParam(value="dlvDtTo", required=false) String to,
		                                   HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>();
			q.put("compCd", session.getAttribute("s_comp_cd")); q.put("dlvDtFrom", fr); q.put("dlvDtTo", to);
			res.put("data", svc.selectDcPoList(q));
			return res;
		}
		/* DC 발주 삭제·대체 이력 (2026-10-07 「삭제이력 보여줘요 — 버튼 실행으로」) — 이 화면에서 지운 줄('D')과 다시 올려 대체된 옛 줄('N') */
		@RequestMapping(value="/shipout/dcPoDelList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dcPoDelList(@RequestParam(value="dlvDtFrom", required=false) String fr, @RequestParam(value="dlvDtTo", required=false) String to,
		                                      HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> q = new HashMap<String,Object>();
			q.put("compCd", session.getAttribute("s_comp_cd")); q.put("dlvDtFrom", fr); q.put("dlvDtTo", to);
			res.put("data", svc.selectDcPoDelList(q));
			return res;
		}
		/* DC 발주 복구 (2026-10-07 「복구기능 해줘」) — {seqs:[…]} → 살리고, 그 납기일자 재고 원장을 다시 맞춘다(저장·삭제와 같은 dcResync) */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/dcPoRestore.do", method = RequestMethod.POST)
		public ResponseEntity<String> dcPoRestore(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				java.util.List<Long> seqs = new java.util.ArrayList<Long>();
				Object in = p.get("seqs");
				if (in instanceof java.util.List) for (Object o : (java.util.List<Object>) in) {
					try { long v = Long.parseLong(String.valueOf(o).trim()); if (v > 0 && !seqs.contains(v)) seqs.add(v); } catch (NumberFormatException ignore) {}
				}
				if (seqs.isEmpty()) return ResponseEntity.status(400).body("복구할 줄을 골라 주세요.");
				if (seqs.size() > 500) return ResponseEntity.status(400).body("한 번에 500줄까지 복구할 수 있습니다.");
				Map<String,Object> r = svc.restoreDcPo(seqs, u, request.getRemoteAddr(), compCd);
				String warn = dcResync((java.util.Set<String>) r.get("dates"), u, request.getRemoteAddr());
				return ResponseEntity.ok(r.get("n") + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (IllegalArgumentException e) { return ResponseEntity.status(400).body(e.getMessage());
			} catch (Exception e) { log.error(" dcPoRestore ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/dcPoDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> dcPoDelete(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				java.util.List<Map<String,Object>> keys = (java.util.List<Map<String,Object>>) p.get("keys");
				int n = svc.deleteDcPo(keys, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));
				java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
				if (keys != null) for (Map<String,Object> k : keys) { String d = poStr(k.get("dlvDt")).replace("-", ""); if (d.matches("\\d{8}")) dates.add(d); }
				String warn = dcResync(dates, u, request.getRemoteAddr());
				return ResponseEntity.ok(n + (warn == null ? "" : "|STOCKFAIL:" + warn));
			} catch (Exception e) { log.error(" dcPoDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 재고 원장 재동기화 — 발주현황표 저장과 같은 길(납기일자별 syncShipoutLedgerDate → 전체 현재고). 실패는 조용히 넘기지 않고 사유를 돌려준다 */
		private String dcResync(java.util.Set<String> dates, String u, String ip) {
			try {
				for (String d : dates) svc.syncShipoutLedgerDate(d, u, ip);
				if (!dates.isEmpty()) svc.recalcStockMstAll(u, ip);
				return null;
			} catch (Exception se) {
				log.error(" DC 발주 재고연동 WARN : " + se.getMessage());
				return (se.getMessage() == null || se.getMessage().trim().isEmpty()) ? se.getClass().getSimpleName() : se.getMessage().trim();
			}
		}
		/* 납품장소·코드 → 출고장 코드. 매퍼 dcKeyOf 와 같은 지역명 규칙. 못 찾으면 평택(E500) */
		private static String dcCdOf(String place) {
			String s = place == null ? "" : place;
			if (s.contains("용인")) return "E100"; if (s.contains("왜관")) return "E200"; if (s.contains("김해")) return "E300";
			if (s.contains("광주")) return "E400"; if (s.contains("평택")) return "E500"; if (s.contains("제주")) return "E600";
			if (s.contains("오산")) return "E700";
			return "E500";
		}
		private static String dcNmOf(String dcCd, String place) {
			String[][] t = { {"E100","용인"},{"E200","왜관"},{"E300","김해"},{"E400","광주"},{"E500","평택"},{"E600","제주"},{"E700","오산"} };
			for (String[] r : t) if (r[0].equals(dcCd)) return r[1] + "물류센터";
			return place == null || place.isEmpty() ? "평택물류센터" : place;
		}
		private static String dcDt8(String s) {
			String d = s == null ? "" : s.replaceAll("[^0-9]", "");
			return d.length() >= 8 ? d.substring(0, 8) : "";
		}
		private static double dcNum(String s) {
			try { String t = (s == null ? "" : s).replace(",", "").trim(); return t.isEmpty() ? 0 : Double.parseDouble(t); } catch (Exception e) { return 0; }
		}
		private static Map<String,Object> dcRow(String src, String fileNm) {
			Map<String,Object> m = new java.util.LinkedHashMap<String,Object>();
			m.put("src", src); m.put("fileNm", fileNm);
			return m;
		}

		/* 발주서 엑셀(ZMMA_XI_13_PO_QUERY) — 칸 번호는 머리글(품목코드·품명 줄 / 규격·단위 줄)로 찾는다. 품목은 두 줄이 한 벌.
		   윗줄 = No·품목코드·품명·금액·납기일자·납품장소 / 아랫줄 = 규격·단위·수량·단가·부가세·적요. 발주일자·납기일자(머리)는 위쪽 표에서.
		   한 시트에 발주서가 여러 장 이어 붙어 있어도 머리글을 다시 만나면 칸을 새로 잡는다. */
		private static java.util.List<Map<String,Object>> dcParseXlsx(byte[] b, String fileNm) throws Exception {
			java.util.List<Map<String,Object>> out = new java.util.ArrayList<Map<String,Object>>();
			org.apache.poi.ss.usermodel.Workbook wb = org.apache.poi.ss.usermodel.WorkbookFactory.create(new java.io.ByteArrayInputStream(b));
			try {
				org.apache.poi.ss.usermodel.DataFormatter df = new org.apache.poi.ss.usermodel.DataFormatter();
				for (int si = 0; si < wb.getNumberOfSheets(); si++) {
					org.apache.poi.ss.usermodel.Sheet sh = wb.getSheetAt(si);
					String ordDt = "", headDlv = "";
					int cCode = -1, cName = -1, cAmt = -1, cDlv = -1, cPlace = -1, cSpec = -1, cUnit = -1, cQty = -1, cPrice = -1, cRmk = -1;
					for (int r = 0; r <= sh.getLastRowNum(); r++) {
						org.apache.poi.ss.usermodel.Row row = sh.getRow(r); if (row == null) continue;
						java.util.TreeMap<Integer,String> cells = new java.util.TreeMap<Integer,String>();
						for (int c = 0; c < row.getLastCellNum(); c++) {
							org.apache.poi.ss.usermodel.Cell cl = row.getCell(c); if (cl == null) continue;
							String v = df.formatCellValue(cl).trim(); if (!v.isEmpty()) cells.put(c, v);
						}
						if (cells.isEmpty()) continue;
						if (cells.containsValue("품목코드") && cells.containsValue("품명")) {
							for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
								String v = e.getValue().replace(" ", "");
								if ("품목코드".equals(v)) cCode = e.getKey(); else if ("품명".equals(v)) cName = e.getKey();
								else if ("금액".equals(v)) cAmt = e.getKey(); else if ("납기일자".equals(v)) cDlv = e.getKey();
								else if ("납품장소".equals(v)) cPlace = e.getKey();
							}
							org.apache.poi.ss.usermodel.Row nx = sh.getRow(r + 1);
							if (nx != null) for (int c = 0; c < nx.getLastCellNum(); c++) {
								org.apache.poi.ss.usermodel.Cell cl = nx.getCell(c); if (cl == null) continue;
								String v = df.formatCellValue(cl).trim().replace(" ", "");
								if ("규격".equals(v)) cSpec = c; else if ("단위".equals(v)) cUnit = c; else if ("수량".equals(v)) cQty = c;
								else if ("단가".equals(v)) cPrice = c; else if ("적요".equals(v)) cRmk = c;
							}
							r++; continue;
						}
						// 머리 표 : 「발주일자 … 20260629」 「납기일자 … 20260701」 — 이름표 오른쪽 첫 값
						for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
							String v = e.getValue().replace(" ", "");
							if ("발주일자".equals(v) || "납기일자".equals(v)) {
								java.util.Map.Entry<Integer,String> nv = cells.higherEntry(e.getKey());
								if (nv != null && dcDt8(nv.getValue()).length() == 8) { if ("발주일자".equals(v)) ordDt = dcDt8(nv.getValue()); else headDlv = dcDt8(nv.getValue()); }
							}
						}
						if (cCode < 0) continue;
						String code = cells.containsKey(cCode) ? cells.get(cCode).replace(" ", "") : "";
						if (!code.matches("\\d{6,14}")) continue;
						org.apache.poi.ss.usermodel.Row lo = sh.getRow(r + 1);
						java.util.function.IntFunction<String> low = (c) -> {
							if (lo == null || c < 0) return "";
							org.apache.poi.ss.usermodel.Cell cl = lo.getCell(c); return cl == null ? "" : df.formatCellValue(cl).trim();
						};
						Map<String,Object> m = dcRow("발주서", fileNm);
						String dlv = cDlv >= 0 && cells.containsKey(cDlv) ? dcDt8(cells.get(cDlv)) : "";
						if (dlv.isEmpty()) dlv = headDlv;
						String place = cPlace >= 0 && cells.containsKey(cPlace) ? cells.get(cPlace) : "";
						m.put("dlvDt", dlv); m.put("shpoutDt", dlv); m.put("ordDt", ordDt); m.put("ordNo", ""); m.put("rsvNo", "");
						m.put("itemCd", code); m.put("itemNm", cName >= 0 && cells.containsKey(cName) ? cells.get(cName) : "");
						m.put("spec", low.apply(cSpec)); m.put("unit", low.apply(cUnit));
						m.put("qty", dcNum(low.apply(cQty))); m.put("price", low.apply(cPrice).replace(",", ""));
						m.put("amt", cAmt >= 0 && cells.containsKey(cAmt) ? dcNum(cells.get(cAmt)) : 0);
						m.put("place", place); m.put("dcCd", dcCdOf(place)); m.put("remark", low.apply(cRmk));
						out.add(m);
						r++;   // 아랫줄은 이미 읽었다
					}
				}
			} finally { wb.close(); }
			return out;
		}

		/* 입고예약서 PDF — 글자를 좌표(x,y)째로 모아 줄(y)로 묶고, 칸은 머리글 글자 위치로 가른다(텍스트 추출 순서는 칸이 섞여 못 쓴다).
		   윗줄 = 품목번호·품명·금액·납품장소·발주번호 / 아랫줄 = 규격·단위·판매가·수량·단가·청구자(납품장소 (FD)). 쪽마다 머리(입고예약서번호·업체출고일)가 따로 있다. */
		private static final class DcCh { final float x, xe, y; final String t; DcCh(float x, float xe, float y, String t) { this.x = x; this.xe = xe; this.y = y; this.t = t; } }
		private static final class DcTok { float x; StringBuilder t = new StringBuilder(); }
		private static java.util.List<DcTok> dcTokens(java.util.List<DcCh> line) {
			java.util.List<DcCh> l = new java.util.ArrayList<DcCh>(line);
			java.util.Collections.sort(l, (a, c) -> Float.compare(a.x, c.x));
			java.util.List<DcTok> out = new java.util.ArrayList<DcTok>(); DcTok cur = null; float pe = -999;
			for (DcCh ch : l) {
				if (ch.t.trim().isEmpty()) { pe = -999; cur = null; continue; }
				if (cur == null || ch.x - pe > 3.5f) { cur = new DcTok(); cur.x = ch.x; out.add(cur); }
				cur.t.append(ch.t); pe = ch.xe;
			}
			return out;
		}
		private static java.util.List<Map<String,Object>> dcParsePdf(byte[] b, String fileNm) throws Exception {
			java.util.List<Map<String,Object>> out = new java.util.ArrayList<Map<String,Object>>();
			com.itextpdf.text.pdf.PdfReader rd = new com.itextpdf.text.pdf.PdfReader(b);
			try {
				com.itextpdf.text.pdf.parser.PdfReaderContentParser pr = new com.itextpdf.text.pdf.parser.PdfReaderContentParser(rd);
				for (int pg = 1; pg <= rd.getNumberOfPages(); pg++) {
					final java.util.List<DcCh> chars = new java.util.ArrayList<DcCh>();
					pr.processContent(pg, new com.itextpdf.text.pdf.parser.RenderListener() {
						public void beginTextBlock() {}
						public void endTextBlock() {}
						public void renderImage(com.itextpdf.text.pdf.parser.ImageRenderInfo ri) {}
						public void renderText(com.itextpdf.text.pdf.parser.TextRenderInfo ri) {
							for (com.itextpdf.text.pdf.parser.TextRenderInfo c : ri.getCharacterRenderInfos()) {
								com.itextpdf.text.pdf.parser.LineSegment bl = c.getBaseline();
								chars.add(new DcCh(bl.getStartPoint().get(0), bl.getEndPoint().get(0), bl.getStartPoint().get(1), c.getText()));
							}
						}
					});
					// 줄로 묶기 (위에서 아래로, y 차이 2.5 이내 = 같은 줄)
					java.util.Collections.sort(chars, (a, c) -> Float.compare(c.y, a.y));
					java.util.List<java.util.List<DcCh>> lines = new java.util.ArrayList<java.util.List<DcCh>>();
					java.util.List<Float> ys = new java.util.ArrayList<Float>();
					for (DcCh ch : chars) {
						if (lines.isEmpty() || Math.abs(ys.get(ys.size() - 1) - ch.y) > 2.5f) { lines.add(new java.util.ArrayList<DcCh>()); ys.add(ch.y); }
						lines.get(lines.size() - 1).add(ch);
					}
					java.util.List<java.util.List<DcTok>> toks = new java.util.ArrayList<java.util.List<DcTok>>();
					StringBuilder all = new StringBuilder();
					for (java.util.List<DcCh> l : lines) { java.util.List<DcTok> t = dcTokens(l); toks.add(t); for (DcTok k : t) all.append(k.t).append(' '); all.append('\n'); }
					String txt = all.toString();
					java.util.regex.Matcher mm;
					String rsvNo = (mm = java.util.regex.Pattern.compile("입고예약서번호\\s*(\\d{6,14})").matcher(txt)).find() ? mm.group(1) : "";
					String outDt = (mm = java.util.regex.Pattern.compile("업체출고일\\s*(\\d{4}[/.-]\\d{2}[/.-]\\d{2})").matcher(txt)).find() ? dcDt8(mm.group(1)) : "";
					String genDt = (mm = java.util.regex.Pattern.compile("생성일\\s*(\\d{4}[/.-]\\d{2}[/.-]\\d{2})").matcher(txt)).find() ? dcDt8(mm.group(1)) : "";
					// 칸 경계 — 머리글 글자 위치. 못 찾으면 표본(2026-08-03 호호솥밥) 값
					float xAmt = 412, xPlace = 468, xOrd = 531, xUnit = 258, xSale = 286, xQty = 325, xPrice = 363;
					for (java.util.List<DcTok> t : toks) for (DcTok k : t) {
						String v = k.t.toString();
						if ("금액".equals(v)) xAmt = k.x; else if ("납품장소".equals(v)) xPlace = k.x; else if ("발주번호".equals(v)) xOrd = k.x;
						else if ("단위".equals(v)) xUnit = k.x; else if ("판매가".equals(v)) xSale = k.x; else if ("수량".equals(v)) xQty = k.x;
						else if ("단가".equals(v)) xPrice = k.x;
					}
					for (int li = 0; li < toks.size(); li++) {
						java.util.List<DcTok> t = toks.get(li);
						if (t.isEmpty()) continue;
						DcTok first = null; for (DcTok k : t) { if (k.x < xUnit - 60) { first = k; break; } }
						if (first == null || !first.t.toString().matches("\\d{8,14}") || first.x < 40) continue;   // x<40 = No 칸
						String code = first.t.toString(), amt = "", ordNo = ""; StringBuilder name = new StringBuilder(), place = new StringBuilder();
						for (DcTok k : t) {
							if (k == first) continue;
							String v = k.t.toString();
							if (k.x >= xOrd - 12) { if (v.matches("\\d{6,14}")) ordNo = v; }
							else if (k.x >= xPlace - 20) place.append(place.length() > 0 ? " " : "").append(v);
							else if (k.x >= xAmt - 30 && v.matches("[\\d,.-]+")) amt = v;
							else name.append(name.length() > 0 ? " " : "").append(v);
						}
						// 아랫줄 : 22pt 안에서 수량 칸에 숫자가 있는 첫 줄
						String spec = "", unit = "", qty = "", price = "", place2 = "";
						for (int lj = li + 1; lj < toks.size() && ys.get(li) - ys.get(lj) <= 24f; lj++) {
							String q0 = "";
							for (DcTok k : toks.get(lj)) if (k.x >= xQty - 6 && k.x < xPrice - 4 && k.t.toString().matches("[\\d,.]+")) q0 = k.t.toString();
							if (q0.isEmpty()) continue;
							StringBuilder sp = new StringBuilder();
							for (DcTok k : toks.get(lj)) {
								String v = k.t.toString();
								if (k.x >= xPlace - 20) place2 = v;
								else if (k.x >= xPrice - 4) price = v;
								else if (k.x >= xQty - 6) qty = v;
								else if (k.x >= xSale - 4) { /* 판매가 — 비어 있다 */ }
								else if (k.x >= xUnit - 10) unit = v;
								else if (k.x > first.x + 20) sp.append(sp.length() > 0 ? " " : "").append(v);
							}
							spec = sp.toString();
							break;
						}
						Map<String,Object> m = dcRow("입고예약서", fileNm);
						String pl = place.length() > 0 ? place.toString() : place2;
						m.put("dlvDt", outDt); m.put("shpoutDt", outDt); m.put("ordDt", genDt); m.put("ordNo", ordNo); m.put("rsvNo", rsvNo);
						m.put("itemCd", code); m.put("itemNm", name.toString()); m.put("spec", spec); m.put("unit", unit);
						m.put("qty", dcNum(qty)); m.put("price", price.replace(",", "")); m.put("amt", dcNum(amt));
						m.put("place", pl); m.put("dcCd", dcCdOf(pl)); m.put("remark", "");
						out.add(m);
					}
				}
			} finally { rd.close(); }
			return out;
		}

		/* 출고현황표 화면 — 선택한 납기일자(단일)의 활성배치 조회 (JSON: {data:[...]}) */
		@RequestMapping(value="/shipout/selectShipoutMst.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectShipoutMst(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto,
		                                            HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			/* 매출내역이 검색어(ohFind)를 보내면 걸러서 준다 — 안 보내는 화면은 종전 그대로 (2026-12-31 속도) */
			response.put("data", (dto.getOhFind() != null && !dto.getOhFind().trim().isEmpty() && session.getAttribute("s_comp_cd") != null)
					? svc.selectShipoutMstFind(dto, String.valueOf(session.getAttribute("s_comp_cd"))) : svc.selectShipoutMst(dto));
			return response;
		}

		/* 마감 집계 — 출고(SHPOUT_DT 마감월) × 단가이력/마스터 → 품목·사업장·매입처별 매출/매입/마진 (마감관리 3화면 공용) */
		@RequestMapping(value="/shipout/selectClosing.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectClosing(@ModelAttribute("DTO") egovframework.konet.user.model.ClosingDTO dto,
		                                         HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectClosing(dto));
			return response;
		}

		/* 출고미상 — 정산서에는 있는데 출고 자료에 짝이 없는 행. 마감에서 빠지는 금액이라 화면에 경고로 띄운다 */
		@RequestMapping(value="/shipout/selectClosingUnmatched.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectClosingUnmatched(@ModelAttribute("DTO") egovframework.konet.user.model.ClosingDTO dto,
		                                                 HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectClosingUnmatched(dto));
			return response;
		}

		/* 재고마감 — TBL_STOCK_LEDGER 기준 기초+입고-출고±조정=기말 + 이동평균 재고금액 */
		@RequestMapping(value="/shipout/selectStockClosing.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectStockClosing(@ModelAttribute("DTO") egovframework.konet.user.model.StockClosingDTO dto,
		                                             HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectStockClosing(dto));
			return response;
		}

		/* 입고(매입)마감 — TBL_STOCK_LEDGER 당월 입고(IO_GB='I') 품목별 집계 */
		@RequestMapping(value="/shipout/selectInboundClosing.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectInboundClosing(@ModelAttribute("DTO") egovframework.konet.user.model.StockClosingDTO dto,
		                                              HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectInboundClosing(dto));
			return response;
		}

		/* 월별 마감 이력 목록 */
		@RequestMapping(value="/shipout/selectClosingList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectClosingList(@ModelAttribute("DTO") egovframework.konet.user.model.ClosingMstDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectClosingMstList(dto));
			return response;
		}

		/* 마감 확정 상태 조회 */
		@RequestMapping(value="/shipout/selectClosingStatus.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectClosingStatus(@ModelAttribute("DTO") egovframework.konet.user.model.ClosingMstDTO dto,
		                                              HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectClosingMst(dto));
			return response;
		}
		/* 마감 확정 — 3종 집계 저장 + 재고 스냅샷 + 잠금 */
		@RequestMapping(value="/shipout/confirmClosing.do", method = RequestMethod.POST)
		public ResponseEntity<String> confirmClosing(@RequestBody egovframework.konet.user.model.ClosingMstDTO dto,
		                                             HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getYm()==null || dto.getYm().trim().isEmpty()) return ResponseEntity.status(400).body("마감월 필요");
				dto.setRegUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setRegIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.confirmClosing(dto)));
			} catch (Exception e) { log.error(" confirmClosing ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 마감 확정 해제 */
		@RequestMapping(value="/shipout/cancelClosing.do", method = RequestMethod.POST)
		public ResponseEntity<String> cancelClosing(@RequestBody egovframework.konet.user.model.ClosingMstDTO dto,
		                                            HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getYm()==null || dto.getYm().trim().isEmpty()) return ResponseEntity.status(400).body("마감월 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.cancelClosing(dto)));
			} catch (Exception e) { log.error(" cancelClosing ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* 출고장 출고 소프트 삭제 — 특정 출고장(dcCd+inwh)+출고일자(shpoutDt)의 활성분을 ACTION_YN='D'로 표시(이력 보존) */
		@RequestMapping(value="/shipout/deleteShipoutZone.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> deleteShipoutZone(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto,
		                                           HttpServletRequest request, HttpSession session) {
			Map<String,Object> response = new HashMap<String,Object>();
			try {
				String regUser = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id"))
				               : (session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "");
				dto.setUpdUser(regUser);
				dto.setUpdIp(request.getRemoteAddr());
				int n = svc.deleteShipoutZone(dto);
				response.put("ok", true);
				response.put("count", n);
				/* ★재고 원장도 같이 (2026-09-23 「삭제했는데 재고에 잡히는지」) — 발주현황표 연동(SHIPOUT_LEDGER_ON)이 켜져 있어
				   업로드 때 만든 그 납기일자의 O 행이 삭제 뒤에도 남아 현재고에서 계속 빠졌다. DC·토더 발주 삭제(dcResync)와 같은 길.
				   실패해도 삭제는 유지(사유만 stockErr 로) — [출고반영 재집계]로 복구된다. */
				if (n > 0) {
					java.util.Set<String> ds = new java.util.LinkedHashSet<String>(svc.selectShipoutDlvDtsDeleted(dto));
					for (String d : ds) zoneLog(dto, "D", d, dcDt8(dto.getShpoutDt()), dcDt8(dto.getShpoutDt()), n, regUser, request.getRemoteAddr());
					String warn = dcResync(ds, regUser, request.getRemoteAddr());
					response.put("stockSync", ds.size());
					if (warn != null) response.put("stockErr", warn);
				}
			} catch (Exception e) {
				log.error(" deleteShipoutZone ERROR ! : " + e.getMessage());
				response.put("ok", false);
				response.put("msg", e.getMessage());
			}
			return response;
		}

		/* ===== 선택 출고장 관리 (2026-12-25) — 납기현황표에서 출고장 하나를 골라 Ctrl+D =====
		   이력(납기일자·출고장·출고일자) 조회 · 삭제분 복구 · 출고일자 변경. 키 = 납기일자 + 물류센터코드 + 입고장. */
		@RequestMapping(value="/shipout/zoneHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> shipoutZoneHist(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto) {
			Map<String,Object> response = new HashMap<String,Object>();
			try { response.put("data", svc.selectShipoutZoneHist(dto)); response.put("ok", true);
				/* 변경 기록 — 표(TBL_SHIPOUT_ZONE_LOG)가 아직 없으면 logOff 로 알리고 이력은 그대로 준다 */
				try { response.put("log", svc.selectShipoutZoneLog(dto)); } catch (Exception le) { response.put("logOff", true); }
			}
			catch (Exception e) { log.error(" shipoutZoneHist ERROR : " + e.getMessage()); response.put("ok", false); response.put("msg", e.getMessage()); }
			return response;
		}
		/* 변경 기록 한 줄 — 실패해도(표 없음 등) 본 작업은 그대로 둔다 */
		private void zoneLog(egovframework.konet.user.model.ShipoutDTO src, String gb, String dlvDt, String befDt, String aftDt, int n, String u, String ip) {
			try {
				egovframework.konet.user.model.ShipoutDTO g = new egovframework.konet.user.model.ShipoutDTO();
				g.setCompCd(src.getCompCd()); g.setDcCd(src.getDcCd()); g.setInwh(src.getInwh());
				g.setDlvDt(dlvDt); g.setShpoutDt(befDt); g.setShpoutDtTo(aftDt); g.setActionYn(gb); g.setRowNo(n);
				g.setUpdUser(u); g.setUpdIp(ip);
				svc.insertShipoutZoneLog(g);
			} catch (Exception e) { log.warn(" zoneLog skip : " + e.getMessage()); }
		}
		private String zoneUser(HttpSession session) {
			return session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id"))
			     : (session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "");
		}
		@RequestMapping(value="/shipout/zoneRestore.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> shipoutZoneRestore(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto, HttpServletRequest request, HttpSession session) {
			Map<String,Object> response = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { response.put("ok", false); response.put("msg", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return response; }
				if (dcDt8(dto.getDlvDt()).isEmpty() || dto.getDcCd() == null || dto.getDcCd().trim().isEmpty() || dto.getJobSeq() == null) {
					response.put("ok", false); response.put("msg", "납기일자·출고장을 확인할 수 없습니다."); return response; }
				/* 그 납기일자·출고장에 살아 있는 줄이 있으면 복구하지 않는다 — 다시 올린 자료와 겹쳐 두 번 잡힌다 */
				if (svc.countShipoutZoneActive(dto) > 0) {
					response.put("ok", false);
					response.put("msg", "이 납기일자·출고장에는 이미 사용 중인 자료가 있습니다. 먼저 그 자료를 삭제한 뒤 복구해 주세요.");
					return response;
				}
				String u = zoneUser(session);
				dto.setUpdUser(u); dto.setUpdIp(request.getRemoteAddr());
				int n = svc.restoreShipoutZone(dto);
				response.put("ok", true); response.put("count", n);
				if (n > 0) {
					zoneLog(dto, "R", dcDt8(dto.getDlvDt()), dcDt8(dto.getShpoutDt()), dcDt8(dto.getShpoutDt()), n, u, request.getRemoteAddr());
					java.util.Set<String> ds = new java.util.LinkedHashSet<String>(); ds.add(dcDt8(dto.getDlvDt()));
					String warn = dcResync(ds, u, request.getRemoteAddr());
					if (warn != null) response.put("stockErr", warn);
				}
			} catch (Exception e) { log.error(" shipoutZoneRestore ERROR : " + e.getMessage()); response.put("ok", false); response.put("msg", e.getMessage()); }
			return response;
		}
		@RequestMapping(value="/shipout/zoneShpoutDtChg.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> shipoutZoneShpoutDtChg(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto, HttpServletRequest request, HttpSession session) {
			Map<String,Object> response = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { response.put("ok", false); response.put("msg", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return response; }
				String oldDt = dcDt8(dto.getShpoutDt()), newDt = dcDt8(dto.getShpoutDtTo());
				if (dcDt8(dto.getDlvDt()).isEmpty() || oldDt.isEmpty() || dto.getDcCd() == null || dto.getDcCd().trim().isEmpty()) {
					response.put("ok", false); response.put("msg", "납기일자·출고장·출고일자를 확인할 수 없습니다."); return response; }
				if (newDt.isEmpty()) { response.put("ok", false); response.put("msg", "새 출고일자를 넣어 주세요."); return response; }
				if (newDt.equals(oldDt)) { response.put("ok", false); response.put("msg", "출고일자가 지금과 같습니다."); return response; }
				String u = zoneUser(session);
				dto.setUpdUser(u); dto.setUpdIp(request.getRemoteAddr());
				int n = svc.updateShipoutZoneShpoutDt(dto);
				response.put("ok", true); response.put("count", n);
				if (n > 0) {
					zoneLog(dto, "S", dcDt8(dto.getDlvDt()), oldDt, newDt, n, u, request.getRemoteAddr());
					java.util.Set<String> ds = new java.util.LinkedHashSet<String>(); ds.add(dcDt8(dto.getDlvDt()));
					String warn = dcResync(ds, u, request.getRemoteAddr());
					if (warn != null) response.put("stockErr", warn);
				}
			} catch (Exception e) { log.error(" shipoutZoneShpoutDtChg ERROR : " + e.getMessage()); response.put("ok", false); response.put("msg", e.getMessage()); }
			return response;
		}

		/* 폴더 업로드 화면 — 이미 업로드(반영)된 원본 파일명 목록 (JSON: {data:[{srcFile,shpoutDt,uploadDttm}]}) */
		@RequestMapping(value="/shipout/selectShipoutSrcFiles.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectShipoutSrcFiles(HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectShipoutSrcFiles());
			return response;
		}

		/* 출고현황표(데시보드2) 이력 비교용 — 해당 출고일자의 '직전 배치'(ACTION_YN='N' 최근본) 조회.
		   현재 활성배치와 대조해 신규/삭제 표시 (JSON: {data:[...]}) */
		@RequestMapping(value="/shipout/selectShipoutPrev.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectShipoutPrev(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto,
		                                            HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectShipoutPrev(dto));
			return response;
		}

		/* 출고현황표(데시보드2) 품목별 변경 이력 팝업 — 특정 물류센터코드(dcCd)+출고일자(shpoutDt)의 전 배치(활성+이력) 조회.
		   클라이언트가 (사업장+품목) × 배치(UPLOAD_DTTM)로 피벗해 신규/삭제/증감 표시 (JSON: {data:[...]}) */
		@RequestMapping(value="/shipout/selectShipoutHistory.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectShipoutHistory(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto,
		                                               HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectShipoutHistory(dto));
			return response;
		}

		/* 출고현황표(데시보드2) 메인 그리드 차수별 수량 매트릭스 — 해당 출고일자 전체 출고장의 전 배치(활성+이력) 조회 (JSON: {data:[...]}) */
		@RequestMapping(value="/shipout/selectShipoutHistAll.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectShipoutHistAll(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto,
		                                               HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectShipoutHistAll(dto));
			return response;
		}

		/* ===== 매출 그래프 — 월별 / 출고장별 매출액 (2026-07-25 사용자 요청) =====
		   금액 정의는 마감현황(selectClosing)과 같다 : 정산서 + 정산서 없는 출고의 추정 + 직접판매.
		   실측 202607 = 254,850,543 으로 마감현황과 일치함을 확인했다. */
		@RequestMapping(value="/shipout/salesChart.do")
		public String salesChart(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/admin/salesChart";
		}
		@RequestMapping(value="/shipout/selectSalesChart.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectSalesChart(@ModelAttribute("DTO") egovframework.konet.user.model.ClosingDTO dto,
		                                           HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSalesChart(dto));
			return response;
		}
		/** 매출 그래프(일자별) — 월별과 별도 화면·별도 쿼리. 기간은 날짜 그대로 받는다(기본 일주일) */
		@RequestMapping(value="/shipout/salesChartDay.do")
		public String salesChartDay(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/admin/salesChartDay";
		}
		@RequestMapping(value="/shipout/selectSalesChartDaily.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectSalesChartDaily(@ModelAttribute("DTO") egovframework.konet.user.model.ClosingDTO dto,
		                                                HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSalesChartDaily(dto));
			return response;
		}

		/* ===== 출고현황이력조회 — 발주현황표 엑셀 업로드 이력 (2026-07-25 사용자 요청) =====
		   대시보드에서 엑셀을 올릴 때마다 배치(출고일자+출고장+차수)가 남는다.
		   언제·누가·어느 파일로·몇 건을 올렸는지, 몇 차까지 다시 올렸는지를 일자별로 보여준다. */
		@RequestMapping(value="/shipout/shipoutHist.do")
		public String shipoutHist(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/admin/shipoutHist";
		}
		@RequestMapping(value="/shipout/selectShipoutUploadHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectShipoutUploadHist(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto,
		                                                  HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectShipoutUploadHist(dto));
			return response;
		}
		@RequestMapping(value="/shipout/selectShipoutUploadDtl.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectShipoutUploadDtl(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto,
		                                                 HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectShipoutUploadDtl(dto));
			return response;
		}

		/* ============================================================
		   사업장 분류 마스터 (TBL_BIZI_MST)
		   · 출고현황표 분류용 목록조회 + 업로드 자동등록(없을때만) + 관리화면 CRUD
		   ============================================================ */
		/* 목록 (분류 로딩 / 관리 그리드 공용, JSON: {data:[...]}) */
		@RequestMapping(value={"/shipout/selectBiziMst.do","/mangr/biziList.do"}, method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectBiziMst() throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectBiziMst());
			return response;
		}
		/** 사업장별 «통상 출고장» 이력 (2026-09-16) — 대시보드1 이상 배지. 기간(dlvDtFrom~dlvDtTo)은 화면이 「조회일 앞 90일」로 준다.
		 *  회사코드는 인터셉터가 넣는다. 조회 전용이라 실패해도 화면은 배지만 안 뜬다. */
		@RequestMapping(value="/shipout/bizZoneHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> bizZoneHist(@ModelAttribute("DTO") egovframework.konet.user.model.ShipoutDTO dto) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectBizZoneHist(dto));
			return response;
		}

		/* 업로드 자동등록 — 사업장코드가 없을 때만 신규저장(insert if absent) */
		@RequestMapping(value="/shipout/saveBiziAuto.do", method = RequestMethod.POST)
		public ResponseEntity<String> saveBiziAuto(@RequestBody List<egovframework.konet.user.model.BiziDTO> rows,
		                                           HttpServletRequest request, HttpSession session) {
			try {
				if (rows == null || rows.isEmpty()) return ResponseEntity.ok("0");
				String regUser = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id"))
				               : (session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "");
				String regIp = request.getRemoteAddr();
				int n = 0;
				for (egovframework.konet.user.model.BiziDTO r : rows) {
					if (r.getBizCd() == null || r.getBizCd().trim().isEmpty()) continue;
					r.setRegUser(regUser); r.setRegIp(regIp);
					n += svc.insertBiziIfAbsent(r);
				}
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) {
				log.error(" saveBiziAuto ERROR ! : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		/* 관리화면 페이지 (사업장 분류 정보 수정/관리) */
		@RequestMapping(value="/mangr/bizimst.do")
		public String bizimst(HttpSession session, ModelMap model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/bizimst";
		}

		/* 관리화면 — 신규(없을때만) */
		@RequestMapping(value="/mangr/biziInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> biziInsert(@RequestBody List<egovframework.konet.user.model.BiziDTO> data,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String ip = request.getRemoteAddr();
				int n = 0;
				for (egovframework.konet.user.model.BiziDTO d : data) {
					if (d.getBizCd() == null || d.getBizCd().trim().isEmpty()) continue;
					d.setRegUser(u); d.setRegIp(ip); n += svc.insertBiziIfAbsent(d);
				}
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" biziInsert ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* 관리화면 — 사업장명 수정 */
		@RequestMapping(value="/mangr/biziUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> biziUpdate(@RequestBody List<egovframework.konet.user.model.BiziDTO> data,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String ip = request.getRemoteAddr();
				int n = 0;
				for (egovframework.konet.user.model.BiziDTO d : data) { d.setUpdUser(u); d.setUpdIp(ip); n += svc.updateBiziMst(d); }
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" biziUpdate ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* 관리화면 — 삭제(비활성화) */
		@RequestMapping(value="/mangr/biziDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> biziDelete(@RequestBody List<egovframework.konet.user.model.BiziDTO> data,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String ip = request.getRemoteAddr();
				int n = 0;
				for (egovframework.konet.user.model.BiziDTO d : data) { d.setUpdUser(u); d.setUpdIp(ip); n += svc.deleteBiziMst(d); }
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" biziDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ===== 택배 정보 저장 (2026-08-06) — 사업장관리·택배출고관리 공용.
		   사업장이 아직 TBL_BIZI_MST 에 없으면(출고자료에만 있는 신규) 먼저 등록하고 택배정보를 채운다. */
		@RequestMapping(value="/mangr/biziParcelUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> biziParcelUpdate(@RequestBody List<egovframework.konet.user.model.BiziDTO> data,
		                                               HttpServletRequest request, HttpSession session) {
			try {
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				String ip = request.getRemoteAddr();
				int n = 0;
				for (egovframework.konet.user.model.BiziDTO d : data) {
					if (d.getBizCd() == null || d.getBizCd().trim().isEmpty()) continue;
					d.setRegUser(u); d.setRegIp(ip); d.setUpdUser(u); d.setUpdIp(ip);
					if (d.getBizNm() != null && !d.getBizNm().trim().isEmpty()) svc.insertBiziIfAbsent(d);
					n += svc.updateBiziParcel(d);
				}
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" biziParcelUpdate ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ===== 택배출고관리 (2026-08-06 신설) — 출고일자의 직송(ZONE='직송') 줄을 택배 발송 양식으로 =====
		   화면: parcelOut.jsp. 주소·전화는 택배값 우선(없으면 기본값), 운임은 PARCEL_FEE(없으면 4500). */
		/* ── 출고재고현황 (2026-09-03 신설) — 재고 관리 > 재고현황 아래 메뉴.
		     행=년월(최근월부터) · 열=품목 · 값=월 출고량, 맨 위 줄=현재고. 화면: stockOutMonth.jsp
		     자료는 두 조회를 한 응답에 담는다 — months(년월×품목 출고) + stock(품목별 현재고). */
		@RequestMapping(value="/prod/stockOutMonth.do")
		public String stockOutMonth(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/stockOutMonth";
		}
		@RequestMapping(value="/prod/stockOutMonthList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockOutMonthList(@RequestParam(value="frDt", required=false) String frDt,
		                                            @RequestParam(value="toDt", required=false) String toDt,
		                                            @RequestParam(value="frYm", required=false) String frYm,
		                                            @RequestParam(value="toYm", required=false) String toYm,
		                                            @RequestParam(value="noPo", required=false) String noPo,
		                                            HttpSession session) throws Exception {
			/* noPo=N (2026-11-26 사용자 「속도 확인」) — 「발주현황표 없는 날」 알림(selectSettleNoPoDays, 1년 0.55초)을 여기서 빼고 화면이 /prod/stockOutNoPoDays.do 로 따로 받는다.
			     표는 그만큼 먼저 뜬다(운영 실측 1~11월 : 출고 1.5초 + 알림 0.55초 → 표 1.5초). 값이 없으면 종전대로 함께 준다(옛 화면 호환). */
			long _t0 = System.nanoTime();
			Map<String,Object> p = new HashMap<String,Object>();
			/* 기간은 일자(frDt·toDt, 2026-09-03 「일자까지 보여주는 형식으로」). 옛 호출(frYm·toYm)만 오면 그 달 1일~31일로 편다 */
			String fd = _d8(frDt), td = _d8(toDt);
			if (fd.isEmpty() && frYm != null) fd = _d8(frYm) + "01";
			if (td.isEmpty() && toYm != null) td = _d8(toYm) + "31";
			p.put("frDt", fd); p.put("toDt", td);
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("months", svc.selectStockOutByMonth(p));
			long _t1 = System.nanoTime();
			/* 정산서는 왔는데 발주현황표에서 짝을 못 찾은 날 (2026-11-24 사용자 「정산서만 오고 발주현황표 누락」) — 화면이 표 위 노란 줄로 알린다.
			   알림일 뿐이라 실패해도 표는 그대로 준다(빈 목록). */
			if (!"N".equals(noPo)) {
				try { res.put("noPoDays", svc.selectSettleNoPoDays(p)); }
				catch (Exception e) { log.error(" selectSettleNoPoDays WARN : " + e.getMessage()); res.put("noPoDays", new java.util.ArrayList<Object>()); }
			}
			long _t2 = System.nanoTime();
			/* 현재고 = 기간 끝날짜(납기일자)까지 (2026-11-04 사용자 「11-03 이면 21」 — 종전엔 기간과 무관한 원장 전체라 끝날짜를 바꿔도 같은 숫자였다).
			     끝날짜가 비면 종전대로 원장 전체. 대시보드(납기현황표)와 같은 조건(selectStockQtyMap asOfDt) */
			egovframework.konet.user.model.StockMstDTO stq = new egovframework.konet.user.model.StockMstDTO();
			/* ★끝날짜가 오늘이거나 그 뒤면 «지금 재고»(원장 전체) (2026-11-22 사용자 「재고가 없는데 1로 나옴」 — 9904013459 : 끝날짜 11-22(오늘) 기준 1,
			     품목별재고현황은 0. 11-23 납기분이 오늘 13:15 에 올라와 원장에 이미 빠져 있었다 — 원장 일자는 납기일자라 내일 납기분은 «오늘까지»에 안 든다).
			     재고 일괄조정(2026-09-13 「기준일자 오늘 이후 = 전체」)과 같은 규칙. 지난 날짜면 종전대로 그날까지(11-04 「11-03 이면 21」).
			     stockAsOf = 화면 이름표용 : 그날까지로 셌으면 그 날짜, 지금 재고면 빈 글자. */
			String somToday = new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
			boolean somAsOf = !td.isEmpty() && td.compareTo(somToday) < 0;
			if (somAsOf) stq.setAsOfDt(td);
			res.put("stockAsOf", somAsOf ? td : "");
			res.put("stock",  svc.selectStockQtyMap(stq));
			/* 서버 안 걸린 시간(ms) — 화면 「⏱ 서버」 옆에 나눠 보인다 : 출고 집계 · 알림 · 현재고 */
			Map<String,Object> tm = new HashMap<String,Object>();
			tm.put("out", (_t1 - _t0) / 1000000L); tm.put("npo", (_t2 - _t1) / 1000000L); tm.put("stk", (System.nanoTime() - _t2) / 1000000L);
			res.put("tm", tm);
			/* ★srcDays(월별 정산서/발주 원천 일수) 호출은 뺐다 (2026-09-03 속도점검) —
			     화면이 년월 칸 표시를 뺀 뒤로 쓰는 데가 없는데 조회마다 실측 120ms 를 썼다.
			     화면의 srcBadge() 함수는 그대로 남아 있으니, 다시 보여 주려면 이 줄만 되살리면 된다.
			     res.put("srcDays", svc.selectStockOutSrcDays(p)); */
			return res;
		}
		/* 월별 출고현황 — 「발주현황표 없는 날」 알림만 따로 (2026-11-26 — 표 조회와 나란히 받아 표가 먼저 뜨게). 실패하면 빈 목록 */
		@RequestMapping(value="/prod/stockOutNoPoDays.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockOutNoPoDays(@RequestParam(value="frDt", required=false) String frDt,
		                                           @RequestParam(value="toDt", required=false) String toDt,
		                                           HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("frDt", _d8(frDt)); p.put("toDt", _d8(toDt));
			Map<String,Object> res = new HashMap<String,Object>();
			long t0 = System.nanoTime();
			try { res.put("noPoDays", svc.selectSettleNoPoDays(p)); }
			catch (Exception e) { log.error(" stockOutNoPoDays WARN : " + e.getMessage()); res.put("noPoDays", new java.util.ArrayList<Object>()); }
			res.put("ms", (System.nanoTime() - t0) / 1000000L);
			return res;
		}
		/* 월별 출고현황 「매입처별 보기」 (2026-12-03 사용자 「여기에서 매입처 별로 볼수있나요」) — 품목 × 매입처 × 년월 매입 수량(수불원장 매입 줄) + 품목 등록 매입처.
		   출고 수량은 화면이 이미 받은 것(stockOutMonthList)을 쓴다. 읽기 전용 · 화면 = /asset/js/som-vendor.js */
		@RequestMapping(value="/prod/stockInByVendor.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockInByVendor(@RequestParam(value="frDt", required=false) String frDt,
		                                          @RequestParam(value="toDt", required=false) String toDt,
		                                          HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("frDt", _d8(frDt)); p.put("toDt", _d8(toDt));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("rows", svc.selectStockInByVendor(p));
			return res;
		}
		private static String _d8(String s) { return (s == null) ? "" : s.trim().replace("-", ""); }   // yyyy-mm-dd → yyyymmdd
		/* 월별 출고현황 하단 — 고른 (년월·사업장·품목)의 출고내역(통합 원천, 납기일자별) + 입고내역(수불원장 I·R·A 행) (2026-09-03) */
		@RequestMapping(value="/prod/stockOutDetail.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockOutDetail(@RequestParam(value="ym",      required=false) String ym,
		                                         @RequestParam(value="frDt",    required=false) String frDt,
		                                         @RequestParam(value="toDt",    required=false) String toDt,
		                                         @RequestParam(value="prodCd",  required=false) String prodCd,
		                                         @RequestParam(value="prodSeq", required=false) Long prodSeq,
		                                         @RequestParam(value="bizKey",  required=false) String bizKey,
		                                         @RequestParam(value="bizNm",   required=false) String bizNm,
		                                         HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			/* 기간은 일자. 년월(ym) 셀을 눌렀으면 그 달 안에서 조회 일자 범위와 겹치는 부분만 */
			String fd = _d8(frDt), td = _d8(toDt);
			if (ym != null && !ym.trim().isEmpty()) {
				String y = _d8(ym), a = y + "01", b = y + "31";
				if (fd.isEmpty() || fd.compareTo(a) < 0) fd = a;
				if (td.isEmpty() || td.compareTo(b) > 0) td = b;
			}
			p.put("frDt", fd); p.put("toDt", td);
			p.put("prodCd", prodCd); p.put("bizKey", bizKey); p.put("bizNm", bizNm);
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("out", svc.selectStockOutDetail(p));
			/* ★입고내역은 selectStockLedgerInList — 출고(O)행을 서버에서 빼고 기간까지 걸러 받는다 (2026-09-03 속도점검).
			     종전 selectStockLedgerList 는 O행마다 사업장·대체출고를 FOR XML 로 만드는데 화면은 그 행을 전부 버렸다
			     (실측 2,599ms → 7ms). ⚠품목별재고현황 ②수불내역은 O행이 필요하므로 그쪽은 종전 구문 그대로다. */
			java.util.List<java.util.Map<String,Object>> led = new java.util.ArrayList<java.util.Map<String,Object>>();
			if (prodSeq != null) {
				Map<String,Object> lp = new HashMap<String,Object>();
				lp.put("prodSeq", prodSeq); lp.put("frDt", fd); lp.put("toDt", td);
				led = svc.selectStockLedgerInList(lp);
			}
			res.put("ledger", led);
			return res;
		}
		/* ================= 발주서 관리 (2026-09-03 신설) — 매입 관리 ▸ 발주서 관리 =================
		   거래처에 보낼 발주서를 등록·인쇄·엑셀·카톡 공유. 매입전표와 별개 표(TBL_PO_MST/DTL).
		   카톡 공유 = 공개 페이지(/pub/po.do?t=토큰)를 카카오 「공유하기」 카드로 보낸다 — 받는 쪽은 로그인 없이 발주서만 본다.
		   설정 = src/main/resources/kakao.properties (kakao.js.key · share.base.url). */
		private static String poProp(String key) {
			try { String v = System.getProperty(key); if (v != null && !v.trim().isEmpty()) return v.trim(); } catch (Exception e) {}
			return poPropOf("kakao", key);
		}
		/** .properties 를 UTF-8 로 읽는다 — ResourceBundle 은 Java 8 에서 ISO-8859-1 로 읽어 한글이 깨졌다(「(주)코네트」→ 「(ì£¼)ì½ë„¤íŠ¸」, 2026-09-03 실제). */
		private static String poPropOf(String bundle, String key) {
			try (java.io.InputStream in = UserController.class.getClassLoader().getResourceAsStream(bundle + ".properties")) {
				if (in == null) return "";
				java.util.Properties p = new java.util.Properties();
				p.load(new java.io.InputStreamReader(in, java.nio.charset.StandardCharsets.UTF_8));
				String v = p.getProperty(key);
				return v == null ? "" : v.trim();
			} catch (Exception e) { return ""; }
		}
		private static String poShareBase(HttpServletRequest request) {
			String b = poProp("share.base.url");
			if (b.length() > 0) return b.replaceAll("/+$", "");
			int port = request.getServerPort();
			boolean std = ("http".equals(request.getScheme()) && port == 80) || ("https".equals(request.getScheme()) && port == 443);
			return request.getScheme() + "://" + request.getServerName() + (std ? "" : ":" + port) + request.getContextPath();
		}
		@RequestMapping(value="/mangr/poReg.do")
		public String poReg(HttpServletRequest request, HttpSession session, Model model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			model.addAttribute("kakaoJsKey", poProp("kakao.js.key"));
			model.addAttribute("shareBase", poShareBase(request));
			return ".raw/main/mangr/poReg";
		}
		@RequestMapping(value="/mangr/poList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poList(@RequestParam(value="fromDt", required=false) String fromDt,
		                                 @RequestParam(value="toDt", required=false) String toDt,
		                                 @RequestParam(value="vendorCd", required=false) String vendorCd,
		                                 @RequestParam(value="findData", required=false) String findData, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("fromDt", fromDt); p.put("toDt", toDt); p.put("vendorCd", vendorCd); p.put("findData", findData); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			java.util.List<Map<String,Object>> rows = svc.selectPoList(p);
			poDueFill(rows, p);   /* 입고예정일(dueDt)을 끼워 준다 (2026-12-08) */
			poWhFill(rows, p);    /* 입고 창고(whCd·whNm) (2026-12-16) */
			poDlvFill(rows, p);   /* 입고처(dlvTo) (2026-12-29) */
			poDueNextFill(rows, p);   /* 줄에 예정일을 따로 적은 발주서 — 덜 들어온 줄의 가장 빠른 예정일(dueNext)·가짓수(dueKinds) (2026-12-09) */
			res.put("data", rows);
			return res;
		}
		/* ★줄별 입고예정일 (2026-12-09 사용자 「입고예정일 전체적용하기도 하고 개별 입고예정일 입력할 수도 있게, 24개 박스 중에서 10개만 들어오면 14개는 입고예정일을 추가로 입력해서 관리하게」)
		   · 칸 = TBL_PO_DTL.DUE_DT (docs/sql/20261209_po_dtl_due_dt.sql). 그 줄의 «남은 수량»이 들어오기로 한 날 — 비면 머리 예정일을 따른다(= 전체 적용).
		   · 머리 예정일과 같은 원칙 : 이 칸을 보는 문장은 따로 떼어 try 로 감싼다 — 칸이 아직 없으면(DDL 전) 줄 예정일만 빠지고 화면은 그대로 돈다.
		   · poDueNextFill  = 목록 : 줄에 예정일을 따로 적은 발주서에 dueNext(덜 들어온 줄의 가장 빠른 예정일)·dueKinds(가짓수)를 끼운다. 머리 dueDt 는 건드리지 않는다
		   · poDtlDueFill   = 한 장 : 줄마다 dueDt(따로 적은 줄만)
		   · poDtlDueOld    = 저장 전 : 지금 줄별 예정일(옛 poDtlSeq → 날짜). 화면이 줄에 dueDt 를 안 실어 보내는 호출이 있던 값을 지우지 않게
		   · poDue8         = 날짜 글 → 숫자 8자리(아니면 빈 글 · 형식이 틀리면 null) */
		private void poDueNextFill(java.util.List<Map<String,Object>> rows, Map<String,Object> p) {
			if (rows == null || rows.isEmpty()) return;
			try {
				Map<String,Map<String,Object>> nx = new HashMap<String,Map<String,Object>>();
				for (Map<String,Object> d : svc.selectPoDueNextList(p)) { if (d != null && d.get("poSeq") != null) nx.put(String.valueOf(d.get("poSeq")), d); }
				if (nx.isEmpty()) return;
				for (Map<String,Object> r : rows) { if (r == null) continue; Map<String,Object> d = nx.get(String.valueOf(r.get("poSeq"))); if (d == null) continue;
					if (d.get("nextDue") != null && String.valueOf(d.get("nextDue")).trim().length() == 8) r.put("dueNext", String.valueOf(d.get("nextDue")).trim());
					r.put("dueKinds", d.get("dueKinds")); }
			} catch (Exception e) { log.error(" poDueNextFill ERROR (DDL 20261209_po_dtl_due_dt.sql 실행 전이면 정상) : " + e.getMessage()); }
		}
		private void poDtlDueFill(java.util.List<Map<String,Object>> items, Map<String,Object> p) {
			if (items == null || items.isEmpty()) return;
			try {
				Map<String,String> due = poDtlDueOld(p);
				if (due.isEmpty()) return;
				for (Map<String,Object> r : items) { if (r == null) continue; String v = due.get(String.valueOf(poLongOf(r.get("poDtlSeq")))); if (v != null) r.put("dueDt", v); }
			} catch (Exception e) { log.error(" poDtlDueFill ERROR (DDL 20261209_po_dtl_due_dt.sql 실행 전이면 정상) : " + e.getMessage()); }
		}
		/* 줄별 입고 창고 (2026-12-18) — 따로 적은 줄만 whCd·whNm 을 싣는다. 칸이 없으면(DDL 20261218_po_dtl_wh.sql 전) 오류를 삼킨다 */
		private void poDtlWhFill(java.util.List<Map<String,Object>> items, Map<String,Object> p) {
			if (items == null || items.isEmpty()) return;
			try {
				Map<String,Map<String,Object>> wh = new HashMap<String,Map<String,Object>>();
				for (Map<String,Object> d : svc.selectPoDtlWhList(p)) { if (d != null && d.get("poDtlSeq") != null && d.get("whCd") != null) wh.put(String.valueOf(poLongOf(d.get("poDtlSeq"))), d); }
				if (wh.isEmpty()) return;
				for (Map<String,Object> r : items) { if (r == null) continue; Map<String,Object> d = wh.get(String.valueOf(poLongOf(r.get("poDtlSeq")))); if (d != null) { r.put("whCd", d.get("whCd")); r.put("whNm", d.get("whNm")); } }
			} catch (Exception e) { log.error(" poDtlWhFill ERROR (DDL 20261218_po_dtl_wh.sql 실행 전이면 정상) : " + e.getMessage()); }
		}
		private Map<String,String> poDtlDueOld(Map<String,Object> p) throws Exception {
			Map<String,String> due = new HashMap<String,String>();
			for (Map<String,Object> d : svc.selectPoDtlDueList(p)) {
				if (d == null || d.get("poDtlSeq") == null || d.get("dueDt") == null) continue;
				String v = String.valueOf(d.get("dueDt")).trim(); if (v.length() == 8) due.put(String.valueOf(poLongOf(d.get("poDtlSeq"))), v);
			}
			return due;
		}
		private static String poDue8(Object o) {
			String v = (o == null) ? "" : String.valueOf(o).replaceAll("[^0-9]", "");
			return (v.length() == 0 || v.length() == 8) ? v : null;
		}
		/* ★입고예정일 (2026-12-08 사용자 「발주서관리에서 입고예정일 등록하게 하고 로그인하면 입고예정일 3일전부터 팝업으로 발주정보 뜨게」)
		   · TBL_PO_MST.DUE_DT 는 목록·한 장 SQL 에 넣지 않고 따로 읽어 끼운다 — DDL(docs/sql/20261208_po_due_dt.sql) 전에 WAR 가 먼저 올라가도
		     발주서 관리가 죽지 않게. 칸이 없으면 여기서 오류를 삼키고 dueDt 없이 간다(화면 칸은 비어 보인다).
		   · 저장은 poSave 가 머리·줄을 다 적은 뒤 예정일만 한 번 더 적는다 — 실패하면 응답 머리 X-Po-Due: FAIL 로 알려 화면이 「입고예정일은 저장되지 않았습니다」를 띄운다. */
		private void poDueFill(java.util.List<Map<String,Object>> rows, Map<String,Object> p) {
			if (rows == null || rows.isEmpty()) return;
			try {
				Map<String,String> due = new HashMap<String,String>();
				for (Map<String,Object> d : svc.selectPoDueList(p)) { if (d != null && d.get("poSeq") != null && d.get("dueDt") != null) due.put(String.valueOf(d.get("poSeq")), String.valueOf(d.get("dueDt")).trim()); }
				if (due.isEmpty()) return;
				for (Map<String,Object> r : rows) { if (r == null) continue; String v = due.get(String.valueOf(r.get("poSeq"))); if (v != null) r.put("dueDt", v); }
			} catch (Exception e) { log.error(" poDueFill ERROR (DDL 20261208_po_due_dt.sql 실행 전이면 정상) : " + e.getMessage()); }
		}
		/* ★입고 창고 (2026-12-16 사용자 「외부거래처 발주 및 입고를 통해 어디로 입고인지 정해서」) — 입고예정일과 같은 방식 : TBL_PO_MST.WH_CD 는 따로 읽어 whCd·whNm 으로 끼운다.
		   칸이 없으면(DDL docs/sql/20261216_po_wh.sql 전) 오류를 삼키고 그대로 간다. 저장은 poSave 가 발주서를 적은 뒤 창고만 한 번 더 — 실패하면 응답 머리 X-Po-Wh: FAIL */
		private void poWhFill(java.util.List<Map<String,Object>> rows, Map<String,Object> p) {
			if (rows == null || rows.isEmpty()) return;
			try {
				Map<String,Map<String,Object>> wh = new HashMap<String,Map<String,Object>>();
				for (Map<String,Object> d : svc.selectPoWhList(p)) { if (d != null && d.get("poSeq") != null && d.get("whCd") != null) wh.put(String.valueOf(d.get("poSeq")), d); }
				if (wh.isEmpty()) return;
				for (Map<String,Object> r : rows) { if (r == null) continue; Map<String,Object> v = wh.get(String.valueOf(r.get("poSeq"))); if (v != null) { r.put("whCd", v.get("whCd")); r.put("whNm", v.get("whNm")); } }
			} catch (Exception e) { log.error(" poWhFill ERROR (DDL 20261216_po_wh.sql 실행 전이면 정상) : " + e.getMessage()); }
		}
		/* ★입고처 (2026-12-29 사용자 「기존프로세스는 그대로 발주서 등록시 입고처만 등록할수있게」) — 코네트를 안 거치고 판매처로 바로 가는 발주의 «실제 받는 곳» 글. 입고 창고와 같은 방식 :
		   TBL_PO_MST.DLV_TO 는 따로 읽어 dlvTo 로 끼운다. 칸이 없으면(DDL docs/sql/20261229_po_dlv_to.sql 전) 오류를 삼키고 그대로 간다. 재고·매입전환은 이 값을 안 본다 */
		private void poDlvFill(java.util.List<Map<String,Object>> rows, Map<String,Object> p) {
			if (rows == null || rows.isEmpty()) return;
			try {
				Map<String,Object> m = new HashMap<String,Object>();
				for (Map<String,Object> d : svc.selectPoDlvList(p)) { if (d != null && d.get("poSeq") != null) m.put(String.valueOf(d.get("poSeq")), d.get("dlvTo")); }
				if (m.isEmpty()) return;
				for (Map<String,Object> r : rows) { if (r == null) continue; Object v = m.get(String.valueOf(r.get("poSeq"))); if (v != null) r.put("dlvTo", v); }
			} catch (Exception e) { log.error(" poDlvFill ERROR (DDL 20261229_po_dlv_to.sql 실행 전이면 정상) : " + e.getMessage()); }
		}
		/* ★판매·매입 전표의 기타입고처 (2026-12-29) — DLV_TO 는 따로 읽고 따로 쓴다. 칸이 없으면(DDL docs/sql/20261229_slip_dlv_to.sql 전) 오류를 삼키고 전표는 그대로 간다. gb : P 매입 · S 판매 */
		private Map<String,String> slipDlvMap(String gb, Long seq, HttpSession session) {
			Map<String,String> m = new HashMap<String,String>();
			if (session.getAttribute("s_comp_cd") == null) return m;
			try {
				Map<String,Object> p = new HashMap<String,Object>(); p.put("gb", gb); p.put("seq", seq); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
				for (Map<String,Object> d : svc.selectSlipDlvList(p)) if (d != null && d.get("seq") != null) m.put(String.valueOf(d.get("seq")), poStr(d.get("dlvTo")));
			} catch (Exception e) { log.error(" slipDlvMap ERROR (DDL 20261229_slip_dlv_to.sql 실행 전이면 정상) : " + e.getMessage()); }
			return m;
		}
		/** 못 적었으면 true — 전표는 이미 저장됐다. dlvTo 가 null 이면(화면이 안 보냄 · 모바일) 건드리지 않는다 */
		private boolean slipDlvFail(String gb, Long seq, String dlvTo, HttpSession session) {
			if (dlvTo == null || seq == null || seq <= 0 || session.getAttribute("s_comp_cd") == null) return false;
			String t = dlvTo.trim(); if (t.length() > 300) return true;
			try {
				Map<String,Object> p = new HashMap<String,Object>(); p.put("gb", gb); p.put("seq", seq); p.put("dlvTo", t); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
				svc.updateSlipDlv(p); return false;
			} catch (Exception e) { log.error(" slipDlv 저장 ERROR (DDL 20261229_slip_dlv_to.sql 실행 전이면 정상) : " + e.getMessage()); return !t.isEmpty(); }
		}
		/* 입고처만 저장 (2026-12-29 매입전환 창 「없으면 입력도 가능하게」) — 발주서의 다른 칸은 건드리지 않는다. 회사(COMP_CD)로 막는다 */
		@RequestMapping(value="/mangr/poDlvSet.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poDlvSet(@RequestBody Map<String,Object> body, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("result", "FAIL");
			if (session.getAttribute("s_comp_cd") == null) { res.put("msg", "로그인이 필요합니다."); return res; }
			long poSeq = poLongOf(body.get("poSeq")); String dlvTo = poStr(body.get("dlvTo")).trim();
			if (poSeq <= 0) { res.put("msg", "발주서 번호가 없습니다."); return res; }
			if (dlvTo.length() > 300) { res.put("msg", "입고처는 300자까지 적을 수 있습니다."); return res; }
			try {
				Map<String,Object> p = new HashMap<String,Object>(); p.put("poSeq", poSeq); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); p.put("dlvTo", dlvTo);
				svc.updatePoDlv(p); res.put("result", "OK");
			} catch (Exception e) { log.error(" poDlvSet ERROR (DDL 20261229_po_dlv_to.sql 실행 전이면 정상) : " + e.getMessage()); }
			return res;
		}
		/* ★기타입고처 (2026-12-29 「창고 관리에서 등록 · 창고별현황/이동에는 변동 없고 · 입고창고 콤보로」) — TBL_DLV_PLACE. 표가 없으면(DDL docs/sql/20261229_dlv_place.sql 전) ok=N · 빈 목록 */
		@RequestMapping(value="/prod/dlvPlaceList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dlvPlaceList(@RequestParam(value="useOnly", required=false) String useOnly, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("ok", "N"); res.put("data", new java.util.ArrayList<Object>());
			if (session.getAttribute("s_comp_cd") == null) return res;
			try {
				Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); p.put("useOnly", "Y".equalsIgnoreCase(useOnly) ? "Y" : "");
				res.put("data", svc.selectDlvPlaceList(p)); res.put("ok", "Y");
			} catch (Exception e) { log.error(" dlvPlaceList ERROR (DDL 20261229_dlv_place.sql 실행 전이면 정상) : " + e.getMessage()); }
			return res;
		}
		@RequestMapping(value="/prod/dlvPlaceSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> dlvPlaceSave(@RequestBody Map<String,Object> b, HttpServletRequest request, HttpSession session) {
			try {
				if (!adjLoggedIn(session) || session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				String cd = poStr(b.get("dlvCd")).trim().toUpperCase(), nm = poStr(b.get("dlvNm")).trim(), ad = poStr(b.get("dlvAddr")).trim();
				if (!cd.matches("[A-Z0-9_]{1,20}")) return ResponseEntity.status(400).body("코드는 영문 대문자·숫자·_ 1~20자입니다.");
				if (nm.isEmpty()) return ResponseEntity.status(400).body("입고처 이름이 필요합니다.");
				if (nm.length() > 80 || ad.length() > 200) return ResponseEntity.status(400).body("이름은 80자, 주소·담당자는 200자까지입니다.");
				int so = 0; try { so = (int) Double.parseDouble(String.valueOf(b.get("sortOrd"))); } catch (Exception e) { so = 0; }
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); p.put("dlvCd", cd); p.put("dlvNm", nm); p.put("dlvAddr", ad);
				p.put("sortOrd", so); p.put("useYn", "N".equals(b.get("useYn")) ? "N" : "Y");
				p.put("regUser", String.valueOf(session.getAttribute("s_user_id"))); p.put("regIp", request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.upsertDlvPlace(p)));
			} catch (Exception e) { log.error(" dlvPlaceSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body("저장에 실패했습니다."); }
		}
		/* 지워도 이미 저장한 발주서의 입고처 글(DLV_TO)은 그대로 남는다 */
		@RequestMapping(value="/prod/dlvPlaceDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> dlvPlaceDelete(@RequestBody Map<String,Object> b, HttpSession session) {
			try {
				if (!adjLoggedIn(session) || session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); p.put("dlvCd", poStr(b.get("dlvCd")).trim());
				return ResponseEntity.ok(String.valueOf(svc.deleteDlvPlace(p)));
			} catch (Exception e) { log.error(" dlvPlaceDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body("지우지 못했습니다."); }
		}
		/* 로그인 알림 — 입고예정일이 3일 안쪽이거나 지났는데(30일 전까지) 아직 덜 들어온 발주서. 회사는 세션 것만. 칸·세션이 없으면 빈 목록(셸의 창이 안 뜬다) */
		@RequestMapping(value="/mangr/poDueSoon.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poDueSoon(HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			res.put("days", 3);
			res.put("today", new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date()));
			if (session.getAttribute("s_comp_cd") == null) return res;
			try {
				Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); p.put("days", 3); p.put("lateDays", 30);
				/* 줄별 예정일(2026-12-09) — 발주서 × 예정일 묶음으로 먼저 읽고, 줄 칸이 아직 없으면(DDL 전) 종전대로 머리 예정일만 */
				java.util.List<Map<String,Object>> rows;
				try { rows = svc.selectPoDueSoonLine(p); }
				catch (Exception le) { log.error(" poDueSoon line ERROR (DDL 20261209_po_dtl_due_dt.sql 실행 전이면 정상) : " + le.getMessage()); rows = svc.selectPoDueSoon(p); }
				res.put("data", rows);
			} catch (Exception e) { log.error(" poDueSoon ERROR (DDL 20261208_po_due_dt.sql 실행 전이면 정상) : " + e.getMessage()); }
			return res;
		}
		/* ── 공지사항 (2026-12-09 사용자 「납기출고현황표 위에 공지사항 메뉴 추가하고 입고예정 보여주게 · 로그인 최초 뜨게(나중에 다른 내용도 보여줄 예정)」) ──
		     화면 mangr/homeNotice.jsp — 지금은 「입고 예정 발주」 한 칸. 칸이 늘면 그 화면에 카드를 더하고 자료 주소를 따로 둔다(이 화면 전용 주소 하나에 몰지 않는다).
		     로그인 직후 셸이 이 화면을 먼저 연다(asset/js/emp-badge.js ceoWeekOnLogin) — 그때는 로그인 「입고 예정 발주」 창을 띄우지 않는다(같은 내용 두 번) */
		@RequestMapping(value="/mangr/homeNotice.do")
		public String homeNotice(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/homeNotice";
		}
		/* 입고 예정 발주 — 오늘 포함 이후 전부 + 지난 것(pastDays) (같은 날 사용자 「오늘것포함 이후 것 다보여주기, 그리고 이전것도 보여주는 기능」)
		     pastDays : 0 = 오늘부터 · n = 오늘 − n 일부터(최대 3650) · all = 처음부터.  incDone : Y 면 다 들어온 발주서도.
		     화면은 지난 것을 안 볼 때도 지난 날수만큼 받아 「예정일 지남 n건」을 알려 준다. 회사는 세션으로만 */
		@RequestMapping(value="/mangr/poDueBoard.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poDueBoard(@RequestParam(value="pastDays", required=false) String pastDays,
		                                     @RequestParam(value="incDone", required=false) String incDone, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			java.text.SimpleDateFormat f8 = new java.text.SimpleDateFormat("yyyyMMdd");
			java.util.Calendar cal = java.util.Calendar.getInstance();
			res.put("today", f8.format(cal.getTime()));
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			String frDt;
			if ("all".equals(pastDays)) frDt = "00000000";
			else {
				int n = 0; try { n = Integer.parseInt(pastDays == null ? "0" : pastDays.trim()); } catch (Exception e) { n = 0; }
				if (n < 0) n = 0; if (n > 3650) n = 3650;
				cal.add(java.util.Calendar.DAY_OF_MONTH, -n); frDt = f8.format(cal.getTime());
			}
			res.put("frDt", frDt);
			try {
				Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
				p.put("frDt", frDt); p.put("incDone", "Y".equals(incDone) ? "Y" : "N");
				/* 줄별 예정일(2026-12-09) — 한 발주서의 줄들이 날짜가 갈리면 날짜마다 한 줄. 줄 칸이 아직 없으면(DDL 전) 종전 문장으로 */
				java.util.List<Map<String,Object>> rows;
				try { rows = svc.selectPoDueBoardLine(p); }
				catch (Exception le) { log.error(" poDueBoard line ERROR (DDL 20261209_po_dtl_due_dt.sql 실행 전이면 정상) : " + le.getMessage()); rows = svc.selectPoDueBoard(p); }
				poWhFill(rows, p);   /* 입고예정지(입고 창고 whNm) — 2026-12-17 「업무알림판 금액·비고 사이에 입고예정지」. 칸이 없는 DB 면 조용히 건너뛴다 */
				poDlvFill(rows, p);  /* 입고처(dlvTo) — 적은 발주만 입고예정지 칸에 창고 대신 보인다 (2026-12-29) */
				res.put("data", rows); res.put("more", rows != null && rows.size() >= 1000 ? "Y" : "N");
				res.put("result", "OK");
			} catch (Exception e) { log.error(" poDueBoard ERROR : " + e.getMessage()); res.put("result", "FAIL"); res.put("msg", "입고 예정 발주를 읽지 못했습니다."); }
			return res;
		}
		/* 품목별 최근 발주 (2026-09-16 「①재고 파악이 안 돼 중복 발주」) — 발주서 화면의 「최근발주」 칸. 로그인 회사 것만.
		   현재고·적정재고는 새 엔드포인트 없이 /prod/stockQtyMap.do 와 상품마스터(safeStock)를 그대로 쓴다. */
		@RequestMapping(value="/mangr/poRecentByProd.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poRecentByProd(HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectPoRecentByProd(p));
			return res;
		}
		/* 품목 발주이력 (2026-11-05 「품목이 언제 어느 거래처에 발주됐는지 찾으려면 하단을 일일이 클릭해야 함」) — 품목 하나의 발주서 줄 전부 */
		@RequestMapping(value="/mangr/poHistByProd.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poHistByProd(@RequestParam("prodCd") String prodCd,
		                                       @RequestParam(value="frDt", required=false) String frDt,
		                                       @RequestParam(value="toDt", required=false) String toDt, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd"));
			p.put("prodCd", prodCd); p.put("frDt", frDt == null ? "" : frDt); p.put("toDt", toDt == null ? "" : toDt);
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", (prodCd == null || prodCd.trim().isEmpty()) ? new java.util.ArrayList<Object>() : svc.selectPoHistByProd(p));
			return res;
		}
		@RequestMapping(value="/mangr/poDetail.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poDetail(@RequestParam("poSeq") long poSeq, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("poSeq", poSeq);
			Map<String,Object> res = new HashMap<String,Object>();
			Map<String,Object> mst = svc.selectPoMst(p);
			if (mst != null) { java.util.List<Map<String,Object>> one = new java.util.ArrayList<Map<String,Object>>(); one.add(mst); poDueFill(one, p); poWhFill(one, p); poDlvFill(one, p); }   /* 입고예정일 (2026-12-08) · 입고 창고 (2026-12-16) */
			res.put("mst", mst);
			java.util.List<Map<String,Object>> its = svc.selectPoDtl(p);
			poDtlDueFill(its, p);   /* 줄별 입고예정일 (2026-12-09) — 따로 적은 줄만 dueDt 가 실린다 */
			poDtlWhFill(its, p);    /* 줄별 입고 창고 (2026-12-18) — 따로 적은 줄만 whCd·whNm */
			res.put("items", its);
			return res;
		}
		/* ★발주내역서 엑셀 (2026-12-10 사용자 「발주내역서엑셀출력 조건에 맞게 기간별 거래처 일자에 발주번호에 품목내용그대로 출력하게」)
		   목록(/mangr/poList.do)과 같은 조건(발주일자 기간 · 거래처)의 발주서 «품목 줄» 전부를 한 번에 준다 — 화면이 엑셀로 만든다(발주서를 한 장씩 N번 묻지 않게).
		   · dueDt = 머리 입고예정일(poDueFill, 발주서마다 같은 값) · lineDueDt = 그 줄에 따로 적은 예정일. DUE_DT 칸을 보는 문장은 따로 떼어 try — 칸이 없으면 예정일만 빠진다.
		   · 읽기만 한다. 회사는 세션 것만(로그인이 없으면 빈 목록) */
		@RequestMapping(value="/mangr/poLineList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poLineList(@RequestParam(value="fromDt", required=false) String fromDt,
		                                     @RequestParam(value="toDt", required=false) String toDt,
		                                     @RequestParam(value="vendorCd", required=false) String vendorCd,
		                                     @RequestParam(value="findData", required=false) String findData, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("fromDt", fromDt); p.put("toDt", toDt); p.put("vendorCd", vendorCd); p.put("findData", findData); p.put("compCd", session.getAttribute("s_comp_cd"));
			java.util.List<Map<String,Object>> rows = svc.selectPoLineList(p);
			poDueFill(rows, p);   /* 머리 입고예정일 → 줄마다 dueDt */
			if (rows != null && !rows.isEmpty()) {
				try {
					Map<String,String> due = new HashMap<String,String>();
					for (Map<String,Object> d : svc.selectPoLineDueList(p)) { if (d != null && d.get("poDtlSeq") != null && d.get("dueDt") != null) due.put(String.valueOf(poLongOf(d.get("poDtlSeq"))), String.valueOf(d.get("dueDt")).trim()); }
					if (!due.isEmpty()) for (Map<String,Object> r : rows) { if (r == null) continue; String v = due.get(String.valueOf(poLongOf(r.get("poDtlSeq")))); if (v != null && !v.isEmpty()) r.put("lineDueDt", v); }
				} catch (Exception e) { log.error(" poLineList 줄별 예정일 ERROR (DDL 20261209_po_dtl_due_dt.sql 실행 전이면 정상) : " + e.getMessage()); }
			}
			res.put("data", rows);
			return res;
		}
		@RequestMapping(value="/mangr/poNextNo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poNextNo(@RequestParam("poDt") String poDt, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("poDt", poDt); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectPoNextNo(p));
			return res;
		}
		/** 발주서 저장 — 머리 + 품목 줄을 JSON 하나로. 신규/수정 모두. 돌려주는 값 = poSeq */
		@RequestMapping(value="/mangr/poSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> poSave(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String poDt = String.valueOf(body.get("poDt") == null ? "" : body.get("poDt")).trim();
				String venCd = String.valueOf(body.get("vendorCd") == null ? "" : body.get("vendorCd")).trim();
				Object items = body.get("items");
				if (poDt.isEmpty()) return ResponseEntity.status(400).body("발주일자를 선택하세요.");
				if (venCd.isEmpty()) return ResponseEntity.status(400).body("거래처를 선택하세요.");
				if (!(items instanceof java.util.List) || ((java.util.List<?>) items).isEmpty()) return ResponseEntity.status(400).body("상품을 한 줄 이상 입력하세요.");
				String u = (session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "");
				/* 입고예정일 (2026-12-08) — 화면이 dueDt 를 실어 보낼 때만 손댄다(안 보내는 호출은 있던 값을 지키게). 8자리 날짜가 아니면 저장 전에 돌려보낸다 */
				boolean hasDue = body.containsKey("dueDt");
				String dueDt = hasDue ? String.valueOf(body.get("dueDt") == null ? "" : body.get("dueDt")).replaceAll("[^0-9]", "") : "";
				if (hasDue && dueDt.length() != 0 && dueDt.length() != 8) return ResponseEntity.status(400).body("입고예정일이 올바르지 않습니다.");
				if (hasDue && dueDt.length() == 8 && dueDt.compareTo(poDt.replaceAll("[^0-9]", "")) < 0) return ResponseEntity.status(400).body("입고예정일이 발주일자보다 빠릅니다.");
				/* 입고처 (2026-12-29) — 화면이 dlvTo 를 실어 보낼 때만 손댄다(빈 글 = 없음) */
				boolean hasDlv = body.containsKey("dlvTo");
				String dlvTo = hasDlv ? String.valueOf(body.get("dlvTo") == null ? "" : body.get("dlvTo")).trim() : "";
				if (dlvTo.length() > 300) return ResponseEntity.status(400).body("입고처는 300자까지 적을 수 있습니다.");
				/* 입고 창고 (2026-12-16) — 화면이 whCd 를 실어 보낼 때만 손댄다(빈 글 = 정하지 않음). 창고 표에 없는 코드는 저장 전에 돌려보낸다 */
				boolean hasWh = body.containsKey("whCd");
				String poWh = hasWh ? String.valueOf(body.get("whCd") == null ? "" : body.get("whCd")).trim().toUpperCase() : "";
				if (hasWh && !poWh.isEmpty()) {
					if (!poWh.matches("[A-Z0-9_]{1,20}")) return ResponseEntity.status(400).body("입고 창고가 올바르지 않습니다.");
					boolean known = false;
					for (Map<String,Object> w : svc.selectWhList(String.valueOf(session.getAttribute("s_comp_cd")), false)) { if (poWh.equals(String.valueOf(w.get("whCd")))) { known = true; break; } }
					if (!known) return ResponseEntity.status(400).body("입고 창고 " + poWh + " 을(를) 창고 목록에서 찾지 못했습니다.");
				}
				/* 줄별 입고예정일 (2026-12-09) — 줄마다 dueDt(빈 글 = 머리 예정일을 따른다).
				   · 저장은 줄을 지우고 다시 넣으므로(svc.savePo) 새 줄의 예정일은 늘 비어 있다 → 저장 뒤 줄 번호(ROW_NO)로 적는다.
				     줄 번호 = savePo 와 같은 차례(품목코드 없는 줄은 건너뛴다) — 여기서 같은 규칙으로 센다.
				   · 줄에 dueDt 를 아예 안 실어 보낸 호출은 있던 값을 지킨다(null) — 저장 전에 옛 값을 읽어 둔다(저장 뒤엔 옛 줄이 지워져 못 읽는다).
				   · 머리 예정일과 같은 날은 따로 적지 않는다(빈 글) — 머리 날짜를 고치면 같이 따라가게. */
				String poDt8 = poDt.replaceAll("[^0-9]", "");
				/* 줄별 입고 창고 (2026-12-18) — 줄마다 whCd(빈 글 = 머리 입고 창고를 따른다). 줄별 예정일과 같은 방식 : 저장 뒤 줄 번호로 적고,
				   whCd 를 아예 안 실어 보낸 줄은 있던 값을 지킨다. 머리 창고와 같은 값은 따로 적지 않는다. 창고 표에 없는 코드는 저장 전에 돌려보낸다 */
				java.util.List<String> lineWh = new java.util.ArrayList<String>();
				boolean lineWhKeep = false;
				java.util.Set<String> whKnown = null;
				java.util.List<String> lineDue = new java.util.ArrayList<String>();
				java.util.List<Long> lineOld = new java.util.ArrayList<Long>();
				boolean lineKeep = false;
				for (Object o : (java.util.List<?>) items) {
					if (!(o instanceof Map)) continue;
					Map<?,?> im = (Map<?,?>) o;
					if (im.get("prodCd") == null || String.valueOf(im.get("prodCd")).trim().isEmpty()) continue;
					lineOld.add(poLongOf(im.get("poDtlSeq")));
					if (!im.containsKey("whCd")) { lineWh.add(null); lineWhKeep = true; }
					else {
						String lw = String.valueOf(im.get("whCd") == null ? "" : im.get("whCd")).trim().toUpperCase();
						if (!lw.isEmpty()) {
							if (whKnown == null) { whKnown = new java.util.HashSet<String>(); for (Map<String,Object> w : svc.selectWhList(String.valueOf(session.getAttribute("s_comp_cd")), false)) whKnown.add(String.valueOf(w.get("whCd"))); }
							if (!whKnown.contains(lw)) return ResponseEntity.status(400).body(lineWh.size() + 1 + "번째 줄의 입고 창고 " + lw + " 을(를) 창고 목록에서 찾지 못했습니다.");
							if (hasWh && lw.equals(poWh)) lw = "";
						}
						/* 입고 창고 필수 (2026-12-18) — 위 입고 창고도, 그 줄의 창고도 비어 있으면 저장하지 않는다 */
						if (hasWh && poWh.isEmpty() && lw.isEmpty()) return ResponseEntity.status(400).body("입고 창고를 정하세요 — " + (lineWh.size() + 1) + "번째 줄의 입고 창고가 비어 있습니다.");
						lineWh.add(lw);
					}
					if (!im.containsKey("dueDt")) { lineDue.add(null); lineKeep = true; continue; }
					String v = poDue8(im.get("dueDt"));
					if (v == null) return ResponseEntity.status(400).body(lineDue.size() + 1 + "번째 줄의 입고예정일이 올바르지 않습니다.");
					if (v.length() == 8 && v.compareTo(poDt8) < 0) return ResponseEntity.status(400).body(lineDue.size() + 1 + "번째 줄의 입고예정일이 발주일자보다 빠릅니다.");
					if (hasDue && v.equals(dueDt)) v = "";
					lineDue.add(v);
				}
				Map<String,String> oldDue = new HashMap<String,String>();
				long oldSeq = poLongOf(body.get("poSeq"));
				if (lineKeep && oldSeq > 0) {
					try { Map<String,Object> oq = new HashMap<String,Object>(); oq.put("poSeq", oldSeq); oldDue = poDtlDueOld(oq); }
					catch (Exception oe) { log.error(" poSave lineDue(old) ERROR (DDL 20261209_po_dtl_due_dt.sql 실행 전이면 정상) : " + oe.getMessage()); }
				}
				Map<String,String> oldWh = new HashMap<String,String>();
				if (lineWhKeep && oldSeq > 0) {
					try { Map<String,Object> oq = new HashMap<String,Object>(); oq.put("poSeq", oldSeq);
						for (Map<String,Object> d : svc.selectPoDtlWhList(oq)) { if (d != null && d.get("poDtlSeq") != null && d.get("whCd") != null) oldWh.put(String.valueOf(poLongOf(d.get("poDtlSeq"))), String.valueOf(d.get("whCd"))); } }
					catch (Exception oe) { log.error(" poSave lineWh(old) ERROR (DDL 20261218_po_dtl_wh.sql 실행 전이면 정상) : " + oe.getMessage()); }
				}
				body.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
				long seq = svc.savePo(body, u, request.getRemoteAddr());
				boolean dueFail = false, lineFail = false, lineWhFail = false;
				if (seq > 0) {
					for (int i = 0; i < lineWh.size(); i++) {
						String v = lineWh.get(i);
						if (v == null) v = oldWh.get(String.valueOf(lineOld.get(i)));
						if (v == null || v.isEmpty()) continue;   /* 새 줄은 이미 비어 있다 — 창고를 따로 적은 줄만 */
						try {
							Map<String,Object> lp = new HashMap<String,Object>(); lp.put("poSeq", seq); lp.put("rowNo", i + 1);
							lp.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); lp.put("whCd", v);
							svc.updatePoDtlWhByRow(lp);
						} catch (Exception le) {
							log.error(" poSave lineWh ERROR (DDL 20261218_po_dtl_wh.sql 실행 전이면 정상) : " + le.getMessage());
							lineWhFail = true; break;
						}
					}
				}
				if (hasDue && seq > 0) {
					try {
						Map<String,Object> dp = new HashMap<String,Object>(); dp.put("poSeq", seq); dp.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); dp.put("dueDt", dueDt);
						svc.updatePoDueDt(dp);
					} catch (Exception de) {
						log.error(" poSave dueDt ERROR (DDL 20261208_po_due_dt.sql 실행 전이면 정상) : " + de.getMessage());
						if (dueDt.length() == 8) dueFail = true;   /* 발주서는 저장됐다 — 예정일만 못 적었다 */
					}
				}
				if (seq > 0) {
					for (int i = 0; i < lineDue.size(); i++) {
						String v = lineDue.get(i);
						if (v == null) v = oldDue.get(String.valueOf(lineOld.get(i)));
						if (v == null || v.length() != 8) continue;   /* 새 줄은 이미 비어 있다 — 날짜가 있는 줄만 적는다 */
						try {
							Map<String,Object> lp = new HashMap<String,Object>(); lp.put("poSeq", seq); lp.put("rowNo", i + 1);
							lp.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); lp.put("dueDt", v);
							svc.updatePoDtlDueByRow(lp);
						} catch (Exception le) {
							log.error(" poSave lineDue ERROR (DDL 20261209_po_dtl_due_dt.sql 실행 전이면 정상) : " + le.getMessage());
							lineFail = true; break;   /* 칸이 없으면 나머지 줄도 같다 */
						}
					}
				}
				boolean whFail = false;
				if (hasWh && seq > 0) {
					try {
						Map<String,Object> wp = new HashMap<String,Object>(); wp.put("poSeq", seq); wp.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); wp.put("whCd", poWh);
						svc.updatePoWh(wp);
					} catch (Exception we) {
						log.error(" poSave whCd ERROR (DDL 20261216_po_wh.sql 실행 전이면 정상) : " + we.getMessage());
						if (!poWh.isEmpty()) whFail = true;   /* 발주서는 저장됐다 — 입고 창고만 못 적었다 */
					}
				}
				boolean dlvFail = false;
				if (hasDlv && seq > 0) {
					try {
						Map<String,Object> vp = new HashMap<String,Object>(); vp.put("poSeq", seq); vp.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); vp.put("dlvTo", dlvTo);
						svc.updatePoDlv(vp);
					} catch (Exception ve) {
						log.error(" poSave dlvTo ERROR (DDL 20261229_po_dlv_to.sql 실행 전이면 정상) : " + ve.getMessage());
						if (!dlvTo.isEmpty()) dlvFail = true;   /* 발주서는 저장됐다 — 입고처만 못 적었다 */
					}
				}
				if (dueFail || lineFail || whFail || lineWhFail || dlvFail) {
					ResponseEntity.BodyBuilder ok = ResponseEntity.ok();
					if (dlvFail) ok.header("X-Po-Dlv", "FAIL");
					if (whFail) ok.header("X-Po-Wh", "FAIL");
					if (dueFail) ok.header("X-Po-Due", "FAIL");
					if (lineFail) ok.header("X-Po-LineDue", "FAIL");
					if (lineWhFail) ok.header("X-Po-LineWh", "FAIL");
					return ok.body(String.valueOf(seq));
				}
				return ResponseEntity.ok(String.valueOf(seq));
			} catch (Exception e) {
				log.error(" poSave ERROR ! : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}
		/* ===== 발주목록 (2026-10-02 「대시보드에서 적정재고 미달 표시 · 실행하면 발주서등록을 위한 데이터 발생 · 발주서등록에서 조회해서 선택 등록 ·
		     미등록/등록 구분 · 발주목록 리스트」) — 표 TBL_PO_REQ (DDL docs/sql/20261002_po_req.sql).
		   ★응답은 전부 @ResponseBody Map 으로 준다(이 앱의 응답 변환기는 Jackson 하나 — String 에 다른 Content-Type 을 박으면 저장 뒤 500 이 난다).
		   ★표가 아직 없으면(DDL 전) 오류를 삼키고 error 글로 알린다 — 대시보드·발주서 관리의 다른 기능이 막히지 않게. */
		@RequestMapping(value="/prod/safeStockMap.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> safeStockMap(HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			if (session.getAttribute("s_comp_cd") == null) return res;
			try { res.put("data", svc.selectSafeStockMap(String.valueOf(session.getAttribute("s_comp_cd")))); }
			catch (Exception e) { log.error(" safeStockMap ERROR : " + e.getMessage()); }
			return res;
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/poReqMake.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poReqMake(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				java.util.List<String> cds = new java.util.ArrayList<String>();
				Object o = body.get("prodCds");
				if (o instanceof java.util.List) for (Object x : (java.util.List<Object>) o) { if (x != null) cds.add(String.valueOf(x)); }
				if (cds.isEmpty()) { res.put("error", "만들 품목이 없습니다."); return res; }
				if (cds.size() > 3000) { res.put("error", "한 번에 3,000품목까지만 만들 수 있습니다."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				res.putAll(svc.makePoReq(cds, poStr(body.get("dlvDt")), String.valueOf(session.getAttribute("s_comp_cd")), u, request.getRemoteAddr()));
			} catch (Exception e) {
				log.error(" poReqMake ERROR : " + e.getMessage());
				res.put("error", "발주목록을 만들지 못했습니다 — DDL(20261002_po_req.sql)을 실행했는지 확인하세요.");
			}
			return res;
		}
		/** 대시보드 「적정」 칸 바탕색 — 발주목록에 올라가 있는 품목(주코드) · regYn N 미등록 / Y 발주서 등록·입고 대기 */
		@RequestMapping(value="/mangr/poReqCodes.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poReqCodes(HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			if (session.getAttribute("s_comp_cd") == null) return res;
			try { res.put("data", svc.selectPoReqCodes(String.valueOf(session.getAttribute("s_comp_cd")))); }
			catch (Exception e) { log.error(" poReqCodes ERROR : " + e.getMessage()); }
			return res;
		}
		@RequestMapping(value="/mangr/poReqList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poReqList(@RequestParam(value="regYn", required=false) String regYn, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			if (session.getAttribute("s_comp_cd") == null) return res;
			try { res.put("data", svc.selectPoReqList(String.valueOf(session.getAttribute("s_comp_cd")), regYn)); }
			catch (Exception e) { log.error(" poReqList ERROR : " + e.getMessage()); res.put("error", "발주목록 표를 읽지 못했습니다 — DDL(20261002_po_req.sql)을 실행했는지 확인하세요."); }
			return res;
		}
		/** 화면이 보낸 번호들 → Long 목록 (숫자가 아닌 것은 버린다) */
		private static java.util.List<Long> poReqSeqs(Object o) {
			java.util.List<Long> l = new java.util.ArrayList<Long>();
			if (o instanceof java.util.List) for (Object x : (java.util.List<?>) o) { long v = Math.round(poNum(x)); if (v > 0) l.add(Long.valueOf(v)); }
			return l;
		}
		/** 발주서를 저장한 뒤 화면이 부른다 — 그 발주서에 담은 발주목록 줄을 「등록」으로 */
		@RequestMapping(value="/mangr/poReqMark.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poReqMark(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다."); return res; }
				long poSeq = Math.round(poNum(body.get("poSeq")));
				if (poSeq <= 0) { res.put("error", "발주서 번호가 없습니다."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				res.put("cnt", Integer.valueOf(svc.markPoReq(poReqSeqs(body.get("reqSeqs")), poSeq, String.valueOf(session.getAttribute("s_comp_cd")), u, request.getRemoteAddr())));
			} catch (Exception e) { log.error(" poReqMark ERROR : " + e.getMessage()); res.put("error", "발주목록 등록 표시를 남기지 못했습니다."); }
			return res;
		}
		/** 대시보드에서 품목 하나를 발주목록에서 뺀다 (2026-10-02 「개별로 들어가게 하고 여기에서 발주목록 저장 취소도」) — 미등록 줄만. 넣기는 poReqMake 에 품목 하나를 보낸다 */
		@RequestMapping(value="/mangr/poReqCancel.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poReqCancel(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String cd = poStr(body.get("prodCd"));
				if (cd.isEmpty()) { res.put("error", "품목을 고르세요."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				res.put("cnt", Integer.valueOf(svc.cancelPoReqByProd(cd, String.valueOf(session.getAttribute("s_comp_cd")), u, request.getRemoteAddr())));
			} catch (Exception e) { log.error(" poReqCancel ERROR : " + e.getMessage()); res.put("error", "발주목록에서 빼지 못했습니다."); }
			return res;
		}
		@RequestMapping(value="/mangr/poReqDelete.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poReqDelete(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				res.put("cnt", Integer.valueOf(svc.deletePoReq(poReqSeqs(body.get("reqSeqs")), String.valueOf(session.getAttribute("s_comp_cd")), u, request.getRemoteAddr())));
			} catch (Exception e) { log.error(" poReqDelete ERROR : " + e.getMessage()); res.put("error", "지우지 못했습니다."); }
			return res;
		}
		@RequestMapping(value="/mangr/poDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> poDelete(@RequestParam("poSeq") long poSeq, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("poSeq", poSeq); p.put("compCd", session.getAttribute("s_comp_cd"));
				p.put("regUser", session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "");
				p.put("regIp", request.getRemoteAddr());
				svc.deletePo(p);
				/* 이 발주서로 「등록」됐던 발주목록 줄은 다시 미등록으로 (2026-10-02) — 표가 없거나 실패해도 발주서 삭제는 그대로 끝낸다 */
				try { svc.unmarkPoReqByPo(poSeq, String.valueOf(session.getAttribute("s_comp_cd")), String.valueOf(p.get("regUser")), request.getRemoteAddr()); }
				catch (Exception ue) { log.error(" unmarkPoReqByPo WARN : " + ue.getMessage()); }
				return ResponseEntity.ok("1");
			} catch (Exception e) { log.error(" poDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 발주서 삭제 이력 · 복구 (2026-10-26 「발주서관리에서 삭제이력 보여주고 복구기능」) — 응답은 Map(Jackson) — String 두 겹 감싸기 함정을 피한다 */
		@RequestMapping(value="/mangr/poDelList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poDelList(@RequestParam(value="fromDt", required=false) String fromDt,
		                                    @RequestParam(value="toDt", required=false) String toDt,
		                                    @RequestParam(value="findData", required=false) String findData, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
			try {
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("fromDt", fromDt); p.put("toDt", toDt); p.put("findData", findData); p.put("compCd", session.getAttribute("s_comp_cd"));
				res.put("data", svc.selectPoDelList(p));
			} catch (Exception e) { log.error(" poDelList ERROR : " + e.getMessage()); res.put("error", "삭제 이력을 읽지 못했습니다."); }
			return res;
		}
		@RequestMapping(value="/mangr/poRestore.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poRestore(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				java.util.List<Long> seqs = poReqSeqs(body.get("seqs"));
				if (seqs.isEmpty()) { res.put("error", "복구할 발주서를 고르세요."); return res; }
				if (seqs.size() > 100) { res.put("error", "한 번에 100장까지만 복구할 수 있습니다."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				java.util.List<Map<String,Object>> done = svc.restorePo(seqs, String.valueOf(session.getAttribute("s_comp_cd")), u, request.getRemoteAddr());
				res.put("data", done); res.put("cnt", Integer.valueOf(done.size()));
			} catch (Exception e) { log.error(" poRestore ERROR : " + e.getMessage()); res.put("error", "복구하지 못했습니다 — " + e.getMessage()); }
			return res;
		}
		/** 카톡 공유 뒤 화면이 알려 준다 — 공유 횟수·마지막 공유 시각만 남긴다 */
		@RequestMapping(value="/mangr/poShared.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poShared(@RequestParam("poSeq") long poSeq, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("poSeq", poSeq);
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", session.getAttribute("s_comp_cd") == null ? 0 : svc.updatePoShared(p));
			return res;
		}
		/** 발주서 인쇄(로그인) — 새 창 */
		@RequestMapping(value="/mangr/poPrint.do")
		public String poPrint(@RequestParam("poSeq") long poSeq, HttpSession session, Model model) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			Map<String,Object> p = new HashMap<String,Object>(); p.put("poSeq", poSeq);
			return poFillPrint(p, model, false);
		}
		/** ★공개 발주서 — 카톡 카드가 여는 주소. 로그인 없이 토큰만으로 읽기. 토큰이 틀리면 빈 안내만 보인다 */
		@RequestMapping(value="/pub/po.do")
		public String poPublic(@RequestParam(value="t", required=false) String token,
		                       @RequestParam(value="s", required=false) String trackKey, Model model) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("token", token == null ? "" : token.trim());
			if (token != null && !token.trim().isEmpty()) sendHistView(trackKey, "PO");   /* 읽음·열람 (2026-09-10) */
			return poFillPrint(p, model, true);
		}
		private String poFillPrint(Map<String,Object> p, Model model, boolean pub) throws Exception {
			Map<String,Object> mst = (p.get("token") != null && String.valueOf(p.get("token")).length() > 0)
			        ? svc.selectPoMstByToken(String.valueOf(p.get("token"))) : svc.selectPoMst(p);
			if (mst == null) { model.addAttribute("pub", pub); model.addAttribute("notFound", true); return ".raw/main/mangr/poPrint"; }
			Map<String,Object> q = new HashMap<String,Object>(); q.put("poSeq", mst.get("poSeq"));
			Map<String,Object> c = new HashMap<String,Object>(); c.put("compCd", mst.get("compCd"));
			/* 입고예정일 (2026-12-08 사용자 「발주서 인쇄에도 입고예정일 나오게」) — 인쇄와 카톡 공개 페이지가 같은 JSP(poPrint)라 둘 다에 찍힌다.
			   예정일이 있을 때만 dueTxt(「2026년 12월 23일 (수)」)를 싣는다 — 없거나 칸이 아직 없으면(DDL 전) 그 줄 자체가 안 나온다 */
			try {
				Map<String,Object> dq = new HashMap<String,Object>(); dq.put("poSeq", mst.get("poSeq")); dq.put("compCd", mst.get("compCd"));
				java.util.List<Map<String,Object>> one = new java.util.ArrayList<Map<String,Object>>(); one.add(mst); poDueFill(one, dq); poWhFill(one, dq); poDlvFill(one, dq);   /* 입고 창고 → 인쇄 「입고 장소」(mst.whNm, 2026-12-16) */
				String dd = mst.get("dueDt") == null ? "" : String.valueOf(mst.get("dueDt")).replaceAll("[^0-9]", "");
				if (dd.length() == 8) {
					java.util.Calendar cal = java.util.Calendar.getInstance(); cal.setLenient(false); cal.clear();
					cal.set(Integer.parseInt(dd.substring(0, 4)), Integer.parseInt(dd.substring(4, 6)) - 1, Integer.parseInt(dd.substring(6, 8)));
					String[] wk = { "일", "월", "화", "수", "목", "금", "토" };
					mst.put("dueTxt", cal.get(java.util.Calendar.YEAR) + "년 " + (cal.get(java.util.Calendar.MONTH) + 1) + "월 " + cal.get(java.util.Calendar.DAY_OF_MONTH) + "일 (" + wk[cal.get(java.util.Calendar.DAY_OF_WEEK) - 1] + ")");
				}
			} catch (Exception de) { log.error(" poFillPrint dueDt ERROR : " + de.getMessage()); }
			model.addAttribute("mst", mst);
			java.util.List<Map<String,Object>> pItems = svc.selectPoDtl(q);
			/* 줄별 입고예정일 (2026-12-09) — 머리 예정일과 «다른 날»을 따로 적은 줄만 dueTxt(「12/18」)를 싣는다. 품명 아래 작게 찍힌다(poPrint.jsp).
			   머리와 같은 날·안 적은 줄은 종전 그대로. 칸이 아직 없으면(DDL 전) 아무 것도 안 실린다 */
			try {
				poDtlDueFill(pItems, q);
				String hd = mst.get("dueDt") == null ? "" : String.valueOf(mst.get("dueDt")).replaceAll("[^0-9]", "");
				if (pItems != null) for (Map<String,Object> it : pItems) {
					if (it == null || it.get("dueDt") == null) continue;
					String ld = String.valueOf(it.get("dueDt")).replaceAll("[^0-9]", "");
					if (ld.length() == 8 && !ld.equals(hd)) it.put("dueTxt", Integer.parseInt(ld.substring(4, 6)) + "/" + Integer.parseInt(ld.substring(6, 8)));
				}
			} catch (Exception le) { log.error(" poFillPrint lineDue ERROR : " + le.getMessage()); }
			model.addAttribute("items", pItems);
			/* company.properties 에 값이 있으면 그것을 쓰고, 없으면 회사 마스터 값 (2026-09-03 「129-86-67271 사업자번호 추가 · (주)코네트」) */
			Map<String,Object> comp = svc.selectCompInfo(c); if (comp == null) comp = new HashMap<String,Object>();
			poFillDefault(comp, "compNm", "company.name"); poFillDefault(comp, "busiNum", "company.busi.num"); poFillDefault(comp, "compCeo", "company.ceo");
			poFillDefault(comp, "compAddr", "company.addr"); poFillDefault(comp, "compTel", "company.tel");
			model.addAttribute("comp", comp);
			model.addAttribute("pub", pub);
			/* 거래처가 부가세 포함이면 인쇄·공유 화면에 공급가·세액 줄을 빼고 「합계(부가세 포함)」 하나로 (2026-11-16 「부가세 항목 없이 매입금액으로」) */
			boolean vatInc = false;
			try {
				egovframework.konet.user.model.VendorDTO vq = new egovframework.konet.user.model.VendorDTO();
				vq.setVendorCd(mst.get("vendorCd") == null ? "" : String.valueOf(mst.get("vendorCd")));
				vq.setCompCd(mst.get("compCd") == null ? null : String.valueOf(mst.get("compCd")));
				if (vq.getVendorCd().length() > 0) {
					java.util.List<egovframework.konet.user.model.VendorDTO> vl = svc.selectVendorMst(vq);
					vatInc = vl != null && !vl.isEmpty() && "포함".equals(vl.get(0).getVatGb() == null ? "" : vl.get(0).getVatGb().trim());
				}
			} catch (Exception ve) { log.warn(" poFillPrint vendor VAT_GB 읽기 실패 : " + ve.getMessage()); }
			model.addAttribute("vatInc", vatInc);
			return ".raw/main/mangr/poPrint";
		}
		/** 발주서 → 매입전표 (2026-09-03 신설 · 2026-09-16 P1-b 「부분 입고」로 개편)
		 *  · 화면(cvGo)이 JSON 으로 보낸다 : { poSeq, purchDt, whNm, payGb, items:[{poDtlSeq, boxQty, eaQty, qty}] }
		 *    items 가 없으면 줄마다 <잔량> 만큼 — 두 번째 전환은 저절로 나머지만 들어간다.
		 *  · 0 인 줄은 전표에서 뺀다. 잔량보다 많이 넣어도 막지 않는다(초과 입고 — 화면이 빨갛게 보여 줄 뿐. 사용자 확정 「강제 아님, 메시지 처리」).
		 *  · 매입 명세마다 PO_SEQ/PO_DTL_SEQ 를 적는다 — 입고·잔량은 이 연결로 센다(저장하지 않는다). 전표 머리에는 대표 발주(PO_SEQ).
		 *  · 저장 경로는 종전과 같은 svc.savePurchase — 재고 입고(원장 I행)·단가 이력이 함께 생긴다. 서브코드·거래중지 관문도 매입 등록과 같다.
		 *  · 종전의 「이미 전환 → 409」는 없앴다 — 잔량이 없고 이번 입고도 없으면 400 으로 알려 줄 뿐이다. */
		@RequestMapping(value="/mangr/poToPurchase.do", method = RequestMethod.POST)
		public ResponseEntity<String> poToPurchase(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				long poSeq = poLongOf(body.get("poSeq"));
				String purchDt = poStr(body.get("purchDt")).trim();
				String whNm = poStr(body.get("whNm")).trim(), payGb = poStr(body.get("payGb")).trim();
				String whCd = poStr(body.get("whCd")).trim();   // 창고 코드(2026-09-16 P3) — 비면 기본창고
				if (poSeq <= 0) return ResponseEntity.status(400).body("발주서 번호가 없습니다.");
				if (purchDt.isEmpty()) return ResponseEntity.status(400).body("매입일자를 고르세요.");
				Map<String,Object> p = new HashMap<String,Object>(); p.put("poSeq", poSeq); p.put("compCd", session.getAttribute("s_comp_cd"));
				Map<String,Object> mst = svc.selectPoMst(p);
				if (mst == null) return ResponseEntity.status(404).body("발주서를 찾을 수 없습니다.");
				java.util.List<Map<String,Object>> items = svc.selectPoDtl(p);   // inQty·remainQty·closeYn 까지 온다
				if (items == null || items.isEmpty()) return ResponseEntity.status(400).body("발주 품목이 없습니다.");

				// 화면이 보낸 「이번 입고」 — poDtlSeq 로 찾는다. 안 보냈으면 줄마다 잔량
				/* ★한 발주 줄을 «창고별로 여러 조각» 으로 받을 수 있다 (2026-12-16 사용자 「발주서 매입전환 창에서도 줄별 창고 나누게 해줘요」) —
				     화면이 같은 poDtlSeq 를 여러 번 보낸다(조각마다 boxQty·eaQty·whCd). whCd 가 없는 조각 = 전표 창고. 조각 하나 = 매입 명세 한 줄. */
				Map<Long, java.util.List<Map<String,Object>>> want = new HashMap<Long, java.util.List<Map<String,Object>>>();
				boolean lwOk = svc.purchLineWhOk();   // 줄 창고 칸이 있는 DB 인지 — 없으면 조각의 창고는 버린다(전표 창고)
				java.util.Set<String> whSet = null;
				int usedLines = 0;
				boolean explicit = false;
				Object io = body.get("items");
				if (io instanceof java.util.List) for (Object o : (java.util.List<?>) io) {
					if (!(o instanceof Map)) continue;
					@SuppressWarnings("unchecked") Map<String,Object> w = (Map<String,Object>) o;
					long k = poLongOf(w.get("poDtlSeq"));
					if (k > 0) { java.util.List<Map<String,Object>> wl = want.get(k); if (wl == null) { wl = new java.util.ArrayList<Map<String,Object>>(); want.put(k, wl); } wl.add(w); explicit = true; }
				}

				egovframework.konet.user.model.PurchaseDTO dto = new egovframework.konet.user.model.PurchaseDTO();
				dto.setCompCd(String.valueOf(session.getAttribute("s_comp_cd")));
				dto.setPurchDt(purchDt);
				dto.setVendorCd(poStr(mst.get("vendorCd"))); dto.setVendorNm(poStr(mst.get("vendorNm")));
				/* ★거래처 부가세 설정(VAT_GB) — 포함이면 단가에 부가세가 들어 있다 (2026-11-16 그리푸드메이커(웰파인) 「포함가인데 10% 를 또 얹는다」).
				     매입등록 puCalcRow · 발주서 calcRow 와 같은 규칙. 비어 있거나 못 읽으면 종전대로 별도. */
				String venVat = "";
				try {
					egovframework.konet.user.model.VendorDTO vq = new egovframework.konet.user.model.VendorDTO();
					vq.setVendorCd(dto.getVendorCd()); vq.setCompCd(dto.getCompCd());
					java.util.List<egovframework.konet.user.model.VendorDTO> vl = svc.selectVendorMst(vq);
					if (vl != null && !vl.isEmpty() && vl.get(0).getVatGb() != null) venVat = vl.get(0).getVatGb().trim();
				} catch (Exception ve) { log.warn(" poConvert vendor VAT_GB 읽기 실패 : " + ve.getMessage()); }
				/* 담당자 = 발주서의 담당자(발주서 관리가 넣는 <로그인 사용자> K002·K003·admin …) 그대로 — 2026-11-11 사용자 「K002·K003·admin 이 내용으로 적용」.
				   (같은 날 잠깐 거래처 담당자(001 김동근 …)로 바꿨다가 되돌렸다 — 종합 실적 담당사원은 직원(로그인 사용자) 기준이다. docs/sql/20261111_purchase_mgr_restore.sql) */
				dto.setMgrCd(poStr(mst.get("mgrCd")));       dto.setMgrNm(poStr(mst.get("mgrNm")));
				dto.setWhCd(whCd); dto.setWhNm(whNm.isEmpty() ? "물류창고" : whNm);
				dto.setPayGb(payGb.isEmpty() ? "외상" : payGb); dto.setPayAmt(0d);
				dto.setPoSeq(poSeq);
				java.util.List<egovframework.konet.user.model.PurchaseDtlDTO> dl = new java.util.ArrayList<egovframework.konet.user.model.PurchaseDtlDTO>();
				java.util.List<String> codes = new java.util.ArrayList<String>();
				double tBox = 0, tEa = 0, tQty = 0, tSup = 0, tVat = 0, tTot = 0, tDc = 0;
				boolean partial = false;
				Map<String,Double> packCache = new HashMap<String,Double>();
				for (Map<String,Object> it : items) {
					long dseq = poLongOf(it.get("poDtlSeq"));
					double pack = poNum(it.get("packQty")); if (pack <= 0) pack = 1;
					/* ★상품마스터 입수 적용 (2026-11-11 사용자 「발주서를 매입전환했을 때 입수 기능이 적용 안 된다」) —
					   발주 줄은 발주 때의 입수(대개 1)를 들고 있어, 그 뒤 마스터 입수를 1 → 1,000 으로 고쳐도 전환 전표가 「100박스 = 100개」로 들어갔다
					   (매입등록 화면의 [📦 마스터 입수로 맞추기]가 서버 전환 길에는 없었다). 마스터 입수가 1보다 크고 발주 줄과 다르면 마스터 입수로 바꾸고
					   합계수량 = BOX × 새 입수 + EA, 단가는 개당값으로 환산(단가 × 옛 입수 ÷ 새 입수 — 금액은 그대로). 마스터 입수가 1(미설정)이면 발주 줄 값을 믿는다. */
					double poPack = pack, mPack = poMasterPack(dto.getCompCd(), poStr(it.get("prodCd")), packCache);
					boolean packSync = mPack > 1 && Math.abs(mPack - poPack) > 0.0001;
					if (packSync) pack = mPack;
					double ratio = packSync ? mPack / poPack : 1d;
					double poQty = poNum(it.get("qty")) * ratio;   // 발주 수량(새 입수 기준 낱개)
					/* 이 발주 줄의 조각들 — {box, ea, qty} + 창고 (2026-12-16). 조각이 하나면 종전과 같다 */
					java.util.List<double[]> parts = new java.util.ArrayList<double[]>();
					java.util.List<String> partWh = new java.util.ArrayList<String>();
					double lineQty = 0;
					if (explicit) {
						java.util.List<Map<String,Object>> wl = want.get(dseq); if (wl == null) continue;
						for (Map<String,Object> w : wl) {
							double b = poNum(w.get("boxQty")), e2 = poNum(w.get("eaQty")), q = poNum(w.get("qty"));
							if (b > 0 || e2 > 0) q = b * pack + e2;          // 화면은 발주 입수로 셌으므로 새 입수로 다시 센다
							else if (q > 0) q = q * ratio;
							if (q <= 0) continue;
							String lw = lwOk ? poStr(w.get("whCd")).trim() : "";
							if (!lw.isEmpty()) {
								if (whSet == null) { whSet = new java.util.HashSet<String>(); for (Map<String,Object> ww : svc.selectWhList(String.valueOf(session.getAttribute("s_comp_cd")), false)) if (ww != null && ww.get("whCd") != null) whSet.add(String.valueOf(ww.get("whCd"))); }
								if (!lw.matches("[A-Z0-9_]{1,20}") || !whSet.contains(lw)) return ResponseEntity.status(400).body("줄의 창고가 올바르지 않습니다 — " + poStr(it.get("prodCd")) + " : " + lw);
							}
							parts.add(new double[]{ b, e2, q }); partWh.add(lw); lineQty += q;
						}
					} else {
						double q = poNum(it.get("remainQty")) * ratio; if (q <= 0) continue;
						double b = Math.floor(q / pack);
						parts.add(new double[]{ b, q - b * pack, q }); partWh.add(""); lineQty = q;
					}
					if (lineQty <= 0) continue;
					usedLines++;
					if (lineQty < poQty - 0.0001) partial = true;
					for (int pi = 0; pi < parts.size(); pi++) {
					double box = parts.get(pi)[0], ea = parts.get(pi)[1], qty = parts.get(pi)[2];
					double unit = poNum(it.get("unitPrice"));
					if (packSync) unit = Math.round(unit / ratio * 100d) / 100d;   // 상자당 → 개당
					double amt = Math.round(qty * unit);
					double dc = poQty > 0 ? Math.round(poNum(it.get("dcAmt")) * qty / poQty) : 0;   // 발주 줄 DC 를 수량 비율로
					double supply = amt - dc;
					String tg = poStr(it.get("taxGb")).toUpperCase();
					boolean taxFree = tg.equals("F") || tg.equals("N") || tg.contains("면세") || tg.contains("FREE")
					               || (poNum(it.get("vatAmt")) <= 0 && poNum(it.get("supplyAmt")) > 0)   // 발주 줄에 부가세가 0 이면 면세 품목
					               || "면세".equals(venVat);
					double vat;
					if (taxFree)                 { vat = 0; }
					else if ("포함".equals(venVat)) { double base = supply; supply = Math.round(base / 1.1); vat = base - supply; }   // 매입금액 = 금액 − DC 그대로
					else                         { vat = Math.round(supply * 0.1); }
					double tot = supply + vat;
					egovframework.konet.user.model.PurchaseDtlDTO d = new egovframework.konet.user.model.PurchaseDtlDTO();
					d.setCompCd(dto.getCompCd());
					Object ps = it.get("prodSeq"); d.setProdSeq(ps == null ? null : Long.valueOf(String.valueOf(ps).split("[.]")[0]));
					d.setProdCd(poStr(it.get("prodCd"))); d.setProdNm(poStr(it.get("prodNm"))); d.setSpec(poStr(it.get("spec")));
					d.setPackQty(pack); d.setBoxQty(box); d.setEaQty(ea); d.setQty(qty);
					d.setUnitPrice(unit); d.setAmt(amt); d.setDcAmt(dc); d.setSupplyAmt(supply); d.setVatAmt(vat); d.setTotAmt(tot);
					d.setServiceQty(pi == 0 && lineQty >= poQty - 0.0001 ? poNum(it.get("serviceQty")) * ratio : 0d);   // 서비스 수량은 전량 입고 때만 따라간다(새 입수 기준)
					d.setRemark(poStr(it.get("remark")) + (packSync ? ((poStr(it.get("remark")).isEmpty() ? "" : " · ") + "입수 " + poFmt(poPack) + "→" + poFmt(mPack) + " 마스터 적용(단가 개당 환산)") : ""));
					d.setTrxGb("매입"); d.setEventYn("N");
					d.setPoSeq(poSeq); d.setPoDtlSeq(dseq > 0 ? dseq : null);
					d.setWhCd(partWh.get(pi).isEmpty() ? null : partWh.get(pi));   // 줄 창고 (2026-12-16) — 없으면 전표 창고
					dl.add(d); codes.add(d.getProdCd());
					tBox += box; tEa += ea; tQty += qty; tSup += supply; tVat += vat; tTot += tot; tDc += dc;
					}   // 조각
				}
				if (dl.isEmpty()) return ResponseEntity.status(400).body(explicit
					? "이번에 들어온 수량이 없습니다 — 「이번 입고」에 수량을 넣으세요."
					: "잔량이 없습니다 — 이미 전부 입고된 발주서입니다. 추가로 들어온 것이 있으면 「이번 입고」에 수량을 넣으세요.");
				dto.setTotBoxQty(tBox); dto.setTotEaQty(tEa); dto.setTotQty(tQty);
				dto.setSupplyAmt(tSup); dto.setVatAmt(tVat); dto.setTotAmt(tTot); dto.setDcAmt(tDc);
				String poNo = poStr(mst.get("poDt")) + "-" + poStr(mst.get("poNo"));
				String rm = poStr(mst.get("remark"));
				dto.setRemark("발주서 " + poNo + " 전환" + (partial || usedLines < items.size() ? "(일부)" : "") + (rm.isEmpty() ? "" : " · " + rm));
				dto.setItems(dl);
				String subMsg = subCodeBlockMsg(dto, session);
				if (subMsg != null) return ResponseEntity.status(409).body(subMsg);
				String stopMsg = stopBlockMsg(codes, dto.getPurchDt(), session);
				if (stopMsg != null) return ResponseEntity.status(409).body(stopMsg);
				/* ★로그인 관문 (2026-10-19 사용자 「등록자가 없는데 확인해 주세요」) — 세션이 죽은(재배포·만료) 채 열려 있던 화면이 저장을 보내면
				   종전엔 COMP_CD 기본값·REG_USER 빈칸으로 «그냥 저장»됐다(2026-09-08~17 전표 21건). 세션에 회사·사용자가 없으면 저장하지 않는다. */
				if (session.getAttribute("s_comp_cd") == null || session.getAttribute("s_user_id") == null)
					return ResponseEntity.status(401).body("로그인이 끊겼습니다 — 다시 로그인한 뒤 저장해 주세요. (입력한 내용은 화면에 남아 있습니다)");
				dto.setCompCd(String.valueOf(session.getAttribute("s_comp_cd")));
				String u = String.valueOf(session.getAttribute("s_user_id"));
				dto.setRegUser(u); dto.setUpdUser(u); dto.setRegIp(request.getRemoteAddr()); dto.setUpdIp(request.getRemoteAddr());
				int n = svc.savePurchase(dto);
				if (!poStr(body.get("dlvTo")).trim().isEmpty()) slipDlvFail("P", dto.getPurchSeq(), poStr(body.get("dlvTo")), session);   // 매입전환에서 고른 기타입고처를 전표에도 (2026-12-29)
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("poSeq", poSeq); q.put("purchSeq", dto.getPurchSeq()); q.put("regUser", u);
				svc.updatePoPurchSeq(q);   // 「마지막으로 만든 전표」 — 목록·상태 띠 표시용(입고·잔량은 명세 연결로 센다)
				return ResponseEntity.ok("{\"rows\":" + n + ",\"purchSeq\":" + dto.getPurchSeq() + ",\"purchNo\":\"" + dto.getPurchNo() + "\",\"qty\":" + tQty + "}");
			} catch (Exception e) {
				log.error(" poToPurchase ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}
		/** 상품마스터 입수수량 — 매입전환이 발주 줄 입수 대신 쓴다(2026-11-11). 못 찾으면 0 */
		private double poMasterPack(String compCd, String prodCd, Map<String,Double> cache) {
			if (prodCd == null || prodCd.isEmpty()) return 0d;
			if (cache.containsKey(prodCd)) return cache.get(prodCd);
			double v = 0d;
			try {
				egovframework.konet.user.model.ProdDTO q = new egovframework.konet.user.model.ProdDTO();
				q.setCompCd(compCd); q.setFindData(prodCd);
				for (egovframework.konet.user.model.ProdDTO x : svc.selectProdList(q)) {
					if (prodCd.equals(x.getProdCd())) { v = x.getPackQty() == null ? 0d : x.getPackQty().doubleValue(); break; }
				}
			} catch (Exception e) { log.error(" poMasterPack WARN : " + e.getMessage()); }
			cache.put(prodCd, v);
			return v;
		}
		private static String poFmt(double v) { return (v == Math.floor(v)) ? String.valueOf((long) v) : String.valueOf(v); }
		private static long poLongOf(Object o) { if (o == null) return 0; try { return Long.parseLong(String.valueOf(o).trim().split("[.]")[0]); } catch (Exception e) { return 0; } }
		/** JSON 문자열 값 이스케이프(따옴표·역슬래시·제어문자) — 응답을 손으로 짤 때 */
		private static String poJs(Object o) {
			String s = o == null ? "" : String.valueOf(o); StringBuilder b = new StringBuilder(s.length() + 8);
			for (int i = 0; i < s.length(); i++) { char c = s.charAt(i);
				if (c == '"' || c == '\\') b.append('\\').append(c);
				else if (c < 0x20) b.append(String.format("\\u%04x", (int) c));
				else b.append(c); }
			return b.toString();
		}
		/** 품목별 미입고(잔량 합 = 입고예정) — 발주서 「미입고」 칸·재고현황 「입고예정」 (2026-09-16 P1-b) */
		@RequestMapping(value="/mangr/poRemainByProd.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poRemainByProd(HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectPoRemainByProd(p));
			return res;
		}
		/** 품목 × 입고 창고 별 입고예정 (2026-12-16 「본사 재고에 입고예정도 반영해줘요」) — 창고별 재고현황의 본사 재고가 쓴다.
		 *  발주서 입고 창고 칸(TBL_PO_MST.WH_CD)이 없는 DB 면 ok='N' — 화면은 전부 «창고 정하지 않음»(= 기본창고)으로 본다. */
		/* 한 품목의 미입고 발주 줄 (2026-12-21 업무 알림판 말풍선 — 다른 발주 몫의 발주일·번호·입고 수량) */
		@RequestMapping(value="/mangr/poRemainLines.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poRemainLines(@RequestParam(value="prodCd", required=false) String prodCd, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd")); p.put("prodCd", prodCd == null ? "" : prodCd.trim());   /* 비면 전 품목 */
			Map<String,Object> res = new HashMap<String,Object>();
			try { res.put("data", svc.selectPoRemainLines(p)); res.put("ok", "Y"); }
			catch (Exception e) { res.put("data", new java.util.ArrayList<Object>()); res.put("ok", "N"); }
			return res;
		}
		@RequestMapping(value="/mangr/poRemainByProdWh.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poRemainByProdWh(HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			try { res.put("data", svc.selectPoRemainByProdWh(p)); res.put("ok", "Y"); }
			catch (Exception e) { res.put("data", new java.util.ArrayList<Object>()); res.put("ok", "N"); }
			return res;
		}
		/* ===== 진행 현황 (2026-10-06) — 정보 현황 ▸ 진행 현황 =====================================
		   ①발주 : 발주목록 등록 → 발주서 등록 → 매입전환   ②견적 : 작성 → 제출 → 채택 → 판매등록
		   화면 하나(mangr/pipeline.jsp)가 집계·단계목록 둘을 쓴다. 조회 전용.
	   ★로그인 확인 (2026-10-14 사용자 「pipelineStat 도 로그인 체크 추가」) — 종전엔 화면(pipeline.do)만 막고 자료 둘은 안 막아,
	     세션 없이 주소만 치면 회사코드 없이(= 전 회사) 집계·목록이 나왔다. 업무 진행 상황(pipelineWork)과 같은 응답으로 막는다. */
		@RequestMapping(value="/mangr/pipeline.do")
		public String pipeline(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/pipeline";
		}
		@RequestMapping(value="/mangr/pipelineStat.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> pipelineStat(@RequestParam(value="frDt", required=false) String frDt,
		                                       @RequestParam(value="toDt", required=false) String toDt,
		                                       HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { Map<String,Object> r = new HashMap<String,Object>(); r.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return r; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd"));
			p.put("frDt", str(frDt)); p.put("toDt", str(toDt));
			return svc.selectPipeline(p);
		}
		@RequestMapping(value="/mangr/pipelineList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> pipelineList(@RequestParam(value="stage", required=false) String stage,
		                                       @RequestParam(value="frDt", required=false) String frDt,
		                                       @RequestParam(value="toDt", required=false) String toDt,
		                                       HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { Map<String,Object> r = new HashMap<String,Object>(); r.put("data", new java.util.ArrayList<Object>()); r.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return r; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd"));
			p.put("stage", str(stage) == null ? "" : str(stage).toUpperCase());
			p.put("frDt", str(frDt)); p.put("toDt", str(toDt));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectPipelineList(p));
			return res;
		}
		/* 업무 진행 상황 (2026-10-14 「경영자가 보아야 할 내용 위주로」 → 「업무 진행 상황 위주로」) — 진행 현황 맨 위. 셈은 서비스 selectPipelineWork 머리말. 조회 전용 */
		@RequestMapping(value="/mangr/pipelineWork.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> pipelineWork(HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { Map<String,Object> r = new HashMap<String,Object>(); r.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return r; }
			return svc.selectPipelineWork(String.valueOf(session.getAttribute("s_comp_cd")));
		}
		/* 매입분 반품 원천 (2026-10-16 「매입한 내역을 불러와서 … 반품 수량만 입력」) — 매입등록 [↩ 매입분 반품] 창. {vendorCd, fromDt, toDt} → {data:[…]}. 조회 전용 */
		@RequestMapping(value="/mangr/purchaseRtnSrc.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseRtnSrc(@RequestParam(value="vendorCd", required=false) String vendorCd,
		                                          @RequestParam(value="fromDt", required=false) String fromDt,
		                                          @RequestParam(value="toDt", required=false) String toDt, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", new java.util.ArrayList<Object>());
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String v = vendorCd == null ? "" : vendorCd.trim(), f = fromDt == null ? "" : fromDt.trim(), t = toDt == null ? "" : toDt.trim();
				if (v.isEmpty()) { res.put("error", "거래처를 먼저 고르세요."); return res; }
				if (!f.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}") || !t.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}")) { res.put("error", "조회 기간을 넣어 주세요."); return res; }
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("vendorCd", v); q.put("fromDt", f); q.put("toDt", t);
				res.put("data", svc.selectPurchaseRtnSrc(q));
			} catch (Exception e) { log.error(" purchaseRtnSrc ERROR : " + e.getMessage()); res.put("error", "조회하지 못했습니다."); }
			return res;
		}
		/* 업무 진행 상황 ① 출고(이전·당일 납기수량) — 따로 받는다(같은 날 「속도가 너무 느립니다」 : 화면이 위와 동시에 부른다) */
		@RequestMapping(value="/mangr/pipelineWorkShip.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> pipelineWorkShip(HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { Map<String,Object> r = new HashMap<String,Object>(); r.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return r; }
			return svc.selectPipelineWorkShip(String.valueOf(session.getAttribute("s_comp_cd")));
		}
		/** 판매 등록 [📄 견적서에서 가져오기] — 채택된 견적 목록. 품목은 기존 견적 상세(quoteDetail)를 그대로 쓴다 */
		@RequestMapping(value="/mangr/quoteAdoptList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> quoteAdoptList(@RequestParam(value="findData", required=false) String findData,
		                                         HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd"));
			p.put("findData", str(findData));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectQuoteAdoptList(p));
			return res;
		}
		/** 적정재고 미달 = 추천 발주 (2026-09-16 P1-c 후반, 프로그램 목적 ①의 반대쪽 「떨어졌는데 발주를 안 하는」).
		    마스터 기준이라 원장에 기록이 없는 품목도 나온다. 화면 = 발주서 [⚠ 추천 발주] · 재고현황 요약 줄. */
		@RequestMapping(value="/prod/safeStockShort.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> safeStockShort(HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectSafeStockShort(p));
			return res;
		}
		/** 적정재고 자동 산출 제안 (2026-09-17, 설계 docs/설계_적정재고_자동산출_2026-09-17.md) — 조건이 비면 회사 설정값. 적용은 safeStockBulk(src='A') */
		@RequestMapping(value="/prod/safeStockSuggest.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> safeStockSuggest(@RequestParam(value="window", required=false) Integer window, @RequestParam(value="lead", required=false) Integer lead,
		                                           @RequestParam(value="buf", required=false) Integer buf, @RequestParam(value="minDays", required=false) Integer minDays,
		                                           HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { Map<String,Object> e = new HashMap<String,Object>(); e.put("data", new java.util.ArrayList<Object>()); e.put("error", "로그인이 필요합니다."); return e; }
			return svc.selectSafeStockSuggest(String.valueOf(session.getAttribute("s_comp_cd")), window, lead, buf, minDays);
		}
		/** 적정재고 일괄 입력 (2026-09-16 결정 ⑥) — 상품코드관리에서 「품목코드 적정재고」 두 열을 붙여넣는다.
		    없는 코드는 세어서 알려 주고 나머지는 그대로 넣는다(막지 않는다). */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/prod/safeStockBulk.do", method = RequestMethod.POST)
		public ResponseEntity<String> safeStockBulk(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				Object o = body.get("rows");
				if (!(o instanceof java.util.List)) return ResponseEntity.status(400).body("보낼 줄이 없습니다.");
				java.util.List<Map<String,Object>> rows = (java.util.List<Map<String,Object>>) o;
				if (rows.size() > 5000) return ResponseEntity.status(400).body("한 번에 5,000줄까지만 넣을 수 있습니다.");
				Map<String,Object> r = svc.saveSafeStockBulk(rows, String.valueOf(session.getAttribute("s_comp_cd")), String.valueOf(session.getAttribute("s_user_id")));
				return ResponseEntity.ok(new com.fasterxml.jackson.databind.ObjectMapper().writeValueAsString(r));
			} catch (Exception e) { log.error(" safeStockBulk ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* ★본사 적정재고 (2026-12-16 사용자 「전체 적정재고, 본사 적정재고」) — TBL_PROD_MST.SAFE_STOCK_HQ. 창고별 재고현황이 쓴다.
		   · safeHqMap  : 코드 → 본사 적정재고. 칸이 없으면(DDL docs/sql/20261216_safe_stock_hq.sql 전) ok=N · 빈 표 — 화면이 본사 칸을 감춘다
		   · safeHqSave : {rows:[{prodCd, safeHq}]} — 0 은 지움. 상품마스터에 없는 코드는 miss 로 돌려준다(전체 적정재고 일괄과 같은 모양) */
		@RequestMapping(value="/prod/safeHqMap.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> safeHqMap(HttpSession session) {
			Map<String,Object> r = new HashMap<String,Object>(); Map<String,Object> m = new HashMap<String,Object>();
			r.put("data", m); r.put("ok", "N");
			if (session.getAttribute("s_comp_cd") == null) { r.put("login", "N"); return r; }
			try {
				Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
				Map<String,Object> sa = new HashMap<String,Object>(); r.put("safe", sa);   /* 전체 적정(상품코드 적정재고) 도 함께 — 알림판 창고별재고 말풍선 (2026-12-21) */
				for (Map<String,Object> x : svc.selectSafeHqMap(p)) { if (x == null || x.get("prodCd") == null) continue; String k = String.valueOf(x.get("prodCd"));
					if (x.get("safeHq") != null && new java.math.BigDecimal(String.valueOf(x.get("safeHq"))).signum() > 0) m.put(k, x.get("safeHq"));
					if (x.get("safeAll") != null && new java.math.BigDecimal(String.valueOf(x.get("safeAll"))).signum() > 0) sa.put(k, x.get("safeAll")); }
				r.put("ok", "Y");
			} catch (Exception e) { log.error(" safeHqMap ERROR (DDL 20261216_safe_stock_hq.sql 실행 전이면 정상) : " + e.getMessage()); }
			return r;
		}
		@RequestMapping(value="/prod/safeHqSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> safeHqSave(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				Object o = body.get("rows");
				if (!(o instanceof java.util.List)) return ResponseEntity.status(400).body("보낼 줄이 없습니다.");
				java.util.List<?> rows = (java.util.List<?>) o;
				if (rows.size() > 5000) return ResponseEntity.status(400).body("한 번에 5,000줄까지만 넣을 수 있습니다.");
				String comp = String.valueOf(session.getAttribute("s_comp_cd")), user = String.valueOf(session.getAttribute("s_user_id"));
				int done = 0; java.util.List<String> miss = new java.util.ArrayList<String>();
				for (Object ro : rows) {
					if (!(ro instanceof Map)) continue;
					Map<?,?> x = (Map<?,?>) ro;
					String cd = x.get("prodCd") == null ? "" : String.valueOf(x.get("prodCd")).trim();
					if (cd.isEmpty()) continue;
					long q; try { q = Math.round(Double.parseDouble(String.valueOf(x.get("safeHq")).replace(",", "").trim())); } catch (Exception ne) { return ResponseEntity.status(400).body("수량이 숫자가 아닙니다 — " + cd); }
					if (q < 0 || q > 99999999L) return ResponseEntity.status(400).body("수량이 올바르지 않습니다 — " + cd + " : " + q);
					Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", comp); p.put("prodCd", cd); p.put("safeHq", (int) q); p.put("regUser", user);
					if (svc.updateSafeStockHq(p) > 0) done++; else miss.add(cd);
				}
				Map<String,Object> r = new HashMap<String,Object>(); r.put("done", done); r.put("miss", miss);
				return ResponseEntity.ok(new com.fasterxml.jackson.databind.ObjectMapper().writeValueAsString(r));
			} catch (Exception e) {
				log.error(" safeHqSave ERROR (DDL 20261216_safe_stock_hq.sql 실행 전이면 정상) : " + e.getMessage());
				return ResponseEntity.status(500).body("본사 적정재고를 저장하지 못했습니다 — DB 스크립트(20261216_safe_stock_hq.sql) 실행이 필요할 수 있습니다.");
			}
		}
		/** 거래처별 매입가 비교 (2026-09-16 P2-a, 프로그램 목적 ③) — 화면 + 자료. months 가 0/없음이면 전체 기간 */
		@RequestMapping(value="/mangr/vendorPriceCmp.do")
		public String vendorPriceCmp(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/vendorPriceCmp";
		}
		@RequestMapping(value="/mangr/vendorPriceCmpList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> vendorPriceCmpList(@RequestParam(value="findData", required=false) String findData,
		                                             @RequestParam(value="months", required=false) Integer months,
		                                             @RequestParam(value="vendorCd", required=false) String vendorCd, HttpSession session) throws Exception {
			String fromDt = "";
			if (months != null && months > 0) {
				java.util.Calendar c = java.util.Calendar.getInstance(); c.add(java.util.Calendar.MONTH, -months);
				fromDt = new java.text.SimpleDateFormat("yyyyMMdd").format(c.getTime());
			}
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("findData", findData); p.put("fromDt", fromDt); p.put("vendorCd", vendorCd); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectVendorPriceCmp(p)); res.put("fromDt", fromDt);
			return res;
		}
		/** 잔량 남은 발주 줄 — 매입등록 [발주분] 팝업 (2026-09-16 P1-b 2단계). vendorCd 가 오면 그 거래처 발주만 */
		@RequestMapping(value="/mangr/poOpenLines.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poOpenLines(@RequestParam(value="vendorCd", required=false) String vendorCd, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("vendorCd", vendorCd); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			java.util.List<Map<String,Object>> rows = svc.selectPoOpenLines(p);
			/* 입고예정일 (2026-12-09 사용자 「매입 등록 발주분 창에도 입고예정일 칸 넣어줘」) — 줄마다 지금 예정일(dueDt : 줄에 따로 적은 날, 없으면 머리 예정일)을 끼운다.
			   예정일 칸을 보는 문장은 따로 떼어 try — 실패해도 발주분 창은 날짜 없이 종전대로 뜬다 */
			try {
				if (rows != null && !rows.isEmpty()) {
					Map<String,String> due = new HashMap<String,String>();
					for (Map<String,Object> d : svc.selectPoOpenLineDue(p)) {
						if (d == null || d.get("dueDt") == null) continue;
						String v = String.valueOf(d.get("dueDt")).trim(); if (v.length() == 8) due.put(String.valueOf(poLongOf(d.get("poDtlSeq"))), v);
					}
					if (!due.isEmpty()) for (Map<String,Object> r : rows) { if (r == null) continue; String v = due.get(String.valueOf(poLongOf(r.get("poDtlSeq")))); if (v != null) r.put("dueDt", v); }
				}
			} catch (Exception e) { log.error(" poOpenLines dueDt ERROR : " + e.getMessage()); }
			res.put("data", rows);
			return res;
		}
		/** 이 발주서를 보고 있는 매입전표들 — 삭제 확인창이 보여 준다(막지 않는다) */
		@RequestMapping(value="/mangr/poLinkedPurch.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poLinkedPurch(@RequestParam("poSeq") long poSeq, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("poSeq", poSeq); p.put("compCd", session.getAttribute("s_comp_cd"));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectPoLinkedPurch(p));
			return res;
		}
		/** 발주 줄 마감(더 안 온다)/해제 — 잔량을 미입고에서 뺀다. 상태 중 사람이 저장하는 유일한 것 */
		@RequestMapping(value="/mangr/poLineClose.do", method = RequestMethod.POST)
		public ResponseEntity<String> poLineClose(@RequestParam("poDtlSeq") long poDtlSeq, @RequestParam("closeYn") String closeYn,
		                                          @RequestParam(value="closeRmk", required=false) String closeRmk, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("poDtlSeq", poDtlSeq); p.put("closeYn", "Y".equalsIgnoreCase(closeYn) ? "Y" : "N"); p.put("closeRmk", closeRmk); p.put("compCd", session.getAttribute("s_comp_cd"));
				int n = svc.updatePoLineClose(p);
				if (n == 0) return ResponseEntity.status(404).body("발주 줄을 찾을 수 없습니다(다른 회사 것이거나 지워진 줄).");
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" poLineClose ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/** 줄 입고예정일만 적는다 (2026-12-09) — 매입전환 창에서 «이번에 다 안 들어온 줄»의 다음 예정일을 받는다(발주서를 통째로 다시 저장하지 않고).
		 *  body = { poSeq, items:[{ poDtlSeq, dueDt }] } · dueDt 빈 글 = 그 줄 날짜를 지워 머리 예정일을 따르게. 머리 예정일과 같은 날도 빈 글로 적는다.
		 *  회사는 세션 것만(SQL 이 COMP_CD 를 건다). 응답은 Map(이 앱의 응답 변환기는 Jackson 하나). 칸이 없으면(DDL 전) result FAIL */
		@RequestMapping(value="/mangr/poLineDue.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> poLineDue(@RequestBody Map<String,Object> body, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("result", "FAIL");
			if (session.getAttribute("s_comp_cd") == null) { res.put("msg", "로그인이 필요합니다."); return res; }
			try {
				long poSeq = poLongOf(body.get("poSeq"));
				Object io = body.get("items");
				if (poSeq <= 0 || !(io instanceof java.util.List)) { res.put("msg", "발주서 번호가 없습니다."); return res; }
				Map<String,Object> p = new HashMap<String,Object>(); p.put("poSeq", poSeq); p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
				Map<String,Object> mst = svc.selectPoMst(p);
				if (mst == null) { res.put("msg", "발주서를 찾을 수 없습니다."); return res; }
				java.util.List<Map<String,Object>> one = new java.util.ArrayList<Map<String,Object>>(); one.add(mst); poDueFill(one, p);
				String poDt8 = poStr(mst.get("poDt")).replaceAll("[^0-9]", ""), hd = poStr(mst.get("dueDt")).replaceAll("[^0-9]", "");
				java.util.List<Map<String,Object>> todo = new java.util.ArrayList<Map<String,Object>>();
				for (Object o : (java.util.List<?>) io) {
					if (!(o instanceof Map)) continue;
					Map<?,?> im = (Map<?,?>) o;
					long k = poLongOf(im.get("poDtlSeq")); if (k <= 0) continue;
					String v = poDue8(im.get("dueDt"));
					if (v == null) { res.put("msg", "입고예정일이 올바르지 않습니다."); return res; }
					if (v.length() == 8 && poDt8.length() == 8 && v.compareTo(poDt8) < 0) { res.put("msg", "입고예정일이 발주일자보다 빠릅니다."); return res; }
					if (v.equals(hd)) v = "";
					Map<String,Object> lp = new HashMap<String,Object>(); lp.put("poSeq", poSeq); lp.put("poDtlSeq", k); lp.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); lp.put("dueDt", v);
					todo.add(lp);
				}
				int n = 0;
				for (Map<String,Object> lp : todo) n += svc.updatePoDtlDueBySeq(lp);
				res.put("result", "OK"); res.put("n", n);
			} catch (Exception e) {
				log.error(" poLineDue ERROR (DDL 20261209_po_dtl_due_dt.sql 실행 전이면 정상) : " + e.getMessage());
				res.put("msg", "줄 입고예정일을 저장하지 못했습니다 — DB 에 칸이 아직 없으면 20261209_po_dtl_due_dt.sql 실행이 필요합니다.");
			}
			return res;
		}
		private static void poFillDefault(Map<String,Object> m, String key, String prop) {
			String d = poPropOf("company", prop); if (d.length() > 0) m.put(key, d);   // 설정값이 있으면 우선
		}
		private static String poStr(Object o) { return o == null ? "" : String.valueOf(o).trim(); }
		private static Double poNum(Object o) {
			if (o == null) return 0d;
			try { return Double.parseDouble(String.valueOf(o).replace(",", "").trim()); } catch (Exception e) { return 0d; }
		}
		@RequestMapping(value="/shipout/parcelOut.do")
		public String parcelOut(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/parcelOut";
		}
		@RequestMapping(value="/shipout/parcelList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> parcelList(@RequestParam(value="frDt", required=false) String frDt,
		                                     @RequestParam(value="toDt", required=false) String toDt,
		                                     @RequestParam(value="outDt", required=false) String outDt,
		                                     HttpSession session) throws Exception {
			/* 출고일자 기간 (2026-08-06). 옛 호출(outDt 하나)도 그대로 받도록 남겨 둔다 */
			if (frDt == null || frDt.trim().isEmpty()) frDt = outDt;
			if (toDt == null || toDt.trim().isEmpty()) toDt = (outDt != null ? outDt : frDt);
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("frDt", frDt);
			p.put("toDt", toDt);
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectParcelOutList(p));
			return response;
		}

		/* ================= 거래처관리 (사업장 TBL_BIZI_MST) ================= */
		@RequestMapping(value="/mangr/clientMng.do")
		public String clientMng(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/clientMng";
		}
		@RequestMapping(value="/mangr/clientList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> clientList(@ModelAttribute("DTO") egovframework.konet.user.model.BiziDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectBiziList(dto));
			return response;
		}
		@RequestMapping(value="/mangr/clientInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> clientInsert(@RequestBody egovframework.konet.user.model.BiziDTO dto, HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getBizCd()==null || dto.getBizCd().trim().isEmpty()) return ResponseEntity.status(400).body("사업장코드 필요");
				if (svc.biziDupChk(dto) > 0) return ResponseEntity.status(409).body("이미 존재하는 사업장코드입니다: "+dto.getBizCd());
				dto.setRegUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setRegIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.insertBizi(dto)));
			} catch (Exception e) { log.error(" clientInsert ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/mangr/clientUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> clientUpdate(@RequestBody egovframework.konet.user.model.BiziDTO dto, HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getBizCd()==null || dto.getBizCd().trim().isEmpty()) return ResponseEntity.status(400).body("사업장코드 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.updateBizi(dto)));
			} catch (Exception e) { log.error(" clientUpdate ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/mangr/clientDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> clientDelete(@RequestBody egovframework.konet.user.model.BiziDTO dto, HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getBizCd()==null || dto.getBizCd().trim().isEmpty()) return ResponseEntity.status(400).body("사업장코드 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteBizi(dto)));
			} catch (Exception e) { log.error(" clientDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ── 사업장 공통 매칭코드 (2026-08-28) ─────────────────────────────────────
		     선택한 사업장들을 하나의 코드/이름으로 묶는다. 매칭코드를 비워 보내면 <해제>다.
		     ★DDL 먼저 : docs/sql/20260828_bizi_match_cd.sql
		     ★지금은 거래처관리 화면 전용 — 출고현황표 묶음에는 쓰지 않는다. */
		@RequestMapping(value="/mangr/clientMatchNext.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> clientMatchNext(HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			egovframework.konet.user.model.BiziDTO dto = new egovframework.konet.user.model.BiziDTO();
			int no = svc.biziMatchNextNo(dto);
			res.put("matchCd", String.format("M%04d", no));
			return res;
		}
		@RequestMapping(value="/mangr/clientMatchSet.do", method = RequestMethod.POST)
		public ResponseEntity<String> clientMatchSet(@RequestBody egovframework.konet.user.model.BiziDTO dto,
		                                            HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getBizCds()==null || dto.getBizCds().isEmpty()) return ResponseEntity.status(400).body("사업장을 하나 이상 고르세요");
				/* 한 문장에 담을 수 있는 파라미터에 한계가 있어 300개씩 나눠 돌린다 —
				   1,575건 전부를 한 번에 고를 수도 있다. */
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):""));
				dto.setUpdIp(request.getRemoteAddr());
				java.util.List<String> all = dto.getBizCds();
				int n = 0;
				final int CHUNK = 300;
				for (int i = 0; i < all.size(); i += CHUNK) {
					dto.setBizCds(all.subList(i, Math.min(i + CHUNK, all.size())));
					n += svc.updateBiziMatch(dto);
				}
				dto.setBizCds(all);
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" clientMatchSet ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= 매입등록 (TBL_PURCHASE_MST/DTL) — 2026-07-25 ================= */
		@RequestMapping(value="/mangr/purchaseReg.do")
		public String purchaseReg(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/purchaseReg";
		}
		@RequestMapping(value="/mangr/purchaseList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseList(@ModelAttribute("DTO") egovframework.konet.user.model.PurchaseDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			java.util.List<egovframework.konet.user.model.PurchaseDTO> rows = svc.selectPurchaseList(dto);
			Map<String,String> dm = slipDlvMap("P", null, session);   // 기타입고처 (2026-12-29)
			if (!dm.isEmpty() && rows != null) for (egovframework.konet.user.model.PurchaseDTO r : rows) r.setDlvTo(dm.get(String.valueOf(r.getPurchSeq())));
			response.put("data", rows);
			return response;
		}
		/* 품목 매입이력 (2026-11-05 「매입등록도 같은 식으로 품목 검색」) — 품목 하나의 매입전표 줄 전부 */
		@RequestMapping(value="/mangr/purchaseHistByProd.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseHistByProd(@RequestParam("prodCd") String prodCd, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd")); p.put("prodCd", prodCd);
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", (prodCd == null || prodCd.trim().isEmpty()) ? new java.util.ArrayList<Object>() : svc.selectPurchaseHistByProd(p));
			return res;
		}
		@RequestMapping(value="/mangr/purchaseDetail.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseDetail(@ModelAttribute("DTO") egovframework.konet.user.model.PurchaseDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			egovframework.konet.user.model.PurchaseDTO one = svc.selectPurchaseOne(dto);
			if (one != null) one.setDlvTo(slipDlvMap("P", one.getPurchSeq(), session).get(String.valueOf(one.getPurchSeq())));   // 기타입고처 (2026-12-29)
			response.put("data", one);
			response.put("lineWhOk", svc.purchLineWhOk() ? "Y" : "N");   // 줄별 창고 칸이 있는 DB 인지 — 화면이 「창고」 칸을 열지 정한다 (2026-12-16)
			return response;
		}
		/* 매입 줄별 창고를 쓸 수 있는지 (2026-12-16) — 새 전표는 purchaseDetail 을 안 부르므로 화면이 처음에 한 번 묻는다 */
		@RequestMapping(value="/mangr/purchaseLineWhOk.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseLineWhOk(HttpSession session) {
			Map<String,Object> r = new HashMap<String,Object>();
			r.put("ok", session.getAttribute("s_comp_cd") != null && svc.purchLineWhOk() ? "Y" : "N");
			return r;
		}
		@RequestMapping(value="/mangr/purchaseNextNo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseNextNo(@ModelAttribute("DTO") egovframework.konet.user.model.PurchaseDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectPurchaseNextNo(dto));
			return response;
		}
		/** 전표 저장 — 헤더+명세를 통째로 받는다(JSON). 신규/수정 모두 이 하나로 */
		@RequestMapping(value="/mangr/purchaseSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> purchaseSave(@RequestBody egovframework.konet.user.model.PurchaseDTO dto,
		                                           HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getPurchDt()==null || dto.getPurchDt().trim().isEmpty()) return ResponseEntity.status(400).body("매입일자를 선택하세요.");
				if (dto.getVendorCd()==null || dto.getVendorCd().trim().isEmpty()) return ResponseEntity.status(400).body("거래처를 선택하세요.");
				if (dto.getItems()==null || dto.getItems().isEmpty()) return ResponseEntity.status(400).body("상품을 한 줄 이상 입력하세요.");
				/* ★★서브코드로 매입을 잡는 것을 막는다 (2026-08-17 요청) ─────────────────────────
				   서브코드(거래처 매칭코드)는 '남의 코드'일 뿐 재고의 주인이 아니다. 그 코드로 매입이 잡히면
				   ***같은 물건의 재고가 마스터코드와 서브코드로 갈라진다.***
				   ★화면 경고만으로는 못 막는다 — 담기는 길이 여럿(상품선택·일괄담기·최근매입·전표복사)이라
				     ***저장 관문 하나에서*** 걸러야 빠짐이 없다. 화면은 이보다 먼저 안내할 뿐이다.
				   ⚠서브코드의 등록·수정은 막지 않는다(요청 그대로). 막는 것은 '매입자료로 잡는 것' 하나다.
				   ⚠판매전표(salesTrxSave)는 막지 않는다 — 거래처에 나갈 때는 그쪽 코드를 쓰는 것이 정상이다. */
				String subMsg = subCodeBlockMsg(dto, session);
				if (subMsg != null) return ResponseEntity.status(409).body(subMsg);
				/* ★거래중지 코드 차단 (2026-08-17) — 전표일자 기준 */
				java.util.List<String> pCodes = new java.util.ArrayList<String>();
				for (egovframework.konet.user.model.PurchaseDtlDTO it : dto.getItems()) pCodes.add(it.getProdCd());
				String stopMsg = stopBlockMsg(pCodes, dto.getPurchDt(), session);
				if (stopMsg != null) return ResponseEntity.status(409).body(stopMsg);
				/* ★로그인 관문 (2026-10-19 사용자 「등록자가 없는데 확인해 주세요」) — 세션이 죽은(재배포·만료) 채 열려 있던 화면이 저장을 보내면
				   종전엔 COMP_CD 기본값·REG_USER 빈칸으로 «그냥 저장»됐다(2026-09-08~17 전표 21건). 세션에 회사·사용자가 없으면 저장하지 않는다. */
				if (session.getAttribute("s_comp_cd") == null || session.getAttribute("s_user_id") == null)
					return ResponseEntity.status(401).body("로그인이 끊겼습니다 — 다시 로그인한 뒤 저장해 주세요. (입력한 내용은 화면에 남아 있습니다)");
				dto.setCompCd(String.valueOf(session.getAttribute("s_comp_cd")));
				String u = String.valueOf(session.getAttribute("s_user_id"));
				dto.setRegUser(u); dto.setUpdUser(u);
				dto.setRegIp(request.getRemoteAddr()); dto.setUpdIp(request.getRemoteAddr());
				/* ★담당자 = 저장하는 로그인 사용자 (2026-11-11 사용자 「로그인 사용자로 바꿔줘요」) — 새 전표는 세션 사용자, 고치는 전표는 null 로 넘겨 매퍼 ISNULL 이 원래 담당자를 지킨다.
				   화면이 보낸 담당자(거래처 담당자였던 값)는 쓰지 않는다 — 저장 길이 여럿(명세·일괄·카톡·엑셀 업로드)이라 관문에서 정한다. */
				if (dto.getPurchSeq() == null || dto.getPurchSeq() <= 0) { dto.setMgrCd(u); dto.setMgrNm(empUserNm(session)); } else { dto.setMgrCd(null); dto.setMgrNm(null); }
				/* ★줄별 창고 검사 (2026-12-16) — 줄에 창고가 실려 오면 창고 표에 있는 코드여야 한다(없는 코드로 원장이 적히면 어느 창고 재고인지 알 수 없다) */
				java.util.Set<String> whSet = null;
				boolean lwOk = svc.purchLineWhOk();   // 칸이 있는 DB 인지 — 저장 «앞에서»(트랜잭션 밖) 확인해 둔다. 없으면 줄 창고는 통째로 버린다(전표 창고)
				for (egovframework.konet.user.model.PurchaseDtlDTO it : dto.getItems()) {
					String lw = (!lwOk || it.getWhCd() == null) ? "" : it.getWhCd().trim();
					if (lw.isEmpty()) { it.setWhCd(null); continue; }
					if (whSet == null) { whSet = new java.util.HashSet<String>(); for (Map<String,Object> w : svc.selectWhList(dto.getCompCd(), false)) if (w != null && w.get("whCd") != null) whSet.add(String.valueOf(w.get("whCd"))); }
					if (!lw.matches("[A-Z0-9_]{1,20}") || !whSet.contains(lw)) return ResponseEntity.status(400).body("줄의 창고가 올바르지 않습니다 — " + it.getProdCd() + " : " + lw);
					it.setWhCd(lw);
				}
				int n = svc.savePurchase(dto);
				boolean dlvFail = slipDlvFail("P", dto.getPurchSeq(), dto.getDlvTo(), session);
				return ResponseEntity.ok("{\"rows\":" + n + ",\"purchSeq\":" + dto.getPurchSeq() + ",\"purchNo\":\"" + dto.getPurchNo() + "\",\"dlvFail\":" + dlvFail + "}");
			} catch (IllegalStateException e) { return ResponseEntity.status(409).body(e.getMessage()); }   // 업무 규칙 거절(날짜·번호 겹침 등) — 2026-11-16
			  catch (Exception e) { log.error(" purchaseSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/**
		 * ★거래중지된 코드가 섞였으면 막는 문구를 만든다. 없으면 null. (2026-08-17 요청)
		 *
		 * <p>거래가 붙어 <b>지울 수 없는</b> 잘못된 코드를 「거래중지」로 표시해 두면,
		 * 옛 전표·재고는 그대로 남고 <b>새 거래만</b> 여기서 막힌다.
		 * <p>⚠견주는 것은 <b>전표일자</b>다(오늘 날짜가 아니다) — 지난 일자로 넣는 전표가 실제로 있어,
		 *   오늘로 판정하면 "중지 전에 있었던 거래"까지 막아 버린다.
		 * <p>★매입·판매 <b>둘 다</b> 막는다(사용자 지시). 서브코드 차단이 매입만인 것과 다르다 —
		 *   그쪽은 "거래처 코드로 나가는 판매는 정상"이지만, 중지된 코드는 어느 쪽으로도 쓰면 안 된다.
		 */
		private String stopBlockMsg(java.util.List<String> codes, String trxDt, HttpSession session) throws Exception {
			java.util.LinkedHashSet<String> set = new java.util.LinkedHashSet<String>();
			if (codes != null) for (String c : codes) if (c != null && !c.trim().isEmpty()) set.add(c.trim());
			if (set.isEmpty() || trxDt == null || trxDt.trim().isEmpty()) return null;
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("codes", new java.util.ArrayList<String>(set));
			p.put("trxDt", trxDt);
			p.put("compCd", session.getAttribute("s_comp_cd"));
			java.util.List<egovframework.konet.user.model.ProdDTO> st = svc.selectStoppedAmong(p);
			if (st == null || st.isEmpty()) return null;
			StringBuilder sb = new StringBuilder("거래중지된 상품코드가 있어 저장할 수 없습니다.\n");
			for (egovframework.konet.user.model.ProdDTO d : st) {
				sb.append("\n· ").append(d.getProdCd()).append(" ").append(d.getProdNm()==null?"":d.getProdNm());
				sb.append("  (").append(d.getStopFrDt()).append(" 부터 중지");
				if (d.getStopMemo()!=null && !d.getStopMemo().isEmpty()) sb.append(" · ").append(d.getStopMemo());
				sb.append(")");
			}
			return sb.toString();
		}

		/**
		 * 매입 명세에 <b>서브코드</b>가 섞였으면 막는 문구를 만든다. 없으면 null.
		 *
		 * <p>★코드는 <b>한 번에</b> 물어본다 — 줄마다 조회하면 100줄짜리 전표에서 100번 돈다.
		 * <p>⚠빈 코드·중복은 미리 걸러 낸다(IN 절이 커지고 같은 답이 여러 번 온다).
		 */
		private String subCodeBlockMsg(egovframework.konet.user.model.PurchaseDTO dto, HttpSession session) throws Exception {
			java.util.LinkedHashSet<String> codes = new java.util.LinkedHashSet<String>();
			for (egovframework.konet.user.model.PurchaseDtlDTO it : dto.getItems()) {
				if (it.getProdCd() != null && !it.getProdCd().trim().isEmpty()) codes.add(it.getProdCd().trim());
			}
			if (codes.isEmpty()) return null;
			java.util.Map<String,Object> p = new HashMap<String,Object>();
			p.put("codes", new java.util.ArrayList<String>(codes));
			p.put("compCd", session.getAttribute("s_comp_cd"));   // ★Map 이라 인터셉터가 안 넣어 준다 — 직접 넣는다
			java.util.List<egovframework.konet.user.model.ExtItemDTO> subs = svc.selectSubCodesAmong(p);
			if (subs == null || subs.isEmpty()) return null;
			StringBuilder sb = new StringBuilder();
			sb.append("서브코드로는 매입을 잡을 수 없습니다. 마스터코드로 바꿔 주세요.\n");
			for (egovframework.konet.user.model.ExtItemDTO x : subs) {
				sb.append("\n· ").append(x.getExtItemCd()).append(" (서브)  →  마스터 ").append(x.getProdCd());
				if (x.getProdNm() != null && !x.getProdNm().isEmpty()) sb.append("  ").append(x.getProdNm());
			}
			return sb.toString();
		}

		/**
		 * 화면용 — 넘긴 코드 중 서브코드인 것을 마스터코드와 함께 돌려준다 (2026-08-17).
		 * 매입등록이 <b>담는 순간</b> 안내하고 [마스터코드로 바꾸기]를 권하는 데 쓴다.
		 * (막는 것은 저장 관문이고, 이것은 그보다 먼저 알려 주기 위한 것이다.)
		 */
		@RequestMapping(value="/prod/subCodeCheck.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> subCodeCheck(@RequestBody Map<String,Object> body, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Object raw = body.get("codes");
			java.util.LinkedHashSet<String> codes = new java.util.LinkedHashSet<String>();
			if (raw instanceof java.util.List) {
				for (Object o : (java.util.List<?>) raw) {
					if (o != null && !String.valueOf(o).trim().isEmpty()) codes.add(String.valueOf(o).trim());
				}
			}
			if (codes.isEmpty()) { res.put("data", new java.util.ArrayList<Object>()); return res; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("codes", new java.util.ArrayList<String>(codes));
			p.put("compCd", session.getAttribute("s_comp_cd"));
			res.put("data", svc.selectSubCodesAmong(p));
			return res;
		}

		@RequestMapping(value="/mangr/purchaseDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> purchaseDelete(@RequestBody egovframework.konet.user.model.PurchaseDTO dto,
		                                             HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getPurchSeq()==null) return ResponseEntity.status(400).body("전표 키가 필요합니다.");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):""));
				dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deletePurchase(dto)));
			} catch (Exception e) { log.error(" purchaseDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 이 매입전표의 품목 중 «전표 뒤에 재고조정을 한» 품목 (2026-11-25 「경고 넣어줘」) — 매입등록이 삭제·수량 수정 저장 전에 물어 확인창에 알린다.
		   막지 않는다 · 조회만 한다 · 회사는 세션 값만 · 실패하면 빈 목록(경고 없이 종전 흐름). 응답은 Map(String 두 겹 감싸기 함정을 피한다). */
		/* 한 품목의 «지운 매입전표» 입고 줄 (2026-11-25 「매입전표 삭제 후 재고조회 시 확인할 수 없나요」) — 품목별재고현황 ② 수불 내역 맨 위 「삭제된 입고」 줄.
		   조회만 한다 · 회사는 세션 값만 · 실패하면 빈 목록(줄만 안 보인다). */
		@RequestMapping(value="/prod/prodDelPurchList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> prodDelPurchList(@RequestParam(value="prodCd", required=false) String prodCd, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			try {
				Object sc = session.getAttribute("s_comp_cd");
				if (sc == null || prodCd == null || prodCd.trim().isEmpty()) { res.put("result", "FAIL"); return res; }
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("prodCd", prodCd.trim()); p.put("compCd", String.valueOf(sc));
				res.put("data", svc.selectProdDelPurch(p));
				/* 지운 판매전표의 출고 줄도 같은 응답에(2026-11-25) — 따로 잡는다 : 이쪽이 실패해도 지운 매입 줄은 나간다 */
				try { res.put("sales", svc.selectProdDelSales(p)); }
				catch (Exception e2) { log.error(" prodDelPurchList sales ERROR : " + e2.getMessage()); res.put("sales", new java.util.ArrayList<Object>()); }
				/* 살아 있는 전표인데 «재고 미적용»한 줄(원장 X)도 같은 응답에 (2026-11-26 「재고미적용이면 표시도 틀려야함」) — 표가 없으면 빈 목록 */
				try { res.put("off", svc.selectProdChkOff(p)); }
				catch (Exception e3) { res.put("off", new java.util.ArrayList<Object>()); }
				/* 이 화면에서 바로 [재고 미적용]/[재고 적용] (2026-11-26 「여기서 하면 직관적일 듯」) — 단추는 관리자에게만(admin) · whole = 전표 전체를 미적용한 전표 키(적용할 때 전표 전체로 보낸다) */
				res.put("admin", empAdmin(session) ? "Y" : "N");
				try { res.put("whole", svc.selectStockChkWhole(p)); }
				catch (Exception e4) { res.put("whole", new java.util.ArrayList<Object>()); }
				res.put("result", "OK");
			} catch (Exception e) { log.error(" prodDelPurchList ERROR : " + e.getMessage()); res.put("result", "FAIL"); }
			return res;
		}
		/* 지운 매입전표 되살리기 (2026-11-25 「지운 전표 되살리기도 넣어줘」) — 매입등록 품목 매입이력의 「🗑 지운 전표」 줄 [↩ 되살리기].
		   purchaseRestoreInfo : 확인창에 쓸 것(번호 겹침 · 같은 거래처·같은 금액의 살아 있는 전표 = 중복 의심 · 지운 뒤 재고조정을 한 품목). 조회만.
		   purchaseRestore     : 머리·줄을 되살리고 재고 원장을 다시 만든다(서비스 한 메서드 = 한 트랜잭션). 회사는 세션 값만. 응답은 Map. */
		/** 되살릴 품목코드 목록(본문 prodCds) — 없으면 null = 전표의 줄 전부 (2026-11-25 고른 품목만 되살리기) */
		private static java.util.List<String> prodCdsOf(Map<String,Object> body) {
			Object v = body == null ? null : body.get("prodCds");
			if (!(v instanceof java.util.Collection)) return null;
			java.util.List<String> out = new java.util.ArrayList<String>();
			for (Object o : (java.util.Collection<?>) v) { if (o != null && !String.valueOf(o).trim().isEmpty()) out.add(String.valueOf(o).trim()); }
			return out.isEmpty() ? null : out;
		}
		private static Long purchSeqOf(Map<String,Object> body) {
			try { Object ps = body == null ? null : body.get("purchSeq");
				return (ps == null || String.valueOf(ps).trim().isEmpty()) ? null : Long.valueOf(new java.math.BigDecimal(String.valueOf(ps).trim()).longValue());
			} catch (Exception e) { return null; }
		}
		@RequestMapping(value="/mangr/purchaseRestoreInfo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseRestoreInfo(@RequestBody Map<String,Object> body, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("result", "FAIL");
			try {
				Object sc = session.getAttribute("s_comp_cd"); Long seq = purchSeqOf(body);
				if (sc == null) { res.put("message", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				if (seq == null) { res.put("message", "전표 키가 필요합니다."); return res; }
				Map<String,Object> info = svc.purchaseRestoreInfo(seq, String.valueOf(sc));
				if (info == null) { res.put("message", "지운 전표를 찾지 못했습니다 — 이미 되살렸거나 없는 전표입니다."); return res; }
				res.putAll(info); res.put("result", "OK");
			} catch (Exception e) { log.error(" purchaseRestoreInfo ERROR : " + e.getMessage()); res.put("message", "전표를 읽지 못했습니다."); }
			return res;
		}
		@RequestMapping(value="/mangr/purchaseRestore.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseRestore(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("result", "FAIL");
			try {
				Object sc = session.getAttribute("s_comp_cd"); Long seq = purchSeqOf(body);
				if (sc == null) { res.put("message", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요. (되살리지 않았습니다)"); return res; }
				if (seq == null) { res.put("message", "전표 키가 필요합니다."); return res; }
				String user = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				res.putAll(svc.restorePurchase(seq, String.valueOf(sc), user, request.getRemoteAddr(), prodCdsOf(body)));
				res.put("result", "OK");
			} catch (IllegalStateException e) { res.put("message", e.getMessage());
			} catch (Exception e) { log.error(" purchaseRestore ERROR : " + e.getMessage()); res.put("message", "되살리지 못했습니다 — " + e.getMessage()); }
			return res;
		}
		/* 이 판매전표의 품목 중 «전표 뒤에 재고조정을 한» 품목 (2026-11-25 「판매전표 삭제·수정에도 같은 경고 넣어줘」) — 판매등록이 삭제·수량 수정 저장 전에 묻는다.
		   막지 않는다 · 조회만 한다 · 실패하면 빈 목록(경고 없이 종전 흐름). */
		/* 지운 판매전표 보기 · 되살리기 (2026-11-25 「판매전표 되살리기도 넣어줘」) — 판매등록 [🗑 삭제 전표] 창. 매입 판(purchaseDelList · RestoreInfo · Restore)과 같은 꼴.
		   목록·확인은 조회만 · 되살리기는 서비스 한 메서드 = 한 트랜잭션 · 회사는 세션 값만 · 응답은 Map. */
		private static Long saleSeqOf(Map<String,Object> body) {
			try { Object ss = body == null ? null : body.get("saleSeq");
				return (ss == null || String.valueOf(ss).trim().isEmpty()) ? null : Long.valueOf(new java.math.BigDecimal(String.valueOf(ss).trim()).longValue());
			} catch (Exception e) { return null; }
		}
		@RequestMapping(value="/mangr/salesTrxDelList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxDelList(@RequestParam(value="fromDt", required=false) String fromDt,
		                                           @RequestParam(value="toDt", required=false) String toDt,
		                                           @RequestParam(value="findData", required=false) String findData, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>()); res.put("result", "FAIL");
			try {
				Object sc = session.getAttribute("s_comp_cd");
				if (sc == null) { res.put("message", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String f = fromDt == null ? "" : fromDt.replace("-", "").trim(), t = toDt == null ? "" : toDt.replace("-", "").trim();
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("fromDt", f.length() == 8 ? f : "00000000"); p.put("toDt", t.length() == 8 ? t : "99999999");
				p.put("findData", findData == null ? "" : findData.trim()); p.put("compCd", String.valueOf(sc));
				res.put("data", svc.selectSalesTrxDelList(p));
				res.put("result", "OK");
			} catch (Exception e) { log.error(" salesTrxDelList ERROR : " + e.getMessage()); res.put("message", "지운 전표를 읽지 못했습니다."); }
			return res;
		}
		@RequestMapping(value="/mangr/salesTrxRestoreInfo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxRestoreInfo(@RequestBody Map<String,Object> body, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("result", "FAIL");
			try {
				Object sc = session.getAttribute("s_comp_cd"); Long seq = saleSeqOf(body);
				if (sc == null) { res.put("message", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				if (seq == null) { res.put("message", "전표 키가 필요합니다."); return res; }
				Map<String,Object> info = svc.salesRestoreInfo(seq, String.valueOf(sc));
				if (info == null) { res.put("message", "지운 전표를 찾지 못했습니다 — 이미 되살렸거나 없는 전표입니다."); return res; }
				res.putAll(info); res.put("result", "OK");
			} catch (Exception e) { log.error(" salesTrxRestoreInfo ERROR : " + e.getMessage()); res.put("message", "전표를 읽지 못했습니다."); }
			return res;
		}
		@RequestMapping(value="/mangr/salesTrxRestore.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxRestore(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("result", "FAIL");
			try {
				Object sc = session.getAttribute("s_comp_cd"); Long seq = saleSeqOf(body);
				if (sc == null) { res.put("message", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요. (되살리지 않았습니다)"); return res; }
				if (seq == null) { res.put("message", "전표 키가 필요합니다."); return res; }
				String user = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				res.putAll(svc.restoreSalesTrx(seq, String.valueOf(sc), user, request.getRemoteAddr(), prodCdsOf(body)));
				res.put("result", "OK");
			} catch (IllegalStateException e) { res.put("message", e.getMessage());
			} catch (Exception e) { log.error(" salesTrxRestore ERROR : " + e.getMessage()); res.put("message", "되살리지 못했습니다 — " + e.getMessage()); }
			return res;
		}
		@RequestMapping(value="/mangr/salesTrxAdjAfter.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxAdjAfter(@RequestBody Map<String,Object> body, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			try {
				Object sc = session.getAttribute("s_comp_cd"); Object ss = body == null ? null : body.get("saleSeq");
				if (sc == null || ss == null || String.valueOf(ss).trim().isEmpty()) return res;
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("saleSeq", Long.valueOf(new java.math.BigDecimal(String.valueOf(ss).trim()).longValue()));
				p.put("compCd", String.valueOf(sc));
				res.put("data", svc.selectSalesTrxAdjAfter(p));
			} catch (Exception e) { log.error(" salesTrxAdjAfter ERROR : " + e.getMessage()); }
			return res;
		}
		/* 지운 매입전표 목록 (2026-11-25 「여기에 삭제전표 어디서 보나요」) — 매입등록 [🗑 삭제 전표] 창. 기간 = 매입일자 또는 지운 날 · 거래처명 부분일치. 조회만 한다. */
		@RequestMapping(value="/mangr/purchaseDelList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseDelList(@RequestParam(value="fromDt", required=false) String fromDt,
		                                           @RequestParam(value="toDt", required=false) String toDt,
		                                           @RequestParam(value="findData", required=false) String findData, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>()); res.put("result", "FAIL");
			try {
				Object sc = session.getAttribute("s_comp_cd");
				if (sc == null) { res.put("message", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String f = fromDt == null ? "" : fromDt.replace("-", "").trim(), t = toDt == null ? "" : toDt.replace("-", "").trim();
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("fromDt", f.length() == 8 ? f : "00000000"); p.put("toDt", t.length() == 8 ? t : "99999999");
				p.put("findData", findData == null ? "" : findData.trim()); p.put("compCd", String.valueOf(sc));
				res.put("data", svc.selectPurchaseDelList(p));
				res.put("result", "OK");
			} catch (Exception e) { log.error(" purchaseDelList ERROR : " + e.getMessage()); res.put("message", "지운 전표를 읽지 못했습니다."); }
			return res;
		}
		/* 재고조정으로 맞춘 재고가 그 뒤 어긋난 품목 (2026-11-25 「목록 줄에도 변동 표시 넣어줘」) — 재고 일괄조정 목록의 「변동 ±d → n」. 조회만 · 회사는 세션 값 */
		@RequestMapping(value="/prod/stockAdjDrift.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockAdjDrift(HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>()); res.put("result", "FAIL");
			try {
				Object sc = session.getAttribute("s_comp_cd");
				if (sc == null) { res.put("message", "로그인이 끊겼습니다."); return res; }
				Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", String.valueOf(sc));
				res.put("data", svc.selectStockAdjDrift(p));
				res.put("result", "OK");
			} catch (Exception e) { log.error(" stockAdjDrift ERROR : " + e.getMessage()); res.put("message", "변동 품목을 읽지 못했습니다."); }
			return res;
		}
		/* 수정재고가 고정된 품목 안내 (2026-11-25 「앞 날짜 전표 넣을 때 안내도 넣어줘」) — 매입·판매 등록이 저장 직전에 묻는다.
		   본문 {dt:전표 날짜, prodCds:[품목코드…]} → 그 품목 가운데 «재고를 맞춘 날짜가 전표 날짜보다 뒤»인 것(= 저장해도 현재고가 안 달라지는 것).
		   회사는 세션 값만 · 조회만 한다 · 실패(칸이 아직 없음 등)면 빈 목록 = 화면은 안내 없이 종전 흐름. */
		@RequestMapping(value="/prod/adjFixCheck.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> adjFixCheck(@RequestBody Map<String,Object> body, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			try {
				Object sc = session.getAttribute("s_comp_cd");
				String dt = body == null || body.get("dt") == null ? "" : String.valueOf(body.get("dt")).replaceAll("[^0-9]", "");
				Object pc = body == null ? null : body.get("prodCds");
				if (sc == null || dt.length() != 8 || !(pc instanceof java.util.List)) return res;
				java.util.List<String> cds = new java.util.ArrayList<String>();
				for (Object o : (java.util.List<?>) pc) {
					String c = o == null ? "" : String.valueOf(o).trim();
					if (!c.isEmpty() && c.length() <= 30 && !cds.contains(c)) cds.add(c);
					if (cds.size() >= 300) break;
				}
				if (cds.isEmpty()) return res;
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", String.valueOf(sc)); p.put("dt", dt); p.put("prodCds", cds);
				res.put("data", svc.selectAdjFixAfter(p));
			} catch (Exception e) { log.error(" adjFixCheck ERROR : " + e.getMessage()); }
			return res;
		}
		@RequestMapping(value="/mangr/purchaseAdjAfter.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseAdjAfter(@RequestBody Map<String,Object> body, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			try {
				Object sc = session.getAttribute("s_comp_cd"); Object ps = body == null ? null : body.get("purchSeq");
				if (sc == null || ps == null || String.valueOf(ps).trim().isEmpty()) return res;
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("purchSeq", Long.valueOf(new java.math.BigDecimal(String.valueOf(ps).trim()).longValue()));
				p.put("compCd", String.valueOf(sc));
				res.put("data", svc.selectPurchaseAdjAfter(p));
			} catch (Exception e) { log.error(" purchaseAdjAfter ERROR : " + e.getMessage()); }
			return res;
		}
		/** 품목 선택 시 그 거래처의 최근 매입단가 (remark 칸에 거래처코드를 담아 보낸다) */
		@RequestMapping(value="/mangr/purchaseLastPrice.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseLastPrice(@ModelAttribute("DTO") egovframework.konet.user.model.PurchaseDtlDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			egovframework.konet.user.model.PurchaseDtlDTO last = svc.selectVendorLastPrice(dto);
			response.put("data",   last == null ? null : last.getUnitPrice());   // 종전 그대로 — 화면은 data 를 단가로 읽는다
			response.put("remark", last == null ? null : last.getRemark());      // 이전 비고(2026-09-13) — 비어 있지 않은 마지막 것
			response.put("purchDt", last == null ? null : last.getPurchDt());    // 그 단가를 산 날(2026-09-13) — 이전단가 ▲▼ 알림에 표시
			return response;
		}
		/** 품명 클릭 → 거래처 × 상품 매입단가 이력(최대 3년) */
		@RequestMapping(value="/mangr/purchasePriceHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchasePriceHist(@ModelAttribute("DTO") egovframework.konet.user.model.PurchaseDtlDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectPurchasePriceHist(dto));
			return response;
		}

		/** 거래처 원장(분개장) — 매입등록 화면 우측. 일자별 매입·DC·지급·할인 */
		@RequestMapping(value="/mangr/purchaseLedger.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchaseLedger(@ModelAttribute("DTO") egovframework.konet.user.model.PurchaseDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectPurchaseLedger(dto));
			return response;
		}

		/* ================= 판매등록 (TBL_SALES_TRX_MST/DTL) — 2026-07-25 =================
		   매입등록과 대칭. 정산서(TBL_SALES_MST)와는 별개 표다 — 그쪽은 출고장 엑셀 적재표라
		   재업로드하면 기존 행이 죽으므로 손으로 친 판매를 섞을 수 없다. */
		@RequestMapping(value="/mangr/salesReg.do")
		public String salesReg(HttpServletRequest request, HttpSession session, Model model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			/* 거래명세서 카톡 공유 — 발주서(poReg)와 같은 설정(kakao.properties) 을 그대로 쓴다 (2026-09-09) */
			model.addAttribute("kakaoJsKey", poProp("kakao.js.key"));
			model.addAttribute("shareBase", poShareBase(request));
			return ".raw/main/mangr/salesReg";
		}
		@RequestMapping(value="/mangr/salesTrxList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxList(@ModelAttribute("DTO") egovframework.konet.user.model.SalesTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			java.util.List<egovframework.konet.user.model.SalesTrxDTO> rows = svc.selectSalesTrxList(dto);
			Map<String,String> dm = slipDlvMap("S", null, session);   // 기타입고처 (2026-12-29)
			if (!dm.isEmpty() && rows != null) for (egovframework.konet.user.model.SalesTrxDTO r : rows) r.setDlvTo(dm.get(String.valueOf(r.getSaleSeq())));
			response.put("data", rows);
			return response;
		}
		/* 품목 판매이력 (2026-11-05 「판매등록도 발주서등록 검색처럼」) — 품목 하나의 판매전표 줄 전부 */
		@RequestMapping(value="/mangr/salesHistByProd.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesHistByProd(@RequestParam("prodCd") String prodCd, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd")); p.put("prodCd", prodCd);
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", (prodCd == null || prodCd.trim().isEmpty()) ? new java.util.ArrayList<Object>() : svc.selectSalesHistByProd(p));
			return res;
		}
		@RequestMapping(value="/mangr/salesTrxDetail.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxDetail(@ModelAttribute("DTO") egovframework.konet.user.model.SalesTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			egovframework.konet.user.model.SalesTrxDTO one = svc.selectSalesTrxOne(dto);
			if (one != null) one.setDlvTo(slipDlvMap("S", one.getSaleSeq(), session).get(String.valueOf(one.getSaleSeq())));   // 기타입고처 (2026-12-29)
			response.put("data", one);
			return response;
		}
		/* ================= 거래명세서 보내기 (2026-09-09 신설) =================
		   판매등록 ▸ [🖨 거래명세표] ▸ [💬 카톡] / [✉ 이메일] / [🔗 링크].
		   ★발주서(poReg)와 **똑같은 방식**이다 — 카카오는 파일을 못 붙이므로 «로그인 없이 그 전표 하나만 보는
		     공개 주소»(/pub/stmt.do?t=토큰)를 만들어 그 링크를 보낸다. 설정도 발주서와 같은 kakao.properties.
		   ★명세서를 그리는 코드는 화면과 공개 페이지가 **한 파일**을 쓴다(asset/js/stmt-sheet.js) —
		     두 벌로 두면 <보낸 명세서>와 <내가 찍은 명세서>가 조용히 달라진다. */
		@RequestMapping(value="/mangr/salesTrxShare.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxShare(@RequestParam("saleSeq") long saleSeq,
		                                        HttpServletRequest request, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 필요합니다."); return res; }
			egovframework.konet.user.model.SalesTrxDTO dto = new egovframework.konet.user.model.SalesTrxDTO();
			dto.setSaleSeq(saleSeq);
			dto.setUpdUser(session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
			dto.setUpdIp(request.getRemoteAddr());
			String token = svc.shareSalesTrx(dto);
			if (token == null || token.isEmpty()) { res.put("error", "전표를 찾을 수 없습니다. 먼저 저장하세요."); return res; }
			res.put("token", token);
			res.put("url", poShareBase(request) + "/pub/stmt.do?t=" + token);
			return res;
		}
		/** ★공개 거래명세서 — 카톡 카드·이메일이 여는 주소. 로그인 없이 <토큰만으로> 그 전표 하나를 읽는다.
		 *  토큰이 없거나 틀리면 빈 안내만 보인다(전표 목록이 새어 나갈 길이 없다 — 서비스가 빈 토큰을 거절한다). */
		@RequestMapping(value="/pub/stmt.do")
		public String stmtPublic(@RequestParam(value="t", required=false) String token,
		                         @RequestParam(value="s", required=false) String trackKey,
		                         @RequestParam(value="o", required=false) String opt,
		                         @RequestParam(value="b", required=false) String bal, Model model) throws Exception {
			egovframework.konet.user.model.SalesTrxDTO mst = svc.selectSalesTrxByToken(token);
			if (mst == null) { model.addAttribute("notFound", true); return ".raw/main/mangr/stmtPrint"; }
			sendHistView(trackKey, "STMT");     /* 읽음·열람 (2026-09-10) — 전표를 찾았을 때만 센다 */
			model.addAttribute("dataJson", stmtJson(mst, opt, bal));
			/* 카톡 카드 미리보기(og:) — 링크만 붙여 넣어도 제목·설명이 보인다. 발주서 공개 페이지와 같은 방식 */
			model.addAttribute("ogTitle", "거래명세서 — " + poStr(mst.getCustNm()) + " (" + poDash(mst.getSaleDt()) + ")");
			model.addAttribute("ogDesc", "합계 " + new java.text.DecimalFormat("#,##0").format(mst.getTotAmt()==null?0d:mst.getTotAmt())
			                            + "원 · 품목 " + (mst.getItems()==null?0:mst.getItems().size()) + "건");
			return ".raw/main/mangr/stmtPrint";
		}
		/** 공개 페이지가 그대로 쓰는 자료 한 덩어리 — 화면(salesReg)이 만드는 D·O·S·P 와 같은 모양이다.
		 *  @param opt 보낸 사람이 고른 출력 조건(주소 뒤 &o=) — 없으면(옛 링크) 종전 고정 조건 그대로.
		 *  @param bal 보낼 때의 전잔고·잔고(주소 뒤 &b=) — 「잔고 출력」을 골랐을 때만 실려 온다. */
		private String stmtJson(egovframework.konet.user.model.SalesTrxDTO m, String opt, String bal) throws Exception {
			Map<String,Object> D = new HashMap<String,Object>();
			D.put("dt", poDash(m.getSaleDt())); D.put("no", m.getSaleNo()); D.put("dlvDt", poDash(m.getDlvDt()));
			D.put("venNm", m.getCustNm()); D.put("remark", m.getRemark());
			D.put("pay", m.getPayAmt()); D.put("dc", m.getDcAmt());
			Map<String,Object> t = new HashMap<String,Object>();
			t.put("box", m.getTotBoxQty()); t.put("ea", m.getTotEaQty()); t.put("qty", m.getTotQty());
			t.put("sup", m.getSupplyAmt()); t.put("vat", m.getVatAmt()); t.put("tot", m.getTotAmt());
			D.put("t", t);
			D.put("rows", m.getItems() == null ? new java.util.ArrayList<Object>() : m.getItems());
			/* 공급받는자 — 거래처 마스터 그대로(사업자번호·주소·이메일·연락처) */
			Map<String,Object> ven = new HashMap<String,Object>();
			egovframework.konet.user.model.VendorDTO vq = new egovframework.konet.user.model.VendorDTO();
			vq.setVendorCd(m.getCustCd()); vq.setCompCd(m.getCompCd());
			java.util.List<egovframework.konet.user.model.VendorDTO> vl = svc.selectVendorMst(vq);
			if (vl != null && !vl.isEmpty()) {
				egovframework.konet.user.model.VendorDTO v = vl.get(0);
				ven.put("bizno", v.getBizno()); ven.put("addr", v.getAddr()); ven.put("addr2", v.getAddr2());
				ven.put("email", v.getEmail()); ven.put("hp", v.getHp()); ven.put("tel", v.getTel());
				ven.put("bankAcct", v.getBankAcct());   // 거래처의 입금 계좌 — 있으면 명세서 계좌 칸에 회사 계좌 대신 찍힌다(2026-10-02 · stmt-sheet.js)
			}
			D.put("ven", ven);
			/* 공급자 — 회사 마스터(업태·종목·계좌 포함, 2026-09-09 신설 칸) */
			Map<String,Object> c = new HashMap<String,Object>(); c.put("compCd", m.getCompCd());
			Map<String,Object> comp = svc.selectCompInfo(c); if (comp == null) comp = new HashMap<String,Object>();
			poFillDefault(comp, "compNm", "company.name"); poFillDefault(comp, "busiNum", "company.busi.num");
			poFillDefault(comp, "compCeo", "company.ceo"); poFillDefault(comp, "compAddr", "company.addr");
			poFillDefault(comp, "compTel", "company.tel");
			Map<String,Object> S = new HashMap<String,Object>();
			S.put("nm", poStr(comp.get("compNm")));   S.put("biz", poStr(comp.get("busiNum")));
			S.put("ceo", poStr(comp.get("compCeo"))); S.put("cond", poStr(comp.get("bizCond")));
			S.put("item", poStr(comp.get("bizItem"))); S.put("addr", poStr(comp.get("compAddr")));
			S.put("bank", poStr(comp.get("bankAcct"))); S.put("tel", poStr(comp.get("compTel")));
			/* 공지사항도 회사 정보에서 온다 (2026-09-09) — 종전에는 브라우저에만 있어 공개 링크에는 빈 칸으로 나갔다 */
			S.put("notice", poStr(comp.get("stmtNotice")));
			/* 공지사항2·도장 (2026-09-11 회사 정보 수정 ①②) — 보낸 명세서에도 인쇄와 똑같이 찍힌다 */
			S.put("notice2", poStr(comp.get("stmtNotice2")));
			S.put("stamp", poStr(comp.get("stampImg")));
			/* ★조건 = <보낸 사람이 고른 그대로> (2026-09-10 「카톡·이메일이 조건대로 안 나옴, 미리보기·인쇄는 잘됨」)
			     종전에는 여기서 고정이라 인쇄방식·줄수를 아무리 바꿔도 보낸 명세서는 늘
			     「공급받는자용 한 부 · 38줄」이었다 — [👁 미리보기]로 본 것과 받는 쪽이 보는 것이 달랐다.
			   ★조건은 주소 뒤(&o=)로 온다 — 전표에 저장하지 않는다. 토큰은 전표당 하나뿐이라
			     저장해 버리면 조건만 바꿔 다시 보낼 때 <이미 보낸 링크의 모양까지> 같이 바뀐다.
			   ★조건이 없거나(옛 링크) 모양이 틀리면 <종전 고정 조건>으로 되돌아간다 — 이미 나간 링크가 살아 있어야 한다. */
			Map<String,Object> O = new HashMap<String,Object>();
			O.put("ord","in"); O.put("amt","Y"); O.put("price","Y"); O.put("bal","N"); O.put("inv","N");
			O.put("boxp","N"); O.put("chg","N");
			O.put("vat", (m.getVatAmt()!=null && m.getVatAmt().doubleValue()!=0d) ? "Y" : "N");
			O.put("rows", 38); O.put("mode","b1");
			/* 2026-09-11 늘어난 넷 — 옛 링크(7자리·조건 없음)는 종전 모양 그대로(바코드·반품실매출·음영 없음, 인쇄일시 있음) */
			O.put("bc","N"); O.put("rtn","N"); O.put("shade","N"); O.put("ptime","Y");
			stmtOpt(O, opt);
			/* 바코드 — 전표 줄마다 상품마스터 바코드를 붙여 왔다(selectSalesTrxDtl.bcNo) */
			if ("Y".equals(O.get("bc")) && m.getItems() != null) {
				Map<String,Object> bm = new HashMap<String,Object>();
				for (egovframework.konet.user.model.SalesTrxDtlDTO d : m.getItems())
					if (d.getBcNo() != null && d.getProdCd() != null) bm.put(d.getProdCd(), d.getBcNo());
				D.put("bcMap", bm);
			}
			/* 잔고 — <보낼 때의 숫자>를 그대로 싣는다(&b=전잔고,잔고).
			   여기서 원장을 다시 세면 나중에 열 때마다 잔고가 달라져 「보낸 명세서」와 어긋난다. */
			if ("Y".equals(O.get("bal")) && bal != null && bal.trim().matches("^-?\\d{1,15},-?\\d{1,15}$")) {
				String[] bb = bal.trim().split(",");
				D.put("balBefore", Double.valueOf(bb[0]));
				D.put("balAfter",  Double.valueOf(bb[1]));
			}
			/* 정렬 = 조회번호 — 상품마스터의 SORT_ORD 를 전표 줄마다 붙여 왔다(selectSalesTrxDtl) */
			if ("sort".equals(O.get("ord")) && m.getItems() != null) {
				Map<String,Object> sm = new HashMap<String,Object>();
				for (egovframework.konet.user.model.SalesTrxDtlDTO d : m.getItems())
					if (d.getSortOrd() != null && d.getProdCd() != null) sm.put(d.getProdCd(), d.getSortOrd());
				D.put("sortMap", sm);
			}
			Map<String,Object> all = new HashMap<String,Object>();
			all.put("D", D); all.put("O", O); all.put("S", S);
			/* 단가변동 — 이 거래처의 직전 판매단가. 화면(saPrtPrev)과 <같은 규칙>이다 :
			   같은 판매일자 줄은 건너뛰고 그 앞의 첫 줄을 직전 단가로 본다. 지난 자료라 나중에 열어도 안 변한다. */
			all.put("P", stmtPrevPrice(m, O));
			/* ★'<' 를 < 로 바꿔 둔다 — 이 JSON 은 페이지의 <script> 안에 그대로 박히는데,
			     품명·비고에 「</script」 같은 글자가 있으면 거기서 스크립트가 끊겨 페이지가 깨진다.
			     JSON 문자열 안에서는 < 가 '<' 와 같은 뜻이라 값은 그대로다. */
			return new com.fasterxml.jackson.databind.ObjectMapper().writeValueAsString(all).replace("<", "\\u003C");
		}
		/** 보낸 사람이 고른 출력 조건 한 줄 — 주소 뒤 &o= 에 실려 온다 (2026-09-10).
		 *  모양 : 「정렬 + 예/아니오 7개 - 한 장에 품목 줄수 - 인쇄방식」  예) i1100001-10-both
		 *    정렬 i=입력순서 · s=조회번호 / 1·0 = 금액·단가·잔고·반전·박스단가·단가변동·부가세
		 *    인쇄방식 both=한 장에 모두 · two=두 장으로 · b1=공급받는자용만 · r1=공급자 보관용만
		 *  ★만드는 곳은 화면의 saShareOptQs() 하나뿐이다 — 글자 순서를 바꾸면 두 곳을 같이 고칠 것.
		 *  ★틀린 글자는 <통째로 무시>한다(고정 조건 유지) — 주소를 손으로 고쳐도 엉뚱한 명세서가 나오지 않는다. */
		private static void stmtOpt(Map<String,Object> O, String opt) {
			if (opt == null) return;
			/* ★7자리(2026-09-10 옛 링크) · 11자리(2026-09-11 — 바코드·반품실매출·음영·인쇄일시 넷을 뒤에 더함) 둘 다 받는다 */
			java.util.regex.Matcher mo =
				java.util.regex.Pattern.compile("^([is])([01]{7}|[01]{11})-(\\d{1,2})-(both|two|b1|r1)$").matcher(opt.trim());
			if (!mo.matches()) return;
			String f = mo.group(2);
			String[] k = { "amt", "price", "bal", "inv", "boxp", "chg", "vat", "bc", "rtn", "shade", "ptime" };
			if (f.length() < k.length) k = java.util.Arrays.copyOf(k, f.length());
			O.put("ord", "i".equals(mo.group(1)) ? "in" : "sort");
			for (int i = 0; i < k.length; i++) O.put(k[i], f.charAt(i) == '1' ? "Y" : "N");
			int rows = Integer.parseInt(mo.group(3));
			O.put("rows", Math.max(3, Math.min(40, rows)));       /* 조건 창과 같은 한계(3~40) */
			O.put("mode", mo.group(4));
		}
		/** 이메일 본문에 넣을 주소 뒤 「&o=…&b=…」 — 화면이 보내 준 조건을 <검사해서> 붙인다.
		 *  틀린 글자면 아무것도 안 붙여 종전 고정 조건으로 나간다(공개 페이지 stmtOpt 와 같은 규칙). */
		private static String stmtOptQs(String opt, String bal) {
			String s = "";
			if (opt != null && opt.trim().matches("^[is]([01]{7}|[01]{11})-\\d{1,2}-(both|two|b1|r1)$")) {
				s = "&o=" + opt.trim();
				if (bal != null && bal.trim().matches("^-?\\d{1,15},-?\\d{1,15}$")) s += "&b=" + bal.trim();
			}
			return s;
		}
		/** 단가변동(예)일 때만 — 품목마다 이 거래처의 직전 판매단가 {상품코드:단가}. 화면 saPrtPrev() 와 같은 규칙.
		 *  조회가 실패하면 그 품목만 빠진다(▲▼ 가 안 붙을 뿐 명세서는 그대로 나온다). */
		private Map<String,Object> stmtPrevPrice(egovframework.konet.user.model.SalesTrxDTO m, Map<String,Object> O) {
			Map<String,Object> P = new HashMap<String,Object>();
			if (!"Y".equals(O.get("chg")) || m.getItems() == null) return P;
			String ymd = m.getSaleDt() == null ? "" : m.getSaleDt().replace("-", "");
			for (egovframework.konet.user.model.SalesTrxDtlDTO d : m.getItems()) {
				String cd = d.getProdCd();
				if (cd == null || cd.isEmpty() || P.containsKey(cd)) continue;
				try {
					egovframework.konet.user.model.SalesTrxDtlDTO q = new egovframework.konet.user.model.SalesTrxDtlDTO();
					q.setProdCd(cd);
					q.setRemark(m.getCustCd());      /* ★이 조회는 remark 칸에 거래처코드를 담는다(매입과 같은 방식) */
					java.util.List<egovframework.konet.user.model.SalesTrxDtlDTO> l = svc.selectSalesPriceHist(q);
					if (l == null) continue;
					for (egovframework.konet.user.model.SalesTrxDtlDTO x : l) {
						if (ymd.equals(poStr(x.getSpec()))) continue;    /* 같은 날 전표(=지금 이 전표)는 건너뛴다 */
						if (x.getUnitPrice() != null) P.put(cd, x.getUnitPrice());
						break;
					}
				} catch (Exception e) { log.error(" stmtPrevPrice ERROR : " + cd + " / " + e.getMessage()); }
			}
			return P;
		}
		private static String poDash(String ymd) {
			String s = ymd == null ? "" : ymd.trim();
			return s.length()==8 ? s.substring(0,4)+"-"+s.substring(4,6)+"-"+s.substring(6,8) : s;
		}
		/** 메일 계정이 설정돼 있는지 — 화면이 [이메일발송] 단추 모양을 정할 때 묻는다 (2026-09-09) */
		@RequestMapping(value="/mangr/mailReady.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> mailReady(HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("ready", session.getAttribute("s_comp_cd") != null && egovframework.konet.cmmn.MailSender.ready());
			res.put("from", egovframework.konet.cmmn.MailSender.prop("mail.from"));
			/* 인증 실패(535) 안내에 쓴다 (2026-09-10) — <어느 계정>을 <어디서> 고쳐야 하는지.
			   ★비밀번호 값은 안 보낸다. 온 곳(실행옵션/파일)과 아이디만. */
			res.put("user",   egovframework.konet.cmmn.MailSender.prop("mail.smtp.user"));
			res.put("host",   egovframework.konet.cmmn.MailSender.prop("mail.smtp.host"));
			res.put("pwFrom", egovframework.konet.cmmn.MailSender.pwSource());
			return res;
		}
		/** ★거래명세서 이메일 발송 (2026-09-09) — 서버가 직접 보낸다(위너넷 방식).
		 *  계정(mail.properties)이 비어 있으면 <보내지 않고> 그 사실을 돌려준다 —
		 *  화면은 그때 [메일 프로그램 열기]로 넘긴다. 그래서 계정이 없어도 기능이 죽지 않는다.
		 *  본문 = 인사말 + 요약(일자·전표번호·합계) + <명세서 보기> 링크(공개 주소). */
		@RequestMapping(value="/mangr/stmtMailSend.do", method = RequestMethod.POST)
		public ResponseEntity<String> stmtMailSend(@RequestParam("saleSeq") long saleSeq,
		                                           @RequestParam("to") String to,
		                                           @RequestParam(value="subject", required=false) String subject,
		                                           @RequestParam(value="memo", required=false) String memo,
		                                           /* 출력 조건 (2026-09-10) — 카톡·링크는 화면이 주소에 붙이지만
		                                              이메일은 <서버가> 주소를 만들므로 그대로 받아서 붙인다. */
		                                           @RequestParam(value="opt", required=false) String opt,
		                                           @RequestParam(value="bal", required=false) String bal,
		                                           HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				if (!egovframework.konet.cmmn.MailSender.ready())
					return ResponseEntity.status(503).body("메일 계정이 아직 설정되지 않았습니다 (mail.properties).");
				egovframework.konet.user.model.SalesTrxDTO q = new egovframework.konet.user.model.SalesTrxDTO();
				q.setSaleSeq(saleSeq);
				q.setUpdUser(session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
				q.setUpdIp(request.getRemoteAddr());
				String token = svc.shareSalesTrx(q);            // 토큰 발급(처음 한 번) — 링크가 본문에 들어간다
				if (token == null) return ResponseEntity.status(404).body("전표를 찾을 수 없습니다.");
				egovframework.konet.user.model.SalesTrxDTO m = svc.selectSalesTrxByToken(token);
				if (m == null) return ResponseEntity.status(404).body("전표를 찾을 수 없습니다.");
				/* 읽음·열람 열쇠 (2026-09-10) — 이 전송 한 건의 무작위 열쇠. 링크 뒤 &s= 와 1×1 그림 ?k= 에 붙어 나가
				   받는 쪽이 열면 «이 줄»로 돌아온다(토큰은 전표당 하나라 전송을 못 가른다). */
				String key = sendHistKey();
				String url = poShareBase(request) + "/pub/stmt.do?t=" + token + stmtOptQs(opt, bal) + "&s=" + key;
				String pixel = poShareBase(request) + "/pub/mailOpen.do?k=" + key;
				Map<String,Object> c = new HashMap<String,Object>(); c.put("compCd", m.getCompCd());
				Map<String,Object> comp = svc.selectCompInfo(c); if (comp == null) comp = new HashMap<String,Object>();
				poFillDefault(comp, "compNm", "company.name"); poFillDefault(comp, "compTel", "company.tel");
				String sender = poStr(comp.get("compNm"));
				String subj = (subject == null || subject.trim().isEmpty())
				            ? "[" + sender + "] 거래명세서 " + poDash(m.getSaleDt()) + " (" + poStr(m.getSaleNo()) + ")"
				            : subject.trim();
				try {
					egovframework.konet.cmmn.MailSender.sendHtml(to, subj, stmtMailHtml(m, url, sender, poStr(comp.get("compTel")), memo, pixel));
				} catch (Exception se) {
					/* ★실패도 이력에 남긴다 — 「보냈는데 안 왔다」를 가릴 수 있는 유일한 기록이다 */
					sendHistLog(request, session, "STMT", saleSeq, m.getSaleDt(), m.getSaleNo(),
					            m.getCustCd(), m.getCustNm(), "EMAIL", to, subj, memo, url,
					            m.getTotAmt(), "FAIL", se.getMessage(), key);
					throw se;
				}
				sendHistLog(request, session, "STMT", saleSeq, m.getSaleDt(), m.getSaleNo(),
				            m.getCustCd(), m.getCustNm(), "EMAIL", to, subj, memo, url,
				            m.getTotAmt(), "OK", null, key);
				return ResponseEntity.ok("1");
			} catch (Exception e) {
				log.error(" stmtMailSend ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage() == null ? "발송에 실패했습니다." : e.getMessage());
			}
		}
		/* ═══════════ 문서 전송이력 (2026-09-10 신설) ═══════════
		   판매등록 [거래명세표] 와 발주서(poReg) 를 카톡·이메일·링크로 보낸 <사실>을 남긴다.
		   ★두 화면이 같은 표(TBL_SEND_HIST)를 쓰고 DOC_GB('STMT'/'PO') 로만 갈린다 —
		     표를 두 벌로 두면 조회 규칙도 두 벌이 되어 조용히 달라진다.
		   ★기록은 «보낸 사실» 이라 고치거나 지우는 길을 두지 않는다(넣기·읽기 두 개뿐).
		   ★서버가 직접 보내는 이메일은 <서버가> 남기고(성공·실패 둘 다),
		     카톡·링크·메일프로그램처럼 <브라우저에서 나가는 것>은 화면이 sendHistSave.do 로 알린다.
		     브라우저가 보낸 것을 서버가 알 길이 없기 때문이다. */
		private void sendHistLog(HttpServletRequest request, HttpSession session,
		                         String docGb, long docSeq, String docDt, String docNo,
		                         String vendorCd, String vendorNm, String sendGb, String sendTo,
		                         String subject, String memo, String shareUrl,
		                         Double totAmt, String resultGb, String errMsg, String trackKey) {
			try {
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("docGb", docGb); p.put("docSeq", docSeq); p.put("docDt", docDt); p.put("docNo", docNo);
				p.put("vendorCd", vendorCd); p.put("vendorNm", vendorNm);
				p.put("sendGb", sendGb); p.put("sendTo", sendTo);
				p.put("subject", poCut(subject, 300)); p.put("memo", poCut(memo, 500));
				p.put("shareUrl", poCut(shareUrl, 300)); p.put("totAmt", totAmt);
				p.put("resultGb", resultGb == null ? "OK" : resultGb); p.put("errMsg", poCut(errMsg, 500));
				p.put("trackKey", poCut(trackKey, 32));
				p.put("regUser", session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
				p.put("regIp", request.getRemoteAddr());
				svc.insertSendHist(p);
			} catch (Exception e) {
				/* ★이력이 안 남았다고 이미 나간 메일·카톡을 되돌릴 수는 없다 — 로그만 남기고 넘어간다 */
				log.error(" sendHistLog ERROR : " + e.getMessage());
			}
		}
		private static String poCut(String s, int n) {
			if (s == null) return null;
			String t = s.trim();
			return t.length() > n ? t.substring(0, n) : t;
		}
		/** 화면에서 나간 전송(카톡·링크·메일프로그램·Gmail·내용복사)을 기록한다. */
		@RequestMapping(value="/mangr/sendHistSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> sendHistSave(@RequestParam("docGb") String docGb,
		                                       @RequestParam("docSeq") long docSeq,
		                                       @RequestParam(value="docDt", required=false) String docDt,
		                                       @RequestParam(value="docNo", required=false) String docNo,
		                                       @RequestParam(value="vendorCd", required=false) String vendorCd,
		                                       @RequestParam(value="vendorNm", required=false) String vendorNm,
		                                       @RequestParam("sendGb") String sendGb,
		                                       @RequestParam(value="sendTo", required=false) String sendTo,
		                                       @RequestParam(value="subject", required=false) String subject,
		                                       @RequestParam(value="memo", required=false) String memo,
		                                       @RequestParam(value="shareUrl", required=false) String shareUrl,
		                                       @RequestParam(value="totAmt", required=false) Double totAmt,
		                                       @RequestParam(value="resultGb", required=false) String resultGb,
		                                       @RequestParam(value="errMsg", required=false) String errMsg,
		                                       @RequestParam(value="trackKey", required=false) String trackKey,
		                                       HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 필요합니다."); return res; }
			sendHistLog(request, session, docGb, docSeq, docDt, docNo, vendorCd, vendorNm,
			            sendGb, sendTo, subject, memo, shareUrl, totAmt, resultGb, errMsg, trackKey);
			res.put("data", 1);
			return res;
		}
		/** 전송 한 건의 열쇠 — 무작위 20자(맞혀 낼 수 없고, 맞혀도 횟수만 올릴 수 있다). 화면 쪽은 send-hist.js 의 key() 가 같은 꼴로 만든다. */
		private static String sendHistKey() {
			return java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 20);
		}
		/** ★메일 열림 — 메일 본문의 1×1 그림이 부르는 주소 (2026-09-10). 로그인 없이 열쇠만으로 그 전송 한 줄의 MAIL_OPEN 을 올린다.
		 *  어떤 경우에도 그림(1×1 GIF)은 돌려준다 — 실패해도 메일 본문에 깨진 그림이 보이면 안 된다.
		 *  ⚠메일 프로그램이 그림을 막으면 안 불린다 — 「못 잡았다」≠「안 읽었다」. 명세서 열람(VIEW)이 더 확실하다. */
		@RequestMapping(value="/pub/mailOpen.do")
		public ResponseEntity<byte[]> mailOpen(@RequestParam(value="k", required=false) String key) {
			try {
				if (key != null && key.matches("[0-9a-fA-F]{8,32}")) {
					Map<String,Object> p = new HashMap<String,Object>(); p.put("trackKey", key);
					svc.updateSendHistMailOpen(p);
				}
			} catch (Exception e) { log.error(" mailOpen ERROR : " + e.getMessage()); }
			byte[] gif = new byte[]{ 0x47,0x49,0x46,0x38,0x39,0x61, 1,0,1,0, (byte)0x80,0,0, 0,0,0, 0,0,0,
			                         0x21,(byte)0xF9,4,1,0,0,0,0, 0x2C,0,0,0,0,1,0,1,0,0, 2,2,0x44,1,0,0x3B };
			return ResponseEntity.ok()
				.header("Content-Type", "image/gif")
				.header("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0")
				.header("Pragma", "no-cache").header("Expires", "0")
				.body(gif);
		}
		/** 링크 열람 — 공개 페이지(/pub/stmt.do · /pub/po.do)가 열릴 때 &s=열쇠 가 있으면 그 전송 줄의 VIEW 를 올린다. 실패해도 페이지는 그대로 보인다. */
		private void sendHistView(String key, String docGb) {
			try {
				if (key == null || !key.matches("[0-9a-fA-F]{8,32}")) return;
				Map<String,Object> p = new HashMap<String,Object>(); p.put("trackKey", key); p.put("docGb", docGb);
				svc.updateSendHistView(p);
			} catch (Exception e) { log.error(" sendHistView ERROR : " + e.getMessage()); }
		}
		/** 전송이력 조회 — docSeq 를 주면 그 전표 하나, 안 주면 기간 전체(최근 500건). */
		@RequestMapping(value="/mangr/sendHistList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> sendHistList(@RequestParam(value="docGb", required=false) String docGb,
		                                       @RequestParam(value="docSeq", required=false, defaultValue="0") long docSeq,
		                                       @RequestParam(value="fromDt", required=false) String fromDt,
		                                       @RequestParam(value="toDt", required=false) String toDt,
		                                       @RequestParam(value="findData", required=false) String findData,
		                                       HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 필요합니다."); return res; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("docGb", docGb); p.put("docSeq", docSeq);
			p.put("fromDt", fromDt); p.put("toDt", toDt); p.put("findData", findData);
			res.put("data", svc.selectSendHistList(p));
			return res;
		}
		/** 메일 본문 — 명세서 자체는 링크로 본다(양식을 두 벌로 만들지 않는다). 여기는 안내와 요약만. */
		private String stmtMailHtml(egovframework.konet.user.model.SalesTrxDTO m, String url,
		                            String sender, String tel, String memo, String pixel) {
			java.text.DecimalFormat df = new java.text.DecimalFormat("#,##0");
			StringBuilder b = new StringBuilder();
			b.append("<div style=\"font-family:'맑은 고딕',Malgun Gothic,sans-serif;font-size:14px;color:#1f2a37;line-height:1.7\">");
			b.append("<p><b>").append(poEsc(m.getCustNm())).append("</b> 귀하</p>");
			b.append("<p>거래명세서를 보내 드립니다. 아래 단추를 누르면 명세서를 보실 수 있습니다(로그인 없이 열립니다).</p>");
			if (memo != null && !memo.trim().isEmpty())
				b.append("<p style=\"white-space:pre-line;background:#f5f7f9;border-left:3px solid #137a6c;padding:8px 12px\">")
				 .append(poEsc(memo.trim())).append("</p>");
			b.append("<table style=\"border-collapse:collapse;margin:14px 0;font-size:13.5px\">");
			b.append("<tr><td style=\"padding:4px 14px 4px 0;color:#5a6b7a\">일자</td><td><b>")
			 .append(poDash(m.getSaleDt())).append("</b> (").append(poEsc(m.getSaleNo())).append(")</td></tr>");
			b.append("<tr><td style=\"padding:4px 14px 4px 0;color:#5a6b7a\">품목</td><td>")
			 .append(m.getItems()==null?0:m.getItems().size()).append("건</td></tr>");
			b.append("<tr><td style=\"padding:4px 14px 4px 0;color:#5a6b7a\">합계금액</td><td><b style=\"font-size:16px;color:#137a6c\">")
			 .append(df.format(m.getTotAmt()==null?0d:m.getTotAmt())).append(" 원</b></td></tr>");
			b.append("</table>");
			b.append("<p><a href=\"").append(poEsc(url)).append("\" ")
			 .append("style=\"display:inline-block;background:#137a6c;color:#fff;text-decoration:none;")
			 .append("padding:11px 22px;border-radius:7px;font-weight:700\">📄 거래명세서 보기</a></p>");
			b.append("<p style=\"font-size:12px;color:#8a97a4;word-break:break-all\">단추가 눌리지 않으면 이 주소를 붙여 넣으세요<br>")
			 .append(poEsc(url)).append("</p>");
			b.append("<hr style=\"border:0;border-top:1px solid #dbe2ea;margin:18px 0\">");
			b.append("<p style=\"font-size:12.5px;color:#5a6b7a\">").append(poEsc(sender));
			if (tel != null && !tel.isEmpty()) b.append(" · ").append(poEsc(tel));
			b.append("</p>");
			/* 읽음 표시용 1×1 그림 (2026-09-10) — 메일을 열면 /pub/mailOpen.do?k=열쇠 가 불린다 */
			if (pixel != null && !pixel.isEmpty())
				b.append("<img src=\"").append(poEsc(pixel)).append("\" width=\"1\" height=\"1\" alt=\"\" ")
				 .append("style=\"display:block;width:1px;height:1px;border:0;opacity:0\">");
			b.append("</div>");
			return b.toString();
		}
		private static String poEsc(String s) {
			return s == null ? "" : s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;");
		}

		/** 거래처 이메일만 저장 — 거래명세서 [이메일발송] 창의 「저장」 (2026-09-09).
		 *  ★EMAIL 한 칸만 고친다. 발송 창에서 거래처를 통째로 저장하면 다른 칸이 빈 값으로 날아간다. */
		@RequestMapping(value="/vendor/vendorEmailSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> vendorEmailSave(@RequestParam("vendorCd") String vendorCd,
		                                              @RequestParam(value="email", required=false) String email,
		                                              HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				if (vendorCd == null || vendorCd.trim().isEmpty()) return ResponseEntity.status(400).body("거래처를 고르세요.");
				egovframework.konet.user.model.VendorDTO dto = new egovframework.konet.user.model.VendorDTO();
				dto.setVendorCd(vendorCd.trim());
				dto.setEmail(email == null ? "" : email.trim());
				dto.setUpdUser(session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
				dto.setUpdIp(request.getRemoteAddr());
				int cnt = svc.updateVendorEmail(dto);
				if (cnt == 0) return ResponseEntity.status(404).body("거래처를 찾을 수 없습니다.");
				return ResponseEntity.ok(String.valueOf(cnt));
			} catch (Exception e) {
				log.error(" vendorEmailSave ERROR : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		/* ── 판매·매입 전표 수정이력 (2026-11-16 사용자 「수정이력 버튼으로 조회 내역 — 매입등록도 같이」) — 조회만.
		     kind = sales | purch · 기간 frDt·toDt(yyyymmdd) · findData = 거래처명/코드 · 전표 한 장의 명세는 seq */
		@RequestMapping(value="/mangr/trxEditHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> trxEditHist(@RequestParam("kind") String kind,
		                                      @RequestParam(value="frDt", required=false) String frDt, @RequestParam(value="toDt", required=false) String toDt,
		                                      @RequestParam(value="findData", required=false) String findData,
		                                      @RequestParam(value="seq", required=false) Long seq, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("message", "로그인이 필요합니다."); return res; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
			p.put("seq", seq);   // 고른 전표 한 장만 (2026-11-17) — 오면 기간·거래처 조건은 넓게 둔다
			String fd = seq != null ? "" : _d8(frDt), td = seq != null ? "" : _d8(toDt);
			if (seq != null) findData = "";
			p.put("frDt", fd.isEmpty() ? "00000000" : fd); p.put("toDt", td.isEmpty() ? "99999999" : td);
			p.put("findData", findData == null ? "" : findData.trim());
			res.put("data", svc.selectTrxEditHist("purch".equals(kind) ? "purch" : "sales", p));
			res.put("result", "OK");
			return res;
		}
		@RequestMapping(value="/mangr/trxHistLines.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> trxHistLines(@RequestParam("kind") String kind, @RequestParam("seq") Long seq, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("message", "로그인이 필요합니다."); return res; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd"))); p.put("seq", seq);
			res.put("data", svc.selectTrxHistLines("purch".equals(kind) ? "purch" : "sales", p));
			/* 매입 전표의 창고 이력 (2026-12-17 「최초 창고에 대한 변경 이력은 관리필요」) — 원장에서 읽는다. 못 읽어도 이력 창은 뜬다 */
			if ("purch".equals(kind)) { try { res.put("whHist", svc.selectPurchaseWhHist(p)); } catch (Exception e) { log.error(" trxHistLines whHist ERROR : " + e.getMessage()); } }
			res.put("result", "OK");
			return res;
		}
		@RequestMapping(value="/mangr/salesTrxNextNo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxNextNo(@ModelAttribute("DTO") egovframework.konet.user.model.SalesTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSalesTrxNextNo(dto));
			return response;
		}
		/** 전표 저장 — 헤더+명세를 통째로 받는다(JSON). 신규/수정 모두 이 하나로 */
		@RequestMapping(value="/mangr/salesTrxSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> salesTrxSave(@RequestBody egovframework.konet.user.model.SalesTrxDTO dto,
		                                           HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getSaleDt()==null || dto.getSaleDt().trim().isEmpty()) return ResponseEntity.status(400).body("판매일자를 선택하세요.");
				if (dto.getCustCd()==null || dto.getCustCd().trim().isEmpty()) return ResponseEntity.status(400).body("거래처를 선택하세요.");
				if (dto.getItems()==null || dto.getItems().isEmpty()) return ResponseEntity.status(400).body("상품을 한 줄 이상 입력하세요.");
				/* ★거래중지 코드 차단 (2026-08-17 지시 "매입등록시, 판매등록시 조건 추가") — 판매일자 기준.
				   ⚠서브코드 차단은 매입만이지만(판매는 거래처 코드로 나가는 것이 정상), ***중지된 코드는
				     어느 쪽으로도 쓰면 안 된다*** — 그래서 판매도 막는다. */
				java.util.List<String> sCodes = new java.util.ArrayList<String>();
				for (egovframework.konet.user.model.SalesTrxDtlDTO it : dto.getItems()) sCodes.add(it.getProdCd());
				String sStopMsg = stopBlockMsg(sCodes, dto.getSaleDt(), session);
				if (sStopMsg != null) return ResponseEntity.status(409).body(sStopMsg);
				/* ★회사 설정 관문 (2026-09-11 회사 정보 수정 「기능 ▸ 매출」) — 재고 부족 제한 · 여신 초과 제한.
				     서버에서 막는다(판매 저장 길이 여럿 — 명세·일괄등록·카톡 주문 — 이 한 엔드포인트로 모인다). 둘 다 기본은 꺼짐. */
				String sLimitMsg = svc.salesLimitMsg(dto);
				if (sLimitMsg != null) return ResponseEntity.status(409).body(sLimitMsg);
				String u = (session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"");
				dto.setRegUser(u); dto.setUpdUser(u);
				dto.setRegIp(request.getRemoteAddr()); dto.setUpdIp(request.getRemoteAddr());
				/* ★담당자 = 저장하는 로그인 사용자 (2026-11-11 사용자 「로그인 사용자로 바꿔줘요」) — 새 전표는 세션 사용자, 고치는 전표는 null 로 넘겨 매퍼 ISNULL 이 원래 담당자를 지킨다.
				   화면이 보낸 담당자(거래처 담당자였던 값)는 쓰지 않는다 — 저장 길이 여럿(명세·일괄·카톡·엑셀 업로드)이라 관문에서 정한다. */
				if (dto.getSaleSeq() == null || dto.getSaleSeq() <= 0) { dto.setMgrCd(u); dto.setMgrNm(empUserNm(session)); } else { dto.setMgrCd(null); dto.setMgrNm(null); }
				int n = svc.saveSalesTrx(dto);
				boolean dlvFail = slipDlvFail("S", dto.getSaleSeq(), dto.getDlvTo(), session);
				return ResponseEntity.ok("{\"rows\":" + n + ",\"saleSeq\":" + dto.getSaleSeq() + ",\"saleNo\":\"" + dto.getSaleNo() + "\",\"dlvFail\":" + dlvFail + "}");
			} catch (IllegalStateException e) { return ResponseEntity.status(409).body(e.getMessage()); }   // 업무 규칙 거절(날짜·번호 겹침 등) — 2026-11-16
			  catch (Exception e) { log.error(" salesTrxSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/mangr/salesTrxDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> salesTrxDelete(@RequestBody egovframework.konet.user.model.SalesTrxDTO dto,
		                                             HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getSaleSeq()==null) return ResponseEntity.status(400).body("전표 키가 필요합니다.");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):""));
				dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteSalesTrx(dto)));
			} catch (Exception e) { log.error(" salesTrxDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/** 품목 선택 시 그 거래처의 최근 판매단가 (remark 칸에 거래처코드를 담아 보낸다) */
		@RequestMapping(value="/mangr/salesLastPrice.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesLastPrice(@ModelAttribute("DTO") egovframework.konet.user.model.SalesTrxDtlDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			egovframework.konet.user.model.SalesTrxDtlDTO last = svc.selectCustLastPrice(dto);
			response.put("data",   last == null ? null : last.getUnitPrice());   // 종전 그대로 — 화면은 data 를 단가로 읽는다
			response.put("remark", last == null ? null : last.getRemark());      // 이전 비고(2026-09-13) — 비어 있지 않은 마지막 것, 카톡 원문 제외
			return response;
		}
		/* 거래처 매출장 · 마감장 (2026-10-07 신설 — 사용자 「첫번째·두번째 매출장 거래처별로, 세번째 내용 두 거래처명 포함으로 … 마감해서 매출관리 메뉴에」 · 「확장 감안해서」)
		   · 매출 관리 ▸ 거래처 매출장·마감. 화면 mangr/salesLedger.jsp. 원천 = 판매 등록(판매전표).
		   · 거래처 묶음(마감 유형 — 예 「우리푸드」 = 우리푸드 + 샐러드 플러스)은 회사 설정 SET_JSON 의 ledger 덩어리(compSetPatch key=ledger).
		     표를 새로 두지 않는다(DDL 없음). 묶음·거래처 수는 정해져 있지 않다 — 화면에서 늘린다. 응답은 JSON(Map). */
		@RequestMapping(value="/mangr/salesLedger.do")
		public String salesLedger(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/salesLedger";
		}
		/* 매출장 줄 — {frDt, toDt (yyyy-MM-dd), custCds = 거래처코드 쉼표 목록} → {data:[…]} (칸 뜻은 매퍼 selectSalesLedger 머리말) */
		@RequestMapping(value="/mangr/salesLedgerList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesLedgerList(@RequestParam(value="frDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to,
		                                          @RequestParam(value="custCds", required=false) String cds, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", new java.util.ArrayList<Object>());
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String f = fr == null ? "" : fr.trim(), t = to == null ? "" : to.trim();
				if (!f.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}") || !t.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}")) { res.put("error", "조회 기간을 넣어 주세요."); return res; }
				java.util.List<String> list = new java.util.ArrayList<String>();
				for (String s : (cds == null ? "" : cds).split(",")) { s = s.trim(); if (s.matches("[A-Za-z0-9_-]{1,30}") && !list.contains(s)) list.add(s); }
				if (list.isEmpty()) { res.put("error", "거래처를 한 곳 이상 고르세요."); return res; }
				if (list.size() > 300) { res.put("error", "거래처가 너무 많습니다(300곳까지)."); return res; }
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", f); q.put("toDt", t); q.put("custCds", list);
				res.put("data", svc.selectSalesLedger(q));
			} catch (Exception e) { log.error(" salesLedgerList ERROR : " + e.getMessage()); res.put("error", "조회하지 못했습니다."); }
			return res;
		}
		/* 반품내역 (2026-11-18 신설 — 사용자 「매출관리에서 반품내역 조회기능 구성」)
		   · 매출 관리 ▸ 반품내역. 화면 mangr/salesReturn.jsp. 조회만 한다(저장 없음).
		   · 원천 셋 — 정산서 반품 줄 · 판매전표 반품/불량반품 · 거래처 발주 반품 (매퍼 selectSalesReturnList 머리말). 응답은 JSON(Map). */
		@RequestMapping(value="/mangr/salesReturn.do")
		public String salesReturn(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/salesReturn";
		}
		/* 반품 줄 — {frDt, toDt (yyyy-MM-dd)} → {data:[…], base:[…]} · 거절 {error}. 회사는 세션 값만 쓴다
		   · base = 반품율의 분모(같은 기간·같은 원천의 반품 전 판매액 — 원천 × 월 × 곳 × 품목, 매퍼 selectSalesReturnBase). 2026-11-18 「반품율도 추가해줘」
		     분모 조회가 실패해도 반품 줄은 준다(base 없음 → 화면은 율 칸을 「-」로) — 율 때문에 내역이 안 뜨면 안 된다. */
		@RequestMapping(value="/mangr/salesReturnList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesReturnList(@RequestParam(value="frDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", new java.util.ArrayList<Object>());
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String f = fr == null ? "" : fr.trim(), t = to == null ? "" : to.trim();
				if (!f.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}") || !t.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}")) { res.put("error", "조회 기간을 넣어 주세요."); return res; }
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", f); q.put("toDt", t);
				res.put("data", svc.selectSalesReturnList(q));
				try { res.put("base", svc.selectSalesReturnBase(q)); }
				catch (Exception e2) { log.error(" salesReturnList base ERROR : " + e2.getMessage()); }
			} catch (Exception e) { log.error(" salesReturnList ERROR : " + e.getMessage()); res.put("error", "조회하지 못했습니다."); }
			return res;
		}
		/* 매입 반품내역 (2026-11-18 신설 — 사용자 「매입에 대한 반품내용조회도 구성해줘」)
		   · 매입 관리 ▸ 매입 반품내역. 화면은 반품내역과 같은 JSP(mangr/salesReturn.jsp) — 요청 속성 kind=P 로 매입 꼴을 켠다(주소가 아니라 서버가 정한다).
		   · 원천 = 매입 등록(매입전표)의 반품·불량반품 줄 + 수량이 음수인 옛 매입 줄 (매퍼 selectPurchReturnList 머리말). 조회만 한다. */
		@RequestMapping(value="/mangr/purchReturn.do")
		public String purchReturn(HttpServletRequest request, HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			request.setAttribute("kind", "P");
			return ".raw/main/mangr/salesReturn";
		}
		/* 매입 반품 줄 — {frDt, toDt (yyyy-MM-dd)} → {data:[…], base:[…]} · 거절 {error}. base = 반품율의 분모(같은 기간 매입액 — selectPurchReturnBase) */
		@RequestMapping(value="/mangr/purchReturnList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchReturnList(@RequestParam(value="frDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", new java.util.ArrayList<Object>());
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String f = fr == null ? "" : fr.trim(), t = to == null ? "" : to.trim();
				if (!f.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}") || !t.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}")) { res.put("error", "조회 기간을 넣어 주세요."); return res; }
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", f); q.put("toDt", t);
				res.put("data", svc.selectPurchReturnList(q));
				try { res.put("base", svc.selectPurchReturnBase(q)); }
				catch (Exception e2) { log.error(" purchReturnList base ERROR : " + e2.getMessage()); }
			} catch (Exception e) { log.error(" purchReturnList ERROR : " + e.getMessage()); res.put("error", "조회하지 못했습니다."); }
			return res;
		}
		/* 거래처 묶음(마감 유형) 저장 — body {grps:[{nm, custs:[{cd, nm}]}]} → {ok:1, grps} · 거절 {error}
		   · 회사 설정 SET_JSON 의 ledger 덩어리를 통째로 바꾼다(다른 덩어리 func·prt·cost … 는 그대로 — compSetPatch 와 같은 방식).
		   · 읽기는 화면이 /user/compSetGet.do 의 setJson.ledger 로 한다. 유형 100개 · 유형마다 거래처 300곳까지. */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/salesLedgerGrpSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesLedgerGrpSave(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (sessComp(session).isEmpty()) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				Object g = body == null ? null : body.get("grps");
				if (!(g instanceof java.util.List)) { res.put("error", "저장할 내용이 없습니다."); return res; }
				java.util.List<Object> out = new java.util.ArrayList<Object>();
				java.util.Set<String> names = new java.util.HashSet<String>();
				for (Object o : (java.util.List<Object>) g) {
					if (!(o instanceof Map)) continue;
					Map<String,Object> m = (Map<String,Object>) o;
					String nm = trimStr(m.get("nm"), 40);
					if (nm.isEmpty() || !names.add(nm)) continue;
					java.util.List<Object> cs = new java.util.ArrayList<Object>();
					java.util.Set<String> seen = new java.util.HashSet<String>();
					if (m.get("custs") instanceof java.util.List) {
						for (Object c : (java.util.List<Object>) m.get("custs")) {
							if (!(c instanceof Map)) continue;
							String cd = trimStr(((Map<String,Object>) c).get("cd"), 30);
							if (!cd.matches("[A-Za-z0-9_-]{1,30}") || !seen.add(cd)) continue;
							Map<String,Object> e = new java.util.LinkedHashMap<String,Object>();
							e.put("cd", cd); e.put("nm", trimStr(((Map<String,Object>) c).get("nm"), 100));
							cs.add(e);
							if (cs.size() >= 300) break;
						}
					}
					Map<String,Object> e = new java.util.LinkedHashMap<String,Object>();
					e.put("nm", nm); e.put("custs", cs);
					out.add(e);
					if (out.size() >= 100) break;
				}
				Map<String,Object> p = compParam(session, request);
				String js = svc.selectCompSetJson(p);
				Map<String,Object> all = (js == null || js.trim().isEmpty())
					? new java.util.LinkedHashMap<String,Object>() : COMP_JSON.readValue(js, java.util.LinkedHashMap.class);
				Map<String,Object> led = new java.util.LinkedHashMap<String,Object>();
				led.put("grps", out);
				all.put("ledger", led);
				p.put("setJson", COMP_JSON.writeValueAsString(all));
				p.put("avgZeroYn", avgZeroOf(all));
				svc.mergeCompSetJson(p);
				res.put("ok", 1); res.put("grps", out);
			} catch (Exception e) { log.error(" salesLedgerGrpSave ERROR : " + e.getMessage()); res.put("error", "저장하지 못했습니다."); }
			return res;
		}
		/** 매출내역·마감현황에 얹을 판매전표 명세 — 정산서 행과 같은 모양으로 돌려준다 */
		@RequestMapping(value="/mangr/salesTrxHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesTrxHist(@ModelAttribute("DTO") egovframework.konet.user.model.SalesTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSalesTrxHist(dto));
			return response;
		}
		/* 정산실적 ▸ 「정산실적 가져오기」 탭의 한눈 표 (2027-01-02 사용자 「발주현황표에 대하여 정산실적 가져온 것 한눈에 볼 수 있게」). 읽기 전용.
		   한 줄 = 납기일자 × 물류센터. ordLn = 발주현황표 줄 수(DC 발주 포함 · 토더·대상·동원 제외) · setLn/setAmt = 정산서 줄 수·금액. ym = yyyy-MM */
		@RequestMapping(value="/sales/salesImpBoard.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesImpBoard(@RequestParam(value="ym", required=false) String ym, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String m = ym == null ? "" : ym.trim().replace("-", "");
				if (!m.matches("[0-9]{6}")) { res.put("error", "조회할 달을 골라 주세요."); return res; }
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", session.getAttribute("s_comp_cd")); p.put("frDt", m + "01"); p.put("toDt", m + "31");
				res.put("data", svc.selectSalesImpBoard(p));
			} catch (Exception e) { log.error(" salesImpBoard ERROR : " + e.getMessage()); res.put("error", "조회하지 못했습니다."); }
			return res;
		}
		/* 정산실적 ▸ 「정산실적 가져오기」 탭의 가져온 이력 (2027-01-02 사용자 「정산실적가져온 이력및 가져오기 추가」). 읽기 전용.
		   한 줄 = 파일 하나의 한 번 가져오기(SRC_FILE × JOB_SEQ). useYn N = 같은 파일을 다시 가져와 앞의 것이 바뀐 줄. 기간은 가져온 날짜 기준 */
		@RequestMapping(value="/sales/salesImpHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesImpHist(@RequestParam(value="fromDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to,
		                                        @RequestParam(value="base", required=false) String base, HttpSession session) {   /* base = dlv(납기일자 · 기본) | reg(가져온 날) */
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String f = fr == null ? "" : fr.trim(), t = to == null ? "" : to.trim();
				if (!f.matches("[0-9]{4}-[0-9]{2}-[0-9]{2}") || !t.matches("[0-9]{4}-[0-9]{2}-[0-9]{2}")) { res.put("error", "조회 기간을 넣어 주세요."); return res; }
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", session.getAttribute("s_comp_cd")); p.put("fromDt", f); p.put("toDt", t);
				p.put("base", "reg".equals(base) ? "reg" : "dlv");
				res.put("data", svc.selectSalesImpHist(p));
			} catch (Exception e) { log.error(" salesImpHist ERROR : " + e.getMessage()); res.put("error", "조회하지 못했습니다."); }
			return res;
		}
		/* 매출내역 — 검색어가 조회 기간에 없을 때 «언제부터 조회해야 나오는지» (2026-12-31). 읽기 전용.
		   data = { minDt, maxDt, cnt, prevDt(기간 바로 앞), nextDt(기간 바로 뒤) } — 어디에도 없으면 cnt 0 */
		@RequestMapping(value="/mangr/salesFindRange.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesFindRange(@RequestParam(value="fromDt", required=false) String fr, @RequestParam(value="toDt", required=false) String to,
		                                         @RequestParam(value="findData", required=false) String find,
		                                         @RequestParam(value="scr", required=false) String scr, HttpSession session) {   /* scr = 부른 화면 (없음=매출내역 · settle=정산실적 · close=매출마감) */
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				String f = fr == null ? "" : fr.trim(), t = to == null ? "" : to.trim(), q = find == null ? "" : find.trim();
				if (q.isEmpty() || !f.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}") || !t.matches("[0-9]{4}-?[0-9]{2}-?[0-9]{2}")) { res.put("error", "검색어와 조회 기간을 넣어 주세요."); return res; }
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", session.getAttribute("s_comp_cd")); p.put("fromDt", f); p.put("toDt", t); p.put("findData", q);
				p.put("scr", "settle".equals(scr) || "close".equals(scr) ? scr : "");
				java.util.List<Map<String,Object>> l = svc.selectSalesFindRange(p);
				res.put("data", l == null || l.isEmpty() ? new HashMap<String,Object>() : l.get(0));
			} catch (Exception e) { log.error(" salesFindRange ERROR : " + e.getMessage()); res.put("error", "조회하지 못했습니다."); }
			return res;
		}
		/** 품명 클릭 → 거래처 × 상품 판매단가 이력(최대 3년) */
		@RequestMapping(value="/mangr/salesPriceHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesPriceHist(@ModelAttribute("DTO") egovframework.konet.user.model.SalesTrxDtlDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSalesPriceHist(dto));
			return response;
		}

		/* ===== 납품분 (2026-07-31) — 그 거래처에 이미 나간 품목을 중복 없이 =====
		   판매전표 + 정산서를 함께 본다. 체크한 순서대로 명세에 담는 건 화면이 한다.
		   제외는 거래처별(TBL_SALES_DLV_EXCL) — DDL: sql/sales_dlv_excl_ddl.sql */
		@RequestMapping(value="/mangr/salesDlvList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesDlvList(@ModelAttribute("DTO") egovframework.konet.user.model.SalesDlvDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSalesDlvList(dto));
			return response;
		}
		/** 매입분 — 그 매입처에서 사 온 품목(매입전표 + 매입단가이력). 매입등록 화면의 [매입분] */
		@RequestMapping(value="/mangr/purchDlvList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> purchDlvList(@ModelAttribute("DTO") egovframework.konet.user.model.SalesDlvDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectPurchDlvList(dto));
			return response;
		}
		/** 제외이력보기 — 그 거래처에서 빼 둔 품목. gb 'S' 판매(납품분) / 'P' 매입(매입분) */
		@RequestMapping(value="/mangr/salesDlvExclList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salesDlvExclList(@ModelAttribute("DTO") egovframework.konet.user.model.SalesDlvDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSalesDlvExclList(dto));
			return response;
		}
		/** 납품분제외 / 제외해제 — prodCds 에 상품코드를 콤마로 이어 보낸다. actionYn 'Y' 제외 / 'N' 해제 */
		@RequestMapping(value="/mangr/salesDlvExclSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> salesDlvExclSave(@ModelAttribute("DTO") egovframework.konet.user.model.SalesDlvDTO dto,
		                                               @RequestParam(value="prodCds", required=false) String prodCds,
		                                               HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getCustCd()==null || dto.getCustCd().trim().isEmpty()) return ResponseEntity.status(400).body("거래처를 선택하세요.");
				if (prodCds==null || prodCds.trim().isEmpty()) return ResponseEntity.status(400).body("품목을 선택하세요.");
				java.util.List<String> l = new java.util.ArrayList<String>(java.util.Arrays.asList(prodCds.split(",")));
				if (l.size() > 1) dto.setProdNm(null);   // 이름 스냅샷은 한 건일 때만 — 여러 건이면 상품마스터가 채운다
				String u = (session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"");
				dto.setRegUser(u); dto.setUpdUser(u);
				dto.setRegIp(request.getRemoteAddr()); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.saveSalesDlvExcl(dto, l)));
			} catch (Exception e) { log.error(" salesDlvExclSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= 수금/지급 등록 (TBL_SETTLE_TRX) — 2026-07-25 =================
		   한 컨트롤러로 두 화면을 다룬다. 화면이 trxGb 로 'RCV'(수금)/'PAY'(지급)를 넘긴다. */
		@RequestMapping(value="/mangr/payReg.do")
		public String payReg(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/payReg";
		}
		@RequestMapping(value="/mangr/rcvReg.do")
		public String rcvReg(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/rcvReg";
		}
		@RequestMapping(value="/mangr/settleList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> settleList(@ModelAttribute("DTO") egovframework.konet.user.model.SettleTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSettleList(dto));
			return response;
		}
		@RequestMapping(value="/mangr/settleNextNo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> settleNextNo(@ModelAttribute("DTO") egovframework.konet.user.model.SettleTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSettleNextNo(dto));
			return response;
		}
		@RequestMapping(value="/mangr/settleSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> settleSave(@RequestBody egovframework.konet.user.model.SettleTrxDTO dto,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getTrxDt()==null || dto.getTrxDt().trim().isEmpty()) return ResponseEntity.status(400).body("일자를 선택하세요.");
				if (dto.getCustCd()==null || dto.getCustCd().trim().isEmpty()) return ResponseEntity.status(400).body("거래처를 선택하세요.");
				String u = (session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"");
				dto.setRegUser(u); dto.setUpdUser(u);
				dto.setRegIp(request.getRemoteAddr()); dto.setUpdIp(request.getRemoteAddr());
				/* ★담당자 = 저장하는 로그인 사용자 (2026-11-11 사용자 「로그인 사용자로 바꿔줘요」) — 새 전표는 세션 사용자, 고치는 전표는 null 로 넘겨 매퍼 ISNULL 이 원래 담당자를 지킨다.
				   화면이 보낸 담당자(거래처 담당자였던 값)는 쓰지 않는다 — 저장 길이 여럿(명세·일괄·카톡·엑셀 업로드)이라 관문에서 정한다. */
				if (dto.getTrxSeq() == null || dto.getTrxSeq() <= 0) { dto.setMgrCd(u); dto.setMgrNm(empUserNm(session)); } else { dto.setMgrCd(null); dto.setMgrNm(null); }
				int n = (dto.getTrxSeq()==null || dto.getTrxSeq()<=0) ? svc.insertSettleTrx(dto) : svc.updateSettleTrx(dto);
				return ResponseEntity.ok("{\"rows\":" + n + ",\"trxSeq\":" + dto.getTrxSeq() + ",\"trxNo\":\"" + dto.getTrxNo() + "\"}");
			} catch (Exception e) { log.error(" settleSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/mangr/settleDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> settleDelete(@RequestBody egovframework.konet.user.model.SettleTrxDTO dto,
		                                           HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getTrxSeq()==null) return ResponseEntity.status(400).body("전표 키가 필요합니다.");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):""));
				dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteSettleTrx(dto)));
			} catch (Exception e) { log.error(" settleDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/mangr/custLedger.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> custLedger(@ModelAttribute("DTO") egovframework.konet.user.model.SettleTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectCustLedger(dto));
			return response;
		}

		/* ===== 거래처별 받을금액·지급할금액 (2026-07-26 신설) — 원장관리 ▸ 조회 전용 =====
		   전 거래처 × 월 한 번에 내려주고 화면에서 잔액 누계·이력으로 접는다(기간 파라미터 없음).
		   잔액은 '전 기간 누계'라 기간을 걸면 잔액이 아니게 되기 때문. 자세한 근거는 SQL 주석 참조.
		   ※ 2026-07-27 에 추가된 '특정일자'는 이 잔액과 무관하다 — 아래 selectCustDayDetail(하단 내역) 전용. */
		/* ── 이익현황 (2026-09-28) ── 정보 현황 ▸ 이익현황. 한 조회(selectProfitStat)로 세 화면을 다 그린다 :
		     거래처별 이익 · 상품별 이익 · 거래처별 상품별 이익. 알갱이 = 거래처 × 상품, 접는 것은 화면이 한다.
		     금액 정의는 마감·매출 그래프와 같다(사용자 확정 2026-09-28 「전부 — 마감·매출그래프와 같은 숫자」). */
		/* ── 매입/판매 등록현황 (2026-11-24 사용자 「정보현황에 매입/판매등록현황 — 거래처별·일자별 판매·매입 내역」) ──
		     매입등록·판매등록 전표 머리를 기간으로 한 번 읽고, 거래처별·일자별·거래처×일자·전표별은 화면이 접는다(selectTrxStat 주석 참조).
		     기간이 비거나 틀리면 이번 달로 채운다 — SQL 에 「비면 전체」 갈래를 두지 않으려고(계획 돌려쓰기로 느려진다). 3년을 넘기면 끝에서 3년으로 줄인다. */
		@RequestMapping(value="/mangr/trxStat.do")
		public String trxStat(HttpSession session, Model model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			/* [💬 카톡 공유] (2026-12-09) — 발주서(poReg)와 같은 설정(kakao.properties). 키가 비면 화면이 «내용 복사» 로 물러선다.
			   공개 주소는 화면이 아니라 서버(trxShare)가 만든다 — 아래 「매입/판매 등록현황 카톡 공유」 */
			model.addAttribute("kakaoJsKey", poProp("kakao.js.key"));
			return ".raw/main/mangr/trxStat";
		}
		@RequestMapping(value="/mangr/trxStatList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> trxStatList(@RequestParam(value="frDt", required=false) String frDt,
		                                      @RequestParam(value="toDt", required=false) String toDt,
		                                      HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			Map<String,Object> p = trxStatParam(frDt, toDt, session);
			res.put("data", svc.selectTrxStat(p));
			res.put("frDt", p.get("frDt")); res.put("toDt", p.get("toDt"));   // 실제로 읽은 기간(고쳐졌으면 화면이 그대로 맞춘다)
			res.put("result", "OK");
			return res;
		}
		/* ── 정산서 누락 조회 (2026-11-24 사용자 「발주현황표 대비 정산서 누락 조회화면 구성해줘」) ── 화면 settleGap.jsp · 자료 selectSettleGap(주석 참조).
		     기간 규칙은 매입/판매 등록현황과 같은 trxStatParam(비면 이번 달 · 3년 상한) — SQL 에 「비면 전체」를 두지 않으려고. */
		@RequestMapping(value="/mangr/settleGap.do")
		public String settleGap(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/settleGap";
		}
		@RequestMapping(value="/mangr/settleGapList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> settleGapList(@RequestParam(value="frDt", required=false) String frDt,
		                                        @RequestParam(value="toDt", required=false) String toDt,
		                                        HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			Map<String,Object> p = trxStatParam(frDt, toDt, session);
			res.put("data", svc.selectSettleGap(p));
			res.put("frDt", p.get("frDt")); res.put("toDt", p.get("toDt"));
			res.put("result", "OK");
			return res;
		}
		/* 정산서 누락 조회 — 윗줄을 누르면 아래에 그 납기일자 × 물류센터 × 품목의 발주현황표 줄·정산서 줄 (2026-12-15 사용자 「상단 클릭하면 하단에 보여주게」). 조회만 */
		@RequestMapping(value="/mangr/settleGapDetail.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> settleGapDetail(@RequestParam(value="dlvDt", required=false) String dlvDt,
		                                          @RequestParam(value="dcCd", required=false) String dcCd,
		                                          @RequestParam(value="prodCd", required=false) String prodCd,
		                                          @RequestParam(value="itemCd", required=false) String itemCd,
		                                          HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			String d = dlvDt == null ? "" : dlvDt.replaceAll("[^0-9]", "");
			if (d.length() != 8) { res.put("result", "FAIL"); res.put("msg", "납기일자가 없습니다."); return res; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
			p.put("dlvDt", d);
			p.put("dcCd", dcCd == null ? "" : dcCd.trim().toUpperCase());
			p.put("prodCd", prodCd == null ? "" : prodCd.trim());
			p.put("itemCd", itemCd == null ? "" : itemCd.trim());
			try { res.put("data", svc.selectSettleGapDetail(p)); res.put("result", "OK"); }
			catch (Exception e) { log.error(" settleGapDetail ERR : " + e.getMessage()); res.put("result", "FAIL"); res.put("msg", "상세를 불러오지 못했습니다."); }
			return res;
		}
		/* ── 출고 일마감 (2026-12-14 사용자 「출고를 바로 반영하지 말고 해당일자 마감을 통해서 적용 · 어제까지는 기존대로 · 마감취소 기능도」) ──
		     화면 dayClose.jsp · 목록 selectDayCloseList · 처리 dayCloseAct(C 마감 / X 마감취소). 규칙·시작일은 매퍼 조각 dayCloseOk · 서비스 주석 참조.
		     목록 기간은 trxStatParam 과 같은 다듬기(비면 이번 달) — 다만 끝날짜는 앞날(내일 납기분)도 받는다. */
		@RequestMapping(value="/mangr/dayClose.do")
		public String dayClose(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/dayClose";
		}
		@RequestMapping(value="/mangr/dayCloseList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dayCloseList(@RequestParam(value="frDt", required=false) String frDt,
		                                       @RequestParam(value="toDt", required=false) String toDt,
		                                       HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			try {
				Map<String,Object> p = trxStatParam(frDt, toDt, session);
				res.put("data", svc.selectDayCloseList(p));
				res.put("frDt", p.get("frDt")); res.put("toDt", p.get("toDt"));
				res.put("fromDt", svc.selectDayCloseFrom());
				res.put("result", "OK");
			} catch (Exception e) {
				log.error(" dayCloseList ERROR : " + e.getMessage());
				res.put("result", "FAIL"); res.put("msg", e.getMessage());
			}
			return res;
		}
		/* 날짜 줄 상세 (2026-12-14 「내용 클릭시 정산서와 차이 내용 보여주고 관련내용 보여주고」) — detail = 원천·품목별 출고 + 원장 줄(selectDayCloseDetail) ·
		     gap = 그 날짜의 발주현황표 ↔ 정산서 짝 안 맞는 줄(정산서 누락 조회와 같은 selectSettleGap). gap 이 실패해도 detail 은 보여 준다 */
		@RequestMapping(value="/mangr/dayCloseDetail.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dayCloseDetail(@RequestParam(value="dt", required=false) String dt, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			String d = poStr(dt).replaceAll("[^0-9]", "");
			if (d.length() != 8) { res.put("result", "FAIL"); res.put("msg", "날짜가 올바르지 않습니다."); return res; }
			try {
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", session.getAttribute("s_comp_cd")); p.put("dt", d); p.put("frDt", d); p.put("toDt", d);
				res.put("detail", svc.selectDayCloseDetail(p));
				try { res.put("gap", svc.selectSettleGap(p)); } catch (Exception ge) { log.error(" dayCloseDetail gap WARN : " + ge.getMessage()); res.put("gapErr", "Y"); }
				res.put("dt", d); res.put("result", "OK");
			} catch (Exception e) {
				log.error(" dayCloseDetail ERROR : " + e.getMessage());
				res.put("result", "FAIL"); res.put("msg", e.getMessage());
			}
			return res;
		}
		/* 차이 줄의 근거 (2026-12-14 「차이나는것은 이런근거로 보여주고」) — 그 날짜·품목(·센터)의 발주현황표 원본 줄과 정산서 원본 줄(selectDayCloseEvid) */
		@RequestMapping(value="/mangr/dayCloseEvid.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dayCloseEvid(@RequestParam(value="dt", required=false) String dt,
		                                       @RequestParam(value="prodCd", required=false) String prodCd,
		                                       @RequestParam(value="dcCd", required=false) String dcCd, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			String d = poStr(dt).replaceAll("[^0-9]", "");
			if (d.length() != 8 || poStr(prodCd).isEmpty()) { res.put("result", "FAIL"); res.put("msg", "날짜·품목이 올바르지 않습니다."); return res; }
			try {
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", session.getAttribute("s_comp_cd")); p.put("dt", d); p.put("prodCd", poStr(prodCd)); p.put("dcCd", poStr(dcCd).toUpperCase());
				res.put("data", svc.selectDayCloseEvid(p));
				res.put("result", "OK");
			} catch (Exception e) {
				log.error(" dayCloseEvid ERROR : " + e.getMessage());
				res.put("result", "FAIL"); res.put("msg", e.getMessage());
			}
			return res;
		}
		@RequestMapping(value="/mangr/dayCloseSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dayCloseSave(@RequestParam(value="closeDt", required=false) String closeDt,
		                                       @RequestParam(value="act", required=false) String act,
		                                       @RequestParam(value="remark", required=false) String remark,
		                                       HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			try {
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				res.putAll(svc.dayCloseAct(closeDt, act, String.valueOf(session.getAttribute("s_comp_cd")), u, request.getRemoteAddr(), remark));
				res.put("result", "OK");
			} catch (IllegalStateException e) {
				res.put("result", "FAIL"); res.put("msg", e.getMessage());
			} catch (Exception e) {
				log.error(" dayCloseSave ERROR : " + e.getMessage());
				res.put("result", "FAIL"); res.put("msg", "처리하지 못했습니다 — " + e.getMessage());
			}
			return res;
		}
		/* 엑셀·인쇄 「원장」(상품 줄) — 목록과 같은 기간 규칙(trxStatParam). 누를 때만 부른다(화면 목록은 머리만 읽어 가볍게) */
		@RequestMapping(value="/mangr/trxStatLines.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> trxStatLines(@RequestParam(value="frDt", required=false) String frDt,
		                                       @RequestParam(value="toDt", required=false) String toDt,
		                                       HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			Map<String,Object> p = trxStatParam(frDt, toDt, session);
			res.put("data", svc.selectTrxStatLine(p));
			res.put("frDt", p.get("frDt")); res.put("toDt", p.get("toDt"));
			res.put("result", "OK");
			return res;
		}
		/** 매입/판매 등록현황 기간 — 비거나 틀리면 이번 달 · 거꾸로면 바꿈 · 3년 넘으면 끝에서 3년 (SQL 에 「비면 전체」 갈래를 두지 않으려고) */
		private Map<String,Object> trxStatParam(String frDt, String toDt, HttpSession session) {
			return trxStatParamOf(frDt, toDt, session.getAttribute("s_comp_cd"));
		}
		/** 같은 기간 규칙, 회사만 밖에서 받는다 — 공개 주소(/pub/trx.do)는 세션이 없어 «보낸 줄이 실어 온 회사»를 쓴다 (2026-12-09) */
		private Map<String,Object> trxStatParamOf(String frDt, String toDt, Object compCd) {
			String f = poStr(frDt).replace("-", ""), t = poStr(toDt).replace("-", "");
			java.time.format.DateTimeFormatter F8 = java.time.format.DateTimeFormatter.BASIC_ISO_DATE;
			java.time.LocalDate fd, td;
			try { fd = java.time.LocalDate.parse(f, F8); td = java.time.LocalDate.parse(t, F8); }
			catch (Exception e) { td = java.time.LocalDate.now(); fd = td.withDayOfMonth(1); }
			if (fd.isAfter(td)) { java.time.LocalDate x = fd; fd = td; td = x; }
			if (fd.isBefore(td.minusYears(3))) fd = td.minusYears(3);
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", compCd);
			p.put("frDt", fd.format(F8));
			p.put("toDt", td.format(F8));
			return p;
		}
		/* ── 매입/판매 등록현황 카톡 공유 = 발주서처럼 «로그인 없이 그 내용만 보는 공개 주소» (2026-12-09 사용자 「발주서등록에서 카톡공유처럼」) ──
		     발주서 · 거래명세서는 «전표»에 토큰이 있지만 이 화면은 전표가 아니라 «조회 조건»(기간 · 구분 · 탭 · 출력 · 거래처)을 보낸다.
		     그래서 보낼 때마다 전송이력(TBL_SEND_HIST · DOC_GB='TRX') 한 줄을 남기고, 그 줄의 열쇠(TRACK_KEY)가 곧 공개 주소다 — /pub/trx.do?k=열쇠.
		     ★조건은 그 줄의 MEMO 에만 있다. 공개 쪽은 주소로 조건을 받지 않는다 — 받은 사람이 주소를 고쳐 다른 거래처를 볼 길이 없다.
		     ★거래처 칸이 빈 공유는 만들지도 열지도 않는다 — 회사 전체 전표가 공개 주소로 나가면 안 된다.
		     ★공개 조회(trxPublicData)는 거래처 · 구분을 «서버에서» 거른다. 로그인 화면의 목록은 기간 전체를 받아 화면이 거르지만, 공개 쪽은 그 거래처 줄만 내려보낸다.
		     ★자료는 열 때마다 새로 읽는다(발주서 공개 페이지와 같다) — 보낸 뒤 전표를 고치면 고친 값이 보인다. */
		@RequestMapping(value="/mangr/trxShare.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> trxShare(@RequestParam(value="frDt", required=false) String frDt,
		                                   @RequestParam(value="toDt", required=false) String toDt,
		                                   @RequestParam(value="gb", required=false) String gb,
		                                   @RequestParam(value="v", required=false) String view,
		                                   @RequestParam(value="out", required=false) String out,
		                                   @RequestParam(value="q", required=false) String q,
		                                   @RequestParam(value="sendGb", required=false) String sendGb,
		                                   @RequestParam(value="vendorCd", required=false) String vendorCd,
		                                   @RequestParam(value="vendorNm", required=false) String vendorNm,
		                                   @RequestParam(value="totAmt", required=false) Double totAmt,
		                                   @RequestParam(value="ck", required=false) String ck,
		                                   HttpServletRequest request, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("error", "로그인이 끊겼습니다. 다시 로그인해 주세요."); return res; }
			String qq = poCut(poStr(q), 100);
			/* ck=1 (2026-12-09 사용자 「거래처별에서 거래처 선택했을때도 카톡공유되게」) — 거래처별 탭에서 줄을 눌러 고른 거래처 «하나»를 보낸다.
			   그 거래처 = 이 줄의 VENDOR_CD(없으면 VENDOR_NM). 공개 조회가 그 값과 «똑같은» 거래처 줄만 내려보낸다(q 가 있으면 그것도 같이 건다).
			   거래처 칸도 비고 고른 거래처도 없으면 만들어 주지 않는다 — 공개 주소가 회사 전체 전표를 열게 되므로 */
			boolean ckOn = "1".equals(ck);
			if (ckOn && poStr(vendorCd).isEmpty() && poStr(vendorNm).isEmpty()) { res.put("error", "거래처가 없는 전표는 공유할 수 없습니다."); return res; }
			if (qq.isEmpty() && !ckOn) { res.put("error", "거래처 칸에 거래처를 입력하거나 거래처별 탭에서 거래처를 골라 주세요."); return res; }
			try {
				Map<String,Object> d = trxStatParam(frDt, toDt, session);
				String g = ("S".equals(gb) || "P".equals(gb)) ? gb : "";
				String vw = ("cust".equals(view) || "cd".equals(view) || "doc".equals(view)) ? view : "day";
				String o = "ledger".equals(out) ? "ledger" : "tab";
				String key = sendHistKey();
				String url = poShareBase(request) + "/pub/trx.do?k=" + key;
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", String.valueOf(session.getAttribute("s_comp_cd")));
				p.put("docGb", "TRX"); p.put("docSeq", 0L); p.put("docDt", d.get("toDt"));
				p.put("vendorCd", poCut(vendorCd, 20)); p.put("vendorNm", poCut(vendorNm, 100));
				p.put("sendGb", "LINK".equals(sendGb) ? "LINK" : "KAKAO");
				/* ★거래처(q)는 맨 끝 — 글 안에 & 나 = 가 있어도 «&q= 뒤 전부»로 되읽는다(trxPublicData) */
				p.put("memo", "fr=" + d.get("frDt") + "&to=" + d.get("toDt") + "&gb=" + g + "&v=" + vw + "&out=" + o + (ckOn ? "&ck=1" : "") + "&q=" + qq);
				p.put("shareUrl", url); p.put("totAmt", totAmt); p.put("resultGb", "OK"); p.put("trackKey", key);
				p.put("regUser", session.getAttribute("s_user_id") == null ? "" : String.valueOf(session.getAttribute("s_user_id")));
				p.put("regIp", request.getRemoteAddr());
				svc.insertSendHist(p);
				res.put("url", url);
			} catch (Exception e) {
				log.error(" trxShare ERROR : " + e.getMessage());
				res.put("error", "공유 주소를 만들지 못했습니다.");
			}
			return res;
		}
		/** ★공개 등록현황 — 카톡 카드가 여는 주소. 로그인 없이 열쇠만으로 «그때 보낸 조건의 인쇄 내용»만 본다. 화면은 trxStat.jsp 가 공개 모양(pub)으로 그린다 */
		@RequestMapping(value="/pub/trx.do")
		public String trxPublic(@RequestParam(value="k", required=false) String key, Model model) {
			model.addAttribute("pub", "Y");
			model.addAttribute("pubKey", (key != null && key.matches("[0-9a-f]{20}")) ? key : "");
			return ".raw/main/mangr/trxStat";
		}
		/** 공개 등록현황의 자료 — 열쇠가 틀리면 아무것도 주지 않는다(result=FAIL). 조건은 보낸 줄의 MEMO 에서만 읽는다 */
		@RequestMapping(value="/pub/trxData.do")
		@ResponseBody
		public Map<String,Object> trxPublicData(@RequestParam(value="k", required=false) String key) {
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("result", "FAIL");
			if (key == null || !key.matches("[0-9a-f]{20}")) return res;
			try {
				Map<String,Object> kp = new HashMap<String,Object>(); kp.put("trackKey", key); kp.put("docGb", "TRX");
				Map<String,Object> h = svc.selectSendHistByKey(kp);
				if (h == null) return res;
				String memo = h.get("memo") == null ? "" : String.valueOf(h.get("memo"));
				String compCd = poStr(h.get("compCd"));
				int qi = memo.indexOf("&q=");
				if (qi < 0 || compCd.isEmpty()) return res;
				String q = memo.substring(qi + 3).trim();
				Map<String,String> a = new HashMap<String,String>();
				for (String kv : memo.substring(0, qi).split("&")) { int e = kv.indexOf('='); if (e > 0) a.put(kv.substring(0, e), kv.substring(e + 1)); }
				/* ck=1 = 거래처별 탭에서 고른 거래처 하나(2026-12-09) — 그 거래처는 보낸 줄의 VENDOR_CD(없으면 VENDOR_NM). 둘 다 비면 열지 않는다 */
				boolean ckOn = "1".equals(a.get("ck"));
				String ckCd = ckOn ? poStr(h.get("vendorCd")) : "", ckNm = ckOn ? poStr(h.get("vendorNm")) : "";
				if (ckOn && ckCd.isEmpty() && ckNm.isEmpty()) return res;
				if (q.isEmpty() && !ckOn) return res;   /* 거래처 없는 공유는 열지 않는다 */
				String gb = ("S".equals(a.get("gb")) || "P".equals(a.get("gb"))) ? a.get("gb") : "";
				String out = "ledger".equals(a.get("out")) ? "ledger" : "tab";
				Map<String,Object> p = trxStatParamOf(a.get("fr"), a.get("to"), compCd);
				res.put("data", trxPubPick(svc.selectTrxStat(p), gb, q, ckOn, ckCd, ckNm));
				if ("ledger".equals(out)) res.put("lines", trxPubPick(svc.selectTrxStatLine(p), gb, q, ckOn, ckCd, ckNm));   /* 상품별 원장으로 보냈을 때만 줄까지 */
				Map<String,Object> c = new HashMap<String,Object>(); c.put("compCd", compCd);
				Map<String,Object> comp = svc.selectCompInfo(c);
				res.put("compNm", comp == null ? "" : poStr(comp.get("compNm")));
				res.put("fr", p.get("frDt")); res.put("to", p.get("toDt")); res.put("gb", gb);
				res.put("v", poStr(a.get("v"))); res.put("out", out); res.put("q", q);
				res.put("result", "OK");
				sendHistView(key, "TRX");   /* 읽음 · 열람 — 그 전송 한 줄의 횟수만 올린다 */
			} catch (Exception e) {
				log.error(" trxPublicData ERROR : " + e.getMessage());
				res.remove("data"); res.remove("lines"); res.put("result", "FAIL");
			}
			return res;
		}
		/** 화면의 picked() · lineHit() 과 같은 규칙 — 구분이 맞고, «거래처 이름 · 코드 · 전표번호»를 이은 글에 찾는 글이 들어 있는 줄만 남긴다 */
		/*  ckOn = 거래처별 탭에서 고른 거래처 하나만(화면의 custKey 와 같은 규칙) — 코드가 있으면 코드가 같은 줄, 코드가 없는 거래처면 «코드 없는 줄 가운데» 이름이 같은 줄 */
		private static java.util.List<Map<String,Object>> trxPubPick(java.util.List<Map<String,Object>> all, String gb, String q, boolean ckOn, String ckCd, String ckNm) {
			java.util.List<Map<String,Object>> out = new java.util.ArrayList<Map<String,Object>>();
			if (all == null) return out;
			String qq = q.toLowerCase(java.util.Locale.ROOT);
			for (Map<String,Object> r : all) {
				if (!gb.isEmpty() && !gb.equals(poStr(r.get("gb")))) continue;
				if (ckOn) {
					String rc = poStr(r.get("custCd"));
					if (!ckCd.isEmpty()) { if (!ckCd.equals(rc)) continue; }
					else if (!rc.isEmpty() || !ckNm.equals(poStr(r.get("custNm")))) continue;
				}
				String hay = (trxPubTxt(r.get("custNm")) + " " + trxPubTxt(r.get("custCd")) + " " + trxPubTxt(r.get("docNo"))).toLowerCase(java.util.Locale.ROOT);
				if (hay.indexOf(qq) >= 0) out.add(r);
			}
			return out;
		}
		private static String trxPubTxt(Object o) { return o == null ? "" : String.valueOf(o); }
		@RequestMapping(value="/mangr/profitStat.do")
		public String profitStat(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/profitStat";
		}
		@RequestMapping(value="/mangr/profitStatList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> profitStatList(@RequestParam(value="frDt", required=false) String frDt,
		                                         @RequestParam(value="toDt", required=false) String toDt,
		                                         @RequestParam(value="bizCd", required=false) String bizCd,
		                                         @RequestParam(value="byYm", required=false) String byYm,
		                                         HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd"));
			p.put("frDt", poStr(frDt).replace("-", ""));    // 화면은 'YYYY-MM-DD' 로 보낸다 — DB 는 'YYYYMMDD'
			p.put("toDt", poStr(toDt).replace("-", ""));
			p.put("bizCd", poStr(bizCd));
			/* 달별 묶음 (2026-12-15 「한 번에 조회하도록」) — 월별 이익 세 화면이 byYm=Y 로 부른다. 줄마다 ym(YYYYMM)이 붙어 온다(매퍼 selectProfitStat 머리말).
			   ★응답에 byYm:"Y" 를 실어 준다 — 화면이 옛 서버(이 값을 모르는 WAR)와 가려서, 옛 서버면 달마다 따로 부르는 종전 길로 간다.
			   월별 화면은 수금액·할인액을 안 쓰므로 그 조회는 건너뛴다. */
			boolean ym = "Y".equals(poStr(byYm));
			if (ym) { p.put("byYm", "Y"); res.put("byYm", "Y"); }
			res.put("data", svc.selectProfitStat(p));
			if (ym) { res.put("recv", new java.util.ArrayList<Object>()); res.put("result", "OK"); return res; }
			/* 수금액·할인액은 상품 축이 없어 따로 읽어 화면이 거래처에 갖다 붙인다.
			   ★판매전표와 같은 성격(거래처 단위·사업장 칸 없음)이라 사업장을 골라도 그대로 보낸다
			     (2026-09-28 사용자 확정 「사업장 골라도 빼지 말 것」). */
			res.put("recv", svc.selectProfitRecv(p));
			res.put("result", "OK");
			return res;
		}

		/* 이익현황 — 상품코드가 없는 줄의 근거 (2026-12-15 「해당 근거 팁으로 보여줘요」) : {frDt, toDt} → {data:[{src(S 정산서·O 출고·T 판매전표), itemCd, itemNm, cnt, amt, frDt, toDt}]}
		   화면(profitStat.jsp)이 «상품코드 빈 줄이 있을 때만» 부른다 — 빈 코드 칸의 툴팁에 쓴다. */
		@RequestMapping(value="/mangr/profitNoProd.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> profitNoProd(@RequestParam(value="frDt", required=false) String frDt,
		                                       @RequestParam(value="toDt", required=false) String toDt,
		                                       HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { res.put("result", "FAIL"); res.put("login", "N"); return res; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd"));
			p.put("frDt", poStr(frDt).replace("-", ""));
			p.put("toDt", poStr(toDt).replace("-", ""));
			res.put("data", svc.selectProfitNoProd(p));
			res.put("result", "OK");
			return res;
		}

		@RequestMapping(value="/mangr/custBalance.do")
		public String custBalance(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/custBalance";
		}
		@RequestMapping(value="/mangr/selectCustBalance.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectCustBalance(@ModelAttribute("DTO") egovframework.konet.user.model.SettleTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectCustBalance(dto));
			return response;
		}
		/* 위 화면 하단 — 고른 거래처의 **특정일자 하루** 건별 내역(출고·매입·입금·출금).
		   ★위 잔액(누계)과는 별개다. 한 표에 섞었다가 "너무 복잡"하다는 지적으로 갈라 놓은 것이니 다시 섞지 말 것.
		   파라미터 = custCd + trxDt. */
		@RequestMapping(value="/mangr/selectCustDayDetail.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectCustDayDetail(@ModelAttribute("DTO") egovframework.konet.user.model.SettleTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectCustDayDetail(dto));
			return response;
		}

		/* ===== 일계장 (2026-07-26 신설) — 하루치 거래처별 매출·매입·수금·지급 + 전일잔액 =====
		   금액 규칙은 거래처별 채권·채무(selectCustBalance)와 같고 낟알만 일자다. 조회 전용·인쇄용. */
		@RequestMapping(value="/mangr/dayBook.do")
		public String dayBook(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/dayBook";
		}
		@RequestMapping(value="/mangr/selectDayBook.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> selectDayBook(@ModelAttribute("DTO") egovframework.konet.user.model.SettleTrxDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectDayBook(dto));
			return response;
		}

		/* ===== 종합실적 (2026-11-11) — 정보 현황 ▸ 진행 현황 아래. 홀세일 「종합실적」 옮김 =====
		   화면 mangr/perfSummary.jsp(셸 iframe) · 재료 /mangr/perfData.do(전표 낱줄+지출) · 목록 /mangr/perfInit.do(담당사원·창고).
		   셈(기간계·일계·사원별·상세보기)은 전부 화면이 한다 — 서비스 selectPerfData 머리말. 로그인 없으면 자료도 막는다. */
		@RequestMapping(value="/mangr/perfSummary.do")
		public String perfSummary(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			if (!isChief(session)) return "redirect:/main.do";   // ★총괄관리자만(2026-11-11) — 메뉴 숨김 + 직접 URL 차단(비용 등록과 같은 식)
			return ".raw/main/mangr/perfSummary";
		}
		@RequestMapping(value="/mangr/perfInit.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> perfInit(HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { Map<String,Object> r = new HashMap<String,Object>(); r.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return r; }
			Map<String,Object> p = new HashMap<String,Object>();
			if (!isChief(session)) { Map<String,Object> r = new HashMap<String,Object>(); r.put("error", "총괄관리자만 볼 수 있습니다."); return r; }
			p.put("compCd", session.getAttribute("s_comp_cd"));
			return svc.selectPerfInit(p);
		}
		@RequestMapping(value="/mangr/perfData.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> perfData(@RequestParam(value="frDt", required=false) String frDt,
		                                   @RequestParam(value="toDt", required=false) String toDt,
		                                   @RequestParam(value="mgrCd", required=false) String mgrCd,
		                                   @RequestParam(value="whCd", required=false) String whCd,
		                                   @RequestParam(value="prodCd", required=false) String prodCd,
		                                   HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) { Map<String,Object> r = new HashMap<String,Object>(); r.put("error", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return r; }
			Map<String,Object> p = new HashMap<String,Object>();
			if (!isChief(session)) { Map<String,Object> r = new HashMap<String,Object>(); r.put("error", "총괄관리자만 볼 수 있습니다."); return r; }
			p.put("compCd", session.getAttribute("s_comp_cd"));
			p.put("frDt", str(frDt) == null ? "" : str(frDt)); p.put("toDt", str(toDt) == null ? "" : str(toDt));
			p.put("mgrCd", str(mgrCd) == null ? "" : str(mgrCd)); p.put("whCd", str(whCd) == null ? "" : str(whCd));
			p.put("prodCd", str(prodCd) == null ? "" : str(prodCd));
			return svc.selectPerfData(p);
		}

		/* ================= 정산 월 마감 — TBL_SETTLE_CLOSE_MST (2026-09-16 P2-g 수금/미수 연동) =================
		   · 수기 장부(receiveMng/paymentMng · TBL_RECEIVE_MST/TBL_PAYMENT_MST 직접 입력) 엔드포인트 14개는 삭제했다 —
		     메뉴에서 내린 2026-07-25 이후 실사용 0. 남긴 것은 월 마감 «상태·확정·해제» 뿐이고 거래처별 채권·채무(custBalance.jsp)가 쓴다.
		   · RCV 확정 = 그 달의 거래처별 이월·매출·수금을 TBL_RECEIVE_MST 에 **스냅샷**으로 굳힌다(서비스 confirmSettleClose).
		   · 확정된 달의 전표 저장·삭제는 **막지 않는다** — 수금·판매 등록 화면이 settleCloseInfo 로 확인창만 띄운다(사용자 방침 「메시지 처리」). */
		@RequestMapping(value="/mangr/settleCloseInfo.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> settleCloseInfo(@RequestParam(value="settleGb", required=false) String settleGb, HttpSession session) throws Exception {
			Map<String,Object> r = new HashMap<String,Object>();
			String gb = (settleGb == null || settleGb.trim().isEmpty()) ? "RCV" : settleGb.trim().toUpperCase();
			String compCd = session.getAttribute("s_comp_cd") == null ? null : String.valueOf(session.getAttribute("s_comp_cd"));
			r.put("closed", svc.selectSettleCloseList(gb, compCd));                                                     // 확정된 달 [{closeYm, confirmDttm, confirmUser}]
			r.put("snap", "RCV".equals(gb) ? svc.selectRcvSnapshot(null, compCd) : new java.util.ArrayList<Object>()); // 확정 스냅샷(전 달 · 거래처별)
			return r;
		}
		@RequestMapping(value="/mangr/settleCloseConfirm.do", method = RequestMethod.POST)
		public ResponseEntity<String> settleCloseConfirm(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String ym = p.get("closeYm") == null ? "" : String.valueOf(p.get("closeYm")).trim();
				String gb = p.get("settleGb") == null ? "RCV" : String.valueOf(p.get("settleGb")).trim().toUpperCase();
				if (ym.replace("-","").length() != 6) return ResponseEntity.status(400).body("마감할 달(YYYY-MM)이 필요합니다.");
				String u = session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"";
				return ResponseEntity.ok(String.valueOf(svc.confirmSettleClose(gb, ym, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")))));
			} catch (Exception e) { log.error(" settleCloseConfirm ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/mangr/settleCloseCancel.do", method = RequestMethod.POST)
		public ResponseEntity<String> settleCloseCancel(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				String ym = p.get("closeYm") == null ? "" : String.valueOf(p.get("closeYm")).trim();
				String gb = p.get("settleGb") == null ? "RCV" : String.valueOf(p.get("settleGb")).trim().toUpperCase();
				if (ym.replace("-","").length() != 6) return ResponseEntity.status(400).body("해제할 달(YYYY-MM)이 필요합니다.");
				String u = session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"";
				return ResponseEntity.ok(String.valueOf(svc.cancelSettleClose(gb, ym, u, String.valueOf(session.getAttribute("s_comp_cd")))));
			} catch (Exception e) { log.error(" settleCloseCancel ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* 총괄관리자 판정(2026-09-17) — 로그인 때 세션 s_main_gu = TBL_USER_MST.MAIN_GU ('1' 총괄관리자 · '2' 부관리자 · '3' 담당자, 공통코드 Z/MAIN_GU).
		   비용 등록·회사/사용자 관리는 총괄만 — 셸 메뉴(logistics_demo2.jsp)가 같은 조건으로 숨기고 여기서 직접 URL 을 막는다. */
		private static boolean isChief(HttpSession session) {
			Object g = session.getAttribute("s_main_gu");
			return g != null && "1".equals(String.valueOf(g).trim());
		}
		/* ================= 비용 등록 (2026-09-16 P2-e) — TBL_EXPENSE_ITEM / TBL_EXPENSE_TRX. 순마진 = 매출총이익 − 비용.
		   마감 확정된 달에 저장해도 막지 않는다(확인창은 화면이) — 확정값에 반영하려면 마감현황에서 다시 확정. ================= */
		@RequestMapping(value="/mangr/expenseReg.do")
		public String expenseReg(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			if (!isChief(session)) return "redirect:/main.do";   // ★총괄관리자만(2026-09-17) — 메뉴 숨김 + 직접 URL 차단
			return ".raw/main/mangr/expenseReg";
		}
		@RequestMapping(value="/mangr/expenseMonth.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> expenseMonth(@RequestParam(value="ym", required=false) String ym, HttpSession session) throws Exception {
			String compCd = session.getAttribute("s_comp_cd") == null ? null : String.valueOf(session.getAttribute("s_comp_cd"));
			return svc.selectExpenseMonth(ym, compCd);
		}
		@RequestMapping(value="/mangr/expenseItemSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> expenseItemSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				if (!isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 비용을 등록할 수 있습니다.");
				String cd = p.get("itemCd") == null ? "" : String.valueOf(p.get("itemCd")).trim().toUpperCase();
				String nm = p.get("itemNm") == null ? "" : String.valueOf(p.get("itemNm")).trim();
				if (!cd.matches("[A-Z0-9_]{1,20}")) return ResponseEntity.status(400).body("항목코드는 영문 대문자·숫자·_ 1~20자입니다.");
				if (nm.isEmpty()) return ResponseEntity.status(400).body("항목 이름이 필요합니다.");
				int so = 0; try { so = (int) Double.parseDouble(String.valueOf(p.get("sortOrd"))); } catch (Exception e) { so = 0; }
				p.put("itemCd", cd); p.put("itemNm", nm); p.put("sortOrd", so);
				p.put("itemGb", "VAR".equals(p.get("itemGb")) ? "VAR" : "FIX");
				p.put("useYn", "N".equals(p.get("useYn")) ? "N" : "Y");
				p.put("compCd", session.getAttribute("s_comp_cd"));
				p.put("regUser", session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):""); p.put("regIp", request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.saveExpenseItem(p)));
			} catch (Exception e) { log.error(" expenseItemSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/expenseSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> expenseSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				if (!isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 비용을 등록할 수 있습니다.");
				String ym = p.get("ym") == null ? "" : String.valueOf(p.get("ym")).trim();
				if (ym.replace("-","").length() != 6) return ResponseEntity.status(400).body("귀속월(YYYY-MM)이 필요합니다.");
				List<Map<String,Object>> rows = (List<Map<String,Object>>) p.get("rows");
				String u = session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"";
				return ResponseEntity.ok(String.valueOf(svc.saveExpenseTrx(rows, ym, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")))));
			} catch (Exception e) { log.error(" expenseSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 비용 내역 저장(2026-09-17) — {ym, itemCd, rows:[{dtlSeq, del, expDt, title, amt, remark, chkYn}]}. 한 항목의 그 달 목록을 통째로 받는다 */
		@SuppressWarnings("unchecked")
		/* 비용 등록 — 한 달을 다른 달로 복사 (2026-09-21) — body {fromYm, toYm, overwrite:'Y'|'N'}. 총괄관리자만 */
		@RequestMapping(value="/mangr/expenseCopy.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> expenseCopy(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session, javax.servlet.http.HttpServletResponse response) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { response.setStatus(401); res.put("error", "로그인이 필요합니다."); return res; }
				if (!isChief(session)) { response.setStatus(403); res.put("error", "총괄관리자만 비용을 등록할 수 있습니다."); return res; }
				String f = p.get("fromYm") == null ? "" : String.valueOf(p.get("fromYm")).replace("-", "").trim();
				String t = p.get("toYm") == null ? "" : String.valueOf(p.get("toYm")).replace("-", "").trim();
				if (!f.matches("[0-9]{6}") || !t.matches("[0-9]{6}")) { response.setStatus(400); res.put("error", "보내는 달·받는 달(YYYY-MM)이 필요합니다."); return res; }
				if (f.equals(t)) { response.setStatus(400); res.put("error", "같은 달로는 복사할 수 없습니다."); return res; }
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				return svc.saveExpenseCopy(f, t, "Y".equals(String.valueOf(p.get("overwrite"))), u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")));
			} catch (Exception e) { log.error(" expenseCopy ERROR : " + e.getMessage()); response.setStatus(500); res.put("error", e.getMessage()); return res; }
		}
		@RequestMapping(value="/mangr/expenseDtlSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> expenseDtlSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				if (!isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 비용을 등록할 수 있습니다.");
				String ym = p.get("ym") == null ? "" : String.valueOf(p.get("ym")).trim();
				if (ym.replace("-","").length() != 6) return ResponseEntity.status(400).body("귀속월(YYYY-MM)이 필요합니다.");
				String cd = p.get("itemCd") == null ? "" : String.valueOf(p.get("itemCd")).trim().toUpperCase();
				if (!cd.matches("[A-Z0-9_]{1,20}")) return ResponseEntity.status(400).body("비용 항목 코드가 필요합니다.");
				List<Map<String,Object>> rows = (List<Map<String,Object>>) p.get("rows");
				String u = session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"";
				return ResponseEntity.ok(String.valueOf(svc.saveExpenseDtl(rows, ym, cd, u, request.getRemoteAddr(), String.valueOf(session.getAttribute("s_comp_cd")))));
			} catch (Exception e) { log.error(" expenseDtlSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= 창고 (2026-09-16 P3 1단계) — 창고 관리(whMng) · 창고별 재고현황(whStock) · 창고 이동 ================= */
		@RequestMapping(value="/prod/whMng.do")
		public String whMng(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/whMng";
		}
		/* ★창고 이동 (품목별) (2026-12-17 사용자 「매입발생은 처음 창고지정으로 끝나고 그 후 창고이동은 별도 화면 관리로 · 품목별 관리」) — 저장·취소·조회는 기존 stockMove*.do · whStockList.do · whStockHist.do */
		@RequestMapping(value="/prod/whMove.do")
		public String whMove(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/whMove";
		}
		@RequestMapping(value="/prod/whStock.do")
		public String whStock(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/whStock";
		}
		/* ★창고별 입고현황 (2026-12-17 사용자 「창고별 입고현황 메뉴추가」) — 창고별재고관리 메뉴. 기간 안 매입 입고·반품(+ 고르면 창고 이동 입고)을 창고별로 */
		@RequestMapping(value="/prod/whIn.do")
		public String whIn(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/whIn";
		}
		@RequestMapping(value="/prod/whInList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> whInList(@RequestParam(value="frDt") String frDt, @RequestParam(value="toDt") String toDt,
				@RequestParam(value="inclMove", required=false) String inclMove, HttpSession session) throws Exception {
			Map<String,Object> r = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { r.put("result", "LOGIN"); return r; }
			String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
			String fr = frDt == null ? "" : frDt.replace("-", "").trim(), to = toDt == null ? "" : toDt.replace("-", "").trim();
			if (!fr.matches("\\d{8}") || !to.matches("\\d{8}")) { r.put("result", "FAIL"); r.put("msg", "기간을 YYYY-MM-DD 로 넣어 주세요."); return r; }
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", compCd); p.put("frDt", fr); p.put("toDt", to); p.put("inclMove", "Y".equalsIgnoreCase(inclMove) ? "Y" : "N");
			r.put("wh", svc.selectWhList(compCd, false));
			r.put("data", svc.selectWhInList(p));
			r.put("result", "OK");
			return r;
		}
		/* 창고 목록 — useOnly=Y 면 사용 중인 창고만(전표 셀렉트용). qty = 창고별 현재고 합(창고 관리 표시·사용 끄기 가드) */
		@RequestMapping(value="/prod/whList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> whList(@RequestParam(value="useOnly", required=false) String useOnly, HttpSession session) throws Exception {
			String compCd = session.getAttribute("s_comp_cd") == null ? null : String.valueOf(session.getAttribute("s_comp_cd"));
			Map<String,Object> r = new HashMap<String,Object>();
			java.util.List<Map<String,Object>> whs = svc.selectWhList(compCd, "Y".equalsIgnoreCase(useOnly));
			r.put("data", whs);
			r.put("siteOk", (!whs.isEmpty() && whs.get(0).containsKey("siteNm")) ? "Y" : "N");   // 사업장 칸이 DB 에 있는지 (2026-12-16) — 없으면 화면이 사업장 칸을 감추고 안내만
			r.put("qty", "Y".equalsIgnoreCase(useOnly) ? new HashMap<String,Object>() : svc.selectWhQtyMap(compCd));
			return r;
		}
		@RequestMapping(value="/prod/whSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> whSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				String cd = p.get("whCd") == null ? "" : String.valueOf(p.get("whCd")).trim().toUpperCase();
				String nm = p.get("whNm") == null ? "" : String.valueOf(p.get("whNm")).trim();
				if (!cd.matches("[A-Z0-9_]{1,20}")) return ResponseEntity.status(400).body("창고코드는 영문 대문자·숫자·_ 1~20자입니다.");
				if (nm.isEmpty()) return ResponseEntity.status(400).body("창고 이름이 필요합니다.");
				boolean def = "Y".equals(p.get("defaultYn")), use = !"N".equals(p.get("useYn"));
				if (def && !use) return ResponseEntity.status(400).body("기본창고는 사용을 끌 수 없습니다 — 먼저 다른 창고를 기본으로 두세요.");
				int so = 0; try { so = (int) Double.parseDouble(String.valueOf(p.get("sortOrd"))); } catch (Exception e) { so = 0; }
				p.put("whCd", cd); p.put("whNm", nm); p.put("defaultYn", def ? "Y" : "N"); p.put("useYn", use ? "Y" : "N"); p.put("sortOrd", so);
				if (p.containsKey("siteNm")) {   // 사업장·본사 여부 (2026-12-16) — 화면이 보낼 때만
					String site = p.get("siteNm") == null ? "" : String.valueOf(p.get("siteNm")).trim();
					if (site.length() > 50) return ResponseEntity.status(400).body("사업장 이름은 50자까지입니다.");
					p.put("siteNm", site); p.put("hqYn", "Y".equals(p.get("hqYn")) ? "Y" : "N");
				}
				p.put("compCd", session.getAttribute("s_comp_cd"));
				p.put("regUser", String.valueOf(session.getAttribute("s_user_id"))); p.put("regIp", request.getRemoteAddr());
				int saved = svc.saveWhMst(p);
				if ("Y".equals(p.get("siteErr"))) return ResponseEntity.ok("SITE_SKIP");   // 창고는 저장됐고 사업장 칸만 못 넣음(DB 스크립트 전) — 화면이 알린다
				return ResponseEntity.ok(String.valueOf(saved));
			} catch (Exception e) { log.error(" whSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* ★창고 삭제 (2026-12-16 사용자 「제거해주세요」) — 한 번도 안 쓴 창고만. 기본창고·이력 있는 창고는 409 로 이유를 돌려준다(끄기는 「사용 = 아니오」) */
		@RequestMapping(value="/prod/whDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> whDelete(@RequestBody Map<String,Object> p, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				String cd = p.get("whCd") == null ? "" : String.valueOf(p.get("whCd")).trim().toUpperCase();
				if (!cd.matches("[A-Z0-9_]{1,20}")) return ResponseEntity.status(400).body("창고코드가 올바르지 않습니다.");
				String comp = String.valueOf(session.getAttribute("s_comp_cd"));
				Map<String,Object> hit = null;
				for (Map<String,Object> w : svc.selectWhList(comp, false)) { if (w != null && cd.equals(String.valueOf(w.get("whCd")))) { hit = w; break; } }
				if (hit == null) return ResponseEntity.status(404).body("그 창고가 없습니다 — 이미 지워졌을 수 있습니다.");
				if ("Y".equals(String.valueOf(hit.get("defaultYn")))) return ResponseEntity.status(409).body("기본창고는 지울 수 없습니다 — 먼저 다른 창고를 기본으로 두세요.");
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", comp); q.put("whCd", cd);
				int n = svc.deleteWhMst(q);
				if (n <= 0) return ResponseEntity.status(409).body("이 창고에는 재고·전표 이력이 있어 지울 수 없습니다 — 「사용 = 아니오」로 꺼 주세요.");
				log.info(" whDelete " + cd + " by " + session.getAttribute("s_user_id"));
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" whDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 품목 × 창고 현재고 — 창고별 재고현황·창고 이동의 재고 확인. wh 도 함께(열 머리) */
		@RequestMapping(value="/prod/whStockList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> whStockList(@ModelAttribute("DTO") egovframework.konet.user.model.StockMstDTO dto, HttpSession session) throws Exception {
			String compCd = session.getAttribute("s_comp_cd") == null ? null : String.valueOf(session.getAttribute("s_comp_cd"));
			dto.setCompCd(compCd);
			Map<String,Object> r = new HashMap<String,Object>();
			r.put("wh", svc.selectWhList(compCd, false));
			r.put("data", svc.selectStockByWh(dto));
			return r;
		}
		@RequestMapping(value="/prod/stockMoveList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockMoveList(@RequestParam(value="fromDt", required=false) String fromDt, @RequestParam(value="toDt", required=false) String toDt, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd")); p.put("fromDt", fromDt); p.put("toDt", toDt);
			Map<String,Object> r = new HashMap<String,Object>(); r.put("data", svc.selectStockMoveList(p));
			return r;
		}
		/* 업무 알림판 「🔁 창고이동」 (2026-12-21) — 이동 + 그 이동 바로 뒤 보낸·받은 창고 재고 */
		@RequestMapping(value="/prod/stockMoveBoard.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockMoveBoard(@RequestParam(value="fromDt", required=false) String fromDt, @RequestParam(value="toDt", required=false) String toDt, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd")); p.put("fromDt", fromDt); p.put("toDt", toDt);
			Map<String,Object> r = new HashMap<String,Object>(); r.put("data", svc.selectStockMoveBoard(p));
			return r;
		}
		/* 창고별 재고현황 아래 「일자별 입·출고」 (2026-12-16) — 한 품목 · 기간 → {rows 원장 줄, bal 기간 앞날까지 창고별 재고, closed 일마감한 날} */
		@RequestMapping(value="/prod/whStockHist.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> whStockHist(@RequestParam(value="prodCd") String prodCd, @RequestParam(value="frDt") String frDt, @RequestParam(value="toDt") String toDt, HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd")); p.put("prodCd", prodCd.trim()); p.put("frDt", frDt); p.put("toDt", toDt);
			return svc.selectWhStockHist(p);
		}
		@RequestMapping(value="/prod/stockMoveSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> stockMoveSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				String fr = str(p.get("fromWh")).trim(), to = str(p.get("toWh")).trim(), cd = str(p.get("prodCd")).trim();
				long qty = Math.round(Double.parseDouble(String.valueOf(p.get("qty") == null ? "0" : p.get("qty"))));
				if (str(p.get("trxDt")).trim().isEmpty()) return ResponseEntity.status(400).body("이동일자가 필요합니다.");
				if (fr.isEmpty() || to.isEmpty() || fr.equals(to)) return ResponseEntity.status(400).body("보내는 창고와 받는 창고를 다르게 고르세요.");
				if (cd.isEmpty()) return ResponseEntity.status(400).body("품목코드가 필요합니다.");
				if (qty <= 0) return ResponseEntity.status(400).body("수량은 1 이상이어야 합니다.");
				p.put("fromWh", fr); p.put("toWh", to); p.put("prodCd", cd); p.put("qty", qty);
				p.put("compCd", session.getAttribute("s_comp_cd"));
				p.put("regUser", String.valueOf(session.getAttribute("s_user_id"))); p.put("regIp", request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.saveStockMove(p)));
			} catch (Exception e) { log.error(" stockMoveSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/stockMoveCancel.do", method = RequestMethod.POST)
		public ResponseEntity<String> stockMoveCancel(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				String refNo = str(p.get("refNo")).trim();
				if (!refNo.startsWith("MV")) return ResponseEntity.status(400).body("이동 번호가 아닙니다.");
				p.put("refNo", refNo); p.put("compCd", session.getAttribute("s_comp_cd"));
				p.put("updUser", String.valueOf(session.getAttribute("s_user_id"))); p.put("updIp", request.getRemoteAddr());
				int n = svc.cancelStockMove(p);
				if (n == 0) return ResponseEntity.status(404).body("이미 취소됐거나 없는 이동입니다.");
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" stockMoveCancel ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= 택배 「출력됨」 서버 저장 · 출고장 표 (2026-09-16 P3) =================
		   · parcelPrintList/Mark : 택배출고관리가 엑셀에 담은 줄(출고일자×사업장×품목명)을 서버에 남긴다 — PC 를 바꿔도 「출력됨」이 보인다.
		   · dcList : 출고장(삼성 센터) 표(TBL_DC_MST) — asset/js/dc-map.js 가 읽어 다섯 화면의 상수를 갈아 채운다. */
		@RequestMapping(value="/shipout/parcelPrintList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> parcelPrintList(@RequestParam(value="frDt", required=false) String frDt, @RequestParam(value="toDt", required=false) String toDt, HttpSession session) throws Exception {
			String compCd = session.getAttribute("s_comp_cd") == null ? null : String.valueOf(session.getAttribute("s_comp_cd"));
			Map<String,Object> r = new HashMap<String,Object>(); r.put("data", svc.selectParcelPrintList(compCd, frDt, toDt));
			return r;
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/shipout/parcelPrintMark.do", method = RequestMethod.POST)
		public ResponseEntity<String> parcelPrintMark(@RequestBody Map<String,Object> p, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				List<Map<String,Object>> rows = (List<Map<String,Object>>) p.get("rows");
				String u = session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"";
				return ResponseEntity.ok(String.valueOf(svc.markParcelPrint(rows, u, String.valueOf(session.getAttribute("s_comp_cd")))));
			} catch (Exception e) { log.error(" parcelPrintMark ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/shipout/dcList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> dcList(HttpSession session) throws Exception {
			String compCd = session.getAttribute("s_comp_cd") == null ? null : String.valueOf(session.getAttribute("s_comp_cd"));
			Map<String,Object> r = new HashMap<String,Object>(); r.put("data", svc.selectDcList(compCd));
			return r;
		}

		/* 출고장 → 창고 매핑 저장 (창고 2단계 2026-09-16) — 창고 관리 화면. 빈 창고 = 기본창고 */
		@RequestMapping(value="/shipout/dcWhSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> dcWhSave(@RequestBody Map<String,Object> p, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return ResponseEntity.status(401).body(ADJ_LOGIN_MSG);
				String dc = str(p.get("dcCd")).trim().toUpperCase(), wh = str(p.get("whCd")).trim().toUpperCase();
				if (dc.isEmpty()) return ResponseEntity.status(400).body("출고장 코드가 필요합니다.");
				p.put("dcCd", dc); p.put("whCd", wh); p.put("compCd", session.getAttribute("s_comp_cd")); p.put("regUser", String.valueOf(session.getAttribute("s_user_id")));
				int n = svc.saveDcWh(p);
				if (n == 0) return ResponseEntity.status(404).body("출고장 " + dc + " 이(가) 표에 없습니다.");
				return ResponseEntity.ok(String.valueOf(n));
			} catch (Exception e) { log.error(" dcWhSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= 상품마스터 (TBL_PROD_MST) ================= */
		@RequestMapping(value="/prod/prodmst.do")
		public String prodmst(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/prodmst";
		}
		/* 상품코드 등록 — 같은 TBL_PROD_MST 를 보는 등록 전용 화면(목록/저장은 아래 prod* 엔드포인트 공용) */
		@RequestMapping(value="/prod/prodcd.do")
		public String prodcd(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/prodcd";
		}
		/* ===== 상품코드 계약(납품기간) 이력 (2026-10-01 「삼성 계약 엑셀 · 신규코드는 납품기간 · 기존코드는 이력관리」) =====
		   상품코드 등록 화면의 [📄 계약 엑셀]이 쓴다. 표(TBL_PROD_CONTRACT)가 아직 없으면 목록은 빈 값 + error 로 알린다(화면이 안내). */
		@RequestMapping(value="/prod/contractList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> prodContractList(HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>(); res.put("data", new java.util.ArrayList<Object>());
			if (session.getAttribute("s_comp_cd") == null) return res;
			String compCd = String.valueOf(session.getAttribute("s_comp_cd"));
			try { svc.applyDueProdContract(compCd); res.put("data", svc.selectProdContractList(compCd)); }
			catch (Exception e) { log.error(" prodContractList ERROR : " + e.getMessage()); res.put("error", "계약 이력 표를 읽지 못했습니다 — DDL(20261001_prod_contract.sql)을 실행했는지 확인하세요."); }
			return res;
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/prod/contractSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> prodContractSave(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				Object o = body.get("rows");
				if (!(o instanceof java.util.List) || ((java.util.List<?>) o).isEmpty()) return ResponseEntity.status(400).body("저장할 줄이 없습니다.");
				java.util.List<Map<String,Object>> rows = (java.util.List<Map<String,Object>>) o;
				if (rows.size() > 2000) return ResponseEntity.status(400).body("한 번에 2,000줄까지만 올릴 수 있습니다.");
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				Map<String,Object> r = svc.saveProdContracts(rows, poStr(body.get("fileNm")), String.valueOf(session.getAttribute("s_comp_cd")), u, request.getRemoteAddr());
				/* ⚠Content-Type 을 text/plain 으로 박지 않는다 */ return ResponseEntity.ok(new com.fasterxml.jackson.databind.ObjectMapper().writeValueAsString(r));
			} catch (Exception e) { log.error(" prodContractSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/contractDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> prodContractDelete(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return ResponseEntity.status(401).body("로그인이 필요합니다.");
				long seq = Math.round(poNum(body.get("contractSeq")));
				if (seq <= 0) return ResponseEntity.status(400).body("지울 계약 줄을 고르세요.");
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				return ResponseEntity.ok(String.valueOf(svc.deleteProdContract(seq, String.valueOf(session.getAttribute("s_comp_cd")), u, request.getRemoteAddr())));
			} catch (Exception e) { log.error(" prodContractDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/prodList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> prodList(@ModelAttribute("DTO") egovframework.konet.user.model.ProdDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			/* ★날짜가 된 계약단가를 판매단가에 먼저 반영한다 (2026-10-01 「기존 시스템은 날짜 도래 시 입력」) — 상품 목록은 판매·발주·재고 화면이 모두 여기서 읽는다.
			     대상이 없으면 0건이라 매번 불러도 된다. 표가 아직 없거나(DDL 전) 실패해도 목록은 그대로 준다. */
			if (session.getAttribute("s_comp_cd") != null) {
				try { svc.applyDueProdContract(String.valueOf(session.getAttribute("s_comp_cd"))); }
				catch (Exception e) { log.error(" applyDueProdContract WARN : " + e.getMessage()); }
			}
			response.put("data", svc.selectProdList(dto));
			return response;
		}
		/* ===== 삭제한 상품 보기 · 되살리기 (2026-08-17 요청) ================================
		   삭제는 원래부터 소프트 삭제(ACTION_YN='N')라 자료가 남아 있다. 되살리기는 값 하나를
		   'Y' 로 되돌리는 것뿐 — 그래서 복원 표도, 별도 백업도 필요 없다. */
		@RequestMapping(value="/prod/prodDeletedList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> prodDeletedList(@ModelAttribute("DTO") egovframework.konet.user.model.ProdDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) { response.put("data", new java.util.ArrayList<Object>()); return response; }
			response.put("data", svc.selectProdDeletedList(dto));
			return response;
		}
		@RequestMapping(value="/prod/prodRestore.do", method = RequestMethod.POST)
		public ResponseEntity<String> prodRestore(@RequestBody egovframework.konet.user.model.ProdDTO dto,
		                                          HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq()==null) return ResponseEntity.status(400).body("PROD_SEQ 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):""));
				dto.setUpdIp(request.getRemoteAddr());
				/* 0건 = 이미 살아 있거나 남의 회사 것. WHERE 에 COMP_CD 가 있어 동작은 원래도 안전하다. */
				if (svc.restoreProd(dto) == 0) return ResponseEntity.status(409).body("되살릴 상품을 찾을 수 없습니다. (이미 살아 있거나 다른 회사의 상품입니다)");
				/* ★되살린 상품 = 지워져 있던 동안 그 코드로 올라온 출고를 바로 붙인다 (2026-11-22 사용자 「삭제한 상품 되살리기에도 넣어줘」).
				     지워진 상품은 업로드 때 우리 상품으로 안 잡혀(PROD_SEQ NULL) 그 출고가 재고에서 빠져 있다 — 새 상품코드 등록과 같은 길(attachPastOutToNewProd).
				     지우기 전에 이미 붙어 있던 줄은 그대로다(건드리지 않는다). 응답 = "1" 또는 "1|R다시 만든 날짜 수". 실패해도 되살리기는 그대로(로그만) */
				int back = 0;
				try {
					Map<String,Object> pr = svc.selectProdInPriceBySeq(dto);
					String rcd = pr == null || pr.get("prodCd") == null ? "" : String.valueOf(pr.get("prodCd")).trim();
					if (!rcd.isEmpty()) back = svc.attachPastOutToNewProd(session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "",
					                                                     java.util.Collections.singletonList(rcd), dto.getUpdUser(), dto.getUpdIp());
				} catch (Exception re) { log.error(" prodRestore 지난 출고 붙이기 WARN : " + re.getMessage()); }
				return ResponseEntity.ok(back > 0 ? "1|R" + back : "1");
			} catch (Exception e) { log.error(" prodRestore ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ===== 거래중지 처리 · 해제 (2026-08-17 요청) ==========================================
		   거래가 붙어 **지울 수 없는** 잘못된 코드를 「앞으로 안 쓰는 코드」로 표시한다.
		   옛 전표·재고는 손대지 않는다 — 이력은 그대로, 새 거래만 막는다. */
		@RequestMapping(value="/prod/prodStop.do", method = RequestMethod.POST)
		public ResponseEntity<String> prodStop(@RequestBody egovframework.konet.user.model.ProdDTO dto,
		                                       HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq()==null) return ResponseEntity.status(400).body("PROD_SEQ 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):""));
				dto.setUpdIp(request.getRemoteAddr());
				if (svc.stopProd(dto) == 0) return ResponseEntity.status(409).body("대상 상품을 찾을 수 없습니다.");
				return ResponseEntity.ok("1");
			} catch (Exception e) { log.error(" prodStop ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/prodUnstop.do", method = RequestMethod.POST)
		public ResponseEntity<String> prodUnstop(@RequestBody egovframework.konet.user.model.ProdDTO dto,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq()==null) return ResponseEntity.status(400).body("PROD_SEQ 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):""));
				dto.setUpdIp(request.getRemoteAddr());
				if (svc.unstopProd(dto) == 0) return ResponseEntity.status(409).body("대상 상품을 찾을 수 없습니다.");
				/* ★거래중지를 풀 때도 그 코드로 올라와 안 붙은 출고가 있으면 붙인다 (2026-11-22 사용자 「거래중지 풀기에도 넣어줘」) — 새 상품코드 등록·되살리기와 같은 길.
				     ⚠거래중지 상품은 «살아 있는 상품»이라 출고는 중지 중에도 올라오는 즉시 붙는다(해석·원장 문장 어디도 STOP_YN 을 안 본다 ·
				       운영 실측 : 중지 상품 68개 · 안 붙은 줄 0). 그래서 보통은 붙일 것이 없다 — 이 호출은 안전망이다
				       (예 : 이 기능이 생기기 전에 등록해 아직 재집계를 안 돌린 코드). 응답 = "1" 또는 "1|R다시 만든 날짜 수". 실패해도 해제는 그대로(로그만) */
				int back = 0;
				try {
					Map<String,Object> pr = svc.selectProdInPriceBySeq(dto);
					String ucd = pr == null || pr.get("prodCd") == null ? "" : String.valueOf(pr.get("prodCd")).trim();
					if (!ucd.isEmpty()) back = svc.attachPastOutToNewProd(session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "",
					                                                     java.util.Collections.singletonList(ucd), dto.getUpdUser(), dto.getUpdIp());
				} catch (Exception re) { log.error(" prodUnstop 지난 출고 붙이기 WARN : " + re.getMessage()); }
				return ResponseEntity.ok(back > 0 ? "1|R" + back : "1");
			} catch (Exception e) { log.error(" prodUnstop ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/prod/prodInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> prodInsert(@RequestBody egovframework.konet.user.model.ProdDTO dto,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdCd()==null || dto.getProdCd().trim().isEmpty()) return ResponseEntity.status(400).body("코드 필요");
				/* ★상품코드 중복 막기 (2026-09-07) — 같은 코드가 마스터에 두 줄이 되면 재고가 갈린다.
				     실측 : 15개 코드가 두 줄(하나는 세 줄)이었고, 1000783958 은 한쪽에 입고·다른 쪽에 출고가
				     붙어 재고가 −140 까지 갔다. 화면에서도 막지만 저장 직전에 여기서 한 번 더 본다
				     (두 사람이 같은 코드를 동시에 넣는 경우는 화면 검사로 못 막는다). */
				java.util.Map<String,Object> dup = svc.countProdCd(dto);
				int alive = dup==null || dup.get("ALIVE")==null ? 0 : Integer.parseInt(String.valueOf(dup.get("ALIVE")));
				int dead  = dup==null || dup.get("DELETED")==null ? 0 : Integer.parseInt(String.valueOf(dup.get("DELETED")));
				if (alive > 0) return ResponseEntity.status(409).body("이미 있는 상품코드입니다 : " + dto.getProdCd().trim() + " — 그 상품을 고쳐 쓰세요.");
				if (dead  > 0) return ResponseEntity.status(409).body("삭제된 상품코드입니다 : " + dto.getProdCd().trim() + " — [♻ 삭제 목록]에서 되살리세요.");
				dto.setRegUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setRegIp(request.getRemoteAddr());
				int n = svc.insertProd(dto);
				/* ★새 상품코드 = 그 코드로 이미 올라와 있던 출고(발주현황표·정산서)를 바로 붙인다 (2026-11-22).
				     안 붙이면 다음 재집계 때에야 붙어, 그 사이에 한 재고조정이 어긋난다(1000731160 실측). 응답 = "건수" 또는 "건수|R다시 만든 날짜 수"
				     (수정 응답의 "건수|숫자" 와 안 섞이게 R 을 붙였다 — 옛 화면은 이 꼬리를 무시한다) */
				int back = 0;
				if (n > 0) back = svc.attachPastOutToNewProd(session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "",
				                                               java.util.Collections.singletonList(dto.getProdCd().trim()), dto.getRegUser(), dto.getRegIp());
				return ResponseEntity.ok(back > 0 ? n + "|R" + back : String.valueOf(n));
			} catch (Exception e) { log.error(" prodInsert ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/prodUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> prodUpdate(@RequestBody egovframework.konet.user.model.ProdDTO dto,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq()==null) return ResponseEntity.status(400).body("PROD_SEQ 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setUpdIp(request.getRemoteAddr());
				/* 주코드 입고단가가 바뀌면 매칭 코드 중 상품으로 등록된 것의 입고단가도 같이 (2026-09-21). 응답 = "건수" 또는 "건수|같이 고친 상품 수" */
				Map<String,Object> old = svc.selectProdInPriceBySeq(dto);
				int n = svc.updateProd(dto); int subs = 0;
				if (n > 0 && old != null && dto.getInPrice() != null) {
					double before = 0; try { before = Double.parseDouble(String.valueOf(old.get("inPrice"))); } catch (Exception ig) { before = 0; }
					if (Math.abs(before - dto.getInPrice().doubleValue()) > 0.0001) {
						Map<String,Object> sp = new HashMap<String,Object>();
						sp.put("compCd", old.get("compCd")); sp.put("prodCd", dto.getProdCd() == null || dto.getProdCd().isEmpty() ? old.get("prodCd") : dto.getProdCd());
						sp.put("inPrice", dto.getInPrice()); sp.put("updUser", dto.getUpdUser()); sp.put("updIp", dto.getUpdIp());
						subs = svc.updateSubProdInPrice(sp);
					}
				}
				return ResponseEntity.ok(subs > 0 ? n + "|" + subs : String.valueOf(n));
			} catch (Exception e) { log.error(" prodUpdate ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/prodDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> prodDelete(@RequestBody egovframework.konet.user.model.ProdDTO dto,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq()==null) return ResponseEntity.status(400).body("PROD_SEQ 필요");
				int rel = svc.countProdRelated(dto);   // 하단 연관정보(매입가/판매가/재고) 있으면 삭제 차단
				if (rel > 0) return ResponseEntity.status(409).body("연관 정보(매입가·판매가·재고 내역) "+rel+"건이 있어 삭제할 수 없습니다. 해당 내역을 먼저 삭제하세요.");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteProd(dto)));
			} catch (Exception e) { log.error(" prodDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= 매입가 이력 (TBL_PROD_INPRICE_HST) ================= */
		/* ===== 거래처별 품목 표기(교차참조) — TBL_PROD_XREF (2026-08-01) =====================
		   코네트 품목은 하나, 거래처가 요청하는 코드·품명은 XREF 에 N건. 가상코드를 만들지 않는다.
		   등록 지점 = 상품관리(상품코드) 화면의 [거래처 코드] 탭 + 업로드 프리뷰의 미매핑 연결. */
		@RequestMapping(value="/prod/xrefList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> xrefList(@ModelAttribute("DTO") egovframework.konet.user.model.ProdXrefDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectXrefList(dto));
			return response;
		}
		/* 미매핑 목록 — 업로드된 자료 중 우리 품목으로 해석되지 않은 코드(거래처·코드별 집계) */
		@RequestMapping(value="/prod/xrefUnmapped.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> xrefUnmapped(@ModelAttribute("DTO") egovframework.konet.user.model.ProdXrefDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectUnmappedItems(dto));
			return response;
		}
		/* 후보 추천 — ★품명은 거래처마다 제각각으로 들어오므로 보조 신호일 뿐이다.
		   단가(extPrice)·규격(extSpec)이 있으면 그것이 1순위 근거가 된다. 자동 확정은 없다. */
		@RequestMapping(value="/prod/xrefCandidates.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> xrefCandidates(@ModelAttribute("DTO") egovframework.konet.user.model.ProdXrefDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectXrefCandidates(dto));
			return response;
		}
		/* 매핑 점검 리포트 — 틀린 매핑이 남기는 신호를 한 화면에.
		   ①미매핑(재고 보류) ②단가 이탈(정산 vs 우리 판매가 10%↑) ③미확인 출고 ④재고 음수.
		   기간(일)은 matchScore 칸을 빌려 쓴다(기본 30). */
		/* 그 거래처로 나갈 때 쓸 품명 — 판매등록이 명세 품명을 이걸로 채운다.
		   "출고는 거래처가 요청한 품목명으로 나가야 한다" 는 요구가 실제로 지켜지는 지점. */
		@RequestMapping(value="/prod/xrefNames.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> xrefNames(@ModelAttribute("DTO") egovframework.konet.user.model.ProdXrefDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectXrefNames(dto));
			return response;
		}
		@RequestMapping(value="/prod/xrefAudit.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> xrefAudit(@ModelAttribute("DTO") egovframework.konet.user.model.ProdXrefDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectXrefAudit(dto));
			return response;
		}
		@RequestMapping(value="/prod/xrefSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> xrefSave(@RequestBody egovframework.konet.user.model.ProdXrefDTO dto,
		                                       HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq() == null) return ResponseEntity.status(400).body("우리 품목(PROD_SEQ)을 고르세요.");
				if (dto.getExtItemCd() == null || dto.getExtItemCd().trim().isEmpty())
					return ResponseEntity.status(400).body("거래처 품목코드가 필요합니다.");
				String regUser = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id"))
				               : (session.getAttribute("s_comp_cd") != null ? String.valueOf(session.getAttribute("s_comp_cd")) : "");
				dto.setRegUser(regUser); dto.setUpdUser(regUser);
				dto.setRegIp(request.getRemoteAddr()); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.saveXref(dto)));
			} catch (org.springframework.dao.DuplicateKeyException de) {
				/* UX_PROD_XREF_EXT 위반 = 같은 거래처의 같은 코드가 이미 다른 품목에 걸려 있다.
				   데이터가 깨지지 않게 DB 가 막아 준 것이므로 사용자에게 그대로 알린다. */
				return ResponseEntity.status(409).body("이미 다른 품목에 연결된 거래처 코드입니다. 기존 연결을 먼저 확인하세요.");
			} catch (Exception e) {
				log.error(" xrefSave ERROR ! : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}
		/* 대사 확정 — 정산서의 단가·규격이 맞았을 때 또는 상품관리에서 사람이 직접 */
		@RequestMapping(value="/prod/xrefConfirm.do", method = RequestMethod.POST)
		public ResponseEntity<String> xrefConfirm(@RequestBody egovframework.konet.user.model.ProdXrefDTO dto, HttpSession session) {
			try {
				if (dto.getXrefSeq() == null) return ResponseEntity.status(400).body("XREF_SEQ 필요");
				dto.setConfirmUser(session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "");
				return ResponseEntity.ok(String.valueOf(svc.confirmXref(dto)));
			} catch (Exception e) {
				log.error(" xrefConfirm ERROR ! : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}
		@RequestMapping(value="/prod/xrefDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> xrefDelete(@RequestBody egovframework.konet.user.model.ProdXrefDTO dto,
		                                         HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getXrefSeq() == null) return ResponseEntity.status(400).body("XREF_SEQ 필요");
				dto.setUpdUser(session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "");
				dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteXref(dto)));
			} catch (Exception e) {
				log.error(" xrefDelete ERROR ! : " + e.getMessage());
				return ResponseEntity.status(500).body(e.getMessage());
			}
		}

		/* ================= 상품 매칭코드 (TBL_EXT_ITEM_MST) — 2026-08-01 =================
		   거래처가 **구두·문서로** 알려 주는 품목코드·품목명을 우리 상품에 붙여 두는 표.
		   화면은 별도 메뉴가 아니라 **상품코드등록(prodcd.jsp) 하단 패널** 이다 — 진입이 언제나 '우리 상품이 먼저'.
		   ★등록해 두면 발주현황표 업로드가 이 코드를 읽어 그 상품으로 해석한다(미매핑으로 안 잡힘).
		     등록이 없으면 종전과 동일 — 미매핑 → 품목코드(매핑)·[연결](TBL_PROD_XREF) 흐름 유지. */
		@RequestMapping(value="/prod/extItemList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> extItemList(@ModelAttribute("DTO") egovframework.konet.user.model.ExtItemDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectExtItemList(dto));
			return response;
		}
		/** 정산실적 «납품일자 시점» 매입단가 (2026-09-16 P2-f) — 회사 전체 매입가 이력. 회사코드는 인터셉터가 넣는다. */
		@RequestMapping(value="/prod/inpriceHstAll.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> inpriceHstAll(@ModelAttribute("DTO") egovframework.konet.user.model.ProdInpriceDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectInpriceHstAll(dto));
			return response;
		}
		/**
		 * ★[2026-08-19 요청] 매칭코드를 붙이려는 상품이 <b>거래중지</b>면 막는 문구를 만든다. 아니면 null.
		 *
		 * <p>화면(prodcd.jsp)에서도 막고 있지만, <b>화면은 우회할 수 있다</b> — 열어 둔 창을 그대로 둔 채
		 *   다른 사람이 그 상품을 중지했거나, 주소로 직접 부르면 화면 잠금은 지나간다.
		 *   <b>자료가 실제로 들어가는 마지막 문은 여기</b>라, 규칙을 여기서 한 번 더 본다.
		 * <p>⚠<b>날짜를 견주지 않는다</b>(매입·판매의 stopBlockMsg 와 다른 점) — 매칭코드는 전표가 아니라
		 *   「앞으로 이 코드로 들어올 자료를 이 상품로 잍겠다」는 약속이다. 중지된 상품이면 날짜와 무관하게 막는다.
		 */
		private String extStopBlockMsg(Long prodSeq, HttpSession session) throws Exception {
			if (prodSeq == null) return null;
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("prodSeq", prodSeq);
			p.put("compCd", session.getAttribute("s_comp_cd"));
			egovframework.konet.user.model.ProdDTO d = svc.selectProdStopById(p);
			if (d == null) return null;
			StringBuilder sb = new StringBuilder("거래중지된 상품에는 매칭코드를 등록할 수 없습니다.\n\n· ");
			sb.append(d.getProdCd()).append(" ").append(d.getProdNm()==null?"":d.getProdNm());
			if (d.getStopFrDt()!=null && !d.getStopFrDt().isEmpty()) sb.append("  (").append(d.getStopFrDt()).append(" 부터 중지");
			else sb.append("  (중지");
			if (d.getStopMemo()!=null && !d.getStopMemo().isEmpty()) sb.append(" · ").append(d.getStopMemo());
			sb.append(")");
			sb.append("\n\n붙여야 한다면 상품코드등록에서 [▶ 거래해제] 를 먼저 누르세요.");
			return sb.toString();
		}
		/**
		 * ★추가 매칭코드 겹침 안내 (2026-09-13) — selectExtCodeConflict 가 돌려준 줄로 문구를 만든다.
		 * <p>⚠문구에 「추가 매칭코드」 가 반드시 들어가야 한다 — 화면(prodcd)이 그 말로 409 를 갈라 그대로 보여 준다.
		 */
		private static String extConflictMsg(egovframework.konet.user.model.ExtItemDTO d, egovframework.konet.user.model.ExtItemDTO c) {
			String add  = d.getAddItemCd() == null ? "" : d.getAddItemCd().trim();
			String cExt = c.getExtItemCd() == null ? "" : c.getExtItemCd().trim();
			String cAdd = c.getAddItemCd() == null ? "" : c.getAddItemCd().trim();
			String at   = "주코드 " + (c.getProdCd() == null ? "" : c.getProdCd()) + (c.getProdNm() == null ? "" : " " + c.getProdNm());
			/* ★[2026-09-13] selectExtCodeConflict 는 이제 «추가 코드끼리» 겹침만 돌려준다 — 품목코드(매칭코드)와의 겹침은 허용 */
			return "추가 매칭코드 " + (add.isEmpty() ? cAdd : add) + " 는 이미 다른 줄의 추가 매칭코드입니다 — " + at + " (품목코드 " + cExt + ")"
			     + "\n추가 매칭코드끼리는 겹칠 수 없습니다(어느 주코드로 갈지 정할 수 없습니다). 옮기려면 그 줄에서 먼저 지우세요.";
		}
		@RequestMapping(value="/prod/extItemSave.do", method = RequestMethod.POST)
		public ResponseEntity<String> extItemSave(@RequestBody egovframework.konet.user.model.ExtItemDTO dto,
		                                          HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getExtItemCd() == null || dto.getExtItemCd().trim().isEmpty())
					return ResponseEntity.status(400).body("품목코드 필요");
				// ★거래중지된 상품은 여기서 막는다(2026-08-19) — 화면을 거치지 않고 불러도 막힌다.
				String blk = extStopBlockMsg(dto.getProdSeq(), session);
				if (blk != null) return ResponseEntity.status(403).body(blk);   /* ★409(중복)와 가르려고 403 — 화면이 둘을 다르게 알린다 */
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				// (거래처 + 코드)는 한 건만 — UX_EXT_ITEM_CD 위반을 500 대신 안내로 돌려준다
				if (svc.countExtItemCd(dto) > 0)
					return ResponseEntity.status(409).body("이미 등록된 품목코드입니다 — " + dto.getExtItemCd());
				/* ★추가 매칭코드(2026-09-13) — 비우면 NULL. 품목코드·주코드 자신과 같으면 뜻이 없다.
				   한 코드는 표 전체에서 한 곳에만(겹치면 어느 주코드로 갈지 정할 수 없다) — 화면도 막지만 마지막 문은 여기다. */
				String add = dto.getAddItemCd() == null ? "" : dto.getAddItemCd().trim();
				dto.setAddItemCd(add.isEmpty() ? null : add);
				if (!add.isEmpty() && add.equalsIgnoreCase(dto.getExtItemCd().trim()))
					return ResponseEntity.status(409).body("추가 매칭코드가 품목코드와 같습니다 — " + add);
				if (!add.isEmpty() && dto.getProdCd() != null && add.equalsIgnoreCase(dto.getProdCd().trim()))
					return ResponseEntity.status(409).body("추가 매칭코드가 주코드 자신입니다 — " + add);
				egovframework.konet.user.model.ExtItemDTO cf = svc.selectExtCodeConflict(dto);
				if (cf != null) return ResponseEntity.status(409).body(extConflictMsg(dto, cf));
				if (dto.getExtSeq() == null) {
					dto.setRegUser(u); dto.setRegIp(request.getRemoteAddr());
					return ResponseEntity.ok(String.valueOf(svc.insertExtItem(dto)));
				}
				dto.setUpdUser(u); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.updateExtItem(dto)));
			} catch (Exception e) { log.error(" extItemSave ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/extItemDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> extItemDelete(@RequestBody egovframework.konet.user.model.ExtItemDTO dto,
		                                            HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getExtSeq() == null) return ResponseEntity.status(400).body("EXT_SEQ 필요");
				dto.setUpdUser(session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "");
				dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteExtItem(dto)));
			} catch (Exception e) { log.error(" extItemDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		/* 통보서 여러 줄 붙여넣기 — 같은 (거래처+코드)면 갱신, 없으면 신규. 지우지는 않는다. */
		@RequestMapping(value="/prod/extItemBulk.do", method = RequestMethod.POST)
		public ResponseEntity<String> extItemBulk(@RequestBody java.util.List<egovframework.konet.user.model.ExtItemDTO> list,
		                                          HttpServletRequest request, HttpSession session) {
			try {
				if (list == null || list.isEmpty()) return ResponseEntity.status(400).body("등록할 자료가 없습니다");
				/* ★거래중지 가드는 여기도 같이(2026-08-19) — 한 줄이라도 중지된 상품이면 묶음 전체를 되돌린다.
				   ⚠같은 PROD_SEQ 를 줄마다 묻지 않는다 — 중복을 걸러 한 번씩만 본다. */
				java.util.LinkedHashSet<Long> seqs = new java.util.LinkedHashSet<Long>();
				for (egovframework.konet.user.model.ExtItemDTO d : list) if (d != null && d.getProdSeq() != null) seqs.add(d.getProdSeq());
				for (Long sq : seqs) {
					String blk = extStopBlockMsg(sq, session);
					if (blk != null) return ResponseEntity.status(403).body(blk);
				}
				String u = session.getAttribute("s_user_id") != null ? String.valueOf(session.getAttribute("s_user_id")) : "";
				for (egovframework.konet.user.model.ExtItemDTO d : list) { d.setRegUser(u); d.setRegIp(request.getRemoteAddr()); }
				return ResponseEntity.ok(String.valueOf(svc.mergeExtItems(list)));
			} catch (Exception e) { log.error(" extItemBulk ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/prod/inpriceList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> inpriceList(@ModelAttribute("DTO") egovframework.konet.user.model.ProdInpriceDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectInpriceList(dto));
			return response;
		}
		@RequestMapping(value="/prod/inpriceInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> inpriceInsert(@RequestBody egovframework.konet.user.model.ProdInpriceDTO dto,
		                                            HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq()==null) return ResponseEntity.status(400).body("PROD_SEQ 필요");
				if (dto.getInPrice()==null) return ResponseEntity.status(400).body("매입단가 필요");
				dto.setRegUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setRegIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.insertInprice(dto)));
			} catch (Exception e) { log.error(" inpriceInsert ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/inpriceDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> inpriceDelete(@RequestBody egovframework.konet.user.model.ProdInpriceDTO dto,
		                                            HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getInpriceSeq()==null) return ResponseEntity.status(400).body("INPRICE_SEQ 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteInprice(dto)));
			} catch (Exception e) { log.error(" inpriceDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= 판매가 이력 (TBL_PROD_SALEPRICE_HST) ================= */
		@RequestMapping(value="/prod/salepriceList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> salepriceList(@ModelAttribute("DTO") egovframework.konet.user.model.ProdSalepriceDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectSalepriceList(dto));
			return response;
		}
		@RequestMapping(value="/prod/salepriceInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> salepriceInsert(@RequestBody egovframework.konet.user.model.ProdSalepriceDTO dto,
		                                              HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq()==null) return ResponseEntity.status(400).body("PROD_SEQ 필요");
				if (dto.getSalePrice()==null) return ResponseEntity.status(400).body("판매단가 필요");
				dto.setRegUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setRegIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.insertSaleprice(dto)));
			} catch (Exception e) { log.error(" salepriceInsert ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/salepriceDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> salepriceDelete(@RequestBody egovframework.konet.user.model.ProdSalepriceDTO dto,
		                                              HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getSalepriceSeq()==null) return ResponseEntity.status(400).body("SALEPRICE_SEQ 필요");
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteSaleprice(dto)));
			} catch (Exception e) { log.error(" salepriceDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ================= 재고 수불 / 현황 (TBL_STOCK_LEDGER / TBL_STOCK_MST) ================= */
		@RequestMapping(value="/prod/stockList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockList(@ModelAttribute("DTO") egovframework.konet.user.model.StockLedgerDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data",  svc.selectStockLedgerList(dto));   // 수불 이력
			response.put("stock", svc.selectStockMst(dto));          // 현재고 현황
			return response;
		}

		/* 재고현황 — 전체 품목 현재고(TBL_STOCK_MST) 목록 */
		@RequestMapping(value="/prod/stockStatusList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockStatusList(@ModelAttribute("DTO") egovframework.konet.user.model.StockMstDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectStockMstList(dto));
			return response;
		}
		/* 출고현황표(대시보드) 전용 — 코드별 재고만. extQtys 를 안 만들어 664ms→29ms (2026-08-07 실측) */
		@RequestMapping(value="/prod/stockQtyMap.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockQtyMap(@ModelAttribute("DTO") egovframework.konet.user.model.StockMstDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectStockQtyMap(dto));
			return response;
		}
		/* 마감 확정월 목록 — 재집계 팝업에 '제외되는 마감월' 표시용 */
		@RequestMapping(value="/prod/closedMonths.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> closedMonths(HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("months", svc.selectClosedYmList());
			return response;
		}
		/* (A) 출고반영 재집계 — 전체 출고를 원장 O행으로 재동기화 + 현재고 재집계 (백필 SQL 없이 화면 버튼) */
		@RequestMapping(value="/prod/stockRebuild.do", method = RequestMethod.POST)
		public ResponseEntity<String> stockRebuild(HttpServletRequest request, HttpSession session) {
			try {
				String u = session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"";
				return ResponseEntity.ok(String.valueOf(svc.rebuildShipoutLedgerAll(u, request.getRemoteAddr())));
			} catch (Exception e) { log.error(" stockRebuild ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* 재집계 진행률 — 위 stockRebuild 가 도는 동안 화면이 짧은 주기로 물어본다.
		   DB 를 건드리지 않는 메모리 조회라 재집계 트랜잭션을 방해하지 않는다.
		   running=false 면 아직 시작 전이거나 이미 끝난 것 — 화면은 그때 진행바를 닫는다. */
		@RequestMapping(value="/prod/stockRebuildProgress.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockRebuildProgress(HttpSession session) {
			String u = session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"";
			egovframework.konet.cmmn.RebuildProgress.P p = egovframework.konet.cmmn.RebuildProgress.get(u);
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("running", p != null);
			if (p != null) { res.put("phase", p.phase); res.put("done", p.done); res.put("total", p.total); }
			return res;
		}

		/* 입고내역 — 전체 입고(수불 IO_GB='I') 거래 목록 */
		@RequestMapping(value="/prod/inboundList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> inboundList(@ModelAttribute("DTO") egovframework.konet.user.model.StockLedgerDTO dto, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectInboundList(dto));
			return response;
		}
		@RequestMapping(value="/prod/stockInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> stockInsert(@RequestBody egovframework.konet.user.model.StockLedgerDTO dto,
		                                          HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getProdSeq()==null) return ResponseEntity.status(400).body("PROD_SEQ 필요");
				if (dto.getIoGb()==null || dto.getIoGb().trim().isEmpty()) return ResponseEntity.status(400).body("입출구분 필요");
				if (dto.getQty()==null) return ResponseEntity.status(400).body("수량 필요");
				/* 수기 수불은 조정(A)만 받는다 — 2026-07-25.
				   입고(I)·출고(O)·반품(R)은 전표가 만든다(매입등록 PURCH / 판매등록 SALE / 발주현황표 SHIPOUT).
				   여기로 또 들어오면 재고가 두 번 움직이고 되짚을 전표가 없다.
				   화면 드롭다운에서도 조정만 남겼지만, 그 길은 우회가 되므로 서버에서 막는다. */
				if (!"A".equals(dto.getIoGb()))
					return ResponseEntity.status(400).body("수기 입력은 재고 조정(A)만 가능합니다. 입고·출고·반품은 매입등록·판매등록에서 처리하세요.");
				if (dto.getRemark()==null || dto.getRemark().trim().isEmpty())
					return ResponseEntity.status(400).body("조정 사유를 입력하세요.");
				dto.setRefGb(null); dto.setRefNo(null);   // 수기 조정은 근거 전표가 없다 — 출처 칸이 '수기 조정'으로 뜬다
				dto.setRegUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setRegIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.insertStockLedger(dto)));
			} catch (Exception e) { log.error(" stockInsert ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/prod/stockDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> stockDelete(@RequestBody egovframework.konet.user.model.StockLedgerDTO dto,
		                                          HttpServletRequest request, HttpSession session) {
			try {
				if (dto.getLedgerSeq()==null) return ResponseEntity.status(400).body("LEDGER_SEQ 필요");
				if (dto.getProdSeq()==null)   return ResponseEntity.status(400).body("PROD_SEQ 필요"); // 재집계용
				dto.setUpdUser((session.getAttribute("s_user_id")!=null?String.valueOf(session.getAttribute("s_user_id")):"")); dto.setUpdIp(request.getRemoteAddr());
				return ResponseEntity.ok(String.valueOf(svc.deleteStockLedger(dto)));
			} catch (Exception e) { log.error(" stockDelete ERROR : " + e.getMessage()); return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ---- 계약 ---- */
		@RequestMapping(value="/user/compContList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> compContList(@ModelAttribute("DTO") CompConDTO dto, HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return null;
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.selectCompContList(dto));
			return response;
		}

		@RequestMapping(value="/user/gethompContList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> getCompContList(@ModelAttribute("DTO") CompConDTO dto, HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return null;
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.getCompContList(dto));
			return response;
		}

		@RequestMapping(value="/user/compContInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> compContInsert(@RequestBody List<CompConDTO> data) {
			try {
				for (CompConDTO dto : data) {
					if ("Y".equals(svc.CompContDupChk(dto))) return ResponseEntity.status(400).body(dto.getCompCd());
					svc.insertCompCont(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/user/compContUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> compContUpdate(@RequestBody List<CompConDTO> data) {
			try {
				for (CompConDTO dto : data) { svc.updateCompCont(dto); svc.insertCompCont(dto); }
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/user/compContDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> compContDelete(@RequestBody List<CompConDTO> data) {
			try {
				for (CompConDTO dto : data) {
					dto.setCompCd(dto.getKeycompCd());
					dto.setStartDt(dto.getKeystartDt());
					dto.setEndDt(dto.getKeyendDt());
					svc.updateCompCont(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ---- 사용자 ---- */
		@RequestMapping(value="/user/compuserList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> compuserList(@ModelAttribute("DTO") UserDTO dto, HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return null;
			Map<String,Object> response = new HashMap<String,Object>();
			response.put("data", svc.compUserList(dto));
			return response;
		}

		@RequestMapping(value="/user/compUserInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> compUserInsert(@RequestBody List<UserDTO> data) {
			try {
				for (UserDTO dto : data) {
					dto.setEncPassWd("");
					if (dto.getBfPassWd() != null && !dto.getBfPassWd().isEmpty()) {
						String enc = EgovFileScrty.encryptPassword(dto.getBfPassWd(), dto.getUserId().trim().toLowerCase());
						dto.setEncPassWd(Base64.getUrlEncoder().encodeToString(enc.getBytes(StandardCharsets.UTF_8)));
					}
					if ("Y".equals(svc.CompUserDupChk(dto))) return ResponseEntity.status(400).body(dto.getCompCd());
					svc.insertCompUser(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/user/compUserUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> compUserUpdate(@RequestBody List<UserDTO> data) {
			try {
				for (UserDTO dto : data) {
					svc.updateCompUser(dto);
					dto.setEncPassWd("");
					if (dto.getBfPassWd() != null && !dto.getBfPassWd().isEmpty()) {
						String enc = EgovFileScrty.encryptPassword(dto.getBfPassWd(), dto.getUserId().trim().toLowerCase());
						dto.setEncPassWd(Base64.getUrlEncoder().encodeToString(enc.getBytes(StandardCharsets.UTF_8)));
					}
					svc.insertCompUser(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/user/compUserDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> compUserDelete(@RequestBody List<UserDTO> data) {
			try {
				for (UserDTO dto : data) {
					dto.setCompCd(dto.getKeyurcompCd());
					dto.setStartDt(dto.getKeyurstartDt());
					dto.setUserId(dto.getKeyuruserId());
					svc.updateCompUser(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		@RequestMapping(value="/user/compuseridupchk.do", method = RequestMethod.POST)
		public ResponseEntity<String> compUseridupchk(@RequestBody UserDTO dto) {
			try {
				if ("Y".equals(svc.CompUseridDupChk(dto))) return ResponseEntity.status(400).body("기존사용아이디가 존재합니다.");
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body("서버 오류: " + e.getMessage()); }
		}

		/* 공통코드 콤보 — compcd.jsp comm_Check() : TBL_CODE_DTL */
		@RequestMapping(value="/base/commList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> baseCommList(HttpServletRequest request) throws Exception {
			String[] gb = request.getParameterValues("listGb[]");
			if (gb == null) gb = request.getParameterValues("listGb");
			String[] cd = request.getParameterValues("listCd[]");
			if (cd == null) cd = request.getParameterValues("listCd");
			Map<String,Object> param = new HashMap<String,Object>();
			param.put("listGb", gb == null ? null : java.util.Arrays.asList(gb));
			param.put("listCd", cd == null ? null : java.util.Arrays.asList(cd));
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectCommCodeList(param));
			return res;
		}

		// ============================================================
		// 공통코드 관리 (codecd.jsp = commcd.jsp 포팅, KOLGSDB TBL_CODE_MST/DTL)
		// ============================================================
		@RequestMapping(value="/base/commcd.do")
		public String commcd(HttpSession session, ModelMap model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			// ★ 공통코드 관리 = 관리자 회사(TBL_COMP_MST.COMMST_YN='Y')만 (2026-07-31 — 회사/사용자 관리와 동일 가드)
			if (!"Y".equals(session.getAttribute("s_admin_yn"))) return "redirect:/main.do";
			if (!isChief(session)) return "redirect:/main.do";   // ★총괄관리자만 (2026-09-21 「공통코드도 총괄관리자만 보이게」) — 메뉴 숨김 + 직접 URL 차단
			return ".raw/main/base/codecd";
		}

		/* ---- 대표코드 ---- */
		@RequestMapping(value="/base/commMstList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> commMstList(@ModelAttribute("DTO") CodeMdDTO dto, HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return null;
			Map<String,Object> r = new HashMap<String,Object>();
			r.put("data", svc.codeMstList(dto));
			return r;
		}
		@RequestMapping(value="/base/commMstInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> commMstInsert(@RequestBody List<CodeMdDTO> data, HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null || !isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 공통코드를 고칠 수 있습니다.");   // 2026-09-21
			try {
				for (CodeMdDTO dto : data) {
					if ("Y".equals(svc.codeMstDupChk(dto))) return ResponseEntity.status(400).body(dto.getCodeCd());
					svc.insertCodeMst(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/base/commMstUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> commMstUpdate(@RequestBody List<CodeMdDTO> data, HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null || !isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 공통코드를 고칠 수 있습니다.");   // 2026-09-21
			try {
				for (CodeMdDTO dto : data) { svc.updateCodeMst(dto); svc.insertCodeMst(dto); }
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value={"/base/commMstDelete.do","/user/commMstDelete.do"}, method = RequestMethod.POST)
		public ResponseEntity<String> commMstDelete(@RequestBody List<CodeMdDTO> data, HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null || !isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 공통코드를 고칠 수 있습니다.");   // 2026-09-21
			try {
				for (CodeMdDTO dto : data) { dto.setCodeCd(dto.getKeycodeCd()); svc.updateCodeMst(dto); }
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* ---- 상세코드 ---- */
		@RequestMapping(value="/base/commDtlList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> commDtlList(@ModelAttribute("DTO") CodeMdDTO dto, HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return null;
			Map<String,Object> r = new HashMap<String,Object>();
			r.put("data", svc.codeDtlList(dto));
			return r;
		}
		@RequestMapping(value="/base/CommDtlInsert.do", method = RequestMethod.POST)
		public ResponseEntity<String> CommDtlInsert(@RequestBody List<CodeMdDTO> data, HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null || !isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 공통코드를 고칠 수 있습니다.");   // 2026-09-21
			try {
				for (CodeMdDTO dto : data) {
					if ("Y".equals(svc.codeDtlDupChk(dto))) return ResponseEntity.status(400).body(dto.getCodeCd());
					svc.insertCodeDtl(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/base/CommDtlUpdate.do", method = RequestMethod.POST)
		public ResponseEntity<String> CommDtlUpdate(@RequestBody List<CodeMdDTO> data, HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null || !isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 공통코드를 고칠 수 있습니다.");   // 2026-09-21
			try {
				for (CodeMdDTO dto : data) { svc.updateCodeDtl(dto); svc.insertCodeDtl(dto); }
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}
		@RequestMapping(value="/base/CommDtlDelete.do", method = RequestMethod.POST)
		public ResponseEntity<String> CommDtlDelete(@RequestBody List<CodeMdDTO> data, HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null || !isChief(session)) return ResponseEntity.status(403).body("총괄관리자만 공통코드를 고칠 수 있습니다.");   // 2026-09-21
			try {
				for (CodeMdDTO dto : data) {
					dto.setCodeCd(dto.getKeycodeCd());
					dto.setCodeGb(dto.getKeycodeGb());
					dto.setSubCode(dto.getKeysubCode());
					svc.updateCodeDtl(dto);
				}
				return ResponseEntity.ok("OK");
			} catch (Exception e) { return ResponseEntity.status(500).body(e.getMessage()); }
		}

		/* compcd.jsp(winmc) 호환용 쿠키 — 1일 유지 */
		private void addCookie(javax.servlet.http.HttpServletResponse response, String name, String value) {
			javax.servlet.http.Cookie c = new javax.servlet.http.Cookie(name, value == null ? "" : value);
			c.setPath("/");
			c.setMaxAge(60 * 60 * 24);
			response.addCookie(c);
		}

		/* ══════════════════════════════════════════════════════════════════════
		 *  재고 일괄조정 (2026-08-19)
		 *
		 *  기존화면의 [리스트조회] + [수정저장]. 재고의 주인은 수불원장이라
		 *  수정값으로 덮지 않고 **차이만큼 조정행(A)** 을 더한다.
		 * ════════════════════════════════════════════════════════════════════ */

		/* ════════════════════════════════════════════════════════════════════
		 *  재고흐름조회 (2026-11-19 사용자 「재고관리에서 재고흐름이 이상한 것 확인해서 조회할 수 있게 재고흐름조회 메뉴 추가로」)
		 *  수불원장을 품목마다 훑어 흐름이 이상한 품목(현재고 음수 · 입고 없이 출고 · 반품 > 입고 · 과거 음수 · 조정 잦음 · 장기 무출고 · 단가 없는 입고)을 찾는다.
		 *  조회 전용 — 아무것도 바꾸지 않는다. 유형 판정은 화면(stockFlow.jsp)이 하고 서버는 숫자만 준다.
		 * ════════════════════════════════════════════════════════════════════ */
		@RequestMapping(value="/prod/stockFlow.do")
		public String stockFlow(HttpSession session, ModelMap model) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/stockFlow";   // 아이프레임 전용
		}
		private static String flowDt(String v) {   /* 'yyyy-MM-dd' · 'yyyyMMdd' → yyyyMMdd. 비었거나 이상하면 오늘 */
			String d = v == null ? "" : v.replaceAll("[^0-9]", "");
			return d.length() == 8 ? d : new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
		}
		@RequestMapping(value="/prod/stockFlowList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockFlowList(@RequestParam(value="asOfDt", required=false) String asOfDt,
		                                        @RequestParam(value="whCd", required=false) String whCd, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("result", "LOGIN"); res.put("message", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("asOfDt", flowDt(asOfDt)); q.put("whCd", whCd == null ? "" : whCd.trim());
				res.put("data", svc.selectStockFlowList(q)); res.put("asOfDt", q.get("asOfDt")); res.put("result", "OK");
			} catch (Exception e) { log.error(" stockFlowList ERROR : " + e.getMessage()); res.put("result", "FAIL"); res.put("message", e.getMessage()); }
			return res;
		}
		@RequestMapping(value="/prod/stockFlowLedger.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockFlowLedger(@RequestParam("prodCd") String prodCd,
		                                          @RequestParam(value="asOfDt", required=false) String asOfDt,
		                                          @RequestParam(value="whCd", required=false) String whCd, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			try {
				if (session.getAttribute("s_comp_cd") == null) { res.put("result", "LOGIN"); res.put("message", "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); return res; }
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("prodCd", prodCd == null ? "" : prodCd.trim());
				q.put("asOfDt", flowDt(asOfDt)); q.put("whCd", whCd == null ? "" : whCd.trim());
				res.put("data", svc.selectStockFlowLedger(q)); res.put("result", "OK");
			} catch (Exception e) { log.error(" stockFlowLedger ERROR : " + e.getMessage()); res.put("result", "FAIL"); res.put("message", e.getMessage()); }
			return res;
		}

		/* ══ 재고 변동 확인 (2026-11-26 사용자 「재고담당자가 입고·판매 관련 내용을 보고 재고에 반영할지, 적용 안 할지 관리」 → 「반영 후 확인 방식으로 진행해줘」) ══
		     화면 prod/stockChk.jsp(셸 iframe) · 표 TBL_STOCK_CHK(docs/sql/20261126_stock_chk.sql) · 서비스 stockChkAct.
		     · /prod/stockChkList.do  {frDt, toDt} : 그 기간에 등록·수정·삭제된 매입·판매 전표 + 확인 상태. 응답에 admin·me·startDttm(이 기능을 켠 때).
		       목록과 함께 그 전표들의 품목 줄(lines)도 준다 — 화면이 펼쳐서 보이고 품목코드로 찾는다(같은 날 오후 「풀어서 보여주고 · 세부코드 검색」).
		     · (2026-11-26) items 는 전표 키 대신 근거번호(refNo 「일자-번호」 · 「일자-번호#키」), 품목번호 대신 품목코드(prodCd)로도 받는다 — 품목별재고현황 · 월별 출고현황의 줄에서 바로 처리(asset/js/stock-chk-act.js).
		     · /prod/stockChkAct.do   {items:[{refGb, refSeq, prodSeq}], act, memo} : C 확인(전표 · 로그인한 누구나) · X 재고에서 제외(prodSeq 0 = 전표 전체 · 그 밖 = 그 품목) · U 되돌리기.
		       지운 전표도 제외할 수 있다 = «삭제를 재고에 반영하지 않는다»(지울 때 빠진 수량이 되살아난다).
		       ★재고가 바뀌는 처리(X · 제외 풀기)는 재고 조정 승인과 같이 관리자(총괄관리자·부관리자)만 — 서비스가 아니라 여기서 막는다. 제외는 사유가 있어야 한다.
		     표가 아직 없으면(DDL 전) 목록 조회가 실패한다 → result FAIL + noTable Y(화면이 「표가 없습니다」를 보인다). */
		@RequestMapping(value="/prod/stockChk.do")
		public String stockChk(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/stockChk";
		}
		private static String chkDay(String v, int addDays) {   // yyyy-MM-dd(또는 yyyyMMdd) → yyyy-MM-dd (+일수). 못 읽으면 null
			try {
				String d = v == null ? "" : v.replaceAll("[^0-9]", "");
				if (d.length() < 8) return null;
				java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyyMMdd"); f.setLenient(false);
				java.util.Calendar c = java.util.Calendar.getInstance(); c.setTime(f.parse(d.substring(0, 8))); c.add(java.util.Calendar.DATE, addDays);
				return new java.text.SimpleDateFormat("yyyy-MM-dd").format(c.getTime());
			} catch (Exception e) { return null; }
		}
		@RequestMapping(value="/prod/stockChkList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockChkList(@RequestParam(value="frDt", required=false) String frDt,
		                                       @RequestParam(value="toDt", required=false) String toDt, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (!adjLoggedIn(session)) { res.put("result", "FAIL"); res.put("login", Boolean.TRUE); res.put("message", "로그인이 끊겼습니다 — 다시 로그인해 주세요."); return res; }
			res.put("admin", empAdmin(session) ? "Y" : "N"); res.put("me", empUser(session));
			/* 기간 = 전표를 넣거나 고치거나 지운 «때» 기준. 비면 최근 7일 · 길어도 400일 */
			String to = chkDay(toDt, 0); if (to == null) to = new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date());
			String fr = chkDay(frDt, 0); if (fr == null || fr.compareTo(to) > 0) fr = chkDay(to, -6);
			String lim = chkDay(to, -400); if (lim != null && fr.compareTo(lim) < 0) fr = lim;
			res.put("frDt", fr); res.put("toDt", to);
			try {
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", sessComp(session)); p.put("frDttm", fr + " 00:00:00"); p.put("toDttm", chkDay(to, 1) + " 00:00:00");
				res.put("startDttm", svc.selectStockChkStart(p));
				res.put("data", svc.selectStockChkList(p));
				res.put("lines", svc.selectStockChkLineAll(p));
				/* 기간과 상관없는 전체 미확인 건수 = 메뉴 배지 숫자 (2026-11-26 「2번은 무슨뜻인가요 1표시」 — 배지 1 인데 고른 기간엔 0 이라 헷갈렸다) */
				try { res.put("pendAll", svc.selectStockChkPendCnt(p)); } catch (Exception e2) { /* 숫자만 빠진다 */ }
				res.put("result", "OK");
			} catch (Exception e) {
				String m = e.getMessage() == null ? "" : e.getMessage();
				res.put("result", "FAIL"); res.put("data", new java.util.ArrayList<Object>());
				boolean noTbl = m.indexOf("TBL_STOCK_CHK") >= 0 || m.indexOf("PROD_SEQ") >= 0;   /* 표가 없거나 품목 칸(오후 2판)이 아직 없다 */
				if (noTbl) res.put("noTable", "Y");
				res.put("message", noTbl ? "확인 기록을 담을 표(TBL_STOCK_CHK)가 없거나 옛 모양입니다 — docs/sql/20261126_stock_chk.sql 을 (다시) 실행해 주세요." : "조회하지 못했습니다.");
				log.error(" stockChkList ERROR : " + m);
			}
			return res;
		}
		/* 처리 전에 묻기 (2026-11-26 「이전것 적용미적용 할려할때 메세지」 → 「어차피 적용안되는데」) — 수정재고로 고정된 품목의 «고정 날짜보다 앞» 전표인가.
		   {items, act} → {total, list} : 화면(asset/js/stock-chk-act.js stkChkPre)이 전부 해당이면 안내만 하고 처리하지 않는다. 조회만 한다 · 회사는 세션 값만. */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/prod/stockChkPre.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockChkPre(@RequestBody Map<String,Object> body, HttpSession session) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (!adjLoggedIn(session)) { res.put("result", "FAIL"); res.put("login", Boolean.TRUE); return res; }
			String act = body.get("act") == null ? "" : String.valueOf(body.get("act")).trim();
			java.util.List<Map<String,Object>> items = new java.util.ArrayList<Map<String,Object>>();
			Object raw = body.get("items");
			if (raw instanceof java.util.List) for (Object o : (java.util.List<Object>) raw) if (o instanceof Map) items.add((Map<String,Object>) o);
			if (items.size() > 500) items = items.subList(0, 500);
			try { res.putAll(svc.stockChkPre(sessComp(session), items, act)); res.put("result", "OK"); }
			catch (Exception e) { res.put("result", "FAIL"); log.error(" stockChkPre ERROR : " + e.getMessage()); }
			return res;
		}
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/prod/stockChkAct.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockChkAct(@RequestBody Map<String,Object> body, HttpSession session, HttpServletRequest request) {
			Map<String,Object> res = new HashMap<String,Object>();
			if (!adjLoggedIn(session)) { res.put("result", "FAIL"); res.put("login", Boolean.TRUE); res.put("message", ADJ_LOGIN_MSG); return res; }
			String act = body.get("act") == null ? "" : String.valueOf(body.get("act")).trim();
			String memo = body.get("memo") == null ? "" : String.valueOf(body.get("memo")).trim();
			if (memo.length() > 200) memo = memo.substring(0, 200);
			if (!"C".equals(act) && !"X".equals(act) && !"U".equals(act)) { res.put("result", "FAIL"); res.put("message", "처리 구분이 올바르지 않습니다."); return res; }
			java.util.List<Map<String,Object>> items = new java.util.ArrayList<Map<String,Object>>();
			Object raw = body.get("items");
			if (raw instanceof java.util.List) for (Object o : (java.util.List<Object>) raw) if (o instanceof Map) items.add((Map<String,Object>) o);
			if (items.isEmpty()) { res.put("result", "FAIL"); res.put("message", "처리할 전표가 없습니다."); return res; }
			if (items.size() > 500) { res.put("result", "FAIL"); res.put("message", "한 번에 500건까지만 처리할 수 있습니다."); return res; }
			/* 재고가 바뀌는 처리는 관리자만 — X(제외)는 늘, U(되돌리기)·C(확인)는 «제외였던 것»을 건드릴 때. 서비스가 제외였는지 알지만 여기서 먼저 막는다 :
			   관리자가 아니면 X 는 여기서 거절하고, 제외 상태인 전표를 U·C 로 건드리는 것은 서비스가 DB 의 상태를 보고 건너뛴다(응답 blocked — 화면 값은 안 믿는다) */
			boolean admin = empAdmin(session);
			if ("X".equals(act) && !admin) { res.put("result", "FAIL"); res.put("message", "재고 미적용은 관리자만 할 수 있습니다 — 재고가 바뀌는 처리입니다."); return res; }
			if ("X".equals(act) && memo.isEmpty()) { res.put("result", "FAIL"); res.put("message", "재고에 적용하지 않는 사유를 적어 주세요."); return res; }
			try {
				String compCd = sessComp(session);
				res.putAll(svc.stockChkAct(compCd, empUser(session), request.getRemoteAddr(), admin, items, act, memo));
				res.put("result", "OK");
			} catch (Exception e) {
				String m = e.getMessage() == null ? "" : e.getMessage();
				res.put("result", "FAIL"); res.put("message", (m.indexOf("TBL_STOCK_CHK") >= 0 || m.indexOf("PROD_SEQ") >= 0) ? "확인 기록을 담을 표(TBL_STOCK_CHK)가 없거나 옛 모양입니다 — DDL 을 (다시) 실행해 주세요." : "처리하지 못했습니다 — 다시 조회한 뒤 해 주세요.");
				log.error(" stockChkAct ERROR : " + m);
			}
			return res;
		}

		/* 화면 */
		@RequestMapping(value="/prod/stockAdj.do")
		public String stockAdj(HttpSession session, ModelMap model) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/stockAdj";   // 아이프레임 전용 — 셸(상단바) 없이 화면만
		}

		/* 목록 — 기준일자까지의 누계 현재고 + BOX/EA */
		@RequestMapping(value="/prod/stockAdjList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockAdjList(@ModelAttribute("DTO") egovframework.konet.user.model.StockMstDTO dto,
		                                       HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			dto.setCompCd((String) session.getAttribute("s_comp_cd"));
			response.put("data", svc.selectStockAdjList(dto));
			return response;
		}

		/* 일괄저장 — 고친 줄만 조정행 + 이력으로 남긴다 */
		/* ★재고조정 저장·되돌리기·서브코드 정리는 <로그인이 살아 있을 때만> (2026-09-14) —
		   화면을 켜 둔 채 서버가 다시 올라오면(세션 소실) 종전엔 «등록자 없음 · 기본 회사(1298667271)» 로 조용히 들어갔다
		   (실측 : 조정 이력 110건 중 31건 등록자 빈 값 · 2026-09-07·09-14 서버 재기동 시각대). 재고조정은 «누가 고쳤나»가 남아야 한다
		   (모바일 재고조정 내역 — 대표 확인용). 화면 셋(stockAdj·prodcd·subStockFix)은 result≠OK 면 message 를 그대로 띄운다. */
		private static final String ADJ_LOGIN_MSG = "로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요. (재고는 바뀌지 않았습니다)";
		private static boolean adjLoggedIn(HttpSession s) {
			return s.getAttribute("s_user_id") != null && s.getAttribute("s_comp_cd") != null;
		}

		@RequestMapping(value="/prod/stockAdjSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockAdjSave(@RequestBody Map<String,Object> body,
		                                       HttpSession session, HttpServletRequest request) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			if (!adjLoggedIn(session)) { response.put("result", "FAIL"); response.put("login", Boolean.TRUE); response.put("message", ADJ_LOGIN_MSG); return response; }
			try {
				egovframework.konet.user.model.StockAdjHisDTO head =
				        new egovframework.konet.user.model.StockAdjHisDTO();
				head.setCompCd((String) session.getAttribute("s_comp_cd"));
				head.setBaseDt(str(body.get("baseDt")));
				head.setRemark(str(body.get("remark")));
				head.setWhCd(str(body.get("whCd")));            // 조정 창고(2026-09-16 P3) — 비면 기본창고
				head.setRegUser((String) session.getAttribute("s_user_id"));
				head.setRegIp(request.getRemoteAddr());

				java.util.List<egovframework.konet.user.model.StockAdjHisDTO> rows =
				        new java.util.ArrayList<egovframework.konet.user.model.StockAdjHisDTO>();

				Object raw = body.get("rows");
				if (raw instanceof java.util.List) {
					for (Object o : (java.util.List<?>) raw) {
						if (!(o instanceof Map)) continue;
						Map<?,?> m = (Map<?,?>) o;
						egovframework.konet.user.model.StockAdjHisDTO r =
						        new egovframework.konet.user.model.StockAdjHisDTO();
						r.setProdSeq(lng(m.get("prodSeq")));
						r.setProdCd(str(m.get("prodCd")));
						r.setPackQty(intg(m.get("packQty")));
						r.setBefQty(intg(m.get("befQty")));
						r.setBefBox(intg(m.get("befBox")));
						r.setBefEa(intg(m.get("befEa")));
						r.setAftBox(intg(m.get("aftBox")));
						r.setAftEa(intg(m.get("aftEa")));
						rows.add(r);
					}
				}

				/* ★★서브코드로는 재고조정을 할 수 없다 (2026-09-10) — 매입(purchaseSave)과 <같은 관문>이다.
				   서브코드(거래처 매칭코드)는 «남의 코드»일 뿐 **재고의 주인이 아니다.**
				   그 코드로 조정하면 같은 물건의 재고가 주코드와 서브코드로 갈라진다 :
				     실측 2026-09-10 14:15 — 조정 +157 이 서브코드 1000791735 로 들어가고
				     주코드 9904013072 는 −145 그대로였다(조정한 사람은 고쳤다고 믿는다).
				   ⚠**[출고반영 재집계]로도 안 고쳐진다** — 그 버튼은 출고 원천(발주현황표·정산서)만 다시 만든다.
				   ★막는 곳이 여기(서버)여야 한다 — 담기는 길이 늘 때마다 화면 가드는 새기 때문.
				   ★바꿔 주지는 않는다(매입과 다른 점) — 조정은 «그 줄의 앞수량/뒷수량»이 짝이라
				     코드만 옮기면 주코드의 현재고와 어긋난다. 주코드 줄에서 다시 입력하는 것이 옳다. */
				java.util.LinkedHashSet<String> adjCds = new java.util.LinkedHashSet<String>();
				for (egovframework.konet.user.model.StockAdjHisDTO r : rows)
					if (r.getProdCd() != null && !r.getProdCd().trim().isEmpty()) adjCds.add(r.getProdCd().trim());
				if (!adjCds.isEmpty()) {
					Map<String,Object> sp = new HashMap<String,Object>();
					sp.put("codes", new java.util.ArrayList<String>(adjCds));
					sp.put("compCd", session.getAttribute("s_comp_cd"));
					java.util.List<egovframework.konet.user.model.ExtItemDTO> subs = svc.selectSubCodesAmong(sp);
					if (subs != null && !subs.isEmpty()) {
						StringBuilder sb = new StringBuilder();
						for (egovframework.konet.user.model.ExtItemDTO s : subs) {
							if (sb.length() > 0) sb.append(" / ");
							sb.append(poStr(s.getExtItemCd())).append("(서브) → 주코드 ").append(poStr(s.getProdCd()));
						}
						response.put("result", "SUBCODE");
						response.put("subs", subs);
						response.put("message", "서브코드로는 재고조정을 할 수 없습니다 — " + sb
						        + " . 주코드 줄에서 조정하세요(서브코드로 넣으면 재고가 두 코드로 갈라집니다).");
						return response;
					}
				}

				/* ★★승인 뒤에만 저장된다 (2026-11-18 사용자 「총괄관리자 및 부관리자가 승인해야 저장되게 — 작성 후 승인이 돼야 저장」).
				   총괄관리자·부관리자(MAIN_GU 1·2)가 직접 누른 저장은 그 자리에서 반영된다(본인이 곧 승인자).
				   그 밖의 직원은 재고를 바꾸지 않고 «승인 요청»(TBL_STOCK_ADJ_REQ)으로 쌓는다 — result "REQ". 관리자가 /prod/stockAdjReqAct.do 로 승인하면 그때 반영된다.
				   ★막는 곳이 여기(서버)다 — 이 주소를 쓰는 화면(재고 일괄조정 · 상품코드등록 수정 창의 재고수량 칸)이 전부 같은 규칙을 탄다. */
				if (!empAdmin(session)) {
					int cnt = 0, dsum = 0;
					for (egovframework.konet.user.model.StockAdjHisDTO r : rows) {
						if (r == null || r.getProdSeq() == null) continue;
						int d = adjDiff(r); if (d == 0) continue;
						cnt++; dsum += d;
					}
					if (cnt == 0) { response.put("result", "FAIL"); response.put("message", "고친 줄이 없습니다."); return response; }
					Map<String,Object> rq = new HashMap<String,Object>();
					rq.put("compCd", head.getCompCd()); rq.put("baseDt", head.getBaseDt()); rq.put("whCd", head.getWhCd());
					String rmk = head.getRemark() == null ? "" : head.getRemark(); rq.put("remark", rmk.length() > 190 ? rmk.substring(0, 190) : rmk);
					rq.put("itemCnt", Integer.valueOf(cnt)); rq.put("diffSum", Integer.valueOf(dsum));
					rq.put("payload", COMP_JSON.writeValueAsString(body.get("rows")));
					String src = str(body.get("src")); rq.put("src", src == null || src.isEmpty() ? "stockAdj" : (src.length() > 20 ? src.substring(0, 20) : src));
					rq.put("reqUser", head.getRegUser()); rq.put("reqIp", head.getRegIp());
					svc.insertStockAdjReq(rq);
					response.put("result", "REQ");
					response.put("reqSeq", rq.get("reqSeq"));
					response.put("cnt", Integer.valueOf(cnt));
					response.put("message", "승인 요청으로 올렸습니다 — 총괄관리자·부관리자가 승인하면 재고에 반영됩니다. (재고는 아직 바뀌지 않았습니다)");
					return response;
				}

				int n = svc.saveStockAdjBatch(head, rows);
				response.put("result", "OK");
				response.put("cnt", Integer.valueOf(n));
				response.put("batchNo", head.getBatchNo());
			} catch (Exception e) {
				response.put("result", "FAIL");
				response.put("message", e.getMessage());
			}
			return response;
		}

		/* ══ 재고 일괄조정 — 승인 요청 (2026-11-18) ══════════════════════════════════════════════════
		     · /prod/stockAdjReqList.do : 승인 대기 전부 + 끝난 것 최근 60일(pendOnly=Y 면 대기만). 응답에 admin(Y/N)·me 를 함께 — 화면이 단추를 가른다.
		     · /prod/stockAdjReqAct.do  : {reqSeq, act, memo} — act A 승인(관리자) · R 반려(관리자 · 사유) · C 취소(요청한 본인 또는 관리자).
		       승인 = ①상태를 P→A 로 먼저 잡는다(동시에 두 번 승인해도 한 번만) ②PAYLOAD 를 종전 저장(saveStockAdjBatch)에 그대로 태운다
		              ③실패하면 P 로 되돌리고 사유를 돌려준다. 조정 줄의 등록자 = «요청한 사람»(누가 실사했나), 승인자는 요청 표와 사유 꼬리에 남는다.
		       ★승인 때도 「서브코드로는 조정 불가」 관문을 다시 본다(요청 뒤에 매칭코드가 걸렸을 수 있다).
		       ★반영되는 것은 요청 때의 «전 → 후 차이(증감)» 다 — 요청과 승인 사이에 출고가 더 나갔어도 증감은 같다. */
		/** 요청의 조정 줄(JSON)에서 «실제로 바뀌는 첫 상품»의 이름 — 못 읽으면 빈 글자(알림에서 상품명만 빠진다). 2026-11-18 */
		@SuppressWarnings("unchecked")
		private static String adjReqFirstNm(String payload) {
			try {
				if (payload == null || payload.trim().isEmpty()) return "";
				Object raw = COMP_JSON.readValue(payload, java.util.List.class);
				String first = "";
				for (Object o : (java.util.List<Object>) raw) {
					if (!(o instanceof Map)) continue;
					Map<String,Object> m = (Map<String,Object>) o;
					String nm = m.get("prodNm") == null ? "" : String.valueOf(m.get("prodNm")).trim();
					if (nm.isEmpty()) nm = m.get("prodCd") == null ? "" : String.valueOf(m.get("prodCd")).trim();
					if (first.isEmpty()) first = nm;
					int pack = empInt(m.get("packQty")); if (pack < 1) pack = 1;
					if (empInt(m.get("aftBox")) * pack + empInt(m.get("aftEa")) - empInt(m.get("befQty")) != 0) return nm;
				}
				return first;
			} catch (Exception e) { return ""; }
		}
		private static int adjDiff(egovframework.konet.user.model.StockAdjHisDTO r) {
			int pack = (r.getPackQty() == null || r.getPackQty() < 1) ? 1 : r.getPackQty();
			int aft = (r.getAftBox() == null ? 0 : r.getAftBox()) * pack + (r.getAftEa() == null ? 0 : r.getAftEa());
			return aft - (r.getBefQty() == null ? 0 : r.getBefQty());
		}
		@RequestMapping(value="/prod/stockAdjReqList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockAdjReqList(@RequestParam(value="pendOnly", required=false) String pendOnly, HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			if (!adjLoggedIn(session)) { response.put("result", "FAIL"); response.put("login", Boolean.TRUE); response.put("message", ADJ_LOGIN_MSG); return response; }
			response.put("admin", empAdmin(session) ? "Y" : "N");
			response.put("me", empUser(session));
			try {
				Map<String,Object> p = new HashMap<String,Object>();
				p.put("compCd", session.getAttribute("s_comp_cd")); p.put("reqSeq", null); p.put("pendOnly", "Y".equals(pendOnly) ? "Y" : "");
				response.put("data", svc.selectStockAdjReqList(p));
				response.put("result", "OK");
				/* 내 요청의 결과 중 안 본 것 — 화면 위 「내 요청 결과」 띠 (2026-11-18). 칸이 없으면 빈 목록 */
				try { Map<String,Object> q2 = new HashMap<String,Object>(); q2.put("compCd", session.getAttribute("s_comp_cd")); q2.put("userId", empUser(session));
				      response.put("mine", svc.selectStockAdjReqMine(q2)); }
				catch (Exception ex) { response.put("mine", new java.util.ArrayList<Object>()); }
			} catch (Exception e) {
				response.put("result", "FAIL"); response.put("data", new java.util.ArrayList<Object>());
				response.put("message", e.getMessage());
			}
			return response;
		}
		/** 내 요청 결과를 [확인했습니다] — 승인·반려된 내 요청을 «봤음»으로(메뉴 배지·결과 띠가 사라진다). 2026-11-18 */
		@RequestMapping(value="/prod/stockAdjReqSeen.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockAdjReqSeen(HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			if (!adjLoggedIn(session)) { response.put("result", "FAIL"); response.put("login", Boolean.TRUE); response.put("message", ADJ_LOGIN_MSG); return response; }
			try {
				Map<String,Object> p = new HashMap<String,Object>(); p.put("compCd", session.getAttribute("s_comp_cd")); p.put("userId", empUser(session));
				response.put("cnt", svc.updateStockAdjReqSeen(p)); response.put("result", "OK");
			} catch (Exception e) { response.put("result", "FAIL"); response.put("message", e.getMessage()); }
			return response;
		}
		@RequestMapping(value="/prod/stockAdjReqAct.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockAdjReqAct(@RequestBody Map<String,Object> body, HttpSession session, HttpServletRequest request) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			if (!adjLoggedIn(session)) { response.put("result", "FAIL"); response.put("login", Boolean.TRUE); response.put("message", ADJ_LOGIN_MSG); return response; }
			String compCd = (String) session.getAttribute("s_comp_cd"), me = empUser(session);
			boolean admin = empAdmin(session);
			String act = str(body.get("act")); Long reqSeq = lng(body.get("reqSeq"));
			String memo = str(body.get("memo")); if (memo == null) memo = ""; if (memo.length() > 190) memo = memo.substring(0, 190);
			if (reqSeq == null || act == null || !act.matches("[ARC]")) { response.put("result", "FAIL"); response.put("message", "요청 번호나 처리 구분이 없습니다."); return response; }
			try {
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", compCd); q.put("reqSeq", reqSeq); q.put("pendOnly", "");
				java.util.List<Map<String,Object>> one = svc.selectStockAdjReqList(q);
				if (one == null || one.isEmpty()) { response.put("result", "FAIL"); response.put("message", "승인 요청을 찾을 수 없습니다."); return response; }
				Map<String,Object> rq = one.get(0);
				String reqUser = poStr(rq.get("reqUser"));
				if (!"P".equals(poStr(rq.get("statGb")))) { response.put("result", "FAIL"); response.put("message", "이미 처리된 요청입니다 — 목록을 다시 읽어 주세요."); return response; }
				if ("C".equals(act) ? !(admin || me.equals(reqUser)) : !admin) {
					response.put("result", "FAIL");
					response.put("message", "C".equals(act) ? "요청한 본인이나 관리자만 취소할 수 있습니다." : "총괄관리자·부관리자만 승인·반려할 수 있습니다.");
					return response;
				}
				if ("R".equals(act) && memo.isEmpty()) { response.put("result", "FAIL"); response.put("message", "반려 사유를 적어 주세요."); return response; }

				Map<String,Object> up = new HashMap<String,Object>();
				up.put("compCd", compCd); up.put("reqSeq", reqSeq); up.put("fromStat", "P"); up.put("statGb", act);
				up.put("apprUser", me); up.put("apprMemo", memo); up.put("batchNo", null);
				if (!"A".equals(act)) {                                   // 반려 · 취소 — 재고는 건드리지 않는다
					if (svc.updateStockAdjReqStat(up) <= 0) { response.put("result", "FAIL"); response.put("message", "이미 처리된 요청입니다 — 목록을 다시 읽어 주세요."); return response; }
					response.put("result", "OK"); response.put("statGb", act);
					return response;
				}

				/* ── 승인 : 요청 줄을 종전 저장에 그대로 태운다 ── */
				java.util.List<egovframework.konet.user.model.StockAdjHisDTO> rows = new java.util.ArrayList<egovframework.konet.user.model.StockAdjHisDTO>();
				Object raw = COMP_JSON.readValue(poStr(rq.get("payload")).isEmpty() ? "[]" : String.valueOf(rq.get("payload")), java.util.List.class);
				java.util.LinkedHashSet<String> cds = new java.util.LinkedHashSet<String>();
				if (raw instanceof java.util.List) {
					for (Object o : (java.util.List<?>) raw) {
						if (!(o instanceof Map)) continue;
						Map<?,?> m = (Map<?,?>) o;
						egovframework.konet.user.model.StockAdjHisDTO r = new egovframework.konet.user.model.StockAdjHisDTO();
						r.setProdSeq(lng(m.get("prodSeq"))); r.setProdCd(str(m.get("prodCd"))); r.setPackQty(intg(m.get("packQty")));
						r.setBefQty(intg(m.get("befQty"))); r.setBefBox(intg(m.get("befBox"))); r.setBefEa(intg(m.get("befEa")));
						r.setAftBox(intg(m.get("aftBox"))); r.setAftEa(intg(m.get("aftEa")));
						rows.add(r);
						if (r.getProdCd() != null && !r.getProdCd().trim().isEmpty()) cds.add(r.getProdCd().trim());
					}
				}
				if (rows.isEmpty()) { response.put("result", "FAIL"); response.put("message", "요청에 조정 줄이 없습니다."); return response; }
				if (!cds.isEmpty()) {
					Map<String,Object> sp = new HashMap<String,Object>(); sp.put("codes", new java.util.ArrayList<String>(cds)); sp.put("compCd", compCd);
					java.util.List<egovframework.konet.user.model.ExtItemDTO> subs = svc.selectSubCodesAmong(sp);
					if (subs != null && !subs.isEmpty()) {
						StringBuilder sb = new StringBuilder();
						for (egovframework.konet.user.model.ExtItemDTO s : subs) { if (sb.length() > 0) sb.append(" / "); sb.append(poStr(s.getExtItemCd())).append("(서브) → 주코드 ").append(poStr(s.getProdCd())); }
						response.put("result", "FAIL");
						response.put("message", "서브코드가 섞여 있어 승인할 수 없습니다 — " + sb + " . 반려한 뒤 주코드 줄로 다시 요청하게 하세요.");
						return response;
					}
				}
				if (svc.updateStockAdjReqStat(up) <= 0) { response.put("result", "FAIL"); response.put("message", "이미 처리된 요청입니다 — 목록을 다시 읽어 주세요."); return response; }
				egovframework.konet.user.model.StockAdjHisDTO head = new egovframework.konet.user.model.StockAdjHisDTO();
				head.setCompCd(compCd);
				head.setBaseDt(poStr(rq.get("baseDt")));
				head.setWhCd(poStr(rq.get("whCd")).isEmpty() ? null : poStr(rq.get("whCd")));
				String rmk = poStr(rq.get("remark")); if (rmk.isEmpty()) rmk = "재고 일괄조정";
				String tail = " (승인 " + (empUserNm(session).isEmpty() ? me : empUserNm(session)) + ")";
				head.setRemark((rmk.length() + tail.length() > 200 ? rmk.substring(0, Math.max(0, 200 - tail.length())) : rmk) + tail);
				head.setRegUser(reqUser.isEmpty() ? me : reqUser);
				head.setRegIp(request.getRemoteAddr());
				int n;
				try {
					n = svc.saveStockAdjBatch(head, rows);
				} catch (Exception se) {                                  // 반영 실패(마감 확정월 등) — 요청을 대기로 되돌린다
					Map<String,Object> back = new HashMap<String,Object>(up);
					back.put("fromStat", "A"); back.put("statGb", "P"); back.put("apprUser", null); back.put("apprMemo", null);
					try { svc.updateStockAdjReqStat(back); } catch (Exception ignore) { log.error(" stockAdjReqAct 되돌리기 실패 : " + ignore.getMessage()); }
					response.put("result", "FAIL");
					response.put("message", "승인했지만 재고 반영에 실패해 대기로 되돌렸습니다 — " + (se.getMessage() == null ? "" : se.getMessage()));
					return response;
				}
				Map<String,Object> done = new HashMap<String,Object>(up);
				done.put("fromStat", "A"); done.put("statGb", "A"); done.put("batchNo", head.getBatchNo());
				try { svc.updateStockAdjReqStat(done); } catch (Exception ignore) { log.error(" stockAdjReqAct 묶음번호 기록 실패 : " + ignore.getMessage()); }
				response.put("result", "OK"); response.put("statGb", "A");
				response.put("cnt", Integer.valueOf(n)); response.put("batchNo", head.getBatchNo());
			} catch (Exception e) {
				response.put("result", "FAIL");
				response.put("message", e.getMessage());
			}
			return response;
		}

		/* ══ 서브코드 재고 정리 (2026-09-13) — 화면 prod/subStockFix.jsp ══════════════════════════════
		   ①재고가 남은 서브코드 ②서브코드로 잡힌 매입 줄(→ 매입등록으로 보냄) ③남은 재고 0 으로 조정.
		   ★③은 stockAdjSave 의 「서브코드로는 조정 불가」 관문의 <예외 길>이다 — 서브코드를 0 으로 비우는 것이 목적이라서.
		     주코드·수량은 서버가 원장으로 다시 센다(화면 값 무시). */
		@RequestMapping(value="/prod/subStockFix.do")
		public String subStockFix(HttpSession session, ModelMap model) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/prod/subStockFix";   // 아이프레임 전용
		}
		@RequestMapping(value="/prod/subStockList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> subStockList(HttpSession session) throws Exception {
			Map<String,Object> p = new HashMap<String,Object>();
			p.put("compCd", session.getAttribute("s_comp_cd"));   // Map 이라 직접 넣는다
			p.put("subCd", null);
			return svc.selectSubStock(p);
		}
		@RequestMapping(value="/prod/subStockZero.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> subStockZero(@RequestBody Map<String,Object> body,
		                                       HttpSession session, HttpServletRequest request) {
			Map<String,Object> response = new HashMap<String,Object>();
			try {
				String comp = (String) session.getAttribute("s_comp_cd");
				if (!adjLoggedIn(session)) { response.put("result", "FAIL"); response.put("login", Boolean.TRUE); response.put("message", ADJ_LOGIN_MSG); return response; }
				java.util.List<String> cds = new java.util.ArrayList<String>();
				Object raw = body.get("subCds");
				if (raw instanceof java.util.List)
					for (Object o : (java.util.List<?>) raw) { String s = str(o); if (s != null && !s.isEmpty()) cds.add(s); }
				if (cds.isEmpty()) { response.put("result", "FAIL"); response.put("message", "고른 서브코드가 없습니다."); return response; }
				String m = str(body.get("merge"));
				boolean merge = !("false".equalsIgnoreCase(m) || "N".equalsIgnoreCase(m));   // 기본 = 합침
				Map<String,Object> r = svc.saveSubStockZero(cds, merge, comp,
				        (String) session.getAttribute("s_user_id"), request.getRemoteAddr());
				response.putAll(r);
				response.put("result", "OK");
			} catch (Exception e) {
				response.put("result", "FAIL");
				response.put("message", e.getMessage());
			}
			return response;
		}

		/* 조정 이력 */
		@RequestMapping(value="/prod/stockAdjHisList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockAdjHisList(@ModelAttribute("DTO") egovframework.konet.user.model.StockAdjHisDTO dto,
		                                          HttpSession session) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			dto.setCompCd((String) session.getAttribute("s_comp_cd"));
			response.put("data", svc.selectStockAdjHisList(dto));
			return response;
		}

		/* 묶음 되돌리기 · 한 줄만 취소(adjSeq, 2026-11-19) */
		@RequestMapping(value="/prod/stockAdjCancel.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> stockAdjCancel(@ModelAttribute("DTO") egovframework.konet.user.model.StockAdjHisDTO dto,
		                                         HttpSession session, HttpServletRequest request) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			if (!adjLoggedIn(session)) { response.put("result", "FAIL"); response.put("login", Boolean.TRUE); response.put("message", ADJ_LOGIN_MSG); return response; }
			try {
				dto.setCompCd((String) session.getAttribute("s_comp_cd"));
				dto.setRegUser((String) session.getAttribute("s_user_id"));
				dto.setRegIp(request.getRemoteAddr());
				/* adjSeq 가 오면 그 한 줄만, 아니면 묶음 통째로 (2026-11-19 사용자 「코드로 찾고 재고조정값 취소기능도」).
				   둘 다 없으면 아무것도 건드리지 않는다 — 조건 없는 UPDATE 가 나가지 않게 여기서 막는다 */
				boolean one = dto.getAdjSeq() != null && dto.getAdjSeq().longValue() > 0;
				if (!one && (dto.getBatchNo() == null || dto.getBatchNo().trim().isEmpty())) { response.put("result", "FAIL"); response.put("message", "무엇을 되돌릴지 정해지지 않았습니다."); return response; }
				int n = one ? svc.cancelStockAdjOne(dto) : svc.cancelStockAdjBatch(dto);
				if (n == 0) { response.put("result", "FAIL"); response.put("message", "이미 되돌렸거나 찾을 수 없는 조정입니다 — [이력조회]로 다시 확인해 주세요."); return response; }
				response.put("result", "OK");
				response.put("cnt", Integer.valueOf(n));
			} catch (Exception e) {
				response.put("result", "FAIL");
				response.put("message", e.getMessage());
			}
			return response;
		}

		/* --- 요청 본문 값 꺼내기 (JSON 은 숫자가 Integer·Double 로 섞여 온다) --- */
		private String str(Object o) { return o == null ? null : String.valueOf(o).trim(); }
		private Integer intg(Object o) {
			if (o == null || String.valueOf(o).trim().isEmpty()) return null;
			try { return Integer.valueOf((int) Double.parseDouble(String.valueOf(o))); }
			catch (Exception e) { return null; }
		}
		private Long lng(Object o) {
			if (o == null || String.valueOf(o).trim().isEmpty()) return null;
			try { return Long.valueOf((long) Double.parseDouble(String.valueOf(o))); }
			catch (Exception e) { return null; }
		}

		/* 입수수량 일괄 저장 — BOX/EA 환산 기준만 바꾼다(재고는 안 건드림) */
		@RequestMapping(value="/prod/packQtySave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> packQtySave(@RequestBody Map<String,Object> body,
		                                      HttpSession session, HttpServletRequest request) throws Exception {
			Map<String,Object> response = new HashMap<String,Object>();
			try {
				String compCd = (String) session.getAttribute("s_comp_cd");
				String user   = (String) session.getAttribute("s_user_id");
				String ip     = request.getRemoteAddr();

				java.util.List<egovframework.konet.user.model.StockMstDTO> rows =
				        new java.util.ArrayList<egovframework.konet.user.model.StockMstDTO>();

				Object raw = body.get("rows");
				if (raw instanceof java.util.List) {
					for (Object o : (java.util.List<?>) raw) {
						if (!(o instanceof Map)) continue;
						Map<?,?> m = (Map<?,?>) o;
						egovframework.konet.user.model.StockMstDTO r =
						        new egovframework.konet.user.model.StockMstDTO();
						r.setCompCd(compCd);
						r.setProdSeq(lng(m.get("prodSeq")));
						r.setPackQty(intg(m.get("packQty")));
						r.setRegUser(user);
						r.setRegIp(ip);
						rows.add(r);
					}
				}
				int n = svc.saveProdPackQty(rows);
				response.put("result", "OK");
				response.put("cnt", Integer.valueOf(n));
			} catch (Exception e) {
				response.put("result", "FAIL");
				response.put("message", e.getMessage());
			}
			return response;
		}
		/* ═══════════════════════════════════════════════════════════════════════════════
		   직원 공지사항 · 직원 메신저 (2026-09-22 신설) — 셸 메뉴 「직원 소통」 ▸ 직원 공지사항 / 직원 메신저 (iframe 화면 2개)
		     · 화면 : /emp/notice.do → mangr/empNotice.jsp · /emp/msg.do → mangr/empMsg.jsp
		     · 자료 : 전부 POST + JSON 본문(@RequestBody) — HTMLTagFilter 가 파라미터의 <>&"' 를 바꾸므로 글 본문은 파라미터로 받지 않는다.
		     · 응답 : {result:'OK'|'FAIL', message, ...}. 세션이 없으면 401 이 아니라 FAIL(login) — 화면이 「다시 로그인」 안내를 띄운다.
		     · 권한 : 공지 쓰기 = 회사 직원 누구나(2026-10-22, 사용자 「누구나 접근 가능한 레벨로」) · 고치기·지우기 = 작성자 또는 관리자(MAIN_GU 1·2, empAdmin()) · 읽기는 전원.
		              메신저는 회사 직원 누구나, 방 소속은 서비스가 본다(남의 방 글은 못 읽고 못 쓴다).
		     · 배지 : /emp/badge.do — 셸(asset/js/emp-badge.js)이 30초마다 묻는다. 안 읽은 공지(최근 60일)·안 읽은 메시지 수.
		   ═══════════════════════════════════════════════════════════════════════════════ */
		private static boolean empAdmin(HttpSession s) {
			String gu = s.getAttribute("s_main_gu") == null ? "" : String.valueOf(s.getAttribute("s_main_gu")).trim();
			return "1".equals(gu) || "2".equals(gu);
		}
		private static String empUser(HttpSession s) { return s.getAttribute("s_user_id") == null ? "" : String.valueOf(s.getAttribute("s_user_id")).trim(); }
		private static String empUserNm(HttpSession s) { return s.getAttribute("s_user_nm") == null ? "" : String.valueOf(s.getAttribute("s_user_nm")).trim(); }
		private static int empInt(Object o) {
			if (o == null) return 0;
			if (o instanceof Number) return ((Number) o).intValue();
			try { return Integer.parseInt(String.valueOf(o).trim().split("[.]")[0]); } catch (Exception e) { return 0; }
		}
		@SuppressWarnings("unchecked")
		private static java.util.List<String> empIds(Object o) {
			java.util.List<String> r = new java.util.ArrayList<String>();
			if (o instanceof java.util.List) for (Object x : (java.util.List<Object>) o) if (x != null) r.add(String.valueOf(x).trim());
			return r;
		}
		private static Map<String,Object> empFail(String msg) {
			Map<String,Object> r = new HashMap<String,Object>(); r.put("result", "FAIL"); r.put("message", msg); return r;
		}
		private static final Map<String,Object> EMP_LOGIN = new HashMap<String,Object>();
		static { EMP_LOGIN.put("result", "FAIL"); EMP_LOGIN.put("message", "로그인이 끊겼습니다 — 다시 로그인해 주세요."); EMP_LOGIN.put("login", "N"); }

		@RequestMapping(value="/emp/notice.do")
		public String empNotice(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/empNotice";
		}
		@RequestMapping(value="/emp/msg.do")
		public String empMsg(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/empMsg";
		}
		/** 직원 업무일지 (2026-11-08) — 메신저 글(「11/6」 날짜 줄 + 번호 줄)을 직원 × 날짜 격자로 보는 읽기 전용 화면. 자료 = /emp/workLogList.do */
		@RequestMapping(value="/emp/workLog.do")
		public String empWorkLog(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/empWorkLog";
		}

		/** 배지 — 셸이 30초마다. 세션이 없으면 조용히 0(로그인 화면으로 튕기지 않는다) */
		@RequestMapping(value="/emp/badge.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empBadge(HttpSession session) {
			Map<String,Object> r = new HashMap<String,Object>();
			try {
				if (!adjLoggedIn(session)) { r.put("result", "FAIL"); r.put("login", "N"); return r; }
				r.putAll(svc.empBadge(sessComp(session), empUser(session)));
				/* 재고 조정 승인 대기 건수 (2026-11-18 「대기 중인 승인 요청 수를 관리자 메뉴에 빨간 배지」) — 승인할 수 있는 사람(총괄관리자·부관리자)에게만.
				   표가 없거나 조회가 실패해도 공지·메신저 배지는 그대로 나가게 따로 잡는다(칸이 없으면 화면은 배지를 안 그린다). */
				if (empAdmin(session)) {
					try { Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", sessComp(session)); r.put("adjReq", svc.selectStockAdjReqPendCnt(q)); }
					catch (Exception ex) { log.error(" empBadge adjReq ERROR : " + ex.getMessage()); }
				}
				/* 재고 변동 확인 — 미확인 전표 건수 (2026-11-26). 누구에게나(확인은 누구나 할 수 있다). 표가 아직 없으면 조회가 실패한다 → 이 칸만 빠진다 */
				try { Map<String,Object> qc = new HashMap<String,Object>(); qc.put("compCd", sessComp(session)); r.put("stkChk", svc.selectStockChkPendCnt(qc)); }
				catch (Exception ex) { /* 표 없음 — 조용히 */ }
				/* 카톡 업무 대장 — 아직 안 끝난 건(접수 talkR · 처리중 talkP) (2026-12-03). 표가 아직 없으면 조회가 실패한다 → 이 칸만 빠진다 */
				try { Map<String,Object> tk = talkSvc.openCnt(sessComp(session)); r.put("talkR", tk.get("r")); r.put("talkP", tk.get("p")); }
				catch (Exception ex) { /* 표 없음 — 조용히 */ }
				/* 내가 올린 재고 조정 요청의 결과(승인·반려) 중 아직 [확인했습니다] 안 한 것 (2026-11-18 「요청한 직원에게도 승인/반려 결과 알림 표시」).
				   adjMine = 건수 · adjMineList = 최근 5건(번호·상태·처리자·반려 사유) — 화면이 배지와 알림 글을 만든다.
				   칸(REQ_SEEN_DTTM)이 아직 없으면 조회가 실패한다 → 이 칸들만 빠지고 나머지 배지는 그대로. */
				try {
					Map<String,Object> q2 = new HashMap<String,Object>(); q2.put("compCd", sessComp(session)); q2.put("userId", empUser(session));
					java.util.List<Map<String,Object>> ml = svc.selectStockAdjReqMine(q2);
					int mn = (ml == null) ? 0 : ml.size();
					r.put("adjMine", mn);
					if (mn > 0) {   /* 30초마다 도는 응답이라 조정 줄(PAYLOAD)은 떼고 «첫 상품명»만 — 알림 글 「요청 #1 (종이컵 외 1건)」에 쓴다 */
						java.util.List<Map<String,Object>> brief = new java.util.ArrayList<Map<String,Object>>();
						for (int i = 0; i < mn && i < 5; i++) {
							Map<String,Object> row = new HashMap<String,Object>(ml.get(i));
							Object pl = row.remove("payload");
							row.put("itemNm", adjReqFirstNm(pl == null ? null : String.valueOf(pl)));
							brief.add(row);
						}
						r.put("adjMineList", brief);
					}
				} catch (Exception ex) { log.error(" empBadge adjMine ERROR : " + ex.getMessage()); }
				r.put("result", "OK");
			} catch (Exception e) { log.error(" empBadge ERROR : " + e.getMessage()); r.put("result", "FAIL"); r.put("message", e.getMessage()); }
			return r;
		}

		/** 직원 목록(대화 상대 고르기) + 내 정보·권한 */
		@RequestMapping(value="/emp/users.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empUsers(HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				Map<String,Object> r = new HashMap<String,Object>();
				r.put("result", "OK");
				r.put("list", svc.empUsers(sessComp(session)));
				r.put("me", empUser(session)); r.put("meNm", empUserNm(session)); r.put("admin", empAdmin(session) ? "Y" : "N");
				return r;
			} catch (Exception e) { log.error(" empUsers ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}

		/* ── 공지 ── */
		@RequestMapping(value="/emp/noticeList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empNoticeList(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				Map<String,Object> r = new HashMap<String,Object>();
				r.put("result", "OK");
				/* 기간 지남·게시 예정 공지는 관리자가 공지 화면에서 켰을 때만(inclExp) — 셸 흐름 띠·우측 패널·일반 직원은 게시 중인 것만 (2026-09-22) */
				boolean inclExp = empAdmin(session) && "Y".equals(String.valueOf(body.get("inclExp")));
				java.util.List<java.util.Map<String,Object>> list = svc.empNoticeList(sessComp(session), empUser(session), body.get("findData") == null ? "" : String.valueOf(body.get("findData")), inclExp);
				/* 읽은 사람 이름(readNames, 2026-10-27) — 직원 누구에게나 보인다(사용자 「읽은 사람은 다 보이게」 — 같은 날 잠깐 총괄관리자만으로 했다가 되돌림) */
				boolean adm = empAdmin(session); String me = empUser(session);
				r.put("list", list);
				r.put("me", me); r.put("meNm", empUserNm(session)); r.put("admin", adm ? "Y" : "N");
				return r;
			} catch (Exception e) { log.error(" empNoticeList ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		@RequestMapping(value="/emp/noticeGet.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empNoticeGet(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				int seq = empInt(body.get("noticeSeq"));
				if (seq <= 0) return empFail("공지 번호가 없습니다.");
				Map<String,Object> n = svc.empNoticeGet(sessComp(session), empUser(session), seq);
				if (n == null) return empFail("공지가 없습니다(삭제됐을 수 있습니다).");
				Map<String,Object> r = new HashMap<String,Object>();
				r.put("result", "OK"); r.put("notice", n); r.put("admin", empAdmin(session) ? "Y" : "N");   /* 읽은 사람(readers) 이름은 누구에게나 (2026-10-27 「읽은 사람은 다 보이게」) */
				return r;
			} catch (Exception e) { log.error(" empNoticeGet ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		@RequestMapping(value="/emp/noticeSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empNoticeSave(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				int seq = svc.empNoticeSave(sessComp(session), empUser(session), empUserNm(session), body, empAdmin(session));   // 2026-10-22 쓰기는 누구나 · 고치기는 작성자(또는 관리자)
				Map<String,Object> r = new HashMap<String,Object>();
				r.put("result", "OK"); r.put("noticeSeq", seq);
				return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empNoticeSave ERROR : " + e.getMessage()); return empFail("저장 중 오류 : " + e.getMessage()); }
		}
		@RequestMapping(value="/emp/noticeDel.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empNoticeDel(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				int n = svc.empNoticeDelete(sessComp(session), empUser(session), empInt(body.get("noticeSeq")), empAdmin(session));   // 작성자(또는 관리자)만
				if (n == 0) return empFail("지울 공지가 없습니다.");
				Map<String,Object> r = new HashMap<String,Object>(); r.put("result", "OK"); return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empNoticeDel ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}

		/* ── 메신저 ── */
		@RequestMapping(value="/emp/roomList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empRoomList(HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				Map<String,Object> r = new HashMap<String,Object>();
				r.put("result", "OK");
				r.put("list", svc.empRoomList(sessComp(session), empUser(session)));
				r.put("me", empUser(session)); r.put("meNm", empUserNm(session));
				return r;
			} catch (Exception e) { log.error(" empRoomList ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		/** 대화 열기 — users 1명이면 1:1(있으면 그 방), 2명 이상이면 그룹(새 방, roomNm 선택) */
		@RequestMapping(value="/emp/roomOpen.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empRoomOpen(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				Map<String,Object> r = svc.empRoomOpen(sessComp(session), empUser(session), empUserNm(session), empIds(body.get("users")),
				                                       body.get("roomNm") == null ? "" : String.valueOf(body.get("roomNm")));
				r.put("result", "OK");
				return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empRoomOpen ERROR : " + e.getMessage()); return empFail("대화방을 여는 중 오류 : " + e.getMessage()); }
		}
		/** 글 목록 — afterSeq(새 글만) / beforeSeq(위로 더 보기) / 둘 다 0 = 최근 100건 */
		@RequestMapping(value="/emp/msgList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empMsgList(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				Map<String,Object> r = svc.empMsgList(sessComp(session), empUser(session), empInt(body.get("roomSeq")), empInt(body.get("afterSeq")), empInt(body.get("beforeSeq")));
				r.put("result", "OK"); r.put("me", empUser(session));
				return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empMsgList ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		/** 직원 업무일지 자료 (2026-11-08) — {frDt, toDt(YYYY-MM-DD · 보낸 때 기준), roomSeq(0 = 내 방 전부)} → list(글 원문)·rooms(내 방 목록). 내가 든 방의 글만(서비스·SQL 이 가른다) */
		@RequestMapping(value="/emp/workLogList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empWorkLogList(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				Map<String,Object> r = svc.empWorkLog(sessComp(session), empUser(session),
					body.get("frDt") == null ? "" : String.valueOf(body.get("frDt")), body.get("toDt") == null ? "" : String.valueOf(body.get("toDt")), empInt(body.get("roomSeq")));
				r.put("result", "OK"); r.put("me", empUser(session)); r.put("meNm", empUserNm(session)); r.put("master", "1".equals(String.valueOf(session.getAttribute("s_main_gu")).trim()) ? "Y" : "N");   /* 총괄관리자(마스터) — 업무일지 직원 칸에 「나」로 띄우지 않는다 (2026-12-07) */
				return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empWorkLogList ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		/** 직원 업무일지 작성분 (2026-12-07 사용자 「직원업무일지를 여기서 작성」 「대표자 일정처럼 진행체크」) — 표 TBL_EMP_WORKLOG (docs/sql/20261207_emp_worklog.sql).
		    {frDt, toDt(YYYY-MM-DD · 일지 날짜)} → list. 읽기는 회사 전원. 표가 아직 없으면 noTable=Y(화면은 메신저 일지만 보이고 안내 띠) */
		@RequestMapping(value="/emp/wlList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empWlList(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				Map<String,Object> r = new HashMap<String,Object>();
				r.put("list", svc.empWlList(sessComp(session), body.get("frDt") == null ? "" : String.valueOf(body.get("frDt")), body.get("toDt") == null ? "" : String.valueOf(body.get("toDt"))));
				r.put("result", "OK"); r.put("me", empUser(session)); r.put("meNm", empUserNm(session)); r.put("master", "1".equals(String.valueOf(session.getAttribute("s_main_gu")).trim()) ? "Y" : "N");   /* 총괄관리자(마스터) — 업무일지 직원 칸에 「나」로 띄우지 않는다 (2026-12-07) */
				return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) {
				String m = e.getMessage() == null ? "" : e.getMessage();
				if (m.indexOf("TBL_EMP_WORKLOG") >= 0) { Map<String,Object> r = empFail("업무일지 표(TBL_EMP_WORKLOG)가 아직 없습니다 — docs/sql/20261207_emp_worklog.sql 을 운영 DB 에서 한 번 실행해 주세요."); r.put("noTable", "Y"); return r; }
				log.error(" empWlList ERROR : " + m); return empFail(m);
			}
		}
		/** 내 일지 저장 — {workDt(YYYY-MM-DD), content(편집기 HTML · 줄 끝 「 완료」/「 취소」 = 상태 · ceoClean 으로 거른다)}. 본인 것만 · 내용이 비면 지운다. 줄 체크도 이것으로(내용 통째) */
		@RequestMapping(value="/emp/wlSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empWlSave(@RequestBody Map<String,Object> body, HttpServletRequest request, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				/* 주인 = 로그인한 나. ★본인 것은 본인만 — 총괄관리자(마스터)도 남의 일지는 못 쓴다(2026-12-07 사용자 「마스터도 본인 것만 수정되게 · 본인 것은 본인이」, 같은 날 넣었던 마스터 대신 쓰기를 없앰) */
				String owner = empUser(session);
				String tgt = body.get("userId") == null ? "" : String.valueOf(body.get("userId")).trim();
				if (!tgt.isEmpty() && !tgt.equals(owner)) return empFail("내 일지만 쓰고 고칠 수 있습니다.");
				if ("1".equals(String.valueOf(session.getAttribute("s_main_gu")).trim())) return empFail("업무일지는 각 직원이 본인 계정으로 로그인해서 씁니다.");   /* 같은 날 사용자 「마스터는 보기만 합니다」 */
				Map<String,Object> r = svc.empWlSave(sessComp(session), owner, empUserNm(session),
					body.get("workDt") == null ? "" : String.valueOf(body.get("workDt")), ceoClean(body.get("content") == null ? "" : String.valueOf(body.get("content"))), request.getRemoteAddr());
				r.put("result", "OK");
				return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) {
				String m = e.getMessage() == null ? "" : e.getMessage();
				if (m.indexOf("TBL_EMP_WORKLOG") >= 0) { Map<String,Object> r = empFail("업무일지 표(TBL_EMP_WORKLOG)가 아직 없습니다 — docs/sql/20261207_emp_worklog.sql 을 운영 DB 에서 한 번 실행해 주세요."); r.put("noTable", "Y"); return r; }
				log.error(" empWlSave ERROR : " + m); return empFail("저장하지 못했습니다 : " + m);
			}
		}
		@RequestMapping(value="/emp/msgSend.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empMsgSend(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				Map<String,Object> r = svc.empMsgSend(sessComp(session), empUser(session), empInt(body.get("roomSeq")), body.get("text") == null ? "" : String.valueOf(body.get("text")));
				r.put("result", "OK");
				return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empMsgSend ERROR : " + e.getMessage()); return empFail("보내는 중 오류 : " + e.getMessage()); }
		}
		@RequestMapping(value="/emp/roomRead.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empRoomRead(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				svc.empRoomRead(sessComp(session), empUser(session), empInt(body.get("roomSeq")), empInt(body.get("lastSeq")));
				Map<String,Object> r = new HashMap<String,Object>(); r.put("result", "OK"); return r;
			} catch (Exception e) { log.error(" empRoomRead ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		@RequestMapping(value="/emp/roomLeave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empRoomLeave(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				svc.empRoomLeave(sessComp(session), empUser(session), empUserNm(session), empInt(body.get("roomSeq")));
				Map<String,Object> r = new HashMap<String,Object>(); r.put("result", "OK"); return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empRoomLeave ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		@RequestMapping(value="/emp/roomInvite.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empRoomInvite(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				int n = svc.empRoomInvite(sessComp(session), empUser(session), empUserNm(session), empInt(body.get("roomSeq")), empIds(body.get("users")));
				Map<String,Object> r = new HashMap<String,Object>(); r.put("result", "OK"); r.put("cnt", n); return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empRoomInvite ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		@RequestMapping(value="/emp/roomRename.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empRoomRename(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				svc.empRoomRename(sessComp(session), empUser(session), empInt(body.get("roomSeq")), body.get("roomNm") == null ? "" : String.valueOf(body.get("roomNm")));
				Map<String,Object> r = new HashMap<String,Object>(); r.put("result", "OK"); return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empRoomRename ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}
		/** 내 글 지우기 (2026-09-22) — 본인 것만(서비스가 USER_ID 로 막는다). 지운 자리는 「삭제된 글입니다」로 남는다 */
		@RequestMapping(value="/emp/msgDel.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> empMsgDel(@RequestBody Map<String,Object> body, HttpSession session) {
			try {
				if (!adjLoggedIn(session)) return EMP_LOGIN;
				svc.empMsgDel(sessComp(session), empUser(session), empInt(body.get("roomSeq")), empInt(body.get("msgSeq")));
				Map<String,Object> r = new HashMap<String,Object>(); r.put("result", "OK"); return r;
			} catch (IllegalArgumentException e) { return empFail(e.getMessage());
			} catch (Exception e) { log.error(" empMsgDel ERROR : " + e.getMessage()); return empFail(e.getMessage()); }
		}

		/* ══════════════════════════════════════════════════════════════════════════
		   직원 휴가 관리 (2026-10-21 사용자 「기존 직원 휴가 내용을 메시지로 처리 → 연차·월차·반차·병가 등 구분으로 직원별 휴가 관리,
		                                   메뉴는 직원 메신저 밑에, 달력으로 한눈에, 총괄관리자는 현황을 한눈에, 엑셀 월별·연별·사원별」)
		     · 화면 = mangr/leaveMng.jsp (셸 iframe panel-leaveMng) · 표 = TBL_LEAVE_MST / TBL_LEAVE_QUOTA (docs/sql/20261021_leave.sql)
		     · 권한 = 세션 s_main_gu 1(총괄관리자)만 관리자 : 모든 직원의 휴가 등록·수정·삭제·승인·반려 + 부여 일수 설정
		              (2026-10-21 사용자 「기존 정보 설정은 총괄관리자가 수정할 수 있게」「수정은 본인 것만」 — 처음엔 부관리자(2)도 관리자였다)
		              그 밖(부관리자 2·담당자 3) → 제 휴가만 등록·수정·삭제(상태는 늘 「신청」), 현황은 전체를 본다(누가 쉬는지 알아야 하므로)
		     · 상태 = 신청 · 승인 · 반려. 총괄관리자가 넣으면 바로 승인. 겹치는 기간은 막는다(반차 오전·오후는 같은 날 둘 다 가능)
		   ══════════════════════════════════════════════════════════════════════════ */
		private boolean leaveAdmin(HttpSession session) {
			String gu = String.valueOf(session.getAttribute("s_main_gu")).trim();
			return "1".equals(gu);   /* 총괄관리자만 (2026-10-21) */
		}
		private Map<String,Object> leaveFail(String msg) { Map<String,Object> r = new HashMap<String,Object>(); r.put("error", msg); return r; }
		/** 휴가 구분 목록 (2026-10-21 사용자 「휴가 구분은 설정 아닌가요」) — 회사 설정(SET_JSON) 'leave' 덩어리 {gbs:[{nm,kind,half,color,use}]}.
		 *  kind = annual(연차에서 뺌) · monthly(월차에서 뺌) · other(따로 셈) · half = 반일(0.5일, 하루). 설정이 없거나 비면 기본 8가지.
		 *  화면(leaveUsers.do 의 gbs)과 저장 검사(leaveSave·leaveSaveMulti)가 같은 목록을 쓴다. 총괄관리자가 화면 [⚙ 휴가 구분]에서 compSetPatch key=leave 로 고친다 */
		@SuppressWarnings("unchecked")
		private java.util.List<Map<String,Object>> leaveGbs(HttpSession session) {
			java.util.List<Map<String,Object>> out = new java.util.ArrayList<Map<String,Object>>();
			try {
				String js = svc.selectCompSetJson(compParam(session, null));
				if (js != null && !js.trim().isEmpty()) {
					Map<String,Object> all = COMP_JSON.readValue(js, java.util.LinkedHashMap.class);
					Object lv = all.get("leave");
					if (lv instanceof Map) {
						Object gbs = ((Map<String,Object>) lv).get("gbs");
						if (gbs instanceof java.util.List) for (Object o : (java.util.List<Object>) gbs) {
							if (!(o instanceof Map)) continue;
							Map<String,Object> g = (Map<String,Object>) o;
							String nm = leaveStr(g.get("nm")); if (nm.isEmpty() || nm.length() > 20) continue;
							boolean dup = false; for (Map<String,Object> x : out) if (nm.equals(x.get("nm"))) dup = true; if (dup) continue;
							String kind = leaveStr(g.get("kind")); if (!kind.matches("annual|monthly|other")) kind = "other";
							String color = leaveStr(g.get("color")); if (!color.matches("#[0-9A-Fa-f]{6}")) color = "#5a6b7a";
							Map<String,Object> m = new java.util.LinkedHashMap<String,Object>();
							m.put("nm", nm); m.put("kind", kind); m.put("half", Boolean.TRUE.equals(g.get("half")) || "Y".equals(leaveStr(g.get("half"))));
							m.put("color", color); m.put("use", !(Boolean.FALSE.equals(g.get("use")) || "N".equals(leaveStr(g.get("use")))));
							out.add(m);
						}
					}
				}
			} catch (Exception e) { log.error(" leaveGbs ERROR : " + e.getMessage()); out.clear(); }
			if (out.isEmpty()) {
				String[][] D = { {"연차","annual","N","#137a6c"}, {"월차","monthly","N","#2f4f9a"}, {"반차(오전)","annual","Y","#6b4fa0"}, {"반차(오후)","annual","Y","#6b4fa0"},
				                 {"병가","other","N","#c0392b"}, {"경조","other","N","#b45309"}, {"공가","other","N","#3b7a57"}, {"기타","other","N","#5a6b7a"} };
				for (String[] d : D) { Map<String,Object> m = new java.util.LinkedHashMap<String,Object>(); m.put("nm", d[0]); m.put("kind", d[1]); m.put("half", "Y".equals(d[2])); m.put("color", d[3]); m.put("use", Boolean.TRUE); out.add(m); }
			}
			return out;
		}
		/** 쓰는 구분인지 — 맞으면 그 정의, 아니면 null */
		private Map<String,Object> leaveGbOf(HttpSession session, String nm) {
			for (Map<String,Object> g : leaveGbs(session)) if (nm.equals(g.get("nm")) && Boolean.TRUE.equals(g.get("use"))) return g;
			return null;
		}
		private static String leaveStr(Object v) { return v == null ? "" : String.valueOf(v).trim(); }
		/* yyyy-mm-dd / yyyymmdd → yyyymmdd. 틀리면 "" */
		private static String leaveYmd(Object v) {
			String s = leaveStr(v).replace("-", "");
			return s.matches("[0-9]{8}") ? s : "";
		}

		/** 거래처 통합(수금 묶음) 설정 화면 (2026-11-05) — 기준정보관리 ▸ 거래처 통합. 저장은 /user/compSetPatch.do(key custGrp) */
		@RequestMapping(value="/mangr/custGrp.do")
		public String custGrp(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			return ".raw/main/mangr/custGrp";
		}

		/* ══════════════════════════════════════════════════════════════════════════
		   대표이사 일정 (2026-11-19 사용자 「직원일정 말고 대표이사 일정 등록하고 완료여부 체크, 편집기능도」 「총괄관리자만 보여지면 됨」)
		     · 화면 = mangr/ceoSched.jsp (셸 iframe panel-ceoSched) · 표 = TBL_CEO_SCHED (docs/sql/20261119_ceo_sched.sql)
		     · 권한 = 총괄관리자(s_main_gu 1)만 — 메뉴(셸)도 같은 조건으로 가린다. 그 밖의 계정이 주소로 들어오면 화면은 안내만, 자료 호출은 전부 거절
		     · 내용(content)은 편집기로 쓴 HTML — 화면이 걸러서 보내지만 여기서도 한 번 더 거른다(ceoClean : 스크립트·그림·on… 속성 제거)
		     · 표가 아직 없으면(SQL 미실행) noTable=Y 를 실어 보내 화면이 「표를 먼저 만들어 주세요」를 띄운다
		   ══════════════════════════════════════════════════════════════════════════ */
		private static final java.util.regex.Pattern CEO_BAD_PAIR = java.util.regex.Pattern.compile("(?is)<\\s*(script|style|iframe|object|embed|noscript|template|svg|math)\\b[^>]*>.*?<\\s*/\\s*\\1\\s*>");
		private static final java.util.regex.Pattern CEO_BAD_TAG  = java.util.regex.Pattern.compile("(?is)<\\s*/?\\s*(script|style|iframe|object|embed|noscript|template|svg|math|link|meta|base|form|input|button|textarea|select|img|video|audio|canvas)\\b[^>]*>");
		private static final java.util.regex.Pattern CEO_ON_ATTR  = java.util.regex.Pattern.compile("(?i)\\son[a-z]+\\s*=\\s*(\"[^\"]*\"|'[^']*'|[^\\s>]+)");
		private static final java.util.regex.Pattern CEO_JS_URL   = java.util.regex.Pattern.compile("(?i)(href|src)\\s*=\\s*(\"\\s*(javascript|data|vbscript):[^\"]*\"|'\\s*(javascript|data|vbscript):[^']*'|(javascript|data|vbscript):[^\\s>]+)");
		private static String ceoClean(String html) {
			if (html == null) return "";
			String s = CEO_BAD_PAIR.matcher(html).replaceAll("");
			s = CEO_BAD_TAG.matcher(s).replaceAll("");
			s = CEO_ON_ATTR.matcher(s).replaceAll("");
			s = CEO_JS_URL.matcher(s).replaceAll("$1=\"#\"");
			return s.trim();
		}
		private Map<String,Object> ceoFail(Exception e) {
			String msg = e == null || e.getMessage() == null ? "처리하지 못했습니다" : e.getMessage();
			Map<String,Object> r = new HashMap<String,Object>();
			if (msg.indexOf("TBL_CEO_SCHED") >= 0) {   /* 표가 없다 — SQL 을 아직 실행하지 않았다 */
				r.put("noTable", "Y");
				r.put("error", "일정 표(TBL_CEO_SCHED)가 아직 없습니다 — docs/sql/20261119_ceo_sched.sql 을 운영 DB에서 한 번 실행해 주세요.");
			} else r.put("error", msg);
			return r;
		}
		/** 상태 셋 (2026-11-19 사용자 「완료, 일부완료, 일정취소로 구분」 → 곧바로 「완료 , 일정취소 만」) — DONE_YN 칸 그대로 : N 미완료 · Y 완료 · C 일정취소. 모르는 값은 미완료 */
		private static String ceoSt(Object v) { String x = leaveStr(v); return x.matches("[YC]") ? x : "N"; }
		/** 로그인·권한 검사 — 통과면 null, 아니면 돌려줄 오류 */
		private Map<String,Object> ceoGate(HttpSession session) {
			if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요.");
			if (!leaveAdmin(session)) return leaveFail("대표자 일정은 총괄관리자만 볼 수 있습니다.");
			return null;
		}

		@RequestMapping(value="/mangr/ceoSched.do")
		public String ceoSched(HttpSession session, Model model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			if (!leaveAdmin(session)) return "redirect:/main.do";   // ★총괄관리자만 (2026-11-20 사용자 「대표자 일정 화면도 총괄관리자 아니면 막아줘」) — 메뉴 숨김 + 직접 주소 차단(비용 등록·종합 실적과 같은 식). 자료 주소 일곱은 원래 ceoGate 로 막혀 있다
			model.addAttribute("ceoAdmin", "Y");
			return ".raw/main/mangr/ceoSched";
		}

		/** 목록 — frDt~toDt(yyyymmdd 또는 yyyy-mm-dd)와 겹치는 일정. doneYn(Y/N)을 주면 그 상태만. 내용은 싣지 않는다(hasContent 만) */
		@RequestMapping(value="/mangr/ceoSchedList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> ceoSchedList(@RequestParam("frDt") String frDt, @RequestParam("toDt") String toDt,
		                                       @RequestParam(value="doneYn", required=false) String doneYn, HttpSession session) {
			try {
				Map<String,Object> gate = ceoGate(session); if (gate != null) return gate;
				String a = leaveYmd(frDt), b = leaveYmd(toDt);
				if (a.isEmpty() || b.isEmpty()) return leaveFail("기간이 올바르지 않습니다.");
				String dy = leaveStr(doneYn); if (!dy.matches("[YNC]")) dy = "";
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", a); q.put("toDt", b); q.put("doneYn", dy);
				Map<String,Object> res = new HashMap<String,Object>(); res.put("data", svc.selectCeoSchedList(q));
				return res;
			} catch (Exception e) { log.error(" ceoSchedList ERROR : " + e.getMessage()); return ceoFail(e); }
		}

		/** 한 건(내용 포함) */
		@RequestMapping(value="/mangr/ceoSchedGet.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> ceoSchedGet(@RequestParam("schedSeq") long schedSeq, HttpSession session) {
			try {
				Map<String,Object> gate = ceoGate(session); if (gate != null) return gate;
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("schedSeq", Long.valueOf(schedSeq));
				Map<String,Object> one = svc.selectCeoSched(q);
				if (one == null) return leaveFail("일정을 찾지 못했습니다 — 지워졌을 수 있습니다.");
				Map<String,Object> res = new HashMap<String,Object>(); res.put("data", one);
				return res;
			} catch (Exception e) { log.error(" ceoSchedGet ERROR : " + e.getMessage()); return ceoFail(e); }
		}

		/** 저장(신규·수정) — JSON {schedSeq, fromDt, toDt, schedTm, title, place, content, doneYn} */
		@RequestMapping(value="/mangr/ceoSchedSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> ceoSchedSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				Map<String,Object> gate = ceoGate(session); if (gate != null) return gate;
				long seq = 0; try { seq = Long.parseLong(leaveStr(p.get("schedSeq"))); } catch (Exception e) { seq = 0; }
				String fromDt = leaveYmd(p.get("fromDt")), toDt = leaveYmd(p.get("toDt"));
				if (fromDt.isEmpty()) return leaveFail("일자를 넣으세요.");
				if (toDt.isEmpty()) toDt = fromDt;
				if (toDt.compareTo(fromDt) < 0) return leaveFail("끝나는 날이 시작하는 날보다 앞섭니다.");
				String tm = leaveStr(p.get("schedTm")); if (!tm.matches("([01][0-9]|2[0-3]):[0-5][0-9]")) tm = "";
				String title = leaveStr(p.get("title"));
				if (title.isEmpty()) return leaveFail("제목을 넣으세요.");
				if (title.length() > 200) title = title.substring(0, 200);
				String place = leaveStr(p.get("place")); if (place.length() > 100) place = place.substring(0, 100);
				String content = ceoClean(p.get("content") == null ? "" : String.valueOf(p.get("content")));
				if (content.length() > 200000) return leaveFail("내용이 너무 깁니다(20만 자까지) — 줄여서 저장해 주세요.");
				String done = ceoSt(p.get("doneYn"));
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("schedSeq", Long.valueOf(seq));
				q.put("fromDt", fromDt); q.put("toDt", toDt); q.put("schedTm", tm.isEmpty() ? null : tm);
				q.put("title", title); q.put("place", place.isEmpty() ? null : place); q.put("content", content.isEmpty() ? null : content); q.put("doneYn", done);
				q.put("regUser", leaveStr(session.getAttribute("s_user_nm")).isEmpty() ? leaveStr(session.getAttribute("s_user_id")) : leaveStr(session.getAttribute("s_user_nm")));
				q.put("regIp", request.getRemoteAddr());
				int n = seq > 0 ? svc.updateCeoSched(q) : svc.insertCeoSched(q);
				if (seq > 0 && n == 0) return leaveFail("일정을 찾지 못했습니다 — 지워졌을 수 있습니다.");
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(n)); res.put("schedSeq", q.get("schedSeq"));
				return res;
			} catch (Exception e) { log.error(" ceoSchedSave ERROR : " + e.getMessage()); return ceoFail(e); }
		}

		/** 상태만 바꾸기 — 목록의 상태 칸 (doneYn = N·Y·C) */
		@RequestMapping(value="/mangr/ceoSchedDone.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> ceoSchedDone(@RequestParam("schedSeq") long schedSeq, @RequestParam("doneYn") String doneYn,
		                                       HttpServletRequest request, HttpSession session) {
			try {
				Map<String,Object> gate = ceoGate(session); if (gate != null) return gate;
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("schedSeq", Long.valueOf(schedSeq)); q.put("doneYn", ceoSt(doneYn));
				q.put("regUser", leaveStr(session.getAttribute("s_user_nm")).isEmpty() ? leaveStr(session.getAttribute("s_user_id")) : leaveStr(session.getAttribute("s_user_nm")));
				q.put("regIp", request.getRemoteAddr());
				int n = svc.updateCeoSchedDone(q);
				if (n == 0) return leaveFail("일정을 찾지 못했습니다 — 지워졌을 수 있습니다.");
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(n));
				return res;
			} catch (Exception e) { log.error(" ceoSchedDone ERROR : " + e.getMessage()); return ceoFail(e); }
		}

		/** 지우기 (ACTION_YN 'N') — 완료(Y)인 일정은 거절한다 : 일정취소로 바꾼 뒤에 */
		@RequestMapping(value="/mangr/ceoSchedDel.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> ceoSchedDel(@RequestParam("schedSeq") long schedSeq, HttpServletRequest request, HttpSession session) {
			try {
				Map<String,Object> gate = ceoGate(session); if (gate != null) return gate;
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("schedSeq", Long.valueOf(schedSeq));
				q.put("regUser", leaveStr(session.getAttribute("s_user_nm")).isEmpty() ? leaveStr(session.getAttribute("s_user_id")) : leaveStr(session.getAttribute("s_user_nm")));
				q.put("regIp", request.getRemoteAddr());
				/* ★완료한 일정은 바로 지우지 않는다 (2026-11-19 사용자 「일정 삭제기능도 (완료는 일정취소하고)」) — 상태를 일정취소(또는 빈 칸)로 바꾼 뒤에 지운다.
				   끝낸 일의 기록이 실수로 사라지지 않게. 화면(ceoSched.jsp delGuard)도 같은 검사를 먼저 한다 */
				Map<String,Object> cur = svc.selectCeoSched(q);
				if (cur == null) return leaveFail("일정을 찾지 못했습니다 — 이미 지워졌을 수 있습니다.");
				if ("Y".equals(leaveStr(cur.get("doneYn")))) return leaveFail("완료한 일정은 바로 지울 수 없습니다 — 상태를 취소로 바꾼 뒤 지워 주세요.");
				int n = svc.deleteCeoSched(q);
				if (n == 0) return leaveFail("일정을 찾지 못했습니다 — 이미 지워졌을 수 있습니다.");
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(n));
				return res;
			} catch (Exception e) { log.error(" ceoSchedDel ERROR : " + e.getMessage()); return ceoFail(e); }
		}

		/** 지운 일정 목록 (2026-11-19 사용자 「삭제한 것 보고 복구 기능도」) — 최근 지운 것부터 300건, 내용 포함 */
		@RequestMapping(value="/mangr/ceoSchedDelList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> ceoSchedDelList(HttpSession session) {
			try {
				Map<String,Object> gate = ceoGate(session); if (gate != null) return gate;
				Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd"));
				Map<String,Object> res = new HashMap<String,Object>(); res.put("data", svc.selectCeoSchedDelList(q));
				return res;
			} catch (Exception e) { log.error(" ceoSchedDelList ERROR : " + e.getMessage()); return ceoFail(e); }
		}

		/** 복구 — 지운 일정을 되살린다(상태·내용은 지울 때 그대로) */
		@RequestMapping(value="/mangr/ceoSchedRestore.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> ceoSchedRestore(@RequestParam("schedSeq") long schedSeq, HttpServletRequest request, HttpSession session) {
			try {
				Map<String,Object> gate = ceoGate(session); if (gate != null) return gate;
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("schedSeq", Long.valueOf(schedSeq));
				q.put("regUser", leaveStr(session.getAttribute("s_user_nm")).isEmpty() ? leaveStr(session.getAttribute("s_user_id")) : leaveStr(session.getAttribute("s_user_nm")));
				q.put("regIp", request.getRemoteAddr());
				int n = svc.restoreCeoSched(q);
				if (n == 0) return leaveFail("복구할 일정을 찾지 못했습니다 — 이미 복구됐을 수 있습니다.");
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(n));
				return res;
			} catch (Exception e) { log.error(" ceoSchedRestore ERROR : " + e.getMessage()); return ceoFail(e); }
		}

		@RequestMapping(value="/mangr/leaveMng.do")
		public String leaveMng(HttpSession session, Model model) {
			if (session.getAttribute("s_comp_cd") == null) return ".login/base_login";
			model.addAttribute("leaveAdmin", leaveAdmin(session) ? "Y" : "N");
			model.addAttribute("leaveUserId", leaveStr(session.getAttribute("s_user_id")));
			model.addAttribute("leaveUserNm", leaveStr(session.getAttribute("s_user_nm")));
			return ".raw/main/mangr/leaveMng";
		}

		/** 직원 목록 + 로그인 사용자·권한 — 화면이 처음 한 번 부른다 */
		@RequestMapping(value="/mangr/leaveUsers.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> leaveUsers(HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요.");
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd"));
			res.put("data", svc.selectLeaveUsers(q));
			res.put("admin", leaveAdmin(session) ? "Y" : "N");
			res.put("userId", leaveStr(session.getAttribute("s_user_id")));
			res.put("userNm", leaveStr(session.getAttribute("s_user_nm")));
			res.put("gbs", leaveGbs(session));   /* 휴가 구분 목록 (2026-10-21) */
			return res;
		}

		/** 휴가 목록 — frDt~toDt(yyyymmdd 또는 yyyy-mm-dd) 와 겹치는 건. userId 는 선택 */
		@RequestMapping(value="/mangr/leaveList.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> leaveList(@RequestParam("frDt") String frDt, @RequestParam("toDt") String toDt,
		                                    @RequestParam(value="userId", required=false) String userId, HttpSession session) throws Exception {
			Map<String,Object> res = new HashMap<String,Object>();
			if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요.");
			String a = leaveYmd(frDt), b = leaveYmd(toDt);
			if (a.isEmpty() || b.isEmpty()) return leaveFail("기간이 올바르지 않습니다.");
			Map<String,Object> q = new HashMap<String,Object>();
			q.put("compCd", session.getAttribute("s_comp_cd")); q.put("frDt", a); q.put("toDt", b); q.put("userId", leaveStr(userId));
			res.put("data", svc.selectLeaveList(q));
			return res;
		}

		/** 저장(신규·수정) — JSON {leaveSeq, userId, userNm, leaveGb, fromDt, toDt, days, remark} */
		@RequestMapping(value="/mangr/leaveSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> leaveSave(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 저장해 주세요.");
				boolean admin = leaveAdmin(session);
				String me = leaveStr(session.getAttribute("s_user_id")), meNm = leaveStr(session.getAttribute("s_user_nm"));
				long seq = 0; try { seq = Long.parseLong(leaveStr(p.get("leaveSeq"))); } catch (Exception e) { seq = 0; }
				/* 등록·수정은 직원 본인 휴가만 — 총괄관리자는 등록·수정·삭제 없음, 보기 + 승인·반려만 (2026-10-21 「총괄관리자도 삭제·수정 못함 보기만」 「본인만 활성화 … 저장도」) */
				String userId = me;
				String userNm = meNm;
				if (userId.isEmpty()) return leaveFail("직원을 고르세요.");
				String gb = leaveStr(p.get("leaveGb"));
				Map<String,Object> gbDef = leaveGbOf(session, gb);
				if (gbDef == null) return leaveFail("쓰지 않는 구분입니다 — 총괄관리자의 [⚙ 휴가 구분] 설정을 확인하세요.");
				boolean half = Boolean.TRUE.equals(gbDef.get("half"));
				String fromDt = leaveYmd(p.get("fromDt")), toDt = leaveYmd(p.get("toDt"));
				if (fromDt.isEmpty()) return leaveFail("시작일을 넣으세요.");
				if (toDt.isEmpty() || half) toDt = fromDt;
				if (toDt.compareTo(fromDt) < 0) return leaveFail("종료일이 시작일보다 앞섭니다.");
				double days = 0; try { days = Double.parseDouble(leaveStr(p.get("days"))); } catch (Exception e) { days = 0; }
				if (half) days = 0.5;
				if (days <= 0) return leaveFail("일수를 넣으세요.");
				String remark = leaveStr(p.get("remark")); if (remark.length() > 200) remark = remark.substring(0, 200);
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("leaveSeq", Long.valueOf(seq));
				q.put("userId", userId); q.put("userNm", userNm); q.put("leaveGb", gb); q.put("fromDt", fromDt); q.put("toDt", toDt);
				q.put("days", java.math.BigDecimal.valueOf(days)); q.put("remark", remark);
				q.put("regUser", me); q.put("regIp", request.getRemoteAddr());
				if (svc.selectLeaveOverlap(q) > 0) return leaveFail("같은 직원의 휴가가 그 기간에 이미 있습니다 — 기간을 확인하세요.");
				/* 상태 : 직원은 「신청」, 총괄관리자 본인 것은 바로 「승인」 — 승인해 줄 사람이 없다 (2026-10-21 「총괄관리자 본인 휴가 승인 가능하게, 할 사람이 없는데」) */
				String status = admin ? "승인" : "신청";
				q.put("status", status); q.put("statUser", admin ? meNm : null); q.put("statDttm", admin ? new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date()) : null);
				int n;
				if (seq > 0) {
					{
						/* 제 것만 고친다 — 목록에서 본인 것인지 확인 (총괄관리자도, 2026-10-21) */
						Map<String,Object> chk = new HashMap<String,Object>(); chk.put("compCd", session.getAttribute("s_comp_cd")); chk.put("frDt", "00000000"); chk.put("toDt", "99991231"); chk.put("userId", me);
						Map<String,Object> cur = null; for (Map<String,Object> o : svc.selectLeaveList(chk)) if (String.valueOf(o.get("leaveSeq")).equals(String.valueOf(seq))) cur = o;
						if (cur == null) return leaveFail("다른 직원의 휴가는 고칠 수 없습니다.");
						/* 승인된 휴가는 본인도 못 고친다 (2026-10-21 「승인된 상태면 수정·삭제 못함」) — 총괄관리자가 「신청으로」 되돌린 뒤 */
						if ("승인".equals(leaveStr(cur.get("status")))) return leaveFail("승인된 휴가는 고칠 수 없습니다 — 총괄관리자가 「신청으로」 되돌린 뒤 고치세요.");
					}
					n = svc.updateLeave(q);
				} else n = svc.insertLeave(q);
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(n)); res.put("leaveSeq", q.get("leaveSeq")); res.put("status", status);
				return res;
			} catch (Exception e) { log.error(" leaveSave ERROR : " + e.getMessage()); return leaveFail(e.getMessage()); }
		}

		/** 여러 날짜 한 번에 (2026-10-21 사용자 「휴가 등록은 월별 및 연으로 등록도 가능하게」 — 메신저에 「10/23, 11/06, 11/13 …」 식으로 올리던 것)
		 *  JSON {userId, userNm, leaveGb, dates:["20261023", …], remark} — 날짜마다 한 건씩(반차 0.5, 그 밖 1일). 겹치는 날짜는 건너뛰고 알려 준다 */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/leaveSaveMulti.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> leaveSaveMulti(@RequestBody Map<String,Object> p, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 저장해 주세요.");
				boolean admin = leaveAdmin(session);
				String me = leaveStr(session.getAttribute("s_user_id")), meNm = leaveStr(session.getAttribute("s_user_nm"));
				String userId = me, userNm = meNm;   /* 여러 날짜 등록도 본인만 — 총괄관리자도 (2026-10-21) */
				if (userId.isEmpty()) return leaveFail("직원을 고르세요.");
				String gb = leaveStr(p.get("leaveGb"));
				Map<String,Object> gbDef = leaveGbOf(session, gb);
				if (gbDef == null) return leaveFail("쓰지 않는 구분입니다 — 총괄관리자의 [⚙ 휴가 구분] 설정을 확인하세요.");
				boolean half = Boolean.TRUE.equals(gbDef.get("half"));
				java.util.List<Object> raw = (java.util.List<Object>) p.get("dates");
				if (raw == null || raw.isEmpty()) return leaveFail("날짜를 하나 이상 고르세요.");
				java.util.TreeSet<String> dates = new java.util.TreeSet<String>();
				for (Object o : raw) { String d = leaveYmd(o); if (!d.isEmpty()) dates.add(d); }
				if (dates.isEmpty()) return leaveFail("날짜가 올바르지 않습니다.");
				if (dates.size() > 60) return leaveFail("한 번에 60일까지 넣을 수 있습니다.");
				String remark = leaveStr(p.get("remark")); if (remark.length() > 200) remark = remark.substring(0, 200);
				String status = admin ? "승인" : "신청", now = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date());
				int ok = 0; java.util.List<String> skipped = new java.util.ArrayList<String>();
				for (String d : dates) {
					Map<String,Object> q = new HashMap<String,Object>();
					q.put("compCd", session.getAttribute("s_comp_cd")); q.put("leaveSeq", Long.valueOf(0));
					q.put("userId", userId); q.put("userNm", userNm); q.put("leaveGb", gb); q.put("fromDt", d); q.put("toDt", d);
					q.put("days", java.math.BigDecimal.valueOf(half ? 0.5 : 1.0)); q.put("remark", remark);
					q.put("status", status); q.put("statUser", admin ? meNm : null); q.put("statDttm", admin ? now : null);   /* 총괄관리자 본인 것은 바로 승인 (2026-10-21) */
					q.put("regUser", me); q.put("regIp", request.getRemoteAddr());
					if (svc.selectLeaveOverlap(q) > 0) { skipped.add(d); continue; }
					ok += svc.insertLeave(q);
				}
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(ok)); res.put("skipped", skipped); res.put("status", status);
				return res;
			} catch (Exception e) { log.error(" leaveSaveMulti ERROR : " + e.getMessage()); return leaveFail(e.getMessage()); }
		}

		/** 승인 · 반려 · 신청으로 되돌림 — 관리자만 */
		@RequestMapping(value="/mangr/leaveStatus.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> leaveStatus(@RequestParam("leaveSeq") long leaveSeq, @RequestParam("status") String status,
		                                      HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요.");
				if (!leaveAdmin(session)) return leaveFail("승인·반려는 총괄관리자만 할 수 있습니다.");
				String st = leaveStr(status);
				if (!java.util.Arrays.asList("신청","승인","반려").contains(st)) return leaveFail("상태가 올바르지 않습니다.");
				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("leaveSeq", Long.valueOf(leaveSeq)); q.put("status", st);
				q.put("statUser", leaveStr(session.getAttribute("s_user_nm"))); q.put("regUser", leaveStr(session.getAttribute("s_user_id"))); q.put("regIp", request.getRemoteAddr());
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(svc.updateLeaveStatus(q)));
				return res;
			} catch (Exception e) { log.error(" leaveStatus ERROR : " + e.getMessage()); return leaveFail(e.getMessage()); }
		}

		@RequestMapping(value="/mangr/leaveDelete.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> leaveDelete(@RequestParam("leaveSeq") long leaveSeq, HttpServletRequest request, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요.");

				Map<String,Object> q = new HashMap<String,Object>();
				q.put("compCd", session.getAttribute("s_comp_cd")); q.put("leaveSeq", Long.valueOf(leaveSeq));
				q.put("ownerId", leaveStr(session.getAttribute("s_user_id")));   /* 삭제는 그 휴가의 본인만 — 총괄관리자도 남의 휴가는 못 지운다(반려로) (2026-10-21 「삭제는 해당 담당자만」) */
				q.put("regUser", leaveStr(session.getAttribute("s_user_id"))); q.put("regIp", request.getRemoteAddr());
				int n = svc.deleteLeave(q);
				if (n == 0) return leaveFail("지울 수 없습니다 — 이미 지워졌거나, 다른 직원의 휴가이거나, 승인된 휴가입니다(총괄관리자가 「신청으로」 되돌린 뒤 지우세요).");
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(n));
				return res;
			} catch (Exception e) { log.error(" leaveDelete ERROR : " + e.getMessage()); return leaveFail(e.getMessage()); }
		}

		/** 연간 현황 — 직원 × 구분 사용 일수 + 부여 일수(TBL_LEAVE_QUOTA) */
		@RequestMapping(value="/mangr/leaveSummary.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> leaveSummary(@RequestParam("year") String year, HttpSession session) throws Exception {
			if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요.");
			String y = leaveStr(year); if (!y.matches("[0-9]{4}")) return leaveFail("연도가 올바르지 않습니다.");
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd")); q.put("year", y);
			Map<String,Object> res = new HashMap<String,Object>();
			res.put("data", svc.selectLeaveSummary(q)); res.put("quota", svc.selectLeaveQuota(q));
			res.put("auto", leaveAutoCarry(session, y));   /* 전년 잔여 자동 이월 (2026-10-21) — 부여 줄의 carryDays 가 NULL 이면 화면이 이 값을 쓴다 */
			return res;
		}

		/** 전년 잔여 자동 이월 (2026-10-21 「그럼 2027년도는 자동 이월이죠」)
		 *  직원마다 자료가 있는 첫 해부터 year 직전 해까지 차례로 잔여 = 이월 + 부여 − 사용(연차 차감 구분, 반려 제외) 을 굴려서 year 의 이월을 낸다.
		 *  그 해 부여 줄의 CARRY_DAYS 가 숫자면 그 값(고정), NULL 이면 앞 해 잔여. 부여 줄이 없으면 부여 15. 앞 해 자료가 하나도 없는 직원은 뺀다(이월 없음) */
		private Map<String,Object> leaveAutoCarry(HttpSession session, String year) throws Exception {
			Map<String,Object> out = new HashMap<String,Object>();
			Map<String,Object> q = new HashMap<String,Object>(); q.put("compCd", session.getAttribute("s_comp_cd"));
			java.util.Set<String> annual = new java.util.HashSet<String>();
			for (Map<String,Object> g : leaveGbs(session)) if ("annual".equals(leaveStr(g.get("kind")))) annual.add(leaveStr(g.get("nm")));
			if (annual.isEmpty()) annual.add("연차");
			java.util.TreeSet<String> years = new java.util.TreeSet<String>(); java.util.Set<String> users = new java.util.HashSet<String>();
			Map<String,Map<String,Object>> qy = new HashMap<String,Map<String,Object>>();   /* "yr|user" → 부여 줄 */
			Map<String,Double> uy = new HashMap<String,Double>();                              /* "yr|user" → 연차 사용 */
			for (Map<String,Object> r : svc.selectLeaveQuotaAll(q)) { String yr = leaveStr(r.get("leaveYear")), u = leaveStr(r.get("userId")); years.add(yr); users.add(u); qy.put(yr + "|" + u, r); }
			for (Map<String,Object> r : svc.selectLeaveUsedYear(q)) { if (!annual.contains(leaveStr(r.get("leaveGb")))) continue;
				String yr = leaveStr(r.get("leaveYear")), u = leaveStr(r.get("userId")), k = yr + "|" + u; years.add(yr); users.add(u);
				uy.put(k, (uy.containsKey(k) ? uy.get(k) : 0d) + leaveNum(r.get("days"))); }
			/* ★사이 연도도 건너뛰지 않는다 (2026-11-19 사용자 「2027년 없어짐 — 년도별로 조회되게」) —
			     종전엔 «부여 줄이나 사용이 있는 연도»만 굴렸다. 2026 년만 자료가 있을 때 2028 년의 이월이 2026 잔여(3)로 나왔는데,
			     화면이 2027 년(이월 3 + 부여 15 = 잔여 18)을 보여 주게 되면서 「2027 잔여 18 ≠ 2028 이월 3」으로 어긋났다.
			     ⇒ 첫 자료 연도부터 year 직전 해까지 한 해씩 잇는다. 자료 없는 해 = 부여 15 · 사용 0(화면의 기본값과 같다). */
			java.util.List<String> span = new java.util.ArrayList<String>();
			if (!years.isEmpty() && year.matches("[0-9]{4}") && years.first().matches("[0-9]{4}")) {
				int y0 = Integer.parseInt(years.first()), y1 = Integer.parseInt(year) - 1; if (y1 - y0 > 60) y0 = y1 - 60;
				for (int yv = y0; yv <= y1; yv++) span.add(String.valueOf(yv));
			} else span.addAll(years);
			for (String u : users) { Double remain = null;
				for (String yr : span) { if (yr.compareTo(year) >= 0) break;
					Map<String,Object> qr = qy.get(yr + "|" + u); Double used = uy.get(yr + "|" + u);
					if (qr == null && used == null && remain == null) continue;
					double carry = (qr != null && qr.get("carryDays") != null) ? leaveNum(qr.get("carryDays")) : (remain == null ? 0d : remain.doubleValue());
					double ann = qr != null ? leaveNum(qr.get("annualDays")) : 15d;
					remain = Double.valueOf(carry + ann - (used == null ? 0d : used.doubleValue())); }
				if (remain != null) out.put(u, Double.valueOf(Math.round(remain.doubleValue() * 10d) / 10d)); }
			return out;
		}
		private static double leaveNum(Object v) { try { return v == null ? 0d : Double.parseDouble(String.valueOf(v)); } catch (Exception e) { return 0d; } }

		/** 부여 일수 저장 — 관리자만. JSON {year, items:[{userId, annualDays, monthlyDays, remark}]} */
		@SuppressWarnings("unchecked")
		@RequestMapping(value="/mangr/leaveQuotaSave.do", method = RequestMethod.POST)
		@ResponseBody
		public Map<String,Object> leaveQuotaSave(@RequestBody Map<String,Object> p, HttpSession session) {
			try {
				if (session.getAttribute("s_comp_cd") == null) return leaveFail("로그인이 끊겼습니다 — 다시 로그인한 뒤 저장해 주세요.");
				if (!leaveAdmin(session)) return leaveFail("부여 일수는 총괄관리자만 고칠 수 있습니다.");
				String y = leaveStr(p.get("year")); if (!y.matches("[0-9]{4}")) return leaveFail("연도가 올바르지 않습니다.");
				java.util.List<Map<String,Object>> items = (java.util.List<Map<String,Object>>) p.get("items");
				int n = 0;
				if (items != null) for (Map<String,Object> it : items) {
					String uid = leaveStr(it.get("userId")); if (uid.isEmpty()) continue;
					double a = 0, m = 0, cq = 0; try { a = Double.parseDouble(leaveStr(it.get("annualDays"))); } catch (Exception e) { a = 0; } try { m = Double.parseDouble(leaveStr(it.get("monthlyDays"))); } catch (Exception e) { m = 0; }
					String cs = leaveStr(it.get("carryDays")); boolean cAuto = cs.isEmpty();   /* 전년 이월 : 비우면 NULL = 자동(전년 잔여), 숫자면 고정 (2026-10-21) */
					if (!cAuto) try { cq = Double.parseDouble(cs); } catch (Exception e) { cq = 0; }
					Map<String,Object> q = new HashMap<String,Object>();
					q.put("compCd", session.getAttribute("s_comp_cd")); q.put("userId", uid); q.put("year", y);
					q.put("annualDays", java.math.BigDecimal.valueOf(a)); q.put("monthlyDays", java.math.BigDecimal.valueOf(m)); q.put("carryDays", cAuto ? null : java.math.BigDecimal.valueOf(cq)); q.put("remark", leaveStr(it.get("remark")));
					q.put("regUser", leaveStr(session.getAttribute("s_user_id")));
					n += svc.mergeLeaveQuota(q);
					/* 입사일 — 직원 정보에 (연도와 무관). 8자리가 아니면 비운다 */
					String jd = leaveYmd(it.get("joinDt"));
					Map<String,Object> uj = new HashMap<String,Object>(); uj.put("compCd", session.getAttribute("s_comp_cd")); uj.put("userId", uid); uj.put("joinDt", jd.isEmpty() ? null : jd);
					svc.updateLeaveJoinDt(uj);
				}
				Map<String,Object> res = new HashMap<String,Object>(); res.put("rows", Integer.valueOf(n));
				return res;
			} catch (Exception e) { log.error(" leaveQuotaSave ERROR : " + e.getMessage()); return leaveFail(e.getMessage()); }
		}

}
