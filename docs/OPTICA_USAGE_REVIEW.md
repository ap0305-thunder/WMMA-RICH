# How optics.nb uses OpticaEM: review of 2026-12-17

Scope: `notebooks/optics.nb` (read through `validation/native-sources/optics-native.wl`, written "nat" below),
`src/optics.wl`, the `src/optics-def-*.wl` files and `src/ARCBarrelOptica.wl`. Each use was compared with
Optica 5.90's documentation (the usage texts) and its source in `...\Wolfram\15.0\AddOns\Autoload\OpticaEM`.
The source was read only to understand what Optica does: this note describes that behaviour in its own words and copies
no Optica code (Optica's licence).

The most important points were checked with small headless Optica traces (a watchdog limited memory to 4 GB; each run took
under 1 min and peaked at 0.4 GB). Each finding says whether it was **tested**, **read in the code** or is **plausible**.
Nothing in the project was changed.

## A. Wrong now: affects current results

### A1. The quartz window is BK7, not fused silica (tested; fixed 2026-12-17)
**Fixed 2026-12-17:**
- `ComponentMedium->fusedSilicaMalitson` in the three definition files. This is the project's `nRefrFQrtz`
  (Malitson 1965), registered as an Optica medium the way `ARCBarrelOptica.wl` does it. It is valid from 200 to 900 nm;
  Optica's own `F_SILICA` stops at 210 nm and gives n = 1 below.
- The LHCb22Upg1 baselines were regenerated. See the history in `tests/reference/optics/README.md`.

- **Where:** `optics-def-LHCb22Upg1-rich1.wl:247-256` and `-rich2.wl:253-262` build the window as
  `PlanoConvexLens[0, ..., OpticalMedium -> "F_SILICA", ...]`. `useQuartzPlate = True` in both files.
- **What Optica does:**
  - `OpticalMedium` is a ray option, so on a component Optica ignores it without a message.
  - A lens takes its glass from `ComponentMedium`, whose default is BK7.
  - The BK7 model covers 0.35 to 2.3 µm only. That is the `ModelRefractiveIndex::WaveLength` warning of TODO item 3.
- **Test:** a window 8 mm thick, tilted by 30°, with the index read from the refraction angle. Fused-silica values from
  the Malitson formula: 1.4701 at 0.40 µm, 1.4878 at 0.30 µm.

  | wavelength | as built (`OpticalMedium`) | `ComponentMedium -> "F_SILICA"` | no medium given |
  |---|---|---|---|
  | 0.40 µm | 1.5304 (BK7) | 1.4697 | 1.5304 |
  | 0.30 µm | no refraction | 1.4874 | no refraction |
  | 0.25 µm | no refraction | 1.5074 | – |
  | 0.20 µm | no refraction | no refraction (F_SILICA starts at 0.21 µm) | – |

- **Effect:**
  - Above 350 nm the window refracts like BK7: n about 1.53 instead of 1.47.
  - Below 350 nm the ray crosses the window undeviated: Optica's message says it uses the closest wavelength, but the
    traced ray is not refracted.
  - The gun of the baselines is at about 0.31 µm, so in the LHCb22Upg1 baselines the window has no optical effect.
  - The lateral shift is small: sub-mm for 8 mm near normal incidence. The chromatic term from the window is wrong,
    though.
- **Fix:**
  - use `ComponentMedium -> "F_SILICA"` in both files, and in FTDR RICH2 when its window is added;
  - keep wavelengths at or above 0.21 µm, or decide what happens below;
  - the RICH1 and RICH2 LHCb22Upg1 baselines will change (new reference after the fix).
- This closes TODO item 3.

### A2. chr runs: the focusing error is −1 for every track (read in the code; this is TODO item 31, point 2)
**2026-12-18:** left as is until the chr source is reviewed as a whole (owner). Comments now explain it at the cause
(`CherenkovPhotonsXYTrack` in src/optics.wl, where the id is built) and at the gate, in both halves of
`doEvalOpticsPerformance` (optics.nb). Every chr run so far reports "no values" for the focusing and pixel errors.

- **Why:**
  - The chr source maps `CherenkovPhotonsXYTrack` over `listOfWavLenSim` with id 0 (nat:4327-4348). The track id is built
    from the angles only (src/optics.wl:1476-1477), so all wavelengths of a track share one SourceID.
  - The analysis groups hits by SourceID (nat:7308, "mix different wl together"), then by azimuth (the ray counter of
    `RaySourceNumber`, nat:7730). One azimuth group therefore holds numPhoAlongTrack × (number of wavelengths) hits.
  - The focusing error is computed only when `1 < n <= numPhoAlongTrack` (nat:7925; the L half at about 8187). In chr
    it never is.
  - `Mean[Select[..., NumericQ]]` is then `Mean[{}]`, and `azzera` turns it into −1 (nat:8457).
- **Knock-on:** the PixelError cells drop rows whose focusing error is not numeric (about nat:8718), so chr tracks never
  reach those tables either.
- **Not a fix:** relaxing the gate. `First`/`Last` of a mixed group would compare (λ1, first emission point) with
  (λ8, last point), mixing the chromatic spread into the emission-point error.
- **Fix, either:**
  - one id per (track, wavelength), using the third field of `encodeTrackId` (the wavelength index);
  - or keep one id per track and also group by base wavelength.

### A3. `getTrackGeometry` does not check where its points are (read in the code and tested; fixed 2026-12-18)
**Fixed 2026-12-18** (src/optics.wl and its native copy; the message in optics.nb):
- **Later the same day (owner):** the three `getTrackGeometry` messages below are printed `WARNING on track geometry`
  lines (`Print`), not `Message`s: they are only warnings, and in the notebook a Message cell shows as an error.
- The segments of the track are read in one `ReadRays` call, `{RayStart, RayEnd, SurfaceCoordinates, ComponentNumber}`,
  in order along the ray.
- **Track end:** the first segment must end on a primary mirror. If it does not, the track is skipped, with the message
  `getTrackGeometry::notOnPriMirror`. The function returns Null, as for its other errors, and
  `CherenkovPhotonsXYTrack` leaves no entry in the source (2026-12-22; before, a Null, which Optica's traces ignore but
  `ManipulateSystem` does not: section E).
- **Focal-surface point:** the end of the segment that ends on a focal surface. If no segment does, the track is kept,
  because its photons may still reach the PDA, but it has no ring centre: message `getTrackGeometry::notOnFS`.
  `doEvalOpticsPerformance` then skips the track in the non-split optics, the only place that uses this centre; its
  message now says that the track may miss the PDA.
- **Component numbers:** from the selectors of the run: `onThePriMirror` and `onTheFS`, or, for the split optics,
  `onThePriMirrorL/H` and `onTheFSL/H` (SPLIT optics INIT cell). If they are not defined, the old points are used, with
  the message `getTrackGeometry::noComponents`.
- **Traced once:** `tracedTrack =`, not `:=`.
- The owner's L/H check of the split optics no longer takes `First` of an empty list (the `First::nofirst` of TODO 28).
- **Tested** on a small Optica system (a spherical mirror and a screen):
  - track on the mirror and the screen: the same four points as before;
  - reflection off the screen: before, a point on the Boundary; now no ring centre, with the message;
  - track off the mirror: before, the "track end" was on the Boundary; now the track is skipped, with the message;
  - selectors not defined: the old points, with the message.
- **Caller:** `CherenkovPhotonsXYTrack` did not stop when `getTrackGeometry` returned Null: its test
  `Length@Flatten@y < 1` is False for Null (`Flatten[Null]` stays unevaluated, of length 1). It went on with
  `Part::partd` and made a few photons from a wrong geometry. Its test is now `!ListQ[y] || ...`. This path existed
  before; the first baseline run of the fix was the first to reach it.
- **Baselines** (six configurations, tests/reference/optics/README.md):
  - LHCb22Upg1 RICH1 and RICH2: the gun tracks at θY = 0 pass under the primary mirror and end on the box (2 of 8
    tracks in RICH1, 4 of 24 in RICH2). Their focusing errors, 0.02 mrad against 0.17 to 0.9 mrad for every other
    track, were artefacts of the wrong emission segment. They are now skipped; the other hits and result rows are
    identical. Regenerated.
  - FTDR RICH1 and RICH2, RICH1 Split: identical, no new message.
  - RICH2 Split: identical. 18 of 24 gun tracks miss both primary mirrors, and the other 6 reflect off the focal
    surfaces (TODO 28, C below); none of the skipped tracks gave hits before.
- **For the owner:** the gun grid of LHCb22Upg1 starts at θY = 0, under the mirror (the RICH1 definition file has
  `minThetaTrsvrsTrack = 0.050`). Starting the grid at the mirror edge would give those rows real values.

The finding as written on 2026-12-17:
- **The focal-surface point:**
  - `rOnTheFS = Last@ReadRays[tracedTrack, RayEnd]` and `rOnTheFS2D = Last@ReadRays[..., SurfaceCoordinates]`
    (src/optics.wl:1578-1579) take the last ray segment.
  - That segment ends on the PDA only if the reflected track reaches it. Otherwise it ends on a Boundary wall, and the
    "ring centre" silently becomes a point on the box.
  - The check `Length@rOnTheFS < 1` never fires. The selector version (with `onTheFS`) is commented out on the same line.
- **The track end:**
  - `{IntersectionNumber->1, GenerationNumber->1}` is the end of the first segment: the first component in list order
    that the track meets. Nothing checks that it is the primary mirror.
  - Where the track misses the primary (an edge, or a gap at the L/H boundary), the emission points
    (`CherenkovPhotonsXYTrack`) are spread up to the wrong point.
- **Fix:** read `{RayEnd, SurfaceCoordinates, ComponentNumber}` with the selector, and report or skip a track whose
  points are not on the expected components.
- **Speed only:** `tracedTrack :=` (SetDelayed, src/optics.wl:1547) re-runs `PropagateSystem` on every `ReadRays`, 5 to 7
  times per call. `=` inside the Module is enough.

### A4. The beam-line filter also removes the real chr track at (0, 0) (read in the code; by design)
**Owner, 2026-12-18:** correct as is. It is a double check: (0, 0) is where the beam really is, so a track there is never
kept, whatever its source. A comment in the ELAB cell of optics.nb now says so.

The finding as written on 2026-12-17:
- The ELAB cell deletes every row with θY = θX = 0 (nat:8484). The chr source has a real track there (nat:4327).
- The beam line is marked by srcNum = 999 in the id, which is a safer test.

## B. Traps: not active now, but they would bite

### B1. A sequential `TurboTrace` drops sources that share a SourceID (tested)
- **Test:** two cone sources with the same SourceID gave 12 of 24 rays with `TurboTrace[..., SequentialTrace -> True]`,
  with no message. With different ids, or with Optica's own ids, it gave all 24. `PropagateSystem` and the
  non-sequential `TurboTrace` gave all 24.
- **Why it matters:**
  - The project gives one id to all emission points of a track.
  - `chrPhoXYAtZ` and `CherenkovPhotonsXYTrack` give every source created without an id the same default,
    1234567890.
  - Today only `simul`/`doSimul` uses a sequential TurboTrace, and it is never called. But TurboTrace is the fast path
    that Phase 0 item 4 of the simulation plan wants to time.
  - For the simulation: one SourceID per source, or a non-sequential TurboTrace.

### B2. `SequentialTrace` has no effect in `PropagateSystem` / `AnalyzeSystem` (tested and read in Optica's source)
- **Test:**
  - A ray along +x, with a mirror at x = 1000 and a screen at x = 2000.
  - With the screen listed before the mirror, the ray went through the mirror to the screen. This happened with
    `SequentialTrace -> False` too.
  - With the mirror listed first, it reflected. Inside `Resonate[...]` it reflected whatever the order.
- **What Optica does:**
  - It always traces components in list order.
  - A ray only goes on to later components; it skips a component it does not meet.
  - The trace is non-sequential only inside a `Resonate` group.
- **Today:** the list orders follow the light path (primary, secondary, window, PDA; in the split optics the L and H
  mirrors side by side), so results are right.
- **Limits:**
  - a hit out of list order is never traced (e.g. an L photon that meets the H primary after its own);
  - `SequentialTrace -> False` in the AnalyzeSystem cells (nat:5068, 5093) and `-> True` in `getTrackGeometry` do
    nothing.

### B3. `TurboTrace`/`TurboPlot` with a scout trace leave out surfaces the scout rays miss (Optica's documentation)
- **How it works:** with `SequentialTrace -> True` or `ScoutTrace -> True`, Optica first traces one axial "scout" ray per
  source. It compiles only the surfaces those rays hit.
- **Where:** the TurboPlot cell (nat:5179-5197, `turboTraceYes`) is graphics only. Photons that reach a surface that no
  track axis hits (for example the other half of the split optics) vanish from the picture.
- `ScoutRays -> True` is not a valid value; Optica takes it as Automatic.

### B4. SourceID and `encodeTrackId` (tested and read in the code)
- **Integer ids only:**
  - Optica keeps a user SourceID only if it is an integer; otherwise it assigns its own without a message.
  - `encodeTrackId[t1_Integer, ...]` stays unevaluated for real arguments, and the track id would then be lost.
  - Today the callers use `Round`.
  - In the tests the id came back exactly, from `PropagateSystem` and from `TurboTrace` (TurboTrace stores it as a
    machine real, which is exact for these values).
- **Range check:** `encodeTrackId` rejects `t > scale` (src/optics.wl:1625-1627), so 1000 passes and overflows into the
  next field. It should be `t >= scale`, i.e. 0 to 999.
- **Negative angles** return 1234567890, so all such tracks merge into one fake track (θY 890, θX 567).

### B5. Selector bookkeeping in the split optics (read in the code)
- **With `resonate = False` (the default):**
  - the split definition files define no `onThe*` selectors;
  - the run depends on the SPLIT INIT cell of the notebook (nat:4076-4090: focal surfaces L/H = components 5/6, box = 7);
  - the numbers are right for `{priL, priH, secL, secH, PDAL, PDAH}`, but they live far from that list.
- **With `resonate = True`:**
  - the PD group becomes component 3 and the box component 4, while `onTheFSL`/`onTheFSH` stay at 5/6;
  - the file's `onTheBox :=` fails, because the INIT cell has protected it;
  - the analysis would find no focal-surface hits.
- **Non-split:** the cell at nat:5943 sets `onTheFS` to component 4. The definition files protect it, so the Set fails
  with a message and the file's value stays (3 without window, 2 with resonate). This is harmless now, but wrong if
  someone unprotects it.

### B6. Swapped θX/θY in unused functions (read in the code)
- `chrPhoXYAtZ` takes (θc, θX, θY, ...). The live callers pass the right order: `CherenkovPhotonsXYTrack`, through the
  chr and gun sources.
- Swapped, but not used:
  - `CherenkovPhotonsXYUniformAlongTrack` (src/optics.wl:1438, used only by `simul`);
  - `CherenkovPhotonsXY` (src/optics.wl:1393-1422, unreferenced);
  - the id of `mySourceChromFocusSpread` (nat:4533-4551, not selected);
  - the commented chromatic-error table (nat:4570-4581).
- Worth fixing, or deleting, before anyone reuses them.

### B7. Smaller points
- **`ellipse3D`:**
  - It is defined only in a non-initialization cell (nat:3606-3626), by `Solve`, taking root `[[2]]`.
  - If that cell is skipped, or Solve orders its roots differently, the mirror moves to the far side.
  - With a = b = c = 1 in every file, the "ellipsoid" mirrors are spheres anyway.
  - A closed form in `src/optics.wl` would be safer.
- **Emission order:**
  - The focusing error takes `First`/`Last` of each azimuth group in ReadRays order, and `focErrCoeff` assumes that
    lost photons are at the ends of the track.
  - If a middle photon is lost, the error is scaled wrongly.
  - The emission point is in the wavelength tag (wl + k nm) but is never decoded from it. Decoding k would be exact.
- **Back-tracing diagnostics** (on standby): `halfOpenAngle` (degrees) is used as radians in src/optics.wl:1065-1095 and
  as mrad at src/optics.wl:1119.
- **`myBoundary`** is built (Set) before the definition files reset `zBoxMin`/`zBoxMax`. For FTDR RICH2 it is the larger,
  older box that keeps the primary vertex inside.
- **FTDR test:** the NON-SPLIT INIT cell tests `whichOptics == "FTDR"`, which never matches `"LHCb35Upg2FTDR"`. The
  definition files do the work anyway.
- **Ignored options:** `FlatSubstrate`, `FrontSurface` on thin mirrors and `DesignWaveLength` on a flat plate have no
  effect. A radius 0 for a flat mirror works (Optica treats it as planar).
- **Butterfly:** `TwistAngle` takes degrees, but it is written as `0 Degree` (radians). This is harmless while it is 0.

### B8. Rays travel in Optica's default Air model, valid from 300 nm (tested; fixed 2026-12-18)
- **What happened:** the sources set no medium, so the rays travelled in Optica's `Air` (0 °C, 760 mmHg; defined from
  0.3 to 1.7 µm). Below 300 nm each refraction warned `ModelRefractiveIndex::WaveLength` (Air model) and used the Air
  index at 300 nm, n = 1.000282 (corrected 2026-12-18: this note first said n = 1). Only the `chr` source has photons
  below 300 nm (201 nm); the gun source uses the median wavelength, about 305 nm.
