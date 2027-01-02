# Clean-up review of optics.nb and its sources, 2026-12-31

Scope: `notebooks/optics.nb`, `notebooks/quarticBackTrace.nb` and, in `src/`, `optics.wl`, `optics-def-LHCb*.wl` (not the three
-gauss files), `quarticBackTrace.wl`, `quarticBackTraceOptics.wl`, `paraxialMatrixOptics.wl`, `pathLengthsOptics.wl`, `thetaPhiFromHit.wl`,
`detectors.wl`, `runControlPanel.wl`. The review was made at commit 59e9dfe, reading only.

Cells: number of the cell in the notebook file (cells inside groups counted one by one) and first characters of its ExpressionUUID.
The numbers change if cells are added or deleted: then use the ExpressionUUID. Line numbers inside a cell count the lines of its code.

"Unused" = read by no active cell, source, test, tool or validation script; names inside strings are included in the search.
Unused functions stay, with the variables that only they use.

**Status (2026-12-31): the sure cases, sections 1 to 3, are deleted, except the rows marked LEFT. The owner answered D1-D16
on the same day (section 4): D3, D5 (cell 112) and D8 are deleted too, the others stay. Section 7 is as it was.** What was deleted, and the checks, are in section 6. The cell numbers and the line numbers in this file are those of before
the deletions (`notebooks/_save/optics--2026-12-31--1251-save.nb`): in the new notebook use the ExpressionUUID.

## 1. Unused variables: sure

| Place | What | Why it can go |
|---|---|---|
| Cells 32 (2e83b53a), 33 (6e45f0fd) | `allAllAllVariables`, `allUsedVariables` | Two lists of names that nothing reads; both cells go. The names that exist nowhere else are in the appendix A |
| Cells 25 (9428a506), 28 (b53b4b45) | Names in the clearing lists: appendix A | The variables no longer exist |
| Cell 44 (9b8ee392), both RICHes | `minZ`, `maxZ`, `maxXAcc`, `maxYAcc`, `minThetaTrsvrsTrack`, `trnsvrsMinAcc`, `thrdDimMinAcc` | Set, never read. `maxXAcc`, `maxYAcc` also in `optics-def-LHCb22Upg1-rich1.wl` 68-69, `-rich2.wl` 66-67, `optics-def-LHCb35Upg2FTDR-rich1.wl` 70-71, `-rich2.wl` 67-68, and in the comment of `optics.wl` 50 |
| Cell 244 (8b4d9d2c), `doEvalOpticsPerformance` | Declared, never used: `plotEllipse`, `plotCircle`, `plott`, `allPlotsOneTrack`, `thisEllipseResult`, `trackFootPrintUV`, `ringRadius`, `ringCenterFitUV`, `ringRadiusFit`, `a$`, `b$`, `c$`, `e$`, `ringCenterUVH`, `ringCenterUVL` | Leftovers of older versions. `trackFootPrintUV` and `ringRadius` are also column names in the strings of `trackResultsNames`: these stay. `a$H` ... `e$L` stay (places in a list assignment) |
| Cell 244 (8b4d9d2c) | Set, never read: `plot1`, `plot2`, `allHitsAnglesAll`, `allPhotonHitsOnTheFS2DSingleTrackGroupedByComponentSave`, `focalLengthNominalMeterH`, `focalLengthNominalMeterL`, `meanAllPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV` | Leftovers of older versions |
| Cell 35 (01c0900c) | `vrtxSecMir` | Never read |
| Cells 43 (b8da3c7e), 47 (96722b49) | `infoPart`, `infoPhot`; the name `thePartSpeeds` inside a `Print` | Never read; the prints of cell 47 stay |
| Cell 55 (62ea5346) | `maxAccR1VerSplit`, `maxAccR2HorSplit` | Never read |
| Cell 83 (b018c81a), `optics.wl` 1336 | `trackMidPath` | Filled, never read |
| Cell 107 (1d77eb48) | `infoSys` | Only in a debug print |
| Cell 110 (8513bafb) | `optSys` | Never read (the rest of the cell: D1) |
| Cells 122 (7056560b), 174 (c598daf0), 176 (cefccfab) | `plViewPoint` (twice); `columnPlaneWidth`; the name `plotHitsOnThePDA3` inside a `Print` | Never read; the plots stay |
| Cells 192 (59978b16), 196 (16d3d231) | `eq` (line `eq=p*xx+q-yy;`) | Never read, and it is not in the list of the `Block` |
| Cells 356 (c326e770), 377 (f3442407) | `oneMradToDegree`; `paramAssoc` | Never read; in 377 `{c,a,b}` is also set twice in a row |
| Cells 404 (9c749dd8), 428 (036a6d19), 437 (fd0db2c9) | the names `view`, `caRef`; `fact` | Never read; the plots and calculations stay |
| Cell 440 (14cd7a33) | `maxHistoHig` (set twice), `numFact` | `numFact` is read only in commented code |
| Definition files 2022, FTDR and split | `edgeParaFSNearRefl`, `edgeParaFSAwayRefl` with their two `reflect0[...]` calls | Never read. `edgeParaFSNear` and `edgeParaFSAway` must stay: `optics.wl` 659-662 writes into them |
| Definition files 2022 and FTDR, `optics.wl` 634 | `secMirNorm3D` | Never read; its comment "used by the back-tracing" is no longer true |
| Definition files 2022 and FTDR | `thickPriMir`, `thickSecMir`; `quartzPlateDist`; `tiltQuartzPlate` (2022 only) | Never read once cell 32 is gone. Keep as a note the comment on the thickness in `SphericalMirror` |
| Definition files split | `centerPriMirReflL`, `centerPriMirReflH` | LEFT: the review was wrong. The run summary of `optics.nb` reads them: it makes the names by adding "L" and "H" to `centerPriMirRefl` (cell 49) |
| Definition files split | `zSecMirLCen`, `xSecMirLCen`, `zSecMirHCen`, `xSecMirHCen` | Never read once cells 25 and 32 are clean |
| `optics.wl` | `z4Step`, `zBoxCen` (1180-1181); message `getTrackGeometry::noPointOnFS` (1417); locals `t` (1268), `numHits` (1413, 1449) | Never read |
| `paraxialMatrixOptics.wl` 650 | local `ringPhotons` | Never used. Also unused, but arguments of functions (left as they are): `thetaTrnsvrs`, `thetaThrdDim` (771), `half` (833) |
| `detectors.wl` 165, `runControlPanel.wl` 60 | locals `file`, `k` | LEFT: they are the counters of a `Do` |

Nothing found in `quarticBackTrace.wl`, `quarticBackTraceOptics.wl`, `pathLengthsOptics.wl`, `thetaPhiFromHit.wl`.

