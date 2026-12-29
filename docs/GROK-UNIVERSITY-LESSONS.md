# Grok University 三项借鉴 — 设计笔记

Status: design note, 2026-12-29. 来源：SpaceXSI 的
[Grok University](https://learn.grok.com/)（2026-12-07 beta 上线，
2026-12-29 核目录 22 项：AI Fluency 3 / Grok Bot 12 / Grok Build 7）。
它是产品学校，不是学位大学；本文只摘录三个可迁移的机制，
不照搬课程内容、不引入其产品依赖。所有映射均为 SiliconPath
自己的设计，落地前仍走样章先行与机器门禁。

## 0. 总原则：两条轴不要混

SiliconPath 已有领域掌握轴（stage 0/1/10/50/100 + 诊断判分）。
Grok 的成熟度是另一条轴：**与 AI 协作的方式**。一个学习者可以
PLL 掌握到 50、AI 协作只有 L2，也可以反过来。两轴分开测、
分开显示，任何一轴都不许用自报代替证据——与现有「掌握变绿
须判分/诊断、不靠自报」同一规矩。

## 1. 五级成熟度 → 学习者 AI 协作分级

原模型（AI Adoption Maturity Model）：Assisting（自己用 AI
答疑/补全）→ Tasking（单件小任务）→ Directing（多轮指挥一个
agent 并逐件审查）→ Delegating（带验收标准异步交办）→
Orchestrating（定目标与护栏、只处理异常）。它还区分
readiness（信心/意愿/工具）与 capability（真能用 AI 干活），
并列出卡住人的阻碍（没工具、没时间、怕、不会应用、没人教
判断输出、看不懂 AI 代码、赶进度不敢查）。

映射到 SiliconPath：

| 级别 | 学习者行为（芯片语境） | AI 导师行为 | 升级证据（机器可查） |
|---|---|---|---|
| L1 Assisting | 问概念、查公式 | 苏格拉底式答疑，不给整题答案 | 诊断题独立作答记录 |
| L2 Tasking | 让 AI 算一个预算/画一张图并核对 | 给结果+假设清单，要求学习者复算 | 复算题：改一个参数后答案仍对 |
| L3 Directing | 给 AI 写模块规格，多轮审查其模型/代码 | 按规格执行，暴露推理与中间量 | 规格-产物-审查三元组存档，审查抓到 ≥1 处 planted error |
| L4 Delegating | 写验收标准，异步交办一个子系统建模 | 自主执行，回来交证据包 | 验收标准先于执行落盘；证据包过 validator |
| L5 Orchestrating | 编排多 agent 做模块级闭环（指标→建模→验证） | 多 agent 分工，学习者只裁决冲突 | 合并审查记录 + 冲突裁决记录 |

设计要点：

- **同题五级演示**：借原模型「同一任务在每一级长什么样」的
  讲法，选一个 PLL 任务（如环路带宽预算）做五级对照页，
  学习者一眼看懂自己在哪级、下一级要练什么。
- **阻碍清单先行**：入门诊断先问 readiness 阻碍（没工具/
  没时间/怕用错），再测 capability；阻碍不同，处方不同，
  不把「没装工具」误判成「学不会」。
- **L5 不前置**：领域 stage < 10 的学习者不推编排练习，
  先把判断力练出来；编排放大的是已有判断，不是替代品。

## 2. 28 项耐用技能 → 只取子集，变成题型

原框架（AI Durable Skills Framework）：2 家族 7 域 28 技能——
AI Thinking（批判推理 / 判断与问责 / 适应学习，12 项）与
AI Fluency（委派 / 指令与上下文 / 输出验证 / Agent 与工作流
运营，16 项）。全量照搬会变成玄学打分卡；SiliconPath 只取
与芯片学习强相关的 10 项，每项落成一种可判分题型：

| 技能 | SiliconPath 题型 |
|---|---|
| Frame the problem | 章首问题：先写指标与约束，再看正文 |
| Check sources and facts | 给一段 AI 生成的抖动数字，指出缺积分带/参考档并回查原文 |
| Calibrate trust in AI | 同一结论给三档来源（论文实测/仿真/模型口述），选可信档并说明 |
| Form independent judgments | 先独立估算量级，再看 AI 答案，偏差 >3× 必须解释 |
| Define acceptance criteria | 交办前写「什么叫做完」：指标、容差、证据形式 |
| Supply relevant context（并限制） | 给 agent 拼上下文包：选必需文件，删无关材料 |
| Standardise reusable instructions | 把重复指令沉淀成模板/skill，第二次使用免重述 |
| Review AI reasoning | 审一段推导，定位跳步与单位错误 |
| Diagnose AI errors | 对抗纠错题：AI 产物含 planted fault（亚稳态、时序违例、3 dB 公式错），看波形/数字定位 |
| Protect data and privacy | 判断哪些材料可进云模型（脱敏后）哪些永不外发 |

门禁：每种题型至少 1 道机器判分题进题库才算落地；
不做 28 项徽章墙，不用 LLM 当唯一裁判——判分锚在
数值、波形真值、validator 结果上。

## 3. Directing Agents → 贡献者与双 AI 协同规范

原课程（Directing Agents，13 课，带徽章）五条：从近期胜果
选下一个 agent 任务；每个 agent 只给所需上下文；重复指令
沉淀成共享 skill 与规则；只连必需的 MCP；一个任务并行拆分、
合并后统一审查。配套细节：共享 checkout 默认、触碰同文件或
共享接口时用隔离 worktree；合并前查四件事——各 agent 改了
什么、worktree 有无残留、测试/linter、跨 agent 冲突；
rule 是 must/never 约束，skill 是可复用流程，两者分开。

映射到 SiliconPath（与 docs/COLLAB.md 现有划界合并）：

1. **上下文包模板**：每个节点/章节任务开工前落一个短包——
   目标、验收标准、必需文件清单、禁止触碰目录、证据形式。
   包越小越好；「把整个仓库都读一遍」视为反模式。
2. **文件所有权拆分**：并行任务按目录/文件划界（现有
   网页层/教材层划界即此），同文件或共享接口才上 worktree
   隔离，不为隔离而隔离。
3. **合并审查清单**：合并前四查（改动对账 / 残留检查 /
   validator+测试 / 跨 agent 冲突）写进提交流程，
   reviewer 角色与作者角色分离，异模型审阅即此机制的实例。
4. **rule/skill 分层**：must/never 进 AGENTS/COLLAB 类规则
   文件；可复用流程进 skill；重复出现两次的指令必须沉淀，
   不许第三次口头重述。
5. **工具最小化**：每个任务只开必需工具/MCP，清单写进
   上下文包；多开的工具面即多出的风险面。

## 4. 落地顺序（样章先行，不批量）

- P0（下个里程碑候选）：同题五级对照页（PLL 环路预算一题）
  + 入门诊断加 readiness 阻碍问项。验收：页面可打开、
  五级内容与本笔记表格一致、诊断结果能区分两轴。
- P1：对抗纠错题型进题库（先 5 道：公式 3 dB 错、积分带
  缺失、单位混用、亚稳态、时序违例），机器判分。
  验收：5/5 可判分、错解路径有反馈。
- P2：上下文包模板进 COLLAB 流程，贡献者 PR 模板加
  验收标准字段。验收：新 PR 实际使用一次并留痕。
- 明确不做：徽章体系、28 项全量打分、营销/销售等垂直
  课程式内容、任何 Grok 产品依赖。

## 5. 反模式（不要照搬）

- 把成熟度当身份标签贴人（「你是 L2」）；它描述的是
  某个任务上的工作方式，同一人不同任务可不同级。
- 用 AI 生成占比、提示词长度之类代理指标冒充能力证据。
- 课程免费 ≠ 练习免费：设计练习时默认学习者只有免费
  工具，付费产品路径只作可选标注。
- 宏大叙事（取代工程师/超级个体）不进教材；教材只认
  物理可实现、数字带假设、证据可复查。

参考（2026-12-29 核）：
[目录](https://learn.grok.com/catalog) ·
[AI Adoption Maturity Model](https://learn.grok.com/courses/ai-adoption-maturity-model) ·
[AI Durable Skills Framework](https://learn.grok.com/courses/ai-durable-skills-framework) ·
[Directing Agents](https://learn.grok.com/courses/directing-agents)
