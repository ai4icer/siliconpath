import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
plt.rcParams.update({'font.family':'Noto Sans CJK SC','font.size':10,'axes.linewidth':0.8,'figure.dpi':200})
ACC='#c2410c'; INK='#1c1917'; MUT='#78716c'

# Fig1 harmonic comb
fig,ax=plt.subplots(figsize=(6.2,2.6))
for n in range(55,66):
    f=n*40; h=1.0 if n==60 else 0.62/abs(n-60)**0.7
    c=ACC if n==60 else MUT
    ax.plot([f,f],[0,h],color=c,lw=2.2 if n==60 else 1.4)
ax.annotate('想要的 2400',xy=(2400,1.02),ha='center',color=ACC,fontsize=9)
ax.annotate('2360 杂散',xy=(2360,0.62),ha='center',color=MUT,fontsize=9)
ax.annotate('2440 杂散',xy=(2440,0.62),ha='center',color=MUT,fontsize=9)
ax.set_xlabel('MHz'); ax.set_ylabel('相对幅度'); ax.set_ylim(0,1.25)
ax.set_title('谐波滤波倍频：想要的载波两侧站满杂散',fontsize=11)
for s in ['top','right']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig1-comb.svg'); plt.close(fig)

# Fig2 drift vs band
fig,ax=plt.subplots(figsize=(6.2,2.4))
ax.axvspan(2400,2483.5,color='#e7e5e4')
ax.text(2441,0.82,'Wi-Fi 频段 2400–2483.5 MHz',ha='center',fontsize=9,color=INK)
ax.annotate('',xy=(2280,0.45),xytext=(2520,0.45),arrowprops=dict(arrowstyle='<->',color=ACC,lw=1.8))
ax.text(2400,0.52,'自由振荡器漂移 ±120 MHz',ha='center',color=ACC,fontsize=9)
ax.plot([2437,2437],[0.1,0.7],color=INK,lw=2)
ax.text(2437,0.14,'频道 6\n2437',ha='center',fontsize=8)
ax.set_xlim(2240,2560); ax.set_ylim(0,1); ax.set_yticks([])
ax.set_xlabel('MHz'); ax.set_title('±5% 漂移 vs 整个频段宽度',fontsize=11)
for s in ['top','right','left']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig2-drift.svg'); plt.close(fig)

# Fig3 PLL block diagram
fig,ax=plt.subplots(figsize=(6.4,2.9)); ax.set_xlim(0,10); ax.set_ylim(0,4.4); ax.axis('off')
def box(x,y,w,h,label,sub=''):
    ax.add_patch(FancyBboxPatch((x,y),w,h,boxstyle='round,pad=0.06,rounding_size=0.12',fc='white',ec=INK,lw=1.2))
    ax.text(x+w/2,y+h/2+(0.16 if sub else 0),label,ha='center',va='center',fontsize=10)
    if sub: ax.text(x+w/2,y+h/2-0.3,sub,ha='center',va='center',fontsize=8,color=MUT)
def arr(x1,y1,x2,y2,label=''):
    ax.add_patch(FancyArrowPatch((x1,y1),(x2,y2),arrowstyle='->',mutation_scale=13,color=INK,lw=1.2))
    if label: ax.text((x1+x2)/2,(y1+y2)/2+0.22,label,ha='center',fontsize=8,color=MUT)
box(0.2,2.6,1.7,0.9,'晶振','40 MHz')
box(2.6,2.6,1.6,0.9,'鉴相器','比相位')
box(4.9,2.6,1.7,0.9,'环路滤波器','平滑成 Vctrl')
box(7.3,2.6,1.7,0.9,'VCO','2.4 GHz')
box(4.9,0.5,1.7,0.9,'分频器','÷60')
arr(1.9,3.05,2.6,3.05,'f_ref')
arr(4.2,3.05,4.9,3.05,'误差')
arr(6.6,3.05,7.3,3.05)
arr(9.0,3.05,9.7,3.05,'输出')
ax.plot([9.35,9.35,6.6],[3.05,0.95,0.95],color=INK,lw=1.2)
arr(4.9,0.95,3.4,0.95,'f_div')
ax.plot([3.4,3.4],[0.95,2.6],color=INK,lw=1.2)
ax.add_patch(FancyArrowPatch((3.4,2.45),(3.4,2.6),arrowstyle='->',mutation_scale=13,color=INK))
ax.text(5,4.15,'锁相环：盯相位，驯服高频振荡器',ha='center',fontsize=11)
fig.tight_layout(); fig.savefig('figs/fig3-pll.svg'); plt.close(fig)

