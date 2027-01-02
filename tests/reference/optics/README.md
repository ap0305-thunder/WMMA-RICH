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

The table above is the first version; the history at the end says what changed since. Current baselines
(2026-12-29, `notebooks/optics.nb` MD5 `40a1b68d2bdece68119473f95be77c1d`, 17 emission points along each gun track; the two LHCb22Upg1 files are
of 2026-12-31, `b4451cd9b10df677a86955892ed4a9a5`, the two LHCb35Upg2Split files of 2027-01-02, RICH2 `d8033f1a4945562fa1440645801165d9`, RICH1
`755f7fa722835689777d76a8b0a79933`):

| Configuration | Run | Gun tracks (with hits) | Focal-surface hits | Back-tracing: photons, time |
|---|---|---|---|---|
| LHCb-RICH1, LHCb22Upg1, Ale | completed | 8 (6) | 1157 | 1157, 182 s |
| LHCb-RICH2, LHCb22Upg1, Ale | completed | 14 (12) | 2448 | 2448, 427 s |
| LHCb-RICH1, LHCb35Upg2FTDR, Ale | completed | 8 (8) | 965 | 965, 43 s |
| LHCb-RICH2, LHCb35Upg2FTDR, Ale | completed (one known message, see the history) | 14 (14) | 1992 | 1992, 112 s |
| LHCb-RICH1, LHCb35Upg2Split, Ale | completed | 8 (8) | 1269 | 1269, 8 s |
| LHCb-RICH2, LHCb35Upg2Split, Ale | completed | 14 (14) | 2496 | 2496, 177 s |

Files: `<configuration>.wxf` is the `results.wxf` of the run (run options, optics file, geometry, calcRICHYield
results, source, hits on the focal surface, per-track performance table `allResults`, focusing error, ellipse fits;
since 2026-12-20 also `BackTrace`, the quartic back-tracing: its parameters, counts, geometry checks, statistics and
per-track table); `<configuration>--run-summary.txt` is the run summary the notebook writes. Since 2026-12-26 the geometry is complete
in both files, with the entrance of the track in the gas (`zFrstEmission`): `geometryFromRun` of `src/geometricalOptics.wl` reads it
from `<configuration>.wxf`.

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
  optics file, of low interest: docs/TODO.md item 28. (Fixed by the geometry of 2026-12-20: see the history.)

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
- 2026-12-20: all six regenerated (`notebooks/optics.nb` MD5 `717dc6dfd3ede11ec5e75c937e62109c`), run in parallel,
  one kernel each (`RunOpticsCheck.ps1` once per configuration, `-MaxMemoryGB 8`: peak 1.3 GB, 3 to 11 min each).
  - The quartic back-tracing in `optics.nb` (docs/archive/BACKTRACING.md, step 4: `src/quarticBackTrace.wl`,
    `src/quarticBackTraceOptics.wl`, the section SINGLE HIGH-MOMENTUM TRACK PERFORMANCE > QUARTIC BACK-TRACING). The
    run summaries gain its block; `results.wxf` gains `BackTrace` (`validation/RunOpticsCheck.wls`), which
    `validation/CompareOpticsRuns.wls` compares (its time left out; the residuals with the true emission point,
    rounding noise at 1e-13, fall under the absolute floor of the comparison).
  - LHCb22Upg1 RICH1 and RICH2, FTDR RICH1 and RICH2, RICH1 Split: identical to the previous baselines in every
    section (difference 0); the run summaries differ only in the new block, the time stamps and, for FTDR RICH2, the
    date of its definition file.
  - RICH2 Split: its geometry of 2026-12-20 (docs/TODO.md item 28, check D2): 671 hits from 10 of the 24 gun tracks
    (thetaY 30 and 60 mrad; all on the H half: the scan of the notebook has no track at the small angles of the L
    half), against 3 hits before. Focusing error 0.146 mrad (mean, 10 tracks), effective focal length 4450 mm. One
    message, `Show::gtype` in the cell "do calc results" of `doEvalOpticsPerformance` (seen with this scan before
    step 4 too). The known issue above (3 hits, `First::nofirst`) is gone.
  - Back-tracing: exact with the true emission point (5e-13 rad), but for 3 photons of LHCb22Upg1 RICH2 that enter
    its window through the side (1.5 mrad; flagged in the summary, exact without them).
