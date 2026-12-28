/* ============================================================
   ★[안 씀] 20261228_login_his.sql (TBL_LOGIN_HIS) 로 바뀌었다 — 이 파일은 실행하지 않는다.
   로그인 이력 — TBL_LOGIN_LOG  (2026-12-28)
   웹·모바일의 로그인 성공 · 실패 · 로그아웃을 한 줄씩 남긴다.
   화면 = 기준정보관리 ▸ 로그인 이력 (총괄관리자만)
   · 비밀번호는 남기지 않는다.
   · 다시 실행해도 안전하다.
   · 이 표가 없어도 로그인은 그대로 된다 — 기록만 안 남는다.
   ============================================================ */
IF OBJECT_ID('dbo.TBL_LOGIN_LOG','U') IS NULL
BEGIN
  CREATE TABLE dbo.TBL_LOGIN_LOG (
    LOG_SEQ     BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_LOGIN_LOG PRIMARY KEY,
    COMP_CD     NVARCHAR(20)  NOT NULL,          -- 회사코드 (실패는 입력한 값)
    USER_ID     NVARCHAR(50)  NOT NULL,          -- 아이디 (없는 아이디는 앞 3글자 + ***)
    LOG_GB      CHAR(1)       NOT NULL,          -- S 로그인 / F 실패 / O 로그아웃
    FAIL_CD     VARCHAR(10)   NULL,              -- 10000 없는 아이디 / 10002 사용 중지 / 20000 비밀번호 / 90001 오류
    APP_GB      CHAR(1)       NOT NULL,          -- W 웹 / M 모바일
    CONN_IP     NVARCHAR(50)  NULL,
    USER_AGENT  NVARCHAR(300) NULL,              -- 브라우저·기기 정보
    REG_DTTM    DATETIME      NOT NULL CONSTRAINT DF_LOGIN_LOG_DTTM DEFAULT GETDATE()
  );
  CREATE INDEX IX_LOGIN_LOG_KEY ON dbo.TBL_LOGIN_LOG (COMP_CD, REG_DTTM);
END
GO
