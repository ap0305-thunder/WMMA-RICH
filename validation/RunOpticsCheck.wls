(* ::Package:: *)
(* RunOpticsCheck.wls -- headless run of notebooks/optics.nb for one detector configuration (2026-12-16).

   Run in a fresh kernel from the project root (one configuration per kernel: optics.nb keeps its state in globals):
       wolframscript -file validation\RunOpticsCheck.wls <detector> <optics> <version> [seed] [source]
   e.g.
       wolframscript -file validation\RunOpticsCheck.wls LHCb-RICH1 LHCb22Upg1 Ale
       wolframscript -file validation\RunOpticsCheck.wls LHCb-RICH1 LHCb35Upg2Split Ale chr
   <detector>, <optics>, <version>: keys of the detector list src/detectors.wl ($RICHDetectors);
   seed: SeedRandom value set before the first cell (default 20261216);
   source: gun, chr, grd or line (whichSource), or with its type (sourceType), e.g. gun-chromatic (default: the one of the notebook, gun). With a source,
   the run folder name ends with _<source>. (2026-12-17: source added.)
   notebook=<path>: run this copy of optics.nb instead of notebooks/optics.nb, to check a notebook before it is
   placed (2026-12-21); the path has no spaces or commas (RunOpticsCheck.ps1 splits the configuration at commas).

   1. Starts a helper front end and loads the project as the notebook bootstrap does (LoadProject.wl, case "optics").
   2. Evaluates in this kernel, cell by cell and in notebook order, every evaluatable Input/Code cell of
      notebooks/optics.nb before the "OPTICS OPTIMIZATION" title, i.e. SYSTEM DEFINITION, LIGHT, RAY-TRACING,
      ANALYZE HITS and SINGLE HIGH-MOMENTUM TRACK PERFORMANCE, which ends with exportRunSummary[] (bootstrap cell
      and RUN CONTROL PANEL cell skipped). The configuration replaces whichDetector, whichOptics and opticsType
      right after the cell *** DEFINE RUN OPTIONS, and so does the source if given (every other run option keeps the
      value of that cell: MAPMT22, PropagateSystem, no Resonate). RICHStopRun ends the run (recorded as "stopped"); killStop aborts the
      current cell, as interactively; each cell is limited to 3600 s.
   3. Writes progress.log, cells.json, report.txt and results.wxf (the data of the run, see resultsOfRun below) to
      validation/results/optics-run-check--<tag>--<yyyy-mm-dd--HHMM>/; the files the notebook exports (PDFs,
      run-summary--*.txt, ...) go to the folder named in its exports-folder.txt.
   Safety: every Export, $dirOut and the working directory point into the run folder; NotebookDirectory[] answers
   with a stand-in folder there (nothing is ever saved over notebooks/optics.nb). Cells that would wait for
   keyboard/dialog input are skipped and reported.
   Based on validation/RunCalculatorCheck.wls (same cell reading, parsing and evaluation). *)

