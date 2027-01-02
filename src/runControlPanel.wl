(* ::Package:: *)

(* ===== RICH optics run control panel =====
   Name: runControlPanel
   Role: user interface for optics.nb (loaded by the "optics" case of LoadProject.wl)
   Context: RICHRunPanel`
   Created 2026-11-13 from the RUN CONTROL PANEL cell of optics.nb (2026-11-08; 2026-11-12: title,
   high-contrast choices), now driven by the detector list src/detectors.wl.

   2026-12-17: the panel opens in its own floating window by default, as the calculator panel does
   (src/calculatorPanel.wl), with the buttons Minimize and Close; the cell under the Title RUN CONTROL PANEL
   stops the evaluation there.
   2027-01-02 (owner): Apply options, Run and Stop in the first line of the panel, the two Export buttons at the bottom right;
   the line "notebook" taken out; the panel is an ordinary window, no longer always in front of the notebooks.

   Workflow in optics.nb:
    1. SETUP (the universal bootstrap cell) loads the packages; for the optics case the bootstrap then opens
       the panel in its own window (RICHRunOpenPanel, called by LoadProject.wl).
    2. The cell under the Title "RUN CONTROL PANEL" evaluates RICHRunControlPanel[]: it brings the panel
       window to the front (it opens it when it is closed), prints a short summary with the buttons
       Open run panel, Run and Stop, and stops the evaluation there (Evaluate Notebook stops at this cell).
    3. Choose the run in the panel window, then press Run. Repeat as needed.
   The panel window:
    - is an ordinary window, independent of the notebooks: click it, or choose it in the taskbar, to have it in front (2027-01-02;
      before, a palette always in front); it is not saved with the notebook
    - its input fields take the keyboard when clicked (WindowClickSelect -> True; before 2026-12-17 the
      fields numQuantiles and addTag could not be typed into)
    - Minimize: the window shrinks to one line (title, Expand, Stop, Close); Expand shows the panel again
    - Close: closes the window; "Open run panel" (in the summary printed by the RUN CONTROL PANEL cell) or
      evaluating that cell opens it again
   The panel:
    - the choices are saved in the notebook (notebook option TaggingRules -> "RICHRunOptions"): each click writes them
      there at once; they are the defaults of the next session only if the notebook is saved
    - "use panel values" ticked: the cells of *** DEFINE RUN OPTIONS use the values chosen here
      (RICHApplyRunPanelOptions[], src/detectors.wl); unticked: the values written in the cell are used
    - detector -> optics -> optics type and source -> source type: only the choices of the detector list are offered
    - recalculate yield: forceCalcRICHYield; unticked, calcRICHYield is calculated again only when its
      inputs change (RICHYieldOnce, src/detectors.wl)
    - Apply options: evaluates only the DEFINE RUN OPTIONS cells (input cells with the tag "RICHDefineRunOptions"): the
      kernel then has the choices. It does not write them in the text of those cells
    - applied (2026-12-30): what the kernel has now, and when it got it; or that the choices were changed after that. It is
      written by RICHApplyRunPanelOptions[] (src/detectors.wl), so it says what was really applied, by Apply options or Run
    - propagate system / turbo trace: one of the two (2026-12-28); with both ticked a warning is shown and
      Apply options and Run do nothing
    - Run: evaluates the chapters OPTICAL SYSTEM DESIGN and OPTICS ANALYSIS (Title cells tagged "RICHRunChapter")
    - Stop: aborts the running evaluation and the queued cells (same as Alt+.)
    - Export drawing / Export summary: exportRunDrawings[] / exportRunSummary[] (defined by a Run)
    - Float (only in the panel inside the notebook, RICHRunControlPanel["Inline"]): opens the panel window
   The detector list, the source labels and the notes function are copied INTO the panel when it is
   built (only System functions are left inside its Dynamic parts), so a panel saved inside the notebook
   works before the SETUP cell is evaluated. Rebuild the panel window ("Open run panel", or SETUP) after
   changing the detector list.
*)

BeginPackage["RICHRunPanel`", {"RICHDetectors`"}];

RICHRunControlPanel::usage = "RICHRunControlPanel[] (cell under the Title RUN CONTROL PANEL of optics.nb) opens the RICH optics run control panel in its own window, or brings it to the front, prints a short summary with the buttons Open run panel, Run and Stop, and stops the evaluation there. RICHRunControlPanel[\"Inline\"] returns the panel inside the notebook, with the Float button. The panel is built from the detector list $RICHDetectors.";
RICHRunOpenPanel::usage = "RICHRunOpenPanel[notebook, rebuild:True] opens the run control panel of the notebook in its own window, with the buttons Minimize and Close; with rebuild False a panel window already open is only brought to the front.";
RICHRunPanelMigrateOptions::usage = "RICHRunPanelMigrateOptions[nb] adds the detector (whichDetector) to the panel values saved before 2026-11-13, which only had iRICH, and the names of 2026-12-23 (opticsType, whichSource, sourceType) to those saved before.";

Begin["`Private`"];

RICHRunPanelMigrateOptions[nb_] := Module[{o, d, new, k},
  o = Quiet @ CurrentValue[nb, {TaggingRules, "RICHRunOptions"}];
  If[(AssociationQ[o] || MatchQ[o, {___Rule}]) && ! RICHDetectorQ[Lookup[o, "whichDetector", None]],
    d = RICHDetectorFromIRICH[Lookup[o, "iRICH", None]];
    If[StringQ[d], CurrentValue[nb, {TaggingRules, "RICHRunOptions", "whichDetector"}] = d]];
  (* 2026-12-23: options saved with the old names opticsVersion and sourceType (= the source): the new ones are written *)
  o = Quiet @ CurrentValue[nb, {TaggingRules, "RICHRunOptions"}];
  If[(AssociationQ[o] || MatchQ[o, {___Rule}]) && ! (KeyExistsQ[Association[o], "whichSource"] && KeyExistsQ[Association[o], "opticsType"]),
    new = RICHConvertRunOptions[o];
    Do[If[KeyExistsQ[new, k], CurrentValue[nb, {TaggingRules, "RICHRunOptions", k}] = new[k]],
      {k, {"opticsType", "whichSource", "sourceType"}}]];
];

(* 2026-12-17: RICHRunControlPanel[] opens the panel window and stops the evaluation (was: the panel inside the
   notebook, now RICHRunControlPanel["Inline"]) *)
RICHRunControlPanel["Inline"] := (RICHRunPanelMigrateOptions[EvaluationNotebook[]]; makePanel[]);

RICHRunControlPanel[] := Module[{nb},
  nb = If[$FrontEnd === Null, None, Quiet @ Check[EvaluationNotebook[], None]];
  If[nb === None,
    Print[Style["run control panel: not opened (no front end); the cells use the values written in them", Gray]];
    Return[Null]];
  RICHRunOpenPanel[nb, False];
  Print[summaryPanel[]];
  banner["RUN CONTROL PANEL: evaluation stopped here. Choose the run in the panel window, then press Run"];
  (*stop as Alt+. does: this cell and the cells queued after it (Evaluate Notebook)*)
  FrontEndTokenExecute["EvaluatorAbort"];
  Abort[]
];

(* 2026-12-17: the panel template, shared by the panel window and the panel inside the notebook *)
panelTemplate[] := With[{
    reg = $RICHDetectors,
    order = $RICHDetectorOrder,
    srcLabels = $RICHSourceLabels, srcTypeLabels = $RICHSourceTypeLabels,(*2026-12-23: source and source type*)
    (*2026-12-23 (owner): no buttons for the placeholder sources new-src1, new-src2, new-src3 (still in the detector list)*)
    srcShown = Complement[Keys[$RICHSourceLabels], $RICHPlaceholderSources],
    sensors = $RICHSensorTypes,
    notesFn = $RICHRunNotesFunction,
    allVersions = $RICHOpticsTypes,
    selBg = RGBColor[0.10, 0.33, 0.72], offBg = GrayLevel[0.95], offFg = GrayLevel[0.35], naFg = GrayLevel[0.72]},
  Module[{rpTmpl},
    (*panel template: richRunPanelNB / richRunPanelButtonNB stand for the notebook the panel acts on,
      richRunPanelWindowButtons for the buttons Minimize and Close at the end of the first line (only in the window)*)
    rpTmpl = Hold[Module[{rpCtl, rpSetter, rpCheck},
      rpCtl[k_] := Dynamic[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", k}]];
      (*choice buttons: the selected one is dark blue with bold white text, the others light grey*)
      rpSetter[k_, choices_List] := Row[Map[Function[ch, With[{v = If[Head[ch] === Rule, First[ch], ch], lbl = If[Head[ch] === Rule, Last[ch], ToString[ch]]},
        Button[Dynamic[Style[lbl, If[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", k}] === v, Directive[Bold, White], offFg]]],
          CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", k}] = v,
          Background -> Dynamic[If[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", k}] === v, selBg, offBg]],
          ImageSize -> All]]], choices], " "];
      (*check boxes: the label is bold dark blue when ticked, light grey when not*)
      rpCheck[k_, lbl_String] := Row[{Checkbox[rpCtl[k]], Dynamic[Style[" " <> lbl,
        If[TrueQ[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", k}]], Directive[Bold, selBg], GrayLevel[0.6]]]]}];
      Panel[Column[{
        (*2027-01-02 (owner): first line: title, Apply options, Run, Stop (they were at the bottom), and in the window Minimize and Close.
          The line "notebook" is taken out: the name of the notebook is in the title of the window*)
        Row[{
          Style["RICH optics run control", Bold, 14],
          "      ",
          Button["Apply options",
            Module[{rpNb = richRunPanelButtonNB, rpCells},
              Which[FreeQ[Notebooks[], rpNb], MessageDialog["the notebook of this panel is not open"],
                (*2026-12-28 (owner): not both traces in the same run*)
                TrueQ[CurrentValue[rpNb, {TaggingRules, "RICHRunOptions", "propagateSystemYes"}]] &&
                  TrueQ[CurrentValue[rpNb, {TaggingRules, "RICHRunOptions", "turboTraceYes"}]], MessageDialog["propagate system and turbo trace are both ticked: untick one of them"],
                True,
                (*2026-12-30: CellStyle -> "Input": the printed cells below have the same tag*)
                rpCells = Cells[rpNb, CellTags -> "RICHDefineRunOptions", CellStyle -> "Input"];
                If[rpCells === {}, MessageDialog["no cell with the cell tag RICHDefineRunOptions"],
                  Do[SelectionMove[rpC, All, Cell]; SelectionEvaluate[rpNb], {rpC, rpCells}]]]],
            Method -> "Queued"],
          "   ",
          Button[Style["  Run  ", Bold],
            Module[{rpNb = richRunPanelButtonNB, rpCells},
              Which[FreeQ[Notebooks[], rpNb], MessageDialog["the notebook of this panel is not open"],
                (*2026-12-28 (owner): not both traces in the same run*)
                TrueQ[CurrentValue[rpNb, {TaggingRules, "RICHRunOptions", "propagateSystemYes"}]] &&
                  TrueQ[CurrentValue[rpNb, {TaggingRules, "RICHRunOptions", "turboTraceYes"}]], MessageDialog["propagate system and turbo trace are both ticked: untick one of them"],
                True,
                rpCells = Cells[rpNb, CellTags -> "RICHRunChapter"];
                If[rpCells === {}, MessageDialog["no Title cell with the cell tag RICHRunChapter"],
                  Do[SelectionMove[rpC, All, CellGroup]; SelectionEvaluate[rpNb], {rpC, rpCells}]]]],
            Method -> "Queued"],
          "   ",
          Button["Stop", FrontEndExecute[FrontEndToken["EvaluatorAbort"]], Evaluator -> None],
          "      ",
          richRunPanelWindowButtons
        }],
        Grid[{
          {"use panel values", Row[{rpCheck["usePanel", "in use"], Style["   (untick: *** DEFINE RUN OPTIONS uses the values written in its cell)", Gray]}]},
          (*detector: choosing a detector also picks its first optics/version when the current ones do not exist for it*)
          {"detector", Row[Map[Function[k, With[{lbl = reg[k]["Label"], inUse = TrueQ[reg[k]["InUse"]], opt = reg[k]["Optics"]},
            Button[Dynamic[Style[lbl, Which[
                CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "whichDetector"}] === k, Directive[Bold, White],
                inUse, offFg, True, naFg]]],
              CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "whichDetector"}] = k;
              Module[{o = CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "whichOptics"}],
                  v = CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "opticsType"}]},
                If[Length[opt] > 0 && ! KeyExistsQ[opt, o], o = First[Keys[opt]];
                  CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "whichOptics"}] = o];
                If[Length[opt] > 0 && AssociationQ[opt[o]] && ! KeyExistsQ[opt[o], "*"] && ! KeyExistsQ[opt[o], v],
                  CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "opticsType"}] = First[Keys[opt[o]]]];
                (*2026-12-23: the source type too: the first one of the source when the present one does not exist for this detector*)
                With[{types = Lookup[reg[k]["Sources"], CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "whichSource"}], {}]},
                  If[types =!= {} && ! MemberQ[types, CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "sourceType"}]],
                    CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "sourceType"}] = First[types]]]],
              Background -> Dynamic[If[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "whichDetector"}] === k, selBg, offBg]],
              ImageSize -> All]]], order], " "]},
          (*optics: the optics of the chosen detector*)
          {"optics", Dynamic[Module[{det, opt},
            det = Lookup[Replace[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions"}], Except[_Association | {___Rule}] -> <||>], "whichDetector", None];
            opt = If[KeyExistsQ[reg, det], reg[det]["Optics"], <||>];
            If[Length[opt] == 0, Style[If[KeyExistsQ[reg, det], "none defined for this detector yet", "choose a detector"], Gray],
              (*With puts the versions of each optics into its button: the Module variables of this Dynamic do not survive*)
              Row[Map[Function[o, With[{ov = opt[o]}, Button[
                Style[o, If[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "whichOptics"}] === o, Directive[Bold, White], offFg]],
                CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "whichOptics"}] = o;
                If[AssociationQ[ov] && ! KeyExistsQ[ov, "*"] &&
                    ! KeyExistsQ[ov, CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "opticsType"}]],
                  CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "opticsType"}] = First[Keys[ov]]],
                Background -> If[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "whichOptics"}] === o, selBg, offBg],
                ImageSize -> All]]], Keys[opt]], " "]]]]},
          (*optics type (was: version): the types of the chosen optics; "*" = one file for every version*)
          {"optics type", Dynamic[Module[{rpO, det, o, opt, vs},
            rpO = Replace[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions"}], Except[_Association | {___Rule}] -> <||>];
            det = Lookup[rpO, "whichDetector", None]; o = Lookup[rpO, "whichOptics", None];
            opt = If[KeyExistsQ[reg, det], Lookup[reg[det]["Optics"], o, <||>], <||>];
            If[! AssociationQ[opt] || Length[opt] == 0, Style["-", Gray],
              vs = If[KeyExistsQ[opt, "*"], DeleteDuplicates[Join[allVersions, DeleteCases[Keys[opt], "*"]]], Keys[opt]];(*2026-12-23: also the versions with their own file*)
              Row[{PopupMenu[Dynamic[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "opticsType"}]], vs],
                If[KeyExistsQ[opt, "*"], Style["   (one file for the versions without their own)", Gray], ""]}]]]]},
          (*source: every source except the placeholders; those not available for the chosen detector are light grey*)
          {"source", Row[Map[Function[s, With[{lbl = srcLabels[s]},
            Button[Dynamic[Style[lbl, Module[{det = CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "whichDetector"}]},
                Which[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "whichSource"}] === s, Directive[Bold, White],
                  KeyExistsQ[reg, det] && ! KeyExistsQ[reg[det]["Sources"], s], naFg, True, offFg]]]],
              CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "whichSource"}] = s;
              With[{types = Lookup[Lookup[Lookup[reg, CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "whichDetector"}], <||>], "Sources", <||>], s, {}]},
                If[types =!= {} && ! MemberQ[types, CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "sourceType"}]],
                  CurrentValue[richRunPanelButtonNB, {TaggingRules, "RICHRunOptions", "sourceType"}] = First[types]]],
              Background -> Dynamic[If[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "whichSource"}] === s, selBg, offBg]],
              ImageSize -> All]]], Select[Keys[srcLabels], MemberQ[srcShown, #] &]], " "]},
          (*source type (2026-12-23): the types of the chosen source for the chosen detector*)
          {"source type", Dynamic[Module[{rpO, types},
            rpO = Replace[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions"}], Except[_Association | {___Rule}] -> <||>];
            types = Lookup[Lookup[Lookup[reg, Lookup[rpO, "whichDetector", None], <||>], "Sources", <||>], Lookup[rpO, "whichSource", None], {}];
            If[types === {}, Style["-", Gray],
              PopupMenu[Dynamic[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "sourceType"}]],
                Map[# -> Lookup[srcTypeLabels, #, #] &, types]]]]]},
          {"sensor", rpSetter["theSensor", sensors]},
          {"Optica", Row[{rpCheck["resonate", "resonate"], "      ", rpCheck["propagateSystemYes", "propagate system"], "      ", rpCheck["turboTraceYes", "turbo trace"],
            (*2026-12-28 (owner): only one of the two traces: a warning here, and Apply options and Run refuse*)
            Dynamic[If[TrueQ[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "propagateSystemYes"}]] &&
                  TrueQ[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions", "turboTraceYes"}]],
              Style["   \[WarningSign] choose only one of propagate system and turbo trace", Bold, Red], ""]]}]},
          {"yield", Row[{rpCheck["forceYield", "recalculate yield"], Style["   (unticked: calcRICHYield is calculated again only when its inputs change)", Gray]}]},
          {"debug print", rpCheck["debugPrintEnabledFlag", "on"]},
          {"numQuantiles", InputField[rpCtl["numQuantiles"], Number, FieldSize -> 4]},
          {"addTag", InputField[rpCtl["addTag"], String, FieldSize -> 24]},
          {"tagString", Dynamic[Module[{rpO},
            rpO = Replace[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions"}], Except[_Association | {___Rule}] -> <||>];
            Style[StringJoin[
              With[{det = Lookup[rpO, "whichDetector", None]}, If[KeyExistsQ[reg, det], reg[det]["Tag"], "?"]],
              "_", ToString[Lookup[rpO, "whichSource", "?"]], "_", ToString[Lookup[rpO, "sourceType", "?"]], "_", ToString[Lookup[rpO, "whichOptics", "?"]], "_",
              ToString[Lookup[rpO, "opticsType", "?"]], "_", ToString[Lookup[rpO, "addTag", ""]]], "Program"]]]},
          (*optics file and notes: same rules as the optics loader cell (detector list, src/detectors.wl)*)
          {"optics file", Dynamic[Module[{rpO, rpDir, rpN},
            rpO = Replace[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions"}], Except[_Association | {___Rule}] -> <||>];
            rpDir = Quiet@Check[FileNameJoin[{ParentDirectory[NotebookDirectory[richRunPanelNB]], "src"}], ""];
            rpN = notesFn[reg, Lookup[rpO, "whichDetector", None], Lookup[rpO, "whichOptics", None],
              Lookup[rpO, "opticsType", None], Lookup[rpO, "whichSource", None], Lookup[rpO, "sourceType", None], rpDir];
            Column[Join[{Style[If[StringQ[rpN["File"]], rpN["File"], "-"], "Program"]},
              If[rpN["Warnings"] === {}, {Style["ok", Darker[Green]]}, Style["\[WarningSign] " <> #, Red] & /@ rpN["Warnings"]],
              Style[#, Darker[Orange]] & /@ rpN["Info"]]]]]},
          (*2026-12-30: what was applied last, and when (written by RICHApplyRunPanelOptions[], src/detectors.wl). Three cases: nothing yet
            in this kernel; choices changed since then; applied*)
          {"applied", Dynamic[Module[{rpO, rpA},
            rpO = Replace[CurrentValue[richRunPanelNB, {TaggingRules, "RICHRunOptions"}], Except[_Association | {___Rule}] -> <||>];
            rpA = Replace[CurrentValue[$FrontEndSession, {TaggingRules, "RICHRunOptionsApplied"}], Except[_Association | {___Rule}] -> <||>];
            Which[
              Lookup[rpA, "session", None] =!= $SessionID,
                Style["not yet in this kernel: press Apply options or Run", Darker[Orange]],
              Lookup[rpA, "options", ""] =!= ToString[KeySort[Association[rpO]], InputForm],
                Style["choices changed after the last Apply or Run (" <> Lookup[rpA, "time", "?"] <> "): press Apply options or Run", Bold, Darker[Orange]],
              True,
                Style["at " <> Lookup[rpA, "time", "?"] <> ": " <> Lookup[rpA, "text", "?"], Bold, Darker[Green]]]]]}
        }, Alignment -> {Left, Center}, Spacings -> {2, 0.7}],
        (*2027-01-02 (owner): the grey notes on the left, the two Export buttons at the bottom right*)
        Grid[{{
          Column[Style[#, Gray, 10] & /@ {
            "The choices are kept in the notebook: save it (Ctrl+S) to find them again the next time",
            "Run = evaluate the chapters OPTICAL SYSTEM DESIGN and OPTICS ANALYSIS",
            "(Title cells tagged RICHRunChapter); the SETUP cell must have been evaluated",
            "detectors, optics, versions and files: src/detectors.wl (rebuild this panel after changing it)"}, Spacings -> 0.5],
          Row[{
            Button["Export drawing",
              If[Length[DownValues[Global`exportRunDrawings]] == 0,
                MessageDialog["exportRunDrawings[] is not defined yet: Run first (it is defined in OPTICS ANALYSIS > RAY-TRACING > optics geometry printout/export)"],
                Global`exportRunDrawings[]],
              Method -> "Queued"],
            "   ",
            Button["Export summary",
              If[Length[DownValues[Global`exportRunSummary]] == 0,
                MessageDialog["exportRunSummary[] is not defined yet: Run first (it is defined in OPTICAL SYSTEM DESIGN > SYSTEM DEFINITION > summary data export)"],
                Global`exportRunSummary[]],
              Method -> "Queued"]
          }]
        }}, Alignment -> {{Left, Right}, Bottom}, Spacings -> {3, 0}]
      }, Spacings -> 1.2]]]];
    rpTmpl
  ]
];

(* the panel inside the notebook, with the Float button (RICHRunControlPanel["Inline"]) *)
makePanel[] := With[{rpT = panelTemplate[]},
  Column[{
    ReleaseHold[rpT /. {HoldPattern[richRunPanelNB] :> EvaluationNotebook[], HoldPattern[richRunPanelButtonNB] :> ButtonNotebook[],
      HoldPattern[richRunPanelWindowButtons] -> ""}],
    (*2026-12-17: Float opens the panel window of RICHRunOpenPanel*)
    Button["Float: open this panel in its own window",
      If[Length[DownValues[RICHRunPanel`RICHRunOpenPanel]] > 0, RICHRunPanel`RICHRunOpenPanel[ButtonNotebook[], True],
        MessageDialog["The packages are not loaded in this kernel: evaluate SETUP first."]],
      Method -> "Queued"]
  }, Spacings -> 0.8]];

(* 2026-12-17: the panel window *)
panelTitle[nb_] := "RICH optics run control - " <> Quiet@Check[FileNameTake[NotebookFileName[nb]], "notebook"];

(* What the window shows: the panel, or one line when it is minimized. The window remembers that it is
   minimized in its own TaggingRules ("RICHRunPanelMinimized"): Minimize sets it, Expand clears it. Inside the
   window, ButtonNotebook[] and EvaluationNotebook[] are the window itself, not the notebook the panel acts on. *)
windowPanel[nb_NotebookObject] := With[{
    full = ReleaseHold[panelTemplate[] /. {HoldPattern[richRunPanelNB] -> nb, HoldPattern[richRunPanelButtonNB] -> nb,
      HoldPattern[richRunPanelWindowButtons] -> Row[{
        Button["Minimize", CurrentValue[ButtonNotebook[], {TaggingRules, "RICHRunPanelMinimized"}] = True, ImageSize -> All],
        " ",
        Button["Close", NotebookClose[ButtonNotebook[]], ImageSize -> All]}]}],
    bar = Panel[Row[{Style["RICH optics run control", Bold, 12], "     ",
      Button["Expand", CurrentValue[ButtonNotebook[], {TaggingRules, "RICHRunPanelMinimized"}] = False, ImageSize -> All],
      " ",
      Button["Stop", FrontEndExecute[FrontEndToken["EvaluatorAbort"]], Evaluator -> None, ImageSize -> All],
      " ",
      Button["Close", NotebookClose[ButtonNotebook[]], ImageSize -> All]}]]},
  Dynamic[If[TrueQ[CurrentValue[EvaluationNotebook[], {TaggingRules, "RICHRunPanelMinimized"}]], bar, full]]
];

RICHRunOpenPanel[nb_NotebookObject, rebuild_ : True] := Module[{title = panelTitle[nb], open},
  If[$FrontEnd === Null, Return[$Failed]];
  open = Select[Notebooks[], Quiet[CurrentValue[#, WindowTitle]] === title &];
  If[open =!= {} && ! TrueQ[rebuild], SetSelectedNotebook[First[open]]; Return[First[open]]];
  Scan[NotebookClose, open];
  RICHRunPanelMigrateOptions[nb];
  CreatePalette[windowPanel[nb],
    WindowTitle -> title, Saveable -> False, WindowMargins -> {{Automatic, 20}, {Automatic, 60}},
    (*2027-01-02 (owner): an ordinary window, independent of the notebook: each of the two comes to the front with a click or from the taskbar
      (Alt+Tab). Before it was a palette, that Windows does not show there. The mark RICHControlPanel tells the Edit panel of the toolbar
      (editorNotebook, myNotebookInit.wl) that this window is not a notebook to edit*)
    WindowFrame -> "Normal", WindowFrameElements -> {"CloseBox", "MinimizeBox"}, WindowFloating -> False, WindowClickSelect -> True,
    "ClosingSaveDialog" -> False,(*no question "save changes?" when it is closed with the X of the window*)
    TaggingRules -> <|"RICHControlPanel" -> True|>]
];
RICHRunOpenPanel[_, ___] := $Failed;

(* 2026-12-17: the short summary printed in the notebook by RICHRunControlPanel[] (System functions only, except
   Open run panel, which needs the packages) *)
summaryPanel[] := Panel[Column[{
  Style["RICH optics run control panel", Bold, 13],
  Row[{
    Button["Open run panel",
      If[Length[DownValues[RICHRunPanel`RICHRunOpenPanel]] > 0, RICHRunPanel`RICHRunOpenPanel[ButtonNotebook[], True],
        MessageDialog["The packages are not loaded in this kernel: evaluate SETUP first."]],
      Method -> "Queued", ImageSize -> All],
    "   ",
    (*the same action as the Run button of the panel*)
    Button[Style["  Run  ", Bold],
      Module[{rpNb = ButtonNotebook[], rpCells},
        rpCells = Cells[rpNb, CellTags -> "RICHRunChapter"];
        Which[
          (*2026-12-28: not both traces, as in the panel*)
          TrueQ[CurrentValue[rpNb, {TaggingRules, "RICHRunOptions", "propagateSystemYes"}]] &&
                  TrueQ[CurrentValue[rpNb, {TaggingRules, "RICHRunOptions", "turboTraceYes"}]],
            MessageDialog["propagate system and turbo trace are both ticked: untick one of them"],
          rpCells === {}, MessageDialog["no Title cell with the cell tag RICHRunChapter"],
          True, Do[SelectionMove[rpC, All, CellGroup]; SelectionEvaluate[rpNb], {rpC, rpCells}]]],
      Method -> "Queued", ImageSize -> All],
    "   ",
    Button["Stop", FrontEndExecute[FrontEndToken["EvaluatorAbort"]], Evaluator -> None]}],
  Dynamic[With[{rpO = Replace[CurrentValue[EvaluationNotebook[], {TaggingRules, "RICHRunOptions"}], Except[_Association | {___Rule}] -> <||>]},
    Row[{"use panel values: ", If[TrueQ[Lookup[rpO, "usePanel", False]], Style["yes", Bold], Style["no", Bold, Red]],
      "     detector: ", Style[ToString[Lookup[rpO, "whichDetector", "-"]], Bold],
      "   optics: ", Style[ToString[Lookup[rpO, "whichOptics", "-"]], Bold],
      "   type: ", Style[ToString[Lookup[rpO, "opticsType", "-"]], Bold],
      "   source: ", Style[ToString[Lookup[rpO, "whichSource", "-"]] <> " " <> ToString[Lookup[rpO, "sourceType", "-"]], Bold]}]]],
  Style["Choose the run in the panel window (Open run panel opens it again, rebuilt), then press Run. Repeat as needed.", Gray, 10]
}, Spacings -> 0.6]];

banner[msg_String] := If[Length[DownValues[myNotebookInit`bigBanner]] > 0, myNotebookInit`bigBanner[" " <> msg <> " "], Print[Style[msg, Bold, Darker[Blue]]]];

End[];
EndPackage[];
