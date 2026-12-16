# optics.nb baselines (2026-12-16)

Headless runs of `notebooks/optics.nb` made with `validation/RunOpticsCheck.wls` (launcher
`validation/RunOpticsCheck.ps1`), before any change for the simulation framework (`docs/SIMULATION_PLAN.md`).
Each run evaluates every cell before the OPTICS OPTIMIZATION title, with the run options of the cell
*** DEFINE RUN OPTIONS (gun source, MAPMT22, PropagateSystem, no Resonate), the configuration below and
`SeedRandom[20261216]`.

- Wolfram 15.0.1, OpticaEM 5.90.
- `notebooks/optics.nb` MD5 `3d8446ba24fed02a5ec4fe39609c0560`; `src/` as in commit `95b05b7`.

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
LHCb22Upg1, RICH2 FTDR): same geometry and same results, except

- `chrUncertainty`: 0.671 / 0.273 / 0.269 mrad then, 0.675 / 0.271 / 0.271 now (calcRICHYield samples at random;
  the interactive runs were not seeded);
- FTDR RICH2: `PDADepth`, `distanceQuartzPlateFromPD`, `quartzPlateThick` are no longer defined;
- the per-track column `meanAnisotropicAngleToDistanceMagnification` is missing from the summaries (see below).

Known issues recorded in these baselines (not fixed):

- `meanAnisotropicAngleToDistanceMagnification` is divided by `deltaThetaC`, which `doEvalOpticsPerformance` sets
  inside a `debugPrint`. Since 2026-12-01 `debugPrint` holds its arguments (`src/base.wl`), so with the debug flag
  off `deltaThetaC` is never set and the column is symbolic (`x/deltaThetaC$nnn`).
- RICH2 Split (Ale): only 3 hits on the focal surface; `getTrackGeometry` finds no focal-surface point for the L and
  H halves (`First::nofirst` in the particle-gun cell), and `maxAccR2HorSplit = 0.0`. Possibly a wrong configuration of that
  optics file, of low interest: docs/TODO.md item 28.
- RICH1 and RICH2 LHCb22Upg1: the quartz plate is defined as `"F_SILICA"`, but the ray tracing warns that 0.312 /
  0.314 um is outside the range of "the BK7 model" (from 0.35 um): docs/TODO.md item 3.
