/* ============================================================================================
   출고 일마감 — TBL_DAY_CLOSE                                                   2026-12-14
   ============================================================================================
   사용자 「출고를 바로 반영하지 말고 해당일자 마감을 통해서 적용(어제까지는 기존대로) · 마감취소 기능도」

   · 한 줄 = 한 회사의 한 날짜를 마감한 기록. ACTION_YN 'Y' = 마감 중 · 'N' = 마감취소(이력으로 남는다).
   · 날짜(CLOSE_DT, 8자리) = 납기일자(발주현황표·DC·토더·대상·동원·정산서) · 판매일자(판매 등록) — 재고 원장 TRX_DT 와 같은 날짜.
   · 시작일(2026-12-14)부터는 이 표에 'Y' 줄이 있는 날의 출고만 재고 원장(TBL_STOCK_LEDGER)에 들어간다.
     시작일은 User_SQL.xml 조각 dayCloseFrom · dayCloseOk 에 있다(이 표에는 없다).

   ★재실행 안전. 앱도 처음 쓸 때 같은 정의로 스스로 만든다(ensureDayCloseTable) — 이 파일은 기록·수동 실행용.
     DB 는 모든 PC 가 같이 쓴다 → 한 번만.
   ============================================================================================ */
IF OBJECT_ID('dbo.TBL_DAY_CLOSE', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_DAY_CLOSE (
        CLOSE_SEQ  BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        COMP_CD    VARCHAR(10)   NOT NULL DEFAULT 'W1234567',
        CLOSE_DT   VARCHAR(8)    NOT NULL,              -- 마감한 날짜 YYYYMMDD
        ACTION_YN  CHAR(1)       NOT NULL DEFAULT 'Y',  -- Y 마감 · N 마감취소
        REMARK     NVARCHAR(200) NULL,
        REG_DTTM   VARCHAR(19)   NULL, REG_USER NVARCHAR(50) NULL, REG_IP VARCHAR(50) NULL,   -- 마감한 때·사람
        UPD_DTTM   VARCHAR(19)   NULL, UPD_USER NVARCHAR(50) NULL, UPD_IP VARCHAR(50) NULL    -- 마감취소한 때·사람
    );
    CREATE INDEX IX_DAY_CLOSE_DT ON dbo.TBL_DAY_CLOSE (COMP_CD, CLOSE_DT, ACTION_YN);
END
GO

/* 확인 — 마감 이력
SELECT CLOSE_DT, ACTION_YN, REG_USER, REG_DTTM, UPD_USER, UPD_DTTM FROM dbo.TBL_DAY_CLOSE ORDER BY CLOSE_DT DESC, CLOSE_SEQ DESC;
   판매전표 원장 줄 중 마감 대기(P)
SELECT TRX_DT, COUNT(*) AS CNT, SUM(QTY) AS QTY FROM dbo.TBL_STOCK_LEDGER WHERE REF_GB = 'SALE' AND ACTION_YN = 'P' GROUP BY TRX_DT ORDER BY TRX_DT;
*/
