/* =====================================================================
   카톡 업무 대장 — 건 문서 첨부 (2026-12-03 신설) — ⛔새 WAR(또는 재빌드)를 올리기 <전에> 운영DB(KOLGSDB)에서 한 번 실행. 재실행 안전.
   먼저 docs/sql/20261203_talk.sql (TBL_TALK_MSG · TBL_TALK_CASE)이 실행돼 있어야 한다.

   사용자 요청 「본인한테 오는 카톡 내용 및 문서(파일) 저장하여 프로그램으로 가져오고 싶다」 → 「PC 카톡 받은 파일 폴더 연결」.
     · 화면이 PC 카톡 받은 파일 폴더에서 고른 문서(pdf · 엑셀 · 한글 · 워드 …)를 건에 붙인다. 사진은 종전대로 TBL_TALK_PHOTO(줄인 JPEG).
     · 문서는 줄일 수 없어 600KB 조각으로 나눠 올린다(운영 nginx 요청 크기 1MB 한도) — 첫 조각이 줄을 만들고(DONE_YN N),
       다음 조각이 FILE_DATA 뒤에 이어 붙고, 마지막 조각에서 크기가 FILE_BYTES 와 같으면 DONE_YN Y. 목록·내려받기는 Y 만 본다.
       올리다 만 줄(N)은 하루 지나면 다음 올리기 때 프로그램이 지운다. 한 파일 20MB · 한 건 30개까지.
     · 이 표가 없어도 카톡 업무 대장의 나머지(대화 · 건 · 사진 · 폴더에서 사진·대화 가져오기)는 그대로 돈다 — 건 상세에 「문서 표가 아직 없습니다」만 뜬다.
   ===================================================================== */
SET XACT_ABORT ON;
BEGIN TRAN;

IF OBJECT_ID('dbo.TBL_TALK_FILE','U') IS NULL
CREATE TABLE dbo.TBL_TALK_FILE (
    FILE_SEQ   BIGINT IDENTITY(1,1) NOT NULL,
    COMP_CD    VARCHAR(10)    NOT NULL,
    CASE_SEQ   INT            NOT NULL,                 -- 붙은 건(TBL_TALK_CASE)
    FILE_NM    NVARCHAR(200)  NOT NULL,                 -- 파일 이름(확장자 포함)
    FILE_EXT   VARCHAR(10)    NOT NULL,                 -- 소문자 확장자(pdf · xlsx …) — 프로그램이 허용 목록으로 거른다
    FILE_BYTES INT            NOT NULL,                 -- 파일 전체 크기(다 올라왔는지 확인)
    FILE_DATA  VARBINARY(MAX) NOT NULL,                 -- 파일 내용 — 조각이 이어 붙는다
    DONE_YN    CHAR(1)        NOT NULL CONSTRAINT DF_TALK_FILE_DONE DEFAULT 'N',   -- Y = 다 올라옴
    FILE_DTTM  DATETIME       NULL,                     -- PC 에서 그 파일을 받은(고친) 때 — 카톡에서 받은 때의 짐작
    REG_USER   VARCHAR(50)    NULL,
    REG_DTTM   DATETIME       NOT NULL CONSTRAINT DF_TALK_FILE_REG DEFAULT GETDATE(),
    CONSTRAINT PK_TALK_FILE PRIMARY KEY CLUSTERED (FILE_SEQ)
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TALK_FILE_CASE' AND object_id = OBJECT_ID('dbo.TBL_TALK_FILE'))
    CREATE INDEX IX_TALK_FILE_CASE ON dbo.TBL_TALK_FILE (COMP_CD, CASE_SEQ, FILE_SEQ) INCLUDE (DONE_YN, FILE_NM, FILE_BYTES);

COMMIT;

/* 확인 */
SELECT 'TBL_TALK_FILE' AS tbl, COUNT(*) AS cols FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TBL_TALK_FILE';
/* 기대 : 11 */
