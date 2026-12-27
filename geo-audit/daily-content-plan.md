# SEO + GEO 每日内容增量计划（30 天）

## 机制

**English-first 机制（2026-12-26 起生效）**：每天向 `data/conditions.json` 追加 1 条 `pageKind: "topic-cluster"`、`locales: ["en"]` 记录，运行 `scripts/build.ps1` 只生成英文落地页（每页具备 Quick answer ＋ `BODY_NOTICE`、来源章节与 Tier A 外链、`Decision information`、INN 索引表、真实监管新闻、双向内链、`MedicalWebPage` + `FAQPage` JSON-LD），并同步 `/conditions/` 索引与 `sitemap.xml`。等 GSC 确认该英文页被编入索引且有展示后，再补 es/fr/zh/de 的手工翻译并追加到 `locales`；这样避免「已发现 - 尚未编入索引」继续堆积。Day 1、Day 2 已生成的 10 语种集群保持不变。

新增页面只使用 `data/drugs.json`、`data/seo.json`、`data/drug-detail.json`、`data/news.json` 与已核验的 FDA / EMA / WHO / NMPA 公开文件事实；不新增医学断言、厂家名、品牌名、价格、报价、购买链接、疗效比较或治愈承诺。

## 每日固定动作（约 20 分钟）

