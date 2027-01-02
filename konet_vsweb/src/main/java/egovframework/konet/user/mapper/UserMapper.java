package egovframework.konet.user.mapper;

import java.util.List;
import java.util.Map;

import org.apache.ibatis.annotations.Param;
import org.egovframe.rte.psl.dataaccess.mapper.Mapper;

import egovframework.konet.user.model.CompConDTO;
import egovframework.konet.user.model.CompMdDTO;
import egovframework.konet.user.model.PersignDTO;
import egovframework.konet.user.model.SjgnDTO;
import egovframework.konet.user.model.UserDTO;


@Mapper("UserMapper")
public interface UserMapper {

	// ===== 회사/계약/사용자 관리 (compcd.jsp) =====
	List<CompMdDTO> selCompCdList(CompMdDTO dto) throws Exception;
	String CompCdMstDupChk(CompMdDTO dto) throws Exception;
	int insertCompCdMst(CompMdDTO dto) throws Exception;
	int updateCompCdMst(CompMdDTO dto) throws Exception;
	/** 거래명세표 <공급자> 칸(업태·종목·계좌)만 고친다 — 이력 안 만든다 (2026-09-09) */
	int updateCompBizInfo(CompMdDTO dto) throws Exception;

	List<CompConDTO> selectCompContList(CompConDTO dto) throws Exception;
	List<CompConDTO> getCompContList(CompConDTO dto) throws Exception;
	String CompContDupChk(CompConDTO dto) throws Exception;
	int insertCompCont(CompConDTO dto) throws Exception;
	int updateCompCont(CompConDTO dto) throws Exception;

	List<java.util.Map<String,Object>> selectCommCodeList(java.util.Map<String,Object> param) throws Exception;

