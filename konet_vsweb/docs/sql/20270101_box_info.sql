/* 박스 기본 정보 (2027-01-01) — 견적서관리 ▸ 박스 기본 정보
   거래처(삼성웰스토리)가 요구하는 「소모품 기본 정보」 양식을 채우기 위한 품목별 자료:
   제품 이미지(1024×1024) · 제조사(원산지) · 박스 입수 · 소재 · 중량 · 체적 · 공급센터 · 리드타임 · 배송 방법.
   ★여러 번 실행해도 됩니다(이미 있으면 건너뜁니다). 기존 표·자료는 건드리지 않습니다. */
IF OBJECT_ID('TBL_BOX_INFO', 'U') IS NULL
BEGIN
  CREATE TABLE TBL_BOX_INFO (
    BOX_SEQ     BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_TBL_BOX_INFO PRIMARY KEY,
    COMP_CD     VARCHAR(10)    NOT NULL,
    PROD_CD     NVARCHAR(30)   NULL,          -- 품목코드(있으면)
    PROD_NM     NVARCHAR(200)  NOT NULL,      -- 제품명(양식에 나가는 이름)
    SPEC        NVARCHAR(300)  NULL,          -- 제품 규격
    MAKER_NM    NVARCHAR(100)  NULL,          -- 제조사(원산지)
    PACK_QTY    DECIMAL(12,0)  NULL,          -- 박스 입수(EA)
    ORDER_UNIT  NVARCHAR(50)   NULL,          -- 발주 단위 글(예: 1,000EA/1박스) — 비면 입수로 만든다
    MATERIAL    NVARCHAR(50)   NULL,          -- 제품 소재
    WEIGHT_KG   DECIMAL(9,2)   NULL,          -- 중량(발주단위 기준)
    VOL_W       DECIMAL(9,1)   NULL,          -- 체적 가로(cm)
    VOL_D       DECIMAL(9,1)   NULL,          -- 체적 세로(cm)
    VOL_H       DECIMAL(9,1)   NULL,          -- 체적 높이(cm)
    CENTER_TXT  NVARCHAR(200)  NULL,          -- 공급센터
    LEAD_TXT    NVARCHAR(200)  NULL,          -- 리드타임
    SHIP_TXT    NVARCHAR(50)   NULL,          -- 배송 방법
    QUOTE_KEY   NVARCHAR(600)  NULL,          -- 견적서의 품목·규격(맞춰 본 것을 기억 — 다음에 같은 견적 줄이면 바로 찾는다)
    IMG         VARBINARY(MAX) NULL,          -- 제품 이미지(JPEG 1024×1024)
    IMG_W       INT            NULL,
    IMG_H       INT            NULL,
    IMG_BYTES   INT            NULL,
    IMG_DTTM    VARCHAR(19)    NULL,
    ACTION_YN   CHAR(1)        NOT NULL CONSTRAINT DF_TBL_BOX_INFO_ACTION DEFAULT 'Y',
    REG_DTTM    VARCHAR(19)    NULL,
    REG_USER    NVARCHAR(50)   NULL,
    UPD_DTTM    VARCHAR(19)    NULL,
    UPD_USER    NVARCHAR(50)   NULL
  );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_BOX_INFO_COMP' AND object_id = OBJECT_ID('TBL_BOX_INFO'))
  CREATE INDEX IX_TBL_BOX_INFO_COMP ON TBL_BOX_INFO (COMP_CD, ACTION_YN) INCLUDE (PROD_NM, PROD_CD);
GO
/* 만든 양식 이력 (2027-01-01 「2번이 작성되면 이력을 남기고 필요에 따라 조회 및 출력」)
   양식 엑셀을 만들 때마다 한 줄 — 그때의 머리글·품목 내용(REQ_JSON)을 그대로 남겨 다시 보고 · 다시 내려받고 · 인쇄한다. */
IF OBJECT_ID('TBL_BOX_FORM_HIST', 'U') IS NULL
BEGIN
  CREATE TABLE TBL_BOX_FORM_HIST (
    HIST_SEQ   BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_TBL_BOX_FORM_HIST PRIMARY KEY,
    COMP_CD    VARCHAR(10)    NOT NULL,
    DOC_NO     NVARCHAR(50)   NULL,          -- 견적서 문서번호
    RECV_NM    NVARCHAR(100)  NULL,          -- 수신(거래처)
    QUOTE_DT   VARCHAR(8)     NULL,          -- 견적일
    QUOTE_NM   NVARCHAR(200)  NULL,          -- 올린 견적서 파일 이름
    FORM_NM    NVARCHAR(200)  NULL,          -- 쓴 양식(거래처 요청 엑셀 이름 · 비면 기본 양식)
    FILE_NM    NVARCHAR(200)  NULL,          -- 만든 엑셀 파일 이름
    LINE_CNT   INT            NULL,          -- 품목 수
    SUM_AMT    DECIMAL(15,0)  NULL,          -- 매입가 합
    REQ_JSON   NVARCHAR(MAX)  NULL,          -- 그때의 머리글 · 품목 내용
    ACTION_YN  CHAR(1)        NOT NULL CONSTRAINT DF_TBL_BOX_FORM_HIST_ACTION DEFAULT 'Y',
    REG_DTTM   VARCHAR(19)    NULL,
    REG_USER   NVARCHAR(50)   NULL,
    REG_NM     NVARCHAR(50)   NULL
  );
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TBL_BOX_FORM_HIST_COMP' AND object_id = OBJECT_ID('TBL_BOX_FORM_HIST'))
  CREATE INDEX IX_TBL_BOX_FORM_HIST_COMP ON TBL_BOX_FORM_HIST (COMP_CD, ACTION_YN, HIST_SEQ DESC);
GO
SELECT 'TBL_BOX_INFO' AS 표, COUNT(*) AS 줄수 FROM TBL_BOX_INFO
UNION ALL SELECT 'TBL_BOX_FORM_HIST', COUNT(*) FROM TBL_BOX_FORM_HIST;