# Fig4 phase noise skirt + BW division
fig,ax=plt.subplots(figsize=(6.2,2.8))
f=np.logspace(3,7.3,400)
ref=-85-18*np.log10(f/1e3); ref=np.maximum(ref,-150)
vco=-55-28*np.log10(f/1e3)
out=np.where(f<1e5,ref+0, vco)  # schematic
out=np.minimum(ref,vco)+3*np.exp(-((np.log10(f)-5)**2)/0.02)
ax.semilogx(f,ref,color=MUT,lw=1.4,ls='--',label='参考（+35.6 dB 后）')
ax.semilogx(f,vco,color=MUT,lw=1.4,ls=':',label='VCO 自由运行')
ax.semilogx(f,out,color=ACC,lw=2.2,label='PLL 输出')
ax.axvline(1e5,color=INK,lw=1)
ax.text(1.15e5,-62,'环路带宽\n100 kHz',fontsize=8)
ax.text(3e3,-70,'内带：跟参考',fontsize=9,color=ACC)
ax.text(2e6,-70,'外带：靠 VCO',fontsize=9,color=ACC)
ax.set_xlabel('频偏 Δf (Hz)'); ax.set_ylabel('相位噪声 (dBc/Hz)')
ax.set_title('相位噪声裙摆与环路带宽分工（示意）',fontsize=11)
ax.legend(fontsize=8,frameon=False,loc='lower left'); ax.grid(alpha=0.25,which='both')
for s in ['top','right']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig4-noise.svg'); plt.close(fig)
print('figs done')

# Fig5 PFD+CP timing
fig,axes=plt.subplots(3,1,figsize=(6.2,3.0),sharex=True)
t=np.linspace(0,3,900)
def sq(ph): return ((t+ph)%1<0.5).astype(float)
axes[0].plot(t,sq(0),color=INK,lw=1.6); axes[0].set_ylabel('参考',fontsize=9)
axes[1].plot(t,sq(0.18),color=MUT,lw=1.6); axes[1].set_ylabel('反馈(滞后)',fontsize=9)
up=np.zeros_like(t)
for k in range(3): up[(t>=k)&(t<k+0.18)]=1
axes[2].plot(t,up,color=ACC,lw=1.8); axes[2].set_ylabel('UP 脉冲',fontsize=9)
axes[2].set_xlabel('时间（参考周期）')
for ax in axes:
    ax.set_ylim(-0.15,1.25); ax.set_yticks([])
    for s in ['top','right','left']: ax.spines[s].set_visible(False)
axes[0].set_title('PFD：相位差变成脉冲宽度',fontsize=11)
fig.tight_layout(); fig.savefig('figs/fig5-pfd.svg'); plt.close(fig)

# Fig6 Bode with zero
fig,(a1,a2)=plt.subplots(2,1,figsize=(6.2,3.4),sharex=True)
w=np.logspace(4,7.5,400); wz=2*np.pi*8e4
H=(1+1j*w/wz)/(1j*w)**2; H=H/np.abs(H[np.argmin(abs(w-2*np.pi*3e5))])
a1.semilogx(w/2/np.pi,20*np.log10(np.abs(H)),color=ACC,lw=2)
a1.axhline(0,color=MUT,lw=0.8); a1.set_ylabel('增益 dB'); a1.grid(alpha=0.25,which='both')
a2.semilogx(w/2/np.pi,np.angle(H,deg=True),color=INK,lw=2)
a2.axhline(-180,color=MUT,lw=0.8,ls='--'); a2.set_ylabel('相位 °')
a2.set_xlabel('频率 Hz'); a2.grid(alpha=0.25,which='both')
a1.set_title('串联零点把相位从 -180° 拉回来',fontsize=11)
for ax in (a1,a2):
    for s in ['top','right']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig6-bode.svg'); plt.close(fig)

