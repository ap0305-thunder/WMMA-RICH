(* ::Package:: *)

(* CalculatorFormulas.wl -- 2026-11-27, names revised, signal factor fixed and all experiment tags added 2026-11-28
   The formulas of calculator.nb (doSetExperiment, doCalcExperiment,
   doCalcSignificance, sbnScan, momentumThresholdFromScan) and of the
   photon yield (calcRICHYield), one function per formula, plus their global,
   parametrized form and the low-momentum terms. Equation numbers refer to the
   report docs/calculator-formulas/calculator-formulas.pdf.

   Plain numbers, no Quantity: lengths in mm, times in ns, rates in
   1/(mm^2 ns), angles in rad, masses and momenta in GeV (c = 1).
   No other project package is needed.

   Usage:
     Get[FileNameJoin[{"<project>", "tools", "calculator-formulas", "CalculatorFormulas.wl"}]];
     model = experimentModel[$activeExperiments["R1L-upg2"]];        (* or $allExperiments[tag] for any of the 43 tags *)
     model["asimovSignificanceAtMomentum"][10., $particleMasses["Kao"]]   (* Z5 of a 10 GeV/c kaon *)
     thresholdMomentumExact[model, $particleMasses["Kao"]]              (* kaon threshold at Z5 = 5 *)
*)

BeginPackage["CalculatorFormulas`"];

(* clear earlier definitions, so that the package can be re-loaded after changes *)
Unprotect["CalculatorFormulas`*"];
ClearAll["CalculatorFormulas`*", "CalculatorFormulas`Private`*"];

$bunchCrossingTime::usage = "$bunchCrossingTime: 25 ns (theTimeBinBCORef).";
$particleMasses::usage = "$particleMasses: pion, kaon, proton masses in GeV (\"Pio\", \"Kao\", \"Pro\").";

(* 3. inputs and reference values *)
singlePhotonResolution::usage = "singlePhotonResolution[{chromaticSigma, focusingSigma, pixelSigma}]: total single-photon resolution, sum in quadrature. Eq. (3.1).";
pixelResolution::usage = "pixelResolution[pixelSize, focalLength]: pixel contribution pixelSize/(focalLength Sqrt[12]). Eq. (3.2).";
ringResolution::usage = "ringResolution[singlePhotonSigma, photonsPerRing]: ring-angle resolution. Eq. (3.3).";
trueOccupancy::usage = "trueOccupancy[apparentOccupancy]: true mean hits per pixel of a binary pixel, -Log[1-o]. Eq. (3.4).";
apparentOccupancy::usage = "apparentOccupancy[trueHitsPerPixel]: apparent occupancy 1-Exp[-mu] of a binary pixel. Eq. (3.4).";
backgroundRateReference::usage = "backgroundRateReference[apparentOccupancyRef, pixelSizeRef]: reference physics-background rate per unit area. Eq. (3.5).";

(* 4.1 doSetExperiment *)
physicsBackgroundRate::usage = "physicsBackgroundRate[backgroundRateRef, luminosityFactor, focalLengthRef, focalLength]: physics-background rate of the experiment. Eq. (4.1).";
darkCountRate::usage = "darkCountRate[darkCountRateRef, darkCountFactor]: dark-count rate of the experiment. Eq. (4.2).";
cherenkovAngleAsymptotic::usage = "cherenkovAngleAsymptotic[refractiveIndex]: Cherenkov angle at beta = 1. Eq. (4.3).";
cherenkovThresholdGamma::usage = "cherenkovThresholdGamma[refractiveIndex]: Lorentz factor at the Cherenkov threshold. Eq. (4.3).";
pixelAngularSize::usage = "pixelAngularSize[pixelSize, focalLength]: angular pixel size. Eq. (4.3).";

(* 4.2 doCalcExperiment *)
signalInsideBand::usage = "signalInsideBand[photonsPerRing, bandHalfWidthFactor]: photons inside the search band +-k sigma1 at beta = 1. Eq. (4.4).";
ringRadius::usage = "ringRadius[focalLength, cherenkovAngle]: ring radius on the detector plane. Eq. (4.5).";
searchBandWidth::usage = "searchBandWidth[bandHalfWidthFactor, singlePhotonSigma]: full angular width of the search band. Eq. (4.5).";
searchBandArea::usage = "searchBandArea[meanRadius, fullWidth]: area of the band (annulus, or disc if meanRadius < fullWidth/2). Eq. (4.6).";
trueCountsPerPixel::usage = "trueCountsPerPixel[backgroundRate, darkNoiseRate, pixelSize, timeGate, timingRejectionFactor]: true background and dark counts per pixel, in the bunch crossing and in the time gate. Eq. (4.7).";
trueCountsInBand::usage = "trueCountsInBand[backgroundRate, darkNoiseRate, bandArea, timeGate, timingRejectionFactor]: {background, dark counts} in the search band. Eq. (4.8).";
separationMomentumLimit::usage = "separationMomentumLimit[lighterMass, heavierMass, refractiveIndex, ringSigma, cherenkovAngle, numberOfSigmas:5]: momentum up to which the two masses are separated by numberOfSigmas ring resolutions (code form, n^2). Eq. (4.9).";

