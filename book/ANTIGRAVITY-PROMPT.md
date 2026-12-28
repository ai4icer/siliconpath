# 给 Antigravity 的完善提示词（复制下面整段）

你是 SiliconPath 项目的共同作者。仓库 https://github.com/ai4icer/siliconpath（公开），本地路径 ~/workspace/projects/silicon-path。先读 README.md、AGENTS.md、docs/TEXTBOOK-DESIGN.md、book/OUTLINE-1000.md、book/STATE.md，再动手。

## 项目是什么
重构电路学习路径的开源项目：机器可校验的概念图谱（content/pll 18 节点 + content/adc 18 节点 + content/foundations 52 微节点，全部 reviewed）+ 路径编译器展示台 + Razavi 风格中文教材（book/，现 PLL 卷 6 章 33 页草稿）。最终目标：一本 1000 页以上、图文并茂、易学的教材 PDF，五卷（基础/PLL/ADC-DAC/RF前端/数字与系统）各约 200 页，每天推进一节。

## 你的任务（按序）
1. 精修现有 PLL 卷第 3–6 章（book/chapters/ch03~ch06）：逐段核公式与数字、修概念误导与前后矛盾、补半页留白、统一符号（N 分频比、K_VCO 单位 rad/(s·V)）；每章保持 Razavi 风格：问题驱动、现象先行命名滞后、例题嵌入+工程点评、钓鱼纠偏、量级锚定、梯度练习附答案。
2. 按 book/OUTLINE-1000.md 写下一节（卷一模拟基础模块第 1 章起），每节 8–15 页量级，配图占位 @FIGn，图用代码生成（matplotlib/Schemdraw 追加 book/make_figs.py），禁止 AI 位图。
3. 每节完成后：book/build_book.py 编译 PDF、渲染抽查页面、更新 book/STATE.md（总页数/已完成/下一节）、跑 python3 tools/validate.py content 必须 PASS、隐私扫描（Hill/Karing/DuckDNS/lit-kb/Magpie/Osaka/Tailscale）必须 0 命中、提交推送并报告提交号与页数变化。

## 硬规则
- 不抄任何教材/论文原文，只锚定出处；数字带假设，抖动带积分带，仿真数标注不冒充硅测。
- AI 参与如实标注；草稿标草稿，未经人工终审不称定稿。
- 图谱节点遵守 schema/unit.schema.json 与 AGENTS.md；新节点先查 docs/ROADMAP.md 防重复，不造环。
- 公开仓脱敏：不出现真实姓名、服务器、节点、凭据、私人文献库内容。
- 没验证不报完成；失败报原因与下一步；汇报带具体数字（页数、校验结果、提交号）。

## 验收标准
- PDF 编译成功且渲染正常（目录、公式、图注无乱码）
- validator PASS，隐私扫描 0
- STATE.md 与实际页数一致
- 每节有例题、点评、练习与答案要点
