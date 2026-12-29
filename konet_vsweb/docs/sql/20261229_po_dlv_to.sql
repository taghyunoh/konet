-- =====================================================================
-- 발주서 «입고처» (2026-12-29 사용자 「기존프로세스는 그대로 발주서 등록시 입고처만 등록할수있게」)
--   · TBL_PO_MST.DLV_TO : 코네트로 안 들어오고 판매처로 바로 가는 발주의 실제 받는 곳(이름·주소·담당자 글). 비면 없음
--       - 발주서 인쇄·카톡 공개 페이지의 「입고 장소」에 창고 이름 대신 찍힌다
--       - 입고 창고 · 매입전환 · 판매등록 · 재고는 이 칸을 보지 않는다
--   ★기존 발주서는 안 바꾼다(전부 NULL). 두 번 실행해도 안전.
--   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접.
--   되돌리기 : ALTER TABLE dbo.TBL_PO_MST DROP COLUMN DLV_TO;
-- =====================================================================
IF COL_LENGTH('dbo.TBL_PO_MST','DLV_TO') IS NULL ALTER TABLE dbo.TBL_PO_MST ADD DLV_TO NVARCHAR(300) NULL;
GO
-- 확인 : dlvToLen = 600 이면 칸이 생긴 것 (NVARCHAR 라 글자수의 두 배)
SELECT COL_LENGTH('dbo.TBL_PO_MST','DLV_TO') AS dlvToLen;