(* 4.3 doCalcSignificance *)
betaFromGamma::usage = "betaFromGamma[lorentzGamma]. Eq. (4.10).";
cherenkovAngleAtGamma::usage = "cherenkovAngleAtGamma[lorentzGamma, refractiveIndex]: Cherenkov angle (0 below threshold). Eq. (4.10).";
relPhotonYield::usage = "relPhotonYield[lorentzGamma, refractiveIndex]: photon yield relative to beta = 1, Sin[theta]^2/Sin[thetaInf]^2. Eq. (4.10).";
signalInsideBandAtGamma::usage = "signalInsideBandAtGamma[lorentzGamma, refractiveIndex, photonsPerRing, bandHalfWidthFactor]: signal photons in the band. The band follows sigma1(gamma), so the fraction inside it is Erf[k/Sqrt[2]] at any gamma (calculator.nb had Erf[r k/Sqrt[2]] until 2026-11-28). Eq. (4.11).";
searchBandAreaAtGamma::usage = "searchBandAreaAtGamma[lorentzGamma, refractiveIndex, focalLength, bandWidth, resolutionRatio:1]: band area at gamma. Eq. (4.11).";
asimovSignificance::usage = "asimovSignificance[signal, background]: Asimov discovery significance Z5. Eq. (4.13).";
allSignificances::usage = "allSignificances[signal, background]: <|\"Z1\"..\"Z6\"|> of doCalcSignificance (sbn1..sbn6). Eq. (4.13).";

(* 4.4 scans *)
gammaFromRelPhotonYield::usage = "gammaFromRelPhotonYield[relativeYield, refractiveIndex]: Lorentz factor at which the relative photon yield takes the given value. Eq. (4.14).";
scanGammaValues::usage = "scanGammaValues[refractiveIndex, numberOfSteps:37, maxLorentzGamma:9999999.]: gamma values of theListOfGammas (relative yield j/numberOfSteps, rounded to 0.1) plus maxLorentzGamma. Eq. (4.14).";
scanMomentumValues::usage = "scanMomentumValues[mass, refractiveIndex]: momenta of the scan points for one mass. Eq. (4.14).";

(* 5. photon yield *)
$cherenkovYieldConstant::usage = "$cherenkovYieldConstant: alpha/(hbar c) = 370 per cm per eV, in 1/(mm eV) (theChrYieldConstant = 37000 per m per eV).";
photonYieldDensity::usage = "photonYieldDensity[photonEnergy, refractiveIndexOfEnergy, detectionEfficiencyOfEnergy, mirrorReflectivityOfEnergy, constantEfficiency]: photons per mm per eV (beta = 1). Eq. (5.1).";
detectedPhotonYield::usage = "detectedPhotonYield[refractiveIndexOfEnergy, detectionEfficiencyOfEnergy, mirrorReflectivityOfEnergy, constantEfficiency, {minEnergy, maxEnergy}, radiatorLength]: detected photons per ring. Eq. (5.2).";

(* 6. global form *)
cherenkovThresholdMomentum::usage = "cherenkovThresholdMomentum[mass, refractiveIndex]: m/Sqrt[n^2-1]. Eq. (6.1).";
sineRatioFromMomentum::usage = "sineRatioFromMomentum[momentum, mass, refractiveIndex]: u = Sin[theta(p)]/Sin[thetaInf] = Sqrt[1 - pThr^2/p^2]. Eq. (6.1).";
totalBackgroundInBandAsymptotic::usage = "totalBackgroundInBandAsymptotic[parameters]: background plus dark counts in the band at beta = 1, closed form. Eq. (6.3).";
asimovSignificanceFromSineRatio::usage = "asimovSignificanceFromSineRatio[sineRatio, signalAsymptotic, backgroundAsymptotic]: Z5 as a function of u (background taken proportional to u). Eq. (6.5).";
sineRatioAtTargetSignificance::usage = "sineRatioAtTargetSignificance[signalAsymptotic, backgroundAsymptotic, targetSignificance:5]: root u* of Z5(u) = target, or Missing if Z5(u=1) < target. Eq. (6.6).";
thresholdMomentumFromSineRatio::usage = "thresholdMomentumFromSineRatio[mass, refractiveIndex, sineRatio]: pThr/Sqrt[1-u^2]. Eq. (6.6).";

(* 7.1 chromatic option *)
singlePhotonResolutionAtGamma::usage = "singlePhotonResolutionAtGamma[lorentzGamma, {chromaticSigma, focusingSigma, pixelSigma}, chromaticTermRatio]: single-photon resolution with the chromatic term scaled by chromaticTermRatio[gamma]. Eq. (7.1).";
chromaticResolutionRatio::usage = "chromaticResolutionRatio[lorentzGamma, singlePhotonSigmas, chromaticTermRatio, maxLorentzGamma:9999999.]: r(gamma) = sigma1(gamma)/sigma1(maxLorentzGamma). Eq. (7.1).";

