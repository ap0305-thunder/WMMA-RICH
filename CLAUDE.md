# WolframMMAProjectRICH — notes for Claude Code

Wolfram Language code for RICH detector design: LHCb RICH1/RICH2 (Upgrade I, Upgrade II split and FTDR
optics), ALADDIN and ARC. It covers Cherenkov photon yield, optics and ray tracing (Optica) and the
PID-performance calculator. Owner: Alessandro Petrolini (LHCb RICH, INFN/University of Genova).

## Working with the owner
- Reply in English unless asked in Italian.
- For a bug fix: first a short explanation of the problem, then the possible solutions.
- Dates in file names and code comments: `yyyy-mm-dd`; with a time, `yyyy-mm-dd--HHMM`.
- Mark code changes with a dated comment, as the code base does: `(* 2026-12-15: what and why *)`.
- Prefer plain ASCII names in new code; escapes such as `\[Lambda]` are hard to read in `.wl` files
  (existing ones stay).

## Code style (owner, 2027-01-02: always, in all the code of the project)
1. **Simple Wolfram code, easy to read for the owner**, even if it is longer and slower. `Module` with named variables, `Do` and `Table`
   loops, `If` and `Which`, explicit indices (`x[[i]]`), one step per line, intermediate results with a name. Avoid nested pure functions
   (`#`, `&`), `@@@`, long chains of `/@`, `Fold`, `MapThread`. Each function starts with a comment: what it does, inputs (meaning, unit,
   shape), output, an example.
2. **It may have to be converted to C/C++ later.** In the numerical parts: functions of their arguments only (no globals, no printing, no
   files), machine numbers and integers in regular lists, one type for each variable, no symbolic algebra, no patterns that choose by the
   data. Keep them apart from plots, tables, files and symbolic calculations. Details and C++ terms in plain words:
   `docs/SIMULATION_DESIGN.md`, sections 2, 10 and 11.
3. **Compiled parts: "let's see".** Where a slow part can be compiled (`Compile`, `FunctionCompile`), tell the owner, with the measured time,
   and decide together; never compile unasked. A compiled function has the option `"Compiled"` (owner, 2027-01-02): `True`, the default, runs
   the compiled version; `False` the previous code, which stays; a test compares the two (first case: `src/quarticBackTrace.wl`). This holds
   for our Wolfram code and for the work done with OpticaEM (which of its compiled ways to use, e.g. `TurboTrace`; our functions around
   it); the source of Optica is never changed or copied. Candidates: `docs/TODO.md`, item 56.
