(* ::Package:: *)
(* readResults.wl -- reads the results saved by optics.nb, calculator.nb and geometricalOptics.nb. Created 2027-01-02.

   Used by notebooks/results.nb. Nothing is calculated again and nothing is written: the functions only read files.

   WHAT IS READ                                                                 SAVED BY
     optics-focErrTable<tag>--yyyy-mm-dd--HHMMSS.txt                            optics.nb: focusing error and focal length of each track
     LHCb-RICH1_LHCb22Upg1_Ale.wxf, ...  (tests/reference/optics)               the headless reference runs of optics.nb: the same table
     allOutputShrt---yyyy-mm-dd--HHMMSS--....xlsx                               calculator.nb: results, one row for each experiment
     allOutputShrt---yyyy-mm-dd--HHMMSS--...--panel-settings.txt                calculator.nb: input data of the run, with the focusing errors
     tabl--<type>-data-export---yyyy-mm-dd--HHMMSS.txt                          geometricalOptics.nb: table of calcFocusingError

   WHAT TO CALL
     readOpticsRuns[{folder1, folder2, ...}]              all the optics runs found in these folders
     newestOpticsRuns[runs]                               the newest run of each RICH and optics
     focusingErrorsTable[runs]                            table: one row for each run
     readCalculatorInputs[folder]                         input data of the newest calculator run: name -> value
     focusingErrorsComparison[runs, inputs, pairs]        table: the focusing errors of optics next to those of the calculator
     readCalculatorResults[folder]                        table: results of the newest calculator run
     readGeometricalOpticsResults[folder]                 table: focusing errors of geometricalOptics.nb

   THE TWO PARTS L AND H OF AN OPTICS
     Split optics: L and H are the two primary mirrors. The tracks are divided by their focal length, which is longer for L.
     Other optics: L and H are the tracks with thetaTrnsvrs below and above 100 mrad, as in optics.nb ("L angles only", "H angles only").

   A run is an association:
     <|"rich" -> 1, "optics" -> "LHCb35Upg2Split", "opticsType" -> "Ale", "source" -> "gun_manyTracks", "date" -> "2026-12-29--211509",
       "from" -> "notebook" or "reference", "rows" -> {{thetaThrdDim, thetaTrnsvrs, focusing error, focal length}, ...}|>
   Units: angles and errors in mrad, lengths in mm.
   Final tables are rounded: 0.01 mrad, 1 mm. Written directly as .wl (no native copy). *)

BeginPackage["readResults`"];

readOpticsRuns::usage = "readOpticsRuns[folders] gives the optics runs saved in a list of folders, from the oldest to the newest.";
newestOpticsRuns::usage = "newestOpticsRuns[runs] gives the newest run of each RICH and optics. newestOpticsRuns[runs, type] is for another optics type (default \"Ale\").";
focusingErrorsTable::usage = "focusingErrorsTable[runs] gives a table with the focusing errors (mrad) of each run: mean, minimum and maximum over the tracks, mean of the parts L and H.";
readCalculatorInputs::usage = "readCalculatorInputs[folder] gives the input data of the newest calculator run: name -> value.";
focusingErrorsComparison::usage = "focusingErrorsComparison[runs, inputs, pairs] gives a table with the focusing errors of optics next to those used in the calculator. pairs: {{input name, RICH, optics, \"L\", \"H\" or \"all\"}, ...}.";
readCalculatorResults::usage = "readCalculatorResults[folder] gives a table with the results of the newest calculator run.";
readGeometricalOpticsResults::usage = "readGeometricalOpticsResults[folder] gives a table with the focusing errors (mrad) calculated by geometricalOptics.nb: the newest file of each type.";

Begin["`Private`"];

(* limit between the L and H angles in the optics that are not split (mrad): limitThetaAngleL of optics.nb *)
limitAngleLH = 100;

(* ---------- files ---------- *)

