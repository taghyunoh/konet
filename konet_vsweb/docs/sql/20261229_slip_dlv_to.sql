-- =====================================================================
-- 판매·매입 전표 «기타입고처» (2026-12-29 사용자 「판매등록·매입등록에 기타입고처는 안 나옴」 → 두 화면에도 나오게)
--   · TBL_PURCHASE_MST.DLV_TO · TBL_SALES_TRX_MST.DLV_TO : 「창고」 콤보에서 고른 기타입고처의 이름·주소 글. 비면 없음
--   · 재고는 이 칸을 보지 않는다 — 전표의 창고(WH_CD, 기타입고처면 기본창고)로 움직인다
--   ★기존 전표는 안 바꾼다(전부 NULL). 두 번 실행해도 안전.  실행 : 사용자가 운영 DB(KOLGSDB)에서 직접.
--   되돌리기 : ALTER TABLE dbo.TBL_PURCHASE_MST DROP COLUMN DLV_TO; ALTER TABLE dbo.TBL_SALES_TRX_MST DROP COLUMN DLV_TO;
-- =====================================================================
IF COL_LENGTH('dbo.TBL_PURCHASE_MST','DLV_TO') IS NULL ALTER TABLE dbo.TBL_PURCHASE_MST ADD DLV_TO NVARCHAR(300) NULL;
GO
IF COL_LENGTH('dbo.TBL_SALES_TRX_MST','DLV_TO') IS NULL ALTER TABLE dbo.TBL_SALES_TRX_MST ADD DLV_TO NVARCHAR(300) NULL;
GO
-- 확인 : 둘 다 600 이면 된 것 (NVARCHAR 라 글자수의 두 배)
SELECT COL_LENGTH('dbo.TBL_PURCHASE_MST','DLV_TO') AS purchLen, COL_LENGTH('dbo.TBL_SALES_TRX_MST','DLV_TO') AS saleLen;
