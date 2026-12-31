package egovframework.konet.user.model;

/**
 * 출고장(발주현황표) 업로드 저장 DTO  →  TBL_SHIPOUT_MST
 *  · 논리키: dlvDt(납기일자) , 버전: jobSeq , 활성/이력: actionYn ('Y'/'N')
 *  · 날짜(dlvDt)는 NVARCHAR(10) 문자 저장. INSERT/WHERE 에서 '-' 제거 처리(REPLACE)
 */
public class ShipoutDTO {

	// ----- 다중회사(멀티테넌트) — 로그인 세션(s_comp_cd)에서 주입 -----
	private String compCd;        // 회사코드(COMP_CD)
	public String getCompCd() { return compCd; }
	public void setCompCd(String compCd) { this.compCd = compCd; }

	// ----- 버전·이력 메타 -----
	private Integer jobSeq;        // 업로드(배치) 버전
	private String  actionYn;      // 'Y'=활성 / 'N'=이력(삭제)
	private Integer rowNo;         // 배치 내 행번호(엑셀 No)
	private String  srcFile;       // 원본 엑셀 파일명
	private String  uploadDttm;    // 업로드(변경) 일시 — 조회 시 CONVERT(varchar(19),UPLOAD_DTTM,120)
	private String  firstDttm;     // 최초 업로드 일시 — 같은 품목 MIN(UPLOAD_DTTM)

	// ----- 엑셀 본문 -----
	private String  inrsvYn;       // 입고예약
	private String  labelPrtGb;    // 라벨발행구분
	private String  dcCd;          // 물류센터코드
	private String  dcNm;          // 물류센터명
	private String  vendorCd;      // 협력업체코드
	private String  vendorNm;      // 협력업체명
	private String  itemCd;        // 품목코드
	private String  itemNm;        // 품목명
	private String  fsfdGb;        // FS/FD 구분
	private String  dlvDt;         // 납기일자
	private String  shpoutDt;      // 출고일자 — 배치·이력 복합키(DLV_DT+SHPOUT_DT) + 조회·출력 기준
	private String  shpoutDtFrom;  // 기간조회 시작일 (조회 전용·비영속) — 값 있으면 SHPOUT_DT BETWEEN 조회
	private String  findData;      // 출고현황이력조회 검색어(출고장명·파일명) — 조회 전용·비영속
	private String  shpoutDtTo;    // 기간조회 종료일 (조회 전용·비영속)
	private String  dlvDtFrom;     // 납기일자 기간조회 시작일 (조회 전용·비영속) — selectBizZoneHist(통상 출고장 이력, 2026-09-16)
	private String  dlvDtTo;       // 납기일자 기간조회 종료일 (조회 전용·비영속)
	private String  rcvNm;         // 받는 사람 — 대상 발주만(2026-10-02). 아래 넷도 같다. 공용 insertShipoutMstBulk 는 안 싣고 대상 저장 뒤 따로 채운다
	private String  rcvAddr;       // 받는 주소
	private String  rcvTel;        // 받는 전화 1
	private String  rcvTel2;       // 받는 전화 2
	private String  rcvItemCd;     // 대상 제품코드
	private Integer rcvFee;        // 택배비(운임) — 대상 발주만. 줄마다 한 값, 엑셀 운임 칸
	private String dsRound;        // 차수 「10월 1차」 — 대상 발주만 (2026-10-27)
	private Double dsDcAmt;        // DC(할인액) · 서비스 수량 · 영세 · 거래구분 · 비고 — 대상 발주만 (2026-10-27 판매등록 그리드와 같게)
	private Integer dsSvcQty; private String dsZeroYn; private String dsTrxGb; private String dsMemo; private Double dsVatAmt;   // 손으로 넣은 부가세(null = 자동)
	private Double  salePrice;     // 판매가(부가세 포함) — 토더 발주만(2026-09-22). 공용 insertShipoutMstBulk 는 안 싣고, 토더 저장 뒤 updateTdPoPrice 로 넣는다
	private String  statYn;        // 상황여부
	private String  prodKind;      // 상품종류
	private String  dcYn;          // 조회 전용 — 'Y' 면 selectShipoutMst 가 DC 발주(PROD_KIND='DC')도 준다(출고내역 대사). 기본은 뺀다(2026-09-17)
	private String  tempGb;        // 온도구분
	private String  ordGb;         // 발주구분
	private String  bizCd;         // 사업장코드
	private String  bizNm;         // 사업장명
	private Integer boxQty;        // Box입수량
	private Integer labelQty;      // 라벨수량
	private Integer unpaidLabelQty;// 미납라벨수량
	// 현 발주
	private String  inwh;          // 입고장
	private String  zone;          // 존
	private String  busNo;         // 버스번호
	private String  rtSeq;         // RT순번
	private Integer curQty;        // 수량
	private String  dlvGb;         // 배송구분
	private String  remark;        // 특기사항
	// 발주/주문
	private String  unit;          // 단위
	private String  indivId;       // 개체식별번호
	private String  ordNo;         // 발주번호
	private String  ordItemNo;     // 발주ITEM번호
	private String  jumunNo;       // 주문번호
	private String  jumunItemNo;   // 주문ITEM번호
	private String  sorter;        // 소터
	/* 판매단가 — 조회 전용(비영속). 마감관리(selectClosing)와 똑같은 규칙으로 붙인다:
	     판매단가 이력(APPLY_DT ≤ 납품일자, 공통가) 최신 → 없으면 상품마스터 SALE_PRICE.
	   쓰는 곳: 매출내역 — 정산서가 아직 안 온 출고행의 매출금액을 이 단가로 채운다(2026-07-25 요청). */
	private java.math.BigDecimal saleUnit;   // 판매단가
	private String  saleSrc;                 // 단가 근거 '이력' | '마스터'
	private String  settleYn;                // 정산서 반영 여부 Y/N — 납기일자에 정산서가 있으면 Y (2026-09-03)
	private java.math.BigDecimal settleQty; // 정산서 반영 수량(발주라인 비율 배분) — settleYn=Y 일 때만, 화면은 이걸 출고수량으로 쓴다

