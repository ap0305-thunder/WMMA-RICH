(* ::Package:: *)

(* ReadResultsTests.wlt -- the functions of src/readResults.wl (2027-01-02), on small files written here in a temporary folder:
   which files and rows are used, the parts L and H, the comparison of the focusing errors of optics and calculator. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];
Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "readResults.wl"}]];

readResultsFolder = CreateDirectory[];
readResultsWrite[name_, lines_] := Export[FileNameJoin[{readResultsFolder, name}], StringRiffle[lines, "\n"], "Text"];

(* columns: thetaThrdDim, thetaTrnsvrs, focusing error (mrad), focal length (mm). The error -1 means not calculated *)
readResultsWrite["optics-focErrTableRICH1_gun_manyTracks_LHCb35Upg2Split_Ale_test--2026-12-01--101010.txt", {"0\t30\t0.9\t2570.", "0\t150\t0.9\t1830."}];
readResultsWrite["optics-focErrTableRICH1_gun_manyTracks_LHCb35Upg2Split_Ale_test--2026-12-29--211509.txt",
  {"0\t30\t0.02\t2570.", "0\t60\t0.04\t2580.", "0\t120\t-1\t-1", "0\t120\t0.1\t1830.", "0\t150\t0.2\t1820."}];
readResultsWrite["optics-focErrTableRICH2_gun_focus_LHCb22Upg1_Ale_test--2026-12-31--102739.txt", {"0\t40\t0.18\t4400.", "0\t90\t0.2\t4300.", "0\t115\t0.25\t4150."}];
(* not used: another source, another optics type, no date in the name *)
readResultsWrite["optics-focErrTableRICH2_chr_LHCb22Upg1_Ale_test--2027-01-01--101010.txt", {"0\t40\t0.7\t4400."}];
readResultsWrite["optics-focErrTableRICH2_gun_focus_LHCb22Upg1_other_test--2027-01-01--101010.txt", {"0\t40\t0.7\t4400."}];
readResultsWrite["optics-focErrTableRICH2_gun_focus_LHCb22Upg1_Ale_test.txt", {"0\t40\t0.7\t4400."}];
readResultsWrite["allOutputShrt---2026-12-31--101010--1--panel-settings.txt", {"sigmaFocUpg2R1H | 9. mrad | 9. mrad | "}];
readResultsWrite["allOutputShrt---2027-01-01--200411--1--panel-settings.txt",
  {"input data (name | used | written in the cell | *: set in the panel)", "sigmaFocUpg2R1Lf141 | 0.12 mrad | 0.1 mrad | *", "sigmaFocUpg2R1H | -0.05 mrad | -0.05 mrad | ",
   "effFocalLengthRefR1 | 1825. mm | 1825. mm | "}];
readResultsWrite["tabl--rich1-upg2-data-export---2026-12-31--103854.txt",
  {"{0.05, 0.3, 0.4, 0.07, 1., 1.5, x -> 1.56, 0.34, x -> 1.3*^-8, 0.2, 0.3, 0., 0., 0.39, 1100., 1600., 2100., 0.05, 0.0926, 0.1706}", "{0.05, 0., 0.}"}];

readResultsRuns = readOpticsRuns[{readResultsFolder, FileNameJoin[{readResultsFolder, "no-such-folder"}]}];

(* the newest particle-gun run of each RICH and optics; the track with -1 is not counted *)
VerificationTest[
  {#["rich"], #["optics"], #["date"], Length[#["rows"]]} & /@ newestOpticsRuns[readResultsRuns],
  {{1, "LHCb35Upg2Split", "2026-12-29--211509", 4}, {2, "LHCb22Upg1", "2026-12-31--102739", 3}},
  TestID -> "newest-run-of-each-optics"
]

(* L and H: by mirror (focal length) in the split optics, by angle in the other one *)
VerificationTest[
  Normal[focusingErrorsTable[newestOpticsRuns[readResultsRuns]][All, {"tracks", "mean", "min", "max", "mean L", "mean H"}]],
  {<|"tracks" -> 4, "mean" -> 0.09, "min" -> 0.02, "max" -> 0.2, "mean L" -> 0.03, "mean H" -> 0.15|>,
   <|"tracks" -> 3, "mean" -> 0.21, "min" -> 0.18, "max" -> 0.25, "mean L" -> 0.19, "mean H" -> 0.25|>},
  TestID -> "focusing-errors-of-the-parts"
]

(* value used (not the one written in the cell) of the newest run; a negative input counts with its absolute value; no run of an optics: "-" *)
VerificationTest[
  Normal[focusingErrorsComparison[newestOpticsRuns[readResultsRuns], Block[{Print}, readCalculatorInputs[readResultsFolder]],
     {{"sigmaFocUpg2R1Lf141", 1, "LHCb35Upg2Split", "L"}, {"sigmaFocUpg2R1H", 1, "LHCb35Upg2Split", "H"}, {"sigmaFocUpg2R1H", 1, "LHCb35Upg2FTDR", "H"}}][
    All, {"calculator (mrad)", "optics (mrad)", "difference", "tracks", "f calculator (mm)", "f optics (mm)"}]],
  {<|"calculator (mrad)" -> 0.12, "optics (mrad)" -> 0.03, "difference" -> -0.09, "tracks" -> 2, "f calculator (mm)" -> 2581, "f optics (mm)" -> 2575|>,
   <|"calculator (mrad)" -> -0.05, "optics (mrad)" -> 0.15, "difference" -> 0.1, "tracks" -> 2, "f calculator (mm)" -> 1825, "f optics (mm)" -> 1825|>,
   <|"calculator (mrad)" -> -0.05, "optics (mrad)" -> "-", "difference" -> "-", "tracks" -> 0, "f calculator (mm)" -> 1825, "f optics (mm)" -> "-"|>},
  TestID -> "optics-next-to-calculator"
]

VerificationTest[
  Normal[readGeometricalOpticsResults[readResultsFolder]],
  {<|"type" -> "rich1-upg2", "vertical (mrad)" -> 50, "horizontal (mrad)" -> 300, "thetaC (mrad)" -> 50., "mean" -> 0.09, "max" -> 0.17, "run" -> "2026-12-31--103854"|>},
  TestID -> "geometrical-optics-table"
]

(* the saved reference runs of optics.nb are read too: the six LHCb optics, with a date *)
VerificationTest[
  With[{runs = readOpticsRuns[{FileNameJoin[{RICHRegression`$TestsDirectory, "reference", "optics"}]}]},
    {Sort[{#["rich"], #["optics"]} & /@ runs], AllTrue[runs, StringMatchQ[#["date"], RegularExpression["\\d{4}-\\d{2}-\\d{2}--\\d{6}"]] &]}],
  {{{1, "LHCb22Upg1"}, {1, "LHCb35Upg2FTDR"}, {1, "LHCb35Upg2Split"}, {2, "LHCb22Upg1"}, {2, "LHCb35Upg2FTDR"}, {2, "LHCb35Upg2Split"}}, True},
  TestID -> "reference-runs-are-read"
]

DeleteDirectory[readResultsFolder, DeleteContents -> True];
