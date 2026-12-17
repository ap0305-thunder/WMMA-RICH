(* ::Package:: *)

(* RICHSimYield.wl -- the reference yield of the RICH simulation (docs/SIMULATION_PLAN.md, Phase 0 item 2).
   Created 2026-12-16.

   rich`calcRICHYield computes the reference numbers of a configuration (gas radiator, RICH, sensor): yields,
   Cherenkov angles, mean PDE, N0, chromatic error. It also prints, writes files to the output folder and leaves
   its intermediate results in global variables. It is not changed (owner's choice of 2026-12-16).
   RICHSimYield calls it once, without printing or writing files and with a fixed seed, and keeps as data what the
   simulation needs:
     - "Results": the results of calcRICHYield by name (rich`detectorResultsNames);
     - on one grid of photon energies: the sensor PDE, the reflectivity of one mirror and the detected spectrum of
       calcRICHYield for beta = 1 (photons per metre per eV, every efficiency included, two mirror reflections);
     - the constant efficiency factors by name and their product (thisTotEff of calcRICHYield).
   The detected spectrum is CherenkovConstant * FixedEfficiency * (1 - 1/n(E)^2) * PDE(E) * R(E)^2, with n(E) of
   RICHSimGasMedium for the same radiator (tests/SimYieldTests.wlt checks it): the simulation can apply the same
   losses photon by photon.
   The result holds numbers, strings and lists only: a later calcRICHYield (calculator.nb, optics.nb or another
   RICHSimYield) cannot change it, and it can be saved with Put and read back with Get.
   As after any calcRICHYield call, the globals that calcRICHYield sets (theRealGasPresMbar, wavLenMean, fE, ...)
   hold this configuration afterwards. The random state of the caller is kept (BlockRandom); the seed fixes
   chrUncertainty, which calcRICHYield computes from sampled photon energies. With the default options the results
   are those of tests/reference/yield.wl.

   Units: photon energy eV, vacuum wavelength nm, radiator length mm (as calcRICHYield), spectra per metre per eV.
   Load with LoadRICHCase["sim"] (after RICHSimMedia.wl). No native copy (as ARCBarrel.wl). No Print at load.
   Tests: tests/SimTests.wlt (input checks) and tests/SimYieldTests.wlt (one calcRICHYield run, full suite only). *)

BeginPackage["RICHSimYield`", {"rich`", "inputDataForRICH`", "RICHSimMedia`"}];

RICHSimYield::usage = "RICHSimYield[radiator, iRICH, sensor] runs rich`calcRICHYield once for a gas radiator \
(\"C4F10-980-293\", or \"C4F10\" at the cavern p and T), RICH 1 or 2 and a sensor of RICHSimYieldSensors, without \
printing or writing files and with a fixed seed, and returns its results as data: an Association with \
\"Configuration\", \"Results\" (the results of calcRICHYield by name), \"EnergyGridEV\", \"PDE\", \
\"MirrorReflectivity\" (one mirror), \"DetectedSpectrumPerMeter\" (beta = 1, photons per metre per eV, all \
efficiencies), \"EfficiencyFactors\" (the constant factors by name), \"FixedEfficiency\" (their product as \
calcRICHYield uses it) and \"CherenkovConstantPerMeterPerEV\". Options: \"WavelengthRangeNm\" -> {200, 700}, \
\"RadiatorLengthMm\" -> 0 (0: the nominal length of the RICH), \"Samples\" -> 1000, \"Seed\" -> 20261215, \
\"EnergyStepEV\" -> 0.005, \"Verbose\" -> False (True: calcRICHYield prints and writes its files as usual).";
RICHSimYieldSensors::usage = "RICHSimYieldSensors lists the sensors that rich`calcDetectedPhotons knows, which \
RICHSimYield accepts.";

RICHSimYield::rich = "The RICH must be 1 or 2; got `1`.";
RICHSimYield::sensor = "Unknown sensor `1`; known sensors: `2`.";
RICHSimYield::opt = "Option `1` must be `2`; got `3`.";
RICHSimYield::fail = "rich`calcRICHYield did not return its `1` results for `2`; got `3`.";
RICHSimYield::pderange = "The PDE data of sensor `1` cover `2` eV, less than the energy range `3` eV: outside the \
data the PDE is extrapolated, as in calcRICHYield.";

Begin["`Private`"];

