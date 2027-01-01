package egovframework.konet.boxinfo.service;

import java.io.ByteArrayOutputStream;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;

import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.ClientAnchor;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.VerticalAlignment;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.xssf.usermodel.XSSFCell;
import org.apache.poi.xssf.usermodel.XSSFCellStyle;
import org.apache.poi.xssf.usermodel.XSSFClientAnchor;
import org.apache.poi.xssf.usermodel.XSSFColor;
import org.apache.poi.xssf.usermodel.XSSFDrawing;
import org.apache.poi.xssf.usermodel.XSSFFont;
import org.apache.poi.xssf.usermodel.XSSFRow;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import egovframework.konet.boxinfo.mapper.BoxInfoMapper;

/**
 * 박스 기본 정보 (2027-01-01 사용자 「견적서관리 하단에 박스 기본 정보 · 견적서 엑셀에 근거해 거래처 양식을 채워서 보내려고」)
 *
 * · 품목마다 거래처(삼성웰스토리) 「소모품 기본 정보」 양식에 들어갈 값을 한 번 적어 둔다 — 이미지·제조사·입수·소재·중량·체적·공급센터·리드타임·배송 방법.
 * · excel() = 그 양식 그대로 엑셀(.xlsx)을 만든다. 줄의 글·숫자는 화면이 보내 준 값(견적서의 매입가 포함)을 쓰고, 이미지만 여기서 번호(boxSeq)로 찾아 넣는다.
 *   양식 = 1행 제목 · 2~3행 머리글(체적만 가로/세로/높이 세 칸) · 4행부터 품목. 이미지는 「제품 이미지」 칸 안에 정사각형으로 들어간다.
 */
@Service("BoxInfoService")
public class BoxInfoService {

	/** 이미지 한 장 상한(JPEG 1024×1024 · 품질 0.9 안팎이면 0.1~0.5MB) */
	public static final int MAX_IMG_BYTES = 1500 * 1024;

	@Resource(name = "BoxInfoMapper")
	private BoxInfoMapper mapper;

	private static Map<String, Object> key(String compCd, long boxSeq) {
		Map<String, Object> p = new HashMap<String, Object>();
		p.put("compCd", compCd); p.put("boxSeq", boxSeq);
		return p;
	}

	public List<Map<String, Object>> list(String compCd) {
		Map<String, Object> p = new HashMap<String, Object>();
		p.put("compCd", compCd);
		return mapper.selectBoxInfoList(p);
	}

	public Map<String, Object> one(String compCd, long boxSeq) { return mapper.selectBoxInfoOne(key(compCd, boxSeq)); }

	public byte[] img(String compCd, long boxSeq) {
		Map<String, Object> m = mapper.selectBoxInfoImg(key(compCd, boxSeq));
		Object b = m == null ? null : (m.containsKey("img") ? m.get("img") : m.get("IMG"));
		return (b instanceof byte[]) ? (byte[]) b : null;
	}

	/** 저장 — boxSeq 가 0 이면 새로. 돌려주는 값 = 번호(실패 0) */
	public long save(Map<String, Object> p) {
		long seq = 0;
		try { seq = Long.parseLong(String.valueOf(p.get("boxSeq"))); } catch (Exception e) { seq = 0; }
		if (seq > 0) return mapper.updateBoxInfo(p) > 0 ? seq : 0;
		mapper.insertBoxInfo(p);
		Object k = p.get("boxSeq");
		try { return Long.parseLong(String.valueOf(k)); } catch (Exception e) { return 0; }
	}

	public void saveImg(String compCd, long boxSeq, byte[] img, int w, int h) {
		Map<String, Object> p = key(compCd, boxSeq);
		p.put("img", img); p.put("imgW", img == null ? null : w); p.put("imgH", img == null ? null : h);
		p.put("imgBytes", img == null ? null : img.length);
		mapper.updateBoxInfoImg(p);
	}

	public void saveKey(String compCd, long boxSeq, String quoteKey) {
		Map<String, Object> p = key(compCd, boxSeq);
		p.put("quoteKey", quoteKey);
		mapper.updateBoxInfoKey(p);
	}

	public boolean del(String compCd, long boxSeq, String user) {
		Map<String, Object> p = key(compCd, boxSeq);
		p.put("user", user);
		return mapper.deleteBoxInfo(p) > 0;
	}