- 2026-12-20: FTDR RICH1 regenerated with its first optics definition (`src/optics-def-LHCb35Upg2FTDR-rich1.wl`, docs/TODO.md,
  Done): primary mirror R = 3650 with its axis at 0 degrees, flat lowered to the z axis with its normal at 31 degrees,
  photodetector plane at the best focus, no quartz window. Before, the run stopped at OPTICS (stub).
  - 8 gun tracks, all with hits, 516 hits on the focal surface; focusing error 0.129 mrad (mean, 8 tracks; LHCb22Upg1
    RICH1: 0.533, 6 tracks); back-tracing exact (3.8e-13 rad). No cell message (the RUN CONTROL PANEL cell aborts, as in every headless run).
  - 3.2 min, peak 1.0 GB. Identical in every section to the scratch run that checked the design
    (`validation/results/r2check--LHCb-RICH1_LHCb35Upg2FTDR_Ale_ftdr1--2026-12-20--1706`); the other five baselines unchanged.
- 2026-12-20: all six regenerated with the owner's new gun source (`notebooks/optics.nb` MD5
  `80ec10af2f3ca41dcab981862dbc19e2`; the previous one, `5b70c3cabc92b3cb3d82a1ed8b66820a`, is in `notebooks/_save/`).
  - The source cell (the one with `numPhoAlongTrack`): 7 emission points along each track (was 3), 12 azimuths (was
    24), `numStepsThrdDim` 2 in its second block (was 4), the angle grids shifted by `1000*minAcc/10` (2 mrad). Gun
    tracks (`theThetas` of the source, mrad): RICH1 {2, 127}, {152, 2}, {152, 127}; RICH2 {2, 32}, {2, 62}, {2, 92},
    {52, 2}, {52, 32}, {52, 62}, {52, 92} ({2, 2} left out in both). So the baselines cover fewer track angles than
    before (3 and 7 tracks, against 8 and 24), with more photons per track.
  - Run in parallel, one kernel each: 3.1 to 4.9 min, peak 1.1 GB. Every run completed; no cell message but one, in
    FTDR RICH2: `Power::infy` in the cell EllipseFit of `doEvalOpticsPerformance`, present in every FTDR RICH2 run
    since 2026-12-18 (also in the previous baseline): the histogram of the semimajor axis has the bins `{0, 135, 3}`
    mm and the 7 values are 148 to 150 mm, so it is empty (`displayHistoStats`, "Probability"). Not fixed here.
  - Back-tracing: exact with the true emission point in every run (at most 7e-13 rad); in LHCb22Upg1 RICH2 no photon
    enters the window through its side with this source (3 did before). The emission-point error of a uniform
    emission (median by track) agrees with the focusing error of `doEvalOpticsPerformance` to a few per cent; the sd of
    the photons of the run is 1.2 to 1.6 times it with 7 points (1.5 to 1.7 with 3).
  - Also in these runs, the back-tracing printout of 2026-12-20 (`src/quarticBackTraceOptics.wl`): the per-track lines
    of the run summary gain the column "track" and put each error next to its counterpart in
    `doEvalOpticsPerformance`; the photon rows keep the 2D hit. `results.wxf` keeps its form (`BackTrace` unchanged:
    the azimuths of `doEvalOpticsPerformance` are kept apart from the per-track table).
- 2026-12-21: the headings of the back-tracing tables spelled out and the options of `backTracePrint` renamed
  (`src/quarticBackTraceOptics.wl`, docs/archive/BACKTRACING.md). The run summaries of the baselines above keep the old headings
  of the QUARTIC BACK-TRACING block; a new run writes the new ones and one more line (the legend), with the same
  numbers. `results.wxf` keeps no headings: the comparison is not affected. `notebooks/optics.nb` now prints the tables
  by azimuth and by photon too (`backTracePrintTables`), so its run log is longer.
