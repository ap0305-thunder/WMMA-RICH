(* ::Package:: *)

(* ===== RICH calculator control panel =====
   Name: calculatorPanel
   Role: user interface for calculator.nb (loaded by the "calculator" case of LoadProject.wl, before calculator.wl)
   Context: RICHCalculatorPanel`
   Created 2026-11-28, with the same layout as the optics run control panel (src/runControlPanel.wl).
   2026-11-29: the panel lives in a floating window; settable input data; settings printed and exported.
   2026-11-30: numSim default 10000; RICHCalculatorPrintSettings[] starts a new run tag (theTimeStamp, t0) for the
   names of the files exported by each run.
   2026-12-01: the panel window takes the keyboard when clicked (WindowClickSelect -> True: the input fields could not
   be typed into) and no longer stays in front of the notebook (WindowFloating -> False).
   2026-12-01: the defaults are the values written in the cells, read from the notebook when the panel opens;
   the button "Make the panel values the defaults" writes the values set in the panel into those cells.
   2026-12-01: the buttons "Make the panel values the defaults" and "Reset switches to the defaults" moved under
   the Run button; the panel title shows the version of this file (panelVersion).
   2026-12-01: switch "print diagnostics" (debugPrintEnabledFlag of base.wl).
   2027-01-02 (owner): the buttons Minimize and Close, as in the optics panel. Minimize: the window shrinks to one line (title, Expand,
   Stop, Close); Expand shows the panel again. Close: closes the window; "Open control panel" (in the summary printed by the CONTROL PANEL
   cell) or evaluating that cell opens it again. The panel is an ordinary window, independent of the notebook, with its own place in the taskbar.

   Workflow in calculator.nb:
    1. SETUP (the universal bootstrap cell) loads the packages; for the calculator case the bootstrap then opens
       the control panel in its own window (RICHCalculatorOpenPanel, called by LoadProject.wl).
    2. The cell under the Title "CONTROL PANEL" (between SETUP and CALCULATOR BODY) evaluates
       RICHCalculatorStart[]: it brings the panel to the front, prints a short summary with the buttons, and, with
       "stop after SETUP" ticked, stops the evaluation there (Evaluate Notebook stops after SETUP).
    3. Set the values in the panel, then press "Run CALCULATOR BODY": it evaluates the Title group CALCULATOR BODY
       (cell tag RICHCalculatorBody), not UNFINISHED. Repeat as needed. Any other set of cells can still be
       evaluated by hand, at your own risk: each cell reads the panel values when it is evaluated.
   Values:
    - saved in the notebook: switches and panel state in TaggingRules -> "RICHCalculatorOptions", input values
      set in the panel in TaggingRules -> "RICHCalculatorInputs" (only the inputs that are set)
    - switches: each cell that sets one reads it with RICHCalculatorOption[key, value written in the cell]
      (doAllRichCalcFlag, numSim, richYieldCacheMode, richYieldParallel, yieldInputsLinked,
      pMinTargetSignificance, useChromaticRatioOne, experimentTags, debugPrintEnabledFlag)
    - input data: each typed value listed in $RICHCalculatorInputGroups is read where it is set, with
      RICHCalculatorInput[name, value written in the cell]; an empty field in the panel means "the written value".
      Calculated values are not settable: N, sigma_chr and n come from calcRICHYield (yieldInputsLinked),
      sigma_pix = d/(f Sqrt[12]) is computed by doSetExperiment
    - "use panel values" unticked: every cell uses the values written in it
    - the values used are printed by the cells when they differ from the written ones; RICHCalculatorPrintSettings[]
      (first cell of the CALCULATOR BODY) prints all of them at the start of a run; RICHCalculatorExportSettings[base]
      writes them next to the exported results (<base>--panel-settings.txt)
   Panel parts: switches, experiment tags (43, by group; 2027-01-02: also the two LAPPD tags can be
   chosen), input data (by group), inputs of one tag (read-only, RICHCalculatorTagInputs), buttons
   Run CALCULATOR BODY / Stop / Reset switches to cell values / Clear input values.
   Rebuild the panel (button "Open control panel" in the CONTROL PANEL cell output) after changing this file.
*)

BeginPackage["RICHCalculatorPanel`"];

RICHCalculatorStart::usage = "RICHCalculatorStart[] (cell under the Title CONTROL PANEL of calculator.nb) opens the control panel in its own window (or brings it to the front), prints a short summary with the buttons and, with \"stop after SETUP\" ticked, stops the evaluation.";
RICHCalculatorOpenPanel::usage = "RICHCalculatorOpenPanel[notebook, rebuild:True] opens the control panel of the notebook in its own window (not always in front); with rebuild False an open panel is only brought to the front.";
RICHCalculatorControlPanel::usage = "RICHCalculatorControlPanel[] returns the control panel inside the notebook, with the Float button.";
RICHCalculatorOption::usage = "RICHCalculatorOption[key, value] returns the value of the switch key chosen in the control panel when \"use panel values\" is ticked, and value (the value written in the cell) otherwise.";
RICHCalculatorInput::usage = "RICHCalculatorInput[name, value] returns the value of the input data name set in the control panel when \"use panel values\" is ticked and the field is not empty, and value (the value written in the cell) otherwise.";
RICHCalculatorPrintSettings::usage = "RICHCalculatorPrintSettings[] prints the switches and the input values set in the control panel, starts a new record of the values used and a new run tag (theTimeStamp, t0) for the names of the files exported by this run.";
RICHCalculatorExportSettings::usage = "RICHCalculatorExportSettings[base] writes the switches and input values used in this run to base <> \"--panel-settings.txt\" and returns the file name.";
RICHCalculatorTagInputs::usage = "RICHCalculatorTagInputs[tag] returns the inputs of the experiment tag as written in experimentTable (with experimentDefaults) and as evaluated now: a list of associations with keys \"index\" (argument of doSetExperiment), \"key\", \"label\", \"written\", \"value\".";
RICHCalculatorWriteDefaults::usage = "RICHCalculatorWriteDefaults[notebook, confirm:True] writes the switch and input values set in the control panel that differ from the values written in the cells into those cells (second argument of RICHCalculatorOption / RICHCalculatorInput), so that they become the defaults, and clears the input fields so written; with confirm True it first asks with a dialog. It returns the list of names written.";
RICHCalculatorReadDefaults::usage = "RICHCalculatorReadDefaults[notebook] reads the values written in the cells of the notebook (second argument of RICHCalculatorOption / RICHCalculatorInput) into $RICHCalculatorCellValues and $RICHCalculatorInputWritten and returns the number of switches and inputs found.";
$RICHCalculatorOptionDefaults::usage = "$RICHCalculatorOptionDefaults: default values of the control panel (the values written in the cells on 2026-11-28).";
$RICHCalculatorAllTags::usage = "$RICHCalculatorAllTags: the 43 experiment tags of experimentTable, in the order of the experimentTags cell.";
$RICHCalculatorTagGroups::usage = "$RICHCalculatorTagGroups: the experiment tags by group, {label, tags, selectable}.";
$RICHCalculatorInputGroups::usage = "$RICHCalculatorInputGroups: the settable input data by group, {label, {<|\"name\", \"label\", \"unit\", \"unitLabel\", \"default\", \"note\"|>, ...}}.";
$RICHCalculatorInputLabels::usage = "$RICHCalculatorInputLabels: labels of the 21 arguments of doSetExperiment, in the order of doSetExperimentKeys (the first is the debug flag).";
$RICHCalculatorCellValues::usage = "$RICHCalculatorCellValues: the switch values written in the cells (the defaults), read from the notebook when the panel opens and recorded by RICHCalculatorOption when its cell is evaluated.";
$RICHCalculatorInputWritten::usage = "$RICHCalculatorInputWritten: the input values written in the cells (the defaults), read from the notebook when the panel opens and recorded by RICHCalculatorInput when its cell is evaluated.";
$RICHCalculatorRunRecord::usage = "$RICHCalculatorRunRecord: switches and inputs read since the last RICHCalculatorPrintSettings[], with the written and the used value.";

Begin["`Private`"];

(* ============================== EXPERIMENT TAGS ============================== *)
$RICHCalculatorTagGroups = {
  {"upgrade 1", {"R1L-upg1", "R1H-upg1", "R2L-upg1", "R2H-upg1"}, True},
  {"upgrade 2  RICH1 L", {"R1L-upg2",
    "R1L-upg2-f141", "R1L-upg2-f141-p13", "R1L-upg2-f141-DNI05", "R1L-upg2-f141-p13-DNI05",
    "R1L-upg2-f158", "R1L-upg2-f158-p13", "R1L-upg2-f158-DNI05", "R1L-upg2-f158-p13-DNI05",
    "R1L-upg2-f173", "R1L-upg2-f173-p13",
    "R1L-upg2-f200", "R1L-upg2-f200-DNI05", "R1L-upg2-f200-p13", "R1L-upg2-f200-p13-DNI05"}, True},
  {"upgrade 2  RICH1 H", {"R1H-upg2", "R1H-upg2-DNI05", "R1H-upg2-p30",
    "R1H-upg2-mapmt", "R1H-upg2-mapmt-noTime", "R1H-upg2-mapmt-hLumi"}, True},
  {"upgrade 2  RICH2 L", {"R2L-upg2", "R2L-upg2-mapmt", "R2L-upg2-mapmt-noTime", "R2L-upg2-f122-mapmt",
    "R2L-upg2-f122", "R2L-upg2-f122-DNI05", "R2L-upg2-f141", "R2L-upg2-f141-DNI05", "R2L-upg2-f141-mapmt"}, True},
  {"upgrade 2  RICH2 H", {"R2H-upg2", "R2H-upg2-DNI05", "R2H-upg2-p30", "R2H-upg2-p30-DNI05",
    "R2H-upg2-mapmt", "R2H-upg2-mapmt-noTime", "R2H-upg2-mapmt-hLumi"}, True},
  {"LAPPD (to check)", {"R2H-upg2-lappd", "R1H-upg2-lappd"}, True}
};
$RICHCalculatorAllTags = Join @@ $RICHCalculatorTagGroups[[All, 2]];
selectableTags = Join @@ Select[$RICHCalculatorTagGroups, Last][[All, 2]];

(* ============================== SWITCHES ============================== *)
$RICHCalculatorOptionDefaults = <|
  "usePanel" -> True,
  "stopAfterSetup" -> True,
  "doAllRichCalcFlag" -> True,
  "numSim" -> 10000,(*2026-11-30: default 10000 (was 1000)*)
  "richYieldCacheMode" -> "Use",
  "richYieldParallel" -> True,
  "yieldInputsLinked" -> True,
  "pMinTargetSignificance" -> 5,
  "useChromaticRatioOne" -> False,
  "debugPrintEnabledFlag" -> False,(*2026-12-01: print diagnostics (debugPrint, debugPrintD)*)
  "experimentTags" -> {"R1L-upg1", "R1H-upg1", "R2L-upg1", "R2H-upg1", "R1L-upg2"},
  "viewTag" -> "R1L-upg2",
  "viewOpen" -> False
|>;
(*keys that are switches of the cells (the others belong to the panel)*)
switchKeys = {"doAllRichCalcFlag", "numSim", "richYieldCacheMode", "richYieldParallel", "yieldInputsLinked",
  "pMinTargetSignificance", "useChromaticRatioOne", "experimentTags", "debugPrintEnabledFlag"};

(* ============================== INPUT DATA ============================== *)
(*unit: the unit of the panel field when the written value is a Quantity (or a list of Quantities); None when the
  written value is a plain number (unitLabel is then only shown). default: the written value on 2026-11-29, in the
  unit of the panel field (shown until the cell has been evaluated in this session).*)
inputEntry[name_, label_, unit_, unitLabel_, default_, note_ : ""] :=
  <|"name" -> name, "label" -> label, "unit" -> unit, "unitLabel" -> unitLabel, "default" -> default, "note" -> note|>;
rateUnit = 1/("Millimeters"^2 "Seconds");
(*sigma_foc: typed in INPUT DATA > single photon angular precision, second element of {CHR, FOC, PIX} (mrad)*)
focTags = {
  {"Upg1R1L", 0.22, "R1L-upg1"}, {"Upg1R1H", 0.36, "R1H-upg1"}, {"Upg1R2L", 0.18, "R2L-upg1"}, {"Upg1R2H", 0.18, "R2H-upg1"},
  {"Upg2R1L", 0.19, "R1L-upg2"}, {"Upg2R1Lf141", 0.12, "R1L-upg2-f141 (+DNI05)"}, {"Upg2R1Lf141p13", 0.12, "R1L-upg2-f141-p13 (+DNI05)"},
  {"Upg2R1Lf158", -0.12, "R1L-upg2-f158 (+DNI05)"}, {"Upg2R1Lf158p13", -0.12, "R1L-upg2-f158-p13 (+DNI05)"},
  {"Upg2R1Lf173", -0.12, "R1L-upg2-f173"}, {"Upg2R1Lf173p13", -0.12, "R1L-upg2-f173-p13"},
  {"Upg2R1Lf200", 0.05, "R1L-upg2-f200 (+DNI05)"}, {"Upg2R1Lf200p13", 0.05, "R1L-upg2-f200-p13 (+DNI05)"},
  {"Upg2R1H", 0.15, "R1H-upg2 (+DNI05)"}, {"Upg2R1Hp30", 0.15, "R1H-upg2-p30"}, {"Upg2R1Hmapmt", 0.15, "R1H-upg2-mapmt (+noTime, hLumi)"},
  {"Upg2R1Hlappd", 0.15, "R1H-upg2-lappd"},
  {"Upg2R2L", -0.05, "R2L-upg2"}, {"Upg2R2Lf122", 0.02, "R2L-upg2-f122 (+DNI05)"}, {"Upg2R2Lf141", -0.05, "R2L-upg2-f141 (+DNI05)"},
  {"Upg2R2Lmapmt", 0.14, "R2L-upg2-mapmt (+noTime)"}, {"Upg2R2Lf122mapmt", 0.14, "R2L-upg2-f122-mapmt"}, {"Upg2R2Lf141mapmt", 0.14, "R2L-upg2-f141-mapmt"},
  {"Upg2R2H", 0.10, "R2H-upg2 (+DNI05)"}, {"Upg2R2Hp30", 0.10, "R2H-upg2-p30 (+DNI05)"}, {"Upg2R2Hmapmt", 0.14, "R2H-upg2-mapmt (+noTime, hLumi)"},
  {"Upg2R2Hlappd", 0.14, "R2H-upg2-lappd"}};
$RICHCalculatorInputGroups = {
  {"background and noise references", {
    inputEntry["theTimeBinBCORef", "bunch-crossing time t_BCO", "Nanoseconds", "ns", 25.],
    inputEntry["intensityDarkNoisPKRef", "dark-count rate I_D,ref: PMT, MCP", rateUnit, "Hz/mm\.b2", 100.],
    inputEntry["intensityDarkNoisSSRef", "dark-count rate I_D,ref: SiPM, MPPC", rateUnit, "Hz/mm\.b2", 100000.],
    inputEntry["occupancyMaxFakeRawInPixelInTimeBinRefR1", "RICH1 occupancy o_ref, maximum (L tags)", None, "", 0.30, "apparent, per pixel per BCO"],
    inputEntry["occupancyAveFakeRawInPixelInTimeBinRefR1", "RICH1 occupancy o_ref, average (H tags)", None, "", 0.06, "apparent, per pixel per BCO"],
    inputEntry["occupancyMaxFakeRawInPixelInTimeBinRefR2", "RICH2 occupancy o_ref, maximum (L tags)", None, "", 0.10, "apparent, per pixel per BCO"],
    inputEntry["occupancyAveFakeRawInPixelInTimeBinRefR2", "RICH2 occupancy o_ref, average (H tags)", None, "", 0.02, "apparent, per pixel per BCO"],
    inputEntry["pixLinSizeRefR1L", "RICH1 reference pixel size d_ref (L)", "Millimeters", "mm", 3.],
    inputEntry["pixLinSizeRefR1H", "RICH1 reference pixel size d_ref (H)", "Millimeters", "mm", 3.],
    inputEntry["pixLinSizeRefR2L", "RICH2 reference pixel size d_ref (L)", "Millimeters", "mm", 3.],
    inputEntry["pixLinSizeRefR2H", "RICH2 reference pixel size d_ref (H)", "Millimeters", "mm", 6.]}},
  {"optics and sensor factors", {
    inputEntry["effFocalLengthRefR1", "RICH1 focal length f_ref", "Millimeters", "mm", 1825.],
    inputEntry["effFocalLengthRefR2", "RICH2 focal length f_ref", "Millimeters", "mm", 4300.],
    inputEntry["pixSizMAPMT22Def", "pixel size d: MaPMT", None, "mm", 3.],
    inputEntry["pixSizMPPCHPKDef", "pixel size d: MPPC (default)", None, "mm", 2.],
    inputEntry["pixSizMPPCHPKp13", "pixel size d: MPPC, p13 tags", None, "mm", 1.3],
    inputEntry["pixSizMPPCHPKp30", "pixel size d: MPPC, p30 tags", None, "mm", 3.],
    inputEntry["pixSizLAPPDTMDef", "pixel size d: LAPPD", None, "mm", 3.],
    inputEntry["scaleFactDNIPK", "dark-count factor F_D: PMT, MCP", None, "", 1],
    inputEntry["scaleFactDNISS", "dark-count factor F_D: SiPM, MPPC", None, "", 10],
    inputEntry["scaleFactDNISSLow", "dark-count factor F_D: DNI05 tags", None, "", 5],
    inputEntry["theTimeBinScaleFact04", "time bins per BCO: MaPMT (gate t_BCO/4)", None, "", 4],
    inputEntry["theTimeBinScaleFact12", "time bins per BCO: MPPC, LAPPD (gate t_BCO/12)", None, "", 12],
    inputEntry["theFctTimeRejectRecoNoTim", "timing rejection R_t: noTime tags", None, "", 1],
    inputEntry["theFctTimeRejectRecoLow", "timing rejection R_t: MaPMT", None, "", 5],
    inputEntry["theFctTimeRejectRecoDef", "timing rejection R_t: MPPC (default)", None, "", 10],
    inputEntry["theFctTimeRejectRecoHgh", "timing rejection R_t: LAPPD", None, "", 15],
    inputEntry["theFctLumUpg2Def", "luminosity factor F_L: upgrade 2", None, "", 5.],
    inputEntry["theFctLumUpg2HLumi", "luminosity factor F_L: hLumi tags", None, "", 7.5]}},
  {"resolution: focusing term and band", Join[
    Map[inputEntry["sigmaFoc" <> #[[1]], "\[Sigma]_foc " <> #[[1]], None, "mrad", #[[2]],
      #[[3]] <> If[#[[2]] < 0, "; negative: placeholder? (only its square enters)", ""]] &, focTags],
    {inputEntry["numSigmasOptimal", "search band half-width k (in \[Sigma]1)", None, "", 2.5],
     inputEntry["nSigmaSep", "separation significance N_\[Sigma] for p_max", None, "", 5]}]},
  {"numerics", {
    inputEntry["numSteps", "points of the \[Gamma] scan", None, "", 37],
    inputEntry["gammaMax", "largest \[Gamma] of the scan", None, "", 9999999]}}
};
(*experiment tags that use an input directly in their record of experimentTable (2026-11-29); the occupancies, d_ref and
  t_BCO enter through the reference intensities and time bins of every tag*)
inputTagUse = <|
  "effFocalLengthRefR1" -> {"R1L-upg1", "R1H-upg1", "R1L-upg2", "R1L-upg2-f141", "R1L-upg2-f141-p13", "R1L-upg2-f141-DNI05", "R1L-upg2-f141-p13-DNI05", "R1L-upg2-f158", "R1L-upg2-f158-p13", "R1L-upg2-f158-DNI05", "R1L-upg2-f158-p13-DNI05", "R1L-upg2-f173", "R1L-upg2-f173-p13", "R1L-upg2-f200", "R1L-upg2-f200-DNI05", "R1L-upg2-f200-p13", "R1L-upg2-f200-p13-DNI05", "R1H-upg2", "R1H-upg2-DNI05", "R1H-upg2-p30", "R1H-upg2-mapmt", "R1H-upg2-mapmt-noTime", "R1H-upg2-mapmt-hLumi", "R1H-upg2-lappd"},
  "effFocalLengthRefR2" -> {"R2L-upg1", "R2H-upg1", "R2L-upg2", "R2L-upg2-mapmt", "R2L-upg2-mapmt-noTime", "R2L-upg2-f122-mapmt", "R2L-upg2-f122", "R2L-upg2-f122-DNI05", "R2L-upg2-f141", "R2L-upg2-f141-DNI05", "R2L-upg2-f141-mapmt", "R2H-upg2", "R2H-upg2-DNI05", "R2H-upg2-p30", "R2H-upg2-p30-DNI05", "R2H-upg2-mapmt", "R2H-upg2-mapmt-noTime", "R2H-upg2-mapmt-hLumi", "R2H-upg2-lappd"},
  "pixLinSizeRefR1L" -> {"R1L-upg1", "R1L-upg2", "R1L-upg2-f141", "R1L-upg2-f141-p13", "R1L-upg2-f141-DNI05", "R1L-upg2-f141-p13-DNI05", "R1L-upg2-f158", "R1L-upg2-f158-p13", "R1L-upg2-f158-DNI05", "R1L-upg2-f158-p13-DNI05", "R1L-upg2-f173", "R1L-upg2-f173-p13", "R1L-upg2-f200", "R1L-upg2-f200-DNI05", "R1L-upg2-f200-p13", "R1L-upg2-f200-p13-DNI05"},
  "pixLinSizeRefR1H" -> {"R1H-upg1", "R1H-upg2", "R1H-upg2-DNI05", "R1H-upg2-p30", "R1H-upg2-mapmt", "R1H-upg2-mapmt-noTime", "R1H-upg2-mapmt-hLumi", "R1H-upg2-lappd"},
  "pixLinSizeRefR2L" -> {"R2L-upg1", "R2L-upg2", "R2L-upg2-mapmt", "R2L-upg2-mapmt-noTime", "R2L-upg2-f122-mapmt", "R2L-upg2-f122", "R2L-upg2-f122-DNI05", "R2L-upg2-f141", "R2L-upg2-f141-DNI05", "R2L-upg2-f141-mapmt"},
  "pixLinSizeRefR2H" -> {"R2H-upg1", "R2H-upg2", "R2H-upg2-DNI05", "R2H-upg2-p30", "R2H-upg2-p30-DNI05", "R2H-upg2-mapmt", "R2H-upg2-mapmt-noTime", "R2H-upg2-mapmt-hLumi", "R2H-upg2-lappd"},
  "pixSizMAPMT22Def" -> {"R1H-upg2-mapmt", "R1H-upg2-mapmt-noTime", "R1H-upg2-mapmt-hLumi", "R2L-upg2-mapmt", "R2L-upg2-mapmt-noTime", "R2L-upg2-f122-mapmt", "R2L-upg2-f141-mapmt", "R2H-upg2-mapmt", "R2H-upg2-mapmt-noTime", "R2H-upg2-mapmt-hLumi"},
  "pixSizMPPCHPKDef" -> {"R1L-upg2", "R1L-upg2-f141", "R1L-upg2-f141-DNI05", "R1L-upg2-f158", "R1L-upg2-f158-DNI05", "R1L-upg2-f173", "R1L-upg2-f200", "R1L-upg2-f200-DNI05", "R1H-upg2", "R1H-upg2-DNI05", "R2L-upg2", "R2L-upg2-f122", "R2L-upg2-f122-DNI05", "R2L-upg2-f141", "R2L-upg2-f141-DNI05", "R2H-upg2", "R2H-upg2-DNI05"},
  "pixSizMPPCHPKp13" -> {"R1L-upg2-f141-p13", "R1L-upg2-f141-p13-DNI05", "R1L-upg2-f158-p13", "R1L-upg2-f158-p13-DNI05", "R1L-upg2-f173-p13", "R1L-upg2-f200-p13", "R1L-upg2-f200-p13-DNI05"},
  "pixSizMPPCHPKp30" -> {"R1H-upg2-p30", "R2H-upg2-p30", "R2H-upg2-p30-DNI05"},
  "pixSizLAPPDTMDef" -> {"R2H-upg2-lappd", "R1H-upg2-lappd"},
  "scaleFactDNIPK" -> {"R1L-upg1", "R1H-upg1", "R2L-upg1", "R2H-upg1", "R1H-upg2-mapmt", "R1H-upg2-mapmt-noTime", "R1H-upg2-mapmt-hLumi", "R2L-upg2-mapmt", "R2L-upg2-mapmt-noTime", "R2L-upg2-f122-mapmt", "R2L-upg2-f141-mapmt", "R2H-upg2-mapmt", "R2H-upg2-mapmt-noTime", "R2H-upg2-mapmt-hLumi", "R2H-upg2-lappd", "R1H-upg2-lappd"},
  "scaleFactDNISS" -> {"R1L-upg2", "R1L-upg2-f141", "R1L-upg2-f141-p13", "R1L-upg2-f158", "R1L-upg2-f158-p13", "R1L-upg2-f173", "R1L-upg2-f173-p13", "R1L-upg2-f200", "R1L-upg2-f200-p13", "R1H-upg2", "R1H-upg2-p30", "R2L-upg2", "R2L-upg2-f122", "R2L-upg2-f141", "R2H-upg2", "R2H-upg2-p30"},
  "scaleFactDNISSLow" -> {"R1L-upg2-f141-DNI05", "R1L-upg2-f141-p13-DNI05", "R1L-upg2-f158-DNI05", "R1L-upg2-f158-p13-DNI05", "R1L-upg2-f200-DNI05", "R1L-upg2-f200-p13-DNI05", "R1H-upg2-DNI05", "R2L-upg2-f122-DNI05", "R2L-upg2-f141-DNI05", "R2H-upg2-DNI05", "R2H-upg2-p30-DNI05"},
  "theTimeBinScaleFact04" -> {"R1H-upg2-mapmt", "R1H-upg2-mapmt-noTime", "R1H-upg2-mapmt-hLumi", "R2L-upg2-mapmt", "R2L-upg2-mapmt-noTime", "R2L-upg2-f122-mapmt", "R2L-upg2-f141-mapmt", "R2H-upg2-mapmt", "R2H-upg2-mapmt-noTime", "R2H-upg2-mapmt-hLumi"},
  "theTimeBinScaleFact12" -> {"R1L-upg2", "R1L-upg2-f141", "R1L-upg2-f141-p13", "R1L-upg2-f141-DNI05", "R1L-upg2-f141-p13-DNI05", "R1L-upg2-f158", "R1L-upg2-f158-p13", "R1L-upg2-f158-DNI05", "R1L-upg2-f158-p13-DNI05", "R1L-upg2-f173", "R1L-upg2-f173-p13", "R1L-upg2-f200", "R1L-upg2-f200-DNI05", "R1L-upg2-f200-p13", "R1L-upg2-f200-p13-DNI05", "R1H-upg2", "R1H-upg2-DNI05", "R1H-upg2-p30", "R2L-upg2", "R2L-upg2-f122", "R2L-upg2-f122-DNI05", "R2L-upg2-f141", "R2L-upg2-f141-DNI05", "R2H-upg2", "R2H-upg2-DNI05", "R2H-upg2-p30", "R2H-upg2-p30-DNI05", "R2H-upg2-lappd", "R1H-upg2-lappd"},
  "theFctTimeRejectRecoNoTim" -> {"R1L-upg1", "R1H-upg1", "R2L-upg1", "R2H-upg1", "R1H-upg2-mapmt-noTime", "R2L-upg2-mapmt-noTime", "R2H-upg2-mapmt-noTime"},
  "theFctTimeRejectRecoLow" -> {"R1H-upg2-mapmt", "R1H-upg2-mapmt-hLumi", "R2L-upg2-mapmt", "R2L-upg2-f122-mapmt", "R2L-upg2-f141-mapmt", "R2H-upg2-mapmt", "R2H-upg2-mapmt-hLumi"},
  "theFctTimeRejectRecoDef" -> {"R1L-upg2", "R1L-upg2-f141", "R1L-upg2-f141-p13", "R1L-upg2-f141-DNI05", "R1L-upg2-f141-p13-DNI05", "R1L-upg2-f158", "R1L-upg2-f158-p13", "R1L-upg2-f158-DNI05", "R1L-upg2-f158-p13-DNI05", "R1L-upg2-f173", "R1L-upg2-f173-p13", "R1L-upg2-f200", "R1L-upg2-f200-DNI05", "R1L-upg2-f200-p13", "R1L-upg2-f200-p13-DNI05", "R1H-upg2", "R1H-upg2-DNI05", "R1H-upg2-p30", "R2L-upg2", "R2L-upg2-f122", "R2L-upg2-f122-DNI05", "R2L-upg2-f141", "R2L-upg2-f141-DNI05", "R2H-upg2", "R2H-upg2-DNI05", "R2H-upg2-p30", "R2H-upg2-p30-DNI05"},
  "theFctTimeRejectRecoHgh" -> {"R2H-upg2-lappd", "R1H-upg2-lappd"},
  "theFctLumUpg2Def" -> {"R1L-upg2", "R1L-upg2-f141", "R1L-upg2-f141-p13", "R1L-upg2-f141-DNI05", "R1L-upg2-f141-p13-DNI05", "R1L-upg2-f158", "R1L-upg2-f158-p13", "R1L-upg2-f158-DNI05", "R1L-upg2-f158-p13-DNI05", "R1L-upg2-f173", "R1L-upg2-f173-p13", "R1L-upg2-f200", "R1L-upg2-f200-DNI05", "R1L-upg2-f200-p13", "R1L-upg2-f200-p13-DNI05", "R1H-upg2", "R1H-upg2-DNI05", "R1H-upg2-p30", "R1H-upg2-mapmt", "R1H-upg2-mapmt-noTime", "R2L-upg2", "R2L-upg2-mapmt", "R2L-upg2-mapmt-noTime", "R2L-upg2-f122-mapmt", "R2L-upg2-f122", "R2L-upg2-f122-DNI05", "R2L-upg2-f141", "R2L-upg2-f141-DNI05", "R2L-upg2-f141-mapmt", "R2H-upg2", "R2H-upg2-DNI05", "R2H-upg2-p30", "R2H-upg2-p30-DNI05", "R2H-upg2-mapmt", "R2H-upg2-mapmt-noTime", "R2H-upg2-lappd", "R1H-upg2-lappd"},
  "theFctLumUpg2HLumi" -> {"R1H-upg2-mapmt-hLumi", "R2H-upg2-mapmt-hLumi"},
  "intensityDarkNoisSSRef" -> {"R1L-upg2", "R1L-upg2-f141", "R1L-upg2-f141-p13", "R1L-upg2-f141-DNI05", "R1L-upg2-f141-p13-DNI05", "R1L-upg2-f158", "R1L-upg2-f158-p13", "R1L-upg2-f158-DNI05", "R1L-upg2-f158-p13-DNI05", "R1L-upg2-f173", "R1L-upg2-f173-p13", "R1L-upg2-f200", "R1L-upg2-f200-DNI05", "R1L-upg2-f200-p13", "R1L-upg2-f200-p13-DNI05", "R1H-upg2", "R1H-upg2-DNI05", "R1H-upg2-p30", "R2L-upg2", "R2L-upg2-f122", "R2L-upg2-f122-DNI05", "R2L-upg2-f141", "R2L-upg2-f141-DNI05", "R2H-upg2", "R2H-upg2-DNI05", "R2H-upg2-p30", "R2H-upg2-p30-DNI05"},
  "intensityDarkNoisPKRef" -> {"R1H-upg1", "R1H-upg2-lappd", "R1H-upg2-mapmt", "R1H-upg2-mapmt-hLumi", "R1H-upg2-mapmt-noTime", "R1L-upg1", "R2H-upg1", "R2H-upg2-lappd", "R2H-upg2-mapmt", "R2H-upg2-mapmt-hLumi", "R2H-upg2-mapmt-noTime", "R2L-upg1", "R2L-upg2-f122-mapmt", "R2L-upg2-f141-mapmt", "R2L-upg2-mapmt", "R2L-upg2-mapmt-noTime"}
|>;
inputIndex = Association[Flatten[Map[Function[g, Map[#["name"] -> Append[#, "group" -> g[[1]]] &, g[[2]]]], $RICHCalculatorInputGroups]]];

$RICHCalculatorInputLabels = {
  "debug flag", "focal length f", "reference focal length f_ref", "pixel size d", "luminosity factor F_L",
  "time gate \[CapitalDelta]t", "dark-count factor F_D", "other factor (theFctOthers)",
  "dark-count rate ref. I_D,ref", "physics background ref. (o_ref, d_ref)", "refractive index n",
  "\[Sigma]1 {chromatic, focusing, pixel*}", "photons per ring N\[Infinity]", "ring \[Sigma] (typed \[Sigma]_ring)",
  "timing rejection factor R_t", "photodetector area (long)", "photodetector area (short)",
  "band half-width factor k", "sensor", "radiator tag (calcRICHYield)", "occupancy case L/H"};

If[! AssociationQ[$RICHCalculatorCellValues], $RICHCalculatorCellValues = <||>];
If[! AssociationQ[$RICHCalculatorInputWritten], $RICHCalculatorInputWritten = <||>];
If[! AssociationQ[$RICHCalculatorRunRecord], $RICHCalculatorRunRecord = <|"switches" -> <||>, "inputs" -> <||>|>];
printedNotes = {};

RICHCalculatorOption::key = "Unknown control panel key `1`: the value written in the cell is used.";
RICHCalculatorOption::bad = "The control panel value `2` of `1` is not valid; the value written in the cell, `3`, is used.";
RICHCalculatorOption::tags = "The control panel tags `1` cannot be selected (unknown, or LAPPD: BROKEN) and are left out.";
RICHCalculatorInput::name = "Input `1` is not in the list of the control panel ($RICHCalculatorInputGroups): the value written in the cell is used.";
RICHCalculatorInput::bad = "The control panel value `2` of input `1` is not valid (a number, or a list of numbers as long as the written one, is expected); the value written in the cell is used.";

(* ============================== READING THE PANEL ============================== *)
(*the notebook whose panel values the cells read: the evaluation notebook, if it is calculator.nb in a front end*)
calculatorNotebook[] := Module[{nb},
  If[$FrontEnd === Null, Return[None]];
  nb = Quiet @ Check[EvaluationNotebook[], None];
  If[Head[nb] === NotebookObject && Quiet[CurrentValue[nb, {TaggingRules, "RICHProjectCase"}]] === "calculator", nb, None]
];
asAssociation[o_] := Which[AssociationQ[o], o, MatchQ[o, {___Rule}], Association[o], True, <||>];
panelOptions[] := With[{nb = calculatorNotebook[]},
  If[nb === None, <||>, asAssociation[Quiet @ CurrentValue[nb, {TaggingRules, "RICHCalculatorOptions"}]]]];
panelInputs[] := With[{nb = calculatorNotebook[]},
  If[nb === None, <||>, asAssociation[Quiet @ CurrentValue[nb, {TaggingRules, "RICHCalculatorInputs"}]]]];

(*validation of a switch value: the value, or $Failed*)
validValue[k : ("doAllRichCalcFlag" | "richYieldParallel" | "yieldInputsLinked" | "useChromaticRatioOne" |
    "debugPrintEnabledFlag"), v_] := If[BooleanQ[v], v, $Failed];
validValue["numSim", v_] := If[NumericQ[v] && v >= 1 && Round[v] == v, Round[v], $Failed];
validValue["richYieldCacheMode", v_] := If[MemberQ[{"Use", "Refresh", "Off"}, v], v, $Failed];
validValue["pMinTargetSignificance", v_] := If[NumericQ[v] && v > 0, v, $Failed];
validValue["experimentTags", v_] := Module[{bad},
  If[! VectorQ[v, StringQ], Return[$Failed]];
  bad = Complement[v, selectableTags];
  If[bad =!= {}, Message[RICHCalculatorOption::tags, bad]];
  (*in the order of the experimentTags cell*)
  Select[selectableTags, MemberQ[v, #] &]
];
validValue[_, v_] := v;

shortValue[v_List] /; VectorQ[v, StringQ] := ToString[Length[v]] <> " tags";
shortValue[v_] := ToString[v, InputForm];

(*a note when the value used differs from the written one, once per run (RICHCalculatorPrintSettings starts a run)*)
noteOnce[what_String, used_, written_] := If[! MemberQ[printedNotes, {what, used}],
  AppendTo[printedNotes, {what, used}];
  Print[Style[Row[{"control panel: ", what, " = ", used, "   (written in the cell: ", written, ")"}], Darker[Orange]]]];

RICHCalculatorOption[key_String, default_] := Module[{opts, v},
  If[! MemberQ[switchKeys, key], Message[RICHCalculatorOption::key, key]; Return[default]];
  $RICHCalculatorCellValues[key] = default;
  opts = panelOptions[];
  v = If[! TrueQ[Lookup[opts, "usePanel", False]] || ! KeyExistsQ[opts, key], default, validValue[key, opts[key]]];
  If[v === $Failed, Message[RICHCalculatorOption::bad, key, opts[key], default]; v = default];
  $RICHCalculatorRunRecord["switches", key] = <|"written" -> default, "used" -> v|>;
  If[v =!= default, noteOnce[key, shortValue[v], shortValue[default]]];
  v
];

(*input values: panel field (unit of the field) <-> value in the cell (Quantity in its own unit, or number)*)
quantityLikeQ[w_] := QuantityQ[w] || (VectorQ[w, QuantityQ] && Length[w] > 0);
toFieldUnits[w_, entry_] := Which[
  entry["unit"] === None || ! quantityLikeQ[w], w,
  QuantityQ[w], QuantityMagnitude[UnitConvert[w, entry["unit"]]],
  True, QuantityMagnitude[UnitConvert[#, entry["unit"]]] & /@ w];
(*2026-12-01: an exact number typed in the panel (1900) becomes inexact (1900.) when the written value is inexact*)
matchPrecision[v_, w_] := If[! FreeQ[w, _Real] && FreeQ[v, _Real], N[v], v];
fromFieldUnits[x_, w_, entry_] := matchPrecision[Which[
  entry["unit"] === None || ! quantityLikeQ[w], x,
  QuantityQ[w], UnitConvert[Quantity[x, entry["unit"]], QuantityUnit[w]],
  True, MapThread[UnitConvert[Quantity[#1, entry["unit"]], QuantityUnit[#2]] &, {x, w}]], w];
validInputQ[x_, w_] := Which[
  ListQ[w], VectorQ[x, NumericQ] && Length[x] == Length[w],
  True, NumericQ[x] && ! ListQ[x]];
fieldString[x_] := ToString[If[NumericQ[x] && ! IntegerQ[x], N[x], x], InputForm];

RICHCalculatorInput[name_String, written_] := Module[{entry, inputs, x, v},
  entry = Lookup[inputIndex, name, None];
  If[entry === None, Message[RICHCalculatorInput::name, name]; Return[written]];
  $RICHCalculatorInputWritten[name] = written;
  inputs = panelInputs[];
  x = Lookup[inputs, name, None];
  v = Which[
    ! TrueQ[Lookup[panelOptions[], "usePanel", False]] || x === None, written,
    ! validInputQ[x, toFieldUnits[written, entry]], Message[RICHCalculatorInput::bad, name, x]; written,
    True, fromFieldUnits[x, written, entry]];
  $RICHCalculatorRunRecord["inputs", name] = <|"written" -> written, "used" -> v|>;
  If[v =!= written, noteOnce[name, fieldString[x] <> " " <> entry["unitLabel"],
    fieldString[toFieldUnits[written, entry]] <> " " <> entry["unitLabel"]]];
  v
];

(* ============================== DEFAULTS: THE VALUES WRITTEN IN THE CELLS ============================== *)
(* 2026-12-01: the default of a switch or of an input is the value written in its cell, the second argument of
   RICHCalculatorOption / RICHCalculatorInput. RICHCalculatorReadDefaults reads these values from the notebook when
   the panel opens, so the panel shows the right defaults before the cells have run (the copies in this file,
   $RICHCalculatorOptionDefaults and the "default" of each input, are then only a last resort).
   RICHCalculatorWriteDefaults (button "Make the panel values the defaults") writes the values set in the panel into
   those cells, with a comment giving the previous value, so that they become the defaults.
   Only plain values are read and written (numbers, strings, lists, quantities such as 1825*UnitConvert["Millimeters","SI"]);
   a value that needs symbols defined elsewhere is left alone and reported.
   The front end keeps a comment that follows the last argument outside the boxes of the arguments,
   f["name", value(*note*)] -> RowBox[{f, "[", RowBox[{"\"name\"", ",", value}], RowBox[{"(*", note, "*)"}], "]"}]:
   callArgs joins them again. Calls inside comments are ignored. *)
writtenCells = <||>;     (*switch key or input name -> CellObject of the cell that writes it*)
sandboxContext = "RICHCalculatorPanelDefaults`";
layoutQ[b_] := StringQ[b] && StringMatchQ[b, (WhitespaceCharacter | "\[IndentingNewLine]") ...];
commentQ[b_] := MatchQ[b, RowBox[{"(*", ___, "*)"}]];
codeQ[b_] := ! layoutQ[b] && ! commentQ[b];
callArgs[{RowBox[a_List], rest___}] := Join[a, {rest}];
callArgs[{x___}] := {x};
(*argument list of a call: positions of the name and of the value, or None*)
callSlots[args_List] := Module[{n = Length[args], i, j, k},
  i = SelectFirst[Range[n], codeQ[args[[#]]] &, None];
  If[i === None || ! (StringQ[args[[i]]] && StringMatchQ[args[[i]], "\"" ~~ __ ~~ "\""]), Return[None]];
  j = SelectFirst[Range[i + 1, n], codeQ[args[[#]]] &, None];
  If[j === None || args[[j]] =!= ",", Return[None]];
  k = SelectFirst[Range[j + 1, n], codeQ[args[[#]]] &, None];
  If[k === None, None, {i, k}]];
callName[args_List] := With[{sl = callSlots[args]}, If[sl === None, None, Quiet[ToExpression[args[[sl[[1]]]]]]]];
(*the calls in a cell: {function, name, value box}; comments are removed first*)
cellCalls[expr_] := Cases[expr /. RowBox[{"(*", ___, "*)"}] -> "",
  RowBox[{f : ("RICHCalculatorOption" | "RICHCalculatorInput"), "[", inner___, "]"}] /; callSlots[callArgs[{inner}]] =!= None :>
    With[{args = callArgs[{inner}]}, {f, callName[args], args[[callSlots[args][[2]]]]}], Infinity];
(*the content of an Input cell as boxes: a cell kept as plain text (Cell["code", "Input"]) is parsed*)
parseBoxes[code_String] := With[{r = Quiet @ FrontEndExecute[FrontEnd`UndocumentedTestFEParserPacket[code, False]]},
  If[MatchQ[r, {BoxData[_], ___}], r[[1, 1]], {}]];
cellBoxes[c_] := Which[
  MatchQ[c, Cell[BoxData[_], ___]], c[[1, 1]],
  MatchQ[c, Cell[_String, ___]], parseBoxes[c[[1]]],
  True, {}];
(*a value written in a cell, evaluated alone: $Failed when it needs symbols defined elsewhere*)
plainValueQ[v_] := v =!= $Failed && FreeQ[v, s_Symbol /; Context[s] === sandboxContext, {0, Infinity}, Heads -> True];
sandboxValue[x_, form_] := With[{v = Quiet @ Check[
    Block[{$Context = sandboxContext, $ContextPath = {"System`"}}, ToExpression[x, form]], $Failed]},
  If[plainValueQ[v], v, $Failed]];
boxValue[box_] := sandboxValue[box, StandardForm];
textValue[s_String] := sandboxValue[s, InputForm];
clearSandbox[] := With[{p = sandboxContext <> "*"}, Quiet[Remove[p]]];
RICHCalculatorReadDefaults[nb_NotebookObject] := Module[{cells, nSw = 0, nIn = 0},
  writtenCells = <||>;
  cells = Quiet @ Check[Cells[nb, CellStyle -> "Input"], {}];
  Scan[Function[cell, Scan[Function[call, With[{f = call[[1]], name = call[[2]]},
      If[StringQ[name] && ((f === "RICHCalculatorOption" && MemberQ[switchKeys, name]) ||
          (f === "RICHCalculatorInput" && KeyExistsQ[inputIndex, name])),
        With[{v = boxValue[call[[3]]]}, Which[
          v === $Failed, Null,
          f === "RICHCalculatorOption", writtenCells[name] = cell; $RICHCalculatorCellValues[name] = v; nSw++,
          True, writtenCells[name] = cell; $RICHCalculatorInputWritten[name] = v; nIn++]]]]],
    cellCalls[cellBoxes[Quiet @ NotebookRead[cell]]]]], cells];
  clearSandbox[];
  {nSw, nIn}];
RICHCalculatorReadDefaults[_] := {0, 0};

(*the new value as text. It keeps the form of the old one where it can: number*unit (1825.*UnitConvert["Millimeters","SI"])
  and Quantity[magnitude, unit] change only the number; the experiment tags are written as a menu, one tag per line,
  the tags not selected commented out*)
cleanNumber[x_Real] := If[x == 0, 0., N[Round[x, 10^(Floor[Log10[Abs[x]]] - 12)]]];
cleanNumber[x_] := x;
cleanValue[v_] := v /. x_Real :> cleanNumber[x];
numberText[f_, old_String] := With[{g = cleanNumber[N[f]]},
  If[! StringContainsQ[old, "." | "*^"] && g == Round[g], ToString[Round[g]], ToString[g, InputForm]]];
factorOf[v_, r_] := Module[{f = Quiet @ Check[v / r, $Failed]},
  If[QuantityQ[f], f = Quiet @ Check[UnitSimplify[f], f]];
  If[QuantityQ[f], f = Quiet @ Check[QuantityMagnitude[f, "PureUnities"], f]];
  If[NumericQ[f] && Im[f] == 0, f, $Failed]];
(*code scanning (strings and comments skipped): character spans of the comments*)
commentSpans[s_String] := Module[{ch = Characters[s], n, j = 1, c, start, spans = {}},
  n = Length[ch];
  While[j <= n,
    Which[
      ch[[j]] === "\"", j++; While[j <= n && ch[[j]] =!= "\"", If[ch[[j]] === "\\", j++]; j++],
      ch[[j]] === "(" && j < n && ch[[j + 1]] === "*",
        start = j; c = 1; j += 2;
        While[j <= n && c > 0,
          Which[ch[[j]] === "(" && j < n && ch[[j + 1]] === "*", c++; j++,
                ch[[j]] === "*" && j < n && ch[[j + 1]] === ")", c--; j++];
          j++];
        j--; AppendTo[spans, {start, Min[j, n]}]];
    j++];
  spans];
(*the code split at the first top-level separator (one character), or None*)
topLevelSplit[s_String, sep_String] := Module[{ch = Characters[s], n, j = 1, depth = 0, c},
  n = Length[ch];
  While[j <= n,
    Which[
      ch[[j]] === "\"", j++; While[j <= n && ch[[j]] =!= "\"", If[ch[[j]] === "\\", j++]; j++],
      ch[[j]] === "(" && j < n && ch[[j + 1]] === "*",
        c = 1; j += 2;
        While[j <= n && c > 0,
          Which[ch[[j]] === "(" && j < n && ch[[j + 1]] === "*", c++; j++,
                ch[[j]] === "*" && j < n && ch[[j + 1]] === ")", c--; j++];
          j++];
        j--,
      MemberQ[{"[", "{", "("}, ch[[j]]], depth++,
      MemberQ[{"]", "}", ")"}, ch[[j]]], depth--; If[depth < 0, Return[None]],
      depth == 0 && ch[[j]] === sep && ! (sep === "*" && j < n && ch[[j + 1]] === "^"),
        Return[{StringTrim[StringTake[s, j - 1]], StringTrim[StringDrop[s, j]]}]];
    j++];
  None];
(*brackets balanced, outside strings and comments*)
balancedQ[s_String] := Module[{ch = Characters[s], n, j = 1, depth = 0, c},
  n = Length[ch];
  While[j <= n,
    Which[
      ch[[j]] === "\"", j++; While[j <= n && ch[[j]] =!= "\"", If[ch[[j]] === "\\", j++]; j++],
      ch[[j]] === "(" && j < n && ch[[j + 1]] === "*",
        c = 1; j += 2;
        While[j <= n && c > 0,
          Which[ch[[j]] === "(" && j < n && ch[[j + 1]] === "*", c++; j++,
                ch[[j]] === "*" && j < n && ch[[j + 1]] === ")", c--; j++];
          j++];
        j--,
      MemberQ[{"[", "{", "("}, ch[[j]]], depth++,
      MemberQ[{"]", "}", ")"}, ch[[j]]], depth--; If[depth < 0, Return[False]]];
    j++];
  depth == 0];
(*a value as text: {code, trailing comments}*)
trailingSplit[s_String] := Module[{spans = commentSpans[s], e = StringLength[s], sp},
  While[True,
    While[e >= 1 && StringMatchQ[StringTake[s, {e}], WhitespaceCharacter], e--];
    sp = SelectFirst[spans, #[[2]] == e &, None];
    If[e < 1 || sp === None, Break[]];
    e = sp[[1]] - 1];
  {StringTrim[StringTake[s, Max[e, 0]]], StringTake[s, #] & /@ Select[spans, #[[1]] > e &]}];
tagsMenuText[v_List, old_String] := Module[{others},
  others = Complement[DeleteDuplicates @ StringCases[old, "\"" ~~ t : Except["\""] .. ~~ "\"" :> t], $RICHCalculatorAllTags];
  "{\n" <> StringRiffle[Flatten[Map[
      Function[g, Join[{"(*" <> g[[1]] <> "*)"}, If[MemberQ[v, #], "\"" <> # <> "\",", "(*\"" <> # <> "\",*)"] & /@ g[[2]]]],
      If[others === {}, $RICHCalculatorTagGroups, Append[$RICHCalculatorTagGroups, {"other tags", others}]]]], "\n"] <>
    "\nNothing(*the list ends here: comment or uncomment whole lines*)}"];
newValueText[old_String, v_, name_String] := Module[{code = StringTrim[old], parts, a, r, f},
  If[name === "experimentTags" && VectorQ[v, StringQ], Return[tagsMenuText[v, code]]];
  (*number * unit*)
  parts = topLevelSplit[code, "*"];
  If[parts =!= None && (a = textValue[parts[[1]]]; NumericQ[a]),
    r = textValue[parts[[2]]];
    f = If[r === $Failed, $Failed, factorOf[v, r]];
    If[f =!= $Failed, Return[numberText[f, parts[[1]]] <> "*" <> parts[[2]]]]];
  (*Quantity[magnitude, unit]*)
  If[QuantityQ[v] && StringMatchQ[code, "Quantity[" ~~ __ ~~ "]"] && balancedQ[StringTake[code, {10, -2}]],
    parts = topLevelSplit[StringTake[code, {10, -2}], ","];
    If[parts =!= None,
      r = textValue["Quantity[1, " <> parts[[2]] <> "]"];
      f = If[r === $Failed, $Failed, factorOf[v, r]];
      If[f =!= $Failed, Return["Quantity[" <> numberText[f, parts[[1]]] <> ", " <> parts[[2]] <> "]"]]]];
  ToString[cleanValue[v], InputForm]];
(*the new value with the note of the panel; an older note of the panel is dropped, other comments that follow the value are kept*)
panelNoteTextQ[c_String] := StringStartsQ[StringTrim[StringTake[c, {3, -3}]], "control panel"];
newValueWithNote[old_String, v_, name_String, note_String] := With[{parts = trailingSplit[old]},
  newValueText[parts[[1]], v, name] <> "(*" <> note <> "*)" <> StringJoin[Select[parts[[2]], ! panelNoteTextQ[#] &]]];
(*boxes <-> text, through the front end*)
boxText[b_] := With[{r = Quiet @ FrontEndExecute[FrontEnd`ExportPacket[BoxData[b], "InputText"]]},
  If[MatchQ[r, {_String, ___}], r[[1]], $Failed]];
textBoxes[s_String] := With[{r = Quiet @ FrontEndExecute[FrontEnd`UndocumentedTestFEParserPacket[s, False]]},
  If[MatchQ[r, {BoxData[_], ___}], r[[1, 1]], $Failed]];
panelNoteQ[b_] := commentQ[b] && With[{t = boxText[b]}, StringQ[t] && StringLength[t] >= 4 && panelNoteTextQ[StringTrim[t]]];
(*the call f[name, value] in a cell expression with the new value and the note; calls inside comments are not touched*)
replaceCallValue[expr_, f_String, name_String, v_, note_String] := expr /. {
  cm : RowBox[{"(*", ___, "*)"}] :> cm,
  RowBox[{f, "[", inner___, "]"}] /; callName[callArgs[{inner}]] === name :>
    Module[{args = callArgs[{inner}], k, old, newBox},
      k = callSlots[args][[2]];
      old = boxText[args[[k]]];
      newBox = If[StringQ[old], textBoxes[newValueWithNote[old, v, name, note]], $Failed];
      If[newBox === $Failed, RowBox[{f, "[", inner, "]"}],
        RowBox[{f, "[", RowBox[Join[args[[;; k - 1]], {newBox}, DeleteCases[args[[k + 1 ;;]], _?panelNoteQ]]], "]"}]]]};
(*plain-text cells: characters {start, end} of the value in f["name", value] (outside comments), or None*)
callValueSpan[s_String, f_String, name_String] := Module[{m, n = StringLength[s], ch, j, depth = 0, start, stop, spans},
  spans = commentSpans[s];
  m = Select[StringPosition[s, RegularExpression[f <> "\\[\\s*\"" <> name <> "\"\\s*,\\s*"]],
    Function[p, NoneTrue[spans, #[[1]] <= p[[1]] <= #[[2]] &]]];
  If[Length[m] != 1, Return[None]];
  ch = Characters[s]; start = m[[1, 2]] + 1; j = start;
  While[j <= n,
    Which[
      ch[[j]] === "\"", j++; While[j <= n && ch[[j]] =!= "\"", If[ch[[j]] === "\\", j++]; j++],
      ch[[j]] === "(" && j < n && ch[[j + 1]] === "*",
        Module[{c = 1}, j += 2;
          While[j <= n && c > 0,
            Which[ch[[j]] === "(" && j < n && ch[[j + 1]] === "*", c++; j++,
                  ch[[j]] === "*" && j < n && ch[[j + 1]] === ")", c--; j++];
            j++];
          j--],
      MemberQ[{"[", "{", "("}, ch[[j]]], depth++,
      MemberQ[{"]", "}", ")"}, ch[[j]]], If[depth == 0, Break[]]; depth--];
    j++];
  If[j > n, Return[None]];
  stop = j - 1;
  While[stop >= start && StringMatchQ[ch[[stop]], WhitespaceCharacter], stop--];
  If[stop < start, None, {start, stop}]];
(*one change written into a cell expression (boxes, or plain text)*)
writeIntoCell[c_, chg_, note_String] := Which[
  MatchQ[c, Cell[BoxData[_], ___]],
    replaceCallValue[c, chg["function"], chg["name"], chg["value"], note <> chg["was"]],
  MatchQ[c, Cell[_String, ___]],
    With[{span = callValueSpan[c[[1]], chg["function"], chg["name"]]},
      If[span === None, c,
        ReplacePart[c, 1 -> StringReplacePart[c[[1]],
          newValueWithNote[StringTake[c[[1]], span], chg["value"], chg["name"], note <> chg["was"]], span]]]],
  True, c];
(*a cell replaced in place (the selection moves to it); CellGroupingRules, added by NotebookRead, is not written back*)
replaceCell[cell_CellObject, new_Cell] := Module[{nb = Quiet @ ParentNotebook[cell]},
  If[Head[nb] =!= NotebookObject, Return[$Failed]];
  SelectionMove[cell, All, Cell];
  NotebookWrite[nb, DeleteCases[new, CellGroupingRules -> _], All]];
sameValueQ[a_, b_] := a === b || TrueQ[Quiet[a == b]];
commentText[v_] := If[VectorQ[v, StringQ], StringRiffle[v, ", "], StringReplace[ToString[cleanValue[v], InputForm], "\"" -> ""]];
RICHCalculatorWriteDefaults[nb_NotebookObject, confirm_ : True] := Module[{opts, inputs, changes, toWrite, notFound, byCell, note,
    done = {}, failed = {}},
  RICHCalculatorReadDefaults[nb];
  opts = asAssociation[Quiet @ CurrentValue[nb, {TaggingRules, "RICHCalculatorOptions"}]];
  inputs = asAssociation[Quiet @ CurrentValue[nb, {TaggingRules, "RICHCalculatorInputs"}]];
  changes = Join[
    Map[Function[k, With[{pv = If[KeyExistsQ[opts, k], Quiet[validValue[k, opts[k]]], $Failed], wv = Lookup[$RICHCalculatorCellValues, k, $Failed]},
      If[pv === $Failed || wv === $Failed || sameValueQ[pv, wv], Nothing,
        <|"name" -> k, "function" -> "RICHCalculatorOption", "value" -> pv, "old" -> shortValue[wv], "new" -> shortValue[pv],
          "was" -> StringTrim[commentText[wv]]|>]]],
      switchKeys],
    KeyValueMap[Function[{name, x}, With[{entry = Lookup[inputIndex, name, None], w = Lookup[$RICHCalculatorInputWritten, name, $Failed]},
      If[entry === None || w === $Failed || ! validInputQ[x, toFieldUnits[w, entry]], Nothing,
        With[{v = fromFieldUnits[x, w, entry]}, If[sameValueQ[v, w], Nothing,
          <|"name" -> name, "function" -> "RICHCalculatorInput", "value" -> v,
            "old" -> fieldString[toFieldUnits[w, entry]] <> " " <> entry["unitLabel"],
            "new" -> fieldString[x] <> " " <> entry["unitLabel"],
            "was" -> StringTrim[fieldString[toFieldUnits[w, entry]] <> " " <> entry["unitLabel"]]|>]]]]],
      inputs]];
  toWrite = Select[changes, KeyExistsQ[writtenCells, #["name"]] &];
  notFound = Complement[changes, toWrite];
  If[changes === {},
    If[TrueQ[confirm], MessageDialog["The panel values are the same as the defaults written in the cells: nothing to write."]];
    Return[{}]];
  If[TrueQ[confirm] && ! TrueQ[ChoiceDialog[Column[{
      Style["Make these panel values the defaults? They are written into their cells of the notebook:", Bold],
      Grid[Prepend[{#["name"], #["old"], "\[RightArrow]", #["new"]} & /@ toWrite, Style[#, Gray] & /@ {"", "default now", "", "new default"}],
        Alignment -> Left, Spacings -> {1.5, 0.3}],
      If[notFound === {}, Nothing, Style["Not written (the value in the cell is not a plain value, or the cell was not found): " <>
        StringRiffle[#["name"] & /@ notFound, ", "], Darker[Orange]]],
      Style["The input fields so written are then cleared (the value is now the written one). Save the notebook to keep the change.", Gray]},
      Spacings -> 1], WindowTitle -> "RICH calculator: new defaults"]],
    Return[{}]];
  note = "control panel " <> DateString[{"Year", "-", "Month", "-", "Day"}] <> ": was ";
  byCell = GroupBy[toWrite, writtenCells[#["name"]] &];
  KeyValueMap[Function[{cell, chs}, Module[{old = Quiet @ NotebookRead[cell], new},
      new = Fold[Function[{e, chg}, writeIntoCell[e, chg, note]], old, chs];
      If[Head[old] === Cell && new =!= old && Quiet[ParentNotebook[cell]] === nb && replaceCell[cell, new] =!= $Failed,
        done = Join[done, chs], failed = Join[failed, chs]]]],
    byCell];
  clearSandbox[];
  failed = Join[failed, notFound];
  (*the input fields written are cleared: the panel then shows the new written value*)
  Scan[If[#["function"] === "RICHCalculatorInput", CurrentValue[nb, {TaggingRules, "RICHCalculatorInputs", #["name"]}] = Inherited] &, done];
  RICHCalculatorReadDefaults[nb];
  If[TrueQ[confirm], MessageDialog[Column[{
    ToString[Length[done]] <> " default(s) written into the cells" <> If[failed === {}, ".", "; not written: " <> StringRiffle[#["name"] & /@ failed, ", "] <> "."],
    "Save the notebook to keep them."}]]];
  #["name"] & /@ done
];
RICHCalculatorWriteDefaults[_, ___] := $Failed;

(* ============================== PRINT AND EXPORT ============================== *)
writtenFieldValue[name_] := With[{entry = inputIndex[name]},
  If[KeyExistsQ[$RICHCalculatorInputWritten, name], toFieldUnits[$RICHCalculatorInputWritten[name], entry], entry["default"]]];
settingsRows[] := Module[{opts = panelOptions[], inputs = panelInputs[], use, sw, in},
  use = TrueQ[Lookup[opts, "usePanel", False]];
  sw = Map[Function[k, With[{pv = Lookup[opts, k, Missing[]], cv = Lookup[$RICHCalculatorCellValues, k, $RICHCalculatorOptionDefaults[k]]},
      {k, If[MissingQ[pv], "-", shortValue[pv]], shortValue[cv], If[use && ! MissingQ[pv] && pv =!= cv, "panel", ""]}]], switchKeys];
  in = KeyValueMap[Function[{name, x}, With[{entry = Lookup[inputIndex, name, None]},
      If[entry === None, Nothing, {name, fieldString[x] <> " " <> entry["unitLabel"],
        fieldString[writtenFieldValue[name]] <> " " <> entry["unitLabel"], If[use, "panel", "not used (panel values off)"]}]]], inputs];
  <|"use" -> use, "switches" -> sw, "inputs" -> in|>
];
(* 2026-11-30: new run tag at the start of each run of the CALCULATOR BODY. The export cells name
   their files with thisTimeStamp = theTimeStamp <> "--" <> (microseconds since t0 + 10^12), defined
   in LoadProject.wl; theTimeStamp and t0 were set by SETUP only, so every run of a session got the
   time of SETUP in its file names. *)
newRunTimeStamp[] := Module[{ts = myNotebookInit`timeStamp},
  If[! StringQ[ts], ts = DateString[{"--", "Year", "-", "Month", "-", "Day", "--", "Hour", "Minute", "Second"}]];
  Global`theTimeStamp = ts;
  Global`t0 = AbsoluteTime[];
  ts];
RICHCalculatorPrintSettings[] := Module[{rows = settingsRows[], stamp = newRunTimeStamp[]},
  printedNotes = {};
  $RICHCalculatorRunRecord = <|"switches" -> <||>, "inputs" -> <||>|>;
  Print[Panel[Column[{
    Style["control panel settings for this run", Bold, 13],
    Row[{"run tag of the exported files: ", Style[stamp, Bold]}],
    Row[{"use panel values: ", If[rows["use"], Style["yes", Bold, Darker[Green]], Style["no: every cell uses the value written in it", Bold, Red]],
      "      stop after SETUP: ", If[TrueQ[Lookup[panelOptions[], "stopAfterSetup", True]], "yes", "no"]}],
    Grid[Prepend[rows["switches"], Style[#, Bold] & /@ {"switch", "panel", "written in the cell", "used"}],
      Alignment -> Left, Spacings -> {2, 0.3}, Dividers -> {None, {2 -> GrayLevel[0.8]}}],
    If[rows["inputs"] === {}, Style["input data: no value set in the panel (the cells use the written values)", Gray],
      Grid[Prepend[rows["inputs"], Style[#, Bold] & /@ {"input set in the panel", "panel", "written in the cell", "used"}],
        Alignment -> Left, Spacings -> {2, 0.3}, Dividers -> {None, {2 -> GrayLevel[0.8]}}]],
    Style["written values: last evaluation of each cell in this session (otherwise the values of 2026-11-29)", Gray, 10]
  }, Spacings -> 0.8], Background -> RGBColor[1, 0.97, 0.9]]];
];
displayString[v_, entry_] := Module[{x = toFieldUnits[v, entry]},
  fieldString[x] <> If[entry["unitLabel"] === "", "", " " <> entry["unitLabel"]]];
RICHCalculatorExportSettings[base_String] := Module[{file = base <> "--panel-settings.txt", rec = $RICHCalculatorRunRecord, lines},
  lines = Join[
    {"RICH calculator: control panel settings of this run",
     "date: " <> DateString[{"Year", "-", "Month", "-", "Day", "--", "Hour", ":", "Minute", ":", "Second"}],
     "notebook: " <> With[{nb = calculatorNotebook[]}, If[nb === None, "-", Quiet @ Check[NotebookFileName[nb], "-"]]],
     "use panel values: " <> ToString[TrueQ[Lookup[panelOptions[], "usePanel", False]]],
     "", "switches (key | used | written in the cell | *: set in the panel)"},
    KeyValueMap[Function[{k, r}, StringRiffle[{k, shortValue[r["used"]], shortValue[r["written"]], If[r["used"] =!= r["written"], "*", ""]}, " | "]],
      KeySort[rec["switches"]]],
    {"", "input data (name | used | written in the cell | *: set in the panel)"},
    KeyValueMap[Function[{n, r}, With[{entry = inputIndex[n]},
      StringRiffle[{n, displayString[r["used"], entry], displayString[r["written"], entry], If[r["used"] =!= r["written"], "*", ""]}, " | "]]],
      rec["inputs"]],
    {"", "calculated, not settable: N, sigma_chr and n from calcRICHYield (yieldInputsLinked), sigma_pix = d/(f Sqrt[12]) in doSetExperiment"}];
  Export[file, StringRiffle[lines, "\n"], "Text"]
];

(* ============================== INPUTS OF ONE TAG ============================== *)
(*2026-12-01: the record of the tag in experimentTable (calculator.nb, detector design > CALC ALL EXPERIMENTS), joined to
  experimentDefaults as experimentArgs does; "written" holds the right-hand side as written (:> keeps it unevaluated)*)
RICHCalculatorTagInputs[tag_String] := Module[{table, defaults, keys, rules},
  table = Quiet @ Symbol["Global`experimentTable"];
  defaults = Quiet @ Symbol["Global`experimentDefaults"];
  keys = Quiet @ Symbol["Global`doSetExperimentKeys"];
  If[! AssociationQ[table] || ! AssociationQ[defaults] || ! ListQ[keys], Return[Missing["NotDefined", "experimentTable"]]];
  If[! KeyExistsQ[table, tag], Return[Missing["UnknownTag", tag]]];
  rules = Normal[Join[defaults, table[tag]]];
  Table[With[{key = keys[[i]]}, With[{written = FirstCase[rules, (Rule | RuleDelayed)[key, v_] :> HoldForm[v], Missing["NotSet", key]]},
    <|"index" -> i, "key" -> key, "label" -> If[i <= Length[$RICHCalculatorInputLabels], $RICHCalculatorInputLabels[[i]], key],
      "written" -> written, "value" -> If[MissingQ[written], written, Quiet[ReleaseHold[written]]]|>]],
    {i, 2, Length[keys]}]
];
writtenString[HoldForm[e_]] := StringReplace[ToString[Unevaluated[e], InputForm], "Global`" -> ""];
(*a value that still contains symbols of the notebook (Global`): its cells were not evaluated*)
notEvaluatedQ[v_] := ! FreeQ[HoldComplete[v], _Symbol?(Function[s, Context[Unevaluated[s]] === "Global`", HoldAll]), Heads -> True];
tagInputsView[tag_] := Module[{inputs},
  inputs = If[StringQ[tag], RICHCalculatorTagInputs[tag], Missing["NoTag"]];
  If[MissingQ[inputs], Return[Style[Switch[inputs[[1]],
    "NotDefined", "experimentTable is not defined yet: Run the CALCULATOR BODY (or evaluate INPUT DATA and detector design > CALC ALL EXPERIMENTS)",
    "UnknownTag", "this tag is not in experimentTable",
    _, "no inputs for this tag"], Gray]]];
  Column[{
    Grid[Prepend[Map[Function[r, With[{w = writtenString[r["written"]], v = r["value"]}, {
        Style[r["index"], Gray], Tooltip[r["label"], r["key"]],
        Tooltip[Style[If[StringLength[w] > 48, StringTake[w, 46] <> "\[Ellipsis]", w], "Program", 10], w],
        If[notEvaluatedQ[v], Tooltip[Style[Short[v, 1], GrayLevel[0.6]], "contains symbols without a value: evaluate the INPUT DATA cells"], Short[v, 1]]}]], inputs],
      Style[#, Bold] & /@ {"#", "input", "written in experimentTable", "value now"}],
      Alignment -> {Left, Center}, Spacings -> {1.5, 0.4}, Dividers -> {None, {2 -> GrayLevel[0.8]}}],
    Style["* the pixel term is recomputed by doSetExperiment as d/(f Sqrt[12]) from inputs 2 and 4", Gray, 10]}]
];

(* ============================== PANEL ============================== *)
(*missing panel values: the values written in the cells (last evaluation in this session) or the defaults*)
initialValue[k_] := Lookup[$RICHCalculatorCellValues, k, $RICHCalculatorOptionDefaults[k]];
initializePanelOptions[nb_NotebookObject] := Module[{o},
  o = asAssociation[Quiet @ CurrentValue[nb, {TaggingRules, "RICHCalculatorOptions"}]];
  KeyValueMap[Function[{k, v}, If[! KeyExistsQ[o, k], CurrentValue[nb, {TaggingRules, "RICHCalculatorOptions", k}] = initialValue[k]]],
    $RICHCalculatorOptionDefaults];
];
initializePanelOptions[_] := Null;

(*the action of the Run button (System functions only, so that it works in a saved cell output)*)
runBodyAction = HoldComplete[
  If[FreeQ[Notebooks[], calcPanelButtonNB], MessageDialog["the notebook of this panel is not open"],
    If[Length[DownValues[RICHCalculatorPanel`RICHCalculatorOption]] == 0,
      MessageDialog["The packages are not loaded in this kernel: evaluate SETUP first (Evl Ini)."],
      With[{cpCells = Cells[calcPanelButtonNB, CellTags -> "RICHCalculatorBody"]},
        If[cpCells === {}, MessageDialog["no Title cell with the cell tag RICHCalculatorBody"],
          SelectionMove[First[cpCells], All, CellGroup]; SelectionEvaluate[calcPanelButtonNB]]]]]];

(*shown in the panel title: tells which version of this file built the panel*)
panelVersion = "2027-01-02 15:00";
(*the panel template: calcPanelNB / calcPanelButtonNB stand for the notebook the panel acts on, calcPanelWindowButtons for the buttons
  Minimize and Close at the end of the title line (2027-01-02, only in the window)*)
panelTemplate[] := (With[{
    groups = $RICHCalculatorTagGroups,
    allTags = $RICHCalculatorAllTags,
    selTags = selectableTags,
    defaults = $RICHCalculatorOptionDefaults,
    inputGroups = $RICHCalculatorInputGroups,
    resetKeys = switchKeys,
    tagUse = inputTagUse,
    runAction = runBodyAction,
    panelVersion = panelVersion,
    selBg = RGBColor[0.10, 0.33, 0.72], offBg = GrayLevel[0.95], offFg = GrayLevel[0.35], naFg = GrayLevel[0.72]},
  Hold[Module[{cpCtl, cpSetter, cpCheck, cpCellNote, cpTagBox, cpTagGrid, cpInputRow, cpInputGroup},
    cpCtl[k_] := Dynamic[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", k}]];
    (*choice buttons: the selected one is dark blue with bold white text, the others light grey*)
    cpSetter[k_, choices_List] := Row[Map[Function[ch, With[{v = If[Head[ch] === Rule, First[ch], ch], lbl = If[Head[ch] === Rule, Last[ch], ToString[ch]]},
      Button[Dynamic[Style[lbl, If[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", k}] === v, Directive[Bold, White], offFg]]],
        CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", k}] = v,
        Background -> Dynamic[If[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", k}] === v, selBg, offBg]],
        ImageSize -> All]]], choices], " "];
    (*check boxes: the label is bold dark blue when ticked, light grey when not*)
    cpCheck[k_, lbl_String] := Row[{Checkbox[cpCtl[k]], Dynamic[Style[" " <> lbl,
      If[TrueQ[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", k}]], Directive[Bold, selBg], GrayLevel[0.6]]]]}];
    (*value written in the cell, when it differs from the panel value (known after the cell was evaluated in this session)*)
    cpCellNote[k_] := Dynamic[With[{cv = RICHCalculatorPanel`$RICHCalculatorCellValues,
        pv = CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", k}]},
      If[AssociationQ[cv] && KeyExistsQ[cv, k] && cv[k] =!= pv,
        Style["   cell: " <> If[ListQ[cv[k]], ToString[Length[cv[k]]] <> " tags", ToString[cv[k], InputForm]], Darker[Orange]], ""]]];
    (*one experiment tag*)
    cpTagBox[t_String, enabled_] := Row[{
      Checkbox[Dynamic[MemberQ[Replace[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}], Except[_List] -> {}], t],
        Function[cpVal, With[{cpCur = Replace[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}], Except[_List] -> {}]},
          CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}] =
            If[TrueQ[cpVal], Select[selTags, MemberQ[Append[cpCur, t], #] &], DeleteCases[cpCur, t]]]]],
        Enabled -> enabled],
      Dynamic[Style[" " <> t, Which[
        MemberQ[Replace[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}], Except[_List] -> {}], t], Directive[Bold, selBg],
        enabled, offFg, True, naFg]]]}];
    (*the tags of one group, four per row, and the buttons all / none of the group*)
    cpTagGrid[{lbl_, tags_, enabled_}] := {Style[lbl, If[enabled, GrayLevel[0.2], naFg]],
      Grid[Partition[cpTagBox[#, enabled] & /@ tags, UpTo[4]], Alignment -> Left, Spacings -> {1.5, 0.3}],
      If[enabled, Row[{
        Button["all", CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}] =
          With[{cpCur = Replace[CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}], Except[_List] -> {}]},
            Select[selTags, MemberQ[Join[cpCur, tags], #] &]], ImageSize -> All],
        Button["none", CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}] =
          DeleteCases[Replace[CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}], Except[_List] -> {}],
            Alternatives @@ tags], ImageSize -> All]}, " "],
        Style["no calcRICHYield configuration", naFg]]};
    (*one input: label, value written in the cell, field (empty: the written value is used), unit, clear*)
    cpInputRow[e_] := With[{name = e["name"], unitLabel = e["unitLabel"], note = e["note"], used = Lookup[tagUse, e["name"], {}]}, {
      Tooltip[Style[e["label"], GrayLevel[0.2]], name <> If[note === "", "", "\n" <> note] <>
        If[used === {}, "", "\nused directly by " <> ToString[Length[used]] <> " tags: " <> StringRiffle[used, ", "]]],
      Dynamic[Style[RICHCalculatorPanel`Private`fieldString[RICHCalculatorPanel`Private`writtenFieldValue[name]], GrayLevel[0.45]]],
      InputField[Dynamic[Replace[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorInputs", name}], Inherited -> Null],
          Function[cpX, CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorInputs", name}] = If[cpX === Null || cpX === "", Inherited, cpX]]],
        Expression, FieldSize -> 9, FieldHint -> "written",
        Background -> Dynamic[If[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorInputs", name}] === Inherited, White, RGBColor[1, 0.93, 0.75]]]],
      Style[unitLabel, GrayLevel[0.4]],
      Tooltip[Button["\[Times]", CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorInputs", name}] = Inherited,
        Appearance -> "Frameless", ImageSize -> All], "clear: use the written value"]}];
    (*one group of inputs, in an opener that shows how many values are set*)
    cpInputGroup[{glbl_, entries_}] := With[{names = #["name"] & /@ entries, openKey = "open: " <> glbl},
      OpenerView[{
        Dynamic[Row[{Style[glbl, Bold], With[{cpN = Count[names, cpNm_ /; CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorInputs", cpNm}] =!= Inherited]},
          If[cpN > 0, Style["   " <> ToString[cpN] <> " set", Bold, Darker[Orange]], Style["   " <> ToString[Length[names]] <> " values", Gray]]]}]],
        Grid[Prepend[cpInputRow /@ entries, Style[#, GrayLevel[0.4], 10] & /@ {"", "written", "set here", "", ""}],
          Alignment -> {Left, Center}, Spacings -> {1.2, 0.25}]},
        Dynamic[TrueQ[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", openKey}]],
          (CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", openKey}] = #) &]]];
    Panel[Column[{
      Row[{Style["RICH calculator control", Bold, 14], Style["   panel version " <> panelVersion, Gray, 9], "          ", calcPanelWindowButtons}],
      Row[{
        Button[Style["  Run CALCULATOR BODY  ", Bold, White], runAction, Method -> "Queued", Background -> selBg, ImageSize -> All],
        "   ",
        Button["Stop", FrontEndExecute[FrontEndToken["EvaluatorAbort"]], Evaluator -> None],
        "   ",
        Dynamic[With[{cpF = Quiet@Check[FileNameTake[NotebookFileName[calcPanelNB]], $Failed]},
          If[StringQ[cpF], Style[cpF, "Program", Gray], Style["notebook not saved yet", Gray]]]]}],
      (*2026-12-01: the defaults buttons under the Run button (they were at the bottom of the panel, out of view)*)
      Row[{
        Button["Make the panel values the defaults",
          If[Length[DownValues[RICHCalculatorPanel`RICHCalculatorWriteDefaults]] > 0,
            RICHCalculatorPanel`RICHCalculatorWriteDefaults[calcPanelButtonNB], MessageDialog["evaluate SETUP first"]],
          Method -> "Queued", ImageSize -> All],
        "   ",
        Button["Reset switches to the defaults",
          With[{cv = RICHCalculatorPanel`$RICHCalculatorCellValues},
            Scan[Function[k, CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", k}] =
              If[AssociationQ[cv] && KeyExistsQ[cv, k], cv[k], defaults[k]]], resetKeys]], ImageSize -> All]}],
      Grid[{
        {"use panel values", cpCheck["usePanel", "in use"], Style["untick: every cell uses the value written in it", Gray]},
        {"stop after SETUP", cpCheck["stopAfterSetup", "on"], Style["Evaluate Notebook stops at the CONTROL PANEL cell", Gray]},
        {"diagnostics", Row[{cpCheck["debugPrintEnabledFlag", "print diagnostics (debugPrintEnabledFlag)"], cpCellNote["debugPrintEnabledFlag"]}],
          Style["debugPrint / debugPrintD of the cells, and the debug tables of doCalcAllExperiment", Gray]},
        {"calcRICHYield", Row[{cpCheck["doAllRichCalcFlag", "run the configurations (doAllRichCalcFlag)"], cpCellNote["doAllRichCalcFlag"]}],
          Style["SOME PRELIMINARY CALCULATIONS", Gray]},
        {"numSim", Row[{cpSetter["numSim", {100, 1000, 10000}], "   ", InputField[cpCtl["numSim"], Number, FieldSize -> 7], cpCellNote["numSim"]}],
          Style["Monte Carlo photons per configuration", Gray]},
        {"yield cache", Row[{cpSetter["richYieldCacheMode", {"Use" -> "Use stored", "Refresh" -> "Refresh", "Off" -> "Off"}], cpCellNote["richYieldCacheMode"]}],
          Style["richYieldCacheMode, output/richYieldCache", Gray]},
        {"", Row[{cpCheck["richYieldParallel", "parallel subkernels (richYieldParallel)"], cpCellNote["richYieldParallel"]}],
          Style["no printout or files of the configurations", Gray]},
        {"yield inputs", Row[{cpCheck["yieldInputsLinked", "linked to calcRICHYield (yieldInputsLinked)"], cpCellNote["yieldInputsLinked"]}],
          Style["N, \[Sigma]_chr and n; TO CHECK overrides keep the typed value", Gray]},
        {"chromatic model", Row[{cpSetter["useChromaticRatioOne", {False -> "saved fit of each experiment", True -> "ratio = 1 (\[Gamma] \[Rule] \[Infinity])"}], cpCellNote["useChromaticRatioOne"]}],
          (*2027-01-02 (owner): no note here on the experiments without a saved fit: the run makes the fit of every chosen experiment
            (makeAllChromaFits) and prints, for each one, which fit it uses (setChromaFit in calculator.nb)*)
          Style["useChromaticRatioOne", Gray]},
        {"target significance", Row[{cpSetter["pMinTargetSignificance", {3, 5}], "   ", InputField[cpCtl["pMinTargetSignificance"], Number, FieldSize -> 5],
            cpCellNote["pMinTargetSignificance"]}],
          Style["pMinTargetSignificance (pMin thresholds, table and plots)", Gray]},
        {"experiment tags", Row[{
            Dynamic[Style[ToString[Length[Replace[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}], Except[_List] -> {}]]] <>
              " of " <> ToString[Length[selTags]] <> " selected", Bold]], "   ",
            Button["cell default", CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}] =
              With[{cv = RICHCalculatorPanel`$RICHCalculatorCellValues},
                If[AssociationQ[cv] && ListQ[Lookup[cv, "experimentTags", None]], cv["experimentTags"], defaults["experimentTags"]]], ImageSize -> All],
            " ", Button["all", CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}] = selTags, ImageSize -> All],
            " ", Button["none", CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}] = {}, ImageSize -> All],
            cpCellNote["experimentTags"]}],
          Style["experimentTags (do calculations allCalcAllExperiments)", Gray]}
      }, Alignment -> {Left, Center}, Spacings -> {2, 0.6}],
      Grid[cpTagGrid /@ groups, Alignment -> {Left, Top}, Spacings -> {2, 0.8}, Dividers -> {None, All}, FrameStyle -> GrayLevel[0.85]],
      Column[{
        Row[{Style["input data", Bold, 13], Style["   empty field: the value written in the cell is used; values in the unit shown", Gray, 10]}],
        Column[cpInputGroup /@ inputGroups, Spacings -> 0.4],
        Row[{Button["Clear input values", CurrentValue[calcPanelButtonNB, {TaggingRules, "RICHCalculatorInputs"}] = Inherited, ImageSize -> All],
          Style["   calculated, not settable: N, \[Sigma]_chr, n (calcRICHYield); \[Sigma]_pix = d/(f\[Sqrt]12)", Gray, 10]}]}, Spacings -> 0.5],
      OpenerView[{Style["inputs of one tag (read-only)", Bold],
        Column[{
          Row[{PopupMenu[cpCtl["viewTag"], allTags], "   ",
            Dynamic[If[MemberQ[Replace[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "experimentTags"}], Except[_List] -> {}],
                CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "viewTag"}]],
              Style["selected for the run", Darker[Green]], Style["not selected", Gray]]]}],
          Dynamic[If[Length[DownValues[RICHCalculatorPanel`Private`tagInputsView]] > 0,
            RICHCalculatorPanel`Private`tagInputsView[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "viewTag"}]],
            Style["evaluate SETUP to see the inputs", Gray]]],
          Style["the tag inputs are written in experimentTable (detector design > CALC ALL EXPERIMENTS; # = argument of doSetExperiment, the key is in the tooltip of the input); their symbols are set in INPUT DATA", Gray, 10]
        }, Spacings -> 0.8]},
        Dynamic[TrueQ[CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "viewOpen"}]],
          (CurrentValue[calcPanelNB, {TaggingRules, "RICHCalculatorOptions", "viewOpen"}] = #) &]],
      Style["defaults: the values written in the cells (second argument of RICHCalculatorOption / RICHCalculatorInput); \"Make the panel values the defaults\" writes the values set here into those cells (save the notebook afterwards)", Gray, 10],
      Style["the cells read these values with RICHCalculatorOption[key, written value] and RICHCalculatorInput[name, written value]; a value that differs from the written one is printed by its cell", Gray, 10],
      Style["switches, tags and inputs of this panel: src/calculatorPanel.wl", Gray, 10]
    }, Spacings -> 1.0]]]]
] /. HoldComplete[cpCode_] :> cpCode);

panelTitle[nb_] := "RICH calculator control - " <> Quiet@Check[FileNameTake[NotebookFileName[nb]], "notebook"];

(*2027-01-02 (owner): what the window shows, as in the optics panel: the panel, or one line when it is minimized. The window remembers it
  in its own TaggingRules ("RICHCalculatorPanelMinimized"). Inside the window, ButtonNotebook[] and EvaluationNotebook[] are the window
  itself, not the notebook the panel acts on*)
windowPanel[nb_NotebookObject] := With[{
    full = Pane[ReleaseHold[panelTemplate[] /. {HoldPattern[calcPanelNB] -> nb, HoldPattern[calcPanelButtonNB] -> nb,
        HoldPattern[calcPanelWindowButtons] -> Row[{
          Button["Minimize", CurrentValue[ButtonNotebook[], {TaggingRules, "RICHCalculatorPanelMinimized"}] = True, ImageSize -> All],
          " ",
          Button["Close", NotebookClose[ButtonNotebook[]], ImageSize -> All]}]}],
      ImageSize -> {All, UpTo[820]}, Scrollbars -> {False, Automatic}, AppearanceElements -> None],
    bar = Panel[Row[{Style["RICH calculator control", Bold, 12], "     ",
      Button["Expand", CurrentValue[ButtonNotebook[], {TaggingRules, "RICHCalculatorPanelMinimized"}] = False, ImageSize -> All],
      " ",
      Button["Stop", FrontEndExecute[FrontEndToken["EvaluatorAbort"]], Evaluator -> None, ImageSize -> All],
      " ",
      Button["Close", NotebookClose[ButtonNotebook[]], ImageSize -> All]}]]},
  Dynamic[If[TrueQ[CurrentValue[EvaluationNotebook[], {TaggingRules, "RICHCalculatorPanelMinimized"}]], bar, full]]
];

RICHCalculatorOpenPanel[nb_NotebookObject, rebuild_ : True] := Module[{title = panelTitle[nb], open},
  If[$FrontEnd === Null, Return[$Failed]];
  open = Select[Notebooks[], Quiet[CurrentValue[#, WindowTitle]] === title &];
  If[open =!= {} && ! TrueQ[rebuild], SetSelectedNotebook[First[open]]; Return[First[open]]];
  Scan[NotebookClose, open];
  RICHCalculatorReadDefaults[nb];(*2026-12-01: the defaults are read from the cells*)
  initializePanelOptions[nb];
  CreatePalette[windowPanel[nb],
    WindowTitle -> title, Saveable -> False, WindowMargins -> {{Automatic, 20}, {Automatic, 60}},
    (*2027-01-02 (owner): an ordinary window, independent of the notebook: each of the two comes to the front with a click or from the taskbar
      (Alt+Tab). Before it was a palette, that Windows does not show there. The mark RICHControlPanel tells the Edit panel of the toolbar
      (editorNotebook, myNotebookInit.wl) that this window is not a notebook to edit*)
    WindowFrame -> "Normal", WindowFrameElements -> {"CloseBox", "MinimizeBox"}, WindowFloating -> False, WindowClickSelect -> True,
    "ClosingSaveDialog" -> False,(*no question "save changes?" when it is closed with the X of the window*)
    TaggingRules -> <|"RICHControlPanel" -> True|>]
];
RICHCalculatorOpenPanel[_, ___] := $Failed;

(*the panel inside the notebook, with the Float button (kept for use in other cells)*)
RICHCalculatorControlPanel[] := With[{tmpl = panelTemplate[]},
  If[$FrontEnd =!= Null, With[{cpNb = Quiet @ Check[EvaluationNotebook[], None]},
    RICHCalculatorReadDefaults[cpNb]; initializePanelOptions[cpNb]]];
  Column[{
    ReleaseHold[tmpl /. {HoldPattern[calcPanelNB] :> EvaluationNotebook[], HoldPattern[calcPanelButtonNB] :> ButtonNotebook[],
      HoldPattern[calcPanelWindowButtons] -> ""}],
    Button["Float: open this panel in its own window",
      If[Length[DownValues[RICHCalculatorPanel`RICHCalculatorOpenPanel]] > 0, RICHCalculatorPanel`RICHCalculatorOpenPanel[ButtonNotebook[], True],
        MessageDialog["evaluate SETUP first"]], Method -> "Queued"]}, Spacings -> 0.8]];

(*the short summary printed by RICHCalculatorStart (System functions only: it stays usable in the saved notebook)*)
summaryPanel[] := With[{runAction = runBodyAction, keys = switchKeys},
  ReleaseHold[Hold[Panel[Column[{
    Style["RICH calculator control panel", Bold, 13],
    Row[{
      Button["Open control panel",
        If[Length[DownValues[RICHCalculatorPanel`RICHCalculatorOpenPanel]] > 0, RICHCalculatorPanel`RICHCalculatorOpenPanel[ButtonNotebook[], True],
          MessageDialog["The packages are not loaded in this kernel: evaluate SETUP first (Evl Ini)."]], Method -> "Queued", ImageSize -> All],
      "   ",
      Button[Style["  Run CALCULATOR BODY  ", Bold, White], runAction, Method -> "Queued", Background -> RGBColor[0.10, 0.33, 0.72], ImageSize -> All],
      "   ",
      Button["Stop", FrontEndExecute[FrontEndToken["EvaluatorAbort"]], Evaluator -> None]}],
    Dynamic[With[{cpO = Replace[CurrentValue[EvaluationNotebook[], {TaggingRules, "RICHCalculatorOptions"}], {r___Rule} :> Association[r]],
        cpI = Replace[CurrentValue[EvaluationNotebook[], {TaggingRules, "RICHCalculatorInputs"}], {r___Rule} :> Association[r]]},
      Column[{
        Row[{"use panel values: ", If[TrueQ[Lookup[Replace[cpO, Except[_Association] -> <||>], "usePanel", False]], Style["yes", Bold], Style["no", Bold, Red]],
          "     stop after SETUP: ", If[TrueQ[Lookup[Replace[cpO, Except[_Association] -> <||>], "stopAfterSetup", True]], "yes", "no"]}],
        Grid[Partition[Map[Function[k, Row[{Style[k <> ": ", Gray],
          With[{v = Lookup[Replace[cpO, Except[_Association] -> <||>], k, "-"]}, If[ListQ[v], ToString[Length[v]] <> " tags", ToString[v, InputForm]]]}]], keys], UpTo[3]],
          Alignment -> Left, Spacings -> {2, 0.2}],
        Row[{"input values set in the panel: ", Length[Replace[cpI, Except[_Association] -> <||>]],
          If[Length[Replace[cpI, Except[_Association] -> <||>]] > 0, Style["   " <> StringRiffle[Keys[cpI], ", "], Darker[Orange], 10], ""]}]}, Spacings -> 0.4]]],
    Style["Set the values in the panel window (Open control panel brings it to the front), then Run CALCULATOR BODY (repeat as needed). Cells evaluated by hand also read the panel values.", Gray, 10]
  }, Spacings -> 0.6]] /. HoldComplete[cpCode_] :> cpCode /. HoldPattern[calcPanelButtonNB] :> ButtonNotebook[]]]];

banner[msg_String] := If[Length[DownValues[myNotebookInit`bigBanner]] > 0, myNotebookInit`bigBanner[" " <> msg <> " "], Print[Style[msg, Bold, Darker[Blue]]]];

RICHCalculatorStart[] := Module[{nb = calculatorNotebook[]},
  If[nb === None,
    Print[Style["control panel: not opened (no front end, or the notebook is not calculator.nb); the cells use the values written in them", Gray]];
    Return[Null]];
  initializePanelOptions[nb];
  RICHCalculatorOpenPanel[nb, False];
  Print[summaryPanel[]];
  If[TrueQ[CurrentValue[nb, {TaggingRules, "RICHCalculatorOptions", "stopAfterSetup"}]],
    banner["SETUP done: set the values in the control panel (its own window), then press Run CALCULATOR BODY"];
    FrontEndTokenExecute["EvaluatorAbort"];
    Abort[]];
  Null
];

End[];
EndPackage[];
