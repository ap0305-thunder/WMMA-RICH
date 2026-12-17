# optics.nb baselines (2026-12-16)

Headless runs of `notebooks/optics.nb` made with `validation/RunOpticsCheck.wls` (launcher
`validation/RunOpticsCheck.ps1`), before any change for the simulation framework (`docs/SIMULATION_PLAN.md`).
Each run evaluates every cell before the OPTICS OPTIMIZATION title, with the run options of the cell
*** DEFINE RUN OPTIONS (gun source, MAPMT22, PropagateSystem, no Resonate), the configuration below and
`SeedRandom[20261216]`.

- Wolfram 15.0.1, OpticaEM 5.90.
- `notebooks/optics.nb` with the `deltaThetaC` fix of 2026-12-16, MD5 `c13a2322d9b6829938d7b5d2d35b0d2c` (the two
  LHCb22Upg1 runs used the same cells before a front-end save, MD5 `9e7a58d16993c7d35f5a68d96c901228`); `src/`
  unchanged since commit `95b05b7`.

| Configuration (detector, optics, version) | Run | Tracks | Focal-surface hits |
|---|---|---|---|
| LHCb-RICH1, LHCb22Upg1, Ale | completed | 8 | 498 |
| LHCb-RICH2, LHCb22Upg1, Ale | completed | 24 | 1563 |
| LHCb-RICH1, LHCb35Upg2FTDR, Ale | stopped: the optics file is a stub (expected) | - | - |
| LHCb-RICH2, LHCb35Upg2FTDR, Ale | completed | 24 | 1640 |
| LHCb-RICH1, LHCb35Upg2Split, Ale | completed | 16 | 465 |
| LHCb-RICH2, LHCb35Upg2Split, Ale | completed, but see below | 2 | 3 |

Files: `<configuration>.wxf` is the `results.wxf` of the run (run options, optics file, geometry, calcRICHYield
results, source, hits on the focal surface, per-track performance table `allResults`, focusing error, ellipse fits);
`<configuration>--run-summary.txt` is the run summary the notebook writes.

Compare a new run with its baseline:

```powershell
.\validation\RunOpticsCheck.ps1 -Configurations "LHCb-RICH1,LHCb22Upg1,Ale"
wolframscript -file validation\CompareOpticsRuns.wls tests\reference\optics\LHCb-RICH1_LHCb22Upg1_Ale.wxf validation\results\optics-run-check--LHCb-RICH1_LHCb22Upg1_Ale--<stamp>
```

Cross-check with the interactive runs of 2026-11-08 (`output/run-summary--*splitCheck*.txt`, RICH1 and RICH2
LHCb22Upg1, RICH2 FTDR): same geometry, and the RESULTS sections of the run summaries are identical; the
differences are

- `chrUncertainty`: 0.671 / 0.273 / 0.269 mrad then, 0.675 / 0.271 / 0.271 now (calcRICHYield samples at random;
  the interactive runs were not seeded);
- FTDR RICH2: `PDADepth`, `distanceQuartzPlateFromPD`, `quartzPlateThick` are no longer defined.

Known issues recorded in these baselines (not fixed):

- RICH2 Split (Ale): only 3 hits on the focal surface; `getTrackGeometry` finds no focal-surface point for the L and
  H halves (`First::nofirst` in the particle-gun cell), and `maxAccR2HorSplit = 0.0`. Possibly a wrong configuration of that
  optics file, of low interest: docs/TODO.md item 28.
- RICH1 and RICH2 LHCb22Upg1: the quartz plate is defined as `"F_SILICA"`, but the ray tracing warns that 0.312 /
  0.314 um is outside the range of "the BK7 model" (from 0.35 um): docs/TODO.md item 3.

History:

- 2026-12-16, first version: `notebooks/optics.nb` MD5 `3d8446ba24fed02a5ec4fe39609c0560`. The per-track columns
  `anisotropicAngleToDistanceMagnification` and `meanAnisotropicAngleToDistanceMagnification` were symbolic
  (`x/deltaThetaC$nnn`): `doEvalOpticsPerformance` set `deltaThetaC` inside a `debugPrint`, which holds its
  arguments since 2026-12-01 (`src/base.wl`), so with the debug flag off it was never set.
- 2026-12-16, after the fix (`deltaThetaC` set before the `debugPrint`): only those two columns changed, now
  numeric and equal to the interactive runs of 2026-11-08; RICH1 FTDR and RICH2 Split unchanged.
- 2026-12-17: `notebooks/optics.nb` MD5 `3ed1419772870e3c43077bb8ddaf24ad`: the six focusing/pixel-error histogram
  cells skip an empty table (`X[[All,3]]` instead of `Transpose[X][[3]]`, `$Failed` guard in the pixel-error cells),
  and the run-panel fix in `src/detectors.wl`. RICH1 LHCb22Upg1 rerun: identical to the baseline in every section
  (`CompareOpticsRuns.wls`, difference 0), same exported histograms; the two `::shdw` load messages are gone. The
  baselines are kept.
- 2026-12-17: `notebooks/optics.nb` MD5 `876f3385abd6317505e12c5601eb9bba`: the `chr` source gives each track its own
  id and leaves out the 3 tracks at -dTheta3 (docs/TODO.md); the gun source is unchanged. RICH1 LHCb22Upg1 rerun:
  identical to the baseline in every section. The baselines are kept.
- 2026-12-17: `notebooks/optics.nb` MD5 `3022676afd96eb56fab8ce8003f4fe84`: the EllipseFit statistics cell takes only numeric
  values and skips the export when `displayHistoStats` fails. RICH1 LHCb22Upg1 and RICH2 LHCb35Upg2Split reruns:
  identical to the baselines in every section; RICH2 Split now has 25 messages instead of 42 (no more `Most::normal`,
  `Part::partw`, `Histogram::ldata`, `First::normal`; the 24 `First::nofirst` of item 28 remain). The baselines are
  kept.