Unused on purpose, they stay: `terMirror`, `thePDAT`, `PDADepth`, `yScreenT`, `zSecMirCen`, `xSecMirCen`, `p4z`; in cell 178 (93cf25d4) the places in list assignments `zPDACenter`, `xPDACenter`, `medianResThetaProj`, `medianResTheta`.

### Unused functions, for information: they stay

- `optics.wl`: `dirVectOrth`, `midPoint`, `circumference`, `calcFlatSecMirFromLowerAngle`, `resX`, `resY`, `trackGen`, `zSphe`, `xSphe`, `ySphe`, `xRect`, `yRect`, `localTrackUnitVectors`, `localPerpUnitVector`, `localThirdUnitVector`, `cherenkovPhotonsRandomGenerate`, `doExecGeneralForwardTrace`, `forwardTrace`, `simul`, `doSimul`, `lightGrid`, `CherenkovPhotonsXY`, `rayFan`, `CherenkovPhotonsXYUniformAlongTrack`, `digitize`, `pixelize`, `execDoCalc`, `calc2009RealRich1Geometry`, `calc2009Rich1Geometry`, `calc2009Rich2Geometry`, `setBoundaryParametersOLD`, `setData2022Rich1`, `setData2009Rich2`, `setData2022Rich2`, `setDataReal2002Rich1`, `setData2009Rich1`.
- `optics.nb`: `optSym` (157), `swapPoint` (216), `formatPointList` (216), `exportSelectedGeneratedCellPDF` (218), `radialize` (232), `piIze` (236), `setDenominator` (236), `ellipseParameters` (239) (cell numbers).
- `detectors.wl`: `RICHSensorChoices` (221).
- `quarticBackTrace.nb`, cells 29-30: `qbtFitSphere`, `qbtFitPlane`, `qbtPhotonPath`, `qbtTraceOnePhoton`, `qbtRealOpticsCheck`, used only by its last cell (see D16).

## 2. Old commented code: sure

| Place | What | Why it can go |
|---|---|---|
| Cells 30 (6091d8d6), 31 (84cf2c7b), 37 (2173d430), 108 (9d486772), 113 (c50ac7b6), 125 (8c45d9c8), 220 (ea68a573), 224 (1d633279), 246 (9023fa29), 271 (f9ae53bf), 284 (ba6e7ce5), 348 (656cde8b), 389 (383cf48d), 406 (dc7b17e9) | Only commented code; heading 223 (INIT) goes with cell 224 | Copies, replaced versions, or calls to names that no longer exist |
| Cell 244 (8b4d9d2c) | 45 blocks and lines | Old versions; the active code is next to them |
| Cells 25 (9428a506), 28 (b53b4b45), 40 (720f7d6a), 44 (9b8ee392), 58 (74eea053), 103 (4fb5b985), 106 (f18925ce), 109 (b2d01dca), 114 (47d2f068), 129 (8bd8299e), 151 (81b49979), 153 (322ff373), 180 (9b5ca915), 188 (06e14455), 214 (e1662784), 217 (6ac5fae1), 230 (b55e61af), 241 (11a02647), 247 (3983a887), 259 (41747541), 260 (76be9263), 310 (0399b3e1), 360 (8bb9c654), 367 (8c2ac6d1), 376 (253e59ef), 403 (53c8ebf7), 409 (5aebff18), 426 (e90694eb), 427 (b3dc9592), 440 (14cd7a33) | Single lines: old prints, exports, plot options, clearing lines | Not used any more; dated notes, formulas and explanations stay |
| `optics.wl` 320-375 | Old `myFocalSurfaceAnalyze` | The active version is below it |
| `optics.wl`, other places | "Garbage" `reflect3D` (447-454), old prints (580-602), old `Message` lines (1481-1506), old `setData2022Rich1` (1922-1940), single lines | Replaced |
| `optics-def-LHCb35Upg2Split-rich1.wl`, `-rich1-divergentL.wl`, `-rich2.wl` | 17 lines each: old `shiftThePDAL/H`, `theShiftOfThePDAL/H`, "rubbish" lines | Replaced by `shiftAlongTilt`. The note of 2026-12-22 stays, reworded, because it refers to these lines |
| `optics-def-LHCb22Upg1-rich2.wl` | One line (`deltaSph...`) | Leftover |

All the places, line by line, are in the appendix B.

## 3. Empty and debug-only cells: sure

| Cell | What | What would be lost |
|---|---|---|
| 51 (d7ebbe39), 195 (b2baa131), 252 (bc25eab1), 401 (d7932d13) | Empty | Nothing |
| 99 (8532369a) | Old saved output, with the old name `opticsVersion` | Nothing |
| 40 (720f7d6a), 41 (eaa06a80) | List of names found by pattern | A debug list |
| 93 (279a4d92), 230 (b55e61af) | Debug prints | A debug print |
| 115 (2ceb2dbd) | Geometry print | Nothing: cell 214 prints the same |
| 412 (8c54d89f) | Repeats the second statement of cell 411 | Nothing |
| 236 (43473be5), 239 (a88415e9), 243 (80c700fc) | The `debugPrint` examples and lines only | Nothing; the `SetOptions` of 243 stays |

## 4. Doubtful: yes = delete

