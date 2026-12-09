/* =====================================================================
   발주서 「줄별 입고예정일」 (2026-12-09 사용자 「입고예정일 전체적용하기도 하고 개별 입고예정일 입력할 수도 있게,
     그리고 24개 박스 중에서 10개만 들어오면 14개는 입고예정일을 추가로 입력해서 관리하게」)
     · TBL_PO_DTL.DUE_DT : 그 줄의 «남은 수량»이 들어오기로 한 날 yyyymmdd
                           비어 있으면 발주서 머리의 입고예정일(TBL_PO_MST.DUE_DT — 20261208_po_due_dt.sql)을 따른다 = 「전체 적용」
   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접 실행한다. 두 번 실행해도 안전(COL_LENGTH 로 확인).
   ★순서 : 이 파일을 먼저 돌린 뒤 WAR 를 올린다.
     칸이 없는 채로 새 WAR 가 올라가도 발주서 관리는 그대로 돈다 — 줄별 예정일만 저장이 안 되고 화면이 그렇게 알린다.
     (이 칸을 보는 문장은 따로 뗀 것뿐이다 : selectPoDtlDueList · updatePoDtlDueByRow · updatePoDtlDueBySeq ·
      selectPoDueNextList · selectPoDueSoonLine · selectPoDueBoardLine — 실패하면 종전 문장으로 물러선다)
   ===================================================================== */
IF COL_LENGTH('dbo.TBL_PO_DTL','DUE_DT') IS NULL
  ALTER TABLE dbo.TBL_PO_DTL ADD DUE_DT CHAR(8) NULL;      -- 줄 입고예정일 yyyymmdd (비면 머리 예정일을 따른다)
GO

/* 알림 조회용 — 예정일을 따로 적은 줄만(걸러 낸 색인이라 작다) */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_PO_DTL_DUE' AND object_id = OBJECT_ID('dbo.TBL_PO_DTL'))
  CREATE INDEX IX_TBL_PO_DTL_DUE ON dbo.TBL_PO_DTL (PO_SEQ, DUE_DT) WHERE DUE_DT IS NOT NULL;
GO

/* 확인 */
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
  FROM INFORMATION_SCHEMA.COLUMNS
 WHERE TABLE_NAME = 'TBL_PO_DTL' AND COLUMN_NAME = 'DUE_DT';