# Fig7 ripple with/without C2
fig,ax=plt.subplots(figsize=(6.2,2.6))
tt=np.linspace(0,2,800); pulse=((tt%1)<0.06).astype(float)
ax.plot(tt,pulse*0.8,color=ACC,lw=1.8,label='无 C2：电阻跳变纹波')
smooth=np.convolve(pulse,np.ones(60)/60,mode='same')*2.2
ax.plot(tt,smooth,color=INK,lw=1.8,label='加 C2 后平滑')
ax.set_xlabel('时间（参考周期）'); ax.set_ylabel('Vctrl 纹波（示意）')
ax.set_title('并联小电容抑制控制电压纹波',fontsize=11)
ax.legend(fontsize=8,frameon=False)
for s in ['top','right']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig7-ripple.svg'); plt.close(fig)
print('figs5-7 done')

# Fig8 Leeson regions
fig,ax=plt.subplots(figsize=(6.2,2.8))
f=np.logspace(3,7,400)
L=-60-30*np.log10(f/1e3); L=np.where(f>3e5,-60-30*np.log10(3e2)-20*np.log10(f/3e5),L)
L=np.maximum(L,-155)
ax.semilogx(f,L,color=ACC,lw=2.2)
ax.text(2e3,-85,'1/f³ 区\n闪烁上变频',fontsize=9)
ax.text(2e5,-105,'1/f² 区',fontsize=9)
ax.text(5e6,-140,'噪声底',fontsize=9)
ax.set_xlabel('频偏 Hz'); ax.set_ylabel('相位噪声 dBc/Hz')
ax.set_title('振荡器相位噪声的三个区域（示意）',fontsize=11)
ax.grid(alpha=0.25,which='both')
for s in ['top','right']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig8-leeson.svg'); plt.close(fig)

# Fig9 fractional-N averaging
fig,ax=plt.subplots(figsize=(6.2,2.6))
seq=[60,60,60,60,61]*4
ax.step(range(len(seq)),seq,where='mid',color=ACC,lw=2)
ax.axhline(60.2,color=INK,ls='--',lw=1.2)
ax.text(19,60.23,'平均 60.2',ha='right',fontsize=9)
ax.set_ylim(59.7,61.4); ax.set_yticks([60,61])
ax.set_xlabel('参考周期'); ax.set_ylabel('瞬时分频比')
ax.set_title('小数分频：60 与 61 交替，平均出小数',fontsize=11)
for s in ['top','right']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig9-fracn.svg'); plt.close(fig)

# Fig10 DCO cap array
fig,ax=plt.subplots(figsize=(6.2,2.6))
codes=np.arange(0,64); freq=2.4e3-2.5*codes+np.random.default_rng(1).normal(0,0.35,64)
ax.plot(codes,freq,'o-',ms=3,color=ACC,lw=1.4)
ax.set_xlabel('电容阵列控制字'); ax.set_ylabel('频率 MHz')
ax.set_title('DCO：控制字阶梯调频（示意）',fontsize=11)
ax.grid(alpha=0.25)
for s in ['top','right']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig10-dco.svg'); plt.close(fig)

# Fig11 injection locking range
fig,ax=plt.subplots(figsize=(6.2,2.6))
df=np.linspace(-60,60,400); lock=25
phase=np.where(np.abs(df)<lock,np.arcsin(df/lock)*180/np.pi,np.nan)
ax.plot(df,phase,color=ACC,lw=2.2)
ax.axvspan(-lock,lock,color='#e7e5e4')
ax.text(0,55,'锁定区',ha='center',fontsize=9)
ax.set_xlabel('注入频率偏移 MHz'); ax.set_ylabel('稳态相位差 °')
ax.set_title('注入锁定范围（Adler 直觉，示意）',fontsize=11)
ax.grid(alpha=0.25)
for s in ['top','right']: ax.spines[s].set_visible(False)
fig.tight_layout(); fig.savefig('figs/fig11-injection.svg'); plt.close(fig)
print('figs8-11 done')
