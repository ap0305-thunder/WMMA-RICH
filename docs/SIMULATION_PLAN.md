# RICH simulation framework: evaluation and plan

2026-12-16. Status: decisions of 2026-12-16 and 2026-12-17 recorded (§10); Phase 0 items 1 and 2 done (2026-12-16),
item 3 done (2026-12-17): the design is in `docs/SIMULATION_DESIGN.md`. Nothing in `src/` is changed by this document.

## 1. Goal and scope

A standalone simulation of Cherenkov light in gaseous RICH detectors, built from the code of this project:

- multi-track events (ten to a few tens of tracks, up to 100 in selected runs; up to 1000 events per run), any charged
  particle, momentum 1 to 1000 GeV/c;
- unidirectional, constant magnetic field, its direction set per detector (vertical up for LHCb);
- Cherenkov photons generated along the track, which may be curved;
- optics, three options:
  - toy paraxial optics;
  - Optica CAD: this option follows exactly what `optics.nb` does, extended to many curved tracks;
  - geometricalOptics (analytic) for cross-checks, controls and analytical support;
- photon transport, quartz window, pixels (scheme to be decided later), parametrised photon detection efficiency (PDE);
- one detector half simulated, using the symmetry;
- later: multiple scattering in the gas radiator, scintillation in the gas, more to be decided;
- experiments (2026-12-17): LHCb (RICH1 and RICH2, several optics variants), ARC (a stub), ALADDIN (empty for now),
  and an empty template for new experiments;
- a later translation to C++ made easy (2026-12-17): the part that would be translated is written as it would be in
  C++ (`docs/SIMULATION_DESIGN.md`, §2).

Out of scope for now: aerogel and other solid radiators, track and ring reconstruction, PID likelihood. Back-tracing
is on standby. The simulation keeps the truth links (photon → track, hit → photon), so that these can come later.

## 2. Evaluation in short

- **Physics data and formulas are good and checked**: gas refractive indices with p/T scaling, fused silica, PDE
  tables, mirror reflectivity, Frank-Tamm yield, the closed forms of `physicsGeneral` and
  `CalculatorFormulas.wl`, and the regression references in `tests/reference/`. They are reused as data and as
  validation oracles.
- **Simulation pieces exist; they are rewritten, keeping their algorithms**. Cherenkov generation, Optica tracing,
  back-tracing and pixelization live in `optics.wl`, driven by `optics.nb` cells. They handle one straight track at a
  time, use Optica only, hold their state in globals and print while they run.
- **Two things are settled before the simulation starts (Phase 0)**: the refractive indices read the global p/T,
  which the last `calcRICHYield` call sets (the simulation fixes the index of each radiator once instead,
  2026-12-16), and `calcRICHYield` (65 s) prints, exports and sets many globals instead of returning its results
  (the simulation runs it once per configuration and keeps its results as data, 2026-12-16).
- **`ARCBarrel.wl` / `ARCBarrelOptica.wl` are the right pattern**: a package with a real Private section,
  Associations in and out, no globals, exact analytic surfaces installed into Optica, and Optica media from tables.
- **The new work is**: the event model, tracks in a magnetic field, emission along a curved track and its intersection
  with the radiator surfaces, the toy and exact optics backends, the Optica option extended to many curved tracks, the
  quartz window and the detector model in every backend, and a validation harness.

## 3. What exists today