(* 7.2 low momentum: magnetic field and multiple scattering (not in calculator.nb) *)
magneticBendingAngle::usage = "magneticBendingAngle[fieldPerpendicularTesla, radiatorLengthMeters, momentum]: track bending angle (rad) over the radiator. Eq. (7.2).";
curvatureResolution::usage = "curvatureResolution[fieldPerpendicularTesla, radiatorLengthMeters, momentum]: per-photon Cherenkov-angle error from the track curvature, ring-averaged, mean direction as reference. Eq. (7.3).";
multipleScatteringAngle::usage = "multipleScatteringAngle[momentum, thicknessInRadiationLengths, mass:m_pi]: projected multiple-scattering angle (rad), Highland formula, charge 1. Eq. (7.4).";
multipleScatteringResolution::usage = "multipleScatteringResolution[momentum, thicknessInRadiationLengths, mass:m_pi]: per-photon Cherenkov-angle error from scattering inside the radiator, mean direction as reference. Eq. (7.5).";
singlePhotonResolutionFull::usage = "singlePhotonResolutionFull[{chromaticSigma, focusingSigma, pixelSigma}, curvatureSigma, scatteringSigma, chromaticRatio:1]: single-photon resolution with all terms. Eq. (7.6).";
ringResolutionFull::usage = "ringResolutionFull[singlePhotonSigma, photonsPerRing, trackDirectionSigma, meanCosAzimuth:0, meanSinAzimuth:0]: ring resolution with the track-direction error (per projected plane). On a complete ring its first-order effect averages out and it adds trackDirectionSigma^2/photonsPerRing; the mean Cos and Sin of the azimuths of the detected photons give the coherent term of an incomplete ring. Eq. (7.6).";
searchBandHalfWidthFull::usage = "searchBandHalfWidthFull[bandHalfWidthFactor, singlePhotonSigma, trackDirectionSigma]: half-width of the search band around the ring predicted from the track. Eq. (7.6).";

(* assembled model and thresholds *)
experimentModel::usage = "experimentModel[parameters]: all quantities of one experiment; parameters as in $activeExperiments. Keys \"signalInsideBand\", \"backgroundInBand\", \"darkCountsInBand\", \"totalBackgroundInBand\", \"searchBandArea\", ... and the functions \"signalAtMomentum\", \"totalBackgroundAtMomentum\", \"asimovSignificanceAtMomentum\" of (momentum, mass).";
thresholdMomentumExact::usage = "thresholdMomentumExact[model, mass, targetSignificance:5]: momentum where Z5 reaches the target (exact root).";
thresholdMomentumScan::usage = "thresholdMomentumScan[model, mass, targetSignificance:5]: same, with the 37-point scan and cubic interpolation of calculator.nb.";
$allExperiments::usage = "$allExperiments: inputs of all 43 experiment tags of calculator.nb (experimentTable; experimentSwitchCasesHeld until 2026-12-01), also those not computed by the notebook; keys as for experimentModel, plus \"sensor\" and \"occupancyCase\" (L/H).";
$activeExperimentTags::usage = "$activeExperimentTags: the five tags computed by calculator.nb (experimentTags).";
$activeExperiments::usage = "$activeExperiments: inputs of the five active experiment tags of calculator.nb (KeyTake[$allExperiments, $activeExperimentTags]).";

Begin["`Private`"];

$bunchCrossingTime = 25.;
$particleMasses = <|"Pio" -> 0.13957039, "Kao" -> 0.493677, "Pro" -> 0.93827208816|>;

(* ---------- 3. inputs and reference values ---------- *)
(* Eq. (3.1) *)
singlePhotonResolution[singlePhotonSigmas_List] := Sqrt[Total[singlePhotonSigmas^2]];
(* Eq. (3.2) *)
pixelResolution[pixelSize_, focalLength_] := pixelSize/(focalLength Sqrt[12]);
(* Eq. (3.3) *)
ringResolution[singlePhotonSigma_, photonsPerRing_] :=
  singlePhotonSigma/Sqrt[photonsPerRing];
(* Eq. (3.4) *)
trueOccupancy[apparentOcc_] := -Log[1 - apparentOcc];
(* Eq. (3.4) *)
apparentOccupancy[trueHitsPerPixel_] := 1 - Exp[-trueHitsPerPixel];
(* Eq. (3.5) *)
backgroundRateReference[apparentOccupancyRef_, pixelSizeRef_] :=
  trueOccupancy[apparentOccupancyRef]/(pixelSizeRef^2 $bunchCrossingTime);

(* ---------- 4.1 doSetExperiment ---------- *)
(* Eq. (4.1) *)
physicsBackgroundRate[backgroundRateRef_, luminosityFactor_, focalLengthRef_,
   focalLength_] :=
  luminosityFactor (focalLengthRef/focalLength)^2 backgroundRateRef;
(* Eq. (4.2) *)
darkCountRate[darkCountRateRef_, darkCountFactor_] := darkCountFactor darkCountRateRef;
(* Eq. (4.3) *)
cherenkovAngleAsymptotic[refractiveIndex_] := ArcCos[1/refractiveIndex];
(* Eq. (4.3) *)
cherenkovThresholdGamma[refractiveIndex_] := refractiveIndex/Sqrt[refractiveIndex^2 - 1];
(* Eq. (4.3) *)
pixelAngularSize[pixelSize_, focalLength_] := pixelSize/focalLength;

(* ---------- 4.2 doCalcExperiment ---------- *)
(* Eq. (4.4) *)
signalInsideBand[photonsPerRing_, bandHalfWidthFactor_] :=
  photonsPerRing Erf[bandHalfWidthFactor/Sqrt[2]];
(* Eq. (4.5) *)
ringRadius[focalLength_, cherenkovAngle_] := focalLength cherenkovAngle;
(* Eq. (4.5) *)
searchBandWidth[bandHalfWidthFactor_, singlePhotonSigma_] :=
  2 bandHalfWidthFactor singlePhotonSigma;
