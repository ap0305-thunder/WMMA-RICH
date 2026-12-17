(* ::Package:: *)

(* SimYieldTests.wlt -- tests of RICHSimYield (src/RICHSimYield.wl; docs/SIMULATION_PLAN.md, Phase 0 item 2).
   Created 2026-12-16. One seeded calcRICHYield run (about 35 s): in the full run of tests/RunTests.wls only.
   Its input checks are in tests/SimTests.wlt (also in -quick).

   RICHSimYield["C4F10-980-293", 1, "MAPMT22"] with the default options (200-700 nm, 1000 samples, the seed of the
   yield references) must:
     - give the results of tests/reference/yield.wl, with the tolerances of tests/YieldRegression.wlt;
     - keep the random state of the caller and hold data only (no symbol outside System`);
     - give PDE x R^2 equal to gE of calcDetectedPhotons;
     - rebuild the detected spectrum of calcRICHYield from n(E) of RICHSimGasMedium, the PDE, R^2 and the constant
       factors (what the simulation will do photon by photon), and integrate to its photons per metre.
*)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];

VerificationTest[
  RICHRegression`LoadProjectForTests[],
  True,
  TestID -> "simyield-setup-load-RICH-case"
]

VerificationTest[
  Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "RICHSimMedia.wl"}]];
  Get[FileNameJoin[{RICHRegression`$ProjectRoot, "src", "RICHSimYield.wl"}]];
  MemberQ[$Packages, "RICHSimYield`"],
  True,
  TestID -> "simyield-loads"
]

(* the run used by every test below; the random state of the caller is the same before and after it *)
VerificationTest[
  SeedRandom[1];
  simYieldRun = RICHSimYield`RICHSimYield["C4F10-980-293", 1, "MAPMT22"];
  simYieldR1 = RandomReal[];
  SeedRandom[1];
  {Keys[simYieldRun], simYieldR1 == RandomReal[]},
  {{"Configuration", "Results", "EnergyGridEV", "PDE", "MirrorReflectivity", "DetectedSpectrumPerMeter",
    "EfficiencyFactors", "FixedEfficiency", "CherenkovConstantPerMeterPerEV"}, True},
  TestID -> "simyield-run"
]

(* right after the run, while gE of calcDetectedPhotons still holds this configuration *)
VerificationTest[
  Max[Abs[simYieldRun["PDE"] simYieldRun["MirrorReflectivity"]^2 - N[rich`gE /@ simYieldRun["EnergyGridEV"]]]],
  0.,
  SameTest -> (#1 < 1.*^-12 &),
  TestID -> "simyield-pde-reflectivity-equal-gE"
]

VerificationTest[
  RICHRegression`Deviations[
    RICHRegression`YieldCheckedValues[simYieldRun["Results"]],
    Get[FileNameJoin[{RICHRegression`$TestsDirectory, "reference", "yield.wl"}]][{"C4F10-980-293", 1, "MAPMT22"}],
    <|"Default" -> {"Relative", 1.*^-6}, "chrUncertainty (mrad)" -> {"Relative", 0.07}|>],
  <||>,
  TestID -> "simyield-results-equal-reference"
]

(* numbers, strings and lists only: nothing that a later calcRICHYield can change *)
VerificationTest[
  Union[Cases[simYieldRun, s_Symbol :> Context[Unevaluated[s]], {0, Infinity}, Heads -> True]],
  {"System`"},
  TestID -> "simyield-data-only"
]

VerificationTest[
  With[{c = simYieldRun["Configuration"], e = simYieldRun["EnergyGridEV"]},
    {c["RadiatorLengthMm"], c["EnergyRangeEV"] == {e[[1]], e[[-1]]}, Abs[e[[-1]] 200/1239.8419843320026 - 1] < 1.*^-12,
     Max[Differences[e]] <= 0.005, Length /@ Values[KeyTake[simYieldRun, {"PDE", "MirrorReflectivity",
       "DetectedSpectrumPerMeter"}]] == {1, 1, 1} Length[e]}],
  {1000, True, True, True, True},
  TestID -> "simyield-configuration-and-grid"
]

(* CherenkovConstant * FixedEfficiency * (1 - 1/n^2) * PDE * R^2 with n of RICHSimGasMedium is the detected spectrum
   of calcRICHYield; the lowest grid point is left out: there the window of calcRICHYield gives 0 by rounding *)
VerificationTest[
  With[{y = simYieldRun, n = RICHSimMedia`RICHSimGasMedium["C4F10-980-293"]["RefractiveIndex"]},
    With[{rebuilt = y["CherenkovConstantPerMeterPerEV"] y["FixedEfficiency"] (1 - 1/n[y["EnergyGridEV"]]^2) *
        y["PDE"] y["MirrorReflectivity"]^2, d = y["DetectedSpectrumPerMeter"]},
      {Max[Abs[Rest[rebuilt] - Rest[d]]]/Max[d], First[d]}]],
  {0., 0.},
  SameTest -> (#1[[1]] < 1.*^-12 && #1[[2]] == 0. &),
  TestID -> "simyield-detected-spectrum-from-media"
]

(* the trapezoidal integral of the detected spectrum is the photons per metre of calcRICHYield; times the length,
   the photons per track *)
VerificationTest[
  With[{y = simYieldRun, r = simYieldRun["Results"]},
    {Total[Differences[y["EnergyGridEV"]] MovingAverage[y["DetectedSpectrumPerMeter"], 2]]/
       r["integratedFullYieldPerMeter"] - 1,
     r["integratedFullYieldPerMeter"] y["Configuration"]["RadiatorLengthMm"]/1000/r["total real yield in RICH (#)"] - 1}],
  {0., 0.},
  SameTest -> (Max[Abs[#1]] < 1.*^-5 &),
  TestID -> "simyield-detected-photons"
]

(* the constant factors by name; their product is thisTotEff up to the rounding of calcDetectedPhotons (0.001) *)
VerificationTest[
  With[{f = simYieldRun["EfficiencyFactors"]},
    {Length[f] > 10, SubsetQ[Keys[simYieldRun["Results"]], Keys[f]],
     Abs[Times @@ Values[f] - simYieldRun["FixedEfficiency"]] <= 0.002,
     simYieldRun["FixedEfficiency"] == simYieldRun["Results"]["thisTotEff"]}],
  {True, True, True, True},
  TestID -> "simyield-efficiency-factors"
]