| Piece | Where | Reuse for the simulation | What stands in the way |
|---|---|---|---|
| Gas refractive indices (He, Ne, CO2, C2F6, C4F10, CF4): one-pole Sellmeier, ideal-gas p/T scaling | `src/inputDataForRICH.wl`, gas radiators section (`nRefrC4F10` line 1203, p/T globals 920–956) | coefficients and formulas | n(λ) reads the global p/T (`theFullCf`, from `theRealGasPresMbar` / `theRealGasTempKelv`), which the last `calcRICHYield` call sets; 23-digit arbitrary precision (`precisionify`, `physicsGeneral.wl:86`) is slow in loops; vacuum or medium wavelength is marked unchecked in the source |
| Group velocities `vg…` | `src/inputDataForRICH.wl:1307` | photon time of flight | evaluated when `inputDataForRICH.wl` loads (`Evaluate` in the definition), so they keep the cavern p/T whatever the radiator; so does the CO2 index `nRefrC1O02` (defined with `=`) |
| Fused silica (Malitson Sellmeier) | `src/inputDataForRICH.wl:878` | quartz window | — |
| PDE tables (MAPMT22, MPPCHPK, SIPMFBK, TB2021A, …) | `src/inputDataForRICH.wl`, MAPMT / MPPC sections | parametrised PDE | check whether the PDE includes the sensor's own window before adding a separate loss |
| Mirror reflectivity (RICH1 2022 sample) | `src/inputDataForRICH.wl:778` | loss at each reflection | one curve for all mirrors |
| Yield and spectrum: `calcRICHYield`, `calcDetectedPhotons` | `src/RICH.wl:764`, `:1320` | reference values (oracle); spectra for the sampling | prints and exports; sets globals (`theRefrIndex`, `wavLenMean`, …); its constant efficiency factors include the geometric acceptance (`eff0…`, MaPMT EC/column fill), which a simulation must produce, not multiply in |
| Photon energy sampling `generatePhotonEnergy` | `src/RICH.wl:633` | idea | one `FindRoot` per photon on the CDF of the last `calcDetectedPhotons` run; it samples the *detected* spectrum (PDE × R² folded in) and prints a histogram |
| β, θc, thresholds, masses | `src/physicsGeneral.wl` | yes | arbitrary precision |
| Cherenkov photons for Optica `cherenkovPhotonsRandomGenerate` | `src/optics.wl:774` | algorithm and the `CustomRays` format of the Optica option | straight track only, `AppendTo` loop, globals (`zBoxMin`, `theWavLen`, `exportTrue…`), prints |
| Track end point and ring centre by tracing the track as a ray `getTrackGeometry` | `src/optics.wl:1528` | fine for straight tracks | replaced: not valid for curved tracks |
| Back-tracing: quartic solution for one spherical mirror; general back-trace by forward-trace grid scans | `src/optics.wl:609–625`, `:1105` | on standby | how it works and a plan for the quartic: `docs/archive/BACKTRACING.md` (2026-12-19); the method: `docs/optics/optics.pdf`, section 8 |
| Pixelization `pixelize` | `src/optics.wl:1649` | idea | one plane, square grid, globals (`tiltScreen`, `zScreen`) |
| Optics definitions | `src/optics-def-*.wl` | the geometry of the Optica option; numbers for the toy and exact options | scripts that set globals; one detector half; quartz plate not built consistently (Split RICH1 file, line 17: "TO ADD CONSISTENTLY THE QUARTZ PLATE"); FTDR RICH1 is a stub; the Split primary mirrors are ellipsoids (`CustomMirror` with `ellipse3D`) |
| Detector registry | `src/detectors.wl` | add a simulation entry per detector | optics only today |
| ARC barrel geometry and Optica adapter | `src/ARCBarrel.wl`, `src/ARCBarrelOptica.wl` | the pattern to follow | own frame {Z beam, X, Y}; field along the beam |
| geometricalOptics | `notebooks/geometricalOptics.nb` (`src/geometricalOptics.wl` holds only the vector-algebra helpers) | analytic support: photon reduced to a meridional ray, focusing (emission-point) error `calcFocusingError`, analytic ray to an arbitrary focal surface, quadric ray tracing | derivations in notebook cells, symbolic, not callable as functions |
| Independent closed forms | `tools/calculator-formulas/CalculatorFormulas.wl` | oracle for N_ph, σ_chr, σ_emission, σ_pix | — |
| Tests | `tests/` | add simulation tests | — |