- **Effect:** the medium matters only where rays refract, at the quartz window (LHCb22Upg1). Air instead of the gas
  (C4F10: n = 1.0016 at 201 nm) changes the shift of a ray in the 8 mm window by about 1 to 3 µm (rays at 10° to 30°).
- **Fix (2026-12-18):** `src/optics.wl` defines the Optica medium `radiatorGasOptica`, whose index is the run's own
  `theRefrIndex` (the global copy of the radiator index that `calcRICHYield` sets, at the radiator's pressure and
  temperature; `chrnkvAngle` uses it too), and `chrPhoXYAtZ` gives it to every cone as
  `OpticalMedium` (where the ray starts) and `IntrinsicMedium` (where it goes back after a component).
  - Both are needed: with `IntrinsicMedium` alone the warning stays, because the ray starts in Air (tested).
  - `chrPhoXYAtZ` builds all chr and gun photons. The `grd` and `line` sources still travel in Air.
  - A message raised inside Optica's trace (from the medium function) made a test trace run away in memory: the check
    that the radiator index is set is made when the cones are built, and the medium falls back to n = 1 silently.
  - The first version (commit adff3f4) read `refrIndex`, which is local to `calcRICHYield`: in optics.nb it stayed
    unevaluated, so the rays were traced with n = 1 (the check above gave a message for each cone). Fixed the same
    day by reading `theRefrIndex`.