	// ===== 출고장(발주현황표) 업로드 저장 (TBL_SHIPOUT_MST) =====
	java.util.List<String> selectShipoutActiveShpoutDts(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;  // 이력마감 전 (납품일자+물류센터) 활성배치의 출고일자 — 재고연동용
	int markShipoutHistory(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	int deleteShipoutZone(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectShipoutZoneHist(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;   // 선택 출고장 이력(2026-12-25)
	int countShipoutZoneActive(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	int restoreShipoutZone(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	int updateShipoutZoneShpoutDt(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	int insertShipoutZoneLog(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;   // 출고장 변경 기록(2026-12-25)
	java.util.List<java.util.Map<String,Object>> selectShipoutZoneLog(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	java.util.List<String> selectShipoutDlvDtsDeleted(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;   // 삭제(D)한 출고장 줄의 납기일자 — 재고 원장 재동기화용(2026-09-23)   // 출고장(DC_CD+INWH)+출고일자 활성분 소프트 삭제(ACTION_YN='D')
	int getShipoutNextJobSeq(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	int insertShipoutMst(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	/* 대량 INSERT (2026-08-28) — 여러 행을 한 문장으로. 행마다 던지던 것이 업로드 병목이었다.
	   ★한 번에 40행까지만 — SQL Server 는 한 문장의 파라미터가 2,100개를 넘을 수 없다(행당 41개). */
	int insertShipoutMstBulk(java.util.List<egovframework.konet.user.model.ShipoutDTO> list) throws Exception;
	java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutMst(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutPrev(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutHistory(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutHistAll(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	/* 발주현황표 업로드 이력 — 출고현황이력조회 화면 (2026-07-25). 배치 단위 집계 + 배치 명세 */
	java.util.List<java.util.Map<String,Object>> selectSalesChart(egovframework.konet.user.model.ClosingDTO dto) throws Exception;        /* 매출 그래프 — 월별·출고장별 (2026-07-25) */
	java.util.List<java.util.Map<String,Object>> selectSalesChartDaily(egovframework.konet.user.model.ClosingDTO dto) throws Exception;   /* 매출 그래프 — 일자별. 월별과 따로 둔다 */
	java.util.List<java.util.Map<String,Object>> selectShipoutUploadHist(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectShipoutUploadDtl(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.ShipoutDTO> selectShipoutSrcFiles() throws Exception;   // 이미 업로드(반영)된 원본 파일명 목록 — 폴더 업로드 화면 '이미 반영' 표시용

	// ===== 매출(판매) 확정내역 — 출고장 제공 엑셀 업로드 저장 (TBL_SALES_MST) =====
	int markSalesHistory(egovframework.konet.user.model.SalesDTO dto) throws Exception;
	int getSalesNextJobSeq(egovframework.konet.user.model.SalesDTO dto) throws Exception;
	int insertSalesMst(egovframework.konet.user.model.SalesDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.SalesDTO> selectSalesMst(egovframework.konet.user.model.SalesDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.SalesDTO> selectSalesSrcFiles() throws Exception;

	// 출고장 정정(2026-07-27) — 잘못 저장된 DC_NM 을 바로잡는다. 옮겨갈 이름에 활성배치가 이미 있으면 막는다
	int countSalesDcConflict(egovframework.konet.user.model.SalesDTO dto) throws Exception;
	int updateSalesDcNm(egovframework.konet.user.model.SalesDTO dto) throws Exception;
	int mergeSalepriceFromSales(egovframework.konet.user.model.SalesDTO dto) throws Exception;   // 매출 엑셀 판매단가 → TBL_PROD_SALEPRICE_HST upsert (APPLY_DT=발주일자)

	// ===== 거래처 마스터 (TBL_VENDOR_MST) — TBL_BIZI_MST(사업장)와 별개 =====
	java.util.List<egovframework.konet.user.model.VendorDTO> selectVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectVendorTrxSum(egovframework.konet.user.model.VendorDTO dto) throws Exception;   // 최근 6개월 거래처별 매출·매입 합계 (거래처 팝업 정렬용)
	int vendorDupChk(egovframework.konet.user.model.VendorDTO dto) throws Exception;
	int insertVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception;
	int updateVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception;
	/** 거래처 이메일만 저장 — 거래명세서 [이메일발송] 창의 「저장」 (2026-09-09) */
	int updateVendorEmail(egovframework.konet.user.model.VendorDTO dto) throws Exception;
	int deleteVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception;   // 소프트 삭제(ACTION_YN='N')
	int mergeVendorMst(egovframework.konet.user.model.VendorDTO dto) throws Exception;    // 거래처리스트.xls 재업로드 upsert

	// ===== 사업장 분류 마스터 (TBL_BIZI_MST) =====
	java.util.List<egovframework.konet.user.model.BiziDTO> selectBiziMst() throws Exception;
	/** 사업장별 통상 출고장 이력(2026-09-16) — 대시보드1 이상 배지. 한 줄 = 사업장·출고장 낱알·날짜 수 */
	java.util.List<java.util.Map<String,Object>> selectBizZoneHist(egovframework.konet.user.model.ShipoutDTO dto) throws Exception;
	int insertBiziIfAbsent(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectBiziNoAddr(java.util.Map<String,Object> p) throws Exception;   // 주소 없는 사업장 — 업로드 결과창 (2026-09-16 P2-c)
	int updateBiziMst(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	int updateBiziParcel(egovframework.konet.user.model.BiziDTO dto) throws Exception; /* 택배 정보(주소·전화·운임)만 저장 (2026-08-06) */
	/* 사업장 공통 매칭코드 (2026-08-28) — 선택한 사업장들에 코드·명칭 일괄 지정 / 다음 자동채번 번호 */
	int updateBiziMatch(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	int biziMatchNextNo(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectParcelOutList(java.util.Map<String,Object> p) throws Exception; /* 택배출고관리 — 출고일자 직송 목록 (2026-08-06) */
	int deleteBiziMst(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	// ===== 거래처관리(사업장) CRUD — TBL_BIZI_MST =====
	java.util.List<egovframework.konet.user.model.BiziDTO> selectBiziList(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	int biziDupChk(egovframework.konet.user.model.BiziDTO dto) throws Exception;   // 코드 중복(활성) 체크
	int insertBizi(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	int updateBizi(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	int deleteBizi(egovframework.konet.user.model.BiziDTO dto) throws Exception;
	// ===== 수금 월 마감 스냅샷 — TBL_RECEIVE_MST 재활용 (2026-09-16). 수기 입력 메서드 12개(Receive*/Payment*)는 삭제 =====
	int deleteRcvSnapshot(java.util.Map<String,Object> p) throws Exception;                                       // 그 달 스냅샷 지우기(다시 확정)
	int insertRcvSnapshot(java.util.Map<String,Object> p) throws Exception;                                       // 거래처 한 줄(이월·매출·수금)
	java.util.List<java.util.Map<String,Object>> selectRcvSnapshot(java.util.Map<String,Object> p) throws Exception;   // rcvYm 비면 전체
	// ===== 정산 마감상태 — TBL_SETTLE_CLOSE_MST (수금/출금 공용) =====
	java.util.List<java.util.Map<String,Object>> selectSettleCloseList(egovframework.konet.user.model.SettleCloseDTO dto) throws Exception; // 확정된 달 목록
	int isSettleClosed(egovframework.konet.user.model.SettleCloseDTO dto) throws Exception;   // 확정(STATUS='Y') 여부 count
	egovframework.konet.user.model.SettleCloseDTO selectSettleClose(egovframework.konet.user.model.SettleCloseDTO dto) throws Exception; // 상태 조회(UI)
	int confirmSettleClose(egovframework.konet.user.model.SettleCloseDTO dto) throws Exception; // 확정(MERGE)
	int cancelSettleClose(egovframework.konet.user.model.SettleCloseDTO dto) throws Exception;  // 해제(STATUS='N')

	// ===== 상품마스터 (TBL_PROD_MST) =====
	java.util.List<egovframework.konet.user.model.ProdDTO> selectProdList(egovframework.konet.user.model.ProdDTO dto) throws Exception;
	java.util.Map<String,Object> countProdCd(egovframework.konet.user.model.ProdDTO dto) throws Exception;   // 상품코드 중복 확인(2026-09-07) — ALIVE/DELETED
	int insertProd(egovframework.konet.user.model.ProdDTO dto) throws Exception;
	int updateProd(egovframework.konet.user.model.ProdDTO dto) throws Exception;
	java.util.Map<String,Object> selectProdInPriceBySeq(egovframework.konet.user.model.ProdDTO dto) throws Exception;   // 고치기 전 입고단가(2026-09-21)
	int updateSubProdInPrice(java.util.Map<String,Object> p) throws Exception;                                           // 매칭 코드 중 상품으로 등록된 것의 입고단가 맞추기
	int deleteProd(egovframework.konet.user.model.ProdDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.ProdDTO> selectProdDeletedList(egovframework.konet.user.model.ProdDTO dto) throws Exception;   // 삭제한 상품(ACTION_YN='N') 목록
	int restoreProd(egovframework.konet.user.model.ProdDTO dto) throws Exception;
	/* ★거래중지 (2026-08-17) — 지울 수 없는 코드를 「앞으로 안 쓰는 코드」로 표시한다. */
	int stopProd(egovframework.konet.user.model.ProdDTO dto) throws Exception;
	int unstopProd(egovframework.konet.user.model.ProdDTO dto) throws Exception;
	/** 전표일자 기준으로 **중지된 코드만** 골라 준다(매입·판매 저장 관문). */
	java.util.List<egovframework.konet.user.model.ProdDTO> selectStoppedAmong(java.util.Map<String,Object> p) throws Exception;
	/** PROD_SEQ 하나가 거래중지인지 — 중지면 그 줄, 아니면 null (매칭코드 등록 관문, 2026-08-19). */
	egovframework.konet.user.model.ProdDTO selectProdStopById(java.util.Map<String,Object> p) throws Exception;
	int countProdRelated(egovframework.konet.user.model.ProdDTO dto) throws Exception;   // 연관(매입가/판매가/재고) 활성건수

	// ===== 매입가 이력 (TBL_PROD_INPRICE_HST) =====
	java.util.List<egovframework.konet.user.model.ProdInpriceDTO> selectInpriceList(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception;
	/** 정산실적 시점 단가(2026-09-16 P2-f) — 회사 전체 매입가 이력(품목·적용일·단가) */
	java.util.List<egovframework.konet.user.model.ProdInpriceDTO> selectInpriceHstAll(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception;
	int insertInprice(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception;
	int deleteInprice(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception;

	/* ===== 거래처별 품목 표기(교차참조) — TBL_PROD_XREF (2026-08-01) =====
	   코네트 품목은 하나, 거래처가 요청하는 코드·품명은 이 표에 N건. 가상코드를 만들지 않는다.
	   resolve* 는 업로드 배치의 PROD_SEQ 를 '한 문장에' 채운다(행마다 조회하지 않음). */
	java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectXrefList(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectUnmappedItems(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectXrefCandidates(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectXrefAudit(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;  // 매핑 점검 리포트
	java.util.List<egovframework.konet.user.model.ProdXrefDTO> selectXrefNames(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;  // 그 거래처로 나갈 때 쓸 품명(품목당 1건)
	/** ★넘긴 코드 중 <b>서브코드인 것</b>만 마스터코드와 함께 (2026-08-17 · 원천=TBL_EXT_ITEM_MST) — 매입을 서브코드로 잡는 것을 막는다. */
	java.util.List<egovframework.konet.user.model.ExtItemDTO> selectSubCodesAmong(java.util.Map<String,Object> param) throws Exception;
	int insertXref(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int updateXref(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int confirmXref(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int deleteXref(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int clearXrefMain(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	/* 잘못 연결한 매핑을 지우거나 고칠 때 — 그 코드로 이미 채워진 행을 되돌리기 위한 것들 */
	egovframework.konet.user.model.ProdXrefDTO selectXrefById(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	java.util.List<String> selectShipoutDatesByExtCd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	java.util.List<String> selectSalesDatesByExtCd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;    // 정산서 납품일자 — 그 코드(2026-09-13)
	java.util.List<String> selectSalesDatesByExtProd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;  // 정산서 납품일자 — 그 상품의 매칭·추가 코드
	java.util.List<String> selectShipoutDatesByExtProd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;  // 발주 납기일자 — 그 상품의 매칭·추가 코드 (2026-11-05 속도)
	int clearShipoutProdByExtCd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int clearSalesProdByExtCd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int resolveShipoutProd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;        // 1차 : XREF 매핑
	int resolveSalesProd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int resolveShipoutProdExt(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;     // 2차 : 통보품목 대장에 골라 둔 우리 상품코드
	int resolveSalesProdExt(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int resolveShipoutProdAdd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;     // 2.5차 : 추가 매칭코드(ADD_ITEM_CD, 2026-09-13)
	int resolveSalesProdAdd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int resolveShipoutProdDirect(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;  // 3차 : 코드 직결(거래처 코드 = 우리 코드)
	int resolveSalesProdDirect(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int resolveShipoutProdByCd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;   // 새 상품코드 하나만 — 등록 직후 지난 출고 붙이기 (2026-11-22)
	int resolveSalesProdByCd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	// 되돌려 붙이기 : 직결로 이미 붙은 행을 매칭코드의 주코드로 (2026-08-06 — 매칭코드를 늦게 등록한 과거분)
	int repointShipoutProdExt(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int repointSalesProdExt(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	int repointShipoutProdAdd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;    // 추가 매칭코드판 (2026-09-13)
	int repointSalesProdAdd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;
	java.util.List<String> selectShipoutDatesByProd(egovframework.konet.user.model.ProdXrefDTO dto) throws Exception;  // 소급 재고반영 대상 출고일자

	/* ===== 거래처 통보품목 — TBL_EXT_ITEM_MST (2026-08-01) =====
	   거래처가 미리 통보해 주는 코드·품명을 원문 그대로 받아 두는 접수대장.
	   ★매핑 표가 아니다(우리 품목과 잇는 방식은 추후 결정) — TBL_PROD_XREF 와 섞지 말 것. */
	java.util.List<egovframework.konet.user.model.ExtItemDTO> selectExtItemList(egovframework.konet.user.model.ExtItemDTO dto) throws Exception;
	int countExtItemCd(egovframework.konet.user.model.ExtItemDTO dto) throws Exception;   // (거래처+코드) 중복 확인
	egovframework.konet.user.model.ExtItemDTO selectExtCodeConflict(egovframework.konet.user.model.ExtItemDTO dto) throws Exception;  // 추가 매칭코드 겹침(2026-09-13)
	int insertExtItem(egovframework.konet.user.model.ExtItemDTO dto) throws Exception;
	int updateExtItem(egovframework.konet.user.model.ExtItemDTO dto) throws Exception;
	egovframework.konet.user.model.ExtItemDTO selectExtItemById(egovframework.konet.user.model.ExtItemDTO dto) throws Exception;  // 삭제 전 원본 확보(되돌리기용)
	int deleteExtItem(egovframework.konet.user.model.ExtItemDTO dto) throws Exception;
	int mergeExtItem(egovframework.konet.user.model.ExtItemDTO dto) throws Exception;     // 통보서 붙여넣기(있으면 갱신)
	int syncProdInPrice(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception;   // TBL_PROD_MST.IN_PRICE 동기화

	// ===== 판매가 이력 (TBL_PROD_SALEPRICE_HST) =====
	java.util.List<egovframework.konet.user.model.ProdSalepriceDTO> selectSalepriceList(egovframework.konet.user.model.ProdSalepriceDTO dto) throws Exception;
	int insertSaleprice(egovframework.konet.user.model.ProdSalepriceDTO dto) throws Exception;
	int deleteSaleprice(egovframework.konet.user.model.ProdSalepriceDTO dto) throws Exception;
	int syncProdSalePrice(egovframework.konet.user.model.ProdSalepriceDTO dto) throws Exception; // TBL_PROD_MST.SALE_PRICE/WHOLE_PRICE 동기화

	// ===== 재고 수불원장 / 현황 (TBL_STOCK_LEDGER / TBL_STOCK_MST) =====
	java.util.List<egovframework.konet.user.model.StockLedgerDTO> selectStockLedgerList(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectStockLedgerSalesExt(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;   // 정산서 출고의 서브코드별 수량 (2026-12-28)
	java.util.List<java.util.Map<String,Object>> selectStockLedgerInList(java.util.Map<String,Object> p) throws Exception;   // 월별 출고현황 하단 입고내역 — 출고(O)행 뺀 가벼운 원장 (2026-09-03 속도점검)
	java.util.List<egovframework.konet.user.model.StockLedgerDTO> selectInboundList(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception; // 입고내역(전체 입고 거래)
	int insertStockLedger(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;
	int deleteStockLedger(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;
	egovframework.konet.user.model.StockMstDTO selectStockMst(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;
	int recalcStockMst(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;      // 원장 누계로 현재고 재집계(MERGE)
	java.util.List<egovframework.konet.user.model.StockMstDTO> selectStockMstList(egovframework.konet.user.model.StockMstDTO dto) throws Exception; // 전체 현재고 목록(재고현황)
	java.util.List<egovframework.konet.user.model.StockMstDTO> selectStockQtyMap(egovframework.konet.user.model.StockMstDTO dto) throws Exception; // 코드별 재고만(출고현황표 대시보드용 — extQtys 없이 가볍게)
	java.util.List<java.util.Map<String,Object>> selectSettleNoPoDays(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectStockInByVendor(java.util.Map<String,Object> p) throws Exception;   // 월별 출고현황 「매입처별 보기」 (2026-12-03)
	java.util.List<java.util.Map<String,Object>> selectSettleGap(java.util.Map<String,Object> p) throws Exception;   // 정산서 누락 조회 (2026-11-24)   // 월별 출고현황 — 정산서만 있고 발주현황표 짝이 없는 날 (2026-11-24)
	java.util.List<java.util.Map<String,Object>> selectSettleGapDetail(java.util.Map<String,Object> p) throws Exception;   // 정산서 누락 조회 — 윗줄 클릭 시 아래 원본 줄 (2026-12-15)
	java.util.List<java.util.Map<String,Object>> selectStockOutByMonth(java.util.Map<String,Object> p) throws Exception;   // 출고재고현황 — 년월×품목 출고량 (2026-09-03)
	java.util.List<java.util.Map<String,Object>> selectStockOutSrcDays(java.util.Map<String,Object> p) throws Exception;   // 출고재고현황 — 월별 정산서/발주 원천 일수 (2026-09-03)
	java.util.List<java.util.Map<String,Object>> selectStockOutDetail(java.util.Map<String,Object> p) throws Exception;    // 출고재고현황 하단 — 납기일자별 출고내역 (2026-09-03)
	// (A) 출고(SHIPOUT)→원장 자동연동
	java.util.List<String> selectShipoutDtsByDlvDt(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;  // 납품일자 D 의 발주행이 나간 출고일자들 (2026-09-03)
	int deleteShipoutLedger(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;  // 특정 출고일자 SHIPOUT 파생 O행 삭제
	int deleteShipoutLedgerAll(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;  // 재집계 시작 때 SHIPOUT 파생행 전부 삭제(마감월 제외) — 원장 키 납기일자 전환(2026-09-03)
	int insertShipoutLedger(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;  // 특정 출고일자 활성 SHIPOUT → O행 생성
	int recalcStockMstAll(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;    // 전체 품목 현재고 재집계
	int zeroOrphanStockMst(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;  // 원장에서 사라진 품목의 캐시 0으로
	java.util.List<String> selectShipoutDates() throws Exception;                                 // 활성 SHIPOUT의 출고일자 목록(전체 재집계용)
	// ===== 출고 일마감 (2026-12-14) — TBL_DAY_CLOSE · 시작일부터는 마감된 날의 출고만 재고 원장에 들어간다 =====
	int ensureDayCloseTable(java.util.Map<String,Object> p) throws Exception;                     // 표가 없으면 만든다
	String selectDayCloseFrom() throws Exception;                                                 // 시작일(8자리)
	int countDayClose(java.util.Map<String,Object> p) throws Exception;                           // 그 날짜가 마감돼 있나
	int insertDayClose(java.util.Map<String,Object> p) throws Exception;
	int cancelDayClose(java.util.Map<String,Object> p) throws Exception;
	int applyDayCloseSaleLedger(java.util.Map<String,Object> p) throws Exception;                 // 판매전표 원장 줄 Y↔P(마감 대기) 맞추기
	java.util.List<java.util.Map<String,Object>> selectDayCloseList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<String> selectDayCloseDlvDates(java.util.Map<String,Object> p) throws Exception;   // 그 출고일자의 발주 줄이 걸친 납기일자들
	java.util.List<java.util.Map<String,Object>> selectDayCloseEvid(java.util.Map<String,Object> p) throws Exception;     // 차이 줄의 근거(발주현황표·정산서 원본 줄)
	java.util.List<java.util.Map<String,Object>> selectDayCloseDetail(java.util.Map<String,Object> p) throws Exception;   // 날짜 줄 상세(원천·품목별 + 원장)
	java.util.List<String> selectClosedYmList() throws Exception;                               // 마감 확정월(YYYYMM) 목록

	// ===== 마감(매출/매입/마진) 집계 — 출고(TBL_SHIPOUT_MST) × 단가이력/마스터 =====
	java.util.List<egovframework.konet.user.model.ClosingDTO> selectClosing(egovframework.konet.user.model.ClosingDTO dto) throws Exception;
	/* 출고미상 — 정산서에는 있는데 출고 자료에 짝이 없는 행(마감에서 통째로 빠지는 금액) */
	java.util.List<egovframework.konet.user.model.ClosingDTO> selectClosingUnmatched(egovframework.konet.user.model.ClosingDTO dto) throws Exception;
	// ===== 재고마감 집계 — TBL_STOCK_LEDGER (기초+입고-출고±조정=기말) =====
	java.util.List<egovframework.konet.user.model.StockClosingDTO> selectStockClosing(egovframework.konet.user.model.StockClosingDTO dto) throws Exception;
	// ===== 입고(매입)마감 집계 — TBL_STOCK_LEDGER 당월 입고(IO_GB='I') =====
	java.util.List<egovframework.konet.user.model.StockClosingDTO> selectInboundClosing(egovframework.konet.user.model.StockClosingDTO dto) throws Exception;

	// ===== 마감 확정/잠금/이월 — TBL_CLOSING_MST / TBL_CLOSING_STOCK =====
	egovframework.konet.user.model.ClosingMstDTO selectClosingMst(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception; // 헤더 조회(없으면 null)
	java.util.List<egovframework.konet.user.model.ClosingMstDTO> selectClosingMstList(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception; // 월별 마감 이력 목록

	// ===== 택배 「출력됨」 서버 저장 · 출고장 표 (2026-09-16 P3) =====
	java.util.List<java.util.Map<String,Object>> selectParcelPrintList(java.util.Map<String,Object> p) throws Exception;   // compCd·frDt·toDt
	int upsertParcelPrint(java.util.Map<String,Object> p) throws Exception;                                                // 한 줄 MERGE
	java.util.List<java.util.Map<String,Object>> selectDcList(java.util.Map<String,Object> p) throws Exception;            // TBL_DC_MST
	int updateDcWh(java.util.Map<String,Object> p) throws Exception;                                                    // 출고장 → 창고(2단계)
	java.util.List<egovframework.konet.user.model.StockClosingDTO> selectStockClosingByWh(egovframework.konet.user.model.StockClosingDTO dto) throws Exception;   // 마감 스냅샷 품목 × 창고

	// ===== 창고 (2026-09-16 P3 1단계) — TBL_WH_MST · 원장 WH_CD · 창고 이동(REF_GB='MOVE') =====
	java.util.List<java.util.Map<String,Object>> selectWhList(java.util.Map<String,Object> p) throws Exception;          // compCd·useOnly
	int upsertWhMst(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectWhSiteMap(java.util.Map<String,Object> p) throws Exception;   // 창고의 사업장·본사 여부 (2026-12-16) — 칸이 없으면 오류(서비스가 감싼다)
	int updateWhSite(java.util.Map<String,Object> p) throws Exception;
	int clearWhDefault(java.util.Map<String,Object> p) throws Exception;                                             // 기본창고는 하나 — 나머지 N
	java.util.List<java.util.Map<String,Object>> selectWhQtyMap(java.util.Map<String,Object> p) throws Exception;        // 창고별 현재고 합(창고 관리 표시용)
	java.util.List<java.util.Map<String,Object>> selectStockByWh(egovframework.konet.user.model.StockMstDTO dto) throws Exception;   // 품목 × 창고 현재고
	int insertStockMoveLedger(java.util.Map<String,Object> p) throws Exception;                                      // 이동 = A 행 한 쌍(2행)
	java.util.List<java.util.Map<String,Object>> selectStockMoveList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectStockMoveBoard(java.util.Map<String,Object> p) throws Exception;   // 업무 알림판 창고이동 (2026-12-21)
	java.util.List<java.util.Map<String,Object>> selectWhInList(java.util.Map<String,Object> p) throws Exception;   // 창고별 입고현황 (2026-12-17)
	java.util.List<java.util.Map<String,Object>> selectWhStockHist(java.util.Map<String,Object> p) throws Exception;      /* 창고별 재고현황 일자별 입·출고 (2026-12-16) */
	java.util.List<java.util.Map<String,Object>> selectWhStockHistBal(java.util.Map<String,Object> p) throws Exception;
	java.util.List<String> selectWhStockHistClosed(java.util.Map<String,Object> p) throws Exception;
	int cancelStockMove(java.util.Map<String,Object> p) throws Exception;

	// ===== 비용 (2026-09-16 P2-e) — TBL_EXPENSE_ITEM(항목) · TBL_EXPENSE_TRX(달×항목 수기) · 직송 택배 운임 자동 =====
	java.util.List<java.util.Map<String,Object>> selectExpenseItem(java.util.Map<String,Object> p) throws Exception;
	int upsertExpenseItem(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectExpenseTrx(java.util.Map<String,Object> p) throws Exception;     // compCd·expYm
	int upsertExpenseTrx(java.util.Map<String,Object> p) throws Exception;                                             // 달×항목 MERGE
	// 비용 내역 (2026-09-17) — TBL_EXPENSE_DTL. 내역 저장 뒤 syncExpenseTrxFromDtl 로 달×항목 금액을 내역 합계로 굳힌다
	java.util.List<java.util.Map<String,Object>> selectExpenseDtl(java.util.Map<String,Object> p) throws Exception;
	int insertExpenseDtl(java.util.Map<String,Object> p) throws Exception;
	int updateExpenseDtl(java.util.Map<String,Object> p) throws Exception;
	int deleteExpenseDtl(java.util.Map<String,Object> p) throws Exception;
	int syncExpenseTrxFromDtl(java.util.Map<String,Object> p) throws Exception;
	// DC 발주 (2026-09-17) — TBL_SHIPOUT_MST PROD_KIND='DC'. 납기현황관리에서만 빠지고 재고·정산서 대사에는 들어간다
	java.util.Map<String,Object> selectProdVendorOfItem(java.util.Map<String,Object> p) throws Exception;   // 품목(주·서브코드)의 상품 마스터 매입처 — DC 발주 저장 때 채운다(2026-09-21)
	int markDcPoReplace(java.util.Map<String,Object> p) throws Exception;
	/* 토더 발주 등록 (2026-09-21) — PROD_KIND='TD' */
	int markTdPoReplace(java.util.Map<String,Object> p) throws Exception;
	int deleteTdPo(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectTdPoList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectTdPoMap(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectTdCodeExist(java.util.Map<String,Object> p) throws Exception;   // 2026-09-22 마스터에 있는 코드만
	java.util.List<String> selectTdPoDatesByName(java.util.Map<String,Object> p) throws Exception;                        // 2026-09-22 코드 수정 — 다시 맞출 날짜
	int updateTdPoBizByName(java.util.Map<String,Object> p) throws Exception;                                             // 2026-09-22 저장 뒤 사업장코드 수정
	int updateTdPoItemByName(java.util.Map<String,Object> p) throws Exception;                                            // 2026-09-22 저장 뒤 품목코드 수정
	int updateTdPoPrice(java.util.Map<String,Object> p) throws Exception;                                                 // 2026-09-22 토더 = 매출 — 판매가(부가세 포함)
	/* 대상 발주 등록 (2026-10-02) — 토더와 같은 종류(TD), 출고장 DAESANG */
	java.util.List<java.util.Map<String,Object>> selectDsPoList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectDsPoMap(java.util.Map<String,Object> p) throws Exception;
	int updateDsPoExtra(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectDsPoRowFull(java.util.Map<String,Object> p) throws Exception;
	int closeDsPo(java.util.Map<String,Object> p) throws Exception;
	int selectDsPoDup(java.util.Map<String,Object> p) throws Exception;
	int updateDsPoFee(java.util.Map<String,Object> p) throws Exception;
	int updateDsPoInfo(java.util.Map<String,Object> p) throws Exception;   // 배송 정보·제품명 제자리에서   // 택배비만 제자리에서
	java.util.List<java.util.Map<String,Object>> selectDsPriceList(java.util.Map<String,Object> p) throws Exception;   // 2026-10-27 대상 단가표
	int mergeDsPrice(java.util.Map<String,Object> p) throws Exception;
	int deleteDsPrice(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectDsRounds(java.util.Map<String,Object> p) throws Exception;      // 2026-10-27 차수 목록
	java.util.List<java.util.Map<String,Object>> selectDsPoHist(java.util.Map<String,Object> p) throws Exception;      // 2026-10-27 이력(N·D)
	java.util.Map<String,Object> selectDsPoHistRow(java.util.Map<String,Object> p) throws Exception;
	int restoreDsPo(java.util.Map<String,Object> p) throws Exception;
	int deleteDsFeeRows(java.util.Map<String,Object> p) throws Exception;   // 2026-10-27 대상 택배비(로젠) 줄
	int updateDsFeeProd(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectTdPoRow(java.util.Map<String,Object> p) throws Exception;                          // 2026-09-22 반품 = 수정 — 고치기 전 값
	int updateTdPoRow(java.util.Map<String,Object> p) throws Exception;                                                   // 2026-09-22 반품 = 수정 — 수량·판매가
	/* 동원홈푸드 등록 (2026-10-29) — 토더와 같은 틀, 출고장 DONGWON. 열쇠 = (주문번호, 순번, 상품명) */
	int markDwPoReplace(java.util.Map<String,Object> p) throws Exception;
	int deleteDwPo(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectDwPoList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectDwPoMap(java.util.Map<String,Object> p) throws Exception;              // biz·item·dwcd·price 네 갈래
	java.util.List<String> selectDwPoDatesByName(java.util.Map<String,Object> p) throws Exception;
	int updateDwPoBizByName(java.util.Map<String,Object> p) throws Exception;
	int updateDwPoItemByName(java.util.Map<String,Object> p) throws Exception;
	int updateDwPoExtra(java.util.Map<String,Object> p) throws Exception;                                                 // 판매가 · 동원 상품코드 · 받는 곳
	java.util.Map<String,Object> selectDwPoRow(java.util.Map<String,Object> p) throws Exception;
	int updateDwPoRow(java.util.Map<String,Object> p) throws Exception;
	// 견적서 관리 (2026-09-17) — TBL_QUOTE_MST/DTL
	java.util.List<java.util.Map<String,Object>> selectQuoteList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectQuoteDtl(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectQuoteFile(java.util.Map<String,Object> p) throws Exception;
	int markQuoteReplace(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectQuoteByDoc(java.util.Map<String,Object> p) throws Exception;   // 같은 문서번호 활성 건(없으면 null)
	java.util.Map<String,Object> selectQuoteMst(java.util.Map<String,Object> p) throws Exception;     // 한 건 머리(작성·인쇄, 2026-09-17)
	int selectQuoteNoCnt(java.util.Map<String,Object> p) throws Exception;                            // 문서번호 머리로 시작하는 건수
	java.util.List<java.util.Map<String,Object>> selectQuoteNames(java.util.Map<String,Object> p) throws Exception;   // 쌓인 담당자·수신 이름
	java.util.List<java.util.Map<String,Object>> selectQuoteCompare(java.util.Map<String,Object> p) throws Exception;   // 비교분석 — compCd · seqs(List)
	java.util.List<java.util.Map<String,Object>> selectQuoteHistDocs(java.util.Map<String,Object> p) throws Exception;    // 자동연계 견적 작성 (2026-11-18) — 최근 견적서 머리 + CALC_JSON
	java.util.List<java.util.Map<String,Object>> selectQuoteHistLines(java.util.Map<String,Object> p) throws Exception;   // 〃 — 그 견적서들의 품목 줄
	int insertQuoteMst(java.util.Map<String,Object> p) throws Exception;
	/* 견적서 판(개정) 이력 (2026-10-01) — 문서번호 = 담당자별·날짜별 -NN, 제출완료 뒤 변경은 새 판 */
	int selectQuoteMaxRev(java.util.Map<String,Object> p) throws Exception;                          // (회사·DOC_BASE·담당자) 최대 판 번호
	int updateQuoteLatest(java.util.Map<String,Object> p) throws Exception;                          // LATEST_YN 바꾸기
	java.util.List<java.util.Map<String,Object>> selectQuoteRevHist(java.util.Map<String,Object> p) throws Exception;   // 개정 사슬(변경 이력)
	int insertQuoteDtl(java.util.Map<String,Object> p) throws Exception;
	int deleteQuote(java.util.Map<String,Object> p) throws Exception;
	int deleteDcPo(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectDcPoList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectDcPoDelList(java.util.Map<String,Object> p) throws Exception;   // DC 발주 삭제·대체 이력(2026-10-07)
	java.util.List<java.util.Map<String,Object>> selectDcPoBySeqs(java.util.Map<String,Object> p) throws Exception;    // 복구할 줄 확인(2026-10-07)
	int restoreDcPo(java.util.Map<String,Object> p) throws Exception;                                                  // 복구(2026-10-07)
	java.util.Map<String,Object> selectParcelFeeAuto(java.util.Map<String,Object> p) throws Exception;                // {cnt, amt} — 직송 출고 × 사업장 운임(없으면 feeDef)
	int isClosedYm(@Param("closeYm") String closeYm, @Param("compCd") String compCd) throws Exception;   // ★compCd 를 시그니처에 둔다 — 인터셉터가 못 넣어도 ParamMap 에 키가 있어 #{compCd} 가 안 터진다(fail-open)
	int updateClosingMst(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception; // 확정 UPDATE(있으면)
	int insertClosingMst(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception; // 확정 INSERT(없으면)
	int cancelClosingMst(egovframework.konet.user.model.ClosingMstDTO dto) throws Exception; // 확정 해제(ACTION_YN='N')
	int deleteClosingStock(@Param("closeYm") String closeYm, @Param("compCd") String compCd) throws Exception; // 재고 스냅샷 삭제 — compCd 는 위와 같은 이유
	int insertClosingStock(egovframework.konet.user.model.StockClosingDTO dto) throws Exception; // 재고 스냅샷 1건

	// ===== 공통코드 관리 (codecd.jsp) =====
	List<egovframework.konet.user.model.CodeMdDTO> codeMstList(egovframework.konet.user.model.CodeMdDTO dto) throws Exception;
	String codeMstDupChk(egovframework.konet.user.model.CodeMdDTO dto) throws Exception;
	int insertCodeMst(egovframework.konet.user.model.CodeMdDTO dto) throws Exception;
	int updateCodeMst(egovframework.konet.user.model.CodeMdDTO dto) throws Exception;
	List<egovframework.konet.user.model.CodeMdDTO> codeDtlList(egovframework.konet.user.model.CodeMdDTO dto) throws Exception;
	String codeDtlDupChk(egovframework.konet.user.model.CodeMdDTO dto) throws Exception;
	int insertCodeDtl(egovframework.konet.user.model.CodeMdDTO dto) throws Exception;
	int updateCodeDtl(egovframework.konet.user.model.CodeMdDTO dto) throws Exception;

	List<UserDTO> compUserList(UserDTO dto) throws Exception;
	int insertCompUser(UserDTO dto) throws Exception;
	int updateCompUser(UserDTO dto) throws Exception;
	String CompUserDupChk(UserDTO dto) throws Exception;
	String CompUseridDupChk(UserDTO dto) throws Exception;

	UserDTO userLoginCheck(UserDTO dto) throws Exception;

	/** KOLGSDB 로그인: COMP_CD + USER_ID 로 최신 활성 사용자 1건 조회 */
	UserDTO compLoginCheck(UserDTO dto) throws Exception;

	/** KOLGSDB 비밀번호 변경/초기화용 현재 정보 조회 */
	UserDTO compUserInfo(UserDTO dto) throws Exception;
	/** 로그인 중인 사람의 사용여부(활성 최근 1줄 · 빈 값=Y · 줄 없으면 null) — LoginCheckFilter (2026-12-08) */
	String selectUserUseYn(java.util.Map<String,Object> p) throws Exception;

	/** KOLGSDB 비밀번호 갱신 (변경/초기화 공용) */
	int compPwdUpdate(UserDTO dto) throws Exception;

	UserDTO userInfo(UserDTO dto) throws Exception;

	boolean userPwdReset(UserDTO dto) throws Exception;

	boolean userPwdChange(UserDTO dto) throws Exception;

	/** 약관 본문 조회 (T_SIGN_MST) — termsGb 별 */
	List<SjgnDTO> getSignList(Map<String, Object> map) throws Exception;

	/** termsGb 의 가장 최신(MAX TERMS_SEQ) USE_YN='Y' 약관 SEQ — 동의이력 INSERT 시 어느 버전에 동의했는지 기록용 */
	String selectLatestTermsSeq(String termsGb) throws Exception;

	/** 동의이력 INSERT (T_PERSIGN_TRAN) — 회원가입 시 termsGb 1/2/3 각 1건씩 호출 */
	int insertPersign(PersignDTO dto) throws Exception;

	/* ===== 매입등록 (TBL_PURCHASE_MST / DTL) — 2026-07-25 ===== */
	java.util.List<egovframework.konet.user.model.PurchaseDTO> selectPurchaseList(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPurchaseHistByProd(java.util.Map<String,Object> p) throws Exception;   // 품목 매입이력 — 그 품목이 든 매입전표 줄 전부 (2026-11-05)
	java.util.List<egovframework.konet.user.model.PurchaseDtlDTO> selectPurchaseDtl(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectSubStockList(java.util.Map<String,Object> p) throws Exception;   // 서브코드 재고 정리 ① 재고가 남은 서브코드 (2026-09-13)
	java.util.List<java.util.Map<String,Object>> selectSubPurchList(java.util.Map<String,Object> p) throws Exception;   // 서브코드 재고 정리 ② 서브코드로 잡힌 매입 줄 (2026-09-13)
	String selectPurchaseNextNo(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	int insertPurchaseMst(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	int updatePurchaseMst(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	int deletePurchaseMst(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	int deletePurchaseDtlAll(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	int countPurchaseNoDup(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;   // 수정 시 바꾼 날짜에 같은 번호가 있나 (2026-11-16)
	int insertPurchaseDtl(egovframework.konet.user.model.PurchaseDtlDTO dto) throws Exception;
	int deletePurchaseLedger(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectSalesTrxAdjAfter(java.util.Map<String,Object> p) throws Exception;   // 판매전표 뒤에 재고조정을 한 품목 (2026-11-25 삭제·수정 경고)
	java.util.List<java.util.Map<String,Object>> selectStockAdjDrift(java.util.Map<String,Object> p) throws Exception;      // 재고조정으로 맞춘 재고가 그 뒤 어긋난 품목 (2026-11-25 재고 일괄조정 목록 「변동」)
	java.util.List<java.util.Map<String,Object>> selectPurchaseDelList(java.util.Map<String,Object> p) throws Exception;    // 지운 매입전표 목록 (2026-11-25 매입등록 [🗑 삭제 전표])
	java.util.Map<String,Object> selectPurchaseDelInfo(java.util.Map<String,Object> p) throws Exception;                // 지운 매입전표 되살리기 (2026-11-25) — 머리·번호 겹침·닮은 전표
	java.util.List<java.util.Map<String,Object>> selectPurchaseDelLines(java.util.Map<String,Object> p) throws Exception;   // 지울 때 살아 있던 줄 + 지운 뒤 재고조정
	int restorePurchaseMst(java.util.Map<String,Object> p) throws Exception;
	int restorePurchaseDtlLast(java.util.Map<String,Object> p) throws Exception;
	int recalcPurchaseMstTotal(java.util.Map<String,Object> p) throws Exception;   // 품목 일부만 되살렸을 때 머리 합계 다시 (2026-11-25)
	java.util.List<java.util.Map<String,Object>> selectSalesTrxDelList(java.util.Map<String,Object> p) throws Exception;    // 지운 판매전표 목록 (2026-11-25 판매등록 [🗑 삭제 전표])
	java.util.Map<String,Object> selectSalesTrxDelInfo(java.util.Map<String,Object> p) throws Exception;                // 지운 판매전표 되살리기 — 머리·번호 겹침·닮은 전표
	java.util.List<java.util.Map<String,Object>> selectSalesTrxDelLines(java.util.Map<String,Object> p) throws Exception;   // 지울 때 살아 있던 줄 + 지운 뒤 재고조정
	int restoreSalesTrxMst(java.util.Map<String,Object> p) throws Exception;
	int restoreSalesTrxDtlLast(java.util.Map<String,Object> p) throws Exception;
	int recalcSalesTrxMstTotal(java.util.Map<String,Object> p) throws Exception;   // 품목 일부만 되살렸을 때 머리 합계 다시 (2026-11-25)
	java.util.List<java.util.Map<String,Object>> selectProdDelSales(java.util.Map<String,Object> p) throws Exception;   // 한 품목의 지운 판매전표 출고 줄 (2026-11-25 수불 내역 「삭제된 출고」)
	java.util.List<java.util.Map<String,Object>> selectProdDelPurch(java.util.Map<String,Object> p) throws Exception;   // 한 품목의 지운 매입전표 입고 줄 (2026-11-25 수불 내역 「삭제된 입고」)
	java.util.List<java.util.Map<String,Object>> selectPurchaseAdjAfter(java.util.Map<String,Object> p) throws Exception;   // 전표 뒤에 재고조정을 한 품목 (2026-11-25 삭제·수정 경고)
	java.util.List<java.util.Map<String,Object>> selectAdjFixAfter(java.util.Map<String,Object> p) throws Exception;   // 수정재고가 고정된 품목 중 맞춘 날짜가 전표 날짜보다 뒤인 것 (2026-11-25 저장 안내)
	egovframework.konet.user.model.PurchaseDtlDTO selectVendorLastPrice(egovframework.konet.user.model.PurchaseDtlDTO dto) throws Exception;   // 단가 + 이전 비고(2026-09-13)
	java.util.List<egovframework.konet.user.model.PurchaseDtlDTO> selectPurchasePriceHist(egovframework.konet.user.model.PurchaseDtlDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPurchaseLedger(egovframework.konet.user.model.PurchaseDTO dto) throws Exception;
	/* ===== 수금/지급 등록 (TBL_SETTLE_TRX) — 2026-07-25 ===== */
	java.util.List<egovframework.konet.user.model.SettleTrxDTO> selectSettleList(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception;
	String selectSettleNextNo(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception;
	int insertSettleTrx(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception;
	int updateSettleTrx(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception;
	int deleteSettleTrx(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectCustLedger(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectCustBalance(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception;   /* 거래처별 받을금액/지급할금액 — 전 거래처 × 월 (2026-07-26) */
	java.util.List<java.util.Map<String,Object>> selectCustDayDetail(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception; /* 위 화면 하단 — 한 거래처의 특정일자 하루 건별 내역(출고·매입·입금·출금) (2026-07-27) */
	java.util.List<java.util.Map<String,Object>> selectDayBook(egovframework.konet.user.model.SettleTrxDTO dto) throws Exception;       /* 일계장 — 하루치 거래처별 매출·매입·수금·지급 (2026-07-26) */
	/* 종합실적 (2026-11-11) — 전표 낱줄 + 시작일 이전 사원별 누계 · 지출 월/일 · 담당사원 목록. 화면이 접는다 */
	java.util.List<java.util.Map<String,Object>> selectPerfRows(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPerfExpenseM(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPerfExpenseD(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPerfMgrList(java.util.Map<String,Object> p) throws Exception;

	/* ===== 판매등록 (TBL_SALES_TRX_MST/DTL) — 2026-07-25. 매입등록과 대칭 ===== */
	java.util.List<egovframework.konet.user.model.SalesTrxDTO> selectSalesTrxList(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.SalesTrxDtlDTO> selectSalesTrxDtl(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectSalesHistByProd(java.util.Map<String,Object> p) throws Exception;   // 품목 판매이력 — 그 품목이 든 판매전표 줄 전부 (2026-11-05)
	String selectSalesTrxNextNo(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	int insertSalesTrxMst(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	int updateSalesTrxMst(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	int deleteSalesTrxMst(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	int deleteSalesTrxDtlAll(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	int countSalesTrxNoDup(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectSalesTrxEditHist(java.util.Map<String,Object> p) throws Exception;   // 수정이력 (2026-11-16)
	java.util.List<java.util.Map<String,Object>> selectSalesTrxHistLines(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPurchaseEditHist(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPurchaseHistLines(java.util.Map<String,Object> p) throws Exception;   // 수정 시 바꾼 날짜에 같은 번호가 있나 (2026-11-16)
	int insertSalesTrxDtl(egovframework.konet.user.model.SalesTrxDtlDTO dto) throws Exception;
	int deleteSalesTrxLedger(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	/** 거래명세서 공유 — 공개 주소 토큰 발급(처음 한 번) + 보낸 횟수 (2026-09-09) */
	int updateSalesTrxShare(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	egovframework.konet.user.model.SalesTrxDtlDTO selectCustLastPrice(egovframework.konet.user.model.SalesTrxDtlDTO dto) throws Exception;   // 단가 + 이전 비고(2026-09-13)
	java.util.List<egovframework.konet.user.model.SalesTrxDtlDTO> selectSalesPriceHist(egovframework.konet.user.model.SalesTrxDtlDTO dto) throws Exception;
	/** 매출내역 화면에 얹을 판매전표 명세 — 정산서 행과 같은 모양으로 돌아온다 */
	java.util.List<String> selectSalesProdOfItem(java.util.Map<String,Object> p) throws Exception;   // 매출내역 검색 — 친 코드와 같은 정산서 품목코드의 주코드 (2026-12-31)
	java.util.List<java.util.Map<String,Object>> selectSalesImpBoard(java.util.Map<String,Object> p) throws Exception;   // 발주현황표 대비 정산서 한눈 표 (2027-01-02)
	java.util.List<java.util.Map<String,Object>> selectSalesImpHist(java.util.Map<String,Object> p) throws Exception;   // 정산실적 가져온 이력 (2027-01-02)
	java.util.List<java.util.Map<String,Object>> selectSalesFindRange(java.util.Map<String,Object> p) throws Exception;   // 매출내역 — 검색어가 있는 날짜 범위 (2026-12-31)
	java.util.List<java.util.Map<String,Object>> selectSalesTrxHist(egovframework.konet.user.model.SalesTrxDTO dto) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectSalesLedger(java.util.Map<String,Object> p) throws Exception;   // 거래처 매출장·마감장(2026-10-07)
	java.util.List<java.util.Map<String,Object>> selectSalesReturnList(java.util.Map<String,Object> p) throws Exception;   // 반품내역(2026-11-18) — 정산서·판매전표·거래처 발주의 반품 줄
	java.util.List<java.util.Map<String,Object>> selectSalesReturnBase(java.util.Map<String,Object> p) throws Exception;   // 반품율의 분모 — 같은 기간·원천의 반품 전 판매액(2026-11-18)
	java.util.List<java.util.Map<String,Object>> selectPurchReturnList(java.util.Map<String,Object> p) throws Exception;   // 매입 반품내역(2026-11-18) — 매입전표의 반품 줄
	java.util.List<java.util.Map<String,Object>> selectPurchReturnBase(java.util.Map<String,Object> p) throws Exception;   // 매입 반품율의 분모 — 같은 기간 매입액(2026-11-18)

	/* ===== 납품분 / 납품분 제외 — 2026-07-31. DDL: sql/sales_dlv_excl_ddl.sql ===== */
	java.util.List<egovframework.konet.user.model.SalesDlvDTO> selectSalesDlvList(egovframework.konet.user.model.SalesDlvDTO dto) throws Exception;
	/** 매입분 — 그 매입처에서 사 온 품목(매입전표 + 매입단가이력). 제외는 같은 표의 GB='P' */
	java.util.List<egovframework.konet.user.model.SalesDlvDTO> selectPurchDlvList(egovframework.konet.user.model.SalesDlvDTO dto) throws Exception;
	java.util.List<egovframework.konet.user.model.SalesDlvDTO> selectSalesDlvExclList(egovframework.konet.user.model.SalesDlvDTO dto) throws Exception;
	int updateSalesDlvExcl(egovframework.konet.user.model.SalesDlvDTO dto) throws Exception;
	int insertSalesDlvExcl(egovframework.konet.user.model.SalesDlvDTO dto) throws Exception;

	/* ── 재고 일괄조정 (2026-08-19) ───────────────────────────────────── */
	java.util.List<egovframework.konet.user.model.StockMstDTO>
	    selectStockAdjList(egovframework.konet.user.model.StockMstDTO dto) throws Exception;
	int insertStockAdjHis(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception;
	int updateStockAdjFrz(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception;   // 수정재고 고정값 남기기 (2026-11-25) — 조정 저장 직후
	java.util.List<egovframework.konet.user.model.StockAdjHisDTO>
	    selectStockAdjHisList(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception;
	int cancelStockAdjBatchLedger(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception;
	int cancelStockAdjBatch(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception;
	int cancelStockAdjOneLedger(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception;   // 한 줄만 취소 (2026-11-19) — 원장행
	int cancelStockAdjOne(egovframework.konet.user.model.StockAdjHisDTO dto) throws Exception;         //                          — 이력행

	/* ── 정산서 → 재고원장 연동 (2026-08-19) ──────────────────────────── */
	java.util.List<String> selectSalesDates(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;
	int deleteSalesLedger(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;
	int insertSalesLedger(egovframework.konet.user.model.StockLedgerDTO dto) throws Exception;
	int updateProdPackQty(egovframework.konet.user.model.StockMstDTO dto) throws Exception;
	/* ── 발주서 관리 (2026-09-03) — HashMap 기반 */
	java.util.List<java.util.Map<String,Object>> selectPoList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoRecentByProd(java.util.Map<String,Object> p) throws Exception;   // 품목별 최근 발주 한 줄 (2026-09-16)
	java.util.List<java.util.Map<String,Object>> selectPoHistByProd(java.util.Map<String,Object> p) throws Exception;     // 품목 발주이력 — 그 품목이 든 발주서 줄 전부 (2026-11-05)
	/* 발주 잔량·부분입고 (2026-09-16 P1-b) — 입고는 저장하지 않고 연결된 매입 명세 합으로 센다 */
	java.util.List<java.util.Map<String,Object>> selectPoRemainLines(java.util.Map<String,Object> p) throws Exception;   // 한 품목의 미입고 발주 줄 (2026-12-21)
	java.util.List<java.util.Map<String,Object>> selectPoRemainByProdWh(java.util.Map<String,Object> p) throws Exception;   // 품목 × 입고 창고 별 입고예정 (2026-12-16)
	java.util.List<java.util.Map<String,Object>> selectPoRemainByProd(java.util.Map<String,Object> p) throws Exception;   // 품목별 미입고(잔량 합) = 입고예정
	java.util.List<java.util.Map<String,Object>> selectSafeStockShort(java.util.Map<String,Object> p) throws Exception;   // 적정재고 미달 목록 = 추천 발주 (2026-09-16 P1-c 후반)
	/* 진행 현황 (2026-10-06) — 정보 현황 ▸ 진행 현황 한 화면이 쓴다 */
	java.util.Map<String,Object> selectPipelinePo(java.util.Map<String,Object> p) throws Exception;                       // 발주 3단계 집계
	java.util.List<java.util.Map<String,Object>> selectPipelineQuote(java.util.Map<String,Object> p) throws Exception;     // 견적 상태별 집계
	java.util.List<java.util.Map<String,Object>> selectPipelinePoList(java.util.Map<String,Object> p) throws Exception;    // 발주 단계별 목록
	java.util.List<java.util.Map<String,Object>> selectPipelineQuoteList(java.util.Map<String,Object> p) throws Exception;
	/* 업무 진행 상황 (2026-10-14) — 진행 현황 맨 위 */
	java.util.List<java.util.Map<String,Object>> selectPurchaseRtnSrc(java.util.Map<String,Object> p) throws Exception;   // 매입분 반품 원천(2026-10-16)
	java.util.List<java.util.Map<String,Object>> selectWorkUnmatched(java.util.Map<String,Object> p) throws Exception;   // 출고미상 개수·금액(달별)
	String selectWorkPrevShipDt(java.util.Map<String,Object> p) throws Exception;                                   // 당일 전 마지막 출고일자
	java.util.Map<String,Object> selectWorkMisc(java.util.Map<String,Object> p) throws Exception;                      // 미매핑·견적 후속·자료 첫 달
	java.util.List<java.util.Map<String,Object>> selectWorkClosing(java.util.Map<String,Object> p) throws Exception;   // 마감 확정 달(CLOSE·RCV) // 견적 단계별 목록
	java.util.List<java.util.Map<String,Object>> selectQuoteAdoptList(java.util.Map<String,Object> p) throws Exception;    // 채택 견적(판매 등록에서 고르기)
	int updateSafeStockByCd(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectSafeHqMap(java.util.Map<String,Object> p) throws Exception;   // 본사 적정재고 (2026-12-16) — 칸이 없으면 오류(컨트롤러가 감싼다)
	int updateSafeStockHq(java.util.Map<String,Object> p) throws Exception;
	int deleteWhMst(java.util.Map<String,Object> p) throws Exception;   // 창고 삭제 (2026-12-16) — 한 번도 안 쓴 창고만(0 = 이력 있음·기본창고)
	java.util.List<java.util.Map<String,Object>> selectPurchaseDtlWh(java.util.Map<String,Object> p) throws Exception;   // 매입 줄별 창고 (2026-12-16) — 칸이 없으면 오류(서비스가 감싼다)
	int updatePurchaseDtlWh(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPurchaseWhHist(java.util.Map<String,Object> p) throws Exception;   // 매입 전표의 창고 이력 — 원장에서 (2026-12-17)
	java.util.List<java.util.Map<String,Object>> selectPurchaseDtlWhHist(java.util.Map<String,Object> p) throws Exception;   // 수정이력 — 모든 판의 줄 창고 (2026-12-16)
	java.util.List<java.util.Map<String,Object>> selectSafeStockSuggest(java.util.Map<String,Object> p) throws Exception;   // 적정재고 자동 산출 자료(2026-09-17) — compCd·frDt·toDt                                             // 적정재고 일괄 입력 — 품목코드 한 줄
	java.util.List<java.util.Map<String,Object>> selectPoLinkedPurch(java.util.Map<String,Object> p) throws Exception;    // 이 발주서를 보고 있는 매입전표들
	java.util.List<java.util.Map<String,Object>> selectPoOpenLines(java.util.Map<String,Object> p) throws Exception;      // 잔량 남은 발주 줄 — 매입등록 [발주분] (2단계)
	java.util.List<java.util.Map<String,Object>> selectVendorPriceCmp(java.util.Map<String,Object> p) throws Exception;   // 거래처별 매입가 비교 (2026-09-16 P2-a)
	int updatePoLineClose(java.util.Map<String,Object> p) throws Exception;                                               // 발주 줄 마감(더 안 온다)/해제
	int relinkPurchaseDtlPo(java.util.Map<String,Object> p) throws Exception;                                             // 발주서를 고쳐 저장해 줄 번호가 바뀌면 매입 연결을 새 번호로
	String selectPoNextNo(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectPoMst(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoDtl(java.util.Map<String,Object> p) throws Exception;
	/* 발주내역서 엑셀 (2026-12-10) — 기간·거래처 조건의 발주서 품목 줄 전부 / 그 줄들의 줄별 입고예정일(DUE_DT 칸은 따로 뗀 문장) */
	java.util.List<java.util.Map<String,Object>> selectPoLineList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoLineDueList(java.util.Map<String,Object> p) throws Exception;
	/* 입고예정일 (2026-12-08) — TBL_PO_MST.DUE_DT 를 보는 문장은 이 셋뿐(DDL 전에도 다른 발주서 기능이 안 죽게 따로 뗐다) */
	java.util.List<java.util.Map<String,Object>> selectPoDueList(java.util.Map<String,Object> p) throws Exception;   // 목록 기간 또는 한 장(poSeq)의 예정일
	int updatePoDueDt(java.util.Map<String,Object> p) throws Exception;                                              // 예정일만 적는다(빈 값 = 지움)
	java.util.List<java.util.Map<String,Object>> selectPoWhList(java.util.Map<String,Object> p) throws Exception;   // 발주서 입고 창고 (2026-12-16) — 목록 기간 또는 한 장
	int updatePoWh(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoDlvList(java.util.Map<String,Object> p) throws Exception;    // 발주서 입고처(실제 받는 곳, 2026-12-29) — 목록 기간 또는 한 장
	java.util.List<java.util.Map<String,Object>> selectDlvPlaceList(java.util.Map<String,Object> p) throws Exception;   // 기타입고처 (2026-12-29) — 창고 표와 따로
	int upsertDlvPlace(java.util.Map<String,Object> p) throws Exception;
	int deleteDlvPlace(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectSlipDlvList(java.util.Map<String,Object> p) throws Exception;   // 판매·매입 전표의 기타입고처 (2026-12-29)
	int updateSlipDlv(java.util.Map<String,Object> p) throws Exception;
	int updatePoDlv(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoDtlWhList(java.util.Map<String,Object> p) throws Exception;   // 줄별 입고 창고 (2026-12-18)
	int updatePoDtlWhByRow(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoDueSoon(java.util.Map<String,Object> p) throws Exception;   // 로그인 알림 — 예정일 임박·지남 + 덜 들어온 발주서
	java.util.List<java.util.Map<String,Object>> selectPoDueBoard(java.util.Map<String,Object> p) throws Exception;  // 공지사항 화면 — frDt 이후 예정일 전부(2026-12-09)
	/* 줄별 입고예정일 (2026-12-09) — TBL_PO_DTL.DUE_DT(docs/sql/20261209_po_dtl_due_dt.sql). 이 칸을 보는 문장은 이 여섯뿐 */
	java.util.List<java.util.Map<String,Object>> selectPoDtlDueList(java.util.Map<String,Object> p) throws Exception;   // 한 장의 줄별 예정일
	int updatePoDtlDueByRow(java.util.Map<String,Object> p) throws Exception;                                           // 저장 뒤 줄 번호로 적는다
	int updatePoDtlDueBySeq(java.util.Map<String,Object> p) throws Exception;                                           // 줄 하나(매입전환 뒤 남는 수량의 다음 예정일)
	java.util.List<java.util.Map<String,Object>> selectPoDueNextList(java.util.Map<String,Object> p) throws Exception;  // 목록 — 덜 들어온 줄의 가장 빠른 예정일
	java.util.List<java.util.Map<String,Object>> selectPoDueSoonLine(java.util.Map<String,Object> p) throws Exception;  // 로그인 알림 — 발주서 × 예정일 묶음
	java.util.List<java.util.Map<String,Object>> selectPoDueBoardLine(java.util.Map<String,Object> p) throws Exception; // 공지사항 — 발주서 × 예정일 묶음
	java.util.List<java.util.Map<String,Object>> selectPoOpenLineDue(java.util.Map<String,Object> p) throws Exception;  // 매입등록 [발주분] 창 — 잔량 남은 줄의 지금 예정일
	int insertPoMst(java.util.Map<String,Object> p) throws Exception;
	int updatePoMst(java.util.Map<String,Object> p) throws Exception;
	int deletePoMst(java.util.Map<String,Object> p) throws Exception;
	int deletePoDtlAll(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoDelList(java.util.Map<String,Object> p) throws Exception;   // 삭제 이력 (2026-10-26)
	java.util.Map<String,Object> selectPoDelOne(java.util.Map<String,Object> p) throws Exception;
	int restorePoMst(java.util.Map<String,Object> p) throws Exception;
	int restorePoDtlLast(java.util.Map<String,Object> p) throws Exception;
	int insertPoDtl(java.util.Map<String,Object> p) throws Exception;
	int updatePoShared(java.util.Map<String,Object> p) throws Exception;
	int updatePoPurchSeq(java.util.Map<String,Object> p) throws Exception;   // 매입전환 결과 기억
	java.util.Map<String,Object> selectCompInfo(java.util.Map<String,Object> p) throws Exception;
	/* 회사 정보 수정 (2026-09-11) — compInfo.jsp */
	Double selectAvgInPrice(egovframework.konet.user.model.ProdInpriceDTO dto) throws Exception;
	java.util.Map<String,Object> selectStockAvailForSale(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectCompInfoFull(java.util.Map<String,Object> p) throws Exception;
	int updateCompInfoSelf(java.util.Map<String,Object> p) throws Exception;
	String selectCompSetJson(java.util.Map<String,Object> p) throws Exception;
	int mergeCompSetJson(java.util.Map<String,Object> p) throws Exception;
	int mergeCompStamp(java.util.Map<String,Object> p) throws Exception;
	List<java.util.Map<String,Object>> selectCompBankList(java.util.Map<String,Object> p) throws Exception;
	int insertCompBank(java.util.Map<String,Object> p) throws Exception;
	int updateCompBank(java.util.Map<String,Object> p) throws Exception;
	int deleteCompBank(java.util.Map<String,Object> p) throws Exception;
	List<java.util.Map<String,Object>> selectCompCardList(java.util.Map<String,Object> p) throws Exception;
	int insertCompCard(java.util.Map<String,Object> p) throws Exception;
	int updateCompCard(java.util.Map<String,Object> p) throws Exception;
	int deleteCompCard(java.util.Map<String,Object> p) throws Exception;
	/* ── 문서 전송이력 (2026-09-10) — 거래명세표(STMT)·매입발주서(PO) 공용 표 TBL_SEND_HIST */
	int insertSendHist(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectSendHistList(java.util.Map<String,Object> p) throws Exception;
	int updateSendHistMailOpen(java.util.Map<String,Object> p) throws Exception;   // 메일 열림(1×1 그림)
	int updateSendHistView(java.util.Map<String,Object> p) throws Exception;       // 링크 열람(공개 페이지)
	java.util.Map<String,Object> selectSendHistByKey(java.util.Map<String,Object> p) throws Exception;   // 열쇠로 그 전송 한 줄 — 매입/판매 등록현황 공개 주소(/pub/trx.do, 2026-12-09)
	/* ── 직원 공지사항 · 직원 메신저 (2026-09-22) — 표 5개 TBL_EMP_NOTICE(_READ)·TBL_EMP_ROOM(_MBR)·TBL_EMP_MSG. 전부 Map 파라미터(compCd·userId 는 서비스가 세션값으로 채운다) */
	java.util.List<java.util.Map<String,Object>> selectEmpUsers(java.util.Map<String,Object> p) throws Exception;            // 회사 직원(활성 계정, 아이디마다 최근 1줄)
	java.util.List<java.util.Map<String,Object>> selectEmpNoticeList(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectEmpNotice(java.util.Map<String,Object> p) throws Exception;
	int insertEmpNotice(java.util.Map<String,Object> p) throws Exception;                                                   // useGeneratedKeys → p.noticeSeq
	int updateEmpNotice(java.util.Map<String,Object> p) throws Exception;
	int deleteEmpNotice(java.util.Map<String,Object> p) throws Exception;                                                   // ACTION_YN 'N'
	int insertEmpNoticeRead(java.util.Map<String,Object> p) throws Exception;                                               // 있으면 그대로
	java.util.List<java.util.Map<String,Object>> selectEmpNoticeReaders(java.util.Map<String,Object> p) throws Exception;
	int selectEmpNoticeUnreadCnt(java.util.Map<String,Object> p) throws Exception;                                          // 최근 60일 중 안 읽은 것
	java.util.Map<String,Object> selectEmpRoomByKey(java.util.Map<String,Object> p) throws Exception;                       // 1:1 방 찾기(DM_KEY)
	int insertEmpRoom(java.util.Map<String,Object> p) throws Exception;                                                     // useGeneratedKeys → p.roomSeq
	int insertEmpRoomMbr(java.util.Map<String,Object> p) throws Exception;                                                  // 있으면 다시 켬
	java.util.List<java.util.Map<String,Object>> selectEmpRoomList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectEmpRoomMbrsOfUser(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectEmpRoomMine(java.util.Map<String,Object> p) throws Exception;                        // 내가 든 방인가
	java.util.List<java.util.Map<String,Object>> selectEmpRoomMbrs(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectEmpMsgList(java.util.Map<String,Object> p) throws Exception;         // 최근 100건(beforeSeq 앞)
	java.util.List<java.util.Map<String,Object>> selectEmpMsgNew(java.util.Map<String,Object> p) throws Exception;          // afterSeq 뒤 새 글
	int insertEmpMsg(java.util.Map<String,Object> p) throws Exception;                                                      // useGeneratedKeys → p.msgSeq
	int updateEmpRoomLast(java.util.Map<String,Object> p) throws Exception;
	int updateEmpRoomRead(java.util.Map<String,Object> p) throws Exception;
	int updateEmpRoomLeave(java.util.Map<String,Object> p) throws Exception;
	int updateEmpRoomNm(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectEmpMsgUnreadCnt(java.util.Map<String,Object> p) throws Exception;                   // msgUnread·roomUnread
	int updateEmpMsgDel(java.util.Map<String,Object> p) throws Exception;                                                    // 내 글 지우기(MSG_GB X) — 본인 것만
	int updateEmpRoomLastTxt(java.util.Map<String,Object> p) throws Exception;                                                // 지운 글이 마지막이면 LAST_TXT 갈아 끼움
	java.util.List<java.util.Map<String,Object>> selectEmpWorkLogMsgs(java.util.Map<String,Object> p) throws Exception;     // 직원 업무일지(2026-11-08) — 내가 든 방의 글(T) 원문, 기간(보낸 때)·방 선택
	/* 직원 업무일지 작성 (2026-12-07) — TBL_EMP_WORKLOG 직원 × 날짜 한 줄 · 줄 끝 「 완료」/「 취소」 = 상태 */
	java.util.List<java.util.Map<String,Object>> selectEmpWlList(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectEmpWlOne(java.util.Map<String,Object> p) throws Exception;
	int insertEmpWl(java.util.Map<String,Object> p) throws Exception;
	int updateEmpWl(java.util.Map<String,Object> p) throws Exception;
	int deleteEmpWl(java.util.Map<String,Object> p) throws Exception;

	/* 이익현황 (2026-09-28) — 거래처 × 상품 알갱이 하나로 세 화면(거래처별·상품별·거래처별 상품별)을 다 그린다 */
	java.util.List<java.util.Map<String,Object>> selectProfitStat(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectTrxStat(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectTrxStatLine(java.util.Map<String,Object> p) throws Exception;        // 같은 화면 엑셀·인쇄 원장(상품 줄)            // 매입/판매 등록현황 (2026-11-24)
	java.util.List<java.util.Map<String,Object>> selectProfitRecv(java.util.Map<String,Object> p) throws Exception;          // 거래처별 수금액·할인액
	java.util.List<java.util.Map<String,Object>> selectProfitNoProd(java.util.Map<String,Object> p) throws Exception;        // 상품코드 없는 줄의 근거(품목코드별) — 2026-12-15

	/* 견적서 카톡 공유 (2026-09-28) — 발주서·거래명세서와 같은 방식(공개 링크 /pub/quote.do?t=토큰) */
	int updateQuoteShare(java.util.Map<String,Object> p) throws Exception;
	int updateQuoteAppr(java.util.Map<String,Object> p) throws Exception;                                                // 견적서 마스터 승인·취소 (2026-11-05)
	int updateQuoteStat(java.util.Map<String,Object> p) throws Exception;                                                // 견적서 진행 상태·일자 (2026-09-29)                                                   // 토큰 발급(한 번만)·공유 횟수 +1
	java.util.Map<String,Object> selectQuoteMstByToken(java.util.Map<String,Object> p) throws Exception;                     // 공개 조회 — 빈 토큰은 SQL 이 거절

	/* 상품코드 계약(납품기간) 이력 (2026-10-01) — TBL_PROD_CONTRACT */
	java.util.List<java.util.Map<String,Object>> selectProdContractList(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectProdByCdForContract(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectProdContractById(java.util.Map<String,Object> p) throws Exception;
	int closeProdContractSame(java.util.Map<String,Object> p) throws Exception;
	int closeContractSalePrice(java.util.Map<String,Object> p) throws Exception;
	int insertProdContract(java.util.Map<String,Object> p) throws Exception;
	int deleteProdContract(java.util.Map<String,Object> p) throws Exception;
	int applyDueProdContract(java.util.Map<String,Object> p) throws Exception;   // 날짜가 된 계약단가 → 상품코드 판매단가

	/* 발주목록 (2026-10-02) — TBL_PO_REQ */
	java.util.List<java.util.Map<String,Object>> selectSafeStockMap(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectPoReqOpenByProd(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoReqCodes(java.util.Map<String,Object> p) throws Exception;   // 발주목록에 올라가 있는 품목(주코드)
	String selectMainCdOfExt(java.util.Map<String,Object> p) throws Exception;                         // 매칭코드 → 주코드 (없으면 null)
	java.util.Map<String,Object> selectPoReqCalc(java.util.Map<String,Object> p) throws Exception;     // 품목 하나의 발주 계산 근거
	int insertPoReq(java.util.Map<String,Object> p) throws Exception;
	int updatePoReqNums(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectPoReqList(java.util.Map<String,Object> p) throws Exception;
	int markPoReq(java.util.Map<String,Object> p) throws Exception;
	int unmarkPoReqByPo(java.util.Map<String,Object> p) throws Exception;
	int deletePoReq(java.util.Map<String,Object> p) throws Exception;
	int deletePoReqByProd(java.util.Map<String,Object> p) throws Exception;   // 품목 하나의 미등록 줄 지우기(대시보드에서 취소)

	/* ===== 직원 휴가 (2026-10-21) — 달력·현황·엑셀. 표 = TBL_LEAVE_MST / TBL_LEAVE_QUOTA (docs/sql/20261021_leave.sql) ===== */
	java.util.List<java.util.Map<String,Object>> selectLeaveUsers(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectLeaveList(java.util.Map<String,Object> p) throws Exception;
	int selectLeaveOverlap(java.util.Map<String,Object> p) throws Exception;
	int insertLeave(java.util.Map<String,Object> p) throws Exception;
	int updateLeave(java.util.Map<String,Object> p) throws Exception;
	int updateLeaveStatus(java.util.Map<String,Object> p) throws Exception;
	int deleteLeave(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectLeaveSummary(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectLeaveQuota(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectLeaveQuotaAll(java.util.Map<String,Object> p) throws Exception;   /* 이월 자동 (2026-10-21) */
	java.util.List<java.util.Map<String,Object>> selectLeaveUsedYear(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectLeaveToday(java.util.Map<String,Object> p) throws Exception;   /* 오늘 휴가자 — 메뉴 배지 (2026-11-03) */
	int mergeLeaveQuota(java.util.Map<String,Object> p) throws Exception;
	int updateLeaveJoinDt(java.util.Map<String,Object> p) throws Exception;   /* 입사일 (2026-10-21) */
	/* 재고 일괄조정 — 승인 요청 (2026-11-18) */
	int insertStockAdjReq(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectStockAdjReqList(java.util.Map<String,Object> p) throws Exception;
	int updateStockAdjReqStat(java.util.Map<String,Object> p) throws Exception;
	int selectStockAdjReqPendCnt(java.util.Map<String,Object> p) throws Exception;   // 승인 대기 건수(셸 배지) 2026-11-18
	/* 재고 변동 확인 (2026-11-26) — 손으로 넣은 전표(매입·판매)를 재고 담당자가 확인 · 재고에서 제외. 표 TBL_STOCK_CHK */
	java.util.List<java.util.Map<String,Object>> selectStockChkList(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectStockChkLineAll(java.util.Map<String,Object> p) throws Exception;
	String selectStockChkStart(java.util.Map<String,Object> p) throws Exception;
	int selectStockChkPendCnt(java.util.Map<String,Object> p) throws Exception;
	int upsertStockChk(java.util.Map<String,Object> p) throws Exception;
	int deleteStockChk(java.util.Map<String,Object> p) throws Exception;
	String selectStockChkState(java.util.Map<String,Object> p) throws Exception;
	String selectStockChkLive(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectStockChkProds(java.util.Map<String,Object> p) throws Exception;
	int syncStockChkLedger(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectProdChkOff(java.util.Map<String,Object> p) throws Exception;   // 한 품목의 재고 미적용 줄(원장 X) 2026-11-26
	Integer selectStockChkSeqByNo(java.util.Map<String,Object> p) throws Exception;                                  // 근거번호(일자-번호) → 살아 있는 전표 키 2026-11-26
	java.util.List<String> selectStockChkWhole(java.util.Map<String,Object> p) throws Exception;                     // 전표 전체를 재고 미적용한 전표 키(「PURCH:427」) 2026-11-26
	java.util.List<java.util.Map<String,Object>> selectStockChkAnchor(java.util.Map<String,Object> p) throws Exception;   // 전표 품목마다 전표 일자 · 고정한 재고수정 일자 2026-11-26
	java.util.List<java.util.Map<String,Object>> selectStockAdjReqMine(java.util.Map<String,Object> p) throws Exception;   // 내 요청 결과 중 안 본 것 2026-11-18
	int updateStockAdjReqSeen(java.util.Map<String,Object> p) throws Exception;                                           // [확인했습니다]

	java.util.List<java.util.Map<String,Object>> selectStockFlowList(java.util.Map<String,Object> p) throws Exception;     // 재고흐름조회 — 품목별 흐름 숫자 (2026-11-19)
	java.util.List<java.util.Map<String,Object>> selectStockFlowLedger(java.util.Map<String,Object> p) throws Exception;   // 재고흐름조회 — 한 품목의 수불 줄
	/* 대표이사 일정 (2026-11-19) — TBL_CEO_SCHED · 총괄관리자만 · 화면 mangr/ceoSched.jsp */
	java.util.List<java.util.Map<String,Object>> selectCeoSchedList(java.util.Map<String,Object> p) throws Exception;
	java.util.Map<String,Object> selectCeoSched(java.util.Map<String,Object> p) throws Exception;
	int insertCeoSched(java.util.Map<String,Object> p) throws Exception;
	int updateCeoSched(java.util.Map<String,Object> p) throws Exception;
	int updateCeoSchedDone(java.util.Map<String,Object> p) throws Exception;
	int deleteCeoSched(java.util.Map<String,Object> p) throws Exception;
	java.util.List<java.util.Map<String,Object>> selectCeoSchedDelList(java.util.Map<String,Object> p) throws Exception;
	int restoreCeoSched(java.util.Map<String,Object> p) throws Exception;
}