4. **Typesetting** (owner, 2027-01-02).
   - A new line after every `;`.
   - `If`, `Do`, `Table`, `While`, `Module` and similar: one part per line, the body indented by 2 spaces, the closing `]` in line with the start.
   - Missing `;`: two statements without it are read as a product (`a = x` and `b = 2` on two lines: `a = x b = 2`). Check all new code with
     `CodeInspect` (package ``CodeInspector` ``): it reports `ImplicitTimesAcrossLines`.
   - Excess `;`: remove it. Two cases matter: after the last expression of a function (the function then gives `Null`), and after a plot or a
     table to be shown. `CodeInspect` does not report them: check by eye. Never `;;` (it means `Span`).
   - `Return`: check each one (tested on 2027-01-02). It leaves the function from `If` and `While`; from `Do` and `Scan` it leaves only the
     loop, and the function goes on; in `Table` and `Map` it does not work (`Return[3]` stays in the list). Better without it: the result in
     a variable, written as the last line. If needed inside a loop: `Return[value, Module]`.
5. **`Off[...]`: always check and discuss it with the owner** (owner, 2027-01-02: "general important rule"). Never add one, nor leave one
   silently in code we work on: say which message it hides, why it appears, and if it can be cured at the source. The same for `Quiet` around
   more than one step. The list of those in the project: `docs/TODO.md`, item 57.

These rules are for new and changed code; old code is not rewritten only for them, unless the owner asks.

## Layout
- `src/` runtime Wolfram sources, `notebooks/` working notebooks, `myStyle.nb` (root) the only stylesheet.
- `tests/` smoke and physics regression tests; `tests/reference/` their reference values.
- `validation/` legacy-vs-restructured harness and `native-sources/` (Wolfram Save As copies of the sources).
- `tools/` calculator-map (Python static analysis → `docs/CALCULATOR_MAP.md`), calculator-formulas
  (`CalculatorFormulas.wl`, independent closed forms), `make-release.wls`, `SyncTestEnvironment.wls`.
- `docs/` TODO, calculator map and formulas, simulation plan (`SIMULATION_PLAN.md`) and design
  (`SIMULATION_DESIGN.md`). `legacy-original/` archival: never edit.
- `output/`, `backups/`, `_to_delete/`, `_save/` folders, `*-save.nb` copies: git-ignored.
- Saved copies go in a `_save/` folder next to the file, as `<name>--yyyy-mm-dd--HHMM-save.<ext>`
  (`.bak` appended for sources, e.g. `src/_save/`; notebooks keep `.nb` in `notebooks/_save/`).

## How the code loads
- Each managed notebook starts with the same bootstrap cell: it reads `"RICHProjectCase"` from the
  notebook's TaggingRules and calls `RICHNotebookBootstrap[case]` from `src/LoadProject.wl`.
- `LoadRICHCase[case]` loads the ordered file list of that case from `$RICHProjectComponents`.
  The package chain is myNotebookInit → base → statDataAnal / physicsGeneral → inputDataForRICH → rich
  (`RICH.wl`), then per case: calculatorPanel + calculator; optics + detectors + runControlPanel;
  geometricalOptics; arc (ARCBarrel); results (`readResults.wl`: reads the files saved by the three main notebooks); sim (the `RICHSim*.wl` packages: the simulation of `docs/SIMULATION_PLAN.md`).
  The dependencies are also declared in each `BeginPackage`: keep both lists in step.
- In a plain kernel (`wolframscript`):
  ```wolfram
  Global`$RICHProjectSkipAutoLoad = True;
  Get["<project>/src/LoadProject.wl"]; LoadRICHCase["RICH"]
  ```
  This raises one `FrontEndObject::notavail` message (expected).
- Final results, printed or saved: round them with `roundFinal` (`src/base.wl`; 2027-01-02): 5 significant digits, or a step (0.1 mm, 0.01 mrad).
  Never inside a calculation; refractive indices and constants are exceptions.
- Tables (sensor efficiencies, ...): read them with `interpolateInRange[func, x]` (`src/base.wl`; 2027-01-02): outside the range of the table, the value
  at its nearest end, never an extrapolation.
- Output paths: `RICHOutputPath[...]`, `RICHBackupPath[...]`; per-user choice with `configureRICHPaths[]`.
- Running SETUP again in a kernel that has the project loaded clears each package's contexts before
  reading it again (myNotebookInit only when its file changed).

## Where code lives (and what to watch)
- `` rich` ``, `` inputDataForRICH` ``, `` calculator` ``, `` geometricalOptics` ``: the Private section is empty,
  every symbol is public. A notebook cell that assigns a short name a package also uses writes into
  that package.
- `optics.wl` and `optics-def-*.wl` run in `` Global` `` (shadowing with OpticaEM). The detector, optics,
  type and definition-file registry is `src/detectors.wl`.
- Run options (2026-12-23), two names each: `whichOptics`, `opticsType` (was `opticsVersion`); `whichSource` (`gun`, `chr`, ...; was
  `sourceType`), `sourceType` (its kind: `focus`, `chromatic`, ...). The choices are in `src/detectors.wl`.
  Run control panel: a click writes the choice in the notebook (`TaggingRules`), Apply options or Run gives the choices to the kernel, and the line
  "applied" shows what the kernel has (2026-12-30); saving the notebook keeps them for the next session.
- Axes in the optics code (table at the top of `src/optics.wl`): Optica X beam, Y transverse (tilt plane), Z third dimension; LHCb z, y, -x in RICH1 and
  z, x, y in RICH2. Track angles `thetaTrnsvrs`, `thetaThrdDim`, always in this order (2026-12-30; were `thetaY`, `thetaX`). In the names of the positions
  (`xPriMir`, `yPriMir`) x is the transverse and y the third dimension, not those of LHCb.
  On a photodetector plane: `{u, v}` = `SurfaceCoordinates` of Optica (mm, from its centre), u in the tilt plane, v third dimension; swapped, `{v, u}`,
  in the hits and track points of `doEvalOpticsPerformance` (`allPhotonHitsOnTheFS2D`, `trackFootPrintUV`).
- Ray trace of `optics.nb` (2026-12-28): `DrawSystem` (`propagateSystemYes`, result `propagatedSystem`) or `TurboPlot` (`turboTraceYes`, result
  `turboTracedSystem`), one of the two; `analyzedSystem` is the one that ran, read by all the later cells. `ScoutTrace->False`: a scout trace drops surfaces. Plot with `showTracedSystem` (`src/optics.wl`), not `ShowSystem`.
  Save results with `Put` of the values, never `Save`: it also writes Optica's internal functions, and reading them back breaks Optica.
- Quartic back-tracing (`docs/optics/optics.pdf`, section 8): `quarticBackTrace.wl` (package, functions of their arguments, no
  Optica) and `quarticBackTraceOptics.wl` (`` Global` ``: reads the rays and geometry of an `optics.nb` run), both in
  the optics case; `optics.nb` calls `backTraceOpticsRun` in SINGLE HIGH MOMENTUM TRACK PERFORMANCE > QUARTIC BACKTRACING.
  Option `"Compiled"` of all its functions (2027-01-02): `True` (default), the functions `qbtc...`, each a `Compile`; `False`, the previous code.
  In a `Compile` that calls another one, write the `CompilationOptions` in place: given by a variable they are ignored, and the speed is lost.
