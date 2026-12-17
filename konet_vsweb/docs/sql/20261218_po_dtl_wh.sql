-- 발주서 줄별 입고 창고 (2026-12-18)
-- TBL_PO_DTL 에 WH_CD 칸 하나를 더한다. 비어 있으면 발주서 머리의 입고 창고(TBL_PO_MST.WH_CD)를 따른다.
-- 기존 자료는 바뀌지 않는다. 두 번 실행해도 안전하다.
IF COL_LENGTH('dbo.TBL_PO_DTL','WH_CD') IS NULL
    ALTER TABLE dbo.TBL_PO_DTL ADD WH_CD VARCHAR(20) NULL;
GO
-- 확인 : 20 이 나오면 된 것
SELECT COL_LENGTH('dbo.TBL_PO_DTL','WH_CD') AS whCdLen;
