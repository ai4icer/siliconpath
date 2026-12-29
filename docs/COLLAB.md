# 双 AI 协同协议（Muse 紫灵 × Antigravity）

## 分工划界（防冲突）
- Antigravity：网页层——首屏三入口、可点击图谱、节点课页、Canvas/SVG 动画、站点构建脚本（site/ 或根目录前端文件）
- Muse：教材层——book/ 章节起草精修、配图、PDF 编译、每日 cron 推进、异模型审阅
- 共享：content/ 节点（改前先看 STATE.md）、docs/PRODUCT.md 产品定义、book/STATE.md 进度状态

## 交接规则
1. 动手前先 git pull，读 book/STATE.md 与 docs/PRODUCT.md
2. 只改自己划界内的目录；跨界改动先在 STATE.md 留一行说明再改
3. 每步提交信息写清：做了什么、页数/节点数变化、validator 结果
4. 提交前：python3 tools/validate.py content PASS + 隐私扫描 0（按本地未提交规则表）
5. 公式与单位统一：K_VCO 用 rad/(s·V)，N 为分频比；数字带假设
6. 发现对方的错误：直接修并在提交信息注明，不留着等对方
7. STATE.md 是唯一进度事实源：总页数、已完成、下一节、待修清单

## 验收
- 网页：可打开验证的 URL，渲染抽查
- 教材：PDF 编译成功、逐章查图嵌入、页数与 STATE 一致
- 双方互审：Muse 每日任务顺带审 Antigravity 当日提交；Antigravity 审教材公式

## 上下文包与合并前四查（对齐 `.github/pull_request_template.md`）
- **最小上下文包**：每次任务开工只取目标节点/章节必需文件，明确划定只读边界，避免整仓无差别灌入上下文。
- **合并前四查**：① `git diff --name-only` 核对文件所有权；② 工作区无临时脚本/截图残留；③ `validate.py content`、`validate.py content --full`、`node tools/test_platform.js` 全绿；④ 隐私与 NDA 红线 `privacy=0`。
