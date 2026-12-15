#!/usr/bin/env wolframscript
(* ::Package:: *)

(* RunTests.wls -- runs the test files of tests/ and exits with code 1 when a test fails. Created 2026-12-15.

     wolframscript -file tests/RunTests.wls            all tests (about 3 minutes)
     wolframscript -file tests/RunTests.wls -quick     without tests/YieldRegression.wlt (about 30 s)

   Each failing test prints its TestID, its outcome and what it got; for the regression tests that is the
   list of quantities outside tolerance with value, reference and tolerance.
*)

testsDirectory = DirectoryName[$InputFileName];
args = DeleteDuplicates @ Join[If[ListQ[$ScriptCommandLine], $ScriptCommandLine, {}], $CommandLine];
quick = MemberQ[args, "-quick"];

files = Join[{"SmokeTests.wlt", "PhysicsRegression.wlt"}, If[quick, {}, {"YieldRegression.wlt"}]];

start = AbsoluteTime[];
reports = AssociationMap[
  Function[name, Module[{t = AbsoluteTime[], report},
    Print["== ", name];
    report = TestReport[FileNameJoin[{testsDirectory, name}], ProgressReporting -> False];
    Print["   ", report["TestsSucceededCount"], " passed, ", report["TestsFailedCount"], " failed  (",
      Round[AbsoluteTime[] - t], " s)"];
    Scan[
      Function[test,
        Print["   FAILED ", test["TestID"], "  [", test["Outcome"], "]"];
        Print["     got:      ", ToString[test["ActualOutput"], InputForm]];
        Print["     expected: ", ToString[test["ExpectedOutput"], InputForm]];
        If[test["ActualMessages"] =!= {}, Print["     messages: ", ToString[test["ActualMessages"], InputForm]]]],
      Select[Values[report["TestResults"]], #["Outcome"] =!= "Success" &]];
    report]],
  files];

failed = Total[#["TestsFailedCount"] & /@ Values[reports]];
Print["== total: ", Total[#["TestsSucceededCount"] & /@ Values[reports]], " passed, ", failed, " failed  (",
  Round[AbsoluteTime[] - start], " s)", If[quick, "  [quick: YieldRegression.wlt skipped]", ""]];
Exit[If[failed == 0, 0, 1]];
