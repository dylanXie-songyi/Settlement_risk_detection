# 清算风险策略说明（延迟 / 差异 / 状态）

本文档说明 Case A3 中针对**清算延迟**、**金额差异**与**状态不一致**的策略定义与处理思路。分析结果来自 `sql/02_risk_detection.sql` 与 `sql/03_psp_risk_summary.sql`，本策略为业务判断与后续动作提供依据。

---

## 1. 延迟（Settlement Delay）

### 策略定义

- **SLA**：从 Capture 完成到 Settlement 完成，原则上不超过 **72 小时**（可按 PSP/国家/币种在配置中调整）。
- **未清算**：若交易已 Capture 成功但长期无 Settlement 记录，视为**超时未清算**，计入延迟类风险。

### 业务判断

- 延迟在 SLA 内：属正常清算节奏，仅做监控即可。
- 延迟超过 SLA：需排查是否为节假日、卡组织批次、PSP 侧故障或路由选择问题；对持续超 SLA 的 PSP 或国家，可考虑调整路由或与 PSP 沟通 SLA。
- 大量「未清算」：优先排查对账与结算文件是否缺失、PSP 是否未回传 settlement 状态。

### 输出与看板

- `settlement_base` 中 `delay_hours`、`02_risk_detection` 中 `is_delay_over_sla`。
- Dashboard：`settlement_delay_trend.png`（延迟趋势）、`03_psp_risk_summary` 中 `avg_delay_hours` / `max_delay_hours`。

---

## 2. 差异（Expected vs Actual）

### 策略定义

- **预期金额**：以对账或业务规则得到的 `expected_amount` 为准（若无则此规则不启用）。
- **容差**：实际到账 `settled_amount` 与 `expected_amount` 的差异超过 **1% 或 0.01 最小单位** 时，标记为金额差异风险。

### 业务判断

- 差异在容差内：视为一致，无需处置。
- 差异超容差：可能原因包括手续费扣除、拒付/退单、汇率差、PSP 拆分结算等，需与财务/资金对账，并区分「可解释差异」与「需追查差异」。
- 持续某 PSP 或某币种出现差异：建议做专项对账与合同/SLA 复核。

### 输出与看板

- `02_risk_detection` 中 `is_amount_mismatch`、`settled_amount` vs `expected_amount`。
- Dashboard：`reconciliation_diff.png`（对账差异分布）。

---

## 3. 状态不一致（Status Mismatch）

### 策略定义

- **一致**：Capture 成功且 Settlement 为「已结清」类状态（如 settled / completed / success）。
- **不一致**：Capture 已成功，但 Settlement 为空或为 Pending/Failed/Reversed 等非终态，则标记为状态不一致。

### 业务判断

- 短期 Pending：可能是清算批次未到，可观察 1–2 个周期。
- 长期非终态或 Failed：需排查 PSP 与卡组织返回原因，是否存在拒付、争议或系统错误；必要时人工跟进或调整路由。
- 状态不一致率在某 PSP 或国家明显偏高：作为路由与商务谈判的输入。

### 输出与看板

- `01_build_settlement_base` 中 `status_combo`、`02_risk_detection` 中 `is_status_mismatch`。
- `03_psp_risk_summary` 中 `status_mismatch_cnt`、Dashboard：`psp_risk_matrix.png`。

---

## 4. 综合与升级

- 单笔同时触发「延迟 + 差异」「延迟 + 状态」或多项时，在 `02_risk_detection` 中通过 `risk_flag_count` / `is_risk` 汇总。
- 聚合层（`03_psp_risk_summary`）按 PSP、国家、币种统计风险笔数、风险率、平均/最大延迟，用于：
  - 识别高风险 PSP/国家/币种；
  - 支撑 Dashboard 与周报；
  - 为资金预测、路由策略与对账优先级提供依据。

以上策略可根据实际 SLA、对账规则与合规要求做参数化或扩展，本 Case 提供统一框架便于后续迭代。
