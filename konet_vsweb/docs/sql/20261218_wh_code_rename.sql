-- 창고 코드 바꾸기 : 1A→A1 · 1B→A2 · 1C→A3 · 2A→B1 · 2B→B2 · 2C→B3 · 3A→C1 · (3B→C2) · 3C→C3
-- 회사 W1234567 만. 수량·금액은 안 바뀌고 창고 코드 글자만 바뀝니다.
-- 한 문장씩 다시 실행해도 안전합니다(옛 코드가 남은 줄만 고칩니다). 일부만 골라 실행해도 됩니다.
-- 실행 전에 앱에서 매입·판매 저장, 발주현황표·정산서 업로드를 잠시 멈춰 주세요.
-- 2026-12-18 실측(바꿀 줄) : 원장 1A 34,635 · 2A 1 · 2B 1 · 2C 3 · 3A 31 / 재고마감 1A 362 / 매입 머리 1A 364 · 2C 1 · 3A 2 /
--                         매입 명세 1A·2A·2B·2C 각 1 / 판매 머리 1A 234 / 조정 요청 1A 8 / 출고장·발주서 0

-- ① 창고 표 (먼저 — 그 사이 자동 출고가 새 코드로 들어가게)
UPDATE w SET w.WH_CD = m.n
FROM TBL_WH_MST w
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = w.WH_CD
WHERE w.COMP_CD = 'W1234567'
  AND NOT EXISTS (SELECT 1 FROM TBL_WH_MST x WHERE x.COMP_CD = w.COMP_CD AND x.WH_CD = m.n);

-- ② TBL_STOCK_LEDGER
UPDATE t SET t.WH_CD = m.n
FROM TBL_STOCK_LEDGER t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ③ TBL_CLOSING_STOCK
UPDATE t SET t.WH_CD = m.n
FROM TBL_CLOSING_STOCK t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ④ TBL_PURCHASE_MST
UPDATE t SET t.WH_CD = m.n
FROM TBL_PURCHASE_MST t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ⑤ TBL_PURCHASE_DTL
UPDATE t SET t.WH_CD = m.n
FROM TBL_PURCHASE_DTL t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ⑥ TBL_SALES_TRX_MST
UPDATE t SET t.WH_CD = m.n
FROM TBL_SALES_TRX_MST t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ⑦ TBL_STOCK_ADJ_REQ
UPDATE t SET t.WH_CD = m.n
FROM TBL_STOCK_ADJ_REQ t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ⑧ TBL_DC_MST
UPDATE t SET t.WH_CD = m.n
FROM TBL_DC_MST t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ⑨ TBL_PO_MST
UPDATE t SET t.WH_CD = m.n
FROM TBL_PO_MST t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ⑩ TBL_PO_DTL
UPDATE t SET t.WH_CD = m.n
FROM TBL_PO_DTL t
JOIN (VALUES
    ('1A','A1'),
    ('1B','A2'),
    ('1C','A3'),
    ('2A','B1'),
    ('2B','B2'),
    ('2C','B3'),
    ('3A','C1'),
    ('3B','C2'),
    ('3C','C3')
) m(o,n) ON m.o = t.WH_CD
WHERE t.COMP_CD = 'W1234567';

-- ⑪ 매입·판매 머리의 창고 이름 글자(예 「본사 1A」)를 지금 창고 이름으로
UPDATE p SET p.WH_NM = w.WH_NM
FROM TBL_PURCHASE_MST p JOIN TBL_WH_MST w ON w.COMP_CD = p.COMP_CD AND w.WH_CD = p.WH_CD
WHERE p.COMP_CD = 'W1234567' AND ISNULL(p.WH_NM,'') <> w.WH_NM;

UPDATE s SET s.WH_NM = w.WH_NM
FROM TBL_SALES_TRX_MST s JOIN TBL_WH_MST w ON w.COMP_CD = s.COMP_CD AND w.WH_CD = s.WH_CD
WHERE s.COMP_CD = 'W1234567' AND ISNULL(s.WH_NM,'') <> w.WH_NM;

-- ⑫ 확인 — 옛 코드가 남은 줄 수 (전부 0 이어야 합니다)
SELECT 'WH_MST' t, COUNT(*) n FROM TBL_WH_MST WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'LEDGER', COUNT(*) FROM TBL_STOCK_LEDGER WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'CLOSING', COUNT(*) FROM TBL_CLOSING_STOCK WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'PURCH_MST', COUNT(*) FROM TBL_PURCHASE_MST WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'PURCH_DTL', COUNT(*) FROM TBL_PURCHASE_DTL WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'SALES_MST', COUNT(*) FROM TBL_SALES_TRX_MST WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'ADJ_REQ', COUNT(*) FROM TBL_STOCK_ADJ_REQ WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'DC_MST', COUNT(*) FROM TBL_DC_MST WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'PO_MST', COUNT(*) FROM TBL_PO_MST WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C')
UNION ALL SELECT 'PO_DTL', COUNT(*) FROM TBL_PO_DTL WHERE COMP_CD='W1234567' AND WH_CD IN ('1A','1B','1C','2A','2B','2C','3A','3B','3C');

-- 새 창고 목록
SELECT WH_CD, WH_NM, SITE_NM, HQ_YN, DEFAULT_YN, USE_YN, SORT_ORD FROM TBL_WH_MST WHERE COMP_CD='W1234567' ORDER BY SORT_ORD;

-- 되돌리기가 필요하면 위 VALUES 의 두 값을 맞바꿔(('A1','1A') …) 같은 문장을 다시 실행하면 됩니다.