(* Eq. (4.6) *)
searchBandArea[meanRadius_, fullWidth_] := If[meanRadius > fullWidth/2,
  2 Pi meanRadius fullWidth, Pi (meanRadius + fullWidth/2)^2];
(* Eq. (4.7) *)
trueCountsPerPixel[backgroundRate_, darkNoiseRate_, pixelSize_, timeGate_,
   timingRejectionFactor_] := <|
  "backgroundPerPixelInBunchCrossing" -> backgroundRate pixelSize^2 $bunchCrossingTime,
  "darkCountsPerPixelInBunchCrossing" -> darkNoiseRate pixelSize^2 $bunchCrossingTime,
  "backgroundPerPixelInGate" ->
    backgroundRate pixelSize^2 $bunchCrossingTime/timingRejectionFactor,
  "darkCountsPerPixelInGate" -> darkNoiseRate pixelSize^2 timeGate|>;
(* Eq. (4.8) *)
trueCountsInBand[backgroundRate_, darkNoiseRate_, bandArea_, timeGate_,
   timingRejectionFactor_] :=
  {backgroundRate bandArea $bunchCrossingTime/timingRejectionFactor,
   darkNoiseRate bandArea timeGate};
(* Eq. (4.9) *)
separationMomentumLimit[lighterMass_, heavierMass_, refractiveIndex_, ringSigma_,
   cherenkovAngle_, numberOfSigmas_: 5] :=
  Sqrt[Abs[heavierMass - lighterMass] (lighterMass + heavierMass)/2/
    (refractiveIndex^2 numberOfSigmas ringSigma cherenkovAngle)];

(* ---------- 4.3 doCalcSignificance ---------- *)
(* Eq. (4.10) *)
betaFromGamma[lorentzGamma_] := Sqrt[1 - 1/lorentzGamma^2];
(* Eq. (4.10) *)
cherenkovAngleAtGamma[lorentzGamma_, refractiveIndex_] :=
  With[{beta = betaFromGamma[lorentzGamma]},
   If[refractiveIndex beta > 1, ArcCos[1/(refractiveIndex beta)], 0]];
(* Eq. (4.10) *)
relPhotonYield[lorentzGamma_, refractiveIndex_] :=
  With[{beta = betaFromGamma[lorentzGamma]},
   If[refractiveIndex beta > 1,
    (1 - 1/(refractiveIndex^2 beta^2))/(1 - 1/refractiveIndex^2), 0]];
(* Eq. (4.11) *)
signalInsideBandAtGamma[lorentzGamma_, refractiveIndex_, photonsPerRing_,
   bandHalfWidthFactor_] :=
  photonsPerRing relPhotonYield[lorentzGamma, refractiveIndex] Erf[bandHalfWidthFactor/Sqrt[2]];
(* Eq. (4.11) *)
searchBandAreaAtGamma[lorentzGamma_, refractiveIndex_, focalLength_, bandWidth_,
   resolutionRatio_: 1] :=
  searchBandArea[focalLength cherenkovAngleAtGamma[lorentzGamma, refractiveIndex],
    resolutionRatio focalLength bandWidth];
(* Eq. (4.13) *)
asimovSignificance[signal_, background_] :=
  Sqrt[2 ((signal + background) Log[1 + signal/background] - signal)];
(* Eq. (4.13) *)
allSignificances[signal_, background_] := <|"Z1" -> signal/background,
  "Z2" -> signal/Sqrt[background], "Z3" -> signal/Sqrt[signal + background],
  "Z4" -> signal/Sqrt[signal + background], "Z5" -> asimovSignificance[signal, background],
  "Z6" -> signal^2/(signal + background)^(3/2)|>;

(* ---------- 4.4 scans ---------- *)
(* Eq. (4.14) *)
gammaFromRelPhotonYield[relativeYield_, refractiveIndex_] :=
  Sqrt[(refractiveIndex^2 - relativeYield (refractiveIndex^2 - 1))/
    ((1 - relativeYield) (refractiveIndex^2 - 1))];
(* Eq. (4.14) *)
scanGammaValues[refractiveIndex_, numberOfSteps_: 37, maxLorentzGamma_: 9999999.] :=
  Append[Table[Round[gammaFromRelPhotonYield[j/numberOfSteps, refractiveIndex], 0.1],
    {j, 1, numberOfSteps - 1}], maxLorentzGamma];
(* Eq. (4.14) *)
scanMomentumValues[mass_, refractiveIndex_] :=
  mass Sqrt[scanGammaValues[refractiveIndex]^2 - 1];

(* ---------- 5. photon yield ---------- *)
$cherenkovYieldConstant = 37.;  (* 1/(mm eV) *)
(* Eq. (5.1) *)
photonYieldDensity[photonEnergy_, refractiveIndexOfEnergy_, detectionEfficiencyOfEnergy_,
   mirrorReflectivityOfEnergy_, constantEfficiency_] :=
  $cherenkovYieldConstant constantEfficiency*
   Max[0, 1 - 1/refractiveIndexOfEnergy[photonEnergy]^2]*
   detectionEfficiencyOfEnergy[photonEnergy] mirrorReflectivityOfEnergy[photonEnergy]^2;
