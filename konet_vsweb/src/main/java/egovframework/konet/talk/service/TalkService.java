package egovframework.konet.talk.service;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import javax.annotation.Resource;

import org.springframework.stereotype.Service;

import egovframework.konet.talk.mapper.TalkMapper;

/**
 * 카톡 업무 대장 (2026-12-03 사용자 「카톡으로 오가는 문의·주문·문제 내용을 효과적으로 관리」 → 시연 뒤 「본 화면으로 만들어줘요」)
 *
 * · 카톡 「대화 내용 내보내기」 파일을 화면(talkBoard.jsp)이 읽어 메시지 낱줄로 보낸다 — 서버는 «검사해서» 넣는다.
 *   같은 파일을 여러 번 올려도 중복되지 않게 메시지마다 열쇠(MSG_HASH)를 만든다 :
 *     SHA-1( 방 | 일자 | 시각 | 보낸이 | 내용 | 같은 분에 같은 말을 또 보낸 순번 ).  순번은 화면이 파일 전체에서 센 값.
 * · 메시지 중 업무가 되는 것을 «건»(주문 ORD · 문의 ASK · 문제 ISS)으로 올려 접수 R → 처리중 P → 완료 D 로 따라간다.
 *   후보 표시(낱말)·거래처 짐작은 화면이 한다. 건으로 올리는 것은 사람이 정한다.
 * · caseMake · caseDel 은 한 묶음(트랜잭션 — context-transaction.xml talkTx).
 */
@Service("TalkService")
public class TalkService {

	public static final int MAX_IMPORT = 250;     // 한 번에 받는 메시지 수 — VALUES 한 줄에 파라미터 6개라 2100개 한도 아래
	public static final int MAX_MSGS = 3000;      // 한 번에 보여 주는 메시지 수
	public static final int MAX_LINK = 500;       // 한 건에 한 번에 붙이는 메시지 수
	public static final int MAX_IMG_BYTES = 3 * 1024 * 1024;   // 사진 한 장(화면이 줄여 보낸 JPEG) 상한 — 사진함(PhotoService)과 같다
	public static final int MAX_THUMB_BYTES = 400 * 1024;      // 목록용 작은 그림 상한(넘으면 작은 그림 없이 넣는다)
	public static final int MAX_PHOTOS = 30;                   // 한 건에 붙이는 사진 수

	@Resource(name = "TalkMapper")
	private TalkMapper mapper;

	/* ── 작은 도구 ── */
	public static String str(Object o) { return o == null ? "" : String.valueOf(o).trim(); }
	public static String d8(Object o) { String s = str(o).replace("-", ""); return s.matches("\\d{8}") ? s : ""; }
	public static long lng(Object o) {
		if (o == null) return 0L;
		try { return new BigDecimal(String.valueOf(o).trim()).setScale(0, BigDecimal.ROUND_HALF_UP).longValue(); } catch (Exception e) { return 0L; }
	}
	private static String cut(String s, int n) { return s == null ? "" : (s.length() > n ? s.substring(0, n) : s); }
	private static Map<String, Object> ok() { Map<String, Object> r = new HashMap<String, Object>(); r.put("ok", true); return r; }
	private static Map<String, Object> base(String compCd) { Map<String, Object> p = new HashMap<String, Object>(); p.put("compCd", compCd); return p; }
	public static boolean isMissingTable(Exception e) {
		String m = String.valueOf(e.getMessage()) + (e.getCause() == null ? "" : String.valueOf(e.getCause().getMessage()));
		return m.contains("TBL_TALK") && (m.contains("Invalid object") || m.contains("개체 이름") || m.contains("유효하지 않"));
	}
	/** 사진 표(TBL_TALK_PHOTO)만 아직 없는 경우 — docs/sql/20261203_talk_photo.sql 을 안 돌린 상태. 대장의 나머지는 그대로 돈다 */
	public static boolean isMissingPhotoTable(Exception e) {
		String m = String.valueOf(e.getMessage()) + (e.getCause() == null ? "" : String.valueOf(e.getCause().getMessage()));
		return m.contains("TBL_TALK_PHOTO") && isMissingTable(e);
	}
	private static String sha1(String s) {
		try {
			byte[] b = MessageDigest.getInstance("SHA-1").digest(s.getBytes(StandardCharsets.UTF_8));
			StringBuilder sb = new StringBuilder(40);
			for (byte x : b) { sb.append(Character.forDigit((x >> 4) & 0xF, 16)).append(Character.forDigit(x & 0xF, 16)); }
			return sb.toString();
		} catch (Exception e) { throw new IllegalStateException(e); }
	}
	/** 내용 검색어 — 띄어 쓴 낱말(5개까지). LIKE 의 특수 글자(% _ [)는 글자 그대로 찾게 감싼다 */
	private static List<String> likeWords(Object o) {
		List<String> r = new ArrayList<String>();
		for (String w : cut(str(o), 50).split("\\s+")) {
			if (w.isEmpty() || r.size() >= 5) continue;
			r.add(w.replace("[", "[[]").replace("%", "[%]").replace("_", "[_]"));
		}
		return r;
	}
	@SuppressWarnings("unchecked")
	private static List<Long> seqList(Object o) {
		List<Long> r = new ArrayList<Long>();
		if (o instanceof List) for (Object x : (List<Object>) o) { long v = lng(x); if (v > 0 && !r.contains(v)) r.add(v); }
		return r;
	}

