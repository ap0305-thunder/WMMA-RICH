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
- 2026-12-17: quartz window of LHCb22Upg1 RICH1 and RICH2 (docs/TODO.md item 3; docs/OPTICA_USAGE_REVIEW.md, A1). Its
  glass was given as `OpticalMedium->"F_SILICA"`, an option of rays that Optica ignores on a component, so the window was
  Optica's default BK7, valid from 0.35 um: at the gun wavelengths (0.312-0.316 um) the rays crossed it without
  refraction. It is now `ComponentMedium->fusedSilicaMalitson`, the project's fused-silica index `nRefrFQrtz`
  (Malitson 1965, valid here from 0.2 to 0.9 um) registered as an Optica medium (`src/optics-def-LHCb22Upg1-rich1.wl`,
  `-rich2.wl`). Both baselines regenerated (`notebooks/optics.nb` MD5 `3022676afd96eb56fab8ce8003f4fe84`): up to the
  ray trace identical (geometry, yield, source; same 498 and 1563 hits); the hits move by 0.12 mm on average (max 0.28)
  in RICH1, by 0.31 mm in RICH2 (3 hits at the edge of the RICH2 plane by 7.6-8.2 mm: the window has the size of the
  plane and sits 200 mm in front of it, so these photons most likely leave through its side). Run summaries: focusing error, all
  tracks, 0.398 -> 0.406 mrad (RICH1) and 0.1641 -> 0.1643 mrad (RICH2); effective focal length -1.7 / -1.9 mm;
  pixel error and ellipse semi-major axes change by less than 0.2 % (mean ellipse rotation angle, RICH2: 47.7 -> 45.0
  mrad, sd 103). The 24 `ModelRefractiveIndex::WaveLength` warnings are gone.
- 2026-12-18: the rays travel in the radiator gas of the run (docs/OPTICA_USAGE_REVIEW.md, B8): `chrPhoXYAtZ`
  (`src/optics.wl`) gives every cone the Optica medium `radiatorGasOptica` (index = `theRefrIndex`, the global copy of
  the radiator index that `calcRICHYield` sets) as `OpticalMedium` and `IntrinsicMedium`, instead of Optica's default
  Air. Only the refraction in the LHCb22Upg1 window depends on it: the other four configurations are identical to
  their baselines (difference 0). RICH1 and RICH2 LHCb22Upg1 regenerated (`notebooks/optics.nb` MD5
  `f5c399d24e6f5fdecc57f9e13119fe68`), with no medium warning in the run logs: up to the ray trace identical; against
  the Air baselines of 2026-12-17 the hits move by 0.5 um at most in RICH1 and 2.6 um in RICH2 (median 0.07 and
  0.02 um). Measured from a trace with n = 1, the shifts scale as n - 1 of the medium, as they should: C4F10 / Air
  4.7 (RICH1), CF4 / Air 1.6 (RICH2).
  The first regeneration of the same day (commit adff3f4) read `refrIndex`, which is local to `calcRICHYield`: it
  stayed unevaluated, so those baselines were traced with n = 1 (a warning per cone in the run logs). Replaced.
- 2026-12-18: `getTrackGeometry` checks where the points of a track are (docs/OPTICA_USAGE_REVIEW.md, A3; `notebooks/optics.nb`
  MD5 `fdd0663045a4e38fe0d50b4817d32749`). A gun track whose first segment does not end on a primary mirror is skipped,
  with the message `getTrackGeometry::notOnPriMirror`; a track whose reflection reaches no focal surface keeps its
  photons but has no ring centre (`getTrackGeometry::notOnFS`).
  Later the same day these messages became printed `WARNING on track geometry` lines (owner: a Message cell shows as an
  error in the notebook; `notebooks/optics.nb` MD5 `3c338a226c9446a909b54c630588de44`, only the text of one print
  changed). The baselines are unchanged.
  - LHCb22Upg1 RICH1 and RICH2 regenerated. The gun tracks at thetaY = 0 pass under the primary mirror of these
    optics and end on the box (2 of 8 tracks in RICH1, 4 of 24 in RICH2). Before, their emission points were spread up
    to that wrong point, and their focusing errors (0.02 mrad, against 0.17 to 0.9 mrad for every other track) were
    artefacts. They are now skipped. All the other hits and result rows are identical to the previous baselines. In
    RICH1 the "L angles only" focusing error now has no values: its two tracks were these.
  - FTDR RICH1 and RICH2, RICH1 Split: identical, no new message.
  - RICH2 Split: identical. 18 of its 24 gun tracks miss both primary mirrors and the other 6 reflect off the focal
    surfaces (the messages say so, in place of the `First::nofirst` of docs/TODO.md item 28); none of the skipped tracks
    gave hits before.
  - The first run of the batch showed that `CherenkovPhotonsXYTrack` did not stop when `getTrackGeometry` returned Null
    (`Length@Flatten@Null` is 1): it went on with `Part::partd` and made a few photons from a wrong geometry. Fixed
    before these baselines (`!ListQ[y]` in its test).