(* Eq. (5.2) *)
detectedPhotonYield[refractiveIndexOfEnergy_, detectionEfficiencyOfEnergy_,
   mirrorReflectivityOfEnergy_, constantEfficiency_, {minEnergy_, maxEnergy_},
   radiatorLength_] :=
  radiatorLength NIntegrate[photonYieldDensity[e, refractiveIndexOfEnergy,
     detectionEfficiencyOfEnergy, mirrorReflectivityOfEnergy, constantEfficiency],
    {e, minEnergy, maxEnergy}];

(* ---------- 6. global form ---------- *)
(* Eq. (6.1) *)
cherenkovThresholdMomentum[mass_, refractiveIndex_] := mass/Sqrt[refractiveIndex^2 - 1];
(* Eq. (6.1) *)
sineRatioFromMomentum[momentum_, mass_, refractiveIndex_] :=
  Sqrt[Max[0, 1 - cherenkovThresholdMomentum[mass, refractiveIndex]^2/momentum^2]];
(* Eq. (6.3) *)
totalBackgroundInBandAsymptotic[par_] := With[
  {singlePhotonSigma = singlePhotonResolution[par["singlePhotonSigmas"]],
   cherenkovAngle = cherenkovAngleAsymptotic[par["refractiveIndex"]],
   k = par["bandHalfWidthFactor"]},
  4 Pi k singlePhotonSigma cherenkovAngle (
    par["luminosityFactor"] (par["focalLengthRef"]/par["pixelSizeRef"])^2*
      trueOccupancy[par["apparentOccupancyRef"]]/par["timingRejectionFactor"]
    + par["darkCountFactor"] par["darkCountRateRef"] par["focalLength"]^2 par["timeGate"])];
(* Eq. (6.5) *)
asimovSignificanceFromSineRatio[sineRatio_, signalAsymptotic_, backgroundAsymptotic_] :=
  asimovSignificance[signalAsymptotic sineRatio^2, backgroundAsymptotic sineRatio];
(* Eq. (6.6) *)
sineRatioAtTargetSignificance[signalAsymptotic_, backgroundAsymptotic_,
   targetSignificance_: 5] :=
  Module[{u},
   If[asimovSignificance[signalAsymptotic, backgroundAsymptotic] < targetSignificance,
     Return[Missing["NoThreshold"]]];
   u /. FindRoot[
     asimovSignificanceFromSineRatio[u, signalAsymptotic, backgroundAsymptotic] ==
      targetSignificance, {u, 10^-6, 1}, Method -> "Brent"]];
(* Eq. (6.6) *)
thresholdMomentumFromSineRatio[mass_, refractiveIndex_, sineRatio_] :=
  cherenkovThresholdMomentum[mass, refractiveIndex]/Sqrt[1 - sineRatio^2];

(* ---------- 7.1 chromatic term ---------- *)
(* Eq. (7.1) *)
singlePhotonResolutionAtGamma[lorentzGamma_, {chromaticSigma_, focusingSigma_, pixelSigma_},
   chromaticTermRatio_] :=
  Sqrt[(chromaticTermRatio[lorentzGamma] chromaticSigma)^2 + focusingSigma^2 +
    pixelSigma^2];
(* Eq. (7.1) *)
(* 2027-01-02: normalised at gammaMax of the calculator (before, at gamma = 9999), as calculator.nb *)
chromaticResolutionRatio[lorentzGamma_, singlePhotonSigmas_List, chromaticTermRatio_, maxLorentzGamma_: 9999999.] :=
  singlePhotonResolutionAtGamma[lorentzGamma, singlePhotonSigmas, chromaticTermRatio]/
   singlePhotonResolutionAtGamma[maxLorentzGamma, singlePhotonSigmas, chromaticTermRatio];

(* ---------- 7.2 low momentum: magnetic field and multiple scattering ---------- *)
(* Eq. (7.2) *)
magneticBendingAngle[fieldPerpendicularTesla_, radiatorLengthMeters_, momentum_] :=
  0.2998 fieldPerpendicularTesla radiatorLengthMeters/momentum;
(* Eq. (7.3) *)
curvatureResolution[fieldPerpendicularTesla_, radiatorLengthMeters_, momentum_] :=
  magneticBendingAngle[fieldPerpendicularTesla, radiatorLengthMeters, momentum]/Sqrt[24];
(* Eq. (7.4) *)
multipleScatteringAngle[momentum_, thicknessInRadiationLengths_, mass_: 0.13957039] :=
  With[{beta = momentum/Sqrt[momentum^2 + mass^2]},
   0.0136/(beta momentum) Sqrt[thicknessInRadiationLengths]*
    (1 + 0.038 Log[thicknessInRadiationLengths/beta^2])];
(* Eq. (7.5) *)
multipleScatteringResolution[momentum_, thicknessInRadiationLengths_, mass_: 0.13957039] :=
  multipleScatteringAngle[momentum, thicknessInRadiationLengths, mass]/Sqrt[6];
(* Eq. (7.6) *)
singlePhotonResolutionFull[{chromaticSigma_, focusingSigma_, pixelSigma_}, curvatureSigma_,
   scatteringSigma_, chromaticRatio_: 1] :=
  Sqrt[(chromaticRatio chromaticSigma)^2 + focusingSigma^2 + pixelSigma^2 +
    curvatureSigma^2 + scatteringSigma^2];
