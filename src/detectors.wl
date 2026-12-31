(* ::Package:: *)

(* ===== RICH detector list =====
   Name: detectors
   Role: data + helpers for optics.nb (loaded by the "optics" case of LoadProject.wl)
   Context: RICHDetectors`
   Created 2026-11-13.

   ONE place that says, for every detector:
     - its label, the short tag used in file names (tagString), its family and the legacy iRICH number
     - which optics exist, which versions, and the optics definition file in src/ for each version
       (version "*" = the same file for every version)
     - which source types and sensors it accepts, and notes shown by the RUN CONTROL PANEL
   The RUN CONTROL PANEL (src/runControlPanel.wl), the cell *** DEFINE RUN OPTIONS and the optics
   loader cell of optics.nb all read this list: to add a detector, an optics or a version, edit only
   $RICHDetectors below (and write its optics definition file in src/).
   2026-12-23: a new VERSION of a listed LHCb optics needs no line here: put its file in src/ with the name
     optics-def-<whichOptics>-rich<1 or 2>-<opticsType>.wl   (e.g. optics-def-LHCb35Upg2Split-rich1-divergentL.wl)
   and evaluate SETUP again; see OPTICS TYPES FROM THE FILE NAMES below.
   2026-12-23 (owner): optics and source have the same two levels of names:
     optics: whichOptics, opticsType (opticsType was opticsVersion; "version" in the comments of this file is the opticsType)
     source: whichSource (gun, chr, grd, line; it was sourceType), sourceType (the kind of that source, e.g. focus or
       chromatic for the gun). To add a kind of source: its name in lhcbSources (or in "Sources" of the detector), its
       label in $RICHSourceTypeLabels, and its rays in the source cell of optics.nb.
     Settings saved by the panel with the old names are converted by RICHConvertRunOptions.
*)

BeginPackage["RICHDetectors`"];

$RICHDetectors::usage = "$RICHDetectors is the detector list: key -> <|Label, Tag, Family, IRICH, InUse, Optics, OpticsNotes, Sources, Sensors, Notes|>.";
$RICHDetectorOrder::usage = "$RICHDetectorOrder lists the detector keys in the order shown by the RUN CONTROL PANEL.";
$RICHSourceLabels::usage = "$RICHSourceLabels is the association source (whichSource) -> label.";
$RICHSourceTypeLabels::usage = "$RICHSourceTypeLabels is the association sourceType -> label shown by the panel.";
$RICHPlaceholderSources::usage = "$RICHPlaceholderSources lists the placeholder source types (not written yet).";
$RICHSensorTypes::usage = "$RICHSensorTypes lists the sensor names known to calcRICHYield that the panel offers.";
$RICHOpticsTypes::usage = "$RICHOpticsTypes lists the optics version names offered when an optics has one file for every version.";
$RICHRunNotesFunction::usage = "$RICHRunNotesFunction[reg, detector, optics, version, source, sourceType, srcDir] gives <|File, Warnings, Info|>. It uses only System functions, so the RUN CONTROL PANEL can store it.";
RICHDetectorQ::usage = "RICHDetectorQ[key] is True for a key of $RICHDetectors.";
RICHDetectorProperty::usage = "RICHDetectorProperty[key, prop] gives one property of a detector (Missing if absent).";
RICHDetectorLabel::usage = "RICHDetectorLabel[key] gives the label shown by the panel.";
RICHDetectorTag::usage = "RICHDetectorTag[key] gives the short tag used at the start of tagString (RICH1, RICH2, ALADDIN, ARCB, ...).";
RICHDetectorFamily::usage = "RICHDetectorFamily[key] gives LHCb, ALADDIN, ARC or new.";
RICHDetectorIRICH::usage = "RICHDetectorIRICH[key] gives the legacy iRICH number (1, 2, 9; 0 for the detectors without one).";
RICHDetectorFromIRICH::usage = "RICHDetectorFromIRICH[i] gives the detector key of a legacy iRICH number (1, 2, 9), or Missing.";
RICHOpticsChoices::usage = "RICHOpticsChoices[key] lists the optics names of a detector.";
RICHOpticsTypeChoices::usage = "RICHOpticsTypeChoices[key, optics] lists the versions of an optics.";
RICHOpticsFile::usage = "RICHOpticsFile[key, optics, version] gives the optics definition file name (in src/), or None.";
RICHSourceChoices::usage = "RICHSourceChoices[key] lists the sources (whichSource) accepted by a detector.";
RICHSourceTypeChoices::usage = "RICHSourceTypeChoices[key, source] lists the source types (sourceType) of a source for a detector; the first is the default.";
RICHConvertRunOptions::usage = "RICHConvertRunOptions[options] gives the panel options with the names of 2026-12-23 (opticsType, whichSource, sourceType), converted from the old ones (opticsVersion, sourceType) when needed.";
RICHSensorChoices::usage = "RICHSensorChoices[key] lists the sensors accepted by a detector.";
RICHRunNotes::usage = "RICHRunNotes[key, optics, version, source, sourceType] gives <|File, Warnings, Info|> for a run.";
RICHOpticsDefinedQ::usage = "RICHOpticsDefinedQ[key] is True when the optics definition file just loaded built a complete optical system for that detector.";
RICHApplyRunPanelOptions::usage = "RICHApplyRunPanelOptions[] applies the RUN CONTROL PANEL values (TaggingRules RICHRunOptions of the evaluation notebook) when \"use panel values\" is ticked, derives iRICH and the detector flag detectorFamily from the detector and prints the run options.";
RICHYieldOnce::usage = "RICHYieldOnce[args...] is rich`calcRICHYield[args...] calculated only when needed: when the arguments differ from the last calculation (radiator, wavelength range, RICH, sensor, length, number of samples, quantiles), when the variables set by calcRICHYield were changed since (another calcRICHYield call in the same kernel), or when forceCalcRICHYield is True (RUN CONTROL PANEL: \"recalculate yield\"). Otherwise it returns the result of the last calculation, whose variables (wavLenMean, listOfEqualPureEmissionYieldWavLenSlices, ...) are still in place.";
$RICHYieldLast::usage = "$RICHYieldLast is the last calculation of RICHYieldOnce: <|Key, Result, Fingerprint, GasIndex, Time, Seconds|>.";
RICHCheckGasIndex::usage = "RICHCheckGasIndex[] gives True if the gas index in the kernel is the one of the last calculation of RICHYieldOnce (the yield of optics.nb). If another notebook changed it, it says how to go on and stops the run (RICHStopRun). Missing[\"NoYield\"] in a run without the yield.";
RICHStopRun::usage ="RICHStopRun[message] stops the run: it prints the message as a banner, then aborts the evaluation AND the cells queued after it (as the Stop button or Alt+.). Abort[] alone stops only the current cell: the Run button queues whole chapters.";

Begin["`Private`"];

(*=========================================================================*)
(* SOURCES, SENSORS, OPTICS TYPES *)
(*=========================================================================*)
$RICHSourceLabels = <|
  "gun" -> "gun (particle guns)",
  "chr" -> "chr (single particle Cherenkov)",
  "grd" -> "grd (rectangular grid)",
  "line" -> "line (line source)",
  "new-src1" -> "new-src1 (placeholder)",
  "new-src2" -> "new-src2 (placeholder)",
  "new-src3" -> "new-src3 (placeholder)"
|>;
$RICHPlaceholderSources = {"new-src1", "new-src2", "new-src3"};
$RICHSensorTypes = {"MAPMT22", "MPPCHPK"};
$RICHOpticsTypes = {"Ale", "butterfly", "Eli", "Rob", "zero"};

(* 2026-12-23: whichSource -> the list of its source types (sourceType); the first one is the default *)
$RICHSourceTypeLabels = <|
  "focus" -> "focus (one wavelength, points along the track)",
  "manyTracks" -> "manyTracks (one wavelength, about 40 tracks, few photons)",
  "chromatic" -> "chromatic (all wavelengths, points along the track)",
  "chromaticAtZ" -> "chromaticAtZ (3 wavelengths, 5 fixed z)",
  "pathLength" -> "pathLength (one photon per track)",
  "beamLine" -> "beamLine (focus + rays along the beam line)",
  "LHCb" -> "LHCb (12 tracks, all wavelengths)",
  "ARC" -> "ARC (tracks through the chosen cells)",
  "standard" -> "standard"
|>;
newSources = <|"new-src1" -> {"standard"}, "new-src2" -> {"standard"}, "new-src3" -> {"standard"}|>;
lhcbSources = Join[<|
  (* 2026-12-27: manyTracks, for the fit of the matrices over the tracks (paraxialRaysFit, src/paraxialMatrixOptics.wl) *)
  "gun" -> {"focus", "manyTracks", "chromatic", "chromaticAtZ", "pathLength", "beamLine"},
  "chr" -> {"LHCb"}, "grd" -> {"standard"}, "line" -> {"standard"}|>, newSources];
arcSources = Join[<|"chr" -> {"ARC"}|>, newSources];

(*=========================================================================*)
(* THE DETECTOR LIST *)
(*=========================================================================*)
$RICHDetectorOrder = {"LHCb-RICH1", "LHCb-RICH2", "ALADDIN", "ARC-barrel", "ARC-endcaps", "new1", "new2", "new3"};

$RICHDetectors = <|
  "LHCb-RICH1" -> <|
    "Label" -> "LHCb RICH1", "Tag" -> "RICH1", "Family" -> "LHCb", "IRICH" -> 1, "InUse" -> True,
    "Optics" -> <|
      "LHCb22Upg1" -> <|"Ale" -> "optics-def-LHCb22Upg1-rich1.wl"|>,
      "LHCb35Upg2FTDR" -> <|"*" -> "optics-def-LHCb35Upg2FTDR-rich1.wl"|>,
      "LHCb35Upg2Split" -> <|
        "Ale" -> "optics-def-LHCb35Upg2Split-rich1.wl",
        "Eli" -> "optics-def-LHCb35Upg2Split-rich1_E-v3-11-9.wl",
        "butterfly" -> "optics-def-LHCb35Upg2Split-rich1-butterfly.wl"|>
    |>,
    (* 2026-12-20: the FTDR RICH1 optics is written (first design); the note was "still a stub: the run will stop at OPTICS" *)
    "OpticsNotes" -> <|"LHCb35Upg2FTDR" -> "FTDR RICH1 optics: first design (2026-12-20), no quartz window yet"|>,
    "Sources" -> lhcbSources, "Sensors" -> $RICHSensorTypes, "Notes" -> {}
  |>,
  "LHCb-RICH2" -> <|
    "Label" -> "LHCb RICH2", "Tag" -> "RICH2", "Family" -> "LHCb", "IRICH" -> 2, "InUse" -> True,
    "Optics" -> <|
      "LHCb22Upg1" -> <|"Ale" -> "optics-def-LHCb22Upg1-rich2.wl"|>,
      "LHCb35Upg2FTDR" -> <|"*" -> "optics-def-LHCb35Upg2FTDR-rich2.wl"|>,
      "LHCb35Upg2Split" -> <|
        "Ale" -> "optics-def-LHCb35Upg2Split-rich2.wl",
        "Eli" -> "optics-def-LHCb35Upg2Split-rich2_E-v8-09-1.wl"|>
    |>,
    "OpticsNotes" -> <||>,
    "Sources" -> lhcbSources, "Sensors" -> $RICHSensorTypes, "Notes" -> {}
  |>,
  "ALADDIN" -> <|
    "Label" -> "ALADDIN", "Tag" -> "ALADDIN", "Family" -> "ALADDIN", "IRICH" -> 9, "InUse" -> True,
    "Optics" -> <||>, "OpticsNotes" -> <||>,
    "Sources" -> lhcbSources, "Sensors" -> $RICHSensorTypes,
    "Notes" -> {"ALADDIN: no optics definition yet (radiator length nominalLengthALADDIN in RICH.wl)"}
  |>,
  "ARC-barrel" -> <|
    "Label" -> "ARC barrel", "Tag" -> "ARCB", "Family" -> "ARC", "IRICH" -> 0, "InUse" -> True,
    "Optics" -> <|"ARCv0" -> <|"ref" -> "optics-def-ARCv0-barrel.wl"|>|>,
    "OpticsNotes" -> <||>,
    "Sources" -> arcSources, "Sensors" -> {"MPPCHPK", "MAPMT22"},
    "Notes" -> {
      "ARC: temporary radiator and sensor for the yield (LHCb RICH1 C4F10 and the chosen sensor) until the ARC ones are in calcRICHYield",
      "ARC: analysis so far = the tests of arc.nb (rings on the sensor, Optica versus geometric model); the run stops after them"}
  |>,
  "ARC-endcaps" -> <|
    "Label" -> "ARC endcaps", "Tag" -> "ARCE", "Family" -> "ARC", "IRICH" -> 0, "InUse" -> True,
    "Optics" -> <||>, "OpticsNotes" -> <||>,
    "Sources" -> arcSources, "Sensors" -> {"MPPCHPK", "MAPMT22"},
    "Notes" -> {"ARC endcaps: no geometry yet (the ARC files cover the barrel only)"}
  |>,
  "new1" -> <|"Label" -> "new1", "Tag" -> "NEW1", "Family" -> "new", "IRICH" -> 0, "InUse" -> False,
    "Optics" -> <||>, "OpticsNotes" -> <||>, "Sources" -> lhcbSources, "Sensors" -> $RICHSensorTypes, "Notes" -> {}|>,
  "new2" -> <|"Label" -> "new2", "Tag" -> "NEW2", "Family" -> "new", "IRICH" -> 0, "InUse" -> False,
    "Optics" -> <||>, "OpticsNotes" -> <||>, "Sources" -> lhcbSources, "Sensors" -> $RICHSensorTypes, "Notes" -> {}|>,
  "new3" -> <|"Label" -> "new3", "Tag" -> "NEW3", "Family" -> "new", "IRICH" -> 0, "InUse" -> False,
    "Optics" -> <||>, "OpticsNotes" -> <||>, "Sources" -> lhcbSources, "Sensors" -> $RICHSensorTypes, "Notes" -> {}|>
|>;

(*=========================================================================*)
(* OPTICS TYPES FROM THE FILE NAMES (2026-12-23) *)
(* Each file optics-def-<whichOptics>-rich<1 or 2>-<version>.wl in src/ is added to the list above as a version of that optics. *)
(* - names ending in "save" are copies: skipped; *)
(* - a version already in the list keeps the file of the list (warning if the file found is another one); *)
(* - whichOptics must be in the list: a new optics needs its line above (warning). *)
(*=========================================================================*)
addOpticsTypesFromFiles[dir_] := Module[{files, parts, det, optics, version, file, listed},
  files = Sort[FileNameTake /@ FileNames["optics-def-*-rich*-*.wl", dir]];
  Do[
    (* parts = {whichOptics, "1" or "2", version}; {} when the name does not follow the rule *)
    parts = Flatten[StringCases[file,
      RegularExpression["^optics-def-(.+)-rich([12])-([A-Za-z0-9][A-Za-z0-9_-]*)\\.wl$"] -> {"$1", "$2", "$3"}]];
    If[Length[parts] == 3 && ! StringEndsQ[parts[[3]], "save"],
      {optics, version} = parts[[{1, 3}]];
      det = "LHCb-RICH" <> parts[[2]];
      listed = Lookup[$RICHDetectors[det]["Optics"], optics, None];
      Which[
        ! AssociationQ[listed],
          Print[" WARNING detectors.wl: ", file, " not used: optics ", optics, " is not in the list of ", det],
        ! KeyExistsQ[listed, version],
          $RICHDetectors[[Key[det], Key["Optics"], Key[optics], Key[version]]] = file,
        listed[version] =!= file,
          Print[" WARNING detectors.wl: ", file, " not used: version ", version, " of ", optics, " is already ", listed[version],
            " in the list: give the file another version name"]
      ]],
    {file, files}]
];
addOpticsTypesFromFiles[DirectoryName[$InputFileName]];

(*=========================================================================*)
(* ACCESSORS *)
(*=========================================================================*)
RICHDetectorQ[key_] := StringQ[key] && KeyExistsQ[$RICHDetectors, key];
RICHDetectorProperty[key_?RICHDetectorQ, prop_String] := Lookup[$RICHDetectors[key], prop, Missing["NoProperty", prop]];
RICHDetectorProperty[key_, _] := Missing["UnknownDetector", key];
RICHDetectorLabel[key_] := With[{v = RICHDetectorProperty[key, "Label"]}, If[StringQ[v], v, ToString[key]]];
RICHDetectorTag[key_] := With[{v = RICHDetectorProperty[key, "Tag"]}, If[StringQ[v], v, "UNKNOWN"]];
RICHDetectorFamily[key_] := With[{v = RICHDetectorProperty[key, "Family"]}, If[StringQ[v], v, "unknown"]];
RICHDetectorIRICH[key_] := With[{v = RICHDetectorProperty[key, "IRICH"]}, If[IntegerQ[v], v, 0]];
RICHDetectorFromIRICH[i_Integer] := With[{k = Select[$RICHDetectorOrder, $RICHDetectors[#]["IRICH"] === i && i =!= 0 &]},
  If[k === {}, Missing["NoDetectorForIRICH", i], First[k]]];
RICHDetectorFromIRICH[i_] := Missing["NoDetectorForIRICH", i];
RICHOpticsChoices[key_] := With[{o = RICHDetectorProperty[key, "Optics"]}, If[AssociationQ[o], Keys[o], {}]];
RICHOpticsTypeChoices[key_, optics_] := With[{o = RICHDetectorProperty[key, "Optics"]},
  If[AssociationQ[o] && AssociationQ[Lookup[o, optics, None]],
    If[KeyExistsQ[o[optics], "*"], DeleteDuplicates[Join[$RICHOpticsTypes, DeleteCases[Keys[o[optics]], "*"]]], Keys[o[optics]]], {}]];
RICHSourceChoices[key_] := With[{v = RICHDetectorProperty[key, "Sources"]}, If[AssociationQ[v], Keys[v], {}]];
RICHSourceTypeChoices[key_, source_] := With[{v = RICHDetectorProperty[key, "Sources"]}, If[AssociationQ[v], Lookup[v, source, {}], {}]];

(* 2026-12-23: panel options saved with the old names. Before, "sourceType" was the source (gun, chr, grd, line): the
   options have no "whichSource" then, and the source type becomes the first one of that source (the source used before).
   "opticsVersion" becomes "opticsType". Options that already have the new names are returned as they are. *)
RICHConvertRunOptions[options_] := Module[{o = Association[options], det, types},
  If[! KeyExistsQ[o, "opticsType"] && KeyExistsQ[o, "opticsVersion"], o["opticsType"] = o["opticsVersion"]];
  If[! KeyExistsQ[o, "whichSource"] && KeyExistsQ[o, "sourceType"],
    det = Lookup[o, "whichDetector", None];
    If[! RICHDetectorQ[det], det = RICHDetectorFromIRICH[Lookup[o, "iRICH", None]]];
    o["whichSource"] = o["sourceType"];
    types = RICHSourceTypeChoices[det, o["whichSource"]];
    o["sourceType"] = If[types === {}, "standard", First[types]]];
  KeyDrop[o, "opticsVersion"]
];
RICHSensorChoices[key_] := With[{v = RICHDetectorProperty[key, "Sensors"]}, If[ListQ[v], v, {}]];

(*=========================================================================*)
(* NOTES FOR A RUN: file to load, warnings (the run will stop) and information *)
(* Only System functions: the RUN CONTROL PANEL stores this function inside its Dynamic cells *)
(*=========================================================================*)
$RICHRunNotesFunction = Function[{reg, det, optics, version, source, sourceType, srcDir},
  Module[{d, opts, opt, file = None, warn = {}, info = {}},
    d = Lookup[reg, det, None];
    If[! AssociationQ[d],
      <|"File" -> None, "Warnings" -> {"choose a detector"}, "Info" -> {}|>,
      opts = Lookup[d, "Optics", <||>];
      If[! TrueQ[Lookup[d, "InUse", False]], AppendTo[warn, Lookup[d, "Label", det] <> " is not used yet: the run will stop at OPTICS"]];
      opt = Lookup[opts, optics, None];
      Which[
        opts === <||>, AppendTo[warn, "no optics definition for " <> Lookup[d, "Label", det] <> " yet: the run will stop at OPTICS"],
        ! AssociationQ[opt], AppendTo[warn, "optics " <> ToString[optics] <> " is not defined for " <> Lookup[d, "Label", det] <> ": the run will stop at OPTICS"],
        KeyExistsQ[opt, version], file = opt[version],
        KeyExistsQ[opt, "*"], file = opt["*"],
        True, AppendTo[warn, "no file for optics " <> ToString[optics] <> ", version " <> ToString[version] <> ": the run will stop at OPTICS"]
      ];
      If[StringQ[file] && StringQ[srcDir] && StringLength[srcDir] > 0 && ! FileExistsQ[FileNameJoin[{srcDir, file}]],
        AppendTo[warn, "file not found in src: the run will stop at OPTICS"]];
      If[StringQ[file], warn = Join[warn, Flatten[{Lookup[Lookup[d, "OpticsNotes", <||>], optics, {}]}]]];
      Which[
        ! KeyExistsQ[Lookup[d, "Sources", <||>], source],
          AppendTo[warn, "source " <> ToString[source] <> " is not available for " <> Lookup[d, "Label", det]],
        (* 2026-12-23: the source type *)
        ! MemberQ[d["Sources"][source], sourceType],
          AppendTo[warn, "source type " <> ToString[sourceType] <> " is not one of the source " <> source <> " for " <> Lookup[d, "Label", det] <> ": the run will stop at LIGHT"]];
      If[StringQ[source] && StringStartsQ[source, "new-src"],
        AppendTo[warn, "source " <> source <> " is a placeholder: the run will stop at LIGHT"]];
      info = Flatten[{Lookup[d, "Notes", {}]}];
      (* 2026-12-23: say it when a version has no file of its own and the common file "*" is used ("Ale" is the common file) *)
      If[AssociationQ[opt] && KeyExistsQ[opt, "*"] && ! KeyExistsQ[opt, version] && version =!= "Ale",
        AppendTo[info, "version " <> ToString[version] <> " has no file of its own: the base file " <> opt["*"] <> " is used"]];
      <|"File" -> file, "Warnings" -> warn, "Info" -> info|>
    ]
  ]
];

srcDirectory[] := Quiet @ Check[
  If[Length[DownValues[Global`RICHProjectPath]] > 0, Global`RICHProjectPath["src"], ""], ""];

RICHOpticsFile[key_, optics_, version_] := $RICHRunNotesFunction[$RICHDetectors, key, optics, version, "", "", ""]["File"];
RICHRunNotes[key_, optics_, version_, source_, sourceType_] := $RICHRunNotesFunction[$RICHDetectors, key, optics, version, source, sourceType, srcDirectory[]];

(*=========================================================================*)
(* WHAT A COMPLETE OPTICS DEFINITION FILE MUST BUILD, per family *)
(*=========================================================================*)
RICHOpticsDefinedQ[key_] := Switch[RICHDetectorFamily[key],
  "ARC",
    ValueQ[Global`myOptics] && ValueQ[Global`arcBarrel],
  _,
    (ValueQ[Global`priMirror] && ValueQ[Global`secMirror] && ValueQ[Global`thePDA]) ||
    (ValueQ[Global`priMirrorL] && ValueQ[Global`priMirrorH] && ValueQ[Global`secMirrorL] &&
      ValueQ[Global`secMirrorH] && ValueQ[Global`thePDAL] && ValueQ[Global`thePDAH])
];

(*=========================================================================*)
(* RUN CONTROL PANEL VALUES -> run options (was the second cell of *** DEFINE RUN OPTIONS, FIX 2026-11-08) *)
(*=========================================================================*)
(* 2026-12-17: the sensor and the debug switch now go to rich`theSensor and base`debugPrintEnabledFlag, the symbols
   the code reads (rich` and base` come before Global` in $ContextPath, so the short names in the notebook mean them).
   Before, they went to Global`theSensor and Global`debugPrintEnabledFlag, which nothing reads: the panel's sensor and
   debug choices were ignored, and loading this file raised theSensor::shdw and debugPrintEnabledFlag::shdw. *)
RICHApplyRunPanelOptions[] := Module[{opt, opt0, det, notes},
  opt = Quiet @ CurrentValue[EvaluationNotebook[], {TaggingRules, "RICHRunOptions"}];
  opt0 = opt;   (* 2026-12-30: the choices as they are in the notebook, before the change of old names below *)
  If[(AssociationQ[opt] || MatchQ[opt, {___Rule}]) && TrueQ[Lookup[opt, "usePanel", False]],
    opt = RICHConvertRunOptions[opt];(* 2026-12-23: options saved with the old names *)
    Unprotect[Global`addTag, Global`iRICH, Global`numQuantiles, Global`propagateSystemYes, Global`resonate,
      rich`theSensor, Global`whichSource, Global`sourceType, Global`turboTraceYes, Global`whichOptics, Global`opticsType, Global`whichDetector,
      Global`detectorFamily];
    (* detector: new key "whichDetector"; panels saved before 2026-11-13 only have "iRICH" *)
    det = Lookup[opt, "whichDetector", None];
    If[! RICHDetectorQ[det], det = RICHDetectorFromIRICH[Lookup[opt, "iRICH", None]]];
    If[RICHDetectorQ[det], Global`whichDetector = det];
    With[{v = Lookup[opt, "whichOptics"]}, If[StringQ[v] && StringLength[v] > 0, Global`whichOptics = v]];
    With[{v = Lookup[opt, "opticsType"]}, If[StringQ[v] && StringLength[v] > 0, Global`opticsType = v]];
    With[{v = Lookup[opt, "whichSource"]}, If[StringQ[v] && StringLength[v] > 0, Global`whichSource = v]];
    With[{v = Lookup[opt, "sourceType"]}, If[StringQ[v] && StringLength[v] > 0, Global`sourceType = v]];
    With[{v = Lookup[opt, "theSensor"]}, If[StringQ[v] && StringLength[v] > 0, rich`theSensor = v]];
    With[{v = Lookup[opt, "resonate"]}, If[BooleanQ[v], Global`resonate = v]];
    With[{v = Lookup[opt, "propagateSystemYes"]}, If[BooleanQ[v], Global`propagateSystemYes = v]];
    With[{v = Lookup[opt, "turboTraceYes"]}, If[BooleanQ[v], Global`turboTraceYes = v]];
    With[{v = Lookup[opt, "debugPrintEnabledFlag"]}, If[BooleanQ[v], base`debugPrintEnabledFlag = v]];
    With[{v = Lookup[opt, "numQuantiles"]}, If[NumericQ[v] && v > 0, Global`numQuantiles = Round[v]]];
    With[{v = Lookup[opt, "addTag"]}, If[StringQ[v], Global`addTag = v]];
    With[{v = Lookup[opt, "forceYield"]}, If[BooleanQ[v], Global`forceCalcRICHYield = v]];
    Global`iRICH = RICHDetectorIRICH[Global`whichDetector];
    Global`detectorFamily = RICHDetectorFamily[Global`whichDetector];
    Protect[Global`addTag, Global`iRICH, Global`numQuantiles, Global`propagateSystemYes, Global`resonate,
      rich`theSensor, Global`whichSource, Global`sourceType, Global`turboTraceYes, Global`whichOptics, Global`opticsType, Global`whichDetector,
      Global`detectorFamily];
    Global`runOptionsFrom = "RUN CONTROL PANEL",
    Global`runOptionsFrom = "cell *** DEFINE RUN OPTIONS"
  ];
  Print[" run options from ", Global`runOptionsFrom, ":   ", RICHDetectorLabel[Global`whichDetector],
    " (iRICH = ", Global`iRICH, ", detectorFamily = ", Global`detectorFamily, ")   ", Global`whichOptics, "   ", Global`opticsType,
    "   source = ", Global`whichSource, " ", Global`sourceType, "   sensor = ", rich`theSensor, "   resonate = ", Global`resonate,
    "   propagate = ", Global`propagateSystemYes, "   turbo = ", Global`turboTraceYes,
    "   debug = ", base`debugPrintEnabledFlag, "   numQuantiles = ", Global`numQuantiles,
    "   recalculate yield = ", TrueQ[Global`forceCalcRICHYield]];
  Print[" tagString = ", Global`tagString];
  (* 2026-12-30 (owner: Apply must show that it worked): what was applied, for the line "applied" of the run control panel. It is
     kept by the front end until it is closed ($FrontEndSession), not in the notebook file. "options": the choices of the panel
     as they were now, to see later if they were changed; "session": this kernel, a new one starts without them *)
  If[$FrontEnd =!= Null,
    Quiet[CurrentValue[$FrontEndSession, {TaggingRules, "RICHRunOptionsApplied"}] = <|
      "session" -> $SessionID,
      "time" -> DateString[{"Hour24", ":", "Minute"}],
      "options" -> ToString[KeySort[Association[Replace[opt0, Except[_Association | {___Rule}] -> <||>]]], InputForm],
      "text" -> StringJoin[RICHDetectorLabel[Global`whichDetector], ", ", ToString[Global`whichOptics], " ", ToString[Global`opticsType], ", ",
        ToString[Global`whichSource], " ", ToString[Global`sourceType], ", ",
        Which[TrueQ[Global`propagateSystemYes], "propagate system", TrueQ[Global`turboTraceYes], "turbo trace", True, "no ray trace"],
        If[Global`runOptionsFrom === "RUN CONTROL PANEL", "", "   (values written in the cell: \"use panel values\" is not ticked)"]]|>]];
  notes = RICHRunNotes[Global`whichDetector, Global`whichOptics, Global`opticsType, Global`whichSource, Global`sourceType];
  Print[" optics file = ", notes["File"]];
  Scan[Print[Style[" \[WarningSign] " <> #, Red]] &, notes["Warnings"]];
  Scan[Print[Style[" " <> #, Darker[Orange]]] &, notes["Info"]];
  (* 2026-12-28 (owner): only one of the two traces in a run; the next cell of optics.nb stops the run *)
  If[TrueQ[Global`propagateSystemYes] && TrueQ[Global`turboTraceYes],
    Print[Style[" \[WarningSign] propagateSystemYes and turboTraceYes are both True: choose only one of them", Red]]];
  notes
];

(*=========================================================================*)
(* calcRICHYield ONLY WHEN NEEDED (2026-11-13) *)
(* calcRICHYield sets many variables besides its result (wavLenMean, listOfEqualPureEmissionYieldWavLenSlices, *)
(* theRefrIndex..., used by the sources): a cache of the result alone would leave them from another configuration *)
(* (the reason why Once was removed on 2026-11-07). So only the LAST calculation is kept: it is reused when the *)
(* arguments are the same AND those variables were not changed since (fingerprint below); otherwise calculate. *)
(*=========================================================================*)
$RICHYieldLast = <|"Key" -> None|>;
yieldFingerprintSymbols = {"rich`theCherenkovTag", "rich`theRadiator", "rich`wavLenMean", "rich`wavLenMedian",
  "rich`listOfEqualPureEmissionYieldWavLenSlices", "rich`listQuantiles", "rich`theRefrIndexAtLambdaMean"};
yieldFingerprint[] := Hash[ToExpression /@ yieldFingerprintSymbols];

(* 2026-12-24: calcRICHYield prints about 300 lines and 28 plots, also with its own debug argument False. *)
(* They are shown only in a debug run (debugPrintEnabledFlag, "debug print" in the run panel); otherwise only its *)
(* warnings and errors are printed, after the calculation. The results are the same: the arguments of the prints *)
(* are still evaluated (some of them make a plot or set a variable). *)
ClearAll[yieldQuietly];
SetAttributes[yieldQuietly, HoldFirst];
yieldQuietly[calculation_] := If[TrueQ[base`debugPrintEnabledFlag], calculation,
  Module[{warnings = {}, res},
    res = Block[{Print = Function[Null,
        If[AnyTrue[{##}, StringQ[#] && StringContainsQ[#, "WARNING" | "ERROR" | "NOT confirmed"] &],
          AppendTo[warnings, {##}]];]},
      calculation];
    Scan[(Print @@ #) &, warnings];
    res]];

RICHYieldOnce[args___] := Module[{key = {args}, res, t},
  If[TrueQ[Global`forceCalcRICHYield] || $RICHYieldLast["Key"] =!= key ||
      Lookup[$RICHYieldLast, "Fingerprint", None] =!= yieldFingerprint[],
    $RICHYieldLast = <|"Key" -> None|>;
    {t, res} = AbsoluteTiming[yieldQuietly[rich`calcRICHYield[args]]];
    If[MatchQ[res, $Failed | $Aborted | Null], Return[res, Module]];
    $RICHYieldLast = <|"Key" -> key, "Result" -> res, "Fingerprint" -> yieldFingerprint[],
      "GasIndex" -> gasIndexNow[], (* 2026-12-29: for RICHCheckGasIndex *)
      "Time" -> DateString[{"Hour", ":", "Minute", ":", "Second"}], "Seconds" -> Round[t, 0.1]|>;
    Print[Style[" calcRICHYield calculated in " <> ToString[Round[t, 0.1]] <> " s (kept: recalculated only when its inputs change)", Darker[Green]]],
    Print[Style[" calcRICHYield NOT recalculated: same inputs as the calculation of " <> $RICHYieldLast["Time"] <>
      " (" <> ToString[$RICHYieldLast["Seconds"]] <> " s). To force it: tick \"recalculate yield\" in the RUN CONTROL PANEL, or set forceCalcRICHYield=True", Darker[Green]]]
  ];
  $RICHYieldLast["Result"]
];

(*=========================================================================*)
(* THE GAS INDEX MUST BE THE ONE OF THIS OPTICS RUN (2026-12-29) *)
(* calcRICHYield leaves the gas index in rich`theRefrIndex, one variable for all the notebooks of a kernel. After *)
(* calculator.nb in the same kernel it is the index of the last radiator of the calculator: optics.nb then used it *)
(* without a message (CF4 instead of C4F10). RICHYieldOnce, the yield of optics.nb, now records the index at three *)
(* wavelengths, and RICHCheckGasIndex compares them with the index in the kernel. Only the index is compared: it is *)
(* what the rays and the back-tracing read, so a calculator run that ended with the same gas does not stop anything. *)
(* Called by: chrPhoXYAtZ (optics.wl: all the cones of rays), backTraceOpticsRun (quarticBackTraceOptics.wl), *)
(* paraxialOpticsRun and hitsExactParaxialFromOPTICA (paraxialMatrixOptics.wl), and optics.nb before the ray tracing. *)
(* Never call it inside a ray trace of Optica: a message or a stop there is not safe. *)
(*=========================================================================*)
gasIndexWaveLengths = {300., 400., 600.}; (* nm *)
gasIndexNow[] := Quiet[N[Map[rich`theRefrIndex, gasIndexWaveLengths]]];
(* the index as (n-1)*10^4 at 400 nm, for the printout *)
gasIndexText[index_] := If[VectorQ[index, NumericQ], ToString[Round[10.^4*(index[[2]] - 1), 0.001]], "not defined (a SETUP cleared it)"];

RICHCheckGasIndex[] := Module[{ofThisRun, now},
  ofThisRun = Lookup[$RICHYieldLast, "GasIndex", None];
  (* a run without the yield (simulateCherenkovLightYield False): there is nothing to compare with *)
  If[ofThisRun === None && ! TrueQ[Global`simulateCherenkovLightYield], Return[Missing["NoYield"], Module]];
  now = gasIndexNow[];
  If[VectorQ[ofThisRun, NumericQ] && VectorQ[now, NumericQ] && Max[Abs[now - ofThisRun]] < 10.^-10, Return[True, Module]];
  If[ofThisRun === None,
    Print[" GAS INDEX: optics.nb has not calculated the yield since its last SETUP. Go back to SYSTEM DEFINITION."],
    Print[" GAS INDEX, (n-1)*10^4 at 400 nm:   of this optics run ", gasIndexText[ofThisRun], ",   now in the kernel ", gasIndexText[now], "\n",
      " Another notebook (calculator.nb, or a SETUP) changed it in this kernel. To go on:\n",
      "   - go back to SYSTEM DEFINITION;\n",
      "   - or, to keep the rays already traced: evaluate   RICHYieldOnce@@$RICHYieldLast[\"Key\"]   (the yield of this run again), then this cell again"]];
  RICHStopRun["THE GAS INDEX IS NOT THE ONE OF THIS OPTICS RUN"]
];

(*=========================================================================*)
(* STOP THE RUN (2026-11-13) *)
(* The Run button of the panel queues whole chapters: Abort[] stops only the cell that calls it and the *)
(* front end goes on with the queued cells. EvaluatorAbort (the Stop button, Alt+.) also drops the queue. *)
(*=========================================================================*)
RICHStopRun[msg_String] := (
  If[Length[DownValues[myNotebookInit`bigBanner]] > 0,
    myNotebookInit`bigBanner[" " <> msg <> " "],
    Print[Style[msg, Red, Bold]]];
  If[TrueQ[$Notebooks], Quiet[FrontEndTokenExecute["EvaluatorAbort"]]];
  Abort[]
);

End[];
EndPackage[];
