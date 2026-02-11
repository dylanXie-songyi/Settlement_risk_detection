-- =============================================================================
-- 01_build_settlement_base.sql (MySQL)
-- 交易 + Capture + Settlement 对齐，计算 delay_hours、状态组合
-- 执行即创建视图 settlement_base，供 02 使用
-- =============================================================================

DROP VIEW IF EXISTS settlement_base;
CREATE VIEW settlement_base AS
WITH capture_base AS (
  SELECT
    transaction_id,
    MAX(captured_at)     AS captured_at,
    MAX(capture_status)  AS capture_status,
    SUM(capture_amount)  AS capture_amount
  FROM capture_events
  WHERE capture_status IN ('success', 'captured', 'completed')
  GROUP BY transaction_id
),
settlement_base_agg AS (
  SELECT
    transaction_id,
    MAX(settled_at)            AS settled_at,
    MAX(settlement_status)     AS settlement_status,
    SUM(settled_amount)        AS settled_amount,
    MAX(expected_amount)       AS expected_amount
  FROM settlement_events
  GROUP BY transaction_id
)
SELECT
  t.id                  AS transaction_id,
  t.psp_id,
  t.country_code        AS country,
  t.currency,
  t.amount              AS tx_amount,
  t.created_at          AS tx_created_at,
  t.status              AS tx_status,
  c.captured_at,
  c.capture_status,
  c.capture_amount,
  s.settled_at,
  s.settlement_status,
  s.settled_amount,
  s.expected_amount,
  TIMESTAMPDIFF(HOUR, c.captured_at, s.settled_at) AS delay_hours,
  CONCAT(
    COALESCE(t.status, 'unknown'), '|',
    COALESCE(c.capture_status, 'no_capture'), '|',
    COALESCE(s.settlement_status, 'no_settlement')
  ) AS status_combo
FROM transactions t
LEFT JOIN capture_base c ON t.id = c.transaction_id
LEFT JOIN settlement_base_agg s ON t.id = s.transaction_id
WHERE t.created_at IS NOT NULL
  AND (c.captured_at IS NOT NULL OR s.settled_at IS NOT NULL OR s.expected_amount IS NOT NULL);
