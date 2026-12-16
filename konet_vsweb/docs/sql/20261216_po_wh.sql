-- =====================================================================
-- 발주서 «입고 창고» (2026-12-16 사용자 「외부거래처 발주 및 입고를 통해 어디로 입고인지 정해서」 · 「발주서 입고 창고 지정 진행해줘요」)
--   · TBL_PO_MST.WH_CD : 그 발주가 들어올 창고(본사 1A · 어비리 2A …). 비면 「정하지 않음」(종전과 같다)
--       - 발주서 인쇄·카톡 공개 페이지에 「입고 장소」로 찍힌다
--       - [매입 전환] 창의 창고가 이 값으로 시작한다 → 매입 전표의 창고 = 재고 기록의 «최초입고 창고»
--   ★기존 발주서는 안 바꾼다(전부 NULL = 정하지 않음). 칸은 NULL 허용이라 지금 돌고 있는 프로그램에는 영향이 없다.
--   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접. 두 번 실행해도 안전.
--   되돌리기 : ALTER TABLE dbo.TBL_PO_MST DROP COLUMN WH_CD;
--   ⚠설명 글을 「--」 줄 주석으로 둔 까닭 : 일부만 골라 실행해도 깨지지 않게(2026-12-16 — 묶음 주석 한가운데부터 골라 실행해 「'=' 근처의 구문」 오류가 났다).
-- =====================================================================
IF COL_LENGTH('dbo.TBL_PO_MST','WH_CD') IS NULL ALTER TABLE dbo.TBL_PO_MST ADD WH_CD VARCHAR(20) NULL;
GO
-- 확인 : whCdLen = 20 이면 칸이 생긴 것
SELECT COL_LENGTH('dbo.TBL_PO_MST','WH_CD') AS whCdLen,
       (SELECT COUNT(*) FROM dbo.TBL_PO_MST WHERE ACTION_YN = 'Y') AS poCnt,
       (SELECT COUNT(*) FROM dbo.TBL_PO_MST WHERE ACTION_YN = 'Y' AND ISNULL(WH_CD,'') <> '') AS poWithWh;