## C. Geometry found on the way (not about how Optica is used)

These were found by a hand trace in the bending plane and by the baselines. They are **plausible** and need the
owner's judgement.

- **RICH2 Split, H chain:**
  - Photons reflected by the H primary land 275 to 694 mm from the centre of the H secondary, which is 400 mm wide
    (`optics-def-LHCb35Upg2Split-rich2.wl:251-257, 308`), so they miss it.
  - The L chain accepts only about 3 to 22 mrad.
  - This fits the baseline (hits for 2 of 24 gun tracks) and is the likely cause of TODO item 28.
- **RICH1 Split, PD shift (fixed 2026-12-22: shifts 0, azH 0, applied once; `docs/TODO.md`, Done):**
  - `theShiftOfThePDAL = -20` and `...H = -1` are applied at once (`optics-def-LHCb35Upg2Split-rich1.wl:155-159`).
  - The later `= 0.` with "WRONG IMPLEMENTATION: TO FIX" (lines 228-229) comes after the positions are computed, so it
    changes nothing. The baseline positions include the shift.
  - The H shift uses azH = 90°, so it moves out of the bending plane, not along the screen normal.
- **RICH2 Split, L plane:** it is about 156 mm in front of the paraxial focus (R/2 = 5266 mm for R = 8600·√1.5; the
  central path is about 5110 mm). It fits R ≈ 10.2 m, as if the radius changed without moving the plane.