Begin["RunCheck`"];   (* runner symbols must not exist in Global`: they would shadow notebook symbols *)

args = Which[
  ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 1, Rest[$ScriptCommandLine],
  True, Module[{pos = Position[$CommandLine, s_String /; StringEndsQ[s, "RunOpticsCheck.wls"]]},
    If[pos === {}, {}, Drop[$CommandLine, pos[[1, 1]]]]]];
If[Length[args] < 3,
  Print["usage: wolframscript -file validation\\RunOpticsCheck.wls <detector> <optics> <version> [seed]"]; Exit[2]];
{cfgDetector, cfgOptics, cfgVersion} = Take[args, 3];
(* 2026-12-17: after the first three, a number is the seed and gun, chr, grd or line the source type, in any order *)
cfgSeed = 20261216; cfgSource = None; cfgNotebook = None;
Do[Which[
    StringMatchQ[a, DigitCharacter ..], cfgSeed = ToExpression[a],
    (* 2026-12-23: whichSource, or whichSource-sourceType, e.g. gun-chromatic *)
    MemberQ[{"gun", "chr", "grd", "line"}, First[StringSplit[a, "-"]]], cfgSource = a,
    StringStartsQ[a, "notebook="], cfgNotebook = StringDrop[a, 9]],   (* 2026-12-21: a candidate copy of optics.nb *)
  {a, Drop[args, 3]}];

root = DirectoryName[$InputFileName, 2];
stamp = DateString[{"Year", "-", "Month", "-", "Day", "--", "Hour", "Minute"}];
cfgTag = StringReplace[cfgDetector <> "_" <> cfgOptics <> "_" <> cfgVersion <> If[cfgSource === None, "", "_" <> cfgSource],
  Except[WordCharacter | "-" | "_"] -> "x"];
outDir = FileNameJoin[{root, "validation", "results", "optics-run-check--" <> cfgTag <> "--" <> stamp}];
(* 2026-12-23: the exported files go to a folder of their own with a short name, validation/results/exports--<date and time>-<process>;
   its path is in exports-folder.txt of the run folder. In <run folder>/exports, with the source type now in the file
   names, the paths passed the 260 characters of Windows and the export failed (Export::noopen) *)
redirectDir = FileNameJoin[{root, "validation", "results",
  "exports--" <> DateString[{"Year", "-", "Month", "-", "Day", "--", "Hour", "Minute", "Second"}] <> "-" <> ToString[$ProcessID]}];
Quiet @ CreateDirectory[outDir, CreateIntermediateDirectories -> True];
Quiet @ CreateDirectory[redirectDir, CreateIntermediateDirectories -> True];
Export[FileNameJoin[{outDir, "exports-folder.txt"}], redirectDir, "Text"];
logStream = OpenWrite[FileNameJoin[{outDir, "progress.log"}], CharacterEncoding -> "UTF-8", PageWidth -> 200];
$Output = {logStream}; $Messages = {logStream};   (* cell prints and messages go to progress.log *)
logLine[s__] := (WriteString[logStream, "\n##### " <> DateString[{"Hour", ":", "Minute", ":", "Second"}] <> "  " <>
    StringJoin[ToString /@ {s}] <> "\n"]; Flush[logStream]);
nbFile = If[StringQ[cfgNotebook], cfgNotebook, FileNameJoin[{root, "notebooks", "optics.nb"}]];   (* 2026-12-21: notebook= *)
logLine["optics run check started; configuration ", cfgDetector, " ", cfgOptics, " ", cfgVersion, "; seed ", cfgSeed,
  "; kernel ", $Version, "; notebook MD5 ", FileHash[nbFile, "MD5", All, "HexString"]];

(* ---------- every file the run exports stays inside the run folder ---------- *)
Unprotect[Export];
DownValues[Export] = Prepend[DownValues[Export],
  HoldPattern[Export[f_String /; ! TrueQ[$inRedirect] && ! StringStartsQ[ExpandFileName[f], outDir, IgnoreCase -> True] &&
      ! StringStartsQ[ExpandFileName[f], redirectDir, IgnoreCase -> True], rest___]] :>
    Block[{$inRedirect = True}, logLine["redirected export ", f]; Export[FileNameJoin[{redirectDir, FileNameTake[f]}], rest]]];
Protect[Export];
SetDirectory[redirectDir];   (* relative Save / Export / Put of the notebook (e.g. "firstSaveTest...") land here *)

(* ---------- the notebook is not open in a window: answer with a stand-in inside the run folder ---------- *)
standInDir = FileNameJoin[{outDir, "notebook-stand-in"}];
Quiet @ CreateDirectory[standInDir];
Unprotect[NotebookDirectory, NotebookFileName];
NotebookDirectory[] := standInDir; NotebookDirectory[_] := standInDir;
NotebookFileName[] := FileNameJoin[{standInDir, "optics.nb"}]; NotebookFileName[_] := FileNameJoin[{standInDir, "optics.nb"}];
Protect[NotebookDirectory, NotebookFileName];
Unprotect[MessageDialog]; MessageDialog[x___] := (logLine["MessageDialog (not shown): ", x]; Null); Protect[MessageDialog];

(* ---------- Optica in a script kernel ---------- *)
(* Optica's loader (GetCommandLineParameters, OpticaTools/PackageUtilities/FileAndMemoryUtilities.m) reads the last
   input line, DownValues[In], and climbs from the Needs/Get in it to the first enclosing Rule, to find the options of
   the Needs that loads it. A script kernel has no input history: every Extract fails and its While loop never ends
   (the first run of 2026-12-16 hung there). One history line with the Needs inside a Rule ends the loop at once
   (the loader then reads Print -> True: it prints the files it loads). *)
Unprotect[In]; In[1] := {Print -> Needs["OpticaEM`OpticaEM`"]}; Protect[In];

(* ---------- printing and memory: the log is plain text ---------- *)
(* The notebook prints Optica system objects (myOptics, myBoundary, ...). In the front end they become boxes; written
   to a text stream they are laid out in OutputForm, which for such deep expressions ran away: the second run of
   2026-12-16 grew the kernel to 62.7 GB (Format::forml). So Print, Echo and PrintTemporary write InputForm text, cut
   to 3000 characters; graphics as -Graphics-; arguments over 200 kB as <Head of N bytes>. Message arguments are
   capped the same way. Each cell may allocate at most cellMemoryLimit bytes (MemoryConstrained). *)
cellMemoryLimit = 12*1024^3;
printPiece[s_String] := s;
printPiece[x_] := Which[
  ByteCount[x] > 200000, "<" <> ToString[Head[x]] <> " of " <> ToString[ByteCount[x]] <> " bytes>",
  ! FreeQ[x, Graphics | Graphics3D | Image | Graph, {0, Infinity}, Heads -> True], "-Graphics-",
  True, StringTake[ToString[x /. Style[a_, ___] :> a, InputForm], UpTo[3000]]];
logPrint[args___] := (WriteString[logStream, StringJoin[printPiece /@ {args}], "\n"]; Null);
Unprotect[Print, Echo, PrintTemporary];
Print[args___] := logPrint[args];
Echo[x_, label_ : "", f_ : Identity] := (logPrint["Echo: ", label, " ", f[x]]; x);
PrintTemporary[args___] := logPrint[args];
Protect[Print, Echo, PrintTemporary];
$MessagePrePrint = Function[x, If[ByteCount[x] > 20000, "<expression of " <> ToString[ByteCount[x]] <> " bytes>", Short[x, 3]]];

(* ---------- reading the notebook (as RunCalculatorCheck.wls) ---------- *)
levels = <|"Title" -> 1, "Subtitle" -> 2, "Subsubtitle" -> 3, "Section" -> 4, "Subsection" -> 5, "Subsubsection" -> 6|>;
leaf[Cell[CellGroupData[l_List, ___], ___]] := leaf /@ l;
leaf[c_Cell] := c;
leaf[_] := Nothing;
styleOf[Cell[_, s_String, ___]] := s;
styleOf[_] := None;
headText[Cell[c_, ___]] := StringTrim @ StringReplace[If[StringQ[c], c, ToString[c /. TextData[x_] :> x, InputForm]], "\n" -> " "];
heldFromText[t_String] := Module[{st = StringToStream[t], r},
  r = Quiet @ ReadList[st, Hold[Expression]]; Close[st];
  If[ListQ[r] && FreeQ[r, $Failed, {1}], r, {$Failed}]];
feText[c_Cell] := Module[{r},
  r = Quiet @ FrontEndExecute[ExportPacket[c, "InputText"]];
  Which[ListQ[r] && StringQ[First[r]], First[r], StringQ[r], r,
    True, r = Quiet @ NotebookImport[Notebook[{c}], _ -> "InputText"];
      Which[StringQ[r], r, ListQ[r] && r =!= {} && AllTrue[r, StringQ], StringRiffle[r, "\n"], True, $Failed]]];
noComments[b_] := b //. {RowBox[{"(*", ___, "*)"}] :> Sequence[], "(*" | "*)" -> Sequence[]};
toHeld1[b_] := Module[{e = Quiet @ MakeExpression[noComments[b], StandardForm]}, If[MatchQ[e, _HoldComplete], {e}, {$Failed}]];
toHeld[c : Cell[s_String, ___]] := heldFromText[s];
toHeld[c : Cell[BoxData[b_], ___]] := Module[{t = feText[c], r},
  r = If[StringQ[t], heldFromText[t], {$Failed}];
  If[MemberQ[r, $Failed],
    r = If[ListQ[b], Flatten[toHeld1 /@ Select[b, ! (StringQ[#] && StringMatchQ[#, (WhitespaceCharacter | "\[IndentingNewLine]") ...]) &], 1], toHeld1[b]]];
  r];
toHeld[_] := {$Failed};
interactiveQ[h_] := ! FreeQ[h, Input | InputString | DialogInput | ChoiceDialog | SystemDialogInput | CreateDialog | NotebookEvaluate, {0, Infinity}, Heads -> True];
(* the cell *** DEFINE RUN OPTIONS: the only cell that sets whichDetector, whichOptics, opticsType and forceCalcRICHYield *)
runOptionsCellQ[h_] := SubsetQ[
  Cases[h, HoldPattern[Set[s_Symbol, _]] :> SymbolName[Unevaluated[s]], {0, Infinity}],
  {"whichDetector", "whichOptics", "opticsType", "forceCalcRICHYield"}];

(* the configuration of this run replaces the one of the cell *** DEFINE RUN OPTIONS *)
applyConfiguration[] := Block[{$Context = "Global`"},
  Unprotect[Global`whichDetector, Global`whichOptics, Global`opticsType, Global`iRICH, Global`detectorFamily, Global`addTag];
  Global`whichDetector = cfgDetector; Global`whichOptics = cfgOptics; Global`opticsType = cfgVersion;
  Global`addTag = "validation";
  Global`iRICH = RICHDetectors`RICHDetectorIRICH[Global`whichDetector];
  Global`detectorFamily = RICHDetectors`RICHDetectorFamily[Global`whichDetector];
  Protect[Global`whichDetector, Global`whichOptics, Global`opticsType, Global`iRICH, Global`detectorFamily, Global`addTag];
  (* 2026-12-23: two names, whichSource and sourceType; without the second, the first type of that source *)
  If[cfgSource =!= None, Unprotect[Global`whichSource, Global`sourceType];
    With[{parts = StringSplit[cfgSource, "-"]},
      Global`whichSource = parts[[1]];
      Global`sourceType = If[Length[parts] > 1, parts[[2]],
        First[RICHDetectors`RICHSourceTypeChoices[Global`whichDetector, parts[[1]]], "standard"]]];
    Protect[Global`whichSource, Global`sourceType]];
  logLine["configuration applied: whichDetector = ", Global`whichDetector, ", whichOptics = ", Global`whichOptics,
    ", opticsType = ", Global`opticsType, ", iRICH = ", Global`iRICH, ", detectorFamily = ", Global`detectorFamily,
    ", whichSource = ", Global`whichSource, ", sourceType = ", Global`sourceType]];

(* ---------- 3. outputs (defined here, called after the run) ---------- *)
(* writeOutputs is defined before anything is loaded: code read after the run resolves short names through the
   $ContextPath left by the packages and by Optica, and the first run on Wolfram 15 (2026-12-16) lost outDir that
   way. Names["*`outDir"] in the log shows the contexts that hold an outDir. *)
(* value of a notebook variable: Global` first, then any package context (e.g. rich`detectorResultsNames) *)
gv[name_String] := Module[{s = SelectFirst[Prepend[Names["*`" <> name], "Global`" <> name],
    NameQ[#] && ToExpression[#, InputForm, ValueQ] &, None]},
  If[StringQ[s], ToExpression[s], Missing["NotDefined"]]];
writeOutputs[] := Module[{geometry, resultsOfRun, evaluated, report},
  logLine["notebook evaluated in ", Round[AbsoluteTime[] - t0run], " s; contexts holding an outDir: ", Names["*`outDir"]];
  geometry = With[{v = gv["opticalSystemDefVars"]},
    If[ListQ[v], AssociationMap[gv, Select[v, StringQ]], Missing["NotDefined"]]];
  resultsOfRun = <|
    "Configuration" -> <|"Detector" -> cfgDetector, "Optics" -> cfgOptics, "Version" -> cfgVersion, "Seed" -> cfgSeed|>,
    "Stopped" -> stopMessage, "ConfigurationApplied" -> configApplied,
    "Notebook" -> <|"File" -> If[StringQ[cfgNotebook], cfgNotebook, "notebooks/optics.nb"], "MD5" -> FileHash[nbFile, "MD5", All, "HexString"]|>,
    "Kernel" -> $Version, "Written" -> DateString[], "Seconds" -> Round[AbsoluteTime[] - t0run],
    "RunOptions" -> AssociationMap[gv, {"whichDetector", "iRICH", "detectorFamily", "whichOptics", "opticsType", "whichSource", "sourceType",
      "theSensor", "resonate", "propagateSystemYes", "turboTraceYes", "simulateCherenkovLightYield", "numQuantiles", "tagString"}],
    "OpticsDefinition" -> gv["lastOpticsDefinition"],
    "Geometry" -> geometry,
    "Yield" -> With[{n = gv["detectorResultsNames"], r = gv["resultsCalcRICHYield"]},
      If[ListQ[n] && ListQ[r] && Length[n] == Length[r], AssociationThread[n, r], r]],
    "Source" -> AssociationMap[gv, {"theThetas", "listOfWavLenSim", "listOfThetaCSim", "numPhoAlongTrack", "numPhoInAzimuth"}],
    "SourceRays" -> With[{s = gv["mySource"]}, If[ListQ[s], Length[s], s]],
    "HitsOnTheFS2D" -> gv["allPhotonHitsOnTheFS2D"],
    "AllResults" -> gv["allResults"],
    "AllResultsRunStamp" -> gv["allResultsRunStamp"], "ThisTimeStamp" -> gv["thisTimeStamp"],
    "FocusingErrorAngleRingAll" -> gv["focusingErrorAngleRingAll"],
    "Ellipse" -> AssociationMap[gv, {"allSemimajorAxisLength", "allSemimajorAxisAngleMrad", "allEccentricity", "allRotationAngleMrad"}],
    (* 2026-12-20: the quartic back-tracing (docs/archive/BACKTRACING.md, step 4): its parameters, counts, geometry checks, the
       statistics of the run and the per-track table (not the per-photon rows); Missing when it did not run *)
    "BackTrace" -> With[{r = gv["backTraceResults"]},
      If[AssociationQ[r],
        <|"Parameters" -> KeyTake[r, {"f", "pixelSize", "windowRounds"}], "Counts" -> r["counts"],
          "SphereCheck" -> r["sphereCheck"], "FlatPlanes" -> Values[KeyTake[#, {"names", "from", "points", "offPlane"}] & /@ r["flatPlanes"]],
          "SurfaceMapResidual" -> Map[If[AssociationQ[#], #["Residual"], #] &, r["surfaceMaps"]],
          "Summary" -> r["summary"], "TrackTable" -> r["trackTable"], "Seconds" -> r["seconds"]|>,
        r]],
    (* 2026-12-21: the emission-point matrix of the back-tracing (true fracOfTrackPath x assumed fracOfTrackPath; by azimuth, and its RMS over the
       azimuths by track): a key of its own, so that BackTrace keeps the keys of the baselines written before *)
    "BackTraceEmissionMatrix" -> With[{r = gv["backTraceResults"]},
      If[AssociationQ[r], Lookup[r, "emissionMatrix", Missing["NotComputed"]], r]],
    "Exports" -> FileNameTake /@ FileNames["*", redirectDir]
  |>;
  Export[FileNameJoin[{outDir, "results.wxf"}], resultsOfRun, "WXF"];
  Export[FileNameJoin[{outDir, "cells.json"}], records, "RawJSON", "Compact" -> False];
  evaluated = Select[records, #["skipped"] === Null &];
  report = StringRiffle[Flatten[{
    "Running check of " <> If[StringQ[cfgNotebook], cfgNotebook, "notebooks/optics.nb"] <> " (cells before OPTICS OPTIMIZATION)  " <> DateString[],
    "Configuration: " <> cfgDetector <> "  " <> cfgOptics <> "  " <> cfgVersion <> "   seed " <> ToString[cfgSeed] <>
      "   (applied: " <> ToString[configApplied] <> ")",
    "Kernel: " <> $Version,
    "Project load: " <> ToString[Length[loadData["MessagesText"]]] <> " messages",
    Map["   load message: " <> # &, Take[DeleteDuplicates[loadData["MessagesText"]], UpTo[30]]],
    "Run: " <> If[stopMessage === None, "completed", "STOPPED by RICHStopRun: " <> stopMessage],
    "Input cells: " <> ToString[Length[records]] <> " (evaluated " <> ToString[Length[evaluated]] <> ", skipped " <> ToString[Length[records] - Length[evaluated]] <> ")",
    "Cells with messages: " <> ToString[Count[evaluated, r_ /; r["messageCount"] > 0]] <> "; cells with failures/aborts: " <> ToString[Count[evaluated, r_ /; r["failures"] =!= {}]],
    "Total evaluation time: " <> ToString[Round[Total[#["seconds"] & /@ evaluated]]] <> " s",
    "Hits on the focal surface: " <> With[{h = resultsOfRun["HitsOnTheFS2D"]}, If[ListQ[h], ToString[Length[h]], "none"]],
    "Tracks in allResults: " <> With[{a = resultsOfRun["AllResults"]}, If[ListQ[a], ToString[Length[a] - 1], "none"]],
    "Exports: " <> StringRiffle[resultsOfRun["Exports"], ", "],
    "", "---- skipped cells ----",
    Map["cell " <> ToString[#["cell"]] <> ": " <> #["skipped"] <> "   [" <> #["path"] <> "]" &, Select[records, #["skipped"] =!= Null &]],
    "", "---- cells with failures or messages ----",
    Map[{"cell " <> ToString[#["cell"]] <> "  (" <> ToString[#["seconds"]] <> " s)  [" <> #["path"] <> "]",
         Map["     FAILURE: " <> # &, #["failures"]],
         Map["     " <> # &, DeleteDuplicates[#["messages"]]]} &,
      Select[evaluated, #["messageCount"] > 0 || #["failures"] =!= {} &]],
    "", "---- slowest cells ----",
    Map["cell " <> ToString[#["cell"]] <> ": " <> ToString[#["seconds"]] <> " s   [" <> #["path"] <> "]" &, Take[ReverseSortBy[evaluated, #["seconds"] &], UpTo[10]]]
  }], "\n"];
  Export[FileNameJoin[{outDir, "report.txt"}], report, "Text", CharacterEncoding -> "UTF-8"];
  logLine["OPTICS RUN CHECK DONE: ", outDir];
  Close[logStream];
  ResetDirectory[]];

records = {}; t0run = AbsoluteTime[]; stopMessage = None; configApplied = False;

UsingFrontEnd @ Module[{nbExpr, cells, stop, path = ConstantArray["", 6]},
  logLine["front end available: ", $FrontEnd =!= Null];
  Global`$RICHProjectCase = "optics";
  loadData = Block[{$Context = "Global`"}, EvaluationData[Get[FileNameJoin[{root, "src", "LoadProject.wl"}]]]];
  logLine["project load: ", Length[loadData["MessagesText"]], " messages; packages ",
    Select[$Packages, StringMatchQ[#, "myNotebookInit`" | "base`" | "statDataAnal`" | "physicsGeneral`" | "inputDataForRICH`" | "rich`" | "RICHDetectors`" | "RICHRunPanel`"] &]];
  Unprotect[myNotebookInit`killStop]; ClearAll[myNotebookInit`killStop];
  myNotebookInit`killStop := (Print["killStop reached: cell aborted"]; Abort[]);
  (* RICHStopRun ends the run: in the notebook it drops the queued cells (EvaluatorAbort) *)
  Unprotect[RICHDetectors`RICHStopRun]; ClearAll[RICHDetectors`RICHStopRun];
  RICHDetectors`RICHStopRun[msg_String] := (stopMessage = msg; Print["RICHStopRun: ", msg]; Abort[]);
  Unprotect[Global`$dirOut]; ClearAll[Global`$dirOut]; Global`$dirOut = redirectDir; Protect[Global`$dirOut];
  nbExpr = Get[nbFile];
  cells = Select[Flatten[{leaf /@ First[nbExpr]}], ! MemberQ[{"Output", "Print", "Message", "MSG", "Echo", "EchoTiming", "EchoBefore", "EchoAfter", "PrintTemporary", None}, styleOf[#]] &];
  stop = SelectFirst[Range[Length[cells]], styleOf[cells[[#]]] === "Title" && StringContainsQ[headText[cells[[#]]], "OPTICS OPTIMIZATION"] &, Length[cells] + 1];
  logLine["cells before the OPTICS OPTIMIZATION title: ", stop - 1];
  SeedRandom[cfgSeed];
  $Line = 1; Unprotect[Out];
  Do[
    If[stopMessage =!= None, Break[]];
    With[{c = cells[[k]], s = styleOf[cells[[k]]]},
      If[KeyExistsQ[levels, s], path[[levels[s]]] = headText[c]; If[levels[s] < 6, path[[levels[s] + 1 ;;]] = ""]];
      If[MemberQ[{"Input", "Code"}, s],
        Module[{skip = Null, held, data, msgs = {}, fails = {}, t = 0, p = StringRiffle[Select[path, # =!= "" &], " > "]},
          Which[
            ! FreeQ[c, "RICHNotebookBootstrap"], skip = "bootstrap (project loaded directly above)",
            ! FreeQ[c, "RICHRunControlPanel"], skip = "RUN CONTROL PANEL (the configuration is set by the runner)",
            MemberQ[List @@ c, Evaluatable -> False], skip = "Evaluatable->False"];
          If[skip === Null,
            held = Block[{$Context = "Global`"}, toHeld[c]];
            Which[MemberQ[held, $Failed], skip = "could not parse", interactiveQ[held], skip = "waits for interactive input"]];
          If[skip === Null,
            logLine["cell ", k - 1, "  [", p, "]"];
            Do[
              With[{hh = Replace[h, HoldPattern[(hd : Hold | HoldComplete)[CompoundExpression[a___, Null]]] :> hd[CompoundExpression[a]]]},
                data = TimeConstrained[
                  CheckAbort[
                    MemoryConstrained[Block[{$Context = "Global`"}, EvaluationData[ReleaseHold[hh]]], cellMemoryLimit,
                      <|"Result" -> Failure["MemoryExceeded", <|"Bytes" -> cellMemoryLimit|>], "MessagesText" -> {}, "AbsoluteTiming" -> 0|>],
                    <|"Result" -> $Aborted, "MessagesText" -> {}, "AbsoluteTiming" -> 0|>],
                  3600, <|"Result" -> Failure["TimedOut", <|"Seconds" -> 3600|>], "MessagesText" -> {}, "AbsoluteTiming" -> 3600|>]];
              (* % and Out[n] as in a notebook, but only the last 5 results are kept (Optica systems are large) *)
              If[data["Result"] =!= Null, Out[$Line] = data["Result"]]; If[$Line > 5, Quiet[Out[$Line - 5] =.]]; $Line++;
              t += data["AbsoluteTiming"]; msgs = Join[msgs, data["MessagesText"]];
              If[data["Result"] === $Aborted || FailureQ[data["Result"]], AppendTo[fails, ToString[Short[data["Result"], 2], InputForm]]];
              If[stopMessage =!= None, Break[]],
              {h, held}];
            If[! configApplied && runOptionsCellQ[held], applyConfiguration[]; configApplied = True];
            logLine["      done in ", Round[t, 0.1], " s; messages ", Length[msgs], If[fails =!= {}, "; FAILED/ABORTED", ""],
              If[stopMessage =!= None, "; RUN STOPPED: " <> stopMessage, ""]],
            logLine["cell ", k - 1, " skipped: ", skip]];
          AppendTo[records, <|"cell" -> k - 1, "path" -> p, "skipped" -> skip, "seconds" -> Round[t, 0.01],
            "messages" -> Take[msgs, UpTo[25]], "messageCount" -> Length[msgs], "failures" -> fails|>]
        ]]],
    {k, 1, stop - 1}];
];
RunCheck`writeOutputs[];
Exit[0];
