# Photon yield: the calculator and the Gauss simulation

2026-12-29. What goes into the photon yield in our calculator (`calcRICHYield`, `src/RICH.wl` and
`src/inputDataForRICH.wl`) and in the LHCb simulation (package `GaussOptix`, branch `run5_stackglue_June2026`,
geometry `Rich_Run5_v4`). The numbers come from the tables and formulas of the two codes. **Gauss was not run.**

Silicon photodetectors: our curve `MPPCHPK` is compared with the simulation's table `NominalSiPMRok_PDE`, which is the
one closest to it. The default table of the simulation is another one (`NominalSiPM_PDE`, S13360-1375PE: maximum 40%,
almost zero below 310 nm); with it the yields are 35.7 photons in RICH1 and 20.5 in RICH2.

## Result

Photons per ring at beta = 1, for 1 m of C4F10 (RICH1) and 2 m of CF4 (RICH2), 200 to 700 nm, full acceptance.
Going down, one ingredient at a time is changed from ours to the simulation's.

| | RICH1 photons | factor | RICH2 photons | factor |
|---|---|---|---|---|
| calculator (980 mbar, 293 K) | 51.4 | | 35.3 | |
| gas at 1013.25 mbar, 293 K | 53.2 | 1.034 | 36.5 | 1.034 |
| index formula | 55.3 | 1.040 | 36.5 | 1.000 |
| mirrors | 55.5 | 1.003 | 32.9 | 0.901 |
| efficiency table (`NominalSiPMRok_PDE`) | 55.9 | 1.007 | 33.2 | 1.008 |
| gas window | 55.8 | 0.999 | 33.2 | 0.999 |
| active area | 58.0 | 1.040 | 34.5 | 1.040 |
| extra factor 1.02 | 59.2 | 1.020 | 35.2 | 1.020 |

| | RICH1 calculator | RICH1 simulation | RICH2 calculator | RICH2 simulation |
|---|---|---|---|---|
| mean angle (mrad) | 50.67 | 52.55 | 29.69 | 30.20 |
| chromatic error (mrad) | 0.358 | 0.294 | 0.146 | 0.154 |

In RICH2 the totals agree only because the differences compensate: the mirrors (-10%) against the gas, the active area
and the factor 1.02.

## Ingredients

**Index of the gas.** 10^6 (n - 1), and the angle at 400 nm:

| | 200 nm | 250 | 300 | 400 | 500 | 600 | angle (mrad) |
|---|---|---|---|---|---|---|---|
| C4F10 calculator, 980 mbar, 293 K | 1435 | 1358 | 1320 | 1284 | 1268 | 1259 | 50.65 |
| C4F10 calculator, 1013.25 mbar, 293 K | 1484 | 1404 | 1365 | 1327 | 1311 | 1302 | 51.50 |
| C4F10 simulation | 1506 | 1443 | 1411 | 1381 | 1368 | 1360 | 52.53 |
| CF4 calculator, 980 mbar, 293 K | 475 | 458 | 449 | 441 | 437 | 435 | 29.68 |
| CF4 calculator, 1013.25 mbar, 293 K | 492 | 474 | 464 | 456 | 452 | 449 | 30.18 |
| CF4 simulation | 492 | 474 | 464 | 455 | 451 | 449 | 30.18 |

- Calculator: `n - 1 = A/(lambda0^-2 - lambda^-2) (p/1013.25) (273.15/T)`, with A = 0.25324e-6, lambda0 = 73.7 nm
  (C4F10) and A = 0.12489e-6, lambda0 = 61.8 nm (CF4).
- Simulation: `n - 1 = Sqrt[(1 + 2 c)/(1 - c)] - 1`, `c = 0.3738 (rho/M) F1/(E1^2 - E^2)`, E in eV, with E1 = 18.938,
  F1 = 12305.3, rho = 0.00964, M = 138 (C4F10) and E1 = 20.003, F1 = 7626.16, rho = 0.00366, M = 88 (CF4).
- The simulation quotes 965.5 mbar and 295.0 K for C4F10, 964.7 mbar and 294.0 K for CF4, but these values do not act
  on its default index table: the reference pressure and temperature are set to the same values, so the correction is 1
  (`getRefPressure`, `getRefTemperature` in `RichMatPropData.h`). For CF4 the result is our formula at 1013 mbar, 293 K.
- For C4F10 the two formulas differ: E1 = 18.938 eV is a resonance at 65.6 nm, against our 73.7 nm. The simulated index
  is 4% higher in n - 1 at 400 nm and varies less with the wavelength, so the chromatic error is about 20% smaller.

**Mirrors.** Product of the two reflectivities:

| | 200 nm | 250 | 300 | 350 | 400 | 500 | 600 |
|---|---|---|---|---|---|---|---|
| calculator (RICH1 sample of 2022, squared, for both RICHes) | 0.295 | 0.716 | 0.910 | 0.937 | 0.917 | 0.833 | 0.692 |
| simulation RICH1 (mean of the 4 spherical tables, times flat) | 0.300 | 0.743 | 0.915 | 0.932 | 0.918 | 0.847 | 0.691 |
| simulation RICH2 (mean of 56 spherical, times mean of 40 flat) | 0.211 | 0.924 | 0.923 | 0.889 | 0.823 | 0.669 | 0.612 |

**Silicon efficiency.** Between 320 and 600 nm the two curves agree within 0.008. The largest difference is 0.06, at
295 nm.