(* the sensors of the If chain of rich`calcDetectedPhotons (src/RICH.wl): with another name, calcDetectedPhotons
   would keep the PDE data of its previous call. tests/SimTests.wlt checks that each one is in that chain. *)
RICHSimYieldSensors = {"MAPMT22", "MAPMT22s", "MAPMT22l", "MAPMTOLD22", "LAPPDTM", "SIPMFBK", "MPPCHPK",
  "TB2021A", "UV", "BS", "UVSE", "BSSE", "ZERO"};

Options[RICHSimYield] = {"WavelengthRangeNm" -> {200, 700}, "RadiatorLengthMm" -> 0, "Samples" -> 1000,
  "Seed" -> 20261215, "EnergyStepEV" -> 0.005, "Verbose" -> False};

positiveNumberQ[x_] := NumericQ[x] && TrueQ[Im[x] == 0 && x > 0];

(* the first option that is not valid, as {name, what it must be, value}; None when all are valid *)
optionProblem[range_, length_, samples_, seed_, step_] := Which[
  ! MatchQ[range, {_?positiveNumberQ, _?positiveNumberQ}] || ! TrueQ[range[[1]] < range[[2]]],
    {"WavelengthRangeNm", "{lambda1, lambda2} in nm with 0 < lambda1 < lambda2", range},
  ! (NumericQ[length] && TrueQ[Im[length] == 0 && length >= 0]),
    {"RadiatorLengthMm", "a length >= 0 in mm (0: the nominal length of the RICH)", length},
  ! (IntegerQ[samples] && samples >= 10), {"Samples", "an integer >= 10", samples},
  ! IntegerQ[seed], {"Seed", "an integer", seed},
  ! positiveNumberQ[step], {"EnergyStepEV", "a positive number (eV)", step},
  True, None
];

(* no output and no files: Print, Export and Echo do nothing (as in tests/RegressionHelpers.wl) *)
SetAttributes[quietly, HoldAll];
quietly[expr_] := Block[{Print = Null &, Export = (#1 &), Echo = (#1 &), EchoTiming = Function[Null, #1, HoldAll]},
  expr];

(* end points exactly eMin and eMax, as minEne and maxEne of calcDetectedPhotons *)
energyGrid[eMin_, eMax_, step_] := Module[{n = Max[2, Ceiling[(eMax - eMin)/step]]},
  Join[eMin + (eMax - eMin) Range[0, n - 1]/n, {eMax}]
];

RICHSimYield[radiator_String, iRICH_, sensor_String, OptionsPattern[]] := Module[
  {range, length, samples, seed, step, verbose, problem, res, names, results, hc, eMin, eMax, grid, pdeData,
   pdeRange, pde, refl, detected, factorNames},
  {range, length, samples, seed, step, verbose} = OptionValue[{"WavelengthRangeNm", "RadiatorLengthMm",
    "Samples", "Seed", "EnergyStepEV", "Verbose"}];
  (* every check before the call of calcRICHYield, which takes 25-40 s; gas radiators only *)
  If[RICHSimGasMedium[radiator] === $Failed, Return[$Failed]];
  If[! MemberQ[{1, 2}, iRICH], Message[RICHSimYield::rich, iRICH]; Return[$Failed]];
  If[! MemberQ[RICHSimYieldSensors, sensor],
    Message[RICHSimYield::sensor, sensor, RICHSimYieldSensors]; Return[$Failed]];
  problem = optionProblem[range, length, samples, seed, step];
  If[problem =!= None, Message[RICHSimYield::opt, Sequence @@ problem]; Return[$Failed]];

  res = BlockRandom[
    SeedRandom[seed];
    If[TrueQ[verbose],
      rich`calcRICHYield[radiator, range[[1]], range[[2]], iRICH, sensor, length, samples, False],
      quietly[rich`calcRICHYield[radiator, range[[1]], range[[2]], iRICH, sensor, length, samples, False]]
    ]
  ];
  (* detectorResultsNames is set by the call: its last part names the efficiency factors of this sensor *)
  names = rich`detectorResultsNames;
  If[! ListQ[res] || ! ListQ[names] || Length[res] =!= Length[names],
    Message[RICHSimYield::fail, Length[names], {radiator, iRICH, sensor}, Short[res]]; Return[$Failed]];
  results = AssociationThread[names, If[InexactNumberQ[#], N[#], #] & /@ res];

  (* the tables are read now, while the functions of calcRICHYield still hold this configuration *)
  hc = N[inputDataForRICH`theConstantWavLenFromToEnergy];
  {eMin, eMax} = hc/Reverse[N[range]];
  grid = energyGrid[eMin, eMax, N[step]];
  pdeData = N[rich`pdeEffEnergyData];
  pdeRange = MinMax[pdeData[[All, 1]]];
  If[pdeRange[[1]] > eMin (1 + 10^-12) || pdeRange[[2]] < eMax (1 - 10^-12),
    Message[RICHSimYield::pderange, sensor, pdeRange, {eMin, eMax}]];
  (* the interpolation of calcDetectedPhotons (default order), clipped at 0 as there *)
  pde = Max[0, #] & /@ Quiet[Interpolation[pdeData][grid], InterpolatingFunction::dmval];
  refl = N[inputDataForRICH`averageMirrorReflectivityFunctionEnergy /@ grid];
  (* the detected spectrum of calcRICHYield itself; at eMin its window (UnitBox) gives 0 by rounding *)
  detected = N[rich`fE /@ grid];
  factorNames = First[rich`allTheEfficiencies[sensor]];

  <|
    "Configuration" -> <|"Radiator" -> radiator, "RICH" -> iRICH, "Sensor" -> sensor,
      "WavelengthRangeNm" -> range, "EnergyRangeEV" -> {eMin, eMax},
      "RadiatorLengthMm" -> results["used radiator path length"], "Samples" -> samples, "Seed" -> seed,
      "CherenkovTag" -> results["CherenkovTAG"], "Source" -> "rich`calcRICHYield (src/RICH.wl)"|>,
    "Results" -> results,
    "EnergyGridEV" -> grid,
    "PDE" -> pde,
    "MirrorReflectivity" -> refl,
    "DetectedSpectrumPerMeter" -> detected,
    "EfficiencyFactors" -> KeyTake[results, factorNames],
    "FixedEfficiency" -> results["thisTotEff"],
    "CherenkovConstantPerMeterPerEV" -> N[inputDataForRICH`theChrYieldConstant]
  |>
];

End[];

EndPackage[];
