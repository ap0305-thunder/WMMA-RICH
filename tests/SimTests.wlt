(* ::Package:: *)

(* SimTests.wlt -- tests of the simulation packages (docs/SIMULATION_PLAN.md). Created 2026-12-16.
   Fast (a few seconds after the project load). Run with the other tests:
     wolframscript -file tests/RunTests.wls   (or -quick)

   RICHSimMedia: the refractive index of a gas radiator, fixed once from (gas, p, T) with the formulas of
   inputDataForRICH.wl, must equal those formulas at the same p and T, must not change when the global p and T
   change, must scale as p/T, and its group index must equal 1/vg of inputDataForRICH.wl at the p and T the vg
   functions were defined with (the cavern reference).
   RICHSimYield (2026-12-16): the package loads, its sensors are those of calcDetectedPhotons, and bad input is
   refused before the 30 s calcRICHYield call. Its run is tested in tests/SimYieldTests.wlt (full suite only).
   Core, experiments, event loop (2026-12-17, docs/SIMULATION_DESIGN.md): the packages load quietly and in the order
   of their BeginPackage dependencies; constants, particles, SplitMix64 seeds (reference vectors), uniform numbers,
   frames and signs, tables; the experiment registry (template keys, placements, the keys and optics files of
   src/detectors.wl, radiators and sensors); the run configuration (JSON round trip) and the empty events.
*)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

VerificationTest[
  RICHRegression`LoadProjectForTests[],
  True,
  TestID -> "setup-load-RICH-case"
]

(* the package loads after the RICH case without messages *)
VerificationTest[
  Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "RICHSimMedia.wl"}]];
  MemberQ[$Packages, "RICHSimMedia`"],
  True,
  TestID -> "sim-media-loads"
]

(* the loader case "sim" lists the packages after the RICH chain (2026-12-17: all the simulation packages) *)
simTestPackages = {"RICHSimCore.wl", "RICHSimMedia.wl", "RICHSimYield.wl", "RICHSimExperiments.wl",
  "RICHSimTrack.wl", "RICHSimEmission.wl", "RICHSimOptics.wl", "RICHSimSensor.wl", "RICHSimEvent.wl",
  "RICHSimAnalysis.wl"};
VerificationTest[
  With[{files = Global`$RICHProjectComponents["sim"]},
    {Select[files, StringStartsQ[#, "RICHSim"] &], SubsetQ[files, Global`$RICHProjectComponents["RICH"]],
     Position[files, "RICH.wl"][[1, 1]] < Position[files, "RICHSimCore.wl"][[1, 1]]}],
  {simTestPackages, True, True},
  TestID -> "sim-loader-case"
]

VerificationTest[
  RICHSimMedia`RICHSimGases,
  {"C4F10", "C1F04", "C2F06", "He", "Ne", "C1O02"},
  TestID -> "sim-media-gases"
]

(* the inputDataForRICH.wl formula of each gas, evaluated at p and T (CO2: the two terms nRefrC1O02 uses) *)
simTestHc = N[inputDataForRICH`theConstantWavLenFromToEnergy];
simTestFormula = <|"C4F10" -> inputDataForRICH`nRefrC4F10, "C1F04" -> inputDataForRICH`nRefrC1F04,
  "C2F06" -> inputDataForRICH`nRefrC2F06, "He" -> inputDataForRICH`nRefrHe, "Ne" -> inputDataForRICH`nRefrNe,
  "C1O02" -> inputDataForRICH`nRefrC1O02All|>;
simTestOld[gas_, p_, t_, lambdaNm_] := Block[
  {inputDataForRICH`theRealGasPresMbar = p, inputDataForRICH`theRealGasTempKelv = t,
   inputDataForRICH`Private`w = {1, 1, 0, 0, 0}},
  N[simTestFormula[gas][lambdaNm]]];
simTestEnergies = {1.8, 2.5, 3., 4., 5., 6.};  (* eV: 689 to 207 nm *)
simTestPT = {{980., 293.}, {1013.25, 298.15}, {500., 250.}};

