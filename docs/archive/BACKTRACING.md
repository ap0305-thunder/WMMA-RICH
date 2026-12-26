# Back-tracing in the optics code

Written 2026-12-19 on the code of commit 6f1bab8. Line numbers drift, so the functions are named.
Status: on standby (`docs/SIMULATION_PLAN.md`). Section 6 is the plan to use the quartic solution, with the owner's
decisions of 2026-12-19. Sections 1 to 5 describe the old code of `src/optics.wl`; the quartic back-tracing in use since
2026-12-20 is `src/quarticBackTrace.wl` and `src/quarticBackTraceOptics.wl` (section 6, step 4).

Back-tracing goes from a hit on the focal surface back to the photon that made it: its Cherenkov angle θc and its
azimuth φc around the track, for an assumed emission point on the track. The code has two methods: an exact quartic
solution for one spherical mirror, and a general back-trace by repeated forward traces.

## 1. Where it is

| What | Function (`src/optics.wl`) | Line (6f1bab8) |
|---|---|---|
| Quartic: symbolic solution, at load time | `sumAB`, `eq1`, `resX`, `resY` | 616-628 |
| Quartic: the angles α, β | `angles` | 420 |
| Quartic: one photon | `execBackTracing` | 674 |
| Mirror image of a point through a plane | `reflect3D` (commented out as "garbage") | 409 |
| Local axes of a track | `localTrackUnitVectors` | 661 |
| True photons for the test | `cherenkovPhotonsRandomGenerate` | 777 |
| Test harness | `doExecBackTracingSimul`, `backTracingSimul` | 865, 920 |
| General back-trace | `doExecGeneralForwardTrace`, `forwardTrace` | 1108, 1198 |
| Pixelization | `pixelize` | 1757 |

The same code is in `validation/native-sources/optics-native.wl`. Nothing in the project calls `doExecBackTracingSimul`:
neither `notebooks/optics.nb` nor `legacy-original/optics.nb` (which holds only its definition).

## 2. The quartic solution: one spherical mirror

Inputs: the assumed emission point E, the hit D on the focal surface, the centre C and the radius R of the spherical
(primary) mirror.

![Geometry of the quartic back-tracing](figures/quartic-backtrace-geometry.svg)

