-- =====================================================================
-- 기타입고처 (2026-12-29 사용자 「창고 관리에서 추가 등록해서 창고별현황·창고이동에는 변동 없고 기타입고처로 등록해 입고창고 콤보로 뜨게」)
--   · 판매처로 바로 가는 발주의 «받는 곳» 목록. 등록 = 기준정보 ▸ 창고 관리, 고르기 = 발주서 관리·매입전환의 「입고 창고」 콤보
--   ★창고 표(TBL_WH_MST)와 «다른 표»다 — 그래서 창고별 재고현황·창고 이동·판매·재고 조정에는 나오지 않는다.
--     고른 이름·주소는 발주서의 TBL_PO_MST.DLV_TO 에 글로 남고, 재고는 기본창고로 잡힌다.
--   ★두 번 실행해도 안전. 기존 자료는 안 바꾼다.  실행 : 사용자가 운영 DB(KOLGSDB)에서 직접.
--   되돌리기 : DROP TABLE dbo.TBL_DLV_PLACE;
-- =====================================================================
IF OBJECT_ID('dbo.TBL_DLV_PLACE','U') IS NULL
CREATE TABLE dbo.TBL_DLV_PLACE (
  COMP_CD   VARCHAR(20)   NOT NULL,
  DLV_CD    VARCHAR(20)   NOT NULL,
  DLV_NM    NVARCHAR(80)  NOT NULL,
  DLV_ADDR  NVARCHAR(200) NULL,
  SORT_ORD  INT           NOT NULL CONSTRAINT DF_DLV_PLACE_SORT DEFAULT 0,
  USE_YN    CHAR(1)       NOT NULL CONSTRAINT DF_DLV_PLACE_USE  DEFAULT 'Y',
  REG_DTTM  VARCHAR(19)   NULL, REG_USER NVARCHAR(50) NULL, REG_IP NVARCHAR(50) NULL,
  UPD_DTTM  VARCHAR(19)   NULL, UPD_USER NVARCHAR(50) NULL, UPD_IP NVARCHAR(50) NULL,
  CONSTRAINT PK_TBL_DLV_PLACE PRIMARY KEY (COMP_CD, DLV_CD)
);
GO
-- 확인 : 오류 없이 0 이상이 나오면 된 것
SELECT COUNT(*) AS cnt FROM dbo.TBL_DLV_PLACE;