|  | Question | Answer |
|---|---|---|
| D1 | `trackPathLength`, `allTracks` (cell 83 (b018c81a), `optics.wl` 1335, 1429), `opticalSystemLHCbRICHSave` (110 (8513bafb)), `integratedFullYieldPerMeter` (44 (9b8ee392)): read only in the last "work" section. Delete them? | Keep |
| D2 | Cell 176 (cefccfab), line 7: the same note on `onTheFS` that was deleted in cell 180. Delete it too? | Keep |
| D3 | The commented `Unprotect`, `Remove`, `Clear` of `onTheFS` in cells 176 (cefccfab), 180 (9b5ca915). Delete them? | Delete: done |
| D4 | `optics.wl` 2046-2280: old RICH1 geometries, all commented (`setDataHorizontalRich1`, `setDataNewVerticalRich1A` to `E`: "good but no more useful"). They hold old numbers. Delete them? | Keep |
| D5 | Cell 59 (b9791d3b) (paraboloid, to be finished) and cell 112 (67689234) (matrix trials, replaced by PARAXIAL MATRIX). Delete them? | Delete only cell 112: done |
| D6 | The commented slider ranges in cell 417 (fecfd5a7) (MANIPULATE) and the text cell 419 (fa44fe03). Delete them? | Keep |
| D7 | Definition files: the commented `Resonate[`, `Transmittance->0.5`, `sizeTrnsvrsTerMir=500`, `sizeTrnsvrsScreenT=430.`. Delete them? | Keep |
| D8 | The package attempt in `optics.wl` (26, 2284-2286), the commented box limits in cell 155 (876419fd) and conditions in cell 280 (75df60e7). Delete them? | Delete: done |
| D9 | The cells with only a dated comment, 63 (ff0c4633), 65 (1a67f7e9), 68 (d41b58de), 70 (9bd61568), 77 (6f0cd780), with the headings 60-70. Heading 67 (607ad08f), "rich1- missing", is out of date. Delete them? | Keep |
| D10 | The check cells 38 (f85250d4), 39 (22a648a4), 45 (1073a112), 50 (bc084503), 109 (b2d01dca), 111 (391dbc8d), 164 (af18d703), `checkNewCreatedSymbols[]` in 20 (8426a12a), 407 (1265d939), and cell 114 (47d2f068) except its line with the number of rays. Delete them? | Keep |
| D11 | The "TO DO" banners 186 (5fea7b72), 188 (06e14455) with the headings 183-187, and the text cell 194 (ff15cc1f) (values of an old run). Delete them? | Keep |
| D12 | The views of the focus scan, 365 (2dd549aa), 366 (2a50eefb), 367 (8c2ac6d1), 368 (6fddf483), 369 (c110293c), 371 (61427c91), 372 (a768ed40), 374 (00cd6033), 375 (23593c05), and of the 3D figure, 390 (9b7f584b), 394 (968519a1), 395 (b0800f47), 396 (7817db0a), 397 (cd9aa7e4), 398 (6cc3480e), 399 (7afe5c62), 400 (32a54839) (394 and 395 are nearly equal). Delete them? | Keep |
| D13 | Cells 410 (2a68525a), 411 (9e93b164), 413 (f547e941) ("OPTIMIZE - to be fixed"). Delete them? | Keep |
| D14 | Cells 433 (07b988a5), 434 (99ebfbee), 435 (954f46c8), 436 (d3fdfc83), 437 (fd0db2c9), 438 (1069f361) ("Altre prove estimate"). Delete them? | Keep |
| D15 | Cell 277 (5440d3a7) with heading 276 (`focusingErrorAngleRingAllRICH1`, `...RICH2`): it looks like a comparison by hand of two runs. Delete it? | Keep |
| D16 | `quarticBackTrace.nb`: its code is now in the package, in `optics.nb` and in the tests. Delete the notebook? | Keep |

## 5. Totals

|  |  |
|---|---|
| Cells in `optics.nb` | 491, of which 49 in the last "work" section (35 non-evaluatable; none elsewhere) |
| Unused variables, sure | about 70, plus 51 names in the lists of cells 25 and 28 and 65 in the list of cell 32 |
| Commented code, sure | 211 comments, 479 lines, 24772 characters |
| Commented code, doubtful or to keep | 260 comments, 145 of them in the old RICH1 geometries (D4) |
| Empty cells and old outputs, sure | 5 |
| Debug cells, sure | 6 |

## 6. What was deleted on 2026-12-31, and the order

| Where | What |
|---|---|
| `optics.nb` | 28 cells: 4 empty, 1 old output, 14 with only commented code and their heading 223, 6 debug, 2 lists of names. 49 cells edited: 98 comments, 52 variables (three of them in the deleted cells), the names of the clearing lists. 491 to 463 cells, 5976 to 5564 lines of code |
| `optics.wl` (and `optics-native.wl`) | 42 comments, 5 variables, one message and the line that filled `trackMidPath`: 195 lines fewer |
| Definition files split (3) | 17 comments, 6 variables each: 36 lines fewer each |
| Definition files 2022 and FTDR (4) | 8 or 9 variables each, one comment: 12 to 15 lines fewer each |
| `paraxialMatrixOptics.wl` | one local variable |

Left, besides the two rows above: the local `w` of `localTrackUnitVectors` (it was read only by a deleted comment), the heading "general" of
`optics.wl` (now empty), the comments `(*thickPriMir,*)`, `(*thickSecMir,*)` inside the mirrors, `maxXAcc`, `maxYAcc` and the others in the old unused
functions, and the butterfly and gauss files.

Checks: the active code differs only in the intended statements; `BuildTopLevelSourceFromNative.ps1 -Case optics -Check`; all the tests (140);
the six optics runs, all in agreement with the reference results (`CompareOpticsRuns.wls`, relative tolerance 1e-9). The runs do not reach the cells after the
title OPTICS OPTIMIZATION: there only the parsed code was compared.

Then, after the owner's answers (462 cells):

- D3: the line `(*Unprotect[onTheFS];Remove[onTheFS];Clear[onTheFS];*)(*!@#$%*)` in cells 176 and 180;
- D5: cell 112, all commented code; the two names in it are in no other place;
- D8: in `optics.wl` (and `optics-native.wl`) the commented `BeginPackage`, `Begin`, `End`, `EndPackage`; the comment that says why the package does not
  work stays, in both places. In cell 155 the three commented box limits with their title; in cell 280 the two commented conditions.

In the same step the owner's change of cells 192 (59978b16) and 196 (16d3d231) was taken from the test copy: their code is now inside
`If[(detectorFamily=="LHCb")&&(iRICH==1),...]` and `...(iRICH==2)`; and the panel choice `whichOptics` is `LHCb22Upg1` (it was `LHCb35Upg2Split`).

Checks of this step: the active code is the same before and after, apart from the owner's two cells; the check of the derived source; the quick tests (125); the FTDR
runs of RICH1 and RICH2, in agreement with the reference results: together they evaluate both cells of the owner.

The order proposed by the review:

| Step | What | Checks |
|---|---|---|
| 1 | Empty cells, old output, cells with only commented code | Active code identical before and after; quick tests |
| 2 | Commented code inside cells and sources | The same |
| 3 | Unused variables | All tests and the six optics runs (`validation/RunOpticsCheck.ps1`, about 16 min), results identical to the baselines |
| 4 | Debug cells and the doubtful ones accepted | The same as step 3; the runs can be shared with it |

Every change in `optics.wl` is made also in `validation/native-sources/optics-native.wl` and checked with
`BuildTopLevelSourceFromNative.ps1 -Case optics -Check`. One commit per step.

## 7. Looks wrong, not corrected

2027-01-02: corrected, except cell 280 (it was not in the list of open items; its TO FIX comment stays); see `docs/TODO.md`, Done.