(* equal to the formulas at the same p and T: relative difference of n - 1 below 1e-10 *)
VerificationTest[
  Select[
    Flatten[Table[
      With[{m = RICHSimMedia`RICHSimGasMedium[gas, pt[[1]], pt[[2]]]},
        Table[{gas, pt, e,
          Abs[(m["RefractiveIndex"][e] - simTestOld[gas, pt[[1]], pt[[2]], simTestHc/e])/
            (simTestOld[gas, pt[[1]], pt[[2]], simTestHc/e] - 1)]}, {e, simTestEnergies}]],
      {gas, RICHSimMedia`RICHSimGases}, {pt, simTestPT}], 2],
    #[[4]] > 1.*^-10 &],
  {},
  TestID -> "sim-media-index-equals-formula"
]

(* fixed once: changing the global p and T afterwards (as calcRICHYield does) does not change it,
   while the formula itself follows them *)
VerificationTest[
  Module[{m = RICHSimMedia`RICHSimGasMedium["C4F10-980-293"], before, after, formula},
    before = m["RefractiveIndex"][{2., 3., 4.}];
    {after, formula} = Block[{inputDataForRICH`theRealGasPresMbar = 500., inputDataForRICH`theRealGasTempKelv = 250.},
      {m["RefractiveIndex"][{2., 3., 4.}], N[inputDataForRICH`nRefrC4F10[simTestHc/3.]]}];
    {after === before, Abs[formula - before[[2]]] > 1.*^-5}],
  {True, True},
  TestID -> "sim-media-index-fixed"
]

(* n - 1 proportional to p/T (ideal gas); 1e-10: for He, n - 1 = 3e-5, the rounding of n alone gives 4e-12 *)
VerificationTest[
  Select[
    Table[
      With[{a = RICHSimMedia`RICHSimGasMedium[gas, 980., 293.], b = RICHSimMedia`RICHSimGasMedium[gas, 1013.25, 298.15]},
        {gas, Abs[(a["RefractiveIndex"][3.] - 1)/(b["RefractiveIndex"][3.] - 1) / ((980./1013.25)/(293./298.15)) - 1]}],
      {gas, RICHSimMedia`RICHSimGases}],
    #[[2]] > 1.*^-10 &],
  {},
  TestID -> "sim-media-pT-scaling"
]

(* group index = 1/vg of inputDataForRICH.wl, at the cavern p and T those functions were defined with *)
VerificationTest[
  Module[{vg = <|"C4F10" -> inputDataForRICH`vgC4F10, "C1F04" -> inputDataForRICH`vgC1F04,
      "C2F06" -> inputDataForRICH`vgC2F06, "He" -> inputDataForRICH`vgHe, "Ne" -> inputDataForRICH`vgNe,
      "C1O02" -> inputDataForRICH`vgC1O02|>},
    Select[
      Flatten[Table[
        With[{m = RICHSimMedia`RICHSimGasMedium[gas]},
          Table[{gas, e, Abs[(m["GroupIndex"][e] - 1/N[vg[gas][simTestHc/e]])/(m["GroupIndex"][e] - 1)]},
            {e, simTestEnergies}]],
        {gas, RICHSimMedia`RICHSimGases}], 1],
      #[[3]] > 1.*^-9 &]],
  {},
  TestID -> "sim-media-group-index"
]

(* CO2 at the cavern p and T equals nRefrC1O02 (defined at load, with the cavern p and T) *)
VerificationTest[
  With[{m = RICHSimMedia`RICHSimGasMedium["C1O02"]},
    Max[Abs[(m["RefractiveIndexOfWavelength"][#] - N[inputDataForRICH`nRefrC1O02[#]])/
      (N[inputDataForRICH`nRefrC1O02[#]] - 1)] & /@ {250., 400., 600.}] < 1.*^-10],
  True,
  TestID -> "sim-media-co2-cavern"
]

(* names: "gas" takes the cavern p and T; "gas-p-T" equals the explicit form; energy and wavelength agree *)
VerificationTest[
  Module[{a = RICHSimMedia`RICHSimGasMedium["C4F10"], b = RICHSimMedia`RICHSimGasMedium["C4F10-980-293"],
      c = RICHSimMedia`RICHSimGasMedium["C4F10", 980, 293]},
    {{a["PressureMbar"], a["TemperatureK"]} == N[{inputDataForRICH`referenceCavernPres, inputDataForRICH`referenceCavernTemp}],
     b["RefractiveIndex"][{2., 3., 4.}] === c["RefractiveIndex"][{2., 3., 4.}],
     Abs[b["RefractiveIndex"][3.] - b["RefractiveIndexOfWavelength"][simTestHc/3.]] < 1.*^-15,
     Abs[simTestHc/1239.8419843320026 - 1] < 1.*^-12}],
  {True, True, True, True},
  TestID -> "sim-media-names"
]

VerificationTest[
  RICHSimMedia`RICHSimGasMedium["Xe", 1000, 293],
  $Failed,
  {RICHSimMedia`RICHSimGasMedium::gas},
  TestID -> "sim-media-unknown-gas"
]

VerificationTest[
  {RICHSimMedia`RICHSimGasMedium["C4F10-abc-293"], RICHSimMedia`RICHSimGasMedium["C4F10", -1, 293]},
  {$Failed, $Failed},
  {RICHSimMedia`RICHSimGasMedium::name, RICHSimMedia`RICHSimGasMedium::pt},
  TestID -> "sim-media-bad-input"
]

(* ===== RICHSimYield (2026-12-16) ===== *)

VerificationTest[
  Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "RICHSimYield.wl"}]];
  MemberQ[$Packages, "RICHSimYield`"],
  True,
  TestID -> "sim-yield-loads"
]

(* each accepted sensor has its branch in calcDetectedPhotons: with another name it would keep the previous PDE *)
VerificationTest[
  With[{src = Import[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "RICH.wl"}], "Text"]},
    Select[RICHSimYield`RICHSimYieldSensors, ! StringContainsQ[src, "sensor==\"" <> # <> "\""] &]],
  {},
  TestID -> "sim-yield-sensors-in-calcDetectedPhotons"
]

(* refused before calcRICHYield runs (these take no time) *)
VerificationTest[
  {RICHSimYield`RICHSimYield["C4F10-980-293", 3, "MAPMT22"],
   RICHSimYield`RICHSimYield["C4F10-980-293", 1, "NOSENSOR"],
   RICHSimYield`RICHSimYield["AERGL", 1, "MAPMT22"],
   RICHSimYield`RICHSimYield["C4F10", 1, "MAPMT22", "WavelengthRangeNm" -> {700, 200}],
   RICHSimYield`RICHSimYield["C4F10", 1, "MAPMT22", "Samples" -> 0]},
  {$Failed, $Failed, $Failed, $Failed, $Failed},
  {RICHSimYield`RICHSimYield::rich, RICHSimYield`RICHSimYield::sensor, RICHSimMedia`RICHSimGasMedium::gas,
   RICHSimYield`RICHSimYield::opt, RICHSimYield`RICHSimYield::opt},
  TestID -> "sim-yield-bad-input"
]

(* ===== Core, experiments, event loop (2026-12-17, docs/SIMULATION_DESIGN.md) ===== *)
(* 2026-12-17: written in plain style, with comments (the owner's recommendation, design section 10) *)

simTestSrc = FileNameJoin[{RICHRegression`$ProjectRoot, "src"}];

