package egovframework.konet.user.service.impl;

import java.util.List;
import java.util.Map;

import javax.annotation.Resource;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.konet.user.mapper.UserMapper;
import egovframework.konet.user.model.CompConDTO;
import egovframework.konet.user.model.CompMdDTO;
import egovframework.konet.user.model.PersignDTO;
import egovframework.konet.user.model.SjgnDTO;
import egovframework.konet.user.model.UserDTO;
import egovframework.konet.user.service.UserService;


@Service("UserService")
public class UserServiceImpl implements UserService {

	private static final Logger LOGGER = LoggerFactory.getLogger(UserServiceImpl.class);

	@Autowired
	private UserMapper mapper;


	@Override
	public UserDTO userLoginCheck(UserDTO dto) throws Exception {
		// TODO Auto-generated method stub
		return mapper.userLoginCheck(dto);
	}

	@Override
	public UserDTO compLoginCheck(UserDTO dto) throws Exception {
		return mapper.compLoginCheck(dto);
	}

	@Override
	public UserDTO compUserInfo(UserDTO dto) throws Exception {
		return mapper.compUserInfo(dto);
	}
	@Override public String selectUserUseYn(java.util.Map<String,Object> p) throws Exception { return mapper.selectUserUseYn(p);
	}

	@Override
	public int compPwdUpdate(UserDTO dto) throws Exception {
		return mapper.compPwdUpdate(dto);
	}

	// ===== 회사/계약/사용자 관리 (compcd.jsp) =====
	@Override public List<CompMdDTO> selCompCdList(CompMdDTO dto) throws Exception { return mapper.selCompCdList(dto); }
	@Override public String CompCdMstDupChk(CompMdDTO dto) throws Exception { return mapper.CompCdMstDupChk(dto); }
	@Override public int insertCompCdMst(CompMdDTO dto) throws Exception { return mapper.insertCompCdMst(dto); }
	@Override public int updateCompCdMst(CompMdDTO dto) throws Exception { return mapper.updateCompCdMst(dto); }
	@Override public int updateCompBizInfo(CompMdDTO dto) throws Exception { return mapper.updateCompBizInfo(dto); }

	// ===== 출고장(발주현황표) 업로드 저장 (TBL_SHIPOUT_MST) =====
	@Override public java.util.List<String> selectShipoutActiveShpoutDts(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutActiveShpoutDts(dto); }
	@Override public int markShipoutHistory(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.markShipoutHistory(dto); }
	@Override public int deleteShipoutZone(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.deleteShipoutZone(dto); }
	@Override public java.util.List<String> selectShipoutDlvDtsDeleted(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutDlvDtsDeleted(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectShipoutZoneHist(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutZoneHist(dto); }
	@Override public int countShipoutZoneActive(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.countShipoutZoneActive(dto); }
	@Override public int restoreShipoutZone(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.restoreShipoutZone(dto); }
	@Override public int updateShipoutZoneShpoutDt(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.updateShipoutZoneShpoutDt(dto); }
	@Override public int insertShipoutZoneLog(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.insertShipoutZoneLog(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectShipoutZoneLog(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutZoneLog(dto); }
	@Override public int getShipoutNextJobSeq(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.getShipoutNextJobSeq(dto); }
	@Override public int insertShipoutMst(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.insertShipoutMst(dto); }
	@Override public int insertShipoutMstBulk(java.util.List<egovframework.konet.user.model.ShipoutDTO> list) throws Exception { return mapper.insertShipoutMstBulk(list); }
	@Override public java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutMst(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutMst(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutPrev(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutPrev(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutHistory(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutHistory(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutHistAll(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutHistAll(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesChart(egovframework.konet.user.model.ClosingDTO dto) throws Exception { return mapper.selectSalesChart(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesChartDaily(egovframework.konet.user.model.ClosingDTO dto) throws Exception { return mapper.selectSalesChartDaily(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectShipoutUploadHist(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutUploadHist(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectShipoutUploadDtl(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectShipoutUploadDtl(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutSrcFiles() throws Exception { return mapper.selectShipoutSrcFiles(); }

	// ===== 매출(판매) 확정내역 — 출고장 제공 엑셀 업로드 저장 (TBL_SALES_MST) =====
	@Override public int markSalesHistory(egovframework.konet.user.model.SalesDTO dto) throws Exception { return mapper.markSalesHistory(dto); }
	@Override public int getSalesNextJobSeq(egovframework.konet.user.model.SalesDTO dto) throws Exception { return mapper.getSalesNextJobSeq(dto); }
	@Override public int insertSalesMst(egovframework.konet.user.model.SalesDTO dto) throws Exception { return mapper.insertSalesMst(dto); }
	@Override public java.util.List<egovframework.konet.user.model.SalesDTO> selectSalesMst(egovframework.konet.user.model.SalesDTO dto) throws Exception { return mapper.selectSalesMst(dto); }
	@Override public java.util.List<egovframework.konet.user.model.SalesDTO> selectSalesSrcFiles() throws Exception { return mapper.selectSalesSrcFiles(); }

	/* 출고장 정정(2026-07-27) — 배치키가 (DLV_DT + DC_NM) 이라 이름 변경 = 그 배치를 옮기는 것.
	     옮겨갈 이름으로 '같은 납품일자에 이미 활성배치'가 있으면 정정하면 안 된다(활성배치가 둘 → 매출 이중계상).
	     그때는 -1 을 돌려 화면이 "이미 그 출고장 자료가 있다"고 안내하게 한다. */
	@Override public int renameSalesDc(egovframework.konet.user.model.SalesDTO dto) throws Exception {
		if (mapper.countSalesDcConflict(dto) > 0) return -1;
		return mapper.updateSalesDcNm(dto);
	}
	@Override public int mergeSalepriceFromSales(egovframework.konet.user.model.SalesDTO dto) throws Exception { return mapper.mergeSalepriceFromSales(dto); }

	// ===== 거래처 마스터 (TBL_VENDOR_MST) =====
	@Override public java.util.List<egovframework.konet.user.model.VendorDTO> selectVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception { return mapper.selectVendorMst(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectVendorTrxSum(egovframework.konet.user.model.VendorDTO dto) throws Exception { return mapper.selectVendorTrxSum(dto); }
	@Override public int vendorDupChk(egovframework.konet.user.model.VendorDTO dto) throws Exception { return mapper.vendorDupChk(dto); }
	@Override public int insertVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception { return mapper.insertVendorMst(dto); }
	@Override public int updateVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception { return mapper.updateVendorMst(dto); }
	@Override public int updateVendorEmail(egovframework.konet.user.model.VendorDTO dto) throws Exception { return mapper.updateVendorEmail(dto); }
	@Override public int deleteVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception { return mapper.deleteVendorMst(dto); }
	@Override public int mergeVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception { return mapper.mergeVendorMst(dto); }
	@Override public java.util.List<egovframework.konet.user.model.BiziDTO> selectBiziMst() throws Exception { return mapper.selectBiziMst(); }
	@Override public java.util.List<java.util.Map<String,Object>> selectBizZoneHist(egovframework.konet.user.model.ShipoutDTO dto) throws Exception { return mapper.selectBizZoneHist(dto); }   // 통상 출고장 이력(2026-09-16)
	@Override public int insertBiziIfAbsent(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.insertBiziIfAbsent(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectBiziNoAddr(java.util.Map<String,Object> p) throws Exception { return mapper.selectBiziNoAddr(p); }
	@Override public int updateBiziMst(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.updateBiziMst(dto); }
	@Override public int updateBiziParcel(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.updateBiziParcel(dto); }
	@Override public int updateBiziMatch(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.updateBiziMatch(dto); }
	@Override public int biziMatchNextNo(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.biziMatchNextNo(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectParcelOutList(java.util.Map<String,Object> p) throws Exception { return mapper.selectParcelOutList(p); }
	@Override public int deleteBiziMst(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.deleteBiziMst(dto); }
	@Override public java.util.List<egovframework.konet.user.model.BiziDTO> selectBiziList(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.selectBiziList(dto); }
	@Override public int biziDupChk(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.biziDupChk(dto); }
	@Override public int insertBizi(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.insertBizi(dto); }
	@Override public int updateBizi(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.updateBizi(dto); }
	@Override public int deleteBizi(egovframework.konet.user.model.BiziDTO dto) throws Exception { return mapper.deleteBizi(dto); }
	/* ===== 정산 월 마감 (2026-09-16 P2-g) =====
	   · 수기 장부 메서드 12개(Receive·Payment)·guardSettleClosed(확정 월 저장 차단)·nextYm(다음달 이월) 은 삭제했다 — 실사용 0.
	   · 확정은 «막는 장치»가 아니라 «굳히는 장치»다 : RCV 확정 때 그 달의 거래처별 이월·매출·수금을 TBL_RECEIVE_MST 에 스냅샷으로 남기고,
	     전표는 그대로 고쳐진다(수금·판매 등록 화면이 확인창만 띄운다 — 사용자 방침 「메시지 처리」).
	   · 스냅샷 원천 = selectCustBalance(채권·채무 화면과 같은 4갈래 UNION)를 **자바에서 접는다** — 같은 계산을 SQL 로 한 벌 더 두면 화면 잔액과 어긋난다.
	     이월 = 그 달 이전 (매출−매출할인−수금) 누계 · 매출 = 그 달 (매출−매출할인) · 수금 = 그 달 수금. 셋 다 0 인 거래처는 안 남긴다. */
	@Override public egovframework.konet.user.model.SettleCloseDTO selectSettleClose(String settleGb, String ym) throws Exception {
		egovframework.konet.user.model.SettleCloseDTO d = new egovframework.konet.user.model.SettleCloseDTO();
		d.setSettleGb(settleGb); d.setCloseYm(ym);
		return mapper.selectSettleClose(d);
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectSettleCloseList(String settleGb, String compCd) throws Exception {
		egovframework.konet.user.model.SettleCloseDTO d = new egovframework.konet.user.model.SettleCloseDTO();
		d.setSettleGb(settleGb); d.setCompCd(compCd);
		return mapper.selectSettleCloseList(d);
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectRcvSnapshot(String ym, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("rcvYm", ym == null ? "" : ym.replace("-", "")); p.put("compCd", compCd);
		return mapper.selectRcvSnapshot(p);
	}
	@Override public int confirmSettleClose(String settleGb, String ym, String user, String ip, String compCd) throws Exception {
		String y = ym.replace("-", "");
		if ("RCV".equals(settleGb)) {
			egovframework.konet.user.model.SettleTrxDTO q = new egovframework.konet.user.model.SettleTrxDTO();
			q.setCompCd(compCd);
			java.util.List<java.util.Map<String,Object>> rows = mapper.selectCustBalance(q);
			java.util.Map<String,double[]> acc = new java.util.LinkedHashMap<String,double[]>();   // custCd → [이월, 매출, 수금]
			java.util.Map<String,String> nm = new java.util.HashMap<String,String>();
			for (java.util.Map<String,Object> r : rows) {
				String cd = scStr(r.get("custCd")), rym = scStr(r.get("ym"));
				if (cd.isEmpty() || rym.isEmpty() || rym.compareTo(y) > 0) continue;   // 기준월 이후는 아직 안 일어난 일(화면 cbFold 와 같은 규칙)
				double sale = scNum(r.get("saleAmt")) - scNum(r.get("saleDcAmt")), rcv = scNum(r.get("rcvAmt"));
				double[] a = acc.get(cd);
				if (a == null) { a = new double[3]; acc.put(cd, a); nm.put(cd, scStr(r.get("custNm"))); }
				if (rym.equals(y)) { a[1] += sale; a[2] += rcv; } else { a[0] += sale - rcv; }
			}
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("rcvYm", y); p.put("compCd", compCd);
			mapper.deleteRcvSnapshot(p);            // 다시 확정하면 그 달 스냅샷은 통째로 새로 쓴다
			for (java.util.Map.Entry<String,double[]> e : acc.entrySet()) {
				double[] a = e.getValue();
				if (Math.round(a[0]) == 0 && Math.round(a[1]) == 0 && Math.round(a[2]) == 0) continue;
				java.util.Map<String,Object> s = new java.util.HashMap<String,Object>();
				s.put("rcvYm", y); s.put("compCd", compCd); s.put("bizCd", e.getKey()); s.put("bizNm", nm.get(e.getKey()));
				s.put("prevAmt", Math.round(a[0])); s.put("salesAmt", Math.round(a[1])); s.put("collectAmt", Math.round(a[2]));
				s.put("regUser", user); s.put("regIp", ip);
				mapper.insertRcvSnapshot(s);
			}
		}
		egovframework.konet.user.model.SettleCloseDTO d = new egovframework.konet.user.model.SettleCloseDTO();
		d.setSettleGb(settleGb); d.setCloseYm(y); d.setConfirmUser(user); d.setCompCd(compCd);
		return mapper.confirmSettleClose(d);
	}
	@Override public int cancelSettleClose(String settleGb, String ym, String user, String compCd) throws Exception {
		egovframework.konet.user.model.SettleCloseDTO d = new egovframework.konet.user.model.SettleCloseDTO();
		d.setSettleGb(settleGb); d.setCloseYm(ym); d.setUpdUser(user); d.setCompCd(compCd);
		return mapper.cancelSettleClose(d);
	}
	private static String scStr(Object o) { return o == null ? "" : String.valueOf(o).trim(); }
	private static double scNum(Object o) {
		if (o == null) return 0; if (o instanceof Number) return ((Number) o).doubleValue();
		try { return Double.parseDouble(String.valueOf(o).replace(",", "")); } catch (Exception e) { return 0; }
	}

	@Override public java.util.List<egovframework.konet.user.model.ProdDTO> selectProdList(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.selectProdList(dto); }
	@Override public java.util.Map<String,Object> countProdCd(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.countProdCd(dto); }
	@Override public int insertProd(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.insertProd(dto); }
	/* ★새 상품코드 = 지난 출고 바로 붙이기 (2026-11-22 사용자 「새 상품코드를 등록할 때 지난 출고를 바로 붙이도록」)
	     출고(발주현황표·정산서)가 먼저 올라오고 상품코드를 나중에 등록하면, 그 줄들은 우리 상품을 못 찾아(PROD_SEQ NULL) 재고에서 빠져 있다가
	     다음 [출고반영 재집계] 때에야 붙는다. 그 사이에 재고를 맞추면 조정의 「전」에 지난 출고가 없어, 나중에 붙으면서 재고가 그만큼 줄었다
	     (실측 1000731160 : 09-15 10:23:34 상품 등록 → 10:24:49 조정 「전 0 → 7」 → 재집계 뒤 08-17 출고 1 이 붙어 6 → 10-27 다시 조정).
	   ⇒ 등록한 그 자리에서 ①그 코드 줄만 채우고(resolve*ProdByCd) ②그 코드가 든 납기일자의 원장을 다시 만든다(매칭코드를 붙일 때와 같은 extLedgerResync).
	   · 붙일 줄이 없으면(대부분의 새 코드) UPDATE 두 번으로 끝난다. · 마감 확정월은 extLedgerResync 가 건너뛴다(재집계와 같은 규칙).
	   · 실패해도 상품 등록은 그대로다(로그만) — [출고반영 재집계]로 복구된다.
	   · 돌려주는 값 = 다시 만든 납기일자 수(살아 있는 줄 기준 — 지나간 차수(N) 줄만 채워졌으면 0). 화면이 「지난 출고 n일치를 재고에 반영」으로 알린다. */
	@Override public int attachPastOutToNewProd(String compCd, java.util.Collection<String> prodCds, String user, String ip) {
		if (prodCds == null || prodCds.isEmpty()) return 0;
		java.util.TreeSet<String> ship = new java.util.TreeSet<String>(), sales = new java.util.TreeSet<String>(), all = new java.util.TreeSet<String>();
		try {
			for (String c : prodCds) {
				String cd = c == null ? "" : c.trim(); if (cd.isEmpty()) continue;
				egovframework.konet.user.model.ProdXrefDTO f = new egovframework.konet.user.model.ProdXrefDTO();
				f.setCompCd(compCd); f.setExtItemCd(cd);
				if (mapper.resolveShipoutProdByCd(f) + mapper.resolveSalesProdByCd(f) <= 0) continue;
				java.util.List<String> a = mapper.selectShipoutDatesByExtCd(f), b = mapper.selectSalesDatesByExtCd(f);
				if (a != null) for (String d : a) if (d != null) { ship.add(d); all.add(d.replace("-", "").trim()); }
				if (b != null) for (String d : b) if (d != null) { sales.add(d); all.add(d.replace("-", "").trim()); }
			}
			if (!all.isEmpty()) extLedgerResync(ship, sales, user, ip);
		} catch (Exception e) {
			LOGGER.error(" 새 상품코드 지난 출고 붙이기 WARN : " + e.getMessage());
		}
		return all.size();
	}
	@Override public int updateProd(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.updateProd(dto); }
	@Override public java.util.Map<String,Object> selectProdInPriceBySeq(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.selectProdInPriceBySeq(dto); }
	@Override public int updateSubProdInPrice(java.util.Map<String,Object> p) throws Exception { return mapper.updateSubProdInPrice(p); }
	@Override public int deleteProd(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.deleteProd(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ProdDTO> selectProdDeletedList(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.selectProdDeletedList(dto); }
	@Override public int restoreProd(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.restoreProd(dto); }
	@Override public int stopProd(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.stopProd(dto); }
	@Override public int unstopProd(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.unstopProd(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ProdDTO> selectStoppedAmong(java.util.Map<String,Object> p) throws Exception { return mapper.selectStoppedAmong(p); }
	@Override public egovframework.konet.user.model.ProdDTO selectProdStopById(java.util.Map<String,Object> p) throws Exception { return mapper.selectProdStopById(p); }

	@Override public int countProdRelated(egovframework.konet.user.model.ProdDTO dto) throws Exception { return mapper.countProdRelated(dto); }

	/* ===== 매입가 이력 : 등록 시 마스터(IN_PRICE) 동기화 ===== */
	@Override public java.util.List<egovframework.konet.user.model.ProdInpriceDTO> selectInpriceList(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception { return mapper.selectInpriceList(dto); }
	/* ── 정산 그래프 «월별» 합계 (2026-10-07 사용자 「월별은 서버에서 합계로 바꿔줘」) ──
	   종전엔 화면이 정산서를 한 줄씩 다 받아(1~10월 = 30,588줄 · 약 14MB) 달별로 더했다. 여기서 같은 계산을 해 (달 · 출고장) 묶음 합계만 보낸다.
	   ★계산 규칙은 화면(logi-oh.js)의 _spLoadInPrice · _spPriceOf · sgRender 와 «한 줄도 다르지 않게» 옮겼다 — 고치면 두 곳을 같이 고칠 것.
	     · 매입단가 = 품목코드를 주코드로 풀고(매칭코드 → 연결코드 차례, 먼저 잡힌 것), 그 주코드의 매입가 이력 중 납품일자 이하 최신 적용일 값.
	       이력이 없으면 상품 마스터의 매입가(주코드 → 원래 코드 차례). 어디에도 없으면 원가 없음(noCost).
	     · 매입원가 = 입고량 × 매입단가 · 반품 = 입고량 음수인 줄.
	     · 출고장 묶음(오산센터 등)은 화면 규칙(_ohDcGrp)이라 여기서는 출고장 코드·이름을 그대로 주고 화면이 묶는다.
	     · 납품일자가 빈 줄은 달 칸(ym)을 비워 보낸다 — 화면은 그 줄을 달별에서는 빼고 행수·반품·출고장별에는 넣는다(종전과 같다).
	   직접판매(판매전표)는 줄 수가 적어 종전대로 화면이 따로 받아 더한다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectSettleChartMonth(String compCd, String fromDt, String toDt) throws Exception {
		egovframework.konet.user.model.ProdDTO pq = new egovframework.konet.user.model.ProdDTO(); pq.setCompCd(compCd);
		egovframework.konet.user.model.ExtItemDTO eq = new egovframework.konet.user.model.ExtItemDTO(); eq.setCompCd(compCd);
		egovframework.konet.user.model.ProdXrefDTO xq = new egovframework.konet.user.model.ProdXrefDTO(); xq.setCompCd(compCd);
		egovframework.konet.user.model.ProdInpriceDTO hq = new egovframework.konet.user.model.ProdInpriceDTO(); hq.setCompCd(compCd);
		egovframework.konet.user.model.SalesDTO sq = new egovframework.konet.user.model.SalesDTO();
		sq.setCompCd(compCd); sq.setDlvDtFrom(fromDt); sq.setDlvDtTo(toDt); sq.setItemCd("");
		return settleChartMonthAgg(mapper.selectProdList(pq), mapper.selectExtItemList(eq), mapper.selectXrefList(xq),
		                           mapper.selectInpriceHstAll(hq), mapper.selectSalesMst(sq));
	}
	/** 위 계산의 몸통 — DB 없이도 같은 자료로 화면 계산과 맞춰 볼 수 있게 따로 둔다(읽기 전용 대조에 쓴다) */
	public static java.util.List<java.util.Map<String,Object>> settleChartMonthAgg(
			java.util.List<egovframework.konet.user.model.ProdDTO> prods, java.util.List<egovframework.konet.user.model.ExtItemDTO> exts,
			java.util.List<egovframework.konet.user.model.ProdXrefDTO> xrefs, java.util.List<egovframework.konet.user.model.ProdInpriceDTO> hsts,
			java.util.List<egovframework.konet.user.model.SalesDTO> rows) {
		/* 상품 마스터 매입가 — 같은 코드가 여러 번이면 나중 것(화면과 같다) */
		java.util.Map<String,Double> master = new java.util.HashMap<String,Double>();
		if (prods != null) for (egovframework.konet.user.model.ProdDTO o : prods) {
			String c = scStr(o.getProdCd()); if (c.isEmpty()) continue;
			master.put(c, o.getInPrice());
		}
		/* 매칭코드 → 주코드, 그다음 연결코드 → 주코드 (먼저 잡힌 것을 둔다) */
		java.util.Map<String,String> alias = new java.util.HashMap<String,String>();
		if (exts != null) for (egovframework.konet.user.model.ExtItemDTO o : exts) {
			String e = scStr(o.getExtItemCd()), p = scStr(o.getProdCd());
			if (!e.isEmpty() && !p.isEmpty() && !alias.containsKey(e)) alias.put(e, p);
		}
		if (xrefs != null) for (egovframework.konet.user.model.ProdXrefDTO o : xrefs) {
			String e = scStr(o.getExtItemCd()), p = scStr(o.getProdCd());
			if (!e.isEmpty() && !p.isEmpty() && !alias.containsKey(e)) alias.put(e, p);
		}
		/* 매입가 이력 — 품목별 (적용일 8자리, 단가), 적용일 차례 */
		java.util.Map<String,java.util.List<Object[]>> hst = new java.util.HashMap<String,java.util.List<Object[]>>();
		if (hsts != null) for (egovframework.konet.user.model.ProdInpriceDTO o : hsts) {
			String c = scStr(o.getProdCd()), d = (o.getApplyDt() == null ? "" : o.getApplyDt()).replace("-", "");
			if (c.isEmpty() || d.length() != 8 || o.getInPrice() == null) continue;
			java.util.List<Object[]> l = hst.get(c); if (l == null) { l = new java.util.ArrayList<Object[]>(); hst.put(c, l); }
			l.add(new Object[]{ d, o.getInPrice() });
		}
		for (java.util.List<Object[]> l : hst.values()) {
			java.util.Collections.sort(l, new java.util.Comparator<Object[]>() { public int compare(Object[] a, Object[] b) { return ((String) a[0]).compareTo((String) b[0]); } });
		}
		java.util.LinkedHashMap<String,java.util.Map<String,Object>> out = new java.util.LinkedHashMap<String,java.util.Map<String,Object>>();
		if (rows != null) for (egovframework.konet.user.model.SalesDTO r : rows) {
			String dlv = r.getDlvDt() == null ? "" : r.getDlvDt();
			String d = dlv.replace("-", "").trim();
			String ym = d.isEmpty() ? "" : d.substring(0, Math.min(6, d.length()));
			String dcCd = r.getDcCd() == null ? "" : r.getDcCd(), dcNm = r.getDcNm() == null ? "" : r.getDcNm();
			double q = r.getOutQty() == null ? 0d : r.getOutQty().doubleValue(), a = r.getSaleAmt() == null ? 0d : r.getSaleAmt().doubleValue();
			if (Double.isNaN(q)) q = 0d; if (Double.isNaN(a)) a = 0d;
			/* 매입단가 — 화면 _spPriceOf 와 같은 차례 */
			String c = scStr(r.getItemCd()); String main = alias.get(c); if (main == null || main.isEmpty()) main = c;
			String dt = dlv.replace("-", "");
			Double pc = null;
			java.util.List<Object[]> L = hst.get(main);
			if (L != null && !L.isEmpty() && dt.length() == 8) {
				Object[] hit = null;
				for (Object[] h : L) { if (((String) h[0]).compareTo(dt) <= 0) hit = h; else break; }
				if (hit != null && !((Double) hit[1]).isNaN()) pc = (Double) hit[1];
			}
			if (pc == null) { Double v = master.get(main); if (v == null) v = master.get(c); if (v != null && !v.isNaN()) pc = v; }
			String key = ym + "\u0001" + dcCd + "\u0001" + dcNm;
			java.util.Map<String,Object> g = out.get(key);
			if (g == null) {
				g = new java.util.LinkedHashMap<String,Object>();
				g.put("ym", ym); g.put("dcCd", dcCd); g.put("dcNm", dcNm);
				g.put("n", Integer.valueOf(0)); g.put("amt", Double.valueOf(0)); g.put("cost", Double.valueOf(0));
				g.put("noCost", Integer.valueOf(0)); g.put("retN", Integer.valueOf(0)); g.put("retAmt", Double.valueOf(0));
				out.put(key, g);
			}
			g.put("n", Integer.valueOf((Integer) g.get("n") + 1));
			g.put("amt", Double.valueOf((Double) g.get("amt") + a));
			if (pc == null) g.put("noCost", Integer.valueOf((Integer) g.get("noCost") + 1));
			else g.put("cost", Double.valueOf((Double) g.get("cost") + q * pc.doubleValue()));
			if (q < 0) { g.put("retN", Integer.valueOf((Integer) g.get("retN") + 1)); g.put("retAmt", Double.valueOf((Double) g.get("retAmt") + a)); }
		}
		return new java.util.ArrayList<java.util.Map<String,Object>>(out.values());
	}
	@Override public java.util.List<egovframework.konet.user.model.ProdInpriceDTO> selectInpriceHstAll(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception { return mapper.selectInpriceHstAll(dto); }   // 정산실적 시점 단가(2026-09-16)
	@Override public int insertInprice(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception {
		int n = mapper.insertInprice(dto);
		mapper.syncProdInPrice(dto);   // TBL_PROD_MST.IN_PRICE ← 새 매입단가
		return n;
	}
	@Override public int deleteInprice(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception { return mapper.deleteInprice(dto); }

	/* ===== 거래처별 품목 표기(교차참조) — TBL_PROD_XREF (2026-08-01) =====================
	   코네트 품목은 하나, 거래처 요청 표기는 이 표에 N건. 가상코드를 만들지 않는다. */
	@Override public java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectXrefList(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception { return mapper.selectXrefList(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectUnmappedItems(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception { return mapper.selectUnmappedItems(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectXrefCandidates(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception { return mapper.selectXrefCandidates(dto); }
	@Override public int confirmXref(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception { return mapper.confirmXref(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectXrefAudit(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception { return mapper.selectXrefAudit(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectXrefNames(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception { return mapper.selectXrefNames(dto); }
	@Override public java.util.List<egovframework.konet.user.model.ExtItemDTO> selectSubCodesAmong(java.util.Map<String,Object> param) throws Exception { return mapper.selectSubCodesAmong(param); }

	/* 등록/수정 — 저장만 하고 끝내면 안 된다.
	   ★매핑을 뒤늦게 걸면 그동안 PROD_SEQ 가 비어 재고에서 빠져 있던 출고분이 남는다.
	     저장 직후 resolve* 로 과거분을 소급으로 채우고, 그 품목이 걸린 출고일자만 골라
	     원장을 다시 만든다. 이 한 걸음이 빠지면 '연결했는데 재고가 그대로'가 된다.
	   ★재고 재동기화 실패가 매핑 저장을 롤백하지 않도록 별도 try — 실패해도 매핑은 남고
	     [재고 재집계] 버튼으로 복구할 수 있다. */
	@Override public int saveXref(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception {
		if ("Y".equals(dto.getMainYn())) mapper.clearXrefMain(dto);   // 그 거래처의 대표 표기는 하나
		int n = (dto.getXrefSeq() == null) ? mapper.insertXref(dto) : mapper.updateXref(dto);

		// 소급 반영 — 이 품목으로 해석되지 않은 과거 업로드분을 채운다
		egovframework.konet.user.model.ProdXrefDTO f = new egovframework.konet.user.model.ProdXrefDTO();
		f.setCompCd(dto.getCompCd());
		f.setProdSeq(dto.getProdSeq());
		int back = mapper.resolveShipoutProd(f) + mapper.resolveSalesProd(f);

		if (back > 0) {
			try {
				java.util.List<String> ds = mapper.selectShipoutDatesByProd(f);
				if (ds != null) for (String d : ds) syncShipoutLedgerDate(d, dto.getRegUser(), dto.getRegIp());
				recalcStockMstAll(dto.getRegUser(), dto.getRegIp());
			} catch (Exception se) {
				LOGGER.error(" saveXref 재고 소급반영 WARN : " + se.getMessage());
			}
		}
		return n;
	}

	/* ★잘못 연결했을 때 되돌리기 (2026-08-01 — 사용자 질문 "잘못 연결하면 어떻게 고치나요")
	     매핑만 지우면 반쪽이다. 그 코드로 이미 채워진 행의 PROD_SEQ 가 남아 있어
	     **엉뚱한 품목의 재고가 그대로 굳는다**. 그래서 지운 뒤에
	       ① 그 코드로 채워진 출고·정산 행을 NULL 로 되돌리고
	       ② 다시 해석한다(다른 매핑이나 코드 직결로 잡힐 수 있다)
	       ③ 그 코드가 나갔던 출고일자만 골라 재고를 다시 만든다
	     ★출고일자는 되돌리기 '전에' 받아 둔다 — PROD_SEQ 를 비운 뒤에는 찾을 수 없다.
	     ★재고 재생성 실패가 삭제를 롤백하지 않도록 별도 try(로그만) — 실패해도 [재고 재집계]로 복구된다. */
	@Override public int deleteXref(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception {
		egovframework.konet.user.model.ProdXrefDTO cur = mapper.selectXrefById(dto);   // 무엇을 지우는지 먼저 확보
		int n = mapper.deleteXref(dto);
		if (cur == null || cur.getExtItemCd() == null || cur.getExtItemCd().trim().isEmpty()) return n;

		egovframework.konet.user.model.ProdXrefDTO f = new egovframework.konet.user.model.ProdXrefDTO();
		f.setCompCd(dto.getCompCd());
		f.setExtItemCd(cur.getExtItemCd());
		java.util.List<String> ds = mapper.selectShipoutDatesByExtCd(f);   // ★비우기 전에 날짜 확보
		mapper.clearShipoutProdByExtCd(f);
		mapper.clearSalesProdByExtCd(f);

		egovframework.konet.user.model.ProdXrefDTO all = new egovframework.konet.user.model.ProdXrefDTO();
		all.setCompCd(dto.getCompCd());
		resolveShipoutProd(all);   // 남은 매핑·코드 직결로 다시 해석 (없으면 미매핑으로 남는다)
		resolveSalesProd(all);

		try {
			if (ds != null) for (String d : ds) syncShipoutLedgerDate(d, dto.getUpdUser(), dto.getUpdIp());
			if (ds != null && !ds.isEmpty()) recalcStockMstAll(dto.getUpdUser(), dto.getUpdIp());
		} catch (Exception se) {
			LOGGER.error(" deleteXref 재고 되돌리기 WARN : " + se.getMessage());
		}
		return n;
	}

	/* 업로드 자료의 '우리 품목' 해석 — 반드시 3패스, 순서가 중요하다. (2026-08-01 통보대장 추가)
	     1차 XREF 매핑   : 사람이 확정한 연결 (품목코드(매핑)·업로드 미리보기의 [연결])
	     2차 통보품목대장 : 거래처 통보를 받아 두면서 우리 상품코드를 미리 골라 둔 것
	     3차 코드 직결   : 거래처가 우리와 같은 코드로 보내는 품목(대다수) — 종전 동작과 동일
	   ★사람이 지정한 것(1·2차)이 먼저다. 직결을 먼저 돌리면 거래처 코드가 우연히 우리 코드와
	     같을 때 지정한 연결을 덮어쓴다. 1차가 2차보다 먼저인 이유 = 잘못 이어진 통보분을
	     XREF 에서 고쳤을 때 그 수정이 이겨야 하기 때문.
	   ★셋 다 못 찾으면 PROD_CD 가 NULL 로 남는다 = 미매핑 → 재고에서 빠진다(보류).
	     즉 **통보대장에 골라 둔 것이 없으면 종전과 완전히 같은 결과**이고,
	     품목코드(매핑)·[연결] 흐름이 그대로 필요하다(2026-08-01 사용자 확정). */
	/* ★[2026-09-13] 2차와 3차 사이에 «추가 매칭코드»(ADD_ITEM_CD) 패스 — 삼성이 옛 코드로 발주해도 주코드로 잡는다.
	     매칭코드(2차)가 먼저라 기존 매칭이 이기고, 코드 직결(3차)보다는 먼저라 옛 코드가 상품마스터에 있어도 주코드로 간다. */
	@Override public int resolveShipoutProd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception {
		return mapper.resolveShipoutProd(dto) + mapper.resolveShipoutProdExt(dto) + mapper.resolveShipoutProdAdd(dto)
		     + mapper.resolveShipoutProdDirect(dto);
	}
	@Override public int resolveSalesProd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception {
		return mapper.resolveSalesProd(dto) + mapper.resolveSalesProdExt(dto) + mapper.resolveSalesProdAdd(dto)
		     + mapper.resolveSalesProdDirect(dto);
	}

	/* ===== 거래처 통보품목 — TBL_EXT_ITEM_MST (2026-08-01) =====
	   거래처가 미리 통보한 코드·품명을 원문 그대로 받아 두는 접수대장.
	   ★여기서 우리 품목과 잇지 않는다 — 매핑 방식은 추후 결정. 그래서 resolve*·재고 재집계를 부르지 않는다
	     (부르면 안 된다. 이 표는 업로드 해석 경로에 아직 끼어 있지 않다). */
	@Override public java.util.List<egovframework.konet.user.model.ExtItemDTO> selectExtItemList(egovframework.konet.user.model.ExtItemDTO dto) throws Exception { return mapper.selectExtItemList(dto); }
	@Override public int countExtItemCd(egovframework.konet.user.model.ExtItemDTO dto) throws Exception { return mapper.countExtItemCd(dto); }
	@Override public egovframework.konet.user.model.ExtItemDTO selectExtCodeConflict(egovframework.konet.user.model.ExtItemDTO dto) throws Exception { return mapper.selectExtCodeConflict(dto); }
	@Override public int insertExtItem(egovframework.konet.user.model.ExtItemDTO dto) throws Exception {
		int n = mapper.insertExtItem(dto); extItemRetro(dto); return n;
	}
	@Override public int updateExtItem(egovframework.konet.user.model.ExtItemDTO dto) throws Exception {
		/* ★추가 매칭코드를 바꾸거나 지우면 옛 코드로 잡혀 있던 행부터 되돌린다 (2026-09-13)
		     — 안 하면 옛 코드가 이 주코드에 붙은 채 굳는다(추가 칸을 비워도 재고가 안 돌아온다). */
		egovframework.konet.user.model.ExtItemDTO cur = mapper.selectExtItemById(dto);
		String oldAdd = (cur == null || cur.getAddItemCd() == null) ? "" : cur.getAddItemCd().trim();
		String newAdd = dto.getAddItemCd() == null ? "" : dto.getAddItemCd().trim();
		int n = mapper.updateExtItem(dto);
		if (!oldAdd.isEmpty() && !oldAdd.equalsIgnoreCase(newAdd))
			extCodeUndo(dto.getCompCd(), java.util.Collections.singletonList(oldAdd), dto.getUpdUser(), dto.getUpdIp());
		extItemRetro(dto);
		return n;
	}
	/* ★매칭코드를 지우면 붙여 놨던 것도 되돌린다 (2026-08-06 — deleteXref 와 같은 구조·같은 이유)
	     종전에는 지우기만 해서, 잘못 붙인 코드를 지워도 과거 출고·정산은 그 주코드에 붙은 채 남았다.
	     [출고반영 재집계]로도 안 돌아온다 — resolve* 는 빈 행만 채우고 repoint* 는 매칭코드가 있어야 돈다.
	   ★순서 : 날짜 확보 → 비우기 → 다시 해석(XREF → 남은 매칭코드 → 코드 직결) → 원장 재생성.
	     출고일자는 **비우기 전에** 받아 둔다 — PROD_SEQ 를 지운 뒤에는 그 품목으로 찾을 수 없다.
	   ★상품을 안 고른 줄(prodSeq 없음)은 해석에 쓰인 적이 없으므로 아무것도 되돌릴 게 없다.
	   ★되돌리기 실패가 삭제를 롤백하지 않도록 별도 try — 실패해도 [출고반영 재집계]로 복구된다. */
	@Override public int deleteExtItem(egovframework.konet.user.model.ExtItemDTO dto) throws Exception {
		egovframework.konet.user.model.ExtItemDTO cur = mapper.selectExtItemById(dto);   // 무엇을 지우는지 먼저 확보
		int n = mapper.deleteExtItem(dto);
		if (cur == null || cur.getProdSeq() == null) return n;
		java.util.List<String> codes = new java.util.ArrayList<String>();
		if (cur.getExtItemCd() != null && !cur.getExtItemCd().trim().isEmpty()) codes.add(cur.getExtItemCd().trim());
		/* 추가 매칭코드도 함께 푼다 (2026-09-13) — 그 코드로 잡혀 있던 행도 이 주코드에서 떼어야 한다 */
		if (cur.getAddItemCd() != null && !cur.getAddItemCd().trim().isEmpty()) codes.add(cur.getAddItemCd().trim());
		extCodeUndo(dto.getCompCd(), codes, dto.getUpdUser(), dto.getUpdIp());
		return n;
	}

	/* ★매칭코드를 붙이면 과거 업로드분까지 소급으로 채운다 (saveXref 와 같은 이유·같은 방식)
	     붙이기 전에 들어온 출고·정산 행은 PROD_SEQ 가 비어 재고에서 빠져 있다. 저장만 하고 끝내면
	     "등록했는데 재고가 그대로 · 품목코드(매핑) 화면에 여전히 미매핑으로 남아 있다" 가 된다.
	   ★상품을 안 고른 줄(prodSeq 없음)은 해석에 쓰이지 않으므로 아무 일도 하지 않는다.
	   ★재고 재동기화 실패가 매칭코드 저장을 롤백하지 않도록 별도 try — 실패해도 [재고 재집계]로 복구된다.
	   ★repoint* 도 같이 돈다 (2026-08-06) — resolve* 는 '아직 안 붙은' 행만 채우므로,
	     거래처 코드가 우리 상품마스터에도 있어 3차 직결로 이미 제 코드에 붙어 버린 과거분은
	     매칭코드를 등록해도 안 옮겨졌다. 그 결과 매입은 주코드·출고는 거래처 코드로 갈려
	     재고가 음수로 보였다(1000736040 → 주코드 9904013222 사례). */
	private void extItemRetro(egovframework.konet.user.model.ExtItemDTO dto) throws Exception {
		if (dto == null || dto.getProdSeq() == null) return;
		egovframework.konet.user.model.ProdXrefDTO f = new egovframework.konet.user.model.ProdXrefDTO();
		f.setCompCd(dto.getCompCd());
		f.setProdSeq(dto.getProdSeq());
		int back = mapper.resolveShipoutProdExt(f) + mapper.resolveSalesProdExt(f)
		         + mapper.repointShipoutProdExt(f) + mapper.repointSalesProdExt(f)
		         /* ★추가 매칭코드 (2026-09-13) — 매칭코드 다음 · 코드 직결 전. 같은 상품으로 좁혀서 */
		         + mapper.resolveShipoutProdAdd(f) + mapper.resolveSalesProdAdd(f)
		         + mapper.repointShipoutProdAdd(f) + mapper.repointSalesProdAdd(f);
		if (back <= 0) return;
		String user = dto.getRegUser() != null ? dto.getRegUser() : dto.getUpdUser();   // 수정 경로는 upd* 만 채워져 온다
		String ip   = dto.getRegIp()   != null ? dto.getRegIp()   : dto.getUpdIp();
		/* 정산서 날짜는 이 상품의 매칭코드·추가 매칭코드가 들어 있는 날만 — 위 패스가 옮기는 행은 그 코드들뿐이다 */
		/* ★[2026-11-05 속도] 발주 날짜도 «이 상품의 매칭·추가 코드가 든 날»만 — 상품의 모든 날짜(110일)를 다시 만들어 8~12초 걸리던 것 */
		extLedgerResync(mapper.selectShipoutDatesByExtProd(f), mapper.selectSalesDatesByExtProd(f), user, ip);
	}
	/* ★코드를 «풀었을 때» 되돌리기 — deleteExtItem(품목코드·추가 매칭코드)·updateExtItem(추가 매칭코드를 바꾸거나 지웠을 때)이 같이 쓴다.
	     그 코드로 채워진 출고·정산 행을 비우고 → 다시 해석(XREF → 남은 매칭 → 추가 매칭 → 코드 직결) → 원장 재생성.
	   ★날짜는 **비우기 전에** 받아 둔다 — PROD_SEQ 를 지운 뒤에는 찾을 수 없다. */
	private void extCodeUndo(String compCd, java.util.List<String> codes, String user, String ip) throws Exception {
		if (codes == null || codes.isEmpty()) return;
		java.util.TreeSet<String> ship = new java.util.TreeSet<String>(), sales = new java.util.TreeSet<String>();
		for (String c : codes) {
			egovframework.konet.user.model.ProdXrefDTO f = new egovframework.konet.user.model.ProdXrefDTO();
			f.setCompCd(compCd);
			f.setExtItemCd(c);
			java.util.List<String> a = mapper.selectShipoutDatesByExtCd(f);   // ★비우기 전에 날짜 확보
			java.util.List<String> b = mapper.selectSalesDatesByExtCd(f);
			if (a != null) ship.addAll(a);
			if (b != null) sales.addAll(b);
			mapper.clearShipoutProdByExtCd(f);
			mapper.clearSalesProdByExtCd(f);
		}
		egovframework.konet.user.model.ProdXrefDTO all = new egovframework.konet.user.model.ProdXrefDTO();
		all.setCompCd(compCd);
		resolveShipoutProd(all);   // 남은 매핑으로 다시 해석 (없으면 미매핑으로 남는다)
		resolveSalesProd(all);
		extLedgerResync(ship, sales, user, ip);
	}
	/* ★매칭코드를 붙이거나 풀면 «정산서 원장»까지 다시 만든다 (2026-09-13)
	     재고의 원천은 정산서(REF_GB='SALES')다 — SHIPOUT_LEDGER_ON=false 라 syncShipoutLedgerDate 는 아무 일도 안 한다.
	     종전에는 발주현황표 날짜만 다시 만들어, 매칭코드를 붙여도 정산서 원장이 옛 코드에 남아
	     [출고반영 재집계]를 눌러야 주코드로 옮겨졌다. 날짜 단위 삭제+재생성이라 옛 코드 몫도 함께 걷힌다.
	   ★실패해도 저장·삭제는 롤백하지 않는다(로그만) — [재고 재집계]로 복구된다. */
	/* ★[2026-11-05 속도] 날짜마다 돌던 것(발주 날짜 3번 · 정산 날짜 6번 왕복, 250일이면 30초)을 날짜 목록으로 한 번에.
	     한 날짜의 일 순서(syncShipoutLedgerDate · syncSalesLedgerCore)는 그대로 — 발주 원장 걷기 → 정산 원장 걷고 다시 만들기 → 발주 원장 다시 만들기
	     (insertShipoutLedger 는 정산서가 있는 날엔 토더 줄만 넣는다 — SQL 의 NOT EXISTS) → 현재고 재집계 한 번. 마감 확정월은 목록을 한 번만 읽어 뺀다.
	     SQL Server 파라미터 한도(2,100) 때문에 500일씩 끊는다. */
	private void extLedgerResync(java.util.Collection<String> shipDts, java.util.Collection<String> salesDts, String user, String ip) {
		try {
			java.util.HashSet<String> closed = new java.util.HashSet<String>();
			java.util.List<String> cl = mapper.selectClosedYmList(); if (cl != null) closed.addAll(cl);
			java.util.TreeSet<String> sales = new java.util.TreeSet<String>(), all = new java.util.TreeSet<String>();
			if (salesDts != null) for (String d : salesDts) { String x = d == null ? "" : d.replace("-", "").trim(); if (x.length() >= 8 && !closed.contains(x.substring(0, 6))) { sales.add(x); all.add(x); } }
			if (shipDts  != null) for (String d : shipDts)  { String x = d == null ? "" : d.replace("-", "").trim(); if (x.length() >= 8 && !closed.contains(x.substring(0, 6))) all.add(x); }
			if (all.isEmpty()) return;
			dayCloseEnsure();                      // 출고 일마감 표(2026-12-14)
			for (java.util.List<String> part : ledgerChunks(all)) { mapper.deleteShipoutLedger(ledgerDts(part, user, ip)); }
			for (java.util.List<String> part : ledgerChunks(sales)) { egovframework.konet.user.model.StockLedgerDTO d = ledgerDts(part, user, ip); mapper.deleteSalesLedger(d); mapper.insertSalesLedger(d); }
			if (SHIPOUT_LEDGER_ON) for (java.util.List<String> part : ledgerChunks(all)) { mapper.insertShipoutLedger(ledgerDts(part, user, ip)); }
			recalcStockMstAll(user, ip);
		} catch (Exception se) {
			LOGGER.error(" 매칭코드 재고 재동기화 WARN : " + se.getMessage());
		}
	}
	private static java.util.List<java.util.List<String>> ledgerChunks(java.util.Collection<String> dts) {
		java.util.List<java.util.List<String>> out = new java.util.ArrayList<java.util.List<String>>();
		java.util.List<String> cur = null;
		for (String d : dts) { if (cur == null || cur.size() >= 500) { cur = new java.util.ArrayList<String>(); out.add(cur); } cur.add(d); }
		return out;
	}
	private static egovframework.konet.user.model.StockLedgerDTO ledgerDts(java.util.List<String> dts, String user, String ip) {
		egovframework.konet.user.model.StockLedgerDTO d = new egovframework.konet.user.model.StockLedgerDTO();
		d.setTrxDts(dts); d.setRegUser(user); d.setRegIp(ip);
		return d;
	}
	/* 통보서 붙여넣기 — 한 줄씩 MERGE(있으면 갱신·없으면 신규). 한 트랜잭션이라 중간에 실패하면 전부 취소된다. */
	@Override public int mergeExtItems(java.util.List<egovframework.konet.user.model.ExtItemDTO> list) throws Exception {
		if (list == null || list.isEmpty()) return 0;
		int n = 0;
		for (egovframework.konet.user.model.ExtItemDTO d : list) {
			if (d == null || d.getExtItemCd() == null || d.getExtItemCd().trim().isEmpty()) continue;
			n += mapper.mergeExtItem(d);
		}
		return n;
	}

	/* ===== 판매가 이력 : 등록 시 마스터(SALE_PRICE/WHOLE_PRICE) 동기화 ===== */
	@Override public java.util.List<egovframework.konet.user.model.ProdSalepriceDTO> selectSalepriceList(egovframework.konet.user.model.ProdSalepriceDTO dto) throws Exception { return mapper.selectSalepriceList(dto); }
	@Override public int insertSaleprice(egovframework.konet.user.model.ProdSalepriceDTO dto) throws Exception {
		int n = mapper.insertSaleprice(dto);
		// 공통가(판매처 없음)만 마스터 동기화 — 판매처 전용가가 기본가(SALE_PRICE)를 덮으면 안 된다
		if (dto.getVendorCd() == null || dto.getVendorCd().trim().isEmpty())
			mapper.syncProdSalePrice(dto); // TBL_PROD_MST.SALE_PRICE/WHOLE_PRICE ← 새 판매/도매단가
		return n;
	}
	@Override public int deleteSaleprice(egovframework.konet.user.model.ProdSalepriceDTO dto) throws Exception { return mapper.deleteSaleprice(dto); }

	/* ===== 재고 수불 : 원장 입출력 후 현재고(TBL_STOCK_MST) 재집계 ===== */
	@Override public java.util.List<egovframework.konet.user.model.StockLedgerDTO> selectStockLedgerList(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception {
		java.util.List<egovframework.konet.user.model.StockLedgerDTO> rows = mapper.selectStockLedgerList(dto);
		LedgerSalesExt.attach(rows, mapper.selectStockLedgerSalesExt(dto));   // 정산서 출고 줄에도 서브코드별 수량 (2026-12-28)
		return rows;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectStockLedgerInList(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockLedgerInList(p); }
	@Override public egovframework.konet.user.model.StockMstDTO selectStockMst(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception { return mapper.selectStockMst(dto); }
	@Override public int insertStockLedger(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception {
		guardClosed(dto.getTrxDt());   // 마감 확정월 잠금
		int n = mapper.insertStockLedger(dto);
		mapper.recalcStockMst(dto);    // 원장 누계로 현재고 재집계
		return n;
	}
	@Override public int deleteStockLedger(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception {
		guardClosed(dto.getTrxDt());   // 마감 확정월 잠금
		int n = mapper.deleteStockLedger(dto);
		mapper.recalcStockMst(dto);    // 삭제 후에도 현재고 재집계
		return n;
	}
	@Override public java.util.List<egovframework.konet.user.model.StockMstDTO> selectStockMstList(egovframework.konet.user.model.StockMstDTO dto) throws Exception { dayCloseEnsure(); return mapper.selectStockMstList(dto); }
	@Override public java.util.List<egovframework.konet.user.model.StockMstDTO> selectStockQtyMap(egovframework.konet.user.model.StockMstDTO dto) throws Exception { return mapper.selectStockQtyMap(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSettleNoPoDays(java.util.Map<String,Object> p) throws Exception { return mapper.selectSettleNoPoDays(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectStockInByVendor(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockInByVendor(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSettleGap(java.util.Map<String,Object> p) throws Exception { return mapper.selectSettleGap(p); }   // 정산서 누락 조회 (2026-11-24)   // 월별 출고현황 알림 (2026-11-24)
	@Override public java.util.List<java.util.Map<String,Object>> selectSettleGapDetail(java.util.Map<String,Object> p) throws Exception { return mapper.selectSettleGapDetail(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectStockOutByMonth(java.util.Map<String,Object> p) throws Exception { dayCloseEnsure(); return mapper.selectStockOutByMonth(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectStockOutSrcDays(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockOutSrcDays(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectStockOutDetail(java.util.Map<String,Object> p) throws Exception { dayCloseEnsure(); return mapper.selectStockOutDetail(p); }
	@Override public java.util.List<egovframework.konet.user.model.StockLedgerDTO> selectInboundList(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception { return mapper.selectInboundList(dto); }
	/* ══════════════════════════════════════════════════════════════════════════
	 *  발주현황표(SHIPOUT) → 재고원장 연동 종료                        2026-08-19
	 *
	 *  출고 원천을 정산서(TBL_SALES_MST)로 옮겼다. 발주현황표는 이제
	 *  **출고현황을 보는 판**이고, 재고를 만들지 않는다.
	 *
	 *  ★기존 원장행(REF_GB='SHIPOUT')은 지우지 않는다 —
	 *    정산서를 아직 안 올린 과거 기간의 재고가 그대로 유지된다.
	 *    그 날짜에 정산서를 올리면 syncSalesLedger 가 걷어내고 정산서로 바꾼다.
	 *  ★되돌리려면 이 값만 true 로 바꾸면 된다. 호출부는 그대로 두었다.
	 *
	 *  [2026-09-03 되돌림] 다시 true — 정산서가 열흘쯤 늦게 와서 그 사이 재고현황을 볼 수 없었다.
	 *    · 발주현황표 업로드 → 그 출고일자의 O행을 먼저 만든다(예상 출고)
	 *    · 정산서 업로드    → 같은 날의 SHIPOUT 파생행을 걷어내고 정산서로 바꾼다(확정 출고)
	 *    이중 차감 방지 두 겹(syncSalesLedgerCore 의 deleteShipoutLedger + insertShipoutLedger 의
	 *    NOT EXISTS)은 그대로 살아 있어, 켜기만 하면 된다.
	 *  ⚠켠 뒤 <과거 날짜>는 저절로 채워지지 않는다 — 재고현황 [출고반영 재집계] 를 한 번 눌러야 한다.
	 * ════════════════════════════════════════════════════════════════════════ */
	private static final boolean SHIPOUT_LEDGER_ON = true;

	/* (A) 출고(SHIPOUT)→원장 자동연동 : 해당 출고일자 O행을 지우고 활성 SHIPOUT으로 다시 생성. 마감 확정월이면 원장 불변이므로 skip */
	@Override public int syncShipoutLedgerDate(String shpoutDt, String regUser, String regIp) throws Exception {
		if (!SHIPOUT_LEDGER_ON) return 0;          // 연동 종료 — 발주현황표는 재고를 만들지 않는다
		if (shpoutDt == null || shpoutDt.trim().isEmpty()) return 0;
		dayCloseEnsure();                          // 출고 일마감 표(2026-12-14) — insertShipoutLedger 가 본다
		String cym = ym6FromTrx(shpoutDt);
		if (cym != null && mapper.isClosedYm(cym, null) > 0) return 0;   // 마감 확정월 → 원장 건드리지 않음
		egovframework.konet.user.model.StockLedgerDTO d = new egovframework.konet.user.model.StockLedgerDTO();
		d.setTrxDt(shpoutDt); d.setRegUser(regUser); d.setRegIp(regIp);
		mapper.deleteShipoutLedger(d);
		return mapper.insertShipoutLedger(d);
	}
	@Override public int recalcStockMstAll(String regUser, String regIp) throws Exception {
		egovframework.konet.user.model.StockLedgerDTO d = new egovframework.konet.user.model.StockLedgerDTO();
		d.setRegUser(regUser); d.setRegIp(regIp);
		int n = mapper.recalcStockMstAll(d);
		/* ★원장에서 사라진 품목의 캐시 0으로 (2026-08-06)
		   위 MERGE 는 원장에 있는 품목만 갱신한다(WHEN NOT MATCHED BY SOURCE 없음). 매칭코드로
		   출고를 주코드로 옮기면 옛 코드는 원장에서 통째로 빠지는데, 캐시표에는 옛 수량이 그대로 남아
		   점검화면 '④ 재고 음수' 에 유령으로 계속 떴다. 재고현황 화면은 원장 직접 집계라 무관. */
		mapper.zeroOrphanStockMst(d);
		return n;
	}
	/* (A) 화면 버튼: 전체 출고일자를 돌며 원장 O행 재동기화 후 전체 현재고 재집계 (백필 SQL 없이 UI에서 실행) */
	@Override public int rebuildShipoutLedgerAll(String regUser, String regIp) throws Exception {
		int dates = 0;
		/* ★재집계 전에 '우리 품목' 부터 해석한다 (2026-08-01).
		   재고연동이 ITEM_CD 가 아니라 PROD_CD 기준으로 바뀌었으므로, PROD_CD 가 안 채워진
		   자료(배포 이전 업로드분·매핑을 뒤늦게 건 품목)는 재집계해도 재고에 안 잡힌다.
		   파라미터를 비우면 resolve* 의 조건이 모두 열려 전체를 훑는다 → 이 버튼 하나가
		   '해석 + 재집계' 를 다 해 준다(배포 직후 1회 눌러 주면 된다). */
		/* 진행 상황을 게시판(RebuildProgress)에 적어 둔다 — 화면이 폴링해 진짜 진행바를 그린다.
		   가짜 막대를 쓰지 않는 이유 : 여기는 '출고일자 몇 개 중 몇 개' 를 실제로 알고 있다.
		   ★반드시 finally 에서 end() — 안 그러면 다음에 열 때 '진행 중' 으로 남는다. */
		String pk = regUser;
		try {
			egovframework.konet.user.model.ProdXrefDTO all = new egovframework.konet.user.model.ProdXrefDTO();
			egovframework.konet.cmmn.RebuildProgress.set(pk, "품목 해석 중… (거래처 코드 → 우리 품목)", 0, 0);
			resolveShipoutProd(all);
			resolveSalesProd(all);
			/* ★매칭코드를 뒤늦게 등록한 품목 되돌려 붙이기 (2026-08-06)
			   resolve* 는 안 붙은 행만 채운다. 거래처 코드가 우리 상품마스터에도 있어 3차 직결로
			   제 코드에 붙어 버린 과거분은 이 버튼으로만 주코드로 옮겨진다. */
			mapper.repointShipoutProdExt(all);
			mapper.repointSalesProdExt(all);
			mapper.repointShipoutProdAdd(all);   // 추가 매칭코드(2026-09-13) — 매칭코드 되돌려 붙이기 뒤에
			mapper.repointSalesProdAdd(all);

			/* 발주현황표 연동 종료(2026-08-19) — 기존 원장행은 그대로 두고 새로 만들지 않는다.
			   되살리려면 SHIPOUT_LEDGER_ON 만 true 로. */
			/* ★[2026-09-03] 원장 키가 출고일자→납기일자로 바뀌었다. 옛 키로 남은 SHIPOUT 행은 아래 날짜 루프로는 안 지워질 수 있어
			   먼저 통째로 걷는다(마감 확정월 제외). 그 다음 납기일자별로 다시 만든다. */
			if (SHIPOUT_LEDGER_ON) mapper.deleteShipoutLedgerAll(new egovframework.konet.user.model.StockLedgerDTO());
			java.util.List<String> ds = SHIPOUT_LEDGER_ON ? mapper.selectShipoutDates()
			                                              : new java.util.ArrayList<String>();
			int total = ds.size();
			egovframework.konet.cmmn.RebuildProgress.set(pk, "출고 원장 재생성", 0, total);
			if (ds != null) for (String d : ds) {
				syncShipoutLedgerDate(d, regUser, regIp);
				dates++;
				egovframework.konet.cmmn.RebuildProgress.set(pk, "출고 원장 재생성 — " + d, dates, total);
			}

			/* ★정산서 → 원장 재생성 (2026-08-19)
			   출고 원천을 정산서로 옮기는 중이라, 이 버튼이 두 원천을 모두 다시 만든다.
			   정산서가 있는 날짜만 돈다 — 없는 기간은 발주현황표 몫으로 남는다.
			   ※두 원천이 같은 날을 덮으면 그 날 출고가 두 번 빠진다.
			     어느 쪽을 쓸지(D1) 정해지면 여기서 한쪽을 걸러야 한다. */
			java.util.List<String> sds = mapper.selectSalesDates(new egovframework.konet.user.model.StockLedgerDTO());
			int stotal = (sds == null) ? 0 : sds.size();
			if (stotal > 0) {
				int sdone = 0;
				egovframework.konet.cmmn.RebuildProgress.set(pk, "정산서 원장 재생성", 0, stotal);
				for (String d : sds) {
					syncSalesLedgerCore(d, null, regUser, regIp);   // 집계는 루프 끝 recalcStockMstAll 1회
					sdone++;
					egovframework.konet.cmmn.RebuildProgress.set(pk, "정산서 원장 재생성 — " + d, sdone, stotal);
				}
				dates += sdone;
			}
			/* 출고 일마감(2026-12-14) — 판매전표 원장 줄도 마감 상태에 맞춘다(발주·정산 원장은 위에서 다시 만들 때 SQL 조건이 걸렀다) */
			try { mapper.applyDayCloseSaleLedger(new java.util.HashMap<String,Object>()); } catch (Exception de) { LOGGER.error(" 일마감 대기 맞추기 WARN : " + de.getMessage()); }
			egovframework.konet.cmmn.RebuildProgress.set(pk, "현재고 집계 중…", total, total);
			recalcStockMstAll(regUser, regIp);
			return dates;
		} finally {
			egovframework.konet.cmmn.RebuildProgress.end(pk);
		}
	}
	/* ══════════════════════════════════════════════════════════════════════════
	 *  출고 일마감                                                    2026-12-14
	 *  사용자 「출고를 바로 반영하지 말고 해당일자 마감을 통해서 적용(어제까지는 기존대로) · 마감취소 기능도」
	 *
	 *  · 발주현황표·DC·토더·대상·동원·정산서 = 원장을 만드는 SQL(insertShipoutLedger · insertSalesLedger)에 조건(dayCloseOk)이 들어 있다 —
	 *    시작일부터는 TBL_DAY_CLOSE 에 마감된 날만 원장 줄이 생긴다. 그래서 업로드·재집계·매칭코드 재동기화 어느 길로 와도 같은 규칙이다.
	 *  · 판매전표(직접판매) = 저장이 줄을 하나씩 넣으므로 dayClosePendSale 이 마감 안 된 날의 줄을 P(마감 대기)로 내린다.
	 *  · 마감/마감취소 = 표에 줄을 넣고/내리고 그 날짜 원장을 다시 만든다(syncSalesLedgerCore 가 발주·정산 둘 다 걷고 다시 넣는다) → 현재고 재집계.
	 *  ★시작일은 매퍼 조각(dayCloseFrom · dayCloseOk) 한 곳에만 있다. 마감 확정월은 원장 불변이라 마감·취소를 막는다.
	 * ════════════════════════════════════════════════════════════════════════ */
	private static volatile boolean DAY_CLOSE_READY = false;
	/** 표(TBL_DAY_CLOSE)가 없으면 만든다 — 한 번 성공하면 다시 안 부른다. 실패는 기록만(표가 없으면 뒤 SQL 이 사유를 낸다) */
	private void dayCloseEnsure() {
		if (DAY_CLOSE_READY) return;
		try { mapper.ensureDayCloseTable(new java.util.HashMap<String,Object>()); DAY_CLOSE_READY = true; }
		catch (Exception e) { LOGGER.error(" 일마감 표 준비 WARN : " + e.getMessage()); }
	}
	/** 판매전표 원장 줄을 일마감 상태에 맞춘다(마감 안 된 날 = 대기 P · 마감된 날 = Y). 바뀐 줄이 있으면 현재고를 다시 센다.
	 *  ★실패해도 부른 쪽(전표 저장)을 깨지 않는다 — 기록만 남긴다. */
	private void dayClosePendSale(String compCd, String user, String ip) {
		try {
			dayCloseEnsure();
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd);
			if (mapper.applyDayCloseSaleLedger(p) > 0) recalcStockMstAll(user, ip);
		} catch (Exception e) { LOGGER.error(" 일마감 판매전표 대기 처리 WARN : " + e.getMessage()); }
	}
	@Override public String selectDayCloseFrom() throws Exception { return mapper.selectDayCloseFrom(); }
	@Override public java.util.List<java.util.Map<String,Object>> selectDayCloseEvid(java.util.Map<String,Object> p) throws Exception { return mapper.selectDayCloseEvid(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectDayCloseDetail(java.util.Map<String,Object> p) throws Exception { return mapper.selectDayCloseDetail(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectDayCloseList(java.util.Map<String,Object> p) throws Exception {
		dayCloseEnsure();
		return mapper.selectDayCloseList(p);
	}
	/** 마감(C) · 마감취소(X) — ★트랜잭션 : context-transaction.xml 의 trxSaveTx 에 이 메서드를 넣었다(표 줄 + 원장 다시 만들기가 한 묶음) */
	@Override public java.util.Map<String,Object> dayCloseAct(String closeDt, String act, String compCd, String userId, String ip, String remark) throws Exception {
		dayCloseEnsure();
		String dt = closeDt == null ? "" : closeDt.replaceAll("[^0-9]", "");
		if (dt.length() != 8) throw new IllegalStateException("마감할 날짜가 올바르지 않습니다.");
		boolean close = "C".equals(act);
		/* R = 미마감 날 «반영 빼기»(2026-12-14 「오늘 츨고부터인데」) — 일마감을 넣기 전에(또는 옛 코드 서버에서) 이미 원장에 들어간 그 날 출고를 마감 대기로 돌린다. 표 줄은 안 건드리고 원장만 다시 만든다 */
		boolean redo = "R".equals(act);
		if (!close && !redo && !"X".equals(act)) throw new IllegalStateException("처리 구분이 올바르지 않습니다.");
		String from = mapper.selectDayCloseFrom();
		String d10 = dt.substring(0,4) + "-" + dt.substring(4,6) + "-" + dt.substring(6,8);
		if (from != null && dt.compareTo(from) < 0)
			throw new IllegalStateException(d10 + " 은 일마감 시작일(" + from.substring(0,4) + "-" + from.substring(4,6) + "-" + from.substring(6,8) + ") 앞이라 종전대로 바로 반영돼 있습니다 — 마감 대상이 아닙니다.");
		if (mapper.isClosedYm(dt.substring(0,6), compCd) > 0)
			throw new IllegalStateException("[" + dt.substring(0,4) + "-" + dt.substring(4,6) + "] 월 마감이 확정된 달입니다. 월 마감 확정을 먼저 해제해야 일마감을 바꿀 수 있습니다.");
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("closeDt", dt); p.put("userId", userId); p.put("ip", ip);
		p.put("remark", remark == null || remark.trim().isEmpty() ? null : remark.trim());
		int cur = mapper.countDayClose(p);
		if (redo) {
			if (cur > 0) throw new IllegalStateException(d10 + " 은 마감돼 있습니다 — 재고에서 빼려면 [마감취소] 를 쓰세요.");
		} else if (close) {
			if (cur > 0) throw new IllegalStateException(d10 + " 은 이미 마감돼 있습니다.");
			mapper.insertDayClose(p);
		} else {
			if (cur <= 0) throw new IllegalStateException(d10 + " 은 마감돼 있지 않습니다.");
			mapper.cancelDayClose(p);
		}
		/* 그 날짜 원장 다시 만들기 — 발주 원장 걷기 → 정산 원장 걷고 다시 넣기 → 발주 원장 다시 넣기. 넣는 SQL 이 마감 여부를 본다 */
		syncSalesLedgerCore(dt, compCd, userId, ip);
		/* 발주현황표는 «출고일자»로 마감한다(2026-12-14) — 그 출고일자 줄의 납기일자가 다른 날이면 그 날 원장도 다시 만든다(원장 날짜 = 납기일자). 월 마감이 확정된 달은 건너뛴다 */
		for (String od : mapper.selectDayCloseDlvDates(p)) {
			if (od == null || od.length() != 8 || od.equals(dt)) continue;
			if (mapper.isClosedYm(od.substring(0,6), compCd) > 0) continue;
			syncSalesLedgerCore(od, compCd, userId, ip);
		}
		mapper.applyDayCloseSaleLedger(p);
		recalcStockMstAll(userId, ip);
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("closeDt", dt); res.put("act", act);
		return res;
	}
	@Override public java.util.List<String> selectClosedYmList() throws Exception { return mapper.selectClosedYmList(); }
	/* 거래일자(YYYY-MM-DD)의 월이 마감 확정되었으면 예외 → 수불 등록/삭제 차단 */
	private void guardClosed(String trxDt) throws Exception {
		String cym = ym6FromTrx(trxDt);
		if (cym != null && mapper.isClosedYm(cym, null) > 0)
			throw new Exception("["+cym.substring(0,4)+"-"+cym.substring(4,6)+"] 마감 확정된 월입니다. 마감 확정을 먼저 해제해야 재고 수불을 변경할 수 있습니다.");
	}
	private String ym6(String ymDash) { if (ymDash==null) return null; String s=ymDash.replace("-",""); return s.length()>=6 ? s.substring(0,6) : s; }
	private String ym6FromTrx(String trx) { if (trx==null) return null; String s=trx.replace("-",""); return s.length()>=6 ? s.substring(0,6) : null; }

	/* ===== 마감 확정/해제/조회 ===== */
	@Override public egovframework.konet.user.model.ClosingMstDTO selectClosingMst(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception {
		if (dto.getCloseYm()==null) dto.setCloseYm(ym6(dto.getYm()));
		return mapper.selectClosingMst(dto);
	}
	@Override public java.util.List<egovframework.konet.user.model.ClosingMstDTO> selectClosingMstList(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception { return mapper.selectClosingMstList(dto); }
	@Override public int confirmClosing(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception {
		String ymDash = dto.getYm();
		String cym = ym6(ymDash);
		// ① 매출/매출원가 (출고 기준)
		egovframework.konet.user.model.ClosingDTO cq = new egovframework.konet.user.model.ClosingDTO(); cq.setYm(ymDash);
		double sAmt=0, cogs=0;
		for (egovframework.konet.user.model.ClosingDTO r : mapper.selectClosing(cq)) {
			sAmt += r.getSalesAmt()!=null ? r.getSalesAmt() : 0;
			cogs += r.getCostAmt()!=null ? r.getCostAmt() : 0;
		}
		// ② 매입 (입고 수불 기준)
		egovframework.konet.user.model.StockClosingDTO sq = new egovframework.konet.user.model.StockClosingDTO(); sq.setYm(ymDash);
		double pAmt=0;
		for (egovframework.konet.user.model.StockClosingDTO r : mapper.selectInboundClosing(sq)) pAmt += r.getInAmt()!=null ? r.getInAmt() : 0;
		// ③ 재고 (기말재고금액) + 스냅샷 대상
		java.util.List<egovframework.konet.user.model.StockClosingDTO> stock = mapper.selectStockClosing(sq);
		double stkAmt=0;
		for (egovframework.konet.user.model.StockClosingDTO r : stock) {
			double q = r.getEndQty()!=null ? r.getEndQty() : 0, a = r.getAvgInPrice()!=null ? r.getAvgInPrice() : 0;
			stkAmt += q*a;
		}
		// ④ 헤더 upsert (UPDATE 먼저 → 0건이면 INSERT)
		dto.setCloseYm(cym); dto.setStatus("C");
		dto.setSalesAmt(sAmt); dto.setCogsAmt(cogs); dto.setMarginAmt(sAmt-cogs); dto.setPurchaseAmt(pAmt); dto.setStockAmt(stkAmt);
		// ⑥ 비용(2026-09-16 P2-e) = 직송 택배 운임 자동 + 수기 항목 → 순마진 = 매출총이익(MARGIN_AMT) − 비용. 확정 시점 값으로 굳힌다
		double exp = expenseSumOf(cym, dto.getCompCd());
		dto.setExpenseAmt(exp); dto.setNetMarginAmt(sAmt - cogs - exp);
		if (mapper.updateClosingMst(dto) == 0) mapper.insertClosingMst(dto);
		// ⑤ 재고 스냅샷 재작성(이월 근거) — 창고 2단계(2026-09-16) : 품목 × 창고로 쌓는다. 단가는 품목 평균(위 stock), 마감 화면·이월은 창고 합으로 읽는다
		mapper.deleteClosingStock(cym, null);
		java.util.Map<Long,Double> avg = new java.util.HashMap<Long,Double>();
		for (egovframework.konet.user.model.StockClosingDTO r : stock) if (r.getProdSeq() != null) avg.put(r.getProdSeq(), r.getAvgInPrice() != null ? r.getAvgInPrice() : 0d);
		for (egovframework.konet.user.model.StockClosingDTO r : mapper.selectStockClosingByWh(sq)) {
			r.setYm(ymDash); r.setAvgInPrice(avg.containsKey(r.getProdSeq()) ? avg.get(r.getProdSeq()) : 0d);
			mapper.insertClosingStock(r);
		}
		return 1;
	}
	@Override public int cancelClosing(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception {
		String cym = ym6(dto.getYm()); dto.setCloseYm(cym);
		int n = mapper.cancelClosingMst(dto);
		mapper.deleteClosingStock(cym, null);
		return n;
	}

	/* ===== 비용 (2026-09-16 P2-e) — TBL_EXPENSE_ITEM(항목) · TBL_EXPENSE_TRX(달×항목 수기 금액) · 직송 택배 운임 자동(selectParcelFeeAuto).
	   순마진 = 매출총이익(매출−매출원가) − 비용. 자동 운임은 전표를 안 만들고 그때그때 센다 — 근거가 택배출고관리에 있어 거기서 고치면 따라온다. ===== */
	private int parcelFeeDefOf(String compCd) {   // 회사 설정 SET_JSON 의 func.parcelFeeDef(기본 4500) — JSON 라이브러리 없이 숫자만 뽑는다
		try {
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", (compCd == null || compCd.trim().isEmpty()) ? "1298667271" : compCd);
			String js = mapper.selectCompSetJson(p);
			if (js != null) {
				java.util.regex.Matcher m = java.util.regex.Pattern.compile("\"parcelFeeDef\"\\s*:\\s*\"?(\\d+)").matcher(js);
				if (m.find()) { int v = Integer.parseInt(m.group(1)); if (v >= 0) return v; }
			}
		} catch (Exception e) { /* 설정을 못 읽으면 기본값 */ }
		return 4500;
	}
	@Override public java.util.Map<String,Object> selectExpenseMonth(String ym, String compCd) throws Exception {
		String y = ym == null ? "" : ym.replace("-", "").trim();
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("expYm", y); p.put("feeDef", parcelFeeDefOf(compCd));
		java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
		r.put("items", mapper.selectExpenseItem(p));
		r.put("trx", y.length() == 6 ? mapper.selectExpenseTrx(p) : new java.util.ArrayList<java.util.Map<String,Object>>());
		r.put("auto", y.length() == 6 ? mapper.selectParcelFeeAuto(p) : null);
		r.put("feeDef", p.get("feeDef"));
		/* 비용 내역(2026-09-17) — 표(TBL_EXPENSE_DTL)가 아직 없으면(DDL 미실행) 화면 전체를 죽이지 않고 내역만 비우고 dtlReady=false 로 알린다 */
		java.util.List<java.util.Map<String,Object>> dtl = new java.util.ArrayList<java.util.Map<String,Object>>(); boolean ready = true;
		if (y.length() == 6) { try { dtl = mapper.selectExpenseDtl(p); } catch (Exception e) { ready = false; LOGGER.warn(" selectExpenseDtl 표 없음? : " + e.getMessage()); } }
		r.put("dtl", dtl); r.put("dtlReady", ready);
		return r;
	}
	@SuppressWarnings("unchecked")
	@Override public double expenseSumOf(String ym, String compCd) throws Exception {
		java.util.Map<String,Object> m = selectExpenseMonth(ym, compCd);
		java.util.Map<String,Object> auto = (java.util.Map<String,Object>) m.get("auto");
		java.util.Set<String> on = new java.util.HashSet<String>();
		double t = 0;
		for (java.util.Map<String,Object> it : (java.util.List<java.util.Map<String,Object>>) m.get("items")) {
			if (!"Y".equals(scStr(it.get("useYn")))) continue;                       // 사용 끈 항목은 안 센다
			if ("PARCEL".equals(scStr(it.get("autoSrc")))) { if (auto != null) t += scNum(auto.get("amt")); }
			else on.add(scStr(it.get("itemCd")));
		}
		for (java.util.Map<String,Object> r : (java.util.List<java.util.Map<String,Object>>) m.get("trx"))
			if (on.contains(scStr(r.get("itemCd")))) t += scNum(r.get("amt"));
		return Math.round(t);
	}
	@Override public int saveExpenseItem(java.util.Map<String,Object> p) throws Exception { return mapper.upsertExpenseItem(p); }
	@Override public int saveExpenseTrx(java.util.List<java.util.Map<String,Object>> rows, String ym, String user, String ip, String compCd) throws Exception {
		String y = ym.replace("-", "").trim(); int n = 0;
		if (rows == null) return 0;
		for (java.util.Map<String,Object> r : rows) {
			String cd = scStr(r.get("itemCd")); if (cd.isEmpty()) continue;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("expYm", y); p.put("itemCd", cd);
			p.put("amt", Math.round(scNum(r.get("amt")))); p.put("remark", scStr(r.get("remark")));
			p.put("regUser", user); p.put("regIp", ip);
			n += mapper.upsertExpenseTrx(p);
			/* 내역이 있는 항목은 금액을 손으로 못 바꾼다 — 비고만 받고 금액은 내역 합계로 되돌린다(화면도 읽기 전용이지만 서버가 최종) */
			try { boolean has = false; for (java.util.Map<String,Object> d : mapper.selectExpenseDtl(p)) { if (cd.equals(scStr(d.get("itemCd")))) { has = true; break; } }
			      if (has) mapper.syncExpenseTrxFromDtl(p); } catch (Exception e) { /* 내역 표가 아직 없으면 종전대로 */ }
		}
		return n;
	}
	/* 비용 내역 저장(2026-09-17) — rows = [{dtlSeq, del, expDt, title, amt, remark, chkYn}] : dtlSeq 없으면 새 줄, del=Y 면 지움(ACTION_YN='N').
	   끝에 그 달·항목의 TRX 금액을 내역 합계로 굳힌다. 마감 확정된 달도 막지 않는다(수기 금액과 같은 방침 — 화면이 확인창을 띄운다). */
	/* ===== 견적서 관리 (2026-09-17 「견적서 엑셀을 입고예약서처럼 올리고 저장, 일자·담당자·문서번호로 관리」) =====
	   엑셀(xls/xlsx) 해석 규칙 — 표본 260729-1(900cc, 500cc).xls :
	   · 머리 : 「문서 번호」「수 신」「견 적 일」「담 당 자」「유효기간」 이름표 칸의 <오른쪽 첫 값>. 이름표는 띄어쓰기·줄바꿈을 지우고 맞춘다.
	   · 제목 : 「견적을 드립니다」가 든 칸.   · 품목 머리줄 : 품명·수량·단가 가 함께 있는 줄 → 칸 번호. 바로 아랫줄이 Box/ea 같은 보조 머리면 건너뛴다.
	   · 품목 줄 : 품명이나 수량이 있는 줄. 「비고」 이름표 줄에서 끝. 단위 칸이 숫자면 Box 수, 글이면 단위. 금액은 수식이면 계산값, 비면 수량×단가.
	   · 비고 : 「비고」 이름표 줄부터 끝까지 이름표 오른쪽 글을 줄로 모은다. */
	private static String qzCell(org.apache.poi.ss.usermodel.Cell c, org.apache.poi.ss.usermodel.DataFormatter df, org.apache.poi.ss.usermodel.FormulaEvaluator ev) {
		if (c == null) return "";
		try {
			org.apache.poi.ss.usermodel.CellType t = c.getCellTypeEnum();
			if (t == org.apache.poi.ss.usermodel.CellType.FORMULA) {
				org.apache.poi.ss.usermodel.CellValue v = ev.evaluate(c);
				if (v == null) return "";
				if (v.getCellTypeEnum() == org.apache.poi.ss.usermodel.CellType.NUMERIC) return qzNum(v.getNumberValue());
				return String.valueOf(v.formatAsString()).replace("\"", "").trim();
			}
			if (t == org.apache.poi.ss.usermodel.CellType.NUMERIC) {
				if (org.apache.poi.ss.usermodel.DateUtil.isCellDateFormatted(c)) return new java.text.SimpleDateFormat("yyyyMMdd").format(c.getDateCellValue());
				return qzNum(c.getNumericCellValue());
			}
			return df.formatCellValue(c).trim();
		} catch (Exception e) { return ""; }
	}
	private static String qzNum(double d) { return (d == Math.rint(d)) ? String.valueOf((long) d) : String.valueOf(d); }
	private static String qzKey(String s) { return s == null ? "" : s.replaceAll("[\\s\u00A0:：]", ""); }
	private static double qzD(String s) { try { String t = (s == null ? "" : s).replace(",", "").replaceAll("[^0-9.\\-]", ""); return t.isEmpty() ? 0 : Double.parseDouble(t); } catch (Exception e) { return 0; } }
	/* 엑셀 날짜 : 숫자(엑셀 일련번호)·yyyy-mm-dd·yyyy.mm.dd·yyyymmdd 모두 'yyyyMMdd' 로 */
	private static String qzDate(String v) {
		String s = v == null ? "" : v.trim(); if (s.isEmpty()) return "";
		String d = s.replaceAll("[^0-9]", "");
		if (d.length() == 8) return d;
		try { double n = Double.parseDouble(s); if (n > 20000 && n < 80000) return new java.text.SimpleDateFormat("yyyyMMdd").format(org.apache.poi.ss.usermodel.DateUtil.getJavaDate(n)); } catch (Exception e) { }
		return "";
	}
	@Override public java.util.Map<String,Object> parseQuoteXls(byte[] data, String fileNm) throws Exception {
		java.util.Map<String,Object> q = new java.util.LinkedHashMap<String,Object>();
		java.util.List<java.util.Map<String,Object>> lines = new java.util.ArrayList<java.util.Map<String,Object>>();
		q.put("fileNm", fileNm); q.put("docNo", ""); q.put("quoteDt", ""); q.put("recvNm", ""); q.put("mgrNm", ""); q.put("validTxt", ""); q.put("titleTxt", ""); q.put("remark", "");
		q.put("price1Nm", ""); q.put("price2Nm", "");
		org.apache.poi.ss.usermodel.Workbook wb = org.apache.poi.ss.usermodel.WorkbookFactory.create(new java.io.ByteArrayInputStream(data));
		try {
			org.apache.poi.ss.usermodel.DataFormatter df = new org.apache.poi.ss.usermodel.DataFormatter();
			org.apache.poi.ss.usermodel.FormulaEvaluator ev = wb.getCreationHelper().createFormulaEvaluator();
			org.apache.poi.ss.usermodel.Sheet sh = wb.getSheetAt(0);
			/* 줄마다 값 있는 칸만 (열 번호 → 글) */
			java.util.List<java.util.TreeMap<Integer,String>> rows = new java.util.ArrayList<java.util.TreeMap<Integer,String>>();
			for (int r = 0; r <= sh.getLastRowNum(); r++) {
				java.util.TreeMap<Integer,String> cells = new java.util.TreeMap<Integer,String>();
				org.apache.poi.ss.usermodel.Row row = sh.getRow(r);
				if (row != null) for (int c = 0; c < row.getLastCellNum(); c++) { String v = qzCell(row.getCell(c), df, ev); if (!v.isEmpty()) cells.put(c, v); }
				rows.add(cells);
			}
			int cName = -1, cSpec = -1, cUnit = -1, cQty = -1, cRmk = -1, hdrEnd = -1;
			int cP1 = -1, cA1 = -1, cP2 = -1, cA2 = -1;
			/* ── 머리표 + 품목 머리줄 찾기 ── */
			for (int r = 0; r < rows.size(); r++) {
				java.util.TreeMap<Integer,String> cells = rows.get(r);
				if (cells.isEmpty()) continue;
				for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
					String k = qzKey(e.getValue()); java.util.Map.Entry<Integer,String> nv = cells.higherEntry(e.getKey());
					String val = nv == null ? "" : nv.getValue().trim();
					if ("문서번호".equals(k) && !val.isEmpty()) q.put("docNo", val);
					else if ("수신".equals(k) && !val.isEmpty()) q.put("recvNm", val);
					else if (("견적일".equals(k) || "견적일자".equals(k) || "일자".equals(k)) && !val.isEmpty()) q.put("quoteDt", qzDate(val));
					else if ("담당자".equals(k) && !val.isEmpty()) q.put("mgrNm", val);
					else if ("유효기간".equals(k) && !val.isEmpty()) q.put("validTxt", val);
					else if (e.getValue().indexOf("견적을") >= 0 && e.getValue().indexOf("드립니다") >= 0) q.put("titleTxt", e.getValue().trim());
				}
				/* 품목 머리줄 = 품명/품목 + 수량 이 같은 줄. 단가는 같은 줄(한 줄 머리) 또는 아랫줄(두 줄 머리 — 센터배송/택배출고 묶음) */
				boolean hn = false, hq = false;
				for (String v : cells.values()) { String k = qzKey(v); if (k.startsWith("품명") || k.startsWith("품목")) hn = true; if ("수량".equals(k)) hq = true; }
				if (!(hn && hq)) continue;
				java.util.TreeMap<Integer,String> sub = (r + 1 < rows.size()) ? rows.get(r + 1) : new java.util.TreeMap<Integer,String>();
				boolean twoRow = false;
				for (String v : sub.values()) { String k = qzKey(v); if ("단가".equals(k) || "금액".equals(k) || "box".equalsIgnoreCase(k) || "ea".equalsIgnoreCase(k)) twoRow = true; }
				for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
					String k = qzKey(e.getValue());
					if (k.startsWith("품명") || k.startsWith("품목")) cName = e.getKey(); else if (k.startsWith("규격")) cSpec = e.getKey();
					else if ("단위".equals(k)) cUnit = e.getKey(); else if ("수량".equals(k)) cQty = e.getKey();
					else if (k.startsWith("비고")) cRmk = e.getKey();
				}
				/* 단가·금액 칸 — 묶음 이름은 윗줄에서 그 칸 왼쪽(같거나 앞) 가장 가까운 「알려지지 않은」 머리글 */
				java.util.TreeMap<Integer,String> priceRow = twoRow ? sub : cells;
				java.util.List<int[]> pcs = new java.util.ArrayList<int[]>();   /* {단가칸, 금액칸} 차례대로 */
				int lastP = -1;
				for (java.util.Map.Entry<Integer,String> e : priceRow.entrySet()) {
					String k = qzKey(e.getValue());
					if ("단가".equals(k)) { lastP = e.getKey(); pcs.add(new int[]{ lastP, -1 }); }
					else if (("금액".equals(k) || "공급가액".equals(k)) && !pcs.isEmpty() && pcs.get(pcs.size() - 1)[1] < 0) pcs.get(pcs.size() - 1)[1] = e.getKey();
				}
				boolean priceFromSub = twoRow;
				if (pcs.isEmpty() && twoRow) {   /* 아랫줄이 Box/ea 뿐이고 단가는 윗줄에 있는 양식(첫 표본) — 윗줄에서 다시 찾는다 */
					priceFromSub = false; lastP = -1;
					for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
						String k = qzKey(e.getValue());
						if ("단가".equals(k)) { lastP = e.getKey(); pcs.add(new int[]{ lastP, -1 }); }
						else if (("금액".equals(k) || "공급가액".equals(k)) && !pcs.isEmpty() && pcs.get(pcs.size() - 1)[1] < 0) pcs.get(pcs.size() - 1)[1] = e.getKey();
					}
				}
				if (!pcs.isEmpty()) { cP1 = pcs.get(0)[0]; cA1 = pcs.get(0)[1]; }
				if (pcs.size() > 1) { cP2 = pcs.get(1)[0]; cA2 = pcs.get(1)[1]; }
				if (priceFromSub) {
					java.util.Set<String> known = new java.util.HashSet<String>(java.util.Arrays.asList("품명","품목","규격","단위","수량","단가","금액","비고","공급가액"));
					for (int g = 0; g < Math.min(2, pcs.size()); g++) {
						String nm = "";
						for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
							if (e.getKey() > pcs.get(g)[0]) break;
							String k = qzKey(e.getValue()); boolean kn = false; for (String s : known) if (k.startsWith(s)) kn = true;
							if (!kn) nm = e.getValue().replace("\n", " ").trim();
						}
						q.put(g == 0 ? "price1Nm" : "price2Nm", nm);
					}
				}
				/* 단위 이름(ea) — 아랫줄 수량 칸 자리 */
				if (twoRow) for (java.util.Map.Entry<Integer,String> e : sub.entrySet()) if (cQty >= 0 && e.getKey() == cQty) q.put("unitDef", e.getValue().trim());
				hdrEnd = twoRow ? r + 1 : r;
				break;
			}
			/* ── 품목 줄 · 비고 ── */
			StringBuilder rmk = new StringBuilder(); boolean inRmk = false; int rowNo = 0;
			if (hdrEnd >= 0) for (int r = hdrEnd + 1; r < rows.size(); r++) {
				java.util.TreeMap<Integer,String> cells = rows.get(r);
				if (cells.isEmpty()) continue;
				String first = cells.firstEntry().getValue().trim();
				if (!inRmk && qzKey(first).startsWith("비고") && cells.firstKey() <= Math.max(0, cName)) inRmk = true;
				if (inRmk) {
					for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
						String t = e.getValue().trim();
						if (e.getKey() == cells.firstKey() && qzKey(t).startsWith("비고")) { t = t.replaceFirst("^\\s*비\\s*고\\s*[:：]?\\s*", "").trim(); if (t.isEmpty()) continue; }
						if (rmk.length() > 0) rmk.append("\n"); rmk.append(t);
					}
					continue;
				}
				String nm = cName >= 0 && cells.containsKey(cName) ? cells.get(cName) : "";
				String qs = cQty >= 0 && cells.containsKey(cQty) ? cells.get(cQty) : "";
				String ps = cP1 >= 0 && cells.containsKey(cP1) ? cells.get(cP1) : "";
				if (nm.isEmpty() && qzD(qs) == 0 && qzD(ps) == 0) continue;
				if ("합계".equals(qzKey(nm)) || "총계".equals(qzKey(nm)) || "소계".equals(qzKey(nm))) continue;
				java.util.Map<String,Object> l = new java.util.LinkedHashMap<String,Object>();
				String us = cUnit >= 0 && cells.containsKey(cUnit) ? cells.get(cUnit) : "";
				double qty = qzD(qs), price = qzD(ps);
				String as = cA1 >= 0 && cells.containsKey(cA1) ? cells.get(cA1) : "";
				double amt = qzD(as); if (amt == 0 && qty != 0 && price != 0) amt = Math.round(qty * price);
				double price2 = cP2 >= 0 && cells.containsKey(cP2) ? qzD(cells.get(cP2)) : 0;
				double amt2 = cA2 >= 0 && cells.containsKey(cA2) ? qzD(cells.get(cA2)) : 0; if (amt2 == 0 && qty != 0 && price2 != 0) amt2 = Math.round(qty * price2);
				l.put("rowNo", ++rowNo); l.put("prodNm", nm.replace("\n", " ").trim()); l.put("spec", (cSpec >= 0 && cells.containsKey(cSpec) ? cells.get(cSpec) : "").replace("\n", " ").trim());
				boolean unitNum = !us.isEmpty() && us.replaceAll("[0-9.,]", "").isEmpty();
				l.put("boxQty", unitNum ? Double.valueOf(qzD(us)) : null);
				l.put("unit", unitNum ? String.valueOf(q.get("unitDef") == null ? "ea" : q.get("unitDef")) : us);
				l.put("qty", Double.valueOf(qty)); l.put("unitPrice", Double.valueOf(price)); l.put("amt", Double.valueOf(amt));
				l.put("unitPrice2", cP2 >= 0 ? Double.valueOf(price2) : null); l.put("amt2", cP2 >= 0 ? Double.valueOf(amt2) : null);
				l.put("remark", (cRmk >= 0 && cells.containsKey(cRmk) ? cells.get(cRmk) : "").replace("\n", " ").trim());
				lines.add(l);
			}
			q.remove("unitDef");
			q.put("remark", rmk.toString());
		} finally { wb.close(); }
		double sum = 0; for (java.util.Map<String,Object> l : lines) sum += scNum(l.get("amt"));
		q.put("supplyAmt", Double.valueOf(Math.round(sum)));
		q.put("lines", lines);
		return q;
	}
	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public long saveQuote(java.util.Map<String,Object> q, String user, String ip, String compCd) throws Exception {
		String docNo = scStr(q.get("docNo"));
		if (docNo.isEmpty()) throw new Exception("문서번호가 없습니다.");
		java.util.Map<String,Object> m = new java.util.HashMap<String,Object>();
		m.put("compCd", compCd); m.put("docNo", docNo); m.put("regUser", user); m.put("regIp", ip);
		/* ★다시 저장(대체)이면 옛 줄의 진행 상태·작성 시작일·수정 이력을 이어받는다 (2026-09-29)
		     — 이 표는 같은 문서번호를 «새 줄»로 갈아 끼우므로, 안 넘기면 제출완료·채택 표시와 작성 시작일이 사라진다.
		   ★채택(A)된 견적서는 «수정 사유»가 있어야 고칠 수 있다 (사용자 지시). 화면도 막지만 여기가 마지막 관문이다. */
		/* ★고치던 줄은 화면이 보낸 quoteSeq 로 찾는다 (2026-10-01 실측) — 문서번호는 «담당자별»이라 번호만으로 찾으면 다른 담당자의 같은 번호를 잡는다.
		   quoteSeq 가 없거나(옛 화면·엑셀 올리기) 그 줄이 이미 대체됐으면 (문서번호 + 담당자)로 물러선다. */
		String mgr = scStr(q.get("mgrNm")).trim(); m.put("mgrNm", mgr);
		java.util.Map<String,Object> old = null;
		long oseq = q.get("quoteSeq") == null ? 0L : (long) scNum(q.get("quoteSeq"));
		if (oseq > 0) { java.util.Map<String,Object> k = new java.util.HashMap<String,Object>(); k.put("compCd", compCd); k.put("quoteSeq", Long.valueOf(oseq)); old = mapper.selectQuoteMst(k); }
		if (old == null) old = mapper.selectQuoteByDoc(m);
		String today = new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
		String now = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date());
		String editMemo = scStr(q.get("editMemo")); if (editMemo.length() > 290) editMemo = editMemo.substring(0, 290);
		/* ★판(개정) 이력 (2026-10-01) — 세 갈래 :
		     ① 새 견적서 : 문서번호에서 머리·판을 떼어 담고 처음 판(PREV_SEQ 없음).
		     ② 작성 중(W)인 것을 다시 저장 : 종전대로 같은 번호에 덮어쓴다(옛 줄 N) — 판 칸은 그대로 물려받는다.
		     ③ 제출완료(S)·채택(A)·거절(R)·보류(H) 뒤에 고쳐 저장 : <새 판> — ★번호의 날짜는 «고친 날(오늘)»이다
		        (2026-10-01 사용자 「현재일자에 번호부여 — 0930-01 을 고치면 0930-03 이 아니라 오늘일자 261001-01 로」).
		        'Konet' + 오늘 yyMMdd + 그 담당자의 그 날짜 다음 번호. 같은 날 낸 것을 같은 날 고치면 종전처럼 -02, -03 … 로 이어진다.
		        ⚠종전(같은 날 오전)엔 처음 판의 날짜를 물려받았다 — 그때는 옛 날짜에 그 담당자가 쓰다 버린 번호까지 세어 -03 처럼 건너뛰어 보였다.
		        판 사이의 이음은 번호가 아니라 PREV_SEQ 라 날짜가 달라져도 변경 이력은 그대로 이어진다. 새 줄을 넣고
		        앞 판은 LATEST_YN='N'(ACTION_YN 은 Y 그대로 — 인쇄·이력 조회는 된다). 채택(A)이면 채택 상태·일자를 물려받고(수정 사유 필수),
		        그 밖(S/R/H)은 다시 「작성 중」으로 시작한다(제출·거절·보류 일자는 앞 판에 남는다). 사유(editMemo)는 새 판의 REV_MEMO.
		   ★이전 판(LATEST_YN='N')은 고칠 수 없다 — 최신 판을 열어 고치게 막는다(화면도 막지만 여기가 마지막 관문). */
		boolean revise = false;
		if (old == null) {                                                            // 새 견적서
			m.put("statGb", "W"); m.put("submitDt", ""); m.put("adoptDt", ""); m.put("rejectDt", ""); m.put("holdDt", "");
			m.put("statMemo", ""); m.put("statDttm", ""); m.put("statUser", "");
			m.put("startDt", today); m.put("editCnt", Integer.valueOf(0)); m.put("editMemo", ""); m.put("editDttm", ""); m.put("editUser", "");
			String[] br = quoteBaseRev(docNo);
			m.put("docBase", br[0]); m.put("revNo", Integer.valueOf(br[1])); m.put("prevSeq", null); m.put("latestYn", "Y");
			m.put("revMemo", ""); m.put("revDttm", ""); m.put("revUser", "");
		} else {
			String g = scStr(old.get("statGb")); if (!g.matches("[WSARH]")) g = "W";
			if ("N".equals(scStr(old.get("latestYn"))))
				throw new Exception("QUOTE_OLDREV:이전 판(" + docNo + ")은 고칠 수 없습니다 — 최신 판을 열어 고치세요.");
			if ("A".equals(g) && editMemo.isEmpty())
				throw new Exception("QUOTE_ADOPTED:채택된 견적서입니다 — 수정 사유를 넣어야 고칠 수 있습니다.");
			revise = !"W".equals(g);
			String base = scStr(old.get("docBase")); if (base.isEmpty()) base = quoteBaseRev(docNo)[0];
			if (revise) {
				/* ★새 판의 견적일·문서번호는 «저장 확인창»에서 사람이 확정한다 (2026-10-01 사용자 「견적일도 바뀌어야 함 · 확인 시 견적일·문서번호 수정 가능하게(입력 타입으로) — 만약을 위해」).
				     화면이 오늘 날짜와 그 날짜의 다음 번호를 채워 보여 주고, 고친 값을 revDocNo(번호)·quoteDt(견적일)로 보낸다.
				     같은 담당자의 살아 있는 번호와 겹치면 막는다(앞 판 번호를 그대로 쓰는 것도 여기서 걸린다). revDocNo 가 없으면(옛 화면) 오늘 날짜의 다음 번호. */
				String want = scStr(q.get("revDocNo")).trim();
				if (!want.isEmpty()) {
					if (want.length() > 30) throw new Exception("QUOTE_DUPNO:문서번호가 너무 깁니다(30자까지).");
					java.util.Map<String,Object> dk = new java.util.HashMap<String,Object>(); dk.put("compCd", compCd); dk.put("docNo", want); dk.put("mgrNm", mgr);
					if (mapper.selectQuoteByDoc(dk) != null) throw new Exception("QUOTE_DUPNO:문서번호 " + want + " 는 이미 있습니다 — 다른 번호로 넣어 주세요.");
					docNo = want; base = quoteBaseRev(docNo)[0];
				} else {
					base = "Konet" + today.substring(2);                              // 새 판의 머리 = 고친 날(오늘) — 처음 판의 날짜를 물려받지 않는다 (2026-10-01)
					docNo = quoteRevDocNo(compCd, base, mgr, 0);                      // 그 담당자의 오늘 다음 번호(처음이면 -01)
				}
				m.put("docNo", docNo);
				m.put("docBase", base); m.put("revNo", Integer.valueOf(quoteBaseRev(docNo)[1])); m.put("prevSeq", old.get("quoteSeq")); m.put("latestYn", "Y");
				m.put("revMemo", editMemo); m.put("revDttm", now); m.put("revUser", user);
			} else {
				m.put("docBase", base); m.put("revNo", Integer.valueOf((int) Math.round(scNum(old.get("revNo")))));
				if (!scStr(old.get("mgrNm")).trim().equals(mgr)) {   // 작성 중에 담당자를 바꿨다 — 번호는 담당자별이라 새 담당자의 다음 번호로 다시 매긴다 (2026-10-01)
					docNo = quoteRevDocNo(compCd, base, mgr, 0); m.put("docNo", docNo); m.put("revNo", Integer.valueOf(quoteBaseRev(docNo)[1]));
				}
				m.put("prevSeq", old.get("prevSeq")); m.put("latestYn", "Y");
				m.put("revMemo", scStr(old.get("revMemo"))); m.put("revDttm", scStr(old.get("revDttm"))); m.put("revUser", scStr(old.get("revUser")));
			}
			m.put("statGb", (revise && !"A".equals(g)) ? "W" : g);   // 제출완료·거절·보류 뒤의 새 판은 다시 작성 중 · 채택은 채택 그대로
			boolean keep = !revise || "A".equals(g);   // 일자·메모는 덮어쓰기와 채택 개정에서만 물려받는다(S/R/H 의 새 판은 빈 채 시작)
			m.put("submitDt", keep ? scStr(old.get("submitDt")) : ""); m.put("adoptDt", keep ? scStr(old.get("adoptDt")) : "");
			m.put("rejectDt", keep ? scStr(old.get("rejectDt")) : ""); m.put("holdDt", keep ? scStr(old.get("holdDt")) : "");
			m.put("statMemo", keep ? scStr(old.get("statMemo")) : ""); m.put("statDttm", keep ? scStr(old.get("statDttm")) : ""); m.put("statUser", keep ? scStr(old.get("statUser")) : "");
			String st = scStr(old.get("startDt")); m.put("startDt", st.matches("[0-9]{8}") ? st : today);
			int ec = (int) Math.round(scNum(old.get("editCnt")));
			if ("A".equals(g) && !editMemo.isEmpty()) {                           // 채택 뒤 사유를 적어 고쳤다 — 이력을 남긴다(S/R/H 의 사유는 REV_MEMO 로만)
				m.put("editCnt", Integer.valueOf(ec + 1)); m.put("editMemo", editMemo); m.put("editDttm", now); m.put("editUser", user);
			} else {
				m.put("editCnt", Integer.valueOf(ec)); m.put("editMemo", scStr(old.get("editMemo"))); m.put("editDttm", ""); m.put("editUser", "");
			}
		}
		if (revise) {   // 앞 판은 이력으로(ACTION_YN 그대로 · LATEST_YN='N') — 덮어쓰지 않는다
			java.util.Map<String,Object> lt = new java.util.HashMap<String,Object>();
			lt.put("compCd", compCd); lt.put("quoteSeq", old.get("quoteSeq")); lt.put("latestYn", "N");
			mapper.updateQuoteLatest(lt);
		} else { m.put("oldSeq", old == null ? null : old.get("quoteSeq")); mapper.markQuoteReplace(m); }   // 고치던 줄(없으면 같은 문서번호·담당자)은 대체
		String dt = scStr(q.get("quoteDt")).replace("-", "").replace("/", "").replace(".", "");
		m.put("quoteDt", dt.length() == 8 ? dt : null);
		m.put("recvNm", scStr(q.get("recvNm"))); m.put("mgrNm", scStr(q.get("mgrNm"))); m.put("validTxt", scStr(q.get("validTxt")));
		m.put("titleTxt", scStr(q.get("titleTxt"))); String rm = scStr(q.get("remark")); m.put("remark", rm.length() > 990 ? rm.substring(0, 990) : rm);
		String p1 = scStr(q.get("price1Nm")), p2 = scStr(q.get("price2Nm"));   /* 단가 묶음 이름(센터배송 · 택배출고) — 묶음이 하나면 비운다 */
		m.put("price1Nm", p1.isEmpty() ? null : p1); m.put("price2Nm", p2.isEmpty() ? null : p2);
		String fn = scStr(q.get("fileNm")); m.put("fileNm", fn.length() > 190 ? fn.substring(0, 190) : fn);
		Object b64 = q.get("fileB64"); m.put("fileB64", (b64 == null || String.valueOf(b64).isEmpty()) ? null : String.valueOf(b64));
		Object cj = q.get("calcJson"); m.put("calcJson", (cj == null || String.valueOf(cj).isEmpty()) ? null : String.valueOf(cj));   /* 원가·마진 계산 근거자료 (2026-09-17) — 작성 화면만 보낸다(업로드는 null) */
		java.util.List<?> raw = (q.get("lines") instanceof java.util.List) ? (java.util.List<?>) q.get("lines") : new java.util.ArrayList<Object>();
		double sum = 0; java.util.List<java.util.Map<String,Object>> rows = new java.util.ArrayList<java.util.Map<String,Object>>();
		int no = 0;
		for (Object o : raw) {
			if (!(o instanceof java.util.Map)) continue;
			@SuppressWarnings("unchecked") java.util.Map<String,Object> l = (java.util.Map<String,Object>) o;
			String nm = scStr(l.get("prodNm")); double qty = scNum(l.get("qty")), price = scNum(l.get("unitPrice")), amt = scNum(l.get("amt"));
			if (nm.isEmpty() && qty == 0 && amt == 0) continue;
			if (amt == 0 && qty != 0 && price != 0) amt = Math.round(qty * price);
			java.util.Map<String,Object> d = new java.util.HashMap<String,Object>();
			d.put("rowNo", ++no); d.put("prodNm", nm); d.put("spec", scStr(l.get("spec")));
			d.put("makerNm", scStr(l.get("makerNm")));   // 제조사 (2026-09-28) — 비면 빈 글자, 화면·인쇄·엑셀이 「값이 있을 때만」 칸을 낸다
			d.put("boxQty", l.get("boxQty") == null || scStr(l.get("boxQty")).isEmpty() ? null : Double.valueOf(scNum(l.get("boxQty"))));
			d.put("unit", scStr(l.get("unit"))); d.put("qty", Double.valueOf(qty)); d.put("unitPrice", Double.valueOf(price)); d.put("amt", Double.valueOf(Math.round(amt)));
			d.put("remark", scStr(l.get("remark"))); d.put("prodCd", scStr(l.get("prodCd")).isEmpty() ? null : scStr(l.get("prodCd")));
			boolean has2 = l.get("unitPrice2") != null && !scStr(l.get("unitPrice2")).isEmpty();
			double pr2 = scNum(l.get("unitPrice2")), am2 = scNum(l.get("amt2")); if (has2 && am2 == 0 && qty != 0 && pr2 != 0) am2 = Math.round(qty * pr2);
			d.put("unitPrice2", has2 ? Double.valueOf(pr2) : null); d.put("amt2", has2 ? Double.valueOf(Math.round(am2)) : null);
			rows.add(d); sum += Math.round(amt);
		}
		m.put("supplyAmt", Double.valueOf(sum));
		mapper.insertQuoteMst(m);
		long seq = Math.round(scNum(m.get("quoteSeq")));
		for (java.util.Map<String,Object> d : rows) { d.put("quoteSeq", Long.valueOf(seq)); mapper.insertQuoteDtl(d); }
		return seq;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectQuoteList(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectQuoteDtl(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteDtl(p); }
	@Override public java.util.Map<String,Object> selectQuoteFile(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteFile(p); }
	@Override public int deleteQuote(java.util.Map<String,Object> p) throws Exception {
		/* 최신 판을 지우면 바로 앞 판이 다시 최신 판이 된다 (2026-10-01) — 안 하면 그 사슬이 목록에서 통째로 사라진다(앞 판은 LATEST_YN='N' 이라). 앞 판이 지워진 것이면 그 앞으로. */
		java.util.Map<String,Object> mst = mapper.selectQuoteMst(p);
		int n = mapper.deleteQuote(p);
		if (n > 0 && mst != null && "Y".equals(scStr(mst.get("latestYn")))) {
			Object prev = mst.get("prevSeq");
			for (int guard = 0; guard < 50 && prev != null; guard++) {
				java.util.Map<String,Object> lt = new java.util.HashMap<String,Object>();
				lt.put("compCd", p.get("compCd")); lt.put("quoteSeq", prev); lt.put("latestYn", "Y");
				if (mapper.updateQuoteLatest(lt) > 0) break;
				java.util.Map<String,Object> k = new java.util.HashMap<String,Object>(); k.put("compCd", p.get("compCd")); k.put("quoteSeq", prev);
				java.util.Map<String,Object> pm = mapper.selectQuoteMst(k); prev = pm == null ? null : pm.get("prevSeq");   // 앞 판이 지워졌으면(ACTION_YN≠Y → 0건) 그 앞으로
			}
		}
		return n;
	}
	@Override public java.util.Map<String,Object> selectQuoteByDoc(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteByDoc(p); }
	@Override public java.util.Map<String,Object> selectQuoteMst(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteMst(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectQuoteNames(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteNames(p); }
	/* ===== 견적서 엑셀 = 우리 양식 파일에 값만 채운다 (2026-09-17 「엑셀로 출력은 양식 그대로」) =====
	   양식 = resources/quote_tpl1.xls(단가 묶음 1, 표본 260729-1) · quote_tpl2.xls(묶음 2, 표본 260730-1). 서식·병합·공급자 칸은 양식 그대로.
	   · 머리 : 「문서 번호」「수 신」「견 적 일」「담 당 자」「유효기간」 이름표의 오른쪽 칸, 제목 줄은 「견적을 드립니다」가 든 칸
	   · 품목 : 머리줄(품명/품목 + 수량) 아래 줄들. 양식 줄보다 많으면 비고 줄부터 아래로 밀고 마지막 품목 줄의 서식·병합을 복사, 적으면 남는 줄은 비운다
	   · 금액은 수식 대신 값으로 넣는다(줄을 끼워 넣어도 안 어긋나게). 비고 줄은 「비고」 이름표 오른쪽(또는 「비고 : …」 한 칸). */
	private static java.util.TreeMap<Integer,String> qzRowText(org.apache.poi.ss.usermodel.Row row, org.apache.poi.ss.usermodel.DataFormatter df) {
		java.util.TreeMap<Integer,String> m = new java.util.TreeMap<Integer,String>();
		if (row == null) return m;
		for (int c = 0; c < row.getLastCellNum(); c++) {
			org.apache.poi.ss.usermodel.Cell cl = row.getCell(c); if (cl == null) continue;
			String v = "";
			try { if (cl.getCellTypeEnum() == org.apache.poi.ss.usermodel.CellType.STRING) v = cl.getStringCellValue().trim(); else if (cl.getCellTypeEnum() != org.apache.poi.ss.usermodel.CellType.FORMULA) v = df.formatCellValue(cl).trim(); } catch (Exception e) { v = ""; }
			if (!v.isEmpty()) m.put(c, v);
		}
		return m;
	}
	private static org.apache.poi.ss.usermodel.Cell qzCellOf(org.apache.poi.ss.usermodel.Row row, int c) {
		if (c < 0) return null;
		org.apache.poi.ss.usermodel.Cell cl = row.getCell(c); if (cl == null) cl = row.createCell(c);
		return cl;
	}
	/* 빈 값은 <빈 칸>(BLANK)으로 — "" 글자를 넣으면 양식의 금액 수식(E13*F13)이 빈 글자끼리 곱해 #VALUE! 가 났다(2026-09-17 실제 발생).
	   수식 칸은 먼저 숫자 칸으로 바꿔 수식을 지운다 — POI 는 수식 칸에 값을 넣으면 수식을 남기고 계산값만 바꾼다. */
	private static void qzSet(org.apache.poi.ss.usermodel.Row row, int c, String v) {
		org.apache.poi.ss.usermodel.Cell cl = qzCellOf(row, c); if (cl == null) return;
		if (cl.getCellTypeEnum() == org.apache.poi.ss.usermodel.CellType.FORMULA) cl.setCellType(org.apache.poi.ss.usermodel.CellType.STRING);
		if (v == null || v.isEmpty()) cl.setCellType(org.apache.poi.ss.usermodel.CellType.BLANK); else cl.setCellValue(v);
	}
	private static void qzNumSet(org.apache.poi.ss.usermodel.Row row, int c, Object v) {
		org.apache.poi.ss.usermodel.Cell cl = qzCellOf(row, c); if (cl == null) return;
		if (cl.getCellTypeEnum() == org.apache.poi.ss.usermodel.CellType.FORMULA) cl.setCellType(org.apache.poi.ss.usermodel.CellType.NUMERIC);
		if (v == null || scStr(v).isEmpty()) { cl.setCellType(org.apache.poi.ss.usermodel.CellType.BLANK); return; }
		cl.setCellValue(scNum(v));
	}
	/* 강조 색 (2026-09-17 「엑셀에 빨간 표시 안 나옴」) — 양식 1(묶음 하나)엔 원본부터 색이 없어 어느 양식이든 같은 규칙으로 넣는다 :
	   빨간 굵게 = 둘째 묶음(택배출고) 머리·단가·금액, 비고(MOQ) 값, 아래 비고 줄 / 파란 굵게 = 첫째 묶음(센터배송) 머리(묶음이 둘일 때).
	   셀 서식은 복제해 글꼴만 바꾼다(테두리·정렬 유지). 같은 (원서식, 색) 짝은 캐시해 서식 수가 늘지 않게. */
	private static void qzColor(org.apache.poi.ss.usermodel.Workbook wb, org.apache.poi.ss.usermodel.Row row, int c, short color, java.util.Map<String,org.apache.poi.ss.usermodel.CellStyle> cache) {
		if (row == null || c < 0) return;
		org.apache.poi.ss.usermodel.Cell cl = row.getCell(c); if (cl == null) cl = row.createCell(c);
		org.apache.poi.ss.usermodel.CellStyle old = cl.getCellStyle();
		String key = old.getIndex() + ":" + color;
		org.apache.poi.ss.usermodel.CellStyle ns = cache.get(key);
		if (ns == null) {
			ns = wb.createCellStyle(); ns.cloneStyleFrom(old);
			org.apache.poi.ss.usermodel.Font of = wb.getFontAt(old.getFontIndex());
			org.apache.poi.ss.usermodel.Font nf = wb.createFont();
			nf.setFontName(of.getFontName()); nf.setFontHeight(of.getFontHeight()); nf.setItalic(of.getItalic()); nf.setUnderline(of.getUnderline());
			nf.setBold(true); nf.setColor(color);
			ns.setFont(nf); cache.put(key, ns);
		}
		cl.setCellStyle(ns);
	}
	/** 견적서 품명비(동판비·목형비) 서브 줄 판정 — 인쇄(quoteNmSpan)·엑셀(buildQuoteXls) 공용 (2026-11-13 사용자 「출력(엑셀 포함)도 화면처럼 — 동판·목형은 번호 카운트 안 함 · 품목 번호 따라가게」).
	 *  ①근거자료 CALC_JSON 의 genRows(작성 화면이 만든 서브 줄의 ROW_NO)에 있으면 서브 줄 ②없으면(공개 링크는 CALC_JSON 을 안 읽는다·옛 자료) 줄 모양으로 :
	 *    규격·상품코드가 비고 비고가 「별도 청구」·「적용 안 함…」·「원가 포함…」 인 줄(작성 화면 payload 가 서브 줄에 적는 글자).
	 *  맨 첫 줄은 딸릴 품목이 없으므로 서브 줄로 보지 않는다. 돌려주는 배열은 lines 와 같은 차례. */
	public static boolean[] quoteSubFlags(java.util.Map<String,Object> mst, java.util.List<java.util.Map<String,Object>> lines) {
		java.util.Set<Integer> gen = new java.util.HashSet<Integer>();
		String cj = mst == null ? "" : scStr(mst.get("calcJson"));
		java.util.regex.Matcher gm = java.util.regex.Pattern.compile("\"genRows\"\\s*:\\s*\\[([0-9,\\s]*)\\]").matcher(cj);
		if (gm.find()) for (String t : gm.group(1).split(",")) { t = t.trim(); if (!t.isEmpty()) try { gen.add(Integer.valueOf(t)); } catch (Exception e) { /* 숫자 아님 — 건너뜀 */ } }
		boolean[] f = new boolean[lines == null ? 0 : lines.size()];
		for (int i = 1; i < f.length; i++) {
			java.util.Map<String,Object> l = lines.get(i);
			String rmk = scStr(l.get("remark")).trim();
			boolean byMark = scStr(l.get("spec")).trim().isEmpty() && scStr(l.get("prodCd")).trim().isEmpty()
				&& (rmk.equals("별도 청구") || rmk.startsWith("적용 안 함") || rmk.startsWith("원가 포함"));
			f[i] = gen.contains(Integer.valueOf((int) scNum(l.get("rowNo")))) || byMark;
		}
		return f;
	}
	@Override public byte[] buildQuoteXls(java.util.Map<String,Object> mst, java.util.List<java.util.Map<String,Object>> lines) throws Exception {
		/* ★★[확정 2026-09-28 「원가 포함 동판비·목형비는 품명에서 제외」] 원가 포함 품명비 줄은 엑셀에도 안 찍는다 —
		   단가에 이미 녹아 있어 단가·금액이 빈 줄로 나갔다. 근거 숫자는 견적서 비고에 그대로 있다.
		   새로 저장하는 견적서는 작성 화면이 줄 자체를 안 만들지만, 이미 저장된 견적서는 DB 에 남아 있으므로 여기서 거른다(인쇄 quotePrint.jsp 와 같은 판정). */
		java.util.List<java.util.Map<String,Object>> keep = new java.util.ArrayList<java.util.Map<String,Object>>();
		for (java.util.Map<String,Object> l : lines) {
			boolean costOnly = scNum(l.get("unitPrice")) == 0 && scNum(l.get("amt")) == 0 && scStr(l.get("remark")).startsWith("원가 포함");
			if (!costOnly) keep.add(l);
		}
		lines = keep;
		boolean two = !scStr(mst.get("price2Nm")).isEmpty();
		java.io.InputStream in = UserServiceImpl.class.getClassLoader().getResourceAsStream(two ? "quote_tpl2.xls" : "quote_tpl1.xls");
		if (in == null) throw new Exception("견적서 양식 파일(quote_tpl" + (two ? 2 : 1) + ".xls)이 없습니다.");
		org.apache.poi.hssf.usermodel.HSSFWorkbook wb = new org.apache.poi.hssf.usermodel.HSSFWorkbook(in);
		try {
			org.apache.poi.ss.usermodel.Sheet sh = wb.getSheetAt(0);
			/* 시트 이름 = 문서번호 (2026-09-18 「상단 문서번호 시트에」 — 종전엔 양식 파일의 시트 이름(0729)이 그대로 나갔다). 엑셀 시트 이름 금지 글자·31자 제한만 걸러 준다 */
			String shNm = scStr(mst.get("docNo")).replaceAll("[\\\\/:?*\\[\\]]", "-").trim();
			if (shNm.length() > 31) shNm = shNm.substring(0, 31);
			if (!shNm.isEmpty()) wb.setSheetName(0, shNm);
			org.apache.poi.ss.usermodel.DataFormatter df = new org.apache.poi.ss.usermodel.DataFormatter();
			int hdr = -1, cName = -1, cSpec = -1, cUnit = -1, cQty = -1, cP1 = -1, cA1 = -1, cP2 = -1, cA2 = -1, cRmk = -1, cMaker = -1; boolean twoRow = false;
			int ceoRow = -1, ceoCol = -1;   /* 「대표이사」 값 칸 — 회사 도장을 겹쳐 찍는 자리 (2026-09-19) */
			/* ★「제조」도 아는 머리글이다 (2026-09-28) — 아래 «묶음 이름(센터배송·택배출고)» 갈아 끼우기가 <모르는 머리글 앞 2개>를 골라 덮으므로,
			   빼 놓으면 양식에 제조 칸을 넣는 순간 그 칸이 「센터배송」으로 덮인다 */
			java.util.Set<String> known = new java.util.HashSet<String>(java.util.Arrays.asList("품명","품목","규격","단위","수량","단가","금액","비고","공급가액","제조","box","ea"));
			for (int r = 0; r <= sh.getLastRowNum(); r++) {
				org.apache.poi.ss.usermodel.Row row = sh.getRow(r); if (row == null) continue;
				java.util.TreeMap<Integer,String> cells = qzRowText(row, df);
				if (cells.isEmpty()) continue;
				for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
					String k = qzKey(e.getValue()); java.util.Map.Entry<Integer,String> nv = cells.higherEntry(e.getKey());
					int vc = (nv == null || nv.getKey() > e.getKey() + 2) ? e.getKey() + 1 : nv.getKey();
					if ("문서번호".equals(k)) qzSet(row, vc, scStr(mst.get("docNo")));
					else if ("수신".equals(k)) qzSet(row, vc, scStr(mst.get("recvNm")));
					else if ("견적일".equals(k) || "견적일자".equals(k)) {
						String d = scStr(mst.get("quoteDt")); org.apache.poi.ss.usermodel.Cell c = qzCellOf(row, vc);
						if (d.length() == 8) c.setCellValue(new java.text.SimpleDateFormat("yyyyMMdd").parse(d)); else c.setCellValue("");
					}
					else if ("담당자".equals(k)) qzSet(row, vc, scStr(mst.get("mgrNm")));
					else if (("대표이사".equals(k) || "대표자".equals(k) || "성명".equals(k)) && ceoRow < 0) { ceoRow = r; ceoCol = vc; }   /* 값은 양식 그대로 — 자리만 기억 */
					else if ("유효기간".equals(k)) qzSet(row, vc, scStr(mst.get("validTxt")));
					else if ("업태".equals(k) && !scStr(mst.get("supBizCond")).isEmpty()) qzSet(row, vc, scStr(mst.get("supBizCond")));   /* 업태 = 기준정보(회사 정보) (2026-10-01 「업태 기준정보 읽어서 — 제조가 빠짐」). 비면 양식 값 그대로 */
					else if (e.getValue().indexOf("견적을") >= 0 && e.getValue().indexOf("드립니다") >= 0 && !scStr(mst.get("titleTxt")).isEmpty()) qzSet(row, e.getKey(), scStr(mst.get("titleTxt")));
				}
				boolean hn = false, hq = false;
				for (String v : cells.values()) { String k = qzKey(v); if (k.startsWith("품명") || k.startsWith("품목")) hn = true; if ("수량".equals(k)) hq = true; }
				if (hn && hq && hdr < 0) {
					hdr = r;
					for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
						String k = qzKey(e.getValue());
						if (k.startsWith("품명") || k.startsWith("품목")) cName = e.getKey(); else if (k.startsWith("규격")) cSpec = e.getKey();
						else if ("단위".equals(k)) cUnit = e.getKey(); else if ("수량".equals(k)) cQty = e.getKey(); else if (k.startsWith("비고")) cRmk = e.getKey();
						/* 제조사 (2026-09-28) — 양식(quote_tpl1/2.xls)에 「제조」 칸이 있을 때만 채운다. 지금 두 양식에는 없어 그냥 건너뛴다 */
						else if (k.startsWith("제조")) cMaker = e.getKey();
					}
					java.util.TreeMap<Integer,String> sub = qzRowText(sh.getRow(r + 1), df);
					for (String v : sub.values()) { String k = qzKey(v).toLowerCase(); if ("단가".equals(k) || "금액".equals(k) || "box".equals(k) || "ea".equals(k)) twoRow = true; }
					java.util.List<int[]> pcs = new java.util.ArrayList<int[]>();
					java.util.TreeMap<Integer,String> pr = twoRow ? sub : cells;
					for (int pass = 0; pass < 2 && pcs.isEmpty(); pass++) {
						java.util.TreeMap<Integer,String> src = (pass == 0) ? pr : cells;
						for (java.util.Map.Entry<Integer,String> e : src.entrySet()) {
							String k = qzKey(e.getValue());
							if ("단가".equals(k)) pcs.add(new int[]{ e.getKey(), -1 });
							else if (("금액".equals(k) || "공급가액".equals(k)) && !pcs.isEmpty() && pcs.get(pcs.size() - 1)[1] < 0) pcs.get(pcs.size() - 1)[1] = e.getKey();
						}
					}
					if (!pcs.isEmpty()) { cP1 = pcs.get(0)[0]; cA1 = pcs.get(0)[1]; }
					if (pcs.size() > 1) { cP2 = pcs.get(1)[0]; cA2 = pcs.get(1)[1]; }
					/* 두 줄 머리의 묶음 이름(센터배송·택배출고) → 견적서에 적힌 이름으로 */
					if (two && twoRow) {
						int g = 0;
						for (java.util.Map.Entry<Integer,String> e : cells.entrySet()) {
							String k = qzKey(e.getValue()).toLowerCase(); boolean kn = false; for (String s : known) if (k.startsWith(s)) kn = true;
							if (kn) continue;
							String nm = scStr(mst.get(g == 0 ? "price1Nm" : "price2Nm")); if (!nm.isEmpty()) qzSet(row, e.getKey(), nm);
							if (++g >= 2) break;
						}
					}
				}
			}
			if (hdr < 0 || cName < 0 || cQty < 0) throw new Exception("양식에서 품목 머리줄(품명·수량)을 찾지 못했습니다.");
			int start = hdr + (twoRow ? 2 : 1);
			int rmkRow = -1;
			for (int r = start; r <= sh.getLastRowNum(); r++) {
				java.util.TreeMap<Integer,String> cells = qzRowText(sh.getRow(r), df);
				if (!cells.isEmpty() && qzKey(cells.firstEntry().getValue()).startsWith("비고") && cells.firstKey() <= Math.max(0, cName)) { rmkRow = r; break; }
			}
			int tplRows = rmkRow < 0 ? 2 : rmkRow - start;
			int need = Math.max(1, lines.size());
			if (need > tplRows) {
				int add = need - tplRows, last = sh.getLastRowNum();
				org.apache.poi.ss.usermodel.Row src = sh.getRow(start + tplRows - 1);
				java.util.List<int[]> srcMerges = new java.util.ArrayList<int[]>();
				for (int i = 0; i < sh.getNumMergedRegions(); i++) {
					org.apache.poi.ss.util.CellRangeAddress m = sh.getMergedRegion(i);
					if (src != null && m.getFirstRow() == src.getRowNum() && m.getLastRow() == src.getRowNum()) srcMerges.add(new int[]{ m.getFirstColumn(), m.getLastColumn() });
				}
				if (start + tplRows <= last) sh.shiftRows(start + tplRows, last, add, true, false);
				for (int k = 0; k < add; k++) {
					int rn = start + tplRows + k;
					org.apache.poi.ss.usermodel.Row nr = sh.getRow(rn); if (nr == null) nr = sh.createRow(rn);
					if (src != null) {
						nr.setHeight(src.getHeight());
						for (int c = 0; c < src.getLastCellNum(); c++) {
							org.apache.poi.ss.usermodel.Cell sc = src.getCell(c); if (sc == null) continue;
							org.apache.poi.ss.usermodel.Cell nc = nr.getCell(c); if (nc == null) nc = nr.createCell(c);
							nc.setCellStyle(sc.getCellStyle());
						}
					}
					for (int[] m : srcMerges) sh.addMergedRegion(new org.apache.poi.ss.util.CellRangeAddress(rn, rn, m[0], m[1]));
				}
			}
			/* ★순번 칸 (2026-09-29 「견적서 엑셀출력도 순번해줘요」) — 인쇄(quotePrint.jsp)와 같게 맨 앞에 순번(1,2,3…).
			   양식(quote_tpl1/2.xls)에는 순번 칸이 없고 품명이 두 칸 병합(A:B)이라, 그 병합을 풀어 <앞 칸 = 순번 · 뒤 칸 = 품명>으로 쓴다(양식 파일은 그대로).
			   품명이 병합이 아니거나 바로 뒤 칸이 규격이면 손대지 않는다(순번 없이 종전대로). 원가 포함 품명비 줄은 위에서 이미 빠져 번호에서도 빠진다. */
			int cNo = -1;
			{
				int rowsAll0 = Math.max(need, tplRows);
				boolean pair = false;
				for (int i = sh.getNumMergedRegions() - 1; i >= 0; i--) {
					org.apache.poi.ss.util.CellRangeAddress m = sh.getMergedRegion(i);
					if (m.getFirstColumn() == cName && m.getLastColumn() == cName + 1 && m.getFirstRow() >= start && m.getLastRow() < start + rowsAll0) pair = true;
				}
				if (pair && cSpec != cName + 1) {
					int hLast = hdr + (twoRow ? 1 : 0);
					for (int i = sh.getNumMergedRegions() - 1; i >= 0; i--) {
						org.apache.poi.ss.util.CellRangeAddress m = sh.getMergedRegion(i);
						if (m.getFirstColumn() != cName || m.getLastColumn() != cName + 1) continue;
						if ((m.getFirstRow() >= start && m.getLastRow() < start + rowsAll0) || (m.getFirstRow() >= hdr && m.getLastRow() <= hLast)) sh.removeMergedRegion(i);
					}
					org.apache.poi.ss.usermodel.Row h = sh.getRow(hdr);
					org.apache.poi.ss.usermodel.Cell ha = qzCellOf(h, cName), hb = qzCellOf(h, cName + 1);
					String hTxt = df.formatCellValue(ha).trim();
					hb.setCellStyle(ha.getCellStyle()); qzSet(h, cName + 1, hTxt.isEmpty() ? "품명" : hTxt); qzSet(h, cName, "순번");
					if (hLast > hdr) {
						org.apache.poi.ss.usermodel.Row h2r = sh.getRow(hLast); if (h2r == null) h2r = sh.createRow(hLast);
						qzCellOf(h2r, cName + 1).setCellStyle(qzCellOf(h2r, cName).getCellStyle());
						sh.addMergedRegion(new org.apache.poi.ss.util.CellRangeAddress(hdr, hLast, cName, cName));
						sh.addMergedRegion(new org.apache.poi.ss.util.CellRangeAddress(hdr, hLast, cName + 1, cName + 1));
					}
					java.util.Map<Short,org.apache.poi.ss.usermodel.CellStyle> ctr = new java.util.HashMap<Short,org.apache.poi.ss.usermodel.CellStyle>();
					for (int i = 0; i < rowsAll0; i++) {
						org.apache.poi.ss.usermodel.Row row = sh.getRow(start + i); if (row == null) row = sh.createRow(start + i);
						org.apache.poi.ss.usermodel.Cell a = qzCellOf(row, cName), b = qzCellOf(row, cName + 1);
						org.apache.poi.ss.usermodel.CellStyle as = a.getCellStyle(); b.setCellStyle(as);
						org.apache.poi.ss.usermodel.CellStyle cs = ctr.get(as.getIndex());
						if (cs == null) { cs = wb.createCellStyle(); cs.cloneStyleFrom(as); cs.setAlignment(org.apache.poi.ss.usermodel.HorizontalAlignment.CENTER); ctr.put(as.getIndex(), cs); }
						a.setCellStyle(cs);
					}
					/* 품명 칸이 한 칸 줄었으니 규격에서 조금 덜어 품명에 준다(인쇄 폭 합계는 그대로) */
					if (cSpec >= 0 && sh.getColumnWidth(cSpec) > 3000) { int mv = 700; sh.setColumnWidth(cSpec, sh.getColumnWidth(cSpec) - mv); sh.setColumnWidth(cName + 1, sh.getColumnWidth(cName + 1) + mv); }
					cNo = cName; cName = cName + 1;
				}
			}
			/* ★같은 품명 잇단 줄(MOQ 변형 — 2026-11-11) = 한 묶음 : 순번은 묶음마다, 품명·순번 칸은 세로 병합(인쇄 quoteNmSpan 과 같은 판정 — 품명·제조사 같음) */
			/* ★품명비(동판·목형) 서브 줄은 순번을 세지 않고 <그 품목의 순번 칸에 함께 묶인다> (2026-11-13 「동판·목형은 번호 카운트 안 함 · 품목 번호 따라가게」) —
			     noSpan = 순번 칸 세로 병합 줄 수(품목 줄 + MOQ 변형 줄 + 딸린 서브 줄). 서브 줄의 품명 칸은 따로(동판비·목형비 글자가 보여야 한다). */
			int[] grpSpan = new int[lines.size()], grpNo = new int[lines.size()], noSpan = new int[lines.size()];
			boolean[] subLn = quoteSubFlags(mst, lines);
			{ int gi = 0, gno = 0; while (gi < lines.size()) { String nm = scStr(lines.get(gi).get("prodNm")).trim(), mk = scStr(lines.get(gi).get("makerNm")).trim(); int gj = gi + 1;
				while (gj < lines.size() && !subLn[gj] && !nm.isEmpty() && nm.equals(scStr(lines.get(gj).get("prodNm")).trim()) && mk.equals(scStr(lines.get(gj).get("makerNm")).trim())) gj++;
				int gk = gj; while (gk < lines.size() && subLn[gk]) gk++;   /* 딸린 서브 줄 */
				gno++; grpSpan[gi] = gj - gi; grpNo[gi] = gno; noSpan[gi] = gk - gi;
				for (int k = gi + 1; k < gj; k++) { grpSpan[k] = 0; grpNo[k] = 0; noSpan[k] = 0; }
				for (int k = gj; k < gk; k++) { grpSpan[k] = 1; grpNo[k] = 0; noSpan[k] = 0; }
				gi = gk; } }
			for (int i = 0; i < Math.max(need, tplRows); i++) {
				org.apache.poi.ss.usermodel.Row row = sh.getRow(start + i); if (row == null) row = sh.createRow(start + i);
				java.util.Map<String,Object> l = i < lines.size() ? lines.get(i) : null;
				if (cNo >= 0) qzNumSet(row, cNo, (l == null || grpNo[i] == 0) ? null : Integer.valueOf(grpNo[i]));   /* 순번 (2026-09-29) — 묶음마다 (2026-11-11) */
				qzSet(row, cName, (l == null || grpSpan[i] == 0) ? "" : scStr(l.get("prodNm")));
				if (cSpec >= 0) qzSet(row, cSpec, l == null ? "" : scStr(l.get("spec")));
				if (cMaker >= 0) qzSet(row, cMaker, l == null ? "" : scStr(l.get("makerNm")));
				qzNumSet(row, cUnit, l == null ? null : l.get("boxQty"));
				qzNumSet(row, cQty, l == null ? null : l.get("qty"));
				boolean zero1 = l != null && scNum(l.get("unitPrice")) == 0 && scNum(l.get("amt")) == 0;   /* 원가 포함 품명비 표시 줄(2026-09-18) — 0 대신 빈칸, 근거는 비고에 */
				qzNumSet(row, cP1, (l == null || zero1) ? null : l.get("unitPrice"));
				qzNumSet(row, cA1, (l == null || zero1) ? null : l.get("amt"));
				if (two) {   /* 둘째 묶음 단가가 없는 줄(0)은 원본처럼 빈칸 */
					Object p2 = l == null ? null : l.get("unitPrice2"), a2 = l == null ? null : l.get("amt2");
					qzNumSet(row, cP2, (p2 == null || scNum(p2) == 0) ? null : p2); qzNumSet(row, cA2, (a2 == null || scNum(a2) == 0) ? null : a2);
				}
				if (cRmk >= 0) qzSet(row, cRmk, l == null ? "" : scStr(l.get("remark")));
			}
			for (int i = 0; i < lines.size(); i++) if (grpSpan[i] > 1) {   /* 세로 병합 — 양식 칸이 가로 병합돼 겹치면(POI 가 막음) 병합만 건너뛴다(품명은 첫 줄에만 적혀 있다) */
				try { sh.addMergedRegion(new org.apache.poi.ss.util.CellRangeAddress(start + i, start + i + grpSpan[i] - 1, cName, cName)); } catch (Exception e) { LOGGER.error(" buildQuoteXls 품명 병합 WARN : " + e.getMessage()); }
			}
			if (cNo >= 0) for (int i = 0; i < lines.size(); i++) if (noSpan[i] > 1) {   /* 순번 칸 = 품목 줄 + MOQ 줄 + 딸린 동판·목형 줄까지 (2026-11-13) */
				try { sh.addMergedRegion(new org.apache.poi.ss.util.CellRangeAddress(start + i, start + i + noSpan[i] - 1, cNo, cNo)); } catch (Exception e) { LOGGER.error(" buildQuoteXls 순번 병합 WARN : " + e.getMessage()); }
			}
			int rr = start + Math.max(need, tplRows);
			org.apache.poi.ss.usermodel.Row rrow = sh.getRow(rr);
			if (rrow != null) {
				java.util.TreeMap<Integer,String> cells = qzRowText(rrow, df);
				String rem = scStr(mst.get("remark")).replace("\r", "").replace("\n", " / ");
				if (!cells.isEmpty()) {
					int fc = cells.firstKey(); String first = cells.firstEntry().getValue();
					if (qzKey(first).replaceAll("[:：]", "").equals("비고")) { java.util.Map.Entry<Integer,String> nv = cells.higherEntry(fc); qzSet(rrow, nv == null ? fc + 2 : nv.getKey(), rem); }
					else if (qzKey(first).startsWith("비고")) qzSet(rrow, fc, "비고 : " + rem);
				}
			}
			/* 강조 색 적용 */
			{
				java.util.Map<String,org.apache.poi.ss.usermodel.CellStyle> cache = new java.util.HashMap<String,org.apache.poi.ss.usermodel.CellStyle>();
				short RED = org.apache.poi.hssf.util.HSSFColor.HSSFColorPredefined.RED.getIndex(), BLUE = org.apache.poi.hssf.util.HSSFColor.HSSFColorPredefined.BLUE.getIndex();
				int rowsAll = Math.max(need, tplRows);
				for (int i = 0; i < rowsAll; i++) {
					org.apache.poi.ss.usermodel.Row row = sh.getRow(start + i); if (row == null) continue;
					if (cRmk >= 0) qzColor(wb, row, cRmk, RED, cache);
					if (two) { qzColor(wb, row, cP2, RED, cache); qzColor(wb, row, cA2, RED, cache); }
				}
				org.apache.poi.ss.usermodel.Row h1 = sh.getRow(hdr), h2 = twoRow ? sh.getRow(hdr + 1) : null;
				if (two) {
					if (h2 != null) { qzColor(wb, h2, cP2, RED, cache); qzColor(wb, h2, cA2, RED, cache); qzColor(wb, h1, cP2, RED, cache); qzColor(wb, h1, cP1, BLUE, cache); }
					else { qzColor(wb, h1, cP2, RED, cache); qzColor(wb, h1, cA2, RED, cache); }
				}
				if (rrow != null) { java.util.TreeMap<Integer,String> rc = qzRowText(rrow, df); for (Integer c : rc.keySet()) qzColor(wb, rrow, c, RED, cache); }
			}
			try { wb.getCreationHelper().createFormulaEvaluator().evaluateAll(); } catch (Exception e) { /* 수식이 있어도 값은 넣어 뒀다 */ }
			quoteXlsStamp(wb, sh, scStr(mst.get("stampImg")), ceoRow, ceoCol);
			java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream();
			wb.write(bo);
			return bo.toByteArray();
		} finally { wb.close(); in.close(); }
	}
	/* 견적서 엑셀에 회사 도장 (2026-09-19 「발주서·견적서·거래명세표 나갈 때 회사 도장」) — 「대표이사」 값(이름) 끝에 겹쳐 찍는다.
	   ・도장 = 회사 정보 수정 ② 에서 올린 data URL(PNG·JPEG 만 — HSSF 가 받는 그림 형식). 없거나 형식이 다르면 아무것도 안 한다.
	   ・⚠getDrawingPatriarch() 를 먼저 — createDrawingPatriarch() 는 양식에 이미 있는 그림·도형을 지운다(HSSF).
	   ・⚠pic.resize() 를 쓰지 않는다 — 그림의 DPI·기본 글꼴 폭으로 크기를 다시 셈해 엑셀에서 <아주 작게> 찍혔다(2026-09-19 「엑셀은 너무 작게」).
	     ⇒ 시작·끝 칸과 칸 안 오프셋(dx 1/1024 · dy 1/256)을 직접 셈해 <정한 픽셀 크기>로 박는다.
	   ・크기 = 높이 약 56px(칸보다 조금 크게, 위아래 줄로 살짝 넘침 — 실제 도장 찍은 모양), 가로 = 이름 글자 끝을 반쯤 덮는 자리. 실패해도 엑셀은 그대로 나간다. */
	private static final double STAMP_XLS_H = 58;   /* 2026-10-27 사용자 「도장 조금 크게」 46→58 (인쇄 화면 quotePrint 도 44→56px) */
	private static double xlsColPx(org.apache.poi.ss.usermodel.Sheet sh, int c) { return Math.max(4, sh.getColumnWidth(c) / 256.0 * 7 + 5); }
	private static double xlsRowPx(org.apache.poi.ss.usermodel.Sheet sh, int r) { org.apache.poi.ss.usermodel.Row rw = sh.getRow(r); return Math.max(4, (rw == null ? sh.getDefaultRowHeightInPoints() : rw.getHeightInPoints()) * 96 / 72.0); }
	private static void quoteXlsStamp(org.apache.poi.hssf.usermodel.HSSFWorkbook wb, org.apache.poi.ss.usermodel.Sheet sh0, String dataUrl, int row, int col) {
		try {
			if (row < 0 || col < 0 || dataUrl == null) return;
			java.util.regex.Matcher m = java.util.regex.Pattern.compile("^data:image/(png|jpeg|jpg);base64,(.+)$", java.util.regex.Pattern.DOTALL).matcher(dataUrl.trim());
			if (!m.find()) return;
			byte[] img = java.util.Base64.getMimeDecoder().decode(m.group(2));
			java.awt.image.BufferedImage bi = javax.imageio.ImageIO.read(new java.io.ByteArrayInputStream(img));
			if (bi == null || bi.getHeight() <= 0 || bi.getWidth() <= 0) return;
			int type = "png".equals(m.group(1)) ? org.apache.poi.ss.usermodel.Workbook.PICTURE_TYPE_PNG : org.apache.poi.ss.usermodel.Workbook.PICTURE_TYPE_JPEG;
			org.apache.poi.hssf.usermodel.HSSFSheet sh = (org.apache.poi.hssf.usermodel.HSSFSheet) sh0;
			/* 값 칸이 병합(E~H)이면 그 영역 전체 폭을 쓴다 */
			int c0 = col, c1 = col;
			for (int i = 0; i < sh.getNumMergedRegions(); i++) {
				org.apache.poi.ss.util.CellRangeAddress ra = sh.getMergedRegion(i);
				if (ra.isInRange(row, col)) { c0 = ra.getFirstColumn(); c1 = ra.getLastColumn(); break; }
			}
			double regW = 0; for (int c = c0; c <= c1; c++) regW += xlsColPx(sh, c);
			/* 이름 글자 폭 근사(맑은 고딕 11pt : 한글 15px · 빈칸 4px · 그 밖 8px) + 왼쪽 여백 3px */
			String nm = ""; org.apache.poi.ss.usermodel.Row r0 = sh.getRow(row);
			if (r0 != null && r0.getCell(c0) != null) nm = new org.apache.poi.ss.usermodel.DataFormatter().formatCellValue(r0.getCell(c0)).trim();
			double txtW = 3; for (char ch : nm.toCharArray()) txtW += ch == ' ' ? 4 : (ch >= 0xAC00 && ch <= 0xD7A3 ? 15 : 8);
			double hPx = STAMP_XLS_H, wPx = hPx * bi.getWidth() / (double) bi.getHeight();
			double x = nm.isEmpty() ? regW / 2 - wPx / 2 : txtW - wPx * 0.15;     /* 이름 바로 뒤 — 끝 글자에 살짝만 걸친다 (2026-09-19 「위치 조정」) */
			if (x + wPx > regW - 2) x = regW - 2 - wPx;
			if (x < 0) x = 0;
			if (wPx > regW) { wPx = regW; hPx = wPx * bi.getHeight() / (double) bi.getWidth(); x = 0; }
			double y = xlsRowPx(sh, row) / 2 - hPx / 2;                              /* 칸 세로 가운데 — 음수면 윗줄로 */
			/* 픽셀 → (칸, 칸 안 오프셋) */
			int ca = c0; double xa = x; while (ca < c1 && xa >= xlsColPx(sh, ca)) { xa -= xlsColPx(sh, ca); ca++; }
			int cb = ca; double xb = xa + wPx; while (xb > xlsColPx(sh, cb) && cb < c1 + 20) { xb -= xlsColPx(sh, cb); cb++; }
			int ra = row; double ya = y; while (ya < 0 && ra > 0) { ra--; ya += xlsRowPx(sh, ra); } if (ya < 0) ya = 0;
			while (ya >= xlsRowPx(sh, ra)) { ya -= xlsRowPx(sh, ra); ra++; }
			int rb = ra; double yb = ya + hPx; while (yb > xlsRowPx(sh, rb)) { yb -= xlsRowPx(sh, rb); rb++; }
			int dx1 = (int) Math.min(1023, Math.round(xa / xlsColPx(sh, ca) * 1023)), dx2 = (int) Math.min(1023, Math.round(xb / xlsColPx(sh, cb) * 1023));
			int dy1 = (int) Math.min(255, Math.round(ya / xlsRowPx(sh, ra) * 255)), dy2 = (int) Math.min(255, Math.round(yb / xlsRowPx(sh, rb) * 255));
			int idx = wb.addPicture(img, type);
			org.apache.poi.hssf.usermodel.HSSFPatriarch pa = sh.getDrawingPatriarch();
			if (pa == null) pa = sh.createDrawingPatriarch();
			org.apache.poi.hssf.usermodel.HSSFClientAnchor an = new org.apache.poi.hssf.usermodel.HSSFClientAnchor(dx1, dy1, dx2, dy2, (short) ca, ra, (short) cb, rb);
			an.setAnchorType(org.apache.poi.ss.usermodel.ClientAnchor.AnchorType.MOVE_DONT_RESIZE);
			org.apache.poi.hssf.usermodel.HSSFPicture pic = pa.createPicture(an, idx);
			pic.setLineStyle(org.apache.poi.hssf.usermodel.HSSFShape.LINESTYLE_NONE);   /* 그림 테두리(회색 네모) 없앰 */
			pic.setNoFill(true);
		} catch (Throwable e) { /* 도장만 빠지고 엑셀은 나간다 */ }
	}
	/* 문서번호 = 'Konet' + 견적일 yyMMdd + '-' + 두 자리 차례 (표본 Konet260729-01 과 같은 꼴). 그날 번호가 이미 있으면 다음 번호 */
	/* ★문서번호 = 'Konet' + 견적일 yyMMdd + '-' + <그 담당자의 그 날짜 다음 번호> (2026-10-01 「담당자에 문서번호 증가로 보면 됨 · 해당년월일에」).
	     종전엔 그 날짜의 몇 번째 견적서냐였다. 이제 (회사·DOC_BASE·담당자) 안에서 1 씩 늘어난다 — 새 견적서든 제출완료 뒤 개정판이든 같은 셈.
	     담당자가 다르면 같은 날짜라도 -01 부터. docBase 를 주면 그 머리를 그대로 쓴다.
	     ★개정판 미리 보기는 quoteDt·docBase 를 둘 다 비워 부른다 → 오늘 날짜 머리(개정판 번호의 날짜 = 고친 날 · 2026-10-01 사용자 지시 — saveQuote ③). */
	@Override public String nextQuoteNo(String compCd, String quoteDt, String mgrNm, String docBase) throws Exception {
		String base = docBase == null ? "" : docBase.trim();
		if (base.isEmpty()) {
			String d = quoteDt == null ? "" : quoteDt.replaceAll("[^0-9]", "");
			if (d.length() != 8) d = new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
			base = "Konet" + d.substring(2);
		}
		return quoteRevDocNo(compCd, base, mgrNm == null ? "" : mgrNm.trim(), 0);
	}
	/** base-NN 의 다음 번호 — (회사·base·담당자) 최대 판 + 1 부터, 이미 살아 있는 문서번호는 건너뛴다(옛 자료의 「그 날 두 번째」 번호와 안 겹치게). minRev 보다 큰 번호. */
	private String quoteRevDocNo(String compCd, String base, String mgrNm, int minRev) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("docBase", base); p.put("mgrNm", mgrNm);
		int n = Math.max(mapper.selectQuoteMaxRev(p), minRev) + 1;
		for (int guard = 0; guard < 99; guard++) {
			String cand = base + "-" + (n < 10 ? "0" + n : String.valueOf(n));
			java.util.Map<String,Object> k = new java.util.HashMap<String,Object>(); k.put("compCd", compCd); k.put("docNo", cand); k.put("mgrNm", mgrNm);   // 같은 담당자 안에서만 겹침을 본다
			if (mapper.selectQuoteByDoc(k) == null) return cand;
			n++;
		}
		return base + "-" + n;
	}
	/** 문서번호 → [머리, 판] — 'Konet261001-02' → Konet261001 · 2. 뒤가 숫자가 아니면 통째가 머리 · 판 1 */
	private static String[] quoteBaseRev(String docNo) {
		String d = docNo == null ? "" : docNo.trim(); int k = d.lastIndexOf('-');
		if (k > 0 && d.substring(k + 1).matches("[0-9]{1,6}")) return new String[]{ d.substring(0, k), String.valueOf(Integer.parseInt(d.substring(k + 1))) };
		return new String[]{ d, "1" };
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectQuoteRevHist(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteRevHist(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectQuoteCompare(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteCompare(p); }
	/* 자동연계 견적 작성 (2026-11-18) — 지난 견적서 머리(+CALC_JSON)·품목 줄. 조회만 */
	@Override public java.util.List<java.util.Map<String,Object>> selectQuoteHistDocs(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteHistDocs(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectQuoteHistLines(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteHistLines(p); }

	/* ===== DC 발주 (2026-09-17) — 입고예약서·발주서에서 읽은 줄을 TBL_SHIPOUT_MST 에 PROD_KIND='DC' 로.
	   납기일자별로 한 배치(JOB_SEQ = 그 날·출고장의 다음 번호). 같은 (납기일자, 품목코드) 활성 DC 줄은 먼저 이력(N)으로 닫는다.
	   품목 해석(매칭코드 → 우리 품목)은 발주현황표 업로드와 같은 resolveShipoutProd. 재고 원장 재동기화는 컨트롤러가 한다. ===== */
	@Override public int saveDcPo(java.util.List<egovframework.konet.user.model.ShipoutDTO> rows, String user, String ip, String compCd) throws Exception {
		if (rows == null || rows.isEmpty()) return 0;
		java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>> g = new java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>>();
		for (egovframework.konet.user.model.ShipoutDTO r : rows) {
			String k = scStr(r.getDlvDt()).replace("-", "") + "|" + scStr(r.getDcCd());
			java.util.List<egovframework.konet.user.model.ShipoutDTO> l = g.get(k);
			if (l == null) { l = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>(); g.put(k, l); }
			l.add(r);
		}
		int n = 0;
		for (java.util.List<egovframework.konet.user.model.ShipoutDTO> grp : g.values()) {
			egovframework.konet.user.model.ShipoutDTO head = grp.get(0);
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
				p.put("compCd", compCd); p.put("dlvDt", r.getDlvDt()); p.put("itemCd", r.getItemCd()); p.put("regUser", user); p.put("regIp", ip);
				mapper.markDcPoReplace(p);
			}
			head.setCompCd(compCd);
			int jobSeq = mapper.getShipoutNextJobSeq(head);
			int seq = 0;
			java.util.List<egovframework.konet.user.model.ShipoutDTO> buf = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				r.setCompCd(compCd); r.setJobSeq(jobSeq); r.setActionYn("Y"); r.setRowNo(++seq);
				r.setProdKind("DC"); r.setRegUser(user); r.setRegIp(ip);
				/* 매입처 채우기 (2026-09-21) — DC 발주 자료엔 매입처가 없다 → 상품 마스터(서브코드면 주코드 상품)의 매입처. 못 찾으면 빈 채로 둔다 */
				if (scStr(r.getVendorCd()).isEmpty() && !scStr(r.getItemCd()).isEmpty()) {
					java.util.Map<String,Object> vq = new java.util.HashMap<String,Object>(); vq.put("compCd", compCd); vq.put("itemCd", scStr(r.getItemCd()));
					java.util.Map<String,Object> pv = mapper.selectProdVendorOfItem(vq);
					if (pv != null) { r.setVendorCd(scStr(pv.get("vendorCd"))); r.setVendorNm(scStr(pv.get("vendorNm"))); }
				}
				buf.add(r); n++;
				if (buf.size() >= 40) { mapper.insertShipoutMstBulk(buf); buf.clear(); }   // 한 문장 파라미터 상한(2,100) — 발주현황표 업로드와 같은 40행
			}
			if (!buf.isEmpty()) mapper.insertShipoutMstBulk(buf);
			egovframework.konet.user.model.ProdXrefDTO rx = new egovframework.konet.user.model.ProdXrefDTO();
			rx.setJobSeq(Long.valueOf(jobSeq)); rx.setDlvDt(head.getDlvDt()); rx.setDcCd(head.getDcCd()); rx.setCompCd(compCd);
			resolveShipoutProd(rx);
		}
		return n;
	}
	/* 토더 발주 등록 (2026-09-21) — saveDcPo 와 같은 틀. 다른 점 : PROD_KIND='TD', 다시 올림 판정 = (발주번호, 배송지명, 상품명),
	   BIZ_CD·ITEM_CD 는 화면에서 넣은 값. 묶음 = (납기일자, 출고장 TODER) 마다 새 배치. 매입처는 상품 마스터에서 채운다 */
	@Override public int saveTdPo(java.util.List<egovframework.konet.user.model.ShipoutDTO> rows, String user, String ip, String compCd) throws Exception {
		if (rows == null || rows.isEmpty()) return 0;
		java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>> g = new java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>>();
		for (egovframework.konet.user.model.ShipoutDTO r : rows) {
			String k = scStr(r.getDlvDt()).replace("-", "") + "|" + scStr(r.getDcCd());
			java.util.List<egovframework.konet.user.model.ShipoutDTO> l = g.get(k);
			if (l == null) { l = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>(); g.put(k, l); }
			l.add(r);
		}
		int n = 0;
		for (java.util.List<egovframework.konet.user.model.ShipoutDTO> grp : g.values()) {
			egovframework.konet.user.model.ShipoutDTO head = grp.get(0);
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
				p.put("compCd", compCd); p.put("ordNo", scStr(r.getOrdNo())); p.put("bizNm", scStr(r.getBizNm())); p.put("itemNm", scStr(r.getItemNm())); p.put("regUser", user); p.put("regIp", ip);
				mapper.markTdPoReplace(p);
			}
			head.setCompCd(compCd);
			int jobSeq = mapper.getShipoutNextJobSeq(head);
			int seq = 0;
			java.util.List<egovframework.konet.user.model.ShipoutDTO> buf = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				r.setCompCd(compCd); r.setJobSeq(jobSeq); r.setActionYn("Y"); r.setRowNo(++seq);
				r.setProdKind("TD"); r.setRegUser(user); r.setRegIp(ip);
				if (scStr(r.getVendorCd()).isEmpty() && !scStr(r.getItemCd()).isEmpty()) {
					java.util.Map<String,Object> vq = new java.util.HashMap<String,Object>(); vq.put("compCd", compCd); vq.put("itemCd", scStr(r.getItemCd()));
					java.util.Map<String,Object> pv = mapper.selectProdVendorOfItem(vq);
					if (pv != null) { r.setVendorCd(scStr(pv.get("vendorCd"))); r.setVendorNm(scStr(pv.get("vendorNm"))); }
				}
				buf.add(r); n++;
				if (buf.size() >= 40) { mapper.insertShipoutMstBulk(buf); buf.clear(); }
			}
			if (!buf.isEmpty()) mapper.insertShipoutMstBulk(buf);
			/* ★판매가(부가세 포함 — 토더 엑셀 「매입가」, 2026-09-22 「토더 = 매출」) — 공용 벌크 INSERT(삼성 발주현황표도 쓴다)는 안 건드리고 방금 넣은 줄마다 채운다 */
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				if (r.getSalePrice() == null) continue;
				java.util.Map<String,Object> pp = new java.util.HashMap<String,Object>();
				pp.put("compCd", compCd); pp.put("dlvDt", r.getDlvDt()); pp.put("jobSeq", jobSeq); pp.put("rowNo", r.getRowNo());
				pp.put("salePrice", java.math.BigDecimal.valueOf(r.getSalePrice()));
				mapper.updateTdPoPrice(pp);
			}
			egovframework.konet.user.model.ProdXrefDTO rx = new egovframework.konet.user.model.ProdXrefDTO();
			rx.setJobSeq(Long.valueOf(jobSeq)); rx.setDlvDt(head.getDlvDt()); rx.setDcCd(head.getDcCd()); rx.setCompCd(compCd);
			resolveShipoutProd(rx);
		}
		return n;
	}
	@Override public int deleteTdPo(java.util.List<java.util.Map<String,Object>> keys, String user, String ip, String compCd) throws Exception {
		int n = 0; if (keys == null) return 0;
		for (java.util.Map<String,Object> k : keys) {
			if (scStr(k.get("itemNm")).isEmpty() || scStr(k.get("bizNm")).isEmpty()) continue;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("ordNo", scStr(k.get("ordNo"))); p.put("bizNm", scStr(k.get("bizNm"))); p.put("itemNm", scStr(k.get("itemNm"))); p.put("regUser", user); p.put("regIp", ip);
			n += mapper.deleteTdPo(p);
		}
		return n;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectTdPoList(java.util.Map<String,Object> p) throws Exception { return mapper.selectTdPoList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectTdPoMap(java.util.Map<String,Object> p) throws Exception { return mapper.selectTdPoMap(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectTdCodeExist(java.util.Map<String,Object> p) throws Exception { return mapper.selectTdCodeExist(p); }
	/* 토더 발주 — 저장 뒤 코드 수정 (2026-09-22 「저장 후 품목코드·사업장코드 수정 가능하게」).
	   이름(토더 배송지명 / 상품명) 단위로 살아 있는 줄을 모두 고친다 — 코드는 이름에 붙는 값이고 다음 업로드의 자동 매칭도 이름 → 코드라서.
	   품목을 고치면 우리 상품을 비우고 다시 풀어(resolveShipoutProd) 재고 원장을 다시 만들 날짜를 돌려준다(컨트롤러가 dcResync).
	   사업장만 고치면 재고는 그대로다 — 원장은 품목·날짜로 합산돼 사업장을 안 본다. 돌려주는 값 = {n: 고친 줄 수, dates: 다시 맞출 날짜} */
	@Override public java.util.Map<String,Object> updateTdPoCode(String kind, String nm, String cd, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("kind", kind); p.put("nm", nm); p.put("cd", cd); p.put("regUser", user); p.put("regIp", ip);
		java.util.List<String> dates = mapper.selectTdPoDatesByName(p);
		int n;
		if ("item".equals(kind)) {
			java.util.Map<String,Object> vq = new java.util.HashMap<String,Object>(); vq.put("compCd", compCd); vq.put("itemCd", cd);
			java.util.Map<String,Object> pv = mapper.selectProdVendorOfItem(vq);
			p.put("vendorCd", pv == null ? null : scStr(pv.get("vendorCd"))); p.put("vendorNm", pv == null ? null : scStr(pv.get("vendorNm")));
			n = mapper.updateTdPoItemByName(p);
			egovframework.konet.user.model.ProdXrefDTO rx = new egovframework.konet.user.model.ProdXrefDTO();
			rx.setDcCd("TODER"); rx.setCompCd(compCd);   // 날짜·차수는 비움 = 토더 줄 중 우리 상품이 빈 것 전부
			resolveShipoutProd(rx);
		} else {
			n = mapper.updateTdPoBizByName(p);
			dates = new java.util.ArrayList<String>();   // 재고와 무관
		}
		res.put("n", n); res.put("dates", dates);
		return res;
	}
	/* 토더 발주 — 저장된 한 줄의 수량·판매가 고치기 (2026-09-22 「지금까지 반품은 수정으로 처리」).
	   키 = (발주번호, 배송지명, 상품명) — 삭제와 같다. 비고 끝에 「수정 옛값→새값」을 남긴다(누가·언제는 UPD_* 칸).
	   돌려주는 값 = 그 줄의 납기일자(재고 원장을 다시 만들 날짜) · 줄이 없으면 null. 매출은 조회 때 수량 × 판매가로 세므로 따로 할 일이 없다. */
	@Override public String updateTdPoRow(String ordNo, String bizNm, String itemNm, int qty, Double salePrice, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("ordNo", ordNo); p.put("bizNm", bizNm); p.put("itemNm", itemNm); p.put("regUser", user); p.put("regIp", ip);
		java.util.Map<String,Object> old = mapper.selectTdPoRow(p);
		if (old == null) return null;
		Object op = old.get("salePrice");
		String oldP = op == null ? "없음" : new java.math.BigDecimal(String.valueOf(op)).stripTrailingZeros().toPlainString();
		String newP = salePrice == null ? "없음" : java.math.BigDecimal.valueOf(salePrice).stripTrailingZeros().toPlainString();
		String note = " · 수정 " + new java.text.SimpleDateFormat("MM-dd HH:mm").format(new java.util.Date())
		            + " 수량 " + scStr(old.get("qty")) + "→" + qty + (oldP.equals(newP) ? "" : " 판매가 " + oldP + "→" + newP);
		p.put("qty", qty); p.put("salePrice", salePrice == null ? null : java.math.BigDecimal.valueOf(salePrice)); p.put("note", note);
		mapper.updateTdPoRow(p);
		return scStr(old.get("dlvDt"));
	}
	/* 동원홈푸드 등록 (2026-10-29 사용자 「대상 발주 등록 밑에 동원홈푸드 등록 메뉴 — 토더 등록 형태 · 매출·재고 직접 연계」) — saveTdPo 와 같은 틀.
	   다른 점 : 출고장 = DONGWON(「동원홈푸드」) · 다시 올림 판정(대체) 열쇠 = (주문번호, 순번, 상품명) — 동원 엑셀은 주문번호+순번이 줄마다 하나다 ·
	   저장 뒤 updateDwPoExtra 로 판매가(부가세 별도)·동원 상품코드(RCV_ITEM_CD)·받는 곳(RCV_NM·RCV_ADDR·RCV_TEL)을 줄마다 채운다.
	   종류는 토더와 같은 PROD_KIND='TD' — 매출·재고·마감·채권 조회가 모두 「TD + 거래처의 DC_CD」로 세므로 그대로 선다. 묶음 = 납기일자마다 새 배치. */
	@Override public int saveDwPo(java.util.List<egovframework.konet.user.model.ShipoutDTO> rows, String user, String ip, String compCd) throws Exception {
		if (rows == null || rows.isEmpty()) return 0;
		java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>> g = new java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>>();
		for (egovframework.konet.user.model.ShipoutDTO r : rows) {
			String k = scStr(r.getDlvDt()).replace("-", "");
			java.util.List<egovframework.konet.user.model.ShipoutDTO> l = g.get(k);
			if (l == null) { l = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>(); g.put(k, l); }
			l.add(r);
		}
		int n = 0;
		for (java.util.List<egovframework.konet.user.model.ShipoutDTO> grp : g.values()) {
			egovframework.konet.user.model.ShipoutDTO head = grp.get(0);
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
				p.put("compCd", compCd); p.put("ordNo", scStr(r.getOrdNo())); p.put("lineNo", scStr(r.getOrdItemNo())); p.put("itemNm", scStr(r.getItemNm())); p.put("regUser", user); p.put("regIp", ip);
				mapper.markDwPoReplace(p);
			}
			head.setCompCd(compCd); head.setDcCd("DONGWON");
			int jobSeq = mapper.getShipoutNextJobSeq(head);
			int seq = 0;
			java.util.List<egovframework.konet.user.model.ShipoutDTO> buf = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				r.setCompCd(compCd); r.setJobSeq(jobSeq); r.setActionYn("Y"); r.setRowNo(++seq);
				r.setProdKind("TD"); r.setDcCd("DONGWON"); r.setDcNm("동원홈푸드"); r.setRegUser(user); r.setRegIp(ip);
				if (scStr(r.getVendorCd()).isEmpty() && !scStr(r.getItemCd()).isEmpty()) {
					java.util.Map<String,Object> vq = new java.util.HashMap<String,Object>(); vq.put("compCd", compCd); vq.put("itemCd", scStr(r.getItemCd()));
					java.util.Map<String,Object> pv = mapper.selectProdVendorOfItem(vq);
					if (pv != null) { r.setVendorCd(scStr(pv.get("vendorCd"))); r.setVendorNm(scStr(pv.get("vendorNm"))); }
				}
				buf.add(r); n++;
				if (buf.size() >= 40) { mapper.insertShipoutMstBulk(buf); buf.clear(); }
			}
			if (!buf.isEmpty()) mapper.insertShipoutMstBulk(buf);
			/* 판매가(부가세 별도)·동원 상품코드·받는 곳 — 공용 벌크 INSERT(삼성 발주현황표도 쓴다)는 안 건드리고 방금 넣은 줄마다 채운다 */
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				java.util.Map<String,Object> pp = new java.util.HashMap<String,Object>();
				pp.put("compCd", compCd); pp.put("dlvDt", r.getDlvDt()); pp.put("jobSeq", jobSeq); pp.put("rowNo", r.getRowNo());
				pp.put("salePrice", r.getSalePrice() == null ? null : java.math.BigDecimal.valueOf(r.getSalePrice()));
				pp.put("dwItemCd", scStr(r.getRcvItemCd())); pp.put("rcvNm", scStr(r.getRcvNm())); pp.put("rcvAddr", scStr(r.getRcvAddr())); pp.put("rcvTel", scStr(r.getRcvTel()));
				mapper.updateDwPoExtra(pp);
			}
			egovframework.konet.user.model.ProdXrefDTO rx = new egovframework.konet.user.model.ProdXrefDTO();
			rx.setJobSeq(Long.valueOf(jobSeq)); rx.setDlvDt(head.getDlvDt()); rx.setDcCd("DONGWON"); rx.setCompCd(compCd);
			resolveShipoutProd(rx);
		}
		return n;
	}
	@Override public int deleteDwPo(java.util.List<java.util.Map<String,Object>> keys, String user, String ip, String compCd) throws Exception {
		int n = 0; if (keys == null) return 0;
		for (java.util.Map<String,Object> k : keys) {
			if (scStr(k.get("itemNm")).isEmpty() || scStr(k.get("ordNo")).isEmpty()) continue;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("ordNo", scStr(k.get("ordNo"))); p.put("lineNo", scStr(k.get("lineNo"))); p.put("itemNm", scStr(k.get("itemNm"))); p.put("regUser", user); p.put("regIp", ip);
			n += mapper.deleteDwPo(p);
		}
		return n;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectDwPoList(java.util.Map<String,Object> p) throws Exception { return mapper.selectDwPoList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectDwPoMap(java.util.Map<String,Object> p) throws Exception { return mapper.selectDwPoMap(p); }
	/* 동원홈푸드 — 저장 뒤 코드 수정 : updateTdPoCode 와 같은 규칙(이름 단위 · 품목이면 우리 상품을 다시 풀고 재고 다시 맞출 날짜를 돌려준다) */
	@Override public java.util.Map<String,Object> updateDwPoCode(String kind, String nm, String cd, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("kind", kind); p.put("nm", nm); p.put("cd", cd); p.put("regUser", user); p.put("regIp", ip);
		java.util.List<String> dates = mapper.selectDwPoDatesByName(p);
		int n;
		if ("item".equals(kind)) {
			java.util.Map<String,Object> vq = new java.util.HashMap<String,Object>(); vq.put("compCd", compCd); vq.put("itemCd", cd);
			java.util.Map<String,Object> pv = mapper.selectProdVendorOfItem(vq);
			p.put("vendorCd", pv == null ? null : scStr(pv.get("vendorCd"))); p.put("vendorNm", pv == null ? null : scStr(pv.get("vendorNm")));
			n = mapper.updateDwPoItemByName(p);
			egovframework.konet.user.model.ProdXrefDTO rx = new egovframework.konet.user.model.ProdXrefDTO();
			rx.setDcCd("DONGWON"); rx.setCompCd(compCd);   // 날짜·차수는 비움 = 동원홈푸드 줄 중 우리 상품이 빈 것 전부
			resolveShipoutProd(rx);
		} else {
			n = mapper.updateDwPoBizByName(p);
			dates = new java.util.ArrayList<String>();   // 재고와 무관
		}
		res.put("n", n); res.put("dates", dates);
		return res;
	}
	/* 동원홈푸드 — 저장된 한 줄의 수량·판매가 고치기(반품 = 수량 줄이기). 열쇠 = (주문번호, 순번, 상품명). updateTdPoRow 와 같은 규칙 */
	@Override public String updateDwPoRow(String ordNo, String lineNo, String itemNm, int qty, Double salePrice, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("ordNo", ordNo); p.put("lineNo", lineNo); p.put("itemNm", itemNm); p.put("regUser", user); p.put("regIp", ip);
		java.util.Map<String,Object> old = mapper.selectDwPoRow(p);
		if (old == null) return null;
		Object op = old.get("salePrice");
		String oldP = op == null ? "없음" : new java.math.BigDecimal(String.valueOf(op)).stripTrailingZeros().toPlainString();
		String newP = salePrice == null ? "없음" : java.math.BigDecimal.valueOf(salePrice).stripTrailingZeros().toPlainString();
		String note = " · 수정 " + new java.text.SimpleDateFormat("MM-dd HH:mm").format(new java.util.Date())
		            + " 수량 " + scStr(old.get("qty")) + "→" + qty + (oldP.equals(newP) ? "" : " 판매가 " + oldP + "→" + newP);
		p.put("qty", qty); p.put("salePrice", salePrice == null ? null : java.math.BigDecimal.valueOf(salePrice)); p.put("note", note);
		mapper.updateDwPoRow(p);
		return scStr(old.get("dlvDt"));
	}
	/* 대상 발주 등록 (2026-10-02 사용자 「토더처럼 … 매출관리에 대상발주등록 추가 … 매출은 토더처럼 발생하게」) — saveTdPo 와 같은 틀.
	   다른 점 : 출고장 = DAESANG(「대상」) · 발주번호가 없어 다시 올림 판정(대체)을 하지 않는다(같은 줄은 컨트롤러가 저장 전에 세어 화면이 묻는다) ·
	   판매가와 배송 정보(받는 사람·주소·전화·대상 제품코드)를 넣은 줄마다 채운다(updateDsPoExtra).
	   종류는 토더와 같은 PROD_KIND='TD' — 매출·재고·마감·채권 조회가 모두 「TD + 거래처의 DC_CD」로 세므로 그대로 선다. 묶음 = 납기일자마다 새 배치. */
	@Override public int saveDsPo(java.util.List<egovframework.konet.user.model.ShipoutDTO> rows, String user, String ip, String compCd) throws Exception {
		if (rows == null || rows.isEmpty()) return 0;
		java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>> g = new java.util.LinkedHashMap<String, java.util.List<egovframework.konet.user.model.ShipoutDTO>>();
		for (egovframework.konet.user.model.ShipoutDTO r : rows) {
			String k = scStr(r.getDlvDt()).replace("-", "");
			java.util.List<egovframework.konet.user.model.ShipoutDTO> l = g.get(k);
			if (l == null) { l = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>(); g.put(k, l); }
			l.add(r);
		}
		int n = 0;
		for (java.util.List<egovframework.konet.user.model.ShipoutDTO> grp : g.values()) {
			egovframework.konet.user.model.ShipoutDTO head = grp.get(0);
			head.setCompCd(compCd); head.setDcCd("DAESANG");
			int jobSeq = mapper.getShipoutNextJobSeq(head);
			int seq = 0;
			java.util.List<egovframework.konet.user.model.ShipoutDTO> buf = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				r.setCompCd(compCd); r.setJobSeq(jobSeq); r.setActionYn("Y"); r.setRowNo(++seq);
				r.setProdKind("TD"); r.setDcCd("DAESANG"); r.setDcNm("대상"); r.setRegUser(user); r.setRegIp(ip);
				if (scStr(r.getVendorCd()).isEmpty() && !scStr(r.getItemCd()).isEmpty()) {
					java.util.Map<String,Object> vq = new java.util.HashMap<String,Object>(); vq.put("compCd", compCd); vq.put("itemCd", scStr(r.getItemCd()));
					java.util.Map<String,Object> pv = mapper.selectProdVendorOfItem(vq);
					if (pv != null) { r.setVendorCd(scStr(pv.get("vendorCd"))); r.setVendorNm(scStr(pv.get("vendorNm"))); }
				}
				buf.add(r); n++;
				if (buf.size() >= 40) { mapper.insertShipoutMstBulk(buf); buf.clear(); }
			}
			if (!buf.isEmpty()) mapper.insertShipoutMstBulk(buf);
			for (egovframework.konet.user.model.ShipoutDTO r : grp) {
				java.util.Map<String,Object> pp = new java.util.HashMap<String,Object>();
				pp.put("compCd", compCd); pp.put("dlvDt", r.getDlvDt()); pp.put("jobSeq", jobSeq); pp.put("rowNo", r.getRowNo());
				pp.put("salePrice", r.getSalePrice() == null ? null : java.math.BigDecimal.valueOf(r.getSalePrice()));
				pp.put("rcvNm", scStr(r.getRcvNm())); pp.put("rcvAddr", scStr(r.getRcvAddr())); pp.put("rcvTel", scStr(r.getRcvTel()));
				pp.put("rcvTel2", scStr(r.getRcvTel2())); pp.put("rcvItemCd", scStr(r.getRcvItemCd()));
				pp.put("rcvFee", r.getRcvFee());   // 택배비(운임) — 빈 값이면 NULL
				pp.put("dsRound", scStr(r.getDsRound()));   // 차수 (2026-10-27)
				pp.put("dsDcAmt", r.getDsDcAmt() == null ? null : java.math.BigDecimal.valueOf(r.getDsDcAmt())); pp.put("dsSvcQty", r.getDsSvcQty());
				pp.put("dsZeroYn", "Y".equals(scStr(r.getDsZeroYn())) ? "Y" : "N"); pp.put("dsTrxGb", "반품".equals(scStr(r.getDsTrxGb())) ? "반품" : "판매"); pp.put("dsMemo", scStr(r.getDsMemo()));
				pp.put("dsVatAmt", r.getDsVatAmt() == null ? null : java.math.BigDecimal.valueOf(r.getDsVatAmt()));
				mapper.updateDsPoExtra(pp);
			}
			egovframework.konet.user.model.ProdXrefDTO rx = new egovframework.konet.user.model.ProdXrefDTO();
			rx.setJobSeq(Long.valueOf(jobSeq)); rx.setDlvDt(head.getDlvDt()); rx.setDcCd("DAESANG"); rx.setCompCd(compCd);
			resolveShipoutProd(rx);
		}
		return n;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectDsPoList(java.util.Map<String,Object> p) throws Exception { return mapper.selectDsPoList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectDsPoMap(java.util.Map<String,Object> p) throws Exception { return mapper.selectDsPoMap(p); }
	/* 이미 저장된 것과 같은 줄(날짜·받는 사람·제품명·수량) 수 — 같은 표를 두 번 올리는 것을 화면이 한 번 더 묻게 */
	@Override public int countDsPoDup(java.util.List<egovframework.konet.user.model.ShipoutDTO> rows, String compCd) throws Exception {
		int n = 0; if (rows == null) return 0;
		for (egovframework.konet.user.model.ShipoutDTO r : rows) {
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("dlvDt", scStr(r.getDlvDt())); p.put("rcvNm", scStr(r.getRcvNm())); p.put("itemNm", scStr(r.getItemNm()));
			p.put("qty", r.getLabelQty() == null ? 0 : r.getLabelQty());
			if (mapper.selectDsPoDup(p) > 0) n++;
		}
		return n;
	}
	/* 대상 발주 — 저장된 한 줄의 택배비만 고친다(2026-10-02 「DB 저장은 없나요」). 매출·재고와 무관해 제자리에서 고치고 재고 원장도 다시 만들지 않는다. 돌려주는 값 = 고친 줄 수 */
	@Override public int updateDsPoFee(long seq, Integer fee, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("seq", seq); p.put("rcvFee", fee); p.put("regUser", user); p.put("regIp", ip);
		int n = mapper.updateDsPoFee(p);
		if (n > 0) { java.util.Map<String,Object> row = mapper.selectDsPoRowFull(p); if (row != null) syncDsFeeRows(java.util.Collections.singleton(scStr(row.get("dlvDt"))), user, ip, compCd); }   /* 택배비(로젠) 줄 다시 (2026-10-27) */
		return n;
	}
	/* 대상 발주 — 저장된 한 줄의 배송 정보·제품명·대상 제품코드 고치기 (2026-10-02 「저장내용 수정기능」). 글자 칸이라 제자리에서 고친다. 돌려주는 값 = 고친 줄 수 */
	@Override public int updateDsPoInfo(long seq, java.util.Map<String,Object> v, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		for (String k : new String[]{ "rcvNm", "rcvAddr", "rcvTel", "rcvTel2", "rcvItemCd", "itemNm", "dsRound", "dsMemo" }) p.put(k, scStr(v.get(k)));
		String dc = scStr(v.get("dsDcAmt")).trim(); p.put("dsDcAmt", dc.isEmpty() ? null : java.math.BigDecimal.valueOf(scNum(dc)));
		String vt = scStr(v.get("dsVatAmt")).trim(); p.put("dsVatAmt", vt.isEmpty() ? null : java.math.BigDecimal.valueOf(scNum(vt)));   /* 빈 값 = 자동 */
		p.put("dsZeroYn", "Y".equals(scStr(v.get("dsZeroYn"))) ? "Y" : "N");
		p.put("compCd", compCd); p.put("seq", seq); p.put("regUser", user); p.put("regIp", ip);
		int n = mapper.updateDsPoInfo(p);
		if (n > 0) { java.util.Map<String,Object> row = mapper.selectDsPoRowFull(p); if (row != null) syncDsFeeRows(java.util.Collections.singleton(scStr(row.get("dlvDt"))), user, ip, compCd); }   /* 받는 사람·차수가 바뀌면 택배비 묶음도 — 택배비(로젠) 줄 다시 (2026-10-27) */
		return n;
	}
	/* ★대상 단가표 (2026-10-27) — 품목코드마다 기본 수량·이상 단가·미만 단가. 화면이 줄째로 보낸다(한 줄씩 MERGE). 돌려주는 값 = 저장한 줄 수 */
	@Override public java.util.List<java.util.Map<String,Object>> selectDsPriceList(String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		return mapper.selectDsPriceList(p);
	}
	@Override public int saveDsPrice(java.util.List<java.util.Map<String,Object>> rows, String user, String compCd) throws Exception {
		int n = 0; if (rows == null) return 0;
		for (java.util.Map<String,Object> r : rows) {
			String cd = scStr(r.get("prodCd")).trim(); if (cd.isEmpty()) continue;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("prodCd", cd.length() > 30 ? cd.substring(0, 30) : cd); p.put("regUser", user);
			p.put("baseQty", Integer.valueOf((int) Math.max(0, Math.round(scNum(r.get("baseQty"))))));
			p.put("basePrice", java.math.BigDecimal.valueOf(Math.max(0, scNum(r.get("basePrice")))));
			String up = scStr(r.get("underPrice")).trim();
			p.put("underPrice", up.isEmpty() ? null : java.math.BigDecimal.valueOf(Math.max(0, scNum(up))));
			String rm = scStr(r.get("remark")); p.put("remark", rm.length() > 200 ? rm.substring(0, 200) : rm);
			p.put("sortOrd", Integer.valueOf((int) Math.round(scNum(r.get("sortOrd")))));
			p.put("useYn", "N".equals(scStr(r.get("useYn"))) ? "N" : "Y");
			n += mapper.mergeDsPrice(p) > 0 ? 1 : 0;
		}
		return n;
	}
	@Override public int deleteDsPrice(String prodCd, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd); p.put("prodCd", prodCd);
		return mapper.deleteDsPrice(p);
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectDsRounds(String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		return mapper.selectDsRounds(p);
	}
	/* ★이력 조회·복구 (2026-10-27 사용자 「이력조회 및 복구기능」)
	   · 이력 = 고쳐서 닫힌 줄(N — updateDsPoRow 가 옛 줄을 닫고 새 줄을 넣는다) · 삭제한 줄(D — deleteDsPo). 배송 정보·택배비·차수 고치기는 제자리라 이력이 없다.
	   · 복구 = 그 줄을 다시 Y 로. «수정 전» 줄(N)을 되살리면 같은 묶음(ORD_NO+ORD_ITEM_NO)의 지금 살아 있는 줄(고친 결과)을 N 으로 닫는다 — 안 그러면 같은 줄이 둘이 된다.
	     «삭제» 줄(D)은 그냥 Y 로(살아 있는 짝이 있으면 — 삭제 뒤 같은 표를 다시 올린 경우 — 그대로 두고 둘 다 산다 : 사람이 본다). 돌려주는 값 = 재고 원장을 다시 만들 날짜 */
	@Override public java.util.List<java.util.Map<String,Object>> selectDsPoHist(java.util.Map<String,Object> p) throws Exception { return mapper.selectDsPoHist(p); }
	@Override public java.util.List<String> restoreDsPo(long seq, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd); p.put("seq", seq);
		java.util.Map<String,Object> old = mapper.selectDsPoHistRow(p);
		if (old == null) return null;
		java.util.List<String> dates = new java.util.ArrayList<String>();
		String stamp = new java.text.SimpleDateFormat("MM-dd HH:mm").format(new java.util.Date());
		if ("N".equals(scStr(old.get("actionYn")))) {
			java.util.Map<String,Object> q = new java.util.HashMap<String,Object>(); q.put("compCd", compCd); q.put("frDt", ""); q.put("toDt", "");
			/* 지금 살아 있는 짝 — selectDsPoHist 의 liveSeq 와 같은 규칙으로 찾는다 */
			for (java.util.Map<String,Object> h : mapper.selectDsPoHist(q)) {
				if (scNum(h.get("seq")) == seq && h.get("liveSeq") != null) {
					java.util.Map<String,Object> c = new java.util.HashMap<String,Object>();
					c.put("compCd", compCd); c.put("seq", Long.valueOf(Math.round(scNum(h.get("liveSeq"))))); c.put("actionYn", "N"); c.put("regUser", user); c.put("regIp", ip);
					java.util.Map<String,Object> live = mapper.selectDsPoRowFull(c);
					if (live != null) { mapper.closeDsPo(c); dates.add(scStr(live.get("dlvDt"))); }
					break;
				}
			}
		}
		p.put("note", " · 복구 " + stamp); p.put("regUser", user); p.put("regIp", ip);
		if (mapper.restoreDsPo(p) == 0) return null;
		dates.add(scStr(old.get("dlvDt")));
		return dates;
	}
	/* ★대상 택배비(로젠) 줄 (2026-10-27 「대상 발주 등록을 매출 주인으로 되돌려줘 택배비는 로젠 한 줄로」)
	   날짜마다 : 택배비 줄(DLV_GB DSFEE)을 통째로 지우고, 살아 있는 줄을 받는 사람(발주일자·차수·받는 사람)으로 묶어 RCV_FEE 합이 0 보다 크면
	   「택배비(로젠)」(ITEM_CD 9901010150) 줄 하나를 넣는다 — 수량 = 합 ÷ 4,000(나누어떨어지면, 3 × 4,000 처럼) 아니면 1 · 단가 = 4,000 또는 합.
	   그 줄은 매출(수량 × 단가)에만 들어가고 재고·월별 출고현황·대상 화면에서는 빠진다(DSFEE). 마감 엑셀과 같은 셈. 돌려주는 값 = 만든 줄 수 */
	private static final String DS_FEE_ITEM = "9901010150", DS_FEE_NM = "택배비(로젠)"; private static final int DS_FEE_UNIT = 4000;
	@Override public int syncDsFeeRows(java.util.Collection<String> dates, String user, String ip, String compCd) throws Exception {
		int made = 0; if (dates == null) return 0;
		for (String d0 : dates) {
			String d = scStr(d0).replace("-", ""); if (!d.matches("[0-9]{8}")) continue;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd); p.put("dlvDt", d);
			mapper.deleteDsFeeRows(p);
			java.util.Map<String,Object> q = new java.util.HashMap<String,Object>(); q.put("compCd", compCd); q.put("frDt", d); q.put("toDt", d);
			java.util.LinkedHashMap<String, java.util.Map<String,Object>> g = new java.util.LinkedHashMap<String, java.util.Map<String,Object>>();
			java.util.Map<String,Integer> sum = new java.util.HashMap<String,Integer>();
			for (java.util.Map<String,Object> r : mapper.selectDsPoList(q)) {
				String nm = scStr(r.get("rcvNm")).replaceAll("\\s+", " ").trim(); if (nm.isEmpty()) continue;
				String k = scStr(r.get("dsRound")) + "|" + nm;
				if (!g.containsKey(k)) { g.put(k, r); sum.put(k, 0); }
				if (r.get("rcvFee") != null) sum.put(k, sum.get(k) + ((Number) r.get("rcvFee")).intValue());
			}
			java.util.List<egovframework.konet.user.model.ShipoutDTO> rows = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
			for (String k : g.keySet()) {
				int fee = sum.get(k); if (fee <= 0) continue;
				java.util.Map<String,Object> f = g.get(k);
				egovframework.konet.user.model.ShipoutDTO x = new egovframework.konet.user.model.ShipoutDTO();
				x.setDlvDt(d); x.setShpoutDt(d);
				x.setBizCd(scStr(f.get("bizCd"))); x.setBizNm(scStr(f.get("bizNm")));
				x.setItemCd(DS_FEE_ITEM); x.setItemNm(DS_FEE_NM); x.setUnit("EA");
				int qty = (fee % DS_FEE_UNIT == 0) ? fee / DS_FEE_UNIT : 1; double price = (fee % DS_FEE_UNIT == 0) ? DS_FEE_UNIT : fee;
				x.setCurQty(qty); x.setLabelQty(qty); x.setSalePrice(Double.valueOf(price));
				x.setOrdNo(scStr(f.get("ordNo"))); x.setOrdItemNo("FEE");
				x.setZone("DS"); x.setDlvGb("DSFEE"); x.setRemark("대상 택배비(자동) · " + scStr(f.get("rcvNm")));
				x.setRcvNm(scStr(f.get("rcvNm"))); x.setRcvAddr(scStr(f.get("rcvAddr"))); x.setDsRound(scStr(f.get("dsRound")));
				rows.add(x);
			}
			if (rows.isEmpty()) continue;
			egovframework.konet.user.model.ShipoutDTO head = new egovframework.konet.user.model.ShipoutDTO();
			head.setCompCd(compCd); head.setDcCd("DAESANG"); head.setDlvDt(d);
			int jobSeq = mapper.getShipoutNextJobSeq(head), seq = 0;
			for (egovframework.konet.user.model.ShipoutDTO x : rows) {
				x.setCompCd(compCd); x.setJobSeq(jobSeq); x.setActionYn("Y"); x.setRowNo(++seq);
				x.setProdKind("TD"); x.setDcCd("DAESANG"); x.setDcNm("대상"); x.setRegUser(user); x.setRegIp(ip);
			}
			mapper.insertShipoutMstBulk(rows);
			for (egovframework.konet.user.model.ShipoutDTO x : rows) {
				java.util.Map<String,Object> pp = new java.util.HashMap<String,Object>();
				pp.put("compCd", compCd); pp.put("dlvDt", d); pp.put("jobSeq", jobSeq); pp.put("rowNo", x.getRowNo());
				pp.put("salePrice", java.math.BigDecimal.valueOf(x.getSalePrice()));
				pp.put("rcvNm", x.getRcvNm()); pp.put("rcvAddr", x.getRcvAddr()); pp.put("rcvTel", ""); pp.put("rcvTel2", ""); pp.put("rcvItemCd", "FEE");
				pp.put("rcvFee", null); pp.put("dsRound", x.getDsRound());
				pp.put("dsDcAmt", null); pp.put("dsSvcQty", null); pp.put("dsZeroYn", "N"); pp.put("dsTrxGb", "판매"); pp.put("dsMemo", ""); pp.put("dsVatAmt", null);
				mapper.updateDsPoExtra(pp);
			}
			mapper.updateDsFeeProd(p);
			made += rows.size();
		}
		return made;
	}
	/* 대상 발주 — 저장 취소(삭제). 돌려주는 값 = 지운 줄마다 그 납기일자(컨트롤러가 그 날짜들의 재고 원장을 다시 만든다) */
	@Override public java.util.List<String> deleteDsPo(java.util.List<Long> seqs, String user, String ip, String compCd) throws Exception {
		java.util.List<String> dates = new java.util.ArrayList<String>(); if (seqs == null) return dates;
		for (Long s : seqs) {
			if (s == null) continue;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd); p.put("seq", s);
			java.util.Map<String,Object> old = mapper.selectDsPoRowFull(p);
			if (old == null) continue;
			p.put("actionYn", "D"); p.put("regUser", user); p.put("regIp", ip);
			if (mapper.closeDsPo(p) > 0) dates.add(scStr(old.get("dlvDt")));
		}
		return dates;
	}
	/* 대상 발주 — 저장된 한 줄 고치기(발주일자·품목코드·수량·판매가). 날짜가 바뀌면 묶음(납기일자 + 차수)이 달라지므로
	   제자리에서 고치지 않고 «옛 줄을 이력(N)으로 닫고 고친 값으로 새 줄을 넣는다»(saveDsPo 한 길) — 묶음 번호·줄 번호·배송 정보는 그대로 가져간다.
	   비고 끝에 무엇을 고쳤는지 남긴다. 돌려주는 값 = 재고 원장을 다시 만들 날짜(옛 날짜·새 날짜) · 줄이 없으면 null · 바뀐 것이 없으면 빈 목록 */
	@Override public java.util.List<String> updateDsPoRow(long seq, String dlvDt, String itemCd, int qty, Double salePrice, String user, String ip, String compCd) throws Exception {
		return updateDsPoRow(seq, dlvDt, itemCd, qty, salePrice, null, null, user, ip, compCd);
	}
	/* svcQty·trxGb 가 null 이면 옛 값 그대로 (2026-10-27 서비스·거래구분) */
	@Override public java.util.List<String> updateDsPoRow(long seq, String dlvDt, String itemCd, int qty, Double salePrice, Integer svcQty, String trxGb, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd); p.put("seq", seq);
		java.util.Map<String,Object> old = mapper.selectDsPoRowFull(p);
		if (old == null) return null;
		String oDt = scStr(old.get("dlvDt")), oItem = scStr(old.get("itemCd"));
		int oQty = old.get("qty") == null ? 0 : ((Number) old.get("qty")).intValue();
		Object op = old.get("salePrice");
		String oldP = op == null ? "없음" : new java.math.BigDecimal(String.valueOf(op)).stripTrailingZeros().toPlainString();
		String newP = salePrice == null ? "없음" : java.math.BigDecimal.valueOf(salePrice).stripTrailingZeros().toPlainString();
		StringBuilder note = new StringBuilder();
		if (!oDt.equals(dlvDt)) note.append(" 일자 ").append(oDt).append("→").append(dlvDt);
		if (!oItem.equals(itemCd)) note.append(" 품목 ").append(oItem).append("→").append(itemCd);
		if (oQty != qty) note.append(" 수량 ").append(oQty).append("→").append(qty);
		if (!oldP.equals(newP)) note.append(" 판매가 ").append(oldP).append("→").append(newP);
		int oSvc = old.get("dsSvcQty") == null ? 0 : ((Number) old.get("dsSvcQty")).intValue(); String oTrx = scStr(old.get("dsTrxGb")).isEmpty() ? "판매" : scStr(old.get("dsTrxGb"));
		int nSvc = svcQty == null ? oSvc : svcQty.intValue(); String nTrx = trxGb == null ? oTrx : ("반품".equals(trxGb) ? "반품" : "판매");
		if (oSvc != nSvc) note.append(" 서비스 ").append(oSvc).append("→").append(nSvc);
		if (!oTrx.equals(nTrx)) note.append(" 거래구분 ").append(oTrx).append("→").append(nTrx);
		java.util.List<String> dates = new java.util.ArrayList<String>();
		if (note.length() == 0) return dates;
		p.put("actionYn", "N"); p.put("regUser", user); p.put("regIp", ip);
		if (mapper.closeDsPo(p) == 0) return null;
		egovframework.konet.user.model.ShipoutDTO d = new egovframework.konet.user.model.ShipoutDTO();
		d.setDlvDt(dlvDt); d.setShpoutDt(dlvDt);
		d.setBizCd(scStr(old.get("bizCd"))); d.setBizNm(scStr(old.get("bizNm")));
		d.setItemCd(itemCd); d.setItemNm(scStr(old.get("itemNm"))); d.setUnit(scStr(old.get("unit")));
		d.setCurQty(qty); d.setLabelQty(qty); d.setSalePrice(salePrice);
		d.setOrdNo(scStr(old.get("ordNo"))); d.setOrdItemNo(scStr(old.get("lineNo")));
		d.setZone("DS"); d.setDlvGb("DS");
		String rmk = scStr(old.get("remark")) + " · 수정 " + new java.text.SimpleDateFormat("MM-dd HH:mm").format(new java.util.Date()) + note;
		d.setRemark(rmk.length() > 490 ? rmk.substring(0, 490) : rmk);
		d.setSrcFile(scStr(old.get("srcFile")));
		d.setRcvNm(scStr(old.get("rcvNm"))); d.setRcvAddr(scStr(old.get("rcvAddr"))); d.setRcvTel(scStr(old.get("rcvTel")));
		d.setRcvTel2(scStr(old.get("rcvTel2"))); d.setRcvItemCd(scStr(old.get("rcvItemCd")));
		d.setRcvFee(old.get("rcvFee") == null ? null : Integer.valueOf(((Number) old.get("rcvFee")).intValue()));   // 택배비도 새 줄로 가져간다
		d.setDsRound(scStr(old.get("dsRound")));   // 차수도 (2026-10-27)
		d.setDsDcAmt(old.get("dsDcAmt") == null ? null : Double.valueOf(((Number) old.get("dsDcAmt")).doubleValue())); d.setDsSvcQty(Integer.valueOf(nSvc));
		d.setDsZeroYn(scStr(old.get("dsZeroYn"))); d.setDsTrxGb(nTrx); d.setDsMemo(scStr(old.get("dsMemo")));
		d.setDsVatAmt(old.get("dsVatAmt") == null ? null : Double.valueOf(((Number) old.get("dsVatAmt")).doubleValue()));
		java.util.List<egovframework.konet.user.model.ShipoutDTO> one = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>(); one.add(d);
		saveDsPo(one, user, ip, compCd);
		dates.add(oDt); if (!oDt.equals(dlvDt)) dates.add(dlvDt);
		return dates;
	}
	@Override public int deleteDcPo(java.util.List<java.util.Map<String,Object>> keys, String user, String ip, String compCd) throws Exception {
		int n = 0;
		if (keys == null) return 0;
		for (java.util.Map<String,Object> k : keys) {
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("dlvDt", scStr(k.get("dlvDt"))); p.put("itemCd", scStr(k.get("itemCd"))); p.put("regUser", user); p.put("regIp", ip);
			if (scStr(k.get("itemCd")).isEmpty() || scStr(k.get("dlvDt")).isEmpty()) continue;
			n += mapper.deleteDcPo(p);
		}
		return n;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectDcPoList(java.util.Map<String,Object> p) throws Exception { return mapper.selectDcPoList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectDcPoDelList(java.util.Map<String,Object> p) throws Exception { return mapper.selectDcPoDelList(p); }
	/* DC 발주 복구 (2026-10-07 「복구기능 해줘」) — 지운 줄('D')·대체된 옛 줄('N')을 살린다.
	   ★저장과 같은 규칙 : 같은 납기일자·품목코드의 «지금 줄»은 먼저 'N'(대체)으로 내린다 → 이력에 남아 되돌릴 수 있다.
	   같은 열쇠를 두 줄 고르면 둘 다 살아나 겹치므로 거절한다. 재고 원장은 컨트롤러가 그 납기일자들로 다시 맞춘다. */
	@Override public java.util.Map<String,Object> restoreDcPo(java.util.List<Long> seqs, String user, String ip, String compCd) throws Exception {
		java.util.Map<String,Object> out = new java.util.HashMap<String,Object>();
		java.util.LinkedHashSet<String> dates = new java.util.LinkedHashSet<String>();
		out.put("n", 0); out.put("dates", dates);
		if (seqs == null || seqs.isEmpty() || scStr(compCd).isEmpty()) return out;
		java.util.Map<String,Object> q = new java.util.HashMap<String,Object>();
		q.put("compCd", compCd); q.put("seqs", seqs); q.put("regUser", user); q.put("regIp", ip);
		java.util.List<java.util.Map<String,Object>> rows = mapper.selectDcPoBySeqs(q);
		if (rows == null || rows.isEmpty()) throw new IllegalArgumentException("복구할 줄을 찾지 못했습니다 — 이미 복구됐거나 이 회사 자료가 아닙니다.");
		java.util.LinkedHashSet<String> keys = new java.util.LinkedHashSet<String>();
		for (java.util.Map<String,Object> r : rows) {
			String k = scStr(r.get("dlvDt")) + "|" + scStr(r.get("itemCd"));
			if (!keys.add(k)) throw new IllegalArgumentException("같은 납기일자·품목코드(" + scStr(r.get("dlvDt")) + " · " + scStr(r.get("itemCd")) + ")를 두 줄 골랐습니다 — 하나만 골라 주세요.");
		}
		for (String k : keys) {
			String[] kv = k.split("\\|", -1);
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("dlvDt", kv[0]); p.put("itemCd", kv[1]); p.put("regUser", user); p.put("regIp", ip);
			mapper.markDcPoReplace(p);
			dates.add(kv[0]);
		}
		java.util.List<Long> ok = new java.util.ArrayList<Long>();
		for (java.util.Map<String,Object> r : rows) ok.add(Long.valueOf(String.valueOf(r.get("seq"))));
		q.put("seqs", ok);
		out.put("n", mapper.restoreDcPo(q));
		return out;
	}
	/* 비용 등록 — 한 달을 다른 달로 복사 (2026-09-21 「전월 복사 말고 금월 복사도, 역순으로 복사 가능하게」)
	   fromYm 의 수기 항목(자동 택배 제외, 사용 끈 항목 제외)을 toYm 으로 : 내역 줄이 있는 항목은 줄째로(일자는 같은 날짜를 그 달로 옮기고 말일을 넘으면 말일,
	   확인 표시는 지운다) 넣고 합계를 맞춘다. 내역이 없는 항목은 금액·비고를 넣는다.
	   받는 달에 이미 금액이나 내역이 있는 항목은 overwrite=false 면 건너뛰고(skipped), true 면 그 항목의 내역을 닫고 바꿔 넣는다. */
	@SuppressWarnings("unchecked")
	@Override public java.util.Map<String,Object> saveExpenseCopy(String fromYm, String toYm, boolean overwrite, String user, String ip, String compCd) throws Exception {
		String fy = fromYm.replace("-", "").trim(), ty = toYm.replace("-", "").trim();
		java.util.Map<String,Object> src = selectExpenseMonth(fy, compCd), dst = selectExpenseMonth(ty, compCd);
		java.util.Map<String,java.util.Map<String,Object>> sTrx = new java.util.HashMap<String,java.util.Map<String,Object>>(), dTrx = new java.util.HashMap<String,java.util.Map<String,Object>>();
		for (java.util.Map<String,Object> t : (java.util.List<java.util.Map<String,Object>>) src.get("trx")) sTrx.put(scStr(t.get("itemCd")), t);
		for (java.util.Map<String,Object> t : (java.util.List<java.util.Map<String,Object>>) dst.get("trx")) dTrx.put(scStr(t.get("itemCd")), t);
		java.util.List<java.util.Map<String,Object>> sDtl = (java.util.List<java.util.Map<String,Object>>) src.get("dtl"), dDtl = (java.util.List<java.util.Map<String,Object>>) dst.get("dtl");
		int last = java.time.YearMonth.of(Integer.parseInt(ty.substring(0, 4)), Integer.parseInt(ty.substring(4, 6))).lengthOfMonth();
		int copied = 0, skipped = 0, lines = 0; java.util.List<String> skippedNm = new java.util.ArrayList<String>();
		for (java.util.Map<String,Object> it : (java.util.List<java.util.Map<String,Object>>) src.get("items")) {
			if (!"Y".equals(scStr(it.get("useYn"))) || "PARCEL".equals(scStr(it.get("autoSrc")))) continue;
			String cd = scStr(it.get("itemCd"));
			java.util.List<java.util.Map<String,Object>> sl = new java.util.ArrayList<java.util.Map<String,Object>>(), dl = new java.util.ArrayList<java.util.Map<String,Object>>();
			for (java.util.Map<String,Object> d : sDtl) if (cd.equals(scStr(d.get("itemCd")))) sl.add(d);
			for (java.util.Map<String,Object> d : dDtl) if (cd.equals(scStr(d.get("itemCd")))) dl.add(d);
			double sAmt = sTrx.get(cd) == null ? 0 : scNum(sTrx.get(cd).get("amt")), dAmt = dTrx.get(cd) == null ? 0 : scNum(dTrx.get(cd).get("amt"));
			if (sl.isEmpty() && Math.round(sAmt) == 0) continue;                       // 보낼 것이 없다
			if (!dl.isEmpty() || Math.round(dAmt) != 0) {                              // 받는 달에 이미 있다
				if (!overwrite) { skipped++; skippedNm.add(scStr(it.get("itemNm"))); continue; }
				for (java.util.Map<String,Object> d : dl) {
					java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
					p.put("compCd", compCd); p.put("expYm", ty); p.put("itemCd", cd); p.put("dtlSeq", Math.round(scNum(d.get("dtlSeq")))); p.put("regUser", user); p.put("regIp", ip);
					mapper.deleteExpenseDtl(p);
				}
			}
			if (!sl.isEmpty()) {
				for (java.util.Map<String,Object> d : sl) {
					java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
					p.put("compCd", compCd); p.put("expYm", ty); p.put("itemCd", cd); p.put("regUser", user); p.put("regIp", ip);
					String dt = scStr(d.get("expDt")).replace("-", ""); String nd = null;
					if (dt.length() == 8) { int day = 1; try { day = Integer.parseInt(dt.substring(6, 8)); } catch (Exception e) { day = 1; } nd = ty + String.format("%02d", Math.max(1, Math.min(last, day))); }
					p.put("expDt", nd); p.put("title", scStr(d.get("title"))); p.put("amt", Math.round(scNum(d.get("amt")))); p.put("remark", scStr(d.get("remark"))); p.put("chkYn", "N");
					mapper.insertExpenseDtl(p); lines++;
				}
				java.util.Map<String,Object> s = new java.util.HashMap<String,Object>();
				s.put("compCd", compCd); s.put("expYm", ty); s.put("itemCd", cd); s.put("regUser", user); s.put("regIp", ip);
				mapper.syncExpenseTrxFromDtl(s);
			} else {
				java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
				p.put("compCd", compCd); p.put("expYm", ty); p.put("itemCd", cd);
				p.put("amt", Math.round(sAmt)); p.put("remark", scStr(sTrx.get(cd).get("remark"))); p.put("regUser", user); p.put("regIp", ip);
				mapper.upsertExpenseTrx(p);
			}
			copied++;
		}
		java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
		r.put("copied", copied); r.put("skipped", skipped); r.put("lines", lines); r.put("skippedNm", skippedNm);
		return r;
	}
	@Override public int saveExpenseDtl(java.util.List<java.util.Map<String,Object>> rows, String ym, String itemCd, String user, String ip, String compCd) throws Exception {
		String y = ym.replace("-", "").trim(); int n = 0;
		if (rows != null) for (java.util.Map<String,Object> r : rows) {
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("expYm", y); p.put("itemCd", itemCd); p.put("regUser", user); p.put("regIp", ip);
			long seq = Math.round(scNum(r.get("dtlSeq"))); p.put("dtlSeq", seq);
			if ("Y".equals(scStr(r.get("del")))) { if (seq > 0) n += mapper.deleteExpenseDtl(p); continue; }
			String dt = scStr(r.get("expDt")).replace("-", "");
			p.put("expDt", dt.length() == 8 ? dt : null);
			p.put("title", scStr(r.get("title"))); p.put("amt", Math.round(scNum(r.get("amt")))); p.put("remark", scStr(r.get("remark")));
			p.put("chkYn", "Y".equals(scStr(r.get("chkYn"))) ? "Y" : "N");
			n += (seq > 0) ? mapper.updateExpenseDtl(p) : mapper.insertExpenseDtl(p);
		}
		java.util.Map<String,Object> s = new java.util.HashMap<String,Object>();
		s.put("compCd", compCd); s.put("expYm", y); s.put("itemCd", itemCd); s.put("regUser", user); s.put("regIp", ip);
		mapper.syncExpenseTrxFromDtl(s);
		return n;
	}

	/* ===== 창고 (2026-09-16 P3 1단계) — TBL_WH_MST · 원장 WH_CD(비면 기본창고, SQL 이 채운다) · 창고 이동 =====
	   이동 = 보내는 창고 A(−qty) + 받는 창고 A(+qty), REF_GB='MOVE', 같은 REF_NO — 전체 재고는 안 변하고 창고별만 옮긴다.
	   품목 재고 캐시(TBL_STOCK_MST)는 품목 합이라 이동으로 안 바뀐다(recalc 불필요). */
	@Override public java.util.List<java.util.Map<String,Object>> selectWhList(String compCd, boolean useOnly) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("useOnly", useOnly ? "Y" : "N");
		java.util.List<java.util.Map<String,Object>> list = mapper.selectWhList(p);
		/* 사업장(본사·어비리·장서리)·본사 여부를 덧붙인다 (2026-12-16). 칸이 아직 없는 DB(스크립트 전)면 조용히 건너뛴다 — 그때는 줄에 siteNm 열쇠가 없다(화면이 그것으로 안다) */
		try {
			java.util.Map<String,java.util.Map<String,Object>> site = new java.util.HashMap<String,java.util.Map<String,Object>>();
			for (java.util.Map<String,Object> m : mapper.selectWhSiteMap(p)) site.put(scStr(m.get("whCd")), m);
			for (java.util.Map<String,Object> w : list) {
				java.util.Map<String,Object> m = site.get(scStr(w.get("whCd")));
				w.put("siteNm", m == null ? "" : scStr(m.get("siteNm"))); w.put("hqYn", m == null ? "N" : scStr(m.get("hqYn")));
			}
		} catch (Exception e) { /* SITE_NM 칸 없음 — docs/sql/20261216_wh_site.sql 전 */ }
		return list;
	}
	@Override public java.util.Map<String,Object> selectWhQtyMap(String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
		for (java.util.Map<String,Object> m : mapper.selectWhQtyMap(p)) r.put(scStr(m.get("whCd")), m.get("curQty"));
		return r;
	}
	@Override public int saveWhMst(java.util.Map<String,Object> p) throws Exception {
		int n = mapper.upsertWhMst(p);
		if ("Y".equals(scStr(p.get("defaultYn")))) mapper.clearWhDefault(p);   // 기본창고는 하나
		if (p.containsKey("siteNm")) {   // 사업장·본사 여부 (2026-12-16) — 화면이 보냈을 때만. 칸이 없는 DB 면 창고 저장은 살리고 이것만 건너뛴다
			try { mapper.updateWhSite(p); } catch (Exception e) { p.put("siteErr", "Y"); }
		}
		return n;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectStockByWh(egovframework.konet.user.model.StockMstDTO dto) throws Exception { return mapper.selectStockByWh(dto); }
	@Override public int saveStockMove(java.util.Map<String,Object> p) throws Exception {
		String ym = ym6FromTrx(scStr(p.get("trxDt")));
		if (ym != null) {
			egovframework.konet.user.model.ClosingMstDTO c = new egovframework.konet.user.model.ClosingMstDTO();
			c.setCloseYm(ym); c.setCompCd(scStr(p.get("compCd")));
			egovframework.konet.user.model.ClosingMstDTO cm = mapper.selectClosingMst(c);
			if (cm != null && "C".equals(cm.getStatus())) throw new Exception("마감 확정된 달(" + ym.substring(0,4) + "-" + ym.substring(4) + ")입니다 — 재고 수불이 잠겨 있어 이동할 수 없습니다.");
		}
		if (p.get("refNo") == null) p.put("refNo", "MV" + System.currentTimeMillis());
		int n = mapper.insertStockMoveLedger(p);
		if (n != 2) throw new Exception("품목코드 " + scStr(p.get("prodCd")) + " 을(를) 상품마스터에서 찾지 못했습니다.");
		return n;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectStockMoveBoard(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockMoveBoard(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectStockMoveList(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockMoveList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectWhInList(java.util.Map<String,Object> p) throws Exception { return mapper.selectWhInList(p); }   // 창고별 입고현황 (2026-12-17)
	@Override public java.util.Map<String,Object> selectWhStockHist(java.util.Map<String,Object> p) throws Exception {
		java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
		r.put("rows", mapper.selectWhStockHist(p));
		r.put("bal", mapper.selectWhStockHistBal(p));
		r.put("closed", mapper.selectWhStockHistClosed(p));
		return r;
	}
	@Override public int cancelStockMove(java.util.Map<String,Object> p) throws Exception { return mapper.cancelStockMove(p); }

	/* ===== 택배 「출력됨」 서버 저장 · 출고장 표 (2026-09-16 P3) ===== */
	@Override public java.util.List<java.util.Map<String,Object>> selectParcelPrintList(String compCd, String frDt, String toDt) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("frDt", frDt); p.put("toDt", toDt);
		return mapper.selectParcelPrintList(p);
	}
	@Override public int markParcelPrint(java.util.List<java.util.Map<String,Object>> rows, String user, String compCd) throws Exception {
		if (rows == null) return 0;
		int n = 0;
		for (java.util.Map<String,Object> r : rows) {
			String dt = scStr(r.get("outDt")).replace("-", ""), nm = scStr(r.get("itemNm"));
			if (dt.length() != 8 || nm.isEmpty()) continue;             // 키가 안 되는 줄은 건너뛴다
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("outDt", dt); p.put("bizCd", scStr(r.get("bizCd"))); p.put("itemNm", nm); p.put("printUser", user);
			n += mapper.upsertParcelPrint(p);
		}
		return n;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectDcList(String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		return mapper.selectDcList(p);
	}
	@Override public int saveDcWh(java.util.Map<String,Object> p) throws Exception { return mapper.updateDcWh(p); }

	/* ===== 마감 집계 ===== */
	@Override public java.util.List<egovframework.konet.user.model.ClosingDTO> selectClosing(egovframework.konet.user.model.ClosingDTO dto) throws Exception { return mapper.selectClosing(dto); }
	/* 출고미상 (매출마감 경고) — 기간 키를 여기서 채운다 (2026-10-14 「매출마감 출고미상도 같은 방식으로 빠르게」, 매퍼 머리말).
	   화면이 fromDt·toDt 를 주면 그 기간, 아니면 ym 의 1일~31일(문자 비교라 31 이면 그 달 끝까지). 둘 다 없으면 종전처럼 빈 목록. */
	@Override public java.util.List<egovframework.konet.user.model.ClosingDTO> selectClosingUnmatched(egovframework.konet.user.model.ClosingDTO dto) throws Exception {
		String fr = scStr(dto.getFromDt()).replace("-", ""), to = scStr(dto.getToDt()).replace("-", "");
		if (fr.length() < 8 || to.length() < 8) {
			String ym = scStr(dto.getYm()).replace("-", "");
			if (ym.length() < 6) return new java.util.ArrayList<egovframework.konet.user.model.ClosingDTO>();
			fr = ym.substring(0, 6) + "01"; to = ym.substring(0, 6) + "31";
		}
		dto.setKeyFrom(fr.substring(0, 8)); dto.setKeyTo(to.substring(0, 8));
		return mapper.selectClosingUnmatched(dto);
	}
	@Override public java.util.List<egovframework.konet.user.model.StockClosingDTO> selectStockClosing(egovframework.konet.user.model.StockClosingDTO dto) throws Exception { return mapper.selectStockClosing(dto); }
	@Override public java.util.List<egovframework.konet.user.model.StockClosingDTO> selectInboundClosing(egovframework.konet.user.model.StockClosingDTO dto) throws Exception { return mapper.selectInboundClosing(dto); }

	@Override public List<CompConDTO> selectCompContList(CompConDTO dto) throws Exception { return mapper.selectCompContList(dto); }
	@Override public List<CompConDTO> getCompContList(CompConDTO dto) throws Exception { return mapper.getCompContList(dto); }
	@Override public String CompContDupChk(CompConDTO dto) throws Exception { return mapper.CompContDupChk(dto); }
	@Override public int insertCompCont(CompConDTO dto) throws Exception { return mapper.insertCompCont(dto); }
	@Override public int updateCompCont(CompConDTO dto) throws Exception { return mapper.updateCompCont(dto); }

	@Override public java.util.List<java.util.Map<String,Object>> selectCommCodeList(java.util.Map<String,Object> param) throws Exception { return mapper.selectCommCodeList(param); }

	// ===== 공통코드 관리 (codecd.jsp) =====
	@Override public List<egovframework.konet.user.model.CodeMdDTO> codeMstList(egovframework.konet.user.model.CodeMdDTO dto) throws Exception { return mapper.codeMstList(dto); }
	@Override public String codeMstDupChk(egovframework.konet.user.model.CodeMdDTO dto) throws Exception { return mapper.codeMstDupChk(dto); }
	@Override public int insertCodeMst(egovframework.konet.user.model.CodeMdDTO dto) throws Exception { return mapper.insertCodeMst(dto); }
	@Override public int updateCodeMst(egovframework.konet.user.model.CodeMdDTO dto) throws Exception { return mapper.updateCodeMst(dto); }
	@Override public List<egovframework.konet.user.model.CodeMdDTO> codeDtlList(egovframework.konet.user.model.CodeMdDTO dto) throws Exception { return mapper.codeDtlList(dto); }
	@Override public String codeDtlDupChk(egovframework.konet.user.model.CodeMdDTO dto) throws Exception { return mapper.codeDtlDupChk(dto); }
	@Override public int insertCodeDtl(egovframework.konet.user.model.CodeMdDTO dto) throws Exception { return mapper.insertCodeDtl(dto); }
	@Override public int updateCodeDtl(egovframework.konet.user.model.CodeMdDTO dto) throws Exception { return mapper.updateCodeDtl(dto); }
	@Override public List<UserDTO> compUserList(UserDTO dto) throws Exception { return mapper.compUserList(dto); }
	@Override public int insertCompUser(UserDTO dto) throws Exception { return mapper.insertCompUser(dto); }
	@Override public int updateCompUser(UserDTO dto) throws Exception { return mapper.updateCompUser(dto); }
	@Override public String CompUserDupChk(UserDTO dto) throws Exception { return mapper.CompUserDupChk(dto); }
	@Override public String CompUseridDupChk(UserDTO dto) throws Exception { return mapper.CompUseridDupChk(dto); }

	@Override
	public UserDTO userInfo(UserDTO dto) throws Exception {
		// TODO Auto-generated method stub
		return mapper.userInfo(dto);
	}

	@Override
	public boolean userPwdReset(UserDTO dto) throws Exception {
		// TODO Auto-generated method stub
		return mapper.userPwdReset(dto);
	}

	@Override
	public boolean userPwdChange(UserDTO dto) throws Exception {
		// TODO Auto-generated method stub
		return mapper.userPwdChange(dto);
	}

	@Override
	public List<SjgnDTO> getSignList(Map<String, Object> map) throws Exception {
		return mapper.getSignList(map);
	}

	@Override
	public String selectLatestTermsSeq(String termsGb) throws Exception {
		return mapper.selectLatestTermsSeq(termsGb);
	}

	@Override
	public int insertPersign(PersignDTO dto) throws Exception {
		return mapper.insertPersign(dto);
	}

	@Override
	public int saveAllPatientAgreements(String userUuid, String regId) throws Exception {
		// SEJONG_APP login.jsp 의 약관 3종 (3=이용약관, 1=개인정보, 2=고유식별) 모두 동의 상태로 저장.
		// T_SIGN_MST/T_PERSIGN_TRAN 이 아직 없거나 비어 있는 케이스(초기 운영)를 흡수하기 위해
		// 각 termsGb 처리를 개별 try/catch 로 격리 — 1개가 실패해도 다른 항목은 계속 시도.
		String[] termsGbList = { "1", "2", "3" };
		int total = 0;
		for (String gb : termsGbList) {
			try {
				String termsSeq = mapper.selectLatestTermsSeq(gb);
				if (termsSeq == null || termsSeq.isEmpty()) {
					// 해당 termsGb 의 활성 약관이 없으면 기록하지 않음 (마스터 미설정/빈 테이블 케이스).
					LOGGER.info("[Persign] no active termsSeq for termsGb={} — skip", gb);
					continue;
				}
				PersignDTO p = new PersignDTO();
				p.setUserUuid(userUuid);
				p.setTermsSeq(termsSeq);
				p.setTermsGb(gb);
				p.setAgreeYn("Y");
				p.setRegId(regId);
				total += mapper.insertPersign(p);
			} catch (Exception perGbEx) {
				// 테이블 미존재 등의 SQL 오류 — 다음 termsGb 계속 시도.
				LOGGER.warn("[Persign] save failed for termsGb={} (table missing/schema mismatch?): {}",
						gb, perGbEx.getMessage());
			}
		}
		return total;
	}


	/* ===== 매입등록 (2026-07-25) =====================================================
	   전표가 원본이고, 재고원장·매입단가 이력은 저장할 때 만들어지는 파생 기록이다.
	   그래서 재고현황·재고마감·매입마감·매출마감 원가가 별도 작업 없이 맞는다.
	   수정은 '지우고 다시 넣기' — 명세 행이 늘거나 줄 수 있어 부분 갱신보다 안전하다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectPurchaseHistByProd(java.util.Map<String,Object> p) throws Exception { return mapper.selectPurchaseHistByProd(p); }
	@Override public java.util.List<egovframework.konet.user.model.PurchaseDTO> selectPurchaseList(egovframework.konet.user.model.PurchaseDTO dto) throws Exception { return mapper.selectPurchaseList(dto); }
	@Override public String selectPurchaseNextNo(egovframework.konet.user.model.PurchaseDTO dto) throws Exception { return mapper.selectPurchaseNextNo(dto); }
	@Override public egovframework.konet.user.model.PurchaseDtlDTO selectVendorLastPrice(egovframework.konet.user.model.PurchaseDtlDTO dto) throws Exception { return mapper.selectVendorLastPrice(dto); }
	@Override public java.util.List<egovframework.konet.user.model.PurchaseDtlDTO> selectPurchasePriceHist(egovframework.konet.user.model.PurchaseDtlDTO dto) throws Exception { return mapper.selectPurchasePriceHist(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPurchaseLedger(egovframework.konet.user.model.PurchaseDTO dto) throws Exception { return mapper.selectPurchaseLedger(dto); }

	@Override public egovframework.konet.user.model.PurchaseDTO selectPurchaseOne(egovframework.konet.user.model.PurchaseDTO dto) throws Exception {
		java.util.List<egovframework.konet.user.model.PurchaseDTO> l = mapper.selectPurchaseList(dto);
		egovframework.konet.user.model.PurchaseDTO head = null;
		for (egovframework.konet.user.model.PurchaseDTO r : l) {
			if (r.getPurchSeq()!=null && r.getPurchSeq().equals(dto.getPurchSeq())) { head = r; break; }
		}
		if (head == null) return null;
		head.setItems(mapper.selectPurchaseDtl(dto));
		fillPurchLineWh(head.getItems(), dto.getPurchSeq());   // 줄별 창고 (2026-12-16)
		return head;
	}
	/* ★매입 줄별 입고 창고 (2026-12-16 사용자 「본사로 왔는데 몇 개는 지사로 입고(전체이든 일부이든) · 반대일 수도 있고 지사 → 본사」)
	     · 줄에 창고(WH_CD)가 있으면 그 줄의 재고 원장이 그 창고로 적힌다. 없으면 전표 머리의 창고(종전).
	     · 칸이 없는 DB(스크립트 docs/sql/20261216_purch_dtl_wh.sql 전)에서는 줄 창고를 «통째로 무시»한다 — 원장만 줄 창고로 적고 명세에 못 남기면
	       다음에 그 전표를 열어 저장할 때 재고가 전표 창고로 되돌아간다(조용히 옮겨지는 사고). 그래서 저장 첫머리에서 칸이 있는지부터 본다. */
	/* 칸이 있는 것을 한 번 확인하면 기억한다(칸은 사라지지 않는다). 없을 때는 물을 때마다 다시 본다 — 스크립트를 돌린 뒤 재기동 없이 켜지게.
	   ★저장(savePurchase)은 이 «기억한 값»만 본다 — 저장 트랜잭션 안에서 실패하는 조회를 돌리지 않으려고. 화면·저장 관문(컨트롤러)이 먼저 물어 둔다. */
	private static volatile boolean purchLineWhCol = false;
	@Override public boolean purchLineWhOk() {
		if (purchLineWhCol) return true;
		try { java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("purchSeq", -1L); mapper.selectPurchaseDtlWh(p); purchLineWhCol = true; return true; }
		catch (Exception e) { return false; }
	}
	private void fillPurchLineWh(java.util.List<egovframework.konet.user.model.PurchaseDtlDTO> items, Long purchSeq) {
		if (items == null || items.isEmpty() || purchSeq == null || !purchLineWhOk()) return;
		try {
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("purchSeq", purchSeq);
			java.util.Map<String,String> m = new java.util.HashMap<String,String>();
			for (java.util.Map<String,Object> r : mapper.selectPurchaseDtlWh(p)) { if (r != null && r.get("dtlSeq") != null && r.get("whCd") != null) m.put(String.valueOf(r.get("dtlSeq")), String.valueOf(r.get("whCd")).trim()); }
			for (egovframework.konet.user.model.PurchaseDtlDTO d : items) { if (d.getDtlSeq() != null) d.setWhCd(m.get(String.valueOf(d.getDtlSeq()))); }
		} catch (Exception e) { /* 칸이 없는 DB — 줄 창고 없이(전표 창고) */ }
	}

	@Override public int savePurchase(egovframework.konet.user.model.PurchaseDTO dto) throws Exception {
		boolean isNew = (dto.getPurchSeq() == null || dto.getPurchSeq() <= 0);
		if (isNew) {
			if (dto.getPurchNo()==null || dto.getPurchNo().trim().isEmpty()) dto.setPurchNo(mapper.selectPurchaseNextNo(dto));
			mapper.insertPurchaseMst(dto);          // useGeneratedKeys → dto.purchSeq 채워짐
		} else {
			/* ★바꾼 매입일자에 같은 번호가 있으면 지우기 전에 멈춘다 (2026-11-16) — 수정은 번호를 그대로 두고 날짜만 바꾸므로
			     겹치면 머리 고치기가 고유 키에 걸린다. (이제 저장은 트랜잭션이라 실패해도 되돌아가지만, 무엇이 문제인지 말해 준다) */
			if (mapper.countPurchaseNoDup(dto) > 0)
				throw new IllegalStateException(dto.getPurchDt() + " 에 이미 같은 번호(" + dto.getPurchNo() + ")의 매입전표가 있어 매입일자를 바꿀 수 없습니다. 그 날짜로 옮기려면 [복사저장]으로 새 전표를 만들고 이 전표를 삭제하세요.");
			// 이 전표가 만든 파생 원장·명세를 먼저 걷어낸다(전표번호는 그대로 유지)
			mapper.deletePurchaseLedger(dto);
			mapper.deletePurchaseDtlAll(dto);
			mapper.updatePurchaseMst(dto);
		}
		java.util.List<egovframework.konet.user.model.PurchaseDtlDTO> items = dto.getItems();
		if (items == null) return 0;
		java.util.Map<String,Object> fn = compFunc();      // 회사 설정 「기능」 (2026-09-11) — 입고 매입단가 갱신 규칙
		boolean lineWhOk = purchLineWhCol;                 // 줄별 창고 칸이 있는 DB 인지 (2026-12-16 · 저장 관문이 먼저 확인해 둔 값) — 없으면 줄 창고를 통째로 무시(전표 창고)
		String headWh = dto.getWhCd() == null ? "" : dto.getWhCd().trim();
		String refNo = ym8(dto.getPurchDt()) + "-" + (dto.getPurchNo()==null?"":dto.getPurchNo());
		int rowNo = 0;
		for (egovframework.konet.user.model.PurchaseDtlDTO d : items) {
			if (d.getProdCd()==null || d.getProdCd().trim().isEmpty()) continue;   // 빈 줄 건너뜀
			rowNo++;
			d.setPurchSeq(dto.getPurchSeq());
			d.setRowNo(rowNo);
			d.setRegUser(dto.getRegUser()); d.setRegIp(dto.getRegIp());
			if (d.getTrxGb()==null || d.getTrxGb().trim().isEmpty()) d.setTrxGb("매입");
			/* ★부호 정규화 (2026-09-05) — 규칙 : 명세의 수량·금액은 늘 양수, 반품은 TRX_GB 로만 표시.
			     화면에서 「음수 수량 + 반품」이 함께 들어오면 머리 합계(화면)·재고원장(아래 -q)·조회 SQL(CASE 반품 → −)이
			     각자 한 번씩 더 뒤집어, 반품인데 매입액이 더해지고 재고가 늘었다(2026-07-29/0005 실사고). 여기서 한 번 더 막는다. */
			boolean negQ = d.getQty()!=null && d.getQty() < 0;
			if (negQ && !isRtnS(d.getTrxGb())) d.setTrxGb("반품");
			if (negQ || isRtnS(d.getTrxGb())) {
				d.setBoxQty(absD(d.getBoxQty())); d.setEaQty(absD(d.getEaQty())); d.setQty(absD(d.getQty()));
				d.setAmt(absD(d.getAmt())); d.setSupplyAmt(absD(d.getSupplyAmt())); d.setVatAmt(absD(d.getVatAmt())); d.setTotAmt(absD(d.getTotAmt()));
			}

			// ① 파생 재고원장 — 반품이면 R(+), 매입이면 I(+). 원장 QTY 는 int 라 반올림한다
			//    ★매입 「불량반품」(2026-09-11 회사 설정)은 반품과 같다 — 불량품을 거래처로 되돌려 보내므로 재고에서 빠진다
			egovframework.konet.user.model.StockLedgerDTO led = new egovframework.konet.user.model.StockLedgerDTO();
			led.setProdSeq(d.getProdSeq()); led.setProdCd(d.getProdCd());
			led.setTrxDt(dto.getPurchDt());
			led.setIoGb(isRtnS(d.getTrxGb()) ? "R" : "I");
			double q = d.getQty()==null ? 0d : d.getQty();
			led.setQty((int) Math.round(isRtnS(d.getTrxGb()) ? -q : q));
			led.setUnitPrice(d.getUnitPrice());
			led.setAmt(d.getAmt());
			led.setVendorCd(dto.getVendorCd());
			/* 줄 창고 (2026-12-16) — 전표 창고와 다를 때만 값으로 남긴다(같으면 비워 전표 창고를 따르게 — 나중에 전표 창고를 바꾸면 같이 옮겨진다) */
			String lineWh = (lineWhOk && d.getWhCd() != null) ? d.getWhCd().trim() : "";
			if (lineWh.equals(headWh)) lineWh = "";
			d.setWhCd(lineWh.isEmpty() ? null : lineWh);
			led.setWhCd(lineWh.isEmpty() ? dto.getWhCd() : lineWh);   // 줄 창고 → 없으면 전표 창고(비면 기본창고) — 2026-09-16 P3 · 2026-12-16
			led.setRefGb("PURCH"); led.setRefNo(refNo);
			led.setRemark(d.getRemark());
			led.setRegUser(dto.getRegUser()); led.setRegIp(dto.getRegIp());
			mapper.insertStockLedger(led);
			mapper.recalcStockMst(led);

			mapper.insertPurchaseDtl(d);
			if (!lineWh.isEmpty()) {   // 방금 넣은 줄에 창고를 적는다 — 실패하면 저장 전체를 되돌린다(원장과 명세가 어긋나면 안 된다)
				java.util.Map<String,Object> wp = new java.util.HashMap<String,Object>(); wp.put("dtlSeq", d.getDtlSeq()); wp.put("whCd", lineWh);
				mapper.updatePurchaseDtlWh(wp);
			}

			// ② 매입단가 이력 — 판매단가가 정산엑셀에서 쌓이는 것과 같은 방식(적용일자 = 매입일자)
			if (d.getUnitPrice()!=null && d.getUnitPrice() > 0 && !isRtnS(d.getTrxGb())) {
				egovframework.konet.user.model.ProdInpriceDTO ip = new egovframework.konet.user.model.ProdInpriceDTO();
				ip.setProdSeq(d.getProdSeq()); ip.setProdCd(d.getProdCd());
				ip.setVendorCd(dto.getVendorCd()); ip.setVendorNm(dto.getVendorNm());
				ip.setApplyDt(dto.getPurchDt()); ip.setInPrice(d.getUnitPrice());
				ip.setRemark("매입등록 " + refNo);
				ip.setRegUser(dto.getRegUser()); ip.setRegIp(dto.getRegIp());
				try {
					mapper.insertInprice(ip);                    // 이력은 설정과 무관하게 늘 남긴다
					/* 회사 설정 「입고」(2026-09-11) — 매입단가 자동 갱신(기본 예 = 종전) · 평균 매입단가 사용(기본 아니오) */
					if ("Y".equals(funcStr(fn, "inPriceAuto", "Y"))) {
						if ("Y".equals(funcStr(fn, "inPriceAvg", "N"))) {
							Double avg = mapper.selectAvgInPrice(ip);   // 방금 넣은 입고(원장)까지 포함된 평균
							if (avg != null && avg > 0) ip.setInPrice(Math.round(avg * 100d) / 100d);
						}
						mapper.syncProdInPrice(ip);
					}
				}
				catch (Exception ignore) { LOGGER.warn("매입단가 이력 적재 건너뜀 : " + d.getProdCd() + " / " + ignore.getMessage()); }
			}
		}
		return rowNo;
	}

	@Override public int deletePurchase(egovframework.konet.user.model.PurchaseDTO dto) throws Exception {
		mapper.deletePurchaseLedger(dto);
		mapper.deletePurchaseDtlAll(dto);
		return mapper.deletePurchaseMst(dto);
	}
	/** 이 매입전표의 품목 중 전표 뒤에 재고조정을 한 품목 (2026-11-25) — 삭제·수량 수정 전 경고용. 조회만 한다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectPurchaseAdjAfter(java.util.Map<String,Object> p) throws Exception { return mapper.selectPurchaseAdjAfter(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectAdjFixAfter(java.util.Map<String,Object> p) throws Exception { return mapper.selectAdjFixAfter(p); }
	/** 이 판매전표의 품목 중 전표 뒤에 재고조정을 한 품목 (2026-11-25) — 삭제·수량 수정 전 경고용. 조회만 한다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesTrxAdjAfter(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesTrxAdjAfter(p); }
	/** 지운 매입전표 목록 (2026-11-25) — 매입등록 [🗑 삭제 전표] 창. 조회만 한다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectStockAdjDrift(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockAdjDrift(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPurchaseDelList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPurchaseDelList(p); }
	/** 지운 매입전표 되살리기 전 확인 (2026-11-25) — 머리(번호 겹침·닮은 전표) + 줄(현재고 · 지운 뒤 재고조정). 조회만 한다. 없으면 null. */
	@Override public java.util.Map<String,Object> purchaseRestoreInfo(Long purchSeq, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("purchSeq", purchSeq); p.put("compCd", compCd);
		java.util.Map<String,Object> h = mapper.selectPurchaseDelInfo(p);
		if (h == null) return null;
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("head", h); res.put("lines", mapper.selectPurchaseDelLines(p));
		return res;
	}
	/** 지운 매입전표 되살리기 (2026-11-25 사용자 「지운 전표 되살리기도 넣어줘」).
	 *  ①머리를 Y 로(같은 날 같은 번호가 그새 다른 전표에 쓰였으면 그 날 다음 번호로) ②지울 때 살아 있던 줄만 Y 로
	 *  ③살린 줄로 재고 원장을 다시 만든다 — 저장(savePurchase)의 ①과 같은 식(매입 I · 반품 R −수량 · 근거번호 = 일자-번호).
	 *  매입단가 이력·마스터 매입가는 손대지 않는다(지울 때도 안 지웠다). 발주 연결(PO_DTL_SEQ)은 줄에 남아 있어 그대로 되살아난다.
	 *  ★트랜잭션 — context-transaction.xml 의 trxSaveTx 에 이 메서드를 넣었다(중간에 실패하면 통째로 되돌린다). */
	@Override public java.util.Map<String,Object> restorePurchase(Long purchSeq, String compCd, String user, String ip, java.util.List<String> prodCds) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("purchSeq", purchSeq); p.put("compCd", compCd);
		java.util.Map<String,Object> h = mapper.selectPurchaseDelInfo(p);
		if (h == null) throw new IllegalStateException("지운 전표를 찾지 못했습니다 — 이미 되살렸거나 없는 전표입니다.");
		String purchDt = String.valueOf(h.get("purchDt")).trim();
		String oldNo = h.get("purchNo") == null ? "" : String.valueOf(h.get("purchNo")).trim();
		String no = oldNo;
		if ("Y".equals(String.valueOf(h.get("dupYn"))) || oldNo.isEmpty()) no = String.valueOf(h.get("nextNo")).trim();
		p.put("purchNo", no); p.put("updUser", user); p.put("updIp", ip);
		if (mapper.restorePurchaseMst(p) <= 0) throw new IllegalStateException("전표를 되살리지 못했습니다 — 이미 되살린 전표일 수 있습니다.");
		/* ★고른 품목만 (2026-11-25 「펼쳐진 내용 전체선택 개별선택 살리기」) — prodCds 가 있으면 그 품목 줄만 되살리고, 머리 합계를 되살린 줄만으로 다시 센다.
		   비면 지울 때 살아 있던 줄 전부(종전). 고른 품목이 그 전표에 하나도 없으면 되살리지 않는다(트랜잭션이라 머리도 되돌아간다). */
		java.util.List<String> pick = new java.util.ArrayList<String>();
		if (prodCds != null) for (String c : prodCds) { if (c != null && !c.trim().isEmpty() && !pick.contains(c.trim())) pick.add(c.trim()); }
		p.put("prodCds", pick.isEmpty() ? null : pick);
		int lines = mapper.restorePurchaseDtlLast(p);
		if (lines <= 0) throw new IllegalStateException("되살릴 품목 줄이 없습니다 — 고른 품목이 이 전표에 없거나 이미 되살린 전표입니다.");
		if (!pick.isEmpty()) mapper.recalcPurchaseMstTotal(p);
		egovframework.konet.user.model.PurchaseDTO q = new egovframework.konet.user.model.PurchaseDTO();
		q.setPurchSeq(purchSeq); q.setCompCd(compCd);
		String refNo = ym8(purchDt) + "-" + no;
		String vendorCd = h.get("vendorCd") == null ? null : String.valueOf(h.get("vendorCd"));
		String whCd = h.get("whCd") == null || String.valueOf(h.get("whCd")).trim().isEmpty() ? null : String.valueOf(h.get("whCd")).trim();
		int led = 0;
		java.util.List<egovframework.konet.user.model.PurchaseDtlDTO> rsItems = mapper.selectPurchaseDtl(q);
		fillPurchLineWh(rsItems, purchSeq);   // 되살릴 때도 줄 창고 그대로 (2026-12-16)
		for (egovframework.konet.user.model.PurchaseDtlDTO d : rsItems) {
			if (d.getProdCd() == null || d.getProdCd().trim().isEmpty()) continue;
			boolean rtn = isRtnS(d.getTrxGb());
			double qty = d.getQty() == null ? 0d : Math.abs(d.getQty());
			egovframework.konet.user.model.StockLedgerDTO l = new egovframework.konet.user.model.StockLedgerDTO();
			l.setCompCd(compCd);
			l.setProdSeq(d.getProdSeq()); l.setProdCd(d.getProdCd());
			l.setTrxDt(purchDt);
			l.setIoGb(rtn ? "R" : "I");
			l.setQty((int) Math.round(rtn ? -qty : (d.getQty() == null ? 0d : d.getQty())));
			l.setUnitPrice(d.getUnitPrice());
			l.setAmt(d.getAmt());
			l.setVendorCd(vendorCd);
			l.setWhCd(d.getWhCd() != null && !d.getWhCd().trim().isEmpty() ? d.getWhCd().trim() : whCd);   // 줄 창고 → 없으면 전표 창고 (2026-12-16)
			l.setRefGb("PURCH"); l.setRefNo(refNo);
			l.setRemark(d.getRemark());
			l.setRegUser(user); l.setRegIp(ip);
			mapper.insertStockLedger(l);
			mapper.recalcStockMst(l);
			led++;
		}
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("purchSeq", purchSeq); res.put("purchDt", purchDt); res.put("purchNo", no); res.put("oldNo", oldNo);
		res.put("partial", pick.isEmpty() ? "N" : "Y");
		res.put("lines", lines); res.put("ledger", led);
		return res;
	}
	/** 한 품목의 지운 매입전표 입고 줄 (2026-11-25) — 품목별재고현황 수불 내역의 「삭제된 입고」 줄. 조회만 한다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectProdDelPurch(java.util.Map<String,Object> p) throws Exception { return mapper.selectProdDelPurch(p); }
	/** 지운 판매전표 목록 (2026-11-25) — 판매등록 [🗑 삭제 전표] 창. 조회만 한다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesTrxDelList(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesTrxDelList(p); }
	/** 지운 판매전표 되살리기 전 확인 (2026-11-25) — 머리(번호 겹침·닮은 전표) + 줄(현재고 · 지운 뒤 재고조정). 조회만 한다. 없으면 null. */
	@Override public java.util.Map<String,Object> salesRestoreInfo(Long saleSeq, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("saleSeq", saleSeq); p.put("compCd", compCd);
		java.util.Map<String,Object> h = mapper.selectSalesTrxDelInfo(p);
		if (h == null) return null;
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("head", h); res.put("lines", mapper.selectSalesTrxDelLines(p));
		return res;
	}
	/** 지운 판매전표 되살리기 (2026-11-25 사용자 「판매전표 되살리기도 넣어줘」) — restorePurchase 의 판매 판.
	 *  ①머리를 Y 로(같은 날 같은 번호가 그새 쓰였으면 그 날 다음 번호) ②지울 때 살아 있던 줄만 Y 로
	 *  ③살린 줄로 재고 원장을 다시 만든다 — 저장(saveSalesTrx)과 같은 식 : 판매 O · 반품 R · 불량반품은 원장 없음 · 수량 = 합계수량 − 출고차감(0 이면 줄을 안 만든다).
	 *  판매단가 이력·견적 연결·공유 주소는 손대지 않는다. 저장 때의 재고 부족·여신 제한(salesLimitMsg)은 거치지 않는다(전에 한 번 저장됐던 전표다).
	 *  ★트랜잭션 — context-transaction.xml 의 trxSaveTx 에 이 메서드를 넣었다. */
	@Override public java.util.Map<String,Object> restoreSalesTrx(Long saleSeq, String compCd, String user, String ip, java.util.List<String> prodCds) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("saleSeq", saleSeq); p.put("compCd", compCd);
		java.util.Map<String,Object> h = mapper.selectSalesTrxDelInfo(p);
		if (h == null) throw new IllegalStateException("지운 전표를 찾지 못했습니다 — 이미 되살렸거나 없는 전표입니다.");
		String saleDt = String.valueOf(h.get("saleDt")).trim();
		String oldNo = h.get("saleNo") == null ? "" : String.valueOf(h.get("saleNo")).trim();
		String no = oldNo;
		if ("Y".equals(String.valueOf(h.get("dupYn"))) || oldNo.isEmpty()) no = String.valueOf(h.get("nextNo")).trim();
		p.put("saleNo", no); p.put("updUser", user); p.put("updIp", ip);
		if (mapper.restoreSalesTrxMst(p) <= 0) throw new IllegalStateException("전표를 되살리지 못했습니다 — 이미 되살린 전표일 수 있습니다.");
		/* ★고른 품목만 (2026-11-25 「펼쳐진 내용 전체선택 개별선택 살리기」) — prodCds 가 있으면 그 품목 줄만 되살리고, 머리 합계를 되살린 줄만으로 다시 센다.
		   비면 지울 때 살아 있던 줄 전부(종전). 고른 품목이 그 전표에 하나도 없으면 되살리지 않는다(트랜잭션이라 머리도 되돌아간다). */
		java.util.List<String> pick = new java.util.ArrayList<String>();
		if (prodCds != null) for (String c : prodCds) { if (c != null && !c.trim().isEmpty() && !pick.contains(c.trim())) pick.add(c.trim()); }
		p.put("prodCds", pick.isEmpty() ? null : pick);
		int lines = mapper.restoreSalesTrxDtlLast(p);
		if (lines <= 0) throw new IllegalStateException("되살릴 품목 줄이 없습니다 — 고른 품목이 이 전표에 없거나 이미 되살린 전표입니다.");
		if (!pick.isEmpty()) mapper.recalcSalesTrxMstTotal(p);
		egovframework.konet.user.model.SalesTrxDTO q = new egovframework.konet.user.model.SalesTrxDTO();
		q.setSaleSeq(saleSeq); q.setCompCd(compCd);
		String refNo = ym8(saleDt) + "-" + no;
		String custCd = h.get("custCd") == null ? null : String.valueOf(h.get("custCd"));
		String whCd = h.get("whCd") == null || String.valueOf(h.get("whCd")).trim().isEmpty() ? null : String.valueOf(h.get("whCd")).trim();
		int led = 0;
		for (egovframework.konet.user.model.SalesTrxDtlDTO d : mapper.selectSalesTrxDtl(q)) {
			if (d.getProdCd() == null || d.getProdCd().trim().isEmpty()) continue;
			if ("불량반품".equals(d.getTrxGb())) continue;                       // 불량반품은 재고로 돌아오지 않는다 — 원장 없음(저장과 같다)
			double cutQ = stockCutOf(d);
			int outQ = (int) Math.round(stockOutQty(d));
			egovframework.konet.user.model.StockLedgerDTO l = new egovframework.konet.user.model.StockLedgerDTO();
			l.setCompCd(compCd);
			l.setProdSeq(d.getProdSeq()); l.setProdCd(d.getProdCd());
			l.setTrxDt(saleDt);
			l.setIoGb("반품".equals(d.getTrxGb()) ? "R" : "O");
			l.setQty(outQ);
			l.setUnitPrice(d.getUnitPrice());
			l.setAmt(d.getAmt());
			l.setVendorCd(custCd);
			l.setWhCd(whCd);
			l.setRefGb("SALE"); l.setRefNo(refNo);
			String lrm = d.getRemark() == null ? "" : d.getRemark().trim();
			if (cutQ > 0) lrm = (lrm.isEmpty() ? "" : lrm + " · ") + "출고차감 " + fmtN(cutQ) + " (전표 수량 " + fmtN(Math.abs(d.getQty()==null ? 0d : d.getQty())) + ")";
			l.setRemark(lrm.isEmpty() ? d.getRemark() : lrm);
			l.setRegUser(user); l.setRegIp(ip);
			if (outQ > 0) { mapper.insertStockLedger(l); led++; }
			mapper.recalcStockMst(l);
		}
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		dayClosePendSale(compCd, user, ip);   // 출고 일마감(2026-12-14) — 마감 안 된 날의 전표면 되살린 원장 줄도 마감 대기로
		res.put("saleSeq", saleSeq); res.put("saleDt", saleDt); res.put("saleNo", no); res.put("oldNo", oldNo);
		res.put("partial", pick.isEmpty() ? "N" : "Y");
		res.put("lines", lines); res.put("ledger", led);
		return res;
	}
	/** 한 품목의 지운 판매전표 출고 줄 (2026-11-25) — 수불 내역 「삭제된 출고」 · 월별 출고현황 출고내역. 조회만 한다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectProdDelSales(java.util.Map<String,Object> p) throws Exception { return mapper.selectProdDelSales(p); }

	/** 'yyyy-mm-dd' | 'yyyymmdd' → 'yyyymmdd' */
	private String ym8(String s) { return s==null ? "" : s.replace("-", "").trim(); }
	/** 반품 줄인가 — 「불량반품」(2026-09-11 회사 설정 「불량 반품 사용」)도 금액 부호는 반품과 같다 */
	private static boolean isRtnS(String g) { return "반품".equals(g) || "불량반품".equals(g); }
	/** 회사 설정 「기능」 한 덩어리 (기준정보관리 ▸ 회사 정보 수정, 2026-09-11) — TBL_COMP_SET.SET_JSON 의 func.
	 *  ★못 읽으면 빈 맵 = 종전 동작(기본값은 화면 comp-set.js 의 DEF 와 같게 호출부에서 준다). */
	@SuppressWarnings("unchecked")
	private java.util.Map<String,Object> compFunc() {
		try {
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", egovframework.konet.cmmn.CompCdContext.get());
			String js = mapper.selectCompSetJson(p);
			if (js == null || js.trim().isEmpty()) return new java.util.HashMap<String,Object>();
			java.util.Map<String,Object> all = new com.fasterxml.jackson.databind.ObjectMapper().readValue(js, java.util.Map.class);
			Object f = all.get("func");
			return f instanceof java.util.Map ? (java.util.Map<String,Object>) f : new java.util.HashMap<String,Object>();
		} catch (Exception e) {
			LOGGER.warn("회사 설정 읽기 실패 — 종전 동작으로 : " + e.getMessage());
			return new java.util.HashMap<String,Object>();
		}
	}
	private static String funcStr(java.util.Map<String,Object> f, String k, String def) {
		Object v = f.get(k); return (v == null || String.valueOf(v).trim().isEmpty()) ? def : String.valueOf(v);
	}

	/** 판매 저장 전 «회사 설정» 관문 (2026-09-11 회사 정보 수정 「기능 ▸ 매출」) — 막을 이유가 있으면 그 글을, 없으면 null.
	 *  · 재고 부족 제한 : 품목마다 (판매 − 반품) 수량이 판매 가능 재고(원장 누계 + 이 전표가 이미 잡아 둔 출고)를 넘으면 막는다.
	 *    불량반품은 재고로 안 돌아가므로 빼지 않는다. 늘리지 않은 품목(고친 뒤 수량이 줄었거나 같은)은 막지 않는다.
	 *  · 여신 초과 제한 : 거래후잔고(원장 잔고 − 이 전표가 이미 반영한 몫 + 이번 전표)가 거래처 여신한도를 넘으면 막는다.
	 *    잔고를 줄이는 저장(금액을 낮춤)은 막지 않는다. 한도가 비었거나 0 이면 한도 없음. */
	@Override public String salesLimitMsg(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception {
		java.util.Map<String,Object> f = compFunc();
		boolean stockOn  = "Y".equals(funcStr(f, "stockLimit", "N"));
		boolean creditOn = "Y".equals(funcStr(f, "creditLimit", "N"));
		if (!stockOn && !creditOn) return null;
		egovframework.konet.user.model.SalesTrxDTO old = null;
		if (dto.getSaleSeq() != null && dto.getSaleSeq() > 0) {
			egovframework.konet.user.model.SalesTrxDTO q = new egovframework.konet.user.model.SalesTrxDTO();
			q.setSaleSeq(dto.getSaleSeq());
			java.util.List<egovframework.konet.user.model.SalesTrxDTO> l = mapper.selectSalesTrxList(q);
			for (egovframework.konet.user.model.SalesTrxDTO r : l) if (dto.getSaleSeq().equals(r.getSaleSeq())) { old = r; break; }
		}
		if (stockOn && dto.getItems() != null) {
			String oldRef = old == null ? "" : ym8(old.getSaleDt()) + "-" + (old.getSaleNo()==null?"":old.getSaleNo());
			java.util.Map<String,Double> need = new java.util.LinkedHashMap<String,Double>();
			java.util.Map<String,String> nm = new java.util.HashMap<String,String>();
			for (egovframework.konet.user.model.SalesTrxDtlDTO d : dto.getItems()) {
				if (d.getProdCd()==null || d.getProdCd().trim().isEmpty()) continue;
				double q = stockOutQty(d);   // 재고로 실제 나가는 수량 = 합계수량 − 출고차감 (2026-10-02)
				String g = d.getTrxGb();
				double sgn = "반품".equals(g) ? -1 : ("불량반품".equals(g) ? 0 : 1);
				if (d.getQty()!=null && d.getQty() < 0 && !"불량반품".equals(g)) sgn = -1;   // 음수 수량 = 반품(saveSalesTrx 와 같은 해석)
				String cd = d.getProdCd().trim();
				need.put(cd, (need.containsKey(cd) ? need.get(cd) : 0d) + sgn * q);
				if (!nm.containsKey(cd)) nm.put(cd, d.getProdNm()==null ? "" : d.getProdNm());
			}
			StringBuilder sb = new StringBuilder(); int cnt = 0;
			for (java.util.Map.Entry<String,Double> e : need.entrySet()) {
				if (e.getValue() <= 0) continue;
				java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
				p.put("prodCd", e.getKey()); p.put("refNo", oldRef);
				p.put("whCd", dto.getWhCd());          // 재고 제한은 전표 창고의 재고로(비면 전 창고) — 2026-09-16 P3
				java.util.Map<String,Object> r = mapper.selectStockAvailForSale(p);
				double cur  = r == null || r.get("cur")  == null ? 0d : ((Number) r.get("cur")).doubleValue();
				double mine = r == null || r.get("mine") == null ? 0d : ((Number) r.get("mine")).doubleValue();
				double avail = cur + mine;
				if (e.getValue() > avail + 0.0001 && e.getValue() > mine + 0.0001) {
					/* ★글만 돌려준다(HTML 없이) — 화면이 이 글을 escape 해서 찍는다 */
					if (cnt < 8) sb.append(" · ").append(e.getKey()).append(' ').append(nm.get(e.getKey()))
					              .append(" (판매 ").append(fmtN(e.getValue())).append(" / 재고 ").append(fmtN(avail)).append(')');
					cnt++;
				}
			}
			if (cnt > 0) return "재고가 모자라 저장하지 않았습니다 [회사 설정 「재고 부족 제한」]" + sb
			                  + (cnt > 8 ? " … 외 " + (cnt - 8) + "품목" : "")
			                  + " — 수량을 줄이거나 기준정보관리 ▸ 회사 정보 수정 ▸ 기능에서 제한을 끌 수 있습니다.";
		}
		if (creditOn) {
			egovframework.konet.user.model.VendorDTO vq = new egovframework.konet.user.model.VendorDTO();
			vq.setVendorCd(dto.getCustCd());
			java.util.List<egovframework.konet.user.model.VendorDTO> vl = mapper.selectVendorMst(vq);
			double limit = 0d;
			if (vl != null && !vl.isEmpty() && vl.get(0).getCreditLimit() != null && !vl.get(0).getCreditLimit().trim().isEmpty())
				try { limit = Double.parseDouble(vl.get(0).getCreditLimit().trim()); } catch (NumberFormatException ignore) {}
			if (limit > 0) {
				egovframework.konet.user.model.SettleTrxDTO sq = new egovframework.konet.user.model.SettleTrxDTO();
				sq.setCustCd(dto.getCustCd());
				double bal = 0d;
				for (java.util.Map<String,Object> r : mapper.selectCustLedger(sq)) {
					bal += numOf(r.get("saleAmt")) - numOf(r.get("dcAmt")) - numOf(r.get("rcvAmt")) - numOf(r.get("discAmt"));
				}
				double oldNet = old == null ? 0d : dbl(old.getTotAmt()) - dbl(old.getPayAmt()) - dbl(old.getDcAmt());
				double newNet = dbl(dto.getTotAmt()) - dbl(dto.getPayAmt()) - dbl(dto.getDcAmt());
				double after = bal - oldNet + newNet;
				if (after > limit + 0.5 && newNet > oldNet + 0.5)
					return "여신한도를 넘어 저장하지 않았습니다 [회사 설정 「여신 초과 제한」]"
					     + " · 여신한도 " + fmtN(limit) + " / 거래후잔고 " + fmtN(after) + " (초과 " + fmtN(after - limit) + ")"
					     + " — 수금을 함께 넣거나, 거래처의 여신한도를 올리거나, 회사 정보 수정 ▸ 기능에서 제한을 끌 수 있습니다.";
			}
		}
		return null;
	}
	private static double numOf(Object o) {
		if (o == null) return 0d;
		if (o instanceof Number) return ((Number) o).doubleValue();
		try { return Double.parseDouble(String.valueOf(o).replace(",", "")); } catch (NumberFormatException e) { return 0d; }
	}
	private static double dbl(Object o) { return numOf(o); }
	private static String fmtN(double v) {
		return (Math.abs(v - Math.rint(v)) < 0.0005) ? String.format("%,d", (long) Math.rint(v)) : String.format("%,.3f", v);
	}
	/** null 은 그대로, 값은 절대값 — 전표 명세 부호 정규화용 (2026-09-05) */
	private static Double absD(Double v) { return v==null ? null : Math.abs(v); }
	/* ===== 수금/지급 등록 — 2026-07-25 ===== */
	@Override public java.util.List<egovframework.konet.user.model.SettleTrxDTO> selectSettleList(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception { return mapper.selectSettleList(dto); }
	@Override public String selectSettleNextNo(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception { return mapper.selectSettleNextNo(dto); }
	@Override public int insertSettleTrx(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception {
		if (dto.getTrxNo()==null || dto.getTrxNo().trim().isEmpty()) dto.setTrxNo(mapper.selectSettleNextNo(dto));
		return mapper.insertSettleTrx(dto);
	}
	@Override public int updateSettleTrx(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception { return mapper.updateSettleTrx(dto); }
	@Override public int deleteSettleTrx(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception { return mapper.deleteSettleTrx(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectCustLedger(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception { return mapper.selectCustLedger(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectCustBalance(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception { return mapper.selectCustBalance(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectCustDayDetail(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception { return mapper.selectCustDayDetail(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectDayBook(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception { return mapper.selectDayBook(dto); }
	/* ===== 종합실적 (2026-11-11) — 홀세일 「종합실적」 옮김. 셈은 전부 화면(perfSummary.jsp)이 하고 여기는 재료만 모은다.
	   · rows : selectPerfRows(머리말 참고). 날짜는 yyyymmdd 로 맞춰 넘긴다. 창고를 골랐을 때 창고 없는 전표·정산서·토더는 기본 창고(DEFAULT_YN='Y', 없으면 첫 창고)로 본다.
	   · expD : TBL_EXPENSE_DTL 이 아직 없는 회사(DDL 전)면 조용히 빈 목록 — 월 지출(expM)만으로 기간계를 낸다. */
	@Override public java.util.Map<String,Object> selectPerfData(java.util.Map<String,Object> p) throws Exception {
		java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
		String fr = String.valueOf(p.get("frDt") == null ? "" : p.get("frDt")).replace("-", "");
		String to = String.valueOf(p.get("toDt") == null ? "" : p.get("toDt")).replace("-", "");
		p.put("frDt", fr); p.put("toDt", to);
		if (p.get("defWh") == null) p.put("defWh", perfDefaultWh(String.valueOf(p.get("compCd"))));
		r.put("rows", mapper.selectPerfRows(p));
		r.put("expM", mapper.selectPerfExpenseM(p));
		try { r.put("expD", mapper.selectPerfExpenseD(p)); }
		catch (Exception e) { LOGGER.error(" selectPerfExpenseD WARN(표 없음?) : " + e.getMessage()); r.put("expD", new java.util.ArrayList<Object>()); }
		r.put("defWh", p.get("defWh"));
		return r;
	}
	@Override public java.util.Map<String,Object> selectPerfInit(java.util.Map<String,Object> p) throws Exception {
		java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
		r.put("mgrs", mapper.selectPerfMgrList(p));
		java.util.Map<String,Object> w = new java.util.HashMap<String,Object>(); w.put("compCd", p.get("compCd")); w.put("useOnly", "Y");
		r.put("whs", mapper.selectWhList(w));
		r.put("defWh", perfDefaultWh(String.valueOf(p.get("compCd"))));
		return r;
	}
	/* 기본 창고 코드 — DEFAULT_YN='Y' 가 있으면 그것, 없으면 정렬 첫 창고, 창고가 하나도 없으면 '' */
	private String perfDefaultWh(String compCd) {
		try {
			java.util.Map<String,Object> w = new java.util.HashMap<String,Object>(); w.put("compCd", compCd); w.put("useOnly", "Y");
			java.util.List<java.util.Map<String,Object>> whs = mapper.selectWhList(w);
			if (whs == null || whs.isEmpty()) return "";
			for (java.util.Map<String,Object> x : whs) if ("Y".equals(String.valueOf(x.get("defaultYn")))) return String.valueOf(x.get("whCd"));
			return String.valueOf(whs.get(0).get("whCd"));
		} catch (Exception e) { return ""; }
	}

	/* ===== 판매등록 — 2026-07-25. savePurchase 와 대칭 =====
	   매입은 재고가 들어오고(I), 판매는 나간다(O). 그 한 가지가 다르다.
	   매입에 있던 '매입단가 이력 적재'는 여기 없다 — 판매단가 이력은 상품관리의
	   판매가 탭(TBL_PROD_SALEPRICE_HST)이 따로 담당하고, 그건 정산서 밖 판매도
	   손으로 등록할 수 있게 열어둔 칸이라 전표가 덮어쓰면 안 된다. */
	@Override public java.util.List<egovframework.konet.user.model.SalesTrxDTO> selectSalesTrxList(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception { return mapper.selectSalesTrxList(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesHistByProd(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesHistByProd(p); }
	@Override public String selectSalesTrxNextNo(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception { return mapper.selectSalesTrxNextNo(dto); }
	@Override public egovframework.konet.user.model.SalesTrxDtlDTO selectCustLastPrice(egovframework.konet.user.model.SalesTrxDtlDTO dto) throws Exception { return mapper.selectCustLastPrice(dto); }
	@Override public java.util.List<egovframework.konet.user.model.SalesTrxDtlDTO> selectSalesPriceHist(egovframework.konet.user.model.SalesTrxDtlDTO dto) throws Exception { return mapper.selectSalesPriceHist(dto); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesLedger(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesLedger(p); }   // 거래처 매출장·마감장(2026-10-07)
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesReturnList(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesReturnList(p); }   // 반품내역(2026-11-18)
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesReturnBase(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesReturnBase(p); }   // 반품율의 분모(2026-11-18)
	@Override public java.util.List<java.util.Map<String,Object>> selectPurchReturnList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPurchReturnList(p); }   // 매입 반품내역(2026-11-18)
	@Override public java.util.List<java.util.Map<String,Object>> selectPurchReturnBase(java.util.Map<String,Object> p) throws Exception { return mapper.selectPurchReturnBase(p); }   // 매입 반품율의 분모(2026-11-18)
	/* ★매출내역 검색 속도 (2026-12-31) — 검색어를 넣어도 두 달치 출고내역 9,490줄을 다 보내 화면이 걸렀다(「대상」 14줄을 보려고 수 MB).
	   조회는 종전 그대로 하고(SQL 에 조건을 넣으면 계획이 바뀌어 1.5초 → 3~8초), 보내기 전에 여기서 거른다.
	   규칙 = 화면 logi-oh.js ohQuery 와 같다 : 품목코드·품목명·주코드·사업장코드·사업장명 부분일치(대소문자 무시)
	          + 친 코드와 똑같은 품목코드 줄(출고·정산서)의 주코드. 화면도 같은 규칙으로 한 번 더 거르므로 결과는 종전과 같다. */
	@Override public java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutMstFind(egovframework.konet.user.model.ShipoutDTO dto, String compCd) throws Exception {
		java.util.List<egovframework.konet.user.model.ShipoutDTO> all = mapper.selectShipoutMst(dto);
		String q = dto.getOhFind() == null ? "" : dto.getOhFind().trim();
		if (q.isEmpty() || all == null || all.isEmpty()) return all;
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd); p.put("itemCd", q);
		return ohFindFilter(all, q, mapper.selectSalesProdOfItem(p));
	}
	public static java.util.List<egovframework.konet.user.model.ShipoutDTO> ohFindFilter(java.util.List<egovframework.konet.user.model.ShipoutDTO> all, String find, java.util.Collection<String> salesProd) {
		String q = find.toLowerCase();
		java.util.Set<String> main = new java.util.HashSet<String>();
		if (salesProd != null) for (String s : salesProd) if (s != null && !s.isEmpty()) main.add(s);
		for (egovframework.konet.user.model.ShipoutDTO r : all)
			if (r.getItemCd() != null && r.getItemCd().toLowerCase().equals(q) && r.getProdCd() != null && !r.getProdCd().isEmpty()) main.add(r.getProdCd());
		java.util.List<egovframework.konet.user.model.ShipoutDTO> out = new java.util.ArrayList<egovframework.konet.user.model.ShipoutDTO>();
		for (egovframework.konet.user.model.ShipoutDTO r : all)
			if (ohHas(r.getItemCd(), q) || ohHas(r.getItemNm(), q) || ohHas(r.getProdCd(), q) || ohHas(r.getBizCd(), q) || ohHas(r.getBizNm(), q)
					|| (r.getProdCd() != null && main.contains(r.getProdCd()))) out.add(r);
		return out;
	}
	private static boolean ohHas(String v, String q) { return v != null && v.toLowerCase().indexOf(q) >= 0; }
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesImpBoard(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesImpBoard(p); }   // 발주현황표 대비 정산서 한눈 표 (2027-01-02)
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesImpHist(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesImpHist(p); }   // 정산실적 가져온 이력 (2027-01-02)
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesFindRange(java.util.Map<String,Object> p) throws Exception { return mapper.selectSalesFindRange(p); }   // 매출내역 — 검색어가 있는 날짜 범위 (2026-12-31)
	@Override public java.util.List<java.util.Map<String,Object>> selectSalesTrxHist(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception { return mapper.selectSalesTrxHist(dto); }

	/* ===== 납품분 / 납품분 제외 — 2026-07-31 ===== */
	@Override public java.util.List<egovframework.konet.user.model.SalesDlvDTO> selectSalesDlvList(egovframework.konet.user.model.SalesDlvDTO dto) throws Exception { return mapper.selectSalesDlvList(dto); }
	@Override public java.util.List<egovframework.konet.user.model.SalesDlvDTO> selectPurchDlvList(egovframework.konet.user.model.SalesDlvDTO dto) throws Exception { return mapper.selectPurchDlvList(dto); }
	@Override public java.util.List<egovframework.konet.user.model.SalesDlvDTO> selectSalesDlvExclList(egovframework.konet.user.model.SalesDlvDTO dto) throws Exception { return mapper.selectSalesDlvExclList(dto); }
	/** 제외 켜기/끄기 — (거래처+상품) 한 줄을 뒤집는다. 없으면 새로 만든다(켤 때만).
	 *  UNIQUE(COMP_CD,CUST_CD,PROD_CD) 라 같은 품목을 두 번 빼도 줄이 늘지 않는다. */
	@Override public int saveSalesDlvExcl(egovframework.konet.user.model.SalesDlvDTO dto, java.util.List<String> prodCds) throws Exception {
		if (prodCds == null || prodCds.isEmpty()) return 0;
		boolean on = !"N".equals(dto.getActionYn());
		dto.setActionYn(on ? "Y" : "N");
		int cnt = 0;
		for (String cd : prodCds) {
			if (cd == null || cd.trim().isEmpty()) continue;
			dto.setProdCd(cd.trim());
			int n = mapper.updateSalesDlvExcl(dto);
			if (n == 0 && on) n = mapper.insertSalesDlvExcl(dto);   // 해제는 없는 줄을 만들 필요가 없다
			cnt += n;
		}
		return cnt;
	}

	@Override public egovframework.konet.user.model.SalesTrxDTO selectSalesTrxOne(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception {
		java.util.List<egovframework.konet.user.model.SalesTrxDTO> l = mapper.selectSalesTrxList(dto);
		egovframework.konet.user.model.SalesTrxDTO head = null;
		for (egovframework.konet.user.model.SalesTrxDTO r : l) {
			if (r.getSaleSeq()!=null && r.getSaleSeq().equals(dto.getSaleSeq())) { head = r; break; }
		}
		if (head == null) return null;
		head.setItems(mapper.selectSalesTrxDtl(dto));
		return head;
	}

	/* 거래명세서 공유 (2026-09-09) — 카톡·이메일로 보낼 공개 주소의 토큰.
	   ★토큰은 <처음 보낼 때> 발급한다(저장할 때가 아니다) — 예전에 쌓인 전표도 그대로 보낼 수 있어야 한다.
	   ★UPDATE 가 `ISNULL(SHARE_TOKEN, 새토큰)` 이라 이미 발급된 전표는 <옛 토큰이 그대로>다.
	     그래서 새로 만든 후보 토큰을 그냥 돌려주면 안 되고, 쓴 뒤 다시 읽어 확인한다. */
	@Override public String shareSalesTrx(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception {
		dto.setShareToken(java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 24));
		if (mapper.updateSalesTrxShare(dto) == 0) return null;          // 없는 전표거나 다른 회사
		/* ★다시 읽기 전에 후보 토큰을 <반드시 비운다> — 안 비우면 selectSalesTrxList 의 shareToken 필터가
		     그 후보 토큰으로 걸린다. 이미 한 번 보낸 전표는 옛 토큰이 그대로 남아 있으므로 <한 건도 안 잡혀>
		     「전표를 찾을 수 없습니다」가 뜬다 = 두 번째 보내기가 늘 실패한다. 찾는 열쇠는 saleSeq 다. */
		dto.setShareToken(null);
		java.util.List<egovframework.konet.user.model.SalesTrxDTO> l = mapper.selectSalesTrxList(dto);
		for (egovframework.konet.user.model.SalesTrxDTO r : l) {
			if (r.getSaleSeq()!=null && r.getSaleSeq().equals(dto.getSaleSeq())) return r.getShareToken();
		}
		return null;
	}
	/* 공개 링크 — 토큰 하나로 찾는다. 로그인이 없어 compCd 가 빈 값이므로 <토큰이 곧 열쇠>다.
	   ★토큰이 비면 절대 조회하지 않는다 — 빈 토큰은 SQL 의 fail-open 을 타 전표가 통째로 나온다. */
	@Override public egovframework.konet.user.model.SalesTrxDTO selectSalesTrxByToken(String token) throws Exception {
		if (token == null || token.trim().isEmpty()) return null;
		egovframework.konet.user.model.SalesTrxDTO q = new egovframework.konet.user.model.SalesTrxDTO();
		q.setShareToken(token.trim());
		java.util.List<egovframework.konet.user.model.SalesTrxDTO> l = mapper.selectSalesTrxList(q);
		if (l == null || l.isEmpty()) return null;
		egovframework.konet.user.model.SalesTrxDTO head = l.get(0);
		egovframework.konet.user.model.SalesTrxDTO d = new egovframework.konet.user.model.SalesTrxDTO();
		d.setSaleSeq(head.getSaleSeq()); d.setCompCd(head.getCompCd());
		head.setItems(mapper.selectSalesTrxDtl(d));
		return head;
	}

	/* 출고차감 (2026-10-02) — 다듬은 차감 수량(0 이상 합계수량 이하) · 재고로 실제 나가는(반품이면 돌아오는) 수량 */
	private static double stockCutOf(egovframework.konet.user.model.SalesTrxDtlDTO d) {
		double q = Math.abs(d.getQty()==null ? 0d : d.getQty());
		double c = Math.abs(d.getStockCutQty()==null ? 0d : d.getStockCutQty());
		return c > q ? q : c;
	}
	private static double stockOutQty(egovframework.konet.user.model.SalesTrxDtlDTO d) {
		return Math.abs(d.getQty()==null ? 0d : d.getQty()) - stockCutOf(d);
	}
	@Override public int saveSalesTrx(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception {
		boolean isNew = (dto.getSaleSeq() == null || dto.getSaleSeq() <= 0);
		if (isNew) {
			if (dto.getSaleNo()==null || dto.getSaleNo().trim().isEmpty()) dto.setSaleNo(mapper.selectSalesTrxNextNo(dto));
			mapper.insertSalesTrxMst(dto);          // useGeneratedKeys → dto.saleSeq 채워짐
		} else {
			/* ★바꾼 판매일자에 같은 번호가 있으면 지우기 전에 멈춘다 (2026-11-16 판매전표 172 — 11-13/0001 을 0001 이 있는 날로 옮기다 실패해 품목만 사라졌다) */
			if (mapper.countSalesTrxNoDup(dto) > 0)
				throw new IllegalStateException(dto.getSaleDt() + " 에 이미 같은 번호(" + dto.getSaleNo() + ")의 판매전표가 있어 판매일자를 바꿀 수 없습니다. 그 날짜로 옮기려면 [복사저장]으로 새 전표를 만들고 이 전표를 삭제하세요.");
			// 이 전표가 만든 파생 원장·명세를 먼저 걷어낸다(전표번호는 그대로 유지)
			mapper.deleteSalesTrxLedger(dto);
			mapper.deleteSalesTrxDtlAll(dto);
			mapper.updateSalesTrxMst(dto);
		}
		java.util.List<egovframework.konet.user.model.SalesTrxDtlDTO> items = dto.getItems();
		if (items == null) return 0;
		String refNo = ym8(dto.getSaleDt()) + "-" + (dto.getSaleNo()==null?"":dto.getSaleNo());
		int rowNo = 0;
		for (egovframework.konet.user.model.SalesTrxDtlDTO d : items) {
			if (d.getProdCd()==null || d.getProdCd().trim().isEmpty()) continue;   // 빈 줄 건너뜀
			rowNo++;
			d.setSaleSeq(dto.getSaleSeq());
			d.setRowNo(rowNo);
			d.setRegUser(dto.getRegUser()); d.setRegIp(dto.getRegIp());
			if (d.getTrxGb()==null || d.getTrxGb().trim().isEmpty()) d.setTrxGb("판매");
			/* ★부호 정규화 (2026-09-05) — 매입등록과 같은 규칙 : 수량·금액은 양수, 반품은 TRX_GB 로만 (조회 SQL 이 CASE 반품 → − 를 붙인다) */
			boolean negQ = d.getQty()!=null && d.getQty() < 0;
			if (negQ && !isRtnS(d.getTrxGb())) d.setTrxGb("반품");
			if (negQ || isRtnS(d.getTrxGb())) {
				d.setBoxQty(absD(d.getBoxQty())); d.setEaQty(absD(d.getEaQty())); d.setQty(absD(d.getQty()));
				d.setAmt(absD(d.getAmt())); d.setSupplyAmt(absD(d.getSupplyAmt())); d.setVatAmt(absD(d.getVatAmt())); d.setTotAmt(absD(d.getTotAmt()));
			}
			/* ★「불량반품」(2026-09-11 회사 설정 「불량 반품 사용」) — 금액은 반품처럼 빠지지만(조회 SQL 이 반품과 같이 − 를 붙인다)
			     <재고로는 돌아가지 않는다>(팔 수 없는 물건). 그래서 재고원장을 만들지 않는다. */
			/* ★출고차감 (2026-10-02 사용자 「수량은 입력하지만 재고에서는 덜 나가는 것으로 — (정상 출고수량 − 출고차감) · 외부 나가는 것은 모두 정상 출고수량 ·
			     매출금액은 유지」) — 줄의 수량·금액은 그대로 두고 <재고 원장 수량만> 줄인다. 차감은 0 이상 합계수량 이하으로 다듬어 저장한다(음수·초과 방지). */
			double cutQ = stockCutOf(d);
			d.setStockCutQty(cutQ > 0 ? Double.valueOf(cutQ) : null);
			if ("불량반품".equals(d.getTrxGb())) { mapper.insertSalesTrxDtl(d); continue; }

			// 파생 재고원장 — 판매는 출고 'O', 판매반품(고객이 되돌려줌)은 'R'.
			// ★ 부호 주의 : 집계(recalcStockMst·재고현황)가
			//     IO_GB IN ('I','R') → +QTY,  IO_GB='O' → -QTY
			//   로 뒤집으므로 QTY 는 둘 다 양수로 넣는다. 여기서 음수를 넣으면
			//   판매했는데 재고가 늘어난다. (매입의 '반품'은 우리가 되돌려보내는 것이라
			//    'R'에 음수를 넣는데, 판매반품은 방향이 반대라 양수다.)
			// 원장 QTY 는 int 라 반올림한다(매입과 같다).
			egovframework.konet.user.model.StockLedgerDTO led = new egovframework.konet.user.model.StockLedgerDTO();
			led.setProdSeq(d.getProdSeq()); led.setProdCd(d.getProdCd());
			led.setTrxDt(dto.getSaleDt());
			boolean isReturn = "반품".equals(d.getTrxGb());
			led.setIoGb(isReturn ? "R" : "O");
			/* 원장 수량 = 합계수량 − 출고차감 (2026-10-02). 전부 차감이라 0 이면 원장 줄을 만들지 않는다(수불에 0 수량 줄이 안 생기게) —
			   그래도 현재고는 다시 센다(수정 저장이면 위에서 옛 원장 줄을 걷어냈으므로). 차감이 있으면 원장 비고에 적어 수불에서 까닭이 보이게 한다. */
			int outQ = (int) Math.round(stockOutQty(d));
			led.setQty(outQ);
			led.setUnitPrice(d.getUnitPrice());
			led.setAmt(d.getAmt());
			led.setVendorCd(dto.getCustCd());
			led.setWhCd(dto.getWhCd());            // 전표 창고(비면 기본창고) — 2026-09-16 P3
			led.setRefGb("SALE"); led.setRefNo(refNo);
			String lrm = d.getRemark() == null ? "" : d.getRemark().trim();
			if (cutQ > 0) lrm = (lrm.isEmpty() ? "" : lrm + " · ") + "출고차감 " + fmtN(cutQ) + " (전표 수량 " + fmtN(Math.abs(d.getQty()==null ? 0d : d.getQty())) + ")";
			led.setRemark(lrm.isEmpty() ? d.getRemark() : lrm);
			led.setRegUser(dto.getRegUser()); led.setRegIp(dto.getRegIp());
			if (outQ > 0) mapper.insertStockLedger(led);
			mapper.recalcStockMst(led);

			mapper.insertSalesTrxDtl(d);

			// ② 판매단가 이력 — 매입등록이 매입단가 이력을 쌓는 것과 대칭(2026-07-25 추가).
			//    상품관리의 판매가 탭을 조회 전용으로 바꾸면서, 이력을 만드는 책임이 전표로 넘어왔다.
			//    ★ vendorCd 를 함께 넣는다 = '그 거래처 전용가'로 쌓인다.
			//      insertSaleprice 는 거래처가 비었을 때만 마스터 SALE_PRICE 를 덮으므로,
			//      한 거래처에 싸게 판 값이 전 품목 기본 판매가를 덮어쓰는 사고가 나지 않는다.
			if (d.getUnitPrice()!=null && d.getUnitPrice() > 0 && !isRtnS(d.getTrxGb())) {
				egovframework.konet.user.model.ProdSalepriceDTO sp = new egovframework.konet.user.model.ProdSalepriceDTO();
				sp.setProdSeq(d.getProdSeq()); sp.setProdCd(d.getProdCd());
				sp.setVendorCd(dto.getCustCd()); sp.setVendorNm(dto.getCustNm());
				sp.setApplyDt(dto.getSaleDt()); sp.setSalePrice(d.getUnitPrice());
				sp.setRemark("판매등록 " + refNo);
				sp.setRegUser(dto.getRegUser()); sp.setRegIp(dto.getRegIp());
				try { insertSaleprice(sp); }
				catch (Exception ignore) { LOGGER.warn("판매단가 이력 적재 건너뜀 : " + d.getProdCd() + " / " + ignore.getMessage()); }
			}
		}
		/* 출고 일마감(2026-12-14) — 판매일자가 아직 마감 안 된 날(시작일부터)이면 방금 넣은 원장 줄을 마감 대기(P)로 내린다 → 마감할 때 재고에서 빠진다 */
		dayClosePendSale(dto.getCompCd(), dto.getRegUser(), dto.getRegIp());
		return rowNo;
	}

	@Override public int deleteSalesTrx(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception {
		mapper.deleteSalesTrxLedger(dto);
		mapper.deleteSalesTrxDtlAll(dto);
		return mapper.deleteSalesTrxMst(dto);
	}

	/* ══════════════════════════════════════════════════════════════════════════
	 *  재고 일괄조정 (2026-08-19)
	 *
	 *  기존화면(거래처 시스템)의 [리스트조회] + [수정저장] 을 우리 구조로 옮긴 것.
	 *  ★재고의 주인은 수불원장 하나다. 수정값으로 덮어쓰지 않고 **차이만큼 조정행(A)** 을 더한다.
	 *    덮어쓰면 과거 이력이 사라지고, 같은 날 두 번 저장하면 값이 겹쳐 어긋난다.
	 *  ★BOX/EA 는 화면 표기다. 원장에는 EA 로 환산해 담는다(EA = BOX × 입수수량 + EA).
	 *  ★매입등록으로 맞추지 않는 이유 : 단가 0 입고가 이동평균 분모에 들어가
	 *    재고금액이 실제보다 낮아진다. 조정행은 단가를 안 넣어 그 문제가 없다.
	 * ════════════════════════════════════════════════════════════════════════ */

	@Override
	public java.util.List<egovframework.konet.user.model.StockMstDTO>
	    selectStockAdjList(egovframework.konet.user.model.StockMstDTO dto) throws Exception {
		return mapper.selectStockAdjList(dto);
	}

	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public int saveStockAdjBatch(egovframework.konet.user.model.StockAdjHisDTO head,
	                             java.util.List<egovframework.konet.user.model.StockAdjHisDTO> rows) throws Exception {

		if (rows == null || rows.isEmpty()) return 0;

		String baseDt = head.getBaseDt() == null ? "" : head.getBaseDt().replace("-", "");
		guardClosed(baseDt);                       // 마감 확정월 잠금 — 다른 조정과 같은 규칙

		// 저장 묶음 번호 : 되돌리기가 이 번호를 따라간다
		String batchNo = "ADJ" + new java.text.SimpleDateFormat("yyyyMMddHHmmss")
		                              .format(new java.util.Date());
		int n = 0;

		for (egovframework.konet.user.model.StockAdjHisDTO r : rows) {
			if (r == null || r.getProdSeq() == null) continue;

			int pack = (r.getPackQty() == null || r.getPackQty() < 1) ? 1 : r.getPackQty();
			int bef  = r.getBefQty() == null ? 0 : r.getBefQty();
			int aft  = (r.getAftBox() == null ? 0 : r.getAftBox()) * pack
			         + (r.getAftEa()  == null ? 0 : r.getAftEa());
			int diff = aft - bef;

			// 안 고친 줄은 건너뛴다 — 0짜리 조정행을 쌓지 않는다
			if (diff == 0) continue;

			/* ① 원장 조정행. 단가는 넣지 않는다(이동평균 보호).
			      IO_GB : 늘리면 'A'(+), 줄이면 'A'(−) 로 음수 수량을 담는다.
			      현재고 집계가 A 를 그대로 더하므로 음수면 차감된다. */
			egovframework.konet.user.model.StockLedgerDTO led =
			        new egovframework.konet.user.model.StockLedgerDTO();
			led.setCompCd(head.getCompCd());
			led.setProdSeq(r.getProdSeq());
			led.setProdCd(r.getProdCd());
			led.setTrxDt(baseDt);
			led.setIoGb("A");
			led.setQty(diff);
			led.setWhCd(head.getWhCd());           // 조정 창고(비면 기본창고) — 2026-09-16 P3
			led.setRefGb("");                      // 수기조정 표식 — 삭제 가능 대상
			led.setRemark(head.getRemark() == null || head.getRemark().trim().isEmpty()
			              ? "재고 일괄조정" : head.getRemark());
			led.setRegUser(head.getRegUser());
			led.setRegIp(head.getRegIp());
			mapper.insertStockLedger(led);         // useGeneratedKeys 로 ledgerSeq 채워짐

			// ② 이력 — 원장에 안 남는 '전 → 후' 를 여기에 남긴다
			r.setBatchNo(batchNo);
			r.setCompCd(head.getCompCd());
			r.setBaseDt(baseDt);
			r.setAftQty(aft);
			r.setDiffQty(diff);
			r.setPackQty(pack);
			r.setLedgerSeq(led.getLedgerSeq());
			r.setRemark(led.getRemark());
			r.setRegUser(head.getRegUser());
			r.setRegIp(head.getRegIp());
			mapper.insertStockAdjHis(r);
			/* ★수정재고 고정 (2026-11-25 사용자 「최근 수정했으면 그게 재고이고 그 뒤로 입고 + 출고 −」) — 이 조정을 기준점으로 굳힌다.
			   고정값 = 지금 원장 합 − 조정한 날짜부터의 다른 줄 합. 그 뒤로는 현재고 재집계(매퍼 조각 adjAnchorKeep)가
			   «조정한 날짜보다 앞 날짜의 기록이 바뀌어도» 현재고가 안 움직이게 이 조정 줄의 증감을 고친다. */
			mapper.updateStockAdjFrz(r);

			n++;
		}

		// ③ 현재고 재집계 — 한 번만 돈다(품목마다 돌리면 느리다)
		if (n > 0) recalcStockMstAll(head.getRegUser(), head.getRegIp());

		head.setBatchNo(batchNo);
		return n;
	}

	/* ══ 서브코드 재고 정리 (2026-09-13 「주코드에 매칭된 서브코드 제품 모두 재고 0으로 조정」) ══════════════
	   화면 prod/subStockFix.jsp — ①재고가 남은 서브코드 ②서브코드로 잡힌 매입 줄 ③남은 재고 0 으로 조정.
	   ★매입 전표는 여기서 고치지 않는다 — 화면이 매입등록으로 보내 그 전표에서 주코드로 바꾸게 한다(사용자 결정 「중복업무라서」).
	   ★조정은 saveStockAdjBatch 를 그대로 쓴다 — 조정행(A)·이력(TBL_STOCK_ADJ_HIS)·묶음번호가 재고 일괄조정과 같아
	     그 화면 [조정 이력]에서 보이고 묶음째 되돌릴 수 있다. (서브코드 조정을 막는 관문은 컨트롤러 stockAdjSave 에만 있다 — 여기는 그 예외 길)
	   ★조정 전 수량은 화면 값을 믿지 않고 여기서 원장으로 다시 센다. */
	@Override
	public java.util.Map<String,Object> selectSubStock(java.util.Map<String,Object> p) throws Exception {
		java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
		r.put("subs",  mapper.selectSubStockList(p));
		r.put("purch", mapper.selectSubPurchList(p));
		return r;
	}

	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public java.util.Map<String,Object> saveSubStockZero(java.util.List<String> subCds, boolean merge,
	                                                    String compCd, String user, String ip) throws Exception {
		java.util.List<egovframework.konet.user.model.StockAdjHisDTO> rows =
		        new java.util.ArrayList<egovframework.konet.user.model.StockAdjHisDTO>();
		/* 주코드마다 더할 수량 — 서브코드 여럿이 한 주코드에 걸릴 수 있다. {주코드 PROD_SEQ, 주코드 현재고, 더할 수량} */
		java.util.LinkedHashMap<String, long[]> mainAdd = new java.util.LinkedHashMap<String, long[]>();
		int subs = 0;
		for (String raw : subCds) {
			String cd = raw == null ? "" : raw.trim();
			if (cd.isEmpty()) continue;
			java.util.Map<String,Object> q = new java.util.HashMap<String,Object>();
			q.put("compCd", compCd); q.put("subCd", cd);
			java.util.List<java.util.Map<String,Object>> l = mapper.selectSubStockList(q);
			if (l == null || l.isEmpty()) continue;                    // 그새 0 이 됐다 — 건너뜀
			java.util.Map<String,Object> s = l.get(0);
			if (subNum(s.get("mainCnt")) > 1)
				throw new Exception("서브코드 " + cd + " 가 주코드 여러 개에 매칭돼 있어 합칠 곳을 정할 수 없습니다 — 상품코드등록에서 먼저 정리하세요.");
			if (subNum(s.get("alsoMain")) > 0)
				throw new Exception("코드 " + cd + " 는 다른 매칭코드의 주코드이기도 합니다 — 서브코드가 아닐 수 있어 조정하지 않습니다(상품코드등록에서 확인).");
			long subSeq = subNum(s.get("subSeq"));
			if (subSeq <= 0) throw new Exception("서브코드 " + cd + " 가 상품마스터에 없습니다.");
			int cur = (int) subNum(s.get("subCur"));
			if (cur == 0) continue;
			rows.add(subAdjRow(subSeq, cd, cur, 0));
			subs++;
			if (merge) {
				String mc = String.valueOf(s.get("mainCd"));
				long[] a = mainAdd.get(mc);
				if (a == null) { a = new long[]{ subNum(s.get("mainSeq")), subNum(s.get("mainCur")), 0L }; mainAdd.put(mc, a); }
				a[2] += cur;
			}
		}
		for (java.util.Map.Entry<String, long[]> e : mainAdd.entrySet()) {
			long[] a = e.getValue();
			if (a[0] <= 0) throw new Exception("주코드 " + e.getKey() + " 가 상품마스터에 없습니다.");
			rows.add(subAdjRow(a[0], e.getKey(), (int) a[1], (int) (a[1] + a[2])));
		}
		egovframework.konet.user.model.StockAdjHisDTO head = new egovframework.konet.user.model.StockAdjHisDTO();
		head.setCompCd(compCd);
		head.setBaseDt(new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date()));
		head.setRemark(merge ? "서브코드 정리 — 주코드로 합침" : "서브코드 정리 — 0으로");
		head.setRegUser(user); head.setRegIp(ip);
		int n = rows.isEmpty() ? 0 : saveStockAdjBatch(head, rows);
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("cnt", n); res.put("subs", subs); res.put("mains", mainAdd.size()); res.put("batchNo", head.getBatchNo());
		return res;
	}
	/** 조회 결과(HashMap)의 숫자 — SQL Server 는 칸에 따라 Integer·Long·BigDecimal 로 준다 */
	private static long subNum(Object o) {
		if (o == null) return 0L;
		if (o instanceof Number) return Math.round(((Number) o).doubleValue());
		try { return Math.round(Double.parseDouble(String.valueOf(o))); } catch (Exception e) { return 0L; }
	}
	/** 조정 한 줄 — EA 로만(입수 1) : 조정 전 bef → 조정 후 aft */
	private static egovframework.konet.user.model.StockAdjHisDTO subAdjRow(long seq, String cd, int bef, int aft) {
		egovframework.konet.user.model.StockAdjHisDTO r = new egovframework.konet.user.model.StockAdjHisDTO();
		r.setProdSeq(Long.valueOf(seq)); r.setProdCd(cd); r.setPackQty(Integer.valueOf(1));
		r.setBefQty(Integer.valueOf(bef)); r.setBefBox(Integer.valueOf(bef)); r.setBefEa(Integer.valueOf(0));
		r.setAftBox(Integer.valueOf(aft)); r.setAftEa(Integer.valueOf(0));
		return r;
	}

	@Override
	public java.util.List<egovframework.konet.user.model.StockAdjHisDTO>
	    selectStockAdjHisList(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception {
		return mapper.selectStockAdjHisList(dto);
	}

	/** 묶음 되돌리기 — 원장행을 먼저 내리고(짝을 아직 아는 동안) 이력을 내린다. 순서를 바꾸면 짝을 잃는다. */
	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public int cancelStockAdjBatch(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception {
		mapper.cancelStockAdjBatchLedger(dto);
		int n = mapper.cancelStockAdjBatch(dto);
		if (n > 0) recalcStockMstAll(dto.getRegUser(), dto.getRegIp());
		return n;
	}

	/** 한 줄만 취소 (2026-11-19 사용자 「코드로 찾고 재고조정값 취소기능도」) — 묶음 되돌리기와 같은 차례(원장 먼저 → 이력)로, 이력 한 줄(adjSeq)에만. */
	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public int cancelStockAdjOne(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception {
		mapper.cancelStockAdjOneLedger(dto);
		int n = mapper.cancelStockAdjOne(dto);
		if (n > 0) recalcStockMstAll(dto.getRegUser(), dto.getRegIp());
		return n;
	}

	/**
	 * 입수수량 일괄 저장 (2026-08-19).
	 *
	 * BOX/EA 는 이 값으로 나뉜다. 비어 있으면 BOX 칸에 전체 수량이 그대로 나온다.
	 * 재고를 맞추다 알게 되는 값이라 같은 화면에서 바로 채울 수 있게 열었다.
	 * ★재고(원장)는 건드리지 않는다 — 환산 기준만 바뀐다.
	 *   이미 남은 조정 이력의 PACK_QTY 는 그때 값이 박혀 있어 과거 기록은 안 흔들린다.
	 */
	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public int saveProdPackQty(java.util.List<egovframework.konet.user.model.StockMstDTO> rows) throws Exception {
		if (rows == null || rows.isEmpty()) return 0;
		int n = 0;
		for (egovframework.konet.user.model.StockMstDTO r : rows) {
			if (r == null || r.getProdSeq() == null) continue;
			n += mapper.updateProdPackQty(r);
		}
		return n;
	}

	/**
	 * 정산서 → 재고원장 재동기화 (2026-08-19).
	 *
	 * 발주현황표 연동과 같은 방식이다 — 그 날짜의 파생행을 지우고 다시 만든다.
	 * 그래서 같은 날짜를 몇 번 올려도 재고가 겹치지 않는다.
	 *
	 * ★이중 차감 방지는 두 겹 — ①여기서 같은 날 SHIPOUT 파생행을 걷고
	 *   ②insertShipoutLedger 는 정산서 있는 날을 안 만든다(NOT EXISTS).
	 * ★마감 확정월은 **조용히 건너난다**(throw 아님) — syncShipoutLedgerDate 와 같은 규칙.
	 *   던져 버리면 재집계(rebuild) 루프가 그 날짜에서 통째로 죽는다.
	 * ★[수정 2026-08-19] 날짜 단위 동기화는 품목이 여럿이라 **recalcStockMst(품목 1건용)를 쓰면 안 된다** —
	 *   prodSeq 가 비어 MERGE 가 PROD_SEQ NULL 행을 INSERT 하려다 NOT NULL 위반으로 터졌다
	 *   (재집계가 한 번도 성공 못한 원인). 집계는 set 기반 recalcStockMstAll 로 한다(실측 20ms).
	 */
	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public int syncSalesLedger(String dlvDt, String compCd, String regUser, String regIp) throws Exception {
		int n = syncSalesLedgerCore(dlvDt, compCd, regUser, regIp);
		/* 재집계 루프는 core 를 직접 부르고 끝에 한 번만 집계한다 — 여기는 단건(업로드 후) 경로 */
		egovframework.konet.user.model.StockLedgerDTO d = new egovframework.konet.user.model.StockLedgerDTO();
		d.setCompCd(compCd); d.setRegUser(regUser); d.setRegIp(regIp);
		mapper.recalcStockMstAll(d);
		mapper.zeroOrphanStockMst(d);   // 재업로드로 원장에서 빠진 품목의 캐시도 0 으로
		return n;
	}
	/** 날짜 하나의 삭제+재생성만 — 현재고 집계는 부르는 쪽 몸이다(재집계 루프가 쓴다). */
	private int syncSalesLedgerCore(String dlvDt, String compCd, String regUser, String regIp) throws Exception {
		if (dlvDt == null || dlvDt.trim().isEmpty()) return 0;
		dayCloseEnsure();                          // 출고 일마감 표(2026-12-14) — insertSalesLedger · insertShipoutLedger 가 본다
		String dt = dlvDt.replace("-", "");

		/* 마감 확정월 → 원장 불변이므로 skip (syncShipoutLedgerDate 와 같은 규칙 — throw 하면 재집계 전체가 죽는다) */
		String cym = ym6FromTrx(dt);
		if (cym != null && mapper.isClosedYm(cym, null) > 0) return 0;

		egovframework.konet.user.model.StockLedgerDTO led =
		        new egovframework.konet.user.model.StockLedgerDTO();
		led.setTrxDt(dt);
		led.setCompCd(compCd);
		led.setRegUser(regUser);
		led.setRegIp(regIp);

		/* ★같은 날짜의 발주현황표 파생행을 먼저 걷어낸다 — 그 날은 정산서가 출고의 주인이다. */
		egovframework.konet.user.model.StockLedgerDTO sh =
		        new egovframework.konet.user.model.StockLedgerDTO();
		sh.setTrxDt(dt); sh.setCompCd(compCd);
		mapper.deleteShipoutLedger(sh);

		mapper.deleteSalesLedger(led);
		int n = mapper.insertSalesLedger(led);

		/* ★토더 발주 줄 되살리기 (2026-10-27 사용자 「토더 결함도 고쳐줘」) — 위 deleteShipoutLedger 가 이 날의 SHIPOUT 원장을 통째로 지워
		     토더(PROD_KIND TD) 줄까지 사라졌다. 토더는 「정산서가 있는 날에도 늘 재고에서 뺀다」(2026-09-21)인데 정산서를 올리거나
		     [출고반영 재집계]를 누르면 그 날 토더 출고가 재고로 되돌아왔다(2026-10-27 재집계에서 09-28 토더 12개 실측).
		   ⇒ 정산서 줄을 넣은 뒤 insertShipoutLedger 를 이 날짜로 한 번 더 부른다. 그 SQL 은 정산서가 있는 날엔 TD 줄만 고르고
		     (NOT EXISTS 정산서 · TD 예외) — 토더와 대상(2026-10-27 되돌림 : 대상 발주 등록이 다시 매출·재고 주인, 대상 판매전표는 사용자가 취소)이 다시 들어간다.
		   ⚠2026-10-26 에 같은 4줄을 넣었다 되돌린 것은 그때 대상 판매전표와 대상 발주가 둘 다 있어 «두 번 차감»됐기 때문 — 이제 판매전표가 없으니 안전하다. */
		if (SHIPOUT_LEDGER_ON) {
			egovframework.konet.user.model.StockLedgerDTO td = new egovframework.konet.user.model.StockLedgerDTO();
			td.setTrxDt(dt); td.setCompCd(compCd); td.setRegUser(regUser); td.setRegIp(regIp);
			mapper.insertShipoutLedger(td);
		}

		/* ★[2026-09-03] 납품일자 D 의 발주행이 <다른 출고일자> 밑에 합산돼 있으면 그 날짜들도 다시 만든다.
		     김해는 매일 하루 먼저 나가(출고 D-1 · 납품 D) SHIPOUT 원장이 D-1 에 붙어 있다.
		     위 deleteShipoutLedger(D) 는 D 만 지우므로 D-1 의 김해 몫이 남아 정산서와 <두 번> 빠졌다.
		     다시 만들면 insertShipoutLedger 의 NOT EXISTS(납품일자 기준)가 D 몫을 알아서 뺀다.
		   ★스위치가 꺼져 있으면 syncShipoutLedgerDate 가 0 을 돌려주므로 여기서 따로 가릴 것 없다. */
		java.util.List<String> sds = mapper.selectShipoutDtsByDlvDt(sh);
		if (sds != null) for (String sd : sds) {
			if (sd != null && !sd.equals(dt)) syncShipoutLedgerDate(sd, regUser, regIp);
		}
		return n;
	}
	/* ══════════ 발주서 관리 (2026-09-03) ══════════ */
	@Override public java.util.List<java.util.Map<String,Object>> selectPoList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoRecentByProd(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoRecentByProd(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoHistByProd(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoHistByProd(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoRemainByProd(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoRemainByProd(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoRemainLines(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoRemainLines(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoRemainByProdWh(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoRemainByProdWh(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSafeStockShort(java.util.Map<String,Object> p) throws Exception { return mapper.selectSafeStockShort(p); }
	/* ── 진행 현황 (2026-10-06) ────────────────────────────────────────────────
	   ①발주 : 발주목록 등록 → 발주서 등록 → 매입전환   ②견적 : 작성 → 제출 → 채택 → 판매등록
	   ★두 집계를 «한 번에» 돌려준다 — 화면이 두 번 물으면 그 사이에 자료가 바뀌어 숫자가 어긋날 수 있다.
	   ★어느 한쪽이 없어도(표가 아직 없거나 조회가 실패해도) 나머지는 보여 준다 — 화면이 통째로 빈 채 멎지 않게. */
	@Override public java.util.Map<String,Object> selectPipeline(java.util.Map<String,Object> p) throws Exception {
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		try { res.put("po", mapper.selectPipelinePo(p)); }
		catch (Exception e) { res.put("poErr", String.valueOf(e.getMessage())); }      // TBL_PO_REQ 가 아직 없는 회사
		try { res.put("quote", mapper.selectPipelineQuote(p)); }
		catch (Exception e) { res.put("quoteErr", String.valueOf(e.getMessage())); }   // 견적 상태 칸이 아직 없는 DB
		return res;
	}
	/* 단계별 목록 — stage 가 발주 쪽(REQ·PO·PURCH)이면 발주 조회로, 그 밖은 견적 조회로 */
	@Override public java.util.List<java.util.Map<String,Object>> selectPipelineList(java.util.Map<String,Object> p) throws Exception {
		String st = p.get("stage") == null ? "" : String.valueOf(p.get("stage"));
		if ("REQ".equals(st) || "PO".equals(st) || "PURCH".equals(st)) return mapper.selectPipelinePoList(p);
		return mapper.selectPipelineQuoteList(p);
	}
	/* ── 업무 진행 상황 (2026-10-14 사용자 「이 화면에 경영자가 보아야 할 내용 위주로 추가」 → 「업무 진행 상황 위주로」) ──
	   진행 현황 맨 위 「📌 업무 진행 상황」. 밀린 일·확인할 일만 센다(매출·이익 실적은 다른 화면 몫).
	   ★세는 식은 그 일을 하는 화면과 같다(매퍼 selectWork* 머리말).
	     · 납기수량 = 대시보드(납기현황표) KPI 「납기수량(BOX)」과 같은 셈 — 대시보드 조회 selectShipoutMst 를 그대로 부르고
	       줄 수량 = 정산서 있으면(settleYn=Y) 정산 배분 수량(소수 1자리), 아니면 라벨수량(없으면 수량), 0 이하 줄은 뺀다
	       (logistics_demo1.jsp d2MapRow·d2Aggregate). 품목 = 품목코드(없으면 품목명) · 출고장 = 물류센터명+입고장(+ 직송)
	     · 출고미상 = 매출마감 경고(selectClosingUnmatched)와 같은 대사키·판정의 개수 조회 selectWorkUnmatched (지난달 · 이번 달)
	     · 미수 경과 = 거래처별 채권·채무와 같은 selectCustBalance + 화면(custBalance.jsp cbFold·cbDueDays)과 같은 셈 :
	       받을금액 = Σ(매출 − 매출할인 − 수금) > 0 인 거래처, 경과 = 오늘 − 마지막 수금일(없으면 마지막 매출일),
	       기준 = 회사 설정 dueWarn(30) · dueBad(60, 경고보다 작으면 경고 일수)
	     · 월 마감 = 자료 첫 달(정산서)부터 지난달까지 중 마감 확정(STATUS='C') 안 된 달 — 최대 24개월
	   ★한 덩어리가 실패해도 나머지는 보여 준다(selectPipeline 과 같은 방식). DB 쓰기 없음. */
	/* 업무 진행 상황 ① 출고 — 이전 출고 · 당일 출고(내일 출고일자) 납기수량. (같은 날 사용자 「오늘 출고를 이전 출고로, 내일을 당일로」 —
	   대시보드가 내일 출고일자를 «당일»로 연다. 이전 출고 = 당일 전 «마지막으로 출고가 있는 날»(selectWorkPrevShipDt, 「당일 이전 중 출고일자 있는 것 기준으로」) — 주말·공휴일이면 오늘이 아니다) 셈은 위 머리말 「납기수량」 그대로 — 대시보드 조회 selectShipoutMst 를 두 날짜 «한 번»에 부른다(기간 조회, 날짜별로 나눔) */
	@Override public java.util.List<java.util.Map<String,Object>> selectPurchaseRtnSrc(java.util.Map<String,Object> p) throws Exception { return mapper.selectPurchaseRtnSrc(p); }   // 매입분 반품 원천(2026-10-16)
	@Override public java.util.Map<String,Object> selectPipelineWorkShip(String compCd) throws Exception {
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyyMMdd");
		java.util.Calendar c = java.util.Calendar.getInstance();
		String today = f.format(c.getTime());
		c.add(java.util.Calendar.DATE, 1); String tomorrow = f.format(c.getTime());
		String prevDt = today;
		try {
			java.util.Map<String,Object> pp = new java.util.HashMap<String,Object>();
			pp.put("compCd", compCd); pp.put("before", tomorrow);
			String v = mapper.selectWorkPrevShipDt(pp);
			if (v != null && v.trim().length() >= 8) prevDt = v.trim().substring(0, 8);
		} catch (Exception e) { /* 못 읽으면 오늘 */ }
		res.put("today", today); res.put("tomorrow", tomorrow); res.put("prevDt", prevDt);
		try {
			egovframework.konet.user.model.ShipoutDTO q = new egovframework.konet.user.model.ShipoutDTO();
			q.setCompCd(compCd); q.setShpoutDtFrom(prevDt); q.setShpoutDtTo(tomorrow);   /* 사이 날짜엔 출고가 없다(prevDt 가 그 전 마지막) */
			java.util.Map<String,double[]> tot = new java.util.HashMap<String,double[]>();
			java.util.Map<String,java.util.Set<String>> items = new java.util.HashMap<String,java.util.Set<String>>(), zones = new java.util.HashMap<String,java.util.Set<String>>();
			for (String dt : new String[]{ prevDt, tomorrow }) { tot.put(dt, new double[]{ 0 }); items.put(dt, new java.util.HashSet<String>()); zones.put(dt, new java.util.HashSet<String>()); }
			for (egovframework.konet.user.model.ShipoutDTO r : mapper.selectShipoutMst(q)) {
				String dt = scStr(r.getShpoutDt()).replace("-", "");
				if (!tot.containsKey(dt)) continue;
				/* 납기현황표는 정산서와 상관없이 발주현황표 받은 대로 (2026-11-24 저녁 사용자 지시 — logistics_demo1.jsp d2MapRow 와 같은 셈). 종전 = 정산서 온 날은 정산 배분 수량 */
				/* 수량 = 라벨수량 그대로 · 없는 옛 줄만 수량 (같은 날 「납기현황표는 라벨수량 그대로 보여줘」 — d2ShipQty 와 같은 셈. 재고·매출 쪽의 «수량이 더 크면 수량» 과 일부러 다르다) */
				double v = r.getLabelQty() != null ? r.getLabelQty().doubleValue() : (r.getCurQty() == null ? 0 : r.getCurQty().doubleValue());
				if (v <= 0) continue;
				tot.get(dt)[0] += v;
				String code = scStr(r.getItemCd()); items.get(dt).add(code.isEmpty() ? "NM:" + scStr(r.getItemNm()) : code);
				String dcNm = scStr(r.getDcNm()), rz = scStr(r.getZone());
				boolean jk = "직송".equals(rz) || "직송".equals(scStr(r.getDlvGb()));
				String zn = !dcNm.isEmpty() ? dcNm + scStr(r.getInwh()) + (jk ? " 직송" : "") : rz;
				zones.get(dt).add(zn.isEmpty() ? "미배정" : zn);
			}
			java.util.List<java.util.Map<String,Object>> ship = new java.util.ArrayList<java.util.Map<String,Object>>();
			for (String dt : new String[]{ prevDt, tomorrow }) {
				java.util.Map<String,Object> x = new java.util.HashMap<String,Object>();
				x.put("dt", dt); x.put("qty", Math.round(tot.get(dt)[0] * 10) / 10.0); x.put("items", items.get(dt).size()); x.put("zones", zones.get(dt).size());
				ship.add(x);
			}
			res.put("ship", ship);
		} catch (Exception e) { res.put("shipErr", String.valueOf(e.getMessage())); }
		return res;
	}
	@Override public java.util.Map<String,Object> selectPipelineWork(String compCd) throws Exception {
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyyMMdd");
		java.util.Calendar c = java.util.Calendar.getInstance();
		String today = f.format(c.getTime());
		c.add(java.util.Calendar.DATE, 1); String tomorrow = f.format(c.getTime());
		c = java.util.Calendar.getInstance(); c.add(java.util.Calendar.DATE, -14); String ago14 = f.format(c.getTime());
		c = java.util.Calendar.getInstance(); c.add(java.util.Calendar.DATE, -30); String ago30 = f.format(c.getTime());
		java.time.format.DateTimeFormatter YM = java.time.format.DateTimeFormatter.ofPattern("yyyyMM");
		java.time.YearMonth thisM = java.time.YearMonth.now(), lastM = thisM.minusMonths(1);
		String thisYm = thisM.format(YM), lastYm = lastM.format(YM);
		res.put("today", today); res.put("tomorrow", tomorrow); res.put("thisYm", thisYm); res.put("lastYm", lastYm);
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("today", today); p.put("tomorrow", tomorrow); p.put("ago14", ago14); p.put("ago30", ago30);
		/* ① 출고(납기수량)는 따로 받는다 — selectPipelineWorkShip. (같은 날 「속도가 너무 느립니다」 — 화면이 두 요청을 동시에 보내
		     대시보드 조회(약 1초)가 다른 칸을 붙잡지 않게 했다. 서버 안에서 스레드를 나누지 않은 것은 회사코드 채움이 요청 단위라서다) */
		/* ③ 미매핑 · 답 없는 견적 · 판매 전 채택 · 자료 첫 달 */
		String firstYm = "";
		try {
			java.util.Map<String,Object> m = mapper.selectWorkMisc(p);
			res.put("misc", m);
			if (m != null) firstYm = scStr(m.get("firstYm"));
		} catch (Exception e) { res.put("miscErr", String.valueOf(e.getMessage())); }
		/* ④ 출고미상 — 지난달 · 이번 달을 한 번에 (selectWorkUnmatched — 매출마감 경고와 같은 대사키·판정, 기간 조건만 단순 BETWEEN.
		     종전엔 selectClosingUnmatched 를 달마다 불러 매개변수 실행에서 9월 12초·10월 2.7초가 걸렸다 → 두 달 0.26초, 결과 같음 2026-10-14 실측) */
		try {
			java.util.Map<String,Object> q = new java.util.HashMap<String,Object>();
			q.put("compCd", compCd); q.put("frDt", lastYm + "01"); q.put("toDt", thisYm + "31");
			java.util.Map<String,Object> um = new java.util.HashMap<String,Object>();
			for (String k : new String[]{ "last", "this" }) { java.util.Map<String,Object> x = new java.util.HashMap<String,Object>(); x.put("cnt", 0); x.put("amt", 0L); um.put(k, x); }
			for (java.util.Map<String,Object> r : mapper.selectWorkUnmatched(q)) {
				String ym = scStr(r.get("ym"));
				java.util.Map<String,Object> x = new java.util.HashMap<String,Object>();
				x.put("cnt", (int) Math.round(scNum(r.get("cnt")))); x.put("amt", Math.round(scNum(r.get("amt"))));
				if (ym.equals(lastYm)) um.put("last", x); else if (ym.equals(thisYm)) um.put("this", x);
			}
			res.put("unmatched", um);
		} catch (Exception e) { res.put("unmatchedErr", String.valueOf(e.getMessage())); }
		/* ⑤ 미수 경과 */
		try {
			int warn = compSetInt(compCd, "dueWarn", 30);
			int bad = Math.max(compSetInt(compCd, "dueBad", 60), warn);
			egovframework.konet.user.model.SettleTrxDTO d = new egovframework.konet.user.model.SettleTrxDTO();
			d.setCompCd(compCd);
			java.util.Map<String,double[]> recv = new java.util.LinkedHashMap<String,double[]>();
			java.util.Map<String,String[]> dts = new java.util.HashMap<String,String[]>();   // {마지막 매출일, 마지막 수금일}
			for (java.util.Map<String,Object> r : mapper.selectCustBalance(d)) {
				String k = scStr(r.get("custCd")); if (k.isEmpty()) continue;
				String ym = scStr(r.get("ym")); if (!ym.isEmpty() && ym.compareTo(thisYm) > 0) continue;   // 화면처럼 기준월(이번 달) 뒤는 뺀다
				double[] a = recv.get(k); if (a == null) { a = new double[]{ 0 }; recv.put(k, a); }
				a[0] += scNum(r.get("saleAmt")) - scNum(r.get("saleDcAmt")) - scNum(r.get("rcvAmt"));
				String[] t = dts.get(k); if (t == null) { t = new String[]{ "", "" }; dts.put(k, t); }
				String ls = scStr(r.get("lastSaleDt")), lr = scStr(r.get("lastRcvDt"));
				if (ls.compareTo(t[0]) > 0) t[0] = ls;
				if (lr.compareTo(t[1]) > 0) t[1] = lr;
			}
			long now = f.parse(today).getTime();
			int recvCnt = 0, warnCnt = 0, badCnt = 0; double recvAmt = 0, warnAmt = 0, badAmt = 0;
			for (java.util.Map.Entry<String,double[]> e : recv.entrySet()) {
				double v = e.getValue()[0];
				if (Math.round(v) <= 0) continue;
				recvCnt++; recvAmt += v;
				String[] t = dts.get(e.getKey());
				String base = t[1].length() >= 8 ? t[1] : t[0];
				if (base.length() < 8) continue;
				long days = Math.max(0, Math.round((now - f.parse(base.substring(0, 8)).getTime()) / 86400000.0));
				if (days >= warn) { warnCnt++; warnAmt += v; }
				if (days >= bad)  { badCnt++;  badAmt += v; }
			}
			java.util.Map<String,Object> x = new java.util.HashMap<String,Object>();
			x.put("warn", warn); x.put("bad", bad);
			x.put("recvCnt", recvCnt); x.put("recvAmt", Math.round(recvAmt));
			x.put("warnCnt", warnCnt); x.put("warnAmt", Math.round(warnAmt));
			x.put("badCnt", badCnt);   x.put("badAmt", Math.round(badAmt));
			res.put("recv", x);
		} catch (Exception e) { res.put("recvErr", String.valueOf(e.getMessage())); }
		/* ⑥ 월 마감 */
		try {
			java.util.Set<String> closed = new java.util.HashSet<String>(), rcv = new java.util.HashSet<String>();
			for (java.util.Map<String,Object> r : mapper.selectWorkClosing(p)) {
				if ("RCV".equals(scStr(r.get("gb")))) rcv.add(scStr(r.get("ym"))); else closed.add(scStr(r.get("ym")));
			}
			java.time.YearMonth m = firstYm.matches("[0-9]{6}") ? java.time.YearMonth.parse(firstYm, YM) : lastM;
			if (m.isBefore(lastM.minusMonths(23))) m = lastM.minusMonths(23);
			java.util.List<String> open = new java.util.ArrayList<String>();
			for (; !m.isAfter(lastM); m = m.plusMonths(1)) { String y = m.format(YM); if (!closed.contains(y)) open.add(y); }
			java.util.Map<String,Object> x = new java.util.HashMap<String,Object>();
			x.put("lastClosed", closed.contains(lastYm)); x.put("lastRcvClosed", rcv.contains(lastYm));
			x.put("open", open); x.put("rcvUsed", !rcv.isEmpty());
			res.put("closing", x);
		} catch (Exception e) { res.put("closingErr", String.valueOf(e.getMessage())); }
		return res;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectQuoteAdoptList(java.util.Map<String,Object> p) throws Exception { return mapper.selectQuoteAdoptList(p); }
	/* 회사 설정(SET_JSON func.*) 정수 하나 — parcelFeeDefOf 와 같은 정규식 방식(JSON 라이브러리 없이) */
	private int compSetInt(String compCd, String key, int def) {
		try {
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", (compCd == null || compCd.trim().isEmpty()) ? "1298667271" : compCd);
			String js = mapper.selectCompSetJson(p);
			if (js != null) {
				java.util.regex.Matcher m = java.util.regex.Pattern.compile("\"" + key + "\"\\s*:\\s*\"?(\\d+)").matcher(js);
				if (m.find()) return Integer.parseInt(m.group(1));
			}
		} catch (Exception e) { /* 설정을 못 읽으면 기본값 */ }
		return def;
	}
	/* ===== 적정재고 자동 산출 (2026-09-17, 설계 docs/설계_적정재고_자동산출_2026-09-17.md) =====
	   적정 S = ceil( 일평균 d × (리드타임 L + 안전일수 A) ÷ 입수 ) × 입수,  d = 기간 W일 원장 출고 ÷ W.
	   · 출고 일수 < N(최소 출고일수) 이면 「간헐」 — 제안 없음.  · 상한 = W일 출고량.  · 조건이 비면 회사 설정(safeWindow·safeLeadDays·safeBufDays·safeMinDays).
	   · 가용 = max(현재고,0) + 입고예정 (음수 재고는 0 — 결정 ④). 여기서는 계산만, 적용은 saveSafeStockBulk(src='A'). */
	@Override public java.util.Map<String,Object> selectSafeStockSuggest(String compCd, Integer window, Integer lead, Integer buf, Integer minDays) throws Exception {
		int W = (window != null && window >= 7 && window <= 365) ? window : compSetInt(compCd, "safeWindow", 90);   // 기간 7~365 (2026-09-17 「10일로」 — 종전 30 이 최소라 되돌아갔다)
		int L = (lead != null && lead >= 0 && lead <= 90) ? lead : compSetInt(compCd, "safeLeadDays", 7);
		int A = (buf != null && buf >= 0 && buf <= 90) ? buf : compSetInt(compCd, "safeBufDays", 7);
		int N = (minDays != null && minDays >= 1 && minDays <= 90) ? minDays : compSetInt(compCd, "safeMinDays", 5);
		if (L + A > W) A = Math.max(0, W - L);                                   // 리드+안전이 기간을 넘는 설정은 막는다
		if (N > W) N = W;                                                        // 최소 출고일수는 기간을 넘을 수 없다(기간 10일에 5일이면 「10일 중 5일 이상 나간 품목」)
		java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyyMMdd");
		java.util.Calendar c = java.util.Calendar.getInstance();
		String toDt = f.format(c.getTime()); c.add(java.util.Calendar.DATE, -(W - 1)); String frDt = f.format(c.getTime());
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("frDt", frDt); p.put("toDt", toDt);
		java.util.List<java.util.Map<String,Object>> rows = mapper.selectSafeStockSuggest(p);
		int cand = 0, chg = 0, newShort = 0, protectM = 0, sporadic = 0, neg = 0;
		for (java.util.Map<String,Object> r : rows) {
			double out = scNum(r.get("outQty")); int days = (int) Math.round(scNum(r.get("outDays")));
			int pack = Math.max(1, (int) Math.round(scNum(r.get("packQty"))));
			long cur = Math.round(scNum(r.get("curQty"))), rem = Math.round(scNum(r.get("poRemainQty")));
			long avail = Math.max(cur, 0) + rem;
			long safeNow = Math.round(scNum(r.get("safeStock"))); String src = scStr(r.get("safeStockSrc"));
			double d = out / W;
			Long sug = null; String flag = "";
			if (out <= 0) flag = "출고 0";
			else if (days < N) { flag = "간헐"; sporadic++; }
			else {
				double raw = d * (L + A); if (raw > out) raw = out;                  // 상한 = 기간 출고량
				long s = (long) Math.ceil(raw / pack) * pack; if (s < pack) s = pack;
				sug = Long.valueOf(s); cand++;
			}
			r.put("perDay", Double.valueOf(Math.round(d * 100) / 100.0));
			r.put("suggestQty", sug); r.put("flag", flag);
			r.put("diffQty", sug == null ? null : Long.valueOf(sug.longValue() - safeNow));
			r.put("availQty", Long.valueOf(avail));
			boolean sh = sug != null && avail < sug.longValue();
			r.put("afterShort", sh ? "Y" : "N");
			if (sug != null && sug.longValue() != safeNow) { chg++; if ("M".equals(src)) protectM++; }
			if (sh) newShort++;
			if (cur < 0) neg++;
		}
		java.util.Map<String,Object> params = new java.util.HashMap<String,Object>();
		params.put("window", W); params.put("lead", L); params.put("buf", A); params.put("minDays", N); params.put("frDt", frDt); params.put("toDt", toDt);
		java.util.Map<String,Object> sum = new java.util.HashMap<String,Object>();
		sum.put("rows", rows.size()); sum.put("cand", cand); sum.put("chg", chg); sum.put("newShort", newShort); sum.put("protectM", protectM); sum.put("sporadic", sporadic); sum.put("neg", neg);
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("data", rows); res.put("params", params); res.put("summary", sum);
		return res;
	}
	/* 적정재고 일괄 입력 (2026-09-16) — 줄마다 품목코드·적정재고. 없는 코드는 세어서 돌려준다(막지 않는다 — 사용자 원칙 「메시지 처리」).
	   ★한 줄이 실패해도 멈추지 않는다 : 코드 하나가 틀렸다고 나머지 수백 줄을 버리면 붙여넣기가 소용없다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectSafeHqMap(java.util.Map<String,Object> p) throws Exception { return mapper.selectSafeHqMap(p); }   // 본사 적정재고 (2026-12-16)
	@Override public int updateSafeStockHq(java.util.Map<String,Object> p) throws Exception { return mapper.updateSafeStockHq(p); }
	@Override public int deleteWhMst(java.util.Map<String,Object> p) throws Exception { return mapper.deleteWhMst(p); }   // 창고 삭제 (2026-12-16)
	@Override public java.util.Map<String,Object> saveSafeStockBulk(java.util.List<java.util.Map<String,Object>> rows, String compCd, String regUser) throws Exception {
		int done = 0, miss = 0; java.util.List<String> missCds = new java.util.ArrayList<String>();
		if (rows != null) for (java.util.Map<String,Object> r : rows) {
			String cd = r.get("prodCd") == null ? "" : String.valueOf(r.get("prodCd")).trim();
			if (cd.isEmpty()) continue;
			int qty; try { qty = (int) Math.round(Double.parseDouble(String.valueOf(r.get("safeStock")).replace(",", "").trim())); }
			catch (Exception e) { miss++; if (missCds.size() < 20) missCds.add(cd + "(수량 아님)"); continue; }
			if (qty < 0) qty = 0;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("prodCd", cd); p.put("safeStock", Integer.valueOf(qty)); p.put("compCd", compCd); p.put("regUser", regUser);
			p.put("src", "A".equals(String.valueOf(r.get("src"))) ? "A" : "M");   // 출처(2026-09-17) — 자동 산출 적용은 A, 붙여넣기는 M
			int n = 0; try { n = mapper.updateSafeStockByCd(p); } catch (Exception e) { n = 0; }
			if (n > 0) done += n; else { miss++; if (missCds.size() < 20) missCds.add(cd); }
		}
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("done", Integer.valueOf(done)); res.put("miss", Integer.valueOf(miss)); res.put("missCds", missCds);
		return res;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectPoLinkedPurch(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoLinkedPurch(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoOpenLines(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoOpenLines(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectVendorPriceCmp(java.util.Map<String,Object> p) throws Exception { return mapper.selectVendorPriceCmp(p); }
	@Override public int updatePoLineClose(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoLineClose(p); }
	@Override public String selectPoNextNo(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoNextNo(p); }
	@Override public java.util.Map<String,Object> selectPoMst(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoMst(p); }
	/* 판매·매입 전표 수정이력 (2026-11-16) — 조회만 */
	@Override public java.util.List<java.util.Map<String,Object>> selectTrxEditHist(String kind, java.util.Map<String,Object> p) throws Exception {
		return "purch".equals(kind) ? mapper.selectPurchaseEditHist(p) : mapper.selectSalesTrxEditHist(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPurchaseWhHist(java.util.Map<String,Object> p) throws Exception { return mapper.selectPurchaseWhHist(p); }   // 매입 전표의 창고 이력 (2026-12-17)
	@Override public java.util.List<java.util.Map<String,Object>> selectTrxHistLines(String kind, java.util.Map<String,Object> p) throws Exception {
		if (!"purch".equals(kind)) return mapper.selectSalesTrxHistLines(p);
		java.util.List<java.util.Map<String,Object>> rows = mapper.selectPurchaseHistLines(p);
		/* ★줄 창고를 얹는다 (2026-12-16 사용자 「수정이력에 줄 창고도 남겨줘요」) — 명세는 저장 때마다 옛 판이 지워진 줄로 남고, 줄 창고(WH_CD)도 그 줄에 그대로 남는다.
		     그래서 「지난 판에는 어느 창고로 넣었나」가 판마다 보인다. 명세 조회 문장에는 안 섞었다(칸 없는 DB 에서도 이력 창이 열리게) — 못 읽으면 창고 없이. */
		if (rows != null && !rows.isEmpty() && purchLineWhOk()) {
			try {
				java.util.Map<String,java.util.Map<String,Object>> wm = new java.util.HashMap<String,java.util.Map<String,Object>>();
				for (java.util.Map<String,Object> w : mapper.selectPurchaseDtlWhHist(p)) if (w != null && w.get("dtlSeq") != null) wm.put(String.valueOf(w.get("dtlSeq")), w);
				for (java.util.Map<String,Object> r : rows) {
					java.util.Map<String,Object> w = r == null || r.get("dtlSeq") == null ? null : wm.get(String.valueOf(r.get("dtlSeq")));
					if (w != null) { r.put("whCd", w.get("whCd")); r.put("whNm", w.get("whNm")); }
				}
			} catch (Exception e) { /* 창고 없이 */ }
		}
		return rows; }
	@Override public java.util.Map<String,Object> selectPoMstByToken(String token) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("token", token); p.put("poSeq", 0);
		return mapper.selectPoMst(p);
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDtl(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDtl(p); }
	/* 발주내역서 엑셀 (2026-12-10) — 그대로 넘긴다 */
	@Override public java.util.List<java.util.Map<String,Object>> selectPoLineList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoLineList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoLineDueList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoLineDueList(p); }
	/* 입고예정일 (2026-12-08) — 그대로 넘긴다. 감싸기(try)는 컨트롤러가 한다 */
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDueList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDueList(p); }
	@Override public int updatePoDueDt(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoDueDt(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoWhList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoWhList(p); }
	@Override public int updatePoWh(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoWh(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDlvList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDlvList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectDlvPlaceList(java.util.Map<String,Object> p) throws Exception { return mapper.selectDlvPlaceList(p); }
	@Override public int upsertDlvPlace(java.util.Map<String,Object> p) throws Exception { return mapper.upsertDlvPlace(p); }
	@Override public int deleteDlvPlace(java.util.Map<String,Object> p) throws Exception { return mapper.deleteDlvPlace(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSlipDlvList(java.util.Map<String,Object> p) throws Exception { return mapper.selectSlipDlvList(p); }
	@Override public int updateSlipDlv(java.util.Map<String,Object> p) throws Exception { return mapper.updateSlipDlv(p); }
	@Override public int updatePoDlv(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoDlv(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDtlWhList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDtlWhList(p); }
	@Override public int updatePoDtlWhByRow(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoDtlWhByRow(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDueSoon(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDueSoon(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDueBoard(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDueBoard(p); }
	/* 줄별 입고예정일 (2026-12-09) — TBL_PO_DTL.DUE_DT. 칸이 없으면(DDL 전) 예외가 그대로 올라가고 컨트롤러가 삼킨다 */
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDtlDueList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDtlDueList(p); }
	@Override public int updatePoDtlDueByRow(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoDtlDueByRow(p); }
	@Override public int updatePoDtlDueBySeq(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoDtlDueBySeq(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDueNextList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDueNextList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDueSoonLine(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDueSoonLine(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDueBoardLine(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDueBoardLine(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectPoOpenLineDue(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoOpenLineDue(p); }
	@Override public int updatePoShared(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoShared(p); }
	@Override public int updatePoPurchSeq(java.util.Map<String,Object> p) throws Exception { return mapper.updatePoPurchSeq(p); }
	@Override public java.util.Map<String,Object> selectCompInfo(java.util.Map<String,Object> p) throws Exception { return mapper.selectCompInfo(p); }
	/* 회사 정보 수정 (2026-09-11) — compInfo.jsp. 회사코드는 컨트롤러가 세션에서 넣는다. */
	@Override public java.util.Map<String,Object> selectCompInfoFull(java.util.Map<String,Object> p) throws Exception { return mapper.selectCompInfoFull(p); }
	@Override public int updateCompInfoSelf(java.util.Map<String,Object> p) throws Exception { return mapper.updateCompInfoSelf(p); }
	@Override public String selectCompSetJson(java.util.Map<String,Object> p) throws Exception { return mapper.selectCompSetJson(p); }
	@Override public int mergeCompSetJson(java.util.Map<String,Object> p) throws Exception { return mapper.mergeCompSetJson(p); }
	@Override public int mergeCompStamp(java.util.Map<String,Object> p) throws Exception { return mapper.mergeCompStamp(p); }
	@Override public List<java.util.Map<String,Object>> selectCompBankList(java.util.Map<String,Object> p) throws Exception { return mapper.selectCompBankList(p); }
	@Override public int saveCompBank(java.util.Map<String,Object> p) throws Exception {
		Object seq = p.get("bankSeq");
		return (seq == null || String.valueOf(seq).trim().isEmpty()) ? mapper.insertCompBank(p) : mapper.updateCompBank(p);
	}
	@Override public int deleteCompBank(java.util.Map<String,Object> p) throws Exception { return mapper.deleteCompBank(p); }
	@Override public List<java.util.Map<String,Object>> selectCompCardList(java.util.Map<String,Object> p) throws Exception { return mapper.selectCompCardList(p); }
	@Override public int saveCompCard(java.util.Map<String,Object> p) throws Exception {
		Object seq = p.get("cardSeq");
		return (seq == null || String.valueOf(seq).trim().isEmpty()) ? mapper.insertCompCard(p) : mapper.updateCompCard(p);
	}
	@Override public int deleteCompCard(java.util.Map<String,Object> p) throws Exception { return mapper.deleteCompCard(p); }
	/* ══════════ 문서 전송이력 (2026-09-10) ══════════
	   ★이력 남기기가 실패해도 «보내기 자체»는 성공으로 둔다 — 부르는 쪽에서 예외를 삼킨다.
	     기록이 못 남았다고 이미 나간 카톡·메일을 되돌릴 수는 없다. */
	@Override public int insertSendHist(java.util.Map<String,Object> p) throws Exception { return mapper.insertSendHist(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectSendHistList(java.util.Map<String,Object> p) throws Exception { return mapper.selectSendHistList(p); }
	/* 읽음·열람 (2026-09-10) — 로그인 없는 공개 요청이 부른다. 열쇠(TRACK_KEY)가 맞는 줄의 횟수만 올린다 */
	@Override public int updateSendHistMailOpen(java.util.Map<String,Object> p) throws Exception { return mapper.updateSendHistMailOpen(p); }
	@Override public int updateSendHistView(java.util.Map<String,Object> p) throws Exception { return mapper.updateSendHistView(p); }
	@Override public java.util.Map<String,Object> selectSendHistByKey(java.util.Map<String,Object> p) throws Exception { return mapper.selectSendHistByKey(p); }
	@Override public int deletePo(java.util.Map<String,Object> p) throws Exception {
		int n = mapper.deletePoMst(p);
		if (n > 0) mapper.deletePoDtlAll(p);
		return n;
	}
	/* ══════════ 발주서 삭제 이력 · 복구 (2026-10-26 「발주서관리에서 삭제이력 보여주고 복구기능」) ══════════
	   · 지우면 머리(MST)와 줄(DTL)이 함께 'N' 이 된다. 그런데 고쳐 저장할 때마다 옛 줄도 'N' 으로 남으므로
	     «지울 때 살아 있던 줄» = 마지막 저장분 = 마지막 ROW_NO 1 줄의 번호부터 끝까지(저장은 늘 1번 줄부터 다시 넣는다).
	   · 그 사이 같은 날 같은 번호를 새 발주서가 받았으면(번호는 살아 있는 것만 세어 다시 준다) 그 날의 다음 번호로 바꿔 살린다.
	   · 매입 명세의 연결(PO_DTL_SEQ)은 지울 때 안 건드렸으므로 줄이 살아나면 입고·잔량도 그대로 다시 잡힌다.
	   · 발주목록(TBL_PO_REQ)의 「등록」 표시는 지울 때 풀렸다 — 되살리지 않는다(어느 줄이었는지 남아 있지 않다). */
	@Override public java.util.List<java.util.Map<String,Object>> selectPoDelList(java.util.Map<String,Object> p) throws Exception { return mapper.selectPoDelList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> restorePo(java.util.List<Long> seqs, String compCd, String user, String ip) throws Exception {
		java.util.List<java.util.Map<String,Object>> out = new java.util.ArrayList<java.util.Map<String,Object>>();
		for (Long s : seqs) {
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("poSeq", s); p.put("compCd", compCd); p.put("regUser", user); p.put("regIp", ip);
			java.util.Map<String,Object> row = mapper.selectPoDelOne(p);
			if (row == null) continue;   // 이 회사의 지운 발주서가 아니다(이미 살렸거나 다른 회사)
			String poDt = String.valueOf(row.get("poDt")), oldNo = String.valueOf(row.get("poNo"));
			String no = oldNo;
			if ("Y".equals(String.valueOf(row.get("dupYn")))) {
				java.util.Map<String,Object> q = new java.util.HashMap<String,Object>();
				q.put("poDt", poDt); q.put("compCd", compCd);
				no = mapper.selectPoNextNo(q);
			}
			p.put("poNo", no);
			if (mapper.restorePoMst(p) <= 0) continue;
			int lines = mapper.restorePoDtlLast(p);
			java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
			r.put("poSeq", s); r.put("poDt", poDt); r.put("oldNo", oldNo); r.put("poNo", no); r.put("lines", lines);
			r.put("vendorNm", row.get("vendorNm"));
			out.add(r);
		}
		return out;
	}
	/** 발주서 저장 — 신규면 번호 채번(그 날 0001~) + 공유 토큰 발급, 수정이면 머리 갱신 + 줄 전부 지우고 다시 넣는다. */
	@SuppressWarnings("unchecked")
	@Override public long savePo(java.util.Map<String,Object> b, String user, String ip) throws Exception {
		java.util.Map<String,Object> m = new java.util.HashMap<String,Object>(b);
		m.put("regUser", user); m.put("regIp", ip);
		long seq = 0;
		try { Object s = b.get("poSeq"); if (s != null && String.valueOf(s).trim().length() > 0) seq = Long.parseLong(String.valueOf(s).trim()); } catch (Exception e) { seq = 0; }
		String no = b.get("poNo") == null ? "" : String.valueOf(b.get("poNo")).trim();
		m.put("shareToken", java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 24));   // 수정 때는 기존 토큰이 있으면 그대로(ISNULL)
		if (seq <= 0) {
			no = mapper.selectPoNextNo(m);   // ★화면이 보낸 번호는 믿지 않는다 — 두 번 저장하면 같은 번호가 두 장 생겼다(2026-09-03 실제)
			m.put("poNo", no);
			mapper.insertPoMst(m);
			Object k = m.get("poSeq");
			seq = (k == null) ? 0 : Long.parseLong(String.valueOf(k).split("[.]")[0]);
		} else {
			m.put("poSeq", seq);
			mapper.updatePoMst(m);
			mapper.deletePoDtlAll(m);
		}
		Object items = b.get("items");
		int row = 0;
		if (items instanceof java.util.List) for (Object o : (java.util.List<?>) items) {
			if (!(o instanceof java.util.Map)) continue;
			java.util.Map<String,Object> d = new java.util.HashMap<String,Object>((java.util.Map<String,Object>) o);
			if (d.get("prodCd") == null || String.valueOf(d.get("prodCd")).trim().isEmpty()) continue;
			d.put("poSeq", seq); d.put("rowNo", ++row); d.put("regUser", user); d.put("compCd", b.get("compCd"));
			/* 발주 연결 보존 (2026-09-16 P1-b) — 고쳐 저장하면 줄이 지워지고 다시 들어가 PO_DTL_SEQ 가 바뀐다.
			   화면이 줄마다 옛 poDtlSeq 를 실어 보내므로, 새 번호를 받아(useGeneratedKeys → newDtlSeq) 매입 명세의 연결을 옮긴다.
			   안 옮기면 부분 입고된 발주서를 한 번 고쳐 저장하는 순간 입고·잔량이 0 으로 보인다. */
			long oldDtl = 0;
			try { Object od = d.get("poDtlSeq"); if (od != null && String.valueOf(od).trim().length() > 0) oldDtl = Long.parseLong(String.valueOf(od).trim().split("[.]")[0]); } catch (Exception e) { oldDtl = 0; }
			d.remove("poDtlSeq"); d.remove("newDtlSeq");
			mapper.insertPoDtl(d);
			if (oldDtl > 0 && d.get("newDtlSeq") != null) {
				long newDtl = Long.parseLong(String.valueOf(d.get("newDtlSeq")).split("[.]")[0]);
				if (newDtl > 0 && newDtl != oldDtl) {
					java.util.Map<String,Object> rl = new java.util.HashMap<String,Object>();
					rl.put("oldSeq", oldDtl); rl.put("newSeq", newDtl); rl.put("poSeq", seq);
					mapper.relinkPurchaseDtlPo(rl);
				}
			}
		}
		return seq;
	}
	/* ═══════════════════════════════════════════════════════════════════════════════
	   직원 공지사항 · 직원 메신저 (2026-09-22 신설)
	     · 회사(compCd)·아이디(userId)·이름(userNm)은 컨트롤러가 세션에서 꺼내 넘긴다 — 화면 값을 믿지 않는다.
	     · 메신저 소속 확인은 selectEmpRoomMine 한 곳(내가 든 방이 아니면 "방에 들어 있지 않습니다").
	     · 1:1 방은 두 아이디를 정렬해 '|' 로 붙인 DM_KEY 로 한 방만(같은 상대와 두 번 열면 그 방).
	     · 이름은 저장하지 않고 TBL_USER_MST 에서 읽는다(SQL 의 OUTER APPLY). 공지 작성자 이름(REG_NM)만 그때 이름을 남긴다.
	   ═══════════════════════════════════════════════════════════════════════════════ */
	private static java.util.Map<String,Object> empP(String compCd, String userId) {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("userId", userId);
		return p;
	}
	private static String empStr(Object o) { return o == null ? "" : String.valueOf(o).trim(); }
	private static int empInt(Object o) {
		if (o == null) return 0;
		if (o instanceof Number) return ((Number) o).intValue();
		try { return Integer.parseInt(String.valueOf(o).trim().split("[.]")[0]); } catch (Exception e) { return 0; }
	}

	@Override public java.util.List<java.util.Map<String,Object>> empUsers(String compCd) throws Exception {
		return mapper.selectEmpUsers(empP(compCd, ""));
	}

	@Override public java.util.List<java.util.Map<String,Object>> empNoticeList(String compCd, String userId, String findData, boolean inclExp) throws Exception {
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("findData", findData == null ? "" : findData.trim());
		p.put("inclExp", inclExp ? "Y" : "N");
		return mapper.selectEmpNoticeList(p);
	}

	@Override public java.util.Map<String,Object> empNoticeGet(String compCd, String userId, int noticeSeq) throws Exception {
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("noticeSeq", noticeSeq);
		java.util.Map<String,Object> n = mapper.selectEmpNotice(p);
		if (n == null) return null;
		mapper.insertEmpNoticeRead(p);                       // 연 순간 읽음(있으면 그대로)
		n.put("readers", mapper.selectEmpNoticeReaders(p));
		return n;
	}

	@Override public int empNoticeSave(String compCd, String userId, String userNm, java.util.Map<String,Object> body, boolean admin) throws Exception {
		String title = empStr(body.get("title"));
		String content = body.get("content") == null ? "" : String.valueOf(body.get("content"));
		if (title.isEmpty()) throw new IllegalArgumentException("제목을 입력하세요.");
		if (title.length() > 200) throw new IllegalArgumentException("제목은 200자까지입니다.");
		if (content.length() > 20000) throw new IllegalArgumentException("본문은 20,000자까지입니다.");
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("title", title); p.put("content", content);
		p.put("pinYn", "Y".equals(empStr(body.get("pinYn"))) ? "Y" : "N");
		p.put("userNm", userNm == null ? "" : userNm);
		/* 게시 기간(2026-09-22) — 'YYYY-MM-DD'·'YYYYMMDD' 둘 다 받는다. 비면 제한 없음 */
		String sd = empDt(body.get("startDt")), ed = empDt(body.get("endDt"));
		if (!sd.isEmpty() && !ed.isEmpty() && ed.compareTo(sd) < 0) throw new IllegalArgumentException("게시 종료일이 시작일보다 앞입니다.");
		p.put("startDt", sd); p.put("endDt", ed);
		int seq = empInt(body.get("noticeSeq"));
		if (seq > 0) {
			p.put("noticeSeq", seq);
			empNoticeOwnerChk(p, userId, admin, "고칠");   // 2026-10-22 누구나 쓰되 고치기·지우기는 작성자(또는 관리자)만
			if (mapper.updateEmpNotice(p) == 0) throw new IllegalArgumentException("고칠 공지가 없습니다(이미 삭제됐거나 다른 회사 것).");
			return seq;
		}
		mapper.insertEmpNotice(p);
		int newSeq = empInt(p.get("noticeSeq"));
		if (newSeq > 0) { p.put("noticeSeq", newSeq); mapper.insertEmpNoticeRead(p); }   // 쓴 사람은 읽은 것으로
		return newSeq;
	}

	/** 작성자(REG_USER) 또는 관리자만 고치고 지운다(2026-10-22 사용자 「수정,삭제는 작성자 가능하게」). 없는 공지는 호출부의 0건 처리에 맡긴다 */
	private void empNoticeOwnerChk(java.util.Map<String,Object> p, String userId, boolean admin, String verb) throws Exception {
		/* 2026-10-23 사용자 「공지사항도 등록한 사람만 수정·삭제」 — 관리자 예외 없음(휴가 관리와 같은 규칙). admin 은 호출부 호환용으로만 남김 */
		java.util.Map<String,Object> n = mapper.selectEmpNotice(p);
		if (n == null) return;
		String reg = n.get("regUser") == null ? "" : String.valueOf(n.get("regUser")).trim();
		if (!reg.equals(userId == null ? "" : userId.trim())) throw new IllegalArgumentException("본인이 쓴 공지만 " + verb + " 수 있습니다(작성자 " + (n.get("regNm") == null ? reg : n.get("regNm")) + ").");
	}

	/** 날짜 칸 → 'YYYYMMDD'(빈 값은 ""). 숫자 8자리가 아니면 거절 */
	private static String empDt(Object o) {
		String s = o == null ? "" : String.valueOf(o).replaceAll("[^0-9]", "");
		if (s.isEmpty()) return "";
		if (s.length() != 8) throw new IllegalArgumentException("게시 기간 날짜가 올바르지 않습니다 : " + o);
		return s;
	}

	@Override public int empNoticeDelete(String compCd, String userId, int noticeSeq, boolean admin) throws Exception {
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("noticeSeq", noticeSeq);
		empNoticeOwnerChk(p, userId, admin, "지울");
		return mapper.deleteEmpNotice(p);
	}

	@Override public java.util.Map<String,Object> empBadge(String compCd, String userId) throws Exception {
		java.util.Map<String,Object> p = empP(compCd, userId);
		java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
		r.put("noticeUnread", mapper.selectEmpNoticeUnreadCnt(p));
		java.util.Map<String,Object> m = mapper.selectEmpMsgUnreadCnt(p);
		r.put("msgUnread", m == null ? 0 : empInt(m.get("msgUnread")));
		r.put("roomUnread", m == null ? 0 : empInt(m.get("roomUnread")));
		/* 오늘 휴가자 — 메뉴 「직원 휴가 관리」 배지 (2026-11-03). 이름 · 구분을 말풍선에 */
		try {
			java.util.List<java.util.Map<String,Object>> lv = mapper.selectLeaveToday(p);
			StringBuilder nm = new StringBuilder();
			for (java.util.Map<String,Object> o : lv) { if (nm.length() > 0) nm.append(", "); nm.append(String.valueOf(o.get("userNm"))).append(" ").append(String.valueOf(o.get("leaveGb"))); if ("신청".equals(String.valueOf(o.get("status")))) nm.append("(신청)"); }
			r.put("leaveToday", lv.size()); r.put("leaveNames", nm.toString());
		} catch (Exception e) { r.put("leaveToday", 0); r.put("leaveNames", ""); }   /* 휴가 표가 없는 회사여도 배지는 돈다 */
		return r;
	}

	/** 방 목록 + 구성원 조립. dispNm = 1:1 이면 상대 이름(나간 상대는 「(나감)」), 그룹이면 방 이름(없으면 구성원 이름 나열) */
	@Override public java.util.List<java.util.Map<String,Object>> empRoomList(String compCd, String userId) throws Exception {
		java.util.Map<String,Object> p = empP(compCd, userId);
		java.util.List<java.util.Map<String,Object>> rooms = mapper.selectEmpRoomList(p);
		java.util.Map<Integer, java.util.List<java.util.Map<String,Object>>> byRoom = new java.util.HashMap<Integer, java.util.List<java.util.Map<String,Object>>>();
		for (java.util.Map<String,Object> m : mapper.selectEmpRoomMbrsOfUser(p)) {
			int rs = empInt(m.get("roomSeq"));
			if (!byRoom.containsKey(rs)) byRoom.put(rs, new java.util.ArrayList<java.util.Map<String,Object>>());
			byRoom.get(rs).add(m);
		}
		for (java.util.Map<String,Object> r : rooms) {
			java.util.List<java.util.Map<String,Object>> ms = byRoom.get(empInt(r.get("roomSeq")));
			if (ms == null) ms = new java.util.ArrayList<java.util.Map<String,Object>>();
			r.put("members", ms);
			r.put("dispNm", empRoomDispNm(r, ms, userId));
		}
		return rooms;
	}
	private static String empRoomDispNm(java.util.Map<String,Object> r, java.util.List<java.util.Map<String,Object>> ms, String me) {
		boolean dm = "D".equals(empStr(r.get("roomGb")));
		String nm = empStr(r.get("roomNm"));
		if (!dm && !nm.isEmpty()) return nm;
		StringBuilder sb = new StringBuilder();
		int cnt = 0;
		for (java.util.Map<String,Object> m : ms) {
			if (me.equals(empStr(m.get("userId")))) continue;
			if (sb.length() > 0) sb.append(", ");
			sb.append(empStr(m.get("userNm")));
			if ("Y".equals(empStr(m.get("leaveYn")))) sb.append("(나감)");
			cnt++;
		}
		if (cnt == 0) return dm ? "(상대 없음)" : "(구성원 없음)";
		return sb.toString();
	}

	@Override public java.util.Map<String,Object> empRoomOpen(String compCd, String userId, String userNm, java.util.List<String> users, String roomNm) throws Exception {
		/* 상대 정리 — 빈 값·중복·나 자신 제거. 실제 직원인지도 본다(화면이 보낸 아이디를 그대로 믿지 않는다) */
		java.util.Set<String> ok = new java.util.HashSet<String>();
		for (java.util.Map<String,Object> u : mapper.selectEmpUsers(empP(compCd, ""))) ok.add(empStr(u.get("userId")));
		java.util.List<String> others = new java.util.ArrayList<String>();
		if (users != null) for (String u : users) {
			String id = u == null ? "" : u.trim();
			if (id.isEmpty() || id.equals(userId) || others.contains(id)) continue;
			if (!ok.contains(id)) throw new IllegalArgumentException("직원 목록에 없는 아이디입니다 : " + id);
			others.add(id);
		}
		if (others.isEmpty()) throw new IllegalArgumentException("대화 상대를 고르세요.");
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		java.util.Map<String,Object> p = empP(compCd, userId);
		if (others.size() == 1) {
			/* 1:1 — 같은 상대와는 한 방. 나갔던 방이면 다시 켠다 */
			String a = userId, b = others.get(0);
			String key = a.compareTo(b) <= 0 ? a + "|" + b : b + "|" + a;
			p.put("dmKey", key);
			java.util.Map<String,Object> ex = mapper.selectEmpRoomByKey(p);
			int roomSeq;
			if (ex != null && empInt(ex.get("roomSeq")) > 0) {
				roomSeq = empInt(ex.get("roomSeq"));
				res.put("created", false);
			} else {
				p.put("roomGb", "D"); p.put("roomNm", null);
				mapper.insertEmpRoom(p);
				roomSeq = empInt(p.get("roomSeq"));
				res.put("created", true);
			}
			java.util.Map<String,Object> m = empP(compCd, userId); m.put("roomSeq", roomSeq); mapper.insertEmpRoomMbr(m);
			java.util.Map<String,Object> m2 = empP(compCd, b);     m2.put("roomSeq", roomSeq); mapper.insertEmpRoomMbr(m2);
			res.put("roomSeq", roomSeq);
			return res;
		}
		/* 그룹 — 늘 새 방 */
		String nm = roomNm == null ? "" : roomNm.trim();
		if (nm.length() > 100) nm = nm.substring(0, 100);
		p.put("roomGb", "G"); p.put("roomNm", nm.isEmpty() ? null : nm); p.put("dmKey", null);
		mapper.insertEmpRoom(p);
		int roomSeq = empInt(p.get("roomSeq"));
		java.util.Map<String,Object> m = empP(compCd, userId); m.put("roomSeq", roomSeq); mapper.insertEmpRoomMbr(m);
		for (String id : others) { java.util.Map<String,Object> mm = empP(compCd, id); mm.put("roomSeq", roomSeq); mapper.insertEmpRoomMbr(mm); }
		empSysMsg(compCd, userId, roomSeq, (userNm == null || userNm.isEmpty() ? userId : userNm) + " 님이 대화방을 만들었습니다.");
		res.put("roomSeq", roomSeq); res.put("created", true);
		return res;
	}

	/** 시스템 글(입장·나감 안내) — MSG_GB 'S'. 방의 마지막 글도 갱신 */
	private void empSysMsg(String compCd, String userId, int roomSeq, String text) throws Exception {
		java.util.Map<String,Object> g = empP(compCd, userId);
		g.put("roomSeq", roomSeq); g.put("msgTxt", text); g.put("msgGb", "S");
		mapper.insertEmpMsg(g);
		g.put("lastTxt", text.length() > 200 ? text.substring(0, 200) : text);
		mapper.updateEmpRoomLast(g);
	}

	private java.util.Map<String,Object> empRoomMine(String compCd, String userId, int roomSeq) throws Exception {
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("roomSeq", roomSeq);
		java.util.Map<String,Object> r = mapper.selectEmpRoomMine(p);
		if (r == null || "Y".equals(empStr(r.get("leaveYn")))) throw new IllegalArgumentException("이 대화방에 들어 있지 않습니다.");
		return r;
	}

	@Override public java.util.Map<String,Object> empMsgList(String compCd, String userId, int roomSeq, int afterSeq, int beforeSeq) throws Exception {
		java.util.Map<String,Object> room = empRoomMine(compCd, userId, roomSeq);
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("roomSeq", roomSeq);
		java.util.List<java.util.Map<String,Object>> list;
		if (afterSeq > 0) { p.put("afterSeq", afterSeq); list = mapper.selectEmpMsgNew(p); }
		else { p.put("beforeSeq", beforeSeq); list = mapper.selectEmpMsgList(p); }
		/* 읽음 갱신 — 받은 글 중 마지막 번호까지(위로 더 보기 beforeSeq 는 옛 글이라 안 올린다) */
		int last = 0;
		for (java.util.Map<String,Object> m : list) last = Math.max(last, empInt(m.get("msgSeq")));
		if (beforeSeq <= 0 && last > 0) { p.put("lastSeq", last); mapper.updateEmpRoomRead(p); }
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("list", list);
		res.put("room", room);
		if (afterSeq <= 0) {
			java.util.List<java.util.Map<String,Object>> ms = mapper.selectEmpRoomMbrs(p);
			res.put("members", ms);
			res.put("dispNm", empRoomDispNm(room, ms, userId));
		}
		return res;
	}

	@Override public java.util.Map<String,Object> empMsgSend(String compCd, String userId, int roomSeq, String text) throws Exception {
		String t = text == null ? "" : text.replace("\r\n", "\n").trim();
		if (t.isEmpty()) throw new IllegalArgumentException("보낼 글이 없습니다.");
		if (t.length() > 4000) throw new IllegalArgumentException("한 번에 4,000자까지 보낼 수 있습니다.");
		empRoomMine(compCd, userId, roomSeq);
		java.util.Map<String,Object> g = empP(compCd, userId);
		g.put("roomSeq", roomSeq); g.put("msgTxt", t); g.put("msgGb", "T");
		mapper.insertEmpMsg(g);
		int msgSeq = empInt(g.get("msgSeq"));
		String one = t.replace('\n', ' ');
		g.put("lastTxt", one.length() > 200 ? one.substring(0, 200) : one);
		mapper.updateEmpRoomLast(g);
		g.put("lastSeq", msgSeq); mapper.updateEmpRoomRead(g);      // 내가 쓴 글은 읽은 것
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("msgSeq", msgSeq);
		return res;
	}

	@Override public int empRoomRead(String compCd, String userId, int roomSeq, int lastSeq) throws Exception {
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("roomSeq", roomSeq); p.put("lastSeq", lastSeq);
		return mapper.updateEmpRoomRead(p);
	}

	@Override public int empRoomLeave(String compCd, String userId, String userNm, int roomSeq) throws Exception {
		java.util.Map<String,Object> room = empRoomMine(compCd, userId, roomSeq);
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("roomSeq", roomSeq);
		int n = mapper.updateEmpRoomLeave(p);
		if (n > 0 && "G".equals(empStr(room.get("roomGb"))))
			empSysMsg(compCd, userId, roomSeq, (userNm == null || userNm.isEmpty() ? userId : userNm) + " 님이 나갔습니다.");
		return n;
	}

	@Override public int empRoomInvite(String compCd, String userId, String userNm, int roomSeq, java.util.List<String> users) throws Exception {
		java.util.Map<String,Object> room = empRoomMine(compCd, userId, roomSeq);
		if (!"G".equals(empStr(room.get("roomGb")))) throw new IllegalArgumentException("1:1 대화에는 초대할 수 없습니다 — 새 그룹 대화를 만드세요.");
		java.util.Map<String,String> nmOf = new java.util.HashMap<String,String>();
		for (java.util.Map<String,Object> u : mapper.selectEmpUsers(empP(compCd, ""))) nmOf.put(empStr(u.get("userId")), empStr(u.get("userNm")));
		java.util.Map<String,Object> p = empP(compCd, userId); p.put("roomSeq", roomSeq);
		java.util.Set<String> in = new java.util.HashSet<String>();
		for (java.util.Map<String,Object> m : mapper.selectEmpRoomMbrs(p)) if (!"Y".equals(empStr(m.get("leaveYn")))) in.add(empStr(m.get("userId")));
		int cnt = 0; StringBuilder names = new StringBuilder();
		if (users != null) for (String u : users) {
			String id = u == null ? "" : u.trim();
			if (id.isEmpty() || in.contains(id) || !nmOf.containsKey(id)) continue;
			java.util.Map<String,Object> mm = empP(compCd, id); mm.put("roomSeq", roomSeq); mapper.insertEmpRoomMbr(mm);
			in.add(id); cnt++;
			if (names.length() > 0) names.append(", ");
			names.append(nmOf.get(id));
		}
		if (cnt > 0) empSysMsg(compCd, userId, roomSeq, (userNm == null || userNm.isEmpty() ? userId : userNm) + " 님이 " + names + " 님을 초대했습니다.");
		return cnt;
	}

	@Override public int empRoomRename(String compCd, String userId, int roomSeq, String roomNm) throws Exception {
		java.util.Map<String,Object> room = empRoomMine(compCd, userId, roomSeq);
		if (!"G".equals(empStr(room.get("roomGb")))) throw new IllegalArgumentException("1:1 대화는 이름을 바꿀 수 없습니다.");
		String nm = roomNm == null ? "" : roomNm.trim();
		if (nm.length() > 100) nm = nm.substring(0, 100);
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("roomSeq", roomSeq); p.put("roomNm", nm.isEmpty() ? null : nm);
		return mapper.updateEmpRoomNm(p);
	}
	/** 내 글 지우기 (2026-09-22) — 글자를 비우고 MSG_GB 'X'. 자리는 남는다(「삭제된 글입니다」). 남의 글·안내 글·이미 지운 글은 0줄 → 오류 */
	/** 직원 업무일지 (2026-11-08) — 메신저 글을 원천으로 직원 × 날짜 격자를 그리는 보기 화면(mangr/empWorkLog.jsp)의 자료.
	    내가 든 방의 글(T)만(selectEmpWorkLogMsgs 가 TBL_EMP_ROOM_MBR 로 가른다 — 남의 방 글은 안 나온다). 날짜 묶음 나누기는 화면이 한다.
	    frDt·toDt = 'YYYY-MM-DD'(보낸 때 기준) · roomSeq 0 = 내 방 전부. rooms = empRoomList(방 표시 이름 dispNm — 1:1 은 상대 이름) */
	@Override public java.util.Map<String,Object> empWorkLog(String compCd, String userId, String frDt, String toDt, int roomSeq) throws Exception {
		String a = frDt == null ? "" : frDt.trim(), b = toDt == null ? "" : toDt.trim();
		if (!a.matches("\\d{4}-\\d{2}-\\d{2}") || !b.matches("\\d{4}-\\d{2}-\\d{2}")) throw new IllegalArgumentException("기간(YYYY-MM-DD)이 비었거나 모양이 다릅니다.");
		if (a.compareTo(b) > 0) { String t = a; a = b; b = t; }
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("frDt", a); p.put("toDt", b); p.put("roomSeq", roomSeq);
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		java.util.List<java.util.Map<String,Object>> msgs = mapper.selectEmpWorkLogMsgs(p);
		res.put("list", msgs);
		/* 내가 안 든 그룹방도 글이 있으면 방 고르기에 넣는다 (2026-12-07) */
		java.util.List<java.util.Map<String,Object>> rooms = new java.util.ArrayList<java.util.Map<String,Object>>(empRoomList(compCd, userId));
		java.util.Set<String> seen = new java.util.HashSet<String>();
		for (java.util.Map<String,Object> r : rooms) seen.add(String.valueOf(r.get("roomSeq")));
		for (java.util.Map<String,Object> m : msgs) {
			String k = String.valueOf(m.get("roomSeq"));
			if (seen.add(k)) {
				java.util.Map<String,Object> r = new java.util.HashMap<String,Object>();
				r.put("roomSeq", m.get("roomSeq")); r.put("roomGb", m.get("roomGb"));
				String nm = m.get("roomNm") == null ? "" : String.valueOf(m.get("roomNm")).trim();
				r.put("roomNm", nm.isEmpty() ? "그룹방 " + k : nm); r.put("dispNm", r.get("roomNm"));
				rooms.add(r);
			}
		}
		res.put("rooms", rooms);
		return res;
	}

	/** 직원 업무일지 작성분 (2026-12-07 사용자 「직원업무일지를 여기서 작성」 「대표자 일정처럼 진행체크」) — TBL_EMP_WORKLOG.
	    frDt·toDt = 'YYYY-MM-DD'(일지 날짜 기준) · 회사 전원의 일지 · 날짜는 'YYYY-MM-DD' 로 돌려준다 */
	@Override public java.util.List<java.util.Map<String,Object>> empWlList(String compCd, String frDt, String toDt) throws Exception {
		String a = frDt == null ? "" : frDt.trim(), b = toDt == null ? "" : toDt.trim();
		if (!a.matches("\\d{4}-\\d{2}-\\d{2}") || !b.matches("\\d{4}-\\d{2}-\\d{2}")) throw new IllegalArgumentException("기간(YYYY-MM-DD)이 비었거나 모양이 다릅니다.");
		if (a.compareTo(b) > 0) { String t = a; a = b; b = t; }
		java.util.Map<String,Object> p = empP(compCd, "");
		p.put("frDt", a.replace("-", "")); p.put("toDt", b.replace("-", ""));
		java.util.List<java.util.Map<String,Object>> list = mapper.selectEmpWlList(p);
		for (java.util.Map<String,Object> m : list) {
			String d = m.get("workDt") == null ? "" : String.valueOf(m.get("workDt")).trim();
			if (d.length() == 8) m.put("workDt", d.substring(0, 4) + "-" + d.substring(4, 6) + "-" + d.substring(6, 8));
		}
		return list;
	}
	/** 내 일지 저장 — 직원 × 날짜 한 줄(있으면 고치고 없으면 새로). 내용이 비면 지운다. 본인 것만(USER_ID = 로그인 계정).
	    줄 끝 「 완료」/「 취소」 = 상태(글에 그대로). 내용은 편집기 HTML(아래) */
	@Override public java.util.Map<String,Object> empWlSave(String compCd, String userId, String userNm, String workDt, String content, String ip) throws Exception {
		if (userId == null || userId.trim().isEmpty()) throw new IllegalArgumentException("로그인 계정을 찾지 못했습니다 — 다시 로그인해 주세요.");
		String d = workDt == null ? "" : workDt.trim().replace("-", "");
		if (!d.matches("\\d{8}")) throw new IllegalArgumentException("일지 날짜가 올바르지 않습니다.");
		/* 내용 = 대표자 일정과 같은 편집기 글(HTML · 2026-12-07 사용자 「대표자처럼 작성편집스타일도 동일하게」) — 화면이 거르고 컨트롤러가 한 번 더 거른다(ceoClean).
		   태그를 뗀 글자가 하나도 없으면 지운다. 20만 자 상한 */
		String html = content == null ? "" : content.trim();
		String txt = html.replaceAll("<[^>]*>", " ").replaceAll("(?i)&nbsp;|&#160;", " ").replace(' ', ' ').trim();
		int n = txt.isEmpty() ? 0 : 1;
		if (n == 0) html = "";
		if (html.length() > 200000) throw new IllegalArgumentException("내용이 너무 깁니다(20만 자까지) — 줄여서 저장해 주세요.");
		java.util.Map<String,Object> p = empP(compCd, userId.trim());
		p.put("workDt", d); p.put("content", html);
		p.put("regUser", (userNm == null || userNm.trim().isEmpty()) ? userId.trim() : userNm.trim()); p.put("regIp", ip);
		java.util.Map<String,Object> cur = mapper.selectEmpWlOne(p);
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		if (cur != null) {
			p.put("wlSeq", cur.get("wlSeq"));
			if (n == 0) { mapper.deleteEmpWl(p); res.put("deleted", "Y"); }
			else mapper.updateEmpWl(p);
		} else if (n > 0) {
			mapper.insertEmpWl(p);
		} else res.put("deleted", "Y");
		res.put("wlSeq", p.get("wlSeq")); res.put("lines", n);
		return res;
	}

	@Override public int empMsgDel(String compCd, String userId, int roomSeq, int msgSeq) throws Exception {
		empRoomMine(compCd, userId, roomSeq);
		java.util.Map<String,Object> p = empP(compCd, userId);
		p.put("roomSeq", roomSeq); p.put("msgSeq", msgSeq);
		int n = mapper.updateEmpMsgDel(p);
		if (n == 0) throw new IllegalArgumentException("지울 수 없습니다 — 내가 쓴 글만 지울 수 있고, 이미 지운 글은 다시 지울 수 없습니다.");
		p.put("lastTxt", "삭제된 글입니다");
		mapper.updateEmpRoomLastTxt(p);
		return n;
	}

	/* ── 이익현황 (2026-09-28) ── 계산은 전부 SQL 이 한다(마감·매출그래프와 같은 규칙). 여기서는 넘겨주기만 한다 */
	@Override public java.util.List<java.util.Map<String,Object>> selectProfitStat(java.util.Map<String,Object> p) throws Exception { return mapper.selectProfitStat(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectTrxStat(java.util.Map<String,Object> p) throws Exception { return mapper.selectTrxStat(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectTrxStatLine(java.util.Map<String,Object> p) throws Exception { return mapper.selectTrxStatLine(p); }   // 매입/판매 등록현황 (2026-11-24)
	@Override public java.util.List<java.util.Map<String,Object>> selectProfitNoProd(java.util.Map<String,Object> p) throws Exception { return mapper.selectProfitNoProd(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectProfitRecv(java.util.Map<String,Object> p) throws Exception { return mapper.selectProfitRecv(p); }

	/* ── 견적서 카톡 공유 (2026-09-28) ── 발주서·거래명세서와 같은 방식 : 토큰으로 여는 공개 페이지 링크를 보낸다.
	   ★토큰은 <처음 보낼 때> 발급하고 그 뒤로는 바뀌지 않는다(SQL 이 ISNULL(SHARE_TOKEN, 새토큰)) —
	     이미 쌓인 옛 견적서도 그대로 보낼 수 있고, 한 번 보낸 링크가 계속 살아 있다.
	   ⇒ 여기서 만든 «후보» 토큰을 그대로 돌려주면 <틀린다>. 쓴 뒤 다시 읽어 실제로 박힌 값을 돌려준다
	     (거래명세서 shareSalesTrx 에서 겪은 것과 같은 함정 — 두 번째 보내기가 늘 어긋난다). */
	/* 견적서 진행 상태·일자 (2026-09-29) — 상태는 W/S/A/R/H 중 하나만. 일자는 숫자 여덟 자리만 남기고, 그 밖은 빈 값(=지움)으로 본다 */
	/* 견적서 마스터 승인·취소 (2026-11-05) — 권한은 컨트롤러(quoteAppr)가 s_main_gu 로 가른다. 여기서는 값만 다듬는다 */
	@Override public int approveQuote(java.util.Map<String,Object> p) throws Exception {
		p.put("apprYn", "Y".equalsIgnoreCase(scStr(p.get("apprYn"))) ? "Y" : "N");
		return mapper.updateQuoteAppr(p);
	}
	@Override public int saveQuoteStat(java.util.Map<String,Object> p) throws Exception {
		String g = scStr(p.get("statGb")).toUpperCase();
		p.put("statGb", g.matches("[WSARH]") ? g : "W");
		for (String k : new String[]{ "submitDt", "adoptDt", "rejectDt", "holdDt" }) {
			String d = scStr(p.get(k)).replace("-", "").trim();
			p.put(k, d.matches("[0-9]{8}") ? d : "");
		}
		String memo = scStr(p.get("statMemo"));
		p.put("statMemo", memo.length() > 200 ? memo.substring(0, 200) : memo);
		return mapper.updateQuoteStat(p);
	}
	@Override public String shareQuote(long quoteSeq, String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("quoteSeq", Long.valueOf(quoteSeq)); p.put("compCd", compCd);
		p.put("shareToken", java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 24));
		if (mapper.updateQuoteShare(p) == 0) return null;   // 없는 견적서거나 다른 회사
		java.util.Map<String,Object> q = new java.util.HashMap<String,Object>();
		q.put("quoteSeq", Long.valueOf(quoteSeq)); q.put("compCd", compCd);
		java.util.Map<String,Object> mst = mapper.selectQuoteMst(q);
		return mst == null ? null : scStr(mst.get("shareToken"));
	}
	/* 공개 조회 — 토큰이 곧 열쇠다. ★빈 토큰이면 아예 묻지 않는다(SQL 에도 같은 관문을 두었다). */
	@Override public java.util.Map<String,Object> selectQuoteMstByToken(String token) throws Exception {
		if (token == null || token.trim().isEmpty()) return null;
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("token", token.trim());
		return mapper.selectQuoteMstByToken(p);
	}

	/* ===== 상품코드 계약(납품기간) 이력 (2026-10-01 「삼성 계약 엑셀 · 신규코드는 납품기간 · 기존코드는 이력관리 · 기존 시스템은 날짜 도래 시 입력」) =====
	   줄마다 :
	     ① 상품코드가 없으면 새로 만든다(품목코드·품명·과세·계약단가) — 입고단가·매입처·입수량은 비워 둔다(나중에 수정으로).
	        삭제된 코드만 있으면 건너뛴다(되살린 뒤 다시 올리게).
	     ② 같은 (품목 · 납품 시작일) 계약이 이미 있으면 그 줄과 그때 넣은 판매가 이력을 닫고 새로 넣는다 — 다시 올려도 줄이 겹치지 않는다.
	     ③ 판매가 이력(공통가)에 「적용일 = 납품 시작일」로 한 줄 — 발주·출고 마감이 날짜로 단가를 집으므로 그날부터 저절로 새 단가.
	        ⚠서비스 insertSaleprice 를 쓰지 않는다 — 그것은 넣는 즉시 상품코드 판매단가를 덮는다(미래 날짜면 안 된다).
	     ④ 상품코드 판매단가 : 납품 시작일이 오늘 이전이면 지금 바꾸고(APPLIED_YN=Y), 미래면 그대로 두었다가 날짜가 된 뒤 applyDueProdContract 가 바꾼다.
	   한 트랜잭션 — 중간에 실패하면 전부 취소. */
	@Override public java.util.List<java.util.Map<String,Object>> selectProdContractList(String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		return mapper.selectProdContractList(p);
	}
	@Override public int applyDueProdContract(String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		return mapper.applyDueProdContract(p);
	}
	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public java.util.Map<String,Object> saveProdContracts(java.util.List<java.util.Map<String,Object>> rows, String fileNm, String compCd, String user, String ip) throws Exception {
		int newCnt = 0, nowCnt = 0, pendCnt = 0; java.util.List<String> skip = new java.util.ArrayList<String>();
		java.util.List<String> newCds = new java.util.ArrayList<String>();   // 이번에 새로 만든 상품코드 — 끝에서 지난 출고를 붙인다 (2026-11-22)
		String today = new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
		String src = fileNm == null ? "" : fileNm.trim(); if (src.length() > 190) src = src.substring(0, 190);
		if (rows != null) for (java.util.Map<String,Object> r : rows) {
			String cd = scStr(r.get("prodCd")).trim(); if (cd.isEmpty()) continue;
			String fr = scStr(r.get("frDt")).replaceAll("[^0-9]", ""), to = scStr(r.get("toDt")).replaceAll("[^0-9]", "");
			double price = scNum(r.get("price"));
			if (cd.length() > 20) { skip.add(cd + " (코드가 20자를 넘음)"); continue; }
			if (price <= 0) { skip.add(cd + " (계약단가 없음)"); continue; }
			if (fr.length() != 8) { skip.add(cd + " (납품 시작일 없음)"); continue; }
			if (!to.isEmpty() && (to.length() != 8 || to.compareTo(fr) < 0)) { skip.add(cd + " (납품 종료일이 시작일보다 빠름)"); continue; }
			String nm = scStr(r.get("prodNm")).trim(); if (nm.length() > 190) nm = nm.substring(0, 190);
			String unit = scStr(r.get("unit")).trim(); if (unit.length() > 20) unit = unit.substring(0, 20);
			String tax = scStr(r.get("taxGb")).trim(); tax = tax.indexOf("면") >= 0 ? "면세" : "과세";
			java.util.Map<String,Object> k = new java.util.HashMap<String,Object>(); k.put("compCd", compCd); k.put("prodCd", cd);
			java.util.Map<String,Object> pr = mapper.selectProdByCdForContract(k);
			Object seqO = pr == null ? null : pr.get("prodSeq");
			boolean isNew = false; Double prev = null;
			if (seqO == null) {
				if (pr != null && scNum(pr.get("deadCnt")) > 0) { skip.add(cd + " (삭제된 상품코드 — [삭제 목록]에서 되살린 뒤 다시 올리세요)"); continue; }
				if (nm.isEmpty()) { skip.add(cd + " (새 코드인데 품명이 없음)"); continue; }
				egovframework.konet.user.model.ProdDTO nd = new egovframework.konet.user.model.ProdDTO();
				nd.setCompCd(compCd); nd.setProdCd(cd); nd.setProdNm(nm); nd.setTaxGb(tax); nd.setPackQty(Integer.valueOf(1));
				nd.setSalePrice(Double.valueOf(price)); nd.setRegUser(user); nd.setRegIp(ip);
				mapper.insertProd(nd);
				pr = mapper.selectProdByCdForContract(k); seqO = pr == null ? null : pr.get("prodSeq");
				if (seqO == null) throw new Exception("상품코드 " + cd + " 를 만들지 못했습니다.");
				isNew = true; newCnt++; newCds.add(cd);
			} else if (pr.get("salePrice") != null) prev = Double.valueOf(scNum(pr.get("salePrice")));
			long prodSeq = Math.round(scNum(seqO));
			boolean due = isNew || fr.compareTo(today) <= 0;   // 새 코드는 처음부터 계약단가 · 기존 코드는 날짜가 됐을 때만
			java.util.Map<String,Object> c = new java.util.HashMap<String,Object>();
			c.put("compCd", compCd); c.put("prodCd", cd); c.put("frDt", fr); c.put("regUser", user); c.put("regIp", ip);
			mapper.closeProdContractSame(c); mapper.closeContractSalePrice(c);
			egovframework.konet.user.model.ProdSalepriceDTO sp = new egovframework.konet.user.model.ProdSalepriceDTO();
			sp.setCompCd(compCd); sp.setProdSeq(Long.valueOf(prodSeq)); sp.setProdCd(cd); sp.setApplyDt(fr); sp.setSalePrice(Double.valueOf(price));
			sp.setRemark("계약 납품 " + fr.substring(0, 4) + "-" + fr.substring(4, 6) + "-" + fr.substring(6) + (to.isEmpty() ? " 부터" : " 부터 " + to.substring(0, 4) + "-" + to.substring(4, 6) + "-" + to.substring(6) + " 까지"));
			sp.setRegUser(user); sp.setRegIp(ip);
			mapper.insertSaleprice(sp);
			if (due && !isNew) { mapper.syncProdSalePrice(sp); nowCnt++; }
			if (!due) pendCnt++;
			c.put("prodSeq", Long.valueOf(prodSeq)); c.put("prodNm", nm); c.put("unit", unit); c.put("taxGb", tax);
			c.put("contractPrice", Double.valueOf(price)); c.put("prevPrice", prev); c.put("toDt", to);
			c.put("newYn", isNew ? "Y" : "N"); c.put("appliedYn", due ? "Y" : "N"); c.put("srcFile", src);
			mapper.insertProdContract(c);
		}
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("newCnt", Integer.valueOf(newCnt)); res.put("nowCnt", Integer.valueOf(nowCnt)); res.put("pendCnt", Integer.valueOf(pendCnt));
		/* 새로 만든 코드로 이미 올라와 있던 출고를 붙인다 — 줄마다가 아니라 묶음 끝에서 한 번(현재고 재집계가 한 번만 돌게) */
		res.put("retroCnt", Integer.valueOf(newCds.isEmpty() ? 0 : attachPastOutToNewProd(compCd, newCds, user, ip)));
		res.put("skipCnt", Integer.valueOf(skip.size())); res.put("skip", skip);
		return res;
	}
	/* 계약 줄 지우기 — 그 줄과 그때 넣은 판매가 이력(같은 품목·적용일의 「계약」 줄)을 닫는다.
	   ⚠이미 상품코드 판매단가에 반영된 것은 단가를 되돌리지 않는다(무엇으로 되돌릴지 정할 수 없다) — 화면이 그렇게 알린다. */
	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public int deleteProdContract(long contractSeq, String compCd, String user, String ip) throws Exception {
		java.util.Map<String,Object> k = new java.util.HashMap<String,Object>();
		k.put("compCd", compCd); k.put("contractSeq", Long.valueOf(contractSeq)); k.put("regUser", user); k.put("regIp", ip);
		java.util.Map<String,Object> row = mapper.selectProdContractById(k);
		if (row == null) return 0;
		k.put("prodCd", row.get("prodCd")); k.put("frDt", row.get("frDt"));
		int n = mapper.deleteProdContract(k);
		if (n > 0) mapper.closeContractSalePrice(k);
		return n;
	}

	/* ===== 발주목록 (2026-10-02 「대시보드에서 적정재고 미달 표시 · 실행하면 발주서등록을 위한 데이터 발생 · 발주서등록에서 조회해서 선택 등록」) =====
	   makePoReq : 대시보드가 보낸 품목(주코드)들 가운데 <지금도 부족한 것>만 발주목록에 넣는다.
	     · 근거는 추천 발주와 같다(selectSafeStockShort) — 가용 = 현재고(음수면 0) + 입고예정 · 부족 = 적정재고 − 가용 · 발주수량 = 부족을 입수 배수로 올림.
	       대시보드의 「미달」(현재고 < 적정재고)이라도 이미 발주해 입고예정으로 채워지는 품목은 넣지 않는다 — 중복 발주가 된다(skip 으로 센다).
	     · 같은 품목의 미등록 줄이 있으면 숫자만 고친다 — 실행을 여러 번 눌러도 줄이 안 쌓인다. */
	@Override public java.util.List<java.util.Map<String,Object>> selectSafeStockMap(String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		return mapper.selectSafeStockMap(p);
	}
	@Override
	@org.springframework.transaction.annotation.Transactional(rollbackFor = Exception.class)
	public java.util.Map<String,Object> makePoReq(java.util.List<String> prodCds, String srcDlvDt, String compCd, String user, String ip) throws Exception {
		int newCnt = 0, updCnt = 0, skipCnt = 0;
		/* ★발주목록에는 «주코드»가 들어간다 (2026-10-02 사용자 「대시보드에서 발주등록은 주코드가 들어가게」).
		     화면이 서브코드(매칭코드)를 보내도 주코드로 바꾸고(selectMainCdOfExt), 재고·입고예정·매입처·입수·단가는 전부 주코드 것으로 계산한다(selectPoReqCalc).
		     적정재고는 주코드 것이 먼저 — 주코드에 없고 서브코드 쪽 상품에만 들어 있으면 그 값을 쓴다(실측 : 적정재고 145품목 중 6개가 서브코드 쪽).
		     종전(같은 날 오전)엔 selectSafeStockShort 를 보낸 코드 그대로 찾아, 서브코드에 적정재고가 있으면 서브코드로 · 서브코드의 재고(대개 0)로 계산됐다. */
		String dlv = srcDlvDt == null ? "" : srcDlvDt.replaceAll("[^0-9]", ""); if (dlv.length() != 8) dlv = "";
		java.util.Set<String> seen = new java.util.HashSet<String>();
		if (prodCds != null) for (String cd0 : prodCds) {
			String cd = cd0 == null ? "" : cd0.trim();
			if (cd.isEmpty()) continue;
			java.util.Map<String,Object> k = new java.util.HashMap<String,Object>(); k.put("compCd", compCd); k.put("prodCd", cd);
			String main = mapper.selectMainCdOfExt(k);
			String mcd = (main == null || main.trim().isEmpty()) ? cd : main.trim();
			if (!seen.add(mcd)) continue;                                              // 같은 주코드는 한 번만(서브코드 여럿이 한 주코드로 모인다)
			k.put("prodCd", mcd);
			java.util.Map<String,Object> s = mapper.selectPoReqCalc(k);
			if (s == null || "Y".equals(scStr(s.get("stopYn")))) { skipCnt++; continue; }   // 상품이 없거나 거래중지
			double safe = scNum(s.get("safeStock"));
			if (safe <= 0 && !mcd.equals(cd)) {                                         // 적정재고가 서브코드 쪽에만 있는 품목
				java.util.Map<String,Object> k2 = new java.util.HashMap<String,Object>(); k2.put("compCd", compCd); k2.put("prodCd", cd);
				java.util.Map<String,Object> sub = mapper.selectPoReqCalc(k2);
				if (sub != null) safe = scNum(sub.get("safeStock"));
			}
			if (safe <= 0) { skipCnt++; continue; }                                     // 적정재고가 없다
			double cur = scNum(s.get("curQty")), remain = scNum(s.get("poRemainQty"));
			double shRaw = safe - ((cur < 0 ? 0 : cur) + remain);                       // 음수 현재고는 0 으로 본다(추천 발주와 같은 규칙)
			if (shRaw <= 0) { skipCnt++; continue; }                                    // 입고예정까지 치면 부족하지 않다
			s.put("safeStock", Double.valueOf(safe)); s.put("shortQty", Double.valueOf(shRaw));
			cd = mcd;
			double pack = scNum(s.get("packQty")); if (pack < 1) pack = 1;
			double sh = Math.max(0, Math.round(scNum(s.get("shortQty"))));
			double reco = pack <= 1 ? sh : Math.ceil(sh / pack) * pack;
			java.util.Map<String,Object> m = new java.util.HashMap<String,Object>();
			m.put("compCd", compCd); m.put("prodCd", cd); m.put("prodSeq", s.get("prodSeq")); m.put("prodNm", scStr(s.get("prodNm"))); m.put("spec", scStr(s.get("spec")));
			m.put("packQty", Double.valueOf(pack)); m.put("inPrice", Double.valueOf(scNum(s.get("inPrice")))); m.put("taxGb", scStr(s.get("taxGb")));
			m.put("safeStock", Double.valueOf(scNum(s.get("safeStock")))); m.put("curQty", Double.valueOf(scNum(s.get("curQty"))));
			m.put("poRemainQty", Double.valueOf(scNum(s.get("poRemainQty")))); m.put("shortQty", Double.valueOf(sh)); m.put("reqQty", Double.valueOf(reco));
			m.put("vendorCd", scStr(s.get("vendorCd"))); m.put("vendorNm", scStr(s.get("vendorNm"))); m.put("srcDlvDt", dlv);
			m.put("regUser", user); m.put("regIp", ip);
			java.util.Map<String,Object> open = mapper.selectPoReqOpenByProd(m);
			if (open != null && open.get("reqSeq") != null) { m.put("reqSeq", open.get("reqSeq")); mapper.updatePoReqNums(m); updCnt++; }
			else { mapper.insertPoReq(m); newCnt++; }
		}
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		res.put("newCnt", Integer.valueOf(newCnt)); res.put("updCnt", Integer.valueOf(updCnt)); res.put("skipCnt", Integer.valueOf(skipCnt));
		return res;
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectPoReqCodes(String compCd) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		return mapper.selectPoReqCodes(p);
	}
	@Override public java.util.List<java.util.Map<String,Object>> selectPoReqList(String compCd, String regYn) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd);
		p.put("regYn", ("Y".equals(regYn) || "N".equals(regYn)) ? regYn : "");
		return mapper.selectPoReqList(p);
	}
	@Override public int markPoReq(java.util.List<Long> reqSeqs, long poSeq, String compCd, String user, String ip) throws Exception {
		int n = 0;
		if (reqSeqs != null) for (Long r : reqSeqs) { if (r == null) continue;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("reqSeq", r); p.put("poSeq", Long.valueOf(poSeq)); p.put("regUser", user); p.put("regIp", ip);
			n += mapper.markPoReq(p); }
		return n;
	}
	@Override public int unmarkPoReqByPo(long poSeq, String compCd, String user, String ip) throws Exception {
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("poSeq", Long.valueOf(poSeq)); p.put("regUser", user); p.put("regIp", ip);
		return mapper.unmarkPoReqByPo(p);
	}
	/* 대시보드에서 품목 하나 취소 (2026-10-02) — 화면이 서브코드를 보내도 주코드로 바꿔 그 주코드의 미등록 줄을 지운다(makePoReq 와 같은 바꾸기) */
	@Override public int cancelPoReqByProd(String prodCd, String compCd, String user, String ip) throws Exception {
		String cd = prodCd == null ? "" : prodCd.trim(); if (cd.isEmpty()) return 0;
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>(); p.put("compCd", compCd); p.put("prodCd", cd);
		String main = mapper.selectMainCdOfExt(p);
		if (main != null && !main.trim().isEmpty()) p.put("prodCd", main.trim());
		p.put("regUser", user); p.put("regIp", ip);
		return mapper.deletePoReqByProd(p);
	}
	@Override public int deletePoReq(java.util.List<Long> reqSeqs, String compCd, String user, String ip) throws Exception {
		int n = 0;
		if (reqSeqs != null) for (Long r : reqSeqs) { if (r == null) continue;
			java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
			p.put("compCd", compCd); p.put("reqSeq", r); p.put("regUser", user); p.put("regIp", ip);
			n += mapper.deletePoReq(p); }
		return n;
	}

	/* ===== 직원 휴가 (2026-10-21) — 전부 매퍼로 바로. 권한(관리자·본인) 판단은 컨트롤러가 한다 ===== */
	@Override public java.util.List<java.util.Map<String,Object>> selectLeaveUsers(java.util.Map<String,Object> p) throws Exception { return mapper.selectLeaveUsers(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectLeaveList(java.util.Map<String,Object> p) throws Exception { return mapper.selectLeaveList(p); }
	@Override public int selectLeaveOverlap(java.util.Map<String,Object> p) throws Exception { return mapper.selectLeaveOverlap(p); }
	@Override public int insertLeave(java.util.Map<String,Object> p) throws Exception { return mapper.insertLeave(p); }
	@Override public int updateLeave(java.util.Map<String,Object> p) throws Exception { return mapper.updateLeave(p); }
	@Override public int updateLeaveStatus(java.util.Map<String,Object> p) throws Exception { return mapper.updateLeaveStatus(p); }
	@Override public int deleteLeave(java.util.Map<String,Object> p) throws Exception { return mapper.deleteLeave(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectLeaveSummary(java.util.Map<String,Object> p) throws Exception { return mapper.selectLeaveSummary(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectLeaveQuota(java.util.Map<String,Object> p) throws Exception { return mapper.selectLeaveQuota(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectLeaveQuotaAll(java.util.Map<String,Object> p) throws Exception { return mapper.selectLeaveQuotaAll(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectLeaveUsedYear(java.util.Map<String,Object> p) throws Exception { return mapper.selectLeaveUsedYear(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectLeaveToday(java.util.Map<String,Object> p) throws Exception { return mapper.selectLeaveToday(p); }
	@Override public int mergeLeaveQuota(java.util.Map<String,Object> p) throws Exception { return mapper.mergeLeaveQuota(p); }
	@Override public int updateLeaveJoinDt(java.util.Map<String,Object> p) throws Exception { return mapper.updateLeaveJoinDt(p); }
	/* 재고 일괄조정 — 승인 요청 (2026-11-18) : 요청 쌓기 · 목록 · 상태 바꾸기. 승인 때의 실제 조정은 컨트롤러가 saveStockAdjBatch 를 그대로 부른다 */
	@Override public int insertStockAdjReq(java.util.Map<String,Object> p) throws Exception { return mapper.insertStockAdjReq(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectStockAdjReqList(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockAdjReqList(p); }
	@Override public int updateStockAdjReqStat(java.util.Map<String,Object> p) throws Exception { return mapper.updateStockAdjReqStat(p); }
	/* ══ 재고 변동 확인 (2026-11-26 사용자 「재고담당자가 입고·판매 관련 내용을 보고 재고에 반영할지, 적용 안 할지 관리」 → 「반영 후 확인 방식으로 진행해줘」) ══
	   전표는 저장·삭제하는 순간 재고에 반영된다(종전 그대로). 담당자가 전표를 [확인](C) 하거나, 전표 전체 또는 품목을 [재고에서 제외](X) 한다.
	   ★같은 날 오후 2판 (사용자 「삭제한 것은 … 재고에서 제외 여부 있어야 250 재고로 포함 나옴 · 재고제외, 재고제외취소 등도 필요」) :
	     · 제외는 «품목 단위» 로도 한다(items 의 prodSeq — 0 이면 전표 전체). 지운 매입전표 2026-09-16/0002 처럼 세 품목 중 둘만 되돌려야 하는 일이 실제로 있다
	       (나머지 하나는 지운 뒤에 이미 재고를 다시 맞췄다).
	     · 지운 전표도 제외할 수 있다 = «삭제를 재고에 반영하지 않는다» → 지울 때 닫힌 원장 줄이 되살아난다(매퍼 조각 stockChkKeep 머리말).
	   · 원장 줄은 매퍼가 맞춘다 — syncStockChkLedger(처리 직후 한 번 : 제외한 것은 빼고 · 제외를 푼 것은 되돌리고) → 품목마다 현재고 다시 셈.
	   · 되돌리기(U) = 그 줄(전표 또는 품목)을 지운다 — 전표 줄이면 다시 미확인, 제외였으면 재고가 되돌아간다.
	   · 재고가 바뀌는 처리(X · 제외였던 줄의 U·C)는 관리자만 — «제외였는지» 는 DB 의 상태로 본다(화면 값을 안 믿는다 · 응답 blocked).
	     바뀐 품목은 «얼마에서 얼마로» 를 돌려준다. ★수정재고가 고정된 품목의 «맞춘 날짜보다 앞» 전표는 제외해도 현재고가 그대로다(adjAnchorKeep) — bef = aft. */
	@Override public java.util.List<java.util.Map<String,Object>> selectStockChkList(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockChkList(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectStockChkLineAll(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockChkLineAll(p); }
	@Override public String selectStockChkStart(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockChkStart(p); }
	@Override public int selectStockChkPendCnt(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockChkPendCnt(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectProdChkOff(java.util.Map<String,Object> p) throws Exception { return mapper.selectProdChkOff(p); }
	@Override public java.util.List<String> selectStockChkWhole(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockChkWhole(p); }
	@Override public java.util.Map<String,Object> stockChkAct(String compCd, String userId, String ip, boolean admin, java.util.List<java.util.Map<String,Object>> items, String act, String memo) throws Exception {
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		java.util.List<java.util.Map<String,Object>> prods = new java.util.ArrayList<java.util.Map<String,Object>>();
		int done = 0, skip = 0, blocked = 0;
		if (items != null) for (java.util.Map<String,Object> it : items) {
			java.util.Map<String,Object> p = chkItemOf(compCd, it, act);                      // 전표·품목 찾기(근거번호·품목코드로 와도) — 못 찾으면 건너뜀
			if (p == null) { skip++; continue; }
			String gb = String.valueOf(p.get("refGb")); int seq = ((Integer) p.get("refSeq")).intValue(), prodSeq = ((Integer) p.get("prodSeq")).intValue();
			p.put("userId", userId); p.put("ip", ip); p.put("memo", memo);
			String cur = mapper.selectStockChkState(p); if (cur == null) cur = "";
			boolean wasX = "X".equals(cur.trim());
			if (!admin && ("X".equals(act) || wasX)) { blocked++; continue; }             // 재고가 바뀌는 처리는 관리자만 — 화면 값이 아니라 DB 의 상태로 막는다
			if ("U".equals(act) && cur.trim().isEmpty()) { skip++; continue; }              // 되돌릴 줄이 없다
			boolean stock = "X".equals(act) ? !wasX : wasX;                                  // 재고가 바뀌는 처리인가(제외하기 · 제외였던 줄을 확인/되돌리기)
			java.util.List<java.util.Map<String,Object>> bef = (stock || "X".equals(act)) ? mapper.selectStockChkProds(p) : null;
			if ("X".equals(act) && (bef == null || bef.isEmpty())) { skip++; continue; }    // 그 전표에 그 품목이 없다
			if ("U".equals(act)) mapper.deleteStockChk(p);
			else { p.put("state", act); mapper.upsertStockChk(p); }
			if (stock && bef != null) {
				java.util.Map<String,Object> sp = new java.util.HashMap<String,Object>(); sp.put("compCd", compCd); sp.put("prodSeq", null);
				mapper.syncStockChkLedger(sp);
				try { mapper.applyDayCloseSaleLedger(sp); } catch (Exception de) { LOGGER.error(" 일마감 대기 맞추기 WARN : " + de.getMessage()); }   // 제외를 풀어 Y 로 돌아온 판매 줄도 마감 안 된 날이면 대기(P)로 (2026-12-14)
				                                                 // 원장 줄 맞추기(빼기 · 되돌리기 · 지운 전표의 줄 되살리기/닫기)
				for (java.util.Map<String,Object> b : bef) {
					Object ps = b.get("prodSeq"); if (ps == null) continue;
					egovframework.konet.user.model.StockLedgerDTO led = new egovframework.konet.user.model.StockLedgerDTO();
					led.setCompCd(compCd); led.setProdSeq(Long.valueOf(String.valueOf(ps)));
					mapper.recalcStockMst(led);
				}
				java.util.Map<String,Object> aftMap = new java.util.HashMap<String,Object>();
				for (java.util.Map<String,Object> a : mapper.selectStockChkProds(p)) aftMap.put(String.valueOf(a.get("prodSeq")), a.get("curQty"));
				for (java.util.Map<String,Object> b : bef) {
					java.util.Map<String,Object> row = new java.util.HashMap<String,Object>();
					row.put("refGb", gb); row.put("refSeq", seq); row.put("prodCd", b.get("prodCd")); row.put("prodNm", b.get("prodNm"));
					row.put("bef", b.get("curQty")); row.put("aft", aftMap.get(String.valueOf(b.get("prodSeq"))));
					prods.add(row);
				}
			}
			done++;
		}
		res.put("done", done); res.put("skip", skip); res.put("blocked", blocked); res.put("prods", prods);
		return res;
	}
	/* 처리할 전표·품목 찾기 — {refGb, refSeq | refNo, prodSeq | prodCd} → {compCd, refGb, refSeq, prodSeq}, 못 찾으면 null.
	   · 전표 = 전표 키(refSeq) · 없으면 근거번호(refNo) : 「일자-번호#전표키」(지운 전표를 되살려 둔 줄)면 # 뒤가 키, 「일자-번호」면 살아 있는 전표를 찾는다
	     (2026-11-26 품목별재고현황 · 월별 출고현황의 줄에서 바로 처리 — 그 줄에는 근거번호뿐이다)
	   · 품목 = 품목번호(prodSeq) · 없으면 품목코드(prodCd → 그 전표의 품목에서 번호) · 둘 다 없으면 0(전표 전체). 확인(C)은 늘 전표 단위.
	   · 없는 전표(다른 회사 것 포함)·그 전표에 없는 품목은 null. stockChkAct · stockChkPre 가 같이 쓴다. */
	private java.util.Map<String,Object> chkItemOf(String compCd, java.util.Map<String,Object> it, String act) throws Exception {
		String gb = it.get("refGb") == null ? "" : String.valueOf(it.get("refGb")).trim();
		int seq = 0, prodSeq = 0;
		if (!"PURCH".equals(gb) && !"SALE".equals(gb)) return null;
		String rs = it.get("refSeq") == null ? "" : String.valueOf(it.get("refSeq")).trim();
		if (!rs.isEmpty()) { try { seq = (int) Math.round(Double.parseDouble(rs)); } catch (Exception e) { return null; } }
		else {
			String no = it.get("refNo") == null ? "" : String.valueOf(it.get("refNo")).trim();
			int hx = no.indexOf('#');
			if (no.isEmpty()) return null;
			if (hx >= 0) { try { seq = Integer.parseInt(no.substring(hx + 1).trim()); } catch (Exception e) { return null; } }
			else {
				java.util.Map<String,Object> q = new java.util.HashMap<String,Object>(); q.put("compCd", compCd); q.put("refGb", gb); q.put("refNo", no);
				Integer f = mapper.selectStockChkSeqByNo(q);
				if (f == null) return null;
				seq = f.intValue();
			}
		}
		try { if (it.get("prodSeq") != null && !String.valueOf(it.get("prodSeq")).trim().isEmpty()) prodSeq = (int) Math.round(Double.parseDouble(String.valueOf(it.get("prodSeq")))); } catch (Exception e) { return null; }
		String pcd = it.get("prodCd") == null ? "" : String.valueOf(it.get("prodCd")).trim();
		if (prodSeq < 0 || ("C".equals(act) && prodSeq != 0)) prodSeq = 0;               // 확인은 늘 전표 단위
		java.util.Map<String,Object> p = new java.util.HashMap<String,Object>();
		p.put("compCd", compCd); p.put("refGb", gb); p.put("refSeq", Integer.valueOf(seq)); p.put("prodSeq", Integer.valueOf(prodSeq));
		String live = mapper.selectStockChkLive(p);
		if (live == null || live.trim().isEmpty()) return null;                          // 없는 전표(다른 회사 것 포함)
		if (prodSeq == 0 && !pcd.isEmpty() && !"C".equals(act)) {                        // 품목코드로 온 것 — 그 전표의 품목에서 번호를 찾는다(없으면 건너뜀)
			int found = 0;
			for (java.util.Map<String,Object> a : mapper.selectStockChkProds(p)) {
				if (a.get("prodSeq") != null && pcd.equals(String.valueOf(a.get("prodCd")).trim())) { found = (int) Math.round(Double.parseDouble(String.valueOf(a.get("prodSeq")))); break; }
			}
			if (found <= 0) return null;
			p.put("prodSeq", Integer.valueOf(found));
		}
		return p;
	}
	/* 처리 전에 묻기 — «수정재고로 고정된 품목» 의 «고정 날짜보다 앞» 전표인가 (2026-11-26 사용자 「그럼 이전것 적용미적용 할려할때 메세지 뛰워야 겠네요」).
	   그런 품목은 재고 미적용·적용을 해도 현재고가 그대로다(adjAnchorKeep) — 화면이 먼저 알리고 [그래도 진행] 을 받게 한다.
	   응답 : total = 처리 대상 품목 수 · list = 그중 현재고에 영향이 없는 품목 [{prodCd, prodNm, trxDt(전표 일자), fixDt(고정한 재고수정 일자)}].
	   ★날짜는 «앞» 만 — 고정 날짜와 같은 날 전표는 현재고에 반영된다(조각과 같은 규칙 : TRX_DT >= 고정 날짜는 반영). 조회만 한다. */
	@Override public java.util.Map<String,Object> stockChkPre(String compCd, java.util.List<java.util.Map<String,Object>> items, String act) throws Exception {
		java.util.Map<String,Object> res = new java.util.HashMap<String,Object>();
		java.util.List<java.util.Map<String,Object>> list = new java.util.ArrayList<java.util.Map<String,Object>>();
		int total = 0;
		if (items != null) for (java.util.Map<String,Object> it : items) {
			java.util.Map<String,Object> p = chkItemOf(compCd, it, act);
			if (p == null) continue;
			for (java.util.Map<String,Object> a : mapper.selectStockChkAnchor(p)) {
				total++;
				String td = a.get("trxDt") == null ? "" : String.valueOf(a.get("trxDt")).replaceAll("[^0-9]", "");
				String fd = a.get("fixDt") == null ? "" : String.valueOf(a.get("fixDt")).replaceAll("[^0-9]", "");
				if (td.length() == 8 && fd.length() >= 8 && td.compareTo(fd.substring(0, 8)) < 0) list.add(a);
			}
		}
		res.put("total", total); res.put("list", list);
		return res;
	}
	@Override public int selectStockAdjReqPendCnt(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockAdjReqPendCnt(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectStockAdjReqMine(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockAdjReqMine(p); }
	@Override public int updateStockAdjReqSeen(java.util.Map<String,Object> p) throws Exception { return mapper.updateStockAdjReqSeen(p); }

	@Override public java.util.List<java.util.Map<String,Object>> selectStockFlowList(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockFlowList(p); }   // 재고흐름조회 (2026-11-19)
	@Override public java.util.List<java.util.Map<String,Object>> selectStockFlowLedger(java.util.Map<String,Object> p) throws Exception { return mapper.selectStockFlowLedger(p); }
	/* 대표이사 일정 (2026-11-19) */
	@Override public java.util.List<java.util.Map<String,Object>> selectCeoSchedList(java.util.Map<String,Object> p) throws Exception { return mapper.selectCeoSchedList(p); }
	@Override public java.util.Map<String,Object> selectCeoSched(java.util.Map<String,Object> p) throws Exception { return mapper.selectCeoSched(p); }
	@Override public int insertCeoSched(java.util.Map<String,Object> p) throws Exception { return mapper.insertCeoSched(p); }
	@Override public int updateCeoSched(java.util.Map<String,Object> p) throws Exception { return mapper.updateCeoSched(p); }
	@Override public int updateCeoSchedDone(java.util.Map<String,Object> p) throws Exception { return mapper.updateCeoSchedDone(p); }
	@Override public int deleteCeoSched(java.util.Map<String,Object> p) throws Exception { return mapper.deleteCeoSched(p); }
	@Override public java.util.List<java.util.Map<String,Object>> selectCeoSchedDelList(java.util.Map<String,Object> p) throws Exception { return mapper.selectCeoSchedDelList(p); }
	@Override public int restoreCeoSched(java.util.Map<String,Object> p) throws Exception { return mapper.restoreCeoSched(p); }
}
