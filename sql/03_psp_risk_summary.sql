-- =============================================================================
-- 03_psp_risk_summary.sql (MySQL)
-- PSP / 国家 / 币种 聚合，供看板使用。依赖：视图 risk_detection（由 02 结果创建）
-- =============================================================================

SELECT
  'psp' AS dimension,
  psp_id AS dimension_value,
  COUNT(*) AS total_tx,
  SUM(CASE WHEN is_risk = 1 THEN 1 ELSE 0 END) AS risk_tx,
  IF(COUNT(*) = 0, 0, SUM(CASE WHEN is_risk = 1 THEN 1 ELSE 0 END) / COUNT(*)) AS risk_rate,
  SUM(CASE WHEN is_status_mismatch = 1 THEN 1 ELSE 0 END) AS status_mismatch_cnt,
  SUM(CASE WHEN is_delay_over_sla = 1 THEN 1 ELSE 0 END) AS delay_over_sla_cnt,
  SUM(CASE WHEN is_amount_mismatch = 1 THEN 1 ELSE 0 END) AS amount_mismatch_cnt,
  AVG(CASE WHEN settled_at IS NOT NULL THEN delay_hours END) AS avg_delay_hours,
  MAX(delay_hours) AS max_delay_hours
FROM risk_detection
GROUP BY psp_id

UNION ALL

SELECT
  'country' AS dimension,
  country AS dimension_value,
  COUNT(*),
  SUM(CASE WHEN is_risk = 1 THEN 1 ELSE 0 END),
  IF(COUNT(*) = 0, 0, SUM(CASE WHEN is_risk = 1 THEN 1 ELSE 0 END) / COUNT(*)),
  SUM(CASE WHEN is_status_mismatch = 1 THEN 1 ELSE 0 END),
  SUM(CASE WHEN is_delay_over_sla = 1 THEN 1 ELSE 0 END),
  SUM(CASE WHEN is_amount_mismatch = 1 THEN 1 ELSE 0 END),
  AVG(CASE WHEN settled_at IS NOT NULL THEN delay_hours END),
  MAX(delay_hours)
FROM risk_detection
GROUP BY country

UNION ALL

SELECT
  'currency' AS dimension,
  currency AS dimension_value,
  COUNT(*),
  SUM(CASE WHEN is_risk = 1 THEN 1 ELSE 0 END),
  IF(COUNT(*) = 0, 0, SUM(CASE WHEN is_risk = 1 THEN 1 ELSE 0 END) / COUNT(*)),
  SUM(CASE WHEN is_status_mismatch = 1 THEN 1 ELSE 0 END),
  SUM(CASE WHEN is_delay_over_sla = 1 THEN 1 ELSE 0 END),
  SUM(CASE WHEN is_amount_mismatch = 1 THEN 1 ELSE 0 END),
  AVG(CASE WHEN settled_at IS NOT NULL THEN delay_hours END),
  MAX(delay_hours)
FROM risk_detection
GROUP BY currency

ORDER BY dimension, risk_tx DESC;