(* Eq. (7.6) *)
ringResolutionFull[singlePhotonSigma_, photonsPerRing_, trackDirectionSigma_,
   meanCosAzimuth_: 0, meanSinAzimuth_: 0] :=
  Sqrt[(singlePhotonSigma^2 + trackDirectionSigma^2)/photonsPerRing +
    trackDirectionSigma^2 (meanCosAzimuth^2 + meanSinAzimuth^2)];
(* Eq. (7.6) *)
searchBandHalfWidthFull[bandHalfWidthFactor_, singlePhotonSigma_, trackDirectionSigma_] :=
  bandHalfWidthFactor Sqrt[singlePhotonSigma^2 + trackDirectionSigma^2];

(* ---------- assembled model (same chain as doCalcAllExperiment, r = 1) ---------- *)
experimentModel[par_Association] := Module[
  {refractiveIndex, focalLength, k, photonsPerRing, singlePhotonSigma, cherenkovAngle, bandWidth,
   bgRate, dcRate, bandArea, backgroundInBand, darkCountsInBand, signalAsymptotic, lorentzGamma},
  refractiveIndex = par["refractiveIndex"]; focalLength = par["focalLength"];
  k = par["bandHalfWidthFactor"]; photonsPerRing = par["photonsPerRing"];
  singlePhotonSigma = singlePhotonResolution[par["singlePhotonSigmas"]];
  cherenkovAngle = cherenkovAngleAsymptotic[refractiveIndex];
  bandWidth = searchBandWidth[k, singlePhotonSigma];
  bgRate = physicsBackgroundRate[backgroundRateReference[par["apparentOccupancyRef"], par["pixelSizeRef"]],
    par["luminosityFactor"], par["focalLengthRef"], focalLength];
  dcRate = darkCountRate[par["darkCountRateRef"], par["darkCountFactor"]];
  bandArea = searchBandArea[ringRadius[focalLength, cherenkovAngle], focalLength bandWidth];
  {backgroundInBand, darkCountsInBand} =
    trueCountsInBand[bgRate, dcRate, bandArea, par["timeGate"], par["timingRejectionFactor"]];
  signalAsymptotic = signalInsideBand[photonsPerRing, k];
  lorentzGamma[momentum_, mass_] := Sqrt[1 + momentum^2/mass^2];
  <|"refractiveIndex" -> refractiveIndex, "focalLength" -> focalLength, "bandHalfWidthFactor" -> k,
    "photonsPerRing" -> photonsPerRing, "singlePhotonResolution" -> singlePhotonSigma,
    "cherenkovAngleAsymptotic" -> cherenkovAngle, "searchBandWidth" -> bandWidth,
    "ringRadius" -> ringRadius[focalLength, cherenkovAngle], "searchBandArea" -> bandArea,
    "physicsBackgroundRate" -> bgRate, "darkCountRate" -> dcRate,
    "backgroundInBand" -> backgroundInBand, "darkCountsInBand" -> darkCountsInBand,
    "totalBackgroundInBand" -> backgroundInBand + darkCountsInBand,
    "signalInsideBand" -> signalAsymptotic,
    "ringResolution" -> ringResolution[singlePhotonSigma, photonsPerRing],
    "trueCountsPerPixel" -> trueCountsPerPixel[bgRate, dcRate, par["pixelSize"], par["timeGate"],
      par["timingRejectionFactor"]],
    "signalAtMomentum" -> Function[{momentum, mass},
      signalInsideBandAtGamma[lorentzGamma[momentum, mass], refractiveIndex, photonsPerRing, k]],
    "totalBackgroundAtMomentum" -> Function[{momentum, mass},
      (backgroundInBand + darkCountsInBand)*
       searchBandAreaAtGamma[lorentzGamma[momentum, mass], refractiveIndex, focalLength, bandWidth]/bandArea],
    "asimovSignificanceAtMomentum" -> Function[{momentum, mass}, asimovSignificance[
      signalInsideBandAtGamma[lorentzGamma[momentum, mass], refractiveIndex, photonsPerRing, k],
      (backgroundInBand + darkCountsInBand)*
       searchBandAreaAtGamma[lorentzGamma[momentum, mass], refractiveIndex, focalLength, bandWidth]/bandArea]]|>
];

thresholdMomentumExact[model_, mass_, targetSignificance_: 5] := Module[
  {thresholdMomentum = cherenkovThresholdMomentum[mass, model["refractiveIndex"]], p},
  If[asimovSignificance[model["signalInsideBand"], model["totalBackgroundInBand"]] < targetSignificance,
    Return["N/A"]];
  p /. FindRoot[model["asimovSignificanceAtMomentum"][p, mass] == targetSignificance,
    {p, 1.0000001 thresholdMomentum, 10^5 thresholdMomentum}, Method -> "Brent"]];

