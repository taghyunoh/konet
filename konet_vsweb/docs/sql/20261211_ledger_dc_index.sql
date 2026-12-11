/* =====================================================================
   거래처 원장 — 출고장코드가 있는 거래처(삼성웰스토리 7곳 · 토더 · 대상 · 동원)를 빠르게  (2026-12-11 사용자 「삼성웰스토리 원장도 빠르게 해줘」)

   왜 느린가 (운영 DB 실행계획 실측) — 판매등록 · 수금등록 · 지급등록이 같이 쓰는 원장 조회(selectCustLedger)가
     ① 출고(TBL_SHIPOUT_MST 22만 줄)에서 «토더 발주(PROD_KIND='TD') 이면서 그 출고장» 줄을 찾을 때, 출고장으로 찾는 색인이 없어
        그 출고장의 출고 줄을 전부 꺼내(평택 E500 = 30,955줄) 한 줄씩 본문을 다시 읽어 TD 인지 본다 — 결과는 0줄인데 3만 번을 읽는다
     ② 정산서(TBL_SALES_MST 4만7천 줄)를 통째로 읽어 그 출고장 것(평택 18,847줄)만 더한다
   ⇒ 색인 2개. 조회 문장은 그대로다(이미 색인을 탈 수 있는 꼴 — s.DC_CD = @CL_DC · o.PROD_KIND = 'TD' AND o.DC_CD = @CL_DC).

   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접 실행한다. 두 번 실행해도 안전(이름으로 확인). WAR 와 순서 상관없음 — 돌리는 즉시 반영.
   ⚠SQL Server 2012 Standard 라 만드는 동안(출고 표 몇 초 · 정산서 표 1초 안쪽) 그 표에 «쓰기»가 잠깐 기다린다 — 읽기는 된다.
     출고장·정산서 엑셀을 올리는 중이 아닐 때 돌릴 것.
   되돌리기 : 맨 아래 DROP 두 줄(주석).
   ===================================================================== */

/* ① 출고 — 상품 갈래(TD·TC·DC) + 출고장으로 바로 찾는다. 삼성웰스토리는 TD 줄이 없어 «0줄»을 바로 안다 */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SHIPOUT_KIND_DC' AND object_id = OBJECT_ID('dbo.TBL_SHIPOUT_MST'))
  CREATE NONCLUSTERED INDEX IX_SHIPOUT_KIND_DC
      ON dbo.TBL_SHIPOUT_MST (PROD_KIND, DC_CD, ACTION_YN)
 INCLUDE (COMP_CD, DLV_DT);
GO

/* ② 정산서 — 출고장으로 바로 찾고, 원장에 쓰는 칸(납품일 · 출고일 · 매출액)을 색인에 같이 실어 본문을 안 읽는다 */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SALES_DC' AND object_id = OBJECT_ID('dbo.TBL_SALES_MST'))
  CREATE NONCLUSTERED INDEX IX_SALES_DC
      ON dbo.TBL_SALES_MST (DC_CD, ACTION_YN)
 INCLUDE (COMP_CD, DLV_DT, OUT_DT, SALE_AMT);
GO

/* 확인 — 두 줄이 나오면 된다 */
SELECT t.name AS tbl, i.name AS idx, i.type_desc
  FROM sys.indexes i JOIN sys.tables t ON t.object_id = i.object_id
 WHERE i.name IN ('IX_SHIPOUT_KIND_DC', 'IX_SALES_DC');

/* 되돌리기
DROP INDEX IX_SHIPOUT_KIND_DC ON dbo.TBL_SHIPOUT_MST;
DROP INDEX IX_SALES_DC ON dbo.TBL_SALES_MST;
*/
