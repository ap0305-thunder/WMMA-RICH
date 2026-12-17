(* ::Package:: *)

(* ===== RICH regression test helpers =====
   Name: RegressionHelpers
   Role: shared code for tests/PhysicsRegression.wlt, tests/YieldRegression.wlt and tests/MakeReference.wls
   Context: RICHRegression`
   Created 2026-12-15.

   - LoadProjectForTests[] loads the "RICH" case of src/LoadProject.wl without the notebook bootstrap
     (it does nothing when rich` is already loaded, e.g. after tests/SmokeTests.wlt);
   - YieldResult[{radiator, iRICH, sensor}] runs rich`calcRICHYield once, seeded, without printing or
     exporting files, and returns the result vector as an Association (cached for the session);
   - YieldCheckedValues[results] takes the checked quantities from results by name (also for RICHSimYield);
   - CalculatorRun[file] reads an allOutputShrt-*.xlsx file of calculator.nb as tag -> <|column -> value|>;
   - Deviations[got, reference, tolerances] lists the quantities outside tolerance (<||> when all agree).
*)

BeginPackage["RICHRegression`"];

$TestsDirectory::usage = "$TestsDirectory is the tests/ folder of the project.";
$ProjectRoot::usage = "$ProjectRoot is the project root folder.";
$YieldSeed::usage = "$YieldSeed is the SeedRandom value used for every calcRICHYield run of the tests.";
$YieldConfigurations::usage = "$YieldConfigurations lists the {radiator, iRICH, sensor} runs of calcRICHYield checked by the tests.";
$YieldKeys::usage = "$YieldKeys lists the calcRICHYield results checked by the tests.";
LoadProjectForTests::usage = "LoadProjectForTests[] loads the RICH case of src/LoadProject.wl (no notebook bootstrap) unless rich` is already loaded, records the configured output folder in $UserOutputDirectory and returns True on success.";
$UserOutputDirectory::usage = "$UserOutputDirectory is the output folder configured for the project (where calculator.nb writes its allOutputShrt files).";
YieldResult::usage = "YieldResult[{radiator, iRICH, sensor}] gives the checked calcRICHYield results for that configuration as an Association (wavelengths 200-700 nm, 1000 samples, seed $YieldSeed; nothing printed or exported).";
YieldCheckedValues::usage = "YieldCheckedValues[results] gives the quantities of $YieldKeys from an Association of calcRICHYield results by name (n - 1 for the refractive indices), as YieldResult does.";
CalculatorRun::usage = "CalculatorRun[file] reads an allOutputShrt-*.xlsx file written by calculator.nb as <|tag -> <|column -> value|>|>.";
NewestCalculatorRunFile::usage = "NewestCalculatorRunFile[] gives the newest non-empty allOutputShrt-*.xlsx file in $UserOutputDirectory, or Missing[].";
Deviations::usage = "Deviations[got, reference, tolerance] gives key -> <|Got, Reference, Tolerance|> for every key of reference whose value in got is outside tolerance; <||> when all agree. tolerance is {\"Relative\", r}, {\"Absolute\", a}, {\"RelativeOrAbsolute\", r, a} or an Association key -> tolerance with an optional \"Default\" key. Non-numeric values (tags, \"N/A\") must be identical.";

CalculatorFormulasRow::usage = "CalculatorFormulasRow[tag] gives the closed forms of tools/calculator-formulas/CalculatorFormulas.wl for an active experiment tag, with the column names of the calculator.nb results.";
CompareCalculatorFormulas::usage = "CompareCalculatorFormulas[reference] compares CalculatorFormulasRow with the calculator.nb results of reference for the tags known to both; gives <|\"ComparedTags\" -> {...}, \"Deviations\" -> <|tag -> deviations|>|>.";
CompareCalculatorRun::usage = "CompareCalculatorRun[file, reference] compares a calculator.nb results file with reference for the tags known to both; gives <|\"File\" -> ..., \"ComparedTags\" -> {...}, \"Deviations\" -> <|tag -> deviations|>|>.";
$CalculatorFormulasColumns::usage = "$CalculatorFormulasColumns lists the calculator.nb columns that CalculatorFormulas.wl reproduces (the minimum momenta pMin are not among them: calculator.nb includes the chromatic term, the closed form uses r = 1).";
$CalculatorRunTolerance::usage = "$CalculatorRunTolerance is the tolerance of CompareCalculatorRun: 5 % (calcRICHYield is not seeded in calculator.nb, so sigma_chr and what depends on it move between runs), and 0.1 for the columns rounded to one decimal.";

Begin["`Private`"];

$TestsDirectory = DirectoryName[$InputFileName];
$ProjectRoot = ParentDirectory[$TestsDirectory];
$YieldSeed = 20261215;

