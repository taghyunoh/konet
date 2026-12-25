/* ============================================================
   출고장 변경 기록 — TBL_SHIPOUT_ZONE_LOG  (2026-12-25)
   납기출고현황표 ▸ 출고장 Ctrl+D ▸ [⚙ 변경·삭제] 창에서 한
   출고일자 변경 · 삭제 · 복구를 한 줄씩 남긴다. (변경 전·후 출고일자 포함)
   · 다시 실행해도 안전하다.
   · 이 표가 없어도 변경·삭제·복구는 그대로 된다 — 기록만 안 남는다.
   ============================================================ */
IF OBJECT_ID('dbo.TBL_SHIPOUT_ZONE_LOG','U') IS NULL
BEGIN
  CREATE TABLE dbo.TBL_SHIPOUT_ZONE_LOG (
    LOG_SEQ        BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_SHIPOUT_ZONE_LOG PRIMARY KEY,
    COMP_CD        VARCHAR(10)  NOT NULL CONSTRAINT DF_SHIPOUT_ZONE_LOG_COMP DEFAULT 'W1234567',
    DLV_DT         NVARCHAR(10) NOT NULL,          -- 납기일자 YYYYMMDD
    DC_CD          NVARCHAR(20) NOT NULL,          -- 물류센터코드
    INWH           NVARCHAR(20) NOT NULL CONSTRAINT DF_SHIPOUT_ZONE_LOG_INWH DEFAULT '',   -- 입고장
    CHG_GB         CHAR(1)      NOT NULL,          -- S 출고일자 변경 / D 삭제 / R 복구
    BEF_SHPOUT_DT  NVARCHAR(10) NULL,              -- 바꾸기 전 출고일자
    AFT_SHPOUT_DT  NVARCHAR(10) NULL,              -- 바꾼 뒤 출고일자 (삭제·복구는 전과 같다)
    ROW_CNT        INT          NULL,              -- 바뀐 줄 수
    REG_DTTM       DATETIME     NOT NULL CONSTRAINT DF_SHIPOUT_ZONE_LOG_DTTM DEFAULT GETDATE(),
    REG_USER       NVARCHAR(50) NULL,
    REG_IP         NVARCHAR(50) NULL
  );
  CREATE INDEX IX_SHIPOUT_ZONE_LOG_KEY ON dbo.TBL_SHIPOUT_ZONE_LOG (COMP_CD, DC_CD, INWH, DLV_DT, LOG_SEQ);
END
GO
