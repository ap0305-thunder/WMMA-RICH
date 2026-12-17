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

(* the loader case "sim" lists the packages after the RICH chain *)
VerificationTest[
  With[{files = Global`$RICHProjectComponents["sim"]},
    {Take[files, -2], SubsetQ[files, Global`$RICHProjectComponents["RICH"]]}],
  {{"RICHSimMedia.wl", "RICHSimYield.wl"}, True},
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
