package egovframework.konet.user.model;

import java.util.List;

/**
 * 판매 전표 헤더 DTO  →  TBL_SALES_TRX_MST
 *  · 전표 1건 = 헤더 1행(이 DTO) + 명세 N행(SalesTrxDtlDTO)
 *  · 매입등록(PurchaseDTO)과 대칭이다. 다른 칸은 custCd/custNm(매출처), dlvDt(납품일자), taxGb 뿐.
 *  · ★ 정산서(TBL_SALES_MST)와 다른 표다. 그쪽은 출고장이 준 엑셀 적재표라
 *    같은 (납품일자+출고장)을 재업로드하면 기존 행이 ACTION_YN='N' 으로 죽는다.
 *    여기는 정산서 밖에서 직접 판 건을 사람이 입력하는 전표라 재업로드와 무관하다.
 *  · 저장하면 명세마다 TBL_STOCK_LEDGER 출고행(REF_GB='SALE')이 파생 생성된다.
 *  · 전표번호 saleNo = 판매일자별 순번 '0001' (매입등록과 같은 체계)
 *  · 조회 파라미터(fromDt/toDt/findData/mgrCd)는 비영속 — 목록 검색용
 */
public class SalesTrxDTO {

	// ----- 다중회사(멀티테넌트) — 로그인 세션(s_comp_cd)에서 주입 -----
	private String compCd;        // 회사코드(COMP_CD)
	public String getCompCd() { return compCd; }
	public void setCompCd(String compCd) { this.compCd = compCd; }

    private Long    saleSeq;       // PK
    private String  saleDt;        // 판매일자 yyyymmdd (화면은 yyyy-mm-dd)
    private String  saleNo;        // 그날의 순번 '0001'
    private String  dlvDt;         // 납품일자 — 원장 귀속일. 비면 saleDt 로 본다
    private String  custCd;        // 매출처
    private String  custNm;
    private String  mgrCd;         // 담당사원
    private String  mgrNm;
    private String  whCd;          // 출고 창고
    private String  whNm;
    private Double  totBoxQty;     // 합계 BOX수량
    private Double  totEaQty;      // 합계 EA수량
    private Double  totQty;        // 합계수량
    private Double  supplyAmt;     // 공급가 합
    private Double  vatAmt;        // 부가세 합
    private Double  totAmt;        // 판매금액 합
    private Double  dcAmt;         // 할인액(헤더)
    private String  payGb;         // 현금/카드/외상 …
    private Double  payAmt;        // 전표에서 바로 받은 금액
    private String  taxGb;         // 과세/면세
    private String  remark;

    private String  actionYn;
    private String  regDttm;
    private String  regUser;
    private String  regIp;
    private String  updDttm;
    private String  updUser;
    private String  updIp;

    private List<SalesTrxDtlDTO> items;   // 명세

    /* 거래명세서 공유 (2026-09-09) — 카톡·이메일로 보내는 공개 주소 /pub/stmt.do?t=토큰.
       DDL: sql/sales_trx_share_alter.sql · 토큰은 <처음 보낼 때> 발급하고 이후 바뀌지 않는다. */
    private String  shareToken;
    private Integer shareCnt;      // 보낸 횟수
    private String  lastShareDttm; // 마지막으로 보낸 일시

    // ── 조회 파라미터 (비영속) ──
    private String  fromDt;
    private String  toDt;
    private String  findData;      // 거래처명 검색어
    /* 견적 → 판매 연결 (2026-10-06) — 견적을 거치지 않은 판매는 둘 다 비어 있다 */
    private Long    quoteSeq;      // 이 판매가 나온 견적서
    private String  quoteDocNo;    // 그때의 문서번호(견적서는 판이 바뀌면 줄이 갈린다 — 번호를 함께 남긴다)
    private Integer prodCnt;       // 목록의 상품수(명세 건수)