- Paraxial matrix (`docs/optics/optics.pdf`, sections 5 and 9): `paraxialMatrixOptics.wl` (`` Global` ``), loaded after them; `optics.nb` calls
  `paraxialOpticsRun` in the next section, PARAXIAL MATRIX. The functions `paraxialRays...` of the same file (section MATRICES FROM THE RAYS)
  take the matrices from the photons already traced (AnalyzeSystem or TurboTrace) and fit them over the tracks: gun type `manyTracks`.
  `hitsExactParaxialFromOPTICA` (same file and section): the hits of a track, exact (Optica, the optics of the run) and paraxial; `hitsExactParaxialGeometricalOptics` is the one of `geometricalOptics.wl`.
  `thetaPhiFromHitParaxial` (same file, at the end) is the inverse: thetaC and phiC (axes of the quartic) from a hit and an assumed emission point, second order (first with 1 as the last argument); `thetaPhiParaxialQuartic` compares both with the quartic.
  The source adds k nm to the wavelength of the k-th emission point, as a label: never select photons by wavelength.
- `thetaPhiFromHit[hit, fracOfTrackPath, {thetaTrnsvrs, thetaThrdDim}]` (`src/thetaPhiFromHit.wl`, loaded last; its own section at the end of SINGLE HIGH MOMENTUM TRACK PERFORMANCE): the easy
  way from a hit to {thetaC, phiC}, with the optics and the fit (`raysFit`) of the run; options `"Method"` (matrices or exact quartic), `"Matrices"` (`"Fit"` or `"Track"`), `"Mirror"`.
- `notebooks/results.nb` (2027-01-02) reads the saved results of `optics.nb`, `calculator.nb` and `geometricalOptics.nb`, with the functions of `src/readResults.wl`:
  tables of the newest runs, and the focusing errors of optics next to those typed in the calculator. It calculates and writes nothing. If one of the
  three notebooks changes the name or the format of a saved file, `readResults.wl` must follow.
- Path lengths of an `optics.nb` run: `pathLengthsOptics.wl` (`` Global` ``), loaded last; two sections at the end of OPTICS ANALYSIS: `radiatorPathRun` (useful path of
  each track: from the flat mirror, or from the gas entrance if the track does not cross it) and `timingPathRun` (particle path from the origin + photon path to the
  focal surface; geometric mm, no refractive index). The emission-point (focusing) errors of `doEvalOpticsPerformance`, the back-tracing ("uniform") and
  `paraxialOpticsRun` are for the useful path (`radiatorPathParts`).
