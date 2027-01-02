#!/usr/bin/env wolframscript
(* ::Package:: *)

(* RunTests.wls -- runs the test files of tests/ and exits with code 1 when a test fails. Created 2026-12-15.

     wolframscript -file tests/RunTests.wls            all tests (about 3 minutes)
     wolframscript -file tests/RunTests.wls -quick     without tests/YieldRegression.wlt (about 30 s)

   Each failing test prints its TestID, its outcome and what it got; for the regression tests that is the
   list of quantities outside tolerance with value, reference and tolerance.
*)

(* the runner's own symbols live in RICHTestRunner`, not in Global`: a Global`args made the packages
   raise args::shdw while loading; the test files are evaluated in Global`, as LoadProject.wl expects *)
Begin["RICHTestRunner`"];

testsDirectory = DirectoryName[$InputFileName];
args = DeleteDuplicates @ Join[If[ListQ[$ScriptCommandLine], $ScriptCommandLine, {}], $CommandLine];
quick = MemberQ[args, "-quick"];

(* 2026-12-16: SimTests.wlt, the simulation packages (fast, also in -quick); SimYieldTests.wlt, one
   calcRICHYield run through RICHSimYield (about 35 s, full run only) *)
(* 2026-12-20: BackTraceTests.wlt, the quartic back-tracing package (a few seconds, also in -quick) *)
(* 2026-12-23: ParaxialTests.wlt, the paraxial matrix (src/paraxialMatrixOptics.wl) against exact formulas (also in -quick) *)
(* 2026-12-29: PathLengthTests.wlt, the path lengths of src/pathLengthsOptics.wl (also in -quick) *)
(* 2026-12-30: ThetaPhiFromHitTests.wlt, thetaPhiFromHit (src/thetaPhiFromHit.wl) on an optics made in the test (also in -quick) *)
(* 2027-01-02: ReadResultsTests.wlt, the functions of src/readResults.wl that read the saved results (also in -quick) *)
(* 2027-01-02: BaseTests.wlt, the rounding of the final results (roundFinal) and the functions corrected on that day (also in -quick) *)
(* 2026-12-24: GeometricalOpticsTests.wlt, src/geometricalOptics.wl (a few seconds, also in -quick). It is the last one: that package
   has many public short names, so it is loaded after all the other tests *)
files = Join[{"SmokeTests.wlt", "BaseTests.wlt", "PhysicsRegression.wlt", "SimTests.wlt", "BackTraceTests.wlt", "ParaxialTests.wlt", "PathLengthTests.wlt", "ThetaPhiFromHitTests.wlt", "ReadResultsTests.wlt"}, If[quick, {}, {"YieldRegression.wlt", "SimYieldTests.wlt"}], {"GeometricalOpticsTests.wlt"}];

start = AbsoluteTime[];
reports = AssociationMap[
  Function[name, Module[{t = AbsoluteTime[], report},
    Print["== ", name];
    report = Block[{$Context = "Global`"}, TestReport[FileNameJoin[{testsDirectory, name}], ProgressReporting -> False]];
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

(* FIX 2027-01-02: the full names. After the tests the packages are loaded, and a short name such as start is then the public
   symbol start of geometricalOptics: the time was printed as a formula *)
RICHTestRunner`failed = Total[#["TestsFailedCount"] & /@ Values[RICHTestRunner`reports]];
Print["== total: ", Total[#["TestsSucceededCount"] & /@ Values[RICHTestRunner`reports]], " passed, ", RICHTestRunner`failed, " failed  (",
  Round[AbsoluteTime[] - RICHTestRunner`start], " s)", If[RICHTestRunner`quick, "  [quick: YieldRegression.wlt skipped]", ""]];
End[];
Exit[If[RICHTestRunner`failed == 0, 0, 1]];