- Cell 356 (c326e770): it sets `debugPrintEnabledFlag=False`, so the "debug print" choice of the panel is off in all later cells.
- Cells 433 (07b988a5), 434 (99ebfbee): `a` and `b` already have values from cell 377, so the distribution fit stays unevaluated (seen in a small separate test with the same call).
- Cell 442 (9ceb80ef) (RAYLEIGH): it uses `mySourceLine`, which is set nowhere, and overwrites `analyzedSystem`.
- Cells 411 (9e93b164), 413 (f547e941): the plots are calculated but not shown, because of the `;` (412, the same, is deleted).
- Cells 38 (f85250d4), 39 (22a648a4), 50 (bc084503): they print the geometry before the definition file is loaded (cell 75).
- Cell 440 (14cd7a33): it sets `a` and `b` for the whole kernel.
- Cell 280 (75df60e7): `limitThetaAngle` is set only in a switched-off cell (already noted there).
- (Closed) Definition files: `secMirNorm3D` is deleted with its comment; the comment on `centerPriMirReflL/H` is right (section 1).

## Appendix A. Names that exist only in the lists

Cell 25 (9428a506): `dirTheScreen2HPara`, `dirTheScreen2HPerp`, `dirTheScreen2LPara`, `dirTheScreen2LPerp`, `dirVectScreenHAngleDegree`, `dirVectScreenL`, `dirVectScreenLAngleDegree`, `elev2DPnt`, `elevateCoordSystDegree`, `numStepsThrdDim`, `numStepsTrnsvrs`, `rEndPriMirPho`, `theTrackOrigin`, `tiltScreenHDegree`, `tiltScreenLDegree`, `tiltTheViewRotTra2D`, `tiltTheViewRotTra3DZ0`, `tracedPointsPriMir`, `tracedPointsPriMir1`, `tracedPointsPriMir2`, `xScreenHBot`, `xScreenHBot2`, `xScreenHCen`, `xScreenHCen2`, `xScreenHTop`, `xScreenHTop2`, `xScreenLBot`, `xScreenLBot2`, `xScreenLCen`, `xScreenLCen2`, `xScreenLTop`, `xScreenLTop2`, `xTransl`, `zScreenBot`, `zScreenCen`, `zScreenHBot`, `zScreenHBot2`, `zScreenHCen`, `zScreenHCen2`, `zScreenHTop`, `zScreenHTop2`, `zScreenLBot`, `zScreenLBot2`, `zScreenLCen`, `zScreenLCen2`, `zScreenLTop`, `zScreenLTop2`, `zScreenTop`, `zTransl`.

Cell 28 (b53b4b45): `deltaRadiusH`, `deltaRadiusL`.

Cell 32 (2e83b53a): `apertureH`, `apertureL`, `centerPriMir3DH`, `centerPriMir3DL`, `centerSecMir3DH`, `centerSecMir3DL`, `centerSecMirH`, `centerSecMirL`, `centerSecMirReflH`, `centerSecMirReflL`, `delta1PriMirHThirdDim`, `delta2PriMirHThirdDim`, `dirVectPriMirAngleDegreeH`, `dirVectPriMirAngleDegreeL`, `dirVectPriMirAxisH`, `dirVectPriMirAxisL`, `dirVectPriMirH`, `dirVectPriMirL`, `dirVectScreenAngleDegreeH`, `dirVectScreenAngleDegreeL`, `dirVectScreenAxisH`, `dirVectScreenAxisL`, `dirVectSecMirAngleDegreeH`, `dirVectSecMirAngleDegreeL`, `dirVectSecMirAxisH`, `dirVectSecMirAxisL`, `dirVectSecMirH`, `dirVectSecMirL`, `focalSurfaceNumberH`, `focalSurfaceNumberL`, `priMirrorNumberH`, `priMirrorNumberL`, `quartzPlateNumberH`, `quartzPlateNumberL`, `radiusTerMir`, `secMirrorNumberH`, `secMirrorNumberL`, `shiftThePDAH`, `shiftThePDAL`, `sizeThirdDimPriMir`, `sizeThirdDimPriMir0`, `sizeThirdDimPriMirH`, `sizeThirdDimPriMirL`, `sizeThirdDimScreen0`, `sizeThirdDimScreenH`, `sizeThirdDimScreenL`, `sizeThirdDimScreenT`, `sizeThirdDimSecMir0`, `sizeThirdDimSecMirH`, `sizeThirdDimSecMirL`, `sizeThirdDimTerMir`, `terMirrorNumberH`, `terMirrorNumberL`, `thetaMinPriMirH`, `thetaMinSecMirH`, `thetaMinSecMirL`, `thirdDimAcc`, `xVrtxPriMirH`, `xVrtxPriMirL`, `xVrtxSecMirH`, `xVrtxSecMirL`, `zVrtxPriMirH`, `zVrtxPriMirL`, `zVrtxSecMirH`, `zVrtxSecMirL`.

## Appendix B. The commented code to delete, place by place

Beginning of each comment. Cells 37, 108 and 348 are not in the table: their few words are not counted as code.

