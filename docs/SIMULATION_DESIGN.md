# RICH simulation: design

2026-12-17. Phase 0 item 3 of `docs/SIMULATION_PLAN.md`. The plan says what is built and in which order; this note
fixes how: layers, units, frames, experiments, random numbers, data model, interfaces and code style. Each section
is marked **fixed** (changed only by a recorded decision) or **provisional** (refined by the phase that first uses it;
the change is written here, with its date).

## 1. Requirements that shape the design

- The goals of the plan (§1 there): many curved tracks per event, three optics options, one detector half.
- **C++ later (2026-12-17).** A later translation to C++ must be easy. The part that would be translated (the
  *core*) is written in Wolfram Language as it would be written in C++: plain typed data, functions of their
  arguments, integer codes, its own samplers (§2).
- **Experiments at the top level (2026-12-17).** LHCb (RICH1 and RICH2, several optics variants), ARC (a stub),
  ALADDIN (empty for now), and an empty template for new experiments (§5).
- **Simple code, explained (2026-12-17, the owner's recommendation).** Plain Wolfram Language close to the style of
  the legacy code, or at least detailed comments; C++ terms explained in plain words, because the owner reads C++
  only barely (§10, §11).

## 2. Two layers; rules for a later C++ translation (fixed)

**Preparation layer** (Wolfram only; not translated). It reads the legacy code and Optica:
`RICHSimMedia.wl` (refractive indices from `inputDataForRICH.wl`), `RICHSimYield.wl` (`calcRICHYield`),
`RICHSimExperiments.wl` (the registry), the Optica option, analysis and plots. It produces the *run input* as
plain data: the run configuration (JSON-compatible, §7), tables (n(E), PDE(E), R(E), sampling tables) and the
geometry descriptions (surfaces as type codes and parameter vectors).

**Core** (to be translatable): `RICHSimCore.wl`, `RICHSimTrack.wl`, `RICHSimEmission.wl`, `RICHSimOptics.wl`
(Toy and Exact), `RICHSimSensor.wl`, the event loop of `RICHSimEvent.wl`. It reads only the run input; it never
calls the legacy packages, Optica or the front end. Rules for the core:

1. **Data.** Machine reals (Real64) and 64-bit integers, in packed arrays; strings only in the configuration.
   Associations only as containers with a fixed list of keys (the configuration, a table, an event record): each
   one is a C++ struct.
2. **Kernels.** Each function depends on its arguments only: no global read or written, no printing, no files.
   Written in the part of the language that `FunctionCompile` accepts, so that a typed signature
   (`"Real64"`, `"PackedArray"::["Real64", 2]`, `"Integer64"`) exists for it and reads as its C++ signature.
   Not used in kernels: symbolic algebra; patterns that dispatch on data; `Interpolation` (tables are interpolated
   linearly by our own code, on a stated grid, clamped at the ends); `NIntegrate`, `FindRoot` (closed forms, or
   iterations with a stated tolerance and maximum count); `RandomVariate` (samplers built from uniform numbers, §6).
3. **Enumerations as integers.** Particle species by PDG code; status codes and surface types as integer
   tables in `RICHSimCore.wl`, listed in this note. A code is never renumbered once a reference file uses it.
4. **Random numbers** as in §6: portable seeds, samplers from uniform numbers only.
5. **Files** that C++ reads without Wolfram: the configuration as JSON; tables as HDF5, one dataset per column
   (writer in Phase 2). WXF only as a Wolfram cache.
6. **Optica stays in Wolfram.** The Optica option is not translated; in C++ the exact tracer (or Geant4) takes
   its place. The geometry descriptions of the exact tracer are the portable description of each optics.
7. **Agreement to expect from a translation.** Continuous quantities to rounding (about 1e-12 relative: the
   elementary functions differ in the last bit). With the same uniform generator (§6), the same events, except
   for rare decisions within rounding of a threshold; otherwise the same distributions.

| Wolfram file | Layer | C++ counterpart |
|---|---|---|
| `RICHSimCore.wl` | core | `core.h`: units, constants, codes, rotations, table structs, seeds, uniform generator |
| `RICHSimExperiments.wl` | preparation | the JSON run configuration |
| `RICHSimMedia.wl` | preparation | n(E), n_g(E) tables in the run input |
| `RICHSimYield.wl` | preparation | PDE(E), R(E), spectra and constant factors in the run input |
| `RICHSimTrack.wl` | core | `track.h` |
| `RICHSimEmission.wl` | core | `emission.h` |
| `RICHSimOptics.wl` | core (Toy, Exact) | `optics.h` |
| `RICHSimSensor.wl` | core | `sensor.h` (quartz window, sensor plane, PDE, pixels) |
| `RICHSimEvent.wl` | core (event loop); preparation (run configuration) | `event.h`, `main` |
| `RICHSimAnalysis.wl` | Wolfram only | ROOT or Python |
| `RICHSimOptica.wl` (Phase 4) | Wolfram only | none: the exact tracer |
| `RICHSimAnalytic.wl` (Phase 3) | Wolfram only | none: checks |

`RICHSimSensor.wl` is the plan's `RICHSimDetector.wl`, renamed: "detector" now means RICH1, RICH2, ... (§5).

## 3. Units (fixed)

| Quantity | Unit |
|---|---|
| length | mm |
| time | ns |
| momentum, mass | GeV/c, GeV/c² |
| photon energy | eV (the spectral variable inside the code) |
| magnetic field | T |
| angle | rad |

- Speed of light: 299.792458 mm/ns.
- Bending radius of a unit charge: R [mm] = p_T [GeV/c] / (2.99792458e-4 · B [T]), with p_T perpendicular to B.
- Photon wavelength (vacuum, nm) only at input and output; hc = 1239.84198 eV nm (`theConstantWavLenFromToEnergy`
  of `inputDataForRICH.wl`). Optica gets the wavelength in µm.

## 4. Frames (fixed)

**Experiment frame**: the global frame of the experiment, right-handed {x, y, z}, z along the beam.
- LHCb: x horizontal, y vertical up, z along the beam (VELO to muon system), origin at the nominal interaction point.
- ARC: the frame of `ARCBarrel.wl`, origin at the interaction point, z along the beam (`ARCBarrel.wl` lists the
  coordinates in the order {Z, X, Y}).

**Detector frame**: the frame of the optics files and of Optica; right-handed, beam first:
- e1 along the beam (first Optica coordinate, `z...` in the optics-def files);
- e2 transverse: the plane of the optics drawing, where the mirrors fold the light (second Optica coordinate,
  `x...` and `...Trnsvrs...` in the optics-def files);
- e3 the third dimension (`...ThrdDim...`).

For LHCb the origin is the interaction point: `zBoxMin` = 985 mm (RICH1) and 9578 mm (RICH2) are distances from it.

A detector is placed by a rotation R, whose columns are e1, e2, e3 in experiment coordinates, and a translation t
(mm): r_exp = R · r_det + t; directions and fields are rotated only.

| Detector | e1 | e2 | e3 | R | Modelled half | Field (experiment frame) | Field (detector frame) |
|---|---|---|---|---|---|---|---|
| LHCb RICH1 | +z | +y (up) | −x | {{0,0,−1},{0,1,0},{1,0,0}} | y > 0 (upper) | +y | +e2 |
| LHCb RICH2 | +z | +x | +y | {{0,1,0},{0,0,1},{1,0,0}} | x > 0 | +y | +e3 |
| ARC barrel | +z | +x | +y | {{0,1,0},{0,0,1},{1,0,0}} | (none) | +z | +e1 |

- R_RICH2 = R_z(−90°) · R_RICH1: RICH2 is the RICH1 layout rotated by 90° about the beam (the plan's convention).
- t = 0 for all three: the origins coincide with the interaction point.
- The sign of e3 for RICH1 follows from right-handedness. The optics are symmetric in e3, so the sign matters only
  for the field direction and for comparisons with LHCb data.
- The field magnitude is signed: a negative value reverses the polarity. The magnitudes are still open (plan §10).
- One half (plan §5.3): reflecting RICH1 through y = 0 leaves a vertical field unchanged; reflecting RICH2 through
  x = 0 reverses the bending, which maps a track onto the opposite charge.

**Photon frame around the track** (from `localTrackUnitVectors`, `src/optics.wl:658`): for a track direction u,
e_perp = normalize(u × e3), e_third = normalize(e_perp × u); a photon at Cherenkov angles (θ, φ) has direction
cos θ u + sin θ (cos φ e_perp + sin φ e_third). Undefined for u along e3, which never happens in a forward RICH; the
emission module adds a fallback for that case.

**Sensor-plane frame** (provisional, fixed in Phase 2): origin at the plane centre, w along the plane normal toward
the incoming light, u in the e1–e2 plane, v = w × u. Hits carry {u, v}.

## 5. Experiments, detectors, variants (fixed structure, provisional content)

`$RICHSimExperiments` (`src/RICHSimExperiments.wl`): experiment → detectors → variants. Every entry has the keys of
`$RICHSimExperimentTemplate`; a value not known yet is `Null` (JSON `null`).

| Level | Keys |
|---|---|
| experiment | `Label`, `InUse`, `Frame` (`Axes` and `Origin`, text), `FieldDirection` (unit vector, experiment frame), `FieldMagnitudeT`, `Detectors`, `Notes` |
| detector | `Label`, `RegistryKey` (its key in `$RICHDetectors` of `src/detectors.wl`), `CalcRICHYieldIndex` (`whichRICH` of `calcRICHYield`), `Rotation`, `TranslationMm`, `ModelledHalf` (text), `Variants`, `Notes` |
| variant | `Label`, `OpticsName` and `OpticsVersion` (the optics and version of `src/detectors.wl`, which give the optics-def file of the Optica option), `Radiator` (a `calcRICHYield` radiator name), `Sensor` (a `calcRICHYield` sensor name), `Geometry` (the description for the Toy and Exact options, Phases 2 and 3), `Notes` |

Content on 2026-12-17:
- **LHCb**, in use. RICH1 variants `LHCb22Upg1`, `LHCb35Upg2FTDR` (its optics file is still a stub),
  `LHCb35Upg2Split`, `LHCb35Upg2Split-butterfly`; RICH2 variants `LHCb22Upg1`, `LHCb35Upg2FTDR`, `LHCb35Upg2Split`.
  Upgrade I has the radiators and sensor of the built detector (`C4F10-980-293`, `C1F04-980-293`, `MAPMT22`, as in
  `tests/reference/yield.wl`); for Upgrade II they are `Null` until chosen.
- **ARC**, a stub: frame and field direction; detectors `Barrel` (variant `ARCv0`, geometry in `ARCBarrel.wl`) and
  `Endcaps` (no geometry yet). Radiator and sensor `Null`.
- **ALADDIN**: the template, not in use. The legacy code knows it as `calcRICHYield` RICH 9, with a nominal radiator
  length of 7500 mm (`src/RICH.wl`).

**Adding an experiment**: copy `$RICHSimExperimentTemplate` into `$RICHSimExperiments` under the new name, rename
its `Detector1` and `Variant1`, fill the values, and set `InUse` when it can run. `tests/SimTests.wlt` checks that
every entry has the keys of the template, that the rotations are proper, and that the registry keys and optics of
the variants exist in `src/detectors.wl`.

The registry is preparation-layer data. A run copies what it needs into its configuration (§7), so the core, and
a C++ program, read the configuration only.

## 6. Random numbers (fixed)

- One run seed s, an integer 0 ≤ s < 2^64. Event i (i = 1, 2, ...) gets seed_i = mix64(s + i·γ mod 2^64),
  γ = 0x9E3779B97F4A7C15: the i-th output of SplitMix64 started at s, as in its reference C code. A C++ program
  gets the same seeds, and any event can be regenerated alone from (s, i).
- Inside an event every random number is a uniform real in [0, 1) from `RICHSimUniforms[n]`, drawn in a fixed order,
  documented here by each module when it is written. Samplers use uniforms only: Bernoulli (u < p), uniform
  ranges, inverse-CDF tables (linear), Poisson (algorithm fixed in Phase 1).
- The generator behind `RICHSimUniforms` is, for now, Wolfram's default, seeded with seed_i inside `BlockRandom`.
  A portable generator (xoshiro256**, seeded with SplitMix64 as in its reference code) can replace it in that
  one function, so that a translation reproduces the events one by one. To decide when a translation is planned;
  until then a translation reproduces the distributions, not the events.

## 7. Data model (provisional: schema version 1)

**Table**: `<|"Kind" -> kind, "SchemaVersion" -> 1, "Rows" -> n, "Columns" -> <|name -> packed array|>|>`, with
the columns of `$RICHSimTableSchemas` (`RICHSimCore.wl`), in that order. A column is an Integer64 vector, a Real64
vector, or a Real64 n × d matrix (d = 2, 3). `Rows` is explicit because Wolfram loses the shape of an empty array.
Positions and directions are in the detector frame. IDs start at 1 in each event; a row keeps its ID when rows are
removed; links are IDs, never row positions.

| Table | Columns (type, unit) |
|---|---|
| Tracks | `TrackID` I; `PDG` I; `Charge` I; `MassGeV` R; `MomentumGeV` R (\|p\|); `Origin` R3 mm (where the track is defined); `Direction` R3 (unit, at `Origin`); `TimeNs` R (at `Origin`); `RadiatorEntryMm`, `RadiatorExitMm` R (arc lengths from `Origin`); `Status` I |
| Photons | `PhotonID` I; `TrackID` I; `EnergyEV` R; `Position` R3 mm (emission point); `Direction` R3; `Polarisation` R3; `TimeNs` R; `ArcLengthMm` R (on the track); `ThetaC`, `PhiC` R (truth); `Status` I |
| Hits | `HitID` I; `PhotonID` I; `TrackID` I; `PlaneID` I; `Position` R3 mm; `LocalUV` R2 mm (sensor-plane frame); `TimeNs` R; `Status` I |
| Pixels | `ModuleID` I; `PixelID` I; `Hits` I (number of hits); `TimeNs` R (first hit); `FirstHitID` I (Phase 5 fixes this table) |

**Status codes**: 0 = alive. A photon lost on its way gets the code of the place where it was lost, assigned by the
module that writes it: 10–19 track, 20–29 emission, 30–39 optics, 40–49 window and sensor, 50–59 pixels. The codes
are listed here and in `$RICHSimStatusCodes` as they are assigned.

**Event record**: `<|"EventID" -> i, "Seed" -> seed_i, "Tracks", "Photons", "Hits", "Pixels"|>` (tables). It
depends only on the configuration and i, so it can be compared exactly.

**Run configuration**: JSON-compatible (strings, numbers, lists, nested Associations, `Null`):
`SchemaVersion`, `Experiment`, `Detector`, `Variant`, `Events`, `RunSeed`, `Generator` (`<|"Type" -> "None"|>`
until Phase 2), `Optics` (`"None"` until Phase 2), `LossMode` (`"Analogue"`), `Radiator`, `Sensor`, `Rotation`,
`TranslationMm`, `FieldDirection` (detector frame), `FieldMagnitudeT`. It holds everything the core needs, copied
from the registry: a run does not read the registry again. The media and yield tables join the run input in Phase 1.

**Run record**: `<|"Configuration" -> configuration, "Events" -> {event records}, "EventSeconds" -> {...}|>`
(timing kept apart from the event records).

## 8. Interfaces (provisional)

Planned signatures of the core (n rows in, the tables of §7 out). Each is fixed by the phase that writes it.

| Module | Function | In | Out |
|---|---|---|---|
| Track (Phase 1) | `RICHSimHelixPoint` | origin, direction, momentum, charge, field (vector, T), arc lengths | positions, directions |
| Track (Phase 1) | `RICHSimRadiatorSegments` | Tracks, field, radiator surfaces | `RadiatorEntryMm`, `RadiatorExitMm`, status |
| Emission (Phase 1) | `RICHSimEmit` | Tracks, medium tables, spectrum tables | Photons |
| Optics (Phases 2, 3) | `RICHSimTracePhotons` | system description, Photons, option (`"Toy"`, `"Exact"`) | Hits, photon status |
| Optica (Phase 4) | the same signature as `RICHSimTracePhotons` | | |
| Sensor (Phases 2, 5) | `RICHSimWindow`, `RICHSimDetect`, `RICHSimPixelize` | Hits, window and sensor tables, pixel layout | Hits (status), Pixels |
| Event (Phase 0) | `RICHSimRunConfiguration`, `RICHSimRunEvent`, `RICHSimRun` | registry names, options | configuration, event and run records |

## 9. Open

- Portable uniform generator or Wolfram's (§6): when a translation is planned.
- Field magnitudes for RICH1 and RICH2 (plan §10).
- Pixel scheme (plan, Phase 5); HDF5 layout (Phase 2).
- Radiators and sensors of the Upgrade II variants; ARC radiator and sensor; ALADDIN.
- `RICHSimYield` takes RICH 1 and 2; ALADDIN (`whichRICH` 9) to be added when ALADDIN is simulated.

## 10. Code style (fixed; the owner's recommendations, 2026-12-17)

The owner has written Wolfram Language for 40 years, in plain and simple code, and reads C++ only barely. The code
of the simulation is written so that the owner can read, check and change every line of it.

1. **Simple, plain Wolfram Language, close to the legacy code.** `Module` with named local variables; `Do` and
   `Table` loops; `If` and `Which`; explicit indices (`x[[i]]`); one step per line, with intermediate results in
   named variables. Dense idioms are avoided where a loop reads more easily: nested pure functions (`#`, `&`),
   `@@@`, long chains of `/@`, `Fold`, `MapThread`, `Through`, operator forms, nested `KeyValueMap`.
2. **Plain is also close to C++.** A loop with explicit indices translates line by line into C++, and
   `FunctionCompile` turns it into fast machine code. The simple style and the rules of §2 therefore point the
   same way. Where they conflict, the Wolfram code stays readable, and a comment explains the C++ side.
3. **Speed second, with the plain version kept.** A function is first written plainly and tested. Only where it is
   measured to be too slow, a faster form is added next to it (vectorised, i.e. on whole arrays at once, or
   compiled with `FunctionCompile`), with a comment that shows the plain loop it replaces; a test compares the two.
4. **Detailed comments.**
   - Each function starts with a comment: what it does; its inputs, with meaning, unit and shape (a number, a list
     of n numbers, an n x 3 array); its output; an example call.
   - Each step that is not obvious has a comment.
   - A physics formula is written in the comment in the usual notation, with its source (a paper or book, or the
     legacy function and file it comes from).
   - Every trick (a vectorised form, a numerical precaution, a bit operation) is explained in words.
5. **Names.** Descriptive ASCII names, with the unit where it helps: `photonEnergyEV`, `trackDirection`,
   `radiusMm`, `fieldT`. Single letters only for loop indices (`i`, `j`, `k`).
6. **Messages.** Usage messages in plain English, with units. Error messages say what was expected and what was
   received, as `RICHSimYield::opt` does.
7. **C++ in plain words.** Where this note or a comment needs a C++ term, it is explained (§11), so that a reader
   who knows only Wolfram Language can follow every decision.

## 11. C++ terms used in this note

| Term | Meaning, in Wolfram terms |
|---|---|
| C++ | a compiled language: a program is translated once into machine code, then runs fast; used by Geant4 and the LHC experiments' software |
| translation | rewriting the Wolfram code in C++ by hand (or with a tool), function by function |
| header file (`core.h`) | the file that lists the functions and data types of one C++ module: the counterpart of a package's usage messages |
| struct | a record with a fixed list of named fields, each of one type: an Association whose keys never change |
| `double` | a machine real (Real64) |
| `int64_t`, `uint64_t` | a 64-bit integer; `uint64_t` has no sign and runs from 0 to 2^64 - 1 (the range of the seeds) |
| `std::vector<double>` | a list of machine reals: a packed array of reals |
| typed signature | the declared types of the arguments and result of a function, as in `FunctionCompile[Function[{Typed[x, "Real64"]}, x^2]]` |
| enumeration | a set of named integer codes, as `$RICHSimStatusCodes` |
| library (JSON, HDF5) | code that reads and writes a file format, used from C++ as `Import` and `Export` are used from Wolfram |
| `libm` | the C library of elementary functions (`sin`, `exp`, ...): its last bit can differ from Wolfram's, hence §2 rule 7 |
| Geant4 | the C++ toolkit for the passage of particles through matter, used by the LHC experiments |
| generator, seed | as `RandomReal` and `SeedRandom`: a generator turns a seed into a reproducible sequence of numbers |
| bit operations | operations on the binary digits of an integer (`BitXor`, `BitShiftRight`, `BitAnd`); SplitMix64 is defined with them |
