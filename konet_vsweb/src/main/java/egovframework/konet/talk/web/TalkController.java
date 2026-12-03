package egovframework.konet.talk.web;

import java.io.OutputStream;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.konet.talk.service.TalkService;

/**
 * 카톡 업무 대장 (2026-12-03 사용자 「카톡으로 오가는 문의·주문·문제 내용을 효과적으로 관리」 → 시연 뒤 「본 화면으로 만들어줘요」)
 *
 *  화면 : /talk/board.do → mangr/talkBoard.jsp (셸 메뉴 「카톡 업무 ▸ 카톡 업무 대장」 — 견적서 묶음 바로 위, panel-talkBoard)
 *  자료 : 전부 POST + JSON 본문(@RequestBody) — HTMLTagFilter 는 폼 값만 바꾸므로 대화 글의 < > & 가 그대로 간다(화면은 esc 로 그린다).
 *  · 로그인은 web.xml LoginCheckFilter 가 먼저 막고, 여기서도 회사 코드를 다시 본다(모든 SQL 이 세션 회사코드로만).
 *  · 권한 : 회사 직원 누구나(직원 메신저와 같다).
 *  · 메뉴 배지(미처리 건수)는 /emp/badge.do 가 talkR · talkP 로 같이 준다(UserController.empBadge).
 *  · 건 사진 (2026-12-03 「사진 첨부 기능도 추가해주고」) : /talk/photoAdd.do(줄인 JPEG 한 장씩) · photoImg.do · photoDel.do — 표 = docs/sql/20261203_talk_photo.sql.
 *  · 건 문서 (2026-12-03 「PC 카톡 받은 파일 폴더 연결」) : /talk/fileAdd.do(600KB 조각씩) · fileGet.do · fileDel.do — 표 = docs/sql/20261203_talk_file.sql.
 *    폴더를 읽는 것은 화면(브라우저의 폴더 읽기 허용)이다 — 서버는 고른 파일만 받는다.
 *  · 카톡 공유 : 화면이 Kakao SDK 로 글 카드를 보낸다 — 열쇠·주소는 발주서와 같은 kakao.properties(kakao.js.key · share.base.url).
 *    카드의 [건 보기] = /talk/board.do?c=건번호 (로그인한 직원만 열린다 — 공개 화면이 아니다).
 */
@Controller
public class TalkController {

	private static final Logger LOG = LoggerFactory.getLogger(TalkController.class);
	private static final int MAX_DAYS = 366;   // 한 번에 보는 기간 상한

	@Resource(name = "TalkService")
	private TalkService svc;

	private static String s(HttpSession ss, String k) { Object v = ss == null ? null : ss.getAttribute(k); return v == null ? "" : String.valueOf(v).trim(); }
	private static String comp(HttpSession ss) { return s(ss, "s_comp_cd"); }
	private static String user(HttpSession ss) { return s(ss, "s_user_id"); }
	private static Map<String, Object> fail(String msg) { Map<String, Object> r = new HashMap<String, Object>(); r.put("ok", false); r.put("msg", msg); return r; }
	private static Map<String, Object> needLogin(HttpServletResponse res) { res.setStatus(401); Map<String, Object> r = fail("로그인이 끊겼습니다 — 다시 로그인한 뒤 해 주세요."); r.put("login", true); return r; }
	private static Map<String, Object> err(String what, Exception e) {
		LOG.error("talk " + what + " : " + e.getMessage(), e);
		if (TalkService.isMissingFileTable(e)) return fail("문서 표가 아직 없습니다 — docs/sql/20261203_talk_file.sql 을 먼저 실행해 주세요.");
		if (TalkService.isMissingPhotoTable(e)) return fail("사진 표가 아직 없습니다 — docs/sql/20261203_talk_photo.sql 을 먼저 실행해 주세요.");
		if (TalkService.isMissingTable(e)) return fail("카톡 업무 대장 표가 아직 없습니다 — docs/sql/20261203_talk.sql 을 먼저 실행해 주세요.");
		return fail("처리 중 오류 : " + e.getMessage());
	}
	private static int days(String fr, String to) {
		try {
			java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyyMMdd");
			return (int) ((f.parse(to).getTime() - f.parse(fr).getTime()) / 86400000L) + 1;
		} catch (Exception e) { return -1; }
	}

