-- =====================================================================
-- 기존 재고(제1창고 WH1) → 본사 1A (2026-12-16 사용자 「1A 로 보고 진행 · 자동 출고가 빠지는 창고 진행해줘요」)
--   지금까지의 입고·출고·재고는 전부 WH1(제1창고) 한 곳에 적혀 있다 → 그것을 «본사 1A» 것으로 본다.
--   끝나면 : 기본창고 = 본사 1A  →  발주현황표·정산서 자동 출고가 «본사 1A» 에서 빠진다(출고장 → 창고를 따로 고른 센터만 그 창고).
--
--   바뀌는 것 (회사 W1234567 만 · 2026-12-16 조회 기준 줄 수)
--     ① 창고 표      : 1A = 사용 Y · 기본 Y  /  WH1 = 사용 N · 기본 N (줄은 남긴다 — 되돌릴 때 쓴다)
--     ② 재고 원장    : TBL_STOCK_LEDGER   WH1 → 1A   34,301줄
--     ③ 마감 재고    : TBL_CLOSING_STOCK  WH1 → 1A      362줄
--     ④ 매입 전표    : TBL_PURCHASE_MST   WH1/제1창고 → 1A/본사 1A   359줄 (창고가 빈 옛 전표 374줄은 그대로)
--     ⑤ 판매 전표    : TBL_SALES_TRX_MST  WH1/제1창고 → 1A/본사 1A   233줄
--     ⑥ 재고조정 요청: TBL_STOCK_ADJ_REQ  WH1 → 1A        2줄
--   재고 수량·금액은 하나도 안 바뀐다(창고 꼬리표만 바뀐다).
--
--   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접. ★파일 전체를 한 번에 실행해 주세요.
--          중간에 끊겨도 다시 전체를 실행하면 된다(두 번 실행해도 안전 — 이미 바뀐 줄은 0건).
--          일부만 골라 실행해도 문법 오류는 안 난다(설명은 전부 「--」 줄 주석 · 묶음 트랜잭션 없음).
--   되돌리기 : 맨 아래 「되돌리기」 여섯 줄의 주석을 풀어 실행.
-- =====================================================================

-- ① 먼저 창고 표 — 본사 1A 를 켜고 기본창고로 (이 뒤에 생기는 자동 출고는 바로 1A 로 간다)
UPDATE dbo.TBL_WH_MST SET USE_YN = 'Y', DEFAULT_YN = 'Y' WHERE COMP_CD = 'W1234567' AND WH_CD = '1A';
UPDATE dbo.TBL_WH_MST SET DEFAULT_YN = 'N' WHERE COMP_CD = 'W1234567' AND WH_CD <> '1A' AND DEFAULT_YN = 'Y';

-- ② ~ ⑥ 기존 자료의 창고 꼬리표 WH1 → 1A
UPDATE dbo.TBL_STOCK_LEDGER  SET WH_CD = '1A' WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1';
UPDATE dbo.TBL_CLOSING_STOCK SET WH_CD = '1A' WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1';
UPDATE dbo.TBL_PURCHASE_MST  SET WH_CD = '1A', WH_NM = N'본사 1A' WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1';
UPDATE dbo.TBL_SALES_TRX_MST SET WH_CD = '1A', WH_NM = N'본사 1A' WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1';
UPDATE dbo.TBL_STOCK_ADJ_REQ SET WH_CD = '1A' WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1';

-- ① 마무리 — 제1창고는 끈다(자료가 다 옮겨졌으므로 화면에서 사라진다)
UPDATE dbo.TBL_WH_MST SET USE_YN = 'N', DEFAULT_YN = 'N' WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1';

-- (선택) 제2·제3창고도 끄려면 아래 줄의 「--」 를 지우고 실행 — 두 창고에는 재고·이력이 없다. 창고 관리에서 「사용 = 아니오」로 해도 같다.
-- UPDATE dbo.TBL_WH_MST SET USE_YN = 'N' WHERE COMP_CD = 'W1234567' AND WH_CD IN ('WH2','WH3');

-- 확인 : 첫 표의 left… 다섯 칸이 전부 0 (ledger1A 는 3만4천쯤) · 둘째 표에서 DEFAULT_YN = Y 가 1A 한 줄뿐이면 끝난 것
SELECT (SELECT COUNT(*) FROM dbo.TBL_STOCK_LEDGER  WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1') AS leftLedger,
       (SELECT COUNT(*) FROM dbo.TBL_CLOSING_STOCK WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1') AS leftClosing,
       (SELECT COUNT(*) FROM dbo.TBL_PURCHASE_MST  WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1') AS leftPurch,
       (SELECT COUNT(*) FROM dbo.TBL_SALES_TRX_MST WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1') AS leftSaleTrx,
       (SELECT COUNT(*) FROM dbo.TBL_STOCK_ADJ_REQ WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1') AS leftAdjReq,
       (SELECT COUNT(*) FROM dbo.TBL_STOCK_LEDGER  WHERE COMP_CD = 'W1234567' AND WH_CD = '1A')  AS ledger1A;
SELECT WH_CD, WH_NM, DEFAULT_YN, USE_YN, SITE_NM, HQ_YN FROM dbo.TBL_WH_MST WHERE COMP_CD = 'W1234567' ORDER BY SORT_ORD, WH_CD;

-- 되돌리기 (필요할 때만 — 「--」 를 지우고 여섯 줄 + 창고 표 두 줄을 실행. 1A 로 새로 들어간 줄까지 WH1 로 돌아간다)
-- UPDATE dbo.TBL_WH_MST SET USE_YN = 'Y', DEFAULT_YN = 'Y' WHERE COMP_CD = 'W1234567' AND WH_CD = 'WH1';
-- UPDATE dbo.TBL_WH_MST SET USE_YN = 'N', DEFAULT_YN = 'N' WHERE COMP_CD = 'W1234567' AND WH_CD = '1A';
-- UPDATE dbo.TBL_STOCK_LEDGER  SET WH_CD = 'WH1' WHERE COMP_CD = 'W1234567' AND WH_CD = '1A';
-- UPDATE dbo.TBL_CLOSING_STOCK SET WH_CD = 'WH1' WHERE COMP_CD = 'W1234567' AND WH_CD = '1A';
-- UPDATE dbo.TBL_PURCHASE_MST  SET WH_CD = 'WH1', WH_NM = N'제1창고' WHERE COMP_CD = 'W1234567' AND WH_CD = '1A';
-- UPDATE dbo.TBL_SALES_TRX_MST SET WH_CD = 'WH1', WH_NM = N'제1창고' WHERE COMP_CD = 'W1234567' AND WH_CD = '1A';
-- UPDATE dbo.TBL_STOCK_ADJ_REQ SET WH_CD = 'WH1' WHERE COMP_CD = 'W1234567' AND WH_CD = '1A';
