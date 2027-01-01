package egovframework.konet.boxinfo.web;

import java.math.BigDecimal;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.fasterxml.jackson.databind.ObjectMapper;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.konet.boxinfo.service.BoxInfoService;

/**
 * 박스 기본 정보 (2027-01-01) — 견적서관리 ▸ 박스 기본 정보 (화면 mangr/boxInfo.jsp)
 *
 *  · /mangr/boxInfo.do      화면
 *  · /mangr/boxInfoList.do  목록(그림 빼고)            · /mangr/boxInfoImg.do?seq=  그림(JPEG)
 *  · /mangr/boxInfoSave.do  저장(+그림 img·지우기 imgDel) · /mangr/boxInfoDel.do     지우기(사용 안 함으로)
 *  · /mangr/boxFormHistList.do 만든 양식 이력 · boxFormHistOne.do 그때 내용 · boxFormHistExcel.do 다시 내려받기 · boxFormHistDel.do 지우기
 *  · /mangr/boxInfoKey.do   견적서 줄과 맞춘 것 기억    · /mangr/boxInfoExcel.do    거래처 양식(소모품 기본 정보) 엑셀
 *  · 요청 본문은 JSON(@RequestBody) — HTMLTagFilter 는 폼 값만 바꾸므로 제품명의 ( ) < > & 가 그대로 저장된다(화면은 esc 로 그린다).
 *  · 로그인은 web.xml 의 LoginCheckFilter 가 먼저 막고, 여기서도 회사 코드를 다시 본다. 모든 조회·저장에 회사 코드를 건다.
 */
@Controller
public class BoxInfoController {
	private static final Logger LOG = LoggerFactory.getLogger(BoxInfoController.class);
	private static final int MAX_LINES = 300;
	private static final ObjectMapper JSON = new ObjectMapper();

	@Resource(name = "BoxInfoService")
	private BoxInfoService svc;

	private static String s(HttpSession ss, String k) { Object v = ss == null ? null : ss.getAttribute(k); return v == null ? "" : String.valueOf(v).trim(); }
	private static String comp(HttpSession ss) { return s(ss, "s_comp_cd"); }
	private static String user(HttpSession ss) { String u = s(ss, "s_user_id"); return u.isEmpty() ? s(ss, "q_user_id") : u; }
	private static Map<String, Object> fail(String msg) { Map<String, Object> r = new HashMap<String, Object>(); r.put("ok", false); r.put("msg", msg); return r; }
	private static Map<String, Object> needLogin(HttpServletResponse res) { res.setStatus(401); Map<String, Object> r = fail("로그인이 필요합니다."); r.put("login", true); return r; }
	private static long lng(Object v) { try { return (long) Math.floor(Double.parseDouble(String.valueOf(v).trim())); } catch (Exception e) { return 0L; } }
	private static int inte(Object v) { return (int) lng(v); }
	private static String str(Object v, int max) { String t = v == null ? "" : String.valueOf(v).replace("\r\n", "\n").trim(); return t.length() > max ? t.substring(0, max) : t; }
	/** 숫자 칸 — 빈 값·글자는 null(비워 둔다) */
	private static BigDecimal dec(Object v) {
		if (v == null) return null;
		String t = String.valueOf(v).replaceAll("[,\\s]", "");
		if (t.isEmpty()) return null;
		try { return new BigDecimal(t); } catch (Exception e) { return null; }
	}
	/** dataURL 이든 순수 base64 든 JPEG 바이트로. 모양이 JPEG 가 아니면 null */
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

	@RequestMapping(value = "/mangr/boxInfo.do")
	public String page(HttpSession session) {
		if (comp(session).isEmpty()) return ".login/base_login";
		return ".raw/main/mangr/boxInfo";
	}