- **Butterfly primary:** `deltaRadiusPriMirL = 100` puts the vertex 100 mm upstream of its stated position
  (`optics-def-LHCb35Upg2Split-rich1-butterfly.wl:186`).

## D. Checked and correct

- **`ConeOfRays`:**
  - its spread is the full cone angle in degrees; the code passes `2*halfOpenAngle` with `halfOpenAngle` in degrees, or
    `chrnkvAngle[...]/Degree`;
  - **tested:** every ray is at 0.0313 rad from the track, centred on it and pointing downstream;
  - `NumberOfRays` rays are evenly spaced in azimuth.
- **Placement:** `MoveDirected[..., SideOfObject -> Before]` with the aim point at half the position puts the source on
  the track, oriented along it (tested). `Move` tilts are in degrees, and every tilt is passed as `/Degree`.
- **Wavelengths:** they are in µm (`/1000` from nm). **Tested:** they survive `PropagateSystem` and `TurboTrace` exactly,
  so the k-nm emission tag is safe. Only the window (A1) depends on wavelength.
- **SourceID** is kept through the trace when it is an integer (tested). The `RaySourceNumber` format is as the code reads
  it.
- **Mirrors:**
  - The radius sign, the centre placement and the 180° tilts of the non-split optics agree with Optica.
  - The RICH2 LHCb22Upg1 centre of curvature equals the LHCb 2002-009 value, and `calcSphericalPrimaryMirror` and
    `doCalcSphereCenter` agree with it.
  - Rectangular apertures are full size and centred. The `CustomMirror` sag is in local coordinates.
