#!/usr/bin/env wolframscript
(* ::Package:: *)

(* MakeReference.wls -- writes the reference values of the regression tests (2026-12-15).
   Run it only when the current results are known to be right (after an intended physics change),
   check the diff of tests/reference/ and commit it with the change.

     wolframscript -file tests/MakeReference.wls                both reference files
     wolframscript -file tests/MakeReference.wls -yield         tests/reference/yield.wl only (calcRICHYield, about 2 minutes)
     wolframscript -file tests/MakeReference.wls -calculator [file.xlsx]
         tests/reference/calculator-run.wl from that calculator.nb run
         (default: the newest allOutputShrt-*.xlsx in the project output folder)
*)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

args = DeleteDuplicates @ Join[If[ListQ[$ScriptCommandLine], $ScriptCommandLine, {}], $CommandLine];
doYield = MemberQ[args, "-yield"] || ! MemberQ[args, "-calculator"];
doCalculator = MemberQ[args, "-calculator"] || ! MemberQ[args, "-yield"];
xlsxArgument = SelectFirst[args, StringEndsQ[#, ".xlsx"] &, Missing[]];

If[! TrueQ[RICHRegression`LoadProjectForTests[]], Print["Project load failed."]; Exit[1]];

gitCommit = Module[{r = Quiet @ RunProcess[{"git", "-C", RICHRegression`$ProjectRoot, "rev-parse", "--short", "HEAD"}]},
  If[AssociationQ[r] && r["ExitCode"] === 0, StringTrim[r["StandardOutput"]], "unknown"]];
today = DateString[{"Year", "-", "Month", "-", "Day"}];
asText[x_] := ToString[x, InputForm, CharacterEncoding -> "ASCII"];

writeReference[name_, comment_String, data_Association] := Module[
  {file = FileNameJoin[{RICHRegression`$TestsDirectory, "reference", name}], stream},
  Quiet @ CreateDirectory[DirectoryName[file], CreateIntermediateDirectories -> True];
  stream = OpenWrite[file];
  WriteString[stream, "(* ", comment, "\n   Written by tests/MakeReference.wls on ", today,
    " at commit ", gitCommit, ". Do not edit by hand. *)\n\n<|\n"];
  WriteString[stream, StringRiffle[KeyValueMap[asText[#1] <> " -> " <> asText[#2] &, data], ",\n"]];
  WriteString[stream, "\n|>\n"];
  Close[stream];
  Print["written: ", file]
];

If[doYield,
  writeReference["yield.wl",
    "calcRICHYield results checked by tests/YieldRegression.wlt: {radiator, iRICH, sensor} -> results.\n" <>
    "   200-700 nm, 1000 samples, SeedRandom[" <> ToString[RICHRegression`$YieldSeed] <> "].",
    AssociationMap[RICHRegression`YieldResult, RICHRegression`$YieldConfigurations]]
];

If[doCalculator,
  Module[{file = If[StringQ[xlsxArgument], ExpandFileName[xlsxArgument], RICHRegression`NewestCalculatorRunFile[]]},
    If[! StringQ[file] || ! FileExistsQ[file], Print["No calculator run file found."]; Exit[1]];
    writeReference["calculator-run.wl",
      "calculator.nb results used by tests/PhysicsRegression.wlt: experiment tag -> columns.\n" <>
      "   Source: " <> FileNameTake[file] <> " (" <> DateString[FileDate[file], {"Year", "-", "Month", "-", "Day", " ", "Hour", ":", "Minute"}] <> ").",
      RICHRegression`CalculatorRun[file]]
  ]
];
