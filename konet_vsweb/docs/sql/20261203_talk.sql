/* =====================================================================
   카톡 업무 대장 (2026-12-03 신설) — ⛔새 WAR(또는 재빌드)를 올리기 <전에> 운영DB(KOLGSDB)에서 한 번 실행. 재실행 안전.

   사용자 요청 「코네트 업무는 주로 카톡으로 문의·주문·문제 내용을 주고받는다 — 효과적으로 관리할 방법」
     → 카톡 일반 대화방은 프로그램이 직접 읽을 공식 방법이 없다. 「대화 내용 내보내기」 파일을 올려
       메시지를 쌓고, 그중 업무가 되는 것을 「주문 / 문의 / 문제」 건으로 올려 처리 상태를 따라간다.
     · 대화방은 직원끼리의 방(사용자 확인). 거래처는 방이 아니라 «건» 에 붙인다.
     · 같은 파일을 여러 번 올려도 중복되지 않는다 — MSG_HASH(방+일시+보낸이+내용+같은 분 안 순번)가 같으면 안 넣는다.

   표 2개 — COMP_CD 로 회사를 가른다(다중회사).
     TBL_TALK_MSG   올린 메시지 (한 줄 = 메시지 하나)
     TBL_TALK_CASE  업무 건 (메시지 여러 개가 한 건에 붙는다 — TBL_TALK_MSG.CASE_SEQ)

   STATUS : R 접수 → P 처리중 → D 완료 / 삭제 = ACTION_YN 'N' (메시지는 남고 건에서만 풀린다)
   ===================================================================== */
SET XACT_ABORT ON;
BEGIN TRAN;

IF OBJECT_ID('dbo.TBL_TALK_MSG','U') IS NULL
CREATE TABLE dbo.TBL_TALK_MSG (
    MSG_SEQ    BIGINT IDENTITY(1,1) NOT NULL,
    COMP_CD    VARCHAR(10)    NOT NULL,
    ROOM_NM    NVARCHAR(100)  NOT NULL,                 -- 대화방 이름(내보내기 파일 첫 줄)
    MSG_DT     CHAR(8)        NOT NULL,                 -- YYYYMMDD
    MSG_TM     CHAR(5)        NOT NULL,                 -- HH:MM (내보내기 파일은 분까지만 있다)
    SENDER     NVARCHAR(50)   NOT NULL,
    CONTENT    NVARCHAR(MAX)  NOT NULL,
    MSG_HASH   CHAR(40)       NOT NULL,                 -- SHA-1 — 중복 올리기 방지 열쇠
    CASE_SEQ   INT            NULL,                     -- 붙은 건(TBL_TALK_CASE). NULL = 건 미등록
    REG_USER   VARCHAR(50)    NULL,                     -- 올린 사람
    REG_DTTM   DATETIME       NOT NULL CONSTRAINT DF_TALK_MSG_REG DEFAULT GETDATE(),
    CONSTRAINT PK_TALK_MSG PRIMARY KEY CLUSTERED (MSG_SEQ)
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_TALK_MSG_HASH' AND object_id = OBJECT_ID('dbo.TBL_TALK_MSG'))
    CREATE UNIQUE INDEX UX_TALK_MSG_HASH ON dbo.TBL_TALK_MSG (COMP_CD, MSG_HASH);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TALK_MSG_DT' AND object_id = OBJECT_ID('dbo.TBL_TALK_MSG'))
    CREATE INDEX IX_TALK_MSG_DT ON dbo.TBL_TALK_MSG (COMP_CD, MSG_DT, MSG_TM, MSG_SEQ) INCLUDE (CASE_SEQ);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TALK_MSG_CASE' AND object_id = OBJECT_ID('dbo.TBL_TALK_MSG'))
    CREATE INDEX IX_TALK_MSG_CASE ON dbo.TBL_TALK_MSG (COMP_CD, CASE_SEQ) WHERE CASE_SEQ IS NOT NULL;

IF OBJECT_ID('dbo.TBL_TALK_CASE','U') IS NULL
CREATE TABLE dbo.TBL_TALK_CASE (
    CASE_SEQ   INT IDENTITY(1,1) NOT NULL,
    COMP_CD    VARCHAR(10)    NOT NULL,
    CASE_GB    VARCHAR(3)     NOT NULL,                 -- ORD 주문 / ASK 문의 / ISS 문제
    TITLE      NVARCHAR(200)  NOT NULL,
    CUST_CD    NVARCHAR(20)   NULL,                     -- 거래처 코드(마스터에서 고른 경우)
    CUST_NM    NVARCHAR(100)  NULL,                     -- 거래처 이름(손으로 쓴 이름도 받는다)
    MGR_NM     NVARCHAR(50)   NULL,                     -- 담당
    CASE_DT    CHAR(8)        NOT NULL,                 -- 건 일자 = 붙인 메시지 중 가장 이른 날
    STATUS     CHAR(1)        NOT NULL CONSTRAINT DF_TALK_CASE_STS DEFAULT 'R',
    MEMO       NVARCHAR(2000) NULL,                     -- 처리 메모
    DOC_NO     NVARCHAR(50)   NULL,                     -- 관련 전표 번호(지금은 글자로만 — 전표 연결은 다음 단계)
    DONE_DTTM  DATETIME       NULL,
    DONE_USER  VARCHAR(50)    NULL,
    ACTION_YN  CHAR(1)        NOT NULL CONSTRAINT DF_TALK_CASE_ACT DEFAULT 'Y',
    REG_USER   VARCHAR(50)    NULL,
    REG_DTTM   DATETIME       NOT NULL CONSTRAINT DF_TALK_CASE_REG DEFAULT GETDATE(),
    UPD_USER   VARCHAR(50)    NULL,
    UPD_DTTM   DATETIME       NULL,
    CONSTRAINT PK_TALK_CASE PRIMARY KEY CLUSTERED (CASE_SEQ)
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TALK_CASE_Q' AND object_id = OBJECT_ID('dbo.TBL_TALK_CASE'))
    CREATE INDEX IX_TALK_CASE_Q ON dbo.TBL_TALK_CASE (COMP_CD, ACTION_YN, STATUS, CASE_DT);

COMMIT;

/* 확인 */
SELECT 'TBL_TALK_MSG' AS tbl, COUNT(*) AS cols FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TBL_TALK_MSG'
UNION ALL
SELECT 'TBL_TALK_CASE', COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TBL_TALK_CASE';
/* 기대 : TBL_TALK_MSG 11 · TBL_TALK_CASE 18 */
