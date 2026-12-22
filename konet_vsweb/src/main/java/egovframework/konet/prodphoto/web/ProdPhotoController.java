package egovframework.konet.prodphoto.web;

import java.io.OutputStream;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.konet.prodphoto.service.ProdPhotoService;

/**
 * 상품코드 사진 (2026-12-22 사용자 「상품코드에 상품사진을」 → 「코드당 최대 2장」 → 「이대로 만들어줘」)
 *
 *  · 화면 = 상품코드등록(prodcd.jsp) + asset/js/prod-photo.js — 수정 창의 「상품 사진」 두 칸 · 목록 상품명 앞의 작은 그림.
 *  · /prod/photoList.do  POST  회사의 사진 정보 전부(그림 제외) — 화면이 한 번 읽어 상품코드별로 들고 있는다.
 *    /prod/photoSave.do  POST  {prodCd, sortNo(1|2), fileNm, w, h, img(dataURL·base64 JPEG), thumb} — 그 자리에 넣거나 바꾼다.
 *    /prod/photoDel.do   POST  {prodCd, sortNo} — 대표를 지우면 추가가 대표로 올라온다.
 *    /prod/photoImg.do   GET   ?seq=&thumb=1&v= — img 태그가 부른다(v = 바뀐 시각 · 브라우저 캐시를 가르는 값일 뿐 서버는 안 본다).
 *  · ★표(docs/sql/20261222_prod_photo.sql)가 아직 없으면 noTable 로 답한다 — 상품코드 화면의 나머지는 그대로 돈다.
 *  · 권한 : 상품코드 화면을 쓰는 같은 회사 직원이면 넣고 지운다(상품 수정과 같은 수준). 회사 코드는 세션에서만 읽는다.
 *  · 요청 본문은 JSON(@RequestBody) — 한 장씩 보낸다(운영 nginx 본문 한도 1MB).
 */
@Controller
public class ProdPhotoController {

	private static final Logger LOG = LoggerFactory.getLogger(ProdPhotoController.class);
	private static final String TBL = "TBL_PROD_PHOTO";

	@Resource(name = "ProdPhotoService")
	private ProdPhotoService svc;

	private static String s(HttpSession ss, String k) { Object v = ss == null ? null : ss.getAttribute(k); return v == null ? "" : String.valueOf(v).trim(); }
	private static String comp(HttpSession ss) { return s(ss, "s_comp_cd"); }
	private static String user(HttpSession ss) { String u = s(ss, "s_user_id"); return u.isEmpty() ? s(ss, "q_user_id") : u; }
	private static Map<String, Object> fail(String msg) { Map<String, Object> r = new HashMap<String, Object>(); r.put("ok", false); r.put("msg", msg); return r; }
	private static Map<String, Object> needLogin(HttpServletResponse res) { res.setStatus(401); Map<String, Object> r = fail("로그인이 필요합니다."); r.put("login", true); return r; }
	private static int inte(Object v) { try { return (int) Math.round(Double.parseDouble(String.valueOf(v).trim())); } catch (Exception e) { return 0; } }
	private static String str(Object v, int max) { String t = v == null ? "" : String.valueOf(v).trim(); return t.length() > max ? t.substring(0, max) : t; }

	/** 표가 아직 없어서 난 오류인지 (DDL 을 실행하기 전) */
	private static boolean noTable(Exception e) {
		for (Throwable t = e; t != null; t = t.getCause()) {
			String m = t.getMessage();
			if (m != null && m.contains(TBL)) return true;
		}
		return false;
	}
	private static Map<String, Object> err(Exception e, String what) {
		if (noTable(e)) { Map<String, Object> r = fail("사진 표가 아직 없습니다 — docs/sql/20261222_prod_photo.sql 을 먼저 실행해 주세요."); r.put("noTable", true); return r; }
		LOG.error("[prodPhoto] " + what + " 실패 : " + e.getMessage());
		return fail(what + "하지 못했습니다 : " + e.getMessage());
	}

	/** dataURL 이든 순수 base64 든 JPEG 바이트로. 모양이 JPEG 가 아니면 null */
	private static byte[] jpeg(Object v) {
		if (v == null) return null;
		String t = String.valueOf(v);
		int c = t.indexOf(','); if (t.startsWith("data:") && c > 0) t = t.substring(c + 1);
		try {
			byte[] b = Base64.getDecoder().decode(t.replaceAll("\\s", ""));
			if (b.length < 4 || (b[0] & 0xFF) != 0xFF || (b[1] & 0xFF) != 0xD8 || (b[2] & 0xFF) != 0xFF) return null;   // JPEG 머리(FF D8 FF)
			return b;
		} catch (Exception e) { return null; }
	}

