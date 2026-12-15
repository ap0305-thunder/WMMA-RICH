(* ::Package:: *)

(* PhysicsRegression.wlt -- physics regression tests, fast part (about 20 s). Created 2026-12-15.

   Level 1  physicsGeneral`: kinematics and Cherenkov relations against closed forms written here.
   Level 3  calculator.nb results (tests/reference/calculator-run.wl, written from a calculator run):
            a) tools/calculator-formulas/CalculatorFormulas.wl reproduces them (independent implementation);
            b) the newest allOutputShrt-*.xlsx in the output folder still agrees with them, so re-run
               calculator.nb after a change to src/ and then run the tests.
   Level 2  (calcRICHYield, about 2 minutes) is in tests/YieldRegression.wlt.

   Run all tests:   wolframscript -file tests/RunTests.wls   (add -quick to skip level 2)
   From a notebook: TestReport["<project>/tests/PhysicsRegression.wlt"]
   A failing test shows which quantities moved, their value, the reference and the tolerance.
   After an intended change: wolframscript -file tests/MakeReference.wls, check and commit the diff.
*)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

VerificationTest[
  RICHRegression`LoadProjectForTests[],
  True,
  TestID -> "setup-load-RICH-case"
]

(* ===== Level 1: physicsGeneral` ===== *)

(* Wolfram ParticleData masses (GeV/c^2); 1e-5 relative lets a PDG update of the last digits pass *)
VerificationTest[
  RICHRegression`Deviations[
    N @ <|"Pio" -> physicsGeneral`mPio, "Kao" -> physicsGeneral`mKao, "Pro" -> physicsGeneral`mPro|>,
    <|"Pio" -> 0.13957018, "Kao" -> 0.493677, "Pro" -> 0.93827203|>,
    {"Relative", 1.*^-5}],
  <||>,
  TestID -> "physicsGeneral-hadron-masses"
]

(* saturated angle, beta = 1: ArcCos[1/n]; C4F10, CF4, aerogel *)
VerificationTest[
  N[physicsGeneral`thetaCherenkov[1, #]] & /@ {1.0014, 1.0005, 1.03},
  ArcCos[1/#] & /@ {1.0014, 1.0005, 1.03},
  SameTest -> (Max[Abs[#1 - #2]] < 1.*^-12 &),
  TestID -> "thetaCherenkov-saturated"
]

(* general angle: cos(theta) = 1/(n beta) *)
VerificationTest[
  N @ physicsGeneral`thetaCherenkov[0.9995, 1.0014],
  ArcCos[1/(1.0014*0.9995)],
  SameTest -> (Abs[#1 - #2] < 1.*^-12 &),
  TestID -> "thetaCherenkov-general"
]

(* below threshold (n beta <= 1) the angle is 0 *)
VerificationTest[
  physicsGeneral`thetaCherenkov[0.999, 1.0005],
  0,
  TestID -> "thetaCherenkov-below-threshold"
]

(* threshold momentum p = m / Sqrt[n^2 - 1] (C4F10: pion 2.6, kaon 9.3, proton 17.7 GeV/c) *)
VerificationTest[
  N[physicsGeneral`momentumCherenkovThreshold[#, 1.0014]] & /@ {physicsGeneral`mPio, physicsGeneral`mKao, physicsGeneral`mPro},
  N[{physicsGeneral`mPio, physicsGeneral`mKao, physicsGeneral`mPro}/Sqrt[1.0014^2 - 1]],
  SameTest -> (Max[Abs[#1/#2 - 1]] < 1.*^-8 &),
  TestID -> "momentumCherenkovThreshold"
]

(* threshold velocity 1/n and gamma at threshold *)
VerificationTest[
  N @ {physicsGeneral`betaCherenkovThreshold[1.0005], physicsGeneral`gammaCherenkovThreshold[1.0005]},
  {1/1.0005, 1/Sqrt[1 - 1/1.0005^2]},
  SameTest -> (Max[Abs[#1/#2 - 1]] < 1.*^-10 &),
  TestID -> "beta-gamma-at-threshold"
]

(* beta and gamma are inverse; beta of a particle from mass and momentum *)
VerificationTest[
  N @ {physicsGeneral`gamma[physicsGeneral`beta[25.]],
       physicsGeneral`betaParticleFromMassAndMomentum[physicsGeneral`mKao, 10.],
       physicsGeneral`momentumFromMassAndBeta[physicsGeneral`mKao, 0.99]},
  N @ {25., 10./Sqrt[physicsGeneral`mKao^2 + 100.], physicsGeneral`mKao*0.99/Sqrt[1 - 0.99^2]},
  SameTest -> (Max[Abs[#1/#2 - 1]] < 1.*^-10 &),
  TestID -> "beta-gamma-momentum"
]

(* relative photon yield: Sin[theta(beta)]^2 / Sin[theta(1)]^2 = (1 - 1/(n beta)^2) / (1 - 1/n^2) *)
VerificationTest[
  N @ {physicsGeneral`numRelPho[1, 1.0014], physicsGeneral`numRelPho[0.9995, 1.0014], physicsGeneral`numRelPho[0.99, 1.0014]},
  {1., (1 - 1/(1.0014*0.9995)^2)/(1 - 1/1.0014^2), 0.},
  SameTest -> (Max[Abs[#1 - #2]] < 1.*^-10 &),
  TestID -> "numRelPho"
]

(* ===== Level 3: calculator.nb results ===== *)

calculatorReference = Get[FileNameJoin[{RICHRegression`$TestsDirectory, "reference", "calculator-run.wl"}]];

(* a) closed forms of CalculatorFormulas.wl against the reference run (pMin excluded, see $CalculatorFormulasColumns) *)
VerificationTest[
  RICHRegression`CompareCalculatorFormulas[calculatorReference],
  <|"ComparedTags" -> {"R1L-upg1", "R1H-upg1", "R2L-upg1", "R2H-upg1"}, "Deviations" -> <||>|>,
  TestID -> "calculator-formulas-reproduce-reference-run"
]

(* b) newest calculator.nb run in the output folder against the reference run (same tags only) *)
VerificationTest[
  With[{file = RICHRegression`NewestCalculatorRunFile[]},
    If[MissingQ[file], <||>,
      Print["   newest calculator run: ", FileNameTake[file]];
      RICHRegression`CompareCalculatorRun[file, calculatorReference]["Deviations"]]],
  <||>,
  TestID -> "newest-calculator-run-matches-reference"
]
