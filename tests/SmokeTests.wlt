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

(* 2026-12-29: RICHCheckGasIndex (src/detectors.wl) stops optics.nb when another notebook changed the gas index in the kernel.
   calcRICHYield is replaced by a short stand-in that sets only the radiator and the index, as the real one does. In order:
   the yield was not calculated yet; after the yield of optics.nb; after CF4 (as in calculator.nb); after the same gas again;
   after CF4 and the line that the message suggests; after a SETUP that cleared the index; a run without the yield *)
VerificationTest[
  Block[{rich`calcRICHYield, rich`theRefrIndex, rich`theRadiator, RICHDetectors`$RICHYieldLast = <|"Key" -> None|>,
      Global`simulateCherenkovLightYield = True, Print = (Null &)},
    Module[{check, results = {}},
      rich`calcRICHYield["C4F10"] := (rich`theRadiator = "C4F10"; rich`theRefrIndex = Function[x, 1.00128]; {1});
      rich`calcRICHYield["CF4"] := (rich`theRadiator = "CF4"; rich`theRefrIndex = Function[x, 1.00044]; {2});
      check[] := AppendTo[results, CheckAbort[RICHDetectors`RICHCheckGasIndex[], "stopped"]];
      check[];
      RICHDetectors`RICHYieldOnce["C4F10"]; check[];
      rich`calcRICHYield["CF4"]; check[];
      rich`calcRICHYield["C4F10"]; check[];
      rich`calcRICHYield["CF4"]; RICHDetectors`RICHYieldOnce @@ RICHDetectors`$RICHYieldLast["Key"]; check[];
      Clear[rich`theRefrIndex]; check[];
      Global`simulateCherenkovLightYield = False; RICHDetectors`$RICHYieldLast = <|"Key" -> None|>; check[];
      results]],
  {"stopped", True, "stopped", True, True, "stopped", Missing["NoYield"]},
  TestID -> "gas-index-check-stops-a-run-with-another-index"
]
(* optics.wl is read before detectors.wl: a short name there would be an empty symbol of Global`, and the check would do nothing *)
VerificationTest[
  Module[{text = Import[FileNameJoin[{projectRoot, "src", "optics.wl"}], "Text"]},
    {StringContainsQ[text, "RICHDetectors`RICHCheckGasIndex[];"], StringCount[text, "RICHCheckGasIndex["] == StringCount[text, "RICHDetectors`RICHCheckGasIndex["]}],
  {True, True},
  TestID -> "gas-index-check-has-its-full-name-in-optics"
]

(* 2026-12-29: endEvalPrintOut[] (src/myNotebookInit.wl): {lines printed, head of the value returned, the number of message
   cells is in the line}. In order: a normal run without message cells; with two; while the project is loading, without and
   with message cells; a debug run (many lines, and the table of the loaded files). Cells and $Notebooks are replaced: there
   is no front end here *)
VerificationTest[
  Module[{run, normal, normalTwo, loading, loadingTwo, debug},
    run[cells_, loadingQ_, verboseQ_] := Module[{lines = {}, value},
      Block[{$Notebooks = True, Cells = (cells &), Print = (AppendTo[lines, StringJoin[ToString /@ {##}]] &),
          Global`$RICHProjectManagedLoad = loadingQ, Global`$RICHVerboseLoad = verboseQ, base`debugPrintEnabledFlag = False},
        value = myNotebookInit`endEvalPrintOut[]];
      {lines, value}];
    normal = run[{}, False, False];
    normalTwo = run[{1, 2}, False, False];
    loading = run[{}, True, False];
    loadingTwo = run[{1, 2}, True, False];
    debug = run[{}, False, True];
    {Length[First[normal]], StringEndsQ[First[First[normal]], "message cells in this notebook: 0"], Last[normal],
     Length[First[normalTwo]], StringEndsQ[First[First[normalTwo]], "message cells in this notebook: 2"], Last[normalTwo],
     loading, Length[First[loadingTwo]], Last[loadingTwo],
     Length[First[debug]] > 10, Head[Last[debug]]}],
  {1, True, Null, 1, True, Null, {{}, Null}, 1, Null, True, Dataset},
  TestID -> "end-of-evaluation-line-with-the-number-of-message-cells"
]

(* 2026-12-29: split optics: the component numbers of each definition file (resonate == False: the last ones of the file) are the
   places of the components in its list myOptics. optics.nb takes the numbers from there: the number is the one of L, H is the next *)
VerificationTest[
  Map[Function[file, Module[{text = Import[file, "Text"], list, number, place},
      list = StringTrim[StringSplit[Last[StringCases[text, "myOptics:={" ~~ Shortest[names__] ~~ "}" :> names]], ","]];
      number[name_] := ToExpression[Last[StringCases[text, name ~~ "=" ~~ d : DigitCharacter .. ~~ ";" :> d]]];
      place[name_] := First[FirstPosition[list, name]];
      {Take[list, 2] === {"secMirrorBackL", "secMirrorBackH"},
       number["priMirrorNumber"] + {0, 1} == {place["priMirrorL"], place["priMirrorH"]},
       number["secMirrorNumber"] + {0, 1} == {place["secMirrorL"], place["secMirrorH"]},
       number["focalSurfaceNumber"] + {0, 1} == {place["thePDAL"], place["thePDAH"]},
       number["boxNumber"] == Length[list] + 1}]],
    FileNames["optics-def-LHCb35Upg2Split-*.wl", FileNameJoin[{projectRoot, "src"}]]],
  ConstantArray[True, {4, 5}],
  TestID -> "split-optics-component-numbers"
]

(* 2026-12-31: the same for the non-split optics (2022 and FTDR; the three -gauss files are for reference only and have no absorbing back):
   the back of the flat mirror is the first component, and the numbers of the resonate == False branch are the places of the components in
   the list, with and without the quartz window. Last: the plate has the size, place and tilt of the flat mirror. The names of the list
   are read as strings: nothing of the optics is defined here *)
VerificationTest[
  Map[Function[file, Module[{text, branch, value, list, number, place, check},
      text = Import[file, "Text"];
      branch = Last[StringSplit[text, "(* resonate == False"]];
      value[name_] := First[StringCases[branch, name ~~ "=" ~~ Shortest[e__] ~~ ";" :> e]];
      check[window_] := (
        list = ToExpression[StringReplace[StringReplace[value["myOptics:"], "useQuartzPlate" -> window],
          RegularExpression["\\b[a-z]\\w*"] :> "\"$0\""]];
        number[name_] := ToExpression[StringReplace[value[name], "useQuartzPlate" -> window]];
        place[name_] := First[FirstPosition[list, name, {0}]];
        {First[list] === "secMirrorBack", number["priMirrorNumber"] == place["priMirror"], number["secMirrorNumber"] == place["secMirror"],
         number["quartzPlateNumber"] == place["quartzPlate"], number["focalSurfaceNumber"] == place["thePDA"],
         ToExpression[StringReplace[value["boxNumber"], "focalSurfaceNumber" -> ToString[number["focalSurfaceNumber"]]]] == Length[list] + 1});
      Join[check["True"], check["False"],
        {StringContainsQ[text, "secMirrorBack=Move[Screen[{sizeTrnsvrsSecMir,sizeThrdDimSecMir},\"SEC-MIR-BACK\",Transmittance->0],{zSecMir,xSecMir},tiltSecMir/Degree];"]}]]],
    Select[FileNames[{"optics-def-LHCb22Upg1-*.wl", "optics-def-LHCb35Upg2FTDR-*.wl"}, FileNameJoin[{projectRoot, "src"}]], StringFreeQ[FileNameTake[#], "gauss"] &]],
  ConstantArray[True, {4, 13}],
  TestID -> "non-split-optics-component-numbers"
]

(* 2026-12-29: opticsWithoutMirrorBack (optics.wl) moves away every absorbing back of a flat mirror, one (FTDR) or two (split), and leaves
   the other components and their places as they are. Its definition is read from the source and used without Optica: Move stays as written *)
VerificationTest[
  Block[{smOptics, smBack, smMove},
    With[{definition = First[StringCases[Import[FileNameJoin[{projectRoot, "src", "optics.wl"}], "Text"],
        "opticsWithoutMirrorBack[optics_]:=" ~~ Shortest[___] ~~ ",optics];"]]},
      ToExpression[StringReplace[definition, {"opticsWithoutMirrorBack" -> "smOptics", "Move[" -> "smMove["}]]];
    {smOptics[{smBack["SEC-MIR-BACK"], smBack["PRI-MIR"], smBack["SEC-MIR"], smBack["PDA"]}],
     smOptics[{smBack["SEC-MIR-BACK-L"], smBack["SEC-MIR-BACK-H"], smBack["PRI-MIR-L"], smBack["SEC-MIR-L"]}],
     smOptics[{smBack["PRI-MIR"], smBack["SEC-MIR"], smBack["PDA"]}]} ===
    {{smMove[smBack["SEC-MIR-BACK"], {-100000., -100000.}], smBack["PRI-MIR"], smBack["SEC-MIR"], smBack["PDA"]},
     {smMove[smBack["SEC-MIR-BACK-L"], {-100000., -100000.}], smMove[smBack["SEC-MIR-BACK-H"], {-100000., -100000.}], smBack["PRI-MIR-L"], smBack["SEC-MIR-L"]},
     {smBack["PRI-MIR"], smBack["SEC-MIR"], smBack["PDA"]}}],
  True,
  TestID -> "opticsWithoutMirrorBack"
]