	/* ───────────── 만든 양식 이력 ───────────── */
	public long histAdd(Map<String, Object> p) { mapper.insertBoxFormHist(p); try { return Long.parseLong(String.valueOf(p.get("histSeq"))); } catch (Exception e) { return 0; } }
	public List<Map<String, Object>> histList(String compCd) { Map<String, Object> p = new HashMap<String, Object>(); p.put("compCd", compCd); return mapper.selectBoxFormHistList(p); }
	public Map<String, Object> histOne(String compCd, long histSeq) { Map<String, Object> p = new HashMap<String, Object>(); p.put("compCd", compCd); p.put("histSeq", histSeq); return mapper.selectBoxFormHistOne(p); }
	public boolean histDel(String compCd, long histSeq) { Map<String, Object> p = new HashMap<String, Object>(); p.put("compCd", compCd); p.put("histSeq", histSeq); return mapper.deleteBoxFormHist(p) > 0; }

	/* ───────────── 「소모품 기본 정보」 엑셀 ───────────── */

	/* 기본 양식 = 삼성웰스토리 「소모품 기본 정보」 (2026-12-31 받은 것). 거래처가 다른 양식을 보내면 화면이 그 머리글을 읽어 form 으로 보낸다 */
	private static final String[][] DEF_ROWS = {
		{ "□ 소모품 기본 정보", "", "", "", "", "", "", "", "", "", "", "", "", "", "" },
		{ "번호", "제품 이미지", "제품명", "제조사\n(원산지)", "발주 단위\n(EA/PAC/BOX)", "제품 소재",
		  "제품 규격/mm\n(가로*세로*높이/지름\n/두께(평량)/색상 등)", "중량/KG\n(발주단위 기준)", "체적/cm (발주단위 기준)", "", "",
		  "공급센터\n(용/평/오/왜/광/김/제)", "리드타임", "매입가(원)\n*VAT별도", "배송 방법" },
		{ "", "", "", "", "", "", "", "", "가로", "세로", "높이", "", "", "", "" } };
	private static final int[][] DEF_MERGES = { {0,0,0,2}, {1,0,2,0}, {1,1,2,1}, {1,2,2,2}, {1,3,2,3}, {1,4,2,4}, {1,5,2,5}, {1,6,2,6}, {1,7,2,7}, {1,8,1,10}, {1,11,2,11}, {1,12,2,12}, {1,13,2,13}, {1,14,2,14} };
	private static final double[] DEF_WIDTHS = { 5, 26.25, 18, 15, 14, 9, 25, 11, 6, 6, 6, 18, 21, 10, 9 };
	private static final String[] DEF_COLS = { "no", "img", "prodNm", "makerNm", "orderUnit", "material", "spec", "weightKg", "volW", "volD", "volH", "centerTxt", "leadTxt", "price", "shipTxt" };
	/** 이미지 자리 — 거래처가 준 양식과 같게 : 칸 왼쪽 11px · 위 8px 에서 189px 정사각형(칸이 좁으면 칸에 맞춰 줄인다) */
	private static final int IMG_MAX = 189, IMG_LEFT = 11, IMG_TOP = 8;
	private static final int EMU = 9525;                // 1px
	private static final int MAX_COLS = 60, MAX_HEAD_ROWS = 40;

	private static String txt(Object v) { return v == null ? "" : String.valueOf(v).replace("\r\n", "\n").trim(); }
	private static Double dbl(Object v) {
		if (v == null) return null;
		if (v instanceof Number) return ((Number) v).doubleValue();
		String t = String.valueOf(v).replaceAll("[,\\s원]", "");
		if (t.isEmpty()) return null;
		try { return Double.parseDouble(t); } catch (Exception e) { return null; }
	}
	private static long lng(Object v) { try { return (long) Math.floor(Double.parseDouble(String.valueOf(v).trim())); } catch (Exception e) { return 0L; } }

	private static XSSFCellStyle style(XSSFWorkbook wb, XSSFFont f, HorizontalAlignment al, boolean border, String fmt, int[] rgb) {
		XSSFCellStyle s = wb.createCellStyle();
		s.setFont(f); s.setAlignment(al); s.setVerticalAlignment(VerticalAlignment.CENTER); s.setWrapText(true);
		if (border) { s.setBorderTop(BorderStyle.THIN); s.setBorderBottom(BorderStyle.THIN); s.setBorderLeft(BorderStyle.THIN); s.setBorderRight(BorderStyle.THIN); }
		if (fmt != null) s.setDataFormat(wb.createDataFormat().getFormat(fmt));
		if (rgb != null) { s.setFillForegroundColor(new XSSFColor(new java.awt.Color(rgb[0], rgb[1], rgb[2]))); s.setFillPattern(FillPatternType.SOLID_FOREGROUND); }
		return s;
	}

	/** 기본 양식(소모품 기본 정보)으로 만들기 */
	public byte[] excel(String compCd, String title, List<Map<String, Object>> lines) throws Exception { return excel(compCd, title, null, lines); }

