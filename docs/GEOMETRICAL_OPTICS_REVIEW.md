# Review of geometricalOptics.nb and geometricalOptics.wl, 2026-12-24

Scope: `notebooks/geometricalOptics.nb` and `src/geometricalOptics.wl`, read-only, at commit 7c1d602. `#n` is the n-th
cell of the notebook file at that commit (cells inside groups counted one by one). Selected cells were run, not the whole
notebook. The geometry typed in the notebook was not compared with today's optics definition files.

In short: the main formula is right. The main problem is `calcFocusingError`: its shifts in mm are right, but its error in
mrad is about 2 to 3 times the RMS error on thetaC.

## (a) Map

| Section | Cells | Content | Main names |
|---|---|---|---|
| Prequel, meridional rays | #1035 | Hit of a ray in the plane of the mirror axis, and its series | `meridRaySol` |
| General Photon, PRELIMINARY to RESULT | #1109-1394 | Any photon is rotated to the simple case, reflected, rotated back | `result`, `pqResultX`, `pqResultY` |
| elab results | #1395 | The same result as one vector formula, for any focal plane | (no function) |
| START prove, ELABORATE, USE RESULTS | #1451-1777 | Series and plots, mostly trials | `resResResult`, `theResult` |
| RICH - Chr Pho emitted by track | #1778-2092 | Rings from the first, middle and last emission points | `calcFocusingError` (#1844) |
| Meridional Ray with arbitrary FS | #2094-2137 | Same meridional ray, tilted focal plane | `pEnd0`, `pppEnd` |
| General Ray, AEROGEL, PROVE, test, Geometric Transformations, RUMENTA | #2138-2291 | Trials, frame changes, stylesheet tools | - |

Correct, checked against a separate exact ray trace:

