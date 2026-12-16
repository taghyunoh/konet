/* =====================================================================
   창고 — 사업장(본사 · 어비리 · 장서리) 묶음 (2026-12-16 사용자 「창고별 재고관리 변경작업 — 본사 1A·1B·1C / 어비리 2A·2B·2C / 장서리 3A·3B·3C 명칭 및 코드 관리하게」
                                               · 「이력 때문에 최초입고 어디인지 알아야 하고 그다음 본사로 출고할지 판단」 · 「최초 본사가 될지 지사가 될지」)
     · TBL_WH_MST.SITE_NM : 그 창고가 속한 사업장 이름(본사 · 어비리 · 장서리 …). 화면(창고 관리)에서 고친다
     · TBL_WH_MST.HQ_YN   : 본사 창고인지(Y) — 「본사 재고」「지사 → 본사 이동」을 셀 때 쓴다
     · 씨앗               : 1A~3C 아홉 창고. ★「사용 = 아니오」로 넣는다 — 지금 운영 중인 전표 화면의 창고 고르기에는 안 나온다.
                            쓰기 시작할 때 창고 관리에서 「사용 = 예」로 켠다(이름·코드도 그 화면에서 더하고 고친다)
   ★기존 자료는 하나도 안 바꾼다 — 지금 재고(원장 3만여 줄)는 전부 WH1(제1창고) 그대로. 기존 재고를 어느 창고 것으로 볼지는 따로 정한다.
   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접. 두 번 실행해도 안전. 칸은 NULL 허용이라 지금 돌고 있는 프로그램에는 영향이 없다.
   되돌리기 : 맨 아래.
   ===================================================================== */
IF COL_LENGTH('dbo.TBL_WH_MST','SITE_NM') IS NULL ALTER TABLE dbo.TBL_WH_MST ADD SITE_NM NVARCHAR(50) NULL;
IF COL_LENGTH('dbo.TBL_WH_MST','HQ_YN')   IS NULL ALTER TABLE dbo.TBL_WH_MST ADD HQ_YN   CHAR(1)      NULL;
GO
;WITH S AS ( SELECT * FROM (VALUES
     ('1A', N'본사 1A',   N'본사',   'Y', 110), ('1B', N'본사 1B',   N'본사',   'Y', 120), ('1C', N'본사 1C',   N'본사',   'Y', 130),
     ('2A', N'어비리 2A', N'어비리', 'N', 210), ('2B', N'어비리 2B', N'어비리', 'N', 220), ('2C', N'어비리 2C', N'어비리', 'N', 230),
     ('3A', N'장서리 3A', N'장서리', 'N', 310), ('3B', N'장서리 3B', N'장서리', 'N', 320), ('3C', N'장서리 3C', N'장서리', 'N', 330)
   ) v (WH_CD, WH_NM, SITE_NM, HQ_YN, SORT_ORD) )
INSERT INTO dbo.TBL_WH_MST (COMP_CD, WH_CD, WH_NM, DEFAULT_YN, SORT_ORD, USE_YN, SITE_NM, HQ_YN, REG_DTTM, REG_USER)
SELECT 'W1234567', S.WH_CD, S.WH_NM, 'N', S.SORT_ORD, 'N', S.SITE_NM, S.HQ_YN, CONVERT(VARCHAR(19),GETDATE(),120), 'seed'
  FROM S
 WHERE NOT EXISTS (SELECT 1 FROM dbo.TBL_WH_MST t WHERE t.COMP_CD = 'W1234567' AND t.WH_CD = S.WH_CD);
GO
/* ── 확인 ── */
SELECT COMP_CD, WH_CD, WH_NM, SITE_NM, HQ_YN, DEFAULT_YN, SORT_ORD, USE_YN FROM dbo.TBL_WH_MST WHERE COMP_CD = 'W1234567' ORDER BY SORT_ORD, WH_CD;

/* ── 되돌리기 (필요할 때만 · 그 창고에 원장 줄이 없을 때만 지운다) ──
DELETE w FROM dbo.TBL_WH_MST w
 WHERE w.COMP_CD = 'W1234567' AND w.WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C') AND w.REG_USER = 'seed'
   AND NOT EXISTS (SELECT 1 FROM dbo.TBL_STOCK_LEDGER l WHERE l.COMP_CD = w.COMP_CD AND l.WH_CD = w.WH_CD);
ALTER TABLE dbo.TBL_WH_MST DROP COLUMN SITE_NM, HQ_YN;
*/