	/* kakao.properties 를 UTF-8 로 읽는다 — UserController.poProp · poShareBase 와 같은 규칙(그쪽이 private 이라 같은 내용을 둔다). 시스템 속성이 먼저 */
	private static String prop(String key) {
		try { String v = System.getProperty(key); if (v != null && !v.trim().isEmpty()) return v.trim(); } catch (Exception e) { /* 다음으로 */ }
		try (java.io.InputStream in = TalkController.class.getClassLoader().getResourceAsStream("kakao.properties")) {
			if (in == null) return "";
			java.util.Properties p = new java.util.Properties();
			p.load(new java.io.InputStreamReader(in, java.nio.charset.StandardCharsets.UTF_8));
			String v = p.getProperty(key);
			return v == null ? "" : v.trim();
		} catch (Exception e) { return ""; }
	}
	private static String shareBase(HttpServletRequest request) {
		String b = prop("share.base.url");
		if (b.length() > 0) return b.replaceAll("/+$", "");
		int port = request.getServerPort();
		boolean std = ("http".equals(request.getScheme()) && port == 80) || ("https".equals(request.getScheme()) && port == 443);
		return request.getScheme() + "://" + request.getServerName() + (std ? "" : ":" + port) + request.getContextPath();
	}
	/* 화면이 보낸 그림(data:image/jpeg;base64,…) → 바이트. JPEG 머리(FF D8 FF)가 아니면 null — 사진함(PhotoController.jpeg)과 같다 */
	private static byte[] jpeg(Object v) {
		if (v == null) return null;
		String t = String.valueOf(v);
		int c = t.indexOf(','); if (t.startsWith("data:") && c > 0) t = t.substring(c + 1);
		try {
			byte[] b = Base64.getDecoder().decode(t.replaceAll("\\s", ""));
			if (b.length < 4 || (b[0] & 0xFF) != 0xFF || (b[1] & 0xFF) != 0xD8 || (b[2] & 0xFF) != 0xFF) return null;
			return b;
		} catch (Exception e) { return null; }
	}
	/* 화면이 보낸 문서 조각(base64 — 앞에 data:…, 가 붙어 있어도 된다) → 바이트. 못 읽으면 null */
	private static byte[] bytes(Object v) {
		if (v == null) return null;
		String t = String.valueOf(v);
		int c = t.indexOf(','); if (t.startsWith("data:") && c > 0) t = t.substring(c + 1);
		try { return Base64.getDecoder().decode(t.replaceAll("\\s", "")); } catch (Exception e) { return null; }
	}
	private static int px(Object o) { long v = TalkService.lng(o); return v < 0 || v > 100000 ? 0 : (int) v; }

	/* ── 화면 ── */
	@RequestMapping(value = "/talk/board.do")
	public String board(HttpServletRequest request, HttpSession session, Model model) {
		if (comp(session).isEmpty()) return ".login/base_login";
		model.addAttribute("kakaoJsKey", prop("kakao.js.key"));   // 카톡 공유 — 발주서(UserController.poReg)와 같은 열쇠
		model.addAttribute("shareBase", shareBase(request));
		return ".raw/main/mangr/talkBoard";
	}

	/* ── 첫 재료 : 거래처 · 올려 둔 대화방 ── */
	@RequestMapping(value = "/talk/init.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> init(HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { Map<String, Object> r = svc.init(comp(session)); r.put("me", s(session, "s_user_nm")); return r; }
		catch (Exception e) { return err("init", e); }
	}

	/* ── 메시지 넣기 ── body = { roomNm, msgs:[{dt,tm,who,txt,n}] } (250줄씩) */
	@RequestMapping(value = "/talk/import.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> importMsgs(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.importMsgs(comp(session), user(session), body); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("import", e); }
	}