- 2026-12-21: `results.wxf` gains `BackTraceEmissionMatrix`, the emission-point matrix of the back-tracing
  (docs/archive/BACKTRACING.md), a key of its own: these baselines have none, so `CompareOpticsRuns.wls` does not compare it
  until they are regenerated; `BackTrace` is unchanged. `RunOpticsCheck.wls` takes `notebook=<path>` (a candidate copy
  of `optics.nb`). LHCb22Upg1 RICH1 and LHCb35Upg2Split RICH2 run with the matrix on: ALL AGREE with these baselines.
- 2026-12-21, later: the owner's source change (`CherenkovPhotonsXYTrack`: a margin after the track entrance too, as
  before the mirror) and `backTraceWindowRounds` = 3 make every baseline above outdated. LHCb22Upg1 RICH1 and
  LHCb35Upg2Split RICH2 runs differ as expected: hits and focusing errors by 0.1 to 0.2 %, rounded PSF values at their
  last digit, BackTrace by its windowRounds parameter (exact residuals still 1e-13 rad). To be regenerated.
- 2026-12-21, later: `numPhoAlongTrack` = 17 in `optics.nb` (owner; it was 7): the gun source traces 17 points per
  track, so every baseline differs in its photons and hits as well. To be regenerated with it.
- 2026-12-22: RICH1 Split (PDA shifts back to 0), RICH2 Split (primaries and secondaries 2500 mm long; then the H half
  extended to 120 mrad: PRI-MIR-H, SEC-MIR-H, PDA-H, PDA-L) and the RICH2 gas box
  (9578 to 11705) changed (docs/TODO.md, Done). To be regenerated with the above.
- 2026-12-22, later: all six regenerated, for the changes of 2026-12-21 and 2026-12-22 above (`notebooks/optics.nb` MD5
  `9f9af4b0d8560c5069679dcddbe95061`, `src/` of commit `3787a3f`). Five kernels at a time: 4.4 to 8.5 min each, LHCb22Upg1
  RICH2 16.1 min; peak 1.3 GB. Every run completed; no cell message but the known `Power::infy` in FTDR RICH2 (EllipseFit).
  - Hits: 222, 571, 219, 572, 201, 327 before (order of the table), with 7 emission points along each track; now 17.
    The hits of the six runs are the same in number as in separate traces of the gun source made on the same day.
  - The four non-split optics: same geometry and calcRICHYield results; focusing errors within 0.3 %, but for the RICH1 track
    {152, 2} (LHCb22Upg1 0.216 -> 0.188 mrad, FTDR 0.078 -> 0.067): it depends on the emission points of the source.
  - RICH1 Split (PDA shifts back to 0): focusing error of the L rings 0.06-0.07 -> 0.02-0.04 mrad, of the H rings unchanged
    (0.16-0.22). RICH2 Split (H half extended): the 92 mrad tracks now have hits; 32, 62, 92 mrad: 0.10, 0.08, 0.07 mrad
    (0.19, 0.09, none before). Two runs of RICH2 Split: ALL AGREE.
    One WARNING on track geometry is left there, of the track (2, 52) mrad: its reflection reaches no PDA. As in the baseline
    before; its photons are kept, and the split optics do not use that ring centre. The two warnings of the 92 mrad tracks are gone.
  - Back-tracing: exact with the true emission point in every run (at most 8e-13 rad). `results.wxf` now has
    `BackTraceEmissionMatrix` (17 x 17 points), so `CompareOpticsRuns.wls` compares it. The matrix makes the back-tracing
    cell longer, most of all with the quartz window (LHCb22Upg1 RICH2: 407 s).
