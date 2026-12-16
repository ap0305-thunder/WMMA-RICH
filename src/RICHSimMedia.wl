(* ::Package:: *)
(* RICHSimMedia.wl -- media of the RICH simulation (docs/SIMULATION_PLAN.md, Phase 0 item 1). Created 2026-12-16.

   The refractive index of a gas radiator is a constant of the experiment. RICHSimGasMedium fixes it once, from
   the gas, its pressure and its temperature, by evaluating the formula of inputDataForRICH.wl (nRefrC4F10, ...)
   at that p and T, and returns it as functions that read no global. A later calcRICHYield, which resets the
   global p and T (theRealGasPresMbar, theRealGasTempKelv) from its radiator name, does not change them.
   inputDataForRICH.wl is not changed.

   Units: photon energy E in eV (the spectral variable of the simulation), vacuum wavelength in nm, pressure in
   mbar, temperature in K. Machine precision (the formulas of inputDataForRICH.wl use 23 digits).
   Load with LoadRICHCase["sim"], or Get this file after LoadRICHCase["RICH"]. Written directly as .wl (no
   native copy, as ARCBarrel.wl). No Print at load. Tests: tests/SimTests.wlt. *)

BeginPackage["RICHSimMedia`", {"inputDataForRICH`"}];

RICHSimGasMedium::usage = "RICHSimGasMedium[gas, pMbar, tempK] returns a gas radiator as an Association, with its \
refractive index fixed at the pressure pMbar (mbar) and the temperature tempK (K): \"RefractiveIndex\" and \
\"GroupIndex\" are functions of the photon energy E (eV), \"RefractiveIndexOfWavelength\" a function of the vacuum \
wavelength (nm); they read no global and accept lists. RICHSimGasMedium[\"C4F10-980-293\"] takes the radiator names \
of calcRICHYield; a name without p and T (\"C4F10\") takes the cavern reference p and T, as calcRICHYield does. \
Gases: RICHSimGases.";
RICHSimGases::usage = "RICHSimGases lists the gases RICHSimGasMedium accepts, named as in calcRICHYield \
(C1F04 = CF4, C1O02 = CO2, C2F06 = C2F6).";

RICHSimGasMedium::gas = "Unknown gas `1`; known gases: `2`.";
RICHSimGasMedium::name = "Radiator name `1` is neither a gas nor gas-pMbar-tempK (e.g. C4F10-980-293).";
RICHSimGasMedium::pt = "Pressure and temperature must be positive numbers (mbar, K); got `1` and `2`.";
RICHSimGasMedium::formula = "The index of `1` still depends on `2` after fixing p and T.";

Begin["`Private`"];

(* formula of inputDataForRICH.wl for each gas; n - 1 scales with the global p and T through theFullCf *)
gasFormula = <|
  "C4F10" -> inputDataForRICH`nRefrC4F10,
  "C1F04" -> inputDataForRICH`nRefrC1F04,
  "C2F06" -> inputDataForRICH`nRefrC2F06,
  "He" -> inputDataForRICH`nRefrHe,
  "Ne" -> inputDataForRICH`nRefrNe,
  (* CO2: nRefrC1O02 is defined with Set when inputDataForRICH.wl loads, so it keeps the p and T of that moment;
     nRefrC1O02All is the same formula read at evaluation time, used here with the same two Sellmeier terms *)
  "C1O02" -> inputDataForRICH`nRefrC1O02All
|>;
RICHSimGases = Keys[gasFormula];

(* photon energy (eV) times vacuum wavelength (nm), the constant of inputDataForRICH.wl *)
hcEVnm := N[inputDataForRICH`theConstantWavLenFromToEnergy];

(* n(lambda) of a gas at fixed p and T, as an expression in the symbol lam *)
fixedIndexExpression[gas_String, pMbar_, tempK_, lam_Symbol] := Block[
  {inputDataForRICH`theRealGasPresMbar = pMbar, inputDataForRICH`theRealGasTempKelv = tempK,
   inputDataForRICH`Private`w = {1, 1, 0, 0, 0}},
  N[gasFormula[gas][lam]]];

otherSymbols[expr_, lam_Symbol] := DeleteCases[
  Union @ Cases[expr, s_Symbol /; Context[s] =!= "System`", {0, Infinity}, Heads -> True], lam];

positiveNumberQ[x_] := NumericQ[x] && TrueQ[Im[x] == 0 && x > 0];

RICHSimGasMedium[gas_String, pMbar_, tempK_] := Module[{lam, nExpr, gExpr, others, hc},
  If[! KeyExistsQ[gasFormula, gas], Message[RICHSimGasMedium::gas, gas, RICHSimGases]; Return[$Failed]];
  If[! (positiveNumberQ[pMbar] && positiveNumberQ[tempK]),
    Message[RICHSimGasMedium::pt, pMbar, tempK]; Return[$Failed]];
  nExpr = fixedIndexExpression[gas, N[pMbar], N[tempK], lam];
  others = otherSymbols[nExpr, lam];
  If[others =!= {}, Message[RICHSimGasMedium::formula, gas, others]; Return[$Failed]];
  (* group index n_g = n - lambda dn/dlambda (= 1/vg in units of c) *)
  gExpr = nExpr - lam D[nExpr, lam];
  hc = hcEVnm;
  <|
    "Gas" -> gas,
    "PressureMbar" -> N[pMbar],
    "TemperatureK" -> N[tempK],
    "Formula" -> "inputDataForRICH`" <> SymbolName[gasFormula[gas]] <> " at fixed p, T",
    "RefractiveIndex" -> Function[Evaluate[nExpr /. lam -> hc/#]],
    "GroupIndex" -> Function[Evaluate[gExpr /. lam -> hc/#]],
    "RefractiveIndexOfWavelength" -> Function[Evaluate[nExpr /. lam -> #]]
  |>
];

RICHSimGasMedium[radiator_String] := Module[{parts = StringSplit[radiator, "-"]},
  Which[
    Length[parts] == 1,
      RICHSimGasMedium[parts[[1]], inputDataForRICH`referenceCavernPres, inputDataForRICH`referenceCavernTemp],
    Length[parts] == 3 && AllTrue[Rest[parts], StringMatchQ[#, NumberString] &],
      RICHSimGasMedium[parts[[1]], ToExpression[parts[[2]]], ToExpression[parts[[3]]]],
    True,
      Message[RICHSimGasMedium::name, radiator]; $Failed]
];

End[];
EndPackage[];
