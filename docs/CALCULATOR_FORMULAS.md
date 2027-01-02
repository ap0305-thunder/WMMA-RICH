# RICH calculator — formulas of the main results

> Extracted 2026-11-27 from `notebooks/calculator.nb` and from the packages it loads (`src/physicsGeneral.wl`, `src/RICH.wl`, `src/inputDataForRICH.wl`). Cell numbers are positions in the list of heading, text and input cells, as in `docs/CALCULATOR_MAP.md`; they change when the notebook is edited. They refer to the notebook of 2026-11-27: the model cell added on 2026-11-28 before the `useChromaticRatioOne` switch (§7.1) moves every later cell up by one, and the CONTROL PANEL cells added on 2026-11-29 (a Title and its cell between SETUP and the CALCULATOR BODY, and a cell at the start of the body) move every cell of the body up by three. Since then the switches named here (`useChromaticRatioOne`, `useChromaticRatioOneForRICH2`, `pMinTargetSignificance`, `experimentTags`, `numSim`, `yieldInputsLinked`, …) and the typed inputs ($t_{\rm BCO}$, $I_{D,\rm ref}$, $o_{\rm ref}$, $d_{\rm ref}$, $f$, $d$, $F_D$, $\Delta t$, $R_t$, $F_L$, $\sigma_{\rm foc}$, $k$, $N_\sigma$, numSteps, $\gamma_{\max}$) can also be set in the control panel (`src/calculatorPanel.wl`): the cells read them with `RICHCalculatorOption[key, written value]` and `RICHCalculatorInput[name, written value]`, which return the panel value when "use panel values" is ticked, and the values used are written next to the exported results.
>
> **Checked.** The closed forms of §6 reproduce, to the printed precision, every saved result of the five active experiments in the last run (`notebooks/allOutputShrt--D261029T183940--….xlsx`): background and dark counts in the ring, signal, the three significances, the 5σ separation limits and the π/K/p threshold momenta. The check is `tools/calculator-formulas/check_formulas.wl` (plain numbers, no package needed); §8 lists the values.

## 1. What the calculator computes

For one experiment tag (e.g. `R1L-upg2`) the chain is:

```mermaid
flowchart LR
  IN["21 inputs<br/>experimentTable (cell 212)"] --> SET["doSetExperiment (167)<br/>θ∞, σ₁, intensities"]
  SET --> CALC["doCalcExperiment (169)<br/>S∞, ring R∞, band W, area A∞,<br/>B∞, D∞, occupancies, p_max"]
  CALC --> SIG["doCalcSignificance (172)<br/>S(γ), A(γ), B(γ), D(γ), Z₁…Z₆"]
  SIG --> SCAN["sbnScan / loop (175, 183)<br/>37 γ values per particle"]
  SCAN --> PMIN["momentumThresholdFromScan (215)<br/>p_min(π, K, p) at Z₅ = 5"]
```

The main results in the output row are: the expected background and dark counts in the ring search band, the signal photon count, the significances `s/[b+n]`, `s/Sqrt[b+n]` and the Asimov significance at γ → ∞, the 5σ π/K and K/p separation limits, and the momenta at which π, K and p reach Z₅ = 5.

## 2. Notation

| Symbol | Meaning | Code name (cell) | Unit used here |
|---|---|---|---|
| $n$ | radiator refractive index, weighted by the detected spectrum | `theRfrInd`, `radRefractiveIndexRef…` (141, 144) | – |
| $f,\ f_{\rm ref}$ | effective focal length, and the one of the reference background | `theFocLen`, `theFocLenRef`, `effFocalLengthRef…` | mm |
| $d,\ d_{\rm ref}$ | pixel size, and the pixel size of the reference occupancy | `thePixLinSiz`, `pixLinSizeRef…` | mm |
| $\theta_\infty$ | Cherenkov angle at β = 1 | `thetaChrAsympt` | rad |
| $\boldsymbol\sigma_1=(\sigma_{\rm chr},\sigma_{\rm foc},\sigma_{\rm pix})$, $\sigma_1$ | single-photon resolution: chromatic, focusing/emission, pixel; $\sigma_1=\lvert\boldsymbol\sigma_1\rvert$ | `sigmaSnglPhAsympt…`, `sumInQuadr` (119) | rad |
| $N_\infty$ | photons per ring at β = 1, all photons (raw) | `theNumPhoAsympt`, `numPhoUpg…` (119) | – |
| $\sigma_{\rm ring}$ | ring-angle resolution | `sigmaChrRngAsympt…` (119) | rad |
| $k$ | half-width of the search band in units of $\sigma_1$ (2.5) | `theScaleFactorBandRadius`, `bandRadiusChrScaleFactRef` (146) | – |
| $t_{\rm BCO}$ | bunch-crossing time (25 ns) | `theTimeBinBCORef` (138) | ns |
| $\Delta t$ | hardware time gate | `theTimBin`, `timeBin` | ns |
| $F_L$ | luminosity scale factor | `theFctLum` | – |
| $F_D$ | dark-count scale factor | `theFctDNI` | – |
| $R_t$ | background rejection from timing in the reconstruction | `theScaleFactorRejectBackFromTimingInReco` | – |
| $o_{\rm ref}$ | reference apparent (binary) occupancy per pixel per BCO: max for L, average for H | `occupancy…FakeRawInPixelInTimeBinRef…` (141, 144) | – |
| $I_{D,\rm ref}$ | reference dark-count rate: 100 Hz/mm² (PMT, MCP) or 100 kHz/mm² (SiPM, MPPC) | `intensityDarkNois…Ref` (138) | mm⁻² ns⁻¹ |
| $m,\ p,\ \beta,\ \gamma$ | particle mass, momentum, velocity, Lorentz factor; $p=m\beta\gamma$ | `toMass`, `momentumFromMassAndBeta` | GeV |
| $Z^{\star}$ | target significance for the thresholds (5) | `pMinTargetSignificance` (174) | – |

Angles are in rad in all formulas; the code works in mrad and converts with `mmToMRad`/`mRadToMm` (cell 111): $R = f\,\theta$.

## 3. Inputs and reference values

**Single-photon resolution and photon number** (cell 119, values typed in, "my numbers"; since 2026-11-28 $N_\infty$ and $\sigma_{\rm chr}$ are replaced by the stored `calcRICHYield` results, observation 2):

$$\sigma_1=\sqrt{\sigma_{\rm chr}^2+\sigma_{\rm foc}^2+\sigma_{\rm pix}^2},\qquad \sigma_{\rm pix}=\frac{d}{f\sqrt{12}},\qquad \sigma_{\rm ring}=\frac{\sigma_1}{\sqrt{N_\infty}} .$$

For the upgrade-2 tags $\sigma_{\rm pix}$ is computed with `pixelSizeErrInMRad[d,f]`; for upgrade 1 it is typed in (0.47, 0.20, 0.40 mrad, equal to $d/(f\sqrt{12})$ within 1 %). Since 2026-11-29 `doSetExperiment` computes $\sigma_{\rm pix}=d/(f\sqrt{12})$ for every tag from its own $d$ and $f$, so the typed third component is no longer used, and it rescales the typed $\sigma_{\rm ring}$ by the same change of $\sigma_1$ (it stays $\sigma_1/\sqrt{N_\infty}$). The refractive indices are linked like $N_\infty$ and $\sigma_{\rm chr}$ to the `calcRICHYield` result refrIndex[wavLenMedian], from which they were typed (equal within $10^{-8}$; LAPPD keeps the typed value).

**Physics background** (cells 141, 144). The reference is the apparent occupancy of Run 3, converted to the true mean number of hits per pixel (binary readout, cell 160) and to a rate per unit area:

$$\mu_{\rm ref}=-\ln(1-o_{\rm ref}),\qquad I_{B,\rm ref}=\frac{\mu_{\rm ref}}{d_{\rm ref}^2\,t_{\rm BCO}} .$$

**Dark counts:** $I_{D,\rm ref}$ is a constant per unit area and time (cell 138).

The 21 inputs of an experiment (cell 212; 43 tags are defined, §8.1) are $f,\ f_{\rm ref},\ d,\ F_L,\ \Delta t,\ F_D$, a factor `theFctOthers` (not used in the calculation), $I_{D,\rm ref},\ I_{B,\rm ref},\ n,\ \boldsymbol\sigma_1,\ N_\infty,\ \sigma_{\rm ring},\ R_t$, the photodetector-area geometry (zero for the active tags), $k$, the sensor, the radiator tag and the L/H tag.

## 4. Stage formulas

### 4.1 `doSetExperiment` (cell 167)

$$I_B = F_L\Big(\frac{f_{\rm ref}}{f}\Big)^{2} I_{B,\rm ref},\qquad I_D=F_D\,I_{D,\rm ref},$$

$$\theta_\infty=\arccos\frac1n,\qquad \gamma_{\rm thr}=\frac{n}{\sqrt{n^2-1}},\qquad \theta_{\rm pix}=\frac{d}{f}.$$

The physics background is taken as constant per unit solid angle (hence $(f_{\rm ref}/f)^2$ per unit area), the dark counts as constant per unit area.

### 4.2 `doCalcExperiment` (cell 169): the ring at γ → ∞

Signal in the band $\pm k\sigma_1$ (`numChrPhoInGaussBandAsympt`):

$$S_\infty=N_\infty\,\mathrm{erf}\!\Big(\frac{k}{\sqrt2}\Big)\qquad(\mathrm{erf}(2.5/\sqrt2)=0.9876).$$

Ring radius, band width and band area (`fiducialAreaOfTheRing`, cell 100):

$$R_\infty=f\,\theta_\infty,\qquad W=2k\,\sigma_1\ (\text{rad}),\qquad
A(R,w)=\pi\Big[\big(R+\tfrac w2\big)^2-\big(R-\tfrac w2\big)^2\Big]=2\pi R\,w\quad(R>w/2),$$

and $A=\pi(R+w/2)^2$ (a disc) when $R<w/2$. So $A_\infty=A(R_\infty,fW)=4\pi k\,f^2\,\theta_\infty\,\sigma_1$.

True counts per pixel, in the BCO and in the time gate:

$$\mu_{B}^{\rm pix,BCO}=I_B\,d^2\,t_{\rm BCO},\qquad \mu_{D}^{\rm pix,BCO}=I_D\,d^2\,t_{\rm BCO},\qquad
\mu_{B}^{\rm pix,gate}=\frac{I_B\,d^2\,t_{\rm BCO}}{R_t},\qquad \mu_{D}^{\rm pix,gate}=I_D\,d^2\,\Delta t .$$

The physics background is time-correlated with the event, so the gate does not reduce it; only the reconstruction does, by $R_t$. The dark counts are uniform in time and scale with $\Delta t$ (code: $t_{\rm BCO}/s_t$, $s_t=t_{\rm BCO}/\Delta t$).

Counts in the ring band (`bckInRingAsymptInGatTimTruCnt`, `dniInRingAsymptInGatTimTruCnt`):

$$B_\infty=\mu_B^{\rm pix,gate}\,\frac{A_\infty}{d^2}=\frac{I_B\,A_\infty\,t_{\rm BCO}}{R_t},\qquad
D_\infty=\mu_D^{\rm pix,gate}\,\frac{A_\infty}{d^2}=I_D\,A_\infty\,\Delta t,\qquad T_\infty=B_\infty+D_\infty .$$

Apparent occupancies (binary readout, cell 160): $o=1-e^{-\mu}$, for $\mu_B$, $\mu_D$ and $\mu_B+\mu_D$, in the BCO and in the gate.

The 5σ separation limit between masses $m_i<m_j$ (small-angle approximation):

$$p_{\max}(i,j)=\sqrt{\frac{\lvert m_j-m_i\rvert\,\frac{m_i+m_j}{2}}{n^2\,N_\sigma\,\sigma_{\rm ring}\,\theta_\infty}}=\sqrt{\frac{m_j^2-m_i^2}{2\,n^2\,N_\sigma\,\sigma_{\rm ring}\,\theta_\infty}},\qquad N_\sigma=5 .$$

It follows from $\theta_i-\theta_j\simeq (m_j^2-m_i^2)/(2\,n\,p^2\,\theta_\infty)$ set equal to $N_\sigma\sigma_{\rm ring}$ (the code has $n^2$ where the derivation gives $n$: a 0.07 % effect on $p_{\max}$).

### 4.3 `doCalcSignificance` (cell 172): the ring at γ

$$\beta=\sqrt{1-\frac1{\gamma^2}},\qquad \theta(\gamma)=\arccos\frac1{n\beta},\qquad
N_{\rm rel}(\gamma)=\frac{\sin^2\theta}{\sin^2\theta_\infty}=\frac{1-\frac{1}{n^2\beta^2}}{1-\frac1{n^2}}$$

(`thisThetaChr`, `thisNumRelChr`, `numRelPho`: `src/RICH.wl`, `src/physicsGeneral.wl`).

$$S(\gamma)=N_\infty\,N_{\rm rel}(\gamma)\,\mathrm{erf}\!\Big(\frac{k}{\sqrt2}\Big),\qquad
A(\gamma)=A\big(f\theta(\gamma),\ r(\gamma)\,fW\big),$$

$$B(\gamma)=B_\infty\frac{A(\gamma)}{A_\infty},\qquad D(\gamma)=D_\infty\frac{A(\gamma)}{A_\infty},\qquad T(\gamma)=B(\gamma)+D(\gamma).$$

$r(\gamma)$ is the growth of the single-photon resolution with γ (chromatic model, §7). It is 1 in the saved run of 29 October and in §8 (`useChromaticRatioOne=True` at that time); since 2026-11-28 the switch is `False` and $r(\gamma)$ comes from the chromatic model of §7.1 for the RICH1 tags; the RICH2 tags keep $r=1$ for now (`useChromaticRatioOneForRICH2=True`). The band widens with $r$, so the fraction of signal photons inside it stays $\mathrm{erf}(k/\sqrt2)$; until 2026-11-28 the code had $\mathrm{erf}(rk/\sqrt2)$ (observation 1, now fixed).

The six significances (`sbn1`…`sbn6`), with $S=S(\gamma)$, $T=T(\gamma)$:

$$Z_1=\frac{S}{T},\quad Z_2=\frac{S}{\sqrt T},\quad Z_3=Z_4=\frac{S}{\sqrt{S+T}},\quad
Z_5=\sqrt{2\Big[(S+T)\ln\Big(1+\frac ST\Big)-S\Big]},\quad Z_6=\frac{S^2}{(S+T)^{3/2}} .$$

$Z_5$ is the Asimov significance, the one used for the thresholds. $Z_3=Z_4$ because the variance of the background is set equal to its mean.

### 4.4 Scans and thresholds (cells 152, 175, 215, 216)

The scan uses 36 values of γ at which the photon yield is a fixed fraction of its asymptotic value, $N_{\rm rel}(\gamma_j)=\nu_j=j/37$ ($j=1\dots36$, `numSteps=37`), plus $\gamma_{\max}=10^7-1$:

$$\gamma_j=\sqrt{\frac{n^2-\nu_j(n^2-1)}{(1-\nu_j)(n^2-1)}}\quad(\text{rounded to }0.1),\qquad p_j=m\sqrt{\gamma_j^2-1}=\frac{p_{\rm thr}}{\sqrt{1-\nu_j}} .$$