	// ----- 감사 -----
	private String  regUser;
	private String  regIp;
	private String  updUser;
	private String  updIp;

	public Integer getJobSeq() { return jobSeq; }
	public void setJobSeq(Integer jobSeq) { this.jobSeq = jobSeq; }
	public String getActionYn() { return actionYn; }
	public void setActionYn(String actionYn) { this.actionYn = actionYn; }
	public Integer getRowNo() { return rowNo; }
	public void setRowNo(Integer rowNo) { this.rowNo = rowNo; }
	public String getSrcFile() { return srcFile; }
	public void setSrcFile(String srcFile) { this.srcFile = srcFile; }
	public String getUploadDttm() { return uploadDttm; }
	public void setUploadDttm(String uploadDttm) { this.uploadDttm = uploadDttm; }
	public String getFirstDttm() { return firstDttm; }
	public void setFirstDttm(String firstDttm) { this.firstDttm = firstDttm; }

	public String getInrsvYn() { return inrsvYn; }
	public void setInrsvYn(String inrsvYn) { this.inrsvYn = inrsvYn; }
	public String getLabelPrtGb() { return labelPrtGb; }
	public void setLabelPrtGb(String labelPrtGb) { this.labelPrtGb = labelPrtGb; }
	public String getDcCd() { return dcCd; }
	public void setDcCd(String dcCd) { this.dcCd = dcCd; }
	public String getDcNm() { return dcNm; }
	public void setDcNm(String dcNm) { this.dcNm = dcNm; }
	public String getVendorCd() { return vendorCd; }
	public void setVendorCd(String vendorCd) { this.vendorCd = vendorCd; }
	public String getVendorNm() { return vendorNm; }
	public void setVendorNm(String vendorNm) { this.vendorNm = vendorNm; }
	public String getItemCd() { return itemCd; }
	public void setItemCd(String itemCd) { this.itemCd = itemCd; }
	public String getItemNm() { return itemNm; }
	public void setItemNm(String itemNm) { this.itemNm = itemNm; }
	/* 우리 주코드(해석 칸 PROD_CD) — 조회 전용(2026-11-17 매출내역 검색이 서브코드 줄도 주코드로 찾게) */
	private String  prodCd;
	public String getProdCd() { return prodCd; }
	public void setProdCd(String prodCd) { this.prodCd = prodCd; }
	public String getFsfdGb() { return fsfdGb; }
	public void setFsfdGb(String fsfdGb) { this.fsfdGb = fsfdGb; }
	public String getDlvDt() { return dlvDt; }
	public void setDlvDt(String dlvDt) { this.dlvDt = dlvDt; }
	public String getShpoutDt() { return shpoutDt; }
	public void setShpoutDt(String shpoutDt) { this.shpoutDt = shpoutDt; }
	private String ohFind;   // 매출내역 검색어 — selectShipoutMst 가 서버에서 거른다 (조회 전용 · 2026-12-31)
	public String getOhFind() { return ohFind; }
	public void setOhFind(String ohFind) { this.ohFind = ohFind; }
	public String getFindData() { return findData; }
	public void setFindData(String findData) { this.findData = findData; }
	public String getShpoutDtFrom() { return shpoutDtFrom; }
	public void setShpoutDtFrom(String shpoutDtFrom) { this.shpoutDtFrom = shpoutDtFrom; }
	public String getShpoutDtTo() { return shpoutDtTo; }
	public void setShpoutDtTo(String shpoutDtTo) { this.shpoutDtTo = shpoutDtTo; }
	public String getRcvNm() { return rcvNm; }
	public void setRcvNm(String rcvNm) { this.rcvNm = rcvNm; }
	public String getRcvAddr() { return rcvAddr; }
	public void setRcvAddr(String rcvAddr) { this.rcvAddr = rcvAddr; }
	public String getRcvTel() { return rcvTel; }
	public void setRcvTel(String rcvTel) { this.rcvTel = rcvTel; }
	public String getRcvTel2() { return rcvTel2; }
	public void setRcvTel2(String rcvTel2) { this.rcvTel2 = rcvTel2; }
	public String getRcvItemCd() { return rcvItemCd; }
	public void setRcvItemCd(String rcvItemCd) { this.rcvItemCd = rcvItemCd; }
	public Integer getRcvFee() { return rcvFee; }
	public void setRcvFee(Integer rcvFee) { this.rcvFee = rcvFee; }
	public String getDsRound() { return dsRound; }
	public void setDsRound(String dsRound) { this.dsRound = dsRound; }
	public Double getDsDcAmt() { return dsDcAmt; } public void setDsDcAmt(Double v) { this.dsDcAmt = v; }
	public Integer getDsSvcQty() { return dsSvcQty; } public void setDsSvcQty(Integer v) { this.dsSvcQty = v; }
	public String getDsZeroYn() { return dsZeroYn; } public void setDsZeroYn(String v) { this.dsZeroYn = v; }
	public String getDsTrxGb() { return dsTrxGb; } public void setDsTrxGb(String v) { this.dsTrxGb = v; }
	public String getDsMemo() { return dsMemo; } public void setDsMemo(String v) { this.dsMemo = v; }
	public Double getDsVatAmt() { return dsVatAmt; } public void setDsVatAmt(Double v) { this.dsVatAmt = v; }
	public Double getSalePrice() { return salePrice; }
	public void setSalePrice(Double salePrice) { this.salePrice = salePrice; }
	public String getDlvDtFrom() { return dlvDtFrom; }
	public void setDlvDtFrom(String dlvDtFrom) { this.dlvDtFrom = dlvDtFrom; }
	public String getDlvDtTo() { return dlvDtTo; }
	public void setDlvDtTo(String dlvDtTo) { this.dlvDtTo = dlvDtTo; }
	public String getStatYn() { return statYn; }
	public void setStatYn(String statYn) { this.statYn = statYn; }
	public String getDcYn() { return dcYn; }
	public void setDcYn(String dcYn) { this.dcYn = dcYn; }
	public String getProdKind() { return prodKind; }
	public void setProdKind(String prodKind) { this.prodKind = prodKind; }
	public String getTempGb() { return tempGb; }
	public void setTempGb(String tempGb) { this.tempGb = tempGb; }
	public String getOrdGb() { return ordGb; }
	public void setOrdGb(String ordGb) { this.ordGb = ordGb; }
	public String getBizCd() { return bizCd; }
	public void setBizCd(String bizCd) { this.bizCd = bizCd; }
	public String getBizNm() { return bizNm; }
	public void setBizNm(String bizNm) { this.bizNm = bizNm; }
	public Integer getBoxQty() { return boxQty; }
	public void setBoxQty(Integer boxQty) { this.boxQty = boxQty; }
	public Integer getLabelQty() { return labelQty; }
	public void setLabelQty(Integer labelQty) { this.labelQty = labelQty; }
	public Integer getUnpaidLabelQty() { return unpaidLabelQty; }
	public void setUnpaidLabelQty(Integer unpaidLabelQty) { this.unpaidLabelQty = unpaidLabelQty; }
	public String getInwh() { return inwh; }
	public void setInwh(String inwh) { this.inwh = inwh; }
	public String getZone() { return zone; }
	public void setZone(String zone) { this.zone = zone; }
	public String getBusNo() { return busNo; }
	public void setBusNo(String busNo) { this.busNo = busNo; }
	public String getRtSeq() { return rtSeq; }
	public void setRtSeq(String rtSeq) { this.rtSeq = rtSeq; }
	public Integer getCurQty() { return curQty; }
	public void setCurQty(Integer curQty) { this.curQty = curQty; }
	public java.math.BigDecimal getSaleUnit() { return saleUnit; }
	public void setSaleUnit(java.math.BigDecimal saleUnit) { this.saleUnit = saleUnit; }
	public String getSaleSrc() { return saleSrc; }
	public void setSaleSrc(String saleSrc) { this.saleSrc = saleSrc; }
	public String getSettleYn() { return settleYn; }
	public void setSettleYn(String settleYn) { this.settleYn = settleYn; }
	public java.math.BigDecimal getSettleQty() { return settleQty; }
	public void setSettleQty(java.math.BigDecimal settleQty) { this.settleQty = settleQty; }
	public String getDlvGb() { return dlvGb; }
	public void setDlvGb(String dlvGb) { this.dlvGb = dlvGb; }
	public String getRemark() { return remark; }
	public void setRemark(String remark) { this.remark = remark; }
	public String getUnit() { return unit; }
	public void setUnit(String unit) { this.unit = unit; }
	public String getIndivId() { return indivId; }
	public void setIndivId(String indivId) { this.indivId = indivId; }
	public String getOrdNo() { return ordNo; }
	public void setOrdNo(String ordNo) { this.ordNo = ordNo; }
	public String getOrdItemNo() { return ordItemNo; }
	public void setOrdItemNo(String ordItemNo) { this.ordItemNo = ordItemNo; }
	public String getJumunNo() { return jumunNo; }
	public void setJumunNo(String jumunNo) { this.jumunNo = jumunNo; }
	public String getJumunItemNo() { return jumunItemNo; }
	public void setJumunItemNo(String jumunItemNo) { this.jumunItemNo = jumunItemNo; }
	public String getSorter() { return sorter; }
	public void setSorter(String sorter) { this.sorter = sorter; }

	public String getRegUser() { return regUser; }
	public void setRegUser(String regUser) { this.regUser = regUser; }
	public String getRegIp() { return regIp; }
	public void setRegIp(String regIp) { this.regIp = regIp; }
	public String getUpdUser() { return updUser; }
	public void setUpdUser(String updUser) { this.updUser = updUser; }
	public String getUpdIp() { return updIp; }
	public void setUpdIp(String updIp) { this.updIp = updIp; }
}
