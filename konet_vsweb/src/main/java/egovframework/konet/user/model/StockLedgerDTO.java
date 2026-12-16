package egovframework.konet.user.model;

/**
 * 재고 수불원장 DTO  →  TBL_STOCK_LEDGER
 *  · 입/출/조정/반품 이동 1행. 현재고 = 원장 누계(TBL_STOCK_MST 로 집계)
 *  · IO_GB : 'I'=입고/매입(+), 'O'=출고/판매(-), 'R'=반품(+), 'A'=조정(±, QTY 부호 그대로)
 */
public class StockLedgerDTO {

	// ----- 다중회사(멀티테넌트) — 로그인 세션(s_comp_cd)에서 주입 -----
	private String compCd;        // 회사코드(COMP_CD)
	public String getCompCd() { return compCd; }
	public void setCompCd(String compCd) { this.compCd = compCd; }

    private Long    ledgerSeq;     // PK
    private Long    prodSeq;       // 품목마스터 PK
    private String  prodCd;        // 품목코드
    private String  prodNm;        // 품목명(조인) — 비영속
    private String  fromDt;        // 조회 시작일자 — 비영속
    private String  toDt;          // 조회 종료일자 — 비영속
    private String  findData;      // 검색어(품목/매입처) — 비영속
    private String  trxDt;         // 거래일자
    private java.util.List<String> trxDts;   // 거래일자 목록 — 원장 지우기·만들기를 날짜 여러 개 한 번에(2026-11-05 속도). 비면 trxDt 한 날짜
    private String  ioGb;          // 입출구분 I/O/R/A
    private Integer qty;           // 수량(조정은 부호 허용)
    private Double  unitPrice;     // 단가
    private Double  amt;           // 금액
    private Integer balQty;        // 거래 후 잔량(스냅샷)
    private String  vendorCd;      // 매입처(입고)
    private String  vendorNm;      // 매입처명 — TBL_VENDOR_MST 조인, 비영속(입고내역 표시용)
    private String  bizCd;         // 사업장(출고)
    private String  whCd;          // 창고(WH_CD) — 비면 기본창고 (2026-09-16 P3)
    private String  whNm;          // 창고 이름 — 수불 내역 표시용(비영속, 2026-12-16)
    private String  whDef;         // 그 창고가 기본창고인지(Y/N) — 수불 내역 표시용(비영속, 2026-12-16)
    private String  extCds;        // 대체출고 내역 — 매칭코드(수량) 목록. 대체가 있는 SHIPOUT 줄만 값이 있다(2026-08-07)
    private String  refGb;         // 근거구분(SHIPOUT 등)
    private String  refNo;         // 근거번호
    private String  remark;
    private String  actionYn;
    private String  regDttm;
    private String  regUser;
    private String  regUserNm;     // 등록자 이름 (조인, 비영속) — 품목별재고현황 수불내역 표시용 (2026-11-05)
    private Integer adjBef;        // 조정 전 재고 (조인, 비영속) — 조정(A) 줄만, TBL_STOCK_ADJ_HIS.BEF_QTY (2026-11-22)
    private Integer adjAft;        // 조정 후 재고 = 화면에 입력한 수량 (조인, 비영속) — TBL_STOCK_ADJ_HIS.AFT_QTY (2026-11-22)
    private String  srcDttm;       // 출고 줄의 원천(발주현황표·정산서)이 처음 올라온 때 (조인, 비영속) — 「조정 전 반영」 판별 (2026-11-22)
    private Double  vatAmt;        // 부가세 (조인, 비영속) — 입고내역 표시용 : 매입전표 줄의 세액, 없으면 과세 10% 환산 (2026-11-11)
    private Double  totAmt;        // 합계(부가세 포함) (조인, 비영속) — 입고내역 표시용 (2026-11-11)
    private String  regIp;
    private String  updDttm;
    private String  updUser;
    private String  updIp;