- 2026-12-23: all six regenerated for the new track angles of the gun source in `optics.nb` (owner; `notebooks/optics.nb` MD5
  `008893a62dde01327b658fac5770becf`, `src/` of commit `7d3493b`): from 0.2 mrad
  (`minAcc/100`, was `minAcc/10`), steps 1 mrad shorter, so that the outermost tracks stay inside the acceptance. RICH1: thetaY 0.2, 124, 248 mrad,
  thetaX 0.2, 149, 298 mrad; RICH2: thetaY 0.2, 29, 58, 87, 116 mrad, thetaX 0.2, 49, 98 mrad; {0.2, 0.2} left out in both.
  Five kernels at a time: 8.7 to 18.1 min each, LHCb22Upg1 RICH2 33.2 min; peak 1.7 GB. No cell message but the known `Power::infy` in FTDR
  RICH2 (EllipseFit).
  - Run options, geometry and calcRICHYield results: identical to the previous baselines, all six. Only the tracks differ.
  - Tracks close to those of before have close focusing errors, for example (mrad) LHCb22Upg1 RICH1 {127, 2} 0.275, now {124, 0} 0.270; FTDR RICH2
    {32, 2} 0.019, now {29, 0} 0.018. The new outer tracks are often worse: LHCb22Upg1 RICH1 {248, 298} 0.859, FTDR RICH1 0.227, RICH1 Split H 0.286.
  - LHCb22Upg1 RICH1 and RICH2: the two tracks at thetaY 0.2 mrad pass under the primary mirror, end on the box and are skipped, with the WARNING
    (as those at 0 before 2026-12-20; those at 2 mrad were accepted). RICH2 Split: the same two tracks have no ring centre (WARNING), their photons are kept.
  - Back-tracing: exact with the true emission point (at most 1e-12 rad), but for 5 photons of LHCb22Upg1 RICH2 at thetaY 116 mrad that enter the window
    through its side (up to 1.7 mrad; flagged in the summary, 5.6e-13 rad without them).
  - LHCb22Upg1 RICH1, RICH1 Split and RICH2 Split run twice: ALL AGREE.
- 2026-12-26: all six regenerated, to have the full geometry in the files (`notebooks/optics.nb` MD5 `9706f1d5f63acdff89cadf37b36ab52e`,
  `src/` of commit `ca46472`). `opticalSystemDefVarsBase` now has also the entrance of the track in the gas (`zFrstEmission`, `zMin`), the limits of
  the gas and of the mirrors (`zBoxMin`, `zBoxMax`, `zMax`, `zFrstCentralEdgePrimaryMirror`), the acceptance (`thrdDimAcc`, `trnsvrsAcc`,
  `minAcc`), the tilt of the screen, the depth of the PDA and the quartz window; before, the last three were only in the run summary (the lines
  "additional", no longer there). Values at the end of the run. Five kernels at a time: 8.2 to 16.6 min each, LHCb22Upg1 RICH2 28.0 min; peak 1.7 GB.
  - Everything else is identical to the baselines of 2026-12-23, all six: hits, calcRICHYield, performance tables, ellipses, back-tracing. In the
    geometry only names: those added, and the two renamed on 2026-12-23 (`opticsVersion` is `opticsType`; `sourceType` gun is `whichSource` gun, with
    `sourceType` focus).
- 2026-12-28: the two FTDR baselines regenerated (`notebooks/optics.nb` MD5 `b790f5ee3a657a037a8f56815fcdc00b`, `src/` of commit `cd89135` with the
  change below); the other four are kept. The back of the flat mirror now absorbs (`secMirrorBack`, first component of the two FTDR
  optics), so the component numbers are one more. Hits: RICH1 1466 -> 1087, RICH2 2700 -> 2088. Focusing error, mean: RICH1 0.127 -> 0.128, RICH2 0.0416 ->
  0.0415 mrad. No track lost; every hit left is identical to one of the old baseline. The focusing
  error is scaled up to the full track by `focErrCoeff`; in RICH1 no photon of the first 3 of the 17 emission points arrives. The ellipse fits have also the new names of the notebook (semi-major axis in mm and in mrad).
