/* ============================================================
   로그인 이력 — TBL_LOGIN_HIS  (2026-12-28)
   위너넷(WNN)의 TBL_LOGIN_HIS 와 같은 칸 구성.
     HOSP_CD · HOSP_NM → COMP_CD · COMP_NM (코네트는 회사)
     WINNER_YN         → ADMIN_YN          (관리자 회사 여부)
     끝의 두 칸 LOG_GB · APP_GB 는 코네트에만 있다 (로그아웃 · 웹/모바일 구분)
   · 비밀번호는 남기지 않는다.
   · 먼저 만들었던 TBL_LOGIN_LOG 의 기록은 이 표를 «처음 만들 때 한 번» 옮긴다. 옛 표는 지우지 않는다.
   · 다시 실행해도 안전하다. 이 표가 없어도 로그인은 그대로 된다 — 기록만 안 남는다.
   ============================================================ */
SET XACT_ABORT ON;
IF OBJECT_ID('dbo.TBL_LOGIN_HIS','U') IS NULL
BEGIN
  BEGIN TRAN;
  CREATE TABLE dbo.TBL_LOGIN_HIS (
    LOG_SEQ     BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_LOGIN_HIS PRIMARY KEY,
    LOGIN_DTTM  DATETIME      NOT NULL CONSTRAINT DF_LOGIN_HIS_DTTM DEFAULT GETDATE(),
    COMP_CD     NVARCHAR(20)  NOT NULL,          -- 회사코드 (실패는 입력한 값)
    COMP_NM     NVARCHAR(100) NULL,              -- 회사명 (그때 이름)
    USER_ID     NVARCHAR(50)  NOT NULL,          -- 아이디 (없는 아이디는 앞 3글자 + ***)
    USER_NM     NVARCHAR(50)  NULL,              -- 이름 (그때 이름)
    ADMIN_YN    CHAR(1)       NULL,              -- 관리자 회사 여부 Y/N
    RESULT_YN   CHAR(1)       NOT NULL,          -- Y 성공 / N 실패
    RESULT_CD   VARCHAR(10)   NULL,              -- 00000 정상 / 10000 없는 아이디 / 10002 사용 중지 / 20000 비밀번호 / 90001 오류
    RESULT_MSG  NVARCHAR(200) NULL,              -- 화면에 보여 준 문구
    CONN_IP     NVARCHAR(50)  NULL,
    USER_AGENT  NVARCHAR(300) NULL,              -- 브라우저·기기 정보
    LOG_GB      CHAR(1)       NOT NULL CONSTRAINT DF_LOGIN_HIS_LOGGB DEFAULT 'I',   -- I 로그인 / O 로그아웃
    APP_GB      CHAR(1)       NOT NULL CONSTRAINT DF_LOGIN_HIS_APPGB DEFAULT 'W'    -- W 웹 / M 모바일
  );
  CREATE INDEX IX_LOGIN_HIS_KEY ON dbo.TBL_LOGIN_HIS (COMP_CD, LOGIN_DTTM);

  IF OBJECT_ID('dbo.TBL_LOGIN_LOG','U') IS NOT NULL
    EXEC('INSERT INTO dbo.TBL_LOGIN_HIS (LOGIN_DTTM, COMP_CD, COMP_NM, USER_ID, USER_NM, ADMIN_YN, RESULT_YN, RESULT_CD, RESULT_MSG, CONN_IP, USER_AGENT, LOG_GB, APP_GB)
      SELECT g.REG_DTTM, g.COMP_CD,
             (SELECT TOP 1 c.COMP_NM FROM dbo.TBL_COMP_MST c WHERE c.COMP_CD = g.COMP_CD AND c.ACTION_YN = ''Y''),
             g.USER_ID,
             (SELECT TOP 1 u.USER_NM FROM dbo.TBL_USER_MST u WHERE u.COMP_CD = g.COMP_CD AND LTRIM(RTRIM(u.USER_ID)) = g.USER_ID),
             ISNULL((SELECT TOP 1 CASE WHEN c.COMMST_YN = ''Y'' THEN ''Y'' ELSE ''N'' END FROM dbo.TBL_COMP_MST c WHERE c.COMP_CD = g.COMP_CD AND c.ACTION_YN = ''Y''), ''N''),
             CASE WHEN g.LOG_GB = ''F'' THEN ''N'' ELSE ''Y'' END,
             CASE WHEN g.LOG_GB = ''F'' THEN g.FAIL_CD ELSE ''00000'' END,
             CASE WHEN g.LOG_GB = ''O'' THEN N''로그아웃'' WHEN g.LOG_GB = ''S'' THEN N''정상적 처리 되었습니다.''
                  WHEN g.FAIL_CD = ''10000'' THEN N''사용자 정보가 존재하지 않습니다.'' WHEN g.FAIL_CD = ''10002'' THEN N''사용이 중지된 계정입니다. 관리자에게 문의하세요.''
                  WHEN g.FAIL_CD = ''20000'' THEN N''비밀번호를 확인하세요.'' ELSE N''로그인 처리 중 오류가 발생했습니다.'' END,
             g.CONN_IP, g.USER_AGENT, CASE WHEN g.LOG_GB = ''O'' THEN ''O'' ELSE ''I'' END, g.APP_GB
        FROM dbo.TBL_LOGIN_LOG g ORDER BY g.LOG_SEQ');
  COMMIT;
END
GO

/* 새 화면에서 기록이 잘 나오는 것을 확인한 뒤, 옛 표를 지우려면 아래 줄만 따로 실행한다.
DROP TABLE dbo.TBL_LOGIN_LOG;
*/