- The calculator's main code (`doCalcAllExperiment`, `doSetExperiment`, `doCalcExperiment`,
  `doCalcSignificance`, `experimentTable`, ...) is in the CALCULATOR BODY of `notebooks/calculator.nb`,
  in `` Global` ``, not in `src/`. Ignore its last section, "work - unfinished - to ignore".
- `calcRICHYield[rad, λ1, λ2, iRICH, sensor, length, nSamples, debug, nQuantiles]` returns the result vector named by
  `detectorResultsNames`, but it also sets globals (`wavLenMean`, ...) and fills `allDetectorResults`.
  It samples randomly (`SeedRandom` for reproducible runs) and takes about 10 s with
  `Block[{Print = Null &, Export = (#1 &)}, ...]` (2027-01-02; 40 to 55 s before). `RICHSimYield` (`src/RICHSimYield.wl`) runs it that way, seeded,
  and returns its results by name and its efficiency tables as data.
- Simulation (`RICHSim*.wl`, design in `docs/SIMULATION_DESIGN.md`): the core packages (`RICHSimCore`, `RICHSimTrack`,
  `RICHSimEmission`, `RICHSimOptics`, `RICHSimSensor`, the event loop of `RICHSimEvent`) follow the rules of its §2,
  so that a later C++ translation is easy: typed packed arrays, functions of their arguments, integer codes, no
  `Interpolation`, `FindRoot` or `RandomVariate`, random numbers only from `RICHSimUniforms`. Experiments, detectors
  and variants are in `RICHSimExperiments.wl`; a new experiment starts from `$RICHSimExperimentTemplate`.
  All simulation code: plain Wolfram Language close to the legacy style, with detailed comments; C++ terms
  explained in plain words (design §10, §11: the owner's recommendations).

## Editing rules
- Edit `.wl` sources, not notebooks, unless asked. `.nb` files are edited by the owner in the front end.
  When a notebook is delivered, it takes the working name and the previous one is moved to
  `notebooks/_save/<name>--yyyy-mm-dd--HHMM-save.nb`.
- When the owner's `optics.nb` is merged into the project, take the choices of the run control panel too, not only the cells:
  they are in the notebook option `TaggingRules` -> `"RICHRunOptions"`.
- To change a notebook from a script: `Get` its expression, replace the boxes, `Put` it, and check that
  only the intended cells differ (as `validation/InstallUniversalBootstrap.wls` does). Do not save it
  through a headless front end: `NotebookSave` stores the `Visible -> False` used to open it.
- Keep `src/` and `validation/native-sources/` in step: make the same edit in
  `validation/native-sources/<name>-native.wl` (the formats differ, so match text, not line numbers).
  For calculator, optics and geometricalOptics,
  `.\validation\BuildTopLevelSourceFromNative.ps1 -Case <case> -Check` checks the derived source.
- `.wl` files are CRLF (`.gitattributes`): preserve line endings.
- The owner's test environment `..\WolframMMAProjectRICH-test-environment` (a copy where the owner runs the
  notebooks as a cross-check) must stay aligned with this folder, the master: after every change to `src/`,
  `notebooks/` or `myStyle.nb`, run `wolframscript -file tools\SyncTestEnvironment.wls` (`-check` only reports).
  It copies project -> test environment. If a file was changed in the test environment since the last sync (or
  exists only there), it lists them and stops (exit code 2), copying nothing: ask the owner which direction.
  `-to-test` then copies the project version over them (theirs kept in its `_save`); to keep their change, copy it
  into the project by hand (the project version kept in its `_save`) and sync again. Never edit the test environment
  directly; read its `output/` to compare runs.
- No load-time `SetOptions[EvaluationNotebook[], ...]` in packages: notebook settings belong to
  `RICHNotebookBootstrap` (`$RICHNotebookDefaultSettings`, `` myNotebookInit`applySettings ``) and to the
  `If[$Notebooks, ...]` block of `physicsGeneral.wl`.

## Tests
Wolfram 15 (`C:\Program Files\Wolfram Research\Wolfram\15.0`), `wolframscript` on PATH.
```powershell
wolframscript -file tests\RunTests.wls          # all, about 3 min; exit code 1 on failure
wolframscript -file tests\RunTests.wls -quick   # without the calcRICHYield tests, about 30 s
```
- `SmokeTests.wlt`: the RICH case loads, with no load-time message other than FrontEndObject::notavail.
- `PhysicsRegression.wlt`:
  - `physicsGeneral` against closed forms;
  - the reference calculator run (`tests/reference/calculator-run.wl`) reproduced by `CalculatorFormulas.wl`
    (pMin excluded: the calculator adds the chromatic term);
  - the newest `allOutputShrt-*.xlsx` in the output folder against that reference run.
- `YieldRegression.wlt`: seeded `calcRICHYield` for RICH1 C4F10 + MAPMT22, RICH2 CF4 + MAPMT22 and
  RICH1 C4F10 + MPPCHPK against `tests/reference/yield.wl` (1e-6 relative; σ_chr 7 %).
- `BaseTests.wlt` (also in `-quick`): `roundFinal`, `interpolateInRange` and the general functions corrected on 2027-01-02 (`base.wl`, `statDataAnal.wl`, air index).
- `SimTests.wlt` (also in `-quick`): the simulation packages; `RICHSimGasMedium` (the radiator index fixed
  from gas, p and T) against the formulas of `inputDataForRICH.wl`; `RICHSimYield` input checks; core, experiment
  registry (against `src/detectors.wl`), run configuration and empty events.
- `SimYieldTests.wlt`: one seeded `RICHSimYield` run (RICH1 C4F10 + MAPMT22, about 35 s) against
  `tests/reference/yield.wl`; its detected spectrum rebuilt from n(E), PDE, R² and the constant factors.
- `BackTraceTests.wlt` (also in `-quick`): the quartic back-tracing package against exact forward traces written in
  the test (flat mirror, quartz plate, pixel map, two mirror hypotheses), and the compiled version against the previous code; no Optica.
- `ParaxialTests.wlt` (also in `-quick`): the paraxial matrix (displaced rays, and `paraxialRays...`) against the exact formulas of a tilted spherical mirror; no Optica.
- `PathLengthTests.wlt` (also in `-quick`): the parts of `pathLengthsOptics.wl` that need no Optica.
- `ThetaPhiFromHitTests.wlt` (also in `-quick`): `thetaPhiFromHit` on an optics made in the test, with known angles; no Optica.
- `ReadResultsTests.wlt` (also in `-quick`): the functions of `readResults.wl` on small files written in the test.
- `GeometricalOpticsTests.wlt` (also in `-quick`): the formulas of `geometricalOptics.wl` (hit after the mirror, paraxial matrix,
  emission-point error, `bestScreen`, flat mirror, quartz window) against traces written in the test and numerical derivatives; no Optica.
- `tests/reference/optics/`: headless `optics.nb` baselines, run apart (`validation/RunOpticsCheck.ps1`, about
  50 min; about 16 min with one launcher per configuration, five at a time; see its README).
- The tests do not run `calculator.nb`. After a change in `src/`, re-run calculator.nb (it writes a new
  xlsx), then run the tests.
- After an intended physics change: `wolframscript -file tests\MakeReference.wls` (`-yield`,
  `-calculator [file.xlsx]`), check the diff of `tests/reference/` and commit it with the change.

## Git
- Remote: GitHub `ap0305-thunder/WMMA-RICH`, branch `main`. The repo is inside OneDrive (owner's choice
  for now): never copy the folder into itself, and keep scratch output out of the project folder.
- Commit only when asked; one commit per logical change.
- Tags: `v-1.20` (v, hyphen, number), annotated (owner, 2026-12-31). The older tags have other forms and stay.

## Open items
- `docs/TODO.md` is the list of open items.
- Architecture follow-ups, from the 2026-12-15 review:
  - make `calcRICHYield` return an Association (keep the globals through a shim);
  - real Private sections and usage messages for `` rich` `` and `` inputDataForRICH` ``;
  - package optics, following the ARCBarrel / ARCBarrelOptica split;
  - move the calculator's core into a package, so that the tests can call it;
  - derive `$RICHProjectComponents` from the `BeginPackage` headers.
