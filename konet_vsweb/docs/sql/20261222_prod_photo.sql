/* =====================================================================
   상품코드 사진 (2026-12-22 신설) — ⛔새 WAR(또는 재빌드)를 올리기 <전에> 운영DB(KOLGSDB)에서 한 번 실행. 재실행 안전.

   사용자 요청 「konet 상품코드에 상품사진을 넣고 싶어하는데」 → 「코드당 최대 2장인데 사용자는 한 장 이야기함」 → 「이대로 만들어줘」.
     · 상품코드 한 개에 사진 최대 2장 — SORT_NO 1 = 대표(목록에 작은 그림으로 보인다) · 2 = 추가.
       「최대 2장」은 화면만이 아니라 이 표에 걸어 둔다 : CHECK (SORT_NO IN (1,2)) + UNIQUE (COMP_CD, PROD_CD, SORT_NO).
     · 화면이 사진을 줄여서(긴 변 1000px · JPEG) 올린다 — 원본은 저장하지 않는다. 목록용 작은 그림(THUMB, 긴 변 300px)을 따로 둔다.
       사진함(TBL_PHOTO) · 카톡 업무 대장(TBL_TALK_PHOTO)과 같은 방식으로 «DB 에 그림» 을 둔다(VARBINARY(MAX)).
       서버를 옮겨도(kotline.co.kr 이전 예정) DB 는 그대로라 사진이 따라온다. 사진함처럼 한 달 뒤 지우지 않는다.
     · 상품 표(TBL_PROD_MST)에 칸을 넣지 않고 표를 따로 둔다 — 상품 목록을 읽을 때 그림 자료가 딸려 오면 느려진다.
       열쇠는 상품코드(PROD_CD)다 — 상품을 지웠다가 되살려도(이력 보존 삭제) 사진은 남아 있다.
     · 용량 어림 : 한 장 약 80KB(사진 + 작은 그림). 상품 2,371개에 한 장씩 약 190MB · 두 장씩 약 380MB (2026-12-22 사진함 실측에서 어림).
     · 이 표가 없어도 상품코드 화면의 나머지는 그대로 돈다 — 수정 창의 사진 칸에 「사진 표가 아직 없습니다」만 뜬다.
   ===================================================================== */
SET XACT_ABORT ON;
BEGIN TRAN;

IF OBJECT_ID('dbo.TBL_PROD_PHOTO','U') IS NULL
CREATE TABLE dbo.TBL_PROD_PHOTO (
    PHOTO_SEQ  BIGINT IDENTITY(1,1) NOT NULL,
    COMP_CD    VARCHAR(10)    NOT NULL,
    PROD_CD    NVARCHAR(40)   NOT NULL,                 -- 상품코드 (TBL_PROD_MST.PROD_CD 와 같은 타입)
    SORT_NO    INT            NOT NULL,                 -- 1 = 대표 · 2 = 추가
    FILE_NM    NVARCHAR(200)  NULL,                     -- 올린 파일 이름(참고) — 붙여넣은 그림은 비어 있다
    IMG_W      INT            NULL,
    IMG_H      INT            NULL,
    IMG_BYTES  INT            NULL,
    IMG        VARBINARY(MAX) NOT NULL,                 -- 줄인 사진(JPEG · 긴 변 1000px)
    THUMB      VARBINARY(MAX) NULL,                     -- 목록용 작은 그림(JPEG · 긴 변 300px)
    REG_DTTM   VARCHAR(19)    NULL,                     -- 'YYYY-MM-DD HH:MM:SS' — 사진을 바꾸면 같이 바뀐다(화면이 그림 캐시를 가르는 값)
    REG_USER   NVARCHAR(50)   NULL,
    CONSTRAINT PK_TBL_PROD_PHOTO PRIMARY KEY CLUSTERED (PHOTO_SEQ),
    CONSTRAINT CK_TBL_PROD_PHOTO_SORT CHECK (SORT_NO IN (1, 2)),
    CONSTRAINT UQ_TBL_PROD_PHOTO UNIQUE (COMP_CD, PROD_CD, SORT_NO)
);

COMMIT;

/* 확인 */
SELECT 'TBL_PROD_PHOTO' AS tbl, COUNT(*) AS cols FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TBL_PROD_PHOTO';
/* 기대 : 12 */
