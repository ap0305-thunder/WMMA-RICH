projectRoot = ParentDirectory[DirectoryName[$InputFileName]];
(* 2026-12-15: the loader test checks that the default RICH case is loaded (Get of LoadProject.wl returns Null
   whatever happens, its last line ends with a semicolon) and that loading raises no message other than
   FrontEndObject::notavail, which a kernel without front end raises once. A syntax error or a failing
   definition in src/ shows up here. *)
loadData = EvaluationData[Get[FileNameJoin[{projectRoot, "src", "LoadProject.wl"}]]];
VerificationTest[MemberQ[$Packages, "rich`"], True, TestID -> "project-loader-completes"]
VerificationTest[
  Complement[
    Replace[loadData["MessagesExpressions"], Hold[Message[MessageName[s_, t_], ___]] :> SymbolName[Unevaluated[s]] <> "::" <> t, {1}],
    {"FrontEndObject::notavail"}],
  {},
  TestID -> "project-loader-no-unexpected-messages"
]
VerificationTest[MemberQ[$Packages, "myNotebookInit`"], True, TestID -> "myNotebookInit-loaded"]
VerificationTest[MemberQ[$Packages, "base`"], True, TestID -> "base-loaded"]

(* 2026-12-17: the run control panel of optics.nb (RICHApplyRunPanelOptions, src/detectors.wl). Its sensor and debug
   choices used to go to Global`theSensor and Global`debugPrintEnabledFlag, which the code never reads (it reads
   rich`theSensor and base`debugPrintEnabledFlag), and reading detectors.wl raised two ::shdw messages. *)
VerificationTest[
  Get[FileNameJoin[{projectRoot, "src", "detectors.wl"}]];
  {MemberQ[$Packages, "RICHDetectors`"], NameQ["Global`theSensor"], NameQ["Global`debugPrintEnabledFlag"]},
  {True, False, False},
  TestID -> "detectors-loads-without-shadowing"
]

VerificationTest[
  Module[{panel, panelSymbols, globalBefore, sensorHadValue, sensorBefore, debugBefore, result, created, i},
    (* the values the panel stores in the notebook (TaggingRules), as CurrentValue would give them *)
    panel = <|"usePanel" -> True, "whichDetector" -> "LHCb-RICH1", "whichOptics" -> "LHCb22Upg1",
      "opticsType" -> "Ale", "whichSource" -> "gun", "sourceType" -> "focus", "theSensor" -> "MPPCHPK", "debugPrintEnabledFlag" -> True|>;
    panelSymbols = {"Global`addTag", "Global`iRICH", "Global`numQuantiles", "Global`propagateSystemYes",
      "Global`resonate", "Global`whichSource", "Global`sourceType", "Global`turboTraceYes", "Global`whichOptics", "Global`opticsType",
      "Global`whichDetector", "Global`detectorFamily"};
    globalBefore = Names["Global`*"];
    sensorHadValue = ValueQ[rich`theSensor];
    sensorBefore = rich`theSensor;
    debugBefore = base`debugPrintEnabledFlag;
    (* no front end here: CurrentValue gives the panel values, EvaluationNotebook nothing, Print is silenced *)
    Block[{CurrentValue = (panel &), EvaluationNotebook = (Null &), Print = (Null &)},
      RICHDetectors`RICHApplyRunPanelOptions[]];
    (* what the notebook code reads now: the short names theSensor and debugPrintEnabledFlag *)
    result = {ToExpression["theSensor"], ToExpression["debugPrintEnabledFlag"], Global`iRICH};
    (* restore the state of the kernel for the next tests *)
    Unprotect[rich`theSensor];
    If[sensorHadValue, rich`theSensor = sensorBefore, Clear[rich`theSensor]];
    base`debugPrintEnabledFlag = debugBefore;
    Do[If[NameQ[panelSymbols[[i]]], Unprotect[Evaluate[panelSymbols[[i]]]]], {i, 1, Length[panelSymbols]}];
    created = Complement[Names["Global`*"], globalBefore];
    Do[Remove[Evaluate["Global`" <> Last[StringSplit[created[[i]], "`"]]]], {i, 1, Length[created]}];
    result],
  {"MPPCHPK", True, 1},
  TestID -> "run-panel-sets-the-symbols-the-code-reads"
]

(* 2026-12-17: the run control panel opens in its own floating window (RICHRunOpenPanel) and the cell under RUN CONTROL
   PANEL (RICHRunControlPanel[]) stops the evaluation there. Without a front end (as here, and in the headless optics
   runner) it opens nothing and does not abort. *)
VerificationTest[
  Get[FileNameJoin[{projectRoot, "src", "runControlPanel.wl"}]];
  {MemberQ[$Packages, "RICHRunPanel`"],
    Block[{Print = (Null &)}, CheckAbort[RICHRunPanel`RICHRunControlPanel[], "aborted"]],
    RICHRunPanel`RICHRunOpenPanel[Null]},
  {True, Null, $Failed},
  TestID -> "run-panel-loads-and-does-not-stop-without-front-end"
]

(* 2026-12-23: panel options saved with the old names (opticsVersion; sourceType = the source) get the new ones; options
   with the new names are kept; every source type of the detector list has a label *)
VerificationTest[
  Get[FileNameJoin[{projectRoot, "src", "detectors.wl"}]];
  {KeyTake[RICHDetectors`RICHConvertRunOptions[<|"whichDetector" -> "LHCb-RICH1", "opticsVersion" -> "Ale", "sourceType" -> "gun"|>],
     {"opticsType", "whichSource", "sourceType"}],
   Lookup[RICHDetectors`RICHConvertRunOptions[<|"whichDetector" -> "ARC-barrel", "sourceType" -> "chr"|>], {"whichSource", "sourceType"}],
   Lookup[RICHDetectors`RICHConvertRunOptions[<|"whichDetector" -> "LHCb-RICH2", "whichSource" -> "gun", "sourceType" -> "chromatic"|>], {"whichSource", "sourceType"}],
   Complement[Flatten[Values[#["Sources"]] & /@ Values[RICHDetectors`$RICHDetectors]], Keys[RICHDetectors`$RICHSourceTypeLabels]],
   RICHDetectors`RICHRunNotes["LHCb-RICH1", "LHCb22Upg1", "Ale", "gun", "focus"]["Warnings"],
   Length[RICHDetectors`RICHRunNotes["LHCb-RICH1", "LHCb22Upg1", "Ale", "chr", "ARC"]["Warnings"]]},
  {<|"opticsType" -> "Ale", "whichSource" -> "gun", "sourceType" -> "focus"|>, {"chr", "ARC"}, {"gun", "chromatic"}, {}, {}, 1},
  TestID -> "run-options-two-level-names"
]