*Figure (2026-12-21, owner's request).* The photon goes from E on the track to V on the sphere, then to the flat mirror
and D. Without the flat mirror it would reach D′, the image of D through the flat plane. C, E, D′ and V lie in one
plane; the normal at V passes through C, and the two angles γ (incidence and reflection) are equal. With
q = |E − C|, p = |D′ − C|, Θ = angle ECD′ and α = angle ECV (β = Θ − α), the law of reflection
sin α (R/p − cos β) = sin β (R/q − cos α) becomes, with t = tan(α/2), the quartic solved by `qbtReflectionPoint`
(`src/quarticBackTrace.wl`):

    (b + sin Θ) t⁴ + (2a + 4 cos Θ) t³ − 6 sin Θ t² + (2a − 4 cos Θ) t + (sin Θ − b) = 0,
    a = R (1/p + cos Θ / q),   b = (R/q) sin Θ

The physical root has 0 ≤ α ≤ Θ; then V = C + R (cos α ê + sin α ê₃), with ê = (E − C)/q and ê₃ the unit vector of
the plane perpendicular to ê, towards D′. The drawing is computed (`figures/quartic-backtrace-geometry.py`, which
checks the law of reflection and the quartic on it); its angles are exaggerated (θc 14°).

1. **Flat mirrors.** A flat mirror is replaced by the mirror image of D through its plane:
   D' = D − 2((D − P)·n) n, with P a point of the plane and n its unit normal. The photon then goes from E to the
   spherical mirror and straight on to D'. The code did this for the secondary mirror with
   `reflect3D[rPD, secMirNorm3D]` (`secMirNorm3D` is in the definition files, "used by the back-tracing").
2. **One plane.** The normal of the sphere at the reflection point V passes through C, so E, D', C and V lie in one
   plane.
3. **Two angles.** With p = |D' − C|, q = |E − C|, d = |D' − E|, α is the angle ECV and β the angle D'CV. Their sum is
   the angle ECD', from the law of cosines: α + β = arccos((p² + q² − d²)/(2pq)) (`sumAB`).
4. **Law of reflection.** The angle of incidence (between VE and VC) is arctan(sin α / (R/q − cos α)), the angle of
   reflection is arctan(sin β / (R/p − cos β)). Equal angles give
   sin α (R/p − cos β) = sin β (R/q − cos α) (`eq1`).
5. **The quartic.** With β = (α + β) − α, X = cos α, Y = sin α and X² + Y² = 1, this is a quartic in X. It is solved
   symbolically once, at load time (`Solve`, 50 digits): `resX[p, q, d, R]` are its four roots. `angles` takes root
   no. 2 and sets α and β.
6. **The reflection point.** V = C + R (cos α ê_CE + sin α ê₃), with ê_CE = (E − C)/q and ê₃ in the plane,
   perpendicular to ê_CE.
7. **The photon.** θc is the angle between V − E and the track direction t̂. φc is the azimuth of the plane (track,
   photon) in the local axes of the track: ê⊥ = t̂ × ẑ (normalized) and ê₃ = ê⊥ × t̂. Both are appended to the globals
   `resChThe`, `resChPhi`.
8. **Checks.** `err` = |V_true − V|, with V_true the point on the mirror from Optica (`rv`). `gamma1`, `gamma2`
   (incidence and reflection angles), `gammap`, `gammaq` are computed and not used.

The emission point was the track start `rStartTrack` (the origin, `theZeta` or `zBoxMin`) for every photon, or the
true one, `tracedPointsEP` (a variable of the legacy notebook, not defined now).

The method is exact for one spherical mirror and any number of flat mirrors on the photon path. That covers all the
current optics: LHCb22Upg1 and FTDR (spherical primary, flat secondary: `radiusSecMir = 0`) and the split optics (per
half: spherical primary L or H, flat secondary L or H, flat tertiary).
2026-12-23: with a curved secondary or tertiary (`radiusSecMir`, `radiusSecMirL/H`, `radiusTerMir` not 0) the method does
not apply: `backTraceOpticsRun` prints the radius, computes nothing and returns `Missing["CurvedMirror"]`.

## 3. The general back-trace: forward-trace grid scans (`method == "generalBackTrace"`)

It works for any optics: it looks for the photon whose forward trace lands on the hit.

- **The photon** has three parameters (φ, θ, z): it starts on the track at (z, z tan θY, z tan θX), in the direction
  cos θ t̂ + sin θ (cos φ ê⊥ + sin φ ê₃).
- **`forwardTrace`**: a grid around the current guess, (2nφ + 1)(2nθ + 1)(2nz + 1) test photons as Optica
  `CustomRays`, all traced with `AnalyzeSystem`; their `RayEnd` on `onTheFS` is read, and the grid point that lands
  closest (3D distance) to the hit is kept.
- **`doExecGeneralForwardTrace`**: starts from φ = 0, θ = `halfOpenAngle/1000`, z = the middle of zetaMin…zetaMax.
  Scans φ, θ, φ, θ, then z, z, then a 3D hypercube (steps `nPhi1/dPhi1` … `nPhi3/dPhi3`, `nThe…`, `nZet…`). It stops
  when the best distance is below 0.5 mm. The results go to the globals `resChPhi`, `resChThe`, `resChZet` and
  `bestFitTrack` (the distances).
- For an assumed emission point, scan only φ and θ (no z scans, nZet3 = 0).
- It costs one Optica trace of a whole grid per scan, per photon: slow.

## 4. The test harness

`doExecBackTracingSimul[method, poisson, pixel, chromaticity, theZeta]` → `backTracingSimul`, for one track (angles from
the globals `tTrnsvrs`, `tThrdDim`; `numGenPho` photons on average):

1. The track is traced to the primary mirror (`onThePriMirror`), to find where it ends.
2. True photons (`cherenkovPhotonsRandomGenerate`): Poisson or fixed number; z uniform from `zBoxMin` to the mirror;
   θ from `chrnkvAngle` (with or without chromaticity); φ uniform. The true values are kept in `exportTrueChPhi`,
   `exportTrueChThe`, `exportTrueChZet`.
3. They are traced; their hits on the focal surface are read. With `pixel > 0`, `pixelize` moves each hit to the
   centre of its pixel and back to 3D on the screen plane (`zScreen`, `xScreen`, `tiltScreen`).
4. Each hit is back-traced (general method; the quartic call is commented out).
5. Histograms and plots of θc, φc, z, θc vs z, φc vs z.

## 5. State of the code: why it does not run as it is

- The scan steps `nPhi1 … dZet3` and the start widths `dPhi0`, `dThe0`, `dZet0` are not defined anywhere in the project.
- **Units:** `halfOpenAngle` is in degrees (0.0313 rad × 180/π = 1.79°). The starting θ is `halfOpenAngle/1000` =
  0.0018 rad instead of 0.0313 rad, and the plot ranges read it as radians (Optica usage review, back-tracing note).
- **Quartic path:** its call is commented out ("deprecated"); `reflect3D` is commented out; `alpha` is local to
  `angles`, so `execBackTracing` reads an unset global `alpha`; the root is always no. 2.
- **`forwardTrace`:** `ReadRays[..., onTheFS]` returns only the rays that reach the focal surface. When a test photon
  misses it, the list is shorter than the grid and `jbest` points to the wrong grid point.
- Non-split selectors only (`onThePriMirror`, `onTheFS`); `AnalyzeSystem` (slow); the note `!@#$% fix rStartTrack`
  (the track start is passed as `First@rStartTrack`).

## 6. Plan: use the quartic solution

### Goal
For each detected photon, θc and φc from its hit and an assumed emission point: exact and fast (no Optica trace per
photon), for all the current optics.

- **`optics.nb` first.** θc residuals per photon, with the emission point assumed, give the emission-point (focusing)
  error directly; with pixelized hits, the pixel error; with chromatic photons, the chromatic error. This cross-checks
  the present focusing and pixel errors (`focusingErrorAngleRingAll`, `pixelErrorAngleRingAll`) and helps the chr
  review (Optica usage review, A2).
- **Later, the simulation:** the first step of reconstruction, when it leaves standby.

### Owner's decisions (2026-12-19)
1. **Emission point: parametric.** Any point of the track from its entrance to its end on the surface of the primary
   mirror, given by fracOfTrackPath, the fraction of the path run at emission:
   E = rEnt + fracOfTrackPath (rEnd − rEnt), 0 ≤ fracOfTrackPath ≤ 1. (Called f until 2026-12-21; in the code of
   `quarticBackTrace.wl` it is still the argument f, and the keys fTrue, fAssumed, dThetaF, ... of the results.)
   These are the two points of `CherenkovPhotonsXYTrack`: rEnt is the track at z = `zFrstEmission` (the entrance),
   rEnd is where the track hits the primary mirror (`getTrackGeometry`). The chr source emits at
   z_k = zStart + (k − 1) Δz, so the true fracOfTrackPath of a photon follows from its index k (in its wavelength tag, wl + k nm).
2. **Split optics: both mirror hypotheses, both kept for study.** Solve the quartic for L (primary L, secondary L,
   tertiary) and for H (primary H, secondary H, tertiary); one of the two is likely to give an angle very far from the
   expected one. No choice yet: both θc are kept for each photon. In the Optica runs the true half is known (the
   component number of the primary mirror the photon hit), so the two can be studied against the truth: how far
   apart they are, and how often the closer one is the wrong one. Non-split optics: one hypothesis.
3. **Where:** development in a new, temporary notebook (easy editing, no risk of disrupting `optics.nb`). At the end
   the code moves into `optics.nb`, after the single-track performance section.
4. **The general back-trace:** not to be used shortly; left as it is.

### Progress
- **2026-12-19: steps 1 and 2 done**, in `notebooks/quarticBackTrace.nb` (the temporary notebook): `quarticBackTrace`,
  `quarticBackTraceSplit` and the `qbt...` helpers, then two checks. The quartic is written in t = tan(α/2):
  (b + sin Θ) t⁴ + (2a + 4 cos Θ) t³ − 6 sin Θ t² + (2a − 4 cos Θ) t + (sin Θ − b) = 0, with a = R (1/p + cos Θ/q) and
  b = (R/q) sin Θ, from a sin α − b cos α + sin(Θ − 2α) = 0; real roots from `NSolve`, polished by two Newton steps,
  the physical one in [0, Θ].
  - Check 1, an exact forward trace written in the notebook (2000 photons, one and two flat mirrors): θc back to
    1e-13 rad, φc to 5e-12 rad, the mirror point to 2e-12 mm; one root in [0, Θ] for every photon; about 2 ms per photon.
  - Check 2, a toy Optica system (400 photons, one and two flat mirrors): θc back to 3e-13 rad, φc to 9e-12 rad, the
    mirror point equal to Optica's to 4e-9 mm; one root in [0, Θ]. The centre and the flat planes found from the rays
    agree with the construction: `SphericalMirror[-R, ...]` moved to angle a has its centre at vertex − R (cos a, sin a, 0).
  - φc follows the convention of the photon generators (`cherenkovPhotonsRandomGenerate`): the old `execBackTracing`
    gave the azimuth of the plane normal, φc − π/2.
- **2026-12-19: step 3 done**, in the same notebook (section STEP 3: run after `optics.nb`, in the same kernel). The
  check traces its own photons one by one through the optics of the run (`SingleRay` in the radiator gas,
  `PropagateSystem`, then `ReadRays` of the segments): 16 azimuths at fracOfTrackPath = 0.02, 0.25, 0.5, 0.75, 0.98 of each gun track,
  at the Cherenkov angle of the run. The segments give the truth of each photon (the primary mirror and V, the flat
  mirrors, the window, the hit), so the true emission point is known without decoding a wavelength tag. The mirrors are
  found from the rays (sphere: the reflection normals meet at the centre; flat mirror: its plane) and compared with the
  definition file; the window is taken from the definition file and compared with the rays.

  | Optics | Photons | Mirrors from the rays | True E, window entry or hit | True E, hit behind the window | fracOfTrackPath = 0.5 assumed: sd (by track) |
  |---|---|---|---|---|---|
  | LHCb22Upg1 RICH1 | 480, all through the window | R 3650.000 mm; centre = definition to 4e-12 mm | 1e-14 rad | quartic alone −0.054 ± 0.040 mrad (max 0.165); with the correction 2e-14 rad | 0.77 mrad (0.38–1.12) |
  | LHCb22Upg1 RICH2 | 1600, 1560 through the window | R 8600.000 mm; centre to 5e-11 mm | 3e-14 rad, one photon 2.05 mrad (below) | quartic alone −0.016 ± 0.053 mrad (max 0.148); with the correction 3e-14 rad | 0.28 mrad (0.22–0.41) |
  | LHCb35Upg2FTDR RICH2 | 1760, no window | R 10000.000 mm | 4e-14 rad | – | 0.058 mrad |
  | LHCb35Upg2Split RICH1 | 509, no window | L: R 5161.88 mm (3650 √2); H: R 3650 mm | 1e-14 rad | – | 0.22 mrad (0.08–0.41) |
  | LHCb35Upg2Split RICH2 (2026-12-20) | 870 of 960 (12 tracks), no window | L: R 10532.81 mm (8600 √1.5); H: R 8600 mm; centres = definition to 8e-12 mm | 1e-14 rad | – | 0.19 mrad (0.12–0.26) |

  - One root in [0, Θ] for every photon, in every optics.
  - The split primary mirrors are `CustomMirror` ellipsoids with a = b = c = 1, i.e. spheres, as the fit confirms
    (radius spread 5e-12 mm). With other axes the quartic would be an approximation.
  - Split RICH1, the two hypotheses (fracOfTrackPath = 0.5): the other primary mirror is never closer to the expected angle than the
    true one (0 of 509 photons). It is within 0.5 mrad of it for 5 photons, all of one ring (track (0.25, 0.15),
    φc near 2.55 rad), within 5 mrad for 34; median 46 mrad.
  - Split RICH2 (2026-12-20, after its geometry fix: `docs/TODO.md` item 28). 12 tracks: L at thetaY 0.01–0.02,
    H at 0.03–0.07 (the thetaX of each track from 0 to 0.1). 960 photons were traced; the 870 that reach a focal
    surface (371 by L, 499 by H) come back exact (θc to 1.5e-14 rad), with one root in [0, Θ] for each.
    - The two hypotheses (fracOfTrackPath = 0.5): the other primary mirror is never closer to the expected angle than the true
      one (0 of 870). It is at least 18.9 mrad away (thetaY 0.07; the distance shrinks as thetaY grows), median 62 mrad.
    - The thetaY 0.02 rings cross the L/H seam: 8 and 2 of their photons are reflected by H, all emitted early on the
      track (fracOfTrackPath = 0.02, 0.25). They are solved exactly with their own mirror; with fracOfTrackPath = 0.5 assumed they are 0.42 and
      0.58 mrad off on average, against 0.02 mrad for the photons of the same rings on L.
    - Run: `validation/results/r2check--LHCb-RICH2_LHCb35Upg2Split_Ale_qbt3--2026-12-20--1356` (git-ignored); the
      step-3 cells taken from the committed notebook, `qbtStep3` saved there as `qbt-step3.wxf`.
  - LHCb22Upg1 RICH2: 39 photons land on the photodetector plane just below the lower edge of the window (exact: they
    cross no window); one crosses the edge of the window (one refraction only: it does not leave through the back face)
    and comes back 2.05 mrad off. The window is the size of the screen and 200 mm in front of it
    (`distanceQuartzPlateFromPD = -200`), so its edge shadows the edge of the photodetector plane.
- **2026-12-19: the window** (owner: "the window makes the quartic an approx solution"). The quartz window is a flat
  plate with the radiator gas on both sides: a ray leaves it parallel to the incoming one, shifted sideways by
  s(u) = t (r/(r·n̂) − u/(u·n̂)), with u the direction before the plate, r the direction inside it (Snell's law), n̂ the
  normal and t the thickness. So the hit D behind the window lies on the incoming ray shifted by s(u), and the quartic
  solved with D − s(u) is exact. `quarticBackTraceWindow` solves with D, takes u from the solution (the flat mirrors
  applied to the direction from V to the image of the hit), solves again with D − s(u), and so on: a fixed number of
  rounds (default 4), no `FindRoot`. The window is {normal, thickness, n_quartz/n_gas}, from the definition file
  (`quartzPlateThick`; the tilt of the screen plus `tiltScreenAddToQuartzPlateDegrees`; `nRefrFQrtz` and
  `radiatorGasOpticaIndex` at the wavelength); its position is not needed. In a reconstruction the wavelength is not
  known: n at the mean wavelength.
  - Check 1W, an exact forward trace with an 8 mm plate tilted by 0.3 rad (2000 photons): max θc error 6.2e-4 rad with
    the quartic alone, then 1.4e-6, 2.9e-9, 6.4e-12 and 9e-14 rad after 1, 2, 3 and 4 rounds (a factor of about 500
    per round).
  - The real optics: see the table above. Optica's ray leaves the window parallel to the incoming one (1e-15 rad):
    back in the radiator gas, as the correction assumes.
- Seen on the way, not part of the back-tracing: in one RICH2 run the cell "restrict acceptance angle - start from L
  angles only" took 866 s instead of 0.2 s; its first call of `ResourceFunction["SelectPositions"]` (Wolfram Function
  Repository, over the network) stalled. The next run was normal. Replaced by the built-in `Position` (2026-12-19, owner's request; `docs/TODO.md`, Done).
- **2026-12-20: step 4 done**: the back-tracing in `optics.nb` (owner: "backtracing should be callable from optics.nb,
  which has by the way just calculated start and arrival points. all the internal function can stay in a wl").
  - `src/quarticBackTrace.wl`: a package, functions of their arguments only (no globals, no Optica, no `Print`), so that
    the tests and later the simulation can call it: the functions of steps 1 to 3, unchanged, and the analysis of the
    photons of a run (`qbtAnalysePhotons`, `qbtTrackTable`, `qbtRunSummary`), the pixels (`qbtSurfaceMap`: the 2D
    coordinates of a focal surface mapped to 3D, `qbtPixelCentre`) and `qbtEmissionUniform` (below).
  - `src/quarticBackTraceOptics.wl` (`` Global` ``, after `optics.wl`): reads the run. The tracks from `trackAngles`,
    `allREnd` and `zFrstEmission` (rEnt, rEnd); one photon per hit on a focal surface, from the ray segments of
    `analyzedSystem` (`ReadRays`, joined by {SourceID, RaySourceNumber, WaveLength}): the segment that ends on a
    primary mirror is the truth (E, V, the half), the hit gives D and its 2D coordinates, a segment on the window says
    that it crossed it. The geometry as a reconstruction would take it, from the definition file: the spherical
    primary mirrors, the flat mirrors (`SphericalMirror` with radius 0 moved to {z, x} at the angle tilt: the plane
    through {z, x, 0} with the normal {cos tilt, sin tilt, 0}; the plane through the reflection points if the
    placement is not defined), the window. Checks printed in the summary: the reflection points of the run on these
    spheres and planes.
  - `optics.nb`: SINGLE HIGH-MOMENTUM TRACK PERFORMANCE > QUARTIC BACK-TRACING, after `doEvalOpticsPerformance`: a
    cell with the parameters (`backTraceFracOfTrackPath` = 0.5 (`backTraceF` until 2026-12-21); `backTracePixelSize`: `pixelSize` of the definition file, 3 mm, 3 mm
    also where it is not set (split); `backTraceWindowRounds` = 4, 3 since 2026-12-21 (owner): 6e-12 rad
    after 3 rounds in check 1W, 9e-14 after 4) and a cell that calls `backTraceOpticsRun` (LHCb, with
    `propagateSystemYes`): results in `backTraceResults`, printed, and a QUARTIC BACK-TRACING block in the run summary.
  - The printout (`backTracePrint`): the summary and one column per track, each error of the back-tracing next to its
    counterpart in `doEvalOpticsPerformance`; the formulas of every column are in the comments of
    `src/quarticBackTraceOptics.wl`. 2026-12-20: tables by azimuth and by photon. 2026-12-21: the options and the
    headings renamed with explicit names (they were `"Level"` and `"Tracks"`):
    - `"Tables" -> "TracksAndAzimuths"` adds, track by track, one line per azimuth (`qbtAzimuthTable`: the errors of
      its photons, its own uniform-emission error, and the focusing error of `doEvalOpticsPerformance` for the same
      azimuth, matched by the mean hit on the focal surface); `"TracksAzimuthsAndPhotons"` also one line per photon;
      `"Tracks"` (the default) only the summary and the track table.
    - `"TrackNumbers" -> {1, 3}` restricts every table, the track table included, to those tracks (the row "track
      number"); `All` is the default.
    - An unknown option name prints a warning with the valid ones (before, a misspelled name was ignored without a
      word).
    - In `optics.nb` the parameters cell sets them: `backTracePrintTables`, `backTracePrintTrackNumbers`.
    - "thetaC error" in the headings is θc back-traced − θc true; fracOfTrackPath is the fraction of the track path at the emission
      point. The headings of the run summary changed with them; the numbers did not (`results.wxf` keeps no headings).
  - Per photon: θc back-traced with its true emission point (exact: a check), with E at fracOfTrackPath = 0.5 (the emission-point
    error), with the hit moved to the centre of its pixel (the pixel error), both, and in the split optics with the
    other primary mirror. Per track, next to the focusing error of `doEvalOpticsPerformance` and its pixel error
    (1000/√12/`focalLengthEffective`, scaled to the same pitch).
  - The emission-point error, two numbers. The sd of the photons of the run is not the sd of a uniform emission: the
    gun source emits `numPhoAlongTrack` = 3 photons per azimuth (both ends of the track and the middle), so with fracOfTrackPath =
    0.5 the errors of one azimuth are −a, 0, +a: their sd is about 1.6 to 1.7 times range/√12. `qbtEmissionUniform`
    gives the error of a uniform emission as `doEvalOpticsPerformance` gives its focusing error: per azimuth (and
    primary mirror), the slope s of the θc error against the true fraction of the track, |s|/√12, mean over the
    azimuths. The two methods (θc back-traced; the range of the ring radius on the focal surface) agree track by track
    to a few per cent (at most 4 %).
  - Headless runs of the edited notebook (`validation/results/r2check--*_bt4--2026-12-20--*`, git-ignored; gun source,
    seed 20261216); back-tracing time about 10 ms per photon, 50 to 70 ms through the window (four rounds of the
    correction): 6 to 20 s per run, 1 to 2 min for LHCb22Upg1 RICH2 (1403 photons through the window). One root in [0, Θ] for every photon in every run; the
    reflection points of every run on the spheres and planes of the definition file to 1e-11 mm.

  | Optics | Tracks, photons | True E: max θc error | Emission, sd of the photons (median by track) | Emission uniform, median by track (doEval) | Pixel 3 mm, sd (median) | Both, sd (median) |
  |---|---|---|---|---|---|---|
  | LHCb22Upg1 RICH1 | 6, 432, all through the window | 5e-13 rad | 0.92 (0.87) mrad | 0.51 mrad (within 2.5 % of doEval) | 0.51 (0.50) mrad | 1.09 (1.07) mrad |
  | LHCb22Upg1 RICH2 | 20, 1440, 1403 through the window | 5e-13 rad; 3 photons 1.2–1.5 mrad (below) | 0.34 (0.31) | 0.18 (within 3 %) | 0.21 (0.19) | 0.39 (0.37) |
  | LHCb35Upg2FTDR RICH2 | 24, 1640 | 3e-13 rad | 0.068 (0.056) | 0.037 (equal) | 0.17 (0.17) | 0.19 (0.18) |
  | LHCb35Upg2Split RICH1 | 8, 465 (L 217, H 248) | 5e-13 rad | 0.27 (0.19) | 0.12 (within 2 %, H and L apart) | 0.42 (0.39) | 0.52 (0.44) |
  | LHCb35Upg2Split RICH2, scan of the notebook | 10, 671, all H | 4e-13 rad | 0.26 (0.25) | 0.15 (within 2 %) | 0.20 (0.19) | 0.32 (0.31) |
  | LHCb35Upg2Split RICH2, 36-track scan of item 28 | 36, 2026 (L 746, H 1280) | 4e-13 rad | 0.22 (0.19) | 0.11 (within 4 %) | 0.18 (0.18) | 0.28 (0.26) |

  - The pixel error agrees with that of `doEvalOpticsPerformance` scaled to 3 mm (for example RICH2 0.19 against 0.20
    mrad; FTDR 0.17 against 0.17).
  - Split optics, the other primary mirror (fracOfTrackPath = 0.5): RICH1, closer to the true angle than the true mirror for 1 of 465
    photons (track (250, 300) mrad, 0.36 mrad from the true angle), median 46 mrad; RICH2, never closer (0 of 671 and
    0 of 2026), at least 16 mrad away, median 52 and 59 mrad. RICH2 with the notebook's own scan (thetaY 0, 30 to 120
    mrad): no photon reaches L (thetaY 0: no hit on a focal surface); the L hypothesis is still tested on the H photons.
  - LHCb22Upg1 RICH2: 3 photons of the 120 mrad tracks come back 1.2 and 1.5 mrad off with their true emission
    point. Their segments: from the secondary mirror straight to the back face of the window (surface 2), no segment on
    its front face: they enter the plate through its side, near its lower edge (Optica refracts once, at the back
    face), so the plate correction does not apply. The reader flags them ("photons through the side of the window",
    from the surface numbers of the segments on the window) and the summary gives the exact check without them. As in
    step 3 (one photon, 2.05 mrad). A reconstruction cannot tell them apart.
  - Tests: `tests/BackTraceTests.wlt` (also in `-quick`), the package against exact forward traces written in the test
    (flat mirror, quartz plate, pixel map, two mirror hypotheses, the uniform emission).
  - The headless baselines regenerated (2026-12-20, `tests/reference/optics/`, see its README): `results.wxf` holds
    the back-tracing (`BackTrace`), compared by `validation/CompareOpticsRuns.wls`.
- **2026-12-21: the emission-point matrix** (owner: "reconstruct assuming different emission points, i.e. f becomes a
  vector, and then build a matrix of uncertainties of size (num true emission points)(num assumed emission points)
  ... (num assumed emission points)=(num true emission points)+n1"; then: "work at fixed azimuth").
  - At a fixed azimuth (one track, one primary mirror, one true φc), the photon emitted at the true fraction f_i is
    back-traced from each assumed fraction g_j, with its true hit and its own primary mirror (no pixel):
    M[i, j] = θc back-traced − θc true. Rows: the true fractions, the emission points of the source along the track
    (nTrue = `numPhoAlongTrack`; with the chr source a cell is the mean over the wavelengths of that point). Columns:
    nTrue + n1 assumed fractions, evenly from the first to the last true one.
  - Not up to fracOfTrackPath = 1, as first chosen: there the assumed point is on the primary mirror (q = R), the constant term of the
    quartic vanishes, and t = 0 is a root: V = E, no photon direction. The gun source keeps a small margin from the
    mirror for the same reason, and since 2026-12-21 (owner) also from the track entrance (`CherenkovPhotonsXYTrack`:
    w1, w2), with its points evenly spaced in between; so the grid runs from its first to its last point. With
    n1 = 0 the assumed points are the true ones (the default in `optics.nb` since 2026-12-21, owner); with
    n1 = nTrue − 1 the true points are every second column. Either way M is 0 to rounding at the true points: a check in
    every run.
  - Package (`src/quarticBackTrace.wl`): `qbtAnalysePhotons[..., fAssumed]` (an optional list: one more back-trace per
    assumed point and photon, row key `"dThetaFAssumed"`), `qbtTrueFractions`, `qbtAssumedFractions`,
    `qbtEmissionMatrices` (the matrix of each azimuth), `qbtEmissionMatrixRMS` (by track and primary mirror, the RMS
    and the mean over the azimuths of each cell).
  - `optics.nb`: `backTraceEmissionMatrix` (True) and `backTraceEmissionMatrixExtraPoints` (n1; 6 at first, 0 since
    2026-12-21, owner) in the parameters cell; `backTraceOpticsRun[..., n1]` (n1 = None: not computed). In `backTraceResults["emissionMatrix"]`:
    `"byAzimuth"` and `"byTrack"`.
  - Printed by `backTracePrint`: with `"Tables" -> "Tracks"`, after the track table, the RMS over the azimuths, track
    by track; with `"TracksAndAzimuths"` (or more), also the matrix of each azimuth, after the azimuth table of its
    track. The run summary gets the RMS matrices (tab-separated) and a line with nTrue × nAssumed and the assumed fracOfTrackPath.
  - `validation/RunOpticsCheck.wls` stores it in `results.wxf` as `BackTraceEmissionMatrix`, a key of its own, so that
    `BackTrace` keeps the keys of the baselines; `CompareOpticsRuns.wls` compares it when the reference has it (the
    baselines of 2026-12-20 do not). New argument `notebook=<path>`: a candidate copy of `optics.nb` instead of
    `notebooks/optics.nb`, to check a notebook before it is placed.
  - Test: `backtrace-emission-matrix` in `tests/BackTraceTests.wlt` (exact forward traces: 4 true points, as the gun
    source, 3 azimuths, with and without the quartz plate, one photon missing; each cell against the photon
    back-traced in the test from the assumed point, 0 at the true points, the RMS and the mean).
  - Headless runs of the edited notebook (`notebook=`; `validation/results/optics-run-check--*--2026-12-21--1203` and
    `--1204`, git-ignored), gun source of the baselines (7 points, 12 azimuths): LHCb22Upg1 RICH1 (3 tracks, 222
    photons, all through the window) and LHCb35Upg2Split RICH2 (5 tracks, 327 photons, L 35, H 292). Everything else
    agrees with the baselines exactly (`CompareOpticsRuns`: ALL AGREE). 7 × 13 matrices (n1 = 6), 0 at the true points
    (these runs predate the margin at the start of the track). The
    error grows linearly with |fracOfTrackPath true − fracOfTrackPath assumed|; the RMS over the azimuths from one end of the track to the other
    is 0.81 to 1.27 mrad in RICH1 (by track, both directions) and 0.34 to 0.77 mrad in split RICH2. Back-tracing time
    about 3 times longer (13 more back-traces per photon): 43.5 s instead of 14.1 s (RICH1), 15 s instead of 5 s
    (split RICH2).
  - 2026-12-21, owner's changes: `CherenkovPhotonsXYTrack` (`src/optics.wl`) keeps the same small margin after the
    track entrance as before the mirror (w1 = w2); in `optics.nb` n1 = 0 and `backTraceWindowRounds` = 3. Headless
    runs (`--2026-12-21--1827`, `--1828`): true fracOfTrackPath from 0.001 to 0.999, evenly (the middle point at 0.5 exactly);
    7 × 7 matrices, 0 on the diagonal; exact check 5e-13 rad (RICH1, through the window, 3 rounds) and 3e-13 rad
    (split RICH2). Against the baselines: hits and focusing errors 0.1 to 0.2 % smaller (the emission spans 0.998 of
    the track instead of 0.999), one rounded psfVariXY value flipped (0.3 to 0.2; 1.1 to 1.0), windowRounds 3: the
    baselines are to be regenerated.
- **2026-12-21: f renamed fracOfTrackPath** (owner): in the printout of `backTracePrint`, the run summary, the comments
  and this document; in `optics.nb` `backTraceF` became `backTraceFracOfTrackPath`. The code of the packages keeps f
  (the argument) and fTrue, fAssumed, dThetaF, ... (the keys of the results, also in `results.wxf`). The labels of the
  run summary are padded to 66 characters instead of 52, so that the longest fits.
- **2026-12-21: numbers padded with zeros** (owner). The numbers of the tables and of the run summary are strings
  with a fixed number of decimals (`backTraceFixed[x, d]`): 3 for mrad, fracOfTrackPath and phiC (rad), 2 for mm, 1
  for the time; the residuals of the exact check stay in scientific notation (`results.wxf` keeps the numbers).
- **2026-12-21: 17 emission points along each track** (owner): `numPhoAlongTrack` = 17 in the gun source of
  `optics.nb` (it was 7), so 17 × 17 emission-point matrices. Headless runs (`--2026-12-21--2114`, `--2115`):
  LHCb22Upg1 RICH1 534 photons, back-tracing 138 s (28 s with 7 points), the whole run about 5 min (2 min);
  LHCb35Upg2Split RICH2 797 photons (L 85, H 712), back-tracing 61 s; exact check 3e-13 to 4e-13 rad.
- **2026-12-21: the sums of an emission-point matrix** (owner). `backTraceMatrixSums[backTraceResults, track, pri, g]`
  prints the emission-point matrix of one track and primary mirror (the RMS over the azimuths; with a fifth argument
  phiC, the matrix of that azimuth) with the function g applied to each cell (in mrad), a "sum" column (each row) and
  a "sum" row (each column, the total in the corner); it returns the numbers. For example
  `backTraceMatrixSums[backTraceResults, 1, "M", #^2 &];` (pri `Automatic`: the first primary mirror of the track, for
  the split optics). `optics.nb` calls it for track 1 after the back-tracing cell (owner: it replaces the snippet cell
  of the test copy). Test: `backtrace-matrix-sums` in `tests/BackTraceTests.wlt`.
  2026-12-23: track can also be a list of track numbers, or `All`: one table per track, and a list of results.
- **2026-12-23: usage comments in `optics.nb`** (owner): a comment cell at the end of QUARTIC BACK-TRACING and one at the
  end of PARAXIAL MATRIX list the functions, their arguments and examples.
- Next: step 5, later.

### Steps
1. **One function**, in the temporary notebook, for example
   `quarticBackTrace[e, d, sphericalMirror, flatMirrors, trackDir]` → {θc, φc, V}, with the four roots for the checks:
   - plain Wolfram, a function of its arguments only (no globals), so that `optics.nb` and later the simulation can
     call it. A spherical mirror is given as {centre, radius} and a flat mirror as {point, normal}, from the
     definition files. The emission point e comes from the fraction fracOfTrackPath (decision 1);
   - the images of D through the flat mirrors, the last one hit first (tertiary, then secondary);
   - the quartic with its coefficients written out (derived once and checked against the present `Solve`), its roots
     found numerically, and the physical root chosen by geometry (real, 0 ≤ α ≤ α + β, V on the reflecting side),
     not the fixed root no. 2;
   - none of the faults of section 5.
2. **Toy check**, without the LHCb geometry: one spherical mirror, one flat mirror and a screen in Optica, photons
   from a known E. The function must give back θc, φc and Optica's point on the mirror to rounding (about 1e-9).
3. **Real optics:** LHCb22Upg1 RICH1 and RICH2, FTDR RICH2, split RICH1 and RICH2. With the true emission point (it is
   in the photon's wavelength tag, wl + k nm: decode k) the θc residual must be zero to rounding. Then the two
   hypotheses of the split optics against the truth (decision 2). (Done 2026-12-19, see Progress: the check traces
   its own photons, so the truth comes from their segments, not from a wavelength tag; with the window correction.
   Split RICH2 done on 2026-12-20, after its geometry fix.)
4. **`optics.nb`:** the code moves from the temporary notebook into `optics.nb`, after the single-track performance
   section (decision 3). For each track, θc residuals with an assumed fracOfTrackPath give the emission-point error, and pixelized
   hits the pixel error. New lines in the run summary, then the headless baselines regenerated
   (`validation/RunOpticsCheck.ps1`). (Done 2026-12-20, see Progress: the code in `src/quarticBackTrace.wl` and
   `src/quarticBackTraceOptics.wl`, `optics.nb` calls it; the baselines regenerated with it.)
5. **Later, the simulation:** the same algorithm under the rules of `docs/SIMULATION_DESIGN.md` §2 (packed arrays;
   roots without `FindRoot`: closed form or a fixed number of Newton steps).
