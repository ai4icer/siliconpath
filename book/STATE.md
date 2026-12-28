# STATE
- 总页数：28（2026-12-28，PLL 卷 6 章 M0 精修草稿，16 幅代码矢量图全嵌入，无孤页/半页空洞；原 33 页含占位与截断）
- 已完成：
  - **教材层（M0 + 排版微调）**：
    - PLL Ch1–Ch6 精修完成（草稿待人工终审；Ch1–2 统一 $K_{\text{VCO}}$ 为 $\text{rad/(s}\cdot\text{V)}$ 并修习题 1.3/2.5；Ch3–6 修复 TDC 3 dB 误差、SDM $N^2$ 重复计算、Adler 相位误述、Ch6 噪声单位与单边电流谱、截断/笔误/ASCII 残留，补齐例题、钓鱼纠偏与 24 道梯度练习及答案要点）。
    - 配图：16 张代码生成 SVG 全量嵌入（新增 `fig12`–`fig16` 纯 Python+numpy 矢量图）。
    - 排版微调：每章首图 `placement: bottom`、钓鱼纠偏框 `breakable: false`，保持 28 页均衡排版。
  - **网页层（M1 完成）**：
    - 三入口极简首屏 + 可缩放/拖拽/点击概念图谱（PLL 18 节点全亮 `详课` 徽章 / ADC 18 / 全景 36）。
    - **18/18 PLL 中文互动详课**（`lessons/pll/*.json`，72 道即时判分题 + 24 处矢量配图挂载 + PDF 精确页码锚点 + 证据锚点展示）。
    - **52/52 中文微切片**（`lessons/foundations/*.json`，52 道即测即判微自测，课内抽屉直读）。
    - 全站 **0 处外跳 GitHub**；保留并接通路径编译器、诊断跳级与 1/3/7/21 天间隔复习。
  - **网页层（M2 完成）**：
    - 新增 `site/animations.js`：**3 个纯 Canvas 实时物理仿真动画**（零视频文件、零外部库），同步挂入 `#animations` 动画实验室与 5 节互动课内：
      1. `pll-lock`（Type-II 二阶线性阶跃响应 + 控制电压/相位误差 + 动态锁相表盘 + 周跳预警）
      2. `phase-noise-bw`（二型二阶/砖墙双模式对数 PSD + `10 kHz–20 MHz` 实时积分抖动 U 形谷底 + 示波器上升沿余辉，对齐 Ch3 例 3.2）
      3. `sampling-quantization`（时域零阶保持量化阶梯 + 混叠倒转重建波 + `±0.5 LSB` 误差带 + 256 点 Hann 窗 DFT 频谱折叠）
    - 升级 `adc.sampling-quantization` 为完整中文互动详课（`lessons/adc/sampling-quantization.json`，4 道即时判分题 + 5 片微切片绑定）；全站累计 **19 节互动详课**（`76` 道课后题）+ **52 片微切片**（`52` 道自测）= **128 道自动判分题**。
- 协同留言：按 `docs/COLLAB.md` 第 2/6 条，M0、M1 与 M2 均由 Antigravity 推 `main`；`content/*.md` 保持未改，`tools/validate.py` PASS。
- 下一节：
  - Antigravity：**M3 模拟基础模块领域节点与课**（按 `docs/ROADMAP.md` 与 `schema/unit.schema.json` 新增 `content/analog/` 节点及中文课，并推进卷一第 1 章 8–15 页 Razavi 风格 PDF 草稿与代码配图）。
  - Muse：对 M0 精修后的 Ch3–6 与 M2 物理模型口径做异模型复审，并按 `book/OUTLINE-1000.md` 协同推进卷一模拟基础模块。
- 目标：1000+ 页；每日 1 节约 8-15 页（按卷独立输出 PDF，避免卷一扩写影响卷二页码）
