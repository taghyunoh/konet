/* =====================================================================
   운영이 느릴 때 — 안 끝나고 도는 조회 멈추기 + 나쁘게 잡힌 조회 방법 지우기  (2026-12-15 사용자 「속도가 너무 느림 확인해줘」)

   무슨 일이었나 (운영 DB 실측)
     · 판매 반품내역의 분모 조회(selectSalesReturnBase)가 08:02 부터 30분 넘게 안 끝나고 CPU 한 개를 통째로 썼다(읽은 양 10억 쪽).
       DB 가 이 조회의 방법을 «자료가 한 줄도 안 걸리는 값»으로 잡아 둔 탓 — 제대로 잡으면 0.15~0.4초짜리다.
     · 그 한 개가 CPU 를 붙들자, 여러 CPU 로 나눠 도는 조회(상품별·거래처별 이익, 진행 현황 그래프 등)가 0.6초 → 50초로 늘었다.
       (같은 이익 조회를 CPU 하나로만 돌리면 그 와중에도 0.8초 — 조회 자체는 멀쩡하다)

   실행 : 사용자가 운영 DB(KOLGSDB)에서 직접 실행한다. ①을 먼저 보고 ②의 번호를 맞춘 뒤 ②③을 실행.
   ⚠②는 그 조회를 보낸 접속 하나를 끊는다 — 운영 프로그램의 접속 8개 중 하나라, 그 순간 누군가 한 번 「조회하지 못했습니다」를 볼 수 있다(다시 누르면 된다).
   새 WAR(조회 문장에 OPTION (RECOMPILE))를 올리기 전에는 같은 일이 다시 생길 수 있다 — 또 느려지면 이 파일을 다시 돌린다.
   ===================================================================== */

/* ① 1분 넘게 도는 조회 — session_id 를 본다 (2026-12-15 08:35 에는 65 번 하나) */
SELECT r.session_id, r.start_time, r.total_elapsed_time/1000 AS sec, r.cpu_time/1000 AS cpu_sec, r.logical_reads,
       c.client_net_address AS ip, LEFT(REPLACE(REPLACE(st.text, CHAR(13), ''), CHAR(10), ' '), 200) AS sql_head
  FROM sys.dm_exec_requests r
  JOIN sys.dm_exec_connections c ON c.session_id = r.session_id
 CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) st
 WHERE r.session_id > 50 AND r.session_id <> @@SPID AND r.total_elapsed_time > 60000;
GO

/* ② 멈추기 — ①에서 본 session_id 로 바꿔서 실행 */
KILL 65;
GO

/* ③ 나쁘게 잡힌 방법 지우기 — 반품 분모 조회(판매·매입) 것만. 다음에 부를 때 그 값에 맞춰 새로 잡는다 */
DECLARE @h VARBINARY(64);
DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
  SELECT DISTINCT qs.plan_handle
    FROM sys.dm_exec_query_stats qs
   CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) st
   WHERE st.text LIKE '(@P0%' AND st.text LIKE '%WITH RT AS%' AND st.text NOT LIKE '%OPTION (RECOMPILE)%';
OPEN cur; FETCH NEXT FROM cur INTO @h;
WHILE @@FETCH_STATUS = 0 BEGIN DBCC FREEPROCCACHE(@h) WITH NO_INFOMSGS; FETCH NEXT FROM cur INTO @h; END
CLOSE cur; DEALLOCATE cur;
GO

/* 확인 — ①을 다시 돌려 줄이 없으면 끝 */