(* the new packages load in the order of the loader case, without messages and without printing *)
VerificationTest[
  Module[{printed = {}, missing = {}, file, context, i},
    (* while the packages load, Print is replaced by a function that records what it is given:
       nothing must be recorded. RICHSimMedia.wl and RICHSimYield.wl are loaded by the tests above. *)
    Block[{Print = (AppendTo[printed, {##}] &)},
      Do[
        file = simTestPackages[[i]];
        If[! MemberQ[{"RICHSimMedia.wl", "RICHSimYield.wl"}, file], Get[FileNameJoin[{simTestSrc, file}]]],
        {i, 1, Length[simTestPackages]}]];
    (* every package is loaded: its context ("RICHSimCore`" for "RICHSimCore.wl") is in $Packages *)
    Do[
      context = StringDrop[simTestPackages[[i]], -3] <> "`";
      If[! MemberQ[$Packages, context], AppendTo[missing, context]],
      {i, 1, Length[simTestPackages]}];
    {printed, missing}],
  {{}, {}},
  TestID -> "sim-packages-load"
]

(* each package comes after the packages its BeginPackage needs (CLAUDE.md: keep both lists in step) *)
VerificationTest[
  Module[{files, contextFile, contexts, text, needsText, needs, problems = {}, file, dep, depFile, i, j, k},
    files = Global`$RICHProjectComponents["sim"];
    (* contextFile: package context -> file, for every file of the loader case ("rich`" -> "RICH.wl", ...) *)
    contextFile = <||>;
    Do[
      contexts = Global`RICHComponentContexts[FileNameJoin[{simTestSrc, files[[i]]}]];
      Do[contextFile[contexts[[j]]] = files[[i]], {j, 1, Length[contexts]}],
      {i, 1, Length[files]}];
    Do[
      file = simTestPackages[[i]];
      text = ReadString[FileNameJoin[{simTestSrc, file}]];
      (* the list in BeginPackage["...`", {"a`", "b`"}]; first the text between the braces, then each context.
         Two steps: a "$1" inside a nested rule would be replaced by the outer match too. *)
      needsText = StringCases[text,
        RegularExpression["BeginPackage\\[\"[A-Za-z0-9]+`\",\\s*\\{([^}]*)\\}"] -> "$1"];
      needs = Flatten[StringCases[needsText, RegularExpression["\"([A-Za-z0-9]+`)\""] -> "$1"]];
      (* each needed package must be loaded by an earlier file of the loader case *)
      Do[
        dep = needs[[k]];
        depFile = Lookup[contextFile, dep, None];
        If[depFile === None, AppendTo[problems, {file, dep, "not in the loader case"}],
          If[Position[files, depFile][[1, 1]] >= Position[files, file][[1, 1]],
            AppendTo[problems, {file, dep, "loaded after it"}]]],
        {k, 1, Length[needs]}],
      {i, 1, Length[simTestPackages]}];
    problems],
  {},
  TestID -> "sim-dependencies-in-load-order"
]

VerificationTest[
  {(* the same h c as inputDataForRICH.wl *)
   Abs[RICHSimCore`$RICHSimHcEVnm/N[inputDataForRICH`theConstantWavLenFromToEnergy] - 1] < 1.*^-12,
   (* 0.299792458e-3 = speed of light in mm/ns times 1e-6 *)
   RICHSimCore`$RICHSimBendingConstant == RICHSimCore`$RICHSimSpeedOfLight*1.*^-6,
   (* R = 3335.64 mm for pT = 1 GeV/c in 1 T *)
   Abs[1./(RICHSimCore`$RICHSimBendingConstant*1.) - 3335.64095] < 1.*^-5,
   RICHSimCore`$RICHSimUnits["Length"], RICHSimCore`$RICHSimSchemaVersion},
  {True, True, True, "mm", 1},
  TestID -> "sim-core-constants"
]

(* masses of physicsGeneral; each antiparticle has the opposite PDG code and the opposite charge *)
VerificationTest[
  Module[{particles, codes, massKeys, maxMassDifference, antiparticlesOk, p, anti, i},
    particles = RICHSimCore`$RICHSimParticles;
    codes = Table[particles[[i]]["PDG"], {i, 1, Length[particles]}];
    massKeys = {"Ele", "Ele", "Muo", "Muo", "Pio", "Pio", "Kao", "Kao", "Pro", "Pro"};
    maxMassDifference = Max[Table[Abs[particles[[i]]["MassGeV"] - N[physicsGeneral`toMass[massKeys[[i]]]]],
      {i, 1, Length[particles]}]];
    antiparticlesOk = True;
    Do[
      p = particles[[i]];
      anti = RICHSimCore`RICHSimParticle[-p["PDG"]];
      If[anti["Charge"] != -p["Charge"], antiparticlesOk = False],
      {i, 1, Length[particles]}];
    {codes, maxMassDifference, antiparticlesOk, RICHSimCore`RICHSimParticle[321]["Name"],
     RICHSimCore`RICHSimParticle[999]}],
  {{11, -11, 13, -13, 211, -211, 321, -321, 2212, -2212}, 0., True, "K+", Missing["UnknownPDG", 999]},
  TestID -> "sim-core-particles"
]

(* SplitMix64: the reference outputs for state 0 (published test vectors of the reference C code); for the
   default run seed, the values of an independent Python implementation (2026-12-17) *)
VerificationTest[
  {Table[RICHSimCore`RICHSimEventSeed[0, i], {i, 1, 3}],
   Table[RICHSimCore`RICHSimEventSeed[20261217, i], {i, 1, 2}],
   RICHSimCore`RICHSimEventSeed[2^64 - 1, 1] < 2^64},
  {{16^^e220a8397b1dcdaf, 16^^6e789e6aa1b965f4, 16^^06c45d188009454f},
   {9792689543486276748, 10063359937681769661}, True},
  TestID -> "sim-core-seeds"
]

VerificationTest[
  {RICHSimCore`RICHSimEventSeed[-1, 1], RICHSimCore`RICHSimEventSeed[1, 0]},
  {$Failed, $Failed},
  {RICHSimCore`RICHSimEventSeed::arg, RICHSimCore`RICHSimEventSeed::arg},
  TestID -> "sim-core-seeds-bad-input"
]

(* uniform numbers: reproducible with the same seed, packed, in [0, 1); the caller's random state is kept *)
VerificationTest[
  Module[{u1, u2, r1, r2},
    u1 = RICHSimCore`RICHSimWithSeed[5, RICHSimCore`RICHSimUniforms[1000]];
    (* r1: the first random number after SeedRandom[1] *)
    SeedRandom[1];
    r1 = RandomReal[];
    (* r2: the same, with a RICHSimWithSeed call in between: it must not change *)
    SeedRandom[1];
    u2 = RICHSimCore`RICHSimWithSeed[5, RICHSimCore`RICHSimUniforms[1000]];
    r2 = RandomReal[];
    {u1 === u2, Developer`PackedArrayQ[u1, Real], 0 <= Min[u1] && Max[u1] < 1, r1 === r2,
     RICHSimCore`RICHSimUniforms[0]}],
  {True, True, True, True, {}},
  TestID -> "sim-core-uniforms"
]

(* frames (design section 4): proper rotations, axes and signs, field directions, inverse maps *)
VerificationTest[
  Module[{rich1, rich2, arc, rotation90, points, t, back},
    rich1 = RICHSimExperiments`RICHSimDetectorEntry["LHCb", "RICH1"]["Rotation"];
    rich2 = RICHSimExperiments`RICHSimDetectorEntry["LHCb", "RICH2"]["Rotation"];
    arc = RICHSimExperiments`RICHSimDetectorEntry["ARC", "Barrel"]["Rotation"];
    (* rotation by -90 degrees about the beam axis z *)
    rotation90 = RotationMatrix[-Pi/2, {0, 0, 1}];
    (* 5 random points and a translation, to check that the two maps are inverse *)
    points = RandomReal[{-1000, 1000}, {5, 3}];
    t = {10., -20., 30.};
    back = RICHSimCore`RICHSimToDetector[rich1, t, RICHSimCore`RICHSimToExperiment[rich1, t, points]];
    {{RICHSimCore`RICHSimRotationQ[rich1], RICHSimCore`RICHSimRotationQ[rich2], RICHSimCore`RICHSimRotationQ[arc]},
     (* minus a rotation is a reflection, not a rotation *)
     RICHSimCore`RICHSimRotationQ[-rich1],
     (* RICH2 = RICH1 rotated by 90 degrees about the beam *)
     rich2 == rotation90 . rich1,
     (* the axes e1, e2 (columns 1 and 2): e1 = beam (+z) for both; e2 = +y (RICH1), +x (RICH2) *)
     {rich1[[All, 1]], rich1[[All, 2]]}, {rich2[[All, 1]], rich2[[All, 2]]},
     (* the field in the detector frame: +e2 (RICH1), +e3 (RICH2), +e1 (ARC) *)
     RICHSimCore`RICHSimToDetector[rich1, {0, 0, 0}, {0, 1, 0}],
     RICHSimCore`RICHSimToDetector[rich2, {0, 0, 0}, {0, 1, 0}],
     RICHSimCore`RICHSimToDetector[arc, {0, 0, 0}, {0, 0, 1}],
     Max[Abs[back - points]] < 1.*^-9,
     (* one point gives the same as the same point in a list *)
     RICHSimCore`RICHSimToExperiment[rich2, t, points[[2]]] == RICHSimCore`RICHSimToExperiment[rich2, t, points][[2]],
     RICHSimCore`RICHSimToExperiment[rich1, t, {}]}],
  {{True, True, True}, False, True, {{0, 0, 1}, {0, 1, 0}}, {{0, 0, 1}, {1, 0, 0}},
   {0., 1., 0.}, {0., 0., 1.}, {1., 0., 0.}, True, True, {}},
  TestID -> "sim-core-frames"
]

(* tables: empty tables, a built table (packed, in the order of the schema), and a broken one *)
VerificationTest[
  Module[{kinds, emptyOk, hits, table, i},
    kinds = Keys[RICHSimCore`$RICHSimTableSchemas];
    emptyOk = Table[RICHSimCore`RICHSimTableQ[RICHSimCore`RICHSimEmptyTable[kinds[[i]]]], {i, 1, Length[kinds]}];
    (* two hits, the columns given in another order, with integers in the real columns *)
    hits = <|"Status" -> {0, 0}, "HitID" -> {1, 2}, "PhotonID" -> {5, 6}, "TrackID" -> {1, 1}, "PlaneID" -> {1, 1},
      "Position" -> {{1, 2, 3}, {4, 5, 6}}, "LocalUV" -> {{0, 0}, {1, 1.5}}, "TimeNs" -> {1, 2}|>;
    table = RICHSimCore`RICHSimMakeTable["Hits", hits];
    {emptyOk, RICHSimCore`RICHSimTableQ[table], table["Rows"], Keys[table["Columns"]],
     table["Columns"]["Position"],
     (* a wrong row count makes the table invalid *)
     RICHSimCore`RICHSimTableQ[Append[table, "Rows" -> 3]]}],
  {{True, True, True, True}, True, 2, {"HitID", "PhotonID", "TrackID", "PlaneID", "Position", "LocalUV", "TimeNs",
    "Status"}, {{1., 2., 3.}, {4., 5., 6.}}, False},
  TestID -> "sim-core-tables"
]

(* refused: an unknown kind, a missing column, columns of different lengths, a real number in an integer column *)
VerificationTest[
  Module[{ok},
    ok = <|"ModuleID" -> {1}, "PixelID" -> {1}, "Hits" -> {1}, "TimeNs" -> {1.}, "FirstHitID" -> {1}|>;
    {RICHSimCore`RICHSimMakeTable["Pixel", ok],
     RICHSimCore`RICHSimMakeTable["Pixels", KeyDrop[ok, "Hits"]],
     RICHSimCore`RICHSimMakeTable["Pixels", Append[ok, "Hits" -> {1, 2}]],
     RICHSimCore`RICHSimMakeTable["Pixels", Append[ok, "Hits" -> {1.5}]]}],
  {$Failed, $Failed, $Failed, $Failed},
  {RICHSimCore`RICHSimMakeTable::kind, RICHSimCore`RICHSimMakeTable::cols, RICHSimCore`RICHSimMakeTable::len,
   RICHSimCore`RICHSimMakeTable::type},
  TestID -> "sim-core-tables-bad-input"
]

(* the registry: three experiments, every entry with the keys of the template; ALADDIN is the template *)
VerificationTest[
  Module[{registry, template, names, problems, inUse, i},
    registry = RICHSimExperiments`$RICHSimExperiments;
    template = RICHSimExperiments`$RICHSimExperimentTemplate;
    names = Keys[registry];
    problems = Table[RICHSimExperiments`RICHSimCheckExperiment[registry[names[[i]]]], {i, 1, Length[names]}];
    inUse = Table[registry[names[[i]]]["InUse"], {i, 1, Length[names]}];
    {names, problems, RICHSimExperiments`RICHSimCheckExperiment[template], inUse,
     Keys[registry["LHCb"]["Detectors"]],
     Keys[registry["LHCb"]["Detectors"]["RICH1"]["Variants"]],
     Keys[registry["LHCb"]["Detectors"]["RICH2"]["Variants"]],
     (* ALADDIN differs from the template only by its Label and Notes *)
     KeyDrop[registry["ALADDIN"], {"Label", "Notes"}] === KeyDrop[template, {"Label", "Notes"}]}],
  {{"LHCb", "ARC", "ALADDIN"}, {{}, {}, {}}, {}, {True, False, False}, {"RICH1", "RICH2"},
   {"LHCb22Upg1", "LHCb35Upg2FTDR", "LHCb35Upg2Split", "LHCb35Upg2Split-butterfly"},
   {"LHCb22Upg1", "LHCb35Upg2FTDR", "LHCb35Upg2Split"}, True},
  TestID -> "sim-experiments-registry"
]

(* src/detectors.wl belongs to the optics case: its run-panel code names Global`sourceType and other Global` symbols,
   so reading it here creates them. simTestLoadDetectors reads it and removes the Global` symbols it created.
   2026-12-17: no Quiet any more: since the run-panel fix, reading it raises no ::shdw message. *)
simTestLoadDetectors[] := Module[{before, after, created, i},
  before = Names["Global`*"];
  Get[FileNameJoin[{simTestSrc, "detectors.wl"}]];
  after = Names["Global`*"];
  (* the names created by the read, written with their context so that Remove finds exactly them *)
  created = Complement[after, before];
  Do[Remove[Evaluate["Global`" <> Last[StringSplit[created[[i]], "`"]]]], {i, 1, Length[created]}];
  MemberQ[$Packages, "RICHDetectors`"]
];

(* each detector and variant of the registry against src/detectors.wl: the key exists and belongs to the same
   experiment (family), the calcRICHYield index agrees, the optics-def file exists; the radiator and sensor are known
   to RICHSimGasMedium and RICHSimYield. Experiments still equal to the template (ALADDIN) are skipped. *)
VerificationTest[
  Module[{registry, template, experimentNames, detectorNames, variantNames, exp, det, var, key, file, problems = {},
      checked = 0, i, j, k},
    If[! simTestLoadDetectors[], Return[$Failed]];
    registry = RICHSimExperiments`$RICHSimExperiments;
    template = RICHSimExperiments`$RICHSimExperimentTemplate;
    experimentNames = Keys[registry];
    Do[
      exp = registry[experimentNames[[i]]];
      If[exp["Detectors"] =!= template["Detectors"],
        detectorNames = Keys[exp["Detectors"]];
        Do[
          det = exp["Detectors"][detectorNames[[j]]];
          key = det["RegistryKey"];
          checked = checked + 1;
          If[! RICHDetectors`RICHDetectorQ[key], AppendTo[problems, {detectorNames[[j]], "unknown registry key"}]];
          If[RICHDetectors`RICHDetectorFamily[key] =!= experimentNames[[i]],
            AppendTo[problems, {detectorNames[[j]], "registry key of another experiment"}]];
          If[det["CalcRICHYieldIndex"] =!= Null && det["CalcRICHYieldIndex"] =!= RICHDetectors`RICHDetectorIRICH[key],
            AppendTo[problems, {detectorNames[[j]], "calcRICHYield index"}]];
          variantNames = Keys[det["Variants"]];
          Do[
            var = det["Variants"][variantNames[[k]]];
            checked = checked + 1;
            file = RICHDetectors`RICHOpticsFile[key, var["OpticsName"], var["OpticsVersion"]];
            If[! (StringQ[file] && FileExistsQ[FileNameJoin[{simTestSrc, file}]]),
              AppendTo[problems, {variantNames[[k]], "no optics-def file"}]];
            If[var["Radiator"] =!= Null && ! AssociationQ[RICHSimMedia`RICHSimGasMedium[var["Radiator"]]],
              AppendTo[problems, {variantNames[[k]], "unknown radiator"}]];
            If[var["Sensor"] =!= Null && ! MemberQ[RICHSimYield`RICHSimYieldSensors, var["Sensor"]],
              AppendTo[problems, {variantNames[[k]], "unknown sensor"}]],
            {k, 1, Length[variantNames]}],
          {j, 1, Length[detectorNames]}]],
      {i, 1, Length[experimentNames]}];
    (* 4 detectors and 8 variants in LHCb and ARC *)
    {checked, problems}],
  {12, {}},
  TestID -> "sim-experiments-in-step-with-detectors"
]

(* the check finds a missing key, an improper rotation and an entry in use without its placement; a new experiment
   made from the template passes once it is filled *)
VerificationTest[
  Module[{template, filledDetector, filled},
    template = RICHSimExperiments`$RICHSimExperimentTemplate;
    (* a new experiment "Test" with one detector "RICH", made from the template *)
    filledDetector = Join[template["Detectors"]["Detector1"],
      <|"Rotation" -> IdentityMatrix[3], "TranslationMm" -> {0, 0, 0}|>];
    filled = Join[template, <|"Label" -> "Test", "InUse" -> True, "FieldDirection" -> {0, 1, 0},
      "Detectors" -> <|"RICH" -> filledDetector|>|>];
    {Length[RICHSimExperiments`RICHSimCheckExperiment[KeyDrop[template, "Notes"]]],
     Length[RICHSimExperiments`RICHSimCheckExperiment[
       ReplacePart[filled, {"Detectors", "RICH", "Rotation"} -> -IdentityMatrix[3]]]],
     Length[RICHSimExperiments`RICHSimCheckExperiment[
       ReplacePart[filled, {"Detectors", "RICH", "TranslationMm"} -> Null]]],
     RICHSimExperiments`RICHSimCheckExperiment[filled]}],
  {1, 1, 1, {}},
  TestID -> "sim-experiments-check"
]

(* the run configuration: what the core needs, copied from the registry; written as JSON and read back unchanged *)
VerificationTest[
  Module[{c},
    c = RICHSimEvent`RICHSimRunConfiguration["LHCb", "RICH1", "LHCb22Upg1", "Events" -> 2];
    {Keys[c], c["Radiator"], c["Sensor"], c["FieldDirection"], c["RunSeed"],
     RICHSimCore`RICHSimFromJSON[RICHSimCore`RICHSimToJSON[c]] === c}],
  {{"SchemaVersion", "Experiment", "Detector", "Variant", "Events", "RunSeed", "Generator", "Optics", "LossMode",
    "Radiator", "Sensor", "Rotation", "TranslationMm", "FieldDirection", "FieldMagnitudeT"},
   "C4F10-980-293", "MAPMT22", {0., 1., 0.}, 20261217, True},
  TestID -> "sim-run-configuration"
]

VerificationTest[
  {RICHSimEvent`RICHSimRunConfiguration["ARC", "Barrel", "ARCv0"],
   RICHSimEvent`RICHSimRunConfiguration["Belle", "RICH1", "x"],
   RICHSimEvent`RICHSimRunConfiguration["LHCb", "RICH3", "LHCb22Upg1"],
   RICHSimEvent`RICHSimRunConfiguration["LHCb", "RICH1", "LHCb99"],
   RICHSimEvent`RICHSimRunConfiguration["LHCb", "RICH1", "LHCb22Upg1", "Events" -> 0],
   RICHSimEvent`RICHSimRunConfiguration["LHCb", "RICH1", "LHCb22Upg1", "RunSeed" -> -1]},
  {$Failed, $Failed, $Failed, $Failed, $Failed, $Failed},
  (* General::stop: Wolfram adds it after the third ::unknown in one evaluation *)
  {RICHSimEvent`RICHSimRunConfiguration::notinuse, RICHSimEvent`RICHSimRunConfiguration::unknown,
   RICHSimEvent`RICHSimRunConfiguration::unknown, RICHSimEvent`RICHSimRunConfiguration::unknown, General::stop,
   RICHSimEvent`RICHSimRunConfiguration::opt, RICHSimEvent`RICHSimRunConfiguration::opt},
  TestID -> "sim-run-configuration-bad-input"
]

(* Phase 0 "done when": empty events run; each event depends only on the configuration and its index *)
VerificationTest[
  Module[{c, run, events, ids, seeds, expectedSeeds, nTables = 0, allTablesOk = True, rowCounts = {}, table,
      kinds = {"Tracks", "Photons", "Hits", "Pixels"}, again, i, k},
    c = RICHSimEvent`RICHSimRunConfiguration["LHCb", "RICH2", "LHCb22Upg1", "Events" -> 3];
    run = RICHSimEvent`RICHSimRun[c];
    events = run["Events"];
    ids = Table[events[[i]]["EventID"], {i, 1, Length[events]}];
    seeds = Table[events[[i]]["Seed"], {i, 1, Length[events]}];
    expectedSeeds = Table[RICHSimCore`RICHSimEventSeed[c["RunSeed"], i], {i, 1, 3}];
    (* every table of every event: valid, with no rows *)
    Do[
      table = events[[i]][kinds[[k]]];
      nTables = nTables + 1;
      If[! RICHSimCore`RICHSimTableQ[table], allTablesOk = False];
      AppendTo[rowCounts, table["Rows"]],
      {i, 1, Length[events]}, {k, 1, Length[kinds]}];
    (* event 2 alone, from the configuration read back from JSON: the same as in the run *)
    again = RICHSimEvent`RICHSimRunEvent[RICHSimCore`RICHSimFromJSON[RICHSimCore`RICHSimToJSON[c]], 2];
    {Keys[run], ids, seeds === expectedSeeds, nTables, allTablesOk, Union[rowCounts], again === events[[2]],
     VectorQ[run["EventSeconds"], NonNegative]}],
  {{"Configuration", "Events", "EventSeconds"}, {1, 2, 3}, True, 12, True, {0}, True, True},
  TestID -> "sim-empty-events"
]

VerificationTest[
  Module[{c},
    c = RICHSimEvent`RICHSimRunConfiguration["LHCb", "RICH1", "LHCb22Upg1"];
    (* event 2 of a run of 1 event; a configuration with a key missing *)
    {RICHSimEvent`RICHSimRunEvent[c, 2], RICHSimEvent`RICHSimRunEvent[KeyDrop[c, "Optics"], 1]}],
  {$Failed, $Failed},
  {RICHSimEvent`RICHSimRunEvent::index, RICHSimEvent`RICHSimRunEvent::config},
  TestID -> "sim-empty-events-bad-input"
]
