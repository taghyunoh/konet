/* =====================================================================
   직원 업무일지 — 여기서 작성 + 줄마다 진행 체크 (2026-12-07, 사용자 「직원업무일지를 여기서 작성하는것으로 해서 구성해줘」
                                               「나열해서 작성했는데 한거 못한거 구분이 안 되는데 대표자 일정처럼 진행체크 버튼 기능」)
     · TBL_EMP_WORKLOG : 직원 × 날짜 한 줄 = 그날의 업무일지
         CONTENT = 할 일 한 줄에 하나(줄바꿈으로 구분, 번호는 화면이 붙인다)
         ★줄 상태는 따로 칸을 두지 않고 «그 줄 끝 글자»로 — 「… 완료」 / 「… 취소」 (대표자 일정과 같은 규칙. 끝에 아무것도 없으면 미완료)
         지우기 = ACTION_YN 'N'
     · 고치기·체크는 본인 것만(서버가 USER_ID 로 막는다) · 읽기는 회사 직원 누구나
     화면 = 직원관리 ▸ 직원 업무일지 (mangr/empWorkLog.jsp) · 자바 = /emp/wlList.do · /emp/wlSave.do · 매퍼 = User_SQL.xml 「직원 업무일지(작성)」 묶음
     예전 메신저 글로 쓴 일지는 그대로 읽어 함께 보인다(읽기 전용) — 같은 직원·날짜에 이 표의 일지가 있으면 이 표가 앞선다.
   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접, 한 번. 두 번 실행해도 안전(IF OBJECT_ID … IS NULL).
          성공하면 저절로 COMMIT, 중간에 오류가 나면 저절로 ROLLBACK 하고 오류 글을 보여 준다.
   ===================================================================== */
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
BEGIN TRY
    BEGIN TRAN;

    IF OBJECT_ID('dbo.TBL_EMP_WORKLOG','U') IS NULL
    CREATE TABLE dbo.TBL_EMP_WORKLOG (
        WL_SEQ      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        COMP_CD     VARCHAR(10)    NOT NULL,
        USER_ID     VARCHAR(50)    NOT NULL,
        WORK_DT     CHAR(8)        NOT NULL,                 -- yyyymmdd (일지 날짜)
        CONTENT     NVARCHAR(MAX)  NULL,                     -- 한 줄에 하나 · 줄 끝 「 완료」/「 취소」 = 상태
        ACTION_YN   CHAR(1)        NOT NULL DEFAULT 'Y',
        REG_DTTM    VARCHAR(19)    NULL, REG_USER NVARCHAR(50) NULL, REG_IP VARCHAR(50) NULL,
        UPD_DTTM    VARCHAR(19)    NULL, UPD_USER NVARCHAR(50) NULL, UPD_IP VARCHAR(50) NULL
    );

    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_EMP_WORKLOG_COMP_DT' AND object_id=OBJECT_ID('dbo.TBL_EMP_WORKLOG'))
        CREATE INDEX IX_EMP_WORKLOG_COMP_DT ON dbo.TBL_EMP_WORKLOG (COMP_CD, WORK_DT, USER_ID);

    COMMIT;
    PRINT N'완료 — TBL_EMP_WORKLOG 준비됨 (이미 있었다면 그대로 두었습니다)';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    PRINT N'실패 — 되돌렸습니다 : ' + ERROR_MESSAGE();
END CATCH;
