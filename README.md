# Case A3 —— 清算/结算风险 (Settlement / Routing Risk)
## Dataset Source
Kaggle:https://www.kaggle.com/datasets/dylanxie1/cross-border-settlement-risk-simulation-dataset
## 项目结构

```
crossborder-settlement-risk-a3/
├── README.md              
├── 案例说明.md             
├── risk_strategy.md       
├── dataset/              
│   ├── transactions.csv
│   ├── capture_events.csv
│   └── settlement_events.csv
├── sql/
│   ├── 00_create_tables.sql   
│   ├── 01_build_settlement_base.sql   
│   ├── 02_risk_detection.sql          
│   └── 03_psp_risk_summary.sql       
├── notebooks/
│   └── 01_settlement_analysis.ipynb   
└── dashboard/             # 图表输出目录
```

## 🌟 业务背景（Business Background）

在跨境电商和跨境支付业务中，**交易完成并不等于资金安全到账**。从用户支付成功到资金最终结算入账，中间存在一段复杂且不可逆的清算链路。

**典型清算链路：**

```
用户支付 → 授权（Auth）→ 扣款确认（Capture）→ 清算（Settlement）→ 资金入账
```

清算阶段是资金风险最集中的环节，也是最容易被忽视、一旦出问题影响最大的部分。

### 清算风险为什么重要

- 不同国家的清算规则和节奏差异  
- 多币种结算与汇率波动  
- 不同 PSP 的清算周期、手续费和 SLA 不一致  
- 本地节假日、银行与卡组织批次清算机制  

**常见清算风险：** 交易已成功但清算长期 Pending、清算延迟拉长、实际到账与预期金额不一致、某 PSP/国家/币种表现不稳定。

### 与反欺诈的区别

- **反欺诈**：关注交易是否恶意  
- **清算风险**：关注资金流程是否按预期、安全、完整执行（流程一致性、状态完整性、时效与差异控制）。

---

## 业务目标

及时识别清算延迟与异常积压；快速定位高风险 PSP/国家/币种；发现清算差异与潜在资金损失；为资金、对账与路由策略提供数据支持。

## 使用说明（MySQL 工作流）

1. **导入数据**  
   - 在 MySQL 中执行 `sql/00_create_tables.sql` 建表。  
   - 用 Navicat / DBeaver 等工具的「导入 CSV」或 `LOAD DATA` 把 `dataset/` 下三个 CSV 导入到 `transactions`、`capture_events`、`settlement_events`。

2. **跑 SQL**  
   - 执行 `01_build_settlement_base.sql`，将查询结果**建为视图 `settlement_base`**（或临时表），供 02 使用。  
   - 执行 `02_risk_detection.sql`，将结果**建为视图 `risk_detection`**，供 03 使用。  
   - 执行 `03_psp_risk_summary.sql` 得到 PSP/国家/币种汇总。

3. **可选分析**  
   - 将 `risk_detection` 或汇总结果导出为 CSV，用 `notebooks/01_settlement_analysis.ipynb` 做结果解释与画图；或直接看 `risk_strategy.md` 理解策略。

---

## 依赖

- MySQL（建议 8.0+，用到 CTE）  
- 可选：Python + pandas / matplotlib 跑 Notebook  