(* RICH1 C4F10 + MaPMT and RICH2 CF4 + MaPMT are the upgrade-1 inputs of calculator.nb
   (same mean PDE as tags R1L/R1H-upg1 and R2L-upg1); RICH1 C4F10 + MPPC covers the SiPM path *)
$YieldConfigurations = {
  {"C4F10-980-293", 1, "MAPMT22"},
  {"C1F04-980-293", 2, "MAPMT22"},
  {"C4F10-980-293", 1, "MPPCHPK"}
};

(* "energyMedian @detection fully weighted (eV)" is checked since 2026-12-15: before, calcRICHYield computed it
   only with its debug flag on (calcDetectedPhotons), so with debug off it was the undefined symbol medianDetEnergy *)
$YieldKeys = {
  "refrIndex[\[Lambda]1] - 1", "refrIndex[\[Lambda]2] - 1",
  "wavLenMean0 @emission in WR (nm)",
  "thetaCherenkovSatAtWavLenMean (mrad)", "deltaThetaCherenkovSatAtWavLenExtremes (mrad)",
  "emissionYieldLamMeter (#/m)", "overall mean PDE", "total real yield in RICH (#)",
  "nZero", "energyMedian @detection fully weighted (eV)", "chrUncertainty (mrad)"
};

LoadProjectForTests[] := Module[{},
  If[! MemberQ[$Packages, "rich`"],
    Global`$RICHProjectSkipAutoLoad = True;
    Quiet @ Block[{Print = Null &}, Get[FileNameJoin[{$ProjectRoot, "src", "LoadProject.wl"}]]];
    Quiet @ Block[{Print = Null &}, Global`LoadRICHCase["RICH"]]
  ];
  $UserOutputDirectory = If[NameQ["Global`RICHPathSetting"],
    Global`RICHPathSetting["OutputDirectory"], FileNameJoin[{$ProjectRoot, "output"}]];
  MemberQ[$Packages, "rich`"]
];

