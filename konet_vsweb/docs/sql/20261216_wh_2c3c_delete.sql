-- =====================================================================
-- 안 쓰는 창고 어비리 2C · 장서리 3C 지우기 (2026-12-16 사용자 「2C, 3C도 … 7개인데」)
--   실제 창고는 7곳 : 본사 1A·1B·1C(3곳) · 어비리 2A·2B(2곳) · 장서리 3A·3B(2곳).
--   2C·3C 는 처음에 「사업장마다 3곳」으로 넣어 둔 줄이다 — 한 번도 켠 적이 없고 재고·전표 이력이 0 인 것을 확인했다.
--   ★안전장치 : 그 사이 이력이 생긴 창고·기본창고는 지우지 않는다. 회사 W1234567 만. 두 번 실행해도 안전.
--   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접. (창고 관리 화면의 [삭제] 단추로 지워도 같다)
-- =====================================================================
DELETE w
  FROM dbo.TBL_WH_MST w
 WHERE w.COMP_CD = 'W1234567' AND w.WH_CD IN ('2C','3C') AND ISNULL(w.DEFAULT_YN,'N') <> 'Y'
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_STOCK_LEDGER  x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_CLOSING_STOCK x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_PURCHASE_MST  x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_SALES_TRX_MST x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_STOCK_ADJ_REQ x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_PO_MST        x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD)
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_DC_MST        x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = w.WH_CD);

-- 확인 : 일곱 줄(1A·1B·1C·2A·2B·3A·3B)이면 끝난 것
SELECT WH_CD, WH_NM, DEFAULT_YN, USE_YN, SITE_NM, HQ_YN FROM dbo.TBL_WH_MST WHERE COMP_CD = 'W1234567' ORDER BY SORT_ORD, WH_CD;
