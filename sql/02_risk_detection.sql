-- =============================================================================
-- 02_risk_detection.sql (MySQL)
-- 核心风控逻辑：状态不一致、延迟超 SLA、expected vs actual 差异
-- 依赖：视图 settlement_base（01 已创建）。执行即创建视图 risk_detection，供 03 使用
-- =============================================================================

DROP VIEW IF EXISTS risk_detection;
CREATE VIEW risk_detection AS
WITH params AS (
  SELECT 72 AS sla_delay_hours, 0.01 AS amount_tolerance_pct
),
flagged AS (
  SELECT
    b.*,
    CASE
      WHEN b.capture_status IN ('success', 'captured', 'completed')
       AND (b.settlement_status IS NULL OR b.settlement_status NOT IN ('settled', 'completed', 'success'))
      THEN 1 ELSE 0
    END AS is_status_mismatch,
    CASE
      WHEN b.settled_at IS NULL THEN 1
      WHEN b.delay_hours > p.sla_delay_hours THEN 1
      ELSE 0
    END AS is_delay_over_sla,
    CASE
      WHEN b.expected_amount IS NOT NULL AND b.settled_amount IS NOT NULL
       AND ABS(b.settled_amount - b.expected_amount) > GREATEST(0.01, p.amount_tolerance_pct * b.expected_amount)
      THEN 1 ELSE 0
    END AS is_amount_mismatch
  FROM settlement_base b
  CROSS JOIN params p
)
SELECT
  *,
  (is_status_mismatch + is_delay_over_sla + is_amount_mismatch) AS risk_flag_count,
  CASE WHEN is_status_mismatch = 1 OR is_delay_over_sla = 1 OR is_amount_mismatch = 1 THEN 1 ELSE 0 END AS is_risk
FROM flagged;
