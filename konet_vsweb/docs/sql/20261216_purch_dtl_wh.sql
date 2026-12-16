-- =====================================================================
-- 매입 전표 «줄별 입고 창고» (2026-12-16 사용자 「본사로 왔는데 몇 개는 지사로 입고(전체이든 일부이든) · 반대일 수도 있고 지사 → 본사」)
--   · TBL_PURCHASE_DTL.WH_CD : 그 줄만 다른 창고로 넣을 때의 창고 코드. 비면(NULL) 전표 머리의 창고를 따른다.
--       - 한 품목을 두 창고로 나누려면 줄을 둘로 나눈다(화면의 [나누기]) — 줄마다 창고가 하나.
--       - 재고 원장(TBL_STOCK_LEDGER)은 이 칸이 있으면 그 창고로, 없으면 전표 창고로 적힌다.
--   ★기존 자료는 안 바꾼다(전부 NULL = 지금처럼 전표 창고). NULL 허용 칸이라 지금 돌고 있는 프로그램에는 영향이 없다.
--   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접. 두 번 실행해도 안전. 설명은 전부 「--」 줄 주석.
--   되돌리기 : ALTER TABLE dbo.TBL_PURCHASE_DTL DROP COLUMN WH_CD;
-- =====================================================================
IF COL_LENGTH('dbo.TBL_PURCHASE_DTL','WH_CD') IS NULL ALTER TABLE dbo.TBL_PURCHASE_DTL ADD WH_CD VARCHAR(20) NULL;
GO
-- 확인 : whLen = 20 이면 칸이 생긴 것
SELECT COL_LENGTH('dbo.TBL_PURCHASE_DTL','WH_CD') AS whLen;