| Place | Line | Characters | Beginning |
|---|---|---|---|
| cell 25 (9428a506) | 37 | 41 | `(*superClearSet[plot,True,"",1,1,True];*)` |
| cell 25 (9428a506) | 43 | 52 | `(*superClearSet[p2z];superClearSet[p4z];!@#$%check*)` |
| cell 25 (9428a506) | 44 | 41 | `(*superClearSet[debugPrintEnabledFlag];*)` |
| cell 28 (b53b4b45) | 4 | 38 | `(*setProtection[apertPriMirH,False];*)` |
| cell 28 (b53b4b45) | 5 | 38 | `(*setProtection[apertPriMirL,False];*)` |
| cell 28 (b53b4b45) | 13 | 24 | `(*ClearAll[myOpticsH];*)` |
| cell 28 (b53b4b45) | 14 | 24 | `(*ClearAll[myOpticsL];*)` |
| cell 28 (b53b4b45) | 15 | 31 | `(*ClearAll[priMirrorH,False];*)` |
| cell 28 (b53b4b45) | 16 | 31 | `(*ClearAll[priMirrorL,False];*)` |
| cell 28 (b53b4b45) | 21 | 31 | `(*ClearAll[secMirrorH,False];*)` |
| cell 28 (b53b4b45) | 22 | 31 | `(*ClearAll[secMirrorL,False];*)` |
| cell 28 (b53b4b45) | 23 | 30 | `(*ClearAll[terMirror,False];*)` |
| cell 28 (b53b4b45) | 24 | 28 | `(*ClearAll[thePDAH,False];*)` |
| cell 28 (b53b4b45) | 25 | 28 | `(*ClearAll[thePDAL,False];*)` |
| cell 28 (b53b4b45) | 26 | 28 | `(*ClearAll[thePDAT,False];*)` |
| cell 30 (6091d8d6) | 1 | 605 | `(* Map[Unprotect,Complement[Join[ Names["tiltQuartz*"],Names["tiltPriMir*"],N...` |
| cell 31 (84cf2c7b) | 1 | 25 | `(*doResetAllVariables[]*)` |
| cell 40 (720f7d6a) | 6 | 23 | `(*Names["Global'x*"],*)` |
| cell 40 (720f7d6a) | 7 | 23 | `(*Names["Global'z*"],*)` |
| cell 40 (720f7d6a) | 13 | 28 | `(*,Names["$*"],Names["*$"]*)` |
| cell 44 (9b8ee392) | 6 | 176 | `(*Unprotect[zBoxMax,zMax,zFrstCentralEdgePrimaryMirror,zMin,zBoxMin,zBoxMinYM...` |
| cell 44 (9b8ee392) | 7 | 175 | `(*ClearAll[zBoxMax,zMax,zFrstCentralEdgePrimaryMirror,zMin,zBoxMin,zBoxMinYMi...` |
| cell 44 (9b8ee392) | 16 | 81 | `(*theSensorPitch=1; (* mm *) thetaMinPriMir=0.0; radiusSecMir=0.0; pixelSize=...` |
| cell 44 (9b8ee392) | 99 | 174 | `(*Protect[zBoxMax,zMax,zFrstCentralEdgePrimaryMirror,zMin,zBoxMin,zBoxMinYMin...` |
| cell 58 (74eea053) | 6 | 10 | `(*rad=1;*)` |
| cell 103 (4fb5b985) | 1 | 35 | `(*Print@Column@Sort@Options[Ray];*)` |
| cell 106 (f18925ce) | 1 | 22 | `(*On[Solve::nongen];*)` |
| cell 109 (b2d01dca) | 1 | 33 | `(*Print[opticalSystemLHCbRICH];*)` |
| cell 113 (c50ac7b6) | 1 | 205 | `(* mySource=DeleteCases[mySource,x_/;x==Null]; debugPrint["numRandomPhotons =...` |
| cell 113 (c50ac7b6) | 8 | 43 | `(*mySource=AppendTo[mySource,mySourceAdd]*)` |
| cell 113 (c50ac7b6) | 9 | 32 | `(*debugPrintEnabledFlag=False;*)` |
| cell 113 (c50ac7b6) | 10 | 56 | `(*Print[" mySource : ",mySource];*)` |
| cell 113 (c50ac7b6) | 11 | 37 | `(*Print@AnalyzeSystem[tracedTrack];*)` |
| cell 114 (47d2f068) | 6 | 52 | `(*printD@TableForm@nf1@opticalSystemLHCbRICH[[1]];*)` |
| cell 125 (8c45d9c8) | 2 | 465 | `(*If[(whichOptics=="LHCb35Upg2Split") , plL=OpticalLayout[opticalSystemLHCbRI...` |
| cell 129 (8bd8299e) | 15 | 47 | `(*PlotRange->Join[plotRange2D,{-2000,+2000}],*)` |
| cell 151 (81b49979) | 27 | 960 | `(* Style[Point[{centerPriMir[[1]],centerPriMir[[2]]}],Blue,PointSize[.03]], S...` |
| cell 153 (322ff373) | 11 | 38 | `(*RayChoice->{SurfaceNumber->{All}},*)` |
| cell 153 (322ff373) | 15 | 37 | `(*Print@Rotate[Show@plot3,\[Pi]/2];*)` |
| cell 180 (9b5ca915) | 36 | 84 | `(*Print[Rotate[Show[Graphics[Point[raysOnTheFS2D],AspectRatio->Automatic]],Pi...` |
| cell 188 (06e14455) | 3 | 27 | `(*Get[ARCHitsAnalysis.wl]*)` |
| cell 214 (e1662784) | 4 | 199 | `(*Export[$dirOut<>$PathnameSeparator<>"opticalSystemDefVars-a-"<>tagString<>"...` |
| cell 217 (6ac5fae1) | 3 | 59 | `(*exportOpticsGeometry["optics-geometry-all_"<>tagString]*)` |
| cell 220 (ea68a573) | 1 | 55 | `(*Column@Sort@Flatten[{Options[Ray],Options[Source]}]*)` |
| cell 224 (1d633279) | 1 | 186 | `(*SetAttributes[varianceChecked,Listable];(*to fix variance*) varianceChecked...` |
| cell 230 (b55e61af) | 2 | 32 | `(*Clear["*thisGraphicsInset*"]*)` |
| cell 241 (11a02647) | 45 | 25 | `(*thisEllipseResult={};*)` |
| cell 241 (11a02647) | 82 | 35 | `(*debugPrintD["Only plotCircle"];*)` |
| cell 244 (8b4d9d2c) | 198 | 34 | `(*debugPrint@Row[{plot1,plot2}];*)` |
| cell 244 (8b4d9d2c) | 209 | 46 | `(*Tally[allPhotonHitsOnTheFS2D[[All,2;;3]]];*)` |
| cell 244 (8b4d9d2c) | 219 | 76 | `(*Print[" # of photons in simulated tracks - original : \n",Drop[tmp,-1]];*)` |
| cell 244 (8b4d9d2c) | 309 | 48 | `(*If[Length@w==1,trackId=Round[First@First@w]]*)` |
| cell 244 (8b4d9d2c) | 390 | 51 | `(*If[Length@allPhotonHitsOnTheFS2DSingleTrackH>0,*)` |
| cell 244 (8b4d9d2c) | 394 | 66 | `(*debugPrintD@(ComponentDescription/.priMirrorH[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 396 | 66 | `(*debugPrintD@(ComponentDescription/.priMirrorH[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 397 | 66 | `(*debugPrintD@(ComponentDescription/.secMirrorH[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 399 | 66 | `(*debugPrintD@(ComponentDescription/.secMirrorH[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 400 | 63 | `(*debugPrintD@(ComponentDescription/.thePDAH[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 402 | 63 | `(*debugPrintD@(ComponentDescription/.thePDAH[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 420 | 51 | `(*If[Length@allPhotonHitsOnTheFS2DSingleTrackL>0,*)` |
| cell 244 (8b4d9d2c) | 424 | 66 | `(*debugPrintD@(ComponentDescription/.priMirrorL[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 426 | 66 | `(*debugPrintD@(ComponentDescription/.priMirrorL[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 427 | 66 | `(*debugPrintD@(ComponentDescription/.secMirrorL[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 429 | 66 | `(*debugPrintD@(ComponentDescription/.secMirrorL[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 430 | 63 | `(*debugPrintD@(ComponentDescription/.thePDAL[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 432 | 63 | `(*debugPrintD@(ComponentDescription/.thePDAL[[4]][[2]][[1]]);*)` |
| cell 244 (8b4d9d2c) | 497 | 133 | `(*allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV=Map[swapTheXYCoords,all...` |
| cell 244 (8b4d9d2c) | 535 | 130 | `(*miniBanner["allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth -->> ((numAzi...` |
| cell 244 (8b4d9d2c) | 536 | 77 | `(*debugPrintD@TableForm[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuth];*)` |
| cell 244 (8b4d9d2c) | 539 | 124 | `(*miniBanner["allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUV -->> ( (num...` |
| cell 244 (8b4d9d2c) | 626 | 267 | `(*, If[(Norm[ringRadiusFit-ringRadius]>1)\|\|(Norm[ringCenterFitUV-trackFootP...` |
| cell 244 (8b4d9d2c) | 681 | 80 | `(*iCntRealSourceAzimuth=associateOrderNumberToAzimuthSector[[unsortedAziCnt]];*)` |
| cell 244 (8b4d9d2c) | 688 | 141 | `(*Flatten[Outer[{#1,#2}&, MinMax[photonHits2DSingleTrackSingleAzimuthUVH[[1]]...` |
| cell 244 (8b4d9d2c) | 694 | 55 | `(*Transpose[photonHits2DSingleTrackSingleAzimuthUVH];*)` |
| cell 244 (8b4d9d2c) | 707 | 247 | `(*super debug debugPrint[" START azimuth number : ",unsortedAziCnt," thisAzim...` |
| cell 244 (8b4d9d2c) | 733 | 67 | `(*<>ToString[Rationalize@Round[thisAzimuthAngle/Pi,0.1]]<>"\[Pi]"*)` |
| cell 244 (8b4d9d2c) | 741 | 31 | `(*Print["Only plotCircle H"];*)` |
| cell 244 (8b4d9d2c) | 744 | 29 | `(*debugPrint[Show[plottH]];*)` |
| cell 244 (8b4d9d2c) | 895 | 119 | `(*Print[" approx median spread on the FS (sigma2D) radialized (mm) = ",nf[med...` |
| cell 244 (8b4d9d2c) | 897 | 129 | `(*Print[" approx median effect. PSF angle sigma2D/fEff radialized (mrad) = ",...` |
| cell 244 (8b4d9d2c) | 906 | 70 | `(*debugPrintD[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH];*)` |
| cell 244 (8b4d9d2c) | 910 | 772 | `(*If[Min[numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVH]>1, psfVariXYH=...` |
| cell 244 (8b4d9d2c) | 944 | 80 | `(*iCntRealSourceAzimuth=associateOrderNumberToAzimuthSector[[unsortedAziCnt]];*)` |
| cell 244 (8b4d9d2c) | 951 | 141 | `(*Flatten[Outer[{#1,#2}&, MinMax[photonHits2DSingleTrackSingleAzimuthUVL[[1]]...` |
| cell 244 (8b4d9d2c) | 970 | 247 | `(*super debug debugPrint[" START azimuth number : ",unsortedAziCnt," thisAzim...` |
| cell 244 (8b4d9d2c) | 998 | 67 | `(*<>ToString[Rationalize@Round[thisAzimuthAngle/Pi,0.1]]<>"\[Pi]"*)` |
| cell 244 (8b4d9d2c) | 1006 | 31 | `(*Print["Only plotCircle L"];*)` |
| cell 244 (8b4d9d2c) | 1009 | 29 | `(*debugPrint[Show[plottL]];*)` |
| cell 244 (8b4d9d2c) | 1158 | 119 | `(*Print[" approx median spread on the FS (sigma2D) radialized (mm) = ",nf[med...` |
| cell 244 (8b4d9d2c) | 1160 | 129 | `(*Print[" approx median effect. PSF angle sigma2D/fEff radialized (mrad) = ",...` |
| cell 244 (8b4d9d2c) | 1168 | 70 | `(*debugPrintD[allPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL];*)` |
| cell 244 (8b4d9d2c) | 1172 | 772 | `(*If[Min[numPhotonHitsOnTheFS2DSingleTrackGroupedByAzimuthUVL]>1, psfVariXYL=...` |
| cell 244 (8b4d9d2c) | 1311 | 147 | `(*(*nothing to do here?*) (*number of channels per half-detector*) sidea=1000...` |
| cell 246 (9023fa29) | 2 | 76 | `(*debugPrintD[input__]:=Module[{},If[debugPrintEnabledFlag,printD[input]]]*)` |
| cell 247 (3983a887) | 16 | 32 | `(*doEvalOpticsPerformanceNew[]*)` |
| cell 259 (41747541) | 14 | 60 | `(*LabelingFunction->(Callout[#1[[3]],Automatic,"pippo"]&),*)` |
| cell 259 (41747541) | 15 | 125 | `(*LabelingFunction->(Placed [Panel [#1,FrameMargins ->0],Above ]& ), *)` |
| cell 260 (76be9263) | 11 | 52 | `(*LabelingFunction->(Callout[#1[[3]],Automatic]&),*)` |
| cell 271 (f9ae53bf) | 1 | 180 | `(*Print@Dimensions@ellipseAllResults; TableForm[First@Chop@Keys@ellipseAllRes...` |
| cell 284 (ba6e7ce5) | 1 | 228 | `(* (*HELP*) aaa=results; Save[FileNameJoin[{$dirOut,"mycalculation.txt"}],aaa...` |
| cell 310 (0399b3e1) | 2 | 58 | `(*raysMirror=If[whichOptics=="LHCb35Upg2Split","L","M"];*)` |
| cell 360 (8bb9c654) | 14 | 77 | `(*traced=TurboTrace[opticalSystemLHCbRICHFindFocus,SequentialTrace->False];*)` |
| cell 367 (8c2ac6d1) | 2 | 139 | `(*resFocusSaveThree=resFocus; resSpotSizeSaveThree=resSpotSize; allSourcesSav...` |
| cell 367 (8c2ac6d1) | 11 | 79 | `(*printD[FullForm/@First/@{resFocus,resSpotSize,allSources,allTracedTracks}];*)` |
| cell 376 (253e59ef) | 5 | 53 | `(*colors={Red,Blue,Green,Orange,Purple,Cyan,Black};*)` |
| cell 389 (383cf48d) | 1 | 144 | `(*Length@resFocus sortdata=Partition[resFocus,numPhoInAzimuth]; Dimensions@so...` |
| cell 389 (383cf48d) | 8 | 320 | `(*optimizedFocalSurfacePointsbroken=Graphics3D[ (*{Red, PointSize[0.005],Poin...` |
| cell 403 (53c8ebf7) | 6 | 68 | `(*AxesLabel->{Style[(mm),Bold],Style[(mm),Bold],Style[(mm),Bold]},*)` |
| cell 403 (53c8ebf7) | 13 | 37 | `(*FrameStyle->Directive[Orange,12],*)` |
| cell 406 (dc7b17e9) | 2 | 146 | `(*stateVars={params,data,fitResult,cache,myFunction}; DumpSave["state.mx",sta...` |
| cell 409 (5aebff18) | 6 | 46 | `(*sysAna=AnalyzeSystem[sys,RayPointSize->4];*)` |
| cell 409 (5aebff18) | 7 | 37 | `(*imagefocus=FindFocalSurface[sys];*)` |
| cell 426 (e90694eb) | 4 | 81 | `(*calcRICHYield["C4F10",lambdaMin,lambdaMax,1,"ZERO",nominalLengthRich1...` |
| cell 426 (e90694eb) | 5 | 84 | `(*calcRICHYield["C4F10",lambdaMin,lambdaMax,1,"SIPMFBK",nominalLengthRi...` |
| cell 426 (e90694eb) | 6 | 81 | `(*calcRICHYield["C1F04",lambdaMin,lambdaMax,2,"ZERO",nominalLengthRich2...` |
| cell 426 (e90694eb) | 7 | 84 | `(*calcRICHYield["C1F04",lambdaMin,lambdaMax,2,"SIPMFBK",nominalLengthRi...` |
| cell 427 (b3dc9592) | 39 | 83 | `(*Export[$dirOut<>$PathnameSeparator<>"chroma-cut-"<>fileNameTag<>".pdf",%,"P...` |
| cell 440 (14cd7a33) | 71 | 425 | `(* Print[Histogram[ Evaluate[ Table[1/Cos[0.001*tpl[thePartMasses[[i]], pp, w...` |
| `optics-def-LHCb22Upg1-rich2.wl` | 159 | 19 | `(*deltaSphMirr=0;*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 39 | 16 | `(*p4z=1075+50;*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 62 | 24 | `(*sizeTrnsvrsPriMir=0;*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 222 | 27 | `(* theShiftOfThePDAL=-20;*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 223 | 26 | `(* theShiftOfThePDAH=-1;*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 224 | 105 | `(* shiftThePDAL[d_]:={zScreenL=N[zScreenL+d*Cos[tiltScreenL]],xScreenL=N[xScr...` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 225 | 105 | `(* shiftThePDAH[d_]:={zScreenH=N[zScreenH+d*Cos[tiltScreenH]],xScreenH=N[xScr...` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 231 | 25 | `(*theShiftOfThePDAL=0.;*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 232 | 25 | `(*theShiftOfThePDAH=0.;*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 233 | 85 | `(*shiftThePDAL[d_]={N[zScreenL+d*Cos[tiltScreenL]],N[xScreenL+d*Sin[tiltScree...` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 234 | 85 | `(*shiftThePDAH[d_]={N[zScreenH+d*Cos[tiltScreenH]],N[xScreenH+d*Sin[tiltScree...` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 401 | 41 | `(*=shiftThePDAL[theShiftOfThePDAL][[1]]*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 402 | 41 | `(*=shiftThePDAL[theShiftOfThePDAL][[2]]*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 414 | 41 | `(*=shiftThePDAH[theShiftOfThePDAH][[1]]*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 415 | 41 | `(*=shiftThePDAH[theShiftOfThePDAH][[2]]*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 505 | 31 | `(*radiusPriMir=radiusPriMirL;*)` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 506 | 98 | `(*calcSphericalPrimaryMirror[sizeTrnsvrsPriMirL,tiltPriMirL ,radiusPriMirL,th...` |
| `optics-def-LHCb35Upg2Split-rich1-divergentL.wl` | 507 | 23 | `(*centerPriMir={0,0};*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 39 | 16 | `(*p4z=1075+50;*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 62 | 24 | `(*sizeTrnsvrsPriMir=0;*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 221 | 27 | `(* theShiftOfThePDAL=-20;*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 222 | 26 | `(* theShiftOfThePDAH=-1;*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 223 | 105 | `(* shiftThePDAL[d_]:={zScreenL=N[zScreenL+d*Cos[tiltScreenL]],xScreenL=N[xScr...` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 224 | 105 | `(* shiftThePDAH[d_]:={zScreenH=N[zScreenH+d*Cos[tiltScreenH]],xScreenH=N[xScr...` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 230 | 25 | `(*theShiftOfThePDAL=0.;*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 231 | 25 | `(*theShiftOfThePDAH=0.;*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 232 | 85 | `(*shiftThePDAL[d_]={N[zScreenL+d*Cos[tiltScreenL]],N[xScreenL+d*Sin[tiltScree...` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 233 | 85 | `(*shiftThePDAH[d_]={N[zScreenH+d*Cos[tiltScreenH]],N[xScreenH+d*Sin[tiltScree...` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 400 | 41 | `(*=shiftThePDAL[theShiftOfThePDAL][[1]]*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 401 | 41 | `(*=shiftThePDAL[theShiftOfThePDAL][[2]]*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 413 | 41 | `(*=shiftThePDAH[theShiftOfThePDAH][[1]]*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 414 | 41 | `(*=shiftThePDAH[theShiftOfThePDAH][[2]]*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 504 | 31 | `(*radiusPriMir=radiusPriMirL;*)` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 505 | 98 | `(*calcSphericalPrimaryMirror[sizeTrnsvrsPriMirL,tiltPriMirL ,radiusPriMirL,th...` |
| `optics-def-LHCb35Upg2Split-rich1.wl` | 506 | 23 | `(*centerPriMir={0,0};*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 39 | 16 | `(*p4z=1075+50;*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 53 | 24 | `(*sizeTrnsvrsPriMir=0;*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 192 | 27 | `(* theShiftOfThePDAL=-20;*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 193 | 26 | `(* theShiftOfThePDAH=-1;*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 194 | 105 | `(* shiftThePDAL[d_]:={zScreenL=N[zScreenL+d*Cos[tiltScreenL]],xScreenL=N[xScr...` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 195 | 105 | `(* shiftThePDAH[d_]:={zScreenH=N[zScreenH+d*Cos[tiltScreenH]],xScreenH=N[xScr...` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 201 | 25 | `(*theShiftOfThePDAL=0.;*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 202 | 25 | `(*theShiftOfThePDAH=0.;*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 203 | 85 | `(*shiftThePDAL[d_]={N[zScreenL+d*Cos[tiltScreenL]],N[xScreenL+d*Sin[tiltScree...` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 204 | 85 | `(*shiftThePDAH[d_]={N[zScreenH+d*Cos[tiltScreenH]],N[xScreenH+d*Sin[tiltScree...` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 372 | 41 | `(*=shiftThePDAL[theShiftOfThePDAL][[1]]*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 373 | 41 | `(*=shiftThePDAL[theShiftOfThePDAL][[2]]*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 385 | 41 | `(*=shiftThePDAH[theShiftOfThePDAH][[1]]*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 386 | 41 | `(*=shiftThePDAH[theShiftOfThePDAH][[2]]*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 476 | 31 | `(*radiusPriMir=radiusPriMirL;*)` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 477 | 98 | `(*calcSphericalPrimaryMirror[sizeTrnsvrsPriMirL,tiltPriMirL ,radiusPriMirL,th...` |
| `optics-def-LHCb35Upg2Split-rich2.wl` | 478 | 23 | `(*centerPriMir={0,0};*)` |
| `optics.wl` | 167 | 531 | `(*checkNewCreatedSymbolsWithOpt[how_:"short"] := ( names1 = Names["Global'*"]...` |
| `optics.wl` | 320 | 3964 | `(*(*-------------------------------------------------------------------------...` |
| `optics.wl` | 448 | 232 | `(*reflect3D[point_,planeAxis_]:=Module[{k,pp,tSol,pointIntersect}, pp=point+t...` |
| `optics.wl` | 580 | 477 | `(*printD@zPriMirMinVar; printD@xPriMirMinVar; printD@zPriMirMaxVar; printD@xP...` |
| `optics.wl` | 666 | 149 | `(*Print[" Tilt PD-PLANE (with respect to the beam-line :=: negative z-axis) D...` |
| `optics.wl` | 711 | 51 | `(*Print[Histogram[phi]]; Print[Histogram[theta]];*)` |
| `optics.wl` | 729 | 81 | `(*w=Normalize[Cross[Normalize[{theTrackDir[[1]],theTrackDir[[2]],0}],{0,0,1}]...` |
| `optics.wl` | 730 | 39 | `(*Print[Norm[w-localPerpUnitVector]];*)` |
| `optics.wl` | 761 | 55 | `(*theDirScreenInCentralPlane={Cos[tilt],Sin[tilt],0};*)` |
| `optics.wl` | 878 | 50 | `(*debugPrint[" tilt = ",TableForm@nf@photonDir];*)` |
| `optics.wl` | 879 | 102 | `(*myTrack:=Move[SingleRay[],{zBoxMin,zBoxMin*Tan[thetaTrnsvrs],zBoxMin*Tan[th...` |
| `optics.wl` | 1051 | 50 | `(*debugPrint[" rForwardTraced ",rForwardTraced];*)` |
| `optics.wl` | 1083 | 133 | `(*Print[" iter ",nf0[k]," thetaThrdDim ",nf1[thetaThrdDim[[k]]]," thetaTrnsvr...` |
| `optics.wl` | 1085 | 73 | `(*tTracedSystem=TurboPlot[opticalSystemLHCbRICH,SequentialTrace->True];*)` |
| `optics.wl` | 1090 | 96 | `(*OLD SLOW tracedPointsDir=ReadTurboRays[tTracedSystem,{RayTilt[[1]],RayTilt[...` |
| `optics.wl` | 1126 | 286 | `(*(*Choose thetaThrdDim and thetaTrnsvrs,use the below*)thetaTrnsvrs=Table[mi...` |
| `optics.wl` | 1272 | 56 | `(*debugPrint[" {z0,y0,x0} = ",z0," ",y0," ",x0];*)` |
| `optics.wl` | 1323 | 100 | `(*If[Length@Flatten@y<1,Print[" ERROR in CherenkovPhotonsXYTrack - geometry -...` |
| `optics.wl` | 1435 | 144 | `(*tracedTrack:=PropagateSystem[opticalSystemLHCbRICHTheTrack,SequentialTrace-...` |
| `optics.wl` | 1440 | 115 | `(* uvL=ReadRays[tracedTrack,SurfaceCoordinates,onTheFSL]; uvH=ReadRays[traced...` |
| `optics.wl` | 1461 | 96 | `(*rStrTra=Flatten[ReadRays[tracedTrack,RayStart,{IntersectionNumber->1,Genera...` |
| `optics.wl` | 1462 | 86 | `(*If[Length@rStrTra<1,Print[" ERROR on track geometry - no start point "];Ret...` |
| `optics.wl` | 1471 | 94 | `(*rEndTra=Flatten[ReadRays[tracedTrack,RayEnd,{IntersectionNumber->1,Generati...` |
| `optics.wl` | 1481 | 133 | `(*Message[getTrackGeometry::noComponents,"primary-mirror",If[whichOptics=="LH...` |
| `optics.wl` | 1484 | 109 | `(*Message[getTrackGeometry::notOnPriMirror,thetaTrnsvrs,thetaThrdDim,Round[se...` |
| `optics.wl` | 1491 | 118 | `(*Message[getTrackGeometry::noComponents,"focal-surface",If[whichOptics=="LHC...` |
| `optics.wl` | 1497 | 102 | `(*Message[getTrackGeometry::notOnFS,thetaTrnsvrs,thetaThrdDim,fsComponents,Ro...` |
| `optics.wl` | 1504 | 108 | `(*rOnTheFS=(*Flatten[ReadRays[tracedTrack,SurfaceCoordinates,onTheFS]]*)Last@...` |
| `optics.wl` | 1505 | 61 | `(*rOnTheFS2D=Last@ReadRays[tracedTrack,SurfaceCoordinates];*)` |
| `optics.wl` | 1506 | 65 | `(*If[Length@rOnTheFS<1,Message[getTrackGeometry::noPointOnFS]];*)` |
| `optics.wl` | 1556 | 13 | `(*Print[z];*)` |
| `optics.wl` | 1557 | 14 | `(*Print[t1];*)` |
| `optics.wl` | 1558 | 14 | `(*Print[t2];*)` |
| `optics.wl` | 1559 | 14 | `(*Print[t3];*)` |
| `optics.wl` | 1600 | 457 | `(*plt1=Graphics3D[Style[Point[tracedPointsFSDigitized],Green]]; plt2=Graphics...` |
| `optics.wl` | 1643 | 77 | `(*calcSphericalPrimaryMirrorOld[sizeTrnsvrsPriMir,tiltPriMir,radiusPriMir];*)` |
| `optics.wl` | 1644 | 93 | `(*calcSphericalPrimaryMirror[sizeTrnsvrsPriMir,tiltPriMir,radiusPriMir,thetaM...` |
| `optics.wl` | 1648 | 91 | `(*ecnf0=calcFlatSecMirFromLowerAngle[sizeTrnsvrsSecMir,tiltSecMir,theThetaMin...` |
| `optics.wl` | 1887 | 172 | `(*bigBanner[" I DONT LIKE ----- INIT setData2022Rich1 - NEW TO CHECK "]; bigB...` |
| `optics.wl` | 1916 | 128 | `(*Print[" INFO: deltaSphMirr = 30 is just a bit more than enough ... "];delta...` |
| `optics.wl` | 1922 | 643 | `(* (*------------------------------------------------------------------------...` |