    public Long getLedgerSeq() { return ledgerSeq; }
    public void setLedgerSeq(Long ledgerSeq) { this.ledgerSeq = ledgerSeq; }
    public Long getProdSeq() { return prodSeq; }
    public void setProdSeq(Long prodSeq) { this.prodSeq = prodSeq; }
    public String getProdCd() { return prodCd; }
    public void setProdCd(String prodCd) { this.prodCd = prodCd; }
    public String getProdNm() { return prodNm; }
    public void setProdNm(String prodNm) { this.prodNm = prodNm; }
    public String getFromDt() { return fromDt; }
    public void setFromDt(String fromDt) { this.fromDt = fromDt; }
    public String getToDt() { return toDt; }
    public void setToDt(String toDt) { this.toDt = toDt; }
    public String getFindData() { return findData; }
    public void setFindData(String findData) { this.findData = findData; }
    public String getTrxDt() { return trxDt; }
    public String getRegUserNm() { return regUserNm; }
    public void setRegUserNm(String regUserNm) { this.regUserNm = regUserNm; }
    public Integer getAdjBef() { return adjBef; }
    public void setAdjBef(Integer adjBef) { this.adjBef = adjBef; }
    public Integer getAdjAft() { return adjAft; }
    public void setAdjAft(Integer adjAft) { this.adjAft = adjAft; }
    /* 수정재고 고정 여부 (조인, 비영속) — 조정(A) 줄만 : 조정 이력에 고정값(FRZ_QTY)이 있으면 'Y' (2026-11-25) */
    private String  adjFixYn;
    public String getAdjFixYn() { return adjFixYn; }
    public void setAdjFixYn(String adjFixYn) { this.adjFixYn = adjFixYn; }
    public String getSrcDttm() { return srcDttm; }
    public void setSrcDttm(String srcDttm) { this.srcDttm = srcDttm; }
    /* 출고 줄의 원천(발주현황표·정산서)을 처음 올린 사람 — 아이디·이름 (조인, 비영속) — 등록자 칸에 같이 보인다 (2026-11-22) */
    private String  srcUser, srcUserNm;
    public String getSrcUser() { return srcUser; }
    public void setSrcUser(String srcUser) { this.srcUser = srcUser; }
    public String getSrcUserNm() { return srcUserNm; }
    public void setSrcUserNm(String srcUserNm) { this.srcUserNm = srcUserNm; }
    public Double getVatAmt() { return vatAmt; }
    public void setVatAmt(Double vatAmt) { this.vatAmt = vatAmt; }
    public Double getTotAmt() { return totAmt; }
    public void setTotAmt(Double totAmt) { this.totAmt = totAmt; }
    public java.util.List<String> getTrxDts() { return trxDts; }
    public void setTrxDts(java.util.List<String> trxDts) { this.trxDts = trxDts; }
    public void setTrxDt(String trxDt) { this.trxDt = trxDt; }
    public String getIoGb() { return ioGb; }
    public void setIoGb(String ioGb) { this.ioGb = ioGb; }
    public Integer getQty() { return qty; }
    public void setQty(Integer qty) { this.qty = qty; }
    public Double getUnitPrice() { return unitPrice; }
    public void setUnitPrice(Double unitPrice) { this.unitPrice = unitPrice; }
    public Double getAmt() { return amt; }
    public void setAmt(Double amt) { this.amt = amt; }
    public Integer getBalQty() { return balQty; }
    public void setBalQty(Integer balQty) { this.balQty = balQty; }
    public String getVendorCd() { return vendorCd; }
    public void setVendorCd(String vendorCd) { this.vendorCd = vendorCd; }
    public String getVendorNm() { return vendorNm; }
    public void setVendorNm(String vendorNm) { this.vendorNm = vendorNm; }
    public String getBizCd() { return bizCd; }
    public void setBizCd(String bizCd) { this.bizCd = bizCd; }
    public String getWhCd() { return whCd; }
    public void setWhCd(String whCd) { this.whCd = whCd; }
    public String getWhNm() { return whNm; }
    public void setWhNm(String whNm) { this.whNm = whNm; }
    public String getWhDef() { return whDef; }
    public void setWhDef(String whDef) { this.whDef = whDef; }
    public String getExtCds() { return extCds; }
    public void setExtCds(String extCds) { this.extCds = extCds; }
    public String getRefGb() { return refGb; }
    public void setRefGb(String refGb) { this.refGb = refGb; }
    public String getRefNo() { return refNo; }
    public void setRefNo(String refNo) { this.refNo = refNo; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
    public String getActionYn() { return actionYn; }
    public void setActionYn(String actionYn) { this.actionYn = actionYn; }
    public String getRegDttm() { return regDttm; }
    public void setRegDttm(String regDttm) { this.regDttm = regDttm; }
    public String getRegUser() { return regUser; }
    public void setRegUser(String regUser) { this.regUser = regUser; }
    public String getRegIp() { return regIp; }
    public void setRegIp(String regIp) { this.regIp = regIp; }
    public String getUpdDttm() { return updDttm; }
    public void setUpdDttm(String updDttm) { this.updDttm = updDttm; }
    public String getUpdUser() { return updUser; }
    public void setUpdUser(String updUser) { this.updUser = updUser; }
    public String getUpdIp() { return updIp; }
    public void setUpdIp(String updIp) { this.updIp = updIp; }
}
