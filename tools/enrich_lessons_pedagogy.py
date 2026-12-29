#!/usr/bin/env python3
"""Equip all 72 interactive web lessons (lessons/<domain>/*.json) with:
  1. 100% vector SVG figure coverage (0 lessons without figures)
  2. Tailored beginner comprehension-barrier cards (`obstacle`: 卡壳点 / 破障)
  3. Step-by-step physical/algebraic derivations (`derivation`: 慢镜头推导 + 极限与量纲自检)

Idempotent: updates section[0] (`obstacle`) and section[1] (`derivation` + `figures`) cleanly
while preserving all existing body paragraphs, worked examples, anim_slots, and quizzes.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Map: node_id -> { "figs": [(src, caption), ...], "obstacle": (q, a), "derivation": (title, [steps...], check) }
PEDAGOGY = {
    # ===================== DOMAIN 1: ANALOG (12) =====================
    "analog.landscape": {
        "figs": [("site/figs/ana_hexagon_map.svg", "图：模拟集成电路六角形指标相互约束与真实前端信号链角色分工。")],
        "obstacle": (
            r"为什么不能跳过模拟电路，直接把麦克风或天线的微弱电压接进数字芯片引脚？",
            r"数字逻辑门的翻转门槛高达几百毫伏，而麦克风/天线信号只有几十微伏到一毫伏——直接送进去连一个 0 和 1 都掀不动，还会被电源纹波和量化台阶彻底淹没。模拟前端就是替数字大脑把微弱物理信号干净放大、滤除干扰并配好稳压基准的“感官放大镜”。",
        ),
        "derivation": (
            "单管本征增益天花板是怎么由跨导与输出电阻拼出来的？",
            [
                r"把饱和区 MOS 管在偏置点局部拉直：栅极每动 $\Delta v_{gs}$，漏极就多抽电流 $i_d = g_m v_{gs}$（跨导 $g_m = 2I_D/V_{\text{ov}}$）。",
                r"假如漏极接的是理想无穷大恒流源负载，这股电流无处可去，只能全部流过管子自己的沟道有限内阻 $r_o \approx 1/(\lambda I_D)$。",
                r"两者相乘即得单管所能挤出的理论极限电压放大倍数：$|A_{v,\max}| = g_m r_o \approx \frac{2I_D}{V_{\text{ov}}}\cdot\frac{1}{\lambda I_D} = \frac{2}{\lambda V_{\text{ov}}}$（偏置电流 $I_D$ 约消！）。",
            ],
            r"当过驱动 $V_{\text{ov}}$ 压小或沟长 $L$ 加长（$\lambda$ 减小）时本征增益上升，但管子寄生电容变大、速度变慢——这就是六角折中的第一对跷跷板。",
        ),
    },
    "analog.mos-physics-biasing": {
        "figs": [],
        "obstacle": (
            r"小信号等效电路里，为什么明明挂着 1.2 V 的直流电源 $V_{\text{DD}}$，画小信号图时却直接把 $V_{\text{DD}}$ 画成“接地”？",
            r"小信号图只关心**相对于静态偏置点的微小变化量 $\Delta v$**！理想直流电源无论电流怎么变，它的电压恒定死锁在 $1.200\text{ V}$，变化量 $\Delta V_{\text{DD}} \equiv 0\text{ V}$。在小信号眼里，“电压变化恒为零的点”就叫做**交流地（AC Ground）**！",
        ),
        "derivation": (
            "从平方律电流公式一步步求导推出跨导 gm 的三种等价写法",
            [
                r"写出饱和区直流方程：$I_D = \frac{1}{2}\mu_n C_{\text{ox}}\frac{W}{L}(V_{\text{GS}} - V_{\text{th}})^2 = \frac{1}{2}\beta V_{\text{ov}}^2$。",
                r"对 $V_{\text{GS}}$ 求一阶偏导得写法一：$g_m \equiv \frac{\partial I_D}{\partial V_{\text{GS}}} = \mu_n C_{\text{ox}}\frac{W}{L} V_{\text{ov}}$（固定过驱动调尺寸时最好用）。",
                r"把 $V_{\text{ov}}$ 或 $\beta$ 代换进 $I_D$，立即得到写法二 $g_m = \frac{2I_D}{V_{\text{ov}}}$（算跨导效率 $g_m/I_D$ 最快）与写法三 $g_m = \sqrt{2\mu_n C_{\text{ox}}\frac{W}{L}I_D}$（固定电流改宽长比时看趋势最准）。",
            ],
            r"量纲自检：电流 $\text{A}$ 除以电压 $\text{V}$ 等于电导单位西门子 $\text{S}$（毫安除以伏特即 $\text{mS}$，倒数 $1/g_m$ 就是欧姆量级阻抗，如 $2\text{ mS} \leftrightarrow 500\ \Omega$）。",
        ),
    },
    "analog.single-stage-amplifiers": {
        "figs": [],
        "obstacle": (
            r"共源放大器为什么不能直接把漏极负载电阻 $R_D$ 换成 100 kΩ 来拿超高增益？",
            r"因为电阻同时挡住了直流偏置电流！$200\ \mu\text{A}$ 直流流过 $100\text{ k}\Omega$ 要吃掉整整 $20\text{ V}$ 直流压降，在 $1.2\text{ V}$ 供电下直接把底部放大管挤死在深线性区。改用有源 PMOS 电流源做负载，直流只占 $0.2\text{ V}$ 过驱动，交流却呈现几十千欧到兆欧级动态高阻！",
        ),
        "derivation": (
            "Cascode（共源共栅）为什么能把输出阻抗暴增 gm·ro 倍？",
            [
                r"在输出端往上施加测试电压 $v_{\text{test}}$、测流入测试电流 $i_{\text{test}}$（底部管 $M_1$ 栅极静默，简化为接地电阻 $r_{o1}$）。",
                r"全部测试电流必须穿过底部 $r_{o1}$，故中间屏蔽节点电位被垫高为 $v_x = i_{\text{test}} r_{o1}$，导致上方共栅管 $M_2$ 的栅源小信号压差变为 $v_{gs2} = 0 - v_x = -i_{\text{test}} r_{o1}$。",
                r"对 $M_2$ 列欧姆定律：$i_{\text{test}} = g_{m2} v_{gs2} + \frac{v_{\text{test}} - v_x}{r_{o2}}$，移项合并立得 $R_{\text{out}} = \frac{v_{\text{test}}}{i_{\text{test}}} = r_{o1} + r_{o2} + g_{m2} r_{o2} r_{o1} \approx (g_{m2} r_{o2}) r_{o1}$！",
            ],
            r"极限自检：若去掉 $M_2$ 的跨导放大作用（令 $g_{m2}\to 0$），公式自动退化为两只电阻简单串联 $r_{o1} + r_{o2}$；正是 $M_2$ 死死护住中间节点电位，才把内阻放大了上百倍。",
        ),
    },
    "analog.current-mirrors": {
        "figs": [],
        "obstacle": (
            r"既然放大器输入管喜欢高 $g_m/I_D$（小过驱动 $V_{\text{ov}}$）省电，为什么电流镜偏偏反过来要用大 $V_{\text{ov}}$ 和长沟道 $L$？",
            r"因为两者的任务完全相反！输入对管要把小电压放大成大电流（要高 $g_m$）；而电流镜最怕两管随机阈值失配 $\Delta V_{\text{th}}$ 变成虚假的电流误差 $\Delta I / I = (g_m / I_D)\Delta V_{\text{th}} = \frac{2}{V_{\text{ov}}}\Delta V_{\text{th}}$！把 $V_{\text{ov}}$ 做大、沟道 $L$ 拉长，才能对阈值抖动最“迟钝”、复印最准！",
        ),
        "derivation": (
            "二极管连接参考管是如何自动“自洽”出精确栅压并按比例复印电流的？",
            [
                r"参考管 $M_1$ 栅漏短接（$V_{\text{DS1}} = V_{\text{GS}}$），只要导通就满足 $V_{\text{DS1}} > V_{\text{GS}} - V_{\text{th}}$，**永远稳坐饱和区**，迫使自身栅压稳定在能吞下 $I_{\text{REF}}$ 的唯一水位。",
                r"输出管 $M_2$ 共享同一根栅源母线（$V_{\text{GS2}} = V_{\text{GS1}}$），采用 $K$ 倍个完全相同的单位晶体管并联。",
                r"两式相除消去工艺常数：$\frac{I_{\text{OUT}}}{I_{\text{REF}}} = K \cdot \frac{1 + \lambda V_{\text{DS2}}}{1 + \lambda V_{\text{DS1}}}$；再叠一层宽摆幅 Cascode 钳平两管漏压差（$V_{\text{DS2}} \approx V_{\text{DS1}}$），系统性复印误差立即从百分之几暴跌至万分之几！",
            ],
            r"版图自检：做 $1:4$ 电流镜必须画 $1$ 颗加 $4$ 颗同尺寸单元管共质心交错并补齐边缘 Dummy 管，严禁只把单管宽度 $W$ 乘 4（边缘刻蚀与应力失配会毁掉比例）。",
        ),
    },
    "analog.differential-pairs": {
        "figs": [],
        "obstacle": (
            r"差分对的公共源极节点明明悬在尾电流源顶上、没接芯片地线，为什么算差模增益时能直接把它画成“接地（交流虚地）”？",
            r"因为左右输入施加的是**一正一负对称反相小信号**（$+v_{id}/2$ 和 $-v_{id}/2$）：左管多抽 $+\Delta i$ 的同一瞬间，右管恰好少抽 $-\Delta i$，一加一减在公共源极汇合处净交流电流恒为零，尾节点电位纹丝不动（$\Delta v_s = 0$），在交流小信号意义下跟接了地线完全等价！",
        ),
        "derivation": (
            "有限尾电流阻抗 R_tail 存在失配时，共模干扰是怎么泄漏成差模假信号的？",
            [
                r"沿对称轴竖切共模半边电路：总尾阻抗 $R_{\text{tail}}$ 被左右两半平分电流，故每半边源极串联的退化电阻必须翻倍写为 $2 R_{\text{tail}}$。",
                r"代入源极退化增益公式得左右单端共模增益：$A_{\text{cm1}} \approx -\frac{R_{D1}}{2 R_{\text{tail}}}$，$A_{\text{cm2}} \approx -\frac{R_{D2}}{2 R_{\text{tail}}}$。",
                r"取全差分输出相减：$v_{\text{od,leak}} = (A_{\text{cm1}} - A_{\text{cm2}})v_{\text{ic}} \approx -\frac{\Delta R_D}{2 R_{\text{tail}}}v_{\text{ic}}$——失配 $\Delta R_D$ 乘共模干扰就变成了假差模信号，唯有把 $R_{\text{tail}}$ 做极大才能锁死它！",
            ],
            r"极限自检：当尾电流源绝对理想（$R_{\text{tail}} \to \infty$）或左右版图 $100\%$ 零失配（$\Delta R_D = 0$）时，共模转差模泄漏严格归零（$\text{CMRR} \to \infty$）。",
        ),
    },
    "analog.noise-in-analog": {
        "figs": [],
        "obstacle": (
            r"噪声明明发生在放大器内部的沟道和负载管里，为什么工程师非要把它除回输入端变成“输入等效噪声（Input-Referred Noise）”？",
            r"如果只看输出端噪声：一个断了线的死放大器（增益 $=0$）输出噪声几乎为零，难道它比增益 100 倍的好放大器更优秀吗？当然不是！只有把输出总噪声除以放大倍数折回输入门口，才能直接跟门口微伏级的真实传感器信号同台比大小，一眼看出信噪比还剩多少！",
        ),
        "derivation": (
            "有源负载放大器中，为什么放大管跨导要大、而负载电流源管跨导反而要小？",
            [
                r"汇总输出端两路独立不相关热噪声电流方差：输入管贡献 $4kT\gamma g_{m,\text{in}}$，有源负载管贡献 $4kT\gamma g_{m,\text{load}}$，功率相加为 $S_{i,\text{out}} = 4kT\gamma(g_{m,\text{in}} + g_{m,\text{load}})$。",
                r"折算回输入端栅极电压噪声功率谱密度，需除以输入跨导平方 $g_{m,\text{in}}^2$：",
                r"$$S_{v,\text{in}} = \frac{S_{i,\text{out}}}{g_{m,\text{in}}^2} = \frac{4kT\gamma}{g_{m,\text{in}}}\left(1 + \frac{g_{m,\text{load}}}{g_{m,\text{in}}}\right)$$",
            ],
            r"趋势自检：输入管 $g_{m,\text{in}}$ 在分母（越大越安静！）；负载电流源 $g_{m,\text{load}}$ 在括号分子（应当压低 $g_{m,\text{load}}/I_D$ 即取大过驱动、长沟道，让负载管别添乱！）。",
        ),
    },
    "analog.feedback-stability": {
        "figs": [
            ("book/figs/fig_v1_11-feedback-loop.svg", "图 1：负反馈闭环框图、STB 环路断点位置与波特图相位裕度（PM）几何定义。"),
            ("book/figs/fig_v1_12-miller-split.svg", "图 2：两级运放跨接Miller 电容 C_c 实现极点反向分裂及Nulling Resistor R_z 消除 RHP 零点。"),
        ],
        "obstacle": (
            r"加电容不是应该让电路所有节点变慢吗？为什么跨接一只小小 Miller 电容 $C_c$，第一级主极点变慢，第二级次极点反而往高频跑快了（极点分裂）？",
            r"分低频和高频两帧看就豁然开朗：低频时第二级反相放大 $-g_{m2}R_2$ 倍，让第一级看到 $(1+g_{m2}R_2)C_c$ 的巨型Miller 倍增电容，把主极点狠狠压低；而到了高频交越区，$C_c$ 近似交流短路，直接把第二级放大管的栅极和漏极绑成一只低阻 $1/g_{m2}$ 二极管连接管！负载电容 $C_L$ 看到的驱动内阻从高阻 $R_2$ 骤降成百欧姆级 $1/g_{m2}$，次极点自然一飞冲天推向 $g_{m2}/(2\pi C_L)$！",
        ),
        "derivation": (
            "为什么Miller 电容会偷带一个讨厌的RHP Zero（RHP Zero），而串联 R_z = 1/g_m2 刚好消灭它？",
            [
                r"高频下第一级节点电压 $v_1$ 有两条路通往输出：正常经第二级跨导产生反相电流 $-g_{m2} v_1$，同时经电容 $C_c$ 直接前馈漏过去一股同相电流 $+s C_c v_1$。",
                r"令输出净电流为零（零点定义）：$s C_c v_1 - g_{m2} v_1 = 0 \implies s_z = +\frac{g_{m2}}{C_c} > 0$（落在复平面右半边！抬高增益的同时倒扣负相移）。",
                r"串联电阻 $R_z$ 后前馈支路重算平衡，零点变为 $s_z = \frac{1}{C_c(1/g_{m2} - R_z)}$：只要令 $R_z = 1/g_{m2}$，分母归零把零点轰向无穷远（若取 $R_z > 1/g_{m2}$ 甚至翻身变成救命的LHP 正相移零点！）。",
            ],
            r"量纲与极限自检：$1/g_{m2}$ 单位恰为欧姆（如 $g_{m2}=10\text{ mS} \implies R_z=100\ \Omega$）；当 $R_z \to 0$ 时退回原始RHP Zero $+g_{m2}/C_c$。",
        ),
    },
    "analog.ota-and-opamp": {
        "figs": [("book/figs/fig_v1_13-folded-vs-twostage.svg", "图：单级Folded-Cascode OTA 与两级 Miller Op-Amp拓扑及低压摆幅对比。")],
        "obstacle": (
            r"同样接上大电容负载 $C_L$，为什么单级Folded-Cascode OTA 负载电容越大越稳定，而两级 Miller Op-Amp负载电容越大越容易自激振荡？",
            r"看 $C_L$ 坐在主极点还是次极点上！单级Folded-Cascode OTA 全场只有输出端一个高阻节点，$C_L$ 自己就是主补偿电容（$C_L$ 越大，$\text{UGBW}=g_{m1}/(2\pi C_L)$ 越往低频缩，离内部极点越远越稳！）；而两级 Miller Op-Amp的 $\text{UGBW}=g_{m1}/(2\pi C_c)$ 被 $C_c$ 钉死不动，$C_L$ 坐在次极点 $f_{p2}=g_{m2}/(2\pi C_L)$ 分母里——$C_L$ 越大次极点越往回撞向交越频率，直接吞光相位裕度！",
        ),
        "derivation": (
            "全差分运放为什么少了共模反馈（CMFB）一上电必撞轨死机？",
            [
                r"全差分输出节点上下分别由高阻 PMOS 恒流源 $I_P$ 与 NMOS 恒流支路 $I_N$ 对顶，外部主反馈只认差值 $(V_{\text{out}+}-V_{\text{out}-})$，对平均值 $V_{\text{cm}}$ 完全失明。",
                r"工艺上哪怕只有 $0.5\%$ 微小电流失配（例如 $\Delta I = 0.5\ \mu\text{A}$），也只能流过输出节点数兆欧姆的高阻抗 $R_{\text{out}} = 2\text{ M}\Omega$。",
                r"欧姆定律算出共模漂移 $\Delta V_{\text{cm}} = \Delta I \cdot R_{\text{out}} = +1.0\text{ V}$，瞬间把两路输出同时顶死在 $1.2\text{ V}$ 电源天花板上！必须加独立 CMFB 环路实时采样共模水位并闭环调平上下电流（且 CMFB 自身也须满足 $\text{PM}\ge 60^\circ$）。",
            ],
            r"选型口诀：纯片上小电容高速采样选折叠式 Cascode；$1.0\text{ V}$ 低压要大输出摆幅（$V_{\text{DD}}-2V_{\text{ov}}$）或推阻容负载选两级 Miller Op-Amp。",
        ),
    },
    "analog.bandgap-reference": {
        "figs": [("book/figs/fig_v1_14-bandgap-ptat-ctat.svg", "图：负温漂 V_BE 与正温漂 K·ΔV_BE 互补合成 1.20 V 零温漂Bandgap 基准及简并死点启动机制。")],
        "obstacle": (
            r"硅片上每个二极管的饱和电流 $I_S$ 都随温度指数狂飘几万倍，凭什么把一大一小两只二极管电压相减就能得到绝对干净的热电压 $\Delta V_{\text{BE}} = V_T \ln M$？",
            r"全靠对数相减变除法！两只紧挨着同工艺制造、面积比严格为 $1:M$（如 $1:8$ 共质心九宫格）的寄生 PNP 灌入相等电流时，面积 $M$ 倍的管子电流密度是 $1/M$，相减 $\ln(I/I_S) - \ln(I/(M I_S)) = \ln(M)$——狂飘的脏工艺项 $I_S$ 和偏置电流 $I$ 在分子分母里连根约消，只剩下玻尔兹曼常数 $k$、电子电荷 $q$ 和数出来的整数 $M$！",
        ),
        "derivation": (
            "为什么零温漂合成出来的电压总是神秘地落在 ~1.20 V 附近？",
            [
                r"写出室温 $300\text{ K}$ 下的正负斜率：单个 PN 结 $\partial V_{\text{BE}}/\partial T \approx -1.60\text{ mV/K}$；提纯出的热电压 $\partial V_T/\partial T = +k/q = +0.08617\text{ mV/K}$。",
                r"令合成基准 $V_{\text{ref}}(T) = V_{\text{BE}}(T) + K \cdot V_T(T)$ 对温度求导为零：$-1.60 + 0.08617\,K = 0 \implies K \approx 18.57$（即 $\frac{R_2}{R_1}\ln M = 18.57$）。",
                r"代回室温 $V_T = 25.85\text{ mV}$ 与 $V_{\text{BE}} \approx 0.72\text{ V}$：$V_{\text{ref}} \approx 0.72 + 18.57\times 0.02585 \approx 1.20\text{ V}$（恰对应硅外推至 $0\text{ K}$ 的带隙能量 $E_{g0}/q$！）。",
            ],
            r"失调警示：误差运放输入失调 $V_{\text{os}}$ 直接加在仅 $54\text{ mV}$ 的 $\Delta V_{\text{BE}}$ 上，会被同一电阻比放大约 $9\sim 10$ 倍，故运放输入对必须大面积低失调或斩波消偏！",
        ),
    },
    "analog.ldo-regulator": {
        "figs": [("book/figs/fig_v1_15-ldo-loop-psrr.svg", "图：LDO 随负载剧烈游移的双极点结构与低/中/高频三段式电源抑制比（PSRR）曲线。")],
        "obstacle": (
            r"为什么一颗 LDO 数据手册封面上写着“PSRR 高达 70 dB”，接在 2 MHz 开关电源后面却连 15 dB 纹波都挡不住？",
            r"封面上写的 70 dB 只是**直流和极低频**下误差放大器靠高环路增益硬顶出来的成绩！到了 $1\sim 10\text{ MHz}$ 中频段，误差放大器带宽早已耗尽（环路增益跌破 1，主动抑制能力归零），而输出去耦电容的容抗（加封装寄生电感）还没小到能把纹波短路接地——正好掉进图右最脆弱的**中频 PSRR 死亡谷底**！",
        ),
        "derivation": (
            "负载电流突发跳变 ΔI 时，LDO 输出瞬间跌落 ΔV_droop 到底由谁决定？",
            [
                r"当数字核或射频功放在 $0.1\text{ ns}$ 内突然猛抽电流 $\Delta I_{\text{load}}$ 时，带宽为 $f_u$ 的误差放大器存在反应死区时间 $t_{\text{resp}} \approx \frac{1}{2\pi f_u}$。",
                r"在环路来得及拉低大尺寸 PMOS 功率管栅极之前，功率管维持原电流不动，新增电荷缺口 $\Delta Q \approx \Delta I_{\text{load}} \cdot t_{\text{resp}}$ 只能 $100\%$ 靠输出去耦电容 $C_L$ 割肉放电硬扛。",
                r"由电容定义立得瞬态电压深坑：$\Delta V_{\text{droop}} \approx \frac{\Delta I_{\text{load}}}{2\pi f_u C_L} + \Delta I_{\text{load}} R_{\text{ESR}}$。",
            ],
            r"量级锚定：片上无片外大电容（Capless）LDO 的 $C_L$ 仅百皮法级，若不把局域环路带宽推上数十至上百 MHz（或加动态快速下拉支路），$20\text{ mA}$ 阶跃就能瞬间把电源抽塌！",
        ),
    },
    "analog.gmid-methodology": {
        "figs": [],
        "obstacle": (
            r"到了 28 nm / 7 nm 短沟道工艺，课本里的平方律公式全算不准了，工程师难道靠在仿真器里瞎猜 $W$ 和 $L$ 凑指标吗？",
            r"绝不瞎猜！工业界把对单个晶体管的仿真扫描提前存成以**跨导效率 $g_m/I_D$（每投 1 毫安电流能换回多少毫西门子跨导，单位 $\text{V}^{-1}$）**为横轴的无量纲通用查表曲线——不管沟长和电流怎么缩放，同一 $g_m/I_D$ 严格对应同一个反型工作区（$20\ \text{V}^{-1}$ 弱反型省电高增益、$10\ \text{V}^{-1}$ 强反型高速抗失配），查表三步就能一次定准 $W$ 和 $I_D$！",
        ),
        "derivation": (
            "四步 gm/Id 查表 Sizing流水线（告别失效的 μ·Cox 手算常数）",
            [
                r"第 1 步（由带宽/噪声定 $g_m$）：例如折叠 OTA 驱动 $C_L$ 要达目标 $\text{UGBW}$，直接锁死 $g_m = 2\pi\,\text{UGBW}\cdot C_L$。",
                r"第 2 步（选工作区定 $g_m/I_D$ 算电流）：权衡增益 $g_m r_o$ 与速度 $f_T$ 选定甜点（如中反型 $g_m/I_D = 15\ \text{V}^{-1}$），立刻解出所需偏置电流 $I_D = \frac{g_m}{(g_m/I_D)}$！",
                r"第 3 步（查电流密度 $J_D = I_D/W$ 定管宽）：从该沟长 $L$ 查表读出对应电流密度 $I_D/W$，一除即得精确晶体管总宽度 $W = \frac{I_D}{(I_D/W)}$！",
            ],
            r"边界自检：热力学极限限制任何室温硅基 MOSFET 跨导效率不可能超过双极型管斜率 $q/(kT) \approx 38.7\ \text{V}^{-1}$（实际弱反型天花板约 $25\sim 28\ \text{V}^{-1}$）。",
        ),
    },
    "analog.layout-matching-pvt": {
        "figs": [("book/figs/fig_v1_16-common-centroid-pvt.svg", "图：Common-Centroid (ABBA)阵列、两端Dummy 器件与Guard Ring版图，以及 PVT 全局角 + Monte Carlo Cpk 签核。")],
        "obstacle": (
            r"我已经辛辛苦苦跑完了全部 45 个极端 PVT 工艺角仿真，为什么测运放失调还是 0 μV，非得再跑 200 次Monte Carlo不可？",
            r"因为 **PVT 全局角假设整块芯片同甘共苦**：在 SS 慢角里左管和右管一起变慢完全相同的幅度，两管依然是 $100\%$ 克隆双胞胎，永远测不出失调！只有**局部随机失配Monte Carlo（Mismatch MC）**才会按 Pelgrom 定律给相邻每根管子独立掷骰子扰动 $\Delta V_{\text{th}}$，抓出真实的芯片内失调分布 $\sigma$ 与量产良率 $C_{pk}$！",
        ),
        "derivation": (
            "为什么把版图从 AABB 改成共质心 ABBA，任意线性温度/应力梯度失调都能 100% 归零？",
            [
                r"设四只等距排开的单位管坐标为 $x \in \{-1.5d, -0.5d, +0.5d, +1.5d\}$，硅片存在线性阈值斜坡 $V_{\text{th}}(x) = V_0 + g\cdot x$。",
                r"若按 `A1 B1 B2 A2`（ABBA）对称摆放：A 组取最外两颗，平均质心坐标 $\bar{x}_A = \frac{-1.5d + 1.5d}{2} = 0$；B 组取正中两颗，平均质心坐标 $\bar{x}_B = \frac{-0.5d + 0.5d}{2} = 0$。",
                r"两组平均阈值之差 $\Delta V_{\text{os}} = g(\bar{x}_A - \bar{x}_B) = g(0 - 0) \equiv 0$！线性梯度斜率 $g$ 再大也被几何对称性彻底抵消（再在两端补齐 Dummy 管消除边缘刻蚀与 STI 应力不对称）。",
            ],
            r"量产门线自检：过程能力指数 $C_{pk} = \min(\text{USL}-\mu, \mu-\text{LSL})/(3\sigma) \ge 1.33$ 对应规格线留足 $\pm 4\sigma$ 安全垫（良率 $>99.99\%$）。",
        ),
    },

    # ===================== DOMAIN 2: PLL (18) =====================
    "pll.landscape": {
        "figs": [],
        "obstacle": (
            r"石英晶振明明又准又干净，为什么不直接买一颗 2.4 GHz 或 10 GHz 的高频石英晶振焊在主板上，省掉整颗复杂的锁相环？",
            r"卡在机械物理厚度极限！基频石英晶片的谐振频率反比于晶片厚度（$f \approx 1.66\text{ MHz}\cdot\text{mm} / d$）：$40\text{ MHz}$ 晶片厚约 $41\ \mu\text{m}$ 坚固可靠；若硬切到 $2.4\text{ GHz}$，石英片薄到只剩 **$0.7\ \mu\text{m}$（不到细菌直径）**，一碰即碎根本造不出来！全人类的高频精准时钟都必须靠 PLL 拿几十 MHz 晶振当锚去倍频驯服片上 GHz 振荡器。",
        ),
        "derivation": (
            "倍频 N 倍为什么逃不掉 20·lg(N) dB 的带内相位噪声铁税？",
            [
                r"当锁相环把参考频率 $f_{\text{ref}}$ 严格倍频 $N$ 倍到 $f_{\text{out}} = N f_{\text{ref}}$ 时，假设参考边沿在时间上随机抖晃了 $\Delta t$（例如 $1\text{ ps}$），带内低频处输出边沿也忠实跟着晃同样的绝对时间 $\Delta t$。",
                r"但输出周期 $T_{\text{out}} = T_{\text{ref}} / N$ 缩窄了整整 $N$ 倍！同样 $1\text{ ps}$ 时间晃动占周期的**相位角误差** $\Delta\phi_{\text{out}} = 2\pi \Delta t / T_{\text{out}} = N \cdot \Delta\phi_{\text{ref}}$ 被硬生生放大了 $N$ 倍！",
                r"功率谱密度正比于相位方差 $\Delta\phi^2$，因此带内相位噪声功率严格放大 $N^2$ 倍，取对数即 $+10\log_{10}(N^2) = +20\log_{10}(N)\text{ dB}$（如 $N=60$ 必涨 $+35.6\text{ dB}$）。",
            ],
            r"极限自检：当 $N=1$（零倍频锁相缓冲清洁器）时，$20\log_{10}(1) = 0\text{ dB}$，带内参考相噪 $1:1$ 原样传递不放大。",
        ),
    },
    "pll.what-is-a-pll": {
        "figs": [],
        "obstacle": (
            r"既然我们的目标是让输出频率等于 2.4 GHz，为什么环路里非要比较“相位（边沿对齐）”而不是直接比较“频率高低”？",
            r"因为有限增益的纯鉴频环路想维持一个非零控制电压 $V_{\text{ctrl}}$，就必须永久残留一点静态频率误差（好比后车只凭肉眼估前车车速，迟早越拉越远）；而相位是频率对时间的累积积分 $\phi = \int 2\pi f\,\mathrm{d}t$——只要平均频率还差 $0.0001\text{ Hz}$，相位差就会随时间无限越攒越大，逼着控制电压一直拧到**平均频差绝对等于零**为止！",
        ),
        "derivation": (
            "从时间抖动 σ_t 到角度相位误差 σ_φ 与单边带相噪积分的换算链条",
            [
                r"一个完整高频振荡周期 $T_0 = 1/f_0$ 对应一整圈相位角 $2\pi\text{ rad}$（或 $360^\circ$）。",
                r"按比例尺换算，均方根时间过零晃动 $\sigma_t$ 对应的弧度相位标准差即为 $\sigma_\phi = 2\pi f_0 \sigma_t$。",
                r"在频域里，单边带相噪 $\mathcal{L}(\Delta f)$ 只统计了载波右侧单边带功率；双边带对称求和乘 $2$ 并在指定频段 $[f_1, f_2]$ 积分即得总相位方差：$\sigma_\phi^2 = 2\int_{f_1}^{f_2} 10^{\mathcal{L}(f)/10}\,\mathrm{d}f \implies \sigma_t = \frac{\sigma_\phi}{2\pi f_0}$。",
            ],
            r"工程铁律自检：任何不注明积分起止带宽 $[f_1, f_2]$（如 $12\text{ kHz}\sim 20\text{ MHz}$）的飞秒抖动数字都是无效空话！",
        ),
    },
    "pll.divider-and-pfd": {
        "figs": [],
        "obstacle": (
            r"锁相环已经完全锁住、两路上升沿分秒不差对齐时，为什么 PFD 的 UP 和 DN 绝对不能真的输出“零宽度脉冲”，而必须故意同时亮起几百皮秒的复位窄脉冲？",
            r"为了消灭致命的**鉴相死区（Dead Zone）**！如果脉冲太窄连后面大尺寸电荷泵开关管的栅极电容都来不及推过阈值，在 $\Delta\phi \approx 0$ 附近就会出现一小段“相位偏了但电荷泵一滴电荷都不吐”的失控瞎眼区，VCO 会在死区里自由乱晃导致抖动暴增。在复位反与门路径故意加微小延迟，让锁定时 UP 和 DN **同时开启一窄条相等脉冲**（一充一放净电荷仍为 0），就能让鉴相增益在零点平滑连续过零！",
        ),
        "derivation": (
            "离散开关脉冲是怎么在低频下等效成连续线性增益 K_PD = I_CP / (2π) 的？",
            [
                r"设参考沿领先反馈沿相位角 $\Delta\phi$（弧度），占参考周期 $T_{\text{ref}}$ 的时间比例为 $\frac{\Delta\phi}{2\pi}$，故 UP 脉冲导通时间宽度为 $\Delta t = \frac{\Delta\phi}{2\pi} T_{\text{ref}}$。",
                r"导通期间电荷泵吐出恒定电流 $I_{\text{CP}}$，这一周期注入滤波电容的净电荷包为 $\Delta Q = I_{\text{CP}} \Delta t = \frac{I_{\text{CP}} T_{\text{ref}}}{2\pi}\Delta\phi$。",
                r"当环路带宽远小于参考频率（$f_c \le f_{\text{ref}}/10$）时，把电荷包摊平到整拍 $T_{\text{ref}}$ 求周期平均电流：$\overline{i_{\text{CP}}} = \frac{\Delta Q}{T_{\text{ref}}} = \frac{I_{\text{CP}}}{2\pi}\Delta\phi \implies K_{\text{PD}} = \frac{I_{\text{CP}}}{2\pi}\ (\text{A/rad})$！",
            ],
            r"量纲自检：电流（$\text{A}$）除以一圈弧度（$2\pi\text{ rad}$），乘输入相位差（$\text{rad}$）恰好还原平均注入电流（$\text{A}$）。",
        ),
    },
    "pll.loop-dynamics-stability": {
        "figs": [],
        "obstacle": (
            r"电荷泵接一只纯滤波电容 $C_1$ 看起来最干净不过了，为什么一闭环上电百分之百变成失控振荡器（相位裕度 = 0°）？",
            r"因为环路里藏着**两只串联的理想积分器**！第一只是电荷泵电流灌纯电容 $V_{\text{ctrl}}(s)/I(s) = \frac{1}{s C_1}$（滞后 $-90^\circ$）；第二只很多人会漏看——**VCO 控制的是频率，而鉴相器查的是相位（频率对时间的积分）**，所以 VCO 自己天生又是 $\Phi(s)/V_{\text{ctrl}}(s) = \frac{K_{\text{VCO}}}{s}$（再滞后 $-90^\circ$）！两只 $1/s$ 相乘变成 $1/s^2$，开环相位从直流到无穷远死死钉在 $-180^\circ$，半度裕量都没有！",
        ),
        "derivation": (
            "串联一只电阻 R1（而不是并联！）如何凭空救回 >60° 相位裕度？",
            [
                r"若在电容旁**并联**电阻，直流阻抗变有限，维持锁定电压会漏电，逼出静态相位差和巨型参考杂散，绝对不行。",
                r"改为将 $R_1$ 与 $C_1$ **串联**：阻抗变为 $Z_F(s) = R_1 + \frac{1}{s C_1} = \frac{1 + s R_1 C_1}{s C_1}$，直流处 $s\to 0$ 依然保持无穷大积分阻抗（零静态相差）！",
                r"越过左半平面零点 $\omega_z = \frac{1}{R_1 C_1}$ 后，分子 $(1 + j\omega/\omega_z)$ 注入最高 $+90^\circ$ 正超前相移，把环路总相位从死亡线 $-180^\circ$ 硬生生拉回 $-90^\circ$ 安全区！",
            ],
            r"极限自检：高频 $\omega \gg \omega_z$ 时电容 $C_1$ 近似短路，滤波器退化为纯电阻 $R_1$，环路交越角频率简化为极好记的 $\omega_c \approx \frac{I_{\text{CP}} K_{\text{VCO}} R_1}{2\pi N}$！",
        ),
    },
    "pll.cp-pll-architecture": {
        "figs": [("book/figs/fig17-cp-nonideal.svg", "图：电荷泵电流失配在锁定态产生控制电压周期纹波并调制出 ±f_ref 参考杂散。")],
        "obstacle": (
            r"加了串联电阻 $R_1$ 稳住了环路后，为什么又必须在整个 $R_1\text{-}C_1$ 支路外面再并联一只小十倍的第三电容 $C_2$？",
            r"因为每周期电荷泵开关开启瞬间，脉冲电流 $I_{\text{CP}}$ 直接砸在裸电阻 $R_1$ 上，会在控制电压 $V_{\text{ctrl}}$ 上炸出幅度高达 $\Delta V = I_{\text{CP}} R_1$ 的矩形台阶跳变纹波，直接把 VCO 调频出极强的参考杂散！并联小电容 $C_2 \approx C_1/10$ 就像门口的瞬态减震海绵，把尖锐电流跳变先吸成平滑缓坡。",
        ),
        "derivation": (
            "二型三阶环路把交越频率放在哪儿能拿到全局最大相位裕度？",
            [
                r"计入 $C_2$ 后开环相位函数为 $\angle H(j\omega) = -180^\circ + \arctan(\omega/\omega_z) - \arctan(\omega/\omega_{p3})$，其中 $\omega_{p3} = (1 + C_1/C_2)\omega_z = (1+b)\omega_z$。",
                r"对角频率 $\omega$ 求导令 $\frac{\mathrm{d}\,\text{PM}(\omega)}{\mathrm{d}\omega} = 0$，立即解得相位峰顶严格落在零点与三阶极点的**几何中心**：$\omega_c = \sqrt{\omega_z \omega_{p3}}$！",
                r"代回三角恒等式化简得峰值相位裕度公式：$\sin(\text{PM}_{\max}) = \frac{b}{b + 2}$（其中电容比 $b = C_1/C_2$）。",
            ],
            r"设计速算自检：当取 $b = C_1/C_2 = 8$ 时，$\sin(\text{PM}_{\max}) = 8/10 = 0.8 \implies \text{PM}_{\max} = 53.1^\circ$；若想拿满 $60^\circ$ 相位裕度，至少需取 $b \ge 13$！",
        ),
    },
    "pll.phase-noise-and-jitter": {
        "figs": [],
        "obstacle": (
            r"频谱仪上看到的载波“相位噪声裙边（dBc/Hz）”和示波器上看到的边沿“时间抖动（fs）”，到底是什么关系？",
            r"它们是**同一枚硬币的频域面和时域面**！时域过零点前后随机摇晃得越厉害，拆到傅里叶频域里散落在载波两侧各个频偏 $\Delta f$ 处的杂散边带能量就越肥厚；把频域单边带相噪曲线在关注频段内的面积积分起来开根号，再除以载波角频率 $2\pi f_0$，算出来的就是时域均方根抖动 $\sigma_t$！",
        ),
        "derivation": (
            "单音正弦小相位扰动为什么在载波左右各长出一根低 6 dB（1/2 幅度）的边带？",
            [
                r"设载波相位混入微小正弦抖动 $\phi(t) = \phi_p \sin(\omega_m t)$（$\phi_p \ll 1\text{ rad}$）：$v(t) = V_0 \cos[\omega_0 t + \phi_p \sin(\omega_m t)]$。",
                r"用余弦和角公式展开并代入小角度近似 $\cos\phi_p \approx 1, \sin\phi_p \approx \phi_p$：$v(t) \approx V_0\cos\omega_0 t - V_0 \phi_p \sin\omega_0 t \sin\omega_m t$。",
                r"积化和差拆开第二项：$v(t) \approx V_0\cos\omega_0 t + \frac{V_0 \phi_p}{2}\cos(\omega_0+\omega_m)t - \frac{V_0 \phi_p}{2}\cos(\omega_0-\omega_m)t$——单侧边带与载波功率比恰为 $(\phi_p/2)^2 = \frac{\phi_{\text{rms}}^2}{2}$！",
            ],
            r"系数 2 自检：单侧边带功率是总相位均方值 $\phi_{\text{rms}}^2$ 的一半（$1/2$），所以反过来从单边带相噪 $\mathcal{L}(\Delta f)$ 积分求总相位方差时，积分号前面**必须乘回系数 2**！",
        ),
    },
    "pll.vco-phase-noise": {
        "figs": [],
        "obstacle": (
            r"同样一粒热噪声电荷注入 LC 振荡器，为什么在正弦波波峰注入几乎不产生相位抖动，在过零点注入却会把相位狠狠撞歪？",
            r"想象荡秋千（Hajimiri 冲激灵敏度 ISF 直觉）：秋千荡到最高点（速度为 0，对应正弦电压波峰）时你轻轻推一下高度，只会让摆幅微变一点，到达最低点的时间几乎不变；但秋千正高速冲过最低点（对应电压**过零点**）时你顺向推一把，过零时刻立刻提前或推迟，这个时间偏移会永久保留在后续每一圈相位里！",
        ),
        "derivation": (
            "交叉耦合对管是怎么变出“负电导 -gm/2”抵消电感发热损耗起振的？",
            [
                r"在交叉耦合 NMOS 对管 $M_1, M_2$ 差分漏极端加小测试电压 $v_d = v_X - v_Y$（对称半边令 $v_X = +v_d/2, v_Y = -v_d/2$，虚地源极 $v_s = 0$）。",
                r"因栅漏交叉互连，左管 $M_1$ 的栅极接在右端负电位上：$v_{gs1} = v_Y = -v_d/2$！",
                r"于是流入左端节点的电流为负值 $i_X = g_m v_{gs1} = -\frac{g_m}{2}v_d \implies Y_{\text{in}} = \frac{i_X}{v_d} = -\frac{g_m}{2}$（电压升高反而往外泵电流！）。只要 $\frac{g_m}{2} \ge (2.5\sim 3)\frac{1}{R_p}$ 即可全角可靠起振！",
            ],
            r"品质因数杠杆自检：Leeson 公式中 $1/f^2$ 区相噪正比于 $\frac{1}{Q^2 P_{\text{sig}}}$——把片上电感 $Q$ 值提高一倍（省一分钱电都不多花），相位噪声直接改善 $6\text{ dB}$！",
        ),
    },
    "pll.loop-bandwidth-tradeoff": {
        "figs": [("book/figs/fig18-loop-bw-opt.svg", "图：带内参考/电荷泵噪底与带外自由 VCO 相噪裙边的交点决定全局最低抖动带宽 f_opt。")],
        "obstacle": (
            r"有人说“PLL 环路带宽越窄滤噪越干净”，也有人说“环路带宽越宽压制 VCO 越强”，到底谁说得对？",
            r"各说对了一半，取决于谁是更脏的那头！PLL 对**参考晶振和电荷泵噪声是低通放行**（带宽越宽放进来的越多），而对 **VCO 自身噪声是高通压制**（带宽越宽把 VCO 脏低频摁得越狠）。只有把带宽恰好定在两条噪声曲线**相等交叉的那一点 $f_{\text{opt}}$**，积分出来的总抖动面积才是全局最小值！",
        ),
        "derivation": (
            "为什么同一个闭环里，参考噪声走低通 H/(1+H)，VCO 噪声却走高通 1/(1+H)？",
            [
                r"画闭合相位框图：输入端进 $\Phi_{\text{ref}}$，经前向开环增益 $G(s)$ 后，在出口叠加 VCO 自身相位噪声 $\Phi_{\text{vco}}$ 得总输出 $\Phi_{\text{out}} = G(s)\left[\Phi_{\text{ref}} - \frac{1}{N}\Phi_{\text{out}}\right] + \Phi_{\text{vco}}$。",
                r"移项合并 $\Phi_{\text{out}}\left[1 + \frac{G(s)}{N}\right]$，记开环环路增益 $T(s) = \frac{G(s)}{N}$，两边同除 $(1 + T(s))$：",
                r"$$\Phi_{\text{out}}(s) = N\cdot\underbrace{\frac{T(s)}{1 + T(s)}}_{\text{低通 (带内=1)}} \Phi_{\text{ref}}(s) + \underbrace{\frac{1}{1 + T(s)}}_{\text{高通 (带内}\to 0\text{)}} \Phi_{\text{vco}}(s)$$",
            ],
            r"互补恒等式自检：归一化低通 $\frac{T}{1+T}$ 与高通 $\frac{1}{1+T}$ 相加恒等于 $1$！在 $|T(j2\pi f_{\text{opt}})| = 1$ 交越处，一边退潮一边接棒。",
        ),
    },
    "pll.reference-spurs": {
        "figs": [("book/figs/fig17-cp-nonideal.svg", "图：电荷泵失配与泄漏导致的控制电压周期性纹波及 ±f_ref 离散参考杂散边带。")],
        "obstacle": (
            r"相位噪声和参考杂散都在载波旁边，为什么工程师把它们分开叫、而且用完全不同的单位（dBc/Hz vs dBc）？",
            r"**相位噪声是随机连续谱**（像风声，必须按每 $1\text{ Hz}$ 带宽切密度算 $\text{dBc/Hz}$）；而**参考杂散是严格每隔 $T_{\text{ref}}$ 重复一次的确定性周期纹波**调制出来的单根离散尖针（像哨音，能量集中在一根谱线上，无论频谱仪分辨率带宽怎么改高度都不变，所以直接报相对载波落差 $\text{dBc}$）！",
        ),
        "derivation": (
            "控制线上的微小周期波纹 V_m 是怎么变成 ±f_ref 杂散公式的？",
            [
                r"设控制电压叠加了幅度为 $V_m$、角频率为 $\omega_{\text{ref}}$ 的微弱余弦纹波：$V_{\text{ctrl}}(t) = V_0 + V_m \cos(\omega_{\text{ref}} t)$。",
                r"VCO 对控制电压做频率积分得瞬时相位摆动：$\Delta\phi(t) = \int K_{\text{VCO}} V_m \cos(\omega_{\text{ref}} t)\,\mathrm{d}t = \frac{K_{\text{VCO}} V_m}{\omega_{\text{ref}}}\sin(\omega_{\text{ref}} t)$（峰值调频指数 $\beta_m = \frac{K_{\text{VCO}}V_m}{\omega_{\text{ref}}}$）。",
                r"窄带调频（$\beta_m \ll 1$）在载波两侧 $\pm f_{\text{ref}}$ 各生出一根幅度为 $\beta_m / 2$ 的边带，相对载波功率即为 $\text{Spur} = 20\log_{10}\!\left(\frac{K_{\text{VCO}} V_m}{2\omega_{\text{ref}}}\right)\text{ dBc}$！",
            ],
            r"降杂散四杠杆自检：减小模拟增益 $K_{\text{VCO}}$、提高参考频率 $\omega_{\text{ref}}$、校准电荷泵匹配电流、增大三阶纹波滤波极点衰减压小 $V_m$。",
        ),
    },
    "pll.fractional-n-sigma-delta": {
        "figs": [],
        "obstacle": (
            r"数字分频器就是一个数脉冲个数的整数计数器，怎么可能数出“60.05 个周期”这种带小数点的分频比？",
            r"单看任何一拍它确实只能数整数（60 或 61）；但只要在连续 20 个参考周期里让它数 **19 次 60、穿插数 1 次 61**，20 拍一共吞掉 $19\times 60 + 1\times 61 = 1201$ 个 VCO 周期，平均每拍分频比就分毫不差等于 $1201 / 20 = \mathbf{60.05}$！再用 $\Sigma\Delta$ 调制器打乱固定循环周期并把切换相位误差推向高频，环路低通滤波器一抹平就得到了任意精细的小数频率！",
        ),
        "derivation": (
            "为什么 L 阶 ΣΔ 分数调制器必须配至少 (L+1) 阶锁相环才能压住带外噪声？",
            [
                r"$L$ 阶 $\Sigma\Delta$ 调制器对**瞬时分频比（频率域）**施加 $(1 - z^{-1})^L$ 高通整形。",
                r"注意物理转换：分频比跳变到相位误差天然经过一次**频率→相位的离散积分** $(1 - z^{-1})^{-1}$，吃掉了一阶微分，因此折算到相位域的开环量化相噪斜率变为 $(1-z^{-1})^{L-1}$ 的平方，即每十倍频程按 **$+20(L-1)\text{ dB/dec}$** 往上猛蹿（如三阶 MASH $L=3$ 按 $+40\text{ dB/dec}$ 蹿升）！",
                r"若锁相环闭环高频滚降只有 $-40\text{ dB/dec}$（二型三阶环），一正一负抵消成水平高噪平台！故必须多加至少一级极点做成 $(L+1)$ 阶环（$-60\text{ dB/dec}$）才能把高频量化尾巴彻底摁下去！",
            ],
            r"实战陷阱自检：电荷泵上下电流失配产生的零点折线非线性会把推到高频的 $\Sigma\Delta$ 量化噪声重新整流折叠回低频带内，常配微安级静态偏置电流（Bleed Current）避开零点拐角。",
        ),
    },
    "pll.adpll-architecture": {
        "figs": [],
        "obstacle": (
            r"传统模拟电荷泵 PLL 用得好好的，为什么到了 28 nm / 7 nm / 3 nm 工艺非要大费周章改成ADPLL？",
            r"被纳米工艺两头夹击逼出来的：① 模拟电源降到 $0.8\text{ V}$ 以下，电荷泵上下叠管只剩零点几伏空间，线性度与匹配急剧恶化；② 模拟环路滤波器那颗几百皮法的巨型积分电容既不随摩尔定律缩小（占掉半块模块面积），换薄栅氧电容又狂漏电！改成 TDC + 数字滤波器寄存器 + 开关电容 DCO 后，滤波器缩成指甲尖大的一团逻辑门、零漏电，还能一行配置实时变速锁定！",
        ),
        "derivation": (
            "模拟 CP-PLL 四大件与全数字 ADPLL 四大件的一一物理映射",
            [
                r"模拟鉴相+电荷泵（把边沿时间差转成电荷包 $\frac{I_{\text{CP}}}{2\pi}\Delta\phi$） $\longleftrightarrow$ **TDC TDC**（用皮秒延迟尺直接把边沿时间差量成数字码）。",
                r"模拟串联 RC 无源滤波器（比例电阻 $R_1$ + 积分电容 $\frac{1}{sC_1}$） $\longleftrightarrow$ **DLF DLF**（纯定点乘加器 $\alpha + \frac{\rho}{1 - z^{-1}}$，永不漏电！）。",
                r"模拟变容管 VCO（靠连续电压 $V_{\text{ctrl}}$ 调电容） $\longleftrightarrow$ **DCO DCO**（靠数字码字开关飞法/阿法级微小电容阵列，配高速 $\Sigma\Delta$ 抖动细化分辨率）。",
            ],
            r"新瓶颈自检：数字化消灭了电容面积和漏电，却新引入了 **TDC 时间量化噪底** 与 **DCO 频率台阶量化噪底** 两道数字栅栏。",
        ),
    },
    "pll.tdc-fundamentals": {
        "figs": [("book/figs/fig19-tdc-vernier.svg", "图：单门延迟受限的Flash 反相器链 TDC 与借两链延迟差突破门极限的Vernier TDC。")],
        "obstacle": (
            r"一颗最快反相器的固有门延迟也有 15 ps，TDC 怎么可能量得出比单颗门还小十倍的 1.5 ps 时间差？",
            r"想想中学物理实验室的**游标卡尺**！主尺每格 $1\text{ mm}$、副尺每格 $0.9\text{ mm}$，靠两把尺子每走一格追近 $0.1\text{ mm}$ 就能读出 $0.1\text{ mm}$。电路里的 **Vernier TDC** 让先到的信号走慢链（每级 $15.0\text{ ps}$），后到的信号走快链（每级 $13.5\text{ ps}$）去追赶——每过一级追近 $1.5\text{ ps}$，看到第几级触发器刚好反超，就精确读出了 $1.5\text{ ps}$ 级时间差！",
        ),
        "derivation": (
            "严防 3 dB 错算陷阱：TDC 分辨率 Δt 是怎么折算成带内相噪分母 12·f_ref 的？",
            [
                r"时间均匀量化在 $[-\Delta t/2, +\Delta t/2]$ 内产生时间方差 $\sigma_t^2 = \frac{\Delta t^2}{12}$。",
                r"乘以输出载波角频率平方 $\omega_0^2 = (2\pi f_0)^2$，折算为输出相位误差方差：$\sigma_\phi^2 = \frac{(2\pi f_0)^2 \Delta t^2}{12}\ (\text{rad}^2)$。",
                r"每参考周期采样一次，总方差均匀铺在双边奈奎斯特带宽 $[-f_{\text{ref}}/2, +f_{\text{ref}}/2]$（总宽 $f_{\text{ref}}$）上，按 IEEE 定义 $\mathcal{L}(f) \equiv S_{\phi,\text{2s}}(f) = \frac{\sigma_\phi^2}{f_{\text{ref}}}$，立得 $\mathcal{L}_{\text{TDC}} = 10\log_{10}\!\left[\frac{(2\pi f_0)^2 \Delta t^2}{12 f_{\text{ref}}}\right]$！",
            ],
            r"系数量级自检：分母严格是 **$12 f_{\text{ref}}$**（绝不是误除两次 2 的 $24 f_{\text{ref}}$！）；$\Delta t$ 每压小一半，带内 TDC 噪底改善 $6.02\text{ dB}$。",
        ),
    },
    "pll.dco-design": {
        "figs": [],
        "obstacle": (
            r"光刻机能造出的最小匹配电容开关也有几十阿法（aF），一格跳十几个 kHz，怎么可能合成出误差小于 10 Hz 的精细载波？",
            r"跟小数分频一模一样的“高速时间平均”智慧！拿一颗由 DCO 自己四分频得来的 $600\text{ MHz}$ 超快时钟去驱动一阶/二阶数字 $\Sigma\Delta$ 调制器，以每秒 6 亿次的速度在相邻两格最小电容之间飞速抖动切换（Dithering），时间平均电容就能平滑停在任意小数位置，而高速切换的量化噪声被推到几百 MHz 外由谐振腔自然滤净！",
        ),
        "derivation": (
            "开关一小格最小电容 ΔC_min 到底会让 LC-DCO 跳多少赫兹？",
            [
                r"从谐振频率公式出发：$f_0 = \frac{1}{2\pi\sqrt{L C_{\text{tot}}}} = \frac{1}{2\pi L^{1/2}} C_{\text{tot}}^{-1/2}$。",
                r"对总电容 $C_{\text{tot}}$ 求一阶微分（幂函数 $(x^{-1/2})' = -\frac{1}{2}x^{-3/2}$）：$\frac{\partial f_0}{\partial C_{\text{tot}}} = -\frac{1}{2}\frac{f_0}{C_{\text{tot}}}$。",
                r"取绝对值得最小物理频率步进：$\Delta f_{\text{res}} \approx \frac{f_0}{2 C_{\text{tot}}}\Delta C_{\min}$（注意分母有个来自平方根求导的因子 **2**：电容微增 $0.01\%$，频率微降 $0.005\%$！）。",
            ],
            r"高频挑战自检：频率越高总电容 $C_{\text{tot}}$ 越小，$\Delta f_{\text{res}} \propto f_0^3 L \Delta C_{\min}$ 随频率立方飙升，毫米波 DCO 往往需采用串联分压电容桥把等效 $\Delta C$ 再缩小十倍。",
        ),
    },
    "pll.digital-loop-filter": {
        "figs": [],
        "obstacle": (
            r"数字滤波器全是加减乘移位、又不会漏电，为什么我把积分累加器的小数截断位省掉了 4 位，频谱上就冒出了两根巨大的杂散刺？",
            r"这就是数字控制系统特有的**定点截断极限环（Limit-Cycle Oscillation）**！如果数字积分器输出砍掉了过粗的小数尾巴，当相位误差快接近零时，控制字卡在两个粗码之间找不到精准平衡点，只能“左跳两拍、右跳两拍”永无休止地来回周期摆动，直接把 DCO 调频出刺耳的离散杂散！",
        ),
        "derivation": (
            "两行定点寄存器代码 α + ρ/(1 - z⁻¹) 是如何等价替代大电阻 R1 和大电容 C1 的？",
            [
                r"模拟二型滤波器电压由两部分相加：$V_{\text{ctrl}} = I_{\text{CP}} R_1 + \frac{1}{C_1}\int I_{\text{CP}}\,\mathrm{d}t$（瞬时比例项 + 历史累积积分项）。",
                r"搬进每拍 $T_{\text{ref}}$ 更新一次的数字域：瞬时误差乘系数 $\alpha$ 就是比例支路（管阻尼与交越带宽 $\omega_c$）；",
                r"每拍把误差乘 $\rho$ 累加进寄存器 $acc[n] = acc[n-1] + \rho \cdot e[n]$，取 $z$ 变换即为 $\frac{\rho}{1 - z^{-1}}$（直流 $z=1$ 处增益无穷大，彻底消灭静态相位差），动态改写寄存器即可实现“宽带快锁 $\to$ 窄带低噪”无损 Gear-Shifting！",
            ],
            r"稳定性自检：积分增益与比例增益比值 $\rho/\alpha$ 等效于模拟零点角频率 $\omega_z T_{\text{ref}}$，若设得过大越过交越带宽，数字环路同样会相位裕度耗尽起振！",
        ),
    },
    "pll.background-calibration": {
        "figs": [],
        "obstacle": (
            r"既然 64 个开关电容子频带在室温测试时刚好首尾无缝接力覆盖 4~6 GHz，为什么手机打游戏发热升温后锁相环突然失锁死机了？",
            r"因为选带校准（AFC）只在开机或切信道那一瞬间跑了一次，随后就把粗调电容开关焊死不动了！芯片升温 $70^\circ\text{C}$ 后，整簇 64 条频带曲线一起往低频漂移几十兆赫兹；如果当初相邻子频带没留足 **$30\%\sim 50\%$ 重叠安全垫**，细调小变容管追到 $V_{\text{DD}}$ 顶头也够不着目标频率，当场撞轨失锁！",
        ),
        "derivation": (
            "为什么切成多段子频带把局域 K_VCO 压小 10 倍，控制线热噪引起的相噪能暴降 20 dB？",
            [
                r"环路滤波器电阻或电源在控制线上留下噪声电压谱密度 $S_{v,\text{ctrl}}(\Delta f)$（单位 $\text{V}^2/\text{Hz}$）。",
                r"经 VCO 调频并按相位积分（除以 $\Delta\omega = 2\pi\Delta f$），折算为单边带相位噪声：$\mathcal{L}_{\text{ctrl}}(\Delta f) = \frac{1}{2}\left(\frac{K_{\text{VCO}}}{2\pi\Delta f}\right)^2 S_{v,\text{ctrl}}(\Delta f)$。",
                r"$K_{\text{VCO}}$ 在平方括号分子里！靠多比特开关电容粗调担走 $95\%$ 调谐跨度、把连续细调 $K_{\text{VCO}}$ 压小 $10$ 倍，控制线热噪转化成的相噪直接下降 $10^2 = 100$ 倍（$-20\text{ dB}$）！",
            ],
            r"全频段带宽自检：固定变容管下 $K_{\text{VCO}} \propto \omega_0^3$ 高低频段相差数倍，常同步按频段反向缩放电荷泵电流 $I_{\text{CP}}$ 保持 $I_{\text{CP}}K_{\text{VCO}}/N$ 恒定。",
        ),
    },
    "pll.injection-locking": {
        "figs": [],
        "obstacle": (
            r"注入锁定连鉴相器、电荷泵和环路滤波器全都不要了，直接往振荡器里打一束脉冲就能锁住相位，那传统 PLL 岂不是白学了？",
            r"天下没有白掉的馅饼！Adler 方程规定注入锁定的最大拉锁窗口只有 $f_L = \frac{f_0}{2Q}\frac{I_{\text{inj}}}{I_{\text{osc}}}$——对于高 $Q$ 弱注入振荡器，锁定窗口往往只有区区几十兆赫兹！一旦工艺或温度漂移让自由振荡频率偏出这扇窄窗，注入锁定当场脱锁炸出满屏拍频杂散，所以实战中它总得配一条辅助慢速 PLL/FLL 替它先把中心频率牵进窗内！",
        ),
        "derivation": (
            "从 Adler 方程三步读懂锁定范围与稳态静态相位差 θ_ss",
            [
                r"写出弱注入相位动态方程：$\frac{\mathrm{d}\theta}{\mathrm{d}t} = (\omega_0 - \omega_{\text{inj}}) - \frac{\omega_0}{2Q}\frac{I_{\text{inj}}}{I_{\text{osc}}}\sin\theta$。",
                r"锁相稳态意味着瞬时相对频差归零（$\mathrm{d}\theta/\mathrm{d}t = 0$），移项得 $\sin\theta_{\text{ss}} = \frac{\omega_0 - \omega_{\text{inj}}}{\omega_L}$，其中单边锁定极限 $\omega_L \equiv \frac{\omega_0}{2Q}\frac{I_{\text{inj}}}{I_{\text{osc}}}$。",
                r"由于实数正弦函数必须满足 $|\sin\theta_{\text{ss}}| \le 1$，一旦初始失谐 $|\omega_0 - \omega_{\text{inj}}| > \omega_L$ 方程无实数稳态解，立即失锁滑周！",
            ],
            r"边界角度自检：中心对准（$\omega_{\text{inj}}=\omega_0$）时 $\theta_{\text{ss}}=0^\circ$；逼近脱锁悬崖边缘（$|\Delta\omega|\to \omega_L$）时稳态相位差被拉扯至极限 $\pm 90^\circ$！",
        ),
    },
    "pll.modeling-verification": {
        "figs": [("book/figs/fig20-pll-verify-hierarchy.svg", "图：锁相环三级建模与验证金字塔——频域线性相位模型、事件驱动行为模型与晶体管级 PSS/Pnoise。")],
        "obstacle": (
            r"现在的服务器算力这么强，为什么不直接把整颗小数分频 PLL 的晶体管网表丢进 SPICE 跑 1 毫秒瞬态仿真做 FFT 看相噪？",
            r"算一笔时间跨度账就死心了：$5\text{ GHz}$ 振荡周期是 $200\text{ ps}$（仿真步长至少得切到 $2\text{ ps}$），要想看清 $1\text{ kHz}$ 频偏的近端相噪和 $\Sigma\Delta$ 分数杂散，至少得连续跑 $1\text{ ms} / 2\text{ ps} = \mathbf{5\times 10^8\text{（五亿步！）}}$ 非线性矩阵求解，单次仿真就要跑几个月，而且 SPICE 默认瞬态还不带器件热噪声！必须分层：PSS+Pnoise 提模块噪声 $\to$ 相位域算预算 $\to$ 事件驱动行为模型验百万周期杂散与 AFC 状态机！",
        ),
        "derivation": (
            "实验室频谱仪测出载波旁有一根杂散，怎么一招辨别是芯片真杂散还是仪器被顶爆造出的假杂散？",
            [
                r"频谱仪前端自带混频器，若输入时钟功率过大，仪表内部三阶非线性会自己生出假 IM3 边带。",
                r"在频谱仪输入口拧上一只 **$10\text{ dB}$ 无源固定衰减器**：若杂散是芯片自己发出来的真杂散，它与载波同比例衰减 $10\text{ dB}$，**相对高度（dBc）纹丝不动**！",
                r"若拧上 $10\text{ dB}$ 衰减器后，杂散绝对功率骤降 $30\text{ dB}$（**相对载波高度暴跌 $20\text{ dB}$**，严格服从 $3:1$ 三阶斜率），恭喜你——芯片很干净，纯粹是仪器前端过载假象！",
            ],
            r"仿真工具自检：自由振荡器无固定直流工作点，严禁直接跑常规小信号 `.ac/.noise`，必须用周期稳态 `.pss` 搭配周期时变噪声 `.pnoise`！",
        ),
    },
    "pll.frontier-clocking": {
        "figs": [],
        "obstacle": (
            r"传统整数/小数 PLL 的带内相噪总逃不掉被乘上 $N^2$（$+20\lg N\text{ dB}$），亚采样锁相环（SSPLL）凭什么能把这个讨厌的 $N^2$ 给免掉？",
            r"回想传统 CP-PLL 为什么电荷泵噪声会被乘 $N^2$：因为你先把高频 VCO **除以了 $N$** 降到低速，鉴相斜率变钝了 $N$ 倍，环路为了补偿不得不把鉴相端误差再乘回 $N$ 倍！**SSPLL 直接把反馈分频器从鉴相主路上扔掉了**——拿陡峭的参考时钟边沿直接去采样 GHz VCO 正弦波最陡的过零斜坡，鉴相增益天然拉满，电荷泵噪声从此不再背负 $N^2$ 惩罚！",
        ),
        "derivation": (
            "解读顶会论文必背的抖动-功耗综合优值 FoM_jitter",
            [
                r"单拼低抖动可以无脑砸十倍功耗把电容电感全并联；单拼低功耗可以把抖动放任到几皮秒。公平对比必须看两者乘积！",
                r"热噪声物理定律决定：电路功耗 $P$ 每扩大 $K$ 倍（并联 $K$ 份谐振腔），相位方差 $\sigma_t^2$ 恰好同比例缩小 $1/K$ 倍，乘积 $\sigma_t^2 \cdot P$ 是衡量架构纯粹先进性的不变量！",
                r"取对数即得国际通用标尺：$\text{FoM}_{\text{jitter}} = 10\log_{10}\!\left[\left(\frac{\sigma_t}{1\text{ s}}\right)^2 \cdot \frac{P}{1\text{ mW}}\right]\ (\text{dB，越负越强})$。",
            ],
            r"量级锚定自检：$\sigma_t = 100\text{ fs}$、功耗 $P = 10\text{ mW}$ 对应 $10\log_{10}(10^{-28}\times 10) = \mathbf{-270\text{ dB}}$（当前国际顶尖硅测水平在 $-250\sim -260\text{ dB}$ 区间）。",
        ),
    },

    # ===================== DOMAIN 3: ADC (18) =====================
    "adc.landscape": {
        "figs": [("book/figs/fig_v3_10-walden-schreier-fom.svg", "图：四大主力 ADC 架构的速度-精度领地分布与 Walden / Schreier 双优值标尺分水岭。")],
        "obstacle": (
            r"为什么世上没有一种“既能采样 50 GS/s、又能做到 24-bit 精度、还只耗 1 微瓦电量”的万能终极 ADC？",
            r"被两堵基础物理学铁墙死死封住：往高频右上角冲撞上的是**孔径抖动墙**（哪怕只有 $50\text{ fs}$ 时钟微颤，在 $10\text{ GHz}$ 输入下也切不出 10-bit 以上电压精度）；往高精度左上角冲撞上的是**室温 $kT/C$ 热力学噪声墙**（每多要 1-bit 精度，采样电容与驱动能耗在物理定律上必须暴增 4 倍）！不同架构只是在三角形边界内的不同甜点区各显神通。",
        ),
        "derivation": (
            "为什么低位数看 Walden FoM（乘 2^ENOB），高位数必须换 Schreier FoM（乘 4^ENOB）？",
            [
                r"在 $\le 10\text{ bit}$ 中低精度区，工艺最小单元电容的热噪声 $\sqrt{kT/C}$ 远小于量化台阶，功耗受数字开关与比较次数支配，每多 1 bit 约翻 2 倍 $\implies$ 用 $\text{FoM}_W = \frac{P}{f_s \cdot 2^{\text{ENOB}}}\ (\text{fJ/step})$。",
                r"一旦进入 $\ge 12\text{ bit}$ 高精度区，为压低 $\sqrt{kT/C}$ 热噪声一半（$+6.02\text{ dB}$ SNDR），电容 $C$ 必须 $\times 4$，充放电功率 $P$ 必然跟着 $\times 4$（$+6.02\text{ dB}$）！",
                r"Schreier 优值 $\text{FoM}_S = \text{SNDR}_{\text{dB}} + 10\log_{10}(f_{\text{BW}}/P)$ 中，$+6\text{ dB}$ 精度刚好抵消 $4\times$ 功耗（$-6\text{ dB}$），才能公平衡量高精度架构离热力学极限的距离！",
            ],
            r"记住符号方向：Walden $\text{FoM}_W$ 是每步耗多少飞焦耳（**越小越好**）；Schreier $\text{FoM}_S$ 是能效分贝数（**越大越好**，顶尖约 $180+\text{ dB}$）。",
        ),
    },
    "adc.what-is-an-adc": {
        "figs": [("site/figs/adc_staircase_quant.svg", "图：时间采样 + 幅度阶梯量化两步翻译机制及 ±0.5 LSB 四舍五入锯齿量化误差。")],
        "obstacle": (
            r"“采样（Sampling）”和“量化（Quantization）”常常被连在一起说，它俩到底谁丢信息、谁不丢信息？",
            r"这是最关键的概念分界线！只要信号带宽严格小于 $f_s/2$，理想无噪**采样本身是 100% 可逆、一丁点信息都不丢的**（能用 $\text{sinc}$ 插值分毫不差还原整条连续模拟曲线）；真正造成不可逆信息损失的是第二步**量化**——把无限精细的连续电压四舍五入进 $2^N$ 格台阶，落进同一格里的微伏差异从此永远抹平，变成了 $\pm 0.5\,\text{LSB}$ 的量化噪声！",
        ),
        "derivation": (
            "快速心算任意 N 位 ADC 的最小分辨率台阶 1 LSB = V_FS / 2^N",
            [
                r"确定输入满量程峰峰值跨度 $V_{\text{FS}}$（例如差分 $\pm 1.0\text{ V}$ 满量程总跨度为 $V_{\text{FS}} = 2.0\text{ V}$）。",
                r"$N$ 位二进制码共有 $2^N$ 个不同的数字台阶（如 $10\text{ bit} \to 1024$ 格，$12\text{ bit} \to 4096$ 格，$16\text{ bit} \to 65536$ 格）。",
                r"相除即得单格电压刻度 $\Delta = 1\,\text{LSB} = \frac{V_{\text{FS}}}{2^N}$；采用居中四舍五入量化时，任意输入离最近刻度的最大绝对偏差不超过半格 $|\epsilon_{\max}| \le \frac{\Delta}{2}$。",
            ],
            r"量级速记锚点：$1\text{ V}$ 满量程下，$10\text{ bit} \approx 1\text{ mV/LSB}$，$12\text{ bit} \approx 244\ \mu\text{V/LSB}$，$16\text{ bit} \approx 15\ \mu\text{V/LSB}$，$20\text{ bit} \approx 1\ \mu\text{V/LSB}$！",
        ),
    },
    "adc.sampling-quantization": {
        "figs": [("book/figs/fig_v3_1-nyquist-aliasing.svg", "图：频谱周期复制与欠采样混叠折叠机制，以及均匀分布量化误差方差 Δ²/12 积分推导。")],
        "obstacle": (
            r"高频干扰混叠进基带之后，我用后端算力超强的 256 阶数字低通滤波器能把它滤出去吗？",
            r"**绝对滤不出去！** 一旦在模拟采样开关按快门的那一瞬间发生了混叠（例如 $50\text{ MS/s}$ 采 $62\text{ MHz}$，每个采样点电压跟 $12\text{ MHz}$ 百分之百重合），进到数字域里的那串数字**就已经是货真价实的 $12\text{ MHz}$ 正弦波**，跟真信号共享同一个频点。防混叠的唯一机会是在采样开关**之前**加连续时间模拟抗混叠滤波器（AAF）！",
        ),
        "derivation": (
            "四步算穿黄金公式 SQNR = 6.02·N + 1.76 dB（从此不再死记硬背 1.76）",
            [
                r"误差 $e$ 均匀分布在 $[-\Delta/2, +\Delta/2]$（概率高度 $1/\Delta$），积分求方差：$\sigma_q^2 = \int_{-\Delta/2}^{+\Delta/2} \frac{e^2}{\Delta}\,\mathrm{d}e = \frac{\Delta^2}{12}$。",
                r"顶满 $V_{\text{FS}} = 2^N\Delta$ 的满幅正弦波振幅为 $A = 2^{N-1}\Delta$，平均功率为 $P_{\text{sig}} = \frac{A^2}{2} = \frac{2^{2N}\Delta^2}{8}$。",
                r"相除消去 $\Delta^2$ 得功率比 $\frac{P_{\text{sig}}}{\sigma_q^2} = \frac{12}{8}\cdot 2^{2N} = 1.5\times 2^{2N}$，取 $10\log_{10}(\cdot)$ 即得 $20N\lg 2 + 10\lg(1.5) = \mathbf{6.02N + 1.76\text{ dB}}$！",
            ],
            r"前提边界自检：$1.76\text{ dB}$ 仅对**满幅正弦波**成立；若输入信号比满幅低 $-6\text{ dBFS}$（半幅），实际 $\text{SQNR}$ 立刻减掉 $6\text{ dB}$！",
        ),
    },
    "adc.snr-enob-metrics": {
        "figs": [("book/figs/fig_v3_2-fft-snr-enob.svg", "图：单音相干 FFT 频谱上基波、谐波失真（THD）、最大杂散（SFDR）与随机噪底（SNR）的界定。")],
        "obstacle": (
            r"SNR、THD、SFDR、SNDR 四个分贝指标摆在一张表里，怎么一眼看出这颗 ADC 到底病在“热噪声抖动”还是病在“电路非线性”？",
            r"只对比 **SNR** 和 **SNDR** 的差值就秒懂！SNR 故意挖掉了谐波只算随机噪底，SNDR 把随机噪底和谐波失真全算进分母：① 如果 `SNR = 72 dB` 而 `SNDR = 56 dB`，说明随机噪底很干净，全是被 **THD 谐波失真**（开关或放大器非线性）毁掉的；② 如果 `SNR = 58 dB` 且 `SNDR = 57.8 dB`，说明线性度极佳，全是被**热噪声或时钟抖动**卡住了脖子！",
        ),
        "derivation": (
            "已知独立测出的 SNR 与 THD（dB），如何精确合成总 SNDR 与有效位数 ENOB？",
            [
                r"分贝不能直接相加减，必须先还原成相对于基波的线性误差功率比：$\frac{P_{\text{noise}}}{P_{\text{sig}}} = 10^{-\text{SNR}/10}$，$\frac{P_{\text{harm}}}{P_{\text{sig}}} = 10^{\text{THD}/10}$（注：THD 常记负数如 $-68\text{ dB}$）。",
                r"独立误差功率相加再取负对数：$\text{SNDR}_{\text{dB}} = -10\log_{10}\!\left(10^{-\text{SNR}/10} + 10^{\text{THD}/10}\right)$。",
                r"代回理想满幅正弦标尺反解“诚实有效位数”：$\text{ENOB} = \frac{\text{SNDR}_{\text{dB}} - 1.76}{6.02}$（每掉 $6.02\text{ dB}$ 整整丢掉 $1\text{ bit}$！）。",
            ],
            r"特殊点自检：若某芯片恰满足随机噪声功率等于谐波总功率（例如 $\text{SNR} = 65\text{ dB}$ 且 $-\text{THD} = 65\text{ dB}$），总误差翻倍使 $\text{SNDR}$ 精确等于 $65 - 3.01 = 62.0\text{ dB}$！",
        ),
    },
    "adc.sample-and-hold": {
        "figs": [("book/figs/fig_v3_3-bootstrapped-sh.svg", "图：栅源恒压自举采样开关线性化 R_on 与Bottom-Plate Sampling（Bottom-Plate Sampling）防非线性电荷注入。")],
        "obstacle": (
            r"把采样开关管做窄一点（导通电阻 $R_{\text{on}}$ 变大 5 倍），电阻热噪声谱密度 $4kTR_{\text{on}}$ 明明涨了 5 倍，为什么采样电容冻住的总热噪声电压 $\sqrt{kT/C_S}$ 居然一毫伏都没变？",
            r"因为开关电阻 $R_{\text{on}}$ 和采样电容 $C_S$ 自己就组成了一只 RC 低通滤波器！电阻变大 $5$ 倍虽然让每赫兹热噪声涨了 $5$ 倍，却**同时把 RC 滤波器的等效噪声通带带宽 $\Delta f_n = \frac{1}{4 R_{\text{on}} C_S}$ 压窄到了 $1/5$**！一乘一除 $R_{\text{on}}$ 完美抵消，总积分噪声永远只听电容大小的话：$\overline{v_n^2} = kT/C_S$！",
        ),
        "derivation": (
            "N 位采样跟踪窗口至少要留几个 RC 时间常数 τ = R_on·C_S 才不算欠建立？",
            [
                r"最坏满量程跳变 $V_{\text{FS}}$ 经一阶 RC 指数充电后，跟踪窗口 $T_{\text{track}}$ 结束瞬间的残余未充饱误差为 $v_{\text{err}} = V_{\text{FS}}\,e^{-T_{\text{track}}/\tau}$。",
                r"要求该残差不超过四分之一最小刻度：$\frac{v_{\text{err}}}{V_{\text{FS}}} = e^{-T_{\text{track}}/\tau} \le \frac{0.25}{2^N} = 2^{-(N+2)}$。",
                r"两边取自然对数立得设计黄金不等式：$\frac{T_{\text{track}}}{R_{\text{on}}C_S} \ge (N + 2)\ln 2 \approx 0.693(N + 2)$！",
            ],
            r"口算核验：$12\text{ bit}$ 采样至少需留 **$9.7\,\tau$**；$16\text{ bit}$ 采样至少需留 **$12.5\,\tau$**，且必须用Bootstrapped Switch维持 $V_{\text{GS}}=V_{\text{DD}}$ 恒定，防止 $\tau(V_{\text{in}})$ 随电压波动产生三次谐波！",
        ),
    },
    "adc.flash-architecture": {
        "figs": [("book/figs/fig_v3_4-flash-strongarm.svg", "图：Flash 温度计码Bubble Error与 StrongARM 动态比较器正反馈再生劈叉过程。")],
        "obstacle": (
            r"Flash ADC 一拍就能出结果、延迟低到极致，为什么市面上几乎买不到单级 12-bit Flash ADC？",
            r"算一下 $2^N - 1$ 指数爆炸账就明白了：$6\text{ bit}$ 只需 $63$ 个比较器，而 **$12\text{ bit}$ 需要整整 $4095$ 个并行比较器**！不仅面积和功耗翻了 64 倍，更绝望的是每个比较器的失调还必须压小 64 倍（按 Pelgrom 定律单颗比较器面积又要放大 $64^2 = 4096$ 倍！），输入端挂上几万皮法栅极电容连信号源都推不动了！",
        ),
        "derivation": (
            "温度计码里混进一颗 Bubble Error（气泡错误）为什么会炸出半量程Sparkle Code？如何根治？",
            [
                r"正常 4-bit 温度计码应是下半截全 `1`、上半截全 `0`，如码 7 为 `00000000 01111111`，全列只有**唯一一处** `0→1` 相邻分界点。",
                r"若高速亚稳态或时钟偏斜使第 8 号比较器误提前翻 `1`、第 7 号慢半拍仍为 `0`（出现气泡 `...10111...`），简单边界检测器会同时激活两条译码字线并按位相或（例如 `0111 | 1000 = 1111`），输出瞬间从 7 蹿到 15！",
                r"插入三输入多数表决门（`maj(a,b,c)` 消孤立气泡）并先转相邻仅变 1 位的**格雷码**再锁存转二进制，可将最坏气泡误差死死限制在 $1\,\text{LSB}$ 以内。",
            ],
            r"架构定位自检：纯 Flash 最佳领地在 $4\sim 6\text{ bit}$ 超高速段，以及充当 Pipeline 与多比特 $\Sigma\Delta$ 内部的快速子量化核。",
        ),
    },
    "adc.comparator-design": {
        "figs": [("site/figs/adc_strongarm_phases.svg", "图：StrongARM 动态锁存比较器叠层结构与再生时间对数曲线 t_reg ∝ ln(V_DD/|ΔV_in|)。")],
        "obstacle": (
            r"为什么不能直接拿一颗高增益开环运放不接反馈当 1 GS/s 比较器用，而非要用带时钟复位的 StrongARM 动态锁存器？",
            r"开环线性运放靠恒流源给负载电容线性充电（$v(t) \propto t$），想在 $200\text{ ps}$ 内把 $10\ \mu\text{V}$ 小信号线性放大摆满 $1\text{ V}$，得常年烧几十毫安直流电！而 StrongARM 锁存器唤醒背靠背交叉耦合反相器后靠**正反馈指数爆炸 $\exp(+t/\tau_{\text{reg}})$**——只花几十飞焦脉冲电荷就在百皮秒内撕裂成轨到轨 `0/1`，且时钟低电平时静态电流严格等于零！",
        ),
        "derivation": (
            "从正反馈时间常数 τ_reg = C_L/g_m 推导比较器亚稳态误码率（BER）指数规律",
            [
                r"正反馈阶段差模输出按 $\Delta V_{\text{out}}(t) = \Delta V_0 \, e^{t/\tau_{\text{reg}}}$ 增长，在有限判决窗 $T_{\text{latch}}$ 结束时须达到有效逻辑摆幅 $V_{\text{DD}}$。",
                r"反解临界死区输入压差：$|\Delta V_0| < \Delta V_{\text{crit}} = V_{\text{DD}}\,e^{-T_{\text{latch}}/\tau_{\text{reg}}}$ 的采样点将来不及分出胜负（亚稳态）。",
                r"对满量程均匀输入分布，误码概率正比于死区占满量程比例：$\text{BER} \propto \exp\!\left(-\frac{T_{\text{latch}}}{C_L / g_m}\right)$！",
            ],
            r"工艺红利自检：短沟道先进工艺 $g_m/C_L \sim 2\pi f_T$ 极高，$\tau_{\text{reg}}$ 缩至几皮秒，$T_{\text{latch}}/\tau_{\text{reg}}$ 每增加 $2.3$，亚稳态误码率就暴降 $10$ 倍！",
        ),
    },
    "adc.sar-architecture": {
        "figs": [("book/figs/fig_v3_5-sar-cdac-flow.svg", "图：4-bit 二进制电容阵列（CDAC）顶板悬空电荷守恒与二分法逐拍试探电压轨迹。")],
        "obstacle": (
            r"CDAC 采样完断开顶板接地开关后，顶板明明悬空没连任何电源，为什么只切换底下电容底板就能让顶板精准算加减法？",
            r"就靠**孤立导体总电荷守恒**！采样相顶板吸住了总电荷 $-C_{\text{tot}} V_{\text{in}}$ 后被彻底锁进保险箱；到了比较相把其中占一半权重的最高位电容 $C_{\text{tot}}/2$ 底板抬高 $+V_{\text{ref}}$，为了维持总束缚电荷一粒电子都不变，悬空顶板电位 $V_X$ 就被迫自动跳到 $-V_{\text{in}} + \frac{1}{2}V_{\text{ref}}$——不花一颗运放，纯靠电容分压就完成了减法比大小！",
        ),
        "derivation": (
            "手推 N-bit 电荷再分配 SAR 悬空顶板通项电压公式",
            [
                r"采样结束瞬间（顶板接共模 $0\text{ V}$ 先断开，底板全接 $V_{\text{in}}$），锁死顶板总电荷 $Q_{\text{top}} = -C_{\text{tot}} V_{\text{in}}$（其中 $C_{\text{tot}} = 2^N C$）。",
                r"第 $k$ 拍试探组合中，凡判为 $b_i = 1$ 的位电容 $2^{N-i}C$ 底板接 $V_{\text{ref}}$，其余底板接 $0\text{ V}$，重算顶板总电荷：$Q_{\text{top}} = \sum_{i=1}^N 2^{N-i}C(V_X - b_i V_{\text{ref}}) + C(V_X - 0) = C_{\text{tot}} V_X - V_{\text{ref}}\sum_{i=1}^N b_i 2^{N-i}C$。",
                r"令两式相等同除 $C_{\text{tot}}$：$V_X = -V_{\text{in}} + \left(\sum_{i=1}^N \frac{b_i}{2^i}\right)V_{\text{ref}}$！比较器每拍只看 $V_X \lessgtr 0$ 决定该位留 `1` 还是退 `0`。",
            ],
            r"节能演进自检：采用共模电平单调切换或合并电容切换（MCS，$V_{\text{cm}}$-based switching）试探 MSB 无需先充 $8C$，可比传统切法省下 $>90\%$ 的 CDAC 开关电容动态能耗！",
        ),
    },
    "adc.dac-and-reference": {
        "figs": [("site/figs/adc_cdac_ref_droop.svg", "图：高 M 位温度计 + 低 L 位二进制分段 DAC 架构与基准源 V_ref 当拍回弹建立死线。")],
        "obstacle": (
            r"基准电压源 $V_{\text{ref}}$ 在万用表直流档量出来稳如泰山是 1.2000 V，为什么连上高速 SAR ADC 跑起来后信噪比却掉了一大截？",
            r"万用表量的是**慢速平均值**，看不见纳秒级的惊涛骇浪！SAR 每试探一次大电容，就会在几百皮秒内从 $V_{\text{ref}}$ 猛抽一团脉冲电荷让基准瞬间跌个十几毫伏。如果驱动 $V_{\text{ref}}$ 的片上缓冲器太慢，在**当拍比较器锁存拍板之前**还没回弹到 $0.5\,\text{LSB}$ 以内，就等于“边称重边换缩水砝码”，当场炸出严重的非线性码间失真！",
        ),
        "derivation": (
            "为什么把高 M 位拆成温度计码（Segmented DAC）能从物理结构上锁死单调性？",
            [
                r"纯二进制 DAC 在半量程 `0111...1` $\to$ `1000...0` 时关掉全部低位 $511C$、单开最高位 $512C$，两拨大电容的微小工艺失配相减可轻易超过 $1\,\text{LSB}$ 造成电压倒退（非单调/丢码）。",
                r"把最高 $M$ 位改成 $2^M - 1$ 路等权重单元（温度计码）：数字码每增加 $1$，**先前已经打开的旧单元原封不动，仅仅多合上 1 路新单元**！",
                r"由于任何物理电容/电流源权重恒为正数（$C_k > 0$），累加输出必满足 $V_{\text{DAC}}(D+1) - V_{\text{DAC}}(D) = +V_{\text{unit},k} > 0$，**从拓扑结构上 100% 杜绝了中点电压倒退与大换血毛刺**！",
            ],
            r"折中自检：温度计位数 $M$ 每加 1 位译码连线翻倍，工业界黄金分割点通常取**高 $3\sim 5$ 位温度计码 + 其余低位二进制码**。",
        ),
    },
    "adc.calibration-dnl-inl": {
        "figs": [("book/figs/fig_v3_6-dnl-inl-transfer.svg", "图：ADC 静态阶梯曲线上单格宽度偏差（DNL）、丢码判据（DNL=-1 LSB）与累积弯曲（INL）。")],
        "obstacle": (
            r"为什么数据手册说 `DNL = +1.5 LSB` 不会丢码，而 `DNL = -1.0 LSB` 就百分之百丢码了？",
            r"代入定义 $\text{DNL}[k] = \frac{\text{实际台阶宽 } W[k] - \Delta}{\Delta}$ 一算就透亮！理想台阶宽是 $1\Delta$：`DNL = +1.5 LSB` 意味着这格台阶胖成了 $2.5\Delta$（码字不仅没丢，反而占了更宽的地盘！）；而因为物理台阶宽度不可能小于 $0$，当某格台阶被两边挤没、宽度缩成 **$W[k] = 0$** 时，$\text{DNL}[k] = \frac{0 - \Delta}{\Delta} = \mathbf{-1.0\,\text{LSB}}$——没有任何输入电压能停在这一格，这个数字码字在输出里彻底人间蒸发（丢码）！",
        ),
        "derivation": (
            "Sub-radix 冗余（基数 < 2）数字权重校准是如何救活失配大电容的？",
            [
                r"若坚持严格 2 倍二进制权重，一旦高位电容偏大导致中点跨出不可弥补的宽缝（超量程死区），后端怎么乘系数都救不回丢失的电压区间。",
                r"故意把各级电容按小于 2 的基数缩放（如 $1.85$ 倍递减，多走 1~2 拍冗余位让试探区间彼此重叠覆盖死区）。",
                r"片上测出每一位的真实电容权重 $w_i$ 存入寄存器，后端输出不再按 $2^i$ 死算，而是用数字加法器实数求和 $D_{\text{out}} = \sum_{i=1}^{N_{\text{raw}}} b_i w_i$——哪怕模拟电容歪了 $2\%$，数字算出的 INL 照样拉直进 $\pm 0.5\,\text{LSB}$！",
            ],
            r"累加关系自检：$\text{INL}[k] = \sum_{i=1}^k \text{DNL}[i]$——局部 DNL 决定单格噪声与丢码，全局累积弓背 INL 直接决定正弦大信号的总谐波失真（THD）！",
        ),
    },
    "adc.pipeline-architecture": {
        "figs": [("book/figs/fig_v3_7-pipeline-1p5bit.svg", "图：1.5-bit/级Pipeline 子级电路与 MDAC 残差曲线对 ±V_ref/4 巨型比较器失调的冗余吸收。")],
        "obstacle": (
            r"1.5-bit/级流水线里的两只粗比较器哪怕阈值歪了整整 100 mV，为什么最后拼出来的 12-bit 数字结果居然一丁点都不错？",
            r"秘诀在于**级间只放大 2 倍（而不是满格 4 倍），故意在上下各留了一半满量程当“防过载安全气囊”**！只要比较器歪得不超过 $\pm V_{\text{ref}}/4$（$1\text{ V}$ 基准下高达 $\pm 250\text{ mV}$！），就算本级粗码少判了 `1`（少算 $0.5\text{ V}$），放大后的残差电压也不会撞穿后级天花板，而是忠实地多留了 $+1.0\text{ V}$（折回本级正好是 $+0.5\text{ V}$）交给下一级如数捡回来——错位二进制一相加，比较器错误 $100\%$ 抵消归零！",
        ),
        "derivation": (
            "1.5-bit 冗余能救比较器，那第一级 MDAC 自己的运放增益 A_0 要多高才不拖后腿？",
            [
                r"冗余纠错的前提是“模拟减法乘 2”跟“数字移位乘 2”严丝合缝；一旦 MDAC 闭环放大倍数偏离 2.0000，跳变点就会留下不可抵消的锯齿断层！",
                r"在第一级输出后面还剩 $(N-1)$ 位待量化，有限开环增益引起的闭环比例误差 $\frac{1}{A_0 \beta}$（其中 $\beta \approx 1/2$）必须小于后级 $\frac{1}{4\,\text{LSB}} = \frac{1}{4\cdot 2^{N-1}} = 2^{-(N+1)}$。",
                r"解得第一级运放硬门槛：$A_0 \ge \frac{2^{N+1}}{\beta} = 2^{N+2}$（例如 $12\text{ bit}$ 需 $A_0 \ge 16384 \approx \mathbf{84.3\text{ dB}}$；若用低压低增益动态放大器，则必须配后台数字级间增益校准！）。",
            ],
            r"分级省电自检：往后每走一级，剩余所需位数递减，因此第 2、3、4 级的采样电容和运放电流都可以按比例逐级缩减（Stage Scaling）大幅省电！",
        ),
    },
    "adc.interleaving": {
        "figs": [("book/figs/fig_v3_8-ti-adc-spurs.svg", "图：M 通道Time-Interleaved ADC (TI-ADC)轮流采样结构与失调、增益、时钟偏斜三类交织杂散频谱指纹。")],
        "obstacle": (
            r"4 颗本身都有 11-bit 精度的优秀子 ADC 并联轮流采样拼成 4 倍速 TI-ADC，为什么拼出来的频谱上突然冒出满屏 -45 dBc 的大刺？",
            r"因为“四个人轮流报数”，只要 1 号嗓门比 2 号高 $0.5\%$（增益失配），或者 3 号每次看表慢 $300\text{ fs}$（采样时钟偏斜），拼出来的总序列就等于把纯净正弦波乘上了一串周期为 $M=4$ 拍的锯齿调制包络！时域周期调制在频域直接把基波能量搬移到 $k f_s/M$ 和 $k f_s/M \pm f_{\text{in}}$ 处炸成离散交织杂散！",
        ),
        "derivation": (
            "一秒区分频谱上的刺到底是失调失配、增益失配还是采样时钟偏斜",
            [
                r"**查频点位置**：若杂散死死钉在 $\frac{k}{M}f_s$（改输入频率 $f_{\text{in}}$ 它纹丝不动，甚至零输入也在），100% 是各通道**直流失调失配**！",
                r"**扫输入频率看高度**：若杂散跟着信号跑在 $\frac{k}{M}f_s \pm f_{\text{in}}$，把输入频率 $f_{\text{in}}$ 调高 $10$ 倍观察杂散高度变化——",
                r"高度几乎不变的是**通道增益失配**；高度随 $f_{\text{in}}$ 猛涨 **$+20\text{ dB}$（正比于过零斜率 $2\pi f_{\text{in}} \Delta t$）** 的必是头号大敌**采样时刻偏斜（Timing Skew）**！",
            ],
            r"工程校准自检：失调与增益可在纯数字后台平均相减/相乘轻松抹平；唯独飞秒级时钟偏斜校准最难，需用片上数控延时线微调采样沿或用高阶数字分数延迟导数滤波器补偿。",
        ),
    },
    "adc.sigma-delta-architecture": {
        "figs": [("book/figs/fig_v3_9-sdm-ntf-orders.svg", "图：一阶/二阶/三阶 ΣΔ 噪声传递函数 |NTF(f)| 把带内量化噪声高通铲向高频的频谱塑造曲线。")],
        "obstacle": (
            r"1-bit ΣΔ 比较器每一拍吐出来的只有粗暴的 +1 或 -1 两个数字，精细到百万分之一的 20-bit 模拟电压到底藏在哪儿了？",
            r"藏在**一长串 +1 和 -1 的时间平均出现密度**里！积分负反馈逼迫反馈 DAC 的长期平均值必须分毫不差追踪输入电压：如果输入是 $+0.6002\text{ V}$（满幅 $\pm 1\text{ V}$），一万拍输出里就会恰好多出精确对应 $0.6002$ 的 $+1$ 比例，瞬时误差全被环路积分器赶到高频快速翻转里，后级数字抽取低通滤波器一求滑动加权平均，20-bit 真值就水落石出了！",
        ),
        "derivation": (
            "三行 z 域代数看清：为什么同一个环路对信号是直通 1，对量化误差却是高通 (1 - z⁻¹)？",
            [
                r"列闭环和差方程：积分器 $H(z) = \frac{z^{-1}}{1 - z^{-1}}$ 放大输入减反馈之差，末端叠入量化器误差 $E(z)$：$Y(z) = H(z)[X(z) - Y(z)] + E(z)$。",
                r"移项同除 $(1 + H(z))$：$Y(z) = \frac{H(z)}{1 + H(z)}X(z) + \frac{1}{1 + H(z)}E(z)$。",
                r"代入 $H(z)$ 通分：信号传递函数 $\text{STF}(z) = z^{-1}$（无损直通！）；噪声传递函数 $\text{NTF}(z) = \mathbf{1 - z^{-1}}$（直流 $z\to 1$ 时 $\text{NTF}\to 0$，量化误差在信号带内被积分器无穷大增益压扁清零！）。",
            ],
            r"过采样杠杆自检：$L$ 阶调制器 $\text{OSR}$ 每翻一倍，带内 $\text{SQNR}$ 跃升 $6L + 3\text{ dB}$（$L=1$ 涨 $9\text{ dB}/1.5\text{ bit}$，$L=2$ 涨 $15\text{ dB}/2.5\text{ bit}$）。",
        ),
    },
    "adc.high-speed-gsps": {
        "figs": [("site/figs/adc_gsps_jitter_aperture.svg", "图：高频陡斜率放大采样时刻抖动与孔径抖动极限天花板曲线 SNR_jit = -20·lg(2π·f_in·σ_t)。")],
        "obstacle": (
            r"假如我造出了一颗零热噪声、零非线性、位数高达 20-bit 的神仙采样芯片，用一颗抖动 1 ps 的普通晶振时钟在 5 GHz 射频输入下采它，能拿到 20-bit 吗？",
            r"连 **5-bit** 都拿不到！在 $5\text{ GHz}$ 正弦波过零点处，电压每秒钟狂飙数百亿伏特；采样快门只要早按或晚按 $1\text{ ps}$，切出来的电压就已经偏了满幅的百分之三（$\text{SNR}_{\text{jit}} = -20\lg(2\pi\times 5\times 10^9\times 10^{-12}) \approx \mathbf{30\text{ dB} \approx 4.7\text{ bit}}$）！这就是锁死一切 GSPS 高速转换器的**Aperture Jitter（孔径抖动）天花板**。",
        ),
        "derivation": (
            "三步推出支配全人类射频直采 ADC 的孔径抖动公式 SNR_jit = -20·lg(2π·f_in·σ_t)",
            [
                r"输入正弦波 $v(t) = A\sin(2\pi f_{\text{in}} t)$（信号平均功率 $P_{\text{sig}} = A^2/2$），瞬时斜率为 $\frac{\mathrm{d}v}{\mathrm{d}t} = 2\pi f_{\text{in}} A\cos(2\pi f_{\text{in}} t)$。",
                r"微小采样时间抖动 $\Delta t$（方差 $\sigma_t^2$）引起采样电压误差 $\Delta v \approx \frac{\mathrm{d}v}{\mathrm{d}t}\Delta t$，对全周期求均方平均（$\overline{\cos^2} = 1/2$）：$P_{\text{jit}} = \overline{\Delta v^2} = 2\pi^2 f_{\text{in}}^2 A^2 \sigma_t^2$。",
                r"信号功率除抖动噪声功率（振幅 $A^2$ 完美消掉！）：$\frac{P_{\text{sig}}}{P_{\text{jit}}} = \frac{1}{(2\pi f_{\text{in}} \sigma_t)^2}$，取对数即得 $\text{SNR}_{\text{jit}} = -20\log_{10}(2\pi f_{\text{in}} \sigma_t)$！",
            ],
            r"工程红线锚点：想在 $f_{\text{in}} = 4\text{ GHz}$ 射频直采下守住 $60\text{ dB}$（10-bit 级）抖动信噪比，驱动采样开关的锁相环总抖动必须压进 **$\sigma_t < 40\text{ fs}$**！",
        ),
    },
    "adc.low-power-iot": {
        "figs": [("site/figs/adc_ktc_energy_scaling.svg", "图：kT/C 热噪声带宽抵消原理与 ≤10 bit 开关受限区到 ≥12 bit 热噪声受限区（4×/bit）的能耗陡墙。")],
        "obstacle": (
            r"从 8-bit 升到 9-bit 功耗大概只涨了不到 2 倍，为什么从 14-bit 升到 15-bit 功耗突然要暴涨整整 4 倍？",
            r"因为你在 12-bit 附近跨过了**工艺最小电容受限 $\to$ 物理 $kT/C$ 热噪声受限**的分水岭！8-bit 时热噪声远小于粗糙的量化格，只需用工艺允许的最小飞法级小电容；到了 14-bit 以上，必须靠大电容硬压 $\sqrt{kT/C}$ 热噪声：想多拿 $+1\text{ bit}$（把热噪声均方根电压压到 $1/2$），根号里的电容 $C$ 必须放大 **$2^2 = 4$ 倍**，充放电功耗自然铁定跟着翻 **4 倍**！",
        ),
        "derivation": (
            "超低功耗 IoT SAR 省电三连招：动态门控 + 合并电容切换 + 按需唤醒",
            [
                r"全动态化（零静态偏置电流）：采用电荷再分配 CDAC + StrongARM 动态比较器 + 异步自定时逻辑，转换完立刻自动休眠，功耗严格正比于实际采样率 $f_s$！",
                r"共模参考合并电容切换（MCS / 单调切换）：采样后第一步直接拿顶板电压判最高位符号，免去给最大 $2^{N-1}C$ 电容盲目充电再退回的冤枉功，CDAC 开关能耗直降 $80\%\sim 93\%$。",
                r"事件驱动自适应采样：心电/语音静默期降速至百赫兹微瓦级巡航，捕捉到突发活动包络才切入高采样率高精度挡。",
            ],
            r"量级自检：室温 $C_S = 1\text{ pF}$ 对应单端 $\sqrt{kT/C} \approx 64\ \mu\text{V}_{\text{rms}}$，做 10-bit $1\text{ V}$ SAR（$1\text{ LSB}\approx 977\ \mu\text{V}$）绰绰有余，做 16-bit（$1\text{ LSB}\approx 15\ \mu\text{V}$）则必须扩大上百倍电容或借过采样平均！",
        ),
    },
    "adc.hybrid-architectures": {
        "figs": [("site/figs/adc_ns_sar_pipelined.svg", "图：无静态运放的Noise-Shaping SAR (NS-SAR)（NS-SAR）与动态放大接力的Pipelined-SAR（Pipelined-SAR）混合架构。")],
        "obstacle": (
            r"SAR 已经够省电了、ΣΔ 已经够准了、Pipeline 已经够快了，为什么近十年顶会 ISSCC 上拿奖的几乎全是“Pipelined-SAR”和“Noise-Shaping SAR (NS-SAR)”这类混血架构？",
            r"因为纯血架构在边界处撞墙了：纯 SAR 做 14-bit 要连跑 14 个串行拍且电容阵列达 $16384C$ 太慢太大；纯 $\Sigma\Delta$ 和纯 Pipeline 又依赖在低压下耗电凶猛的连续高增益模拟运放！**混血架构专挑各家长处嫁接**：拿无运放 SAR 当积木块，或把 SAR 顶板原本白白扔掉的残差电荷循环积分做成 **NS-SAR**，一滴静态运放电流不花就冲上了 14~16 bit 超高能效巅峰！",
        ),
        "derivation": (
            "Pipelined-SAR（Pipelined-SAR）如何同时砍掉串行拍数与电容面积指数墙？",
            [
                r"若硬做单级 14-bit 二进制 SAR：每采样点需串行比较 $14$ 拍，单边电容总数高达 $2^{14}C = 16384\,C$！",
                r"拆成“第一级 7-bit 粗 SAR + 动态残差放大器（放大 $32\sim 64$ 倍，留 1-bit 级间冗余）+ 第二级 8-bit 细 SAR”两级流水并发：",
                r"两级同时干活使单拍串行等待缩短近一半（速度翻倍破百 $\text{MS/s}$），且两级电容总和骤降为 $(2^7 + 2^8)C = \mathbf{384\,C}$（电容面积缩小超过 **$40$ 倍**），中间动态放大器只在脉冲放大窗耗电！",
            ],
            r"残差宝藏自检：普通 SAR 第 $N$ 拍比完后，悬空顶板上留着的电压 $V_X[N]$ 分毫不差就是本次转换的量化误差 $-e[n]$——NS-SAR 直接把它耦合进下一拍就实现了免费噪声整形！",
        ),
    },
    "adc.modeling-verification": {
        "figs": [("site/figs/adc_coherent_fft_leak.svg", "图：非相干截断引起的频谱泄漏宽裙边 vs 奇素数周期相干采样 f_in/fs = M_prime/N_FFT 针尖谱。")],
        "obstacle": (
            r"我在仿真器里给一颗理想无噪的 14-bit ADC 喂了干净的 10 MHz 正弦波（采样率 100 MS/s，跑 1024 点 FFT），为什么算出来的有效位数居然只有惨不忍睹的 7.5 bit？！",
            r"你踩中了 ADC 测试第一大坑——**非相干采样频谱泄漏 + 周期公约数退化**！$1024 \times (10 / 100) = 102.4$ 个正弦周期（拖着 $0.4$ 个周期的半截尾巴！），FFT 默认首尾相连，接口处出现硬生生的电压断崖，能量哗啦啦洒满整个频底盖住了 $-90\text{ dB}$ 真噪底；而且 $10/100=1/10$ 让 1024 次采样翻来覆去只踩了 10 个相位点！必须按**互质奇素数公式 $f_{\text{in}} = \frac{M_{\text{prime}}}{N_{\text{FFT}}}f_s$**（例如 $M=103 \implies 10.05859375\text{ MHz}$）设频点！",
        ),
        "derivation": (
            "为什么相干采样公式 f_in / fs = M / N_FFT 里的周期数 M 既要是整数、又必须与 N_FFT 互质？",
            [
                r"**条件一（$M$ 必须是正整数）**：保证 $N_{\text{FFT}}$ 个采样点刚好装下整整 $M$ 圈正弦波，第 $N_{\text{FFT}}$ 点与第 $0$ 点无缝衔接，**彻底归零矩形截断频谱泄漏（无需乘窗函数）**！",
                r"**条件二（$\gcd(M, N_{\text{FFT}}) = 1$，由于 $N_{\text{FFT}}=2^k$，即 $M$ 必须取奇数/奇素数）**：",
                r"由数论模同余定理，当且仅当 $M$ 与 $N_{\text{FFT}}$ 互质时，采样相位序列 $(2\pi M n / N_{\text{FFT}}) \bmod 2\pi$ 才会在 $N_{\text{FFT}}$ 拍内**绝不重复地均匀踏遍圆周上全部 $N_{\text{FFT}}$ 个不同水位**，把所有量化台阶检验个遍！",
            ],
            r"实验室铁律自检：实测台架上信号源与采样时钟源背后必须连上同一根 **$10\text{ MHz}$ 参考同步同轴线**，否则两台仪器晶振微漂 $1\text{ ppm}$ 就会立刻破坏相干整数周期！",
        ),
    },
    "adc.frontier-converters": {
        "figs": [("site/figs/adc_vco_tdc_quant.svg", "图：面向 0.7 V 先进工艺的 VCO-Based 时域 ADC——利用振荡相位连续积分天然实现一阶 (1-z⁻¹) 噪声整形。")],
        "obstacle": (
            r"在 5 nm / 3 nm 先进工艺里电源只剩 0.75 V、模拟运放摆幅窄得可怜，模拟-数字转换往哪条新维度找活路？",
            r"**向时间域与相位域搬家（Time-Domain / VCO-Based ADC）！** 工艺越先进，电压天花板虽然越矮，但反相器翻转得越快、时间刻度越精细。拿输入电压去调一颗微型数字环形振荡器的转速，每拍用数字触发器读它转到了第几格相位并做前后两拍相减——全程几乎全是纯数字反相器和触发器，一滴静态运放电流不用，还自带一阶 $\Sigma\Delta$ 噪声整形！",
        ),
        "derivation": (
            "VCO-Based ADC 为什么不用一颗运放就能天然白赚一阶 (1 - z⁻¹) ΣΔ 噪声整形？",
            [
                r"输入电压调制环振瞬时角频率 $\omega(t) = \omega_0 + K_v v_{\text{in}}(t)$，而振荡器积累的物理相位天生是频率的连续时间积分：$\phi(t) = \int_{-\infty}^t \omega(\tau)\,\mathrm{d}\tau$。",
                r"在离散时刻 $n T_s$ 用多相触发器量化读出数字相位码：$\hat{\Phi}[n] = \phi(n T_s) + e_q[n]$（含相位量化误差 $e_q[n]$）。",
                r"后端用一行数字减法求本拍转过的净相角：$D_{\text{out}}[n] = \hat{\Phi}[n] - \hat{\Phi}[n-1] = \underbrace{\int_{(n-1)T_s}^{n T_s}\omega(\tau)\,\mathrm{d}\tau}_{\text{平均输入信号直通！}} + \underbrace{(e_q[n] - e_q[n-1])}_{(1 - z^{-1})\text{ 一阶高通整形！}}$！",
            ],
            r"软肋与闭环自检：开环环振的压控曲线 $K_v(v_{\text{in}})$ 存在较强非线性（限制大信号 THD），前沿架构常将 VCO 嵌进闭环负反馈（充当相位积分器+量化器二合一）一举兼得高线性与高阶整形！",
        ),
    },

    # ===================== DOMAIN 4: RF FRONT-ENDS (12) =====================
    "rf.landscape": {
        "figs": [("book/figs/fig_v4_7-zeroif-link-phased.svg", "图：现代无线收发机Zero-IF I/Q 信号链全景与毫米波多通道相控阵空间合成。")],
        "obstacle": (
            r"为什么射频电路从来不说“输入电压是几毫伏”，而是一口一个“-85 dBm”？0 dBm 到底是多大能量？",
            r"因为高频下电压和电流沿着传输线像波浪一样起伏，唯有传输的**功率**守恒且好测！`dBm` 就是**以 $1\text{ mW}$（千分之一瓦特）为基准零点的对数功率标尺**：$P_{\text{dBm}} = 10\log_{10}(P / 1\text{ mW})$。记住三个锚点：`0 dBm = 1 mW`（在 $50\ \Omega$ 上峰值摆幅约 $0.316\text{ V}$），`+20 dBm = 100 mW`（手机 Wi-Fi 发射级），`-100 dBm = 0.1 pW`（十万亿分之一瓦，接收灵敏度微弱耳语级）！",
        ),
        "derivation": (
            "50 Ω 阻抗体系下从功率 dBm 快速换算均方根电压 V_rms 与峰值电压 V_peak",
            [
                r"由功率定义 $P = \frac{V_{\text{rms}}^2}{R_0}$（其中标准系统阻抗 $R_0 = 50\ \Omega$，正弦波 $V_{\text{peak}} = \sqrt{2}\,V_{\text{rms}}$，故 $P = \frac{V_{\text{peak}}^2}{100\ \Omega}$！）。",
                r"当 $P = 1\text{ mW} = 10^{-3}\text{ W}$（即 $0\text{ dBm}$）时，心算即得 **$V_{\text{peak}}(0\text{ dBm}) = \sqrt{100 \times 10^{-3}} = \sqrt{0.1} \approx 0.316\text{ V}$**（$V_{\text{rms}} \approx 0.224\text{ V}$）！",
                r"功率每涨 $+20\text{ dB}$（$100$ 倍），电压正好涨 $10$ 倍：所以 $+10\text{ dBm} \leftrightarrow V_{\text{peak}} = 1.00\text{ V}$，$-100\text{ dBm} \leftrightarrow V_{\text{rms}} = 2.24\ \mu\text{V}$！",
            ],
            r"锚点速查自检：`+10 dBm` 在 $50\ \Omega$ 上峰值刚好是整整齐齐的 **$1.0\text{ V}$**——记住这一个锚点，全射频段任何 dBm 与电压换算三秒内口算搞定！",
        ),
    },
    "rf.impedance-matching-smith": {
        "figs": [("book/figs/fig_v4_1-lmatch-smith.svg", "图：L 型无损 LC 串并阻抗缩放网络与Smith Chart两步走回 50 Ω 无反射圆心。")],
        "obstacle": (
            r"电感阻抗是 $+j\omega L$、电容阻抗是 $-j/(\omega C)$，两个都是纯虚数，为什么一串一并搭成 L 型网络就能把 500 Ω 的实电阻变小成 50 Ω？",
            r"奥秘在于**并联变串联时的分母平方缩放**！给 $500\ \Omega$ 大电阻**并联**一只电容后，一部分电流从电容走了近道；从端口求总阻抗倒数化成等效串联形式时，等效串联实部会被狠狠除以 $(1 + Q^2)$ 缩水成 $500/(1+Q^2) = 50\ \Omega$（取 $Q=3$）！最后只需在前面**串联**一只电感把顺带生出来的容性负虚部一笔勾销，门口就只剩纯纯粹粹、零热耗的 $50\ \Omega$ 实电阻了！",
        ),
        "derivation": (
            "三行公式定出任意高阻 R_P 到低阻 R_S 的 L 型匹配电感与电容",
            [
                r"第一步算所需变换品质因数：$1 + Q^2 = \frac{R_P}{R_S} \implies Q = \sqrt{\frac{R_P}{R_S} - 1}$（注意：**并联元件永远接在阻值更大的 $R_P$ 那一侧，串联元件接在阻值更小的 $R_S$ 那一侧**！）。",
                r"第二步由高阻并联侧 $Q = \omega_0 R_P C_m$ 解出并联电容：$C_m = \frac{Q}{\omega_0 R_P}$（若改为先并电感串电容高通型，则 $L_p = R_P / (\omega_0 Q)$）。",
                r"第三步由低阻串联侧虚部对消 $\omega_0 L_m = Q R_S$ 解出串联电感：$L_m = \frac{Q R_S}{\omega_0}$！",
            ],
            r"回波损耗门线自检：反射系数 $\Gamma = \frac{Z_{\text{in}} - Z_0}{Z_{\text{in}} + Z_0}$，工程标准匹配要求 $S_{11} = 20\log_{10}|\Gamma| \le -10\text{ dB}$（对应 $|\Gamma|\le 0.316$，超过 $90\%$ 入射能量无反射进芯片）。",
        ),
    },
    "rf.passive-rlc-onchip": {
        "figs": [("book/figs/fig_v4_2-onchip-spiral-q.svg", "图：片上螺旋电感金属趋肤/硅衬底涡流 π 型损耗模型与品质因数 Q(f) 自谐振崩塌曲线。")],
        "obstacle": (
            r"芯片上的纳米晶体管性能比分立元件强一万倍，为什么唯独芯片上的螺旋电感品质因数 Q 只有可怜的 10~15，远远干不过两分钱的板级贴片电感？",
            r"因为 CMOS 硅片原本是为平面晶体管设计的，**天生和电感磁力线八字不合**：① 顶层铜膜厚度只有几微米，GHz 趋肤效应把电流挤在薄皮上电阻很大；② 更致命的是线圈正下方垫着导电的掺杂硅衬底（不像空气或陶瓷绝对绝缘），交变磁场扎进硅衬底感应出涡流白白发烧耗散能量，生生把 $Q$ 值摁在了十位数！",
        ),
        "derivation": (
            "串联损耗电阻 R_s 是如何折算成 LC 谐振腔等效并联电阻 R_p = Q²·R_s 的？",
            [
                r"片上螺旋电感实测模型为电感 $L$ 串联金属损耗小电阻 $R_s$，其无载品质因数定义为 $Q_L \equiv \frac{\omega_0 L}{R_s}$（通常 $Q_L \gg 1$）。",
                r"求导纳倒数化为与电容并联的等效并联支路：$R_p = R_s(1 + Q_L^2) \approx Q_L^2 R_s = Q_L \cdot (\omega_0 L) = \frac{Q_L}{\omega_0 C}$！",
                r"看这个平方杠杆：同样 $L = 1\text{ nH}$ 在 $2.4\text{ GHz}$（感抗 $\omega_0 L \approx 15\ \Omega$），若 $Q_L = 6$ 则 $R_p \approx 90\ \Omega$（增益极难做高）；若换顶层超厚铜加图形化接地屏蔽层（PGS）把 $Q_L$ 提至 $15$，$R_p$ 跃升至 $225\ \Omega$，VCO 与 LNA 功耗立刻立减一半以上！",
            ],
            r"使用禁区自检：必须核查电感匝间电容引发的自谐振频率 $f_{\text{SR}}$，确保工作频点满足 $f_0 \le 0.5\,f_{\text{SR}}$，否则越过 $f_{\text{SR}}$ 后电感会反转成电容！",
        ),
    },
    "rf.noise-figure-friis": {
        "figs": [],
        "obstacle": (
            r"用 Friis 级联公式算接收机总噪声系数时，最容易犯的“一眼挂科”低级错误是什么？",
            r"**千万不准直接把分贝（dB）数字塞进 $F_1 + (F_2 - 1)/G_1$ 里算加减除！** Friis 公式里的 $F_i$ 和 $G_i$ 全都是**线性功率倍率**（例如 $\text{NF}_1 = 3\text{ dB}$ 必须先化为 $F_1 = 10^{0.3} = 2.00$，增益 $G_1 = 20\text{ dB}$ 必须先化为 $10^{2.0} = 100$），全部线性算完总和 $F_{\text{tot}}$ 之后，最后一步才取 $10\log_{10}(F_{\text{tot}})$ 变回 dB！",
        ),
        "derivation": (
            "为什么天线到 LNA 门口的一颗 2 dB 无源开关插损，会让整机 NF 直接恶化整整 2 dB？",
            [
                r"处于室温 $T_0 = 290\text{ K}$ 热平衡下的无源有耗衰减网络（插损倍数为 $L > 1$，可用功率增益 $G_1 = 1/L < 1$），其自身线性噪声因子严格等于损耗倍数本身：$F_1 = L$！",
                r"将其作为第 1 级、芯片（线性噪声因子 $F_{\text{chip}}$）作为第 2 级代入 Friis 公式：$F_{\text{tot}} = F_1 + \frac{F_{\text{chip}} - 1}{G_1} = L + \frac{F_{\text{chip}} - 1}{1/L} = L \cdot F_{\text{chip}}$！",
                r"两边同时取 $10\log_{10}(\cdot)$ 对数，乘法变加法：**$\text{NF}_{\text{tot,dB}} = L_{\text{loss,dB}} + \text{NF}_{\text{chip,dB}}$**！",
            ],
            r"架构铁律自检：LNA 之前的每一分贝走线、巴伦与天线开关损耗都 $1:1$ 直接加进整机噪声系数；一旦进了高增益 LNA 之后，后级高噪混频器的 $(F_2 - 1)$ 就会被 $G_{\text{LNA}}$ 除以几十倍压扁！",
        ),
    },
    "rf.linearity-hd-iip3": {
        "figs": [("book/figs/fig_v4_3-friis-iip3-twotone.svg", "图：Friis 噪声级联与双音测试中 3:1 斜率三阶交调（IM3）追赶 1:1 基波外推定义三阶截点 IIP3。")],
        "obstacle": (
            r"二次谐波 2f 和三次谐波 3f 幅度明明比交调更大，为什么窄带射频接收机一点都不怕它们，唯独怕得要死“三阶交调（IM3）”？",
            r"看它们落在哪儿！$2.4\text{ GHz}$ 信号的二次、三次谐波飞到了 $4.8\text{ GHz}$ 和 $7.2\text{ GHz}$，被谐振腔拦得干干净净；但如果有两个紧挨着你的邻道强干扰台 $f_1 = 2401\text{ MHz}$ 和 $f_2 = 2402\text{ MHz}$，经过立方非线性拍频生出的 **$2 f_1 - f_2 = 2400\text{ MHz}$** 不偏不倚**正好砸进你正在收听的 $2400\text{ MHz}$ 信道正中心**，任何滤波器都救不了你！",
        ),
        "derivation": (
            "为什么只测一个小信号点的基波与 IM3 落差 ΔP，用 P_in + ΔP/2 就能直接算出远处的 IIP3？",
            [
                r"在对数坐标图（$P_{\text{out}}$ vs $P_{\text{in}}$，单位均为 dBm）上，线性基波直线斜率为 $1$：$P_{\text{fund}} = P_{\text{in}} + G$；三阶交调直线斜率为 $3$：$P_{\text{IM3}} = 3 P_{\text{in}} + C$。",
                r"在交点 $P_{\text{in}} = \text{IIP3}$ 处两条直线高度相等；而在当前测试点 $P_{\text{in}}$ 处两线垂直距离为 $\Delta P = P_{\text{fund}} - P_{\text{IM3}}$。",
                r"由于斜率之差等于 $3 - 1 = \mathbf{2}$（输入每往右走 $1\text{ dB}$，IM3 往上多追赶 $2\text{ dB}$！），要追平 $\Delta P$ 的差距只需向右再走 $\Delta P / 2$：$\text{IIP3} = P_{\text{in}} + \frac{\Delta P}{2}$！",
            ],
            r"动态范围自检：把热噪底 $\text{MDS}$ 与三阶截点 $\text{IIP3}$ 合起来，即得接收机同时听见弱信号且不生出超噪底假刺的无杂散动态范围 $\text{SFDR} = \frac{2}{3}(\text{IIP3} - \text{MDS})$。",
        ),
    },
    "rf.lna-design": {
        "figs": [("book/figs/fig_v4_4-lna-inductive-degen.svg", "图：源极电感退化 Cascode LNA 电路与 (+jωLs)×(gm/jωCgs) 消频变出零热噪 50 Ω 实部的三步推导。")],
        "obstacle": (
            r"源极退化 LNA 里明明只放了电感 $L_g, L_s$ 和晶体管栅源电容 $C_{gs}$，一丁点物理电阻都没放，那个实实在在的 $50\ \Omega$ 输入实部电阻是怎么凭空变出来的？",
            r"靠的是**电容滞后 $-90^\circ$ 与源极电感超前 $+90^\circ$ 撞在一起负负得正**！注入栅极的交流电流 $i_{\text{in}}$ 先经栅源电容积分成滞后 $90^\circ$ 的电压 $v_{gs} = \frac{i_{\text{in}}}{j\omega C_{gs}}$；晶体管跨导立刻按它复制出同相大电流 $g_m v_{gs}$ 灌进底下的源极电感 $L_s$；电感求导乘上超前 $90^\circ$ 的 $j\omega L_s$——分子分母的 $j\omega$ 当场约消成 $(+j)(-j) = +1$，反馈回栅极一股跟输入电流完全同相的反电动势 $\frac{g_m L_s}{C_{gs}}i_{\text{in}}$，等效成一只**只接纳功率、绝不发热产热噪**的完美 $50\ \Omega$！",
        ),
        "derivation": (
            "两步独立公式锁死源极电感退化 LNA 的 L_s 与 L_g",
            [
                r"写出栅极看进去的总串联阻抗：$Z_{\text{in}}(j\omega) = j\omega(L_g + L_s) + \frac{1}{j\omega C_{gs}} + \frac{g_m}{C_{gs}}L_s$。",
                r"**第 1 步先锁实部为 $R_S = 50\ \Omega$**：令 $\frac{g_m}{C_{gs}}L_s = \omega_T L_s = R_S \implies L_s = \frac{R_S C_{gs}}{g_m}$（常在 $0.3\sim 0.6\text{ nH}$，可直接借用封装键合金线电感！）。",
                r"**第 2 步在载波 $\omega_0$ 处令虚部谐振归零**：$\omega_0(L_g + L_s) = \frac{1}{\omega_0 C_{gs}} \implies L_g = \frac{1}{\omega_0^2 C_{gs}} - L_s$！",
            ],
            r"被动升压红利自检：串联谐振时栅源电容上的信号电压被无噪放大了 $Q_{\text{in}} = \frac{1}{2\omega_0 R_S C_{gs}}$ 倍，帮我们压制沟道热噪声，同时拿下功率匹配与极低 NF！",
        ),
    },
    "rf.mixers-downconversion": {
        "figs": [("book/figs/fig_v4_5-gilbert-reciprocal.svg", "图：本振方波乘法混频频谱搬移机制与强邻道阻塞卷积本振裙边的Reciprocal Mixing灾难。")],
        "obstacle": (
            r"为什么以前教科书满篇讲有源 Gilbert Mixer，而今天最新的手机 5G / Wi-Fi Zero-IF芯片里却清一色换成了没有放大能力的“无源开关混频器”？",
            r"抓住了Zero-IF接收机的命门——**$1/f$ 闪烁噪声与低压线性度**！有源Gilbert Mixer里几毫安直流偏置电流长年累月流过本振开关管，开关翻转把剧烈的低频 $1/f$ 闪烁噪声直接砸在 $0\text{ Hz}$ 基带信号头上；而**无源电流驱动混频器**的四只 MOS 开关管里**直流电流严格等于零**，几乎不生 $1/f$ 噪声，后面紧接虚地跨阻放大器（TIA）不摆电压纯走电流，线性度 IIP3 还高出一大截！",
        ),
        "derivation": (
            "为什么用理想方波本振做开关切换混频，基波转换系数会出现 2/π（-3.92 dB）？",
            [
                r"大幅度本振驱动双平衡差分开关交替翻转正负极性，等效于在时域给射频信号乘以幅值为 $\pm 1$ 的周期对称方波 $s_{\text{LO}}(t)$。",
                r"将 $\pm 1$ 方波展开为傅里叶级数：$s_{\text{LO}}(t) = \frac{4}{\pi}\left(\cos\omega_{\text{LO}}t - \frac{1}{3}\cos 3\omega_{\text{LO}}t + \frac{1}{5}\cos 5\omega_{\text{LO}}t - \cdots\right)$。",
                r"与输入 $\cos\omega_{\text{RF}}t$ 相乘并经基带低通滤除高频项后，差频基波幅度恰为 $\frac{1}{2}\times\frac{4}{\pi} = \mathbf{\frac{2}{\pi} \approx 0.6366}$（电压/电流折耗 $20\lg(2/\pi) = -3.92\text{ dB}$）！",
            ],
            r"奇次谐波警示自检：看见方波级数里的 $-\frac{1}{3}\cos 3\omega_{\text{LO}}t$ 和 $+\frac{1}{5}\cos 5\omega_{\text{LO}}t$ 了吗？带外 $3f_{\text{LO}}$、$5f_{\text{LO}}$ 处的干扰也会被本振三次、五次谐波顺手混进基带（谐波混频），需靠前端选频或多相谐波抑制混频器拦截！",
        ),
    },
    "rf.lo-phase-noise-mixing": {
        "figs": [("site/figs/rf_reciprocal_mixing.svg", "图：Reciprocal Mixing前后频谱对照——60 dB 强邻道阻塞台如何原样复制本振相噪裙边淹没目标弱信号。")],
        "obstacle": (
            r"我的锁相环已经把本振中心频率锁得一赫兹都不差，为什么旁边信道开了一台大功率电台后，我自己的信道底噪突然暴涨了 15 dB（Reciprocal Mixing）？",
            r"因为混频在频域是**整条本振频谱的平移卷积**！你的本振不是一根无限细的针，底下拖着一片宽阔的相位噪声裙边。没有强邻道干扰时裙边低在噪底以下看不见；一旦隔着 $\Delta f$ 站着一个强 $60\text{ dB}$ 的大嗓门阻塞台，混频器就会把整条本振裙边原封不动地挂在这个强阻塞台脚下——裙边伸向一旁 $\Delta f$ 处的尾巴刚好一脚踩进你的中频通带，把微弱有用信号活活盖死！",
        ),
        "derivation": (
            "三步从通信标准阻塞测试指标反推 PLL 本振相位噪声军令状",
            [
                r"频偏 $\Delta f$ 处功率为 $P_{\text{blk}}$（dBm）的强干扰与本振单边带相噪 $\mathcal{L}(\Delta f)$（dBc/Hz）混频，落入目标带宽 $\text{BW}$ 内的总噪声功率为 $P_{n,\text{recip}} = P_{\text{blk}} + \mathcal{L}(\Delta f) + 10\log_{10}(\text{BW})$。",
                r"要保证目标微弱信号 $P_{\text{sig}}$ 仍维持最低解调信噪比 $\text{SNR}_{\min}$，须满足 $P_{\text{sig}} - P_{n,\text{recip}} \ge \text{SNR}_{\min}$。",
                r"移项即得本振远端相噪硬上限：$\mathcal{L}(\Delta f) \le (P_{\text{sig}} - P_{\text{blk}}) - \text{SNR}_{\min} - 10\log_{10}(\text{BW})\ (\text{dBc/Hz})$！",
            ],
            r"典型量级核验：若信号比强阻塞弱 $-70\text{ dB}$、解调需 $10\text{ dB}$ SNR、带宽 $200\text{ kHz}$（$53\text{ dB}\cdot\text{Hz}$），则 $\mathcal{L}(\Delta f) \le -70 - 10 - 53 = \mathbf{-133\text{ dBc/Hz}}$——直接判了环形振荡器死刑，非高 Q LC-VCO 莫属！",
        ),
    },
    "rf.power-amplifiers": {
        "figs": [("book/figs/fig_v4_6-pa-classes-backoff.svg", "图：A/B/AB/E 类功放导通角波形效率阶梯，以及 OFDM 功率回退效率崩塌与 Doherty 双效率峰救赎。")],
        "obstacle": (
            r"1.2 V 低压 CMOS 漏极正弦摆幅顶多 1 V，按 V²/(2R) 推 50 Ω 天线最多只能发出 10 mW（+10 dBm），手机芯片到底是怎么发得出 200 mW（+23 dBm）大功率的？",
            r"**绝不直接拿 50 Ω 接功放漏极，而是靠输出匹配网络做“Load-Pull下变换（Load-Pull）”！** 用低损变压器或 LC 匹配网络把门外的 $50\ \Omega$ 天线在功率管漏极处等效缩小成 **$R_{\text{opt}} = \frac{V_{\max}^2}{2 P_{\max}} = 2.5\ \Omega$**！在 $1\text{ V}$ 摆幅下让宽大功率管吐出 $0.4\text{ A}$ 大电流凑足 $200\text{ mW}$，再由无损变压器升压降流送上 $50\ \Omega$ 天线（或用多路变压器空间/电路功率合成）！",
        ),
        "derivation": (
            "为什么高线性 Wi-Fi / 5G 调制信号会让传统功放效率暴跌，而 Doherty 能救命？",
            [
                r"B 类功放任意输出电压振幅 $V_p \le V_{\text{DD}}$ 下的漏极效率正比于电压摆幅利用率：$\eta(V_p) = \frac{\pi}{4}\frac{V_p}{V_{\text{DD}}}$（满摆幅时达峰值 $78.5\%$）。",
                r"OFDM 多载波信号峰均比高达 $6\sim 9\text{ dB}$，为防峰值削顶，平时平均工作在 $-6\text{ dB}$ 功率回退处（电压减半 $V_p = 0.5\,V_{\text{DD}}$），传统 B 类效率腰斩至 $39.3\%$（A 类更是惨跌至 $12.5\%$）！",
                r"Doherty 并联主、辅两路功放：在 $-6\text{ dB}$ 平均功率处关停辅助功放，主功放看出去负载阻抗翻倍为 $2 R_{\text{opt}}$，**用一半电流就提前把漏极电压顶满 $V_{\text{DD}}$**，在 $-6\text{ dB}$ 回退点重夺近 $78.5\%$ 高效率！",
            ],
            r"省电第一性原理自检：管子自身发热等于 $\int v_{\text{DS}}(t)i_D(t)\,\mathrm{d}t$——缩窄导通角（B/C 类）或整形零电压开关（E/F 类）都是在避免高电压与大电流同时出现！",
        ),
    },
    "rf.transceiver-architectures": {
        "figs": [("book/figs/fig_v4_7-zeroif-link-phased.svg", "图：现代单芯片主力Zero-IF正交 I/Q 直接变频收发架构。")],
        "obstacle": (
            r"Zero-IF接收机明明把本振直接设在信号中心频率上了，为什么不能只画一条混频支路，非要花双倍面积画同相 I（乘 cos）和正交 Q（乘 -sin）一模一样的两条路？",
            r"因为实数余弦分不清正频率和负频率（$\cos(+\Delta\omega t) \equiv \cos(-\Delta\omega t)$）！现代 QAM/OFDM 调制信号在载波左半边和右半边装着完全不同的独立信息；如果只用单路 $\cos\omega_{\text{LO}}t$ 直接搬到 $0\text{ Hz}$，信号自己的左半边负频谱就会原地翻折拍在右半边正频谱脸上，**自己把自己彻底压碎混叠毁容**！唯有 I 和 Q 正交两路同时看平面旋转矢量的 X、Y 坐标，组成复信号 $I + jQ$，才能完整保住频差正负方向！",
        ),
        "derivation": (
            "Zero-IF与Low-IF各自的软肋与校准清单对照",
            [
                r"**Zero-IF（$f_{\text{LO}} = f_{\text{RF}}$）最大红利**：有用信号一步搬到 DC，异频镜像频率就是信号自己，免去笨重片外声表镜像滤波器，片上低通滤波器即可选信道，最适合 $20\sim 160\text{ MHz}$ 宽带 5G/Wi-Fi。",
                r"**Zero-IF三大拦路虎**：① 本振泄漏自混频产生时变 **DC 失调**；② 器件低频 **$1/f$ 闪烁噪声**与偶次失真 **IIP2** 直接落进基带；③ I/Q 幅相失配造成自身左右边带串扰。",
                r"**Low-IF（$f_{\text{IF}} = 1\sim 2\text{ MHz}$）巧思**：故意把中频偏开零点一两兆赫兹，完美躲开 $0\text{ Hz}$ 处的 DC 失调与 $1/f$ 噪声重灾区，极受蓝牙 BLE 等窄带低功耗物联网芯片青睐（代价是异频镜像重现，依赖高匹配复数带通多相滤波器抑制镜像）。",
            ],
            r"I/Q 匹配量级自检：要获得 $>40\text{ dB}$ 裸镜像抑制比（IRR），模拟正交本振相位误差须严控在 $<1^\circ$、幅度失配 $<1\%$（更高要求靠基带数字自适应校准兜底）。",
        ),
    },
    "rf.link-budget-system": {
        "figs": [("site/figs/rf_link_waterfall.svg", "图：从天线输入微弱信号到 ADC 解调出口的无线接收链路功率电平、噪底与压缩走廊瀑布图。")],
        "obstacle": (
            r"做无线系统预算时，那一串“-174 + 10lg(BW) + NF + SNR_min”里的 -174 dBm/Hz 到底是怎么来的常数？会随芯片工艺变吗？",
            r"**永远不会随工艺变！** 它是宇宙热力学在地球标准室温 $T_0 = 290\text{ K}$（约 $17^\circ\text{C}$）下的可用热噪声功率密度常数：$k T_0 = 1.38\times 10^{-23}\text{ J/K} \times 290\text{ K} = 4.00\times 10^{-21}\text{ W/Hz} = 4.00\times 10^{-18}\text{ mW/Hz}$。对 $1\text{ mW}$ 取 $10\log_{10}(4\times 10^{-18})$ 算出来分毫不差就是 **$-173.98 \approx -174\text{ dBm/Hz}$**！无论你用 $180\text{ nm}$ 还是 $3\text{ nm}$，只要天线还在室温地球上，灵敏度账单永远从 $-174\text{ dBm/Hz}$ 起算！",
        ),
        "derivation": (
            "四行分贝加减算透无线通信最远距离与接收灵敏度总账",
            [
                r"第 1 步算接收端最低能听清多弱的功率（灵敏度红线）：$P_{\text{sens}} = -174 + 10\log_{10}(\text{BW}) + \text{NF}_{\text{tot}} + \text{SNR}_{\min}\ (\text{dBm})$。",
                r"第 2 步算电磁波飞越距离 $d$ 的自由空间损耗：$\text{FSPL} = 20\log_{10}\!\left(\frac{4\pi d}{\lambda}\right)\ (\text{dB})$（距离每远一倍，路径多衰减 $6.02\text{ dB}$！）。",
                r"第 3 步核算接收天线到手功率并留出衰落余量：$M_{\text{link}} = (P_{\text{TX}} + G_{\text{TX}} + G_{\text{RX}} - \text{FSPL}) - P_{\text{sens}} \ge 10\text{ dB}$。",
            ],
            r"EVM 综合体检自检：高阶 QAM 星座图的误差矢量幅度 $\text{EVM}_{\text{rms}}$ 是热噪声（SNR）、PLL 积分相位抖动 $\sigma_\phi$、PA 非线性压缩与 I/Q 失配四项均方误差的总平方根成绩单！",
        ),
    },
    "rf.frontier-mmwave": {
        "figs": [("site/figs/rf_mmwave_beamforming.svg", "图：毫米波 N 阵元相控阵电调移相补偿空间波前程差 Δd = d·sinθ 与主瓣相干聚焦方向图。")],
        "obstacle": (
            r"同样是把 N=16 路毫米波通道合成相控阵，为什么接收端信噪比只赚了 10·lg(16) = +12 dB，而发射端主波束辐射威力（EIRP）却暴赚了 20·lg(16) = +24 dB？",
            r"细算两边的乘法因子就恍然大悟！**接收端**总入射波能量是固定的：$16$ 路有用信号同相相加让信号功率涨 $16^2 = 256$ 倍，但 $16$ 颗 LNA 各自不相关的热噪声功率也非相干加起来涨了 $16$ 倍，一除净赚 $256/16 = 16$ 倍（$+12\text{ dB}$）；而**发射端**是 $16$ 颗 PA **同时往外掏了 $16$ 份电功率**（总发射功率先 $\times 16$，即 $+12\text{ dB}$），紧接着 $16$ 颗天线又把原本散向四面八方的能量聚拢成窄 $1/16$ 的激光式定向波束（空间聚焦方向性增益再 $\times 16$，再 $+12\text{ dB}$）——两项相乘在目标方向足足暴涨 $16^2 = 256$ 倍（**$+24\text{ dB}$**）！",
        ),
        "derivation": (
            "相控阵想要把电磁波束精准指向偏角 θ，相邻阵元移相器该拧多少度？",
            [
                r"设相邻天线阵元间距为半波长 $d = \lambda / 2$（防止高角度出现虚假栅瓣 Grating Lobes）。",
                r"对与法线成夹角 $\theta$ 方向传播的远场平面波，相邻两颗天线到波前的几何路程差为 $\Delta L = d\sin\theta$。",
                r"路程差除以波长乘 $2\pi$ 即为空间天然相位差，片上移相器只需反向补偿：$\Delta\phi = \frac{2\pi}{\lambda} d\sin\theta = \pi\sin\theta$（无需任何马达机械转动，改写移相寄存器就能在纳秒内让波束横扫天空！）。",
            ],
            r"尺寸直觉锚点：在 $28\text{ GHz}$ 毫米波下自由空间波长 $\lambda \approx 10.7\text{ mm}$，半波长阵元间距仅 **$5.35\text{ mm}$**，$4\times 4 = 16$ 元天线阵只有邮票大小，完美嵌入手机边框与车载雷达模组！",
        ),
    },

    # ===================== DOMAIN 5: DIGITAL & SYSTEMS (12) =====================
    "digital.landscape": {
        "figs": [("book/figs/fig_v5_8-rtl-gds-ams-soc.svg", "图：数字芯片从 Verilog RTL 到 GDSII 光刻版图的六步物理实现闭环与混合信号 SoC 顶层协同。")],
        "obstacle": (
            r"写芯片 Verilog 代码和写普通 C 语言软件程序，最本质的思维鸿沟在哪儿？",
            r"C 语言是一行接一行排队串行执行的指令；而你写的每一行 Verilog `always` 块和赋值语句，在硅片上都会**物理生长成实实在在并排通着电的晶体管和铜导线，在每一个时钟上升沿几千万个模块同时并发翻转**！你写的不是“步骤”，你画的是“一张每秒跳动三十亿次的纳米硬件电路网”——任何一行代码都直接对应硅片面积（Area）、动态与漏电功耗（Power）以及能不能在半纳秒内跑完的最长路径速度（Performance，合称 **PPA**）！",
        ),
        "derivation": (
            "衡量一颗数字芯片竞争力的 PPA 三角互锁账本",
            [
                r"**Performance（性能 / 主频 $f_{\max}$）**：受限于两个触发器之间最慢那一条关键路径延迟 $T_{\text{clk}} \ge t_{cq} + t_{\text{comb},\max} + t_{\text{setup}}$。",
                r"**Power（功耗 $P_{\text{tot}}$）**：动态翻转耗能 $\alpha C V_{\text{DD}}^2 f$ 与静态亚阈值漏电 $V_{\text{DD}} I_{\text{leak}}$ 之和，受限于电池续航与封装散热极限。",
                r"**Area（硅片面积与成本）**：单颗裸片良率随面积指数下降、晶圆切割颗数随面积反比减少——想提速往往要插大驱动缓冲并换高漏电低阈值快管，PPA 三角永远牵一发而动全身！",
            ],
            r"物理落地自检：RTL 仿真全对只走完了万里长征第一步，必须闯过综合、布局、时钟树、绕线提参、全角 STA/IR-Drop 与 DRC/LVS 物理签核才算真正造出芯片。",
        ),
    },
    "digital.cmos-inverter-delay": {
        "figs": [("book/figs/fig_v5_1-cmos-vtc-delay.svg", "图：CMOS 互补反相器电压传输曲线（VTC）、翻转瞬间短路电流与 0.69·R_eq·C_L 充放电延迟。")],
        "obstacle": (
            r"给负载电容 $C_L$ 充电必须流过顶部 PMOS 的导通电阻 $R_p$，为什么动态功耗公式 $P_{\text{dyn}} = \alpha C_L V_{\text{DD}}^2 f$ 里居然连电阻 $R_p$ 的影子都没有？",
            r"因为无论水管（电阻 $R_p$）是粗是细，要把水桶（电容 $C_L$）灌满到水位 $V_{\text{DD}}$，电源水塔必须吐出的总电荷永远是 $Q = C_L V_{\text{DD}}$，总做功永远是 $C_L V_{\text{DD}}^2$（一半存进电容电场、一半在充电电阻上烧成热；下半拍放电时电容里存的那一半也在 NMOS 电阻上烧成热）！电阻 $R_p$ 只决定**烧得快还是烧得慢（即门延迟 $0.69 R C_L$）**，完全不改变每翻转一轮消耗的总焦耳数！",
        ),
        "derivation": (
            "推动 64 倍大电容负载时，为什么不能拿一颗小反相器硬推，而要按“Logical Effort e~3~4 倍”逐级放大级联？",
            [
                r"若拿输入电容为 $C_{\text{in}}$ 的最小反相器直接推 $64 C_{\text{in}}$ 巨型负载，单级扇出比 $h = 64$，延迟正比于 $1 + 64 = 65$ 个本征单位，慢如蜗牛！",
                r"改为串接 $N$ 级尺寸依次放大 $f = 64^{1/N}$ 倍的反相器链（例如取 $N = 3$ 级，每级尺寸放大 $f = 4$ 倍：$1\times \to 4\times \to 16\times \to 64$ 负载）。",
                r"每级只面对温和的扇出 $h = 4$，总延迟骤降为 $3 \times (1 + 4) = \mathbf{15}$ 个单位（比单级硬推快了 **$4.3$ 倍**！理论最优单级扇出比在 $3.6\sim 4$ 即 FO4 附近）。",
            ],
            r"调压调频（DVFS）自检：同时把供电 $V_{\text{DD}}$ 和频率 $f$ 降为一半，动态功耗按 $0.5^2 \times 0.5 = \mathbf{1/8}$（立减 $87.5\%$）立方暴降！",
        ),
    },
    "digital.interconnect-rc-crosstalk": {
        "figs": [("book/figs/fig_v5_2-elmore-repeater.svg", "图：分布式 RC 长金属线 L² 平方延迟爆炸、均匀插入中继器线性化与邻线反向翻转 2C_c 密勒串扰。")],
        "obstacle": (
            r"一根 4 mm 长的片上金属导线嫌太慢，往中间多插了 3 颗缓冲器（明明多经过了 3 道逻辑门！），为什么总延迟非但没变慢，反而快了一倍多？",
            r"因为裸长导线患的是**长度平方癌（$t_{\text{wire}} \propto L^2$）**：4 mm 长线的远端电容必须隔着整整 4 mm 的大电阻慢慢喂电！把 4 mm 均切成 4 小段（每段 1 mm）并插上高驱动缓冲器隔断后，**每一小段的导线延迟骤降为原来的 $(1/4)^2 = 1/16$**！4 小段加起来导线只占 $4 \times \frac{1}{16} = \frac{1}{4}$，哪怕算上缓冲器自己的几皮秒开销，总延迟也被从恐怖的抛物线硬生生掰成了平缓直线！",
        ),
        "derivation": (
            "为什么隔壁平行走线跟你“反向同时翻转”时，耦合电容会突然翻倍成 2·C_c？",
            [
                r"深亚微米金属线截面如高耸薄刀片，相邻平行线侧壁耦合电容为 $C_c$。",
                r"若隔壁线静止不动（$\Delta V_{\text{agg}} = 0$），你的线从 $0 \to +V_{\text{DD}}$ 需给 $C_c$ 充入电荷 $\Delta Q = C_c V_{\text{DD}}$。",
                r"若你的线从 $0 \to +V_{\text{DD}}$ 的同一瞬间，隔壁攻击线恰好从 $+V_{\text{DD}} \to 0$ 反向猛跳，电容两端相对压差从 $-V_{\text{DD}}$ 翻到 $+V_{\text{DD}}$（总跨度 **$2 V_{\text{DD}}$**！），你必须多掏一倍电荷 $\Delta Q = \mathbf{2 C_c} V_{\text{DD}}$，等效负载电容当场翻倍拖慢时序（导致 Setup 违例）！",
            ],
            r"版图防护自检：时钟与敏感高速线两侧伴随铺设接地屏蔽线（VSS Shielding），或跳层错开长距离平行走线，即可切断侧壁 $C_c$ 耦合。",
        ),
    },
    "digital.static-timing-analysis": {
        "figs": [("book/figs/fig_v5_3-sta-setup-hold.svg", "图：STA（Static Timing Analysis）发射/捕获双路径与下一拍 Setup、同一拍 Hold 时间窗几何对比。")],
        "obstacle": (
            r"为什么流片回来的芯片如果犯了 Setup 违例，调低主频就能凑合跑起来；一旦犯了 Hold 违例，哪怕把 1 GHz 主频降到 1 Hz 芯片照样死机报废？",
            r"看两个检查盯的是哪一拍时钟沿！**Setup 防的是数据跑太慢**，查的是“这一拍发出的新数据能不能赶在**下一拍**时钟沿之前到站”——降频拉长两拍间隔 $T_{\text{clk}}$ 自然给了慢数据充足的赶路时间；而 **Hold 防的是数据跑太快**，查的是“**同一拍**刚发令瞬间，新数据会不会顺着超短快路冲过来，把后级还没锁稳的上一拍老数据当场撞碎”——毛病出在**同一个时钟沿的那几十皮秒内**，跟下一拍隔一纳秒还是一小时半毛钱关系都没有！",
        ),
        "derivation": (
            "一正一负看透时钟偏斜 t_skew = t_cap - t_launch 对 Setup 与 Hold 的相反作用",
            [
                r"**Setup 裕量（慢角最长路）**：$\text{Slack}_{\text{setup}} = (T_{\text{clk}} + t_{\text{skew}} - t_{\text{jit}}) - (t_{cq,\max} + t_{\text{comb},\max} + t_{\text{setup}}) \ge 0$。",
                r"**Hold 裕量（快角最短路，无 $T_{\text{clk}}$！）**：$\text{Slack}_{\text{hold}} = (t_{cq,\min} + t_{\text{comb},\min}) - (t_{\text{skew}} + t_{\text{jit,h}} + t_{\text{hold}}) \ge 0$。",
                r"对比 $t_{\text{skew}}$ 前面的正负号：捕获钟晚到（$t_{\text{skew}} > 0$）给 Setup **加分**（合法借时），同时给 Hold **扣分**（晚关门易窜拍）！",
            ],
            r"签核工艺角自检：Setup 在最慢角（SS 低压极端温）最紧；Hold 在最快角（FF 高压极端温，短路径跑得飞快！）最险，修复 Hold 只需在短路径插微型延迟单元。",
        ),
    },
    "digital.clock-tree-cdc": {
        "figs": [("book/figs/fig_v5_4-cdc-metastability-fifo.svg", "图：CDC（Clock-Domain Crossing）亚稳态双稳势垒顶停滞、2-FF 同步器指数增寿与格雷码异步 FIFO。")],
        "obstacle": (
            r"单根异步信号打两拍（2-FF 同步器）能稳稳过跨时钟域，为什么 8 位并行数据总线绝对严禁“8 根线各自打两拍”传过去？",
            r"这是无数初级 RTL 工程师流片翻车的血泪头号大坑！当 8 位二进制总线从 `0111_1111` 加一跳到 `1000_0000` 时，**8 根线在同一瞬间集体翻转**！由于每根线走线差几十飞秒，异步接收时钟咔嚓一拍踩进跳变沿，有的位采到了新值、有的位还留着旧值，当场拼出一个莫须有的**鬼影假数据（如 `1101_0010`）**！多比特跨钟域必须把数据存进双口 RAM，只把**相邻永远只翻 1 位的格雷码读写指针**打两拍跨过去（异步 FIFO）！",
        ),
        "derivation": (
            "为什么多等一拍（2-FF 同步器）没消灭亚稳态，却能让芯片几百亿年不死机？",
            [
                r"异步边沿踩中第一级触发器采样禁区的概率无法归零，中招后内部锁存对卡在半高势垒顶，靠正反馈按 $\exp(+t/\tau)$ 指数滚落。",
                r"第二级触发器不隔任何组合逻辑紧贴在后，强行腾出整整一拍净恢复时间 $T_{\text{res}} = T_{\text{clk}} - t_{\text{setup}} - t_{cq}$ 让第一级彻底滚落到稳态 `0` 或 `1`。",
                r"平均无故障间隔 $\text{MTBF} = \frac{\exp(T_{\text{res}}/\tau)}{T_0 f_{\text{clk}} f_{\text{data}}}$：由于再生常数 $\tau$ 仅 $\sim 10\sim 20\text{ ps}$，一拍 $1\text{ ns}$ 包含 $50\sim 100$ 个 $\tau$，$e^{60} \approx 10^{26}$ 直接把失效率压到宇宙寿命之外！",
            ],
            r"CDC 静态检查自检：跨钟域无法靠 STA 查，流片前必须跑专用 **CDC 结构与协议形式化检查**（严禁同步前组合逻辑合流毛刺、快到慢窄脉冲必须转电平翻转握手）。",
        ),
    },
    "digital.power-integrity-ir-drop": {
        "figs": [("book/figs/fig_v5_5-pdn-irdrop-decap.svg", "图：PDN（Power Delivery Network）封装电感与网格电阻模型，以及三级去耦电容压平全频段目标阻抗 |Z_PDN(f)|。")],
        "obstacle": (
            r"我在电路板芯片脚旁边已经焊了好几颗 10 μF 的大容量陶瓷电容，为什么芯片内部千万门同时唤醒的第一纳秒，片上核心电压还是瞬间塌陷了 150 mV？",
            r"远水救不了近火！板级电容和芯片内核之间隔着几毫米长的封装引线与焊球电感 $L_{\text{pkg}}$。当电流在 $0.5\text{ ns}$ 内暴增好几安培（极高 $\mathrm{d}i/\mathrm{d}t$）时，电感反电动势 $V = L_{\text{pkg}}\frac{\mathrm{d}i}{\mathrm{d}t}$ 像一道铁闸瞬间挡死了外部电流支援！**头 $1\text{ ns}$ 内的救命电荷 100% 只能靠铺在芯片内部晶体管脚边的纳米级On-Die Decap（片上去耦电容）就近秒吐！**",
        ),
        "derivation": (
            "从最大允许电压纹波推导全频段供电目标阻抗 Z_target 与初始片上去耦电容下限",
            [
                r"给定核心电压 $V_{\text{DD}}$ 与最大允许动态压降比例 $\epsilon_v$（通常 $\le 5\%$），允许最大跌落为 $\Delta V_{\max} = \epsilon_v V_{\text{DD}}$。",
                r"在频域上，从直流直到吉赫兹开关频段，整个供电网络看出去的阻抗模值必须全程压在目标红线之下：$|Z_{\text{PDN}}(f)| \le Z_{\text{target}} = \frac{\Delta V_{\max}}{\Delta I_{\max}}$（数安培大芯片往往严苛至几毫欧！）。",
                r"在封装电感来不及供流的最初唤醒窗口 $\Delta t$ 内，片上去耦水池必须独立兜住电荷缺口：$C_{\text{decap,die}} \ge \frac{\Delta Q_{\text{burst}}}{\Delta V_{\max}}$，并留适度阻尼防止 $L_{\text{pkg}}$ 与 $C_{\text{die}}$ 在百兆赫兹发生并联反谐振尖峰！",
            ],
            r"联动时序自检：电压每跌落 $50\text{ mV}$，低压逻辑门延迟可能变慢 $8\%\sim 15\%$，现代签核必须执行**压降感知静态时序分析（IR-Drop Aware STA）**！",
        ),
    },
    "digital.memory-sram-basics": {
        "figs": [("book/figs/fig_v5_6-sram-6t-margins.svg", "图：6T SRAM 单元读不扰（PD>PG）与写得进（PG>PU）尺寸铁三角及蝴蝶曲线内切正方形 SNM。")],
        "obstacle": (
            r"读 SRAM 只是去看一眼里面存的是 0 还是 1，又没往里写新数，为什么看一眼也会把里面原本存好的 0 给误翻成 1（读干扰 Read Disturb）？",
            r"因为 6T SRAM 没有独立的只读隔离输出脚！读之前必须先把外部高大沉重的位线 `BL` 预充到满电源 $V_{\text{DD}}$；字线 `WL` 一打开访问管 `PG`，外面高高在上的位线电流就顺着 `PG` 冲进来跟底下的下拉管 `PD` 拔河，**把内部原本是 $0\text{ V}$ 的存储节点硬生生往上垫高了一截**！如果 `PD` 不够强壮、没摁住，垫高的电压一旦越过对面反相器的翻转门槛，正反馈瞬间锁死反转——看一眼就把记忆彻底篡改了！",
        ),
        "derivation": (
            "解开 6T SRAM 三种晶体管强弱排序铁律：为什么必须是 PD > PG > PU？",
            [
                r"**第一场拔河（读操作防误翻）**：位线 `1` 经访问管 `PG` 往上拽内部 `'0'` 节点，下拉管 `PD` 往地摁 $\implies$ 要摁得住，**下拉 NMOS `PD` 必须强于访问管 `PG`**（单元比 $\text{CR} > 1.5$）！",
                r"**第二场拔河（写操作要写进）**：外部写驱动把位线拉到 `'0'`，经访问管 `PG` 往下拽内部原本存 `'1'` 的节点，顶上上拉 PMOS `PU` 往上护 $\implies$ 要拽得翻，**访问管 `PG` 必须强于上拉 PMOS `PU`**！",
                r"两场拔河合二为一，锁定唯一合法强弱秩序：**下拉管 `PD`（最强） $>$ 访问管 `PG`（居中） $>$ 上拉管 `PU`（最弱）**！",
            ],
            r"大数良率自检：一颗处理器含上亿个最小尺寸 SRAM 单元，Pelgrom 阈值涨落极宽，必须满足 **$6\sigma$ 稀有事件良率**（十亿分之一失效率）及Sense Amplifier器（Sense Amp）失调预算！",
        ),
    },
    "digital.high-speed-io-channels": {
        "figs": [("site/figs/dig_channel_isi_pulse.svg", "图：PCB 铜走线高频趋肤/介质损耗滚降与单比特脉冲拖尾造成的Pre-/Post-cursor ISI。")],
        "obstacle": (
            r"直流万用表量主板上一根 20 cm 长的铜走线明明只有 0.5 Ω、畅通无阻，为什么发 28 Gb/s 数字方波过去，另一头收到的眼图却彻底闭死成一团浆糊？",
            r"因为 $28\text{ Gb/s}$ 方波的基频高达 **$14\text{ GHz}$**！在 $14\text{ GHz}$ 下电流只贴着粗糙铜箔最外层零点几微米薄皮跑（趋肤效应），更要命的是铜线周围的电路板玻璃纤维树脂分子跟着每秒翻滚上百亿次剧烈摩擦生热（介质损耗），在 $14\text{ GHz}$ 把信号幅度砍掉近九成（$-18\text{ dB}$）！高频棱角全被削平后，只宽 $35.7\text{ ps}$ 的单个窄脉冲被摊成了拖着四五拍长尾巴的烂泥坡，前面几个比特的尾巴全叠在当前比特头上（码间串扰 ISI），把眼睛彻底糊死了！",
        ),
        "derivation": (
            "用单比特 Pulse Response Cursor {h_{-1}, h_0, h_{+1}, ...} 精确算出最坏闭合眼高",
            [
                r"在线性时不变信道中，发送双极性序列 $d[n] \in \{-1, +1\}$ 时，接收端在第 $n$ 拍采样中心叠加的总电压为 $y[n] = h_0 d[n] + \sum_{k \neq 0} h_k d[n - k]$。",
                r"当我们要发 $d[n] = +1$ 时，最倒霉的历史/相邻码型是所有干扰项恰好全部取反号拖后腿（即每项都以 $-|h_k|$ 往下拽Main-cursor $h_0$）！",
                r"正负对称合算，最坏码型下残留的差分垂直内眼张开高度精确等于：$\text{Eye Height}_{\text{worst}} = 2\left(h_0 - \sum_{k \neq 0}|h_k|\right)$（一旦 $\sum_{k\neq 0}|h_k| \ge h_0$，眼图彻底闭死为 $0$）！",
            ],
            r"基频速算自检：NRZ 两电平每符号传 $1\text{ bit}$，最高交替码 `101010...` 每两比特构成一个正弦周期，故信道评估核心频点永远看**奈奎斯特基频 $f_N = R_b / 2$**（$28\text{ Gb/s}$ 看 $14\text{ GHz}$）！",
        ),
    },
    "digital.serdes-equalization": {
        "figs": [("book/figs/fig_v5_7-serdes-ctle-dfe-cdr.svg", "图：损耗信道 ISI 脉冲拖尾与 CTLE 高频提升 + DFE 无噪判决反馈联合张开闭死眼图。")],
        "obstacle": (
            r"既然信道在 14 GHz 衰减了 18 dB，我直接在接收机门口放一级在 14 GHz 放大 +18 dB 的线性高频放大器（CTLE）把频率曲线拉平不就完了吗，干嘛还要搞复杂的非线性 DFE？",
            r"因为线性放大器 **CTLE 分不清谁是信号、谁是高频热噪声和邻线高频串扰**！如果你硬让 CTLE 在 $14\text{ GHz}$ 猛拉 $+18\text{ dB}$（放大 8 倍），接收端的高频热噪声和邻道串扰也会被一视同仁地放大 8 倍，眼图还没拉开就先被噪声糊死了！而**DFE（Decision-Feedback Equalizer）**拿的是上一拍**已经拍板判干净的纯数字 `0/1`** 乘系数去精准减掉当前第一 Post-cursor尾巴 $h_{+1}$——**只砍码间串扰，一分钱高频热噪声都不放大**！",
        ),
        "derivation": (
            "高速 SerDes 均衡三剑客（TX FFE + RX CTLE + RX DFE）不可替代的黄金分工",
            [
                r"**发送端 FIR 前馈均衡（TX FFE）**：唯一在源头提前知道“下一拍要发什么”的模块，专门负责削平因果律禁止 DFE 触碰的**Pre-cursor 干扰 $h_{-1}$**（代价是受发射峰值摆幅限制会压低直流主幅度）。",
                r"**接收端CTLE（RX CTLE）**：靠源极并联 $R_S\text{-}C_S$ 造高频零点，温和补偿 $6\sim 9\text{ dB}$ 信道滚降，负责把跨越许多拍的**漫长远端拖尾**收短。",
                r"**接收端RX DFE**：$v_{\text{eq}}[n] = v_{\text{ctle}}[n] - \sum_{k=1}^M w_k \hat{d}[n-k]$，在**零高频噪声放大**下精准剃光最肥大的前几个 Post-cursor $h_{+1}, h_{+2}$（硬约束是第 1 抽头反馈环必须在 **$1\,\text{UI}$** 内跑完建立！）。",
            ],
            r"超高速演进自检：冲上 $112\text{ Gb/s}$ 时采用四电平 **PAM4**（每符号传 $2\text{ bit}$，把波特率与奈奎斯特基频折半至 $28\text{ GHz}$），常结合高速 TI-ADC + 数字 DSP 均衡与前向纠错（FEC）闭环！",
        ),
    },
    "digital.cdr-link-clocking": {
        "figs": [("book/figs/fig_v5_7-serdes-ctle-dfe-cdr.svg", "图：无伴随时钟串行流中的眼图张开与CDR（Clock and Data Recovery）采样眼中心及边沿鉴相机制。")],
        "obstacle": (
            r"PCIe 和 USB 高速线里只拉了一对传数据的差分线、压根没拉时钟线，接收芯片是怎么在每秒 280 亿次的狂流里精准对齐皮秒级眼图正中心的？",
            r"秘密全在数据自己的**`0 ↔ 1` 跳变过零沿**里！接收端的**CDR（Clock and Data Recovery）**每拍不仅在眼中心采一次数据，还专门派一个相差半拍的“边沿侦察兵”踩在两拍交界处采样：如果数据刚从 `0` 翻成 `1`，而边沿侦察兵采到的还是 `0`，说明本地时钟**跑早了**；采到了 `1` 说明**跑晚了**！负反馈环路每拍微调相位插值器，就把采样点死死钉在眼图正中央！（这也解释了为什么高速协议必须用扰码或编码**严禁连发一万个不翻转的纯 `0` 或纯 `1`**，否则没了跳变沿 CDR 就彻底瞎眼漂飞了！）",
        ),
        "derivation": (
            "万亿分之一误码率（BER = 10⁻¹²）下的双狄拉克总抖动方程 TJ = DJ + 14.07·σ_RJ",
            [
                r"把总时间不确定度拆成有界峰峰值的**确定性抖动 $\text{DJ}_{\text{pp}}$**（残余 ISI、占空比失真、周期杂散）与无界高斯分布的**随机热噪声抖动 $\sigma_{\text{RJ}}$**（来自发送 PLL 与接收 CDR 热噪声）。",
                r"高斯分布单侧尾部积分小于 $10^{-12}$ 要求留足约 $7.035\,\sigma$，左右两侧边沿合起来侵占眼宽的倍数为 $2 \times 7.035 = \mathbf{14.07\,\sigma_{\text{RJ}}}$！",
                r"因此 $1\,\text{UI}$ 眼宽铁律为：$\text{TJ}(10^{-12}) = \text{DJ}_{\text{pp}} + 14.07\,\sigma_{\text{RJ}} \le 1\,\text{UI} - t_{\text{setup+hold}}$！",
            ],
            r"带宽双面性自检：CDR 环路带宽以内的慢频漂（如SSC（扩频时钟））被 CDR 同步跟随抵消（提高**抖动容限**）；高于 CDR 带宽的快速抖动才需要靠收窄带宽滤除！",
        ),
    },
    "digital.rtl-to-gds-flow": {
        "figs": [("book/figs/fig_v5_8-rtl-gds-ams-soc.svg", "图：从逻辑综合、布局规划、时钟树、绕线寄生提取到MCMM STA/PI 与 DRC/LVS 的完整物理签核闭环。")],
        "obstacle": (
            r"综合完看时序报告明明还富余 +80 ps，为什么做完详细绕线提取寄生（SPEF）之后，突然爆出上千条 -120 ps 的严重时序违例？",
            r"因为逻辑综合阶段还没有真实版图坐标，工具只能按经验线负载模型**盲猜**每根连线有多长！等几百万颗门真正在硅片上摆开绕完十层金属迷宫后，有些跨宏模块走线被迫绕了远路（分布式 RC 延迟平方增长），还有些关键线跟高翻转总线贴着并排跑吃进了双倍密勒耦合电容 $2 C_c$——只有在提取真实 `SPEF` 寄生网表并跑完**多模式多工艺角（MMMC）物理签核 STA** 全绿之后，时序才真正算数！",
        ),
        "derivation": (
            "流片前夜发现一处小逻辑 Bug 怎么办？预先埋伏备用门（Spare Cells）与金属层改版（Metal-Only ECO）",
            [
                r"一套先进工艺全层光刻掩膜（Mask Set，共 $60\sim 80$ 层）造价高达数百万至上千万美元，其中最昂贵、制造周期最长的是底下造晶体管的基底层（FEOL）。",
                r"物理实现时预先在芯片空白处均匀撒满未激活的**备用与非门/触发器（Spare Cells，输入接地保安全）**。",
                r"万一回片发现局部状态机逻辑小瑕疵，无需重做底下几十层晶体管掩膜，只需重开顶上 1~2 层廉价金属连线掩膜（**Metal-Only ECO**）把旁边的备用门借过来改接即可，省下数百万美元和两个月流片周期！",
            ],
            r"物理三铁关自检：交付晶圆厂前必须 100% 绿灯集齐 **DRC 几何/天线零违例** + **LVS 版图网表零差异** + **全角 MMMC STA（Setup/Hold）与动态 IR/EM 签核**！",
        ),
    },
    "digital.ams-soc-verification": {
        "figs": [("book/figs/fig_v5_8-rtl-gds-ams-soc.svg", "图：数模混合 SoC 顶层SV-RNM（Real-Number Modeling）协同验证与高频跨界致命接口故障清单。")],
        "obstacle": (
            r"模拟团队的 PLL/ADC 跑 SPICE 拿了满分，数字团队的控制核跑 Verilog 仿真也 100% 通过，为什么拼成一颗 SoC 流片回来一通电却直接变砖头？",
            r"工业界超过一半的流片惨案都死在**数模交界那堵没人管的“三不管围墙”上**！数字仿真里把模拟模块当成空盒子（Stub），模拟仿真里拿理想直流电压源喂控制字——结果没人发现**模拟画的电容阵列码字 `0000` 是最高频、数字写的校准状态机却以为 `1111` 是最高频（极性反接）**，或者休眠信号 `pd_n` 低有效接反成高有效、模拟掉电悬空脚没加隔离钳位烧穿数字门！",
        ),
        "derivation": (
            "SV-RNM（Real-Number Modeling）是如何把“算几年”的全芯片混合仿真压缩到“几分钟”的？",
            [
                r"传统晶体管级 SPICE 每皮秒都要对全电路解庞大基尔霍夫非线性微分方程矩阵，跑 $1\text{ ms}$ 芯片完整上电校准序列根本跑不动。",
                r"**SV-RNM**在数字事件驱动仿真器里直接传递双精度实数浮点电压/电流/频率值（如 `real vref = 1.205; real fout = f0 + Kv * vctrl;`），只在输入事件变化或采样时钟沿才触发代数更新，完全免去连续矩阵求解！",
                r"仿真速度比 SPICE 暴增 **$1000\sim 10000$ 倍**，可在几分钟内完整跑通“上电斜坡 $\to$ 带隙/LDO 建立 $\to$ SPI 下发配置 $\to$ PLL 自动选带锁定 $\to$ ADC 校准采样 $\to$ DSP 解调闭环”，把所有极性反接、大小端颠倒、跨电源域漏电移位器与握手死锁在流片前彻底揪光！",
            ],
            r"模型可信度自检：RNM 行为模型绝不允许拍脑袋手写假参数，必须与晶体管级后仿真数据做**交叉引脚与传递函数自动对账（Model-vs-Schematic Pin & Transfer Equivalence）**！",
        ),
    },
}


def main():
    assert len(PEDAGOGY) == 72, f"Expected 72 entries in PEDAGOGY, got {len(PEDAGOGY)}"
    updated = 0
    for jf in sorted(ROOT.glob("lessons/*/*.json")):
        if jf.parent.name == "foundations":
            continue
        data = json.loads(jf.read_text(encoding="utf-8"))
        nid = data["id"]
        assert nid in PEDAGOGY, f"Missing PEDAGOGY entry for {nid}"
        spec = PEDAGOGY[nid]
        secs = data["sections"]
        assert len(secs) >= 2, f"{nid}: expected >=2 sections"

        # 1. Inject obstacle card into section 0 (opening)
        ob_q, ob_a = spec["obstacle"]
        secs[0]["obstacle"] = {"q": ob_q, "a": ob_a}

        # 2. Inject slow-motion derivation into section 1 (core model)
        d_title, d_steps, d_check = spec["derivation"]
        secs[1]["derivation"] = {
            "title": d_title,
            "steps": d_steps,
            "check": d_check,
        }

        # 3. Ensure figures exist (merge spec["figs"] without duplicating existing src)
        existing_srcs = {f["src"] for s in secs for f in (s.get("figures") or [])}
        for fsrc, fcap in spec["figs"]:
            fpath = ROOT / fsrc
            assert fpath.is_file(), f"{nid}: missing figure on disk {fsrc}"
            if fsrc not in existing_srcs:
                secs[1].setdefault("figures", []).append({"src": fsrc, "caption": fcap})
                existing_srcs.add(fsrc)

        total_figs = sum(len(s.get("figures") or []) for s in secs)
        assert total_figs >= 1, f"{nid}: still has 0 figures!"

        # Bump reading_minutes modestly to reflect expanded derivations & illustrations
        if data.get("reading_minutes", 10) < 13:
            data["reading_minutes"] = max(13, int(data.get("reading_minutes", 10)) + 3)

        jf.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        updated += 1

    print(f"OK: enriched {updated}/72 interactive lessons with 100% SVG figures + obstacle cards + slow-motion derivations.")


if __name__ == "__main__":
    main()