YieldResult[config : {rad_String, iRICH_Integer, sensor_String}] := YieldResult[config] = Module[
  {res, names, a},
  (* Print and Export are switched off: the run takes 25-40 s instead of about 65 s and writes no files *)
  res = Quiet @ Block[{Print = Null &, Export = (#1 &)},
    SeedRandom[$YieldSeed];
    rich`calcRICHYield[rad, 200, 700, iRICH, sensor, 0, 1000, False]
  ];
  names = rich`detectorResultsNames0;
  If[! ListQ[res] || Length[res] < Length[names], Return[<|"Failure" -> res|>]];
  a = AssociationThread[names, Take[res, Length[names]]];
  YieldCheckedValues[a]
];

(* 2026-12-16: apart from YieldResult, so that tests/SimYieldTests.wlt checks RICHSimYield the same way *)
YieldCheckedValues[results_Association] := Module[{a = results},
  (* n - 1 rather than n: a relative tolerance on n itself would hide changes of the gas index *)
  a["refrIndex[\[Lambda]1] - 1"] = a["refrIndex[\[Lambda]1]"] - 1;
  a["refrIndex[\[Lambda]2] - 1"] = a["refrIndex[\[Lambda]2]"] - 1;
  N @ KeyTake[a, $YieldKeys]
];

CalculatorRun[file_String] := Module[{sheet, header},
  sheet = First @ Import[file];
  header = First[sheet];
  Association[#[[1]] -> AssociationThread[Rest[header], Rest[#]] & /@ Rest[sheet]]
];

NewestCalculatorRunFile[] := Module[{files},
  files = Select[
    FileNames["allOutputShrt-*.xlsx", {$UserOutputDirectory}],
    ! StringContainsQ[#, "- Copy"] && FileByteCount[#] > 0 &];
  If[files === {}, Missing["NoCalculatorRun"], Last @ SortBy[files, FileDate]]
];

withinQ[g_?NumericQ, r_?NumericQ, {"Relative", t_}] := Abs[g - r] <= t Abs[r];
withinQ[g_?NumericQ, r_?NumericQ, {"Absolute", t_}] := Abs[g - r] <= t;
withinQ[g_?NumericQ, r_?NumericQ, {"RelativeOrAbsolute", t_, u_}] := Abs[g - r] <= Max[t Abs[r], u];
withinQ[g_, r_, _] := g === r;

toleranceFor[tol_Association, key_] := Lookup[tol, key, Lookup[tol, "Default", {"Relative", 0}]];
toleranceFor[tol_, _] := tol;

Deviations[got_Association, reference_Association, tol_] := Association @ KeyValueMap[
  Function[{key, ref},
    With[{g = Lookup[got, key, Missing["NotComputed"]], t = toleranceFor[tol, key]},
      If[TrueQ[withinQ[g, ref, t]], Nothing, key -> <|"Got" -> g, "Reference" -> ref, "Tolerance" -> t|>]]],
  reference
];

$CalculatorFormulasColumns = {
  "signal", "bckInRingAsymptInGatTimTruCnt", "dniInRingAsymptInGatTimTruCnt",
  "s/[b+n]", "s/Sqrt[b+n]", "Sqrt[-2s+2[s+b+n]Log[[s+b+n]/[b+n]]]",
  "pMaxSepPionKaon5s(GeV/c)", "pMaxSepKaonProt5s(GeV/c)"
};

(* calculator.nb rounds signal and significances to 0.1 and the momenta to 0.1 or 1 GeV/c;
   background and dark counts are not rounded but CalculatorFormulas.wl differs by up to 0.7 % *)
calculatorFormulasTolerance = <|
  "signal" -> {"Absolute", 0.2},
  "bckInRingAsymptInGatTimTruCnt" -> {"Relative", 0.01},
  "dniInRingAsymptInGatTimTruCnt" -> {"Relative", 0.01},
  "s/[b+n]" -> {"Absolute", 0.1},
  "s/Sqrt[b+n]" -> {"Absolute", 0.1},
  "Sqrt[-2s+2[s+b+n]Log[[s+b+n]/[b+n]]]" -> {"Absolute", 0.1},
  "pMaxSepPionKaon5s(GeV/c)" -> {"Absolute", 1.},
  "pMaxSepKaonProt5s(GeV/c)" -> {"Absolute", 1.}
|>;

$CalculatorRunTolerance = Join[
  <|"Default" -> {"Relative", 0.05}|>,
  AssociationMap[{"RelativeOrAbsolute", 0.05, 0.1} &, {
    "signal", "s/[b+n]", "s/Sqrt[b+n]", "Sqrt[-2s+2[s+b+n]Log[[s+b+n]/[b+n]]]",
    "pMaxSepPionKaon5s(GeV/c)", "pMaxSepKaonProt5s(GeV/c)",
    "pMinPion5(GeV/c)", "pMinKaon5(GeV/c)", "pMinProt5(GeV/c)"}]
];

loadCalculatorFormulas[] := If[! MemberQ[$Packages, "CalculatorFormulas`"],
  Get[FileNameJoin[{$ProjectRoot, "tools", "calculator-formulas", "CalculatorFormulas.wl"}]]];

CalculatorFormulasRow[tag_String] := Module[{model, masses, z},
  loadCalculatorFormulas[];
  If[! KeyExistsQ[CalculatorFormulas`$activeExperiments, tag], Return[Missing["UnknownTag", tag]]];
  model = CalculatorFormulas`experimentModel[CalculatorFormulas`$activeExperiments[tag]];
  masses = CalculatorFormulas`$particleMasses;
  z = CalculatorFormulas`allSignificances[model["signalInsideBand"], model["totalBackgroundInBand"]];
  N @ <|
    "signal" -> model["signalInsideBand"],
    "bckInRingAsymptInGatTimTruCnt" -> model["backgroundInBand"],
    "dniInRingAsymptInGatTimTruCnt" -> model["darkCountsInBand"],
    "s/[b+n]" -> z["Z1"], "s/Sqrt[b+n]" -> z["Z2"], "Sqrt[-2s+2[s+b+n]Log[[s+b+n]/[b+n]]]" -> z["Z5"],
    "pMaxSepPionKaon5s(GeV/c)" -> CalculatorFormulas`separationMomentumLimit[masses["Pio"], masses["Kao"],
       model["refractiveIndex"], model["ringResolution"], model["cherenkovAngleAsymptotic"]],
    "pMaxSepKaonProt5s(GeV/c)" -> CalculatorFormulas`separationMomentumLimit[masses["Kao"], masses["Pro"],
       model["refractiveIndex"], model["ringResolution"], model["cherenkovAngleAsymptotic"]]
  |>
];

CompareCalculatorFormulas[reference_Association] := Module[{tags},
  loadCalculatorFormulas[];
  tags = Select[Keys[reference], KeyExistsQ[CalculatorFormulas`$activeExperiments, #] &];
  <|"ComparedTags" -> tags,
    "Deviations" -> DeleteCases[
      AssociationMap[
        Deviations[CalculatorFormulasRow[#], KeyTake[reference[#], $CalculatorFormulasColumns], calculatorFormulasTolerance] &,
        tags],
      <||>]|>
];

CompareCalculatorRun[file_String, reference_Association] := Module[{run, tags},
  run = CalculatorRun[file];
  tags = Intersection[Keys[run], Keys[reference]];
  <|"File" -> FileNameTake[file], "ComparedTags" -> tags,
    "Deviations" -> DeleteCases[
      AssociationMap[Deviations[run[#], reference[#], $CalculatorRunTolerance] &, tags],
      <||>]|>
];

End[];
EndPackage[];