	/* ── 방금 넣은 것 취소 (2026-12-03 「붙여넣기 하는 것 취소 기능도」) ── body = { roomNm, fromSeq, toSeq } — 내가 그 방에 넣은 것만 */
	@RequestMapping(value = "/talk/importUndo.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> importUndo(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.importUndo(comp(session), user(session), body); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("importUndo", e); }
	}

	/* ── 고른 메시지 지우기 ── body = { seqs:[] } */
	@RequestMapping(value = "/talk/msgDel.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> msgDel(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.msgDel(comp(session), body); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("msgDel", e); }
	}

	/* ── 메시지 + 건 목록 ── body = { frDt, toDt, room, kw } */
	@RequestMapping(value = "/talk/list.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> list(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try {
			String fr = TalkService.d8(body.get("frDt")), to = TalkService.d8(body.get("toDt"));
			if (fr.isEmpty() || to.isEmpty()) return fail("기간을 넣어 주세요.");
			int d = days(fr, to);
			if (d < 1) return fail("시작일이 종료일보다 뒤입니다.");
			if (d > MAX_DAYS) return fail("기간은 1년까지 볼 수 있습니다.");
			return svc.list(comp(session), body);
		} catch (Exception e) { return err("list", e); }
	}

	/* ── 한 건 ── body = { caseSeq } */
	@RequestMapping(value = "/talk/caseGet.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> caseGet(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.caseGet(comp(session), TalkService.lng(body.get("caseSeq"))); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("caseGet", e); }
	}

	/* ── 건 만들기 ── body = { gb, seqs:[], title, custCd, custNm } */
	@RequestMapping(value = "/talk/caseMake.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> caseMake(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.caseMake(comp(session), user(session), body); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("caseMake", e); }
	}

	/* ── 건 고치기(상태 포함) ── body = { caseSeq, gb, title, custCd, custNm, mgrNm, docNo, memo, status } */
	@RequestMapping(value = "/talk/caseSave.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> caseSave(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.caseSave(comp(session), user(session), body); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("caseSave", e); }
	}

	/* ── 메시지 붙이기 · 떼기 ── body = { caseSeq(0 = 떼기), seqs:[] } */
	@RequestMapping(value = "/talk/link.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> link(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.link(comp(session), body); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("link", e); }
	}

	/* ── 건 지우기 ── body = { caseSeq } */
	@RequestMapping(value = "/talk/caseDel.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> caseDel(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.caseDel(comp(session), user(session), TalkService.lng(body.get("caseSeq"))); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("caseDel", e); }
	}

	/* ── 건에 사진 붙이기 (2026-12-03) ── body = { caseSeq, fileNm, w, h, img(data URL · JPEG), thumb } — 한 장씩 */
	@RequestMapping(value = "/talk/photoAdd.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> photoAdd(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try {
			return svc.photoAdd(comp(session), user(session), TalkService.lng(body.get("caseSeq")), TalkService.str(body.get("fileNm")),
			                    px(body.get("w")), px(body.get("h")), jpeg(body.get("img")), jpeg(body.get("thumb")));
		}
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("photoAdd", e); }
	}

	/* ── 사진 지우기 ── body = { photoSeq } */
	@RequestMapping(value = "/talk/photoDel.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> photoDel(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.photoDel(comp(session), TalkService.lng(body.get("photoSeq"))); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("photoDel", e); }
	}

	/* ── 그림 내려주기 ── ?seq=사진번호 [&thumb=1 작은 그림] [&dl=1 내려받기]. 세션 회사의 사진만 */
	@RequestMapping(value = "/talk/photoImg.do")
	public void photoImg(@RequestParam("seq") long seq, @RequestParam(value = "thumb", required = false) String thumb,
	                     @RequestParam(value = "dl", required = false) String dl, HttpSession session, HttpServletResponse res) throws Exception {
		if (comp(session).isEmpty()) { res.setStatus(401); return; }
		boolean th = "1".equals(thumb);
		byte[] b;
		try { b = svc.photoImg(comp(session), seq, th); }
		catch (Exception e) { LOG.error("talk photoImg : " + e.getMessage(), e); res.setStatus(404); return; }
		if (b == null) { res.setStatus(404); return; }
		res.setContentType("image/jpeg");
		res.setContentLength(b.length);
		res.setHeader("Cache-Control", "private, max-age=604800");   // 같은 번호의 그림은 안 바뀐다
		if ("1".equals(dl) && !th) res.setHeader("Content-Disposition", "attachment; filename=\"talk_photo_" + seq + ".jpg\"");
		OutputStream os = res.getOutputStream(); os.write(b); os.flush();
	}
	/* ── 건에 문서 붙이기 (2026-12-03 「PC 카톡 받은 파일 폴더 연결」) ── body = { caseSeq, fileSeq(첫 조각 0), fileNm, size, fileDt, data(base64 조각), last }
	      문서는 줄일 수 없어 화면이 600KB 조각으로 나눠 차례로 보낸다(운영 nginx 본문 1MB 한도). 표 = docs/sql/20261203_talk_file.sql */
	@RequestMapping(value = "/talk/fileAdd.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> fileAdd(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try {
			return svc.fileAdd(comp(session), user(session), TalkService.lng(body.get("caseSeq")), TalkService.lng(body.get("fileSeq")), TalkService.str(body.get("fileNm")),
			                   TalkService.lng(body.get("size")), TalkService.str(body.get("fileDt")), bytes(body.get("data")), Boolean.TRUE.equals(body.get("last")));
		}
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("fileAdd", e); }
	}

	/* ── 문서 지우기 ── body = { fileSeq } */
	@RequestMapping(value = "/talk/fileDel.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> fileDel(@RequestBody Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		if (comp(session).isEmpty()) return needLogin(res);
		try { return svc.fileDel(comp(session), TalkService.lng(body.get("fileSeq"))); }
		catch (IllegalArgumentException e) { return fail(e.getMessage()); }
		catch (Exception e) { return err("fileDel", e); }
	}

	/* ── 문서 내려주기 ── ?seq=문서번호 [&view=1 pdf 를 새 창에서 보기]. 세션 회사의 문서만.
	      pdf 보기 말고는 늘 «내려받기»(attachment) + nosniff — 올린 파일이 이 사이트의 화면으로 열리지 않게 한다 */
	@RequestMapping(value = "/talk/fileGet.do")
	public void fileGet(@RequestParam("seq") long seq, @RequestParam(value = "view", required = false) String view,
	                    HttpSession session, HttpServletResponse res) throws Exception {
		if (comp(session).isEmpty()) { res.setStatus(401); return; }
		Map<String, Object> m;
		try { m = svc.fileGet(comp(session), seq); }
		catch (Exception e) { LOG.error("talk fileGet : " + e.getMessage(), e); res.setStatus(404); return; }
		if (m == null) { res.setStatus(404); return; }
		byte[] b = (byte[]) m.get("data");
		String ext = TalkService.str(m.get("ext")).replaceAll("[^a-z0-9]", ""), nm = TalkService.str(m.get("fileNm"));
		boolean pdf = "pdf".equals(ext) && "1".equals(view);
		res.setContentType(pdf ? "application/pdf" : "application/octet-stream");
		res.setContentLength(b.length);
		res.setHeader("X-Content-Type-Options", "nosniff");
		res.setHeader("Cache-Control", "private, max-age=604800");   // 같은 번호의 문서는 안 바뀐다
		res.setHeader("Content-Disposition", (pdf ? "inline" : "attachment") + "; filename=\"talk_file_" + seq + (ext.isEmpty() ? "" : "." + ext) + "\"; filename*=UTF-8''"
		              + java.net.URLEncoder.encode(nm, "UTF-8").replace("+", "%20"));
		OutputStream os = res.getOutputStream(); os.write(b); os.flush();
	}
}
