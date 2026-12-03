/* =====================================================================
   카톡 업무 대장 — 건 사진 첨부 (2026-12-03 신설) — ⛔새 WAR(또는 재빌드)를 올리기 <전에> 운영DB(KOLGSDB)에서 한 번 실행. 재실행 안전.
   먼저 docs/sql/20261203_talk.sql (TBL_TALK_MSG · TBL_TALK_CASE)이 실행돼 있어야 한다.

   사용자 요청 「사진 첨부 기능도 추가해주고」.
     · 카톡 「대화 내용 내보내기」 PC 파일에는 사진이 들어 있지 않다(「사진」 글자만) → 문제 건의 파손·오배송 사진은 건에 따로 붙인다.
     · 화면이 사진을 줄여서(긴 변 1600, JPEG) 한 장씩 올린다 — 운영 nginx 요청 크기 1MB 한도. 사진함(TBL_PHOTO)과 같은 방식으로 «DB 에 그림» 을 둔다.
       사진함은 한 달 뒤 지워지지만 이 표는 지우지 않는다(건의 증빙).
     · 이 표가 없어도 카톡 업무 대장의 나머지는 그대로 돈다 — 건 상세에 「사진 표가 아직 없습니다」만 뜬다.
   ===================================================================== */
SET XACT_ABORT ON;
BEGIN TRAN;

IF OBJECT_ID('dbo.TBL_TALK_PHOTO','U') IS NULL
CREATE TABLE dbo.TBL_TALK_PHOTO (
    PHOTO_SEQ  BIGINT IDENTITY(1,1) NOT NULL,
    COMP_CD    VARCHAR(10)    NOT NULL,
    CASE_SEQ   INT            NOT NULL,                 -- 붙은 건(TBL_TALK_CASE)
    FILE_NM    NVARCHAR(200)  NULL,                     -- 올린 파일 이름(참고) — 붙여넣은 그림은 비어 있다
    IMG_W      INT            NULL,
    IMG_H      INT            NULL,
    IMG_BYTES  INT            NULL,
    IMG        VARBINARY(MAX) NOT NULL,                 -- 줄인 사진(JPEG)
    THUMB      VARBINARY(MAX) NULL,                     -- 목록용 작은 그림(JPEG)
    REG_USER   VARCHAR(50)    NULL,
    REG_DTTM   DATETIME       NOT NULL CONSTRAINT DF_TALK_PHOTO_REG DEFAULT GETDATE(),
    CONSTRAINT PK_TALK_PHOTO PRIMARY KEY CLUSTERED (PHOTO_SEQ)
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TALK_PHOTO_CASE' AND object_id = OBJECT_ID('dbo.TBL_TALK_PHOTO'))
    CREATE INDEX IX_TALK_PHOTO_CASE ON dbo.TBL_TALK_PHOTO (COMP_CD, CASE_SEQ, PHOTO_SEQ);

COMMIT;

/* 확인 */
SELECT 'TBL_TALK_PHOTO' AS tbl, COUNT(*) AS cols FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TBL_TALK_PHOTO';
/* 기대 : 11 */