(* date in a file name, as "yyyy-mm-dd--HHMMSS"; None if there is none. Dates written like this can be sorted as text *)
dateInName[file_] := Module[{dates},
   dates = StringCases[FileNameTake[file], RegularExpression["\\d{4}-\\d{2}-\\d{2}--\\d{6}"]];
   If[dates === {}, None, First[dates]]];

(* files of a folder with these name patterns, from the oldest to the newest; the files without a date in the name are left out *)
filesByDate[patterns_, folder_] := SortBy[Select[FileNames[patterns, folder], dateInName[#] =!= None &], dateInName];

(* ---------- optics.nb ---------- *)

(* a row of the table of focusing errors is used only if it has four numbers; the focusing error is -1 where it was not calculated *)
goodRow[row_] := MatchQ[row, {_?NumericQ, _?NumericQ, _?NumericQ, _?NumericQ, ___}] && row[[3]] > 0;

(* file written by optics.nb. Its name gives the configuration: RICH1_gun_manyTracks_LHCb35Upg2Split_Ale_<added tag>--<date> *)
opticsRunOfNotebook[file_] := Module[{parts, rows},
   parts = StringCases[FileBaseName[file],
      RegularExpression["^optics-focErrTableRICH(\\d)_(\\w+?)_(LHCb[A-Za-z0-9]+)_([A-Za-z0-9]+)_"] -> {"$1", "$2", "$3", "$4"}];
   If[parts === {}, Return[None]];
   parts = First[parts];
   rows = Select[Import[file, "Table"], goodRow];
   If[rows === {}, Return[None]];
   <|"rich" -> ToExpression[parts[[1]]], "optics" -> parts[[3]], "opticsType" -> parts[[4]], "source" -> parts[[2]],
     "date" -> dateInName[file], "from" -> "notebook", "rows" -> rows|>];

monthNames = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"};

(* file of a headless reference run (validation/RunOpticsCheck.ps1) *)
opticsRunOfReference[file_] := Module[{data, configuration, options, rows, words, month, date},
   data = Import[file, "WXF"];
   If[! AssociationQ[data] || ! ListQ[data["FocusingErrorAngleRingAll"]], Return[None]];
   rows = Select[data["FocusingErrorAngleRingAll"], goodRow];
   If[rows === {}, Return[None]];
   configuration = data["Configuration"];
   options = data["RunOptions"];
   (* date of the run, written as "Thu 31 Dec 2026 08:29:42"; 2027-01-02: the day with two digits, it is written "2" and not "02" on the first nine days *)
   words = StringSplit[data["Written"]];
   month = First[FirstPosition[monthNames, words[[3]]]];
   date = words[[4]] <> "-" <> IntegerString[month, 10, 2] <> "-" <> StringPadLeft[words[[2]], 2, "0"] <> "--" <> StringDelete[words[[5]], ":"];
   <|"rich" -> ToExpression[StringTake[configuration["Detector"], -1]], "optics" -> configuration["Optics"],
     "opticsType" -> configuration["Version"], "source" -> options["whichSource"] <> "_" <> options["sourceType"],
     "date" -> date, "from" -> "reference", "rows" -> rows|>];

readOpticsRuns[folders_List] := Module[{runs},
   runs = Join[
      opticsRunOfNotebook /@ Join @@ (filesByDate["optics-focErrTable*.txt", #] & /@ folders),
      opticsRunOfReference /@ Join @@ (FileNames["LHCb-RICH*.wxf", #] & /@ folders)];
   SortBy[DeleteCases[runs, None], #["date"] &]];

(* only the particle gun: the other sources have few tracks, or no focusing error *)
newestOpticsRuns[runs_List, type_String : "Ale"] := Module[{good},
   good = Select[runs, #["opticsType"] === type && StringStartsQ[#["source"], "gun"] &];
   Last /@ Values[KeySort[GroupBy[SortBy[good, #["date"] &], {#["rich"], #["optics"]} &]]]];

(* rows of a run for the part "all", "L" or "H" (see the top of the file) *)
rowsOfPart[run_, "all"] := run["rows"];
rowsOfPart[run_, part_String] := Module[{focalLengths, limit},
   If[StringContainsQ[run["optics"], "Split"],
      focalLengths = run["rows"][[All, 4]];
      (* only one mirror was hit: the focal lengths are all close, and L and H cannot be told apart *)
      If[Max[focalLengths] < 1.1*Min[focalLengths], Return[{}]];
      limit = (Min[focalLengths] + Max[focalLengths])/2;
      If[part === "L", Select[run["rows"], #[[4]] > limit &], Select[run["rows"], #[[4]] <= limit &]],
      If[part === "L", Select[run["rows"], #[[2]] <= limitAngleLH &], Select[run["rows"], #[[2]] >= limitAngleLH &]]]];

(* rounding of the final results; "-" if there is nothing to show *)
roundError[x_] := If[NumericQ[x], N[Round[x, 1/100]], "-"];
roundLength[x_] := If[NumericQ[x], Round[x], "-"];
meanError[rows_] := If[rows === {}, None, Mean[rows[[All, 3]]]];

(* a table that shows all its rows and columns (a Dataset shows only the first ones if it is large) *)
fullTable[data_] := Dataset[data, MaxItems -> {200, 40}];

focusingErrorsTable[runs_List] := fullTable[Map[
   Function[run, Module[{rowsL, rowsH, errors},
      rowsL = rowsOfPart[run, "L"];
      rowsH = rowsOfPart[run, "H"];
      errors = run["rows"][[All, 3]];
      <|"RICH" -> run["rich"], "optics" -> run["optics"], "type" -> run["opticsType"], "source" -> run["source"], "run" -> run["date"], "from" -> run["from"],
        "tracks" -> Length[errors], "mean" -> roundError[Mean[errors]], "min" -> roundError[Min[errors]], "max" -> roundError[Max[errors]],
        "mean L" -> roundError[meanError[rowsL]], "mean H" -> roundError[meanError[rowsH]]|>]],
   runs]];

(* ---------- calculator.nb ---------- *)

(* the lines of the settings file are: name | value used | value written in the cell | *)
readCalculatorInputs[folder_String] := Module[{files, lines, inputs, number},
   files = filesByDate["allOutputShrt*--panel-settings.txt", folder];
   If[files === {}, Print["readCalculatorInputs: no panel-settings file in ", folder]; Return[<||>]];
   Print["calculator input data: ", FileNameTake[Last[files]]];
   lines = Select[StringSplit[#, "|"] & /@ StringSplit[Import[Last[files], "Text"], "\n"], Length[#] >= 3 &];
   inputs = Map[
      Function[line,
         (* only the number, without the unit *)
         number = StringCases[line[[2]], NumberString, 1];
         If[number === {}, Nothing, StringTrim[line[[1]]] -> ToExpression[First[number]]]],
      lines];
   Association[inputs]];

(* focal length used by the calculator for an input: reference focal length of the RICH, times the factor in the name of the input *)
focalFactor[name_] := Which[
   StringContainsQ[name, "f122"], Sqrt[1.5],
   StringContainsQ[name, "f141"], Sqrt[2.],
   StringContainsQ[name, "f158"], Sqrt[2.5],
   StringContainsQ[name, "f173"], Sqrt[3.],
   StringContainsQ[name, "f200"], 2.,
   True, 1.];

(* one row for each pair {input name, RICH, optics, part} *)
focusingErrorsComparison[runs_List, inputs_Association, pairs_List] := fullTable[Map[
   Function[pair, Module[{name, rich, optics, part, run, rows, typed, mean, focal},
      {name, rich, optics, part} = pair;
      run = SelectFirst[runs, #["rich"] === rich && #["optics"] === optics &, None];
      rows = If[run === None, {}, rowsOfPart[run, part]];
      typed = Lookup[inputs, name, None];
      mean = meanError[rows];
      focal = Lookup[inputs, "effFocalLengthRefR" <> ToString[rich], None];
      <|"input of the calculator" -> name,
        "calculator (mrad)" -> roundError[typed],
        "optics (mrad)" -> roundError[mean],
        (* a negative input of the calculator is a placeholder: only its square is used *)
        "difference" -> If[NumericQ[typed] && NumericQ[mean], roundError[mean - Abs[typed]], "-"],
        "min" -> If[rows === {}, "-", roundError[Min[rows[[All, 3]]]]],
        "max" -> If[rows === {}, "-", roundError[Max[rows[[All, 3]]]]],
        "tracks" -> Length[rows],
        "which optics" -> "RICH" <> ToString[rich] <> " " <> optics <> " " <> part,
        "f calculator (mm)" -> If[NumericQ[focal], roundLength[focal*focalFactor[name]], "-"],
        "f optics (mm)" -> If[rows === {}, "-", roundLength[Mean[rows[[All, 4]]]]],
        "run" -> If[run === None, "no run found", StringTake[run["date"], 10]]|>]],
   pairs]];

(* numbers with at most 5 significant digits; the integers as they are *)
roundResult[x_] := Which[
   ! NumericQ[x] || x == 0, x,
   x == Round[x], Round[x],
   True, N[Round[x, 10^(Floor[Log10[Abs[x]]] - 4)]]];

readCalculatorResults[folder_String] := Module[{files, table, experiments, quantities},
   files = filesByDate["allOutputShrt*.xlsx", folder];
   If[files === {}, Print["readCalculatorResults: no allOutputShrt xlsx file in ", folder]; Return[None]];
   Print["calculator results: ", FileNameTake[Last[files]]];
   (* in the file: one row for each experiment. Here the other way round, easier to read: one row for each quantity, one column for each experiment *)
   table = Transpose[Import[Last[files], {"XLSX", "Data", 1}]];
   experiments = Rest[First[table]];
   quantities = Rest[table];
   fullTable[Association[Map[Function[row, First[row] -> AssociationThread[experiments, roundResult /@ Rest[row]]], quantities]]]];

(* ---------- geometricalOptics.nb ---------- *)

(* a line of the file is a list: the first two numbers are the angles of the track (vertical, horizontal, rad), the last three are thetaC (rad), and the average and
   maximum RMS error on thetaC from the emission point (mrad). The files before 2026-12-24 do not have the last two: their lines are shorter than 20 elements *)
geometricalOpticsRow[file_, type_, line_] := Module[{elements, vertical, horizontal, thetaC, average, maximum},
   elements = StringTrim /@ StringSplit[line, {"{", ",", "}"}];
   If[Length[elements] =!= 20, Return[Nothing]];
   {vertical, horizontal, thetaC, average, maximum} = ToExpression[elements[[{1, 2, -3, -2, -1}]]];
   <|"type" -> type, "vertical (mrad)" -> Round[1000*vertical], "horizontal (mrad)" -> Round[1000*horizontal], "thetaC (mrad)" -> N[Round[1000*thetaC, 1/100]],
     "mean" -> roundError[average], "max" -> roundError[maximum], "run" -> dateInName[file]|>];

readGeometricalOpticsResults[folder_String] := Module[{files, typeOf, newest},
   files = filesByDate["tabl--*-data-export*.txt", folder];
   If[files === {}, Print["readGeometricalOpticsResults: no data-export file in ", folder]; Return[None]];
   typeOf[file_] := First[StringCases[FileNameTake[file], "tabl--" ~~ Shortest[name__] ~~ "-data-export" :> name]];
   newest = Last /@ GroupBy[files, typeOf];
   fullTable[Flatten[KeyValueMap[
      Function[{type, file}, geometricalOpticsRow[file, type, #] & /@ StringSplit[Import[file, "Text"], "\n"]],
      newest]]]];

End[];
EndPackage[];
