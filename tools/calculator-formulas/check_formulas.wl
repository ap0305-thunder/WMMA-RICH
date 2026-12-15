(* check_formulas.wl -- 2026-11-27, names revised and all tags added 2026-11-28
   Compares the closed forms of CalculatorFormulas.wl (report
   docs/calculator-formulas/calculator-formulas.pdf) with the values saved by
   the last calculator run (newest allOutputShrt--*.xlsx in output/, or in
   notebooks/ for the runs before 2026-11-30), for the
   five active experiment tags, then prints the closed form (r = 1, exact
   thresholds) of all 43 tags of $allExperiments.

   Get[".../tools/calculator-formulas/check_formulas.wl"] *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "CalculatorFormulas.wl"}]];

Begin["calculatorFormulasCheck`"];

closedFormRow[tag_] := Module[
  {model = CalculatorFormulas`experimentModel[CalculatorFormulas`$activeExperiments[tag]],
   masses = CalculatorFormulas`$particleMasses, significances},
  significances = CalculatorFormulas`allSignificances[model["signalInsideBand"], model["totalBackgroundInBand"]];
  <|"experiment" -> tag,
    "bckInRingAsymptInGatTimTruCnt" -> model["backgroundInBand"],
    "dniInRingAsymptInGatTimTruCnt" -> model["darkCountsInBand"],
    "signal" -> model["signalInsideBand"],
    "s/[b+n]" -> significances["Z1"], "s/Sqrt[b+n]" -> significances["Z2"],
    "Sqrt[-2s+2[s+b+n]Log[[s+b+n]/[b+n]]]" -> significances["Z5"],
    "pMaxSepPionKaon5s(GeV/c)" -> CalculatorFormulas`separationMomentumLimit[masses["Pio"], masses["Kao"],
       model["refractiveIndex"], model["ringResolution"], model["cherenkovAngleAsymptotic"]],
    "pMaxSepKaonProt5s(GeV/c)" -> CalculatorFormulas`separationMomentumLimit[masses["Kao"], masses["Pro"],
       model["refractiveIndex"], model["ringResolution"], model["cherenkovAngleAsymptotic"]],
    "pMinPion5(GeV/c)" -> CalculatorFormulas`thresholdMomentumScan[model, masses["Pio"]],
    "pMinKaon5(GeV/c)" -> CalculatorFormulas`thresholdMomentumScan[model, masses["Kao"]],
    "pMinProt5(GeV/c)" -> CalculatorFormulas`thresholdMomentumScan[model, masses["Pro"]],
    "pMinPion5 exact" -> CalculatorFormulas`thresholdMomentumExact[model, masses["Pio"]],
    "pMinKaon5 exact" -> CalculatorFormulas`thresholdMomentumExact[model, masses["Kao"]],
    "pMinProt5 exact" -> CalculatorFormulas`thresholdMomentumExact[model, masses["Pro"]]|>
];

formatValue[x_?NumericQ] := NumberForm[N[x], {6, 3}];
formatValue[x_] := x;

compareWithSavedRun[] := Module[
  {projectRoot, outputDirectory, savedFiles, newestFile, sheet, header, savedRows, keys,
   tags = Keys[CalculatorFormulas`$activeExperiments]},
  projectRoot = ParentDirectory[DirectoryName[$InputFileName], 2];
  (* 2026-11-28: empty files (a run whose export failed) are skipped *)
  (* 2026-11-30: calculator.nb writes the file to the output folder (RICHOutputPath); notebooks/ holds the older runs *)
  outputDirectory = If[NameQ["Global`RICHPathSetting"] && StringQ[Global`RICHPathSetting["OutputDirectory"]],
    Global`RICHPathSetting["OutputDirectory"], FileNameJoin[{projectRoot, "output"}]];
  savedFiles = Select[FileNames["allOutputShrt--*.xlsx", {outputDirectory, FileNameJoin[{projectRoot, "notebooks"}]}],
    ! StringContainsQ[#, " - Copy"] && FileByteCount[#] > 0 &];
  keys = Keys[closedFormRow[First[tags]]];
  If[savedFiles === {},
    Print["No saved run found: closed form only."];
    Print[TableForm[Map[formatValue, Values[closedFormRow /@ tags], {2}], TableHeadings -> {None, keys}]];
    Return[Null]];
  newestFile = Last@SortBy[savedFiles, FileDate];
  sheet = First@Import[newestFile];
  header = First[sheet];
  savedRows = AssociationThread[header, #] & /@ Rest[sheet];
  Print["Saved run: ", FileNameTake[newestFile]];
  Do[With[{row = closedFormRow[tag], saved = SelectFirst[savedRows, #["experiment"] === tag &, <||>]},
      Print[Style[tag, Bold]];
      Print[TableForm[
        Table[{key, formatValue[row[key]], formatValue[Lookup[saved, key, "-"]]}, {key, Rest@keys}],
        TableHeadings -> {None, {"quantity", "closed form", "saved run"}}]]],
    {tag, tags}]
];

(* all 43 tags: signal, background, dark counts, Z5 at beta = 1 and exact thresholds *)
closedFormAllTags[] := Module[{masses = CalculatorFormulas`$particleMasses, rows},
  rows = KeyValueMap[
    Function[{tag, par}, Module[{model = CalculatorFormulas`experimentModel[par]},
      Join[{If[MemberQ[CalculatorFormulas`$activeExperimentTags, tag], Style[tag, Bold], tag],
        model["signalInsideBand"], model["backgroundInBand"], model["darkCountsInBand"],
        CalculatorFormulas`asimovSignificance[model["signalInsideBand"], model["totalBackgroundInBand"]]},
       CalculatorFormulas`thresholdMomentumExact[model, masses[#]] & /@ {"Pio", "Kao", "Pro"}]]],
    CalculatorFormulas`$allExperiments];
  Print[Style["All experiment tags: closed form, r = 1, exact thresholds (active tags in bold)", Bold]];
  Print[TableForm[Map[formatValue, rows, {2}],
    TableHeadings -> {None, {"tag", "S", "B", "D", "Z5", "pMin pi", "pMin K", "pMin p"}}]]
];

End[];

calculatorFormulasCheck`compareWithSavedRun[];
calculatorFormulasCheck`closedFormAllTags[];
