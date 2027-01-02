(* ::Package:: *)

(* BaseTests.wlt -- general functions of base.wl, statDataAnal.wl and inputDataForRICH.wl (2027-01-02): the rounding of the final
   results (roundFinal) and the functions corrected on that day (docs/TODO.md, rows 51 and 52). A few seconds, no Optica. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "RegressionHelpers.wl"}]];
RICHRegression`LoadProjectForTests[];

(* ===== roundFinal: 5 significant digits, not 5 decimals ===== *)

VerificationTest[
  base`roundFinal[{183.69936443395068, 0.0123456789, 1.23456789*^12, -51.23456, 5.*^-7, 0.000022499999, 99999.6}],
  {183.7, 0.012346, 1.2346*^12, -51.235, 5.*^-7, 0.0000225, 100000.},
  TestID -> "roundFinal-5-significant-digits"
]

(* no noise in the last digits: 29.9, not 29.900000000000002. InputForm shows all the digits *)
VerificationTest[
  ToString[base`roundFinal[{0.6900000000000001, 29.900000000000002, 2.8000000000000003}], InputForm],
  "{0.69, 29.9, 2.8}",
  TestID -> "roundFinal-no-float-noise"
]

(* fixed steps: 0.1 mm, 0.01 mrad, 7 decimals for a refractive index *)
VerificationTest[
  {base`roundFinal[1825.0412, 0.1], base`roundFinal[{51.2345, 0.138}, 0.01], base`roundFinal[1.00131029839, 10^-7]},
  {1825., {51.23, 0.14}, 1.0013103},
  TestID -> "roundFinal-fixed-step"
]

(* integers, zero, text and symbols stay; a quantity keeps its unit; the result is an ordinary real number also from a number with 23 digits *)
VerificationTest[
  {base`roundFinal[{12, 0, 0., "N/A", someSymbol}], base`roundFinal[Quantity[1825.0412, "Millimeters"], 0.1], Precision[base`roundFinal[N[Pi, 23]]]},
  {{12, 0, 0., "N/A", someSymbol}, Quantity[1825., "Millimeters"], MachinePrecision},
  TestID -> "roundFinal-other-values"
]

(* ===== corrected functions ===== *)

(* logical values, not the texts "True" and "False" *)
VerificationTest[
  Block[{Print = Null &}, {base`checkEqualRealNumbers[1., 1. + 1.*^-16], base`checkEqualRealNumbers[1., 1.1], base`checkEqualRealNumbers[0., 1.*^-7, 1.*^-6/$MachineEpsilon]}],
  {True, False, True},
  TestID -> "checkEqualRealNumbers-logical"
]

(* always four elements: {values, number of values, all the values, rows} *)
VerificationTest[
  Block[{Print = Null &}, {base`vLookup[2, {{1, 10}, {2, 20}}, 1, 1], base`vLookup[7, {{1, 10}, {2, 20}}, 1, 1]}],
  {{{20}, 1, {20}, {2}}, {{"n/a"}, 0, {}, {}}},
  TestID -> "vLookup-four-elements"
]

(* the options of displayHistoStats: number of bootstrap samples; the same seed gives the same errors; without a seed the sequence of the random numbers is not reset *)
baseTestsData = BlockRandom[RandomVariate[NormalDistribution[5, 1], 300], RandomSeeding -> 1];
baseTestsErrors[opts___] := Module[{errors = {}},
   Block[{Print = Function[If[MemberQ[{##}, s_String /; StringContainsQ[s, "Bootstrap median"]], AppendTo[errors, Last[{##}]]]]},
     statDataAnal`displayHistoStats[baseTestsData, 10, "Probability", opts]]; errors];
baseTestsSamples[opts___] := Module[{n = 0},
   Block[{Print = Null &, statDataAnal`bootstrap = Function[{data, samples, function}, n = samples; {1., 1.}]},
     statDataAnal`displayHistoStats[baseTestsData, 10, "Probability", opts]]; n];
VerificationTest[
  {baseTestsSamples[], baseTestsSamples["BootstrapSamples" -> 200],
   baseTestsErrors["BootstrapSamples" -> 50, "RandomSeed" -> 7] === baseTestsErrors["BootstrapSamples" -> 50, "RandomSeed" -> 7],
   (SeedRandom[3]; baseTestsSamples[]; RandomReal[]) === (SeedRandom[3]; RandomReal[])},
  {1000, 200, True, True},
  TestID -> "displayHistoStats-options"
]

(* dry air, Ciddor 1996: n-1 = 2.7714*10^-4 at 589.3 nm, 15 degrees Centigrade, 1013.25 mbar; here at the temperature of the cavern.
   Light is slower than c in air, and the group velocity is smaller than the phase velocity *)
VerificationTest[
  {inputDataForRICH`nRefrAir[589.3] - 1, inputDataForRICH`vpAir[400.] inputDataForRICH`nRefrAir[400.], inputDataForRICH`vgAir[400.] < inputDataForRICH`vpAir[400.] < 1},
  {2.7714*^-4*288.15/inputDataForRICH`referenceCavernTemp, 1, True},
  SameTest -> (Abs[#1[[1]]/#2[[1]] - 1] < 1.*^-4 && Abs[#1[[2]] - 1] < 1.*^-12 && #1[[3]] === #2[[3]] &),
  TestID -> "air-refractive-index"
]

(* 2027-01-02: interpolateInRange: inside the range the table itself, outside the value at the nearest end, and no message
   (a message not expected makes a test fail) *)
VerificationTest[
  Module[{table, inside, below, above},
    table = Interpolation[{{1, 10.}, {2, 20.}, {3, 30.}, {4, 45.}}];
    inside = base`interpolateInRange[table, 2.5] == table[2.5];
    below = base`interpolateInRange[table, 0.2];
    above = base`interpolateInRange[table, 7];
    {inside, below, above}
  ],
  {True, 10., 45.},
  TestID -> "interpolateInRange"
]
