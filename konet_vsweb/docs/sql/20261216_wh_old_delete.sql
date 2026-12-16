-- =====================================================================
-- 옛 창고 제1·제2·제3창고(WH1·WH2·WH3) 지우기 (2026-12-16 사용자 「제거해주세요」 — 창고 관리 「사업장 없음」 묶음)
--   세 창고 모두 재고·전표 이력이 0 인 것을 확인했다(재고 원장·마감 재고·매입·판매·재고조정 요청·발주서·출고장 매핑).
--   기존 자료는 본사 1A 로 옮겨져 있다(20261216_wh1_to_1a.sql).
--   ★안전장치 : 혹시 그 사이 이력이 생긴 창고는 지우지 않는다(NOT EXISTS) · 기본창고도 지우지 않는다. 회사 W1234567 만.
--   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접. 두 번 실행해도 안전.
--   ※ 20261216_wh1_to_1a.sql 을 되돌리려면 WH1 줄이 필요하다 — 그때는 창고 관리에서 WH1 을 다시 추가한 뒤 되돌리기 문장을 실행.
-- =====================================================================
DELETE w
  FROM dbo.TBL_WH_MST w
 WHERE w.COMP_CD = 'W1234567' AND w.WH_CD IN ('WH1','WH2','WH3') AND ISNULL(w.DEFAULT_YN,'N') <> 'Y'
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_STOCK_LEDGER  x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_CLOSING_STOCK x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_PURCHASE_MST  x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_SALES_TRX_MST x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_STOCK_ADJ_REQ x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_PO_MST        x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_DC_MST        x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD);

-- 확인 : WH1·WH2·WH3 줄이 없으면 끝난 것
SELECT WH_CD, WH_NM, DEFAULT_YN, USE_YN, SITE_NM, HQ_YN FROM dbo.TBL_WH_MST WHERE COMP_CD = 'W1234567' ORDER BY SORT_ORD, WH_CD;