thresholdMomentumScan[model_, mass_, targetSignificance_: 5] := Module[{data},
  data = SortBy[{model["asimovSignificanceAtMomentum"][#, mass], #} & /@
     scanMomentumValues[mass, model["refractiveIndex"]], First];
  If[Between[targetSignificance, MinMax[data[[All, 1]]]],
    Interpolation[data][targetSignificance], "N/A"]];

(* inputs of all experiment tags of calculator.nb: experimentSwitchCasesHeld (since 2026-12-01 experimentTable, same values; cell 212, 2026-11-27
   numbering), evaluated from the input cells 82-162 on 2026-11-28; tags in the order of the
   experimentTags list (cell 219), where only the five $activeExperimentTags are not commented out
   and the two LAPPD tags are marked BROKEN. darkCountRateRef in 1/(mm^2 ns): 100 Hz/mm^2 = 10^-7,
   100 kHz/mm^2 = 10^-4. Extra keys "sensor" and "occupancyCase" (L: maximum, H: average
   reference occupancy) are not used by experimentModel.
   2027-01-02: chromatic error of RICH1 with MaPMT 0.678 mrad, the value computed by calcRICHYield that calculator.nb
   uses now; before, 0.69, typed by hand. Also R2L-upg1: 0.273, computed, instead of the typed 0.27. *)
$allExperiments = <|
  "R1L-upg1" -> <|"refractiveIndex" -> 1.0013103, "focalLength" -> 1825., "focalLengthRef" -> 1825.,  (* active *)
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.678, 0.22, 0.47} 10^-3, "photonsPerRing" -> 38.5,
     "luminosityFactor" -> 1, "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 1, "timeGate" -> 25.,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "L"|>,
  "R1H-upg1" -> <|"refractiveIndex" -> 1.0013103, "focalLength" -> 1825., "focalLengthRef" -> 1825.,  (* active *)
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.678, 0.36, 0.47} 10^-3, "photonsPerRing" -> 38.5,
     "luminosityFactor" -> 1, "apparentOccupancyRef" -> 0.06, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 1, "timeGate" -> 25.,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "H"|>,
  "R2L-upg1" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300., "focalLengthRef" -> 4300.,  (* active *)
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.273, 0.18, 0.2} 10^-3, "photonsPerRing" -> 26.3,
     "luminosityFactor" -> 1, "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 1, "timeGate" -> 25.,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "L"|>,
  "R2H-upg1" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300., "focalLengthRef" -> 4300.,  (* active *)
     "pixelSize" -> 6., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.27, 0.18, 0.4} 10^-3, "photonsPerRing" -> 33.,
     "luminosityFactor" -> 1, "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 1, "timeGate" -> 25.,
     "sensor" -> "MAPMT22l", "occupancyCase" -> "H"|>,
  "R1L-upg2" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825., "focalLengthRef" -> 1825.,  (* active *)
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.19, 0.31636} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f141" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[2.], "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.12, 0.2237} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f141-p13" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[2.], "focalLengthRef" -> 1825.,
     "pixelSize" -> 1.3, "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.12, 0.1454} 10^-3, "photonsPerRing" -> 45.1431937173,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f141-DNI05" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[2.], "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.12, 0.2237} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f141-p13-DNI05" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[2.], "focalLengthRef" -> 1825.,
     "pixelSize" -> 1.3, "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.12, 0.1454} 10^-3, "photonsPerRing" -> 45.1431937173,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f158" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[2.5], "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, -0.12, 0.20008} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f158-p13" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[2.5], "focalLengthRef" -> 1825.,
     "pixelSize" -> 1.3, "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, -0.12, 0.13005} 10^-3, "photonsPerRing" -> 45.1431937173,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f158-DNI05" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[2.5], "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, -0.12, 0.20008} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f158-p13-DNI05" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[2.5], "focalLengthRef" -> 1825.,
     "pixelSize" -> 1.3, "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, -0.12, 0.13005} 10^-3, "photonsPerRing" -> 45.1431937173,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f173" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[3.], "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, -0.12, 0.18265} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f173-p13" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825. Sqrt[3.], "focalLengthRef" -> 1825.,
     "pixelSize" -> 1.3, "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, -0.12, 0.11872} 10^-3, "photonsPerRing" -> 45.1431937173,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f200" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 3650., "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.05, 0.15818} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f200-DNI05" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 3650., "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.05, 0.15818} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f200-p13" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 3650., "focalLengthRef" -> 1825.,
     "pixelSize" -> 1.3, "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.05, 0.10282} 10^-3, "photonsPerRing" -> 45.1431937173,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1L-upg2-f200-p13-DNI05" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 3650., "focalLengthRef" -> 1825.,
     "pixelSize" -> 1.3, "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.05, 0.10282} 10^-3, "photonsPerRing" -> 45.1431937173,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.30, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R1H-upg2" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825., "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.15, 0.31636} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.06, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "H"|>,
  "R1H-upg2-DNI05" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825., "focalLengthRef" -> 1825.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.15, 0.31636} 10^-3, "photonsPerRing" -> 51.4,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.06, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "H"|>,
  "R1H-upg2-p30" -> <|"refractiveIndex" -> 1.0012824, "focalLength" -> 1825., "focalLengthRef" -> 1825.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.36, 0.15, 0.47453} 10^-3, "photonsPerRing" -> 56.0421465969,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.06, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "H"|>,
  "R1H-upg2-mapmt" -> <|"refractiveIndex" -> 1.0013103, "focalLength" -> 1825., "focalLengthRef" -> 1825.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.678, 0.15, 0.47453} 10^-3, "photonsPerRing" -> 38.5,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.06, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 5, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "H"|>,
  "R1H-upg2-mapmt-noTime" -> <|"refractiveIndex" -> 1.0013103, "focalLength" -> 1825., "focalLengthRef" -> 1825.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.678, 0.15, 0.47453} 10^-3, "photonsPerRing" -> 38.5,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.06, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 1, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "H"|>,
  "R1H-upg2-mapmt-hLumi" -> <|"refractiveIndex" -> 1.0013103, "focalLength" -> 1825., "focalLengthRef" -> 1825.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.678, 0.15, 0.47453} 10^-3, "photonsPerRing" -> 38.5,
     "luminosityFactor" -> 7.5, "apparentOccupancyRef" -> 0.06, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 5, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "H"|>,
  "R2L-upg2" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, -0.05, 0.13427} 10^-3, "photonsPerRing" -> 30,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R2L-upg2-mapmt" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.28, 0.14, 0.2014} 10^-3, "photonsPerRing" -> 26.3,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 5, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "L"|>,
  "R2L-upg2-mapmt-noTime" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.28, 0.14, 0.2014} 10^-3, "photonsPerRing" -> 26.3,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 1, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "L"|>,
  "R2L-upg2-f122-mapmt" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300. Sqrt[1.5], "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.28, 0.14, 0.16444} 10^-3, "photonsPerRing" -> 26.3,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 5, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "L"|>,
  "R2L-upg2-f122" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300. Sqrt[1.5], "focalLengthRef" -> 4300.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, 0.02, 0.10963} 10^-3, "photonsPerRing" -> 30,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R2L-upg2-f122-DNI05" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300. Sqrt[1.5], "focalLengthRef" -> 4300.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, 0.02, 0.10963} 10^-3, "photonsPerRing" -> 30,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R2L-upg2-f141" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300. Sqrt[2.], "focalLengthRef" -> 4300.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, -0.05, 0.09494} 10^-3, "photonsPerRing" -> 30,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R2L-upg2-f141-DNI05" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300. Sqrt[2.], "focalLengthRef" -> 4300.,
     "pixelSize" -> 2., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, -0.05, 0.09494} 10^-3, "photonsPerRing" -> 30,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "L"|>,
  "R2L-upg2-f141-mapmt" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300. Sqrt[2.], "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.28, 0.14, 0.14241} 10^-3, "photonsPerRing" -> 26.3,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.10, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 5, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "L"|>,
  "R2H-upg2" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 2., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, 0.1, 0.13427} 10^-3, "photonsPerRing" -> 37,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "H"|>,
  "R2H-upg2-DNI05" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 2., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, 0.1, 0.13427} 10^-3, "photonsPerRing" -> 37,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "H"|>,
  "R2H-upg2-p30" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, 0.1, 0.2014} 10^-3, "photonsPerRing" -> 40.3416230366,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 10,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "H"|>,
  "R2H-upg2-p30-DNI05" -> <|"refractiveIndex" -> 1.0004402, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.15, 0.1, 0.2014} 10^-3, "photonsPerRing" -> 40.3416230366,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 5,
     "darkCountRateRef" -> 10^-4, "timingRejectionFactor" -> 10, "timeGate" -> 25./12,
     "sensor" -> "MPPCHPK", "occupancyCase" -> "H"|>,
  "R2H-upg2-mapmt" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.28, 0.14, 0.2014} 10^-3, "photonsPerRing" -> 26.3,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 5, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "H"|>,
  "R2H-upg2-mapmt-noTime" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.28, 0.14, 0.2014} 10^-3, "photonsPerRing" -> 26.3,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 1, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "H"|>,
  "R2H-upg2-mapmt-hLumi" -> <|"refractiveIndex" -> 1.0004468, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.28, 0.14, 0.2014} 10^-3, "photonsPerRing" -> 26.3,
     "luminosityFactor" -> 7.5, "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 5, "timeGate" -> 6.25,
     "sensor" -> "MAPMT22s", "occupancyCase" -> "H"|>,
  "R2H-upg2-lappd" -> <|"refractiveIndex" -> 1.000448, "focalLength" -> 4300., "focalLengthRef" -> 4300.,
     "pixelSize" -> 3., "pixelSizeRef" -> 6., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.3, 0.14, 0.2014} 10^-3, "photonsPerRing" -> 20.3,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.02, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 15, "timeGate" -> 25./12,
     "sensor" -> "LAPPDTM", "occupancyCase" -> "H"|>,
  "R1H-upg2-lappd" -> <|"refractiveIndex" -> 1.0013154, "focalLength" -> 1825., "focalLengthRef" -> 1825.,
     "pixelSize" -> 3., "pixelSizeRef" -> 3., "bandHalfWidthFactor" -> 2.5,
     "singlePhotonSigmas" -> {0.78, 0.15, 0.47453} 10^-3, "photonsPerRing" -> 29.8,
     "luminosityFactor" -> 5., "apparentOccupancyRef" -> 0.06, "darkCountFactor" -> 1,
     "darkCountRateRef" -> 10^-7, "timingRejectionFactor" -> 15, "timeGate" -> 25./12,
     "sensor" -> "LAPPDTM", "occupancyCase" -> "H"|>
|>;

$activeExperimentTags = {"R1L-upg1", "R1H-upg1", "R2L-upg1", "R2H-upg1", "R1L-upg2"};
$activeExperiments = KeyTake[$allExperiments, $activeExperimentTags];

End[];
EndPackage[];