- 2026-12-29: all six regenerated (`notebooks/optics.nb` MD5 `3f8d44e471ede354b4e3a94499888ee6`, `src/` of commit `dcf7694` with the RICH2 change
  below), for two changes. (a) The gas, and with it the emission of the photons, starts at `zBoxMin`: RICH1 985 mm (it was 1099), RICH2 9450 mm
  (it was 9578). (b) Split optics: the backs of the flat mirrors absorb (components 1 and 2), so the screens are the components 7 and 8 (they were
  5 and 6). Three kernels at a time: 6 to 14 min each, LHCb22Upg1 RICH2 28 min; peak 1.5 GB.
  - Run options, calcRICHYield results and source: identical to the previous baselines, all six. In the geometry only `zFrstEmission`, `zBoxMin` (RICH2)
    and `boxNumber` (split) differ.
  - Hits: LHCb22Upg1 the same (1224, 2448); FTDR RICH1 1087 -> 965, RICH2 2088 -> 1992; split RICH1 1365 -> 1226, RICH2 2616 -> 2366. The 17 emission
    points of a track are spread over a longer path, so more of them are before the flat mirror, whose back absorbs: fewer hits, not less light (the
    useful path of a track that crosses a flat is the same).
  - Focusing error, mean (mrad): LHCb22Upg1 RICH1 0.526 -> 0.586, RICH2 0.189 -> 0.201; FTDR RICH1 0.128 -> 0.143, RICH2 0.0415 -> 0.0440; split RICH1
    0.123 -> 0.138, RICH2 0.089 -> 0.095. No track lost. For LHCb22Upg1 the error is really larger, from the longer path.
    For the tracks that cross a flat mirror (FTDR, split) it is only the definition: `doEvalOpticsPerformance` scales the error to the whole gas path, also
    when the first emission points are lost; for the photons detected it does not change (FTDR RICH1, track 1: 0.084 and 0.085 mrad).
  - Back-tracing: exact with the true emission point (at most 1e-12 rad), but for the photons of LHCb22Upg1 RICH2 through the side of the window (1.7 mrad).
- 2026-12-29 (later): the four FTDR and split baselines regenerated (`notebooks/optics.nb` MD5 `40a1b68d2bdece68119473f95be77c1d`), because the focusing
  error is now for the useful path of the track (owner): the error of the whole gas path times useful path / path in the gas (`radiatorPathParts`,
  `src/pathLengthsOptics.wl`), exactly 1 for a track that crosses no flat mirror. Three kernels at a time: 6 to 15 min each; peak 1.3 GB.
  - Only `focusingErrorAngleRing` and its mean change, and in the back-tracing the error of a uniform emission ("uniform"). Run options, geometry,
    calcRICHYield, source, hits and emission-point matrices are identical.
  - Focusing error, mean (mrad): FTDR RICH1 0.143 -> 0.096, RICH2 0.0440 -> 0.0338; split RICH1 0.138 -> 0.125, RICH2 0.095 -> 0.087. The increase of
    these optics in the point before is gone.
  - LHCb22Upg1 RICH1 and RICH2 run too: ALL AGREE with the stored files, which are kept.
- 2026-12-30: the stored files are kept, only names change (owner): the angles of a track `thetaY`, `thetaX` are now `thetaTrnsvrs` (tilt plane) and
  `thetaThrdDim` (third dimension), and `theThetas` of the source is {thetaTrnsvrs, thetaThrdDim} (it was the opposite; same tracks, same sequence).
  `validation/CompareOpticsRuns.wls` translates a run written before. Six runs with the new names: ALL AGREE; differences exactly 0, in LHCb22Upg1 RICH2 at most 6e-17 (rounding).
- 2026-12-31: the two LHCb22Upg1 baselines regenerated (`notebooks/optics.nb` MD5 `b4451cd9b10df677a86955892ed4a9a5`, `src/` of commit `ac63f2f` with the
  change below); the other four are kept. The back of the flat mirror now absorbs here too (`secMirrorBack`, first component), so the component numbers are
  one more. Two kernels, then three, at the same time: RICH1 10 min, RICH2 24 min; peak 1.7 GB.
  - RICH1: hits 1224 -> 1157. The 67 photons stopped are of the three tracks at thetaTrnsvrs 248 mrad, which pass just under the flat mirror: 21, 23 and 23 of
    204 each, all from the first 5 of the 17 emission points. The same numbers come from a count with straight lines, made without Optica. Every hit left is
    identical to one of the old baseline.
  - RICH1, focusing error (mrad): {248, 0} 0.72 -> 0.71, {248, 149} 0.78 -> 0.77, {248, 298} 0.96 -> 0.95; the tracks at 124 mrad do not change; mean 0.59 -> 0.58.
    `doEvalOpticsPerformance` scales each azimuth to the whole path; for the photons that arrive it is 0.65, 0.70 and 0.86. Ellipse fits of these tracks: axes by
    less than 0.4 %.
  - RICH2: no photon stopped; hits, performance tables, ellipses and emission-point matrix identical. Only the component numbers change.
  - Both: run options, calcRICHYield and source identical. Back-tracing: exact as before (at most 7e-13 rad; RICH2 without the 5 photons through the side of the window).