	/** 화면 첫 재료 — 거래처 이름 · 올려 둔 대화방. 표가 아직 없으면 noTable */
	public Map<String, Object> init(String compCd) {
		Map<String, Object> r = ok();
		r.put("vendors", mapper.selectTalkVendors(base(compCd)));
		try {
			r.put("rooms", mapper.selectTalkRooms(base(compCd)));
		} catch (Exception e) {
			if (!isMissingTable(e)) throw new RuntimeException(e);
			r.put("rooms", new ArrayList<Object>());
			r.put("noTable", true);
		}
		return r;
	}

	/**
	 * 메시지 넣기 — body = { roomNm, msgs:[{ dt(YYYYMMDD), tm(HH:MM), who, txt, n(같은 분 같은 말 순번) }] } (한 번에 250줄까지)
	 * 돌려줌 = { add 새로 넣은 수, dup 이미 있어 건너뛴 수 }
	 */
	@SuppressWarnings("unchecked")
	public Map<String, Object> importMsgs(String compCd, String userId, Map<String, Object> body) {
		String room = cut(str(body.get("roomNm")), 100);
		if (room.isEmpty()) throw new IllegalArgumentException("대화방 이름이 없습니다.");
		Object mo = body.get("msgs");
		if (!(mo instanceof List) || ((List<Object>) mo).isEmpty()) throw new IllegalArgumentException("넣을 메시지가 없습니다.");
		List<Object> in = (List<Object>) mo;
		if (in.size() > MAX_IMPORT) throw new IllegalArgumentException("한 번에 " + MAX_IMPORT + "줄까지 받습니다.");

		List<Map<String, Object>> rows = new ArrayList<Map<String, Object>>();
		Set<String> seen = new HashSet<String>();
		int no = 0, skip = 0;
		for (Object o : in) {
			if (!(o instanceof Map)) { skip++; continue; }
			Map<String, Object> m = (Map<String, Object>) o;
			String dt = d8(m.get("dt")), tm = str(m.get("tm")), who = cut(str(m.get("who")), 50);
			String txt = m.get("txt") == null ? "" : String.valueOf(m.get("txt")).replace("\r\n", "\n").replace('\r', '\n');
			txt = txt.replaceAll("\\s+$", "");
			if (dt.isEmpty() || !tm.matches("([01]\\d|2[0-3]):[0-5]\\d") || who.isEmpty() || txt.isEmpty()) { skip++; continue; }
			if (txt.length() > 8000) txt = txt.substring(0, 8000);
			long n = Math.max(1L, lng(m.get("n")));
			String hash = sha1(room + "|" + dt + "|" + tm + "|" + who + "|" + txt + "|" + n);
			if (!seen.add(hash)) { skip++; continue; }
			Map<String, Object> x = new HashMap<String, Object>();
			x.put("rn", ++no); x.put("dt", dt); x.put("tm", tm); x.put("who", who); x.put("txt", txt); x.put("hash", hash);
			rows.add(x);
		}
		int add = 0;
		long fromSeq = 0, toSeq = 0;
		if (!rows.isEmpty()) {
			Map<String, Object> p = base(compCd);
			p.put("roomNm", room); p.put("userId", userId); p.put("msgs", rows);
			Long b = mapper.selectTalkMaxSeq(p);
			fromSeq = b == null ? 0 : b.longValue();
			add = mapper.insertTalkMsgs(p);
			if (add > 0) { Long a = mapper.selectTalkMaxSeq(p); toSeq = a == null ? 0 : a.longValue(); }
		}
		Map<String, Object> r = ok();
		r.put("add", add); r.put("dup", rows.size() - add); r.put("skip", skip);
		r.put("fromSeq", fromSeq); r.put("toSeq", toSeq);   // 이번에 들어간 번호 구간(fromSeq 초과 ~ toSeq 이하) — 「방금 넣은 것 취소」
		return r;
	}