`momentumThresholdFromScan` interpolates the pairs $\lbrace Z_5(p_j),\,p_j\rbrace$ (cubic `Interpolation`) and returns $p_{\min}=p(Z_5=Z^{\star})$, $Z^{\star}=5$. It gives "N/A" when $Z^{\star}$ is outside the scanned range, i.e. when $Z_5(\gamma_{\max})<5$, or when $p_{\min}>1000$ GeV/c.

## 5. Photon yield (`calcRICHYield`, `src/RICH.wl`)

This is the stage that the photon numbers come from. Per unit radiator length, for β = 1 and photon energy $E$ in the sensor window:

$$\frac{dN}{dE\,dL}=\frac{\alpha}{\hbar c}\,\varepsilon_{\rm c}\,\Big(1-\frac{1}{n^2(E)}\Big)\,\eta(E)\,R_{\rm mir}^2(E),\qquad \frac{\alpha}{\hbar c}=370\ \mathrm{cm^{-1}\,eV^{-1}}$$

(`fE`; `theChrYieldConstant=37000` m⁻¹eV⁻¹). $\varepsilon_{\rm c}$ is the product of the constant efficiencies (`totEff`: front end, collection, quartz-window interfaces, …), $R_{\rm mir}$ the mirror reflectivity (two reflections) and $\eta$ the photon detection efficiency (PDE) of the sensor. Then

$$N_{\rm det}=L\int_{E_{\min}}^{E_{\max}}\frac{dN}{dE\,dL}\,dE,\qquad N_0=\frac{N_{\rm det}}{L\,\sin^2\theta(\bar\lambda)} .$$

The chromatic error comes from the angle spread of photons sampled from this spectrum (`chrUncertainty`).

In the calculator, $N_\infty$ and $\sigma_{\rm chr}$ of each tag were computed once with this function and typed in cell 119 (38.5, 26.3, 33.0, 51.4 photons; 0.69, 0.27, 0.36 mrad). Since 2026-11-28 the results are stored in `output/richYieldCache` and linked into the experiments (observation 2). `doSetExperiment` also appends `allDetectorResults[cherenkovTag]` to the output row.

## 6. Global, parametrized formulas

Everything in §4 depends on the momentum only through β, so it is convenient to write it in terms of

$$p_{\rm thr}=\frac{m}{\sqrt{n^2-1}},\qquad u(p)=\frac{\sin\theta(p)}{\sin\theta_\infty}=\sqrt{1-\frac{p_{\rm thr}^2}{p^2}}\ \ (=\sqrt{N_{\rm rel}}),\qquad \frac{\theta(p)}{\theta_\infty}\simeq u(p).$$

### 6.1 Asymptotic signal and background

$$S_\infty=\mathrm{erf}\!\Big(\frac{k}{\sqrt2}\Big)\,N_\infty,$$

$$T_\infty=B_\infty+D_\infty=4\pi k\,\sigma_1\,\theta_\infty\left[\frac{F_L\,f_{\rm ref}^2}{d_{\rm ref}^2}\,\frac{-\ln(1-o_{\rm ref})}{R_t}\ +\ F_D\,I_{D,\rm ref}\,f^2\,\Delta t\right].$$

The physics-background term does not depend on $f$ or $d$. It is the number of reference pixels covering the search band, $A_\infty(f_{\rm ref})/d_{\rm ref}^2$, times the true reference occupancy, times $F_L/R_t$. The dark-count term grows with $f^2$ and with the gate. Both grow linearly with $\sigma_1$ and with $k$, through the band width.

### 6.2 Signal, background and significance versus momentum (r = 1)

With $r=1$, as in the saved run (the chromatic model of §7.1 multiplies $T(p)$ by $r(\gamma)$):

$$S(p)=S_\infty\,u^2,\qquad T(p)=T_\infty\,\frac{\theta(p)}{\theta_\infty}\simeq T_\infty\,u\qquad\big(\text{annulus: }u\gtrsim k\sigma_1/\theta_\infty\big),$$

$$\boxed{\quad Z_5(p)=\sqrt{2\Big[\big(S_\infty u^2+T_\infty u\big)\ln\Big(1+\frac{S_\infty}{T_\infty}\,u\Big)-S_\infty u^2\Big]},\qquad u=\sqrt{1-\frac{m^2}{(n^2-1)\,p^2}}\quad}$$

Limits: background-dominated ($S\ll T$), $Z_5\simeq Z_2=(S_\infty/\sqrt{T_\infty})\,u^{3/2}$; signal-dominated ($S\gg T$), $Z_5\simeq\sqrt{2S\,[\ln(S/T)-1]}$.

### 6.3 Threshold momenta

With $u^{\star}$ the root of $Z_5(u^{\star})=Z^{\star}$:

$$\boxed{\quad p_{\min}(m)=\frac{p_{\rm thr}(m)}{\sqrt{1-u^{\star 2}}}=\frac{m}{\sqrt{(n^2-1)\,(1-u^{\star 2})}}\quad}$$

$u^{\star}$ depends on $(S_\infty,T_\infty,Z^{\star})$ only, not on the particle: **the three thresholds are proportional to the masses**, $p_{\min}^K/p_{\min}^\pi=m_K/m_\pi=3.54$ and $p_{\min}^p/p_{\min}^\pi=m_p/m_\pi=6.72$. This holds exactly, since $S$ and $T$ depend on $p$ only through $\beta\gamma=p/m$. A threshold exists only if $Z_5(u=1)=Z_5(S_\infty,T_\infty)\ge Z^{\star}$.

### 6.4 Separation limit

$$p_{\max}(i,j)=\sqrt{\frac{(m_j^2-m_i^2)\sqrt{N_\infty}}{2\,n^2\,N_\sigma\,\sigma_1\,\theta_\infty}} .$$

## 7. Momentum dependence of the resolution at low momentum

Near the Cherenkov threshold the single-photon resolution is no longer the asymptotic $\sigma_1$. The notebook foresees only the chromatic part of this growth (option, on since 2026-11-28). The track curvature in the magnetic field and the multiple scattering also grow as $1/p$ and must be included; the notebook has neither (notes added 2026-11-27 in cells 119 and 172 and in the `useChromaticRatioOne` cell).

### 7.1 Chromatic term (option, on since 2026-11-28)

Since 2026-11-28 `useChromaticRatioOne=False`, so `doCalcSignificance` uses the chromatic ratio. The model is now defined in the calculator body, in a new cell just before the switch (section `modelChromaEvolutionWithGamma`), so it is evaluated before `doCalcAllExperiment` and Evaluate Notebook works. The fit $c(\beta)$ of the chromatic term was obtained in the CHROMATICA section (UNFINISHED) for RICH1 with the MPPC HPK correction, and is stored as `theChromaFitParameters`: $a=2.0051\times10^{-4}$ mrad, $b=0.2458$ mrad, $c_0=0.9985$, so that $c(1)\simeq0.38$ mrad. Only the ratio $c(\gamma)/c(\gamma_{\max})$ enters, and it does not depend on the correction factor. The CHROMATICA cells, a long chain of integrals, are needed only to redo the fit: their model cell prints the new parameters and, when evaluated, redefines the model with them. The model uses the resolution of the experiment being computed, `chromaSigmaVector[]`, read from `currentExperiment` (observation 1). The fit is the RICH1 one, and $c_0$ lies below the RICH2 threshold ($\beta=0.99955$), so it does not describe RICH2. A second, temporary flag, `useChromaticRatioOneForRICH2=True` (in the `useChromaticRatioOne` cell), therefore keeps $r=1$ for the RICH2 tags (names starting with `R2`) until a RICH2 fit exists. Since 2027-01-01 the fit is chosen for each experiment: CHROMATICA saves it in the output folder (`chroma-evolution-fit-<tag>-<detector>-<sensor>.wl`) and `doCalcAllExperiment` reads it (`setChromaFit`); only an experiment without a saved fit uses the parameters above (RICH1) or $r=1$ (RICH2). The fit no longer needs the long cells of CHROMATICA: `makeChromaFit[tag]` (calculator body) makes and saves it with the sensor of the experiment, from a direct sum over the wavelength (`chromaFitPoints`, less than 1 s); the switch `makeAllChromaFits` (off) does it for all the chosen experiments before the calculation. Only the chromatic term of $\boldsymbol\sigma_1$ is scaled:

