-- =====================================================================
-- 본사 적정재고 (2026-12-16 사용자 「전체 적정재고, 본사 적정재고」 · 「적정재고 전체·본사 진행해줘요」)
--   · TBL_PROD_MST.SAFE_STOCK_HQ : 그 상품이 «본사 창고들»에 있어야 하는 수량. 비면(NULL) 본사 적정재고를 안 본다
--       - 전체 적정재고는 지금 쓰는 SAFE_STOCK 그대로(전 창고 합계와 견줌 → 발주 추천)
--       - 본사 적정재고는 본사 창고 합계와 견줌 → 모자라고 지사에 재고가 있으면 「지사 → 본사 이동 추천」
--   ★기존 자료는 안 바꾼다(전부 NULL). 칸은 NULL 허용이라 지금 돌고 있는 프로그램에는 영향이 없다.
--   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접. 두 번 실행해도 안전. 일부만 골라 실행해도 된다(설명은 전부 「--」 줄 주석).
--   되돌리기 : ALTER TABLE dbo.TBL_PROD_MST DROP COLUMN SAFE_STOCK_HQ;
-- =====================================================================
IF COL_LENGTH('dbo.TBL_PROD_MST','SAFE_STOCK_HQ') IS NULL ALTER TABLE dbo.TBL_PROD_MST ADD SAFE_STOCK_HQ INT NULL;
GO
-- 확인 : hqLen = 4 이면 칸이 생긴 것
SELECT COL_LENGTH('dbo.TBL_PROD_MST','SAFE_STOCK_HQ') AS hqLen,
       (SELECT COUNT(*) FROM dbo.TBL_PROD_MST WHERE ACTION_YN = 'Y' AND ISNULL(SAFE_STOCK,0) > 0) AS prodWithSafe,
       (SELECT COUNT(*) FROM dbo.TBL_PROD_MST WHERE ACTION_YN = 'Y' AND ISNULL(SAFE_STOCK_HQ,0) > 0) AS prodWithSafeHq;