	/** 방금 넣은 것 취소 — body = { roomNm, fromSeq, toSeq }. 그 구간에서 «내가 그 방에 넣은 것» 만 지운다 */
	public Map<String, Object> importUndo(String compCd, String userId, Map<String, Object> body) {
		String room = cut(str(body.get("roomNm")), 100);
		long fromSeq = lng(body.get("fromSeq")), toSeq = lng(body.get("toSeq"));
		if (room.isEmpty() || fromSeq < 0 || toSeq <= fromSeq) throw new IllegalArgumentException("취소할 구간이 없습니다.");
		Map<String, Object> p = base(compCd);
		p.put("roomNm", room); p.put("userId", userId); p.put("fromSeq", fromSeq); p.put("toSeq", toSeq);
		Map<String, Object> r = ok(); r.put("cnt", mapper.deleteTalkMsgsRange(p));
		return r;
	}

	/** 고른 메시지 지우기 — body = { seqs:[] } */
	public Map<String, Object> msgDel(String compCd, Map<String, Object> body) {
		List<Long> seqs = seqList(body.get("seqs"));
		if (seqs.isEmpty()) throw new IllegalArgumentException("고른 메시지가 없습니다.");
		if (seqs.size() > MAX_LINK) throw new IllegalArgumentException("한 번에 " + MAX_LINK + "개까지 지울 수 있습니다.");
		Map<String, Object> p = base(compCd); p.put("seqs", seqs);
		Map<String, Object> r = ok(); r.put("cnt", mapper.deleteTalkMsgs(p));
		return r;
	}

	/** 메시지 + 건 목록 — body = { frDt, toDt, room, who 대화자, kw 내용(띄어 쓰면 모두 포함), all 전체 기간 } */
	public Map<String, Object> list(String compCd, Map<String, Object> body) {
		Map<String, Object> p = base(compCd);
		p.put("frDt", d8(body.get("frDt"))); p.put("toDt", d8(body.get("toDt")));
		p.put("room", cut(str(body.get("room")), 100));
		/* 검색 (2026-12-03 「대화자 및 내용 검색 기능」) — 대화자 = 보낸이 그대로 · 내용 = 띄어 쓴 낱말이 «모두» 들어간 메시지.
		   all(전체 기간)은 검색어가 있을 때만 먹는다 — 메시지 기간만 풀고, 건 목록은 화면의 기간 그대로 */
		String who = cut(str(body.get("who")), 50);
		List<String> kws = likeWords(body.get("kw"));
		boolean all = "true".equalsIgnoreCase(str(body.get("all"))) && (!who.isEmpty() || !kws.isEmpty());
		p.put("who", who); p.put("kws", kws);
		p.put("mFr", all ? "00000000" : p.get("frDt")); p.put("mTo", all ? "99999999" : p.get("toDt"));
		p.put("lim", MAX_MSGS + 1);
		Map<String, Object> r = ok();
		try {
			List<Map<String, Object>> ms = mapper.selectTalkMsgs(p);
			if (ms.size() > MAX_MSGS) { ms = new ArrayList<Map<String, Object>>(ms.subList(0, MAX_MSGS)); r.put("more", true); }
			r.put("msgs", ms);
			r.put("cases", mapper.selectTalkCaseList(p));
			r.put("rooms", mapper.selectTalkRooms(p));
			r.put("senders", mapper.selectTalkSenders(p));
		} catch (Exception e) {
			if (!isMissingTable(e)) throw new RuntimeException(e);
			r.put("msgs", new ArrayList<Object>()); r.put("cases", new ArrayList<Object>()); r.put("rooms", new ArrayList<Object>());
			r.put("noTable", true);
		}
		/* 건마다 사진 수(목록의 📷) — 사진 표가 아직 없으면 그냥 뺀다 */
		try { r.put("photoCnts", mapper.selectTalkPhotoCnts(p)); }
		catch (RuntimeException e) { if (!isMissingTable(e)) throw e; }
		return r;
	}

