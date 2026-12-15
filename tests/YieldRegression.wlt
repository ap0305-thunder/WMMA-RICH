(* ::Package:: *)

(* YieldRegression.wlt -- physics regression tests of rich`calcRICHYield (level 2, about 2 minutes).
   Created 2026-12-15.

   Three runs (RegressionHelpers.wl, $YieldConfigurations), 200-700 nm, 1000 samples, fixed seed,
   compared with tests/reference/yield.wl:
     - deterministic results (refractive index n - 1, mean wavelength, Cherenkov angle, yields, PDE, N0):
       1e-6 relative;
     - chrUncertainty is a standard deviation of 1000 sampled angles: 7 % relative (3 sigma), so that a
       change in the order of random draws does not fail the test, while a real change of sigma_chr does.
   The first run also checks that the RICH1 MaPMT and RICH2 MaPMT results are the inputs of calculator.nb
   (mean PDE of tags R1L-upg1 and R2L-upg1 in tests/reference/calculator-run.wl).

   Run: wolframscript -file tests/RunTests.wls   or   TestReport["<project>/tests/YieldRegression.wlt"]
*)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

VerificationTest[
  RICHRegression`LoadProjectForTests[],
  True,
  TestID -> "yield-setup-load-RICH-case"
]

yieldReference = Get[FileNameJoin[{RICHRegression`$TestsDirectory, "reference", "yield.wl"}]];
yieldTolerance = <|"Default" -> {"Relative", 1.*^-6}, "chrUncertainty (mrad)" -> {"Relative", 0.07}|>;

VerificationTest[
  RICHRegression`Deviations[RICHRegression`YieldResult[{"C4F10-980-293", 1, "MAPMT22"}],
    yieldReference[{"C4F10-980-293", 1, "MAPMT22"}], yieldTolerance],
  <||>,
  TestID -> "calcRICHYield-RICH1-C4F10-MAPMT22"
]

VerificationTest[
  RICHRegression`Deviations[RICHRegression`YieldResult[{"C1F04-980-293", 2, "MAPMT22"}],
    yieldReference[{"C1F04-980-293", 2, "MAPMT22"}], yieldTolerance],
  <||>,
  TestID -> "calcRICHYield-RICH2-CF4-MAPMT22"
]

VerificationTest[
  RICHRegression`Deviations[RICHRegression`YieldResult[{"C4F10-980-293", 1, "MPPCHPK"}],
    yieldReference[{"C4F10-980-293", 1, "MPPCHPK"}], yieldTolerance],
  <||>,
  TestID -> "calcRICHYield-RICH1-C4F10-MPPCHPK"
]

(* the yield of calcRICHYield is the input of calculator.nb: same mean PDE as the calculator reference run *)
VerificationTest[
  With[{calc = Get[FileNameJoin[{RICHRegression`$TestsDirectory, "reference", "calculator-run.wl"}]]},
    {RICHRegression`YieldResult[{"C4F10-980-293", 1, "MAPMT22"}]["overall mean PDE"] - calc["R1L-upg1", "overall mean PDE"],
     RICHRegression`YieldResult[{"C1F04-980-293", 2, "MAPMT22"}]["overall mean PDE"] - calc["R2L-upg1", "overall mean PDE"]}],
  {0., 0.},
  SameTest -> (Max[Abs[#1 - #2]] < 1.*^-12 &),
  TestID -> "calcRICHYield-feeds-calculator-PDE"
]
