package egovframework.konet.loginlog.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import egovframework.konet.loginlog.mapper.LoginLogMapper;

/**
 * 로그인 이력 (2026-12-28 사용자 「로그인 이력정보도 추가해줘」) — 로그인 성공 · 실패 · 로그아웃.
 *
 * · ★기록이 실패해도 로그인·로그아웃은 막지 않는다(표가 아직 없어도 된다).
 * · 비밀번호는 받지도 남기지도 않는다. 없는 아이디는 앞 3글자만 — 아이디 칸에 비밀번호를 잘못 치는 일이 있어서.
 * · ★konet_vsweb · konet_vsapp 두 앱에 같은 파일(같은 DB) — 한쪽을 고치면 다른 쪽도 복사. 웹/모바일은 부르는 쪽이 W·M 으로 알려 준다.
 */
@Service("LoginLogService")
public class LoginLogService {

	private static final Logger LOG = LoggerFactory.getLogger(LoginLogService.class);

	@Resource(name = "LoginLogMapper")
	private LoginLogMapper mapper;

	private static String cut(String v, int max) { String t = v == null ? "" : v.trim(); return t.length() > max ? t.substring(0, max) : t; }
	private static String ip(HttpServletRequest req) { String f = req.getHeader("X-Forwarded-For"); return cut((f != null && !f.trim().isEmpty()) ? f.split(",")[0] : req.getRemoteAddr(), 50); }

	/** 로그인 시도 — errorCode "00000" 이면 성공, 아니면 실패 사유로 남긴다 */
	public void login(HttpServletRequest req, String compCd, String userId, String errorCode, String errorMess, String appGb) {
		if (cut(compCd, 20).isEmpty() || cut(userId, 50).isEmpty()) return;   // 빈칸으로 누른 것은 시도로 치지 않는다
		boolean ok = "00000".equals(errorCode);
		String id = cut(userId, 50);
		if ("10000".equals(errorCode)) id = cut(id, 3) + "***";
		write(req, compCd, id, "I", ok ? "Y" : "N", errorCode, errorMess, appGb);
	}

	/** 로그아웃 — 세션을 지우기 «전에» 부른다. 이미 끊긴 세션이면 남길 것이 없다 */
	public void logout(HttpServletRequest req, String appGb) {
		HttpSession s = req.getSession(false);
		if (s == null || s.getAttribute("s_comp_cd") == null || s.getAttribute("s_user_id") == null) return;
		write(req, String.valueOf(s.getAttribute("s_comp_cd")), String.valueOf(s.getAttribute("s_user_id")), "O", "Y", "00000", "로그아웃", appGb);
	}

	private void write(HttpServletRequest req, String compCd, String userId, String logGb, String resultYn, String resultCd, String resultMsg, String appGb) {
		try {
			Map<String, Object> p = new HashMap<String, Object>();
			p.put("compCd", cut(compCd, 20)); p.put("userId", cut(userId, 50));
			p.put("logGb", logGb); p.put("appGb", appGb);
			p.put("resultYn", resultYn); p.put("resultCd", cut(resultCd, 10)); p.put("resultMsg", cut(resultMsg, 200));
			p.put("connIp", ip(req)); p.put("userAgent", cut(req.getHeader("User-Agent"), 300));
			mapper.insertLoginLog(p);
		} catch (Exception e) {
			LOG.warn("[loginlog] 기록 실패(로그인은 계속) : " + e.getMessage());
		}
	}

	public boolean ready() { return mapper.selectLoginLogReady() == 1; }

	public List<Map<String, Object>> list(String compCd, String frDt, String toDt) {
		Map<String, Object> p = new HashMap<String, Object>();
		p.put("compCd", compCd); p.put("frDt", frDt); p.put("toDt", toDt);
		return mapper.selectLoginLog(p);
	}
}