- main formula (`result`): within 5e-13 mm on 200 random photons;
- vector formula (#1396, #1402): within about 1e-12 mm on 100 random photons and tilted planes;
- `meridRaySol`: 546.494 mm (alpha = 0.3, h = -500) and 1248.813 mm (alpha = 0.7, h = -1700), equal to the trace;
- arbitrary focal plane: the first of its four versions (`pEnd0a`), with three tilts. The other three were not confirmed:
  the calculation ran out of time.

## (b) Mistakes

### In calcFocusingError

1. **The error on thetaC is too large.** It uses (average shift / 2) / (R/2), which is half of the first-to-last shift. The
   RMS needs 1/Sqrt[12] instead of 1/2, a factor Sqrt[3]. It also counts the shift along the ring, which does not change
   thetaC.
2. **The table headers alphaH and alphaV are swapped.** The first column is the vertical angle; the plot labels are right.
3. **2022 tracks with a horizontal angle point in the wrong direction** (#1826). The 28.4 degree offset is simply added to
   the angle. The direction is off by 38.6 mrad at {0.05, 0.25}, 47.6 at {0.05, 0.3} and 72.4 at {0.25, 0.3}. The exact error
   changes little: 0.254 to 0.256 mrad at {0.05, 0.3}, 0.780 to 0.819 at {0.25, 0.3}.
4. **A test setting is still on for Upg2** (#1821): `kf0=0.50` puts the screen at 2580.94 mm instead of 2584.61.

Numbers for thetaC = 50 mrad and emission from 1100 to 2100 mm along the track. {V, H}: vertical and horizontal angle of the
track. The 2022 rows use the correct track direction.

| Geometry, track {V, H} (rad) | Shift, average (min to max), mm | Notebook average, mrad | Notebook max | Average/Sqrt[12] | Exact RMS | Largest exact RMS on the ring | Paraxial, first order |
|---|---|---|---|---|---|---|---|
| Upg2 {0.05, 0} | 0.089 (0.019 to 0.171) | 0.017 | 0.033 | 0.010 | 0.008 | 0.019 | 0.002 |
| Upg2 {0.05, 0.3} | 1.029 (0.269 to 1.468) | 0.199 | 0.284 | 0.115 | 0.088 | 0.162 | 0.082 |
| Upg2 {0.05, 0}, real screen | 0.073 (0.053 to 0.099) | 0.014 | 0.019 | 0.008 | 0.006 | 0.011 | - |
| Upg2 {0.05, 0.3}, real screen | 1.066 (0.340 to 1.536) | 0.207 | 0.298 | 0.119 | 0.093 | 0.170 | - |
| 2022 {0.05, 0} | 2.048 (1.442 to 2.904) | 0.561 | 0.796 | 0.324 | 0.208 | 0.464 | 0.203 |
| 2022 {0.05, 0.25} | 2.286 (1.270 to 2.917) | 0.626 | 0.799 | 0.362 | 0.233 | 0.438 | - |
| 2022 {0.05, 0.3} | 2.441 (0.980 to 3.375) | 0.669 | 0.925 | 0.386 | 0.256 | 0.520 | 0.255 |
| 2022 {0.124, 0} | 2.496 (1.085 to 3.335) | 0.684 | 0.914 | 0.395 | 0.260 | 0.509 | 0.259 |
| 2022 {0.25, 0} | 4.210 (0.128 to 6.540) | 1.153 | 1.792 | 0.666 | 0.569 | 1.056 | 0.580 |
| 2022 {0.25, 0.3} | 5.483 (1.444 to 8.213) | 1.502 | 2.250 | 0.867 | 0.819 | 1.352 | 0.830 |

Exact RMS: for 20 emission points, thetaC is reconstructed from the hit as if the photon came from the middle of the path
(1600 mm). The RMS is taken at each azimuth, then averaged over the ring.

Geometry used, in the frame of the notebook (origin in the centre of the mirror). 2022: R = 3650 mm, track start
{0, -110.367, 1757.275}, screen at z = 1685.815, after the rotation by 28.4004 degrees. Upg2: R = 5161.8795 mm, track start
{0, 0, 3061.8795}, screen at z = 2580.94 (R/2, the test setting) or 2584.61 (the real one).

### In the other sections of the notebook

Points 5 to 13 were corrected on 2026-12-24 (step 4 below), except point 12: that section was deleted.

5. **Prequel** (#1043-1107): the series were saved without running #1044, `iota = ArcSin[b/r]`, so iota was treated as a
   constant. The saved derivatives and aberrations are wrong. The right series, for f = R/2, is
   r alpha/2 + h alpha^2/2 + r alpha^3/6 - h^3/(2 r^2).
6. **`theResult`** (#1674-1734): its arguments x, y, z reach only part of the formula; the rest keeps `pq0x`, `pq0y`, `pq0z`.
   The series after it are wrong, and two of its plots are empty.
7. **`fx`, `fy`** (#1752-1757): they replace the impact parameter by `pq0y`. For a photon from {0, 500, 1500} with
   theta = 0.3 and phi = 1 these are 273.3 and 500 mm, and x is 295.48 instead of 293.99 mm.
8. **`thePho0`** (#1162, #1314): `Hold[pntPCPPho0]` puts the whole vector into each component. The notebook's own "==0 ?"
   checks (#1168, #1169) are not zero. The main result does not use it.
9. **AEROGEL** (#2155): `refract` gets 1.03 instead of 1/1.03. The photon leaves at 13.45 degrees instead of 14.29.
10. **"test"** (#2177-2180): the cells for eta = 0, Pi, Pi/2 and 3 Pi/2 all use eta = 0.
11. **Geometric Transformations** (#2238): the three direction cosines are 1/3 instead of 1/Sqrt[3]. The `test` rule (#2250)
    mixes angles and cosines.
12. **Second "General Ray"** (#2141): `blob` is called with two arguments, so it does nothing. The next cell finds no
    solution and the section stops there.
13. **`cSurf`** (#2272): x^2 + y^2 is replaced by rho instead of rho^2.

### In src/geometricalOptics.wl

Corrected on 2026-12-24 (step 3 below), with tests in `tests/GeometricalOpticsTests.wlt`. The line numbers are those of commit
7c1d602.

14. **`calcPeriCentPnt` and `distancePointToLine`** (lines 251-259) are right only for a unit direction. `calcVectImpaPar`
    already divides by the length, so the result is divided by it once too often. With a direction of length 2 they give half
    the value.
15. **`zPlanMirr` and `xPlanMirr`** (lines 301-303): 1211.27468 and 764.94494 are overwritten with the centre of the spherical
    mirror, -1493.285 and 932.897. Nothing uses them now.
16. **`normalVector`** (lines 72-82) does not work: it calls a function of three variables with two.

## (c) Duplicated, unused or unfinished

- The meridional ray is solved four times, and the general ray three times.
- Three pairs of cells are identical: #1745 and #1758, #2145 and #2152, #2282 and #2288.
- `reflect` is defined again in the notebook (#2277), and the 2022 geometry is typed twice (#1784, #2183).
- The last saved output is #2062, in "prove 1". Nothing after it has output, including OTHER SERIOUS STUDIES and PROVE.
- PROVE (#2157) contains ``Remove["Global`*"]``, which deletes all the variables if the whole notebook is run.
- The package makes 180 names public, including `a`, `b`, `f`, `r`, `x0` and `rule`. It also changes `$Assumptions` when it
  loads.

## (d) Printing and plots

- No saved cell prints `Null`, and no plot is hidden by a final `;`.
- At least 13 saved plots are empty, because a variable had no value. The check found no curve in #1085, 1096, 1100, 1103,
  1563, 1623, 1650-1653, 1655, 1656, 1688 and 1690.
- `printD`, `bigBanner` and `miniBanner` show their text twice when the line has no `;`.
- SETUP alone leaves about 1000 printed cells. The largest single cells are #1598, #1986, #1948, #1599 and #1686.

## (e) Comparison with the paraxial matrix

The matrix was built for the notebook's geometry with a small separate ray trace, not with `src/paraxialMatrixOptics.wl`.
Foci are measured from the screen; negative means before it.

| Track {V, H} (rad) | Incidence (degrees) | Foci (mm) | Astigmatism (mm) | Focal lengths (mm) |
|---|---|---|---|---|
| Upg2 {0.05, 0} | 1.70 | -0.2, +2.1 | 2.3 | 2579.8, 2582.1 |
| Upg2 {0.05, 0.3} | 10.23 | -4.0, +78.7 | 82.7 | 2539.9, 2622.6 |
| 2022 {0.05, 0} | 16.00 | -81.4, +63.0 | 144.3 | 1754.3, 1898.6 |
| 2022 {0.05, 0.3} | 17.47 | -46.9, +125.5 | 172.5 | 1740.8, 1913.3 |
| 2022 {0.124, 0} | 17.71 | -51.1, +126.2 | 177.3 | 1738.5, 1915.8 |
| 2022 {0.25, 0} | 20.42 | +18.4, +255.4 | 237.0 | 1710.3, 1947.3 |
| 2022 {0.25, 0.3} | 21.40 | +59.9, +321.0 | 261.1 | 1699.1, 1960.2 |

- Focal lengths and astigmatism agree with (R/2) Cos[i], (R/2)/Cos[i] and (R/2) Sin[i]^2/Cos[i], i the angle of incidence.
  The report of `docs/paraxial-report/` gives 177.4 mm of astigmatism for the 124 mrad track.
- The emission-point error agrees with the exact RMS within about 7 %. The exception is Upg2 {0.05, 0}, which is almost in
  focus, so higher orders dominate.
- Next step: the matrix could be derived from the vector formula, giving A, B, C, D and the second order as formulas.

## (f) Proposed order

Steps 1 to 5 were done on 2026-12-24; of step 4, the old studies were not moved to a separate notebook.

1. **Fix `calcFocusingError`** (points 1 to 4): add the RMS error on thetaC and keep the old columns for comparison.
2. **Put the vector formula in a small function**, with a quick test. It uses no angles, so it also works for a photon
   parallel to the axis: there `toChrRule`, which calculates the angles needed by `result`, gives 1/0 (`result` itself does not).
3. **Fix the package** (points 14 to 16).
4. **Clean the notebook:** correct or remove the wrong trials, move the old studies to a separate notebook, clear the large
   outputs.
5. **New calculations:** the matrix as formulas, the best screen position and tilt, then the flat mirror and the quartz window.

## (g) The notebook after step 4

- **Corrected:** `theResult`, `fx` and `fy`, `thePho0`, the cells for eta = Pi, Pi/2, 3 Pi/2, the direction cosines, the `test`
  rule, `cSurf` and the AEROGEL angle. `theResult`, `fx`, `fy` and the four eta cells agree with an exact ray trace to better
  than 1e-9 mm. Two other mistakes were found on the way: the `test` rule contained a list inside the list, and `cSurf`
  used the name `func` of another section, so neither cell worked.
- **Deleted:** the second "General Ray", the section "OLD --- ... needs reviewing", repeated and empty cells, all the saved
  outputs, and the 2022 results of `calcFocusingError` pasted as text (made before its correction).
- **Headings renamed.** The cell numbers and section names above are those of commit 7c1d602. The present names of the
  sections named in this document:

| Before | Now |
|---|---|
| Prequel with formula for meridional rays - warmup | Meridional photons: formula and aberrations (warm-up) |
| RESULT | RESULT: position of the hit on the focal plane |
| elab results | RESULT in vector form, for any focal plane (function hitAfterMirror) |
| START prove, ELABORATE, USE RESULTS | TRIALS ON THE MAIN FORMULA, and its two sections "Trials: ..." |
| RICH - Chr Pho emitted by track | RICH: FOCUSING ERROR FOR THE PHOTONS EMITTED BY A TRACK |
| Analyze RICH init | Geometry of RICH1 (2022 and Upg2) and functions for the ring |
| EXEC calcFocusingError | Calculation of the focusing error (calcFocusingError) |
| PROVE | TRIALS (PROVE) |
| test | Checks at particular angles (eta = 0, Pi, Pi/2, 3 Pi/2) |

## (h) Step 5: new calculations

The functions are in `src/geometricalOptics.wl`, with tests in `tests/GeometricalOpticsTests.wlt`. Results and checks are in
`docs/PARAXIAL_MATRIX.md`, the formulas in `docs/geometrical-optics-formulas/`.

- **Matrix as formulas:** `matrixAfterMirror`, first and second order.
- **Best screen for many tracks:** `emissionPointError` and `bestScreen`. RICH1 2022 is built, so its best screen is only an
  example.
- **Flat mirror and quartz window:** `mirrorImage`, `windowShift`, `hitAfterMirrorWindow`, `matrixAfterMirrorWindow`. The image of
  the real 2022 screen centre (optics definition file) is the screen centre typed in the notebook.

In the notebook (2026-12-24):

- **New section** "RICH: MATRIX, EMISSION-POINT ERROR AND BEST SCREEN, WITH THE FUNCTIONS OF THE PACKAGE", which uses these
  functions for the 2022 or the Upg2 geometry. It needs only SETUP.
- **Order and evaluation (owner):** the trials are not evaluatable, and neither is the section on the focusing error
  (`calcFocusingError`); TRIALS (PROVE) is now WORK UNFINISHED, with `killStop` just before it.
- **Warnings of the owner's run:** symbols that the notebook protects and then sets again (`Unprotect` added), epsilon (protected by
  another package, no longer cleared), the warm-up plots (they used values given only later; now they have their own).
- **"Meridional ray: numerical example":** rewritten. It used names that no longer exist, and `f` had no value. The hit agrees with
  `hitAfterMirror`; the aberration on the inclined plane, typed as -4.39 mm, is now calculated: -2.785 mm.
- **Cells for eta = 0 and Pi:** `Simplify` instead of `FullSimplify`, less than 1 s instead of minutes. They agree with
  `hitAfterMirror` within 1e-12 mm.
- **`test` rule:** the correction of step 4 (betax = betay = Pi/3) was not enough. The three angles give the direction of the point
  q of the photon line nearest to the centre, and q must be perpendicular to the photon: with Pi/3 this is impossible for any
  phi. Now q is in the plane of the photon and the z axis, q/pb = {cos theta cos phi, cos theta sin phi, -sin theta}, and the hit
  agrees with `hitAfterMirror` within 1e-12 mm.