	@RequestMapping(value = "/mangr/boxInfoList.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> list(HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		Map<String, Object> r = new HashMap<String, Object>();
		try { r.put("ok", true); r.put("data", svc.list(cc)); return r; }
		catch (Exception e) {
			LOG.error("[boxinfo] list 실패 : " + e.getMessage());
			return fail("목록을 읽지 못했습니다. 표(TBL_BOX_INFO)를 만들었는지 확인하세요 — docs/sql/20270101_box_info.sql");
		}
	}

	@RequestMapping(value = "/mangr/boxInfoImg.do")
	public void img(@RequestParam("seq") long seq, HttpSession session, HttpServletResponse res) throws Exception {
		String cc = comp(session);
		if (cc.isEmpty()) { res.setStatus(401); return; }
		byte[] b = svc.img(cc, seq);
		if (b == null) { res.setStatus(404); return; }
		res.setContentType("image/jpeg");
		res.setContentLength(b.length);
		res.setHeader("Cache-Control", "private, max-age=86400");   // 그림을 바꾸면 화면이 주소 꼬리(t=)를 바꿔 다시 받는다
		res.getOutputStream().write(b);
	}

	@RequestMapping(value = "/mangr/boxInfoSave.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> save(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		if (body == null) return fail("보낸 내용이 없습니다.");
		String nm = str(body.get("prodNm"), 200);
		if (nm.isEmpty()) return fail("제품명을 입력하세요.");
		byte[] img = null;
		if (body.get("img") != null && !String.valueOf(body.get("img")).isEmpty()) {
			img = jpeg(body.get("img"));
			if (img == null) return fail("이미지 형식이 올바르지 않습니다(JPEG).");
			if (img.length > BoxInfoService.MAX_IMG_BYTES) return fail("이미지가 너무 큽니다(" + (img.length / 1024) + "KB).");
		}
		Map<String, Object> p = new HashMap<String, Object>();
		p.put("compCd", cc); p.put("user", user(session));
		p.put("boxSeq", lng(body.get("boxSeq")));
		p.put("prodCd", str(body.get("prodCd"), 30)); p.put("prodNm", nm); p.put("spec", str(body.get("spec"), 300));
		p.put("makerNm", str(body.get("makerNm"), 100)); p.put("packQty", dec(body.get("packQty"))); p.put("orderUnit", str(body.get("orderUnit"), 50));
		p.put("material", str(body.get("material"), 50)); p.put("weightKg", dec(body.get("weightKg")));
		p.put("volW", dec(body.get("volW"))); p.put("volD", dec(body.get("volD"))); p.put("volH", dec(body.get("volH")));
		p.put("centerTxt", str(body.get("centerTxt"), 200)); p.put("leadTxt", str(body.get("leadTxt"), 200)); p.put("shipTxt", str(body.get("shipTxt"), 50));
		p.put("quoteKey", str(body.get("quoteKey"), 600));
		try {
			long seq = svc.save(p);
			if (seq <= 0) return fail("저장하지 못했습니다(이미 지워진 자료일 수 있습니다).");
			if (img != null) svc.saveImg(cc, seq, img, inte(body.get("imgW")), inte(body.get("imgH")));
			else if (Boolean.TRUE.equals(body.get("imgDel")) || "true".equals(String.valueOf(body.get("imgDel")))) svc.saveImg(cc, seq, null, 0, 0);
			Map<String, Object> r = new HashMap<String, Object>();
			r.put("ok", true); r.put("boxSeq", seq); r.put("data", svc.one(cc, seq));
			return r;
		} catch (Exception e) {
			LOG.error("[boxinfo] save 실패 : " + e.getMessage());
			return fail("저장하지 못했습니다 : " + e.getMessage());
		}
	}

	@RequestMapping(value = "/mangr/boxInfoDel.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> del(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		long seq = body == null ? 0 : lng(body.get("boxSeq"));
		if (seq <= 0) return fail("지울 자료를 고르세요.");
		Map<String, Object> r = new HashMap<String, Object>();
		r.put("ok", svc.del(cc, seq, user(session)));
		return r;
	}