- **`Transmittance`** is on Optica's percent scale: 100 for the window, 0 for the screens, which then absorb.
- **Selectors:**
  - `ComponentNumber`/`SurfaceNumber` select the surface at the end of a segment;
  - `SurfaceCoordinates` gives local 2D coordinates on that surface (tested);
  - `RayTilt` is the incoming direction;
  - the hit cell reads all quantities in one `ReadRays` call, so they stay aligned.
- **Non-split numbering:** the focal-surface and box numbers match the component lists. The PD planes are near R/2
  and near normal incidence.
- **Loading:** OpticaEM is loaded once per kernel (`Once`), with a stop if it fails. A script kernel needs the
  input-history line of `RunOpticsCheck.wls` (Optica's loader loops without it).
- **ARC:** the `Transpose` before `Rotate` in `ARCBarrelOptica.wl` is right (Optica transposes the matrix it is given).
  The intersection hooks return the form Optica expects, and the ARC lens uses `ComponentMedium`, the correct option
  (unlike A1).

## E. ManipulateSystem and the focus scan (review of 2026-12-22)

### E1. The ManipulateSystem cell gave many messages (tested; fixed 2026-12-22)
- **Messages of the old cell:** 91 in the split RICH2, 82 in RICH1 LHCb22Upg1. The panel worked. Causes:
  1. a Null in `mySource` for each track that `getTrackGeometry` skips (2 of 7 in the split RICH2). The traces ignore it;
     `ManipulateSystem` reads it as a component;
  2. the slider names were the H and L ones, which exist only in the split optics;
  3. the component labels ("PRI-MIR", ...): `ReplacePart::partw`, harmless, from inside `ManipulateSystem`.
- **Fix:**
  - `CherenkovPhotonsXYTrack` (src/optics.wl) returns Nothing for a skipped track;
  - the cell takes any other Null out of `mySource`, and lists the source first and `myBoundary` last;
  - the slider names are read from the optics definition in use (`myOptics`: every variable `...Var`) and printed;
    `slidersOf`, at the top of the cell, chooses them by a part of the name (`{"Screen"}`, `{"PriMir", "tiltScreen"}`,
    `{""}` for all);
  - `ReplacePart::partw` is silenced with `Quiet` for that call only.
- **Source:** the panel uses `mySource`. Above `maxRaysManipulate` (2000) rays the cell prints a warning; to make the
  panel lighter, change `mySource` itself.
- **Tested** in a script kernel, with the full gun source (612 rays in RICH1, 1020 in the split RICH2): no message when the
  panel is built, at its first update, or with each slider moved; the rays follow each slider. Time: 12 to 16 s to build
  and 0.6 s for an update; with 2400 to 4000 rays, 23 to 34 s and 2 s.
- **All the sliders** (14 in RICH1, 20 in the split RICH2) move the rays with no message, except `radiusSecMir...Var`:
  the secondary mirrors are flat (radius 0), and their radius slider changes nothing.

### E2. The focus scan of OPTICS OPTIMIZATION (tested; open for the split optics only, TODO 35)
**Checked again on 2026-12-22** with the owner's run (RICH1 LHCb22Upg1, 20 tracks x 24 azimuths): **the scan is correct**.
All its 3360 photons reach the PDA, and its 480 foci agree within 0.022 mm with an independent tracer (tested against the
Optica gun traces of the six optics: 5709 of 5712 rays with the same path). No photon is lost in the other three
non-split optics either. The first and the fourth point below matter only for the split optics:

| Split optics | cases | all 7 photons on one PDA | part | none | tracks that miss the primaries |
|---|---|---|---|---|---|
| RICH1 | 480 | 440 | 23 | 17 | 0 of 20 |
| RICH2 | 336 | 261 | 3 | 72 | 21 of 35 |

In RICH2 the scan starts at 0.05 rad, where all the light goes to PDA-H: the "L" fit (tracks 1 to 4) uses H foci only.

- `FindFocus` gives a focus also when no photon reaches the PDA: split RICH2, track (0.0675, 0) rad, azimuth 180 degrees,
  a focus with a 21.5 mm spot and no message. A skipped track leaves no source, and `FindFocus` then fails with many
  messages. The scan should keep only the cases where all the photons are on the PDA.
- `allTracedTracks` is filled with `tracedTrack`; the trace of the loop is `traced`. Only its size is printed: no effect.
- `allResults`, `numPhoAlongTrack` and `numPhoInAzimuth` of the main run are overwritten.
- The L and H fits use fixed track ranges (`[[1;;4]]`, `[[9;;]]`), not the plane that was hit.
- `usedTrackAngles` is {thrdDim, trnsvrs} in the test loop and {trnsvrs, thrdDim} in the scan. The test loop also shows
  another grid (24 tracks, thrdDim 0 to 0.3; the scan has 20, 0 to 0.25 in RICH1). The scan itself is not affected.
- "OPTIMIZE - to be fixed": `system /. focus` changes nothing, because the system does not contain `FocalPoint`.
- **Correct:** where all the photons reach the PDA, `FindFocus` agrees with a least-squares focus within 0.0015 mm (80
  cases, RICH1 LHCb22Upg1).

## Suggested order

1. **A1 (window material):** done 2026-12-17.
2. **A2 (chr focusing error):** with the review of the chr source (owner, 2026-12-18); comments added. This closes
   TODO 31, point 2.
3. **A3 (getTrackGeometry checks):** done 2026-12-18. A4 (beam-line filter) is by design (owner). B4 (`encodeTrackId`
   range) is still open.
4. **Before Phase 0 item 4 (Optica timing):** B1 and B3, so that the benchmark uses distinct SourceIDs and no scout trace.
5. **C:** the owner's call on the RICH2 Split H chain (TODO 28), the RICH1 Split PD shift and the RICH2 Split L plane.