## 4. Gaps against the goal

| Requirement | Today | Needed |
|---|---|---|
| Standalone, loadable in a plain kernel | runs from `optics.nb` cells, through the notebook bootstrap chain | packages without front end, prints or settings at load time (the Optica option may keep the `optics` case loaded, §5.4) |
| Multi-track events | one track at a time | event model: tracks → photons → hits → pixels, with truth links |
| 1–1000 GeV/c, any particle | high-momentum assumptions in places ("ONLY for high-momentum track this ring center is correct") | θc(β, E) and yield(β) per track, thresholds |
| Magnetic field, curved tracks | none | field per detector, helix propagation, intersection of the helix with the radiator surfaces |
| Photons along a curved track | straight track | emission along the arc length, cone around the local tangent |
| Toy paraxial optics | only the calculator closed forms | backend |
| Optica | single straight track, notebook-driven | the `optics.nb` path, fed with the photons of many curved tracks |
| geometricalOptics cross-checks | notebook derivations | packaged analytic functions and an exact tracer |
| Photon transport and losses | constant factors and wavelength curves in `calcDetectedPhotons` | per photon: mirror R(E) at each reflection, gas transmission, window, PDE, constant factors |
| Quartz window | constant 0.98² (`RICH.wl:1453`); Optica plate in some files | refraction, angle-dependent Fresnel transmission, absorption, in every backend |
| Pixels | square grid on one plane | pixel-layout interface; MaPMT and MPPC layouts when the scheme is decided |
| Parametrised PDE | tables | interface: table or function of E (later angle, position) |
| Later modules | — | hooks: track stepper (multiple scattering), second photon source (scintillation) |

## 5. Design decisions

1. **New packages, no new notebook code.** Follow `ARCBarrel.wl`: `BeginPackage` with a Private section, usage
   messages, Associations in and out, no globals, no `Print` at load (a verbosity option instead), plain ASCII
   names. Written directly as `.wl` (no native copy, as for `ARCBarrel.wl`). A loader case `"sim"` in
   `LoadProject.wl`, and loadable alone with `Get` in `wolframscript`.
2. **Frames.**
   - LHCb: RICH1 and RICH2 share one detector-frame convention, {beam, transverse, third}; RICH2 is the RICH1
     layout rotated by 90° about the beam. Each detector has a placement in the LHCb global frame (x horizontal,
     y vertical up, z along the beam). The field, vertical up, is therefore along the transverse axis for RICH1 and
     along the third axis for RICH2.
   - ARC: its own frame {Z beam, X, Y} (`ARCBarrel.wl`), field along the beam.
   - Axes, signs and placements fixed in `docs/SIMULATION_DESIGN.md` §4 (2026-12-17): every detector frame is beam
     first, as Optica's; RICH1 e2 = +y, RICH2 e2 = +x; the field is along +e2 (RICH1), +e3 (RICH2), +e1 (ARC).
3. **One half, by symmetry.** The optics files describe one half. The generator produces the tracks of the modelled
   half; photons that cross the symmetry plane are lost (an edge effect, to measure later). For RICH1 (halves above
   and below the horizontal plane) the reflection leaves a vertical field unchanged. For RICH2 (halves left and
   right) it reverses the bending, i.e. it maps a track onto the opposite charge: with a charge-symmetric generator
   the two halves are equivalent.