| | 281 nm | 295 | 311 | 341 | 401 | 451 | 501 | 601 | 699 |
|---|---|---|---|---|---|---|---|---|---|
| calculator `MPPCHPK` | 0.019 | 0.133 | 0.311 | 0.380 | 0.474 | 0.510 | 0.458 | 0.297 | 0.185 |
| simulation `NominalSiPMRok_PDE` | 0.000 | 0.192 | 0.321 | 0.383 | 0.473 | 0.505 | 0.453 | 0.294 | 0.170 |

**Constant factors.**

| | calculator, silicon | simulation, silicon | calculator, Run 3 tubes | simulation, Run 3 tubes |
|---|---|---|---|---|
| front end / hit detection | 0.9 | 0.90 | 0.9 | 0.90 |
| collection | 1 | - | 0.9 | - |
| gas window, two faces | 0.960 | 0.95 to 0.96 above 250 nm | 0.960 | same |
| active area | 0.76 | 0.790 (1 mm pixels) | 0.579 | 0.669 |
| charged tracks on the photodetector | - | 1.02 | - | 1.02 |

- The active area of the simulation is 4 a^2/(56.5 x 56 mm^2), with a the active side: 25.0 mm for 1 mm pixels, 23.97 mm
  for 1.4 mm (0.726), 24.12 mm for 2.0 mm (0.735), 22.48 mm for 2.8 mm (0.639), 23.0 mm for the Run 3 tubes.
- For the tubes the simulation counts the 0.2 mm gaps between the pixels as active: (2.875/2.675)^2 = 1.155 is the whole
  difference between 0.579 and 0.669.

## Run 3 tubes

`MAPMT22` against the simulation's mean measured efficiency, for the tubes inside `GaussOptix` (the separate Run 3 package,
`GaussPhotonics`, was not checked for the active area).

| | calculator | index | mirrors | efficiency | constant factors | simulation | chromatic error (mrad) |
|---|---|---|---|---|---|---|---|
| RICH1 | 38.5 | x1.070 | x1.017 | x1.018 | x1.306 | 55.7 | 0.676 -> 0.573 |
| RICH2 | 26.3 | x1.034 | x1.075 | x1.026 | x1.304 | 39.0 | 0.271 -> 0.315 |

The factor 1.31 is the active area (1.155), the collection efficiency that the simulation does not have (1.111) and 1.02.

## Where the two C4F10 formulas come from

- **Calculator** (73.7 nm): O. Ullaland, Fluid systems for RICH detectors, NIM A 553 (2005) 107, as quoted by the LHCb
  TWiki page on C4F10, for the gas at 0 C and 101325 Pa.
- **Simulation** (18.938 eV): no reference is given in the code. The form is the one of Seguinot and Ypsilantis: the
  index of the liquid, measured between 5 and 7 eV (248 to 177 nm), carried over to the gas with the Lorentz-Lorenz
  formula. *Deduced, not documented:* the liquid data in the review of Nappi and Seguinot (Riv. Nuovo Cimento 28, 8-9
  (2005), table II: n = 1.2037 + 0.01025 E, 1.594 g/cm3) give the simulation's index within about 1.5% between 5 and 7 eV,
  at the gas density of the LHCb file (0.00964 g/cm3; an ideal gas at 293 K and 1013.25 mbar has 0.00990, 2.7% more).
- `GasMolWeightC4F10 = 138` in the LHCb file is the molar mass of C2F6; C4F10 has 238. It does not change the index: only
  F1/M enters, and F1 was evidently computed with the same 138 (a one-pole fit to the liquid data with M = 138 gives
  19.30 eV and 12982, against 18.938 and 12305.3 in the file).
- `HeraBC4F10A, B, C` in the same file are the HERA-B formula, n - 1 = 0.0013178 + 1.723e-7 E + 5.495e-6 E^2: an
  extrapolation of ultraviolet measurements of DELPHI on the gas (A. Bulla, thesis, 1997). We found no use of it.

10^6 (n - 1) at 293 K and 1013.25 mbar. The measured values are from Artuso et al., physics/0505110, fig. 18 (read from the
figure, scaled from 22 C):

| | 177 nm | 207 | 248 | 412 | 543 | 633 |
|---|---|---|---|---|---|---|
| calculator | 1551 | 1469 | 1407 | 1325 | 1306 | 1300 |
| simulation | 1557 | 1494 | 1445 | 1379 | 1364 | 1359 |
| HERA-B formula | 1588 | 1517 | 1456 | 1368 | 1347 | 1339 |
| measured, gas | | | | 1435 +- 20 | 1429 +- 20 | 1433 +- 21 |

The simulation's formula rests on ultraviolet data and is an extrapolation in the visible, where the silicon
photodetectors work. The one measurement found in the visible is higher than all the formulas: 4 to 5% above the
simulation, 8 to 10% above the calculator.

## Limits

- The formulas rewritten for this comparison give the reference yields of `tests/reference/yield.wl` within 0.1%.
- Not included, but present in a real Gauss run: the true path length in the gas, mirror edges and gaps, photodetector
  gaps other than the ones above, scintillation light, photons from the windows and from nitrogen.
- Boole comes after Gauss and applies the signal threshold and the time gate. Whether part of our front-end and collection
  factors is there was not checked.
- Sources read: `RichMatPropData.cpp` and `.h`, `RichRun3PropertySpecParam.xml` and the surface tables of `Rich_Run5_v4`
  (Detector); `RichOptixPDProperties.cpp`, `RichMspCommonSensDet.cpp`, `RichG4OptixGeomProp.cpp`,
  `RhCkvG4OpBoundaryProcess.cpp` (Gauss).