- 2027-01-02: the two split baselines regenerated (`notebooks/optics.nb` MD5 `d8033f1a4945562fa1440645801165d9`, `src/` of commit `d240a09` with the new
  `src/optics-def-LHCb35Upg2Split-rich2.wl`); the other four are kept. Three kernels at the same time: RICH1 9 min, RICH2 16 min; peak 1.4 GB.
  - RICH2, new geometry (owner; docs/TODO.md, Done): the border between L and H at 40 mrad (it was 23), L in front of H, PDA-L at the focus of L. Hits
    2366 -> 2496: the 29 mrad tracks are now on L (component 7), and the 116 mrad tracks do not cross SEC-MIR-H any more. Focusing error, mean (mrad):
    0.087 -> 0.059; of the tracks on L 0.006 to 0.012 (0.10 before), on H 0.077 to 0.107 (as before). Run options, calcRICHYield and source identical.
  - RICH2: the tracks at {0, 49} and {0, 98} still give the warning "its reflection reaches no focal surface", as before.
  - RICH1: only two pairs of numbers of `AllResults` change, the crossing of PDA-H by the tracks at thetaTrnsvrs 0, that have no hits there (the
    enlarged PRI-MIR-H of the re-tracking in doEvalOpticsPerformance); nobody uses them. All the rest is identical.
- 2027-01-02, later: the split RICH1 baseline regenerated again (same `notebooks/optics.nb`, MD5 `d8033f1a4945562fa1440645801165d9`; `src/` of commit `4cd7b5c`
  with the new `src/optics-def-LHCb35Upg2Split-rich1.wl`); the other five are kept. Two kernels at the same time: 7 min, peak 1.1 GB. The notebook of commit
  `405d55f` differs only in comments.
  - New geometry, only sizes (docs/TODO.md, Done): PRI-MIR-H starts just before the end of L, SEC-MIR-L shorter outside, PDA-H and PDA-L a little larger.
  - Hits 1226 -> 1258: the tracks at {248, 0} and {248, 149} mrad have all their light, 192 photons each (176 before). The other tracks have the same photons.
  - Focusing error, mean (mrad): 0.125 -> 0.126; {248, 0} 0.144 -> 0.151, {248, 149} 0.179 -> 0.176, the others as before. Run options, calcRICHYield and source
    identical.
- 2027-01-02, evening: the split RICH1 baseline regenerated (`notebooks/optics.nb` MD5 `755f7fa722835689777d76a8b0a79933`, `src/` of commit `7bfc693` with the
  new `src/optics-def-LHCb35Upg2Split-rich1.wl`); the other five are kept. 8 min, peak 1.1 GB. The back-tracing is now compiled: 8 s (64 s before).
  - New geometry (docs/TODO.md, Done): the spherical mirrors at larger z (PRI-MIR-L 2030 -> 2120, PRI-MIR-H 2100 -> 2130), the flat mirrors turned by 2.5 deg,
    the PDAs at the new focus.
  - Hits 1258 -> 1269: 6, 2 and 2 more on L and 0, 1 and 0 more on H for the tracks at thetaTrnsvrs 124 mrad; the other tracks have the same photons. Every gun
    track has the same number of photons, so the gain of the longer path in the gas (about 13 % on L, 6 % on H) is not seen here.
  - Focusing error, mean (mrad): 0.126 -> 0.133. On L as before or smaller. On H larger near the border ({124, 0} 0.219 -> 0.294, {124, 149} 0.165 -> 0.233) and
    smaller at the large angles ({248, 149} 0.176 -> 0.160, {248, 298} 0.303 -> 0.266). Run options, calcRICHYield and source identical.
  - Back-tracing with the wrong mirror: closer to the true angle than the right one for 2 photons of 1269 (none before).