4. **The Optica option follows `optics.nb`.** Same optics-def files, same Optica system (`myOptics`, `myBoundary`),
   same trace functions and run options (`turboTraceYes`, `propagateSystemYes`, `resonate`), same hit reading
   (`onTheFS`, `SurfaceCoordinates`), same photon format (`CustomRays` with `RayStart`, `RayTilt`, `WaveLength` in µm,
   as `cherenkovPhotonsRandomGenerate`). What changes: the photons come from the new emission module, for many
   curved tracks per event. This option runs on the `optics` case in `Global``, as `optics.nb` does.
5. **The track end is not traced any more.** The radiator segment of each track comes from the intersection of the
   helix with the radiator surfaces (entrance plane, mirrors, walls) by root finding along the arc length, with the
   surface numbers of the optics-def files. For the Optica option it is cross-checked by tracing the chords of the
   helix through Optica.
6. **Units**: mm, ns, GeV/c, eV, T. Machine reals; `Quantity` only at the user interface, never in the hot path.
7. **Spectral variable**: photon energy E (eV) inside the code, as `calcDetectedPhotons` already does (no Jacobians, no
   vacuum or medium wavelength question). Wavelength for input and output only; Optica gets the vacuum wavelength in µm.
8. **Data model**: per event, tables as packed arrays (one column per quantity): tracks, photons, hits, pixels;
   truth links by integer IDs. Files that C++ reads (2026-12-17): the run configuration as JSON, tables as HDF5;
   WXF only as a Wolfram cache. Schemas in `docs/SIMULATION_DESIGN.md` §7.
9. **Random numbers**: one seed per run, a seed per event derived from it (each event can be regenerated alone),
   by SplitMix64, so that C++ gets the same seeds; samplers built from uniform numbers only (design §6).
   Spectra sampled from inverse-CDF tables built once per configuration, not `FindRoot` per photon.
10. **Losses, two modes**, recorded in the output:
    - analogue (default): every emitted photon is traced, each loss is a Bernoulli trial where it happens; unbiased,
      with all diagnostics;
    - fast: the losses that depend on E only (PDE, constant factors, mirror R at normal incidence) are folded into the
      sampled spectrum, as `generatePhotonEnergy` does now; about ten times fewer photons to trace.
11. **Optica optional for the other options**: toy and exact run without Optica, so their tests run in
    `wolframscript`; the Optica tests are skipped when Optica is not there.
12. **Speed**: vectorised machine-precision code first; `FunctionCompile` on the hotspots found by profiling (helix
    steps, quadric intersections). Budget in §7, Phase 0.
13. **Polarisation and time** carried per photon from the start: Cherenkov light is linearly polarised in the plane
    of the track and the photon (unpolarised Fresnel at the window first, polarised later); time = track time at
    emission (s / βc) plus the photon flight time with the group velocity (Upgrade II timing).
14. **C++ later** (2026-12-17): two layers. The preparation layer (legacy code, Optica, registry, analysis) stays
    in Wolfram and writes the run input as plain data; the core (tracks, emission, Toy and Exact optics, window and
    sensor, event loop) reads only that input and follows the rules of `docs/SIMULATION_DESIGN.md` §2: typed packed
    arrays, functions of their arguments written for `FunctionCompile`, integer codes, no `Interpolation`,
    `FindRoot` or `RandomVariate` inside. The Optica option is not translated: the exact tracer takes its place.
15. **Experiments** (2026-12-17): `RICHSimExperiments.wl` holds the registry experiment → detectors → variants
    (LHCb, ARC, ALADDIN) and the empty template for a new experiment (`docs/SIMULATION_DESIGN.md` §5).

## 6. Architecture

Files in `src/`, all in packages, all with a `RICHSim` prefix:

| File | Content |
|---|---|
| `RICHSimCore.wl` | units, frames and placements, particle table (masses from `physicsGeneral`), seeds, table constructors (Phase 0) |
| `RICHSimExperiments.wl` | experiments, detectors and variants: frames, placements, field direction, radiator, sensor, the optics of `detectors.wl`; the template for a new experiment (Phase 0) |
| `RICHSimMedia.wl` | gas refractive index and group index of a radiator as functions of E, fixed once from its gas, p and T with the formulas of `inputDataForRICH.wl` (`RICHSimGasMedium`, Phase 0); fused silica; absorption lengths (later) |
| `RICHSimYield.wl` | reference results and efficiency tables of a configuration (radiator, RICH, sensor), kept as data from one quiet, seeded `calcRICHYield` run (`RICHSimYield`, Phase 0): results by name, PDE, mirror reflectivity and detected spectrum on an energy grid, constant factors by name |
| `RICHSimTrack.wl` | field per detector (`"Direction"`, a unit vector, and `"Magnitude"` B); exact helix; radiator segment of a curved track (helix–surface intersections); hooks for multiple scattering |
| `RICHSimEmission.wl` | Cherenkov emission: mean number from L × the Frank-Tamm integral of 1 − 1/(β²n²) (370 eV⁻¹ cm⁻¹, z = 1); Poisson; s uniform along the arc; E sampled from the β = 1 spectrum and accepted with probability (1 − 1/(β²n²)) / (1 − 1/n²), clipped at 0, exact for any β including near threshold; cos θc = 1/(β n(E)); φ uniform; direction from the local tangent; emission time and polarisation; truth θc, φc, E, s |
| `RICHSimOptics.wl` | system description (surfaces: sphere, quadric, plane; apertures; roles; sequence) and the common interface `TracePhotons[system, photons, option]` → hits with a status code (missed mirror, absorbed, outside window, on sensor plane); options `"Toy"` and `"Exact"` |
| `RICHSimOptica.wl` | the Optica option: loads the `optics` case and an optics-def file, turns the photons of an event into `CustomRays`, traces them as `optics.nb` does, reads the hits back into the common hit table |
| `RICHSimAnalytic.wl` | closed forms from geometricalOptics used for checks (meridional reduction, focusing error, analytic ray to the focal surface) |
| `RICHSimSensor.wl` (the former `RICHSimDetector.wl`: "detector" now means RICH1, RICH2, ...) | quartz window (plane plate: Snell with n_FS(E), Fresnel at both faces, absorption); sensor plane; PDE; constant factors; pixel-layout interface: local {u, v} → {module, pixel} or none, plus pixel centre |
| `RICHSimEvent.wl` | generators (particle gun in the modelled half: species, charge mix, momentum spectrum, angular range; track list from file), event loop, run configuration, writer |
| `RICHSimAnalysis.wl` | hit maps, rings per track, photon counts, hit spreads by source (chromatic, emission point, pixel, field), comparisons between options and with the oracles |

The registry of `RICHSimExperiments.wl` names each detector's key in `detectors.wl`, and each variant's optics and
version there, for the optics-def files of the Optica option; `detectors.wl` is not changed (2026-12-17).

Data flow of one event:

```
run configuration
  → generator: tracks of the modelled half
  → propagation in B: radiator segments (arc-length intervals)
  → Cherenkov photons (detector frame, with time and polarisation)
  → optics option (Toy | Exact | Optica as optics.nb): mirrors with R(E)
  → quartz window → sensor plane hits
  → PDE and constant factors → pixels
  → event record: tracks, photons, hits, pixels, truth links