	/* ── 사진 정보 전부(그림 제외) ── */
	@RequestMapping(value = "/prod/photoList.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> list(HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		try {
			Map<String, Object> r = new HashMap<String, Object>();
			r.put("ok", true); r.put("data", svc.list(cc, null));
			return r;
		} catch (Exception e) {
			Map<String, Object> r = err(e, "사진 목록을 읽");
			r.put("data", new ArrayList<Object>());
			return r;
		}
	}

	/* ── 한 장 넣기·바꾸기 ── {prodCd, sortNo, fileNm, w, h, img, thumb} */
	@RequestMapping(value = "/prod/photoSave.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> save(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		if (body == null) return fail("보낸 내용이 없습니다.");
		String cd = str(body.get("prodCd"), 40);
		int no = inte(body.get("sortNo"));
		if (cd.isEmpty()) return fail("상품코드가 없습니다.");
		if (no != 1 && no != 2) return fail("사진은 상품코드마다 2장까지입니다.");
		byte[] img = jpeg(body.get("img"));
		if (img == null) return fail("사진 형식이 올바르지 않습니다(JPEG).");
		if (img.length > ProdPhotoService.MAX_IMG_BYTES) return fail("사진이 너무 큽니다(" + (img.length / 1024) + "KB).");
		byte[] th = jpeg(body.get("thumb"));
		if (th != null && th.length > ProdPhotoService.MAX_THUMB_BYTES) th = null;
		try {
			if (!svc.prodExists(cc, cd)) return fail("없는 상품코드입니다 : " + cd);
			Map<String, Object> p = new HashMap<String, Object>();
			p.put("compCd", cc); p.put("prodCd", cd); p.put("sortNo", no);
			p.put("fileNm", str(body.get("fileNm"), 200));
			p.put("imgW", inte(body.get("w"))); p.put("imgH", inte(body.get("h"))); p.put("imgBytes", img.length);
			p.put("img", img); p.put("thumb", th); p.put("regUser", user(session));
			svc.save(p);
			return now(cc, cd);
		} catch (Exception e) { return err(e, "사진을 저장"); }
	}

	/* ── 한 장 지우기 ── {prodCd, sortNo} */
	@RequestMapping(value = "/prod/photoDel.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> del(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		if (body == null) return fail("보낸 내용이 없습니다.");
		String cd = str(body.get("prodCd"), 40);
		int no = inte(body.get("sortNo"));
		if (cd.isEmpty() || (no != 1 && no != 2)) return fail("지울 사진을 고르세요.");
		try {
			svc.del(cc, cd, no);
			return now(cc, cd);
		} catch (Exception e) { return err(e, "사진을 삭제"); }
	}

	/** 저장·삭제 뒤 그 상품의 지금 사진 정보 — 화면이 이것으로 제 자료를 갈아 끼운다 */
	private Map<String, Object> now(String cc, String cd) {
		List<Map<String, Object>> l = svc.list(cc, cd);
		Map<String, Object> r = new HashMap<String, Object>();
		r.put("ok", true); r.put("prodCd", cd); r.put("photos", l == null ? new ArrayList<Object>() : l);
		return r;
	}

	/* ── 그림 (GET — img 태그가 부른다) ?seq=&thumb=1 ── */
	@RequestMapping(value = "/prod/photoImg.do")
	public void img(@RequestParam("seq") long seq, @RequestParam(value = "thumb", required = false) String thumb,
	                HttpSession session, HttpServletResponse res) throws Exception {
		String cc = comp(session);
		if (cc.isEmpty()) { res.setStatus(401); return; }
		Map<String, Object> m;
		try { m = svc.img(cc, seq, "1".equals(thumb)); } catch (Exception e) { res.setStatus(404); return; }
		Object b = m == null ? null : (m.containsKey("img") ? m.get("img") : m.get("IMG"));
		if (!(b instanceof byte[])) { res.setStatus(404); return; }
		byte[] bytes = (byte[]) b;
		res.setContentType("image/jpeg");
		res.setContentLength(bytes.length);
		res.setHeader("Cache-Control", "private, max-age=604800");   // 사진을 바꾸면 화면이 주소의 v 값을 바꿔 부른다
		OutputStream os = res.getOutputStream(); os.write(bytes); os.flush();
	}
}
