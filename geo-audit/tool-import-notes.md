# questions.csv 工具导入说明

`questions.csv` 为 UTF-8、逗号分隔、首行表头。手工基线仍以 `run-baseline.md` 为准；以下工具仅用于辅助扩展观测，不改变固定题库与提问措辞。

## 字段映射

| questions.csv 字段 | Otterly.AI | Peec AI | Semrush AI Visibility |
|---|---|---|---|
| `question_id` | 自定义标签 / Prompt ID | Prompt ID / 备注 | 自定义标签 |
| `group` | 分类 / Folder | 分组 / Topic | 分组 |
| `question_en` | Prompt | Prompt | Query / Prompt |
| `question_zh_note` | 内部备注（不导入提问） | 内部备注 | 内部备注 |
| `target_url` | 跟踪 URL / Domain | 目标页面 | 目标 URL |
| `expected_primary_source` | 自定义字段（若支持） | 备注 | 自定义字段（若支持） |
| `intent_type` | 分类 / Tag | 标签 | 意图标签 |

导入前仅选择 `question_en` 作为实际提问文本，`question_zh_note` 不得进入提问；`target_url`、`expected_primary_source` 仅作对照分析。

## 推荐起步档位

| 工具 | 起步档位 | 理由 |
|---|---|---|
| Otterly.AI | Starter / 单域名、约 20–50 prompts | 与 20 题固定题库匹配，便于按周对比引用份额 |
| Peec AI | 入门档 / 单项目、约 25 prompts | 覆盖 ChatGPT、Perplexity、Gemini 等主要引擎，支持引用链接明细 |
| Semrush AI Visibility | 现有订阅附加模块或最低档 | 与既有 SEO 关键词报告同平台，便于把 AI 可见度与 GSC 查询对照 |

## 约束

- 不写入任何 API 密钥、账号、Cookie 或付费凭证到本目录。
- 不启用自动批量提问或定时抓取；工具侧结果仅作为手工基线记录的补充证据。
- 任何档位变更或引擎模型变更须记录在 `report-template.md` 的备注中，以便跨轮次可比。
