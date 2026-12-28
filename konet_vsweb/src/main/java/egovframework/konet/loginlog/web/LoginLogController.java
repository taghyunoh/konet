package egovframework.konet.loginlog.web;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;
import javax.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.konet.loginlog.service.LoginLogService;

/** 로그인 이력 화면 (2026-12-28) — 회사/사용자 관리와 같은 권한(관리자 회사 + 총괄관리자). 내 회사 것만 보인다. 웹에만 있다 */
@Controller
public class LoginLogController {

	private static final Logger LOG = LoggerFactory.getLogger(LoginLogController.class);
	private static final int MAX_ROWS = 5000;

	@Resource(name = "LoginLogService")
	private LoginLogService svc;

	private static String s(HttpSession ss, String k) { Object v = ss.getAttribute(k); return v == null ? "" : String.valueOf(v).trim(); }
	private static boolean allowed(HttpSession ss) { return !s(ss, "s_comp_cd").isEmpty() && "Y".equals(s(ss, "s_admin_yn")) && "1".equals(s(ss, "s_main_gu")); }

	@RequestMapping(value = "/mangr/loginLog.do")
	public String page(HttpSession session) {
		if (!allowed(session)) return "redirect:/main.do";
		return ".raw/main/mangr/loginLog";
	}

	@RequestMapping(value = "/mangr/loginLogList.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> list(@RequestParam(value = "frDt", defaultValue = "") String frDt,
	                                @RequestParam(value = "toDt", defaultValue = "") String toDt, HttpSession session) {
		Map<String, Object> r = new HashMap<String, Object>();
		r.put("ok", false);
		if (!allowed(session)) { r.put("msg", "총괄관리자만 볼 수 있습니다."); return r; }
		String f = frDt.replaceAll("[^0-9]", ""), t = toDt.replaceAll("[^0-9]", "");
		if (f.length() != 8 || t.length() != 8) { r.put("msg", "조회 기간을 넣어 주세요."); return r; }
		try {
			if (!svc.ready()) { r.put("msg", "로그인 이력 표(TBL_LOGIN_LOG)가 아직 없습니다. docs/sql/20261228_login_log.sql 을 실행해 주세요."); return r; }
			List<Map<String, Object>> rows = svc.list(s(session, "s_comp_cd"), f, t);
			boolean more = rows.size() > MAX_ROWS;
			r.put("rows", more ? rows.subList(0, MAX_ROWS) : rows);
			r.put("more", more);
			r.put("ok", true);
		} catch (Exception e) {
			LOG.error("[loginlog] 조회 실패 : " + e.getMessage(), e);
			r.put("msg", "로그인 이력을 읽지 못했습니다.");
		}
		return r;
	}
}