$$c(\gamma)=b+\frac{a}{\beta(\gamma)-c_0},\qquad
\sigma_{1}(\gamma)=\sqrt{\Big(\frac{c(\gamma)}{c(\gamma_{\max})}\sigma_{\rm chr}\Big)^2+\sigma_{\rm foc}^2+\sigma_{\rm pix}^2},\qquad
r(\gamma)=\frac{\sigma_1(\gamma)}{\sigma_1(\gamma=9999)} .$$

The band then widens with $r$ ($A\propto r$, so $T\propto r$), while the fraction of signal photons inside it stays $\mathrm{erf}(k/\sqrt2)$ (observation 1, fixed).

### 7.2 Track curvature in the magnetic field and multiple scattering

Both change the track direction while it crosses the radiator. Each photon's angle is defined by the direction at its emission point, but the reconstruction uses one direction per track.

- **Curvature:** a track of momentum $p$ crossing a radiator of length $L$ in a field $B_\perp$ turns by $\Delta\varphi\simeq 0.3\,B_\perp[\mathrm T]\,L[\mathrm m]/p[\mathrm{GeV}/c]$. With the mean direction as reference, and averaging the projection $\cos\phi$ over the ring, the per-photon term is $\sigma_{B,1}\simeq\Delta\varphi/\sqrt{24}$. If the entrance direction is used instead, the ring is also shifted by $\Delta\varphi/2$; such a shift averages out in the angle of a complete ring (below).
- **Multiple scattering:** $\theta_0=\dfrac{13.6\ \mathrm{MeV}}{\beta c p}\sqrt{x/X_0}\,\big[1+0.038\ln(x/X_0\beta^2)\big]$ (PDG, Highland). Inside the radiator the direction is a random walk; with the mean direction as reference the per-photon term is $\sigma_{\mathrm{MS},1}\simeq\theta_0(x_{\rm rad})/\sqrt6$. Scattering upstream of the radiator moves the whole ring and enters the track-direction error $\sigma_{\rm track}(p)$.

**Track-direction error and ring shifts.** An error $(\delta_x,\delta_y)$ on the track direction ($\sigma_{\rm track}$ per projected plane) moves the expected ring as a whole. A photon at azimuth $\phi$ is seen at $\theta'\simeq\theta-(\delta_x\cos\phi+\delta_y\sin\phi)+\frac{\delta^2}{2\theta}\sin^2(\phi-\phi_\delta)$. On a complete, uniformly populated ring the first-order terms cancel in the mean, and the ring angle does not change. What remains:

- the statistical imbalance of the $N$ photons: the means $\bar C,\bar S$ of $\cos\phi,\sin\phi$ have variance $1/(2N)$, which adds $\sigma_{\rm track}^2/N$, as for a per-photon term;
- a second-order bias $\delta^2/(4\theta)$, negligible ($4\times10^{-4}$ mrad for $\delta=0.3$ mrad, $\theta=51$ mrad);
- a coherent term $\sigma_{\rm track}^2(\bar C^2+\bar S^2)$ only for incomplete or non-uniform rings (acceptance edges, gaps, mirror boundaries).

The search band is different: each photon is displaced by $\delta_x\cos\phi+\delta_y\sin\phi$ (variance $\sigma_{\rm track}^2$ at every azimuth), so the track error widens the band even when it averages out in the ring angle. A Monte Carlo check (40 photons, $\sigma_1=0.5$, $\sigma_{\rm track}=0.3$ mrad) gives 0.093 mrad for a full ring (formula 0.092) and 0.208 mrad for a half ring (formula 0.212).

With all terms:

$$\sigma_1^2(p)=\Big(\frac{c(\gamma)}{c(\gamma_{\max})}\sigma_{\rm chr}\Big)^2+\sigma_{\rm foc}^2+\sigma_{\rm pix}^2+\sigma_{B,1}^2(p)+\sigma_{\mathrm{MS},1}^2(p),\qquad
\sigma_{\rm ring}^2(p)=\frac{\sigma_1^2(p)+\sigma_{\rm track}^2(p)}{N(p)}+\sigma_{\rm track}^2(p)\big(\bar C^2+\bar S^2\big),$$

with $\bar C=\bar S=0$ for a complete ring, and a search band of half-width $k\sqrt{\sigma_1^2+\sigma_{\rm track}^2}$. Both low-momentum terms widen the band, so $T(p)$ grows and the thresholds increase.

Illustrative values: at $p=5$ GeV/$c$, $B_\perp L=0.01$ T·m gives $\sigma_{B,1}=0.12$ mrad, and $x/X_0=3\%$ gives $\theta_0=0.41$ mrad and $\sigma_{\mathrm{MS},1}=0.17$ mrad. For R1L-upg2 ($\sigma_{\rm chr}=0.36$ mrad) $\sigma_1$ would grow from 0.516 to 0.555 mrad; both terms double when $p$ halves. The real field integral and material budget of each configuration are needed. Functions: `magneticBendingAngle`, `curvatureResolution`, `multipleScatteringAngle`, `multipleScatteringResolution`, `singlePhotonResolutionFull`, `ringResolutionFull`, `searchBandHalfWidthFull` in `CalculatorFormulas.wl` (report eqs. 7.2–7.6).

## 8. Values of the experiment tags

All values in this section have $r=1$, as in the saved run (`useChromaticRatioOne=True` at that time).

Inputs (cells 119, 138–146, 211, 212):

| tag | $n$ | $f$ (mm) | $d$ (mm) | $o_{\rm ref}$ ($d_{\rm ref}$) | $F_L$ | $\Delta t$ (ns) | $R_t$ | $F_D I_{D,\rm ref}$ | $\sigma_{\rm chr},\sigma_{\rm foc},\sigma_{\rm pix}$ (mrad) | $N_\infty$ |
|---|---|---|---|---|---|---|---|---|---|---|
| R1L-upg1 | 1.0013103 | 1825 | 3 | 0.30 (3) | 1 | 25 | 1 | 100 Hz/mm² | 0.69, 0.22, 0.47 | 38.5 |
| R1H-upg1 | 1.0013103 | 1825 | 3 | 0.06 (3) | 1 | 25 | 1 | 100 Hz/mm² | 0.69, 0.36, 0.47 | 38.5 |
| R2L-upg1 | 1.0004468 | 4300 | 3 | 0.10 (3) | 1 | 25 | 1 | 100 Hz/mm² | 0.27, 0.18, 0.20 | 26.3 |
| R2H-upg1 | 1.0004468 | 4300 | 6 | 0.02 (6) | 1 | 25 | 1 | 100 Hz/mm² | 0.27, 0.18, 0.40 | 33.0 |
| R1L-upg2 | 1.0012824 | 1825 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, 0.19, 0.316 | 51.4 |

Derived with the formulas of §4 and §6:

| tag | $\sigma_1$ (mrad) | $fW$ (mm) | $R_\infty$ (mm) | $A_\infty$ (mm²) | $S_\infty$ | $B_\infty$ | $D_\infty$ | $Z_5(\infty)$ | $u^{\star}$ | $p_{\rm thr}^{\pi}$ | $p_{\min}$ π / K / p (GeV/c) | $p_{\max}$ πK / Kp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| R1L-upg1 | 0.863 | 7.88 | 93.4 | 4622 | 38.02 | 183.17 | 0.012 | 2.72 | – | 2.73 | N/A | 56.0 / 94.4 |
| R1H-upg1 | 0.909 | 8.30 | 93.4 | 4867 | 38.02 | 33.46 | 0.012 | 5.70 | 0.910 | 2.73 | 6.59 / 23.3 / 44.3 | 54.6 / 92.0 |
| R2L-upg1 | 0.381 | 8.20 | 128.5 | 6618 | 25.97 | 77.47 | 0.017 | 2.81 | – | 4.67 | N/A | 100.4 / 169.2 |
| R2H-upg1 | 0.515 | 11.07 | 128.5 | 8942 | 32.59 | 5.02 | 0.022 | 9.28 | 0.616 | 4.67 | 5.93 / 20.97 / 39.85 | 91.4 / 154.1 |
| R1L-upg2 | 0.516 | 4.70 | 92.4 | 2730 | 50.76 | 54.10 | 5.69 | 5.86 | 0.893 | 2.76 | 6.13 / 21.68 / 41.20 | 78.4 / 132.1 |

The saved run gives the same values rounded (`pMin` 6.6/23.3/44.3, 5.9/21.0/39.9, 6.1/21.7/41.2; `pMaxSep` 55/92, 91/154, 78/132, …). The exact root of §6.3 and the 37-point interpolation of the notebook differ by less than 0.01 GeV/c. R1L-upg1 and R2L-upg1 never reach $Z_5=5$, because their background at the maximum reference occupancy is 4.8 and 3.0 times the signal.

### 8.1 All experiment tags

`experimentTable` (until 2026-12-01 `experimentSwitchCasesHeld`, positional lists) defines 43 tags. `experimentTags` (cell 219) computes only the five above: the others are commented out there, and the two LAPPD tags are marked "BROKEN". The tables below list all 43, active tags in bold; the inputs were evaluated from the input cells of the notebook (cells 82–162 and 212), the results are the closed forms of §6 with $r=1$ and the exact threshold root. For every tag $k=2.5$, $f_{\rm ref}$ is the focal length of its RICH (1825 mm for RICH1, 4300 mm for RICH2), the photodetector-area geometry is zero, `theFctOthers` is 1 and the typed $\sigma_{\rm ring}$ equals $\sigma_1/\sqrt{N_\infty}$. The reference occupancy depends only on the first three characters of the tag: 0.30, 0.06, 0.10 and 0.02 for R1L, R1H, R2L and R2H.

The parts of the tag names correspond to these inputs:

- `R1`, `R2`: RICH1 (C₄F₁₀) or RICH2 (CF₄); `L`, `H`: maximum or average reference occupancy.
- `upg1`: MaPMT, $F_L=1$, $\Delta t=25$ ns, $R_t=1$, 100 Hz/mm²; `upg2`: by default MPPC (HPK), $F_L=5$, $\Delta t=25/12$ ns, $R_t=10$, 1 MHz/mm².
- `f141`, `f158`, `f173`, `f200`: $f/f_{\rm ref}=\sqrt2,\ \sqrt{2.5},\ \sqrt3,\ 2$ (RICH2: `f122`, `f141`: $\sqrt{1.5},\ \sqrt2$), with $\sigma_{\rm pix}=d/(f\sqrt{12})$.
- `p13`, `p30`: pixel size 1.3 and 3.0 mm, with $\sigma_{\rm pix}$ and $N_\infty$ changed accordingly.
- `DNI05`: dark-count rate 0.5 MHz/mm².
- `mapmt`: MaPMT, $\Delta t=6.25$ ns, $R_t=5$, 100 Hz/mm²; `noTime`: $R_t=1$; `hLumi`: $F_L=7.5$.
- `lappd`: LAPPD, $R_t=15$, 100 Hz/mm².

Inputs ($o_{\rm ref}$ followed by $d_{\rm ref}$ in mm):

