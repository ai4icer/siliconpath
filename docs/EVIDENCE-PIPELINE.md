# Evidence pipeline — from literature to teachable content

SiliconPath is not a paper summary collection. Literature is the evidence
layer; the graph, lessons, textbook, experience cards and graded questions are
the teaching layer. This document defines how a claim earns its way from a
source into public teaching content.

## Claim rules

1. **Mechanisms before metrics.** A node or chapter first explains why a
   circuit behaves as it does; headline numbers only illustrate the mechanism.
2. **Numbers carry conditions.** Any cited result states its conditions
   (process, supply, power, frequency, integration band, load, temperature as
   applicable). Missing conditions are marked NR, never guessed.
3. **One paper is an instance, not a rule.** A single frontier result is
   labelled as a frontier example. A statement becomes a general design rule
   only when independent sources agree or the derivation itself establishes it.
4. **Derivations are recomputed.** Formulas in lessons and chapters are
   checked dimensionally and numerically with worked examples; copied
   constants without assumptions do not pass review.
5. **Experience is generalised.** Debugging cards state symptom, physical
   root cause, fix and evidence anchor in generic engineering terms, without
   project-specific or confidential detail.

## Source quality tiers

- **Tier A — primary evidence:** peer-reviewed journals and flagship
  conferences in the relevant domain (for example JSSC, ISSCC, TMTT, TCAS,
  MSSC, VLSI, RFIC, CICC, DAC), plus standard textbooks for foundations.
- **Tier B — supporting evidence:** theses, tutorials, application notes and
  secondary venues. Useful for pedagogy, derivations and design flow; a
  quantitative claim resting only on Tier B is flagged as such.
- **Tier C — leads only:** forums, blogs, videos and web pages. They may
  suggest a topic or a pitfall to investigate, but never support a number or
  a rule by themselves.

When the same work exists in several versions (conference, journal, thesis),
cite the most complete version and count it once.

## Transformation, not transcription

Public content is original synthesis: explanations, derivations, worked
examples, code-generated figures, simulations and questions written for
SiliconPath. Bibliographic citations and condition-qualified metrics may be
referenced; source text, figures and layout are not reproduced.

## Review gates

A chapter or node promotion passes all of the following before it is marked
reviewed:

- deterministic checks first: recomputation scripts actually run, citation
  mapping exists, and text-overlap screening against cited sources passes;
- cross-model review of formulas, numbers and concepts;
- validator checks (graph, anchors, figures, repository hygiene);
- rendered-output check of the page or PDF a reader actually opens;
- citation check: every external number has a source and conditions, or NR.

Only published, publicly citable sources feed automated drafting. Material
that is not publicly citable may suggest a topic to investigate, but never
enters the automated publication path. If evidence is missing or a check
fails, the cycle stops and records why instead of generating from model
memory. Changes that upgrade a claim to a general rule, alter an established
conclusion, or involve conflicting metrics wait for weekly audit rather than
auto-publishing.

Generation speed is capped by verification capacity: if review rejects a
batch or citations are incomplete, the next cycle fixes that batch before
writing new material.

---

# 证据管道——从文献到可教内容

SiliconPath 不是论文摘要合集。文献是证据层；图谱、课程、教材、经验卡与判分题是教学层。本文定义一条论断如何从来源进入公开教学内容。

## 论断规则

1. **机制先于指标**：先讲清电路为什么这样工作，指标只用来说明机制。
2. **数字带条件**：引用的结果必须带条件（工艺、电源、功耗、频率、积分带、负载、温度等适用项）；缺失标 NR，绝不猜测。
3. **单篇是实例，不是规则**：单篇前沿结果标注为前沿实例；只有多源独立一致或推导本身成立，才写成通用设计规则。
4. **推导独立复算**：公式做量纲与数值复算并配算例；无假设的抄录常数过不了审阅。
5. **经验通用化**：排障卡以通用工程语言写症状、物理根因、修法与证据锚点，不含项目专属或保密细节。

## 来源质量分级

- **A 级——主证据**：相关领域同行评审期刊与旗舰会议（如 JSSC、ISSCC、TMTT、TCAS、MSSC、VLSI、RFIC、CICC、DAC），基础概念可用经典教材。
- **B 级——支撑证据**：学位论文、教程、应用笔记与次级会议。适合教学法、推导与设计流程；仅靠 B 级支撑的定量论断须标注。
- **C 级——只作线索**：论坛、博客、视频与网页。可提示选题或坑点，永不单独支撑数字或规则。

同一工作有多个版本（会议、期刊、学位论文）时，引用最完整版本且只计一次。

## 转化，而非转录

公开内容是原创综合：为 SiliconPath 写的解释、推导、算例、代码配图、仿真与题目。可以引用书目信息与带条件指标；不复制来源原文、图表与版式。

## 审阅门禁

章节或节点升级为 reviewed 前必须全部通过：

- 确定性检查先行：复算脚本实际运行通过、引用映射存在、与引用来源的文本重合筛查通过；
- 异模型审阅公式、数字与概念；
- 校验器检查（图谱、锚点、配图、仓库卫生）；
- 渲染检查读者实际打开的页面或 PDF；
- 引用检查：每个外部数字都有来源与条件，或标 NR。

只有已发表、公开可引用的来源进入自动起草。不可公开引用的材料至多提示待查选题，永不进入自动发布链。证据缺失或检查失败时，本轮停止并记录原因，不靠模型记忆硬生成。把论断升级为通用规则、修改既有结论或涉及指标冲突的改动，等待周审计合入，不自动发布。

生成速度以验证能力为上限：审阅打回或引用不完整时，下一轮先修复该批，再写新内容。