    public Long getSaleSeq() { return saleSeq; }
    public void setSaleSeq(Long saleSeq) { this.saleSeq = saleSeq; }
    public String getSaleDt() { return saleDt; }
    public void setSaleDt(String saleDt) { this.saleDt = saleDt; }
    public String getSaleNo() { return saleNo; }
    public void setSaleNo(String saleNo) { this.saleNo = saleNo; }
    public String getDlvDt() { return dlvDt; }
    public void setDlvDt(String dlvDt) { this.dlvDt = dlvDt; }
    public String getCustCd() { return custCd; }
    public void setCustCd(String custCd) { this.custCd = custCd; }
    public String getCustNm() { return custNm; }
    public void setCustNm(String custNm) { this.custNm = custNm; }
    public String getMgrCd() { return mgrCd; }
    public void setMgrCd(String mgrCd) { this.mgrCd = mgrCd; }
    public String getMgrNm() { return mgrNm; }
    public void setMgrNm(String mgrNm) { this.mgrNm = mgrNm; }
    public String getWhCd() { return whCd; }
    public void setWhCd(String whCd) { this.whCd = whCd; }
    private String  dlvTo;         // 기타입고처 글 (2026-12-29) — null = 화면이 안 보냄(저장된 값 유지), 빈 글 = 지움. 재고는 안 본다
    public String getDlvTo() { return dlvTo; }
    public void setDlvTo(String dlvTo) { this.dlvTo = dlvTo; }
    public String getWhNm() { return whNm; }
    public void setWhNm(String whNm) { this.whNm = whNm; }
    public Double getTotBoxQty() { return totBoxQty; }
    public void setTotBoxQty(Double totBoxQty) { this.totBoxQty = totBoxQty; }
    public Double getTotEaQty() { return totEaQty; }
    public void setTotEaQty(Double totEaQty) { this.totEaQty = totEaQty; }
    public Double getTotQty() { return totQty; }
    public void setTotQty(Double totQty) { this.totQty = totQty; }
    public Double getSupplyAmt() { return supplyAmt; }
    public void setSupplyAmt(Double supplyAmt) { this.supplyAmt = supplyAmt; }
    public Double getVatAmt() { return vatAmt; }
    public void setVatAmt(Double vatAmt) { this.vatAmt = vatAmt; }
    public Double getTotAmt() { return totAmt; }
    public void setTotAmt(Double totAmt) { this.totAmt = totAmt; }
    public Double getDcAmt() { return dcAmt; }
    public void setDcAmt(Double dcAmt) { this.dcAmt = dcAmt; }
    public String getPayGb() { return payGb; }
    public void setPayGb(String payGb) { this.payGb = payGb; }
    public Double getPayAmt() { return payAmt; }
    public void setPayAmt(Double payAmt) { this.payAmt = payAmt; }
    public String getTaxGb() { return taxGb; }
    public void setTaxGb(String taxGb) { this.taxGb = taxGb; }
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
    public List<SalesTrxDtlDTO> getItems() { return items; }
    public void setItems(List<SalesTrxDtlDTO> items) { this.items = items; }
    public String getFromDt() { return fromDt; }
    public void setFromDt(String fromDt) { this.fromDt = fromDt; }
    public String getToDt() { return toDt; }
    public void setToDt(String toDt) { this.toDt = toDt; }
    public String getFindData() { return findData; }
    public void setFindData(String findData) { this.findData = findData; }
    public Integer getProdCnt() { return prodCnt; }
    public void setProdCnt(Integer prodCnt) { this.prodCnt = prodCnt; }
    public String  getShareToken() { return shareToken; }
    public void    setShareToken(String shareToken) { this.shareToken = shareToken; }
    public Integer getShareCnt() { return shareCnt; }
    public void    setShareCnt(Integer shareCnt) { this.shareCnt = shareCnt; }
    public Long    getQuoteSeq() { return quoteSeq; }
    public void    setQuoteSeq(Long quoteSeq) { this.quoteSeq = quoteSeq; }
    public String  getQuoteDocNo() { return quoteDocNo; }
    public void    setQuoteDocNo(String quoteDocNo) { this.quoteDocNo = quoteDocNo; }
    public String  getLastShareDttm() { return lastShareDttm; }
    public void    setLastShareDttm(String lastShareDttm) { this.lastShareDttm = lastShareDttm; }
}