| tag | sensor | $n$ | $f$ (mm) | $d$ (mm) | $o_{\rm ref}$ ($d_{\rm ref}$) | $F_L$ | $\Delta t$ (ns) | $R_t$ | $F_D I_{D,\rm ref}$ | $\sigma_{\rm chr},\sigma_{\rm foc},\sigma_{\rm pix}$ (mrad) | $N_\infty$ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **R1L-upg1** | MAPMT22s | 1.0013103 | 1825 | 3 | 0.30 (3) | 1 | 25 | 1 | 100 Hz/mm² | 0.69, 0.22, 0.47 | 38.5 |
| **R1H-upg1** | MAPMT22s | 1.0013103 | 1825 | 3 | 0.06 (3) | 1 | 25 | 1 | 100 Hz/mm² | 0.69, 0.36, 0.47 | 38.5 |
| **R2L-upg1** | MAPMT22s | 1.0004468 | 4300 | 3 | 0.10 (3) | 1 | 25 | 1 | 100 Hz/mm² | 0.27, 0.18, 0.20 | 26.3 |
| **R2H-upg1** | MAPMT22l | 1.0004468 | 4300 | 6 | 0.02 (6) | 1 | 25 | 1 | 100 Hz/mm² | 0.27, 0.18, 0.40 | 33.0 |
| **R1L-upg2** | MPPCHPK | 1.0012824 | 1825 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, 0.19, 0.316 | 51.4 |
| R1L-upg2-f141 | MPPCHPK | 1.0012824 | 2580.9 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, 0.12, 0.224 | 51.4 |
| R1L-upg2-f141-p13 | MPPCHPK | 1.0012824 | 2580.9 | 1.3 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, 0.12, 0.145 | 45.14 |
| R1L-upg2-f141-DNI05 | MPPCHPK | 1.0012824 | 2580.9 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.36, 0.12, 0.224 | 51.4 |
| R1L-upg2-f141-p13-DNI05 | MPPCHPK | 1.0012824 | 2580.9 | 1.3 | 0.30 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.36, 0.12, 0.145 | 45.14 |
| R1L-upg2-f158 | MPPCHPK | 1.0012824 | 2885.6 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, −0.12, 0.200 | 51.4 |
| R1L-upg2-f158-p13 | MPPCHPK | 1.0012824 | 2885.6 | 1.3 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, −0.12, 0.130 | 45.14 |
| R1L-upg2-f158-DNI05 | MPPCHPK | 1.0012824 | 2885.6 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.36, −0.12, 0.200 | 51.4 |
| R1L-upg2-f158-p13-DNI05 | MPPCHPK | 1.0012824 | 2885.6 | 1.3 | 0.30 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.36, −0.12, 0.130 | 45.14 |
| R1L-upg2-f173 | MPPCHPK | 1.0012824 | 3161.0 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, −0.12, 0.183 | 51.4 |
| R1L-upg2-f173-p13 | MPPCHPK | 1.0012824 | 3161.0 | 1.3 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, −0.12, 0.119 | 45.14 |
| R1L-upg2-f200 | MPPCHPK | 1.0012824 | 3650 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, 0.05, 0.158 | 51.4 |
| R1L-upg2-f200-DNI05 | MPPCHPK | 1.0012824 | 3650 | 2 | 0.30 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.36, 0.05, 0.158 | 51.4 |
| R1L-upg2-f200-p13 | MPPCHPK | 1.0012824 | 3650 | 1.3 | 0.30 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, 0.05, 0.103 | 45.14 |
| R1L-upg2-f200-p13-DNI05 | MPPCHPK | 1.0012824 | 3650 | 1.3 | 0.30 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.36, 0.05, 0.103 | 45.14 |
| R1H-upg2 | MPPCHPK | 1.0012824 | 1825 | 2 | 0.06 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, 0.15, 0.316 | 51.4 |
| R1H-upg2-DNI05 | MPPCHPK | 1.0012824 | 1825 | 2 | 0.06 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.36, 0.15, 0.316 | 51.4 |
| R1H-upg2-p30 | MPPCHPK | 1.0012824 | 1825 | 3 | 0.06 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.36, 0.15, 0.475 | 56.04 |
| R1H-upg2-mapmt | MAPMT22s | 1.0013103 | 1825 | 3 | 0.06 (3) | 5 | 6.25 | 5 | 100 Hz/mm² | 0.69, 0.15, 0.475 | 38.5 |
| R1H-upg2-mapmt-noTime | MAPMT22s | 1.0013103 | 1825 | 3 | 0.06 (3) | 5 | 6.25 | 1 | 100 Hz/mm² | 0.69, 0.15, 0.475 | 38.5 |
| R1H-upg2-mapmt-hLumi | MAPMT22s | 1.0013103 | 1825 | 3 | 0.06 (3) | 7.5 | 6.25 | 5 | 100 Hz/mm² | 0.69, 0.15, 0.475 | 38.5 |
| R2L-upg2 | MPPCHPK | 1.0004402 | 4300 | 2 | 0.10 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.15, −0.05, 0.134 | 30 |
| R2L-upg2-mapmt | MAPMT22s | 1.0004468 | 4300 | 3 | 0.10 (3) | 5 | 6.25 | 5 | 100 Hz/mm² | 0.28, 0.14, 0.201 | 26.3 |
| R2L-upg2-mapmt-noTime | MAPMT22s | 1.0004468 | 4300 | 3 | 0.10 (3) | 5 | 6.25 | 1 | 100 Hz/mm² | 0.28, 0.14, 0.201 | 26.3 |
| R2L-upg2-f122-mapmt | MAPMT22s | 1.0004468 | 5266.4 | 3 | 0.10 (3) | 5 | 6.25 | 5 | 100 Hz/mm² | 0.28, 0.14, 0.164 | 26.3 |
| R2L-upg2-f122 | MPPCHPK | 1.0004402 | 5266.4 | 2 | 0.10 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.15, 0.02, 0.110 | 30 |
| R2L-upg2-f122-DNI05 | MPPCHPK | 1.0004402 | 5266.4 | 2 | 0.10 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.15, 0.02, 0.110 | 30 |
| R2L-upg2-f141 | MPPCHPK | 1.0004402 | 6081.1 | 2 | 0.10 (3) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.15, −0.05, 0.095 | 30 |
| R2L-upg2-f141-DNI05 | MPPCHPK | 1.0004402 | 6081.1 | 2 | 0.10 (3) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.15, −0.05, 0.095 | 30 |
| R2L-upg2-f141-mapmt | MAPMT22s | 1.0004468 | 6081.1 | 3 | 0.10 (3) | 5 | 6.25 | 5 | 100 Hz/mm² | 0.28, 0.14, 0.142 | 26.3 |
| R2H-upg2 | MPPCHPK | 1.0004402 | 4300 | 2 | 0.02 (6) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.15, 0.10, 0.134 | 37 |
| R2H-upg2-DNI05 | MPPCHPK | 1.0004402 | 4300 | 2 | 0.02 (6) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.15, 0.10, 0.134 | 37 |
| R2H-upg2-p30 | MPPCHPK | 1.0004402 | 4300 | 3 | 0.02 (6) | 5 | 25/12 | 10 | 1 MHz/mm² | 0.15, 0.10, 0.201 | 40.34 |
| R2H-upg2-p30-DNI05 | MPPCHPK | 1.0004402 | 4300 | 3 | 0.02 (6) | 5 | 25/12 | 10 | 0.5 MHz/mm² | 0.15, 0.10, 0.201 | 40.34 |
| R2H-upg2-mapmt | MAPMT22s | 1.0004468 | 4300 | 3 | 0.02 (6) | 5 | 6.25 | 5 | 100 Hz/mm² | 0.28, 0.14, 0.201 | 26.3 |
| R2H-upg2-mapmt-noTime | MAPMT22s | 1.0004468 | 4300 | 3 | 0.02 (6) | 5 | 6.25 | 1 | 100 Hz/mm² | 0.28, 0.14, 0.201 | 26.3 |
| R2H-upg2-mapmt-hLumi | MAPMT22s | 1.0004468 | 4300 | 3 | 0.02 (6) | 7.5 | 6.25 | 5 | 100 Hz/mm² | 0.28, 0.14, 0.201 | 26.3 |
| R2H-upg2-lappd | LAPPDTM | 1.0004480 | 4300 | 3 | 0.02 (6) | 5 | 25/12 | 15 | 100 Hz/mm² | 0.30, 0.14, 0.201 | 20.3 |
| R1H-upg2-lappd | LAPPDTM | 1.0013154 | 1825 | 3 | 0.06 (3) | 5 | 25/12 | 15 | 100 Hz/mm² | 0.78, 0.15, 0.475 | 29.8 |

