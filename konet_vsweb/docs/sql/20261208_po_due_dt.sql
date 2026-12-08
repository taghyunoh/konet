/* =====================================================================
   발주서 「입고예정일」 (2026-12-08 사용자 「발주서관리에서 입고예정일 등록하게 하고 로그인하면 입고예정일 3일전부터 팝업으로 발주정보 뜨게」)
     · TBL_PO_MST.DUE_DT : 입고예정일 yyyymmdd (비어 있으면 예정일 없음 — 로그인 알림에 안 뜬다)
   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접 실행한다. 두 번 실행해도 안전(COL_LENGTH 로 확인).
   ★순서 : 이 파일을 먼저 돌린 뒤 WAR 를 올린다.
     칸이 없는 채로 새 WAR 가 올라가도 발주서 관리(목록·저장)는 그대로 돈다 — 입고예정일만 저장이 안 되고 화면이 그렇게 알린다
     (입고예정일은 따로 떨어진 문장 3개 selectPoDueList · updatePoDueDt · selectPoDueSoon 만 이 칸을 본다).
   ===================================================================== */
IF COL_LENGTH('dbo.TBL_PO_MST','DUE_DT') IS NULL
  ALTER TABLE dbo.TBL_PO_MST ADD DUE_DT CHAR(8) NULL;      -- 입고예정일 yyyymmdd
GO

/* 로그인 알림 조회용 — 예정일이 든 발주서만(걸러 낸 색인이라 작다) */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_PO_MST_DUE' AND object_id = OBJECT_ID('dbo.TBL_PO_MST'))
  CREATE INDEX IX_TBL_PO_MST_DUE ON dbo.TBL_PO_MST (COMP_CD, DUE_DT) WHERE DUE_DT IS NOT NULL;
GO

/* 확인 */
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
  FROM INFORMATION_SCHEMA.COLUMNS
 WHERE TABLE_NAME = 'TBL_PO_MST' AND COLUMN_NAME = 'DUE_DT';