1. 按当日主题在 `data/conditions.json` 追加 1 条 `topic-cluster`（5 个 `topics` 长尾词、2 个章节、Tier A `sourceUrl`、真实 `drugs` / `news` slug）
2. 运行 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\build.ps1`，检查 `Build complete`、占位符 0、`badLD=0`
3. 提交推送必须到 `main` 分支（`git push origin HEAD:main`；Cloudflare Pages 监听 `main`，推送到 `master` 不会触发部署）；将当日 5 个长尾词加入 GrowMind 词表；在 GSC / Bing「URL 检查」提交当日英文页
4. 记录当日页面 URL 与 GSC 次日展示/点击变化

## Day 1（已完成，2026-12-25）

新增 5 个集群 × 10 语种 = 50 个 URL，sitemap 2010 → 2060：

| Slug | 目标长尾词簇 | 关联 INN | Tier A 来源 |
|---|---|---|---|
| `ras-inhibitors-pancreatic-cancer` | RAS inhibitors for pancreatic cancer / metastatic pancreatic adenocarcinoma targeted therapy / daraxonrasib RAS inhibitor | daraxonrasib | FDA daraxonrasib |
| `h3-k27m-diffuse-midline-glioma` | H3 K27M glioma treatment / DIPG systemic therapy / dordaviprone mechanism | dordaviprone | FDA dordaviprone |
| `idh-mutant-grade-2-glioma` | IDH mutant grade 2 glioma treatment / IDH1 IDH2 inhibitor glioma / vorasidenib FDA approval | vorasidenib | FDA vorasidenib |
| `oral-glp-1-receptor-agonists` | oral GLP-1 receptor agonist tablet / non-peptide GLP-1 receptor agonist / orforglipron tablet FDA approval | orforglipron | FDA orforglipron |
| `datopotamab-deruxtecan-nsclc-breast-cancer` | datopotamab deruxtecan NSCLC approval / dato dxd mechanism / Trop2 ADC NSCLC | — | FDA 2025 novel approvals |

## Day 2（已完成，2026-12-25）

新增 1 个集群 × 10 语种 = 10 个 URL，sitemap 2060 → 2070：

| Slug | 目标长尾词簇 | 关联 INN | Tier A 来源 |
|---|---|---|---|
| `kras-g12c-inhibitors-oncology` | KRAS G12C inhibitors for cancer / oral KRAS G12C inhibitor non-small cell lung cancer / sotorasib KRAS G12C mechanism of action / KRAS G12C mutated metastatic colorectal cancer treatment / FDA approved KRAS G12C inhibitor overview | sotorasib | FDA NDA 214665/S-009 approval package (2025-01-16) |

验证：10 语种 Quick answer、INN 表、Tier A 直链与 JSON-LD `citation` 均 10/10，占位符 0，`badLD=0`，`sitemap=2070`。

## Day 3（已完成，2026-12-26，English-first 首日）

新增 1 个英文集群 = 1 个 URL，sitemap 2080 → 2081；`locales: ["en"]`，GSC 确认收录后再补 es/fr/zh/de。

| Slug | 目标长尾词簇 | 关联 INN | Tier A 来源 |
|---|---|---|---|
| `bcl-2-inhibitors-blood-cancers` | BCL-2 inhibitors for blood cancer / venetoclax BCL-2 inhibitor chronic lymphocytic leukaemia / BCL-2 inhibitor small lymphocytic lymphoma / oral BCL-2 inhibitor mechanism of action / FDA approved BCL-2 inhibitor overview | venetoclax | FDA NDA 208573/S-013 approval package (2019-05-15) |

## Day 4（已完成，2026-12-26）

新增 1 个英文集群 = 1 个 URL；`locales: ["en"]`，GSC 确认收录后再补 es/fr/zh/de。

| Slug | 目标长尾词簇 | 关联 INN | Tier A 来源 |
|---|---|---|---|
| `hiv-1-capsid-inhibitors` | HIV-1 capsid inhibitor / long-acting antiretroviral injection / lenacapavir HIV-1 capsid inhibitor mechanism / twice-yearly HIV PrEP FDA approval / FDA approved HIV-1 capsid inhibitor overview | lenacapavir | FDA NDA 220020 approval package (2025-06-18) |

## Day 5–8（已完成，2026-12-27）

本轮同步深化 60 INN 页 GEO 答案单元与 6 个 FAQ 主题页，并按 English-first 新增 4 个英文集群（共 4 个 URL，sitemap 2088 → 2092）；全部 Tier A 来源为已核验 FDA 批准文件/公告。

| 天 | Slug | 目标长尾词簇 | 关联 INN | Tier A 来源 |
|---|---|---|---|---|
| 5 | `proteinuric-kidney-disease-inn` | proteinuric kidney disease INN / dual endothelin angiotensin receptor antagonist / sparsentan IgA nephropathy FDA accelerated approval / oral factor B inhibitor complement alternative pathway / FDA approved proteinuria reduction therapy overview | sparsentan, iptacopan | FDA NDA 216403 approval package (2023-02-17) |
| 6 | `jak1-inhibitors-inflammatory-conditions` | selective JAK1 inhibitor inflammatory conditions / oral JAK1 inhibitor Crohn disease / upadacitinib mechanism of action JAK1 / FDA approved oral JAK inhibitor overview / JAK inhibitor TNF blocker inadequate response | upadacitinib | FDA Crohn disease approval announcement |
| 7 | `s1p-receptor-modulators-ulcerative-colitis` | sphingosine-1-phosphate receptor modulator ulcerative colitis / S1P receptor modulator mechanism of action / etrasimod FDA approval / oral S1P modulator adult ulcerative colitis / FDA approved S1P receptor modulator overview | etrasimod | FDA NDA 216956 approval package (2023-10-12) |
| 8 | `beta3-agonists-overactive-bladder` | beta-3 adrenergic agonist overactive bladder / vibegron overactive bladder FDA approval / oral beta-3 agonist urge urinary incontinence / beta-3 agonist mechanism of action bladder / FDA approved overactive bladder beta-3 agonist overview | vibegron | FDA NDA 213006 approval package (2020-12-23) |

已生成 `geo-audit/growmind-keywords.csv`（Day 1–8 共 12 个集群、60 条长尾词，可直接导入 GrowMind 周监测）。

## Day 9–20 主题日历（每天 1 个英文集群，收录后再翻译）

| 天 | 建议 slug | 目标长尾词方向 | 数据依据（`data/drugs.json`） |
|---|---|---|---|
| 4 | `hiv-1-capsid-inhibitors` | HIV-1 capsid inhibitor / long-acting antiretroviral | lenacapavir |
| 5 | `proteinuric-kidney-disease-inn` | proteinuric kidney disease INN / dual endothelin angiotensin antagonist | sparsentan, iptacopan, vadadustat |
| 6 | `jak1-inhibitors-inflammatory-conditions` | selective JAK1 inhibitor / inflammatory conditions | upadacitinib |
| 7 | `s1p-receptor-modulators-ulcerative-colitis` | sphingosine-1-phosphate receptor modulator / ulcerative colitis | etrasimod |
| 8 | `gnrh-receptor-antagonists-endometriosis` | GnRH receptor antagonist / endometriosis-associated pain | elagolix |
| 9 | `beta3-agonists-overactive-bladder` | beta-3 adrenergic agonist / overactive bladder | vibegron |
| 10 | `ghrelin-agonists-cancer-cachexia` | ghrelin receptor agonist / cancer cachexia | anamorelin |
| 11 | `c-type-natriuretic-peptide-achondroplasia` | C-type natriuretic peptide analogue / achondroplasia | vosoritide |
| 12 | `transthyretin-stabilisers-amyloid-cardiomyopathy` | transthyretin stabiliser / amyloid cardiomyopathy | acoramidis |
| 13 | `atp-citrate-lyase-inhibitors-ldl` | ATP citrate lyase inhibitor / LDL cholesterol | bempedoic acid |
| 14 | `pppar-delta-agonists-primary-biliary-cholangitis` | PPAR-delta agonist / primary biliary cholangitis | seladelpar |
| 15 | `orexin-antagonists-insomnia` | orexin receptor antagonist / insomnia | lemborexant |
| 16 | `fda-2026-oncology-approvals-index` | FDA 2026 novel drug approvals oncology | 监管新闻聚合 |
| 17 | `ema-chmp-2026-opinions-index` | EMA CHMP 2026 meeting highlights | 监管新闻聚合 |
| 18 | `nmpa-2026-innovative-drug-approvals` | NMPA 2026 innovative drug approvals | 监管新闻聚合 |
| 19 | `who-prequalified-api-2026` | WHO prequalified API 2026 / API prequalification | 监管新闻聚合 |
| 20 | `inn-vs-brand-name-source-verification` | INN vs brand name / how to verify a medicine profile source | 编辑政策与 `/sources/` |

> 每个日历项在动手前须先核实对应的 Tier A 监管 URL；无对应监管文件时，只使用 `data/drugs.json` 已有字段与 `/sources/` 留档口径，不编造批准信息。

## Day 21–30：数据驱动加深（不盲目加新页）

- 导出 GSC 近 28 天「生成式 AI」与常规成效报告，按页面排序
- 对展示高、点击低的前 10 个集群页：优化英文 `title` / `description` / `h1`、把 `answer` 中结论前置、补 1 个基于已核验来源的章节
- 对照 GrowMind 4 周趋势与 `geo-audit/results-baseline.csv`，对提及率/引用率低的词组补内链与 Tier A 外链
- 合并重复主题，检查无薄页面与无重复 `keywords`

## 衡量指标

| 层级 | 指标 | 来源 | 节奏 |
|---|---|---|---|
| 收录 | 新集群页 10 语种索引率 | GSC 页面报告 | 每周 |
| SEO | 长尾词展示量、点击、CTR、平均排名 | GSC 查询报告 | 每周 |
| GEO | AI 展示、被引用页面、Grounding Queries | GSC 生成式 AI / Bing AI Performance | 每周 |
| GEO | 提及率、引用率、首链率、事实准确率 | GrowMind + `geo-audit/results-*.csv` | 每周／每月 |
| 转化 | `enquiry_submit` 事件与 AI Assistants 渠道 | GA4 | 每周 |

## 合规红线

- 不写价格、报价、购买、供应、厂家名或品牌名（监管新闻标题沿用已发布原文除外）
- 不做疗效比较、治愈承诺、个体化用药建议
- 不新增未经 Tier A 来源核实的适应症、剂量或批准结论
- 不启用自动批量提问或把密钥写入仓库