```

**Toy optics.** Ideal focusing: the hit depends on the photon direction only (no emission-point error), through the
focal length and the placement of mirror and detector plane; a flat mirror enters as a reflection. The toy parameters
can come from the description or be fitted on a few rays of the exact option, so that the toy stays consistent with
the full geometry.

**Exact option.** A sequential tracer for spheres, quadrics (the Split ellipsoids) and planes, with apertures,
vectorised in pure Wolfram Language. It implements the exact reflections that geometricalOptics derives, so the
analytic formulas check it ray by ray. It carries the statistics if Optica turns out too slow for the budget.

## 7. Phases

Sizes are rough, for one person: S = a few days, M = one to two weeks, L = three weeks or more.

**Phase 0: prerequisites and foundations (M)**
1. *Refractive index fixed per radiator (done 2026-12-16).* The index is a constant of the experiment, so
   `inputDataForRICH.wl` is not changed. `RICHSimGasMedium[gas, p, T]` (`src/RICHSimMedia.wl`, loader case `"sim"`)
   evaluates the formula of `inputDataForRICH.wl` once at that p and T and returns the refractive index and the
   group index as functions of E that read no global, so a later `calcRICHYield` cannot change them; it also takes
   the radiator names of `calcRICHYield` (`"C4F10-980-293"`). Tests (`tests/SimTests.wlt`): equal to the formulas at
   the same p and T; unchanged when the globals change; n − 1 proportional to p/T; group index equal to 1/`vg…` at
   the cavern p/T.
2. *Reference yield as data (done 2026-12-16).* `calcRICHYield` is not changed (the owner chose this over
   restructuring it with a shim, which stays possible later if the calculator needs a quiet, faster yield).
   `RICHSimYield[radiator, iRICH, sensor]` (`src/RICHSimYield.wl`, loader case `"sim"`) runs it once, without
   printing or writing files, with a fixed seed and keeping the caller's random state, and returns an Association of
   data only: the results by name (`detectorResultsNames`); on an energy grid (0.005 eV) the sensor PDE, the
   reflectivity of one mirror and the detected spectrum for β = 1 (per metre per eV); the constant efficiency factors
   by name and their product. Options: wavelength range, radiator length, samples, seed, grid step, `"Verbose"`.
   About 30 s per configuration, once per run; the result can be saved with `Put`. Gas radiators and RICH 1 or 2
   only. As after any `calcRICHYield` call, its globals hold this configuration afterwards. Samplers (inverse CDFs)
   come with the emission in Phase 1. Tests: `tests/SimYieldTests.wlt` (full run only): the results of
   `tests/reference/yield.wl`; data only; PDE × R² equal to `gE` of `calcDetectedPhotons`; the detected spectrum
   rebuilt from n(E) of `RICHSimGasMedium`, PDE, R² and the constant factors to 10⁻¹² (what the simulation will do
   photon by photon), and integrating to the photons per metre; `tests/SimTests.wlt`: input checks.
3. *Scaffolding (done 2026-12-17).* `docs/SIMULATION_DESIGN.md`: the two layers and the rules for a later C++
   translation, units, frames and their signs, experiments, random numbers, data model, interfaces.
   `RICHSimCore.wl` (constants, particle table, frames, SplitMix64 event seeds, uniform numbers, table schemas and
   constructors, JSON), `RICHSimExperiments.wl` (LHCb, ARC stub, ALADDIN and the template), `RICHSimEvent.wl` (run
   configuration, event loop: empty events), and the empty packages `RICHSimTrack.wl`, `RICHSimEmission.wl`,
   `RICHSimOptics.wl`, `RICHSimSensor.wl`, `RICHSimAnalysis.wl`, all in the loader case `"sim"`. Tests
   (`tests/SimTests.wlt`): load order against the `BeginPackage` dependencies, constants, particles, the SplitMix64
   reference outputs, uniform numbers, frames and signs, tables, the registry against `detectors.wl`, the JSON round
   trip of the configuration, empty events that depend only on the configuration and their index.
4. *Checks for the Optica option.* The `optics` case and one optics-def file load and trace in `wolframscript`
   (`RICHApplyRunPanelOptions` reads the notebook: the run options must be settable without the panel); how photon
   IDs survive the trace (ray order or a source ID; `optics.nb` now marks emission points by tiny wavelength offsets);
   Optica speed on 10⁴ photons, `TurboTrace` and `PropagateSystem`.
5. *Photon budget* (from `tests/reference/yield.wl`, 200–700 nm, MaPMT):

   | | emitted per metre | detected per track |
   |---|---|---|
   | RICH1, C4F10 | 433 | 38 (1 m) |
   | RICH2, CF4 | 147 | 26 (2 m) |

   A RICH1 event with 30 tracks emits about 1.3 × 10⁴ photons, with 100 tracks about 4.3 × 10⁴; a run of 1000 events
   1.3–4.3 × 10⁷, about ten times fewer in the fast mode. The Optica benchmark is compared with these numbers.

Done when: items 1 and 2 merged with all tests passing; one empty event runs in `wolframscript` (done 2026-12-17);
benchmark written down.

**Phase 1: physics without optics (M)**
- Media from Phase 0; field and helix; radiator segment from the helix–surface intersections; emission along the arc;
  β dependence and thresholds.
- Tests: photons per metre and spectrum moments against `tests/reference/yield.wl` (statistical tolerance); σ_chr
  against `chrUncertainty` (computed by `calcRICHYield` on the *detected* spectrum: compare with the fast mode, or
  with photons weighted by PDE × R²); B → 0 gives the straight track; helix against the closed forms (sagitta L²/8R,
  direction change L/R with R[m] = p_T[GeV/c] / (0.2998 B[T]), p_T perpendicular to B); no photons below threshold.

**Phase 2: toy optics and detector on the reference geometry, end to end (M)**
- Reference geometry (one spherical mirror, one flat mirror, quartz window, flat detector plane) as a description.
- Toy option; quartz window (analytic plate); PDE; constant factors; ideal pixel grid; particle gun with 10–100
  tracks; event writer; hit maps and rings per track.
- Tests: ring radius f·tan θc; detected photons against `calcRICHYield` with the geometric factors handled the same
  way; seeded event regression. Time per event recorded.

**Phase 3: exact option and analytic cross-checks (M–L)**
- Exact sequential tracer. Geometries in order: reference, RICH1 Upgrade I (LHCb22Upg1), then the Upgrade II Split
  optics (ellipsoids) and RICH2. LHCb numbers taken from the optics-def files by an extraction script (load the file
  in a scratch kernel, read its parameters), with a test that the two stay in step.
- Package the geometricalOptics results used for the checks.
- Tests: exact against the analytic formulas for meridional rays on the reference geometry; emission-point spread
  (hits of photons with the same direction emitted along the track, over the magnification in mm/mrad) against
  `calcFocusingError` and `CalculatorFormulas.wl`; map of toy-minus-exact hit differences over the acceptance.

**Phase 4: Optica option as `optics.nb`, many curved tracks (M–L)**
- `RICHSimOptica.wl` on RICH1 Upgrade I first (its optics-def file exists; the reference geometry stays for toy,
  exact and analytic), then the Split optics and RICH2.
- Quartz window as Optica lens surfaces with a fused-silica medium in every optics file (closes the quartz-plate gap).
- Tests (skipped without Optica): Optica against exact on the same photons, hit residuals far below the pixel size;
  helix segments against the chord trace through Optica; ARC barrel through `ARCBarrelOptica.wl`.

Phases 3 and 4 can run in parallel once Phase 2 has fixed the interfaces.

**Phase 5: detector realism (M; waits for the pixel scheme)**
- Pixel layouts: MaPMT EC and columns (dimensions already in `calcDetectedPhotons`), MPPC arrays; dead areas; binary
  pixels and several photons per pixel; time per hit.
- PDE fits per sensor; angle dependence hook. Output for reconstruction studies.

**Phase 6: further modules (S–M each)**
- Multiple scattering in the gas: Highland angle per step, direction kicks in the track stepper; the emission cone
  follows the local direction.
- Gas scintillation (notably CF4): isotropic photons, yield per deposited energy, emission spectrum, decay time.
- Then, as needed: back-tracing (now on standby), Rayleigh scattering and gas absorption (`optics.nb` has a Rayleigh
  section), mirror slope errors and misalignments, detector-plane position errors, background tracks, Cherenkov light
  from tracks crossing the window or the sensors, ARC.

## 8. Validation oracles

| Quantity | Oracle |
|---|---|
| photons per metre, spectrum moments | `calcRICHYield` (`tests/reference/yield.wl`) |
| chromatic σ | `calcRICHYield` `chrUncertainty`; `CalculatorFormulas.wl` |
| emission-point σ | `calcFocusingError` (geometricalOptics); `CalculatorFormulas.wl` |
| pixel σ and fill factor | pitch/√12 over the magnification; `calcPixRelGeomAccept` (`calculator.nb`) |
| ring radius against p | θc(β, n) of `physicsGeneral` and the focal length |
| hit positions | the three options against each other |
| tracks in B | helix closed forms; chord trace through Optica |

## 9. Risks

- **Optica speed is unknown here.** The ARC adapter must use `PropagateSystem`, because its exact intersection functions
  are ordinary Wolfram Language functions that `TurboTrace` cannot use (`ARCBarrelOptica.wl:3`); `getTrackGeometry`
  avoids `TurboPlot` because of its scout rays (`optics.wl:1545`). Measured in Phase 0 against the budget. If Optica
  is too slow, it is used for samples of moderate size and the exact option carries the statistics.
- **The Optica option inherits the `optics.nb` state** (globals in `Global``, run options from the panel). Kept
  inside `RICHSimOptica.wl`; Phase 0 checks that it runs without the front end.
