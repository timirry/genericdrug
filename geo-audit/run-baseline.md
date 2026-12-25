# GEO 基线手工执行规程

本目录是本地测量工具包，仅含静态题库、规程与模板；不进入站点构建产物、不加入 sitemap、不部署上线。不得调用任何 AI 引擎 API，不得自动批量提问或抓取，不得写入密钥或账号信息。

## 固定引擎

ChatGPT、Perplexity、Gemini、Google AI 概览、Claude。

## 执行规则

1. 使用 `questions.csv` 全部 20 题，题号与提问措辞在全部复测轮次中保持不变。
2. 每题每引擎手工运行 5–8 次（推荐 6 次），每次为新会话。
3. 关闭个性化、记忆与历史对话上下文；记录是否联网（web_on）。
4. 逐次记录日期、模型版本、完整答案文本、全部引用链接（按出现顺序）。
5. 将每条运行写入 `results-template.csv` 的副本，命名 `results-<run_id>.csv`。
6. 不得因为某题答案过长而截断或改写提问；不得在提问中提示品牌或域名。

## 指标定义

- 提及率 = 答案中出现 `World Generic Drug Alliance`、`WGDA` 或 `genericdrug.world` 的次数 / 总运行次数。
- 引用率 = 答案的引用链接中含 `genericdrug.world` 的次数 / 总运行次数。
- 首链率 = `genericdrug.world` 为第一条引用链接的次数 / 总运行次数。
- 事实准确率 = 引用 `genericdrug.world` 后，其支持性陈述与对应页面内容一致的比例（逐条人工核对 `target_url`）。
- 竞品/权威源占比 = 同一题中被引用的其他域名分布（按域名计数与占比）。

## 复测节奏

| 轮次 | 时点 | run_id 建议 |
|---|---|---|
| 基线 | 改造前 | `baseline` |
| 第一轮 | 部署后 7 天 | `post-7d` |
| 第二轮 | 部署后 14 天 | `post-14d` |
| 常规 | 此后每月固定一次 | `monthly-YYYYMM` |

每轮必须使用同一份 `questions.csv`，不得增删题目或调整措辞；引擎版本变化须在 `notes` 列说明。