	@SuppressWarnings("unchecked")
	private static List<Object> arr(Object v) { return v instanceof List ? (List<Object>) v : new java.util.ArrayList<Object>(); }
	private static int in(Object v, int def) { try { return (int) Math.round(Double.parseDouble(String.valueOf(v).trim())); } catch (Exception e) { return def; } }

	/**
	 * 양식 엑셀 만들기.
	 * @param title 기본 양식의 1행 제목(비면 「□ 소모품 기본 정보」) — form 이 있으면 쓰지 않는다
	 * @param form  거래처 요청 양식의 머리글(화면 boxFormParse 가 읽은 것) — rows(맨 위~머리글 끝 줄의 글) · merges([r1,c1,r2,c2]) · widths(글자 수) · cols(칸마다 넣을 값의 열쇠)
	 *              · headFrom(머리글 첫 줄) · rowOff/colOff(양식이 시트의 몇째 줄·칸에서 시작했나). null 이면 기본 양식.
	 * @param lines 품목 줄 — boxSeq(이미지 찾기) · prodNm · prodCd · makerNm · orderUnit · packQty · material · spec · weightKg · volW · volD · volH · vol · centerTxt · leadTxt · price · shipTxt · remark
	 */
	public byte[] excel(String compCd, String title, Map<String, Object> form, List<Map<String, Object>> lines) throws Exception {
		String[][] rows = DEF_ROWS; int[][] merges = DEF_MERGES; double[] widths = DEF_WIDTHS; String[] cols = DEF_COLS; int headFrom = 1, rowOff = 0, colOff = 0;
		if (form != null && !arr(form.get("rows")).isEmpty() && !arr(form.get("cols")).isEmpty()) {
			List<Object> fr = arr(form.get("rows")), fc = arr(form.get("cols")), fw = arr(form.get("widths")), fm = arr(form.get("merges"));
			int nc = Math.min(fc.size(), MAX_COLS), nr = Math.min(fr.size(), MAX_HEAD_ROWS);
			rows = new String[nr][nc]; cols = new String[nc]; widths = new double[nc];
			for (int r = 0; r < nr; r++) { List<Object> one = arr(fr.get(r)); for (int c = 0; c < nc; c++) rows[r][c] = c < one.size() ? txt(one.get(c)) : ""; }
			for (int c = 0; c < nc; c++) { cols[c] = txt(fc.get(c)); Double w = c < fw.size() ? dbl(fw.get(c)) : null; widths[c] = w == null || w < 2 ? 10 : Math.min(w, 80); }
			java.util.ArrayList<int[]> ml = new java.util.ArrayList<int[]>();
			for (Object o : fm) { List<Object> m = arr(o); if (m.size() < 4) continue; int[] x = { in(m.get(0), -1), in(m.get(1), -1), in(m.get(2), -1), in(m.get(3), -1) };
				if (x[0] < 0 || x[1] < 0 || x[2] < x[0] || x[3] < x[1] || x[2] >= nr || x[3] >= nc || (x[0] == x[2] && x[1] == x[3]) || ml.size() >= 300) continue; ml.add(x); }
			merges = ml.toArray(new int[0][]);
			headFrom = Math.max(0, Math.min(in(form.get("headFrom"), 0), nr - 1));
			rowOff = Math.max(0, Math.min(in(form.get("rowOff"), 0), 50)); colOff = Math.max(0, Math.min(in(form.get("colOff"), 0), 20));
		} else if (title != null && !title.trim().isEmpty()) {
			rows = new String[][] { DEF_ROWS[0].clone(), DEF_ROWS[1], DEF_ROWS[2] }; rows[0][0] = title.trim();
		}
		int imgCol = -1; for (int c = 0; c < cols.length; c++) if ("img".equals(cols[c])) { imgCol = c; break; }
		int imgPx = imgCol < 0 ? 0 : Math.max(40, Math.min(IMG_MAX, (int) (widths[imgCol] * 7.5) - IMG_LEFT - 4));

		XSSFWorkbook wb = new XSSFWorkbook();
		try {
			XSSFSheet sh = wb.createSheet("요청자료");
			XSSFFont fn = wb.createFont(); fn.setFontName("맑은 고딕"); fn.setFontHeightInPoints((short) 10);
			XSSFFont fb = wb.createFont(); fb.setFontName("맑은 고딕"); fb.setFontHeightInPoints((short) 10); fb.setBold(true);
			XSSFFont ft = wb.createFont(); ft.setFontName("맑은 고딕"); ft.setFontHeightInPoints((short) 12); ft.setBold(true);
			XSSFCellStyle sTitle = style(wb, ft, HorizontalAlignment.LEFT, false, null, null);
			XSSFCellStyle sHead = style(wb, fb, HorizontalAlignment.CENTER, true, null, new int[] { 217, 225, 242 });
			XSSFCellStyle sCen = style(wb, fn, HorizontalAlignment.CENTER, true, null, null);
			XSSFCellStyle sInt = style(wb, fn, HorizontalAlignment.CENTER, true, "0", null);
			XSSFCellStyle sNum1 = style(wb, fn, HorizontalAlignment.CENTER, true, "0.0", null);
			XSSFCellStyle sWon = style(wb, fn, HorizontalAlignment.CENTER, true, "#,##0", null);

			for (int c = 0; c < cols.length; c++) sh.setColumnWidth(c + colOff, (int) Math.round(widths[c] * 256));

			/* 머리글 — 머리글 줄 위(제목 · 안내)는 테두리 없이, 머리글 줄부터는 머리글 모양 */
			for (int r = 0; r < rows.length; r++) {
				XSSFRow xr = sh.createRow(r + rowOff);
				boolean head = r >= headFrom; int lines2 = 1;
				for (int c = 0; c < cols.length; c++) {
					String v = rows[r][c];
					if (!head && v.isEmpty()) continue;
					XSSFCell cell = xr.createCell(c + colOff); cell.setCellStyle(head ? sHead : sTitle);
					if (!v.isEmpty()) { cell.setCellValue(v); lines2 = Math.max(lines2, v.split("\n").length); }
				}
				xr.setHeightInPoints(head ? Math.max(30f, rows.length - headFrom == 1 ? lines2 * 15f : 30f) : 24f);
			}
			for (int[] m : merges) sh.addMergedRegion(new CellRangeAddress(m[0] + rowOff, m[2] + rowOff, m[1] + colOff, m[3] + colOff));

			XSSFDrawing dr = imgCol < 0 ? null : sh.createDrawingPatriarch();
			int rn = rows.length + rowOff, no = 1;
			for (Map<String, Object> l : lines) {
				XSSFRow r = sh.createRow(rn); r.setHeightInPoints(imgCol < 0 ? 36f : (imgPx + IMG_TOP * 2 + 2) * 0.75f);
				for (int c = 0; c < cols.length; c++) {
					String k = cols[c]; XSSFCell cell = r.createCell(c + colOff); cell.setCellStyle(sCen);
					if (k == null || k.isEmpty() || "img".equals(k)) continue;
					if ("no".equals(k)) { cell.setCellValue((double) no); cell.setCellStyle(sInt); continue; }
					Object v = l.get(k);
					if ("vol".equals(k) && txt(v).isEmpty()) {                       // 체적 한 칸짜리 양식 — 가로*세로*높이
						Double a = dbl(l.get("volW")), b = dbl(l.get("volD")), d = dbl(l.get("volH"));
						if (a != null && b != null && d != null) v = num1(a) + "*" + num1(b) + "*" + num1(d);
					}
					boolean n1 = "weightKg".equals(k) || "volW".equals(k) || "volD".equals(k) || "volH".equals(k), won = "price".equals(k) || "packQty".equals(k);
					if (n1 || won) { Double d = dbl(v); if (d != null) { cell.setCellValue(d); cell.setCellStyle(n1 ? sNum1 : sWon); } else if (!txt(v).isEmpty()) cell.setCellValue(txt(v)); }
					else if (!txt(v).isEmpty()) cell.setCellValue(txt(v));
				}
				long seq = lng(l.get("boxSeq"));
				byte[] img = (imgCol >= 0 && seq > 0) ? img(compCd, seq) : null;
				if (img != null && img.length > 4) {
					int idx = wb.addPicture(img, Workbook.PICTURE_TYPE_JPEG);
					XSSFClientAnchor an = new XSSFClientAnchor(IMG_LEFT * EMU, IMG_TOP * EMU, (IMG_LEFT + imgPx) * EMU, (IMG_TOP + imgPx) * EMU, imgCol + colOff, rn, imgCol + colOff, rn);
					an.setAnchorType(ClientAnchor.AnchorType.MOVE_AND_RESIZE);
					dr.createPicture(an, idx);
				}
				rn++; no++;
			}
			ByteArrayOutputStream bo = new ByteArrayOutputStream();
			wb.write(bo);
			return bo.toByteArray();
		} finally {
			try { wb.close(); } catch (Exception e) { /* 닫기 실패는 무시 */ }
		}
	}
	private static String num1(double d) { return d == Math.rint(d) ? String.valueOf((long) d) : String.valueOf(Math.round(d * 10) / 10.0); }
}
