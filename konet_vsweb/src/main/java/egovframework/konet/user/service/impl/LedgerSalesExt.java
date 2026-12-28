package egovframework.konet.user.service.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import egovframework.konet.user.model.StockLedgerDTO;

/**
 * 수불 내역 — 정산서(SALES) 출고 줄에 서브코드(매칭코드)별 수량(extCds)을 붙인다 (2026-12-28).
 *   종전엔 발주현황표(SHIPOUT) 줄에만 붙어, 정산서가 올라온 날은 서브코드를 눌러도 내역이 안 나왔다.
 *   · 원장 한 줄 = 납기일자(REF_NO) · 품목. 정산서의 서브코드별 수량을 그대로 붙인다.
 *   · 출고일자로 옮긴 몫(settleMoves)이나 창고로 갈린 날은 줄이 둘 이상이다 — 원장 줄 수량만큼만 나눠 담는다(두 번 세지 않는다).
 *     옮긴 줄은 발주현황표에서 그 출고일자로 나간 서브코드부터, 납기일자에 남은 줄은 그 나머지부터.
 *   · 서브코드가 하나도 없는 날(대표코드뿐)은 비워 둔다 — SHIPOUT 줄과 같은 규칙.
 */
final class LedgerSalesExt {
	private static final String MOVE_FROM = "20261214";   // 정산서 수량을 출고일자로 옮기기 시작한 납기일자(settleMoves)

	private LedgerSalesExt() {}

	/** ext : gb('S' 정산서 / 'P' 미리 출고한 발주 줄), prodCd, d(납기일자), x(출고일자 — P 만), cd(서브코드), q(수량) */
	static void attach(List<StockLedgerDTO> rows, List<Map<String,Object>> ext) {
		if (rows == null || ext == null || ext.isEmpty()) return;
		Map<String, LinkedHashMap<String,Integer>> sales = new HashMap<String, LinkedHashMap<String,Integer>>();
		Map<String, LinkedHashMap<String,Integer>> early = new HashMap<String, LinkedHashMap<String,Integer>>();      // 납기일자 + 출고일자
		Map<String, LinkedHashMap<String,Integer>> earlySum = new HashMap<String, LinkedHashMap<String,Integer>>();   // 납기일자 합
		for (Map<String,Object> e : ext) {
			String k = str(e.get("prodCd")) + "|" + str(e.get("d")), cd = str(e.get("cd"));
			int q = e.get("q") == null ? 0 : (int) Math.round(((Number) e.get("q")).doubleValue());
			if (q <= 0) continue;
			if ("S".equals(str(e.get("gb")))) add(sales, k, cd, q);
			else { add(early, k + "|" + str(e.get("x")), cd, q); add(earlySum, k, cd, q); }
		}
		Map<String, List<StockLedgerDTO>> grp = new LinkedHashMap<String, List<StockLedgerDTO>>();
		for (StockLedgerDTO r : rows) {
			if (!"O".equals(r.getIoGb()) || !"SALES".equals(r.getRefGb())) continue;
			String k = str(r.getProdCd()) + "|" + str(r.getRefNo());
			if (!sales.containsKey(k)) continue;
			List<StockLedgerDTO> l = grp.get(k);
			if (l == null) { l = new ArrayList<StockLedgerDTO>(); grp.put(k, l); }
			l.add(r);
		}
		for (Map.Entry<String, List<StockLedgerDTO>> g : grp.entrySet()) {
			LinkedHashMap<String,Integer> left = new LinkedHashMap<String,Integer>(sales.get(g.getKey()));
			List<StockLedgerDTO> l = g.getValue();
			String refNo = str(l.get(0).getRefNo());
			if (l.size() == 1 && refNo.compareTo(MOVE_FROM) < 0) { l.get(0).setExtCds(text(left, l.get(0).getProdCd())); continue; }
			for (StockLedgerDTO r : l) {                       // ① 출고일자로 옮긴 줄
				if (refNo.equals(str(r.getTrxDt()))) continue;
				LinkedHashMap<String,Integer> got = new LinkedHashMap<String,Integer>();
				int need = take(left, early.get(g.getKey() + "|" + str(r.getTrxDt())), qty(r), got);
				take(left, left, need, got);
				r.setExtCds(text(got, r.getProdCd()));
			}
			for (StockLedgerDTO r : l) {                       // ② 납기일자에 남은 줄 — 미리 나간 몫을 뺀 나머지부터
				if (!refNo.equals(str(r.getTrxDt()))) continue;
				LinkedHashMap<String,Integer> got = new LinkedHashMap<String,Integer>(), stay = new LinkedHashMap<String,Integer>(sales.get(g.getKey()));
				LinkedHashMap<String,Integer> es = earlySum.get(g.getKey());
				if (es != null) for (Map.Entry<String,Integer> e : es.entrySet())
					if (stay.containsKey(e.getKey())) stay.put(e.getKey(), Math.max(0, stay.get(e.getKey()) - e.getValue()));
				int need = take(left, stay, qty(r), got);
				take(left, left, need, got);
				r.setExtCds(text(got, r.getProdCd()));
			}
		}
	}

	/** want 의 코드 순서·수량 한도로 left 에서 need 만큼 덜어 got 에 담고, 못 채운 수량을 돌려준다 */
	private static int take(Map<String,Integer> left, Map<String,Integer> want, int need, Map<String,Integer> got) {
		if (want == null) return need;
		for (Map.Entry<String,Integer> w : new ArrayList<Map.Entry<String,Integer>>(new LinkedHashMap<String,Integer>(want).entrySet())) {
			if (need <= 0) break;
			Integer have = left.get(w.getKey());
			if (have == null) continue;
			int n = Math.min(need, Math.min(have, w.getValue()));
			if (n <= 0) continue;
			left.put(w.getKey(), have - n);
			got.put(w.getKey(), (got.containsKey(w.getKey()) ? got.get(w.getKey()) : 0) + n);
			need -= n;
		}
		return need;
	}

	private static void add(Map<String, LinkedHashMap<String,Integer>> m, String k, String cd, int q) {
		LinkedHashMap<String,Integer> v = m.get(k);
		if (v == null) { v = new LinkedHashMap<String,Integer>(); m.put(k, v); }
		v.put(cd, (v.containsKey(cd) ? v.get(cd) : 0) + q);
	}

	/** 화면 형식 「코드(수량)~사업장|…」 — 정산서에는 사업장이 없어 비운다 */
	private static String text(Map<String,Integer> m, String prodCd) {
		StringBuilder sb = new StringBuilder();
		boolean sub = false;
		for (Map.Entry<String,Integer> e : m.entrySet()) {
			if (e.getValue() <= 0) continue;
			if (!e.getKey().equals(str(prodCd))) sub = true;
			if (sb.length() > 0) sb.append('|');
			sb.append(e.getKey()).append('(').append(e.getValue()).append(")~");
		}
		return sub ? sb.toString() : "";
	}

	private static int qty(StockLedgerDTO r) { return r.getQty() == null ? 0 : r.getQty(); }
	private static String str(Object o) { return o == null ? "" : String.valueOf(o).trim(); }
}