Closed-form results ($p$ in GeV/c; † the notebook's scan, as reproduced by `thresholdMomentumScan`, differs from the exact root by more than 0.01 GeV/c; ‡ the scan fails, observation 10):

| tag | $\sigma_1$ (mrad) | $A_\infty$ (mm²) | $S_\infty$ | $B_\infty$ | $D_\infty$ | $Z_5(\infty)$ | $u^{\star}$ | $p_{\rm thr}^{\pi}$ | $p_{\min}$ π / K / p (GeV/c) | $p_{\max}$ πK / Kp |
|---|---|---|---|---|---|---|---|---|---|---|
| **R1L-upg1** | 0.863 | 4622 | 38.02 | 183.17 | 0.0116 | 2.72 | – | 2.73 | N/A | 56.0 / 94.4 |
| **R1H-upg1** | 0.909 | 4867 | 38.02 | 33.46 | 0.0122 | 5.70 | 0.910 | 2.73 | 6.59 / 23.30 / 44.28 | 54.6 / 92.0 |
| **R2L-upg1** | 0.381 | 6618 | 25.97 | 77.47 | 0.0165 | 2.81 | – | 4.67 | N/A | 100.4 / 169.2 |
| **R2H-upg1** | 0.515 | 8942 | 32.59 | 5.02 | 0.0224 | 9.28 | 0.616 | 4.67 | 5.93 / 20.97 / 39.85 | 91.4 / 154.1 |
| **R1L-upg2** | 0.516 | 2730 | 50.76 | 54.10 | 5.69 | 5.86 | 0.893 | 2.76 | 6.13 / 21.68 / 41.20 | 78.4 / 132.1 |
| R1L-upg2-f141 | 0.441 | 4666 | 50.76 | 46.23 | 9.72 | 6.02 | 0.876 | 2.76 | 5.71 / 20.21 / 38.41 | 84.8 / 142.9 |
| R1L-upg2-f141-p13 | 0.406 | 4305 | 44.58 | 42.65 | 8.97 | 5.53 | 0.931 | 2.76 | 7.52 / 26.62 / 50.59 | 85.5 / 144.0 |
| R1L-upg2-f141-DNI05 | 0.441 | 4666 | 50.76 | 46.23 | 4.86 | 6.25 | 0.853 | 2.76 | 5.28 / 18.69 / 35.51 | 84.8 / 142.9 |
| R1L-upg2-f141-p13-DNI05 | 0.406 | 4305 | 44.58 | 42.65 | 4.48 | 5.74 | 0.906 | 2.76 | 6.52 / 23.06 / 43.83 | 85.5 / 144.0 |
| R1L-upg2-f158 | 0.429 | 5680 | 50.76 | 45.02 | 11.8 | 5.98 | 0.880 | 2.76 | 5.80 / 20.53 / 39.02 | 85.9 / 144.8 |
| R1L-upg2-f158-p13 | 0.401 | 5311 | 44.58 | 42.10 | 11.1 | 5.47 | 0.939 | 2.76 | 7.99 / 28.25 / 53.69 † | 86.0 / 145.0 |
| R1L-upg2-f158-DNI05 | 0.429 | 5680 | 50.76 | 45.02 | 5.92 | 6.25 | 0.853 | 2.76 | 5.27 / 18.64 / 35.43 | 85.9 / 144.8 |
| R1L-upg2-f158-p13-DNI05 | 0.401 | 5311 | 44.58 | 42.10 | 5.53 | 5.72 | 0.909 | 2.76 | 6.61 / 23.39 / 44.46 | 86.0 / 145.0 |
| R1L-upg2-f173 | 0.421 | 6691 | 50.76 | 44.20 | 13.9 | 5.93 | 0.886 | 2.76 | 5.94 / 21.01 / 39.94 | 86.7 / 146.1 |
| R1L-upg2-f173-p13 | 0.398 | 6318 | 44.58 | 41.73 | 13.2 | 5.40 | 0.947 | 2.76 | 8.61 / 30.45 / 57.88 † | 86.4 / 145.6 |
| R1L-upg2-f200 | 0.396 | 8397 | 50.76 | 41.60 | 17.5 | 5.89 | 0.890 | 2.76 | 6.05 / 21.39 / 40.65 | 89.4 / 150.6 |
| R1L-upg2-f200-DNI05 | 0.396 | 8397 | 50.76 | 41.60 | 8.75 | 6.28 | 0.850 | 2.76 | 5.22 / 18.48 / 35.12 | 89.4 / 150.6 |
| R1L-upg2-f200-p13 | 0.378 | 8002 | 44.58 | 39.64 | 16.7 | 5.34 | 0.955 | 2.76 | 9.24 / 32.69 / 62.14 † | 88.7 / 149.4 |
| R1L-upg2-f200-p13-DNI05 | 0.378 | 8002 | 44.58 | 39.64 | 8.34 | 5.70 | 0.911 | 2.76 | 6.68 / 23.63 / 44.91 | 88.7 / 149.4 |
| R1H-upg2 | 0.502 | 2660 | 50.76 | 9.14 | 5.54 | 9.70 | 0.607 | 2.76 | 3.46 / 12.26 / 23.29 | 79.4 / 133.8 |
| R1H-upg2-DNI05 | 0.502 | 2660 | 50.76 | 9.14 | 2.77 | 10.32 | 0.575 | 2.76 | 3.37 / 11.91 / 22.64 | 79.4 / 133.8 |
| R1H-upg2-p30 | 0.614 | 3253 | 55.35 | 11.18 | 6.78 | 9.77 | 0.605 | 2.76 | 3.46 / 12.24 / 23.26 | 73.4 / 123.7 |
| R1H-upg2-mapmt | 0.851 | 4555 | 38.02 | 31.31 | 0.00285 | 5.85 | 0.893 | 2.73 | 6.07 / 21.46 / 40.78 | 56.5 / 95.1 |
| R1H-upg2-mapmt-noTime | 0.851 | 4555 | 38.02 | 156.56 | 0.00285 | 2.93 | – | 2.73 | N/A | 56.5 / 95.1 |
| R1H-upg2-mapmt-hLumi | 0.851 | 4555 | 38.02 | 46.97 | 0.00285 | 4.98 | – | 2.73 | N/A | 56.5 / 95.1 |
| R2L-upg2 | 0.207 | 3575 | 29.63 | 20.92 | 7.45 | 4.87 | – | 4.70 | N/A | 141.2 / 237.9 |
| R2L-upg2-mapmt | 0.372 | 6462 | 25.97 | 75.65 | 0.00404 | 2.84 | – | 4.67 | N/A | 101.6 / 171.2 |
| R2L-upg2-mapmt-noTime | 0.372 | 6462 | 25.97 | 378.27 | 0.00404 | 1.32 | – | 4.67 | N/A | 101.6 / 171.2 |
| R2L-upg2-f122-mapmt | 0.354 | 9209 | 25.97 | 71.87 | 0.00576 | 2.90 | – | 4.67 | N/A | 104.3 / 175.7 |
| R2L-upg2-f122 | 0.187 | 4830 | 29.63 | 18.85 | 10.1 | 4.83 | – | 4.70 | N/A | 148.8 / 250.7 |
| R2L-upg2-f122-DNI05 | 0.187 | 4830 | 29.63 | 18.85 | 5.03 | 5.20 | 0.972 | 4.70 | 19.84 / 70.18 / 133.39 † | 148.8 / 250.7 |
| R2L-upg2-f141 | 0.184 | 6356 | 29.63 | 18.60 | 13.2 | 4.65 | – | 4.70 | N/A | 149.8 / 252.3 |
| R2L-upg2-f141-DNI05 | 0.184 | 6356 | 29.63 | 18.60 | 6.62 | 5.10 | 0.986 | 4.70 | 28.64 / 101.31 / 192.55 ‡ | 149.8 / 252.3 |
| R2L-upg2-f141-mapmt | 0.344 | 11942 | 25.97 | 69.90 | 0.00746 | 2.94 | – | 4.67 | N/A | 105.7 / 178.1 |
| R2H-upg2 | 0.225 | 3874 | 36.54 | 1.09 | 8.07 | 8.59 | 0.662 | 4.70 | 6.27 / 22.19 / 42.17 | 143.0 / 240.9 |
| R2H-upg2-DNI05 | 0.225 | 3874 | 36.54 | 1.09 | 4.04 | 10.08 | 0.577 | 4.70 | 5.76 / 20.36 / 38.70 | 143.0 / 240.9 |
| R2H-upg2-p30 | 0.270 | 4658 | 39.84 | 1.31 | 9.7 | 8.71 | 0.656 | 4.70 | 6.23 / 22.05 / 41.90 | 133.2 / 224.5 |
| R2H-upg2-p30-DNI05 | 0.270 | 4658 | 39.84 | 1.31 | 4.85 | 10.26 | 0.570 | 4.70 | 5.73 / 20.25 / 38.50 | 133.2 / 224.5 |
| R2H-upg2-mapmt | 0.372 | 6462 | 25.97 | 3.63 | 0.00404 | 8.50 | 0.658 | 4.67 | 6.20 / 21.93 / 41.67 | 101.6 / 171.2 |
| R2H-upg2-mapmt-noTime | 0.372 | 6462 | 25.97 | 18.13 | 0.00404 | 5.14 | 0.980 | 4.67 | 23.21 / 82.11 / 156.05 ‡ | 101.6 / 171.2 |
| R2H-upg2-mapmt-hLumi | 0.372 | 6462 | 25.97 | 5.44 | 0.00404 | 7.63 | 0.722 | 4.67 | 6.74 / 23.85 / 45.33 | 101.6 / 171.2 |
| R2H-upg2-lappd | 0.388 | 6737 | 20.05 | 1.26 | 0.0014 | 8.97 | 0.619 | 4.66 | 5.94 / 21.00 / 39.92 | 93.3 / 157.2 |
| R1H-upg2-lappd | 0.925 | 4963 | 29.43 | 11.37 | 0.00103 | 6.74 | 0.800 | 2.72 | 4.53 / 16.04 / 30.48 | 50.7 / 85.5 |

Eleven tags never reach $Z_5=5$. Nine tags have a negative $\sigma_{\rm foc}$ (observation 9).

## 9. Observations

Found while extracting the formulas. The notebook was changed only where stated: observation 1 is fixed, the chromatic option is switched on and its model is defined before the calculation (§7.1), and notes on the low-momentum terms (§7.2) were added in cells 119 and 172 and in the `useChromaticRatioOne` cell.

1. **Chromatic option: signal fraction and undefined resolution — fixed 2026-11-28.** With the chromatic model on, the band is widened to $\pm k\,r(\gamma)\sigma_1$, i.e. $\pm k\,\sigma_1(\gamma)$ (`ringAreaVersusMomentum` scales it by `chromaRatio`), so the Gaussian fraction inside it stays $\mathrm{erf}(k/\sqrt2)$. The code used $\mathrm{erf}(r k/\sqrt2)$, which grows with $r>1$ and overestimated the signal at low momentum. `sgnlVersusMomentum` in `doCalcSignificance` (cell 172) now uses $\mathrm{erf}(k/\sqrt2)$; the band area still scales with $r$. Moreover, the CHROMATICA model built $\sigma_1(\gamma)$ from a global `sigmaSnglPhAsympt` that was never defined, so the ratio could not be evaluated and every experiment would have stopped with `ChromaticModelMissing`. It now uses `chromaSigmaVector[]`, the resolution of the experiment being computed (`currentExperiment`). Both fixes carry a `FIX 2026-11-28` comment, and they matter now that `useChromaticRatioOne=False`. Since the CHROMATICA cells come after the calculation in the notebook, the model is now also defined, with the stored fit parameters, in the calculator body before `doCalcAllExperiment` (§7.1), so that Evaluate Notebook works. The chromatic fit is the RICH1 one; until a RICH2 fit exists the RICH2 tags keep $r=1$ (`useChromaticRatioOneForRICH2=True`, §7.1).
2. **Photon number and chromatic error from `calcRICHYield` — linked 2026-11-28.** $N_\infty$ and $\sigma_{\rm chr}$ were computed once with `calcRICHYield` and typed in (cell 119), to avoid its run time (about 4 minutes for the nine calls of a run); $\sigma_{\rm foc}$ is an estimate. Nothing recorded which run they came from, so a change of sensor, PDE or mirror did not reach the significance, and two copies differ from the `calcRICHYield` results saved in the notebook: $N_\infty=30$ (L) and 37 (H) for the RICH2 upgrade-2 MPPC tags against 35.4, and $\sigma_{\rm chr}=0.69$ mrad for RICH1 with MaPMT against 0.61–0.65. Since 2026-11-28 the `calcRICHYield` results are stored in `output/richYieldCache`, under a key made of the call arguments and a SHA-256 fingerprint of the package files, with a fixed random seed for each configuration. Each stored configuration also keeps the definitions that `calcRICHYield` sets in the kernel besides its result (`detectorResultsNames`, the spectra, `allDetectorResults`, …), restored in the order of the configurations, so later cells see the same state as after direct calls. Missing configurations are computed in parallel, stored ones load in a fraction of a second. A new cell after the typed inputs replaces $N_\infty$ and $\sigma_{\rm chr}$ by the stored results of the same radiator and sensor and prints the differences. The two discrepant cases were kept as overrides marked TO CHECK (`docs/TODO.md`); since 2027-01-02 the chromatic error of RICH1 with MaPMT is linked too (0.678 mrad with `numSim` = 10000), and only the RICH2 upgrade-2 MPPC photon numbers are still typed; LAPPD keeps its typed values, since its configurations are not computed. $\sigma_{\rm chr}$ is a Monte Carlo estimate: with `numSim` = 1000 photons it scatters by about 2 % (10000 would give about 0.7 % for about 12 % more time per configuration). The values of §8 predate this change.
3. **Binary readout only for the background.** Occupancies are converted between apparent and true values with $o=1-e^{-\mu}$; the signal photons are not corrected (the code comment asks for it).
4. **$Z_3\equiv Z_4$**, because the background variance is set equal to its mean (Poisson).
5. **$p_{\max}$.** It uses $n^2$ (the small-angle derivation gives $n$, a 0.07 % effect) and the raw $N_\infty$ (not $S_\infty$). It ignores the background and the momentum dependence of $\sigma_{\rm ring}$.
6. **Model assumptions.** The physics background is constant per unit solid angle and is not reduced by the hardware gate, only by $R_t$; the dark counts are uniform per unit area and time. Hence at fixed $\sigma_1$ a longer focal length increases only the dark-count part of $T_\infty$ ($\propto f^2$).
7. **Unused inputs.** `theFctOthers`, the photodetector-area geometry (zero for all 43 tags, so `areaPDA` and the channel count are 0) and `rescalePixGeomAccept` are computed or displayed but do not enter the significance.
8. **Missing low-momentum terms.** The track curvature in the magnetic field and the multiple scattering (§7.2), both $\propto 1/p$, are not in the calculation. Near threshold they can be comparable with $\sigma_{\rm chr}$, so the thresholds are optimistic. Notes were added in the notebook (cells 119 and 172 and the `useChromaticRatioOne` cell).
9. **Negative focusing terms typed in.** Nine tags have a negative $\sigma_{\rm foc}$ in cell 119 (§8.1): $-0.12$ mrad for the R1L-upg2-f158 and R1L-upg2-f173 variants, $-0.05$ mrad for R2L-upg2, R2L-upg2-f141 and R2L-upg2-f141-DNI05. Only $\sigma_{\rm foc}^2$ enters, so the results are those of $+0.12$ and $+0.05$ mrad; the sign is probably a placeholder or a typing error and should be checked. None of these tags is active.
10. **Threshold scan near $Z_5(\infty)=5$.** The 37-point scan with cubic interpolation is accurate to better than 0.01 GeV/c for the active tags, but not for tags whose $Z_5(\infty)$ is only slightly above 5 (§8.1). Their threshold falls in the last intervals of the scan, next to the point at $\gamma_{\max}$ where $p$ is of order $10^6\,m$, and the cubic interpolation of $p$ versus $Z_5$ overshoots there. For R2L-upg2-f141-DNI05 the scan gives 1023/3620/6879 GeV/c instead of 28.6/101.3/192.5 (the notebook would print N/A, since the result exceeds 1000 GeV/c); for R2H-upg2-mapmt-noTime it gives negative momenta instead of 23.2/82.1/156.0, which the 1000 GeV/c cut does not catch. For four more tags it differs by 0.02–0.23 GeV/c. The exact root of §6.3 avoids this.

## 10. Re-check, Wolfram code and report

The formulas are implemented one function per equation in `tools/calculator-formulas/CalculatorFormulas.wl` (context ``CalculatorFormulas` ``; plain numbers in mm, ns, rad, GeV). The typeset report with derivations, code excerpts, figures and comments is `docs/calculator-formulas/calculator-formulas.pdf` (source `.tex` and `.bib` next to it); its equation numbers are the ones quoted in the package.

```wl
Get[FileNameJoin[{"<project>", "tools", "calculator-formulas", "check_formulas.wl"}]]
```

It loads the package and prints, for every active tag, the closed form next to the newest saved `allOutputShrt--*.xlsx` (in `output/`, or in `notebooks/` for the runs before 2026-11-30), then the closed form of all 43 tags (`closedFormAllTags[]`). The inputs of all tags are in ``CalculatorFormulas`$allExperiments`` (``$activeExperiments`` is the subset of the five active ones) (keys such as `refractiveIndex`, `focalLength`, `singlePhotonSigmas`, `photonsPerRing`, `timingRejectionFactor`); ``CalculatorFormulas`experimentModel[parameters]`` returns `signalInsideBand`, `backgroundInBand`, `darkCountsInBand`, `totalBackgroundInBand` and the functions `signalAtMomentum`, `totalBackgroundAtMomentum`, `asimovSignificanceAtMomentum` of (momentum, mass) for any other parameter set. Function, argument and key names are descriptive camel case, e.g. `signalInsideBand` (eq. 4.4), `searchBandWidth` (4.5), `relPhotonYield` (4.10), `asimovSignificance` (4.13), `thresholdMomentumExact`.