	/** 한 건 + 붙은 메시지 + 붙은 사진(목록만) */
	public Map<String, Object> caseGet(String compCd, long caseSeq) {
		Map<String, Object> p = base(compCd); p.put("caseSeq", caseSeq);
		Map<String, Object> c = mapper.selectTalkCaseOne(p);
		if (c == null) throw new IllegalArgumentException("건을 찾을 수 없습니다 — 이미 지워졌을 수 있습니다.");
		Map<String, Object> r = ok();
		r.put("c", c); r.put("msgs", mapper.selectTalkCaseMsgs(p));
		try { r.put("photos", mapper.selectTalkPhotoList(p)); }
		catch (RuntimeException e) {
			if (!isMissingPhotoTable(e)) throw e;
			r.put("photos", new ArrayList<Object>()); r.put("noPhotoTable", true);
		}
		return r;
	}

	/** 건 만들기 — body = { gb, seqs:[메시지 번호], title, custCd, custNm }. 건 일자 = 고른 메시지 중 가장 이른 날 */
	public Map<String, Object> caseMake(String compCd, String userId, Map<String, Object> body) {
		String gb = str(body.get("gb"));
		if (!gb.matches("ORD|ASK|ISS")) throw new IllegalArgumentException("구분(주문·문의·문제)이 없습니다.");
		List<Long> seqs = seqList(body.get("seqs"));
		if (seqs.isEmpty()) throw new IllegalArgumentException("고른 메시지가 없습니다.");
		if (seqs.size() > MAX_LINK) throw new IllegalArgumentException("한 번에 " + MAX_LINK + "개까지 묶을 수 있습니다.");
		String title = cut(str(body.get("title")), 200);
		if (title.isEmpty()) throw new IllegalArgumentException("제목이 없습니다.");

		Map<String, Object> p = base(compCd); p.put("seqs", seqs);
		Map<String, Object> h = mapper.selectTalkMsgsHead(p);
		if (h == null || lng(h.get("cnt")) != seqs.size() || d8(h.get("minDt")).isEmpty())
			throw new IllegalArgumentException("고른 메시지 중 찾을 수 없는 것이 있습니다 — 다시 조회한 뒤 해 주세요.");

		p.put("gb", gb); p.put("title", title);
		p.put("custCd", cut(str(body.get("custCd")), 20)); p.put("custNm", cut(str(body.get("custNm")), 100));
		p.put("mgrNm", cut(str(body.get("mgrNm")), 50));
		p.put("caseDt", d8(h.get("minDt"))); p.put("userId", userId);
		mapper.insertTalkCase(p);
		long caseSeq = lng(p.get("caseSeq"));
		if (caseSeq <= 0) throw new IllegalStateException("건 번호를 받지 못했습니다.");
		mapper.updateTalkMsgLink(p);
		Map<String, Object> r = ok(); r.put("caseSeq", caseSeq);
		return r;
	}

	/** 건 고치기 — body = { caseSeq, gb, title, custCd, custNm, mgrNm, docNo, memo, status } */
	public Map<String, Object> caseSave(String compCd, String userId, Map<String, Object> body) {
		long caseSeq = lng(body.get("caseSeq"));
		String gb = str(body.get("gb")), st = str(body.get("status")), title = cut(str(body.get("title")), 200);
		if (caseSeq <= 0) throw new IllegalArgumentException("건 번호가 없습니다.");
		if (!gb.matches("ORD|ASK|ISS")) throw new IllegalArgumentException("구분(주문·문의·문제)이 없습니다.");
		if (!st.matches("R|P|D")) throw new IllegalArgumentException("상태가 없습니다.");
		if (title.isEmpty()) throw new IllegalArgumentException("제목을 넣어 주세요.");
		Map<String, Object> p = base(compCd);
		p.put("caseSeq", caseSeq); p.put("gb", gb); p.put("status", st); p.put("title", title);
		p.put("custCd", cut(str(body.get("custCd")), 20)); p.put("custNm", cut(str(body.get("custNm")), 100));
		p.put("mgrNm", cut(str(body.get("mgrNm")), 50)); p.put("docNo", cut(str(body.get("docNo")), 50));
		p.put("memo", cut(body.get("memo") == null ? "" : String.valueOf(body.get("memo")), 2000));
		p.put("userId", userId);
		if (mapper.updateTalkCase(p) == 0) throw new IllegalArgumentException("건을 찾을 수 없습니다 — 이미 지워졌을 수 있습니다.");
		return ok();
	}