- **Optica API quirks**, such as `Rotate` applying the transposed matrix (`ARCBarrelOptica.wl:100`): kept inside the
  adapter, with self-checks like `ARCOpticaClipSelfCheck`.
- **Geometry drift** between the optics-def files and the descriptions of the toy and exact options: extraction
  script and test.
- **Phase 0 touches old packages** (`inputDataForRICH.wl`, `RICH.wl`): wrappers and shim keep the old interfaces; the
  existing tests guard the numbers; the native copies are kept in step.
- **Name clashes** with the packages whose symbols are all public (`rich``, `inputDataForRICH``): the simulation's
  helpers stay private.
- **Scope creep** into reconstruction: truth links only; back-tracing on standby.

## 10. Decisions (2026-12-16)

| Question | Decision |
|---|---|
| State in globals, `calcRICHYield` | fixed first, in Phase 0: the index of each radiator fixed once from (gas, p, T), `inputDataForRICH.wl` unchanged (2026-12-16); `calcRICHYield` unchanged: `RICHSimYield` runs it once per configuration and keeps its results and efficiency tables as data (2026-12-16) |
| Back-tracing | on standby; the plan for the quartic solution is in `docs/archive/BACKTRACING.md` (2026-12-19), the method in `docs/optics/optics.pdf`, section 8 |
| Tracks | many curved tracks per event, instead of one straight track |
| Optica | one option follows `optics.nb` exactly, extended to many curved tracks |
| Frames | RICH1 and RICH2: one convention, related by a 90° rotation about the beam; ARC: its own frame |
| Halves | one half simulated, using the symmetry |
| Track end | intersection of the curved track with the radiator surfaces, not a traced ray |
| Field | direction per detector (LHCb vertical up, ARC along the beam), constant magnitude |
| First geometry | reference geometry, then RICH1 Upgrade I, then the Upgrade II Split optics |
| Targets | ten to a few tens of tracks per event, up to 100 in selected runs; at most 1000 events per run |
| C++ (2026-12-17) | a later translation to C++ made easy: the core written as in C++ (design §2) |
| Experiments (2026-12-17) | LHCb (RICH1, RICH2, several variants), ARC (stub), ALADDIN (empty), template for new ones |
| Defaults taken (change if needed) | analogue loss mode; time and polarisation carried; tracks of the other half not generated; event seeds by SplitMix64; Wolfram's uniform generator until a translation is planned (design §6) |

Still open:
- field magnitudes to use for RICH1 and RICH2 (a constant equivalent of the fringe field in the RICH1 radiator?);
- pixel scheme (Phase 5);
- a portable uniform generator (so that a C++ translation reproduces the events one by one): when a translation is
  planned (design §6);
- radiators and sensors of the Upgrade II variants; ARC; ALADDIN.

## 11. First steps

Phase 0, items 1 to 5. The calculator and `optics.nb` keep working unchanged throughout.
