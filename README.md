# SiliconPath

[![validate](https://github.com/ai4icer/siliconpath/actions/workflows/validate.yml/badge.svg)](https://github.com/ai4icer/siliconpath/actions/workflows/validate.yml)

> SiliconPath 为 AI 时代而生：让每一个人——从高中生到跨界工程师——都能借助 AI 学会芯片设计。不是把四年课程压缩，而是重构路径本身：概念图谱导航、按需微切片补齐前置、动画与例题把抽象变可见、即时判分验证掌握。目标只有一个：人人都能设计芯片的大发展时代。
>
> SiliconPath is built for the AI era: anyone — from high-school students to engineers crossing fields — can learn chip design with AI. We don't compress a four-year curriculum; we rebuild the path itself: a concept graph for navigation, just-in-time micro-slices for prerequisites, animations and worked examples that make the abstract visible, and instant grading that verifies mastery. One goal: an era where everyone can design chips.

**把芯片与硬件设计学成一张图，而不是一堆散乱论文。**  
**Learn chip & hardware design as a connected graph, not a pile of papers.**

在线互动教材：**https://ai4icer.github.io/siliconpath/**

SiliconPath 是一套面向零基础到进阶工程师的开源芯片设计互动教科书与机器可校验概念图谱。传统路径往往要求先啃完高等数学、信号与系统、模拟电路才能碰锁相环或数据转换器；SiliconPath 将前置数理拆解为 3–8 分钟即学即用的课内微切片，用有向无环图（DAG）串联五个核心领域的全部概念节点，每一课均包含问题驱动开场、物理直觉、慢镜头公式推导、纯代码矢量原理图、实时物理仿真、工程算例与自动判分测验，并与五卷 Typst 排版的教材 PDF 同源双向锚定。

## 五卷内容与规模

全站与五卷同源教材已完整覆盖芯片设计五大核心领域（**72 个核心概念节点 + 52 个前置微切片 = 124 个校验节点**，**五卷共 223 页宽留白教材 PDF**，**89 张纯代码生成矢量原理图**，**11 个实时双语 Canvas 物理交互仿真**，**20 张跨五卷实战排障经验卡（`#debug` 图鉴）**，**340 道自动判分题 + 10 道 AI 协作与对抗纠错审校题**，**72/72 节点与五卷 PDF 精确页码双向锚定**），支持中/英双语即时切换（`?lang=en`）、中英术语别名即时搜索（`/` 或 `⌘K`）与 PWA 离线安装：

1. **卷一 · 模拟集成电路基础**（12 课 · [PDF 教材](book/siliconpath-vol1-analog.pdf)）：MOS 器件物理、单级放大与电流镜、差分对与噪声、负反馈与 Miller 频率补偿、Bandgap 基准、LDO 与共质心版图 / PVT 签核。
2. **卷二 · 锁相环与频率综合 PLL**（18 课 · [PDF 教材](book/siliconpath-pll-book.pdf)）：相位噪声与积分抖动、PFD/电荷泵二型环路稳定性、LC/环形 VCO 相噪机制、参考杂散、$\Sigma\Delta$ 小数分频、ADPLL/TDC/DCO 与注入锁定。
3. **卷三 · 数据转换器 ADC/DAC**（18 课 · [PDF 教材](book/siliconpath-vol3-adc.pdf)）：奈奎斯特采样与混叠、量化噪声与 ENOB、自举与底板采样开关、StrongARM 比较器、SAR / 流水线 / 时间交织 / $\Sigma\Delta$ 调制与混合架构。
4. **卷四 · 射频前端 RFIC**（12 课 · [PDF 教材](book/siliconpath-vol4-rf.pdf)）：$50\ \Omega$ 阻抗变换与 Smith Chart、片上螺旋电感、Friis 级联噪声系数与 IIP3、源极退化 LNA、混频器与 LO Reciprocal Mixing、功放与毫米波相控阵。
5. **卷五 · 数字与混合信号系统**（12 课 · [PDF 教材](book/siliconpath-vol5-digital.pdf)）：CMOS 反相器延迟与功耗、STA（Static Timing Analysis）、CDC（Clock-Domain Crossing）与异步 FIFO、供电完整性（PDN）、6T SRAM、高速 SerDes 均衡/CDR 与全芯片协同签核。

详细节点路线见 [docs/ROADMAP.md](docs/ROADMAP.md)。

## 仓库结构

- `content/<domain>/*.md` — 概念节点与前置微节点定义（Markdown + YAML schema）
- `lessons/<domain>/*.json` & `lessons/experience.json` — 72 节中文互动详课、52 个前置微切片与 20 张中英双语流片/仿真排障经验卡（含破障卡片、慢镜头推导与 340 道判分题）
- `site/` — 三入口中英双语首页、分步翻页/全文连读互动课渲染器、中英别名即时搜索、可缩放 DAG 知识图谱、11 个实时双语物理仿真、AI 芯片审校演练场与排障图鉴（`#ai-lab` / `#debug`）、PWA 离线支持与 `site/figs/*.svg`
- `book/` — 五卷 Typst 同源教材章节源码、`book/figs/*.svg` 矢量图生成器、编译管线 `book/build_book.py` 与 `book/anchors.json`
- `schema/unit.schema.json` — 节点元数据校验 Schema
- `tools/validate.py` — 图谱 DAG、五卷双向页码锚点、拓扑序、SVG XML、排障经验卡与仓库卫生校验器
- `tools/test_platform.js` — 路径编译器、1/3/7/21 天间隔复习、11 个物理仿真模型、中英检索别名、10 道 AI 审校真题、20 张排障经验卡与 340 道题库回归测试

## 本地校验与构建

```bash
pip install pyyaml
python3 book/build_book.py --vol all
python3 tools/build_site_data.py
python3 tools/validate.py content
python3 tools/validate.py content --full
node tools/test_platform.js
```

## 贡献与许可

贡献规范见 [CONTRIBUTING.md](CONTRIBUTING.md)；文献如何经质量分级、原创转化与审阅门禁进入教材，见 [docs/EVIDENCE-PIPELINE.md](docs/EVIDENCE-PIPELINE.md)。  
教材与课程内容采用 CC BY-SA 4.0 许可，代码采用 MIT 许可，详见 [LICENSE.md](LICENSE.md)。