	/** 메시지를 건에 붙이기(caseSeq > 0) · 떼기(caseSeq 0) — body = { caseSeq, seqs:[] } */
	public Map<String, Object> link(String compCd, Map<String, Object> body) {
		long caseSeq = lng(body.get("caseSeq"));
		List<Long> seqs = seqList(body.get("seqs"));
		if (seqs.isEmpty()) throw new IllegalArgumentException("고른 메시지가 없습니다.");
		if (seqs.size() > MAX_LINK) throw new IllegalArgumentException("한 번에 " + MAX_LINK + "개까지 처리합니다.");
		Map<String, Object> p = base(compCd); p.put("seqs", seqs);
		if (caseSeq > 0) {
			p.put("caseSeq", caseSeq);
			if (mapper.selectTalkCaseOne(p) == null) throw new IllegalArgumentException("건을 찾을 수 없습니다 — 이미 지워졌을 수 있습니다.");
		} else p.put("caseSeq", null);
		Map<String, Object> r = ok(); r.put("cnt", mapper.updateTalkMsgLink(p));
		return r;
	}

	/** 건 지우기 — 건만 지우고(ACTION_YN N) 메시지는 «건 미등록» 으로 돌려놓는다 */
	public Map<String, Object> caseDel(String compCd, String userId, long caseSeq) {
		Map<String, Object> p = base(compCd); p.put("caseSeq", caseSeq); p.put("userId", userId);
		if (mapper.deleteTalkCase(p) == 0) throw new IllegalArgumentException("건을 찾을 수 없습니다 — 이미 지워졌을 수 있습니다.");
		mapper.updateTalkMsgUnlinkCase(p);
		return ok();
	}

	/* ───────── 건 사진 (2026-12-03 「사진 첨부 기능도 추가해주고」) ─────────
	   화면이 줄인 JPEG 를 한 장씩 받는다(운영 nginx 본문 1MB 한도). 사진함(TBL_PHOTO)은 한 달 뒤 지워지므로 건 사진은 따로 둔다(TBL_TALK_PHOTO).
	   건 등록을 취소해도(ACTION_YN N) 사진은 지우지 않는다 — 건이 표에 남아 있는 것과 같다. */
	public Map<String, Object> photoAdd(String compCd, String userId, long caseSeq, String fileNm, int w, int h, byte[] img, byte[] thumb) {
		if (caseSeq <= 0) throw new IllegalArgumentException("건 번호가 없습니다.");
		if (img == null) throw new IllegalArgumentException("사진 형식이 올바르지 않습니다(JPEG).");
		if (img.length > MAX_IMG_BYTES) throw new IllegalArgumentException("사진이 너무 큽니다(" + (img.length / 1024) + "KB).");
		if (thumb != null && thumb.length > MAX_THUMB_BYTES) thumb = null;
		Map<String, Object> p = base(compCd); p.put("caseSeq", caseSeq);
		if (mapper.selectTalkCaseOne(p) == null) throw new IllegalArgumentException("건을 찾을 수 없습니다 — 이미 지워졌을 수 있습니다.");
		if (mapper.selectTalkPhotoCnt(p) >= MAX_PHOTOS) throw new IllegalArgumentException("한 건에 사진은 " + MAX_PHOTOS + "장까지 붙일 수 있습니다.");
		p.put("fileNm", cut(fileNm, 200)); p.put("imgW", w); p.put("imgH", h); p.put("imgBytes", img.length);
		p.put("img", img); p.put("thumb", thumb); p.put("userId", userId);
		mapper.insertTalkPhoto(p);
		Map<String, Object> r = ok(); r.put("photoSeq", lng(p.get("photoSeq")));
		return r;
	}

	/** 사진 한 장 지우기 */
	public Map<String, Object> photoDel(String compCd, long photoSeq) {
		Map<String, Object> p = base(compCd); p.put("photoSeq", photoSeq);
		if (photoSeq <= 0 || mapper.deleteTalkPhoto(p) == 0) throw new IllegalArgumentException("사진을 찾을 수 없습니다 — 이미 지워졌을 수 있습니다.");
		return ok();
	}

	/** 그림 바이트 — thumb 이면 작은 그림(없으면 큰 그림). 없으면 null */
	public byte[] photoImg(String compCd, long photoSeq, boolean thumb) {
		Map<String, Object> p = base(compCd); p.put("photoSeq", photoSeq);
		Map<String, Object> m = thumb ? mapper.selectTalkPhotoThumb(p) : mapper.selectTalkPhotoImg(p);
		Object b = m == null ? null : m.get("img");
		return b instanceof byte[] ? (byte[]) b : null;
	}

	/** 메뉴 배지 — { r 접수, p 처리중 }. 표가 없으면 예외(부르는 쪽이 조용히 넘긴다) */
	public Map<String, Object> openCnt(String compCd) {
		Map<String, Object> m = mapper.selectTalkOpenCnt(base(compCd));
		return m == null ? new HashMap<String, Object>() : m;
	}
}