	/** 견적서 줄과 맞춘 것 기억 — {items:[{boxSeq, quoteKey}]} */
	@RequestMapping(value = "/mangr/boxInfoKey.do", method = RequestMethod.POST)
	@ResponseBody
	@SuppressWarnings("unchecked")
	public Map<String, Object> key(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		Object it = body == null ? null : body.get("items");
		int n = 0;
		if (it instanceof List) for (Object o : (List<Object>) it) {
			if (!(o instanceof Map) || n >= MAX_LINES) continue;
			Map<String, Object> m = (Map<String, Object>) o;
			long seq = lng(m.get("boxSeq")); String k = str(m.get("quoteKey"), 600);
			if (seq > 0 && !k.isEmpty()) { svc.saveKey(cc, seq, k); n++; }
		}
		Map<String, Object> r = new HashMap<String, Object>();
		r.put("ok", true); r.put("cnt", n);
		return r;
	}

	/** 거래처 양식 엑셀 — {title, fileNm, form(요청 양식 머리글 · 없으면 기본 양식), lines:[…]}. 돌려주는 것 = .xlsx (실패하면 400 + 글) */
	@RequestMapping(value = "/mangr/boxInfoExcel.do", method = RequestMethod.POST)
	@SuppressWarnings("unchecked")
	public void excel(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) throws Exception {
		String cc = comp(session);
		if (cc.isEmpty()) { res.setStatus(401); return; }
		List<Map<String, Object>> lines = new ArrayList<Map<String, Object>>();
		Object ls = body == null ? null : body.get("lines");
		if (ls instanceof List) for (Object o : (List<Object>) ls) if (o instanceof Map && lines.size() < MAX_LINES) lines.add((Map<String, Object>) o);
		if (lines.isEmpty()) { res.setStatus(400); res.setContentType("text/plain; charset=UTF-8"); res.getWriter().write("품목이 없습니다."); return; }
		try {
			Object fo = body.get("form");
			byte[] x = svc.excel(cc, str(body.get("title"), 100), fo instanceof Map ? (Map<String, Object>) fo : null, lines);
			String nm = str(body.get("fileNm"), 120).replaceAll("[\\\\/:*?\"<>|\\r\\n]", " ").trim();
			if (nm.isEmpty()) nm = "소모품 기본 정보";
			if (!nm.toLowerCase().endsWith(".xlsx")) nm += ".xlsx";
			res.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
			res.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + URLEncoder.encode(nm, "UTF-8").replace("+", "%20"));
			/* 이력 남기기 — 실패해도(표를 아직 안 만들었어도) 엑셀은 그대로 나간다. 머리글로 알려 화면이 이력을 다시 읽게 */
			long hist = 0;
			try {
				Map<String, Object> keep = new HashMap<String, Object>();
				keep.put("title", str(body.get("title"), 100)); keep.put("form", fo instanceof Map ? fo : null); keep.put("heads", body.get("heads")); keep.put("lines", lines);
				BigDecimal sum = BigDecimal.ZERO;
				for (Map<String, Object> l : lines) { BigDecimal a = dec(l.get("price")); if (a != null) sum = sum.add(a); }
				Map<String, Object> h = new HashMap<String, Object>();
				h.put("compCd", cc); h.put("user", user(session)); h.put("userNm", str(s(session, "s_user_nm"), 50));
				h.put("docNo", str(body.get("docNo"), 50)); h.put("recvNm", str(body.get("recvNm"), 100)); h.put("quoteDt", str(body.get("quoteDt"), 8));
				h.put("quoteNm", str(body.get("quoteNm"), 200)); h.put("formNm", str(body.get("formNm"), 200)); h.put("fileNm", nm);
				h.put("lineCnt", lines.size()); h.put("sumAmt", sum); h.put("reqJson", JSON.writeValueAsString(keep));
				hist = svc.histAdd(h);
			} catch (Exception he) { LOG.error("[boxinfo] 이력 저장 실패 : " + he.getMessage()); }
			res.setHeader("X-Box-Hist", String.valueOf(hist));
			res.setContentLength(x.length);
			res.getOutputStream().write(x);
		} catch (Exception e) {
			LOG.error("[boxinfo] excel 실패 : " + e.getMessage(), e);
			res.setStatus(400); res.setContentType("text/plain; charset=UTF-8"); res.getWriter().write("엑셀을 만들지 못했습니다 : " + e.getMessage());
		}
	}

	/* ───────────── 만든 양식 이력 ───────────── */
	@RequestMapping(value = "/mangr/boxFormHistList.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> histList(HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		try { Map<String, Object> r = new HashMap<String, Object>(); r.put("ok", true); r.put("data", svc.histList(cc)); return r; }
		catch (Exception e) {
			LOG.error("[boxinfo] histList 실패 : " + e.getMessage());
			return fail("이력을 읽지 못했습니다. 표(TBL_BOX_FORM_HIST)를 만들었는지 확인하세요 — docs/sql/20270101_box_info.sql");
		}
	}

	/** 그때 내용 — {ok, fileNm, docNo, recvNm, regDttm, req:{title, form, heads, lines}} */
	@RequestMapping(value = "/mangr/boxFormHistOne.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> histOne(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		try {
			Map<String, Object> m = svc.histOne(cc, body == null ? 0 : lng(body.get("histSeq")));
			if (m == null) return fail("이력을 찾지 못했습니다.");
			Map<String, Object> r = new HashMap<String, Object>(m);
			r.remove("reqJson"); r.put("ok", true); r.put("req", JSON.readValue(String.valueOf(m.get("reqJson")), Map.class));
			return r;
		} catch (Exception e) { LOG.error("[boxinfo] histOne 실패 : " + e.getMessage()); return fail("이력을 읽지 못했습니다."); }
	}

	/** 이력의 그때 내용으로 엑셀 다시 만들기 — 이미지는 지금 기본 정보에 저장된 것 */
	@RequestMapping(value = "/mangr/boxFormHistExcel.do", method = RequestMethod.POST)
	@SuppressWarnings("unchecked")
	public void histExcel(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) throws Exception {
		String cc = comp(session);
		if (cc.isEmpty()) { res.setStatus(401); return; }
		try {
			Map<String, Object> m = svc.histOne(cc, body == null ? 0 : lng(body.get("histSeq")));
			if (m == null) { res.setStatus(400); res.setContentType("text/plain; charset=UTF-8"); res.getWriter().write("이력을 찾지 못했습니다."); return; }
			Map<String, Object> req = JSON.readValue(String.valueOf(m.get("reqJson")), Map.class);
			List<Map<String, Object>> lines = new ArrayList<Map<String, Object>>();
			Object ls = req.get("lines");
			if (ls instanceof List) for (Object o : (List<Object>) ls) if (o instanceof Map) lines.add((Map<String, Object>) o);
			Object fo = req.get("form");
			byte[] x = svc.excel(cc, str(req.get("title"), 100), fo instanceof Map ? (Map<String, Object>) fo : null, lines);
			String nm = str(m.get("fileNm"), 120); if (nm.isEmpty()) nm = "소모품 기본 정보.xlsx";
			res.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
			res.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + URLEncoder.encode(nm, "UTF-8").replace("+", "%20"));
			res.setContentLength(x.length);
			res.getOutputStream().write(x);
		} catch (Exception e) {
			LOG.error("[boxinfo] histExcel 실패 : " + e.getMessage(), e);
			res.setStatus(400); res.setContentType("text/plain; charset=UTF-8"); res.getWriter().write("엑셀을 만들지 못했습니다 : " + e.getMessage());
		}
	}

	@RequestMapping(value = "/mangr/boxFormHistDel.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> histDel(@RequestBody(required = false) Map<String, Object> body, HttpSession session, HttpServletResponse res) {
		String cc = comp(session); if (cc.isEmpty()) return needLogin(res);
		Map<String, Object> r = new HashMap<String, Object>();
		r.put("ok", svc.histDel(cc, body == null ? 0 : lng(body.get("histSeq"))));
		return r;
	}
}
