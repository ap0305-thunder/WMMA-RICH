(* ::Package:: *)
(* RICHSimExperiments.wl -- the experiments of the RICH simulation (docs/SIMULATION_DESIGN.md, section 5).
   Created 2026-12-17.

   The registry $RICHSimExperiments has three levels: experiment -> detectors -> variants.
   - LHCb: RICH1 and RICH2, with their optics variants (Upgrade I, Upgrade II FTDR, Upgrade II split);
   - ARC: a stub (frame and field direction; the barrel geometry is in ARCBarrel.wl);
   - ALADDIN: the empty template, to be filled.
   $RICHSimExperimentTemplate is the empty entry to copy for a new experiment.

   Every entry has the keys of the template; a value not known yet is Null (written null in JSON).
   Frames and signs: design section 4. The optics-def files of the Optica option are not repeated here: a detector
   names its key in src/detectors.wl (RegistryKey), and a variant its optics and version there (OpticsName,
   OpticsVersion).
   Preparation layer (design section 2): plain data, which a run copies into its configuration (RICHSimEvent.wl).
   Code style: plain Wolfram Language with detailed comments (design section 10).
   Load with LoadRICHCase["sim"]. Written directly as .wl (no native copy). No Print at load.
   Tests: tests/SimTests.wlt.
   2026-12-17: rewritten in plain style (the owner's recommendation, design section 10); same data and functions. *)

BeginPackage["RICHSimExperiments`", {"RICHSimCore`"}];

$RICHSimExperiments::usage = "$RICHSimExperiments is the registry of the simulation: experiment -> <|Label, InUse, \
Frame, FieldDirection, FieldMagnitudeT, Detectors, Notes|>; each detector <|Label, RegistryKey, CalcRICHYieldIndex, \
Rotation, TranslationMm, ModelledHalf, Variants, Notes|>; each variant <|Label, OpticsName, OpticsVersion, Radiator, \
Sensor, Geometry, Notes|> (docs/SIMULATION_DESIGN.md, section 5).";
$RICHSimExperimentTemplate::usage = "$RICHSimExperimentTemplate is the empty experiment entry: one detector \
(Detector1) with one variant (Variant1), every value Null, not in use. To add an experiment, copy it into \
$RICHSimExperiments under the new name, rename Detector1 and Variant1, and fill it.";
RICHSimDetectorEntry::usage = "RICHSimDetectorEntry[experiment, detector] gives the detector entry of \
$RICHSimExperiments, or Missing.";
RICHSimVariantEntry::usage = "RICHSimVariantEntry[experiment, detector, variant] gives the variant entry of \
$RICHSimExperiments, or Missing.";
RICHSimCheckExperiment::usage = "RICHSimCheckExperiment[entry] lists the problems of an experiment entry: keys \
different from those of $RICHSimExperimentTemplate (at the experiment, detector and variant levels), a rotation that \
is not proper, a field direction that is not a unit vector, a value missing in an entry in use. {} when there is none.";

Begin["`Private`"];

(*=========================================================================*)
(* THE TEMPLATE                                                            *)
(*=========================================================================*)
(* The keys of each level, every value empty. Meaning of the keys (design section 5):
   variant:    Label; OpticsName and OpticsVersion (the optics and version in src/detectors.wl, which give the
               optics-def file of the Optica option); Radiator (a calcRICHYield radiator name, e.g. "C4F10-980-293");
               Sensor (a calcRICHYield sensor name, e.g. "MAPMT22"); Geometry (the description for the Toy and
               Exact optics, Phases 2 and 3); Notes.
   detector:   Label; RegistryKey (its key in src/detectors.wl); CalcRICHYieldIndex (whichRICH of calcRICHYield:
               1, 2, 9); Rotation and TranslationMm (its placement in the experiment frame, design section 4);
               ModelledHalf (in words); Variants; Notes.
   experiment: Label; InUse (True when it can be run); Frame (Axes and Origin, in words); FieldDirection (a unit
               vector in the experiment frame); FieldMagnitudeT (signed, T); Detectors; Notes. *)
emptyVariant = <|
  "Label" -> Null, "OpticsName" -> Null, "OpticsVersion" -> Null,
  "Radiator" -> Null, "Sensor" -> Null, "Geometry" -> Null, "Notes" -> {}
|>;

emptyDetector = <|
  "Label" -> Null, "RegistryKey" -> Null, "CalcRICHYieldIndex" -> Null,
  "Rotation" -> Null, "TranslationMm" -> Null, "ModelledHalf" -> Null,
  "Variants" -> <|"Variant1" -> emptyVariant|>, "Notes" -> {}
|>;

$RICHSimExperimentTemplate = <|
  "Label" -> Null, "InUse" -> False,
  "Frame" -> <|"Axes" -> Null, "Origin" -> Null|>,
  "FieldDirection" -> Null, "FieldMagnitudeT" -> Null,
  "Detectors" -> <|"Detector1" -> emptyDetector|>, "Notes" -> {}
|>;

(* a variant entry; Geometry stays Null until Phases 2 and 3 *)
variant[label_, opticsName_, opticsVersion_, radiator_, sensor_, notes_ : {}] := <|
  "Label" -> label, "OpticsName" -> opticsName, "OpticsVersion" -> opticsVersion,
  "Radiator" -> radiator, "Sensor" -> sensor, "Geometry" -> Null, "Notes" -> notes
|>;

(*=========================================================================*)
(* ROTATIONS, detector frame -> experiment frame (design section 4)        *)
(*=========================================================================*)
(* The columns of each matrix are the detector axes e1 (beam), e2 (transverse), e3 (third), written in experiment
   coordinates {x, y, z}. For example the first matrix has columns {0,0,1}, {0,1,0}, {-1,0,0}. *)

(* LHCb RICH1: e1 = +z (beam), e2 = +y (up), e3 = -x *)
rotationRICH1 = {
  {0, 0, -1},
  {0, 1, 0},
  {1, 0, 0}};

(* LHCb RICH2: e1 = +z, e2 = +x, e3 = +y: the RICH1 layout rotated by 90 degrees about the beam *)
rotationRICH2 = {
  {0, 1, 0},
  {0, 0, 1},
  {1, 0, 0}};

(* ARC barrel: e1 = +z, e2 = +x, e3 = +y, the order {Z, X, Y} of ARCBarrel.wl *)
rotationARC = {
  {0, 1, 0},
  {0, 0, 1},
  {1, 0, 0}};

(*=========================================================================*)
(* THE REGISTRY                                                            *)
(*=========================================================================*)
$RICHSimExperiments = <|

  (*-----------------------------------------------------------------------*)
  "LHCb" -> <|
    "Label" -> "LHCb", "InUse" -> True,
    "Frame" -> <|"Axes" -> "x horizontal, y vertical up, z along the beam (VELO to muon system)",
      "Origin" -> "nominal interaction point"|>,
    (* the dipole field is vertical; its magnitude in the RICHes is still open *)
    "FieldDirection" -> {0, 1, 0}, "FieldMagnitudeT" -> Null,
    "Detectors" -> <|
      "RICH1" -> <|
        "Label" -> "LHCb RICH1", "RegistryKey" -> "LHCb-RICH1", "CalcRICHYieldIndex" -> 1,
        "Rotation" -> rotationRICH1, "TranslationMm" -> {0, 0, 0}, "ModelledHalf" -> "upper half: y > 0 (e2 > 0)",
        "Variants" -> <|
          (* the built detector: the radiator and sensor of tests/reference/yield.wl *)
          "LHCb22Upg1" -> variant["Upgrade I (built, 2022)", "LHCb22Upg1", "Ale", "C4F10-980-293", "MAPMT22"],
          (* Upgrade II: radiator and sensor still to be chosen *)
          "LHCb35Upg2FTDR" -> variant["Upgrade II, FTDR optics", "LHCb35Upg2FTDR", "*", Null, Null,
            {"the FTDR RICH1 optics-def file is a first design (2026-12-20)"}],   (* 2026-12-20: was "still a stub" *)
          "LHCb35Upg2Split" -> variant["Upgrade II, split optics", "LHCb35Upg2Split", "Ale", Null, Null],
          "LHCb35Upg2Split-butterfly" -> variant["Upgrade II, split optics, butterfly", "LHCb35Upg2Split",
            "butterfly", Null, Null]
        |>,
        "Notes" -> {}
      |>,
      "RICH2" -> <|
        "Label" -> "LHCb RICH2", "RegistryKey" -> "LHCb-RICH2", "CalcRICHYieldIndex" -> 2,
        "Rotation" -> rotationRICH2, "TranslationMm" -> {0, 0, 0}, "ModelledHalf" -> "x > 0 (e2 > 0)",
        "Variants" -> <|
          "LHCb22Upg1" -> variant["Upgrade I (built, 2022)", "LHCb22Upg1", "Ale", "C1F04-980-293", "MAPMT22"],
          "LHCb35Upg2FTDR" -> variant["Upgrade II, FTDR optics", "LHCb35Upg2FTDR", "*", Null, Null],
          "LHCb35Upg2Split" -> variant["Upgrade II, split optics", "LHCb35Upg2Split", "Ale", Null, Null]
        |>,
        "Notes" -> {}
      |>
    |>,
    "Notes" -> {"field magnitudes still open (docs/SIMULATION_PLAN.md, section 10)",
      "Upgrade II radiators and sensors still to be chosen"}
  |>,

  (*-----------------------------------------------------------------------*)
  "ARC" -> <|
    "Label" -> "ARC", "InUse" -> False,
    "Frame" -> <|"Axes" -> "x, y transverse, z along the beam (ARCBarrel.wl lists the coordinates as {Z, X, Y})",
      "Origin" -> "interaction point"|>,
    (* solenoid: the field is along the beam *)
    "FieldDirection" -> {0, 0, 1}, "FieldMagnitudeT" -> Null,
    "Detectors" -> <|
      "Barrel" -> <|
        "Label" -> "ARC barrel", "RegistryKey" -> "ARC-barrel", "CalcRICHYieldIndex" -> Null,
        "Rotation" -> rotationARC, "TranslationMm" -> {0, 0, 0}, "ModelledHalf" -> Null,
        "Variants" -> <|"ARCv0" -> variant["ARC v0", "ARCv0", "ref", Null, Null, {"geometry in ARCBarrel.wl"}]|>,
        "Notes" -> {}
      |>,
      "Endcaps" -> <|
        "Label" -> "ARC endcaps", "RegistryKey" -> "ARC-endcaps", "CalcRICHYieldIndex" -> Null,
        "Rotation" -> Null, "TranslationMm" -> Null, "ModelledHalf" -> Null, "Variants" -> <||>,
        "Notes" -> {"no geometry yet (the ARC files cover the barrel only)"}
      |>
    |>,
    "Notes" -> {"stub: radiator, sensor and field magnitude to be filled"}
  |>,

  (*-----------------------------------------------------------------------*)
  (* ALADDIN: the template with its name and a note. Join of two Associations: the keys of the second replace those
     of the first, so only Label and Notes change. *)
  "ALADDIN" -> Join[$RICHSimExperimentTemplate, <|
    "Label" -> "ALADDIN",
    "Notes" -> {"to be filled; the legacy code knows ALADDIN as calcRICHYield RICH 9, with a nominal radiator \
length of 7500 mm (src/RICH.wl)"}|>]
|>;

(*=========================================================================*)
(* ACCESSORS                                                               *)
(*=========================================================================*)
(* RICHSimDetectorEntry["LHCb", "RICH1"]: the entry of that detector; Missing when the experiment or the detector
   is not in the registry. *)
RICHSimDetectorEntry[experiment_, detector_] := Module[{exp},
  exp = Lookup[$RICHSimExperiments, experiment, None];
  If[! AssociationQ[exp], Return[Missing["UnknownDetector", {experiment, detector}]]];
  If[! AssociationQ[exp["Detectors"]], Return[Missing["UnknownDetector", {experiment, detector}]]];
  If[! KeyExistsQ[exp["Detectors"], detector], Return[Missing["UnknownDetector", {experiment, detector}]]];
  exp["Detectors"][detector]
];

(* RICHSimVariantEntry["LHCb", "RICH1", "LHCb22Upg1"]: the entry of that variant, or Missing *)
RICHSimVariantEntry[experiment_, detector_, variantName_] := Module[{det},
  det = RICHSimDetectorEntry[experiment, detector];
  If[MissingQ[det], Return[Missing["UnknownVariant", {experiment, detector, variantName}]]];
  If[! KeyExistsQ[det["Variants"], variantName], Return[Missing["UnknownVariant", {experiment, detector, variantName}]]];
  det["Variants"][variantName]
];

(*=========================================================================*)
(* CHECK OF AN ENTRY (used by the tests, and when an experiment is added)  *)
(*=========================================================================*)
(* keyProblems[what, entry, template]: a list with one message when entry does not have exactly the keys of
   template, {} otherwise. what names the entry in the message. *)
keyProblems[what_, entry_, template_] := Module[{missing, extra},
  If[! AssociationQ[entry], Return[{what <> ": not an Association"}]];
  missing = Complement[Keys[template], Keys[entry]];
  extra = Complement[Keys[entry], Keys[template]];
  If[missing === {} && extra === {}, Return[{}]];
  {what <> ": keys " <> ToString[missing] <> " missing, " <> ToString[extra] <> " not in the template"}
];

(* True for a vector of 3 real numbers of length 1 (within 1e-12) *)
unitVectorQ[v_] := VectorQ[v, NumericQ] && Length[v] == 3 && FreeQ[N[v], _Complex] && Abs[Norm[N[v]] - 1] < 1.*^-12;

(* detectorProblems[name, det, inUse]: the problems of one detector entry, as a list of messages *)
detectorProblems[name_, det_, inUse_] := Module[{problems, variantNames, i},
  If[! AssociationQ[det], Return[{name <> ": not an Association"}]];
  problems = keyProblems[name, det, emptyDetector];
  (* the placement: Null (not known yet), or a proper rotation and a 3-vector *)
  If[det["Rotation"] =!= Null && ! RICHSimRotationQ[det["Rotation"]],
    AppendTo[problems, name <> ": Rotation is not a proper rotation"]];
  If[det["TranslationMm"] =!= Null && ! (VectorQ[det["TranslationMm"], NumericQ] && Length[det["TranslationMm"]] == 3),
    AppendTo[problems, name <> ": TranslationMm is not a 3-vector"]];
  (* an experiment in use needs the placement of each detector *)
  If[inUse && (det["Rotation"] === Null || det["TranslationMm"] === Null),
    AppendTo[problems, name <> ": in use without its placement"]];
  (* each variant: the keys of the template *)
  If[! AssociationQ[det["Variants"]],
    AppendTo[problems, name <> ": Variants is not an Association"];
    Return[problems]];
  variantNames = Keys[det["Variants"]];
  Do[
    problems = Join[problems,
      keyProblems[name <> ", variant " <> variantNames[[i]], det["Variants"][variantNames[[i]]], emptyVariant]],
    {i, 1, Length[variantNames]}];
  problems
];

(* RICHSimCheckExperiment[entry]: the problems of an experiment entry; {} when there is none.
   Example: RICHSimCheckExperiment[$RICHSimExperiments["LHCb"]] -> {}. *)
RICHSimCheckExperiment[entry_] := Module[{problems, inUse, detectorNames, i},
  If[! AssociationQ[entry], Return[{"not an Association"}]];
  problems = keyProblems["experiment", entry, $RICHSimExperimentTemplate];
  If[! BooleanQ[entry["InUse"]], AppendTo[problems, "InUse is not True or False"]];
  inUse = TrueQ[entry["InUse"]];
  If[entry["FieldDirection"] =!= Null && ! unitVectorQ[entry["FieldDirection"]],
    AppendTo[problems, "FieldDirection is not a unit vector"]];
  If[inUse && (entry["Label"] === Null || entry["FieldDirection"] === Null),
    AppendTo[problems, "in use without its Label or FieldDirection"]];
  (* each detector *)
  If[! AssociationQ[entry["Detectors"]],
    AppendTo[problems, "Detectors is not an Association"];
    Return[problems]];
  detectorNames = Keys[entry["Detectors"]];
  Do[
    problems = Join[problems,
      detectorProblems["detector " <> detectorNames[[i]], entry["Detectors"][detectorNames[[i]]], inUse]],
    {i, 1, Length[detectorNames]}];
  problems
];

End[];
EndPackage[];
